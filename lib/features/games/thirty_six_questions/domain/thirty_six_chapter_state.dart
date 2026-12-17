import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_chapter.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_journey.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';

/// The questions in a chapter: each session is made with twelve rounds.
const int thirtySixQuestionsPerChapter = 12;

/// One round of a chapter as the signed-in player may see it.
///
/// The partner's answer is only ever here once the round is revealed: the
/// server shows a partner's answer row to the other player only once both
/// have answered. A removed answer keeps its id and loses its text.
@immutable
class ThirtySixRoundView {
  const ThirtySixRoundView({
    required this.id,
    required this.number,
    required this.question,
    required this.bothAnswered,
    this.myAnswerId,
    this.myAnswer,
    this.myAnswerRemoved = false,
    this.partnerAnswer,
    this.partnerAnswerRemoved = false,
    this.revealUnseen = false,
  });

  /// The `game_session_rounds` row's id.
  final String id;

  /// Its `round_number`, 1 to 12.
  final int number;

  /// The question text kept on the round.
  final String question;

  /// Revealed: both have answered (set by mark_thirty_six_round_complete).
  final bool bothAnswered;

  final String? myAnswerId;

  /// Null when there is none or it was removed.
  final String? myAnswer;
  final bool myAnswerRemoved;

  /// Null until revealed, and when it was removed.
  final String? partnerAnswer;
  final bool partnerAnswerRemoved;

  /// Revealed, and the viewer has not seen its reveal yet (answer ahead,
  /// 20270113100600): it revealed while they were on a later question.
  /// False when that could not be read, so nothing replays.
  final bool revealUnseen;

  /// The viewer has done their part: an answer of theirs not removed, or a
  /// round already revealed.
  ///
  /// A revealed round counts even when the viewer has since removed their
  /// answer: it cannot be answered again (the repository refuses an answer
  /// to a revealed round), so asking for it would be a dead end.
  bool get answeredByMe =>
      bothAnswered || (myAnswerId != null && !myAnswerRemoved);

  @override
  bool operator ==(Object other) =>
      other is ThirtySixRoundView &&
      other.id == id &&
      other.number == number &&
      other.question == question &&
      other.bothAnswered == bothAnswered &&
      other.myAnswerId == myAnswerId &&
      other.myAnswer == myAnswer &&
      other.myAnswerRemoved == myAnswerRemoved &&
      other.partnerAnswer == partnerAnswer &&
      other.partnerAnswerRemoved == partnerAnswerRemoved &&
      other.revealUnseen == revealUnseen;

  @override
  int get hashCode => Object.hash(
    id,
    number,
    question,
    bothAnswered,
    myAnswerId,
    myAnswer,
    myAnswerRemoved,
    partnerAnswer,
    partnerAnswerRemoved,
    revealUnseen,
  );

  @override
  String toString() => 'ThirtySixRoundView($number, $id)';
}

/// One chapter session as the signed-in player may see it.
@immutable
class ThirtySixChapterSnapshot {
  const ThirtySixChapterSnapshot({
    required this.sessionId,
    required this.journeyId,
    required this.chapter,
    required this.status,
    required this.viewerStarted,
    this.abandonReason,
    this.skipsUsed = 0,
    required this.rounds,
  });

