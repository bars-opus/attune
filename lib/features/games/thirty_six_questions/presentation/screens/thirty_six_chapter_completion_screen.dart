// lib/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_completion_screen.dart

import 'dart:async';

import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_chapter_close.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/start_thirty_six.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// A chapter's end, on the shell's completion screen.
///
/// Drawn by the session router once every question of the chapter is
/// revealed. A chapter still in play is closed through the write gate
/// (thirtySixChapterCloseProvider); one that already reads completed (a
/// finished chapter reopened from its chat card) is not closed again. Then
/// it says who showed up, the reflection when one arrives, View answers,
/// and where the journey goes next, decided from the journey as it is now:
/// its end, the next chapter, the chapter already in play, or nothing.
/// Nobody is scored. The win sound is the completion screen's, once, as it
/// arrives.
class ThirtySixChapterCompletionScreen extends ConsumerStatefulWidget {
  final String sessionId;
  final int chapter;

  const ThirtySixChapterCompletionScreen({
    super.key,
    required this.sessionId,
    required this.chapter,
    this.witness,
  });

  /// Handed on to [GameCompleteScreen.witness]: whether the completion
  /// sounds.
  final GameEndWitness? witness;

  @override
  ConsumerState<ThirtySixChapterCompletionScreen> createState() =>
      _ThirtySixChapterCompletionScreenState();
}

