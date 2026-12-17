import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_chapter.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';

/// No relationship is active: there is no couple to play with.
class ThirtySixNeedsRelationship implements Exception {
  const ThirtySixNeedsRelationship();
}

/// The journey in progress has every chapter done (only old rows: the
/// server closes a journey with its third chapter): there is no chapter to
/// start, and trying again cannot change that.
class ThirtySixNoChapterLeft implements Exception {
  const ThirtySixNoChapterLeft();
}

/// Sending the invitation to a chapter failed; [cause] is what it threw.
class ThirtySixInvitationNotSent implements Exception {
  const ThirtySixInvitationNotSent(this.cause);

  final Object cause;

  @override
  String toString() => 'ThirtySixInvitationNotSent: $cause';
}

/// What a start that failed says, in plain words: 'Games unlock only for an
/// active relationship.' for [ThirtySixNeedsRelationship]; 'This journey
/// has no chapter left to start.' for [ThirtySixNoChapterLeft] (nothing to
/// retry); 'The invitation could not be sent. Try again.' only for
/// [ThirtySixInvitationNotSent]; otherwise -- a read of where the couple
/// stands or of the relationship that failed, a journey not made -- nothing
/// was sent: GameText.notThrough.
String thirtySixStartFailureText(AppLocalizations l, Object error) {
  if (error is ThirtySixNeedsRelationship) {
    return l.games_thirtySix_startNeedsRelationship;
  }
  if (error is ThirtySixNoChapterLeft) {
    return l.games_thirtySix_startNoChapterLeft;
  }
  if (error is ThirtySixInvitationNotSent) {
    return l.games_thirtySix_startInvitationNotSent;
  }
  return GameText.notThrough(l);
}

/// Starts a journey and invites the partner to Chapter 1. Returns the
/// chapter session's id.
///
/// Reads where the couple stands again first, and never makes a second
/// journey: with a chapter in play it returns that chapter's id and writes
/// nothing; with a journey between chapters it is inviteToThirtySixChapter
/// for its next one. [confirmNewJourney] asks before a new journey is made.
///
/// Shows no message of its own; the caller says a failure where its
/// failures go. Throws GameWriteDeclined when the player said no,
/// ThirtySixNeedsRelationship when no relationship is active,
/// ThirtySixNoChapterLeft when the journey has no chapter left,
/// ThirtySixInvitationNotSent when sending the invitation failed, and
/// whatever a read or another write threw.
///
/// Called inside a write gate's run, so the question is asked inside the
/// write and two taps ask once.
Future<String> startThirtySixJourney(
  BuildContext context,
  WidgetRef ref, {
  required bool confirmNewJourney,
}) async {
  // Read before the first await: the caller's screen may be gone by the
  // time the server answers. Never waited for: no name is "your partner".
  final container = ProviderScope.containerOf(context, listen: false);
  final partnerName = ref.read(partnerNameProvider).valueOrNull;

  final relationshipId = await _relationshipOf(container);
  // Read again, never the landing page's: the partner may have started a
  // chapter, or a journey, since it was drawn.
  final standing = await container.refresh(thirtySixStandingProvider.future);

  // A chapter the chapter list says is in play and its own read says has
  // ended is not in play (as the landing page reads it).
  final open = standing.open;
  final ended = open?.status == 'completed' || open?.status == 'abandoned';
  final playing = standing.openSessionId;
  if (playing != null && !ended) return playing;

  final journey = standing.journey;
  if (journey != null) {
    // Every chapter done and the journey still open: only old rows (the
    // server closes a journey with its third chapter). There is no next
    // chapter to ask about.
    if (journey.nextChapter > thirtySixChapters.length) {
      throw const ThirtySixNoChapterLeft();
    }
    // No screen left to ask from: nothing is sent.
    if (!context.mounted) throw const GameWriteDeclined();
    return _invite(
      context,
      container,
      partnerName,
      journeyId: journey.id,
      chapter: journey.nextChapter,
    );
  }

  // Asked for by the caller, or the last journey was finished: a caller
  // whose own read failed cannot have known, and this read does.
  if (confirmNewJourney || standing.lastJourney?.isCompleted == true) {
    if (!context.mounted) throw const GameWriteDeclined();
    final l = AppLocalizations.of(context)!;
    final partner = GameText.partnerLabel(l, partnerName);
    final yes = await _ask(
      context,
      title: l.games_thirtySix_startNewJourneyTitle,
      message: l.games_thirtySix_startNewJourneyBody(
        partner,
        GameText.partnerLabel(l, partnerName, sentenceStart: true),
      ),
      yes: l.games_thirtySix_startYes,
    );
    if (!yes) throw const GameWriteDeclined();
  }
  // Subscriptions phase 3: a new journey needs Couples. A journey already
  // under way, and its chapters, stay open (above).
  if (!context.mounted) throw const GameWriteDeclined();
  if (!await ensurePremiumIn(context, container, PremiumNeed.couples)) {
    throw const GameWriteDeclined();
  }
  final made = await container
      .read(thirtySixQuestionRepositoryProvider)
      .createJourney(relationshipId: relationshipId);
  // Made: where the couple stands has moved on, whether or not the
  // invitation goes out. Dropped now, so the landing page and the next
  // start see the journey.
  container.invalidate(thirtySixStandingProvider);
  // Confirmed already, or not to be asked: Chapter 1 follows without a
  // second question.
  return _send(container, journeyId: made.id, chapter: 1);
}

