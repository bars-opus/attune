import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The gear's Leave row while a chapter is in play, and the question's own
/// button: what leaving does in 36 Questions.
const String thirtySixEndJourneyLabel = 'End journey';

/// What End journey's question says: what it ends, for you and the
/// partner. With a chapter in play, that chapter ends with the journey;
/// between chapters there is none to name.
String thirtySixEndJourneyMessage(
  String? partnerName, {
  required bool chapterInPlay,
}) {
  final partner = GameStrings.partnerLabel(partnerName);
  return chapterInPlay
      ? 'The journey ends for you and $partner, and the chapter in play '
          'with it. A new journey starts again from Chapter 1.'
      : 'The journey ends for you and $partner. A new journey starts again '
          'from Chapter 1.';
}

/// Leave game, for 36 Questions: asks once through [gate] ("End this
/// journey?", Keep going / End journey, in the game's dark theme), and ends
/// the journey once.
///
/// Ended: nothing typed for the chapters in [inPlay] (their session ids) is
/// kept, and the landing page reads where the couple stands again. The
/// caller then goes back, or reads its screen again. Failed: says so in a
/// SnackBar and reads nothing again.
///
/// [context] is the screen's own (the router's, never a screen's under the
/// sheet); [container] is read from it before this is called.
Future<GameLeaveResult> endThirtySixJourney(
  BuildContext context,
  GameLeaveGate gate, {
  required ProviderContainer container,
  required String journeyId,
  required String? partnerName,
  required Iterable<String> inPlay,
}) async {
  final sessions = inPlay.toList();
  final result = await gate.run(
    context,
    theme: thirtySixTheme,
    title: 'End this journey?',
    message: thirtySixEndJourneyMessage(
      partnerName,
      chapterInPlay: sessions.isNotEmpty,
    ),
    stayLabel: 'Keep going',
    leaveLabel: thirtySixEndJourneyLabel,
    end:
        () => container
            .read(thirtySixQuestionRepositoryProvider)
            .abandonJourney(journeyId: journeyId),
  );
  switch (result) {
    case GameLeaveResult.stayed:
      break;
    case GameLeaveResult.failed:
      // Nothing is read again: the screen stays as it is.
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(const SnackBar(content: Text(GameStrings.notThrough)));
      }
    case GameLeaveResult.left:
      for (final sessionId in sessions) {
        container.read(thirtySixAnswerDraftProvider(sessionId).notifier).state =
            null;
      }
      container.invalidate(thirtySixStandingProvider);
  }
  return result;
}
