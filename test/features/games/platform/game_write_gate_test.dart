import 'dart:async';

import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_test_support.dart';

/// The write gate: one write at a time from a session screen, said in place
/// when it fails, and quiet after one that worked until the game has been
/// read again with data.
void main() {
  late int calls;
  late Future<void> Function() write;

  /// What the screen above is reading again, as the gate is told.
  late AsyncValue<Object?> reread;

  setUp(() {
    calls = 0;
    write = () async => calls++;
    reread = const AsyncData<Object?>(null);
  });

  /// The probe, drawn (again) from above: a second pump is the router
  /// drawing the screen again once it has read the game.
  Future<void> pumpProbe(WidgetTester tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _Probe(
            write: () => write(),
            rereading: () => gameRereading(reread),
          ),
        ),
      ),
    );
  }

  _ProbeState probe(WidgetTester tester) =>
      tester.state<_ProbeState>(find.byType(_Probe));

  final button = find.text('Write');

  /// The button's tap, called straight: two in one frame reach it before
  /// any rebuild could take it away.
  void tapNow(WidgetTester tester) =>
      tester.widget<TextButton>(find.byType(TextButton)).onPressed!();

  testWidgets('two taps in one frame run one write', (tester) async {
    final held = Completer<void>();
    write = () async {
      calls++;
      await held.future;
    };
    await pumpProbe(tester);
    expect(button, findsOneWidget);

    tapNow(tester);
    tapNow(tester);
    expect(calls, 1);
    await tester.pump();
    expect(find.text('quiet'), findsOneWidget);

    held.complete();
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('a write that throws fails in place and can be run again', (
    tester,
  ) async {
    var failing = true;
    write = () async {
      calls++;
      if (failing) throw Exception('offline');
    };
    await pumpProbe(tester);

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(probe(tester).gate.failed, isTrue);
    expect(probe(tester).gate.quiet, isFalse);
    expect(probe(tester).gate.written, isFalse);
    expect(find.text('failed'), findsOneWidget);
    expect(find.text('open'), findsOneWidget);

    failing = false;
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(probe(tester).gate.failed, isFalse);
    expect(probe(tester).gate.written, isTrue);
    expect(find.text('failed'), findsNothing);
  });

  testWidgets('a write that worked stays quiet until the re-read has data', (
    tester,
  ) async {
    await pumpProbe(tester);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(probe(tester).gate.written, isTrue);
    expect(find.text('quiet'), findsOneWidget);

    // Still being read: drawn again from above, it stays shut, and a tap
    // writes nothing.
    reread = const AsyncLoading<Object?>();
    await pumpProbe(tester);
    expect(find.text('quiet'), findsOneWidget);
    tapNow(tester);
    await tester.pumpAndSettle();
    expect(calls, 1);

    // A re-read still loading over the last data has not settled either.
    reread = const AsyncLoading<Object?>().copyWithPrevious(
      const AsyncData<Object?>('the last game'),
    );
    expect(reread.hasValue, isTrue);
    await pumpProbe(tester);
    expect(find.text('quiet'), findsOneWidget);

    // Read back with data: drawn again, it opens.
    reread = const AsyncData<Object?>('the game');
    await pumpProbe(tester);
    await tester.pump();
    expect(find.text('open'), findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(calls, 2);
  });

  testWidgets('a re-read that failed keeps it shut', (tester) async {
    await pumpProbe(tester);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('quiet'), findsOneWidget);

    reread = AsyncError<Object?>(Exception('offline'), StackTrace.empty);
    await pumpProbe(tester);
    await tester.pump();
    expect(find.text('quiet'), findsOneWidget);
    tapNow(tester);
    await tester.pumpAndSettle();
    expect(calls, 1);

    // A failure over the last data is still a failure.
    reread = AsyncError<Object?>(
      Exception('offline'),
      StackTrace.empty,
    ).copyWithPrevious(const AsyncData<Object?>('the last game'));
    expect(reread.hasValue, isTrue);
    await pumpProbe(tester);
    await tester.pump();
    expect(find.text('quiet'), findsOneWidget);

    // The control: with data, the same redraw opens it.
    reread = const AsyncData<Object?>('the game');
    await pumpProbe(tester);
    await tester.pump();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a write the player backed out of opens the gate again, and '
      'nothing has failed', (tester) async {
    var declining = true;
    write = () async {
      calls++;
      if (declining) throw const GameWriteDeclined();
    };
    await pumpProbe(tester);

    var ran = await probe(tester).gate.run(write);
    await tester.pump();
    expect(ran, isFalse);
    expect(calls, 1);
    expect(probe(tester).gate.failed, isFalse);
    expect(probe(tester).gate.error, isNull);
    expect(probe(tester).gate.written, isFalse);
    expect(probe(tester).gate.quiet, isFalse);
    expect(find.text('failed'), findsNothing);
    expect(find.text('open'), findsOneWidget);

    // A second run goes ahead.
    declining = false;
    ran = await probe(tester).gate.run(write);
    await tester.pump();
    expect(ran, isTrue);
    expect(calls, 2);
    expect(probe(tester).gate.written, isTrue);
  });

  testWidgets('a failed write keeps what it threw', (tester) async {
    final thrown = Exception('offline');
    write = () async {
      calls++;
      throw thrown;
    };
    await pumpProbe(tester);

    final ran = await probe(tester).gate.run(write);
    await tester.pump();
    expect(ran, isFalse);
    expect(probe(tester).gate.failed, isTrue);
    expect(probe(tester).gate.error, same(thrown));

    // Cleared when the next run starts, before it has finished.
    final held = Completer<void>();
    write = () async {
      calls++;
      await held.future;
    };
    final next = probe(tester).gate.run(write, control: 'second');
    expect(probe(tester).gate.busy, 'second');
    expect(probe(tester).gate.error, isNull);
    expect(probe(tester).gate.failed, isFalse);
    held.complete();
    expect(await next, isTrue);
    expect(probe(tester).gate.busy, isNull);
  });
}

/// A screen with one write: its button, and what the gate says.
class _Probe extends StatefulWidget {
  const _Probe({required this.write, required this.rereading});

  final Future<void> Function() write;
  final bool Function() rereading;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  late final GameWriteGate gate = GameWriteGate(
    rereading: () => widget.rereading(),
    onChanged: () {
      if (mounted) setState(() {});
    },
  );

  @override
  void didUpdateWidget(_Probe oldWidget) {
    super.didUpdateWidget(oldWidget);
    gate.settle();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Always live: the gate itself refuses a write while it is quiet.
        TextButton(
          onPressed: () => gate.run(widget.write),
          child: const Text('Write'),
        ),
        Text(gate.quiet ? 'quiet' : 'open'),
        if (gate.failed) const Text('failed'),
      ],
    );
  }
}
