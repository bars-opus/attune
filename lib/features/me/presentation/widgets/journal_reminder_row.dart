import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/notifications/services/push_permission_policy.dart';
import 'package:attune/core/notifications/presentation/widgets/push_ask_row.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart';
import 'package:attune/features/me/data/journal_reminder_service.dart';
import 'package:attune/features/me/presentation/widgets/your_space_section.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart';
import 'package:attune/features/settings/models/settings_config.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/wheel_picker_sheet.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

String _clock(TimeOfDay time) =>
    MyDateFormat.toTime(DateTime(2000, 1, 1, time.hour, time.minute));

String _days(AppLocalizations loc, int isoWeekday) => switch (isoWeekday) {
  1 => loc.flow_weekdaysMon,
  2 => loc.flow_weekdaysTue,
  3 => loc.flow_weekdaysWed,
  4 => loc.flow_weekdaysThu,
  5 => loc.flow_weekdaysFri,
  6 => loc.flow_weekdaysSat,
  _ => loc.flow_weekdaysSun,
};

String _short(AppLocalizations loc, int isoWeekday) => switch (isoWeekday) {
  1 => loc.flow_weekdayMon,
  2 => loc.flow_weekdayTue,
  3 => loc.flow_weekdayWed,
  4 => loc.flow_weekdayThu,
  5 => loc.flow_weekdayFri,
  6 => loc.flow_weekdaySat,
  _ => loc.flow_weekdaySun,
};

/// The days in words: "Mondays" for one; "Every day", "Weekdays" or
/// "Weekends" when they are; else "Mon, Wed, Fri".
String reminderDays(AppLocalizations loc, List<int> days) {
  final sorted = [...{...days}]..sort();
  if (sorted.length == 1) return _days(loc, sorted.first);
  if (sorted.length == 7) return loc.flow_reminderEveryDay;
  if (sorted.join() == '12345') return loc.flow_reminderWeekdaysAll;
  if (sorted.join() == '67') return loc.flow_reminderWeekends;
  return [for (final d in sorted) _short(loc, d)].join(', ');
}

/// "Off" or "Mondays at 08:00 PM" (Spec 1 §3.10 J3; MyDateFormat.toTime);
/// several days since owner 2026-12-02.
String reminderSummary(AppLocalizations loc, JournalReminder reminder) {
  final time = reminder.time;
  if (!reminder.enabled || reminder.isoWeekdays.isEmpty || time == null) {
    return loc.flow_reminderOff;
  }
  return loc.flow_reminderWhen(
    reminderDays(loc, reminder.isoWeekdays),
    _clock(time),
  );
}

/// J3's row in Your space. An unreadable reminder shows no summary and is
/// read again when the app comes back (B7 review I-1).
class JournalReminderRow extends ConsumerStatefulWidget {
  const JournalReminderRow({super.key, this.divider = false});

  /// A line under it, when another row follows in its card.
  final bool divider;

  @override
  ConsumerState<JournalReminderRow> createState() => _JournalReminderRowState();
}

class _JournalReminderRowState extends ConsumerState<JournalReminderRow>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        ref.read(journalReminderProvider).hasError) {
      ref.invalidate(journalReminderProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final reminder = knownReminder(ref.watch(journalReminderProvider));
    return SpaceRow(
      title: loc.flow_reminderTitle,
      subtitle: reminder == null ? '' : reminderSummary(loc, reminder),
      icon: Icons.alarm_outlined,
      tone: 'amber',
      divider: widget.divider,
      onTap: () => showJournalReminderSheet(context),
    );
  }
}

/// Settings -> Notifications -> "Remind me to write" (W3 plan P-22): the
/// same sheet, from anywhere, so the reminder can always be turned off.
SettingsConfig? journalReminderSetting(BuildContext context, WidgetRef ref) {
  if (!ref.watch(flowPathsV2Provider)) return null;
  final loc = AppLocalizations.of(context)!;
  final reminder = knownReminder(ref.watch(journalReminderProvider));
  return SettingsConfig(
    id: 'journal_reminder',
    title: loc.flow_reminderTitle,
    subtitle: reminder == null ? '' : reminderSummary(loc, reminder),
    icon: Icons.alarm_outlined,
    type: SettingsItemType.navigation,
    onTap: () => showJournalReminderSheet(context),
    iconColor: Colors.orange,
  );
}

Future<void> showJournalReminderSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      // As tall as what it shows, never full (owner 2026-12-02); it
      // scrolls only when it can't fit (large text).
      builder: (_) => const JournalReminderSheet(),
    );

