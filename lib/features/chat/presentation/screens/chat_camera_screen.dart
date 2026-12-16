import 'package:attune/features/chat/presentation/screens/capture_camera_screen.dart';
import 'package:attune/features/stories/domain/captured_media.dart';
import 'package:camera/camera.dart' show ResolutionPreset;
import 'package:flutter/material.dart';

/// The chat's ordinary camera (owner 2026-12-11): tap for a photo, hold to
/// record a video, then the photo or video goes on to the same caption or
/// trim screen as one picked from the gallery and sends as an ordinary
/// message. Not a streak and not view-once; those keep their own camera.
///
/// The shared [CaptureCameraScreen] does the capture, as it does for
/// streaks and stories; this adapter only hands back the RAW take
/// (`Navigator.pop`), or null when the person closes it.
class ChatCameraScreen extends StatelessWidget {
  const ChatCameraScreen({super.key});

  static const copy = CaptureCameraCopy(
    cameraDenied: 'Attune needs camera access to take photos and videos.',
    videoNeedsMicrophone:
        'Video needs microphone access. Tap for a photo, or allow the '
        'microphone in Settings.',
  );

  @override
  Widget build(BuildContext context) {
    return CaptureCameraScreen(
      allow: CaptureKinds.photoAndVideo,
      // Sent photos and videos are seen full size: `medium` is soft.
      resolutionPreset: ResolutionPreset.veryHigh,
      // A refused microphone still leaves photos.
      microphoneOptional: true,
      copy: copy,
      onCaptured: (CapturedMedia media) => Navigator.of(context).pop(media),
      onCancelled: () => Navigator.of(context).pop(),
    );
  }
}
