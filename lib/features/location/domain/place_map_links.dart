import 'package:flutter/foundation.dart';

/// A small static map picture of one shared place, from the Mapbox Static
/// Images API with the app's public token. One picture per bubble, cached;
/// never a live map in the chat.
///
/// The token is in the URL (the API requires it), so the cache key is built
/// without it: see [placeStaticMapCacheKey].
String placeStaticMapUrl({
  required double latitude,
  required double longitude,
  required String token,
  bool dark = false,
  int width = 300,
  int height = 150,
  int zoom = 15,
  String pinHex = 'e0475b',
}) {
  final lng = longitude.toStringAsFixed(6);
  final lat = latitude.toStringAsFixed(6);
  final style = dark ? 'dark-v11' : 'streets-v12';
  return 'https://api.mapbox.com/styles/v1/mapbox/$style/static/'
      'pin-l+$pinHex($lng,$lat)/$lng,$lat,$zoom,0/${width}x$height@2x'
      '?access_token=${Uri.encodeQueryComponent(token)}';
}

/// The disk-cache key of a static map: the point and the style, never the
/// token.
String placeStaticMapCacheKey({
  required double latitude,
  required double longitude,
  bool dark = false,
}) =>
    'place-map:${dark ? 'dark' : 'light'}:'
    '${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}';

/// Where a tap on a shared place goes: Apple Maps on iPhone and iPad,
/// Google Maps everywhere else, at the point with its name.
Uri placeMapsUri({
  required double latitude,
  required double longitude,
  String? label,
  TargetPlatform? platform,
}) {
  final at = '$latitude,$longitude';
  final name = label?.trim();
  final os = platform ?? defaultTargetPlatform;
  if (os == TargetPlatform.iOS || os == TargetPlatform.macOS) {
    return Uri.https('maps.apple.com', '/', {
      'll': at,
      'q': (name == null || name.isEmpty) ? at : name,
    });
  }
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': at,
  });
}
