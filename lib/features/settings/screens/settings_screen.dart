// lib/features/settings/screens/settings_screen.dart
import 'package:attune/features/subscriptions/presentation/plan_screen.dart' show planSetting;
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/features/onboarding/presentation/providers/home_state_providers.dart';
import 'package:attune/features/opinions/presentation/providers/opinion_providers.dart'
    show mutedAuthorsProvider;
import 'package:attune/features/settings/data/settings_audience.dart';
import 'package:attune/app/app_info/app_info_widget.dart'
    show appVersionLabelProvider;
import 'package:attune/features/relationships/data/relationship_lifecycle_service.dart'
    show activeRelationshipIdProvider, activeOrPausedRelationshipIdProvider;
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/features/appreciation/data/appreciation_service.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/features/appreciation/data/thankful_phrasing_preference.dart';
import 'package:attune/features/me/presentation/widgets/dating_lock_setting.dart';
import 'package:attune/features/me/presentation/widgets/journal_reminder_row.dart';
import 'package:attune/features/settings/presentation/screens/how_you_use_attune_screen.dart';
import 'package:attune/features/settings/presentation/screens/app_icon_screen.dart';
import 'package:attune/features/settings/presentation/screens/birth_date_settings_screen.dart';
import 'package:attune/features/couple_profile/presentation/about_us_entry.dart';
import 'package:attune/features/settings/data/chat_feel_preference.dart';
import 'package:attune/features/settings/data/sound_preference.dart';
import 'package:attune/features/settings/utility/settings_exports.dart';
import 'package:attune/features/safety/presentation/outside_perspective_screen.dart';
import 'package:attune/features/safety/presentation/screens/report_child_concern_screen.dart';

/// Main Settings screen displaying categorized user preferences and app configurations.
///
/// This screen serves as the central hub for all user-configurable settings,
/// organized into logical sections with appropriate headers and visual grouping.
/// It follows Material Design guidelines for settings interfaces and integrates
/// with the app's design system for consistent styling.
///
/// ## Screen Architecture
/// ```
/// ┌─────────────────────────────────────┐
/// │  AppBar: "Settings"                 │
/// │  ← Back Button                      │
/// ├─────────────────────────────────────┤
/// │                                     │
/// │  [Section 1 Header]                 │
/// │  • Title                            │
/// │  • Optional subtitle                │
/// │                                     │
/// │  ┌─────────────────────────────┐   │
/// │  │  CardInkWell Container      │   │
/// │  │  ┌───────────────────────┐  │   │
/// │  │  │   SettingsItem        │  │   │
/// │  │  ├───────────────────────┤  │   │
/// │  │  │   SettingsItem        │  │   │
/// │  │  └───────────────────────┘  │   │
/// │  └─────────────────────────────┘   │
/// │                                     │
/// │  [Section 2 Header]                 │
/// │  • Title                            │
/// │                                     │
/// │  ┌─────────────────────────────┐   │
/// │  │  CardInkWell Container      │   │
/// │  │  ┌───────────────────────┐  │   │
/// │  │  │   SettingsItem        │  │   │
/// │  │  └───────────────────────┘  │   │
/// │  └─────────────────────────────┘   │
/// │                                     │
/// │  [App Info Footer]                  │
/// │  • App Version 1.2.3                │
/// │  • © 2024 App Name                  │
/// │                                     │
/// └─────────────────────────────────────┘
/// ```
///
/// ## Key Design Features
/// 1. **Section-based organization**: Logical grouping of related settings
/// 2. **Visual hierarchy**: Clear headers with optional subtitles
/// 3. **Card containers**: Settings items grouped in elevated cards with subtle borders
/// 4. **App info footer**: Displays version and copyright information
/// 5. **Responsive layout**: Uses `CustomScrollView` with slivers for smooth scrolling
/// 6. **Design system integration**: Consistent spacing, typography, and colors
///
/// ## Data Flow
/// Settings structure is dynamically loaded from `SettingsDataSource.getSettingsSections(context)`,
/// which should return context-aware settings based on:
/// - User authentication state
/// - Feature flags and permissions
/// - Platform-specific settings
/// - Localization requirements
///
/// ## Usage Context
/// This screen is typically accessed from:
/// - Main navigation drawer or menu
/// - Profile screen overflow menu
/// - App information/About screen
///
/// ## Extension Points
/// ```dart
/// // Add search functionality
/// SliverPersistentHeader(
///   pinned: true,
///   delegate: _SearchHeaderDelegate(),
/// )
///
/// // Add pull-to-refresh
/// RefreshIndicator(
///   onRefresh: _refreshSettings,
///   child: CustomScrollView(...),
/// )
///
/// // Add quick actions floating button
/// FloatingActionButton.extended(
///   onPressed: () => _exportSettings(),
///   label: Text('Export'),
///   icon: Icon(Icons.save_alt),
/// )
/// ```
class SettingsScreen extends ConsumerWidget {
  final String currentUserId;

