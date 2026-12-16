import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/invites/presentation/game_composer_bar.dart';
import 'package:attune/features/games/invites/services/game_invite_service.dart';
import 'package:attune/features/games/invites/state/game_invite_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class _FakeInviteGateway implements GameInviteGateway {
  final List<String> keys = [];
  final List<String> gameTypes = [];
  final List<String> relationshipIds = [];
  final List<String> accepted = [];
  final List<String> declined = [];

  /// Fails the first create only, so a retry can be observed.
  bool failFirstCreate = false;
  GameInviteApiError? failWith;

  @override
  Future<GameInvite> create({
    required String relationshipId,
    required String gameType,
    required String idempotencyKey,
    String tone = 'connecting',
  }) async {
    keys.add(idempotencyKey);
    gameTypes.add(gameType);
    relationshipIds.add(relationshipId);
    if (failFirstCreate && keys.length == 1) {
      throw const GameInviteApiError(
        code: 'NETWORK',
        message: 'Slow down a moment.',
      );
    }
    final error = failWith;
    if (error != null) throw error;
    return GameInvite(sessionId: 'session-${keys.length}', existing: false);
  }

  @override
  Future<void> accept(String sessionId) async => accepted.add(sessionId);

  @override
  Future<void> decline(String sessionId) async => declined.add(sessionId);
}

