// The stepped sheet (owner 2026-12-08): the height moves with the page
// slide, in the same frame; steps with text fields share one tall height.
import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/readable_color.dart';
import 'package:attune/core/widgets/stepped_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

// The page's own padding: Spacing.sm top + Spacing.lg bottom.
const _pad = 32.0;

SheetStep _step(
  String id,
  double height, {
  bool tall = false,
  FutureOr<bool> Function()? onNext,
  VoidCallback? onShown,
}) => SheetStep(
  id: id,
  title: 'Title $id',
  tall: tall,
  onNext: onNext,
  onShown: onShown,
  child: SizedBox(height: height, child: Text('Body $id')),
);

Future<FakeHaptics> _pump(
  WidgetTester t,
  List<SheetStep> steps, {
  SteppedSheetController? controller,
  bool reduceMotion = false,
  Color? accent,
}) async {
  final haptics = FakeHaptics();
  t.view.physicalSize = const Size(400, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [hapticsProvider.overrideWithValue(haptics)],
      child: MaterialApp(
        home: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder:
              (context, _) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: reduceMotion),
                child: Scaffold(
                  body: Align(
                    alignment: Alignment.bottomCenter,
                    child: SteppedSheet(
                      steps: steps,
                      controller: controller,
                      accent: accent,
                    ),
                  ),
                ),
              ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
  return haptics;
}

/// The SizedBox the pages sit in.
double _body(WidgetTester t) =>
    t
        .getSize(
          find
              .ancestor(
                of: find.byType(PageView),
                matching: find.byType(SizedBox),
              )
              .first,
        )
        .height;

void main() {
  testWidgets('Next moves through the steps; the last says Save', (t) async {
    final haptics = await _pump(t, [_step('a', 100), _step('b', 100)]);
    expect(find.text('Title a'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(find.text('Title b'), findsOneWidget);
    expect(find.text('Title a'), findsNothing);
    expect(find.text('Save'), findsOneWidget);
    expect(haptics.selectionCount, 1);
    // The close has turned into a back arrow.
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('the height moves with the slide, frame by frame', (t) async {
    await _pump(t, [_step('a', 100), _step('b', 400)]);
    expect(_body(t), 100 + _pad);
    await t.tap(find.text('Next'));
    await t.pump();
    final seen = <double>[];
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 46));
      seen.add(_body(t));
    }
    await t.pumpAndSettle();
    expect(_body(t), 400 + _pad);
    // Mid-slide it's in between, growing every frame (never a jump at the
    // end).
    expect(seen.first, greaterThan(100 + _pad));
    expect(seen[4], lessThan(400 + _pad));
    for (var i = 1; i < seen.length; i++) {
      expect(seen[i], greaterThanOrEqualTo(seen[i - 1]));
    }
    // And it matches the page's position exactly.
    final page = t.widget<PageView>(find.byType(PageView)).controller!;
    await t.tap(find.byTooltip('Back'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    final p = page.page!;
    expect(_body(t), closeTo(100 + _pad + (300 * p), 0.5));
  });

  testWidgets('steps with fields share one tall height', (t) async {
    await _pump(t, [
      _step('a', 80, tall: true),
      _step('b', 200, tall: true),
      _step('c', 100),
    ]);
    expect(_body(t), SteppedSheet.tallBody);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(_body(t), SteppedSheet.tallBody);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(_body(t), 100 + _pad);
  });

  testWidgets('a step that says no stays put', (t) async {
    var ok = false;
    await _pump(t, [_step('a', 100, onNext: () => ok), _step('b', 100)]);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
    ok = true;
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(find.text('Title b'), findsOneWidget);
  });

  testWidgets('Save runs the last step, and stays on it', (t) async {
    var saved = 0;
    await _pump(t, [
      _step('a', 100),
      _step(
        'b',
        100,
        onNext: () {
          saved++;
          return true;
        },
      ),
    ]);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(saved, 1);
    expect(find.text('Title b'), findsOneWidget);
  });

  testWidgets('a page can move on by itself; onShown once it lands', (t) async {
    final controller = SteppedSheetController();
    var shown = 0;
    await _pump(t, [
      _step('a', 100),
      _step('b', 100, onShown: () => shown++),
    ], controller: controller);
    controller.next();
    await t.pump();
    expect(controller.index, 1);
    expect(shown, 0);
    await t.pumpAndSettle();
    expect(shown, 1);
    expect(find.text('Title b'), findsOneWidget);
  });

  testWidgets('a page that is not up cannot be tapped', (t) async {
    var tapped = 0;
    await _pump(t, [
      _step('a', 100),
      SheetStep(
        id: 'b',
        title: 'Title b',
        child: TextButton(onPressed: () => tapped++, child: const Text('Go')),
      ),
    ]);
    // Laid out next door (for its height), but out of reach.
    await t.tap(find.text('Go', skipOffstage: false), warnIfMissed: false);
    expect(tapped, 0);
  });

  testWidgets('reduce motion: the page and height jump', (t) async {
    await _pump(t, [_step('a', 100), _step('b', 400)], reduceMotion: true);
    await t.tap(find.text('Next'));
    await t.pump();
    await t.pump();
    expect(find.text('Title b'), findsOneWidget);
    expect(_body(t), 400 + _pad);
  });

  testWidgets('a step with a field brings the keyboard up, forward or back', (
    t,
  ) async {
    SheetStep field(String id) => SheetStep(
      id: id,
      title: 'Title $id',
      tall: true,
      child: TextField(key: ValueKey('field-$id')),
    );
    bool focused(String id) =>
        t
            .widget<EditableText>(
              find.descendant(
                of: find.byKey(ValueKey('field-$id'), skipOffstage: false),
                matching: find.byType(EditableText, skipOffstage: false),
                skipOffstage: false,
              ),
            )
            .focusNode
            .hasFocus;

    await _pump(t, [field('a'), _step('b', 100), field('c')]);
    // Opened on a field: focused straight away.
    expect(focused('a'), isTrue);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(focused('a'), isFalse);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(focused('c'), isTrue);
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(focused('a'), isTrue);
  });

  testWidgets('the progress: the step showing is the pill, flowing on', (
    t,
  ) async {
    await _pump(t, [_step('a', 100), _step('b', 100), _step('c', 100)]);
    List<double> widths() => [
      for (final e
          in find
              .descendant(
                of: find.bySemanticsLabel(RegExp(r'^Step \d of 3$')),
                matching: find.byType(Container),
              )
              .evaluate())
        (e.renderObject! as RenderBox).size.width,
    ];
    expect(find.bySemanticsLabel('Step 1 of 3'), findsOneWidget);
    expect(widths(), [26, 6, 6]);
    await t.tap(find.text('Next'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    // Mid-slide: the first shrinking as the second stretches.
    final mid = widths();
    expect(mid[0], inExclusiveRange(6, 26));
    expect(mid[1], inExclusiveRange(6, 26));
    await t.pumpAndSettle();
    expect(widths(), [6, 26, 6]);
    expect(find.bySemanticsLabel('Step 2 of 3'), findsOneWidget);
  });

  testWidgets('a light colour (yellow) is darkened so the dots show', (
    t,
  ) async {
    await _pump(t, [_step('a', 100), _step('b', 100)], accent: Colors.amber);
    final pill =
        t
                .widget<Container>(
                  find
                      .descendant(
                        of: find.bySemanticsLabel('Step 1 of 2'),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    final bg = Theme.of(t.element(find.byType(SteppedSheet))).colorScheme;
    expect(pill.color, isNot(Colors.amber));
    expect(contrastRatio(pill.color!, bg.neutral), greaterThanOrEqualTo(3));
  });

  testWidgets('the step title sits in the middle of the sheet', (t) async {
    await _pump(t, [_step('a', 100), _step('b', 100)]);
    final sheet = t.getRect(find.byType(SteppedSheet));
    expect(t.getCenter(find.text('Title a')).dx, closeTo(sheet.center.dx, 1));
  });

  for (final (platform, icon) in [
    (TargetPlatform.iOS, Icons.arrow_back_ios_new),
    (TargetPlatform.android, Icons.arrow_back),
  ]) {
    testWidgets('the back arrow is the platform\'s (${platform.name})', (
      t,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      await _pump(t, [_step('a', 100), _step('b', 100)]);
      await t.tap(find.text('Next'));
      await t.pumpAndSettle();
      expect(find.byIcon(icon), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('the keyboard rising never moves the sheet: the home-indicator '
      'space it leaves is held, though a phone drops it to 0 at once '
      '(owner 2026-12-12)', (t) async {
    t.view.physicalSize = const Size(400, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    late StateSetter setMedia;
    var keyboard = false;
    await t.pumpWidget(
      ProviderScope(
        overrides: [hapticsProvider.overrideWithValue(FakeHaptics())],
        child: MaterialApp(
          home: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder:
                (context, _) => StatefulBuilder(
                  builder: (context, setState) {
                    setMedia = setState;
                    return MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        // As a phone reports it: the space under the home
                        // indicator, gone once the keyboard is up.
                        padding: EdgeInsets.only(bottom: keyboard ? 0 : 34),
                        viewPadding: const EdgeInsets.only(bottom: 34),
                        viewInsets: EdgeInsets.only(bottom: keyboard ? 336 : 0),
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Material(
                          child: SteppedSheet(
                            steps: [_step('a', 300, tall: true)],
                          ),
                        ),
                      ),
                    );
                  },
                ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final before = t.getSize(find.byType(SteppedSheet)).height;

    setMedia(() => keyboard = true);
    await t.pump();
    expect(t.getSize(find.byType(SteppedSheet)).height, before);
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(SteppedSheet)).height, before);

    setMedia(() => keyboard = false);
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(SteppedSheet)).height, before);
  });

  testWidgets('a keyboard-room step hugs its content plus the keyboard, '
      'and the keyboard rising never moves it (owner 2026-12-12)', (t) async {
    t.view.physicalSize = const Size(400, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    late StateSetter setMedia;
    var keyboard = false;
    await t.pumpWidget(
      ProviderScope(
        overrides: [hapticsProvider.overrideWithValue(FakeHaptics())],
        child: MaterialApp(
          home: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder:
                (context, _) => StatefulBuilder(
                  builder: (context, setState) {
                    setMedia = setState;
                    return MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        padding: EdgeInsets.only(bottom: keyboard ? 0 : 34),
                        viewPadding: const EdgeInsets.only(bottom: 34),
                        viewInsets: EdgeInsets.only(bottom: keyboard ? 336 : 0),
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Material(
                          child: SteppedSheet(
                            steps: [
                              SheetStep(
                                id: 'k',
                                title: 'K',
                                keyboardRoom: true,
                                child: const SizedBox(height: 120),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    // The content and the page's padding, and room for the keyboard (its
    // full 336 less the 34 the sheet leaves under itself).
    expect(_body(t), 120 + _pad + 336 - 34);
    final before = t.getSize(find.byType(SteppedSheet)).height;
    setMedia(() => keyboard = true);
    await t.pump();
    expect(t.getSize(find.byType(SteppedSheet)).height, before);
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(SteppedSheet)).height, before);
  });

  test('keyboard room plus the safe space is one height as the keyboard '
      'rises on a phone (the safe space drops to 0 at once)', () {
    double total(double inset, double safe) =>
        steppedSheetKeyboardRoom(inset: inset, safeBottom: safe, keyboard: 336) +
        safe;
    expect(total(0, 34), 336);
    expect(total(100, 0), 336);
    expect(total(336, 0), 336);
    expect(total(380, 0), 380);
  });
}
