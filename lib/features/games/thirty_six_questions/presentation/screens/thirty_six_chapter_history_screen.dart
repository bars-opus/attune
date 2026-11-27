// lib/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_history_screen.dart

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_chapter_answers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A chapter's answers: each round the viewer has answered, or that is
/// revealed, with its question and the two answers one above the other.
///
/// Read through the session gate, as the session router reads: again when
/// it opens, on every live update (the partner's answer arrives while it
/// is open), and by Try again. A round nobody has reached is not shown, so
/// its question is not given away; a partner's answer is shown only once
/// the round is revealed, as the chapter's read carries it.
///
/// The viewer's own answer can be removed: asked first, then written
/// through the write gate, and the chapter read again.
class ThirtySixChapterHistoryScreen extends ConsumerStatefulWidget {
  final String sessionId;
  final int chapter;

  const ThirtySixChapterHistoryScreen({
    super.key,
    required this.sessionId,
    required this.chapter,
  });

  @override
  ConsumerState<ThirtySixChapterHistoryScreen> createState() =>
      _ThirtySixChapterHistoryScreenState();
}

/// Said in place of an answer that was taken back.
const String _removed = 'This answer was removed.';
const String _notAnswered = 'Not answered yet.';

/// A partner's answer on a round not yet revealed: never shown, never
/// guessed at.
const String _shownOnceEach = 'Shown once you have each answered.';
const String _removeFailed = 'Your answer could not be removed. Try again.';
const String _binLabel = 'Remove your answer';

