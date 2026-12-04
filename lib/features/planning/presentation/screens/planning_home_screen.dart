import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'dart:async';

import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/flags/journal_onboarding_flag.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:flutter/semantics.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/app_tabs.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/couple_map/presentation/screens/couple_map_screen.dart';
import 'package:attune/features/location/presentation/providers/presence_providers.dart';
import 'package:attune/features/together/presentation/screens/together_screen.dart';
import 'package:attune/home/widgets/tabs_with_content.dart';
import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/data/couples_journal_docs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/planning_models.dart';
import '../../data/planning_partner_ticks.dart';
import '../../data/planning_setup.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../widgets/category_editor_sheet.dart';
import '../widgets/planning_skeletons.dart';
import '../widgets/planning_recent.dart';
import '../widgets/planning_todos_card.dart';
import 'planning_category_screen.dart';
import 'planning_entry_screen.dart';
import 'planning_recent_screen.dart';
import 'planning_setup_flow.dart';
import 'planning_todos_screen.dart';

/// Journal onboarding Spec 2: where the journal is before its first home
/// read (the read that seeds the starters).
enum _SetupGate { loading, setup, failed, open }

/// Planning's tabs, in order (the Map tab exists only with the flag on).
enum PlanningHomeTab { planning, calendar, map }

/// `?tab=` from a link: anything unknown opens Planning's first tab.
PlanningHomeTab planningTabFromQuery(String? value) =>
    PlanningHomeTab.values.asNameMap()[value] ?? PlanningHomeTab.planning;

class PlanningHomeScreen extends ConsumerStatefulWidget {
  const PlanningHomeScreen({
    super.key,
    required this.relationshipId,
    this.initialTab = PlanningHomeTab.planning,
  });
  final String relationshipId;

  /// Where to open: the distance widget opens Map (widget spec §6.5).
  final PlanningHomeTab initialTab;

  @override
  ConsumerState<PlanningHomeScreen> createState() => _PlanningHomeScreenState();
}

class _PlanningHomeScreenState extends ConsumerState<PlanningHomeScreen> {
  bool _showHidden = false;
  bool _openedInitialTab = false;

  /// Journal onboarding Spec 2: the setup question is answered for this
  /// visit (not needed, finished, skipped, or the flag is off), so the
  /// journal reads its home.
  bool _setupPassed = false;

  /// A one-time line at the top of the journal: "Your journal is ready.",
  /// or "`<Name>` set up your journal" for the partner who didn't.
  String? _setupNote;

  /// With journal_onboarding on, the setup is asked about BEFORE the first
  /// home read: get_planning_setup never seeds, the home read does, and
  /// starters are add-only. Loading: the journal's skeleton. A failed read
  /// (offline, a timeout) shows the journal's calm error, whose Retry asks
  /// the setup again and nothing else (review C1). Only a server without
  /// get_planning_setup (planningSetupMissingOnServer) opens the journal as
  /// before Spec 2. A flag that can't be read with nothing known is not
  /// "off" either: the same Retry, which reads the flag again first (final
  /// review I-1).
  _SetupGate _setupGate() {
    if (_setupPassed) return _SetupGate.open;
    final flag = ref.watch(journalOnboardingEnabledProvider);
    if (!flag.hasValue) {
      if (flag.isLoading) return _SetupGate.loading;
      return _SetupGate.failed;
    }
    if (flag.value != true) return _passSetup();
    final setup = ref.watch(planningSetupProvider(widget.relationshipId));
    if (setup.isLoading) return _SetupGate.loading;
    final status = setup.valueOrNull;
    if (setup.hasError) {
      if (planningSetupMissingOnServer(setup.error!)) return _passSetup();
      return _SetupGate.failed;
    }
    if (status == null) return _SetupGate.loading;
    if (status.needsSetup) return _SetupGate.setup;
    if (status.setUpByPartner) _tellOnce(status);
    return _passSetup();
  }

