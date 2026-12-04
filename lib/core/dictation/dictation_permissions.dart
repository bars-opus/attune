// Dictation (speech to text in place): microphone (and, on iOS, speech
// recognition) permission, asked on the first tap only, after the calm
// explanation (plan docs/superpowers/plans/2026-12-03-dictation.md, Task 4).
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

enum DictationPermission { granted, askable, blocked, restricted }

abstract interface class DictationPermissions {
  Future<DictationPermission> status();
  Future<DictationPermission> request();
  Future<void> openSettings();
}

/// iOS needs the microphone and speech recognition; Android only the
/// microphone (`RECORD_AUDIO`, already declared for voice messages).
class PermissionHandlerDictationPermissions implements DictationPermissions {
  const PermissionHandlerDictationPermissions({this.isIOS});

  /// Null: the running platform decides.
  final bool? isIOS;

  bool get _ios => isIOS ?? defaultTargetPlatform == TargetPlatform.iOS;

  static bool _granted(PermissionStatus s) =>
      s.isGranted || s.isLimited || s.isProvisional;

  /// Any restricted → restricted; all granted → granted; any permanently
  /// denied → blocked; anything else → askable.
  static DictationPermission _map(List<PermissionStatus> all) {
    if (all.any((s) => s.isRestricted)) return DictationPermission.restricted;
    if (all.every(_granted)) return DictationPermission.granted;
    if (all.any((s) => s.isPermanentlyDenied)) {
      return DictationPermission.blocked;
    }
    return DictationPermission.askable;
  }

  @override
  Future<DictationPermission> status() async {
    final mic = await Permission.microphone.status;
    if (!_ios) return _map([mic]);
    return _map([mic, await Permission.speech.status]);
  }

  /// In sequence, microphone first. A refused microphone isn't followed by
  /// a second system prompt.
  @override
  Future<DictationPermission> request() async {
    final mic = await Permission.microphone.request();
    if (!_ios) return _map([mic]);
    final speech =
        _granted(mic)
            ? await Permission.speech.request()
            : await Permission.speech.status;
    return _map([mic, speech]);
  }

  @override
  Future<void> openSettings() async {
    await openAppSettings();
  }
}
