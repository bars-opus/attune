// Liquid glass: the one surface every glass control is built from.
//
// Layers, back to front:
//   1. a soft shadow under the shape (outside the clip);
//   2. the backdrop, blurred, saturated and, on Impeller, bent at the rim
//      by shaders/liquid_glass.frag (_GlassBackdrop);
//   3. a tint, so text on the glass stays readable;
//   4. the rim: a thin bright edge where the light catches (top left and
//      bottom right), dim on the other two corners, over a soft glow of
//      the glass's thickness just inside it;
//   5. the child.
//
// Without Impeller (tests, older Android GPUs) the bending is skipped and the
// rest still draws. With the system's high-contrast setting the glass turns
// into a plain opaque surface: nothing shows through it.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// How much of the background a glass surface lets through.
enum GlassVariant {
  /// Mostly clear: a light blur, a thin tint (floating buttons over content).
  clear,

  /// The default: frosted enough for text (bars, capsules).
  regular,

  /// For menus: see-through enough that what is under it shows, blurred,
  /// with just enough tint for its rows (owner 2026-11-27, after Apple's
  /// Liquid Glass: "blurs content behind the material").
  thick,
}

/// The values a [GlassVariant] stands for, light or dark.
@immutable
class GlassLook {
  const GlassLook({
    required this.blur,
    required this.saturation,
    required this.tint,
    required this.rimLight,
    required this.rimShade,
    required this.shadow,
  });

  final double blur;
  final double saturation;
  final Color tint;
  final Color rimLight;
  final Color rimShade;
  final Color shadow;

  /// Between two looks: glass that thickens as it grows (Apple: glass that
  /// morphs to a larger size reads as a thicker material).
  static GlassLook lerp(GlassLook a, GlassLook b, double t) => GlassLook(
    blur: a.blur + (b.blur - a.blur) * t,
    saturation: a.saturation + (b.saturation - a.saturation) * t,
    tint: Color.lerp(a.tint, b.tint, t)!,
    rimLight: Color.lerp(a.rimLight, b.rimLight, t)!,
    rimShade: Color.lerp(a.rimShade, b.rimShade, t)!,
    shadow: Color.lerp(a.shadow, b.shadow, t)!,
  );

  static GlassLook of(BuildContext context, GlassVariant variant) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    switch (variant) {
      case GlassVariant.clear:
        return GlassLook(
          blur: 1.5,
          saturation: 1.4,
          tint: dark ? const Color(0x141C1C1E) : const Color(0x1AFFFFFF),
          rimLight: dark ? const Color(0x59FFFFFF) : const Color(0xCCFFFFFF),
          rimShade: dark ? const Color(0x14FFFFFF) : const Color(0x1A000000),
          shadow: dark ? const Color(0x1F000000) : const Color(0x0A000000),
        );
      case GlassVariant.regular:
        return GlassLook(
          blur: 5,
          saturation: 1.6,
          // Was 0x66/0x73 (owner 2026-11-27, after macOS Control Centre:
          // the glass barely tints; the blur does the work).
          tint: dark ? const Color(0x331C1C1E) : const Color(0x33FFFFFF),
          rimLight: dark ? const Color(0x4DFFFFFF) : const Color(0xE6FFFFFF),
          rimShade: dark ? const Color(0x14FFFFFF) : const Color(0x14000000),
          shadow: dark ? const Color(0x26000000) : const Color(0x0F000000),
        );
      case GlassVariant.thick:
        return GlassLook(
          // Kept low: a heavier blur reaches the shader at low resolution
          // and its bent rim turns blocky (seen on the simulator).
          blur: 6,
          saturation: 1.8,
          // Was 0xC7/0xD1, then 0x80/0x8C (owner 2026-11-27, after macOS
          // Control Centre): a little more than regular, for rows of text.
          tint: dark ? const Color(0x591C1C1E) : const Color(0x4DF7F7F9),
          rimLight: dark ? const Color(0x40FFFFFF) : const Color(0xF2FFFFFF),
          rimShade: dark ? const Color(0x14FFFFFF) : const Color(0x12000000),
          shadow: dark ? const Color(0x33000000) : const Color(0x14000000),
        );
    }
  }
}

/// Loads the refraction shader once, on Impeller only.
class LiquidGlassShader {
  LiquidGlassShader._();

  static ui.FragmentProgram? _program;
  static Future<void>? _loading;

  /// The loaded program, or null (not loaded yet, or no Impeller).
  static ui.FragmentProgram? get program => _program;

