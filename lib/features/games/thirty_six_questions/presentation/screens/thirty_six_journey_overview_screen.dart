// lib/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_overview_screen.dart

import 'dart:async';

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_route_resume.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    show gameSessionEventsProvider;
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_chapter.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_journey.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_completed_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/start_thirty_six.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_end_journey.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Your journey: where each of the three chapters stands, and the way into
/// each -- a finished chapter's answers, the chapter in play, or an
/// invitation to the next one.
///
/// Read again when it opens, when the player comes back to it from a
/// chapter, and when one of the couple's sessions changes. While the
/// journey is in progress, Leave game in the gear's settings ends it.
class ThirtySixJourneyOverviewScreen extends ConsumerStatefulWidget {
  final String journeyId;

  const ThirtySixJourneyOverviewScreen({super.key, required this.journeyId});

  @override
  ConsumerState<ThirtySixJourneyOverviewScreen> createState() =>
      _ThirtySixJourneyOverviewScreenState();
}

/// What Your journey stands on, for [journeyId]: the journey, its newest
/// session of each chapter, and each chapter's completed session.
List<ProviderOrFamily> _readsOf(String journeyId) => [
  thirtySixJourneyProvider(journeyId),
  journeyChaptersProvider(journeyId),
  thirtySixCompletedChaptersProvider(journeyId),
];

