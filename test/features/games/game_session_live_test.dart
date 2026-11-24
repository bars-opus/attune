import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a live provider exists for an individual session', () {
    // The hub refreshes live, but the game SCREENS did not: none of the
    // four had a subscription or a poll, so while waiting on a partner
    // nothing updated until the user tapped something. That is the state
    // a player sits in for most of a turn-based game.
    final src =
        File(
          'lib/features/games/presentation/providers/game_session_live_provider.dart',
        ).readAsStringSync();

    expect(src, contains('gameSessionLiveProvider'));
    expect(
      src,
      contains('PostgresChangeEvent.all'),
      reason:
          'a partner answering is an UPDATE to the session or an INSERT of '
          'a round, and a screen waiting on them needs both',
    );
  });

  test('it watches rounds as well as the session row', () {
    // Most turn-based progress lands in game_session_rounds, not on the
    // session: a partner submitting an answer updates a ROUND. Watching
    // only game_sessions would miss exactly the event the waiting screen
    // exists for.
    final src =
        File(
          'lib/features/games/presentation/providers/game_session_live_provider.dart',
        ).readAsStringSync();

    expect(src, contains("table: 'game_sessions'"));
    expect(src, contains("table: 'game_session_rounds'"));
  });

  test('the channel is torn down with the provider', () {
    final src =
        File(
          'lib/features/games/presentation/providers/game_session_live_provider.dart',
        ).readAsStringSync();

    expect(src, contains('onDispose'));
    expect(src, contains('removeChannel'));
  });

  test('the game routers watch it', () {
    // A StreamProvider nothing listens to is never created, so the
    // subscription would simply never open.
    for (final path in [
      'lib/features/games/this_or_that/presentation/screens/this_or_that_session_router_screen.dart',
      // The platform's session gate, which Truth or Dare's router builds
      // (below).
      'lib/features/games/platform/shell/game_session_gate.dart',
    ]) {
      expect(
        File(path).readAsStringSync(),
        contains('ref.watch(gameSessionLiveProvider('),
        reason: '$path does not subscribe to its own session',
      );
    }
    // Truth or Dare's router subscribes through the gate.
    const truthOrDare =
        'lib/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
    expect(
      File(truthOrDare).readAsStringSync(),
      contains('GameSessionGate('),
      reason: '$truthOrDare does not subscribe to its own session',
    );
  });

  test('in a file that builds a session gate, no ref.watch( comes after it', () {
    // The gate's builder runs while the gate builds: a ref.watch( there is
    // the screen's own ref, subscribed outside the screen's build. A read
    // is watched in the screen's build above the gate, or with gate.watch.
    final files =
        Directory('lib/features/games')
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (file) =>
                  file.path.endsWith('.dart') &&
                  !file.path.endsWith('platform/shell/game_session_gate.dart') &&
                  file.readAsStringSync().contains('GameSessionGate('),
            )
            .toList();
    expect(files, isNotEmpty);
    for (final file in files) {
      expect(
        watchesAfterGate(file.readAsStringSync()),
        isFalse,
        reason: '${file.path} calls ref.watch( after GameSessionGate(',
      );
    }
  });

  test('the scan finds a ref.watch( after the gate', () {
    // The positive control: a file that would break the rule is caught.
    expect(
      watchesAfterGate(
        'return GameSessionGate(builder: (_, gate) => '
        'Text(ref.watch(partnerNameProvider)));',
      ),
      isTrue,
    );
    expect(
      watchesAfterGate(
        'final id = ref.watch(currentUserIdProvider);\n'
        'return GameSessionGate(builder: (_, gate) => Text(id));',
      ),
      isFalse,
    );
  });
}

/// Whether `ref.watch(` appears anywhere after the first `GameSessionGate(`
/// in [source].
bool watchesAfterGate(String source) {
  final gate = source.indexOf('GameSessionGate(');
  return gate >= 0 && source.indexOf('ref.watch(', gate) >= 0;
}
