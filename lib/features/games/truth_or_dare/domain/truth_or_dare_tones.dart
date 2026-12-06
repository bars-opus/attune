import 'package:flutter/foundation.dart';

/// One tone a game of Truth or Dare can be played in.
@immutable
class TruthOrDareTone {
  const TruthOrDareTone({
    required this.id,
    required this.label,
    required this.emoji,
    required this.description,
  });

  /// The `game_sessions.tone` value.
  final String id;
  final String label;
  final String emoji;

  /// A line under the label, for the landing page's rows.
  final String description;
}

/// The tones, in the order they are offered: the tone screen's cards and
/// the landing page's rows.
const List<TruthOrDareTone> truthOrDareTones = [
  TruthOrDareTone(
    id: 'connecting',
    label: 'Connecting',
    emoji: '💙',
    description: 'Warm questions and gentle dares',
  ),
  TruthOrDareTone(
    id: 'romantic',
    label: 'Romantic',
    emoji: '❤️',
    description: 'Soft, close and affectionate',
  ),
  TruthOrDareTone(
    id: 'playful',
    label: 'Playful',
    emoji: '😄',
    description: 'Silly truths and sillier dares',
  ),
  TruthOrDareTone(
    id: 'spicy',
    label: 'Spicy',
    emoji: '🔥',
    description: 'Flirty, with extra heat',
  ),
  TruthOrDareTone(
    id: 'intimate',
    label: 'Intimate',
    emoji: '🌙',
    description: 'Adult prompts, and each of you is asked first',
  ),
];

/// The label for the tone [id]: 'Connecting' for null or a tone this build
/// does not know, as a game with no tone is played in Connecting.
String truthOrDareToneLabel(String? id) {
  for (final tone in truthOrDareTones) {
    if (tone.id == id) return tone.label;
  }
  return truthOrDareTones.first.label;
}