  /// From the three reads: the game_sessions row, its game_session_rounds
  /// rows and the thirty_six_question_answers rows the viewer may read.
  ///
  /// An answer row not the viewer's is the partner's. It is taken only on
  /// a round the rounds read says is revealed: the answers are read after
  /// the rounds, and a round that closed in between shows its answers once
  /// its own row does.
  factory ThirtySixChapterSnapshot.fromRows({
    required Map<String, dynamic> session,
    required List<Map<String, dynamic>> rounds,
    required List<Map<String, dynamic>> answers,
    required String viewerId,

    /// The revealed rounds the viewer has seen (`thirty_six_play_state`);
    /// null when that could not be read.
    Set<String>? seenRoundIds,
  }) {
    final mine = <String, Map<String, dynamic>>{};
    final theirs = <String, Map<String, dynamic>>{};
    for (final answer in answers) {
      final roundId = answer['round_id'] as String?;
      if (roundId == null) continue;
      if (answer['user_id'] == viewerId) {
        mine[roundId] = answer;
      } else {
        theirs[roundId] = answer;
      }
    }

    final views = <ThirtySixRoundView>[];
    for (final row in rounds) {
      final id = row['id'] as String;
      final bothAnswered = row['both_answered'] as bool? ?? false;
      final my = mine[id];
      final myRemoved = my?['is_removed'] as bool? ?? false;
      final partner = bothAnswered ? theirs[id] : null;
      final partnerRemoved = partner?['is_removed'] as bool? ?? false;
      views.add(
        ThirtySixRoundView(
          id: id,
          number: row['round_number'] as int? ?? 0,
          question: row['question_text_snapshot'] as String? ?? '',
          bothAnswered: bothAnswered,
          myAnswerId: my?['id'] as String?,
          myAnswer:
              my == null || myRemoved ? null : my['answer_text'] as String?,
          myAnswerRemoved: myRemoved,
          partnerAnswer:
              partner == null || partnerRemoved
                  ? null
                  : partner['answer_text'] as String?,
          partnerAnswerRemoved: partnerRemoved,
          revealUnseen:
              bothAnswered &&
              seenRoundIds != null &&
              !seenRoundIds.contains(id),
        ),
      );
    }
    views.sort((a, b) => a.number.compareTo(b.number));

    return ThirtySixChapterSnapshot(
      sessionId: session['id'] as String,
      journeyId: session['journey_id'] as String? ?? '',
      chapter: session['chapter'] as int? ?? 0,
      status: session['status'] as String? ?? '',
      viewerStarted: session['initiator_id'] == viewerId,
      abandonReason: session['abandon_reason'] as String?,
      skipsUsed: session['skips_used'] as int? ?? 0,
      rounds: List.unmodifiable(views),
    );
  }

  final String sessionId;
  final String journeyId;

  /// 1, 2 or 3.
  final int chapter;

  /// 'invited', 'active', 'completed' or 'abandoned'. A chapter is often
  /// played through while still 'invited': only the partner's Join makes
  /// it 'active'.
  final String status;

  /// The viewer sent the invitation (`initiator_id`).
  final bool viewerStarted;
  final String? abandonReason;
  final int skipsUsed;

  /// By round_number.
  final List<ThirtySixRoundView> rounds;

  /// The first round the viewer has not done their part of.
  ThirtySixRoundView? get openRound {
    for (final round in rounds) {
      if (!round.answeredByMe) return round;
    }
    return null;
  }

  /// The first round not revealed.
  ThirtySixRoundView? get waitingRound {
    for (final round in rounds) {
      if (!round.bothAnswered) return round;
    }
    return null;
  }

  ThirtySixRoundView? round(String? id) {
    if (id == null) return null;
    for (final round in rounds) {
      if (round.id == id) return round;
    }
    return null;
  }

  /// The rounds the viewer has done their part of ([ThirtySixRoundView.answeredByMe]).
  int get myAnswerCount => rounds.where((r) => r.answeredByMe).length;

  bool get anyRevealed => rounds.any((r) => r.bothAnswered);

  /// The first revealed round the viewer has not seen yet, by number.
  ThirtySixRoundView? get unseenReveal {
    for (final round in rounds) {
      if (round.revealUnseen) return round;
    }
    return null;
  }

  /// How many revealed rounds wait to be read.
  int get unseenRevealCount => rounds.where((r) => r.revealUnseen).length;

  /// Not empty, and every round revealed.
  bool get allRevealed =>
      rounds.isNotEmpty && rounds.every((r) => r.bothAnswered);
}

/// What this visit of the chapter knows that the chapter does not: the
/// player has begun (past the introduction), and which round they have
/// just answered and are looking at.
@immutable
class ThirtySixVisit {
  const ThirtySixVisit({
    this.begun = false,
    this.lookingAtRoundId,
    this.readRoundIds = const {},
    this.writingRoundId,
  });

  final bool begun;
  final String? lookingAtRoundId;

  /// The question on screen (answer ahead): while it is unanswered, a round
  /// revealing meanwhile does not replace it.
  final String? writingRoundId;

  /// Reveals read on this visit (answer ahead): not shown again while the
  /// chapter read still calls them unseen.
  final Set<String> readRoundIds;

  ThirtySixVisit began() => ThirtySixVisit(
    begun: true,
    lookingAtRoundId: lookingAtRoundId,
    readRoundIds: readRoundIds,
    writingRoundId: writingRoundId,
  );

  ThirtySixVisit lookingAt(String? roundId) => ThirtySixVisit(
    begun: begun,
    lookingAtRoundId: roundId,
    readRoundIds: readRoundIds,
    writingRoundId: writingRoundId,
  );

