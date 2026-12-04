// lib/features/notifications/presentation/providers/notification_state.dart

import 'package:attune/core/notifications/domain/entities/app_notification.dart';

/// State for notification list
class NotificationListState {
  final List<AppNotification> notifications;
  final bool isLoading;
  final String? error;
  final bool hasMore;

  const NotificationListState({
    this.notifications = const [],
    this.isLoading = false,
    this.error,
    this.hasMore = true,
  });

  NotificationListState copyWith({
    List<AppNotification>? notifications,
    bool? isLoading,
    String? error,
    bool? hasMore,
  }) {
    return NotificationListState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  factory NotificationListState.initial() => const NotificationListState();
}

/// State for notification settings
class NotificationSettingsState {
  final bool pushEnabled;
  final bool emailEnabled;
  final bool marketingEnabled;
  final bool bookingRemindersEnabled;
  final bool newShopsNearbyEnabled;
  final bool chatMessagePreviewEnabled;
  /// Planning to-do reminders (column `planning_todo_reminders`, default on).
  final bool planningTodoRemindersEnabled;
  /// Planning goal nudges (column `planning_goal_nudges`, default off).
  final bool planningGoalNudgesEnabled;
  final bool isLoading;
  final String? error;
  final bool isSaving;

  const NotificationSettingsState({
    this.pushEnabled = true,
    this.emailEnabled = false,
    this.marketingEnabled = true,
    this.bookingRemindersEnabled = true,
    this.newShopsNearbyEnabled = true,
    this.chatMessagePreviewEnabled = false,
    this.planningTodoRemindersEnabled = true,
    this.planningGoalNudgesEnabled = false,
    this.isLoading = false,
    this.error,
    this.isSaving = false,
  });

  NotificationSettingsState copyWith({
    bool? pushEnabled,
    bool? emailEnabled,
    bool? marketingEnabled,
    bool? bookingRemindersEnabled,
    bool? newShopsNearbyEnabled,
    bool? chatMessagePreviewEnabled,
    bool? planningTodoRemindersEnabled,
    bool? planningGoalNudgesEnabled,
    bool? isLoading,
    String? error,
    bool? isSaving,
  }) {
    return NotificationSettingsState(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      marketingEnabled: marketingEnabled ?? this.marketingEnabled,
      bookingRemindersEnabled:
          bookingRemindersEnabled ?? this.bookingRemindersEnabled,
      newShopsNearbyEnabled:
          newShopsNearbyEnabled ?? this.newShopsNearbyEnabled,
      chatMessagePreviewEnabled:
          chatMessagePreviewEnabled ?? this.chatMessagePreviewEnabled,
      planningTodoRemindersEnabled:
          planningTodoRemindersEnabled ?? this.planningTodoRemindersEnabled,
      planningGoalNudgesEnabled:
          planningGoalNudgesEnabled ?? this.planningGoalNudgesEnabled,
      isLoading: isLoading ?? this.isLoading,
      // Not carried over: the next load or save clears it.
      error: error,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}
