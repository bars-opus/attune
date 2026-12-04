// Owner 2026-12-01: the survey, one question to a page with a count and a
// bar; anything can be skipped, and some questions follow from an answer.
import 'dart:async';

import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/help/data/feedback_service.dart';
import 'package:attune/features/help/data/survey.dart';
import 'package:attune/features/help/presentation/survey_screen.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/flow_harness.dart';
import '../../helpers/tap_in_reach.dart';

import 'dart:io';

final _all = SurveyFeature.forPerson(
  path: AppPath.relationship,
  hasMap: true,
);

class _Server {
  final calls = <Map<String, dynamic>>[];
  Object? failWith;
  Completer<void>? hold;

  Future<Object?> call(String fn, Map<String, dynamic> params) async {
    calls.add(params);
    if (hold != null) await hold!.future;
    if (failWith != null) throw failWith!;
    return null;
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Server server, {
  double textScale = 1,
  bool reduceMotion = false,
}) async {
  await pumpFlowScreen(
    tester,
    () => Builder(
      builder:
          (context) => TextButton(
            onPressed:
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SurveyScreen()),
                ),
            child: const Text('open'),
          ),
    ),
    textScale: textScale,
    reduceMotion: reduceMotion,
    overrides: [
      feedbackServiceProvider.overrideWithValue(FeedbackService(server.call)),
      surveyFeaturesProvider.overrideWithValue(_all),
    ],
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(FilledButton, label));
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, String label) async {
  await tapInReach(tester, find.widgetWithText(AppChoiceCard, label).hitTestable().evaluate().isEmpty
      ? find.widgetWithText(AppChoiceCard, label)
      : find.widgetWithText(AppChoiceCard, label).hitTestable());
  await tester.pumpAndSettle();
}

Finder _step(int n) => find.bySemanticsLabel('Step $n of 10');

double _bar(WidgetTester tester) =>
    tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;

