// Owner 2026-12-01: Settings -> Notifications, with only the switches the
// server reads; a failed save goes back and says so.
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/notifications/data/repositories/notification_repository_interface.dart';
import 'package:attune/core/notifications/presentation/providers/notification_provider.dart';
import 'package:attune/core/notifications/presentation/providers/notification_settings_notifier.dart';
import 'package:attune/core/notifications/presentation/screens/notification_settings_screen.dart';
import 'package:attune/core/notifications/services/onesignal_service.dart';
import 'package:attune/core/utils/screen_util_config.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_push_asker.dart';

class _Repo extends Fake implements NotificationRepositoryInterface {
  Object? failWith;
  bool push = true;
  bool preview = false;
  /// Null: the row has no Planning keys (the column defaults apply).
  bool? todos;
  bool? goals;
  final saved = <(bool?, bool?)>[];
  final savedPlanning =
      <({bool? planningTodoRemindersEnabled, bool? planningGoalNudgesEnabled})>[];

  @override
  Future<Map<String, dynamic>> getNotificationSettings(String userId) async {
    if (failWith != null) throw failWith!;
    return {
      'push_enabled': push,
      'chat_message_preview_enabled': preview,
      if (todos != null) 'planning_todo_reminders': todos,
      if (goals != null) 'planning_goal_nudges': goals,
    };
  }

