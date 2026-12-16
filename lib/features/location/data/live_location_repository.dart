import 'dart:async';

import 'package:attune/features/location/domain/live_location.dart';
import 'package:attune/features/location/domain/send_location.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The live location server seam: the RPCs and a change signal for one
/// space (tests use a fake).
abstract class LiveLocationGateway {
  Future<dynamic> rpc(String fn, {Map<String, dynamic>? params});

  /// Fires whenever a live share in [relationshipId] changes (started, a new
  /// point, ended). A signal only: the reads go through the RPCs, which
  /// show a point only while the share is live.
  Stream<void> changes(String relationshipId);
}

class SupabaseLiveLocationGateway implements LiveLocationGateway {
  SupabaseLiveLocationGateway(this._supabase);
  final SupabaseClient _supabase;

  @override
  Future<dynamic> rpc(String fn, {Map<String, dynamic>? params}) =>
      _supabase.rpc(fn, params: params);

  @override
  Stream<void> changes(String relationshipId) {
    late final StreamController<void> controller;
    RealtimeChannel? channel;
    controller = StreamController<void>.broadcast(
      onListen: () {
        // Members of the space only (RLS on live_location_shares); the
        // payload carries times, never a point (column grants).
        channel = _supabase
            .channel('live-location:$relationshipId')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'live_location_shares',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'relationship_id',
                value: relationshipId,
              ),
              callback: (_) {
                if (!controller.isClosed) controller.add(null);
              },
            )
            .subscribe((status, _) {
              // A (re)subscribe may have missed changes: read again.
              if (status == RealtimeSubscribeStatus.subscribed &&
                  !controller.isClosed) {
                controller.add(null);
              }
            });
      },
      onCancel: () {
        final c = channel;
        channel = null;
        if (c != null) unawaited(_supabase.removeChannel(c));
      },
    );
    return controller.stream;
  }
}

/// Live location's server calls. Never logs a coordinate.
class LiveLocationRepository {
  LiveLocationRepository(this._gateway);
  final LiveLocationGateway _gateway;

  /// Starts a share (and its card in the chat) with the first point. Throws
  /// when the server refuses or cannot be reached.
  Future<LiveLocationShare> start({
    required String relationshipId,
    required LiveShareDuration duration,
    required LocationFix fix,
  }) async {
    final raw = await _gateway.rpc(
      'start_live_location',
      params: {
        'p_relationship_id': relationshipId,
        'p_minutes': duration.minutes,
        'p_latitude': fix.lat,
        'p_longitude': fix.lng,
        'p_accuracy_m': fix.accuracyM,
      },
    );
    final share = LiveLocationShare.tryParse(raw);
    if (share == null) throw StateError('live_location:bad_reply');
    return share;
  }

  /// The newest point. 'ended' when the share is over (stopped, time up,
  /// the space paused or ended): the phone stops following.
  Future<LiveUpdateResult> update({
    required String shareId,
    required LocationFix fix,
  }) async {
    final raw = await _gateway.rpc(
      'update_live_location',
      params: {
        'p_share_id': shareId,
        'p_latitude': fix.lat,
        'p_longitude': fix.lng,
        'p_accuracy_m': fix.accuracyM,
      },
    );
    return switch (raw) {
      'ended' => LiveUpdateResult.ended,
      'too_soon' => LiveUpdateResult.tooSoon,
      _ => LiveUpdateResult.ok,
    };
  }

  Future<void> stop(String shareId) =>
      _gateway.rpc('stop_live_location', params: {'p_share_id': shareId});

  /// Ends one share with the stop token its start handed this phone; works
  /// signed out too. True when this call ended it (false: already over).
  Future<bool> stopWithToken(String shareId, String token) async =>
      await _gateway.rpc(
        'stop_live_location_with_token',
        params: {'p_share_id': shareId, 'p_token': token},
      ) ==
      true;

  /// Every live share of mine, everywhere (sign-out, quick exit).
  Future<void> stopAllMine() => _gateway.rpc('stop_my_live_locations');

  /// The share behind a live card, or null (not a member, or none).
  Future<LiveLocationShare?> forMessage(String messageId) async =>
      LiveLocationShare.tryParse(
        await _gateway.rpc(
          'get_live_location',
          params: {'p_message_id': messageId},
        ),
      );

  /// My live share in [relationshipId], or null.
  Future<LiveLocationShare?> mine(String relationshipId) async =>
      LiveLocationShare.tryParse(
        await _gateway.rpc(
          'my_live_location',
          params: {'p_relationship_id': relationshipId},
        ),
      );

  Stream<void> changes(String relationshipId) =>
      _gateway.changes(relationshipId);
}