void main() {
  testWidgets('every question answered: each in turn, then sent whole', (
    tester,
  ) async {
    final server = _Server();
    await _pump(tester, server);
    expect(_step(1), findsOneWidget);
    expect(_bar(tester), closeTo(0.1, 0.001));
    // No swiping past a question.
    expect(
      tester.widget<PageView>(find.byType(PageView)).physics,
      isA<NeverScrollableScrollPhysics>(),
    );
    await _pick(tester, 'Well');
    await _press(tester, 'Continue');
    expect(_step(2), findsOneWidget);
    expect(_bar(tester), closeTo(0.2, 0.001));
    await _pick(tester, 'A little disappointed');
    await _press(tester, 'Continue');
    await _pick(tester, 'Chat');
    await _press(tester, 'Continue');
    await _pick(tester, 'Games');
    await _press(tester, 'Continue');
    expect(find.bySemanticsLabel('What puts you off Games?'), findsOneWidget);
    await _pick(tester, "It's confusing");
    await _pick(tester, "I don't need it");
    await _press(tester, 'Continue');
    await _pick(tester, 'Map');
    await _press(tester, 'Continue');
    await tester.enterText(find.byType(TextField), '  Fewer taps ');
    await tester.pump();
    await _press(tester, 'Continue');
    await tester.enterText(find.byType(TextField), 'A widget');
    await tester.pump();
    await _press(tester, 'Continue');
    await tester.tap(find.bySemanticsLabel('9 out of 10'));
    await tester.pumpAndSettle();
    await _press(tester, 'Continue');
    expect(_step(10), findsOneWidget);
    expect(_bar(tester), 1);
    await _press(tester, 'Send');
    expect(server.calls.single['p_kind'], 'survey');
    expect(server.calls.single['p_details'], isNull);
    expect(server.calls.single['p_answers'], {
      'working': 'well',
      'without_it': 'somewhat',
      'uses_most': 'chat',
      'likes_least': 'games',
      'least_why': ['confusing', 'not_needed'],
      'improve': ['map'],
      'improve_how': 'Fewer taps',
      'add_feature': 'A widget',
      'recommend': 9,
    });
    expect(find.bySemanticsLabel('Thank you'), findsWidgets);
  });

  testWidgets('skipping all: the questions that follow are not asked, and '
      'an empty survey is not sent', (tester) async {
    final server = _Server();
    await _pump(tester, server);
    final seen = <int>[];
    while (find.widgetWithText(FilledButton, 'Skip').evaluate().isNotEmpty) {
      for (var n = 1; n <= 10; n++) {
        if (_step(n).evaluate().isNotEmpty) seen.add(n);
      }
      await _press(tester, 'Skip');
    }
    // 5 (what puts you off) and 7 (how) follow only from an answer.
    expect(seen, [1, 2, 3, 4, 6, 8, 9]);
    expect(_step(10), findsOneWidget);
    await _press(tester, 'Send');
    expect(server.calls, isEmpty);
    expect(find.textContaining('at least one question'), findsOneWidget);
  });

  testWidgets('Back retraces the pages taken and keeps the answers', (
    tester,
  ) async {
    await _pump(tester, _Server());
    await _pick(tester, 'Badly');
    await _press(tester, 'Continue');
    for (var i = 0; i < 2; i++) {
      await _press(tester, 'Skip');
    }
    await _pick(tester, 'Nothing, I like it all');
    await _press(tester, 'Continue');
    expect(_step(6), findsOneWidget, reason: 'nothing to explain');
    for (final n in [4, 3, 2, 1]) {
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(_step(n), findsOneWidget);
    }
    expect(
      tester
          .widget<AppChoiceCard>(find.widgetWithText(AppChoiceCard, 'Badly'))
          .selected,
      isTrue,
    );
  });

  testWidgets('three at most to improve', (tester) async {
    await _pump(tester, _Server());
    for (var i = 0; i < 4; i++) {
      await _press(tester, 'Skip');
    }
    for (final f in ['Chat', 'Games', 'Pulse']) {
      await _pick(tester, f);
    }
    AppChoiceCard card(String f) =>
        tester.widget(find.widgetWithText(AppChoiceCard, f));
    expect(card('Stories').enabled, isFalse);
    await _pick(tester, 'Games');
    expect(card('Stories').enabled, isTrue);
  });

  for (final reduce in [false, true]) {
    testWidgets('a page written in opens the keyboard, and the next page '
        'that is not closes it (reduce motion: $reduce)', (tester) async {
      await _pump(tester, _Server(), reduceMotion: reduce);
      bool focused() =>
          tester
              .state<EditableTextState>(find.byType(EditableText))
              .widget
              .focusNode
              .hasFocus;
      for (var i = 0; i < 4; i++) {
        await _press(tester, 'Skip');
      }
      expect(tester.testTextInput.isVisible, isFalse);
      await _pick(tester, 'Map');
      await _press(tester, 'Continue');
      expect(find.byType(AppTextFormField), findsOneWidget);
      expect(focused(), isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
      tester.testTextInput.log.clear();
      await _press(tester, 'Skip');
      // Written in to written in: the keyboard never went.
      expect(_step(8), findsOneWidget);
      expect(focused(), isTrue);
      expect(
        tester.testTextInput.log.map((c) => c.method),
        isNot(contains('TextInput.hide')),
      );
      tester.testTextInput.enterText('A widget');
      await tester.pump();
      await _press(tester, 'Continue');
      expect(_step(9), findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
      // And the same on the way back.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(_step(8), findsOneWidget);
      expect(focused(), isTrue);
      expect(find.text('A widget'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
      }
      expect(_step(6), findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
    });
  }

  testWidgets('leaving asks first only once something is answered', (
    tester,
  ) async {
    await _pump(tester, _Server());
    await tester.tap(find.byTooltip('Leave the survey'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await _pick(tester, 'Well');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Leave the survey?'), findsOneWidget);
    await tester.tap(find.text('Keep going'));
    await tester.pumpAndSettle();
    expect(_step(1), findsOneWidget);
    await tester.tap(find.byTooltip('Leave the survey'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a failed send keeps everything; a second tap sends once', (
    tester,
  ) async {
    final server = _Server()..hold = Completer<void>();
    await _pump(tester, server);
    await _pick(tester, 'Well');
    await _press(tester, 'Continue');
    while (find.widgetWithText(FilledButton, 'Skip').evaluate().isNotEmpty) {
      await _press(tester, 'Skip');
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pump();
    await tester.tap(
      find.byType(FilledButton).last,
      warnIfMissed: false,
    );
    await tester.pump();
    server
      ..failWith = TimeoutException('offline')
      ..hold!.complete();
    await tester.pumpAndSettle();
    expect(server.calls, hasLength(1));
    expect(find.textContaining('Check your connection'), findsOneWidget);
    server.failWith = null;
    await _press(tester, 'Send');
    expect(server.calls, hasLength(2));
    expect(server.calls.last['p_answers'], {'working': 'well'});
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('every page fits and meets the guidelines at text $scale', (
      tester,
    ) async {
      await _pump(tester, _Server(), textScale: scale, reduceMotion: true);
      for (var i = 0; i < 12; i++) {
        expect(tester.takeException(), isNull);
        await expectFlowGuidelines(tester);
        // Answer what opens the follow-up questions.
        if (_step(4).evaluate().isNotEmpty || _step(6).evaluate().isNotEmpty) {
          await _pick(tester, 'Chat');
        }
        if (_step(10).evaluate().isNotEmpty) break;
        await tester.tap(find.byType(FilledButton).last);
        await tester.pumpAndSettle();
      }
      expect(_step(10), findsOneWidget);
    });
  }

  test('only what the person can have met; Dating only for who uses it', () {
    final couple = SurveyFeature.forPerson(path: AppPath.relationship);
    expect(couple, isNot(contains(SurveyFeature.dating)));
    expect(couple, isNot(contains(SurveyFeature.map)));
    expect(couple, contains(SurveyFeature.games));
    final dating = SurveyFeature.forPerson(
      path: AppPath.dating,
      usesDating: true,
    );
    expect(dating, contains(SurveyFeature.dating));
    expect(dating, isNot(contains(SurveyFeature.chat)));
    expect(
      SurveyFeature.forPerson(path: null),
      isNot(contains(SurveyFeature.dating)),
    );
  });

  test('a changed mind never leaves an orphan answer', () {
    final a =
        SurveyAnswers()
          ..likesLeast = SurveyFeature.games
          ..leastWhy.add(SurveyWhy.confusing)
          ..improve.add(SurveyFeature.map)
          ..improveHow = 'x';
    a
      ..likesLeast = null
      ..likesAll = true
      ..improve.clear();
    expect(a.toJson(), {'likes_least': 'none'});
  });

  test('every value the app can send is one the server takes', () {
    final sql =
        File(
          'supabase/migrations/20261201120000_app_feedback.sql',
        ).readAsStringSync();
    for (final wire in [
      for (final v in SurveyWorking.values) v.wire,
      for (final v in SurveyWithoutIt.values) v.wire,
      for (final v in SurveyFeature.values) v.wire,
      for (final v in SurveyWhy.values) v.wire,
      ...SurveyAnswers.keys,
    ]) {
      expect(sql, contains("'$wire'"), reason: wire);
    }
  });
}
