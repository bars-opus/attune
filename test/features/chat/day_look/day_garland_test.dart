import 'package:attune/app/theme/chat_color_scheme.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/chat/presentation/day_look/day_garland.dart';
import 'package:attune/features/chat/presentation/day_look/day_look.dart';
import 'package:attune/features/chat/presentation/widgets/attune_chat_wallpaper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Widget _frame(
  DayLook? look, {
  bool still = false,
  VoidCallback? onContent,
  double contentHeight = 1200,
}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(size: const Size(390, 844), disableAnimations: still),
    child: Scaffold(
      body: DayGarlandFrame(
        look: look,
        builder:
            (context, space) => ListView(
              children: [
                // Content right under the garland, so a tap that misses the
                // garland's pieces has somewhere to land.
                GestureDetector(
                  key: const ValueKey('content'),
                  onTap: onContent,
                  child: Container(
                    height: contentHeight,
                    color: const Color(0xFFF5F5F5),
                    child: Text('space $space'),
                  ),
                ),
              ],
            ),
      ),
    ),
  ),
);

/// Real frames (the motion steps once a frame), long enough for the
/// twinkle and every swing to end.
Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 720; i++) {
    await tester.pump(const Duration(milliseconds: 17));
  }
}

DayGarlandState _garland(WidgetTester tester) =>
    tester.state<DayGarlandState>(find.byType(DayGarland));

