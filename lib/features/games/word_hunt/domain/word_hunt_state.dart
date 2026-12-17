import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:flutter/foundation.dart';

/// A hunt as the app shows it, decided from the server's payload alone.
///
/// Pure: nothing here reads an account id, a provider or the phone's wall
/// clock. Who sent the invitation is read from the payload (`partner_id` is
/// worked out by the server from whoever asked), and the clock from the
/// server's own pair of timestamps plus the time since the reply landed.

/// Every number Word Hunt waits or counts by.
abstract final class WordHuntTiming {
  /// Only when the payload carries no deadline.
  static const Duration attemptLimit = Duration(minutes: 10);

  /// From here the clock counts down.
  static const Duration lastMinute = Duration(seconds: 60);

  /// A miss stays grey this long: a state, never through GameMotion.of.
  static const Duration missShown = Duration(milliseconds: 700);

  /// A find is held this long: a movement, through GameMotion.of.
  static const Duration foundBeat = Duration(milliseconds: 900);

  /// No guess is sent sooner than this after the last reply (the server's
  /// limiter is 300 ms).
  static const Duration guessSpacing = Duration(milliseconds: 350);

  /// A guess the limiter refused is sent again at most this often.
  static const int limiterResends = 2;

  /// At zero, the hunt is read again this often while it is still the step.
  static const Duration overRetry = Duration(seconds: 5);

  /// The wait asks again this often.
  static const Duration waitPoll = Duration(seconds: 30);

  /// Two finds closer than this are "within a second of each other".
  static const int tieMs = 1000;

  /// How many finished hunts Past games lists.
  static const int pastHunts = 20;
}

/// One reply of the server about a hunt, and when it landed.
@immutable
class WordHuntReading {
  const WordHuntReading({required this.session, required this.sinceArrival});

  /// Null: no such hunt for this player (NOT_FOUND or FORBIDDEN).
  final WordHuntSession? session;

  /// Time since this reply landed on the phone: a clock started then.
  final Duration Function() sinceArrival;
}

/// Where the couple stands, for the landing page: one read.
@immutable
class WordHuntStanding {
  const WordHuntStanding({
    this.relationshipId,
    this.partnerId,
    this.open,
    this.lastFinishedId,
  });

  /// Null: no couple (nobody signed in, no active relationship).
  final String? relationshipId;
  final String? partnerId;

  /// The couple's invited or active hunt, as get_active_word_hunt_session
  /// read it. It may read over (that read expires stale hunts on its way).
  final WordHuntReading? open;

  /// The newest completed hunt's session.
  final String? lastFinishedId;
}

/// One finished hunt, for Past games.
@immutable
class WordHuntPastHunt {
  const WordHuntPastHunt({required this.sessionId, required this.completedAt});

  final String sessionId;

  /// UTC.
  final DateTime completedAt;
}

/// Which screen a hunt is, for whoever is signed in.
enum WordHuntStepKind {
  notFound,
  invitationSent,
  invitation,
  endedUnplayed,
  start,
  notSetUp,
  hunt,
  waiting,
  result,
}

/// The step, from the payload alone: the first row of the plan's table
/// that matches, top to bottom.
WordHuntStepKind wordHuntStepFor(WordHuntSession? session) {
  if (session == null) return WordHuntStepKind.notFound;
  if (session.isInvited) {
    // partner_id is the viewer's partner, worked out by the server from
    // whoever asked: the viewer sent it when the initiator is not them.
    return session.initiatorId != session.partnerId
        ? WordHuntStepKind.invitationSent
        : WordHuntStepKind.invitation;
  }
  if (session.bothTerminal &&
      session.status == 'abandoned' &&
      !session.hasStarted &&
      session.partnerStatus == WordHuntStatus.didNotPlay) {
    return WordHuntStepKind.endedUnplayed;
  }
  if (session.bothTerminal) return WordHuntStepKind.result;
  if (!session.isActive) return WordHuntStepKind.notFound;
  // A hunt with no puzzle: word_length is null before Start (read as 0).
  if (!session.hasStarted && session.wordLength <= 0) {
    return WordHuntStepKind.notSetUp;
  }
  if (!session.hasStarted) return WordHuntStepKind.start;
  if (session.myStatus.isTerminal) return WordHuntStepKind.waiting;
  if (session.grid == null || session.word == null) {
    return WordHuntStepKind.notSetUp;
  }
  return WordHuntStepKind.hunt;
}

/// The viewer's outcome: didNotPlay when they never started (the payload
/// then carries no my_status, which the model reads as inProgress).
WordHuntStatus wordHuntMyOutcome(WordHuntSession session) =>
    session.hasStarted ? session.myStatus : WordHuntStatus.didNotPlay;

