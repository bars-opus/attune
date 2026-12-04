import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;
import 'package:flutter/foundation.dart';
import 'package:attune/core/notes/note_section.dart';
import 'package:attune/core/notifications/presentation/providers/notification_provider.dart';
import 'package:attune/core/notifications/presentation/providers/notification_state.dart';
import 'package:attune/core/notifications/services/onesignal_service.dart';
import 'package:attune/core/notifications/services/push_permission_policy.dart';
import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens Attune's notifications page in the phone's settings (owner
/// 2026-12-02): straight there on iOS 16+ and Android; elsewhere, or if that
/// fails, Attune's own settings page, one tap away. Replaceable in tests.
final phoneSettingsOpenerProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    try {
      final opened = await const MethodChannel(
        'attune/notification_settings',
      ).invokeMethod<bool>('open');
      if (opened ?? false) return;
    } catch (_) {
      // No such call on this platform: the general page below.
    }
    await openAppSettings();
  },
);

/// Settings -> Notifications (owner 2026-12-01). Only what works: this
/// phone's permission, the chat's pushes (process-chat-notification-outbox
/// and the chat safety notice read push_enabled) and their previews, and
/// Planning's to-do reminders and goal nudges (planning_enqueue_reminders
/// reads planning_todo_reminders and planning_goal_nudges; plan 2026-12-03
/// Task 10). The table's email, marketing and booking columns are read by
/// nothing, so they have no switch. Every switch saves at once and goes
/// back, with a calm message, if the save fails.
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen>
    with WidgetsBindingObserver {
  /// The account's settings have been read once: from then a failure is a
  /// message, never the whole page.
  bool _loaded = false;
  bool _asking = false;
  late bool _allowed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _allowed = ref.read(pushAskerProvider).permissionGranted;
    Future.microtask(_load);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back from the phone's Settings: the permission may have changed.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    final allowed = ref.read(pushAskerProvider).permissionGranted;
    if (allowed != _allowed) setState(() => _allowed = allowed);
  }

  Future<void> _load() async {
    if (!mounted) return;
    await ref.read(notificationSettingsProvider.notifier).loadSettings();
    if (!mounted) return;
    if (ref.read(notificationSettingsProvider).error == null) {
      setState(() => _loaded = true);
    }
  }

  Future<void> _turnOn() async {
    if (_asking) return;
    setState(() => _asking = true);
    await ref.read(pushAskerProvider).askInContext(PushAskContext.r4);
    if (!mounted) return;
    setState(() {
      _asking = false;
      _allowed = ref.read(pushAskerProvider).permissionGranted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationSettingsProvider);
    ref.listen<NotificationSettingsState>(notificationSettingsProvider, (
      previous,
      next,
    ) {
      // A switch that couldn't be saved has gone back to where it was.
      if (_loaded && next.error != null && next.error != previous?.error) {
        context.showErrorSnackbar("Couldn't save that. Please try again.");
      }
    });
    return Scaffold(
      appBar: const CircleAppBar(title: Text('Notifications')),
      body:
          _loaded
              ? _settings(state)
              : Center(
                child:
                    state.error == null
                        ? const CircularLoadingIndicator()
                        : ErrorStateWidget(
                          title: "Couldn't load your notification settings",
                          // Debug builds show the real reason (owner
                          // 2026-12-02); release keeps the plain words.
                          subtitle:
                              kDebugMode
                                  ? '${state.error}'
                                  : 'Check your connection and try again.',
                          onPrimaryAction: _load,
                        ),
              ),
    );
  }

  Widget _settings(NotificationSettingsState state) {
    final notifier = ref.read(notificationSettingsProvider.notifier);
    final l = AppLocalizations.of(context)!;
    return ListView(
      children: [
        NoteSection(
          title: 'This phone',
          children: [
            InfoRowWidget(
              // Icons in the middle of their rows (owner 2026-12-02).
              pinAvatar: false,
              title:
                  _allowed
                      ? 'Notifications are on'
                      : 'Notifications are off',
              subtitle:
                  _allowed
                      ? "Tap to change this in your phone's settings."
                      : 'Attune can\'t tell you anything on this phone.',
              icon:
                  _allowed
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
              showAvatar: false,
              // On: a tap opens Attune's page in the phone's settings, where
              // notifications are (owner 2026-12-02). Coming back re-reads
              // it (didChangeAppLifecycleState).
              // A link icon, not an arrow: it leaves the app (owner
              // 2026-12-02).
              showTrailingArrow: false,
              showDivider: false,
              onTap:
                  _allowed
                      ? () => ref.read(phoneSettingsOpenerProvider)()
                      : null,
              trailing:
                  _allowed
                      ? Icon(
                        Icons.open_in_new_rounded,
                        size: 20,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      )
                      : TextButton(
                        onPressed: _asking ? null : _turnOn,
                        child: const Text('Turn on'),
                      ),
            ),
          ],
        ),
        NoteSection(
          title: 'Chat',
          children: [
            _labelled(InfoRowWidget(
              key: const ValueKey('notif-chat'),
              // Icons in the middle of their rows (owner 2026-12-02).
              pinAvatar: false,
              title: 'Chat notifications',
              subtitle:
                  'Messages and reactions from your partner, and safety notices about your chat.',
              icon: Icons.chat_bubble_outline_rounded,
              showAvatar: false,
              isToggleItem: true,
              toggleValue: state.pushEnabled,
              onToggleChanged: (on) {
                if (!state.isSaving) notifier.setPushEnabled(on);
              },
            )),
            _labelled(InfoRowWidget(
              key: const ValueKey('notif-previews'),
              // Icons in the middle of their rows (owner 2026-12-02).
              pinAvatar: false,
              title: 'Show message previews',
              subtitle:
                  'Off, a notification says only that there is a new message.',
              icon: Icons.visibility_outlined,
              showAvatar: false,
              showDivider: false,
              isToggleItem: true,
              toggleValue:
                  state.pushEnabled && state.chatMessagePreviewEnabled,
              onToggleChanged: (on) {
                if (!state.isSaving && state.pushEnabled) {
                  notifier.setChatMessagePreviewEnabled(on);
                }
              },
            )),
          ],
        ),
        // Planning to-dos plan, Task 10: read by planning_enqueue_reminders.
        NoteSection(
          title: l.notif_planningSection,
          children: [
            _labelled(InfoRowWidget(
              key: const ValueKey('notif-todo-reminders'),
              pinAvatar: false,
              title: l.notif_todoReminders,
              subtitle: l.notif_todoRemindersSub,
              icon: Icons.checklist_rounded,
              showAvatar: false,
              isToggleItem: true,
              toggleValue: state.planningTodoRemindersEnabled,
              // InfoRowWidget's switch has no touch of its own.
              onToggleChanged: withSelectionHaptic<bool>((on) {
                if (!state.isSaving) {
                  notifier.setPlanningTodoRemindersEnabled(on);
                }
              }),
            )),
            _labelled(InfoRowWidget(
              key: const ValueKey('notif-goal-nudges'),
              pinAvatar: false,
              title: l.notif_goalNudges,
              subtitle: l.notif_goalNudgesSub,
              icon: Icons.flag_outlined,
              showAvatar: false,
              showDivider: false,
              isToggleItem: true,
              toggleValue: state.planningGoalNudgesEnabled,
              onToggleChanged: withSelectionHaptic<bool>((on) {
                if (!state.isSaving) notifier.setPlanningGoalNudgesEnabled(on);
              }),
            )),
          ],
        ),
      ],
    );
  }

  /// A switch row is one labelled control for screen readers: its title and
  /// subtitle name the switch (InfoRowWidget leaves toggle rows unmerged).
  Widget _labelled(Widget row) => MergeSemantics(child: row);
}
