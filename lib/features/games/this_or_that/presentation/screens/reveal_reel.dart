import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/reveal_screen.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_reveal_opening.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Every answer turning over, one question at a time, once both partners
/// have locked in (all at once, owner 2026-12-13). Each question is the
/// reveal screen: the two picks turn over and the verdict lands, with the
/// matches so far under it. Next moves on; the last, and Skip, go to the
/// result ([onFinished]).
class ThisOrThatRevealReel extends StatefulWidget {
  const ThisOrThatRevealReel({
    super.key,
    required this.rounds,
    required this.isPartnerA,
    required this.partnerName,
    required this.celebrate,
    required this.onFinished,
  });

  final List<GameRound> rounds;
  final bool isPartnerA;
  final String partnerName;

  /// Bursts and sounds on each question; false when the reveal was already
  /// watched (on this phone or another).
  final bool celebrate;
  final VoidCallback onFinished;

  @override
  State<ThisOrThatRevealReel> createState() => _ThisOrThatRevealReelState();
}

class _ThisOrThatRevealReelState extends State<ThisOrThatRevealReel> {
  int _index = 0;

  /// The opening plays first: both are locked in, here comes the reveal
  /// (owner 2026-12-14). Only when celebrating, never under reduced motion.
  bool? _opening;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _opening ??= widget.celebrate && !reduceMotionOf(context);
  }

  static bool _isMatch(GameRound round) =>
      round.answerA != null && round.answerA == round.answerB;

  static String _text(AppLocalizations l, GameRound round, String? side) =>
      side == 'a'
          ? (round.optionA ?? l.games_thisOrThat_optionA)
          : side == 'b'
          ? (round.optionB ?? l.games_thisOrThat_optionB)
          : '';

  static String _emoji(GameRound round, String? side) =>
      side == 'a'
          ? (round.emojiA ?? '')
          : side == 'b'
          ? (round.emojiB ?? '')
          : '';

  void _next() {
    if (_index + 1 >= widget.rounds.length) {
      widget.onFinished();
      return;
    }
    setState(() => _index++);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final rounds = widget.rounds;
    final round = rounds[_index];
    final isLast = _index + 1 >= rounds.length;
    final mine = widget.isPartnerA ? round.answerA : round.answerB;
    final theirs = widget.isPartnerA ? round.answerB : round.answerA;
    final matchesSoFar = rounds.take(_index + 1).where(_isMatch).length;

    if (_opening ?? false) {
      return _fade(
        ThisOrThatRevealOpening(
          key: const ValueKey('tot-reel-opening'),
          onDone: () {
            if (mounted) setState(() => _opening = false);
          },
        ),
      );
    }

    return _fade(KeyedSubtree(
      key: const ValueKey('tot-reel-body'),
      child: RevealScreen(
      // A new screen per question, so each turns over and lands afresh.
      key: ValueKey('tot-reel-${round.id}'),
      questionText: round.displayQuestionTextIn(l),
      userChoice: mine ?? '',
      userChoiceText: _text(l, round, mine),
      userChoiceEmoji: _emoji(round, mine),
      partnerChoice: theirs ?? '',
      partnerChoiceText: _text(l, round, theirs),
      partnerChoiceEmoji: _emoji(round, theirs),
      partnerName: widget.partnerName,
      roundNumber: round.roundNumber,
      totalRounds: rounds.length,
      isMatch: _isMatch(round),
      celebrate: widget.celebrate,
      matchesSoFar: matchesSoFar,
      nextLabel: isLast
          ? l.games_thisOrThat_seeOurResult
          : l.games_thisOrThat_nextAnswer,
      onNext: _next,
      onSkip: isLast ? null : widget.onFinished,
    )));
  }

  /// The opening fades into the reel. The switcher only ever sees two
  /// children (the opening, then the reel's body), so moving from one
  /// answer to the next inside the body is not faded, as before.
  Widget _fade(Widget child) => AnimatedSwitcher(
    duration: GameMotion.of(context, GameMotion.enter),
    child: child,
  );
}