class _ThirtySixChapterCompletionScreenState
    extends ConsumerState<ThirtySixChapterCompletionScreen>
    with
        ThirtySixLegacyRoute<ThirtySixChapterCompletionScreen>,
        GameWriteGates<ThirtySixChapterCompletionScreen> {
  @override
  String get legacySessionId => widget.sessionId;

  /// Closing the chapter. Once it went through, until the chapter has been
  /// read again with data, nothing here takes a tap; drawn again then by
  /// the router, the buttons are the player's.
  late final GameWriteGate _close = writeGate(
    rereading:
        () => thirtySixChapterRereading(
          ProviderScope.containerOf(context, listen: false),
          widget.sessionId,
        ),
  );

  /// Inviting to the next chapter. The screen leaves once it worked.
  late final GameWriteGate _invite = writeGate(rereading: () => true);

  /// The chapter's journey, once the chapter is closed: by this screen's
  /// close, or found closed already. Null until then.
  String? _journeyId;

  /// What the journey, read after the close, says comes next. Null while it
  /// is read, and when nothing does.
  _Next? _next;

  /// The journey has been read (or its read failed): until then no primary
  /// is offered, so no button changes under a finger.
  bool _journeyRead = false;

  /// One thread in the answers, once one has arrived.
  String? _reflection;

  /// Which ask of the reflection is the latest: an older one coming back
  /// late changes nothing.
  int _reflectionAsk = 0;

  bool _opened = false;
  bool _reflectionAsked = false;
  bool _left = false;

  /// The chapter's answers are open over this screen: a second tap on View
  /// answers pushes nothing.
  bool _viewing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    // About to be replaced: the router that replaces it closes the chapter.
    if (openedByLegacyRoute) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final chapter =
        container
            .read(thirtySixChapterSnapshotProvider(widget.sessionId))
            .valueOrNull;
    if (chapter != null && chapter.status == 'completed') {
      // Finished already: reopened from its chat card, or drawn again by
      // the router after this visit's close (its error screen, Try again).
      // Nothing is closed again; the journey says what comes next.
      _journeyId = chapter.journeyId;
      _askReflection(chapter.journeyId);
      unawaited(_readJourney(chapter.journeyId));
      return;
    }
    // Still in play, every round revealed: closed. Not from
    // didChangeDependencies: the write redraws this screen as it starts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _closeChapter();
    });
  }

  Future<void> _closeChapter() async {
    // Read before the first await: the re-read is asked for even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = widget.sessionId;
    final close = thirtySixChapterCloseProvider(sessionId);
    final closed = await _close.run(() async {
      // One still running is waited for. One that has come back -- a
      // failure, or what an earlier visit was told -- is dropped, so the
      // server is asked again: asked again, it answers as the journey is
      // now (whether it is complete).
      if (container.exists(close) && !container.read(close).isLoading) {
        container.invalidate(close);
      }
      _journeyId = (await container.read(close.future)).journeyId;
    });
    // Failed: said in place, with Try again, and nothing is read again.
    if (!closed) return;
    // The router reads the chapter again: completed from now on, so a
    // screen it makes again (after its error screen and Try again) finds
    // it closed and closes nothing.
    refreshThirtySixChapter(container, sessionId);
    // Where the couple stands has moved on: the landing page reads it
    // again.
    container.invalidate(thirtySixStandingProvider);
    final journeyId = _journeyId;
    if (mounted && journeyId != null) {
      _askReflection(journeyId);
      unawaited(_readJourney(journeyId));
    }
  }

  /// The journey as it is now, and what this end offers next from it:
  /// completed, its end; in progress with a chapter in play (any number),
  /// that chapter; in progress with none in play and this chapter's next
  /// one next, that one; anything else (ended, a later chapter already
  /// done), nothing. A read that fails offers nothing and says nothing:
  /// the chapter itself is closed.
  Future<void> _readJourney(String journeyId) async {
    final repository = ref.read(thirtySixQuestionRepositoryProvider);
    final following = widget.chapter + 1;
    _Next? next;
    try {
      final journey = await repository.getJourney(journeyId);
      if (journey == null || journey.isAbandoned) {
        next = null;
      } else if (journey.isCompleted || journey.isFullyCompleted) {
        next = const _Next.journeyEnd();
      } else if (journey.isInProgress) {
        final inPlay = [
          for (final chapter in await repository.getJourneyChapters(journeyId))
            if (chapter.isInvited || chapter.isActive) chapter,
        ];
        if (inPlay.isNotEmpty) {
          final playing = inPlay.firstWhere(
            (chapter) => chapter.chapterNumber == journey.nextChapter,
            orElse: () => inPlay.first,
          );
          next = _Next.inPlay(playing.chapterNumber, playing.sessionId);
        } else if (journey.nextChapter == following &&
            following <= thirtySixChapters.length) {
          next = _Next.start(following);
        }
      }
    } catch (error) {
      next = null;
      debugPrint('36 Questions: the journey did not read: $error');
    }
    if (!mounted) return;
    setState(() {
      _next = next;
      _journeyRead = true;
    });
  }

  /// Read, then generated when there is none. Best-effort: the screen never
  /// waits for it, and one that fails is simply not shown.
  void _askReflection(String journeyId) {
    if (_reflectionAsked) return;
    _reflectionAsked = true;
    final ask = ++_reflectionAsk;
    final repository = ref.read(thirtySixQuestionRepositoryProvider);
    final chapter = widget.chapter;
    unawaited(() async {
      try {
        final reflection =
            await repository.getChapterReflection(
              journeyId: journeyId,
              chapter: chapter,
            ) ??
            await repository.generateChapterReflection(
              journeyId: journeyId,
              chapter: chapter,
            );
        final observation = reflection['observation'];
        if (observation is! String || observation.trim().isEmpty) return;
        if (mounted && ask == _reflectionAsk) {
          setState(() => _reflection = observation.trim());
        }
      } catch (error) {
        debugPrint('36 Questions: the chapter reflection did not load: $error');
      }
    }());
  }

  /// Asks, invites the partner to [chapter], and opens it in this screen's
  /// place.
  Future<void> _startChapter(String journeyId, int chapter) async {
    String? sessionId;
    final sent = await _invite.run(() async {
      sessionId = await inviteToThirtySixChapter(
        context,
        ref,
        journeyId: journeyId,
        chapter: chapter,
      );
    });
    // Failed: said in place, and nothing is read again. Declined: as it
    // was.
    if (!sent || !mounted) return;
    context.pushReplacementNamed('thirtySixSession', extra: sessionId);
  }

  void _seeJourney() {
    if (_left) return;
    _left = true;
    context.pushReplacementNamed(
      'thirtySixJourneyCompletion',
      extra: widget.sessionId,
    );
  }

  /// The chapter in play, opened in this screen's place: nothing is sent
  /// and nothing asked.
  void _continueChapter(String sessionId) {
    if (_left) return;
    _left = true;
    context.pushReplacementNamed('thirtySixSession', extra: sessionId);
  }

  /// The chapter's answers, over this screen. Back from them, the
  /// reflection is asked for again (an answer removed there may have been
  /// what it was drawn from): the old one is cleared first.
  Future<void> _viewAnswers() async {
    if (_viewing) return;
    _viewing = true;
    try {
      await context.pushNamed(
        'thirtySixChapterHistory',
        extra: (sessionId: widget.sessionId, chapter: widget.chapter),
      );
    } finally {
      _viewing = false;
    }
    final journeyId = _journeyId;
    if (!mounted || journeyId == null) return;
    setState(() => _reflection = null);
    _reflectionAsked = false;
    _askReflection(journeyId);
  }

  @override
  Widget build(BuildContext context) {
    // Opened by its older route: about to hand over to the session router,
    // which shows whatever the chapter calls for.
    if (openedByLegacyRoute) return const ThirtySixLoadingScreen();
    final l = AppLocalizations.of(context)!;
    final journeyId = _journeyId;
    if (journeyId == null) {
      if (!_close.failed) return const ThirtySixLoadingScreen();
      return ThirtySixStatusScreen(
        icon: Icons.cloud_off_rounded,
        title: l.games_thirtySix_chapterNotClosed,
        actionLabel: GameText.tryAgain(l),
        onAction: _closeChapter,
      );
    }

    // Never waited for: no name is "your partner".
    final partnerName = ref.watch(partnerNameProvider).valueOrNull;
    final partner = GameText.partnerLabel(l, partnerName);
    final quiet = _close.quiet || _invite.quiet || _left;
    final failure =
        _invite.failed ? thirtySixStartFailureText(l, _invite.error!) : null;

    // Decided from the journey read after the close; none while it is out.
    final next = _journeyRead ? _next : null;
    final String? primaryLabel;
    final VoidCallback? onPrimary;
    switch (next?.kind) {
      case _NextKind.journeyEnd:
        primaryLabel = l.games_thirtySix_seeYourJourney;
        onPrimary = _seeJourney;
      case _NextKind.start:
        final chapter = next!.chapter!;
        primaryLabel = l.games_thirtySix_startChapter(chapter);
        onPrimary = () => _startChapter(journeyId, chapter);
      case _NextKind.inPlay:
        final sessionId = next!.sessionId!;
        primaryLabel = l.games_thirtySix_continueChapter(next.chapter!);
        onPrimary = () => _continueChapter(sessionId);
      case null:
        primaryLabel = null;
        onPrimary = null;
    }

    return GameCompleteScreen(
      theme: thirtySixTheme,
      headline: thirtySixChapterTitle(l, widget.chapter),
      word: l.games_thirtySix_completeWord.toUpperCase(),
      names: [l.games_thirtySix_you, partner],
      onPlayAgain: onPrimary,
      primaryLabel: primaryLabel ?? GameText.playAgain(l),
      primaryIcon: Icons.arrow_forward_rounded,
      busy: quiet,
      onBackToGames: () => backToGames(context),
      witness: widget.witness,
      // Drawn only once the chapter is known closed (_journeyId above):
      // found completed, or this screen's own close has come back.
      sessionId: widget.sessionId,
      summary: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.games_thirtySix_chapterShowedUp(
              partner,
              thirtySixChapterName(l, widget.chapter),
            ),
            textAlign: TextAlign.center,
            style: thirtySixSummaryStyle,
          ),
          if (_reflection != null) ...[
            const SizedBox(height: 24),
            ThirtySixReflectionTile(
              label: l.games_thirtySix_reflectionThread,
              text: _reflection!,
            ),
          ],
          const SizedBox(height: 20),
          GameSecondaryButton(
            label: l.games_thirtySix_viewAnswers,
            onTap: quiet ? null : _viewAnswers,
          ),
          if (failure != null) ...[
            const SizedBox(height: 16),
            GameFailureLine(text: failure),
          ],
        ],
      ),
    );
  }
}

