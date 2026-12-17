import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_how_to_play_sheet.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:flutter/material.dart';

/// Everything a drag does, as buttons of at least 48 dp (Spec §10): Aim at…
/// (a ball I may hit, then a pocket), the aim turned 1° or 0.1° either way,
/// how hard to hit (five powers), where the cue strikes (nine spins),
/// placing the cue ball in hand, calling the 8's pocket, and Shoot.
///
/// Shown in place of the cue strip when the Step controls switch is on or a
/// screen reader is running. Holds nothing: the screen owns the aim.
class PoolStepControls extends StatelessWidget {
  const PoolStepControls({
    super.key,
    required this.aim,
    required this.enabled,
    required this.targets,
    required this.inHand,
    required this.onEight,
    required this.onAim,
    required this.aimAt,
    required this.onShoot,
    required this.onPlace,
    required this.onNudgePlace,
    required this.onCall,
    this.reason,
  });

  final PoolAim aim;

  /// Lining up a shot of mine. False draws [reason] in the controls' place.
  final bool enabled;

  /// The balls I may hit, for Aim at….
  final List<int> targets;
  final bool inHand;
  final bool onEight;

  final ValueChanged<PoolAim> onAim;

  /// Aims [ball] at [pocket]: false when it cannot be (the screen says why).
  final bool Function(int ball, int pocket) aimAt;

  /// Null while the shot may not be taken yet.
  final VoidCallback? onShoot;

  /// The cue ball in hand: 0 the head spot, 1 the centre, 2 the foot spot.
  final ValueChanged<int> onPlace;
  final ValueChanged<PoolNudge> onNudgePlace;
  final ValueChanged<int> onCall;

  /// Why the controls sleep.
  final String? reason;

  /// Power 150, 300, 475, 700 and 1000, named by [PoolStrings.powerNames(l)].
  static const List<int> powers = [150, 300, 475, 700, 1000];

  /// The power Shoot uses before one is chosen: Medium.
  static const int defaultPower = 475;

  /// Spin's nine positions, top row first, in thousandths of the radius
  /// (`a` right, `b` up), named by [PoolStrings.spinPositions(l)].
  static const List<(int, int)> spins = [
    (-350, 350), (0, 400), (350, 350), //
    (-400, 0), (0, 0), (400, 0), //
    (-350, -350), (0, -400), (350, -350), //
  ];

  static const Key shootKey = ValueKey('pool-step-shoot');

  /// The index in [powers] nearest [power].
  static int _powerIndex(int power) {
    var best = 0;
    for (var i = 1; i < powers.length; i++) {
      if ((powers[i] - power).abs() < (powers[best] - power).abs()) best = i;
    }
    return best;
  }

