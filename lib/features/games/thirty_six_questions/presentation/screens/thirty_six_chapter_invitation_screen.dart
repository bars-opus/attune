import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A chapter's invitation, in either of its faces: to the partner it was
/// sent to (Join, Not now), and to the player who sent it (Start
/// answering, Cancel invitation).
///
/// Drawn by the session router, and never navigates forward: a write that
/// worked has the chapter read again, and the router draws what the
/// chapter now calls for.
class ThirtySixChapterInvitationScreen extends ConsumerStatefulWidget {
  const ThirtySixChapterInvitationScreen({
    super.key,
    required this.sessionId,
    required this.chapter,
    required this.isInitiator,
  });

  final String sessionId;

  /// 1, 2 or 3.
  final int chapter;

  /// Not trusted, and kept for the route table: it is what the older
  /// callers pass, and three of them pass true whoever sent the chapter.
  /// Which face is shown comes from the chapter as read (who sent it).
  final bool isInitiator;

  @override
  ConsumerState<ThirtySixChapterInvitationScreen> createState() =>
      _ThirtySixChapterInvitationScreenState();
}

/// The control whose write is running.
enum _Write { join, cancel }

class _ThirtySixChapterInvitationScreenState
    extends ConsumerState<ThirtySixChapterInvitationScreen>
    with
        ThirtySixLegacyRoute<ThirtySixChapterInvitationScreen>,
        GameWriteGates<ThirtySixChapterInvitationScreen> {
  @override
  String get legacySessionId => widget.sessionId;

  /// Join and Cancel invitation, one at a time. Once one went through,
  /// until the chapter has been read again with data, nothing here takes a
  /// tap. Drawn again then, and still this screen, the buttons are the
  /// player's again.
  late final GameWriteGate _write = writeGate(
    rereading:
        () => thirtySixChapterRereading(
          ProviderScope.containerOf(context, listen: false),
          widget.sessionId,
        ),
  );

  /// The landing page's Join failed just before this opened: its failure
  /// line is shown from the first frame, until Join is tried again.
  bool _joinFailedBefore = false;
  bool _opened = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    // About to be replaced: the screen that replaces it says it.
    if (openedByLegacyRoute) return;
    final joinFailed = thirtySixJoinFailedProvider(widget.sessionId);
    if (!ref.read(joinFailed)) return;
    _joinFailedBefore = true;
    final container = ProviderScope.containerOf(context, listen: false);
    // Said once: cleared after this frame (not while the tree is built).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      container.read(joinFailed.notifier).state = false;
    });
  }

  Future<void> _join() async {
    // Read before the first await: the re-read is asked for even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = widget.sessionId;
    _joinFailedBefore = false;
    final joined = await _write.run(() async {
      final accept = acceptChapterInvitationProvider(sessionId);
      // Kept for the app run: dropped first, so a Join that failed (or
      // worked, on an earlier visit) asks the server again instead of
      // replaying its answer.
      container.invalidate(accept);
      await container.read(accept.future);
    }, control: _Write.join);
    // Failed: said in place, and nothing is read again.
    if (joined) refreshThirtySixChapter(container, sessionId);
  }

  Future<void> _cancel() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final partner = GameStrings.partnerLabel(
      ref.read(partnerNameProvider).valueOrNull,
      sentenceStart: true,
    );
    final sessionId = widget.sessionId;
    var wrote = true;
    final cancelled = await _write.run(() async {
      wrote = await container
          .read(thirtySixQuestionRepositoryProvider)
          .updateChapterStatus(
            sessionId: sessionId,
            status: 'abandoned',
            // One of the reasons the database's check allows ('inactivity',
            // 'invite_expired', 'user_initiated'). The reason this button
            // used to send was refused, so no cancel ever went through.
            abandonReason: 'user_initiated',
            // Only while it is still an invitation: a Cancel that lost the
            // race to the partner's Join changes nothing.
            whileStatus: 'invited',
          );
    }, control: _Write.cancel);
    // Failed: said in place, and nothing is read again.
    if (!cancelled) return;
    if (!wrote) {
      // Games review M-3: the partner's Join won. Said plainly, and the
      // chapter is read again here, so the game in play is what is drawn
      // (never a return as if the invitation had been cancelled).
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            '$partner had already joined. The chapter has started.',
          ),
        ),
      );
      refreshThirtySixChapter(container, sessionId);
      return;
    }
    if (!mounted) {
      refreshThirtySixChapter(container, sessionId);
      return;
    }
    // Decided now, from the game's own route, with nothing awaited: a
    // sheet opened over the screen while the cancel ran is not "somewhere
    // to go back to", and popping it must not stand in for the re-read.
    final route = ModalRoute.of(context);
    if (route == null || route.isFirst) {
      // Nowhere to go back to: the chapter is read again here, and the
      // router shows it has ended.
      refreshThirtySixChapter(container, sessionId);
      return;
    }
    // Back to where the player came from, closing whatever is over the
    // game first. Nothing is read again.
    final navigator = Navigator.of(context);
    navigator.popUntil((above) => above == route);
    navigator.pop();
  }

  /// Writes nothing: this visit has begun, and the router draws the first
  /// question.
  void _startAnswering() {
    ref.read(gameFeedbackProvider).fire(GameEvent.tap);
    final visit = ref.read(thirtySixVisitProvider(widget.sessionId).notifier);
    visit.state = visit.state.began();
  }

  @override
  Widget build(BuildContext context) {
    // Opened by its older route: about to hand over to the session router,
    // which shows whatever the chapter calls for.
    if (openedByLegacyRoute) return const ThirtySixLoadingScreen();
    // Under the router the chapter has been read: it is what drew this.
    final chapter =
        ref
            .watch(thirtySixChapterSnapshotProvider(widget.sessionId))
            .valueOrNull;
    if (chapter == null) return const ThirtySixLoadingScreen();
    // Never waited for: no name is "your partner".
    final partnerName = ref.watch(partnerNameProvider).valueOrNull;
    return chapter.viewerStarted ? _sent(partnerName) : _invited(partnerName);
  }

  Widget _invited(String? partnerName) {
    final quiet = _write.quiet;
    final description = thirtySixChapterDescription(widget.chapter);
    final partner = GameStrings.partnerLabel(partnerName, sentenceStart: true);
    return GameInviteScreen(
      definition: thirtySixGame,
      status: 'Waiting for you',
      heading:
          '$partner invited you to ${thirtySixChapterTitle(widget.chapter)}',
      message: description.isEmpty ? null : description,
      facts: _chapterFacts,
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Join is the primary: it shows its own ring.
          GameWriteStatus(
            working: false,
            failed: _write.failed || _joinFailedBefore,
          ),
          GamePrimaryButton(
            label: GameStrings.join,
            // In, and the chapter being read again: the game is on its way.
            busy: _write.busy == _Write.join || _write.written,
            onTap: quiet ? null : _join,
          ),
          const SizedBox(height: 12),
          GameSecondaryButton(
            label: 'Not now',
            onTap: quiet ? null : () => leaveGameScreen(context),
          ),
        ],
      ),
    );
  }

  Widget _sent(String? partnerName) {
    final quiet = _write.quiet;
    return GameInviteScreen(
      definition: thirtySixGame,
      status: 'Invitation sent',
      heading: 'Invitation sent to ${GameStrings.partnerLabel(partnerName)}',
      message:
          '${thirtySixChapterTitle(widget.chapter)}. This invitation '
          'expires in 48 hours. You can start answering now.',
      facts: _chapterFacts,
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cancel invitation is the quieter button: the ring is here.
          GameWriteStatus(working: quiet, failed: _write.failed),
          GamePrimaryButton(
            label: 'Start answering',
            onTap: quiet ? null : _startAnswering,
          ),
          const SizedBox(height: 12),
          GameSecondaryButton(
            label: 'Cancel invitation',
            onTap: quiet ? null : _cancel,
          ),
        ],
      ),
    );
  }

  /// A chapter's length, as chips: how many questions, how long.
  static const List<GameInviteFact> _chapterFacts = [
    (
      icon: Icons.forum_outlined,
      label: '$thirtySixQuestionsPerChapter questions',
    ),
    (icon: Icons.schedule_rounded, label: 'About 20 minutes'),
  ];
}
