// Send location fix pass (final review I-1): when no fresh fix arrives, the
// phone's last known position is used only if it is recent. An old one (this
// morning at home) is never sent as "Send your current location", nor used
// as a live share's first point.
import 'package:attune/core/services/location_service.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/location/data/nearby_places.dart';
import 'package:attune/features/location/data/presence_sampler.dart';
import 'package:attune/features/location/data/send_location_services.dart';
import 'package:attune/features/location/domain/location_access.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

class _Sampler implements PresenceSampler {
  @override
  Future<LocationAccess> access() async => LocationAccess.granted;

  @override
  Future<void> openSettings() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<PresenceSample?> sample() async => null;
}

Position _position(DateTime at) => Position(
  latitude: 5.6037,
  longitude: -0.1870,
  timestamp: at,
  accuracy: 12,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  final now = DateTime.utc(2026, 12, 12, 10, 0);

  DeviceSendLocationServices services(Position? lastKnown) =>
      DeviceSendLocationServices(
        sampler: _Sampler(),
        places: LocationService(),
        nearbyPlaces: MapboxNearbyPlaces(token: 'test'),
        currentPosition: () async => throw const LocationServiceDisabledException(),
        lastKnownPosition: () async => lastKnown,
        clock: () => now,
      );

  test('a fresh fix is used as it is', () async {
    final s = DeviceSendLocationServices(
      sampler: _Sampler(),
      places: LocationService(),
      nearbyPlaces: MapboxNearbyPlaces(token: 'test'),
      currentPosition: () async => _position(now),
      lastKnownPosition: () async => null,
      clock: () => now,
    );
    final fix = await s.currentFix();
    expect(fix, isNotNull);
    expect(fix!.accuracyM, 12);
  });

  test('no fresh fix: a last known position from a minute ago is used',
      () async {
    final fix = await services(
      _position(now.subtract(const Duration(minutes: 1))),
    ).currentFix();
    expect(fix, isNotNull);
  });

  test('no fresh fix: an old last known position is never sent as the '
      'current location', () async {
    expect(
      await services(
        _position(now.subtract(const Duration(minutes: 10))),
      ).currentFix(),
      isNull,
    );
    expect(
      await services(
        _position(now.subtract(const Duration(hours: 6))),
      ).currentFix(),
      isNull,
    );
  });

  test('a place message is never edited, even within 5 minutes (final '
      'review M-2; the server refuses it too)', () {
    final message = Message(
      id: 'm1',
      clientMessageId: 'c1',
      relationshipId: 'rel-1',
      senderId: 'me',
      content: 'Osu Castle',
      createdAt: now,
      status: MessageStatus.sent,
      isMine: true,
      mediaType: 'place',
    );
    expect(message.isPlace, isTrue);
    expect(message.canEdit(currentUserId: 'me', now: now), isFalse);
    expect(message.canDelete(currentUserId: 'me', now: now), isTrue);
  });
}
