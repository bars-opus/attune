import 'dart:async';

import 'package:attune/features/games/platform/feel/game_letter_tiles.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    show gameSessionEventsProvider, gameTypeDisplayName;
import 'package:attune/features/games/presentation/widgets/game_icon.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_journey.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_completed_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/start_thirty_six.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_account.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_questions_artwork.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';

/// 36 Questions' colour, on every screen of it.
const GameTheme thirtySixTheme = GameTheme(
  primary: GameColors.thirtySixQuestions,
);

/// 36 Questions, as the hub and its landing page know it: the title, label,
/// tagline, icon and hero the catalogue gave it before, so no hub picture
/// changes.
final GameDefinition thirtySixGame = GameDefinition(
  gameType: '36_questions',
  title: gameTypeDisplayName('36_questions'),
  collectionLabel: 'Go deeper',
  tagline: AppLocalizationsEn().games_platform_tagline_thirtySix,
  theme: thirtySixTheme,
  icon: gameGlyphFor('36_questions'),
  heroBuilder:
      (context, theme) => const GameLetterTiles(word: '36', tileSize: 52),
  artworkBuilder: thirtySixQuestionsArtwork,
  howToPlayOf:
      (l) => [
        l.games_thirtySix_howToPlay1,
        l.games_thirtySix_howToPlay2,
        l.games_thirtySix_howToPlay3,
        l.games_thirtySix_howToPlay4,
        l.games_thirtySix_howToPlay5,
        l.games_thirtySix_howToPlay6,
      ],
  controller: const ThirtySixController(),
  // Its rows name their own chapters ("Chapter 2: Deeper"): a number in
  // front of them would only muddle which chapter is which.
  numberedRows: false,
);

/// Reads where the couple stands in 36 Questions and gets a player into it.
class ThirtySixController extends GameController {
  const ThirtySixController();

  /// The landing pages that have read where the couple stands since they
  /// opened, by their element.
  static final Expando<bool> _opened = Expando('36 Questions landing opened');

