// lib/features/games/truth_or_dare/presentation/screens/partner_watching_screen.dart

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The other player's round, watched: whose turn it is, the prompt they
/// got, and the waiting mark.
///
/// The screen follows the round row itself. When the round completes it
/// reads the round and the session again, and the session router above it
/// shows the result in its place: the watcher never leaves the game.
class PartnerWatchingScreen extends ConsumerStatefulWidget {
  final String sessionId;
  final String roundId;
  final int roundNumber;
  final int totalRounds;
  final String tone;
  final bool isPartnerA;
  final String partnerName;
  final String questionType; // 'truth' or 'dare'
  final String content;
  final bool hasAnswered;

  const PartnerWatchingScreen({
    super.key,
    required this.sessionId,
    required this.roundId,
    required this.roundNumber,
    required this.totalRounds,
    required this.tone,
    required this.isPartnerA,
    required this.partnerName,
    required this.questionType,
    required this.content,
    required this.hasAnswered,
  });

  @override
  ConsumerState<PartnerWatchingScreen> createState() =>
      _PartnerWatchingScreenState();
}

class _PartnerWatchingScreenState extends ConsumerState<PartnerWatchingScreen> {
  /// The round row changed: when it says the round is done, the router
  /// above is told to read it again. Every such change, not only the
  /// first: a read that came back before the row had settled is simply
  /// made again.
  void _onRoundChanged(Map<String, dynamic> row) {
    final bothAnswered = row['both_answered'] as bool? ?? false;
    if (!bothAnswered || !mounted) return;
    refreshTruthOrDareRound(
      ProviderScope.containerOf(context, listen: false),
      widget.sessionId,
    );
  }

  /// Leaves a wait that may last hours.
  ///
  /// Confirmed rather than immediate: the player is mid-game, and a
  /// mis-tap on a close button should not drop them out of it. Mirrors
  /// This or That's waiting screen, which already did this correctly.
  void _confirmExit() {
    // Taken now: the partner may answer while the dialog is open, and this
    // wait be replaced behind it. The route's own context outlives this
    // screen; the screen's, while it is there.
    final routeContext = ModalRoute.of(context)?.subtreeContext;
    showDialog<void>(
      context: context,
      // In the game's dark theme: this context is above the backdrop, so
      // the dialog would otherwise be light in a light app.
      builder:
          (dialogContext) => truthOrDareDarkTheme(
            dialogContext,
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
                    final from = mounted ? context : routeContext;
                    if (from != null) leaveGameScreen(from);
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
    // A change of the row, and nothing else: an error on the stream (a
    // dropped realtime link) is let be -- the router's own live update
    // still covers the round -- and an error carries the last row with it,
    // which has been acted on already.
    ref.listen(
      truthOrDareRoundStreamProvider(widget.roundId),
      (_, next) {
        if (next case AsyncData(:final value)) _onRoundChanged(value);
      },
      onError: (_, __) {},
    );

    final textTheme = Theme.of(context).textTheme;
    final isDare = widget.questionType == 'dare';
    final partnerFirst = GameStrings.partnerLabel(
      widget.partnerName,
      sentenceStart: true,
    );

    return TruthOrDareScaffold(
      roundNumber: widget.roundNumber,
      totalRounds: widget.totalRounds,
      tone: widget.tone,
      scrollable: true,
      // A wait on a partner has no timeout, so there must always be a way
      // out that is not the system back gesture. Losing this was caught
      // by waiting_screens_exit_test, which exists for exactly that. The
      // shell's Back asks first.
      onBack: _confirmExit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // White: this sits on the game's red, where only white reads.
          Text(
            "$partnerFirst's turn",
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              color: GameTheme.onGround,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          TruthOrDarePromptCard(
            kind: widget.questionType,
            prompt: widget.content,
          ),
          const SizedBox(height: 28),
          // White, as the router's own waiting screens: an accent here would
          // be the one colour on the ground that is not the card's.
          const Center(
            child: TruthOrDareWaitingMark(color: GameTheme.onGround),
          ),
          const SizedBox(height: 14),
          Text(
            isDare
                ? '$partnerFirst is doing it.'
                : '$partnerFirst is thinking.',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(
              color: GameTheme.onGround,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            // No countdown and no nudge: this is a person, not a loader,
            // and pressure is the opposite of what this game is for.
            'No rush. You will see it here when they are done.',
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
