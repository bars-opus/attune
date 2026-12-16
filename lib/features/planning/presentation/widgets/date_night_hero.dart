// A Date nights plan's header (owner 2026-12-10): a short banner from the
// top of the screen, with a few faint copies of the date's icon in its own
// colour drifting behind the app bar and the name (as an Events cover);
// then the date's name (tap to rename) and the plan's pills. The circle
// and its hearts are gone. The drift plays once on opening (twice on the
// day itself), then rests. Reduce motion: still.
import 'dart:math' as math;

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_idea_icon.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import 'photo_block_view.dart' show planningMemoriesTitle;
import 'planning_drifting_icons.dart';
import 'trip_cover_hero.dart' show PlanningFullBleed;

/// The circle's size.
const double dateHeroCircle = 80;

/// Every Date nights plan but the ideas list (and the template) has one.
bool planningHasDateHero(
  PlanningEntryDetail d, {
  required String? templateKey,
}) =>
    templateKey == 'date_nights' && !d.entry.isDateBank && !d.entry.isTemplate;

/// The date's icon and colour key: the idea's own; a date of their own that
/// matches no kind gets a night out, in rose.
({IconData icon, String color}) planningDateLook(String title) {
  final icon = planningIdeaIcon(title);
  if (icon == Icons.lightbulb_outline_rounded) {
    return (icon: Icons.nightlife_rounded, color: 'rose');
  }
  return (icon: icon, color: planningIdeaColor(title));
}

/// The date's day: its first dated Date block (When).
DateTime? planningDateDay(PlanningEntryDetail d) =>
    d.blocks
        .where((b) => b.type == PlanningBlockType.date && b.dateStart != null)
        .firstOrNull
        ?.dateStart;

/// The photo that stands for the date once it's over: the first one kept
/// in Memories (a video's poster). Null before the day ends, or with none.
String? planningDateMemoryPhoto(PlanningEntryDetail d, {required DateTime today}) {
  final day = d.blocks
      .where((b) => b.type == PlanningBlockType.date && b.dateStart != null)
      .firstOrNull;
  final last = day?.dateEnd ?? day?.dateStart;
  if (last == null || !DateUtils.dateOnly(last).isBefore(DateUtils.dateOnly(today))) {
    return null;
  }
  for (final b in d.blocks) {
    if (b.type == PlanningBlockType.photo &&
        b.title == planningMemoriesTitle &&
        b.photoPaths.isNotEmpty) {
      return planningPosterPath(b.photoPaths.first);
    }
  }
  return null;
}

class DateNightHero extends ConsumerStatefulWidget {
  const DateNightHero({
    super.key,
    required this.args,
    required this.detail,
    required this.pills,
    this.scroll,
    this.today,
  });

  final PlanningEntryArgs args;
  final PlanningEntryDetail detail;

  /// The plan's pills, under the name.
  final Widget pills;

  /// The page's scroll: pulled down past the top, the circle grows with
  /// the pull (owner 2026-12-08).
  final ScrollController? scroll;

  /// Today (tests); the device's day otherwise.
  final DateTime? today;

  @override
  ConsumerState<DateNightHero> createState() => _DateNightHeroState();
}

