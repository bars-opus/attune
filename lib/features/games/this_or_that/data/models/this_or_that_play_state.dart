/// Where an all-at-once This or That game stands for the viewer
/// (`this_or_that_play_state`, 20270113100500): how many cards each partner
/// has answered and who has locked in. Never a choice: the partner's
/// answers stay private until both have locked in.
class ThisOrThatPlayState {
  const ThisOrThatPlayState({
    required this.myAnsweredCount,
    required this.partnerAnsweredCount,
    this.myLockedAt,
    this.partnerLockedAt,
    this.myRevealSeenAt,
  });

  final int myAnsweredCount;
  final int partnerAnsweredCount;
  final DateTime? myLockedAt;
  final DateTime? partnerLockedAt;
  final DateTime? myRevealSeenAt;

  bool get iLockedIn => myLockedAt != null;
  bool get partnerLockedIn => partnerLockedAt != null;
  bool get revealSeen => myRevealSeenAt != null;

  static ThisOrThatPlayState fromJson(Map<String, dynamic> json) {
    return ThisOrThatPlayState(
      myAnsweredCount: (json['my_answered_count'] as num?)?.toInt() ?? 0,
      partnerAnsweredCount:
          (json['partner_answered_count'] as num?)?.toInt() ?? 0,
      myLockedAt: _time(json['my_locked_at']),
      partnerLockedAt: _time(json['partner_locked_at']),
      myRevealSeenAt: _time(json['my_reveal_seen_at']),
    );
  }

  static DateTime? _time(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
