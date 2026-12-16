// Platform phase 5, task 8: a tapped game push opens that game, once; the hub
// when the game cannot be told. A "Your move" push shows no banner over the
// game it is about. The session in front is read from the router's top page.
import 'dart:async';
import 'dart:io';

import 'package:attune/app/routing/app_router.dart';
import 'package:attune/app/routing/routing_notifier.dart';
import 'package:attune/features/auth/providers/auth_provider.dart'
    show currentUserProvider;
import 'package:attune/features/games/platform/game_push.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    show supabaseClientProvider;
import 'package:attune/features/safety/presentation/safety_lock_controller.dart'
    show SafetyLockState, safetyLockSeedProvider;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show PostgrestFilterBuilder, SupabaseClient, User;

import 'support/game_test_support.dart';
import 'support/route_recorder.dart';

/// A session route the tests stand in for: `opened:<name>:<detail>`, where
/// detail is `<relationshipId>?session=<session>` for a route that carries
/// the session in its query, else `extra`.
class _GameStandIn extends StatelessWidget {
  const _GameStandIn(this.name, this.state);

  final String name;
  final GoRouterState state;

  @override
  Widget build(BuildContext context) {
    final relationship = state.pathParameters['relationshipId'];
    final detail =
        relationship != null
            ? '$relationship?session=${state.uri.queryParameters['session']}'
            : state.extra?.toString() ?? '';
    return Scaffold(
      appBar: AppBar(),
      body: Center(child: Text('opened:$name:$detail')),
    );
  }
}

GoRoute _game(String name, String path) => GoRoute(
  path: path,
  name: name,
  builder: (context, state) => _GameStandIn(name, state),
);

/// Whoever is signed in; set to null to sign out.
final _signedIn = StateProvider<User?>(
  (_) => User(
    id: 'u1',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-12-01T00:00:00Z',
  ),
);

/// Quick exit's decoy, as the app's router has it.
const String _decoy = 'neutralScreen';

/// The page a tap can come from, and that can be closed under it.
const String _tapPage = 'tapPage';

class _Host {
  late BuildContext home;
  BuildContext? tapPage;
  final List<String> asked = [];

  /// Taken once mounted: the first page's context is rebuilt by a `go`.
  late final GoRouter router;

  /// The router's navigator: where the app's notification taps come from.
  BuildContext get navigator =>
      router.routerDelegate.navigatorKey.currentContext!;

  int get depth => router.routerDelegate.currentConfiguration.matches.length;

  /// The names of the router's pages, bottom to top.
  List<String?> get pages => [
    for (final match in router.routerDelegate.currentConfiguration.matches)
      switch (match.route) {
        GoRoute(:final name) => name,
        _ => null,
      },
  ];
}

Future<_Host> _pump(
  WidgetTester tester, {
  Future<GamePushSession?> Function(String sessionId)? read,
}) async {
  useSurface(tester, phone);
  final host = _Host();
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    gameRouterHost(
      prefs: await testPrefs(),
      home: Builder(
        builder: (context) {
          host.home = context;
          return const Scaffold(body: Center(child: Text('the first page')));
        },
      ),
      overrides: [
        safetyLockSeedProvider.overrideWithValue(SafetyLockState.open),
        currentUserProvider.overrideWith((ref) => ref.watch(_signedIn)),
        gamePushSessionReadProvider.overrideWithValue((sessionId) {
          host.asked.add(sessionId);
          if (read == null) {
            throw StateError('no read expected');
          }
          return read(sessionId);
        }),
      ],
      routes: [
        GoRoute(
          path: RouteNames.neutralScreen,
          name: _decoy,
          builder: (_, __) => const Scaffold(body: Text('DECOY')),
        ),
        _game('truthOrDareSessionRouter', '/stand-in/truth-or-dare'),
        _game('thirtySixSession', '/stand-in/thirty-six'),
        _game('snakesGame', '/games/snakes/:relationshipId'),
        _game('wordHuntGame', '/games/word-hunt/:relationshipId'),
        _game('chessGame', '/games/chess/:relationshipId'),
        _game('poolGame', '/games/pool/:relationshipId'),
        GoRoute(
          path: '/stand-in/tap-page',
          name: _tapPage,
          builder:
              (context, state) => Builder(
                builder: (c) {
                  host.tapPage = c;
                  return const Scaffold(body: Text('the tap page'));
                },
              ),
        ),
      ],
    ),
  );
  await tester.pumpAndSettle();
  host.router = GoRouter.of(host.home);
  return host;
}

