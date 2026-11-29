// The entry flow's choreography (owner 2026-11-28): between two steps the
// chrome holds while the words move.
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/shared_axis_step.dart';
import 'package:attune/core/ui/motion/step_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Step extends StatefulWidget {
  const _Step(this.name, this.log);

  final String name;
  final List<String> log;

  @override
  State<_Step> createState() => _StepState();
}

class _StepState extends State<_Step> {
  @override
  void initState() {
    super.initState();
    widget.log.add(widget.name);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      StepMotionChrome(child: Text('back ${widget.name}')),
      StepMotionContent(slot: 0, child: Text('title ${widget.name}')),
      StepMotionContent(
        slot: 2,
        child: _Probe('body ${widget.name}', widget.log),
      ),
      StepMotionChrome(child: Text('continue ${widget.name}')),
    ],
  );
}

/// Something with state inside a step's words, like A1's field.
class _Probe extends StatefulWidget {
  const _Probe(this.label, this.log);

  final String label;
  final List<String> log;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    widget.log.add(widget.label);
  }

  @override
  Widget build(BuildContext context) => Text(widget.label);
}

Future<ValueNotifier<String>> _pump(
  WidgetTester tester,
  List<String> log, {
  bool reduceMotion = false,
}) async {
  final step = ValueNotifier('a');
  addTearDown(step.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: ValueListenableBuilder<String>(
          valueListenable: step,
          builder:
              (_, name, __) => SharedAxisStep(
                stepKey: name,
                // Back to "a" is going back.
                forward: name != 'a',
                choreographed: true,
                child: _Step(name, log),
              ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return step;
}

/// The step fade's opacity around [label] (its first fading ancestor).
double _opacity(WidgetTester tester, String label) {
  final fade =
      find
          .ancestor(
            of: find.text(label),
            matching: find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == '_StepFade',
            ),
          )
          .first;
  return ((tester.widget(fade) as dynamic).opacity as Animation<double>).value;
}

double _dx(WidgetTester tester, String label) =>
    tester.getTopLeft(find.text(label)).dx;

Duration _at(double fraction) => Duration(
  microseconds: (kFlowStepForwardDuration.inMicroseconds * fraction).round(),
);

void main() {
  testWidgets('the chrome holds: the new one fades in on top, the old one '
      'only goes after it', (tester) async {
    final step = await _pump(tester, []);
    final back = _dx(tester, 'back a');
    step.value = 'b';
    await tester.pump();
    await tester.pump(_at(0.25));
    expect(_opacity(tester, 'back a'), 1);
    expect(_opacity(tester, 'back b'), inExclusiveRange(0, 1));
    expect(_dx(tester, 'back a'), back);
    expect(_dx(tester, 'back b'), back);
    await tester.pump(_at(0.5));
    expect(_opacity(tester, 'continue b'), 1);
    expect(_opacity(tester, 'continue a'), lessThan(1));
    await tester.pumpAndSettle();
    expect(find.text('back a'), findsNothing);
  });

  testWidgets('the old words leave fast the way you go; the new ones '
      'cascade in, title before body', (tester) async {
    final step = await _pump(tester, []);
    final title = _dx(tester, 'title a');
    step.value = 'b';
    await tester.pump();
    await tester.pump(_at(0.15));
    expect(_dx(tester, 'title a'), lessThan(title));
    await tester.pump(_at(0.2));
    expect(_opacity(tester, 'title a'), 0);
    expect(
      _opacity(tester, 'title b'),
      greaterThan(_opacity(tester, 'body b')),
    );
    expect(_dx(tester, 'title b'), greaterThan(title));
    await tester.pumpAndSettle();
    expect(_dx(tester, 'title b'), title);
    expect(_opacity(tester, 'body b'), 1);
  });

  testWidgets('back comes in from the other side', (tester) async {
    final step = await _pump(tester, []);
    final title = _dx(tester, 'title a');
    step.value = 'b';
    await tester.pumpAndSettle();
    step.value = 'a';
    await tester.pump();
    await tester.pump(
      Duration(
        microseconds: (kFlowStepBackDuration.inMicroseconds * 0.4).round(),
      ),
    );
    expect(_dx(tester, 'title a'), lessThan(title));
  });

  testWidgets('the end of a transition never remounts the step', (
    tester,
  ) async {
    final log = <String>[];
    final step = await _pump(tester, log);
    step.value = 'b';
    await tester.pumpAndSettle();
    expect(log, ['a', 'body a', 'b', 'body b']);
  });

  testWidgets('one background, painted by the host behind both steps', (
    tester,
  ) async {
    final step = await _pump(tester, []);
    step.value = 'b';
    await tester.pump();
    await tester.pump(_at(0.1));
    expect(find.text('title a'), findsOneWidget);
    final theme = Theme.of(tester.element(find.text('title a')));
    expect(
      tester
          .widgetList<ColoredBox>(find.byType(ColoredBox))
          .any((b) => b.color == theme.scaffoldBackgroundColor),
      isTrue,
    );
  });

  testWidgets('reduce motion: only fades, nothing moves', (tester) async {
    final step = await _pump(tester, [], reduceMotion: true);
    final title = _dx(tester, 'title a');
    step.value = 'b';
    await tester.pump();
    await tester.pump(kReducedMotionFade ~/ 2);
    expect(_dx(tester, 'title a'), title);
    expect(_dx(tester, 'title b'), title);
    expect(_opacity(tester, 'title b'), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(find.text('title a'), findsNothing);
  });

  testWidgets("a leaving step's heroes never fly", (tester) async {
    final step = await _pump(tester, []);
    step.value = 'b';
    await tester.pump();
    final modes = tester.widgetList<HeroMode>(
      find.ancestor(of: find.text('title a'), matching: find.byType(HeroMode)),
    );
    expect(modes.first.enabled, isFalse);
  });

  testWidgets('the first step arrives with its route: its words cascade in '
      'as the page comes up, then rest', (tester) async {
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: key, home: const SizedBox()),
    );
    key.currentState!.push(
      PageRouteBuilder<void>(
        transitionDuration: kFlowStepForwardDuration,
        pageBuilder:
            (_, __, ___) => SharedAxisStep(
              stepKey: 'a',
              choreographed: true,
              child: _Step('a', []),
            ),
      ),
    );
    await tester.pump();
    await tester.pump(_at(0.3));
    expect(_opacity(tester, 'title a'), inExclusiveRange(0, 1));
    expect(
      _opacity(tester, 'title a'),
      greaterThan(_opacity(tester, 'body a')),
    );
    await tester.pumpAndSettle();
    expect(_opacity(tester, 'title a'), 1);
    expect(_opacity(tester, 'body a'), 1);
  });

  testWidgets('the body arrives with a real rise and grow, then settles '
      'exactly in place (owner 2026-11-28)', (tester) async {
    final step = await _pump(tester, []);
    final rest = tester.getTopLeft(find.text('body a')).dy;
    step.value = 'b';
    await tester.pump();
    await tester.pump(_at(0.45));
    final mid = tester.getTopLeft(find.text('body b')).dy;
    // Well below its place mid-way: more than the old 14 px rise allowed.
    expect(mid - rest, greaterThan(14));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('body b')).dy, rest);
  });
}
