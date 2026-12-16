import 'package:attune/core/config/env.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    show supabaseClientProvider;
import 'package:attune/features/chat/presentation/state/chat_state.dart'
    show chatRepositoryProvider;
import 'package:attune/features/location/data/place_photo_uploader.dart';
import 'package:attune/features/location/data/place_update_reader.dart';
import 'package:attune/features/location/data/send_location_services.dart';
import 'package:attune/features/location/presentation/map/send_location_map.dart';
import 'package:attune/features/location/presentation/providers/presence_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The picker's phone and map services (tests use a fake).
final sendLocationServicesProvider = Provider<SendLocationServices>(
  (ref) =>
      DeviceSendLocationServices(sampler: ref.watch(presenceSamplerProvider)),
);

/// The picker's map (tests use a fake: the native map does not run there).
final sendLocationMapBuilderProvider = Provider<SendLocationMapBuilder>(
  (ref) => mapboxSendLocationMapBuilder,
);

/// Uploads a place's photo before the place is sent (tests use a fake).
final placePhotoUploaderProvider = Provider<PlacePhotoUploader>(
  (ref) => chatPlacePhotoUploader(ref.watch(chatRepositoryProvider)),
);

final placeUpdateReaderProvider = Provider<PlaceUpdateReader>(
  (ref) => SupabasePlaceUpdateReader(ref.watch(supabaseClientProvider)),
);

/// The point and note behind a place message, read once per message and
/// kept while the chat is open. Null when there is none.
final placeUpdateDetailsProvider = FutureProvider.autoDispose
    .family<PlaceUpdateDetails?, String>((ref, messageId) async {
      // A place message never changes after it is sent (deleting it removes
      // the row), so one read per message is enough while it is on screen
      // or scrolled just off it.
      final link = ref.keepAlive();
      final details = await ref
          .watch(placeUpdateReaderProvider)
          .forMessage(messageId);
      // Nothing to keep: read again next time (e.g. it was still arriving).
      if (details == null) link.close();
      return details;
    });

/// The app's public Mapbox token, for static map pictures. Empty means no
/// picture (the bubble shows its name and note alone).
final placeMapTokenProvider = Provider<String>(
  (ref) => Environment.mapboxAccessToken,
);

/// Draws one static map picture from its URL, through the app's ordinary
/// image cache (cleared at sign-out with the chat's photos). A seam for
/// tests, which have no image cache.
typedef PlaceMapImageBuilder =
    Widget Function(BuildContext context, String url, String cacheKey);

final placeMapImageBuilderProvider = Provider<PlaceMapImageBuilder>(
  (ref) =>
      (context, url, cacheKey) => CachedNetworkImage(
        imageUrl: url,
        cacheKey: cacheKey,
        fit: BoxFit.cover,
        fadeInDuration: const Duration(milliseconds: 150),
        // A calm fill while the map loads, like a chat photo; no shimmer.
        placeholder:
            (context, _) => ColoredBox(
              key: const ValueKey('place-map-loading'),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
        errorWidget:
            (context, _, __) => ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Icon(
                Icons.map_outlined,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
      ),
);
