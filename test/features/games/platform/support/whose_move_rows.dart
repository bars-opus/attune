import 'package:attune/features/games/platform/game_landing_state.dart';

/// The contract file this fixture stands for.
const whoseMoveContractFile = 'supabase/tests/whose_move_contracts.sql';

/// The blocks of [whoseMoveContractFile] that answer no member a row, and
/// so have no entry in [whoseMoveRows]:
/// - wrapper_intact: reads the function's definition and grants, no session.
/// - not_active_as_before: every member reads no row.
/// - tod_past_last_round: every member reads no row.
/// - outsider_no_row: answers only an outsider and no user at all.
/// - this_or_that_last_revealed: every member reads no row.
/// - closed_chapter_silent: what it pins is no row to former members; its
///   control repeats rows of tod_answered, word_hunt_one_finished and
///   this_or_that_revealed, which have entries of their own.
const whoseMoveBlocksWithNoMemberRow = {
  'wrapper_intact',
  'not_active_as_before',
  'tod_past_last_round',
  'outsider_no_row',
  'this_or_that_last_revealed',
  'closed_chapter_silent',
};

/// One answer of the server and what the app makes of it.
///
/// [viewer] and [partner] are session_game_round_state's viewer_answered
/// and partner_answered as the block asserts the member reads them;
/// [sessionStatus] is game_sessions.status at that read (no entry's session
/// names a turn in current_turn_user_id that the card reads, except Snakes
/// and Ladders', whose card never asks for this row: its entry says what the
/// row alone would mean). [status] and [moveKnown] are what
/// landingStateFromCard gives for that card.
typedef WhoseMoveRow =
    ({
      String block,
      String gameType,
      String sessionStatus,
      bool? viewer,
      bool? partner,
      GameLandingStatus status,
      bool moveKnown,
    });

