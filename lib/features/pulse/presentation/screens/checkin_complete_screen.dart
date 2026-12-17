import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';

class CheckinCompleteScreen extends StatelessWidget {
  const CheckinCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: CircleAppBar(title: Text(loc.pulse_checkinCompleteTitle)),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(Spacing.lg.w),
          child: Center(
            child: SemanticContainerWidget(
              title: loc.pulse_checkinSavedTitle,
              content: loc.pulse_checkinSavedBody,
              icon: Icons.favorite,
              backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
              borderColor: colorScheme.primary,
              iconColor: colorScheme.primary,
              textTheme: textTheme,
              child: Padding(
                padding: EdgeInsets.only(top: Spacing.md.h),
                child: AppButton(
                  label: loc.pulse_backToChat,
                  onPressed: () => context.go(RouteNames.home),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
