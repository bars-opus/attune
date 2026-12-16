import 'package:attune/features/location/data/location_request_repository.dart';
import 'package:attune/features/location/domain/location_request.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:attune/features/location/presentation/providers/location_safety_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final locationRequestRepositoryProvider = Provider<LocationRequestRepository>(
  (ref) => LocationRequestRepository(ref.watch(liveLocationGatewayProvider)),
);

/// Whether the private frequent-request note shows in this chat: the
/// server says the signed-in person was asked 3 or more times in the last
/// day here (it never answers about anyone else), and they have not put it
/// away in the last day. Rule-based; nothing about it reaches the partner.
final frequentLocationRequestNoteProvider = FutureProvider.autoDispose
    .family<bool, String>((ref, relationshipId) async {
      final asked = await ref
          .watch(locationRequestRepositoryProvider)
          .frequentNote(relationshipId);
      if (!asked) return false;
      try {
        final hiddenAt = await ref
            .read(locationSafetyNoteStoreProvider)
            .frequentDismissedAt(
              ref.read(locationNoteUserKeyProvider),
              relationshipId,
            );
        final now = ref.read(liveLocationClockProvider)();
        if (hiddenAt != null &&
            now.difference(hiddenAt) < frequentRequestNoteHiddenFor) {
          return false;
        }
      } catch (_) {
        // The phone cannot say: show it.
      }
      return true;
    });
