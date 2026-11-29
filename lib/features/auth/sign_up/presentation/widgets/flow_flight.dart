import 'dart:async';

import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/payload_flight.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Words that fly from one sign-in step to the next (owner 2026-11-28):
/// A1's typed name lands in A2's title. (A3's number no longer flies to
/// A4, owner 2026-11-28.)
///
/// The steps share one route, so a [Hero] can't carry them. When the person
/// moves on, the leaving step [FlowFlights.arm]s its words (what they say,
/// where they are). Whenever the next step shows its [FlowFlightTarget] of
/// the same tag — at once for the name, after the code is sent for the
/// number — the target launches the flight to itself, staying hidden until
/// the words land. A step that is left any other way [FlowFlights.disarm]s.
/// The flight is the app's [showPayloadFlight], following the target while
/// its step settles. With reduce motion on nothing is armed or flies.
enum FlowFlightState { idle, armed, flying }

/// Where a step's words are on screen, and how they look there.
typedef FlowTextOrigin = ({Rect rect, TextStyle style});

class _Armed {
  _Armed({
    required this.owner,
    required this.text,
    required this.toText,
    required this.measure,
    required this.origin,
  });

  final Object owner;
  final String text;
  final String? toText;
  final FlowTextOrigin? Function() measure;
  final FlowTextOrigin origin;
}

abstract final class FlowFlights {
  static final Map<Object, ValueNotifier<FlowFlightState>> _states = {};
  static final Map<Object, _Armed> _armed = {};

  static ValueNotifier<FlowFlightState> _notifier(Object tag) =>
      _states.putIfAbsent(tag, () => ValueNotifier(FlowFlightState.idle));

  /// Idle, waiting for its target, or on its way.
  static ValueListenable<FlowFlightState> state(Object tag) => _notifier(tag);

  /// Words are waiting to fly to [tag], or flying there.
  static bool isPending(Object tag) =>
      _armed.containsKey(tag) || _notifier(tag).value != FlowFlightState.idle;

  /// The person is moving on from [owner]'s step: [text] will fly from where
  /// [measure] finds it (measured now, and again at take-off if the step is
  /// still there) to the next [FlowFlightTarget] of [tag]. [toText], when
  /// given, is what it becomes on the way (A3's national number turning
  /// into the full one).
  static void arm(
    BuildContext context, {
    required Object tag,
    required Object owner,
    required String text,
    String? toText,
    required FlowTextOrigin? Function() measure,
  }) {
    if (reduceMotionOf(context)) return;
    final origin = measure();
    if (origin == null) return;
    _armed[tag] = _Armed(
      owner: owner,
      text: text,
      toText: toText,
      measure: measure,
      origin: origin,
    );
    if (_notifier(tag).value == FlowFlightState.idle) {
      _notifier(tag).value = FlowFlightState.armed;
    }
  }

  /// [owner]'s step is going without its words having flown (an error kept
  /// it, or it closed): nothing waits any more.
  static void disarm(Object tag, Object owner) {
    if (_armed[tag]?.owner != owner) return;
    _armed.remove(tag);
    if (_notifier(tag).value == FlowFlightState.armed) {
      _notifier(tag).value = FlowFlightState.idle;
    }
  }

  @visibleForTesting
  static void reset() {
    _armed.clear();
    for (final notifier in _states.values) {
      notifier.value = FlowFlightState.idle;
    }
  }
}

/// An even slow-in, slow-out for the words' path and their look.
const Curve _flightCurve = Curves.easeInOutCubic;

/// The name's flight from A1 to A2.
const Object flowNameFlightTag = 'flow-name-flight';


/// A field's typed words: where they are on screen, and how they look.
FlowTextOrigin? editableTextOrigin(
  BuildContext context,
  TextEditingController controller,
) {
  if (!context.mounted) return null;
  RenderEditable? editable;
  TextStyle? style;
  void visit(Element element) {
    if (editable != null) return;
    final widget = element.widget;
    if (widget is EditableText && widget.controller == controller) {
      style = widget.style;
      void find(Element child) {
        if (editable != null) return;
        final render = child.renderObject;
        if (render is RenderEditable) {
          editable = render;
          return;
        }
        child.visitChildElements(find);
      }

      element.visitChildElements(find);
      return;
    }
    element.visitChildElements(visit);
  }

  (context as Element).visitChildElements(visit);
  final render = editable;
  final textStyle = style;
  if (render == null || textStyle == null || !render.attached) return null;
  final text = controller.text;
  if (text.isEmpty) return null;
  final boxes = render.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: text.length),
  );
  if (boxes.isEmpty) return null;
  var local = boxes.first.toRect();
  for (final box in boxes.skip(1)) {
    local = local.expandToInclude(box.toRect());
  }
  return (
    rect: render.localToGlobal(local.topLeft) & local.size,
    style: textStyle,
  );
}

