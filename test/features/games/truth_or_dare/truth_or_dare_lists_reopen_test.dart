import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_list_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/truth_or_dare_fakes.dart';

/// Past games and the prompt lists, left and opened again in one app run:
/// each list is kept for the app run, so each is read again when it opens.
void main() {
  setUpAll(loadGameTestFonts);

  const failed = 'Something went wrong. Go back and try again.';

  /// A page with a way into [screen], in one app run.
  Future<void> pumpOpener(
    WidgetTester tester,
    Widget Function() screen,
    List<Override> overrides,
  ) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        Builder(
          builder:
              (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed:
                        () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => screen()),
                        ),
                    child: const Text('open'),
                  ),
                ),
              ),
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: [
          currentUserIdProvider.overrideWithValue('user-a'),
          partnerNameProvider.overrideWith((_) async => 'Ama'),
          ...overrides,
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsNothing);
  }

  Future<void> leave(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  }

  group('past games', () {
    late List<Map<String, dynamic>> rows;
    late bool fails;
    late int reads;

    setUp(() {
      rows = [truthOrDareHistoryRow(id: 'h1', truths: 6)];
      fails = false;
      reads = 0;
    });

    List<Override> overrides() => [
      truthOrDareSessionHistoryProvider.overrideWith((_) async {
        reads++;
        if (fails) throw Exception('offline');
        return rows;
      }),
    ];

    testWidgets('a game finished while away is there when they open again', (
      tester,
    ) async {
      await pumpOpener(
        tester,
        () => const TruthOrDareHistoryScreen(),
        overrides(),
      );
      await open(tester);
      expect(find.text('Truths: 6'), findsOneWidget);
      expect(find.text('Truths: 3'), findsNothing);
      await leave(tester);

      rows = [truthOrDareHistoryRow(id: 'h2', truths: 3), ...rows];
      await open(tester);
      expect(find.text('Truths: 3'), findsOneWidget);
      expect(find.text('Truths: 6'), findsOneWidget);
    });

    testWidgets('a read that failed is read again on opening again', (
      tester,
    ) async {
      fails = true;
      await pumpOpener(
        tester,
        () => const TruthOrDareHistoryScreen(),
        overrides(),
      );
      await open(tester);
      expect(find.text(failed), findsOneWidget);
      final readsFirst = reads;
      await leave(tester);

      fails = false;
      await open(tester);
      expect(reads, greaterThan(readsFirst));
      expect(find.text(failed), findsNothing);
      expect(find.text('Truths: 6'), findsOneWidget);
    });
  });

  group('the prompt lists', () {
    late List<CustomTruthOrDareQuestion> mine;
    late List<CustomTruthOrDareQuestion> theirs;
    late bool fails;
    late int reads;

    setUp(() {
      mine = [customTruthOrDarePrompt(id: 'c1', content: 'My first prompt')];
      theirs = [
        customTruthOrDarePrompt(
          id: 'c9',
          userId: 'user-b',
          content: 'Ama\'s first prompt',
        ),
      ];
      fails = false;
      reads = 0;
    });

    List<Override> overrides() => [
      truthOrDareRepositoryProvider.overrideWithValue(
        MockTruthOrDareRepository(),
      ),
      myCustomTruthOrDareQuestionsProvider.overrideWith((_) async {
        reads++;
        if (fails) throw Exception('offline');
        return mine;
      }),
      partnerCustomTruthOrDareQuestionsProvider.overrideWith((_) async {
        if (fails) throw Exception('offline');
        return theirs;
      }),
    ];

    Future<void> showTheirs(WidgetTester tester) async {
      await tester.tap(find.text('Ama'));
      await tester.pumpAndSettle();
    }

    testWidgets('prompts written or shared while away are there when they '
        'open again, in both tabs', (tester) async {
      await pumpOpener(
        tester,
        () => const CustomTruthOrDareListScreen(),
        overrides(),
      );
      await open(tester);
      expect(find.text('My first prompt'), findsOneWidget);
      expect(find.text('My second prompt'), findsNothing);
      await showTheirs(tester);
      expect(find.text('Ama\'s first prompt'), findsOneWidget);
      expect(find.text('Ama\'s second prompt'), findsNothing);
      await leave(tester);

      mine = [
        ...mine,
        customTruthOrDarePrompt(id: 'c2', content: 'My second prompt'),
      ];
      theirs = [
        ...theirs,
        customTruthOrDarePrompt(
          id: 'c10',
          userId: 'user-b',
          content: 'Ama\'s second prompt',
        ),
      ];
      await open(tester);
      expect(find.text('My first prompt'), findsOneWidget);
      expect(find.text('My second prompt'), findsOneWidget);
      await showTheirs(tester);
      expect(find.text('Ama\'s first prompt'), findsOneWidget);
      expect(find.text('Ama\'s second prompt'), findsOneWidget);
    });

    testWidgets('a read that failed is read again on opening again', (
      tester,
    ) async {
      fails = true;
      await pumpOpener(
        tester,
        () => const CustomTruthOrDareListScreen(),
        overrides(),
      );
      await open(tester);
      expect(find.text(failed), findsOneWidget);
      await showTheirs(tester);
      expect(find.text(failed), findsOneWidget);
      final readsFirst = reads;
      await leave(tester);

      fails = false;
      await open(tester);
      expect(reads, greaterThan(readsFirst));
      expect(find.text(failed), findsNothing);
      expect(find.text('My first prompt'), findsOneWidget);
      await showTheirs(tester);
      expect(find.text(failed), findsNothing);
      expect(find.text('Ama\'s first prompt'), findsOneWidget);
    });
  });
}
