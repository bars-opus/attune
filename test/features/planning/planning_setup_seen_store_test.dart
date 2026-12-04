// Journal onboarding Spec 2 (final review M-9): the one-time
// "<Name> set up your journal" memory is per account on this phone
// (attune.flow.<uid>.planning_setup_seen) and goes on sign-out for every
// account on the phone, through the device-wipe registry.
import 'package:attune/app/device_wipes.dart';
import 'package:attune/core/device/device_wipe_registry.dart';
import 'package:attune/features/planning/data/planning_setup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the key is per account, under attune.flow.<uid>', () {
    expect(
      PlanningSetupSeenStore.keyFor('u1'),
      'attune.flow.u1.planning_setup_seen',
    );
    expect(
      PlanningSetupSeenStore.isKey('attune.flow.u1.planning_setup_seen'),
      isTrue,
    );
    expect(
      PlanningSetupSeenStore.isKey('attune.flow.u1.first_action'),
      isFalse,
    );
  });

  test("sign-out clears every account's seen key and nothing else", () async {
    SharedPreferences.setMockInitialValues({
      'attune.flow.u1.planning_setup_seen': 'rel-1',
      'attune.flow.u2.planning_setup_seen': 'rel-2',
      'attune.flow.u1.other': 'kept',
    });
    final registry = DeviceWipeRegistry();
    registerDeviceWipes(registry);
    final entry = registry.entries.firstWhere(
      (e) => e.id == 'journal_onboarding.planning_setup_seen',
    );
    expect(entry.moments, {WipeMoment.signOut});
    expect(entry.protective, isFalse);
    expect(entry.keys, {'attune.flow.<uid>.planning_setup_seen'});
    await registry.run(WipeMoment.signOut);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'attune.flow.u1.other'});
  });
}
