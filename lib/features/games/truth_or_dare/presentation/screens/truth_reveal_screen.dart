// lib/features/games/truth_or_dare/presentation/screens/truth_reveal_screen.dart

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The turn player's truth: the prompt, a field for the answer, and Send it.
///
/// The round stays in one place. Sending saves the answer, which closes the
/// round on the server, and then reads the round and the session again: the
/// session router above this screen shows the result in its place. Only
/// when this screen was opened as its own route does it hand back to the
/// router itself.
class TruthRevealScreen extends ConsumerStatefulWidget {
  final String sessionId;
  final String roundId;
  final int roundNumber;
  final int totalRounds;
  final String tone;
  final bool isPartnerA;
  final String partnerName;
  final String questionText;
  final bool isCustom;
  final String? customQuestionId;

  const TruthRevealScreen({
    super.key,
    required this.sessionId,
    required this.roundId,
    required this.roundNumber,
    required this.totalRounds,
    required this.tone,
    required this.isPartnerA,
    required this.partnerName,
    required this.questionText,
    required this.isCustom,
    this.customQuestionId,
  });

  @override
  ConsumerState<TruthRevealScreen> createState() => _TruthRevealScreenState();
}

class _TruthRevealScreenState extends ConsumerState<TruthRevealScreen> {
  final TextEditingController _answerController = TextEditingController();
  bool _isSubmitting = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // The truth lands. Once per prompt: a refresh of the round from above
    // keeps this state, so it does not sound again.
    ref.read(gameFeedbackProvider).fire(GameEvent.reveal);
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _submitAnswer() async {
    final answer = _answerController.text.trim();
    if (answer.isEmpty || _isSubmitting) return;

    // Read before the first await: once the answer is in, the router may
    // put the result in this screen's place, and what follows still runs.
    final container = ProviderScope.containerOf(context, listen: false);
    final ownRoute = openedAsOwnTruthOrDareRoute(context);

    // Sending something you have just said out loud deserves to be felt.
    ref.read(gameFeedbackProvider).fire(GameEvent.place);
    setState(() {
      _isSubmitting = true;
      _failed = false;
    });

    try {
      // One RPC, and it writes only this player's column. A send of an
      // answer already in (a round the old rule left open) comes back
      // `existing` and closes the round: that is a success too.
      final data = await container.read(truthOrDareSubmitAnswerProvider)(
        roundId: widget.roundId,
        answer: answer,
      );
      if (data['error'] == true) {
        throw StateError(data['code']?.toString() ?? 'unknown');
      }

      // Mark question as seen (preset only)
      if (!widget.isCustom) {
        final relationshipId = await container.read(
          currentRelationshipIdProvider.future,
        );
        if (relationshipId != null) {
          final questionId = await container.read(
            truthOrDareRoundQuestionIdProvider,
          )(widget.roundId);
          await container
              .read(truthOrDareRepositoryProvider)
              .markQuestionSeen(
                relationshipId: relationshipId,
                questionId: questionId,
                isCustom: widget.isCustom,
              );
        }
      }

      refreshTruthOrDareRound(container, widget.sessionId);
      if (mounted && ownRoute) {
        context.pushReplacementNamed(
          'truthOrDareSessionRouter',
          extra: widget.sessionId,
        );
      }
    } catch (_) {
      // Never the exception: what happened, and that the button still works.
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context, tone: widget.tone);
    final textTheme = Theme.of(context).textTheme;
    final canSubmit =
        _answerController.text.trim().isNotEmpty && !_isSubmitting;
    final partner = GameStrings.partnerLabel(widget.partnerName);
    final partnerFirst = GameStrings.partnerLabel(
      widget.partnerName,
      sentenceStart: true,
    );

    return TruthOrDareScaffold(
      roundNumber: widget.roundNumber,
      totalRounds: widget.totalRounds,
      tone: widget.tone,
      scrollable: true,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_failed) ...[
            const TruthOrDareRoundFailure(
              text: 'Your answer could not be sent. Try again.',
            ),
            const SizedBox(height: 10),
          ],
          TruthOrDarePrimaryAction(
            label: 'Send it',
            icon: Icons.send_rounded,
            busy: _isSubmitting,
            onPressed: canSubmit ? _submitAnswer : null,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TruthOrDarePromptCard(
            kind: 'truth',
            prompt: widget.questionText,
            author: widget.isCustom ? partner : null,
          ),
          const SizedBox(height: 24),
          // White: this sits on the game's red.
          Text(
            'Your answer',
            style: textTheme.titleSmall?.copyWith(
              color: GameTheme.onGround,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _AnswerField(
            controller: _answerController,
            hint: 'Say it how you would say it out loud...',
            // Rebuilds on every keystroke so the action enables the moment
            // there is something to send, rather than after a blur.
            onChanged: (_) => setState(() {}),
            palette: palette,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: GameTheme.onGround,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$partnerFirst sees this once you send it.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: GameTheme.onGround,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A line under a round's screen saying something did not work, in plain
/// words. Announced when it appears.
class TruthOrDareRoundFailure extends StatelessWidget {
  const TruthOrDareRoundFailure({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: GameTheme.onGround,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
      ),
    );
  }
}

/// The answer field: white words on the game's dark panel, whatever the
/// app's theme is doing.
///
/// The panel is a box of its own around the field rather than the field's
/// fill, so what the words are read against is one thing a test can find.
class _AnswerField extends StatelessWidget {
  const _AnswerField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.palette,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final TruthOrDarePalette palette;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.line),
      ),
      // The cursor, selection and handles in the game's white: left alone
      // they follow the app's theme, green in a light app.
      child: DefaultSelectionStyle(
        cursorColor: palette.ink,
        selectionColor: palette.ink.withValues(alpha: 0.32),
        child: TextSelectionTheme(
          data: TextSelectionThemeData(
            cursorColor: palette.ink,
            selectionColor: palette.ink.withValues(alpha: 0.32),
            selectionHandleColor: palette.ink,
          ),
          child: TextField(
            controller: controller,
            maxLines: 5,
            minLines: 3,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            cursorColor: palette.ink,
            style: textTheme.bodyLarge?.copyWith(
              color: palette.ink,
              height: 1.35,
            ),
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint,
              hintMaxLines: 3,
              hintStyle: textTheme.bodyLarge?.copyWith(
                color: palette.mutedInk,
                height: 1.35,
              ),
              counterStyle: textTheme.bodySmall?.copyWith(
                color: palette.mutedInk,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ),
    );
  }
}
