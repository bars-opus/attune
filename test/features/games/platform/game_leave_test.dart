import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_test_support.dart';
import 'support/ink_where_it_sits.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Leave game: the scope a game's screens read it from, and the question,
/// asked once, over the game, in the game's dark theme.
void main() {
  setUpAll(loadGameTestFonts);

  const theme = GameTheme(primary: Color(0xFFD32F2F));
  const title = 'Leave this game?';
  const message = 'The game ends for you and Ama.';

  // What the question answered, each time it was asked.
  late List<bool> answers;

  setUp(() => answers = []);

  /// A game page with a sheet over it; the sheet's row asks, from the
  /// page's own context.
  Future<void> pumpGame(WidgetTester tester, {ThemeData? appTheme}) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        Builder(
          builder:
              (page) => Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('the game'),
                      TextButton(
                        onPressed:
                            () => showModalBottomSheet<void>(
                              context: page,
                              builder:
                                  (_) => Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('the sheet'),
                                      TextButton(
                                        onPressed: () async {
                                          answers.add(
                                            await askToLeaveGame(
                                              page,
                                              theme: theme,
                                              title: title,
                                              message: message,
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'Leave from the sheet',
                                        ),
                                      ),
                                    ],
                                  ),
                            ),
                        child: const Text('Open the sheet'),
                      ),
                    ],
                  ),
                ),
              ),
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
        theme: appTheme,
      ),
    );
    await tester.tap(find.text('Open the sheet'));
    await tester.pumpAndSettle();
    expect(find.text('the sheet'), findsOneWidget);
  }

  Future<void> ask(WidgetTester tester) async {
    await tester.tap(find.text('Leave from the sheet'));
    await tester.pumpAndSettle();
  }

  testWidgets('asked with a sheet open, the sheet closes and the question '
      'shows over the game', (tester) async {
    await pumpGame(tester);
    await ask(tester);
    expect(find.text(title), findsOneWidget);
    expect(find.text(message), findsOneWidget);
    expect(find.text('the sheet'), findsNothing);
    expect(find.text('the game'), findsOneWidget);

    await tester.tap(find.text(GameStrings.leaveGame));
    await tester.pumpAndSettle();
    expect(answers, [true]);
    expect(find.text(title), findsNothing);
    expect(find.text('the game'), findsOneWidget);
  });

  testWidgets('Stay answers false and the game stays', (tester) async {
    await pumpGame(tester);
    await ask(tester);
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(answers, [false]);
    expect(find.text(title), findsNothing);
    expect(find.text('the game'), findsOneWidget);
  });

  testWidgets('two taps on Leave answer once', (tester) async {
    await pumpGame(tester);
    await ask(tester);
    final leave = tester.widget<TextButton>(
      find.widgetWithText(TextButton, GameStrings.leaveGame),
    );
    // Both in one frame: the second reaches the button before the frame
    // that takes the dialog away.
    leave.onPressed!();
    leave.onPressed!();
    await tester.pumpAndSettle();
    expect(answers, [true]);
    expect(find.text(title), findsNothing);
    // One pop, not two: the game is still there.
    expect(find.text('the game'), findsOneWidget);

    // And Stay then Leave in one frame: the first answer stands.
    await tester.tap(find.text('Open the sheet'));
    await tester.pumpAndSettle();
    await ask(tester);
    final stay = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Stay'),
    );
    final leaveAgain = tester.widget<TextButton>(
      find.widgetWithText(TextButton, GameStrings.leaveGame),
    );
    stay.onPressed!();
    leaveAgain.onPressed!();
    await tester.pumpAndSettle();
    expect(answers, [true, false]);
    expect(find.text('the game'), findsOneWidget);
  });

  testWidgets('the question is readable in a light app', (tester) async {
    await pumpGame(tester, appTheme: AppTheme.lightTheme);
    await ask(tester);
    expectDialogReadable(tester, [
      title,
      message,
      'Stay',
      GameStrings.leaveGame,
    ]);
  });

  testWidgets('the scope hands its callback to a descendant, and none above '
      'reads null', (tester) async {
    var left = '';
    GameLeaveScope? above;
    GameLeaveScope? below;
    var belowBuilds = 0;

    Widget tree(VoidCallback onLeave) => Builder(
      builder: (context) {
        above = GameLeaveScope.maybeOf(context);
        return GameLeaveScope(
          onLeave: onLeave,
          child: _Reader(
            onRead: (scope) => below = scope,
            onBuild: () => belowBuilds++,
          ),
        );
      },
    );

    useSurface(tester, phone);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: tree(() => left = 'first'),
      ),
    );
    expect(above, isNull);
    expect(below, isNotNull);
    // No label: the gear's row says Leave game.
    expect(below!.label, isNull);
    below!.onLeave();
    expect(left, 'first');
    expect(belowBuilds, 1);

    // A new callback above: read when asked for, not depended on, so the
    // screen below is not built again for it.
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: tree(() => left = 'second'),
      ),
    );
    expect(belowBuilds, 1);
    GameLeaveScope.maybeOf(tester.element(find.byType(_ReaderLeaf)))!.onLeave();
    expect(left, 'second');
  });
  testWidgets('asked from a context that has gone, nothing is shown', (
    tester,
  ) async {
    useSurface(tester, phone);
    late BuildContext gone;
    await tester.pumpWidget(
      gameHost(
        Builder(
          builder: (context) {
            gone = context;
            return const Text('the game');
          },
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
      ),
    );
    // The control: the context was there.
    expect(find.text('the game'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(gone.mounted, isFalse);

    expect(
      await askToLeaveGame(gone, theme: theme, title: title, message: message),
      isFalse,
    );
    await tester.pump();
    expect(find.text(title), findsNothing);
    expect(tester.takeException(), isNull);
  });

  group('GameLeaveGate', () {
    late GameLeaveGate gate;
    late int ends;
    late List<GameLeaveResult> results;
    // How the next end behaves.
    late Future<void> Function() end;
    late _Questions questions;

    setUp(() {
      questions = _Questions();
      gate = GameLeaveGate();
      ends = 0;
      results = [];
      end = () async {};
    });

    /// A game page whose button asks through [gate] from the page's own
    /// context.
    Future<void> pumpPage(WidgetTester tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(fontFamily: 'Roboto'),
          // Counts the questions shown: one asked over another would close
          // the first and leave one on screen.
          navigatorObservers: [questions],
          home: Builder(
            builder:
                (page) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () async {
                        results.add(
                          await gate.run(
                            page,
                            theme: theme,
                            title: title,
                            message: message,
                            end: () {
                              ends++;
                              return end();
                            },
                          ),
                        );
                      },
                      child: const Text('Ask'),
                    ),
                  ),
                ),
          ),
        ),
      );
    }

    /// The page's button, pressed straight: two in one frame both reach it.
    void askNow(WidgetTester tester) =>
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Ask'))
            .onPressed!();

    Future<void> leave(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(TextButton, GameStrings.leaveGame));
      await tester.pumpAndSettle();
    }

    testWidgets('two asks in one frame show one question', (tester) async {
      await pumpPage(tester);
      askNow(tester);
      askNow(tester);
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      // The second was refused without asking: one question was ever shown.
      expect(questions.shown, 1);
      expect(results, [GameLeaveResult.stayed]);

      await leave(tester);
      expect(results, [GameLeaveResult.stayed, GameLeaveResult.left]);
      expect(ends, 1);
    });

    testWidgets('Stay is stayed, and nothing is ended', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(GameStrings.stay));
      await tester.pumpAndSettle();
      expect(results, [GameLeaveResult.stayed]);
      expect(ends, 0);

      // Asked again, the question is there.
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    });

    testWidgets('a question that throws can be asked again', (tester) async {
      await pumpPage(tester);
      // Above the app's Navigator: the question cannot be shown, and says
      // so by throwing.
      final noNavigator = tester.element(find.byType(MaterialApp));
      await expectLater(
        gate.run(
          noNavigator,
          theme: theme,
          title: title,
          message: message,
          end: () async => ends++,
        ),
        throwsA(isA<FlutterError>()),
      );

      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      await leave(tester);
      expect(results, [GameLeaveResult.left]);
      expect(ends, 1);
    });

    testWidgets('a confirm while an end is running runs end once', (
      tester,
    ) async {
      final held = Completer<void>();
      end = () => held.future;
      await pumpPage(tester);
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      await leave(tester);
      expect(ends, 1);
      expect(results, isEmpty);

      // While it runs: not asked, not ended again.
      askNow(tester);
      await tester.pumpAndSettle();
      expect(find.text(title), findsNothing);
      expect(results, [GameLeaveResult.stayed]);
      expect(ends, 1);

      held.complete();
      await tester.pumpAndSettle();
      expect(results, [GameLeaveResult.stayed, GameLeaveResult.left]);
      expect(ends, 1);
    });

    testWidgets('a failed end can be left again', (tester) async {
      var failing = true;
      end = () async {
        if (failing) throw Exception('offline');
      };
      await pumpPage(tester);
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      await leave(tester);
      expect(results, [GameLeaveResult.failed]);
      expect(ends, 1);

      failing = false;
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      await leave(tester);
      expect(results, [GameLeaveResult.failed, GameLeaveResult.left]);
      expect(ends, 2);
    });

    testWidgets('after an end that worked, another run does nothing', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      await leave(tester);
      expect(results, [GameLeaveResult.left]);

      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsNothing);
      expect(results, [GameLeaveResult.left, GameLeaveResult.stayed]);
      expect(ends, 1);
    });

    testWidgets('onAsk is called once the question is asked, and not for a '
        'run that asks nothing', (tester) async {
      var asked = 0;
      useSurface(tester, phone);
      await tester.pumpWidget(
        MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(fontFamily: 'Roboto'),
          home: Builder(
            builder:
                (page) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () async {
                        results.add(
                          await gate.run(
                            page,
                            theme: theme,
                            title: title,
                            message: message,
                            onAsk: () {
                              asked++;
                              // Called before the question is shown.
                              expect(find.text(title), findsNothing);
                            },
                            end: () async => ends++,
                          ),
                        );
                      },
                      child: const Text('Ask'),
                    ),
                  ),
                ),
          ),
        ),
      );
      final ask =
          tester
              .widget<TextButton>(find.widgetWithText(TextButton, 'Ask'))
              .onPressed!;
      // Two in one frame: one question, one onAsk.
      ask();
      ask();
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(asked, 1);
      await leave(tester);
      expect(results, [GameLeaveResult.stayed, GameLeaveResult.left]);

      // After an end that worked, a run asks nothing: no onAsk.
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsNothing);
      expect(asked, 1);
      expect(ends, 1);
    });

    testWidgets('from a context that has gone, it asks nothing', (
      tester,
    ) async {
      await pumpPage(tester);
      final page = tester.element(find.text('Ask'));
      await tester.pumpWidget(const SizedBox.shrink());
      expect(
        await gate.run(
          page,
          theme: theme,
          title: title,
          message: message,
          end: () async => ends++,
        ),
        GameLeaveResult.stayed,
      );
      expect(ends, 0);
      expect(tester.takeException(), isNull);
    });
  });

  group('GameLeaveGate, asked from the settings sheet', () {
    late GameLeaveGate gate;
    late int ends;
    late List<GameLeaveResult> results;
    late Future<void> Function() end;

    setUp(() {
      gate = GameLeaveGate();
      ends = 0;
      results = [];
      end = () async {};
    });

    /// A game page whose gear opens a sheet; the sheet's row asks through
    /// [gate] from the page's own context, as a session router does.
    Future<void> pumpPage(WidgetTester tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(fontFamily: 'Roboto'),
          home: Builder(
            builder:
                (page) => Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('the game'),
                        TextButton(
                          onPressed:
                              () => showModalBottomSheet<void>(
                                context: page,
                                builder:
                                    (_) => Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text('the sheet'),
                                        TextButton(
                                          onPressed: () async {
                                            results.add(
                                              await gate.run(
                                                page,
                                                theme: theme,
                                                title: title,
                                                message: message,
                                                end: () {
                                                  ends++;
                                                  return end();
                                                },
                                              ),
                                            );
                                          },
                                          child: const Text('Leave game row'),
                                        ),
                                      ],
                                    ),
                              ),
                          child: const Text('Open the sheet'),
                        ),
                      ],
                    ),
                  ),
                ),
          ),
        ),
      );
    }

    Future<void> leaveFromSheet(WidgetTester tester) async {
      await tester.tap(find.text('Open the sheet'));
      await tester.pumpAndSettle();
      expect(find.text('the sheet'), findsOneWidget);
      await tester.tap(find.text('Leave game row'));
      await tester.pumpAndSettle();
    }

    testWidgets('a second Leave tap while the end runs closes the sheet and '
        'ends nothing more', (tester) async {
      final held = Completer<void>();
      end = () => held.future;
      await pumpPage(tester);
      await leaveFromSheet(tester);
      await tester.tap(find.widgetWithText(TextButton, GameStrings.leaveGame));
      await tester.pumpAndSettle();
      expect(ends, 1);
      expect(results, isEmpty);

      // The end is still running: the sheet opened again, Leave tapped.
      await leaveFromSheet(tester);
      expect(results, [GameLeaveResult.stayed]);
      expect(find.text(title), findsNothing);
      // The sheet is closed, not left open over the game.
      expect(find.text('the sheet'), findsNothing);
      expect(find.text('the game'), findsOneWidget);
      expect(ends, 1);

      held.complete();
      await tester.pumpAndSettle();
      expect(results, [GameLeaveResult.stayed, GameLeaveResult.left]);
      expect(ends, 1);
    });

    testWidgets('after an end that worked, a Leave tap closes the sheet', (
      tester,
    ) async {
      await pumpPage(tester);
      await leaveFromSheet(tester);
      await tester.tap(find.widgetWithText(TextButton, GameStrings.leaveGame));
      await tester.pumpAndSettle();
      expect(results, [GameLeaveResult.left]);

      await leaveFromSheet(tester);
      expect(results, [GameLeaveResult.left, GameLeaveResult.stayed]);
      expect(find.text(title), findsNothing);
      expect(find.text('the sheet'), findsNothing);
      expect(find.text('the game'), findsOneWidget);
      expect(ends, 1);
    });
  });

  group('leaveGameByItsRoute', () {
    late int rereads;
    late BuildContext game;

    setUp(() => rereads = 0);

    Widget gamePage() => Builder(
      builder: (page) {
        game = page;
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('the game'),
                TextButton(
                  onPressed:
                      () => showModalBottomSheet<void>(
                        context: page,
                        builder: (_) => const Text('the sheet'),
                      ),
                  child: const Text('Open the sheet'),
                ),
              ],
            ),
          ),
        );
      },
    );

    /// The game page, first or over an opener (itself over a first page),
    /// with its settings sheet open.
    Future<void> pumpGame(WidgetTester tester, {required bool opener}) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(fontFamily: 'Roboto'),
          home:
              opener
                  ? Builder(
                    builder:
                        (first) => Scaffold(
                          body: Center(
                            child: TextButton(
                              onPressed:
                                  () => Navigator.of(first).push(
                                    MaterialPageRoute<void>(
                                      builder:
                                          (opening) => Scaffold(
                                            body: Center(
                                              child: TextButton(
                                                onPressed:
                                                    () => Navigator.of(
                                                      opening,
                                                    ).push(
                                                      MaterialPageRoute<void>(
                                                        builder:
                                                            (_) => gamePage(),
                                                      ),
                                                    ),
                                                child: const Text(
                                                  'open the game',
                                                ),
                                              ),
                                            ),
                                          ),
                                    ),
                                  ),
                              child: const Text('the first page'),
                            ),
                          ),
                        ),
                  )
                  : gamePage(),
        ),
      );
      if (opener) {
        await tester.tap(find.text('the first page'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('open the game'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Open the sheet'));
      await tester.pumpAndSettle();
      expect(find.text('the sheet'), findsOneWidget);
    }

    testWidgets('with nowhere to go back to, a sheet open over the game is '
        'closed and the game is read again', (tester) async {
      await pumpGame(tester, opener: false);
      leaveGameByItsRoute(game, reread: () => rereads++);
      await tester.pumpAndSettle();
      // The sheet popping is not "went back": the re-read is asked for.
      expect(rereads, 1);
      expect(find.text('the sheet'), findsNothing);
      expect(find.text('the game'), findsOneWidget);
    });

    testWidgets('with somewhere to go back to, the sheet and the game go and '
        'the opener is back; nothing is read again', (tester) async {
      await pumpGame(tester, opener: true);
      leaveGameByItsRoute(game, reread: () => rereads++);
      await tester.pumpAndSettle();
      expect(rereads, 0);
      expect(find.text('the sheet'), findsNothing);
      expect(find.text('the game'), findsNothing);
      // One page back: the opener, not the page under it.
      expect(find.text('open the game'), findsOneWidget);
      expect(find.text('the first page'), findsNothing);
    });

    testWidgets('from a game that has gone, it reads again and pops nothing', (
      tester,
    ) async {
      await pumpGame(tester, opener: true);
      final gone = game;
      Navigator.of(gone).popUntil((route) => route.isFirst);
      await tester.pumpAndSettle();
      expect(gone.mounted, isFalse);
      leaveGameByItsRoute(gone, reread: () => rereads++);
      await tester.pumpAndSettle();
      expect(rereads, 1);
      expect(find.text('the first page'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

/// Reads the scope once, when built, as a game's scaffold would when its
/// gear is tapped.
class _Reader extends StatefulWidget {
  const _Reader({required this.onRead, required this.onBuild});

  final ValueChanged<GameLeaveScope?> onRead;
  final VoidCallback onBuild;

  @override
  State<_Reader> createState() => _ReaderState();
}

class _ReaderState extends State<_Reader> {
  // Built once: a parent's rebuild hands a new widget, but the child below
  // is kept, so only a dependency would build it again.
  late final Widget _leaf = _ReaderLeaf(
    onRead: widget.onRead,
    onBuild: widget.onBuild,
  );

  @override
  Widget build(BuildContext context) => _leaf;
}

class _ReaderLeaf extends StatelessWidget {
  const _ReaderLeaf({required this.onRead, required this.onBuild});

  final ValueChanged<GameLeaveScope?> onRead;
  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild();
    onRead(GameLeaveScope.maybeOf(context));
    return const SizedBox.shrink();
  }
}

/// Counts the dialogs pushed.
class _Questions extends NavigatorObserver {
  int shown = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is DialogRoute) shown++;
  }
}
