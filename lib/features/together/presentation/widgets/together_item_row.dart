import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/reminders/presentation/reminder_icons.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:attune/features/planning/domain/planning_event_type.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart'
    show planningCategoryFill, planningIcon, planningTone;
import 'package:attune/features/planning/presentation/widgets/date_night_hero.dart'
    show planningDateLook;

import '../../domain/together_item.dart';

String togetherWhoLabel(
  AppLocalizations l,
  TogetherWho who,
  String partnerName, {
  String? coupleName,
}) => switch (who) {
  TogetherWho.me => l.together_you,
  TogetherWho.partner => partnerName,
  // The couple by the name they chose ("Couples" until they do).
  TogetherWho.us => coupleLabel(coupleName),
};

/// Lines for a Together row: one each normally; above 1.3x text, 2 title
/// lines and 3 subtitle lines so nothing is cut to "Dinner at the…" (Spec 5,
/// R5-13). Shared by agenda and ritual rows.
({int title, int subtitle}) togetherRowLines(BuildContext context) {
  final large = MediaQuery.textScalerOf(context).scale(10) / 10 > 1.3;
  return large ? (title: 2, subtitle: 3) : (title: 1, subtitle: 1);
}

/// A plan's look on the Agenda (owner 2026-12-08), as Planning shows it:
/// a date night its idea's icon, an event its kind's, any other plan its
/// category's, each in its colour, named by its category (or the event's
/// kind). From the feed's category fields (20261214103300); null for a row
/// without them, which keeps the plain look.
({IconData icon, String color, String label})? togetherPlanLook(
  AppLocalizations l,
  TogetherItem item,
) {
  final ref = item.sourceRef;
  final name = ref['category_name'] as String?;
  final color = ref['category_color'] as String?;
  if (name == null || color == null) return null;
  switch (ref['category_key']) {
    case 'date_nights':
      final look = planningDateLook(item.title);
      return (icon: look.icon, color: look.color, label: l.together_dateNight);
    case 'events':
      final type = PlanningEventType.of(ref['event_type'] as String?);
      final look = planningEventLook(type?.key);
      return (
        icon: look.icon,
        color: look.color,
        label: type == null || type == PlanningEventType.other
            ? name
            // English until the Together wave gives this row a context.
            : type.label(AppLocalizationsEn()),
      );
  }
  return (
    icon: planningIcon(ref['category_icon'] as String? ?? ''),
    color: color,
    label: name,
  );
}

/// The colour an item wears: a plan's category colour (as Planning fills
/// its icons), anything else whose it is. The calendar's dots use it, so
/// a dot matches its row (owner 2026-12-08).
Color togetherItemColor(BuildContext context, TogetherItem item, String? me) {
  final plan =
      item.kind == TogetherItemKind.planningDate ||
              item.kind == TogetherItemKind.planningItem
          ? togetherPlanLook(AppLocalizations.of(context)!, item)
          : null;
  if (plan != null) return planningCategoryFill(context, plan.color);
  final colorScheme = Theme.of(context).colorScheme;
  if (item.isMaskedFor(me)) return colorScheme.outline;
  return switch (me == null ? null : item.whoFor(me)) {
    TogetherWho.me => colorScheme.tertiary,
    TogetherWho.partner => colorScheme.secondary,
    _ => colorScheme.primary,
  };
}

/// One thing on the Agenda: what, when and whose, in the app's row style.
class TogetherItemRow extends StatelessWidget {
  const TogetherItemRow({
    super.key,
    required this.item,
    required this.me,
    required this.partnerName,
    this.coupleName,
    this.last = false,
    this.lead,
    this.today = false,
    this.onTap,
  });

  final TogetherItem item;
  final String? me;
  final String partnerName;

  /// The couple's chosen name, for things that are both of theirs.
  final String? coupleName;

  /// The last row in its card: no divider under it.
  final bool last;

  /// A leading phrase for the subtitle, e.g. "In 12 days".
  final String? lead;

  /// Today's row: a faint Today pill stands in for [lead] (owner
  /// 2026-12-12). A flag from the caller, not a match on the lead's words,
  /// so the pill shows whatever language the lead is in.
  final bool today;
  final VoidCallback? onTap;

  bool get _masked => item.isMaskedFor(me);

  /// A plan's date, to-do or bill: its plan's look (null: the plain one).
  ({IconData icon, String color, String label})? _plan(AppLocalizations l) =>
      item.kind == TogetherItemKind.planningDate ||
              item.kind == TogetherItemKind.planningItem
          ? togetherPlanLook(l, item)
          : null;