  /// Whether this renderer can bend the backdrop at all.
  static bool get supported => ui.ImageFilter.isShaderFilterSupported;

  /// Starts loading (once); completes when loaded or when it failed.
  static Future<void> ensureLoaded() {
    if (!supported) return Future<void>.value();
    return _loading ??= ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag')
        .then<void>((p) => _program = p)
        .catchError((Object _) {});
  }

  /// Development only: paint the shader's texture coordinates.
  static bool debugCoordinates = false;
}

/// A glass surface in the shape of [borderRadius] (a capsule by default).
class LiquidGlass extends StatefulWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.variant = GlassVariant.regular,
    this.borderRadius,
    this.tint,
    this.refract = true,
    this.refraction = 11,
    this.shadow = true,
    this.padding,
    this.followRoute = true,
    this.growFrom,
    this.grow = 1,
  });

  final Widget child;
  final GlassVariant variant;

  /// While glass morphs to a larger size: the look it starts as, and how
  /// far ([grow], 0..1) it has become [variant]. Null: just [variant].
  final GlassVariant? growFrom;
  final double grow;

  /// The shape; null is a capsule (half the shorter side).
  final BorderRadius? borderRadius;

  /// Mixed over the variant's tint (for a coloured, selected or primary glass).
  final Color? tint;

  /// Bend the backdrop at the rim. Use it for glass that stays where it is
  /// on screen (bars, floating buttons, menus): glass inside a scrolling list
  /// moves without repainting, and its bend would lag behind it.
  final bool refract;

  /// The largest bend at the rim, in logical pixels.
  final double refraction;

  final bool shadow;
  final EdgeInsetsGeometry? padding;

  /// Drop the bend while this glass's page is sliding in or out. Glass that
  /// repaints every frame of its own animation (the menu) turns this off.
  final bool followRoute;

  @override
  State<LiquidGlass> createState() => _LiquidGlassState();
}

class _LiquidGlassState extends State<LiquidGlass> {
  ModalRoute<Object?>? _route;

  // True while this glass's page slides in or out: the page moves without
  // repainting the glass, so the bend would lag behind it (final review I1).
  bool _routeMoving = false;

  @override
  void initState() {
    super.initState();
    if (widget.refract && LiquidGlassShader.program == null && LiquidGlassShader.supported) {
      LiquidGlassShader.ensureLoaded().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = widget.followRoute ? ModalRoute.of(context) : null;
    if (route == _route) return;
    _route?.animation?.removeStatusListener(_onRouteStatus);
    _route?.secondaryAnimation?.removeStatusListener(_onRouteStatus);
    _route = route;
    _route?.animation?.addStatusListener(_onRouteStatus);
    _route?.secondaryAnimation?.addStatusListener(_onRouteStatus);
    _routeMoving = _isMoving();
  }

  bool _isMoving() {
    bool moving(Animation<double>? a) => a != null && (a.status == AnimationStatus.forward || a.status == AnimationStatus.reverse);
    return moving(_route?.animation) || moving(_route?.secondaryAnimation);
  }

  void _onRouteStatus(AnimationStatus _) {
    final moving = _isMoving();
    if (moving != _routeMoving && mounted) setState(() => _routeMoving = moving);
  }

  @override
  void dispose() {
    _route?.animation?.removeStatusListener(_onRouteStatus);
    _route?.secondaryAnimation?.removeStatusListener(_onRouteStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final from = widget.growFrom;
    final look = from == null
        ? GlassLook.of(context, widget.variant)
        : GlassLook.lerp(
            GlassLook.of(context, from),
            GlassLook.of(context, widget.variant),
            widget.grow.clamp(0.0, 1.0),
          );
    final highContrast = MediaQuery.highContrastOf(context);
    final scheme = Theme.of(context).colorScheme;
    // A null radius is a capsule: RRect clamps a very large radius.
    final radius = widget.borderRadius ?? const BorderRadius.all(Radius.circular(999));

    Widget content = widget.padding == null
        ? widget.child
        : Padding(padding: widget.padding!, child: widget.child);

    if (highContrast) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: widget.tint ?? scheme.surfaceContainerHighest,
          borderRadius: radius,
          border: Border.all(color: scheme.outline, width: 1),
        ),
        child: content,
      );
    }

    final tint = widget.tint == null ? look.tint : Color.alphaBlend(widget.tint!, look.tint);

