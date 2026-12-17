// lib/features/timeline/presentation/widgets/add_moment_or_reminder_sheet.dart

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/planning/presentation/widgets/planning_category_picker_sheet.dart';
import 'package:attune/features/reminders/presentation/providers/reminders_providers.dart';
import 'package:attune/features/reminders/presentation/screens/add_edit_reminder_screen.dart';
import 'package:attune/features/timeline/presentation/screens/log_moment_details_screen.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:attune/features/together/presentation/widgets/couple_event_sheet.dart';
import 'package:attune/features/appreciation/data/appreciation_service.dart'
    show appreciationEnabledProvider;
import 'package:attune/features/appreciation/data/thankful_phrasing_preference.dart';
import 'package:attune/features/appreciation/presentation/appreciation_sheet.dart';
import 'package:attune/features/wins/presentation/share_win_sheet.dart';
import 'package:attune/features/wins/presentation/win_providers.dart'
    show winsEnabledProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/core/ui/glass/liquid_glass.dart';

/// [event]: a time on the shared calendar; [plan]: a plan in Planning
/// (owner 2026-12-08: "Plan something" became these two). [noticed] and
/// [win]: Spec 7's "I noticed…" note and Share a win (owner 2026-12-08:
/// moved here from the Agenda's Good things).
enum AddChoice { event, plan, moment, reminder, noticed, win }

/// What can be added on [day]: a time on the calendar from today on, a
/// moment up to today, a reminder on any day. With no day (the + button),
/// all of them: a plan, a note or a win isn't tied to one day, so they're
/// only offered there — the note and the win only while [appreciation] and
/// [wins] are on.
Set<AddChoice> addChoicesFor(
  DateTime? day, {
  DateTime? now,
  bool appreciation = false,
  bool wins = false,
}) {
  if (day == null) {
    return {
      AddChoice.event,
      AddChoice.plan,
      AddChoice.moment,
      AddChoice.reminder,
      if (appreciation) AddChoice.noticed,
      if (wins) AddChoice.win,
    };
  }
  final t = now ?? DateTime.now();
  final today = DateTime(t.year, t.month, t.day);
  final d = DateTime(day.year, day.month, day.day);
  return {
    if (!d.isBefore(today)) AddChoice.event,
    if (!d.isAfter(today)) AddChoice.moment,
    AddChoice.reminder,
  };
}

/// The one way in to adding something to the calendar — the Together and
/// Month + buttons, and a day's "Add to this day" — so each flow opens,
/// refreshes and confirms the same way wherever it starts. With [day], the
/// flows start on that date.
///
/// [anchor]: the button tapped (global coordinates); the glass menu grows
/// out of it. Without one it rises from the bottom of the screen.
Future<void> openAddFlow(
  BuildContext context, {
  required String relationshipId,
  DateTime? day,
  Rect? anchor,
  VoidCallback? onMenuClosed,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final choice = await AddMomentOrReminderSheet.show(
    context,
    day: day,
    anchor: anchor,
  );
  // As soon as the menu itself is gone, before any sheet it leads to (the
  // chat clears the backdrop it kept under the menu, owner 2026-12-16).
  onMenuClosed?.call();
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case AddChoice.event:
      // The event sheet refreshes the calendar and confirms itself.
      await showCoupleEventSheet(
        context,
        relationshipId: relationshipId,
        day: day,
      );
    case AddChoice.plan:
      // Which kind of plan, then that category's New plan sheet: made
      // exactly as from Planning.
      await startPlanningPlan(context, relationshipId: relationshipId);
    case AddChoice.moment:
      final saved = await showMomentSheet(context, day: day);
      if (saved == true && context.mounted) {
        context.showSuccessSnackbar(AppLocalizations.of(context)!.timeline_momentSaved);
      }
    case AddChoice.reminder:
      await showReminderSheet(context, initialDate: day);
      container.invalidate(remindersListProvider);
    case AddChoice.noticed:
      // Sent into the chat as a note; nothing on the calendar changes.
      await showAppreciationSheet(
        context,
        relationshipId: relationshipId,
        offerThankful: container.read(thankfulPhrasingProvider),
      );
      return;
    case AddChoice.win:
      await showShareWinSheet(context, relationshipId: relationshipId);
      return;
  }
  // Refetch now rather than waiting on the live signal, which can lag or
  // drop (the moment's own month was refreshed when it saved).
  if (choice != AddChoice.event && choice != AddChoice.plan) {
    container.invalidate(togetherRangeProvider);
  }
}

