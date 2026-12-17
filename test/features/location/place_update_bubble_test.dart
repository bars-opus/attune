// Send location, phase 1: the place bubble in the chat. A small static map
// picture (Mapbox Static Images, cached; no live map per bubble), the name
// and the note; a tap opens Maps at the point.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/location/data/nearby_places.dart';
import 'package:attune/features/location/data/place_update_reader.dart';
import 'package:attune/features/location/domain/place_map_links.dart';
import 'package:attune/features/location/presentation/providers/send_location_providers.dart';
import 'package:attune/features/location/presentation/widgets/place_update_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../chat/support/chat_test_harness.dart' show withScreenUtil;
import 'package:attune/i10n/generated/app_localizations.dart';

class _Reader implements PlaceUpdateReader {
  _Reader(this.details);
  final PlaceUpdateDetails? details;
  final asked = <String>[];
  @override
  Future<PlaceUpdateDetails?> forMessage(String messageId) async {
    asked.add(messageId);
    return details;
  }
}

Future<(List<(String, String)>, _Reader)> _pump(
  WidgetTester tester, {
  PlaceUpdateDetails? details,
  String token = 'pk.test-token',
  Widget? photo,
  VoidCallback? onPhotoTap,
  double hostWidth = 300,
}) async {
  final drawn = <(String, String)>[];
  final reader = _Reader(details);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        placeUpdateReaderProvider.overrideWithValue(reader),
        placeMapTokenProvider.overrideWithValue(token),
        placeMapImageBuilderProvider.overrideWithValue((context, url, key) {
          drawn.add((url, key));
          return const ColoredBox(
            key: ValueKey('static-map'),
            color: Colors.blue,
          );
        }),
      ],
      child: withScreenUtil(
        MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: hostWidth,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: PlaceMessageBubble(
                  messageId: 'm1',
                  label: 'Café Kwae',
                  photo: photo,
                  onPhotoTap: onPhotoTap,
                ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (drawn, reader);
}

void main() {
  testWidgets('the bubble shows the map picture, the name and the note', (
    tester,
  ) async {
    final (drawn, reader) = await _pump(
      tester,
      details: const PlaceUpdateDetails(
        label: 'Café Kwae',
        note: 'See you here',
        latitude: 5.604,
        longitude: -0.1872,
      ),
    );

    expect(reader.asked, ['m1']);
    expect(find.text('Café Kwae'), findsOneWidget);
    expect(find.text('See you here'), findsOneWidget);
    expect(find.byKey(const ValueKey('static-map')), findsOneWidget);
    final (url, key) = drawn.last;
    expect(url, startsWith('https://api.mapbox.com/styles/v1/mapbox/'));
    expect(url, contains('/static/pin-l+'));
    expect(url, contains('(-0.187200,5.604000)'));
    expect(url, contains('access_token=pk.test-token'));
    // The cache key never carries the token.
    expect(key, isNot(contains('pk.test-token')));
    expect(key, contains('5.604000,-0.187200'));
    // One labelled button for screen readers.
    expect(
      find.bySemanticsLabel(
        'A shared location, Café Kwae, with a note: See you here',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a long note wraps under the map, no wider than it '
      '(owner 2026-12-12)', (tester) async {
    await _pump(
      tester,
      details: const PlaceUpdateDetails(
        label: 'Café Kwae',
        note: 'A long note that would run wider than the map picture if it '
            'set the width of the bubble on its own',
        latitude: 5.604,
        longitude: -0.1872,
      ),
      // Wider than the map, so only the cap keeps the bubble to it.
      hostWidth: 780,
    );
    final map = tester.getRect(find.byKey(const ValueKey('static-map')));
    final bubble = tester.getRect(find.byType(PlaceUpdateBubble));
    expect(bubble.width, moreOrLessEquals(map.width, epsilon: 0.5));
  });

  testWidgets('without its details the name still shows, with no picture', (
    tester,
  ) async {
    final (drawn, _) = await _pump(tester);
    expect(find.text('Café Kwae'), findsOneWidget);
    expect(drawn, isEmpty);
    expect(find.byKey(const ValueKey('static-map')), findsNothing);
  });

  testWidgets('no token, no picture', (tester) async {
    final (drawn, _) = await _pump(
      tester,
      token: '',
      details: const PlaceUpdateDetails(
        label: 'Café Kwae',
        latitude: 5.604,
        longitude: -0.1872,
      ),
    );
    expect(drawn, isEmpty);
    expect(find.text('Café Kwae'), findsOneWidget);
  });

  test('the static map URL is the pin at the point, at 2x', () {
    final url = placeStaticMapUrl(
      latitude: 5.6,
      longitude: -0.2,
      token: 'pk.a',
      dark: true,
    );
    expect(
      url,
      'https://api.mapbox.com/styles/v1/mapbox/dark-v11/static/'
      'pin-l+e0475b(-0.200000,5.600000)/-0.200000,5.600000,15,0/300x150@2x'
      '?access_token=pk.a',
    );
  });

  test('a tap opens Apple Maps on iPhone and Google Maps elsewhere', () {
    final apple = placeMapsUri(
      latitude: 5.6,
      longitude: -0.2,
      label: 'Café Kwae',
      platform: TargetPlatform.iOS,
    );
    expect(apple.host, 'maps.apple.com');
    expect(apple.queryParameters['ll'], '5.6,-0.2');
    expect(apple.queryParameters['q'], 'Café Kwae');

    final google = placeMapsUri(
      latitude: 5.6,
      longitude: -0.2,
      platform: TargetPlatform.android,
    );
    expect(google.host, 'www.google.com');
    expect(google.queryParameters['query'], '5.6,-0.2');
  });

  test('nearby places come from the Search Box reverse lookup', () {
    final uri = MapboxNearbyPlaces.requestUri(
      lat: 5.6,
      lng: -0.2,
      token: 'pk.a',
    );
    expect(uri.path, '/search/searchbox/v1/reverse');
    expect(uri.queryParameters['types'], 'poi');
    expect(uri.queryParameters['limit'], '10');
    expect(uri.queryParameters['latitude'], '5.600000');
    expect(uri.queryParameters['longitude'], '-0.200000');

    final places = MapboxNearbyPlaces.parse({
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'geometry': {
            'type': 'Point',
            'coordinates': [-0.1872, 5.604],
          },
          'properties': {
            'name': 'Café Kwae',
            'address': '12 Oxford Street',
            'coordinates': {'latitude': 5.604, 'longitude': -0.1872},
            'poi_category': ['cafe', 'food'],
            'context': {
              'place': {'name': 'Accra'},
              'country': {'name': 'Ghana', 'country_code': 'GH'},
            },
          },
        },
        // No name: skipped.
        {
          'type': 'Feature',
          'geometry': {
            'type': 'Point',
            'coordinates': [0, 0],
          },
          'properties': <String, dynamic>{},
        },
      ],
    });
    expect(places, hasLength(1));
    final p = places.single;
    expect(p.name, 'Café Kwae');
    expect(p.lat, 5.604);
    expect(p.lng, -0.1872);
    expect(p.address, '12 Oxford Street');
    expect(p.city, 'Accra');
    expect(p.country, 'Ghana');
    expect(p.category, 'cafe');
    expect(MapboxNearbyPlaces.parse('nonsense'), isEmpty);
  });

  group('a place with its photo (owner 2026-12-12)', () {
    const details = PlaceUpdateDetails(
      label: 'Café Kwae',
      note: 'See you here',
      latitude: 5.604,
      longitude: -0.1872,
    );
    const photo = ColoredBox(
      key: ValueKey('place-photo'),
      color: Colors.orange,
    );

    testWidgets('the photo is a small square at the right end of the text', (
      tester,
    ) async {
      await _pump(tester, details: details, photo: photo, onPhotoTap: () {});
      final box = tester.getRect(find.byKey(const ValueKey('place-photo')));
      expect(box.width, box.height, reason: 'square');
      expect(box.width, inInclusiveRange(56, 72));
      final note = tester.getRect(find.text('See you here'));
      expect(box.left, greaterThan(note.right), reason: 'after the text');
      final map = tester.getRect(find.byKey(const ValueKey('static-map')));
      expect(box.top, greaterThan(map.bottom), reason: 'beside the text, under the map');
      expect(box.right, moreOrLessEquals(map.left + map.width, epsilon: 1),
          reason: 'at the right end, in line with the map');
    });

    testWidgets('tapping the photo opens it, not Maps', (tester) async {
      var opened = 0;
      await _pump(
        tester,
        details: details,
        photo: photo,
        onPhotoTap: () => opened++,
      );
      await tester.tap(find.byKey(const ValueKey('place-photo')));
      expect(opened, 1);
    });

    testWidgets('screen readers: the place says it has a photo, and the photo '
        'is its own button', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, details: details, photo: photo, onPhotoTap: () {});
      expect(
        find.bySemanticsLabel(
          'A shared location, Café Kwae, with a note: See you here, and a photo',
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('place-photo-button'))),
        matchesSemantics(
          label: 'Photo',
          hint: 'Opens it full screen',
          isButton: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('no photo: the place looks as before', (tester) async {
      await _pump(tester, details: details);
      expect(find.byKey(const ValueKey('place-photo-button')), findsNothing);
    });
  });
}
