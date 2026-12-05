import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_custom_providers.dart'
    as custom;
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/auth_switch.dart';
import 'support/this_or_that_fakes.dart';

/// This or That's own account id follows the app's sign-in: both partners
/// on one phone, 'user-a' first this app run, then 'user-b'.
void main() {
  late AuthSwitch auth;
  late MockThisOrThatRepository repository;
  late ProviderContainer container;

  setUp(() {
    auth = AuthSwitch('user-a');
    repository = MockThisOrThatRepository();
    when(
      () => repository.getMyCustomQuestions(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => repository.createSession(
        relationshipId: any(named: 'relationshipId'),
        initiatorId: any(named: 'initiatorId'),
        tone: any(named: 'tone'),
        idempotencyKey: any(named: 'idempotencyKey'),
      ),
    ).thenAnswer(
      (invocation) async => thisOrThatSession(
        initiatorId: invocation.namedArguments[#initiatorId] as String,
        status: 'invited',
      ),
    );
    when(
      () => repository.acceptSession(
        sessionId: any(named: 'sessionId'),
        userId: any(named: 'userId'),
        intimateConsent: any(named: 'intimateConsent'),
        fallbackTone: any(named: 'fallbackTone'),
      ),
    ).thenAnswer((_) async => thisOrThatSession());
    container = ProviderContainer(
      overrides: [
        ...auth.overrides,
        // The game's own client and the custom list's, for the fallback
        // while the app's sign-in has not answered.
        supabaseClientProvider.overrideWithValue(auth.client),
        custom.supabaseClientProvider.overrideWithValue(auth.client),
        thisOrThatRepositoryProvider.overrideWithValue(repository),
        custom.thisOrThatRepositoryProvider.overrideWithValue(repository),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await auth.close();
  });

  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  List<String> customListsAskedFor() =>
      verify(
        () => repository.getMyCustomQuestions(captureAny()),
      ).captured.cast<String>();

  Future<String> startAs() async {
    const request = (relationshipId: 'rel-1', tone: 'connecting');
    final sub = container.listen(
      createThisOrThatSessionProvider(request),
      (_, __) {},
    );
    final session = await container.read(
      createThisOrThatSessionProvider(request).future,
    );
    sub.close();
    return session.initiatorId;
  }

  Future<String> acceptedAs() async {
    const request = (
      sessionId: 's1',
      intimateConsent: false,
      fallbackTone: null,
    );
    final sub = container.listen(
      acceptThisOrThatSessionProvider(request),
      (_, __) {},
    );
    await container.read(acceptThisOrThatSessionProvider(request).future);
    sub.close();
    return verify(
      () => repository.acceptSession(
        sessionId: any(named: 'sessionId'),
        userId: captureAny(named: 'userId'),
        intimateConsent: any(named: 'intimateConsent'),
        fallbackTone: any(named: 'fallbackTone'),
      ),
    ).captured.cast<String>().single;
  }

  test('a second account on the same phone starts and accepts as itself, '
      'and sees its own custom questions', () async {
    // The first account uses the game this app run.
    container.listen(myCustomQuestionsProvider, (_, __) {});
    container.listen(custom.myThisOrThatCustomQuestionsProvider, (_, __) {});
    await settle();
    expect(customListsAskedFor(), ['user-a', 'user-a']);
    // The control: the first account starts and accepts as itself.
    expect(await startAs(), 'user-a');
    expect(await acceptedAs(), 'user-a');

    auth.signOut();
    await settle();
    auth.signIn('user-b');
    await settle();

    expect(container.read(currentUserIdProvider), 'user-b');
    expect(container.read(custom.currentUserIdProvider), 'user-b');
    await container.read(myCustomQuestionsProvider.future);
    await container.read(custom.myThisOrThatCustomQuestionsProvider.future);
    expect(customListsAskedFor(), ['user-b', 'user-b']);
    expect(await startAs(), 'user-b');
    expect(await acceptedAs(), 'user-b');
  });

  test('a token refresh, the same account, reads nothing again', () async {
    container.listen(myCustomQuestionsProvider, (_, __) {});
    container.listen(custom.myThisOrThatCustomQuestionsProvider, (_, __) {});
    await settle();
    expect(customListsAskedFor(), hasLength(2));

    auth.signIn('user-a');
    await settle();
    expect(auth.events, 2, reason: 'the event landed');

    verifyNever(() => repository.getMyCustomQuestions(any()));
  });
}
