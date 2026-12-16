import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:typed_data';

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_how_to_play_sheet.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_ball_painter.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:flutter/material.dart';

/// The rules of pool in eight short entries (Spec §8.5), on the games'
/// info sheet. [openAt] is a foul code, `'eight'`, or a rule's id: the
/// sheet opens scrolled to that rule ([PoolStrings.ruleFor]), marked.
Future<void> showPoolRules(BuildContext context, {String? openAt}) =>
    showGameInfoSheet(
      context,
      theme: PoolLook.theme,
      child: PoolRulesSheet(openAt: openAt),
    );

/// The sheet [showPoolRules] opens.
class PoolRulesSheet extends StatefulWidget {
  const PoolRulesSheet({super.key, this.openAt});

  final String? openAt;

  static Key entryKey(String id) => ValueKey('pool-rule-$id');
  static Key pictureKey(String id) => ValueKey('pool-rule-picture-$id');

  /// The rule [openAt] names: itself when it is a rule's id, else the rule
  /// its foul opens at.
  static String? ruleOf(String? openAt) {
    if (openAt == null) return null;
    for (final id in PoolStrings.ruleIds) {
      if (id == openAt) return id;
    }
    return PoolStrings.ruleFor(openAt);
  }

  @override
  State<PoolRulesSheet> createState() => _PoolRulesSheetState();
}

class _PoolRulesSheetState extends State<PoolRulesSheet> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  final GlobalKey _marked = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (PoolRulesSheet.ruleOf(widget.openAt) == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final entry = _marked.currentContext;
      if (!mounted || entry == null) return;
      // At the top of the sheet, as far as it scrolls; at once.
      Scrollable.ensureVisible(entry);
    });
  }

  @override
  Widget build(BuildContext context) {
    final marked = PoolRulesSheet.ruleOf(widget.openAt);
    return GameInfoSheet(
      title: PoolStrings.rulesTitle(l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final rule in PoolStrings.rules(l))
            KeyedSubtree(
              key: PoolRulesSheet.entryKey(rule.id),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PoolRuleEntry(
                  key: rule.id == marked ? _marked : null,
                  id: rule.id,
                  title: rule.title,
                  body: rule.body,
                  marked: rule.id == marked,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One rule: its picture, its title and its words. [marked]: the rule a
/// Why? opened the sheet at, edged in the game's brass.
class PoolRuleEntry extends StatelessWidget {
  const PoolRuleEntry({
    super.key,
    required this.id,
    required this.title,
    required this.body,
    this.marked = false,
  });

  final String id;
  final String title;
  final String body;
  final bool marked;

  static const TextStyle _heading = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    color: GameTheme.onGround,
  );
  static const TextStyle _body = TextStyle(
    fontSize: 16,
    height: 1.35,
    color: GameTheme.onGround,
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: marked,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: marked ? PoolLook.theme.primary.withValues(alpha: 0.16) : null,
          border: Border.all(
            color: marked ? PoolLook.theme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: SizedBox(
                key: PoolRulesSheet.pictureKey(id),
                height: 26,
                width: double.infinity,
                child: CustomPaint(painter: _RulePicture(_ballsOf(id))),
              ),
            ),
            const SizedBox(height: 8),
            Text(title, style: _heading),
            const SizedBox(height: 4),
            Text(body, style: _body),
          ],
        ),
      ),
    );
  }

  /// The balls each rule's picture lines up.
  static List<int> _ballsOf(String id) => switch (id) {
    'break' => const [0, 1, 10, 2, 8, 3, 11],
    'open' => const [0, 4, 12, 6],
    'groups' => const [1, 2, 3, 9, 10, 11],
    'legal' => const [0, 5],
    'fouls' => const [0, 14],
    'in_hand' => const [0],
    'eight' => const [0, 8],
    _ => const [8],
  };
}

/// A row of balls, from the left.
class _RulePicture extends CustomPainter {
  _RulePicture(this.balls);

  final List<int> balls;

  static final Float64List _still = Float64List.fromList(const [
    1, 0, 0, //
    0, 1, 0, //
    0, 0, 1, //
  ]);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2 - 1;
    for (var i = 0; i < balls.length; i++) {
      paintPoolBall(
        canvas,
        Offset(r + 1 + i * (2 * r + 6), size.height / 2),
        r,
        balls[i],
        turn: _still,
      );
    }
  }

  @override
  bool shouldRepaint(_RulePicture old) => old.balls != balls;
}
