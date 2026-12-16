import 'dart:async';

import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../platform/support/controlled_live.dart';
import 'chess_fakes.dart';

/// What the stand-in for the session route shows for [relationshipId] and
/// [sessionId]: `opened:chessGame:<relationshipId>:<sessionId>`.
String chessOpened(String sessionId, {String? relationshipId}) =>
    'opened:chessGame:${relationshipId ?? chessRelationship}:$sessionId';

/// The route Chess's landing page pushes (`chessGame`, the relationship in
/// the path, the session in the query), as a stand-in that shows
/// [chessOpened] and can be popped. The real route comes with the session
/// screen (Task 16).
List<RouteBase> chessStandIns() => [
  GoRoute(
    path: '/stand-in/chess/:relationshipId',
    name: 'chessGame',
    builder:
        (context, state) => Scaffold(
          appBar: AppBar(),
          body: Center(
            child: Text(
              chessOpened(
                state.uri.queryParameters['session'] ?? '',
                relationshipId: state.pathParameters['relationshipId'],
              ),
            ),
          ),
        ),
  ),
];

/// Chess's landing page's reads, answered: [chessOverrides] on [gateway],
/// the live event of every session through [live], and the couple's
/// session events through [events] (never an empty stream).
List<Override> chessLandingOverrides({
  required FakeChessGateway gateway,
  required ControlledLive live,
  required StreamController<void> events,
  String? signedIn = chessMe,
  String? partnerName = 'Ama',
}) => [
  ...chessOverrides(
    gateway: gateway,
    signedIn: signedIn,
    partnerName: partnerName,
  ),
  live.override,
  hub.gameSessionEventsProvider.overrideWith((ref) => events.stream),
];

