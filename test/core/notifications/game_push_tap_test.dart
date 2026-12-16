// Platform phase 5, task 8: a tapped game push opens that game, not Home; every
// other push is routed as before; and the Safety lock's banner check is still
// asked first in the foreground handler, unchanged.
import 'dart:io';

import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/core/notifications/config/notification_config.dart';
import 'package:attune/core/notifications/domain/entities/app_notification.dart';
import 'package:attune/features/auth/providers/auth_provider.dart'
    show currentUserProvider;
import 'package:attune/features/games/platform/game_push.dart';
import 'package:attune/features/safety/presentation/safety_lock_controller.dart'
    show SafetyLockState, safetyLockSeedProvider;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;
import 'package:attune/i10n/generated/app_localizations.dart';

class _Tap {
  late BuildContext context;
  final List<String> asked = [];
}

Future<_Tap> _pump(WidgetTester tester, {String gameType = 'word_hunt'}) async {
  final tap = _Tap();
  final router = GoRouter(
    initialLocation: '/somewhere',
    routes: [
      GoRoute(
        path: '/somewhere',
        builder:
            (context, _) => Builder(
              builder: (c) {
                tap.context = c;
                return const Text('ELSEWHERE');
              },
            ),
      ),
      GoRoute(path: RouteNames.home, builder: (_, __) => const Text('HOME')),
      GoRoute(
        path: '/games/hub',
        name: 'gamesHub',
        builder: (_, __) => const Text('HUB'),
      ),
      GoRoute(
        path: '/games/word-hunt/:relationshipId',
        name: 'wordHuntGame',
        builder:
            (_, s) => Text(
              'WORD HUNT ${s.pathParameters['relationshipId']} '
              '${s.uri.queryParameters['session']}',
            ),
      ),
      GoRoute(
        path: '/games/chess/:relationshipId',
        name: 'chessGame',
        builder:
            (_, s) => Text(
              'CHESS ${s.pathParameters['relationshipId']} '
              '${s.uri.queryParameters['session']}',
            ),
      ),
      GoRoute(
        path: '/games/pool/:relationshipId',
        name: 'poolGame',
        builder:
            (_, s) => Text(
              'POOL ${s.pathParameters['relationshipId']} '
              '${s.uri.queryParameters['session']}',
            ),
      ),
      GoRoute(
        path: RouteNames.thirtySixChapterInvitation,
        builder: (_, s) {
          final extra =
              s.extra! as ({String sessionId, int chapter, bool isInitiator});
          return Text(
            'INVITATION ${extra.sessionId} ${extra.chapter} '
            '${extra.isInitiator}',
          );
        },
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        safetyLockSeedProvider.overrideWithValue(SafetyLockState.open),
        currentUserProvider.overrideWithValue(
          User(
            id: 'u1',
            appMetadata: const {},
            userMetadata: const {},
            aud: 'authenticated',
            createdAt: '2026-12-01T00:00:00Z',
          ),
        ),
        gamePushSessionReadProvider.overrideWithValue((sessionId) async {
          tap.asked.add(sessionId);
          return (gameType: gameType, relationshipId: 'r1');
        }),
      ],
      child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return tap;
}

void _tap(_Tap tap, Map<String, dynamic> data) {
  buildNanoEmbryoNotificationConfig().onNotificationTap!(
    AppNotification(
      id: 'n1',
      title: 'Your move',
      body: 'A game is waiting for you.',
      data: data,
      createdAt: DateTime.utc(2026, 12, 5, 20),
    ),
    tap.context,
  );
}

void main() {
  for (final type in ['game_invite', 'game_turn', 'game_reminder']) {
    testWidgets('$type opens the game, not Home', (tester) async {
      final tap = await _pump(tester);
      _tap(tap, {'type': type, 'session_id': 's1', 'relationship_id': 'r1'});
      await tester.pumpAndSettle();
      expect(tap.asked, ['s1']);
      expect(find.text('WORD HUNT r1 s1'), findsOneWidget);
      expect(find.text('HOME'), findsNothing);
    });
  }

  testWidgets('a chess push opens chessGame with its session', (tester) async {
    final tap = await _pump(tester, gameType: 'chess');
    _tap(tap, {
      'type': 'game_turn',
      'game_type': 'chess',
      'session_id': 's1',
      'relationship_id': 'r1',
    });
    await tester.pumpAndSettle();
    expect(tap.asked, ['s1']);
    expect(find.text('CHESS r1 s1'), findsOneWidget);
    expect(find.text('HOME'), findsNothing);
  });

  testWidgets('a pool push opens poolGame with its session', (tester) async {
    final tap = await _pump(tester, gameType: 'pool');
    _tap(tap, {
      'type': 'game_turn',
      'game_type': 'pool',
      'session_id': 's1',
      'relationship_id': 'r1',
    });
    await tester.pumpAndSettle();
    expect(tap.asked, ['s1']);
    expect(find.text('POOL r1 s1'), findsOneWidget);
    expect(find.text('HOME'), findsNothing);
  });

  testWidgets('an unknown type still opens Home', (tester) async {

    final tap = await _pump(tester);
    _tap(tap, {'type': 'something_from_later', 'session_id': 's1'});
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(tap.asked, isEmpty);
  });

  testWidgets('the old 36 Questions invitation push still opens its door', (
    tester,
  ) async {
    final tap = await _pump(tester);
    _tap(tap, {
      'type': 'thirty_six_question_invite',
      'session_id': 's1',
      'chapter': 2,
    });
    await tester.pumpAndSettle();
    expect(find.text('INVITATION s1 2 false'), findsOneWidget);
    expect(tap.asked, isEmpty);
  });

  test(
    'the Safety lock\'s banner check is still asked first, and unchanged',
    () {
      final source = File(
        'lib/core/notifications/services/onesignal_service.dart',
      ).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');
      expect(
        source,
        contains(
          'if (shouldSuppressForegroundPush( _ref.read(safetyLockProvider), '
          '_currentPath(), ) || _aboutGameInFront('
          'event.notification.additionalData)) { event.preventDefault(); }',
        ),
      );
      // The new clause cannot throw out of the listener.
      expect(
        source,
        contains(
          'bool _aboutGameInFront(Map<String, dynamic>? data) { try { return '
          'gamePushIsForGameInFront(data, _ref.read(appRouterProvider)); } '
          'catch (_) { return false; } }',
        ),
      );
      expect(
        RegExp(r'shouldSuppressForegroundPush\(').allMatches(source),
        hasLength(1),
      );
    },
  );
}
