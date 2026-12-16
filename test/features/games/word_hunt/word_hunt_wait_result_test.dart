import 'dart:async';
import 'dart:io';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/feel/game_letter_tiles.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_push.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_invitation_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_result_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_wait_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/fit.dart';
import '../platform/support/game_alone_host.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_where_it_sits.dart';
import 'support/word_hunt_fakes.dart';
import 'support/word_hunt_host.dart';
import '../support/en.dart';

/// Word Hunt after the hunt: the wait (mine is over, my partner's is not)
/// and the result (both are over), with Play again.
///
/// The wait shows only my own outcome, never closes itself, and asks again
/// every 30 seconds. The result is the same for both partners, never ranks
/// them, and shows where the word was; Play again creates a hunt through a
/// write gate and opens it in the result's place.
void main() {
  setUpAll(loadGameTestFonts);

  /// I found it in 24.3 s; my partner is still hunting.
  const waitingFound = WordHuntFacts(
    started: true,
    mine: WordHuntStatus.found,
    myMs: 24300,
    partnerStarted: true,
    partnerSecondsSinceStart: 300,
  );

  /// I stopped looking; my partner is still hunting.
  const waitingStopped = WordHuntFacts(
    started: true,
    mine: WordHuntStatus.gaveUp,
    partnerStarted: true,
    partnerSecondsSinceStart: 300,
  );

  /// Both are over: each found it.
  WordHuntFacts over({
    WordHuntStatus mine = WordHuntStatus.found,
    int? myMs = 12000,
    WordHuntStatus partner = WordHuntStatus.found,
    int? partnerMs = 40000,
  }) => WordHuntFacts(
    status: 'completed',
    started: true,
    mine: mine,
    myMs: mine == WordHuntStatus.found ? myMs : null,
    partnerStarted: true,
    partner: partner,
    partnerMs: partner == WordHuntStatus.found ? partnerMs : null,
  );

  /// I never started; my partner found it, and the hunt has ended.
  const neverStarted = WordHuntFacts(
    status: 'abandoned',
    partnerStarted: true,
    partner: WordHuntStatus.found,
    partnerMs: 30000,
  );

  /// I found it; my partner never started, and the hunt has ended.
  const partnerAbsent = WordHuntFacts(
    status: 'abandoned',
    started: true,
    mine: WordHuntStatus.found,
    myMs: 20000,
  );

  const gone = 'the wait has gone';
  const long = 'Bartholomew-James';

  late FakeWordHuntGateway gateway;
  late ControlledLive live;

  /// Whether the router draws the step at all.
  late ValueNotifier<bool> shown;

  setUp(() {
    gateway = FakeWordHuntGateway(hunt: waitingFound);
    live = ControlledLive();
    shown = ValueNotifier(true);
  });
  tearDown(() => gateway.verifyAllUsed());

  /// The steps as the router will draw them: the wait and the result
  /// here, every other as far as Task 6 drew them.
  Widget Function(WordHuntReading) stepWith(String? partnerName) {
    return (reading) => ValueListenableBuilder<bool>(
      valueListenable: shown,
      builder: (context, on, _) {
        if (!on) return const Scaffold(body: Center(child: Text(gone)));
        return switch (wordHuntStepFor(reading.session)) {
          WordHuntStepKind.waiting => WordHuntWaitScreen(
            reading: reading,
            partnerName: partnerName,
          ),
          WordHuntStepKind.result => WordHuntResultScreen(
            reading: reading,
            partnerName: partnerName,
          ),
          _ => wordHuntStepsSoFar(reading, partnerName: partnerName),
        };
      },
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    WordHuntFacts hunt = waitingFound,
    String? partnerName = 'Ama',
    String? signedIn = wordHuntMe,
    bool fromAPage = false,
    Size size = phone,
    double textScale = 1,
    ThemeData? theme,
    List<Override> more = const [],
  }) async {
    gateway.hunt = hunt;
    await pumpWordHuntStep(
      tester,
      overrides: [
        ...wordHuntOverrides(gateway: gateway, signedIn: signedIn),
        ...more,
      ],
      live: live,
      step: stepWith(partnerName),
      fromAPage: fromAPage,
      size: size,
      textScale: textScale,
      theme: theme,
    );
  }

  int reads() => gateway.count('getState');
  int creates() => gateway.count('createSession');
  int marks(WidgetTester tester) =>
      wordHuntHostContainer(tester).read(gameWriteLandedProvider('s1'));

  /// Enough pumps, with no time passing, for a read to land and be drawn.
  Future<void> turn(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump();
    }
  }

  Finder backButton() =>
      find.widgetWithText(GameSecondaryButton, GameStrings.backToGames);
  Finder playAgainButton() =>
      find.widgetWithText(GamePrimaryButton, GameStrings.playAgain);
  GameCompleteScreen complete(WidgetTester tester) =>
      tester.widget<GameCompleteScreen>(find.byType(GameCompleteScreen));
  Finder boardFinder() => find.byType(WordHuntTileBoard);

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

  /// Every line of words the screen draws.
  List<String> textsOf(WidgetTester tester, Type screen) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(of: find.byType(screen), matching: find.byType(Text)),
    ))
      text.data ?? text.textSpan?.toPlainText() ?? '',
  ];

  /// The two panels' lines, in order: who, then how it went, each.
  List<String> panelLines(WidgetTester tester) {
    final summary = textsOf(tester, WordHuntResultScreen);
    final you = summary.indexOf(WordHuntStrings.you(en));
    expect(you, isNot(-1));
    return summary.sublist(you, you + 4);
  }

  /// The raised panel [who] is named on.
  Finder panelOf(String who) =>
      find
          .ancestor(of: find.text(who), matching: find.byType(DecoratedBox))
          .first;

  final timePattern = RegExp(r'\d+\.\ds|\d+m \d\ds');

  group('the wait', () {
    testWidgets('waiting: my own time, and nothing at all of theirs', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      expect(find.byType(GameWaitingMark), findsOneWidget);
      expect(find.text(WordHuntStrings.waitFound(en)), findsOneWidget);
      // The control: my time is found, and it is the only time drawn.
      expect(find.text('24.3s'), findsOneWidget);
      final texts = textsOf(tester, WordHuntWaitScreen);
      expect(texts, isNotEmpty);
      expect(texts.where(timePattern.hasMatch).toList(), ['24.3s']);
      // Nothing of theirs: no outcome, no board, no panel.
      expect(find.text(WordHuntStrings.didNotFindIt(en)), findsNothing);
      expect(find.text(WordHuntStrings.didNotPlay(en)), findsNothing);
      expect(find.text(GameStrings.partnerLabel('Ama')), findsNothing);
      expect(find.text('Ama'), findsNothing);
      expect(boardFinder(), findsNothing);
      expect(find.text(WordHuntStrings.whereItWas(en)), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('waiting after stopping says so without calling it quitting', (
      tester,
    ) async {
      await pump(tester, hunt: waitingStopped);
      expect(find.text(WordHuntStrings.waitNotFound(en)), findsOneWidget);
      expect(find.text(WordHuntStrings.waitFound(en)), findsNothing);
      final texts = textsOf(tester, WordHuntWaitScreen);
      expect(texts, isNotEmpty);
      for (final banned in ['gave up', 'give up', 'quit']) {
        expect(
          texts.where((text) => text.toLowerCase().contains(banned)),
          isEmpty,
          reason: banned,
        );
      }
      // No time: there was no find.
      expect(texts.where(timePattern.hasMatch), isEmpty);
    });

    testWidgets('waiting after the clock ran out says what stopping says', (
      tester,
    ) async {
      await pump(tester, hunt: waitingStopped);
      final stopped = textsOf(tester, WordHuntWaitScreen);
      expect(stopped, contains(WordHuntStrings.waitNotFound(en)));

      await tester.pumpWidget(const SizedBox());
      live = ControlledLive();
      await pump(
        tester,
        hunt: waitingStopped.copyWith(mine: WordHuntStatus.timedOut),
      );
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      expect(textsOf(tester, WordHuntWaitScreen), stopped);
      expect(find.text(WordHuntStrings.timeUp(en)), findsNothing);
    });

    testWidgets('Back to games over a page leaves the wait, and the asking '
        'stops', (tester) async {
      await pump(tester, fromAPage: true);
      await tester.tap(backButton());
      await tester.pumpAndSettle();
      expect(find.text(aloneHub), findsOneWidget);
      expect(find.byType(WordHuntWaitScreen), findsNothing);
      final asked = reads();
      await tester.pump(WordHuntTiming.waitPoll * 3);
      await turn(tester);
      expect(reads(), asked);
      expect(tester.takeException(), isNull);
      // Back from the hub: the page the hunt was opened from.
      await tester.tap(find.text(aloneHubBack));
      await tester.pumpAndSettle();
      expect(find.text(wordHuntHostOpener), findsOneWidget);
    });

    testWidgets('the wait names the partner, or says your partner', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text(WordHuntStrings.waitLine(en, 'Ama')), findsOneWidget);
      expect(
        find.text('The result opens when Ama has finished.'),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox());
      live = ControlledLive();
      await pump(tester, partnerName: null);
      expect(
        find.text('The result opens when your partner has finished.'),
        findsOneWidget,
      );
      expect(find.textContaining('Partner'), findsNothing);
    });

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

    testWidgets('the wait announces its title only when not found: a find '
        'the hunt has said already', (tester) async {
      final said = listenToAnnouncements(tester);
      await pump(tester);
      await tester.pump();
      final title =
          tester
              .getSemantics(find.text(WordHuntStrings.waitFound(en)))
              .getSemanticsData();
      // It is the screen's heading, read when reached.
      expect(title.hasFlag(SemanticsFlag.isHeader), isTrue);
      expect(title.hasFlag(SemanticsFlag.isLiveRegion), isFalse);
      expect(said, isEmpty);
      await tester.pump(const Duration(seconds: 1));
      expect(said, isEmpty);
    });

    for (final (how, mine) in [
      ('stopping', WordHuntStatus.gaveUp),
      ('time up', WordHuntStatus.timedOut),
    ]) {
      testWidgets('arrived at after $how, the wait announces its title once', (
        tester,
      ) async {
        final said = listenToAnnouncements(tester);
        await pump(tester, hunt: waitingStopped.copyWith(mine: mine));
        await tester.pump();
        expect(find.text(WordHuntStrings.waitNotFound(en)), findsOneWidget);
        expect(said, [WordHuntStrings.waitNotFound(en)]);
        // Once: not again on a later build, a read or a frame.
        live.fire();
        await turn(tester);
        await tester.pump(const Duration(seconds: 1));
        expect(reads(), 2);
        expect(said, [WordHuntStrings.waitNotFound(en)]);
      });
    }

    testWidgets('the wait does not close itself', (tester) async {
      await pump(tester, fromAPage: true);
      expect(find.text(WordHuntStrings.waitFound(en)), findsOneWidget);
      // The control: the page under it is there to go back to.
      expect(
        find.text(wordHuntHostOpener, skipOffstage: false),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.waitFound(en)), findsOneWidget);
      expect(find.text(wordHuntHostOpener), findsNothing);
      expect(routeOf(tester, WordHuntWaitScreen).session, 's1');
    });

    testWidgets('the wait asks again every 30 seconds, one read at a time, '
        'and a failed read keeps it', (tester) async {
      await pump(tester);
      expect(reads(), 1);
      await tester.pump(const Duration(seconds: 29));
      await turn(tester);
      expect(reads(), 1);
      await tester.pump(const Duration(seconds: 1));
      await turn(tester);
      expect(reads(), 2);

      // One read at a time: a tick while one is in flight asks nothing more
      // now, and one more read once it is in.
      final reading = Completer<void>();
      gateway.holdNext('getState', reading);
      await tester.pump(WordHuntTiming.waitPoll);
      await turn(tester);
      expect(reads(), 3);
      await tester.pump(WordHuntTiming.waitPoll);
      await turn(tester);
      expect(reads(), 3);
      reading.complete();
      await turn(tester);
      expect(reads(), 4);

      // A read that fails keeps the wait: no error, no Try again.
      gateway.failNext('getState', Exception('offline'));
      await tester.pump(WordHuntTiming.waitPoll);
      await turn(tester);
      expect(reads(), 5);
      expect(find.text(WordHuntStrings.waitFound(en)), findsOneWidget);
      expect(find.text(wordHuntHostError), findsNothing);
      expect(find.text(wordHuntHostTryAgain), findsNothing);

      // And it goes on asking.
      await tester.pump(WordHuntTiming.waitPoll);
      await turn(tester);
      expect(reads(), 6);
      expect(find.text(WordHuntStrings.waitFound(en)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the wait removed while a read is in flight throws nothing, '
        'and asks no more', (tester) async {
      await pump(tester);
      final reading = Completer<void>();
      gateway.holdNext('getState', reading);
      await tester.pump(WordHuntTiming.waitPoll);
      await turn(tester);
      expect(reads(), 2);
      shown.value = false;
      await tester.pump();
      expect(find.text(gone), findsOneWidget);
      expect(find.byType(WordHuntWaitScreen), findsNothing);
      reading.complete();
      await turn(tester);
      await tester.pump(WordHuntTiming.waitPoll * 3);
      await turn(tester);
      expect(tester.takeException(), isNull);
      expect(reads(), 2);
    });

    testWidgets('the wait becomes the next step when the read says so', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      // D22: the partner's ten minutes ran out with their app closed. No
      // live event fires; the server sweeps it on the next read.
      gateway.hunt = waitingFound.copyWith(partnerSecondsSinceStart: 600);
      await tester.pump(WordHuntTiming.waitPoll);
      await turn(tester);
      await tester.pumpAndSettle();
      expect(reads(), 2);
      expect(find.byType(WordHuntWaitScreen), findsNothing);
      expect(find.byType(WordHuntResultScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.headlineYou(en)), findsOneWidget);
      expect(find.text(WordHuntStrings.didNotFindIt(en)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the wait is readable in a light app', (tester) async {
      await pump(tester, theme: AppTheme.lightTheme);
      expect(find.text(WordHuntStrings.waitFound(en)), findsOneWidget);
      final ink = inkWhereItSits(tester, theme: wordHuntTheme);
      expect(ink, isNotEmpty);
      expect(inkBelowItsBar(ink), isEmpty);
    });
  });

  group('the result', () {
    testWidgets('the result: the headline, the word in tiles, the two '
        'outcomes side by side', (tester) async {
      await pump(tester, hunt: over());
      expect(find.byType(WordHuntResultScreen), findsOneWidget);
      expect(
        find.text(WordHuntStrings.headlineTogether(en, 'Ama')),
        findsOneWidget,
      );
      expect(
        tester.widget<GameLetterTiles>(find.byType(GameLetterTiles)).word,
        wordHuntWord,
      );
      // No names line: the headline and the panels name the players.
      expect(complete(tester).names, isEmpty);
      expect(panelLines(tester), ['You', '12.0s', 'Ama', '40.0s']);
      final you = tester.getRect(find.text(WordHuntStrings.you(en)));
      final ama = tester.getRect(find.text('Ama'));
      final mine = tester.getRect(find.text('12.0s'));
      final theirs = tester.getRect(find.text('40.0s'));
      // Side by side: the same row, mine on the left, each time under its
      // name.
      expect(you.top, closeTo(ama.top, 0.5));
      expect(you.right, lessThan(ama.left));
      expect(mine.top, greaterThan(you.bottom));
      expect(theirs.top, greaterThan(ama.bottom));
      expect(mine.left, lessThan(ama.left));
      expect(theirs.left, greaterThanOrEqualTo(ama.left - 0.5));
      // The two panels are on top of the board.
      expect(boardFinder(), findsOneWidget);
      expect(tester.getRect(boardFinder()).top, greaterThan(theirs.bottom));
      expect(tester.takeException(), isNull);
    });

    final headlines = <
      String,
      ({WordHuntFacts hunt, String Function(String? name) headline})
    >{
      'each found it': (
        hunt: over(),
        headline: (n) => WordHuntStrings.headlineTogether(en, n),
      ),
      'I found it': (
        hunt: over(partner: WordHuntStatus.gaveUp),
        headline: (_) => WordHuntStrings.headlineYou(en),
      ),
      'my partner found it': (
        hunt: over(mine: WordHuntStatus.timedOut),
        headline: (n) => WordHuntStrings.headlinePartner(en, n),
      ),
      'nobody found it': (
        hunt: over(
          mine: WordHuntStatus.gaveUp,
          partner: WordHuntStatus.timedOut,
        ),
        headline: (_) => WordHuntStrings.headlineNobody(en),
      ),
    };
    testWidgets('each headline, with a named and an unknown partner', (
      tester,
    ) async {
      expect(headlines, hasLength(4));
      final seen = <String>{};
      for (final row in headlines.entries) {
        for (final name in const ['Ama', null]) {
          await tester.pumpWidget(const SizedBox());
          live = ControlledLive();
          await pump(tester, hunt: row.value.hunt, partnerName: name);
          final headline = row.value.headline(name);
          expect(
            find.text(headline),
            findsOneWidget,
            reason: '${row.key}, $name',
          );
          expect(complete(tester).headline, headline);
          // The partner's panel names them, or says Your partner.
          expect(
            find.text(name ?? 'Your partner'),
            findsOneWidget,
            reason: '${row.key}, $name',
          );
          expect(find.textContaining('both'), findsNothing);
          expect(find.textContaining('Both'), findsNothing);
          seen.add(headline);
        }
      }
      expect(seen, {
        'You and Ama found\u00A0it',
        'You and your partner found\u00A0it',
        'You found\u00A0it',
        'Ama found\u00A0it',
        'Your partner found\u00A0it',
        'Nobody found it this\u00A0time',
      });
    });

    testWidgets('it never ranks, however the times fall', (tester) async {
      final banned = RegExp(
        r'\b(won|win|wins|winner|lost|lose|beat|faster|fastest|quicker|'
        r'slower|first|level|both|ahead|behind)\b',
        caseSensitive: false,
      );
      // The pattern's own control: it does catch a ranking word.
      expect(banned.hasMatch('You won'), isTrue);
      expect(banned.hasMatch('Ama was faster'), isTrue);
      for (final times in const [(12000, 40000), (40000, 12000)]) {
        await tester.pumpWidget(const SizedBox());
        live = ControlledLive();
        await pump(tester, hunt: over(myMs: times.$1, partnerMs: times.$2));
        // The control: both times are on screen.
        expect(find.text(wordHuntTimeLabel(times.$1)), findsOneWidget);
        expect(find.text(wordHuntTimeLabel(times.$2)), findsOneWidget);
        final texts = textsOf(tester, WordHuntResultScreen);
        expect(texts, isNotEmpty);
        expect(texts.where(banned.hasMatch).toList(), isEmpty);
        expect(find.text(WordHuntStrings.withinASecond(en)), findsNothing);
        // The board's spoken line does not rank either.
        final label = WordHuntStrings.placementLabel(en, 
          wordHuntWord,
          wordHuntPlacement,
        );
        expect(find.semantics.byLabel(label), findsOne);
        expect(banned.hasMatch(label), isFalse);
        // The two panels: the same size and the same look, whichever is
        // quicker.
        final mine = panelOf(WordHuntStrings.you(en));
        final theirs = panelOf('Ama');
        expect(mine, findsOneWidget);
        expect(theirs, findsOneWidget);
        final mineBox = tester.getRect(mine);
        final theirsBox = tester.getRect(theirs);
        expect(mineBox.size, theirsBox.size);
        expect(mineBox.top, theirsBox.top);
        expect(
          tester.widget<DecoratedBox>(mine).decoration,
          tester.widget<DecoratedBox>(theirs).decoration,
        );
        for (final time in [times.$1, times.$2]) {
          expect(
            tester.widget<Text>(find.text(wordHuntTimeLabel(time))).style,
            tester.widget<Text>(find.text(wordHuntTimeLabel(times.$1))).style,
          );
        }
      }
    });

    testWidgets('times within a second are called level; a wider gap gets no '
        'such line', (tester) async {
      await pump(tester, hunt: over(myMs: 12000, partnerMs: 12900));
      expect(find.text(WordHuntStrings.withinASecond(en)), findsOneWidget);

      for (final times in const [(12000, 13000), (13000, 12000)]) {
        await tester.pumpWidget(const SizedBox());
        live = ControlledLive();
        await pump(tester, hunt: over(myMs: times.$1, partnerMs: times.$2));
        // The control: the same screen, both times on it.
        expect(find.text(wordHuntTimeLabel(times.$1)), findsOneWidget);
        expect(find.text(wordHuntTimeLabel(times.$2)), findsOneWidget);
        expect(find.text(WordHuntStrings.withinASecond(en)), findsNothing);
      }

      // Never for one find alone.
      await tester.pumpWidget(const SizedBox());
      live = ControlledLive();
      await pump(tester, hunt: over(partner: WordHuntStatus.gaveUp));
      expect(find.text(WordHuntStrings.headlineYou(en)), findsOneWidget);
      expect(find.text(WordHuntStrings.withinASecond(en)), findsNothing);
    });

    testWidgets('a surrender and a timeout look the same', (tester) async {
      final drawn = <List<String>>[];
      for (final partner in const [
        WordHuntStatus.gaveUp,
        WordHuntStatus.timedOut,
      ]) {
        await tester.pumpWidget(const SizedBox());
        live = ControlledLive();
        await pump(tester, hunt: over(partner: partner));
        expect(find.text(WordHuntStrings.didNotFindIt(en)), findsOneWidget);
        drawn.add(textsOf(tester, WordHuntResultScreen));
      }
      expect(drawn, hasLength(2));
      expect(drawn.first, isNotEmpty);
      expect(drawn.first, drawn.last);
    });

    testWidgets(
      'an absent partner did not play, which is not did not find it',
      (tester) async {
        await pump(tester, hunt: partnerAbsent);
        expect(find.byType(WordHuntResultScreen), findsOneWidget);
        expect(find.text(WordHuntStrings.headlineYou(en)), findsOneWidget);
        expect(panelLines(tester), ['You', '20.0s', 'Ama', 'Did not play']);
        // The control above: Did not play is drawn; Did not find it is not.
        expect(find.text(WordHuntStrings.didNotFindIt(en)), findsNothing);
        // I played: the board shows where it was.
        expect(boardFinder(), findsOneWidget);
      },
    );

    testWidgets('where it was is shown to whoever did not find it too, on a '
        'board that takes no touch', (tester) async {
      // I found it in 12 s; my partner stopped looking.
      final facts = over(partner: WordHuntStatus.gaveUp);
      final placementLabel = WordHuntStrings.placementLabel(en, 
        wordHuntWord,
        wordHuntPlacement,
      );
      for (final phone in [
        (
          signedIn: wordHuntMe,
          partnerName: 'Ama',
          headline: 'You found\u00A0it',
        ),
        (
          signedIn: wordHuntPartner,
          partnerName: 'Sam',
          headline: 'Sam found\u00A0it',
        ),
      ]) {
        await tester.pumpWidget(const SizedBox());
        live = ControlledLive();
        await pump(
          tester,
          hunt: facts,
          signedIn: phone.signedIn,
          partnerName: phone.partnerName,
        );
        expect(find.text(phone.headline), findsOneWidget);
        expect(find.text(WordHuntStrings.whereItWas(en)), findsOneWidget);
        expect(boardFinder(), findsOneWidget);
        final board = tester.widget<WordHuntTileBoard>(boardFinder());
        expect(board.onGuess, isNull);
        expect(board.grid, wordHuntGrid);
        // The same word, the same cells, for both.
        expect(board.word, wordHuntPlacement);
        expect(board.wordText, wordHuntWord);
        expect(find.semantics.byLabel(placementLabel), findsOne);
        // No touch: with onGuess null the board builds no detector (a drag
        // begun on it scrolls the summary: tested below).
        expect(tester.takeException(), isNull);
      }
      // From my partner's phone: I am the one who found it.
      expect(panelLines(tester), [
        'You',
        WordHuntStrings.didNotFindIt(en),
        'Sam',
        '12.0s',
      ]);
    });

    testWidgets('a viewer who never started sees HUNT in tiles, Did not play, '
        'and no board', (tester) async {
      await pump(tester, hunt: neverStarted);
      expect(find.byType(WordHuntResultScreen), findsOneWidget);
      expect(
        tester.widget<GameLetterTiles>(find.byType(GameLetterTiles)).word,
        WordHuntStrings.fallbackWord,
      );
      expect(find.text(WordHuntStrings.headlinePartner(en, 'Ama')), findsOneWidget);
      expect(panelLines(tester), ['You', 'Did not play', 'Ama', '30.0s']);
      // No grid was sent: no board, and no Where it was over nothing.
      expect(boardFinder(), findsNothing);
      expect(find.text(WordHuntStrings.whereItWas(en)), findsNothing);
      // The control: Play again is still offered.
      expect(playAgainButton(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'the first to finish, opening it later, sees the whole result',
      (tester) async {
        // From the landing page's See the last hunt, Past games or a chat
        // card: opened over a page, read fresh.
        await pump(
          tester,
          hunt: over(myMs: 9000, partnerMs: 200000),
          fromAPage: true,
        );
        expect(
          find.text(WordHuntStrings.headlineTogether(en, 'Ama')),
          findsOneWidget,
        );
        expect(panelLines(tester), ['You', '9.0s', 'Ama', '3m 20s']);
        expect(boardFinder(), findsOneWidget);
        await tester.tap(backButton());
        await tester.pumpAndSettle();
        expect(find.text(aloneHub), findsOneWidget);
        expect(find.byType(WordHuntResultScreen), findsNothing);
        // Back from the hub: the page the hunt was opened from.
        await tester.tap(find.text(aloneHubBack));
        await tester.pumpAndSettle();
        expect(find.text(wordHuntHostOpener), findsOneWidget);
      },
    );

    testWidgets('a finished hunt with no puzzle draws HUNT and no board', (
      tester,
    ) async {
      await pump(
        tester,
        hunt: const WordHuntFacts(
          status: 'completed',
          started: true,
          mine: WordHuntStatus.timedOut,
          partnerStarted: true,
          partner: WordHuntStatus.timedOut,
          puzzle: false,
        ),
      );
      expect(find.byType(WordHuntResultScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.headlineNobody(en)), findsOneWidget);
      expect(
        tester.widget<GameLetterTiles>(find.byType(GameLetterTiles)).word,
        WordHuntStrings.fallbackWord,
      );
      expect(panelLines(tester), [
        'You',
        WordHuntStrings.didNotFindIt(en),
        'Ama',
        WordHuntStrings.didNotFindIt(en),
      ]);
      expect(boardFinder(), findsNothing);
      expect(find.text(WordHuntStrings.whereItWas(en)), findsNothing);
      expect(tester.takeException(), isNull);
    });

    /// A finished hunt whose word lies in [row], from column 1.
    WordHuntReading overWithWordIn(int row, {required bool found}) {
      final raw = Map<String, dynamic>.from(
        over(
          mine: found ? WordHuntStatus.found : WordHuntStatus.timedOut,
        ).payload,
      );
      raw['grid'] = [
        for (var r = 0; r < 10; r++)
          r == row ? 'Q${wordHuntWord}ZXCV' : 'QWZRTYUIOP',
      ];
      raw['placement'] = [
        for (var c = 1; c <= wordHuntWord.length; c++)
          WordHuntCell(row, c).toJson(),
      ];
      final session = WordHuntSession.fromJson(raw);
      expect(session.placement!.first, WordHuntCell(row, 1));
      expect(wordHuntMyOutcome(session).foundIt, found);
      return WordHuntReading(
        session: session,
        sinceArrival: () => Duration.zero,
      );
    }

    for (final (where, row, found, scrolls) in [
      (
        'for a viewer who did not find it, the word in a lower row is '
            'brought into view',
        8,
        false,
        true,
      ),
      (
        'for a viewer who did not find it, the word in a top row that '
            'already shows scrolls nothing',
        1,
        false,
        false,
      ),
      (
        'for a viewer who found it, nothing scrolls and the headline stays '
            'in view, the word in a lower row',
        8,
        true,
        false,
      ),
    ]) {
      testWidgets('at 320 by 568 $where', (tester) async {
        final reading = overWithWordIn(row, found: found);
        gateway.hunt = over();
        await pumpWordHuntStep(
          tester,
          overrides: wordHuntOverrides(gateway: gateway),
          live: live,
          size: const Size(320, 568),
          step:
              (_) => WordHuntResultScreen(reading: reading, partnerName: 'Ama'),
        );
        await tester.pumpAndSettle();
        final scrollable = find.descendant(
          of: find.byType(GameCompleteScreen),
          matching: find.byType(Scrollable),
        );
        final position = tester.state<ScrollableState>(scrollable).position;
        // The control: the summary does scroll at this size.
        expect(position.maxScrollExtent, greaterThan(0));
        final view = tester.getRect(scrollable);
        final board = tester.getRect(boardFinder());
        final p = board.width / 10;
        Rect cellRect(WordHuntCell cell) => Rect.fromLTWH(
          board.left + cell.col * p,
          board.top + cell.row * p,
          p,
          p,
        );
        bool inView(Rect rect) =>
            view.contains(rect.topLeft) &&
            view.contains(rect.bottomRight - const Offset(0.1, 0.1));
        final placement = reading.session!.placement!;
        expect(placement, isNotEmpty);
        if (found) {
          // A finder knows where it was: the headline stays, and the word
          // in a lower row is left below the fold (the control: it is).
          expect(position.pixels, 0);
          final headline = find.text(
            wordHuntHeadline(en, reading.session!, partnerName: 'Ama'),
          );
          expect(headline, findsOneWidget);
          expect(inView(tester.getRect(headline)), isTrue);
          expect(inView(cellRect(placement.last)), isFalse);
          return;
        }
        for (final cell in placement) {
          expect(inView(cellRect(cell)), isTrue, reason: '$cell');
        }
        if (scrolls) {
          expect(position.pixels, greaterThan(0));
        } else {
          expect(position.pixels, 0);
        }
      });
    }

    testWidgets('a drag begun on the board scrolls the summary', (
      tester,
    ) async {
      await pump(tester, hunt: over(), size: const Size(320, 568));
      final scrollable = find.descendant(
        of: find.byType(GameCompleteScreen),
        matching: find.byType(Scrollable),
      );
      final position = tester.state<ScrollableState>(scrollable).position;
      expect(position.pixels, 0);
      expect(position.maxScrollExtent, greaterThan(0));
      final board = tester.getRect(boardFinder());
      final view = tester.getRect(scrollable);
      expect(board.top, lessThan(view.bottom - 24));
      await tester.dragFrom(
        Offset(board.center.dx, board.top + 12),
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      expect(position.pixels, greaterThan(0));
    });

    for (final whose in ['the partner\'s', 'my own']) {
      testWidgets('a hunt over with $whose attempt still in progress reads '
          'as not found, and asserts nothing', (tester) async {
        // Never sent by Word Hunt's own calls; the generic abandon could.
        final raw = Map<String, dynamic>.from(
          (whose == 'my own'
                  ? const WordHuntFacts(
                    status: 'abandoned',
                    started: true,
                    mine: WordHuntStatus.gaveUp,
                    partnerStarted: true,
                    partner: WordHuntStatus.found,
                    partnerMs: 9000,
                  )
                  : const WordHuntFacts(
                    status: 'abandoned',
                    started: true,
                    mine: WordHuntStatus.found,
                    myMs: 9000,
                    partnerStarted: true,
                    partner: WordHuntStatus.gaveUp,
                  ))
              .payload,
        );
        if (whose == 'my own') {
          raw['my_status'] = 'in_progress';
          raw['my_elapsed_ms'] = null;
        } else {
          raw['partner_status'] = 'in_progress';
          raw['partner_elapsed_ms'] = null;
        }
        final session = WordHuntSession.fromJson(raw);
        expect(wordHuntStepFor(session), WordHuntStepKind.result);
        final reading = WordHuntReading(
          session: session,
          sinceArrival: () => Duration.zero,
        );
        gateway.hunt = over();
        await pumpWordHuntStep(
          tester,
          overrides: wordHuntOverrides(gateway: gateway),
          live: live,
          step:
              (_) => WordHuntResultScreen(reading: reading, partnerName: 'Ama'),
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(WordHuntResultScreen), findsOneWidget);
        expect(
          panelLines(tester),
          whose == 'my own'
              ? ['You', WordHuntStrings.didNotFindIt(en), 'Ama', '9.0s']
              : ['You', '9.0s', 'Ama', WordHuntStrings.didNotFindIt(en)],
        );
      });
    }

    testWidgets('with a name that wraps, the two outcomes sit level', (
      tester,
    ) async {
      await pump(
        tester,
        hunt: over(),
        partnerName: long,
        size: const Size(320, 568),
      );
      final you = tester.getRect(find.text(WordHuntStrings.you(en)));
      final name = tester.getRect(find.text(long));
      // The control: the name does wrap in its panel.
      expect(name.height, greaterThan(you.height * 1.5));
      final mine = tester.getRect(find.text('12.0s'));
      final theirs = tester.getRect(find.text('40.0s'));
      expect(mine.bottom, closeTo(theirs.bottom, 0.5));
      expect(
        tester.getRect(panelOf(WordHuntStrings.you(en))).bottom - mine.bottom,
        closeTo(tester.getRect(panelOf(long)).bottom - theirs.bottom, 0.5),
      );
    });

    testWidgets('the result is readable in a light app', (tester) async {
      await pump(tester, hunt: over(), theme: AppTheme.lightTheme);
      final ink = await inkDownToTheEnd(tester, theme: wordHuntTheme);
      expect(ink, isNotEmpty);
      expect(inkBelowItsBar(ink), isEmpty);
    });
  });

  group('Play again', () {
    testWidgets('the result tells the server it is on screen, for the '
        'finished hunt, never for the hunt Play again made', (tester) async {
      final seen = <String>[];
      final record = gameResultSeenProvider.overrideWithValue((sessionId) {
        seen.add(sessionId);
        return Future<void>.value();
      });

      // The control: a hunt the sweep ended is not completed; nothing told.
      await pump(tester, hunt: partnerAbsent, more: [record]);
      expect(find.byType(WordHuntResultScreen), findsOneWidget);
      expect(complete(tester).sessionId, isNull);
      expect(seen, isEmpty);

      await pump(tester, hunt: over(), fromAPage: true, more: [record]);
      expect(complete(tester).sessionId, 's1');
      expect(seen, ['s1']);

      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      // The new hunt ('s2') opened in the result's place; nothing told of it.
      expect(gateway.log.last.sessionId, 's2');
      expect(find.byType(WordHuntResultScreen), findsNothing);
      expect(seen, ['s1']);
    });

    testWidgets('Play again creates a hunt and opens it in the result\'s '
        'place', (tester) async {
      await pump(tester, hunt: over(), fromAPage: true);
      expect(creates(), 0);
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(gateway.log.last.name, 'getState');
      expect(gateway.log.last.sessionId, 's2');
      // The new hunt's invitation, sent by me, in the result's place.
      expect(find.byType(WordHuntResultScreen), findsNothing);
      expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
      expect(routeOf(tester, WordHuntInvitationScreen), (
        relationshipId: wordHuntRelationship,
        session: 's2',
      ));
      // Replaced, not pushed: back from it is the page under the result.
      GoRouter.of(tester.element(find.byType(WordHuntInvitationScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.text(wordHuntHostOpener), findsOneWidget);
      expect(find.byType(WordHuntResultScreen), findsNothing);
    });

    testWidgets('Play again handed the partner\'s new invitation opens it', (
      tester,
    ) async {
      await pump(tester, hunt: over());
      // Meanwhile my partner started the next hunt.
      gateway.hunt = const WordHuntFacts(sessionId: 's2', status: 'invited');
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(find.byType(WordHuntResultScreen), findsNothing);
      expect(find.text(WordHuntStrings.invitationTitle(en, 'Ama')), findsOneWidget);
      expect(find.text(WordHuntStrings.join(en)), findsOneWidget);
      expect(routeOf(tester, WordHuntInvitationScreen).session, 's2');
    });

    testWidgets('Play again that fails says so in place and works again', (
      tester,
    ) async {
      await pump(tester, hunt: over());
      final readsBefore = reads();
      final marksBefore = marks(tester);
      gateway.failNext('createSession', wordHuntRefusal('INTERNAL'));
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(find.byType(WordHuntResultScreen), findsOneWidget);
      expect(
        find.widgetWithText(GameFailureLine, GameStrings.couldNotStart),
        findsOneWidget,
      );
      expect(find.textContaining('server sentence'), findsNothing);
      // Nothing a router watches was touched.
      expect(reads(), readsBefore);
      expect(marks(tester), marksBefore);
      // Play again works again.
      expect(complete(tester).busy, isFalse);
      expect(
        tester.widget<GamePrimaryButton>(playAgainButton()).onTap,
        isNotNull,
      );
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 2);
      expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
    });

    testWidgets('Play again at the hourly limit says so in the game\'s words', (
      tester,
    ) async {
      await pump(tester, hunt: over());
      gateway.failNext('createSession', wordHuntRefusal('RATE_LIMITED'));
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(GameFailureLine, WordHuntStrings.tooManyGames(en)),
        findsOneWidget,
      );
      expect(find.text(GameStrings.couldNotStart), findsNothing);
      expect(find.byType(WordHuntResultScreen), findsOneWidget);
      expect(complete(tester).busy, isFalse);
    });

    testWidgets('while Play again runs neither button takes a tap', (
      tester,
    ) async {
      await pump(tester, hunt: over(), fromAPage: true);
      final creating = Completer<void>();
      gateway.holdNext('createSession', creating);
      await tester.tap(playAgainButton());
      await tester.pump();
      expect(creates(), 1);
      expect(complete(tester).busy, isTrue);
      expect(tester.widget<GamePrimaryButton>(playAgainButton()).busy, isTrue);
      expect(tester.widget<GameSecondaryButton>(backButton()).onTap, isNull);
      // Back to games does nothing meanwhile.
      await tester.tap(backButton(), warnIfMissed: false);
      await tester.pump();
      expect(find.byType(WordHuntResultScreen), findsOneWidget);

      // Worked: still quiet while the new hunt opens.
      creating.complete();
      await tester.pump();
      final leaving = find.byType(GameCompleteScreen, skipOffstage: false);
      expect(leaving, findsOneWidget);
      expect(tester.widget<GameCompleteScreen>(leaving).busy, isTrue);
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
    });

    testWidgets('worked, the result stays quiet until it has gone', (
      tester,
    ) async {
      await pump(tester, hunt: over());
      // The new hunt's opening read is held: the result is replaced at
      // once, never handed its buttons back.
      final opening = Completer<void>();
      final screen = complete(tester);
      screen.onPlayAgain!();
      gateway.holdNext('getState', opening);
      await tester.pump();
      final leaving = find.byType(WordHuntResultScreen, skipOffstage: false);
      expect(leaving, findsOneWidget);
      for (final element in leaving.evaluate()) {
        final shell = find.descendant(
          of: find.byElementPredicate((e) => e == element),
          matching: find.byType(GameCompleteScreen),
          skipOffstage: false,
        );
        expect(tester.widget<GameCompleteScreen>(shell).busy, isTrue);
      }
      await tester.pumpAndSettle();
      expect(find.text(wordHuntHostLoading), findsOneWidget);
      opening.complete();
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
      expect(creates(), 1);
    });

    testWidgets('Play again with no relationship says so and creates nothing', (
      tester,
    ) async {
      await pump(tester, hunt: over());
      gateway.couples[wordHuntMe] = null;
      wordHuntHostContainer(
        tester,
      ).invalidate(wordHuntCoupleProvider(wordHuntMe));
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 0);
      expect(
        find.widgetWithText(GameFailureLine, GameStrings.needsRelationship),
        findsOneWidget,
      );
      expect(find.byType(WordHuntResultScreen), findsOneWidget);
      expect(complete(tester).busy, isFalse);
    });

    testWidgets('worked, then drawn again from above before the route has '
        'gone: the buttons stay quiet', (tester) async {
      await pump(tester, hunt: over());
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
      // The live event landed: the hunt was read again, and drew the
      // result again from above.
      expect(reads(), greaterThan(asked));
      expect(leaving, findsOneWidget);
      expect(tester.widget<GameCompleteScreen>(leaving).busy, isTrue);
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
      expect(creates(), 1);
    });

    testWidgets('the result removed while Play again is in flight: nothing '
        'throws and nothing is opened', (tester) async {
      await pump(tester, hunt: over(), fromAPage: true);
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
      expect(find.byType(WordHuntInvitationScreen), findsNothing);
    });

    const small = Size(320, 568);
    Finder summaryScroll() => find.descendant(
      of: find.byType(GameCompleteScreen),
      matching: find.byType(Scrollable),
    );
    void expectInView(WidgetTester tester, Finder finder) {
      expect(finder, findsOneWidget);
      final view = tester.getRect(summaryScroll());
      final rect = tester.getRect(finder);
      expect(
        view.contains(rect.topLeft) &&
            view.contains(rect.bottomRight - const Offset(0.1, 0.1)),
        isTrue,
        reason: '$rect is not inside the visible $view',
      );
    }

    final refusals = {
      GameStrings.couldNotStart: 'INTERNAL',
      WordHuntStrings.tooManyGames(en): 'RATE_LIMITED',
    };
    for (final refusal in refusals.entries) {
      for (final from in ['the top', 'the end']) {
        testWidgets('a refused Play again at 320 by 568, scrolled to $from, '
            'is brought into view: ${refusal.value}', (tester) async {
          await pump(tester, hunt: over(), size: small, fromAPage: true);
          final position =
              tester.state<ScrollableState>(summaryScroll()).position;
          expect(position.maxScrollExtent, greaterThan(0));
          if (from == 'the end') {
            position.jumpTo(position.maxScrollExtent);
            await tester.pumpAndSettle();
          }
          gateway.failNext('createSession', wordHuntRefusal(refusal.value));
          await tester.tap(playAgainButton());
          await tester.pumpAndSettle();
          final line = find.widgetWithText(GameFailureLine, refusal.key);
          expectInView(tester, line);
          // Play again and Back to games are still on screen under it.
          final buttons = tester.getRect(playAgainButton());
          expect(tester.getRect(line).bottom, lessThanOrEqualTo(buttons.top));
          expect(buttons.bottom, lessThanOrEqualTo(small.height));

          // The next tap works: the new hunt opens at its own top.
          await tester.tap(playAgainButton());
          await tester.pumpAndSettle();
          expect(creates(), 2);
          final title = find.text(WordHuntStrings.sentTitle(en, 'Ama'));
          expect(title, findsOneWidget);
          final rect = tester.getRect(title);
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.bottom, lessThanOrEqualTo(small.height));
          final scroll =
              tester
                  .state<ScrollableState>(
                    find.descendant(
                      of: find.byType(WordHuntInvitationScreen),
                      matching: find.byType(Scrollable),
                    ),
                  )
                  .position;
          expect(scroll.pixels, 0);
        });
      }
    }

    testWidgets('with motion on, a refused Play again scrolls into view', (
      tester,
    ) async {
      gateway.hunt = over();
      await pumpWordHuntStep(
        tester,
        overrides: wordHuntOverrides(gateway: gateway),
        live: live,
        step: stepWith('Ama'),
        size: small,
        reduceMotion: false,
      );
      gateway.failNext('createSession', wordHuntRefusal('INTERNAL'));
      await tester.tap(playAgainButton());
      await tester.pump();
      await tester.pump();
      final position = tester.state<ScrollableState>(summaryScroll()).position;
      // Moving, not jumped: part of the way after one frame.
      await tester.pump(const Duration(milliseconds: 60));
      final partWay = position.pixels;
      expect(partWay, greaterThan(0));
      await tester.pumpAndSettle();
      expect(position.pixels, greaterThan(partWay));
      expectInView(
        tester,
        find.widgetWithText(GameFailureLine, GameStrings.couldNotStart),
      );
    });

    testWidgets('two taps on Play again create one hunt', (tester) async {
      await pump(tester, hunt: over(), fromAPage: true);
      final screen = complete(tester);
      screen.onPlayAgain!();
      screen.onPlayAgain!();
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
      // One route in the result's place: back is the page under it.
      GoRouter.of(tester.element(find.byType(WordHuntInvitationScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.text(wordHuntHostOpener), findsOneWidget);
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

          testWidgets('the wait fits $where with a long name: the title, the '
              'time and Back to games on screen', (tester) async {
            await pump(
              tester,
              partnerName: long,
              size: size,
              textScale: scale,
              theme: themed.value,
            );
            expect(find.textContaining(long), findsOneWidget);
            expectFits(
              tester,
              surface: size,
              pinned: [backButton()],
              lead: find.byType(GameWaitingMark),
            );
            final screen = Offset.zero & size;
            final back = tester.getRect(backButton());
            for (final finder in [
              find.text(WordHuntStrings.waitFound(en)),
              find.text('24.3s'),
              find.text(WordHuntStrings.waitLine(en, long)),
            ]) {
              final rect = tester.getRect(finder);
              expect(
                screen.contains(rect.topLeft) &&
                    screen.contains(rect.bottomRight - const Offset(0.1, 0.1)),
                isTrue,
                reason: '$finder is off screen ($rect)',
              );
              expect(rect.bottom, lessThanOrEqualTo(back.top));
            }
          });

          testWidgets('the result fits $where with a long name and the longest '
              'headline: Play again and Back to games on screen, the board '
              'reached by scrolling', (tester) async {
            await pump(
              tester,
              hunt: over(),
              partnerName: long,
              size: size,
              textScale: scale,
              theme: themed.value,
            );
            final headline = WordHuntStrings.headlineTogether(en, long);
            expect(find.text(headline), findsOneWidget);
            expect(find.text(long), findsOneWidget);
            expectFits(
              tester,
              surface: size,
              pinned: [playAgainButton(), backButton()],
              lead: find.text(headline),
            );
            final scrollable = find.descendant(
              of: find.byType(GameCompleteScreen),
              matching: find.byType(Scrollable),
            );
            expect(scrollable, findsOneWidget);
            await tester.scrollUntilVisible(
              boardFinder(),
              80,
              scrollable: scrollable,
            );
            await tester.pumpAndSettle();
            final view = tester.getRect(scrollable);
            final board = tester.getRect(boardFinder());
            final buttons = tester.getRect(playAgainButton());
            // Whole, square, in the scroll view's window and above the
            // buttons, with every tile readable (at least 26 px a cell).
            expect(view.contains(board.topLeft), isTrue, reason: '$board');
            expect(
              view.contains(board.bottomRight - const Offset(0.1, 0.1)),
              isTrue,
              reason: '$board in $view',
            );
            expect(board.bottom, lessThanOrEqualTo(buttons.top));
            expect(board.width, closeTo(board.height, 0.01));
            expect(board.width / 10, greaterThanOrEqualTo(26));
            // The two outcomes are whole: the long name wraps in its panel.
            await tester.scrollUntilVisible(
              find.text(long),
              -80,
              scrollable: scrollable,
            );
            final name = tester.getRect(find.text(long));
            expect(name.left, greaterThanOrEqualTo(0));
            expect(name.right, lessThanOrEqualTo(size.width));
            expect(tester.takeException(), isNull);
          });
        }
      }
    }

    testWidgets('the result fits at 320 by 568: Play again and Back to games '
        'on screen, the board reached by scrolling', (tester) async {
      const size = Size(320, 568);
      await pump(tester, hunt: over(), size: size);
      expectFits(
        tester,
        surface: size,
        pinned: [playAgainButton(), backButton()],
        lead: find.text(WordHuntStrings.headlineTogether(en, 'Ama')),
      );
      final scrollable = find.descendant(
        of: find.byType(GameCompleteScreen),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        boardFinder(),
        80,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();
      final view = tester.getRect(scrollable);
      final board = tester.getRect(boardFinder());
      expect(view.contains(board.topLeft), isTrue);
      expect(view.contains(board.bottomRight - const Offset(0.1, 0.1)), isTrue);
      expect(
        board.bottom,
        lessThanOrEqualTo(tester.getRect(playAgainButton()).top),
      );
      final screen = Offset.zero & size;
      for (final button in [playAgainButton(), backButton()]) {
        final rect = tester.getRect(button);
        expect(screen.contains(rect.topLeft), isTrue);
        expect(
          screen.contains(rect.bottomRight - const Offset(0.1, 0.1)),
          isTrue,
        );
      }
    });
  });

  group('the words', () {
    test('the last words of seven sentences stay together on a line', () {
      const nbsp = ' ';
      final sentences = <String, (String, String)>{
        'waitFound': (WordHuntStrings.waitFound(en), 'You found it'),
        'waitNotFound': (
          WordHuntStrings.waitNotFound(en),
          'You did not find it this time',
        ),
        'didNotFindIt': (WordHuntStrings.didNotFindIt(en), 'Did not find it'),
        'headlineTogether': (
          WordHuntStrings.headlineTogether(en, 'Ama'),
          'You and Ama found it',
        ),
        'headlineYou': (WordHuntStrings.headlineYou(en), 'You found it'),
        'headlinePartner': (
          WordHuntStrings.headlinePartner(en, 'Ama'),
          'Ama found it',
        ),
        'headlineNobody': (
          WordHuntStrings.headlineNobody(en),
          'Nobody found it this time',
        ),
      };
      expect(sentences, hasLength(7));
      for (final entry in sentences.entries) {
        final (drawn, words) = entry.value;
        // The plan's words, unchanged; one non-breaking space, before the
        // last word.
        expect(drawn.replaceAll(nbsp, ' '), words, reason: entry.key);
        expect(nbsp.allMatches(drawn), hasLength(1), reason: entry.key);
        expect(
          drawn.substring(drawn.indexOf(nbsp) + 1),
          words.split(' ').last,
          reason: entry.key,
        );
      }
    });
  });

  group('pictures', () {
    Future<void> picture(
      WidgetTester tester,
      WordHuntFacts hunt,
      Type screen,
      String name, {
      Size size = phone,
    }) async {
      await pump(tester, hunt: hunt, size: size);
      expect(find.byType(screen), findsOneWidget);
      await expectLater(
        find.byType(screen),
        matchesGoldenFile('goldens/$name.png'),
      );
    }

    testWidgets('the wait, found, on a phone', (tester) async {
      await picture(
        tester,
        waitingFound,
        WordHuntWaitScreen,
        'wait_found.phone',
      );
    }, skip: !Platform.isMacOS);

    testWidgets('the wait, not found, on a phone', (tester) async {
      await picture(
        tester,
        waitingStopped,
        WordHuntWaitScreen,
        'wait_not_found.phone',
      );
    }, skip: !Platform.isMacOS);

    final results = {
      'result_together.phone': over(),
      'result_you.phone': over(partner: WordHuntStatus.gaveUp),
      'result_partner.phone': over(mine: WordHuntStatus.gaveUp),
      'result_nobody.phone': over(
        mine: WordHuntStatus.timedOut,
        partner: WordHuntStatus.gaveUp,
      ),
      'result_never_started.phone': neverStarted,
    };
    for (final result in results.entries) {
      testWidgets('the picture ${result.key}', (tester) async {
        await picture(tester, result.value, WordHuntResultScreen, result.key);
      }, skip: !Platform.isMacOS);
    }

    testWidgets(
      'nobody found it at 360 by 640: each panel\'s line whole',
      (tester) async {
        await picture(
          tester,
          over(mine: WordHuntStatus.timedOut, partner: WordHuntStatus.gaveUp),
          WordHuntResultScreen,
          'result_nobody.360',
          size: const Size(360, 640),
        );
      },
      skip: !Platform.isMacOS,
    );

    testWidgets('the result at 320 by 568', (tester) async {
      await picture(
        tester,
        over(),
        WordHuntResultScreen,
        'result.small',
        size: const Size(320, 568),
      );
    }, skip: !Platform.isMacOS);
  });
}
