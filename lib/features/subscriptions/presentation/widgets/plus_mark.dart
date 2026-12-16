import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The small "✦ Plus" mark on a premium entry point (Spec §8). Shows only
/// while subscriptions are on and the person's plan does not cover [need];
/// read aloud as "{feature}, Plus feature". Scales with text.
class PlusMark extends ConsumerWidget {
  const PlusMark({
    super.key,
    required this.feature,
    this.need = PremiumNeed.couples,
  });

  final String feature;
  final PremiumNeed need;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(premiumAccessProvider).shouldMark(need)) {
      return const SizedBox.shrink();
    }
    return PlusChip(
      semanticsLabel: AppLocalizations.of(context)!.subscriptions_plusFeature(feature),
    );
  }
}

/// The mark's look alone, for a caller that already knows it is locked
/// (a card that names itself to screen readers).
class PlusChip extends StatelessWidget {
  const PlusChip({super.key, this.semanticsLabel});

  /// Null when the caller's own label already says it.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSecondaryContainer,
      fontWeight: FontWeight.w600,
    );
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(BorderRadiusTokens.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('✦', style: style),
          const SizedBox(width: Spacing.xs),
          Text(AppLocalizations.of(context)!.subscriptions_plusName, style: style),
        ],
      ),
    );
    final label = semanticsLabel;
    if (label == null) return ExcludeSemantics(child: chip);
    return Semantics(label: label, excludeSemantics: true, child: chip);
  }
}
