import 'dart:math' as math;

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/app_tabs.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/home/widgets/tabs_with_content.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/planning_todos.dart';
import '../planning_providers.dart';
import '../planning_todo_holds.dart';
import '../planning_ui.dart';
import '../widgets/planning_skeletons.dart';
import '../widgets/planning_todo_row.dart';
import '../planning_workspace_flag.dart';
import '../widgets/planning_item_details_sheet.dart';

/// Ticks [t] off from a To-dos list (the screen or the Planning home's
/// card), then offers Undo. Failures say so calmly through
/// showPlanningError; a deleted item simply stays gone.
///
/// In sequence (owner 2026-12-04): the box ticks at once with a firm tap,
/// the app's petals rise from [origin], and only when they have finished
/// does the row leave (AnimatedKeyedColumn takes it out). No petals while
/// [quiet] (Quiet for a while, which the caller watches) or with reduce
/// motion: the row stays ticked for [planningTodoTickHold], then leaves.
/// The server call and Undo happen at the tap, as before: Undo while the
/// row is still there keeps it (its box unticks); a failed tick unticks the
/// box and the row stays.
Future<void> tickPlanningTodo(
  BuildContext context,
  WidgetRef ref,
  String relationshipId,
  PlanningTodo t, {
  Offset origin = const Offset(0.5, 0.35),
  required bool quiet,
}) async {
  if (t.isBill) return; // a bill is never ticked from a To-dos list
  final holds = ref.read(
    planningTodoHoldsProvider((
      relationshipId: relationshipId,
      done: false,
    )).notifier,
  );
  if (holds.isHeld(t.id)) return; // already on its way out
  final provider = planningTodosProvider(relationshipId);
  final notifier = ref.read(provider.notifier);
  final seq = holds.hold(
    t,
    listed: ref.read(provider).valueOrNull?.todos ?? const [],
  );
  ref.read(hapticsProvider).medium();
  void celebrate() {
    final petals =
        !quiet &&
        context.mounted &&
        showPetalBloom(
          context,
          origin: origin,
          onDone: () => holds.release(t.id, seq: seq),
        );
    holds.releaseAfter(
      t.id,
      seq,
      petals ? planningTodoPetalsHoldMax : planningTodoTickHold,
    );
  }

  // A repeating to-do's tick may be ignored (the partner already did this
  // occurrence): its petals wait for the server's answer.
  final repeating = t.item?.details.repeat != null;
  if (!repeating) celebrate();
  final l = AppLocalizations.of(context)!;
  final TickOutcome outcome;
  try {
    outcome = await notifier.tick(t);
  } on PlanningNotFound catch (e) {
    holds.release(t.id, seq: seq); // gone from its plan: it simply goes
    if (context.mounted) showPlanningError(context, e);
    return;
  } catch (e) {
    holds.restore(t.id, seq: seq);
    if (context.mounted) showPlanningError(context, e);
    return;
  }
  if (outcome == TickOutcome.ignored) {
    // Already done: no petals, no Undo; the list reads it as it is now.
    holds.release(t.id, seq: seq);
    if (context.mounted) context.showInfoSnackbar(l.todos_alreadyDone);
    return;
  }
  if (repeating) celebrate();
  if (!context.mounted) return;
  context.showInfoSnackbar(
    l.todos_ticked,
    actionLabel: l.todos_undo,
    onAction: () async {
      holds.restore(t.id, seq: seq);
      try {
        await notifier.undo(t);
      } catch (e) {
        if (context.mounted) showPlanningError(context, e);
      }
    },
  );
}

/// Unticks [t] from the To-dos screen's Done tab: it is open again at once
/// (the open lists read again), its box clears, and after
/// [planningTodoTickHold] it leaves Done (no petals). Undo ticks it again.
Future<void> untickPlanningTodo(
  BuildContext context,
  WidgetRef ref,
  String relationshipId,
  PlanningTodo t,
) async {
  final holds = ref.read(
    planningTodoHoldsProvider((
      relationshipId: relationshipId,
      done: true,
    )).notifier,
  );
  if (holds.isHeld(t.id)) return;
  final provider = planningDoneTodosProvider(relationshipId);
  final notifier = ref.read(provider.notifier);
  final seq = holds.hold(
    t,
    listed: ref.read(provider).valueOrNull?.todos ?? const [],
  );
  ref.read(hapticsProvider).selection(); // the checklist's untick
  holds.releaseAfter(t.id, seq, planningTodoTickHold);
  final l = AppLocalizations.of(context)!;
  try {
    await notifier.untick(t);
  } on PlanningNotFound catch (e) {
    holds.release(t.id, seq: seq);
    if (context.mounted) showPlanningError(context, e);
    return;
  } catch (e) {
    holds.restore(t.id, seq: seq);
    if (context.mounted) showPlanningError(context, e);
    return;
  }
  if (!context.mounted) return;
  context.showInfoSnackbar(
    l.todos_unticked,
    actionLabel: l.todos_undo,
    onAction: () async {
      holds.restore(t.id, seq: seq);
      try {
        await notifier.retick(t);
      } catch (e) {
        if (context.mounted) showPlanningError(context, e);
      }
    },
  );
}