  /// What the failed gate says: the flag's error while it is unknown, else
  /// the setup read's.
  Object _setupGateError() {
    final flag = ref.read(journalOnboardingEnabledProvider);
    if (!flag.hasValue && flag.hasError) return flag.error!;
    return ref.read(planningSetupProvider(widget.relationshipId)).error!;
  }

  _SetupGate _passSetup() {
    _setupPassed = true;
    return _SetupGate.open;
  }

  PlanningSetupSeenStore? _seenStore() {
    final userId = ref.read(planningCurrentUserIdProvider);
    if (userId == null) return null;
    try {
      return PlanningSetupSeenStore(
        ref.read(sharedPreferencesProvider),
        userId: userId,
      );
    } catch (_) {
      return null; // no stored settings (a bare test host): never said
    }
  }

  /// "`<Name>` set up your journal", once per account and couple on this
  /// phone.
  void _tellOnce(PlanningSetupStatus status) {
    final store = _seenStore();
    if (store == null || store.seen(widget.relationshipId)) return;
    unawaited(store.markSeen(widget.relationshipId));
    _setupNote = _byLine(status);
    _announceNote();
  }

  String _byLine(PlanningSetupStatus status) {
    final loc = AppLocalizations.of(context)!;
    final name = status.byName;
    return name == null
        ? loc.planningSetup_alreadySetUp
        : loc.planningSetup_setUpBy(name);
  }

