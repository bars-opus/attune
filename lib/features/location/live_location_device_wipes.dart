// Send location, phase 2: live location's entry in Spec 1's device wipe
// registry (lib/core/device/device_wipe_registry.dart), reached by one line in
// lib/app/device_wipes.dart. Quick exit and sign-out stop any live share:
// this phone stops following at once (the iOS indicator and the Android
// notification go with it), and the server ends every live share of the
// person's and drops their points. Not protective: nothing here is a
// setting the person chose to keep.
import 'dart:async';

import 'package:attune/core/device/device_wipe_registry.dart';
import 'package:attune/features/location/data/live_share_device_store.dart';
import 'package:attune/features/location/data/live_stop_pending_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void registerLiveLocationDeviceWipes([DeviceWipeRegistry? registry]) {
  (registry ?? DeviceWipeRegistry.instance).register(
    const DeviceWipeEntry(
      id: 'location.live_share',
      moments: {WipeMoment.signOut, WipeMoment.quickExit},
      bound: Duration(seconds: 2),
      keys: {PrefsLiveShareDeviceStore.key},
      run: LiveLocationDeviceStop.run,
    ),
  );
}

/// Stops live location on this phone and on the server, from outside the
/// widget tree (quick exit, sign-out). The live location controller
/// attaches its local stop while it follows the phone.
class LiveLocationDeviceStop {
  LiveLocationDeviceStop._();

  static final _local = <Future<void> Function()>{};

  /// Tests replace the server call; null is the real one.
  @visibleForTesting
  static Future<void> Function()? serverStopOverride;

  @visibleForTesting
  static LiveStopPendingStore? pendingStoreOverride;

  @visibleForTesting
  static LiveShareDeviceStore? deviceStoreOverride;

  @visibleForTesting
  static String? Function()? userIdOverride;

  @visibleForTesting
  static void resetForTesting() {
    serverStopOverride = null;
    pendingStoreOverride = null;
    deviceStoreOverride = null;
    userIdOverride = null;
  }

  static void attach(Future<void> Function() stop) => _local.add(stop);

  static void detach(Future<void> Function() stop) => _local.remove(stop);

  /// Never throws; bounded by the registry (2 s) and its own 1.5 s. Quick
  /// exit stays fast: nothing here waits long, and a stop the server did
  /// not confirm is owed (kept in the keystore, sent again at the next app
  /// start, when the network returns, or at sign-in; final review I-3).
  static Future<void> run() async {
    // No synchronous work before the first await (the quick-exit cover).
    await Future<void>.value();
    final pending = pendingStoreOverride ?? SecureLiveStopPendingStore();
    final device = deviceStoreOverride ?? const PrefsLiveShareDeviceStore();
    LiveShareDeviceRecord? mine;
    try {
      mine = await device.read().timeout(const Duration(milliseconds: 300));
    } catch (_) {}
    final userId = _userId();
    // Owed first, so a kill or a timeout below never loses it.
    final token = mine?.stopToken;
    if (token != null || userId != null) {
      await owePendingLiveStop(pending, (owed) {
        var next = owed;
        if (mine != null && token != null) {
          next = next.withToken(mine.shareId, token);
        }
        if (userId != null) next = next.withAllMine(userId);
        return next;
      }).timeout(const Duration(milliseconds: 300), onTimeout: () {});
    }
    for (final stop in _local.toList()) {
      try {
        await stop();
      } catch (_) {}
    }
    try {
      if (userId != null) {
        // Every live share of mine, from any phone; this one's included.
        await (serverStopOverride ?? _serverStop)().timeout(
          const Duration(milliseconds: 1500),
        );
        await owePendingLiveStop(pending, (owed) {
          var next = owed;
          if (owed.allMineFor == userId) next = next.withoutAllMine();
          if (mine != null) next = next.withoutToken(mine.shareId);
          return next;
        });
      } else if (mine != null && token != null) {
        // No session (already signed out): this phone's share by its token.
        await _tokenStop(mine.shareId, token).timeout(
          const Duration(milliseconds: 1500),
        );
        await owePendingLiveStop(
          pending,
          (owed) => owed.withoutToken(mine!.shareId),
        );
      }
    } catch (_) {
      // Offline: owed; the server also ends it at its time.
    }
    try {
      await device.clear();
    } catch (_) {}
  }

  static String? _userId() {
    final override = userIdOverride;
    if (override != null) return override();
    try {
      return Supabase.instance.client.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  /// The session is still valid here: both moments run before sign-out
  /// (the safety sign-out's fallback runs this before its own sign-out).
  static Future<void> _serverStop() async {
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) return;
    await client.rpc('stop_my_live_locations');
  }

  static Future<void> _tokenStop(String shareId, String token) async {
    if (serverStopOverride != null) return serverStopOverride!();
    await Supabase.instance.client.rpc(
      'stop_live_location_with_token',
      params: {'p_share_id': shareId, 'p_token': token},
    );
  }
}

/// Live location's stop, for the safety sign-out's fallback to run BEFORE
/// it clears the session (final review I-3). A seam for tests.
final liveLocationStopBeforeSignOutProvider = Provider<Future<void> Function()>(
  (ref) => LiveLocationDeviceStop.run,
);
