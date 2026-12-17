import 'package:attune/features/games/platform/shell/game_answer_field.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// The written side of the paper, and its outside when folded.
///
/// Paper is paper in any theme: these do not follow the app's light or
/// dark colours, and the ink on them is fixed with them.
const Color truthOrDarePaperColor = Color(0xFFFBF5E6);
const Color truthOrDarePaperBackColor = Color(0xFFF2E9D2);

const Color _ink = Color(0xFF2A2740);
const Color _mutedInk = Color(0xFF6B6577);

/// The envelopes' own colours (truth_or_dare_envelope.dart): a truth is
/// inked in the blue envelope's navy, a dare in the red one's burgundy.
const Color _truthInk = Color(0xFF1F3A6E);
const Color _dareInk = Color(0xFF7A1C2E);

/// The ink of a [kind] ('truth' or 'dare'): its envelope's colour, as the
/// paper's stamp and the sent tick wear it.
Color truthOrDareAccent(String kind) => kind == 'dare' ? _dareInk : _truthInk;

/// How far apart the rules are, as a multiple of the writing's size.
const double _lineHeight = 1.5;

/// The paper a Truth or Dare envelope holds (owner 2026-12-13): a ruled
/// letter, folded in three to fit its envelope, with the question or the
/// dare written on its lines.
///
/// Every place a prompt is shown shows it on this paper: the player's
/// turn, the partner watching, the round's result. The envelope scene
/// unfolds it (truth_or_dare_envelope_scene.dart); the paper itself does
/// not move.
///
/// A truth is answered on the paper too ([answer], owner 2026-12-13): the
/// player writes under the question, on the same rules. A dare is done,
/// not written, and has no lines to write on.
class TruthOrDarePaper extends StatelessWidget {
  const TruthOrDarePaper({
    super.key,
    required this.kind,
    required this.prompt,
    this.author,
    this.compact = false,
    this.answer,
    this.said,
  });

  /// 'truth' or 'dare'.
  final String kind;
  final String prompt;

  /// Who wrote a prompt of the couple's own; null for the game's.
  final String? author;

  /// A smaller hand, where the paper shares the screen with an answer.
  final bool compact;

  /// The answer the turn's player writes on the paper; null where nothing
  /// is written (a dare, the partner watching, the result).
  final TruthOrDarePaperAnswer? answer;

  /// What was said to it, written where the answer was: the round's
  /// result.
  final TruthOrDarePaperSaid? said;

  @override
  Widget build(BuildContext context) {
    final answer = this.answer;
    final said = this.said;
    final dare = kind == 'dare';
    final accent = dare ? _dareInk : _truthInk;
    final textTheme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);

