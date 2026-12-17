import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/platform/shell/game_round_count.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// This or That's colours.
///
/// One palette, whatever the app theme is doing: every screen of the game
/// sits on the games' dark ground, so a light app no longer gets light
/// cards.
@immutable
class ThisOrThatPalette {
  const ThisOrThatPalette({
    required this.thisColor,
    required this.thatColor,
    required this.thisSurface,
    required this.thatSurface,
    required this.canvas,
    required this.panel,
    required this.ink,
    required this.mutedInk,
    required this.line,
  });

  final Color thisColor;
  final Color thatColor;
  final Color thisSurface;
  final Color thatSurface;
  final Color canvas;
  final Color panel;
  final Color ink;
  final Color mutedInk;
  final Color line;

  static const ThisOrThatPalette _game = ThisOrThatPalette(
    thisColor: Color(0xFFFF8A76),
    thatColor: Color(0xFF8DA7FF),
    thisSurface: Color(0xFF3A2424),
    thatSurface: Color(0xFF202B46),
    canvas: GameTheme.ground,
    panel: GameTheme.raised,
    ink: GameTheme.onGround,
    mutedInk: GameTheme.mutedOnGround,
    line: GameTheme.hairline,
  );

  static ThisOrThatPalette of(BuildContext context) => _game;

  /// The ink for words on a coloured [face] -- a tab, the card, a pick's
  /// tile: white or the tiles' ink, whichever reads better on it.
  ///
  /// One rule for the whole game, so the card, the waiting screen and the
  /// reveal cannot drift apart on what is readable.
  Color inkOn(Color face) =>
      contrast(Colors.white, face) > contrast(GameTheme.tileInk, face)
          ? Colors.white
          : GameTheme.tileInk;

  /// WCAG contrast between two opaque colours.
  static double contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return (la > lb ? la + 0.05 : lb + 0.05) /
        (la > lb ? lb + 0.05 : la + 0.05);
  }
}

/// Whether [name] is the partner's real name: not missing, not blank, and
/// not "Partner", the stand-in the router and providers pass when they
/// found none.
bool thisOrThatPartnerKnown(String? name) => GameStrings.partnerKnown(name);

/// The partner as the game's words say them: their name when it is known,
/// otherwise "your partner" ("Your partner" at the start of a sentence).
/// Never "Partner", and never "both of you".
///
/// The one rule for every This or That screen, so they cannot drift apart.
/// A known name comes back as given.
String thisOrThatPartnerLabel(
  AppLocalizations l,
  String? name, {
  bool sentenceStart = false,
}) => GameText.partnerLabel(l, name, sentenceStart: sentenceStart);

/// The game's dark theme over [child], for a dialog or sheet a screen opens
/// from its own context.
///
/// That context sits above the screen's GameBackdrop, so what it opens
/// would otherwise take the app's theme: light, in a light app, over a dark
/// game. A widget inside the screen's body is already under the backdrop's
/// theme and does not need this.
Widget thisOrThatDarkTheme(BuildContext context, {required Widget child}) {
  return Theme(data: gameMaterialTheme(context, thisOrThatTheme), child: child);
}

/// Every This or That screen's frame: the games shell, in the game's colour.
///
/// The header is the screen's [title]; with a round, "Round 3/10" rolls
/// under the gear. The gear opens the games' settings, with How
/// to play in Support. There is no Leave game there: a screen that needs to
/// ask before leaving does it through [onBack].
class ThisOrThatGameScaffold extends StatelessWidget {
  const ThisOrThatGameScaffold({
    super.key,
    required this.child,
    this.title,
    this.roundNumber,
    this.totalRounds,
    this.onBack,
    this.onHowToPlay,
    this.bottom,
    this.scrollable = false,
  });

  final Widget child;
  final String? title;
  final int? roundNumber;
  final int? totalRounds;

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
    // Under the round count the body starts a little higher: the count
    // already holds it off the header, and the smallest phone needs the
    // room for the cards and a tutorial's bubble.
    final content = Padding(
      padding: EdgeInsets.fromLTRB(20, hasProgress ? 8 : 16, 20, 20),
      child: child,
    );

