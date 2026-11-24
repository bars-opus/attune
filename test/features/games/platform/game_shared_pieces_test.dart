import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_answer_field.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/controlled_live.dart';
import 'support/fit.dart';
import 'support/game_test_support.dart';
import 'support/ink_where_it_sits.dart';
import 'support/shell_screen.dart';

/// The pieces the games' screens share: the message block, the failure
/// line and the working ring, the waiting mark, the answer field, the dark
/// theme for what a screen opens, the tutorial replay; and the test support
/// that judges them.
void main() {
  setUpAll(loadGameTestFonts);

  const theme = GameTheme(primary: GameColors.thirtySixQuestions);

  /// [child] in a plain light app, reduced motion unless asked otherwise.
  Future<void> pumpPiece(
    WidgetTester tester,
    Widget child, {
    bool reduceMotion = true,
    ThemeData? appTheme,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        Scaffold(body: Center(child: child)),
        prefs: await testPrefs(),
        reduceMotion: reduceMotion,
        theme: appTheme,
      ),
    );
  }

  testWidgets('the waiting mark holds still under reduce motion', (
    tester,
  ) async {
    await pumpPiece(tester, const GameWaitingMark());
    await tester.pump();
    final mark = find.byType(GameWaitingMark);
    expect(
      find.descendant(of: mark, matching: find.byType(Icon)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: mark, matching: find.byType(CustomPaint)),
      findsNothing,
    );
    expect(tester.binding.transientCallbackCount, 0);
    expect(
      tester
          .widget<Icon>(find.descendant(of: mark, matching: find.byType(Icon)))
          .color,
      GameTheme.onGround,
    );

    // The control: with motion, the three dots breathe.
    await pumpPiece(tester, const GameWaitingMark(), reduceMotion: false);
    await tester.pump();
    expect(
      find.descendant(of: mark, matching: find.byType(CustomPaint)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: mark, matching: find.byType(Icon)),
      findsNothing,
    );
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    // Gone before the test ends, so the loop stops with it.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a message is white on the ground, with and without its line', (
    tester,
  ) async {
    Future<void> judge(String? message, {bool withMark = false}) async {
      await pumpPiece(
        tester,
        ColoredBox(
          color: GameTheme.ground,
          child: GameMessage(
            icon: Icons.send_rounded,
            title: 'Invitation sent',
            message: message,
            below: withMark ? const GameWaitingMark() : null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Invitation sent'), findsOneWidget);
      if (message == null) {
        expect(find.text('The game starts when they join.'), findsNothing);
      } else {
        expect(find.text(message), findsOneWidget);
      }
      final words = find.descendant(
        of: find.byType(GameMessage),
        matching: find.byType(RichText),
      );
      expect(words, findsWidgets);
      for (final rich in tester.widgetList<RichText>(words)) {
        expect(
          rich.text.style?.color,
          GameTheme.onGround,
          reason: rich.text.toPlainText(),
        );
      }
      // The icon's disc is the raised dark, never the app's colour.
      final disc = tester.widget<Container>(
        find.ancestor(
          of: find.byIcon(Icons.send_rounded),
          matching: find.byType(Container),
        ),
      );
      expect((disc.decoration! as BoxDecoration).color, GameTheme.raised);

      // What goes below sits under the last line of words, 28 down.
      final mark = find.descendant(
        of: find.byType(GameMessage),
        matching: find.byType(GameWaitingMark),
      );
      if (!withMark) {
        expect(mark, findsNothing);
        return;
      }
      expect(mark, findsOneWidget);
      final lastLine = tester.getRect(find.text(message ?? 'Invitation sent'));
      expect(tester.getRect(mark).top, moreOrLessEquals(lastLine.bottom + 28));
    }

    await judge('The game starts when they join.');
    await judge(null);
    // With a waiting mark below, under a line and under the title alone.
    await judge('The game starts when they join.', withMark: true);
    await judge(null, withMark: true);
  });

  testWidgets('a failure is announced when it appears', (tester) async {
    final handle = tester.ensureSemantics();
    final failed = ValueNotifier(false);
    addTearDown(failed.dispose);
    await pumpPiece(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: failed,
        builder:
            (context, value, _) =>
                GameWriteStatus(working: false, failed: value),
      ),
    );
    await tester.pumpAndSettle();
    // The control: nothing has failed, and nothing is said.
    expect(find.text(GameStrings.notThrough), findsNothing);

    failed.value = true;
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.notThrough), findsOneWidget);
    expect(find.byType(GameFailureLine), findsOneWidget);
    expect(
      tester.getSemantics(find.text(GameStrings.notThrough)),
      containsSemantics(label: GameStrings.notThrough, isLiveRegion: true),
    );
    expect(
      tester
          .widget<RichText>(
            find.descendant(
              of: find.text(GameStrings.notThrough),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style
          ?.color,
      GameTheme.onGround,
    );

    // A screen's own words in place of the shared ones.
    await pumpPiece(
      tester,
      const GameWriteStatus(
        working: false,
        failed: true,
        failureText: 'Your answer could not be sent. Try again.',
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Your answer could not be sent. Try again.'),
      findsOneWidget,
    );
    expect(find.text(GameStrings.notThrough), findsNothing);
    handle.dispose();
  });

  testWidgets('working is said once, and the ring is kept from a screen '
      'reader', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpPiece(
      tester,
      const GameWriteStatus(working: true, failed: false),
    );
    await tester.pumpAndSettle();
    final working = find.bySemanticsLabel(GameStrings.working);
    expect(working, findsOneWidget);
    final node = tester.getSemantics(working);
    expect(node, containsSemantics(isLiveRegion: true));
    // The ring has no node of its own: held still it would read "75%".
    expect(node.childrenCount, 0);
    expect(node.value, isEmpty);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // Still under reduced motion.
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .value,
      isNotNull,
    );

    // The control for the still ring: with motion, it spins.
    await pumpPiece(
      tester,
      const GameWriteStatus(working: true, failed: false),
      reduceMotion: false,
    );
    await tester.pump();
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .value,
      isNull,
    );
    expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);

    // The control: not working, nothing said and no ring.
    await pumpPiece(
      tester,
      const GameWriteStatus(working: false, failed: false),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(GameStrings.working), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    handle.dispose();
  });

  testWidgets('the answer field is readable in a light app', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    const hint = 'Say it how you would say it out loud...';
    await pumpPiece(
      tester,
      Padding(
        padding: const EdgeInsets.all(20),
        child: GameAnswerField(
          controller: controller,
          hint: hint,
          maxLength: 200,
          onChanged: (_) {},
        ),
      ),
      appTheme: AppTheme.lightTheme,
    );
    await tester.pumpAndSettle();

    // The panel the words are read against: the field's own box.
    final panel =
        (tester
                    .widget<Container>(
                      find
                          .ancestor(
                            of: find.byType(TextField),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .color!;
    expect(panel, GameTheme.raised);

    final hintInk =
        tester
            .widget<RichText>(
              find.descendant(
                of: find.text(hint),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!
            .color!;
    expect(
      contrast(Color.alphaBlend(hintInk, panel), panel),
      greaterThanOrEqualTo(4.5),
    );

    await tester.enterText(find.byType(TextField), 'Breakfast.');
    await tester.pumpAndSettle();
    final typed = tester.widget<EditableText>(find.byType(EditableText));
    final typedInk = typed.style.color!;
    expect(
      contrast(Color.alphaBlend(typedInk, panel), panel),
      greaterThanOrEqualTo(4.5),
    );
    // The cursor follows the game, not the app's green.
    expect(typed.cursorColor, GameTheme.onGround);
  });

  testWidgets('the answer field counts to its limit', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpPiece(
      tester,
      Padding(
        padding: const EdgeInsets.all(20),
        child: GameAnswerField(
          controller: controller,
          hint: 'Your answer',
          maxLength: 400,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0/400'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Yes');
    await tester.pumpAndSettle();
    expect(find.text('3/400'), findsOneWidget);
    expect(find.text('0/400'), findsNothing);
  });

  testWidgets('a caller\'s focus node rings the field, a new one takes over, '
      'and only the field\'s own node is disposed with it', (tester) async {
    final controller = TextEditingController();
    final first = FocusNode();
    final second = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(first.dispose);
    addTearDown(second.dispose);

    /// The field on [node] (null: its own; no field when [field] is false),
    /// and [elsewhere] on a focusable box beside it.
    Future<void> pump({
      FocusNode? node,
      bool field = true,
      FocusNode? elsewhere,
    }) async {
      await pumpPiece(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (field)
              GameAnswerField(
                key: const ValueKey('field'),
                controller: controller,
                hint: 'Your answer',
                maxLength: 200,
                focusNode: node,
                onChanged: (_) {},
              ),
            if (elsewhere != null)
              Focus(
                focusNode: elsewhere,
                child: const SizedBox(width: 40, height: 40),
              ),
          ],
        ),
      );
      await tester.pump();
    }

    Color ring() {
      final panel = tester.widget<Container>(
        find
            .ancestor(
              of: find.byType(TextField),
              matching: find.byType(Container),
            )
            .first,
      );
      return ((panel.decoration! as BoxDecoration).border! as Border).top.color;
    }

    /// A focus change lands in a microtask, and the field's answer to it
    /// in the frame after.
    Future<void> focusLands() async {
      await tester.pump();
      await tester.pump();
    }

    // The control: unfocused, the edge is the hairline.
    await pump(node: first);
    expect(ring(), GameTheme.hairline);
    first.requestFocus();
    await focusLands();
    expect(first.hasFocus, isTrue);
    expect(ring(), GameTheme.onGround);

    // Rebuilt on a new node, the old one beside it: focusing the old one
    // no longer rings the field; focusing the new one does.
    first.unfocus();
    await pump(node: second, elsewhere: first);
    expect(ring(), GameTheme.hairline);
    first.requestFocus();
    await focusLands();
    expect(first.hasFocus, isTrue);
    expect(ring(), GameTheme.hairline);
    second.requestFocus();
    await focusLands();
    expect(second.hasFocus, isTrue);
    expect(ring(), GameTheme.onGround);

    // Gone, with the old node still listened to it would be told of a
    // focus change after it was disposed.
    await pump(field: false, elsewhere: first);
    first.requestFocus();
    await focusLands();
    expect(first.hasFocus, isTrue);
    expect(tester.takeException(), isNull);

    // The caller's nodes are the caller's: still alive.
    void noop() {}
    expect(() => second.addListener(noop), returnsNormally);
    second.removeListener(noop);

    // A field with no node of the caller's disposes its own when it goes.
    await pump();
    final own = tester.widget<TextField>(find.byType(TextField)).focusNode!;
    expect(own, isNot(anyOf(first, second)));
    expect(() => own.addListener(noop), returnsNormally);
    own.removeListener(noop);
    await pump(field: false);
    expect(() => own.addListener(noop), throwsFlutterError);
  });

  testWidgets('gameDarkTheme makes a dialog dark in a light app', (
    tester,
  ) async {
    Future<void> open({required bool dark}) async {
      // A fresh app each time: the last one's dialog goes with it.
      await tester.pumpWidget(const SizedBox());
      await pumpPiece(
        tester,
        Builder(
          builder:
              (context) => GameSecondaryButton(
                label: 'Open',
                onTap:
                    () => showDialog<void>(
                      context: context,
                      builder: (dialogContext) {
                        const dialog = AlertDialog(
                          title: Text('Leave this game?'),
                          content: Text('The game ends for you and Ama.'),
                        );
                        return dark
                            ? gameDarkTheme(dialogContext, theme, child: dialog)
                            : dialog;
                      },
                    ),
              ),
        ),
        appTheme: AppTheme.lightTheme,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    await open(dark: true);
    expectDialogReadable(tester, [
      'Leave this game?',
      'The game ends for you and Ama.',
    ]);

    // The control: the same dialog left to the app's theme is light, and
    // the judge says so.
    await open(dark: false);
    // Open, so the judge fails on the dialog's colour, not on a missing
    // dialog.
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Leave this game?'), findsOneWidget);
    expect(
      () => expectDialogReadable(tester, ['Leave this game?']),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('replaying the tutorial closes the sheet over the screen first', (
    tester,
  ) async {
    final key = GlobalKey<_ReplayHostState>();
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        _ReplayHost(key: key),
        prefs: await testPrefs(),
        reduceMotion: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(key.currentState!.coachReplay, 0);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    // The control: the sheet is open over the screen.
    expect(find.text('A sheet over the screen'), findsOneWidget);

    key.currentState!.replayCoach();
    await tester.pumpAndSettle();
    expect(find.text('A sheet over the screen'), findsNothing);
    expect(find.text('Settings'), findsOneWidget);
    expect(key.currentState!.coachReplay, 1);

    // With nothing open, it only replays: the screen stays.
    key.currentState!.replayCoach();
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(key.currentState!.coachReplay, 2);
  });

  testWidgets('the ink judge catches dark words on the ground', (tester) async {
    Future<({String text, double contrast, double needed})> judge(
      Color ink,
    ) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          GameScaffold(
            theme: theme,
            title: 'Judged',
            body: Align(
              alignment: const Alignment(0, 0.6),
              child: Text('Words on the ground', style: TextStyle(color: ink)),
            ),
          ),
          prefs: await testPrefs(),
          reduceMotion: true,
        ),
      );
      await tester.pumpAndSettle();
      final all = inkWhereItSits(tester, theme: theme);
      expect(all, isNotEmpty);
      return all.singleWhere((piece) => piece.text == 'Words on the ground');
    }

    final dark = await judge(GameTheme.tileInk);
    expect(dark.contrast, lessThan(dark.needed));

    // The control: white reads there.
    final white = await judge(GameTheme.onGround);
    expect(white.contrast, greaterThanOrEqualTo(white.needed));
  });

  testWidgets('expectFits fails a pinned button that is off the screen', (
    tester,
  ) async {
    Future<void> pump({double drop = 0, double shift = 0}) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          Scaffold(
            body: Column(
              children: [
                const SizedBox(height: 40),
                const Text('The lead'),
                const Spacer(),
                Transform.translate(
                  offset: Offset(shift, drop),
                  child: GamePrimaryButton(label: 'Pinned', onTap: () {}),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          prefs: await testPrefs(),
          reduceMotion: true,
        ),
      );
      await tester.pumpAndSettle();
    }

    final pinned = [find.byType(GamePrimaryButton)];
    final lead = find.text('The lead');

    // Below the bottom edge.
    await pump(drop: 400);
    expect(tester.getRect(pinned.single).top, greaterThan(phone.height));
    expect(
      () => expectFits(tester, surface: phone, pinned: pinned, lead: lead),
      throwsA(isA<TestFailure>()),
    );

    // Past the right edge, at its height on screen.
    await pump(shift: 300);
    final shifted = tester.getRect(pinned.single);
    expect(shifted.bottom, lessThanOrEqualTo(phone.height));
    expect(shifted.right, greaterThan(phone.width));
    expect(
      () => expectFits(tester, surface: phone, pinned: pinned, lead: lead),
      throwsA(isA<TestFailure>()),
    );

    // The control: on screen, it fits.
    await pump();
    expectFits(tester, surface: phone, pinned: pinned, lead: lead);
  });

  testWidgets('a controlled live stream reaches a listener when fired', (
    tester,
  ) async {
    final live = ControlledLive();
    addTearDown(live.close);
    final container = ProviderContainer(overrides: [live.override]);
    addTearDown(container.dispose);
    final heard = <String>[];
    for (final id in ['s1', 's2']) {
      container.listen(
        gameSessionLiveProvider(id),
        (_, next) => heard.add(id),
        fireImmediately: false,
      );
    }
    await tester.pump();
    // The control: nothing reaches a listener until the test fires.
    expect(heard, isEmpty);

    live.fire();
    await tester.pump();
    expect(heard, containsAll(['s1', 's2']));
    expect(heard, hasLength(2));

    live.fire();
    await tester.pump();
    expect(heard, hasLength(4));
  });

  testWidgets('a screen pumped through the shell support, its tutorial seen', (
    tester,
  ) async {
    final GameShellScreen screen = (
      build: () => const _CoachedScreen(),
      overrides: () => [tutorialsSeen()],
      then: (tester) async {
        expect(find.text('The board'), findsOneWidget);
      },
    );
    await pumpGameScreen(tester, screen);
    // Seen: no bubble over the board.
    expect(find.text('Start here.'), findsNothing);

    // The control: without the override, the tutorial shows.
    await tester.pumpWidget(const SizedBox());
    await pumpGameScreen(tester, (
      build: screen.build,
      overrides: () => const <Override>[],
      then: null,
    ));
    expect(find.text('Start here.'), findsOneWidget);
  });
}

/// A screen whose How to play replays its tutorial, with a sheet to open
/// over it.
class _ReplayHost extends StatefulWidget {
  const _ReplayHost({super.key});

  @override
  State<_ReplayHost> createState() => _ReplayHostState();
}

class _ReplayHostState extends State<_ReplayHost> with GameCoachReplay {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GameSecondaryButton(
          label: 'Settings',
          onTap:
              () => showModalBottomSheet<void>(
                context: context,
                builder:
                    (_) => const SizedBox(
                      height: 200,
                      child: Center(child: Text('A sheet over the screen')),
                    ),
              ),
        ),
      ),
    );
  }
}

/// A screen with a one-step tutorial over it.
class _CoachedScreen extends StatelessWidget {
  const _CoachedScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: GameCoach(
        gameType: 'shared_pieces_demo',
        steps: [GameCoachStep(text: 'Start here.')],
        child: Center(child: Text('The board')),
      ),
    );
  }
}
