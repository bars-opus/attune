import 'package:attune/features/games/platform/shell/game_art_panel.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fit.dart';
import 'support/game_test_support.dart';

/// The invite, both ends of it: the game's own art over the top, and a
/// panel docked at the foot with who, what, and the buttons, so nothing
/// floats in an empty page on any screen.
void main() {
  setUpAll(loadGameTestFonts);

  Widget invite({String? note, String? message}) => GameInviteScreen(
    definition: truthOrDareGame,
    status: 'Waiting for you',
    heading: 'Ama invited you to play',
    facts: const [
      (icon: Icons.local_fire_department_rounded, label: 'Playful tone'),
      (icon: Icons.schedule_rounded, label: '~15 minutes'),
      (icon: Icons.layers_rounded, label: '10 rounds'),
    ],
    note: note,
    message: message,
    actions: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GamePrimaryButton(label: 'Let’s play!', onTap: () {}),
        const SizedBox(height: 12),
        GameSecondaryButton(label: 'Maybe later', onTap: () {}),
      ],
    ),
  );

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Size surface = phone,
    double textScale = 1,
  }) async {
    useSurface(tester, surface);
    await tester.pumpWidget(
      gameHost(
        screen,
        prefs: await testPrefs(),
        reduceMotion: true,
        textScale: textScale,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the game\'s art, its name, who and what', (tester) async {
    await pump(tester, invite());

    expect(find.byType(GameArtwork), findsOneWidget);
    expect(find.text('Truth or Dare'), findsOneWidget);
    expect(find.text('Ama invited you to play'), findsOneWidget);
    expect(find.text('Waiting for you'), findsOneWidget);
    expect(find.text('Playful tone'), findsOneWidget);
    expect(find.text('~15 minutes'), findsOneWidget);
    expect(find.text('10 rounds'), findsOneWidget);
    expect(find.text('Let’s play!'), findsOneWidget);
    expect(find.text('Maybe later'), findsOneWidget);
  });

  for (final (name, surface) in [('phone', phone), ('tablet', tablet)]) {
    testWidgets('on a $name the art sits down by the panel, not up under the '
        'status bar (owner 2026-12-13)', (tester) async {
      await pump(tester, invite(), surface: surface);
      final art = find.byType(GameArtwork);
      final box = tester.getRect(art);
      final panelTop = tester.getRect(find.byType(GameArtPanel)).top;
      final frame = GameArtFrame(box.size);
      final shift = tester.widget<GameArtwork>(art).sceneShift;
      final subjectBottom =
          box.top +
          frame.focus.dy +
          shift +
          frame.unit * GameInviteScreen.subjectReach;
      expect(shift, greaterThan(0));
      // A little clear of the panel's edge (owner 2026-12-13: "just a
      // little bit higher" than 16).
      expect(
        subjectBottom,
        moreOrLessEquals(
          panelTop - GameInviteScreen.artGapAbovePanel,
          epsilon: 1,
        ),
      );
      expect(GameInviteScreen.artGapAbovePanel, 40);
    });
  }

  testWidgets('a message shows under the heading only when given', (
    tester,
  ) async {
    await pump(tester, invite());
    expect(find.byKey(const ValueKey('game-invite-message')), findsNothing);

    await pump(tester, invite(message: 'One word is hidden in a grid.'));
    final heading = tester.getRect(find.text('Ama invited you to play'));
    final message = tester.getRect(find.text('One word is hidden in a grid.'));
    expect(message.top, greaterThanOrEqualTo(heading.bottom));
  });

  testWidgets('with no gear of its own, the gear opens the game\'s settings', (
    tester,
  ) async {
    await pump(tester, invite());
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(GameSettingsSheet), findsOneWidget);
  });

  testWidgets('a note shows only when given', (tester) async {
    await pump(tester, invite());
    expect(find.byKey(const ValueKey('game-invite-note')), findsNothing);

    await pump(tester, invite(note: 'This tone contains adult content.'));
    expect(find.text('This tone contains adult content.'), findsOneWidget);
  });

  testWidgets('the game\'s name is the page heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, invite());
    expect(
      tester.getSemantics(find.text('Truth or Dare')),
      matchesSemantics(label: 'Truth or Dare', isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('on a tablet the panel sits at the foot and the art fills '
      'the rest: no empty gap above the buttons', (tester) async {
    await pump(tester, invite(), surface: tablet);

    final panel = tester.getRect(
      find.byKey(const ValueKey('game-invite-panel')),
    );
    final art = tester.getRect(find.byType(GameArtwork));
    // Docked at the foot.
    expect(panel.bottom, tablet.height);
    // The art runs down under the panel's rounded top.
    expect(art.top, 0);
    expect(art.bottom, greaterThan(panel.top));
    // The panel is only as tall as what it holds: well under half the page.
    expect(panel.height, lessThan(tablet.height / 2));
    // The words and the buttons sit close together.
    final heading = tester.getRect(find.text('Ama invited you to play'));
    final play = tester.getRect(find.text('Let’s play!'));
    expect(play.top - heading.bottom, lessThan(200));
  });

  for (final (surface, name) in [
    (const Size(320, 568), '320x568'),
    (const Size(360, 640), '360x640'),
  ]) {
    for (final textScale in [1.0, 1.3]) {
      testWidgets('fits $name at text ${textScale}x, with a note', (
        tester,
      ) async {
        await pump(
          tester,
          invite(
            note:
                'This tone contains adult content. Do you want to play at '
                'this level?',
          ),
          surface: surface,
          textScale: textScale,
        );
        expectFits(
          tester,
          surface: surface,
          pinned: [
            find.widgetWithText(GamePrimaryButton, 'Let’s play!'),
            find.widgetWithText(GameSecondaryButton, 'Maybe later'),
          ],
          lead: find.text('Truth or Dare'),
        );
      });
    }
  }
}
