import 'package:attune/core/contacts/contact_card_files.dart';
import 'package:attune/core/device/device_wipe_registry.dart';
import 'package:attune/core/platform/install_referrer_keys.dart';
import 'package:attune/features/couple_profile/data/about_us_chat_card_store.dart';
import 'package:attune/features/couple_profile/data/about_us_outbox.dart';
import 'package:attune/features/couple_profile/presentation/widgets/about_us_chat_card.dart'
    show AboutUsChatCardMemory;
import 'package:attune/features/dating/dating_device_wipes.dart';
import 'package:attune/features/games/presentation/widgets/game_message_bubble.dart';
import 'package:attune/features/healing/presentation/providers/healing_support_providers.dart'
    show HealingSupportMemory;
import 'package:attune/features/location/live_location_device_wipes.dart';
import 'package:attune/features/onboarding/data/ask2_progress_store.dart';
import 'package:attune/features/planning/data/planning_setup.dart'
    show PlanningSetupSeenStore;
import 'package:attune/features/reflection_journal/data/journal_purpose_store.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_store.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart'
    show JournalSupportMemory;
import 'package:attune/features/relationships/data/invite_device_store.dart';
import 'package:attune/features/safety/data/dating_lock_store.dart';
import 'package:attune/features/settings/data/chat_background_photo.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every feature's device wipes, registered once at boot (main.dart; spec
/// §5.8). Spec 1's entries are here; another feature adds one line calling
/// its own register function (Spec 2: `registerDatingDeviceWipes(registry)`).
void registerDeviceWipes([DeviceWipeRegistry? registry]) {
  final target = registry ?? DeviceWipeRegistry.instance;
  for (final entry in spec1DeviceWipes()) {
    target.register(entry);
  }
  registerDatingDeviceWipes(target);
  // Send location phase 2: quick exit and sign-out stop any live share.
  registerLiveLocationDeviceWipes(target);
}

/// Removes every prefs key [matches] accepts (all accounts on the phone:
/// the next person to sign in here inherits none of them).
Future<void> removePrefsKeys(bool Function(String key) matches) async {
  final prefs = await SharedPreferences.getInstance();
  for (final key in prefs.getKeys().where(matches).toList()) {
    await prefs.remove(key);
  }
}

/// `attune.home.<uid>.state` (HomeStateStore.keyFor).
bool isHomeStateKey(String key) =>
    key.startsWith('attune.home.') && key.endsWith('.state');

/// Spec 1's entries (spec §5.8 table).
List<DeviceWipeEntry> spec1DeviceWipes() => [
  // Contacts final review M-3: "Save to my contacts" writes a .vcf (a third
  // party's numbers) to the temp folder and deletes it after the share; any
  // a crash left behind goes at sign-out. No device key.
  DeviceWipeEntry(
    id: 'contacts.vcf_files',
    moments: const {WipeMoment.signOut},
    run: ContactCardFiles.wipe,
  ),
  // Your own chat background photo (owner 2026-12-10): the next person to
  // sign in here never sees it.
  DeviceWipeEntry(
    id: 'chat.background_photo',
    moments: const {WipeMoment.signOut},
    keys: const {
      'chat_background_photo_path',
      'chat_background_photo_dim',
      'chat_background_photo_pattern',
      'chat_background_photo_pattern_opacity',
    },
    run: clearChatBackgroundPhoto,
  ),
  DeviceWipeEntry(
    id: 'spec1.home_state_cache',
    moments: const {WipeMoment.signOut},
    keys: const {'attune.home.<uid>.state'},
    run: () => removePrefsKeys(isHomeStateKey),
  ),
  // W3b: the Dating lock is protective: sign-out only, never quick exit
  // (D19).
  DeviceWipeEntry(
    id: 'spec1.dating_lock',
    moments: const {WipeMoment.signOut},
    protective: true,
    keys: const {DatingLockStore.key},
    run: () => DatingLockStore().clear(),
  ),
  // W3b: the Me home's country and J1 progress.
  DeviceWipeEntry(
    id: 'spec1.me_device',
    moments: const {WipeMoment.signOut},
    keys: const {
      'attune.flow.<uid>.country_override',
      'attune.flow.<uid>.first_action',
    },
    run:
        () => removePrefsKeys(
          (key) =>
              key.startsWith('attune.flow.') &&
              (key.endsWith('.country_override') ||
                  key.endsWith('.first_action')),
        ),
  ),
  // W4b (§3.8 R1, R3): R1's partner first name and R3's day-30 line, at
  // sign-out, for every account on the phone.
  DeviceWipeEntry(
    id: 'spec1.partner_first_name',
    moments: const {WipeMoment.signOut},
    keys: const {
      'attune.flow.<uid>.partner_first_name',
      'attune.flow.<uid>.invite_day30',
    },
    run: () => removePrefsKeys(InviteDeviceStore.isWipedOnSignOut),
  ),
  // W4b (§3.8 R5): Ask 2's saved answers, at sign-out and on quick exit.
  DeviceWipeEntry(
    id: 'spec1.ask2_progress',
    moments: const {WipeMoment.signOut, WipeMoment.quickExit},
    keys: const {'attune.ask2.<uid>.<relationshipId>'},
    run: () => removePrefsKeys(Ask2ProgressStore.isProgressKey),
  ),
  // Final review #1: the Install Referrer's RI-1 prefill, at sign-out and
  // on quick exit (the read-once mark is kept: PreferencesService.keptKeys).
  DeviceWipeEntry(
    id: 'spec1.install_referrer_code',
    moments: const {WipeMoment.signOut, WipeMoment.quickExit},
    keys: const {kInstallReferrerCodeKey},
    run: () => removePrefsKeys((key) => key == kInstallReferrerCodeKey),
  ),
  // W5 (§3.8 About us, §3.14): answers queued offline, at sign-out, for
  // every account on the phone (the shared-phone rule: nobody's answers
  // reach the next account).
  DeviceWipeEntry(
    id: 'spec1.about_us_outbox',
    moments: const {WipeMoment.signOut},
    keys: const {'attune.flow.<uid>.about_us_outbox'},
    run: () => removePrefsKeys(AboutUsOutbox.isOutboxKey),
  ),
  // Journal onboarding Spec 1: the empty chat's About us card "Not now",
  // at sign-out, for every account on the phone (and its in-memory last
  // answers).
  DeviceWipeEntry(
    id: 'journal_onboarding.about_us_chat_card',
    moments: const {WipeMoment.signOut},
    keys: const {'attune.flow.<uid>.about_us_chat_not_now'},
    run: () async {
      await AboutUsChatCardMemory.clear();
      await removePrefsKeys(AboutUsChatCardStore.isKey);
    },
  ),
  // Journal onboarding Spec 3: the personal journal's first-run answer
  // (what it is for, or skipped), at sign-out, for every account on the
  // phone.
  DeviceWipeEntry(
    id: 'journal_onboarding.journal_purpose',
    moments: const {WipeMoment.signOut},
    keys: const {'attune.flow.<uid>.journal_purpose'},
    run: () => removePrefsKeys(JournalPurposeStore.isKey),
  ),
  // Journal onboarding Spec 2 (final review M-9): the couples journal's
  // one-time "<Name> set up your journal" memory, at sign-out, for every
  // account on the phone.
  DeviceWipeEntry(
    id: 'journal_onboarding.planning_setup_seen',
    moments: const {WipeMoment.signOut},
    keys: const {'attune.flow.<uid>.planning_setup_seen'},
    run: () => removePrefsKeys(PlanningSetupSeenStore.isKey),
  ),
  // W9c (D8, batch-8 review I-1): the journal's support card state, held
  // in memory only (the offers, the hidden reflections, Patterns' "Not
  // now"), at sign-out and on quick exit (iOS keeps the process alive
  // behind the neutral screen). No device key.
  DeviceWipeEntry(
    id: 'spec1.journal_support_memory',
    moments: const {WipeMoment.signOut, WipeMoment.quickExit},
    run: JournalSupportMemory.clear,
  ),
  // Journal offline round (plan 2026-12-05-journal-offline-search): the
  // journal's encrypted outbox (writing not yet on the server, conflicts kept
  // for later), for every account on the phone, at sign-out and on quick
  // exit: the next person here inherits none of it.
  DeviceWipeEntry(
    id: 'journal.outbox',
    moments: const {WipeMoment.signOut, WipeMoment.quickExit},
    keys: const {'attune_journal_outbox/<uid>.bin'},
    run: () => JournalOutboxStore.instance.wipeAll(),
  ),
  // Audit M-9: the journal list's cached titles and first words.
  DeviceWipeEntry(
    id: 'journal.list_cache',
    moments: const {WipeMoment.signOut, WipeMoment.quickExit},
    keys: const {'reflection_journal_cache_<uid>_entries_enc'},
    run: () => removePrefsKeys((key) => key.startsWith('reflection_journal_cache_')),
  ),
  // W9e (D8): Healing's support card state, held in memory only (the
  // offers and the hidden AI text), at sign-out and on quick exit (iOS
  // keeps the process alive behind the neutral screen). No device key.
  DeviceWipeEntry(
    id: 'spec1.healing_support_memory',
    moments: const {WipeMoment.signOut, WipeMoment.quickExit},
    run: HealingSupportMemory.clear,
  ),
  // Chat game cards' last-shown states (memory only), so a card re-opened
  // mid-load never flashes '…': gone at sign-out and on quick exit. No
  // device key.
  DeviceWipeEntry(
    id: 'games.card_last_known',
    moments: const {WipeMoment.signOut, WipeMoment.quickExit},
    run: () async => GameMessageBubble.clearLastKnown(),
  ),
];
