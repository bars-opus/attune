import 'dart:async';

import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/feel/game_burst.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/core/ui/motion/love_rise.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/reveal_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/waiting_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/match_indicator.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_pick_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import 'support/this_or_that_fakes.dart';

/// This or That's waiting screen and reveal, in the games' tiles.
void main() {
  setUpAll(loadGameTestFonts);

  const longOption = 'Stay in and cook something slow together';
  const youTile = ValueKey('this-or-that-reveal-you');
  const partnerTile = ValueKey('this-or-that-reveal-partner');
  const youFlip = ValueKey('this-or-that-reveal-you-flip');
  const partnerFlip = ValueKey('this-or-that-reveal-partner-flip');

  RevealScreen reveal({
    Key? key,
    String you = 'a',
    String partner = 'a',
    String optionA = 'Stay in',
    String optionB = 'Go out',
    String partnerName = 'Ama',
    String question = 'Friday night: stay in or go out?',
    bool celebrate = true,
    VoidCallback? onSkip,
    FutureOr<void> Function()? onNext,
  }) {
    String text(String side) => side == 'a' ? optionA : optionB;
    String emoji(String side) => side == 'a' ? '🛋️' : '✨';
    return RevealScreen(
      key: key,
      questionText: question,
      userChoice: you,
      userChoiceText: text(you),
      userChoiceEmoji: emoji(you),
      partnerChoice: partner,
      partnerChoiceText: text(partner),
      partnerChoiceEmoji: emoji(partner),
      partnerName: partnerName,
      roundNumber: 3,
      totalRounds: 10,
      isMatch: you == partner,
      celebrate: celebrate,
      onSkip: onSkip,
      onNext: onNext ?? () {},
    );
  }

  WaitingScreen waiting({
    String partnerName = 'Ama',
    DateTime? lockedAt,
  }) => WaitingScreen(
    sessionId: 'session-1',
    totalRounds: 10,
    partnerName: partnerName,
    lockedAt: lockedAt,
  );

  List<Override> waitingOverrides() => [
    thisOrThatRepositoryProvider.overrideWithValue(MockThisOrThatRepository()),
    currentUserIdProvider.overrideWithValue('user-a'),
  ];

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Size size = phone,
    bool reduceMotion = false,
    FakeSoundService? sounds,
    FakeHaptics? haptics,
    List<Override> overrides = const [],
    ThemeData? theme,
  }) async {
    useSurface(tester, size);
    await tester.pumpWidget(
      gameHost(
        screen,
        prefs: await testPrefs(),
        sound: sounds,
        haptics: haptics,
        reduceMotion: reduceMotion,
        overrides: overrides,
        theme: theme,
      ),
    );
  }

  GameBurst burst(WidgetTester tester) {
    final found = find.byType(GameBurst);
    expect(found, findsOneWidget);
    return tester.widget<GameBurst>(found);
  }

  /// How far through its run the burst's painter is drawing.
  double burstProgress(WidgetTester tester) {
    final paints = find.descendant(
      of: find.byType(GameBurst),
      matching: find.byType(CustomPaint),
    );
    expect(paints, findsWidgets);
    for (final element in paints.evaluate()) {
      final painter = (element.widget as CustomPaint).painter;
      if (painter is GameBurstPainter) return painter.progress;
    }
    fail('the burst draws nothing');
  }

  /// The face colour of the playing card under [key].
  Color faceOf(WidgetTester tester, Key key) {
    final face = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byKey(key),
        matching: find.byType(AnimatedContainer),
      ),
    );
    return (face.decoration! as BoxDecoration).color!;
  }

  /// Every word drawn on the tile under [key], and how well it reads
  /// against the face it is drawn on: the nearest painted box above it,
  /// read from what is built.
  List<({String text, double contrast})> inkOnTile(
    WidgetTester tester,
    Key key,
  ) {
    final found = <({String text, double contrast})>[];
    final texts = find.descendant(
      of: find.byKey(key),
      matching: find.byType(RichText),
    );
    for (final element in texts.evaluate()) {
      final rich = element.widget as RichText;
      final text = rich.text.toPlainText();
      if (text.trim().isEmpty) continue;
      Color? surface;
      element.visitAncestorElements((ancestor) {
        final widget = ancestor.widget;
        if (widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color != null) {
          surface = (widget.decoration as BoxDecoration).color;
          return false;
        }
        return true;
      });
      expect(surface, isNotNull, reason: '"$text" is drawn on nothing');
      final ink = rich.text.style!.color!;
      found.add((
        text: text,
        contrast: contrast(Color.alphaBlend(ink, surface!), surface!),
      ));
    }
    return found;
  }

  /// Nothing on screen ran out of lines or past the screen's edges.
  void expectNothingClipped(WidgetTester tester, Size size) {
    final paragraphs = find.descendant(
      of: find.byType(MaterialApp),
      matching: find.byType(RichText),
    );
    expect(paragraphs, findsWidgets);
    for (final element in paragraphs.evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      final text = paragraph.text.toPlainText();
      expect(paragraph.didExceedMaxLines, isFalse, reason: '"$text" clipped');
      final rect = tester.getRect(find.byElementPredicate((e) => e == element));
      expect(rect.left, greaterThanOrEqualTo(0), reason: text);
      expect(rect.right, lessThanOrEqualTo(size.width), reason: text);
    }
  }

  group('the reveal', () {
    testWidgets('a match bursts once and plays the match sound once', (
      tester,
    ) async {
      final sounds = FakeSoundService();
      final haptics = FakeHaptics();
      final rebuild = ValueNotifier(0);
      addTearDown(rebuild.dispose);
      await pump(
        tester,
        ValueListenableBuilder<int>(
          valueListenable: rebuild,
          builder: (context, value, child) => reveal(),
        ),
        sounds: sounds,
        haptics: haptics,
      );

      // The burst runs: somewhere on the way its painter is mid-flight.
      var highest = 0.0;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        final progress = burstProgress(tester);
        if (progress > highest) highest = progress;
      }
      expect(highest, greaterThan(0));
      await tester.pumpAndSettle();

      expect(sounds.played, [AppSound.gameMatch]);
      expect(haptics.mediumCount, 1);
      expect(burst(tester).count, 1);

      rebuild.value++;
      await tester.pumpAndSettle();
      expect(sounds.played, [AppSound.gameMatch]);
      expect(haptics.mediumCount, 1);
      expect(burst(tester).count, 1);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('a match lets hearts and flowers rise over the screen, '
        'once (owner 2026-12-14)', (tester) async {
      final rebuild = ValueNotifier(0);
      addTearDown(rebuild.dispose);
      await pump(
        tester,
        ValueListenableBuilder<int>(
          valueListenable: rebuild,
          builder: (context, value, child) => reveal(),
        ),
      );
      expect(find.byType(LoveRise), findsNothing, reason: 'not before landing');

      var seen = false;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        if (find.byType(LoveRise).evaluate().isNotEmpty) seen = true;
      }
      expect(seen, isTrue);
      // The whole screen: it fills the reveal.
      expect(
        tester.getSize(find.byType(LoveRise)).height,
        greaterThan(phone.height * 0.8),
      );

      await tester.pumpAndSettle();
      expect(find.byType(LoveRise), findsNothing, reason: 'gone once played');
      rebuild.value++;
      await tester.pumpAndSettle();
      expect(find.byType(LoveRise), findsNothing);
    });

    testWidgets('different answers, or a round looked back on, raise no '
        'hearts', (tester) async {
      for (final screen in [reveal(partner: 'b'), reveal(celebrate: false)]) {
        await tester.pumpWidget(const SizedBox());
        await pump(tester, screen);
        for (var i = 0; i < 60; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          expect(find.byType(LoveRise), findsNothing);
        }
        await tester.pumpAndSettle();
      }
    });

    testWidgets('under reduce motion a match raises no hearts', (tester) async {
      await pump(tester, reveal(), reduceMotion: true);
      await tester.pumpAndSettle();
      expect(find.text('Same wavelength'), findsOneWidget);
      expect(find.byType(LoveRise), findsNothing);
    });

    testWidgets('different answers reveal without a burst', (tester) async {
      // Control: the test above, where the same screen on a match bursts.
      final sounds = FakeSoundService();
      final haptics = FakeHaptics();
      await pump(
        tester,
        reveal(partner: 'b'),
        sounds: sounds,
        haptics: haptics,
      );
      await tester.pumpAndSettle();

      expect(sounds.played, [AppSound.gameReveal]);
      expect(haptics.lightCount, 1);
      expect(haptics.mediumCount, 0);
      expect(burst(tester).count, 0);
    });

    testWidgets('a round looked back on plays nothing at all', (tester) async {
      // Control: the two tests above, where a live reveal plays once.
      final sounds = FakeSoundService();
      final haptics = FakeHaptics();
      await pump(
        tester,
        reveal(celebrate: false),
        sounds: sounds,
        haptics: haptics,
      );
      await tester.pumpAndSettle();

      expect(find.text('Same wavelength'), findsOneWidget);
      expect(sounds.played, isEmpty);
      expect(haptics.mediumCount + haptics.lightCount, 0);
      expect(burst(tester).count, 0);
    });

    testWidgets('under reduce motion both picks are there on the first '
        'frame', (tester) async {
      final sounds = FakeSoundService();
      await pump(
        tester,
        reveal(partner: 'b'),
        reduceMotion: true,
        sounds: sounds,
      );

      expect(find.text('Stay in'), findsOneWidget);
      expect(find.text('Go out'), findsOneWidget);
      for (final flip in [youFlip, partnerFlip]) {
        expect(
          tester.widget<Transform>(find.byKey(flip)).transform.isIdentity(),
          isTrue,
          reason: '$flip is not at rest',
        );
      }
      expect(tester.binding.transientCallbackCount, 0);
      expect(sounds.played, [AppSound.gameReveal]);
    });

    testWidgets('with motion, the picks turn over one after the other', (
      tester,
    ) async {
      // The control for the test above: with motion, the first frame has
      // neither pick at rest yet.
      await pump(tester, reveal(partner: 'b'));

      bool atRest(Key flip) =>
          tester.widget<Transform>(find.byKey(flip)).transform.isIdentity();
      expect(atRest(youFlip), isFalse);
      expect(atRest(partnerFlip), isFalse);

      var youFirst = false;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        if (atRest(youFlip) && !atRest(partnerFlip)) youFirst = true;
      }
      expect(youFirst, isTrue, reason: 'the two picks landed together');
      await tester.pumpAndSettle();
      expect(atRest(youFlip), isTrue);
      expect(atRest(partnerFlip), isTrue);
    });

    testWidgets('each pick is drawn in its own option\'s colour', (
      tester,
    ) async {
      await pump(tester, reveal(partner: 'b'), reduceMotion: true);
      final palette = ThisOrThatPalette.of(
        tester.element(find.byType(RevealScreen)),
      );

      expect(faceOf(tester, youTile), palette.thisColor);
      expect(faceOf(tester, partnerTile), palette.thatColor);

      // On a match, both are the same colour.
      await pump(
        tester,
        reveal(key: const ValueKey('match'), you: 'b', partner: 'b'),
        reduceMotion: true,
      );
      expect(faceOf(tester, youTile), palette.thatColor);
      expect(faceOf(tester, partnerTile), palette.thatColor);
    });

    testWidgets('each pick is the game\'s playing card, its side\'s word in '
        'the corner (owner 2026-12-13)', (tester) async {
      await pump(tester, reveal(partner: 'b'), reduceMotion: true);

      for (final (tile, word, answer) in [
        (youTile, 'THIS', 'Stay in'),
        (partnerTile, 'THAT', 'Go out'),
      ]) {
        expect(
          find.descendant(
            of: find.byKey(tile),
            matching: find.byType(ThisOrThatCard),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: find.byKey(tile), matching: find.text(word)),
          findsOneWidget,
          reason: word,
        );
        expect(
          find.descendant(of: find.byKey(tile), matching: find.text(answer)),
          findsOneWidget,
        );
      }
      expect(find.byType(GameTile), findsNothing);
    });

    testWidgets('"You" and the partner\'s name sit above their picks', (
      tester,
    ) async {
      await pump(tester, reveal(partner: 'b'), reduceMotion: true);

      for (final (label, tile) in [('YOU', youTile), ('AMA', partnerTile)]) {
        final caption = tester.getRect(find.text(label));
        final face = tester.getRect(find.byKey(tile));
        expect(caption.bottom, lessThanOrEqualTo(face.top), reason: label);
        expect(caption.center.dx, closeTo(face.center.dx, face.width / 2));
      }
    });

    testWidgets('every word on both picks reads on its own face', (
      tester,
    ) async {
      for (final partner in ['a', 'b']) {
        await pump(
          tester,
          reveal(key: ValueKey(partner), partner: partner),
          reduceMotion: true,
        );
        final ink = [
          ...inkOnTile(tester, youTile),
          ...inkOnTile(tester, partnerTile),
        ];
        expect(ink.map((piece) => piece.text), containsAll(['Stay in']));
        expect(ink.length, greaterThanOrEqualTo(4));
        expect(
          ink
              .where((piece) => piece.contrast < 4.5)
              .map((p) => '${p.text} (${p.contrast.toStringAsFixed(2)})'),
          isEmpty,
        );
      }
    });

    testWidgets('next is the shell\'s pill and stays busy while advancing; '
        'skip is the quieter pill', (tester) async {
      final advance = Completer<void>();
      var nexts = 0;
      var skips = 0;
      await pump(
        tester,
        reveal(
          onSkip: () => skips++,
          onNext: () {
            nexts++;
            return advance.future;
          },
        ),
        reduceMotion: true,
      );

      final next = find.widgetWithText(GamePrimaryButton, 'Next round');
      expect(next, findsOneWidget);
      expect(tester.widget<GamePrimaryButton>(next).busy, isFalse);
      await tester.tap(find.byType(GameSecondaryButton));
      expect(skips, 1);

      await tester.tap(next);
      await tester.pump();
      expect(nexts, 1);
      expect(tester.widget<GamePrimaryButton>(next).busy, isTrue);

      advance.complete();
      await tester.pumpAndSettle();
      expect(tester.widget<GamePrimaryButton>(next).busy, isFalse);
    });

    for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
      testWidgets('on the smallest phone, long picks and a long name fit'
          '${fitThemeSuffix(themeName, theme)}', (tester) async {
        const small = Size(320, 568);
        for (final partner in ['a', 'b']) {
          await pump(
            tester,
            reveal(
              key: ValueKey(partner),
              partner: partner,
              optionA: longOption,
              optionB: longOption,
              partnerName: 'Kwame Mensah',
              onSkip: () {},
            ),
            size: small,
            theme: theme,
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text(longOption), findsNWidgets(2));
          expect(find.text('KWAME MENSAH'), findsOneWidget);
          expectNothingClipped(tester, small);
        }
      });
    }
  });

  // All at once (owner 2026-12-13): waiting is after locking in all ten,
  // for the partner to finish theirs.
  group('waiting', () {
    testWidgets('says the partner\'s progress', (tester) async {
      await pump(
        tester,
        waiting(),
        reduceMotion: true,
        overrides: waitingOverrides(),
      );

      expect(find.text('Your answers are locked in'), findsOneWidget);
      expect(find.text('Waiting for Ama'), findsOneWidget);
      expect(find.textContaining('is answering'), findsNothing);
      // No count of the partner's answers (owner 2026-12-14): nobody is
      // watched or hurried.
      expect(
        find.text('The reveal opens as soon as they lock theirs in.'),
        findsOneWidget,
      );
      expect(find.textContaining('of 10'), findsNothing);
      expect(find.textContaining('has answered'), findsNothing);
      expect(find.textContaining('not started'), findsNothing);
    });

    testWidgets('shows the game\'s two cards, then the lock, then who is '
        'answering, then that yours are locked in (owner 2026-12-14)', (
      tester,
    ) async {
      await pump(
        tester,
        waiting(),
        reduceMotion: true,
        overrides: waitingOverrides(),
      );

      expect(find.byType(ThisOrThatWaitingMark), findsNothing);
      final cards = find.byKey(const ValueKey('tot-waiting-cards'));
      expect(cards, findsOneWidget);
      double top(Finder f) => tester.getRect(f).top;
      final lock = find.byKey(const ValueKey('tot-locked-seal'));
      expect(top(cards), lessThan(top(lock)));
      expect(top(lock), lessThan(top(find.text('Waiting for Ama'))));
      expect(
        top(find.text('Waiting for Ama')),
        lessThan(top(find.text('Your answers are locked in'))),
      );
      expect(
        top(find.text('Your answers are locked in')),
        lessThan(top(find.textContaining('The reveal opens'))),
      );
    });

    testWidgets('has no change-pick control', (tester) async {
      await pump(
        tester,
        waiting(lockedAt: DateTime.now().subtract(const Duration(hours: 3))),
        reduceMotion: true,
        overrides: waitingOverrides(),
      );

      expect(find.text('Change my pick'), findsNothing);
      expect(find.byKey(const Key('tot-card-a')), findsNothing);
      expect(find.byKey(const Key('tot-card-b')), findsNothing);
    });

    testWidgets('the nudge appears two hours after locking in', (
      tester,
    ) async {
      await pump(
        tester,
        waiting(lockedAt: DateTime.now().subtract(const Duration(hours: 1))),
        reduceMotion: true,
        overrides: waitingOverrides(),
      );
      expect(find.text('Nudge Ama'), findsNothing);

      await pump(
        tester,
        waiting(lockedAt: DateTime.now().subtract(const Duration(hours: 3))),
        reduceMotion: true,
        overrides: waitingOverrides(),
      );
      expect(
        find.widgetWithText(GameSecondaryButton, 'Nudge Ama'),
        findsOneWidget,
      );
    });

    for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
      testWidgets('on the smallest phone, a long name fit'
          '${fitThemeSuffix(themeName, theme)}', (tester) async {
        const small = Size(320, 568);
        await pump(
          tester,
          waiting(
            partnerName: 'Kwame Mensah',
            lockedAt: DateTime.now().subtract(const Duration(hours: 3)),
          ),
          size: small,
          reduceMotion: true,
          overrides: waitingOverrides(),
          theme: theme,
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Nudge Kwame Mensah'), findsOneWidget);
        expectNothingClipped(tester, small);
      });
    }
  });

  /// The screen's scrolling body: the room the content has.
  Finder bodyOf(Type screen) {
    final found = find.descendant(
      of: find.byType(screen),
      matching: find.byType(Scrollable),
    );
    expect(found, findsOneWidget);
    return found;
  }

  group('room on a phone', () {
    // The control is the 375x812 phone: the verdict was already in view
    // there before the tiles learned to give way.
    const sizes = {
      'smallest': Size(320, 568),
      'short Android': Size(360, 640),
      'short iPhone': Size(375, 667),
      'phone': phone,
    };
    for (final (themeName, theme, name, size) in [
      for (final themed in fitThemes.entries)
        for (final sized in sizes.entries)
          (themed.key, themed.value, sized.key, sized.value),
    ]) {
      for (final previous in [true, false]) {
        testWidgets('$name${previous ? ', with Skip' : ''}: the '
            'verdict is in view without scrolling'
            '${fitThemeSuffix(themeName, theme)}', (tester) async {
          // A question on one line and one on two (at 320 wide, the short
          // one already takes two).
          for (final (partner, question) in [
            ('a', 'Friday night: stay in or go out?'),
            ('b', 'Friday night: stay in or go out?'),
            if (size.width > 320)
              ('b', 'Friday night after a long week: stay in or go out?'),
          ]) {
            await pump(
              tester,
              reveal(
                key: ValueKey('$partner $question'),
                partner: partner,
                question: question,
                onSkip: previous ? () {} : null,
              ),
              size: size,
              reduceMotion: true,
              theme: theme,
            );

            final body = bodyOf(RevealScreen);
            final position =
                tester.state<ScrollableState>(body).position.pixels;
            expect(position, 0);
            final verdict = tester.getRect(find.byType(MatchIndicator));
            final room = tester.getRect(body);
            final buttons = tester.getRect(find.byType(GamePrimaryButton));
            expect(verdict.top, greaterThanOrEqualTo(room.top));
            expect(verdict.bottom, lessThanOrEqualTo(room.bottom));
            expect(verdict.bottom, lessThanOrEqualTo(buttons.top));
            expect(tester.takeException(), isNull);
          }
        });
      }
    }

    testWidgets('short content sits in the middle of its room', (tester) async {
      Rect rectOf(Finder finder) => tester.getRect(finder);

      await pump(tester, reveal(partner: 'b'), reduceMotion: true);
      var room = rectOf(bodyOf(RevealScreen));
      var content = rectOf(
        find.text('THE REVEAL'),
      ).expandToInclude(rectOf(find.byType(MatchIndicator)));
      expect(content.height, lessThan(room.height));
      expect(content.center.dy, closeTo(room.center.dy, 12));

      // A fresh host: the waiting screen brings providers of its own.
      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        waiting(),
        reduceMotion: true,
        overrides: waitingOverrides(),
      );
      room = rectOf(bodyOf(WaitingScreen));
      // The game's cards lead; the progress line ends it.
      content = rectOf(
        find.byKey(const ValueKey('tot-waiting-cards')),
      ).expandToInclude(rectOf(find.textContaining('The reveal opens')));
      expect(content.height, lessThan(room.height));
      expect(content.center.dy, closeTo(room.center.dy, 12));
    });

    testWidgets('content taller than its room starts at the top and '
        'scrolls', (tester) async {
      const small = Size(320, 568);
      await pump(
        tester,
        reveal(
          optionA: longOption,
          optionB: longOption,
          partner: 'b',
          onSkip: () {},
        ),
        size: small,
        reduceMotion: true,
      );
      final room = tester.getRect(bodyOf(RevealScreen));
      expect(
        tester.getRect(find.byType(MatchIndicator)).bottom,
        greaterThan(room.bottom),
      );
      expect(
        tester.getRect(find.text('THE REVEAL')).top - room.top,
        lessThan(12),
      );
      // Waiting (all at once) carries no cards and fits the smallest
      // phone: its fit is checked in the waiting group.
    });
  });

  group('when the partner\'s name is not known', () {
    testWidgets('waiting says "your partner" everywhere', (tester) async {
      // Control: 'the nudge appears two hours after locking in' and
      // 'says the partner\'s progress', where Ama is named.
      await pump(
        tester,
        waiting(
          partnerName: 'Partner',
          lockedAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        reduceMotion: true,
        overrides: waitingOverrides(),
      );

      expect(find.text('Waiting for your partner'), findsOneWidget);
      expect(
        find.text('The reveal opens as soon as they lock theirs in.'),
        findsOneWidget,
      );
      expect(find.text('Nudge your partner'), findsOneWidget);
      expect(find.textContaining('Partner is'), findsNothing);
      expect(find.textContaining('Nudge Partner'), findsNothing);
    });

    testWidgets('the reveal captions their pick "YOUR PARTNER"', (
      tester,
    ) async {
      // Control: '"You" and the partner\'s name sit above their picks'.
      await pump(
        tester,
        reveal(partner: 'b', partnerName: 'Partner'),
        reduceMotion: true,
      );

      expect(find.text('YOUR PARTNER'), findsOneWidget);
      expect(find.text('PARTNER'), findsNothing);
    });
  });

  testWidgets('a nudge on its way says so and cannot be sent twice', (
    tester,
  ) async {
    final repository = MockThisOrThatRepository();
    final sending = Completer<bool>();
    when(
      () => repository.sendReminder(any(), any()),
    ).thenAnswer((_) => sending.future);
    await pump(
      tester,
      waiting(lockedAt: DateTime.now().subtract(const Duration(hours: 3))),
      reduceMotion: true,
      overrides: [
        thisOrThatRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('user-a'),
      ],
    );

    await tester.ensureVisible(find.text('Nudge Ama'));
    await tester.tap(find.text('Nudge Ama'));
    await tester.pump();
    expect(find.text('Sending…'), findsOneWidget);
    expect(find.text('Nudge Ama'), findsNothing);

    await tester.tap(find.text('Sending…'));
    await tester.pump();
    verify(() => repository.sendReminder('session-1', 'user-a')).called(1);

    // It did not go through: the button is back, to try again.
    sending.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Sending…'), findsNothing);
    expect(find.text('Nudge Ama'), findsOneWidget);
    verifyNever(() => repository.sendReminder(any(), any()));
  });

  testWidgets('a screen reader hears each name with its pick', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, reveal(partner: 'b'), reduceMotion: true);

    expect(find.bySemanticsLabel('You: Stay in'), findsOneWidget);
    expect(find.bySemanticsLabel('Ama: Go out'), findsOneWidget);
    expect(find.bySemanticsLabel('YOU'), findsNothing);
    expect(find.bySemanticsLabel('AMA'), findsNothing);

    await pump(
      tester,
      reveal(
        key: const ValueKey('unnamed'),
        partner: 'b',
        partnerName: 'Partner',
      ),
      reduceMotion: true,
    );
    expect(find.bySemanticsLabel('Your partner: Go out'), findsOneWidget);
    semantics.dispose();
  });
}
