// lib/features/games/truth_or_dare/presentation/screens/dare_reveal_screen.dart

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_reveal_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The turn player's dare: the prompt, Done -- I did it, and the one swap
/// a game for a truth instead.
///
/// The round stays in one place. Done saves the dare as done, a swap turns
/// the round into a truth, and either way the screen reads the round and
/// the session again: the session router above it shows the result, or the
/// truth, in its place. Only when this screen was opened as its own route
/// does it hand back to the router itself.
class DareRevealScreen extends ConsumerStatefulWidget {
  final String sessionId;
  final String roundId;
  final int roundNumber;
  final int totalRounds;
  final String tone;
  final bool isPartnerA;
  final String partnerName;
  final String dareText;
  final bool isCustom;
  final String? customQuestionId;

  const DareRevealScreen({
    super.key,
    required this.sessionId,
    required this.roundId,
    required this.roundNumber,
    required this.totalRounds,
    required this.tone,
    required this.isPartnerA,
    required this.partnerName,
    required this.dareText,
    required this.isCustom,
    this.customQuestionId,
  });

  @override
  ConsumerState<DareRevealScreen> createState() => _DareRevealScreenState();
}

class _DareRevealScreenState extends ConsumerState<DareRevealScreen> {
  /// Null until the session has said: the swap is not offered for a tap
  /// before it is known to be there, so it cannot be used twice.
  bool? _isSkipUsed;
  bool _isLoading = false;
  bool _isSwapping = false;

  /// A write went in: the dare done, or the swap made. Until the router has
  /// read the round again and shown what is next, nothing here can be
  /// tapped -- after a swap the round is a truth, and Done would close it
  /// unanswered.
  bool _settled = false;

  bool get _quiet => _isLoading || _settled;

  /// What did not work last, in plain words; null when nothing failed.
  String? _failure;

  @override
  void initState() {
    super.initState();
    // The dare lands. Once per prompt: a refresh of the round from above
    // keeps this state, so it does not sound again.
    ref.read(gameFeedbackProvider).fire(GameEvent.reveal);
    _checkSkipStatus();
  }

  @override
  void didUpdateWidget(DareRevealScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Drawn again from above once the round has been read again, and still
    // this screen: the round did not move on, so it is the player's again.
    if (_settled &&
        !truthOrDareRoundRereading(
          ProviderScope.containerOf(context, listen: false),
          widget.sessionId,
        )) {
      _settled = false;
    }
  }

  Future<void> _checkSkipStatus() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    int skipsUsed;
    try {
      skipsUsed = await ref.read(truthOrDareSkipsUsedProvider)(
        sessionId: widget.sessionId,
        isPartnerA: widget.isPartnerA,
      );
    } catch (_) {
      // As before a read that failed: the swap stays offered.
      skipsUsed = 0;
    }

