import 'dart:async';

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_past_games_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_on_ground.dart';
import '../platform/support/route_recorder.dart';
import 'support/word_hunt_fakes.dart';
import 'support/word_hunt_landing_support.dart';
import '../support/en.dart';

/// The row's date line for a hunt completed at [utc]: the local date and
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
              () => unawaited(showWordHuntPastGames(context, onOpen: onOpen)),
          child: const Text(label),
        ),
      ),
    );
  }
}

/// Past games: the couple's finished hunts, in the game's dark theme.
void main() {
  setUpAll(loadGameTestFonts);

  // Fixed at noon UTC, so each is the same calendar day wherever the test
  // runs.
  final newest = DateTime.utc(2026, 11, 20, 12);
  final middle = DateTime.utc(2026, 11, 12, 12);
  final oldest = DateTime.utc(2026, 10, 3, 12);

  late FakeWordHuntGateway gateway;
  late ControlledLive live;
  late StreamController<void> events;
  late List<String> opened;

  setUp(() {
    gateway = FakeWordHuntGateway(hunt: null);
    gateway.pastHunts.addAll([
      WordHuntPastHunt(sessionId: 'p1', completedAt: newest),
      WordHuntPastHunt(sessionId: 'p2', completedAt: middle),
      WordHuntPastHunt(sessionId: 'p3', completedAt: oldest),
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

  Future<void> pumpOpener(
    WidgetTester tester, {
    ThemeData? theme,
    Size surface = phone,
  }) async {
    useSurface(tester, surface);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: _Opener(opened.add),
        prefs: await testPrefs(),
        overrides: wordHuntLandingOverrides(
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

  testWidgets('lists the finished hunts by date, newest first', (tester) async {
    await pumpOpener(tester);
    await openSheet(tester);

    expect(find.text(WordHuntStrings.pastGames(en)), findsOneWidget);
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
      (relationshipId: wordHuntRelationship, limit: WordHuntTiming.pastHunts),
    ]);
  });

  testWidgets('a row closes the sheet and opens that hunt', (tester) async {
    // From the landing page, as a player meets it.
    gateway.hunt = const WordHuntFacts(
      status: 'completed',
      started: true,
      mine: WordHuntStatus.found,
      partnerStarted: true,
      partner: WordHuntStatus.found,
    );
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'word_hunt'),
        prefs: await testPrefs(),
        overrides: wordHuntLandingOverrides(
          gateway: gateway,
          live: live,
          events: events,
        ),
        routes: wordHuntStandIns(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(WordHuntStrings.pastGames(en)));
    await tester.pumpAndSettle();
    expect(sheet(), findsOneWidget);
    // The finished hunt the server holds, before the older ones.
    expect(find.text(_dateLine(wordHuntObservedAt)), findsOneWidget);

    await tester.tap(find.text(_dateLine(middle)));
    await tester.pumpAndSettle();

    expect(sheet(), findsNothing);
    expect(find.text(wordHuntOpened('p2')), findsOneWidget);
  });

  testWidgets('two taps on rows open one hunt', (tester) async {
    // Checked against the sheet's guard: with `if (_opening) return;` taken
    // out, the second call opens a second hunt.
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
    final later = DateTime.utc(2026, 11, 26, 12);
    expect(find.text(_dateLine(later)), findsNothing);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(sheet(), findsNothing);
    gateway.pastHunts.insert(
      0,
      WordHuntPastHunt(sessionId: 'p0', completedAt: later),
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
    gateway.pastHunts.clear();
    await pumpOpener(tester);
    await openSheet(tester);

    expect(find.text(WordHuntStrings.pastGamesEmpty(en)), findsOneWidget);
    expect(
      find.descendant(of: sheet(), matching: find.byType(InkWell)),
      findsNothing,
    );
    // The control: the sheet is open and read.
    expect(find.text(WordHuntStrings.pastGames(en)), findsOneWidget);
    expect(gateway.pastReads, hasLength(1));
  });

  testWidgets('a read that fails says so, and Try again reads', (tester) async {
    gateway.pastReadsFail = true;
    await pumpOpener(tester);
    await openSheet(tester);

    expect(find.text(WordHuntStrings.pastGamesFailed(en)), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);
    expect(find.text(_dateLine(newest)), findsNothing);
    expect(gateway.pastReads, hasLength(1));

    gateway.pastReadsFail = false;
    await tester.tap(find.text(GameStrings.tryAgain));
    await tester.pumpAndSettle();

    expect(gateway.pastReads, hasLength(2));
    expect(find.text(WordHuntStrings.pastGamesFailed(en)), findsNothing);
    expect(find.text(_dateLine(newest)), findsOneWidget);
  });

  testWidgets('the sheet is readable in a light app', (tester) async {
    // Review Focus 13.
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
      Theme.of(tester.element(find.text(WordHuntStrings.pastGames(en)))).brightness,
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
      containsAll([WordHuntStrings.pastGames(en), _dateLine(newest)]),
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

    final label = WordHuntStrings.pastHuntLabel(en, _dateLine(middle));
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
  // At 320 wide every date wraps; on a phone the longest one does, where
  // the plain space used to leave "PM" alone on the second line.
  for (final surface in {'320 wide': const Size(320, 568), 'a phone': phone}
      .entries) {
    testWidgets('a past hunt\'s time never splits before AM or PM, '
        '${surface.key}', (tester) async {
      await pumpOpener(tester, surface: surface.value);
      await openSheet(tester);

      final dates = [newest, middle, oldest];
      expect(dates, isNotEmpty);
      var wrapped = 0;
      for (final date in dates) {
        final time = MyDateFormat.toTime(date.toLocal());
        expect(time, contains(' '), reason: 'control: the plain time has one');
        final shown = tester.widget<Text>(find.text(_dateLine(date))).data!;
        expect(shown, endsWith(time.replaceAll(' ', '\u00A0')));
        expect(shown, isNot(contains(time)));

        // The time stays whole on one line of the date: "12:00" and its
        // AM or PM are laid out on the same line.
        final line = tester.renderObject<RenderParagraph>(
          find.text(_dateLine(date)),
        );
        final all = line.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: shown.length),
        );
        if (all.map((box) => box.top.round()).toSet().length > 1) wrapped++;
        final boxes = line.getBoxesForSelection(
          TextSelection(
            baseOffset: shown.length - time.length,
            extentOffset: shown.length,
          ),
        );
        expect(boxes, isNotEmpty);
        expect(boxes.map((box) => box.top.round()).toSet(), hasLength(1));
      }
      expect(wrapped, greaterThan(0), reason: 'control: a date does wrap');
    });
  }
}
