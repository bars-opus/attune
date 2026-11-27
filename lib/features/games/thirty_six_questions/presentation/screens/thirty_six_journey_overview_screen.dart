// lib/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_overview_screen.dart

import 'dart:async';

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_route_resume.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    show gameSessionEventsProvider;
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_chapter.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_journey.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_completed_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/start_thirty_six.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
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

  /// Every read has come back since this screen opened: until then it is
  /// loading, never the last visit's journey.
  bool _settled = false;

  /// A read since this screen opened has brought data: a re-read the
  /// player did not cause that fails keeps the journey on screen.
  bool _shown = false;

  /// The journey was ended from here with nowhere to go back to, and is
  /// being read again: nothing takes a tap, and a re-read that fails is
  /// the error with Try again.
  bool _ending = false;

  /// A chapter or its answers were opened from here: coming back reads the
  /// journey again. (A sheet or a dialog closing over it does not.)
  bool _away = false;

  @override
  void initState() {
    super.initState();
    // Every read is kept for the app run: opened again, the journey is read
    // again. Through the container: the ref cannot be used before
    // initState has finished.
    final container = ProviderScope.containerOf(context, listen: false);
    for (final read in _readsOf(widget.journeyId)) {
      container.invalidate(read);
    }
  }

  @override
  void onRouteResumed() {
    if (!_away) return;
    _away = false;
    _reread();
  }

  void _reread() {
    for (final read in _readsOf(widget.journeyId)) {
      ref.invalidate(read);
    }
  }

  void _retry() {
    _reread();
    ref.invalidate(currentRelationshipIdProvider);
    ref.invalidate(partnerNameProvider);
  }

  void _openAnswers(String sessionId, int chapter) {
    _away = true;
    unawaited(
      context.pushNamed(
        'thirtySixChapterHistory',
        extra: (sessionId: sessionId, chapter: chapter),
      ),
    );
  }

  void _openChapter(String sessionId) {
    _away = true;
    unawaited(context.pushNamed('thirtySixSession', extra: sessionId));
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
  /// the journey ends for both, with the chapter in play.
  Future<void> _leaveGame(
    List<ThirtySixQuestionChapter> chapters,
    String? partnerName,
  ) async {
    if (!mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final journeyId = widget.journeyId;
    final result = await _leave.run(
      context,
      theme: thirtySixTheme,
      title: 'End this journey?',
      message:
          'The journey ends for you and '
          '${GameStrings.partnerLabel(partnerName)}, and the chapter in '
          'play with it. A new journey starts again from Chapter 1.',
      stayLabel: 'Keep going',
      leaveLabel: 'End journey',
      end:
          () => container
              .read(thirtySixQuestionRepositoryProvider)
              .abandonJourney(journeyId: journeyId),
    );
    switch (result) {
      case GameLeaveResult.stayed:
        return;
      case GameLeaveResult.failed:
        // Nothing is read again: the journey stays as it is on screen.
        if (mounted) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            const SnackBar(content: Text(GameStrings.notThrough)),
          );
        }
      case GameLeaveResult.left:
        // The chapter in play keeps nothing typed, and the landing page
        // reads where the couple stands again.
        for (final chapter in chapters) {
          if (chapter.isInvited || chapter.isActive) {
            container
                .read(thirtySixAnswerDraftProvider(chapter.sessionId).notifier)
                .state = null;
          }
        }
        container.invalidate(thirtySixStandingProvider);
        if (!mounted) return;
        // Back to where the player came from. With nowhere to go back to,
        // the journey is read again here, and shows that it has ended.
        final left = await Navigator.of(context).maybePop();
        if (left) return;
        if (mounted) setState(() => _ending = true);
        for (final read in _readsOf(journeyId)) {
          container.invalidate(read);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final journeyId = widget.journeyId;
    // One of the couple's sessions changed (the partner joined, invited,
    // or ended the journey): read again, keeping the journey on screen.
    ref.listen<AsyncValue<void>>(gameSessionEventsProvider, (_, next) {
      if (next is AsyncData) _reread();
    });
    // Watched here, so the invitation's question names the partner. Never
    // waited for: no name is "your partner".
    final partnerName = ref.watch(partnerNameProvider).valueOrNull;
    final journeyRead = ref.watch(thirtySixJourneyProvider(journeyId));
    final chaptersRead = ref.watch(journeyChaptersProvider(journeyId));
    final completedRead = ref.watch(
      thirtySixCompletedChaptersProvider(journeyId),
    );
    final reads = <AsyncValue<Object?>>[
      journeyRead,
      chaptersRead,
      completedRead,
    ];
    final loading = reads.any((read) => read.isLoading);
    final failed = reads.any((read) => read.hasError);

    if (!_settled) {
      if (loading) return const ThirtySixLoadingScreen();
      _settled = true;
    }
    if (failed && (!_shown || _ending)) {
      return ThirtySixStatusScreen(
        icon: Icons.cloud_off_rounded,
        title: GameStrings.somethingWentWrong,
        actionLabel: GameStrings.tryAgain,
        onAction: _retry,
        busy: loading,
      );
    }
    if (!reads.every((read) => read.hasValue)) {
      return const ThirtySixLoadingScreen();
    }
    if (!loading) {
      _shown = true;
      _ending = false;
    }

    final journey = journeyRead.value;
    if (journey == null) {
      return ThirtySixStatusScreen(
        icon: Icons.search_off_rounded,
        title: 'This journey could not be found.',
        actionLabel: GameStrings.backToGames,
        onAction: () => Navigator.of(context).maybePop(),
      );
    }
    final chapters = chaptersRead.value!;
    final completed = completedRead.value!;

    final screen = ThirtySixScaffold(
      title: 'Your journey',
      child: _journey(journey, chapters, completed, partnerName),
    );
    final inProgress = journey.isInProgress && !journey.isFullyCompleted;
    if (!inProgress) return screen;
    return GameLeaveScope(
      onLeave: () => _leaveGame(chapters, partnerName),
      child: screen,
    );
  }

  Widget _journey(
    ThirtySixQuestionJourney journey,
    List<ThirtySixQuestionChapter> chapters,
    Map<int, String> completed,
    String? partnerName,
  ) {
    final quiet = _invite.quiet || _ending;
    final inProgress = journey.isInProgress && !journey.isFullyCompleted;
    final inPlay =
        inProgress
            ? chapters.where((chapter) => chapter.isInvited || chapter.isActive)
            : const <ThirtySixQuestionChapter>[];
    final String line;
    if (journey.isAbandoned) {
      line = 'This journey has ended';
    } else if (journey.isCompleted || journey.isFullyCompleted) {
      line = 'Journey complete';
    } else {
      line = 'Chapter ${journey.nextChapter} of ${thirtySixChapters.length}';
    }

    _ChapterRow row(int number) {
      final title = thirtySixChapterTitle(number);
      final finishedAt = _completedAt(journey, number);
      if (finishedAt != null) {
        final sessionId = completed[number];
        return _ChapterRow(
          title: title,
          subtitle: MyDateFormat.join([
            'Completed',
            MyDateFormat.toDate(finishedAt.toLocal()),
          ]),
          mark: _Mark.done,
          action: sessionId == null ? null : 'View',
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
          subtitle: 'In progress',
          mark: _Mark.current,
          number: number,
          onTap: quiet ? null : () => _openChapter(sessionId),
        );
      }
      if (inProgress && inPlay.isEmpty && number == journey.nextChapter) {
        return _ChapterRow(
          title: title,
          subtitle: 'Invite ${GameStrings.partnerLabel(partnerName)}',
          mark: _Mark.current,
          number: number,
          onTap: quiet ? null : () => _inviteTo(number),
        );
      }
      return _ChapterRow(
        title: title,
        subtitle:
            !journey.isInProgress
                ? 'Ended'
                : number > 1
                ? 'After Chapter ${number - 1}'
                : 'Next',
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
                  ? thirtySixStartFailureText(_invite.error!)
                  : GameStrings.notThrough,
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
