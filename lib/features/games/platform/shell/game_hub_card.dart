import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:flutter/material.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';

/// The ink for words written on a block of [block]: white where white reads
/// at 4.5:1 or better, else [GameTheme.tileInk].
///
/// White on every launch colour is between 3.2 and 3.9; the tile ink on
/// each is 4.8 or more. Decided from the colour rather than listed per game,
/// so a game added later gets readable words too. (The hub's cards now put
/// their words on a dark fade instead; this stays for anything written
/// straight on a game's colour.)
Color hubCardInk(Color block) {
  return _contrast(GameTheme.onGround, block) >= 4.5
      ? GameTheme.onGround
      : GameTheme.tileInk;
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// A game in the hub, drawn with its artwork.
///
/// The carousel card: the art fills it, rounded, with a dark fade over the
/// bottom holding the name, the tagline and a round white play button; the
/// Plus mark top right when it applies. Given a height (the carousel), the
/// words sit at its foot; given none (the large-text list), it is a band of
/// art and then the words, as tall as they need.
///
/// [compact] is the small card in Coming soon and More games: the art on top
/// and the name underneath, with no tagline and no play button.
///
/// [onTap] null draws it dimmed and takes no touches.
class GameHubCard extends StatelessWidget {
  const GameHubCard({
    super.key,
    required this.definition,
    this.onTap,
    this.plus = false,
    this.compact = false,
    this.artOffset = 0,
    this.animate = true,
  });

  final GameDefinition definition;
  final VoidCallback? onTap;

  /// Subscriptions phase 3: starting it needs a plan this person does not
  /// have, so it carries the Plus mark.
  final bool plus;

  /// The small card: art over the name.
  final bool compact;

  /// How far the art is shifted sideways inside the card: the carousel's
  /// parallax. Zero under Reduce Motion.
  final double artOffset;

  /// Whether the art may move. The artwork itself also stills under Reduce
  /// Motion.
  final bool animate;

  /// The corners of the large card.
  static const double radius = 28;

  /// The space between the large card's edge and its words.
  static const double padding = 18;

  /// The most the art may be shifted either way; the art is drawn this much
  /// wider on each side, so a shift never shows the card's edge.
  static const double parallaxRoom = 24;

  /// The band of art over the words in the large-text list.
  static const double listArtHeight = 150;

  /// The small card's size: its art, and its width. The name under the art
  /// makes it about 150 tall, more with larger text.
  static const double compactWidth = 120;
  static const double compactArtHeight = 104;

  /// The fade under the words: near-black, so white reads at 4.5:1 or
  /// better over the brightest art (55% black: about 4.7:1 over white).
  static const Color scrim = Color(0x8C000000);

  /// A large card's name, less its colour.
  static const TextStyle titleStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w900,
    height: 1.1,
  );

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final card = compact ? _compact(context, enabled) : _large(context);

    final String label;
    if (!enabled) {
      label = GameText.comingSoonNamed(
        AppLocalizations.of(context)!,
        definition.titleIn(AppLocalizations.of(context)!),
      );
    } else {
      final named =
          compact
              ? definition.titleIn(AppLocalizations.of(context)!)
              : GameText.titleAndTagline(
                AppLocalizations.of(context)!,
                definition.titleIn(AppLocalizations.of(context)!),
                definition.taglineIn(AppLocalizations.of(context)!),
              );
      label =
          plus
              ? GameText.plusFeature(AppLocalizations.of(context)!, named)
              : named;
    }

    return Semantics(
      container: true,
      excludeSemantics: true,
      button: enabled,
      label: label,
      onTap: onTap,
      child: enabled ? _PressDown(onTap: onTap!, child: card) : card,
    );
  }

  Widget _large(BuildContext context) {
    final gameType = definition.gameType;
    Widget art({double? placeholderHeight}) => Positioned(
      top: 0,
      bottom: 0,
      left: -parallaxRoom,
      right: -parallaxRoom,
      child: Transform.translate(
        key: ValueKey('game-hub-card-art-$gameType'),
        offset: Offset(artOffset, 0),
        child: GameArtwork(
          definition: definition,
          animate: animate,
          placeholderHeight: placeholderHeight,
          // Smaller than it fits, so the card breathes around it.
          placeholderScale: 0.75,
          // The art is drawn wider than the card, to shift; the sample
          // keeps inside the card.
          placeholderInsets: const EdgeInsets.symmetric(
            horizontal: parallaxRoom,
          ),
        ),
      ),
    );
    final words = _Words(definition: definition);
    final mark =
        plus
            ? const Positioned(top: 14, right: 14, child: PlusChip())
            : null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.hasBoundedHeight) {
            return Stack(
              fit: StackFit.expand,
              children: [
                // The sample keeps above the words, which take a little
                // under half the card.
                art(placeholderHeight: constraints.maxHeight * 0.66),
                Positioned(left: 0, right: 0, bottom: 0, child: words),
                if (mark != null) mark,
              ],
            );
          }
          return Stack(
            children: [
              art(placeholderHeight: listArtHeight),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [const SizedBox(height: listArtHeight), words],
              ),
              if (mark != null) mark,
            ],
          );
        },
      ),
    );
  }

  Widget _compact(BuildContext context, bool enabled) {
    return SizedBox(
      width: compactWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: compactArtHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                GameArtwork(
                  definition: definition,
                  animate: false,
                  // Small, its name below: no fade (owner 2026-12-11).
                  flat: true,
                  borderRadius: BorderRadius.circular(18),
                ),
                // Dimmed through the colours, not an Opacity widget: the
                // art sinks toward the ground.
                if (!enabled)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: GameTheme.ground.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            definition.titleIn(AppLocalizations.of(context)!),
            style: TextStyle(
              color: enabled ? GameTheme.onGround : GameTheme.mutedOnGround,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          if (plus) ...[const SizedBox(height: 6), const PlusChip()],
        ],
      ),
    );
  }
}

