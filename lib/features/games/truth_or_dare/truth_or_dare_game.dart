import 'dart:async';

import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_session_status.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    hide
        currentRelationshipIdProvider,
        currentUserIdProvider,
        supabaseClientProvider;
import 'package:attune/features/games/presentation/widgets/game_icon.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_tones.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/start_truth_or_dare.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';

/// Truth or Dare's colour, on every screen of it.
const GameTheme truthOrDareTheme = GameTheme(primary: GameColors.truthOrDare);

/// Truth or Dare, as the hub and its landing page know it.
final GameDefinition truthOrDareGame = GameDefinition(
  gameType: 'truth_or_dare',
  title: gameTypeDisplayName('truth_or_dare'),
  collectionLabel: 'Fun and playful',
  tagline: AppLocalizationsEn().games_platform_tagline_truthOrDare,
  theme: truthOrDareTheme,
  icon: gameGlyphFor('truth_or_dare'),
  heroBuilder: (context, theme) => const _TruthOrDareHero(),
  artworkBuilder: truthOrDareArtwork,
  howToPlayOf:
      (l) => [
        l.games_truthOrDare_howToPlay1,
        l.games_truthOrDare_howToPlay2,
        l.games_truthOrDare_howToPlay3,
        l.games_truthOrDare_howToPlay4,
      ],
  controller: const TruthOrDareController(),
);

/// Reads the couple's Truth or Dare game and gets a player into it.
class TruthOrDareController extends GameController {
  const TruthOrDareController();

  @override
  GameLandingState watchLanding(WidgetRef ref) {
    // The session is fetched once; a session event (the partner inviting,
    // taking a turn or finishing) fetches it again.
    ref.listen<AsyncValue<void>>(gameSessionEventsProvider, (_, next) {
      if (next.hasValue) ref.invalidate(activeTruthOrDareSessionProvider);
    });

    final active = ref.watch(activeTruthOrDareSessionProvider);
    // A game the last read found keeps its state through a re-read (coming
    // back, a partner's move): its button, round and rows stay drawn. Only
    // a read in flight that knows of no game is loading, because only then
    // are tone rows drawn, and a live one from an out-of-date read could
    // start a second game.
    if (active.isLoading && active.valueOrNull == null) {
      return const GameLandingState(status: GameLandingStatus.loading);
    }
    if (!active.hasValue) {
      // A failed read is a fresh start, not a dead button: the repository
      // hands back a game already under way rather than starting another.
      return const GameLandingState(status: GameLandingStatus.fresh);
    }

    final session = active.value;
    if (session == null) {
      // Newest first: the couple's last game was Truth or Dare.
      final recent = ref.watch(recentGamesProvider).valueOrNull;
      final lastWasThis =
          recent != null &&
          recent.isNotEmpty &&
          recent.first['game_type'] == 'truth_or_dare';
      return GameLandingState(
        status:
            lastWasThis ? GameLandingStatus.finished : GameLandingStatus.fresh,
      );
    }

    final live = watchSessionLanding(
      ref,
      sessionId: session.id,
      initiatorId: session.initiatorId,
    );
    final total = session.totalRounds;
    return GameLandingState(
      status: live.status,
      sessionId: live.sessionId,
      partnerName: live.partnerName,
      moveKnown: live.moveKnown,
      captionOf:
          total > 0
              ? (l) => GameText.roundOf(
                l,
                session.currentRound.clamp(1, total),
                total,
              )
              : live.captionOf,
    );
  }

  @override
  void onResume(WidgetRef ref) {
    // A game started, played or finished from the screens this page opened
    // may not have sent an event: fetch where it stands again.
    ref.invalidate(activeTruthOrDareSessionProvider);
    ref.invalidate(recentGamesProvider);
  }

  @override
  Future<void> onPrimary(
    BuildContext context,
    WidgetRef ref,
    GameLandingState state,
  ) async {
    // The status decides, never the id: a fresh or finished state can carry
    // the id of a session that is over, and Play or Play again must start a
    // new game rather than reopen the old one.
    switch (state.status) {
      case GameLandingStatus.fresh:
      case GameLandingStatus.finished:
        await _startAndOpen(context, ref, tone: 'connecting');
      case GameLandingStatus.invited:
      case GameLandingStatus.yourTurn:
      case GameLandingStatus.waiting:
        final sessionId = state.sessionId;
        if (sessionId == null) return;
        await openSession(context, ref, sessionId: sessionId);
      case GameLandingStatus.loading:
      case GameLandingStatus.comingSoon:
        return;
    }
  }

