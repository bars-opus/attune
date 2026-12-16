import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/location/domain/place_map_links.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:attune/features/location/presentation/providers/send_location_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// A place a partner chose to share: a small map picture with the pin, the
/// name and the note.
///
/// Tapping opens Apple Maps or Google Maps at that spot. The map is a
/// DESTINATION, never the surface: the app shows where someone said they
/// were, not where they are -- and only because they said so.
class PlaceUpdateBubble extends StatelessWidget {
  const PlaceUpdateBubble({
    super.key,
    required this.label,
    this.note,
    this.latitude,
    this.longitude,
    this.foregroundColor,
    this.showMap = true,
    this.openOnTap = true,
    this.photo,
    this.onPhotoTap,
  });

  /// A photo added to the place (owner 2026-12-12): a small square at the
  /// right end of the name and note. [onPhotoTap] opens it full screen.
  final Widget? photo;
  final VoidCallback? onPhotoTap;

  /// The photo's side.
  static const double photoSize = 64;

  final String label;
  final String? note;
  final double? latitude;
  final double? longitude;
  final Color? foregroundColor;

  /// The static map picture above the name (when there is a point).
  final bool showMap;

  /// False in a preview (the note step), where a tap must not leave the app.
  final bool openOnTap;

  bool get _hasCoordinates => latitude != null && longitude != null;

  String? get _note {
    final n = note?.trim();
    return n == null || n.isEmpty ? null : n;
  }

  Future<void> _openMap() async {
    if (!_hasCoordinates) return;
    final uri = placeMapsUri(
      latitude: latitude!,
      longitude: longitude!,
      label: label,
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colour = foregroundColor ?? Theme.of(context).colorScheme.onSurface;
    final tappable = openOnTap && _hasCoordinates;
    final note = _note;

    final photo = this.photo;
    final text = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.place_rounded, size: 20.h, color: colour),
        SizedBox(width: Spacing.sm.w),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: textTheme.bodyMedium?.copyWith(
                  color: colour,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (note != null)
                Text(
                  note,
                  style: textTheme.bodySmall?.copyWith(
                    color: colour.withValues(alpha: 0.75),
                  ),
                ),
            ],
          ),
        ),
      ],
    );

    // The name and note, then the photo at the right end (its own button
    // for screen readers: it opens the photo, not Maps).
    final line =
        photo == null
            ? ExcludeSemantics(child: text)
            : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: ExcludeSemantics(child: text)),
                SizedBox(width: Spacing.sm.w),
                Semantics(
                  key: const ValueKey('place-photo-button'),
                  container: true,
                  button: true,
                  label: AppLocalizations.of(context)!.location_photo,
                  hint: AppLocalizations.of(context)!.location_opensFullScreen,
                  onTap: onPhotoTap,
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: onPhotoTap,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        BorderRadiusTokens.md.r,
                      ),
                      child: SizedBox.square(
                        dimension: photoSize,
                        child: photo,
                      ),
                    ),
                  ),
                ),
              ],
            );

    final map = showMap && _hasCoordinates;
    final body =
        map
            // No wider than the map: a long name or note wraps under it
            // instead of widening the bubble past the picture (owner
            // 2026-12-12). Without a map token the picture is empty and
            // the text keeps its own width, still capped.
            ? ConstrainedBox(
              constraints: BoxConstraints(maxWidth: PlaceStaticMap.mapWidth.w),
              child: IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExcludeSemantics(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: PlaceStaticMap(
                          latitude: latitude!,
                          longitude: longitude!,
                        ),
                      ),
                    ),
                    SizedBox(height: Spacing.sm.h),
                    line,
                  ],
                ),
              ),
            )
            // With a photo and no map (yet), as wide as the text and photo
            // need, not the bubble's whole width (review 2026-12-12).
            : photo == null
            ? line
            : IntrinsicWidth(child: line);

    final described =
        note == null
            ? AppLocalizations.of(context)!.location_sharedLocation(label)
            : AppLocalizations.of(context)!.location_sharedLocationNote(label, note);
    return Semantics(
      container: true,
      button: tappable,
      label: photo == null ? described : AppLocalizations.of(context)!.location_describedPhoto(described),
      hint: tappable ? AppLocalizations.of(context)!.location_opensInMaps : null,
      child: InkWell(
        onTap: tappable ? _openMap : null,
        borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
        child: body,
      ),
    );
  }
}

/// The small map picture of one place, pin at the centre (Mapbox Static
/// Images, cached; no live map per bubble). Nothing without a token.
class PlaceStaticMap extends ConsumerWidget {
  const PlaceStaticMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.width = mapWidth,
    this.height = 120,
    this.live = false,
  });

  /// A place bubble's picture width; its text wraps to it.
  static const double mapWidth = 240;

  final double latitude;
  final double longitude;
  final double width;
  final double height;

  /// A live share's picture (send location phase 2): drawn from memory
  /// only, never the disk cache, so no trail of pictures is kept.
  final bool live;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final token = ref.watch(placeMapTokenProvider);
    if (token.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final pin = theme.colorScheme.primary.toARGB32() & 0xFFFFFF;
    final url = placeStaticMapUrl(
      latitude: latitude,
      longitude: longitude,
      token: token,
      dark: dark,
      pinHex: pin.toRadixString(16).padLeft(6, '0'),
    );
    final key = placeStaticMapCacheKey(
      latitude: latitude,
      longitude: longitude,
      dark: dark,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
      child: SizedBox(
        width: width.w,
        height: height.w,
        child:
            live
                ? ref.watch(liveMapImageBuilderProvider)(context, url)
                : ref.watch(placeMapImageBuilderProvider)(context, url, key),
      ),
    );
  }
}

/// A place message in the chat: its label from the message, its point and
/// note from the place_updates row (read once per message). Until that
/// arrives, or if it never does, the name shows on its own.
class PlaceMessageBubble extends ConsumerWidget {
  const PlaceMessageBubble({
    super.key,
    required this.messageId,
    required this.label,
    this.foregroundColor,
    this.photo,
    this.onPhotoTap,
  });

  final String messageId;
  final String label;
  final Color? foregroundColor;

  /// The place's photo, drawn by the chat (it owns the signed-URL and image
  /// cache), and what a tap on it does.
  final Widget? photo;
  final VoidCallback? onPhotoTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(placeUpdateDetailsProvider(messageId)).valueOrNull;
    return PlaceUpdateBubble(
      label: label,
      note: details?.note,
      latitude: details?.latitude,
      longitude: details?.longitude,
      foregroundColor: foregroundColor,
      photo: photo,
      onPhotoTap: onPhotoTap,
    );
  }
}