/// A Done row's line: who ticked it (you, the partner by first name, or
/// "your partner" when their name is blank or a phone number; "Ticked off"
/// when unknown) and the day, short this year.
String planningTodoTickedLine(
  AppLocalizations l,
  PlanningTodo t, {
  required String me,
  required List<PlanningMember> members,
  required DateTime today,
}) {
  final by = t.checkedBy;
  final name = planningTodoTickerFirstName(t, members);
  final at = t.checkedAt;
  return MyDateFormat.join([
    if (by == null)
      l.todos_ticked
    else if (by == me)
      l.todos_tickedByYou
    else if (name != null)
      l.todos_tickedBy(name)
    else
      l.todos_tickedByPartner,
    if (at != null)
      at.year == today.year
          ? MyDateFormat.toDateShort(at)
          : MyDateFormat.toDate(at),
  ]);
}

/// Saves a new owner and due date for [t] from a To-dos list's row actions
/// (the screen or the Planning home's card); [PlanningTodosController.edit]
/// refreshes the list after. A partner's change first gets the checklist's
/// calm line; anything else, showPlanningError. Never for a bill.
Future<void> editPlanningTodo(
  BuildContext context,
  WidgetRef ref,
  String relationshipId,
  PlanningTodo t, {
  required String? assignedTo,
  required DateTime? dueDate,
}) async {
  if (t.isBill) return;
  try {
    await ref
        .read(planningTodosProvider(relationshipId).notifier)
        .edit(t, assignedTo: assignedTo, dueDate: dueDate);
  } on PlanningStaleVersion {
    if (context.mounted) context.showInfoSnackbar(planningItemChangedMessage(context));
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
  }
}

/// Accept or Hand back on a To-dos row's ask; errors as [editPlanningTodo].
Future<void> answerPlanningTodoAsk(
  BuildContext context,
  WidgetRef ref,
  String relationshipId,
  PlanningTodo t, {
  required bool accept,
  String? note,
}) async {
  try {
    await ref
        .read(planningTodosProvider(relationshipId).notifier)
        .answerAsk(t, accept: accept, note: note);
  } on PlanningStaleVersion {
    if (context.mounted) context.showInfoSnackbar(planningItemChangedMessage(context));
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
  }
}

/// Long-press "Edit details" on a To-dos row (the screen or the Planning
/// home's card): the item is read fresh from its plan, the shared details
/// sheet opens on it, and Save goes through
/// [PlanningTodosController.editDetails]. A partner's change first gets the
/// checklist's calm line; anything else, showPlanningError. Never a bill.
Future<void> editPlanningTodoDetails(
  BuildContext context,
  WidgetRef ref,
  String relationshipId,
  PlanningTodo t, {
  required List<PlanningMember> members,
  required String me,
}) async {
  if (t.isBill) return;
  final todos = ref.read(planningTodosProvider(relationshipId).notifier);
  try {
    final item = await todos.loadItem(t);
    if (!context.mounted) return;
    final edit = await showPlanningItemDetails(
      context,
      relationshipId: relationshipId,
      item: item,
      members: members,
      meId: me,
      asks: true,
    );
    if (edit == null) return;
    await todos.editDetails(t, item, edit);
  } on PlanningStaleVersion {
    if (context.mounted) context.showInfoSnackbar(planningItemChangedMessage(context));
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
  }
}

/// Every open to-do across the couple's plans: Mine (yours and unassigned
/// ones), Both of us, or Overdue; and Done, what was ticked off in the last
/// 30 days (no Done tab on a server without its read). Tick one off in
/// place; tap one to open its plan. Dated Home & bills lines (bills) show
/// too, without a tick box.
class PlanningTodosScreen extends ConsumerStatefulWidget {
  const PlanningTodosScreen({
    super.key,
    required this.relationshipId,
    this.initialFilter = PlanningTodoFilter.mine,
  });

