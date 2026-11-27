import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_how_to_play_sheet.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The frame every 36 Questions screen sits in: the games shell, in the
/// game's purple.
///
/// The header: the chapter's title small above, and below it in bold
/// 'Question 5 of 12' with [question], or [title] without (as This or That
/// and Truth or Dare draw theirs). The body always scrolls, centred when it
/// fits; [bottom] is pinned. The gear opens the settings, with Leave game
/// when a GameLeaveScope is above.
class ThirtySixScaffold extends StatelessWidget {
  const ThirtySixScaffold({
    super.key,
    required this.child,
    this.title = '36 Questions',
    this.chapter,
    this.question,
    this.questions = 12,
    this.onBack,
    this.onHowToPlay,
    this.bottom,
  });

  final Widget child;
  final String title;

  /// 1, 2 or 3: its title is the header's small line.
  final int? chapter;

  /// The question's number in the chapter.
  final int? question;

  /// How many questions the chapter has.
  final int questions;

  /// Null pops the screen.
  final VoidCallback? onBack;

  /// Null opens the game's rules.
  final VoidCallback? onHowToPlay;

  /// Pinned under the body: the screen's main action.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final chapterTitle =
        chapter == null ? null : thirtySixChapterTitle(chapter!);
    final heading =
        question == null ? title : 'Question $question of $questions';
    return GameScaffold(
      theme: thirtySixTheme,
      title: heading,
      // Without a chapter, a question still says which game it is in.
      subtitle: chapterTitle ?? (question == null ? null : title),
      onBack: onBack,
      onSettings: () {
        // Read when the gear is tapped: the router puts it above the
        // screens of a chapter in play, and nowhere else.
        final leave = GameLeaveScope.maybeOf(context);
        showGameSettingsSheet(
          context,
          definition: thirtySixGame,
          onHowToPlay:
              onHowToPlay ??
              () => showGameHowToPlay(context, definition: thirtySixGame),
          onLeaveGame: leave?.onLeave,
        );
      },
      bottom:
          bottom == null
              ? null
              : Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: bottom,
              ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          const padding = EdgeInsets.fromLTRB(20, 16, 20, 20);
          // At least as tall as the space: a body that fits is centred in
          // it, and one that does not scrolls.
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(
                  0,
                  constraints.maxHeight - padding.vertical,
                ),
              ),
              child: Center(child: child),
            ),
          );
        },
      ),
    );
  }
}

/// The question, on a white tile in the tiles' dark ink.
class ThirtySixQuestionCard extends StatelessWidget {
  const ThirtySixQuestionCard({
    super.key,
    required this.question,
    this.compact = false,
  });

  final String question;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GameTile(
      radius: 22,
      // Flat, never blurred: the shadow is a second rounded rectangle.
      depth: 6,
      padding: EdgeInsets.all(compact ? 18 : 26),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          question,
          style: (compact ? textTheme.titleMedium : textTheme.headlineSmall)
              ?.copyWith(
                color: GameTheme.tileInk,
                fontWeight: FontWeight.w700,
                height: 1.32,
              ),
        ),
      ),
    );
  }
}

/// One person's answer on a dark panel: [label] over [text]; [muted] for a
/// line that is not an answer.
class ThirtySixAnswerPanel extends StatelessWidget {
  const ThirtySixAnswerPanel({
    super.key,
    required this.label,
    required this.text,
    this.muted = false,
    this.trailing,
  });

  final String label;
  final String text;

  /// "Not answered yet", "Removed": said quietly, not as an answer.
  final bool muted;

  /// Beside the label: a small action on the answer.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: GameTheme.raised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GameTheme.hairline),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: textTheme.labelLarge?.copyWith(
                      color: GameTheme.mutedOnGround,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: Text(
                text,
                style: textTheme.bodyLarge?.copyWith(
                  color: muted ? GameTheme.mutedOnGround : GameTheme.onGround,
                  fontStyle: muted ? FontStyle.italic : FontStyle.normal,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// While a chapter is being read: the breathing mark, which holds still
/// under reduced motion, not a spinner.
class ThirtySixLoadingScreen extends StatelessWidget {
  const ThirtySixLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ThirtySixScaffold(child: GameWaitingMark());
  }
}

/// A screen with nothing to play: why, and where to go from here. [busy]
/// while its action is running.
class ThirtySixStatusScreen extends StatelessWidget {
  const ThirtySixStatusScreen({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.busy = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return ThirtySixScaffold(
      bottom:
          label == null || onAction == null
              ? null
              : SizedBox(
                width: double.infinity,
                child: GamePrimaryButton(
                  label: label,
                  onTap: onAction,
                  busy: busy,
                ),
              ),
      child: GameMessage(icon: icon, title: title, message: message),
    );
  }
}

/// The older names of the six screens the session router draws:
/// thirtySixChapterInvitation, thirtySixChapterIntroduction,
/// thirtySixQuestion, thirtySixWaiting, thirtySixReveal,
/// thirtySixChapterCompletion.
const Set<String> thirtySixLegacyRouteNames = {
  'thirtySixChapterInvitation',
  'thirtySixChapterIntroduction',
  'thirtySixQuestion',
  'thirtySixWaiting',
  'thirtySixReveal',
  'thirtySixChapterCompletion',
};

/// For the six screens the router draws. Opened by its older route name, a
/// screen replaces that route with thirtySixSession for [legacySessionId]
/// after its first frame. Known from the first didChangeDependencies on; a
/// screen being replaced starts no write and plays no sound.
///
/// The older routes stay in the app (a notification or an old card may
/// still open one), and the router is where a chapter's screen is chosen
/// from the chapter: a screen opened the old way hands over to it.
mixin ThirtySixLegacyRoute<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  /// The chapter session the router is opened on.
  String get legacySessionId;

  bool? _openedByLegacyRoute;

  /// This screen is its own route, by one of [thirtySixLegacyRouteNames],
  /// and is about to be replaced: it starts no write and plays no sound.
  bool get openedByLegacyRoute {
    final known = _openedByLegacyRoute;
    assert(
      known != null,
      'openedByLegacyRoute is known from the first didChangeDependencies on',
    );
    return known ?? false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_openedByLegacyRoute != null) return;
    final name = ModalRoute.of(context)?.settings.name;
    final legacy = thirtySixLegacyRouteNames.contains(name);
    _openedByLegacyRoute = legacy;
    if (!legacy) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      GoRouter.of(
        context,
      ).pushReplacementNamed('thirtySixSession', extra: legacySessionId);
    });
  }
}
