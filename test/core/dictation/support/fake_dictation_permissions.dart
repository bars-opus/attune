// Dictation test support (plan 2026-12-03, Task 4): permissions without
// permission_handler, plus an in-memory device store.
import 'package:attune/core/dictation/dictation_device_store.dart';
import 'package:attune/core/dictation/dictation_permissions.dart';

class FakeDictationPermissions implements DictationPermissions {
  FakeDictationPermissions(this.current, {DictationPermission? requestResult})
    : requestResult = requestResult ?? DictationPermission.granted;

  DictationPermission current;
  DictationPermission requestResult;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<DictationPermission> status() async => current;

  @override
  Future<DictationPermission> request() async {
    requests++;
    current = requestResult;
    return current;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

class MemoryDictationDeviceStore implements DictationDeviceStore {
  @override
  bool unavailable = false;

  final Map<DictationLocaleGap, Set<String>> gaps = {};

  @override
  Future<void> markUnavailable() async => unavailable = true;

  @override
  Set<String> lacking(DictationLocaleGap gap) => {...?gaps[gap]};

  @override
  Future<void> markLacking(String? localeId, DictationLocaleGap gap) async =>
      (gaps[gap] ??= {}).add(localeId ?? '');
}
