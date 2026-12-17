import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_reveal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host({
  required bool reveal,
  bool reduceMotion = false,
  VoidCallback? onRevealed,
}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          disableAnimations: reduceMotion,
        ),
        child: Scaffold(
          body: QuizResultReveal(
            icon: Icons.all_inclusive,
            eyebrow: 'Your attachment style',
            title: 'Secure',
            subtitle: 'Steady and open.',
            reveal: reveal,
            onRevealed: onRevealed,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('just finished: the deck folds, flips to the result, petals once',
      (t) async {
    var revealed = 0;
    await t.pumpWidget(_host(reveal: true, onRevealed: () => revealed++));

    // Starts as the deck: the card's back with two cards under it.
    expect(find.byKey(const ValueKey('reveal-back')), findsOneWidget);
    expect(find.byKey(const ValueKey('reveal-peek-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('reveal-peek-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('reveal-face')), findsNothing);
    expect(revealed, 0);

    await t.pump(const Duration(milliseconds: 1300));
    await t.pump();

    // Face up: the result, the deck folded away, petals blooming.
    expect(find.byKey(const ValueKey('reveal-back')), findsNothing);
    expect(find.byKey(const ValueKey('reveal-peek-1')), findsNothing);
    expect(find.text('Secure'), findsOneWidget);
    expect(find.text('Your attachment style'), findsOneWidget);
    expect(find.text('Steady and open.'), findsOneWidget);
    expect(find.byType(PetalBloom), findsOneWidget);
    expect(revealed, 1);

    await t.pump(const Duration(seconds: 3));
    expect(revealed, 1);
  });

  testWidgets('opened again later: face up at once, no fold, no petals',
      (t) async {
    var revealed = 0;
    await t.pumpWidget(_host(reveal: false, onRevealed: () => revealed++));
    await t.pump();

    expect(find.text('Secure'), findsOneWidget);
    expect(find.byKey(const ValueKey('reveal-back')), findsNothing);
    expect(find.byKey(const ValueKey('reveal-peek-1')), findsNothing);
    expect(find.byType(PetalBloom), findsNothing);
    expect(revealed, 1);
  });

  testWidgets('reduce motion: face up at once, no petals', (t) async {
    var revealed = 0;
    await t.pumpWidget(
      _host(reveal: true, reduceMotion: true, onRevealed: () => revealed++),
    );
    await t.pump();

    expect(find.text('Secure'), findsOneWidget);
    expect(find.byKey(const ValueKey('reveal-back')), findsNothing);
    expect(find.byType(PetalBloom), findsNothing);
    expect(revealed, 1);
  });

  testWidgets('screen readers hear the result once it is face up', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_host(reveal: false));
    await t.pump();
    expect(
      find.bySemanticsLabel(RegExp('Your attachment style.*Secure')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('the card reads centred', (t) async {
    await t.pumpWidget(_host(reveal: false));
    await t.pump();
    final card = t.getRect(find.byKey(const ValueKey('reveal-face')));
    for (final text in ['Your attachment style', 'Secure', 'Steady and open.']) {
      final w = t.widget<Text>(find.text(text));
      expect(w.textAlign, TextAlign.center, reason: text);
      expect(t.getCenter(find.text(text)).dx, closeTo(card.center.dx, 1),
          reason: text);
    }
  });
}
