import 'package:attune/core/config/env.dart';
import 'package:attune/core/services/location_service.dart';
import 'package:attune/core/utils/location/location_search_mode.dart';
import 'package:attune/core/utils/location/models/parsed_address.dart';
import 'package:attune/features/couple_map/domain/map_geometry.dart';
import 'package:attune/features/location/data/nearby_places.dart';
import 'package:attune/features/location/data/presence_sampler.dart';
import 'package:attune/features/location/domain/location_access.dart';
import 'package:attune/features/location/domain/send_location.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

/// Everything the location picker asks of the phone and the map services.
/// One seam, so the sheet's tests run without a GPS, a network or Mapbox.
abstract class SendLocationServices {
  /// Whether a fix is possible right now. Never prompts.
  Future<LocationAccess> access();

  /// Asks for "While using the app" permission where it has not been
  /// decided yet, then answers like [access]. Only from opening the picker
  /// (an explicit act).
  Future<LocationAccess> requestAccess();

  /// A precise fix, or null (no permission, no signal, timed out).
  Future<LocationFix?> currentFix();

  /// Places around [at]. Throws when the search could not run.
  Future<List<NearbyPlace>> nearby(MapPoint at);

  /// The app's place search (venues and addresses), biased to [near].
  /// Throws when the search could not run.
  Future<List<ParsedAddress>> search(String query, {MapPoint? near});

  /// A search result with its coordinates (a suggestion has none yet).
  Future<ParsedAddress?> resolve(ParsedAddress suggestion);

  /// The street, town and country at [at], from the phone's own geocoder.
  Future<ParsedAddress?> describe(MapPoint at);

  /// Opens the settings where location for Attune can be turned on.
  Future<void> openSettings();

  /// A photo for the place, from the library, or null.
  Future<String?> pickPhoto();
}

class DeviceSendLocationServices implements SendLocationServices {
  DeviceSendLocationServices({
    required PresenceSampler sampler,
    LocationService? places,
    MapboxNearbyPlaces? nearbyPlaces,
    @visibleForTesting Future<Position> Function()? currentPosition,
    @visibleForTesting Future<Position?> Function()? lastKnownPosition,
    @visibleForTesting DateTime Function()? clock,
  }) : _sampler = sampler,
       _places = places ?? LocationService(),
       _nearby =
           nearbyPlaces ??
           MapboxNearbyPlaces(token: Environment.mapboxAccessToken),
       _currentPosition = currentPosition ?? _deviceCurrentPosition,
       _lastKnownPosition = lastKnownPosition ?? Geolocator.getLastKnownPosition,
       _clock = clock ?? DateTime.now;

  final PresenceSampler _sampler;
  final LocationService _places;
  final MapboxNearbyPlaces _nearby;
  final Future<Position> Function() _currentPosition;
  final Future<Position?> Function() _lastKnownPosition;
  final DateTime Function() _clock;

  static Future<Position> _deviceCurrentPosition() =>
      Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 15),
        ),
      );

  @override
  Future<LocationAccess> access() => _sampler.access();

  @override
  Future<LocationAccess> requestAccess() async {
    final now = await _sampler.access();
    if (now != LocationAccess.denied) return now;
    await _sampler.requestPermission();
    return _sampler.access();
  }

  @override
  Future<LocationFix?> currentFix() async {
    try {
      final pos = await _currentPosition();
      return LocationFix(
        lat: pos.latitude,
        lng: pos.longitude,
        accuracyM: pos.accuracy,
      );
    } catch (_) {
      // No fix in time: the last known one, only if it is recent (final
      // review I-1). An old one (this morning, another town) would be sent
      // as "your current location" and could seed a live share; without a
      // recent one the picker says it couldn't find where you are.
      try {
        final last = await _lastKnownPosition();
        if (last == null) return null;
        if (_clock().difference(last.timestamp) > lastKnownMaxAge) return null;
        return LocationFix(
          lat: last.latitude,
          lng: last.longitude,
          accuracyM: last.accuracy,
        );
      } catch (_) {
        return null;
      }
    }
  }

  @override
  Future<List<NearbyPlace>> nearby(MapPoint at) =>
      _nearby.around(lat: at.lat, lng: at.lng);

  @override
  Future<List<ParsedAddress>> search(String query, {MapPoint? near}) => _places
      .getLocationSuggestions(
        query,
        mode: LocationSearchMode.place,
        proximityLat: near?.lat,
        proximityLng: near?.lng,
        throwOnFailure: true,
      )
      .timeout(const Duration(seconds: 6));

  @override
  Future<ParsedAddress?> resolve(ParsedAddress suggestion) async {
    if (suggestion.latitude != null && suggestion.longitude != null) {
      return suggestion;
    }
    final id = suggestion.placeId;
    if (id == null) return null;
    return _places.getPlaceDetails(id).timeout(const Duration(seconds: 6));
  }

  @override
  Future<ParsedAddress?> describe(MapPoint at) async {
    try {
      return await _places
          .getParsedAddressFromCoordinates(at.lat, at.lng)
          .timeout(const Duration(seconds: 4));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> openSettings() => _sampler.openSettings();

  @override
  Future<String?> pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    return picked?.path;
  }
}
