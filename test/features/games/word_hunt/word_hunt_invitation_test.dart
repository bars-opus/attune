import 'dart:async';
import 'dart:io';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_invitation_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_start_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_where_it_sits.dart';
import 'support/word_hunt_fakes.dart';
import 'support/word_hunt_host.dart';
import '../support/en.dart';

/// Word Hunt's invitation, both faces: what they say, Join the hunt, Not
/// now and Cancel invitation each through a write gate (the four write
/// rules and two taps), a refusal that is news, the partner acting while
/// it is open, and how it reads and fits.
void main() {
  setUpAll(loadGameTestFonts);

  const theirs = WordHuntFacts(status: 'invited');
  const mine = WordHuntFacts(status: 'invited', viewerSent: true);
  const ended = WordHuntFacts(status: 'abandoned');

  final theirTitle = WordHuntStrings.invitationTitle(en, 'Ama');
  final myTitle = WordHuntStrings.sentTitle(en, 'Ama');
  final startTitle = WordHuntStrings.startTitle(en, wordHuntWord.length);
  final joinFailed = WordHuntStrings.joinFailed(en);
  const notThrough = GameStrings.notThrough;
  const endedStep = 'step:endedUnplayed';

  late FakeWordHuntGateway gateway;
  late ControlledLive live;

  setUp(() {
    gateway = FakeWordHuntGateway(hunt: theirs);
    live = ControlledLive();
  });
  tearDown(() => gateway.verifyAllUsed());

  Future<void> pump(
    WidgetTester tester, {
    WordHuntFacts hunt = theirs,
    String? partnerName = 'Ama',
    bool fromAPage = false,
    Size size = phone,
    double textScale = 1,
    ThemeData? theme,
    List<Override> also = const [],
  }) async {
    gateway.hunt = hunt;
    await pumpWordHuntStep(
      tester,
      overrides: [
        ...wordHuntOverrides(gateway: gateway, partnerName: partnerName),
        ...also,
      ],
      live: live,
      step: (reading) => wordHuntStepsSoFar(reading, partnerName: partnerName),
      fromAPage: fromAPage,
      size: size,
      textScale: textScale,
      theme: theme,
    );
  }

  /// Pumped again from nothing: a fresh scope, a fresh live stream.
  Future<void> repump(
    WidgetTester tester, {
    WordHuntFacts hunt = theirs,
    String? partnerName = 'Ama',
    bool fromAPage = false,
  }) async {
    await tester.pumpWidget(const SizedBox());
    live = ControlledLive();
    await pump(
      tester,
      hunt: hunt,
      partnerName: partnerName,
      fromAPage: fromAPage,
    );
  }

  Finder joinButton() =>
      find.widgetWithText(GamePrimaryButton, WordHuntStrings.join(en));
  GamePrimaryButton join(WidgetTester tester) =>
      tester.widget<GamePrimaryButton>(joinButton());
  GameSecondaryButton secondary(WidgetTester tester, String label) =>
      tester.widget<GameSecondaryButton>(
        find.widgetWithText(GameSecondaryButton, label),
      );
  int reads() => gateway.count('getState');
  int marks(WidgetTester tester) =>
      wordHuntHostContainer(tester).read(gameWriteLandedProvider('s1'));

  group('what they say', () {
    testWidgets('both faces stand on the shared invite screen, with the '
        'hunt\'s art (owner 2026-12-12)', (tester) async {
      await pump(tester);
      expect(find.byType(GameInviteScreen), findsOneWidget);
      expect(find.byType(GameArtwork), findsOneWidget);
      expect(find.text('Waiting for you'), findsOneWidget);

      await pump(tester, hunt: mine);
      expect(find.byType(GameInviteScreen), findsOneWidget);
      expect(find.text('Invitation sent'), findsOneWidget);
    });

    testWidgets('their invitation: who started it, Join the hunt and Not now', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text(theirTitle), findsOneWidget);
      expect(theirTitle, 'Ama started a hunt');
      expect(find.text(WordHuntStrings.invitationBody(en)), findsOneWidget);
      expect(joinButton(), findsOneWidget);
      expect(
        find.widgetWithText(GameSecondaryButton, WordHuntStrings.notNow(en)),
        findsOneWidget,
      );
      expect(find.text(WordHuntStrings.cancelInvitation(en)), findsNothing);
      // Opened, it reads once and writes nothing.
      expect(gateway.calls, ['getState']);
    });

    testWidgets(
      'my invitation: waiting for them, and Cancel invitation alone',
      (tester) async {
        await pump(tester, hunt: mine);

        expect(find.text(myTitle), findsOneWidget);
        expect(myTitle, 'Waiting for Ama to join');
        expect(find.text(WordHuntStrings.sentBody(en, 'Ama')), findsOneWidget);
        expect(find.byType(GameWaitingMark), findsOneWidget);
        expect(
          find.widgetWithText(
            GameSecondaryButton,
            WordHuntStrings.cancelInvitation(en),
          ),
          findsOneWidget,
        );
        expect(joinButton(), findsNothing);
        expect(find.text(WordHuntStrings.notNow(en)), findsNothing);
        expect(gateway.calls, ['getState']);

        // The control: on theirs, Join is there.
        await repump(tester);
        expect(joinButton(), findsOneWidget);
        expect(find.text(WordHuntStrings.cancelInvitation(en)), findsNothing);
      },
    );

    testWidgets('an unknown partner is your partner in both', (tester) async {
      await pump(tester, partnerName: null);
      expect(find.text('Your partner started a hunt'), findsOneWidget);

      await repump(tester, hunt: mine, partnerName: null);
      expect(find.text('Waiting for your partner to join'), findsOneWidget);
      expect(
        find.text(
          'The invitation is in your chat. Nothing starts until your '
          'partner joins. Your clock starts only when you tap Start.',
        ),
        findsOneWidget,
      );
      // Never "Partner" on its own, never "both".
      expect(find.textContaining('Partner'), findsNothing);
      expect(find.textContaining('both'), findsNothing);
    });
  });

  group('Join the hunt', () {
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
      // The control: after a success the hunt is read again.
      expect(reads(), before + 1);
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      expect(find.text(joinFailed), findsNothing);
    });

    testWidgets('Join that worked keeps the buttons quiet until the hunt is '
        'back with data', (tester) async {
      await pump(tester);
      final reread = Completer<void>();
      gateway.holdNext('getState', reread);

      await tester.tap(joinButton());
      await tester.pump();
      await tester.pump();
      expect(gateway.count('acceptSession'), 1);
      // In, and the hunt being read again: still the invitation, quiet.
      expect(find.text(theirTitle), findsOneWidget);
      expect(join(tester).busy, isTrue);
      expect(secondary(tester, WordHuntStrings.notNow(en)).onTap, isNull);

      await tester.tap(find.text(WordHuntStrings.notNow(en)));
      await tester.pump();
      expect(gateway.count('declineSession'), 0);

      reread.complete();
      await tester.pumpAndSettle();
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      expect(gateway.count('acceptSession'), 1);
    });

    testWidgets('Join that worked, and the re-read fails: the error with Try '
        'again', (tester) async {
      await pump(tester);
      gateway.failNext('getState', Exception('offline'));

      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(find.text(wordHuntHostError), findsOneWidget);
      expect(find.text(wordHuntHostTryAgain), findsOneWidget);
      // Never the old screen with live buttons.
      expect(find.text(theirTitle), findsNothing);
      expect(joinButton(), findsNothing);

      await tester.tap(find.text(wordHuntHostTryAgain));
      await tester.pumpAndSettle();
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      expect(gateway.count('acceptSession'), 1);
    });

    testWidgets('Join that worked and the invitation is shown again: Join '
        'takes a tap again', (tester) async {
      await pump(tester);
      // The server took it, and the hunt still reads as their invitation.
      gateway.onCall = (name) {
        if (name == 'getState') gateway.hunt = theirs;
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

      // The handler twice, in one frame: only the gate refuses the second.
      final tap = join(tester).onTap!;
      tap();
      tap();
      await tester.pump();
      expect(gateway.count('acceptSession'), 1);

      accepting.complete();
      await tester.pumpAndSettle();
      expect(gateway.count('acceptSession'), 1);
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
    });

    testWidgets(
      'Join when the hunt has moved reads it again and says nothing',
      (tester) async {
        await pump(tester);
        final before = reads();
        // The partner cancelled it; no event reached this phone. The server
        // refuses the Join: SESSION_EXPIRED.
        gateway.hunt = ended;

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
      await pump(
        tester,
        also: [
          wordHuntJoinFailedProvider.overrideWith((ref, id) => id == 's1'),
        ],
      );
      expect(find.text(wordHuntHostLoading), findsOneWidget);
      opening.complete();
      // One frame at a time, up to the invitation's first.
      for (var i = 0; i < 10 && find.text(theirTitle).evaluate().isEmpty; i++) {
        await tester.pump();
      }
      expect(find.text(theirTitle), findsOneWidget);
      expect(find.text(joinFailed), findsOneWidget);
      // Cleared after that frame: the next opening does not say it.
      expect(
        wordHuntHostContainer(tester).read(wordHuntJoinFailedProvider('s1')),
        isFalse,
      );
      await tester.pumpAndSettle();
      expect(find.text(joinFailed), findsOneWidget);

      // Join tries again, and the line goes with it.
      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      expect(find.text(joinFailed), findsNothing);

      // Opened again with the flag false: not said.
      await repump(tester);
      expect(find.text(theirTitle), findsOneWidget);
      expect(find.text(joinFailed), findsNothing);
    });
  });

  // Not now (their invitation) and Cancel invitation (mine): one decline,
  // under the same rules, by name.
  for (final (label, hunt) in [
    (WordHuntStrings.notNow(en), theirs),
    (WordHuntStrings.cancelInvitation(en), mine),
  ]) {
    final title = hunt.viewerSent ? myTitle : theirTitle;
    group(label, () {
      testWidgets('$label that fails says so, stays, and works again', (
        tester,
      ) async {
        gateway.failNext('declineSession', Exception('offline'));
        await pump(tester, hunt: hunt, fromAPage: true);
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
        expect(find.text(wordHuntHostOpener), findsNothing);
        expect(reads(), before);
        expect(marks(tester), 0);
        expect(secondary(tester, label).onTap, isNotNull);

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 2);
        expect(find.text(wordHuntHostOpener), findsOneWidget);
        expect(find.byType(WordHuntInvitationScreen), findsNothing);
      });

      testWidgets('$label that worked goes back by the game\'s own route', (
        tester,
      ) async {
        await pump(tester, hunt: hunt, fromAPage: true);
        final before = reads();
        // Where the couple stands, read once and kept, as the landing page
        // under the hunt keeps it.
        final container = wordHuntHostContainer(tester);
        final standing = wordHuntStandingProvider(wordHuntMe);
        await container.read(standing.future);
        container.read(standing);
        final standingReads = gateway.count('getActiveSession');
        expect(standingReads, 1);
        final declining = Completer<void>();
        gateway.holdNext('declineSession', declining);

        await tester.tap(find.text(label));
        await tester.pump();
        // While it runs, the player opens the gear's sheet over the screen.
        await tester.tap(find.bySemanticsLabel(GameStrings.settings));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);

        declining.complete();
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 1);
        // The game's own route left, not just the sheet; nothing read again.
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.text(wordHuntHostOpener), findsOneWidget);
        expect(find.byType(GameSessionGate), findsNothing);
        expect(reads(), before);
        expect(tester.takeException(), isNull);
        // Dropped before leaving: read again, it asks the server.
        await container.read(standing.future);
        expect(gateway.count('getActiveSession'), standingReads + 1);
      });

      testWidgets('$label with nowhere to go back to reads the hunt again; '
          'that read failing is the error', (tester) async {
        await pump(tester, hunt: hunt);
        final before = reads();
        final reread = Completer<void>();
        gateway.holdNext('getState', reread);

        await tester.tap(find.text(label));
        await tester.pump();
        await tester.pump();
        expect(gateway.count('declineSession'), 1);
        expect(reads(), before + 1);
        // Being read again: still this screen, every button quiet, the
        // quieter button's ring above them.
        expect(find.text(title), findsOneWidget);
        expect(secondary(tester, label).onTap, isNull);
        if (!hunt.viewerSent) expect(join(tester).onTap, isNull);
        expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);
        await tester.tap(find.text(label));
        await tester.pump();
        expect(gateway.count('declineSession'), 1);

        reread.complete();
        await tester.pumpAndSettle();
        expect(find.text(endedStep), findsOneWidget);

        // That read failing: the error with Try again, never the screen.
        await repump(tester, hunt: hunt);
        gateway.failNext('getState', Exception('offline'));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text(wordHuntHostError), findsOneWidget);
        expect(find.text(title), findsNothing);
        expect(find.text(label), findsNothing);
        await tester.tap(find.text(wordHuntHostTryAgain));
        await tester.pumpAndSettle();
        expect(find.text(endedStep), findsOneWidget);
      });

      testWidgets('$label that worked with nowhere to go back to, read again '
          'and still the invitation: it takes a tap again', (tester) async {
        await pump(tester, hunt: hunt);
        // The server took it, and the hunt still reads as it was.
        gateway.onCall = (name) {
          if (name == 'getState') gateway.hunt = hunt;
        };

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 1);
        expect(find.text(title), findsOneWidget);
        expect(find.bySemanticsLabel(GameStrings.working), findsNothing);
        expect(secondary(tester, label).onTap, isNotNull);

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 2);
      });

      testWidgets('two taps on $label decline once and pop once', (
        tester,
      ) async {
        await pump(tester, hunt: hunt, fromAPage: true);
        final declining = Completer<void>();
        gateway.holdNext('declineSession', declining);

        final tap = secondary(tester, label).onTap!;
        tap();
        tap();
        await tester.pump();
        expect(gateway.count('declineSession'), 1);

        declining.complete();
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 1);
        // Back on the page it came from, and that page is still there.
        expect(find.text(wordHuntHostOpener), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }

  group('a refusal that is news', () {
    testWidgets('Cancel invitation after the partner joined shows what is '
        'true, with no failure', (tester) async {
      await pump(tester, hunt: mine, fromAPage: true);
      final before = reads();
      // The partner joined; no event reached this phone.
      gateway.hunt = mine.copyWith(status: 'active');

      await tester.tap(find.text(WordHuntStrings.cancelInvitation(en)));
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 1);
      // GAME_IN_PROGRESS: read again, and Start is what is true.
      expect(reads(), before + 1);
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      expect(find.text(startTitle), findsOneWidget);
      expect(find.text(notThrough), findsNothing);
      // It did not leave.
      expect(find.text(wordHuntHostOpener), findsNothing);
    });
  });

  group('one write at a time', () {
    testWidgets('while one write runs the other button takes no tap', (
      tester,
    ) async {
      await pump(tester);
      final accepting = Completer<void>();
      gateway.holdNext('acceptSession', accepting);
      await tester.tap(joinButton());
      await tester.pump();
      expect(secondary(tester, WordHuntStrings.notNow(en)).onTap, isNull);
      await tester.tap(find.text(WordHuntStrings.notNow(en)));
      await tester.pump();
      expect(gateway.count('declineSession'), 0);
      accepting.complete();
      await tester.pumpAndSettle();
      expect(find.byType(WordHuntStartScreen), findsOneWidget);

      // And the other way round.
      await repump(tester);
      final accepted = gateway.count('acceptSession');
      final declining = Completer<void>();
      gateway.holdNext('declineSession', declining);
      await tester.tap(find.text(WordHuntStrings.notNow(en)));
      await tester.pump();
      expect(join(tester).onTap, isNull);
      await tester.tap(joinButton());
      await tester.pump();
      expect(gateway.count('acceptSession'), accepted);
      declining.complete();
      await tester.pumpAndSettle();
      expect(find.text(endedStep), findsOneWidget);
    });

    for (final joinFirst in [true, false]) {
      final order = joinFirst ? 'Join, then Not now' : 'Not now, then Join';
      testWidgets('$order in one frame: one write', (tester) async {
        await pump(tester, fromAPage: true);
        final accepting = Completer<void>();
        final declining = Completer<void>();
        // Both held, so whichever is called is seen before it answers.
        gateway.holdNext(
          joinFirst ? 'acceptSession' : 'declineSession',
          joinFirst ? accepting : declining,
        );
        final joinTap = join(tester).onTap!;
        final notNowTap = secondary(tester, WordHuntStrings.notNow(en)).onTap!;
        if (joinFirst) {
          joinTap();
          notNowTap();
        } else {
          notNowTap();
          joinTap();
        }
        await tester.pump();
        expect(gateway.count('acceptSession'), joinFirst ? 1 : 0);
        expect(gateway.count('declineSession'), joinFirst ? 0 : 1);

        accepting.complete();
        declining.complete();
        await tester.pumpAndSettle();
        expect(
          gateway.count('acceptSession') + gateway.count('declineSession'),
          1,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a Join tried again clears the landing page\'s failure line '
        'while it runs', (tester) async {
      await pump(
        tester,
        also: [
          wordHuntJoinFailedProvider.overrideWith((ref, id) => id == 's1'),
        ],
      );
      // The control: the line is there.
      expect(find.text(joinFailed), findsOneWidget);
      final accepting = Completer<void>();
      gateway.holdNext('acceptSession', accepting);

      await tester.tap(joinButton());
      await tester.pump();
      // Still the invitation, Join in flight: the old line is gone.
      expect(find.text(theirTitle), findsOneWidget);
      expect(join(tester).busy, isTrue);
      expect(find.text(joinFailed), findsNothing);

      accepting.complete();
      await tester.pumpAndSettle();
    });
  });

  group('a settings sheet that outlived its screen', () {
    testWidgets('the gear open on my invitation, the partner joins, How to '
        'play: the rules open, nothing throws', (tester) async {
      await pump(tester, hunt: mine);
      await tester.tap(find.bySemanticsLabel(GameStrings.settings));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(GameStrings.support));
      await tester.pumpAndSettle();
      final before = reads();
      // The partner joins under the open sheet: Start replaces the invitation.
      gateway.hunt = mine.copyWith(status: 'active');
      live.fire();
      await tester.pumpAndSettle();
      expect(reads(), before + 1);
      expect(find.byType(WordHuntInvitationScreen), findsNothing);
      expect(find.byType(WordHuntStartScreen), findsOneWidget);

      await tester.tap(find.text(GameStrings.howToPlay));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The rules sheet, over the settings sheet.
      expect(
        find.text('1. ${WordHuntStrings.howToPlay(en).first}'),
        findsOneWidget,
      );
    });
  });

  group('the partner acting while it is open', () {
    testWidgets('the partner joining my invitation while I look on shows '
        'Start', (tester) async {
      await pump(tester, hunt: mine);
      final before = reads();
      gateway.hunt = mine.copyWith(status: 'active');

      live.fire();
      await tester.pumpAndSettle();
      // The event landed: the hunt was read again.
      expect(reads(), before + 1);
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      expect(find.text(myTitle), findsNothing);
    });

    testWidgets('the partner cancelling their invitation while I look on '
        'shows it ended', (tester) async {
      await pump(tester);
      final before = reads();
      gateway.hunt = ended;

      live.fire();
      await tester.pumpAndSettle();
      expect(reads(), before + 1);
      expect(find.text(endedStep), findsOneWidget);
      expect(joinButton(), findsNothing);
    });
  });

  group('how it reads and fits', () {
    final faces = {'invitation': theirs, 'invitation_sent': mine};
    final lightApps = <String, ThemeData>{
      'ThemeData.light()': ThemeData.light(),
      'app light theme': AppTheme.lightTheme,
    };
    for (final themed in lightApps.entries) {
      for (final face in faces.entries) {
        testWidgets('${face.key} is readable in a light app (under '
            '${themed.key})', (tester) async {
          await pump(tester, hunt: face.value, theme: themed.value);
          expect(find.byType(GameInviteScreen), findsOneWidget);
          final ink = inkWhereItSits(tester, theme: wordHuntTheme);
          expect(ink, isNotEmpty);
          expect(inkBelowItsBar(ink), isEmpty);
          expect(tester.takeException(), isNull);
        });
      }
    }

    const long = 'Bartholomew-James';
    final pinned = <String, List<Finder> Function()>{
      'invitation':
          () => [
            joinButton(),
            find.widgetWithText(GameSecondaryButton, WordHuntStrings.notNow(en)),
          ],
      'invitation_sent':
          () => [
            find.widgetWithText(
              GameSecondaryButton,
              WordHuntStrings.cancelInvitation(en),
            ),
          ],
    };
    test('there is something to fit', () {
      expect(fitThemes, isNotEmpty);
      expect(pinned.keys.toSet(), faces.keys.toSet());
    });
    for (final themed in fitThemes.entries) {
      for (final size in const [Size(320, 568), Size(360, 640)]) {
        for (final scale in const [1.0, 1.3]) {
          for (final face in faces.entries) {
            testWidgets('${face.key} fits ${size.width.toInt()} by '
                '${size.height.toInt()} at text $scale with a long name'
                '${fitThemeSuffix(themed.key, themed.value)}', (tester) async {
              await pump(
                tester,
                hunt: face.value,
                partnerName: long,
                size: size,
                textScale: scale,
                theme: themed.value,
              );
              expect(find.textContaining(long), findsWidgets);
              expectFits(
                tester,
                surface: size,
                pinned: pinned[face.key]!(),
                lead: find.byKey(const ValueKey('game-invite-status')),
              );
            });
          }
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
        pumpWordHuntStep(
          tester,
          overrides: wordHuntOverrides(gateway: gateway, live: other),
          live: live,
          step: wordHuntStepsSoFar,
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

  group('pictures', () {
    for (final face
        in {'invitation': theirs, 'invitation_sent': mine}.entries) {
      testWidgets('${face.key} on a phone', (tester) async {
        await pump(tester, hunt: face.value);
        await expectLater(
          find.byType(WordHuntInvitationScreen),
          matchesGoldenFile('goldens/${face.key}.phone.png'),
        );
      }, skip: !Platform.isMacOS);
    }
  });

  group('ended only while it is an invitation', () {
    for (final (label, hunt) in [
      (WordHuntStrings.notNow(en), theirs),
      (WordHuntStrings.cancelInvitation(en), mine),
    ]) {
      testWidgets('$label is sent for an invitation', (tester) async {
        await pump(tester, hunt: hunt, fromAPage: true);
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 1);
        expect(gateway.sentWhile, ['invited']);
        expect(gateway.ends, [(sessionId: 's1', existing: false)]);
        expect(gateway.hunt!.status, 'abandoned');
        expect(find.text(wordHuntHostOpener), findsOneWidget);
      });
    }

    testWidgets('Cancel invitation crossing the partner\'s Join ends nothing: '
        'the hunt they joined is drawn, with nothing said', (tester) async {
      await pump(tester, hunt: mine, fromAPage: true);
      final before = reads();
      // The partner's Join lands as the Cancel is made: the server has the
      // hunt joined when the end arrives.
      var joined = 0;
      gateway.onCall = (name) {
        if (name == 'declineSession') {
          joined++;
          gateway.hunt = gateway.hunt!.copyWith(status: 'active');
        }
      };

      await tester.tap(find.text(WordHuntStrings.cancelInvitation(en)));
      await tester.pumpAndSettle();
      // The move landed inside the call.
      expect(joined, 1);
      expect(gateway.count('declineSession'), 1);
      expect(gateway.sentWhile, ['invited']);
      // Refused STATE_CHANGED: nothing was ended.
      expect(gateway.ends, isEmpty);
      expect(gateway.hunt!.status, 'active');
      // Read again, and Start is what is true; no failure line, still here.
      expect(reads(), before + 1);
      expect(marks(tester), 1);
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      expect(find.text(startTitle), findsOneWidget);
      expect(find.text(notThrough), findsNothing);
      expect(find.text(wordHuntHostOpener), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('...the control: a Cancel that fails says so', (tester) async {
      await pump(tester, hunt: mine, fromAPage: true);
      gateway.failNext('declineSession', Exception('offline'));
      await tester.tap(find.text(WordHuntStrings.cancelInvitation(en)));
      await tester.pumpAndSettle();
      expect(find.text(notThrough), findsOneWidget);
      expect(find.text(myTitle), findsOneWidget);
    });
  });
}
