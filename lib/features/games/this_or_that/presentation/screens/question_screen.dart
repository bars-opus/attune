import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_pick_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One question of the all-at-once game (owner 2026-12-13): tapping a card
/// picks it and hands the pick to [onPick]. The answer flow
/// (ThisOrThatAnswerFlow) saves and sends it and moves on; there is no
/// lock per question. [onPick] null shows [picked] fixed: a round already
/// revealed under the old rules.
class QuestionScreen extends ConsumerStatefulWidget {
  const QuestionScreen({
    super.key,
    required this.roundId,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    this.emojiA,
    this.emojiB,
    required this.roundNumber,
    required this.totalRounds,
    required this.tone,
    this.partnerName = 'Partner',
    this.isCustom = false,
    required this.picked,
    required this.onPick,
    this.onPrevious,
    required this.partnerLockedIn,
    this.waitingToConnect = false,
  });

  final String roundId;
  final String questionText;
  final String optionA;
  final String optionB;
  final String? emojiA;
  final String? emojiB;
  final int roundNumber;
  final int totalRounds;
  final String tone;
  final String partnerName;
  final bool isCustom;

  /// The viewer's pick of this round, 'a' or 'b', or null.
  final String? picked;
  final ValueChanged<String>? onPick;

  /// Back to the question before; null on the first.
  final VoidCallback? onPrevious;

  /// The partner has locked in their ten.
  final bool partnerLockedIn;

  /// A pick is saved on this phone and waiting to be sent.
  final bool waitingToConnect;

  @override
  ConsumerState<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends ConsumerState<QuestionScreen>
    with SingleTickerProviderStateMixin {
  late String? _selectedChoice = widget.picked;
  bool _startedEntrance = false;

  /// What the tutorial points at: the heads of the two cards (THIS, OR,
  /// THAT).
  final GlobalKey _headsKey = GlobalKey();

  /// Raised by How to play, to show the tutorial again.
  int _coachReplay = 0;
  late final AnimationController _entranceController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 680),
  );

  @override
  void didUpdateWidget(covariant QuestionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.picked != oldWidget.picked) _selectedChoice = widget.picked;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_startedEntrance) return;
    _startedEntrance = true;
    if (reduceMotionOf(context)) {
      _entranceController.value = 1;
    } else {
      _entranceController.forward();
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _selectChoice(String choice) {
    final onPick = widget.onPick;
    if (onPick == null) return;
    ref.read(gameFeedbackProvider).fire(GameEvent.tap);
    // The pick already made, tapped again, moves on too (owner
    // 2026-12-14): back on a question, it is how to go forward.
    if (_selectedChoice != choice) setState(() => _selectedChoice = choice);
    onPick(choice);
  }

  /// The partner's name, or null when the router found none and passed
  /// its placeholder: the words then say "your partner".
  String? get _partnerName {
    final name = widget.partnerName.trim();
    return thisOrThatPartnerKnown(name) ? name : null;
  }

  /// How to play, on this screen, is the tutorial again rather than the
  /// rules. The settings sheet calls this while it is still open, so it is
  /// closed first: a tutorial replayed under the sheet would not be seen.
  void _replayCoach() {
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      Navigator.of(context).popUntil((other) => other == route);
    }
    setState(() => _coachReplay++);
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThisOrThatPalette.of(context);
    final partner = _partnerName;

    return ThisOrThatGameScaffold(
      roundNumber: widget.roundNumber,
      totalRounds: widget.totalRounds,
      onHowToPlay: _replayCoach,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.onPrevious != null) ...[
            GameSecondaryButton(label: 'Previous', onTap: widget.onPrevious),
            const SizedBox(height: 10),
          ],
          // Under Previous, just above the hidden line (owner 2026-12-14).
          Text(
            'No wrong answer. Pick the one that feels true first.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: GameTheme.onGround,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your answers stay hidden until you have both locked in.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: palette.mutedInk,
              letterSpacing: 0,
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child:
                widget.waitingToConnect
                    ? Container(
                      key: const ValueKey('answer-waiting-to-connect'),
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: palette.thatColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: palette.thatColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            size: 18,
                            color: palette.thatColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Waiting to connect. Your picks are saved on this device.',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(
                                color: palette.ink,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
      // Around the body, not the screen: the bubble sits under the header.
      child: GameCoach(
        gameType: 'this_or_that',
        replay: _coachReplay,
        steps: [
          GameCoachStep(
            text: 'Tap the THIS card or the THAT card to choose.',
            target: _headsKey,
            ring: false,
          ),
          GameCoachStep(
            text:
                'Answer all ten, then lock them in. ${partner ?? 'Your '
                    'partner'} sees nothing until you have both locked in.',
            target: _headsKey,
            ring: false,
          ),
          // Back at the cards: a step that pointed at nothing would put its
          // bubble at the top, over the question on a small phone.
          GameCoachStep(
            text: 'When you have both locked in, every answer turns over.',
            target: _headsKey,
            ring: false,
          ),
        ],
        child: Column(
          children: [
            // No tone label here (owner 2026-12-14): the tone was chosen at
            // the start, and "Connecting" read as the network.
            // Only once the partner has locked in (owner 2026-12-14):
            // nothing about their progress before, so nobody feels watched.
            // It keeps its room, so the cards never move; hidden from a
            // screen reader too. Centred under the counter.
            Center(
              child: Visibility(
                visible: widget.partnerLockedIn,
                maintainState: true,
                maintainAnimation: true,
                maintainSize: true,
                child: ThisOrThatPartnerPresence(
                  partnerName: widget.partnerName,
                ),
              ),
            ),
            // The round is in the header; the body does not repeat it.
            const SizedBox(height: 12),
            Expanded(
              child: AnimatedBuilder(
                animation: _entranceController,
                builder: (context, child) {
                  final value =
                      CurvedAnimation(
                        parent: _entranceController,
                        curve: const Interval(
                          0.18,
                          1,
                          curve: Curves.easeOutCubic,
                        ),
                      ).value;
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 26 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                // Two playing cards, THIS and THAT, under the question
                // (owner 2026-12-13). Tapping one picks it: it lifts and
                // takes its colour, and the flow moves on.
                //
                // The question and the cards, with the line under them,
                // are centred in the space they have. It scrolls where a
                // long question or large text does not fit.
                child: LayoutBuilder(
                  builder:
                      (context, constraints) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          // Centred where there is room; on a short
                          // screen from the top, so the cards sit as high
                          // as they can and a tutorial's bubble under them
                          // leaves their heads free.
                          child: Align(
                            alignment:
                                constraints.maxHeight < 400
                                    ? Alignment.topCenter
                                    : Alignment.center,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ThisOrThatPickCards(
                                  headsKey: _headsKey,
                                  questionText: widget.questionText,
                                  optionA: widget.optionA,
                                  optionB: widget.optionB,
                                  emojiA: widget.emojiA,
                                  emojiB: widget.emojiB,
                                  picked: _selectedChoice,
                                  onPick:
                                      widget.onPick == null
                                          ? null
                                          : _selectChoice,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
