import 'dart:async';

import 'package:attune/app/routing/app_router.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_introduction_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_invitation_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import 'support/shell_screens.dart';
import 'support/thirty_six_fakes.dart';

/// 36 Questions' invitation, both faces, and the chapter's introduction:
/// what they say, Join and Cancel invitation through the write gate, the
/// partner moving while they are open, and the older routes that open
/// them.
void main() {
  setUpAll(loadGameTestFonts);

  const failed = GameStrings.notThrough;
  const chapterEnded = 'This chapter has ended';
  const invitationEnded = 'This invitation has ended';
  const invitedTitle = 'Ama invited you to Chapter 2: Deeper';
  const sentTitle = 'Invitation sent to Ama';
  const sentLine =
      'Chapter 2: Deeper. This invitation expires in 48 hours. You can '
      'start answering now.';
  const description = 'You have warmed up together. Chapter 2 goes deeper.';
  const length = '12 questions · about 20 minutes';

  late MockThirtySixQuestionRepository repository;
  late FakeThirtySixSessionCalls calls;
  late ControlledLive live;
  late int acceptCalls;
  late int cancelCalls;
  late bool cancelWrote;

  setUp(() {
    repository = MockThirtySixQuestionRepository();
    calls = FakeThirtySixSessionCalls();
    live = ControlledLive();
    acceptCalls = 0;
    cancelCalls = 0;
    cancelWrote = true;
  });
  tearDown(() => live.close());

  final ended = thirtySixSnapshot(
    chapter: 2,
    status: 'abandoned',
    abandonReason: 'user_initiated',
  );

  List<Override> overrides({String? partnerName = 'Ama'}) => [
    ...thirtySixOverrides(
      repository: repository,
      calls: calls,
      partnerName: partnerName,
    ),
    live.override,
  ];

  Future<Widget> host(
    Widget child, {
    String? partnerName = 'Ama',
    FakeSoundService? sound,
    Map<String, Object> stored = const {},
  }) => thirtySixHost(
    child,
    stored: stored,
    sound: sound,
    overrides: overrides(partnerName: partnerName),
  );

  /// The router alone, settled: nowhere to go back to.
  Future<void> pumpRouter(
    WidgetTester tester, {
    String? partnerName = 'Ama',
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(thirtySixRouter(), partnerName: partnerName),
    );
    // The gate asks for its read after its first frame.
    await tester.pump();
    // As on a phone: the live channel speaks just after the opening read.
    live.fire();
    await tester.pumpAndSettle();
  }

  /// The router pushed over a page, so there is somewhere to go back to.
  Future<void> pumpOpener(WidgetTester tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(await host(thirtySixOpener()));
    await tester.pumpAndSettle();
  }

  /// One screen alone, settled.
  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    String? partnerName = 'Ama',
    FakeSoundService? sound,
    Map<String, Object> stored = const {},
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(
        screen,
        partnerName: partnerName,
        sound: sound,
        stored: stored,
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Join: counted, then [answer] (which may throw), then the server's
  /// chapter.
  void acceptAnswers([FutureOr<void> Function()? answer]) {
    when(
      () => repository.acceptChapterInvitation(
        sessionId: any(named: 'sessionId'),
      ),
    ).thenAnswer((_) async {
      acceptCalls++;
      await answer?.call();
      return thirtySixChapter(chapterNumber: 2, status: 'active');
    });
  }

  /// Cancel invitation: counted, then [answer] (which may throw). Answers
  /// [cancelWrote]: what the server's filter found, false when the chapter
  /// had already moved on (the update of nothing).
  void cancelAnswers([FutureOr<void> Function()? answer]) {
    when(
      () => repository.updateChapterStatus(
        sessionId: any(named: 'sessionId'),
        status: any(named: 'status'),
        abandonReason: any(named: 'abandonReason'),
        whileStatus: any(named: 'whileStatus'),
      ),
    ).thenAnswer((_) async {
      cancelCalls++;
      await answer?.call();
      return cancelWrote;
    });
  }

  void verifyNoWrite() {
    verifyNever(
      () => repository.acceptChapterInvitation(
        sessionId: any(named: 'sessionId'),
      ),
    );
    verifyNever(
      () => repository.updateChapterStatus(
        sessionId: any(named: 'sessionId'),
        status: any(named: 'status'),
        abandonReason: any(named: 'abandonReason'),
        whileStatus: any(named: 'whileStatus'),
      ),
    );
  }

  GamePrimaryButton primary(WidgetTester tester, String label) => tester
      .widget<GamePrimaryButton>(find.widgetWithText(GamePrimaryButton, label));

  ProviderContainer routerContainer(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      );

  group('what they say', () {
    testWidgets('the chapter is named, not the widget', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      await pumpRouter(tester);

      // On the shared invite screen, with the game's art (owner
      // 2026-12-12): who is waiting, and the chapter's length as chips.
      expect(find.byType(GameInviteScreen), findsOneWidget);
      expect(find.byType(GameArtwork), findsOneWidget);
      expect(find.text('Waiting for you'), findsOneWidget);
      expect(find.text(invitedTitle), findsOneWidget);
      expect(find.text(description), findsOneWidget);
      expect(find.text('12 questions'), findsOneWidget);
      expect(find.text('About 20 minutes'), findsOneWidget);
      expect(
        find.textContaining('ThirtySixChapterInvitationScreen'),
        findsNothing,
      );

      // The sender's face.
      await tester.pumpWidget(const SizedBox());
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      await pumpRouter(tester);
      expect(find.byType(GameInviteScreen), findsOneWidget);
      expect(find.text('Invitation sent'), findsOneWidget);
      expect(find.text(sentTitle), findsOneWidget);
      expect(find.text(sentLine), findsOneWidget);
      expect(
        find.textContaining('ThirtySixChapterInvitationScreen'),
        findsNothing,
      );

      // The introduction: the chapter in the header and in the message.
      await tester.pumpWidget(const SizedBox());
      calls.snapshots['s1'] = thirtySixJoinedSnapshot();
      await pumpRouter(tester);
      expect(find.text('36 Questions'), findsOneWidget);
      expect(find.text('Chapter 2: Deeper'), findsNWidgets(2));
      expect(find.text(description), findsOneWidget);
      expect(find.text(length), findsOneWidget);
      expect(find.text('Begin'), findsOneWidget);
    });

    testWidgets('which face it shows comes from the chapter, not from '
        'isInitiator', (tester) async {
      // The older callers pass true whatever the chapter says.
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      await pumpScreen(
        tester,
        const ThirtySixChapterInvitationScreen(
          sessionId: 's1',
          chapter: 2,
          isInitiator: true,
        ),
      );
      expect(find.text(invitedTitle), findsOneWidget);
      expect(find.text('Join'), findsOneWidget);
      expect(find.text('Cancel invitation'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      await pumpScreen(
        tester,
        const ThirtySixChapterInvitationScreen(
          sessionId: 's1',
          chapter: 2,
          isInitiator: false,
        ),
      );
      expect(find.text(sentTitle), findsOneWidget);
      expect(find.text('Cancel invitation'), findsOneWidget);
      expect(find.text('Join'), findsNothing);
    });

    testWidgets('an unknown partner is "Your partner invited you"', (
      tester,
    ) async {
      for (final name in <String?>[null, '', 'Partner']) {
        await tester.pumpWidget(const SizedBox());
        calls.snapshots['s1'] = thirtySixInvitedSnapshot();
        await pumpRouter(tester, partnerName: name);
        expect(
          find.text('Your partner invited you to Chapter 2: Deeper'),
          findsOneWidget,
          reason: '$name',
        );
        expect(find.textContaining('Partner'), findsNothing, reason: '$name');

        await tester.pumpWidget(const SizedBox());
        calls.snapshots['s1'] = thirtySixSentSnapshot();
        await pumpRouter(tester, partnerName: name);
        expect(
          find.text('Invitation sent to your partner'),
          findsOneWidget,
          reason: '$name',
        );
        expect(find.textContaining('Partner'), findsNothing, reason: '$name');
      }
    });
  });

  group('Join', () {
    testWidgets('Join accepts, and through the router the introduction '
        'follows', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      acceptAnswers(() => calls.snapshots['s1'] = thirtySixJoinedSnapshot());
      await pumpRouter(tester);
      final before = calls.reads.length;

      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();

      verify(
        () => repository.acceptChapterInvitation(sessionId: 's1'),
      ).called(1);
      expect(calls.reads, hasLength(before + 1));
      expect(find.byType(ThirtySixChapterIntroductionScreen), findsOneWidget);
      expect(find.text('Begin'), findsOneWidget);
      expect(find.text(invitedTitle), findsNothing);
    });

    testWidgets('two taps on Join accept once', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      final accepting = Completer<void>();
      acceptAnswers(() => accepting.future);
      await pumpRouter(tester);

      // In the same frame: only the gate refuses the second.
      await tester.tap(find.text('Join'));
      await tester.tap(find.text('Join'));
      await tester.pump();
      expect(acceptCalls, 1);
      expect(primary(tester, 'Join').busy, isTrue);

      accepting.complete();
      await tester.pumpAndSettle();
      expect(acceptCalls, 1);
    });

    testWidgets('a Join that fails says so, re-reads nothing, and can be '
        'tried again', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      var fail = true;
      acceptAnswers(() {
        if (fail) throw Exception('offline');
        calls.snapshots['s1'] = thirtySixJoinedSnapshot();
      });
      await pumpRouter(tester);
      // The control: nothing has failed yet.
      expect(find.text(failed), findsNothing);
      final before = calls.reads.length;

      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(acceptCalls, 1);
      expect(find.text(failed), findsOneWidget);
      expect(find.text(invitedTitle), findsOneWidget);
      expect(find.text('Something went wrong.'), findsNothing);
      expect(find.textContaining('offline'), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
      // Nothing the router stands on was read again.
      expect(calls.reads, hasLength(before));
      expect(primary(tester, 'Join').busy, isFalse);

      // Asked again, not the cached failure replayed.
      fail = false;
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(acceptCalls, 2);
      // The control: after a success the chapter is read again.
      expect(calls.reads, hasLength(before + 1));
      expect(find.text('Begin'), findsOneWidget);
    });

    testWidgets('a Join that worked keeps both buttons quiet while the '
        'chapter is read again', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      final reread = Completer<void>();
      acceptAnswers(() {
        calls.snapshots['s1'] = thirtySixJoinedSnapshot();
        calls.hold = reread;
      });
      await pumpOpener(tester);
      await openThirtySixChapter(tester, live: live);

      await tester.tap(find.text('Join'));
      await tester.pump();
      await tester.pump();
      expect(acceptCalls, 1);
      // In, and the chapter is being read again: still the invitation.
      expect(find.text(invitedTitle), findsOneWidget);
      expect(primary(tester, 'Join').busy, isTrue);

      await tester.tap(find.text('Not now'));
      await tester.tap(find.text('Join'));
      await tester.pump();
      await tester.pump();
      expect(acceptCalls, 1);
      // Not now took no tap: still here.
      expect(find.text('open the chapter'), findsNothing);
      expect(find.text(invitedTitle), findsOneWidget);

      calls.hold = null;
      reread.complete();
      await tester.pumpAndSettle();
      expect(find.text('Begin'), findsOneWidget);
      expect(acceptCalls, 1);
    });

    testWidgets('a Join that worked, read again and still the invitation: '
        'Join takes a tap again', (tester) async {
      // The server took it and the chapter still reads invited (another
      // phone's cancel and invite, say): the screen is the player's again.
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      acceptAnswers();
      await pumpRouter(tester);

      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(acceptCalls, 1);
      expect(find.text(invitedTitle), findsOneWidget);
      expect(primary(tester, 'Join').busy, isFalse);

      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(acceptCalls, 2);
    });

    testWidgets('a Join that worked, read again and failing: the error, not '
        'the invitation', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      acceptAnswers(() {
        calls.snapshots['s1'] = thirtySixJoinedSnapshot();
        calls.failReads = 1;
      });
      await pumpRouter(tester);

      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text(invitedTitle), findsNothing);
      expect(find.text('Join'), findsNothing);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Begin'), findsOneWidget);
      expect(acceptCalls, 1);
    });

    testWidgets('accepted a second time in the same app run, it asks the '
        'server again', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      acceptAnswers(() => calls.snapshots['s1'] = thirtySixJoinedSnapshot());
      await pumpOpener(tester);
      await openThirtySixChapter(tester, live: live);
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(find.text('Begin'), findsOneWidget);
      expect(acceptCalls, 1);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.text('open the chapter'), findsOneWidget);

      // Invited again, in the same app run: the answer kept from the first
      // Join is not the server's answer to this one.
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      await openThirtySixChapter(tester, live: live);
      expect(find.text(invitedTitle), findsOneWidget);
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(acceptCalls, 2);
      expect(find.text('Begin'), findsOneWidget);
    });

    testWidgets('a Join that comes back after the player has gone throws '
        'nothing', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      final accepting = Completer<void>();
      acceptAnswers(() => accepting.future);
      await pumpOpener(tester);
      await openThirtySixChapter(tester, live: live);
      final container = routerContainer(tester);

      await tester.tap(find.text('Join'));
      await tester.pump();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.text('open the chapter'), findsOneWidget);

      accepting.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(acceptCalls, 1);
      // The re-read is still asked for: the write is marked.
      expect(container.read(gameWriteLandedProvider('s1')), 1);
    });

    testWidgets('Not now goes back and writes nothing', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      await pumpOpener(tester);
      await openThirtySixChapter(tester, live: live);
      expect(find.text(invitedTitle), findsOneWidget);

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text('open the chapter'), findsOneWidget);
      expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);
      verifyNoWrite();
    });

    testWidgets('opened after the landing page\'s Join failed, it shows the '
        'failure line, once, and Join tries again', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      acceptAnswers(() => calls.snapshots['s1'] = thirtySixJoinedSnapshot());
      await pumpOpener(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.text('open the chapter')),
      );
      container.read(thirtySixJoinFailedProvider('s1').notifier).state = true;

      await tester.tap(find.text('open the chapter'));
      await tester.pump();
      // The gate asks for its read after its first frame.
      await tester.pump();
      live.fire();
      // From the first frame the invitation is drawn in.
      for (
        var i = 0;
        i < 40 && find.text(invitedTitle).evaluate().isEmpty;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text(invitedTitle), findsOneWidget);
      expect(find.text(failed), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text(failed), findsOneWidget);
      expect(container.read(thirtySixJoinFailedProvider('s1')), isFalse);

      // Join tries again, and the line goes with it.
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(acceptCalls, 1);
      expect(find.text('Begin'), findsOneWidget);
      expect(find.text(failed), findsNothing);

      // Once: opened again with the flag false, it is not said.
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      await openThirtySixChapter(tester, live: live);
      expect(find.text(invitedTitle), findsOneWidget);
      expect(find.text(failed), findsNothing);
    });
  });

  group('Cancel invitation', () {
    testWidgets('Cancel invitation ends it with a reason the database takes', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      cancelAnswers();
      await pumpOpener(tester);
      await openThirtySixChapter(tester, live: live);
      expect(find.text(sentTitle), findsOneWidget);
      final before = calls.reads.length;

      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();

      // 'abandoned', for one of the reasons the CHECK allows.
      verify(
        () => repository.updateChapterStatus(
          sessionId: 's1',
          status: 'abandoned',
          abandonReason: 'user_initiated',
          whileStatus: any(named: 'whileStatus'),
        ),
      ).called(1);
      verifyNever(
        () => repository.updateChapterStatus(
          sessionId: any(named: 'sessionId'),
          status: any(named: 'status'),
          abandonReason: 'cancelled_by_initiator',
          whileStatus: any(named: 'whileStatus'),
        ),
      );
      // Back where the player came from; nothing read again here.
      expect(find.text('open the chapter'), findsOneWidget);
      expect(calls.reads, hasLength(before));
    });

    testWidgets('a cancel with nowhere to go back to shows the chapter has '
        'ended', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      cancelAnswers(() => calls.snapshots['s1'] = ended);
      await pumpRouter(tester);
      final before = calls.reads.length;

      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      expect(cancelCalls, 1);
      expect(calls.reads, hasLength(before + 1));
      expect(find.text(chapterEnded), findsOneWidget);
      expect(find.text(sentTitle), findsNothing);
    });

    testWidgets('two taps on Cancel invitation cancel once', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      final cancelling = Completer<void>();
      cancelAnswers(() => cancelling.future);
      await pumpRouter(tester);

      await tester.tap(find.text('Cancel invitation'));
      await tester.tap(find.text('Cancel invitation'));
      await tester.pump();
      expect(cancelCalls, 1);

      calls.snapshots['s1'] = ended;
      cancelling.complete();
      await tester.pumpAndSettle();
      expect(cancelCalls, 1);
      expect(find.text(chapterEnded), findsOneWidget);
    });

    testWidgets('a cancel that fails says so, re-reads nothing, and can be '
        'tried again', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      var fail = true;
      cancelAnswers(() {
        if (fail) throw Exception('offline');
        calls.snapshots['s1'] = ended;
      });
      await pumpRouter(tester);
      // The control: nothing has failed yet.
      expect(find.text(failed), findsNothing);
      final before = calls.reads.length;

      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      expect(cancelCalls, 1);
      expect(find.text(failed), findsOneWidget);
      expect(find.text(sentTitle), findsOneWidget);
      expect(find.text('Something went wrong.'), findsNothing);
      expect(find.textContaining('offline'), findsNothing);
      expect(calls.reads, hasLength(before));

      fail = false;
      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      expect(cancelCalls, 2);
      // The control: after a success the chapter is read again.
      expect(calls.reads, hasLength(before + 1));
      expect(find.text(chapterEnded), findsOneWidget);
    });

    testWidgets('a cancel that worked, with nowhere to go back to, keeps both '
        'buttons quiet until the chapter is back', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      final reread = Completer<void>();
      cancelAnswers(() {
        calls.snapshots['s1'] = ended;
        calls.hold = reread;
      });
      await pumpRouter(tester);

      await tester.tap(find.text('Cancel invitation'));
      await tester.pump();
      await tester.pump();
      expect(cancelCalls, 1);
      expect(find.text(sentTitle), findsOneWidget);
      // The quieter button's write shows its ring above the buttons.
      expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);

      await tester.tap(find.text('Start answering'));
      await tester.tap(find.text('Cancel invitation'));
      await tester.pump();
      await tester.pump();
      expect(cancelCalls, 1);
      expect(
        routerContainer(tester).read(thirtySixVisitProvider('s1')).begun,
        isFalse,
      );

      calls.hold = null;
      reread.complete();
      await tester.pumpAndSettle();
      expect(find.text(chapterEnded), findsOneWidget);
    });

    testWidgets('a cancel that worked, read again and still the invitation: '
        'its buttons take a tap again', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      cancelAnswers();
      await pumpRouter(tester);

      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      expect(cancelCalls, 1);
      expect(find.text(sentTitle), findsOneWidget);
      expect(find.bySemanticsLabel(GameStrings.working), findsNothing);

      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      expect(cancelCalls, 2);
      // Start answering is live again too (tapped, the router would draw
      // the question, which is not on the shell yet).
      expect(primary(tester, 'Start answering').onTap, isNotNull);
    });

    testWidgets('a cancel that worked, read again and failing: the error, '
        'not the invitation', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      cancelAnswers(() {
        calls.snapshots['s1'] = ended;
        calls.failReads = 1;
      });
      await pumpRouter(tester);

      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Cancel invitation'), findsNothing);
      expect(find.text('Start answering'), findsNothing);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text(chapterEnded), findsOneWidget);
    });

    testWidgets('a cancel that works while the settings sheet is open still '
        'leaves the game, with somewhere to go back to', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      final cancelling = Completer<void>();
      cancelAnswers(() => cancelling.future);
      await pumpOpener(tester);
      await openThirtySixChapter(tester, live: live);
      final before = calls.reads.length;

      await tester.tap(find.text('Cancel invitation'));
      await tester.pump();
      // While it runs, the player opens the gear's sheet over the screen.
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);

      cancelling.complete();
      await tester.pumpAndSettle();
      expect(cancelCalls, 1);
      // The game's own route left, not just the sheet: back where the
      // player came from, and nothing read again.
      expect(find.text('open the chapter'), findsOneWidget);
      expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
      expect(calls.reads, hasLength(before));
    });

    testWidgets('a cancel that works while the settings sheet is open, with '
        'nowhere to go back to, shows the chapter has ended', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      final cancelling = Completer<void>();
      cancelAnswers(() async {
        await cancelling.future;
        calls.snapshots['s1'] = ended;
      });
      await pumpRouter(tester);
      final before = calls.reads.length;

      await tester.tap(find.text('Cancel invitation'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);

      cancelling.complete();
      await tester.pumpAndSettle();
      expect(cancelCalls, 1);
      // Read again, never "sheet closed, nothing read, buttons quiet".
      expect(calls.reads, hasLength(before + 1));
      expect(find.text(chapterEnded), findsOneWidget);
      expect(find.text('Cancel invitation'), findsNothing);
    });

    testWidgets('a cancel that comes back after the player has gone throws '
        'nothing', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      final cancelling = Completer<void>();
      cancelAnswers(() => cancelling.future);
      await pumpOpener(tester);
      await openThirtySixChapter(tester, live: live);
      final container = routerContainer(tester);

      await tester.tap(find.text('Cancel invitation'));
      await tester.pump();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.text('open the chapter'), findsOneWidget);

      cancelling.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(cancelCalls, 1);
      // Nothing more was popped: the opener is still there.
      expect(find.text('open the chapter'), findsOneWidget);
      // The re-read is still asked for: the write is marked.
      expect(container.read(gameWriteLandedProvider('s1')), 1);
    });
  });

  group('Start answering and Begin', () {
    testWidgets('Start answering and Begin write nothing, and the step '
        'becomes the question', (tester) async {
      for (final (snapshot, screen, label, before) in [
        (
          thirtySixJoinedSnapshot(),
          ThirtySixChapterIntroductionScreen(sessionId: 's1', chapter: 2),
          'Begin',
          ThirtySixStepKind.introduction,
        ),
        (
          thirtySixSentSnapshot(),
          const ThirtySixChapterInvitationScreen(
            sessionId: 's1',
            chapter: 2,
            isInitiator: true,
          ),
          'Start answering',
          ThirtySixStepKind.invitationSent,
        ),
      ]) {
        await tester.pumpWidget(const SizedBox());
        calls.snapshots['s1'] = snapshot;
        await pumpScreen(tester, screen);
        final container = ProviderScope.containerOf(
          tester.element(find.byWidget(screen)),
        );
        // Held, as the router holds it.
        final visit = container.listen(
          thirtySixVisitProvider('s1'),
          (_, __) {},
        );
        // The control: before the tap, this step.
        expect(thirtySixStepFor(snapshot, visit.read()).kind, before);

        await tester.tap(find.text(label));
        await tester.pump();
        expect(visit.read().begun, isTrue, reason: label);
        expect(
          thirtySixStepFor(snapshot, visit.read()),
          ThirtySixStep(ThirtySixStepKind.question, snapshot.rounds.first),
          reason: label,
        );
        visit.close();
      }
      verifyZeroInteractions(repository);
    });

    testWidgets('Begin answers with the tap sound, and respects the switch', (
      tester,
    ) async {
      final sound = FakeSoundService();
      await pumpScreen(
        tester,
        ThirtySixChapterIntroductionScreen(sessionId: 's1', chapter: 2),
        sound: sound,
      );
      await tester.tap(find.text('Begin'));
      await tester.pump();
      expect(sound.played, [AppSound.gameTap]);

      await tester.pumpWidget(const SizedBox());
      final silent = FakeSoundService();
      await pumpScreen(
        tester,
        ThirtySixChapterIntroductionScreen(sessionId: 's1', chapter: 2),
        sound: silent,
        stored: {GamePrefsNotifier.soundKey: false},
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ThirtySixChapterIntroductionScreen)),
      );
      final visit = container.listen(thirtySixVisitProvider('s1'), (_, __) {});
      addTearDown(visit.close);
      await tester.tap(find.text('Begin'));
      await tester.pump();
      // The tap ran, and was silent.
      expect(visit.read().begun, isTrue);
      expect(silent.played, isEmpty);
    });

    testWidgets('Start answering answers with the tap sound, and respects the '
        'switch', (tester) async {
      const screen = ThirtySixChapterInvitationScreen(
        sessionId: 's1',
        chapter: 2,
        isInitiator: true,
      );
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      final sound = FakeSoundService();
      await pumpScreen(tester, screen, sound: sound);
      await tester.tap(find.text('Start answering'));
      await tester.pump();
      expect(sound.played, [AppSound.gameTap]);

      // The control: with sound switched off, the same tap is silent.
      await tester.pumpWidget(const SizedBox());
      final silent = FakeSoundService();
      await pumpScreen(
        tester,
        screen,
        sound: silent,
        stored: {GamePrefsNotifier.soundKey: false},
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ThirtySixChapterInvitationScreen)),
      );
      final visit = container.listen(thirtySixVisitProvider('s1'), (_, __) {});
      addTearDown(visit.close);
      await tester.tap(find.text('Start answering'));
      await tester.pump();
      // The tap ran, and was silent.
      expect(visit.read().begun, isTrue);
      expect(silent.played, isEmpty);
    });
  });

  group('the partner moving while it is open', () {
    testWidgets('the partner joining while the sender looks on moves the '
        'sender to the introduction', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      await pumpRouter(tester);
      expect(find.text(sentTitle), findsOneWidget);

      calls.snapshots['s1'] = thirtySixJoinedSnapshot(viewerStarted: true);
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text('Begin'), findsOneWidget);
      expect(find.text(sentTitle), findsNothing);
      verifyNoWrite();
    });

    testWidgets('an invitation that runs out while its sender looks on says '
        'so', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      await pumpRouter(tester);
      expect(find.text(sentTitle), findsOneWidget);

      calls.snapshots['s1'] = thirtySixSnapshot(
        chapter: 2,
        status: 'abandoned',
        abandonReason: 'invite_expired',
      );
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text(invitationEnded), findsOneWidget);
      expect(find.text('Cancel invitation'), findsNothing);
    });

    testWidgets('the partner cancelling while the invitation is open shows it '
        'has ended', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      await pumpRouter(tester);
      expect(find.text(invitedTitle), findsOneWidget);

      calls.snapshots['s1'] = thirtySixSnapshot(
        chapter: 2,
        status: 'abandoned',
        abandonReason: 'user_initiated',
        viewerStarted: false,
      );
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text(chapterEnded), findsOneWidget);
      expect(find.text('Join'), findsNothing);
      verifyNoWrite();
    });

    testWidgets('the invitation joined on another phone moves the invited '
        'partner on', (tester) async {
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      await pumpRouter(tester);
      expect(find.text(invitedTitle), findsOneWidget);

      calls.snapshots['s1'] = thirtySixJoinedSnapshot();
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text('Begin'), findsOneWidget);
      expect(find.text('Join'), findsNothing);
      verifyNoWrite();
    });
  });

  group('the older routes', () {
    /// The app's two older routes and the session route, in a real
    /// GoRouter, under a page that opens the invitation as the push
    /// notification does: by its path, with isInitiator false.
    Future<void> pumpNotification(WidgetTester tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          prefs: await testPrefs(),
          overrides: overrides(),
          // The invite breathes and its art moves: held still, so the
          // test can settle.
          reduceMotion: true,
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed:
                            () => GoRouter.of(context).push(
                              RouteNames.thirtySixChapterInvitation,
                              extra: (
                                sessionId: 's1',
                                chapter: 2,
                                isInitiator: false,
                              ),
                            ),
                        child: const Text('the notification'),
                      ),
                      ElevatedButton(
                        onPressed:
                            () => GoRouter.of(context).pushNamed(
                              'thirtySixChapterIntroduction',
                              extra: (sessionId: 's1', chapter: 2),
                            ),
                        child: const Text('the old card'),
                      ),
                    ],
                  ),
                ),
          ),
          routes: [
            GoRoute(
              path: RouteNames.thirtySixChapterInvitation,
              name: 'thirtySixChapterInvitation',
              builder: (_, state) {
                final args =
                    state.extra!
                        as ({String sessionId, int chapter, bool isInitiator});
                return ThirtySixChapterInvitationScreen(
                  sessionId: args.sessionId,
                  chapter: args.chapter,
                  isInitiator: args.isInitiator,
                );
              },
            ),
            GoRoute(
              path: RouteNames.thirtySixChapterIntroduction,
              name: 'thirtySixChapterIntroduction',
              builder: (_, state) {
                final args = state.extra! as ({String sessionId, int chapter});
                return ThirtySixChapterIntroductionScreen(
                  sessionId: args.sessionId,
                  chapter: args.chapter,
                );
              },
            ),
            GoRoute(
              path: RouteNames.thirtySixSession,
              name: 'thirtySixSession',
              builder:
                  (_, state) => ScreenUtilInit(
                    designSize: phone,
                    builder:
                        (_, __) => ThirtySixSessionRouterScreen(
                          sessionId: state.extra! as String,
                        ),
                  ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder underRouter(Type type) => find.descendant(
      of: find.byType(ThirtySixSessionRouterScreen),
      matching: find.byType(type),
    );

    testWidgets('opened by the notification\'s route, it becomes the game', (
      tester,
    ) async {
      // An invitation still open: the router shows it.
      calls.snapshots['s1'] = thirtySixInvitedSnapshot();
      await pumpNotification(tester);
      await tester.tap(find.text('the notification'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      expect(find.byType(ThirtySixChapterInvitationScreen), findsOneWidget);
      expect(underRouter(ThirtySixChapterInvitationScreen), findsOneWidget);
      expect(find.text(invitedTitle), findsOneWidget);
      verifyNoWrite();
      // In its place, not over it: back is where the notification opened.
      GoRouter.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.text('the notification'), findsOneWidget);
      expect(find.byType(ThirtySixChapterInvitationScreen), findsNothing);

      // Already joined (on another phone): the game, not the invitation.
      calls.snapshots['s1'] = thirtySixJoinedSnapshot();
      await tester.tap(find.text('the notification'));
      // The door's own first frame: the invitation is still read (from the
      // first visit), but a screen about to hand over draws no Join.
      final door = find.byType(ThirtySixChapterInvitationScreen);
      for (var i = 0; i < 10 && door.evaluate().isEmpty; i++) {
        await tester.pump();
      }
      expect(door, findsOneWidget);
      expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);
      expect(find.byType(ThirtySixLoadingScreen), findsOneWidget);
      expect(find.text('Join'), findsNothing);
      await tester.pumpAndSettle();
      expect(underRouter(ThirtySixChapterIntroductionScreen), findsOneWidget);
      expect(find.byType(ThirtySixChapterInvitationScreen), findsNothing);
      expect(find.text('Begin'), findsOneWidget);
      verifyNoWrite();
    });

    testWidgets('the introduction opened by its older route becomes the game '
        'too, and nothing begins', (tester) async {
      calls.snapshots['s1'] = thirtySixJoinedSnapshot();
      await pumpNotification(tester);
      await tester.tap(find.text('the old card'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      expect(find.byType(ThirtySixChapterIntroductionScreen), findsOneWidget);
      expect(underRouter(ThirtySixChapterIntroductionScreen), findsOneWidget);
      expect(
        routerContainer(tester).read(thirtySixVisitProvider('s1')).begun,
        isFalse,
      );
    });
  });

  group('everything written can be read where it sits', () {
    final lightApps = <String, ThemeData>{
      'ThemeData.light()': ThemeData.light(),
      'app light theme': AppTheme.lightTheme,
    };
    final screens = thirtySixInvitationScreens();
    test('there is something to check', () {
      expect(
        screens.keys,
        containsAll(['invitation', 'invitation_sent', 'introduction']),
      );
    });

    for (final (themeName, theme, name, screen) in [
      for (final themed in lightApps.entries)
        for (final screen in screens.entries)
          (themed.key, themed.value, screen.key, screen.value),
    ]) {
      testWidgets('$name: all three are readable in a light app (under '
          '$themeName)', (tester) async {
        await pumpThirtySixScreen(tester, screen, theme: theme);

        // The invite's two faces stand on the shared invite screen; the
        // introduction keeps its message.
        expect(
          find.byType(name == 'introduction' ? GameMessage : GameInviteScreen),
          findsOneWidget,
        );
        final ink = thirtySixInkWhereItSits(tester);
        expect(ink, isNotEmpty);
        // The control: the top of the body is on the purple, where the
        // ground's contrast would not hold.
        expect(
          thirtySixBackdropAt(0, phone.height).computeLuminance(),
          greaterThan(GameTheme.ground.computeLuminance() * 10),
        );
        expect(
          ink
              .where((piece) => piece.contrast < piece.needed)
              .map(
                (piece) =>
                    '${piece.text} (${piece.contrast.toStringAsFixed(2)})',
              ),
          isEmpty,
        );
        expect(tester.takeException(), isNull);
      });
    }

    const small = Size(320, 568);
    final long = thirtySixInvitationScreens(partnerName: 'Bartholomew-James');
    final pinned = <String, List<Finder> Function()>{
      'invitation':
          () => [
            find.widgetWithText(GamePrimaryButton, 'Join'),
            find.widgetWithText(GameSecondaryButton, 'Not now'),
          ],
      'invitation_sent':
          () => [
            find.widgetWithText(GamePrimaryButton, 'Start answering'),
            find.widgetWithText(GameSecondaryButton, 'Cancel invitation'),
          ],
      'introduction': () => [find.widgetWithText(GamePrimaryButton, 'Begin')],
    };
    test('every screen has its buttons named', () {
      expect(long.keys, isNotEmpty);
      expect(pinned.keys.toSet(), long.keys.toSet());
    });
    for (final themed in fitThemes.entries) {
      for (final screen in long.entries) {
        testWidgets('${screen.key} fits a small phone with a long name'
            '${fitThemeSuffix(themed.key, themed.value)}', (tester) async {
          await pumpThirtySixScreen(
            tester,
            screen.value,
            size: small,
            theme: themed.value,
          );
          if (screen.key != 'introduction') {
            expect(find.textContaining('Bartholomew-James'), findsOneWidget);
          }
          expectFits(
            tester,
            surface: small,
            pinned: pinned[screen.key]!(),
            lead:
                screen.key == 'introduction'
                    ? find.byType(GameMessage)
                    : find.byKey(const ValueKey('game-invite-status')),
          );
        });
      }
    }
  });

  group('Cancel invitation, only while invited', () {
    testWidgets('Cancel invitation is sent only for a chapter still invited', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      cancelAnswers();
      await pumpOpener(tester);
      await openThirtySixChapter(tester, live: live);
      expect(find.text(sentTitle), findsOneWidget);

      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      expect(cancelCalls, 1);
      verify(
        () => repository.updateChapterStatus(
          sessionId: 's1',
          status: 'abandoned',
          abandonReason: 'user_initiated',
          whileStatus: 'invited',
        ),
      ).called(1);
      // The control: sent with no state, it would not be the call above.
      verifyNever(
        () => repository.updateChapterStatus(
          sessionId: any(named: 'sessionId'),
          status: any(named: 'status'),
          abandonReason: any(named: 'abandonReason'),
        ),
      );
      // Back where the player came from, as before.
      expect(find.text('open the chapter'), findsOneWidget);
    });

    // Games review M-3 (2026-12-06): a Cancel that lost the race to Join
    // used to send the inviter back as if the invitation were cancelled;
    // the card then read as a chapter in play and a "joined" push followed
    // a minute later. Now the inviter is told plainly and stays, and the
    // chapter is read again, so the game in play is what they see.
    testWidgets('a Cancel that lost the race to Join says the chapter had '
        'already started, and shows it', (tester) async {
      calls.snapshots['s1'] = thirtySixSentSnapshot();
      // The server's filter found the chapter joined: no row written, no
      // error -- the update of nothing.
      cancelWrote = false;
      cancelAnswers(() {
        calls.snapshots['s1'] = thirtySixSnapshot(chapter: 2);
      });
      await pumpOpener(tester);
      await openThirtySixChapter(tester, live: live);
      final before = calls.reads.length;

      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      expect(cancelCalls, 1);
      expect(
        find.text('Ama had already joined. The chapter has started.'),
        findsOneWidget,
      );
      // Not sent back as if it had been cancelled: the chapter is read
      // again here, and drawn as it now is.
      expect(find.text('open the chapter'), findsNothing);
      expect(calls.reads, hasLength(before + 1));
      expect(find.text(sentTitle), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
