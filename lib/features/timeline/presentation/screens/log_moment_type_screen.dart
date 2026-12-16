// lib/features/timeline/presentation/screens/log_moment_type_screen.dart

import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';

class LogMomentTypeScreen extends StatelessWidget {
  const LogMomentTypeScreen({super.key, this.initialDate});

  /// The calendar day it's being logged on, if any.
  final DateTime? initialDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: colorScheme.neutral,
      appBar: CircleAppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: ListView(
          children: [
            // Text(
            //   'What kind of moment is this?',
            //   style: textTheme.headlineSmall,
            // ),
            SemanticContainerWidget(
              content:
                  AppLocalizations.of(context)!.timeline_typeScreenNote,
              icon: Icons.auto_awesome_outlined,
              isSkeleton: true,
              title: AppLocalizations.of(context)!.timeline_logAMoment,
              backgroundColor: colorScheme.primary.withOpacity(0.1),
              borderColor: colorScheme.primary,
              iconColor: colorScheme.primary,
              textTheme: textTheme,
            ),
            Gap(Spacing.lg.h),
            // ListView(
            // shrinkWrap: true,
            // crossAxisCount: 2,
            // mainAxisSpacing: Spacing.md.h,
            // crossAxisSpacing: Spacing.md.w,
            // childAspectRatio: 1.2,
            // children: [
            _buildTypeCard(
              context,
              type: 'milestone',
              icon: Icons.emoji_events_outlined,
              label: AppLocalizations.of(context)!.timeline_typeMilestone,
              color: Theme.of(context).colorScheme.primary,
            ),
            _buildTypeCard(
              context,
              type: 'highlight',
              icon: Icons.favorite_outline,
              label: AppLocalizations.of(context)!.timeline_typeHighlight,
              color: Colors.amber,
            ),
            _buildTypeCard(
              context,
              type: 'conflict',
              icon: Icons.flash_on_outlined,
              label: AppLocalizations.of(context)!.timeline_typeConflict,
              color: Colors.red,
            ),
            _buildTypeCard(
              context,
              type: 'first',
              icon: Icons.star_outline,
              label: AppLocalizations.of(context)!.timeline_typeFirst,
              color: Colors.purple,
            ),
            _buildTypeCard(
              context,
              type: 'anniversary',
              icon: Icons.cake_outlined,
              label: AppLocalizations.of(context)!.timeline_typeAnniversary,
              color: Colors.pink,
              //   ),
              // ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeCard(
    BuildContext context, {
    required String type,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return CardInkWell(
      elevation: 0,
      color: color.withOpacity(.3),
      onTap: () => _openDetails(context, type),
      child: InfoRowWidget(
        title: label,
        subtitle: '',
        backgroundColor: colorScheme.background,
        iconColor: color,

        // titleFontColor: colorScheme.background,
        icon: icon,
        showAvatar: true,
        showDivider: false,
        showTrailingArrow: true,

        onTap: () => _openDetails(context, type),
      ),
    );
  }

  /// Opens the details for [type]; once the moment is saved, this screen
  /// closes too, handing `true` back to whoever opened it, so the user
  /// lands where they started rather than back on this picker.
  Future<void> _openDetails(BuildContext context, String type) async {
    final saved = await context.pushNamed<bool>(
      'logMomentDetails',
      extra: (
        eventType: type,
        editEventId: null,
        initialData: initialDate == null ? null : {'occurred_at': initialDate},
      ),
    );
    if (saved == true && context.mounted) context.pop(true);
  }
}
