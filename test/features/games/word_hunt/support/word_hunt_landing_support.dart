import 'dart:async';

import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../platform/support/controlled_live.dart';
import 'word_hunt_fakes.dart';

/// What the stand-in for the session route shows for [relationshipId] and
/// [sessionId]: `opened:wordHuntGame:<relationshipId>:<sessionId>`.
String wordHuntOpened(String sessionId, {String? relationshipId}) =>
    'opened:wordHuntGame:${relationshipId ?? wordHuntRelationship}:$sessionId';

/// The route Word Hunt's landing page pushes (`wordHuntGame`, the
/// relationship in the path, the session in the query), as a stand-in that
/// shows [wordHuntOpened] and can be popped. Until Task 9 the real route is
/// still the old screen.
List<RouteBase> wordHuntStandIns() => [
  GoRoute(
    path: '/stand-in/word-hunt/:relationshipId',
    name: 'wordHuntGame',
    builder:
        (context, state) => Scaffold(
          appBar: AppBar(),
          body: Center(
            child: Text(
              wordHuntOpened(
                state.uri.queryParameters['session'] ?? '',
                relationshipId: state.pathParameters['relationshipId'],
              ),
            ),
          ),
        ),
  ),
];

/// Word Hunt's landing page's reads, answered: [wordHuntOverrides] on
/// [gateway], the live event of every session through [live], and the
/// couple's session events through [events] (never an empty stream).
List<Override> wordHuntLandingOverrides({
  required FakeWordHuntGateway gateway,
  required ControlledLive live,
  required StreamController<void> events,
  String? signedIn = wordHuntMe,
  String? partnerName = 'Ama',
  Map<String, String?>? partnerNames,
}) => [
  ...wordHuntOverrides(
    gateway: gateway,
    signedIn: signedIn,
    partnerName: partnerName,
    partnerNames: partnerNames,
    live: live,
  ),
  hub.gameSessionEventsProvider.overrideWith((ref) => events.stream),
];
