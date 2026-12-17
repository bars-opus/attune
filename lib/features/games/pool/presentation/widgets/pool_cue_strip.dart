import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pool_table_painter.dart';

/// The controls' spoken names and words. The play screen passes Pool's
/// own (`PoolStrings`); every sentence a player reads lives there, not in
/// these widgets.
@immutable
class PoolControlWords {
  const PoolControlWords({
    required this.cue,
    required this.ruler,
    required this.spin,
    required this.spinTitle,
    required this.spinPad,
    required this.centre,
    required this.cueBallInHand,
  });

  /// The cue strip: what it is and what it does.
  final String cue;

  /// The fine-aim ruler.
  final String ruler;

  /// The cue-ball button that opens the spin picker.
  final String spin;

  /// The spin picker's heading, and its large cue ball.
  final String spinTitle;
  final String spinPad;

  /// Puts the spin back in the middle.
  final String centre;

  /// The cue ball while it is placed with ball in hand.
  final String cueBallInHand;
}

/// The control band (Spec §8.1, §8.2): the fine-aim ruler above, the cue
/// strip below, each 48 dp high. Drag the cue right to draw it back (a
/// tick at each tenth); let go to shoot; slide back to the start to
/// cancel. The cue-ball button on the left shows the spin and opens the
/// picker.
class PoolCueStrip extends ConsumerStatefulWidget {
  const PoolCueStrip({
    required this.words,
    required this.onPull,
    required this.onRelease,
    required this.onCancel,
    required this.onRuler,
    required this.onSpinTap,
    this.spinA = 0,
    this.spinB = 0,
    this.enabled = true,
    this.reason,
    this.spinTarget,
    super.key,
  });

  /// Put on the spin button, for a coach step to point at it.
  final GlobalKey? spinTarget;

  final PoolControlWords words;

  /// The power so far, 0…1, while the cue is drawn.
  final ValueChanged<double> onPull;

  /// Let go with the cue drawn: shoot.
  final VoidCallback onRelease;

  /// Let go back at the start: no shot.
  final VoidCallback onCancel;

  /// Degrees to turn the aim: 0.05° per dp, dragging right turns it
  /// clockwise (negative).
  final ValueChanged<double> onRuler;
  final VoidCallback onSpinTap;

  /// The spin, in thousandths of the radius (shown on the button).
  final int spinA, spinB;

  /// Off: nothing pulls, and [reason] says why.
  final bool enabled;
  final String? reason;

  static const double rowHeight = 48;
  static const Key stripKey = ValueKey('pool-cue-strip');
  static const Key rulerKey = ValueKey('pool-ruler');
  static const Key spinKey = ValueKey('pool-spin-button');

  @override
  ConsumerState<PoolCueStrip> createState() => _PoolCueStripState();
}

