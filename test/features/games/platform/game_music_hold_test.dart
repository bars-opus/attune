import 'package:attune/features/games/platform/feel/game_music.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_test_support.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class _CountingPlayer implements GameMusicPlayer {
  int plays = 0;
  int pauses = 0;

  @override
  Future<void> load() async {}

  @override
  Future<void> play() async => plays++;

  @override
  Future<void> pause() async => pauses++;

  @override
  Future<void> setVolume(double value) async {}

  @override
  Future<void> dispose() async {}
}

/// Every game screen is on the games' scaffold, and the scaffold holds the
/// music (owner 2026-12-13): the same track for every game.
void main() {
  const theme = GameTheme(primary: Color(0xFFE5484D));

  testWidgets('a game screen plays the music while it is up, and one '
      'giving way to the next plays on', (tester) async {
    final player = _CountingPlayer();
    final music = GameMusic(createPlayer: () => player);
    addTearDown(music.dispose);
    final prefs = await testPrefs();
    Widget host(Widget home) => gameHost(
      home,
      prefs: prefs,
      overrides: [gameMusicProvider.overrideWithValue(music)],
    );
    Widget screen(String title) => GameScaffold(
      key: ValueKey(title),
      theme: theme,
      title: title,
      body: const SizedBox(),
    );

    await tester.pumpWidget(host(const Scaffold(body: Text('the hub'))));
    await tester.pump(const Duration(seconds: 2));
    expect(player.plays, 0, reason: 'no music outside a game');

    await tester.pumpWidget(host(screen('Round 1')));
    await tester.pump(const Duration(seconds: 2));
    expect(player.plays, 1);

    await tester.pumpWidget(host(screen('Round 2')));
    await tester.pump(const Duration(seconds: 3));
    expect(player.plays, 1);
    expect(player.pauses, 0);

    await tester.pumpWidget(host(const Scaffold(body: Text('the hub'))));
    await tester.pump(const Duration(seconds: 3));
    expect(player.pauses, 1);
  });

  testWidgets('a screen built with no provider scope is a screen with no '
      'music', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
        home: GameScaffold(theme: theme, title: 'Alone', body: SizedBox()),
      ),
    );
    expect(find.text('Alone'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
