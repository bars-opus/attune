import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/localization/l10n_of.dart';

/// The app's line chart over time (fl_chart): one stepped line in the
/// primary colour with a light fill under it, and an optional dashed target.
/// First and last dates only along the bottom, three values up the side, no
/// touch tooltips: a screen reader hears [semanticLabel] instead.
///
/// It draws in from the left once when it first shows (the AppPieChart sweep,
/// same timing); later changes animate in place. With reduce motion it is
/// there at once. The plot always runs left to right, whatever the language.
class AppLineChart extends StatefulWidget {
  const AppLineChart({
    super.key,
    required this.points,
    required this.semanticLabel,
    this.target,
    this.targetLabel,
    required this.yLabel,
    required this.xLabel,
    this.stepped = true,
    this.height = 160,
  });

  final List<({DateTime at, double y})> points;
  final String semanticLabel;
  final double? target;
  final String? targetLabel;
  final String Function(double) yLabel;
  final String Function(DateTime) xLabel;
  final bool stepped;
  final double height;

  @override
  State<AppLineChart> createState() => _AppLineChartState();
}

class _AppLineChartState extends State<AppLineChart>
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

  double _x(DateTime at) =>
      at.difference(widget.points.first.at).inMinutes / (24 * 60);

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    if (points.length < 2) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scaler = MediaQuery.textScalerOf(context);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final fontSize = labelStyle?.fontSize ?? 11;
    final target = widget.target;

    final maxX = math.max(_x(points.last.at), 0.0001);
    final top = [
      for (final p in points) p.y,
      if (target != null) target,
    ].reduce(math.max);
    final maxY = top <= 0 ? 1.0 : top * 1.1;

    final ySide = top <= 0 ? [0.0] : [0.0, top / 2, top];
    final leftReserve =
        scaler.scale(fontSize) * math.max(3, widget.yLabel(top).length) * 0.62 +
        8;
    final bottomReserve = scaler.scale(fontSize) * 1.5 + 6;

    Widget title(String text) =>
        Text(text, style: labelStyle, maxLines: 1, softWrap: false);

    final data = LineChartData(
      minX: 0,
      maxX: maxX,
      minY: 0,
      maxY: maxY,
      lineTouchData: const LineTouchData(enabled: false),
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(
        show: true,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: leftReserve,
            interval: top <= 0 ? 1 : top / 2,
            getTitlesWidget: (value, meta) {
              final wanted = ySide.any((y) => (y - value).abs() < maxY * 0.001);
              if (!wanted) return const SizedBox.shrink();
              return SideTitleWidget(
                axisSide: meta.axisSide,
                space: 4,
                child: title(widget.yLabel(value)),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: bottomReserve,
            interval: maxX,
            getTitlesWidget: (value, meta) {
              final first = value <= meta.min;
              final last = value >= meta.max;
              if (!first && !last) return const SizedBox.shrink();
              return SideTitleWidget(
                axisSide: meta.axisSide,
                fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                child: title(
                  widget.xLabel(first ? points.first.at : points.last.at),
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
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                style: labelStyle?.copyWith(fontSize: scaler.scale(fontSize)),
                labelResolver: (_) => widget.targetLabel ?? l10nOf(context).core_chartTarget,
              ),
            ),
        ],
      ),
      lineBarsData: [
        LineChartBarData(
          spots: [for (final p in points) FlSpot(_x(p.at), p.y)],
          isStepLineChart: widget.stepped,
          isCurved: false,
          color: scheme.primary,
          barWidth: 2.5,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: scheme.primary.withValues(alpha: 0.12),
          ),
        ),
      ],
    );

    return Semantics(
      label: widget.semanticLabel,
      container: true,
      child: ExcludeSemantics(
        child: SizedBox(
          height: widget.height,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: AnimatedBuilder(
              animation: _c,
              builder:
                  (context, chart) =>
                      _eased.value >= 1
                          ? chart!
                          : ClipRect(
                            clipper: _RevealClipper(_eased.value),
                            child: chart,
                          ),
              child: LineChart(
                data,
                duration:
                    reduceMotionOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The left [fraction] of the box.
class _RevealClipper extends CustomClipper<Rect> {
  const _RevealClipper(this.fraction);
  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_RevealClipper old) => old.fraction != fraction;
}