/// J3's sheet: "When should we remind you?" (redesigned owner 2026-12-02):
/// a switch, any days of the week, a time chosen on a wheel that only offers
/// 08:00 to 21:59, then Save. The contextual notification ask while
/// notifications are off.
class JournalReminderSheet extends ConsumerStatefulWidget {
  const JournalReminderSheet({super.key});

  @override
  ConsumerState<JournalReminderSheet> createState() =>
      _JournalReminderSheetState();
}

class _JournalReminderSheetState extends ConsumerState<JournalReminderSheet> {
  bool? _enabled;
  Set<int>? _days;
  TimeOfDay? _time;
  bool _busy = false;
  String? _error;

  static const _defaultTime = TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    // B7 review I-1: an unreadable reminder is read again as the sheet opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(journalReminderProvider).hasError) {
        ref.invalidate(journalReminderProvider);
      }
    });
  }

  /// B7 review I-1: while the reminder is unknown, nothing can save over it.
  List<Widget> _unknown(AppLocalizations loc, {required bool reading}) => [
    const SizedBox(height: Spacing.md),
    if (reading)
      // The app's skeleton (owner 2026-12-02).
      SchimmerSkeletonLines(semanticsLabel: loc.flow_reminderSheetTitle)
    else ...[
      FlowErrorLine(text: loc.flow_reminderReadFailed, liveRegion: true),
      const SizedBox(height: Spacing.md),
      FlowSecondaryButton(
        label: loc.flow_tryAgain,
        onPressed: () => ref.invalidate(journalReminderProvider),
      ),
    ],
  ];

  void _fail(String message) {
    setState(() => _error = message);
    SemanticsService.announce(message, Directionality.of(context));
  }

  String _quietHoursMessage(AppLocalizations loc) =>
      loc.flow_reminderQuietHours(_first, _last);

  // Ruling M-2: the first and last minutes allowed (22:00 itself is not).
  String get _first => _clock(const TimeOfDay(hour: 8, minute: 0));
  String get _last => _clock(const TimeOfDay(hour: 21, minute: 59));

  /// A change came in while one was saving: saved after it, so the last
  /// tap always lands.
  bool _again = false;

  /// What the sheet shows now: the saved reminder with this sheet's changes.
  (bool, List<int>, TimeOfDay) _shown() {
    final saved = knownReminder(ref.read(journalReminderProvider)) ??
        JournalReminder.off;
    final startDays =
        saved.isoWeekdays.isEmpty ? const [1] : saved.isoWeekdays;
    final days = [...(_days ?? {...startDays})]..sort();
    return (_enabled ?? saved.enabled, days, _time ?? saved.time ?? _defaultTime);
  }

  void _pickDay(VoidCallback change) {
    setState(change);
    _commit();
  }

  /// No Save button (owner 2026-12-02): the switch, a day or the time saves
  /// as it changes. On with no day: said, and nothing saved until one is.
  Future<void> _commit() async {
    if (_busy) {
      _again = true;
      return;
    }
    final (enabled, days, time) = _shown();
    if (enabled && days.isEmpty) return;
    final loc = AppLocalizations.of(context)!;
    if (enabled && !reminderTimeAllowed(time)) {
      _fail(_quietHoursMessage(loc));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(journalReminderProvider.notifier)
          .save(
            JournalReminder(
              enabled: enabled,
              // Off with no day: the saved days stay as they are.
              isoWeekdays: days,
              time: time,
            ),
          );
    } on ReminderRefused catch (refused) {
      if (mounted) {
        _fail(
          refused.reason == ReminderRefusal.quietHours
              ? _quietHoursMessage(loc)
              : loc.flow_saveFailed,
        );
      }
    } catch (_) {
      if (mounted) _fail(loc.flow_saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (_again && mounted) {
      _again = false;
      await _commit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reminder = ref.watch(journalReminderProvider);
    final known = knownReminder(reminder);
    final saved = known ?? JournalReminder.off;
    final enabled = _enabled ?? saved.enabled;
    // What the sheet opens with: the saved days, else Monday.
    final startDays = saved.isoWeekdays.isEmpty ? const [1] : saved.isoWeekdays;
    final days = _days ?? {...startDays};
    final time = _time ?? saved.time ?? _defaultTime;
    final noDay = enabled && days.isEmpty;
    final labels = [
      loc.flow_weekdayMon,
      loc.flow_weekdayTue,
      loc.flow_weekdayWed,
      loc.flow_weekdayThu,
      loc.flow_weekdayFri,
      loc.flow_weekdaySat,
      loc.flow_weekdaySun,
    ];
    return AllowLargeText(
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.lg,
                  0,
                  Spacing.lg,
                  Spacing.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        loc.flow_reminderSheetTitle,
                        // Centred (owner 2026-12-16).
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (known == null)
                      ..._unknown(loc, reading: reminder.isLoading)
                    else ...[
                      const SizedBox(height: Spacing.lg),
                      // The switch, the days and the time in one card, the
                      // app's divider between them (owner 2026-12-02).
                      CardInkWell(
                        margin: EdgeInsets.zero,
                        enableFeedback: false,
                        // Settings' groups' height.
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.md,
                          vertical: Spacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              loc.flow_reminderDays,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: Spacing.sm),
                            // Any days, not one (owner 2026-12-02).
                            Wrap(
                              spacing: Spacing.sm,
                              // B7 review M-6: rows never touch at large
                              // text.
                              runSpacing: Spacing.sm,
                              children: [
                                for (var i = 0; i < 7; i++)
                                  FilterChip(
                                    key: ValueKey('reminder-day-${i + 1}'),
                                    label: Text(labels[i]),
                                    selected: days.contains(i + 1),
                                    showCheckmark: false,
                                    selectedColor: scheme.primaryContainer,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.padded,
                                    onSelected:
                                        withSelectionHaptic((on) => _pickDay(() {
                                          // The latest choice, not this
                                          // frame's (two quick taps).
                                          final next = {...(_days ?? days)};
                                          on
                                              ? next.add(i + 1)
                                              : next.remove(i + 1);
                                          _days = next;
                                          _error = null;
                                        })),
                                  ),
                              ],
                            ),
                            if (noDay) ...[
                              const SizedBox(height: Spacing.sm),
                              FlowErrorLine(
                                text: loc.flow_reminderPickDay,
                                liveRegion: true,
                              ),
                            ],
                            const AppDivider(
                              padding: EdgeInsets.symmetric(
                                vertical: Spacing.md,
                              ),
                            ),
                            // The time: a tap opens the wheel in its own
                            // sheet (owner 2026-12-02). At least 48 dp.
                            ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: InfoRowWidget(
                                // "Time - 08:00 PM", the allowed times
                                // under it (owner 2026-12-02).
                                title: MyDateFormat.join([
                                  loc.flow_reminderTime,
                                  _clock(time),
                                ]),
                                subtitle: loc.flow_reminderTimeHint(
                                  _first,
                                  _last,
                                ),
                                icon: Icons.schedule_rounded,
                                pinAvatar: false,
                                showDivider: false,
                                showTrailingArrow: true,
                                onTap: () async {
                                  final picked = await showReminderTimeSheet(
                                    context,
                                    time,
                                  );
                                  if (picked != null && mounted) {
                                    setState(() {
                                      _time = picked;
                                      _error = null;
                                    });
                                    await _commit();
                                  }
                                },
                              ),
                            ),
                            const AppDivider(
                              padding: EdgeInsets.symmetric(
                                vertical: Spacing.md,
                              ),
                            ),
                            // Under the time (owner 2026-12-02).
                            // On or off: the app's switch. One node, named
                            // "Remind me".
                            MergeSemantics(
                              child: InfoRowWidget(
                                title: loc.flow_reminderSwitch,
                                subtitle: '',
                                icon: Icons.alarm_outlined,
                                pinAvatar: false,
                                showDivider: false,
                                isToggleItem: true,
                                toggleValue: enabled,
                                onToggleChanged:
                                    (on) {
                                      setState(() {
                                        _enabled = on;
                                        _error = null;
                                      });
                                      _commit();
                                    },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Spacing.md),
                      PushAskRow(
                        askContext: PushAskContext.j3,
                        reason: loc.flow_reminderNeedsPush,
                        action: loc.flow_reminderTurnOnPush,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: Spacing.sm),
                        FlowErrorLine(text: _error!),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The time on the app's wheel sheet (owner 2026-12-02), offering only
/// 08:00 to 21:59 so a quiet hour can't be picked (ruling P-20), in the
/// phone's own 12 or 24 hour clock. Done takes it; put away, nothing changes.
Future<TimeOfDay?> showReminderTimeSheet(
  BuildContext context,
  TimeOfDay time,
) async {
  final day = DateTime(2000, 1, 1);
  final picked = await showWheelPickerSheet(
    context,
    title: AppLocalizations.of(context)!.flow_reminderTime,
    mode: WheelPickerMode.time,
    initial: DateTime(2000, 1, 1, time.hour, time.minute),
    minimum: day.add(const Duration(hours: 8)),
    maximum: day.add(const Duration(hours: 21, minutes: 59)),
  );
  return picked == null
      ? null
      : TimeOfDay(hour: picked.hour, minute: picked.minute);
}
