// Together items as the Agenda shows them (owner 2026-12-08): the same
// rows on the same card, wherever a calendar lists them — the Month tab
// under the calendar, and the sheet a tapped day opens.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/notes/note_section.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/providers/run_write.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz;
import 'package:attune/features/timeline/data/models/timeline_event_model.dart';
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart';
import 'package:attune/features/timeline/presentation/screens/log_moment_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/together_item.dart';
import '../open_together_item.dart';
import '../together_providers.dart';
import 'together_item_row.dart';

/// A row that isn't a Together item but lists among them by day (a day's
/// stories): its key, its day, and how to build it ([last]: no divider).
typedef CalendarExtraRow =
    ({String key, DateTime day, Widget Function(bool last) build});

/// A titled card of [items], each the Agenda's [TogetherItemRow]. Rows are
/// keyed, so one added or deleted opens or closes as in Planning. Tapping
/// opens it as the Agenda does; a moment I logged offers Edit and Delete.
class TogetherItemSection extends ConsumerWidget {
  const TogetherItemSection({
    super.key,
    required this.title,
    required this.items,
    required this.relationshipId,
    this.lead,
    this.today,
    this.closeFirst = false,
    this.extras = const [],
    this.newestFirst = false,
  });

  final String title;
  final List<TogetherItem> items;
  final String relationshipId;

  /// A leading phrase for each row's subtitle ("Tomorrow", "Fri 12 Dec").
  final String? Function(TogetherItem)? lead;

  /// Whether an item is today's, for its row's Today pill.
  final bool Function(TogetherItem)? today;

  /// In a sheet (a tapped day): it closes before an item opens, so what
  /// opens isn't left under it. A moment's Edit/Delete menu opens over it.
  final bool closeFirst;

  /// Rows placed among [items] by day, first on their day (a day's stories).
  final List<CalendarExtraRow> extras;

  /// [items] run latest first, so [extras] are placed that way too.
  final bool newestFirst;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(togetherMeProvider);
    final partner =
        ref.watch(quiz.partnerNameProvider).valueOrNull ??
        AppLocalizations.of(context)!.together_yourPartner;
    final coupleName =
        ref.watch(coupleNameProvider(relationshipId)).valueOrNull;
    // Items keep their order; an extra goes first on its day.
    final rows = <
      ({
        DateTime day,
        int group,
        int order,
        Widget Function(bool) build,
        String key,
      })
    >[
      for (final (n, e) in extras.indexed)
        (day: e.day, group: 0, order: n, build: e.build, key: e.key),
      for (final (n, item) in items.indexed)
        (
          day: item.day,
          group: 1,
          order: n,
          key: 'item-${item.kind.name}-${item.id}',
          build:
              (last) => Builder(
                builder:
                    (row) => TogetherItemRow(
                      item: item,
                      me: me,
                      partnerName: partner,
                      coupleName: coupleName,
                      last: last,
                      lead: lead?.call(item),
                      today: today?.call(item) ?? false,
                      onTap: () => _open(row, ref, item, me),
                    ),
              ),
        ),
    ];
    if (extras.isNotEmpty) {
      rows.sort((a, b) {
        final d = newestFirst ? b.day.compareTo(a.day) : a.day.compareTo(b.day);
        if (d != 0) return d;
        final g = a.group.compareTo(b.group);
        return g != 0 ? g : a.order.compareTo(b.order);
      });
    }
    return NoteSection(
      animated: true,
      title: title,
      children: [
        for (final (n, r) in rows.indexed)
          KeyedSubtree(
            key: ValueKey(r.key),
            child: r.build(n == rows.length - 1),
          ),
      ],
    );
  }

  Future<void> _open(
    BuildContext row,
    WidgetRef ref,
    TogetherItem item,
    String? me,
  ) async {
    if (item.isMaskedFor(me)) return;
    if (item.kind == TogetherItemKind.moment) {
      // Only the one who logged it can change it, as on its card.
      if (item.createdBy == me) await showMomentActions(row, ref, item);
      return;
    }
    var host = row;
    if (closeFirst) {
      final navigator = Navigator.of(row);
      host = navigator.context;
      navigator.pop();
    }
    await openTogetherItem(host, item, relationshipId);
  }
}

/// Edit or Delete a moment I logged, from the glass menu grown out of its
/// row: the same sheet and the same check as the moment's own card.
Future<void> showMomentActions(
  BuildContext row,
  WidgetRef ref,
  TogetherItem item,
) async {
  final box = row.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) return;
  final l = AppLocalizations.of(row)!;
  final choice = await showGlassMenu<String>(
    context: row,
    anchorRect: box.localToGlobal(Offset.zero) & box.size,
    items: [
      GlassMenuItem(
        value: 'edit',
        label: l.together_edit,
        icon: Icons.edit_outlined,
      ),
      GlassMenuItem(
        value: 'delete',
        label: l.together_delete,
        icon: Icons.delete_outline_rounded,
        destructive: true,
      ),
    ],
  );
  if (choice == null || !row.mounted) return;
  final month = timelineMonthKey(item.date);
  if (choice == 'edit') {
    // The moment as logged (its time of day too), from its month.
    final events = await ref.read(timelineEventsProvider(month).future);
    final TimelineEventModel? event =
        events.where((e) => e.id == item.id).firstOrNull;
    if (event == null || !row.mounted) return;
    final saved = await editMoment(row, event);
    if (saved == true) {
      ref.invalidate(timelineEventsProvider(month));
      ref.invalidate(togetherRangeProvider);
    }
  } else {
    await deleteMoment(row, ref, item.id);
  }
}

/// Opens [event] in the sheet it was logged in. True when saved.
Future<bool?> editMoment(BuildContext context, TimelineEventModel event) =>
    showMomentSheet(
      context,
      eventType: event.eventType,
      editEventId: event.id,
      initialData: {
        'title': event.title,
        'note': event.note,
        'occurred_at': event.occurredAt,
        'mood_score': event.moodScore,
        'visibility': event.visibility,
      },
    );

/// Asks once, then deletes the moment. True when it was deleted.
Future<bool> deleteMoment(
  BuildContext context,
  WidgetRef ref,
  String eventId, {
  VoidCallback? onStart,
}) async {
  final l = AppLocalizations.of(context)!;
  final ok = await ConfirmationDialog.show(
    context: context,
    type: ConfirmationType.destructive,
    title: l.together_deleteMomentTitle,
    message: l.together_deleteMomentMessage,
    confirmText: l.together_delete,
  );
  if (!ok || !context.mounted) return false;
  onStart?.call();
  final messenger = ScaffoldMessenger.of(context);
  try {
    await runWrite(ref, deleteTimelineEventProvider(eventId));
    ref.invalidate(togetherRangeProvider);
    messenger.showSnackBar(SnackBar(content: Text(l.together_momentDeleted)));
    return true;
  } catch (_) {
    messenger.showSnackBar(
      SnackBar(content: Text(l.together_momentDeleteFailed)),
    );
    return false;
  }
}

/// [items] less any moment a reminder on the same day already stands for
/// (the memory its "Add to your Timeline too?" logged): one row, not two.
/// A memory whose reminder has since moved to another day still shows.
List<TogetherItem> withoutLinkedMoments(List<TogetherItem> items) {
  final linked = {
    for (final i in items)
      if (i.kind == TogetherItemKind.reminder &&
          i.sourceRef['linked_timeline_event_id'] is String)
        (i.sourceRef['linked_timeline_event_id'] as String, i.day),
  };
  return [
    for (final i in items)
      if (i.kind != TogetherItemKind.moment || !linked.contains((i.id, i.day)))
        i,
  ];
}
