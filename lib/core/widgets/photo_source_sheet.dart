import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/localization/l10n_of.dart';

/// "Take a photo" or "Choose from library": the app's one photo source
/// picker (owner 2026-11-30). Null when put away. [video] words it for a
/// video: "Record a video" (Memories videos, 2026-12-07).
///
/// A liquid glass menu grown from the tapped button (owner 2026-12-07),
/// everywhere but chat. [anchor] is the button's global rect; without one
/// the menu grows from [context]'s own box, so pass a button's context.
/// [libraryLabel] and [cameraLabel] carry translated wording where a screen
/// has it (Edit profile).
Future<ImageSource?> showPhotoSourceSheet(
  BuildContext context, {
  bool video = false,
  Rect? anchor,
  String? libraryLabel,
  String? cameraLabel,
}) {
  final rect = anchor ?? globalRectOf(context);
  return showGlassMenu<ImageSource>(
    context: context,
    anchorRect: rect ?? Rect.zero,
    items: [
      GlassMenuItem(
        value: ImageSource.gallery,
        label: libraryLabel ?? l10nOf(context).core_photoChooseFromLibrary,
        icon: Icons.photo_library_outlined,
      ),
      GlassMenuItem(
        value: ImageSource.camera,
        label: cameraLabel ??
            (video
                ? l10nOf(context).core_photoRecordVideo
                : l10nOf(context).core_photoTakePhoto),
        icon: video ? Icons.videocam_outlined : Icons.photo_camera_outlined,
      ),
    ],
  );
}

/// [context]'s box in global coordinates (a glass menu's anchor), or null
/// before layout.
Rect? globalRectOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}
