import 'dart:async';

import 'package:attune/core/services/app_content_visibility.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/couple_profile/presentation/couple_profile_providers.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/features/reminders/presentation/providers/reminders_providers.dart';
import 'package:attune/features/relationships/presentation/relationship_lifecycle_providers.dart';
import 'package:attune/features/settings/data/chat_seasons_preference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Today, for the day patterns (tests set it).
final chatPatternClockProvider = Provider<DateTime Function()>(
  (_) => DateTime.now,
);

/// The birthdays this couple saved in Together (owner 2026-12-10: a
/// birthday gets the milestone's party). Not loaded or unreadable: none.
final chatBirthdaysProvider = Provider.autoDispose
    .family<List<PatternBirthday>, String>((ref, relationshipId) {
      final reminders = ref.watch(remindersListProvider).valueOrNull;
      return [
        for (final r in reminders ?? const [])
          if (r.reminderType == 'birthday' && r.relationshipId == relationshipId)
            PatternBirthday(
              id: r.id,
              title: r.title,
              date: r.remindAt.toLocal(),
              yearly: r.recurrence == 'yearly',
            ),
      ];
    });

/// The pattern this chat shows today. Anything celebratory waits until we
/// know it's welcome: a paused, ended or archived space, a quiet period, or
/// either still loading or unreadable, keeps the standard pattern.
final chatPatternChoiceProvider = Provider.autoDispose
    .family<ChatPatternChoice, String>((ref, relationshipId) {
      final now = ref.watch(chatPatternClockProvider)();
      // A chat left open overnight moves to the new day at midnight, and
      // again on coming back to Attune (timers sleep while it's away).
      final midnight = DateTime(now.year, now.month, now.day + 1);
      final timer = Timer(
        midnight.difference(now) + const Duration(seconds: 1),
        ref.invalidateSelf,
      );
      ref.onDispose(timer.cancel);
      refreshWhenVisibleAgain(ref);

      final lifecycle = ref.watch(relationshipLifecycleProvider);
      final blockedBySpace =
          lifecycle.isLoading ||
          lifecycle.hasError ||
          lifecycle.valueOrNull != null ||
          ref.watch(isQuietProvider);
      final prefs = ref.watch(chatSeasonsPreferenceProvider);
      final profile =
          blockedBySpace
              ? null
              : ref.watch(aboutUsTogetherSinceProvider(relationshipId));
      // Until the together date is known, no season either: it could be
      // the anniversary (no flash of the wrong day). Unreadable (offline),
      // the seasons still show.
      final blocked = blockedBySpace || (profile?.isLoading ?? false);
      return resolveChatPattern(
        today: now,
        since: profile?.valueOrNull?.since,
        blocked: blocked,
        personalOn: prefs.personal,
        birthdays:
            blocked || !prefs.personal
                ? const []
                : ref.watch(chatBirthdaysProvider(relationshipId)),
        seasons: {
          for (final s in prefs.seasons)
            if (s.reviewed) s,
        },
      );
    });
