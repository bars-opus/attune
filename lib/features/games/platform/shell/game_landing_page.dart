import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/platform/game_account.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_play_stats.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/games_catalogue.dart';
import 'package:attune/features/games/platform/legacy/legacy_game_opener.dart';
import 'package:attune/features/games/platform/shell/game_how_to_play_sheet.dart';
import 'package:attune/features/games/platform/shell/game_landing_screen.dart';
import 'package:attune/features/games/platform/shell/game_route_resume.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_tap_guard.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    show gameSessionEventsProvider;
import 'package:flutter/material.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The page a game opens on. Route: /games/play/:gameType.
///
/// Finds the game in the registry and asks its controller where the couple
/// stands, then shows the landing screen for it.
class GameLandingPage extends ConsumerStatefulWidget {
  const GameLandingPage({super.key, required this.gameType});

  /// The `game_sessions.game_type` value the route names.
  final String gameType;

  @override
  ConsumerState<GameLandingPage> createState() => _GameLandingPageState();
}

class _GameLandingPageState extends ConsumerState<GameLandingPage>
    with GameRouteResume<GameLandingPage>, GameTapGuard<GameLandingPage> {
  /// A start asked for by the button or a row is still running (a consent
  /// dialog, the call that creates the game, the push) is drawn busy: a
  /// second tap meanwhile would start a second game.
  @override
  void onTapHeldChanged() => setState(() {});

  /// The page is in front again after a game, a sheet or anything else
  /// covered it: a relationship read that failed is tried again, the
  /// partner's name is read again, and the game re-reads its state.
  @override
  void onRouteResumed() {
    retryFailedRelationshipRead(ref);
    rereadGamePartnerName(ref);
    ref
        .read(gameRegistryProvider)
        .byType(widget.gameType)
        ?.controller
        ?.onResume(ref);
    // A game played from here may have started or ended: the count again.
    ref.invalidate(gamePlayStatsProvider(widget.gameType));
  }

  /// Another game's landing page, from More games. Through the tap guard,
  /// so two quick taps open one page.
  void _openGame(GameDefinition definition) {
    unawaited(
      runOnce(definition.gameType, () {
        // Not awaited: the push lasts until that page is closed.
        unawaited(
          context.pushNamed(
            'gameLanding',
            pathParameters: {'gameType': definition.gameType},
          ),
        );
      }),
    );
  }

  Future<void> _runOnce(FutureOr<void> Function() action) =>
      runOnce(widget.gameType, action);

  @override
  Widget build(BuildContext context) {
    final registry = ref.watch(gameRegistryProvider);
    final definition = registry.byType(widget.gameType);
    if (definition == null) return const _UnknownGame();

    // The other launch games, at the foot of the page.
    final moreGames = [
      for (final other in registry.launch)
        if (other.gameType != definition.gameType) other,
    ];

    // The hub's rule: 36 Questions starts need Couples.
    final access = ref.watch(premiumAccessProvider);
    bool plusFor(GameDefinition d) =>
        d.gameType == '36_questions' &&
        access.shouldMark(PremiumNeed.couples);

    final controller = definition.controller;
    final live = controller?.watchLanding(ref);

    if (controller == null ||
        live == null ||
        !_canOpen(definition, live.status)) {
      return GameLandingScreen(
        definition: definition,
        state: const GameLandingState(status: GameLandingStatus.comingSoon),
        onHowToPlay: _howToPlay(definition),
        moreGames: moreGames,
        onOpenGame: _openGame,
        plusFor: plusFor,
      );
    }

    // Kept live while the page is open: a game starting or ending on
    // either phone counts at once (the events invalidate the stats).
    ref.listen<AsyncValue<void>>(gameSessionEventsProvider, (_, __) {});
    final stats = ref.watch(gamePlayStatsProvider(widget.gameType));

    final waitingOn = live.sessionId;
    final entries = [
      // Waiting is information, not a button, so the game itself is a row:
      // its own screen is where a pick is changed, a nudge sent or an
      // invitation cancelled.
      if (live.status == GameLandingStatus.waiting && waitingOn != null)
        GameEntry(
          title: GameText.openGame(AppLocalizations.of(context)!),
          onTap:
              (_) => _runOnce(
                () => controller.openSession(
                  context,
                  ref,
                  sessionId: waitingOn,
                ),
              ),
        ),
      for (final entry in controller.entries(context, ref, live))
        GameEntry(
          title: entry.title,
          subtitle: entry.subtitle,
          trailing: entry.trailing,
          onTap:
              entry.onTap == null
                  ? null
                  : (rowContext) => _runOnce(() => entry.onTap!(rowContext)),
        ),
    ];

    return GameLandingScreen(
      definition: definition,
      state: live,
      entries: entries,
      busy: tapHeld,
      onPrimary: () => _runOnce(() => controller.onPrimary(context, ref, live)),
      onRemind:
          live.canRemind
              ? () => _runOnce(() => controller.onRemind(context, ref, live))
              : null,
      onHowToPlay: _howToPlay(definition),
      stats: stats,
      moreGames: moreGames,
      onOpenGame: _openGame,
      plusFor: plusFor,
    );
  }

  /// A coming-soon game opens only on a game already under way: one started
  /// before it was pulled back stays reachable, but a new one cannot begin.
  /// Its controller reads `fresh` when nothing is in progress, which would
  /// otherwise show an enabled Play.
  static bool _canOpen(GameDefinition definition, GameLandingStatus status) {
    if (definition.availability == GameAvailability.launch) return true;
    return switch (status) {
      GameLandingStatus.invited ||
      GameLandingStatus.yourTurn ||
      GameLandingStatus.waiting => true,
      _ => false,
    };
  }

  VoidCallback? _howToPlay(GameDefinition definition) {
    if (definition.howToPlay.isEmpty && definition.howToPlayOf == null) {
      return null;
    }
    return () => showGameHowToPlay(context, definition: definition);
  }
}

/// A route naming a game this build does not know: one added to the
/// database first, or a stale link.
class _UnknownGame extends StatelessWidget {
  const _UnknownGame();

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      // The grey every not-yet-playable game wears: no game's colour.
      theme: const GameTheme(primary: GameColors.comingSoon),
      title: GameText.games(AppLocalizations.of(context)!),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            GameText.notAvailable(AppLocalizations.of(context)!),
            textAlign: TextAlign.center,
            style: const TextStyle(color: GameTheme.onGround, fontSize: 17),
          ),
        ),
      ),
    );
  }
}
