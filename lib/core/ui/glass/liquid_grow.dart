import 'dart:math' as math;

import 'glass_menu.dart' show liquidPour;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// The glass menus' grow for one surface (owner 2026-12-10; the chat's
/// Quick actions, attach menu and message menu): its shape starts as the
/// [originKey]'s or [originRect]'s button, or with neither a circle at
/// [growFrom] in its own box ([originDiameter] across, else its height),
/// and stretches into the surface with the glass spring (back with an
/// ease-in); its contents fade in once it is nearly there. [fill] is the
/// surface's own colour, drawn as the bare glass until it shows. The
/// corners end at [endRadius], or a pill's when null.
class LiquidGrow extends StatelessWidget {
  const LiquidGrow({
    super.key,
    this.originKey,
    this.originRect,
    this.growFrom = Alignment.center,
    required this.value,
    required this.closing,
    required this.fill,
    required this.child,
    this.shaped = false,
    this.originDiameter,
    this.endRadius,
  });

  final GlobalKey? originKey;

  /// The starting circle's size, with no origin button.
  final double? originDiameter;

  /// The surface's own corner radius; null for a pill.
  final double? endRadius;

  /// The origin button's rect on screen, when there's no key for it (the
  /// attach menu has the paperclip's rect).
  final Rect? originRect;
  final Alignment growFrom;

  /// [value] is already curved (the caller's own spring or bounce, which
  /// may pass 1 a little and bulge): used as the shape as it is.
  final bool shaped;

  /// The progress, 0 to 1 (1 to 0 when closing).
  final double value;
  final bool closing;
  final Color fill;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shape =
        shaped
            ? value
            : closing
            ? Curves.easeInCubic.transform(value)
            : liquidPour.transform(value);
    final content = ((value - (closing ? 0.0 : 0.38)) / (closing ? 0.6 : 0.45))
        .clamp(0.0, 1.0);
    return _LiquidGrowBox(
      originKey: originKey,
      originRect: originRect,
      growFrom: growFrom,
      originDiameter: originDiameter,
      endRadius: endRadius,
      shape: shape,
      content: content,
      fill: fill,
      child: child,
    );
  }
}

class _LiquidGrowBox extends SingleChildRenderObjectWidget {
  const _LiquidGrowBox({
    this.originKey,
    this.originRect,
    required this.growFrom,
    this.originDiameter,
    this.endRadius,
    required this.shape,
    required this.content,
    required this.fill,
    required super.child,
  });

  final GlobalKey? originKey;
  final Rect? originRect;
  final Alignment growFrom;
  final double? originDiameter;
  final double? endRadius;
  final double shape;
  final double content;
  final Color fill;

  @override
  _RenderLiquidGrow createRenderObject(BuildContext context) =>
      _RenderLiquidGrow(originKey, growFrom, shape, content, fill)
        ..originRect = originRect
        ..originDiameter = originDiameter
        ..endRadius = endRadius;

  @override
  void updateRenderObject(BuildContext context, _RenderLiquidGrow r) {
    r
      ..originKey = originKey
      ..originRect = originRect
      ..growFrom = growFrom
      ..originDiameter = originDiameter
      ..endRadius = endRadius
      ..shape = shape
      ..content = content
      ..fill = fill;
  }
}

/// Paints the growing shape and the pill clipped to it. Positions are read
/// as it paints, so it follows the real header and pill layout.
class _RenderLiquidGrow extends RenderProxyBox {
  _RenderLiquidGrow(
    this._originKey,
    this._growFrom,
    this._shape,
    this._content,
    this._fill,
  );

  Alignment _growFrom;
  set growFrom(Alignment value) {
    if (value == _growFrom) return;
    _growFrom = value;
    markNeedsPaint();
  }

  double? _originDiameter;
  set originDiameter(double? value) {
    if (value == _originDiameter) return;
    _originDiameter = value;
    markNeedsPaint();
  }

  double? _endRadius;
  set endRadius(double? value) {
    if (value == _endRadius) return;
    _endRadius = value;
    markNeedsPaint();
  }

  Rect? _originRect;
  set originRect(Rect? value) {
    if (value == _originRect) return;
    _originRect = value;
    markNeedsPaint();
  }

  GlobalKey? _originKey;
  set originKey(GlobalKey? value) {
    if (value == _originKey) return;
    _originKey = value;
    markNeedsPaint();
  }

