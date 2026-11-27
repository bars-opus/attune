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
  testWidgets('settle() called from outside a build redraws, and only when '
      'it opens', (tester) async {
    await pumpProbe(tester);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('quiet'), findsOneWidget);

    // Still being read: settled from a listener, nothing changes and
    // nothing is drawn again.
    reread = const AsyncLoading<Object?>();
    final buildsBefore = probeBuilds;
    probe(tester).gate.settle();
    await tester.pump();
    expect(probeBuilds, buildsBefore);
    expect(find.text('quiet'), findsOneWidget);

    // Read back with data. The control: with nothing drawing it again,
    // the screen is still quiet.
    reread = const AsyncData<Object?>('the game');
    await tester.pump();
    expect(find.text('quiet'), findsOneWidget);
    // Settled from outside a build, it draws itself open.
    probe(tester).gate.settle();
    await tester.pump();
    expect(probeBuilds, buildsBefore + 1);
    expect(find.text('open'), findsOneWidget);
  });

  group('GameWriteGates', () {
    late ValueNotifier<bool> shown;
    late int rereads;
    late FutureProvider<int> read;
    late List<bool> done;

    setUp(() {
      shown = ValueNotifier(true);
      rereads = 0;
      read = FutureProvider<int>((ref) async => ++rereads);
      done = [];
    });
    tearDown(() => shown.dispose());

    /// The probe with the mixin, drawn (again) from above by a second pump;
    /// gone while [shown] is false, in the same ProviderScope.
    Future<void> pumpScreen(WidgetTester tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: ValueListenableBuilder<bool>(
                valueListenable: shown,
                builder:
                    (context, open, _) =>
                        open
                            ? _ScreenProbe(
                              write: () => write(),
                              rereading: () => gameRereading(reread),
                              read: read,
                              onDone: done.add,
                            )
                            : const Text('away'),
              ),
            ),
          ),
        ),
      );
    }

    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

    testWidgets('the screen gone before the write returns: run is true, '
        'nothing throws, and the re-read is still asked for', (tester) async {
      final held = Completer<void>();
      write = () async {
        calls++;
        await held.future;
      };
      await pumpScreen(tester);
      final container = containerOf(tester);
      expect(await container.read(read.future), 1);

      await tester.tap(find.text('Write'));
      await tester.pump();
      expect(find.text('quiet'), findsOneWidget);

      shown.value = false;
      await tester.pumpAndSettle();
      expect(find.text('away'), findsOneWidget);

      held.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(calls, 1);
      expect(done, [true]);
      // Marked, and read again although the screen has gone.
      expect(container.read(gameWriteLandedProvider('s1')), 1);
      expect(await container.read(read.future), 2);
    });

    testWidgets('a rebuild from above while the re-read is loading keeps '
        'the controls quiet, and one after it has data opens them', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(find.text('Write'));
      await tester.tap(find.text('Write B'));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.text('quiet'), findsOneWidget);
      expect(find.text('B quiet'), findsOneWidget);

      reread = const AsyncLoading<Object?>();
      await pumpScreen(tester);
      await tester.pump();
      expect(find.text('quiet'), findsOneWidget);
      expect(find.text('B quiet'), findsOneWidget);

      // The control: the data is in, but nothing has drawn the screen
      // again from above.
      reread = const AsyncData<Object?>('the game');
      await tester.pump();
      expect(find.text('quiet'), findsOneWidget);
      expect(find.text('B quiet'), findsOneWidget);

      // Drawn again from above: every gate the screen made opens.
      await pumpScreen(tester);
      await tester.pump();
      expect(find.text('open'), findsOneWidget);
      expect(find.text('B open'), findsOneWidget);
    });

    // A screen that is its own route: drawn again by what it reads, never
    // from above.
    late ValueNotifier<int> redraw;
    late int settleCalls;
    late int asked;
    late int settles;
    late List<String> drawn;

    Future<void> pumpOwnRoute(WidgetTester tester, {int calls = 1}) async {
      redraw = ValueNotifier(0);
      addTearDown(redraw.dispose);
      settleCalls = calls;
      asked = 0;
      settles = 0;
      drawn = [];
      useSurface(tester, phone);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: ValueListenableBuilder<bool>(
                valueListenable: shown,
                builder:
                    (context, open, _) =>
                        open
                            ? _OwnRouteProbe(
                              write: () => write(),
                              rereading: () {
                                settles++;
                                return gameRereading(reread);
                              },
                              redraw: redraw,
                              settleCalls: () => settleCalls,
                              onAsked: () => asked++,
                              drawn: drawn,
                            )
                            : const Text('away'),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('settleGatesAfterFrame opens a written gate after the frame '
        'that drew the data', (tester) async {
      reread = const AsyncLoading<Object?>();
      await pumpOwnRoute(tester);
      await tester.tap(find.text('Write'));
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(find.text('quiet'), findsOneWidget);

      // The control: the data is in, and nothing has drawn the screen.
      reread = const AsyncData<Object?>('the game');
      await tester.pump();
      expect(find.text('quiet'), findsOneWidget);

      // What it reads draws it again, and that build asks: quiet inside
      // the build, open after its frame.
      final askedBefore = asked;
      redraw.value++;
      await tester.pump();
      expect(asked, askedBefore + 1);
      expect(drawn.last, 'quiet');
      expect(tester.takeException(), isNull);
      await tester.pump();
      expect(find.text('open'), findsOneWidget);
      expect(drawn.last, 'open');

      await tester.tap(find.text('Write'));
      await tester.pumpAndSettle();
      expect(calls, 2);
    });

    testWidgets('called twice in one build it settles once', (tester) async {
      // Still being read: each settle looks at the read, and stays shut.
      reread = const AsyncLoading<Object?>();
      await pumpOwnRoute(tester, calls: 2);
      await tester.tap(find.text('Write'));
      await tester.pumpAndSettle();
      expect(find.text('quiet'), findsOneWidget);

      final askedBefore = asked;
      final settlesBefore = settles;
      redraw.value++;
      await tester.pump();
      expect(asked, askedBefore + 2);
      expect(settles, settlesBefore + 1);
      expect(find.text('quiet'), findsOneWidget);

      // With data, the next build's two calls open it once.
      reread = const AsyncData<Object?>('the game');
      redraw.value++;
      await tester.pump();
      expect(settles, settlesBefore + 2);
      await tester.pump();
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('the screen gone before the frame ends: nothing throws', (
      tester,
    ) async {
      reread = const AsyncLoading<Object?>();
      await pumpOwnRoute(tester);
      await tester.tap(find.text('Write'));
      await tester.pumpAndSettle();
      expect(find.text('quiet'), findsOneWidget);

      reread = const AsyncData<Object?>('the game');
      final askedBefore = asked;
      final settlesBefore = settles;
      goneBeforeTheFrameEnds(tester, shown);
      redraw.value++;
      await tester.pump();
      expect(tester.takeException(), isNull);
      // The control: the build asked, in the frame it went.
      expect(asked, askedBefore + 1);
      expect(find.text('away'), findsOneWidget);
      // Nothing was settled for a screen that has gone.
      expect(settles, settlesBefore);

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}

/// Takes [shown] away inside the frame about to be drawn: from a post-frame
/// callback added before that frame, so it runs ahead of every callback the
/// frame itself adds, and with the tree rebuilt and finalized at once, so a
/// widget the frame drew is gone before its own callbacks run.
void goneBeforeTheFrameEnds(WidgetTester tester, ValueNotifier<bool> shown) {
  tester.binding.addPostFrameCallback((_) {
    shown.value = false;
    final owner = tester.binding.buildOwner!;
    owner.buildScope(tester.binding.rootElement!);
    owner.finalizeTree();
  });
}

/// How often the probe has been built.
var probeBuilds = 0;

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
    probeBuilds++;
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

/// A screen as a game writes one: its gates from [GameWriteGates], the
/// container read before the await, and the re-read asked for once the
/// write has worked.
class _ScreenProbe extends StatefulWidget {
  const _ScreenProbe({
    required this.write,
    required this.rereading,
    required this.read,
    required this.onDone,
  });

  final Future<void> Function() write;
  final bool Function() rereading;
  final FutureProvider<int> read;
  final ValueChanged<bool> onDone;

  @override
  State<_ScreenProbe> createState() => _ScreenProbeState();
}

class _ScreenProbeState extends State<_ScreenProbe>
    with GameWriteGates<_ScreenProbe> {
  late final GameWriteGate gate = writeGate(
    rereading: () => widget.rereading(),
  );
  late final GameWriteGate second = writeGate(
    rereading: () => widget.rereading(),
  );

  Future<void> _send(GameWriteGate on) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final worked = await on.run(widget.write);
    if (worked) gameWriteLanded(container, 's1', [widget.read]);
    widget.onDone(worked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(onPressed: () => _send(gate), child: const Text('Write')),
        TextButton(
          onPressed: () => _send(second),
          child: const Text('Write B'),
        ),
        Text(gate.quiet ? 'quiet' : 'open'),
        Text(second.quiet ? 'B quiet' : 'B open'),
      ],
    );
  }
}

/// A screen that is its own route, as a game's router is: never drawn again
/// from above. A builder inside it -- where a session gate's data callback
/// sits -- is drawn again by [redraw], and while the write is written asks
/// [settleCalls] times for the gates to be settled after the frame.
class _OwnRouteProbe extends StatefulWidget {
  const _OwnRouteProbe({
    required this.write,
    required this.rereading,
    required this.redraw,
    required this.settleCalls,
    required this.onAsked,
    required this.drawn,
  });

  final Future<void> Function() write;
  final bool Function() rereading;
  final Listenable redraw;
  final int Function() settleCalls;
  final VoidCallback onAsked;

  /// What each build of the inner builder drew.
  final List<String> drawn;

  @override
  State<_OwnRouteProbe> createState() => _OwnRouteProbeState();
}

class _OwnRouteProbeState extends State<_OwnRouteProbe>
    with GameWriteGates<_OwnRouteProbe> {
  late final GameWriteGate gate = writeGate(
    rereading: () {
      // Through the screen's own context, as a game's screen reads its
      // container: a screen that has gone cannot.
      ProviderScope.containerOf(context, listen: false);
      return widget.rereading();
    },
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: () => gate.run(widget.write),
          child: const Text('Write'),
        ),
        ListenableBuilder(
          listenable: widget.redraw,
          builder: (context, _) {
            if (gate.written) {
              for (var i = 0; i < widget.settleCalls(); i++) {
                widget.onAsked();
                settleGatesAfterFrame();
              }
            }
            final text = gate.quiet ? 'quiet' : 'open';
            widget.drawn.add(text);
            return Text(text);
          },
        ),
      ],
    );
  }
}
