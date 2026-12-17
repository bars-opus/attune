// lib/features/relationships/data/relationship_lifecycle_service.dart
import 'package:attune/features/auth/providers/auth_provider.dart'
    show authStateProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/relationship_lifecycle.dart';

/// Thrown when ending a relationship fails, mirroring
/// RelationshipInviteException's shape (relationship_invite_service.dart)
/// so error handling stays consistent across this feature area.
class RelationshipLifecycleException implements Exception {
  const RelationshipLifecycleException(
    this.message, {
    this.alreadyChanged = false,
  });

  /// Debug text only; the UI shows its own words.
  final String message;

  /// The shared space was already in another state (not active, not paused,
  /// not ended); the UI says so instead of the generic failure.
  final bool alreadyChanged;

  @override
  String toString() => 'RelationshipLifecycleException: $message';
}

typedef LifecycleRpc =
    Future<dynamic> Function(String fn, [Map<String, dynamic>? params]);

/// Pause, resume, end and seal a shared space (Spec 3a; research 05 D.1).
/// Every transition is an RPC run as the caller; none notifies anyone.
class RelationshipLifecycleService {
  RelationshipLifecycleService({SupabaseClient? client, LifecycleRpc? rpc})
    : _client = client,
      _rpc = rpc;

  final SupabaseClient? _client;
  final LifecycleRpc? _rpc;
  static const _timeout = Duration(seconds: 30);

  Future<dynamic> _call(String fn, [Map<String, dynamic>? params]) {
    final rpc = _rpc;
    if (rpc != null) return rpc(fn, params);
    final client = _client ?? Supabase.instance.client;
    return client.rpc(fn, params: params).timeout(_timeout);
  }

  Future<void> _transition(String fn, String relationshipId) async {
    try {
      await _call(fn, {'p_relationship_id': relationshipId});
    } catch (error) {
      if (error is PostgrestException &&
          (error.message.contains('lifecycle:not_active') ||
              error.message.contains('lifecycle:not_paused') ||
              error.message.contains('lifecycle:not_ended'))) {
        throw const RelationshipLifecycleException(
          'This shared space has already changed. Reopen Chat to see the latest.',
          alreadyChanged: true,
        );
      }
      throw const RelationshipLifecycleException(
        "Couldn't do that. Please try again.",
      );
    }
  }

  /// Spec 3a (R3-15): the RPC directly, as the caller. The old edge
  /// function ran it with the service role, which has no auth.uid().
  Future<void> endRelationship({required String relationshipId}) =>
      _transition('end_relationship', relationshipId);

  Future<void> pause(String relationshipId) =>
      _transition('pause_relationship', relationshipId);

  Future<void> resume(String relationshipId) =>
      _transition('resume_relationship', relationshipId);

  Future<void> seal(String relationshipId) =>
      _transition('seal_my_side', relationshipId);

  Future<RelationshipLifecycle?> fetchLifecycle() async {
    final rows = await _call('get_my_relationship_lifecycle') as List<dynamic>?;
    if (rows == null || rows.isEmpty) return null;
    return RelationshipLifecycle.fromRow(
      Map<String, dynamic>.from(rows.first as Map),
    );
  }
}

/// Looks up the caller's relationship id among [statuses]; a seam so the
/// providers below can be tested without Supabase.
typedef RelationshipIdLookup =
    Future<String?> Function({
      required String userId,
      required List<String> statuses,
    });

final relationshipIdLookupProvider = Provider<RelationshipIdLookup>(
  (ref) => ({required userId, required statuses}) async {
    final row =
        await Supabase.instance.client
            .from('relationships')
            .select('id')
            .inFilter('status', statuses)
            .or('user_a.eq.$userId,user_b.eq.$userId')
            .limit(1)
            .maybeSingle();
    return row?['id'] as String?;
  },
);

/// The signed-in person's id as the relationship lookups see it: follows
/// the auth state, so a sign-out or a different account reads afresh
/// (settings audit R3). Before the first auth event, the restored session.
final relationshipLookupUserIdProvider = Provider<String?>((ref) {
  final auth = ref.watch(authStateProvider);
  if (auth.hasValue) return auth.value?.id;
  try {
    return Supabase.instance.client.auth.currentUser?.id;
  } catch (_) {
    return null;
  }
});

/// The caller's current active (status = 'active') relationship id, or
/// null if none. Read on-demand inside onTap closures (not at
/// SettingsConfig build time). Re-read on any change of account; also
/// invalidated after link, pause, resume and end
/// ([invalidateRelationshipIds]).
final activeRelationshipIdProvider = FutureProvider<String?>((ref) async {
  final userId = ref.watch(relationshipLookupUserIdProvider);
  if (userId == null) return null;
  return ref.watch(relationshipIdLookupProvider)(
    userId: userId,
    statuses: const ['active'],
  );
});

/// The caller's relationship that can still be ended or resumed: active or
/// paused (end_relationship accepts both; settings audit B1). Pause keeps
/// [activeRelationshipIdProvider], so it never acts on a paused space.
final activeOrPausedRelationshipIdProvider = FutureProvider<String?>((
  ref,
) async {
  final userId = ref.watch(relationshipLookupUserIdProvider);
  if (userId == null) return null;
  return ref.watch(relationshipIdLookupProvider)(
    userId: userId,
    statuses: const ['active', 'paused'],
  );
});

/// Forgets both cached relationship ids, after a link, pause, resume or end.
void invalidateRelationshipIds(BuildContext context) {
  try {
    final container = ProviderScope.containerOf(context, listen: false);
    container.invalidate(activeRelationshipIdProvider);
    container.invalidate(activeOrPausedRelationshipIdProvider);
  } catch (_) {}
}
