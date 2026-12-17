import 'package:attune/core/ui/glass/glass_select.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/dictation/dictation_machine.dart' show DictationStopReason;
import 'package:attune/core/dictation/dictation_providers.dart'
    show dictationMicPendingProvider;
import 'package:attune/core/dictation/dictation_session.dart'
    show dictationMicShownProvider;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/widgets/dismiss_keyboard_on_tap.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:gap/gap.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/app_filer_chip.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/core/contacts/contact_actions_sheet.dart';
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/contacts/contact_form_sheet.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../../domain/planning_itinerary.dart';
import '../../domain/planning_limits.dart';
import '../../domain/planning_money.dart';
import '../../domain/planning_table_counts.dart';
import '../planning_contact_share.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../planning_workspace_flag.dart';
import 'planning_contact_widgets.dart';
import 'planning_rolling_amount.dart';

const _maxColumns = 12;

/// A key no column or row has used: rows can still hold values under a
/// removed column's key, and a new column must not inherit them.
String nextPlanningColumnKey(
  List<PlanningTableColumn> columns,
  List<PlanningItem> rows,
) {
  var max = -1;
  for (final k in [
    for (final c in columns) c.key,
    for (final r in rows) ...r.cells.keys,
  ]) {
    final n = int.tryParse(k.startsWith('c') ? k.substring(1) : '');
    if (n != null && n > max) max = n;
  }
  return 'c${max + 1}';
}

/// [v] as the column's type, or null when it doesn't fit (a column whose
/// type changed while a partner still had the old value on screen).
Object? _typed(PlanningColumnType type, Object? v) => switch (type) {
  PlanningColumnType.money || PlanningColumnType.number => v is num ? v : null,
  PlanningColumnType.date =>
    v is String && DateTime.tryParse(v) != null ? v : null,
  PlanningColumnType.check => v is bool ? v : null,
  PlanningColumnType.text ||
  PlanningColumnType.person ||
  PlanningColumnType.choice => v is String ? v : null,
  // Contacts phase 3: a contact card.
  PlanningColumnType.contact => ContactCard.tryParse(v) == null ? null : v,
};

/// What a cell that no longer fits its column shows: a contact by its name
/// (never its numbers), anything else as it is.
String _stale(Object raw) =>
    raw is Map ? (ContactCard.tryParse(raw)?.name ?? '–') : '$raw';

/// The columns as edited, each keeping its hint while it keeps its type (a
/// rename keeps it; a text hint means nothing on a money column). A new
/// column has none.
List<PlanningTableColumn> planningColumnsKeepingHints(
  List<PlanningTableColumn> before,
  List<PlanningTableColumn> after,
) => [
  for (final c in after)
    PlanningTableColumn(
      key: c.key,
      label: c.label,
      type: c.type,
      hint:
          before
              .where((b) => b.key == c.key && b.type == c.type)
              .firstOrNull
              ?.hint,
      options: c.options,
    ),
];

/// Rows the grid builds at a time; "Show more" adds this many (Round 6).
const _pageSize = 50;

/// Rows past which a table offers search (Round 6).
const _searchFrom = 20;

/// A choice column's most options, and an option's most characters.
const _maxOptions = 12;
const _optionChars = 30;

/// A small typed table: up to 12 columns, 500 rows. A row opens an editor
/// with one field per column; money cells use the plan's currency. The grid
/// builds 50 rows at a time (Round 6); with the flag on, choice and yes/no
/// columns get count chips that filter, and a long table gets search. The
/// filters are this screen's only, never saved.
class TableBlockView extends ConsumerStatefulWidget {
  const TableBlockView({
    super.key,
    required this.args,
    required this.block,
    required this.currency,
    this.menu,
  });
  final PlanningEntryArgs args;
  final PlanningBlock block;
  final String currency;

  /// The block's options menu, shown at the end of the heading row so the
  /// grid below gets the full width.
  final Widget? menu;

  @override
  ConsumerState<TableBlockView> createState() => _TableBlockViewState();
}

class _TableBlockViewState extends ConsumerState<TableBlockView> {
  PlanningEntryArgs get args => widget.args;
  PlanningBlock get block => widget.block;
  String get currency => widget.currency;
  Widget? get menu => widget.menu;

  /// How many rows the grid builds.
  int _shown = _pageSize;

  /// The count chip filtering the grid, if any.
  PlanningTableCount? _chip;
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  /// The template the plan's category comes from, as the plan page reads
  /// it: a starter's seed key, else a gallery category's key from home
  /// (a Diet made from the gallery before Diet was a starter has no seed).
  String? _templateKey(WidgetRef ref) {
    final entry = ref.read(planningEntryProvider(args)).valueOrNull?.entry;
    if (entry == null) return null;
    return entry.categorySeedKey ??
        ref
            .read(planningHomeProvider(args.relationshipId))
            .valueOrNull
            ?.where((c) => c.id == entry.categoryId)
            .firstOrNull
            ?.templateKey;
  }

