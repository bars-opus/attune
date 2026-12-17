import 'dart:io';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/features/location/domain/send_location.dart';
import 'package:attune/features/location/presentation/widgets/place_update_bubble.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The place as it will be sent, in the note step (showChatCardCaptionSheet):
/// the map picture, the name, the sheet's close, and "Add a photo".
///
/// The photo is the sender's choice. It is prepared like a chat photo
/// (re-encoded, so its EXIF is gone) and sent IN the place message, shown
/// beside the place (owner 2026-12-12).
class PlaceSendPreview extends StatelessWidget {
  const PlaceSendPreview({
    super.key,
    required this.place,
    required this.photo,
    required this.onPickPhoto,
    required this.onClose,
  });

  final PickedPlace place;

  /// The chosen photo's path, or null. Owned by the picker.
  final ValueNotifier<String?> photo;
  final Future<String?> Function() onPickPhoto;
  final VoidCallback onClose;

  Future<void> _pick() async {
    try {
      final path = await onPickPhoto();
      if (path != null && path.isNotEmpty) photo.value = path;
    } catch (_) {
      // The library refused or was closed: nothing chosen.
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: PlaceUpdateBubble(
                label: place.label,
                latitude: place.lat,
                longitude: place.lng,
                foregroundColor: scheme.onSurface,
                openOnTap: false,
              ),
            ),
            CircleIconButton(
              icon: Icons.close,
              size: 44,
              tooltip: AppLocalizations.of(context)!.location_close,
              onPressed: onClose,
            ),
          ],
        ),
        const SizedBox(height: Spacing.sm),
        ValueListenableBuilder<String?>(
          valueListenable: photo,
          builder: (context, path, _) {
            if (path == null) {
              return Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
                  onPressed: _pick,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(AppLocalizations.of(context)!.location_addPhoto),
                ),
              );
            }
            return Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(BorderRadiusTokens.sm),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Image.file(
                      File(path),
                      fit: BoxFit.cover,
                      errorBuilder:
                          (_, __, ___) => ColoredBox(
                            color: scheme.surfaceContainerHighest,
                            child: const Icon(Icons.photo_outlined),
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Text(AppLocalizations.of(context)!.location_photoSentNote),
                ),
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
                  onPressed: () => photo.value = null,
                  child: Text(AppLocalizations.of(context)!.location_removePhoto),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
