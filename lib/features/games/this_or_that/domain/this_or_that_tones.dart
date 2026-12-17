import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// One mood a game of This or That can be played in.
@immutable
class ThisOrThatTone {
  const ThisOrThatTone({
    required this.id,
    required this.icon,
    required this.color,
  });

  /// The `game_sessions.tone` value.
  final String id;
  final IconData icon;
  final Color color;

  /// The mood's name, in the reader's language.
  String label(AppLocalizations l) => switch (id) {
    'romantic' => l.games_thisOrThat_tone_romantic,
    'playful' => l.games_thisOrThat_tone_playful,
    'spicy' => l.games_thisOrThat_tone_spicy,
    'intimate' => l.games_thisOrThat_tone_intimate,
    _ => l.games_thisOrThat_tone_connecting,
  };

  /// A line under the label, for the landing page's rows.
  String description(AppLocalizations l) => switch (id) {
    'romantic' => l.games_thisOrThat_toneDesc_romantic,
    'playful' => l.games_thisOrThat_toneDesc_playful,
    'spicy' => l.games_thisOrThat_toneDesc_spicy,
    'intimate' => l.games_thisOrThat_toneDesc_intimate,
    _ => l.games_thisOrThat_toneDesc_connecting,
  };
}

/// The tones, in the order they are offered: the tone screen's cards and
/// the landing page's rows.
const List<ThisOrThatTone> thisOrThatTones = [
  ThisOrThatTone(
    id: 'connecting',
    icon: Icons.people_alt_rounded,
    color: Color(0xFF3F66D4),
  ),
  ThisOrThatTone(
    id: 'romantic',
    icon: Icons.favorite_rounded,
    color: Color(0xFFD94C65),
  ),
  ThisOrThatTone(
    id: 'playful',
    icon: Icons.celebration_rounded,
    color: Color(0xFFF09A36),
  ),
  ThisOrThatTone(
    id: 'spicy',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFE35843),
  ),
  ThisOrThatTone(
    id: 'intimate',
    icon: Icons.nights_stay_rounded,
    color: Color(0xFF7957C8),
  ),
];

/// The mood [tone] as a name: the known ones in the reader's language, an
/// empty one as Connecting, and any other as its own word, capitalised.
String thisOrThatToneName(AppLocalizations l, String tone) {
  if (tone.isEmpty) return thisOrThatTones.first.label(l);
  for (final known in thisOrThatTones) {
    if (known.id == tone) return known.label(l);
  }
  return '${tone[0].toUpperCase()}${tone.substring(1)}';
}
