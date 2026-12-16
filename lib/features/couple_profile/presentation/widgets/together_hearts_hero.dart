// The time-together hero (owner 2026-12-08: romantic, and more creative
// than Date nights' rising hearts). One play when the page opens:
//
//   1. two small hearts, one each, glide in from either side on a little
//      arc and meet in the middle;
//   2. as they touch they become one big heart, which pops in;
//   3. a ring of tiny hearts bursts out from it, and a few more float up
//      and away, swaying;
//   4. the big heart beats three times (a heartbeat's double thump) and
//      rests, while the days together count up inside it.
//
// Tapping the heart plays only the hearts coming out (owner 2026-12-12):
// the big heart stays, gives a little squeeze, the ring bursts and the
// hearts float up, then the beats; a firm haptic (only a tap has one).
// A soft chime plays as the hearts burst and rise, each play.
// Reduce motion: the big heart and the count, still, at once, silent.
// Moments, not loops: nothing runs once it rests.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math' as math;

import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;

/// The big heart's size.
const double togetherHeartSize = 172;

/// How long one play lasts.
const Duration togetherHeroPlay = Duration(milliseconds: 3400);

/// The hero: [days] together, in a heart. [color] the hearts', [glow]
/// the soft light behind the big one.
class TogetherHeartsHero extends ConsumerStatefulWidget {
  const TogetherHeartsHero({
    super.key,
    required this.days,
    required this.color,
    required this.glow,
    required this.onColor,
    this.plays = 1,
    this.size = togetherHeartSize,
    this.showCount = true,
  });

  /// The big heart's size.
  final double size;

  /// The count inside the heart; off when the page shows it below.
  final bool showCount;

  final int days;
  final Color color;
  final Color glow;

  /// The count's colour, on the big heart.
  final Color onColor;

  /// How many times it plays on opening (twice on the anniversary itself).
  final int plays;

  @override
  ConsumerState<TogetherHeartsHero> createState() => _TogetherHeartsHeroState();
}

