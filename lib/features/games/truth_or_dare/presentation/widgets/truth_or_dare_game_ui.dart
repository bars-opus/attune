import 'dart:async';

import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/platform/shell/game_round_count.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_paper.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Truth or Dare's own palette.
///
/// The game has one irreducible idea -- a card with two faces -- so the
/// palette is built around a pair: truth is cool and considered, dare is
/// warm and forward. Every screen borrows one of the two, which is what
/// lets a player know which half of the game they are in before reading
/// a word.
///
/// Carries the session's tone down the tree.
///
/// Without this every widget would need a `tone` parameter it does not
/// use, purely to forward it to the one that does -- and any widget that
/// forgot would silently render a Playful colour inside a Spicy session,
/// which is exactly what happened before this existed.
class TruthOrDareToneScope extends InheritedWidget {
  const TruthOrDareToneScope({
    super.key,
    required this.tone,
    required super.child,
  });

  final String? tone;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TruthOrDareToneScope>()?.tone;

  @override
  bool updateShouldNotify(TruthOrDareToneScope old) => old.tone != tone;
}

/// Truth or Dare's colours.
///
/// One palette, whatever the app theme is doing: every screen of the game
/// sits on the games' dark ground, so a light app no longer gets light
/// cards. Truth, dare and the five tones keep the colours they had in a
/// dark app.
@immutable
class TruthOrDarePalette {
  const TruthOrDarePalette({
    required this.truth,
    required this.dare,
    required this.truthSurface,
    required this.dareSurface,
    required this.canvas,
    required this.panel,
    required this.ink,
    required this.mutedInk,
    required this.line,
    required this.toneAccent,
  });

  final Color truth;
  final Color dare;
  final Color truthSurface;
  final Color dareSurface;
  final Color canvas;
  final Color panel;
  final Color ink;
  final Color mutedInk;
  final Color line;

  /// The session's tone.
  final Color toneAccent;

  static TruthOrDarePalette of(BuildContext context, {String? tone}) {
    return TruthOrDarePalette(
      truth: const Color(0xFF6FD3E8),
      dare: const Color(0xFFFF9E6B),
      // Dark fills: the ink reads on both at well over 4.5:1.
      truthSurface: const Color(0xFF16303A),
      dareSurface: const Color(0xFF3A2618),
      canvas: GameTheme.ground,
      panel: GameTheme.raised,
      ink: GameTheme.onGround,
      mutedInk: GameTheme.mutedOnGround,
      line: GameTheme.hairline,
      // Falls back to the scope, so a widget deep in the tree gets the
      // session's tone without being handed it.
      toneAccent: _toneAccent(tone ?? TruthOrDareToneScope.of(context)),
    );
  }

  /// Tone reads as temperature, not decoration.
  ///
  /// All five server-side tones are covered. An unhandled tone would fall
  /// to the playful green, which would quietly tell an Intimate session
  /// it was something lighter.
  static Color _toneAccent(String? tone) {
    switch (tone) {
      case 'connecting':
        return const Color(0xFF7FB2FF);
      case 'romantic':
        return const Color(0xFFFF9BB5);
      case 'intimate':
        return const Color(0xFF9E7BFF);
      case 'spicy':
        return const Color(0xFFFF7A5C);
      case 'playful':
      default:
        return const Color(0xFF7BD88F);
    }
  }

  Color accentFor(String kind) => kind == 'dare' ? dare : truth;
  Color surfaceFor(String kind) => kind == 'dare' ? dareSurface : truthSurface;
}

/// The game's dark theme over [child], for a dialog, sheet or menu a
/// screen opens from its own context.
///
/// That context sits above the screen's GameBackdrop, so what it opens
/// would otherwise take the app's theme: light, in a light app, over a dark
/// game. A widget inside the screen's body is already under the backdrop's
/// theme and does not need this.
Widget truthOrDareDarkTheme(BuildContext context, {required Widget child}) {
  return gameDarkTheme(context, truthOrDareTheme, child: child);
}

/// Leave game, for the screens of a game in play: the platform's scope.
///
/// The session router puts it around the flip, the partner up, the truth,
/// the dare, watching and the result -- and nowhere else -- so the screens
/// offer it without a constructor of theirs changing: [TruthOrDareScaffold]
/// reads it when its gear is tapped.
typedef TruthOrDareLeaveGame = GameLeaveScope;