/// The large card's words on their fade: the name, the tagline, and the
/// round play button.
class _Words extends StatelessWidget {
  const _Words({required this.definition});

  final GameDefinition definition;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      key: const ValueKey('game-hub-card-scrim'),
      painter: const _FadePainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          GameHubCard.padding,
          _FadePainter.ramp,
          GameHubCard.padding,
          // Lifted a little off the card's foot.
          GameHubCard.padding + 12,
        ),
        // The name and its line stacked; the play button beside them,
        // centred on the pair.
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    definition.titleIn(AppLocalizations.of(context)!),
                    style: GameHubCard.titleStyle.copyWith(
                      color: GameTheme.onGround,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    definition.taglineIn(AppLocalizations.of(context)!),
                    style: const TextStyle(
                      // Full white: at 85% the line fell to 3.9:1 on the
                      // fade over the brightest art; white holds 4.7:1.
                      color: GameTheme.onGround,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            DecoratedBox(
              key: ValueKey('game-hub-card-play-${definition.gameType}'),
              decoration: const BoxDecoration(
                color: GameTheme.tile,
                shape: BoxShape.circle,
              ),
              child: const SizedBox.square(
                dimension: 48,
                child: Icon(
                  Icons.sports_esports_rounded,
                  color: GameTheme.tileInk,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The fade behind a card's words: clear at its top, coming in over [ramp]
/// pixels to [GameHubCard.scrim], solid from there down under the words.
///
/// One gradient in one rectangle: a ramp and a solid box drawn as two left
/// a light seam where they met on a fractional pixel.
class _FadePainter extends CustomPainter {
  const _FadePainter();

  /// How tall the fade's soft top is.
  static const double ramp = 110;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final solid = (ramp / size.height).clamp(0.0, 1.0);
    final rect = Offset.zero & size;
    final paint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [
              Color(0x00000000),
              Color(0x4D000000),
              GameHubCard.scrim,
              GameHubCard.scrim,
            ],
            stops: [0, solid / 2, solid, 1],
          ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(_FadePainter oldDelegate) => false;
}

/// Small cards side by side, scrolling sideways: Coming soon here, More
/// games on a landing page.
///
/// A row, not a lazy list, so it is as tall as its tallest card: a name that
/// wraps at a large text size makes the row taller rather than being cut.
class GameCardRow extends StatelessWidget {
  const GameCardRow({super.key, required this.cards, this.padding = 16});

  final List<Widget> cards;

  /// The space before the first card and after the last.
  final double padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < cards.length; i++)
            Padding(
              padding: EdgeInsets.only(
                right: i == cards.length - 1 ? 0 : 12,
              ),
              child: cards[i],
            ),
        ],
      ),
    );
  }
}

/// Sinks a little under a finger, so the card answers the touch.
class _PressDown extends StatefulWidget {
  const _PressDown({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_PressDown> createState() => _PressDownState();
}

class _PressDownState extends State<_PressDown> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: GameMotion.of(context, GameMotion.press),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
