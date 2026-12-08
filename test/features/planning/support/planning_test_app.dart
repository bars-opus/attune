import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/flags/journal_onboarding_flag.dart';
import 'package:attune/features/location/domain/partner_distance.dart';
import 'package:attune/features/location/presentation/providers/presence_providers.dart';
import 'package:attune/app/app.dart' show appLocalizationsDelegates;
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/domain/planning_outbox.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/planning_workspace_flag.dart';
import 'package:attune/features/reminders/data/models/reminder_model.dart';
import 'package:attune/features/reminders/presentation/providers/reminders_providers.dart';
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart'
    as timeline_providers;
import 'package:attune/features/together/data/together_repository.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../chat/support/chat_test_harness.dart' show withScreenUtil;
import 'fake_planning_gateway.dart';

class _FakeRemindersListNotifier extends RemindersListNotifier {
  @override
  Future<List<ReminderModel>> build() async => const [];
}

List<Override> planningOverrides(
  FakePlanningGateway gateway, {
  MemoryOutboxStore? store,
  String userId = 'u-a',
  FakePlanningMediaGateway? media,
  PartnerDistance? partner,
  String? deviceTimezone,
  String? coupleName,
  bool mapEnabled = false,
  bool? journalOnboarding = false,
  bool workspaceR1 = true,
  bool workspaceR2 = true,
  bool workspaceR3 = true,
  bool workspaceR4 = true,
  bool workspaceR5 = true,
  bool workspaceR6 = true,
  bool workspaceR7 = true,
  bool billsV2 = false,
  Future<bool>? billsV2Flag,
  // The Round 6 flag's answer, to hold it loading (null: workspaceR6 now).
  Future<bool>? workspaceR6Flag,
}) =>
    [
      // Planning workspace Round 1 UI (seeded on).
      planningWorkspaceR1Provider.overrideWith((ref) async => workspaceR1),
      // Round 2: Wishlist and gifts (seeded on).
      planningWorkspaceR2Provider.overrideWith((ref) async => workspaceR2),
      // Round 3: Groceries (seeded on).
      planningWorkspaceR3Provider.overrideWith((ref) async => workspaceR3),
      // Round 4: To-dos (seeded on).
      planningWorkspaceR4Provider.overrideWith((ref) async => workspaceR4),
      // Round 5: Goals (seeded on).
      planningWorkspaceR5Provider.overrideWith((ref) async => workspaceR5),
      // Round 6: Money and big days (seeded on).
      planningWorkspaceR6Provider.overrideWith((ref) => workspaceR6Flag ?? Future.value(workspaceR6)),
      // Round 7: the rest (seeded on).
      planningWorkspaceR7Provider.overrideWith((ref) async => workspaceR7),
      // Home & bills v2 (2026-12-08): off unless a test asks, so the older
      // bill tests read the flag-off app.
      planningBillsV2Provider.overrideWith((ref) => billsV2Flag ?? Future.value(billsV2)),
      // Journal onboarding (Spec 2's setup before the first home read): off
      // unless a test asks, so the journal opens as it always has. Null:
      // the real flag provider (the test overrides its reader).
      if (journalOnboarding != null)
        journalOnboardingEnabledProvider.overrideWith((ref) => journalOnboarding),
      // The couple's chosen name (null: none chosen yet).
      coupleNameProvider.overrideWith((ref, relationshipId) async => coupleName),
      planningRepositoryProvider.overrideWithValue(PlanningRepository(gateway)),
      // The dual clock reads presence; Planning reports the device zone.
      partnerDistanceProvider.overrideWith((ref, relationshipId) => Stream.value(partner)),
      coupleMapEnabledProvider.overrideWith((ref) async => mapEnabled),
      planningDeviceTimezoneProvider.overrideWith((ref) async => deviceTimezone),
      planningMediaGatewayProvider.overrideWithValue(media ?? FakePlanningMediaGateway()),
      planningChangeSignalProvider.overrideWith((ref, relationshipId) => const Stream<void>.empty()),
      planningOutboxStoreProvider.overrideWithValue(store ?? MemoryOutboxStore()),
      planningConflictStoreProvider.overrideWithValue(MemoryOutboxStore()),
      planningOutboxSleepProvider.overrideWithValue((_) async {}),
      planningCurrentUserIdProvider.overrideWithValue(userId),
      // The Planning home's Calendar tab is the shared TimelineScreen.
      timeline_providers.currentUserIdProvider.overrideWithValue(null),
      timeline_providers.currentRelationshipIdProvider.overrideWith((ref) async => 'r1'),
      timeline_providers.timelineEventsProvider.overrideWith((ref, month) async => []),
      remindersListProvider.overrideWith(_FakeRemindersListNotifier.new),
      // The Calendar tab is now the Together screen (Together plan 1b R1).
      togetherRepositoryProvider.overrideWithValue(
        TogetherRepository(_EmptyTogetherGateway()),
      ),
      timeline_providers.togetherChangeSignalProvider.overrideWith(
        (ref, relationshipId) => const Stream<void>.empty(),
      ),
      togetherMeProvider.overrideWithValue(userId),
      togetherPartnerIdProvider.overrideWith((ref) async => null),
    ];

Widget planningTestApp(
  FakePlanningGateway gateway,
  Widget home, {
  MemoryOutboxStore? store,
  ThemeMode themeMode = ThemeMode.light,
  String? coupleName,
  bool mapEnabled = false,
  bool? journalOnboarding = false,
  bool workspaceR1 = true,
  bool workspaceR2 = true,
  bool workspaceR3 = true,
  bool workspaceR4 = true,
  bool workspaceR5 = true,
  bool workspaceR6 = true,
  bool workspaceR7 = true,
  bool billsV2 = false,
  Future<bool>? billsV2Flag,
  // The Round 6 flag's answer, to hold it loading (null: workspaceR6 now).
  Future<bool>? workspaceR6Flag,
  FakePlanningMediaGateway? media,
  List<Override> overrides = const [],
}) =>
    ProviderScope(
      overrides: [
        ...planningOverrides(gateway, store: store, media: media, coupleName: coupleName, mapEnabled: mapEnabled,
            journalOnboarding: journalOnboarding, workspaceR1: workspaceR1, workspaceR2: workspaceR2, workspaceR3: workspaceR3, workspaceR4: workspaceR4, workspaceR5: workspaceR5, workspaceR6: workspaceR6, workspaceR7: workspaceR7, billsV2: billsV2, billsV2Flag: billsV2Flag, workspaceR6Flag: workspaceR6Flag),
        ...overrides,
      ],
      // The app's shared widgets (ErrorStateWidget, CardInkWell, AppButton...)
      // size with flutter_screenutil, exactly as in the app.
      child: withScreenUtil(MaterialApp(
        localizationsDelegates: appLocalizationsDelegates, // exactly the app's
        theme: ThemeData(useMaterial3: true),
        darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
        themeMode: themeMode,
        home: home,
      )),
    );

/// Together with nothing on it.
class _EmptyTogetherGateway implements TogetherRpcGateway {
  @override
  Future<dynamic> rpc(String function, {Map<String, dynamic>? params}) async =>
      const [];
}