/// [widget]'s rectangle on screen (global coordinates), to grow a glass
/// menu from; null before it's laid out.
Rect? globalRectOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// [flag]'s value: at once when known, else its read for up to a moment;
/// unknown (slow, failed) is off.
Future<bool> _flagOn(
  ProviderContainer container,
  FutureProvider<bool> flag,
) async {
  final known = container.read(flag).valueOrNull;
  if (known != null) return known;
  try {
    return await container
        .read(flag.future)
        .timeout(const Duration(milliseconds: 800));
  } catch (_) {
    return false;
  }
}

/// The chooser: add to the calendar, start a plan, log a moment, add a
/// reminder — only the ones that fit [day] (under its date). A liquid glass
/// menu (owner 2026-12-08), each row with its icon and a line on what it
/// is, grown from [anchor].
class AddMomentOrReminderSheet {
  static Future<AddChoice?> show(
    BuildContext context, {
    DateTime? day,
    Rect? anchor,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    // From the + button only: whether the note and the win are on. Known
    // at once after the first read; the first time, a short wait at most.
    final appreciation =
        day == null && await _flagOn(container, appreciationEnabledProvider);
    final wins = day == null && await _flagOn(container, winsEnabledProvider);
    if (!context.mounted) return null;
    final choices = addChoicesFor(day, appreciation: appreciation, wins: wins);
    final options = [
      if (choices.contains(AddChoice.event))
        (
          AddChoice.event,
          AppLocalizations.of(context)!.timeline_addCalendar,
          AppLocalizations.of(context)!.timeline_addCalendarSub,
          Icons.event_rounded,
        ),
      if (choices.contains(AddChoice.plan))
        (
          AddChoice.plan,
          AppLocalizations.of(context)!.timeline_startPlan,
          AppLocalizations.of(context)!.timeline_startPlanSub,
          Icons.checklist_rounded,
        ),
      if (choices.contains(AddChoice.moment))
        (
          AddChoice.moment,
          AppLocalizations.of(context)!.timeline_logAMoment,
          AppLocalizations.of(context)!.timeline_logAMomentSub,
          Icons.auto_awesome_outlined,
        ),
      if (choices.contains(AddChoice.reminder))
        (
          AddChoice.reminder,
          AppLocalizations.of(context)!.timeline_addReminder,
          AppLocalizations.of(context)!.timeline_addReminderSub,
          Icons.notifications_none_rounded,
        ),
      if (choices.contains(AddChoice.noticed))
        (
          AddChoice.noticed,
          AppLocalizations.of(context)!.timeline_iNoticed,
          AppLocalizations.of(context)!.timeline_iNoticedSub,
          Icons.eco_outlined,
        ),
      if (choices.contains(AddChoice.win))
        (
          AddChoice.win,
          AppLocalizations.of(context)!.timeline_shareWin,
          AppLocalizations.of(context)!.timeline_shareWinSub,
          Icons.emoji_events_outlined,
        ),
    ];
    final media = MediaQuery.of(context);
    // No button to grow from (a day's "Add to this day", once the day has
    // closed): from the bottom middle, where the sheet used to rise.
    final from =
        anchor ??
        Rect.fromCenter(
          center: Offset(
            media.size.width / 2,
            media.size.height - media.padding.bottom - 40,
          ),
          width: 56,
          height: 56,
        );
    return showGlassMenu<AddChoice?>(
      context: context,
      anchorRect: from,
      width: 320,
      // The app's divider between rows, none under the last (owner
      // 2026-12-08).
      rowDividers: true,
      // A little more solid and blurred: every row has a second line.
      variant: GlassVariant.dense,
      items: [
        // From a day: which day, as a quiet first line (not a choice).
        if (day != null)
          GlassMenuItem<AddChoice?>(
            value: null,
            label: AppLocalizations.of(context)!.timeline_addToDay(MyDateFormat.toDate(day)),
            enabled: false,
          ),
        for (final (value, title, subtitle, icon) in options)
          GlassMenuItem<AddChoice?>(
            value: value,
            label: title,
            subtitle: subtitle,
            icon: icon,
          ),
      ],
    );
  }
}
