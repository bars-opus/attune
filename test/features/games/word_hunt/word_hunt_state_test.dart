import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/word_hunt_fakes.dart';
import '../support/en.dart';

/// A reading of [session], landed just now.
WordHuntReading reading(WordHuntSession? session) =>
    WordHuntReading(session: session, sinceArrival: () => Duration.zero);

/// [payload] parsed, after [change] edits it.
WordHuntSession edited(
  Map<String, dynamic> payload,
  void Function(Map<String, dynamic> json) change,
) {
  final json = Map<String, dynamic>.from(payload);
  change(json);
  return WordHuntSession.fromJson(json);
}

void main() {
  const found = WordHuntStatus.found;
  const gaveUp = WordHuntStatus.gaveUp;
  const timedOut = WordHuntStatus.timedOut;

  test('the step, from the payload alone', () {
    final rows = <String, (WordHuntSession?, WordHuntStepKind)>{
      '1 no session': (null, WordHuntStepKind.notFound),
      '2 invited, I sent it': (
        wordHuntSession(status: 'invited', viewerSent: true),
        WordHuntStepKind.invitationSent,
      ),
      '3 invited, my partner sent it': (
        wordHuntSession(status: 'invited'),
        WordHuntStepKind.invitation,
      ),
      '4 abandoned, nobody played': (
        wordHuntSession(status: 'abandoned'),
        WordHuntStepKind.endedUnplayed,
      ),
      '5 both terminal': (
        wordHuntSession(
          status: 'completed',
          started: true,
          mine: found,
          partnerStarted: true,
          partner: gaveUp,
        ),
        WordHuntStepKind.result,
      ),
      '6 not active': (
        wordHuntSession(status: 'paused'),
        WordHuntStepKind.notFound,
      ),
      '7 not started, no puzzle': (
        wordHuntSession(puzzle: false),
        WordHuntStepKind.notSetUp,
      ),
      '8 not started': (wordHuntSession(), WordHuntStepKind.start),
      '9 my attempt is over': (
        wordHuntSession(started: true, mine: found, partnerStarted: true),
        WordHuntStepKind.waiting,
      ),
      '10 started, no puzzle': (
        wordHuntSession(started: true, puzzle: false),
        WordHuntStepKind.notSetUp,
      ),
      '11 otherwise': (wordHuntSession(started: true), WordHuntStepKind.hunt),
      'completed': (
        wordHuntSession(
          status: 'completed',
          started: true,
          mine: timedOut,
          partnerStarted: true,
          partner: found,
        ),
        WordHuntStepKind.result,
      ),
      'abandoned with my attempt': (
        wordHuntSession(status: 'abandoned', started: true, mine: gaveUp),
        WordHuntStepKind.result,
      ),
      'abandoned, the partner played and I never started': (
        wordHuntSession(
          status: 'abandoned',
          partnerStarted: true,
          partner: found,
        ),
        WordHuntStepKind.result,
      ),
      'an unknown status': (
        wordHuntSession(status: 'archived'),
        WordHuntStepKind.notFound,
      ),
    };
    expect(rows, hasLength(15));
    for (final MapEntry(key: name, value: (session, step)) in rows.entries) {
      expect(wordHuntStepFor(session), step, reason: name);
    }
  });

  test(
    'who sent the invitation is read from the payload, never from the phone',
    () {
      final invited = wordHuntPayload(status: 'invited');
      // The server works partner_id out from whoever asked: the same hunt
      // reads as sent to the one, and received to the other.
      final sentByMe = edited(invited, (json) {
        json['initiator_id'] = 'a';
        json['partner_id'] = 'b';
      });
      final sentToMe = edited(invited, (json) {
        json['initiator_id'] = 'a';
        json['partner_id'] = 'a';
      });
      expect(wordHuntStepFor(sentByMe), WordHuntStepKind.invitationSent);
      expect(wordHuntStepFor(sentToMe), WordHuntStepKind.invitation);
    },
  );

  test('an invitation that ended is not a lost game', () {
    final ended = wordHuntSession(status: 'abandoned');
    expect(ended.bothTerminal, isTrue);
    expect(ended.partnerStatus, WordHuntStatus.didNotPlay);
    expect(wordHuntStepFor(ended), WordHuntStepKind.endedUnplayed);
    // Control: abandoned after I gave up is a result.
    expect(
      wordHuntStepFor(
        wordHuntSession(status: 'abandoned', started: true, mine: gaveUp),
      ),
      WordHuntStepKind.result,
    );
  });

  test('a hunt with no puzzle is told before Start, and after it', () {
    final before = wordHuntSession(puzzle: false);
    // word_length is sent as null and read as 0.
    expect(before.wordLength, 0);
    expect(wordHuntStepFor(before), WordHuntStepKind.notSetUp);
    final after = wordHuntSession(started: true, puzzle: false);
    expect(after.grid, isNull);
    expect(wordHuntStepFor(after), WordHuntStepKind.notSetUp);
    // Control: with a puzzle, Start, then the hunt.
    expect(wordHuntStepFor(wordHuntSession()), WordHuntStepKind.start);
    expect(
      wordHuntStepFor(wordHuntSession(started: true)),
      WordHuntStepKind.hunt,
    );
  });

  test('my outcome is did-not-play when I never started', () {
    final unplayed = wordHuntSession(
      status: 'abandoned',
      partnerStarted: true,
      partner: found,
    );
    // The trap: the payload carries no my_status, which the model reads as
    // in progress.
    expect(unplayed.myStatus, WordHuntStatus.inProgress);
    expect(wordHuntMyOutcome(unplayed), WordHuntStatus.didNotPlay);
    expect(wordHuntPartnerOutcome(unplayed), found);
    // Control: once started, my attempt as it stands.
    expect(
      wordHuntMyOutcome(
        wordHuntSession(status: 'abandoned', started: true, mine: gaveUp),
      ),
      gaveUp,
    );
    // The partner who never started a finished hunt did not play; one
    // withheld on a finished hunt as well; on a hunt not finished the
    // partner's attempt is withheld by design.
    expect(
      wordHuntPartnerOutcome(
        wordHuntSession(status: 'abandoned', started: true, mine: timedOut),
      ),
      WordHuntStatus.didNotPlay,
    );
    final withheld = edited(
      wordHuntPayload(status: 'abandoned', started: true, mine: gaveUp),
      (json) => json.remove('partner_status'),
    );
    expect(wordHuntPartnerOutcome(withheld), WordHuntStatus.didNotPlay);
    expect(
      wordHuntPartnerOutcome(
        wordHuntSession(started: true, mine: found, partnerStarted: true),
      ),
      WordHuntStatus.inProgress,
    );
  });

  test('the landing state', () {
    WordHuntStanding open(WordHuntSession session, {String? last}) =>
        WordHuntStanding(
          relationshipId: wordHuntRelationship,
          partnerId: wordHuntPartner,
          open: reading(session),
          lastFinishedId: last,
        );
    final rows =
        <String, (WordHuntStanding, GameLandingStatus, String?, String?)>{
          'no couple': (
            const WordHuntStanding(lastFinishedId: 'f1'),
            GameLandingStatus.fresh,
            null,
            null,
          ),
          'no open hunt and no finished one': (
            const WordHuntStanding(relationshipId: wordHuntRelationship),
            GameLandingStatus.fresh,
            null,
            null,
          ),
          'open, invitation': (
            open(wordHuntSession(status: 'invited')),
            GameLandingStatus.invited,
            's1',
            'Ama started a hunt',
          ),
          'open, invitation sent': (
            open(wordHuntSession(status: 'invited', viewerSent: true)),
            GameLandingStatus.waiting,
            's1',
            'Invitation sent',
          ),
          'open, start': (
            open(wordHuntSession()),
            GameLandingStatus.yourTurn,
            's1',
            'Start when you are ready',
          ),
          'open, not set up': (
            open(wordHuntSession(puzzle: false)),
            GameLandingStatus.yourTurn,
            's1',
            'Start when you are ready',
          ),
          'open, hunt': (
            open(wordHuntSession(started: true)),
            GameLandingStatus.yourTurn,
            's1',
            'Your clock is running',
          ),
          'open, waiting, found': (
            open(wordHuntSession(started: true, mine: found)),
            GameLandingStatus.waiting,
            's1',
            'You found it',
          ),
          'open, waiting, not found': (
            open(wordHuntSession(started: true, mine: timedOut), last: 'f1'),
            GameLandingStatus.waiting,
            's1',
            'You did not find it this time',
          ),
          'no open hunt; a finished one': (
            const WordHuntStanding(
              relationshipId: wordHuntRelationship,
              lastFinishedId: 'f1',
            ),
            GameLandingStatus.finished,
            'f1',
            null,
          ),
        };
    expect(rows, hasLength(10));
    for (final MapEntry(key: name, value: (standing, status, id, caption))
        in rows.entries) {
      final state = wordHuntLandingState(standing, partnerName: 'Ama');
      expect(state.status, status, reason: name);
      expect(state.sessionId, id, reason: name);
      expect(state.captionFor(en), caption, reason: name);
      expect(state.partnerName, 'Ama', reason: name);
    }
  });

  test('an open hunt that reads over is no open hunt', () {
    final over = <WordHuntSession>[
      wordHuntSession(
        status: 'completed',
        started: true,
        mine: found,
        partnerStarted: true,
        partner: found,
      ),
      wordHuntSession(status: 'abandoned'),
    ];
    expect(over, isNotEmpty);
    for (final session in over) {
      final state = wordHuntLandingState(
        WordHuntStanding(
          relationshipId: wordHuntRelationship,
          open: reading(session),
          lastFinishedId: 'f1',
        ),
      );
      expect(state.status, GameLandingStatus.finished, reason: session.status);
      expect(state.sessionId, 'f1', reason: session.status);
      // Control: with nothing finished it is fresh, not the over hunt.
      expect(
        wordHuntLandingState(
          WordHuntStanding(
            relationshipId: wordHuntRelationship,
            open: reading(session),
          ),
        ).status,
        GameLandingStatus.fresh,
      );
    }
  });

  test('the captions and sentences name the partner, or say your partner', () {
    expect(WordHuntStrings.captionInvited(en, null), 'Your partner started a hunt');
    expect(WordHuntStrings.captionInvited(en, 'Ama'), 'Ama started a hunt');
    // The repositories' placeholder is no name.
    expect(
      WordHuntStrings.captionInvited(en, 'Partner'),
      'Your partner started a hunt',
    );
    expect(
      WordHuntStrings.sentBody(en, null),
      contains('until your partner joins'),
    );
    expect(
      WordHuntStrings.waitLine(en, 'Ama'),
      'The result opens when Ama has finished.',
    );
    expect(
      WordHuntStrings.stopBody(en, null),
      'Your hunt ends here. You will see where the word was when your '
      'partner has finished too. Nothing is scored either way.',
    );
    expect(WordHuntStrings.sentTitle(en, null), 'Waiting for your partner to join');

    final named = <String Function(String?)>[
      (n) => WordHuntStrings.captionInvited(en, n),
      (n) => WordHuntStrings.invitationTitle(en, n),
      (n) => WordHuntStrings.sentTitle(en, n),
      (n) => WordHuntStrings.sentBody(en, n),
      (n) => WordHuntStrings.stopBody(en, n),
      (n) => WordHuntStrings.waitLine(en, n),
      (n) => WordHuntStrings.headlineTogether(en, n),
      (n) => WordHuntStrings.headlinePartner(en, n),
    ];
    expect(named, hasLength(8));
    for (final sentence in named) {
      for (final unknown in <String?>[null, '', '  ', 'Partner']) {
        final text = sentence(unknown);
        expect(text, contains(RegExp('[Yy]our partner')), reason: text);
        expect(text, isNot(contains('Partner')), reason: text);
        expect(text.toLowerCase(), isNot(contains('both')), reason: text);
      }
      expect(sentence('Bartholomew-James'), contains('Bartholomew-James'));
    }
    // At a sentence's start it is capitalised.
    expect(WordHuntStrings.invitationTitle(en, null), startsWith('Your partner'));
    expect(WordHuntStrings.headlinePartner(en, null), 'Your partner found\u00A0it');
  });

  test('the ended title keeps its last word with the one before it', () {
    expect(
      WordHuntStrings.endedTitle(en),
      'This hunt ended before it was\u00A0played.',
    );
  });

  test('the headline never ranks and never says both', () {
    WordHuntSession result(WordHuntStatus? mine, WordHuntStatus? theirs) =>
        wordHuntSession(
          status: mine != null && theirs != null ? 'completed' : 'abandoned',
          started: mine != null,
          mine: mine ?? WordHuntStatus.inProgress,
          partnerStarted: theirs != null,
          partner: theirs ?? WordHuntStatus.inProgress,
        );
    final rows = <(WordHuntSession, String, String)>[
      (
        result(found, found),
        'You and Ama found\u00A0it',
        'You and your partner found\u00A0it',
      ),
      (result(found, gaveUp), 'You found\u00A0it', 'You found\u00A0it'),
      (result(found, null), 'You found\u00A0it', 'You found\u00A0it'),
      (result(timedOut, found), 'Ama found\u00A0it', 'Your partner found\u00A0it'),
      (result(null, found), 'Ama found\u00A0it', 'Your partner found\u00A0it'),
      (
        result(gaveUp, timedOut),
        'Nobody found it this\u00A0time',
        'Nobody found it this\u00A0time',
      ),
      (
        result(null, gaveUp),
        'Nobody found it this\u00A0time',
        'Nobody found it this\u00A0time',
      ),
    ];
    for (final (session, named, unknown) in rows) {
      expect(wordHuntHeadline(en, session, partnerName: 'Ama'), named);
      expect(wordHuntHeadline(en, session), unknown);
    }

    const outcomes = <WordHuntStatus?>[null, found, gaveUp, timedOut];
    const times = <(int, int)>[(24300, 24800), (24300, 61000), (599999, 0)];
    final sentences = <String>[];
    for (final mine in outcomes) {
      for (final theirs in outcomes) {
        for (final (myMs, theirMs) in times) {
          final session = wordHuntSession(
            status: mine != null && theirs != null ? 'completed' : 'abandoned',
            started: mine != null,
            mine: mine ?? WordHuntStatus.inProgress,
            myMs: mine == found ? myMs : null,
            partnerStarted: theirs != null,
            partner: theirs ?? WordHuntStatus.inProgress,
            partnerMs: theirs == found ? theirMs : null,
          );
          for (final name in <String?>[null, 'Ama']) {
            sentences.add(wordHuntHeadline(en, session, partnerName: name));
          }
          sentences
            ..add(
              wordHuntOutcomeLabel(en, wordHuntMyOutcome(session),
                session.myElapsedMs,
              ),
            )
            ..add(
              wordHuntOutcomeLabel(en, wordHuntPartnerOutcome(session),
                session.partnerElapsedMs,
              ),
            );
          if (wordHuntWithinASecond(session)) {
            sentences.add(WordHuntStrings.withinASecond(en));
          }
        }
      }
    }
    expect(sentences, hasLength(greaterThan(100)));
    expect(sentences, contains(WordHuntStrings.withinASecond(en)));
    final ranking = RegExp(
      r'\b(beat|won|lost|quicker|faster|slower|first|both)\b',
      caseSensitive: false,
    );
    for (final sentence in sentences) {
      expect(sentence, isNot(contains(ranking)), reason: sentence);
    }
  });

  test('a surrender and a timeout read the same', () {
    expect(
      wordHuntOutcomeLabel(en, gaveUp, null),
      wordHuntOutcomeLabel(en, timedOut, null),
    );
    expect(wordHuntOutcomeLabel(en, gaveUp, null), WordHuntStrings.didNotFindIt(en));
    expect(
      wordHuntOutcomeLabel(en, WordHuntStatus.didNotPlay, null),
      'Did not play',
    );
    expect(wordHuntOutcomeLabel(en, found, 24349), '24.3s');
    // A partner still hunting is never labelled: before both are over
    // their outcome is withheld.
    expect(
      () => wordHuntOutcomeLabel(en, WordHuntStatus.inProgress, null),
      throwsAssertionError,
    );
    for (final theirs in [found, gaveUp, timedOut]) {
      String headline(WordHuntStatus mine) => wordHuntHeadline(en, wordHuntSession(
          status: 'completed',
          started: true,
          mine: mine,
          partnerStarted: true,
          partner: theirs,
        ),
        partnerName: 'Ama',
      );
      expect(headline(gaveUp), headline(timedOut), reason: '$theirs');
    }
    String theirHeadline(WordHuntStatus theirs) => wordHuntHeadline(en, wordHuntSession(
        status: 'completed',
        started: true,
        mine: found,
        partnerStarted: true,
        partner: theirs,
      ),
    );
    expect(theirHeadline(gaveUp), theirHeadline(timedOut));
  });

  test('within a second, and only when each found it', () {
    WordHuntSession finds(int mine, int theirs) => wordHuntSession(
      status: 'completed',
      started: true,
      mine: found,
      myMs: mine,
      partnerStarted: true,
      partner: found,
      partnerMs: theirs,
    );
    expect(wordHuntWithinASecond(finds(24300, 25299)), isTrue);
    expect(wordHuntWithinASecond(finds(25299, 24300)), isTrue);
    expect(wordHuntWithinASecond(finds(24300, 25300)), isFalse);
    // One of them did not find it.
    expect(
      wordHuntWithinASecond(
        wordHuntSession(
          status: 'completed',
          started: true,
          mine: found,
          myMs: 24300,
          partnerStarted: true,
          partner: gaveUp,
        ),
      ),
      isFalse,
    );
    // A find whose time is not there.
    final noTime = edited(
      wordHuntPayload(
        status: 'completed',
        started: true,
        mine: found,
        myMs: 24300,
        partnerStarted: true,
        partner: found,
        partnerMs: 24400,
      ),
      (json) => json['partner_elapsed_ms'] = null,
    );
    expect(wordHuntWithinASecond(noTime), isFalse);
    // Its control: with the time, it holds.
    expect(wordHuntWithinASecond(finds(24300, 24400)), isTrue);
  });

  test('the time label', () {
    const rows = <int, String>{
      0: '0.0s',
      24349: '24.3s',
      59999: '59.9s',
      60000: '1m 00s',
      324700: '5m 24s',
    };
    for (final MapEntry(key: ms, value: label) in rows.entries) {
      expect(wordHuntTimeLabel(ms), label, reason: '$ms');
    }
  });

  test('the clock is seeded from the server pair, never the device clock', () {
    final session = wordHuntSession(
      started: true,
      secondsSinceStart: 30,
      observedAt: DateTime.utc(2026, 11, 27, 12, 0, 30),
    );
    expect(session.myStartedAt, DateTime.utc(2026, 11, 27, 12));
    expect(
      wordHuntElapsed(session, const Duration(seconds: 5)),
      const Duration(seconds: 35),
    );
    // The same pair years from the phone's now reads the same: the wall
    // clock is not in it.
    final longAgo = wordHuntSession(
      started: true,
      secondsSinceStart: 30,
      observedAt: DateTime.utc(2019, 1, 1, 8),
    );
    expect(
      wordHuntElapsed(longAgo, const Duration(seconds: 5)),
      const Duration(seconds: 35),
    );
    expect(
      wordHuntRemaining(longAgo, const Duration(seconds: 5)),
      const Duration(minutes: 9, seconds: 25),
    );
  });

  test('a server_observed_at before started_at clamps to zero', () {
    final skewed = edited(wordHuntPayload(started: true), (json) {
      json['my_started_at'] = '2026-11-27T12:00:32Z';
      json['server_observed_at'] = '2026-11-27T12:00:30Z';
    });
    expect(wordHuntElapsed(skewed, Duration.zero), Duration.zero);
    expect(
      wordHuntElapsed(skewed, const Duration(seconds: 5)),
      const Duration(seconds: 5),
    );
  });

  test('an attempt that is over has no clock', () {
    final cases = <WordHuntSession>[
      wordHuntSession(),
      wordHuntSession(started: true, mine: found),
      wordHuntSession(started: true, mine: gaveUp),
      wordHuntSession(started: true, mine: timedOut),
      wordHuntSession(status: 'abandoned', started: true, mine: timedOut),
    ];
    expect(cases, hasLength(5));
    for (final session in cases) {
      expect(wordHuntElapsed(session, Duration.zero), isNull);
      expect(wordHuntRemaining(session, Duration.zero), isNull);
      expect(wordHuntClockFace(en, session, Duration.zero), isNull);
    }
    // Control: a running attempt has one.
    expect(
      wordHuntClockFace(en, wordHuntSession(started: true), Duration.zero),
      isNotNull,
    );
  });

  test('remaining counts down from the deadline and never below zero', () {
    final running = wordHuntSession(started: true, secondsSinceStart: 30);
    expect(
      wordHuntRemaining(running, Duration.zero),
      const Duration(minutes: 9, seconds: 30),
    );
    expect(
      wordHuntRemaining(running, const Duration(seconds: 5)),
      const Duration(minutes: 9, seconds: 25),
    );
    // The last minute.
    expect(
      wordHuntRemaining(
        wordHuntSession(started: true, secondsSinceStart: 540),
        const Duration(milliseconds: 500),
      ),
      const Duration(seconds: 59, milliseconds: 500),
    );
    // Exactly zero, past zero, and a reply that landed long ago.
    expect(
      wordHuntRemaining(
        wordHuntSession(started: true, secondsSinceStart: 600),
        Duration.zero,
      ),
      Duration.zero,
    );
    expect(
      wordHuntRemaining(
        wordHuntSession(started: true, secondsSinceStart: 700),
        Duration.zero,
      ),
      Duration.zero,
    );
    expect(wordHuntRemaining(running, const Duration(hours: 3)), Duration.zero);
    // The payload's own deadline is the one counted to.
    final early = edited(wordHuntPayload(started: true), (json) {
      json['my_deadline_at'] = '2026-11-27T12:05:00Z';
    });
    expect(
      wordHuntRemaining(early, Duration.zero),
      const Duration(minutes: 4, seconds: 30),
    );
    // No deadline in the payload (the server always sends one): ten
    // minutes from the start.
    final noDeadline = edited(
      wordHuntPayload(started: true),
      (json) => json.remove('my_deadline_at'),
    );
    expect(noDeadline.myDeadlineAt, isNull);
    expect(
      wordHuntRemaining(noDeadline, Duration.zero),
      const Duration(minutes: 9, seconds: 30),
    );
  });

  test('the clock\'s face', () {
    ({String caption, String label, bool over})? face(
      int secondsSinceStart, [
      Duration sinceArrival = Duration.zero,
    ]) => wordHuntClockFace(en, wordHuntSession(started: true, secondsSinceStart: secondsSinceStart),
      sinceArrival,
    );
    // Remaining 61 s: the time so far.
    expect(face(539), (caption: 'Time', label: '8:59', over: false));
    expect(face(7), (caption: 'Time', label: '0:07', over: false));
    expect(face(540 - 60), (caption: 'Time', label: '8:00', over: false));
    // 60 s: the count down.
    expect(face(540), (caption: 'Time left', label: '1:00', over: false));
    // A count down shows 0:00 only at zero.
    expect(face(540, const Duration(milliseconds: 500)), (
      caption: 'Time left',
      label: '1:00',
      over: false,
    ));
    expect(face(599, const Duration(milliseconds: 600)), (
      caption: 'Time left',
      label: '0:01',
      over: false,
    ));
    expect(face(600), (caption: 'Time left', label: '0:00', over: true));
    expect(face(700), (caption: 'Time left', label: '0:00', over: true));
    expect(face(30, const Duration(minutes: 20)), (
      caption: 'Time left',
      label: '0:00',
      over: true,
    ));
  });

  test('a reply that would walk the hunt backwards is behind', () {
    final running = wordHuntSession(started: true);
    final mineFound = wordHuntSession(started: true, mine: found);
    final completed = wordHuntSession(
      status: 'completed',
      started: true,
      mine: found,
      partnerStarted: true,
      partner: gaveUp,
    );
    final bothDoneStillActive = edited(
      wordHuntPayload(started: true, mine: found),
      (json) => json['both_terminal'] = true,
    );
    final abandoned = wordHuntSession(
      status: 'abandoned',
      started: true,
      mine: found,
    );
    expect(wordHuntReplyIsBehind(mineFound, running), isTrue);
    expect(wordHuntReplyIsBehind(bothDoneStillActive, mineFound), isTrue);
    expect(wordHuntReplyIsBehind(abandoned, bothDoneStillActive), isTrue);
    expect(wordHuntReplyIsBehind(completed, running), isTrue);
    // Control: further on, or the same.
    expect(wordHuntReplyIsBehind(running, mineFound), isFalse);
    expect(wordHuntReplyIsBehind(mineFound, completed), isFalse);
    expect(wordHuntReplyIsBehind(running, running), isFalse);
    expect(wordHuntReplyIsBehind(completed, completed), isFalse);
  });

  test('a refusal that is news', () {
    // Every code word_hunt_error sends, and the client's own UNKNOWN.
    const codes = <String, bool>{
      'UNAUTHORIZED': false,
      'FORBIDDEN': true,
      'NOT_FOUND': true,
      'NOT_STARTED': true,
      'GAME_OVER': true,
      'GAME_IN_PROGRESS': true,
      'SESSION_EXPIRED': true,
      'RATE_LIMITED': false,
      'INVALID_INPUT': false,
      'NO_PUZZLE': false,
      'UNKNOWN': false,
    };
    expect(codes, hasLength(11));
    for (final MapEntry(key: code, value: news) in codes.entries) {
      expect(wordHuntRefusalIsNews(code), news, reason: code);
    }
  });

  test('where the word was, said for a screen reader', () {
    expect(
      WordHuntStrings.placementLabel(en, 'HEART', wordHuntPlacement),
      'The word was HEART, from row 3, column 2 to row 3, column 6.',
    );
    expect(
      WordHuntStrings.placementLabel(en, 
        'HEART',
        wordHuntPlacement.reversed.toList(),
      ),
      'The word was HEART, from row 3, column 6 to row 3, column 2.',
    );
    expect(WordHuntStrings.cellLabel(en, 'H', 3, 2), 'H, row 3, column 2');
    // The placement as the finished payload carries it.
    final finished = wordHuntSession(
      status: 'abandoned',
      started: true,
      mine: gaveUp,
    );
    expect(finished.placement, wordHuntPlacement);
  });
}