  @override
  GameLandingState watchLanding(WidgetRef ref) {
    // Kept for the app run: a page opening asks again rather than showing
    // the last page's answer (kept meanwhile). After its first frame, never
    // in build: another page watching the same read would be told to
    // rebuild while this one is being built. Nothing cached, nothing to do:
    // the watch below makes the first read.
    if (_opened[ref] == null) {
      _opened[ref] = true;
      final cached = ref.exists(thirtySixStandingProvider);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!ref.context.mounted) return;
        // Read again when something was kept; otherwise only another
        // account signed in since the game's ids were read drops them.
        if (cached) {
          _readAgain(ref);
        } else {
          _followAccount(ref);
        }
      });
    }
    // A session event (the partner inviting, joining or cancelling) reads
    // where the couple stands again.
    ref.listen<AsyncValue<void>>(gameSessionEventsProvider, (_, next) {
      if (next.hasValue) ref.invalidate(thirtySixStandingProvider);
    });

    final standing = ref.watch(thirtySixStandingProvider);
    // Watched, not only read: the starts read the name without waiting for
    // it, and a name nobody has asked for yet would be "your partner" in
    // their dialogs.
    final partnerName = ref.watch(partnerNameProvider).valueOrNull;
    final known = standing.valueOrNull;

    // The chapter in play: a partner's answer or join reads it again.
    final playing = known == null ? null : _inPlay(known);
    if (playing != null) {
      ref.listen<AsyncValue<void>>(gameSessionLiveProvider(playing), (_, next) {
        if (next.hasValue) ref.invalidate(thirtySixStandingProvider);
      });
    }

    // Only a read in flight that knows nothing is loading: a read again
    // keeps the button, caption and rows of the last one.
    if (known == null && standing.isLoading) {
      return const GameLandingState(status: GameLandingStatus.loading);
    }
    // A failed read is a fresh start, not a dead button: the start reads
    // again, and never makes a second journey.
    if (known == null) {
      return const GameLandingState(status: GameLandingStatus.fresh);
    }

    final state = thirtySixLandingState(known, partnerName: partnerName);
    if (known.open?.status == 'completed') {
      // The journey was read before this chapter closed: the chapter it
      // names as next is the one just finished.
      return GameLandingState(
        status: state.status,
        sessionId: state.sessionId,
        partnerName: state.partnerName,
      );
    }
    return state;
  }

  @override
  void onResume(WidgetRef ref) {
    // A chapter started, joined, played or cancelled from the screens this
    // page opened may not have sent an event: read where it stands again.
    _readAgain(ref);
  }

  /// Where the couple stands, read again. A relationship or partner's name
  /// that failed to read is dropped first: both are kept for the app run,
  /// and kept with their error every read after would fail, or name nobody.
  static void _readAgain(WidgetRef ref) {
    _followAccount(ref);
    for (final provider in [
      currentRelationshipIdProvider,
      partnerNameProvider,
    ]) {
      if (ref.exists(provider) && ref.read(provider).hasError) {
        ref.invalidate(provider);
      }
    }
    ref.invalidate(thirtySixStandingProvider);
  }

  /// Another account signed in since the game's ids were read: the reads
  /// kept for the first account are dropped (thirtySixFollowAccount).
  static void _followAccount(WidgetRef ref) {
    thirtySixFollowAccount(
      ProviderScope.containerOf(ref.context, listen: false),
    );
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
        await _startAndOpen(
          context,
          ref,
          () => startThirtySixJourney(
            context,
            ref,
            confirmNewJourney: state.status == GameLandingStatus.finished,
          ),
        );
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
    // Still reading with nothing known: the rows are drawn as they most
    // likely will be, and none of them starts anything.
    final l = AppLocalizations.of(context)!;
    final reading = state.status == GameLandingStatus.loading;
    final standing =
        reading ? null : ref.read(thirtySixStandingProvider).valueOrNull;
    final journey = standing?.journey;
    final shownJourney =
        journey ??
        (standing?.lastJourney?.isCompleted == true
            ? standing!.lastJourney
            : null);

    return [
      for (final info in thirtySixChapters)
        _chapterRow(
          context,
          ref,
          l,
          state,
          standing,
          info.number,
          reading: reading,
        ),
      if (shownJourney != null)
        GameEntry(
          title: l.games_thirtySix_yourJourney,
          onTap:
              (rowContext) => unawaited(
                rowContext.pushNamed(
                  'thirtySixJourneyOverview',
                  extra: shownJourney.id,
                ),
              ),
        ),
      // What CommunityQuestionsEntry() opens: the whole feed.
      GameEntry(
        title: l.games_thirtySix_fromCommunity,
        onTap: (rowContext) => unawaited(rowContext.pushNamed('communityFeed')),
      ),
    ];
  }

  @override
  Future<void> openSession(
    BuildContext context,
    WidgetRef ref, {
    required String sessionId,
  }) async {
    // Not awaited: the push lasts until the chapter is closed, and the page
    // hears the player is back through onResume.
    unawaited(context.pushNamed('thirtySixSession', extra: sessionId));
  }

  /// Chapter [number]'s row, from [standing] (null: not known).
  ///
  /// Every tap uses the page's [context], not the row's: a re-read while it
  /// runs can redraw the rows, and what it opens must still open.
  GameEntry _chapterRow(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    GameLandingState state,
    ThirtySixStanding? standing,
    int number, {
    required bool reading,
  }) {
    final title = thirtySixChapterTitle(l, number);
    final after =
        number > 1 ? l.games_thirtySix_afterChapter(number - 1) : null;

    /// [tap], unless where the couple stands is being read again: a row
    /// drawn from the last read opens nothing until this one is back.
    FutureOr<void> Function(BuildContext)? guarded(
      Future<void> Function() tap,
    ) {
      if (reading) return null;
      return (_) async {
        if (ref.read(thirtySixStandingProvider).isLoading) return;
        await tap();
      };
    }

    final journey = standing?.journey;
    if (standing == null || journey == null) {
      if (number != 1) return GameEntry(title: title, subtitle: after);
      return GameEntry(
        title: title,
        subtitle: l.games_thirtySix_startHere,
        // What the button does.
        onTap: guarded(
          () => _startAndOpen(
            context,
            ref,
            () => startThirtySixJourney(
              context,
              ref,
              confirmNewJourney: state.status == GameLandingStatus.finished,
            ),
          ),
        ),
      );
    }

    // As the landing state reads it: a chapter in play that its own read
    // says has ended is not in play.
    final playing = _inPlay(standing);
    final open = standing.open;
    final closed = open != null && open.status == 'completed' ? open : null;
    bool completed(int chapter) =>
        _stamped(journey, chapter) || closed?.chapter == chapter;

    if (completed(number)) {
      return GameEntry(
        title: title,
        subtitle: l.games_thirtySix_completed,
        onTap: guarded(
          () => _openAnswers(context, ref, standing, journey, closed, number),
        ),
      );
    }
    if (playing != null && _chapterOf(standing, playing) == number) {
      return GameEntry(
        title: title,
        subtitle: l.games_thirtySix_inProgress,
        onTap: guarded(() => openSession(context, ref, sessionId: playing)),
      );
    }
    final next = [
      for (final info in thirtySixChapters)
        if (!completed(info.number)) info.number,
    ];
    if (playing == null && next.isNotEmpty && next.first == number) {
      return GameEntry(
        title: title,
        subtitle: l.games_thirtySix_next,
        onTap: guarded(
          () => _startAndOpen(
            context,
            ref,
            () => inviteToThirtySixChapter(
              context,
              ref,
              journeyId: journey.id,
              chapter: number,
            ),
          ),
        ),
      );
    }
    return GameEntry(title: title, subtitle: after);
  }

  /// Opens the answers of completed chapter [number]: the session the
  /// chapter list or the chapter's own read has, or else the journey's
  /// completed chapters, read again (a newer try of the chapter hides it in
  /// the list).
  Future<void> _openAnswers(
    BuildContext context,
    WidgetRef ref,
    ThirtySixStanding standing,
    ThirtySixQuestionJourney journey,
    ThirtySixChapterSnapshot? closed,
    int number,
  ) async {
    final l = AppLocalizations.of(context)!;
    String? sessionId;
    if (closed?.chapter == number) sessionId = closed!.sessionId;
    for (final chapter in standing.chapters) {
      if (chapter.chapterNumber == number && chapter.isCompleted) {
        sessionId ??= chapter.sessionId;
      }
    }
    if (sessionId == null) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      final container = ProviderScope.containerOf(context, listen: false);
      try {
        // Refreshed, not read: kept for the app run, and a map from before
        // this chapter closed would not have it.
        final completed = await container.refresh(
          thirtySixCompletedChaptersProvider(journey.id).future,
        );
        sessionId = completed[number];
      } catch (error) {
        debugPrint('36 Questions: the chapter\'s answers did not read: $error');
      }
      if (sessionId == null) {
        messenger?.showSnackBar(
          SnackBar(content: Text(GameText.notThrough(l))),
        );
        return;
      }
    }
    if (!context.mounted) return;
    unawaited(
      context.pushNamed(
        'thirtySixChapterHistory',
        extra: (sessionId: sessionId, chapter: number),
      ),
    );
  }

  /// Runs [start] (a new journey, or an invitation to a chapter) and opens
  /// the chapter it gives. A refusal ends it quietly; a failure is said on
  /// the page, opens nothing and reads nothing again.
  Future<void> _startAndOpen(
    BuildContext context,
    WidgetRef ref,
    Future<String> Function() start,
  ) async {
    // Taken before the first await: by the time the server answers, the
    // context may be gone.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = AppLocalizations.of(context)!;
    final String sessionId;
    try {
      sessionId = await start();
    } on GameWriteDeclined {
      return;
    } catch (error) {
      // Subscriptions phase 3: the server refused a new journey for want
      // of a plan (a stale plan state here): the paywall, not a failure.
      if (premiumNeedOf(error) != null && context.mounted) {
        unawaited(showPremiumPaywall(context, PremiumNeed.couples));
        return;
      }
      debugPrint('36 Questions: the start failed: $error');
      messenger?.showSnackBar(
        SnackBar(
          content: Text(thirtySixStartFailureText(l, error)),
        ),
      );
      return;
    }
    if (!context.mounted) return;
    await openSession(context, ref, sessionId: sessionId);
  }

  /// Accepts the partner's invitation, then opens the chapter either way:
  /// after a failure, on its invitation with the failure line showing.
  Future<void> _joinAndOpen(
    BuildContext context,
    WidgetRef ref,
    String sessionId,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final accept = acceptChapterInvitationProvider(sessionId);
    // Kept for the app run: dropped first, so a Join asks the server again
    // instead of replaying an earlier answer.
    container.invalidate(accept);
    try {
      await container.read(accept.future);
    } catch (error) {
      debugPrint('36 Questions: Join failed: $error');
      container.read(thirtySixJoinFailedProvider(sessionId).notifier).state =
          true;
    }
    if (!context.mounted) return;
    await openSession(context, ref, sessionId: sessionId);
  }

  /// The chapter in play, as the landing state reads it: none when its own
  /// read says it has ended.
  static String? _inPlay(ThirtySixStanding standing) =>
      thirtySixLandingState(standing).sessionId;

  /// The chapter number of [sessionId], the chapter in play.
  static int? _chapterOf(ThirtySixStanding standing, String sessionId) {
    final open = standing.open;
    if (open != null && open.sessionId == sessionId) return open.chapter;
    for (final chapter in standing.chapters) {
      if (chapter.sessionId == sessionId) return chapter.chapterNumber;
    }
    return null;
  }

  /// Whether [journey] records chapter [number] as completed.
  static bool _stamped(ThirtySixQuestionJourney journey, int number) =>
      switch (number) {
        1 => journey.chapter1CompletedAt != null,
        2 => journey.chapter2CompletedAt != null,
        3 => journey.chapter3CompletedAt != null,
        _ => false,
      };
}
