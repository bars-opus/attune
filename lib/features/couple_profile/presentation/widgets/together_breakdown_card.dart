// Their time together, broken down (owner 2026-12-08): days, then hours,
// then minutes, then seconds, each on its own row in the white sheet at
// the foot of Our time together, counted from the start of the day they
// got together. The numbers tick live.
//
// Rows: a coloured circle with a white icon, a small grey label and the
// figure large in the row's colour (a wallet's rate rows; owner's
// reference). Rows will open things later.
import 'dart:async';

import 'package:attune/app/theme/app_colors.dart';
import 'package:attune/features/couple_profile/domain/together_time.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

/// Days, hours, minutes and seconds from the start of [since]'s day to
/// [now]; none below 0. Days are calendar days, as the count elsewhere.
({int days, int hours, int minutes, int seconds}) togetherBreakdown(
  DateTime since,
  DateTime now,
) {
  var elapsed = now.difference(DateTime(since.year, since.month, since.day));
  if (elapsed.isNegative) elapsed = Duration.zero;
  return (
    days: daysTogetherCount(since, now),
    hours: elapsed.inHours,
    minutes: elapsed.inMinutes,
    seconds: elapsed.inSeconds,
  );
}

/// The sheet's ink on the white sheet; in dark mode the divider comes from
/// the theme (owner 2026-12-17). The grey label reads on both.
const Color _label = Color(0xFF8A8A8E);
const Color _divider = Color(0xFFEDEDED);

class TogetherBreakdownCard extends StatefulWidget {
  const TogetherBreakdownCard({super.key, required this.since, this.now});

  final DateTime since;

  /// A fixed moment (tests): shown still. Otherwise the clock, every second.
  final DateTime? now;

  @override
  State<TogetherBreakdownCard> createState() => _TogetherBreakdownCardState();
}

class _TogetherBreakdownCardState extends State<TogetherBreakdownCard> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    if (widget.now == null) {
      _tick = Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() {}),
      );
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = togetherBreakdown(widget.since, widget.now ?? DateTime.now());
    final loc = AppLocalizations.of(context)!;
    final rows = [
      (
        'days',
        loc.coupleProfile_unitDays,
        b.days,
        LightColors.luxury,
        Icons.wb_sunny_rounded,
        loc.coupleProfile_semanticsDays(b.days),
      ),
      (
        'hours',
        loc.coupleProfile_unitHours,
        b.hours,
        LightColors.primary,
        Icons.schedule_rounded,
        loc.coupleProfile_semanticsHours(b.hours),
      ),
      (
        'minutes',
        loc.coupleProfile_unitMinutes,
        b.minutes,
        LightColors.info,
        Icons.timer_rounded,
        loc.coupleProfile_semanticsMinutes(b.minutes),
      ),
      (
        'seconds',
        loc.coupleProfile_unitSeconds,
        b.seconds,
        LightColors.warning,
        Icons.hourglass_bottom_rounded,
        loc.coupleProfile_semanticsSeconds(b.seconds),
      ),
    ];
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0)
            Divider(
              height: 1,
              thickness: 1,
              color:
                  Theme.of(context).brightness == Brightness.dark
                      ? Theme.of(context).colorScheme.outlineVariant
                      : _divider,
            ),
          _Row(
            key: ValueKey('together-breakdown-${rows[i].$1}'),
            label: rows[i].$2,
            value: rows[i].$3,
            color: rows[i].$4,
            icon: rows[i].$5,
            semanticsLabel: rows[i].$6,
          ),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.semanticsLabel,
  });

  final String semanticsLabel;
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final figure = NumberFormat.decimalPattern().format(value);
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: text.bodyMedium?.copyWith(color: _label)),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      figure,
                      style: text.headlineSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
