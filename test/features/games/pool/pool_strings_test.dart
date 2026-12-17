import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/en.dart';

/// A full sentence: a capital first, a full stop last, and no colon
/// fragment -- no clipped label ("Foul: scratch") before a colon. A colon
/// after a whole clause ("Four of your balls are left: 1, 3 and 5.") is a
/// sentence, not a fragment.
void _expectSentence(String text, {String? reason}) {
  final why = '$reason: "$text"';
  expect(text.trim(), text, reason: why);
  expect(text, matches(RegExp(r'^[A-Z0-9]')), reason: why);
  expect(text.endsWith('.'), isTrue, reason: why);
  final colon = text.indexOf(':');
  if (colon >= 0) {
    final before = text.substring(0, colon).trim().split(RegExp(r'\s+'));
    expect(before.length, greaterThanOrEqualTo(4), reason: why);
  }
  _expectKind(text, reason: reason);
}

/// Never "opponent", never "Partner" as a name, never "both of you".
void _expectKind(String text, {String? reason}) {
  final why = '$reason: "$text"';
  expect(text.toLowerCase(), isNot(contains('opponent')), reason: why);
  expect(text, isNot(contains('Partner ')), reason: why);
  expect(text, isNot(contains("Partner'")), reason: why);
  expect(text.toLowerCase(), isNot(contains('both of you')), reason: why);
}

PoolSession _session({
  String phase = 'groups',
  String? solids = 'me',
  String? turn = 'me',
  String status = 'active',
  bool ballInHand = false,
  List<int> balls = const [0, 1, 3, 5, 6, 8, 9, 12],
}) => PoolSession(
  sessionId: 's1',
  relationshipId: 'rel-1',
  status: status,
  abandonReason: null,
  initiatorId: 'partner',
  userA: 'partner',
  userB: 'me',
  breakerId: 'me',
  phase: phase,
  solidsId: solids,
  stripesId: solids == null ? null : (solids == 'me' ? 'partner' : 'me'),
  ballInHand: ballInHand,
  balls: [for (final id in balls) PoolBallAt(id, id * 100, id * 100)],
  shotNo: 9,
  turnId: turn,
  resultReason: null,
  winnerId: null,
  createdAt: DateTime.utc(2026, 12, 16),
  startedAt: DateTime.utc(2026, 12, 16),
  completedAt: null,
  lastShotAt: null,
  shots: const [],
);

