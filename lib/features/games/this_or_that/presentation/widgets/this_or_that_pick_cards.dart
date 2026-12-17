import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_artwork.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// A question and its two answers, as two playing cards (owner
/// 2026-12-13): THIS on the left and THAT on the right, each with its
/// answer written on it, as the cards in the game's own art.
///
/// The cards lean with their feet toward each other, so their heads stand
/// apart, and OR sits in the gap the lean leaves between the heads. Tapping
/// a card picks it: it lifts and takes its colour (the colours the waiting
/// and reveal screens know the two sides by), and the other stays paper.
/// Picking is not sending: the screen's Lock in button does that.
///
/// Everything is worked out from the width given: the cards are as wide as
/// lets their feet nearly meet, and as tall as a playing card, or taller
/// when an answer needs the room (a long one, or large text).
class ThisOrThatPickCards extends StatefulWidget {
  const ThisOrThatPickCards({
    super.key,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    required this.picked,
    this.emojiA,
    this.emojiB,
    this.onPick,
    this.headsKey,
  }) : lockedOnly = false;

  /// The picked card alone, upright, with a lock on its head: the pick a
  /// player has locked in, as the waiting screen shows it (owner
  /// 2026-12-13). The card is the size it was beside the other, so
  /// changing the pick lays the two out again without a jump in scale.
  const ThisOrThatPickCards.locked({
    super.key,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    required String this.picked,
    this.emojiA,
    this.emojiB,
  }) : lockedOnly = true,
       onPick = null,
       headsKey = null;

  /// Only the picked card, locked: see [ThisOrThatPickCards.locked].
  final bool lockedOnly;

  final String questionText;
  final String optionA;
  final String optionB;
  final String? emojiA;
  final String? emojiB;

  /// 'a' (THIS), 'b' (THAT), or null before a choice.
  final String? picked;

  /// Called with 'a' or 'b'. Null while a pick is being sent, so it cannot
  /// be changed mid-flight.
  final ValueChanged<String>? onPick;

  /// Put on the heads of the two cards: the strip across their tops with
  /// THIS, OR and THAT in it. For a tutorial to point at: its bubble keeps
  /// clear of what it points at, and the whole of both cards would leave it
  /// nowhere to sit on a small phone.
  final GlobalKey? headsKey;

  /// How far each card leans: about six degrees.
  static const double lean = 0.105;

  /// A playing card's height for its width.
  static const double _ratio = 1.38;

  /// Between the cards' feet.
  static const double _footGap = 8;

  /// The lock on a locked card's head.
  static const double _seal = 36;

  static const double _sidePad = 12;
  static const double _cornerPad = 10;
  static const double _cornerSize = 11;
  static const List<double> _answerSizes = [22, 20, 18, 16, 15];

  @override
  State<ThisOrThatPickCards> createState() => _ThisOrThatPickCardsState();

  static TextStyle _answerStyleAt(TextStyle base, double size) => base.merge(
    TextStyle(
      fontSize: size,
      height: 1.16,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
    ),
  );

  /// How tall a card [width] wide must be to hold the tallest of [answers]
  /// at [size], with its emoji and its corner words.
  static double _needed({
    required double width,
    required double size,
    required List<String> answers,
    required bool hasEmoji,
    required TextScaler scaler,
    required TextStyle base,
  }) {
    // The corner marks, top and bottom, and the air around the answer.
    final chrome = 2 * (_cornerPad + scaler.scale(_cornerSize) * 1.4 + 8);
    final emojiRoom =
        hasEmoji ? scaler.scale(size * 1.5) * 1.25 + 6 : 0.0;
    var tallest = 0.0;
    for (final answer in answers) {
      final painter = TextPainter(
        text: TextSpan(text: answer, style: _answerStyleAt(base, size)),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        textScaler: scaler,
      )..layout(maxWidth: math.max(20, width - 2 * _sidePad));
      tallest = math.max(tallest, painter.height);
      painter.dispose();
    }
    return tallest + emojiRoom + chrome;
  }

