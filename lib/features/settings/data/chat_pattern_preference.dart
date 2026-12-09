import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kKey = 'chat_pattern_shown';

/// Whether the chat shows its drawn pattern (owner 2026-12-09): yours, on
/// this phone only, never sent to your partner. Null until you choose, so
/// the default can follow the phone (see [chatPatternShown]).
class ChatPatternPreferenceNotifier extends StateNotifier<bool?> {
  ChatPatternPreferenceNotifier(SharedPreferences prefs)
    : _prefs = prefs,
      super(prefs.getBool(_kKey));

  /// In memory only: for harnesses without stored preferences.
  ChatPatternPreferenceNotifier.inMemory([super.initial]) : _prefs = null;

  final SharedPreferences? _prefs;

  Future<void> setShown(bool value) async {
    state = value;
    await _prefs?.setBool(_kKey, value);
  }
}

final chatPatternPreferenceProvider =
    StateNotifierProvider<ChatPatternPreferenceNotifier, bool?>((ref) {
      // A look preference on a settings row and the chat's background: it
      // must never take down a screen whose test didn't wire preferences
      // (the same fallback as the streak replays setting).
      try {
        return ChatPatternPreferenceNotifier(
          ref.watch(sharedPreferencesProvider),
        );
      } catch (_) {
        return ChatPatternPreferenceNotifier.inMemory();
      }
    });

/// The pattern shows unless you turned it off; never chosen, it starts off
/// when the phone asks for more contrast (Increase Contrast).
bool chatPatternShown(bool? choice, {required bool highContrast}) =>
    choice ?? !highContrast;