  ThirtySixVisit read(String roundId) => ThirtySixVisit(
    begun: begun,
    lookingAtRoundId: lookingAtRoundId,
    readRoundIds: {...readRoundIds, roundId},
    writingRoundId: writingRoundId,
  );

  ThirtySixVisit writing(String? roundId) => ThirtySixVisit(
    begun: begun,
    lookingAtRoundId: lookingAtRoundId,
    readRoundIds: readRoundIds,
    writingRoundId: roundId,
  );

  @override
  bool operator ==(Object other) =>
      other is ThirtySixVisit &&
      other.begun == begun &&
      other.lookingAtRoundId == lookingAtRoundId &&
      other.writingRoundId == writingRoundId &&
      setEquals(other.readRoundIds, readRoundIds);

  @override
  int get hashCode => Object.hash(
    begun,
    lookingAtRoundId,
    writingRoundId,
    Object.hashAllUnordered(readRoundIds),
  );
}

enum ThirtySixStepKind {
  notFound,
  ended,
  invitation,
  invitationSent,
  introduction,
  question,
  waiting,
  reveal,
  completion,
}

/// The screen a chapter shows, and the round it is about.
@immutable
class ThirtySixStep {
  const ThirtySixStep(this.kind, [this.round]);

  final ThirtySixStepKind kind;
  final ThirtySixRoundView? round;

  @override
  bool operator ==(Object other) =>
      other is ThirtySixStep && other.kind == kind && other.round == round;

  @override
  int get hashCode => Object.hash(kind, round);

  @override
  String toString() => 'ThirtySixStep(${kind.name}, $round)';
}

/// The step this player is on, from the chapter and what this visit knows.
///
/// In this order; the first that holds decides. Never on `active`: a
/// chapter is played through while still invited.
ThirtySixStep thirtySixStepFor(
  ThirtySixChapterSnapshot? chapter,
  ThirtySixVisit visit,
) {
  if (chapter == null || chapter.rounds.isEmpty) {
    return const ThirtySixStep(ThirtySixStepKind.notFound);
  }
  if (chapter.status == 'abandoned') {
    return const ThirtySixStep(ThirtySixStepKind.ended);
  }
  if (chapter.status == 'invited' && !chapter.viewerStarted) {
    return const ThirtySixStep(ThirtySixStepKind.invitation);
  }
  final looking = chapter.round(visit.lookingAtRoundId);
  if (looking != null && looking.bothAnswered) {
    return ThirtySixStep(ThirtySixStepKind.reveal, looking);
  }
  if (looking != null && looking.answeredByMe) {
    return ThirtySixStep(ThirtySixStepKind.waiting, looking);
  }
  // A question on screen is not replaced by a round revealing meanwhile:
  // that reveal waits until the answer is sent (answer ahead). Only the
  // reveal waits; the chapter still decides which question is open.
  final written = chapter.round(visit.writingRoundId);
  final writing =
      written != null &&
      !written.answeredByMe &&
      chapter.status != 'completed';
  // Answer ahead: a round that revealed while the player was elsewhere is
  // read on its own screen, in order, before anything else of theirs --
  // on a closed chapter too: the slower partner's last answer closes it,
  // and the faster one still reads those reveals one at a time.
  ThirtySixRoundView? unseen;
  for (final round in chapter.rounds) {
    if (round.revealUnseen && !visit.readRoundIds.contains(round.id)) {
      unseen = round;
      break;
    }
  }
  if (unseen != null && !writing) {
    return ThirtySixStep(ThirtySixStepKind.reveal, unseen);
  }
  if (chapter.status == 'completed' || chapter.allRevealed) {
    return const ThirtySixStep(ThirtySixStepKind.completion);
  }
  final open = chapter.openRound;
  if (open == null) {
    // Every round answered by the viewer and not every one revealed: the
    // partner is behind, and the first round not revealed is waited on.
    return ThirtySixStep(ThirtySixStepKind.waiting, chapter.waitingRound!);
  }
  if (chapter.myAnswerCount == 0 && !visit.begun) {
    return ThirtySixStep(
      chapter.status == 'invited'
          ? ThirtySixStepKind.invitationSent
          : ThirtySixStepKind.introduction,
    );
  }
  return ThirtySixStep(ThirtySixStepKind.question, open);
}

/// Where the couple stands in 36 Questions, for the landing page.
@immutable
class ThirtySixStanding {
  const ThirtySixStanding({
    this.journey,
    this.chapters = const [],
    this.openSessionId,
    this.open,
    this.lastJourney,
  });

