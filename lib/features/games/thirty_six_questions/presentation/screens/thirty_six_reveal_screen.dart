import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The reveal: a round answered by each, both answers one above the other.
///
/// Drawn by the session router, from the chapter as read: it reads nothing
/// itself. Next writes nothing and goes nowhere: this visit stops looking
/// at the round, and the router draws what the chapter calls for next --
/// the next question, the wait, or the chapter's end.
class ThirtySixRevealScreen extends ConsumerStatefulWidget {
  /// The values below the session are what the older callers pass. The
  /// screen draws from the chapter instead; [roundId] is the round shown.
  final String sessionId;
  final String roundId;
  final int roundNumber;
  final int totalRounds;
  final int chapter;
  final String questionText;
  final String userAnswer;

  const ThirtySixRevealScreen({
    super.key,
    required this.sessionId,
    required this.roundId,
    required this.roundNumber,
    required this.totalRounds,
    required this.chapter,
    required this.questionText,
    required this.userAnswer,
  });

  @override
  ConsumerState<ThirtySixRevealScreen> createState() =>
      _ThirtySixRevealScreenState();
}

class _ThirtySixRevealScreenState extends ConsumerState<ThirtySixRevealScreen>
    with
        SingleTickerProviderStateMixin,
        ThirtySixLegacyRoute<ThirtySixRevealScreen> {
  @override
  String get legacySessionId => widget.sessionId;

  /// The two answers rising in, once: the second from a quarter of the way
  /// through, so it follows the first.
  late final AnimationController _rise;
  late final CurvedAnimation _riseFirst;
  late final CurvedAnimation _riseSecond;
  bool _opened = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    // Made here, not on first use: a screen about to hand over never
    // reaches the line that would start it, and still disposes it.
    _rise = AnimationController(vsync: this);
    _riseFirst = CurvedAnimation(
      parent: _rise,
      curve: const Interval(0, 1, curve: GameMotion.enterCurve),
    );
    _riseSecond = CurvedAnimation(
      parent: _rise,
      curve: const Interval(0.25, 1, curve: GameMotion.enterCurve),
    );
    // Answer ahead: the reveal is seen, once per screen. A failure is let
    // go (Future.sync: a throw before the call's future exists too); the
    // reveal then shows again on a later visit, without harm.
    final repository = ref.read(thirtySixQuestionRepositoryProvider);
    Future<bool>.sync(
      () => repository.markRevealSeen(widget.roundId),
    ).then<void>((_) {}, onError: (_) {});
    // This visit is looking at this reveal: a re-read of the chapter (the
    // mark above moves the session row; the partner may answer another
    // round) keeps it on screen until Next. After the frame: the router is
    // drawing this.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _left) return;
      final visit = ref.read(thirtySixVisitProvider(widget.sessionId).notifier);
      if (visit.state.lookingAtRoundId == widget.roundId) return;
      visit.state = visit.state.lookingAt(widget.roundId);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_opened) {
      _opened = true;
      // About to be replaced: the screen that replaces it plays it.
      if (openedByLegacyRoute) return;
      // The answers landing is the beat worth marking. Once: a re-read of
      // the chapter keeps this state, so it does not sound again.
      ref.read(gameFeedbackProvider).fire(GameEvent.reveal);
    }
    final duration = GameMotion.of(context, GameMotion.enter);
    _rise.duration = duration;
    if (duration == Duration.zero) {
      // At rest at once under reduced motion.
      _rise.value = 1;
    } else if (!_rise.isAnimating && _rise.value == 0) {
      _rise.forward();
    }
  }

  @override
  void dispose() {
    _riseFirst.dispose();
    _riseSecond.dispose();
    _rise.dispose();
    super.dispose();
  }

  /// Writes nothing: this visit stops looking at the round, and the router
  /// shows what the chapter says is next.
  void _next() {
    if (_left) return;
    _left = true;
    ref.read(gameFeedbackProvider).fire(GameEvent.tap);
    final visit = ref.read(thirtySixVisitProvider(widget.sessionId).notifier);
    // Read on this visit: not shown again while the chapter read still
    // calls it unseen.
    visit.state = visit.state.lookingAt(null).read(widget.roundId);
  }

  /// [child] rising in along [curve].
  Widget _risen(Widget child, {required Animation<double> curve}) {
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(curve),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Opened by its older route: about to hand over to the session router,
    // which shows whatever the chapter calls for.
    if (openedByLegacyRoute) return const ThirtySixLoadingScreen();
    final chapter =
        ref
            .watch(thirtySixChapterSnapshotProvider(widget.sessionId))
            .valueOrNull;
    final round = chapter?.round(widget.roundId);
    if (chapter == null || round == null) {
      return const ThirtySixLoadingScreen();
    }
    // Never waited for: no name is "your partner".
    final partnerName = ref.watch(partnerNameProvider).valueOrNull;
    final l = AppLocalizations.of(context)!;
    final removed = l.games_thirtySix_answerRemoved;
    final partner = GameText.partnerLabel(l, partnerName, sentenceStart: true);

    final mine = round.myAnswer;
    final theirs = round.partnerAnswer;
    return ThirtySixScaffold(
      chapter: chapter.chapter,
      question: round.number,
      questions: thirtySixQuestionsPerChapter,
      bottom: SizedBox(
        width: double.infinity,
        child: GamePrimaryButton(label: GameText.next(l), onTap: _next),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThirtySixQuestionCard(question: round.question, compact: true),
          const SizedBox(height: 20),
          // None of the viewer's read (it can only be a read that missed
          // it): no panel with nothing in it.
          if (round.myAnswerRemoved || mine != null) ...[
            _risen(
              curve: _riseFirst,
              ThirtySixAnswerPanel(
                label: l.games_thirtySix_you,
                text: round.myAnswerRemoved ? removed : mine!,
                muted: round.myAnswerRemoved,
              ),
            ),
            const SizedBox(height: 12),
          ],
          _risen(
            curve: _riseSecond,
            ThirtySixAnswerPanel(
              label: partner,
              text:
                  round.partnerAnswerRemoved
                      ? removed
                      : theirs ??
                          l.games_thirtySix_partnerNotAnsweredYet(partner),
              muted: round.partnerAnswerRemoved || theirs == null,
            ),
          ),
        ],
      ),
    );
  }
}
