import 'dart:async';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One of Pool's two settings switches, kept per phone as the games' Sound
/// and Vibration switches are.
class PoolSwitch extends Notifier<bool> {
  PoolSwitch(this.key, {required this.byDefault});

  final String key;
  final bool byDefault;

  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getBool(key) ?? byDefault;

  void set(bool value) {
    state = value;
    unawaited(ref.read(sharedPreferencesProvider).setBool(key, value));
  }
}

/// "Show the aim line" (Spec §8.2): on by default. Off, the table draws no
/// paths; the crossed ghost ball and its sentence stay.
final poolAimLineProvider = NotifierProvider<PoolSwitch, bool>(
  () => PoolSwitch('games.pool.aim_line', byDefault: true),
);

/// "Step controls" (Spec §10): off by default; the screen also shows them
/// while a screen reader runs.
final poolStepControlsProvider = NotifierProvider<PoolSwitch, bool>(
  () => PoolSwitch('games.pool.step_controls', byDefault: false),
);

/// The newest shot of each game this phone has shown (Spec §7: on opening,
/// the shots above it are replayed). Per phone, not per account.
abstract final class PoolSeenShots {
  static String key(String sessionId) => 'games.pool.seen.$sessionId';

  /// 0: none.
  static int read(SharedPreferences prefs, String sessionId) =>
      prefs.getInt(key(sessionId)) ?? 0;

  /// Never lowers it.
  static Future<void> note(
    SharedPreferences prefs,
    String sessionId,
    int shotNo,
  ) async {
    if (shotNo <= read(prefs, sessionId)) return;
    await prefs.setInt(key(sessionId), shotNo);
  }
}