  void _announceNote() {
    final note = _setupNote;
    if (note == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) SemanticsService.announce(note, Directionality.of(context));
    });
  }

  /// The setup's Finish or Skip setup answered: the journal opens (its
  /// first home read seeds). Finishing says the journal is ready; the
  /// partner getting there first says who did (and counts as told).
  void _onSetupFinished(PlanningSetupStatus status) {
    final loc = AppLocalizations.of(context)!;
    String? note;
    if (status.setUpByPartner) {
      note = _byLine(status);
      unawaited(_seenStore()?.markSeen(widget.relationshipId));
    } else if (status.completed) {
      note = loc.planningSetup_ready;
    }
    setState(() {
      _setupPassed = true;
      _setupNote = note;
    });
    _announceNote();
    // Finishing it oneself is a moment (owner 2026-12-04): a firm tap and
    // the app's petals, as a ticked to-do; no petals while quiet or with
    // reduce motion. Skipping, or the partner getting there first, is not.
    if (status.completed && !status.setUpByPartner) {
      ref.read(hapticsProvider).medium();
      if (!_quiet) showPetalBloom(context, origin: const Offset(0.5, 0.3));
    }
  }

  /// Quiet for a while, watched in build (an unwatched read is "loading",
  /// so quiet).
  bool _quiet = true;

  /// Partner ticks (plan 2026-12-04-planning-partner-ticks): asked once per
  /// visit, after the setup and the first home read with data.
  bool _partnerTicksAsked = false;

  /// Planning home is the screen on top (not under the map or a plan). No
  /// route (a bare host) counts as on top.
  bool get _onTop => ModalRoute.isCurrentOf(context) != false;

  /// The first home read has data: once per visit, what the partner ticked
  /// off since this account last saw it. A nicety, so any failure (an older
  /// server, offline) shows nothing. Only while Planning home is on top
  /// (review I-1): under the map or a plan it waits, and build (which
  /// depends on the route being current) asks again on the way back.
  void _askPartnerTicksOnce() {
    if (_partnerTicksAsked) return;
    _partnerTicksAsked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_onTop) {
        _partnerTicksAsked = false;
        return;
      }
      unawaited(_showPartnerTicks());
    });
  }

  Future<void> _showPartnerTicks() async {
    final repo = ref.read(planningRepositoryProvider);
    final PlanningPartnerTicks ticks;
    try {
      ticks = await repo.listPartnerTicks(widget.relationshipId);
    } catch (_) {
      return;
    }
    if (!mounted) return;
    // Left Planning home while it read: nothing shown or marked; asked
    // again on the way back.
    if (!_onTop) {
      _partnerTicksAsked = false;
      return;
    }
    final until = ticks.until;
    if (ticks.count <= 0 || ticks.ticks.isEmpty || until == null) {
      return;
    }
    final loc = AppLocalizations.of(context)!;
    final name = ticks.partnerFirstName;
    final String message;
    if (ticks.count == 1) {
      final task = shortenPartnerTickTask(ticks.ticks.first.text);
      message = name == null
          ? loc.partnerTicks_oneUnnamed(task)
          : loc.partnerTicks_one(name, task);
    } else {
      message = name == null
          ? loc.partnerTicks_manyUnnamed(ticks.count)
          : loc.partnerTicks_many(name, ticks.count);
    }
    // The same moment as ticking one off oneself: a firm tap and the
    // petals (none while quiet; showPetalBloom skips them with reduce
    // motion). The snackbar is announced (a live region).
    ref.read(hapticsProvider).medium();
    if (!_quiet) showPetalBloom(context, origin: const Offset(0.5, 0.3));
    final entryId = ticks.onlyEntryId;
    context.showInfoSnackbar(
      message,
      actionLabel: entryId == null ? null : loc.partnerTicks_see,
      onAction: entryId == null ? null : () => _openTickedPlan(entryId),
    );
    try {
      await repo.markPartnerTicksSeen(widget.relationshipId, until);
    } catch (_) {}
  }

  /// See: the plan, opened as a Recent row opens one. Not from another
  /// screen (the snackbar outlives a push): no second plan (review M-3).
  void _openTickedPlan(String entryId) {
    if (!mounted || !_onTop) return;
    Navigator.of(context).push(
      planningRoute(
        PlanningEntryScreen(
          relationshipId: widget.relationshipId,
          entryId: entryId,
        ),
      ),
    );
  }

  /// Each controller TabsWithContent hands over (a new one when the Map tab
  /// appears with the flag): watch it for Map, then honour [initialTab].
  void _onController(TabController controller) {
    controller.addListener(() => _onTabSettled(controller));
    _openInitialTab(controller);
  }

  /// Where to come back to when the map closes.
  int _lastPageIndex = 0;
  bool _openingMap = false;

  /// The Map tab is a door, not a page (owner, 2026-10-16): when the tabs
  /// settle on it, by swipe or tap, the map opens full screen and the tabs
  /// snap back underneath to where they were. A half swipe that bounces
  /// back never settles there, so it opens nothing.
  void _onTabSettled(TabController controller) {
    if (controller.indexIsChanging) return;
    final mapIndex = PlanningHomeTab.map.index;
    if (controller.index != mapIndex) {
      _lastPageIndex = controller.index;
      return;
    }
    if (controller.length <= mapIndex || _openingMap) return;
    _openingMap = true;
    final back = _lastPageIndex;
    final open = openCoupleMap(context, widget.relationshipId);
    // Next frame, once a swipe's scroll has finished: TabBarView ignores an
    // instant index jump while its page is still settling (the underline
    // moved but the page stayed on Map). A 1 ms animation it does follow,
    // hidden under the map sliding in.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      controller.animateTo(back, duration: const Duration(milliseconds: 1));
    });
    unawaited(open.whenComplete(() => _openingMap = false));
  }

  /// The Map tab appears once the flag loads, so this waits for a
  /// controller that has it (TabsWithContent hands over each new one). Map
  /// opens full screen over the journal, once.
  void _openInitialTab(TabController controller) {
    if (_openedInitialTab) return;
    final index = widget.initialTab.index;
    if (index == 0) {
      _openedInitialTab = true;
      return;
    }
    if (index < controller.length) {
      _openedInitialTab = true;
      if (widget.initialTab == PlanningHomeTab.map) {
        unawaited(openCoupleMap(context, widget.relationshipId));
      } else {
        controller.index = index;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _reportTimezone();
  }

  /// Countdown pushes arrive at 08:00 in this zone. Best effort: a zone the
  /// server doesn't know (or no network) leaves the last one, else UTC.
  Future<void> _reportTimezone() async {
    try {
      final tz = await ref.read(planningDeviceTimezoneProvider.future);
      if (tz == null || !mounted) return;
      await ref
          .read(planningRepositoryProvider)
          .setTimezone(widget.relationshipId, tz);
    } catch (_) {}
  }

  void _refresh() {
    // Before the setup has passed, only the setup is asked again: a home
    // read now would seed the starters before it answers (review C1).
    if (!_setupPassed) {
      // An unknown flag is read again first (final review I-1).
      if (!ref.read(journalOnboardingEnabledProvider).hasValue) {
        ref.invalidate(journalOnboardingEnabledProvider);
      }
      ref.invalidate(planningSetupProvider(widget.relationshipId));
      return;
    }
    ref.invalidate(planningHomeProvider(widget.relationshipId));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    } finally {
      _refresh();
    }
  }

  Future<void> _create() async {
    // The gallery hides ideas the couple has (by key or by name), so each
    // chooser starts from the server, never a list cached before the last
    // create. Invalidating here, not after a create, keeps the closing sheet
    // from refetching and swapping its rows while it slides away.
    ref.invalidate(planningGalleryProvider(widget.relationshipId));
    final choice = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NewCategoryChooser(relationshipId: widget.relationshipId),
    );
    if (choice == null || !mounted) return;
    if (choice != _blankCategory) {
      return _run(
        () => ref
            .read(planningRepositoryProvider)
            .createCategoryFromGallery(
              id: const Uuid().v4(),
              relationshipId: widget.relationshipId,
              key: choice,
            ),
      );
    }
    final draft = await showCategoryEditorSheet(context);
    if (draft == null || !mounted) return;
    await _run(
      () => ref
          .read(planningRepositoryProvider)
          .createCategory(
            id: const Uuid().v4(),
            relationshipId: widget.relationshipId,
            name: draft.name,
            icon: draft.icon,
            color: draft.color,
          ),
    );
  }

  Future<void> _move(List<PlanningCategory> visible, int from, int to) async {
    final list = [...visible];
    final moving = list.removeAt(from);
    list.insert(to, moving);
    await _run(
      () => ref
          .read(planningRepositoryProvider)
          .moveCategory(moving.id, afterId: to == 0 ? null : list[to - 1].id),
    );
  }

  void _open(PlanningCategory c) => Navigator.of(context).push(
    planningRoute(
      PlanningCategoryScreen(
        relationshipId: widget.relationshipId,
        category: c,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // Planning, the couple's Together calendar (embedded, so it has no app
    // bar of its own), and — behind couple_map_enabled — the couple map.
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // The journal's guide; Planning's own page is under its Related tab.
    final docs = CouplesJournalDocs();
    final mapEnabled = ref.watch(coupleMapEnabledProvider).valueOrNull ?? false;
    final gate = _setupGate();
    _quiet = ref.watch(isQuietProvider);
    // Rebuilt when Planning home is on top again (the map or a plan
    // closed), so partner ticks that waited are asked for (review I-1).
    ModalRoute.isCurrentOf(context);
    if (gate == _SetupGate.setup) {
      return PlanningSetupFlow(
        relationshipId: widget.relationshipId,
        onFinished: _onSetupFinished,
      );
    }

    return Scaffold(
      appBar: CircleAppBar(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        // The couple's journal, by their chosen name ("Couples journal"
        // until they choose one).
        title: Text(
          coupleJournalTitle(
            ref.watch(coupleNameProvider(widget.relationshipId)).valueOrNull,
          ),
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface.withOpacity(0.8),
          ),
        ),

        actions: [
          CircleIconButton(
            icon: Icons.notes_rounded,
            tooltip: 'About the couples journal',
            onPressed: () {
              BottomSheetUtils.showDocumentationBottomSheet(
                context: context,
                showButtons: false,
                widget: DocumentationTabView(
                  module: docs,
                  showDocumentationFirst: true,
                ),
              );
            },
          ),
        ],
      ),
      body: gate == _SetupGate.loading
          ? const PlanningCategoriesSkeleton()
          : gate == _SetupGate.failed
          ? PlanningErrorState(error: _setupGateError(), onRetry: _refresh)
          : TabsWithContent(
        tabs: [
          AppTabItem(
            label: 'Planning',
            icon: Icons.checklist_rounded,
            content: _categories(context),
          ),
          const AppTabItem(
            label: 'Calendar',
            icon: Icons.calendar_month_rounded,
            // The couple's Together hub (Together plan 1b R1).
            content: TogetherScreen(embedded: true),
          ),
          if (mapEnabled)
            AppTabItem(
              label: 'Map',
              icon: Icons.map_outlined,
              // Seen only mid-swipe: the map opens as the swipe settles.
              content: const _MapPeek(),
            ),
        ],
        initialIndex: 0,
        onControllerCreated: _onController,
        scrollable: false,
        showContent: true,
        // Switching back to a tab shows it as it was (no reload); its data
        // keeps refreshing from change signals while it's hidden.
        keepTabsAlive: true,
      ),
    );
  }

  Widget _categories(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final async = ref.watch(planningHomeProvider(widget.relationshipId));
    return async.when(
      skipLoadingOnReload: true,
      loading: () => const PlanningCategoriesSkeleton(),
      error: (e, _) => PlanningErrorState(error: e, onRetry: _refresh),
      data: (cats) {
        _askPartnerTicksOnce();
        final visible = [
          for (final c in cats)
            if (!c.hidden) c,
        ];
        final hidden = [
          for (final c in cats)
            if (c.hidden) c,
        ];
        return RefreshIndicator(
          onRefresh: () {
            ref.invalidate(planningRecentProvider(widget.relationshipId));
            ref.invalidate(planningTodosProvider(widget.relationshipId));
            return ref.refresh(
              planningHomeProvider(widget.relationshipId).future,
            );
          },
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            // What they were just working on, then their to-dos (owner
            // 2026-12-03: under Recent, as their plans show there too),
            // across every category.
            header: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_setupNote case final note?)
                  _SetupNote(note: note),
                PlanningRecentSection(
                  relationshipId: widget.relationshipId,
                  onSeeAll:
                      () => Navigator.of(context).push(
                        planningRoute(
                          PlanningRecentScreen(
                            relationshipId: widget.relationshipId,
                          ),
                        ),
                      ),
                ),
                PlanningTodosCard(
                  relationshipId: widget.relationshipId,
                  onSeeAll:
                      () => Navigator.of(context).push(
                        planningRoute(
                          PlanningTodosScreen(
                            relationshipId: widget.relationshipId,
                          ),
                        ),
                      ),
                ),
              ],
            ),
            padding: AppContentWidth.padded(
              context,
              const EdgeInsets.symmetric(
                vertical: Spacing.sm,
                horizontal: Spacing.md,
              ),
            ),
            itemCount: visible.length,
            onReorder:
                (from, to) => _move(visible, from, to > from ? to - 1 : to),
            itemBuilder:
                (context, i) => ReorderableDelayedDragStartListener(
                  key: ValueKey(visible[i].id),
                  index: i,
                  child: _CategoryTile(
                    category: visible[i],
                    onOpen: () => _open(visible[i]),
                    onMoveUp: i == 0 ? null : () => _move(visible, i, i - 1),
                    onMoveDown:
                        i == visible.length - 1
                            ? null
                            : () => _move(visible, i, i + 1),
                    onHide:
                        () => _run(
                          () => ref
                              .read(planningRepositoryProvider)
                              .setCategoryHidden(visible[i].id, hidden: true),
                        ),
                  ),
                ),
            footer: Column(
              children: [
                if (hidden.isNotEmpty) ...[
                  InfoRowWidget(
                    padding: _rowPadding,
                    icon:
                        _showHidden
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                    title: 'Hidden (${hidden.length})',
                    subtitle: '',
                    showDivider: false,
                    disableTrailing: true,
                    onTap: () => setState(() => _showHidden = !_showHidden),
                  ),
                  if (_showHidden)
                    for (final c in hidden)
                      _CategoryTile(
                        category: c,
                        onOpen: () => _open(c),
                        onUnhide:
                            () => _run(
                              () => ref
                                  .read(planningRepositoryProvider)
                                  .setCategoryHidden(c.id, hidden: false),
                            ),
                      ),
                ],
                Gap(Spacing.lg),
                InfoRowWidget(
                  padding: _rowPadding,
                  icon: Icons.add_rounded,
                  title: 'New category',
                  subtitle: '',
                  showDivider: false,
                  disableTrailing: true,
                  onTap: _create,
                ),
                const Gap(Spacing.xl),
                // What both partners should know about a shared journal.
                SemanticContainerWidget(
                  title: 'Shared by both of you',
                  content:
                      'Everything here is shared: either of you can add, edit or delete any plan, and you both see every change. For thoughts just for you, use your Reflection Journal — only you can see it.',
                  icon: Icons.people_outline,
                  backgroundColor: colorScheme.warning.withValues(alpha: 0.1),
                  borderColor: colorScheme.warning,
                  iconColor: colorScheme.warning,
                  textTheme: Theme.of(context).textTheme,
                ),
                const Gap(Spacing.md),
                SemanticContainerWidget(
                  title: 'Done with a plan?',
                  content:
                      'Mark it done, or choose "Put away gently" in its menu to archive it quietly — no one is notified, its reminders stop, and Reopen brings it back.',
                  icon: Icons.lightbulb_outline,
                  backgroundColor: colorScheme.success.withValues(alpha: 0.1),
                  borderColor: colorScheme.success,
                  iconColor: colorScheme.success,
                  textTheme: Theme.of(context).textTheme,
                ),
                const Gap(Spacing.xl),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Journal onboarding Spec 2: the one-time line after the setup, in the
/// app's info box.
class _SetupNote extends StatelessWidget {
  const _SetupNote({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: SemanticContainerWidget(
        key: const ValueKey('planning-setup-note'),
        title: '',
        content: '',
        icon: Icons.check_circle_outline_rounded,
        backgroundColor: theme.colorScheme.success.withValues(alpha: 0.1),
        borderColor: theme.colorScheme.success,
        iconColor: theme.colorScheme.success,
        textTheme: theme.textTheme,
        child: Text(
          note,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

enum _CategoryAction { open, up, down, hide, unhide }

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.onOpen,
    this.onMoveUp,
    this.onMoveDown,
    this.onHide,
    this.onUnhide,
  });

  final PlanningCategory category;
  final VoidCallback onOpen;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback? onHide;
  final VoidCallback? onUnhide;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final n = category.entryCount;
    return CardInkWell(
      padding: const EdgeInsets.all(Spacing.sm),
      margin: EdgeInsets.only(bottom: .5.h),
      elevation: ElevationTokens.xs,
      child: InfoRowWidget(
        padding: _rowPadding,
        icon: planningIcon(category.icon),
        iconColor: colorScheme.background,
        backgroundColor: planningCategoryFill(context, category.color),
        // No Hero here (owner, 2026-10-16): with Recent at the top, the name
        // flying into the category screen looked wrong.
        title: category.name,
        subtitle: n == 1 ? '1 plan' : '$n plans',
        showDivider: false,
        onTap: onOpen,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (category.hasNew) const PlanningNewDot(),
            GlassMenuButton<_CategoryAction>(
              tooltip: 'More for ${category.name}',
              // PopupMenuButton's own icon and colour.
              icon: Icon(
                Icons.adaptive.more,
                color: IconTheme.of(context).color,
              ),
              onSelected:
                  (a) => switch (a) {
                    _CategoryAction.open => onOpen(),
                    _CategoryAction.up => onMoveUp?.call(),
                    _CategoryAction.down => onMoveDown?.call(),
                    _CategoryAction.hide => onHide?.call(),
                    _CategoryAction.unhide => onUnhide?.call(),
                  },
              itemBuilder:
                  (_) => [
                    const GlassMenuItem(
                      value: _CategoryAction.open,
                      label: 'Open',
                    ),
                    if (onMoveUp != null)
                      const GlassMenuItem(
                        value: _CategoryAction.up,
                        label: 'Move up',
                      ),
                    if (onMoveDown != null)
                      const GlassMenuItem(
                        value: _CategoryAction.down,
                        label: 'Move down',
                      ),
                    if (onHide != null)
                      const GlassMenuItem(
                        value: _CategoryAction.hide,
                        label: 'Hide',
                      ),
                    if (onUnhide != null)
                      const GlassMenuItem(
                        value: _CategoryAction.unhide,
                        label: 'Show again',
                      ),
                  ],
            ),
          ],
        ),
      ),
    );
  }
}

const _blankCategory = '';

/// Category rows are the app's InfoRowWidget; this is their list inset.
const _rowPadding = EdgeInsets.symmetric(
  horizontal: Spacing.md,
  vertical: Spacing.sm,
);

/// "+ New category": start blank, or from one of the couple's gallery ideas.
/// The server leaves out ideas the couple has and lists fitting ones first
/// (suggested); they go under "Suggested for you", the rest under "More
/// ideas". With nothing suggested it's one "Start from an idea" list.
class _NewCategoryChooser extends ConsumerWidget {
  const _NewCategoryChooser({required this.relationshipId});

  final String relationshipId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gallery = ref.watch(planningGalleryProvider(relationshipId));
    final theme = Theme.of(context);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.md,
        Spacing.md,
        Spacing.md,
        Spacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.labelLarge),
      ),
    );
    Widget idea(PlanningGalleryTemplate g) => InfoRowWidget(
      padding: _rowPadding,
      icon: planningIcon(g.icon),
      iconColor:
          theme.colorScheme.background, // ignore: deprecated_member_use
      backgroundColor: planningCategoryFill(context, g.color),
      title: g.name,
      subtitle: g.description,
      showDivider: false,
      showTrailingArrow: true,
      onTap: () => Navigator.pop(context, g.key),
    );
    const startFromAnIdea = 'Start from an idea';
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: Spacing.md),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.md,
                0,
                Spacing.md,
                Spacing.sm,
              ),
              child: Text('New category', style: theme.textTheme.titleLarge),
            ),
            InfoRowWidget(
              padding: _rowPadding,
              icon: Icons.add_rounded,
              title: 'Blank category',
              subtitle: 'Name it and build its template yourself',
              showDivider: false,
              showTrailingArrow: true,
              onTap: () => Navigator.pop(context, _blankCategory),
            ),
            ...gallery.when(
              loading:
                  () => [
                    heading(startFromAnIdea),
                    const Padding(
                      padding: Spacing.allMd,
                      child: LinearProgressIndicator(),
                    ),
                  ],
              error:
                  (_, __) => [
                    heading(startFromAnIdea),
                    const Padding(
                      padding: _rowPadding,
                      child: Text(
                        "Ideas couldn't load. You can still start a blank category.",
                      ),
                    ),
                  ],
              data: (ideas) {
                // The server's order is kept inside each group.
                final suggested = [
                  for (final g in ideas)
                    if (g.suggested) g,
                ];
                final more = [
                  for (final g in ideas)
                    if (!g.suggested) g,
                ];
                return [
                  if (suggested.isNotEmpty) ...[
                    heading('Suggested for you'),
                    for (final g in suggested) idea(g),
                  ],
                  if (more.isNotEmpty) ...[
                    heading(
                      suggested.isEmpty ? startFromAnIdea : 'More ideas',
                    ),
                    for (final g in more) idea(g),
                  ],
                ];
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// What a swipe towards Map reveals before the map opens: never a blank page.
class _MapPeek extends StatelessWidget {
  const _MapPeek();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map_outlined, size: 40, color: muted),
            const SizedBox(height: Spacing.sm),
            Text(
              'Opening the map…',
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}