  /// Creates the main Settings screen with dynamically loaded sections.
  ///
  /// The screen structure is fixed, but content is dynamically loaded from
  /// `SettingsDataSource.getSettingsSections` to support different user contexts,
  /// feature availability, and platform-specific settings.
  const SettingsScreen({super.key, required this.currentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Access theme for consistent styling
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // How chat feels: sounds, motion and phrasing, on this device. A settings
    // card like the rest, high up (right under the profile).
    final expressive = ref.watch(chatExpressivenessProvider) == ChatExpressiveness.expressive;
    final thankful = ref.watch(thankfulPhrasingProvider);
    final chatFeel = SettingsSection(
      id: 'chat_feel',
      title: AppLocalizations.of(context)!.settings_chatFeelTitle,
      items: [
        SettingsConfig(
          id: 'message_sounds',
          rowKey: const ValueKey('message_sounds_switch'),
          title: AppLocalizations.of(context)!.settings_messageSoundsTitle,
          subtitle: AppLocalizations.of(context)!.settings_messageSoundsSubtitle,
          icon: Icons.volume_up_outlined,
          type: SettingsItemType.toggle,
          value: ref.watch(messageSoundsEnabledProvider),
          onToggle: (_) => ref.read(messageSoundsEnabledProvider.notifier).toggle(),
          iconColor: Colors.teal,
        ),
        SettingsConfig(
          id: 'expressive_moments',
          rowKey: const ValueKey('expressive_moments_switch'),
          title: AppLocalizations.of(context)!.settings_expressiveTitle,
          subtitle: AppLocalizations.of(context)!.settings_expressiveSubtitle,
          icon: Icons.auto_awesome_outlined,
          type: SettingsItemType.toggle,
          value: expressive,
          onToggle: (v) => ref
              .read(chatExpressivenessProvider.notifier)
              .setExpressiveness(v ? ChatExpressiveness.expressive : ChatExpressiveness.calm),
          iconColor: Colors.amber,
        ),
        // Spec 7 (P2): the gentler phrasing, only while "I noticed…" notes
        // are on (final review I-2).
        if (ref.watch(appreciationEnabledProvider).valueOrNull ?? false)
          SettingsConfig(
            id: 'thankful_phrasing',
            rowKey: const ValueKey('thankful_phrasing_switch'),
            title: AppLocalizations.of(context)!.settings_thankfulTitle,
            subtitle: AppLocalizations.of(context)!.settings_thankfulSubtitle,
            icon: Icons.eco_outlined,
            type: SettingsItemType.toggle,
            value: thankful,
            onToggle: (v) => ref.read(thankfulPhrasingProvider.notifier).set(v),
            iconColor: Colors.green,
          ),
      ],
    );

    // Personal (owner 2026-12-02): what this person has. Unknown (signed
    // out, or no answer yet) shows everything that applies.
    final signedIn = currentUserId.isNotEmpty;
    final home = signedIn ? ref.watch(homeStateProvider(currentUserId)) : null;
    final audience = SettingsAudience.of(
      known: home?.known ?? false,
      link: home?.link ?? LinkState.none,
      path: home?.path,
      datingEnrolled: home?.dating?.enrolled ?? false,
      muted: signedIn ? ref.watch(mutedAuthorsProvider).valueOrNull?.length : 0,
    );

    // Settings audit R3: a link, pause, resume or end seen here (either
    // partner's) forgets the cached relationship ids.
    if (signedIn) {
      ref.listen(homeStateProvider(currentUserId).select((h) => h.link), (
        previous,
        next,
      ) {
        if (previous != next) {
          ref.invalidate(activeRelationshipIdProvider);
          ref.invalidate(activeOrPausedRelationshipIdProvider);
        }
      });
    }

    // Dynamically load settings sections based on context
    final sections = SettingsDataSource.getSettingsSections(
      context,
      currentUserId,
      showRelationship: audience.relationship,
      relationshipPaused: home?.link == LinkState.paused,
      onRelationshipChanged:
          signedIn
              ? () => ref.read(homeStateProvider(currentUserId).notifier).refresh()
              : null,
      showMuted: audience.muted,
      // Spec 7 (final review I-2): shown only once the feature is on.
      quietStatesOn: ref.watch(quietStatesEnabledProvider).valueOrNull ?? false,
      // Spec 8 (B10): placeholder content stays closed while its flag is off.
      outsidePerspectiveOn:
          ref.watch(outsidePerspectiveEnabledProvider) &&
          audience.outsidePerspective,
      chatFeel: signedIn && audience.chat ? chatFeel : null,
      datingLock: datingLockSetting(context, ref, currentUserId),
      journalReminder:
          currentUserId.isEmpty ? null : journalReminderSetting(context, ref),
      howYouUse: currentUserId.isEmpty ? null : howYouUseSetting(context, ref),
      plan: currentUserId.isEmpty ? null : planSetting(context, ref),
      aboutUs: currentUserId.isEmpty ? null : aboutUsSetting(context, ref),
      birthDate:
          currentUserId.isEmpty ? null : birthDateSetting(context, ref),
      childReport:
          currentUserId.isEmpty
              ? null
              : childReportSetting(context, id: 'child_report', order: 3),
      // Spec 2 W8b (R-80): the plain app icon, for everyone.
      appIcon: appIconSetting(context, ref),
    );

    // Access localization for language prefence
    final loc = AppLocalizations.of(context)!;
    final appVersion = ref.watch(appVersionLabelProvider).valueOrNull;

    return Scaffold(
      backgroundColor: colorScheme.neutral,
      // AppBar with back navigation and transparent background
      appBar: CircleAppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: true,
        title: Text(
          loc.settingsScreenTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface.withOpacity(0.8),
          ),
        ),
      ),
      // CustomScrollView enables smooth scrolling with sliver-based optimization
      body: CustomScrollView(
        slivers: [
          // On an iPad the cards sit in a centred column, as in Health.
          AppContentSliver(slivers: [
          // Dynamically generate sliver lists for each settings section
          // Using spread operator to flatten list of SliverList widgets
          ...sections.map((section) {
            return SliverList(
              delegate: SliverChildListDelegate([
                // Section header with title and optional subtitle
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Spacing.lg.w, // Left
                    0, // Top
                    Spacing.lg.w, // Right
                    0, // Bottom (no bottom padding)
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Section title with medium opacity for visual hierarchy
                      if (section.title.isNotEmpty) ...[
                        Text(
                          section.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface.withOpacity(0.8),
                          ),
                        ),
                      ],
                      // // Optional subtitle for additional context
                      // if (section.subtitle != null) ...[
                      //   Gap(2.h), // Tiny gap between title and subtitle
                      //   Text(
                      //     section.subtitle!,
                      //     style: theme.textTheme.bodySmall?.copyWith(
                      //       color: colorScheme.onSurface.withOpacity(0.5),
                      //     ),
                      //   ),
                      // ],
                    ],
                  ),
                ),

                // Section items wrapped in CardInkWell container
                Padding(
                  padding: Spacing.allMd, // Medium padding around card
                  child: CardInkWell(
                    margin: EdgeInsets.all(
                      0,
                    ), // No external margin (handled by padding)
                    // Currently empty - could expand/collapse or show section info
                    onTap: () {
                      // Potential implementations:
                      // 1. Expand/collapse section content
                      // 2. Navigate to section details
                      // 3. Show section description
                    },
                    child: Column(
                      // Generate SettingsItem widgets for each item in the section
                      children:
                          section.items
                              .map(
                                (item) => SettingsItem(
                                  config: item,
                                  // Show dividers between items, but not after the last one
                                  showDivider:
                                      section.items.indexOf(item) <
                                      section.items.length - 1,
                                ),
                              )
                              .toList(),
                    ),
                  ),
                ),
              ]),
            );
          }).toList(),

          // App information footer (non-scrollable box adapter)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(
                Spacing.lg.h,
              ), // Large padding around footer
              child: Column(
                children: [
                  // The installed version, as About Attune reads it
                  // (settings audit R9); blank until it is read.
                  Text(
                    appVersion == null ? ' ' : AppLocalizations.of(context)!.settings_appVersion(appVersion),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  // Small gap between version and copyright
                  Gap(4.h),
                  // Copyright information with dynamic year
                  Text(
                    '© ${DateTime.now().year} ${AppConstants.appDeveloper}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(
                        0.4,
                      ), // Even lower opacity
                    ),
                  ),
                  // Extra-large spacing at bottom for visual balance
                  Gap(Spacing.xl.h),
                ],
              ),
            ),
          ),
          ]),
        ],
      ),
    );
  }
}
