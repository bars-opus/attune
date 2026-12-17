import 'package:attune/core/utils/device_localizations.dart';
import 'dart:async';

import 'package:attune/features/location/data/live_location_repository.dart';
import 'package:attune/features/location/data/live_location_tracker.dart';
import 'package:attune/features/location/data/live_share_device_store.dart';
import 'package:attune/features/location/data/live_stop_pending_store.dart';
import 'package:attune/features/location/domain/live_location.dart';
import 'package:attune/features/location/domain/location_access.dart';
import 'package:attune/features/location/domain/send_location.dart';
import 'package:attune/features/location/live_location_device_wipes.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The live share this phone is following right now.
@immutable
class LiveLocationSession {
  const LiveLocationSession({
    required this.shareId,
    required this.messageId,
    required this.relationshipId,
    required this.endsAt,
    this.stopToken,
  });

  final String shareId;
  final String messageId;
  final String relationshipId;
  final DateTime endsAt;

  /// The share's one-time stop token, kept for a stop retried later.
  final String? stopToken;
}

/// Live location on the sender's phone: starts a share on the person's tap,
/// follows the phone (in the background too) and sends at most one point
/// every 15 seconds, and stops on every one of the spec's triggers:
///  * Stop (the banner or the card);
///  * time up (a timer here; the server ends it on its own as well);
///  * the server saying it is over: the space paused or ended, the card
///    deleted, a newer share (an update answered 'ended', or a change seen
///    in realtime);
///  * location turned off or Attune's permission taken back (the position
///    stream errors, or the app comes back without access);
///  * quick exit and sign-out (LiveLocationDeviceStop, through the device
///    wipe registry).
/// One share per phone at a time; app-wide, so it keeps running when the
/// chat is closed, and resumed at app start (LiveLocationStartup). While it
/// runs, the latest point is re-sent every [liveKeepAliveGap] even without
/// movement, so the partner's "Updated N minutes ago" means something. A
/// stop that misses the server is owed and retried (live_stop_pending_store).
class LiveLocationController extends Notifier<LiveLocationSession?> {
  StreamSubscription<LocationFix>? _fixes;
  ProviderSubscription<AsyncValue<int>>? _changes;
  Timer? _expiry;
  Timer? _flushTimer;
  Timer? _keepAlive;
  AppLifecycleListener? _lifecycle;
  LocationFix? _pending;
  LocationFix? _lastFix;
  DateTime? _lastSentAt;
  bool _sending = false;
  bool _disposed = false;

  LiveLocationRepository get _repo => ref.read(liveLocationRepositoryProvider);
  LiveLocationTracker get _tracker => ref.read(liveLocationTrackerProvider);
  DateTime _now() => ref.read(liveLocationClockProvider)();

  @override
  LiveLocationSession? build() {
    ref.onDispose(() {
      _disposed = true;
      _teardown();
    });
    return null;
  }

  /// Starts a live share in [relationshipId] for [duration], with a fresh
  /// precise fix as its first point. [chatName] names who sees it in
  /// Android's notification. [cancelled] is asked once the fix is found:
  /// when the picker closed meanwhile, nothing starts.
  Future<LiveStartOutcome> start({
    required String relationshipId,
    required LiveShareDuration duration,
    required String chatName,
    bool Function()? cancelled,
  }) async {
    final tracker = _tracker;
    if (await tracker.access() != LocationAccess.granted) {
      return LiveStartOutcome.noAccess;
    }
    final fix = await tracker.currentFix();
    if (cancelled?.call() ?? false) return LiveStartOutcome.cancelled;
    if (fix == null) return LiveStartOutcome.noFix;
    final LiveLocationShare share;
    try {
      share = await _repo.start(
        relationshipId: relationshipId,
        duration: duration,
        fix: fix,
      );
    } catch (_) {
      return LiveStartOutcome.failed;
    }
    if (_disposed) return LiveStartOutcome.failed;
    _begin(
      share,
      chatName: chatName,
      firstPointSent: true,
      firstFix: fix,
      stopToken: share.stopToken,
    );
    try {
      await ref
          .read(liveShareDeviceStoreProvider)
          .write(
            LiveShareDeviceRecord(
              shareId: share.shareId,
              relationshipId: share.relationshipId,
              chatName: chatName,
              stopToken: share.stopToken,
            ),
          );
    } catch (_) {}
    return LiveStartOutcome.started;
  }

  /// A share this phone started that is still live on the server after the
  /// app was closed: follow the phone again for the rest of its time. A
  /// share started on another phone is left to that phone. Without location
  /// access it ends instead (the person turned location off).
  Future<void> resume(
    LiveLocationShare share, {
    required String chatName,
  }) async {
    if (state?.shareId == share.shareId || !share.isLiveAt(_now())) return;
    final store = ref.read(liveShareDeviceStoreProvider);
    LiveShareDeviceRecord? mine;
    try {
      mine = await store.read();
    } catch (_) {}
    if (mine?.shareId != share.shareId || _disposed) return;
    if (await _tracker.access() != LocationAccess.granted) {
      await _stopOnServer(share.shareId, mine?.stopToken);
      try {
        await store.clear();
      } catch (_) {}
      return;
    }
    if (_disposed || state?.shareId == share.shareId) return;
    _begin(
      share,
      chatName: chatName,
      firstPointSent: false,
      stopToken: mine?.stopToken,
    );
  }

  /// Stop: this phone stops following at once, then the server ends it and
  /// drops the point. False when the server could not be reached: the stop
  /// is then owed (kept on the phone and sent again when back online, at
  /// app start and at sign-in), and the caller tells the person.
  Future<bool> stop() async {
    final session = state;
    if (session == null) return true;
    await _endLocally();
    return _stopOnServer(session.shareId, session.stopToken);
  }

