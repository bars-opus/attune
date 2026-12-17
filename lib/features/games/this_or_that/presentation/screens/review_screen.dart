import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_sent_tick.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_pick_cards.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// The player's ten answers before they lock them in (all at once, owner
/// 2026-12-13): each question with the card picked; a row opens its
/// question to change the pick.
class ThisOrThatReviewScreen extends StatefulWidget {
  const ThisOrThatReviewScreen({
    super.key,
    required this.rounds,
    required this.picks,
    required this.onEdit,
    required this.onLockIn,
    required this.totalRounds,
    this.dealIn = true,
    this.onLockedInShown,
  });

  final List<GameRound> rounds;

  /// roundId → 'a' | 'b'.
  final Map<String, String> picks;

  /// The round's index in [rounds].
  final ValueChanged<int> onEdit;

  /// Throws when the answers could not be locked in.
  final Future<void> Function() onLockIn;
  final int totalRounds;

  /// The picks come in one after another (owner 2026-12-14). Only the first
  /// time the review shows: back from changing a pick, they are just there.
  final bool dealIn;

  /// After a lock-in that went through, once its tick has played (at once
  /// under Reduce Motion): the game may move on now.
  final VoidCallback? onLockedInShown;

  @override
  State<ThisOrThatReviewScreen> createState() => _ThisOrThatReviewScreenState();
}

class _ThisOrThatReviewScreenState extends State<ThisOrThatReviewScreen>
    with SingleTickerProviderStateMixin {
  /// The heading, then each pick a stagger after the one before.
  late final AnimationController _deal = AnimationController(
    vsync: this,
    duration: GameMotion.enter + GameMotion.stagger * widget.rounds.length,
    value: 1,
  );
  bool _dealStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dealStarted) return;
    _dealStarted = true;
    if (widget.dealIn && !MediaQuery.disableAnimationsOf(context)) {
      _deal.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _deal.dispose();
    super.dispose();
  }

  /// The [index]th piece (0 is the heading): it fades in and rises a little
  /// into place, settling with a small spring.
  Widget _dealt(int index, Widget child, {Key? key}) {
    final total = _deal.duration!.inMicroseconds;
    final start = (GameMotion.stagger * index).inMicroseconds / total;
    final end = start + GameMotion.enter.inMicroseconds / total;
    final fade = CurvedAnimation(
      parent: _deal,
      curve: Interval(start, end.clamp(0, 1), curve: GameMotion.enterCurve),
    );
    final rise = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _deal,
        curve: Interval(start, end.clamp(0, 1), curve: GameMotion.settleCurve),
      ),
    );
    return FadeTransition(
      key: key,
      opacity: fade,
      child: SlideTransition(position: rise, child: child),
    );
  }

  bool _busy = false;
  bool _failed = false;

  /// The tick shows where Lock in my answers is (owner 2026-12-14).
  final GlobalKey _lockInButton = GlobalKey();

  Future<void> _lockIn() async {
    if (_busy) return;
    // Set before the frame, so a second tap in this one is refused too.
    _busy = true;
    setState(() => _failed = false);
    // Taken now: the game can move on to waiting as soon as the lock-in
    // lands, and this screen goes with it.
    final lockedInLabel = AppLocalizations.of(context)!.games_thisOrThat_lockedIn;
    final stage =
        MediaQuery.disableAnimationsOf(context)
            ? null
            : Overlay.maybeOf(context, rootOverlay: true);
    final accent = ThisOrThatPalette.of(context).thisColor;
    final buttonAt = gameOverlayRectOf(context, _lockInButton);
    try {
      await widget.onLockIn();
      // The tick from Truth or Dare's send (owner 2026-12-14), where the
      // button is, before the wait for the partner shows.
      if (stage != null && stage.mounted && buttonAt != null) {
        insertGameSentTick(
          stage,
          over: buttonAt,
          accent: accent,
          label: lockedInLabel,
          key: const Key('tot-locked-tick'),
        );
        // On this screen, start to end (owner 2026-12-14), before the wait
        // or the reveal comes in.
        await Future<void>.delayed(gameSentTickLength);
      }
      widget.onLockedInShown?.call();
      // Locked in: the game moves on to waiting or the reveal, and this
      // screen stays busy until it goes, so a second tap sends nothing.
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final palette = ThisOrThatPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    return ThisOrThatGameScaffold(
      scrollable: true,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GameWriteStatus(
            working: false,
            failed: _failed,
            failureText: l.games_thisOrThat_answersNotReached,
          ),
          GamePrimaryButton(
            key: _lockInButton,
            label: l.games_thisOrThat_lockInAnswers,
            icon: Icons.lock_rounded,
            busy: _busy,
            onTap: _busy ? null : _lockIn,
          ),
          const SizedBox(height: 10),
          Text(
            l.games_thisOrThat_lockInNote,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: palette.mutedInk,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _dealt(
            0,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.games_thisOrThat_yourTenAnswers,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    color: GameTheme.onGround,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.games_thisOrThat_tapToChange,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: GameTheme.onGround,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < widget.rounds.length; i++) ...[
            _dealt(
              i + 1,
              key: Key('tot-review-in-$i'),
              _ReviewRow(
                key: Key('tot-review-row-$i'),
                round: widget.rounds[i],
                pick: widget.picks[widget.rounds[i].id],
                onTap:
                    widget.rounds[i].bothAnswered || _busy
                        ? null
                        : () => widget.onEdit(i),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    super.key,
    required this.round,
    required this.pick,
    required this.onTap,
  });

  final GameRound round;
  final String? pick;
  final VoidCallback? onTap;

  static const double _cardWidth = 92;
  static const double _cardMaxHeight = 118;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final palette = ThisOrThatPalette.of(context);
    final answer =
        pick == 'a'
            ? (round.optionA ?? l.games_thisOrThat_optionA)
            : pick == 'b'
            ? (round.optionB ?? l.games_thisOrThat_optionB)
            : l.games_thisOrThat_noPickYet;
    final emoji =
        pick == 'a'
            ? round.emojiA
            : pick == 'b'
            ? round.emojiB
            : null;
    final fit = ThisOrThatPickCards.fitUpright(
      width: _cardWidth,
      answers: [answer],
      hasEmoji: emoji != null && emoji.isNotEmpty,
      scaler: MediaQuery.textScalerOf(context),
      base: DefaultTextStyle.of(context).style,
      maxHeight: _cardMaxHeight,
    );

    return Semantics(
      button: onTap != null,
      label: l.games_thisOrThat_reviewRowSemantics(
        round.roundNumber,
        round.displayQuestionTextIn(l),
        answer,
      ),
      excludeSemantics: true,
      child: Material(
        color: palette.panel,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The number in a full circle (owner 2026-12-14),
                      // grown with the text so "10" never crowds it.
                      Container(
                        key: Key('tot-review-number-${round.roundNumber - 1}'),
                        width: MediaQuery.textScalerOf(context).scale(26),
                        height: MediaQuery.textScalerOf(context).scale(26),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: palette.mutedInk,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '${round.roundNumber}',
                          maxLines: 1,
                          style: Theme.of(
                            context,
                          ).textTheme.labelMedium?.copyWith(
                            color: palette.mutedInk,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        round.displayQuestionTextIn(l),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: palette.ink,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: _cardWidth,
                  height: fit.height,
                  child: ThisOrThatCard(
                    side: pick,
                    answer: answer,
                    emoji: fit.showEmoji ? emoji : null,
                    picked: pick != null,
                    upright: true,
                    lift: false,
                    answerStyle: fit.answerStyle,
                    emojiSize: fit.emojiSize,
                    onTap: null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
