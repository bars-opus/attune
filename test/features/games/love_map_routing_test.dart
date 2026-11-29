import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Love Map has a route, and the chat launcher reaches it', () {
    final router = File('lib/app/routing/app_router.dart').readAsStringSync();
    expect(router, contains("static const String loveMap = '/loveMap'"));
    expect(router, contains("name: 'loveMap'"));

    // The session games shipped with routes nothing called, which is why
    // every one of them rendered "Question unavailable". This pins the
    // caller as well as the route.
    final destinations =
        File(
          'lib/features/games/platform/game_destinations.dart',
        ).readAsStringSync();
    expect(destinations, contains("pushNamed('loveMap')"));
    expect(destinations, contains('ChatGameDestination.loveMap'));
  });
}
