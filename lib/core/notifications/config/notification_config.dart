// Attune-specific notification configuration.
//
// When copying this engine to a new app, replace the contents of this file
// with your own notification types, templates, tap-navigation logic, and
// setting toggles. Everything else in core/notifications/ is generic and
// can be copied unchanged.
//
// See NOTIFICATION_ENGINE.md for the full integration guide.

import 'package:attune/features/pulse/presentation/screens/pulse_tab.dart' show ChatDetailsTab;
import 'dart:async';

import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:go_router/go_router.dart';
import 'package:attune/features/games/platform/game_push.dart';
import 'package:attune/features/onboarding/domain/home_state.dart' show AppTab;
import 'package:attune/home/home_location.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart' show planningEntryTarget;
import 'package:attune/app/routing/app_router.dart';
import 'package:attune/core/notifications/config/feature/notification_config.dart';
import 'package:attune/core/notifications/config/notification_setting_toggle.dart';
import 'package:attune/core/notifications/domain/entities/notification_template.dart';
import 'package:attune/core/notifications/domain/entities/notification_type.dart';

/// Returns the Attune [NotificationConfig],
///
/// Pass this to [notificationConfigProvider] in the root [ProviderScope].
NotificationConfig buildNanoEmbryoNotificationConfig() {
  return NotificationConfig(
    appName: 'Attune',
    defaultChannelId: 'attune_notifications',
    defaultChannelName: 'Attune Notifications',
    defaultReminderOffsets: const [
      Duration(hours: 24),
      Duration(hours: 1),
      Duration(minutes: 5),
      Duration(minutes: 15), // shop-owner reminder
    ],
    notificationTypes: {
      'new_message': NotificationType(
        value: 'new_message',
        priority: 9,
      ),
      'safety_resources': NotificationType(
        value: 'safety_resources',
        priority: 10,
      ),
      'booking_confirmation': NotificationType(
        value: 'booking_confirmation',
        priority: 8,
      ),
      'booking_reminder': NotificationType(
        value: 'booking_reminder',
        priority: 7,
      ),
      'new_review': NotificationType(value: 'new_review', priority: 6),
      'new_shop_nearby': NotificationType(
        value: 'new_shop_nearby',
        priority: 5,
      ),
    },
    templates: {
      'booking_confirmation_shop': NotificationTemplate(
        id: 'booking_confirmation_shop',
        titleTemplate: 'New Booking Received!',
        bodyTemplate: '{{user_name}} booked {{service_names}} at {{time}}',
      ),
      'booking_reminder_client': NotificationTemplate(
        id: 'booking_reminder_client',
        titleTemplate: 'Appointment {{offset_text}}',
        bodyTemplate:
            'Your {{service_names}} appointment is {{offset_text}} at {{time}}',
      ),
    },
    // ── Navigation from notification tap ──────────────────────────────────────
    // The router is obtained from GoRouter via context so we don't need
    // the global _appRouter here.
    onNotificationTap: (notification, context) {
      final type = notification.data?['type'] as String?;
      final shopId = notification.data?['shop_id'] as String?;

      switch (type) {
        case 'booking_reminder_24h':
        case 'booking_reminder_1h':
        case 'booking_reminder_5min':
        case 'shop_reminder_15min':
        case 'booking_created':
        case 'booking_confirmed':
        case 'booking_cancelled':
          GoRouter.of(context).go(RouteNames.calendar);
          return;

        case 'new_shop_nearby':
          if (shopId != null && shopId.isNotEmpty) {
            GoRouter.of(context).push(
              RouteNames.shopDetailsScreen,
              extra: {'shopId': shopId, 'coverImageUrl': ''},
            );
          } else {
            GoRouter.of(context).go(RouteNames.home);
          }
          return;

        case 'review_request':
        case 'new_message':
        case 'message_reaction':
        case 'invite_accepted':
          final relationshipId =
              notification.data?['relationship_id'] as String?;
          if (relationshipId != null && relationshipId.isNotEmpty) {
            GoRouter.of(context).push(
              '${RouteNames.chatChannel}?relationshipId=${Uri.encodeComponent(relationshipId)}',
            );
          } else {
            GoRouter.of(context).go(RouteNames.home);
          }
          return;

        case 'safety_resources':
          GoRouter.of(context).go(RouteNames.safetyResources);
          return;

        case 'ask2_invite':
          final relationshipId = notification.data?['relationship_id'] as String?;
          if (relationshipId != null && relationshipId.isNotEmpty) {
            GoRouter.of(context).push(
              '/ask2/${Uri.encodeComponent(relationshipId)}',
            );
          } else {
            GoRouter.of(context).go(RouteNames.home);
          }
          return;

        case 'checkin_reminder':
          GoRouter.of(context).go(RouteNames.weeklyCheckin);
          return;

        // Subscriptions phase 4 (design §7): the free month's reminders
        // open the Plan screen, where the same note is.
        case 'trial_reminder':
          GoRouter.of(context).push(RouteNames.planSettings);
          return;

        // Spec 1 W3c (§3.10 J3, §3.11): Me (Tab 2), then the journal.
        case 'journal_reminder':
          final router = GoRouter.of(context);
          router.go(homeLocation(tab: AppTab.me));
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => router.push(RouteNames.reflectionJournal),
          );
          return;

        case 'pulse_updated':
          // Chat details opens on Settings by default; this one is Pulse.
          GoRouter.of(context).go(
            RouteNames.pulse,
            extra: ChatDetailsTab.pulse,
          );
          return;

        case 'moment_logged':
          GoRouter.of(context).go(RouteNames.timeline);
          return;

        case 'together_event':
        case 'together_proposal':
        case 'together_proposal_reply':
        case 'together_handoff':
        case 'together_handoff_reply':
        case 'together_daily':
        case 'together_ritual':
        case 'together_ritual_reply':
          GoRouter.of(context).go(RouteNames.together);
          return;

        case 'thirty_six_question_invite':
          final sessionId = notification.data?['session_id'] as String?;
          final chapter = notification.data?['chapter'] as int?;
          if (sessionId != null && sessionId.isNotEmpty && chapter != null) {
            GoRouter.of(context).push(
              RouteNames.thirtySixChapterInvitation,
              extra: (sessionId: sessionId, chapter: chapter, isInitiator: false),
            );
          } else {
            GoRouter.of(context).go(RouteNames.home);
          }
          return;

        case 'forum_topic_activated':
        case 'forum_activity':
        case 'forum_quiet':
          // Forums were retired (Spec 3, 2026-10-24). A push sent before the
          // producers stopped can still be tapped from the tray: home, never a
          // removed route.
          GoRouter.of(context).go(RouteNames.home);
          return;

        case 'opinion_liked':
        case 'opinion_commented':
        case 'opinion_comment_reply':
          final opinionId = notification.data?['opinion_id'] as String?;
          if (opinionId != null && opinionId.isNotEmpty) {
            GoRouter.of(context).push(RouteNames.opinionLoader, extra: opinionId);
          } else {
            GoRouter.of(context).go(RouteNames.home);
          }
          return;

        case 'forum_content_removed':
        case 'forum_posting_banned':
          // Content is gone (forum_content_removed) or this is an
          // account-level notice with no content id (forum_posting_banned)
          // — home is deliberate here, not a missing case. See design spec
          // docs/superpowers/specs/2026-08-02-notification-routing-completion-design.md §5.
          GoRouter.of(context).go(RouteNames.home);
          return;

        case 'relationship_ended':
          // Payload already carries screen: "home" and no relationship id
          // to route more specifically with — this is the intended
          // destination, not an oversight. See design spec §5.
          GoRouter.of(context).go(RouteNames.home);
          return;

        case 'planning_entry':
          final target = planningEntryTarget(notification.data);
          if (target != null) {
            // A to-do reminder carries its item: open the plan at it (plan
            // 2026-12-03 Task 11). Without one, exactly as before.
            final itemId = notification.data?['item_id'];
            // A reminder push (Round 1) also offers "Remind me again".
            final reminder = notification.data?['reminder'];
            final isReminder = reminder == true || reminder == 'true';
            GoRouter.of(context).push(
              itemId is String && itemId.isNotEmpty
                  ? Uri(
                    path: RouteNames.planningEntry,
                    queryParameters: {
                      'item': itemId,
                      if (isReminder) 'reminder': '1',
                    },
                  ).toString()
                  : RouteNames.planningEntry,
              extra: target,
            );
          } else {
            GoRouter.of(context).go(RouteNames.home);
          }
          return;

        // A to-do reminder for several things: the To-dos list (Mine).
        case 'planning_todos':
          final rel = notification.data?['relationship_id'];
          if (rel is String && rel.isNotEmpty) {
            GoRouter.of(context).push(RouteNames.planningTodos, extra: rel);
          } else {
            GoRouter.of(context).go(RouteNames.home);
          }
          return;

        // Spec 2 W3a (§3.13, I-9): every Dating push is the neutral
        // me_update and opens Me, where the Dating section shows its locked
        // row while the Dating lock is on. Spec 2 W10 (A-7): the old match
        // push's case is gone; a stale one opens Home, as any unknown type.
        case 'me_update':
          GoRouter.of(context).go(homeLocation(tab: AppTab.me));
          return;

        // Spec 2 W6c (§3.6 Check on me): the neutral check-in opens the
        // check-in behind the Dating lock (the route's gate asks first).
        case 'me_checkin':
          GoRouter.of(context).go('/dating/checkin');
          return;

        case 'reminder_upcoming':
          // No reminder-specific deep-link route exists (no
          // /timeline/:reminderId) — reminder_id is delivered in
          // the payload (see the process-scheduled-notifications allowlist)
          // for potential future use, but today the screen itself has no
          // way to scroll-to/highlight a specific entry, so the correct
          // destination is the plain timeline screen.
          GoRouter.of(context).go(RouteNames.timeline);
          return;

        // A game's push (platform phase 5): that game, opened once.
        case 'game_invite':
        case 'game_turn':
        case 'game_reminder':
          unawaited(openGameFromPush(context, notification.data));
          return;

        default:
          GoRouter.of(context).go(RouteNames.home);
          return;
      }
    },
    // ── App-specific settings toggles ─────────────────────────────────────────
    settingToggles: [
      NotificationSettingToggle(
        label: 'Relationship Updates',
        description: 'Notifications about shared Attune activity',
        getValue: (state) => state.bookingRemindersEnabled,
        setValue: (notifier, value) =>
            notifier.setBookingRemindersEnabled(value),
      ),
      NotificationSettingToggle(
        label: 'Feature Announcements',
        description: 'Optional Attune updates and product notices',
        getValue: (state) => state.newShopsNearbyEnabled,
        setValue: (notifier, value) => notifier.setNewShopsNearbyEnabled(value),
      ),
    ],
  );
}
