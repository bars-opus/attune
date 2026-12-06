// The countdown as a panel (owner 2026-12-06, after the "Active flow"
// agent card): a dark rounded panel with an icon tile, the title with a
// status chip, the date under it, and a row of thin lines — lit for the
// days gone since the countdown was added, dark for the days left — with
// the share gone at the end. It follows the theme: light in light mode,
// the dark panel in dark mode.
import 'dart:math' as math;

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';

/// The panel. [chip] says where it stands ("10 days to go", "Today",
/// "Together now", "1 day ago"); [line] is the date (or "Day 3 of 5").
class PlanningCountdownPanel extends StatelessWidget {
  const PlanningCountdownPanel({
    super.key,
    required this.title,
    required this.chip,
    this.line,
    required this.lit,
    required this.total,
    required this.semanticsLabel,
    this.icon = Icons.hourglass_bottom_rounded,
    this.onTap,
    this.action,
  });

  final String title;
  final String chip;
  /// Under the title when given ("Day 3 of 5"); the date itself sits on
  /// the block's heading line.
  final String? line;
  final int lit;
  final int total;
  final String semanticsLabel;
  final IconData icon;

  /// Tapping anywhere on it: the date choices (the countdown and its date
  /// are one item).
  final VoidCallback? onTap;

  /// Instead of the lines, while there is no date: a row ("Pick a date")
  /// that does what [onTap] does.
  final String? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = _PanelColors.of(context);
    final percent = total == 0 ? 100 : (lit * 100 / total).round();
    // The title at the left end, the days at the right (owner 2026-12-06).
    final heading = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 3,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleMedium?.copyWith(
              color: c.text,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: Spacing.sm),
        // The chip gives way last, cut with an ellipsis if it must.
        Flexible(flex: 2, child: Align(alignment: Alignment.centerRight, widthFactor: 1, child: _Chip(label: chip, colors: c))),
      ],
    );
    final date = line == null ? null : Text(
      line!,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: text.bodySmall?.copyWith(
        color: c.muted,
      ),
    );
    // The lines across the panel's width, the share gone at the end; with
    // no date yet, the pill that picks one.
    final meter = action != null
        // A row, as the app's (owner 2026-12-06).
        ? InfoRowWidget(
          // No icon (owner 2026-12-06).
          leadingWidget: const SizedBox.shrink(),
          avatarRadius: 0,
          iconSize: 0,
          showAvatar: false,
          title: action!,
          titleStyle: text.titleSmall?.copyWith(
            color: c.accent,
            fontWeight: FontWeight.w600,
          ),
          subtitle: '',
          padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
          showDivider: false,
          showTrailingArrow: true,
          onTap: onTap,
        )
        : Row(
      children: [
        Expanded(
          child: PlanningCountdownLinesBar(
            lit: lit,
            total: total,
            color: c.accent,
            unlit: c.unlit,
          ),
        ),
        const SizedBox(width: Spacing.smMd),
        // Counts up with the bars.
        AnimatedRollingCounter(
          count: percent,
          suffix: '%',
          fromZero: true,
          settleAsText: true,
          duration: PlanningCountdownLinesBar.introDuration,
          style: text.labelMedium?.copyWith(
            color: c.muted,
          ),
        ),
      ],
    );

    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticsLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
        key: const ValueKey('countdown-panel-box'),
        padding: const EdgeInsets.all(Spacing.smMd),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(BorderRadiusTokens.lg + 4),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.top, c.bottom],
          ),
          border: Border.all(color: c.border),
        ),
        child: Builder(
          builder: (context) {
            // Large text: the chip goes under the title so the words fit.
            final scaled =
                MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3;
            final words = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children:
                  scaled
                      ? [
                        Text(
                          title,
                          style: text.titleMedium?.copyWith(
                            color: c.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: Spacing.xs),
                        _Chip(label: chip, colors: c),
                        if (date != null) ...[
                          const SizedBox(height: 2),
                          date,
                        ],
                      ]
                      : [
                        heading,
                        if (date != null) ...[
                          const SizedBox(height: 2),
                          date,
                        ],
                      ],
            );
            // Two rows, as the reference: who and where, then the lines.
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _Tile(icon: icon, colors: c),
                    const SizedBox(width: Spacing.smMd),
                    Expanded(child: words),
                  ],
                ),
                const SizedBox(height: Spacing.smMd),
                meter,
              ],
            );
          },
        ),
      ),
      ),
    );
  }
}

