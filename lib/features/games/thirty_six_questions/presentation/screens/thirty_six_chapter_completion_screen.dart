// lib/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_completion_screen.dart

import 'dart:async';

import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// A chapter's end, on the shell's completion screen.
///
/// Drawn by the session router once every question of the chapter is
/// revealed. Opened, it closes the chapter through its write gate (once
/// per session for the app run: thirtySixChapterCloseProvider), and then
/// says who showed up, the reflection when one arrives, View answers, and
/// where the journey goes next: the next chapter, or the journey's end.
/// Nobody is scored. The win sound is the completion screen's, once, as it
/// arrives.
class ThirtySixChapterCompletionScreen extends ConsumerStatefulWidget {
  final String sessionId;
  final int chapter;

  const ThirtySixChapterCompletionScreen({
    super.key,
    required this.sessionId,
    required this.chapter,
  });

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

  /// What the close came to; null until it has worked.
  ThirtySixChapterClosed? _closed;

  /// One thread in the answers, once one has arrived.
  String? _reflection;

  bool _opened = false;
  bool _reflectionAsked = false;
  bool _left = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    // About to be replaced: the router that replaces it closes the chapter.
    if (openedByLegacyRoute) return;
    final close = thirtySixChapterCloseProvider(widget.sessionId);
    final container = ProviderScope.containerOf(context, listen: false);
    final known = container.exists(close) ? container.read(close) : null;
    if (known is AsyncData<ThirtySixChapterClosed> && _closedThisVisit) {
      // Closed already on this visit, by this screen before the router
      // made it again: the router has just read the chapter, and nothing
      // is written again.
      _closed = known.value;
      _askReflection(known.value.journeyId);
      return;
    }
    // Not from didChangeDependencies: the write redraws this screen as it
    // starts.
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
      _closed = await container.read(close.future);
    });
    // Failed: said in place, with Try again, and nothing is read again.
    if (!closed) return;
    // This visit knows: the screen made again by the router (after its
    // error screen and Try again) does not close the chapter again.
    if (mounted) _markClosedThisVisit();
    refreshThirtySixChapter(container, sessionId);
    // Where the couple stands has moved on: the landing page reads it
    // again.
    container.invalidate(thirtySixStandingProvider);
    final journeyId = _closed?.journeyId;
    if (mounted && journeyId != null) _askReflection(journeyId);
  }

  /// Where this visit of the route keeps that the chapter was closed. The
  /// route's own storage: it outlives this screen's State (the router makes
  /// a new one after its error screen and Try again) and goes with the
  /// route, so the next visit asks the server again.
  String get _closedMark => 'thirty-six-chapter-closed-${widget.sessionId}';

  bool get _closedThisVisit =>
      PageStorage.maybeOf(context)?.readState(
        context,
        identifier: _closedMark,
      ) ==
      true;

  void _markClosedThisVisit() {
    PageStorage.maybeOf(
      context,
    )?.writeState(context, true, identifier: _closedMark);
  }

  /// Read, then generated when there is none. Best-effort: the screen never
  /// waits for it, and one that fails is simply not shown.
  void _askReflection(String journeyId) {
    if (_reflectionAsked) return;
    _reflectionAsked = true;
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
        if (mounted) setState(() => _reflection = observation.trim());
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

  void _viewAnswers() {
    unawaited(
      context.pushNamed(
        'thirtySixChapterHistory',
        extra: (sessionId: widget.sessionId, chapter: widget.chapter),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Opened by its older route: about to hand over to the session router,
    // which shows whatever the chapter calls for.
    if (openedByLegacyRoute) return const ThirtySixLoadingScreen();
    final closed = _closed;
    if (closed == null) {
      if (!_close.failed) return const ThirtySixLoadingScreen();
      return ThirtySixStatusScreen(
        icon: Icons.cloud_off_rounded,
        title: 'This chapter could not be closed.',
        actionLabel: GameStrings.tryAgain,
        onAction: _closeChapter,
      );
    }

    // Never waited for: no name is "your partner".
    final partnerName = ref.watch(partnerNameProvider).valueOrNull;
    final partner = GameStrings.partnerLabel(partnerName);
    final quiet = _close.quiet || _invite.quiet || _left;
    final next = widget.chapter + 1;
    final failure =
        _invite.failed ? thirtySixStartFailureText(_invite.error!) : null;

    String? primaryLabel;
    VoidCallback? onPrimary;
    if (closed.journeyCompleted) {
      primaryLabel = 'See your journey';
      onPrimary = _seeJourney;
    } else if (next <= thirtySixChapters.length) {
      primaryLabel = 'Start Chapter $next';
      onPrimary = () => _startChapter(closed.journeyId, next);
    }

    return GameCompleteScreen(
      theme: thirtySixTheme,
      headline: thirtySixChapterTitle(widget.chapter),
      word: 'COMPLETE',
      names: ['You', partner],
      onPlayAgain: onPrimary,
      primaryLabel: primaryLabel ?? GameStrings.playAgain,
      primaryIcon: Icons.arrow_forward_rounded,
      busy: quiet,
      onBackToGames: () => Navigator.of(context).maybePop(),
      summary: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'You and $partner showed up for '
            '${thirtySixChapterName(widget.chapter)}.',
            textAlign: TextAlign.center,
            style: thirtySixSummaryStyle,
          ),
          if (_reflection != null) ...[
            const SizedBox(height: 24),
            ThirtySixReflectionTile(
              label: 'One thread in your answers',
              text: _reflection!,
            ),
          ],
          const SizedBox(height: 20),
          GameSecondaryButton(
            label: 'View answers',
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
            style: const TextStyle(
              color: GameTheme.tileInk,
              fontSize: 16,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
