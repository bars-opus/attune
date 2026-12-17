// Send location, phase 2 (spec 2026-12-11-send-location-design): live
// location on the sender's phone. Starting, the three durations, coalesced
// updates, and every way it stops: Stop, time up, the server ending it,
// location turned off, quick exit and sign-out.
import 'dart:async';
import 'dart:io';

import 'package:attune/app/device_wipes.dart';
import 'package:attune/core/device/device_wipe_registry.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/providers/chat_experience_providers.dart'
    show chatConnectivityProvider;
import 'package:attune/features/location/data/live_location_tracker.dart';
import 'package:attune/features/location/data/live_share_device_store.dart';
import 'package:attune/features/location/data/live_stop_pending_store.dart';
import 'package:attune/features/location/domain/live_location.dart';
import 'package:attune/features/location/domain/location_access.dart';
import 'package:attune/features/location/domain/send_location.dart';
import 'package:attune/features/location/live_location_device_wipes.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui' show Locale;

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

import 'live_location_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeLiveGateway gateway;
  late FakeLiveTracker tracker;
  late FakeLiveShareDeviceStore store;
  late FakeLiveStopPendingStore pending;
  late DateTime now;

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [
        liveLocationGatewayProvider.overrideWithValue(gateway),
        liveLocationTrackerProvider.overrideWithValue(tracker),
        liveShareDeviceStoreProvider.overrideWithValue(store),
        liveLocationClockProvider.overrideWithValue(() => now),
        liveStopPendingStoreProvider.overrideWithValue(pending),
        liveLocationUserIdProvider.overrideWithValue('me'),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    now = DateTime.utc(2026, 12, 11, 9, 0);
    gateway = FakeLiveGateway(now: () => now);
    tracker = FakeLiveTracker();
    store = FakeLiveShareDeviceStore();
    pending = FakeLiveStopPendingStore();
    LiveLocationDeviceStop.resetForTesting();
    LiveLocationDeviceStop.pendingStoreOverride = pending;
    LiveLocationDeviceStop.deviceStoreOverride = store;
    LiveLocationDeviceStop.userIdOverride = () => 'me';
  });

  tearDown(LiveLocationDeviceStop.resetForTesting);

  test('the durations are 15 minutes, 1 hour and 8 hours, nothing else', () {
    expect(LiveShareDuration.values.map((d) => d.minutes), [15, 60, 480]);
    expect(
      LiveShareDuration.values.map(
        (d) => d.label(lookupAppLocalizations(const Locale('en'))),
      ),
      [
      'For 15 minutes',
      'For 1 hour',
      'For 8 hours',
      ],
    );
  });

  test('a start sends the chosen minutes and the fix, then follows the '
      'phone with the chat named in the notification', () async {
    final c = container();
    final outcome = await c
        .read(liveLocationControllerProvider.notifier)
        .start(
          relationshipId: 'rel-1',
          duration: LiveShareDuration.oneHour,
          chatName: 'Ama',
        );
    expect(outcome, LiveStartOutcome.started);
    final call = gateway.calls.single;
    expect(call.$1, 'start_live_location');
    expect(call.$2['p_relationship_id'], 'rel-1');
    expect(call.$2['p_minutes'], 60);
    expect(call.$2['p_latitude'], 5.6037);
    final session = c.read(liveLocationControllerProvider)!;
    expect(session.relationshipId, 'rel-1');
    expect(session.shareId, 'share-1');
    expect(tracker.watching, isTrue);
    expect(
      tracker.notificationText,
      startsWith('Sharing your location with Ama until '),
    );
    expect(store.shareId, 'share-1');
  });

  test('no permission or no fix: nothing starts and nothing is sent', () async {
    final c = container();
    tracker.accessValue = LocationAccess.denied;
    expect(
      await c
          .read(liveLocationControllerProvider.notifier)
          .start(
            relationshipId: 'rel-1',
            duration: LiveShareDuration.fifteenMinutes,
            chatName: 'Ama',
          ),
      LiveStartOutcome.noAccess,
    );
    tracker
      ..accessValue = LocationAccess.granted
      ..fix = null;
    expect(
      await c
          .read(liveLocationControllerProvider.notifier)
          .start(
            relationshipId: 'rel-1',
            duration: LiveShareDuration.fifteenMinutes,
            chatName: 'Ama',
          ),
      LiveStartOutcome.noFix,
    );
    expect(gateway.calls, isEmpty);
    expect(tracker.watching, isFalse);
    expect(c.read(liveLocationControllerProvider), isNull);
  });

  test('points are coalesced: at most one every 15 seconds, the latest '
      'one wins', () {
    fakeAsync((async) {
      final c = container();
      unawaited(
        c
            .read(liveLocationControllerProvider.notifier)
            .start(
              relationshipId: 'rel-1',
              duration: LiveShareDuration.oneHour,
              chatName: 'Ama',
            ),
      );
      async.flushMicrotasks();

      // The start carried the first point: the stream's first fix waits
      // out the gap.
      tracker.emit(const LocationFix(lat: 5.61, lng: -0.18, accuracyM: 8));
      async.flushMicrotasks();
      expect(gateway.updates, isEmpty);
      now = now.add(const Duration(seconds: 15));
      async.elapse(const Duration(seconds: 15));
      expect(gateway.updates, hasLength(1));
      expect(gateway.updates.single['p_latitude'], 5.61);

      // Two more inside 15 seconds: held, then only the latest is sent.
      now = now.add(const Duration(seconds: 3));
      async.elapse(const Duration(seconds: 3));
      tracker.emit(const LocationFix(lat: 5.62, lng: -0.18, accuracyM: 8));
      now = now.add(const Duration(seconds: 3));
      async.elapse(const Duration(seconds: 3));
      tracker.emit(const LocationFix(lat: 5.63, lng: -0.18, accuracyM: 8));
      async.flushMicrotasks();
      expect(gateway.updates, hasLength(1));

      now = now.add(const Duration(seconds: 9));
      async.elapse(const Duration(seconds: 9));
      expect(gateway.updates, hasLength(2));
      expect(gateway.updates.last['p_latitude'], 5.63);
    });
  });

  test('when the server says the share ended (time up, paused, ended '
      'couple), the phone stops following', () {
    fakeAsync((async) {
      final c = container();
      unawaited(
        c
            .read(liveLocationControllerProvider.notifier)
            .start(
              relationshipId: 'rel-1',
              duration: LiveShareDuration.oneHour,
              chatName: 'Ama',
            ),
      );
      async.flushMicrotasks();
      gateway.updateResult = 'ended';
      tracker.emit(const LocationFix(lat: 5.61, lng: -0.18, accuracyM: 8));
      now = now.add(const Duration(seconds: 15));
      async.elapse(const Duration(seconds: 15));
      expect(gateway.updates, hasLength(1));
      expect(tracker.watching, isFalse);
      expect(c.read(liveLocationControllerProvider), isNull);
      expect(store.shareId, isNull);
    });
  });

  test('Stop ends it on the server and stops following', () async {
    final c = container();
    final notifier = c.read(liveLocationControllerProvider.notifier);
    await notifier.start(
      relationshipId: 'rel-1',
      duration: LiveShareDuration.fifteenMinutes,
      chatName: 'Ama',
    );
    await notifier.stop();
    expect(gateway.calls.last.$1, 'stop_live_location');
    expect(gateway.calls.last.$2['p_share_id'], 'share-1');
    expect(tracker.watching, isFalse);
    expect(c.read(liveLocationControllerProvider), isNull);
    expect(store.shareId, isNull);
  });

  test('turning location off stops the share', () async {
    final c = container();
    await c
        .read(liveLocationControllerProvider.notifier)
        .start(
          relationshipId: 'rel-1',
          duration: LiveShareDuration.oneHour,
          chatName: 'Ama',
        );
    tracker.fail();
    await pumpEventQueue();
    expect(gateway.calls.map((c) => c.$1), contains('stop_live_location'));
    expect(tracker.watching, isFalse);
    expect(c.read(liveLocationControllerProvider), isNull);
  });

  test('time up: the phone stops following on its own', () {
    fakeAsync((async) {
      final c = container();
      unawaited(
        c
            .read(liveLocationControllerProvider.notifier)
            .start(
              relationshipId: 'rel-1',
              duration: LiveShareDuration.fifteenMinutes,
              chatName: 'Ama',
            ),
      );
      async.flushMicrotasks();
      expect(tracker.watching, isTrue);
      now = now.add(const Duration(minutes: 15));
      async.elapse(const Duration(minutes: 15));
      expect(tracker.watching, isFalse);
      expect(c.read(liveLocationControllerProvider), isNull);
    });
  });

  test('a share this phone started resumes after a restart; one from '
      'another phone does not', () async {
    final c = container();
    final notifier = c.read(liveLocationControllerProvider.notifier);
    final share = LiveLocationShare(
      shareId: 'share-9',
      messageId: 'm-9',
      relationshipId: 'rel-1',
      senderId: 'me',
      startedAt: now.subtract(const Duration(minutes: 5)),
      endsAt: now.add(const Duration(minutes: 55)),
    );
    await notifier.resume(share, chatName: 'Ama');
    expect(tracker.watching, isFalse, reason: 'not started on this phone');

    store.shareId = 'share-9';
    await notifier.resume(share, chatName: 'Ama');
    expect(tracker.watching, isTrue);
    expect(c.read(liveLocationControllerProvider)?.shareId, 'share-9');
  });

  group('quick exit and sign-out', () {
    test('both moments are registered, never as a protective setting', () {
      final registry = DeviceWipeRegistry();
      registerDeviceWipes(registry);
      final entry = registry.entries.singleWhere(
        (e) => e.id == 'location.live_share',
      );
      expect(entry.moments, {WipeMoment.signOut, WipeMoment.quickExit});
      expect(entry.protective, isFalse);
    });

    for (final moment in WipeMoment.values) {
      test('$moment stops following on this phone and ends every live '
          'share on the server', () async {
        final c = container();
        var serverStops = 0;
        LiveLocationDeviceStop.serverStopOverride = () async => serverStops++;
        await c
            .read(liveLocationControllerProvider.notifier)
            .start(
              relationshipId: 'rel-1',
              duration: LiveShareDuration.eightHours,
              chatName: 'Ama',
            );
        expect(tracker.watching, isTrue);

        final registry = DeviceWipeRegistry();
        registerDeviceWipes(registry);
        await registry.run(moment);

        expect(tracker.watching, isFalse);
        expect(serverStops, 1);
        expect(c.read(liveLocationControllerProvider), isNull);
        expect(store.shareId, isNull);
      });
    }

    test('with nothing shared and no session it does nothing and never '
        'throws', () async {
      final registry = DeviceWipeRegistry();
      registerDeviceWipes(registry);
      await registry.run(WipeMoment.quickExit);
    });
  });

  group('background updates while sharing', () {
    test('iOS: background updates with the blue indicator, never paused', () {
      final s = GeolocatorLiveLocationTracker.settingsFor(
        TargetPlatform.iOS,
        notificationText: 'x',
      );
      expect(s, isA<AppleSettings>());
      s as AppleSettings;
      expect(s.allowBackgroundLocationUpdates, isTrue);
      expect(s.showBackgroundLocationIndicator, isTrue);
      expect(s.pauseLocationUpdatesAutomatically, isFalse);
      expect(s.distanceFilter, 25);
    });

    test('Android: a foreground service whose notification says who sees '
        'it and until when', () {
      final s = GeolocatorLiveLocationTracker.settingsFor(
        TargetPlatform.android,
        notificationText: 'Sharing your location with Ama until 09:40 AM',
      );
      expect(s, isA<AndroidSettings>());
      s as AndroidSettings;
      expect(s.foregroundNotificationConfig, isNotNull);
      expect(
        s.foregroundNotificationConfig!.notificationText,
        'Sharing your location with Ama until 09:40 AM',
      );
      expect(s.foregroundNotificationConfig!.setOngoing, isTrue);
      expect(s.intervalDuration, const Duration(seconds: 15));
      expect(s.distanceFilter, 25);
    });

    test('native config: iOS location background mode with "While using" '
        'only; Android location foreground service, no background '
        'permission', () {
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(plist, contains('<string>location</string>'));
      expect(plist, contains('NSLocationWhenInUseUsageDescription'));
      expect(
        plist,
        isNot(contains('NSLocationAlwaysAndWhenInUseUsageDescription')),
      );
      expect(plist, isNot(contains('NSLocationAlwaysUsageDescription')));
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('android.permission.FOREGROUND_SERVICE"'));
      expect(
        manifest,
        contains('android.permission.FOREGROUND_SERVICE_LOCATION'),
      );
      expect(
        manifest,
        isNot(contains('android.permission.ACCESS_BACKGROUND_LOCATION')),
      );
    });
  });

  group('fix pass: freshness (final review I-2)', () {
    test('standing still, the phone still sends a keep-alive point every '
        '2 minutes, so the partner can tell a still phone from a dead one',
        () {
      fakeAsync((async) {
        final c = container();
        unawaited(
          c
              .read(liveLocationControllerProvider.notifier)
              .start(
                relationshipId: 'rel-1',
                duration: LiveShareDuration.oneHour,
                chatName: 'Ama',
              ),
        );
        async.flushMicrotasks();
        expect(gateway.updates, isEmpty);
        now = now.add(liveKeepAliveGap);
        async.elapse(liveKeepAliveGap);
        expect(gateway.updates, hasLength(1));
        expect(gateway.updates.single['p_latitude'], 5.6037);
        now = now.add(liveKeepAliveGap);
        async.elapse(liveKeepAliveGap);
        expect(gateway.updates, hasLength(2));
        unawaited(c.read(liveLocationControllerProvider.notifier).stop());
        async.flushMicrotasks();
      });
    });

    test('a keep-alive answered "ended" (couple archived, card deleted) '
        'stops a phone that never moved', () {
      fakeAsync((async) {
        final c = container();
        unawaited(
          c
              .read(liveLocationControllerProvider.notifier)
              .start(
                relationshipId: 'rel-1',
                duration: LiveShareDuration.eightHours,
                chatName: 'Ama',
              ),
        );
        async.flushMicrotasks();
        gateway.updateResult = 'ended';
        now = now.add(liveKeepAliveGap);
        async.elapse(liveKeepAliveGap);
        expect(tracker.watching, isFalse);
        expect(c.read(liveLocationControllerProvider), isNull);
      });
    });

    test('at app start, a live share this phone started resumes without '
        'the chat being opened', () async {
      gateway.mine = {
        'share_id': 'share-9',
        'message_id': 'm-9',
        'relationship_id': 'rel-1',
        'sender_id': 'me',
        'started_at': now.subtract(const Duration(minutes: 5)).toIso8601String(),
        'ends_at': now.add(const Duration(minutes: 55)).toIso8601String(),
        'ended_at': null,
      };
      store.record = const LiveShareDeviceRecord(
        shareId: 'share-9',
        relationshipId: 'rel-1',
        chatName: 'Ama',
        stopToken: 'token-9-0123456789abcdef0123456789abcdef',
      );
      final c = container();
      await c.read(liveLocationStartupProvider).run();
      expect(c.read(liveLocationControllerProvider)?.shareId, 'share-9');
      expect(tracker.watching, isTrue);
      expect(tracker.notificationText, contains('Ama'));
      await c.read(liveLocationControllerProvider.notifier).stop();
    });

    test('App.initState warms the triggers: the cold-start pass runs on '
        'its own', () async {
      gateway.mine = {
        'share_id': 'share-9',
        'message_id': 'm-9',
        'relationship_id': 'rel-1',
        'sender_id': 'me',
        'started_at': now.subtract(const Duration(minutes: 5)).toIso8601String(),
        'ends_at': now.add(const Duration(minutes: 55)).toIso8601String(),
        'ended_at': null,
      };
      store.shareId = 'share-9';
      final c = ProviderContainer(
        overrides: [
          liveLocationGatewayProvider.overrideWithValue(gateway),
          liveLocationTrackerProvider.overrideWithValue(tracker),
          liveShareDeviceStoreProvider.overrideWithValue(store),
          liveLocationClockProvider.overrideWithValue(() => now),
          liveStopPendingStoreProvider.overrideWithValue(pending),
          liveLocationUserIdProvider.overrideWithValue('me'),
          chatConnectivityProvider.overrideWith((ref) => Stream.value(true)),
        ],
      );
      addTearDown(c.dispose);
      c.read(liveLocationStartupProvider).start();
      await pumpEventQueue();
      expect(c.read(liveLocationControllerProvider)?.shareId, 'share-9');
      await c.read(liveLocationControllerProvider.notifier).stop();
    });

    test('at app start, a share the server already ended is forgotten and '
        'nothing follows the phone', () async {
      gateway.mine = null;
      store.shareId = 'share-9';
      final c = container();
      await c.read(liveLocationStartupProvider).run();
      expect(c.read(liveLocationControllerProvider), isNull);
      expect(tracker.watching, isFalse);
      expect(store.record, isNull);
    });
  });

  test('closing the picker while the fix is found starts nothing (final '
      'review M-8)', () async {
    final c = container();
    var closed = false;
    tracker.onCurrentFix = () => closed = true;
    final outcome = await c
        .read(liveLocationControllerProvider.notifier)
        .start(
          relationshipId: 'rel-1',
          duration: LiveShareDuration.oneHour,
          chatName: 'Ama',
          cancelled: () => closed,
        );
    expect(outcome, LiveStartOutcome.cancelled);
    expect(gateway.calls, isEmpty);
    expect(tracker.watching, isFalse);
    expect(c.read(liveLocationControllerProvider), isNull);
  });

  group('fix pass: a stop that misses the server is owed (final review I-3)',
      () {
    test('Stop offline: the phone stops following at once, says so, and '
        'keeps the stop owed until the server confirms', () async {
      final c = container();
      final notifier = c.read(liveLocationControllerProvider.notifier);
      await notifier.start(
        relationshipId: 'rel-1',
        duration: LiveShareDuration.eightHours,
        chatName: 'Ama',
      );
      gateway.failStops = true;
      expect(await notifier.stop(), isFalse);
      expect(tracker.watching, isFalse);
      expect(c.read(liveLocationControllerProvider), isNull);
      expect(pending.value.tokens.keys, ['share-1']);

      // Back online: the startup triggers send it.
      gateway.failStops = false;
      await c.read(liveLocationStartupProvider).run();
      final call = gateway.calls.lastWhere(
        (c) => c.$1 == 'stop_live_location_with_token',
      );
      expect(call.$2['p_share_id'], 'share-1');
      expect(call.$2['p_token'], startsWith('token-1-'));
      expect(pending.value.isEmpty, isTrue);
    });

    test('Stop online: nothing stays owed', () async {
      final c = container();
      final notifier = c.read(liveLocationControllerProvider.notifier);
      await notifier.start(
        relationshipId: 'rel-1',
        duration: LiveShareDuration.oneHour,
        chatName: 'Ama',
      );
      expect(await notifier.stop(), isTrue);
      expect(pending.value.isEmpty, isTrue);
    });

    for (final moment in WipeMoment.values) {
      test('$moment offline: the stop is owed (this share by its token, and '
          'all of mine for this account) and sent when back', () async {
        final c = container();
        LiveLocationDeviceStop.serverStopOverride =
            () async => throw StateError('offline');
        await c
            .read(liveLocationControllerProvider.notifier)
            .start(
              relationshipId: 'rel-1',
              duration: LiveShareDuration.eightHours,
              chatName: 'Ama',
            );
        final registry = DeviceWipeRegistry();
        registerDeviceWipes(registry);
        await registry.run(moment);
        expect(tracker.watching, isFalse);
        expect(store.record, isNull);
        expect(pending.value.tokens.keys, ['share-1']);
        expect(pending.value.allMineFor, 'me');

        LiveLocationDeviceStop.serverStopOverride = null;
        await c.read(liveLocationStartupProvider).run();
        final names = gateway.calls.map((c) => c.$1).toList();
        expect(names, contains('stop_live_location_with_token'));
        expect(names, contains('stop_my_live_locations'));
        expect(pending.value.isEmpty, isTrue);
      });
    }

    test('signed out by then: the token still stops it; "all of mine" waits '
        'for that same person and is dropped for someone else', () async {
      pending.value = const PendingLiveStops(
        tokens: {'share-4': 'token-4-0123456789abcdef0123456789abcdef'},
        allMineFor: 'me',
      );
      final signedOut = ProviderContainer(
        overrides: [
          liveLocationGatewayProvider.overrideWithValue(gateway),
          liveLocationTrackerProvider.overrideWithValue(tracker),
          liveShareDeviceStoreProvider.overrideWithValue(store),
          liveLocationClockProvider.overrideWithValue(() => now),
          liveStopPendingStoreProvider.overrideWithValue(pending),
          liveLocationUserIdProvider.overrideWithValue(null),
        ],
      );
      addTearDown(signedOut.dispose);
      await signedOut.read(liveLocationStartupProvider).run();
      expect(
        gateway.calls.map((c) => c.$1),
        contains('stop_live_location_with_token'),
      );
      expect(
        gateway.calls.map((c) => c.$1),
        isNot(contains('stop_my_live_locations')),
      );
      expect(pending.value.tokens, isEmpty);
      expect(pending.value.allMineFor, 'me');

      final someoneElse = ProviderContainer(
        overrides: [
          liveLocationGatewayProvider.overrideWithValue(gateway),
          liveLocationTrackerProvider.overrideWithValue(tracker),
          liveShareDeviceStoreProvider.overrideWithValue(store),
          liveLocationClockProvider.overrideWithValue(() => now),
          liveStopPendingStoreProvider.overrideWithValue(pending),
          liveLocationUserIdProvider.overrideWithValue('someone-else'),
        ],
      );
      addTearDown(someoneElse.dispose);
      await someoneElse.read(liveLocationStartupProvider).run();
      expect(
        gateway.calls.map((c) => c.$1),
        isNot(contains('stop_my_live_locations')),
      );
      expect(pending.value.isEmpty, isTrue);
    });
  });

  test('a live card is never edited', () {
    final message = Message(
      id: 'm1',
      clientMessageId: 'c1',
      relationshipId: 'rel-1',
      senderId: 'me',
      content: 'Live location',
      createdAt: now,
      status: MessageStatus.sent,
      isMine: true,
      mediaType: 'live_location',
    );
    expect(message.isLiveLocation, isTrue);
    expect(message.canEdit(currentUserId: 'me', now: now), isFalse);
  });
}
