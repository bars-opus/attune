import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// The entry flow's choreography (owner 2026-11-28): between two steps the
/// screen's chrome holds still while its words move.
///
/// A choreographed [SharedAxisStep] puts one [StepMotion] above each step
/// it shows. The step's frame then wraps its parts:
///
/// * [StepMotionChrome] — the back button and the bottom actions. They
///   never move: the arriving step's fade in on top of the leaving step's
///   (first half), and only then do the leaving ones fade out beneath them
///   (second half). Where both steps have the same control in the same
///   place it reads as one control that stays; a new label cross-fades in.
/// * [StepMotionContent] — the title, hint and body. The leaving step's
///   go quickly, all together, the way the person is heading; the arriving
///   step's cascade in after them, one slot after another.
///
/// With reduce motion on, everything only fades.
enum StepMotionPhase { settled, arriving, leaving }

/// Slide distance of a step's words, in logical pixels.
const double kStepContentOffset = 28;

/// The vertical rise of a step's body as it arrives (owner 2026-11-28:
/// more dramatic, with a small grow and a soft overshoot).
const double kStepBodyRise = 44;

/// The body's size as it starts to arrive, growing to full size.
const double kStepBodyScale = 0.94;

/// The body's travel: it overshoots a touch and settles.
const Curve kStepBodyCurve = Cubic(0.34, 1.3, 0.64, 1);

class StepMotion extends InheritedWidget {
  const StepMotion({
    super.key,
    required this.phase,
    required this.animation,
    required this.sign,
    required this.reduce,
    required super.child,
  });

  final StepMotionPhase phase;

  /// The transition, 0 to 1; complete when [phase] is settled.
  final Animation<double> animation;

  /// +1 when the arriving step comes in from the end side (forward, left to
  /// right), -1 the other way.
  final double sign;

  /// Reduce motion: fades only.
  final bool reduce;

  static StepMotion? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StepMotion>();

  @override
  bool updateShouldNotify(StepMotion oldWidget) =>
      phase != oldWidget.phase ||
      animation != oldWidget.animation ||
      sign != oldWidget.sign ||
      reduce != oldWidget.reduce;
}

double _interval(double t, double begin, double end, Curve curve) =>
    curve.transform(((t - begin) / (end - begin)).clamp(0.0, 1.0));

/// One of a step's words: [slot] 0 the title, 1 the hint, 2 the body.
/// Outside a choreographed step it is just [child], unchanged on screen.
class StepMotionContent extends StatelessWidget {
  const StepMotionContent({super.key, required this.slot, required this.child});

  final int slot;
  final Widget child;

  /// Leaving words are gone by this point of the transition.
  static const double leaveEnd = 0.3;

  /// Where slot 0 starts arriving, and the gap to the next slot.
  static const double arriveStart = 0.2;
  static const double arriveStagger = 0.09;
  static const double arriveLength = 0.55;

  /// The body takes longer, so its rise reads.
  static const double bodyArriveLength = 0.7;

  /// How far along this slot's own move is, 0 (start) to 1 (in place):
  /// leaving, 1 is gone.
  double _progress(StepMotion motion, double t) {
    if (motion.reduce) return t;
    if (motion.phase == StepMotionPhase.leaving) {
      return _interval(t, 0, leaveEnd, Easing.emphasizedAccelerate);
    }
    final start = arriveStart + arriveStagger * slot;
    final length = slot >= 2 ? bodyArriveLength : arriveLength;
    return _interval(
      t,
      start,
      (start + length).clamp(0.0, 1.0),
      Easing.emphasizedDecelerate,
    );
  }