/// The frame every Truth or Dare screen sits in: the games shell, in the
/// game's red.
///
/// With a round, the header reads the round over the screen's [title];
/// without, the [title] alone. The gear opens the games' settings, with How
/// to play in Support, and Leave game there while a game is in play (a
/// [TruthOrDareLeaveGame] above). A screen that needs to ask before leaving
/// for now does it through [onBack].
///
/// One scaffold rather than seven hand-built ones, so the round counter,
/// the tone and the safe-area handling cannot drift apart between screens.
class TruthOrDareScaffold extends StatelessWidget {
  const TruthOrDareScaffold({
    super.key,
    required this.child,
    this.title,
    this.roundNumber,
    this.totalRounds,
    this.tone,
    this.onBack,
    this.onHowToPlay,
    this.bottom,
    this.scrollable = false,
  });

  final Widget child;
  final String? title;
  final int? roundNumber;
  final int? totalRounds;
  final String? tone;

  /// Null pops the screen.
  final VoidCallback? onBack;

  /// Null opens the game's rules.
  final VoidCallback? onHowToPlay;

  /// Pinned under the body: the screen's main action.
  final Widget? bottom;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final hasProgress = roundNumber != null && totalRounds != null;
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: child,
    );

    // A tap anywhere outside a field hides the keyboard, so the paper and
    // its buttons can be seen whole. Translucent so taps still reach the
    // envelopes and buttons; out of semantics so it is not one screen-wide
    // unlabelled button.
    return TruthOrDareToneScope(
      tone: tone,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: () => FocusScope.of(context).unfocus(),
        child: GameScaffold(
        theme: truthOrDareTheme,
        title: title ?? AppLocalizations.of(context)!.games_platform_name_truthOrDare,
        onBack: onBack,
        onSettings:
            () => openGameSettings(
              context,
              definition: truthOrDareGame,
              onHowToPlay: onHowToPlay,
              onLeaveGame: TruthOrDareLeaveGame.maybeOf(context)?.onLeave,
            ),
        bottom:
            bottom == null
                ? null
                : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: bottom,
                ),
        body: Column(
          children: [
            // Centred under the header (owner 2026-12-14, as This or That).
            if (hasProgress)
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: GameRoundCount(
                    key: const Key('tod-round-count'),
                    game: 'truth_or_dare',
                    round: roundNumber!,
                    total: totalRounds!,
                  ),
                ),
              ),
            Expanded(
              child:
                  scrollable
                      ? SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Center(child: content),
                      )
                      : Center(child: content),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

/// The line over the two envelopes ("Choose an envelope"). When it goes it
/// fades, and the room it took closes slowly, so the envelopes under it
/// glide up as the chosen one comes forward and do not jump (owner
/// 2026-12-13). Under Reduce Motion it is simply there or not.
class TruthOrDareTurnLine extends StatelessWidget {
  const TruthOrDareTurnLine({super.key, required this.text, required this.shown});

  final String text;
  final bool shown;

  @override
  Widget build(BuildContext context) {
    final line = Padding(
      key: const ValueKey('line'),
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: GameTheme.onGround,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      return shown ? line : const SizedBox.shrink();
    }
    return AnimatedSize(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        // The line on its way out takes no room: it fades where it stood
        // while the room closes under it.
        layoutBuilder:
            (current, previous) => Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                for (final gone in previous)
                  Positioned(top: 0, left: 0, right: 0, child: gone),
                if (current != null) current,
              ],
            ),
        child:
            shown
                ? line
                : const SizedBox(key: ValueKey('none'), width: double.infinity),
      ),
    );
  }
}

/// A turn screen's share of the opening: whether its paper lies open yet,
/// so that what goes with the paper (the line under it, its buttons) comes
/// with it and not under a sealed envelope (owner 2026-12-13).
mixin TruthOrDarePaperOpening<T extends StatefulWidget> on State<T> {
  bool _open = false;
  Timer? _openBy;

  /// The paper lies open.
  bool get paperOpen => _open;

  /// The screen opened on a paper already out: call from initState.
  void paperAlreadyOpen() => _open = true;

  /// A round came in, and its paper is on its way out. Should its opening
  /// ever be cut short, what goes with it still comes.
  void paperComing() {
    if (_open) return;
    _openBy ??= Timer(const Duration(seconds: 5), paperOpened);
  }

  /// The scene's word that the paper lies open.
  void paperOpened() {
    _openBy?.cancel();
    _openBy = null;
    if (!mounted || _open) return;
    setState(() => _open = true);
  }

  @override
  void dispose() {
    _openBy?.cancel();
    super.dispose();
  }
}

