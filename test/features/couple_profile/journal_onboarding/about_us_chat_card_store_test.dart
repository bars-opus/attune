// Journal onboarding Spec 1: the chat card's "Not now" is kept per account
// on this phone (attune.flow.<uid>.about_us_chat_not_now, like the Me
// home's keys) and goes on sign-out for every account on the phone.
import 'package:attune/app/device_wipes.dart';
import 'package:attune/core/device/device_wipe_registry.dart';
import 'package:attune/features/couple_profile/data/about_us_chat_card_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the key is per account, under attune.flow.<uid>', () {
    expect(
      AboutUsChatCardStore.keyFor('u1'),
      'attune.flow.u1.about_us_chat_not_now',
    );
    expect(
      AboutUsChatCardStore.isKey('attune.flow.u1.about_us_chat_not_now'),
      isTrue,
    );
    expect(AboutUsChatCardStore.isKey('attune.flow.u1.first_action'), isFalse);
  });

  test('"Not now" is for one account and one relationship', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final mine = AboutUsChatCardStore(prefs, userId: 'u1');
    expect(mine.hiddenFor('rel-1'), isFalse);
    await mine.hide('rel-1');
    expect(mine.hiddenFor('rel-1'), isTrue);
    expect(mine.hiddenFor('rel-2'), isFalse, reason: 'a new couple is asked');
    expect(
      AboutUsChatCardStore(prefs, userId: 'u2').hiddenFor('rel-1'),
      isFalse,
      reason: 'another account on this phone',
    );
  });

  test("sign-out clears every account's card key and nothing else", () async {
    SharedPreferences.setMockInitialValues({
      'attune.flow.u1.about_us_chat_not_now': 'rel-1',
      'attune.flow.u2.about_us_chat_not_now': 'rel-2',
      'attune.flow.u1.other': 'kept',
    });
    final registry = DeviceWipeRegistry();
    registerDeviceWipes(registry);
    final entry = registry.entries.firstWhere(
      (e) => e.id == 'journal_onboarding.about_us_chat_card',
    );
    expect(entry.moments, {WipeMoment.signOut});
    expect(entry.protective, isFalse);
    await registry.run(WipeMoment.signOut);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'attune.flow.u1.other'});
  });
}