  /// Upright cards [width] wide: a playing card's height, or less where
  /// [maxHeight] says, and the largest answer size that fits. When even the
  /// smallest does not, the card is as tall as its answer needs.
  ///
  /// Where nothing fits under [maxHeight], the emoji goes first (it is
  /// decoration; the answer is the pick): [showEmoji] says whether to draw
  /// it.
  static ({
    double height,
    TextStyle answerStyle,
    double emojiSize,
    bool showEmoji,
  })
  fitUpright({
    required double width,
    required List<String> answers,
    required bool hasEmoji,
    required TextScaler scaler,
    required TextStyle base,
    double? maxHeight,
  }) {
    final height = math.min(width * _ratio, maxHeight ?? double.infinity);
    double needed(double size, bool emoji) => _needed(
      width: width,
      size: size,
      answers: answers,
      hasEmoji: emoji,
      scaler: scaler,
      base: base,
    );
    for (final emoji in [if (hasEmoji) true, false]) {
      for (final size in _answerSizes) {
        if (needed(size, emoji) <= height) {
          return (
            height: height,
            answerStyle: _answerStyleAt(base, size),
            emojiSize: size * 1.5,
            showEmoji: emoji,
          );
        }
      }
    }
    final size = _answerSizes.last;
    return (
      height: needed(size, false),
      answerStyle: _answerStyleAt(base, size),
      emojiSize: size * 1.5,
      showEmoji: false,
    );
  }

  /// The cards' size in [across], and the size their answers are written
  /// at: the largest at which both fit a playing card of that width, or,
  /// when even the smallest does not, a taller (and so slightly narrower)
  /// card that holds them.
  ({double width, double height, TextStyle answerStyle, double emojiSize})
  _shape(double across, TextScaler scaler, TextStyle base) {
    final cos = math.cos(lean);
    final sin = math.sin(lean);
    final halfAcross = math.max(40.0, (across - _footGap) / 4);
    final hasEmoji =
        (emojiA != null && emojiA!.isNotEmpty) ||
        (emojiB != null && emojiB!.isNotEmpty);

    TextStyle styleAt(double size) => _answerStyleAt(base, size);
    double needed(double width, double size) => _needed(
      width: width,
      size: size,
      answers: [optionA, optionB],
      hasEmoji: hasEmoji,
      scaler: scaler,
      base: base,
    );

    var width = 2 * halfAcross / (cos + _ratio * sin);
    var height = width * _ratio;
    for (final size in _answerSizes) {
      if (needed(width, size) <= height) {
        return (
          width: width,
          height: height,
          answerStyle: styleAt(size),
          emojiSize: size * 1.5,
        );
      }
    }
    // Nothing fits a playing card: the card grows to hold its answer. A
    // taller card leans further across, so it narrows a little, which can
    // ask for another line; a few turns settle it.
    final size = _answerSizes.last;
    for (var turn = 0; turn < 8; turn++) {
      final want = needed(width, size);
      if (want <= height + 0.5) break;
      height = want;
      width = math.max(72, (2 * halfAcross - height * sin) / cos);
    }
    return (
      width: width,
      height: math.max(height, needed(width, size)),
      answerStyle: styleAt(size),
      emojiSize: size * 1.5,
    );
  }
}

