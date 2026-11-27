import 'dart:async';

import 'package:attune/core/services/app_content_visibility.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The wait: the player has answered this round and their partner has
/// not.
///
/// Drawn by the session router, from the chapter as read: the question,
/// the player's answer, and who is being waited for. It never navigates
/// forward. The partner's answer is read nowhere here (it cannot be read
/// before the round is answered by each): the poll and the watch only see
/// the round answered by each, and the chapter is read again, once. The
/// router then draws the reveal.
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
  /// nothing more is polled, and See the answers reads the chapter again.
  bool _answeredByEach = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    // About to be replaced: the router that replaces it waits instead.
    if (openedByLegacyRoute) return;
    _subscribeToReveal();
    // Kept mounted behind the privacy cover (stories Wave 3): the poll
    // reads nothing while Attune is not on screen, then reads once on return.
    ref.listenManual<bool>(appContentVisibleProvider, (prev, next) {
      if (next && prev == false) unawaited(_pollRound());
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

  Future<void> _pollRound() async {
    if (_answeredByEach) return;
    if (!ref.read(appContentVisibleProvider)) return;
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

  /// The first of the poll and the watch to see it: the poll stops and the
  /// chapter is read again, once. The other one seeing it too asks nothing
  /// more.
  void _seenAnsweredByEach() {
    if (_answeredByEach || !mounted) return;
    _pollTimer?.cancel();
    setState(() => _answeredByEach = true);
    _readChapterAgain();
  }

  /// The router draws the reveal from the chapter read again. A read
  /// already on its way (the live update's, as the round closed) is not
  /// asked for twice.
  void _readChapterAgain() {
    final container = ProviderScope.containerOf(context, listen: false);
    final read = container.read(
      thirtySixChapterSnapshotProvider(widget.sessionId),
    );
    if (read.isLoading) return;
    refreshThirtySixChapter(container, widget.sessionId);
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
    final channel =
        client
            .channel('36q_round_$roundId')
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
    // The client it was opened on.
    return () => unawaited(client.removeChannel(channel));
  }

  /// Opens the chapter's answers: the rounds already answered by each.
  void _seeAnswersSoFar(int chapter) {
    unawaited(
      context.pushNamed(
        'thirtySixChapterHistory',
        extra: (sessionId: widget.sessionId, chapter: chapter),
      ),
    );
  }

  /// Leaves a wait that may last hours.
  ///
  /// Confirmed rather than immediate: the player is mid-game, and a
  /// mis-tap on Back should not drop them out of it. The answer is
  /// already saved, so leaving loses nothing.
  void _confirmExit() {
    showDialog<void>(
      context: context,
      // In the game's dark theme: this context is above the backdrop, so
      // the dialog would otherwise be light in a light app.
      builder:
          (dialogContext) => gameDarkTheme(
            dialogContext,
            thirtySixTheme,
            child: AlertDialog(
              title: const Text('Leave for now?'),
              content: const Text(
                'Your progress is saved. The game stays in your chat, and you '
                'can pick it up from there.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Stay'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    Navigator.of(context).maybePop();
                  },
                  child: const Text('Leave'),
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
    // Never waited for: no name is "your partner".
    final partnerName = ref.watch(partnerNameProvider).valueOrNull;
    final partner = GameStrings.partnerLabel(partnerName);
    final partnerFirst = GameStrings.partnerLabel(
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
          !_answeredByEach && !chapter.anyRevealed
              ? null
              : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Seen answered by each, and the chapter read again still
                  // says otherwise: asked again from here.
                  if (_answeredByEach)
                    GamePrimaryButton(
                      label: 'See the answers',
                      busy: read.isLoading,
                      onTap: _readChapterAgain,
                    ),
                  if (_answeredByEach && chapter.anyRevealed)
                    const SizedBox(height: 12),
                  if (chapter.anyRevealed)
                    GameSecondaryButton(
                      label: 'See answers so far',
                      onTap: () => _seeAnswersSoFar(chapter.chapter),
                    ),
                ],
              ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThirtySixQuestionCard(question: round.question, compact: true),
          const SizedBox(height: 16),
          ThirtySixAnswerPanel(
            label: 'Your answer',
            text: round.myAnswer ?? '',
          ),
          const SizedBox(height: 32),
          const Center(child: GameWaitingMark()),
          const SizedBox(height: 14),
          // White: the body sits on the game's colour.
          Text(
            GameStrings.waitingFor(partner),
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              color: GameTheme.onGround,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$partnerFirst sees your answer once they have answered.',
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
