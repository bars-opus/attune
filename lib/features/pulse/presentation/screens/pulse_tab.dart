// lib/features/pulse/presentation/screens/pulse_tab.dart

import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/presentation/providers/chat_experience_providers.dart';
import 'package:attune/features/chat/presentation/screens/chat_insights_screen.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:attune/features/chat/presentation/widgets/chat_settings_static_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'pulse_identity_row.dart';
import 'pulse_screen.dart';

/// Hosts Pulse and Chat settings as sibling tabs.
///
/// The couple's identity row (avatar + editable chat name) no longer
/// lives in a shared header above the tabs — it moved into the Settings
/// tab itself (see [PulseIdentityRow], rendered at the top of
/// [_ChatSettingsRowsTab]), and the "Relationship Center" panel that used
/// to sit below it moved into PulseScreen. This keeps each tab
/// self-contained rather than sharing state through a header both tabs
/// scroll underneath.
///
/// Built directly on Flutter's own [NestedScrollView] rather than
/// TabsWithContent's `useNestedScrollMode` (a simplified single-
/// CustomScrollView reimplementation): that mode puts the whole
/// TabBarView inside one SliverFillRemaining, which only scrolls correctly
/// when every tab's own content has no scrollable of its own. PulseScreen
/// and TimelineScreen both already own a full CustomScrollView — under
/// SliverFillRemaining that inner scrollable owns the drag gesture
/// entirely, so the tab bar header never moved with them (the reported
/// bug), and ChatSettingsStaticRows (a plain Column, no scrollable) had
/// nowhere to go but overflow (the reported BOTTOM OVERFLOWED error).
///
/// NestedScrollView is the real fix: it links one outer scroll position to
/// every inner Scrollable inside its `body`, via a
/// SliverOverlapAbsorber/SliverOverlapInjector pair (see PulseScreen's and
/// TimelineScreen's own build methods for the inner half of that pairing).
/// The tab bar is the only header sliver now — neither pinned nor
/// floating, so it scrolls away with the rest exactly as before.
/// Chat details' tabs, in order (owner 2026-12-09).
enum ChatDetailsTab { settings, pulse, insights }

/// Chat details: what tapping the chat's name opens (owner 2026-12-09).
/// Things to read and set about the two of you: Settings first, then
/// Pulse, then Insights where its flag is on. Actions live in the chat's
/// Quick actions instead.
class PulseTab extends ConsumerStatefulWidget {
  const PulseTab({super.key, this.initialTab = ChatDetailsTab.settings});

  /// The tab it opens on (a Pulse link opens on Pulse). Not shown (the
  /// Insights flag off), it opens on Settings.
  final ChatDetailsTab initialTab;

  @override
  ConsumerState<PulseTab> createState() => _PulseTabState();
}

