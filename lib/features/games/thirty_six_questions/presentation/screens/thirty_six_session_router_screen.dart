import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_completion_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_introduction_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_invitation_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_question_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_reveal_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_waiting_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_account.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_end_journey.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One chapter session: read once through the session gate, and the screen
/// its step calls for ([thirtySixStepFor]).
class ThirtySixSessionRouterScreen extends ConsumerStatefulWidget {
  const ThirtySixSessionRouterScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<ThirtySixSessionRouterScreen> createState() =>
      _ThirtySixSessionRouterScreenState();
}

/// The steps of a chapter in play: Leave game is in their settings. Not
/// the invitation to the invited partner (Not now is their way out), an
/// ended or missing chapter, or the completion.
const Set<ThirtySixStepKind> _leaveSteps = {
  ThirtySixStepKind.invitationSent,
  ThirtySixStepKind.introduction,
  ThirtySixStepKind.question,
  ThirtySixStepKind.waiting,
  ThirtySixStepKind.reveal,
};

/// Whether the router offers Leave game on a step of [kind].
@visibleForTesting
bool thirtySixOffersLeave(ThirtySixStepKind kind) => _leaveSteps.contains(kind);

/// The screen the router draws for [step] of [chapter] (null only when the
/// step is not found). [onBack] is Back to games on the router's own
/// screens; [witness] is the completion's.
@visibleForTesting
Widget thirtySixStepScreen(
  ThirtySixStep step,
  ThirtySixChapterSnapshot? chapter, {
  required VoidCallback onBack,
  required AppLocalizations l,
  GameEndWitness? witness,
}) {
  final round = step.round;
  final notFound = ThirtySixStatusScreen(
    icon: Icons.search_off_rounded,
    title: l.games_thirtySix_chapterNotFound,
    actionLabel: GameText.backToGames(l),
    onAction: onBack,
  );
  if (chapter == null) return notFound;
  switch (step.kind) {
    case ThirtySixStepKind.notFound:
      return notFound;
    case ThirtySixStepKind.ended:
      final expired = chapter.abandonReason == 'invite_expired';
      return ThirtySixStatusScreen(
        icon: Icons.hourglass_disabled_outlined,
        title:
            expired
                ? l.games_thirtySix_invitationEnded
                : l.games_thirtySix_chapterEnded,
        message:
            expired
                ? l.games_thirtySix_invitationEndedBody
                : l.games_thirtySix_chapterEndedBody,
        actionLabel: GameText.backToGames(l),
        onAction: onBack,
      );
    case ThirtySixStepKind.invitation:
    case ThirtySixStepKind.invitationSent:
      return ThirtySixChapterInvitationScreen(
        sessionId: chapter.sessionId,
        chapter: chapter.chapter,
        isInitiator: step.kind == ThirtySixStepKind.invitationSent,
      );
    case ThirtySixStepKind.introduction:
      return ThirtySixChapterIntroductionScreen(
        sessionId: chapter.sessionId,
        chapter: chapter.chapter,
      );
    case ThirtySixStepKind.question:
      return ThirtySixQuestionScreen(
        // A new round, or the same round with another question (a skip):
        // a new screen. What was typed is kept outside it (the answer
        // draft), so a partner's skip keeps the words under the new
        // question; a new round starts empty.
        key: ValueKey('thirty-six-question-${round!.id}-${round.question}'),
        sessionId: chapter.sessionId,
        chapter: chapter.chapter,
      );
    case ThirtySixStepKind.waiting:
      return ThirtySixWaitingScreen(
        key: ValueKey('thirty-six-waiting-${round!.id}'),
        sessionId: chapter.sessionId,
        roundId: round.id,
        roundNumber: round.number,
        totalRounds: chapter.rounds.length,
        chapter: chapter.chapter,
        questionText: round.question,
        answerText: round.myAnswer ?? '',
      );
    case ThirtySixStepKind.reveal:
      return ThirtySixRevealScreen(
        key: ValueKey('thirty-six-reveal-${round!.id}'),
        sessionId: chapter.sessionId,
        roundId: round.id,
        roundNumber: round.number,
        totalRounds: chapter.rounds.length,
        chapter: chapter.chapter,
        questionText: round.question,
        userAnswer: round.myAnswer ?? '',
      );
    case ThirtySixStepKind.completion:
      return ThirtySixChapterCompletionScreen(
        sessionId: chapter.sessionId,
        chapter: chapter.chapter,
        witness: witness,
      );
  }
}