void main() {
  test('every special day has its look; an ordinary day none', () {
    expect(dayLookFor(ChatPatternKey.standard), isNull);
    final styles = <GarlandStyle>{};
    for (final key in ChatPatternKey.values) {
      if (key == ChatPatternKey.standard) continue;
      final look = dayLookFor(key)!;
      styles.add(look.garland);
      expect(look.palette.length, greaterThanOrEqualTo(2), reason: key.name);
      expect(look.greetings, isNotEmpty, reason: key.name);
      expect(look.emoji, isNotEmpty, reason: key.name);
      for (final g in look.greetings) {
        expect(g, g.toLowerCase(), reason: 'greetings match in lower case');
      }
    }
    // Each day hangs its own garland.
    expect(styles, GarlandStyle.values.toSet());
  });

  testWidgets('an ordinary day: no garland and no space kept for one', (
    tester,
  ) async {
    await tester.pumpWidget(_frame(null));
    expect(find.byType(DayGarland), findsNothing);
    expect(find.text('space 0.0'), findsOneWidget);
  });

  for (final key in ChatPatternKey.values) {
    if (key == ChatPatternKey.standard) continue;
    testWidgets('${key.name}: the garland drops in, then comes to rest', (
      tester,
    ) async {
      final look = dayLookFor(key)!;
      await tester.pumpWidget(_frame(look));
      await tester.pump();
      expect(find.byKey(const ValueKey('day-garland')), findsOneWidget);
      expect(
        find.text('space ${garlandHeight(look.garland) - 12}'),
        findsOneWidget,
      );
      expect(_garland(tester).moving, isTrue);
      // Twinkles a few seconds, swings settle, then nothing runs.
      await _rest(tester);
      expect(_garland(tester).moving, isFalse);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('scrolling sets it swaying again', (tester) async {
    await tester.pumpWidget(_frame(dayLookFor(ChatPatternKey.milestone)));
    await _rest(tester);
    expect(_garland(tester).moving, isFalse);
    await tester.drag(find.byType(ListView), const Offset(0, -80));
    await tester.pump(const Duration(milliseconds: 16));
    expect(_garland(tester).moving, isTrue);
    await _rest(tester);
  });

  testWidgets('reduce motion: it just hangs there', (tester) async {
    await tester.pumpWidget(
      _frame(dayLookFor(ChatPatternKey.christmas), still: true),
    );
    await tester.pump();
    expect(find.byType(DayGarland), findsOneWidget);
    expect(_garland(tester).moving, isFalse);
    await tester.drag(find.byType(ListView), const Offset(0, -80));
    await tester.pump(const Duration(milliseconds: 16));
    expect(_garland(tester).moving, isFalse);
    await tester.tapAt(const Offset(195, 20));
    await tester.pump(const Duration(milliseconds: 16));
    expect(_garland(tester).moving, isFalse);
  });

  testWidgets('a tap on a piece swings it; a tap past the pieces reaches '
      'what is under it', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var taps = 0;
    await tester.pumpWidget(
      _frame(dayLookFor(ChatPatternKey.ramadan), onContent: () => taps++),
    );
    await _rest(tester);
    expect(_garland(tester).moving, isFalse);

    // On a lantern, near the middle of the string.
    await tester.tapAt(const Offset(195, 34));
    await tester.pump(const Duration(milliseconds: 16));
    expect(_garland(tester).moving, isTrue);
    expect(taps, 0);

    // Inside the garland's band but below every piece.
    await _rest(tester);
    await tester.tapAt(const Offset(30, 80));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('the garland is decorative: nothing for a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_frame(dayLookFor(ChatPatternKey.easter)));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(DayGarland),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    await _rest(tester);
    handle.dispose();
  });

  testWidgets('the chat pattern takes the day\'s colour', (tester) async {
    final look = dayLookFor(ChatPatternKey.valentines)!;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(extensions: const [ChatColorScheme.light]),
        home: Scaffold(
          body: AttuneChatWallpaper(
            patternTint: look.tint(Brightness.light),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    final filter =
        tester
            .widget<ColorFiltered>(find.byType(ColorFiltered).first)
            .colorFilter;
    expect(
      filter,
      ColorFilter.mode(
        look.tintLight.withValues(alpha: ChatColorScheme.light.patternOpacity),
        BlendMode.srcIn,
      ),
    );
  });

  testWidgets('Conversations: a tap on the garland reports it (to play the '
      "day's moment), and it swings", (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var plucks = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DayGarlandFrame(
            look: dayLookFor(ChatPatternKey.ramadan),
            onTap: () => plucks++,
            builder: (context, space) => ListView(children: [SizedBox(height: 1200)]),
          ),
        ),
      ),
    );
    await _rest(tester);
    await tester.tapAt(const Offset(195, 34));
    await tester.pump();
    expect(plucks, 1);
    expect(_garland(tester).moving, isTrue);
    await _rest(tester);
  });

  group('in a chat', () {
    Widget chat(
      ScrollController controller, {
      VoidCallback? onContent,
      bool still = false,
    }) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          disableAnimations: still,
        ),
        child: Scaffold(
          body: Stack(
            children: [
              ListView(
                controller: controller,
                children: [
                  GestureDetector(
                    onTap: onContent,
                    child: Container(height: 2000, color: const Color(0xFFF5F5F5)),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: DayChatGarland(
                  look: dayLookFor(ChatPatternKey.ramadan)!,
                  controller: controller,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    testWidgets('the same as on Conversations, taking no room', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(chat(controller));
      await _rest(tester);
      expect(
        tester.getSize(find.byType(DayChatGarland)).height,
        moreOrLessEquals(garlandHeight(GarlandStyle.lanterns)),
      );
      expect(tester.getSize(find.byType(DayChatGarland)).width, 390);
    });

    testWidgets('the messages scrolling sway it, then it rests', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(chat(controller));
      await _rest(tester);
      expect(_garland(tester).moving, isFalse);
      controller.jumpTo(40);
      await tester.pump();
      expect(_garland(tester).moving, isTrue);
      await _rest(tester);
      expect(_garland(tester).moving, isFalse);
    });

    testWidgets('a tap on it swings it; past its pieces the message gets it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      var taps = 0;
      await tester.pumpWidget(chat(controller, onContent: () => taps++));
      await _rest(tester);
      // A lantern hangs at the middle, as on Conversations.
      await tester.tapAt(const Offset(195, 34));
      await tester.pump();
      expect(taps, 0);
      expect(_garland(tester).moving, isTrue);
      await _rest(tester);
      await tester.tapAt(const Offset(30, 300));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('reduce motion: scrolling leaves it still', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(chat(controller, still: true));
      await tester.pump();
      controller.jumpTo(40);
      await tester.pump();
      expect(_garland(tester).moving, isFalse);
    });
  });
}
