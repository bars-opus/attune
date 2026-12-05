// Planning to-dos plan 2026-12-03, Task 11: a to-do reminder tap opens the
// plan at its item; a grouped one opens the To-dos list; a plain Planning
// push (poll, countdown) opens its plan exactly as before.
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/core/notifications/config/notification_config.dart';
import 'package:attune/core/notifications/domain/entities/app_notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Future<void> _tap(WidgetTester tester, Map<String, dynamic> data) async {
  late BuildContext tapContext;
  final router = GoRouter(
    initialLocation: '/somewhere',
    routes: [
      GoRoute(
        path: '/somewhere',
        builder:
            (context, _) => Builder(
              builder: (c) {
                tapContext = c;
                return const Text('ELSEWHERE');
              },
            ),
      ),
      GoRoute(path: RouteNames.home, builder: (_, __) => const Text('HOME')),
      GoRoute(
        path: RouteNames.planningEntry,
        builder: (_, s) {
          final extra = s.extra as ({String relationshipId, String entryId});
          final reminder = s.uri.queryParameters['reminder'];
          return Text(
            'ENTRY ${extra.entryId} ${s.uri.queryParameters['item']}'
            '${reminder == null ? '' : ' reminder=$reminder'}',
          );
        },
      ),
      GoRoute(
        path: RouteNames.planningTodos,
        builder: (_, s) => Text('TODOS ${s.extra}'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
  buildNanoEmbryoNotificationConfig().onNotificationTap!(
    AppNotification(
      id: 'n1',
      title: 'To-dos',
      body: '1 thing is due today.',
      data: data,
      createdAt: DateTime.utc(2026, 12, 3, 9),
    ),
    tapContext,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('planning_entry with item_id opens the plan at the item', (
    tester,
  ) async {
    await _tap(tester, const {
      'type': 'planning_entry',
      'relationship_id': 'r1',
      'entry_id': 'e1',
      'item_id': 'i1',
    });
    expect(find.text('ENTRY e1 i1'), findsOneWidget);
  });

  testWidgets('a reminder push (reminder: true) adds reminder=1 for the snooze offer', (
    tester,
  ) async {
    await _tap(tester, const {
      'type': 'planning_entry',
      'relationship_id': 'r1',
      'entry_id': 'e1',
      'item_id': 'i1',
      'reminder': true,
    });
    expect(find.text('ENTRY e1 i1 reminder=1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _tap(tester, const {
      'type': 'planning_entry',
      'relationship_id': 'r1',
      'entry_id': 'e1',
      'item_id': 'i1',
      'reminder': 'true', // as some delivery paths send it
    });
    expect(find.text('ENTRY e1 i1 reminder=1'), findsOneWidget);
  });

  testWidgets('planning_entry without item_id is unchanged', (tester) async {
    await _tap(tester, const {
      'type': 'planning_entry',
      'relationship_id': 'r1',
      'entry_id': 'e1',
    });
    expect(find.text('ENTRY e1 null'), findsOneWidget);
  });

  testWidgets('planning_entry with an empty or non-text item_id: the plan', (
    tester,
  ) async {
    await _tap(tester, const {
      'type': 'planning_entry',
      'relationship_id': 'r1',
      'entry_id': 'e1',
      'item_id': '',
    });
    expect(find.text('ENTRY e1 null'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _tap(tester, const {
      'type': 'planning_entry',
      'relationship_id': 'r1',
      'entry_id': 'e1',
      'item_id': 42,
    });
    expect(find.text('ENTRY e1 null'), findsOneWidget);
  });

  testWidgets('planning_entry without its plan still goes home', (
    tester,
  ) async {
    await _tap(tester, const {'type': 'planning_entry', 'item_id': 'i1'});
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('planning_todos opens the To-dos list', (tester) async {
    await _tap(tester, const {
      'type': 'planning_todos',
      'relationship_id': 'r1',
    });
    expect(find.text('TODOS r1'), findsOneWidget);
  });

  testWidgets('planning_todos without a relationship goes home', (
    tester,
  ) async {
    await _tap(tester, const {'type': 'planning_todos'});
    expect(find.text('HOME'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _tap(tester, const {'type': 'planning_todos', 'relationship_id': ''});
    expect(find.text('HOME'), findsOneWidget);
  });
}
