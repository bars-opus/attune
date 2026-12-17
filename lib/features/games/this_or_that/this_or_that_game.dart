import 'dart:async';

import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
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
import 'package:attune/features/games/this_or_that/data/models/this_or_that_session.dart';
import 'package:attune/features/games/this_or_that/domain/this_or_that_tones.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/start_this_or_that.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';

/// This or That's colour, on every screen of it.
const GameTheme thisOrThatTheme = GameTheme(primary: GameColors.thisOrThat);

/// This or That, as the hub and its landing page know it.
final GameDefinition thisOrThatGame = GameDefinition(
  gameType: 'this_or_that',
  title: gameTypeDisplayName('this_or_that'),
  collectionLabel: 'Quick play',
  tagline: AppLocalizationsEn().games_platform_tagline_thisOrThat,
  theme: thisOrThatTheme,
  icon: gameGlyphFor('this_or_that'),
  heroBuilder: (context, theme) => const _ThisOrThatHero(),
  artworkBuilder: thisOrThatArtwork,
  howToPlayOf:
      (l) => [
        l.games_thisOrThat_howToPlay1,
        l.games_thisOrThat_howToPlay2,
        l.games_thisOrThat_howToPlay3,
        l.games_thisOrThat_howToPlay4,
        l.games_thisOrThat_howToPlay5,
      ],
  controller: const ThisOrThatController(),
);

/// How long the server refuses a second nudge for the same game.
const Duration _nudgeGap = Duration(hours: 4);

/// When a nudge was last sent from the landing page, by session id.
///
/// In memory only: the server refuses a second nudge within [_nudgeGap],
/// so offering one sooner would only end in "could not be sent" for
/// something that worked.
final _nudgeSentProvider = StateProvider.family<DateTime?, String>(
  (ref, sessionId) => null,
);

/// Reads the couple's This or That game and gets a player into it.
class ThisOrThatController extends GameController {
  const ThisOrThatController();

