// Attachment quiz save (owner 2026-12-16): a failed save no longer leaves
// the person on "Understanding how you show up in relationships" forever.
// The same "Could not save your result" question as the conflict quiz:
// Try again saves again; Back returns to the quiz.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/quiz/data/repositories/quiz_repository.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/screens/quiz_loading_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuth extends Fake implements GoTrueClient {
  @override
  User? get currentUser => const User(
    id: 'user-ama',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-12-01T00:00:00Z',
  );
}

class _FakeClient extends Fake implements SupabaseClient {
  @override
  final GoTrueClient auth = _FakeAuth();
}

class _FlakyRepository extends Fake implements QuizRepository {
  _FlakyRepository(this.failures);
  int failures;
  int calls = 0;

  @override
  Future<void> saveAttachmentResult({
    required String userId,
    required Map<int, int?> answers,
    required AttachmentResult result,
    required String quizType,
  }) async {
    calls++;
    if (failures > 0) {
      failures--;
      throw const PostgrestException(message: 'nope');
    }
  }
}

Map<int, int?> get _answers => {for (var i = 0; i < 25; i++) i: 4};

Future<List<AttachmentResult>> _open(
  WidgetTester t,
  _FlakyRepository repo,
) async {
  final done = <AttachmentResult>[];
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        supabaseClientProvider.overrideWithValue(_FakeClient()),
        quizRepositoryProvider.overrideWithValue(repo),
        userQuizzesStatusProvider.overrideWith(
          (ref) async => <String, QuizCompletionStatus>{},
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
              home: Builder(
                builder:
                    (context) => Scaffold(
                      body: TextButton(
                        onPressed:
                            () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder:
                                    (_) => QuizLoadingScreen(
                                      answers: _answers,
                                      quizType: 'attachment',
                                      onComplete: done.add,
                                    ),
                              ),
                            ),
                        child: const Text('the quiz'),
                      ),
                    ),
              ),
            ),
      ),
    ),
  );
  await t.tap(find.text('the quiz'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
  return done;
}

void main() {
  testWidgets('a failed save asks; Try again saves and goes on', (t) async {
    final repo = _FlakyRepository(1);
    final done = await _open(t, repo);
    await t.pump(const Duration(seconds: 3));
    expect(find.text('Could not save your result'), findsOneWidget);
    expect(done, isEmpty);

    await t.tap(find.text('Try again'));
    await t.pump();
    await t.pump(const Duration(seconds: 3));
    await t.pump(const Duration(milliseconds: 200));
    expect(repo.calls, 2);
    expect(done.single.resultType, isNotEmpty);
    expect(t.takeException(), isNull);
  });

  testWidgets('Back returns to the quiz', (t) async {
    final repo = _FlakyRepository(1);
    await _open(t, repo);
    await t.pump(const Duration(seconds: 3));
    await t.tap(find.text('Back'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('the quiz'), findsOneWidget);
    expect(find.text('Could not save your result'), findsNothing);
  });
}