/// Asks, then invites the partner to [chapter]. Returns the session's id.
/// Throws as [startThirtySixJourney] does.
Future<String> inviteToThirtySixChapter(
  BuildContext context,
  WidgetRef ref, {
  required String journeyId,
  required int chapter,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final partnerName = ref.read(partnerNameProvider).valueOrNull;
  await _relationshipOf(container);
  if (!context.mounted) throw const GameWriteDeclined();
  return _invite(
    context,
    container,
    partnerName,
    journeyId: journeyId,
    chapter: chapter,
  );
}

/// The active relationship's id. A read that fails is dropped before it is
/// thrown: kept, error and all, for the rest of the app run, every later
/// tap would fail the same way.
Future<String> _relationshipOf(ProviderContainer container) async {
  final String? relationshipId;
  try {
    relationshipId = await container.read(currentRelationshipIdProvider.future);
  } catch (_) {
    container.invalidate(currentRelationshipIdProvider);
    rethrow;
  }
  if (relationshipId == null) throw const ThirtySixNeedsRelationship();
  return relationshipId;
}

/// Asks, then sends the invitation to [chapter].
Future<String> _invite(
  BuildContext context,
  ProviderContainer container,
  String? partnerName, {
  required String journeyId,
  required int chapter,
}) async {
  final l = AppLocalizations.of(context)!;
  final yes = await _ask(
    context,
    title: l.games_thirtySix_inviteTitle(
      GameText.partnerLabel(l, partnerName),
      chapter,
    ),
    message: l.games_thirtySix_inviteBody(
      thirtySixChapterTitle(l, chapter),
      thirtySixQuestionsPerChapter,
    ),
    yes: l.games_thirtySix_sendInvitation,
  );
  if (!yes) throw const GameWriteDeclined();
  return _send(container, journeyId: journeyId, chapter: chapter);
}

/// The invitation, through inviteToChapterProvider. It is kept by journey
/// and chapter for the whole app run: dropped first, so a second journey,
/// or a try after one that failed, asks the server instead of replaying
/// the first answer. Where the couple stands is dropped once it has gone.
Future<String> _send(
  ProviderContainer container, {
  required String journeyId,
  required int chapter,
}) async {
  final request = (journeyId: journeyId, chapter: chapter);
  container.invalidate(inviteToChapterProvider(request));
  final ThirtySixQuestionChapter sent;
  try {
    sent = await container.read(inviteToChapterProvider(request).future);
  } catch (error, stack) {
    // Told apart from a read that failed: this one, and only this one,
    // says the invitation could not be sent.
    Error.throwWithStackTrace(ThirtySixInvitationNotSent(error), stack);
  }
  container.invalidate(thirtySixStandingProvider);
  return sent.sessionId;
}

/// A question with Not now and [yes]. False when the player said no, or
/// there is no screen left to ask from.
///
/// Opened from above the game's backdrop: in the game's dark theme, or it
/// would be light in a light app.
Future<bool> _ask(
  BuildContext context, {
  required String title,
  required String message,
  required String yes,
}) async {
  if (!context.mounted) return false;
  final notNow = AppLocalizations.of(context)!.games_thirtySix_notNow;
  final answer = await showDialog<bool>(
    context: context,
    builder:
        (dialogContext) => gameDarkTheme(
          dialogContext,
          thirtySixTheme,
          child: AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(notNow),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(yes),
              ),
            ],
          ),
        ),
  );
  return answer == true;
}
