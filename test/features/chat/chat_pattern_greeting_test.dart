import 'dart:io';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/chat/presentation/providers/chat_pattern_providers.dart';
import 'package:attune/features/chat/presentation/widgets/chat_pattern_greeting.dart';
import 'package:attune/features/couple_profile/presentation/screens/together_since_screen.dart';
import 'package:attune/features/settings/data/chat_pattern_preference.dart';
import 'dart:ui' show SemanticsFlag;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

const _anniversary = ChatPatternChoice(
  ChatPatternKey.anniversary,
  greeting: 'Happy anniversary 💛',
  windowId: 'anniversary-2026-12-09',
);

class _Pushes extends NavigatorObserver {
  final routes = <Route<dynamic>>[];
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      routes.add(route);
}

Future<void> _pump(
  WidgetTester tester,
  SharedPreferences prefs,
  ChatPatternChoice choice, {
  bool? patternShown,
  NavigatorObserver? observer,
  VoidCallback? onFirstShown,
  DateTime? today,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      // A fresh scope each time: a restart of the app.
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        chatPatternClockProvider.overrideWithValue(
          () => today ?? DateTime(2026, 12, 9, 10),
        ),
        if (patternShown != null)
          chatPatternPreferenceProvider.overrideWith(
            (ref) => ChatPatternPreferenceNotifier.inMemory(patternShown),
          ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorObservers: [if (observer != null) observer],
        home: Scaffold(
          body: ChatPatternGreeting(
            choice: choice,
            relationshipId: 'rel-1',
            onFirstShown: onFirstShown,
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('the anniversary shows its greeting, once', (tester) async {
    await _pump(tester, prefs, _anniversary);
    expect(find.text('Happy anniversary 💛'), findsOneWidget);
    expect(
      prefs.getBool('chat_pattern_greeted_rel-1_anniversary-2026-12-09_2026-12-09'),
      isTrue,
    );

    // Opened again (a restart): already greeted.
    await _pump(tester, prefs, _anniversary);
    expect(find.text('Happy anniversary 💛'), findsNothing);
  });

  testWidgets('the first visit of the occasion tells the chat, once (its '
      'welcome plays then)', (tester) async {
    var welcomes = 0;
    await _pump(tester, prefs, _anniversary, onFirstShown: () => welcomes++);
    expect(welcomes, 1);
    await _pump(tester, prefs, _anniversary, onFirstShown: () => welcomes++);
    expect(welcomes, 1);
  });

  testWidgets('the standard pattern has no greeting', (tester) async {
    await _pump(tester, prefs, ChatPatternChoice.standard);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('Plain (pattern off) greets too (owner 2026-12-10)', (
    tester,
  ) async {
    var welcomes = 0;
    await _pump(
      tester,
      prefs,
      _anniversary,
      patternShown: false,
      onFirstShown: () => welcomes++,
    );
    expect(find.text('Happy anniversary 💛'), findsOneWidget);
    expect(welcomes, 1);
    expect(
      prefs.getBool('chat_pattern_greeted_rel-1_anniversary-2026-12-09_2026-12-09'),
      isTrue,
    );
  });

  // Your own photo (owner 2026-12-10): it replaces the pattern, but the
  // day's greeting still shows, even if Plain was chosen before.
  testWidgets('with your photo, the greeting shows even after Plain', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('greeting_photo');
    addTearDown(() => dir.deleteSync(recursive: true));
    final photo = File('${dir.path}/bg.jpg')..writeAsBytesSync([1]);
    await prefs.setString('chat_background_photo_path', photo.path);
    await _pump(tester, prefs, _anniversary, patternShown: false);
    expect(find.text('Happy anniversary 💛'), findsOneWidget);
  });

  testWidgets('tapping the anniversary greeting opens your time together', (
    tester,
  ) async {
    final pushes = _Pushes();
    await _pump(tester, prefs, _anniversary, observer: pushes);
    final before = pushes.routes.length;
    await tester.tap(find.text('Happy anniversary 💛'));
    expect(pushes.routes.length, before + 1);
    final route = pushes.routes.last as MaterialPageRoute<void>;
    final screen = route.builder(tester.element(find.byType(Scaffold)));
    expect(screen, isA<TogetherSinceScreen>());
    expect((screen as TogetherSinceScreen).relationshipId, 'rel-1');
  });

  testWidgets('tapping a milestone greeting opens your time together too '
      '(owner 2026-12-11)', (tester) async {
    final pushes = _Pushes();
    await _pump(
      tester,
      prefs,
      const ChatPatternChoice(
        ChatPatternKey.milestone,
        greeting: 'Day 1,000 together 💛',
        windowId: 'milestone-1000',
      ),
      observer: pushes,
    );
    final before = pushes.routes.length;
    await tester.tap(find.text('Day 1,000 together 💛'));
    expect(pushes.routes.length, before + 1);
    final route = pushes.routes.last as MaterialPageRoute<void>;
    final screen = route.builder(tester.element(find.byType(Scaffold)));
    expect(screen, isA<TogetherSinceScreen>());
  });

  testWidgets('a season greeting is not a button', (tester) async {
    await _pump(
      tester,
      prefs,
      const ChatPatternChoice(
        ChatPatternKey.newYear,
        greeting: 'Happy New Year',
        windowId: 'newYear-2027',
      ),
    );
    expect(find.text('Happy New Year'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Happy New Year'),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
  });

  testWidgets('reduce motion: shown at once, no fade', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ChatPatternGreeting(
              choice: _anniversary,
              relationshipId: 'rel-1',
            ),
          ),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(ChatPatternGreeting),
        matching: find.byType(TweenAnimationBuilder<double>),
      ),
      findsNothing,
    );
    expect(find.text('Happy anniversary 💛'), findsOneWidget);
  });

  testWidgets('the day arriving after the first build: shown, written once', (
    tester,
  ) async {
    Widget app(ChatPatternChoice choice) => ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        chatPatternClockProvider.overrideWithValue(
          () => DateTime(2026, 12, 9, 10),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ChatPatternGreeting(choice: choice, relationshipId: 'rel-1'),
        ),
      ),
    );
    await tester.pumpWidget(app(ChatPatternChoice.standard));
    await tester.pump();
    expect(find.text('Happy anniversary 💛'), findsNothing);
    expect(prefs.getKeys(), isEmpty);

    await tester.pumpWidget(app(_anniversary));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Happy anniversary 💛'), findsOneWidget);
    expect(
      prefs.getBool('chat_pattern_greeted_rel-1_anniversary-2026-12-09_2026-12-09'),
      isTrue,
    );

    // A rebuild with the same day keeps it up.
    await prefs.remove('chat_pattern_greeted_rel-1_anniversary-2026-12-09_2026-12-09');
    await tester.pumpWidget(app(_anniversary));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Happy anniversary 💛'), findsOneWidget);
    expect(prefs.getKeys(), isEmpty, reason: 'written once per day');
  });

  testWidgets('a season over several days greets on the first visit of '
      'each day (owner 2026-12-10)', (tester) async {
    const christmas = ChatPatternChoice(
      ChatPatternKey.christmas,
      greeting: 'Merry Christmas',
      windowId: 'christmas-2026',
    );
    var welcomes = 0;
    for (final (day, expected) in [(24, 1), (24, 1), (25, 2), (26, 3), (26, 3)]) {
      await _pump(
        tester,
        prefs,
        christmas,
        today: DateTime(2026, 12, day, 8),
        onFirstShown: () => welcomes++,
      );
      expect(welcomes, expected, reason: 'the ${day}th');
    }
  });

  testWidgets(
    'screen readers hear the words, without the emoji, as it arrives',
    (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, prefs, _anniversary);
      // The exact words: the emoji isn't read out.
      final node = tester.getSemantics(
        find.bySemanticsLabel('Happy anniversary'),
      );
      expect(node.hasFlag(SemanticsFlag.isLiveRegion), isTrue);
      handle.dispose();
    },
  );

  test('an ended space clears every greeting record from this phone', () async {
    SharedPreferences.setMockInitialValues({
      'chat_pattern_greeted_rel-1_anniversary-2026-12-09_2026-12-09': true,
      'chat_pattern_greeted_rel-1_milestone-100': true,
      'chat_seasons': ['newYear'],
    });
    await clearChatPatternGreetings();
    final after = await SharedPreferences.getInstance();
    expect(after.getKeys(), {'chat_seasons'});
  });
}
