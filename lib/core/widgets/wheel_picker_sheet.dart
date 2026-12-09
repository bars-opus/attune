import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// What [showWheelPickerSheet] asks for.
enum WheelPickerMode { time, date, monthYear, year }

/// An iOS-style wheel in its own sheet, with a title and a Done pill (owner
/// 2026-12-02): the app's one picker for a time, a date, a month and year,
/// or a year alone. Only [minimum] to [maximum] is offered, so nothing out
/// of range can be picked. Done answers the choice; put away, null.
///
/// With [onChanged] the sheet is live (owner 2026-12-02): every turn of the
/// wheel, and the date it opens on, goes straight to [onChanged]; Done (owner
/// 2026-12-08) just puts it away.
Future<DateTime?> showWheelPickerSheet(
  BuildContext context, {
  String title = '',
  required WheelPickerMode mode,
  required DateTime initial,
  required DateTime minimum,
  required DateTime maximum,
  ValueChanged<DateTime>? onChanged,
}) => showModalBottomSheet<DateTime>(
  context: context,
  showDragHandle: true,
  builder:
      (_) => _WheelPickerSheet(
        title: title,
        mode: mode,
        initial: _clamp(initial, minimum, maximum),
        minimum: minimum,
        maximum: maximum,
        onChanged: onChanged,
      ),
);

DateTime _clamp(DateTime d, DateTime min, DateTime max) =>
    d.isBefore(min) ? min : (d.isAfter(max) ? max : d);

class _WheelPickerSheet extends StatefulWidget {
  const _WheelPickerSheet({
    required this.title,
    required this.mode,
    required this.initial,
    required this.minimum,
    required this.maximum,
    this.onChanged,
  });

  final ValueChanged<DateTime>? onChanged;
  final String title;
  final WheelPickerMode mode;
  final DateTime initial;
  final DateTime minimum;
  final DateTime maximum;

  @override
  State<_WheelPickerSheet> createState() => _WheelPickerSheetState();
}

class _WheelPickerSheetState extends State<_WheelPickerSheet> {
  late DateTime _value = widget.initial;

  @override
  void initState() {
    super.initState();
    // Live: the row shows the date the wheel opens on at once.
    final live = widget.onChanged;
    if (live != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => live(_value));
    }
  }

  void _changed(DateTime d) {
    _value = d;
    widget.onChanged?.call(d);
  }

  Widget _wheel(BuildContext context) {
    if (widget.mode == WheelPickerMode.year) {
      final years = [
        for (var y = widget.maximum.year; y >= widget.minimum.year; y--) y,
      ];
      return CupertinoPicker(
        key: const ValueKey('wheel-years'),
        itemExtent: 36,
        scrollController: FixedExtentScrollController(
          initialItem: years.indexOf(_value.year).clamp(0, years.length - 1),
        ),
        onSelectedItemChanged: (i) => _changed(DateTime(years[i])),
        children: [
          for (final y in years)
            Center(child: Text(MyDateFormat.toYear(DateTime(y)))),
        ],
      );
    }
    return CupertinoDatePicker(
      mode: switch (widget.mode) {
        WheelPickerMode.time => CupertinoDatePickerMode.time,
        WheelPickerMode.monthYear => CupertinoDatePickerMode.monthYear,
        _ => CupertinoDatePickerMode.date,
      },
      initialDateTime: widget.initial,
      minimumDate: widget.minimum,
      maximumDate: widget.maximum,
      minimumYear: widget.minimum.year,
      maximumYear: widget.maximum.year,
      use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      onDateTimeChanged: _changed,
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Live or not, a Done pill (owner 2026-12-08: every date wheel has
        // one). Live, the wheel has already saved as it turned.
        BottomSheetHeader(
          title: widget.title,
          onPressed: () => Navigator.of(context).pop(_value),
        ),
        SizedBox(
          height: 216,
          // The wheel keeps its own size: Flutter's overflows a phone at 2.0.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: _wheel(context),
          ),
        ),
        const SizedBox(height: Spacing.md),
      ],
    ),
  );
}
