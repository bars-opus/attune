// lib/features/settings/data/settings_data.dart
import 'package:attune/features/auth/presentation/widgets/logout_action.dart';
import 'package:attune/features/relationships/data/relationship_lifecycle_service.dart';
import 'package:attune/features/relationships/presentation/widgets/end_relationship_action.dart';
import 'package:attune/features/relationships/presentation/widgets/pause_relationship_action.dart';
import 'package:attune/features/relationships/presentation/widgets/resume_relationship_action.dart';
import 'package:attune/features/settings/utility/settings_exports.dart';
import 'package:attune/features/settings/widgets/delete_account_action.dart';

class SettingsDataSource {
  static List<SettingsSection> getSettingsSections(
    BuildContext context,
    String currentUserId, {
    bool quietStatesOn = false,
    bool outsidePerspectiveOn = false,
    SettingsSection? chatFeel,
    SettingsConfig? datingLock,
    SettingsConfig? journalReminder,
    SettingsConfig? howYouUse,
    SettingsConfig? plan,
    SettingsConfig? aboutUs,
    SettingsConfig? birthDate,
    SettingsConfig? childReport,
    SettingsConfig? appIcon,
    // Personal (owner 2026-12-02): a row shows when it means something to
    // this person; the screen decides from what the app knows, and shows
    // everything while it doesn't know yet. Safety, privacy and the account
    // always show.
    bool showRelationship = true,
    // Paused: Resume takes Pause's place (settings audit R4).
    bool relationshipPaused = false,
    // Refreshes what Settings knows after a pause or resume.
    VoidCallback? onRelationshipChanged,
    bool showMuted = true,
  }) {
    // Access localization for language prefence
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isAuthenticated = currentUserId.isNotEmpty;

    return [
      // A colour per setting, so each is easy to find again; related ones
      // share a family. Red is kept for safety and what can't be undone;
      // grey for app settings, support and legal.
      // Who you are.
      if (isAuthenticated)
      SettingsSection(
        id: 'account',
        title: '',
        items: [
SettingsConfig(
              id: 'profile',
              title: loc.profileItemTitle,
              subtitle: loc.profileItemSubtitle,
              icon: Icons.person,
              type: SettingsItemType.navigation,
              routeName: '/profile',
              iconColor: theme.colorScheme.primary,
              order: 1,
            ),
// Spec 1 W3c (§3.12): how you use Attune (built by the screen).
if (howYouUse != null) howYouUse,
// Subscriptions phase 2: the person's plan (built by the screen; only
// while subscriptions are on).
if (plan != null) plan,
// Spec 1 W6b (§3.15): your age, and the one correction.
if (birthDate != null) birthDate,
        ],
      ),
      // How chat feels: sounds, motion, phrasing (built by the screen,
      // which holds those switches); high up, since it's used most.
      if (chatFeel != null) chatFeel,
      if (isAuthenticated)
      SettingsSection(
        id: 'notifications_location',
        title: loc.settings_notificationsSectionTitle,
        items: [
SettingsConfig(
              id: 'notifications',
              title: loc.notificationsItemTitle,
              subtitle: loc.notificationsItemSubtitle,
              icon: Icons.notifications,
              type: SettingsItemType.navigation,
              routeName: '/settings/notifications',
              iconColor: Colors.orange,
              order: 1,
            ),
// Spec 1 W3c (§3.10 J3): the journal reminder, from anywhere.
if (journalReminder != null) journalReminder,
        ],
      ),
      // Signed in or not: signed out, Find support only.
      SettingsSection(
        id: 'safety',
        title: loc.settings_safetySectionTitle,
        items: [
SettingsConfig(
            id: 'safety_resources',
            title: loc.settings_safetyResourcesTitle,
            subtitle: loc.settings_safetyResourcesSubtitle,
            icon: Icons.shield_outlined,
            type: SettingsItemType.navigation,
            routeName: '/safety-resources',
            iconColor: Colors.red,
            order: 1,
          ),
if (isAuthenticated)
SettingsConfig(
            id: 'safety_pin',
            title: loc.settings_safetyPinTitle,
            subtitle: loc.settings_safetyPinSubtitle,
            icon: Icons.pin_outlined,
            type: SettingsItemType.navigation,
            routeName: '/settings/safety-pin',
            iconColor: Colors.deepOrange,
            order: 2,
          ),
// Spec 1 W3b (§3.9): the Dating lock, when the path or an enrollment
// calls for it (built by the screen, which holds the switch).
if (datingLock != null) datingLock,
// Spec 1 W6c (§3.15): Report a concern about a child.
if (childReport != null) childReport,
// Who you've muted, only once there is someone to list: muting happens
// from a post, not from here.
// Mute operates on the anonymous forum's opaque author_handle and
// can never know who the muted account actually is (FORUM.md §3).
if (isAuthenticated && showMuted)
SettingsConfig(
              id: 'muted',
              title: loc.mutedItemTitle,
              subtitle: loc.mutedItemSubtitle,
              icon: Icons.volume_off_outlined,
              type: SettingsItemType.navigation,
              routeName: '/mutedAuthorsScreen',
              iconColor: Colors.pink,
              order: 4,
            ),
        ],
      ),
      if (isAuthenticated)
      SettingsSection(
        id: 'privacy',
        title: loc.settings_privacySectionTitle,
        items: [
SettingsConfig(
              id: 'signed_in_devices',
              title: loc.settings_signedInDevicesTitle,
              subtitle: loc.settings_signedInDevicesSubtitle,
              icon: Icons.devices_outlined,
              type: SettingsItemType.navigation,
              routeName: '/settings/signed-in-devices',
              iconColor: Colors.indigo,
              order: 1,
            ),
// Spec 3c (F1 (5)): a copy of what's theirs, at any time.
SettingsConfig(
              id: 'download_my_data',
              title: loc.settings_downloadDataTitle,
              subtitle: loc.settings_downloadDataSubtitle,
              icon: Icons.download_outlined,
              type: SettingsItemType.navigation,
              routeName: '/settings/download-my-data',
              iconColor: Colors.blue,
              order: 2,
            ),
        ],
      ),
      if (isAuthenticated)
      SettingsSection(
        id: 'care',
        title: loc.settings_careSectionTitle,
        items: [
if (quietStatesOn)
SettingsConfig(
            id: 'quiet_states',
            title: loc.settings_quietStatesTitle,
            subtitle: loc.settings_quietStatesSubtitle,
            icon: Icons.cloud_outlined,
            type: SettingsItemType.navigation,
            routeName: '/settings/quiet',
            iconColor: Colors.deepPurple.shade200,
            order: 1,
          ),
SettingsConfig(
            id: 'hidden_periods',
            title: loc.settings_hiddenPeriodsTitle,
            subtitle: loc.settings_hiddenPeriodsSubtitle,
            icon: Icons.visibility_off_outlined,
            type: SettingsItemType.navigation,
            routeName: '/settings/hidden-periods',
            iconColor: Colors.blueGrey,
            order: 2,
          ),
if (outsidePerspectiveOn)
SettingsConfig(
            id: 'outside_perspective',
            title: loc.settings_outsidePerspectiveTitle,
            subtitle: loc.settings_outsidePerspectiveSubtitle,
            icon: Icons.support_agent_outlined,
            type: SettingsItemType.navigation,
            routeName: '/support/outside-perspective',
            iconColor: Colors.purple,
            order: 3,
          ),
        ],
      ),
      SettingsSection(
        id: 'app',
        title: loc.appSettingsSectionTitle,
        subtitle: loc.appSettingsSectionSubtitle,
        items: [
SettingsConfig(
            id: 'theme',
            title: loc.themeItemTitle,
            subtitle: loc.themeItemSubtitle,
            icon: Icons.dark_mode,
            type: SettingsItemType.navigation,
            routeName: '/theme',
            iconColor: Colors.grey,
            order: 1,
          ),
SettingsConfig(
            id: 'language',
            title: loc.languageItemTitle,
            subtitle: loc.languageItemSubtitle,
            icon: Icons.language_outlined,
            type: SettingsItemType.navigation,
            onTap: () => context.push('/language'),
            iconColor: Colors.grey,
            order: 2,
            trailing: Consumer(
              builder: (context, ref, child) {
                final currentLanguage = ref.watch(localeNotifierProvider);
                return Text(
                  currentLanguage.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                );
              },
            ),
          ),
// Spec 2 W8b (R-80): App icon, for everyone (built by the screen).
if (appIcon != null) appIcon,
        ],
      ),
      SettingsSection(
        id: 'support',
        title: loc.supportSectionTitle,
        items: [
// Find support and the child report live in Safety only (owner
// 2026-12-02: they were here twice).
SettingsConfig(
            id: 'guide',
            title: loc.guideItemTitle,
            subtitle: loc.guideItemSubtitle,
            icon: Icons.menu_book,
            onTap: () {},
            type: SettingsItemType.info,
            routeName: '/guide',
            iconColor: Colors.grey,
            order: 1,
          ),
SettingsConfig(
            id: 'help',
            title: loc.helpItemTitle,
            subtitle: loc.helpItemSubtitle,
            icon: Icons.help_outline_rounded,
            type: SettingsItemType.navigation,
            routeName: '/settings/help',
            iconColor: Colors.grey,
            order: 2,
          ),
// Feedback goes with the account.
if (isAuthenticated)
SettingsConfig(
            id: 'feedback',
            title: loc.feedbackItemTitle,
            subtitle: loc.feedbackItemSubtitle,
            icon: Icons.feedback,
            type: SettingsItemType.navigation,
            routeName: '/settings/feedback',
            iconColor: Colors.grey,
            order: 3,
          ),
SettingsConfig(
            id: 'appInfoScreen',
            title: loc.appInfoItemTitle(AppConstants.appName),

            subtitle: loc.appInfoItemSubtitle,
            icon: Icons.memory,
            type: SettingsItemType.navigation,
            routeName: '/appInfoScreen',
            iconColor: Colors.grey,
            order: 5,
          ),
        ],
      ),
      SettingsSection(
        id: 'legal',
        title: loc.legalSectionTitle,
        items: [
SettingsConfig(
            id: 'terms',
            title: loc.termsItemTitle,
            subtitle: loc.termsItemSubtitle,
            icon: Icons.description,
            type: SettingsItemType.info,
            routeName: '/terms',
            iconColor: Colors.grey,
            order: 1,
          ),
SettingsConfig(
            id: 'licenses',
            title: loc.licensesItemTitle,
            subtitle: loc.licensesItemSubtitle,
            icon: Icons.code,
            type: SettingsItemType.navigation,
            routeName: '/licenses',
            iconColor: Colors.grey,
            order: 2,
          ),
        ],
      ),
      // Pausing or ending the shared space: its own place, apart from the
      // account actions.
      // About us shows on its own whenever it applies (an invite's draft,
      // the ending window; settings audit B2); Pause and End only while
      // there is something to pause or end.
      if (isAuthenticated && (showRelationship || aboutUs != null))
      SettingsSection(
        id: 'relationship',
        title: loc.settings_relationshipSectionTitle,
        items: [
// Spec 1 W5 (§3.8): About us (built by the screen, couple_profile on).
if (aboutUs != null) aboutUs,
// Spec 3a (F1 (3)): read-only for both, nothing new shared, no
// notification; either resumes or ends within 30 days.
if (showRelationship && !relationshipPaused)
SettingsConfig(
              id: 'pause_relationship',
              title: loc.settings_pauseTitle,
              subtitle: loc.settings_pauseSubtitle,
              icon: Icons.pause_circle_outline,
              type: SettingsItemType.destructive,
              onTap: () async {
                final container = ProviderScope.containerOf(
                  context,
                  listen: false,
                );
                final relationshipId = await container.read(
                  activeRelationshipIdProvider.future,
                );
                if (relationshipId == null) {
                  if (context.mounted) {
                    context.showErrorSnackbar(loc.settings_pauseNone);
                  }
                  return;
                }
                if (context.mounted) {
                  PauseRelationshipAction.confirmAndPause(
                    context,
                    relationshipId: relationshipId,
                    onPaused: onRelationshipChanged,
                  );
                }
              },
              iconColor: theme.colorScheme.error,
              order: 1,
            ),
// Settings audit R4: while paused, Resume (the lifecycle card's call).
if (showRelationship && relationshipPaused)
SettingsConfig(
              id: 'resume_relationship',
              title: loc.settings_resumeTitle,
              subtitle: loc.settings_resumeSubtitle,
              icon: Icons.play_circle_outline,
              type: SettingsItemType.navigation,
              onTap: () async {
                final container = ProviderScope.containerOf(
                  context,
                  listen: false,
                );
                final relationshipId = await container.read(
                  activeOrPausedRelationshipIdProvider.future,
                );
                if (relationshipId == null) {
                  if (context.mounted) {
                    context.showErrorSnackbar(loc.settings_resumeNone);
                  }
                  return;
                }
                if (context.mounted) {
                  ResumeRelationshipAction.confirmAndResume(
                    context,
                    relationshipId: relationshipId,
                    onResumed: onRelationshipChanged,
                  );
                }
              },
              iconColor: theme.colorScheme.primary,
              order: 1,
            ),
if (showRelationship)
SettingsConfig(
              id: 'endRelationship',
              title: loc.settings_endRelationshipTitle,
              subtitle: loc.settings_endRelationshipSubtitle,
              icon: Icons.heart_broken_outlined,
              type: SettingsItemType.destructive,
              onTap: () async {
                final container = ProviderScope.containerOf(
                  context,
                  listen: false,
                );
                // Settings audit B1: active or paused, as end_relationship
                // accepts both.
                final relationshipId = await container.read(
                  activeOrPausedRelationshipIdProvider.future,
                );
                if (relationshipId == null) {
                  if (context.mounted) {
                    context.showErrorSnackbar(
                      loc.settings_endRelationshipNone,
                    );
                  }
                  return;
                }
                if (context.mounted) {
                  EndRelationshipAction.confirmAndEnd(
                    context,
                    relationshipId: relationshipId,
                    onEnded: onRelationshipChanged,
                  );
                }
              },
              iconColor: theme.colorScheme.error,
              order: 2,
            ),
        ],
      ),
      if (isAuthenticated)
      SettingsSection(
        id: 'danger',
        title: loc.accountActionsSectionTitle,
        showDivider: false,
        items: [
SettingsConfig(
              id: 'logout',

              title: loc.logoutItemTitle,
              subtitle: loc.logoutItemSubtitle,
              icon: Icons.logout,
              type: SettingsItemType.destructive,
              onTap: () => LogoutAction.confirmAndSignOut(context),
              iconColor: theme.colorScheme.primary,
              order: 1,
            ),
// GDPR erasure (ATTUNE_MASTER_SPEC.md §10: "User can delete
// account and all data at any time"). Ordered last — below
// logout — so the irreversible action is the hardest of the
// three to hit by accident.
SettingsConfig(
              id: 'deleteAccount',
              title: loc.settings_deleteAccountTitle,
              subtitle: loc.settings_deleteAccountSubtitle,
              icon: Icons.delete_forever_outlined,
              type: SettingsItemType.destructive,
              onTap: () => DeleteAccountAction.confirmAndDelete(context),
              iconColor: theme.colorScheme.error,
              order: 3,
            ),
        ],
      ),
    ];
  }
}
