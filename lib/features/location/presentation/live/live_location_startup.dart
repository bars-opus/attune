import 'package:attune/core/utils/device_localizations.dart';
// Send location fix pass (final review I-2, I-3): live location's app-level
// triggers, warmed once from App.initState like the chat and story outbox
// triggers. At app start, at every sign-in, on resume and when the network
// returns it:
//  1. sends every stop still owed (a Stop, quick exit or sign-out that
//     could not reach the server), and
//  2. resumes following the phone for a live share THIS phone started that
//     is still live on the server, without the chat being opened (or
//     forgets it when the server says it is over).
import 'dart:async';

import 'package:attune/features/chat/presentation/providers/chat_experience_providers.dart'
    show chatConnectivityProvider;
import 'package:attune/features/location/data/live_stop_pending_store.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final liveLocationStartupProvider = Provider<LiveLocationStartup>((ref) {
  final startup = LiveLocationStartup(ref);
  ref.onDispose(startup.dispose);
  return startup;
});

class LiveLocationStartup {
  LiveLocationStartup(this._ref);

  final Ref _ref;
  AppLifecycleListener? _lifecycle;
  bool _started = false;
  bool _disposed = false;
  Future<void>? _running;

  /// Starts listening (App.initState). Tests call [run] directly.
  void start() {
    if (_started || _disposed) return;
    _started = true;
    try {
      _lifecycle = AppLifecycleListener(onResume: () => unawaited(run()));
    } catch (_) {}
    try {
      _ref.listen<AsyncValue<bool>>(chatConnectivityProvider, (
        previous,
        next,
      ) {
        if (previous?.valueOrNull == false && next.valueOrNull == true) {
          unawaited(run());
        }
      });
    } catch (_) {}
    // Cold start (signed in or not: an owed token stop needs no session)
    // and every later sign-in.
    try {
      _ref.listen<String?>(liveLocationUserIdProvider, (previous, next) {
        if (next != null && next != previous) {
          scheduleMicrotask(() => unawaited(run()));
        }
      });
    } catch (_) {}
    scheduleMicrotask(() => unawaited(run()));
  }

  /// One pass. Never throws; a second call while one runs joins it.
  Future<void> run() =>
      _running ??= _guarded().whenComplete(() => _running = null);

  Future<void> _guarded() async {
    try {
      await _run();
    } catch (_) {
      // No client yet, or offline: the next trigger tries again.
    }
  }

  Future<void> _run() async {
    if (_disposed) return;
    final userId = _ref.read(liveLocationUserIdProvider);
    final repo = _ref.read(liveLocationRepositoryProvider);
    await flushPendingLiveStops(
      store: _ref.read(liveStopPendingStoreProvider),
      userId: userId,
      stopWithToken: repo.stopWithToken,
      stopAllMine: repo.stopAllMine,
    );
    if (_disposed || userId == null) return;
    if (_ref.read(liveLocationControllerProvider) != null) return;
    final store = _ref.read(liveShareDeviceStoreProvider);
    final record = await store.read().catchError((Object _) => null);
    if (record == null || _disposed) return;
    try {
      final share = await repo.mine(record.relationshipId);
      if (_disposed) return;
      if (share == null ||
          share.shareId != record.shareId ||
          !share.isLiveAt(_ref.read(liveLocationClockProvider)())) {
        // Over (time up, stopped elsewhere, the couple paused): forget it.
        await store.clear();
        return;
      }
      await _ref
          .read(liveLocationControllerProvider.notifier)
          .resume(share, chatName:
              record.chatName ??
              deviceLocalizations().location_yourPartnerLower);
    } catch (_) {
      // Offline: the next trigger tries again.
    }
  }

  void dispose() {
    _disposed = true;
    _lifecycle?.dispose();
    _lifecycle = null;
  }
}
