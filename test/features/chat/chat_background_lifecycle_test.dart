// Chat background (owner 2026-12-10): the photo leaves this phone when the
// relationship ends and at sign-out, so nobody opens the chat later to a
// photo of an ex.
import 'package:attune/app/device_wipes.dart';
import 'package:attune/core/device/device_wipe_registry.dart';
import 'package:attune/features/relationships/presentation/relationship_lifecycle_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the relationship ending clears the photo, even if a part before '
      'it fails', () async {
    final calls = <String>[];
    await clearLifecycleDeviceSurfaces(
      together: () async => calls.add('together'),
      stories: () async => calls.add('stories'),
      chatPatterns: () async {
        calls.add('chatPatterns');
        throw StateError('gone');
      },
      chatBackground: () async => calls.add('chatBackground'),
    );
    expect(calls.last, 'chatBackground');
  });

  test('sign-out wipes the photo; quick exit leaves it', () {
    final registry = DeviceWipeRegistry();
    registerDeviceWipes(registry);
    final entry = registry.entries.firstWhere(
      (e) => e.id == 'chat.background_photo',
    );
    expect(entry.moments, {WipeMoment.signOut});
    expect(entry.protective, isFalse);
  });
}