class _ThirtySixChapterHistoryScreenState
    extends ConsumerState<ThirtySixChapterHistoryScreen>
    with GameWriteGates<ThirtySixChapterHistoryScreen> {
  /// Removing an answer. Once it went through, until the chapter has been
  /// read again with data, no bin takes a tap.
  late final GameWriteGate _remove = writeGate(
    rereading:
        () => gameRereading(
          ProviderScope.containerOf(
            context,
            listen: false,
          ).read(thirtySixChapterAnswersProvider(widget.sessionId)),
        ),
  );

  /// The answer last asked to be removed: a failure is said under it.
  String? _asked;

  bool _settleScheduled = false;

  /// The removal's gate opens once the chapter is back with data. This
  /// screen is its own route and is never drawn again from above, so it
  /// settles the gate itself, after the frame that drew the data.
  void _settleLater() {
    if (_settleScheduled) return;
    _settleScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _settleScheduled = false;
      if (mounted) _remove.settle();
    });
  }

  Future<void> _removeAnswer(String answerId, String? partnerName) async {
    // Read before the first await: the re-read is asked for even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = widget.sessionId;
    // A tap the gate refuses (another removal is running) changes nothing.
    if (_remove.quiet) return;
    _asked = answerId;
    final removed = await _remove.run(() async {
      // Asked inside the write: two taps on the bin ask once.
      final yes = await _askToRemove(partnerName);
      if (!yes) throw const GameWriteDeclined();
      // Who is signed in now, never the game's cached id: after an account
      // switch that names the first account, whose answer is not this one.
      final userId = container.read(thirtySixSignedInNowProvider)();
      if (userId == null) throw StateError('nobody is signed in');
      await container
          .read(thirtySixQuestionRepositoryProvider)
          .removeAnswer(answerId: answerId, userId: userId);
    }, control: answerId);
    // Failed: said under the answer, and nothing is read again. Declined:
    // as it was.
    if (!removed) return;
    // Read again here, and in the game under this screen, if it is there:
    // it shows the viewer's answer too.
    gameWriteLanded(container, sessionId, [
      thirtySixChapterAnswersProvider(sessionId),
      thirtySixChapterSnapshotProvider(sessionId),
    ]);
  }

  /// Remove your answer? True to remove. A second tap on either answer
  /// does nothing.
  ///
  /// Opened from above the game's backdrop: in the game's dark theme, or it
  /// would be light in a light app.
  Future<bool> _askToRemove(String? partnerName) async {
    if (!mounted) return false;
    final partner = GameStrings.partnerLabel(partnerName, sentenceStart: true);
    var answered = false;
    void answer(BuildContext dialogContext, bool remove) {
      if (answered) return;
      answered = true;
      Navigator.pop(dialogContext, remove);
    }

    final remove = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => gameDarkTheme(
            dialogContext,
            thirtySixTheme,
            child: AlertDialog(
              title: const Text('Remove your answer?'),
              content: Text(
                'It is removed from here. $partner sees "$_removed"',
              ),
              actions: [
                TextButton(
                  onPressed: () => answer(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => answer(dialogContext, true),
                  child: const Text('Remove'),
                ),
              ],
            ),
          ),
    );
    return remove == true;
  }

  @override
  Widget build(BuildContext context) {
    final sessionId = widget.sessionId;
    final userId = ref.watch(currentUserIdProvider);

    // The gate holds the rules of the reads: read again when this screen
    // opens, on every live update of the chapter, and by Try again; and
    // after a removal, a re-read that fails is the error screen.
    return GameSessionGate(
      sessionId: sessionId,
      // Its own read of the chapter, not the router's: see
      // thirtySixChapterAnswersProvider.
      reads: [thirtySixChapterAnswersProvider(sessionId)],
      // A failed read is kept for the rest of the app run: Try again drops
      // the chapter, and the relationship and name read with it.
      // The game under this screen, if it is there, read its own copy again
      // after the removal: it is dropped too, so one Try again does for
      // both.
      retryAlso: [
        currentRelationshipIdProvider,
        partnerNameProvider,
        thirtySixChapterSnapshotProvider(sessionId),
      ],
      signedIn: userId != null,
      loading: (_) => const ThirtySixLoadingScreen(),
      signIn:
          (_) => const ThirtySixStatusScreen(
            icon: Icons.lock_outline_rounded,
            title: GameStrings.signInToContinue,
          ),
      error:
          (_, retry, busy) => ThirtySixStatusScreen(
            icon: Icons.cloud_off_rounded,
            title: GameStrings.somethingWentWrong,
            actionLabel: GameStrings.tryAgain,
            onAction: retry,
            busy: busy,
          ),
      builder: (_, gate) => _answers(gate),
    );
  }

  Widget _answers(GameGate gate) {
    // Never waited for: no name is "your partner".
    final partnerName = gate.watch(partnerNameProvider).valueOrNull;
    return gate.when(
      thirtySixChapterAnswersProvider(widget.sessionId),
      data: (chapter) {
        // Any data may be the removal's re-read.
        if (_remove.written) _settleLater();
        if (chapter == null) {
          return ThirtySixStatusScreen(
            icon: Icons.search_off_rounded,
            title: 'This chapter could not be found.',
            actionLabel: GameStrings.backToGames,
            onAction: () => Navigator.of(context).maybePop(),
          );
        }
        // What the viewer has done their part of, or what is revealed:
        // never a question nobody has reached.
        final rounds = [
          for (final round in chapter.rounds)
            if (round.myAnswerId != null || round.bothAnswered) round,
        ];
        return ThirtySixScaffold(
          title: thirtySixChapterTitle(
            chapter.chapter > 0 ? chapter.chapter : widget.chapter,
          ),
          child:
              rounds.isEmpty
                  ? const GameMessage(
                    icon: Icons.forum_outlined,
                    title: 'No answers yet.',
                  )
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, round) in rounds.indexed) ...[
                        if (index > 0) const SizedBox(height: 32),
                        _round(round, partnerName),
                      ],
                    ],
                  ),
        );
      },
    );
  }

  Widget _round(ThirtySixRoundView round, String? partnerName) {
    final partner = GameStrings.partnerLabel(partnerName, sentenceStart: true);
    final mine = round.myAnswer;
    final myId = round.myAnswerId;
    final theirs = round.partnerAnswer;
    final canRemove = mine != null && myId != null && !round.myAnswerRemoved;
    final failedHere = _remove.failed && _asked == myId && myId != null;
    // This round's removal is running, or has worked and the chapter is
    // not back yet.
    final workingHere =
        myId != null &&
        _asked == myId &&
        (_remove.busy == myId || _remove.written);

    final String partnerText;
    if (round.partnerAnswerRemoved) {
      partnerText = _removed;
    } else if (!round.bothAnswered) {
      partnerText = _shownOnceEach;
    } else {
      partnerText = theirs ?? _notAnswered;
    }

    return Column(
      key: ValueKey('thirty-six-answers-round-${round.number}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Question ${round.number}',
          style: const TextStyle(
            color: GameTheme.onGround,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        ThirtySixQuestionCard(question: round.question, compact: true),
        const SizedBox(height: 12),
        ThirtySixAnswerPanel(
          label: 'You',
          text: round.myAnswerRemoved ? _removed : mine ?? _notAnswered,
          muted: round.myAnswerRemoved || mine == null,
          trailing:
              canRemove
                  ? Tooltip(
                    message: _binLabel,
                    excludeFromSemantics: true,
                    child: GameRoundButton(
                      icon: Icons.delete_outline_rounded,
                      semanticLabel:
                          '$_binLabel to question ${round.number}',
                      // Every bin is quiet while a removal runs, and after
                      // one until the chapter is back.
                      onTap:
                          _remove.quiet
                              ? null
                              : () => _removeAnswer(myId, partnerName),
                    ),
                  )
                  : null,
        ),
        const SizedBox(height: 12),
        ThirtySixAnswerPanel(
          label: partner,
          text: partnerText,
          muted: partnerText != theirs,
        ),
        if (failedHere || workingHere) ...[
          const SizedBox(height: 12),
          GameWriteStatus(
            working: workingHere,
            failed: failedHere,
            failureText: _removeFailed,
          ),
        ],
      ],
    );
  }
}