  /// Opens the row editor. A new row can start with [prefill] cells and go
  /// after the row [after] (Round 7: "Add to this day").
  Future<void> _editRow(
    BuildContext context,
    WidgetRef ref,
    PlanningItem? row, {
    Map<String, dynamic> prefill = const {},
    String? after,
  }) async {
    final cells = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      // Keyboard up, the sheet scrolls inside this cap instead of growing
      // over the status bar.
      useSafeArea: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.neutral,
      builder:
          (_) => DismissKeyboardOnTap(
            child: _RowEditor(
              // Numbered as the grid shows it; a new row is the next one.
              title:
                  AppLocalizations.of(context)!.planning_tableRowTitle(
                    (row == null ? block.items.length : block.items.indexOf(row)) + 1,
                  ),
              columns: block.columns,
              cells: row?.cells ?? prefill,
              currency: currency,
              members:
                  ref.read(planningEntryProvider(args)).valueOrNull?.members ??
                  const [],
              me: ref.read(planningCurrentUserIdProvider),
              picks: planningRowPicks(block.columns, templateKey: _templateKey(ref)),
            ),
          ),
    );
    if (cells == null || !context.mounted) return;
    // A new row shows: the window grows to reach it.
    if (row == null && block.items.length >= _shown && mounted) {
      setState(() => _shown = block.items.length + 1);
    }
    try {
      await ref
          .read(planningEntryProvider(args).notifier)
          .saveRichItem(
            block.id,
            existing: row,
            after: after,
            fields: {'cells': cells},
          );
    } on PlanningStaleVersion {
      if (context.mounted) {
        context.showInfoSnackbar(
          AppLocalizations.of(context)!.planning_tablePartnerChangedRow,
        );
      }
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  Future<void> _editColumns(BuildContext context, WidgetRef ref) async {
    final r7 = ref.read(planningWorkspaceR7OnProvider);
    final edited = await showModalBottomSheet<PlanningColumnsEdit>(
      context: context,
      isScrollControlled: true,
      // Keyboard up, the sheet scrolls inside this cap instead of growing
      // over the status bar.
      useSafeArea: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.neutral,
      builder:
          (_) => DismissKeyboardOnTap(
            child: _ColumnsEditor(
              columns: block.columns,
              rows: block.items,
              r6: ref.read(planningWorkspaceR6OnProvider),
              r7: r7,
              groupBy: block.groupBy,
            ),
          ),
    );
    if (edited == null || !context.mounted) return;
    // Round 7: grouped by a date column the table still has, else not
    // grouped. With the flag off the table keeps its grouping.
    final wanted = r7 ? edited.groupBy : block.groupBy;
    final groupBy =
        edited.columns.any(
              (c) => c.key == wanted && c.type == PlanningColumnType.date,
            )
            ? wanted
            : null;
    try {
      await ref.read(planningEntryProvider(args).notifier).updateBlockPayload(
        block,
        {
          // Every saved key stays (group_by, and any later one).
          for (final e in block.payload.entries)
            if (e.key != 'renames') e.key: e.value,
          if (block.title != null) 'title': block.title,
          'columns': [
            for (final c in planningColumnsKeepingHints(
              block.columns,
              edited.columns,
            ))
              c.toJson(),
          ],
          if (groupBy != null || block.payload.containsKey('group_by'))
            'group_by': groupBy,
          // Renamed choice options: the server carries the rows' answers.
          if (edited.renames.isNotEmpty) 'renames': edited.renames,
        },
      );
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    PlanningItem row,
  ) async {
    final ctl = ref.read(planningEntryProvider(args).notifier);
    final index = block.items.indexOf(row);
    try {
      await ctl.deleteItem(block.id, row.id);
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
      return;
    }
    if (!context.mounted) return;
    final l = AppLocalizations.of(context)!;
    context.showInfoSnackbar(
      l.planning_tableRowRemoved,
      actionLabel: l.planning_tableUndo,
      onAction: () => ctl.restoreItem(block.id, row.id, index: index),
    );
  }

  /// Saves [card] (null: none) into [row]'s [col], leaving its other cells.
  Future<void> _saveContactCell(
    BuildContext context,
    PlanningItem row,
    PlanningTableColumn col,
    ContactCard? card,
  ) async {
    final now = block.items.where((i) => i.id == row.id).firstOrNull ?? row;
    try {
      await ref
          .read(planningEntryProvider(args).notifier)
          .saveRichItem(
            block.id,
            existing: now,
            fields: {
              'cells': {col.key: card?.normalized().toJson()},
            },
          );
    } on PlanningStaleVersion {
      if (context.mounted) {
        context.showInfoSnackbar(
          AppLocalizations.of(context)!.planning_tablePartnerChangedRow,
        );
      }
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  /// An empty contact cell: the shared form (choose from my contacts, or
  /// type it in), saved into the cell.
  Future<void> _addContact(
    BuildContext context,
    PlanningItem row,
    PlanningTableColumn col,
  ) async {
    final card = await showContactFormSheet(
      context,
      title: AppLocalizations.of(context)!.planning_tableAddContactTitle,
      saveLabel: AppLocalizations.of(context)!.planning_tableAddContactSave,
    );
    if (card == null || !context.mounted) return;
    await _saveContactCell(context, row, col, card);
  }

  /// A contact cell's tap: Call, Text, WhatsApp, Email, Copy, Save to my
  /// contacts, and from here Send in chat, Edit contact and Remove from
  /// this row (with Undo).
  Future<void> _openContact(
    BuildContext context,
    PlanningItem row,
    PlanningTableColumn col,
    ContactCard card,
  ) {
    final l = AppLocalizations.of(context)!;
    return showContactActionsSheet(
    context,
    card: card,
    extraActions: [
      ...planningSendInChatAction(context, ref, args.relationshipId, card),
      ContactExtraAction(
        key: const ValueKey('contact-edit'),
        label: l.planning_tableEditContact,
        icon: Icons.edit_outlined,
        onTap: () async {
          final edited = await showContactFormSheet(
            context,
            initial: card,
            title: l.planning_tableEditContact,
          );
          if (edited == null || edited == card || !context.mounted) return;
          await _saveContactCell(context, row, col, edited);
        },
      ),
      ContactExtraAction(
        key: const ValueKey('contact-remove'),
        label: l.planning_tableRemoveContactFromRow,
        icon: Icons.person_remove_outlined,
        onTap: () async {
          await _saveContactCell(context, row, col, null);
          if (!context.mounted) return;
          context.showInfoSnackbar(
            l.planning_tableContactRemovedSnack(card.name),
            actionLabel: l.planning_tableUndo,
            onAction: () => _saveContactCell(context, row, col, card),
          );
        },
      ),
    ],
  );
  }

  Widget _cell(
    BuildContext context,
    PlanningTableColumn col,
    Object? raw,
    List<PlanningMember> members, {
    required PlanningItem row,
  }) {
    final scheme = Theme.of(context).colorScheme;
    // Contacts phase 3: a contact is a small chip that opens its actions;
    // an empty contact cell adds one.
    if (col.type == PlanningColumnType.contact) {
      final card = ContactCard.tryParse(raw);
      if (card != null) {
        return PlanningContactChip(
          key: ValueKey('planning-table-contact-${row.id}-${col.key}'),
          card: card,
          onTap: () => _openContact(context, row, col, card),
        );
      }
      if (raw == null) {
        return IconButton(
          key: ValueKey('planning-table-add-contact-${row.id}-${col.key}'),
          tooltip: AppLocalizations.of(context)!.planning_tableAddContactTooltip(col.label),
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.person_add_alt_outlined, color: scheme.outline),
          onPressed: () => _addContact(context, row, col),
        );
      }
    }
    if (raw == null) return Text('–', style: TextStyle(color: scheme.outline));
    final v = _typed(col.type, raw);
    if (v == null)
      return Text(_stale(raw), maxLines: 2, overflow: TextOverflow.ellipsis);
    return switch (col.type) {
      PlanningColumnType.check => Icon(
        v == true
            ? Icons.check_circle_rounded
            : Icons.radio_button_unchecked_rounded,
        size: 20,
        color: v == true ? scheme.primary : scheme.outline,
        semanticLabel:
            v == true
                ? AppLocalizations.of(context)!.planning_tableYes
                : AppLocalizations.of(context)!.planning_tableNo,
      ),
      PlanningColumnType.money => Text(
        formatPlanningMoney((v as num).toInt(), currency),
      ),
      PlanningColumnType.date => Text(
        DateFormat.MMMd().format(DateTime.parse(v as String)),
      ),
      PlanningColumnType.number => Text(
        NumberFormat.decimalPattern().format(v as num),
      ),
      PlanningColumnType.text => Text(
        '$v',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      PlanningColumnType.person => Text(
        planningMemberName(context, members, v as String),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      // Round 6: a choice is its words; an empty one is blank.
      PlanningColumnType.choice => Text(
        '$v',
        style: Theme.of(context).textTheme.bodyMedium,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      // Handled above (a chip); never reached.
      PlanningColumnType.contact => const SizedBox.shrink(),
    };
  }

  /// A bordered grid: an outer rounded border, a line between every column
  /// and row, and a shaded header. Columns share the width when they fit and
  /// scroll sideways when they don't.
  ///
  /// With [groups] (Round 7, a table grouped by day) each day gets a header
  /// over its rows and, when it has a date, "Add to this day" under them.
  Widget _grid(
    BuildContext context,
    WidgetRef ref,
    double maxWidth,
    List<PlanningItem> rows, {
    List<PlanningItineraryDay>? groups,
    String? dayKey,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final columns = block.columns;
    final line = BorderSide(color: scheme.outlineVariant);
    final width = (maxWidth / columns.length).clamp(120.0, double.infinity);
    final members =
        ref.watch(planningEntryProvider(args)).valueOrNull?.members ?? const [];

    Widget cell(int i, EdgeInsets padding, Widget child) => Container(
      key: ValueKey('planning-table-cell-${columns[i].key}'),
      width: width,
      padding: padding,
      alignment: Alignment.centerLeft,
      decoration:
          i < columns.length - 1
              ? BoxDecoration(border: Border(right: line))
              : null,
      child: child,
    );

    Widget cells(double minHeight, List<Widget> children) => IntrinsicHeight(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );

    // A row: tap to edit, swipe right to delete.
    Widget rowTile(PlanningItem row) => Dismissible(
                    key: ValueKey('row-${row.id}'),
                    direction:
                        DismissDirection
                            .startToEnd, // swipe right = delete, as everywhere in Planning
                    background: Container(
                      alignment: Alignment.centerLeft,
                      padding: Spacing.horizontalMd,
                      color: scheme.errorContainer,
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: scheme.onErrorContainer,
                      ),
                    ),
                    // The delete takes the row away itself (and puts it back if it fails),
                    // so the swipe never leaves a dismissed widget in the tree.
                    confirmDismiss: (_) async {
                      await _delete(context, ref, row);
                      return false;
                    },
                    child: InkWell(
                      onTap: () => _editRow(context, ref, row),
                      child: Container(
                        key: const ValueKey('planning-table-row'),
                        decoration: BoxDecoration(border: Border(top: line)),
                        child: cells(48, [
                          for (final (i, c) in columns.indexed)
                            cell(
                              i,
                              const EdgeInsets.symmetric(
                                vertical: Spacing.sm,
                                horizontal: Spacing.sm,
                              ),
                              _cell(
                                context,
                                c,
                                row.cells[c.key],
                                members,
                                row: row,
                              ),
                            ),
                        ]),
                      ),
                    ),
                  );

    final full = width * columns.length;

    // A day's heading (Round 7): the trip day and date, or "No day yet".
    Widget dayHeader(PlanningItineraryDay g) => Container(
      key: ValueKey('day-${g.day == null ? 'none' : planningYmd(g.day!)}'),
      width: full,
      padding: const EdgeInsets.fromLTRB(
        Spacing.sm,
        Spacing.md,
        Spacing.sm,
        Spacing.xs,
      ),
      decoration: BoxDecoration(border: Border(top: line)),
      child: Semantics(
        header: true,
        child: Text(
          planningItineraryHeader(AppLocalizations.of(context)!, g),
          style: theme.textTheme.titleSmall,
        ),
      ),
    );

    // "Add to this day": a new row on that day, after the day's rows.
    Widget dayAdd(PlanningItineraryDay g, String? after) {
      final ymd = planningYmd(g.day!);
      return Container(
        key: ValueKey('day-add-$ymd'),
        width: full,
        // Closes the day's rows, so their column lines don't hang open
        // (owner 2026-12-07).
        decoration: BoxDecoration(border: Border(top: line)),
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
        child: TextButton.icon(
          key: ValueKey('planning-day-add-$ymd'),
          icon: const Icon(Icons.add_rounded),
          label: Text(AppLocalizations.of(context)!.planning_tableAddToDay),
          onPressed:
              block.items.length >= PlanningLimits.tableRows
                  ? null
                  : () => _editRow(
                    context,
                    ref,
                    null,
                    prefill: {dayKey!: ymd},
                    after: after,
                  ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        key: const ValueKey('planning-table-grid'),
        // The outline is painted over the cells and the cells are clipped to
        // the same rounded rect, so the shaded header can't cover its corners.
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(borderRadius: BorderRadiusTokens.smAll),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: scheme.outlineVariant),
          borderRadius: BorderRadiusTokens.smAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              key: const ValueKey('planning-table-header'),
              decoration: BoxDecoration(color: scheme.surfaceContainerHighest),
              child: cells(0, [
                for (final (i, c) in columns.indexed)
                  cell(
                    i,
                    const EdgeInsets.symmetric(
                      vertical: Spacing.xs,
                      horizontal: Spacing.sm,
                    ),
                    Text(
                      c.label,
                      style: theme.textTheme.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ]),
            ),
            // Rows grow in, fold away when deleted, and glide back on Undo. Start-
            // aligned: the grid scrolls sideways, so it has no width to stretch to.
            AnimatedKeyedColumn(
              // Settles in as the plan opens (owner 2026-12-08).
              cascadeIn: true,
              // A short pause, then one after another, as expenses (owner 2026-12-07).
              cascadeDelay: const Duration(milliseconds: 150),
              cascadeStep: const Duration(milliseconds: 90),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (groups == null)
                  for (final row in rows) rowTile(row)
                else
                  for (final (i, g) in groups.indexed) ...[
                    dayHeader(g),
                    for (final row in g.rows) rowTile(row),
                    if (g.day != null) dayAdd(g, _afterFor(groups, i)),
                  ],
              ],
            ),
            // What each money column adds up to, in the plan's currency; an
            // empty cell counts as nothing.
            if (block.items.isNotEmpty &&
                columns.any((c) => c.type == PlanningColumnType.money))
              Container(
                key: const ValueKey('planning-table-total'),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  border: Border(top: line),
                ),
                child: cells(48, [
                  for (final (i, c) in columns.indexed)
                    cell(
                      i,
                      const EdgeInsets.symmetric(
                        vertical: Spacing.sm,
                        horizontal: Spacing.sm,
                      ),
                      c.type == PlanningColumnType.money
                          ? PlanningRollingMoney(
                            minor: _total(c),
                            currency: currency,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          )
                          : i == 0
                          ? Text(AppLocalizations.of(context)!.planning_tableTotal, style: theme.textTheme.labelLarge)
                          : const SizedBox.shrink(),
                    ),
                ]),
              ),
          ],
        ),
      ),
    );
  }

  /// The days the paged window reaches: each day's shown rows, and an empty
  /// day only when it falls before the window's last shown row.
  static List<PlanningItineraryDay> _window(
    List<PlanningItineraryDay> all,
    List<PlanningItem> shown,
  ) {
    final ids = {for (final r in shown) r.id};
    final last = all.lastIndexWhere((g) => g.rows.any((r) => ids.contains(r.id)));
    return [
      for (final (i, g) in all.indexed)
        if (g.rows.any((r) => ids.contains(r.id)))
          PlanningItineraryDay(
            day: g.day,
            dayNumber: g.dayNumber,
            rows: [for (final r in g.rows) if (ids.contains(r.id)) r],
          )
        else if (g.rows.isEmpty && i < last)
          g,
    ];
  }

  /// The row a day's new row goes after: the day's last row, else the last
  /// row of the nearest earlier day that has one; null: at the end.
  static String? _afterFor(List<PlanningItineraryDay> groups, int i) {
    for (var j = i; j >= 0; j--) {
      if (groups[j].rows.isNotEmpty) return groups[j].rows.last.id;
    }
    return null;
  }

  int _total(PlanningTableColumn c) => block.items.fold(0, (sum, row) {
    final v = _typed(PlanningColumnType.money, row.cells[c.key]);
    return v is num ? sum + v.toInt() : sum;
  });

  /// The count chips (Round 6): tapping one filters to it, again clears.
  Widget _counts(BuildContext context, List<PlanningTableCount> counts) {
    // Room under the title row and above the table (owner 2026-12-08).
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.sm, bottom: Spacing.md),
      child: Wrap(
        key: const ValueKey('planning-table-counts'),
        spacing: Spacing.xs,
        runSpacing: Spacing.xs,
        children: [
          for (final c in counts)
            Semantics(
              button: true,
              selected: _same(_chip, c),
              label:
                  AppLocalizations.of(context)!.planning_tableFilterChipSemantics(c.label, c.count),
              excludeSemantics: true,
              child: AppFilterChip(
                label: '${c.label} ${c.count}',
                selected: _same(_chip, c),
                // Rows close together (owner 2026-12-08): the chip's own
                // height, not a padded 48pt band each.
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onSelected:
                    (_) => setState(() {
                      _chip = _same(_chip, c) ? null : c;
                      _shown = _pageSize;
                    }),
              ),
            ),
        ],
      ),
    );
  }

  static bool _same(PlanningTableCount? a, PlanningTableCount b) =>
      a != null &&
      a.columnKey == b.columnKey &&
      a.value == b.value &&
      a.isCheck == b.isCheck;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final columns = block.columns;
    final moneyColumns = [
      for (final c in columns)
        if (c.type == PlanningColumnType.money) c,
    ];
    final r6 = ref.watch(planningWorkspaceR6OnProvider);
    if (columns.any((c) => c.type == PlanningColumnType.contact)) {
      // Watched so a contact's Send in chat (and the chat's name) are known
      // before a cell is tapped.
      ref.watch(planningContactSendEnabledProvider);
      ref.watch(coupleNameProvider(args.relationshipId));
    }
    final counts =
        r6 ? planningTableCounts(AppLocalizations.of(context)!, columns, block.items) : <PlanningTableCount>[];
    // A chip whose answer no longer exists filters nothing.
    final chip =
        _chip != null && counts.any((c) => _same(_chip, c)) ? _chip : null;
    final searching = r6 && block.items.length > _searchFrom;
    final query = searching ? _query.text : '';
    final filtered =
        chip == null && query.trim().isEmpty
            ? block.items
            : planningTableFilter(
              block.items,
              query: query,
              choice:
                  chip == null || chip.isCheck
                      ? null
                      : (columnKey: chip.columnKey, value: chip.value),
              choiceOptions:
                  chip == null
                      ? const []
                      : columns
                              .where((c) => c.key == chip.columnKey)
                              .firstOrNull
                              ?.options ??
                          const [],
              checkKey: chip != null && chip.isCheck ? chip.columnKey : null,
              textKeys: [
                for (final c in columns)
                  if (c.type == PlanningColumnType.text ||
                      c.type == PlanningColumnType.choice ||
                      // Contacts phase 3: by name and role, never a number.
                      c.type == PlanningColumnType.contact)
                    c.key,
              ],
            );
    final filtering = !identical(filtered, block.items);
    // Round 7: grouped by a date column the table has, days in order.
    final dayKey =
        ref.watch(planningWorkspaceR7OnProvider) &&
                columns.any(
                  (c) =>
                      c.key == block.groupBy &&
                      c.type == PlanningColumnType.date,
                )
            ? block.groupBy
            : null;
    List<PlanningItineraryDay>? groups;
    List<PlanningItem> visible;
    if (dayKey == null) {
      visible = filtered.take(_shown).toList();
    } else {
      final detail = ref.watch(planningEntryProvider(args)).valueOrNull;
      // Empty trip days only while nothing filters the rows.
      final all = planningItineraryGroups(
        filtered,
        dayKey: dayKey,
        trip: detail == null ? null : planningTripRange(detail),
        fillEmptyDays: !filtering,
      );
      final ordered = [for (final g in all) ...g.rows];
      visible = ordered.take(_shown).toList();
      groups = ordered.length <= _shown ? all : _window(all, visible);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                block.title ?? AppLocalizations.of(context)!.planning_tableDefaultTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: AppLocalizations.of(context)!.planning_tableEditColumnsTooltip,
              icon: const Icon(Icons.view_column_outlined),
              onPressed: () => _editColumns(context, ref),
            ),
            if (menu != null) menu!,
          ],
        ),
        if (counts.isNotEmpty) _counts(context, counts),
        if (searching)
          Padding(
            padding: const EdgeInsets.only(bottom: Spacing.sm),
            child: SearchFormField(
              controller: _query,
              hintText: AppLocalizations.of(context)!.planning_tableSearchRows,
              onChanged: (_) => setState(() => _shown = _pageSize),
              onClearPressed:
                  () => setState(() {
                    _query.clear();
                    _shown = _pageSize;
                  }),
            ),
          ),
        if (columns.isNotEmpty && filtering && filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
            child: Text(
              AppLocalizations.of(context)!.planning_tableNoRowsMatch,
              style: TextStyle(color: theme.colorScheme.outline),
            ),
          )
        else if (columns.isNotEmpty)
          LayoutBuilder(
            builder:
                (context, constraints) => _grid(
                  context,
                  ref,
                  constraints.maxWidth,
                  visible,
                  groups: groups,
                  dayKey: dayKey,
                ),
          ),
        if (filtered.length > visible.length)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _shown += _pageSize),
              child: Text(
                AppLocalizations.of(context)!.planning_tableShowMore(
                  (filtered.length - visible.length).clamp(0, _pageSize),
                  filtered.length,
                ),
              ),
            ),
          ),
        // Money totals always count every row.
        if (filtering &&
            block.items.isNotEmpty &&
            moneyColumns.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.xs),
            child: Text(
              AppLocalizations.of(context)!.planning_tableTotalsForAllRows,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
        // With two or more money columns, everything added up; with one, its
        // Total row already says it.
        if (block.items.isNotEmpty && moneyColumns.length > 1)
          Padding(
            key: const ValueKey('planning-table-grand-total'),
            padding: const EdgeInsets.only(top: Spacing.sm, right: Spacing.xs),
            child: Align(
              alignment: Alignment.centerRight,
              child: PlanningRollingMoney(
                minor: moneyColumns.fold(0, (sum, c) => sum + _total(c)),
                currency: currency,
                prefix: planningAroundAmount(AppLocalizations.of(context)!.planning_tableTotalOfAll).$1,
                suffix: planningAroundAmount(AppLocalizations.of(context)!.planning_tableTotalOfAll).$2,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        if (block.items.length < PlanningLimits.tableRows)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.add_rounded),
              label: Text(AppLocalizations.of(context)!.planning_tableAddRow),
              onPressed:
                  columns.isEmpty ? null : () => _editRow(context, ref, null),
            ),
          ),
      ],
    );
  }
}