  IconData _icon(AppLocalizations l) {
    if (_masked) return Icons.do_not_disturb_on_outlined;
    switch (item.kind) {
      case TogetherItemKind.event:
        return switch (item.sourceRef['kind']) {
          'trip' => Icons.flight_takeoff_rounded,
          'big_day' => Icons.star_outline_rounded,
          'ritual_occurrence' => Icons.event_repeat_rounded,
          _ => Icons.event_rounded,
        };
      case TogetherItemKind.reminder:
        // Its occasion, in the circle and again at the end of the row.
        return reminderCircleIcon(item.sourceRef['reminder_type'] as String?);
      case TogetherItemKind.planningDate:
        return _plan(l)?.icon ?? Icons.checklist_rounded;
      case TogetherItemKind.planningItem:
        if (_isBill) return Icons.payments_outlined;
        return item.sourceRef['is_complete'] == true
            ? Icons.check_box_outlined
            : Icons.check_box_outline_blank_rounded;
      case TogetherItemKind.moment:
        return Icons.auto_awesome_outlined;
    }
  }

  /// A dated line from a plan's Expenses block: a bill, paid or not.
  bool get _isBill => item.sourceRef['block_type'] == 'expenses';

  String _when(AppLocalizations l) {
    final s = item.startsAt;
    if (item.allDay || s == null) {
      return switch (item.kind) {
        TogetherItemKind.reminder => l.together_kindReminder,
        TogetherItemKind.planningDate =>
          _plan(l)?.label ?? l.together_kindPlan,
        TogetherItemKind.planningItem =>
          _isBill ? l.together_kindBill : l.together_kindTodo,
        TogetherItemKind.moment => l.together_kindMoment,
        TogetherItemKind.event => l.together_allDay,
      };
    }
    final e = item.endsAt;
    final t = DateFormat.jm();
    return e == null ? t.format(s) : '${t.format(s)} – ${t.format(e)}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context)!;
    final who = me == null ? null : item.whoFor(me!);
    final whoColor = switch (who) {
      TogetherWho.me => colorScheme.tertiary,
      TogetherWho.partner => colorScheme.secondary,
      _ => colorScheme.primary,
    };
    final parts = [
      if (lead != null && !today) lead!,
      _when(l),
      if (item.kind == TogetherItemKind.event && who != null && !_masked)
        togetherWhoLabel(l, who, partnerName, coupleName: coupleName),
    ];
    // A plan's rows wear its colour; everything else, whose it is.
    final plan = _plan(l);
    final tone = plan == null ? null : planningTone(context, plan.color);
    final done =
        item.kind == TogetherItemKind.planningItem &&
        item.sourceRef['is_complete'] == true;
    final lines = togetherRowLines(context);
    final together =
        item.kind == TogetherItemKind.event &&
        who == TogetherWho.us &&
        !_masked;
    return InfoRowWidget(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.xs,
      ),
      icon: _icon(l),
      iconColor: tone?.onContainer ?? whoColor,
      backgroundColor: tone?.container ?? whoColor.withValues(alpha: 0.12),
      title: item.title.isEmpty ? l.together_untitled : item.title,
      titleStyle:
          done
              ? Theme.of(context).textTheme.titleSmall?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              )
              : null,
      subtitle: MyDateFormat.join(parts),
      subtitleLeading: today ? const _TodayPill() : null,
      titleMaxLines: lines.title,
      subTitleMaxLines: lines.subtitle,
      showDivider: !last,
      // A reminder ends with its occasion (cake, celebration, …); an event
      // that is both of yours with the two-person mark (owner 2026-12-12).
      // Plans and reminders are always both of yours, so never marked.
      trailing:
          item.kind == TogetherItemKind.reminder
              ? ReminderOccasionIcon(
                type: item.sourceRef['reminder_type'] as String?,
              )
              : together
              ? Semantics(
                label: l.together_withCouple(coupleLabel(coupleName)),
                child: Icon(
                  Icons.people_rounded,
                  size: 16,
                  color: colorScheme.primary,
                ),
              )
              : null,
      disableTrailing: item.kind != TogetherItemKind.reminder && !together,
      onTap: _masked ? null : onTap,
    );
  }
}

/// A small "Today" on a faint primary fill with a very faint outline (owner 2026-12-12).
class _TodayPill extends StatelessWidget {
  const _TodayPill();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Container(
      key: const ValueKey('together-today-pill'),
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs + 2, vertical: 1),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.12),
        border: Border.all(color: primary.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(BorderRadiusTokens.full),
      ),
      child: Text(
        AppLocalizations.of(context)!.together_today,
        style: theme.textTheme.labelSmall?.copyWith(
          color: primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
