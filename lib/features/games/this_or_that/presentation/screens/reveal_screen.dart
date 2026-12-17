import 'dart:math' as math;
import 'dart:async';

import 'package:attune/core/ui/motion/love_rise.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/feel/game_burst.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/match_indicator.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_pick_cards.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RevealScreen extends ConsumerStatefulWidget {
  const RevealScreen({
    super.key,
    required this.questionText,
    required this.userChoice,
    required this.userChoiceText,
    required this.userChoiceEmoji,
    required this.partnerChoice,
    required this.partnerChoiceText,
    required this.partnerChoiceEmoji,
    required this.partnerName,
    required this.roundNumber,
    required this.totalRounds,
    required this.isMatch,
    required this.onNext,
    this.nextLabel,
    this.celebrate = true,
    this.matchesSoFar,
    this.onSkip,
  });

  final String questionText;
  final String userChoice;
  final String userChoiceText;
  final String userChoiceEmoji;
  final String partnerChoice;
  final String partnerChoiceText;
  final String partnerChoiceEmoji;
  final String partnerName;
  final int roundNumber;
  final int totalRounds;
  final bool isMatch;
  final FutureOr<void> Function() onNext;
  final String? nextLabel;
  final bool celebrate;

  /// In the reveal reel (all at once, owner 2026-12-13): the matches up to
  /// and including this question, said under the verdict.
  final int? matchesSoFar;

  /// In the reveal reel: straight to the result.
  final VoidCallback? onSkip;

  @override
  ConsumerState<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends ConsumerState<RevealScreen>
    with SingleTickerProviderStateMixin {
  /// Your pick turns over, then theirs a beat later, then the verdict.
  static final Duration _total =
      GameMotion.stagger + GameMotion.enter + GameMotion.settle;

  late final AnimationController _controller = AnimationController(
    duration: _total,
    vsync: this,
  );

  /// Where [at] falls in the whole run, from 0 to 1.
  static double _share(Duration at) =>
      at.inMicroseconds / _total.inMicroseconds;

  /// The [index]th pick's turn: it starts a stagger after the one before.
  static Interval _turn(int index) => Interval(
    _share(GameMotion.stagger * index),
    _share(GameMotion.stagger * index + GameMotion.enter),
  );

  /// When the second pick is down: the reveal has landed.
  static final double _landing = _share(GameMotion.stagger + GameMotion.enter);

  late final Animation<double> _resultAnimation = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _share(GameMotion.stagger + GameMotion.enter * 0.75),
      1,
      curve: Curves.easeOutBack,
    ),
  );

  bool _started = false;
  bool _landed = false;
  int _bursts = 0;
  bool _isAdvancing = false;

  /// Hearts and flowers rising over the screen on a match (owner
  /// 2026-12-14): the chat's Valentine's moment, [LoveRise]. Once, when
  /// the picks land; gone once it has played.
  bool _love = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _controller.duration = GameMotion.of(context, _total);
    if (reduceMotionOf(context)) {
      // Both picks are down on the first frame, and nothing ticks.
      _controller.value = 1;
      _land();
    } else {
      _controller.addListener(_watchForLanding);
      _controller.forward();
    }
  }

  void _watchForLanding() {
    if (_landed || _controller.value < _landing) return;
    _controller.removeListener(_watchForLanding);
    setState(_land);
  }

  /// The moment both picks are showing. Once per screen, however often it
  /// rebuilds; a round looked back on ([RevealScreen.celebrate] false)
  /// replays nothing.
  void _land() {
    if (_landed) return;
    _landed = true;
    if (!widget.celebrate) return;
    if (widget.isMatch) {
      _bursts = 1;
      _love = !reduceMotionOf(context);
      ref.read(gameFeedbackProvider).fire(GameEvent.match);
    } else {
      ref.read(gameFeedbackProvider).fire(GameEvent.reveal);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _advance() async {
    if (_isAdvancing) return;
    setState(() => _isAdvancing = true);
    try {
      await Future<void>.sync(widget.onNext);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.games_thisOrThat_nextNotReady,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isAdvancing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final isLast = widget.roundNumber == widget.totalRounds;
    final screen = ThisOrThatGameScaffold(
      roundNumber: widget.roundNumber,
      totalRounds: widget.totalRounds,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GamePrimaryButton(
            label:
                widget.nextLabel ??
                (isLast
                    ? l.games_thisOrThat_seeOurResult
                    : l.games_thisOrThat_nextRound),
            icon:
                isLast
                    ? Icons.emoji_events_rounded
                    : Icons.arrow_forward_rounded,
            onTap: _advance,
            busy: _isAdvancing,
          ),
          if (widget.onSkip != null) ...[
            const SizedBox(height: 10),
            GameSecondaryButton(
              label: l.games_thisOrThat_skipToResult,
              onTap: _isAdvancing ? null : widget.onSkip,
            ),
          ],
        ],
      ),
      child: ThisOrThatCentredBody(builder: _body),
    );
    // Always a stack, so the screen keeps its place (and state) when the
    // hearts come and go.
    return Stack(
      fit: StackFit.expand,
      children: [
        screen,
        if (_love)
          Positioned.fill(
            child: LoveRise(
              onDone: () {
                if (mounted) setState(() => _love = false);
              },
            ),
          ),
      ],
    );
  }

  /// The question's height in [style], [width] wide, as it will be drawn.
  double _questionHeight(TextStyle? style, double width) =>
      _textHeight(widget.questionText, style, width);

  /// [text]'s height in [style], [width] wide, as it will be drawn.
  double _textHeight(String text, TextStyle? style, double width) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final height = painter.height;
    painter.dispose();
    return height;
  }

  /// The question, the two picks and the verdict, fitted to [room].
  ///
  /// The verdict is the point of the screen, so it must be in view without
  /// scrolling. The picks give way to make that so: they stand tall
  /// (up to 168 inside) where there is room, shrink toward 96 where there
  /// is less, and on the shortest phones the whole screen tightens -- a
  /// smaller question, smaller picks, closer gaps. Only content that cannot
  /// fit even then, such as two long options, scrolls.
  Widget _body(BuildContext context, BoxConstraints room) {
    final l = AppLocalizations.of(context)!;
    final stage = l.games_thisOrThat_theReveal;
    final palette = ThisOrThatPalette.of(context);
    final headline = Theme.of(context).textTheme.headlineSmall?.copyWith(
      color: palette.ink,
      fontWeight: FontWeight.w800,
      height: 1.15,
      letterSpacing: 0,
    );

    // The label and the verdict, measured as they will be drawn: the app's
    // text theme sets taller lines than a plain one, and a guess fitted to
    // one theme ran the verdict past the fold under the other.
    final soFar = _soFarText(l);
    final soFarStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: GameTheme.onGround,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    );
    final drawn =
        ThisOrThatStageLabel.heightFor(context, stage) +
        MatchIndicator.heightFor(
          context,
          isMatch: widget.isMatch,
          width: room.maxWidth,
        ) +
        (soFar == null
            ? 0
            : _soFarGap + _textHeight(soFar, soFarStyle, room.maxWidth));
    // Everything else but the question and the picks' own height: the
    // captions, the tiles' padding and shadow and the gaps between, with a
    // little to spare.
    const roomyRest = 156.0;
    const compactRest = 98.0;
    final spare =
        room.maxHeight -
        roomyRest -
        drawn -
        _questionHeight(headline, room.maxWidth);
    final compact = spare < 96;
    final question =
        compact ? headline?.copyWith(fontSize: 20, height: 1.15) : headline;
    final pickHeight =
        compact
            ? (room.maxHeight -
                    compactRest -
                    drawn -
                    _questionHeight(question, room.maxWidth))
                .clamp(0.0, 96.0)
            : spare.clamp(96.0, 168.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 4),
        ThisOrThatStageLabel(
          text: stage,
          icon: Icons.visibility_rounded,
          // On the game's orange, where only white reads.
          color: palette.ink,
        ),
        SizedBox(height: compact ? 8 : 12),
        Text(
          widget.questionText,
          textAlign: TextAlign.center,
          style: question,
        ),
        SizedBox(height: compact ? 14 : 24),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The captions are said with their picks, below; on their
                // own they would be read as a list of names.
                ExcludeSemantics(
                  child: Row(
                    // Bottoms aligned, so a name on two lines still sits
                    // right on its tile.
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: _PickCaption(
                          text: l.games_thisOrThat_you.toUpperCase(),
                        ),
                      ),
                      const SizedBox(width: _gap),
                      Expanded(
                        child: _PickCaption(text: _partner(l).toUpperCase()),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: compact ? 8 : 10),
                // Each pick on the game's playing card, in its side's
                // colour (owner 2026-12-13), turning over in turn.
                ThisOrThatCardRow(
                  captions: false,
                  gap: _gap,
                  maxCardHeight: pickHeight + (compact ? 26 : 42),
                  left: ThisOrThatCardPick(
                    key: const ValueKey('this-or-that-reveal-you'),
                    owner: l.games_thisOrThat_you,
                    side: widget.userChoice,
                    answer: widget.userChoiceText,
                    emoji: widget.userChoiceEmoji,
                  ),
                  right: ThisOrThatCardPick(
                    key: const ValueKey('this-or-that-reveal-partner'),
                    owner: thisOrThatPartnerLabel(
                      l,
                      widget.partnerName,
                      sentenceStart: true,
                    ),
                    side: widget.partnerChoice,
                    answer: widget.partnerChoiceText,
                    emoji: widget.partnerChoiceEmoji,
                  ),
                  wrapCard:
                      (index, card) => _Turning(
                        turnKey: ValueKey(
                          index == 0
                              ? 'this-or-that-reveal-you-flip'
                              : 'this-or-that-reveal-partner-flip',
                        ),
                        animation: _controller,
                        turn: _turn(index),
                        fromLeft: index == 0,
                        child: card,
                      ),
                ),
              ],
            ),
            // Over the pair, from the seam between them. It plays when
            // [_bursts] goes up, which happens once, on a match.
            Positioned.fill(
              child: Center(
                child: GameBurst(
                  count: _bursts,
                  color: GameTheme.onGround,
                  size: 240,
                  rays: 12,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 12 : 22),
        MatchIndicator(isMatch: widget.isMatch, animation: _resultAnimation),
        if (soFar != null) ...[
          const SizedBox(height: _soFarGap),
          Text(
            soFar,
            key: const ValueKey('tot-matches-so-far'),
            textAlign: TextAlign.center,
            style: soFarStyle,
          ),
        ],
      ],
    );
  }

  static const double _soFarGap = 10;

  /// "2 matches so far", in the reel; null on its own.
  String? _soFarText(AppLocalizations l) {
    final count = widget.matchesSoFar;
    if (count == null) return null;
    if (count == 0) return l.games_thisOrThat_noMatchesSoFar;
    return l.games_thisOrThat_matchesSoFar(count);
  }

  /// Who the second pick belongs to, as a caption says it.
  String _partner(AppLocalizations l) =>
      thisOrThatPartnerLabel(l, widget.partnerName);

  static const double _gap = 12;
}

