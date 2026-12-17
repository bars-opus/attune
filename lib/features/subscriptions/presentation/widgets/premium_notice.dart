import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Where a premium result would be: one calm line and "See plans" (Spec
/// §8). Never an error colour, never a count or a deadline. Used for a
/// server refusal (HTTP 402 / premium_required) and for the reading
/// surfaces (new insights, journal reflections).
class PremiumNotice extends StatelessWidget {
  const PremiumNotice({
    super.key,
    this.message,
    this.need = PremiumNeed.couples,
  });

  /// Overrides the default line.
  final String? message;
  final PremiumNeed need;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadiusTokens.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message ?? AppLocalizations.of(context)!.subscriptions_partOfPlus,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: Spacing.smMd),
          FlowSecondaryButton(
            label: AppLocalizations.of(context)!.subscriptions_seePlans,
            onPressed: () => showPremiumPaywall(context, need),
          ),
        ],
      ),
    );
  }
}
