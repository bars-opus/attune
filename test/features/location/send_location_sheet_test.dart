import 'package:attune/core/widgets/info_row_widget.dart';
// Send location, phase 1 (spec 2026-12-11-send-location-design): the picker.
// Search, a map with a fixed centre pin (a fake here: the native map does not
// run in widget tests), nearby places, then the note step and the send.
import 'package:attune/core/utils/location/models/parsed_address.dart';
import 'package:attune/features/couple_map/domain/map_geometry.dart';
import 'package:attune/features/location/data/presence_gateway.dart';
import 'package:attune/features/location/data/send_location_services.dart';
import 'package:attune/features/location/domain/location_access.dart';
import 'package:attune/features/location/domain/send_location.dart';
import 'package:attune/features/location/presentation/map/send_location_map.dart';
import 'package:attune/features/location/presentation/providers/presence_providers.dart';
import 'package:attune/features/location/presentation/providers/send_location_providers.dart';
import 'package:attune/features/location/presentation/widgets/send_location_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../chat/support/chat_test_harness.dart' show withScreenUtil;
import 'dart:ui' show Locale;
import 'package:attune/i10n/generated/app_localizations.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));


const _here = MapPoint(5.6037, -0.1870);

class _Gateway implements PresenceGateway {
  _Gateway({this.fail = false});
  final bool fail;
  final calls = <(String, Map<String, dynamic>)>[];
  @override
  Future<dynamic> rpc(String fn, {Map<String, dynamic>? params}) async {
    calls.add((fn, params ?? const {}));
    if (fail) throw StateError('offline');
    return 'm1';
  }
}

class _Services implements SendLocationServices {
  _Services({this.accessValue = LocationAccess.granted});

  LocationAccess accessValue;
  LocationFix? fix = const LocationFix(
    lat: 5.6037,
    lng: -0.1870,
    accuracyM: 12,
  );
  int openedSettings = 0;
  int requested = 0;
  final nearbyAsked = <MapPoint>[];
  String? photo;

  List<NearbyPlace> nearbyPlaces = const [
    NearbyPlace(
      name: 'Café Kwae',
      lat: 5.6040,
      lng: -0.1872,
      address: '12 Oxford Street',
      city: 'Accra',
      country: 'Ghana',
      category: 'cafe',
    ),
    NearbyPlace(
      name: 'Osu Night Market',
      lat: 5.6050,
      lng: -0.1880,
      address: 'Osu',
      city: 'Accra',
      country: 'Ghana',
    ),
  ];

  @override
  Future<LocationAccess> access() async => accessValue;

  @override
  Future<LocationAccess> requestAccess() async {
    requested++;
    return accessValue;
  }

  @override
  Future<LocationFix?> currentFix() async =>
      accessValue == LocationAccess.granted ? fix : null;

  @override
  Future<List<NearbyPlace>> nearby(MapPoint at) async {
    nearbyAsked.add(at);
    return nearbyPlaces;
  }

  @override
  Future<List<ParsedAddress>> search(String query, {MapPoint? near}) async => [
    const ParsedAddress(
      fullAddress: 'Labadi Beach Hotel, La Road, Accra, Ghana',
      street: 'Labadi Beach Hotel',
      city: 'La Road, Accra, Ghana',
      placeId: 'g-labadi',
    ),
  ];

  @override
  Future<ParsedAddress?> resolve(ParsedAddress suggestion) async =>
      const ParsedAddress(
        fullAddress: 'La Road, Accra, Ghana',
        city: 'Accra',
        country: 'Ghana',
        latitude: 5.5600,
        longitude: -0.1500,
      );

  @override
  Future<ParsedAddress?> describe(MapPoint at) async => ParsedAddress(
    fullAddress: 'Somewhere',
    street: at == _here ? null : 'Ring Road Central',
    city: 'Accra',
    country: 'Ghana',
  );

  @override
  Future<void> openSettings() async => openedSettings++;

  @override
  Future<String?> pickPhoto() async => photo;
}

/// The fake map: "drags" by reporting a user move and a settled centre.
class _FakeMap implements SendLocationMapController {
  final moves = <MapPoint>[];
  bool ready = false;
  late ValueChanged<MapPoint> settle;
  late VoidCallback userMove;

  @override
  Future<void> moveTo(MapPoint to, {bool animate = true}) async {
    moves.add(to);
    settle(to);
  }

  void drag(MapPoint to) {
    userMove();
    settle(to);
  }
}

class _Harness {
  _Harness(
    this.tester, {
    _Services? services,
    _Gateway? gateway,
    this.uploadFails = false,
  }) : services = services ?? _Services(),
       gateway = gateway ?? _Gateway();

  final WidgetTester tester;

