import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'dart:async';

import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/models/chess_models.dart'
    show ChessApiError;
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/chess/presentation/state/chess_provider.dart'
    show chessGatewayProvider;
import 'package:attune/features/games/chess/presentation/widgets/chess_artwork.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_past_games_sheet.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_settings.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    show gameSessionEventsProvider, gameTypeDisplayName;
import 'package:attune/features/games/presentation/widgets/game_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Chess's colour, on every screen of it.
const GameTheme chessTheme = GameTheme(primary: GameColors.chess);

/// Chess, as the hub and its landing page know it.
final GameDefinition chessGame = GameDefinition(
  gameType: 'chess',
  title: gameTypeDisplayName('chess'),
  collectionLabel: 'Arcade',
  tagline: AppLocalizationsEn().games_platform_tagline_chess,
  theme: chessTheme,
  icon: gameGlyphFor('chess'),
  // The landing page's hero slot is 220 high.
  heroBuilder: (context, theme) => const ChessSample(side: 168),
  // The hub card, the landing page and the chat's tiles: the drawn scene.
  artworkBuilder: chessArtwork,
  howToPlayOf: ChessStrings.howToPlay,
  // Chess's own tab: Show where pieces can go (Decision 13).
  settingsBuilder: (context) => const ChessSettings(),
  controller: const ChessController(),
  // At most two rows, each named for what it opens, as Snakes and
  // Ladders' (its decision 30).
  numberedRows: false,
);

/// Reads where the couple stands in Chess and gets a player
/// into it.
///
/// Who is signed in is asked at each use (chessSignedInNowProvider), never
/// kept: the standing is read per account.
class ChessController extends GameController {
  const ChessController();

  /// The landing pages that have looked at where the couple stands since
  /// they opened, by their element.
  static final Expando<bool> _opened = Expando('Chess landing opened');

  @override
  GameLandingState watchLanding(WidgetRef ref) {
    final account = ref.read(chessSignedInNowProvider)();
    final read = chessStandingProvider(account);

    // Kept for the app run: a page opening asks again rather than showing
    // the last page's answer (kept meanwhile). After its first frame, never
    // in build: another page watching the same read would be told to
    // rebuild while this one is being built. Nothing cached, nothing to do:
    // the watch below makes the first read.
    if (_opened[ref] == null) {
      _opened[ref] = true;
      if (ref.exists(read)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (ref.context.mounted) ref.invalidate(chessStandingProvider);
        });
      }
    }
    // A session event (the partner inviting, joining, declining, cancelling
    // or moving) reads where the couple stands again.
    ref.listen<AsyncValue<void>>(gameSessionEventsProvider, (_, next) {
      if (next.hasValue) ref.invalidate(chessStandingProvider);
    });

    final standing = ref.watch(read);
    final known = standing.valueOrNull;

    // Watched by the standing's partner, never waited for: a name still on
    // its way is "your partner" until it lands.
    final partnerId = known?.partnerId;
    final partnerName =
        partnerId == null
            ? null
            : ref.watch(chessPartnerNameProvider(partnerId)).valueOrNull;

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

    final state = chessLandingState(known, partnerName: partnerName);
    // The game in play: the partner joining, declining, moving or the
    // game lapsing reads where the couple stands again. A start fires
    // nothing: onResume covers it.
    final playing = _inPlay(state);
    if (playing != null) {
      ref.listen<AsyncValue<void>>(gameSessionLiveProvider(playing), (_, next) {
        if (next.hasValue) ref.invalidate(chessStandingProvider);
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
    // chessCoupleOf drops it as it fails.)
    final account = ref.read(chessSignedInNowProvider)();
    if (account != null) {
      final partnerId =
          ref.exists(chessStandingProvider(account))
              ? ref.read(chessStandingProvider(account)).valueOrNull?.partnerId
              : null;
      if (partnerId != null) {
        _dropFailed(ref, chessPartnerNameProvider(partnerId));
      }
    }
    ref.invalidate(chessStandingProvider);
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
    if (state.status == GameLandingStatus.loading) return const [];
    final account = ref.read(chessSignedInNowProvider)();
    final read = chessStandingProvider(account);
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
          chessStandingProvider(ref.read(chessSignedInNowProvider)()),
        );
        if (now.isLoading && !now.hasValue) return;
        await tap();
      };
    }

    return [
      // Whatever the button says: starting the next game does
      // not take the last result away.
      GameEntry(
        title: ChessStrings.seeLastGame(AppLocalizations.of(context)!),
        onTap: guarded(
          () => openSession(context, ref, sessionId: lastFinished),
        ),
      ),
      GameEntry(
        title: ChessStrings.pastGames(AppLocalizations.of(context)!),
        // Not awaited: the sheet stays open while a game is picked, and the
        // page hears it has closed through onResume.
        onTap: guarded(
          () => unawaited(
            showChessPastGames(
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
    final account = container.read(chessSignedInNowProvider)();
    final String? relationshipId;
    try {
      if (account == null) throw StateError('Nobody is signed in.');
      relationshipId = await _relationshipOf(container, account);
    } catch (error) {
      debugPrint('Chess: the couple did not read: ${error.runtimeType}');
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
    final couple = chessCoupleProvider(account);
    final found = await chessCoupleOf(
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
        'chessGame',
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
      created = await createChessGame(container);
    } catch (error) {
      debugPrint('Chess: the start failed: ${error.runtimeType}');
      messenger?.showSnackBar(
        SnackBar(content: Text(chessStartFailureText(l, error))),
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
  /// refusal that says the game has moved (chessRefusalIsNews) is news,
  /// not a failure: the game opens on wherever it now is. Through
  /// chess_accept_session (the gateway's acceptSession), never the generic
  /// accept.
  Future<void> _joinAndOpen(
    BuildContext context,
    WidgetRef ref,
    String sessionId,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    var failed = false;
    try {
      await container.read(chessGatewayProvider).acceptSession(sessionId);
    } on ChessApiError catch (error) {
      debugPrint('Chess: Join was refused: ${error.code}');
      failed = !chessRefusalIsNews(error.code);
    } catch (error) {
      debugPrint('Chess: Join failed: ${error.runtimeType}');
      failed = true;
    }
    // Set to what happened: a Join that works after one that failed clears
    // the flag, so the game does not open on a failure that is over.
    container.read(chessJoinFailedProvider(sessionId).notifier).state = failed;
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