/// What the server says in each state of ST/whose_move_contracts.sql, and what the app makes of it.
/// One entry per contract block that answers a member, by the block's id.
///
/// In the file's order, both partners' rows. Where a block reads the same
/// pair of rows more than once (in both couples, or round after round), the
/// pair is written once.
const whoseMoveRows = <WhoseMoveRow>[
  // thirty_six_nobody: a (f,f), b (f,f).
  (
    block: 'thirty_six_nobody',
    gameType: '36_questions',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'thirty_six_nobody',
    gameType: '36_questions',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  // thirty_six_one_answered: a answered (t,f), b (f,t); a's answer removed:
  // a (f,f), b (f,f).
  (
    block: 'thirty_six_one_answered',
    gameType: '36_questions',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  (
    block: 'thirty_six_one_answered',
    gameType: '36_questions',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'thirty_six_one_answered',
    gameType: '36_questions',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'thirty_six_one_answered',
    gameType: '36_questions',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  // mirror_subject: the subject a (t,f), b (f,t).
  (
    block: 'mirror_subject',
    gameType: 'mirror',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  (
    block: 'mirror_subject',
    gameType: 'mirror',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  // slots_one_answered: a (t,f), b (f,t).
  (
    block: 'slots_one_answered',
    gameType: 'sliding_scale',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  (
    block: 'slots_one_answered',
    gameType: 'sliding_scale',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  // tod_open_turn: the turn player a (f,t), b (t,f).
  (
    block: 'tod_open_turn',
    gameType: 'truth_or_dare',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'tod_open_turn',
    gameType: 'truth_or_dare',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  // snakes_as_before: a (f,f), b (f,f).
  (
    block: 'snakes_as_before',
    gameType: 'snakes_and_ladders',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'snakes_as_before',
    gameType: 'snakes_and_ladders',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  // tot_not_active_picked: 'abandoned', a (f,f), b (f,f); 'completed', a
  // (f,f), b (f,f). The app does not read the row for a session not in
  // play: the session's status decides.
  (
    block: 'tot_not_active_picked',
    gameType: 'this_or_that',
    sessionStatus: 'abandoned',
    viewer: false,
    partner: false,
    status: GameLandingStatus.fresh,
    moveKnown: true,
  ),
  (
    block: 'tot_not_active_picked',
    gameType: 'this_or_that',
    sessionStatus: 'abandoned',
    viewer: false,
    partner: false,
    status: GameLandingStatus.fresh,
    moveKnown: true,
  ),
  (
    block: 'tot_not_active_picked',
    gameType: 'this_or_that',
    sessionStatus: 'completed',
    viewer: false,
    partner: false,
    status: GameLandingStatus.finished,
    moveKnown: true,
  ),
  (
    block: 'tot_not_active_picked',
    gameType: 'this_or_that',
    sessionStatus: 'completed',
    viewer: false,
    partner: false,
    status: GameLandingStatus.finished,
    moveKnown: true,
  ),
  // other_games_after_pick: 36 Questions a (f,f), b (f,f); Mirror a (t,f),
  // b (f,t); Sliding Scale a (t,f), b (f,t).
  (
    block: 'other_games_after_pick',
    gameType: '36_questions',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'other_games_after_pick',
    gameType: '36_questions',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'other_games_after_pick',
    gameType: 'mirror',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  (
    block: 'other_games_after_pick',
    gameType: 'mirror',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'other_games_after_pick',
    gameType: 'sliding_scale',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  (
    block: 'other_games_after_pick',
    gameType: 'sliding_scale',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  // tod_card_not_turned_first: the inviter b (f,t), a (t,f).
  (
    block: 'tod_card_not_turned_first',
    gameType: 'truth_or_dare',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'tod_card_not_turned_first',
    gameType: 'truth_or_dare',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  // tod_answered: the reader qa (f,t), the answerer qb (t,f).
  (
    block: 'tod_answered',
    gameType: 'truth_or_dare',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'tod_answered',
    gameType: 'truth_or_dare',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  // tod_card_not_turned_next, in P and in Q: the member who is not the
  // inviter (f,t), the inviter (t,f).
  (
    block: 'tod_card_not_turned_next',
    gameType: 'truth_or_dare',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'tod_card_not_turned_next',
    gameType: 'truth_or_dare',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  // tod_last_answered, every round before and after its card is answered:
  // the waited-on member (f,t), the other (t,f).
  (
    block: 'tod_last_answered',
    gameType: 'truth_or_dare',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'tod_last_answered',
    gameType: 'truth_or_dare',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  // word_hunt_nobody_finished, accepted and then both started, in P and in
  // Q: a (f,f), b (f,f). Decision 44: Your turn.
  (
    block: 'word_hunt_nobody_finished',
    gameType: 'word_hunt',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'word_hunt_nobody_finished',
    gameType: 'word_hunt',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  // word_hunt_one_finished, in P and in Q: the one who gave up (t,f); the
  // one still hunting (f,f), as before.
  (
    block: 'word_hunt_one_finished',
    gameType: 'word_hunt',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  (
    block: 'word_hunt_one_finished',
    gameType: 'word_hunt',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  // this_or_that_one_picked: nobody picked, a (f,f), b (f,f); a picked (and
  // then changed the pick), a (t,f), b (f,t).
  (
    block: 'this_or_that_one_picked',
    gameType: 'this_or_that',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'this_or_that_one_picked',
    gameType: 'this_or_that',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'this_or_that_one_picked',
    gameType: 'this_or_that',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  (
    block: 'this_or_that_one_picked',
    gameType: 'this_or_that',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  // this_or_that_revealed, rounds 1 and 2, in P and in Q: the chooser of
  // the next card (f,t), the other (t,f).
  (
    block: 'this_or_that_revealed',
    gameType: 'this_or_that',
    sessionStatus: 'active',
    viewer: false,
    partner: true,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'this_or_that_revealed',
    gameType: 'this_or_that',
    sessionStatus: 'active',
    viewer: true,
    partner: false,
    status: GameLandingStatus.waiting,
    moveKnown: true,
  ),
  // this_or_that_round_begun: the next card chosen, nobody picked: a
  // (f,f), b (f,f). As every other game's (f,f): Your turn.
  (
    block: 'this_or_that_round_begun',
    gameType: 'this_or_that',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
  (
    block: 'this_or_that_round_begun',
    gameType: 'this_or_that',
    sessionStatus: 'active',
    viewer: false,
    partner: false,
    status: GameLandingStatus.yourTurn,
    moveKnown: true,
  ),
];
