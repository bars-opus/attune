import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_crumple.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_envelope.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_paper.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The two sealed envelopes of a Truth or Dare turn, and the one chosen
/// coming forward and opening to its paper (the envelope game,
/// 2026-12-13). The player's screen and the watcher's draw the same scene.
///
/// The turn screen hands it what it knows: [picked] once an envelope is
/// chosen (the player's tap, or the round row reaching the watcher),
/// [paper] once the question is in, [failed] when the player's save did
/// not go through. The scene animates the changes it sees while it is on
/// screen; anything it is built with already (a late arrival, the game
/// opened again) is drawn where it ends, with no replay. [animate] false
/// draws every change where it ends.
///
/// [arrive] brings the two envelopes in from the sides when the scene
/// opens on a turn not yet chosen (owner 2026-12-13: after the last
/// round's paper is thrown out, the envelopes come). They can be picked
/// on the way in.
///
/// The tap is instant: the envelope starts forward on the tap, and holds
/// sealed with a small wobble until [paper] arrives.
///
/// The opening (owner 2026-12-13): the seal cracks and the flap lifts;
/// the paper slides up out of the envelope, folded in three, its blank
/// outside showing; the envelope drops away; the paper comes to the
/// middle and unfolds, the top third up and then the bottom third down,
/// to the writing inside. Each of the three is heard: the seal, the
/// slide, the unfolding.
class TruthOrDareEnvelopeScene extends ConsumerStatefulWidget {
  const TruthOrDareEnvelopeScene({
    super.key,
    required this.picked,
    required this.paper,
    this.animate = true,
    this.failed = false,
    this.arrive = false,
    this.onPick,
    this.onLook,
    this.onOpened,
  });

  /// The chosen envelope; null while choosing.
  final TruthOrDareKind? picked;

  /// What the paper shows; null until the question is in.
  final Widget? paper;

  /// False: every change is drawn where it ends.
  final bool animate;

  /// The save failed: the envelope settles back beside the other.
  final bool failed;

  /// The envelopes come in from the sides as the scene opens; only when
  /// it opens with none chosen.
  final bool arrive;

  /// The player's pick; null for the watcher, whose envelopes are not
  /// buttons.
  final ValueChanged<TruthOrDareKind>? onPick;

  /// A tap on an envelope that is not a button (the watcher's): the screen
  /// says whose turn it is, so the tap is not met with nothing. Not a
  /// semantics action: a screen reader already hears that the partner is
  /// choosing.
  final VoidCallback? onLook;

  /// The paper has come out and lies open: what goes with it (the line
  /// under it, its buttons) can come now. Not called for a scene built on
  /// a paper already open.
  final VoidCallback? onOpened;

  @override
  ConsumerState<TruthOrDareEnvelopeScene> createState() =>
      _TruthOrDareEnvelopeSceneState();
}

