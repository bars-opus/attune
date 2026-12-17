// Surprise us, revealed (owner 2026-12-07): while it picks, the kinds of
// date shuffle in a circle, like a dial turning; then the idea lands, its
// icon popping in with a soft ring, and its name, "You both liked this",
// what it is and a few things to try rising in one after another. Each
// shuffle step ticks (game_step + a selection click), slowing to rest; the
// landing chimes (game_reveal). Sounds follow the silent switch (iOS
// ambient). With reduce motion everything simply shows: no ticks, one chime.
import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/core/widgets/info_pill.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../domain/date_idea_library.dart';
import '../../domain/date_surprise.dart';
import '../../domain/planning_idea_icon.dart';
import '../planning_ui.dart';

const _circle = 88.0;

/// The gaps between the shuffle's steps (owner 2026-12-08): quick, then
/// slowing, like a wheel coming to rest. Each step ticks.
const dateSurpriseSteps = [
  Duration(milliseconds: 55),
  Duration(milliseconds: 60),
  Duration(milliseconds: 65),
  Duration(milliseconds: 70),
  Duration(milliseconds: 80),
  Duration(milliseconds: 90),
  Duration(milliseconds: 105),
  Duration(milliseconds: 120),
  Duration(milliseconds: 140),
  Duration(milliseconds: 165),
];

/// The least time the shuffle shows: every step, so the reveal reads as a
/// pick and not a flicker.
final dateSurpriseMinShuffle = dateSurpriseSteps.fold<Duration>(
  Duration.zero,
  (a, b) => a + b,
);

/// While Surprise us picks: the kinds of date turning in a circle, each
/// step a soft tick and a picker-wheel click; past the last step (a slow
/// network) it keeps turning at that pace.
class DateSurpriseShuffle extends ConsumerStatefulWidget {
  const DateSurpriseShuffle({super.key, this.turning});

  /// False once the idea has landed: the shuffle, still fading out, stops
  /// ticking.
  final ValueListenable<bool>? turning;

  @override
  ConsumerState<DateSurpriseShuffle> createState() =>
      _DateSurpriseShuffleState();
}

