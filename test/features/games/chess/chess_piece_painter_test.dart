import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_piece_painter.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The twelve pieces, drawn in code: each paints inside its box, each is its
/// own picture, and each keeps an outline on the square colour it is most
/// like.

final _pieces = [
  for (final side in ChessSide.values)
    for (final kind in ChessKind.values) ChessPiece(side, kind),
];

/// [piece] painted in a [size] box set [margin] into a canvas, over
/// [ground] (transparent by default), as RGBA bytes.
Future<(Uint8List, int)> _raster(
  ChessPiece piece,
  double size, {
  Color? ground,
  double margin = 8,
}) async {
  final whole = (size + 2 * margin).ceil();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final box = Rect.fromLTWH(margin, margin, size, size);
  if (ground != null) canvas.drawRect(box, Paint()..color = ground);
  paintChessPiece(canvas, box, piece);
  final image = await recorder.endRecording().toImage(whole, whole);
  final data = await image.toByteData();
  image.dispose();
  return (data!.buffer.asUint8List(), whole);
}

bool _has(Uint8List bytes, Color colour) {
  final r = (colour.r * 255).round();
  final g = (colour.g * 255).round();
  final b = (colour.b * 255).round();
  for (var i = 0; i < bytes.length; i += 4) {
    if ((bytes[i] - r).abs() < 4 &&
        (bytes[i + 1] - g).abs() < 4 &&
        (bytes[i + 2] - b).abs() < 4 &&
        bytes[i + 3] > 250) {
      return true;
    }
  }
  return false;
}

void main() {
  testWidgets('every piece paints something inside its box, and nothing '
      'outside it', (tester) async {
    await tester.runAsync(() async {
      for (final piece in _pieces) {
        for (final size in [34.0, 64.0]) {
          final (bytes, whole) = await _raster(piece, size);
          var inside = false;
          for (var y = 0; y < whole; y++) {
            for (var x = 0; x < whole; x++) {
              final alpha = bytes[(y * whole + x) * 4 + 3];
              final within = x >= 8 && y >= 8 && x < 8 + size && y < 8 + size;
              if (within && alpha > 0) inside = true;
              if (!within) {
                expect(alpha, 0, reason: '$piece at $size: ($x, $y)');
              }
            }
          }
          expect(inside, isTrue, reason: '$piece at $size');
        }
      }
    });
  });

  testWidgets('the twelve pieces are twelve different pictures', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final seen = <String>{};
      for (final piece in _pieces) {
        final (bytes, _) = await _raster(piece, 64);
        seen.add(String.fromCharCodes(bytes));
      }
      expect(seen, hasLength(12));
    });
  });

  testWidgets('a white piece on a light square and a black piece on a dark '
      'square both keep an outline', (tester) async {
    await tester.runAsync(() async {
      final (white, _) = await _raster(
        const ChessPiece(ChessSide.white, ChessKind.pawn),
        64,
        ground: ChessColors.light,
      );
      expect(_has(white, GameTheme.tileInk), isTrue);
      final (black, _) = await _raster(
        const ChessPiece(ChessSide.black, ChessKind.pawn),
        64,
        ground: ChessColors.dark,
      );
      expect(_has(black, GameTheme.tile), isTrue);
    });
  });

  testWidgets('a piece mark is the size it is given and says nothing', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: ChessPieceMark(
            piece: ChessPiece(ChessSide.black, ChessKind.knight),
            size: 40,
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(ChessPieceMark)), const Size.square(40));
    expect(tester.getSemantics(find.byType(ChessPieceMark)).label, isEmpty);
    handle.dispose();
  });
}
