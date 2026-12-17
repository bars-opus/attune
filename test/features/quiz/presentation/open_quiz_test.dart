// Owner 2026-12-17: a quiz opens its result only when a result is really
// saved; otherwise its start (the attachment intro, "Take a 3-minute
// look…"). Before, an attachment row without a full saved result counted
// as done and opened an empty result page. The same rule for all four
// quizzes, from Know yourself and from the Personal journal card.
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/me/presentation/me_providers.dart';
import 'package:attune/features/me/presentation/widgets/know_yourself_card.dart';
import 'package:attune/features/quiz/domain/models/communication_style_result.dart';
import 'package:attune/features/quiz/domain/models/conflict_style_result.dart';
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/presentation/open_quiz.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/home/home_seams.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/quiz/domain/services/attachment_scoring_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/home_harness.dart';

const _allDone = ['attachment', 'love_language', 'communication', 'conflict'];

Map<String, dynamic> _row({
  List<String> done = _allDone,
  Object? attachment = const {
    'type': 'secure_avoidant',
    'display_name': 'Secure, leaning avoidant',
    'anxiety_score': 20,
    'avoidance_score': 50,
  },
  Object? love = const {
    'instrument_version': LoveLanguageResult.instrumentVersion,
    'ratings': {'words': 'a_lot'},
  },
  Object? communication = const {
    'assertive': 60,
    'passive': 20,
    'aggressive': 10,
    'passive_aggressive': 10,
    'primary': 'assertive',
    'secondary': 'passive',
  },
  Object? conflict = const {
    'collaborating': 40,
    'competing': 10,
    'avoiding': 20,
    'accommodating': 10,
    'compromising': 20,
    'primary': 'collaborating',
    'secondary': 'avoiding',
  },
}) => {
  'completed_quizzes': done,
  'attachment_style': attachment,
  'love_languages': love,
  'communication_style': communication,
  'conflict_style': conflict,
};

/// Every route the four quizzes open, recording the name and the extra.
GoRouter _router(Widget home, List<({String name, Object? extra})> opened) {
  GoRoute route(String name) => GoRoute(
    path: '/$name',
    name: name,
    builder: (_, state) {
      opened.add((name: name, extra: state.extra));
      return Scaffold(body: Text('at $name'));
    },
  );
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => home),
      for (final n in const [
        'attachmentQuizResult',
        'quizEntry',
        'loveLanguageResult',
        'loveLanguageQuiz',
        'communicationStyleResult',
        'conflictStyleResult',
      ])
        route(n),
    ],
  );
}

