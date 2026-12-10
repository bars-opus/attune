// Planning workspace Round 1 (plan
// docs/superpowers/plans/2026-12-04-planning-workspace-round1.md): the
// `planning_workspace_r1` feature flag. Off hides the round's new client UI
// only (item details beyond today's four fields, Ask, cheers, reminders,
// the activity switch); the server keeps working either way.
import 'package:attune/features/chat/domain/services/chat_feature_flags.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';

/// The `feature_flags` key.
const kPlanningWorkspaceR1Flag = 'planning_workspace_r1';

/// Whether the round's UI is on, read once per app run. A missing row is
/// off (ChatFeatureFlags' default for an unknown key).
final planningWorkspaceR1Provider = FutureProvider<bool>((ref) async {
  final row = await Supabase.instance.client
      .from('feature_flags')
      .select('enabled')
      .eq('key', kPlanningWorkspaceR1Flag)
      .maybeSingle()
      .timeout(const Duration(seconds: 10));
  return row == null
      ? ChatFeatureFlags.defaultFor(kPlanningWorkspaceR1Flag)
      : row['enabled'] == true;
});

/// The flag as a plain bool for UI: off until it is known.
final planningWorkspaceOnProvider = Provider<bool>(
  (ref) => ref.watch(planningWorkspaceR1Provider).valueOrNull ?? false,
);

/// Round 2 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round2.md):
/// Wishlist and gifts. Off hides the Wishlist's sides, claims, ideas and
/// totals (a Wishlist then reads as a plain list of names), the Wishlist
/// tool and the Wishlist budget source. The server works either way.
const kPlanningWorkspaceR2Flag = 'planning_workspace_r2';

final planningWorkspaceR2Provider = FutureProvider<bool>((ref) async {
  final row = await Supabase.instance.client
      .from('feature_flags')
      .select('enabled')
      .eq('key', kPlanningWorkspaceR2Flag)
      .maybeSingle()
      .timeout(const Duration(seconds: 10));
  return row == null
      ? ChatFeatureFlags.defaultFor(kPlanningWorkspaceR2Flag)
      : row['enabled'] == true;
});

/// Round 2's flag as a plain bool for UI: off until it is known.
final planningWorkspaceR2OnProvider = Provider<bool>(
  (ref) => ref.watch(planningWorkspaceR2Provider).valueOrNull ?? false,
);

/// Round 3 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round3.md):
/// Groceries. Off: a shopping list reads as today's checklist (no aisles,
/// price, Bought before, "I'm at the shop" or Estimated total source). The
/// server works either way.
const kPlanningWorkspaceR3Flag = 'planning_workspace_r3';

final planningWorkspaceR3Provider = FutureProvider<bool>((ref) async {
  final row = await Supabase.instance.client
      .from('feature_flags')
      .select('enabled')
      .eq('key', kPlanningWorkspaceR3Flag)
      .maybeSingle()
      .timeout(const Duration(seconds: 10));
  return row == null
      ? ChatFeatureFlags.defaultFor(kPlanningWorkspaceR3Flag)
      : row['enabled'] == true;
});

/// Round 3's flag as a plain bool for UI: off until it is known.
final planningWorkspaceR3OnProvider = Provider<bool>(
  (ref) => ref.watch(planningWorkspaceR3Provider).valueOrNull ?? false,
);

/// Round 4 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round4.md):
/// To-dos. Off hides "Take turns" (a stored rule is kept on every save),
/// the turn labels and the Today / Upcoming views; the To-dos tabs read
/// Mine / Both of us / Overdue / Done. The server works either way.
const kPlanningWorkspaceR4Flag = 'planning_workspace_r4';

final planningWorkspaceR4Provider = FutureProvider<bool>((ref) async {
  final row = await Supabase.instance.client
      .from('feature_flags')
      .select('enabled')
      .eq('key', kPlanningWorkspaceR4Flag)
      .maybeSingle()
      .timeout(const Duration(seconds: 10));
  return row == null
      ? ChatFeatureFlags.defaultFor(kPlanningWorkspaceR4Flag)
      : row['enabled'] == true;
});

/// Round 4's flag as a plain bool for UI: off until it is known.
final planningWorkspaceR4OnProvider = Provider<bool>(
  (ref) => ref.watch(planningWorkspaceR4Provider).valueOrNull ?? false,
);

