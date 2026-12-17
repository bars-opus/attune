import 'dart:math' as math;

import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/onboarding/presentation/widgets/animated_stepped_progress_bar.dart';

/// Which accent the deck uses. Set once the user picks Single vs Couples
/// (OnboardingFlow._mode); [neutral] is used before that choice exists.
enum OnboardingDeckAccent { neutral, single, couples }

/// Shell for onboarding steps.
///
/// For the attachment quiz ([enableDeck] = true) it renders as a card STACK:
/// the front card is largest and holds the live question; behind it, cards fan
/// UP and BACK — each smaller and shifted higher so only a shrinking sliver
/// shows above the front card.
///
/// Advancing (stepIndex changes) plays one continuous motion: the old front
/// card flies UP and off the top (ease-in — gentle then accelerates away) while
/// every card behind it shifts one position FORWARD (grows + lowers + brightens,
/// ease-out-back so it settles with a hair of overshoot). A fresh card fades in
/// at the very back so the stack always looks full.
///
/// Non-quiz steps ([enableDeck] = false) render as a single plain card.
class OnboardingDeckCard extends StatefulWidget {
  const OnboardingDeckCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,

    required this.stepIndex,
    this.icon = Icons.people,
    this.accent = OnboardingDeckAccent.neutral,
    this.enableDeck = false,
    this.progressValue = 0,
    this.totalSegments = 0,
    this.trailing,
    this.subtitleFontSize = 12,
    this.iconHeroTag,
  });

  final String title;
  final String subtitle;
  final Widget child;

  /// At the far right of the header row (the quiz's "1/18" count).
  final Widget? trailing;

  /// The quiz's two-line explanation reads larger than a step subtitle.
  final double subtitleFontSize;

  /// The header icon flies in from the screen before (a quiz's intro).
  final Object? iconHeroTag;
  final double progressValue;
  final int totalSegments;

  /// Shown in the header row. Each step picks whatever fits its content (a
  /// name field, a mode choice, the quiz, etc.) so the icon is dynamic per
  /// screen rather than the same glyph everywhere.
  final IconData icon;

  /// Changes exactly when the visible card should advance (the quiz folds its
  /// question index in here).
  final int stepIndex;

  final OnboardingDeckAccent accent;
  final bool enableDeck;

  @override
  State<OnboardingDeckCard> createState() => _OnboardingDeckCardState();
}