/// The days a Diet meal plan's Day is picked from.
const planningWeekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Text columns the row sheet offers as a pick instead of a field, by
/// column key. Diet (owner 2026-12-07): its "Day" from the week, so the
/// days stay consistent; the column stays text.
Map<String, List<String>> planningRowPicks(
  List<PlanningTableColumn> columns, {
  required String? templateKey,
}) =>
    templateKey != 'diet'
        ? const {}
        : {
          for (final c in columns)
            if (c.type == PlanningColumnType.text &&
                c.label.trim().toLowerCase() == 'day')
              c.key: planningWeekDays,
        };

class _RowEditor extends StatefulWidget {
  const _RowEditor({
    required this.title,
    required this.columns,
    required this.cells,
    required this.currency,
    required this.members,
    required this.me,
    this.picks = const {},
  });
  final String title;
  final List<PlanningTableColumn> columns;
  final Map<String, dynamic> cells;
  final String currency;
  final List<PlanningMember> members;
  final String? me;

  /// Text columns picked from a list instead of typed ([planningRowPicks]).
  final Map<String, List<String>> picks;

  @override
  State<_RowEditor> createState() => _RowEditorState();
}

class _RowEditorState extends State<_RowEditor> {
  late final Map<String, dynamic> _values = {
    for (final c in widget.columns)
      if (_typed(c.type, widget.cells[c.key]) != null)
        c.key: widget.cells[c.key],
  };
  late final Map<String, TextEditingController> _text = {
    for (final c in widget.columns)
      if (c.type == PlanningColumnType.text ||
          c.type == PlanningColumnType.number ||
          c.type == PlanningColumnType.money)
        // A mic in text cells only (dictation, plan 2026-12-03).
        c.key:
            c.type == PlanningColumnType.text
                ? DictationTextEditingController(
                  text: _initial(c),
                  maxCodePoints: 200,
                )
                : TextEditingController(text: _initial(c)),
  };

