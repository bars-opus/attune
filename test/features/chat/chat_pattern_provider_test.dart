import 'dart:async';

import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/settings/data/chat_seasons_preference.dart';
import 'package:attune/features/chat/presentation/providers/chat_pattern_providers.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/couple_profile/domain/couple_profile.dart';
import 'package:attune/features/couple_profile/presentation/couple_profile_providers.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/features/relationships/domain/relationship_lifecycle.dart';
import 'package:attune/features/relationships/presentation/relationship_lifecycle_providers.dart';
import 'package:attune/features/reminders/data/models/reminder_model.dart';
import 'package:attune/features/reminders/presentation/providers/reminders_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

class _SlowProfile extends CoupleProfileNotifier {
  @override
  Future<CoupleProfile> build(AboutUsTarget target) =>
      Completer<CoupleProfile>().future;
}

class _Profile extends CoupleProfileNotifier {
  @override
  Future<CoupleProfile> build(AboutUsTarget target) async => CoupleProfile(
    togetherSince: TogetherSince(DateTime(2021, 12, 9), DatePrecision.day),
  );
}

const _id = 'rel-1';

class _Reminders extends RemindersListNotifier {
  _Reminders(this._list);
  final List<ReminderModel> _list;

  @override
  Future<List<ReminderModel>> build() async => _list;
}

ReminderModel _reminder(
  String id, {
  String type = 'birthday',
  String relationshipId = _id,
  String title = "Ama's birthday",
  required DateTime at,
  String recurrence = 'yearly',
}) => ReminderModel(
  id: id,
  relationshipId: relationshipId,
  createdBy: 'me',
  reminderType: type,
  title: title,
  remindAt: at,
  recurrence: recurrence,
  sent: false,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

ProviderContainer _container({
  required DateTime Function() clock,
  Future<RelationshipLifecycle?> Function()? lifecycle,
  bool quiet = false,
  CoupleProfileNotifier Function() profile = _Profile.new,
  List<ReminderModel>? reminders,
}) {
  final c = ProviderContainer(
    overrides: [
      coupleProfileProvider.overrideWith(profile),
      relationshipLifecycleProvider.overrideWith(
        (ref) => (lifecycle ?? () async => null)(),
      ),
      isQuietProvider.overrideWith((ref) => quiet),
      chatPatternClockProvider.overrideWithValue(clock),
      if (reminders != null)
        remindersListProvider.overrideWith(() => _Reminders(reminders)),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

/// Keeps the autoDispose providers alive and lets their futures settle.
Future<ChatPatternChoice> _settled(ProviderContainer c) async {
  c.listen(chatPatternChoiceProvider(_id), (_, __) {});
  await c.read(coupleProfileProvider(const AboutUsTarget.shared(_id)).future);
  try {
    await c.read(relationshipLifecycleProvider.future);
  } catch (_) {}
  await Future<void>.delayed(Duration.zero);
  return c.read(chatPatternChoiceProvider(_id));
}

void main() {
  test('the anniversary with everything clear → anniversary', () async {
    final c = _container(clock: () => DateTime(2026, 12, 9, 10));
    expect((await _settled(c)).key, ChatPatternKey.anniversary);
  });

  test('lifecycle still loading → standard', () async {
    final c = _container(
      clock: () => DateTime(2026, 12, 9, 10),
      lifecycle: () => Future.delayed(const Duration(days: 1)),
    );
    c.listen(chatPatternChoiceProvider(_id), (_, __) {});
    await c.read(coupleProfileProvider(const AboutUsTarget.shared(_id)).future);
    expect(c.read(chatPatternChoiceProvider(_id)).key, ChatPatternKey.standard);
  });

  test('lifecycle failed to load → standard', () async {
    final c = _container(
      clock: () => DateTime(2026, 12, 9, 10),
      lifecycle: () async => throw StateError('offline'),
    );
    expect((await _settled(c)).key, ChatPatternKey.standard);
  });

  test('quiet → standard', () async {
    final c = _container(clock: () => DateTime(2026, 12, 9, 10), quiet: true);
    expect((await _settled(c)).key, ChatPatternKey.standard);
  });

  test('at midnight the open chat moves to the new day by itself', () {
    fakeAsync((async) {
      var now = DateTime(2026, 12, 9, 23, 59);
      final c = _container(clock: () => now);
      final seen = <ChatPatternKey>[];
      c.listen(
        chatPatternChoiceProvider(_id),
        (_, next) => seen.add(next.key),
        fireImmediately: true,
      );
      // Riverpod rebuilds on a zero timer: let the loads land.
      async.elapse(const Duration(milliseconds: 10));
      expect(
        c.read(chatPatternChoiceProvider(_id)).key,
        ChatPatternKey.anniversary,
      );
      now = DateTime(2026, 12, 10, 0, 0, 30);
      async.elapse(const Duration(minutes: 2));
      expect(
        c.read(chatPatternChoiceProvider(_id)).key,
        ChatPatternKey.standard,
      );
    });
  });

  test(
    'profile still loading: no season flash before the anniversary',
    () async {
      final c = _container(
        clock: () => DateTime(2027, 2, 14, 10),
        profile: _SlowProfile.new,
      );
      c.listen(chatPatternChoiceProvider(_id), (_, __) {});
      await c.read(relationshipLifecycleProvider.future);
      await Future<void>.delayed(Duration.zero);
      expect(
        c.read(chatSeasonsPreferenceProvider).seasons,
        contains(ChatSeason.valentines),
      );
      expect(
        c.read(chatPatternChoiceProvider(_id)).key,
        ChatPatternKey.standard,
      );
    },
  );

  group('birthdays saved in Together (owner 2026-12-10)', () {
    Future<ChatPatternChoice> settledWith(
      ProviderContainer c,
    ) async {
      c.listen(chatBirthdaysProvider(_id), (_, __) {});
      await c.read(remindersListProvider.future);
      return _settled(c);
    }

    test("this couple's birthday today → the party, saying whose", () async {
      final c = _container(
        clock: () => DateTime(2026, 3, 4, 10),
        reminders: [_reminder('b1', at: DateTime(1995, 3, 4, 9))],
      );
      final choice = await settledWith(c);
      expect(choice.key, ChatPatternKey.birthday);
      expect(choice.greeting, "Ama's birthday 🎂");
      expect(choice.windowId, 'birthday-b1-2026');
    });

    test("another couple's, or not a birthday → not today's", () async {
      // In May: no season on (all are on by default).
      final c = _container(
        clock: () => DateTime(2026, 5, 4, 10),
        reminders: [
          _reminder('b1', relationshipId: 'rel-2', at: DateTime(1995, 5, 4, 9)),
          _reminder('c1', type: 'custom', at: DateTime(1995, 5, 4, 9)),
        ],
      );
      expect((await settledWith(c)).key, ChatPatternKey.standard);
    });

    test('quiet → standard, birthday or not', () async {
      final c = _container(
        clock: () => DateTime(2026, 3, 4, 10),
        quiet: true,
        reminders: [_reminder('b1', at: DateTime(1995, 3, 4, 9))],
      );
      expect((await settledWith(c)).key, ChatPatternKey.standard);
    });
  });
}
