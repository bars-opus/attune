import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:flutter/material.dart';

/// Loading placeholders shaped like Planning's real rows, so the list
/// fills in where it will appear instead of replacing a spinner.

/// The shared skeleton bar and row lines (lib/core/widgets/schimmer_skeleton.dart).
Widget _bar(double widthFactor, double barHeight, double lineHeight) =>
    SchimmerSkeletonBar(
      widthFactor: widthFactor,
      barHeight: barHeight,
      lineHeight: lineHeight,
    );

Widget _lines(double title, double subtitle) =>
    SchimmerSkeletonRowLines(title: title, subtitle: subtitle);

/// Announces the wait once, and hides the grey shapes from screen readers.
Widget _loading(String label, Widget child) =>
    Semantics(label: label, child: ExcludeSemantics(child: child));

/// A category's plans (or notes): date-section titles over cards of rows,
/// each a title and a date line.
class PlanningEntriesSkeleton extends StatelessWidget {
  const PlanningEntriesSkeleton({super.key, this.label});

  /// What screen readers hear, e.g. "Loading notes"; "Loading plans" when null.
  final String? label;

  static const _sections = [
    [0.6, 0.45, 0.7],
    [0.5, 0.65, 0.4, 0.55],
  ];

  @override
  Widget build(BuildContext context) => _loading(
    label ?? AppLocalizations.of(context)!.planning_skeletonLoadingPlans,
    ListView(
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final rows in _sections) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.lg,
              Spacing.md,
              Spacing.lg,
              0,
            ),
            child: _bar(0.22, 12, 20),
          ),
          Padding(
            padding: Spacing.allMd,
            child: PlanningRowsCardSkeleton(rows: rows),
          ),
        ],
      ],
    ),
  );
}

/// One card of skeleton rows (a title and a line each, divided as the real
/// rows are): the card [PlanningEntriesSkeleton] repeats, and on its own
/// wherever a card list loads (the new-category ideas). With [label] it
/// announces the wait itself.
class PlanningRowsCardSkeleton extends StatelessWidget {
  const PlanningRowsCardSkeleton({
    super.key,
    this.rows = const [0.6, 0.45, 0.7],
    this.label,
  });

  /// Each row's title width, as a share of the row.
  final List<double> rows;

  /// What screen readers hear; null when the parent already says it.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final card = CardInkWell(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: Spacing.xs,
              ),
              // The real row draws its divider under the text.
              child: Column(
                children: [
                  _lines(rows[i], 0.3),
                  if (i < rows.length - 1) const AppDivider(),
                ],
              ),
            ),
        ],
      ),
    );
    final label = this.label;
    return label == null ? card : _loading(label, card);
  }
}