/// Round 5 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
/// Goals. Off hides the habit kind choice, Change kind, who-and-when on
/// contributions, the chart, the weekly check-in and the celebration card;
/// a habit then shows as a plain count. The server works either way.
const kPlanningWorkspaceR5Flag = 'planning_workspace_r5';

final planningWorkspaceR5Provider = FutureProvider<bool>((ref) async {
  final row = await Supabase.instance.client
      .from('feature_flags')
      .select('enabled')
      .eq('key', kPlanningWorkspaceR5Flag)
      .maybeSingle()
      .timeout(const Duration(seconds: 10));
  return row == null
      ? ChatFeatureFlags.defaultFor(kPlanningWorkspaceR5Flag)
      : row['enabled'] == true;
});

/// Round 5's flag as a plain bool for UI: off until it is known.
final planningWorkspaceR5OnProvider = Provider<bool>(
  (ref) => ref.watch(planningWorkspaceR5Provider).valueOrNull ?? false,
);

/// Round 6 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
/// Money and big days. Off hides bill repeat, Percent split, choice columns,
/// table counts and search, and the private pick list (it then reads as a
/// plain list of names). The server works either way.
const kPlanningWorkspaceR6Flag = 'planning_workspace_r6';

final planningWorkspaceR6Provider = FutureProvider<bool>((ref) async {
  final row = await Supabase.instance.client
      .from('feature_flags')
      .select('enabled')
      .eq('key', kPlanningWorkspaceR6Flag)
      .maybeSingle()
      .timeout(const Duration(seconds: 10));
  return row == null
      ? ChatFeatureFlags.defaultFor(kPlanningWorkspaceR6Flag)
      : row['enabled'] == true;
});

/// Round 6's flag as a plain bool for UI: off until it is known.
final planningWorkspaceR6OnProvider = Provider<bool>(
  (ref) => ref.watch(planningWorkspaceR6Provider).valueOrNull ?? false,
);

/// Round 7 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
/// the rest. Off hides the Date nights ideas card, Surprise us and the log,
/// the itinerary's day groups and the countdown's "Pick your dates" state.
/// The server works either way.
const kPlanningWorkspaceR7Flag = 'planning_workspace_r7';

final planningWorkspaceR7Provider = FutureProvider<bool>((ref) async {
  final row = await Supabase.instance.client
      .from('feature_flags')
      .select('enabled')
      .eq('key', kPlanningWorkspaceR7Flag)
      .maybeSingle()
      .timeout(const Duration(seconds: 10));
  return row == null
      ? ChatFeatureFlags.defaultFor(kPlanningWorkspaceR7Flag)
      : row['enabled'] == true;
});

/// Round 7's flag as a plain bool for UI: off until it is known.
final planningWorkspaceR7OnProvider = Provider<bool>(
  (ref) => ref.watch(planningWorkspaceR7Provider).valueOrNull ?? false,
);

/// Home & bills v2 (plan docs/superpowers/plans/2026-12-08-home-bills.md):
/// bills by due date with tags, every 3 months / every year, "How much
/// this time?", prepaid top-ups and the Spent tab. Off: bills as in
/// Round 6. The server works either way.
const kPlanningBillsV2Flag = 'planning_bills_v2';

final planningBillsV2Provider = FutureProvider<bool>((ref) async {
  final row = await Supabase.instance.client
      .from('feature_flags')
      .select('enabled')
      .eq('key', kPlanningBillsV2Flag)
      .maybeSingle()
      .timeout(const Duration(seconds: 10));
  return row == null
      ? ChatFeatureFlags.defaultFor(kPlanningBillsV2Flag)
      : row['enabled'] == true;
});

/// Bills v2's flag as a plain bool for UI: off until it is known.
/// Subscriptions phase 3: and only with Couples. Without it the bills show
/// in the v1 view, readable and editable (a 3-month or yearly repeat is
/// kept: v1 sends a repeat only when it is changed).
final planningBillsV2OnProvider = Provider.autoDispose<bool>(
  (ref) =>
      (ref.watch(planningBillsV2Provider).valueOrNull ?? false) &&
      ref.watch(premiumAccessProvider).allows(PremiumNeed.couples),
);