  String _initial(PlanningTableColumn c) {
    final v = _typed(c.type, widget.cells[c.key]);
    if (v == null) return '';
    if (c.type == PlanningColumnType.money) {
      return formatPlanningMoney(
        (v as num).toInt(),
        widget.currency,
      ).replaceAll(RegExp(r'[^0-9.,]'), '');
    }
    return '$v';
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// [columns] split where rows give way to fields or back: each run is
  /// one card in the editor.
  List<List<PlanningTableColumn>> _runs(
    List<PlanningTableColumn> columns,
  ) {
    final runs = <List<PlanningTableColumn>>[];
    for (final c in columns) {
      if (runs.isEmpty || _isRow(runs.last.last) != _isRow(c)) {
        runs.add([c]);
      } else {
        runs.last.add(c);
      }
    }
    return runs;
  }

  /// Shown as a row rather than a text field (a picked text column too).
  bool _isRow(PlanningTableColumn c) =>
      widget.picks.containsKey(c.key) ||
      c.type == PlanningColumnType.date ||
      c.type == PlanningColumnType.check ||
      c.type == PlanningColumnType.person ||
      c.type == PlanningColumnType.choice ||
      c.type == PlanningColumnType.contact;

  /// Null when a field doesn't parse for its column type.
  Map<String, dynamic>? _collect() {
    final out = <String, dynamic>{};
    for (final c in widget.columns) {
      final t = _text[c.key]?.text.trim();
      switch (c.type) {
        case PlanningColumnType.text:
          out[c.key] = t!.isEmpty ? null : t;
        case PlanningColumnType.number:
          if (t!.isEmpty) {
            out[c.key] = null;
          } else {
            final n = num.tryParse(t.replaceAll(',', ''));
            if (n == null) return null;
            out[c.key] = n;
          }
        case PlanningColumnType.money:
          if (t!.isEmpty) {
            out[c.key] = null;
          } else {
            final m = parsePlanningMoney(t, widget.currency);
            if (m == null) return null;
            out[c.key] = m;
          }
        case PlanningColumnType.date ||
            PlanningColumnType.check ||
            PlanningColumnType.person ||
            PlanningColumnType.choice ||
            PlanningColumnType.contact:
          out[c.key] = _values[c.key];
      }
    }
    return out;
  }

  /// Why a typed number or amount can't be saved, shown under its field.
  String? _error(PlanningTableColumn c) {
    final t = _text[c.key]?.text.trim() ?? '';
    if (t.isEmpty) return null;
    return switch (c.type) {
      PlanningColumnType.number =>
        num.tryParse(t.replaceAll(',', '')) == null ? AppLocalizations.of(context)!.planning_tableEnterNumber : null,
      PlanningColumnType.money =>
        parsePlanningMoney(t, widget.currency) == null
            ? AppLocalizations.of(context)!.planning_tableEnterAmount
            : null,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Stays put while the fields scroll. Done saves; an unreadable entry
          // keeps the sheet open and its field says why.
          BottomSheetHeader(
            actionLabel: AppLocalizations.of(context)!.commonSave,
            title: widget.title,
            onPressed: () {
              // Any Save (a screen reader's too, with no touch): the words
              // heard land first.
              for (final c in _text.values) {
                if (c is DictationTextEditingController) c.keepDictatedWords(DictationStopReason.submitted);
              }
              final collected = _collect();
              if (collected != null) popPlanningSheet(context, collected);
            },
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Spacing.md,
                0,
                Spacing.md,
                Spacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Each run of rows (date, yes/no, person, choice) and each
                  // run of fields in its own flat card, as the expense sheet
                  // (owner 2026-12-07).
                  for (final (r, run) in _runs(widget.columns).indexed) ...[
                    Gap(r == 0 ? Spacing.lg : Spacing.sm),
                    CardInkWell(
                      elevation: 0,
                      semanticContainer: false,
                      margin: EdgeInsets.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.md,
                        vertical: Spacing.lg,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                  for (final (i, c) in run.indexed) ...[
                    // A divider between rows that sit next to each other;
                    // fields just get room.
                    if (i > 0)
                      _isRow(c) ? const AppDivider() : const Gap(Spacing.sm),
                    switch (c.type) {
                      // Picked, not typed: the choice goes into the text
                      // cell. A value typed before stays on offer.
                      PlanningColumnType.text when widget.picks.containsKey(c.key) =>
                        GlassSelect<String?>(
                          key: ValueKey('planning-table-pick-${c.key}'),
                          value: _text[c.key]!.text.trim().isEmpty ? null : _text[c.key]!.text,
                          decoration: InputDecoration(labelText: c.label),
                          items: [
                            (null, AppLocalizations.of(context)!.planning_tableNoAnswer),
                            for (final o in widget.picks[c.key]!) (o, o),
                            if (_text[c.key]!.text.trim().isNotEmpty &&
                                !widget.picks[c.key]!.contains(_text[c.key]!.text))
                              (_text[c.key]!.text, _text[c.key]!.text),
                          ],
                          onChanged: (v) => setState(() => _text[c.key]!.text = v ?? ''),
                        ),
                      PlanningColumnType.text => AppTextFormField(
                        controller: _text[c.key],
                        dictation: true,
                        label: c.label,
                        hintText: c.hint,
                        labelPadding: const EdgeInsets.only(left: Spacing.lg),
                        labelColor: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.6),
                        height: FormTokens.compactFieldHeight,
                        inputFormatters: [CodePointLengthFormatter(200)],
                        onChanged: (_) => setState(() {}),
                      ),
                      // Lined up with the text cells, which grow to 48dp
                      // to hold the mic (dictation, plan 2026-12-03).
                      PlanningColumnType.number ||
                      PlanningColumnType.money => Consumer(
                        builder: (context, ref, _) => AppTextFormField(
                        controller: _text[c.key],
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9.,-]'),
                          ),
                        ],
                        label: c.label,
                        hintText:
                            c.hint ??
                            (c.type == PlanningColumnType.money
                                ? planningMoneyHint(widget.currency)
                                : '0'),
                        labelPadding: const EdgeInsets.only(left: Spacing.lg),
                        labelColor: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.6),
                        // Room for an error line only while there is one.
                        height:
                            _error(c) == null
                                ? (ref.watch(dictationMicShownProvider) ||
                                        ref.watch(dictationMicPendingProvider)
                                    ? kMinInteractiveDimension
                                    : FormTokens.compactFieldHeight)
                                : null,
                        errorText: _error(c),
                        suffixText:
                            c.type == PlanningColumnType.money
                                ? widget.currency
                                : null,
                        onChanged: (_) => setState(() {}),
                        ),
                      ),
                      PlanningColumnType.check => SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(c.label),
                        value: _values[c.key] == true,
                        onChanged: (v) => setState(() => _values[c.key] = v),
                      ),
                      // The checklist's and Expenses' date row: the Cupertino
                      // wheel, and a clear once there's a date.
                      PlanningColumnType.date => InfoRowWidget(
                        icon: Icons.event_rounded,
                        showAvatar: false,
                        // The icon centred on both lines, and the date a
                        // size up (owner 2026-12-07).
                        pinAvatar: false,
                        padAvatarTop: false,
                        subTitleFontSize: 14,
                        iconSize: 20.h,
                        iconColor: Theme.of(context).colorScheme.primary,
                        title: c.label,
                        subtitle:
                            _values[c.key] == null
                                ? AppLocalizations.of(context)!.planning_tableNoDate
                                // The app's date format (owner 2026-12-07).
                                : MyDateFormat.toDate(
                                  DateTime.parse(_values[c.key] as String),
                                ),
                        // A chosen date stands out; "No date" stays quiet.
                        subTitleFontColor:
                            _values[c.key] == null
                                ? null
                                : Theme.of(context).colorScheme.primary,
                        padding: const EdgeInsets.symmetric(
                          vertical: Spacing.xs,
                        ),
                        showDivider: false,
                        showTrailingArrow: _values[c.key] == null,
                        trailing:
                            _values[c.key] == null
                                ? null
                                : IconButton(
                                  tooltip: AppLocalizations.of(context)!.planning_tableClearField(c.label),
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed:
                                      () => setState(() => _values[c.key] = null),
                                ),
                        onTap: () async {
                          final d = await pickPlanningDate(
                            context,
                            initial:
                                _values[c.key] == null
                                    ? null
                                    : DateTime.parse(_values[c.key] as String),
                            onChanged:
                                (d) => setState(
                                  () => _values[c.key] = planningYmd(d),
                                ),
                          );
                          if (mounted)
                            setState(() => _values[c.key] = planningYmd(d));
                        },
                      ),
                      // The same rounded choice as Expenses' "Paid by", full
                      // width; tapping the chosen one again leaves it empty.
                      PlanningColumnType.person => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            c.label,
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                          const Gap(Spacing.xs),
                          SegmentedButton<String>(
                            segments: [
                              for (final m in widget.members)
                                ButtonSegment(
                                  value: m.id,
                                  label: Text(
                                    m.id == widget.me
                                        ? AppLocalizations.of(context)!.planning_tableMe
                                        : (m.displayName.isEmpty
                                            ? AppLocalizations.of(context)!.planning_tablePartner
                                            : m.displayName),
                                  ),
                                ),
                            ],
                            selected: {
                              if (_values[c.key] is String)
                                _values[c.key] as String,
                            },
                            emptySelectionAllowed: true,
                            showSelectedIcon: false,
                            onSelectionChanged:
                                (s) => setState(
                                  () => _values[c.key] = s.firstOrNull,
                                ),
                          ),
                        ],
                      ),
                      // Round 6 (with the flag on or off): one of the
                      // column's answers, or none. A value no longer offered
                      // shows as "(removed)" until it is changed.
                      PlanningColumnType.choice => GlassSelect<String?>(
                        key: ValueKey('planning-table-choice-${c.key}'),
                        value: _values[c.key] as String?,
                        decoration: InputDecoration(labelText: c.label),
                        items: [
                          (null, AppLocalizations.of(context)!.planning_tableNoAnswer),
                          for (final o in c.options) (o, o),
                          if (_values[c.key] is String &&
                              !c.options.contains(_values[c.key]))
                            (_values[c.key] as String, AppLocalizations.of(context)!.planning_tableRemovedOption('${_values[c.key]}')),
                        ],
                        onChanged: (v) => setState(() => _values[c.key] = v),
                      ),
                      // Contacts phase 3: the shared contact row (choose
                      // from my contacts, or type it in), and a clear.
                      PlanningColumnType.contact => PlanningContactField(
                        key: ValueKey('planning-table-contact-field-${c.key}'),
                        label: c.label,
                        contact: ContactCard.tryParse(_values[c.key]),
                        onChanged:
                            (card) => setState(
                              () =>
                                  _values[c.key] =
                                      card?.normalized().toJson(),
                            ),
                      ),
                    },
                  ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the columns editor saves: the columns, and per choice column the