    final writing = ((compact
                ? textTheme.titleMedium
                : textTheme.headlineSmall) ??
            const TextStyle(fontSize: 24))
        .copyWith(
          color: _ink,
          fontWeight: FontWeight.w600,
          height: _lineHeight,
        );
    // Every line of writing takes exactly one rule's height, whatever is
    // written on it, so the rules can be drawn without laying the text out.
    final strut = StrutStyle.fromTextStyle(writing, forceStrutHeight: true);
    final probe = TextPainter(
      text: TextSpan(text: 'x', style: writing),
      strutStyle: strut,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final line = probe.height;
    final baseline = probe.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    probe.dispose();

    final labelStyle = (textTheme.labelSmall ?? const TextStyle(fontSize: 11))
        .copyWith(
          color: accent,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        );
    final stampHeight = scaler.scale(labelStyle.fontSize ?? 11) * 1.4 + 10;

    // The pin near the top edge, then the label under it (owner
    // 2026-12-14): a little less paper above, for the pin's room.
    final padTop = compact ? 8.0 : 12.0;
    final padX = compact ? 16.0 : 22.0;
    final headerHeight = line > stampHeight ? line : stampHeight;
    final gap = compact ? 2.0 : 6.0;
    // A rule sits a little under the letters, as on a ruled page.
    final firstRule =
        padTop + TruthOrDarePin.size + headerHeight + gap + baseline +
        line * 0.1;

    // The sheet is a filled box, as every surface words sit on in the
    // games is: what reads the screen for contrast finds it.
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: truthOrDarePaperColor,
        borderRadius: BorderRadius.all(
          Radius.circular(TruthOrDarePaperPainter.radius),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: CustomPaint(
        key: const Key('tod-paper-sheet'),
        painter: TruthOrDarePaperPainter(
          accent: accent,
          firstRule: firstRule,
          ruleSpacing: line,
        ),
        child: Padding(
          // No margin line (owner 2026-12-13): the writing sits as far
          // from the left edge as from the right.
          padding: EdgeInsets.fromLTRB(padX, padTop, padX, line * 0.75),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pinned to the board at the top centre (owner 2026-12-14).
                Align(
                  alignment: Alignment.topCenter,
                  child: TruthOrDarePin(
                    key: const Key('tod-paper-pin'),
                    color: accent,
                  ),
                ),
                SizedBox(
                  height: headerHeight,
                  // Centred on the sheet, as the prompt under it is
                  // (owner 2026-12-13).
                  child: Align(
                    alignment: Alignment.center,
                    child: _Stamp(
                      label: kind.toUpperCase(),
                      icon:
                          dare
                              ? Icons.local_fire_department_rounded
                              : Icons.psychology_alt_rounded,
                      color: accent,
                      style: labelStyle,
                    ),
                  ),
                ),
                SizedBox(height: gap),
                // A sheet, not a strip: room for three lines of writing
                // even when the prompt is one. The lines to answer on make
                // that room themselves.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: answer == null && said == null ? line * 3 : 0,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      prompt,
                      style: writing,
                      strutStyle: strut,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                if (author != null)
                  Text(
                    AppLocalizations.of(context)!.games_truthOrDare_writtenBy(author!),
                    strutStyle: strut,
                    style: textTheme.bodySmall?.copyWith(
                      color: _mutedInk,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                if (answer != null)
                  _Answer(
                    answer: answer,
                    // The player's own hand: smaller than the printed
                    // question, in the pen's ink, on the same rules.
                    style: (textTheme.titleMedium ??
                            const TextStyle(fontSize: 16))
                        .copyWith(fontWeight: FontWeight.w500),
                    strut: strut,
                    line: line,
                    pen: accent,
                  ),
                if (said != null)
                  _Said(
                    said: said,
                    label: labelStyle,
                    // The same hand the answer was written in.
                    style: (textTheme.titleMedium ??
                            const TextStyle(fontSize: 16))
                        .copyWith(fontWeight: FontWeight.w500, color: accent),
                    strut: strut,
                    line: line,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What the turn's player writes on the paper, and where it is kept.
class TruthOrDarePaperAnswer {
  const TruthOrDarePaperAnswer({
    required this.controller,
    required this.hint,
    required this.maxLength,
    required this.onChanged,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final ValueChanged<String> onChanged;

  /// While the answer is being sent.
  final bool readOnly;
}

/// What was said to the prompt, as the result's paper shows it.
class TruthOrDarePaperSaid {
  const TruthOrDarePaperSaid({
    required this.who,
    required this.text,
    this.aside = false,
    this.reveal,
    this.written,
  });

  /// Whose it is: "You", or the partner's name.
  final String who;

  /// The answer, or the sentence that stands in for one.
  final String text;

  /// Not their words (kept to themselves): slanted, as an aside.
  final bool aside;

  /// The ink coming up, 0 to 1; null for there already. Its room on the
  /// paper is kept either way.
  final Animation<double>? reveal;

  /// The answer being written out, letter by letter: how much of it is
  /// inked, 0 to 1. Null for all of it. All of it keeps its room, and all
  /// of it is read out, whatever is inked so far.
  final Animation<double>? written;
}

/// Whose answer it is, and the answer, each on whole rules.
class _Said extends StatelessWidget {
  const _Said({
    required this.said,
    required this.label,
    required this.style,
    required this.strut,
    required this.line,
  });

  final TruthOrDarePaperSaid said;
  final TextStyle label;
  final TextStyle style;
  final StrutStyle strut;
  final double line;

  @override
  Widget build(BuildContext context) {
    final words = style.copyWith(
      fontStyle: said.aside ? FontStyle.italic : FontStyle.normal,
    );
    final writing = said.written;
    final written = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          said.who.toUpperCase(),
          strutStyle: strut,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: label,
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: line * 2),
          child:
              writing == null
                  ? Text(
                    said.text,
                    key: const Key('tod-paper-said'),
                    strutStyle: strut,
                    style: words,
                  )
                  : AnimatedBuilder(
                    animation: writing,
                    builder: (context, _) {
                      // Whole letters (an emoji is one), the rest laid
                      // out unseen so no line moves as the ink reaches it.
                      final letters = said.text.characters;
                      final inked =
                          (letters.length * writing.value.clamp(0.0, 1.0))
                              .floor();
                      return Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: letters.take(inked).string),
                            TextSpan(
                              text: letters.skip(inked).string,
                              style: const TextStyle(
                                color: Color(0x00000000),
                              ),
                            ),
                          ],
                        ),
                        key: const Key('tod-paper-said'),
                        semanticsLabel: said.text,
                        strutStyle: strut,
                        style: words,
                      );
                    },
                  ),
        ),
      ],
    );
    final reveal = said.reveal;
    return SizedBox(
      width: double.infinity,
      child:
          reveal == null
              ? written
              : FadeTransition(opacity: reveal, child: written),
    );
  }
}

/// Papers under this are drawn, not written on: the answer's lines show
/// what is written so far, with no field. The envelope scene draws the
/// paper several times over while it unfolds; only the one lying open
/// takes the writing.
class TruthOrDarePaperStill extends InheritedWidget {
  const TruthOrDarePaperStill({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TruthOrDarePaperStill>() !=
      null;

  @override
  bool updateShouldNotify(TruthOrDarePaperStill oldWidget) => false;
}

/// The lines the answer is written on: whose they are, the field, and how
/// much of the room is used. Every part is whole rules high.
class _Answer extends StatelessWidget {
  const _Answer({
    required this.answer,
    required this.style,
    required this.strut,
    required this.line,
    required this.pen,
  });

  final TruthOrDarePaperAnswer answer;
  final TextStyle style;
  final StrutStyle strut;
  final double line;
  final Color pen;

  @override
  Widget build(BuildContext context) {
    final small = (Theme.of(context).textTheme.bodySmall ??
            const TextStyle(fontSize: 12))
        .copyWith(color: _mutedInk);
    final still = TruthOrDarePaperStill.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.games_truthOrDare_yourAnswer,
          strutStyle: strut,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: small.copyWith(fontStyle: FontStyle.italic),
        ),
        if (still)
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: line * 3),
            child: SizedBox(
              width: double.infinity,
              child:
                  answer.controller.text.isEmpty
                      ? Text(
                        answer.hint,
                        strutStyle: strut,
                        maxLines: 3,
                        style: style.copyWith(color: _mutedInk),
                      )
                      : Text(
                        answer.controller.text,
                        strutStyle: strut,
                        style: style.copyWith(color: pen),
                      ),
            ),
          )
        else
          GameAnswerField(
            controller: answer.controller,
            readOnly: answer.readOnly,
            hint: answer.hint,
            maxLength: answer.maxLength,
            onChanged: answer.onChanged,
            paper: GameAnswerPaper(
              ink: pen,
              mutedInk: _mutedInk,
              style: style,
              strutStyle: strut,
            ),
          ),
        SizedBox(
          width: double.infinity,
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: answer.controller,
            builder:
                (context, value, _) => Text(
                  '${value.text.characters.length}/${answer.maxLength}',
                  semanticsLabel: AppLocalizations.of(
                    context,
                  )!.games_truthOrDare_characterCount(
                    value.text.characters.length,
                    answer.maxLength,
                  ),
                  textAlign: TextAlign.end,
                  strutStyle: strut,
                  maxLines: 1,
                  style: small,
                ),
          ),
        ),
      ],
    );
  }
}