class _TruthOrDareEnvelopeSceneState
    extends ConsumerState<TruthOrDareEnvelopeScene>
    with TickerProviderStateMixin {
  /// Idle drift, and the sealed wobble while the question is fetched.
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  /// The other envelope off, the chosen one to the centre and larger.
  late final AnimationController _fly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  /// Seal, flap, paper out, envelope away, paper to the middle, paper
  /// unfolds. Under Reduce Motion a 200 ms cross-fade to the paper.
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: _openDuration,
  );

  static const Duration _openDuration = Duration(milliseconds: 2600);
  static const Duration _reducedOpen = Duration(milliseconds: 200);

  // Where each step sits on _open (2600 ms), each begun before the last
  // has ended so that something is always moving: the seal cracks 0-160;
  // the flap turns up, slowly, 100-730; the folded paper rises out of the
  // pocket 620-1300; the envelope drops away 1000-1510, fading from 1220;
  // the paper comes to the middle and to its full size 1250-1770; its top
  // third opens 1660-2160, its bottom third 2050-2600.
  static const Interval _seal = Interval(0, 0.06);
  static const Interval _flap = Interval(
    0.04,
    0.28,
    curve: Curves.easeInOutCubic,
  );
  static const Interval _paperUp = Interval(
    0.24,
    0.5,
    curve: Curves.easeInOutCubic,
  );
  static const Interval _away = Interval(0.385, 0.58, curve: Curves.easeInCubic);
  static const Interval _fade = Interval(0.47, 0.58);
  static const Interval _settle = Interval(
    0.48,
    0.68,
    curve: Curves.easeInOutCubic,
  );
  static const Interval _topOpens = Interval(
    0.64,
    0.83,
    curve: Curves.easeInOutCubic,
  );
  static const Interval _bottomOpens = Interval(
    0.79,
    1,
    curve: Curves.easeOutCubic,
  );

  /// How much larger the chosen envelope is drawn, come forward.
  static const double _forward = 0.35;

  /// The envelope drawn as chosen: the tap's, kept while it flies back.
  TruthOrDareKind? _shown;

  /// A tap went out; a second sends nothing until the turn starts over.
  bool _tapped = false;

  /// The opening was heard for this pick.
  bool _revealed = false;

  /// The opening is playing, and how many of its later sounds (the slide,
  /// the unfolding) have been heard.
  bool _cueing = false;
  int _cues = 0;

  bool _reduce = false;

  /// The arrival is waiting on a paper being balled up.
  bool _arriveHeld = false;

  /// The two envelopes coming in from the sides; at rest (1) unless the
  /// scene was asked to [TruthOrDareEnvelopeScene.arrive].
  late final AnimationController _arrive = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );

  /// How hard a sealed envelope shakes while its paper is on the way: up
  /// from nothing once it has come forward, and back to nothing as it
  /// opens, so the shake never starts or stops mid-swing.
  late final AnimationController _wait = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 220),
  );

  @override
  void initState() {
    super.initState();
    for (final controller in [_drift, _fly, _open, _arrive, _wait]) {
      controller.addListener(_redraw);
    }
    _fly.addStatusListener((_) => _syncWait());
    if (widget.arrive && widget.animate && _chosenFromWidget == null) {
      _arrive.value = 0;
    }
    _open.addListener(_cue);
    if (_chosenFromWidget case final picked?) {
      _shown = picked;
      _fly.value = 1;
      if (widget.paper != null) _open.value = 1;
    }
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  /// The slide and the unfolding, each heard as its step begins.
  void _cue() {
    if (!_cueing) return;
    final feedback = ref.read(gameFeedbackProvider);
    if (_cues < 1 && _open.value >= _paperUp.begin) {
      _cues = 1;
      feedback.fire(GameEvent.paperOut);
    }
    if (_cues < 2 && _open.value >= _topOpens.begin) {
      _cues = 2;
      feedback.fire(GameEvent.unfold);
    }
  }

  TruthOrDareKind? get _chosenFromWidget =>
      widget.failed ? null : widget.picked;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = MediaQuery.disableAnimationsOf(context);
    _open.duration = _reduce ? _reducedOpen : _openDuration;
    if (_arrive.value < 1 && !_arrive.isAnimating) {
      if (_reduce) {
        _arrive.value = 1;
      } else if (!_arriveHeld) {
        final inHand = TruthOrDareCrumple.inHand;
        if (inHand == null) {
          _arrive.forward();
        } else {
          // The last round's paper is still being balled up: they come
          // in as it is thrown.
          _arriveHeld = true;
          inHand.whenComplete(() {
            if (!mounted) return;
            _arriveHeld = false;
            if (_reduce) {
              _arrive.value = 1;
            } else {
              _arrive.forward();
            }
          });
        }
      }
    }
    _syncDrift();
    _syncWait();
  }

  /// The shake is for an envelope come forward and still sealed.
  void _syncWait() {
    final waiting =
        !_reduce &&
        widget.paper == null &&
        _fly.value >= 1 &&
        (_chosenFromWidget != null || _tapped);
    if (waiting) {
      if (_wait.value < 1 && _wait.status != AnimationStatus.forward) {
        _wait.forward();
      }
    } else if (_wait.value > 0 && _wait.status != AnimationStatus.reverse) {
      _reduce ? _wait.value = 0 : _wait.reverse();
    }
  }

  /// The sealed envelope's turn off level, this frame.
  double get _shake =>
      _wait.value == 0
          ? 0
          : Curves.easeInOut.transform(_wait.value) *
              math.sin(_drift.value * 2 * math.pi * 4) *
              0.025;

  void _syncDrift() {
    final still = _reduce || _open.value >= 1;
    if (still) {
      if (_drift.isAnimating) _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void didUpdateWidget(TruthOrDareEnvelopeScene old) {
    super.didUpdateWidget(old);
    final chosen = _chosenFromWidget;
    final was = old.failed ? null : old.picked;
    final jump = !widget.animate;

    // A save that fails at once lands its pick and its failure in one
    // rebuild: the tap still flew the envelope, so failing settles it too.
    final failedNow = widget.failed && !old.failed;
    if (chosen == null && (was != null || failedNow)) {
      // Failed, or the turn started over: back beside the other.
      _tapped = false;
      _revealed = false;
      _open.value = 0;
      if (jump || _reduce) {
        _fly.value = 0;
        _shown = null;
      } else {
        _fly.reverse();
      }
    } else if (chosen != null && (was != chosen || _shown != chosen)) {
      _startFlight(chosen, jump: jump);
    }

    if (chosen != null &&
        widget.paper != null &&
        (old.paper == null || was != chosen)) {
      _startOpening(jump: jump);
    }
    _syncDrift();
    _syncWait();
  }

  void _startFlight(TruthOrDareKind kind, {required bool jump}) {
    final already = _shown == kind && (_fly.isAnimating || _fly.value > 0);
    _shown = kind;
    _revealed = false;
    _open.value = 0;
    if (jump || _reduce) {
      _fly.value = 1;
    } else if (!already) {
      _fly.forward(from: 0);
    }
  }

  Future<void> _startOpening({required bool jump}) async {
    if (jump) {
      _fly.value = 1;
      _open.value = 1;
      _syncDrift();
      // Asked for in a build: told after it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onOpened?.call();
      });
      return;
    }
    if (_fly.isAnimating) {
      try {
        await _fly.forward().orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (!mounted || _chosenFromWidget == null || widget.paper == null) return;
    if (!_revealed) {
      _revealed = true;
      // Under Reduce Motion nothing cracks or slides: only the paper.
      ref
          .read(gameFeedbackProvider)
          .fire(_reduce ? GameEvent.unfold : GameEvent.unseal);
      _cues = 0;
      _cueing = !_reduce;
    }
    try {
      await _open.forward(from: 0).orCancel;
    } on TickerCanceled {
      _cueing = false;
      return;
    }
    _cueing = false;
    if (!mounted) return;
    _syncDrift();
    widget.onOpened?.call();
  }

  void _pick(TruthOrDareKind kind) {
    final onPick = widget.onPick;
    if (onPick == null || _tapped || _chosenFromWidget != null) return;
    _tapped = true;
    _startFlight(kind, jump: !widget.animate);
    onPick(kind);
  }

  @override
  void dispose() {
    _drift.dispose();
    _wait.dispose();
    _arrive.dispose();
    _fly.dispose();
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chosen =
        _chosenFromWidget ?? ((_tapped || _fly.value > 0) ? _shown : null);
    final paper = widget.paper;
    final revealed =
        chosen != null && _chosenFromWidget != null && paper != null;

    // Under Reduce Motion the envelope cross-fades to the paper (no
    // movement), and the height changes at once.
    if (_reduce) {
      final showPaper = revealed && _open.value > 0;
      final child =
          showPaper
              ? _paper(paper)
              : LayoutBuilder(
                builder: (context, box) => _stage(box.maxWidth, chosen),
              );
      if (!showPaper || _open.value >= 1) return child;
      final fade = Curves.easeOutCubic.transform(_open.value);
      return Stack(
        alignment: Alignment.topCenter,
        children: [
          ExcludeSemantics(
            child: IgnorePointer(
              child: Opacity(
                opacity: 1 - fade,
                child: LayoutBuilder(
                  builder: (context, box) => _stage(box.maxWidth, chosen),
                ),
              ),
            ),
          ),
          child,
        ],
      );
    }

    final Widget child;
    if (revealed && _open.value >= 1) {
      child = KeyedSubtree(key: const Key('tod-paper'), child: paper);
    } else if (revealed && _open.value > 0) {
      child = _opening(paper, chosen);
    } else {
      child = LayoutBuilder(
        builder: (context, box) => _stage(box.maxWidth, chosen),
      );
    }
    // The opening sets its own height, frame by frame; this is for a turn
    // that starts over. Unclipped: an open flap stands over the scene.
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      child: child,
    );
  }

  /// The paper under Reduce Motion: faded in, in its place.
  Widget _paper(Widget paper) {
    return KeyedSubtree(
      key: const Key('tod-paper'),
      child: Opacity(
        opacity: Curves.easeOutCubic.transform(_open.value),
        child: paper,
      ),
    );
  }

  /// The whole opening, one picture from the seal cracking to the paper
  /// lying open: the envelope come forward, its folded paper in the
  /// pocket between its back and its front, rising out of it, coming to
  /// its place and unfolding.
  ///
  /// The paper takes its place unseen from the start, so its size is
  /// known; the scene is the stage's height until the paper is out, and
  /// grows to the paper's as the paper comes to its place. Nothing is
  /// read out until it lies open, and nothing written on: the copies are
  /// drawn still, so an answer has one field, on the open paper.
  Widget _opening(Widget paper, TruthOrDareKind kind) {
    return LayoutBuilder(
      builder: (context, box) {
        final stage = _geometry(box.maxWidth);
        return _Grow(
          from: stage.height,
          t: _settle.transform(_open.value),
          child: KeyedSubtree(
            key: const Key('tod-paper'),
            child: TruthOrDarePaperStill(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Visibility(
                    visible: false,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: paper,
                  ),
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder:
                          (context, inner) =>
                              _unsealing(paper, kind, stage, inner.biggest),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// The envelope and its paper, in a box the [size] of the open paper
  /// whose top is the scene's.
  Widget _unsealing(
    Widget paper,
    TruthOrDareKind kind,
    ({
      double envelopeWidth,
      double envelopeHeight,
      double height,
      double baseTop,
      double forwardTop,
    })
    stage,
    Size size,
  ) {
    final v = _open.value;
    final third = size.height / 3;
    final up = _paperUp.transform(v);
    final settle = _settle.transform(v);
    final away = _away.transform(v);
    final fade = _fade.transform(v);

    // The envelope as the flight left it: at the centre, come forward.
    const forward = 1 + _forward;
    final width = stage.envelopeWidth * forward;
    final height = stage.envelopeHeight * forward;
    final mouth = stage.forwardTop + stage.envelopeHeight / 2 - height / 2;

    // The folded paper is its own shape all the way, small enough for the
    // pocket: low in it at first, its top edge showing in the mouth; then
    // up until only its foot is in the mouth; then to the middle of its
    // own place, at its full size.
    final small = math.min(
      1.0,
      math.min(width * 0.84 / size.width, height * 0.62 / third),
    );
    final folded = third * small;
    final inside = math.min(
      mouth + height * 0.6,
      mouth + height * 0.94 - folded / 2,
    );
    final out = mouth + height * 0.06 - folded / 2;
    final rest = size.height / 2;
    final risen = inside + (out - inside) * up;
    final centre = risen + (rest - risen) * settle;
    final scale = small + (1 - small) * settle;

    // The envelope lets go: down and back a little, then gone. It fades
    // as one thing, and only once the paper is out of it.
    final gone = away >= 1;
    final fading = v >= _fade.begin;
    Widget placed(Widget envelope) => Positioned(
      left: size.width / 2 - stage.envelopeWidth / 2,
      top: stage.forwardTop + stage.envelopeHeight * 0.75 * away,
      width: stage.envelopeWidth,
      child: Opacity(
        opacity: 1 - fade,
        child: Transform.rotate(
          angle: _shake,
          child: Transform.scale(
            scale: forward * (1 - 0.12 * away),
            child: envelope,
          ),
        ),
      ),
    );
    final flapOpen = _flap.transform(v);
    final sealCrack = _seal.transform(v);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (!gone)
          KeyedSubtree(
            key: const ValueKey('back'),
            child: placed(
              _envelope(
                kind,
                interactive: false,
                flapOpen: flapOpen,
                sealCrack: sealCrack,
                part:
                    fading
                        ? TruthOrDareEnvelopePart.whole
                        : TruthOrDareEnvelopePart.back,
              ),
            ),
          ),
        Positioned.fill(
          key: const ValueKey('paper'),
          child: ExcludeSemantics(
            child: Transform(
              alignment: Alignment.center,
              transform:
                  Matrix4.translationValues(0, centre - rest, 0) *
                  Matrix4.diagonal3Values(scale, scale, 1),
              // Folded, it is one picture moved about: painted once.
              child: RepaintBoundary(child: _folds(paper, size)),
            ),
          ),
        ),
        if (!gone && !fading)
          KeyedSubtree(
            key: const ValueKey('front'),
            child: placed(
              IgnorePointer(
                child: ExcludeSemantics(
                  child: TruthOrDareEnvelope(
                    key: const Key('tod-envelope-front'),
                    kind: kind,
                    flapOpen: flapOpen,
                    sealCrack: sealCrack,
                    part: TruthOrDareEnvelopePart.front,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// The paper folded in three and opening: the middle third lies still;
  /// the bottom third is folded up over it, and the top third down over
  /// both, so the outside of the top third is what came out of the
  /// envelope. The top opens first.
  Widget _folds(Widget paper, Size size) {
    final third = size.height / 3;
    final top = _topOpens.transform(_open.value);
    final bottom = _bottomOpens.transform(_open.value);

    Widget fold({required Key key, required int band, required double open}) {
      final angle = (1 - open) * math.pi;
      final hinge = band == 0 ? third : third * 2;
      final area = Rect.fromLTWH(0, band * third, size.width, third);
      return Positioned.fill(
        child: Transform(
          key: key,
          origin: Offset(size.width / 2, hinge),
          // Towards the eye as it swings: the top third turns one way
          // about its hinge, the bottom third the other.
          transform:
              Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateX(band == 0 ? angle : -angle),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Past upright the blank outside faces the eye.
              if (angle > math.pi / 2)
                Positioned.fromRect(
                  rect: area,
                  child: const TruthOrDarePaperBack(),
                )
              else
                ClipRect(clipper: _BandClipper(band), child: paper),
              // A third on its way over is out of the light.
              Positioned.fromRect(
                rect: area,
                child: ColoredBox(
                  color: Color.fromRGBO(0, 0, 0, 0.16 * math.sin(angle)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        ClipRect(clipper: const _BandClipper(1), child: paper),
        // Where the folded paper is: its middle third.
        Positioned.fromRect(
          rect: Rect.fromLTWH(0, third, size.width, third),
          child: const SizedBox.expand(key: Key('tod-packet')),
        ),
        fold(key: const Key('tod-paper-fold-bottom'), band: 2, open: bottom),
        fold(key: const Key('tod-paper-fold-top'), band: 0, open: top),
      ],
    );
  }

  /// The stage's measures for a scene [width] wide.
  ({
    double envelopeWidth,
    double envelopeHeight,
    double height,
    double baseTop,
    double forwardTop,
  })
  _geometry(double width) {
    const gap = 24.0;
    final envelopeWidth = math.min((width - gap) / 2, 170.0);
    final envelopeHeight = envelopeWidth / truthOrDareEnvelopeAspect;
    final height = envelopeHeight * 2.2;
    final baseTop = (height - envelopeHeight) / 2 + envelopeHeight * 0.25;
    return (
      envelopeWidth: envelopeWidth,
      envelopeHeight: envelopeHeight,
      height: height,
      baseTop: baseTop,
      // Come forward it is also a little lower, so that its flap, open,
      // stands inside the scene and not over what is above it.
      forwardTop: baseTop + envelopeHeight * 0.2,
    );
  }

  Widget _stage(double width, TruthOrDareKind? chosen) {
    const gap = 24.0;
    final stage = _geometry(width);
    final envelopeWidth = stage.envelopeWidth;
    final height = stage.height;
    final centre = width / 2;
    final baseTop = stage.baseTop;

    final fly = Curves.easeOutCubic.transform(_fly.value);
    final otherOff = const Interval(0, 0.625).transform(_fly.value);
    final drift = _drift.value * 2 * math.pi;
    final choosing = chosen == null;

    final children = <Widget>[];
    Widget? chosenEnvelope;

    for (final kind in TruthOrDareKind.values) {
      final side = kind == TruthOrDareKind.truth ? -1.0 : 1.0;
      final homeLeft =
          centre + side * (envelopeWidth / 2 + gap / 2) - envelopeWidth / 2;
      final isChosen = kind == chosen;

      if (!choosing && !isChosen) {
        // The other envelope slides off and fades; under Reduce Motion it
        // is simply gone.
        if (_reduce || otherOff >= 1) continue;
        children.add(
          Positioned(
            left: homeLeft + side * envelopeWidth * 0.6 * otherOff,
            top: baseTop,
            width: envelopeWidth,
            child: Opacity(
              opacity: 1 - otherOff,
              child: _envelope(kind, interactive: false),
            ),
          ),
        );
        continue;
      }

      if (choosing) {
        final bob =
            _reduce ? 0.0 : math.sin(drift + (side < 0 ? 0 : math.pi)) * 4;
        final envelope = _envelope(
          kind,
          interactive: widget.onPick != null && !_tapped && _fly.value == 0,
        );
        // Coming in from its own side, the truth a step ahead of the
        // dare, turning level as it lands.
        final arrived =
            _arrive.value >= 1
                ? 1.0
                : Interval(
                  side < 0 ? 0 : 0.2,
                  side < 0 ? 0.8 : 1,
                  curve: Curves.easeOutCubic,
                ).transform(_arrive.value);
        children.add(
          Positioned(
            left: homeLeft + side * width * 0.55 * (1 - arrived),
            top: baseTop + bob,
            width: envelopeWidth,
            child:
                arrived >= 1
                    ? envelope
                    : Opacity(
                      opacity: arrived,
                      child: Transform.rotate(
                        angle: side * 0.2 * (1 - arrived),
                        child: envelope,
                      ),
                    ),
          ),
        );
        continue;
      }

      // The chosen one: forward to the centre and larger, sealed until
      // its paper is in (the opening is a picture of its own).
      final t = _reduce ? 0.0 : fly;
      final left = homeLeft + (centre - envelopeWidth / 2 - homeLeft) * t;
      chosenEnvelope = Positioned(
        left: left,
        top: baseTop + (stage.forwardTop - baseTop) * t,
        width: envelopeWidth,
        child: Transform.rotate(
          angle: _shake,
          child: Transform.scale(
            scale: 1 + _forward * t,
            child: _envelope(kind, interactive: false),
          ),
        ),
      );
    }

    // Over the other one, on its way off.
    if (chosenEnvelope != null) children.add(chosenEnvelope);

    return SizedBox(
      width: width,
      height: height,
      child: Stack(clipBehavior: Clip.none, children: children),
    );
  }

  Widget _envelope(
    TruthOrDareKind kind, {
    required bool interactive,
    double flapOpen = 0,
    double sealCrack = 0,
    TruthOrDareEnvelopePart part = TruthOrDareEnvelopePart.whole,
  }) {
    final truth = kind == TruthOrDareKind.truth;
    final l = AppLocalizations.of(context)!;
    return KeyedSubtree(
      key: Key('tod-envelope-${kind.wire}'),
      child: Semantics(
        container: true,
        button: interactive,
        label: truth ? l.games_truthOrDare_kindTruth : l.games_truthOrDare_kindDare,
        hint:
            interactive
                ? (truth
                    ? l.games_truthOrDare_opensTruth
                    : l.games_truthOrDare_opensDare)
                : null,
        onTap: interactive ? () => _pick(kind) : null,
        child: GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTap: interactive ? () => _pick(kind) : widget.onLook,
          child: TruthOrDareEnvelope(
            kind: kind,
            flapOpen: flapOpen,
            sealCrack: sealCrack,
            part: part,
          ),
        ),
      ),
    );
  }
}

/// A box between [from] and its child's height: [t] 0 is [from] tall, 1 the
/// child's own height. The child keeps its size, from the top, and is not
/// clipped.
class _Grow extends SingleChildRenderObjectWidget {
  const _Grow({required this.from, required this.t, required Widget super.child});

  final double from;
  final double t;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGrow(from, t);

  @override
  void updateRenderObject(BuildContext context, _RenderGrow renderObject) {
    renderObject
      ..from = from
      ..t = t;
  }
}

class _RenderGrow extends RenderProxyBox {
  _RenderGrow(this._from, this._t);

  double _from;
  set from(double value) {
    if (value == _from) return;
    _from = value;
    markNeedsLayout();
  }

  double _t;
  set t(double value) {
    if (value == _t) return;
    _t = value;
    markNeedsLayout();
  }

  Size _sized(BoxConstraints constraints, Size child) => constraints.constrain(
    Size(child.width, _from + (child.height - _from) * _t),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sized(
    constraints,
    child!.getDryLayout(constraints.copyWith(minHeight: 0)),
  );

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.copyWith(minHeight: 0), parentUsesSize: true);
    size = _sized(constraints, child.size);
  }
}

/// One third of the paper, top (0) to bottom (2), with room at its outer
/// edges for the paper's shadow.
class _BandClipper extends CustomClipper<Rect> {
  const _BandClipper(this.band);

  final int band;

  @override
  Rect getClip(Size size) {
    const spill = 24.0;
    final third = size.height / 3;
    return Rect.fromLTRB(
      -spill,
      band == 0 ? -spill : band * third,
      size.width + spill,
      band == 2 ? size.height + spill : (band + 1) * third,
    );
  }

  @override
  bool shouldReclip(_BandClipper old) => old.band != band;
}