/// options renamed (old name to new), so rows keep their answers.
typedef PlanningColumnsEdit = ({
  List<PlanningTableColumn> columns,
  Map<String, Map<String, String>> renames,
  String? groupBy,
});

class _ColumnsEditor extends StatefulWidget {
  const _ColumnsEditor({
    required this.columns,
    required this.rows,
    this.r6 = false,
    this.r7 = false,
    this.groupBy,
  });
  final List<PlanningTableColumn> columns;
  final List<PlanningItem> rows;

  /// Round 7 on: "Group by day" is offered when there's a date column.
  final bool r7;

  /// The date column the table is grouped by, if any.
  final String? groupBy;

  /// Round 6 on: Choice is offered. Off, an existing choice column keeps
  /// its type and options.
  final bool r6;

  @override
  State<_ColumnsEditor> createState() => _ColumnsEditorState();
}

class _ColumnsEditorState extends State<_ColumnsEditor> {
  /// The date column to group by (Round 7); null: not grouped.
  late String? _groupBy = widget.groupBy;

  List<(String, String)> get _dateColumns => [
    for (final (i, c) in _cols.indexed)
      if (c.$3 == PlanningColumnType.date)
        (c.$1, c.$2.text.trim().isEmpty ? AppLocalizations.of(context)!.planning_tableColumnN(i + 1) : c.$2.text.trim()),
  ];