  final String relationshipId;
  final PlanningTodoFilter initialFilter;

  @override
  ConsumerState<PlanningTodosScreen> createState() =>
      _PlanningTodosScreenState();
}

class _PlanningTodosScreenState extends ConsumerState<PlanningTodosScreen> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final provider = planningTodosProvider(widget.relationshipId);
    // Watched, not read: an unwatched read is always "loading", so quiet.
    final quiet = ref.watch(isQuietProvider);
    void sayRefreshFailed(AsyncValue<Object?>? prev, AsyncValue<Object?> next) {
      if (next.hasError && next.hasValue && !(prev?.hasError ?? false)) {
        context.showInfoSnackbar(
          planningErrorText(AppLocalizations.of(context)!, mapPlanningError(next.error!)),
        );
      }
    }

    ref.listen(provider, sayRefreshFailed);
    // Done loads with the screen; a server without its read has no tab.
    // Its background reads (after a tick) never say a failure: only a pull
    // to refresh on Done does (review I1), so Undo is never covered.
    final done = ref.watch(planningDoneTodosProvider(widget.relationshipId));
    final showDone = !(done.hasValue && done.value == null);
    // Round 4: Today and Upcoming, and the couple's tab takes their name.
    final r4 = ref.watch(planningWorkspaceR4OnProvider);
    final filters = planningTodoFiltersShown(r4: r4);
    final coupleName = coupleLabel(
      ref.watch(coupleNameProvider(widget.relationshipId)).valueOrNull,
    );
    return Scaffold(
      backgroundColor: colorScheme.neutral,
      appBar: CircleAppBar(
        backgroundColor: Colors.transparent,
        centerTitle: false,
        title: Text(
          l.todos_title,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface.withValues(alpha: 0.8),
          ),
        ),
      ),
      body: ref
          .watch(provider)
          .when(
            skipLoadingOnReload: true,
            // A refetch that fails while the list is showing keeps the list
            // (a calm snackbar says so, below); only a first load shows
            // the error state.
            skipError: true,
            loading: () => PlanningEntriesSkeleton(label: l.todos_loading),
            error:
                (e, _) => PlanningErrorState(
                  error: e,
                  onRetry: () => ref.invalidate(provider),
                ),
            // The app's tab bar, as the journals and the guide (owner
            // 2026-12-04): Mine, Both of us, Overdue, then Done.
            data:
                (todos) => TabsWithContent(
                  // The journals' height (48.h), but never under a 48dp
                  // target on a short phone.
                  tabHeight: math.max(kMinInteractiveDimension, 48.h),
                  // A view hidden with the flag off falls back to Mine.
                  initialIndex: math.max(0, filters.indexOf(widget.initialFilter)),
                  // Never squeezed (owner 2026-12-04): each tab keeps its
                  // full label and icon; the bar scrolls, and a tapped tab
                  // scrolls into view.
                  scrollable: true,
                  showContent: true,
                  tabs: [
                    for (final f in filters)
                      AppTabItem(
                        label:
                            r4 && f == PlanningTodoFilter.couple
                                ? coupleName
                                : _label(l, f),
                        icon: _icon(f),
                        content: _tab(context, l, todos, f, quiet: quiet),
                      ),
                    if (showDone)
                      AppTabItem(
                        label: l.todos_filterDone,
                        icon: Icons.task_alt_rounded,
                        content: _doneTab(context, l, done),
                      ),
                  ],
                ),
          ),
    );
  }

  EdgeInsets _padding(BuildContext context) => AppContentWidth.padded(
    context,
    const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.xl),
  );

  static String _label(AppLocalizations l, PlanningTodoFilter f) =>
      switch (f) {
        PlanningTodoFilter.mine => l.todos_filterMine,
        PlanningTodoFilter.couple => l.todos_filterCouple,
        PlanningTodoFilter.today => l.todos_filterToday,
        PlanningTodoFilter.upcoming => l.todos_filterUpcoming,
        PlanningTodoFilter.overdue => l.todos_filterOverdue,
      };

  static IconData _icon(PlanningTodoFilter f) => switch (f) {
    PlanningTodoFilter.mine => Icons.person_outline_rounded,
    PlanningTodoFilter.couple => Icons.people_outline_rounded,
    PlanningTodoFilter.today => Icons.today_rounded,
    PlanningTodoFilter.upcoming => Icons.date_range_rounded,
    PlanningTodoFilter.overdue => Icons.schedule_rounded,
  };

  /// One tab: its to-dos, pulled down to refresh.
  Widget _tab(
    BuildContext context,
    AppLocalizations l,
    PlanningTodos todos,
    PlanningTodoFilter filter, {
    required bool quiet,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final provider = planningTodosProvider(widget.relationshipId);
    return RefreshIndicator(
      onRefresh: () async {
        try {
          ref.invalidate(provider);
          await ref.read(provider.future);
        } on Object {
          // Said by the listener in build; the list stays.
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: _padding(context),
        children: [
          _list(context, l, todos, filter, quiet: quiet),
          if (todos.truncated)
            Padding(
              padding: const EdgeInsets.all(Spacing.md),
              child: Text(
                l.todos_truncated,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _list(
    BuildContext context,
    AppLocalizations l,
    PlanningTodos todos,
    PlanningTodoFilter filter, {
    required bool quiet,
  }) {
    final me = ref.watch(planningCurrentUserIdProvider) ?? '';
    final workspaceOn = ref.watch(planningWorkspaceOnProvider);
    final r4 = ref.watch(planningWorkspaceR4OnProvider);
    final coupleName = coupleLabel(
      ref.watch(coupleNameProvider(widget.relationshipId)).valueOrNull,
    );
    final today = ref.watch(planningTodayProvider);
    // A ticked row stays, ticked, until its moment is over (tickPlanningTodo).
    final holds = ref.watch(
      planningTodoHoldsProvider((
        relationshipId: widget.relationshipId,
        done: false,
      )),
    );
    final shown = planningTodosFor(
      planningTodosWithHolds(todos.todos, holds),
      filter,
      me: me,
      today: today,
    );
    if (shown.isEmpty) {
      return PlanningEmptyState(
        icon: Icons.checklist_rounded,
        message: switch (filter) {
          PlanningTodoFilter.mine => l.todos_emptyMine,
          PlanningTodoFilter.couple => l.todos_emptyCouple,
          PlanningTodoFilter.today => l.todos_emptyToday,
          PlanningTodoFilter.upcoming => l.todos_emptyUpcoming,
          PlanningTodoFilter.overdue => l.todos_emptyOverdue,
        },
        detail: switch (filter) {
          PlanningTodoFilter.today ||
          PlanningTodoFilter.upcoming => l.todos_emptyDatedDetail,
          _ => l.todos_emptyDetail,
        },
      );
    }
    // Round 4: Upcoming groups its rows under a header per day.
    final headers = <int, DateTime>{};
    if (r4 && filter == PlanningTodoFilter.upcoming) {
      var i = 0;
      for (final g in planningTodosByDay(shown)) {
        headers[i] = g.day;
        i += g.todos.length;
      }
    }
    final card = CardInkWell(
      key: const ValueKey('planning-todos-list'),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      // Rows leave (and come back) as the notes and checklists do.
      child: AnimatedKeyedColumn(
        children: [
          for (var i = 0; i < shown.length; i++) ...[
            if (headers[i] case final day?)
              _dayHeader(context, l, day, today),
            PlanningTodoRow(
              key: ValueKey('todo-${shown[i].id}'),
              todo: shown[i],
              ticked: holds.containsKey(shown[i].id),
              assignee: planningTodoAssignee(
                shown[i],
                me: me,
                members: todos.members,
                coupleName: coupleName,
                you: l.todos_assigneeYou,
                partner: l.todos_assigneePartner,
                yourTurn: r4 ? l.todos_yourTurn : null,
                partnerTurn: r4 ? l.todos_partnerTurn : null,
              ),
              today: today,
              last: i == shown.length - 1,
              // A bill can't be ticked from the list; it opens its plan. A
              // row on its way out can't be ticked again.
              onTick:
                  shown[i].isBill || holds.containsKey(shown[i].id)
                      ? null
                      : (origin) => tickPlanningTodo(
                        context,
                        ref,
                        widget.relationshipId,
                        shown[i],
                        origin: origin,
                        quiet: quiet,
                      ),
              onOpen:
                  () => openPlanningTodo(
                    context,
                    widget.relationshipId,
                    shown[i],
                  ),
              // Long-press: a new date or owner, or the details sheet (never
              // on a bill, nor on a row on its way out).
              members: todos.members,
              me: me,
              details: workspaceOn,
              onAnswer:
                  (accept, note) => answerPlanningTodoAsk(
                    context,
                    ref,
                    widget.relationshipId,
                    shown[i],
                    accept: accept,
                    note: note,
                  ),
              onEditDetails:
                  holds.containsKey(shown[i].id) || !workspaceOn
                      ? null
                      : () => editPlanningTodoDetails(
                        context,
                        ref,
                        widget.relationshipId,
                        shown[i],
                        members: todos.members,
                        me: me,
                      ),
              onEdit:
                  holds.containsKey(shown[i].id)
                      ? null
                      : ({required assignedTo, required dueDate}) =>
                          editPlanningTodo(
                            context,
                            ref,
                            widget.relationshipId,
                            shown[i],
                            assignedTo: assignedTo,
                            dueDate: dueDate,
                          ),
            ),
          ],
        ],
      ),
    );
    // AnimatedKeyedColumn eases the card shut (at once with reduce motion).
    return card;
  }

  /// An Upcoming day's header ("Tomorrow", "Tue, 8 Dec"), keyed by its
  /// date so the list's motion keeps it in place.
  Widget _dayHeader(
    BuildContext context,
    AppLocalizations l,
    DateTime day,
    DateTime today,
  ) {
    final ymd =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    return Padding(
      key: ValueKey('upcoming-day-$ymd'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        Spacing.md,
        Spacing.sm,
        Spacing.md,
        Spacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          planningUpcomingDayLabel(day, today: today, tomorrow: l.todos_tomorrow),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  /// The Done tab: its own read (loaded with the screen), the Planning
  /// skeleton, a calm error with Retry, pulled down to refresh.
  Widget _doneTab(
    BuildContext context,
    AppLocalizations l,
    AsyncValue<PlanningTodos?> done,
  ) {
    final provider = planningDoneTodosProvider(widget.relationshipId);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return done.when(
      skipLoadingOnReload: true,
      skipError: true,
      loading: () => PlanningEntriesSkeleton(label: l.todos_loading),
      error:
          (e, _) => PlanningErrorState(
            error: e,
            onRetry: () => ref.invalidate(provider),
          ),
      data:
          (d) => RefreshIndicator(
            onRefresh: () async {
              try {
                ref.invalidate(provider);
                await ref.read(provider.future);
              } on Object catch (e) {
                // The user asked: say it calmly; the list stays.
                if (context.mounted) {
                  context.showInfoSnackbar(
                    planningErrorText(AppLocalizations.of(context)!, mapPlanningError(e)),
                  );
                }
              }
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: _padding(context),
              children: [
                if (d != null) _doneList(context, l, d),
                if (d?.truncated ?? false)
                  Padding(
                    padding: const EdgeInsets.all(Spacing.md),
                    child: Text(
                      l.todos_doneTruncated,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
    );
  }

  /// Done's rows, ticked, newest first: tap opens the plan, long-press only
  /// Open plan, the box unticks (untickPlanningTodo).
  Widget _doneList(BuildContext context, AppLocalizations l, PlanningTodos d) {
    final me = ref.watch(planningCurrentUserIdProvider) ?? '';
    final today = ref.watch(planningTodayProvider);
    // An unticked row stays, its box clear, until it leaves.
    final holds = ref.watch(
      planningTodoHoldsProvider((
        relationshipId: widget.relationshipId,
        done: true,
      )),
    );
    final shown = planningTodosWithHolds(d.todos, holds);
    if (shown.isEmpty) {
      return PlanningEmptyState(
        icon: Icons.task_alt_rounded,
        message: l.todos_emptyDone,
      );
    }
    return CardInkWell(
      key: const ValueKey('planning-done-list'),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: AnimatedKeyedColumn(
        children: [
          for (var i = 0; i < shown.length; i++)
            PlanningTodoRow(
              key: ValueKey('done-${shown[i].id}'),
              todo: shown[i],
              assignee: '',
              today: today,
              last: i == shown.length - 1,
              ticked: !holds.containsKey(shown[i].id),
              infoLine: planningTodoTickedLine(
                l,
                shown[i],
                me: me,
                members: d.members,
                today: today,
              ),
              onTick:
                  holds.containsKey(shown[i].id)
                      ? null
                      : (_) => untickPlanningTodo(
                        context,
                        ref,
                        widget.relationshipId,
                        shown[i],
                      ),
              onOpen:
                  () => openPlanningTodo(
                    context,
                    widget.relationshipId,
                    shown[i],
                  ),
            ),
        ],
      ),
    );
  }
}
