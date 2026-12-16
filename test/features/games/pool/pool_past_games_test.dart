import 'dart:async';

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/presentation/pool_calls.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_past_games_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/quietly.dart';
import '../platform/support/route_recorder.dart';
import 'support/pool_fakes.dart';
import '../support/en.dart';

String _dateLine(DateTime utc) {
  final local = utc.toLocal();
  return MyDateFormat.join([
    MyDateFormat.toDate(local),
    MyDateFormat.toTime(local).replaceAll(' ', ' '),
  ]).replaceFirst(' - ', ' -⁠ ');
}

class _Opener extends StatelessWidget {
  const _Opener(this.onOpen);

  static const String label = 'open Past games';

  final void Function(String sessionId) onOpen;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed:
              () => unawaited(showPoolPastGames(context, onOpen: onOpen)),
          child: const Text(label),
        ),
      ),
    );
  }
}

/// Past games: the couple's finished games of Pool, in its dark theme.
void main() {
  setUpAll(loadGameTestFonts);

  final newest = DateTime(2026, 12, 14, 12).toUtc();
  final middle = DateTime(2026, 12, 10, 12).toUtc();
  final oldest = DateTime(2026, 11, 3, 12).toUtc();

  late FakePoolReferee referee;
  late List<String> opened;
  late List<PoolPastGame> past;
  late int reads;
  Completer<void>? holdRead;
  Object? failRead;

  setUp(() {
    referee = FakePoolReferee();
    opened = [];
    reads = 0;
    holdRead = null;
    failRead = null;
    past = [
      PoolPastGame(
        sessionId: 'p1',
        completedAt: newest,
        winnerId: poolMe,
        reason: 'eight_ball',
      ),
      PoolPastGame(
        sessionId: 'p2',
        completedAt: middle,
        winnerId: poolPartner,
        reason: 'resignation',
      ),
      PoolPastGame(sessionId: 'p3', completedAt: oldest, reason: 'shot_limit'),
    ];
  });

  Future<void> pumpOpener(WidgetTester tester) async {
    useSurface(tester, phone);
    final prefs = await testPrefs();
    await tester.pumpWidget(
      gameRouterHost(
        reduceMotion: true,
        home: _Opener(opened.add),
        prefs: prefs,
        overrides: [
          ...poolOverrides(referee: referee, prefs: prefs),
          poolPastGamesReaderProvider.overrideWithValue((
            relationshipId, {
            int limit = PoolTiming.pastGames,
          }) async {
            reads++;
            final hold = holdRead;
            if (hold != null) await hold.future;
            final fail = failRead;
            if (fail != null) throw fail;
            return past.take(limit).toList();
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text(_Opener.label));
    await tester.pumpAndSettle();
  }

  testWidgets('lists the finished games by date, newest first, each with how '
      'it ended', (tester) async {
    await pumpOpener(tester);
    await open(tester);

    expect(find.text(PoolStrings.pastGames(en)), findsOneWidget);
    final dates = [_dateLine(newest), _dateLine(middle), _dateLine(oldest)];
    final ys = [for (final d in dates) tester.getTopLeft(find.text(d)).dy];
    expect(ys[0], lessThan(ys[1]));
    expect(ys[1], lessThan(ys[2]));
    expect(
      find.text(
        PoolStrings.pastGameLine(en, 
          youWon: true,
          reason: 'eight_ball',
          name: 'Ama',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        PoolStrings.pastGameLine(en, 
          youWon: false,
          reason: 'resignation',
          name: 'Ama',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        PoolStrings.pastGameLine(en, 
          youWon: null,
          reason: 'shot_limit',
          name: 'Ama',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a row closes the sheet and opens that game; two taps open one', (
    tester,
  ) async {
    await pumpOpener(tester);
    await open(tester);

    final row = find.text(_dateLine(middle));
    await tester.tap(row);
    await tester.tap(row, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(opened, ['p2']);
    expect(find.text(PoolStrings.pastGames(en)), findsNothing);
    expect(find.text(_Opener.label), findsOneWidget);
  });

  testWidgets('opened again, it reads again', (tester) async {
    await pumpOpener(tester);
    await open(tester);
    expect(reads, 1);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await open(tester);
    expect(reads, 2);
  });

  testWidgets('while it reads, the sheet waits', (tester) async {
    holdRead = Completer<void>();
    await pumpOpener(tester);
    await tester.tap(find.text(_Opener.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GameWaitingMark), findsOneWidget);
    holdRead!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(GameWaitingMark), findsNothing);
    expect(find.text(_dateLine(newest)), findsOneWidget);
  });

  testWidgets('nothing finished yet says so', (tester) async {
    past = [];
    await pumpOpener(tester);
    await open(tester);
    expect(find.text(PoolStrings.pastGamesEmpty(en)), findsOneWidget);
  });

  testWidgets('a read that fails says so, and Try again reads', (tester) async {
    failRead = Exception('offline');
    await pumpOpener(tester);
    await quietly(() => open(tester));
    expect(find.text(PoolStrings.pastGamesFailed(en)), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);

    failRead = null;
    await tester.tap(find.text(GameStrings.tryAgain));
    await tester.pumpAndSettle();
    expect(find.text(_dateLine(newest)), findsOneWidget);
  });

  testWidgets('each row is one control for a screen reader, named by its '
      'date and how it ended', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpOpener(tester);
    await open(tester);
    final line = PoolStrings.pastGameLine(en, 
      youWon: true,
      reason: 'eight_ball',
      name: 'Ama',
    );
    expect(
      find.bySemanticsLabel(PoolStrings.pastGameLabel(en, _dateLine(newest), line)),
      findsOneWidget,
    );
    expect(
      tester
          .getSize(
            find.ancestor(
              of: find.text(_dateLine(newest)),
              matching: find.byType(InkWell),
            ),
          )
          .height,
      greaterThanOrEqualTo(48),
    );
    handle.dispose();
  });

  testWidgets('the sheet fits 320×568', (tester) async {
    useSurface(tester, const Size(320, 568));
    final prefs = await testPrefs();
    await tester.pumpWidget(
      gameRouterHost(
        reduceMotion: true,
        home: _Opener(opened.add),
        prefs: prefs,
        overrides: [
          ...poolOverrides(referee: referee, prefs: prefs),
          poolPastGamesReaderProvider.overrideWithValue(
            (relationshipId, {int limit = PoolTiming.pastGames}) async => past,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await open(tester);
    expect(tester.takeException(), isNull);
    expect(
      ProviderScope.containerOf(
        tester.element(find.text(PoolStrings.pastGames(en))),
      ),
      isNotNull,
    );
  });
}
