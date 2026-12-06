import 'dart:async';

import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/controlled_live.dart';
import 'support/game_test_support.dart';

/// The session gate: what a session screen stands on, read again when it
/// opens, on every live event and by Try again, under the rules phase 3a
/// paid for.
void main() {
  const sessionId = 's1';

  late ControlledLive live;

  // What the first read answers, and how it behaves.
  late String answer;
  late int reads;
  late bool fail;
  Completer<void>? hold;

  // A second read, for the nested case.
  late String second;
  late int secondReads;
  Completer<void>? holdSecond;

  // Dropped by Try again only: a family, as a relationship's members are.
  late int extraReads;

  late FutureProvider<String> first;
  late FutureProvider<String> other;
  late ProviderFamily<int, String> extraFamily;

  // What the gate drew.
  late int builds;
  late int loadings;
  late ValueNotifier<bool> shown;

  setUp(() {
    live = ControlledLive();
    answer = 'one';
    reads = 0;
    fail = false;
    hold = null;
    second = 'inner one';
    secondReads = 0;
    holdSecond = null;
    extraReads = 0;
    builds = 0;
    loadings = 0;
    shown = ValueNotifier(true);

    first = FutureProvider<String>((ref) async {
      reads++;
      final held = hold;
      if (held != null) await held.future;
      if (fail) throw Exception('offline');
      return answer;
    });
    other = FutureProvider<String>((ref) async {
      secondReads++;
      final held = holdSecond;
      if (held != null) await held.future;
      return second;
    });
    extraFamily = Provider.family<int, String>((ref, _) => ++extraReads);
  });
  tearDown(() async {
    await live.close();
    shown.dispose();
  });

  /// The gate, over [builder]; removed while [shown] is false and put back
  /// when it is true again, in the same ProviderScope.
  Future<void> pumpGate(
    WidgetTester tester, {
    bool signedIn = true,
    List<ProviderOrFamily> Function()? reads,
    List<ProviderOrFamily> Function()? retryAlso,
    ProviderListenable<AsyncValue<void>>? ownLive,
    Widget Function(BuildContext context, GameGate gate)? builder,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        // Material, for the text field.
        Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: shown,
            builder:
                (context, open, _) =>
                    open
                        ? GameSessionGate(
                          sessionId: sessionId,
                          reads: reads?.call() ?? [first],
                          retryAlso: retryAlso?.call() ?? [extraFamily],
                          live: ownLive,
                          signedIn: signedIn,
                          loading: (_) {
                            loadings++;
                            return const Text('loading');
                          },
                          signIn: (_) => const Text('sign in'),
                          error:
                              (_, retry, busy) => Column(
                                children: [
                                  const Text('error'),
                                  if (busy) const Text('busy'),
                                  TextButton(
                                    onPressed: retry,
                                    child: const Text('Try again'),
                                  ),
                                ],
                              ),
                          builder:
                              builder ??
                              (context, gate) {
                                builds++;
                                return gate.when(
                                  first,
                                  data:
                                      (value) => Column(
                                        children: [
                                          Text(value),
                                          const TextField(),
                                        ],
                                      ),
                                );
                              },
                        )
                        : const Text('away'),
          ),
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: [live.override],
      ),
    );
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

  testWidgets('opened a second time in one app run, it reads again and shows '
      'loading, not the last visit', (tester) async {
    await pumpGate(tester);
    await tester.pumpAndSettle();
    expect(find.text('one'), findsOneWidget);
    expect(reads, 1);
    // The control: a settled read is not the loading screen.
    expect(find.text('loading'), findsNothing);

    shown.value = false;
    await tester.pumpAndSettle();
    expect(find.text('away'), findsOneWidget);
    answer = 'two';

    // The same container: the read is still cached from the first visit.
    shown.value = true;
    await tester.pump();
    expect(find.text('loading'), findsOneWidget);
    expect(find.text('one'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('two'), findsOneWidget);
    expect(find.text('loading'), findsNothing);
    expect(reads, 2);
  });

  testWidgets('a live event reads again and keeps the screen meanwhile', (
    tester,
  ) async {
    await pumpGate(tester);
    await tester.pumpAndSettle();
    expect(find.text('one'), findsOneWidget);
    expect(reads, 1);

    answer = 'two';
    final held = Completer<void>();
    hold = held;
    live.fire();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(reads, 2);
    expect(find.text('one'), findsOneWidget);
    expect(find.text('loading'), findsNothing);

    held.complete();
    await tester.pumpAndSettle();
    expect(find.text('two'), findsOneWidget);
    expect(find.text('one'), findsNothing);
  });

  testWidgets('a live refresh that fails keeps the screen and what was typed', (
    tester,
  ) async {
    await pumpGate(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'half a thought');
    await tester.pump();

    fail = true;
    live.fire();
    await tester.pumpAndSettle();
    expect(reads, 2);
    expect(find.text('one'), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'half a thought',
    );
    // The gate's error is not what the player meets.
    expect(find.text('error'), findsNothing);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('after a write that worked, a re-read that fails is the error', (
    tester,
  ) async {
    await pumpGate(tester);
    await tester.pumpAndSettle();
    expect(find.text('one'), findsOneWidget);
    final container = containerOf(tester);

    // The control: a re-read nobody marked, failing, keeps the data.
    fail = true;
    container.invalidate(first);
    await tester.pumpAndSettle();
    expect(reads, 2);
    expect(find.text('one'), findsOneWidget);
    expect(find.text('error'), findsNothing);

    // Read back well, so the next failure starts from data.
    fail = false;
    container.invalidate(first);
    await tester.pumpAndSettle();
    expect(reads, 3);
    expect(find.text('one'), findsOneWidget);

    // A write worked: marked, then read again, and the read fails.
    fail = true;
    markGameWriteLanded(container, sessionId);
    container.invalidate(first);
    await tester.pumpAndSettle();
    expect(reads, 4);
    expect(find.text('error'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('one'), findsNothing);
  });

  testWidgets(
    'Try again reads again, busy meanwhile, and drops retryAlso too',
    (tester) async {
      fail = true;
      await pumpGate(tester);
      await tester.pumpAndSettle();
      expect(find.text('error'), findsOneWidget);
      expect(find.text('busy'), findsNothing);
      final container = containerOf(tester);
      // The extra read, made once before Try again.
      expect(container.read(extraFamily('relationship')), 1);
      final readsBefore = reads;

      fail = false;
      final held = Completer<void>();
      hold = held;
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(reads, readsBefore + 1);
      expect(find.text('error'), findsOneWidget);
      expect(find.text('busy'), findsOneWidget);
      // Dropped: read again, it is built again.
      expect(container.read(extraFamily('relationship')), 2);

      held.complete();
      await tester.pumpAndSettle();
      expect(find.text('one'), findsOneWidget);
      expect(find.text('error'), findsNothing);
      expect(find.text('busy'), findsNothing);
    },
  );

  testWidgets('signed out shows the sign-in screen and builds nothing else', (
    tester,
  ) async {
    await pumpGate(tester, signedIn: false);
    await tester.pumpAndSettle();
    expect(find.text('sign in'), findsOneWidget);
    expect(builds, 0);
    expect(find.text('loading'), findsNothing);
    expect(find.text('one'), findsNothing);

    // The control: signed in, the same gate builds the game.
    await pumpGate(tester);
    await tester.pumpAndSettle();
    expect(find.text('sign in'), findsNothing);
    expect(builds, greaterThan(0));
    expect(find.text('one'), findsOneWidget);
  });

  testWidgets('a second read has flags of its own', (tester) async {
    Widget nested(BuildContext context, GameGate gate) => gate.when(
      first,
      data:
          (outer) => gate.when(other, data: (inner) => Text('$outer / $inner')),
    );
    await pumpGate(tester, reads: () => [first, other], builder: nested);
    await tester.pumpAndSettle();
    expect(find.text('one / inner one'), findsOneWidget);
    expect(secondReads, 1);

    shown.value = false;
    await tester.pumpAndSettle();
    second = 'inner two';

    // Opened again: the outer read lands at once, the inner one is held.
    // Settling the outer does not settle the inner: the inner is the
    // loading screen, not the last visit's.
    final held = Completer<void>();
    holdSecond = held;
    shown.value = true;
    await tester.pump();
    // The gate's first frame asks for nothing: one frame more.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(reads, 2);
    expect(secondReads, 2);
    expect(find.text('loading'), findsOneWidget);
    expect(find.textContaining('inner one'), findsNothing);

    held.complete();
    await tester.pumpAndSettle();
    expect(find.text('one / inner two'), findsOneWidget);
    expect(find.text('loading'), findsNothing);
  });

  testWidgets('gameWriteLanded marks and drops the reads in one call', (
    tester,
  ) async {
    await pumpGate(tester);
    await tester.pumpAndSettle();
    expect(find.text('one'), findsOneWidget);
    final container = containerOf(tester);
    final landedBefore = container.read(gameWriteLandedProvider(sessionId));

    fail = true;
    gameWriteLanded(container, sessionId, [first]);
    expect(
      container.read(gameWriteLandedProvider(sessionId)),
      landedBefore + 1,
    );
    await tester.pumpAndSettle();
    expect(reads, 2);
    // Marked before the re-read: its failure is the error, not the old
    // screen.
    expect(find.text('error'), findsOneWidget);
    expect(find.text('one'), findsNothing);
  });

  testWidgets('plain: an error is the error screen, busy while it is read '
      'again by Try again', (tester) async {
    var nameReads = 0;
    var nameFails = true;
    Completer<void>? holdName;
    final name = FutureProvider<String>((ref) async {
      nameReads++;
      final held = holdName;
      if (held != null) await held.future;
      if (nameFails) throw Exception('offline');
      return 'Ama';
    });
    await pumpGate(
      tester,
      retryAlso: () => [name],
      builder:
          (context, gate) => gate.when(
            first,
            data:
                (value) => gate.plain(
                  gate.watch(name),
                  data: (partner) => Text('$value with $partner'),
                ),
          ),
    );
    await tester.pumpAndSettle();
    expect(find.text('error'), findsOneWidget);
    expect(find.text('busy'), findsNothing);
    expect(nameReads, 1);

    nameFails = false;
    final held = Completer<void>();
    holdName = held;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(nameReads, 2);
    expect(find.text('error'), findsOneWidget);
    expect(find.text('busy'), findsOneWidget);

    held.complete();
    await tester.pumpAndSettle();
    expect(find.text('one with Ama'), findsOneWidget);
    expect(find.text('error'), findsNothing);
  });

  testWidgets('watch: a watched change builds the builder again', (
    tester,
  ) async {
    final count = StateProvider<int>((ref) => 0);
    await pumpGate(
      tester,
      builder: (context, gate) {
        builds++;
        final seen = gate.watch(count);
        return gate.when(first, data: (value) => Text('$value $seen'));
      },
    );
    await tester.pumpAndSettle();
    expect(find.text('one 0'), findsOneWidget);
    final buildsBefore = builds;

    containerOf(tester).read(count.notifier).state = 1;
    await tester.pump();
    expect(builds, buildsBefore + 1);
    expect(find.text('one 1'), findsOneWidget);
    // Not a read of the game: nothing was read again.
    expect(reads, 1);
  });

  testWidgets('when: a read that is not among the gate\'s reads is a '
      'mistake, said in debug', (tester) async {
    await pumpGate(
      tester,
      builder:
          (context, gate) => gate.when(other, data: (value) => Text(value)),
    );
    // The builder is first called in the frame after the gate's first.
    await tester.pump();
    final error = tester.takeException();
    expect(error, isA<AssertionError>());
    expect('$error', contains('reads'));

    // The control: the same read listed, as a family's provider or as the
    // family, is fine.
    final family = FutureProvider.family<String, String>(
      (ref, id) async => 'for $id',
    );
    await pumpGate(
      tester,
      reads: () => [family],
      builder:
          (context, gate) =>
              gate.when(family(sessionId), data: (value) => Text(value)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('for s1'), findsOneWidget);
  });

  testWidgets('a second gate opened over a read another mounted gate watches '
      'builds with no exception', (tester) async {
    // The probe that found it (phase 3b's final review, F4): a gate that
    // dropped its reads while the tree was building marked the gate
    // already watching them to build in the middle of a build.
    final second = ValueNotifier<bool>(false);
    addTearDown(second.dispose);
    final loadingsOf = {'A': 0, 'B': 0};
    Widget gate(String name) => GameSessionGate(
      sessionId: sessionId,
      reads: [first],
      signedIn: true,
      loading: (_) {
        loadingsOf[name] = loadingsOf[name]! + 1;
        return Text('$name loading');
      },
      signIn: (_) => Text('$name sign in'),
      error: (_, __, ___) => Text('$name error'),
      builder: (_, gate) => gate.when(first, data: (value) => Text('$name $value')),
    );
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: second,
            builder:
                (context, open, _) =>
                    Column(children: [gate('A'), if (open) gate('B')]),
          ),
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: [live.override],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('A one'), findsOneWidget);
    expect(reads, 1);
    final aLoadingsBefore = loadingsOf['A']!;

    // Whatever the read answers next, A is not to show loading for it.
    answer = 'two';
    second.value = true;
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('B loading'), findsOneWidget);
    expect(find.text('A one'), findsOneWidget);
    expect(find.text('A loading'), findsNothing);

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('A two'), findsOneWidget);
    expect(find.text('B two'), findsOneWidget);
    // One read for the two gates.
    expect(reads, 2);
    // A kept its screen through the read B asked for.
    expect(loadingsOf['A'], aLoadingsBefore);
  });

  testWidgets('the first frame asks for nothing: a cold open reads once', (
    tester,
  ) async {
    await pumpGate(tester);
    // The first frame: nothing has been read, and loading is drawn.
    expect(reads, 0);
    expect(builds, 0);
    expect(find.text('loading'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('one'), findsOneWidget);
    expect(reads, 1);
    expect(builds, greaterThan(0));
  });

  testWidgets('a read is not settled before it was asked: the last visit\'s '
      'error is loading, not the error screen', (tester) async {
    fail = true;
    await pumpGate(tester);
    await tester.pumpAndSettle();
    expect(find.text('error'), findsOneWidget);

    shown.value = false;
    await tester.pumpAndSettle();
    expect(find.text('away'), findsOneWidget);

    // Back, in the same container: the read still holds the last visit's
    // error.
    fail = false;
    shown.value = true;
    await tester.pump();
    expect(find.text('loading'), findsOneWidget);
    expect(find.text('error'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('one'), findsOneWidget);
    expect(find.text('error'), findsNothing);
  });

  testWidgets('a live event while the opening read is out: read again, '
      'loading until the later read, and only its answer drawn', (
    tester,
  ) async {
    final drawn = <String>[];
    final held = Completer<void>();
    hold = held;
    await pumpGate(
      tester,
      builder: (context, gate) {
        return gate.when(
          first,
          data: (value) {
            drawn.add(value);
            return Text(value);
          },
        );
      },
    );
    // The frame that asks for the read.
    await tester.pump();
    expect(reads, 1);
    expect(find.text('loading'), findsOneWidget);

    // The partner moves while that read is out.
    answer = 'two';
    hold = null;
    live.fire();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // It landed: read again.
    expect(reads, 2);
    await tester.pumpAndSettle();
    expect(find.text('two'), findsOneWidget);

    // The opening read lands late, and changes nothing.
    held.complete();
    await tester.pumpAndSettle();
    expect(drawn, isNotEmpty);
    expect(drawn.toSet(), {'two'});
    expect(find.text('two'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gone before its first frame ended: nothing is dropped and '
      'nothing throws', (tester) async {
    shown.value = false;
    await pumpGate(tester);
    expect(find.text('away'), findsOneWidget);

    // Put in the tree, and taken out again before its first frame ends.
    goneBeforeTheFrameEnds(tester, shown);
    shown.value = true;
    await tester.pump();
    expect(tester.takeException(), isNull);
    // The control: the gate was there in that frame, and drew loading.
    expect(loadings, 1);
    expect(find.text('away'), findsOneWidget);
    expect(reads, 0);

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(reads, 0);
  });

  testWidgets('with a live stream of its own, its events drop the reads and '
      'the session\'s do not', (tester) async {
    // What tells a screen keyed by something else (a journey) that the
    // game has moved: driven by the test.
    final events = StreamController<void>.broadcast();
    addTearDown(events.close);
    final own = StreamProvider<void>((ref) => events.stream);
    await pumpGate(tester, ownLive: own);
    await tester.pumpAndSettle();
    expect(find.text('one'), findsOneWidget);
    expect(reads, 1);

    answer = 'two';
    events.add(null);
    await tester.pumpAndSettle();
    expect(reads, 2);
    expect(find.text('two'), findsOneWidget);
    // Every event, not only the first.
    events.add(null);
    await tester.pumpAndSettle();
    expect(reads, 3);

    // The session's own event lands (counted here), and reads nothing.
    var sessionEvents = 0;
    final container = containerOf(tester);
    final heard = container.listen(
      gameSessionLiveProvider(sessionId),
      (_, __) => sessionEvents++,
    );
    addTearDown(heard.close);
    live.fire();
    await tester.pumpAndSettle();
    expect(sessionEvents, greaterThan(0));
    expect(reads, 3);
    expect(find.text('two'), findsOneWidget);
  });
}