class _DateNightHeroState extends ConsumerState<DateNightHero>
    with TickerProviderStateMixin {
  // A slow drift, as on an Events cover: once on opening (twice on the
  // day itself), then at rest.
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  bool _started = false;

  /// Blossoms falling from the top, set off by a pull at the top of the
  /// page (owner 2026-12-10: a romantic touch, as the seasonal patterns).
  late final AnimationController _fall = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  void _onScroll() {
    final scroll = widget.scroll;
    if (scroll == null || !scroll.hasClients || !mounted) return;
    if (scroll.offset < -24 &&
        !_fall.isAnimating &&
        !MediaQuery.disableAnimationsOf(context)) {
      _fall.forward(from: 0);
    }
  }

  @override
  void initState() {
    super.initState();
    widget.scroll?.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(DateNightHero old) {
    super.didUpdateWidget(old);
    if (old.scroll != widget.scroll) {
      old.scroll?.removeListener(_onScroll);
      widget.scroll?.addListener(_onScroll);
    }
  }

  DateTime get _today => widget.today ?? DateTime.now();

  bool get _isTheDay {
    final day = planningDateDay(widget.detail);
    return day != null && DateUtils.isSameDay(day, _today);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _play.stop();
      _play.value = 0;
    } else if (!_started) {
      _started = true;
      // Once on opening; on the day itself, twice.
      _play.repeat(count: _isTheDay ? 2 : 1);
    }
  }

  @override
  void dispose() {
    widget.scroll?.removeListener(_onScroll);
    _fall.dispose();
    _play.dispose();
    super.dispose();
  }

  Future<void> _rename() async {
    final entry = widget.detail.entry;
    final title = await askPlanningText(
      context,
      title: AppLocalizations.of(context)!.planning_coverRename,
      label: AppLocalizations.of(context)!.planning_coverRenameLabel,
      initial: entry.title,
      maxLength: 120,
    );
    final t = title?.trim();
    if (t == null || t.isEmpty || t == entry.title || !mounted) return;
    try {
      await ref.read(planningEntryProvider(widget.args).notifier).rename(t);
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final entry = widget.detail.entry;
    final look = planningDateLook(entry.title);
    // The date's own colour, faint (owner 2026-12-10).
    final ink = planningTextTone(look.color, theme.brightness);
    // A short banner (owner 2026-12-10): no circle; a few faint copies of
    // the date's icon drift behind the bar and the name, as on an Events
    // cover. It starts at the top of the screen, behind the app bar.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          // The name takes the full width, so it centres.
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: PlanningFullBleed(
                  width: media.size.width,
                  // Full height: the full-bleed box lets its child be as
                  // short as it likes, and a bare paint would be nothing.
                  child: SizedBox.expand(
                    child: ClipRect(
                    child: AnimatedBuilder(
                      animation: _play,
                      builder:
                          (context, _) => CustomPaint(
                            key: const ValueKey('date-hero-icons'),
                            painter: PlanningDriftingIcons(
                              icon: look.icon,
                              color: ink.withValues(alpha: 0.14),
                              t: _play.value,
                            ),
                          ),
                    ),
                  ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                top: media.padding.top + kToolbarHeight + Spacing.lg,
                bottom: Spacing.md,
              ),
              child: Semantics(
                button: true,
                header: true,
                hint: AppLocalizations.of(context)!.planning_coverRename,
                child: GestureDetector(
                  key: const ValueKey('date-hero-title'),
                  behavior: HitTestBehavior.opaque,
                  onTap: _rename,
                  // Pulled down at the top, the name grows with the pull,
                  // as the circle used to.
                  child: _PullScale(
                    scroll: widget.scroll,
                    child: Text(
                      entry.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // The blossoms, over the banner and a little below it.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: media.size.height * 0.55,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: PlanningFullBleed(
                    width: media.size.width,
                    child: SizedBox.expand(
                      child: AnimatedBuilder(
                        animation: _fall,
                        builder:
                            (context, _) =>
                                _fall.isAnimating
                                    ? CustomPaint(
                                      key: const ValueKey('date-hero-blossoms'),
                                      painter: _FallingBlossoms(
                                        t: _fall.value,
                                        colours: [
                                          ink,
                                          Color.lerp(ink, Colors.white, 0.45)!,
                                          const Color(0xFFF6B6C8),
                                        ],
                                      ),
                                    )
                                    : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        widget.pills,
      ],
    );
  }
}

/// Grows [child] with a pull past the top of the page, gently (a name is
/// short: a circle's one-for-one growth would blow it up).
class _PullScale extends StatelessWidget {
  const _PullScale({required this.scroll, required this.child});

  final ScrollController? scroll;
  final Widget child;

  /// How far a pull goes for the name to double.
  static const double doubleAt = 220;

  @override
  Widget build(BuildContext context) {
    final scroll = this.scroll;
    if (scroll == null) return child;
    return AnimatedBuilder(
      animation: scroll,
      child: child,
      builder: (context, child) {
        final pull =
            scroll.hasClients && scroll.offset < 0 ? -scroll.offset : 0.0;
        return Transform.scale(
          scale: 1 + pull / doubleAt,
          alignment: Alignment.bottomCenter,
          child: child,
        );
      },
    );
  }
}

/// Rose petals and five-petal blossoms drifting down from the top, curling
/// and tumbling as they fall, with a few small hearts among them, fading at the end ([t] 0..1 is
/// one fall). Owner 2026-12-11: something more romantic than blossoms.
class _FallingBlossoms extends CustomPainter {
  _FallingBlossoms({required this.t, required this.colours});

  final double t;

  /// The blossoms' colours (the date's own, a lighter shade, soft pink);
  /// rose petals keep their own reds and pinks.
  final List<Color> colours;

  static const int count = 30;

  /// Deep rose to blush: each petal shades from the first to the second.
  static const List<(Color, Color)> _petals = [
    (Color(0xFFB0123F), Color(0xFFE8475F)),
    (Color(0xFFD62F5A), Color(0xFFF48FA8)),
    (Color(0xFFE8475F), Color(0xFFF8C1CF)),
    (Color(0xFFC2185B), Color(0xFFF06292)),
  ];

  /// One petal, about 22 tall: round at the top with a soft notch, cupped,
  /// narrowing to its base.
  static Path _petal() {
    return Path()
      ..moveTo(0, 11)
      ..cubicTo(-9, 6, -11, -4, -6, -10)
      ..cubicTo(-3, -12.5, -1, -11, 0, -8.5)
      ..cubicTo(1, -11, 3, -12.5, 6, -10)
      ..cubicTo(11, -4, 9, 6, 0, 11)
      ..close();
  }

  static Path _heart(double size) {
    final w = size / 2;
    return Path()
      ..moveTo(0, size * 0.3 - size / 2)
      ..cubicTo(-w * 0.1, size * 0.05 - size / 2, -w, -size * 0.05 - size / 2,
          -w, size * 0.3 - size / 2)
      ..cubicTo(-w, size * 0.62 - size / 2, -w * 0.3, size * 0.78 - size / 2,
          0, size * 0.98 - size / 2)
      ..cubicTo(w * 0.3, size * 0.78 - size / 2, w, size * 0.62 - size / 2, w,
          size * 0.3 - size / 2)
      ..cubicTo(w, -size * 0.05 - size / 2, w * 0.1, size * 0.05 - size / 2, 0,
          size * 0.3 - size / 2)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(11);
    final s = t * 3.6;
    final alpha = (t < 0.75 ? 1.0 : (1 - t) / 0.25).clamp(0.0, 1.0);
    final petal = _petal();
    for (var i = 0; i < count; i++) {
      final x0 = r.nextDouble() * size.width;
      final y0 = -24 - r.nextDouble() * size.height * 0.5;
      // Slower than snow: petals float.
      final v = 70 + r.nextDouble() * 70;
      final amp = 16 + r.nextDouble() * 26;
      final f = 0.7 + r.nextDouble() * 0.9;
      final ph = r.nextDouble() * math.pi * 2;
      final spin = (r.nextDouble() - 0.5) * 2.4;
      final scale = 0.7 + r.nextDouble() * 0.6;
      final heart = i % 7 == 3;
      // Rose petals and blossoms mixed (owner 2026-12-11), about one in
      // three a blossom.
      final blossom = !heart && i % 3 == 1;
      canvas
        ..save()
        ..translate(x0 + amp * math.sin(f * s + ph), y0 + v * s)
        ..rotate(ph + spin * s)
        // A slow curl, so each petal turns its face and edge.
        ..scale(scale * (0.35 + 0.65 * math.cos(f * 1.3 * s + ph).abs()),
            scale);
      if (blossom) {
        final paint =
            Paint()
              ..color = colours[i % colours.length].withValues(
                alpha: 0.85 * alpha,
              );
        for (var k = 0; k < 5; k++) {
          final a = k * 2 * math.pi / 5;
          canvas.drawCircle(
            Offset(math.cos(a), math.sin(a)) * 4.6,
            3.8,
            paint,
          );
        }
        canvas.drawCircle(
          Offset.zero,
          2.4,
          Paint()..color = const Color(0xFFF2C14E).withValues(alpha: alpha),
        );
      } else if (heart) {
        canvas.drawPath(
          _heart(12),
          Paint()
            ..color = const Color(0xFFE8475F).withValues(alpha: 0.9 * alpha),
        );
      } else {
        final (deep, soft) = _petals[i % _petals.length];
        canvas.drawPath(
          petal,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                deep.withValues(alpha: 0.95 * alpha),
                soft.withValues(alpha: 0.9 * alpha),
              ],
            ).createShader(const Rect.fromLTWH(-11, -12.5, 22, 23.5)),
        );
        // The petal's fold: a faint line from its base.
        canvas.drawLine(
          const Offset(0, 9),
          const Offset(0, -4),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.18 * alpha)
            ..strokeWidth = 0.8,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FallingBlossoms old) => old.t != t;
}