class _DateSurpriseShuffleState extends ConsumerState<DateSurpriseShuffle> {
  static final _kinds = DateIdeaSection.values;
  Timer? _timer;
  int _i = 0;
  int _step = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Reduce motion: no turning, so no ticks.
    if (!MediaQuery.disableAnimationsOf(context)) _next();
  }

  void _next() {
    final gap = dateSurpriseSteps[_step.clamp(0, dateSurpriseSteps.length - 1)];
    _timer = Timer(gap, () {
      if (!mounted || !(widget.turning?.value ?? true)) return;
      ref.read(soundServiceProvider).play(AppSound.gameStep);
      ref.read(hapticsProvider).selection();
      setState(() {
        _i = (_i + 1) % _kinds.length;
        _step++;
      });
      _next();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final kind = _kinds[_i];
    final tone = planningTone(context, kind.color);
    return SizedBox(
      width: double.infinity,
      child: Semantics(
        label: AppLocalizations.of(context)!.planning_surpriseFinding,
        liveRegion: true,
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
          // Centred, as the idea that lands after it.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration:
                    reduce ? Duration.zero : const Duration(milliseconds: 120),
                width: _circle,
                height: _circle,
                decoration: BoxDecoration(
                  color: tone.container,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 110),
                    transitionBuilder:
                        (child, a) => SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.6),
                            end: Offset.zero,
                          ).animate(a),
                          child: FadeTransition(opacity: a, child: child),
                        ),
                    child: Icon(
                      reduce ? Icons.casino_outlined : kind.icon,
                      key: ValueKey(reduce ? 'still' : kind.name),
                      size: 40,
                      color: tone.onContainer,
                    ),
                  ),
                ),
              ),
              const Gap(Spacing.md),
              Text(
                AppLocalizations.of(context)!.planning_surprisePicking,
                key: const ValueKey('surprise-shuffle-text'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The picked idea: its icon, name, that you both liked it, what it is and
/// (a library idea) a few things to try.
class DateSurpriseReveal extends ConsumerStatefulWidget {
  const DateSurpriseReveal({super.key, required this.pick});

  final DateSurprisePick pick;

  @override
  ConsumerState<DateSurpriseReveal> createState() => _DateSurpriseRevealState();
}

class _DateSurpriseRevealState extends ConsumerState<DateSurpriseReveal>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    // It lands: one warm chime and a firmer click (owner 2026-12-08),
    // reduce motion too.
    ref.read(soundServiceProvider).play(AppSound.gameReveal);
    ref.read(hapticsProvider).light();
  }

  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _in.value = 1;
    } else if (!_in.isAnimating && _in.value == 0) {
      _in.forward();
    }
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  /// [child] fading and rising in over [from]..[to] of the reveal.
  Widget _rise(double from, double to, Widget child) {
    final a = CurvedAnimation(
      parent: _in,
      curve: Interval(from, to, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(a),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pick = widget.pick;
    final l = AppLocalizations.of(context)!;
    final about = pick.about(l);
    final tries = pick.library?.activities(l).take(3).toList() ?? const <String>[];
    final tone = planningTone(context, planningIdeaColor(pick.title));
    final pop = CurvedAnimation(
      parent: _in,
      curve: const Interval(0, 0.55, curve: Curves.elasticOut),
    );
    final ring = CurvedAnimation(
      parent: _in,
      curve: const Interval(0.05, 0.6, curve: Curves.easeOut),
    );
    return Column(
      key: const ValueKey('surprise-reveal'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Gap(Spacing.md),
        // The icon pops in; a ring spreads from it once and fades.
        SizedBox(
          height: _circle * 1.5,
          child: AnimatedBuilder(
            animation: _in,
            builder:
                (context, _) => Stack(
                  alignment: Alignment.center,
                  children: [
                    if (ring.value < 1)
                      Opacity(
                        opacity: (1 - ring.value) * 0.6,
                        child: Container(
                          width: _circle * (1 + 0.5 * ring.value),
                          height: _circle * (1 + 0.5 * ring.value),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: tone.container, width: 6),
                          ),
                        ),
                      ),
                    Transform.scale(
                      scale: 0.5 + 0.5 * pop.value,
                      child: Opacity(
                        opacity: _in.value < 0.1 ? _in.value * 10 : 1,
                        child: Container(
                          key: const ValueKey('surprise-icon'),
                          width: _circle,
                          height: _circle,
                          decoration: BoxDecoration(
                            color: tone.container,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            planningIdeaIcon(pick.title),
                            size: 40,
                            color: tone.onContainer,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
          ),
        ),
        const Gap(Spacing.sm),
        _rise(
          0.25,
          0.6,
          Text(
            pick.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Gap(Spacing.sm),
        _rise(
          0.35,
          0.7,
          // A match says so; else, a library idea's kind.
          Center(
            child:
                pick.matched
                    ? InfoPill(
                      icon: Icons.favorite_rounded,
                      label: l.planning_pickBothLiked,
                    )
                    : pick.library != null
                    ? InfoPill(
                      icon: pick.library!.section.icon,
                      label: pick.library!.section.label(AppLocalizations.of(context)!),
                    )
                    : const SizedBox.shrink(),
          ),
        ),
        if (about != null) ...[
          const Gap(Spacing.md),
          _rise(
            0.45,
            0.8,
            Text(
              about,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
        if (tries.isNotEmpty) ...[
          const Gap(Spacing.md),
          _rise(
            0.55,
            0.95,
            Container(
              key: const ValueKey('surprise-tries'),
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: Spacing.smMd,
              ),
              decoration: BoxDecoration(
                color: scheme.onSurface.withValues(alpha: 0.05),
                borderRadius: BorderRadiusTokens.mdAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.planning_surpriseThingsToTry, style: theme.textTheme.labelLarge),
                  const Gap(Spacing.xs),
                  for (final t in tries)
                    Padding(
                      padding: const EdgeInsets.only(top: Spacing.xs),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: tone.onContainer,
                            ),
                          ),
                          const Gap(Spacing.sm),
                          Expanded(
                            child: Text(t, style: theme.textTheme.bodyMedium),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
