// Owner 2026-12-16: when a quiz opens, the cards rise from the bottom one
// after another (the back card first, the question card last), the reverse
// of the drop on Next. No shake. Reduce motion: the stack is simply there.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/utils/animations/shake_transition.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/features/quiz/presentation/screens/attachment_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_question_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _open(
  WidgetTester t, {
  bool reduceMotion = false,
  Size size = const Size(390, 844),
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  if (reduceMotion) {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await t.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) => const MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
              home: AttachmentQuizScreen(quizType: 'attachment'),
            ),
      ),
    ),
  );
}

double _cardTop(WidgetTester t) =>
    t.getTopLeft(find.byType(QuizQuestionCard)).dy;

void main() {
  testWidgets('no shake on the question card', (t) async {
    await _open(t);
    await t.pumpAndSettle();
    expect(find.byType(ShakeTransition), findsNothing);
  });

  testWidgets('the question card rises from the bottom last, then rests', (
    t,
  ) async {
    await _open(t);
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    final early = _cardTop(t);
    await t.pumpAndSettle();
    final rest = _cardTop(t);
    // Early on the question card is still below the screen: the back
    // cards come up first.
    expect(early, greaterThan(844));
    expect(rest, lessThan(844));
    // And it arrives within a short moment.
    expect(rest, lessThan(early));
  });

  testWidgets('reduce motion: the stack is simply there', (t) async {
    await _open(t, reduceMotion: true);
    await t.pump();
    final first = _cardTop(t);
    await t.pumpAndSettle();
    expect(first, _cardTop(t));
  });

  // Owner 2026-12-16 (looks): Next sits at the foot of the card; the front
  // card has the app's raised-card elevation; the back cards are solid with
  // their own shadow, so the stack reads.
  testWidgets('Next is pinned to the foot of the card', (t) async {
    // A tall phone leaves room in the card; Next still sits at its foot
    // rather than under the scale with empty card below.
    await _open(t, size: const Size(390, 1000));
    await t.pumpAndSettle();
    final card = t.getRect(find.byType(CardInkWell));
    final next = t.getRect(find.text('Next'));
    expect(card.bottom - next.bottom, lessThan(80));
  });

  testWidgets('the front card uses the raised-card elevation', (t) async {
    await _open(t);
    await t.pumpAndSettle();
    expect(t.widget<CardInkWell>(find.byType(CardInkWell)).elevation, isNull);
  });

  testWidgets('the back cards are solid, each with a shadow', (t) async {
    await _open(t);
    await t.pumpAndSettle();
    final peeks = find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).boxShadow != null &&
          w.key is ValueKey<String> &&
          (w.key as ValueKey<String>).value.startsWith('deck-peek-'),
    );
    expect(peeks, findsNWidgets(3));
    for (final o in t.widgetList<Opacity>(
      find.ancestor(of: peeks, matching: find.byType(Opacity)),
    )) {
      expect(o.opacity, 1);
    }
  });

  testWidgets('each back card casts a shadow onto the one behind it', (
    t,
  ) async {
    await _open(t);
    await t.pumpAndSettle();
    for (var d = 1; d <= 3; d++) {
      _castsUp(_shadowsOf(t, find.byKey(ValueKey<String>('deck-peek-$d'))));
    }
  });

  testWidgets('the question card casts a shadow onto the first back card', (
    t,
  ) async {
    await _open(t);
    await t.pumpAndSettle();
    _castsUp(_shadowsOf(t, find.byKey(const ValueKey('deck-front-shadow'))));
  });

  testWidgets('no back card shows under the question card', (t) async {
    await _open(t);
    await t.pumpAndSettle();
    final front = t.getRect(
      find.descendant(
        of: find.byType(CardInkWell),
        matching: find.byType(Material),
      ).first,
    );
    for (var d = 1; d <= 3; d++) {
      final peek = t.getRect(find.byKey(ValueKey<String>('deck-peek-$d')));
      expect(peek.bottom, lessThanOrEqualTo(front.bottom));
    }
  });
}

// Owner 2026-12-16 (round 2): each card casts a little shadow onto the card
// behind it (upward, onto the visible strip), and no back card shows under
// the front card's bottom edge.
List<BoxShadow> _shadowsOf(WidgetTester t, Finder f) =>
    (t.widget<DecoratedBox>(f).decoration as BoxDecoration).boxShadow ?? [];

void _castsUp(List<BoxShadow> shadows) {
  expect(
    shadows.any((s) => s.offset.dy < 0 && s.color.a >= 0.08),
    isTrue,
    reason: 'needs a shadow cast upward onto the card behind',
  );
}
