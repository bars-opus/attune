import 'dart:convert';

import 'package:attune/features/location/domain/send_location.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Places around a point (cafés, shops, landmarks) for the location picker.
///
/// Mapbox Search Box API reverse lookup with `types=poi`, using the app's
/// existing public token: the app's place search (Google Places
/// Autocomplete) needs a typed query and cannot list what is around a
/// point. Reverse lookup takes no session token and returns up to ten
/// places with their coordinates in one request.
class MapboxNearbyPlaces {
  MapboxNearbyPlaces({required this.token, http.Client? client})
    : _client = client;

  final String token;
  final http.Client? _client;

  static const _endpoint = 'https://api.mapbox.com/search/searchbox/v1/reverse';

  /// The request for [lat], [lng]. No language bias beyond English, the
  /// app's own language.
  @visibleForTesting
  static Uri requestUri({
    required double lat,
    required double lng,
    required String token,
    int limit = 10,
  }) => Uri.parse(_endpoint).replace(
    queryParameters: {
      'longitude': lng.toStringAsFixed(6),
      'latitude': lat.toStringAsFixed(6),
      'types': 'poi',
      'limit': '$limit',
      'language': 'en',
      'access_token': token,
    },
  );

  /// Places near the point, nearest first as the API returns them. Throws
  /// when the search could not run (no token, HTTP error, no network): the
  /// picker says so instead of "No nearby places found".
  Future<List<NearbyPlace>> around({
    required double lat,
    required double lng,
    int limit = 10,
  }) async {
    if (token.isEmpty) throw StateError('no_token');
    final uri = requestUri(lat: lat, lng: lng, token: token, limit: limit);
    final client = _client ?? http.Client();
    try {
      final res = await client.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) {
        throw StateError('http_${res.statusCode}');
      }
      return parse(json.decode(res.body));
    } finally {
      if (_client == null) client.close();
    }
  }

  /// The places in a Search Box response. Features without a name or a
  /// point are skipped.
  @visibleForTesting
  static List<NearbyPlace> parse(Object? body) {
    if (body is! Map) return const [];
    final features = body['features'];
    if (features is! List) return const [];
    final out = <NearbyPlace>[];
    for (final f in features) {
      if (f is! Map) continue;
      final p = f['properties'];
      if (p is! Map) continue;
      final name = (p['name'] as String?)?.trim() ?? '';
      double? lat;
      double? lng;
      final coords = p['coordinates'];
      if (coords is Map) {
        lat = (coords['latitude'] as num?)?.toDouble();
        lng = (coords['longitude'] as num?)?.toDouble();
      }
      if (lat == null || lng == null) {
        final g = f['geometry'];
        final c = g is Map ? g['coordinates'] : null;
        if (c is List && c.length >= 2) {
          lng = (c[0] as num?)?.toDouble();
          lat = (c[1] as num?)?.toDouble();
        }
      }
      if (name.isEmpty || lat == null || lng == null) continue;
      final context = p['context'];
      String? city;
      String? country;
      if (context is Map) {
        final place = context['place'];
        final locality = context['locality'];
        final c = context['country'];
        city =
            (place is Map ? place['name'] as String? : null) ??
            (locality is Map ? locality['name'] as String? : null);
        country = c is Map ? c['name'] as String? : null;
      }
      final categories = p['poi_category'];
      out.add(
        NearbyPlace(
          name: name,
          lat: lat,
          lng: lng,
          address:
              (p['address'] as String?) ??
              (p['full_address'] as String?) ??
              (p['place_formatted'] as String?),
          city: city,
          country: country,
          category:
              categories is List && categories.isNotEmpty
                  ? categories.first.toString()
                  : null,
        ),
      );
    }
    return out;
  }
}