class _PulseTabState extends ConsumerState<PulseTab>
    with TickerProviderStateMixin {
  TabController? _tabController;
  List<ChatDetailsTab> _shown = const [];

  /// Once the person picks a tab, a late-arriving Insights tab never
  /// moves them.
  bool _picked = false;

  AppTabItem _item(AppLocalizations loc, ChatDetailsTab tab) => switch (tab) {
    ChatDetailsTab.settings => AppTabItem(
      label: loc.pulse_tabSettings,
      icon: Icons.settings_outlined,
    ),
    ChatDetailsTab.pulse => AppTabItem(
      label: loc.pulse_tabPulse,
      icon: Icons.monitor_heart_outlined,
    ),
    ChatDetailsTab.insights => AppTabItem(
      label: loc.pulse_tabInsights,
      icon: Icons.lightbulb_outline,
    ),
  };

  ChatDetailsTab get _current =>
      _tabController == null ? widget.initialTab : _shown[_tabController!.index];

  void _syncTabs(List<ChatDetailsTab> tabs) {
    if (listEquals(tabs, _shown)) return;
    final want = _picked ? _current : widget.initialTab;
    final index = tabs.indexOf(want);
    final old = _tabController;
    _tabController = TabController(
      length: tabs.length,
      vsync: this,
      initialIndex: index < 0 ? 0 : index,
    )..addListener(_onTabChanged);
    _shown = tabs;
    if (old != null) {
      old.removeListener(_onTabChanged);
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  void _onTabChanged() {
    if (_tabController!.indexIsChanging) _picked = true;
    // The Insights tab marks insights read only while it's showing.
    if (!_tabController!.indexIsChanging) setState(() {});
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final conversationAsync = ref.watch(primaryConversationProvider);
    // Insights keep the flag they've always had (never switched on for
    // everyone).
    final insightsOn =
        ref.watch(chatExpandedHeaderDrawerEnabledProvider).valueOrNull ==
        true;
    _syncTabs([
      ChatDetailsTab.settings,
      ChatDetailsTab.pulse,
      if (insightsOn) ChatDetailsTab.insights,
    ]);
    final relationshipId = conversationAsync.valueOrNull?.relationshipId;

    return Scaffold(
      appBar: CircleAppBar(
        title: Text(loc.pulse_chatDetails),
        backgroundColor: Colors.transparent,
        centerTitle: true,
        actions: [
          CircleIconButton(
            icon: Icons.notes_rounded,
            tooltip: loc.pulse_docsTooltip,
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              // Wraps the tab bar (the only header element now) rather
              // than standing alone with no sliver: a bare, childless
              // SliverOverlapAbsorber never actually runs a layout pass,
              // so it never reports an extent — every inner
              // CustomScrollView's matching SliverOverlapInjector then
              // hits "found no absorbed extent to inject" on the very
              // first frame. Matches Flutter's own NestedScrollView
              // example, which wraps its SliverAppBar the same way.
              // Redirects the header's layout extent into the matching
              // SliverOverlapInjector each tab's own CustomScrollView
              // carries as its first sliver — without this pair, an inner
              // scrollable can end up rendering as if it starts under the
              // header even though its own scroll offset reads as zero.
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                  context,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // scrollable: false — matches ReflectionJournalScreen's
                      // own TabsWithContent(scrollable: false) call, which is
                      // what makes SimpleTabs use TabAlignment.fill (each tab
                      // takes an equal, centered share of the bar) instead of
                      // the scrollable default's left-aligned, content-sized
                      // tabs.
                      SimpleTabs(
                        tabs: [for (final tab in _shown) _item(loc, tab)],
                        controller: _tabController!,
                        scrollable: false,
                      ),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            controller: _tabController,
            children: [
              for (final tab in _shown)
                switch (tab) {
                  ChatDetailsTab.settings => _ChatSettingsRowsTab(
                    conversationAsync: conversationAsync,
                  ),
                  ChatDetailsTab.pulse => const PulseScreen(),
                  ChatDetailsTab.insights =>
                    relationshipId == null
                        ? const SizedBox.shrink()
                        : ChatInsightsView(
                          relationshipId: relationshipId,
                          active: _current == ChatDetailsTab.insights,
                          inNestedScroll: true,
                        ),
                },
            ],
          ),
        ),
      ),
    );
  }
}

/// The Settings tab: the couple's identity row at the top (moved here from
/// the old shared ChatIdentityCard header — its photo strip was removed
/// entirely; "Media, docs and links" below already covers shared photos),
/// then the static rows (Search, Media, Starred, Export/Import, Previous
/// relationships).
///
/// Takes the already-resolved [conversationAsync] from PulseTab rather than
/// re-reading primaryConversationProvider itself.
///
/// Wrapped in its own CustomScrollView (with the SliverOverlapInjector
/// NestedScrollView requires of every inner scrollable) since
/// ChatSettingsStaticRows is a plain Column with no scroll of its own.
class _ChatSettingsRowsTab extends StatelessWidget {
  const _ChatSettingsRowsTab({required this.conversationAsync});

  final AsyncValue<Conversation?> conversationAsync;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: Spacing.md.h),
            child: conversationAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data:
                  (conversation) =>
                      conversation == null
                          ? const SizedBox.shrink()
                          : Padding(
                            padding: EdgeInsets.only(
                              top: Spacing.lg.h,
                              bottom: Spacing.xs.h,
                            ),
                            child: PulseIdentityRow(conversation: conversation),
                          ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          // No horizontal padding here — matches the original
          // TabsWithContent-based layout, where ChatSettingsStaticRows
          // rendered directly with no padding wrapper of its own.
          child: conversationAsync.when(
            loading: () => const ChatSettingsStaticRows(conversation: null),
            error:
                (_, _) => Center(
                  child: Text(
                    AppLocalizations.of(context)!.pulse_chatSettingsUnavailable,
                  ),
                ),
            data: (conversation) {
              if (conversation == null) {
                return Center(
                  child: Text(
                    AppLocalizations.of(context)!.pulse_chatSettingsUnavailable,
                  ),
                );
              }
              return ChatSettingsStaticRows(conversation: conversation);
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}
