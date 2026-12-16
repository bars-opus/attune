import 'dart:async';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Show where pieces can go" (Decision 13): on by default, kept per phone
/// as the games' Sound and Vibration switches are (GamePrefsNotifier).
/// Off, the board marks no dots or rings; the reasons still appear.
class ChessShowMoves extends Notifier<bool> {
  static const String key = 'games.chess.show_moves';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(key) ?? true;

  void set(bool value) {
    state = value;
    unawaited(ref.read(sharedPreferencesProvider).setBool(key, value));
  }
}

final chessShowMovesProvider = NotifierProvider<ChessShowMoves, bool>(
  ChessShowMoves.new,
);
