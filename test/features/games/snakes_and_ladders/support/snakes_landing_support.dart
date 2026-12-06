import 'dart:async';

import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../platform/support/controlled_live.dart';
import 'snakes_fakes.dart';

/// What the stand-in for the session route shows for [relationshipId] and
/// [sessionId]: `opened:snakesGame:<relationshipId>:<sessionId>`.
String snakesOpened(String sessionId, {String? relationshipId}) =>
    'opened:snakesGame:${relationshipId ?? snakesRelationship}:$sessionId';

/// The route Snakes and Ladders' landing page pushes (`snakesGame`, the
/// relationship in the path, the session in the query), as a stand-in that
/// shows [snakesOpened] and can be popped. Until Task 8 the real route is
/// still the old screen.
List<RouteBase> snakesStandIns() => [
  GoRoute(
    path: '/stand-in/snakes/:relationshipId',
    name: 'snakesGame',
    builder:
        (context, state) => Scaffold(
          appBar: AppBar(),
          body: Center(
            child: Text(
              snakesOpened(
                state.uri.queryParameters['session'] ?? '',
                relationshipId: state.pathParameters['relationshipId'],
              ),
            ),
          ),
        ),
  ),
];

/// Snakes and Ladders' landing page's reads, answered: [snakesOverrides] on
/// [gateway], the live event of every session through [live], and the
/// couple's session events through [events] (never an empty stream).
List<Override> snakesLandingOverrides({
  required FakeSnakesGateway gateway,
  required ControlledLive live,
  required StreamController<void> events,
  String? signedIn = snakesMe,
  String? partnerName = 'Ama',
  Map<String, String?>? partnerNames,
}) => [
  ...snakesOverrides(
    gateway: gateway,
    signedIn: signedIn,
    partnerName: partnerName,
    partnerNames: partnerNames,
    live: live,
  ),
  hub.gameSessionEventsProvider.overrideWith((ref) => events.stream),
];