  double _shape;
  set shape(double value) {
    if (value == _shape) return;
    final was = _growing;
    _shape = value;
    if (was != _growing) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  double _content;
  set content(double value) {
    if (value == _content) return;
    final was = _growing;
    _content = value;
    if (was != _growing) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  Color _fill;
  set fill(Color value) {
    if (value == _fill) return;
    _fill = value;
    markNeedsPaint();
  }

  bool get _growing => _shape != 1 || _content < 1;

  final _clip = LayerHandle<ClipRRectLayer>();
  final _opacity = LayerHandle<OpacityLayer>();

  @override
  bool get alwaysNeedsCompositing => _growing;

  /// The origin button, in this box's coordinates; null when it isn't on
  /// screen. With none, a circle the pill's height at [_growFrom].
  Rect? get _origin {
    if (_originRect case final rect?) {
      return globalToLocal(rect.topLeft) & rect.size;
    }
    final key = _originKey;
    if (key == null) {
      final d = math.min(_originDiameter ?? size.height, size.shortestSide);
      return _growFrom.inscribe(Size(d, d), Offset.zero & size);
    }
    final origin = key.currentContext?.findRenderObject();
    if (origin is! RenderBox || !origin.attached || !origin.hasSize) {
      return null;
    }
    final topLeft = globalToLocal(origin.localToGlobal(Offset.zero));
    return topLeft & origin.size;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    final origin = _growing ? _origin : null;
    if (origin == null) {
      _clip.layer = null;
      _opacity.layer = null;
      context.paintChild(child, offset);
      return;
    }
    final rect = Rect.lerp(origin, Offset.zero & size, _shape)!;
    // From the origin's circle to the surface's own corners.
    final end = _endRadius ?? size.shortestSide / 2;
    final radius = math.min(
      rect.shortestSide / 2,
      origin.shortestSide / 2 +
          (end - origin.shortestSide / 2) * _shape.clamp(0.0, 1.0),
    );
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    // The bare glass until the pill's own fades in over it.
    if (_content < 1) {
      context.canvas.drawRRect(
        shape.shift(offset),
        Paint()..color = _fill.withValues(alpha: _fill.a * (1 - _content)),
      );
    }
    _clip.layer = context.pushClipRRect(needsCompositing, offset, rect, shape, (
      context,
      offset,
    ) {
      _opacity.layer = context.pushOpacity(
        offset,
        (_content * 255).round(),
        (context, offset) => context.paintChild(child, offset),
        oldLayer: _opacity.layer,
      );
    }, oldLayer: _clip.layer);
  }

  @override
  void dispose() {
    _clip.layer = null;
    _opacity.layer = null;
    super.dispose();
  }
}

/// Each item's own 0 to 1 from the menu's linear [value]: item [index]
/// arrives a beat after the one before it.
double liquidStagger(double value, int index) {
  final start = (index * 0.08).clamp(0.0, 0.5);
  final end = (start + 0.6).clamp(0.0, 1.0);
  if (value <= start) return 0;
  if (value >= end) return 1;
  return (value - start) / (end - start);
}

/// An item cascading into a menu (the chat's Quick actions, attach menu and
/// message menu; owner 2026-12-10): it moves [rise] into place (up from
/// below when positive, down from above when negative) while its glass
/// grows out of a circle in its own middle with the glass spring, its
/// contents fading in once it is nearly there. [progress] comes from
/// [liquidStagger].
class LiquidCascade extends StatelessWidget {
  const LiquidCascade({
    super.key,
    required this.progress,
    required this.closing,
    required this.fill,
    required this.child,
    this.rise = 24,
    this.endRadius,
  });

  final double progress;

  /// How far it travels into place.
  final double rise;

  /// The item's own corner radius; null for a pill.
  final double? endRadius;
  final bool closing;
  final Color fill;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final arrived = Curves.easeOutBack.transform(progress);
    return Opacity(
      // The glass shows at once, so its stretch can be seen.
      opacity: Curves.easeOut.transform((progress * 3).clamp(0.0, 1.0)),
      child: Transform.translate(
        offset: Offset(0, rise * (1 - arrived)),
        child: LiquidGrow(
          value: progress,
          closing: closing,
          fill: fill,
          endRadius: endRadius,
          child: child,
        ),
      ),
    );
  }
}