class _PoolCueStripState extends ConsumerState<PoolCueStrip> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  double _pulled = 0;
  double _width = 1;
  double? _startX;
  int _tenth = 0;

  void _start(DragStartDetails d) {
    if (!widget.enabled) return;
    _startX = d.localPosition.dx;
    _tenth = 0;
  }

  void _update(DragUpdateDetails d) {
    final start = _startX;
    if (start == null) return;
    final pulled = (d.localPosition.dx - start).clamp(0.0, _width);
    final power = const PoolAim().withPull(pulled, _width).power;
    final tenth = (power * 10).floor();
    if (tenth != _tenth) {
      _tenth = tenth;
      ref.read(gameFeedbackProvider).tick();
    }
    setState(() => _pulled = pulled);
    widget.onPull(power);
  }

  void _end() {
    if (_startX == null) return;
    final aim = const PoolAim().withPull(_pulled, _width);
    _startX = null;
    setState(() => _pulled = 0);
    aim.drawn ? widget.onRelease() : widget.onCancel();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.words;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          key: PoolCueStrip.rulerKey,
          label: w.ruler,
          container: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate:
                widget.enabled
                    ? (d) =>
                        widget.onRuler(-d.delta.dx * PoolAim.rulerDegreesPerDp)
                    : null,
            child: const SizedBox(
              height: PoolCueStrip.rowHeight,
              child: CustomPaint(painter: _RulerPainter()),
            ),
          ),
        ),
        SizedBox(
          height: PoolCueStrip.rowHeight,
          child: Row(
            children: [
              KeyedSubtree(
                key: widget.spinTarget,
                child: Semantics(
                  key: PoolCueStrip.spinKey,
                  button: true,
                  label: w.spin,
                  container: true,
                  excludeSemantics: true,
                  onTap: widget.onSpinTap,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onSpinTap,
                    child: SizedBox.square(
                      dimension: PoolCueStrip.rowHeight,
                      child: CustomPaint(
                        painter: PoolSpinMarkPainter(
                          widget.spinA,
                          widget.spinB,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    _width = c.maxWidth;
                    final reason = widget.reason;
                    if (!widget.enabled) {
                      return Semantics(
                        key: PoolCueStrip.stripKey,
                        label: w.cue,
                        enabled: false,
                        container: true,
                        child: Center(
                          child: Text(
                            reason ?? '',
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: GameTheme.mutedOnGround,
                              fontSize: 14,
                              height: 1.2,
                            ),
                          ),
                        ),
                      );
                    }
                    return Semantics(
                      key: PoolCueStrip.stripKey,
                      label: w.cue,
                      container: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragStart: _start,
                        onHorizontalDragUpdate: _update,
                        onHorizontalDragEnd: (_) => _end(),
                        onHorizontalDragCancel: _end,
                        child: CustomPaint(
                          size: Size(c.maxWidth, PoolCueStrip.rowHeight),
                          painter: _StripPainter(_pulled / _width),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The cue ball with the spin's dot: on the button and in the picker.
class PoolSpinMarkPainter extends CustomPainter {
  const PoolSpinMarkPainter(this.a, this.b);

  final int a, b;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.36;
    canvas.drawCircle(c, r, Paint()..color = PoolLook.ball(0));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x40000000),
    );
    // The half-radius circle the dot stays inside.
    canvas.drawCircle(
      c,
      r * PoolAim.maxSpin,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x33000000),
    );
    final dot = c + Offset(a / 1000 * r, -b / 1000 * r);
    canvas.drawCircle(dot, r * 0.16, Paint()..color = const Color(0xFFD7263D));
  }

  @override
  bool shouldRepaint(PoolSpinMarkPainter old) => old.a != a || old.b != b;
}

/// The strip: a groove and the cue lying in it, tip at the left, drawn
/// back by [pull] (0…1) of the strip.
class _StripPainter extends CustomPainter {
  const _StripPainter(this.pull);

  final double pull;

  @override
  void paint(Canvas canvas, Size size) {
    final groove = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, size.height / 2 - 12, size.width, 24),
      const Radius.circular(12),
    );
    canvas.drawRRect(groove, Paint()..color = GameTheme.raised);
    canvas.save();
    canvas.clipRRect(groove);
    // Tenths along the groove.
    final mark =
        Paint()
          ..color = GameTheme.hairline
          ..strokeWidth = 1;
    for (var i = 1; i < 10; i++) {
      final x = size.width * i / 10;
      canvas.drawLine(
        Offset(x, size.height / 2 - 6),
        Offset(x, size.height / 2 + 6),
        mark,
      );
    }
    final x0 = 6 + pull * (size.width - 12);
    final y = size.height / 2;
    canvas.drawRRect(
      RRect.fromLTRBR(x0, y - 4, size.width, y + 4, const Radius.circular(4)),
      Paint()..color = const Color(0xFFE9D7B0),
    );
    canvas.drawRect(
      Rect.fromLTRB(x0 + (size.width - x0) * 0.55, y - 5, size.width, y + 5),
      Paint()..color = const Color(0xFF3B2414),
    );
    canvas.drawRect(
      Rect.fromLTRB(x0, y - 4, x0 + 6, y + 4),
      Paint()..color = const Color(0xFF3E6FA8),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StripPainter old) => old.pull != pull;
}

/// The ruler: fine ticks to drag across.
class _RulerPainter extends CustomPainter {
  const _RulerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, y - 14, size.width, 28),
        const Radius.circular(14),
      ),
      Paint()..color = GameTheme.raised,
    );
    final tick =
        Paint()
          ..color = GameTheme.mutedOnGround
          ..strokeWidth = 1;
    for (var x = 8.0, i = 0; x < size.width - 4; x += 8, i++) {
      final h = i % 5 == 0 ? 8.0 : 4.0;
      canvas.drawLine(Offset(x, y - h), Offset(x, y + h), tick);
    }
  }

  @override
  bool shouldRepaint(_RulerPainter old) => false;
}
