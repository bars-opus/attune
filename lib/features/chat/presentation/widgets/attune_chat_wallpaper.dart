import 'dart:ui';

import 'package:attune/app/theme/chat_color_scheme.dart';
import 'package:flutter/material.dart';

class AttuneChatWallpaper extends StatefulWidget {
  const AttuneChatWallpaper({
    super.key,
    required this.child,
    this.scrollController,
    this.showPattern = true,
    this.patternAsset = standardPatternAsset,
    this.patternTint,
    this.photo,
    this.photoDim = 0.35,
    this.photoPattern = false,
    this.photoPatternOpacity = 0.15,
  });

  /// The everyday tile (ChatPatternKey.standard.asset). Version 2 (bigger,
  /// shape-packed pieces; tool/chat_pattern/render_v2_test.dart). The first
  /// version is still at assets/images/attune_chat_pattern.png: to go back,
  /// point this and ChatPatternKey.standard.asset at it.
  static const standardPatternAsset =
      'assets/images/attune_chat_pattern_v2.png';
  // Off (owner 2026-12-11): dark mode's background is one plain colour.
  static const _showDarkGradient = false;
  // Restore the background accent independently of the pattern tint/glow.
  static const _showPatternGlow = false;

  final Widget child;
  final ScrollController? scrollController;

  /// The drawn pattern over the background; off, a plain background (the
  /// "Show pattern" chat setting, owner 2026-12-09).
  final bool showPattern;

  /// The tile drawn: the standard one, or today's day pattern (seasonal
  /// chat patterns, owner 2026-12-09).
  final String patternAsset;

  /// The pattern's line colour on a special day (DayLook), instead of the
  /// chat's own; none, the chat's own.
  final Color? patternTint;

  /// Your own photo (owner 2026-12-10): drawn instead of the pattern,
  /// under a dim layer so bubbles stay readable. Kept on this phone only.
  final ImageProvider? photo;

  /// How dark that layer is (0 to 0.7); dark mode adds a little more.
  final double photoDim;

  /// The pattern (today's, or the standard one) over the photo, above the
  /// dim layer (owner 2026-12-10).
  final bool photoPattern;

  /// Its strength, yours to set.
  final double photoPatternOpacity;

  /// Below this dim the photo is bright, so the pattern turns dark to show
  /// on it; from here up it's white.
  static const double photoPatternDarkBelow = 0.25;

  static Color photoPatternColor(double dim) =>
      dim < photoPatternDarkBelow ? Colors.black : Colors.white;

  @override
  State<AttuneChatWallpaper> createState() => _AttuneChatWallpaperState();
}

class _AttuneChatWallpaperState extends State<AttuneChatWallpaper> {
  /// Quantised progress (1/64 steps). Rebuilding on every pixel of scroll
  /// repainted the whole screen for changes nobody can see.
  double _progress = 0;
  static const _steps = 64;

  /// Whether the last build painted [_progress] (the dark gradient). Light
  /// mode never reads it, so scrolling there must not rebuild anything.
  bool _tracksScroll = false;

  /// The tile on screen. A new pattern replaces it only once decoded, so
  /// the background never goes blank between the two (day patterns).
  late String _shownAsset = widget.patternAsset;

  @override
  void initState() {
    super.initState();
    widget.scrollController?.addListener(_onScroll);
    _syncProgress();
  }

  void _loadPattern(String asset) {
    precacheImage(AssetImage(asset), context, onError: (_, __) {}).then((_) {
      if (mounted && widget.patternAsset == asset && _shownAsset != asset) {
        setState(() => _shownAsset = asset);
      }
    });
  }

