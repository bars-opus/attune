// Spec 5 (R5-5, A2): "What feels loving to me right now" replaces the love
// language typology. Five ratings, optional moments, changeable any time; no
// primary, no "your love language is"; old (v1) results still render.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/presentation/screens/love_language_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/screens/love_language_result_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_processing_view.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

Widget _app(Widget home) => ProviderScope(
  child: ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home),
  ),
);

final _v2 = LoveLanguageResult(
  ratings: const {
    LovingWay.words: LovingRating.aLot,
    LovingWay.time: LovingRating.aLittle,
    LovingWay.help: LovingRating.aLot,
    LovingWay.touch: LovingRating.notReally,
    LovingWay.gifts: LovingRating.notReally,
  },
  moments: const {LovingMoment.stressed},
  updatedAt: DateTime.utc(2026, 10, 18),
);

void main() {
  group('model', () {
    test('v2 round-trips with its instrument version and no primary', () {
      final json = _v2.toJson();
      expect(json['instrument_version'], 2);
      expect(json.containsKey('primary'), isFalse);
      expect(json.containsKey('secondary'), isFalse);
      expect(LoveLanguageResult.fromJson(json), _v2);
    });

    test('a v1 result is read through the adapter, typology dropped', () {
      final r = LoveLanguageResult.fromJson({
        'words': 40, 'quality_time': 25, 'gifts': 5, 'acts': 15, 'touch': 15,
        'primary': 'words', 'secondary': 'quality_time',
        'completed_at': '2026-07-01T10:00:00Z',
      });
      expect(r.fromEarlierVersion, isTrue);
      expect(r.ratings[LovingWay.words], LovingRating.aLot);
      expect(r.ratings[LovingWay.time], LovingRating.aLot);
      expect(r.ratings[LovingWay.help], LovingRating.aLittle);
      expect(r.ratings[LovingWay.touch], LovingRating.aLittle);
      expect(r.ratings[LovingWay.gifts], LovingRating.notReally);
      expect(r.moments, isEmpty);
    });

    test('the summary names what helps a lot, never a type', () {
      expect(_v2.summaryFor(_en), 'A lot: words, help');
      final none = LoveLanguageResult(ratings: const {}, moments: const {}, updatedAt: DateTime.utc(2026));
      expect(none.summaryFor(_en), 'Not set yet');
    });
  });

  testWidgets('the result says what it is, keeps no typology, and can be changed', (t) async {
    t.view.physicalSize = const Size(1170, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(LoveLanguageResultScreen(result: _v2)));
    await t.pump();
    expect(find.text('What feels loving to me right now'), findsOneWidget);
    expect(find.text('Based on a popular framework, not a science.'), findsOneWidget);
    // One plain sentence, no chips (owner 2026-12-17).
    expect(find.text('Especially when stressed.'), findsOneWidget);
    expect(
      t.widget<Text>(find.text('Especially when stressed.')).textAlign,
      TextAlign.center,
    );
    expect(find.byType(Chip), findsNothing);
    expect(find.text('Change'), findsOneWidget);
    // Outlined, as the other results' buttons (owner 2026-12-17).
    expect(
      t.widget<AppButton>(
        find.ancestor(of: find.text('Change'), matching: find.byType(AppButton)),
      ).variant,
      ButtonVariant.outline,
    );
    expect(find.textContaining('love language is'), findsNothing);
    expect(find.textContaining('Primary'), findsNothing);
    expect(find.textContaining('Secondary'), findsNothing);
  });

  testWidgets('the editor rates each way, picks moments, and saves', (t) async {
    t.view.physicalSize = const Size(1170, 6000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    LoveLanguageResult? saved;
    await t.pumpWidget(_app(LoveLanguageQuizScreen(
      save: (r) async => saved = r,
      onSaved: (_) {},
    )));
    await t.pumpAndSettle();
    expect(find.text('Based on a popular framework, not a science.'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('loving-words-aLot')));
    await t.tap(find.byKey(const ValueKey('loving-gifts-aLittle')));
    await t.tap(find.text('When celebrating'));
    await t.tap(find.text('Everyday'));
    await t.pump();
    await t.tap(find.text('Save'));
    await t.pump();
    expect(saved!.ratings[LovingWay.words], LovingRating.aLot);
    expect(saved!.ratings[LovingWay.gifts], LovingRating.aLittle);
    expect(saved!.moments, {LovingMoment.celebrating, LovingMoment.everyday});
  });

  testWidgets('the editor starts from the current answers', (t) async {
    t.view.physicalSize = const Size(1170, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    LoveLanguageResult? saved;
    await t.pumpWidget(_app(LoveLanguageQuizScreen(
      initial: _v2,
      save: (r) async => saved = r,
      onSaved: (_) {},
    )));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pump();
    expect(saved!.ratings, _v2.ratings);
    expect(saved!.moments, _v2.moments);
  });

  // Owner 2026-12-17: the same icon header as the other quizzes, above
  // the card; the title once, there, not in the bar too.
  testWidgets('an icon header above the card, as the other quizzes',
      (t) async {
    t.view.physicalSize = const Size(1170, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(LoveLanguageQuizScreen(
      save: (_) async {},
      onSaved: (_) {},
    )));
    await t.pumpAndSettle();
    final header = find.byType(InfoRowWidget);
    expect(header, findsOneWidget);
    final row = t.widget<InfoRowWidget>(header);
    expect(row.title, 'What feels loving');
    expect(row.icon, Icons.volunteer_activism_outlined);
    expect(find.text('What feels loving'), findsOneWidget);
    expect(
      t.getBottomLeft(header).dy,
      lessThan(t.getTopLeft(find.byType(CardInkWell).first).dy),
    );
  });

  test('several moments read as one sentence', () {
    expect(
      lovingMomentsSentence(_en, {
        LovingMoment.everyday,
        LovingMoment.stressed,
        LovingMoment.celebrating,
      }),
      'Especially when stressed, when celebrating and every day.',
    );
    expect(
      lovingMomentsSentence(_en, {LovingMoment.sad, LovingMoment.stressed}),
      'Especially when stressed and when sad.',
    );
  });

  // Owner 2026-12-17: the framework line is centred and sits with the card
  // (more room above it than below).
  testWidgets('the framework line: centred, close to the card', (t) async {
    t.view.physicalSize = const Size(1170, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(LoveLanguageQuizScreen(
      save: (_) async {},
      onSaved: (_) {},
    )));
    await t.pumpAndSettle();
    final note = find.text(_en.quiz_frameworkNote);
    expect(t.widget<Text>(note).textAlign, TextAlign.center);
    final above =
        t.getTopLeft(note).dy - t.getBottomLeft(find.byType(InfoRowWidget)).dy;
    final below =
        t.getTopLeft(find.byType(CardInkWell).first).dy -
        t.getBottomLeft(note).dy;
    expect(above, greaterThan(below));
  });

  // Owner 2026-12-17: an example under each way, so "Help" and "Small
  // gifts" mean the same thing to everyone.
  testWidgets('each way has a short example under it', (t) async {
    t.view.physicalSize = const Size(1170, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(LoveLanguageQuizScreen(
      save: (_) async {},
      onSaved: (_) {},
    )));
    await t.pumpAndSettle();
    for (final way in LovingWay.values) {
      expect(way.exampleFor(_en), isNotEmpty, reason: way.key);
      final label = t.getBottomLeft(find.text(way.labelFor(_en))).dy;
      final example = t.getTopLeft(find.text(way.exampleFor(_en))).dy;
      final first = t
          .getTopLeft(find.byKey(ValueKey('loving-${way.key}-notReally')))
          .dy;
      expect(example, greaterThanOrEqualTo(label), reason: way.key);
      expect(example, lessThan(first), reason: way.key);
    }
  });

  // Owner 2026-12-17: a quiet line says why Save waits, then how far along.
  testWidgets('a line above Save: rate one to save, then N of 5 rated',
      (t) async {
    t.view.physicalSize = const Size(1170, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(LoveLanguageQuizScreen(
      save: (_) async {},
      onSaved: (_) {},
    )));
    await t.pumpAndSettle();
    expect(find.text('Rate at least one to save'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('loving-words-aLot')));
    await t.pump();
    expect(find.text('1 of 5 rated'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('loving-help-aLittle')));
    await t.pump();
    expect(find.text('2 of 5 rated'), findsOneWidget);
    expect(
      t.getBottomLeft(find.text('2 of 5 rated')).dy,
      lessThanOrEqualTo(t.getTopLeft(find.text('Save')).dy),
    );
  });

  // Owner 2026-12-17: changing your answers analyses nothing, so no
  // analysing screen; the first time keeps it.
  testWidgets('changing your answers skips the analysing screen', (t) async {
    t.view.physicalSize = const Size(1170, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(LoveLanguageQuizScreen(
      initial: _v2,
      save: (_) => Future<void>.delayed(const Duration(seconds: 1)),
      onSaved: (_) {},
    )));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pump();
    expect(find.byType(QuizProcessingView), findsNothing);
    expect(find.text('What feels loving'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    await t.pump();
  });

  // Owner 2026-12-16: every answer, from Words to Especially, in one card.
  testWidgets('the answers sit in one card', (t) async {
    t.view.physicalSize = const Size(1170, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(LoveLanguageQuizScreen(
      save: (r) async {},
      onSaved: (_) {},
    )));
    await t.pumpAndSettle();
    final card = find.ancestor(
      of: find.text('Words'),
      matching: find.byType(CardInkWell),
    );
    expect(card, findsOneWidget);
    for (final inside in [
      find.text('Small gifts'),
      find.text('Especially (optional)'),
      find.text('Everyday'),
    ]) {
      expect(find.descendant(of: card, matching: inside), findsOneWidget);
    }
    // The intro stays above it, outside.
    expect(
      find.descendant(
        of: card,
        matching: find.text('Based on a popular framework, not a science.'),
      ),
      findsNothing,
    );
  });

  // Owner 2026-12-16: a haptic when each rating is chosen, as the chips.
  testWidgets('choosing a rating gives the light tap', (t) async {
    t.view.physicalSize = const Size(1170, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final haptics = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await t.pumpWidget(_app(LoveLanguageQuizScreen(
      save: (r) async {},
      onSaved: (_) {},
    )));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('loving-words-aLot')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('loving-time-aLittle')));
    await t.pump();
    expect(haptics, ['HapticFeedbackType.lightImpact', 'HapticFeedbackType.lightImpact']);
  });

  testWidgets('Close goes back one step, not to the root (final review M-3)', (t) async {
    final nav = GlobalKey<NavigatorState>();
    await t.pumpWidget(ProviderScope(
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorKey: nav, home: const Text('Home')),
      ),
    ));
    nav.currentState!.push(MaterialPageRoute(builder: (_) => const Scaffold(body: Text('Profile'))));
    await t.pumpAndSettle();
    nav.currentState!.push(MaterialPageRoute(builder: (_) => LoveLanguageResultScreen(result: _v2)));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(find.text('Profile'), findsOneWidget);
  });
}