    if (mounted) {
      setState(() {
        _isSkipUsed = skipsUsed >= 1;
      });
    }
  }

  Future<void> _useSkip() async {
    if (_isSkipUsed != false || _quiet) return;

    final container = ProviderScope.containerOf(context, listen: false);
    final ownRoute = openedAsOwnTruthOrDareRoute(context);

    ref.read(gameFeedbackProvider).fire(GameEvent.tap);
    setState(() {
      _isLoading = true;
      _isSwapping = true;
      _failure = null;
    });

    try {
      // Use skip (atomic increment)
      final repository = container.read(truthOrDareRepositoryProvider);
      final taken = await repository.useSkip(
        widget.sessionId,
        container.read(currentUserIdProvider)!,
        widget.isPartnerA,
      );
      if (!taken) {
        // Refused: the swap was used already (the read of it failed, so it
        // was offered without knowing). Nothing is written; the dare stays,
        // and the swap is said to be used rather than to have failed.
        if (mounted) {
          setState(() {
            _isLoading = false;
            _isSwapping = false;
            _isSkipUsed = true;
          });
        }
        return;
      }

      // Get a new Truth question (same tone). The draw is cached by tone,
      // kind and session, so it is dropped first: a cached truth would be
      // one already played this game.
      final draw = (
        tone: widget.tone,
        questionType: 'truth',
        sessionId: widget.sessionId,
      );
      container.invalidate(selectQuestionForRoundProvider(draw));
      final questionData = await container.read(
        selectQuestionForRoundProvider(draw).future,
      );

      if (mounted) setState(() => _isSkipUsed = true);

      // The catalogue dare this replaces, kept beside the truth so the
      // game's later draws keep it out. Best-effort: without it the swap
      // still goes through.
      String? swappedFrom;
      if (!widget.isCustom) {
        try {
          swappedFrom = await container.read(
            truthOrDareRoundQuestionIdProvider,
          )(widget.roundId);
        } catch (_) {
          swappedFrom = null;
        }
      }

      // Update the round with the new question
      await container.read(truthOrDareSwapRoundProvider)(
        roundId: widget.roundId,
        // The prompt's columns as a new round is saved with them: a
        // partner's own prompt names no question id.
        values: {
          'chosen_type': 'truth',
          'is_skip': true,
          'skip_replaced_type': 'dare',
          ...truthOrDarePromptColumns(
            questionData,
            swappedFromQuestionId: swappedFrom,
          ),
        },
      );

      // Mark skip used in session
      // Note: The skip count is already incremented via useSkip()
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isSwapping = false;
          // Spent before it failed (the count goes up before the round
          // changes): there is no second try to offer.
          _failure =
              _isSkipUsed == true
                  ? 'The swap did not go through.'
                  : 'The swap did not work. Try again.';
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
        _isSwapping = false;
        _settled = true;
      });
    }
    // The router above shows the truth for this round in this screen's
    // place.
    refreshTruthOrDareRound(container, widget.sessionId);
    if (mounted && ownRoute) {
      context.pushReplacementNamed(
        'truthOrDareSessionRouter',
        extra: widget.sessionId,
      );
    }
  }

  Future<void> _completeDare() async {
    if (_quiet) return;

    final container = ProviderScope.containerOf(context, listen: false);
    final ownRoute = openedAsOwnTruthOrDareRoute(context);

    ref.read(gameFeedbackProvider).fire(GameEvent.place);
    setState(() {
      _isLoading = true;
      _failure = null;
    });

    try {
      // One RPC, writing only this player's column. The RPC derives the
      // column from auth.uid() and marks the round complete itself.
      final data = await container.read(truthOrDareSubmitAnswerProvider)(
        roundId: widget.roundId,
        answer: 'completed',
      );
      if (data['error'] == true) {
        throw StateError(data['code']?.toString() ?? 'unknown');
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _failure = 'That could not be saved. Try again.';
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
        _settled = true;
      });
    }
    refreshTruthOrDareRound(container, widget.sessionId);
    if (mounted && ownRoute) {
      context.pushReplacementNamed(
        'truthOrDareSessionRouter',
        extra: widget.sessionId,
      );
    }
    await markTruthOrDarePromptSeen(
      container,
      roundId: widget.roundId,
      isCustom: widget.isCustom,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context, tone: widget.tone);
    final textTheme = Theme.of(context).textTheme;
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
          if (_failure != null) ...[
            TruthOrDareRoundFailure(text: _failure!),
            const SizedBox(height: 10),
          ],
          TruthOrDarePrimaryAction(
            label: 'Done — I did it',
            icon: Icons.check_circle_outline_rounded,
            busy: (_isLoading && !_isSwapping) || _settled,
            onPressed: _quiet ? null : _completeDare,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TruthOrDarePromptCard(
            kind: 'dare',
            prompt: widget.dareText,
            author: widget.isCustom ? partner : null,
          ),
          const SizedBox(height: 16),
          // White: this sits on the game's red.
          Row(
            children: [
              const Icon(
                Icons.visibility_outlined,
                size: 16,
                color: GameTheme.onGround,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$partnerFirst will see which dare you got.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: GameTheme.onGround,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Skipping is a first-class action, not a hidden escape hatch.
          // A dare you do not want to do must always have a way out that
          // costs nothing socially -- so it is a visible, plainly worded
          // button rather than something to hunt for.
          // Neither until the session has said which: a button that cannot
          // yet be tapped would look as live as one that can.
          if (_isSkipUsed == false)
            GameSecondaryButton(
              label: _isSwapping ? 'Swapping…' : 'Swap this for a truth',
              onTap: _quiet ? null : _useSkip,
            )
          else if (_isSkipUsed == true)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: palette.panel,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: palette.line),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: palette.mutedInk,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'You have used your swap for this game.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.mutedInk,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