    content = CustomPaint(
      foregroundPainter: _RimPainter(radius: radius, light: look.rimLight, shade: look.rimShade),
      child: DecoratedBox(
        decoration: BoxDecoration(color: tint, borderRadius: radius),
        child: content,
      ),
    );

    final glass = _GlassBackdrop(
      borderRadius: radius,
      blur: look.blur,
      saturation: look.saturation,
      refraction: widget.refract && !_routeMoving ? widget.refraction : 0,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      shaderReady: LiquidGlassShader.program != null,
      child: content,
    );

    if (!widget.shadow) return glass;
    // The shadow is painted after the glass, outside its shape only
    // (owner 2026-11-27: the edge looked doubled). Painted first, the glass
    // saw its own shadow behind it, and the bend at the rim, which pulls in
    // what is just outside, pressed that dark band into a second edge
    // inside the first.
    return CustomPaint(
      foregroundPainter: _OutsideShadowPainter(
        radius: radius,
        shadows: [
          // Barely there: Apple's glass floats without a heavy shadow.
          BoxShadow(color: look.shadow, blurRadius: 16, spreadRadius: -2, offset: const Offset(0, 4)),
          BoxShadow(
            color: look.shadow.withValues(alpha: look.shadow.a * 0.5),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: glass,
    );
  }
}

/// Box shadows drawn only outside the glass's shape, so nothing dark sits
/// behind the glass for it to show (and bend) through itself.
class _OutsideShadowPainter extends CustomPainter {
  _OutsideShadowPainter({required this.radius, required this.shadows});

  final BorderRadius radius;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final shape = radius.toRRect(rect);
    var reach = 0.0;
    for (final s in shadows) {
      reach = [reach, s.blurRadius * 2 + s.spreadRadius.abs() + s.offset.distance].reduce((a, b) => a > b ? a : b);
    }
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect.inflate(reach)),
      Path()..addRRect(shape),
    );
    canvas.save();
    canvas.clipPath(outside);
    for (final s in shadows) {
      canvas.drawRRect(shape.shift(s.offset).inflate(s.spreadRadius), s.toPaint());
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OutsideShadowPainter old) =>
      old.radius != radius || !listEquals(old.shadows, shadows);
}

/// The specular rim: bright where the light falls, dim on the far side.
class _RimPainter extends CustomPainter {
  _RimPainter({required this.radius, required this.light, required this.shade});

  final BorderRadius radius;
  final Color light;
  final Color shade;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final shape = radius.toRRect(rect);
    // Light catches two opposite corners, top left and bottom right, and
    // fades at the other two, as on Apple's Liquid Glass (owner
    // 2026-11-27). Along the diagonal, the other two corners sit at 0.5.
    Shader edge(double strength) => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            light.withValues(alpha: light.a * strength),
            shade.withValues(alpha: shade.a * strength),
            light.withValues(alpha: light.a * 0.8 * strength),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(rect);

    // The glass's thickness: a soft glow just inside the rim.
    canvas.save();
    canvas.clipRRect(shape);
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
        ..shader = edge(0.35),
    );
    canvas.restore();

    // The rim itself: one thin bright line.
    canvas.drawRRect(
      shape.deflate(0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = edge(1),
    );
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.radius != radius || old.light != light || old.shade != shade;
}

/// Clips to the shape and filters what is behind it.
class _GlassBackdrop extends SingleChildRenderObjectWidget {
  const _GlassBackdrop({
    required this.borderRadius,
    required this.blur,
    required this.saturation,
    required this.refraction,
    required this.devicePixelRatio,
    required this.shaderReady,
    super.child,
  });

  final BorderRadius borderRadius;
  final double blur;
  final double saturation;
  final double refraction;
  final double devicePixelRatio;

  /// Changes once, when the shader has loaded: the glass repaints with it.
  final bool shaderReady;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGlassBackdrop(
        borderRadius: borderRadius,
        blur: blur,
        saturation: saturation,
        refraction: refraction,
        devicePixelRatio: devicePixelRatio,
        shaderReady: shaderReady,
      );

  @override
  void updateRenderObject(BuildContext context, _RenderGlassBackdrop renderObject) {
    renderObject
      ..borderRadius = borderRadius
      ..blur = blur
      ..saturation = saturation
      ..refraction = refraction
      ..devicePixelRatio = devicePixelRatio
      ..shaderReady = shaderReady;
  }
}

