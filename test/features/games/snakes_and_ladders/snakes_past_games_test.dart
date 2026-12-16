import 'dart:async';

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_past_games_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_on_ground.dart';
import '../platform/support/route_recorder.dart';
import 'support/snakes_fakes.dart';
import 'support/snakes_landing_support.dart';
import '../support/en.dart';

/// The row's date line for a game completed at [utc]: the local date and
/// time, as the sheet shows them -- the time's space non-breaking, so
/// "02:30 PM" never splits.
String _dateLine(DateTime utc) {
  final local = utc.toLocal();
  return MyDateFormat.join([
    MyDateFormat.toDate(local),
    MyDateFormat.toTime(local).replaceAll(' ', '\u00A0'),
  ]);
}

/// Opens the sheet from a plain page.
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
              () => unawaited(showSnakesPastGames(context, onOpen: onOpen)),
          child: const Text(label),
        ),
      ),
    );
  }
}

/// Past games: the couple's finished games, in the game's dark theme.
void main() {
  setUpAll(loadGameTestFonts);

  // Local noon, held as UTC as the server sends it: each is that calendar
  // day wherever the test runs.
  final newest = DateTime(2026, 11, 20, 12).toUtc();
  final middle = DateTime(2026, 11, 12, 12).toUtc();
  final oldest = DateTime(2026, 10, 3, 12).toUtc();

  late FakeSnakesGateway gateway;
  late ControlledLive live;
  late StreamController<void> events;
  late List<String> opened;

  setUp(() {
    gateway = FakeSnakesGateway(game: null);
    gateway.pastGames.addAll([
      SnakesPastGame(sessionId: 'p1', completedAt: newest),
      SnakesPastGame(sessionId: 'p2', completedAt: middle),
      SnakesPastGame(sessionId: 'p3', completedAt: oldest),
    ]);
    live = ControlledLive();
    events = StreamController<void>.broadcast();
    opened = [];
  });
  tearDown(() async {
    gateway.verifyAllUsed();
    await live.close();
    await events.close();
  });

  Future<void> pumpOpener(WidgetTester tester, {ThemeData? theme}) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: _Opener(opened.add),
        prefs: await testPrefs(),
        overrides: snakesLandingOverrides(
          gateway: gateway,
          live: live,
          events: events,
        ),
        theme: theme,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.text(_Opener.label));
    await tester.pumpAndSettle();
  }

  Finder sheet() => find.byType(BottomSheet);

  Finder row(DateTime utc) => find.ancestor(
    of: find.text(_dateLine(utc)),
    matching: find.byType(InkWell),
  );

  testWidgets('lists the finished games by date, newest first', (tester) async {
    await pumpOpener(tester);
    await openSheet(tester);

    expect(find.text(SnakesStrings.pastGames(en)), findsOneWidget);
    final lines = [
      for (final date in [newest, middle, oldest]) _dateLine(date),
    ];
    expect(lines, isNotEmpty);
    final tops = <double>[];
    for (final line in lines) {
      expect(find.text(line), findsOneWidget, reason: line);
      tops.add(tester.getTopLeft(find.text(line)).dy);
    }
    expect(tops, orderedEquals([...tops]..sort()));
    expect(tops.toSet(), hasLength(3));
    // The time keeps to one line: its space is non-breaking.
    for (final date in [newest, middle, oldest]) {
      final time = MyDateFormat.toTime(date.toLocal());
      expect(time, contains(' '), reason: 'control: the plain time has one');
      final shown = tester.widget<Text>(find.text(_dateLine(date))).data!;
      expect(shown, endsWith(time.replaceAll(' ', '\u00A0')));
      expect(shown, isNot(contains(time)));
    }
    // Each row is at least 56 px high, with a chevron.
    for (final date in [newest, middle, oldest]) {
      expect(tester.getSize(row(date)).height, greaterThanOrEqualTo(56));
      expect(
        find.descendant(
          of: row(date),
          matching: find.byIcon(Icons.chevron_right_rounded),
        ),
        findsOneWidget,
      );
    }
    expect(gateway.pastReads, [
      (relationshipId: snakesRelationship, limit: SnakesTiming.pastGames),
    ]);
  });

  testWidgets('a row closes the sheet and opens that game', (tester) async {
    // From the landing page, as a player meets it.
    gateway.game = const SnakesFacts(
      status: 'completed',
      positionA: 100,
      currentTurn: null,
      winner: snakesPartner,
      completedAt: Duration(minutes: -10),
    );
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'snakes_and_ladders'),
        prefs: await testPrefs(),
        overrides: snakesLandingOverrides(
          gateway: gateway,
          live: live,
          events: events,
        ),
        routes: snakesStandIns(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(SnakesStrings.pastGames(en)));
    await tester.pumpAndSettle();
    expect(sheet(), findsOneWidget);
    // The finished game the server holds, before the older ones.
    final held = snakesEpoch.add(const Duration(minutes: -10));
    expect(find.text(_dateLine(held)), findsOneWidget);

    await tester.tap(find.text(_dateLine(middle)));
    await tester.pumpAndSettle();

    expect(sheet(), findsNothing);
    expect(find.text(snakesOpened('p2')), findsOneWidget);
  });

  testWidgets('two taps on rows open one game', (tester) async {
    // Checked against the sheet's guard: with `if (_opening) return;` taken
    // out, the second call opens a second game.
    await pumpOpener(tester);
    await openSheet(tester);

    final onTap = tester.widget<InkWell>(row(newest)).onTap!;
    onTap();
    onTap();
    await tester.pumpAndSettle();

    expect(opened, ['p1']);
    expect(sheet(), findsNothing);
    // The page under it is still there.
    expect(find.text(_Opener.label), findsOneWidget);

    // The control: opened again, the sheet's rows open again.
    await openSheet(tester);
    await tester.tap(find.text(_dateLine(oldest)));
    await tester.pumpAndSettle();
    expect(opened, ['p1', 'p3']);
  });

  testWidgets('opened a second time in the same app run, it reads again', (
    tester,
  ) async {
    // Review Focus 1.
    await pumpOpener(tester);
    await openSheet(tester);
    expect(gateway.pastReads, hasLength(1));
    final later = DateTime(2026, 11, 26, 12).toUtc();
    expect(find.text(_dateLine(later)), findsNothing);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(sheet(), findsNothing);
    gateway.pastGames.insert(
      0,
      SnakesPastGame(sessionId: 'p0', completedAt: later),
    );

    await openSheet(tester);
    expect(gateway.pastReads, hasLength(2));
    expect(find.text(_dateLine(later)), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(_dateLine(later))).dy,
      lessThan(tester.getTopLeft(find.text(_dateLine(newest))).dy),
    );
  });

  testWidgets('while it reads, the sheet waits', (tester) async {
    await pumpOpener(tester);
    await tester.tap(find.text(_Opener.label));
    // The sheet's first frame: the read has only just been asked for.
    await tester.pump();
    expect(find.byType(GameWaitingMark), findsOneWidget);
    expect(find.text(_dateLine(newest)), findsNothing);

    await tester.pumpAndSettle();
    // The control: read, the rows replace the mark.
    expect(find.byType(GameWaitingMark), findsNothing);
    expect(find.text(_dateLine(newest)), findsOneWidget);
  });

  testWidgets('nothing finished yet says so', (tester) async {
    gateway.pastGames.clear();
    await pumpOpener(tester);
    await openSheet(tester);

    expect(find.text(SnakesStrings.pastGamesEmpty(en)), findsOneWidget);
    expect(
      find.descendant(of: sheet(), matching: find.byType(InkWell)),
      findsNothing,
    );
    // The control: the sheet is open and read.
    expect(find.text(SnakesStrings.pastGames(en)), findsOneWidget);
    expect(gateway.pastReads, hasLength(1));
  });

  testWidgets('a read that fails says so, and Try again reads', (tester) async {
    gateway.pastReadsFail = true;
    await pumpOpener(tester);
    await openSheet(tester);

    expect(find.text(SnakesStrings.pastGamesFailed(en)), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);
    expect(find.text(_dateLine(newest)), findsNothing);
    expect(gateway.pastReads, hasLength(1));

    gateway.pastReadsFail = false;
    await tester.tap(find.text(GameStrings.tryAgain));
    await tester.pumpAndSettle();

    expect(gateway.pastReads, hasLength(2));
    expect(find.text(SnakesStrings.pastGamesFailed(en)), findsNothing);
    expect(find.text(_dateLine(newest)), findsOneWidget);
  });

  testWidgets('the sheet is readable in a light app', (tester) async {
    // Review Focus 18.
    final light = fitThemes['app light theme'];
    expect(light, isNotNull);
    await pumpOpener(tester, theme: light);
    await openSheet(tester);

    expect(
      Theme.of(tester.element(find.text(_Opener.label))).brightness,
      Brightness.light,
      reason: 'the control: the app is light where the sheet was opened',
    );
    expect(
      Theme.of(tester.element(find.text(SnakesStrings.pastGames(en)))).brightness,
      Brightness.dark,
    );
    final surface =
        tester
            .widgetList<Material>(
              find.descendant(of: sheet(), matching: find.byType(Material)),
            )
            .firstWhere(
              (material) => material.type != MaterialType.transparency,
            )
            .color!;
    expect(surface, GameTheme.ground);

    final ink = inkOnGround(tester, of: sheet());
    expect(
      ink.map((piece) => piece.text),
      containsAll([SnakesStrings.pastGames(en), _dateLine(newest)]),
    );
    expect(
      ink.where((piece) => piece.contrast < 4.5).map((piece) => piece.text),
      isEmpty,
    );
  });

  testWidgets('each row is one control for a screen reader, and can be '
      'activated', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpOpener(tester);
    await openSheet(tester);

    final label = SnakesStrings.pastGameLabel(en, _dateLine(middle));
    final node = tester.getSemantics(find.bySemanticsLabel(label));
    expect(
      node,
      matchesSemantics(label: label, isButton: true, hasTapAction: true),
    );
    // One node: the date line and the chevron are not read on their own.
    expect(find.bySemanticsLabel(_dateLine(middle)), findsNothing);

    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.tap,
        viewId: tester.view.viewId,
        nodeId: node.id,
      ),
    );
    await tester.pumpAndSettle();

    expect(opened, ['p2']);
    expect(sheet(), findsNothing);
    handle.dispose();
  });
}