/// partnerStatus, or didNotPlay when it is withheld on a finished hunt.
/// On a hunt not yet finished it is withheld by design: inProgress. Label
/// the partner (wordHuntOutcomeLabel) only once both attempts are over.
WordHuntStatus wordHuntPartnerOutcome(WordHuntSession session) =>
    session.partnerStatus ??
    (session.bothTerminal
        ? WordHuntStatus.didNotPlay
        : WordHuntStatus.inProgress);

/// The landing page's state for [standing]; [partnerName] names the
/// partner in the button and the caption ("your partner" when null).
///
/// `loading` is not decided here: the controller knows whether a read is
/// in flight. A failed read is the controller's `fresh`.
GameLandingState wordHuntLandingState(
  WordHuntStanding standing, {
  String? partnerName,
}) {
  if (standing.relationshipId == null) {
    return GameLandingState(
      status: GameLandingStatus.fresh,
      partnerName: partnerName,
    );
  }
  final open = standing.open?.session;
  // An open hunt that reads over or both-terminal counts as no open hunt.
  // (Its step is then notFound, endedUnplayed or result, which fall through.)
  if (open != null) {
    GameLandingState opened(
      GameLandingStatus status,
      String Function(AppLocalizations) caption,
    ) => GameLandingState(
      status: status,
      sessionId: open.sessionId,
      partnerName: partnerName,
      captionOf: caption,
    );
    switch (wordHuntStepFor(open)) {
      case WordHuntStepKind.invitation:
        return opened(
          GameLandingStatus.invited,
          (l) => WordHuntStrings.captionInvited(l, partnerName),
        );
      case WordHuntStepKind.invitationSent:
        return opened(
          GameLandingStatus.waiting,
          WordHuntStrings.captionInvitationSent,
        );
      case WordHuntStepKind.start:
      case WordHuntStepKind.notSetUp:
        return opened(
          GameLandingStatus.yourTurn,
          WordHuntStrings.captionStart,
        );
      case WordHuntStepKind.hunt:
        return opened(
          GameLandingStatus.yourTurn,
          WordHuntStrings.captionHunting,
        );
      case WordHuntStepKind.waiting:
        return opened(
          GameLandingStatus.waiting,
          open.myStatus.foundIt
              ? WordHuntStrings.captionFound
              : WordHuntStrings.captionNotFound,
        );
      case WordHuntStepKind.notFound:
      case WordHuntStepKind.endedUnplayed:
      case WordHuntStepKind.result:
        break;
    }
  }
  final finished = standing.lastFinishedId;
  if (finished != null) {
    return GameLandingState(
      status: GameLandingStatus.finished,
      sessionId: finished,
      partnerName: partnerName,
    );
  }
  return GameLandingState(
    status: GameLandingStatus.fresh,
    partnerName: partnerName,
  );
}

/// The result's headline. Never ranks; never "both".
String wordHuntHeadline(
  AppLocalizations l,
  WordHuntSession session, {
  String? partnerName,
}) {
  final mine = wordHuntMyOutcome(session).foundIt;
  final theirs = wordHuntPartnerOutcome(session).foundIt;
  if (mine && theirs) return WordHuntStrings.headlineTogether(l, partnerName);
  if (mine) return WordHuntStrings.headlineYou(l);
  if (theirs) return WordHuntStrings.headlinePartner(l, partnerName);
  return WordHuntStrings.headlineNobody(l);
}

/// A result panel's line: the time of a find; "Did not find it" for a
/// surrender or a timeout (the two read the same everywhere); "Did not
/// play" for no attempt.
///
/// The server never sends a find without its time
/// (word_hunt_attempts_status_shape): one would read 0.0s. Never for an
/// attempt still in progress (asserted): label the partner only once both
/// attempts are over -- before that their outcome is withheld, and
/// "Did not find it" would print a result for someone still hunting.
String wordHuntOutcomeLabel(
  AppLocalizations l,
  WordHuntStatus outcome,
  int? elapsedMs,
) {
  assert(
    outcome != WordHuntStatus.inProgress,
    'An attempt in progress has no outcome to label.',
  );
  return switch (outcome) {
    WordHuntStatus.found => wordHuntTimeLabel(elapsedMs ?? 0),
    WordHuntStatus.didNotPlay => WordHuntStrings.didNotPlay(l),
    WordHuntStatus.gaveUp ||
    WordHuntStatus.timedOut ||
    WordHuntStatus.inProgress => WordHuntStrings.didNotFindIt(l),
  };
}