/// The lines: one per day, [lit] of [total] days gone in [color], the
/// rest in [unlit]. The bars fill the row: few days, few wide rectangles;
/// more days, more and narrower bars. Past what fits, each line stands for
/// several days.
class PlanningCountdownLinesBar extends StatefulWidget {
  const PlanningCountdownLinesBar({
    super.key,
    required this.lit,
    required this.total,
    required this.color,
    this.unlit,
  });
  final int lit;
  final int total;
  final Color color;

  /// The days left; white on the dark panel when not given.
  final Color? unlit;

  static const height = 26.0;

  /// How long the bars take to come in when the countdown shows.
  static const introDuration = Duration(milliseconds: 1400);

  @override
  State<PlanningCountdownLinesBar> createState() => _PlanningCountdownLinesBarState();
}

/// The motion (owner 2026-12-06): the bars rise left to right, then the
/// days gone light up one after another; a new day lights only the new
/// bar. Reduce motion: everything in place at once.
class _PlanningCountdownLinesBarState extends State<PlanningCountdownLinesBar> with TickerProviderStateMixin {
  static const _minLine = 1.5;
  static const _minGap = 1.5;
  static const _maxGap = 6.0;

  // The first showing: rising (0–0.45), lighting (0.25–1).
  late final AnimationController _intro = AnimationController(vsync: this, duration: PlanningCountdownLinesBar.introDuration);
  // A change of days after that: from the days lit before to now.
  late final AnimationController _step = AnimationController(vsync: this, duration: const Duration(milliseconds: 600), value: 1);
  // A new date (more or fewer days): the bars dip and settle into their
  // new count, left first.
  late final AnimationController _resize = AnimationController(vsync: this, duration: const Duration(milliseconds: 450), value: 1);
  // The share lit before a change, so the lit bars glide from there.
  double _fromShare = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      _intro.value = 1;
    } else {
      _intro.forward();
    }
  }

  @override
  void didUpdateWidget(PlanningCountdownLinesBar old) {
    super.didUpdateWidget(old);
    if (old.lit == widget.lit && old.total == widget.total) return;
    _fromShare = old.total < 1 ? 0 : (old.lit / old.total).clamp(0.0, 1.0);
    if (MediaQuery.of(context).disableAnimations) {
      _step.value = 1;
      _resize.value = 1;
      return;
    }
    _step.forward(from: 0);
    if (old.total != widget.total) _resize.forward(from: 0);
  }

  @override
  void dispose() {
    _intro.dispose();
    _step.dispose();
    _resize.dispose();
    super.dispose();
  }

  /// The bars lit for [lit] of [days], with [shown] bars: lit from the day
  /// it was added towards the day itself.
  static int _on(int lit, int days, int shown) {
    var on = (lit * shown / days).round();
    if (lit > 0 && on == 0) on = 1;
    if (lit < days && on >= shown) on = shown - 1;
    return on.clamp(0, shown);
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    final rest = widget.unlit ?? Colors.white.withValues(alpha: 0.85);
    return SizedBox(
      height: PlanningCountdownLinesBar.height,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final fit = ((w + _minGap) / (_minLine + _minGap)).floor();
          final days = widget.total < 1 ? 1 : widget.total;
          final shown = days < fit ? days : (fit < 1 ? 1 : fit);
          final on = _on(widget.lit, days, shown);
          final from = (_fromShare * shown).clamp(0.0, shown.toDouble());
          // The bars share the whole row (owner 2026-12-06): two days, two
          // wide rectangles; more days, narrower bars, down to a thin line.
          final gap = shown <= 1 ? 0.0 : (w / shown * 0.4).clamp(_minGap, _maxGap);
          final line = ((w - gap * (shown - 1)) / shown).clamp(_minLine, double.infinity);
          // Rounded corners, never a pill: a rectangle when wide.
          final radius = (line / 2).clamp(0.0, 4.0);
          return AnimatedBuilder(
            animation: Listenable.merge([_intro, _step, _resize]),
            builder: (context, _) {
              final v = _intro.value;
              // How many bars are lit right now (fractional: the next one
              // brightening).
              final lighting = Curves.easeInOut.transform(((v - 0.25) / 0.75).clamp(0.0, 1.0));
              final stepped = from + (on - from) * Curves.easeOutCubic.transform(_step.value);
              final litNow = _intro.isCompleted ? stepped : on * lighting;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: shown <= 1 ? MainAxisAlignment.start : MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < shown; i++)
                    Builder(builder: (context) {
                      // Each bar rises in its turn, left first.
                      final start = shown <= 1 ? 0.0 : i / (shown - 1) * 0.2;
                      final intro = Curves.easeOutCubic.transform(((v - start) / 0.25).clamp(0.0, 1.0));
                      // After a new date: a dip to 60% and back, left first.
                      final r = Curves.easeOutCubic.transform(((_resize.value - start) / 0.8).clamp(0.0, 1.0));
                      final rise = math.min(intro, _resize.isCompleted ? 1.0 : 0.6 + 0.4 * r);
                      final glow = (litNow - i).clamp(0.0, 1.0);
                      return Container(
                        key: ValueKey('countdown-line-$i'),
                        width: line,
                        height: PlanningCountdownLinesBar.height * (0.15 + 0.85 * rise),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(radius),
                          color: glow >= 1 ? color : Color.lerp(rest, color, glow),
                          boxShadow: glow > 0
                              ? [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.45 * glow),
                                  blurRadius: line < 4 ? 3 : 6,
                                ),
                              ]
                              : null,
                        ),
                      );
                    }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// The rounded icon tile, as the reference's.
class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.colors});
  final IconData icon;
  final _PanelColors colors;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      color: colors.tileFill,
      border: Border.all(color: colors.tileBorder),
    ),
    child: Icon(icon, size: 20, color: colors.icon),
  );
}