class _ThisOrThatPickCardsState extends State<ThisOrThatPickCards>
    with TickerProviderStateMixin {
  /// The deal (owner 2026-12-14): a question's two cards arrive together,
  /// one on the other and standing straight, then part and lean. A beat
  /// together first, so they are seen as a pair before they move.
  late final AnimationController _deal = AnimationController(
    vsync: this,
    duration: GameMotion.enter + GameMotion.stagger * 3,
  );

  /// How far the cards have parted: [_together] at the start, 1 at rest,
  /// a touch past it on the way (the spring of a card landing).
  late final Animation<double> _spread = Tween<double>(
    begin: _together,
    end: 1,
  ).animate(
    CurvedAnimation(
      parent: _deal,
      curve: const Interval(0.25, 1, curve: GameMotion.settleCurve),
    ),
  );

  late final Animation<double> _orIn = CurvedAnimation(
    parent: _deal,
    curve: const Interval(0.6, 1, curve: GameMotion.enterCurve),
  );

  /// Together is not quite one card: an edge of the under one shows.
  static const double _together = 0.05;

  /// The gather (owner 2026-12-14): after a pick the picked card lifts,
  /// then the two slide back together, the picked one on top, so the next
  /// question's pair is dealt from the same place. Timed to end as the
  /// flow moves on (its 450 ms).
  late final AnimationController _gather = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 440),
  );

  late final Animation<double> _gathered = CurvedAnimation(
    parent: _gather,
    curve: const Interval(0.35, 1, curve: Curves.easeInCubic),
  );

  late final Listenable _motion = Listenable.merge([_deal, _gather]);

  /// How far apart the cards stand now: dealt out, less what is gathered.
  double get _apart =>
      _spread.value + (_together - _spread.value) * _gathered.value;

  bool _dealt = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dealt) return;
    _dealt = true;
    _dealNow();
  }

  @override
  void didUpdateWidget(ThisOrThatPickCards oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another question's cards: dealt afresh. A pick is not.
    if (oldWidget.questionText != widget.questionText ||
        oldWidget.optionA != widget.optionA ||
        oldWidget.optionB != widget.optionB) {
      _dealNow();
    } else if (widget.picked != null &&
        widget.picked != oldWidget.picked &&
        widget.onPick != null &&
        !widget.lockedOnly &&
        !reduceMotionOf(context)) {
      _gather.forward(from: 0);
    }
  }

  /// A tap on a card. The card already picked does not change the pick,
  /// so it gathers them here: the flow moves on from it too.
  void _tap(String side) {
    if (side == widget.picked &&
        !widget.lockedOnly &&
        !reduceMotionOf(context)) {
      _gather.forward(from: 0);
    }
    widget.onPick!(side);
  }

  void _dealNow() {
    _gather.value = 0;
    // A locked pick is one card: nothing to deal. Reduced motion: dealt.
    if (widget.lockedOnly || reduceMotionOf(context)) {
      _deal.value = 1;
    } else {
      _deal.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _deal.dispose();
    _gather.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final base = DefaultTextStyle.of(context).style;

    return LayoutBuilder(
      builder: (context, constraints) {
        final shape = widget._shape(constraints.maxWidth, scaler, base);
        final cos = math.cos(ThisOrThatPickCards.lean);
        final sin = math.sin(ThisOrThatPickCards.lean);
        // Half of what a leaning card takes, each way.
        final halfAcross = (shape.width * cos + shape.height * sin) / 2;
        final halfDown = (shape.height * cos + shape.width * sin) / 2;
        final across = constraints.maxWidth;
        // Between the cards' heads, at the very top.
        final headGap = across - 2 * shape.width * cos;
        final badge = (headGap - 14).clamp(24.0, 40.0);
        // The smallest phones: a little less above the cards, so they and
        // a tutorial's bubble both fit.
        final narrow = across < 300;

        Widget card(String side) {
          final isThis = side == 'a';
          return Positioned(
            // Keyed: the picked card is drawn last (on top of the pile),
            // and each card keeps its own lift as the order changes.
            key: ValueKey('tot-place-$side'),
            left: (isThis ? halfAcross : across - halfAcross) - shape.width / 2,
            top: halfDown - shape.height / 2,
            width: shape.width,
            height: shape.height,
            // The deal: the card comes from the middle, standing straight
            // on the other, out to its own place and into its lean.
            child: AnimatedBuilder(
              animation: _motion,
              builder: (context, child) {
                final back = 1 - _apart;
                final home = isThis ? halfAcross : across - halfAcross;
                final leanHome =
                    isThis
                        ? -ThisOrThatPickCards.lean
                        : ThisOrThatPickCards.lean;
                return Transform.translate(
                  offset: Offset((across / 2 - home) * back, 0),
                  // Undoes the card's own lean, by as much as is left.
                  child: Transform.rotate(
                    angle: -leanHome * back,
                    child: child,
                  ),
                );
              },
              child: ThisOrThatCard(
                side: side,
                answer: isThis ? widget.optionA : widget.optionB,
                emoji: isThis ? widget.emojiA : widget.emojiB,
                picked: widget.picked == side,
                answerStyle: shape.answerStyle,
                emojiSize: shape.emojiSize,
                onTap: widget.onPick == null ? null : () => _tap(side),
              ),
            ),
          );
        }

        final question = Text(
          widget.questionText,
          textAlign: TextAlign.center,
          style: base.merge(
            TextStyle(
              color: GameTheme.onGround,
              fontSize: narrow ? 21 : 24,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        );

        if (widget.lockedOnly) {
          final side = widget.picked!;
          final isThis = side == 'a';
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              question,
              SizedBox(height: narrow ? 10 : 22),
              Center(
                child: SizedBox(
                  key: const Key('this-or-that-locked-pick'),
                  width: shape.width,
                  height: shape.height + ThisOrThatPickCards._seal / 2,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: ThisOrThatPickCards._seal / 2,
                        height: shape.height,
                        child: ThisOrThatCard(
                          side: side,
                          answer: isThis ? widget.optionA : widget.optionB,
                          emoji: isThis ? widget.emojiA : widget.emojiB,
                          picked: true,
                          upright: true,
                          lockedPick: true,
                          answerStyle: shape.answerStyle,
                          emojiSize: shape.emojiSize,
                          onTap: null,
                        ),
                      ),
                      Positioned(
                        left: (shape.width - ThisOrThatPickCards._seal) / 2,
                        top: -6,
                        width: ThisOrThatPickCards._seal,
                        height: ThisOrThatPickCards._seal,
                        child: const _Lock(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          // The cards first, then the question under them (owner
          // 2026-12-14): the question sits between the cards and the
          // screen's "No wrong answer" line.
          children: [
            SizedBox(
              height: halfDown * 2,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: badge + 12,
                    child: IgnorePointer(
                      child: KeyedSubtree(
                        key: widget.headsKey,
                        child: const SizedBox.expand(key: Key('tot-heads')),
                      ),
                    ),
                  ),
                  // The picked card on top: it is the one that lands on the
                  // pile when they gather.
                  if (widget.picked == 'a') ...[card('b'), card('a')]
                  else ...[card('a'), card('b')],
                  Positioned(
                    left: (across - badge) / 2,
                    top: 5,
                    width: badge,
                    height: badge,
                    // OR comes in once the cards have parted for it.
                    child: AnimatedBuilder(
                      animation: _motion,
                      builder: (context, child) {
                        final shown = _orIn.value * (1 - _gathered.value);
                        return Opacity(
                            key: const Key('tot-or-in'),
                            opacity: shown,
                            child: Transform.scale(
                              scale: 0.6 + 0.4 * shown,
                              child: child,
                            ),
                          );
                      },
                      child: const _Or(),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: narrow ? 12 : 20),
            question,
          ],
        );
      },
    );
  }

}

/// One of the game's playing cards: its side's word in the corners (THIS
/// or THAT), its answer in the middle. Every screen that shows a pick shows
/// it on this card (owner 2026-12-13): choosing, waiting, the reveal, the
/// end and the recap.
class ThisOrThatCard extends StatelessWidget {
  const ThisOrThatCard({
    super.key,
    required this.side,
    required this.answer,
    required this.emoji,
    required this.picked,
    required this.answerStyle,
    required this.emojiSize,
    required this.onTap,
    this.upright = false,
    this.lockedPick = false,
    this.semanticLabel,
    this.lift = true,
  });

  /// Standing straight, not leaning: a card on its own.
  final bool upright;

  /// Read as "Your locked pick." before the card's own label.
  final bool lockedPick;

  /// Read in place of "This: answer" (a pick says whose it is).
  final String? semanticLabel;

  /// Whether a picked card lifts. Cards laid out side by side to be
  /// compared do not.
  final bool lift;

  /// 'a' (THIS), 'b' (THAT), or null for no answer: a plain card with no
  /// word in its corners.
  final String? side;
  final String answer;
  final String? emoji;
  final bool picked;
  final TextStyle answerStyle;
  final double emojiSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final palette = ThisOrThatPalette.of(context);
    final isThis = side == 'a';
    final word =
        side == null
            ? ''
            : (isThis
                ? l.games_thisOrThat_sideThis
                : l.games_thisOrThat_sideThat).toUpperCase();
    final colour = isThis ? palette.thisColor : palette.thatColor;
    final coloured = picked && side != null;
    final face = coloured ? colour : thisOrThatCardPaper;
    // On paper each word wears its card's ink, as in the art; on the
    // colour, whichever ink reads.
    final wordInk =
        coloured
            ? palette.inkOn(colour)
            : (isThis ? thisOrThatCardRed : thisOrThatCardBlack);
    final answerInk = coloured ? palette.inkOn(colour) : thisOrThatCardBlack;
    final duration = GameMotion.of(context, GameMotion.settle);

    final cornerStyle = DefaultTextStyle.of(context).style.merge(
      TextStyle(
        color: wordInk,
        fontSize: ThisOrThatPickCards._cornerSize,
        height: 1.2,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.4,
      ),
    );

    final sheet = AnimatedContainer(
      key: Key('tot-card-$side-face'),
      duration: duration,
      curve: GameMotion.enterCurve,
      decoration: BoxDecoration(
        color: face,
        borderRadius: BorderRadius.circular(14),
        // A paper rim: unseen on paper, a card's edge around the colour.
        border: Border.all(color: thisOrThatCardPaper, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x52000000),
            blurRadius: 16,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: ThisOrThatPickCards._cornerPad,
            top: ThisOrThatPickCards._cornerPad - 3,
            child: AnimatedDefaultTextStyle(
              duration: duration,
              style: cornerStyle,
              child: Text(word, maxLines: 1),
            ),
          ),
          // The same word at the foot, upside down, as on a playing card.
          // Drawn text, not a second Text: the card says its word once.
          PositionedDirectional(
            end: ThisOrThatPickCards._cornerPad,
            bottom: ThisOrThatPickCards._cornerPad - 3,
            child: Transform.rotate(
              angle: math.pi,
              child: RichText(
                textScaler: MediaQuery.textScalerOf(context),
                maxLines: 1,
                text: TextSpan(text: word, style: cornerStyle),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ThisOrThatPickCards._sidePad - 3,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (emoji != null && emoji!.isNotEmpty) ...[
                      Text(
                        emoji!,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: emojiSize,
                          height: 1.25,
                          color: answerInk,
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    AnimatedDefaultTextStyle(
                      duration: duration,
                      textAlign: TextAlign.center,
                      style: answerStyle.copyWith(color: answerInk),
                      child: Text(answer, textAlign: TextAlign.center),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    // The lean, and over it the lift of a pick: the picked card comes up
    // and forward a little, the other settles back.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: picked && lift ? 1 : 0),
      duration: duration,
      curve: GameMotion.enterCurve,
      child: Transform.rotate(
        angle:
            upright
                ? 0
                : (isThis
                    ? -ThisOrThatPickCards.lean
                    : ThisOrThatPickCards.lean),
        child: Semantics(
          key: Key('tot-card-$side'),
          container: true,
          // A card on its own is shown, not chosen: no button to read out.
          button: !upright,
          selected: upright ? null : picked,
          enabled: upright ? null : onTap != null,
          label:
              semanticLabel ??
              (lockedPick
                  ? l.games_thisOrThat_cardSemanticsLocked(
                    isThis ? 'a' : 'b',
                    answer,
                  )
                  : l.games_thisOrThat_cardSemantics(
                    isThis ? 'a' : 'b',
                    answer,
                  )),
          onTap: onTap,
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: sheet,
            ),
          ),
        ),
      ),
      builder:
          (context, lift, child) => Transform.translate(
            offset: Offset(0, -6 * lift),
            child: Transform.scale(scale: 1 + 0.03 * lift, child: child),
          ),
    );
  }
}

/// One player's pick, for a [ThisOrThatCardRow].
@immutable
class ThisOrThatCardPick {
  const ThisOrThatCardPick({
    required this.owner,
    required this.side,
    required this.answer,
    this.emoji,
    this.key,
  });

  /// Whose pick it is: "You", or the partner. Said with the pick.
  final String owner;

  /// 'a' or 'b', or null for no answer.
  final String? side;
  final String answer;
  final String? emoji;

  /// Put on the card.
  final Key? key;
}

/// Two players' picks, side by side, each on its playing card in its
/// side's colour: the reveal, the end's round to talk about, the recap.
///
/// Upright and level, to be compared; the cards are a playing card's
/// height, or less where [maxCardHeight] says, and taller only when an
/// answer needs it. With [captions], whose pick it is stands over each
/// card in [captionColor]. [wrapCard] lets a screen move a card (the
/// reveal turns them over).
class ThisOrThatCardRow extends StatelessWidget {
  const ThisOrThatCardRow({
    super.key,
    required this.left,
    required this.right,
    this.maxCardHeight,
    this.captions = true,
    this.captionColor = GameTheme.onGround,
    this.gap = 12,
    this.wrapCard,
  });

  final ThisOrThatCardPick left;
  final ThisOrThatCardPick right;
  final double? maxCardHeight;
  final bool captions;
  final Color captionColor;
  final double gap;
  final Widget Function(int index, Widget card)? wrapCard;

  static bool _hasEmoji(String? emoji) => emoji != null && emoji.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final base = DefaultTextStyle.of(context).style;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - gap) / 2;
        final fit = ThisOrThatPickCards.fitUpright(
          width: width,
          answers: [left.answer, right.answer],
          hasEmoji: _hasEmoji(left.emoji) || _hasEmoji(right.emoji),
          scaler: scaler,
          base: base,
          maxHeight: maxCardHeight,
        );

        Widget card(int index, ThisOrThatCardPick pick) {
          final built = SizedBox(
            key: pick.key,
            height: fit.height,
            child: ThisOrThatCard(
              side: pick.side,
              answer: pick.answer,
              emoji: fit.showEmoji ? pick.emoji : null,
              picked: true,
              upright: true,
              lift: false,
              semanticLabel: AppLocalizations.of(
                context,
              )!.games_thisOrThat_pickSemantics(pick.owner, pick.answer),
              answerStyle: fit.answerStyle,
              emojiSize: fit.emojiSize,
              onTap: null,
            ),
          );
          return wrapCard?.call(index, built) ?? built;
        }

        Widget caption(String owner) => Text(
          owner.toUpperCase(),
          textAlign: TextAlign.center,
          maxLines: 2,
          style: base.merge(
            TextStyle(
              color: captionColor,
              fontSize: 12,
              height: 1.2,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.3,
            ),
          ),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (captions) ...[
              // Said with their cards, not on their own.
              ExcludeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: caption(left.owner)),
                    SizedBox(width: gap),
                    Expanded(child: caption(right.owner)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: card(0, left)),
                SizedBox(width: gap),
                Expanded(child: card(1, right)),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The lock on a locked card's head. Not read out: the card says it is
/// locked.
class _Lock extends StatelessWidget {
  const _Lock();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: DecoratedBox(
        key: Key('tot-lock'),
        decoration: BoxDecoration(
          color: GameTheme.tile,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x47000000),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Icon(Icons.lock_rounded, size: 18, color: GameTheme.tileInk),
        ),
      ),
    );
  }
}

/// OR, between the heads of the cards. Not a choice: it takes a tap and
/// does nothing with it, so a finger that lands on it picks neither card.
class _Or extends StatelessWidget {
  const _Or();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: DecoratedBox(
        key: const Key('tot-or'),
        decoration: const BoxDecoration(
          color: GameTheme.tile,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x47000000),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l.games_thisOrThat_cardOr,
              maxLines: 1,
              style: DefaultTextStyle.of(context).style.merge(
                const TextStyle(
                  color: GameTheme.tileInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
