import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';

/// One tone a game of Truth or Dare can be played in.
@immutable
class TruthOrDareTone {
  const TruthOrDareTone({
    required this.id,
    required this.emoji,
  });

  /// The `game_sessions.tone` value.
  final String id;
  final String emoji;

  /// The tone's name, in the reader's language.
  String label(AppLocalizations l) => switch (id) {
    'romantic' => l.games_truthOrDare_tone_romantic,
    'playful' => l.games_truthOrDare_tone_playful,
    'spicy' => l.games_truthOrDare_tone_spicy,
    'intimate' => l.games_truthOrDare_tone_intimate,
    _ => l.games_truthOrDare_tone_connecting,
  };

  /// A line under the label, for the landing page's rows.
  String description(AppLocalizations l) => switch (id) {
    'romantic' => l.games_truthOrDare_toneDesc_romantic,
    'playful' => l.games_truthOrDare_toneDesc_playful,
    'spicy' => l.games_truthOrDare_toneDesc_spicy,
    'intimate' => l.games_truthOrDare_toneDesc_intimate,
    _ => l.games_truthOrDare_toneDesc_connecting,
  };
}

/// The tones, in the order they are offered: the tone screen's cards and
/// the landing page's rows.
const List<TruthOrDareTone> truthOrDareTones = [
  TruthOrDareTone(
    id: 'connecting',
    emoji: '💙',
  ),
  TruthOrDareTone(
    id: 'romantic',
    emoji: '❤️',
  ),
  TruthOrDareTone(
    id: 'playful',
    emoji: '😄',
  ),
  TruthOrDareTone(
    id: 'spicy',
    emoji: '🔥',
  ),
  TruthOrDareTone(
    id: 'intimate',
    emoji: '🌙',
  ),
];

/// The label for the tone [id]: 'Connecting' for null or a tone this build
/// does not know, as a game with no tone is played in Connecting.
String truthOrDareToneLabel(AppLocalizations l, String? id) {
  for (final tone in truthOrDareTones) {
    if (tone.id == id) return tone.label(l);
  }
  return truthOrDareTones.first.label(l);
}
