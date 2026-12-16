// The kinds of day, as tiles (owner 2026-12-08): each its icon in its own
// colour over its name; the chosen one washed faintly in its colour and
// ticked. One widget for both places, so they always match: the New
// plan sheet's "What are you celebrating?" and the event cover's "Change".
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/planning_event_type.dart';
import '../planning_ui.dart';

class PlanningEventTypeGrid extends ConsumerWidget {
  const PlanningEventTypeGrid({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PlanningEventType? selected;
  final ValueChanged<PlanningEventType> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Four across; two with large text or on a narrow screen.
    final big = MediaQuery.textScalerOf(context).scale(10) / 10 > 1.3;
    return LayoutBuilder(
      builder: (context, box) {
        final across = big || box.maxWidth < 320 ? 2 : 4;
        final width = (box.maxWidth - Spacing.sm * (across - 1)) / across;
        return Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            for (final t in PlanningEventType.values)
              SizedBox(
                width: width,
                child: _Tile(
                  type: t,
                  selected: t == selected,
                  // A picker click as it's chosen (owner 2026-12-08).
                  onTap: () {
                    ref.read(hapticsProvider).selection();
                    onSelected(t);
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final PlanningEventType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = planningTone(context, type.color);
    return Semantics(
      button: true,
      selected: selected,
      label: type.label(AppLocalizations.of(context)!),
      excludeSemantics: true,
      child: Material(
        key: ValueKey('event-type-${type.key}'),
        // The chosen one: a faint wash of its icon's colour, no outline
        // (owner 2026-12-08).
        color:
            selected
                ? Color.alphaBlend(
                  tone.container.withValues(alpha: 0.45),
                  scheme.surface,
                )
                : scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadiusTokens.mdAll,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.xs,
              vertical: Spacing.smMd,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: tone.container,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(type.icon, size: 22, color: tone.onContainer),
                    ),
                    if (selected)
                      PositionedDirectional(
                        end: -4,
                        bottom: -2,
                        child: Container(
                          decoration: BoxDecoration(
                            color: tone.onContainer,
                            shape: BoxShape.circle,
                            border: Border.all(color: scheme.surface, width: 2),
                          ),
                          padding: const EdgeInsets.all(1),
                          child: Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: scheme.surface,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Spacing.xs),
                Text(
                  type.label(AppLocalizations.of(context)!),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
