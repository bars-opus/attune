import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// The app's bar chart (fl_chart): one bar per label in the primary colour,
/// an optional dashed target. A zero is a thin quiet stub, an empty slot and
/// never a "miss" (no red). Labels are spaced by their measured width at the
/// current text size, the newest always named, so they never overprint. No touch
/// tooltips: a screen reader hears [semanticLabel].
///
/// The bars grow in once when it first shows (AppPieChart's timing); later
/// changes animate in place. With reduce motion it is there at once. The plot
/// always runs left to right.
class AppBarChart extends StatefulWidget {
  const AppBarChart({
    super.key,
    required this.bars,
    required this.semanticLabel,
    this.target,
    this.height = 140,
  });

  final List<({String label, double value})> bars;
  final String semanticLabel;
  final double? target;
  final double height;

  @override
  State<AppBarChart> createState() => _AppBarChartState();
}

class _AppBarChartState extends State<AppBarChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final CurvedAnimation _eased = CurvedAnimation(
    parent: _c,
    curve: const Cubic(0.05, 0.7, 0.1, 1.0),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotionOf(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bars = widget.bars;
    if (bars.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scaler = MediaQuery.textScalerOf(context);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final fontSize = labelStyle?.fontSize ?? 11;
    final target = widget.target;
    final top = [
      for (final b in bars) b.value,
      if (target != null) target,
      1.0,
    ].reduce(math.max);
    final maxY = top * 1.1;
    final stub = maxY * 0.03;
    final reduce = reduceMotionOf(context);

    return Semantics(
      label: widget.semanticLabel,
      container: true,
      child: ExcludeSemantics(
        child: SizedBox(
          height: widget.height,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: LayoutBuilder(
              builder: (context, box) {
                final width = math.max(
                  2.0,
                  math.min(18.0, box.maxWidth / bars.length * 0.55),
                );
                // Every nth label, n from the widest label at this text
                // size against one bar's slot (fl_chart spaces bars evenly).
                var widest = 0.0;
                for (final b in bars) {
                  final tp = TextPainter(
                    text: TextSpan(text: b.label, style: labelStyle),
                    textDirection: TextDirection.ltr,
                    textScaler: scaler,
                    maxLines: 1,
                  )..layout();
                  widest = math.max(widest, tp.width);
                  tp.dispose();
                }
                final slot = box.maxWidth / bars.length;
                final every = math.max(1, ((widest + 8) / slot).ceil());
                return AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) {
                    final grown = _eased.value;
                    return BarChart(
                      BarChartData(
                        minY: 0,
                        maxY: maxY,
                        alignment: BarChartAlignment.spaceAround,
                        barTouchData: BarTouchData(enabled: false),
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(
                          show: true,
                          border: Border(
                            bottom: BorderSide(color: scheme.outlineVariant),
                          ),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(),
                          rightTitles: const AxisTitles(),
                          leftTitles: const AxisTitles(),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: scaler.scale(fontSize) * 1.5 + 6,
                              getTitlesWidget: (value, meta) {
                                final i = value.toInt();
                                if (i < 0 || i >= bars.length) {
                                  return const SizedBox.shrink();
                                }
                                // Every other from the right, so the newest is
                                // always named.
                                if ((bars.length - 1 - i) % every != 0) {
                                  return const SizedBox.shrink();
                                }
                                return SideTitleWidget(
                                  axisSide: meta.axisSide,
                                  space: 4,
                                  child: Text(
                                    bars[i].label,
                                    style: labelStyle,
                                    maxLines: 1,
                                    softWrap: false,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        extraLinesData: ExtraLinesData(
                          horizontalLines: [
                            if (target != null)
                              HorizontalLine(
                                y: target,
                                color: scheme.outline,
                                strokeWidth: 1,
                                dashArray: const [6, 4],
                              ),
                          ],
                        ),
                        barGroups: [
                          for (var i = 0; i < bars.length; i++)
                            BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY:
                                      (bars[i].value > 0
                                          ? bars[i].value
                                          : stub) *
                                      grown,
                                  color:
                                      bars[i].value > 0
                                          ? scheme.primary
                                          : scheme.surfaceContainerHighest,
                                  width: width,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(width / 3),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      // The grow-in drives itself; afterwards changes glide.
                      swapAnimationDuration:
                          reduce || grown < 1
                              ? Duration.zero
                              : const Duration(milliseconds: 400),
                      swapAnimationCurve: Curves.easeOutCubic,
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
