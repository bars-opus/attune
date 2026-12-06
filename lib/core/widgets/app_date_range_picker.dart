import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The app's one date range picker: Flutter's calendar range picker with its
/// Done as the round white pill every other Done is (owner 2026-12-06; see
/// PillTextButton). Use this, never `showDateRangePicker` directly.
Future<DateTimeRange?> showAppDateRangePicker({
  required BuildContext context,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTimeRange? initialDateRange,
  String? helpText,
}) {
  return showDateRangePicker(
    context: context,
    firstDate: firstDate,
    lastDate: lastDate,
    initialDateRange: initialDateRange,
    helpText: helpText,
    saveText: 'Done',
    builder:
        (context, child) =>
            Theme(data: _pillDoneTheme(Theme.of(context)), child: child!),
  );
}

/// The calendar's Done takes its shape from the text button theme; the
/// typed-dates mode's Cancel and OK keep the plain look through the date
/// picker theme's own button styles.
ThemeData _pillDoneTheme(ThemeData base) {
  final scheme = base.colorScheme;
  final plain = TextButton.styleFrom(
    backgroundColor: Colors.transparent,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(BorderRadiusTokens.full)),
    ),
  );
  return base.copyWith(
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        disabledBackgroundColor: scheme.surface,
        // The round back button's soft shadow.
        elevation: 2,
        shadowColor: base.shadowColor.withValues(alpha: 0.3),
        shape: const StadiumBorder(),
        minimumSize: const Size(44, 44),
        padding: EdgeInsets.symmetric(horizontal: Spacing.md.w),
        textStyle: base.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    datePickerTheme: base.datePickerTheme.copyWith(
      cancelButtonStyle: plain,
      confirmButtonStyle: plain,
    ),
  );
}
