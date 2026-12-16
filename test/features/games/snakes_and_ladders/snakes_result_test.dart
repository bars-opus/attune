import 'dart:async';

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_letter_tiles.dart';
import 'package:attune/features/games/platform/game_push.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_invitation_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_result_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/fit.dart';
import '../platform/support/game_alone_host.dart';
import '../platform/support/game_test_support.dart';
import 'support/snakes_fakes.dart';
import 'support/snakes_host.dart';
import '../support/en.dart';

/// Every event the screen fires, by name, in order.
class _RecordingFeedback extends GameFeedback {
  _RecordingFeedback(super.ref, this.said);

  final List<String> said;

  @override
  void fire(GameEvent event) => said.add(event.name);

  @override
  void tick() => said.add('tick');
}

/// The result: who reached 100, said the same to each partner but for the
/// name, never ranking them; HOME in tiles; what the last roll did; the
/// rolls; the final board, which takes no touch. Play again creates a game
/// through a write gate that never opens again once it worked, and opens it
/// in the result's place.
void main() {
  setUpAll(loadGameTestFonts);

  /// I was on 97 with Ama on 40, and rolled 3 (round 9): I reached 100.
  final iReached = const SnakesFacts(
    positionA: 40,
    positionB: 97,
    currentRound: 9,
  ).after([3]);

  /// Ama was on 97 with me on 40, and rolled 3 (round 9): Ama reached 100.
  final amaReached = const SnakesFacts(
    positionA: 97,
    positionB: 40,
    currentTurn: snakesPartner,
    currentRound: 9,
  ).after([3]);

  const long = 'Bartholomew-James';
  const gone = 'the result has gone';

  late FakeSnakesGateway gateway;
  late ControlledLive live;
  late List<String> events;

  /// Whether the step draws the result at all.
  late ValueNotifier<bool> shown;

  /// The partner's name the step hands the screen; [names] raised redraws.
  String? partnerName = 'Ama';

  /// Whether the step tells the screen the name read is over.
  var nameSettled = true;

  setUp(() {
    gateway = FakeSnakesGateway(game: iReached);
    live = ControlledLive();
    events = [];
    shown = ValueNotifier(true);
    partnerName = 'Ama';
    nameSettled = true;
  });
  tearDown(() => gateway.verifyAllUsed());

  /// The steps as the router will draw them: the result here, the
  /// invitation as Task 5 drew it, any other a line naming it.
  Widget step(SnakesReading reading) => ValueListenableBuilder<bool>(
    valueListenable: shown,
    builder: (context, on, _) {
      if (!on) return const Scaffold(body: Center(child: Text(gone)));
      // The second account sees the first as its partner.
      final name = reading.viewerId == snakesMe ? partnerName : 'Kofi';
      if (snakesStepFor(reading) == SnakesStepKind.result) {
        return SnakesResultScreen(
          reading: reading,
          partnerName: name,
          partnerNameSettled: nameSettled,
        );
      }
      return snakesStepsSoFar(reading, partnerName: name);
    },
  );

  Future<void> pump(
    WidgetTester tester, {
    SnakesFacts? game,
    String? name = 'Ama',
    String signedIn = snakesMe,
    bool fromAPage = false,
    Size size = phone,
    double textScale = 1,
    ThemeData? theme,
    List<Override> more = const [],
  }) async {
    if (game != null) gateway.game = game;
    partnerName = name;
    await pumpSnakesStep(
      tester,
      overrides: [
        ...snakesOverrides(
          gateway: gateway,
          signedIn: signedIn,
          partnerName: name,
        ),
        gameFeedbackProvider.overrideWith(
          (ref) => _RecordingFeedback(ref, events),
        ),
        ...more,
      ],
      live: live,
      step: step,
      fromAPage: fromAPage,
      size: size,
      textScale: textScale,
      theme: theme,
    );
  }

  int reads() => gateway.count('getState');
  int creates() => gateway.count('createSession');
  int marks(WidgetTester tester) =>
      snakesHostContainer(tester).read(gameWriteLandedProvider('s1'));

  Finder backButton() =>
      find.widgetWithText(GameSecondaryButton, GameStrings.backToGames);
  Finder playAgainButton() =>
      find.widgetWithText(GamePrimaryButton, GameStrings.playAgain);
  GameCompleteScreen complete(WidgetTester tester) =>
      tester.widget<GameCompleteScreen>(find.byType(GameCompleteScreen));
  Finder boardFinder() => find.byType(SnakesTileBoard);
  SnakesTileBoard board(WidgetTester tester) =>
      tester.widget<SnakesTileBoard>(boardFinder());
  Finder summaryScroll() => find.descendant(
    of: find.byType(GameCompleteScreen),
    matching: find.byType(Scrollable),
  );

  /// The route [screen] is drawn in: its couple and its session.
  ({String? relationshipId, String? session}) routeOf(
    WidgetTester tester,
    Type screen,
  ) {
    final state = GoRouterState.of(tester.element(find.byType(screen)));
    return (
      relationshipId: state.pathParameters['relationshipId'],
      session: state.uri.queryParameters['session'],
    );
  }

  /// Every line of words the result draws, in order.
  List<String> textsOf(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(
        of: find.byType(SnakesResultScreen),
        matching: find.byType(Text),
      ),
    ))
      text.data ?? text.textSpan?.toPlainText() ?? '',
  ];

  /// Every label in the semantics tree under the result.
  List<String> labelsOf(WidgetTester tester) {
    final labels = <String>[];
    void visit(SemanticsNode node) {
      if (node.label.isNotEmpty) labels.add(node.label);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(find.byType(SnakesResultScreen)));
    return labels;
  }

  /// What the screen announced to a screen reader.
  List<String> listenToAnnouncements(WidgetTester tester) {
    final said = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final event = message as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          said.add(
            (event['data'] as Map<Object?, Object?>)['message'] as String,
          );
        }
        return null;
      },
    );
    addTearDown(
      () => messenger.setMockDecodedMessageHandler<dynamic>(
        SystemChannels.accessibility,
        null,
      ),
    );
    return said;
  }

  /// A live event, fired, and proven to have landed: the game was asked for.
  Future<void> fireLanded(WidgetTester tester) async {
    final before = reads();
    live.fire();
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(reads(), greaterThan(before), reason: 'the live event landed');
  }

  void expectInside(WidgetTester tester, Rect view, Finder finder) {
    expect(finder, findsOneWidget);
    final rect = tester.getRect(finder);
    expect(
      view.contains(rect.topLeft) &&
          view.contains(rect.bottomRight - const Offset(0.1, 0.1)),
      isTrue,
      reason: '$finder at $rect is not inside the visible $view',
    );
  }

  /// Ranking words, whole, in any case.
  final ranks = RegExp(
    r'\b(won|lost|beat|first|win|winner|loser|both)\b',
    caseSensitive: false,
  );

  group('the result', () {
    testWidgets('the result: who reached 100, HOME in tiles, what the last '
        'roll did, the rolls, the final board', (tester) async {
      await pump(tester);
      expect(find.byType(SnakesResultScreen), findsOneWidget);
      // The final board in its thick frame (owner 2026-12-14).
      expect(
        find.ancestor(
          of: find.byType(SnakesTileBoard),
          matching: find.byType(SnakesBoardFrame),
        ),
        findsOneWidget,
      );
      final shell = complete(tester);
      expect(shell.headline, 'You reached 100');
      expect(shell.word, SnakesStrings.resultWord(en));
      expect(shell.names, isEmpty, reason: 'nobody named above the summary');
      expect(find.text('You reached 100'), findsOneWidget);
      expect(
        tester.widget<GameLetterTiles>(find.byType(GameLetterTiles)).word,
        'HOME',
      );
      final sentence = find.text('You rolled 3 and reached 100.');
      final rolls = find.text('The game took 9 rolls.');
      expect(sentence, findsOneWidget);
      expect(rolls, findsOneWidget);
      // Read on the blue of the fade: the ground's own ink, not muted.
      expect(tester.widget<Text>(rolls).style?.color, GameTheme.onGround);
      expect(boardFinder(), findsOneWidget);
      final drawn = board(tester);
      expect(drawn.mine, 100);
      expect(drawn.theirs, 40);
      expect(drawn.moving, isNull);
      expect(
        drawn.label,
        'Board of 100 squares. You are on square 100. Ama is on square 40.',
      );
      // Top to bottom: the sentence, the rolls, the board.
      final board0 = tester.getRect(boardFinder());
      expect(
        tester.getRect(sentence).bottom,
        lessThanOrEqualTo(tester.getRect(rolls).top),
      );
      expect(tester.getRect(rolls).bottom, lessThanOrEqualTo(board0.top));
      expect(board0.width, closeTo(board0.height, 0.01));
      expect(board0.width, lessThanOrEqualTo(280));
      // No failure line until Play again fails.
      expect(find.byType(GameFailureLine), findsNothing);
      expect(events, ['complete']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('each headline, with a named and an unknown partner', (
      tester,
    ) async {
      final cases = <({SnakesFacts game, String? name, List<String> lines})>[
        (
          game: iReached,
          name: 'Ama',
          lines: ['You reached 100', 'You rolled 3 and reached 100.'],
        ),
        (
          game: iReached,
          name: null,
          lines: ['You reached 100', 'You rolled 3 and reached 100.'],
        ),
        (
          game: amaReached,
          name: 'Ama',
          lines: ['Ama reached 100', 'Ama rolled 3 and reached 100.'],
        ),
        (
          game: amaReached,
          name: null,
          lines: [
            'Your partner reached 100',
            'Your partner rolled 3 and reached 100.',
          ],
        ),
        (
          // Defensive: completed, and the winner is neither partner.
          game: iReached.copyWith(winner: 'someone-else'),
          name: 'Ama',
          lines: ['The game is over', 'You rolled 3 and reached 100.'],
        ),
      ];
      expect(cases, isNotEmpty);
      for (final c in cases) {
        await tester.pumpWidget(const SizedBox());
        live = ControlledLive();
        await pump(tester, game: c.game, name: c.name);
        for (final line in c.lines) {
          expect(find.text(line), findsOneWidget, reason: line);
        }
        final label = board(tester).label!;
        if (c.name == null) {
          expect(label, contains('Your partner is on square'));
          // Never "Partner" on its own.
          expect(find.textContaining('Partner'), findsNothing);
          expect(find.textContaining('your partner'), findsNothing);
        } else {
          expect(label, contains('Ama is on square'));
        }
      }
    });

    testWidgets('each partner is told the same thing but for the name, and '
        'nothing ranks', (tester) async {
      final semantics = tester.ensureSemantics();
      final said = listenToAnnouncements(tester);
      final phones = [
        (
          signedIn: snakesMe,
          headline: 'You reached 100',
          sentence: 'You rolled 3 and reached 100.',
          label:
              'Board of 100 squares. You are on square 100. Ama is on '
              'square 40.',
        ),
        (
          signedIn: snakesPartner,
          headline: 'Kofi reached 100',
          sentence: 'Kofi rolled 3 and reached 100.',
          label:
              'Board of 100 squares. You are on square 40. Kofi is on '
              'square 100.',
        ),
      ];
      final seen = <List<String>>[];
      for (final phone in phones) {
        await tester.pumpWidget(const SizedBox());
        live = ControlledLive();
        said.clear();
        await pump(tester, signedIn: phone.signedIn);
        // The control: each headline is found.
        expect(find.text(phone.headline), findsOneWidget);
        expect(find.text(phone.sentence), findsOneWidget);
        expect(find.text('The game took 9 rolls.'), findsOneWidget);
        expect(board(tester).label, phone.label);
        expect(said, [phone.headline]);
        final texts = textsOf(tester);
        final labels = labelsOf(tester);
        expect(texts, isNotEmpty);
        expect(labels, isNotEmpty);
        for (final words in [...texts, ...labels, ...said]) {
          expect(ranks.hasMatch(words), isFalse, reason: words);
        }
        seen.add(texts);
      }
      // The same lines, in the same order, but for the name.
      expect(seen, hasLength(2));
      expect([
        for (final line in seen[1]) line.replaceAll('Kofi', 'You'),
      ], seen[0]);
      semantics.dispose();
    });

    testWidgets('the headline is announced once, on arrival', (tester) async {
      final said = listenToAnnouncements(tester);
      await pump(tester);
      await tester.pump();
      expect(said, ['You reached 100']);
      // A new reading of the same finished game, drawn from above.
      await fireLanded(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SnakesResultScreen), findsOneWidget);
      expect(said, ['You reached 100']);
      // A rebuild with the name changed.
      partnerName = 'Ama Serwaa';
      shown.value = false;
      shown.value = true;
      await tester.pump();
      // The new name reached the screen: the board's label carries it.
      expect(board(tester).label, contains('Ama Serwaa'));
      expect(said, ['You reached 100']);
      // The failure line appearing.
      gateway.failNext('createSession', snakesRefusal('INTERNAL'));
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(find.byType(GameFailureLine), findsOneWidget);
      expect(said, ['You reached 100']);
    });

    /// Pumped while the name read is in flight, then drawn again with
    /// [name] once it is over.
    Future<void> settleNameLater(
      WidgetTester tester,
      List<String> said, {
      required String? name,
      required String headline,
    }) async {
      nameSettled = false;
      await pump(tester, game: amaReached, name: null);
      await tester.pump(const Duration(seconds: 1));
      // Drawn at once, with no name; nothing said yet.
      expect(find.text('Your partner reached 100'), findsOneWidget);
      expect(said, isEmpty);
      // The name read is over.
      partnerName = name;
      nameSettled = true;
      shown.value = false;
      shown.value = true;
      await tester.pump();
      await tester.pump();
      expect(find.text(headline), findsOneWidget);
      expect(said, [headline]);
      // A further rebuild, and a new reading: nothing more.
      shown.value = false;
      shown.value = true;
      await tester.pump();
      await fireLanded(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SnakesResultScreen), findsOneWidget);
      expect(said, [headline]);
    }

    testWidgets('the headline is announced once the partner\'s name is '
        'known', (tester) async {
      final said = listenToAnnouncements(tester);
      await settleNameLater(
        tester,
        said,
        name: 'Ama',
        headline: 'Ama reached 100',
      );
      // The name changing after that says nothing more.
      partnerName = 'Ama Serwaa';
      shown.value = false;
      shown.value = true;
      await tester.pump();
      await tester.pump();
      expect(find.text('Ama Serwaa reached 100'), findsOneWidget);
      expect(said, ['Ama reached 100']);
    });

    testWidgets('a name that failed to load is announced as your partner, '
        'once', (tester) async {
      final said = listenToAnnouncements(tester);
      await settleNameLater(
        tester,
        said,
        name: null,
        headline: 'Your partner reached 100',
      );
    });

    testWidgets('removed before the name read is over: nothing is announced '
        'and nothing throws', (tester) async {
      final said = listenToAnnouncements(tester);
      nameSettled = false;
      await pump(tester, game: amaReached, name: null);
      expect(find.text('Your partner reached 100'), findsOneWidget);
      shown.value = false;
      await tester.pump();
      expect(find.text(gone), findsOneWidget);
      nameSettled = true;
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(said, isEmpty);
    });

    testWidgets('the final board takes no touch and says where each token '
        'ended', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, game: amaReached, size: const Size(320, 568));
      const label =
          'Board of 100 squares. You are on square 40. Ama is on square 100.';
      final node = find.semantics.byLabel(label);
      expect(node, findsOne);
      expect(node.evaluate().single.childrenCount, 0);
      // No detector on the board; the control: Play again has one.
      expect(
        find.descendant(
          of: find.byType(GamePrimaryButton),
          matching: find.byType(GestureDetector),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: boardFinder(),
          matching: find.byType(GestureDetector),
        ),
        findsNothing,
      );
      // A tap on the board writes nothing and opens nothing.
      final calls = gateway.log.length;
      final position = tester.state<ScrollableState>(summaryScroll()).position;
      await tester.scrollUntilVisible(
        boardFinder(),
        80,
        scrollable: summaryScroll(),
      );
      await tester.pumpAndSettle();
      await tester.tap(boardFinder());
      await tester.pumpAndSettle();
      expect(gateway.log.length, calls);
      expect(find.byType(SnakesResultScreen), findsOneWidget);
      // A drag begun on the board scrolls the summary.
      final before = position.pixels;
      expect(before, greaterThan(0));
      await tester.drag(boardFinder(), const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(position.pixels, lessThan(before));
      semantics.dispose();
    });
  });

  testWidgets('the result tells the server it is on screen, for the '
      'finished game, never for the game Play again made', (tester) async {
    final seen = <String>[];
    await pump(
      tester,
      fromAPage: true,
      more: [
        gameResultSeenProvider.overrideWithValue((sessionId) {
          seen.add(sessionId);
          return Future<void>.value();
        }),
      ],
    );
    expect(complete(tester).sessionId, 's1');
    expect(seen, ['s1']);

    await tester.tap(playAgainButton());
    await tester.pumpAndSettle();
    // The new game ('s2') opened in the result's place; nothing told of it.
    expect(gateway.log.last.sessionId, 's2');
    expect(find.byType(SnakesResultScreen), findsNothing);
    expect(seen, ['s1']);
  });

  group('Play again', () {
    testWidgets('Play again creates a game and opens it in the result\'s '
        'place', (tester) async {
      await pump(tester, fromAPage: true);
      expect(creates(), 0);
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(gateway.log.last.name, 'getState');
      expect(gateway.log.last.sessionId, 's2');
      // The new game's invitation, sent by me, in the result's place.
      expect(find.byType(SnakesResultScreen), findsNothing);
      expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);
      expect(routeOf(tester, SnakesInvitationScreen), (
        relationshipId: snakesRelationship,
        session: 's2',
      ));
      // Replaced, not pushed: back from it is the page under the result.
      GoRouter.of(tester.element(find.byType(SnakesInvitationScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.text(snakesHostOpener), findsOneWidget);
      expect(find.byType(SnakesResultScreen), findsNothing);
      expect(creates(), 1);
    });

    testWidgets('Back to games puts the hub in the result\'s place, over the '
        'page it was opened from', (tester) async {
      await pump(tester, fromAPage: true);
      await tester.tap(backButton());
      await tester.pumpAndSettle();
      expect(find.text(aloneHub), findsOneWidget);
      expect(find.byType(SnakesResultScreen), findsNothing);
      expect(creates(), 0);
      // Back from the hub: the page the game was opened from.
      await tester.tap(find.text(aloneHubBack));
      await tester.pumpAndSettle();
      expect(find.text(snakesHostOpener), findsOneWidget);
    });

    for (final at in [
      (name: 'Ama', scale: 1.0, size: const Size(320, 568), suffix: ''),
      (
        name: long,
        scale: 1.3,
        size: const Size(320, 568),
        suffix: ', with a long name at text 1.3',
      ),
      // On its side the board is taller than the view: scrolled to its
      // bottom, the line's place is above the view, so only the scroll
      // brings it in.
      (
        name: 'Ama',
        scale: 1.0,
        size: const Size(568, 320),
        suffix: ', on a phone on its side',
      ),
    ]) {
      testWidgets('Play again that fails says so in view and works '
          'again${at.suffix}', (tester) async {
        await pump(tester, name: at.name, size: at.size, textScale: at.scale);
        final onItsSide = at.size.width > at.size.height;
        final position =
            tester.state<ScrollableState>(summaryScroll()).position;
        expect(position.maxScrollExtent, greaterThan(0));
        // Scrolled to the board, at the bottom, first.
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        final view = tester.getRect(summaryScroll());
        if (!onItsSide) expectInside(tester, view, boardFinder());
        final headline = find.text('You reached\u00A0100');
        final sentence = find.text('You rolled 3 and reached\u00A0100.');
        expect(
          tester.getRect(headline).bottom,
          lessThan(view.top),
          reason: 'scrolled away from the top',
        );
        final scrolledTo = position.pixels;

        final readsBefore = reads();
        final marksBefore = marks(tester);
        gateway.failNext('createSession', snakesRefusal('INTERNAL'));
        await tester.tap(playAgainButton());
        await tester.pumpAndSettle();
        expect(creates(), 1);
        expect(find.byType(SnakesResultScreen), findsOneWidget);
        final line = find.widgetWithText(
          GameFailureLine,
          GameStrings.couldNotStart,
        );
        expectInside(tester, view, line);
        if (onItsSide) {
          // Where the line would stand had nothing scrolled: off the top.
          final scrolled = scrolledTo - position.pixels;
          expect(scrolled, greaterThan(0));
          expect(tester.getRect(line).top - scrolled, lessThan(view.top));
        }
        // First in the summary: above the last roll.
        expect(
          tester.getRect(line).bottom,
          lessThanOrEqualTo(tester.getRect(sentence).top),
        );
        // What else is in view after the scroll: the headline and the
        // tiles; on a phone held upright, the last roll under the line too.
        expectInside(tester, view, headline);
        expectInside(tester, view, find.byType(GameLetterTiles));
        if (!onItsSide) expectInside(tester, view, sentence);
        expect(find.textContaining('INTERNAL'), findsNothing);
        // Nothing a router watches was touched.
        expect(reads(), readsBefore);
        expect(marks(tester), marksBefore);
        // Play again works again: the next tap is sent.
        expect(complete(tester).busy, isFalse);
        expect(
          tester.widget<GamePrimaryButton>(playAgainButton()).onTap,
          isNotNull,
        );
        await tester.tap(playAgainButton());
        await tester.pumpAndSettle();
        expect(creates(), 2);
        expect(find.text(SnakesStrings.sentTitle(en, at.name)), findsOneWidget);
      });
    }

    testWidgets('Play again at the hourly limit says so in the game\'s words', (
      tester,
    ) async {
      await pump(tester);
      // Five other games of the couple this hour: the server's limit.
      gateway.otherGamesThisHour = 5;
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(
        find.widgetWithText(GameFailureLine, SnakesStrings.tooManyGames(en)),
        findsOneWidget,
      );
      expect(find.text(GameStrings.couldNotStart), findsNothing);
      expect(find.byType(SnakesResultScreen), findsOneWidget);
      expect(complete(tester).busy, isFalse);
    });

    testWidgets('while Play again runs neither button takes a tap, and the '
        'button shows it is working', (tester) async {
      await pump(tester, fromAPage: true);
      final creating = Completer<void>();
      gateway.holdNext('createSession', creating);
      await tester.tap(playAgainButton());
      await tester.pump();
      expect(creates(), 1);
      expect(complete(tester).busy, isTrue);
      expect(tester.widget<GamePrimaryButton>(playAgainButton()).busy, isTrue);
      expect(tester.widget<GameSecondaryButton>(backButton()).onTap, isNull);
      // Back to games does nothing meanwhile (it pops when idle: tested
      // above), and Play again sends nothing more.
      await tester.tap(backButton(), warnIfMissed: false);
      await tester.pump();
      complete(tester).onPlayAgain!();
      await tester.pump();
      expect(find.byType(SnakesResultScreen), findsOneWidget);
      expect(creates(), 1);

      // Worked: still quiet while the new game opens.
      creating.complete();
      await tester.pump();
      final leaving = find.byType(GameCompleteScreen, skipOffstage: false);
      expect(leaving, findsOneWidget);
      expect(tester.widget<GameCompleteScreen>(leaving).busy, isTrue);
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);
    });

    testWidgets('two taps on Play again create one game', (tester) async {
      await pump(tester, fromAPage: true);
      final screen = complete(tester);
      screen.onPlayAgain!();
      screen.onPlayAgain!();
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);
      // One route in the result's place: back is the page under it.
      GoRouter.of(tester.element(find.byType(SnakesInvitationScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.text(snakesHostOpener), findsOneWidget);
    });

    testWidgets('Play again that worked stays quiet through a redraw from '
        'above', (tester) async {
      await pump(tester);
      final creating = Completer<void>();
      gateway.holdNext('createSession', creating);
      await tester.tap(playAgainButton());
      await tester.pump();
      creating.complete();
      // Microtasks only: the write has worked, the replace has been asked.
      await tester.pump(Duration.zero);
      final leaving = find.byType(GameCompleteScreen, skipOffstage: false);
      expect(leaving, findsOneWidget);
      final asked = reads();
      live.fire();
      await tester.pump(Duration.zero);
      await tester.pump(Duration.zero);
      await tester.pump(Duration.zero);
      // The live event landed: the game was read again, and drew the result
      // again from above.
      expect(reads(), greaterThan(asked));
      expect(leaving, findsOneWidget);
      // Asked again after the redraw: nothing more is sent.
      final shell = tester.widget<GameCompleteScreen>(leaving);
      shell.onPlayAgain!();
      await tester.pumpAndSettle();
      expect(creates(), 1, reason: 'a second create after the redraw');
      expect(shell.busy, isTrue);
      expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);
    });

    testWidgets('removed while Play again runs: nothing throws and nothing '
        'is pushed', (tester) async {
      await pump(tester, fromAPage: true);
      final creating = Completer<void>();
      gateway.holdNext('createSession', creating);
      await tester.tap(playAgainButton());
      await tester.pump();
      expect(creates(), 1);
      shown.value = false;
      await tester.pump();
      expect(find.text(gone), findsOneWidget);
      creating.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(gone), findsOneWidget);
      expect(
        gateway.log.where(
          (call) => call.name == 'getState' && call.sessionId == 's2',
        ),
        isEmpty,
      );
      expect(find.byType(SnakesInvitationScreen), findsNothing);
    });

    testWidgets('Play again when the partner has already started the next '
        'game opens that one', (tester) async {
      await pump(tester);
      // Meanwhile Ama started the next game.
      gateway.game = const SnakesFacts.invited(sessionId: 's5');
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(find.byType(SnakesResultScreen), findsNothing);
      expect(find.text(SnakesStrings.invitationTitle(en, 'Ama')), findsOneWidget);
      expect(find.text(SnakesStrings.join(en)), findsOneWidget);
      expect(routeOf(tester, SnakesInvitationScreen).session, 's5');
    });
  });

  group('how it fits', () {
    test('there is something to fit', () => expect(fitThemes, isNotEmpty));
    for (final themed in fitThemes.entries) {
      for (final size in const [Size(320, 568), Size(360, 640)]) {
        for (final scale in const [1.0, 1.3]) {
          final where =
              '${size.width.toInt()} by ${size.height.toInt()} at text $scale'
              '${fitThemeSuffix(themed.key, themed.value)}';

          testWidgets('the result fits $where: the headline, the tiles, the '
              'last roll and each button on screen', (tester) async {
            await pump(
              tester,
              game: amaReached,
              name: long,
              size: size,
              textScale: scale,
              theme: themed.value,
            );
            final headline = find.text('$long reached 100');
            expect(headline, findsOneWidget);
            expectFits(
              tester,
              surface: size,
              pinned: [playAgainButton(), backButton()],
              lead: headline,
            );
            final view = tester.getRect(summaryScroll());
            final buttons = tester.getRect(playAgainButton());
            for (final finder in [
              headline,
              find.byType(GameLetterTiles),
              find.text('$long rolled 3 and reached 100.'),
              find.text('The game took 9 rolls.'),
            ]) {
              expectInside(tester, view, finder);
              expect(
                tester.getRect(finder).bottom,
                lessThanOrEqualTo(buttons.top),
              );
            }
            final screen = Offset.zero & size;
            for (final button in [playAgainButton(), backButton()]) {
              expectInside(tester, screen, button);
            }
            // The board is reached by scrolling, whole.
            await tester.scrollUntilVisible(
              boardFinder(),
              80,
              scrollable: summaryScroll(),
            );
            await tester.pumpAndSettle();
            expectInside(tester, view, boardFinder());
            final drawn = tester.getRect(boardFinder());
            expect(drawn.bottom, lessThanOrEqualTo(buttons.top));
            expect(drawn.width, closeTo(drawn.height, 0.01));
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });
}
