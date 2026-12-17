// lib/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_completion_screen.dart

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_completion_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/start_thirty_six.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The journey's end, on the shell's completion screen: all three chapters
/// done, who showed up, and the journey's reflection when there is one.
///
/// Play again starts a new journey (asked first) and opens its first
/// chapter in this screen's place. Nobody is scored. The win sound is the
/// completion screen's, once, as it arrives.
class ThirtySixJourneyCompletionScreen extends ConsumerStatefulWidget {
  /// The last chapter's session: the journey is read from it.
  final String sessionId;

  const ThirtySixJourneyCompletionScreen({super.key, required this.sessionId});

  @override
  ConsumerState<ThirtySixJourneyCompletionScreen> createState() =>
      _ThirtySixJourneyCompletionScreenState();
}

class _ThirtySixJourneyCompletionScreenState
    extends ConsumerState<ThirtySixJourneyCompletionScreen>
    with GameWriteGates<ThirtySixJourneyCompletionScreen> {
  /// Play again. The screen leaves once it worked.
  late final GameWriteGate _again = writeGate(rereading: () => true);

  /// Never celebrates (decision 30): Chapter 3's completion, which leads
  /// here, already did.
  final GameEndWitness _witness = GameEndWitness();

  /// The journey's reflection, once one has arrived.
  String? _reflection;

  @override
  void initState() {
    super.initState();
    _loadReflection();
  }

  /// The journey from the chapter, then its reflection; generated when
  /// none is kept (one the player hid stays hidden). Best-effort: the
  /// screen never waits for it, and a read that fails shows it without.
  Future<void> _loadReflection() async {
    final readChapter = ref.read(thirtySixChapterReaderProvider);
    final repository = ref.read(thirtySixQuestionRepositoryProvider);
    try {
      final chapter = await readChapter(widget.sessionId);
      final journeyId = chapter?.journeyId;
      if (journeyId == null || journeyId.isEmpty) return;
      final kept = await repository.getJourneyReflection(journeyId: journeyId);
      if (kept['is_hidden'] == true) return;
      var observation = kept['observation'];
      if (observation is! String || observation.trim().isEmpty) {
        final made = await repository.generateJourneyReflection(
          journeyId: journeyId,
        );
        observation = made['observation'];
      }
      if (observation is! String || observation.trim().isEmpty) return;
      if (mounted) setState(() => _reflection = observation.trim());
    } catch (error) {
      debugPrint('36 Questions: the journey reflection did not load: $error');
    }
  }

  Future<void> _playAgain() async {
    String? sessionId;
    final started = await _again.run(() async {
      sessionId = await startThirtySixJourney(
        context,
        ref,
        confirmNewJourney: true,
      );
    });
    // Failed: said in place, and the button works again. Declined: as it
    // was.
    if (!started || !mounted) return;
    context.pushReplacementNamed('thirtySixSession', extra: sessionId);
  }

  @override
  Widget build(BuildContext context) {
    // Never waited for: no name is "your partner".
    final partnerName = ref.watch(partnerNameProvider).valueOrNull;
    final l = AppLocalizations.of(context)!;
    final partner = GameText.partnerLabel(l, partnerName);
    final failure =
        _again.failed ? thirtySixStartFailureText(l, _again.error!) : null;

    return GameCompleteScreen(
      theme: thirtySixTheme,
      headline: l.games_platform_name_thirtySix,
      word: l.games_thirtySix_completeWord.toUpperCase(),
      names: [l.games_thirtySix_you, partner],
      onPlayAgain: _playAgain,
      busy: _again.quiet,
      onBackToGames: () => backToGames(context),
      witness: _witness,
      summary: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.games_thirtySix_journeySummary,
            textAlign: TextAlign.center,
            style: thirtySixSummaryStyle,
          ),
          const SizedBox(height: 4),
          Text(
            l.games_thirtySix_journeyShowedUp(partner),
            textAlign: TextAlign.center,
            style: thirtySixSummaryStyle,
          ),
          if (_reflection != null) ...[
            const SizedBox(height: 24),
            ThirtySixReflectionTile(
              label: l.games_thirtySix_journeyReflection,
              text: _reflection!,
            ),
          ],
          if (failure != null) ...[
            const SizedBox(height: 16),
            GameFailureLine(text: failure),
          ],
        ],
      ),
    );
  }
}
