import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_envelope.dart';
import 'package:flutter/material.dart';

/// Truth or Dare's scene (owner 2026-12-11): two sealed envelopes, simple
/// and classic, after the owner's photos of stationery envelopes: deep
/// solid paper with soft shading at the folds (no outlines), closed with a
/// small metallic wax seal pressed with the game's initial in the person's
/// language. Navy with a silver seal for truth, burgundy with a gold seal
/// for dare. They float and sway a little when the scene may move. No
/// light beam or glow on the background (owner 2026-12-11).
Widget truthOrDareArtwork(
  BuildContext context,
  GameTheme theme, {
  required bool animate,
}) {
  final (truth, dare) = truthOrDareInitials(
    Localizations.maybeLocaleOf(context)?.languageCode,
  );
  // The app's own font for the letters.
  final font = Theme.of(context).textTheme.titleLarge?.fontFamily;
  return GameArtScene(
    animate: animate,
    painter:
        (time) => _EnvelopesPainter(
          theme: theme,
          time: time,
          truth: truth,
          dare: dare,
          font: font,
        ),
  );
}

/// The initials of "Truth" and "Dare" as the game is called in [language]
/// (owner 2026-12-11: the letters follow the language). English for any
/// language the app doesn't have.
(String, String) truthOrDareInitials(String? language) => switch (language) {
  'de' => ('W', 'P'), // Wahrheit oder Pflicht
  'es' => ('V', 'R'), // Verdad o reto
  'fr' => ('V', 'A'), // Action ou vérité
  'it' => ('V', 'O'), // Obbligo o verità
  'pt' => ('V', 'D'), // Verdade ou desafio
  _ => ('T', 'D'),
};

class _EnvelopesPainter extends GameArtPainter {
  _EnvelopesPainter({
    required super.theme,
    required super.time,
    required this.truth,
    required this.dare,
    required this.font,
  });

  final String truth;
  final String dare;
  final String? font;

  @override
  void paintScene(Canvas canvas, GameArtFrame frame) {
    final u = frame.unit;
    final small = frame.small;
    final width = (small ? 0.6 : 0.7) * u;
    final spread = small ? 0.16 : 0.22;
    // A little lower on the game's own page (owner 2026-12-11), whose art
    // is wider than tall; the hub's taller cards keep them where they are.
    // Eased by shape, so the page's pull-to-stretch doesn't jump.
    final page = ((frame.size.width / frame.size.height - 1.02) / 0.08).clamp(
      0.0,
      1.0,
    );
    final low = small ? 0.0 : 0.26 * page;

    // 36 Questions' faint grid behind (owner 2026-12-11: on every game).
    if (!small) gameArtGrid(canvas, frame);

    // Truth behind, a little higher, tipped left.
    _envelope(
      canvas,
      centre: frame.at(-spread, -0.1 + low) + Offset(0, wave(1) * u * 0.02),
      width: width,
      turn: -0.14 + wave(1, 0.25) * 0.025,
      kind: TruthOrDareKind.truth,
      letter: truth,
    );
    // Dare in front, a little lower, tipped right.
    _envelope(
      canvas,
      centre:
          frame.at(spread * 0.9, 0.12 + low) +
          Offset(0, wave(1, 0.5) * u * 0.02),
      width: width,
      turn: 0.12 + wave(1, 0.75) * 0.025,
      kind: TruthOrDareKind.dare,
      letter: dare,
    );
  }

  void _envelope(
    Canvas canvas, {
    required Offset centre,
    required double width,
    required double turn,
    required TruthOrDareKind kind,
    required String letter,
  }) {
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: width,
      height: width * 0.66,
    );
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..rotate(turn);
    paintTruthOrDareEnvelope(
      canvas,
      rect,
      kind: kind,
      letter: letter,
      font: font,
    );
    canvas.restore();
  }
}