  /// Owes the stop first (durable), then sends it; forgets it once the
  /// server answers. Never throws.
  Future<bool> _stopOnServer(String shareId, String? stopToken) async {
    final pending = ref.read(liveStopPendingStoreProvider);
    if (stopToken != null) {
      await owePendingLiveStop(
        pending,
        (owed) => owed.withToken(shareId, stopToken),
      );
    }
    try {
      await _repo.stop(shareId).timeout(const Duration(seconds: 10));
    } catch (_) {
      // Offline: owed. The server also ends it at its time.
      return false;
    }
    if (stopToken != null) {
      await owePendingLiveStop(pending, (owed) => owed.withoutToken(shareId));
    }
    return true;
  }

  void _begin(
    LiveLocationShare share, {
    required String chatName,
    required bool firstPointSent,
    LocationFix? firstFix,
    String? stopToken,
  }) {
    _teardown();
    state = LiveLocationSession(
      shareId: share.shareId,
      messageId: share.messageId,
      relationshipId: share.relationshipId,
      endsAt: share.endsAt,
      stopToken: stopToken,
    );
    _lastSentAt = firstPointSent ? _now() : null;
    _lastFix = firstFix;
    // Final review I-2 (and M-7): standing still sends nothing through the
    // 25 m filter, so the latest point is sent again every couple of
    // minutes. The card stays fresh while the phone is alive, and the
    // answer tells a still phone when the share was ended elsewhere.
    _keepAlive = Timer.periodic(liveKeepAliveGap, (_) => _onKeepAlive());
    final until = liveUntilTime(share.endsAt);
    _fixes = _tracker
        .watch(
          notificationText: deviceLocalizations().location_notifText(
            chatName,
            until,
          ),
        )
        .listen(
          _onFix,
          onError: (Object _) => unawaited(stop().then((_) {})),
          cancelOnError: true,
        );
    final left = share.endsAt.difference(_now());
    _expiry = Timer(left.isNegative ? Duration.zero : left, () {
      unawaited(_endLocally());
    });
    final shareId = share.shareId;
    final relationshipId = share.relationshipId;
    _changes = ref.listen<AsyncValue<int>>(
      liveLocationChangesProvider(relationshipId),
      (_, next) {
        if (next.hasValue) unawaited(_checkServer(shareId, relationshipId));
      },
    );
    LiveLocationDeviceStop.attach(_endLocally);
    try {
      _lifecycle = AppLifecycleListener(
        onResume: () => unawaited(_checkAccess()),
      );
    } catch (_) {}
  }

  void _onFix(LocationFix fix) {
    if (state == null) return;
    _pending = fix;
    _lastFix = fix;
    _maybeFlush();
  }

  Future<void> _onKeepAlive() async {
    if (state == null || _sending || _pending != null) return;
    final last = _lastSentAt;
    // A point went out recently enough (the phone is moving).
    if (last != null &&
        _now().difference(last) <
            liveKeepAliveGap - const Duration(seconds: 5)) {
      return;
    }
    var fix = _lastFix;
    if (fix == null) {
      try {
        fix = await _tracker.currentFix();
      } catch (_) {}
      if (fix == null || state == null) return;
      _lastFix = fix;
    }
    _pending ??= fix;
    _maybeFlush();
  }

  void _maybeFlush() {
    if (_sending || _pending == null || state == null) return;
    final last = _lastSentAt;
    if (last != null) {
      final wait = liveMinSendGap - _now().difference(last);
      if (wait > Duration.zero) {
        _flushTimer ??= Timer(wait, () {
          _flushTimer = null;
          _maybeFlush();
        });
        return;
      }
    }
    unawaited(_flush());
  }

  Future<void> _flush() async {
    final session = state;
    final fix = _pending;
    if (session == null || fix == null) return;
    _pending = null;
    _sending = true;
    _lastSentAt = _now();
    var result = LiveUpdateResult.ok;
    try {
      result = await _repo.update(shareId: session.shareId, fix: fix);
    } catch (_) {
      // Offline: the next point tries again; the server ends it at its time.
    }
    _sending = false;
    if (state?.shareId != session.shareId) return;
    if (result == LiveUpdateResult.ended) {
      await _endLocally();
      return;
    }
    _maybeFlush();
  }

  /// A change in the space: if the server no longer has this share live
  /// (paused, ended, card deleted, a newer share), stop following.
  Future<void> _checkServer(String shareId, String relationshipId) async {
    LiveLocationShare? mine;
    try {
      mine = await _repo.mine(relationshipId);
    } catch (_) {
      return;
    }
    if (state?.shareId != shareId) return;
    if (mine == null || mine.shareId != shareId) await _endLocally();
  }

  Future<void> _checkAccess() async {
    if (state == null) return;
    LocationAccess access;
    try {
      access = await _tracker.access();
    } catch (_) {
      return;
    }
    if (access != LocationAccess.granted) await stop();
  }

  /// Stops following on this phone (no server call), and forgets the share.
  Future<void> _endLocally() async {
    _teardown();
    if (!_disposed) state = null;
    try {
      await ref.read(liveShareDeviceStoreProvider).clear();
    } catch (_) {}
  }

  void _teardown() {
    unawaited(_fixes?.cancel());
    _fixes = null;
    _changes?.close();
    _changes = null;
    _expiry?.cancel();
    _expiry = null;
    _flushTimer?.cancel();
    _flushTimer = null;
    _keepAlive?.cancel();
    _keepAlive = null;
    _lastFix = null;
    _lifecycle?.dispose();
    _lifecycle = null;
    _pending = null;
    _sending = false;
    _lastSentAt = null;
    LiveLocationDeviceStop.detach(_endLocally);
  }
}
