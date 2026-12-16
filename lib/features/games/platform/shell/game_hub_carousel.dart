import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_hub_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show CacheExtentStyle;

/// The launch games as a swipeable row of tall art cards, one centred and
/// the next peeking in, with page dots under it.
///
/// The centred card is full size and its neighbours a little smaller; the
/// art shifts slightly against the swipe. Under Reduce Motion neither moves:
/// the cards sit at their resting sizes and the art stays put.
///
/// Every card is built, the ones off screen too, so a screen reader reaches
/// each one; moving to an off-screen card scrolls the row to it. That is why
/// this is a [Scrollable] over a [SliverFillViewport] of its own rather than
/// a PageView, whose cache reaches only one page either side.
class GameHubCarousel extends StatefulWidget {
  const GameHubCarousel({
    super.key,
    required this.games,
    required this.onOpen,
    this.plusFor,
    this.inset = 0,
  });

  final List<GameDefinition> games;

  /// Where the card the row rests on starts, from the row's leading edge:
  /// the hub's side margin, so it lines up with the section titles and the
  /// rows above (owner 2026-12-14). Every card, the last too, rests there.
  final double inset;
  final void Function(GameDefinition definition) onOpen;

  /// Whether a game carries the Plus mark.
  final bool Function(GameDefinition definition)? plusFor;

  /// How much of the row's width one card's page takes.
  static const double viewportFraction = 0.78;

  /// The space either side of a card inside its page.
  static const double gap = 6;

  /// How small a card beside the centre is drawn.
  static const double neighbourScale = 0.9;

  /// How far a card's art shifts per page away from the centre.
  static const double parallax = GameHubCard.parallaxRoom;

  /// A card's height for a row [width] wide.
  static double cardHeight(double width) =>
      math.min(440, cardWidth(width) * 1.15);

  static double cardWidth(double width) => width * viewportFraction - 2 * gap;

  /// Whether the carousel suits this text size and a row [width] wide: the
  /// text is not scaled past 1.3, and every word of every name in [titles]
  /// fits across a card. Otherwise the hub lists the cards full width.
  static bool fits(BuildContext context, double width, List<String> titles) {
    final scaler = MediaQuery.textScalerOf(context);
    if (scaler.scale(1) > 1.3) return false;
    if (!width.isFinite) return true;
    final room = cardWidth(width) - 2 * GameHubCard.padding;
    final style = DefaultTextStyle.of(
      context,
    ).style.merge(GameHubCard.titleStyle);
    for (final title in titles) {
      for (final word in title.split(' ')) {
        final painter = TextPainter(
          text: TextSpan(text: word, style: style),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout();
        final fits = painter.width <= room;
        painter.dispose();
        if (!fits) return false;
      }
    }
    return true;
  }

  @override
  State<GameHubCarousel> createState() => _GameHubCarouselState();
}

class _GameHubCarouselState extends State<GameHubCarousel> {
  final PageController _controller = PageController(
    viewportFraction: GameHubCarousel.viewportFraction,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _page {
    if (_controller.hasClients) {
      final position = _controller.position;
      if (position.hasContentDimensions && position.hasPixels) {
        return _controller.page ?? 0;
      }
    }
    return _controller.initialPage.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final games = widget.games;
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = GameHubCarousel.cardHeight(constraints.maxWidth);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: height,
              child: _PageStrip(
                controller: _controller,
                width: constraints.maxWidth,
                inset: widget.inset,
                itemCount: games.length,
                itemBuilder: (context, index) => _card(games[index], index),
              ),
            ),
            const SizedBox(height: 14),
            ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _controller,
                builder:
                    (context, _) => _Dots(
                      key: const ValueKey('games-hub-dots'),
                      count: games.length,
                      current: _page.round(),
                    ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _card(GameDefinition definition, int index) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final still = reduceMotionOf(context);
        final page = _page;
        // Under Reduce Motion the cards sit at their resting sizes: the one
        // the row rests nearest is full size, the rest small.
        final distance =
            still
                ? (page.round() - index).abs().toDouble()
                : (page - index).abs();
        final scale = (1 - 0.1 * distance).clamp(
          GameHubCarousel.neighbourScale,
          1.0,
        );
        final offset = still ? 0.0 : (page - index) * GameHubCarousel.parallax;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: GameHubCarousel.gap),
          child: Transform.scale(
            key: ValueKey('game-hub-card-scale-${definition.gameType}'),
            scale: scale,
            child: GameHubCard(
              key: ValueKey('game-hub-card-${definition.gameType}'),
              definition: definition,
              plus: widget.plusFor?.call(definition) ?? false,
              artOffset: offset,
              animate: !still,
              onTap: () => widget.onOpen(definition),
            ),
          ),
        );
      },
    );
  }
}

/// A PageView's scrolling with every page built: page snapping, the page
/// controller, and a cache as wide as the row.
class _PageStrip extends StatelessWidget {
  const _PageStrip({
    required this.controller,
    required this.width,
    required this.inset,
    required this.itemCount,
    required this.itemBuilder,
  });

  final PageController controller;
  final double width;
  final double inset;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    final behavior = ScrollConfiguration.of(
      context,
    ).copyWith(scrollbars: false);
    final axisDirection = textDirectionToAxisDirection(
      Directionality.of(context),
    );
    // Pages from the leading edge, not centred: before the first, the inset
    // less a card's own gap; after the last, enough for it to rest on the
    // same edge.
    final page = width * controller.viewportFraction;
    final lead = math.max(0.0, inset - GameHubCarousel.gap);
    final trail = math.max(0.0, width - page - lead);
    return Scrollable(
      axisDirection: axisDirection,
      controller: controller,
      scrollBehavior: behavior,
      physics: const _CarouselPhysics().applyTo(
        behavior.getScrollPhysics(context),
      ),
      viewportBuilder:
          (context, offset) => Viewport(
            // Every page, in viewports: the row is never wider than this.
            cacheExtent: itemCount.toDouble(),
            cacheExtentStyle: CacheExtentStyle.viewport,
            axisDirection: axisDirection,
            offset: offset,
            slivers: [
              SliverPadding(
                padding: EdgeInsetsDirectional.only(start: lead, end: trail),
                sliver: SliverFillViewport(
                  viewportFraction: controller.viewportFraction,
                  padEnds: false,
                  delegate: SliverChildBuilderDelegate(
                    itemBuilder,
                    childCount: itemCount,
                  ),
                ),
              ),
            ],
          ),
    );
  }
}

/// Page snapping, and a screen reader may move to a card off screen: the
/// row scrolls to show it.
class _CarouselPhysics extends PageScrollPhysics {
  const _CarouselPhysics({super.parent});

  @override
  _CarouselPhysics applyTo(ScrollPhysics? ancestor) =>
      _CarouselPhysics(parent: buildParent(ancestor));

  @override
  bool get allowImplicitScrolling => true;
}

/// Which card the row rests on. Decorative: each card says what it is.
class _Dots extends StatelessWidget {
  const _Dots({super.key, required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color:
                    i == current
                        ? GameTheme.onGround
                        : GameTheme.onGround.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
              child: SizedBox(width: i == current ? 18 : 7, height: 7),
            ),
          ),
      ],
    );
  }
}
