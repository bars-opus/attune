import 'package:attune/features/location/data/live_location_repository.dart';
import 'package:attune/features/location/domain/location_request.dart';

/// Request location's server calls (send location phase 3), through the
/// same RPC seam as live location.
class LocationRequestRepository {
  LocationRequestRepository(this._gateway);
  final LiveLocationGateway _gateway;

  /// Sends a request card into the couple's chat. Never throws.
  Future<LocationRequestOutcome> send(String relationshipId) async {
    try {
      final raw = await _gateway.rpc(
        'send_location_request',
        params: {'p_relationship_id': relationshipId},
      );
      if (raw is Map) {
        switch (raw['status']) {
          case 'sent':
            return const LocationRequestOutcome(LocationRequestStatus.sent);
          case 'too_soon':
            final next = DateTime.tryParse('${raw['next_at']}');
            if (next != null) {
              return LocationRequestOutcome(
                LocationRequestStatus.tooSoon,
                nextAt: next.toLocal(),
              );
            }
        }
      }
      return const LocationRequestOutcome(LocationRequestStatus.failed);
    } catch (e) {
      // A paused or ended couple, a Dating chat or no couple at all.
      if ('$e'.contains('location_request:not_open')) {
        return const LocationRequestOutcome(LocationRequestStatus.notOpen);
      }
      return const LocationRequestOutcome(LocationRequestStatus.failed);
    }
  }

  /// Whether the signed-in person was asked 3 or more times in the last
  /// day in this couple. The server only ever answers about the caller as
  /// the one asked. False when it cannot say.
  Future<bool> frequentNote(String relationshipId) async {
    try {
      final raw = await _gateway.rpc(
        'location_requests_note',
        params: {'p_relationship_id': relationshipId},
      );
      return raw == true;
    } catch (_) {
      return false;
    }
  }
}