/// Pushes [name] carrying session [session] the way openGameRoute does.
void _pushSession(GoRouter router, String name, String session) {
  switch (name) {
    case 'snakesGame':
    case 'wordHuntGame':
    case 'chessGame':
    case 'poolGame':
      unawaited(
        router.pushNamed(
          name,
          pathParameters: {'relationshipId': 'r1'},
          queryParameters: {'session': session},
        ),
      );
    default:
      unawaited(router.pushNamed(name, extra: session));
  }
}

Map<String, dynamic> _push(String session, {String type = 'game_turn'}) => {
  'type': type,
  'session_id': session,
  'relationship_id': 'r1',
};

/// Each of the seven games, its game_type, and what opens for session s1.
const List<({String gameType, String shown})> _fiveGames = [
  (gameType: 'this_or_that', shown: 'opened:thisOrThatSessionRouter:s1'),
  (gameType: 'truth_or_dare', shown: 'opened:truthOrDareSessionRouter:s1'),
  (gameType: '36_questions', shown: 'opened:thirtySixSession:s1'),
  (gameType: 'word_hunt', shown: 'opened:wordHuntGame:r1?session=s1'),
  (gameType: 'snakes_and_ladders', shown: 'opened:snakesGame:r1?session=s1'),
  (gameType: 'chess', shown: 'opened:chessGame:r1?session=s1'),
  (gameType: 'pool', shown: 'opened:poolGame:r1?session=s1'),
];

