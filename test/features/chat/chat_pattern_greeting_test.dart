import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/chat/presentation/widgets/chat_pattern_greeting.dart';
import 'package:attune/features/couple_profile/presentation/screens/together_since_screen.dart';
import 'package:attune/features/settings/data/chat_pattern_preference.dart';
import 'dart:ui' show SemanticsFlag;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
}) async {
  await tester.pumpWidget(
    ProviderScope(
      // A fresh scope each time: a restart of the app.
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (patternShown != null)
          chatPatternPreferenceProvider.overrideWith(
            (ref) => ChatPatternPreferenceNotifier.inMemory(patternShown),
          ),
      ],
      child: MaterialApp(
        navigatorObservers: [if (observer != null) observer],
        home: Scaffold(
          body: ChatPatternGreeting(choice: choice, relationshipId: 'rel-1'),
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
      prefs.getBool('chat_pattern_greeted_rel-1_anniversary-2026-12-09'),
      isTrue,
    );

    // Opened again (a restart): already greeted.
    await _pump(tester, prefs, _anniversary);
    expect(find.text('Happy anniversary 💛'), findsNothing);
  });

  testWidgets('the standard pattern has no greeting', (tester) async {
    await _pump(tester, prefs, ChatPatternChoice.standard);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('pattern off: no greeting, and it is not used up', (
    tester,
  ) async {
    await _pump(tester, prefs, _anniversary, patternShown: false);
    expect(find.text('Happy anniversary 💛'), findsNothing);
    expect(
      prefs.getBool('chat_pattern_greeted_rel-1_anniversary-2026-12-09'),
      isNull,
    );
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
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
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
      prefs.getBool('chat_pattern_greeted_rel-1_anniversary-2026-12-09'),
      isTrue,
    );

    // A rebuild with the same day keeps it up.
    await prefs.remove('chat_pattern_greeted_rel-1_anniversary-2026-12-09');
    await tester.pumpWidget(app(_anniversary));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Happy anniversary 💛'), findsOneWidget);
    expect(prefs.getKeys(), isEmpty, reason: 'written once per day');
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
      'chat_pattern_greeted_rel-1_anniversary-2026-12-09': true,
      'chat_pattern_greeted_rel-1_milestone-100': true,
      'chat_seasons': ['newYear'],
    });
    await clearChatPatternGreetings();
    final after = await SharedPreferences.getInstance();
    expect(after.getKeys(), {'chat_seasons'});
  });
}