  @override
  void didUpdateWidget(covariant AttuneChatWallpaper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.patternAsset != widget.patternAsset) {
      _loadPattern(widget.patternAsset);
    }
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_onScroll);
      widget.scrollController?.addListener(_onScroll);
      // Attached to a list already scrolled: show its place now, not at
      // its next scroll.
      _syncProgress();
    }
  }

  double _quantisedProgress(ScrollController controller) =>
      (_scrollGradientProgress(controller) * _steps).round() / _steps;

  /// Reads the attached list's current place (no setState: called where a
  /// build follows anyway).
  void _syncProgress() {
    final controller = widget.scrollController;
    _progress =
        controller == null || !controller.hasClients
            ? 0
            : _quantisedProgress(controller);
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (!_tracksScroll) return;
    final controller = widget.scrollController;
    if (controller == null || !controller.hasClients) return;
    final quantised = _quantisedProgress(controller);
    if (quantised == _progress) return;
    setState(() => _progress = quantised);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // A photo has no scroll gradient: scrolling must not rebuild it.
    final usesScroll =
        widget.photo == null &&
        widget.scrollController != null &&
        isDark &&
        AttuneChatWallpaper._showDarkGradient;
    // Switched to dark while scrolled: _progress went stale while light
    // mode ignored the scroll.
    if (usesScroll && !_tracksScroll) _syncProgress();
    _tracksScroll = usesScroll;
    return _buildWallpaper(context, usesScroll ? _progress : 0);
  }

  Widget _buildWallpaper(BuildContext context, double scrollProgress) {
    final photo = widget.photo;
    if (photo != null) return _buildPhoto(context, photo);
    final isDark =
        Theme.of(context).brightness == Brightness.dark &&
        AttuneChatWallpaper._showDarkGradient;
    final showPatternGlow =
        isDark && AttuneChatWallpaper._showPatternGlow && widget.showPattern;
    // The everyday dark look only (a day's own tint keeps its fade).
    final plainDark =
        Theme.of(context).brightness == Brightness.dark &&
        widget.patternTint == null;
    final ownColors = Theme.of(context).chatColors;
    final chatColors =
        widget.patternTint == null
            ? ownColors
            : ownColors.copyWith(pattern: widget.patternTint);
    final topLeftAccentOpacity = scrollProgress;
    final bottomRightAccentOpacity = 1 - scrollProgress;
    final backgroundAccent =
        Color.lerp(chatColors.background, chatColors.backgroundAccent, 0.28)!;
    final patternAccent =
        Color.lerp(chatColors.pattern, chatColors.backgroundAccent, 0.42)!;
    final patternGlow =
        Color.lerp(chatColors.pattern, chatColors.backgroundAccent, 0.72)!;
    final patternGlowOpacity = chatColors.patternOpacity * 1.55;
    const patternGlowBlur = 7.0;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (isDark)
          _WallpaperGradientLayer(
            background: chatColors.background,
            accent: backgroundAccent,
            progress: scrollProgress,
          )
        else
          ExcludeSemantics(child: ColoredBox(color: chatColors.background)),
        if (showPatternGlow)
          ExcludeSemantics(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback:
                      (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white,
                          Colors.white,
                          Colors.transparent,
                        ],
                        stops: [0, 0.82, 1],
                      ).createShader(bounds),
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: patternGlowBlur,
                      sigmaY: patternGlowBlur,
                    ),
                    child: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback:
                          (bounds) => LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.transparent,
                              patternGlow.withValues(
                                alpha: 0.02 * bottomRightAccentOpacity,
                              ),
                              patternGlow.withValues(
                                alpha:
                                    patternGlowOpacity *
                                    bottomRightAccentOpacity,
                              ),
                            ],
                            stops: const [0, 0.46, 1],
                          ).createShader(bounds),
                      child: _WallpaperTile(_shownAsset),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (showPatternGlow)
          ExcludeSemantics(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback:
                      (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white,
                          Colors.white,
                          Colors.transparent,
                        ],
                        stops: [0, 0.82, 1],
                      ).createShader(bounds),
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: patternGlowBlur,
                      sigmaY: patternGlowBlur,
                    ),
                    child: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback:
                          (bounds) => LinearGradient(
                            begin: Alignment.bottomRight,
                            end: Alignment.topLeft,
                            colors: [
                              Colors.transparent,
                              patternGlow.withValues(
                                alpha: 0.02 * topLeftAccentOpacity,
                              ),
                              patternGlow.withValues(
                                alpha:
                                    patternGlowOpacity * topLeftAccentOpacity,
                              ),
                            ],
                            stops: const [0, 0.46, 1],
                          ).createShader(bounds),
                      child: _WallpaperTile(_shownAsset),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (widget.showPattern)
        ExcludeSemantics(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback:
                    (bounds) => LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      // Dark mode: the pattern even all the way down, on
                      // a plain background (owner 2026-12-11).
                      colors: [
                        Colors.white,
                        Colors.white,
                        plainDark ? Colors.white : Colors.transparent,
                      ],
                      stops: const [0, 0.78, 1],
                    ).createShader(bounds),
                child:
                    showPatternGlow
                        ? ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback:
                              (bounds) => LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  chatColors.pattern.withValues(
                                    alpha: chatColors.patternOpacity,
                                  ),
                                  chatColors.pattern.withValues(
                                    alpha: chatColors.patternOpacity,
                                  ),
                                  patternAccent.withValues(
                                    alpha: chatColors.patternOpacity,
                                  ),
                                ],
                                stops: const [0, 0.44, 1],
                              ).createShader(bounds),
                          child: _WallpaperTile(_shownAsset),
                        )
                        : ColorFiltered(
                          colorFilter: ColorFilter.mode(
                            chatColors.pattern.withValues(
                              alpha: chatColors.patternOpacity,
                            ),
                            BlendMode.srcIn,
                          ),
                          child: _WallpaperTile(_shownAsset),
                        ),
              ),
            ),
          ),
        ),
        if (showPatternGlow)
          ExcludeSemantics(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback:
                      (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white,
                          Colors.white,
                          Colors.transparent,
                        ],
                        stops: [0, 0.78, 1],
                      ).createShader(bounds),
                  child: Opacity(
                    opacity: topLeftAccentOpacity,
                    child: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback:
                          (bounds) => LinearGradient(
                            begin: Alignment.bottomRight,
                            end: Alignment.topLeft,
                            colors: [
                              chatColors.pattern.withValues(
                                alpha: chatColors.patternOpacity,
                              ),
                              chatColors.pattern.withValues(
                                alpha: chatColors.patternOpacity,
                              ),
                              patternAccent.withValues(
                                alpha: chatColors.patternOpacity,
                              ),
                            ],
                            stops: const [0, 0.44, 1],
                          ).createShader(bounds),
                      child: _WallpaperTile(_shownAsset),
                    ),
                  ),
                ),
              ),
            ),
          ),
        widget.child,
      ],
    );
  }

  /// Your photo, filling the screen, under its dim layer. A photo that
  /// can't load (deleted, unreadable) leaves the plain background.
  Widget _buildPhoto(BuildContext context, ImageProvider photo) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dim = (widget.photoDim + (isDark ? 0.2 : 0)).clamp(0.0, 0.85);
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          child: ColoredBox(color: Theme.of(context).chatColors.background),
        ),
        ExcludeSemantics(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: Image(
                key: const ValueKey('chat-background-photo'),
                image: photo,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: ColoredBox(
            key: const ValueKey('chat-background-dim'),
            color: Colors.black.withValues(alpha: dim),
          ),
        ),
        if (widget.photoPattern)
          ExcludeSemantics(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: ColorFiltered(
                  key: const ValueKey('chat-background-pattern'),
                  colorFilter: ColorFilter.mode(
                    AttuneChatWallpaper.photoPatternColor(
                      widget.photoDim,
                    ).withValues(alpha: widget.photoPatternOpacity),
                    BlendMode.srcIn,
                  ),
                  child: _WallpaperTile(_shownAsset),
                ),
              ),
            ),
          ),
        widget.child,
      ],
    );
  }

  double _scrollGradientProgress(ScrollController controller) {
    if (!controller.hasClients) return 0;

    // This is an ambient response to the user's first scroll, not a map of
    // the full message history. Keeping the travel range fixed lets the
    // gradient start moving immediately even in very long conversations.
    const range = 620.0;
    final raw = (controller.offset / range).clamp(0.0, 1.0);
    return Curves.easeInOutCubic.transform(raw);
  }
}