/// A board pin through the top of the paper (owner 2026-12-14): a round
/// head in its envelope's colour, lit from the top left, casting a small
/// shadow on the sheet. Decorative.
class TruthOrDarePin extends StatelessWidget {
  const TruthOrDarePin({super.key, required this.color});

  /// The envelope's colour: red for a dare, blue for a truth.
  final Color color;

  /// The square it is drawn in.
  static const double size = 20;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: const Size.square(size),
        painter: _PinPainter(color),
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  const _PinPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final r = size.shortestSide * 0.36;
    // Its shadow, cast down and to the right onto the paper.
    canvas.drawCircle(
      centre + Offset(r * 0.35, r * 0.5),
      r,
      Paint()
        ..color = const Color(0x40000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    // The head: lit from the top left.
    final head = Rect.fromCircle(center: centre, radius: r);
    final light = Color.lerp(color, const Color(0xFFFFFFFF), 0.45)!;
    final dark = Color.lerp(color, const Color(0xFF000000), 0.35)!;
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.45),
          radius: 0.95,
          colors: [light, color, dark],
          stops: const [0, 0.55, 1],
        ).createShader(head),
    );
    // A glint.
    canvas.drawOval(
      Rect.fromCenter(
        center: centre + Offset(-r * 0.38, -r * 0.42),
        width: r * 0.62,
        height: r * 0.42,
      ),
      Paint()..color = const Color(0xB3FFFFFF),
    );
  }

  @override
  bool shouldRepaint(_PinPainter old) => old.color != color;
}