  /// The photo uploads asked for: (space, picked path).
  final uploads = <(String, String)>[];
  final bool uploadFails;
  final _Services services;
  final _Gateway gateway;
  final map = _FakeMap();
  Object? result = 'not closed';

  Future<void> open() async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sendLocationServicesProvider.overrideWithValue(services),
          presenceGatewayProvider.overrideWithValue(gateway),
          placePhotoUploaderProvider.overrideWithValue((rel, path) async {
            uploads.add((rel, path));
            if (uploadFails) throw Exception('offline');
            return 'chat-media/place-photo.jpg';
          }),
          sendLocationMapBuilderProvider.overrideWithValue(({
            required bool dark,
            required bool showMyPosition,
            required ValueChanged<SendLocationMapController> onReady,
            required ValueChanged<MapPoint> onCentreSettled,
            required VoidCallback onUserMove,
            required double ornamentBottom,
          }) {
            map.settle = onCentreSettled;
            map.userMove = onUserMove;
            if (!map.ready) {
              map.ready = true;
              WidgetsBinding.instance.addPostFrameCallback((_) => onReady(map));
            }
            return const ColoredBox(
              key: ValueKey('fake-map'),
              color: Colors.green,
            );
          }),
        ],
        child: withScreenUtil(
          MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
            home: Scaffold(
              body: Builder(
                builder:
                    (context) => Column(
                      children: [
                        const Text('The chat behind'),
                        TextButton(
                          onPressed: () async {
                            result = await showSendLocationSheet(
                              context,
                              relationshipId: 'rel-1',
                            );
                          },
                          child: const Text('open'),
                        ),
                      ],
                    ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// The picker has two tabs (owner 2026-12-12): Precise location, and
  /// Nearby places with search.
  Future<void> nearby() async {
    await tester.tap(find.text('Nearby places'));
    await tester.pumpAndSettle();
  }

  Future<void> precise() async {
    await tester.tap(find.text('Precise location'));
    await tester.pumpAndSettle();
  }

  /// Taps [title], turning to the Nearby places tab when it's there.
  Future<void> chooseRow(String title) async {
    if (find.text(title).evaluate().isEmpty) await nearby();
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  Future<void> send({String note = ''}) async {
    if (note.isNotEmpty) {
      await tester.enterText(
        find.descendant(
          of: find.byType(BottomSheet).last,
          matching: find.byType(TextField),
        ),
        note,
      );
    }
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> get posted {
    final calls = gateway.calls.where((c) => c.$1 == 'post_place_update');
    expect(calls, hasLength(1));
    return calls.single.$2;
  }
}

void main() {
  testWidgets(
    'with permission: my location with its accuracy, then nearby places',
    (tester) async {
      final h = _Harness(tester);
      await h.open();

      expect(find.text('Precise location'), findsOneWidget);
      // The chat stays in view at the top.
      expect(find.text('The chat behind'), findsOneWidget);
      // Two tabs; Precise location first, with the map and my location.
      expect(find.text('Precise location'), findsOneWidget);
      expect(find.text('Nearby places'), findsOneWidget);
      expect(find.byKey(const ValueKey('send-location-pin')), findsOneWidget);
      expect(find.text('Send your current location'), findsOneWidget);
      expect(find.text('Accurate to about 12 metres'), findsOneWidget);
      expect(find.text('Café Kwae'), findsNothing);
      expect(find.text('Open Settings'), findsNothing);
      // "While using the app" is asked for on open, and the map goes to me.
      expect(h.services.requested, 1);
      expect(h.map.moves, contains(_here));
      expect(h.services.nearbyAsked.first, _here);
      // Phase 2 and 3 are not here yet: no dead rows.
      expect(find.text('Share live location'), findsNothing);
      expect(find.text('Request location'), findsNothing);
      // The map's buttons.
      expect(find.byTooltip('What is shared'), findsOneWidget);
      expect(find.byTooltip('Go back to where you are'), findsOneWidget);
      expect(find.byTooltip('Find where you are again'), findsOneWidget);

      // Nearby places and search have their own tab.
      await h.nearby();
      expect(find.text('Search or enter an address'), findsOneWidget);
      expect(find.text('Café Kwae'), findsOneWidget);
      expect(find.text('Osu Night Market'), findsOneWidget);
      expect(find.text('Send your current location'), findsNothing);
    },
  );

  testWidgets(
    'permission denied: search only, with the Settings sentence and link',
    (tester) async {
      final h = _Harness(
        tester,
        services: _Services(accessValue: LocationAccess.denied),
      );
      await h.open();

      expect(find.text('Send your current location'), findsNothing);
      expect(
        find.textContaining("Attune can't see where you are"),
        findsOneWidget,
      );
      expect(find.byTooltip('Go back to where you are'), findsNothing);
      await tester.tap(find.text('Open Settings'));
      await tester.pump();
      expect(h.services.openedSettings, 1);

      // Search still works.
      await h.nearby();
      await tester.enterText(find.byType(TextField), 'Labadi');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('Labadi Beach Hotel'), findsOneWidget);
    },
  );

  testWidgets('location turned off on the phone says so', (tester) async {
    final h = _Harness(
      tester,
      services: _Services(accessValue: LocationAccess.serviceOff),
    );
    await h.open();
    expect(
      find.textContaining('Location is turned off on this phone'),
      findsOneWidget,
    );
    expect(find.text('Open Settings'), findsOneWidget);
  });

  testWidgets('search results replace the nearby places', (tester) async {
    final h = _Harness(tester);
    await h.open();
    await h.nearby();
    expect(find.text('Café Kwae'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Labadi');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Search results'), findsOneWidget);
    expect(find.text('Labadi Beach Hotel'), findsOneWidget);
    expect(find.text('Café Kwae'), findsNothing);

    // Clearing the search brings them back.
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('Café Kwae'), findsOneWidget);
  });

  testWidgets('no nearby places says so', (tester) async {
    final services = _Services()..nearbyPlaces = const [];
    final h = _Harness(tester, services: services);
    await h.open();
    expect(find.text('Send your current location'), findsOneWidget);
    await h.nearby();
    expect(find.text('No nearby places found'), findsOneWidget);
  });

  testWidgets(
    'dragging the map off my position makes the first row "Send this location"',
    (tester) async {
      final h = _Harness(tester);
      await h.open();

      h.map.drag(const MapPoint(5.6100, -0.1900));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Send this location'), findsOneWidget);
      expect(find.text('Send your current location'), findsNothing);
      // Nearby places follow the pin.
      expect(h.services.nearbyAsked.last, const MapPoint(5.6100, -0.1900));

      // Back to me.
      await tester.tap(find.byTooltip('Go back to where you are'));
      await tester.pumpAndSettle();
      expect(find.text('Send your current location'), findsOneWidget);
      expect(find.text('Send this location'), findsNothing);
    },
  );

  testWidgets('a small drift under the pin is still my location', (
    tester,
  ) async {
    final h = _Harness(tester);
    await h.open();
    h.map.drag(const MapPoint(5.60372, -0.18701)); // about 2 m
    await tester.pumpAndSettle();
    expect(find.text('Send your current location'), findsOneWidget);
  });

  testWidgets('choosing a row opens the note step with the place card', (
    tester,
  ) async {
    final h = _Harness(tester);
    await h.open();
    await h.chooseRow('Café Kwae');

    // The note step: the caption sheet over the picker, keyboard up.
    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byType(BottomSheet).last,
        matching: find.byType(TextField),
      ),
    );
    expect(field.decoration?.hintText, 'Add a note');
    expect(field.focusNode?.hasFocus, isTrue);
    expect(
      find.descendant(
        of: find.byType(BottomSheet).last,
        matching: find.text('Café Kwae'),
      ),
      findsOneWidget,
    );
    expect(find.text('Add a photo'), findsOneWidget);
    expect(h.gateway.calls, isEmpty, reason: 'nothing is sent by choosing');

    // Its close goes back to the picker, sending nothing.
    await tester.tap(find.byTooltip('Close').last);
    await tester.pumpAndSettle();
    expect(find.text('Add a note'), findsNothing);
    expect(find.text('Precise location'), findsOneWidget);
    expect(h.gateway.calls, isEmpty);
  });

  testWidgets('no title beside the close; a place row has an arrow, as it '
      'leads to the note step (owner 2026-12-12)', (tester) async {
    final h = _Harness(tester);
    await h.open();
    expect(find.text('Send location'), findsNothing);
    expect(find.byTooltip('Close'), findsWidgets);
    await h.nearby();
    final row = find.ancestor(
      of: find.text('Café Kwae'),
      matching: find.byType(InfoRowWidget),
    );
    expect(
      find.descendant(of: row, matching: find.byIcon(Icons.chevron_right)),
      findsOneWidget,
    );
  });

  testWidgets('sending a nearby place posts its name, point and note', (
    tester,
  ) async {
    final h = _Harness(tester);
    await h.open();
    await h.chooseRow('Café Kwae');
    await h.send(note: '  See you here  ');

    final p = h.posted;
    expect(p['p_relationship_id'], 'rel-1');
    expect(p['p_label'], 'Café Kwae');
    expect(p['p_latitude'], 5.6040);
    expect(p['p_longitude'], -0.1872);
    expect(p['p_note'], 'See you here');
    expect(p['p_city'], 'Accra');
    expect(p['p_country'], 'Ghana');
    // The picker closes, with no photo to send.
    expect(find.text('Precise location'), findsNothing);
    expect(h.result, isA<SendLocationResult>());
  });

  testWidgets('sending my location with no note', (tester) async {
    final h = _Harness(tester);
    await h.open();
    await h.chooseRow('Send your current location');
    await h.send();

    final p = h.posted;
    expect(p['p_label'], 'My location');
    expect(p['p_latitude'], 5.6037);
    expect(p['p_longitude'], -0.1870);
    expect(p['p_note'], isNull);
    expect(p['p_city'], 'Accra');
  });

  testWidgets('sending the pin uses the street under it', (tester) async {
    final h = _Harness(tester);
    await h.open();
    h.map.drag(const MapPoint(5.6100, -0.1900));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await h.chooseRow('Send this location');
    await h.send();

    final p = h.posted;
    expect(p['p_label'], 'Ring Road Central');
    expect(p['p_latitude'], 5.6100);
    expect(p['p_longitude'], -0.1900);
  });

  testWidgets('a search result is resolved to its point and sent by name', (
    tester,
  ) async {
    final h = _Harness(tester);
    await h.open();
    await h.nearby();
    await tester.enterText(find.byType(TextField), 'Labadi');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await h.chooseRow('Labadi Beach Hotel');
    await h.send(note: 'Lunch?');

    final p = h.posted;
    expect(p['p_label'], 'Labadi Beach Hotel');
    expect(p['p_latitude'], 5.5600);
    expect(p['p_longitude'], -0.1500);
    expect(p['p_note'], 'Lunch?');
    expect(p['p_country'], 'Ghana');
  });

  testWidgets(
    'a photo added in the note step is sent in the place message itself',
    (tester) async {
      final services = _Services()..photo = '/tmp/place.jpg';
      final h = _Harness(tester, services: services);
      await h.open();
      await h.chooseRow('Café Kwae');
      await tester.tap(find.text('Add a photo'));
      await tester.pumpAndSettle();
      expect(
        find.text('The photo will be sent with the place.'),
        findsOneWidget,
      );
      await h.send();

      expect(h.uploads.single, ('rel-1', '/tmp/place.jpg'));
      expect(h.posted['p_label'], 'Café Kwae');
      expect(h.posted['p_media_url'], 'chat-media/place-photo.jpg');
      expect(h.result, isA<SendLocationResult>());
    },
  );

  testWidgets('no photo: nothing uploaded, the place has none', (
    tester,
  ) async {
    final h = _Harness(tester);
    await h.open();
    await h.chooseRow('Café Kwae');
    await h.send();
    expect(h.uploads, isEmpty);
    expect(h.posted['p_media_url'], isNull);
  });

  testWidgets(
    'a photo that fails to upload sends nothing: never half of it',
    (tester) async {
      final services = _Services()..photo = '/tmp/place.jpg';
      final h = _Harness(tester, services: services, uploadFails: true);
      await h.open();
      await h.chooseRow('Café Kwae');
      await tester.tap(find.text('Add a photo'));
      await tester.pumpAndSettle();
      await h.send();

      expect(
        h.gateway.calls.where((c) => c.$1 == 'post_place_update'),
        isEmpty,
      );
      expect(h.result, 'not closed');
      expect(
        find.textContaining("Your location wasn't sent"),
        findsOneWidget,
      );
    },
  );

  testWidgets('a failed send keeps the picker open and says so', (
    tester,
  ) async {
    final h = _Harness(tester, gateway: _Gateway(fail: true));
    await h.open();
    await h.chooseRow('Café Kwae');
    await h.send();

    expect(find.text('Precise location'), findsOneWidget);
    expect(
      find.text(
        "Your location wasn't sent. Check your connection and try again.",
      ),
      findsOneWidget,
    );
    expect(h.result, 'not closed');
  });

  testWidgets('the info button explains what is shared', (tester) async {
    final h = _Harness(tester);
    await h.open();
    await tester.tap(find.byTooltip('What is shared'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Only the place you choose is sent, once'),
      findsOneWidget,
    );
    // Fix pass (final review M-3): true to the 5-minute delete window.
    expect(find.textContaining('and the place goes with it'), findsNothing);
    expect(
      find.textContaining(
        'Within 5 minutes of sending, you can delete the message, and its '
        'place is deleted with it. After that, it stays in the chat.',
      ),
      findsOneWidget,
    );
  });

  test('the accuracy sentence reads plainly', () {
    expect(accuracySentence(_l10n, 12.4), 'Accurate to about 12 metres');
    expect(accuracySentence(_l10n, 0.5), 'Accurate to about 1 metre');
    expect(accuracySentence(_l10n, 1500), 'Accurate to about 1.5 km');
  });
}