  /// The grouping as it stands: a removed or retyped column ungroups.
  String? get _liveGroupBy =>
      _dateColumns.any((d) => d.$1 == _groupBy) ? _groupBy : null;

  /// "Group by day": a switch row, and which date column when there are two
  /// or more.
  Widget _groupRow() {
    final dates = _dateColumns;
    final on = _liveGroupBy != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: InkWell(
            key: const ValueKey('planning-table-group-by-day'),
            borderRadius: BorderRadiusTokens.smAll,
            onTap: () => setState(() => _groupBy = on ? null : dates.first.$1),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: Spacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.planning_tableGroupByDay,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    Switch(
                      value: on,
                      onChanged:
                          (v) => setState(
                            () => _groupBy = v ? dates.first.$1 : null,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (on && dates.length > 1)
          Padding(
            padding: const EdgeInsets.only(left: Spacing.lg),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: GlassSelect<String>(
                value: _liveGroupBy,
                items: dates,
                onChanged: (k) => setState(() => _groupBy = k),
              ),
            ),
          ),
      ],
    );
  }

  late final List<(String, TextEditingController, PlanningColumnType)> _cols = [
    for (final c in widget.columns)
      (c.key, TextEditingController(text: c.label), c.type),
  ];

  /// Each saved option's name as it was, by its field: a rename carries the
  /// rows' answers, and an option in use stays protected while typed over.
  final Map<TextEditingController, String> _original = {};

