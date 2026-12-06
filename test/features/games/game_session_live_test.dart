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
    // Truth or Dare's and 36 Questions' routers subscribe through the gate.
    for (final router in [
      'lib/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart',
      'lib/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart',
    ]) {
      expect(
        File(router).readAsStringSync(),
        contains('GameSessionGate('),
        reason: '$router does not subscribe to its own session',
      );
    }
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

  test('the scan looks only at the class that builds the gate, and skips '
      'comments', () {
    // A ref.watch( in another class lower in the file: allowed.
    expect(
      watchesAfterGate(
        'class _Router {\n'
        '  Widget build() {\n'
        '    return GameSessionGate(builder: (_, gate) => const Text(""));\n'
        '  }\n'
        '}\n'
        '\n'
        'class _Other {\n'
        '  Widget build() => Text(ref.watch(partnerNameProvider));\n'
        '}\n',
      ),
      isFalse,
    );
    // A comment that mentions it: allowed.
    expect(
      watchesAfterGate(
        'class _Router {\n'
        '  Widget build() {\n'
        '    return GameSessionGate(\n'
        '      // Never ref.watch( here: use gate.watch.\n'
        '      builder: (_, gate) => const Text(""),\n'
        '    );\n'
        '  }\n'
        '}\n',
      ),
      isFalse,
    );
    // A doc comment naming the gate above build, and the router's own
    // ref.watch( in build above the gate: allowed.
    expect(
      watchesAfterGate(
        'class _Router {\n'
        '  /// Builds a GameSessionGate( over the game.\n'
        '  Widget build() {\n'
        '    final id = ref.watch(currentUserIdProvider);\n'
        '    return GameSessionGate(builder: (_, gate) => Text(id));\n'
        '  }\n'
        '}\n',
      ),
      isFalse,
    );
    // A method below the gate in the same class: caught.
    expect(
      watchesAfterGate(
        'class _Router {\n'
        '  Widget build() {\n'
        '    return GameSessionGate(builder: (_, gate) => _game(gate));\n'
        '  }\n'
        '\n'
        '  Widget _game(GameGate gate) {\n'
        '    final name = ref.watch(partnerNameProvider);\n'
        '    return Text(name);\n'
        '  }\n'
        '}\n',
      ),
      isTrue,
    );
  });

  test('no screen builds a write gate by hand', () {
    // A screen gets its gates from the GameWriteGates mixin, which settles
    // them when the screen is drawn again from above; a gate built by hand
    // is back to each screen remembering to.
    final files =
        Directory('lib/features/games')
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (file) =>
                  file.path.endsWith('.dart') &&
                  !file.path.endsWith('platform/shell/game_write_gate.dart'),
            )
            .toList();
    expect(files, isNotEmpty);
    for (final file in files) {
      expect(
        buildsWriteGate(file.readAsStringSync()),
        isFalse,
        reason: '${file.path} calls GameWriteGate( itself',
      );
    }
  });

  test('the write gate scan finds a gate built by hand', () {
    expect(
      buildsWriteGate(
        'late final GameWriteGate _send = GameWriteGate(\n'
        '  rereading: () => false,\n'
        '  onChanged: () {},\n'
        ');\n',
      ),
      isTrue,
    );
    // The mixin's gate, and a comment naming the constructor: allowed.
    expect(
      buildsWriteGate(
        '// Not GameWriteGate( by hand:\n'
        'late final GameWriteGate _send = writeGate(rereading: () => false);\n',
      ),
      isFalse,
    );
  });
}

/// [source]'s lines that are not comments.
List<String> codeLines(String source) =>
    source
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('//'))
        .toList();

/// Whether `ref.watch(` follows a `GameSessionGate(` in the class that
/// builds it: from the gate to the class's closing `}` at column 0.
/// Comment lines are skipped.
bool watchesAfterGate(String source) {
  final lines = codeLines(source);
  for (var i = 0; i < lines.length; i++) {
    final at = lines[i].indexOf('GameSessionGate(');
    if (at < 0) continue;
    if (lines[i].substring(at).contains('ref.watch(')) return true;
    for (var j = i + 1; j < lines.length; j++) {
      if (lines[j].trimRight() == '}') break;
      if (lines[j].contains('ref.watch(')) return true;
    }
  }
  return false;
}

/// Whether [source] calls the `GameWriteGate(` constructor outside a
/// comment.
bool buildsWriteGate(String source) =>
    codeLines(source).any((line) => line.contains(RegExp(r'\bGameWriteGate\(')));