/// TRUTH or DARE, a little askew: a label filled in its envelope's own
/// colour (owner 2026-12-13), lettered in white as the envelope's seal is
/// light on it.
class _Stamp extends StatelessWidget {
  const _Stamp({
    required this.label,
    required this.icon,
    required this.color,
    required this.style,
  });

  final String label;
  final IconData icon;
  final Color color;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.035,
      child: DecoratedBox(
        key: const Key('tod-paper-stamp'),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: const Color(0xFFFFFFFF)),
              const SizedBox(width: 5),
              Text(
                label,
                style: style.copyWith(color: const Color(0xFFFFFFFF)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What is printed and pressed into the sheet under the writing: its
/// rules and the two creases it was folded on.
class TruthOrDarePaperPainter extends CustomPainter {
  const TruthOrDarePaperPainter({
    required this.accent,
    required this.firstRule,
    required this.ruleSpacing,
  });

  /// The ink of the rules.
  final Color accent;

  /// Where the first rule sits, from the top of the sheet.
  final double firstRule;

  /// From one rule to the next: one line of writing.
  final double ruleSpacing;

  static const double radius = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final sheet = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(radius),
    );
    canvas.save();
    canvas.clipRRect(sheet);

    final rule =
        Paint()
          ..color = accent.withValues(alpha: 0.2)
          ..strokeWidth = 1;
    if (ruleSpacing > 0) {
      for (var y = firstRule; y < size.height - 6; y += ruleSpacing) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
      }
    }

    // Folded in three: each crease catches the light above it and holds a
    // little shade below. Soft, with no line of its own: the rules are
    // the lines on this page.
    for (final crease in [size.height / 3, size.height * 2 / 3]) {
      const reach = 10.0;
      final above = Rect.fromLTWH(0, crease - reach, size.width, reach);
      final below = Rect.fromLTWH(0, crease, size.width, reach);
      canvas.drawRect(
        above,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00FFFFFF), Color(0x4DFFFFFF)],
          ).createShader(above),
      );
      canvas.drawRect(
        below,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x12000000), Color(0x00000000)],
          ).createShader(below),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(TruthOrDarePaperPainter old) =>
      old.accent != accent ||
      old.firstRule != firstRule ||
      old.ruleSpacing != ruleSpacing;
}

/// The outside of the folded paper: blank, as the writing is inside.
class TruthOrDarePaperBack extends StatelessWidget {
  const TruthOrDarePaperBack({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: truthOrDarePaperBackColor,
        borderRadius: BorderRadius.all(
          Radius.circular(TruthOrDarePaperPainter.radius),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
    );
  }
}
