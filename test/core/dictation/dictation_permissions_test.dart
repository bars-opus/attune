// Dictation (plan 2026-12-03, Task 4): microphone (+ speech recognition on
// iOS) through permission_handler, faked at its platform seam (the repo's
// pattern in test/features/chat/chat_text_field_test.dart).
import 'package:attune/core/dictation/dictation_permissions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _FakePermissions extends PermissionHandlerPlatform
    with MockPlatformInterfaceMixin {
  final status = <Permission, PermissionStatus>{};
  final afterRequest = <Permission, PermissionStatus>{};
  final requested = <Permission>[];
  int settingsOpened = 0;

  @override
  Future<PermissionStatus> checkPermissionStatus(Permission p) async =>
      status[p] ?? PermissionStatus.denied;

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    requested.addAll(permissions);
    for (final p in permissions) {
      status[p] = afterRequest[p] ?? status[p] ?? PermissionStatus.denied;
    }
    return {for (final p in permissions) p: status[p]!};
  }

  @override
  Future<bool> openAppSettings() async {
    settingsOpened++;
    return true;
  }
}

void main() {
  late PermissionHandlerPlatform real;
  late _FakePermissions fake;
  setUp(() {
    real = PermissionHandlerPlatform.instance;
    fake = _FakePermissions();
    PermissionHandlerPlatform.instance = fake;
  });
  tearDown(() => PermissionHandlerPlatform.instance = real);

  const g = PermissionStatus.granted;
  const d = PermissionStatus.denied;
  const pd = PermissionStatus.permanentlyDenied;
  const r = PermissionStatus.restricted;

  group('iOS: microphone and speech recognition', () {
    const p = PermissionHandlerDictationPermissions(isIOS: true);
    final cases = <(PermissionStatus, PermissionStatus), DictationPermission>{
      (g, g): DictationPermission.granted,
      (g, d): DictationPermission.askable,
      (d, d): DictationPermission.askable,
      (g, pd): DictationPermission.blocked,
      (pd, g): DictationPermission.blocked,
      (g, r): DictationPermission.restricted,
      (pd, r): DictationPermission.restricted,
      (r, g): DictationPermission.restricted,
    };
    for (final c in cases.entries) {
      test('${c.key} → ${c.value.name}', () async {
        fake.status[Permission.microphone] = c.key.$1;
        fake.status[Permission.speech] = c.key.$2;
        expect(await p.status(), c.value);
      });
    }

    test('request asks the microphone first, then speech', () async {
      fake.afterRequest[Permission.microphone] = g;
      fake.afterRequest[Permission.speech] = g;
      expect(await p.request(), DictationPermission.granted);
      expect(fake.requested, [Permission.microphone, Permission.speech]);
    });

    test('a refused microphone is not followed by a second prompt', () async {
      fake.afterRequest[Permission.microphone] = pd;
      expect(await p.request(), DictationPermission.blocked);
      expect(fake.requested, [Permission.microphone]);
    });
  });

  group('Android: microphone only', () {
    const p = PermissionHandlerDictationPermissions(isIOS: false);
    final cases = <PermissionStatus, DictationPermission>{
      g: DictationPermission.granted,
      d: DictationPermission.askable,
      pd: DictationPermission.blocked,
      r: DictationPermission.restricted,
    };
    for (final c in cases.entries) {
      test('${c.key} → ${c.value.name}', () async {
        fake.status[Permission.microphone] = c.key;
        fake.status[Permission.speech] = pd; // never read on Android
        expect(await p.status(), c.value);
      });
    }

    test('request asks the microphone only', () async {
      fake.afterRequest[Permission.microphone] = d;
      expect(await p.request(), DictationPermission.askable);
      expect(fake.requested, [Permission.microphone]);
    });
  });

  test('open settings opens the app page', () async {
    await const PermissionHandlerDictationPermissions(
      isIOS: true,
    ).openSettings();
    expect(fake.settingsOpened, 1);
  });
}
