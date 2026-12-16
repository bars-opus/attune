import 'dart:io';

import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';

int sq(String name) => chessSquare(name);

const String _afterE4 =
    'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1';
const String _scandinavian =
    'rnbqkbnr/ppp1pppp/8/3p4/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';
const String _foolsMate =
    'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3';

void main() {
  setUpAll(loadGameTestFonts);

  Future<void> shoot(
    WidgetTester tester,
    String name,
    ChessBoard board, {
    Size surface = phone,
  }) async {
    useSurface(tester, surface);
    await tester.pumpWidget(
      gameHost(
        Scaffold(
          backgroundColor: GameTheme.ground,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: board,
            ),
          ),
        ),
        prefs: await testPrefs(),
      ),
    );
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  final skip = !Platform.isMacOS;

  testWidgets('board_start_white.phone', (tester) async {
    await shoot(
      tester,
      'board_start_white.phone',
      ChessBoard(position: ChessPosition.start, viewer: ChessSide.white),
    );
  }, skip: skip);

  testWidgets('board_start_black.phone', (tester) async {
    await shoot(
      tester,
      'board_start_black.phone',
      ChessBoard(position: ChessPosition.start, viewer: ChessSide.black),
    );
  }, skip: skip);

  testWidgets('board_selected.phone', (tester) async {
    await shoot(
      tester,
      'board_selected.phone',
      ChessBoard(
        position: ChessPosition.start,
        viewer: ChessSide.white,
        selected: sq('g1'),
        targets: {sq('f3'), sq('h3')},
      ),
    );
  }, skip: skip);

  testWidgets('board_capture_ring.phone', (tester) async {
    await shoot(
      tester,
      'board_capture_ring.phone',
      ChessBoard(
        position: ChessPosition.fromFen(_scandinavian),
        viewer: ChessSide.white,
        selected: sq('e4'),
        targets: {sq('e5')},
        captures: {sq('d5')},
        lastMove: (from: sq('d7'), to: sq('d5')),
      ),
    );
  }, skip: skip);

  testWidgets('board_check.phone', (tester) async {
    await shoot(
      tester,
      'board_check.phone',
      ChessBoard(
        position: ChessPosition.fromFen(_foolsMate),
        viewer: ChessSide.white,
        checkSquare: sq('e1'),
        lastMove: (from: sq('d8'), to: sq('h4')),
      ),
    );
  }, skip: skip);

  testWidgets('board_last_move.phone', (tester) async {
    await shoot(
      tester,
      'board_last_move.phone',
      ChessBoard(
        position: ChessPosition.fromFen(_afterE4),
        viewer: ChessSide.black,
        lastMove: (from: sq('e2'), to: sq('e4')),
      ),
    );
  }, skip: skip);

  testWidgets('board_moving.phone', (tester) async {
    await shoot(
      tester,
      'board_moving.phone',
      ChessBoard(
        position: ChessPosition.start,
        viewer: ChessSide.white,
        moving: const ChessMovingPiece(
          piece: ChessPiece(ChessSide.white, ChessKind.knight),
          from: 6,
          to: 21,
          t: 0.5,
        ),
      ),
    );
  }, skip: skip);

  testWidgets('board_castling.phone', (tester) async {
    // Black castles on the king's side: the king and the rook cross at once.
    await shoot(
      tester,
      'board_castling.phone',
      ChessBoard(
        position: ChessPosition.fromFen(
          'r3k2r/pppppppp/8/8/8/8/PPPPPPPP/R3K2R b KQkq - 0 1',
        ),
        viewer: ChessSide.white,
        moving: const ChessMovingPiece(
          piece: ChessPiece(ChessSide.black, ChessKind.king),
          from: 60,
          to: 62,
          t: 0.5,
          alongside: (
            piece: ChessPiece(ChessSide.black, ChessKind.rook),
            from: 63,
            to: 61,
          ),
        ),
      ),
    );
  }, skip: skip);

  testWidgets('board_start_white.small', (tester) async {
    await shoot(
      tester,
      'board_start_white.small',
      ChessBoard(position: ChessPosition.start, viewer: ChessSide.white),
      surface: const Size(320, 568),
    );
  }, skip: skip);
}
