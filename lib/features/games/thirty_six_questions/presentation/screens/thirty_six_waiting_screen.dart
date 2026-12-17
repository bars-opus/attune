import 'dart:async';

import 'package:attune/core/services/app_content_visibility.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_round_mark.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_answers_so_far.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The wait: the player has answered this round and their partner has
/// not.
///
/// Drawn by the session router, from the chapter as read: the question,
/// the player's answer, and who is being waited for. It never navigates
/// forward. The partner's answer is read nowhere here (it cannot be read
/// before the round is answered by each): the poll and the watch only see
/// the round answered by each, and the chapter is read again. The router
/// then draws the reveal.
class ThirtySixWaitingScreen extends ConsumerStatefulWidget {
  /// The values below the session are what the older callers pass. The
  /// screen draws from the chapter instead; [roundId] is the round waited
  /// on.
  final String sessionId;
  final String roundId;
  final int roundNumber;
  final int totalRounds;
  final int chapter;
  final String questionText;
  final String answerText;

  /// Test seams (stories Wave 3): the poll's read of the round, and the
  /// realtime watch, which returns its cancel. Supabase when null.
  @visibleForTesting
  final Future<Map<String, dynamic>> Function(String roundId)? readRound;
  @visibleForTesting
  final VoidCallback Function(String roundId, VoidCallback onBothAnswered)?
  watchRound;

  const ThirtySixWaitingScreen({
    super.key,
    required this.sessionId,
    required this.roundId,
    required this.roundNumber,
    required this.totalRounds,
    required this.chapter,
    required this.questionText,
    required this.answerText,
    this.readRound,
    this.watchRound,
  });

  @override
  ConsumerState<ThirtySixWaitingScreen> createState() =>
      _ThirtySixWaitingScreenState();
}

