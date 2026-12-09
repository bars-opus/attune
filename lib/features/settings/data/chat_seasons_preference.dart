import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kPersonal = 'chat_pattern_personal';
const _kSeasons = 'chat_seasons';

typedef ChatSeasonsChoice = ({bool personal, Set<ChatSeason> seasons});

Set<ChatSeason> get _defaultSeasons => {
  for (final s in ChatSeason.values)
    if (s.onByDefault) s,
};

/// Which day patterns the chat may show (seasonal chat patterns, owner
/// 2026-12-09): your anniversary and milestones, and the seasons you
/// celebrate. Yours, on this phone only, never sent to your partner.
class ChatSeasonsPreferenceNotifier extends StateNotifier<ChatSeasonsChoice> {
  ChatSeasonsPreferenceNotifier(SharedPreferences prefs)
    : _prefs = prefs,
      super(_read(prefs));

  /// In memory only: for harnesses without stored preferences.
  ChatSeasonsPreferenceNotifier.inMemory()
    : _prefs = null,
      super((personal: true, seasons: _defaultSeasons));

  final SharedPreferences? _prefs;

  static ChatSeasonsChoice _read(SharedPreferences prefs) {
    final names = prefs.getStringList(_kSeasons);
    return (
      personal: prefs.getBool(_kPersonal) ?? true,
      seasons:
          names == null
              ? _defaultSeasons
              : {
                for (final s in ChatSeason.values)
                  if (names.contains(s.name)) s,
              },
    );
  }

  Future<void> setPersonal(bool value) async {
    state = (personal: value, seasons: state.seasons);
    await _prefs?.setBool(_kPersonal, value);
  }

  Future<void> setSeason(ChatSeason season, bool on) async {
    final seasons = {...state.seasons};
    on ? seasons.add(season) : seasons.remove(season);
    state = (personal: state.personal, seasons: seasons);
    await _prefs?.setStringList(_kSeasons, [
      for (final s in ChatSeason.values)
        if (seasons.contains(s)) s.name,
    ]);
  }
}

final chatSeasonsPreferenceProvider = StateNotifierProvider<
  ChatSeasonsPreferenceNotifier,
  ChatSeasonsChoice
>((ref) {
  // The same fallback as the Show pattern setting: a look preference
  // never takes down a screen whose test didn't wire preferences.
  try {
    return ChatSeasonsPreferenceNotifier(ref.watch(sharedPreferencesProvider));
  } catch (_) {
    return ChatSeasonsPreferenceNotifier.inMemory();
  }
});
