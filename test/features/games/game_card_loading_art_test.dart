// Owner 2026-12-12: a game card in the chat showed a black square with a
// glyph while its session loaded. The message already names its game, so
// the card shows that game's own picture from the first frame; only a card
// that cannot tell yet shows a quiet grey square, with no icon.
import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/shell/game_artwork_tile.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/widgets/game_message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Future<void> _pumpLoading(
  WidgetTester tester, {
  String? label,
  Stream<GameCardState?>? stream,
}) async {
  if (stream == null) {
    // Never emits. Closed only when listened: closing an unlistened
    // controller waits forever for its done event.
    final never = StreamController<GameCardState?>();
    addTearDown(never.close);
    stream = never.stream;
  }
  final source = stream;
  await tester.pumpWidget(
    ProviderScope(
      // A fresh scope each pump: the session's subscription starts over,
      // as it does after its 30 s keep-alive lapses.
      key: UniqueKey(),
      overrides: [
        gameCardProvider.overrideWith((ref, id) => source),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (context, _) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: GameMessageBubble(
                  sessionId: 's1',
                  viewerId: 'me',
                  viewerIsSender: false,
                  fallbackLabel: label,
                  onTap: (_, __, ___) {},
                ),
              ),
            ),
      ),
    ),
  );
  await tester.pump();
}

String? _label(WidgetTester tester) => tester
    .widget<Semantics>(
      find
          .descendant(
            of: find.byType(GameMessageBubble),
            matching: find.byType(Semantics),
          )
          .first,
    )
    .properties
    .label;

void main() {
  setUp(GameMessageBubble.clearLastKnown);

  testWidgets('still loading, the game named on the message shows its own '
      'picture at once', (tester) async {
    await _pumpLoading(tester, label: 'Word Hunt');

    final tile = tester.widget<GameArtworkTile>(find.byType(GameArtworkTile));
    expect(tile.gameType, 'word_hunt');
    expect(find.byKey(const ValueKey('game-card-art-loading')), findsNothing);
  });

  testWidgets('still loading and nothing to go on: a quiet grey square, '
      'never the dark unknown-game tile', (tester) async {
    await _pumpLoading(tester);

    expect(find.byType(GameArtworkTile), findsNothing);
    final waiting = find.byKey(const ValueKey('game-card-art-loading'));
    expect(waiting, findsOneWidget);
    expect(
      find.descendant(of: waiting, matching: find.byType(Icon)),
      findsNothing,
    );
  });

  // Owner 2026-12-12: coming back to a chat must not show a card it already
  // showed as '…' again while its subscription starts over.
  testWidgets('a card seen before shows what it last said while it reloads', (
    tester,
  ) async {
    await _pumpLoading(
      tester,
      stream: Stream.value(
        const GameCardState(
          gameType: 'word_hunt',
          status: 'active',
          currentTurnUserId: 'me',
          winnerUserId: null,
          currentRound: 2,
          totalRounds: 5,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('…'), findsNothing);
    final shown = _label(tester);

    await _pumpLoading(tester);

    expect(find.text('…'), findsNothing);
    expect(_label(tester), shown);
    final tile = tester.widget<GameArtworkTile>(find.byType(GameArtworkTile));
    expect(tile.gameType, 'word_hunt');
  });
}