  int get _power => aim.drawn ? (aim.power * 1000).round() : defaultPower;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (!enabled) {
      return SizedBox(
        height: 52,
        child: Center(
          child: Text(
            reason ?? '',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GameTheme.mutedOnGround,
              fontSize: 14,
            ),
          ),
        ),
      );
    }
    final special =
        inHand
            ? _labelled(
              PoolStrings.stepPlace(l),
              GameSecondaryButton(
                label: PoolStrings.stepPlaceShort(l),
                onTap: () => _placeSheet(context),
              ),
            )
            : onEight
            ? _labelled(
              PoolStrings.stepCall(l),
              GameSecondaryButton(
                label: PoolStrings.stepCallShort(l),
                onTap: () => _callSheet(context),
              ),
            )
            : null;
    final aimAt = GameSecondaryButton(
      label: PoolStrings.aimAt(l),
      onTap: () => _aimSheet(context),
    );
    final nudges = [
      _nudge(l, Icons.rotate_left_rounded, 1, left: true),
      _nudge(l, Icons.chevron_left_rounded, 0.1, left: true),
      _nudge(l, Icons.chevron_right_rounded, 0.1, left: false),
      _nudge(l, Icons.rotate_right_rounded, 1, left: false),
    ];
    final power = _labelled(
      PoolStrings.stepPower(l, _powerIndex(_power)),
      GameSecondaryButton(
        label: PoolStrings.powerNames(l)[_powerIndex(_power)],
        onTap: () => _powerSheet(context),
      ),
    );
    final spin = _labelled(
      '${PoolStrings.spinTitle(l)} ${PoolStrings.spinSaid(l, aim.spinA, aim.spinB)}',
      GameSecondaryButton(
        label: PoolStrings.spinButton(l),
        onTap: () => _spinSheet(context),
      ),
    );
    final shoot = GamePrimaryButton(
      key: shootKey,
      label: PoolStrings.shoot(l),
      onTap: onShoot,
    );
    const gap = SizedBox(width: 8, height: 8);
    return LayoutBuilder(
      builder: (context, box) {
        // Aim at… beside the four turns needs about this much; on a small
        // phone (or large text) the turns get a row of their own.
        final wide =
            box.maxWidth >=
            4 * 50 + 54 + MediaQuery.textScalerOf(context).scale(17) * 4.2;
        if (wide) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: aimAt),
                  const SizedBox(width: 6),
                  ...nudges,
                ],
              ),
              gap,
              Row(
                children: [Expanded(child: power), gap, Expanded(child: spin)],
              ),
              gap,
              Row(
                children: [
                  if (special != null) ...[Expanded(child: special), gap],
                  Expanded(flex: 2, child: shoot),
                ],
              ),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: aimAt),
                if (special != null) ...[gap, Expanded(child: special)],
              ],
            ),
            gap,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: nudges,
            ),
            gap,
            Row(children: [Expanded(child: power), gap, Expanded(child: spin)]),
            gap,
            shoot,
          ],
        );
      },
    );
  }

  /// [child] spoken as [label], one button.
  Widget _labelled(String label, GameSecondaryButton child) => Semantics(
    button: true,
    label: label,
    container: true,
    excludeSemantics: true,
    onTap: child.onTap,
    child: child,
  );

  Widget _nudge(
    AppLocalizations l,
    IconData icon,
    double degrees, {
    required bool left,
  }) => Padding(
    padding: const EdgeInsets.only(left: 2),
    child: GameRoundButton(
      icon: icon,
      semanticLabel: PoolStrings.nudge(l, degrees, left: left),
      onTap: () => onAim(aim.turnedBy(left ? degrees : -degrees)),
    ),
  );

  /// A sheet of choices, each a button that closes it.
  void _choose(
    BuildContext context,
    String title,
    List<(String, VoidCallback)> options,
  ) {
    unawaited(
      showGameInfoSheet(
        context,
        theme: PoolLook.theme,
        child: Builder(
          builder:
              (sheet) => GameInfoSheet(
                title: title,
                child: _Options(
                  options: [
                    for (final (label, chosen) in options)
                      (
                        label,
                        () {
                          Navigator.of(sheet).pop();
                          chosen();
                        },
                      ),
                  ],
                ),
              ),
        ),
      ),
    );
  }

  void _powerSheet(BuildContext context) => _choose(context, PoolStrings.stepPowerTitle(AppLocalizations.of(context)!), [
    for (var i = 0; i < powers.length; i++)
      (
        PoolStrings.powerNames(AppLocalizations.of(context)!)[i],
        () => onAim(aim.withPull(powers[i] / 1000, 1)),
      ),
  ]);

  void _spinSheet(BuildContext context) =>
      _choose(context, PoolStrings.spinTitle(AppLocalizations.of(context)!), [
        for (var i = 0; i < spins.length; i++)
          (
            PoolStrings.spinPositions(AppLocalizations.of(context)!)[i],
            () => onAim(aim.withSpin(spins[i].$1 / 1000, spins[i].$2 / 1000)),
          ),
      ]);

  void _callSheet(BuildContext context) => _choose(context, PoolStrings.stepCallTitle(AppLocalizations.of(context)!), [
    for (final pocket in _pocketOrder)
      (PoolStrings.callPocketLabel(AppLocalizations.of(context)!, pocket), () => onCall(pocket)),
  ]);

  void _placeSheet(BuildContext context) => _choose(context, PoolStrings.stepPlaceTitle(AppLocalizations.of(context)!), [
    (PoolStrings.placeHeadSpot(AppLocalizations.of(context)!), () => onPlace(0)),
    (PoolStrings.placeCentre(AppLocalizations.of(context)!), () => onPlace(1)),
    (PoolStrings.placeFootSpot(AppLocalizations.of(context)!), () => onPlace(2)),
    for (final direction in PoolNudge.values)
      (PoolStrings.moveCueBall(AppLocalizations.of(context)!, direction), () => onNudgePlace(direction)),
  ]);

  void _aimSheet(BuildContext context) {
    unawaited(
      showGameInfoSheet(
        context,
        theme: PoolLook.theme,
        child: _AimAtSheet(targets: targets, aimAt: aimAt),
      ),
    );
  }

  /// The pockets far ones first, as they are seen from the head: top left,
  /// top right, middle left, middle right, bottom left, bottom right.
  static const List<int> _pocketOrder = [4, 5, 2, 3, 0, 1];
}

/// A column of choices, one button each.
class _Options extends StatelessWidget {
  const _Options({required this.options});

  final List<(String, VoidCallback)> options;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (label, onTap) in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GameSecondaryButton(label: label, onTap: onTap),
          ),
      ],
    );
  }
}

/// Aim at…: a ball I may hit, then its pocket.
class _AimAtSheet extends StatefulWidget {
  const _AimAtSheet({required this.targets, required this.aimAt});

  final List<int> targets;
  final bool Function(int ball, int pocket) aimAt;

  @override
  State<_AimAtSheet> createState() => _AimAtSheetState();
}

class _AimAtSheetState extends State<_AimAtSheet> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  int? _ball;

  @override
  Widget build(BuildContext context) {
    final ball = _ball;
    if (ball == null) {
      return GameInfoSheet(
        title: PoolStrings.aimAtTitle(l),
        child: _Options(
          options: [
            for (final id in widget.targets)
              (PoolStrings.aimAtBall(l, id), () => setState(() => _ball = id)),
          ],
        ),
      );
    }
    return GameInfoSheet(
      title: PoolStrings.aimAtPocketTitle(l, ball),
      child: _Options(
        options: [
          for (final pocket in PoolStepControls._pocketOrder)
            (
              PoolStrings.aimAtPocket(l, pocket),
              () {
                Navigator.of(context).pop();
                widget.aimAt(ball, pocket);
              },
            ),
        ],
      ),
    );
  }
}