void main() {
  ProviderContainer harness(_FakeInviteGateway gateway) {
    final container = ProviderContainer(
      overrides: [gameInviteGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('the composer', () {
    test('staging a game sends nothing', () async {
      // The whole point of the composer. Picking a game used to create
      // the session on the spot, so glancing at the catalogue posted a
      // card that could not be taken back.
      final gateway = _FakeInviteGateway();
      final container = harness(gateway);

      container.read(gameComposerProvider('r1').notifier).stage('mirror');

      expect(container.read(gameComposerProvider('r1')).isStaged, isTrue);
      expect(container.read(gameComposerProvider('r1')).gameType, 'mirror');
      expect(gateway.keys, isEmpty, reason: 'staging reached the server');
    });

    test('cancelling leaves no trace', () async {
      final gateway = _FakeInviteGateway();
      final container = harness(gateway);
      final notifier =
          container.read(gameComposerProvider('r1').notifier)
            ..stage('mirror')
            ..cancel();

      expect(container.read(gameComposerProvider('r1')).isStaged, isFalse);
      expect(gateway.keys, isEmpty);
      expect(notifier, isNotNull);
    });

    test('sending creates the invitation and clears the composer', () async {
      final gateway = _FakeInviteGateway();
      final container = harness(gateway);
      final notifier = container.read(gameComposerProvider('r1').notifier)
        ..stage('scenario');

      final sessionId = await notifier.send();

      expect(sessionId, 'session-1');
      expect(gateway.gameTypes, ['scenario']);
      expect(container.read(gameComposerProvider('r1')).isStaged, isFalse);
    });

    test(
      'a failed send keeps its key so a retry is the same request',
      () async {
        // Checklist 1.1 / 2.18. A send whose response was dropped may well
        // have created the invitation; a fresh key on the second tap posts
        // a SECOND card for a player who thinks they sent one.
        final gateway = _FakeInviteGateway()..failFirstCreate = true;
        final container = harness(gateway);
        final notifier = container.read(gameComposerProvider('r1').notifier)
          ..stage('mirror');

        expect(await notifier.send(), isNull);
        expect(await notifier.send(), isNotNull);

        expect(gateway.keys, hasLength(2));
        expect(
          gateway.keys[1],
          gateway.keys[0],
          reason: 'the retry sent a second invitation',
        );
      },
    );

    test(
      'a failed send keeps the game staged, with a readable reason',
      () async {
        final gateway = _FakeInviteGateway()..failFirstCreate = true;
        final container = harness(gateway);
        final notifier = container.read(gameComposerProvider('r1').notifier)
          ..stage('mirror');
        await notifier.send();

        final state = container.read(gameComposerProvider('r1'));
        expect(state.isStaged, isTrue, reason: 'the player lost their game');
        expect(state.sending, isFalse);
        expect(state.errorMessage, 'Slow down a moment.');
      },
    );

    test('an unexpected failure never shows the raw exception', () async {
      // Checklist 2.4 / 5.5: a thrown object can carry connection strings
      // and row contents.
      final gateway = _FakeInviteGateway();
      final container = harness(gateway);
      final notifier = container.read(gameComposerProvider('r1').notifier)
        ..stage('mirror');
      gateway.failWith = null;

      // A non-GameInviteApiError: the generic catch must own it.
      final broken = _ThrowingGateway();
      final container2 = ProviderContainer(
        overrides: [gameInviteGatewayProvider.overrideWithValue(broken)],
      );
      addTearDown(container2.dispose);
      final notifier2 = container2.read(gameComposerProvider('r1').notifier)
        ..stage('mirror');
      await notifier2.send();

      final shown = container2.read(gameComposerProvider('r1'));
      // The composer says "Could not send. Check your connection." for it,
      // from the language files; the raw exception is never kept.
      expect(shown.problem, GameComposerProblem.couldNotSend);
      expect(shown.errorMessage, isNull);
      expect(notifier, isNotNull);
    });

    test('staging a different game does not reuse the last key', () async {
      // A key belongs to one game. Carried over, the server would hand
      // back the previous game or refuse the mismatch.
      final gateway = _FakeInviteGateway()..failFirstCreate = true;
      final container = harness(gateway);
      final notifier = container.read(gameComposerProvider('r1').notifier)
        ..stage('mirror');
      await notifier.send();

      notifier.stage('scenario');
      await notifier.send();

      expect(gateway.keys, hasLength(2));
      expect(gateway.keys[1], isNot(gateway.keys[0]));
      expect(gateway.gameTypes, ['mirror', 'scenario']);
    });

    test('a game staged in one chat never appears in another', () async {
      // The composer was a single global instance, so a game staged
      // while looking at one partner turned up in the next conversation
      // opened -- and Send would have invited the WRONG PERSON, because
      // the relationship comes from the screen, not the staged game.
      final gateway = _FakeInviteGateway();
      final container = harness(gateway);

      container.read(gameComposerProvider('r1').notifier).stage('mirror');

      expect(container.read(gameComposerProvider('r1')).gameType, 'mirror');
      expect(
        container.read(gameComposerProvider('r2')).gameType,
        isNull,
        reason: 'a staged game leaked into another conversation',
      );
    });

    test('sending invites the conversation it was staged in', () async {
      final gateway = _FakeInviteGateway();
      final container = harness(gateway);
      final notifier = container.read(gameComposerProvider('r2').notifier)
        ..stage('mirror');

      await notifier.send();

      expect(gateway.relationshipIds, ['r2']);
    });

    test('a send already in flight is not sent twice', () async {
      final gateway = _FakeInviteGateway();
      final container = harness(gateway);
      final notifier = container.read(gameComposerProvider('r1').notifier)
        ..stage('mirror');

      await Future.wait([notifier.send(), notifier.send()]);

      expect(gateway.keys, hasLength(1));
    });
  });

  group('the composer bar', () {
    Widget host(
      _FakeInviteGateway gateway, {
      required String gameType,
      VoidCallback? onCancel,
      Key? payloadKey,
    }) => ProviderScope(
      overrides: [gameInviteGatewayProvider.overrideWithValue(gateway)],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (context, _) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: GameComposerBar(
                  relationshipId: 'r1',
                  gameType: gameType,
                  onCancel: onCancel ?? () {},
                  payloadKey: payloadKey,
                ),
              ),
            ),
      ),
    );

    testWidgets('shows the game it is about to send', (tester) async {
      // What you are about to send should look like what will be sent:
      // the same card, the same name, on the sender bubble's colour.
      await tester.pumpWidget(host(_FakeInviteGateway(), gameType: 'mirror'));
      await tester.pumpAndSettle();

      expect(find.text('Mirror'), findsOneWidget);
      expect(find.text('Invite them to play'), findsOneWidget);
    });

    testWidgets('exposes the staged card as a measurable flight source', (
      tester,
    ) async {
      final payloadKey = GlobalKey();
      await tester.pumpWidget(
        host(_FakeInviteGateway(), gameType: 'mirror', payloadKey: payloadKey),
      );
      await tester.pumpAndSettle();

      final rect = tester.getRect(find.byKey(payloadKey));
      expect(rect.width, greaterThan(240));
      expect(rect.height, greaterThan(0));
      expect(
        find.descendant(
          of: find.byKey(payloadKey),
          matching: find.text('Mirror'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('every invitable game renders a name, not a fallback', (
      tester,
    ) async {
      // A game whose type is missing from the display map would show a
      // title-cased id ("Snakes And Ladders") or worse, and the composer
      // is the first place anyone would see it.
      const expected = {
        'this_or_that': 'This or That',
        'truth_or_dare': 'Truth or Dare',
        '36_questions': '36 Questions',
        'mirror': 'Mirror',
        'sliding_scale': 'Sliding Scale',
        'scenario': 'Scenario',
        'love_map': 'Love Map',
        'paint_ball': 'Paint Ball',
        'snakes_and_ladders': 'Snakes and Ladders',
        'word_hunt': 'Word Hunt',
        'chess': 'Chess',
        'pool': 'Pool',
      };

      // The composer only ever stages invitable games, so this covers
      // every game it can show.
      expect(expected.keys.toSet(), kInvitableGameTypes);

      for (final entry in expected.entries) {
        await tester.pumpWidget(
          host(_FakeInviteGateway(), gameType: entry.key),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(entry.value),
          findsOneWidget,
          reason: '${entry.key} did not render as "${entry.value}"',
        );
      }
    });

    testWidgets('removing the game is offered to a screen reader', (
      tester,
    ) async {
      // Send now lives on the composer below, because a send carries the
      // game AND any caption. What is left here is taking it back off.
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_FakeInviteGateway(), gameType: 'mirror'));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Remove game invitation'), findsOneWidget);
      expect(
        find.byIcon(Icons.send_rounded),
        findsNothing,
        reason: 'the bar still owns a send button',
      );
      handle.dispose();
    });

    testWidgets('removing the game unstages it', (tester) async {
      var cancels = 0;
      await tester.pumpWidget(
        host(
          _FakeInviteGateway(),
          gameType: 'mirror',
          onCancel: () => cancels++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(cancels, 1);
    });

    testWidgets('a failure is shown in the player\'s language', (tester) async {
      // Checklist 5.5: a code or an exception must never reach the bar.
      final gateway = _FakeInviteGateway()..failFirstCreate = true;
      await tester.pumpWidget(host(gateway, gameType: 'mirror'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(GameComposerBar)),
      );
      final notifier = container.read(gameComposerProvider('r1').notifier)
        ..stage('mirror');
      await notifier.send();
      await tester.pumpAndSettle();

      expect(find.text('Slow down a moment.'), findsOneWidget);
      expect(find.textContaining('NETWORK'), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
      // The game is still there to retry.
      expect(find.text('Mirror'), findsOneWidget);
    });
  });
}

class _ThrowingGateway implements GameInviteGateway {
  @override
  Future<GameInvite> create({
    required String relationshipId,
    required String gameType,
    required String idempotencyKey,
    String tone = 'connecting',
  }) async => throw StateError('connection to postgres://secret failed');

  @override
  Future<void> accept(String sessionId) async {}

  @override
  Future<void> decline(String sessionId) async {}
}