class _ThirtySixJourneyOverviewScreenState
    extends ConsumerState<ThirtySixJourneyOverviewScreen>
    with
        GameWriteGates<ThirtySixJourneyOverviewScreen>,
        GameRouteResume<ThirtySixJourneyOverviewScreen> {
  /// Inviting to the next chapter. The screen leaves once it worked.
  late final GameWriteGate _invite = writeGate(rereading: () => true);

  /// Asks once and ends once.
  final GameLeaveGate _leave = GameLeaveGate();

  /// The journey was ended from here with nowhere to go back to, and is
  /// being read again: nothing takes a tap, and a re-read that fails is
  /// the error with Try again.
  bool _ending = false;

  /// A chapter or its answers were opened from here: coming back reads the
  /// journey again. (A sheet or a dialog closing over it does not.)
  bool _away = false;

  /// A row's screen is up over this one: a second tap pushes nothing until
  /// this screen is in front again. Reset there, not only when the push
  /// completes: a chapter that replaces its own route (Start Chapter,
  /// Continue Chapter, See your journey, Play again) never completes it.
  bool _opening = false;

  @override
  void onRouteResumed() {
    _opening = false;
    if (!_away) return;
    _away = false;
    _reread();
  }

  void _reread() {
    for (final read in _readsOf(widget.journeyId)) {
      ref.invalidate(read);
    }
  }

  void _openAnswers(String sessionId, int chapter) {
    _open(
      () => context.pushNamed(
        'thirtySixChapterHistory',
        extra: (sessionId: sessionId, chapter: chapter),
      ),
    );
  }

  void _openChapter(String sessionId) {
    _open(() => context.pushNamed('thirtySixSession', extra: sessionId));
  }

  /// Pushes a row's screen once: two quick taps push one.
  void _open(Future<Object?> Function() push) {
    if (_opening) return;
    _opening = true;
    _away = true;
    unawaited(push().whenComplete(() => _opening = false));
  }

  /// Asks, invites the partner to [chapter], and opens it in this screen's
  /// place.
  Future<void> _inviteTo(int chapter) async {
    String? sessionId;
    final sent = await _invite.run(() async {
      sessionId = await inviteToThirtySixChapter(
        context,
        ref,
        journeyId: widget.journeyId,
        chapter: chapter,
      );
    });
    // Failed: said under the rows, and nothing is read again. Declined: as
    // it was.
    if (!sent || !mounted) return;
    context.pushReplacementNamed('thirtySixSession', extra: sessionId);
  }

  /// Leave game, from the gear: the sheet closes, the player is asked, and
  /// the journey ends for both, with the chapter in play if there is one.
  Future<void> _leaveGame(
    List<ThirtySixQuestionChapter> chapters,
    String? partnerName,
  ) async {
    if (!mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final journeyId = widget.journeyId;
    // Asked, ended, said if it failed; ended, the chapter in play keeps
    // nothing typed and the landing page reads where the couple stands
    // again.
    final result = await endThirtySixJourney(
      context,
      _leave,
      container: container,
      journeyId: journeyId,
      partnerName: partnerName,
      inPlay: [
        for (final chapter in chapters)
          if (chapter.isInvited || chapter.isActive) chapter.sessionId,
      ],
    );
    if (result != GameLeaveResult.left || !mounted) return;
    // Back to where the player came from, by this screen's own route (a
    // sheet opened again while the end ran is closed, never taken for the
    // way back). With nowhere to go back to, the journey is read again
    // here, and shows that it has ended: marked, so a re-read that fails
    // is the gate's error with Try again.
    leaveGameByItsRoute(
      context,
      reread: () {
        if (mounted) setState(() => _ending = true);
        gameWriteLanded(container, journeyId, _readsOf(journeyId));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final journeyId = widget.journeyId;
    // Watched here, so the invitation's question names the partner. Never
    // waited for: no name is "your partner".
    final partnerName = ref.watch(partnerNameProvider).valueOrNull;
    final l = AppLocalizations.of(context)!;

    // The gate holds the rules of the reads: read again when this screen
    // opens, whenever one of the couple's sessions changes (the partner
    // joined, invited, or ended the journey), and by Try again; the last
    // screen kept over a refresh the player did not cause; and after the
    // journey was ended from here, a re-read that fails is the error.
    return GameSessionGate(
      key: ValueKey(journeyId),
      sessionId: journeyId,
      live: gameSessionEventsProvider,
      reads: _readsOf(journeyId),
      // A failed read is kept for the rest of the app run: Try again drops
      // the journey, and the relationship and name read with it.
      retryAlso: [currentRelationshipIdProvider, partnerNameProvider],
      signedIn: true,
      loading: (_) => const ThirtySixLoadingScreen(),
      signIn:
          (_) => ThirtySixStatusScreen(
            icon: Icons.lock_outline_rounded,
            title: GameText.signInToContinue(l),
          ),
      error: (_, retry, busy) => _failed(retry, busy),
      builder: (_, gate) => _gated(gate, partnerName),
    );
  }

  /// The error with Try again.
  Widget _failed(VoidCallback retry, bool busy) {
    final l = AppLocalizations.of(context)!;
    return ThirtySixStatusScreen(
      icon: Icons.cloud_off_rounded,
      title: GameText.somethingWentWrong(l),
      actionLabel: GameText.tryAgain(l),
      onAction: retry,
      busy: busy,
    );
  }

  Widget _gated(GameGate gate, String? partnerName) {
    final journeyId = widget.journeyId;
    // Asked for together: each read below is first watched inside the
    // data of the one above it, and a read nobody watches is not started,
    // so the opening would otherwise wait for them one after another.
    gate.watch(journeyChaptersProvider(journeyId));
    gate.watch(thirtySixCompletedChaptersProvider(journeyId));
    return gate.when(
      thirtySixJourneyProvider(journeyId),
      data:
          (journey) => gate.when(
            journeyChaptersProvider(journeyId),
            data:
                (chapters) => gate.when(
                  thirtySixCompletedChaptersProvider(journeyId),
                  data:
                      (completed) => _screen(
                        gate,
                        journey,
                        chapters,
                        completed,
                        partnerName,
                      ),
                ),
          ),
    );
  }

  Widget _screen(
    GameGate gate,
    ThirtySixQuestionJourney? journey,
    List<ThirtySixQuestionChapter> chapters,
    Map<int, String> completed,
    String? partnerName,
  ) {
    final journeyId = widget.journeyId;
    final l = AppLocalizations.of(context)!;
    // Ended from here: quiet until every read is back with data.
    if (_ending) {
      final reads = [
        gate.watch(thirtySixJourneyProvider(journeyId)),
        gate.watch(journeyChaptersProvider(journeyId)),
        gate.watch(thirtySixCompletedChaptersProvider(journeyId)),
      ];
      // A read that fails while the end's re-reads land (a session event
      // dropped them again) is kept on screen by the gate, as a refresh
      // the player did not cause: here it is the error with Try again, or
      // the rows would stay quiet with nothing to bring them back.
      if (reads.any((read) => read.hasError)) {
        return _failed(gate.retry, reads.any((read) => read.isLoading));
      }
      if (!reads.any(gameRereading)) _ending = false;
    }

    if (journey == null) {
      return ThirtySixStatusScreen(
        icon: Icons.search_off_rounded,
        title: l.games_thirtySix_journeyNotFound,
        actionLabel: GameText.backToGames(l),
        onAction: () => backToGames(context),
      );
    }

    final screen = ThirtySixScaffold(
      title: l.games_thirtySix_yourJourney,
      child: _journey(journey, chapters, completed, partnerName),
    );
    final inProgress = journey.isInProgress && !journey.isFullyCompleted;
    // Ended from here and being read again: Leave game is not offered (it
    // would be a row that asks nothing, under a sheet left open).
    if (!inProgress || _ending) return screen;
    return GameLeaveScope(
      onLeave: () => _leaveGame(chapters, partnerName),
      label: thirtySixEndJourneyLabel(l),
      child: screen,
    );
  }

  Widget _journey(
    ThirtySixQuestionJourney journey,
    List<ThirtySixQuestionChapter> chapters,
    Map<int, String> completed,
    String? partnerName,
  ) {
    final l = AppLocalizations.of(context)!;
    final quiet = _invite.quiet || _ending;
    final inProgress = journey.isInProgress && !journey.isFullyCompleted;
    final inPlay =
        inProgress
            ? chapters.where((chapter) => chapter.isInvited || chapter.isActive)
            : const <ThirtySixQuestionChapter>[];
    final String line;
    if (journey.isAbandoned) {
      line = l.games_thirtySix_journeyEnded;
    } else if (journey.isCompleted || journey.isFullyCompleted) {
      line = l.games_thirtySix_journeyComplete;
    } else {
      line = l.games_thirtySix_journeyChapterOf(
        journey.nextChapter,
        thirtySixChapters.length,
      );
    }

    _ChapterRow row(int number) {
      final title = thirtySixChapterTitle(l, number);
      final finishedAt = _completedAt(journey, number);
      if (finishedAt != null) {
        final sessionId = completed[number];
        return _ChapterRow(
          title: title,
          subtitle: MyDateFormat.join([
            l.games_thirtySix_completed,
            MyDateFormat.toDate(finishedAt.toLocal()),
          ]),
          mark: _Mark.done,
          action: sessionId == null ? null : l.games_thirtySix_view,
          onTap:
              sessionId == null || quiet
                  ? null
                  : () => _openAnswers(sessionId, number),
        );
      }
      final playing = inPlay.where((chapter) => chapter.chapterNumber == number);
      if (playing.isNotEmpty) {
        final sessionId = playing.first.sessionId;
        return _ChapterRow(
          title: title,
          subtitle: l.games_thirtySix_inProgress,
          mark: _Mark.current,
          number: number,
          onTap: quiet ? null : () => _openChapter(sessionId),
        );
      }
      if (inProgress && inPlay.isEmpty && number == journey.nextChapter) {
        return _ChapterRow(
          title: title,
          subtitle: l.games_thirtySix_invitePartner(
            GameText.partnerLabel(l, partnerName),
          ),
          mark: _Mark.current,
          number: number,
          onTap: quiet ? null : () => _inviteTo(number),
        );
      }
      return _ChapterRow(
        title: title,
        subtitle:
            !journey.isInProgress
                ? l.games_thirtySix_ended
                : number > 1
                ? l.games_thirtySix_afterChapter(number - 1)
                : l.games_thirtySix_next,
        mark: _Mark.later,
        number: number,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          line,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: GameTheme.onGround,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 20),
        for (final info in thirtySixChapters) ...[
          row(info.number),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        GameWriteStatus(
          working: _invite.busy != null,
          failed: _invite.failed,
          failureText:
              _invite.failed
                  ? thirtySixStartFailureText(l, _invite.error!)
                  : GameText.notThrough(l),
        ),
      ],
    );
  }
}

/// When the journey says chapter [number] was finished: the journey's own
/// date, whatever the newest session of that chapter is.
DateTime? _completedAt(ThirtySixQuestionJourney journey, int number) {
  return switch (number) {
    1 => journey.chapter1CompletedAt,
    2 => journey.chapter2CompletedAt,
    3 => journey.chapter3CompletedAt,
    _ => null,
  };
}

enum _Mark { done, current, later }

/// One chapter of the journey: a single control, its title over where it
/// stands, the action at its end. With no [onTap] it takes no tap.
class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.title,
    required this.subtitle,
    required this.mark,
    this.number,
    this.action,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final _Mark mark;
  final int? number;

  /// Said at the row's end ("View"); a chevron when it opens something
  /// else.
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final current = mark == _Mark.current;
    final primary = thirtySixTheme.primary;
    final Widget badge = Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: mark == _Mark.done ? primary : null,
        border:
            mark == _Mark.done
                ? null
                : Border.all(
                  color: current ? primary : GameTheme.hairline,
                  width: 2,
                ),
      ),
      child:
          mark == _Mark.done
              ? const Icon(
                Icons.check_rounded,
                size: 20,
                color: GameTheme.onGround,
              )
              : Text(
                '${number ?? ''}',
                style: TextStyle(
                  color:
                      current ? GameTheme.onGround : GameTheme.mutedOnGround,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
    );
    final Widget? end;
    if (action != null) {
      end = Text(
        action!,
        style: const TextStyle(
          color: GameTheme.onGround,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      );
    } else if (onTap != null) {
      end = const Icon(
        Icons.chevron_right_rounded,
        color: GameTheme.onGround,
        size: 24,
      );
    } else if (mark == _Mark.later) {
      end = const Icon(
        Icons.lock_outline_rounded,
        color: GameTheme.mutedOnGround,
        size: 18,
      );
    } else {
      end = null;
    }

    return Semantics(
      key: ValueKey('thirty-six-journey-row-$title'),
      container: true,
      button: true,
      enabled: onTap != null,
      excludeSemantics: true,
      label: '$title, $subtitle',
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: GameTheme.raised,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: current ? primary : GameTheme.hairline,
              width: current ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              badge,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: GameTheme.onGround,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: GameTheme.mutedOnGround,
                        fontSize: 14,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (end != null) ...[const SizedBox(width: 12), end],
            ],
          ),
        ),
      ),
    );
  }
}
