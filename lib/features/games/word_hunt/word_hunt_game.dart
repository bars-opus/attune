import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    show gameSessionEventsProvider, gameTypeDisplayName;
import 'package:attune/features/games/presentation/widgets/game_icon.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart'
    show WordHuntApiError;
import 'package:attune/features/games/word_hunt/presentation/state/word_hunt_provider.dart'
    show wordHuntGatewayProvider;
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_artwork.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_past_games_sheet.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_sample.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Word Hunt's colour, on every screen of it. The board's found word is
/// drawn in the same green (GameColors.wordHunt).
const GameTheme wordHuntTheme = GameTheme(primary: GameColors.wordHunt);

/// Word Hunt, as the hub and its landing page know it.
final GameDefinition wordHuntGame = GameDefinition(
  gameType: 'word_hunt',
  title: gameTypeDisplayName('word_hunt'),
  collectionLabel: 'Arcade',
  tagline: AppLocalizationsEn().games_platform_tagline_wordHunt,
  theme: wordHuntTheme,
  icon: gameGlyphFor('word_hunt'),
  // The landing page's hero slot is 220 high: four tiles of 42.
  heroBuilder: (context, theme) => const WordHuntSample(side: 168),
  artworkBuilder: wordHuntArtwork,
  howToPlayOf: WordHuntStrings.howToPlay,
  controller: const WordHuntController(),
  // At most three rows, each named for what it opens (decision 29).
  numberedRows: false,
);

/// Reads where the couple stands in Word Hunt and gets a player into it.
///
/// Who is signed in is asked at each use (wordHuntSignedInNowProvider),
/// never kept: the standing is read per account.
class WordHuntController extends GameController {
  const WordHuntController();

  /// The landing pages that have looked at where the couple stands since
  /// they opened, by their element.
  static final Expando<bool> _opened = Expando('Word Hunt landing opened');