/// "YOU" or the partner's name, over their pick. On the backdrop, so white.
class _PickCaption extends StatelessWidget {
  const _PickCaption({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      maxLines: 2,
      style: const TextStyle(
        color: GameTheme.onGround,
        fontSize: 13,
        height: 1.2,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.4,
      ),
    );
  }
}

/// A pick's card turning over into view.
///
/// It starts edge-on and swings round to face the player, overshooting a
/// little before it settles. There is no fade: edge-on, it is already
/// invisible. At rest the transform is exactly none.
class _Turning extends StatelessWidget {
  const _Turning({
    required this.turnKey,
    required this.animation,
    required this.turn,
    required this.fromLeft,
    required this.child,
  });

  final Key turnKey;
  final Animation<double> animation;
  final Interval turn;
  final bool fromLeft;
  final Widget child;

  Matrix4 _at(double progress) {
    if (progress >= 1) return Matrix4.identity();
    final eased = GameMotion.settleCurve.transform(progress);
    final angle = (1 - eased) * (math.pi / 2) * (fromLeft ? -1 : 1);
    return Matrix4.identity()
      // A little perspective, so the turn reads as a turn.
      ..setEntry(3, 2, 0.0012)
      ..translate(0.0, 18 * (1 - eased))
      ..rotateY(angle);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder:
          (context, card) => Transform(
            key: turnKey,
            alignment: Alignment.center,
            transform: _at(turn.transform(animation.value)),
            child: card,
          ),
    );
  }
}
