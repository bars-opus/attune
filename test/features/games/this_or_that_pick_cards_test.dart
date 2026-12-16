import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_pick_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Choosing in This or That (owner 2026-12-13): two playing cards, THIS
/// and THAT, leaning with their feet toward each other, and OR in the gap
/// the lean leaves between their heads.
void main() {
  Widget host({
    String? picked,
    ValueChanged<String>? onPick,
    double width = 335,
    double textScale = 1,
    String optionA = 'Early morning',
    String optionB = 'Late night',
    bool reduceMotion = false,
  }) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: reduceMotion,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: width,
              child: ThisOrThatPickCards(
                questionText: 'Are you an early bird or a night owl?',
                optionA: optionA,
                optionB: optionB,
                emojiA: '🌅',
                emojiB: '🌙',
                picked: picked,
                onPick: onPick,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  final cardA = find.byKey(const Key('tot-card-a'));
  final cardB = find.byKey(const Key('tot-card-b'));
  final or = find.byKey(const Key('tot-or'));

  /// A corner of a card as it is drawn, lean and all.
  Offset corner(WidgetTester tester, Finder card, Alignment at) {
    final box = tester.renderObject<RenderBox>(card);
    return box.localToGlobal(at.alongSize(box.size));
  }

  /// The middle of a card as it is drawn.
  Offset middle(WidgetTester tester, Finder card) =>
      corner(tester, card, Alignment.center);

  /// How far a card's head is from level: nothing when it stands straight.
  double tilt(WidgetTester tester, Finder card) =>
      (corner(tester, card, Alignment.topLeft).dy -
              corner(tester, card, Alignment.topRight).dy)
          .abs();

  group('the deal (owner 2026-12-14)', () {
    testWidgets('a new question\'s cards start together and upright, then '
        'fan out to their lean', (tester) async {
      await tester.pumpWidget(host());

      // Together: one on the other in the middle, standing nearly straight.
      final apartAtFirst =
          (middle(tester, cardB).dx - middle(tester, cardA).dx).abs();
      expect(apartAtFirst, lessThan(24));
      expect(tilt(tester, cardA), lessThan(3));
      expect(tilt(tester, cardB), lessThan(3));
      expect(tester.widget<Opacity>(find.byKey(const Key('tot-or-in'))).opacity,
          0);

      await tester.pumpAndSettle();

      // Dealt: side by side, each leaning.
      expect(
        middle(tester, cardB).dx - middle(tester, cardA).dx,
        greaterThan(120),
      );
      expect(tilt(tester, cardA), greaterThan(8));
      expect(tilt(tester, cardB), greaterThan(8));
      expect(tester.widget<Opacity>(find.byKey(const Key('tot-or-in'))).opacity,
          1);
    });

    testWidgets('the next question deals again', (tester) async {
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      await tester.pumpWidget(host(optionA: 'Tea', optionB: 'Coffee'));
      await tester.pump();

      expect(
        (middle(tester, cardB).dx - middle(tester, cardA).dx).abs(),
        lessThan(24),
      );
      await tester.pumpAndSettle();
      expect(
        middle(tester, cardB).dx - middle(tester, cardA).dx,
        greaterThan(120),
      );
    });

    testWidgets('a pick does not deal the cards again', (tester) async {
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      await tester.pumpWidget(host(picked: 'a'));
      await tester.pump();

      expect(
        middle(tester, cardB).dx - middle(tester, cardA).dx,
        greaterThan(120),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('a pick lifts its card, then the two gather together '
        '(owner 2026-12-14)', (tester) async {
      await tester.pumpWidget(host(onPick: (_) {}));
      await tester.pumpAndSettle();

      await tester.pumpWidget(host(picked: 'b', onPick: (_) {}));
      // The lift shows first: still apart.
      await tester.pump(const Duration(milliseconds: 120));
      expect(
        middle(tester, cardB).dx - middle(tester, cardA).dx,
        greaterThan(120),
      );

      await tester.pumpAndSettle();
      expect(
        (middle(tester, cardB).dx - middle(tester, cardA).dx).abs(),
        lessThan(24),
      );
      expect(tester.widget<Opacity>(find.byKey(const Key('tot-or-in'))).opacity,
          0);
    });

    testWidgets('tapping the card already picked gathers them too', (
      tester,
    ) async {
      String? tapped;
      await tester.pumpWidget(host(picked: 'a', onPick: (s) => tapped = s));
      await tester.pumpAndSettle();

      await tester.tap(cardA);
      await tester.pumpAndSettle();
      expect(tapped, 'a');
      expect(
        (middle(tester, cardB).dx - middle(tester, cardA).dx).abs(),
        lessThan(24),
      );
    });

    testWidgets('gathered, the picked card lies on top', (tester) async {
      await tester.pumpWidget(host(onPick: (_) {}));
      await tester.pumpAndSettle();
      await tester.pumpWidget(host(picked: 'a', onPick: (_) {}));
      await tester.pumpAndSettle();
      expect(
        (middle(tester, cardB).dx - middle(tester, cardA).dx).abs(),
        lessThan(24),
      );

      // The card hit in the middle of the pile is the picked one.
      String? tapped;
      await tester.pumpWidget(host(picked: 'a', onPick: (s) => tapped = s));
      await tester.tapAt(middle(tester, cardA));
      expect(tapped, 'a');
    });

    testWidgets('with reduced motion a pick does not gather', (tester) async {
      await tester.pumpWidget(host(reduceMotion: true, onPick: (_) {}));
      await tester.pumpWidget(
        host(picked: 'a', reduceMotion: true, onPick: (_) {}),
      );
      await tester.pumpAndSettle();

      expect(
        middle(tester, cardB).dx - middle(tester, cardA).dx,
        greaterThan(120),
      );
    });

    testWidgets('with reduced motion the cards are already dealt', (
      tester,
    ) async {
      await tester.pumpWidget(host(reduceMotion: true));

      expect(
        middle(tester, cardB).dx - middle(tester, cardA).dx,
        greaterThan(120),
      );
      expect(tilt(tester, cardA), greaterThan(8));
      expect(tester.widget<Opacity>(find.byKey(const Key('tot-or-in'))).opacity,
          1);
    });
  });

  testWidgets('the question and both answers show from the start', (
    tester,
  ) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    expect(find.text('Are you an early bird or a night owl?'), findsOneWidget);
    expect(find.descendant(of: cardA, matching: find.text('THIS')), findsOne);
    expect(
      find.descendant(of: cardA, matching: find.text('Early morning')),
      findsOne,
    );
    expect(find.descendant(of: cardB, matching: find.text('THAT')), findsOne);
    expect(
      find.descendant(of: cardB, matching: find.text('Late night')),
      findsOne,
    );
    expect(find.descendant(of: or, matching: find.text('OR')), findsOne);
  });

  testWidgets('the cards lean feet together, heads apart, and never cross', (
    tester,
  ) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    final aTop = corner(tester, cardA, Alignment.topRight);
    final aFoot = corner(tester, cardA, Alignment.bottomRight);
    final bTop = corner(tester, cardB, Alignment.topLeft);
    final bFoot = corner(tester, cardB, Alignment.bottomLeft);

    // Each foot is nearer the middle than its head.
    expect(aFoot.dx, greaterThan(aTop.dx + 8));
    expect(bFoot.dx, lessThan(bTop.dx - 8));
    // The same lean each way.
    expect(
      aFoot.dx - aTop.dx,
      moreOrLessEquals(bTop.dx - bFoot.dx, epsilon: 0.5),
    );
    // The feet come close and do not cross.
    expect(bFoot.dx - aFoot.dx, inInclusiveRange(2, 16));
    // The heads leave the gap OR sits in.
    expect(bTop.dx - aTop.dx, greaterThan(36));
  });

  testWidgets('OR sits between the heads of the cards, inside the gap', (
    tester,
  ) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    final badge = tester.getRect(or);
    final aTop = corner(tester, cardA, Alignment.topRight);
    final bTop = corner(tester, cardB, Alignment.topLeft);
    final aFoot = corner(tester, cardA, Alignment.bottomRight);

    expect(badge.center.dx, moreOrLessEquals((aTop.dx + bTop.dx) / 2));
    // In the top part of the cards, where the gap is.
    expect(badge.top, greaterThanOrEqualTo(aTop.dy - 1));
    expect(badge.bottom, lessThan(aTop.dy + (aFoot.dy - aTop.dy) / 3));
    // Clear of both cards' edges at its own height.
    double edgeAt(Offset top, Offset foot, double y) =>
        top.dx + (foot.dx - top.dx) * (y - top.dy) / (foot.dy - top.dy);
    final bFoot = corner(tester, cardB, Alignment.bottomLeft);
    expect(badge.left, greaterThan(edgeAt(aTop, aFoot, badge.bottom)));
    expect(badge.right, lessThan(edgeAt(bTop, bFoot, badge.bottom)));
  });

  testWidgets('each card reports which choice it is', (tester) async {
    final picks = <String>[];
    await tester.pumpWidget(host(onPick: picks.add));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Early morning'));
    await tester.tap(find.text('THAT'));
    expect(picks, ['a', 'b']);
  });

  testWidgets('OR is not a choice, and not a way to un-answer', (tester) async {
    final picks = <String>[];
    await tester.pumpWidget(host(picked: 'a', onPick: picks.add));
    await tester.pumpAndSettle();

    await tester.tap(find.text('OR'), warnIfMissed: false);
    expect(picks, isEmpty);
  });

  testWidgets('with no handler the cards take no taps', (tester) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.text('THIS'), warnIfMissed: false);
    await tester.tap(find.text('THAT'), warnIfMissed: false);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the picked card takes its colour; the other keeps its paper', (
    tester,
  ) async {
    Color face(String side) =>
        (tester
                    .widget<AnimatedContainer>(
                      find.byKey(Key('tot-card-$side-face')),
                    )
                    .decoration!
                as BoxDecoration)
            .color!;

    await tester.pumpWidget(host(onPick: (_) {}));
    await tester.pumpAndSettle();
    final paper = face('a');
    expect(face('b'), paper);

    late ThisOrThatPalette palette;
    await tester.pumpWidget(host(picked: 'a', onPick: (_) {}));
    await tester.pumpAndSettle();
    palette = ThisOrThatPalette.of(tester.element(cardA));
    expect(face('a'), palette.thisColor);
    expect(face('b'), paper);

    await tester.pumpWidget(host(picked: 'b', onPick: (_) {}));
    await tester.pumpAndSettle();
    expect(face('a'), paper);
    expect(face('b'), palette.thatColor);
  });

  testWidgets('a screen reader hears each card as a button, with its answer, '
      'and which one is picked', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(picked: 'a', onPick: (_) {}));
    await tester.pumpAndSettle();

    final a = tester.getSemantics(cardA);
    final b = tester.getSemantics(cardB);
    expect(a.label, 'This: Early morning');
    expect(b.label, 'That: Late night');
    expect(a.hasFlag(SemanticsFlag.isButton), isTrue);
    expect(a.hasFlag(SemanticsFlag.isSelected), isTrue);
    expect(b.hasFlag(SemanticsFlag.isSelected), isFalse);
    handle.dispose();
  });

  for (final (width, scale) in [(280.0, 1.0), (335.0, 1.0), (280.0, 2.0)]) {
    testWidgets('long answers fit their cards at $width wide, text ${scale}x', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          width: width,
          textScale: scale,
          optionA: 'A long quiet evening with absolutely nothing in it',
          optionB: 'Somewhere loud enough to stop me thinking at all',
          onPick: (_) {},
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Every word of each answer is inside its card.
      for (final (card, text) in [
        (cardA, 'A long quiet evening with absolutely nothing in it'),
        (cardB, 'Somewhere loud enough to stop me thinking at all'),
      ]) {
        final cardBox = tester.renderObject<RenderBox>(card);
        final words = tester.renderObject<RenderBox>(find.text(text));
        final topLeft = cardBox.globalToLocal(
          words.localToGlobal(Offset.zero),
        );
        final bottomRight = cardBox.globalToLocal(
          words.localToGlobal(words.size.bottomRight(Offset.zero)),
        );
        expect(topLeft.dx, greaterThanOrEqualTo(0));
        expect(topLeft.dy, greaterThanOrEqualTo(0));
        expect(bottomRight.dx, lessThanOrEqualTo(cardBox.size.width + 0.5));
        expect(bottomRight.dy, lessThanOrEqualTo(cardBox.size.height + 0.5));
        // And said in full.
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(text),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
      }
    });
  }
}
