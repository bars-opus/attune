// Journal onboarding Spec 3, final fix pass (final review M-8): finishing
// the attachment quiz reads the quiz status again, so Me's "Know yourself"
// sheet and the journal's "Where you're starting" card show the new result
// rather than offering the quiz again.
import 'package:attune/features/quiz/data/repositories/quiz_repository.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuth implements GoTrueClient {
  @override
  User? get currentUser => const User(
    id: 'user-ama',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-12-01T00:00:00Z',
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeClient implements SupabaseClient {
  @override
  final GoTrueClient auth = _FakeAuth();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRepository implements QuizRepository {
  final saved = <String>[];

  @override
  Future<void> saveAttachmentResult({
    required String userId,
    required Map<int, int?> answers,
    required AttachmentResult result,
    required String quizType,
  }) async => saved.add('$userId:$quizType:${result.resultType}');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _result = AttachmentResult(
  anxietyScore: 20,
  avoidanceScore: 20,
  resultType: 'secure',
  displayName: 'Secure',
  poeticDescription: 'Steady.',
  practiceBullets: const [],
  securePercentage: 70,
  anxiousPercentage: 10,
  avoidantPercentage: 10,
  fearfulPercentage: 10,
);

void main() {
  test('saving the attachment result reads the quiz status again', () async {
    final repo = _FakeRepository();
    var reads = 0;
    final container = ProviderContainer(
      overrides: [
        supabaseClientProvider.overrideWithValue(_FakeClient()),
        quizRepositoryProvider.overrideWithValue(repo),
        userQuizzesStatusProvider.overrideWith((ref) async {
          reads++;
          return <String, QuizCompletionStatus>{};
        }),
      ],
    );
    addTearDown(container.dispose);
    container.listen(userQuizzesStatusProvider, (_, __) {});
    await container.read(userQuizzesStatusProvider.future);
    expect(reads, 1);

    await container.read(
      saveQuizResultProvider((
        quizType: 'attachment',
        answers: const {0: 4},
        result: _result,
      )).future,
    );
    expect(repo.saved, ['user-ama:attachment:secure']);
    await container.read(userQuizzesStatusProvider.future);
    expect(reads, 2);
  });
}
