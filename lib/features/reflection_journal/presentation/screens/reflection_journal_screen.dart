// lib/features/reflection_journal/presentation/screens/reflection_journal_screen.dart
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/app/documentations/user_manual/data/reflection_journal_docs.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/notes/note_date_sections.dart';
import 'package:attune/core/notes/note_section.dart';
import 'package:attune/core/notes/note_sections.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/features/planning/presentation/widgets/planning_skeletons.dart';
import 'package:attune/core/flags/journal_onboarding_flag.dart';
import 'package:attune/core/flags/journal_offline_search_flag.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_sync.dart';
import 'package:uuid/uuid.dart';
import 'package:attune/features/reflection_journal/data/models/journal_note.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_onboarding_providers.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_entry_screen.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_purpose_screen.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_entry_row.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_starting_point_card.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_support_card.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_privacy_card.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_search.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:attune/features/subscriptions/presentation/widgets/premium_notice.dart';

class ReflectionJournalScreen extends ConsumerStatefulWidget {
  const ReflectionJournalScreen({super.key});

  @override
  ConsumerState<ReflectionJournalScreen> createState() =>
      _ReflectionJournalScreenState();
}

class _ReflectionJournalScreenState
    extends ConsumerState<ReflectionJournalScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  /// Journal onboarding Spec 3: the first-run question is on screen. Held
  /// while this route leaves, so the leaving page never turns into the
  /// journal on its way out.
  bool _asking = false;

  /// The account this visit has already shown its journal to (fix round 1,
  /// I-1): once the journal is decided, the question never replaces it in
  /// the same visit (deleting the last entry, an Undo).
  String? _settledFor;

  /// journal_offline_search: search mode. The app bar becomes the field and
  /// the results take the whole page; the tabs wait underneath, as they
  /// were, until Cancel or back.
  bool _searching = false;
  final _search = TextEditingController();
  String _query = '';

  /// Bumped to search again at once (the Search key, back from an entry).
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

  Future<void> _openHit(String id) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await context.pushNamed('journalEntry', extra: JournalEntryArgs(entryId: id));
    if (!mounted) return;
    await ref.read(journalListProvider.notifier).refresh();
    // The entry may have changed: the same search, run again.
    if (mounted && _searching) setState(() => _runNow++);
  }

  @override
  void initState() {
    super.initState();
    // Fix round 1 (I-1): a journal read with entries in it is never asked
    // about, now or later (deleting the last entry included).
    ref.listenManual(journalListProvider, (_, next) {
      final page = next.valueOrNull;
      if (next.isLoading || page == null) return;
      if (page.pinned.isNotEmpty || page.entries.isNotEmpty) {
        ref.read(journalPurposeProvider.notifier).markHadEntries();
      }
    }, fireImmediately: true);
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Journal onboarding Spec 3: the first open (flag on, this account not
    // asked yet, no entries) asks what the journal is for, in its place.
    final firstRun = ref.watch(journalFirstRunProvider);
    if (firstRun == false) _settledFor = ref.read(journalAccountProvider);
    final ask =
        firstRun == true && _settledFor != ref.read(journalAccountProvider);
    if (ask || _asking) {
      // Only on the route on top: never under an entry, never while leaving.
      final current = ModalRoute.of(context)?.isCurrent ?? true;
      if (current) _asking = ask;
    }
    if (_asking) {
      return _crossFade(JournalPurposeScreen(
        key: const ValueKey('journal-purpose'),
        // Final review M-7: "not now" keeps nothing; the journal shows for
        // the rest of this visit (I-1's hold), and the next open asks.
        onNotNow:
            () => setState(() {
              _settledFor = ref.read(journalAccountProvider);
              _asking = false;
            }),
      ));
    }

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final docs = ReflectionJournalDocs();
    final loc = AppLocalizations.of(context)!;

    final tabs = [
      AppTabItem(label: loc.reflectionJournal_tabEntries, icon: Icons.edit, content: _EntriesTab()),
      AppTabItem(
        label: loc.reflectionJournal_tabPatterns,
        icon: Icons.pattern,
        content: _PatternsTab(),
      ),
    ];

    final searchOn = ref.watch(journalOfflineSearchOnProvider);
    final searching = searchOn && _searching;

    return _crossFade(PopScope(
      key: const ValueKey('journal'),
      // Back (gesture, button) closes search first, then the journal.
      canPop: !searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _searching) _closeSearch();
      },
      child: Scaffold(
      backgroundColor: colorScheme.neutral,
      appBar: CircleAppBar(
        centerTitle: false,
        automaticallyImplyLeading: !searching,
        backgroundColor: Colors.transparent,
        // Searching, the bar is the field (as in Notes, Keep, Mail): the
        // title, back and the circles step aside for it.
        title: searching
            ? JournalSearchField(
                controller: _search,
                onChanged: (q) => setState(() => _query = q),
                onSubmitted: (q) => setState(() {
                  _query = q;
                  _runNow++;
                }),
                onCancel: _closeSearch,
              )
            // One line whatever the phone: it shrinks a little between the
            // two circles rather than lose its end.
            : FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            loc.reflectionJournal_title,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
        ),
        actions: searching ? null : [
          // journal_offline_search: search sits behind this circle, beside
          // help.
          if (searchOn)
            CircleIconButton(
              icon: Icons.search_rounded,
              tooltip: loc.reflectionJournal_searchTooltip,
              onPressed: _openSearch,
            ),
          CircleIconButton(
            icon: Icons.notes_rounded,
            tooltip: loc.reflectionJournal_helpTooltip,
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
      body: Stack(fit: StackFit.expand, children: [
        // Kept, not rebuilt: Cancel comes back to the same tab and scroll.
        Offstage(
          offstage: searching,
          child: TickerMode(
            enabled: !searching,
            child: TabsWithContent(
              tabs: tabs,
              initialIndex: 0,
              scrollable: false,
              showContent: true,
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
                  ? const JournalSearchPrompt()
                  : JournalSearchResults(query: _query, runNow: _runNow, onOpen: _openHit),
            ),
          ),
      ]),
      // Fix round 1 (M-2): no new entry until it is known whether the
      // first-run question comes first. Not while searching.
      floatingActionButton: firstRun == null || searching ? null : Tooltip(
        message: loc.reflectionJournal_newEntry,
        child: AppFab(
          icon: Icons.edit_outlined,
          heroTag: 'journal-new',
          onPressed: () => openNewJournalEntry(context, ref),
        ),
      ),
    )));
  }

  /// The purpose question and the journal cross-fade into each other
  /// (owner 2026-12-04); a plain swap under reduce motion.
  Widget _crossFade(Widget page) => AnimatedSwitcher(
    duration:
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : journalPurposeCrossFade,
    child: page,
  );
}

/// How long the purpose question takes to fade into the journal.
const journalPurposeCrossFade = Duration(milliseconds: 300);

/// Creates an entry and opens it, ready to write. The list refreshes when
/// it closes (an empty one is discarded there).
Future<void> openNewJournalEntry(BuildContext context, WidgetRef ref) async {
  // Journal onboarding Spec 3: the first entry's prompt fits the journal's
  // purpose; otherwise (and with the flag off) today's random prompt.
  final prompt = newJournalEntryPrompt(ref, AppLocalizations.of(context)!);
  // journal_offline_search: the entry starts on this phone and reaches the
  // server with its first words or title (no signal needed; one left empty
  // never makes a row, audit M-6).
  final sync = ref.read(journalOfflineSearchOnProvider) ? ref.read(journalSyncProvider) : null;
  if (sync != null) await sync.start();
  if (sync != null && sync.available) {
    final id = const Uuid().v4();
    sync.newLocal(entryId: id, blockId: const Uuid().v4(), prompt: prompt);
    if (!context.mounted) return;
    await context.pushNamed('journalEntry', extra: JournalEntryArgs(entryId: id, isNew: true, prompt: prompt));
    await ref.read(journalListProvider.notifier).refresh();
    return;
  }
  try {
    final d = await ref.read(reflectionJournalRepositoryProvider).createEntryV2(promptUsed: prompt);
    if (!context.mounted) return;
    await context.pushNamed('journalEntry', extra: JournalEntryArgs(entryId: d.entry.id, isNew: true, prompt: prompt));
    await ref.read(journalListProvider.notifier).refresh();
  } catch (_) {
    if (context.mounted) context.showErrorSnackbar(AppLocalizations.of(context)!.reflectionJournal_startEntryFailed);
  }
}

class _EntriesTab extends ConsumerStatefulWidget {
  const _EntriesTab();

  @override
  ConsumerState<_EntriesTab> createState() => _EntriesTabState();
}

class _EntriesTabState extends ConsumerState<_EntriesTab> {
  /// The list has shown entries this visit: emptied now (the last one
  /// deleted), it closes in place and the empty state opens within it,
  /// rather than the whole tab swapping at once.
  bool _hadEntries = false;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(journalListProvider);
    final loc = AppLocalizations.of(context)!;
    return async.when(
      // Spec 1 W9c (D8, batch-8 re-review N-1): a reload is an account
      // change (the list watches the account); the last account's list is
      // never shown while the new one's loads. Same-account refreshes are
      // `isRefreshing` and still keep the list on screen.
      skipLoadingOnReload: false,
      loading: () => PlanningEntriesSkeleton(label: loc.reflectionJournal_loadingEntries),
      error: (error, _) => Center(
        child: ErrorStateWidget(
          title: loc.reflectionJournal_somethingWrong,
          subtitle: loc.reflectionJournal_entriesLoadFailed,
          primaryActionLabel: loc.reflectionJournal_tryAgain,
          onPrimaryAction: () => ref.invalidate(journalListProvider),
        ),
      ),
      data: (s) {
        final empty = s.pinned.isEmpty && s.entries.isEmpty;
        Widget emptyState() => EmptyStateWidget(
              key: const ValueKey('journal-empty'),
              icon: Icons.book_outlined,
              title: loc.reflectionJournal_emptyTitle,
              // What stays private is the card above's to say (owner 2026-12-04).
              subtitle: loc.reflectionJournal_emptyBody,
              actionLabel: loc.reflectionJournal_writeEntry,
              onAction: () => openNewJournalEntry(context, ref),
            );
        // Owner 2026-12-04: the journal's promise, below the entries until
        // put away: "Got it", or a swipe either way (it closes up).
        void putAway() => ref.read(journalPrivacyNoteSeenProvider.notifier).dismiss();
        final privacy = AnimatedKeyedColumn(
          children: [
            if (!ref.watch(journalPrivacyNoteSeenProvider))
              Padding(
                key: const ValueKey('journal-privacy'),
                padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, 0),
                child: Dismissible(
                  key: const ValueKey('journal-privacy-swipe'),
                  onDismissed: (_) => putAway(),
                  child: JournalPrivacyCard(onGotIt: putAway),
                ),
              ),
          ],
        );
        if (empty && !_hadEntries) {
          // Journal onboarding Spec 3: while it isn't known whether the
          // first-run question comes first, the empty state waits.
          if (ref.watch(journalFirstRunProvider) == null) {
            return PlanningEntriesSkeleton(label: loc.reflectionJournal_loadingEntries);
          }
          // Scrolls, so large text never runs the two off the screen.
          return CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: AppContentWidth.padded(context, const EdgeInsets.only(bottom: 96)),
                  child: Column(
                    children: [
                      Expanded(child: Center(child: emptyState())),
                      privacy,
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        _hadEntries = true;
        final now = DateTime.now();
        Future<void> open(String id) async {
          await context.pushNamed('journalEntry', extra: JournalEntryArgs(entryId: id));
          await ref.read(journalListProvider.notifier).refresh();
        }

        // Spec 1 W9c: an entry of this account read as a crisis when it was
        // last closed, on whatever page it is (the offers start again when
        // the account changes, D8).
        final offered = ref.watch(journalSupportOffersProvider).isNotEmpty;

        // Rows keyed, so a deleted entry closes up, one put back opens in
        // place, and (with the AnimatedKeyedTravel below) a pinned one
        // glides up into Pinned.
        NoteSectionRows section(String title, List<JournalEntrySummary> rows) => (
          title: title,
          rows: [
            for (var i = 0; i < rows.length; i++)
              JournalEntryRow(
                key: ValueKey('journal-row-${rows[i].id}'),
                entry: rows[i],
                now: now,
                last: i == rows.length - 1,
                onTap: () => open(rows[i].id),
              ),
          ],
        );
        final list = NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.extentAfter < 400) ref.read(journalListProvider.notifier).loadMore();
            return false;
          },
          child: AnimatedKeyedTravel(
            decorate: NoteSection.rowInFlight,
            child: RefreshIndicator(
            onRefresh: () => ref.read(journalListProvider.notifier).refresh(),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: AppContentWidth.padded(
                    context,
                    const EdgeInsets.only(bottom: 96),
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      if (s.offline)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.xs),
                            child: Row(children: [
                              Icon(Icons.cloud_off_outlined, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                              const SizedBox(width: Spacing.sm),
                              Expanded(
                                child: Text(
                                  loc.reflectionJournal_offlineNote,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                                ),
                              ),
                            ]),
                          ),
                        ),
                      if (offered)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: Spacing.horizontalMd,
                            child: JournalSupportCard(
                              onNotNow: () => ref.read(journalSupportOffersProvider.notifier).dismissAll(),
                            ),
                          ),
                        ),
                      // Lazily, per section: only the sections on screen
                      // are built. A section opens and closes as a whole
                      // (its first entry pinned, its last deleted).
                      NoteSectionsSliver(
                        sections: [
                          if (s.pinned.isNotEmpty) section(loc.reflectionJournal_pinned, s.pinned),
                          for (final g in noteDateSections(s.entries, (e) => e.createdAt, now)) section(g.title, g.items),
                        ],
                      ),
                      // Below the entries (owner 2026-12-04); once the
                      // last one is deleted, below the empty state instead.
                      if (!empty) SliverToBoxAdapter(child: privacy),
                    ],
                  ),
                ),
                // The last entry deleted: the empty state opens here as the
                // list closes (and closes again when one comes back).
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: AppContentWidth.padded(context, const EdgeInsets.only(bottom: 96)),
                    child: Column(
                      children: [
                        Expanded(child: Center(child: AnimatedKeyedColumn(children: [if (empty) emptyState()]))),
                        if (empty) privacy,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          ),
        );
        return list;
      },
    );
  }
}