void main() {
  group('a result counts as saved only when it is really there', () {
    test('a full attachment row is done, with the words and the bars', () {
      final s = quizStatusesFrom(_row())['attachment']!;
      expect(s.completed, isTrue);
      final r = s.result!;
      expect(r.displayName, 'Secure, leaning avoidant');
      expect(r.poeticDescription, isNotEmpty);
      expect(r.practiceBullets, isNotEmpty);
      expect(
        r.securePercentage +
            r.anxiousPercentage +
            r.avoidantPercentage +
            r.fearfulPercentage,
        100,
      );
    });

    test('an attachment row with no type, an unknown type or no scores is '
        'not done', () {
      for (final bad in <Object?>[
        null,
        const {'display_name': 'Secure'},
        const {'type': 'nope', 'anxiety_score': 1, 'avoidance_score': 1},
        const {'type': 'secure'},
      ]) {
        expect(
          quizStatusesFrom(_row(attachment: bad))['attachment']!.completed,
          isFalse,
          reason: '$bad',
        );
      }
      // Listed as done but never saved through the save function.
      expect(
        quizStatusesFrom(_row(done: const []))['attachment']!.completed,
        isFalse,
      );
      expect(quizStatusesFrom(null)['attachment']!.completed, isFalse);
    });

    test('the other quizzes need a real result too', () {
      final empty = quizStatusesFrom(
        _row(
          love: const {
            'instrument_version': LoveLanguageResult.instrumentVersion,
            'ratings': <String, Object>{},
          },
          communication: const <String, Object>{},
          conflict: const <String, Object>{},
        ),
      );
      expect(empty['love_language']!.completed, isFalse);
      expect(empty['communication']!.completed, isFalse);
      expect(empty['conflict']!.completed, isFalse);
      final full = quizStatusesFrom(_row());
      expect(full['love_language']!.completed, isTrue);
      expect(full['communication']!.completed, isTrue);
      expect(full['conflict']!.completed, isTrue);
    });
  });

  group('openQuiz: the result when saved, the start when not', () {
    Future<List<({String name, Object? extra})>> tapFor(
      WidgetTester t,
      String quizType,
      QuizCompletionStatus? status,
    ) async {
      final opened = <({String name, Object? extra})>[];
      await t.pumpWidget(
        MaterialApp.router(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
          routerConfig: _router(
            Scaffold(
              body: Builder(
                builder: (c) => TextButton(
                  onPressed: () => openQuiz(c, quizType, status),
                  child: const Text('open'),
                ),
              ),
            ),
            opened,
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      return opened;
    }

    testWidgets('saved: each quiz opens its own result page', (t) async {
      final s = quizStatusesFrom(_row());
      expect((await tapFor(t, 'attachment', s['attachment'])).single.name,
          'attachmentQuizResult');
      expect((await tapFor(t, 'love_language', s['love_language'])).single.name,
          'loveLanguageResult');
      expect(
        (await tapFor(t, 'communication', s['communication'])).single.extra,
        isA<CommunicationStyleResult>(),
      );
      expect((await tapFor(t, 'conflict', s['conflict'])).single.extra,
          isA<ConflictStyleResult>());
    });

    testWidgets('not saved: each quiz opens its start', (t) async {
      final s = quizStatusesFrom(null);
      final a = (await tapFor(t, 'attachment', s['attachment'])).single;
      expect((a.name, a.extra), ('quizEntry', 'attachment'));
      expect((await tapFor(t, 'love_language', s['love_language'])).single.name,
          'loveLanguageQuiz');
      final c = (await tapFor(t, 'communication', null)).single;
      expect((c.name, c.extra), ('quizEntry', 'communication'));
      final k = (await tapFor(t, 'conflict', s['conflict'])).single;
      expect((k.name, k.extra), ('quizEntry', 'conflict'));
    });
  });

  group('the Personal journal card\'s quiz row', () {
    Future<List<({String name, Object? extra})>> pumpCard(
      WidgetTester t,
      Map<String, dynamic>? row,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final opened = <({String name, Object? extra})>[];
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            homeAuthProvider.overrideWithValue(
              FakeHomeAuth(
                User(
                  id: 'u',
                  appMetadata: const {},
                  userMetadata: const {},
                  aud: 'authenticated',
                  createdAt: '2026-10-01T00:00:00Z',
                ),
              ),
            ),
            firstActionInputsProvider.overrideWithValue(
              (hasNote: false, hasQuiz: row != null),
            ),
            userQuizzesStatusProvider.overrideWith(
              (ref) async => quizStatusesFrom(row),
            ),
            quizClinicalSignoffProvider.overrideWith((ref) async => false),
          ],
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: _router(
                const Scaffold(body: KnowYourselfCard()),
                opened,
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      return opened;
    }

    Future<List<({String name, Object? extra})>> tapRow(
      WidgetTester t,
      Map<String, dynamic>? row,
    ) async {
      final opened = await pumpCard(t, row);
      await t.tap(find.byKey(const ValueKey('first-quiz-row')));
      await t.pumpAndSettle();
      return opened;
    }

    // Owner 2026-12-17: once taken, the row is your result: your style,
    // its short line, and the attachment icon (taken or not).
    testWidgets('saved: the row reads your style and its short line', (
      t,
    ) async {
      await pumpCard(t, _row());
      final row = find.byKey(const ValueKey('first-quiz-row'));
      expect(
        find.descendant(of: row, matching: find.text('Secure, leaning avoidant')),
        findsOneWidget,
      );
      final line = AttachmentScoringService.fromSaved(
        type: 'secure_avoidant',
        anxietyScore: 20,
        avoidanceScore: 50,
      ).poeticDescription;
      expect(find.descendant(of: row, matching: find.text(line)), findsOneWidget);
      // Two lines at most (owner 2026-12-17).
      expect(
        t.widget<Text>(find.descendant(of: row, matching: find.text(line)))
            .maxLines,
        2,
      );
      expect(find.text('Take a 3-minute look at how you connect'), findsNothing);
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.all_inclusive)),
        findsOneWidget,
      );
    });

    testWidgets('not saved: the invitation, with the attachment icon', (
      t,
    ) async {
      await pumpCard(t, null);
      final row = find.byKey(const ValueKey('first-quiz-row'));
      expect(
        find.descendant(
          of: row,
          matching: find.text('Take a 3-minute look at how you connect'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.all_inclusive)),
        findsOneWidget,
      );
    });

    testWidgets('saved: your result', (t) async {
      expect((await tapRow(t, _row())).single.name, 'attachmentQuizResult');
    });

    testWidgets('not saved: the quiz intro', (t) async {
      final o = (await tapRow(t, null)).single;
      expect((o.name, o.extra), ('quizEntry', 'attachment'));
    });
  });
}