  @override
  GameLandingState watchLanding(WidgetRef ref) {
    // The session is fetched once; a session event (the partner inviting,
    // answering or finishing) fetches it again.
    ref.listen<AsyncValue<void>>(gameSessionEventsProvider, (_, next) {
      if (next.hasValue) {
        ref.invalidate(activeThisOrThatSessionProvider);
        ref.invalidate(thisOrThatPlayStateProvider);
      }
    });

    final active = ref.watch(activeThisOrThatSessionProvider);
    // A game the last read found keeps its state through a re-read (coming
    // back, a partner's move), as the hub and the legacy games do: its
    // button, round and rows stay drawn. Only a read in flight that knows
    // of no game is loading, because only then are tone rows drawn, and a
    // live one from an out-of-date read could start a second game.
    if (active.isLoading && active.valueOrNull == null) {
      return const GameLandingState(status: GameLandingStatus.loading);
    }
    if (!active.hasValue) {
      // A failed read is a fresh start, not a dead button: the game's own
      // screens resume a session that is already open.
      return const GameLandingState(status: GameLandingStatus.fresh);
    }

    final session = active.value;
    if (session == null) {
      // Newest first: the couple's last game was This or That.
      final recent = ref.watch(recentGamesProvider).valueOrNull;
      final lastWasThis =
          recent != null &&
          recent.isNotEmpty &&
          recent.first['game_type'] == 'this_or_that';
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
    // All at once: the round number stays at 1 until the reveal, so the
    // caption counts answers instead, once the play state is read.
    final play =
        session.status == 'active'
            ? ref.watch(thisOrThatPlayStateProvider(session.id)).valueOrNull
            : null;
    return GameLandingState(
      status: live.status,
      sessionId: live.sessionId,
      partnerName: live.partnerName,
      moveKnown: live.moveKnown,
      captionOf:
          play != null && total > 0
              ? (play.iLockedIn
                  ? (l) => l.games_thisOrThat_captionLockedIn
                  : (l) => l.games_thisOrThat_captionAnswered(
                    play.myAnsweredCount,
                    total,
                  ))
              : total > 0
              ? (l) => GameText.roundOf(
                l,
                session.currentRound.clamp(1, total),
                total,
              )
              : live.captionOf,
      // Only a game under way has a round to nudge about: an invitation
      // the partner has not accepted is waiting too.
      canRemind:
          live.status == GameLandingStatus.waiting &&
          session.status == 'active' &&
          _canRemind(ref, session),
    );
  }

  /// Whether the waiting screen would offer a nudge right now, and none
  /// went from this page within the server's gap.
  bool _canRemind(WidgetRef ref, ThisOrThatSession session) {
    final sent = ref.watch(_nudgeSentProvider(session.id));
    if (sent != null && DateTime.now().difference(sent) < _nudgeGap) {
      return false;
    }
    return thisOrThatCanRemind(
      playState:
          ref.watch(thisOrThatPlayStateProvider(session.id)).valueOrNull,
      now: DateTime.now(),
    );
  }

  @override
  void onResume(WidgetRef ref) {
    // A game started, played or finished from the screens this page opened
    // may not have sent an event: fetch where it stands again.
    ref.invalidate(activeThisOrThatSessionProvider);
    ref.invalidate(thisOrThatPlayStateProvider);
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
  Future<void> onRemind(
    BuildContext context,
    WidgetRef ref,
    GameLandingState state,
  ) async {
    final sessionId = state.sessionId;
    if (sessionId == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context)!;
    final partnerName = GameText.partnerLabel(l, state.partnerName?.trim());
    // Read before the wait: the page, and its ref, may be gone after it.
    final sent = ref.read(_nudgeSentProvider(sessionId).notifier);
    try {
      ref.invalidate(sendReminderProvider(sessionId));
      await ref.read(sendReminderProvider(sessionId).future);
      sent.state = DateTime.now();
      // Sent, whatever happens to the page: one that has gone reports
      // nothing, rather than a failure.
      if (!context.mounted) return;
      // A tap felt and no sound: no game event is that alone, so the gear's
      // Vibration switch is asked here.
      if (ref.read(gamePrefsProvider).haptics) {
        ref.read(hapticsProvider).light();
      }
      messenger.showSnackBar(
        SnackBar(content: Text(l.games_thisOrThat_nudgeSent(partnerName))),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l.games_thisOrThat_nudgeFailed)),
      );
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
        for (final tone in thisOrThatTones)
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
                      if (ref.read(activeThisOrThatSessionProvider).isLoading) {
                        return;
                      }
                      await _startAndOpen(context, ref, tone: tone.id);
                    },
          ),
      GameEntry(
        title: l.games_thisOrThat_yourQuestions,
        onTap:
            (rowContext) =>
                unawaited(rowContext.pushNamed('thisOrThatCustomList')),
      ),
      GameEntry(
        title: l.games_thisOrThat_pastGames,
        onTap:
            (rowContext) =>
                unawaited(rowContext.pushNamed('thisOrThatSessionHistory')),
      ),
      GameEntry(
        title: l.games_thisOrThat_fromCommunity,
        onTap:
            (rowContext) => unawaited(
              rowContext.pushNamed(
                'communityFeed',
                queryParameters: const {'type': 'This or That'},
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
    unawaited(context.pushNamed('thisOrThatSessionRouter', extra: sessionId));
  }

  /// Starts a game in [tone] and opens it, unless it did not start.
  Future<void> _startAndOpen(
    BuildContext context,
    WidgetRef ref, {
    required String tone,
  }) async {
    final sessionId = await startThisOrThat(context, ref, tone: tone);
    if (sessionId == null || !context.mounted) return;
    await openSession(context, ref, sessionId: sessionId);
  }
}

/// THIS and THAT, side by side, with a small "or" between.
class _ThisOrThatHero extends StatelessWidget {
  const _ThisOrThatHero();

  static const Color _thisColor = Color(0xFFFF8A76);
  static const Color _thatColor = Color(0xFF8DA7FF);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Semantics(
      label: l.games_thisOrThat_heroSemantics,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _word(l.games_thisOrThat_sideThis.toUpperCase(), _thisColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                l.games_thisOrThat_heroOr,
                style: const TextStyle(
                  color: GameTheme.onGround,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _word(l.games_thisOrThat_sideThat.toUpperCase(), _thatColor),
          ],
        ),
      ),
    );
  }

  /// The accent is the tile's face, not its ink: these colours were chosen
  /// to sit on the dark ground, and as ink on a white face they fall below
  /// 3:1. The tile's own dark ink reads at well over 4.5:1 on either.
  static Widget _word(String word, Color color) {
    return GameTile(
      color: color,
      radius: 16,
      depth: 6,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Text(
        word,
        style: const TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
