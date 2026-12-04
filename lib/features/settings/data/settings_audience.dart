import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:flutter/foundation.dart';

/// Which personal Settings rows mean something to this person (owner
/// 2026-12-02). Decided from what they have, never from the path label
/// alone, so a row appears the moment the thing it is about becomes real.
/// Safety, privacy and the account are never decided here: they always
/// show. While nothing is known (no answer yet, offline at first launch)
/// every row here shows, so nothing is hidden by mistake.
@immutable
class SettingsAudience {
  const SettingsAudience({
    required this.chat,
    required this.relationship,
    required this.outsidePerspective,
    required this.muted,
  });

  factory SettingsAudience.of({
    required bool known,
    required LinkState link,
    required AppPath? path,
    required bool datingEnrolled,
    required int? muted,
  }) {
    final partner = switch (link) {
      LinkState.linked || LinkState.paused || LinkState.endedWindow => true,
      _ => false,
    };
    return SettingsAudience(
      // Chat feel: once there is a chat, a partner's or Dating's.
      chat: !known || partner || datingEnrolled || path == AppPath.dating,
      // Pause and End: only while there is something to pause or end.
      relationship:
          !known || link == LinkState.linked || link == LinkState.paused,
      // Couples counselling: not for someone dating with no partner.
      outsidePerspective: !known || path != AppPath.dating || partner,
      // The list: only with someone on it (an unread list shows nothing).
      muted: (muted ?? 0) > 0,
    );
  }

  final bool chat;
  final bool relationship;
  final bool outsidePerspective;
  final bool muted;
}