class _OnboardingDeckCardState extends State<OnboardingDeckCard>
    with TickerProviderStateMixin {
  // --- stack geometry (tune to taste) ---
  static const int _maxPeekCount = 3; // cards showing behind the front one
  static const double _peekSliver =
      12.0; // vertical sliver each back card shows
  static const double _peekInset = 14.0; // horizontal shrink per card back

  // Stable identities for the two card ROLES that ride a SingleChildScrollView
  // (see _cardSurface). Every AnimatedBuilder frame rebuilds the Stack's
  // children, and the branch that runs (rest / forward / reverse) changes
  // both the child COUNT and the geometry wrapper (Positioned.fill for a
  // flying card vs Positioned(height:) for a resting one). Without keys,
  // Flutter reconciles the Stack's children by index+type, so on the frame a
  // transition ends (_outgoing being nulled) the flying card's Positioned.fill
  // element at the tail gets matched into the resting card's Positioned(height:)
  // at that same index. The shared SingleChildScrollView render object is then
  // reused with the previous frame's constraints still in force and painted
  // before it relays out, which is exactly the "RenderBox was not laid out"
  // cascade. Distinct keys pin each role to its own element subtree, so a
  // flying scroll view is never fused into a resting one mid-frame — it
  // cleanly unmounts and the resting one mounts fresh instead.
  static const ValueKey<String> _frontSlotKey = ValueKey('deck-front-slot');
  static const ValueKey<String> _flyingCardKey = ValueKey('deck-flying-card');

  // --- advance motion timing ---
  // Spec 1 §2.2 (W10b): the 150-320 ms band, not 900 ms.
  static const Duration _advanceDuration = kMakeRoomDuration;

  // Two curves, because falling and settling want opposite shapes:
  //
  // _fallCurve — the card DROPPING off the bottom. easeIn = gravity: it creeps,
  // then flings away. This is the "falling" feel. (Quart is very steep at the
  // tail; easeInCubic is the same character but smoother if Quart snaps.)
  static const Curve _fallCurve = Curves.easeInCubic;
  //
  // _settleCurve — anything ARRIVING/RESTING (back cards shifting forward, the
  // incoming card): easeOut so it decelerates and comes to rest smoothly rather
  // than accelerating into its spot (which is what made easeIn feel jittery).
  static const Curve _settleCurve = Curves.easeOutCubic;
  //
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _advanceDuration,
  );

  // --- entrance (owner 2026-12-16) ---
  // When the deck first shows, the cards rise from the bottom one after
  // another — the back card first, the question card last — the reverse of
  // the drop on Next. Plays once; reduce motion skips it.
  static const Duration _entranceDuration = Duration(milliseconds: 600);
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: _entranceDuration,
  );
  bool _entranceDecided = false;

  /// The card leaving the front slot, kept so it can animate away while the new
  /// one arrives. Null except during a transition.
  Widget? _outgoing;

  /// True when the visible step went BACKWARD (Back tapped). Thse whole motion
  /// mirrors: the incoming (previous) card drops in from the top and the
  /// current front recedes down into the stack, rather than flying off the top.
  bool _reverse = false;

  /// Cached from didChangeDependencies — reading MediaQuery in didUpdateWidget /
  /// dispose is unsafe (the element may be deactivating).
  bool _reduceMotion = false;

  /// Peek count as it was BEFORE the transition in progress started, so a
  /// forward/reverse animation can interpolate from the old depth of stack
  /// to the new one (see [_peekCountFor]). Equal to the current count at rest.
  int _peekCountBefore = _maxPeekCount;

  @override
  void initState() {
    super.initState();
    // Clear the outgoing card via a status listener rather than a
    // Future.whenComplete: the listener is torn down with the controller in
    // dispose(), so it can never fire against a deactivated element (which is
    // what triggered the "deactivated widget's ancestor" crash).
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (_outgoing != null) setState(() => _outgoing = null);
      }
    });
    // The one-time "deal in" entrance (stack rises from below and fans out
    // on first paint) was removed — it read as busy/distracting. The deck
    // now simply appears already settled. Next/Back transitions (the
    // forward ripple-push and reverse rise) are untouched.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = reduceMotionOf(context);
    if (!_entranceDecided) {
      _entranceDecided = true;
      if (widget.enableDeck && !_reduceMotion) {
        _entrance.forward(from: 0);
      } else {
        _entrance.value = 1;
      }
    }
  }

  @override
  void didUpdateWidget(covariant OnboardingDeckCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enableDeck &&
        widget.stepIndex != oldWidget.stepIndex &&
        !_reduceMotion) {
      // A Next or Back during the entrance: the stack settles at once.
      _entrance.value = 1;
      _reverse = widget.stepIndex < oldWidget.stepIndex;
      _outgoing = oldWidget.child;
      _peekCountBefore = _peekCountFor(oldWidget);
      _controller.forward(from: 0);
    }
  }

  /// How many cards peek behind the front one, reflecting questions actually
  /// left — so the stack visibly thins out and the last question shows an
  /// empty stack instead of a static prop count. Capped at [_maxPeekCount]
  /// (never invented above the true remaining count) and at 0 (never
  /// negative on the final question). Falls back to the max outside the quiz
  /// (totalSegments == 0) since there's no question count to reflect.
  ///
  /// The remaining count is derived from [progressValue], NOT [stepIndex]:
  /// stepIndex is an opaque card-identity token (OnboardingFlow folds the outer
  /// step and the question index into one large value so each card flips), so
  /// `totalSegments - stepIndex` is meaningless. progressValue is the honest
  /// 1-based position — (questionIndex + 1) / totalSegments — so the current
  /// 0-based question is `round(progressValue * totalSegments) - 1` and the
  /// number of questions still ahead is the total minus the 1-based position.
  int _peekCountFor(OnboardingDeckCard w) {
    if (w.totalSegments <= 0 || w.progressValue <= 0) return _maxPeekCount;
    final position = (w.progressValue * w.totalSegments).round();
    final remaining = w.totalSegments - position;
    return remaining.clamp(0, _maxPeekCount);
  }

  @override
  void dispose() {
    _controller.dispose();
    _entrance.dispose();
    super.dispose();
  }

  Color _accentColor(ColorScheme scheme) {
    switch (widget.accent) {
      case OnboardingDeckAccent.single:
        return scheme.primary;
      case OnboardingDeckAccent.couples:
        return Color.lerp(scheme.primary, scheme.info, 0.45) ?? scheme.primary;
      case OnboardingDeckAccent.neutral:
        return scheme.primary.withValues(alpha: 0.7);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accentColor = _accentColor(colorScheme);
    final reduceMotion = _reduceMotion;

    return Padding(
      padding: EdgeInsets.all(Spacing.lg.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoRowWidget(
            subtitle: widget.subtitle,
            title: widget.title,
            icon: widget.icon,
            iconSize: 40.h,
            avatarRadius: 25.h,
            onTap: () {},
            trailing: widget.trailing,
            subTitleFontSize: widget.subtitleFontSize,
            iconHeroTag: widget.iconHeroTag,
            disableTrailing: widget.trailing == null,
            showAvatar: false,
            showDivider: false,
            showTrailingArrow: false,
          ),
          Gap(Spacing.lg),
          if (widget.progressValue != 0) ...[
            AnimatedSteppedProgressBar(
              totalSegments: widget.totalSegments,
              progressValue: widget.progressValue,
            ),
            Gap(Spacing.lg),
          ],

          // Headroom for the fanned stack to peek above the front card: just
          // enough for the slivers themselves, nothing more. Adding a full
          // Spacing.xl on top pushed the quiz card past the bottom of shorter
          // screens (390x844 overflowed by ~179px). Non-deck steps need no gap
          // at all — the header already separates them.
          // Reserves headroom for the MAX peek stack regardless of how many
          // cards are actually showing right now — the count shrinks as
          // questions run out, but the layout must not jump each time it does.
          if (widget.enableDeck) Gap((_peekSliver * _maxPeekCount).h),
          Expanded(
            child:
                widget.enableDeck
                    ? _buildDeck(colorScheme, accentColor, reduceMotion)
                    : _cardSurface(colorScheme, accentColor, widget.child),
          ),
        ],
      ),
    );
  }

  Widget _buildDeck(
    ColorScheme colorScheme,
    Color accentColor,
    bool reduceMotion,
  ) {
    // Far enough that a falling card fully clears the bottom of the screen no
    // matter where the deck sits vertically.
    final fallDistance = MediaQuery.of(context).size.height;

    return LayoutBuilder(
      builder: (context, constraints) {
        final frontHeight = constraints.maxHeight;
        return AnimatedBuilder(
          animation: Listenable.merge([_controller, _entrance]),
          builder: (context, _) {
            if (_entrance.value < 1) {
              return _entranceStack(
                colorScheme: colorScheme,
                accentColor: accentColor,
                frontHeight: frontHeight,
                fallDistance: fallDistance,
              );
            }
            // t: 0 at rest / start of advance, 1 when settled.
            final t = reduceMotion ? 1.0 : _controller.value;

            final transitioning = _controller.isAnimating && _outgoing != null;
            final children = <Widget>[];
            // Current (settled) count reflects the questions actually left.
            final restCount = _peekCountFor(widget);

            if (!transitioning) {
              // At rest: the full fanned stack, back to front.
              for (int depth = restCount; depth >= 1; depth--) {
                children.add(
                  _positionedPeek(
                    colorScheme: colorScheme,
                    frontHeight: frontHeight,
                    effectiveDepth: depth.toDouble(),
                    slot: depth,
                  ),
                );
              }
              children.add(
                _positionedCard(
                  key: _frontSlotKey,
                  frontHeight: frontHeight,
                  effectiveDepth: 0,
                  child: _cardSurface(colorScheme, accentColor, widget.child),
                ),
              );
            } else if (!_reverse) {
              // FORWARD with a back-to-front RIPPLE: each card starts its shift a
              // beat AFTER the one behind it, so the push visibly travels up the
              // stack and finally launches the front card off the bottom.
              //
              // wavePos 0 = deepest card (moves first), 1 = falling front card
              // (moves last). _staggered() shifts+renormalizes the global t so
              // each card runs its own slice with generous overlap.
              //
              // Loop bound uses the LARGER of before/after so a peek that's
              // disappearing (fewer questions left after this advance) still
              // gets rendered receding into the fade rather than popping out
              // instantly, and one that would newly appear (Back undoing a
              // near-final question) has a slot to arrive into.
              final beforeCount = _peekCountBefore;
              final stackCount = math.max(beforeCount, restCount);
              final frontWave = stackCount + 1; // falling card is last

              // Back cards: depth stackCount+1 .. 2 slide forward (depth->depth-1).
              for (int depth = stackCount + 1; depth >= 2; depth--) {
                // Deeper card => earlier in the wave (smaller wavePos).
                final wavePos = (frontWave - depth) / frontWave;
                final local = _staggered(t, wavePos);
                final fwd = _settleCurve.transform(local);
                children.add(
                  _positionedPeek(
                    colorScheme: colorScheme,
                    frontHeight: frontHeight,
                    effectiveDepth: depth - fwd,
                    slot: depth,
                    // Solid while it is part of the stack; a card that
                    // joins at the back (or leaves it) fades across its move.
                    opacity: _crossFade(
                      depth <= beforeCount,
                      depth - 1 <= restCount,
                      fwd,
                    ),
                  ),
                );
              }

              // Incoming front content (depth 1 -> 0), second-to-last in the wave.
              final incomingLocal = _staggered(t, (frontWave - 1) / frontWave);
              children.add(
                _positionedCard(
                  key: _frontSlotKey,
                  frontHeight: frontHeight,
                  effectiveDepth: 1 - _settleCurve.transform(incomingLocal),
                  child: _cardSurface(colorScheme, accentColor, widget.child),
                ),
              );

              // Falling front card: last in the wave, so it only takes off once
              // the push has rippled all the way forward.
              final fallLocal = _staggered(t, 1.0);
              children.add(
                _flyingFront(
                  colorScheme: colorScheme,
                  accentColor: accentColor,
                  progress: _fallCurve.transform(fallLocal),
                  exiting: true, // falling down off the bottom
                  fallDistance: fallDistance,
                ),
              );
            } else {
              // REVERSE (Back) with a mirrored FRONT-TO-BACK ripple: the rising
              // card arrives first, then the recede + the back-card shifts follow
              // in sequence, so the wave travels front->back (the reverse of the
              // forward push).
              //
              // wavePos 0 = the rising incoming card (moves first);
              // deeper cards get a larger wavePos (move later).
              final beforeCount = _peekCountBefore;
              final stackCount = math.max(beforeCount, restCount);
              final backWave = stackCount + 1;

              // Deepest first for correct paint order, but each samples its own
              // staggered slice. depth d recedes one step: d -> d+1.
              for (int depth = stackCount; depth >= 1; depth--) {
                final wavePos = (depth + 1) / backWave; // deeper => later
                final fwd = _settleCurve.transform(_staggered(t, wavePos));
                children.add(
                  _positionedPeek(
                    colorScheme: colorScheme,
                    frontHeight: frontHeight,
                    effectiveDepth: depth + fwd,
                    slot: depth,
                    opacity: _crossFade(
                      depth <= beforeCount,
                      depth + 1 <= restCount,
                      fwd,
                    ),
                  ),
                );
              }

              // Current front receding into the stack (depth 0 -> 1), second in
              // the wave.
              final recedeLocal = _staggered(t, 1 / backWave);
              children.add(
                _positionedCard(
                  // The receding card carries the OUTGOING content, not the
                  // live front slot — it must reconcile against the forward
                  // branch's falling card (also _outgoing), so it shares the
                  // flying-card identity rather than the front-slot one.
                  key: _flyingCardKey,
                  frontHeight: frontHeight,
                  effectiveDepth: _settleCurve.transform(recedeLocal),
                  // Receding into the stack, never interactive again — same
                  // Hero-collision risk as the forward branch's outgoing
                  // card (see _flyingFront's HeroMode comment).
                  child: HeroMode(
                    enabled: false,
                    child: _cardSurface(colorScheme, accentColor, _outgoing!),
                  ),
                ),
              );

              // Previous content rising up from below into the front slot — first
              // in the wave (wavePos 0).
              final riseLocal = _staggered(t, 0.0);
              children.add(
                _flyingFront(
                  colorScheme: colorScheme,
                  accentColor: accentColor,
                  progress: _settleCurve.transform(riseLocal).clamp(0.0, 1.0),
                  exiting: false, // rising up from below
                  fallDistance: fallDistance,
                ),
              );
            }

            return Stack(clipBehavior: Clip.none, children: children);
          },
        );
      },
    );
  }

  /// The opening rise: each card comes up from below the screen into its
  /// place, deepest first and the question card last (a back-to-front
  /// ripple, as on Next, but upward).
  Widget _entranceStack({
    required ColorScheme colorScheme,
    required Color accentColor,
    required double frontHeight,
    required double fallDistance,
  }) {
    final t = _entrance.value;
    final count = _peekCountFor(widget);
    final waves = count + 1;
    double rise(int depth) {
      // depth `count` (deepest) is wavePos 0; the front (depth 0) is 1.
      final wavePos = waves == 1 ? 1.0 : (count - depth) / count;
      final local = _staggered(t, wavePos);
      return (1 - _settleCurve.transform(local)) * fallDistance;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (int depth = count; depth >= 1; depth--)
          _positionedCard(
            frontHeight: frontHeight,
            effectiveDepth: depth.toDouble(),
            child: _peekSurface(colorScheme, depth),
            dy: rise(depth),
          ),
        _positionedCard(
          key: _frontSlotKey,
          frontHeight: frontHeight,
          effectiveDepth: 0,
          child: _cardSurface(colorScheme, accentColor, widget.child),
          dy: rise(0),
        ),
      ],
    );
  }

  /// Back-to-front ripple. Maps the global animation time [t] to a per-card
  /// local 0->1, delayed by the card's [wavePos] (0 = deepest, moves first;
  /// 1 = front/falling card, moves last). Windows overlap heavily so the push
  /// feels like one continuous wave, not discrete steps.
  double _staggered(double t, double wavePos) {
    // Smaller window => each card occupies less of the timeline => more
    // separation between cards => a stronger, more visible ripple.
    const windowWidth = 0.55;
    final start = wavePos.clamp(0.0, 1.0) * (1.0 - windowWidth);
    return ((t - start) / windowWidth).clamp(0.0, 1.0);
  }

  /// An empty back card positioned at a (fractional) depth: deeper => smaller
  /// and higher. Solid (owner 2026-12-16: the stack reads through each card's
  /// own shadow, not a fade); [opacity] only drops for a card joining or
  /// leaving the back of the stack. [slot] is the card's starting depth, which
  /// fixes its shade for the whole move.
  Widget _positionedPeek({
    required ColorScheme colorScheme,
    required double frontHeight,
    required double effectiveDepth,
    required int slot,
    double opacity = 1,
  }) {
    return _positionedCard(
      frontHeight: frontHeight,
      effectiveDepth: effectiveDepth,
      child: _peekSurface(colorScheme, slot),
      opacity: opacity,
    );
  }

  /// 1 while a back card is visible at both ends of a move, 0 while hidden at
  /// both; a straight fade across [t] when it appears or disappears.
  double _crossFade(bool visibleBefore, bool visibleAfter, double t) {
    final from = visibleBefore ? 1.0 : 0.0;
    final to = visibleAfter ? 1.0 : 0.0;
    return (from + (to - from) * t).clamp(0.0, 1.0);
  }

  /// Positions any card at a (possibly fractional) depth: depth 0 = full front
  /// slot; larger = inset (smaller) and raised (sliver).
  Widget _positionedCard({
    required double frontHeight,
    required double effectiveDepth,
    required Widget child,
    double opacity = 1,
    Key? key,
    double dy = 0,
  }) {
    // Wide enough to cover a card animating past the max peek depth (e.g. a
    // peek fading out because fewer questions remain) without clipping it.
    final d = effectiveDepth.clamp(0.0, (_maxPeekCount + 4).toDouble());
    return Positioned(
      key: key,
      top: -_peekSliver * d,
      left: _peekInset * d,
      right: _peekInset * d,
      height: frontHeight,
      child: Transform.translate(
        offset: Offset(0, dy),
        child: Opacity(opacity: opacity, child: child),
      ),
    );
  }

  /// A full-size card that either falls DOWN off the bottom of the screen
  /// ([exiting] = forward's old card) or rises back UP from below into the front
  /// slot ([exiting] = false, reverse's incoming previous card). No fade, no
  /// scale — it just travels vertically and is clipped by the screen edge.
  /// [progress] runs 0 -> 1; [fallDistance] is far enough to clear the screen.
  Widget _flyingFront({
    required ColorScheme colorScheme,
    required Color accentColor,
    required double progress,
    required bool exiting,
    required double fallDistance,
  }) {
    // Exiting: 0 (in place) -> +fallDistance (down and off the bottom).
    // Arriving: +fallDistance (below) -> 0 (settled into the front slot).
    final dy =
        exiting ? progress * fallDistance : (1 - progress) * fallDistance;
    final body = exiting ? _outgoing! : widget.child;
    // The outgoing card is a decorative snapshot falling off-screen, never
    // interactive again — but its content (the quiz card) can carry live
    // Hero-tagged widgets (see quiz_question_card.dart). If a question's
    // detail-view route was still resolving its own Hero flight when Next/
    // Finish was tapped, this card's Heroes and that flight's Heroes can
    // collide on the same tag while both are mounted, which corrupts layout
    // for the frame ("RenderBox was not laid out"). HeroMode(enabled: false)
    // makes every Hero in this subtree inert, so only the live, interactive
    // card's Heroes ever participate in a flight.
    final surface =
        exiting
            ? HeroMode(
              enabled: false,
              child: _cardSurface(colorScheme, accentColor, body),
            )
            : _cardSurface(colorScheme, accentColor, body);
    // Key by CONTENT identity, so the scroll subtree reconciles across branches
    // by the role it plays rather than by its Stack index: an EXITING card
    // (forward's falling _outgoing) shares the flying-card identity with the
    // reverse branch's receding _outgoing; an ARRIVING card (entrance / reverse
    // rising widget.child) shares the front-slot identity with the resting
    // front card. Without this, the arriving flying card's element would be
    // fused into the resting front card's element on the frame the animation
    // ends — reusing its SingleChildScrollView render object before it relays
    // out ("RenderBox was not laid out").
    return Positioned.fill(
      key: exiting ? _flyingCardKey : _frontSlotKey,
      child: Transform.translate(offset: Offset(0, dy), child: surface),
    );
  }

  /// Shadow each card casts UP onto the strip of the card behind it — the only
  /// part of that card you can see, so this is what makes the stack read.
  static final _castShadow = BoxShadow(
    color: Colors.black.withValues(alpha: 0.10),
    blurRadius: 10,
    offset: const Offset(0, -3),
  );

  /// A back-of-stack card: rounded surface only, no content. Solid, a shade
  /// greyer per step back, casting its own shadow onto the card behind.
  Widget _peekSurface(ColorScheme colorScheme, int depth) {
    final shade = (0.22 * depth).clamp(0.0, 1.0);
    return DecoratedBox(
      key: ValueKey<String>('deck-peek-$depth'),
      decoration: BoxDecoration(
        color: Color.lerp(
          colorScheme.surface,
          colorScheme.surfaceContainerHighest,
          shade,
        ),
        borderRadius: BorderRadius.circular(BorderRadiusTokens.lg.r),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.10)),
        boxShadow: [_castShadow],
      ),
    );
  }

  /// The card surface that holds content. The CardInkWell chrome (border,
  /// shadow, ink response) is only used for the quiz stack — non-deck steps
  /// (name, mode choice, anchors, etc.) render their content plainly, with no
  /// card wrapper, since they were never meant to look like part of the stack.
  Widget _cardSurface(ColorScheme colorScheme, Color accentColor, Widget body) {
    final scrollable = LayoutBuilder(
      builder:
          (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: body,
            ),
          ),
    );

    if (!widget.enableDeck) {
      return scrollable;
    }

    // Inner padding is deliberately smaller than the frame's outer padding —
    // stacking two full-size paddings squeezed the content area enough to
    // overflow steps that rely on a Spacer.
    // Default raised-card elevation (card elevation rule): the xl shadow
    // pooled into a heavy dark band under the card. No margin: the card fills
    // its slot, so the back cards (12 px higher per step) stay hidden behind
    // its bottom edge. The DecoratedBox adds the shadow cast onto the first
    // back card.
    return DecoratedBox(
      key: const ValueKey('deck-front-shadow'),
      decoration: BoxDecoration(
        borderRadius: BorderRadiusTokens.lgAll,
        boxShadow: [_castShadow],
      ),
      child: CardInkWell(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Spacing.md.w),
        // Step content pins its action button to the bottom with a Spacer, which
        // needs a bounded height — but the content can exceed the card on
        // shorter screens. A scroll view whose child is forced to at least the
        // card height gives both: Spacer still works (the child is given a
        // tight-enough box), and anything taller scrolls instead of overflowing.
        child: scrollable,
      ),
      ),
    );
  }
}