void main() {
  const names = [null, 'Ama'];

  test('every foul code has a sentence for each context', () {
    expect(PoolStrings.foulCodes, [
      'no_contact',
      'wrong_ball_first',
      'no_rail',
      'scratch',
      'soft_break',
    ]);
    for (final code in PoolStrings.foulCodes) {
      for (final wrongBall in [null, ...PoolRefusal.values]) {
        for (final mine in [true, false]) {
          for (final name in names) {
            _expectSentence(
              PoolStrings.foulSaid(en, 
                code,
                mine: mine,
                name: name,
                wrongBall: wrongBall,
              ),
              reason: '$code $wrongBall $mine $name',
            );
          }
        }
      }
    }
    // Spec §8.4, word for word, for the viewer's own foul.
    expect(
      PoolStrings.foulSaid(en, 'no_contact', mine: true),
      'The cue ball did not touch any ball.',
    );
    expect(
      PoolStrings.foulSaid(en, 'wrong_ball_first', mine: true),
      'The cue ball has to touch one of your own balls first.',
    );
    expect(
      PoolStrings.foulSaid(en, 
        'wrong_ball_first',
        mine: true,
        wrongBall: PoolRefusal.notTheEight,
      ),
      'You are on the 8 ball, so the cue ball has to touch it first.',
    );
    expect(
      PoolStrings.foulSaid(en, 
        'wrong_ball_first',
        mine: false,
        name: 'Ama',
        wrongBall: PoolRefusal.eightOnOpenTable,
      ),
      'While the table is open, the cue ball may not touch the 8 ball first.',
    );
    expect(
      PoolStrings.foulSaid(en, 'no_rail', mine: true),
      'After the cue ball touched a ball, no ball went into a pocket or '
      'reached a cushion.',
    );
    expect(
      PoolStrings.foulSaid(en, 'scratch', mine: false),
      'The cue ball went into a pocket.',
    );
    expect(
      PoolStrings.foulSaid(en, 'soft_break', mine: true),
      'On the break, a ball has to go into a pocket or four balls have to '
      'reach a cushion.',
    );
    // The partner's foul names the partner, never "your own".
    expect(
      PoolStrings.foulSaid(en, 'wrong_ball_first', mine: false, name: 'Ama'),
      "The cue ball has to touch one of Ama's own balls first.",
    );
    expect(
      PoolStrings.foulSaid(en, 
        'wrong_ball_first',
        mine: false,
        wrongBall: PoolRefusal.notTheEight,
      ),
      'Your partner is on the 8 ball, so the cue ball has to touch it first.',
    );
    // A code from a newer server still reads.
    _expectSentence(PoolStrings.foulSaid(en, 'new_foul', mine: true));
  });

  test('every refusal before a shot is a sentence', () {
    for (final refusal in PoolRefusal.values) {
      _expectSentence(PoolStrings.refusal(en, refusal), reason: '$refusal');
      expect(
        PoolStrings.refusalNamed(en, refusal.name),
        PoolStrings.refusal(en, refusal),
      );
    }
    for (final problem in ['off', 'pocket', 'ball', 'head']) {
      _expectSentence(PoolStrings.placementSaid(en, problem), reason: problem);
    }
  });

  test('every result reason has a won and a lost sentence', () {
    expect(PoolStrings.resultReasons, [
      'eight_ball',
      'eight_early',
      'eight_wrong_pocket',
      'eight_foul',
      'resignation',
      'shot_limit',
    ]);
    for (final reason in [...PoolStrings.resultReasons, null, 'new']) {
      for (final name in names) {
        final won = PoolStrings.resultSaid(en, reason, won: true, name: name);
        final lost = PoolStrings.resultSaid(en, reason, won: false, name: name);
        _expectSentence(won, reason: '$reason won');
        _expectSentence(lost, reason: '$reason lost');
        if (reason != 'shot_limit' &&
            PoolStrings.resultReasons.contains(reason)) {
          expect(won, isNot(lost), reason: '$reason');
        }
      }
      expect(PoolStrings.resultWord(en, reason), isNotEmpty);
    }
    expect(
      PoolStrings.resultSaid(en, 'eight_ball', won: true, name: 'Ama'),
      'You pocketed the 8 ball in the pocket you called.',
    );
    expect(
      PoolStrings.resultSaid(en, 'eight_early', won: true, name: 'Ama'),
      'Ama pocketed the 8 ball before clearing their own balls, so you win.',
    );
    for (final youWon in [true, false, null]) {
      for (final reason in [...PoolStrings.resultReasons, null]) {
        _expectKind(
          PoolStrings.pastGameLine(en, youWon: youWon, reason: reason),
          reason: '$youWon $reason',
        );
      }
    }
  });

  test('every server code has a refusal', () {
    for (final code in PoolStrings.serverCodes) {
      final sentence = PoolStrings.serverRefusal(code);
      expect(sentence, isNotNull, reason: code);
      _expectSentence(sentence!, reason: code);
    }
    expect(
      PoolStrings.serverCodes,
      containsAll(['STALE_SHOT', 'BAD_RECORDING']),
    );
    expect(PoolStrings.serverRefusal('NOT_A_CODE'), isNull);
  });

  group('shotSaid', () {
    PoolVerdict pocketing(List<int> balls) => PoolVerdict(
      pocketed: [for (final b in balls) (b, 0)],
      firstContact: balls.isEmpty ? 3 : balls.first,
    );

    test('nothing pocketed', () {
      expect(PoolStrings.shotSaid(en, pocketing([]), mine: true), 'You missed.');
      expect(
        PoolStrings.shotSaid(en, pocketing([]), mine: false, name: 'Ama'),
        'Ama missed.',
      );
      expect(
        PoolStrings.shotSaid(en, pocketing([]), mine: false),
        'Your partner missed.',
      );
      expect(
        PoolStrings.shotSaid(en, pocketing([]), mine: true, isBreak: true),
        'You broke, and no ball went into a pocket.',
      );
    });

    test('one ball, two balls, three', () {
      expect(
        PoolStrings.shotSaid(en, pocketing([3]), mine: false, name: 'Ama'),
        'Ama pocketed the 3 ball.',
      );
      expect(
        PoolStrings.shotSaid(en, pocketing([3, 5]), mine: false, name: 'Ama'),
        'Ama pocketed the 3 ball and the 5 ball.',
      );
      expect(
        PoolStrings.shotSaid(en, pocketing([3, 5, 9]), mine: true),
        'You pocketed the 3 ball, the 5 ball and the 9 ball.',
      );
      expect(
        PoolStrings.shotSaid(en, pocketing([3]), mine: true, isBreak: true),
        'You broke and pocketed the 3 ball.',
      );
    });

    test('the cue ball is left to the foul line', () {
      expect(PoolStrings.shotSaid(en, pocketing([0]), mine: true), 'You missed.');
      expect(
        PoolStrings.shotSaid(en, pocketing([4, 0]), mine: true),
        'You pocketed the 4 ball.',
      );
    });

    test("the partner's ball is named as theirs, mine as mine", () {
      expect(
        PoolStrings.shotSaid(en, 
          pocketing([3, 11]),
          mine: true,
          name: 'Ama',
          group: PoolGroup.solids,
        ),
        "You pocketed the 3 ball and the 11 ball. The 11 ball is Ama's.",
      );
      expect(
        PoolStrings.shotSaid(en, 
          pocketing([2, 4]),
          mine: false,
          group: PoolGroup.stripes,
        ),
        'Your partner pocketed the 2 ball and the 4 ball. The 2 ball and the '
        '4 ball are yours.',
      );
    });
  });

  test('consequence says ball in hand, the groups, a run and the 8', () {
    expect(
      PoolStrings.consequence(en, 
        const PoolVerdict(fouls: ['scratch']),
        mine: false,
        name: 'Ama',
      ),
      'You have the cue ball in hand, so you can place it anywhere.',
    );
    expect(
      PoolStrings.consequence(en, 
        const PoolVerdict(fouls: ['scratch']),
        mine: true,
        name: 'Ama',
      ),
      'Ama has the cue ball in hand, so they can place it anywhere.',
    );
    expect(
      PoolStrings.consequence(en, 
        const PoolVerdict(assigned: PoolGroup.solids, turnPasses: false),
        mine: true,
        name: 'Ama',
      ),
      'You are solids, and Ama is stripes. You go again.',
    );
    expect(
      PoolStrings.consequence(en, 
        const PoolVerdict(assigned: PoolGroup.stripes, turnPasses: false),
        mine: false,
        name: 'Ama',
        nextOnEight: true,
      ),
      'Ama is stripes, and you are solids. Ama goes again. Ama is on the 8 '
      'ball now.',
    );
    expect(
      PoolStrings.consequence(en, 
        const PoolVerdict(eightSpotted: true),
        mine: true,
      ),
      'The 8 ball went in on the break, so it is back on its spot.',
    );
    expect(PoolStrings.consequence(en, const PoolVerdict(), mine: true), '');
    expect(
      PoolStrings.consequence(en, 
        const PoolVerdict(result: 'win', reason: 'eight_ball'),
        mine: true,
      ),
      '',
    );
  });

  test('tableSaid names the group in words and counts the balls', () {
    final said = PoolStrings.tableSaid(en, _session(), 'me', name: 'Ama');
    expect(
      said,
      "It's your shot. You are solids, and Ama is stripes. Four of your "
      'balls are left: 1, 3, 5 and 6. Ama has two left.',
    );
    _expectSentence(said);
    expect(
      PoolStrings.tableSaid(en, 
        _session(turn: 'partner', balls: const [0, 8, 9]),
        'me',
      ),
      "It's your partner's shot. You are solids, and your partner is "
      'stripes. None of your balls are left, so you are on the 8 ball. Your '
      'partner has one left.',
    );
    expect(
      PoolStrings.tableSaid(en, 
        _session(phase: 'open', solids: null, ballInHand: true),
        'me',
        name: 'Ama',
      ),
      "It's your shot, and you have the cue ball in hand. The table is "
      'open, so nobody has solids or stripes yet. Seven balls are on the '
      'table besides the cue ball.',
    );
    expect(
      PoolStrings.tableSaid(en, _session(balls: const [0, 3, 8, 9, 10]), 'me'),
      "It's your shot. You are solids, and your partner is stripes. One of "
      'your ball is left: 3. Your partner has two left.',
    );
    expect(
      PoolStrings.tableSaid(en,
        _session(
          phase: 'break',
          solids: null,
          balls: const [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15],
        ),
        'me',
      ),
      "It's your shot. The balls are racked for the break, and fifteen balls "
      'are on the table.',
    );
    expect(
      PoolStrings.tableSaid(en,
        _session(phase: 'open', solids: null, balls: const [0, 8]),
        'me',
      ),
      "It's your shot. The table is open, so nobody has solids or stripes "
      'yet. One ball is on the table besides the cue ball.',
    );
    for (final s in [
      _session(phase: 'break', solids: null, ballInHand: true),
      _session(status: 'completed', turn: null),
      _session(status: 'invited', turn: null),
    ]) {
      _expectSentence(PoolStrings.tableSaid(en, s, 'me'), reason: s.status);
    }
  });

  test("one turn sentence everywhere: It's your shot, It's Ama's shot", () {
    expect(PoolStrings.yourShot(en), "It's your shot.");
    expect(PoolStrings.theirShot(en, 'Ama'), "It's Ama's shot.");
    expect(PoolStrings.theirShot(en, null), "It's your partner's shot.");
    expect(PoolStrings.status(en, mine: false, name: 'Ama'), "It's Ama's shot.");
    expect(
      PoolStrings.tableSaid(en, _session(turn: 'partner'), 'me', name: 'Ama'),
      startsWith("It's Ama's shot. "),
    );
  });

  test('the controls are named in words', () {
    final w = PoolStrings.controls(en);
    for (final label in [
      w.cue,
      w.ruler,
      w.spin,
      w.spinTitle,
      w.spinPad,
      w.centre,
      w.cueBallInHand,
    ]) {
      expect(label, isNotEmpty);
      _expectKind(label, reason: label);
    }
    expect(w.cue, PoolStrings.cueLabel(en));
    expect(w.ruler, PoolStrings.rulerLabel(en));
  });

  test('the replay counts the shots in words', () {
    expect(
      PoolStrings.replayCount(en, mine: false, name: 'Ama', index: 2, total: 3),
      "This is Ama's second shot of three.",
    );
    expect(
      PoolStrings.replayCount(en, mine: true, index: 3, total: 3),
      'This is your third shot of three.',
    );
    expect(
      PoolStrings.replayCount(en, mine: false, name: 'Ama', index: 13, total: 16),
      "This is Ama's 13th shot of 16.",
    );
    expect(
      PoolStrings.replayCount(en, mine: true, index: 1, total: 1),
      'This is your shot.',
    );
  });

  test('pockets, balls and the called pocket are said in words', () {
    expect(
      [for (var p = 0; p < 6; p++) PoolStrings.pocketName(en, p)],
      [
        'the bottom left pocket',
        'the bottom right pocket',
        'the middle left pocket',
        'the middle right pocket',
        'the top left pocket',
        'the top right pocket',
      ],
    );
    expect(PoolStrings.ballName(en, 0), 'the cue ball');
    expect(PoolStrings.ballName(en, 8), 'the 8 ball');
    expect(
      PoolStrings.calledPocket(en, 4),
      'You called the top left pocket for the 8 ball.',
    );
    expect(PoolStrings.inTheWay(en, 7), 'The 7 ball is in the way.');
  });

  test('every other sentence is a full sentence', () {
    final sentences = <String, String>{
      'yourShot': PoolStrings.yourShot(en),
      'theirShot': PoolStrings.theirShot(en, 'Ama'),
      'theirShotNoName': PoolStrings.theirShot(en, null),
      'placeCueBall': PoolStrings.placeCueBall(en),
      'placeForBreak': PoolStrings.placeForBreak(en),
      'callThePocket': PoolStrings.callThePocket(en),
      'cutTooThin': PoolStrings.cutTooThin(en),
      'shotsPlayed1': PoolStrings.shotsPlayed(en, 1),
      'shotsPlayed': PoolStrings.shotsPlayed(en, 37),
      'notFoundTitle': PoolStrings.notFoundTitle(en),
      'endedUnplayedTitle': PoolStrings.endedUnplayedTitle(en),
      'endedUnplayedBody': PoolStrings.endedUnplayedBody(en),
      'endedTitle': PoolStrings.endedTitle(en),
      'endedBody': PoolStrings.endedBody(en, 5, 'Ama'),
      'endedBodyLapsed': PoolStrings.endedBody(en, 1, null, lapsed: true),
      'tooManyGames': PoolStrings.tooManyGames(en),
      'pastGamesEmpty': PoolStrings.pastGamesEmpty(en),
      'pastGamesFailed': PoolStrings.pastGamesFailed(en),
      'shotNotSent': PoolStrings.shotNotSent(en),
      'shotNotChecked': PoolStrings.shotNotChecked(en),
      'inviteYouBreak': PoolStrings.inviteYouBreak(en),
      'inviteTheyBreak': PoolStrings.inviteTheyBreak(en, 'Ama'),
      'inviteNoClock': PoolStrings.inviteNoClock(en),
      'inviteNote': PoolStrings.inviteNote(en),
      'joinFailed': PoolStrings.joinFailed(en),
      'endGameBody': PoolStrings.endGameBody(en),
      'resignBody': PoolStrings.resignBody(en, null),
      'leaveFailed': PoolStrings.leaveFailed(en),
      'coachTableMine': PoolStrings.coachTable(en, mine: true),
      'coachTableTheirs': PoolStrings.coachTable(en, mine: false, name: 'Ama'),
      'coachAim': PoolStrings.coachAim(en),
      'coachPull': PoolStrings.coachPull(en),
      'coachSpin': PoolStrings.coachSpin(en),
      'coachBalls': PoolStrings.coachBalls(en),
      'firstOnEight': PoolStrings.firstOnEight(en),
      'aimLineBody': PoolStrings.aimLineBody(en),
      'stepControlsBody': PoolStrings.stepControlsBody(en),
      'cueLabel': PoolStrings.cueLabel(en),
      'rulerLabel': PoolStrings.rulerLabel(en),
      'spinTitle': PoolStrings.spinTitle(en),
      'aimAtTitle': PoolStrings.aimAtTitle(en),
      'aimAtPocketTitle': PoolStrings.aimAtPocketTitle(en, 3),
      for (final (a, b) in [(0, 0), (0, 400), (-300, -300), (400, 0)])
        'spinSaid $a $b': PoolStrings.spinSaid(en, a, b),
      for (final (i, line) in PoolStrings.howToPlay(en).indexed)
        'howToPlay $i': line,
      for (final rule in PoolStrings.rules(en)) 'rule ${rule.id}': rule.body,
    };
    sentences.forEach((key, text) => _expectSentence(text, reason: key));
  });

  test('the rules sheet has eight entries, and Why? finds each foul', () {
    expect(PoolStrings.rules(en), hasLength(8));
    final ids = {for (final rule in PoolStrings.rules(en)) rule.id};
    expect(ids, hasLength(8));
    for (final code in [...PoolStrings.foulCodes, 'eight']) {
      expect(ids, contains(PoolStrings.ruleFor(code)), reason: code);
    }
  });

  test('labels name the thing and never the wrong word', () {
    final labels = [
      PoolStrings.title(en),
      PoolStrings.tagline(en),
      PoolStrings.captionInvited(en, 'Ama'),
      PoolStrings.captionInvited(en, null),
      PoolStrings.captionInvitationSent(en),
      PoolStrings.inviteHeading(en, null),
      PoolStrings.inviteSentHeading(en, null),
      PoolStrings.cardDraw(en),
      PoolStrings.sendAgain(en),
      PoolStrings.skip(en),
      PoolStrings.skipLabel(en),
      PoolStrings.why(en),
      PoolStrings.whyLabel(en),
      PoolStrings.aimLine(en),
      PoolStrings.stepControls(en),
      PoolStrings.aimAt(en),
      PoolStrings.aimAtBall(en, 3),
      PoolStrings.aimAtPocket(en, 2),
      PoolStrings.nudge(en, 1, left: true),
      PoolStrings.nudge(en, 0.1, left: false),
      PoolStrings.shoot(en),
      PoolStrings.spinButton(en),
      PoolStrings.spinCentre(en),
      PoolStrings.callPocketLabel(en, 5),
      PoolStrings.placeHeadSpot(en),
      PoolStrings.placeCentre(en),
      PoolStrings.placeFootSpot(en),
      for (final d in PoolNudge.values) PoolStrings.moveCueBall(en, d),
      ...PoolStrings.powerNames(en),
      ...PoolStrings.spinPositions(en),
      PoolStrings.pastGameLabel(en, '16 Dec 2026', 'You won'),
    ];
    for (final label in labels) {
      expect(label, isNotEmpty);
      _expectKind(label, reason: label);
    }
    expect(PoolStrings.powerNames(en), hasLength(5));
    expect(PoolStrings.spinPositions(en), hasLength(9));
    expect(PoolStrings.title(en), 'Pool');
    expect(PoolStrings.tagline(en), '8-ball, one shot at a time');
  });
}