class _TogetherHeartsHeroState extends ConsumerState<TogetherHeartsHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: togetherHeroPlay,
  );
  bool _started = false;
  bool _merged = false;
  int _playsLeft = 0;

  /// A tap's play: from the merge, the big heart never leaving.
  bool _tapPlay = false;

  @override
  void initState() {
    super.initState();
    // The chime as the two hearts become one and the little hearts burst
    // and rise (owner 2026-12-08), on every play. No haptic here: that's
    // only for a tap.
    _play.addListener(() {
      final merged = _play.value >= _Phase.merge;
      if (merged && !_merged && _play.isAnimating) {
        ref.read(soundServiceProvider).play(AppSound.togetherHearts);
      }
      _merged = merged;
    });
    // Played again while plays are left (twice on the anniversary); it
    // rests on its last frame.
    _play.addStatusListener((status) {
      if (status == AnimationStatus.completed && --_playsLeft > 0) {
        _tapPlay = false;
        _play.forward(from: 0);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _playsLeft = 0;
      _play.stop();
      _play.value = 1;
    } else if (!_started) {
      _started = true;
      _playsLeft = widget.plays;
      _play.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  void _replay() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    // A firm tap you can feel (owner 2026-12-08: haptic only on a tap).
    ref.read(hapticsProvider).medium();
    _playsLeft = 1;
    // Straight to the hearts coming out: the chime with them, now.
    ref.read(soundServiceProvider).play(AppSound.togetherHearts);
    _merged = true;
    _tapPlay = true;
    _play.forward(from: _Phase.merge);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final format = NumberFormat.decimalPattern();
    return Semantics(
      button: !reduce,
      label:
          widget.showCount
              ? AppLocalizations.of(
                context,
              )!.coupleProfile_stripDaysTogether(widget.days)
              : AppLocalizations.of(context)!.coupleProfile_heartsLabel,
      hint:
          reduce
              ? null
              : AppLocalizations.of(context)!.coupleProfile_heartsHint,
      excludeSemantics: true,
      onTap: reduce ? null : _replay,
      child: GestureDetector(
        key: const ValueKey('together-heart'),
        behavior: HitTestBehavior.opaque,
        onTap: _replay,
        child: SizedBox(
          height: widget.size + 96,
          child: AnimatedBuilder(
            animation: _play,
            builder: (context, _) {
              final t = _play.value;
              final heart =
                  _tapPlay ? _Phase.tapScale(t) : _Phase.heartScale(t);
              final shown =
                  _tapPlay
                      ? widget.days
                      : (widget.days * _Phase.countProgress(t)).round();
              return Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  // The soft light behind the heart, breathing with it.
                  Opacity(
                    opacity: (heart.clamp(0.0, 1.2) / 1.2) * 0.9,
                    child: Container(
                      width: widget.size * 1.35 * heart,
                      height: widget.size * 1.35 * heart,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            widget.glow,
                            widget.glow.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (!reduce)
                    Positioned.fill(
                      child: ExcludeSemantics(
                        child: CustomPaint(
                          key: const ValueKey('together-hearts-fx'),
                          painter: _HeartsFx(
                            t: t,
                            color: widget.color,
                            heartSize: widget.size,
                          ),
                        ),
                      ),
                    ),
                  Transform.scale(
                    key: const ValueKey('together-heart-scale'),
                    scale: heart,
                    child: SizedBox(
                      width: widget.size,
                      height: widget.size,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            Icons.favorite_rounded,
                            size: widget.size,
                            color: widget.color,
                          ),
                          // The count, in the heart's widest part.
                          if (widget.showCount)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 18),
                              child: SizedBox(
                                width: widget.size * 0.56,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    format.format(shown),
                                    key: const ValueKey('together-heart-count'),
                                    style: theme.textTheme.displaySmall
                                        ?.copyWith(
                                          color: widget.onColor,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// When each part of one play happens ([t] 0..1).
abstract final class _Phase {
  /// The two hearts meet.
  static const meet = 0.26;

  /// They become one.
  static const merge = 0.30;

  /// The big heart has popped in.
  static const popped = 0.52;

  /// The heart's scale: nothing until the merge, an elastic pop, then
  /// three heartbeats (a double thump each), then rest at 1.
  static double heartScale(double t) {
    if (t < merge) return 0;
    if (t < popped) {
      return Curves.elasticOut.transform((t - merge) / (popped - merge));
    }
    const beatsFrom = 0.58;
    const beat = 0.12;
    final b = t - beatsFrom;
    if (b < 0 || b >= beat * 3) return 1;
    final p = (b % beat) / beat;
    // Lub (bigger), then dub (smaller), then rest.
    double bump(double at, double width, double height) {
      final d = (p - at).abs() / width;
      return d >= 1 ? 0 : height * math.cos(d * math.pi / 2);
    }

    return 1 + bump(0.18, 0.16, 0.09) + bump(0.48, 0.14, 0.05);
  }

  /// A tap's play: the big heart stays, with a soft squeeze as the hearts
  /// burst out, then the same beats.
  static double tapScale(double t) {
    if (t < merge) return 1;
    if (t < popped) {
      final p = (t - merge) / (popped - merge);
      return 1 + 0.08 * math.sin(p * math.pi);
    }
    return heartScale(t);
  }

  /// How far the count has run: from the pop to most of the way through.
  static double countProgress(double t) {
    if (t < merge) return 0;
    final p = ((t - merge) / 0.5).clamp(0.0, 1.0);
    return Curves.easeOutCubic.transform(p);
  }
}

/// Everything but the big heart: the pair gliding in, the burst ring and
/// the hearts floating away.
class _HeartsFx extends CustomPainter {
  _HeartsFx({required this.t, required this.color, required this.heartSize});

  final double t;
  final Color color;
  final double heartSize;

  static const _icon = Icons.favorite_rounded;

  void _heart(
    Canvas canvas,
    Offset at,
    double size,
    Color color, {
    double angle = 0,
  }) {
    if (size <= 0.5 || color.a <= 0.01) return;
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(_icon.codePoint),
        style: TextStyle(
          fontSize: size,
          fontFamily: _icon.fontFamily,
          package: _icon.fontPackage,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(at.dx, at.dy);
    if (angle != 0) canvas.rotate(angle);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);

    // 1. The pair: from either side, on a little arc, tilted towards each
    // other, meeting in the middle; gone once they're one.
    if (t < _Phase.merge) {
      final p = Curves.easeInOutCubic.transform(
        (t / _Phase.meet).clamp(0.0, 1.0),
      );
      final reach = size.width * 0.38;
      final lift = math.sin(p * math.pi) * 28;
      // Touching, they shrink into the big heart.
      final shrink =
          t <= _Phase.meet
              ? 1.0
              : 1 - (t - _Phase.meet) / (_Phase.merge - _Phase.meet);
      final pairSize = 44.0 * shrink;
      final fade = (t / 0.06).clamp(0.0, 1.0);
      for (final side in const [-1.0, 1.0]) {
        _heart(
          canvas,
          centre + Offset(side * reach * (1 - p), -lift),
          pairSize,
          color.withValues(alpha: fade),
          angle: side * -0.35 * (1 - p),
        );
      }
    }

    // 2. The burst: a ring of tiny hearts flying out from the pop, turning
    // as they go, fading out.
    const burstFrom = _Phase.merge;
    const burstFor = 0.30;
    final bp = (t - burstFrom) / burstFor;
    if (bp > 0 && bp < 1) {
      const count = 12;
      final out = Curves.easeOutCubic.transform(bp);
      for (var i = 0; i < count; i++) {
        final a = 2 * math.pi * i / count - math.pi / 2;
        final r = 40 + 108 * out + (i.isEven ? 10 : 0) * out;
        _heart(
          canvas,
          centre + Offset(math.cos(a) * r, math.sin(a) * r * 0.92),
          (i.isEven ? 15.0 : 11.0) * (1 - 0.3 * bp),
          color.withValues(alpha: (1 - bp) * 0.9),
          angle: a + math.pi / 2 + bp * (i.isEven ? 0.6 : -0.6),
        );
      }
    }

    // 3. The float: hearts drifting up and away from the big heart,
    // swaying, each in its own moment, fading.
    const floatCount = 9;
    for (var i = 0; i < floatCount; i++) {
      final from = 0.40 + 0.38 * i / floatCount;
      final p = ((t - from) / 0.42).clamp(0.0, 1.0);
      if (p <= 0 || p >= 1) continue;
      final side = i.isEven ? 1 : -1;
      final start =
          centre + Offset(side * (20.0 + 18 * (i % 3)), heartSize * 0.1);
      final dx =
          side * (10.0 + 8 * (i % 3)) * p + 10 * math.sin(p * 2 * math.pi + i);
      final dy =
          -(heartSize * 0.75 + 14 * (i % 4)) * Curves.easeOut.transform(p);
      final opacity = p < 0.2 ? p / 0.2 : (1 - p) / 0.8;
      _heart(
        canvas,
        start + Offset(dx, dy),
        12.0 + 7 * (i % 3) * (0.6 + 0.4 * p),
        color.withValues(alpha: 0.8 * opacity),
        angle: 0.25 * math.sin(p * math.pi * 2 + i),
      );
    }
  }

  @override
  bool shouldRepaint(_HeartsFx old) =>
      old.t != t || old.color != color || old.heartSize != heartSize;
}
