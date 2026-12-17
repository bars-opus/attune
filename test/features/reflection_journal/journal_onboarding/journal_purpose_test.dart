// Journal onboarding Spec 3 (plan 2026-12-03-journal-onboarding): the
// personal journal's purpose, its prompts, its per-account store and the
// sign-out wipe.
import 'dart:math';

import 'package:attune/app/device_wipes.dart';
import 'package:attune/core/device/device_wipe_registry.dart';
import 'package:attune/features/reflection_journal/data/journal_prompts.dart';
import 'package:attune/features/reflection_journal/data/journal_purpose.dart';
import 'package:attune/features/reflection_journal/data/journal_purpose_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';

void main() {
  group('prompts', () {
    test('three prompts for each purpose, unique, never yes/no', () {
      final all = <String>[];
      for (final purpose in JournalPurpose.values) {
        expect(purpose.promptsFor(AppLocalizationsEn()), hasLength(3), reason: purpose.name);
        all.addAll(purpose.promptsFor(AppLocalizationsEn()));
      }
      expect(all.toSet(), hasLength(all.length));
      for (final prompt in all) {
        final lower = prompt.toLowerCase();
        expect(prompt.trim(), isNotEmpty);
        expect(prompt.endsWith('?'), isTrue, reason: prompt);
        for (final start in ['did ', 'do you ', 'are you ', 'is ', 'was ']) {
          expect(lower.startsWith(start), isFalse, reason: prompt);
        }
        // Self-facing (permanent constraint): never about a partner.
        expect(lower.contains('partner'), isFalse, reason: prompt);
        // Each stands alone on a blank first page: nothing points back at
        // something not yet named (fix round 1, M-10).
        expect(
          RegExp(r'\b(of|about) this\b').hasMatch(lower),
          isFalse,
          reason: prompt,
        );
      }
    });

    test('a purpose prompt is one of its own three, picked at random', () {
      for (final purpose in JournalPurpose.values) {
        final seen = <String>{};
        for (var seed = 0; seed < 40; seed++) {
          seen.add(journalPurposePrompt(AppLocalizationsEn(), purpose, random: Random(seed)));
        }
        expect(seen, purpose.promptsFor(AppLocalizationsEn()).toSet(), reason: purpose.name);
      }
    });

    test('the purposes keep stable keys', () {
      expect(JournalPurpose.values.map((p) => p.key), [
        'understand',
        'work_through',
        'patterns',
      ]);
      for (final p in JournalPurpose.values) {
        expect(JournalPurpose.fromKey(p.key), p);
      }
      expect(JournalPurpose.fromKey('skipped'), isNull);
      expect(JournalPurpose.fromKey(null), isNull);
    });

    test("today's prompt bank is untouched", () {
      expect(journalPromptsFor(AppLocalizationsEn()), hasLength(32));
    });
  });

  group('store', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('nothing recorded at first', () async {
      final prefs = await SharedPreferences.getInstance();
      final store = JournalPurposeStore(prefs, userId: 'ama');
      expect(store.recorded, isFalse);
      expect(store.purpose, isNull);
    });

    test('a choice is kept per account', () async {
      final prefs = await SharedPreferences.getInstance();
      await JournalPurposeStore(
        prefs,
        userId: 'ama',
      ).choose(JournalPurpose.workThrough);
      final ama = JournalPurposeStore(prefs, userId: 'ama');
      expect(ama.recorded, isTrue);
      expect(ama.purpose, JournalPurpose.workThrough);
      expect(
        prefs.getString('attune.flow.ama.journal_purpose'),
        'work_through',
      );
      final kofi = JournalPurposeStore(prefs, userId: 'kofi');
      expect(kofi.recorded, isFalse);
      expect(kofi.purpose, isNull);
    });

    test('Skip is recorded with no purpose', () async {
      final prefs = await SharedPreferences.getInstance();
      await JournalPurposeStore(prefs, userId: 'ama').skip();
      final ama = JournalPurposeStore(prefs, userId: 'ama');
      expect(ama.recorded, isTrue);
      expect(ama.purpose, isNull);
    });

    test(
      'a journal that already had entries is recorded, with no purpose',
      () async {
        final prefs = await SharedPreferences.getInstance();
        await JournalPurposeStore(prefs, userId: 'ama').markHadEntries();
        final ama = JournalPurposeStore(prefs, userId: 'ama');
        expect(ama.recorded, isTrue);
        expect(ama.purpose, isNull);
        expect(
          prefs.getString('attune.flow.ama.journal_purpose'),
          'had_entries',
        );
      },
    );

    test('isKey matches every account and nothing else', () {
      expect(
        JournalPurposeStore.isKey('attune.flow.ama.journal_purpose'),
        isTrue,
      );
      expect(
        JournalPurposeStore.isKey('attune.flow.x.journal_purpose'),
        isTrue,
      );
      expect(
        JournalPurposeStore.isKey('attune.flow.ama.about_us_chat_not_now'),
        isFalse,
      );
      expect(JournalPurposeStore.isKey('journal_purpose'), isFalse);
    });
  });

  group('sign-out wipe', () {
    test('is registered for sign-out only, and clears every account', () async {
      SharedPreferences.setMockInitialValues({
        'attune.flow.ama.journal_purpose': 'patterns',
        'attune.flow.kofi.journal_purpose': 'skipped',
        'attune.flow.ama.first_action': 'started',
        'other.key': 'kept',
      });
      final entry = spec1DeviceWipes().singleWhere(
        (e) => e.id == 'journal_onboarding.journal_purpose',
      );
      expect(entry.moments, {WipeMoment.signOut});
      expect(entry.protective, isFalse);
      expect(entry.keys, {'attune.flow.<uid>.journal_purpose'});
      await entry.run();
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      expect(prefs.getString('attune.flow.ama.journal_purpose'), isNull);
      expect(prefs.getString('attune.flow.kofi.journal_purpose'), isNull);
      expect(prefs.getString('attune.flow.ama.first_action'), 'started');
      expect(prefs.getString('other.key'), 'kept');
    });
  });
}