  @override
  List<GameEntry> entries(
    BuildContext context,
    WidgetRef ref,
    GameLandingState state,
  ) {
    final inProgress = switch (state.status) {
      GameLandingStatus.invited ||
      GameLandingStatus.yourTurn ||
      GameLandingStatus.waiting => true,
      // A re-read of a game under way: it is still under way.
      GameLandingStatus.loading => state.sessionId != null,
      _ => false,
    };
    // Still reading where the couple stands: the tones are drawn where they
    // will most likely be, so the list does not jump, but start nothing
    // until the read says no game is on.
    final reading = state.status == GameLandingStatus.loading;
    final l = AppLocalizations.of(context)!;
    return [
      // A new game cannot start while one is under way.
      if (!inProgress)
        for (final tone in truthOrDareTones)
          GameEntry(
            title: tone.label(l),
            subtitle: tone.description(l),
            // Subscriptions phase 3: Spicy and Intimate carry the Plus mark.
            trailing:
                premiumGameTones.contains(tone.id)
                    ? PlusMark(feature: tone.label(l))
                    : null,
            // The page's context, not the row's: a re-read while the game
            // is being created can take the tone rows away, and a game
            // started from a row that is gone must still open.
            onTap:
                reading
                    ? null
                    : (_) async {
                      // Asked again at the tap: coming back to the page
                      // starts a re-read only after the first frame has
                      // drawn these rows from the last one.
                      if (ref
                          .read(activeTruthOrDareSessionProvider)
                          .isLoading) {
                        return;
                      }
                      await _startAndOpen(context, ref, tone: tone.id);
                    },
          ),
      GameEntry(
        title: l.games_truthOrDare_yourPrompts,
        onTap:
            (rowContext) =>
                unawaited(rowContext.pushNamed('customTruthOrDareList')),
      ),
      GameEntry(
        title: l.games_truthOrDare_pastGames,
        onTap:
            (rowContext) =>
                unawaited(rowContext.pushNamed('truthOrDareHistory')),
      ),
      // What CommunityQuestionsEntry(typeFilter: 'Truth') opens.
      GameEntry(
        title: l.games_truthOrDare_fromCommunity,
        onTap:
            (rowContext) => unawaited(
              rowContext.pushNamed(
                'communityFeed',
                queryParameters: const {'type': 'Truth'},
              ),
            ),
      ),
    ];
  }

  @override
  Future<void> openSession(
    BuildContext context,
    WidgetRef ref, {
    required String sessionId,
  }) async {
    // Not awaited: the push lasts until the game is closed, and the page
    // hears the player is back through onResume.
    unawaited(context.pushNamed('truthOrDareSessionRouter', extra: sessionId));
  }

  /// Starts a game in [tone] and opens it, unless it did not start.
  Future<void> _startAndOpen(
    BuildContext context,
    WidgetRef ref, {
    required String tone,
  }) async {
    final sessionId = await startTruthOrDare(context, ref, tone: tone);
    if (sessionId == null || !context.mounted) return;
    await openSession(context, ref, sessionId: sessionId);
  }
}

/// TRUTH and DARE, side by side, with a small "or" between.
class _TruthOrDareHero extends StatelessWidget {
  const _TruthOrDareHero();

  static const Color _dareColor = Color(0xFFFFC53D);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Semantics(
      label: l.games_truthOrDare_heroSemantics,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _word(l.games_truthOrDare_kindTruth.toUpperCase(), GameTheme.tile),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                l.games_truthOrDare_heroOr,
                style: const TextStyle(
                  color: GameTheme.onGround,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _word(l.games_truthOrDare_kindDare.toUpperCase(), _dareColor),
          ],
        ),
      ),
    );
  }

  /// Both words are in the tiles' dark ink, which reads at well over 4.5:1
  /// on the white face and on the yellow one.
  static Widget _word(String word, Color color) {
    return GameTile(
      color: color,
      radius: 16,
      depth: 6,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Text(
        word,
        style: const TextStyle(
          color: GameTheme.tileInk,
          fontSize: 34,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
