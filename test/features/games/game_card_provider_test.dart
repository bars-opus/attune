import 'dart:io';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the card provider is autoDispose', () {
    // A chat page loads 50 messages. Without autoDispose, every game card
    // ever scrolled past keeps a websocket subscription open for the rest
    // of the session -- all of them still streaming, none of them visible.
    //
    // Asserted on the provider's type rather than by observing a socket:
    // the leak is structural, and the type is what prevents it.
    // The type is the guarantee: a plain StreamProvider.family would be
    // StreamProvider<...>, not AutoDisposeStreamProvider<...>.
    expect(
      gameCardProvider('session-1'),
      isA<AutoDisposeStreamProvider<GameCardState?>>(),
      reason:
          'a non-autoDispose family holds one subscription per session for '
          'the life of the app',
    );
  });

  test('each session gets its own provider instance', () {
    // .family keys by argument: two cards for the same session must share
    // one subscription, and two different sessions must not collide.
    expect(gameCardProvider('a'), equals(gameCardProvider('a')));
    expect(gameCardProvider('a'), isNot(equals(gameCardProvider('b'))));
  });

  test('the card is read for the account signed in', () {
    // viewerAnswered and partnerAnswered are the viewer's: a card kept for
    // one account would tell the next one it is waiting. Watching the
    // games' account id makes another account's card a read of its own.
    // The behaviour is pinned in platform/game_account_test.dart.
    final source =
        File(
          'lib/features/games/presentation/providers/game_card_provider.dart',
        ).readAsStringSync();
    expect(source.contains('ref.watch(currentUserIdProvider);'), isTrue);
  });

  test('GameCardState.fromRow tolerates a partial row', () {
    // game_sessions carries columns that only some games populate --
    // current_turn_user_id is null for games where both partners answer
    // each round, winner_user_id for games nobody wins. A missing column
    // must not throw while a card is rendering mid-scroll.
    final state = GameCardState.fromRow(const {'game_type': 'mirror'});

    expect(state.gameType, 'mirror');
    expect(state.status, '');
    expect(state.currentTurnUserId, isNull);
    expect(state.winnerUserId, isNull);
    expect(state.currentRound, isNull);
  });

  test('fromRow reads the fields the card actually renders', () {
    final state = GameCardState.fromRow(const {
      'game_type': 'paint_ball',
      'status': 'active',
      'current_turn_user_id': 'u1',
      'winner_user_id': null,
      'current_round': 2,
      'total_rounds': 7,
    });

    expect(state.status, 'active');
    expect(state.currentTurnUserId, 'u1');
    expect(state.currentRound, 2);
    expect(state.totalRounds, 7);
  });

  test('the card actually fetches per-round state for session games', () {
    // GameCardState had viewerAnswered/partnerAnswered and a
    // withRoundState() helper, and gameCardLabel had fully tested
    // branches for both -- but NOTHING called the RPC. The fields were
    // always null, so every session game fell through to "Round 1 of 8"
    // no matter who had answered.
    //
    // Every unit test passed throughout: the label logic was correct in
    // isolation and the wiring was simply absent. This asserts the seam
    // between them.
    final source =
        File(
          'lib/features/games/presentation/providers/game_card_provider.dart',
        ).readAsStringSync();

    expect(
      source.contains('session_game_round_state'),
      isTrue,
      reason:
          'without this call viewerAnswered is always null and the card '
          'can never say whose move it is',
    );
    expect(
      source.contains('withRoundState('),
      isTrue,
      reason: 'the fetched state must reach the card state',
    );
    // The fetch is awaited inside load(), which both subscriptions call.
    // Asserted on the await rather than on asyncMap: the card now merges
    // two streams through a controller, so the operator it used to use is
    // an implementation detail that changed.
    expect(
      source.contains('await supabase.rpc('),
      isTrue,
      reason: 'the round-state fetch must be awaited before emitting',
    );
  });

  test('round state is fetched for every game without its own turn', () {
    // The gate was a list of the three session games, which silently
    // excluded This or That, Truth or Dare and 36 Questions: their cards
    // could only show a round count, because the one call that knows
    // whose move it is was never made for them.
    //
    // Only Paint Ball sets current_turn_user_id, so the question is
    // "does this session already say whose turn it is?" -- not a list
    // that has to be remembered whenever a game is added.
    final source =
        File(
          'lib/features/games/presentation/providers/game_card_provider.dart',
        ).readAsStringSync();

    expect(
      source.contains('state.currentTurnUserId != null'),
      isTrue,
      reason: 'the card must ask the session, not a hardcoded game list',
    );
    expect(
      source.contains('if (!isSessionGame(state.gameType)'),
      isFalse,
      reason:
          'gating on a list of game types silently excludes every game '
          'added after it was written',
    );
  });

  test('a This or That card reads the play state', () {
    final source =
        File(
          'lib/features/games/presentation/providers/game_card_provider.dart',
        ).readAsStringSync();
    expect(source.contains("'this_or_that_play_state'"), isTrue);
  });

  test('withThisOrThatPlayState reads counts, lock-in and the reveal', () {
    final state = GameCardState.fromRow({
      'game_type': 'this_or_that',
      'status': 'completed',
      'total_rounds': 10,
    });
    final read = state.withThisOrThatPlayState({
      'my_answered_count': 10,
      'partner_answered_count': 9,
      'my_locked_at': '2026-12-13T09:00:00Z',
      'partner_locked_at': null,
      'my_reveal_seen_at': null,
    });
    expect(read.answeredCount, 10);
    expect(read.partnerAnsweredCount, 9);
    expect(read.viewerLockedIn, isTrue);
    expect(read.revealUnseen, isTrue);
    expect(read.totalRounds, 10);

    final seen = state.withThisOrThatPlayState({
      'my_answered_count': 10,
      'partner_answered_count': 10,
      'my_locked_at': '2026-12-13T09:00:00Z',
      'partner_locked_at': '2026-12-13T10:00:00Z',
      'my_reveal_seen_at': '2026-12-13T11:00:00Z',
    });
    expect(seen.revealUnseen, isFalse);
  });

  test('a 36 Questions card reads the answers waiting to be read', () {
    final source =
        File(
          'lib/features/games/presentation/providers/game_card_provider.dart',
        ).readAsStringSync();
    expect(source.contains("'thirty_six_play_state'"), isTrue);
    final read = GameCardState.fromRow({
      'game_type': '36_questions',
      'status': 'active',
    }).withThirtySixPlayState({'seen_round_ids': [], 'unseen_reveals': 3});
    expect(read.unseenReveals, 3);
  });

  test('the card watches rounds, not only the session', () {
    // Answering writes to game_session_rounds; the game_sessions row does
    // not change. Streaming only the session meant the card computed its
    // label once when it first built and never again -- "Round 1/10"
    // stayed on screen no matter who answered, and the partner was never
    // told it was their turn.
    //
    // This is the bug that survived three earlier fixes: the trigger, the
    // Mirror truth, and the game-type gate were all real, but none of
    // them could show while the card never re-rendered.
    final source =
        File(
          'lib/features/games/presentation/providers/game_card_provider.dart',
        ).readAsStringSync();

    expect(
      source.contains("from('game_session_rounds')"),
      isTrue,
      reason: 'without a rounds subscription the card cannot notice an answer',
    );
    expect(
      source.contains("from('game_sessions')"),
      isTrue,
      reason: 'the session still drives status and round counts',
    );
  });

  test('both subscriptions are released', () {
    // Two streams per card now. A chat page loads 50 messages, so leaking
    // either would hold websockets for every game ever scrolled past.
    final source =
        File(
          'lib/features/games/presentation/providers/game_card_provider.dart',
        ).readAsStringSync();

    final dispose = source.substring(source.indexOf('ref.onDispose(() {'));
    expect(dispose.contains('sessionSub.cancel()'), isTrue);
    expect(dispose.contains('roundSub.cancel()'), isTrue);
    expect(dispose.contains('controller.close()'), isTrue);
  });

  test('both subscriptions pass an error on', () {
    // A failed stream used to be silence: the chat card never said it could
    // not load, and the landing page waited out its six seconds. Each
    // listen hands its error to the card's own stream.
    final source =
        File(
          'lib/features/games/presentation/providers/game_card_provider.dart',
        ).readAsStringSync();

    final listens = [
      source.substring(
        source.indexOf('final sessionSub = sessionRows.listen('),
        source.indexOf('final roundSub = roundRows.listen('),
      ),
      source.substring(
        source.indexOf('final roundSub = roundRows.listen('),
        source.indexOf('ref.onDispose(() {'),
      ),
    ];
    expect(listens, hasLength(2));
    for (final listen in listens) {
      expect(listen, isNotEmpty);
      final handler = listen.indexOf('onError:');
      expect(handler, isNot(-1), reason: listen);
      final after = listen.substring(handler);
      expect(after, contains('controller.isClosed'), reason: listen);
      expect(after, contains('controller.addError(error, stack)'), reason: listen);
    }
    expect('onError:'.allMatches(source), hasLength(2));
  });
}
