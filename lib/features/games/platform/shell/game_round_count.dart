import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// "3/10" under a game's settings button (owner 2026-12-14: no "Round"), on the app's rolling
/// counter: a new round rolls to its number. Read out as "Round 3 of 10".
///
/// One counter for every game that shows its round this way (Truth or
/// Dare, This or That), so they cannot drift apart.
class GameRoundCount extends StatefulWidget {
  const GameRoundCount({
    super.key,
    required this.game,
    required this.round,
    required this.total,
  });

  /// Which game's counter this is: each game remembers its own last round.
  final String game;
  final int round;
  final int total;

  @override
  State<GameRoundCount> createState() => _GameRoundCountState();
}

class _GameRoundCountState extends State<GameRoundCount> {
  /// The round each game's last counter on screen came to rest on, so a
  /// screen opened on the next round rolls from the one before.
  static final Map<String, int> _last = {};

  late int _shown;

  @override
  void initState() {
    super.initState();
    // Read before it is written: where the last counter stopped.
    _shown = _last[widget.game] ?? widget.round;
    _last[widget.game] = widget.round;
    if (_shown != widget.round) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _shown = widget.round);
      });
    }
  }

  @override
  void didUpdateWidget(GameRoundCount oldWidget) {
    super.didUpdateWidget(oldWidget);
    _shown = widget.round;
    _last[widget.game] = widget.round;
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall?.copyWith(
      color: GameTheme.onGround,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final round =
        MediaQuery.disableAnimationsOf(context) ? widget.round : _shown;
    return Semantics(
      container: true,
      label: GameText.roundOf(AppLocalizations.of(context)!, widget.round, widget.total),
      child: ExcludeSemantics(
        // "/10" as the counter's own suffix: it sits in the same fixed
        // slot as the rolling digit, so both stand on one line. As bare
        // text beside the counter it sat a little higher (owner
        // 2026-12-13, the voice note's fix).
        child: AnimatedRollingCounter(
          count: round,
          style: style,
          prefix: '',
          suffix: '/${widget.total}',
        ),
      ),
    );
  }
}
