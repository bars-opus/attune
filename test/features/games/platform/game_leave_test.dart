import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_test_support.dart';
import 'support/ink_where_it_sits.dart';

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
