import 'package:attune/core/ui/motion/animated_keyed_column.dart';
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
import '../widgets/planning_search.dart';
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

  /// Search (owner 2026-12-06), as the personal journal's: the search
  /// circle turns the app bar into the field and the page into results.
  bool _searching = false;
  final _search = TextEditingController();
  String _query = '';

  /// Bumped to search again at once: the Search key, back from a plan.
  int _runNow = 0;

  void _openSearch() => setState(() => _searching = true);

  void _closeSearch() {
    FocusManager.instance.primaryFocus?.unfocus();
    _search.clear();
    setState(() {
      _searching = false;
      _query = '';
    });
  }

  Future<void> _openHit(PlanningRecentEntry recent) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Navigator.of(context).push(
      planningRoute(
        PlanningEntryScreen(
          relationshipId: widget.relationshipId,
          entryId: recent.entry.id,
          categoryId: recent.categoryId,
          categoryName: recent.categoryName,
        ),
      ),
    );
    // The plan may have changed: the same search, run again.
    if (mounted && _searching) setState(() => _runNow++);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// The order just asked for (a drag, or Move up/down), shown until the
  /// server's list comes back, so a dropped category never snaps back to
  /// its old place first and then jumps to the new one.
  List<String>? _order;

  /// Counts moves: only the last one's answer clears [_order], so a quick
  /// second move is never undone by the first move's reply (review I3).
  int _moveGen = 0;

  /// The categories' travel scope: a menu move glides the row there.
  final _travel = GlobalKey<AnimatedKeyedTravelState>();

  /// Bumped for a category moved from its menu: its row is keyed afresh in
  /// its new place, so it flies there from where it was.
  final _itemGen = <String, int>{};

  /// Hide / Show again just asked for, shown until the server answers.
  final _hiddenNow = <String, bool>{};
  final _hideGen = <String, int>{};

  /// Hidden at once: the row stays where it was while it closes up.
  final _closing = <String>{};

  /// Categories new to the list this frame (shown again, or a refused
  /// Hide): their rows grow open.
  final _appearing = <String>{};
  Set<String>? _listed;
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

  /// [glide]: a menu move, whose row flies to its new place (a dragged
  /// row is already there when dropped).
  Future<void> _move(
    List<PlanningCategory> visible,
    int from,
    int to, {
    bool glide = false,
  }) async {
    final list = [...visible];
    final moving = list.removeAt(from);
    list.insert(to, moving);
    final ids = [for (final c in list) c.id];
    if (glide) {
      _travel.currentState?.capture();
      for (var i = 0; i < visible.length; i++) {
        final id = visible[i].id;
        if (ids[i] != id) _itemGen[id] = (_itemGen[id] ?? 0) + 1;
      }
    }
    final gen = ++_moveGen;
    setState(() => _order = ids);
    // After the nearest category still listed (not one closing up).
    String? after;
    for (var i = ids.indexOf(moving.id) - 1; i >= 0; i--) {
      if (!_closing.contains(ids[i])) {
        after = ids[i];
        break;
      }
    }
    await _run(
      () => ref
          .read(planningRepositoryProvider)
          .moveCategory(moving.id, afterId: after),
    );
    // The server's order (the same, or the old one when the move failed).
    try {
      await ref.read(planningHomeProvider(widget.relationshipId).future);
    } catch (_) {}
    if (mounted && gen == _moveGen) setState(() => _order = null);
  }

  /// Hide or Show again at once: a hidden row closes up where it was, one
  /// shown again grows open; the server's answer (or refusal) follows.
  Future<void> _setHidden(PlanningCategory c, {required bool hidden}) async {
    final gen = _hideGen[c.id] = (_hideGen[c.id] ?? 0) + 1;
    setState(() {
      _hiddenNow[c.id] = hidden;
      hidden ? _closing.add(c.id) : _closing.remove(c.id);
    });
    await _run(
      () => ref
          .read(planningRepositoryProvider)
          .setCategoryHidden(c.id, hidden: hidden),
    );
    try {
      await ref.read(planningHomeProvider(widget.relationshipId).future);
    } catch (_) {}
    if (mounted && _hideGen[c.id] == gen) {
      setState(() => _hiddenNow.remove(c.id));
    }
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

    final ready = gate != _SetupGate.loading && gate != _SetupGate.failed;
    final searching = _searching && ready;
    return PopScope(
      // Back (gesture, button) closes search first, then the journal.
      canPop: !searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _searching) _closeSearch();
      },
      child: Scaffold(
      appBar: CircleAppBar(
        centerTitle: false,
        automaticallyImplyLeading: !searching,
        backgroundColor: Colors.transparent,
        // Searching, the bar is the field (as in the personal journal).
        // Otherwise the couple's journal, by their chosen name ("Couples
        // journal" until they choose one).
        title: searching
            ? PlanningSearchField(
                controller: _search,
                onChanged: (q) => setState(() => _query = q),
                onSubmitted: (q) => setState(() {
                  _query = q;
                  _runNow++;
                }),
                onCancel: _closeSearch,
              )
            : Text(
          coupleJournalTitle(
            ref.watch(coupleNameProvider(widget.relationshipId)).valueOrNull,
          ),
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface.withOpacity(0.8),
          ),
        ),

        actions: searching ? null : [
          if (ready)
            CircleIconButton(
              icon: Icons.search_rounded,
              tooltip: 'Search plans',
              onPressed: _openSearch,
            ),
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
          ? const PlanningEntriesSkeleton(label: 'Loading categories')
          : gate == _SetupGate.failed
          ? PlanningErrorState(error: _setupGateError(), onRetry: _refresh)
          : Stack(fit: StackFit.expand, children: [
        // Kept, not rebuilt: Cancel comes back to the same tab and scroll.
        Offstage(
          offstage: searching,
          child: TickerMode(
            enabled: !searching,
            child: TabsWithContent(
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
          ),
        ),
        if (searching)
          Positioned.fill(
            // A tap outside the field puts the keyboard away.
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: _query.trim().isEmpty
                  ? const PlanningSearchPrompt()
                  : PlanningSearchResults(
                      relationshipId: widget.relationshipId,
                      query: _query,
                      runNow: _runNow,
                      onOpen: _openHit,
                    ),
            ),
          ),
      ]),
      ),
    );
  }

  Widget _categories(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final async = ref.watch(planningHomeProvider(widget.relationshipId));
    return async.when(
      skipLoadingOnReload: true,
      loading: () => const PlanningEntriesSkeleton(label: 'Loading categories'),
      error: (e, _) => PlanningErrorState(error: e, onRetry: _refresh),
      data: (cats) {
        _askPartnerTicksOnce();
        bool hiddenNow(PlanningCategory c) => _hiddenNow[c.id] ?? c.hidden;
        final visible = [
          for (final c in cats)
            if (!hiddenNow(c) || _closing.contains(c.id)) c,
        ];
        if (_order case final order?) {
          int rank(PlanningCategory c) {
            final i = order.indexOf(c.id);
            return i < 0 ? order.length + visible.indexOf(c) : i;
          }

          final ranks = {for (final c in visible) c.id: rank(c)};
          visible.sort((a, b) => ranks[a.id]!.compareTo(ranks[b.id]!));
        }
        final hidden = [
          for (final c in cats)
            if (hiddenNow(c)) c,
        ];
        final listed = {for (final c in visible) c.id};
        if (_listed case final before?) {
          _appearing.addAll(listed.difference(before));
          if (_appearing.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _appearing.clear(),
            );
          }
        }
        _listed = listed;
        // Up / down past the rows still listed (not one closing up).
        int? step(int i, int by) {
          for (var j = i + by; j >= 0 && j < visible.length; j += by) {
            if (!_closing.contains(visible[j].id)) return j;
          }
          return null;
        }

        return AnimatedKeyedTravel(
          key: _travel,
          child: RefreshIndicator(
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
            itemBuilder: (context, i) {
              final c = visible[i];
              final closing = _closing.contains(c.id);
              final up = step(i, -1);
              final down = step(i, 1);
              return ReorderableDelayedDragStartListener(
                key: ValueKey('${c.id}#${_itemGen[c.id] ?? 0}'),
                index: i,
                enabled: !closing,
                // Hidden: closes up, then leaves the list. Shown again:
                // grows open. Moved from its menu: flies to its place.
                child: AnimatedKeyedColumn(
                  appear: _appearing.contains(c.id),
                  onEmptied:
                      closing
                          ? () {
                            if (mounted) setState(() => _closing.remove(c.id));
                          }
                          : null,
                  children: [
                    if (!closing)
                      _CategoryTile(
                        key: ValueKey('category-${c.id}'),
                        category: c,
                        onOpen: () => _open(c),
                        onMoveUp:
                            up == null
                                ? null
                                : () => _move(visible, i, up, glide: true),
                        onMoveDown:
                            down == null
                                ? null
                                : () => _move(visible, i, down, glide: true),
                        onHide: () => _setHidden(c, hidden: true),
                      ),
                  ],
                ),
              );
            },
            footer: Column(
              children: [
                // The Hidden header and its categories close up together
                // when the last one is shown again.
                AnimatedKeyedColumn(
                  children: [
                    if (hidden.isNotEmpty)
                      KeyedSubtree(
                        key: const ValueKey('hidden-categories'),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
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
                  // Opening Hidden grows its categories open; one shown
                  // again closes up here.
                  AnimatedKeyedColumn(
                    children: [
                  if (_showHidden)
                    for (final c in hidden)
                      _CategoryTile(
                        key: ValueKey('hidden-${c.id}'),
                        category: c,
                        onOpen: () => _open(c),
                        onUnhide: () => _setHidden(c, hidden: false),
                      ),
                    ],
                  ),
                          ],
                        ),
                      ),
                  ],
                ),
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
    super.key,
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
    Widget idea(PlanningGalleryTemplate g, {required bool last}) =>
        InfoRowWidget(
      padding: _rowPadding,
      icon: planningIcon(g.icon),
      iconColor:
          theme.colorScheme.background, // ignore: deprecated_member_use
      backgroundColor: planningCategoryFill(context, g.color),
      title: g.name,
      subtitle: g.description,
      // A divider between ideas, none under the last (owner 2026-12-04).
      showDivider: !last,
      showTrailingArrow: true,
      onTap: () => Navigator.pop(context, g.key),
    );
    // Each group of ideas in one card, with room above and below its rows
    // (owner 2026-12-04).
    Widget card(List<Widget> rows) => CardInkWell(
      margin: const EdgeInsets.symmetric(horizontal: Spacing.md),
      padding: const EdgeInsets.symmetric(vertical: Spacing.md),
      enableFeedback: false,
      child: Column(children: rows),
    );
    Widget ideaCard(List<PlanningGalleryTemplate> group) => card([
      for (var i = 0; i < group.length; i++)
        idea(group[i], last: i == group.length - 1),
    ]);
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
            // Room between the title and Blank category (owner 2026-12-04).
            const SizedBox(height: Spacing.md),
            InfoRowWidget(
              padding: _rowPadding,
              icon: Icons.add_rounded,
              title: 'Blank category',
              subtitle: 'Name it and build its template yourself',
              showDivider: false,
              showTrailingArrow: true,
              onTap: () => Navigator.pop(context, _blankCategory),
            ),
            // Room between Blank category and the ideas (owner 2026-12-04).
            const SizedBox(height: Spacing.lg),
            ...gallery.when(
              loading:
                  () => [
                    heading(startFromAnIdea),
                    // The journal's loading look (owner 2026-12-04).
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: Spacing.md),
                      child: PlanningRowsCardSkeleton(label: 'Loading ideas'),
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
                    ideaCard(suggested),
                  ],
                  if (more.isNotEmpty) ...[
                    heading(
                      suggested.isEmpty ? startFromAnIdea : 'More ideas',
                    ),
                    ideaCard(more),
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
