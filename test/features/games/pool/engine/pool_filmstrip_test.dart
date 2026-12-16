// Draws every golden scenario as a top-down film strip to
// build/pool/<name>.png: the table, each ball's path in its colour, a dot
// every 100 ms, a ring at each event, the balls where they started (faint)
// and ended, and the measured numbers. For looking at the feel on paper.
//
//   flutter test test/features/games/pool/engine/pool_filmstrip_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_scenarios.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../platform/support/game_test_support.dart' show loadGameTestFonts;
import 'support/pool_measure.dart';

const _width = 800.0;
const _header = 120.0;
const _r = poolBallRadius;

const _ballColours = <int, Color>{
  0: Color(0xFFF4F1E8),
  1: Color(0xFFF2C230),
  2: Color(0xFF2C5BD8),
  3: Color(0xFFE0402E),
  4: Color(0xFF7B47C2),
  5: Color(0xFFF08A24),
  6: Color(0xFF2E9E57),
  7: Color(0xFF8E2A35),
  8: Color(0xFF151515),
};

Color _colour(int id) => _ballColours[id > 8 ? id - 8 : id]!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadGameTestFonts);

  for (final s in poolScenarios) {
    test('film strip: ${s.name}', () async {
      final run = runScenario(s);
      final numbers = measure(run);
      if (s.name == 'break') {
        numbers['bytes'] = poolEncode(run.shot.recording).length.toDouble();
      }
      final bytes = await _draw(s, run, describe(numbers));
      final file = File('build/pool/${s.name}.png');
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(bytes);
      // ignore: avoid_print
      print('${s.name}: ${describe(numbers)}');
      expect(file.lengthSync(), greaterThan(2048));
    });
  }
}