void main() {
  group('the session in front', () {
    // How the stack is built, then the session the top page names.
    final rows =
        <({String label, void Function(GoRouter) build, String? inFront})>[
          (
            label: 'This or That, extra',
            build: (r) => _pushSession(r, 'thisOrThatSessionRouter', 's1'),
            inFront: 's1',
          ),
          (
            label: 'Truth or Dare, extra',
            build: (r) => _pushSession(r, 'truthOrDareSessionRouter', 's1'),
            inFront: 's1',
          ),
          (
            label: '36 Questions, extra',
            build: (r) => _pushSession(r, 'thirtySixSession', 's1'),
            inFront: 's1',
          ),
          (
            label: 'Snakes and Ladders, ?session=',
            build: (r) => _pushSession(r, 'snakesGame', 's1'),
            inFront: 's1',
          ),
          (
            label: 'Word Hunt, ?session=',
            build: (r) => _pushSession(r, 'wordHuntGame', 's1'),
            inFront: 's1',
          ),
          (
            label: 'Snakes and Ladders opened with no session',
            build:
                (r) => unawaited(
                  r.pushNamed(
                    'snakesGame',
                    pathParameters: {'relationshipId': 'r1'},
                  ),
                ),
            inFront: null,
          ),
          (
            label: 'a game landing page',
            build:
                (r) => unawaited(
                  r.pushNamed(
                    'gameLanding',
                    pathParameters: {'gameType': 'this_or_that'},
                  ),
                ),
            inFront: null,
          ),
          (
            label: 'the first page, nothing pushed',
            build: (r) {},
            inFront: null,
          ),
          (
            label: 'a session route UNDER another page',
            build: (r) {
              _pushSession(r, 'thisOrThatSessionRouter', 's1');
              unawaited(r.pushNamed('communityFeed'));
            },
            inFront: null,
          ),
          (
            label: 'a session route over another session route',
            build: (r) {
              _pushSession(r, 'thisOrThatSessionRouter', 's1');
              _pushSession(r, 'wordHuntGame', 's2');
            },
            inFront: 's2',
          ),
          (
            label: 'a game the hub replaced (Back to games\' replace)',
            build: (r) {
              _pushSession(r, 'snakesGame', 's1');
              unawaited(r.pushReplacementNamed('gamesHub'));
            },
            inFront: null,
          ),
          (
            label: 'a game that replaced another page',
            build: (r) {
              unawaited(r.pushNamed('communityFeed'));
              unawaited(
                r.pushReplacementNamed(
                  'wordHuntGame',
                  pathParameters: {'relationshipId': 'r1'},
                  queryParameters: {'session': 's3'},
                ),
              );
            },
            inFront: 's3',
          ),
          (
            label: 'a game reached by go, not push',
            build:
                (r) => r.goNamed(
                  'wordHuntGame',
                  pathParameters: {'relationshipId': 'r1'},
                  queryParameters: {'session': 's4'},
                ),
            inFront: 's4',
          ),
        ];

    testWidgets('each page names its session, read from the top page', (
      tester,
    ) async {
      expect(rows, isNotEmpty);
      final host = await _pump(tester);
      for (final row in rows) {
        host.router.go('/');
        await tester.pumpAndSettle();
        expect(host.depth, 1, reason: row.label);
        row.build(host.router);
        await tester.pumpAndSettle();
        expect(gameSessionInFront(host.router), row.inFront, reason: row.label);
      }
      // Positive control on the outer uri: a pushed game leaves it on '/',
      // so a reading of it would have answered null above.
      host.router.go('/');
      await tester.pumpAndSettle();
      _pushSession(host.router, 'snakesGame', 's1');
      await tester.pumpAndSettle();
      expect(host.router.routerDelegate.currentConfiguration.uri.path, '/');
      expect(gameSessionInFront(host.router), 's1');
    });

    test('the five session routes and the hub are the app router\'s names', () {
      final router = createAppRouter(RoutingNotifier());
      addTearDown(router.dispose);
      for (final name in const [
        'thisOrThatSessionRouter',
        'truthOrDareSessionRouter',
        'thirtySixSession',
        'gamesHub',
      ]) {
        expect(() => router.namedLocation(name), returnsNormally, reason: name);
      }
      for (final name in const ['snakesGame', 'wordHuntGame']) {
        expect(
          router.namedLocation(
            name,
            pathParameters: {'relationshipId': 'r1'},
            queryParameters: {'session': 's1'},
          ),
          endsWith('/r1?session=s1'),
          reason: name,
        );
      }
    });
  });

  group('the banner', () {
    testWidgets('only a game_turn push about the game in front is hidden', (
      tester,
    ) async {
      final host = await _pump(tester);
      // The hub in front: nothing is about it.
      unawaited(host.router.pushNamed('gamesHub'));
      await tester.pumpAndSettle();
      expect(gamePushIsForGameInFront(_push('s1'), host.router), isFalse);

      _pushSession(host.router, 'thisOrThatSessionRouter', 's1');
      await tester.pumpAndSettle();
      expect(gamePushIsForGameInFront(_push('s1'), host.router), isTrue);
      expect(gamePushIsForGameInFront(_push('s2'), host.router), isFalse);
      expect(
        gamePushIsForGameInFront(_push('s1', type: 'new_message'), host.router),
        isFalse,
      );
      // Only "Your move" hides: an invitation or a reminder about the game
      // in front still shows.
      for (final type in const ['game_invite', 'game_reminder']) {
        expect(
          gamePushIsForGameInFront(_push('s1', type: type), host.router),
          isFalse,
          reason: type,
        );
      }
      expect(gamePushIsForGameInFront(null, host.router), isFalse);
      expect(
        gamePushIsForGameInFront({
          'type': 'game_turn',
          'session_id': 1,
        }, host.router),
        isFalse,
      );
      expect(
        gamePushIsForGameInFront({
          'type': 'game_turn',
          'session_id': '',
        }, host.router),
        isFalse,
      );

      // s2 in front: the push about s1 shows.
      _pushSession(host.router, 'wordHuntGame', 's2');
      await tester.pumpAndSettle();
      expect(gamePushIsForGameInFront(_push('s1'), host.router), isFalse);
      expect(gamePushIsForGameInFront(_push('s2'), host.router), isTrue);
    });
  });

  testWidgets('a tapped push opens that game over what was open', (
    tester,
  ) async {
    final host = await _pump(
      tester,
      read: (_) async => (gameType: 'snakes_and_ladders', relationshipId: 'r1'),
    );
    unawaited(host.router.pushNamed('communityFeed'));
    await tester.pumpAndSettle();

    await openGameFromPush(host.navigator, _push('s1'));
    await tester.pumpAndSettle();

    expect(host.asked, ['s1']);
    expect(find.text('opened:snakesGame:r1?session=s1'), findsOneWidget);
    expect(host.pages, [null, 'communityFeed', 'snakesGame']);

    // The system back: the page that was open before.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('opened:communityFeed:'), findsOneWidget);
    expect(host.pages, [null, 'communityFeed']);
  });

  testWidgets('each of the seven games opens on its session route', (
    tester,
  ) async {
    expect(_fiveGames, hasLength(7));

    for (final game in _fiveGames) {
      final host = await _pump(
        tester,
        read: (_) async => (gameType: game.gameType, relationshipId: 'r1'),
      );
      await openGameFromPush(host.navigator, _push('s1'));
      await tester.pumpAndSettle();
      expect(find.text(game.shown), findsOneWidget, reason: game.gameType);
      expect(host.depth, 2, reason: game.gameType);
      expect(gameSessionInFront(host.router), 's1', reason: game.gameType);
    }
  });

  testWidgets('a push for the game already in front opens nothing', (
    tester,
  ) async {
    final host = await _pump(
      tester,
      read: (_) async => (gameType: 'this_or_that', relationshipId: 'r1'),
    );
    _pushSession(host.router, 'thisOrThatSessionRouter', 's1');
    await tester.pumpAndSettle();
    final before = host.depth;

    await openGameFromPush(host.navigator, _push('s1'));
    await tester.pumpAndSettle();
    expect(host.depth, before);
    expect(host.asked, isEmpty);

    // Control: a push about another session is read, and opens it.
    await openGameFromPush(host.navigator, _push('s2'));
    await tester.pumpAndSettle();
    expect(host.asked, ['s2']);
    expect(host.depth, before + 1);
    expect(gameSessionInFront(host.router), 's2');
  });

  testWidgets('the game opened while the read was in flight is not opened '
      'twice', (tester) async {
    final read = Completer<GamePushSession?>();
    final host = await _pump(tester, read: (_) => read.future);

    final tap = openGameFromPush(host.navigator, _push('s1'));
    await tester.pump();
    expect(host.asked, ['s1']);

    // The player opens the same game from its chat card meanwhile.
    _pushSession(host.router, 'thisOrThatSessionRouter', 's1');
    await tester.pumpAndSettle();
    expect(host.pages, [null, 'thisOrThatSessionRouter']);

    read.complete((gameType: 'this_or_that', relationshipId: 'r1'));
    await tap;
    await tester.pumpAndSettle();
    expect(host.pages, [null, 'thisOrThatSessionRouter']);
    expect(gameSessionInFront(host.router), 's1');
  });

  testWidgets('a session this account cannot read opens the hub', (
    tester,
  ) async {
    // Null: the session belongs to another account, or is gone.
    final host = await _pump(tester, read: (_) async => null);
    await openGameFromPush(host.navigator, _push('s1'));
    await tester.pumpAndSettle();
    expect(host.asked, ['s1']);
    expect(find.text('opened:gamesHub:'), findsOneWidget);
    expect(host.pages, [null, 'gamesHub']);
    expect(gameSessionInFront(host.router), isNull);
  });

  testWidgets('a read that fails opens the hub, and throws nothing', (
    tester,
  ) async {
    final host = await _pump(
      tester,
      read: (_) async => throw Exception('network down'),
    );
    await expectLater(openGameFromPush(host.navigator, _push('s1')), completes);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(host.asked, ['s1']);
    expect(find.text('opened:gamesHub:'), findsOneWidget);
    expect(host.pages, [null, 'gamesHub']);
  });

  testWidgets('a game type this build does not know opens the hub', (
    tester,
  ) async {
    final host = await _pump(
      tester,
      read: (_) async => (gameType: 'a_game_from_later', relationshipId: 'r1'),
    );
    await openGameFromPush(host.navigator, _push('s1'));
    await tester.pumpAndSettle();
    expect(host.asked, ['s1']);
    expect(host.pages, [null, 'gamesHub']);
  });

  testWidgets('a push with no session opens the hub', (tester) async {
    final host = await _pump(tester);
    for (final data in <Map<String, dynamic>?>[
      {'type': 'game_turn'},
      {'type': 'game_turn', 'session_id': ''},
      {'type': 'game_turn', 'session_id': 7},
      null,
    ]) {
      host.router.go('/');
      await tester.pumpAndSettle();
      await openGameFromPush(host.navigator, data);
      await tester.pumpAndSettle();
      expect(host.pages, [null, 'gamesHub'], reason: '$data');
    }
    expect(host.asked, isEmpty);
  });

  testWidgets('a game that has since ended still opens its own route', (
    tester,
  ) async {
    // The read answers the type whatever the status: the game's own router
    // draws how it ended.
    const rows = {
      's1': {
        'game_type': 'word_hunt',
        'relationship_id': 'r1',
        'status': 'completed',
      },
    };
    final host = await _pump(
      tester,
      read: (id) async {
        final row = rows[id];
        if (row == null) return null;
        return (
          gameType: row['game_type']!,
          relationshipId: row['relationship_id']!,
        );
      },
    );
    await openGameFromPush(host.navigator, _push('s1', type: 'game_turn'));
    await tester.pumpAndSettle();
    expect(find.text('opened:wordHuntGame:r1?session=s1'), findsOneWidget);

    // And the read itself asks for the type, by id, and filters on nothing
    // else (no status).
    final source =
        File('lib/features/games/platform/game_push.dart').readAsStringSync();
    expect(source, contains(".select('game_type, relationship_id')"));
    expect(source, contains(".eq('id', sessionId)"));
    expect(RegExp(r'\.eq\(').allMatches(source), hasLength(1));
    expect(source, isNot(contains("'status'")));
  });

  testWidgets('a context that has gone by the time the read answers opens '
      'nothing and throws nothing', (tester) async {
    final read = Completer<GamePushSession?>();
    final host = await _pump(tester, read: (_) => read.future);
    unawaited(host.router.pushNamed(_tapPage));
    await tester.pumpAndSettle();
    final tapContext = host.tapPage!;

    final tap = openGameFromPush(tapContext, _push('s1'));
    await tester.pump();
    expect(host.asked, ['s1']);

    host.router.pop();
    await tester.pumpAndSettle();
    expect(tapContext.mounted, isFalse);

    read.complete((gameType: 'snakes_and_ladders', relationshipId: 'r1'));
    await expectLater(tap, completes);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(host.pages, [null]);
  });

  group('quick exit and sign-out', () {
    Future<void> settleTap(WidgetTester tester, Future<void> tap) async {
      await expectLater(tap, completes);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    for (final answer in const ['a game', 'nothing']) {
      testWidgets('quick exit while the read is in flight ($answer): the '
          'decoy stays in front, nothing is pushed over it', (tester) async {
        final read = Completer<GamePushSession?>();
        final host = await _pump(tester, read: (_) => read.future);
        final tap = openGameFromPush(host.navigator, _push('s1'));
        await tester.pump();
        expect(host.asked, ['s1']);

        host.router.goNamed(_decoy); // quick exit
        await tester.pumpAndSettle();
        expect(host.pages, [_decoy]);

        read.complete(
          answer == 'a game'
              ? (gameType: 'snakes_and_ladders', relationshipId: 'r1')
              : null,
        );
        await settleTap(tester, tap);
        expect(host.pages, [_decoy]);
        expect(find.text('DECOY').hitTestable(), findsOneWidget);
      });
    }

    testWidgets('quick exit before the tap: nothing opens, nothing is read', (
      tester,
    ) async {
      final host = await _pump(
        tester,
        read:
            (_) async => (gameType: 'snakes_and_ladders', relationshipId: 'r1'),
      );
      host.router.goNamed(_decoy);
      await tester.pumpAndSettle();

      await settleTap(tester, openGameFromPush(host.navigator, _push('s1')));
      expect(host.pages, [_decoy]);
      expect(host.asked, isEmpty);
      // Nor the hub, for a push with no session.
      await settleTap(tester, openGameFromPush(host.navigator, null));
      expect(host.pages, [_decoy]);
    });

    testWidgets('signed out while the read is in flight: nothing opens', (
      tester,
    ) async {
      final read = Completer<GamePushSession?>();
      final host = await _pump(tester, read: (_) => read.future);
      final tap = openGameFromPush(host.navigator, _push('s1'));
      await tester.pump();
      expect(host.asked, ['s1']);

      ProviderScope.containerOf(host.home).read(_signedIn.notifier).state =
          null;
      read.complete((gameType: 'snakes_and_ladders', relationshipId: 'r1'));
      await settleTap(tester, tap);
      expect(host.pages, [null]);
    });

    testWidgets('control: with no quick exit and someone signed in, the game '
        'opens after the held read', (tester) async {
      final read = Completer<GamePushSession?>();
      final host = await _pump(tester, read: (_) => read.future);
      final tap = openGameFromPush(host.navigator, _push('s1'));
      await tester.pump();
      read.complete((gameType: 'snakes_and_ladders', relationshipId: 'r1'));
      await settleTap(tester, tap);
      expect(host.pages, [null, 'snakesGame']);
      expect(find.text('opened:snakesGame:r1?session=s1'), findsOneWidget);
    });
  });

  group('the result seen', () {
    test('the default asks the server game_result_seen with the session, '
        'and a failure reaches the caller', () async {
      final client = _RpcClient();
      final container = ProviderContainer(
        overrides: [supabaseClientProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(gameResultSeenProvider)('s-finished'),
        throwsA(isA<StateError>()),
      );

      expect(client.calls, hasLength(1));
      expect(client.calls.single.fn, 'game_result_seen');
      expect(client.calls.single.params, {'p_session_id': 's-finished'});
    });
  });
}

/// A client that records every rpc asked of it, and fails each one.
class _RpcClient extends Fake implements SupabaseClient {
  final List<({String fn, Map<String, dynamic>? params})> calls = [];

  @override
  PostgrestFilterBuilder<T> rpc<T>(
    String fn, {
    Map<String, dynamic>? params,
    get = false,
  }) {
    calls.add((fn: fn, params: params));
    throw StateError('offline: $fn');
  }
}
