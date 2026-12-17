import 'package:attune/core/utils/exports/export_screens.dart';

class CheckinBanner extends StatelessWidget {
  const CheckinBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final loc = AppLocalizations.of(context)!;

    return SemanticContainerWidget(
      title: loc.pulse_weeklyCheckin,
      content: loc.pulse_bannerBody,
      icon: Icons.schedule,
      backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
      borderColor: colorScheme.primary,
      iconColor: colorScheme.primary,
      textTheme: textTheme,
      child: Padding(
        padding: EdgeInsets.only(top: Spacing.md.h),
        child: AppButton(
          label: loc.pulse_openCheckin,
          onPressed: () {
            context.pushNamed('weeklyCheckin');
          },
        ),
      ),
    );
  }
}