class _ThirtySixSessionRouterScreenState
    extends ConsumerState<ThirtySixSessionRouterScreen>
    with GameWriteGates<ThirtySixSessionRouterScreen> {
  String get sessionId => widget.sessionId;

  /// Asks once and ends once: a second tap on the sheet's row asks nothing
  /// more, and a second confirm cannot end the journey twice.
  final GameLeaveGate _leave = GameLeaveGate();

  /// Whether this route saw the chapter before it completed: the completion
  /// celebrates once, and only then. One per session and account.
  GameEndWitness _witness = GameEndWitness();
  String? _witnessFor;

  /// The repair of a chapter in play with no rounds, once per visit: the
  /// old start made its twelve rounds one insert at a time, and a start
  /// cut short left a chapter with none.
  late final GameWriteGate _repair = writeGate(
    rereading:
        () => thirtySixChapterRereading(
          ProviderScope.containerOf(context, listen: false),
          widget.sessionId,
        ),
  );

  /// The step screen drawn last: its type and key, and the key that keeps
  /// its State while the Leave game wrapper comes or goes around it (a
  /// chapter completing under an open reveal). A screen of another type or
  /// key is a new screen, as it always was.
  (Type, Key?)? _stepScreen;
  GlobalKey _stepScreenKey = GlobalKey();

  Widget _held(Widget screen) {
    final identity = (screen.runtimeType, screen.key);
    if (identity != _stepScreen) {
      _stepScreen = identity;
      _stepScreenKey = GlobalKey();
    }
    return KeyedSubtree(key: _stepScreenKey, child: screen);
  }

  /// Asked for while the chapter was drawn; started on the next frame.
  bool _repairAsked = false;
  bool _repairStarted = false;

  /// Loading is drawn, whatever the chapter reads as: the repair is asked
  /// for, running, or has worked and its re-read is not yet back with data.
  /// Each of its inserts is a live event, so a read with some of the rounds
  /// can land while it runs: that is not yet the chapter.
  bool get _repairHolds => _repairAsked && (!_repairStarted || _repair.quiet);

  void _askRepair(ThirtySixChapterSnapshot chapter) {
    _repairAsked = true;
    // Not from build: the write redraws this screen as it starts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _runRepair(chapter);
    });
  }

  /// The existing sendContinuationInvite, for the chapter's own journey and
  /// number, then the chapter is read again. For a chapter still in play
  /// it builds the missing rounds and returns that chapter; called again,
  /// it only reads. But if the chapter ENDED between this router's read and
  /// the method's own check, the method creates a new invited chapter and
  /// notifies the partner, once. Accepted for now: the real close is a call
  /// that ensures rounds for THIS session and never creates one.
  Future<void> _runRepair(ThirtySixChapterSnapshot chapter) async {
    // Read before the first await: the re-read is asked for even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    _repairStarted = true;
    final repaired = await _repair.run(() async {
      // Who is signed in now: the game's cached id may name an account
      // signed out since.
      final userId = container.read(thirtySixSignedInNowProvider)();
      final relationshipId = await container.read(
        currentRelationshipIdProvider.future,
      );
      if (userId == null || relationshipId == null) {
        throw StateError('no couple to repair the chapter for');
      }
      await container
          .read(thirtySixQuestionRepositoryProvider)
          .sendContinuationInvite(
            journeyId: chapter.journeyId,
            relationshipId: relationshipId,
            initiatorId: userId,
            chapter: chapter.chapter,
            // The app's language, as inviteToChapterProvider passes it.
            // A read that throws fails the repair, which then says the
            // chapter could not be found, rather than picking questions
            // in a language the player did not choose.
            locale: container.read(currentLocaleProvider).languageCode,
          );
    });
    // Failed: the gate has redrawn this screen, which now says the chapter
    // could not be found. Nothing is read again.
    if (!repaired) return;
    refreshThirtySixChapter(container, sessionId);
  }

  @override
  void initState() {
    super.initState();
    // Another account signed in since the game's ids were read: those reads
    // are dropped. After the frame: it invalidates what this screen watches.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      thirtySixFollowAccount(ProviderScope.containerOf(context, listen: false));
    });
  }

  void _toGames() => backToGames(context);

  /// Leave game, from the gear of a screen of a chapter in play: the sheet
  /// closes, the player is asked, and the journey ends for both, with the
  /// chapter in play. The partner's router shows the chapter has ended on
  /// its live update.
  ///
  /// Asked from this router's own context, never the screen's: the partner
  /// may have moved while the sheet was open, and the screen it was opened
  /// from replaced by the next one.
  Future<void> _leaveGame(String journeyId, String? partnerName) async {
    if (!mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    // Asked, ended, said if it failed; ended, this chapter keeps nothing
    // typed and the landing page reads where the couple stands again.
    final result = await endThirtySixJourney(
      context,
      _leave,
      container: container,
      journeyId: journeyId,
      partnerName: partnerName,
      inPlay: [sessionId],
    );
    if (result != GameLeaveResult.left || !mounted) return;
    // Back to where the player came from, by this router's own route (a
    // sheet opened again while the end ran is closed, never taken for the
    // way back). With nowhere to go back to, the chapter is read again
    // here, and shows that it has ended.
    leaveGameByItsRoute(
      context,
      reread: () => refreshThirtySixChapter(container, sessionId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final userId = ref.watch(currentUserIdProvider);
    // Watched here, above the gate: it is forgotten once nothing listens,
    // and a watch inside the gate's data would close whenever the gate
    // draws loading or the error -- Begin, and the round just answered,
    // would start over after Try again.
    final visit = ref.watch(thirtySixVisitProvider(sessionId));

    // The gate holds the rules of the reads: read again when this screen
    // opens, on every live update of the chapter, and by Try again; the
    // last screen kept over a refresh the player did not cause; and after
    // a write of the player's, a re-read that fails is the error screen.
    return GameSessionGate(
      sessionId: sessionId,
      reads: [thirtySixChapterSnapshotProvider(sessionId)],
      // A failed read is kept for the rest of the app run: Try again drops
      // the chapter, and the relationship and name read with it.
      retryAlso: [currentRelationshipIdProvider, partnerNameProvider],
      signedIn: userId != null,
      loading: (_) => const ThirtySixLoadingScreen(),
      signIn:
          (_) => ThirtySixStatusScreen(
            icon: Icons.lock_outline_rounded,
            title: GameText.signInToContinue(l),
          ),
      error:
          (_, retry, busy) => ThirtySixStatusScreen(
            icon: Icons.cloud_off_rounded,
            title: GameText.somethingWentWrong(l),
            actionLabel: GameText.tryAgain(l),
            onAction: retry,
            busy: busy,
          ),
      builder: (_, gate) => _chapter(gate, visit, userId, l),
    );
  }

  Widget _chapter(
    GameGate gate,
    ThirtySixVisit visit,
    String? userId,
    AppLocalizations l,
  ) {
    // Never waited for: no name is "your partner".
    final partnerName = gate.watch(partnerNameProvider).valueOrNull;
    return gate.when(
      thirtySixChapterSnapshotProvider(sessionId),
      data: (chapter) {
        final inPlay =
            chapter != null &&
            (chapter.status == 'invited' || chapter.status == 'active');
        if (inPlay && chapter.rounds.isEmpty && !_repairAsked) {
          _askRepair(chapter);
        }
        // Any data may be the repair's re-read. This screen is its own
        // route and is never drawn again from above: the repair's gate is
        // settled after the frame that drew the data.
        if (_repair.written) settleGatesAfterFrame();
        if (_repairHolds) return const ThirtySixLoadingScreen();
        // Repaired and still no rounds, or the repair failed: not found.

        final step = thirtySixStepFor(chapter, visit);
        final witnessFor = '$sessionId:$userId';
        if (_witnessFor != witnessFor) {
          _witnessFor = witnessFor;
          _witness = GameEndWitness();
        }
        _witness.note(finished: step.kind == ThirtySixStepKind.completion);
        final screen = _held(
          thirtySixStepScreen(
            step,
            chapter,
            onBack: _toGames,
            l: l,
            witness: _witness,
          ),
        );
        // Only while the chapter is in play: a reveal still looked at after
        // the chapter completed is not one, and ending the journey then
        // would turn a completed journey into an ended one.
        if (!inPlay || !thirtySixOffersLeave(step.kind)) return screen;
        return GameLeaveScope(
          onLeave: () => _leaveGame(chapter.journeyId, partnerName),
          label: thirtySixEndJourneyLabel(l),
          child: screen,
        );
      },
    );
  }
}