/// The two former layers (a fixed topLeft->bottomRight gradient under a
/// bottomRight->topLeft one faded in by scroll) composited exactly into a
/// single gradient: no Opacity, no saveLayer. Both ran on stops [0, 0.5, 1],
/// so their alpha blend is piecewise-linear on the same stops:
/// t=0 -> lerp(bg, accent, p); t=0.5 -> the shared mid colour;
/// t=1 -> lerp(accent, bg, p).
class _WallpaperGradientLayer extends StatelessWidget {
  const _WallpaperGradientLayer({
    required this.background,
    required this.accent,
    required this.progress,
  });

  final Color background;
  final Color accent;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final mid = Color.lerp(background, accent, 0.2)!;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(background, accent, progress)!,
                mid,
                Color.lerp(accent, background, progress)!,
              ],
              stops: const [0, 0.5, 1],
            ),
          ),
        ),
      ),
    );
  }
}

class _WallpaperTile extends StatelessWidget {
  const _WallpaperTile(this.asset);

  final String asset;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(asset),
            // 1024px of artwork occupies 85% of the chat width (a wider tile,
            // like the standard one's 1536px, just repeats less often).
            // Scaling the whole composition tightens gaps along with the
            // existing shapes.
            scale: 1024 / (constraints.maxWidth * 0.85),
            repeat: ImageRepeat.repeat,
            alignment: Alignment.topCenter,
            fit: BoxFit.none,
            filterQuality: FilterQuality.high,
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
