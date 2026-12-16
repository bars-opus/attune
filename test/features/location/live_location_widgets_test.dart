// Send location, phase 2: what people see. The sender's banner with Stop,
// the live card for both (updating map picture, "Live location ended" once
// over), and "Share live location" in the picker with its three durations.
import 'package:attune/features/location/domain/live_location.dart';
import 'package:attune/features/location/domain/location_access.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:attune/features/location/presentation/providers/send_location_providers.dart';
import 'package:attune/features/location/presentation/widgets/live_location_banner.dart';
import 'package:attune/features/location/presentation/widgets/live_location_bubble.dart';
import 'package:attune/features/location/presentation/widgets/send_location_sheet.dart';
import 'package:attune/features/location/presentation/widgets/share_live_location_row.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../chat/support/chat_test_harness.dart' show withScreenUtil;
import 'live_location_fakes.dart';
import 'dart:ui' show Locale;
import 'package:attune/i10n/generated/app_localizations.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));


void main() {
  late FakeLiveGateway gateway;
  late FakeLiveTracker tracker;
  late FakeLiveShareDeviceStore store;
  late FakeLiveStopPendingStore pending;
  late DateTime now;
  late List<String> drawn;

  setUp(() {
    now = DateTime.now();
    gateway = FakeLiveGateway(now: () => now);
    tracker = FakeLiveTracker();
    store = FakeLiveShareDeviceStore();
    pending = FakeLiveStopPendingStore();
    drawn = [];
  });

  Future<ProviderContainer> pump(WidgetTester tester, Widget child) async {
    final container = ProviderContainer(
      overrides: [
        liveLocationGatewayProvider.overrideWithValue(gateway),
        liveLocationTrackerProvider.overrideWithValue(tracker),
        liveShareDeviceStoreProvider.overrideWithValue(store),
        liveLocationClockProvider.overrideWithValue(() => now),
        liveStopPendingStoreProvider.overrideWithValue(pending),
        // Phase 3's first-use note is covered in location_request_test.
        liveShareFirstUseGateProvider.overrideWithValue((_) async => true),
        placeMapTokenProvider.overrideWithValue('pk.test'),
        liveMapImageBuilderProvider.overrideWithValue((context, url) {
          drawn.add(url);
          return const ColoredBox(
            key: ValueKey('live-map'),
            color: Colors.blue,
          );
        }),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: withScreenUtil(
          MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: Center(child: child))),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Map<String, dynamic> share({
    String sender = 'partner',
    Duration endsIn = const Duration(minutes: 40),
    DateTime? endedAt,
    bool point = true,
    Duration pointAge = Duration.zero,
  }) => {
    'share_id': 'share-7',
    'message_id': 'm-7',
    'relationship_id': 'rel-1',
    'sender_id': sender,
    'started_at': now.subtract(const Duration(minutes: 20)).toIso8601String(),
    'ends_at': now.add(endsIn).toIso8601String(),
    'ended_at': endedAt?.toIso8601String(),
    'latitude': point ? 5.6037 : null,
    'longitude': point ? -0.1870 : null,
    'accuracy_m': point ? 9 : null,
    'point_at': point ? now.subtract(pointAge).toIso8601String() : null,
  };

  group('the sender\'s banner', () {
    testWidgets('shows while sharing, with the time it ends, and Stop stops '
        'it', (tester) async {
      final container = await pump(
        tester,
        const LiveLocationBanner(relationshipId: 'rel-1', chatName: 'Ama'),
      );
      expect(find.textContaining("You're sharing your location"), findsNothing);

      await container
          .read(liveLocationControllerProvider.notifier)
          .start(
            relationshipId: 'rel-1',
            duration: LiveShareDuration.oneHour,
            chatName: 'Ama',
          );
      await tester.pumpAndSettle();
      final until = liveUntilTime(now.add(const Duration(hours: 1)));
      expect(
        find.text("You're sharing your location until $until"),
        findsOneWidget,
      );

      final stop = find.widgetWithText(TextButton, 'Stop');
      expect(stop, findsOneWidget);
      expect(tester.getSize(stop).height, greaterThanOrEqualTo(44));
      await tester.tap(stop);
      await tester.pumpAndSettle();
      expect(gateway.calls.map((c) => c.$1), contains('stop_live_location'));
      expect(tracker.watching, isFalse);
      expect(find.textContaining("You're sharing your location"), findsNothing);
    });

    testWidgets('a share in another chat is not shown here', (tester) async {
      final container = await pump(
        tester,
        const LiveLocationBanner(relationshipId: 'rel-2', chatName: 'Ama'),
      );
      await container
          .read(liveLocationControllerProvider.notifier)
          .start(
            relationshipId: 'rel-1',
            duration: LiveShareDuration.oneHour,
            chatName: 'Ama',
          );
      await tester.pumpAndSettle();
      expect(find.textContaining("You're sharing your location"), findsNothing);
      await container.read(liveLocationControllerProvider.notifier).stop();
    });
  });

  group('the live card', () {
    testWidgets('the partner sees who is sharing, until when, and the map '
        'picture; no Stop', (tester) async {
      gateway.shares['m-7'] = share();
      await pump(
        tester,
        const LiveLocationMessageBubble(
          messageId: 'm-7',
          relationshipId: 'rel-1',
          isMine: false,
          senderName: 'Kofi',
        ),
      );
      final until = liveUntilTime(now.add(const Duration(minutes: 40)));
      expect(
        find.text('Kofi is sharing live location · until $until'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('live-map')), findsOneWidget);
      expect(drawn.single, contains('-0.187000,5.603700'));
      expect(find.text('Stop sharing'), findsNothing);
    });

    testWidgets('the map picture follows the newest point', (tester) async {
      gateway.shares['m-7'] = share();
      await pump(
        tester,
        const LiveLocationMessageBubble(
          messageId: 'm-7',
          relationshipId: 'rel-1',
          isMine: false,
          senderName: 'Kofi',
        ),
      );
      gateway.shares['m-7'] = {
        ...share(),
        'latitude': 5.61,
        'longitude': -0.19,
      };
      gateway.signal();
      await tester.pumpAndSettle();
      expect(drawn.last, contains('-0.190000,5.610000'));
    });

    testWidgets('the sender\'s own card has Stop, and it stops', (
      tester,
    ) async {
      gateway.shares['m-7'] = share(sender: 'me');
      await pump(
        tester,
        const LiveLocationMessageBubble(
          messageId: 'm-7',
          relationshipId: 'rel-1',
          isMine: true,
          senderName: 'Kofi',
        ),
      );
      expect(
        find.textContaining("You're sharing live location"),
        findsOneWidget,
      );
      final stop = find.widgetWithText(TextButton, 'Stop sharing');
      expect(tester.getSize(stop).height, greaterThanOrEqualTo(44));
      await tester.tap(stop);
      await tester.pumpAndSettle();
      expect(gateway.calls.map((c) => c.$1), contains('stop_live_location'));
    });

    testWidgets('once over it reads "Live location ended", with no map', (
      tester,
    ) async {
      gateway.shares['m-7'] = share(
        endedAt: now.subtract(const Duration(minutes: 1)),
        point: false,
      );
      await pump(
        tester,
        const LiveLocationMessageBubble(
          messageId: 'm-7',
          relationshipId: 'rel-1',
          isMine: false,
          senderName: 'Kofi',
        ),
      );
      expect(find.text('Live location ended'), findsOneWidget);
      expect(find.byKey(const ValueKey('live-map')), findsNothing);
      expect(find.text('Stop sharing'), findsNothing);
    });

    testWidgets('past its end time it reads ended even before the server '
        'says so', (tester) async {
      gateway.shares['m-7'] = share(endsIn: const Duration(seconds: -30));
      await pump(
        tester,
        const LiveLocationMessageBubble(
          messageId: 'm-7',
          relationshipId: 'rel-1',
          isMine: false,
          senderName: 'Kofi',
        ),
      );
      expect(find.text('Live location ended'), findsOneWidget);
      expect(find.byKey(const ValueKey('live-map')), findsNothing);
    });
  });

  group('Share live location in the picker', () {
    testWidgets('offers exactly 15 minutes, 1 hour and 8 hours, then starts '
        'and closes the picker', (tester) async {
      SendLocationResult? result;
      final container = await pump(
        tester,
        Builder(
          builder:
              (context) => TextButton(
                onPressed: () async {
                  result = await showModalBottomSheet<SendLocationResult>(
                    context: context,
                    isScrollControlled: true,
                    builder:
                        (_) => const Material(
                          child: ShareLiveLocationRow(
                            relationshipId: 'rel-1',
                            chatName: 'Ama',
                          ),
                        ),
                  );
                },
                child: const Text('open'),
              ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Share live location'), findsOneWidget);

      await tester.tap(find.text('Share live location'));
      await tester.pumpAndSettle();
      expect(find.text('For 15 minutes'), findsOneWidget);
      expect(find.text('For 1 hour'), findsOneWidget);
      expect(find.text('For 8 hours'), findsOneWidget);
      expect(find.byType(AppChoiceCard), findsNWidgets(3));

      await tester.tap(find.text('For 8 hours'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();

      final start = gateway.calls.singleWhere(
        (c) => c.$1 == 'start_live_location',
      );
      expect(start.$2['p_minutes'], 480);
      expect(result?.liveShareStarted, isTrue);
      expect(tracker.watching, isTrue);
      await container.read(liveLocationControllerProvider.notifier).stop();
    });

    testWidgets('without location access it says so and starts nothing', (
      tester,
    ) async {
      tracker.accessValue = LocationAccess.denied;
      await pump(
        tester,
        const ShareLiveLocationRow(relationshipId: 'rel-1', chatName: 'Ama'),
      );
      await tester.tap(find.text('Share live location'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('For 15 minutes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(gateway.calls, isEmpty);
      expect(
        find.textContaining('allow location for Attune in Settings'),
        findsOneWidget,
      );
    });
  });
  group('fix pass: freshness and a Stop that fails (final review I-2, I-3)',
      () {
    testWidgets('the partner\'s card says when it was last updated, and the '
        'line keeps counting', (tester) async {
      gateway.shares['m-7'] = share(pointAge: const Duration(minutes: 3));
      await pump(
        tester,
        const LiveLocationMessageBubble(
          messageId: 'm-7',
          relationshipId: 'rel-1',
          isMine: false,
          senderName: 'Kofi',
        ),
      );
      expect(find.text('Updated 3 minutes ago'), findsOneWidget);
      expect(find.textContaining('may not be where'), findsNothing);

      now = now.add(const Duration(minutes: 2));
      await tester.pump(const Duration(seconds: 30));
      expect(find.text('Updated 5 minutes ago'), findsOneWidget);
    });

    testWidgets('after a long silence the partner\'s card says plainly it '
        'may be out of date', (tester) async {
      gateway.shares['m-7'] = share(pointAge: const Duration(minutes: 25));
      await pump(
        tester,
        const LiveLocationMessageBubble(
          messageId: 'm-7',
          relationshipId: 'rel-1',
          isMine: false,
          senderName: 'Kofi',
        ),
      );
      expect(find.text('Updated 25 minutes ago'), findsOneWidget);
      expect(
        find.text(
          "Kofi's phone hasn't sent an update for a while, so this may "
          'not be where they are now.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Stop with no connection: sharing stops on this phone and '
        'the person is told in a plain sentence', (tester) async {
      final container = await pump(
        tester,
        const LiveLocationBanner(relationshipId: 'rel-1', chatName: 'Ama'),
      );
      await container
          .read(liveLocationControllerProvider.notifier)
          .start(
            relationshipId: 'rel-1',
            duration: LiveShareDuration.oneHour,
            chatName: 'Ama',
          );
      await tester.pumpAndSettle();
      gateway.failStops = true;
      await tester.tap(find.widgetWithText(TextButton, 'Stop'));
      await tester.pumpAndSettle();
      expect(tracker.watching, isFalse);
      expect(
        find.text(liveStopFailedSentence(_l10n, now.add(const Duration(hours: 1)))),
        findsOneWidget,
      );
      expect(pending.value.tokens.keys, ['share-1']);
    });
  });
}
