// How long they've been together, in About us's own words (owner
// 2026-12-02): the span large ("4 years, 5 months, 12 days"), a warm line
// for how long (none while celebrations are paused), then how long until
// the next anniversary. The same block under "When did you two get
// together?" and on Our time together (owner 2026-12-08: exact wording and
// format on both).
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/couple_profile/presentation/about_us_copy.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TimeTogetherSummary extends ConsumerWidget {
  const TimeTogetherSummary({
    super.key,
    required this.since,
    required this.today,
  });

  /// The day they got together.
  final DateTime since;

  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            timeTogetherText(loc, since, today),
            key: const ValueKey('about-us-since-span'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (!ref.watch(isQuietProvider)) ...[
          const SizedBox(height: Spacing.xs),
          Text(
            timeTogetherCheer(loc, since, today),
            key: const ValueKey('about-us-since-cheer'),
            textAlign: TextAlign.center,
            // A size down (owner 2026-12-02).
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: Spacing.sm),
        Text(
          anniversaryCountdownText(loc, since, today),
          key: const ValueKey('about-us-since-countdown'),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
