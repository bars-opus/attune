import 'dart:async';

import 'package:attune/features/games/platform/shell/game_session_gate.dart';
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
                          retryAlso: [extraFamily],
                          signedIn: signedIn,
                          loading: (_) => const Text('loading'),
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
}