/// What goes with an open paper: not there to see, touch or hear until
/// [shown], then faded in. [enter] false is a screen opened on its paper:
/// all there at once.
class TruthOrDareWithPaper extends StatefulWidget {
  const TruthOrDareWithPaper({
    super.key,
    required this.shown,
    this.enter = true,
    required this.child,
  });

  final bool shown;
  final bool enter;
  final Widget child;

  @override
  State<TruthOrDareWithPaper> createState() => _TruthOrDareWithPaperState();
}

class _TruthOrDareWithPaperState extends State<TruthOrDareWithPaper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: widget.shown && !widget.enter ? 1 : 0,
  );
  late final Animation<double> _eased = CurvedAnimation(
    parent: _fade,
    curve: Curves.easeOut,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(TruthOrDareWithPaper old) {
    super.didUpdateWidget(old);
    if (old.shown != widget.shown) _sync();
  }

  void _sync() {
    final target = widget.shown ? 1.0 : 0.0;
    if (_fade.value == target) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _fade.value = target;
    } else if (widget.shown) {
      if (_fade.status != AnimationStatus.forward) _fade.forward();
    } else {
      _fade.value = 0;
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !widget.shown,
      child: ExcludeSemantics(
        excluding: !widget.shown,
        child: FadeTransition(opacity: _eased, child: widget.child),
      ),
    );
  }
}


/// A small capitalised marker: "YOUR TURN", "TRUTH", "DARE".
class TruthOrDareStageLabel extends StatelessWidget {
  const TruthOrDareStageLabel({
    super.key,
    required this.text,
    this.icon,
    this.color,
  });

  final String text;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    final tint = color ?? palette.mutedInk;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: tint),
          const SizedBox(width: 6),
        ],
        Text(
          text.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: tint,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}

/// The prompt itself, on the paper its envelope held ([TruthOrDarePaper],
/// owner 2026-12-13), where no envelope is opening it: the round's result.
///
/// It ARRIVES rather than simply being present: a short rise and fade as
/// the screen opens. Animating it here rather than per-screen means every
/// surface that shows a prompt this way gets the same beat. The turn
/// screens hand the paper itself to the envelope scene, which unfolds it.
class TruthOrDarePromptCard extends StatefulWidget {
  const TruthOrDarePromptCard({
    super.key,
    required this.kind,
    required this.prompt,
    this.author,
    this.compact = false,
    this.said,
  });

  /// 'truth' or 'dare'.
  final String kind;
  final String prompt;
  final String? author;
  final bool compact;

  /// What was said to it, written on the paper under it.
  final TruthOrDarePaperSaid? said;

  @override
  State<TruthOrDarePromptCard> createState() => _TruthOrDarePromptCardState();
}

class _TruthOrDarePromptCardState extends State<TruthOrDarePromptCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final duration = GameMotion.of(context, GameMotion.enter);
    _controller.duration = duration;
    if (duration == Duration.zero) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final card = TruthOrDarePaper(
      kind: widget.kind,
      prompt: widget.prompt,
      author: widget.author,
      compact: widget.compact,
      said: widget.said,
    );

    return FadeTransition(
      opacity: _controller,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(
          CurvedAnimation(parent: _controller, curve: GameMotion.enterCurve),
        ),
        child: card,
      ),
    );
  }
}

/// The game's primary action: the games' white pill.
///
/// [busy] puts a progress ring in the icon's place, and the pill takes no
/// taps until it clears. [kind] no longer picks a colour -- the pill is
/// white for a truth and a dare alike -- and is kept so callers still
/// compile.
class TruthOrDarePrimaryAction extends StatelessWidget {
  const TruthOrDarePrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = 'truth',
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String kind;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: GamePrimaryButton(
        label: label,
        icon: icon,
        onTap: onPressed,
        busy: busy,
      ),
    );
  }
}

/// A slow breathing mark for the waiting states: the games' waiting mark,
/// in the session's tone unless [color] says otherwise.
class TruthOrDareWaitingMark extends StatelessWidget {
  const TruthOrDareWaitingMark({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return GameWaitingMark(
      color: color ?? TruthOrDarePalette.of(context).toneAccent,
    );
  }
}
