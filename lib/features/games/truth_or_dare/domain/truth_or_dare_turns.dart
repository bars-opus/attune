/// Whose turn round [round] is (the envelope game, 2026-12-13): the
/// partner who accepted the invite plays the odd rounds, starting with
/// round 1; the one who started the game plays the even rounds.
///
/// After a saved round, though, the turn is the other partner's from
/// [previousPlayer] (the round before's player, 20270113100200): a game
/// begun under the old order (the initiator on odd rounds) keeps
/// alternating instead of handing one player two rounds in a row. A game
/// begun under this order gives the same answer either way.
///
/// The server holds the same rule (truth_or_dare_turn_player) and refuses
/// a round from anyone else.
String truthOrDareTurnPlayer({
  required String initiatorId,
  required String userA,
  required String userB,
  required int round,
  String? previousPlayer,
}) {
  if (previousPlayer == userA) return userB;
  if (previousPlayer == userB) return userA;
  final acceptor = initiatorId == userA ? userB : userA;
  return round.isOdd ? acceptor : initiatorId;
}
