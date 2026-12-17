// lib/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_history_screen.dart

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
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

class _ThirtySixChapterHistoryScreenState
    extends ConsumerState<ThirtySixChapterHistoryScreen>
    with GameWriteGates<ThirtySixChapterHistoryScreen> {
  /// Removing an answer. Once it went through, until the chapter has been
  /// read again with data, no bin takes a tap.
  late final GameWriteGate _remove = writeGate(
    rereading:
        () => thirtySixChapterRereading(
          ProviderScope.containerOf(context, listen: false),
          widget.sessionId,
        ),
  );

  /// The answer last asked to be removed: a failure is said under it.
  String? _asked;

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
    // Read again: the one read of the chapter, here and in the game under
    // this screen, if it is there (it shows the viewer's answer too).
    refreshThirtySixChapter(container, sessionId);
  }

  /// Remove your answer? True to remove. A second tap on either answer
  /// does nothing.
  ///
  /// Opened from above the game's backdrop: in the game's dark theme, or it
  /// would be light in a light app.
  Future<bool> _askToRemove(String? partnerName) async {
    if (!mounted) return false;
    final l = AppLocalizations.of(context)!;
    final partner = GameText.partnerLabel(l, partnerName, sentenceStart: true);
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
              title: Text(l.games_thirtySix_removeTitle),
              content: Text(
                l.games_thirtySix_removeBody(
                  partner,
                  l.games_thirtySix_answerRemoved,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => answer(dialogContext, false),
                  child: Text(l.games_thirtySix_cancel),
                ),
                TextButton(
                  onPressed: () => answer(dialogContext, true),
                  child: Text(l.games_thirtySix_remove),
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
    final l = AppLocalizations.of(context)!;
    return GameSessionGate(
      sessionId: sessionId,
      // The router's read of the chapter: the gate drops it after its
      // first frame, so opening over the game under it is safe, and one
      // read does for both.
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
      builder: (_, gate) => _answers(gate),
    );
  }

  Widget _answers(GameGate gate) {
    final l = AppLocalizations.of(context)!;
    // Never waited for: no name is "your partner".
    final partnerName = gate.watch(partnerNameProvider).valueOrNull;
    return gate.when(
      thirtySixChapterSnapshotProvider(widget.sessionId),
      data: (chapter) {
        // Any data may be the removal's re-read. This screen is its own
        // route and is never drawn again from above: the removal's gate is
        // settled after the frame that drew the data.
        if (_remove.written) settleGatesAfterFrame();
        if (chapter == null) {
          return ThirtySixStatusScreen(
            icon: Icons.search_off_rounded,
            title: l.games_thirtySix_chapterNotFound,
            actionLabel: GameText.backToGames(l),
            onAction: () => backToGames(context),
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
            l,
            chapter.chapter > 0 ? chapter.chapter : widget.chapter,
          ),
          child:
              rounds.isEmpty
                  ? GameMessage(
                    icon: Icons.forum_outlined,
                    title: l.games_thirtySix_noAnswersYet,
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
    final l = AppLocalizations.of(context)!;
    final removedText = l.games_thirtySix_answerRemoved;
    final binLabel = l.games_thirtySix_removeYourAnswer;
    final partner = GameText.partnerLabel(l, partnerName, sentenceStart: true);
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
      partnerText = removedText;
    } else if (!round.bothAnswered) {
      partnerText = l.games_thirtySix_shownOnceEach;
    } else {
      partnerText = theirs ?? l.games_thirtySix_notAnswered;
    }

    return Column(
      key: ValueKey('thirty-six-answers-round-${round.number}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.games_thirtySix_questionNumber(round.number),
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
          label: l.games_thirtySix_you,
          text:
              round.myAnswerRemoved
                  ? removedText
                  : mine ?? l.games_thirtySix_notAnswered,
          muted: round.myAnswerRemoved || mine == null,
          trailing:
              canRemove
                  ? Tooltip(
                    message: binLabel,
                    excludeFromSemantics: true,
                    child: GameRoundButton(
                      icon: Icons.delete_outline_rounded,
                      semanticLabel: l.games_thirtySix_removeYourAnswerSemantics(
                        round.number,
                      ),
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
            failureText: l.games_thirtySix_removeFailed,
          ),
        ],
      ],
    );
  }
}
