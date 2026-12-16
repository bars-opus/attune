// Fakes for the live location tests (send location, phase 2): the server,
// the phone's location and the phone's own note of the share it started.
import 'dart:async';

import 'package:attune/features/location/data/live_location_repository.dart';
import 'package:attune/features/location/data/live_location_tracker.dart';
import 'package:attune/features/location/data/live_share_device_store.dart';
import 'package:attune/features/location/data/live_stop_pending_store.dart';
import 'package:attune/features/location/domain/location_access.dart';
import 'package:attune/features/location/domain/send_location.dart';

class FakeLiveGateway implements LiveLocationGateway {
  FakeLiveGateway({required this.now});

  final DateTime Function() now;
  final calls = <(String, Map<String, dynamic>)>[];
  String updateResult = 'ok';
  bool failStart = false;

  /// Offline for stops (stop_live_location, stop_my_live_locations and the
  /// token stop all throw).
  bool failStops = false;
  int _next = 0;

  /// get_live_location's answers, by message id.
  final shares = <String, Map<String, dynamic>>{};

  /// my_live_location's answer.
  Map<String, dynamic>? mine;

  final _changes = StreamController<void>.broadcast();

  List<Map<String, dynamic>> get updates => [
    for (final c in calls)
      if (c.$1 == 'update_live_location') c.$2,
  ];

  /// Something changed on the server (realtime).
  void signal() => _changes.add(null);

  @override
  Future<dynamic> rpc(String fn, {Map<String, dynamic>? params}) async {
    calls.add((fn, params ?? const {}));
    switch (fn) {
      case 'start_live_location':
        if (failStart) throw StateError('offline');
        _next++;
        final at = now();
        return {
          'share_id': 'share-$_next',
          'message_id': 'm-$_next',
          'relationship_id': params!['p_relationship_id'],
          'sender_id': 'me',
          'started_at': at.toIso8601String(),
          'ends_at':
              at
                  .add(Duration(minutes: params['p_minutes'] as int))
                  .toIso8601String(),
          'ended_at': null,
          'latitude': params['p_latitude'],
          'longitude': params['p_longitude'],
          'accuracy_m': params['p_accuracy_m'],
          'point_at': at.toIso8601String(),
          'stop_token': 'token-$_next-0123456789abcdef0123456789abcdef',
        };
      case 'update_live_location':
        return updateResult;
      case 'stop_live_location':
        if (failStops) throw StateError('offline');
        return true;
      case 'stop_my_live_locations':
        if (failStops) throw StateError('offline');
        return 1;
      case 'stop_live_location_with_token':
        if (failStops) throw StateError('offline');
        return true;
      case 'get_live_location':
        return shares[params!['p_message_id']];
      case 'my_live_location':
        return mine;
    }
    throw UnimplementedError(fn);
  }

  @override
  Stream<void> changes(String relationshipId) => _changes.stream;
}

class FakeLiveTracker implements LiveLocationTracker {
  LocationAccess accessValue = LocationAccess.granted;
  LocationFix? fix = const LocationFix(
    lat: 5.6037,
    lng: -0.1870,
    accuracyM: 12,
  );
  String? notificationText;
  StreamController<LocationFix>? _stream;

  bool get watching => _stream != null && !_stream!.isClosed;

  void emit(LocationFix f) => _stream?.add(f);

  /// Location turned off, or permission taken back.
  void fail() => _stream?.addError(StateError('location off'));

  @override
  Future<LocationAccess> access() async => accessValue;

  /// Runs while the fix is being found (e.g. the picker is closed then).
  void Function()? onCurrentFix;

  @override
  Future<LocationFix?> currentFix() async {
    onCurrentFix?.call();
    return fix;
  }

  @override
  Stream<LocationFix> watch({required String notificationText}) {
    this.notificationText = notificationText;
    late final StreamController<LocationFix> controller;
    controller = StreamController<LocationFix>(
      onCancel: () => controller.close(),
    );
    _stream = controller;
    return controller.stream;
  }
}

class FakeLiveShareDeviceStore implements LiveShareDeviceStore {
  LiveShareDeviceRecord? record;

  String? get shareId => record?.shareId;

  /// A share this phone started (in 'rel-1' unless the record says).
  set shareId(String? id) => record =
      id == null
          ? null
          : LiveShareDeviceRecord(shareId: id, relationshipId: 'rel-1');

  @override
  Future<LiveShareDeviceRecord?> read() async => record;

  @override
  Future<void> write(LiveShareDeviceRecord r) async => record = r;

  @override
  Future<void> clear() async => record = null;
}

class FakeLiveStopPendingStore implements LiveStopPendingStore {
  PendingLiveStops value = const PendingLiveStops();

  @override
  Future<PendingLiveStops> read() async => value;

  @override
  Future<void> write(PendingLiveStops v) async => value = v;
}