  /// A choice column's options, by column key (Round 6).
  late final Map<String, List<TextEditingController>> _options = {
    for (final c in widget.columns)
      if (c.type == PlanningColumnType.choice)
        c.key: [
          for (final o in c.options) _savedOption(o),
        ],
  };

  TextEditingController _savedOption(String name) {
    final field = TextEditingController(text: name);
    _original[field] = name;
    return field;
  }

  /// Why a choice column's options can't be saved, by column key.
  final Map<String, String> _optionErrors = {};

  @override
  void dispose() {
    for (final c in _cols) {
      c.$2.dispose();
    }
    for (final list in _options.values) {
      for (final o in list) {
        o.dispose();
      }
    }
    super.dispose();
  }

  /// Whether a row answers [key] with [option], so it can't be removed.
  bool _inUse(String key, String option) =>
      option.trim().isNotEmpty &&
      widget.rows.any((r) => r.cells[key] == option.trim());

  /// The options of the column at [i]: a field each, a remove button
  /// (disabled while a row uses it), and Add option.
  Widget _optionsEditor(int i) {
    final key = _cols[i].$1;
    final list = _options.putIfAbsent(key, () => []);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: Spacing.lg, top: Spacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedKeyedColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (j, o) in list.indexed)
                Padding(
                  key: ObjectKey(o),
                  padding: const EdgeInsets.only(bottom: Spacing.xs),
                  child: AppTextFormField(
                    key: ValueKey('planning-option-$key-$j'),
                    controller: o,
                    label: AppLocalizations.of(context)!.planning_tableOptionN(j + 1),
                    labelPadding: const EdgeInsets.only(left: Spacing.lg),
                    labelColor: scheme.onSurface.withValues(alpha: 0.6),
                    height: kMinInteractiveDimension,
                    inputFormatters: [CodePointLengthFormatter(_optionChars)],
                    onChanged: (_) => setState(() => _optionErrors.remove(key)),
                    suffixIcon: Builder(
                      builder: (context) {
                        final used = _inUse(key, _original[o] ?? o.text);
                        return IconButton(
                          key: ValueKey('planning-option-remove-$key-$j'),
                          tooltip: used ? AppLocalizations.of(context)!.planning_tableOptionInUse : AppLocalizations.of(context)!.planning_tableRemoveOption,
                          icon: const Icon(Icons.close_rounded),
                          onPressed:
                              used
                                  ? null
                                  : () => setState(() {
                                    list.removeAt(j).dispose();
                                    _optionErrors.remove(key);
                                  }),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
          if (_optionErrors[key] case final error?)
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.xs),
              child: Text(error, style: TextStyle(color: scheme.error)),
            ),
          if (list.length < _maxOptions)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.add_rounded),
                label: Text(AppLocalizations.of(context)!.planning_tableAddOption),
                onPressed:
                    () => setState(() {
                      list.add(TextEditingController());
                      _optionErrors.remove(key);
                    }),
              ),
            ),
        ],
      ),
    );
  }

  String _nextKey() => nextPlanningColumnKey([
    for (final c in _cols)
      PlanningTableColumn(key: c.$1, label: '', type: c.$3),
    ...widget.columns,
  ], widget.rows);

  Map<PlanningColumnType, String> get _typeLabels {
    final l = AppLocalizations.of(context)!;
    return {
      PlanningColumnType.text: l.planning_tableTypeText,
      PlanningColumnType.number: l.planning_tableTypeNumber,
      PlanningColumnType.money: l.planning_tableTypeMoney,
      PlanningColumnType.date: l.planning_tableTypeDate,
      PlanningColumnType.check: l.planning_tableTypeYesNo,
      PlanningColumnType.person: l.planning_tableTypePerson,
      PlanningColumnType.choice: l.planning_tableTypeChoice,
      PlanningColumnType.contact: l.planning_tableTypeContact,
    };
  }

  /// At most this many Contact columns in one table, so a row of full
  /// cards fits the server's cells limit (planning_v2_validate_block;
  /// Contacts final review M-7).
  static const _maxContactColumns = 3;

  int get _contactColumns =>
      _cols.where((c) => c.$3 == PlanningColumnType.contact).length;

  /// The types offered for the column at [i]: Choice only with the flag on,
  /// or when the column is already one; Contact only while the table has
  /// fewer than [_maxContactColumns], or when the column is already one.
  List<(PlanningColumnType, String)> _typesFor(int i) => [
    for (final t in PlanningColumnType.values)
      if ((t != PlanningColumnType.choice ||
              widget.r6 ||
              _cols[i].$3 == PlanningColumnType.choice) &&
          (t != PlanningColumnType.contact ||
              _cols[i].$3 == PlanningColumnType.contact ||
              _contactColumns < _maxContactColumns))
        (t, _typeLabels[t]!),
  ];

  /// Set once Done is tapped with a column unnamed, so its field says so.
  bool _tried = false;

  List<String> _optionsOf(String key) => [
    for (final o in _options[key] ?? const <TextEditingController>[])
      if (o.text.trim().isNotEmpty) o.text.trim(),
  ];

  void _done() {
    if (_cols.isEmpty || _cols.any((c) => c.$2.text.trim().isEmpty)) {
      setState(() => _tried = true);
      return;
    }
    // A choice column needs answers, each different, and an option rows
    // use keeps a name.
    _optionErrors.clear();
    for (final c in _cols) {
      if (c.$3 != PlanningColumnType.choice) continue;
      final options = _optionsOf(c.$1);
      if ((_options[c.$1] ?? const <TextEditingController>[]).any(
        (o) =>
            o.text.trim().isEmpty &&
            _original[o] != null &&
            _inUse(c.$1, _original[o]!),
      )) {
        _optionErrors[c.$1] = AppLocalizations.of(context)!.planning_tableOptionsNameEvery;
      } else if (options.isEmpty) {
        _optionErrors[c.$1] = AppLocalizations.of(context)!.planning_tableOptionsAddOne;
      } else if (options.map((o) => o.toLowerCase()).toSet().length !=
          options.length) {
        _optionErrors[c.$1] = AppLocalizations.of(context)!.planning_tableOptionsDiffer;
      }
    }
    if (_optionErrors.isNotEmpty) {
      setState(() {});
      return;
    }
    final renames = <String, Map<String, String>>{
      for (final c in _cols)
        if (c.$3 == PlanningColumnType.choice)
          if ({
                for (final o in _options[c.$1] ?? const <TextEditingController>[])
                  if (_original[o] case final was?)
                    if (o.text.trim() case final now
                        when now.isNotEmpty && now != was)
                      was: now,
              }
              case final m when m.isNotEmpty)
            c.$1: m,
    };
    popPlanningSheet<PlanningColumnsEdit>(context, (
      columns: [
        for (final c in _cols)
          PlanningTableColumn(
            key: c.$1,
            label: c.$2.text.trim(),
            type: c.$3,
            options:
                c.$3 == PlanningColumnType.choice ? _optionsOf(c.$1) : const [],
          ),
      ],
      renames: renames,
      groupBy: _liveGroupBy,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Stays put while the columns scroll. Done saves.
          // No title: each field is already labelled Column 1, Column 2…
          BottomSheetHeader(title: '', actionLabel: AppLocalizations.of(context)!.commonSave, onPressed: _done),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Spacing.md,
                0,
                Spacing.md,
                Spacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < _cols.length; i++) ...[
                    AppTextFormField(
                      controller: _cols[i].$2,
                      label: AppLocalizations.of(context)!.planning_tableColumnN(i + 1),
                      labelPadding: const EdgeInsets.only(left: Spacing.lg),
                      labelColor: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                      inputFormatters: [CodePointLengthFormatter(40)],
                      onChanged: (_) => setState(() {}),
                      // Exactly the box (the suffix holds it at 48), so the picker
                      // and remove button sit centred in it; taller while an error shows.
                      height: _unnamed(i) ? null : kMinInteractiveDimension,
                      errorText: _unnamed(i) ? AppLocalizations.of(context)!.planning_tableNameColumn : null,
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GlassSelect<PlanningColumnType>(
                            value: _cols[i].$3,
                            items: _typesFor(i),
                            onChanged:
                                (t) => setState(
                                  () => _cols[i] = (_cols[i].$1, _cols[i].$2, t),
                                ),
                          ),
                          IconButton(
                            tooltip: AppLocalizations.of(context)!.planning_tableRemoveColumn,
                            icon: const Icon(Icons.close_rounded),
                            onPressed:
                                _cols.length == 1
                                    ? null
                                    : () => setState(
                                      () => _cols.removeAt(i).$2.dispose(),
                                    ),
                          ),
                        ],
                      ),
                    ),
                    if (_cols[i].$3 == PlanningColumnType.choice)
                      _optionsEditor(i),
                  ],
                  // Why Contact is no longer offered (M-7).
                  if (_contactColumns >= _maxContactColumns)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: Spacing.lg,
                        top: Spacing.xs,
                        bottom: Spacing.xs,
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.planning_tableMaxContactColumns(_maxContactColumns),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (_cols.length < _maxColumns)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Icons.add_rounded),
                        label: Text(AppLocalizations.of(context)!.planning_tableAddColumn),
                        onPressed:
                            () => setState(
                              () => _cols.add((
                                _nextKey(),
                                TextEditingController(),
                                PlanningColumnType.text,
                              )),
                            ),
                      ),
                    ),
                  // Round 7: a table with a date column can be a day-by-day plan.
                  if (widget.r7 && _dateColumns.isNotEmpty) _groupRow(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _unnamed(int i) => _tried && _cols[i].$2.text.trim().isEmpty;
}