class _PatternsTab extends ConsumerWidget {
  const _PatternsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patternsAsync = ref.watch(journalPatternsProvider);
    final textTheme = Theme.of(context).textTheme;
    final loc = AppLocalizations.of(context)!;
    return patternsAsync.when(
      loading: () => Padding(
        padding: Spacing.allMd,
        child: Align(
          alignment: Alignment.topCenter,
          child: PlanningRowsCardSkeleton(rows: const [0.7, 0.5, 0.6], label: loc.reflectionJournal_loadingPatterns),
        ),
      ),
      error: (error, stack) {
        debugPrint('reflection_journal error: $error');
        return Center(
          child: ErrorStateWidget(
            title: loc.reflectionJournal_somethingWrong,
            subtitle: loc.reflectionJournal_patternsLoadFailed,
          ),
        );
      },
      data: (patterns) {
        // Journal onboarding Spec 3: "Where you're starting" above what
        // Patterns shows. For everyone, whatever the patterns say (owner
        // 2026-12-17), so the quiz results are always reachable here.
        Widget withStart(Widget body) {
          if (!ref.watch(journalOnboardingOnProvider)) return body;
          return ListView(
            // Room for the new-entry button, as the Entries list has.
            padding: AppContentWidth.padded(
              context,
              EdgeInsets.fromLTRB(Spacing.md.w, Spacing.md.w, Spacing.md.w, 96),
            ),
            children: [const JournalStartingPointCard(), body],
          );
        }

        if (patterns.status == 'insufficient_evidence') {
          return withStart(
            EmptyStateWidget(
              icon: Icons.pattern,
              title: loc.reflectionJournal_patternsNotEnoughTitle,
              subtitle: loc.reflectionJournal_patternsNotEnoughBody,
            ),
          );
        }
        // Spec 1 W9c: the newest entry read as a crisis: support, no
        // summary. "Not now" keeps it away for this run (PF-C6).
        if (patterns.status == 'support_offered') {
          if (ref.watch(journalPatternsSupportDismissedProvider)) {
            return AllowLargeText(
              child: EmptyStateWidget(
                icon: Icons.pattern,
                title: loc.journal_supportPatternsAway,
                subtitle: loc.journal_supportPatternsAwayBody,
              ),
            );
          }
          return SingleChildScrollView(
            padding: EdgeInsets.all(Spacing.md.w),
            child: JournalSupportCard(
              onNotNow: () => ref.read(journalPatternsSupportDismissedProvider.notifier).dismiss(),
            ),
          );
        }
        // Spec 1 W1c (D12): insights are paused (journal_ai_insights off);
        // say so rather than showing a blank page.
        // Subscriptions phase 3: patterns are new AI output and need Solo.
        if (patterns.status == 'premium') {
          if (ref.watch(journalOnboardingOnProvider)) {
            return withStart(
              PremiumNotice(
                message: loc.reflectionJournal_patternsSolo,
                need: PremiumNeed.solo,
              ),
            );
          }
          return SingleChildScrollView(
            padding: EdgeInsets.all(Spacing.md.w),
            child: PremiumNotice(
              message: loc.reflectionJournal_patternsSolo,
              need: PremiumNeed.solo,
            ),
          );
        }
        if (patterns.status == 'paused') {
          return withStart(
            EmptyStateWidget(
              icon: Icons.pattern,
              title: loc.reflectionJournal_patternsPausedTitle,
              subtitle: loc.reflectionJournal_patternsPausedBody,
            ),
          );
        }

        final summary = Text(
          patterns.summary ?? '',
          style: textTheme.bodyMedium,
        );
        if (ref.watch(journalOnboardingOnProvider)) {
          return withStart(
            Padding(padding: EdgeInsets.only(top: Spacing.md.h), child: summary),
          );
        }
        return Padding(padding: EdgeInsets.all(Spacing.md.w), child: summary);
      },
    );
  }
}
