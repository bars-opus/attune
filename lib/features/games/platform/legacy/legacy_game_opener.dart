import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/platform/game_destinations.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef LegacyGameOpener =
    Future<void> Function(
      BuildContext context,
      String gameType, {
      String? sessionId,
    });

/// Opens a game's current screens through the chat's routing switch.
/// Overridden in tests.
///
/// The chat already knows where every game lives; going through its switch
/// keeps one routing table until each game is redrawn on the shell.
///
/// Completes once navigation has begun, not when the game is closed:
/// openGameRoute awaits its push, which lasts until the game screen is
/// popped and never ends at all if that screen replaces itself. The landing
/// page holds its button busy until this completes, so awaiting the push
/// would leave it spinning; the page hears the player is back through
/// GameController.onResume instead.
///
/// A relationship that cannot be read, or that is not there, says so rather
/// than doing nothing: the tap guard only reports what escapes it.
final legacyGameOpenerProvider = Provider<LegacyGameOpener>((ref) {
  return (context, gameType, {sessionId}) async {
    final destination = chatGameDestinationForType(gameType);
    // A game with no screens (Never Have I Ever) has nowhere to go.
    if (destination == null) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final String? relationshipId;
    try {
      relationshipId = await ref.read(currentRelationshipIdProvider.future);
    } catch (_) {
      // The read is kept, error and all, for the rest of the app run unless
      // it is dropped: every later tap would fail the same way.
      ref.invalidate(currentRelationshipIdProvider);
      if (!context.mounted) return;
      messenger?.showSnackBar(
        SnackBar(content: Text(GameText.couldNotStart(AppLocalizations.of(context)!))),
      );
      return;
    }
    if (!context.mounted) return;
    if (relationshipId == null) {
      messenger?.showSnackBar(
        SnackBar(content: Text(GameText.needsRelationship(AppLocalizations.of(context)!))),
      );
      return;
    }
    unawaited(
      openGameRoute(
        context,
        destination,
        relationshipId: relationshipId,
        sessionId: sessionId,
      ),
    );
  };
});

/// Drops a relationship read that failed, so the next read tries again.
///
/// The read is not autoDispose and nothing else drops it: opened once with
/// no network, the hub would show no game in progress, hear no session
/// event and open no game for the rest of the app run. Called when the hub
/// or a landing page is in front again. A read that worked, or one never
/// made, is left alone.
void retryFailedRelationshipRead(WidgetRef ref) {
  if (!ref.exists(currentRelationshipIdProvider)) return;
  if (ref.read(currentRelationshipIdProvider).hasError) {
    ref.invalidate(currentRelationshipIdProvider);
  }
}