/// Where words flying to [tag] land: hidden while they are on their way,
/// then shown in their place. It launches the flight itself when it
/// appears and words are waiting for it.
class FlowFlightTarget extends StatefulWidget {
  const FlowFlightTarget({
    super.key,
    required this.tag,
    required this.style,
    required this.child,
  });

  final Object tag;

  /// How the words look once they have landed.
  final TextStyle style;
  final Widget child;

  @override
  State<FlowFlightTarget> createState() => _FlowFlightTargetState();
}

class _FlowFlightTargetState extends State<FlowFlightTarget> {
  late final ValueNotifier<FlowFlightState> _state = FlowFlights._notifier(
    widget.tag,
  );
  bool _scheduled = false;

  /// This target's flight is on its way: it alone may land it.
  bool _launched = false;

  @override
  void initState() {
    super.initState();
    // Words armed now, or later while this step is still here (back from
    // A2 and straight on again reuses the same A2, review 4).
    _state.addListener(_maybeLaunch);
    _maybeLaunch();
  }

  void _maybeLaunch() {
    if (_scheduled || _launched) return;
    if (!FlowFlights._armed.containsKey(widget.tag)) return;
    _scheduled = true;
    // Laid out first, so the flight knows where it lands.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted) _launch();
    });
  }

  @override
  void dispose() {
    _state.removeListener(_maybeLaunch);
    // Gone mid-flight: its words must not stay hidden for the next target
    // (review 3). The flight itself ends on its own.
    if (_launched) _land();
    super.dispose();
  }

  void _land() {
    _launched = false;
    // Armed again on the way (a quick back and on): wait for that one.
    _state.value =
        FlowFlights._armed.containsKey(widget.tag)
            ? FlowFlightState.armed
            : FlowFlightState.idle;
  }

  Future<void> _launch() async {
    final tag = widget.tag;
    if (_state.value == FlowFlightState.flying) return;
    final armed = FlowFlights._armed.remove(tag);
    if (armed == null) return;
    _launched = true;
    _state.value = FlowFlightState.flying;
    final toText = armed.toText;
    try {
      final from = armed.measure() ?? armed.origin;
      await showPayloadFlight(
        context: context,
        sourceRect: from.rect,
        // Gone before take-off: the words settle where they started.
        fallbackDestination: from.rect,
        // The target slides in with its step; follow it there.
        trackDestination: true,
        resolveDestination: _rect,
        // Speeds up, then slows into place, evenly (owner 2026-11-28).
        duration: kFlowWordFlightDuration,
        curve: _flightCurve,
        builder: (context, progress) {
          final t = _flightCurve.transform(progress);
          final style = TextStyle.lerp(from.style, widget.style, t)!;
          Widget words(String text) => FittedBox(
            fit: BoxFit.contain,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              text,
              maxLines: 1,
              softWrap: false,
              textScaler: TextScaler.noScaling,
              style: style,
            ),
          );
          if (toText == null || toText == armed.text) return words(armed.text);
          // What was typed turns into what the next step says.
          final into = Interval(
            0.25,
            0.75,
            curve: Curves.easeInOut,
          ).transform(progress);
          return Stack(
            fit: StackFit.expand,
            children: [
              Opacity(opacity: 1 - into, child: words(armed.text)),
              Opacity(opacity: into, child: words(toText)),
            ],
          );
        },
      );
    } finally {
      if (_launched) _land();
    }
  }

  Rect? _rect() {
    if (!mounted) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<FlowFlightState>(
    valueListenable: FlowFlights.state(widget.tag),
    child: widget.child,
    // Hidden only while words are on their way; otherwise the plain
    // words, with nothing added (no layer once they have landed).
    builder:
        (context, state, child) =>
            state == FlowFlightState.idle
                ? child!
                : Opacity(opacity: 0, child: child),
  );
}
