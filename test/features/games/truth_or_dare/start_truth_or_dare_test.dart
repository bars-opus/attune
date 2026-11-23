import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/truth_or_dare/presentation/start_truth_or_dare.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import 'support/truth_or_dare_fakes.dart';

/// A button that starts a game in [tone] and keeps what came back.
class _Starter extends ConsumerWidget {
  const _Starter({required this.tone, required this.results});

  final String tone;
  final List<String?> results;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () async {
            results.add(await startTruthOrDare(context, ref, tone: tone));
          },
          child: const Text('start'),
        ),
      ),
    );
  }
}

const String _intimateQuestion =
    'This tone contains adult content intended for committed couples. Your '
    'partner will need to confirm before the game starts.';

void main() {
  late MockTruthOrDareRepository repository;
  late List<String?> results;

  /// How many relationship reads fail before one answers.
  late int relationshipFailures;
  late int relationshipReads;

  setUp(() {
    repository = MockTruthOrDareRepository();
    results = [];
    relationshipFailures = 0;
    relationshipReads = 0;
    createSessionAnswers(repository);
  });

  Future<void> pumpStarter(
    WidgetTester tester, {
    required String tone,
    String? relationshipId = 'rel-1',
    ThemeData? theme,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        home: _Starter(tone: tone, results: results),
        prefs: await testPrefs(),
        theme: theme,
        overrides: truthOrDareOverrides(
          repository: repository,
          relationshipId: () {
            relationshipReads++;
            if (relationshipReads <= relationshipFailures) {
              throw Exception('offline');
            }
            return relationshipId;
          },
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tapStart(WidgetTester tester) async {
    await tester.tap(find.text('start'));
    await tester.pumpAndSettle();
  }

  testWidgets('starts a game in the tone asked for and returns its id', (
    tester,
  ) async {
    await pumpStarter(tester, tone: 'playful');
    await tapStart(tester);

    expect(results, ['new-session']);
    expect(createdTones(repository), ['playful']);
    // Playful asks nobody anything first. The control is 'Intimate asks
    // first, and Cancel starts nothing', where the question shows.
    expect(find.text('Intimate tone'), findsNothing);
  });

  testWidgets('Intimate asks first, and Cancel starts nothing', (tester) async {
    await pumpStarter(tester, tone: 'intimate');
    await tapStart(tester);

    expect(find.text('Intimate tone'), findsOneWidget);
    expect(find.text(_intimateQuestion), findsOneWidget);
    expect(results, isEmpty, reason: 'nothing is decided until they answer');

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Intimate tone'), findsNothing);
    expect(results, [null]);
    verifyNoSessionCreated(repository);
  });

  testWidgets('Intimate continues after "Yes, set Intimate"', (tester) async {
    await pumpStarter(tester, tone: 'intimate');
    await tapStart(tester);
    expect(find.text('Intimate tone'), findsOneWidget);

    await tester.tap(find.text('Yes, set Intimate'));
    await tester.pumpAndSettle();

    expect(results, ['new-session']);
    expect(createdTones(repository), ['intimate']);
  });

  testWidgets('the Intimate question is readable in a light app', (
    tester,
  ) async {
    // Asked over a game, whose screens are dark whatever the app is doing:
    // the dialog is in the game's dark theme, and every word on it reads.
    await pumpStarter(tester, tone: 'intimate', theme: AppTheme.lightTheme);
    await tapStart(tester);

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    // The control: the page it was asked from is light.
    expect(
      Theme.of(tester.element(find.text('start'))).brightness,
      Brightness.light,
    );
    expect(Theme.of(tester.element(dialog)).brightness, Brightness.dark);

    final surface =
        tester
            .widget<Material>(
              find
                  .descendant(of: dialog, matching: find.byType(Material))
                  .first,
            )
            .color!;
    const words = [
      'Intimate tone',
      _intimateQuestion,
      'Cancel',
      'Yes, set Intimate',
    ];
    expect(words, isNotEmpty);
    for (final text in words) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
      final ink = paragraph.text.style!.color!;
      expect(
        contrast(Color.alphaBlend(ink, surface), surface),
        greaterThanOrEqualTo(4.5),
        reason: text,
      );
    }
  });

  testWidgets('with no relationship it explains and starts nothing', (
    tester,
  ) async {
    await pumpStarter(tester, tone: 'playful', relationshipId: null);
    await tapStart(tester);

    expect(
      find.text('Games unlock only for an active relationship.'),
      findsOneWidget,
    );
    expect(results, [null]);
    // The control is 'starts a game in the tone asked for and returns its
    // id', where a relationship lets the same tap start one.
    verifyNoSessionCreated(repository);
  });

  testWidgets('a failed relationship read is shown and read again next time', (
    tester,
  ) async {
    relationshipFailures = 1;
    await pumpStarter(tester, tone: 'playful');
    await tapStart(tester);

    expect(tester.takeException(), isNull);
    expect(
      find.text('Could not start Truth or Dare right now.'),
      findsOneWidget,
    );
    expect(results, [null]);
    verifyNoSessionCreated(repository);

    // The control that the failed read is not kept: a provider that
    // remembered its error would fail every tap from here on.
    await tapStart(tester);

    expect(relationshipReads, 2);
    expect(results, [null, 'new-session']);
    expect(createdTones(repository), ['playful']);
  });

  testWidgets('a second game in the same tone is a new game', (tester) async {
    // Review Focus 1. The create provider is cached by relationship and
    // tone for the whole app run: read again without being dropped, it
    // hands back the first game.
    createSessionAnswers(repository, ids: ['first-session', 'second-session']);
    await pumpStarter(tester, tone: 'playful');

    await tapStart(tester);
    expect(results, ['first-session']);

    await tapStart(tester);

    expect(results, ['first-session', 'second-session']);
    expect(createdTones(repository), ['playful', 'playful']);
  });

  testWidgets('a failed start can be tried again', (tester) async {
    var calls = 0;
    when(
      () => repository.createSession(
        relationshipId: any(named: 'relationshipId'),
        initiatorId: any(named: 'initiatorId'),
        tone: any(named: 'tone'),
        idempotencyKey: any(named: 'idempotencyKey'),
      ),
    ).thenAnswer((invocation) async {
      calls++;
      if (calls == 1) throw Exception('offline');
      return truthOrDareSession(id: 'new-session', status: 'invited');
    });
    await pumpStarter(tester, tone: 'playful');

    await tapStart(tester);
    expect(
      find.text('Could not start Truth or Dare right now.'),
      findsOneWidget,
    );
    expect(results, [null]);

    await tapStart(tester);

    expect(results, [null, 'new-session']);
    expect(createdTones(repository), ['playful', 'playful']);
  });
}