  @override
  Future<void> updateNotificationSettings({
    required String userId,
    bool? pushEnabled,
    bool? emailEnabled,
    bool? marketingEnabled,
    bool? bookingRemindersEnabled,
    bool? newShopsNearbyEnabled,
    bool? chatMessagePreviewEnabled,
    bool? planningTodoRemindersEnabled,
    bool? planningGoalNudgesEnabled,
  }) async {
    if (failWith != null) throw failWith!;
    if (pushEnabled != null || chatMessagePreviewEnabled != null) {
      saved.add((pushEnabled, chatMessagePreviewEnabled));
    }
    if (planningTodoRemindersEnabled != null ||
        planningGoalNudgesEnabled != null) {
      savedPlanning.add((
        planningTodoRemindersEnabled: planningTodoRemindersEnabled,
        planningGoalNudgesEnabled: planningGoalNudgesEnabled,
      ));
    }
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Repo repo, {
  FakePushAsker? asker,
  double textScale = 1,
  Future<void> Function()? openPhoneSettings,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        pushAskerProvider.overrideWithValue(asker ?? FakePushAsker(granted: true)),
        phoneSettingsOpenerProvider.overrideWithValue(
          openPhoneSettings ?? () async {},
        ),
        notificationSettingsProvider.overrideWith(
          (ref) => NotificationSettingsNotifier(repository: repo, userId: 'u1'),
        ),
      ],
      child: ScreenUtilConfig.builder(
        builder:
            (_) => MaterialApp(
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder:
                  (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(textScale)),
                    child: child!,
                  ),
              home: const NotificationSettingsScreen(),
            ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _switchIn(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(Switch),
);

bool _valueOf(WidgetTester tester, String key) =>
    tester.widget<Switch>(_switchIn(key)).value;

Future<void> _tapSwitch(WidgetTester tester, String key) async {
  await tester.ensureVisible(_switchIn(key));
  await tester.pumpAndSettle();
  await tester.tap(_switchIn(key));
}

void main() {
  testWidgets('only the switches that work; each saves', (tester) async {
    final repo = _Repo();
    await _pump(tester, repo);
    expect(find.byType(Switch), findsNWidgets(4));
    expect(find.textContaining('Marketing'), findsNothing);
    expect(find.textContaining('mail'), findsNothing);
    await _tapSwitch(tester, 'notif-previews');
    await tester.pumpAndSettle();
    await _tapSwitch(tester, 'notif-chat');
    await tester.pumpAndSettle();
    expect(repo.saved, [(null, true), (false, null)]);
    expect(repo.savedPlanning, isEmpty);
  });

  testWidgets('chat off: previews read off and cannot be turned on', (
    tester,
  ) async {
    final repo = _Repo()
      ..push = false
      ..preview = true;
    await _pump(tester, repo);
    expect(_valueOf(tester, 'notif-previews'), isFalse);
    await _tapSwitch(tester, 'notif-previews');
    await tester.pumpAndSettle();
    expect(repo.saved, isEmpty);
  });

  testWidgets('a failed save goes back and says so, the page stays', (
    tester,
  ) async {
    final repo = _Repo();
    await _pump(tester, repo);
    repo.failWith = StateError('offline');
    await _tapSwitch(tester, 'notif-chat');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining("Couldn't save that"), findsOneWidget);
    expect(find.textContaining('StateError'), findsNothing);
    expect(_valueOf(tester, 'notif-chat'), isTrue);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('a failed read: says so, then tries again', (tester) async {
    final repo = _Repo()..failWith = StateError('offline');
    await _pump(tester, repo);
    expect(
      find.text("Couldn't load your notification settings"),
      findsOneWidget,
    );
    expect(find.textContaining('StateError'), findsNothing);
    repo.failWith = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsNWidgets(4));
  });

  // Owner 2026-12-02: on, a tap opens Attune's page in the phone's settings.
  testWidgets('on: a tap opens the phone\'s settings', (tester) async {
    var opened = 0;
    await _pump(tester, _Repo(), openPhoneSettings: () async => opened++);
    expect(find.text("Tap to change this in your phone's settings."), findsOneWidget);
    await tester.tap(find.text('Notifications are on'));
    await tester.pumpAndSettle();
    expect(opened, 1);
  });

  testWidgets('off on this phone: Turn on asks', (tester) async {
    final asker = FakePushAsker();
    await _pump(tester, _Repo(), asker: asker);
    expect(find.text('Notifications are off'), findsOneWidget);
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();
    expect(asker.asked, hasLength(1));
    expect(find.text('Notifications are on'), findsOneWidget);
  });

  for (final scale in [1.3, 2.0]) {
    testWidgets('fits at text $scale, on and off', (tester) async {
      await _pump(tester, _Repo(), textScale: scale);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _Repo(), textScale: scale, asker: FakePushAsker());
      expect(tester.takeException(), isNull);
      expect(find.text('Turn on'), findsOneWidget);
    });
  }

  // Planning to-dos plan, Task 10: the two Planning switches.
  testWidgets('the Planning switches: to-dos on, goal nudges off by default', (
    tester,
  ) async {
    await _pump(tester, _Repo());
    expect(find.text('Planning'), findsOneWidget);
    expect(find.text('To-do reminders'), findsOneWidget);
    expect(
      find.text('One morning reminder on the day a to-do is due.'),
      findsOneWidget,
    );
    expect(find.text('Goal nudges'), findsOneWidget);
    expect(
      find.text('At most once a week, when a goal falls behind its pace.'),
      findsOneWidget,
    );
    expect(_valueOf(tester, 'notif-todo-reminders'), isTrue);
    expect(_valueOf(tester, 'notif-goal-nudges'), isFalse);
  });

  testWidgets('the Planning switches read the saved values', (tester) async {
    await _pump(
      tester,
      _Repo()
        ..todos = false
        ..goals = true,
    );
    expect(_valueOf(tester, 'notif-todo-reminders'), isFalse);
    expect(_valueOf(tester, 'notif-goal-nudges'), isTrue);
  });

  testWidgets('each Planning switch saves at once', (tester) async {
    final repo = _Repo();
    await _pump(tester, repo);
    await _tapSwitch(tester, 'notif-goal-nudges');
    await tester.pumpAndSettle();
    expect(_valueOf(tester, 'notif-goal-nudges'), isTrue);
    await _tapSwitch(tester, 'notif-todo-reminders');
    await tester.pumpAndSettle();
    expect(_valueOf(tester, 'notif-todo-reminders'), isFalse);
    expect(repo.savedPlanning, [
      (planningTodoRemindersEnabled: null, planningGoalNudgesEnabled: true),
      (planningTodoRemindersEnabled: false, planningGoalNudgesEnabled: null),
    ]);
    // Chat's switches are untouched by a Planning save.
    expect(repo.saved, isEmpty);
    expect(_valueOf(tester, 'notif-chat'), isTrue);
  });

  testWidgets('a failed Planning save goes back and says so', (tester) async {
    final repo = _Repo();
    await _pump(tester, repo);
    repo.failWith = StateError('offline');
    await _tapSwitch(tester, 'notif-goal-nudges');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining("Couldn't save that"), findsOneWidget);
    expect(find.textContaining('StateError'), findsNothing);
    expect(_valueOf(tester, 'notif-goal-nudges'), isFalse);
    expect(_valueOf(tester, 'notif-todo-reminders'), isTrue);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('200% text: the Planning rows fit', (tester) async {
    final repo = _Repo();
    await _pump(tester, repo, textScale: 2.0, size: const Size(320, 640));
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('notif-goal-nudges')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Goal nudges'), findsOneWidget);
  });

  testWidgets('labels and 48dp', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _Repo());
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