    return GameScaffold(
      theme: thisOrThatTheme,
      title: title ?? AppLocalizations.of(context)!.games_platform_name_thisOrThat,
      onBack: onBack,
      onSettings:
          () => openGameSettings(
            context,
            definition: thisOrThatGame,
            onHowToPlay: onHowToPlay,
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
          // The round, rolling to its number, centred under the header
          // (owner 2026-12-14); no progress bar (owner 2026-12-13).
          if (hasProgress)
            Align(
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: GameRoundCount(
                  key: const Key('tot-round-count'),
                  game: 'this_or_that',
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
    );
  }
}

/// A screen's body that sits in the middle of the room it has, and scrolls
/// from the top when it is taller than that room.
///
/// For a [ThisOrThatGameScaffold] that is not
/// [ThisOrThatGameScaffold.scrollable]: the scaffold's scrolling body
/// top-aligns, which leaves a short screen's lower half empty. [builder] is given the room, so a screen can fit
/// itself to it.
class ThisOrThatCentredBody extends StatelessWidget {
  const ThisOrThatCentredBody({super.key, required this.builder});

  final Widget Function(BuildContext context, BoxConstraints room) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder:
          (context, constraints) => SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(child: builder(context, constraints)),
            ),
          ),
    );
  }
}

class ThisOrThatStageLabel extends StatelessWidget {
  const ThisOrThatStageLabel({
    super.key,
    required this.text,
    this.icon,
    this.color,
  });

  final String text;
  final IconData? icon;
  final Color? color;

  static const double _iconSize = 16;

  static TextStyle? _style(BuildContext context, Color color) =>
      Theme.of(context).textTheme.labelMedium?.copyWith(
        color: color,
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
      );

  /// How tall a label of [text] is drawn on one line, in [context]'s theme
  /// and text size: the app's text theme sets a taller line than a plain
  /// one, so a screen fitting itself to its room measures it.
  static double heightFor(
    BuildContext context,
    String text, {
    bool withIcon = true,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text.toUpperCase(),
        style: _style(context, ThisOrThatPalette.of(context).mutedInk),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final height = painter.height;
    painter.dispose();
    return withIcon ? math.max(_iconSize, height) : height;
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThisOrThatPalette.of(context);
    final effectiveColor = color ?? palette.mutedInk;
    return Semantics(
      label: text,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: _iconSize, color: effectiveColor),
            const SizedBox(width: 6),
          ],
          Text(text.toUpperCase(), style: _style(context, effectiveColor)),
        ],
      ),
    );
  }
}

class ThisOrThatPrimaryAction extends StatelessWidget {
  const ThisOrThatPrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon = Icons.arrow_forward_rounded,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: GamePrimaryButton(
        label: label,
        icon: icon,
        onTap: onPressed,
        busy: loading,
      ),
    );
  }
}

/// "Ama is done": the partner has locked in. Shown only then (owner
/// 2026-12-14): their progress while they answer is not shown, so nobody
/// is watched or hurried.
class ThisOrThatPartnerPresence extends StatelessWidget {
  const ThisOrThatPartnerPresence({super.key, required this.partnerName});

  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final palette = ThisOrThatPalette.of(context);
    final color = palette.thisColor;
    final l = AppLocalizations.of(context)!;
    final partner = thisOrThatPartnerLabel(l, partnerName, sentenceStart: true);
    final duration =
        reduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 240);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: math.min(MediaQuery.sizeOf(context).width * 0.52, 220),
      ),
      child: AnimatedContainer(
        duration: duration,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: palette.panel.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: duration,
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l.games_thisOrThat_partnerIsDone(partner),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ThisOrThatWaitingMark extends StatefulWidget {
  const ThisOrThatWaitingMark({super.key, this.size = 112});

  final double size;

  @override
  State<ThisOrThatWaitingMark> createState() => _ThisOrThatWaitingMarkState();
}

class _ThisOrThatWaitingMarkState extends State<ThisOrThatWaitingMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _controller.stop();
      _controller.value = 0.18;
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
    final palette = ThisOrThatPalette.of(context);
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder:
            (context, _) => CustomPaint(
              painter: _WaitingMarkPainter(
                progress: _controller.value,
                thisColor: palette.thisColor,
                thatColor: palette.thatColor,
                lineColor: palette.line,
              ),
              child: Center(
                child: Icon(
                  Icons.favorite_rounded,
                  color: palette.ink,
                  size: widget.size * 0.27,
                ),
              ),
            ),
      ),
    );
  }
}

class _WaitingMarkPainter extends CustomPainter {
  const _WaitingMarkPainter({
    required this.progress,
    required this.thisColor,
    required this.thatColor,
    required this.lineColor,
  });

  final double progress;
  final Color thisColor;
  final Color thatColor;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * 0.38;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = lineColor,
    );

    for (var i = 0; i < 2; i++) {
      final angle = (progress * math.pi * 2) + (i * math.pi);
      final position = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      canvas.drawCircle(
        position,
        size.shortestSide * 0.095,
        Paint()..color = i == 0 ? thisColor : thatColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaitingMarkPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.thisColor != thisColor ||
      oldDelegate.thatColor != thatColor;
}