  @override
  GameLandingState watchLanding(WidgetRef ref) {
    final account = ref.read(wordHuntSignedInNowProvider)();
    final read = wordHuntStandingProvider(account);

    // Kept for the app run: a page opening asks again rather than showing
    // the last page's answer (kept meanwhile). After its first frame, never
    // in build: another page watching the same read would be told to
    // rebuild while this one is being built. Nothing cached, nothing to do:
    // the watch below makes the first read.
    if (_opened[ref] == null) {
      _opened[ref] = true;
      if (ref.exists(read)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (ref.context.mounted) ref.invalidate(wordHuntStandingProvider);
        });
      }
    }
    // A session event (the partner inviting, joining, declining or
    // cancelling) reads where the couple stands again.
    ref.listen<AsyncValue<void>>(gameSessionEventsProvider, (_, next) {
      if (next.hasValue) ref.invalidate(wordHuntStandingProvider);
    });

    final standing = ref.watch(read);
    final known = standing.valueOrNull;

    // Watched by the standing's partner, never waited for: a name still on
    // its way is "your partner" until it lands.
    final partnerId = known?.partnerId;
    final partnerName =
        partnerId == null
            ? null
            : ref.watch(wordHuntPartnerNameProvider(partnerId)).valueOrNull;

    // Only a read in flight that knows nothing is loading: a read again
    // keeps the button, caption and rows of the last one.
    if (known == null && standing.isLoading) {
      return const GameLandingState(status: GameLandingStatus.loading);
    }
    // A failed read is a fresh start, not a dead button: Play creates, and
    // the server answers with the couple's open hunt if there is one.
    if (known == null) {
      return const GameLandingState(status: GameLandingStatus.fresh);
    }

    final state = wordHuntLandingState(known, partnerName: partnerName);
    // The hunt in play: the partner joining, declining, finishing or the
    // invitation lapsing reads where the couple stands again. Start and a
    // first finish fire nothing: onResume covers those.
    final playing = _inPlay(state);
    if (playing != null) {
      ref.listen<AsyncValue<void>>(gameSessionLiveProvider(playing), (_, next) {
        if (next.hasValue) ref.invalidate(wordHuntStandingProvider);
      });
    }
    return state;
  }

  @override
  void onResume(WidgetRef ref) {
    // A hunt started, joined, played or cancelled from the screens this
    // page opened may not have sent an event: read where it stands again.
    // A couple or a name that failed to read is dropped first: kept with
    // its error, every read after would fail, or name nobody.
    final account = ref.read(wordHuntSignedInNowProvider)();
    if (account != null) {
      _dropFailed(ref, wordHuntCoupleProvider(account));
      final partnerId =
          ref.exists(wordHuntStandingProvider(account))
              ? ref
                  .read(wordHuntStandingProvider(account))
                  .valueOrNull
                  ?.partnerId
              : null;
      if (partnerId != null) {
        _dropFailed(ref, wordHuntPartnerNameProvider(partnerId));
      }
    }
    ref.invalidate(wordHuntStandingProvider);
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
    final account = ref.read(wordHuntSignedInNowProvider)();
    final read = wordHuntStandingProvider(account);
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
          wordHuntStandingProvider(ref.read(wordHuntSignedInNowProvider)()),
        );
        if (now.isLoading && !now.hasValue) return;
        await tap();
      };
    }

    final l = AppLocalizations.of(context)!;
    return [
      // Whatever the button says (decision 28): starting the next hunt does
      // not take the last result away.
      GameEntry(
        title: WordHuntStrings.seeLastHunt(l),
        onTap: guarded(
          () => openSession(context, ref, sessionId: lastFinished),
        ),
      ),
      GameEntry(
        title: WordHuntStrings.pastGames(l),
        // Not awaited: the sheet stays open while a hunt is picked, and the
        // page hears it has closed through onResume.
        onTap: guarded(
          () => unawaited(
            showWordHuntPastGames(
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
    final account = container.read(wordHuntSignedInNowProvider)();
    final String? relationshipId;
    try {
      if (account == null) throw StateError('Nobody is signed in.');
      relationshipId = await _relationshipOf(container, account);
    } catch (error) {
      debugPrint('Word Hunt: the couple did not read: $error');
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
    final couple = wordHuntCoupleProvider(account);
    final found = await wordHuntCoupleOf(
      () => container.read(couple.future),
      () => container.invalidate(couple),
    );
    return found?.relationshipId;
  }

  /// Opens hunt [sessionId]. Not awaited: the push lasts until the hunt is
  /// closed, and the page hears the player is back through onResume. The
  /// session route decides the screen by the hunt's step.
  static void _push(
    BuildContext context, {
    required String relationshipId,
    required String sessionId,
  }) {
    unawaited(
      context.pushNamed(
        'wordHuntGame',
        pathParameters: {'relationshipId': relationshipId},
        queryParameters: {'session': sessionId},
      ),
    );
  }

  /// Creates a hunt -- or is handed the couple's open one, which may be the
  /// partner's invitation or a hunt mid-way -- and opens what it returns. A
  /// failure is said on the page, opens nothing and reads nothing again.
  Future<void> _createAndOpen(BuildContext context) async {
    // Taken before the first await: by the time the server answers, the
    // context may be gone.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = AppLocalizations.of(context)!;
    final container = ProviderScope.containerOf(context, listen: false);
    final ({String relationshipId, String sessionId}) created;
    try {
      created = await createWordHunt(container);
    } catch (error) {
      debugPrint('Word Hunt: the start failed: $error');
      messenger?.showSnackBar(
        SnackBar(content: Text(wordHuntStartFailureText(l, error))),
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

  /// Accepts the partner's invitation, then opens the hunt either way: after
  /// a failure, on its invitation with the failure line showing. A refusal
  /// that says the hunt has moved is news, not a failure (decision 16): the
  /// hunt opens on wherever it now is.
  Future<void> _joinAndOpen(
    BuildContext context,
    WidgetRef ref,
    String sessionId,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    var failed = false;
    try {
      await container.read(wordHuntGatewayProvider).acceptSession(sessionId);
    } on WordHuntApiError catch (error) {
      debugPrint('Word Hunt: Join was refused: ${error.code}');
      failed = !wordHuntRefusalIsNews(error.code);
    } catch (error) {
      debugPrint('Word Hunt: Join failed: $error');
      failed = true;
    }
    // Set to what happened: a Join that works after one that failed clears
    // the flag, so the hunt does not open on a failure that is over.
    container.read(wordHuntJoinFailedProvider(sessionId).notifier).state =
        failed;
    if (!context.mounted) return;
    await openSession(context, ref, sessionId: sessionId);
  }

  /// The hunt in play, as the landing state reads it: none when there is
  /// none open, or the open one reads over.
  static String? _inPlay(GameLandingState state) => switch (state.status) {
    GameLandingStatus.invited ||
    GameLandingStatus.yourTurn ||
    GameLandingStatus.waiting => state.sessionId,
    _ => null,
  };
}
