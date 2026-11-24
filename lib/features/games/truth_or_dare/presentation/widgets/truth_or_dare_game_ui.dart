import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_how_to_play_sheet.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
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
  return Theme(
    data: gameMaterialTheme(context, truthOrDareTheme),
    child: child,
  );
}

/// Leave game, for the screens of a game in play.
///
/// The session router puts it around the flip, the partner up, the truth,
/// the dare, watching and the result -- and nowhere else -- so the screens
/// offer it without a constructor of theirs changing: [TruthOrDareScaffold]
/// reads it when its gear is tapped.
class TruthOrDareLeaveGame extends InheritedWidget {
  const TruthOrDareLeaveGame({
    super.key,
    required this.onLeave,
    required super.child,
  });

  /// Asks, and ends the game, with the settings sheet still open. Asked
  /// from the router's own context: the screen whose gear was tapped may
  /// have been replaced behind the sheet by then (the partner moved).
  final VoidCallback onLeave;

  /// The nearest one above [context], read without depending on it: it is
  /// only asked for when the gear is tapped.
  static TruthOrDareLeaveGame? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TruthOrDareLeaveGame>();

  @override
  bool updateShouldNotify(TruthOrDareLeaveGame oldWidget) => false;
}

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
    this.title = 'Truth or Dare',
    this.roundNumber,
    this.totalRounds,
    this.tone,
    this.onBack,
    this.onHowToPlay,
    this.bottom,
    this.scrollable = false,
  });

  final Widget child;
  final String title;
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

    return TruthOrDareToneScope(
      tone: tone,
      child: GameScaffold(
        theme: truthOrDareTheme,
        title:
            hasProgress
                ? GameStrings.roundOf(roundNumber!, totalRounds!)
                : title,
        subtitle: hasProgress ? title : null,
        onBack: onBack,
        onSettings: () {
          final leave = TruthOrDareLeaveGame.maybeOf(context);
          showGameSettingsSheet(
            context,
            definition: truthOrDareGame,
            onHowToPlay:
                onHowToPlay ??
                () => showGameHowToPlay(context, definition: truthOrDareGame),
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
        body: Column(
          children: [
            if (hasProgress)
              _TurnProgressTrack(
                value:
                    totalRounds == 0
                        ? 0
                        : roundNumber!.clamp(0, totalRounds!) / totalRounds!,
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
    );
  }
}

/// The thin track under the header: how far through the game the couple
/// is. It grows to its value rather than fading in, so it needs no Opacity
/// widget.
class _TurnProgressTrack extends StatelessWidget {
  const _TurnProgressTrack({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: GameMotion.of(context, GameMotion.enter),
      curve: GameMotion.enterCurve,
      builder:
          (context, progress, _) => LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            // White on a dark track: it sits on the red, where a tone's
            // colour would not show.
            backgroundColor: palette.line,
            valueColor: AlwaysStoppedAnimation<Color>(palette.ink),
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

/// The prompt itself, on a tile in the colour of the face it belongs to.
///
/// One tile-shaped panel with a hard shadow, like every piece in the games.
/// It ARRIVES rather than simply being present: a short rise and fade as
/// the screen opens. Animating it here rather than per-screen means every
/// surface that shows a prompt gets the same beat, and none of them can
/// forget it.
class TruthOrDarePromptCard extends StatefulWidget {
  const TruthOrDarePromptCard({
    super.key,
    required this.kind,
    required this.prompt,
    this.author,
    this.compact = false,
  });

  /// 'truth' or 'dare'.
  final String kind;
  final String prompt;
  final String? author;
  final bool compact;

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
    final palette = TruthOrDarePalette.of(context);
    final accent = palette.accentFor(widget.kind);
    final textTheme = Theme.of(context).textTheme;
    final compact = widget.compact;

    final card = GameTile(
      color: palette.surfaceFor(widget.kind),
      radius: 22,
      // The shadow sits 6 down and 3.6 to the right: flat, never blurred.
      depth: 6,
      padding: EdgeInsets.all(compact ? 18 : 26),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TruthOrDareStageLabel(
              text: widget.kind,
              icon:
                  widget.kind == 'dare'
                      ? Icons.local_fire_department_rounded
                      : Icons.psychology_alt_rounded,
              color: accent,
            ),
            SizedBox(height: compact ? 10 : 16),
            Text(
              widget.prompt,
              style: (compact ? textTheme.titleMedium : textTheme.headlineSmall)
                  ?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w600,
                    height: 1.32,
                  ),
            ),
            if (widget.author != null) ...[
              const SizedBox(height: 14),
              Text(
                'Written by ${widget.author}',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.mutedInk,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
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

/// A slow breathing mark for the waiting states.
///
/// Three dots that pulse in sequence. Deliberately unhurried: the player
/// is waiting on a person, not a server, and a fast spinner would imply
/// something is loading and stuck.
class TruthOrDareWaitingMark extends StatefulWidget {
  const TruthOrDareWaitingMark({super.key, this.color});

  final Color? color;

  @override
  State<TruthOrDareWaitingMark> createState() => _TruthOrDareWaitingMarkState();
}

class _TruthOrDareWaitingMarkState extends State<TruthOrDareWaitingMark>
    with SingleTickerProviderStateMixin {
  // One breath: a loop's period, not a transition, so it has no
  // GameMotion name. Under reduced motion it does not run at all.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  // didChangeDependencies, not initState: reduceMotionOf reads MediaQuery,
  // and an inherited widget cannot be read before initState completes.
  // Reading it here also means the mark stops if the setting changes
  // mid-session rather than staying stuck however it started.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    final tint = widget.color ?? palette.toneAccent;

    if (reduceMotionOf(context)) {
      return Icon(Icons.more_horiz_rounded, color: tint, size: 28);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder:
          (context, _) => CustomPaint(
            size: const Size(56, 14),
            painter: _WaitingDotsPainter(_controller.value, tint),
          ),
    );
  }
}

class _WaitingDotsPainter extends CustomPainter {
  const _WaitingDotsPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const count = 3;
    final gap = size.width / (count + 1);
    for (var i = 0; i < count; i++) {
      // Offset per dot so they breathe in sequence rather than together.
      final phase = (progress + (i / count)) % 1;
      final swell = 0.5 + 0.5 * math.sin(phase * 2 * math.pi);
      canvas.drawCircle(
        Offset(gap * (i + 1), size.height / 2),
        3 + swell * 2.4,
        Paint()..color = color.withValues(alpha: 0.35 + swell * 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(_WaitingDotsPainter old) =>
      old.progress != progress || old.color != color;
}
