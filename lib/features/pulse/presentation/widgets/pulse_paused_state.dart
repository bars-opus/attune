// lib/features/pulse/presentation/widgets/pulse_paused_state.dart
import 'package:attune/core/utils/exports/export_screens.dart';

/// Pulse while the relationship is paused (F5 (5)): nothing is computed or
/// shown — no score, no check-in, no refresh.
class PulsePausedState extends StatelessWidget {
  const PulsePausedState({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.all(Spacing.lg.w),
      child: EmptyStateWidget(
        icon: Icons.pause_circle_outline,
        title: loc.pulse_pausedTitle,
        subtitle: loc.pulse_pausedBody,
      ),
    );
  }
}
