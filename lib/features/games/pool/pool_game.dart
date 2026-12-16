import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'dart:async';

import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/models/pool_models.dart'
    show PoolApiError;
import 'package:attune/features/games/pool/presentation/pool_calls.dart';
import 'package:attune/features/games/pool/presentation/state/pool_provider.dart'
    show poolGatewayProvider;
import 'package:attune/features/games/pool/presentation/widgets/pool_artwork.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_past_games_sheet.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_settings.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart'
    show PoolLook;
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    show gameSessionEventsProvider, gameTypeDisplayName;
import 'package:attune/features/games/presentation/widgets/game_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Pool, as the hub and its landing page know it.
final GameDefinition poolGame = GameDefinition(
  gameType: 'pool',
  title: gameTypeDisplayName('pool'),
  collectionLabel: 'Arcade',
  tagline: AppLocalizationsEn().games_platform_tagline_pool,
  theme: PoolLook.theme,
  icon: gameGlyphFor('pool'),
  // The landing page's hero slot is 220 high.
  heroBuilder: (context, theme) => const PoolSample(side: 196),
  // The hub card, the landing page and the chat's tiles.
  artworkBuilder: poolArtwork,
  howToPlayOf: PoolStrings.howToPlay,
  // Pool's own tab: empty until the play screen brings the aim line.
  settingsBuilder: (context) => const PoolSettings(),
  controller: const PoolController(),
  // At most two rows, each named for what it opens, as Chess's.
  numberedRows: false,
);

/// Reads where the couple stands in Pool and gets a player
/// into it.
///
/// Who is signed in is asked at each use (poolSignedInNowProvider), never
/// kept: the standing is read per account.
class PoolController extends GameController {
  const PoolController();

  /// The landing pages that have looked at where the couple stands since
  /// they opened, by their element.
  static final Expando<bool> _opened = Expando('Pool landing opened');

