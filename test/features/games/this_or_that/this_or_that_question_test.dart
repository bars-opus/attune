import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/question_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_pick_cards.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import 'support/this_or_that_fakes.dart';

/// This or That's question: the card in tiles, its feedback through the
/// shell, and the first-time tutorial over it.
void main() {
  // Real glyph widths: whether a tutorial step fits its bubble on a small
  // phone depends on them.
  setUpAll(loadGameTestFonts);

  const firstStep = 'Tap the THIS card or the THAT card to choose.';
  const lastStep = 'When you have both locked in, every answer turns over.';
  const step2 =
      'Answer all ten, then lock them in. Ama sees nothing until you have '
      'both locked in.';

  /// What the question handed on: each pick, in order.
  final picks = <String>[];
  setUp(picks.clear);
  final seenCoach = {GameCoachStore.key('this_or_that'): true};

  QuestionScreen question({
    String partnerName = 'Ama',
    String questionText = 'Friday night: stay in or go out?',
    Key? key,
  }) => QuestionScreen(
    key: key,
    roundId: 'round-3',
    questionText: questionText,
    optionA: 'Stay in',
    optionB: 'Go out',
    emojiA: '🛋️',
    emojiB: '✨',
    roundNumber: 3,
    totalRounds: 10,
    tone: 'playful',
    partnerName: partnerName,
    picked: null,
    onPick: picks.add,
    partnerLockedIn: false,
  );

  Future<void> pump(
    WidgetTester tester, {
    Map<String, Object>? stored,
    FakeSoundService? sounds,
    FakeHaptics? haptics,
    Widget? screen,
    Size surface = phone,
    FakeViewPadding? padding,
    bool reduceMotion = true,
    ThemeData? theme,
  }) async {
    useSurface(tester, surface);
    if (padding != null) tester.view.padding = padding;
    final repository = MockThisOrThatRepository();
    when(
      () => repository.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        choice: any(named: 'choice'),
        isPartnerA: any(named: 'isPartnerA'),
      ),
    ).thenAnswer((_) async {});
    await tester.pumpWidget(
      gameHost(
        screen ?? question(),
        prefs: await testPrefs(stored ?? seenCoach),
        sound: sounds,
        haptics: haptics,
        reduceMotion: reduceMotion,
        overrides: [
          thisOrThatRepositoryProvider.overrideWithValue(repository),
          thisOrThatAnswerOutboxProvider.overrideWithValue(
            MemoryAnswerOutbox(),
          ),
          currentUserIdProvider.overrideWithValue('user-a'),
        ],
        theme: theme,
      ),
    );
    // One frame to build, one for the tutorial's measurement to land.
    await tester.pump();
    await tester.pumpAndSettle();
  }

  final cardThis = find.byKey(const Key('tot-card-a'));
  final cardThat = find.byKey(const Key('tot-card-b'));

  /// The heads of the two cards (THIS, OR, THAT): what the tutorial points
  /// at, and what has to stay free to tap while it shows.
  Rect tabRow(WidgetTester tester) =>
      tester.getRect(find.byKey(const Key('tot-heads')));

  /// How high a card stands: its middle, which the lean does not move.
  double height(WidgetTester tester, Finder card) => tester.getCenter(card).dy;

  /// Every piece of text of the question and its two cards, with how well
  /// it reads on what it is drawn on, and the bar it has to clear.
  ///
  /// The surface is the nearest painted box above the words -- a card's
  /// face, or OR's disc -- read from what is built, not from the palette,
  /// so a face that drew one colour while the card thought another would be
  /// caught. The question is on no box: it is large type on the game's
  /// colour, which has the large-type bar. Emoji are left out: they are
  /// drawn in their own colours, whatever the style says.
  List<({String text, double contrast, double bar})> inkOnCard(
    WidgetTester tester,
  ) {
    final found = <({String text, double contrast, double bar})>[];
    final texts = find.descendant(
      of: find.byType(ThisOrThatPickCards),
      matching: find.byType(RichText),
    );
    for (final element in texts.evaluate()) {
      final rich = element.widget as RichText;
      final text = rich.text.toPlainText();
      if (!RegExp('[A-Za-z]').hasMatch(text)) continue;

      Color? surface;
      element.visitAncestorElements((ancestor) {
        final widget = ancestor.widget;
        if (widget is ThisOrThatPickCards) return false;
        if (widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color != null) {
          surface = (widget.decoration as BoxDecoration).color;
          return false;
        }
        return true;
      });
      final onColour = surface == null;
      final under = surface ?? thisOrThatTheme.primary;
      final ink = rich.text.style!.color!;
      found.add((
        text: text,
        contrast: contrast(Color.alphaBlend(ink, under), under),
        bar: onColour ? 3.0 : 4.5,
      ));
    }
    return found;
  }

  /// The face of the card for [side] ('a' or 'b'), as built.
  Color faceColour(WidgetTester tester, String side) =>
      (tester
                  .widget<AnimatedContainer>(
                    find.byKey(Key('tot-card-$side-face')),
                  )
                  .decoration!
              as BoxDecoration)
          .color!;

  testWidgets('with sound switched off in settings, choosing is silent', (
    tester,
  ) async {
    // The control is this_or_that_question_ui_test's 'a pick gives
    // feedback and submits the option key', where the same tap plays
    // gameTap.
    final sounds = FakeSoundService();
    final haptics = FakeHaptics();
    await pump(
      tester,
      stored: {...seenCoach, GamePrefsNotifier.soundKey: false},
      sounds: sounds,
      haptics: haptics,
    );

    await tester.tap(find.text('THAT'));
    await tester.pump();

    // The tap landed, and the feel it still has says the feedback ran.
    expect(picks.last, 'b');
    expect(haptics.selectionCount, 1);
    expect(sounds.played, isEmpty);
  });

  testWidgets('with vibration switched off in settings, choosing is still', (
    tester,
  ) async {
    // The control is 'a pick gives feedback', where the same tap gives a
    // selection tick.
    final sounds = FakeSoundService();
    final haptics = FakeHaptics();
    await pump(
      tester,
      stored: {...seenCoach, GamePrefsNotifier.hapticsKey: false},
      sounds: sounds,
      haptics: haptics,
    );

    await tester.tap(find.text('THAT'));
    await tester.pump();

    // The tap landed, and the sound it still makes says the feedback ran.
    expect(picks, ['b']);
    expect(sounds.played, [AppSound.gameTap]);
    expect(haptics.selectionCount, 0);
    expect(haptics.lightCount, 0);
    expect(haptics.mediumCount, 0);
  });

  testWidgets('a first-time player is walked through it', (tester) async {
    await pump(tester, stored: const {});

    expect(find.text(firstStep), findsOneWidget);
    // No ring round the cards, and no hand on its corner (owner
    // 2026-12-14): the bubble sits under the cards it talks about.
    expect(find.byKey(const ValueKey('game-coach-ring')), findsNothing);
    expect(find.byIcon(Icons.touch_app_rounded), findsNothing);

    // Every step points at the cards' heads (all at once: there is no
    // lock button on a question), so the bubble stays clear of them.
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text(step2), findsOneWidget);
    expect(find.byKey(const ValueKey('game-coach-ring')), findsNothing);
    expect(
      tester.getRect(find.byType(GameCoachBubble)).overlaps(tabRow(tester)),
      isFalse,
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text(lastStep), findsOneWidget);
    expect(find.byKey(const ValueKey('game-coach-ring')), findsNothing);
    expect(
      tester.getRect(find.byType(GameCoachBubble)).overlaps(tabRow(tester)),
      isFalse,
    );
  });

  testWidgets('the game can be played with the tutorial still up', (
    tester,
  ) async {
    await pump(tester, stored: const {});
    expect(find.text(firstStep), findsOneWidget);

    await tester.tap(find.text('THAT'));
    await tester.pump();

    expect(picks.last, 'b');
    expect(find.text(firstStep), findsOneWidget);
  });

  testWidgets('How to play in settings replays the tutorial', (tester) async {
    await pump(tester);
    // The control for the step showing below.
    expect(find.text(firstStep), findsNothing);
    expect(
      find.text('Your answers stay hidden until you have both locked in.'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How to play'));
    await tester.pumpAndSettle();

    expect(find.byType(GameSettingsSheet), findsNothing);
    expect(find.textContaining('There are no wrong answers.'), findsNothing);
    expect(find.text(firstStep), findsOneWidget);
    expect(find.byType(GameCoachBubble), findsOneWidget);
  });

  testWidgets('the hidden-answers line says nobody sees until both lock in', (
    tester,
  ) async {
    await pump(tester);

    expect(
      find.text('Your answers stay hidden until you have both locked in.'),
      findsOneWidget,
    );
    expect(find.textContaining('both of you'), findsNothing);
  });

  testWidgets('without a name, the words say "your partner"', (tester) async {
    // 'Partner' is what the router passes when no name could be found.
    await pump(
      tester,
      stored: const {},
      screen: question(partnerName: 'Partner'),
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Answer all ten, then lock them in. Your partner sees nothing until '
        'you have both locked in.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Partner sees'), findsNothing);
    expect(find.textContaining('both of you'), findsNothing);
  });

  testWidgets('the picked card stands up from the other, in its colour', (
    tester,
  ) async {
    await pump(tester);
    final paper = faceColour(tester, 'a');
    expect(faceColour(tester, 'b'), paper);
    expect(
      height(tester, cardThis),
      moreOrLessEquals(height(tester, cardThat), epsilon: 0.5),
    );

    await tester.tap(find.text('THIS'));
    await tester.pumpAndSettle();
    expect(faceColour(tester, 'a'), isNot(paper));
    expect(faceColour(tester, 'b'), paper);
    expect(
      height(tester, cardThis),
      lessThan(height(tester, cardThat) - 4),
    );
  });

  testWidgets('ink on a chosen card is readable on both option colours', (
    tester,
  ) async {
    final checked = <String>[];
    for (final (tab, option) in [('THIS', 'Stay in'), ('THAT', 'Go out')]) {
      await pump(tester, screen: question(key: ValueKey(tab)));
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();

      final card = faceColour(tester, tab == 'THIS' ? 'a' : 'b');
      expect(
        card,
        isNot(faceColour(tester, tab == 'THIS' ? 'b' : 'a')),
        reason: 'the card did not take its colour',
      );
      final ink =
          tester
              .widget<RichText>(
                find.descendant(
                  of: find.text(option),
                  matching: find.byType(RichText),
                ),
              )
              .text
              .style!
              .color!;
      expect(contrast(ink, card), greaterThanOrEqualTo(4.5), reason: tab);
      checked.add(tab);
    }
    expect(checked, ['THIS', 'THAT']);
  });

  testWidgets('every word of the question and its cards can be read, before '
      'and after a choice', (tester) async {
    final names = <String, List<String>>{};
    for (final tab in [null, 'THIS', 'THAT']) {
      final state = tab ?? 'question';
      await pump(tester, screen: question(key: ValueKey(state)));
      if (tab != null) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
      }

      final ink = inkOnCard(tester);
      expect(ink, isNotEmpty);
      names[state] = [for (final piece in ink) piece.text];
      expect(
        ink
            .where((piece) => piece.contrast < piece.bar)
            .map(
              (piece) => '${piece.text} (${piece.contrast.toStringAsFixed(2)})',
            ),
        isEmpty,
        reason: state,
      );
    }

    // Both answers are on their cards from the start; each card says its
    // word at its head and again, upside down, at its foot.
    const asked = 'Friday night: stay in or go out?';
    for (final state in ['question', 'THIS', 'THAT']) {
      expect(
        names[state],
        unorderedEquals([
          asked,
          'THIS',
          'THIS',
          'OR',
          'THAT',
          'THAT',
          'Stay in',
          'Go out',
        ]),
        reason: state,
      );
    }
  });

  for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
    testWidgets('every tutorial step fits its bubble on a 320 px phone'
        '${fitThemeSuffix(themeName, theme)}', (tester) async {
      final shown = <String>[];
      for (final name in ['Ama', 'Partner']) {
        await pump(
          tester,
          stored: const {},
          screen: question(partnerName: name, key: ValueKey(name)),
          surface: const Size(320, 568),
          theme: theme,
        );

        for (var step = 0; step < 3; step++) {
          final bubble = find.byType(GameCoachBubble);
          expect(bubble, findsOneWidget);
          shown.add(tester.widget<GameCoachBubble>(bubble).text);

          // The words are in a scroll view that gives way when space is
          // short: fitting means it has nothing to scroll.
          final scroll = find.descendant(
            of: bubble,
            matching: find.byType(Scrollable),
          );
          expect(scroll, findsOneWidget);
          final position = tester.state<ScrollableState>(scroll).position;
          expect(position.maxScrollExtent, 0, reason: shown.last);
          expect(tester.takeException(), isNull);

          final action = step < 2 ? 'Next' : 'Got it';
          final screenRect = Offset.zero & const Size(320, 568);
          expect(
            screenRect.contains(tester.getRect(find.text(action)).bottomRight),
            isTrue,
            reason: shown.last,
          );
          await tester.tap(find.text(action));
          await tester.pumpAndSettle();
        }
        expect(find.byType(GameCoachBubble), findsNothing);
      }
      expect(shown, hasLength(6));
    });
  }

  // Phones the tutorial has to work on, with the space a notch and a home
  // bar take on a real one. The 375 x 812 phone without insets is the
  // control: 'the game can be played with the tutorial still up'.
  final phones = <String, (Size, FakeViewPadding?)>{
    '320 x 568': (const Size(320, 568), null),
    '360 x 640': (const Size(360, 640), null),
    '375 x 667': (const Size(375, 667), null),
    '375 x 812 with a notch': (
      const Size(375, 812),
      const FakeViewPadding(top: 47, bottom: 34),
    ),
  };
  for (final (themeName, theme, name, (size, padding)) in [
    for (final themed in fitThemes.entries)
      for (final sized in phones.entries)
        (themed.key, themed.value, sized.key, sized.value),
  ]) {
    for (final step in [1, 2, 3]) {
      testWidgets('on a $name phone, step $step\'s bubble covers neither what '
          'it points at nor the tabs${fitThemeSuffix(themeName, theme)}', (
        tester,
      ) async {
        await pump(
          tester,
          stored: const {},
          surface: size,
          padding: padding,
          theme: theme,
        );
        for (var next = 1; next < step; next++) {
          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();
        }

        final bubble = tester.getRect(find.byType(GameCoachBubble));
        expect(bubble.overlaps(tabRow(tester)), isFalse);
        // Whatever the step points at, the tabs stay clear: they are what
        // the player is being taught to pull.
        expect(bubble.overlaps(tabRow(tester)), isFalse);
        expect(find.byKey(const ValueKey('game-coach-ring')), findsNothing);

        // A missed tap fails the test: THAT has to be reachable.
        await tester.tap(find.text('THAT'));
        await tester.pump();
        expect(picks.last, 'b');
        expect(find.byType(GameCoachBubble), findsOneWidget);
      });
    }
  }

  // Step 2, the longest step: a longer name lengthens it,
  // and a one-line question makes a shorter card, both of which push the
  // tabs and the bubble together on a small phone.
  final step2Cases = <(String, String)>[
    ('Ama', 'Friday night: stay in or go out?'),
    ('Kwame Mensah', 'Friday night: stay in or go out?'),
    ('Partner', 'Tea or coffee?'),
    ('Anastasia-Mariela', 'Tea or coffee?'),
  ];
  test('step 2 has cases to check', () {
    expect(step2Cases, isNotEmpty);
    expect(step2Cases.last.$1.length, 17);
  });
  for (final (themeName, theme, size) in [
    for (final themed in fitThemes.entries)
      for (final size in [
        const Size(320, 568),
        const Size(360, 640),
        const Size(375, 667),
      ])
        (themed.key, themed.value, size),
  ]) {
    for (final (partner, asked) in step2Cases) {
      testWidgets('step 2 on a ${size.width.toInt()} x ${size.height.toInt()} '
          'phone, for $partner and "$asked", keeps clear of the tabs'
          '${fitThemeSuffix(themeName, theme)}', (tester) async {
        await pump(
          tester,
          stored: const {},
          surface: size,
          screen: question(partnerName: partner, questionText: asked),
          theme: theme,
        );
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Answer all ten'), findsOneWidget);

        final bubble = tester.getRect(find.byType(GameCoachBubble));
        expect(bubble.overlaps(tabRow(tester)), isFalse);

        await tester.tap(find.text('THAT'));
        await tester.pump();
        expect(picks.last, 'b');
      });
    }
  }

  testWidgets('moving to the next step never shows the bubble anywhere but '
      'where it lands', (tester) async {
    for (final size in [const Size(320, 568), phone]) {
      await pump(
        tester,
        stored: const {},
        surface: size,
        screen: question(key: ValueKey(size)),
      );
      for (var step = 2; step <= 3; step++) {
        await tester.tap(find.text('Next'));
        // Exactly one frame: what the player sees first.
        await tester.pump();
        final first = find.byType(GameCoachBubble);
        final firstRect =
            first.evaluate().isEmpty ? null : tester.getRect(first);
        if (firstRect != null) {
          expect(firstRect.overlaps(tabRow(tester)), isFalse);
        }

        await tester.pumpAndSettle();
        final settled = tester.getRect(find.byType(GameCoachBubble));
        if (firstRect != null) expect(firstRect, settled, reason: '$step');
      }
    }
  });

  testWidgets('a replay never shows the bubble anywhere but where it lands', (
    tester,
  ) async {
    for (final size in [const Size(320, 568), phone]) {
      await pump(tester, surface: size, screen: question(key: ValueKey(size)));
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Support'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('How to play'));
      await tester.pump();

      final first = find.byType(GameCoachBubble);
      final firstRect = first.evaluate().isEmpty ? null : tester.getRect(first);
      if (firstRect != null) {
        expect(firstRect.overlaps(tabRow(tester)), isFalse);
      }

      await tester.pumpAndSettle();
      expect(find.text(firstStep), findsOneWidget);
      final settled = tester.getRect(find.byType(GameCoachBubble));
      if (firstRect != null) expect(firstRect, settled);
    }
  });

  testWidgets('a picked card lifts over the settle', (tester) async {
    await pump(tester, reduceMotion: false);
    final rest = height(tester, cardThis);

    await tester.tap(find.text('THIS'));
    await tester.pump();
    await tester.pump(GameMotion.settle ~/ 2);
    final rising = height(tester, cardThis);
    expect(rising, lessThan(rest));

    await tester.pumpAndSettle();
    final up = height(tester, cardThis);
    expect(up, lessThan(rising));
  });

  testWidgets('the other card, picked before they gather, takes the lift '
      'and the first comes back down', (tester) async {
    await pump(tester, reduceMotion: false);
    final rest = height(tester, cardThis);

    await tester.tap(find.text('THIS'));
    await tester.pump();
    // Still apart: the gather waits for the lift (owner 2026-12-14).
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('THAT'));
    await tester.pumpAndSettle();
    expect(height(tester, cardThis), moreOrLessEquals(rest, epsilon: 0.5));
    expect(height(tester, cardThat), lessThan(rest));
  });

  testWidgets('with reduced motion the picked card is up at once', (
    tester,
  ) async {
    await pump(tester);
    final rest = height(tester, cardThis);

    await tester.tap(find.text('THIS'));
    await tester.pump();

    expect(height(tester, cardThis), lessThan(rest - 4));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
