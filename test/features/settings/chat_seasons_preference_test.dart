import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/settings/data/chat_seasons_preference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(ProviderContainer, SharedPreferences)> _container(
  Map<String, Object> stored,
) async {
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return (container, prefs);
}

void main() {
  test('defaults: personal on, the on-by-default seasons', () async {
    final (c, _) = await _container({});
    final state = c.read(chatSeasonsPreferenceProvider);
    expect(state.personal, isTrue);
    // All seasons on by default (owner 2026-12-10).
    expect(state.seasons, ChatSeason.values.toSet());
  });

  test('choices persist on this phone', () async {
    final (c, prefs) = await _container({});
    final n = c.read(chatSeasonsPreferenceProvider.notifier);
    await n.setPersonal(false);
    await n.setSeason(ChatSeason.valentines, false);
    final state = c.read(chatSeasonsPreferenceProvider);
    expect(state.personal, isFalse);
    final rest = ChatSeason.values.toSet()..remove(ChatSeason.valentines);
    expect(state.seasons, rest);
    expect(prefs.getBool('chat_pattern_personal'), isFalse);
    expect(
      prefs.getStringList('chat_seasons')!.toSet(),
      rest.map((s) => s.name).toSet(),
    );
  });

  test('saved choices are read back; unknown names are ignored', () async {
    final (c, _) = await _container({
      'chat_pattern_personal': false,
      'chat_seasons': ['valentines', 'notASeason'],
    });
    final state = c.read(chatSeasonsPreferenceProvider);
    expect(state.personal, isFalse);
    expect(state.seasons, {ChatSeason.valentines});
  });

  test('an empty saved list means none (not the defaults)', () async {
    final (c, _) = await _container({'chat_seasons': <String>[]});
    expect(c.read(chatSeasonsPreferenceProvider).seasons, isEmpty);
  });

  test('without stored preferences it still works, in memory', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(chatSeasonsPreferenceProvider).personal, isTrue);
    await c
        .read(chatSeasonsPreferenceProvider.notifier)
        .setSeason(ChatSeason.newYear, false);
    expect(
      c.read(chatSeasonsPreferenceProvider).seasons,
      ChatSeason.values.toSet()..remove(ChatSeason.newYear),
    );
  });
}
