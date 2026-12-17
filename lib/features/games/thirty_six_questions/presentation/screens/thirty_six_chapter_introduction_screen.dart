import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A chapter's introduction, before its first question: its name, its
/// line and its length, and Begin.
///
/// Drawn by the session router. Begin writes nothing and goes nowhere: it
/// marks this visit begun, and the router draws the question.
class ThirtySixChapterIntroductionScreen extends ConsumerStatefulWidget {
  // Not const, as it never was: the route table builds it, and its source
  // is pinned.
  // ignore: prefer_const_constructors_in_immutables
  ThirtySixChapterIntroductionScreen({
    super.key,
    required this.sessionId,
    required this.chapter,
  });

  final String sessionId;

  /// 1, 2 or 3.
  final int chapter;

  @override
  ConsumerState<ThirtySixChapterIntroductionScreen> createState() =>
      _ThirtySixChapterIntroductionScreenState();
}

class _ThirtySixChapterIntroductionScreenState
    extends ConsumerState<ThirtySixChapterIntroductionScreen>
    with ThirtySixLegacyRoute<ThirtySixChapterIntroductionScreen> {
  @override
  String get legacySessionId => widget.sessionId;

  void _begin() {
    ref.read(gameFeedbackProvider).fire(GameEvent.tap);
    final visit = ref.read(thirtySixVisitProvider(widget.sessionId).notifier);
    visit.state = visit.state.began();
  }

  @override
  Widget build(BuildContext context) {
    // Opened by its older route: about to hand over to the session router,
    // which shows whatever the chapter calls for.
    if (openedByLegacyRoute) return const ThirtySixLoadingScreen();
    final l = AppLocalizations.of(context)!;
    final description = thirtySixChapterDescription(l, widget.chapter);
    return ThirtySixScaffold(
      chapter: widget.chapter,
      bottom: SizedBox(
        width: double.infinity,
        child: GamePrimaryButton(label: l.games_thirtySix_begin, onTap: _begin),
      ),
      child: GameMessage(
        icon: Icons.forum_rounded,
        title: thirtySixChapterTitle(l, widget.chapter),
        message: description.isEmpty ? null : description,
        below: const ThirtySixChapterLength(),
      ),
    );
  }
}

/// "12 questions · about 20 minutes", under a chapter's line.
class ThirtySixChapterLength extends StatelessWidget {
  const ThirtySixChapterLength({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      AppLocalizations.of(
        context,
      )!.games_thirtySix_chapterLength(thirtySixQuestionsPerChapter),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        // White: this is still on the game's colour.
        color: GameTheme.onGround,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    );
  }
}