enum _NextKind { journeyEnd, start, inPlay }

/// What a chapter's end offers next.
class _Next {
  const _Next.journeyEnd()
    : kind = _NextKind.journeyEnd,
      chapter = null,
      sessionId = null;

  /// The next chapter, to invite the partner to.
  const _Next.start(int this.chapter)
    : kind = _NextKind.start,
      sessionId = null;

  /// The chapter already in play: [sessionId], chapter [chapter].
  const _Next.inPlay(int this.chapter, String this.sessionId)
    : kind = _NextKind.inPlay;

  final _NextKind kind;
  final int? chapter;
  final String? sessionId;
}

/// A completion's line about who showed up: white, on the backdrop, which
/// is still the game's purple on a short screen.
const TextStyle thirtySixSummaryStyle = TextStyle(
  color: GameTheme.onGround,
  fontSize: 18,
  fontWeight: FontWeight.w800,
  height: 1.3,
);

/// A reflection on a white tile: [label] over [text], in the tiles' dark
/// ink.
class ThirtySixReflectionTile extends StatelessWidget {
  const ThirtySixReflectionTile({
    super.key,
    required this.label,
    required this.text,
  });

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return GameTile(
      radius: 20,
      depth: 6,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: GameTheme.tileInk,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: GameTheme.tileInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            text,
            // A paragraph, at a regular weight: the screen's own is heavy.
            style: const TextStyle(
              color: GameTheme.tileInk,
              fontSize: 16,
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