Future<List<int>> _draw(PoolScenario s, PoolRun run, String numbers) async {
  final table = PoolTable.sevenFoot;
  final open = !s.table.hasCushions;
  // The window, in metres.
  final double x0, x1, y0, y1;
  if (open) {
    (x0, x1, y0, y1) = (-0.6, 0.6, -0.2, 2.2);
  } else {
    const m = 0.09;
    final hw = table.halfWidth * poolUnit, hl = table.halfLength * poolUnit;
    (x0, x1, y0, y1) = (-hw - m, hw + m, -hl - m, hl + m);
  }
  final scale = _width / (x1 - x0);
  final height = _header + (y1 - y0) * scale;
  // Metres to pixels; +y (the foot) is up the picture.
  Offset px(double x, double y) =>
      Offset((x - x0) * scale, _header + (y1 - y) * scale);
  Offset pu(int x, int y) => px(x * poolUnit, y * poolUnit);

  final rec = ui.PictureRecorder();
  final c = Canvas(rec, Rect.fromLTWH(0, 0, _width, height));
  c.drawRect(
    Rect.fromLTWH(0, 0, _width, height),
    Paint()..color = const Color(0xFF101114),
  );

  // The table.
  if (open) {
    c.drawRect(
      Rect.fromPoints(px(x0, y0), px(x1, y1)),
      Paint()..color = const Color(0xFF1F6B52),
    );
    final grid =
        Paint()
          ..color = const Color(0x22FFFFFF)
          ..strokeWidth = 1;
    for (var g = -0.5; g <= 0.5 + 1e-9; g += 0.1) {
      c.drawLine(px(g, y0), px(g, y1), grid);
    }
    for (var g = -0.2; g <= 2.2 + 1e-9; g += 0.1) {
      c.drawLine(px(x0, g), px(x1, g), grid);
    }
  } else {
    final hw = table.halfWidth, hl = table.halfLength;
    c.drawRect(
      Rect.fromPoints(px(x0, y0), px(x1, y1)),
      Paint()..color = const Color(0xFF7A4A24),
    );
    c.drawRect(
      Rect.fromPoints(pu(-hw, -hl), pu(hw, hl)),
      Paint()..color = const Color(0xFF1F6B52),
    );
    c.drawLine(
      pu(-hw, table.headString),
      pu(hw, table.headString),
      Paint()
        ..color = const Color(0x55FFFFFF)
        ..strokeWidth = 1,
    );
    c.drawCircle(
      pu(table.footSpot.$1, table.footSpot.$2),
      2,
      Paint()..color = const Color(0x88FFFFFF),
    );
    final brass =
        Paint()
          ..color = const Color(0xFFC9A24A)
          ..strokeWidth = 2;
    for (final p in table.pockets) {
      c.drawCircle(
        pu(p.capture.$1, p.capture.$2),
        p.captureRadius * poolUnit * scale,
        Paint()..color = const Color(0xFF0A0A0A),
      );
      c.drawLine(
        pu(p.mouthA.$1, p.mouthA.$2),
        pu(p.throatA.$1, p.throatA.$2),
        brass,
      );
      c.drawLine(
        pu(p.mouthB.$1, p.mouthB.$2),
        pu(p.throatB.$1, p.throatB.$2),
        brass,
      );
      for (final q in [p.mouthA, p.mouthB]) {
        c.drawCircle(
          pu(q.$1, q.$2),
          2.5,
          Paint()..color = const Color(0xFFC9A24A),
        );
      }
    }
  }

  final recording = run.shot.recording;
  final before = [
    if (s.input.place != null)
      PoolBallAt(poolCue, s.input.place!.$1, s.input.place!.$2),
    ...s.balls,
  ];
  final replay = PoolReplay(before, recording);

  // Where the balls started, faint.
  for (final b in before) {
    c.drawCircle(
      pu(b.x, b.y),
      _r * scale,
      Paint()
        ..color = _colour(b.id).withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  // Each path.
  for (final t in recording.tracks) {
    final path = Path();
    for (var i = 0; i < t.frames.length; i++) {
      final f = t.frames[i];
      final o = pu(f.x, f.y);
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    c.drawPath(
      path,
      Paint()
        ..color = _colour(t.ball)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // A dot every 100 ms while it moves.
    final from = t.frames.first.tMs, to = t.frames.last.tMs;
    for (var ms = (from ~/ 100 + 1) * 100; ms < to; ms += 100) {
      final v = replay.at(ms.toDouble()).where((b) => b.id == t.ball);
      if (v.isEmpty) continue;
      c.drawCircle(
        px(v.first.x, v.first.y),
        2.5,
        Paint()..color = _colour(t.ball),
      );
    }
  }

  // A ring at each event: white for balls, amber for cushions and jaws,
  // red for a pocket.
  for (final e in recording.events) {
    final at = replay.at(e.tMs.toDouble());
    PoolBallView? find(int id) {
      for (final v in at) {
        if (v.id == id) return v;
      }
      return null;
    }

    final a = find(e.a);
    if (a == null) continue;
    var centre = px(a.x, a.y);
    Color colour;
    switch (e.kind) {
      case PoolEventKind.ballBall:
        final b = find(e.b);
        if (b != null) centre = (centre + px(b.x, b.y)) / 2;
        colour = Colors.white;
      case PoolEventKind.cushion:
        colour = e.b == 4 ? const Color(0xFFFF8A00) : const Color(0xFFFFD54F);
      case PoolEventKind.pocketed:
        colour = const Color(0xFFFF3B30);
    }
    c.drawCircle(
      centre,
      _r * scale * 1.3,
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  // Where the balls ended.
  for (final b in run.shot.ballsAfter) {
    final o = pu(b.x, b.y);
    c.drawCircle(o, _r * scale, Paint()..color = _colour(b.id));
    if (b.id > 8) {
      c.drawCircle(
        o,
        _r * scale * 0.55,
        Paint()..color = const Color(0xFFF4F1E8),
      );
    }
    c.drawCircle(
      o,
      _r * scale,
      Paint()
        ..color = Colors.white70
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  // The name and the numbers.
  final pb =
      ui.ParagraphBuilder(ui.ParagraphStyle(fontFamily: 'Roboto', fontSize: 15))
        ..pushStyle(
          ui.TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        )
        ..addText('${s.name}${open ? '  (open table, 10 cm grid)' : ''}\n')
        ..pop()
        ..pushStyle(ui.TextStyle(color: const Color(0xFFCFD3DA)))
        ..addText(
          '$numbers\n'
          'events ${recording.events.length}, tracks ${recording.tracks.length}, '
          'keyframes ${recording.tracks.fold<int>(0, (n, t) => n + t.frames.length)}, '
          '${open ? 'not encodable (it runs off a 7-foot table)' : '${poolEncode(recording).length} bytes'}. '
          'Dots every 100 ms; rings: white ball, '
          'yellow rail, orange jaw, red pocket.',
        );
  final para =
      pb.build()..layout(const ui.ParagraphConstraints(width: _width - 24));
  c.drawParagraph(para, const Offset(12, 10));

  final image = await rec.endRecording().toImage(_width.toInt(), height.ceil());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}