  /// In progress.
  final ThirtySixQuestionJourney? journey;

  /// Its newest session per chapter.
  final List<ThirtySixQuestionChapter> chapters;

  /// The chapter in play: invited or active.
  final String? openSessionId;

  /// Null when its read failed.
  final ThirtySixChapterSnapshot? open;

  /// The newest journey, when none is in progress.
  final ThirtySixQuestionJourney? lastJourney;
}

/// The landing page's state for [standing].
///
/// In this order; the first that holds decides (N is the chapter, the
/// session is [ThirtySixStanding.openSessionId]):
///
/// | Standing | Status | Caption |
/// |---|---|---|
/// | No journey in progress; `lastJourney` is completed | `finished` | – |
/// | No journey in progress otherwise | `fresh` | – |
/// | A journey in progress, no chapter in play, or the one in play read as completed or abandoned | `fresh` | `Chapter N is next` (N = `journey.nextChapter`; none once all three are done) |
/// | A chapter in play whose read failed (`open == null`) | `yourTurn` | – |
/// | Invited, and the partner sent it | `invited` | `Chapter N · 12 questions` (`Chapter N` with no rounds) |
/// | The viewer has a question to answer | `yourTurn` | `Chapter N · Question q of 12` |
/// | The viewer has answered all; some are not yet revealed | `waiting` | `Chapter N · All 12 answered` |
/// | Every question revealed | `yourTurn` | `Chapter N · Ready to finish` |
/// | No rounds, not sent by the partner | `yourTurn` | – |
///
/// [partnerName] is passed on only when it is a name
/// ([GameStrings.partnerKnown]); otherwise the page says "your partner".
GameLandingState thirtySixLandingState(
  ThirtySixStanding standing, {
  String? partnerName,
}) {
  final name = GameStrings.partnerKnown(partnerName) ? partnerName : null;
  final open = standing.open;
  // The chapter list and the chapter's own read are two reads: one that
  // ended in between is no chapter in play.
  final ended = open?.status == 'completed' || open?.status == 'abandoned';
  final sessionId = ended ? null : standing.openSessionId;
  GameLandingState state(
    GameLandingStatus status, [
    String Function(AppLocalizations l)? caption,
  ]) => GameLandingState(
    status: status,
    sessionId: sessionId,
    partnerName: name,
    captionOf: caption,
  );

  final journey = standing.journey;
  if (journey == null) {
    return state(
      standing.lastJourney?.isCompleted == true
          ? GameLandingStatus.finished
          : GameLandingStatus.fresh,
    );
  }
  if (sessionId == null) {
    final next = journey.nextChapter;
    // A journey with every chapter done and not yet closed has no next one
    // to name.
    return state(
      GameLandingStatus.fresh,
      next <= thirtySixChapters.length
          ? (l) => l.games_thirtySix_captionNext(next)
          : null,
    );
  }
  if (open == null) return state(GameLandingStatus.yourTurn);

  final number = open.chapter;
  const total = thirtySixQuestionsPerChapter;
  if (open.status == 'invited' && !open.viewerStarted) {
    // A chapter with no rounds read may not have twelve questions to
    // promise.
    return state(
      GameLandingStatus.invited,
      open.rounds.isEmpty
          ? (l) => l.games_thirtySix_captionChapter(number)
          : (l) => l.games_thirtySix_captionQuestions(number, total),
    );
  }
  // Answer ahead: answers that revealed while the viewer was elsewhere are
  // read first.
  final toRead = open.unseenRevealCount;
  if (toRead > 0) {
    return state(
      GameLandingStatus.yourTurn,
      (l) => l.games_thirtySix_captionAnswersToRead(number, toRead),
    );
  }
  final question = open.openRound;
  if (question != null) {
    return state(
      GameLandingStatus.yourTurn,
      (l) => l.games_thirtySix_captionQuestionOf(number, question.number, total),
    );
  }
  if (open.waitingRound != null) {
    return state(
      GameLandingStatus.waiting,
      (l) => l.games_thirtySix_captionAllAnswered(number, total),
    );
  }
  if (open.allRevealed) {
    return state(
      GameLandingStatus.yourTurn,
      (l) => l.games_thirtySix_captionReady(number),
    );
  }
  // No rounds read: the chapter opens on its own screen.
  return state(GameLandingStatus.yourTurn);
}
