import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_crumple.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_envelope.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_envelope_scene.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_paper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';

class _RecordingFeedback extends GameFeedback {
  _RecordingFeedback(super.ref, this.said);

  final List<String> said;

  @override
  void fire(GameEvent event) => said.add(event.name);

  @override
  void tick() => said.add('tick');
}

/// What the scene is handed; a test changes it as a turn screen would.
class _Props {
  const _Props({
    this.picked,
    this.paper,
    this.animate = true,
    this.failed = false,
    this.arrive = false,
  });

  final TruthOrDareKind? picked;
  final Widget? paper;
  final bool animate;
  final bool failed;
  final bool arrive;
}

/// The envelope scene: the two envelopes, the one chosen coming forward
/// and opening, and the paper (the envelope game, 2026-12-13).
void main() {
  setUpAll(() async => loadGameTestFonts());

  late ValueNotifier<_Props> props;
  late List<TruthOrDareKind> picks;
  late List<String> said;
  late int opened;

  const paperKey = Key('tod-paper');
  final truthEnvelope = find.byKey(const Key('tod-envelope-truth'));
  final dareEnvelope = find.byKey(const Key('tod-envelope-dare'));

  /// Steps the clock in frames: a ticker's first frame only starts it.
  Future<void> frames(WidgetTester tester, Duration total) async {
    const step = Duration(milliseconds: 50);
    for (var t = Duration.zero; t < total; t += step) {
      await tester.pump(step);
    }
  }

  Widget paper(String text) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(text, key: const Key('paper-text')),
  );

  Future<void> pump(
    WidgetTester tester, {
    _Props initial = const _Props(),
    bool watcher = false,
    bool reduceMotion = false,
    double textScale = 1,
    Size surface = phone,
  }) async {
    useSurface(tester, surface);
    props = ValueNotifier(initial);
    picks = [];
    said = [];
    opened = 0;
    await tester.pumpWidget(
      gameHost(
        Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ValueListenableBuilder<_Props>(
                valueListenable: props,
                builder:
                    (context, value, _) => TruthOrDareEnvelopeScene(
                      picked: value.picked,
                      paper: value.paper,
                      animate: value.animate,
                      failed: value.failed,
                      arrive: value.arrive,
                      onPick: watcher ? null : picks.add,
                      onOpened: () => opened++,
                    ),
              ),
            ),
          ),
        ),
        prefs: await testPrefs(),
        reduceMotion: reduceMotion,
        textScale: textScale,
        overrides: [
          gameFeedbackProvider.overrideWith(
            (ref) => _RecordingFeedback(ref, said),
          ),
        ],
      ),
    );
    await tester.pump();
  }

  testWidgets('both envelopes are buttons labelled Truth and Dare with hints', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(
      tester.getSemantics(truthEnvelope),
      matchesSemantics(
        label: 'Truth',
        hint: 'Opens a truth question',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(dareEnvelope),
      matchesSemantics(
        label: 'Dare',
        hint: 'Opens a dare',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('tapping Dare calls onPick(dare) once; a second tap sends '
      'nothing', (tester) async {
    await pump(tester);
    await tester.tap(dareEnvelope);
    await tester.pump();
    WidgetController.hitTestWarningShouldBeFatal = false;
    await tester.tap(dareEnvelope, warnIfMissed: false);
    await tester.pump();
    expect(picks, [TruthOrDareKind.dare]);
  });

  testWidgets('watcher envelopes are not buttons', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, watcher: true);
    final data = tester.getSemantics(truthEnvelope).getSemanticsData();
    expect(data.hasAction(SemanticsAction.tap), isFalse);
    // ignore: deprecated_member_use
    expect(data.hasFlag(SemanticsFlag.isButton), isFalse);
    handle.dispose();
  });

  testWidgets('picked without paper holds the envelope sealed', (tester) async {
    await pump(tester);
    props.value = const _Props(picked: TruthOrDareKind.truth);
    await frames(tester, const Duration(seconds: 2));
    expect(find.byKey(paperKey), findsNothing);
    expect(truthEnvelope, findsOneWidget);
    expect(said, isEmpty);
  });

  testWidgets('paper arriving opens the envelope', (tester) async {
    await pump(tester);
    props.value = const _Props(picked: TruthOrDareKind.truth);
    // In frames: the envelope has come forward before the paper is in.
    await frames(tester, const Duration(milliseconds: 500));
    props.value = _Props(
      picked: TruthOrDareKind.truth,
      paper: paper('What do you never tell me?'),
    );
    await frames(tester, const Duration(milliseconds: 3000));
    expect(find.byKey(paperKey), findsOneWidget);
    expect(find.text('What do you never tell me?'), findsOneWidget);
    expect(truthEnvelope, findsNothing);
    // The seal and flap, the paper sliding out, the paper unfolding.
    expect(said, ['unseal', 'paperOut', 'unfold']);
  });

  // Owner 2026-12-13: the envelope reveals a paper. It comes out folded
  // in three, then opens: the top third up, the bottom third down.
  testWidgets('the paper comes out folded and unfolds', (tester) async {
    await pump(tester);
    props.value = const _Props(picked: TruthOrDareKind.truth);
    // In frames: the envelope has come forward before the paper is in.
    await frames(tester, const Duration(milliseconds: 500));
    props.value = _Props(
      picked: TruthOrDareKind.truth,
      paper: paper('What do you never tell me?'),
    );
    final top = find.byKey(const Key('tod-paper-fold-top'));
    final bottom = find.byKey(const Key('tod-paper-fold-bottom'));
    double turned(Finder fold) {
      final m = tester.widget<Transform>(fold).transform;
      // 1 lying folded over the middle, -1... 1 flat open: the cosine of
      // the fold's angle, read off the hinge rotation.
      return m.entry(1, 1);
    }

    // The envelope still holds it, folded shut inside.
    await frames(tester, const Duration(milliseconds: 600));
    expect(truthEnvelope, findsOneWidget);
    expect(turned(top), lessThan(-0.9));
    expect(turned(bottom), lessThan(-0.9));

    // Out of the envelope and still folded: both thirds lie over the
    // middle.
    await frames(tester, const Duration(milliseconds: 1000));
    expect(truthEnvelope, findsNothing);
    expect(turned(top), lessThan(-0.9));
    expect(turned(bottom), lessThan(-0.9));

    // The top third opens first.
    await frames(tester, const Duration(milliseconds: 500));
    expect(turned(top), greaterThan(0.5));
    expect(turned(bottom), lessThan(0.5));

    // Open: one paper, no folds left.
    await frames(tester, const Duration(milliseconds: 800));
    expect(top, findsNothing);
    expect(bottom, findsNothing);
    expect(find.text('What do you never tell me?'), findsOneWidget);
  });

  testWidgets('the answer is written only on the paper lying open', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final written = TruthOrDarePaper(
      kind: 'truth',
      prompt: 'What do you never tell me?',
      answer: TruthOrDarePaperAnswer(
        controller: controller,
        hint: 'Say it...',
        maxLength: 200,
        onChanged: (_) {},
      ),
    );
    await pump(tester);
    props.value = const _Props(picked: TruthOrDareKind.truth);
    await frames(tester, const Duration(milliseconds: 500));
    props.value = _Props(picked: TruthOrDareKind.truth, paper: written);

    // Unfolding: the paper is drawn several times over, none a field.
    await frames(tester, const Duration(milliseconds: 1250));
    expect(find.byKey(const Key('tod-paper-fold-top')), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    // Open: one field, on the paper.
    await frames(tester, const Duration(milliseconds: 1700));
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Everything.');
    expect(controller.text, 'Everything.');
  });

  // Owner 2026-12-13: "it animates forwards and larger and slowly opens
  // and the paper should come out of it", smoothly. One motion, start to
  // end: nothing jumps, nothing is swapped for something else.
  group('the opening is one smooth motion (owner 2026-12-13)', () {
    final front = find.byKey(const Key('tod-envelope-front'));
    final packet = find.byKey(const Key('tod-packet'));
    final scene = find.byType(TruthOrDareEnvelopeScene);

    /// A paper as tall as a real one.
    Widget tallPaper() => SizedBox(
      height: 360,
      child: paper('What do you never tell me?'),
    );

    /// Tapped, come forward, and its paper in: the opening starts now.
    Future<void> startOpening(WidgetTester tester, {Widget? sheet}) async {
      await pump(tester);
      props.value = const _Props(picked: TruthOrDareKind.truth);
      await frames(tester, const Duration(milliseconds: 600));
      props.value = _Props(
        picked: TruthOrDareKind.truth,
        paper: sheet ?? tallPaper(),
      );
      await tester.pump();
    }

    double flapOpen(WidgetTester tester) => tester
        .widgetList<TruthOrDareEnvelope>(find.byType(TruthOrDareEnvelope))
        .map((e) => e.flapOpen)
        .reduce(math.max);

    double envelopeOpacity(WidgetTester tester) =>
        tester
            .widget<Opacity>(
              find
                  .ancestor(of: truthEnvelope, matching: find.byType(Opacity))
                  .first,
            )
            .opacity;

    /// How far the envelope is turned off level, in radians.
    double tilt(WidgetTester tester) {
      final box = tester.renderObject<RenderBox>(truthEnvelope);
      final a = box.localToGlobal(Offset.zero);
      final b = box.localToGlobal(Offset(box.size.width, 0));
      return math.atan2(b.dy - a.dy, b.dx - a.dx);
    }

    testWidgets('the flap opens slowly', (tester) async {
      await startOpening(tester);
      await frames(tester, const Duration(milliseconds: 300));
      // 300 ms in: on its way, not a third open.
      expect(flapOpen(tester), greaterThan(0.05));
      expect(flapOpen(tester), lessThan(0.3));
      await frames(tester, const Duration(milliseconds: 600));
      expect(flapOpen(tester), 1);
    });

    testWidgets('the paper lies in the pocket: over the back of the envelope '
        'and under its front', (tester) async {
      await startOpening(tester);
      await frames(tester, const Duration(milliseconds: 500));
      final order =
          find
              .byWidgetPredicate(
                (w) => const [
                  Key('tod-envelope-truth'),
                  Key('tod-packet'),
                  Key('tod-envelope-front'),
                ].contains(w.key),
              )
              .evaluate()
              .map((e) => e.widget.key)
              .toList();
      expect(order, const [
        Key('tod-envelope-truth'),
        Key('tod-packet'),
        Key('tod-envelope-front'),
      ]);
      // Folded, it is inside the envelope's own outline.
      final envelope = tester.getRect(truthEnvelope);
      final folded = tester.getRect(packet);
      expect(envelope.contains(folded.topLeft), isTrue);
      expect(envelope.contains(folded.bottomRight), isTrue);
    });

    testWidgets('the folded paper keeps its shape from the pocket to its '
        'place', (tester) async {
      await startOpening(tester);
      await tester.pump(const Duration(milliseconds: 16));
      final whole = tester.getSize(find.byKey(paperKey));
      final shape = whole.width / (whole.height / 3);
      Rect? last;
      // To where the top third starts to open.
      for (var t = 0; t < 1600; t += 16) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = tester.getRect(packet);
        expect(now.width / now.height, closeTo(shape, shape * 0.01));
        // And it never jumps: a frame moves it a little.
        if (last != null) {
          expect((now.center - last.center).distance, lessThan(18));
          expect((now.width - last.width).abs(), lessThan(18));
        }
        last = now;
      }
      await frames(tester, const Duration(milliseconds: 200));
      // In its place: the middle third of the paper.
      final place = tester.getRect(find.byKey(paperKey));
      final third = place.height / 3;
      expect(
        tester.getRect(packet),
        within<Rect>(
          distance: 1,
          from: Rect.fromLTWH(place.left, place.top + third, place.width, third),
          distanceFunction:
              (a, b) =>
                  (a.topLeft - b.topLeft).distance +
                  (a.bottomRight - b.bottomRight).distance,
        ),
      );
    });

    testWidgets('the envelope is whole for as long as it holds the paper', (
      tester,
    ) async {
      await startOpening(tester);
      var faded = false;
      for (var t = 0; t < 2000 && truthEnvelope.evaluate().isNotEmpty; t += 16) {
        await tester.pump(const Duration(milliseconds: 16));
        if (truthEnvelope.evaluate().isEmpty) break;
        final opacity = envelopeOpacity(tester);
        if (opacity >= 1) continue;
        faded = true;
        // Fading: the paper is out of it, bar a sliver in its mouth, and
        // it fades as one thing.
        expect(front, findsNothing);
        final envelope = tester.getRect(truthEnvelope);
        expect(
          tester.getRect(packet).bottom,
          lessThan(envelope.top + envelope.height * 0.12),
        );
      }
      expect(faded, isTrue);
      expect(truthEnvelope, findsNothing);
    });

    testWidgets('the scene grows to its paper gently, with the paper', (
      tester,
    ) async {
      await startOpening(tester);
      final from = tester.getSize(scene).height;
      var before = from;
      double? first;
      var largest = 0.0;
      for (var t = 0; t < 2700; t += 16) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = tester.getSize(scene).height;
        final step = (now - before).abs();
        if (step > 0) first ??= step;
        largest = math.max(largest, step);
        before = now;
      }
      final grew = (before - from).abs();
      expect(grew, greaterThan(100));
      // It starts moving slowly, and no frame takes a tenth of the way.
      expect(first, lessThan(2));
      expect(largest, lessThan(grew * 0.1));
    });

    testWidgets('it tells its screen once, when the paper lies open', (
      tester,
    ) async {
      await startOpening(tester);
      await frames(tester, const Duration(milliseconds: 2400));
      expect(opened, 0);
      await frames(tester, const Duration(milliseconds: 400));
      expect(opened, 1);
    });

    testWidgets('a paper shown at once is told at once', (tester) async {
      await pump(tester);
      props.value = _Props(
        picked: TruthOrDareKind.truth,
        paper: tallPaper(),
        animate: false,
      );
      await tester.pump();
      await tester.pump();
      expect(opened, 1);
    });

    testWidgets('a sealed envelope waiting for its paper starts to shake '
        'gently, and is still again as it opens', (tester) async {
      await pump(tester);
      props.value = const _Props(picked: TruthOrDareKind.truth);
      await tester.pump();
      var before = tilt(tester);
      var shook = false;
      for (var t = 0; t < 1600; t += 16) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = tilt(tester);
        expect((now - before).abs(), lessThan(0.006));
        before = now;
        if (now.abs() > 0.02) {
          shook = true;
          break;
        }
      }
      expect(shook, isTrue);

      // Its paper comes in mid-shake.
      props.value = _Props(picked: TruthOrDareKind.truth, paper: tallPaper());
      for (var t = 0; t < 400; t += 16) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = tilt(tester);
        expect((now - before).abs(), lessThan(0.006));
        before = now;
      }
      expect(before.abs(), lessThan(0.002));
    });
  });

  group('the envelopes arriving (owner 2026-12-13)', () {
    testWidgets('they come in from the sides to their places, and can be '
        'picked on the way', (tester) async {
      await pump(tester);
      final truthHome = tester.getCenter(truthEnvelope);
      final dareHome = tester.getCenter(dareEnvelope);

      // A scene of its own, opened arriving.
      await tester.pumpWidget(const SizedBox());
      await pump(tester, initial: const _Props(arrive: true));
      // Out past their sides, and not yet seen.
      expect(tester.getCenter(truthEnvelope).dx, lessThan(truthHome.dx - 60));
      expect(tester.getCenter(dareEnvelope).dx, greaterThan(dareHome.dx + 60));
      double seen(Finder envelope) =>
          tester
              .widget<Opacity>(
                find.ancestor(of: envelope, matching: find.byType(Opacity)),
              )
              .opacity;
      expect(seen(truthEnvelope), lessThan(0.2));

      await frames(tester, const Duration(milliseconds: 250));
      expect(seen(truthEnvelope), greaterThan(0.2));
      await tester.tap(dareEnvelope);
      expect(picks, [TruthOrDareKind.dare]);
    });

    testWidgets('they end where they always stand', (tester) async {
      await pump(tester);
      final truthHome = tester.getCenter(truthEnvelope);
      final dareHome = tester.getCenter(dareEnvelope);
      // A scene of its own, opened arriving.
      await tester.pumpWidget(const SizedBox());
      await pump(tester, initial: const _Props(arrive: true));
      await frames(tester, const Duration(milliseconds: 900));
      // Their idle drift moves them a few pixels up and down.
      expect(tester.getCenter(truthEnvelope).dx, truthHome.dx);
      expect(tester.getCenter(dareEnvelope).dx, dareHome.dx);
      expect(
        (tester.getCenter(truthEnvelope).dy - truthHome.dy).abs(),
        lessThan(9),
      );
    });

    testWidgets('they wait for a paper still being balled up', (tester) async {
      await pump(tester);
      final truthHome = tester.getCenter(truthEnvelope);
      await tester.pumpWidget(const SizedBox());

      final balled = Completer<void>();
      TruthOrDareCrumple.inHand = balled.future;
      addTearDown(() => TruthOrDareCrumple.inHand = null);
      await pump(tester, initial: const _Props(arrive: true));
      await frames(tester, const Duration(milliseconds: 600));
      // Still out of sight: the paper is in the hand.
      expect(tester.getCenter(truthEnvelope).dx, lessThan(truthHome.dx - 60));

      balled.complete();
      await frames(tester, const Duration(milliseconds: 900));
      expect(tester.getCenter(truthEnvelope).dx, truthHome.dx);
    });

    testWidgets('under Reduce Motion they are simply there', (tester) async {
      await pump(tester, reduceMotion: true);
      final truthHome = tester.getCenter(truthEnvelope);
      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        initial: const _Props(arrive: true),
        reduceMotion: true,
      );
      expect(tester.getCenter(truthEnvelope), truthHome);
    });

    testWidgets('a scene built on an opened paper does not arrive', (
      tester,
    ) async {
      await pump(
        tester,
        initial: _Props(
          picked: TruthOrDareKind.truth,
          paper: paper('What do you never tell me?'),
          arrive: true,
        ),
      );
      expect(find.text('What do you never tell me?'), findsOneWidget);
    });
  });

  testWidgets('animate false shows the paper at once', (tester) async {
    await pump(
      tester,
      initial: _Props(
        picked: TruthOrDareKind.dare,
        paper: paper('Sing the chorus.'),
        animate: false,
      ),
    );
    expect(find.byKey(paperKey), findsOneWidget);
    expect(find.text('Sing the chorus.'), findsOneWidget);
    expect(truthEnvelope, findsNothing);
    expect(dareEnvelope, findsNothing);
    expect(said, isEmpty);
  });

  testWidgets('failed returns both envelopes', (tester) async {
    await pump(tester);
    await tester.tap(truthEnvelope);
    props.value = const _Props(picked: TruthOrDareKind.truth);
    await frames(tester, const Duration(milliseconds: 600));
    props.value = const _Props(picked: TruthOrDareKind.truth, failed: true);
    await frames(tester, const Duration(milliseconds: 800));
    expect(find.byKey(paperKey), findsNothing);
    expect(truthEnvelope.hitTestable(), findsOneWidget);
    expect(dareEnvelope.hitTestable(), findsOneWidget);
    // Choosing again is allowed.
    props.value = const _Props();
    await tester.pump();
    await tester.tap(dareEnvelope);
    await tester.pump();
    expect(picks, [TruthOrDareKind.truth, TruthOrDareKind.dare]);
  });

  testWidgets('reduce motion: no drift, paper after 200 ms', (tester) async {
    await pump(tester, reduceMotion: true);
    final before = tester.getRect(truthEnvelope);
    await tester.pump(const Duration(milliseconds: 750));
    expect(tester.getRect(truthEnvelope), before);
    // Nothing repeats under Reduce Motion: the scene settles.
    await tester.pumpAndSettle();

    props.value = const _Props(picked: TruthOrDareKind.truth);
    await tester.pump();
    props.value = _Props(
      picked: TruthOrDareKind.truth,
      paper: paper('Your first impression of me.'),
    );
    await frames(tester, const Duration(milliseconds: 250));
    expect(find.byKey(paperKey), findsOneWidget);
    // No seal, no slide: only the paper is heard.
    expect(said, ['unfold']);
    await tester.pumpAndSettle();
    expect(truthEnvelope, findsNothing);
  });

  testWidgets('reduce motion: the envelope cross-fades to the paper', (
    tester,
  ) async {
    await pump(tester, reduceMotion: true);
    props.value = const _Props(picked: TruthOrDareKind.truth);
    await tester.pumpAndSettle();
    props.value = _Props(
      picked: TruthOrDareKind.truth,
      paper: paper('Your first impression of me.'),
    );
    // Halfway through the 200 ms: both are there, neither at full.
    await frames(tester, const Duration(milliseconds: 100));
    expect(truthEnvelope, findsOneWidget);
    expect(find.byKey(paperKey), findsOneWidget);
    double opacityAbove(Finder finder) =>
        tester
            .widgetList<Opacity>(
              find.ancestor(of: finder, matching: find.byType(Opacity)),
            )
            .fold(1.0, (value, o) => value * o.opacity);
    expect(opacityAbove(truthEnvelope), inExclusiveRange(0, 1));
    double paperOpacity() =>
        tester
            .widget<Opacity>(
              find
                  .descendant(
                    of: find.byKey(paperKey),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;
    expect(paperOpacity(), inExclusiveRange(0, 1));

    await tester.pumpAndSettle();
    expect(truthEnvelope, findsNothing);
    expect(paperOpacity(), 1);
  });

  for (final (name, surface, scale) in [
    ('320x568 at 1.3x', const Size(320, 568), 1.3),
    ('iPad', tablet, 1.0),
  ]) {
    testWidgets('fits $name', (tester) async {
      await pump(
        tester,
        surface: surface,
        textScale: scale,
        reduceMotion: true,
      );
      expectFits(
        tester,
        surface: surface,
        pinned: const [],
        lead: dareEnvelope,
      );
      props.value = _Props(
        picked: TruthOrDareKind.truth,
        paper: paper(
          'If you could relive one ordinary day we have spent together, '
          'which would it be, and what would you change about it?',
        ),
        animate: false,
      );
      await tester.pumpAndSettle();
      expectFits(
        tester,
        surface: surface,
        pinned: const [],
        lead: find.byKey(paperKey),
      );
    });
  }
}
