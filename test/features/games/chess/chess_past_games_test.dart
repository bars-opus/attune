import 'dart:async';

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_past_games_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_on_ground.dart';
import '../platform/support/route_recorder.dart';
import 'support/chess_fakes.dart';
import 'support/chess_landing_support.dart';
import '../support/en.dart';

/// The row's date line for a game completed at [utc]: the local date and
/// time, as the sheet shows them -- the time's space non-breaking, so
/// "02:30 PM" never splits.
String _dateLine(DateTime utc) {
  final local = utc.toLocal();
  // The year, the dash and the time held together (Task 21).
  return MyDateFormat.join([
    MyDateFormat.toDate(local),
    MyDateFormat.toTime(local).replaceAll(' ', '\u00A0'),
  ]).replaceFirst(' - ', '\u00A0-\u2060\u00A0');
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
              () => unawaited(showChessPastGames(context, onOpen: onOpen)),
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

  /// A finished game held by the fake, completed at [utc].
  ChessFacts finished(
    String id,
    DateTime utc, {
    String? winner = chessMe,
    String reason = 'checkmate',
  }) => ChessFacts(
    sessionId: id,
    status: 'completed',
    currentTurn: null,
    result: winner == null ? 'draw' : (winner == chessMe ? '1-0' : '0-1'),
    reason: reason,
    winner: winner,
    completedAt: utc.difference(chessEpoch),
  );

  late FakeChessGateway gateway;
  late ControlledLive live;
  late StreamController<void> events;
  late List<String> opened;

  setUp(() {
    gateway = FakeChessGateway(game: null);
    gateway.game = finished('p3', oldest);
    gateway.game = finished('p2', middle);
    gateway.game = finished('p1', newest);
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
        overrides: chessLandingOverrides(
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

    expect(find.text(ChessStrings.pastGames(en)), findsOneWidget);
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
      (relationshipId: chessRelationship, limit: ChessTiming.pastGames),
    ]);
  });

  testWidgets('a row closes the sheet and opens that game', (tester) async {
    // From the landing page, as a player meets it.
    gateway.game = finished(
      's1',
      chessEpoch.add(const Duration(minutes: -10)),
      winner: chessPartner,
    );
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'chess'),
        prefs: await testPrefs(),
        overrides: chessLandingOverrides(
          gateway: gateway,
          live: live,
          events: events,
        ),
        routes: chessStandIns(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(ChessStrings.pastGames(en)));
    await tester.pumpAndSettle();
    expect(sheet(), findsOneWidget);
    // The finished game the server holds, before the older ones.
    final held = chessEpoch.add(const Duration(minutes: -10));
    expect(find.text(_dateLine(held)), findsOneWidget);

    await tester.tap(find.text(_dateLine(middle)));
    await tester.pumpAndSettle();

    expect(sheet(), findsNothing);
    expect(find.text(chessOpened('p2')), findsOneWidget);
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
    gateway.game = finished('p0', later);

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
    gateway.games.clear();
    await pumpOpener(tester);
    await openSheet(tester);

    expect(find.text(ChessStrings.pastGamesEmpty(en)), findsOneWidget);
    expect(
      find.descendant(of: sheet(), matching: find.byType(InkWell)),
      findsNothing,
    );
    // The control: the sheet is open and read.
    expect(find.text(ChessStrings.pastGames(en)), findsOneWidget);
    expect(gateway.pastReads, hasLength(1));
  });

  testWidgets('a read that fails says so, and Try again reads', (tester) async {
    gateway.pastReadsFail = true;
    await pumpOpener(tester);
    await openSheet(tester);

    expect(find.text(ChessStrings.pastGamesFailed(en)), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);
    expect(find.text(_dateLine(newest)), findsNothing);
    expect(gateway.pastReads, hasLength(1));

    gateway.pastReadsFail = false;
    await tester.tap(find.text(GameStrings.tryAgain));
    await tester.pumpAndSettle();

    expect(gateway.pastReads, hasLength(2));
    expect(find.text(ChessStrings.pastGamesFailed(en)), findsNothing);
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
      Theme.of(tester.element(find.text(ChessStrings.pastGames(en)))).brightness,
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
      containsAll([ChessStrings.pastGames(en), _dateLine(newest)]),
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

    final label = ChessStrings.pastGameLabel(en, 
      _dateLine(middle),
      'You won by checkmate',
    );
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

  group('each row says how the game ended', () {
    for (final (name, winner, reason, partnerName, line) in [
      ('my mate', chessMe, 'checkmate', 'Ama', 'You won by checkmate'),
      ('their mate', chessPartner, 'checkmate', 'Ama', 'Ama won by checkmate'),
      (
        'their mate, unnamed',
        chessPartner,
        'checkmate',
        null,
        'Your partner won by checkmate',
      ),
      ('I resigned', chessPartner, 'resignation', 'Ama', 'You resigned'),
      ('they resigned', chessMe, 'resignation', 'Ama', 'Ama resigned'),
      ('a draw', null, 'agreement', 'Ama', 'A draw you agreed'),
      ('a stalemate', null, 'stalemate', 'Ama', 'A draw by stalemate'),
    ]) {
      testWidgets(name, (tester) async {
        gateway.games.clear();
        gateway.game = finished('p1', newest, winner: winner, reason: reason);
        useSurface(tester, phone);
        await tester.pumpWidget(
          gameRouterHost(
            // The landing page's scene stands still, so pumpAndSettle settles.
            reduceMotion: true,
            home: _Opener(opened.add),
            prefs: await testPrefs(),
            overrides: chessLandingOverrides(
              gateway: gateway,
              live: live,
              events: events,
              partnerName: partnerName,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await openSheet(tester);

        expect(find.text(_dateLine(newest)), findsOneWidget);
        expect(find.text(line), findsOneWidget);
      });
    }

    test('pastGameLine, every sentence', () {
      expect(
        ChessStrings.pastGameLine(en, youWon: true, resigned: false, name: 'Ama'),
        'You won by checkmate',
      );
      expect(
        ChessStrings.pastGameLine(en, youWon: false, resigned: false, name: 'Ama'),
        'Ama won by checkmate',
      );
      expect(
        ChessStrings.pastGameLine(en, youWon: false, resigned: true, name: 'Ama'),
        'You resigned',
      );
      expect(
        ChessStrings.pastGameLine(en, youWon: true, resigned: true, name: 'Ama'),
        'Ama resigned',
      );
      expect(
        ChessStrings.pastGameLine(en, youWon: null, resigned: false, name: 'Ama'),
        'A draw',
      );
      // Each draw says how it ended (final review M8).
      for (final (reason, line) in [
        (ChessEndReason.stalemate, 'A draw by stalemate'),
        (ChessEndReason.agreement, 'A draw you agreed'),
        (
          ChessEndReason.repetition,
          'A draw when a position came up three times',
        ),
        (
          ChessEndReason.seventyFiveMoves,
          'A draw after 75 moves each with no capture or pawn move',
        ),
        (
          ChessEndReason.insufficientMaterial,
          'A draw with too few pieces left to win',
        ),
      ]) {
        expect(
          ChessStrings.pastGameLine(en, 
            youWon: null,
            resigned: false,
            name: 'Ama',
            reason: reason,
          ),
          line,
        );
      }
    });
  });
}
