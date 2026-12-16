import 'dart:async';

import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_invitation_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_game_ui.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import 'support/snakes_fakes.dart';
import 'support/snakes_host.dart';
import '../support/en.dart';

/// Snakes and Ladders' frame and its invitation, both faces: what they say,
/// Join the game, Not now and Cancel invitation each through a write gate
/// (the four write rules and two taps), a decline sent only for a game still
/// waiting, the gear's Leave game and How to play, and a failure line that
/// is on screen on a small phone.
void main() {
  setUpAll(loadGameTestFonts);

  const theirs = SnakesFacts.invited();
  const mine = SnakesFacts.invited(from: snakesMe);

  final theirTitle = SnakesStrings.invitationTitle(en, 'Ama');
  final myTitle = SnakesStrings.sentTitle(en, 'Ama');
  final joinFailed = SnakesStrings.joinFailed(en);
  const notThrough = GameStrings.notThrough;
  const playStep = 'step:play';
  const endedStep = 'step:endedUnplayed';

  late FakeSnakesGateway gateway;
  late ControlledLive live;

  setUp(() {
    gateway = FakeSnakesGateway(game: theirs);
    live = ControlledLive();
  });
  tearDown(() => gateway.verifyAllUsed());

  Future<void> pump(
    WidgetTester tester, {
    SnakesFacts game = theirs,
    String? partnerName = 'Ama',
    bool fromAPage = false,
    Size size = phone,
    double textScale = 1,
    ThemeData? theme,
    List<Override> also = const [],
    Widget Function(SnakesReading reading)? step,
  }) async {
    gateway.game = game;
    await pumpSnakesStep(
      tester,
      overrides: [
        ...snakesOverrides(gateway: gateway, partnerName: partnerName),
        ...also,
      ],
      live: live,
      step:
          step ??
          (reading) => snakesStepsSoFar(reading, partnerName: partnerName),
      fromAPage: fromAPage,
      size: size,
      textScale: textScale,
      theme: theme,
    );
  }

  /// Pumped again from nothing: a fresh scope, a fresh live stream.
  Future<void> repump(
    WidgetTester tester, {
    SnakesFacts game = theirs,
    String? partnerName = 'Ama',
    bool fromAPage = false,
    Widget Function(SnakesReading reading)? step,
  }) async {
    await tester.pumpWidget(const SizedBox());
    live = ControlledLive();
    await pump(
      tester,
      game: game,
      partnerName: partnerName,
      fromAPage: fromAPage,
      step: step,
    );
  }

  Finder joinButton() =>
      find.widgetWithText(GamePrimaryButton, SnakesStrings.join(en));
  GamePrimaryButton join(WidgetTester tester) =>
      tester.widget<GamePrimaryButton>(joinButton());
  GameSecondaryButton secondary(WidgetTester tester, String label) =>
      tester.widget<GameSecondaryButton>(
        find.widgetWithText(GameSecondaryButton, label),
      );
  int reads() => gateway.count('getState');
  int marks(WidgetTester tester) =>
      snakesHostContainer(tester).read(gameWriteLandedProvider('s1'));

  /// The partner joined [mine] and rolled a 3: the die is the viewer's.
  final joinedAndRolled = mine
      .copyWith(
        status: 'active',
        currentTurn: snakesPartner,
        startedAt: const Duration(minutes: -5),
      )
      .after([3], startAt: const Duration(minutes: -4));

  group('what they say', () {
    testWidgets('both faces stand on the shared invite screen, with the '
        'game\'s art (owner 2026-12-12)', (tester) async {
      await pump(tester);
      expect(find.byType(GameInviteScreen), findsOneWidget);
      expect(find.byType(GameArtwork), findsOneWidget);
      expect(find.text('Waiting for you'), findsOneWidget);

      await pump(tester, game: mine);
      expect(find.byType(GameInviteScreen), findsOneWidget);
      expect(find.text('Invitation sent'), findsOneWidget);
    });

    testWidgets('their invitation: who started it, Join the game and Not now', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text(theirTitle), findsOneWidget);
      expect(theirTitle, 'Ama started a game');
      expect(find.text(SnakesStrings.invitationBody(en)), findsOneWidget);
      expect(joinButton(), findsOneWidget);
      expect(
        find.widgetWithText(GameSecondaryButton, SnakesStrings.notNow(en)),
        findsOneWidget,
      );
      expect(find.text(SnakesStrings.cancelInvitation(en)), findsNothing);
      // Opened, it reads once and writes nothing.
      expect(gateway.calls, ['getState']);
    });

    testWidgets(
      'my invitation: waiting for them, and Cancel invitation alone',
      (tester) async {
        await pump(tester, game: mine);

        expect(find.text(myTitle), findsOneWidget);
        expect(myTitle, 'Waiting for Ama to join');
        expect(find.text(SnakesStrings.sentBody(en, 'Ama')), findsOneWidget);
        expect(find.byType(GameWaitingMark), findsOneWidget);
        expect(
          find.widgetWithText(
            GameSecondaryButton,
            SnakesStrings.cancelInvitation(en),
          ),
          findsOneWidget,
        );
        expect(joinButton(), findsNothing);
        expect(find.text(SnakesStrings.notNow(en)), findsNothing);
        expect(gateway.calls, ['getState']);

        // The control: on theirs, Join is there.
        await repump(tester);
        expect(joinButton(), findsOneWidget);
        expect(find.text(SnakesStrings.cancelInvitation(en)), findsNothing);
      },
    );

    testWidgets('an unknown partner is your partner in each', (tester) async {
      await pump(tester, partnerName: null);
      expect(find.text('Your partner started a game'), findsOneWidget);

      await repump(tester, game: mine, partnerName: null);
      expect(find.text('Waiting for your partner to join'), findsOneWidget);
      expect(
        find.text(
          'The invitation is in your chat. Your partner has the opening '
          'roll after joining.',
        ),
        findsOneWidget,
      );
      // Never "Partner" on its own, never "both".
      expect(find.textContaining('Partner'), findsNothing);
      expect(find.textContaining('both'), findsNothing);
    });
  });

  group('Join the game', () {
    testWidgets('Join that fails says so in place, re-reads nothing, and '
        'works again', (tester) async {
      gateway.failNext('acceptSession', Exception('offline'));
      await pump(tester);
      // The control: nothing has failed yet.
      expect(find.text(joinFailed), findsNothing);
      final before = reads();

      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(gateway.count('acceptSession'), 1);
      expect(find.text(joinFailed), findsOneWidget);
      expect(find.text(theirTitle), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
      // Nothing a session router watches was invalidated or marked.
      expect(reads(), before);
      expect(marks(tester), 0);
      expect(join(tester).busy, isFalse);
      expect(join(tester).onTap, isNotNull);

      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(gateway.count('acceptSession'), 2);
      // The control: after a success the game is read again.
      expect(reads(), before + 1);
      expect(find.text(playStep), findsOneWidget);
      expect(find.text(joinFailed), findsNothing);
    });

    testWidgets('Join that worked keeps the buttons quiet until the game is '
        'back with data', (tester) async {
      await pump(tester);
      final reread = Completer<void>();
      gateway.holdNext('getState', reread);

      await tester.tap(joinButton());
      await tester.pump();
      await tester.pump();
      expect(gateway.count('acceptSession'), 1);
      expect(reads(), 2);
      // In, and the game being read again: still the invitation, quiet.
      expect(find.text(theirTitle), findsOneWidget);
      expect(join(tester).busy, isTrue);
      expect(join(tester).onTap, isNull);
      expect(secondary(tester, SnakesStrings.notNow(en)).onTap, isNull);

      await tester.tap(find.text(SnakesStrings.notNow(en)));
      await tester.pump();
      expect(gateway.count('declineSession'), 0);
      expect(reads(), 2);

      reread.complete();
      await tester.pumpAndSettle();
      expect(find.text(playStep), findsOneWidget);
      expect(gateway.count('acceptSession'), 1);
    });

    testWidgets('Join that worked, and the re-read fails: the error with Try '
        'again', (tester) async {
      await pump(tester);
      gateway.failNext('getState', Exception('offline'));

      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(find.text(snakesHostError), findsOneWidget);
      expect(find.text(snakesHostTryAgain), findsOneWidget);
      // Never the old screen with live buttons.
      expect(find.text(theirTitle), findsNothing);
      expect(joinButton(), findsNothing);

      await tester.tap(find.text(snakesHostTryAgain));
      await tester.pumpAndSettle();
      expect(find.text(playStep), findsOneWidget);
      expect(gateway.count('acceptSession'), 1);
    });

    testWidgets('Join that worked and the invitation is shown again: Join '
        'takes a tap again', (tester) async {
      await pump(tester);
      // The server took it, and the game still reads as their invitation.
      gateway.onCall = (name) {
        if (name == 'getState') gateway.game = theirs;
      };

      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(gateway.count('acceptSession'), 1);
      expect(find.text(theirTitle), findsOneWidget);
      expect(join(tester).busy, isFalse);
      expect(join(tester).onTap, isNotNull);

      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(gateway.count('acceptSession'), 2);
    });

    testWidgets('two taps on Join join once', (tester) async {
      await pump(tester);
      final accepting = Completer<void>();
      gateway.holdNext('acceptSession', accepting);

      // The handler twice, in one frame. The check at the handler's top
      // refuses the second: it reads the gate's busy, set before the first
      // await. Without the gate (Join's write called directly), two.
      final tap = join(tester).onTap!;
      tap();
      tap();
      await tester.pump();
      expect(gateway.count('acceptSession'), 1);

      accepting.complete();
      await tester.pumpAndSettle();
      expect(gateway.count('acceptSession'), 1);
      expect(find.text(playStep), findsOneWidget);
    });

    testWidgets(
      'Join when the game has moved reads it again and says nothing',
      (tester) async {
        await pump(tester);
        final before = reads();
        // The partner cancelled it; no event reached this phone. The server
        // refuses the Join: SESSION_EXPIRED.
        gateway.game = theirs.copyWith(status: 'abandoned');

        await tester.tap(joinButton());
        await tester.pumpAndSettle();
        expect(gateway.count('acceptSession'), 1);
        expect(reads(), before + 1);
        expect(find.text(endedStep), findsOneWidget);
        expect(find.text(joinFailed), findsNothing);
        expect(find.text(notThrough), findsNothing);
      },
    );

    testWidgets('opened after a Join that failed on the landing page, the '
        'failure shows from the first frame, once', (tester) async {
      // The opening read held, so the invitation's first frame can be seen.
      final opening = Completer<void>();
      gateway.holdNext('getState', opening);
      final flag = [
        snakesJoinFailedProvider.overrideWith((ref, id) => id == 's1'),
      ];
      await pump(tester, fromAPage: true, also: flag);
      expect(find.text(snakesHostLoading), findsOneWidget);
      opening.complete();
      // One frame at a time, up to the invitation's first.
      for (var i = 0; i < 10 && find.text(theirTitle).evaluate().isEmpty; i++) {
        await tester.pump();
      }
      expect(find.text(theirTitle), findsOneWidget);
      expect(find.text(joinFailed), findsOneWidget);
      // Cleared after that frame.
      final container = snakesHostContainer(tester);
      expect(container.read(snakesJoinFailedProvider('s1')), isFalse);
      await tester.pumpAndSettle();
      expect(find.text(joinFailed), findsOneWidget);

      // Once: back to the page under it, and opened again in the SAME
      // scope, still the invitation: not said.
      Navigator.of(tester.element(find.byType(SnakesInvitationScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(SnakesInvitationScreen), findsNothing);
      await tester.tap(find.text(snakesHostOpener));
      await tester.pumpAndSettle();
      expect(identical(snakesHostContainer(tester), container), isTrue);
      expect(find.text(theirTitle), findsOneWidget);
      expect(find.text(joinFailed), findsNothing);

      // Join tried again clears the line while it runs.
      await tester.pumpWidget(const SizedBox());
      live = ControlledLive();
      await pump(tester, also: flag);
      expect(find.text(joinFailed), findsOneWidget);
      final accepting = Completer<void>();
      gateway.holdNext('acceptSession', accepting);
      await tester.tap(joinButton());
      await tester.pump();
      expect(join(tester).busy, isTrue);
      expect(find.text(joinFailed), findsNothing);
      accepting.complete();
      await tester.pumpAndSettle();
      expect(find.text(playStep), findsOneWidget);
      expect(find.text(joinFailed), findsNothing);
    });

    testWidgets('the sent face never says a Join failed: on one phone shared '
        'by both accounts, the flag may be the other account\'s', (
      tester,
    ) async {
      final flag = [
        snakesJoinFailedProvider.overrideWith((ref, id) => id == 's1'),
      ];
      await pump(tester, game: mine, also: flag);
      expect(find.text(myTitle), findsOneWidget);
      expect(find.text(SnakesStrings.cancelInvitation(en)), findsOneWidget);
      expect(find.text(joinFailed), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text(joinFailed), findsNothing);
      // Neither said nor cleared here: the flag is left as it was.
      expect(
        snakesHostContainer(tester).read(snakesJoinFailedProvider('s1')),
        isTrue,
      );

      // The control: the received face, under the same flag, says it.
      await tester.pumpWidget(const SizedBox());
      live = ControlledLive();
      await pump(tester, also: flag);
      expect(find.text(theirTitle), findsOneWidget);
      expect(find.text(joinFailed), findsOneWidget);
    });
  });

  // Not now (their invitation) and Cancel invitation (mine): one guarded
  // decline, under the same rules, by name.
  for (final (label, game) in [
    (SnakesStrings.notNow(en), theirs),
    (SnakesStrings.cancelInvitation(en), mine),
  ]) {
    final sent = game.initiatorId == snakesMe;
    final title = sent ? myTitle : theirTitle;
    group(label, () {
      testWidgets('$label that fails says so, stays, and works again', (
        tester,
      ) async {
        gateway.failNext('declineSession', Exception('offline'));
        await pump(tester, game: game, fromAPage: true);
        expect(find.text(notThrough), findsNothing);
        final before = reads();

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 1);
        expect(find.text(notThrough), findsOneWidget);
        expect(find.text(joinFailed), findsNothing);
        expect(find.textContaining('offline'), findsNothing);
        // Stays: the route was not popped.
        expect(find.text(title), findsOneWidget);
        expect(find.text(snakesHostOpener), findsNothing);
        // The check's own read, and nothing a session router watches.
        expect(reads(), before + 1);
        expect(marks(tester), 0);
        expect(secondary(tester, label).onTap, isNotNull);

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 2);
        expect(find.text(snakesHostOpener), findsOneWidget);
        expect(find.byType(SnakesInvitationScreen), findsNothing);
      });

      testWidgets('$label whose check read fails says so, sends nothing, '
          'and works again', (tester) async {
        await pump(tester, game: game, fromAPage: true);
        final opened = gateway.log.length;
        // Offline: the check's read, the next getState, fails.
        gateway.failNext('getState', Exception('offline'));

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        // The check only: nothing was declined.
        expect(gateway.calls.sublist(opened), ['getState']);
        expect(find.text(notThrough), findsOneWidget);
        expect(find.textContaining('offline'), findsNothing);
        expect(find.bySemanticsLabel(GameStrings.working), findsNothing);
        // Stays: the route was not popped, nothing was marked.
        expect(find.text(title), findsOneWidget);
        expect(find.text(snakesHostOpener), findsNothing);
        expect(marks(tester), 0);
        expect(secondary(tester, label).onTap, isNotNull);

        // The control: the next tap, the game still invited, declines.
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 1);
        expect(find.text(snakesHostOpener), findsOneWidget);
      });

      testWidgets('$label shows it is working while it is sent', (
        tester,
      ) async {
        await pump(tester, game: game, fromAPage: true);
        // The control: nothing is working yet.
        expect(find.bySemanticsLabel(GameStrings.working), findsNothing);
        final checking = Completer<void>();
        final declining = Completer<void>();
        gateway.holdNext('getState', checking);
        gateway.holdNext('declineSession', declining);

        await tester.tap(find.text(label));
        await tester.pump();
        // The check is being read: working, and nothing takes a tap.
        expect(reads(), 2);
        expect(gateway.count('declineSession'), 0);
        expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);
        expect(secondary(tester, label).onTap, isNull);
        if (!sent) expect(join(tester).onTap, isNull);

        checking.complete();
        await tester.pump();
        await tester.pump();
        // The decline is being sent: still working.
        expect(gateway.count('declineSession'), 1);
        expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);
        expect(secondary(tester, label).onTap, isNull);

        declining.complete();
        await tester.pumpAndSettle();
        expect(find.text(snakesHostOpener), findsOneWidget);
      });

      testWidgets('$label that worked goes back by the game\'s own route', (
        tester,
      ) async {
        await pump(tester, game: game, fromAPage: true);
        final before = reads();
        // Where the couple stands, read once and kept, as the landing page
        // under the game keeps it.
        final container = snakesHostContainer(tester);
        final standing = snakesStandingProvider(snakesMe);
        await container.read(standing.future);
        container.read(standing);
        final standingReads = gateway.count('getActiveSession');
        expect(standingReads, 1);
        final declining = Completer<void>();
        gateway.holdNext('declineSession', declining);

        await tester.tap(find.text(label));
        await tester.pump();
        await tester.pump();
        expect(gateway.count('declineSession'), 1);
        // While it runs, the player opens the gear's sheet over the screen.
        await tester.tap(find.bySemanticsLabel(GameStrings.settings));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);

        declining.complete();
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 1);
        expect(gateway.games['s1']!.status, 'abandoned');
        // The game's own route left, not just the sheet; nothing read again
        // but the check.
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.text(snakesHostOpener), findsOneWidget);
        expect(find.byType(GameSessionGate), findsNothing);
        expect(reads(), before + 1);
        expect(tester.takeException(), isNull);
        // Dropped before leaving: read again, it asks the server.
        await container.read(standing.future);
        expect(gateway.count('getActiveSession'), standingReads + 1);
      });

      testWidgets('$label with nowhere to go back to reads the game again; '
          'that read failing is the error', (tester) async {
        await pump(tester, game: game);
        final before = reads();
        final reread = Completer<void>();
        // The next getState is the check; the one after it, the re-read.
        var checked = false;
        gateway.onCall = (name) {
          if (name != 'getState' || checked) return;
          checked = true;
          gateway.holdNext('getState', reread);
        };

        await tester.tap(find.text(label));
        await tester.pump();
        await tester.pump();
        await tester.pump();
        expect(gateway.count('declineSession'), 1);
        expect(reads(), before + 2);
        // Being read again: still this screen, every button quiet, the
        // quieter button's ring above them.
        expect(find.text(title), findsOneWidget);
        expect(secondary(tester, label).onTap, isNull);
        if (!sent) expect(join(tester).onTap, isNull);
        expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);
        await tester.tap(find.text(label));
        await tester.pump();
        expect(gateway.count('declineSession'), 1);

        reread.complete();
        await tester.pumpAndSettle();
        expect(find.text(endedStep), findsOneWidget);

        // That read failing: the error with Try again, never the screen.
        await repump(tester, game: game);
        checked = false;
        gateway.onCall = (name) {
          if (name != 'getState' || checked) return;
          checked = true;
          gateway.failNext('getState', Exception('offline'));
        };
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 2);
        expect(find.text(snakesHostError), findsOneWidget);
        expect(find.text(title), findsNothing);
        expect(find.text(label), findsNothing);
        await tester.tap(find.text(snakesHostTryAgain));
        await tester.pumpAndSettle();
        expect(find.text(endedStep), findsOneWidget);
      });

      testWidgets('two taps on $label decline once and pop once', (
        tester,
      ) async {
        await pump(tester, game: game, fromAPage: true);
        final before = reads();
        final declining = Completer<void>();
        gateway.holdNext('declineSession', declining);

        final tap = secondary(tester, label).onTap!;
        tap();
        tap();
        await tester.pump();
        await tester.pump();
        // One check, one decline.
        expect(reads(), before + 1);
        expect(gateway.count('declineSession'), 1);

        declining.complete();
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 1);
        // Back on the page it came from, and that page is still there.
        expect(find.text(snakesHostOpener), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }

  group('a decline sent only for a game still waiting', () {
    testWidgets('Cancel invitation after the partner joined ends nothing: the '
        'game is drawn from the check\'s read', (tester) async {
      await pump(tester, game: mine, fromAPage: true);
      expect(gateway.calls, ['getState']);
      // The partner joined and rolled; no live event was heard: the
      // invitation is still on screen.
      gateway.game = joinedAndRolled;
      expect(find.text(myTitle), findsOneWidget);

      await tester.tap(find.text(SnakesStrings.cancelInvitation(en)));
      await tester.pumpAndSettle();
      // The check, and nothing sent: the game in play is not ended.
      expect(gateway.calls, ['getState', 'getState']);
      expect(gateway.count('declineSession'), 0);
      expect(gateway.games['s1']!.status, 'active');
      // The next step, drawn from the check's own read (no third read).
      expect(find.text(playStep), findsOneWidget);
      expect(find.byType(SnakesInvitationScreen), findsNothing);
      expect(find.text(notThrough), findsNothing);
      // It did not leave.
      expect(find.text(snakesHostOpener), findsNothing);
      expect(tester.takeException(), isNull);

      // Its control: the same tap on a game still invited sends the decline.
      await repump(tester, game: mine, fromAPage: true);
      await tester.tap(find.text(SnakesStrings.cancelInvitation(en)));
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 1);
      expect(find.text(snakesHostOpener), findsOneWidget);
    });

    testWidgets('Not now on an invitation that was cancelled meanwhile ends '
        'nothing and says nothing', (tester) async {
      await pump(tester, fromAPage: true);
      expect(gateway.calls, ['getState']);
      // The partner cancelled it; no live event was heard.
      gateway.game = theirs.copyWith(status: 'abandoned');
      expect(find.text(theirTitle), findsOneWidget);

      await tester.tap(find.text(SnakesStrings.notNow(en)));
      await tester.pumpAndSettle();
      expect(gateway.calls, ['getState', 'getState']);
      expect(gateway.count('declineSession'), 0);
      // What is true, from the check's read; no failure line, no leaving.
      expect(find.text(endedStep), findsOneWidget);
      expect(find.text(notThrough), findsNothing);
      expect(find.text(joinFailed), findsNothing);
      expect(find.text(snakesHostOpener), findsNothing);

      // Its control: still invited, the same tap sends the decline.
      await repump(tester, fromAPage: true);
      await tester.tap(find.text(SnakesStrings.notNow(en)));
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 1);
      expect(find.text(snakesHostOpener), findsOneWidget);
    });

    testWidgets('Cancel invitation sent as the partner joins: the board, their '
        'roll, and nothing ended', (tester) async {
      await pump(tester, game: mine, fromAPage: true);
      expect(gateway.calls, ['getState']);
      // The check read says invited; the partner's Join and roll land as
      // the decline is made, before the server takes it.
      gateway.onCall = (name) {
        if (name == 'declineSession') gateway.game = joinedAndRolled;
      };

      await tester.tap(find.text(SnakesStrings.cancelInvitation(en)));
      await tester.pumpAndSettle();
      // The check, the decline (refused: STATE_CHANGED), the game read again.
      expect(gateway.calls, ['getState', 'getState', 'declineSession', 'getState']);
      expect(gateway.log[2].whileStatus, 'invited');
      expect(gateway.games['s1']!.status, 'active');
      // The game as it now is: in play, the partner's roll, the die mine.
      expect(find.text(playStep), findsOneWidget);
      expect(find.byType(SnakesInvitationScreen), findsNothing);
      final held =
          snakesHostContainer(tester).read(snakesReadingProvider('s1')).value!;
      expect(held.session!.status, 'active');
      expect(held.session!.turns, hasLength(1));
      expect(snakesCanRoll(held), isTrue);
      // No failure line, and it did not leave.
      expect(find.text(notThrough), findsNothing);
      expect(find.text(snakesHostOpener), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Not now sent as the inviter cancels: it ended before it was '
        'played, and no failure line', (tester) async {
      await pump(tester);
      expect(gateway.calls, ['getState']);
      // The check read says invited; their Cancel lands as Not now is made.
      gateway.onCall = (name) {
        if (name == 'declineSession') {
          gateway.game = theirs.copyWith(status: 'abandoned');
        }
      };

      await tester.tap(find.text(SnakesStrings.notNow(en)));
      await tester.pumpAndSettle();
      // Already ended is done: nowhere to go back to, so it is read again.
      expect(gateway.calls, ['getState', 'getState', 'declineSession', 'getState']);
      expect(gateway.log[2].whileStatus, 'invited');
      expect(find.text(endedStep), findsOneWidget);
      expect(find.text(notThrough), findsNothing);
      expect(find.text(joinFailed), findsNothing);
      expect(tester.takeException(), isNull);
      // The positive control of "no failure line": a refused Not now says it.
      await repump(tester);
      gateway.failNext('declineSession', snakesRefusal('FORBIDDEN'));
      await tester.tap(find.text(SnakesStrings.notNow(en)));
      await tester.pumpAndSettle();
      expect(find.text(notThrough), findsOneWidget);
    });
  });

  group('one write at a time', () {
    testWidgets('Join and Not now in one frame write once', (tester) async {
      for (final joinFirst in [true, false]) {
        if (joinFirst) {
          await pump(tester, fromAPage: true);
        } else {
          await repump(tester, fromAPage: true);
        }
        final opened = gateway.log.length;
        final held = Completer<void>();
        // Whichever goes first is held, so it is seen before it answers:
        // Join's accept, or Not now's check.
        gateway.holdNext(joinFirst ? 'acceptSession' : 'getState', held);
        final joinTap = join(tester).onTap!;
        final notNowTap = secondary(tester, SnakesStrings.notNow(en)).onTap!;
        if (joinFirst) {
          joinTap();
          notNowTap();
        } else {
          notNowTap();
          joinTap();
        }
        await tester.pump();
        expect(gateway.calls.sublist(opened), [
          joinFirst ? 'acceptSession' : 'getState',
        ]);

        held.complete();
        await tester.pumpAndSettle();
        final written = gateway.calls.sublist(opened);
        expect(
          written.where((c) => c == 'acceptSession' || c == 'declineSession'),
          [joinFirst ? 'acceptSession' : 'declineSession'],
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('the frame', () {
    Widget framed(SnakesReading reading) =>
        const SnakesScaffold(child: Text('framed'));

    Future<void> openSupport(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel(GameStrings.settings));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(GameStrings.support));
      await tester.pumpAndSettle();
    }

    testWidgets('the frame: Leave game is offered only under a '
        'GameLeaveScope', (tester) async {
      await pump(tester, step: framed);
      expect(find.text('framed'), findsOneWidget);
      await openSupport(tester);
      // The control for the row's absence: the Support tab is showing.
      expect(find.text(GameStrings.howToPlay), findsOneWidget);
      expect(find.text(GameStrings.leaveGame), findsNothing);

      // The control: with one above, the row is there and is its onLeave.
      var left = 0;
      await repump(
        tester,
        step:
            (reading) => GameLeaveScope(
              onLeave: () => left++,
              child: const SnakesScaffold(child: Text('framed')),
            ),
      );
      await openSupport(tester);
      expect(find.text(GameStrings.leaveGame), findsOneWidget);
      await tester.tap(find.text(GameStrings.leaveGame));
      await tester.pumpAndSettle();
      expect(left, 1);
    });

    testWidgets('How to play from a settings sheet that outlived its screen '
        'opens the rules', (tester) async {
      await pump(tester, game: mine);
      await openSupport(tester);
      final before = reads();
      // The partner joins under the open sheet: the host draws another step.
      gateway.game = joinedAndRolled;
      live.fire();
      await tester.pumpAndSettle();
      // The event landed: the game was read again.
      expect(reads(), before + 1);
      expect(find.byType(SnakesInvitationScreen), findsNothing);
      expect(find.text(playStep), findsOneWidget);
      expect(find.byType(BottomSheet), findsOneWidget);

      await tester.tap(find.text(GameStrings.howToPlay));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The rules sheet, over the settings sheet.
      expect(find.text('1. ${SnakesStrings.howToPlay(en).first}'), findsOneWidget);
    });

    testWidgets('the status screen: its message and its action', (
      tester,
    ) async {
      var tapped = 0;
      await pump(
        tester,
        step:
            (reading) => SnakesStatusScreen(
              icon: Icons.search_off_rounded,
              title: SnakesStrings.notFoundTitle(en),
              actionLabel: GameStrings.backToGames,
              onAction: () => tapped++,
            ),
      );
      expect(find.text(SnakesStrings.notFoundTitle(en)), findsOneWidget);
      await tester.tap(find.text(GameStrings.backToGames));
      await tester.pump();
      expect(tapped, 1);

      // The loading screen: the breathing mark, no spinner.
      await repump(tester, step: (reading) => const SnakesLoadingScreen());
      expect(find.byType(GameWaitingMark), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('a failure line on a small phone', () {
    const long = 'Bartholomew-James';
    const small = Size(320, 568);
    test('there is something to fit', () => expect(fitThemes, isNotEmpty));
    for (final themed in fitThemes.entries) {
      for (final scale in const [1.0, 1.3]) {
        for (final face in ['invitation', 'invitation_sent']) {
          testWidgets('$face with its failure line fits 320 by 568 at text '
              '$scale with a long name'
              '${fitThemeSuffix(themed.key, themed.value)}', (tester) async {
            final received = face == 'invitation';
            if (received) {
              gateway.failNext('acceptSession', Exception('offline'));
            } else {
              gateway.failNext('declineSession', Exception('offline'));
            }
            await pump(
              tester,
              game: received ? theirs : mine,
              partnerName: long,
              size: small,
              textScale: scale,
              theme: themed.value,
            );
            expect(find.textContaining(long), findsWidgets);
            await tester.tap(
              received
                  ? joinButton()
                  : find.text(SnakesStrings.cancelInvitation(en)),
            );
            await tester.pumpAndSettle();
            final line = find.text(received ? joinFailed : notThrough);
            expect(line, findsOneWidget);
            // On screen, whole, and above the buttons.
            final rect = tester.getRect(line);
            final first = tester.getRect(
              received
                  ? joinButton()
                  : find.widgetWithText(
                    GameSecondaryButton,
                    SnakesStrings.cancelInvitation(en),
                  ),
            );
            expect(rect.top, greaterThanOrEqualTo(0));
            expect(rect.left, greaterThanOrEqualTo(0));
            expect(rect.right, lessThanOrEqualTo(small.width));
            expect(rect.bottom, lessThanOrEqualTo(first.top));
            expectFits(
              tester,
              surface: small,
              pinned: [
                if (received) joinButton(),
                find.widgetWithText(
                  GameSecondaryButton,
                  received
                      ? SnakesStrings.notNow(en)
                      : SnakesStrings.cancelInvitation(en),
                ),
              ],
              lead: find.byKey(const ValueKey('game-invite-status')),
            );
          });
        }
      }
    }
  });

  group('the host', () {
    testWidgets('a second live stream in the overrides fails the pump, by '
        'name', (tester) async {
      final other = ControlledLive();
      addTearDown(other.close);
      await expectLater(
        pumpSnakesStep(
          tester,
          overrides: snakesOverrides(gateway: gateway, live: other),
          live: live,
          step: snakesStepsSoFar,
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('live:'),
          ),
        ),
      );
      // The control: the host's own stream alone pumps.
      await pump(tester);
      expect(find.text(theirTitle), findsOneWidget);
    });
  });
}