  @override
  GameLandingState watchLanding(WidgetRef ref) {
    final account = ref.read(poolSignedInNowProvider)();
    final read = poolStandingProvider(account);

    // Kept for the app run: a page opening asks again rather than showing
    // the last page's answer (kept meanwhile). After its first frame, never
    // in build: another page watching the same read would be told to
    // rebuild while this one is being built. Nothing cached, nothing to do:
    // the watch below makes the first read.
    if (_opened[ref] == null) {
      _opened[ref] = true;
      if (ref.exists(read)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (ref.context.mounted) ref.invalidate(poolStandingProvider);
        });
      }
    }
    // A session event (the partner inviting, joining, declining, cancelling
    // or moving) reads where the couple stands again.
    ref.listen<AsyncValue<void>>(gameSessionEventsProvider, (_, next) {
      if (next.hasValue) ref.invalidate(poolStandingProvider);
    });

    final standing = ref.watch(read);
    final known = standing.valueOrNull;

    // Watched by the standing's partner, never waited for: a name still on
    // its way is "your partner" until it lands.
    final partnerId = known?.partnerId;
    final partnerName =
        partnerId == null
            ? null
            : ref.watch(poolPartnerNameProvider(partnerId)).valueOrNull;

    // Only a read in flight that knows nothing is loading: a read again
    // keeps the button, caption and rows of the last one.
    if (known == null && standing.isLoading) {
      return const GameLandingState(status: GameLandingStatus.loading);
    }
    // A failed read is a fresh start, not a dead button: Play creates, and
    // the server answers with the couple's open game if there is one.
    if (known == null) {
      return const GameLandingState(status: GameLandingStatus.fresh);
    }

    final state = poolLandingState(known, partnerName: partnerName);
    // The game in play: the partner joining, declining, moving or the
    // game lapsing reads where the couple stands again. A start fires
    // nothing: onResume covers it.
    final playing = _inPlay(state);
    if (playing != null) {
      ref.listen<AsyncValue<void>>(gameSessionLiveProvider(playing), (_, next) {
        if (next.hasValue) ref.invalidate(poolStandingProvider);
      });
    }
    return state;
  }

  @override
  void onResume(WidgetRef ref) {
    // A game started, joined, played or cancelled from the screens this
    // page opened may not have sent an event: read where it stands again.
    // A name that failed to read is dropped first: kept with its error, it
    // would name nobody. (A couple that failed needs no drop here:
    // poolCoupleOf drops it as it fails.)
    final account = ref.read(poolSignedInNowProvider)();
    if (account != null) {
      final partnerId =
          ref.exists(poolStandingProvider(account))
              ? ref.read(poolStandingProvider(account)).valueOrNull?.partnerId
              : null;
      if (partnerId != null) {
        _dropFailed(ref, poolPartnerNameProvider(partnerId));
      }
    }
    ref.invalidate(poolStandingProvider);
  }

  static void _dropFailed<T>(WidgetRef ref, FutureProvider<T> provider) {
    if (ref.exists(provider) && ref.read(provider).hasError) {
      ref.invalidate(provider);
    }
  }

  @override
  Future<void> onPrimary(
    BuildContext context,
    WidgetRef ref,
    GameLandingState state,
  ) async {
    // The status decides, never the id.
    switch (state.status) {
      case GameLandingStatus.fresh:
      case GameLandingStatus.finished:
        await _createAndOpen(context);
      case GameLandingStatus.invited:
        final sessionId = state.sessionId;
        if (sessionId == null) return;
        await _joinAndOpen(context, ref, sessionId);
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
    final l = AppLocalizations.of(context)!;
    if (state.status == GameLandingStatus.loading) return const [];
    final account = ref.read(poolSignedInNowProvider)();
    final read = poolStandingProvider(account);
    final lastFinished =
        ref.exists(read) ? ref.read(read).valueOrNull?.lastFinishedId : null;
    if (lastFinished == null) return const [];

    /// [tap], unless where the couple stands is being read with nothing
    /// known (another account signed in since the rows were drawn): a row
    /// drawn from an earlier read opens nothing until this one is back.
    ///
    /// Every tap uses the page's [context], not the row's: a re-read while
    /// it runs can redraw the rows, and what it opens must still open.
    FutureOr<void> Function(BuildContext) guarded(
      FutureOr<void> Function() tap,
    ) {
      return (_) async {
        final now = ref.read(
          poolStandingProvider(ref.read(poolSignedInNowProvider)()),
        );
        if (now.isLoading && !now.hasValue) return;
        await tap();
      };
    }

    return [
      // Whatever the button says: starting the next game does
      // not take the last result away.
      GameEntry(
        title: PoolStrings.seeLastGame(l),
        onTap: guarded(
          () => openSession(context, ref, sessionId: lastFinished),
        ),
      ),
      GameEntry(
        title: PoolStrings.pastGames(l),
        // Not awaited: the sheet stays open while a game is picked, and the
        // page hears it has closed through onResume.
        onTap: guarded(
          () => unawaited(
            showPoolPastGames(
              context,
              onOpen: (sessionId) {
                if (!context.mounted) return;
                unawaited(openSession(context, ref, sessionId: sessionId));
              },
            ),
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
    // Taken before the first await: by the time the couple is read, the
    // context may be gone.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = AppLocalizations.of(context)!;
    final container = ProviderScope.containerOf(context, listen: false);
    final account = container.read(poolSignedInNowProvider)();
    final String? relationshipId;
    try {
      if (account == null) throw StateError('Nobody is signed in.');
      relationshipId = await _relationshipOf(container, account);
    } catch (error) {
      debugPrint('Pool: the couple did not read: ${error.runtimeType}');
      messenger?.showSnackBar(
        SnackBar(content: Text(GameText.couldNotStart(l))),
      );
      return;
    }
    if (relationshipId == null) {
      messenger?.showSnackBar(
        SnackBar(content: Text(GameText.needsRelationship(l))),
      );
      return;
    }
    if (!context.mounted) return;
    _push(context, relationshipId: relationshipId, sessionId: sessionId);
  }

  /// The relationship of [account]'s couple, or null. A read that fails,
  /// or finds none, is dropped: kept, every later open would meet it for
  /// the rest of the app run.
  static Future<String?> _relationshipOf(
    ProviderContainer container,
    String account,
  ) async {
    final couple = poolCoupleProvider(account);
    final found = await poolCoupleOf(
      () => container.read(couple.future),
      () => container.invalidate(couple),
    );
    return found?.relationshipId;
  }

  /// Opens game [sessionId]. Not awaited: the push lasts until the game is
  /// closed, and the page hears the player is back through onResume. The
  /// session route decides the screen by the game's step.
  static void _push(
    BuildContext context, {
    required String relationshipId,
    required String sessionId,
  }) {
    unawaited(
      context.pushNamed(
        'poolGame',
        pathParameters: {'relationshipId': relationshipId},
        queryParameters: {'session': sessionId},
      ),
    );
  }

  /// Creates a game -- or is handed the couple's open one, which may be the
  /// partner's invitation or a game mid-way -- and opens what it returns. A
  /// failure is said on the page, opens nothing and reads nothing again.
  Future<void> _createAndOpen(BuildContext context) async {
    // Taken before the first await: by the time the server answers, the
    // context may be gone.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = AppLocalizations.of(context)!;
    final container = ProviderScope.containerOf(context, listen: false);
    final ({String relationshipId, String sessionId}) created;
    try {
      created = await createPoolGame(container);
    } catch (error) {
      debugPrint('Pool: the start failed: ${error.runtimeType}');
      messenger?.showSnackBar(
        SnackBar(content: Text(poolStartFailureText(l, error))),
      );
      return;
    }
    if (!context.mounted) return;
    _push(
      context,
      relationshipId: created.relationshipId,
      sessionId: created.sessionId,
    );
  }

  /// Accepts the partner's invitation, then opens the game either way:
  /// after a failure, on its invitation with the failure line showing. A
  /// refusal that says the game has moved (poolRefusalIsNews) is news,
  /// not a failure: the game opens on wherever it now is. Through
  /// pool_accept_session (the gateway's acceptSession), never the generic
  /// accept.
  Future<void> _joinAndOpen(
    BuildContext context,
    WidgetRef ref,
    String sessionId,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    var failed = false;
    try {
      await container.read(poolGatewayProvider).acceptSession(sessionId);
    } on PoolApiError catch (error) {
      debugPrint('Pool: Join was refused: ${error.code}');
      failed = !poolRefusalIsNews(error.code);
    } catch (error) {
      debugPrint('Pool: Join failed: ${error.runtimeType}');
      failed = true;
    }
    // Set to what happened: a Join that works after one that failed clears
    // the flag, so the game does not open on a failure that is over.
    container.read(poolJoinFailedProvider(sessionId).notifier).state = failed;
    if (!context.mounted) return;
    await openSession(context, ref, sessionId: sessionId);
  }

  /// The game in play, as the landing state reads it: none when there is
  /// none open, or the open one reads over.
  static String? _inPlay(GameLandingState state) => switch (state.status) {
    GameLandingStatus.invited ||
    GameLandingStatus.yourTurn ||
    GameLandingStatus.waiting => state.sessionId,
    _ => null,
  };
}
