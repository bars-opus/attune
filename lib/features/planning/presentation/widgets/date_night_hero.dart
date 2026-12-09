// A Date nights plan's hero (owner 2026-12-08): on the page itself, not a
// cover. In the middle, the idea's icon in a big circle of its colour,
// popping in; little hearts float up out of the circle and fade (no glow,
// owner 2026-12-08). Under
// it the date's name (tap to rename), then the plan's pills. Once the date
// has passed and they've kept a photo in Memories, that photo fills the
// circle: the page turns from what they planned into what they did.
// The hearts play once on opening (twice on the day itself), then
// rest. Reduce motion: everything still, no hearts.
import 'dart:math' as math;

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/pull_to_grow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_idea_icon.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import 'photo_block_view.dart' show PlanningStoredImage, planningMemoriesTitle;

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
    with SingleTickerProviderStateMixin {
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  bool _started = false;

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
      _play.value = 1;
    } else if (!_started) {
      _started = true;
      // Once on opening; on the day itself, twice.
      _play.repeat(count: _isTheDay ? 2 : 1);
    }
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  Future<void> _rename() async {
    final entry = widget.detail.entry;
    final title = await askPlanningText(
      context,
      title: 'Rename',
      label: 'Title',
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
    final entry = widget.detail.entry;
    final look = planningDateLook(entry.title);
    final tone = planningTone(context, look.color);
    final photo = planningDateMemoryPhoto(widget.detail, today: _today);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final hearts = _isTheDay ? 10 : 6;
    // The page runs up behind the app bar (so the hearts rise into it): the
    // hero starts under the bar.
    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + kToolbarHeight + Spacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: dateHeroCircle + 8,
            child: AnimatedBuilder(
              animation: _play,
              builder: (context, _) {
                final t = _play.value;
                // The circle pops in on the first play only.
                final pop =
                    reduce || _play.status == AnimationStatus.completed
                        ? 1.0
                        : Curves.elasticOut.transform(
                          (t / 0.45).clamp(0.0, 1.0),
                        );
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    if (!reduce && _play.isAnimating)
                      Positioned.fill(
                        child: ExcludeSemantics(
                          child: CustomPaint(
                            key: const ValueKey('date-hero-hearts'),
                            painter: _Hearts(
                              count: hearts,
                              color: tone.onContainer,
                              t: t,
                              circleBottom: 8,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 8,
                      // Pulled down at the top, it grows with the pull.
                      child: PullToGrow(
                        scroll: widget.scroll,
                        child: Transform.scale(
                        scale: 0.6 + 0.4 * pop,
                        child: Container(
                          key: const ValueKey('date-hero-circle'),
                          width: dateHeroCircle,
                          height: dateHeroCircle,
                          decoration: BoxDecoration(
                            color: tone.container,
                            shape: BoxShape.circle,
                            border:
                                photo == null
                                    ? null
                                    : Border.all(color: Colors.white, width: 4),
                          ),
                          child:
                              photo == null
                                  ? Icon(
                                    look.icon,
                                    size: dateHeroCircle * 0.48,
                                    color: tone.onContainer,
                                  )
                                  : ClipOval(
                                    key: const ValueKey('date-hero-photo'),
                                    child: PlanningStoredImage(
                                      path: photo,
                                      borderRadius: BorderRadius.zero,
                                    ),
                                  ),
                        ),
                      ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: Spacing.md),
          Semantics(
            button: true,
            header: true,
            hint: 'Rename',
            child: GestureDetector(
              key: const ValueKey('date-hero-title'),
              behavior: HitTestBehavior.opaque,
              onTap: _rename,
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
          widget.pills,
        ],
      ),
    );
  }
}

/// Little hearts floating up out of the circle, swaying, then fading
/// ([t] 0..1 is one play).
class _Hearts extends CustomPainter {
  _Hearts({
    required this.count,
    required this.color,
    required this.t,
    required this.circleBottom,
  });

  final int count;
  final Color color;
  final double t;
  final double circleBottom;

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(
      size.width / 2,
      size.height - circleBottom - dateHeroCircle * 0.75,
    );
    final icon = Icons.favorite_rounded;
    for (var i = 0; i < count; i++) {
      // Each its own moment, spread over the play.
      final from = 0.12 + 0.5 * i / count;
      final p = ((t - from) / 0.45).clamp(0.0, 1.0);
      if (p <= 0 || p >= 1) continue;
      final side = i.isEven ? 1 : -1;
      final dx =
          side * (14.0 + 10 * (i % 3)) * p +
          8 * math.sin(p * 2 * math.pi + i);
      final dy = -(70.0 + 12 * (i % 4)) * Curves.easeOut.transform(p);
      final opacity = p < 0.2 ? p / 0.2 : (1 - p) / 0.8;
      final fontSize = 12.0 + 6 * (i % 3) * (0.6 + 0.4 * p);
      final tp = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontSize: fontSize,
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            color: color.withValues(alpha: 0.85 * opacity),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        start + Offset(dx - tp.width / 2, dy - tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(_Hearts old) => old.t != t || old.color != color;
}
