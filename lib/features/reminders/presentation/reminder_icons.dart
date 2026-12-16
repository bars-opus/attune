import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart'
    show planningCategoryFill;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Every icon on a reminder's row fits its occasion: the coloured circle
/// shows it filled, the end of the row shows it in outline (owner
/// 2026-12-08, as the plan icons beside them are filled).

/// The occasion in the coloured circle.
IconData reminderCircleIcon(String? type) => switch (type) {
  'birthday' => Icons.cake,
  'anniversary' => Icons.celebration,
  'checkin' => Icons.forum,
  'ai_generated' => Icons.auto_awesome,
  _ => Icons.notifications_rounded,
};

/// The occasion at the end of the row (drawn in outline by
/// [ReminderOccasionIcon]: the two glasses, the cake with its candles).
IconData reminderOccasionIcon(String? type) => switch (type) {
  'birthday' => FontAwesomeIcons.cakeCandles,
  'anniversary' => FontAwesomeIcons.champagneGlasses,
  'checkin' => FontAwesomeIcons.comments,
  'ai_generated' => FontAwesomeIcons.wandMagicSparkles,
  _ => FontAwesomeIcons.bell,
};

/// Each occasion's own colour, exactly as bright as Planning's category
/// icons in light and dark (planningCategoryFill): birthdays pink,
/// anniversaries gold, check-ins blue, suggestions purple, anything else
/// neutral.
Color reminderOccasionColor(String? type, BuildContext context) =>
    switch (type) {
      'birthday' => planningCategoryFill(context, 'pink'),
      'anniversary' => planningCategoryFill(context, 'amber'),
      'checkin' => planningCategoryFill(context, 'blue'),
      'ai_generated' => planningCategoryFill(context, 'purple'),
      _ => Theme.of(context).colorScheme.onSurfaceVariant,
    };

/// The occasion in words, for screen readers.
/// [l] is the language to say it in; English when a caller has none yet.
String reminderOccasionLabel(String? type, [AppLocalizations? l]) {
  final loc = l ?? lookupAppLocalizations(const Locale('en'));
  return switch (type) {
    'birthday' => loc.reminders_occasionBirthday,
    'anniversary' => loc.reminders_occasionAnniversary,
    'checkin' => loc.reminders_occasionCheckIn,
    'ai_generated' => loc.reminders_occasionSuggested,
    _ => loc.reminders_occasionReminder,
  };
}

/// The occasion icon as a row's trailing widget, in outline: the glyph's
/// edge traced in the occasion's colour, its inside left open (Font
/// Awesome's free set has no outline cake or glasses, so the solid one is
/// traced, keeping its shape).
class ReminderOccasionIcon extends StatelessWidget {
  const ReminderOccasionIcon({super.key, required this.type});
  final String? type;

  static const double size = 20;

  @override
  Widget build(BuildContext context) {
    final icon = reminderOccasionIcon(type);
    return Semantics(
      label: reminderOccasionLabel(type, AppLocalizations.of(context)),
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Text(
              String.fromCharCode(icon.codePoint),
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                inherit: false,
                fontFamily: icon.fontFamily,
                package: icon.fontPackage,
                fontFamilyFallback: icon.fontFamilyFallback,
                fontSize: size,
                height: 1,
                foreground:
                    Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 1.4
                      ..strokeJoin = StrokeJoin.round
                      ..color = reminderOccasionColor(type, context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
