// lib/features/pulse/presentation/widgets/your_week_card.dart
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/pulse/data/models/your_week.dart';
import 'package:attune/features/pulse/providers/pulse_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The self-facing half of Pulse (Spec 1a; SOUL §9): my private Emotional
/// safety and my own check-in answers. Rendered from auth.uid()-only data;
/// the partner has their own.
class YourWeekCard extends ConsumerWidget {
  const YourWeekCard({super.key});

  static const _rows = <(String, int? Function(WeeklyCheckinAnswers))>[
    ('communication', _communication),
    ('connection', _connection),
    ('conflict_health', _conflictHealth),
    ('alignment', _alignment),
    ('safety', _safety),
  ];

  static String _rowLabel(AppLocalizations loc, String key) => switch (key) {
    'communication' => loc.pulse_dimCommunication,
    'connection' => loc.pulse_dimConnection,
    'conflict_health' => loc.pulse_conflictHealthTitle,
    'alignment' => loc.pulse_dimAlignment,
    _ => loc.pulse_yourWeekSafetyAnswer,
  };

  static int? _communication(WeeklyCheckinAnswers a) => a.communication;
  static int? _connection(WeeklyCheckinAnswers a) => a.connection;
  static int? _conflictHealth(WeeklyCheckinAnswers a) =>
      a.conflictHealthNA ? null : a.conflictHealth;
  static int? _alignment(WeeklyCheckinAnswers a) => a.alignment;
  static int? _safety(WeeklyCheckinAnswers a) => a.safety;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final weekAsync = ref.watch(yourWeekProvider);

    return weekAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (week) {
        final checkin = week.checkin;
        return CardInkWell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.pulse_yourWeekTitle,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Gap(Spacing.xs.h),
              Text(
                loc.pulse_yourWeekPrivate,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Gap(Spacing.md.h),
              if (checkin == null)
                Text(loc.pulse_yourWeekNone, style: textTheme.bodyMedium)
              else ...[
                Row(
                  children: [
                    Text(loc.pulse_dimEmotionalSafety, style: textTheme.bodyMedium),
                    const Spacer(),
                    Text(
                      week.emotionalSafety?.toString() ?? '—',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Gap(Spacing.xs.h),
                Text(
                  loc.pulse_yourWeekSafetyNote,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Gap(Spacing.md.h),
                Text(
                  loc.pulse_yourAnswers,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Gap(Spacing.xs.h),
                for (final (label, read) in _rows)
                  Padding(
                    padding: EdgeInsets.only(bottom: Spacing.xs.h),
                    child: Row(
                      children: [
                        Text(_rowLabel(loc, label), style: textTheme.bodyMedium),
                        const Spacer(),
                        Text(switch (read(checkin)) {
                          null => loc.pulse_yourWeekNotThisWeek,
                          final v => '$v/10',
                        }, style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}