  /// This slot's own move, 0 to 1, without an easing (the body puts its
  /// own overshoot on it).
  double _linear(StepMotion motion, {required double t}) {
    final start = arriveStart + arriveStagger * slot;
    final end = (start + bodyArriveLength).clamp(0.0, 1.0);
    return ((t - start) / (end - start)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    // One wrapper chain at rest and in motion, so the end of a transition
    // never remounts the step's own state (its field, its typed title).
    // _StepFade, not Opacity or FadeTransition: fully opaque it adds no
    // layer and needs no compositing, so a screen at rest (every Dating
    // screen on this frame) paints exactly as it did without it.
    final motion = StepMotion.maybeOf(context);
    final moving = motion != null && motion.phase != StepMotionPhase.settled;
    final animation = moving ? motion.animation : kAlwaysCompleteAnimation;
    final leaving = moving && motion.phase == StepMotionPhase.leaving;
    return _StepFade(
      opacity:
          moving
              ? _MappedAnimation(animation, (t) {
                final p = _progress(motion, t);
                return leaving ? 1 - p : p;
              })
              : kAlwaysCompleteAnimation,
      child: AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          var dx = 0.0;
          var dy = 0.0;
          var scale = 1.0;
          if (moving && !motion.reduce) {
            final p = _progress(motion, animation.value);
            if (leaving) {
              dx = -motion.sign * kStepContentOffset * p;
            } else {
              dx = motion.sign * kStepContentOffset * (1 - p);
              // The body rises into place and grows a little, with a soft
              // overshoot: the words land, then the card (owner 2026-11-28).
              if (slot >= 2) {
                final lift =
                    1 -
                    kStepBodyCurve.transform(
                      _linear(motion, t: animation.value),
                    );
                dy = kStepBodyRise * lift;
                scale = 1 - (1 - kStepBodyScale) * lift;
              }
            }
          }
          final moved = Transform.translate(
            offset: Offset(dx, dy),
            child: child,
          );
          // Always there (scale 1 at rest, which paints as nothing extra),
          // so the chain never changes and nothing remounts.
          return Transform.scale(
            scale: scale,
            alignment: Alignment.topCenter,
            child: moved,
          );
        },
      ),
    );
  }
}

/// A step's back button or bottom actions: they hold still between steps.
/// Outside a choreographed step it is just [child], unchanged on screen.
class StepMotionChrome extends StatelessWidget {
  const StepMotionChrome({super.key, required this.child});

  final Widget child;

  /// The arriving chrome is fully in by here; the leaving chrome only
  /// starts to go after it.
  static const double handOver = 0.5;

  @override
  Widget build(BuildContext context) {
    // One wrapper chain at rest and in motion (see StepMotionContent).
    final motion = StepMotion.maybeOf(context);
    final moving = motion != null && motion.phase != StepMotionPhase.settled;
    final leaving = moving && motion.phase == StepMotionPhase.leaving;
    return _StepFade(
      opacity:
          moving
              ? _MappedAnimation(
                motion.animation,
                (t) =>
                    leaving
                        ? 1 - _interval(t, handOver, 1, Curves.easeIn)
                        : _interval(t, 0, handOver, Curves.easeOut),
              )
              : kAlwaysCompleteAnimation,
      child: child,
    );
  }
}

/// [parent] seen through [map].
class _MappedAnimation extends Animation<double>
    with AnimationWithParentMixin<double> {
  _MappedAnimation(this.parent, this.map);

  @override
  final Animation<double> parent;
  final double Function(double) map;

  @override
  double get value => map(parent.value);
}

/// A fade that is nothing at all when fully opaque: unlike [Opacity] and
/// [FadeTransition] it neither composites nor becomes a repaint boundary
/// then, so clips above it still paint on the canvas, pixel for pixel as
/// before. It composites only while partly transparent; at 0 it paints
/// nothing. Its child stays in the semantics tree throughout.
class _StepFade extends SingleChildRenderObjectWidget {
  const _StepFade({required this.opacity, super.child});

  final Animation<double> opacity;

  @override
  _RenderStepFade createRenderObject(BuildContext context) =>
      _RenderStepFade(opacity);

  @override
  void updateRenderObject(BuildContext context, _RenderStepFade renderObject) {
    renderObject.opacity = opacity;
  }
}

class _RenderStepFade extends RenderProxyBox {
  _RenderStepFade(this._opacity) {
    _alpha = _alphaOf(_opacity.value);
  }

  Animation<double> _opacity;
  late int _alpha;

  static int _alphaOf(double value) => (value.clamp(0.0, 1.0) * 255).round();

  set opacity(Animation<double> value) {
    if (identical(value, _opacity)) return;
    if (attached) _opacity.removeListener(_update);
    _opacity = value;
    if (attached) _opacity.addListener(_update);
    _update();
  }

  bool _composites(int alpha) => alpha > 0 && alpha < 255;

  void _update() {
    final alpha = _alphaOf(_opacity.value);
    if (alpha == _alpha) return;
    final was = _composites(_alpha);
    _alpha = alpha;
    if (was != _composites(alpha)) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _opacity.addListener(_update);
    _update();
  }

  @override
  void detach() {
    _opacity.removeListener(_update);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _composites(_alpha);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null || _alpha == 0) {
      layer = null;
      return;
    }
    if (_alpha == 255) {
      layer = null;
      context.paintChild(child, offset);
      return;
    }
    layer = context.pushOpacity(
      offset,
      _alpha,
      super.paint,
      oldLayer: layer as OpacityLayer?,
    );
  }
}