class _RenderGlassBackdrop extends RenderProxyBox {
  _RenderGlassBackdrop({
    required BorderRadius borderRadius,
    required double blur,
    required double saturation,
    required double refraction,
    required double devicePixelRatio,
    required bool shaderReady,
  })  : _shaderReady = shaderReady,
        _borderRadius = borderRadius,
        _blur = blur,
        _saturation = saturation,
        _refraction = refraction,
        _devicePixelRatio = devicePixelRatio;

  BorderRadius _borderRadius;
  set borderRadius(BorderRadius v) {
    if (v == _borderRadius) return;
    _borderRadius = v;
    markNeedsPaint();
  }

  double _blur;
  set blur(double v) {
    if (v == _blur) return;
    _blur = v;
    markNeedsPaint();
  }

  double _saturation;
  set saturation(double v) {
    if (v == _saturation) return;
    _saturation = v;
    markNeedsPaint();
  }

  double _refraction;
  set refraction(double v) {
    if (v == _refraction) return;
    _refraction = v;
    markNeedsPaint();
  }

  double _devicePixelRatio;
  set devicePixelRatio(double v) {
    if (v == _devicePixelRatio) return;
    _devicePixelRatio = v;
    markNeedsPaint();
  }

  bool _shaderReady;
  set shaderReady(bool v) {
    if (v == _shaderReady) return;
    _shaderReady = v;
    markNeedsPaint();
  }

  ui.FragmentShader? _shader;
  final LayerHandle<ClipRRectLayer> _clip = LayerHandle<ClipRRectLayer>();
  final LayerHandle<BackdropFilterLayer> _backdrop = LayerHandle<BackdropFilterLayer>();

  @override
  bool get alwaysNeedsCompositing => true;

  static List<double> _saturationMatrix(double s) {
    const r = 0.2126, g = 0.7152, b = 0.0722;
    final i = 1 - s;
    return <double>[
      r * i + s, g * i, b * i, 0, 0, //
      r * i, g * i + s, b * i, 0, 0, //
      r * i, g * i, b * i + s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }

  ui.ImageFilter _filter() {
    ui.ImageFilter filter = ui.ImageFilter.blur(
      sigmaX: _blur,
      sigmaY: _blur,
      tileMode: TileMode.mirror,
    );
    if (_saturation != 1) {
      filter = ui.ImageFilter.compose(
        outer: ui.ColorFilter.matrix(_saturationMatrix(_saturation)),
        inner: filter,
      );
    }
    final program = LiquidGlassShader.program;
    if (_refraction > 0 && program != null && LiquidGlassShader.supported) {
      final shader = _shader ??= program.fragmentShader();
      final toScreen = getTransformTo(null);
      final rect = MatrixUtils.transformRect(toScreen, Offset.zero & size);
      final scale = size.width > 0 ? rect.width / size.width : 1.0;
      final px = _devicePixelRatio;
      final radius = _borderRadius.topLeft.x
          .clamp(0.0, size.shortestSide / 2) * scale * px;
      shader
        ..setFloat(0, 0) // uSize: the engine's
        ..setFloat(1, 0)
        ..setFloat(2, rect.left * px)
        ..setFloat(3, rect.top * px)
        ..setFloat(4, rect.width * px)
        ..setFloat(5, rect.height * px)
        ..setFloat(6, radius)
        ..setFloat(7, _refraction * scale * px)
        ..setFloat(8, (size.shortestSide * 0.42).clamp(8.0, 40.0) * scale * px)
        ..setFloat(9, 0.6)
        ..setFloat(10, LiquidGlassShader.debugCoordinates ? 1 : 0);
      // The bend goes last: composed the other way round (bend, then
      // frost), Impeller dropped the shader for most glass on screen.
      filter = ui.ImageFilter.compose(outer: ui.ImageFilter.shader(shader), inner: filter);
    }
    return filter;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final rrect = _borderRadius.toRRect(bounds);
    _clip.layer = context.pushClipRRect(
      needsCompositing,
      offset,
      bounds,
      rrect,
      (context, offset) {
        final layer = _backdrop.layer ?? BackdropFilterLayer();
        // A shader filter equals the last one whenever it wraps the same
        // shader, so the layer would keep the old filter and its old
        // uniforms (final review C1): clear it so the new one is taken.
        layer.filter = null;
        layer.filter = _filter();
        _backdrop.layer = layer;
        context.pushLayer(layer, super.paint, offset);
      },
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    _backdrop.layer = null;
    _shader?.dispose();
    _shader = null;
    super.dispose();
  }
}
