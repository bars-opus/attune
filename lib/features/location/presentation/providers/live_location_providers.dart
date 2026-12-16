import 'package:attune/features/auth/providers/auth_provider.dart'
    show currentUserProvider;
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    show supabaseClientProvider;
import 'package:attune/features/location/data/live_location_repository.dart';
import 'package:attune/features/location/data/live_location_tracker.dart';
import 'package:attune/features/location/data/live_share_device_store.dart';
import 'package:attune/features/location/data/live_stop_pending_store.dart';
import 'package:attune/features/location/domain/live_location.dart';
import 'package:attune/features/location/presentation/live/live_location_controller.dart';
import 'package:attune/features/location/presentation/providers/location_safety_providers.dart';
import 'package:attune/features/location/presentation/providers/presence_providers.dart';
import 'package:attune/features/location/presentation/providers/send_location_providers.dart';
import 'package:attune/features/location/presentation/widgets/location_first_use_note.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:attune/features/location/presentation/live/live_location_controller.dart'
    show LiveLocationController, LiveLocationSession;
export 'package:attune/features/location/presentation/live/live_location_startup.dart'
    show LiveLocationStartup, liveLocationStartupProvider;

final liveLocationGatewayProvider = Provider<LiveLocationGateway>(
  (ref) => SupabaseLiveLocationGateway(ref.watch(supabaseClientProvider)),
);

final liveLocationRepositoryProvider = Provider<LiveLocationRepository>(
  (ref) => LiveLocationRepository(ref.watch(liveLocationGatewayProvider)),
);

/// The phone's location while sharing (tests use a fake).
final liveLocationTrackerProvider = Provider<LiveLocationTracker>(
  (ref) => GeolocatorLiveLocationTracker(
    sampler: ref.watch(presenceSamplerProvider),
    services: ref.watch(sendLocationServicesProvider),
  ),
);

final liveShareDeviceStoreProvider = Provider<LiveShareDeviceStore>(
  (ref) => const PrefsLiveShareDeviceStore(),
);

final liveLocationClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Stops this phone still owes the server (final review I-3).
final liveStopPendingStoreProvider = Provider<LiveStopPendingStore>(
  (ref) => SecureLiveStopPendingStore(),
);

/// Who is signed in now (null: no one), for owed stops and resuming.
final liveLocationUserIdProvider = Provider<String?>(
  (ref) => ref.watch(currentUserProvider)?.id,
);

/// This phone's live share, app-wide (it keeps running when the chat is
/// closed). Null when not sharing.
final liveLocationControllerProvider =
    NotifierProvider<LiveLocationController, LiveLocationSession?>(
      LiveLocationController.new,
    );

/// Counts changes to the live shares of one space (realtime). One
/// subscription per space, shared by the cards, the banner and the
/// controller.
final liveLocationChangesProvider = StreamProvider.autoDispose
    .family<int, String>((ref, relationshipId) {
      var n = 0;
      return ref
          .watch(liveLocationRepositoryProvider)
          .changes(relationshipId)
          .map((_) => ++n);
    });

/// Shares seen ended stay ended: kept here so old cards stop reading again
/// on every change in the space.
final _endedLiveSharesProvider = Provider<Map<String, LiveLocationShare>>(
  (ref) => {},
);

/// The share behind a live card, read again on every change in its space
/// while it is live. Null when there is none (or the reader is not a
/// member).
final liveLocationShareProvider = FutureProvider.autoDispose
    .family<LiveLocationShare?, ({String messageId, String relationshipId})>((
      ref,
      key,
    ) async {
      final ended = ref.read(_endedLiveSharesProvider);
      final known = ended[key.messageId];
      if (known != null) return known;
      ref.watch(liveLocationChangesProvider(key.relationshipId));
      final share = await ref
          .watch(liveLocationRepositoryProvider)
          .forMessage(key.messageId);
      if (share != null && share.endedAt != null) ended[key.messageId] = share;
      return share;
    });

/// My live share in a space, from the server (null when none), read again
/// on every change there. The banner's fallback after a restart.
final myLiveShareProvider = FutureProvider.autoDispose
    .family<LiveLocationShare?, String>((ref, relationshipId) async {
      ref.watch(liveLocationChangesProvider(relationshipId));
      return ref.watch(liveLocationRepositoryProvider).mine(relationshipId);
    });

/// Asked before a live share starts, and before a location request is
/// sent (send location phase 3); false stops it. The first time, it shows
/// the first-use note ("Share your location only because you want to…",
/// with support and the emergency line); once the person chose Continue,
/// it lets them through. One note for both: seen once, seen for both.
final liveShareFirstUseGateProvider =
    Provider<Future<bool> Function(BuildContext context)>(
      (ref) =>
          (context) => confirmLocationFirstUse(
            context,
            store: ref.read(locationSafetyNoteStoreProvider),
            userKey: ref.read(locationNoteUserKeyProvider),
          ),
    );

/// Draws a live card's map picture. Memory only, never the disk cache: the
/// point changes as the person moves, and a phone must not keep a trail of
/// pictures of where someone was. A seam for tests.
typedef LiveMapImageBuilder = Widget Function(BuildContext context, String url);

final liveMapImageBuilderProvider = Provider<LiveMapImageBuilder>(
  (ref) =>
      (context, url) => Image.network(
        url,
        fit: BoxFit.cover,
        // The old picture stays until the new one is ready.
        gaplessPlayback: true,
        errorBuilder:
            (context, _, __) => ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Icon(
                Icons.map_outlined,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
      ),
);