/// The status chip: green words on a faint green, as "Ready".
class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.colors});
  final String label;
  final _PanelColors colors;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(6),
      color: colors.accent.withValues(alpha: 0.12),
      border: Border.all(
        color: colors.accent.withValues(alpha: 0.35),
      ),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: colors.accent,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// The panel's colours by theme: the reference's dark panel in dark mode,
/// a light one (the same parts, dark words, a deeper green) in light mode.
class _PanelColors {
  const _PanelColors({
    required this.top,
    required this.bottom,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.unlit,
    required this.tileFill,
    required this.tileBorder,
    required this.icon,
  });

  final Color top;
  final Color bottom;
  final Color border;
  final Color text;
  final Color muted;
  final Color accent;
  final Color unlit;
  final Color tileFill;
  final Color tileBorder;
  final Color icon;

  static _PanelColors of(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (Theme.of(context).brightness == Brightness.dark) {
      return _PanelColors(
        top: const Color(0xFF2A2B30),
        bottom: const Color(0xFF1E1F23),
        border: Colors.white.withValues(alpha: 0.08),
        text: Colors.white,
        muted: Colors.white.withValues(alpha: 0.6),
        accent: const Color(0xFF5BE38A),
        unlit: Colors.white.withValues(alpha: 0.85),
        tileFill: Colors.white.withValues(alpha: 0.06),
        tileBorder: Colors.white.withValues(alpha: 0.14),
        icon: Colors.white.withValues(alpha: 0.85),
      );
    }
    return _PanelColors(
      top: Colors.white,
      bottom: const Color(0xFFF3F4F6),
      border: scheme.outlineVariant.withValues(alpha: 0.6),
      text: scheme.onSurface,
      muted: scheme.onSurfaceVariant,
      // Deep enough to read as words on white (4.5:1).
      accent: const Color(0xFF16803C),
      unlit: scheme.onSurface.withValues(alpha: 0.14),
      tileFill: scheme.onSurface.withValues(alpha: 0.04),
      tileBorder: scheme.outlineVariant,
      icon: scheme.onSurfaceVariant,
    );
  }
}