/// Each found it, and their two times differ by less than a second.
bool wordHuntWithinASecond(WordHuntSession session) {
  if (!wordHuntMyOutcome(session).foundIt ||
      !wordHuntPartnerOutcome(session).foundIt) {
    return false;
  }
  final mine = session.myElapsedMs;
  final theirs = session.partnerElapsedMs;
  if (mine == null || theirs == null) return false;
  return (mine - theirs).abs() < WordHuntTiming.tieMs;
}

/// Under a minute, tenths, never rounded up (`59999` -> `59.9s`); from a
/// minute, `1m 00s`, `5m 24s`.
String wordHuntTimeLabel(int ms) {
  final clamped = ms < 0 ? 0 : ms;
  if (clamped < 60000) {
    return '${clamped ~/ 1000}.${(clamped % 1000) ~/ 100}s';
  }
  final seconds = clamped ~/ 1000;
  final minutes = seconds ~/ 60;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return '${minutes}m ${rest}s';
}

/// The attempt's clock is running: started and not over.
bool _clockRuns(WordHuntSession session) =>
    session.myStartedAt != null && !session.myStatus.isTerminal;

/// (serverObservedAt - myStartedAt, never negative) + sinceArrival. Null
/// before Start and once the attempt is over.
///
/// Never the phone's wall clock against a server timestamp: a phone whose
/// clock is wrong, or which changes time zone mid-hunt, must not move it.
Duration? wordHuntElapsed(WordHuntSession session, Duration sinceArrival) {
  if (!_clockRuns(session)) return null;
  var seeded = session.serverObservedAt.difference(session.myStartedAt!);
  if (seeded.isNegative) seeded = Duration.zero;
  return seeded + sinceArrival;
}

/// (myDeadlineAt, or myStartedAt + attemptLimit) - serverObservedAt -
/// sinceArrival, never negative. Null where wordHuntElapsed is.
Duration? wordHuntRemaining(WordHuntSession session, Duration sinceArrival) {
  if (!_clockRuns(session)) return null;
  final deadline =
      session.myDeadlineAt ??
      session.myStartedAt!.add(WordHuntTiming.attemptLimit);
  final left = deadline.difference(session.serverObservedAt) - sinceArrival;
  return left.isNegative ? Duration.zero : left;
}

/// `m:ss` of whole seconds; [roundUp] for a count down, so it shows 0:00
/// only at zero.
String _clock(Duration duration, {bool roundUp = false}) {
  var seconds = duration.inSeconds;
  if (roundUp && duration > Duration(seconds: seconds)) seconds++;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return '${seconds ~/ 60}:$rest';
}

/// Whether the clock reads over: the time is up. Needs no words, so it can
/// be asked before a screen has a context.
bool wordHuntClockOver(WordHuntSession session, Duration sinceArrival) =>
    wordHuntRemaining(session, sinceArrival) == Duration.zero &&
    wordHuntElapsed(session, sinceArrival) != null;

/// What the clock shows: Time and the elapsed m:ss; in the last minute,
/// Time left and the remaining m:ss; over at zero. Null where there is no
/// clock.
({String caption, String label, bool over})? wordHuntClockFace(
  AppLocalizations l,
  WordHuntSession session,
  Duration sinceArrival,
) {
  final elapsed = wordHuntElapsed(session, sinceArrival);
  final remaining = wordHuntRemaining(session, sinceArrival);
  if (elapsed == null || remaining == null) return null;
  if (remaining > WordHuntTiming.lastMinute) {
    return (
      caption: WordHuntStrings.time(l),
      label: _clock(elapsed),
      over: false,
    );
  }
  return (
    caption: WordHuntStrings.timeLeft(l),
    label: _clock(remaining, roundUp: true),
    over: remaining == Duration.zero,
  );
}

/// [reply] would walk the hunt backwards from [current]: an attempt over
/// that it shows running, a hunt both-terminal or over that it shows open.
bool wordHuntReplyIsBehind(WordHuntSession current, WordHuntSession reply) {
  if (current.myStatus.isTerminal && !reply.myStatus.isTerminal) return true;
  if (current.bothTerminal && !reply.bothTerminal) return true;
  if (current.isOver && !reply.isOver) return true;
  return false;
}

const Set<String> _news = {
  'GAME_IN_PROGRESS',
  'SESSION_EXPIRED',
  'GAME_OVER',
  'NOT_STARTED',
  'NOT_FOUND',
  'FORBIDDEN',
};

/// The server says the hunt is not where the screen thinks it is: the write
/// counts as landed with no reply, and the hunt is read again.
bool wordHuntRefusalIsNews(String code) => _news.contains(code);
