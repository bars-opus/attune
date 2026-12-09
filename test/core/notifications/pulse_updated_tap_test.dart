// A pulse_updated tap opens Chat details on the Pulse tab (Settings is the
// default tab for a name tap).
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/core/notifications/config/notification_config.dart';
import 'package:attune/core/notifications/domain/entities/app_notification.dart';
import 'package:attune/features/pulse/presentation/screens/pulse_tab.dart'
    show ChatDetailsTab;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('pulse_updated: Chat details on the Pulse tab', (tester) async {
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
        GoRoute(
          path: RouteNames.pulse,
          builder:
              (_, s) => Text('DETAILS ${(s.extra as ChatDetailsTab?)?.name}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    buildNanoEmbryoNotificationConfig().onNotificationTap!(
      AppNotification(
        id: 'n1',
        title: 'Attune',
        body: 'Your Pulse has been updated.',
        data: const {'type': 'pulse_updated'},
        createdAt: DateTime.utc(2026, 12, 9, 9),
      ),
      tapContext,
    );
    await tester.pumpAndSettle();
    expect(find.text('DETAILS pulse'), findsOneWidget);
  });
}
