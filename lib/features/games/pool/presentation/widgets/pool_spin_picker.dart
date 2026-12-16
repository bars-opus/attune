import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_how_to_play_sheet.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:flutter/material.dart';

import 'pool_cue_strip.dart';
import 'pool_table_painter.dart';

/// The spin picker (Spec §8.2) on the games' shared sheet: a large cue ball
/// with a dot to drag, held inside half the radius, and Centre. The spin
/// changes as the dot moves; the sheet answers the spin it was left at
/// (in thousandths of the radius), however it was closed.
Future<(int, int)> showPoolSpinPicker(
  BuildContext context, {
  required int a,
  required int b,
  required PoolControlWords words,
}) async {
  var spin = (a, b);
  await showGameInfoSheet(
    context,
    theme: PoolLook.theme,
    child: GameInfoSheet(
      title: words.spinTitle,
      child: PoolSpinPad(a: a, b: b, words: words, onChanged: (v) => spin = v),
    ),
  );
  return spin;
}

/// The large cue ball and Centre.
class PoolSpinPad extends StatefulWidget {
  const PoolSpinPad({
    required this.a,
    required this.b,
    required this.words,
    required this.onChanged,
    super.key,
  });

  final int a, b;
  final PoolControlWords words;
  final ValueChanged<(int, int)> onChanged;

  static const Key padKey = ValueKey('pool-spin-pad');

  @override
  State<PoolSpinPad> createState() => _PoolSpinPadState();
}

class _PoolSpinPadState extends State<PoolSpinPad> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  late int _a = widget.a, _b = widget.b;

  void _set(int a, int b) {
    setState(() {
      _a = a;
      _b = b;
    });
    widget.onChanged((a, b));
  }

  void _at(Offset local, double side) {
    // The ball's radius in the pad is 0.36 of its side (PoolSpinMarkPainter).
    final r = side * 0.36;
    final x = (local.dx - side / 2) / r;
    final y = -(local.dy - side / 2) / r;
    final aim = const PoolAim().withSpin(x, y);
    _set(aim.spinA, aim.spinB);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final side = c.maxWidth.clamp(0.0, 240.0);
            return Semantics(
              key: PoolSpinPad.padKey,
              label: widget.words.spinPad,
              container: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanDown: (d) => _at(d.localPosition, side),
                onPanUpdate: (d) => _at(d.localPosition, side),
                child: SizedBox.square(
                  dimension: side,
                  child: CustomPaint(painter: PoolSpinMarkPainter(_a, _b)),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        GameSecondaryButton(
          label: widget.words.centre,
          onTap: () => _set(0, 0),
        ),
      ],
    );
  }
}