class _ThirtySixWaitingScreenState extends ConsumerState<ThirtySixWaitingScreen>
    with ThirtySixLegacyRoute<ThirtySixWaitingScreen> {
  @override
  String get legacySessionId => widget.sessionId;

  Timer? _pollTimer;
  VoidCallback? _unwatchRound;
  bool _opened = false;

  /// The poll or the watch has seen the round answered by each. From then
  /// the round is not read again: each tick, and See the answers, ask for
  /// the chapter instead, until the reveal replaces this.
  bool _answeredByEach = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    // About to be replaced: the router that replaces it waits instead.
    if (openedByLegacyRoute) return;
    _subscribeToReveal();
    // A round both have answered can be left unmarked (an answer went in
    // and its mark did not): asked once as the wait opens, and once on each
    // return, so the poll below can see it.
    unawaited(_markRound());
    // Kept mounted behind the privacy cover (stories Wave 3): the poll
    // reads nothing while Attune is not on screen, then reads once on return.
    ref.listenManual<bool>(appContentVisibleProvider, (prev, next) {
      if (!next || prev != false) return;
      unawaited(_markRound());
      unawaited(_pollRound());
    });
    // This visit is waiting on this round: when it is answered by each, the
    // router shows its reveal, not the next round's wait. After the frame:
    // the router is drawing this.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final visit = ref.read(thirtySixVisitProvider(widget.sessionId).notifier);
      if (visit.state.lookingAtRoundId == widget.roundId) return;
      visit.state = visit.state.lookingAt(widget.roundId);
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _unwatchRound?.call();
    super.dispose();
  }

  void _subscribeToReveal() {
    _pollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (timer) => _pollRound(),
    );

    // Also listen to real-time updates (fallback to polling). A watch that
    // cannot be opened leaves the poll, and the router's own live update.
    try {
      _unwatchRound = (widget.watchRound ?? _watchRoundOnSupabase)(
        widget.roundId,
        _seenAnsweredByEach,
      );
    } catch (error) {
      debugPrint('36 Questions: the round could not be watched: $error');
    }
  }

  /// Asks the server to mark this round answered by each, if it is: the
  /// function checks both answers itself. Best-effort and not a write of
  /// the player's: one that fails is logged and changes nothing here.
  Future<void> _markRound() async {
    try {
      await ref.read(thirtySixRoundMarkProvider)(widget.roundId);
    } catch (error) {
      debugPrint('36 Questions: the round could not be marked: $error');
    }
  }

  Future<void> _pollRound() async {
    if (!ref.read(appContentVisibleProvider)) return;
    // Seen already: a read that failed, or came back from before the round
    // closed, is asked for again.
    if (_answeredByEach) {
      _readChapterAgain();
      return;
    }
    final Map<String, dynamic> round;
    try {
      round = await (widget.readRound ?? _readRoundOnSupabase)(widget.roundId);
    } catch (error) {
      // Tried again on the next tick.
      debugPrint('36 Questions: the waiting poll did not read: $error');
      return;
    }
    if (!mounted) return;

    if (round['both_answered'] == true &&
        round['reveal_triggered_at'] != null) {
      _seenAnsweredByEach();
    }
  }

  /// The first of the poll and the watch to see it has the chapter read
  /// again. The other one seeing it too asks nothing more.
  void _seenAnsweredByEach() {
    if (_answeredByEach || !mounted) return;
    setState(() => _answeredByEach = true);
    _readChapterAgain();
  }

  /// Answer ahead: stops looking at this round; the router shows the next
  /// question.
  void _goOn() {
    final visit = ref.read(thirtySixVisitProvider(widget.sessionId).notifier);
    visit.state = visit.state.lookingAt(null);
  }

  /// The router draws the reveal from the chapter read again.
  ///
  /// Not a write (no refreshThirtySixChapter): a read that fails keeps the
  /// wait, as a live update's does, and the next tick asks again. One read
  /// at a time: one already on its way (the live update's, as the round
  /// closed) is not asked for twice.
  void _readChapterAgain() {
    if (!mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final chapter = thirtySixChapterSnapshotProvider(widget.sessionId);
    if (container.read(chapter).isLoading) return;
    container.invalidate(chapter);
  }

  Future<Map<String, dynamic>> _readRoundOnSupabase(String roundId) {
    return ref
        .read(supabaseClientProvider)
        .from('game_session_rounds')
        .select('both_answered, reveal_triggered_at')
        .eq('id', roundId)
        .single();
  }

  VoidCallback _watchRoundOnSupabase(
    String roundId,
    VoidCallback onBothAnswered,
  ) {
    final client = ref.read(supabaseClientProvider);
    final channel = client.channel('36q_round_$roundId');
    try {
      channel
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'game_session_rounds',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'id',
              value: roundId,
            ),
            callback: (payload) {
              final data = payload.newRecord;
              if (data['both_answered'] == true) onBothAnswered();
            },
          )
          .subscribe();
    } catch (_) {
      // Made and not subscribed: closed again before the failure is said.
      unawaited(client.removeChannel(channel));
      rethrow;
    }
    // The client it was opened on.
    return () => unawaited(client.removeChannel(channel));
  }

  /// Leaves a wait that may last hours.
  ///
  /// Confirmed rather than immediate: the player is mid-game, and a
  /// mis-tap on Back should not drop them out of it. The answer is
  /// already saved, so leaving loses nothing.
  void _confirmExit() {
    // Taken now: by the time Leave is tapped the partner may have answered,
    // and this wait been replaced by the reveal behind the dialog. The
    // route's own context outlives this screen; the screen's, while it is
    // there.
    final routeContext = ModalRoute.of(context)?.subtreeContext;
    final l = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      // In the game's dark theme: this context is above the backdrop, so
      // the dialog would otherwise be light in a light app.
      builder:
          (dialogContext) => gameDarkTheme(
            dialogContext,
            thirtySixTheme,
            child: AlertDialog(
              title: Text(l.games_thirtySix_leaveForNowTitle),
              content: Text(l.games_thirtySix_leaveForNowBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(GameText.stay(l)),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    final from = mounted ? context : routeContext;
                    if (from != null) leaveGameScreen(from);
                  },
                  child: Text(l.games_thirtySix_leave),
                ),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Opened by its older route: about to hand over to the session router,
    // which shows whatever the chapter calls for.
    if (openedByLegacyRoute) return const ThirtySixLoadingScreen();
    final read = ref.watch(thirtySixChapterSnapshotProvider(widget.sessionId));
    final chapter = read.valueOrNull;
    final round = chapter?.round(widget.roundId);
    if (chapter == null || round == null) {
      return const ThirtySixLoadingScreen();
    }
    final open = chapter.openRound;
    final canGoOn = open != null && open.id != round.id;
    // Never waited for: no name is "your partner".
    final partnerName = ref.watch(partnerNameProvider).valueOrNull;
    final l = AppLocalizations.of(context)!;
    final partner = GameText.partnerLabel(l, partnerName);
    final partnerFirst = GameText.partnerLabel(
      l,
      partnerName,
      sentenceStart: true,
    );
    final textTheme = Theme.of(context).textTheme;

    return ThirtySixScaffold(
      chapter: chapter.chapter,
      question: round.number,
      questions: thirtySixQuestionsPerChapter,
      // 36 Questions is asynchronous: a partner may answer this one
      // tomorrow, so the wait always has a way out, asked first.
      onBack: _confirmExit,
      bottom:
          !_answeredByEach && !chapter.anyRevealed && !canGoOn
              ? null
              : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Answer ahead (2026-12-13): another question is open, so
                  // the player goes on without waiting. The router opens it
                  // once this visit stops looking at this round.
                  if (canGoOn && !_answeredByEach) ...[
                    GamePrimaryButton(
                      label: l.games_thirtySix_nextQuestion,
                      onTap: _goOn,
                    ),
                    if (chapter.anyRevealed) const SizedBox(height: 10),
                  ],
                  // Seen answered by each, and the chapter read again still
                  // says otherwise: asked again from here. The one button
                  // then: "See answers so far" beside it would read the same.
                  if (_answeredByEach)
                    GamePrimaryButton(
                      label: l.games_thirtySix_seeTheAnswers,
                      busy: read.isLoading,
                      onTap: _readChapterAgain,
                    )
                  else if (chapter.anyRevealed)
                    GameSecondaryButton(
                      label: l.games_thirtySix_seeAnswersSoFar,
                      onTap:
                          () => openThirtySixAnswersSoFar(
                            context,
                            sessionId: widget.sessionId,
                            chapter: chapter.chapter,
                          ),
                    ),
                ],
              ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThirtySixQuestionCard(question: round.question, compact: true),
          const SizedBox(height: 16),
          ThirtySixAnswerPanel(
            label: l.games_thirtySix_yourAnswer,
            text: round.myAnswer ?? '',
          ),
          const SizedBox(height: 32),
          const Center(child: GameWaitingMark()),
          const SizedBox(height: 14),
          // White: the body sits on the game's colour. Once the round is
          // seen answered by each, nobody is waited for any more.
          Text(
            _answeredByEach
                ? l.games_thirtySix_partnerHasAnswered(partnerFirst)
                : GameText.waitingFor(l, partner),
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              color: GameTheme.onGround,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _answeredByEach
                ? l.games_thirtySix_answersReady
                : l.games_thirtySix_partnerSeesOnceAnswered(partnerFirst),
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: GameTheme.onGround,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
