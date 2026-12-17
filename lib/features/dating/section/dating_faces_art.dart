import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui show Gradient, Image, Picture, PictureRecorder;
import 'dart:ui' show PointMode, lerpDouble;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;

/// The picture over "Ready to meet someone?" (owner 2026-12-15): three
/// overlapping circles in a row, the middle one larger and in front, and
/// in each a drawn head: only the head, no neck or shoulders (owner
/// 2026-12-16), like Apple's. Our own drawings, shaded to look round
/// (owner 2026-12-16), made in code: no asset, no font, and never a photo
/// of anyone.
///
/// Four people take turns in the three circles (owner 2026-12-16): two
/// women and two men. It opens on a man in the middle, and after a few
/// seconds every circle changes its face, to a woman in the middle; then
/// back, and so on (see [DatingFacesArrangement]).
///
/// It arrives once: the side circles slide out from behind the middle one,
/// which settles to its size. That plays again only when the widget is
/// mounted again, never on a rebuild.
///
/// The faces change only while somebody can see them: not behind another
/// page, not in a tab that is not showing, not scrolled out of view and
/// not while the app is in the background. Between changes nothing runs
/// but one timer, so a still picture costs no frames. After [maxChanges]
/// changes it rests on the first faces until the page is shown again:
/// a picture beside text should not move for ever (WCAG 2.2.2).
///
/// Under Reduce Motion it is simply there: the first faces, still.
///
/// Decorative: nothing for a screen reader, and it takes no taps. The same
/// picture right to left (faces are not mirrored).
class DatingFacesArt extends StatefulWidget {
  const DatingFacesArt({super.key});

  /// Its height on a phone and on iPad; narrower than its shape allows, it
  /// shrinks to the width and keeps its proportions.
  // Smaller (owner 2026-12-17): was 124, and 148 before that.
  static const double maxHeight = 104;

  /// The whole entrance (Material's long4, the app's ceiling for one calm
  /// celebration).
  static const Duration entrance = Durations.long4; // 600 ms

  /// How long the faces stay before they change.
  static const Duration hold = Duration(milliseconds: 4500);

  /// One change of all three faces, from the first head ducking to the
  /// last one settled (Material's extralong4, its longest: three heads go
  /// and three come, one circle after another, none of them moving for
  /// longer than 500 ms).
  static const Duration change = Durations.extralong4; // 1000 ms

  /// How many changes one showing of the page gets: three times there and
  /// back, about half a minute, and it ends on the first faces.
  static const int maxChanges = 6;

  @override
  State<DatingFacesArt> createState() => _DatingFacesArtState();
}

class _DatingFacesArtState extends State<DatingFacesArt>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: DatingFacesArt.entrance,
  )..addStatusListener(_onRest);

  /// 0 is the first arrangement and 1 the second; forward and reverse are
  /// the two changes between them.
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: DatingFacesArt.change,
    reverseDuration: DatingFacesArt.change,
  )..addStatusListener(_onRest);

  final DatingFacesHeads _heads = DatingFacesHeads();

  /// Runs while the faces rest; when it ends they change.
  Timer? _hold;

  /// The changes made since the page was last shown.
  int _changes = 0;

  bool _started = false;
  bool _still = false;
  bool _showing = true;
  bool _awake = true;

  /// Scrolled out of view when a change was due: nothing runs until it is
  /// scrolled back.
  bool _unseen = false;

  ValueListenable<bool>? _tickerMode;
  ScrollPosition? _scroll;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _awake = state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = reduceMotionOf(context);
    _listenForShowing();
    final scroll = Scrollable.maybeOf(context)?.position;
    if (!identical(scroll, _scroll)) {
      _scroll?.removeListener(_onScroll);
      _scroll = scroll?..addListener(_onScroll);
    }
    // Decided once, when the context (and so MediaQuery) is there.
    if (!_started) {
      _started = true;
      if (_still) {
        _play.value = 1;
      } else {
        _play.forward();
      }
    }
    _sync();
  }

  @override
  void activate() {
    super.activate();
    _listenForShowing();
    _sync();
  }

  /// Whether tickers run here: they do not behind another page or in a
  /// tab that is not showing.
  void _listenForShowing() {
    final mode = TickerMode.getNotifier(context);
    if (!identical(mode, _tickerMode)) {
      _tickerMode?.removeListener(_onShowing);
      _tickerMode = mode..addListener(_onShowing);
    }
    _setShowing(mode.value);
  }

  void _onShowing() {
    _setShowing(_tickerMode!.value);
    _sync();
  }

  void _setShowing(bool showing) {
    if (showing && !_showing) {
      // Shown again: it may change its faces again.
      _changes = 0;
      _unseen = false;
    }
    _showing = showing;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final awake = state == AppLifecycleState.resumed;
    if (awake && !_awake) _unseen = false;
    _awake = awake;
    if (!awake && state != AppLifecycleState.inactive && _turn.isAnimating) {
      // Out of sight in the middle of a change: finish it at once. The
      // kept images go with the graphics context on some phones.
      _turn.value = _turn.status == AnimationStatus.reverse ? 0 : 1;
    }
    _sync();
  }

  void _onRest(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      _sync();
    }
  }

  void _onScroll() {
    if (!_unseen || !_seen()) return;
    _unseen = false;
    _sync();
  }

  /// Starts or stops the wait for the next change, whatever has just
  /// happened.
  void _sync() {
    if (!mounted) return;
    if (_still) {
      // Reduce Motion: the first faces, still.
      _hold?.cancel();
      _hold = null;
      if (_turn.value != 0) _turn.value = 0;
      if (_started && _play.value != 1) _play.value = 1;
      _heads.release();
      return;
    }
    final resting =
        !_play.isAnimating && _play.value == 1 && !_turn.isAnimating;
    // The last change always leads back to the first faces.
    final more = _changes < DatingFacesArt.maxChanges || _turn.value != 0;
    if (!_showing || !_awake || !more || _unseen) {
      _hold?.cancel();
      _hold = null;
      // Nothing more will move for now: the images go. Out of sight they
      // go even in the middle of a change (it makes them again if it is
      // seen to finish).
      if (resting || !_showing || !_awake) _heads.release();
      return;
    }
    if (resting) _hold ??= Timer(DatingFacesArt.hold, _onHeld);
  }

  void _onHeld() {
    _hold = null;
    if (!mounted) return;
    if (!_seen()) {
      if (_scroll != null) {
        _unseen = true;
        _heads.release();
      } else {
        // Nothing to scroll it back with: look again later.
        _hold = Timer(DatingFacesArt.hold, _onHeld);
      }
      return;
    }
    _changes++;
    if (_turn.value == 0) {
      _turn.forward();
    } else {
      _turn.reverse();
    }
  }

  /// Whether at least half of the picture is on the screen and inside the
  /// list it scrolls in.
  bool _seen() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    final mine = box.localToGlobal(Offset.zero) & box.size;
    var window = Rect.largest;
    final view = View.maybeOf(context);
    if (view != null) {
      window = Offset.zero & (view.physicalSize / view.devicePixelRatio);
    }
    final RenderObject? port = RenderAbstractViewport.maybeOf(box);
    if (port is RenderBox && port.hasSize) {
      window = window.intersect(port.localToGlobal(Offset.zero) & port.size);
    }
    final shown = mine.intersect(window);
    return shown.width > 0 && shown.height >= mine.height / 2;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tickerMode?.removeListener(_onShowing);
    _scroll?.removeListener(_onScroll);
    _hold?.cancel();
    _play.dispose();
    _turn.dispose();
    _heads.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const design = DatingFacesPainter.design;
    final ratio = design.width / design.height;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: DatingFacesArt.maxHeight,
              maxWidth: DatingFacesArt.maxHeight * ratio,
            ),
            child: AspectRatio(
              aspectRatio: ratio,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: DatingFacesPainter(
                    progress: _play,
                    turn: _turn,
                    palette: DatingFacesPalette.of(
                      Theme.of(context).brightness,
                    ),
                    heads: _heads,
                    pixelRatio: MediaQuery.devicePixelRatioOf(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The four people (owner 2026-12-16): two women and two men.
enum DatingFace {
  /// A woman with grey curls and round glasses.
  elder(woman: true),

  /// A man with a low cut and a short beard.
  bearded(woman: false),

  /// A woman in a teal head wrap.
  wrapped(woman: true),

  /// A man with fair skin and brown hair swept up and across.
  swept(woman: false);

  const DatingFace({required this.woman});

  final bool woman;
}

/// Who is in which circle. The two take turns (owner 2026-12-16): a man in
/// the middle, then a woman in the middle, and no circle keeps its face
/// from one to the other.
///
/// Owner 2026-12-16: only the man with the beard and the woman with white
/// curls are ever in the middle. First the woman in the wrap on the left,
/// he in the middle and she with the curls on the right; then he moves to
/// the left, she to the middle and the fair man comes in on the right. At
/// the sides her white curls and his fair skin only ever sit on the violet
/// (the right), which has the depth to show them. Over the two, three
/// women and three men are seen.
enum DatingFacesArrangement {
  first(DatingFace.wrapped, DatingFace.bearded, DatingFace.elder),
  second(DatingFace.bearded, DatingFace.elder, DatingFace.swept);

  const DatingFacesArrangement(this.left, this.middle, this.right);

  final DatingFace left;
  final DatingFace middle;
  final DatingFace right;

  /// Left, middle, right.
  List<DatingFace> get faces => [left, middle, right];
}

/// The three circles' colours. They belong to the places, not to the
/// people: when the faces change, the circles stay as they are, which is
/// calmer than colours moving too.
///
/// Owner 2026-12-16: a soft warm grey on the left (was the reference pink),
/// the first art's yellow in the middle (Apple's) and violet on the right.
/// The teal of the head wrap, in front of the grey, stands out by its
/// colour; the dark set is a little deeper, so it does not glare.
@immutable
class DatingFacesPalette {
  const DatingFacesPalette({
    required this.left,
    required this.middle,
    required this.right,
  });

  factory DatingFacesPalette.of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  // Yellow on the left, the soft warm grey in the middle (owner
  // 2026-12-16, later: the two swapped).
  static const light = DatingFacesPalette(
    left: Color(0xFFFFC94D),
    middle: Color(0xFFC8C3BD),
    right: Color(0xFF8F73E6),
  );

  static const dark = DatingFacesPalette(
    left: Color(0xFFF0B83C),
    middle: Color(0xFFA59F98),
    right: Color(0xFF7F64D4),
  );

  /// The owner's reference colours (2026-12-16): the backgrounds of the
  /// portrait cards in the two pictures sent.
  static const reference = <Color>[
    Color(0xFFFBE3A6), // butter yellow
    Color(0xFFFBEDEE), // blush
    Color(0xFFDCE5F5), // periwinkle
    Color(0xFFF8D9C6), // peach
    Color(0xFFF3B4C9), // pink
    Color(0xFFCAD8D4), // sage
    Color(0xFFE4DDD3), // greige
    Color(0xFFFFC72C), // yellow
  ];

  /// The left circle: pink.
  final Color left;

  /// The middle circle, in front: yellow.
  final Color middle;

  /// The right circle: violet.
  final Color right;

  @override
  bool operator ==(Object other) =>
      other is DatingFacesPalette &&
      other.left == left &&
      other.middle == middle &&
      other.right == right;

  @override
  int get hashCode => Object.hash(left, middle, right);
}

/// A soft spring from 0 to 1: quickly up, a little past (about 4%), and
/// back to rest. Material's expressive motion settles the same way.
class _Spring extends Curve {
  const _Spring();

  static const double _damping = 0.72;
  static const double _speed = 9;

  static double _at(double t) {
    final swing = _speed * math.sqrt(1 - _damping * _damping);
    return 1 -
        math.exp(-_damping * _speed * t) *
            (math.cos(swing * t) +
                _damping * _speed / swing * math.sin(swing * t));
  }

  /// What is left of the swing at the end (about a thousandth).
  static final double _left = 1 - _at(1);

  @override
  double transformInternal(double t) => _at(t) + _left * t;
}

/// One circle at one moment of a change of faces.
///
/// The head that was there gives a small hop and ducks down out of its
/// circle, as if below a window sill; the next one comes up from below on
/// a soft spring and tips into place. The circle breathes with them: in a
/// little as the first one goes, out a little as the next one lands. The
/// soft shade under the chin stays where it is and fades with the head it
/// belongs to, so head, shade and circle move apart from each other a
/// little.
@immutable
class DatingFacesPose {
  const DatingFacesPose._({
    required this.gone,
    required this.hop,
    required this.come,
    required this.breath,
  });

  /// [ms] after this circle's own turn began.
  factory DatingFacesPose.at(double ms) {
    if (ms <= 0) return before;
    if (ms >= length) return rest;
    final gone = Easing.emphasizedAccelerate.transform(
      (ms / exit).clamp(0.0, 1.0),
    );
    final come =
        ms <= enterAt
            ? 0.0
            : const _Spring().transform(
              ((ms - enterAt) / enter).clamp(0.0, 1.0),
            );
    double swell(double from, double over) {
      final s = math.sin(math.pi * ((ms - from) / over).clamp(0.0, 1.0));
      return s * s;
    }

    return DatingFacesPose._(
      gone: gone,
      hop: math.sin(math.pi * (ms / 120).clamp(0.0, 1.0)),
      come: come,
      breath: 1 - 0.03 * swell(0, 400) + 0.035 * swell(250, 400),
    );
  }

  /// One circle's turn begins this long after the one before it.
  static const double stagger = 185;

  /// The old head's way out (Material's medium1, emphasized accelerate:
  /// things that leave start slowly and go quickly).
  static const double exit = 250;

  /// When the new head starts up: well before the old one is gone, so
  /// the two pass each other and the circle is never left empty.
  static const double enterAt = 130;

  /// The new head's way in (Material's long2), on the spring.
  static const double enter = 500;

  /// One circle's whole turn.
  static const double length = enterAt + enter;

  /// The old head, not yet moving.
  static const before = DatingFacesPose._(gone: 0, hop: 0, come: 0, breath: 1);

  /// The new head, in its place.
  static const rest = DatingFacesPose._(gone: 1, hop: 0, come: 1, breath: 1);

  /// How far the old head has ducked: 0 in its place, 1 out of sight.
  final double gone;

  /// The old head's small hop before it ducks: 0, up to 1, and 0 again.
  final double hop;

  /// How far the new head has come up: 0 out of sight, 1 in its place, a
  /// little more as the spring carries it past.
  final double come;

  /// The circle's size against its own.
  final double breath;

  bool get atRest => gone >= 1 && come == 1 && breath == 1;
}

/// The finished heads, kept: each is drawn once and replayed, and while
/// anything moves each is one image at the screen's own sharpness. A
/// moving frame then costs a few images, not every gradient of every
/// head again.
///
/// Whoever makes one disposes it.
class DatingFacesHeads {
  final Map<DatingFace, ui.Picture> _drawn = {};
  final Map<(DatingFace, int), ui.Image> _images = {};
  bool _noImages = false;
  bool _disposed = false;

  /// The part of a face's 100 x 100 box its head is drawn in (the shade
  /// under the chin is not part of the head).
  static const Rect cell = Rect.fromLTRB(16, 3, 84, 74);

  /// How many images are kept just now.
  @visibleForTesting
  int get images => _images.length;

  /// [face]'s head as it was drawn, in its box's units: sharp at any size.
  ui.Picture picture(DatingFace face) {
    assert(!_disposed);
    return _drawn.putIfAbsent(face, () {
      final recorder = ui.PictureRecorder();
      DatingFacesPainter.paintHead(Canvas(recorder), face);
      return recorder.endRecording();
    });
  }

  /// [face]'s head as an image, [scale] pixels to each of its box's units,
  /// or null where images cannot be made.
  ui.Image? image(DatingFace face, double scale) {
    assert(!_disposed);
    if (_noImages || !scale.isFinite || scale <= 0) return null;
    final key = (face, (scale * 256).round());
    final kept = _images[key];
    if (kept != null) return kept;
    final width = (cell.width * scale).ceil();
    final height = (cell.height * scale).ceil();
    if (width < 1 || height < 1 || width > 2048 || height > 2048) return null;
    // Another size (the phone was turned, the text size changed): the old
    // ones go.
    if (_images.length >= 8) release();
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..scale(scale)
      ..translate(-cell.left, -cell.top)
      ..drawPicture(picture(face));
    final scaled = recorder.endRecording();
    try {
      return _images[key] = scaled.toImageSync(width, height);
    } on Object {
      // No images here: the kept drawings do.
      _noImages = true;
      return null;
    } finally {
      scaled.dispose();
    }
  }

  /// Lets the images go (they are made again when something next moves);
  /// the drawings are kept.
  void release() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    release();
    for (final picture in _drawn.values) {
      picture.dispose();
    }
    _drawn.clear();
  }
}

/// Paints the three circles and their faces in the middle of the box, as
/// large as [design]'s shape fits.
///
/// [progress] runs 0 to 1 once: at 0 the side circles are behind the
/// middle one, which is a little small; at 1 everything is in its place.
///
/// [turn] is which faces: 0 is [DatingFacesArrangement.first], 1 is
/// [DatingFacesArrangement.second], and between them the faces are
/// changing, one circle after another: left to right on the way there
/// (forward), right to left on the way back (reverse), like a wave that
/// goes out and comes home. See [DatingFacesPose] for one circle's part.
///
/// With [heads] the finished heads are kept and not drawn again on every
/// frame; without, every frame draws them from nothing.
class DatingFacesPainter extends CustomPainter {
  DatingFacesPainter({
    required this.progress,
    required this.palette,
    this.turn = const AlwaysStoppedAnimation<double>(0),
    this.heads,
    this.pixelRatio = 1,
  }) : super(repaint: Listenable.merge([progress, turn]));

  final Animation<double> progress;
  final Animation<double> turn;
  final DatingFacesPalette palette;
  final DatingFacesHeads? heads;

  /// The screen's pixels to a logical one: how sharp the kept images are.
  final double pixelRatio;

  /// The drawing's own box: everything below is in its units.
  /// Taller than the circles' row (owner 2026-12-16): the side circles
  /// sit well above the middle one, which rests at the bottom.
  static const Size design = Size(288, 148);

  static const double _midRadius = 64;
  static const double _sideRadius = 52;

  /// From the middle circle's centre to a side circle's.
  static const double _reach = 90;

  /// The clear ring the middle circle keeps round itself, over the side
  /// circles: cut out of them, so whatever the page's colour is shows.
  static const double _gap = 4;

  /// How much higher the side circles' middles sit than the middle
  /// circle's, once out.
  static const double _rise = 24;

  /// Draws [face]'s head in its 100 x 100 box, from nothing: every
  /// gradient. What [DatingFacesHeads] keeps.
  static void paintHead(Canvas canvas, DatingFace face) => switch (face) {
    DatingFace.elder => _elder(canvas),
    DatingFace.bearded => _bearded(canvas),
    DatingFace.wrapped => _wrapped(canvas),
    DatingFace.swept => _swept(canvas),
  };

  /// The circle at [place] (0 left, 1 middle, 2 right) when a change is
  /// [at] of the way through (0 to 1); [back] on the way back to the first
  /// faces, when the right circle goes first.
  static DatingFacesPose poseAt(int place, double at, {bool back = false}) {
    final order = back ? 2 - place : place;
    return DatingFacesPose.at(
      at * DatingFacesArt.change.inMilliseconds -
          order * DatingFacesPose.stagger,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final fit = math.min(
      size.width / design.width,
      size.height / design.height,
    );
    if (fit <= 0 || !fit.isFinite) return;
    final t = progress.value.clamp(0.0, 1.0);
    // The side circles ease out the whole way; the middle one has settled
    // a little before they arrive.
    final out = Curves.easeOutCubic.transform(t);
    final settle = Curves.easeOutCubic.transform((t / 0.85).clamp(0.0, 1.0));
    // The middle circle rests at the bottom, 2 in from the edge.
    final mid = Offset(design.width / 2, design.height - _midRadius - 2);
    final reach = Offset(_reach * out, 0);
    // The side circles rise a little as they slide out, so their heads sit
    // above the middle one's (owner 2026-12-16).
    final rise = Offset(0, -_rise * out);

    // Which faces, and how far through a change of them.
    final back = turn.status == AnimationStatus.reverse;
    final value = turn.value.clamp(0.0, 1.0);
    final at = back ? 1 - value : value;
    final from =
        back ? DatingFacesArrangement.second : DatingFacesArrangement.first;
    final to =
        back ? DatingFacesArrangement.first : DatingFacesArrangement.second;
    final changing = at > 0 && at < 1;
    final faces = at <= 0 ? from : to;
    DatingFacesPose pose(int place) =>
        changing ? poseAt(place, at, back: back) : DatingFacesPose.rest;
    final left = pose(0);
    final middle = pose(1);
    final right = pose(2);
    final moving = t < 1 || changing;
    final sharp = moving ? pixelRatio * fit * _headScale / 50 : 0.0;

    final midRadius = _midRadius * lerpDouble(0.9, 1, settle)! * middle.breath;
    final sideRadius = _sideRadius * lerpDouble(0.8, 1, out)!;

    canvas
      ..save()
      ..translate(
        (size.width - design.width * fit) / 2,
        (size.height - design.height * fit) / 2,
      )
      ..scale(fit)
      ..clipRect(Offset.zero & design)
      // The side circles, on a layer of their own: the middle circle's
      // ring is cut out of them and of nothing else.
      ..saveLayer(Offset.zero & design, Paint());
    _circle(
      canvas,
      mid - reach + rise,
      sideRadius * left.breath,
      palette.left,
      was: from.left,
      now: faces.left,
      pose: left,
      sharp: sharp * _sideRadius,
      aside: -_aside,
    );
    _circle(
      canvas,
      mid + reach + rise,
      sideRadius * right.breath,
      palette.right,
      was: from.right,
      now: faces.right,
      pose: right,
      sharp: sharp * _sideRadius,
      aside: _aside,
    );
    canvas
      ..drawCircle(mid, midRadius + _gap, Paint()..blendMode = BlendMode.clear)
      ..restore();
    _circle(
      canvas,
      mid,
      midRadius,
      palette.middle,
      was: from.middle,
      now: faces.middle,
      pose: middle,
      sharp: sharp * _midRadius,
    );
    canvas.restore();
  }

  /// How far a side face sits from its circle's middle, away from the
  /// middle circle (which covers the circle's near third), in the face's
  /// own units.
  static const double _aside = 8;

  /// How far a side face leans in toward the middle one (radians).
  static const double _lean = 0.05;

  /// The head's size in its circle, and the height (face units) put at the
  /// circle's middle.
  static const double _headScale = 1.18;
  static const double _headMiddle = 39;

  /// How far down (face units) takes a head out of its circle: the
  /// circle's lowest point is at 81 or so, the tallest head's top at 6.
  static const double _duck = 80;

  /// One circle of [colour] at [centre], and in it a face: drawn in a 100 x
  /// 100 box (y downward) whose inscribed circle is this one. [aside] moves
  /// the face sideways in that box, and leans it back the other way a
  /// little, about its chin. The head is drawn a little larger than its
  /// own box and centred in the circle, hair to chin.
  ///
  /// At rest the face is [now]. In a change, [was] ducks out and [now]
  /// comes up, as [pose] says. [sharp] is how many pixels a face unit
  /// is while things move (0 when they do not).
  void _circle(
    Canvas canvas,
    Offset centre,
    double radius,
    Color colour, {
    required DatingFace was,
    required DatingFace now,
    required DatingFacesPose pose,
    required double sharp,
    double aside = 0,
  }) {
    canvas
      ..save()
      ..translate(centre.dx - radius, centre.dy - radius)
      ..scale(radius / 50);
    const box = Rect.fromLTWH(0, 0, 100, 100);
    canvas
      ..drawOval(
        box,
        Paint()
          // The same light as the faces', from the upper left: a soft
          // dish, never far from the colour itself.
          ..shader = ui.Gradient.radial(
            const Offset(34, 24),
            88,
            [
              Color.lerp(colour, const Color(0xFFFFFFFF), 0.2)!,
              colour,
              Color.lerp(colour, const Color(0xFF000000), 0.08)!,
            ],
            const [0, 0.46, 1],
          ),
      )
      ..clipPath(Path()..addOval(box));
    if (aside != 0) {
      canvas
        ..translate(50 + aside, 80)
        ..rotate(-aside.sign * _lean)
        ..translate(-50, -80);
    }
    // Hair to chin runs about 6 to 70 in the face's units: its middle (38)
    // goes to the circle's, a little larger.
    canvas
      ..translate(50, 50)
      ..scale(_headScale)
      ..translate(-50, -_headMiddle);

    // Not yet begun, or done: one head, in its place.
    final still =
        pose.atRest
            ? now
            : pose.gone <= 0 && pose.come <= 0
            ? was
            : null;
    if (still != null) {
      _ground(canvas, still, 1);
      _head(canvas, still, sharp);
      canvas.restore();
      return;
    }
    // Which way the heads tip as they go and come: outward at the sides.
    final tip = aside == 0 ? 0.6 : aside.sign;
    final gone = pose.gone;
    if (gone < 1) {
      // The old head: a small hop, then down and a little away, tipping.
      _ground(canvas, was, math.max(0, 1 - gone * 1.5));
      canvas
        ..save()
        ..translate(0, _duck * gone - 1.6 * pose.hop * (1 - gone));
      _tilt(canvas, tip * 0.1 * gone, 1 - 0.08 * gone);
      _head(canvas, was, sharp);
      canvas.restore();
    }
    final come = pose.come;
    if (come > 0) {
      // The new one: up from below, a touch small and tipped the other
      // way, onto the spring.
      final near = come.clamp(0.0, 1.0);
      _ground(canvas, now, math.max(0, (near - 0.7) / 0.3));
      canvas
        ..save()
        ..translate(tip * 3 * (1 - near), _duck * (1 - come));
      _tilt(canvas, -tip * 0.12 * (1 - come), lerpDouble(0.92, 1, near)!);
      _head(canvas, now, sharp);
      canvas.restore();
    }
    canvas.restore();
  }

  /// Turns the head by [angle] about its chin and sizes it by [scale]
  /// about its middle.
  void _tilt(Canvas canvas, double angle, double scale) {
    canvas
      ..translate(50, 70)
      ..rotate(angle)
      ..translate(0, -24)
      ..scale(scale)
      ..translate(-50, -46);
  }

  static final Paint _imagePaint =
      Paint()
        ..filterQuality = FilterQuality.medium
        ..isAntiAlias = true;

  /// [face]'s head: from nothing with no [heads]; else the kept drawing
  /// at rest, and the kept image, [sharp] pixels to the unit, while things
  /// move.
  void _head(Canvas canvas, DatingFace face, double sharp) {
    final heads = this.heads;
    if (heads == null) {
      paintHead(canvas, face);
      return;
    }
    final image = sharp > 0 ? heads.image(face, sharp) : null;
    if (image == null) {
      canvas.drawPicture(heads.picture(face));
      return;
    }
    const cell = DatingFacesHeads.cell;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(
        cell.left,
        cell.top,
        image.width / sharp,
        image.height / sharp,
      ),
      _imagePaint,
    );
  }

  @override
  bool shouldRepaint(DatingFacesPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.turn != turn ||
      oldDelegate.palette != palette ||
      oldDelegate.heads != heads ||
      oldDelegate.pixelRatio != pixelRatio;
}

// The faces. Each is drawn in the 100 x 100 box of its circle: the head
// only (an egg, 30 to 70 across, 21.5 to 69 down), then what makes it that
// person.
//
// They are shaded to look round (owner 2026-12-16): one light, from the
// upper left and a little in front. Every form gets a lit side, a shade
// that deepens as it turns away, a little light back on its far edge, and
// a gloss where the light lands. All of it is gradients, so there is no
// blur to pay for on each frame of the entrance; the shaders are made
// once, in the faces' own units, and kept.

const Color _ink = Color(0xFF2B1D1A);
const Color _blush = Color(0xFFE8604F);
const Color _white = Color(0xFFFFFFFF);

/// The light's own colour: a warm white.
const Color _glint = Color(0xFFFFF6EA);

Paint _fill(Color colour) => Paint()..color = colour;

Paint _line(Color colour, double width) =>
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = colour;

/// A round gradient stretched to an ellipse [rx] by [ry] about ([cx],
/// [cy]).
ui.Gradient _oval(
  double cx,
  double cy,
  double rx,
  double ry,
  List<Color> colours,
  List<double> stops,
) => ui.Gradient.radial(
  Offset.zero,
  1,
  colours,
  stops,
  TileMode.clamp,
  Float64List.fromList([rx, 0, 0, 0, 0, ry, 0, 0, 0, 0, 1, 0, cx, cy, 0, 1]),
);

final Map<int, Paint> _glows = <int, Paint>{};

/// A soft spot of [colour], [rx] by [ry], fading to nothing at its edge:
/// light or shade with no blur.
void _glow(
  Canvas canvas,
  double x,
  double y,
  double rx,
  double ry,
  Color colour, {
  double turn = 0,
}) {
  final paint = _glows.putIfAbsent(
    colour.toARGB32(),
    () =>
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            1,
            [
              colour,
              colour.withValues(alpha: colour.a * 0.6),
              colour.withValues(alpha: colour.a * 0.18),
              colour.withValues(alpha: 0),
            ],
            const [0, 0.4, 0.74, 1],
          ),
  );
  canvas
    ..save()
    ..translate(x, y);
  if (turn != 0) canvas.rotate(turn);
  canvas
    ..scale(rx, ry)
    ..drawCircle(Offset.zero, 1, paint)
    ..restore();
}

/// A line with a soft edge: a few passes, wide to narrow.
void _softLine(Canvas canvas, Path path, Color colour, double width) {
  for (final (wider, part) in const [
    (2.5, 0.13),
    (2.05, 0.15),
    (1.6, 0.18),
    (1.2, 0.22),
    (0.85, 0.3),
  ]) {
    canvas.drawPath(
      path,
      _line(colour.withValues(alpha: colour.a * part), width * wider),
    );
  }
}

/// A ball's paint: lit at its upper left, [dark] on its far edge. For a
/// circle of radius 1 about the origin (see [_ball]).
Paint _ballPaint(Color light, Color mid, Color dark) =>
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(-0.36, -0.42),
        1.36,
        [light, mid, dark],
        const [0, 0.5, 1],
      );

void _ball(Canvas canvas, double x, double y, double r, Paint paint) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(r)
    ..drawCircle(Offset.zero, 1, paint)
    ..restore();
}

/// The shape between two curves that share their ends at ([x0], [y]) and
/// ([x1], [y]) and bow down by [a] and by [b] at their middle: a lip, a
/// row of teeth, an open mouth.
Path _lens(double x0, double x1, double y, double a, double b) {
  final inset = (x1 - x0) * 0.24;
  return Path()
    ..moveTo(x0, y)
    ..cubicTo(x0 + inset, y + a * 4 / 3, x1 - inset, y + a * 4 / 3, x1, y)
    ..cubicTo(x1 - inset, y + b * 4 / 3, x0 + inset, y + b * 4 / 3, x0, y)
    ..close();
}

/// The head: an egg, widest at the eyes, full at the jaw.
final Path _head =
    Path()
      ..moveTo(50, 21.5)
      ..cubicTo(62.5, 21.5, 70, 30.5, 70, 43.5)
      ..cubicTo(70, 58.5, 61.5, 69, 50, 69)
      ..cubicTo(38.5, 69, 30, 58.5, 30, 43.5)
      ..cubicTo(30, 30.5, 37.5, 21.5, 50, 21.5)
      ..close();

/// One person's skin, from where the light lands to its deepest shade.
class _Skin {
  _Skin({
    required this.glow,
    required this.light,
    required this.base,
    required this.shade,
    required this.deep,
  });

  final Color glow;
  final Color light;
  final Color base;
  final Color shade;
  final Color deep;

  /// The head, lit on the forehead's near side.
  late final Paint fill =
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(43, 35),
          46,
          [glow, light, base, shade, deep],
          const [0, 0.2, 0.5, 0.84, 1],
        );

  /// The head turning away from the light: nothing on its lit side,
  /// deepest along the far cheek and under the jaw.
  late final Paint turn =
      Paint()
        ..shader = _oval(
          47.2,
          41,
          25.5,
          30.5,
          [
            deep.withValues(alpha: 0),
            deep.withValues(alpha: 0),
            deep.withValues(alpha: 0.3),
            deep.withValues(alpha: 0.62),
          ],
          const [0, 0.66, 0.88, 1],
        );

  /// A little light come back onto the far jaw's very edge.
  late final Paint rim = _line(_white, 2.2)
    ..shader = ui.Gradient.radial(const Offset(66, 61), 14, [
      light.withValues(alpha: 0.45),
      light.withValues(alpha: 0),
    ]);

  /// The ears: the near one in the light, the far one in the head's shade,
  /// both darker where they tuck in behind the cheek.
  late final Paint nearEar =
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(25.2, 44),
          const Offset(33, 49),
          [light, base, shade],
          const [0, 0.45, 1],
        );
  late final Paint farEar =
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(66.6, 46),
          const Offset(74.8, 49),
          [deep, shade, base],
          const [0, 0.55, 1],
        );

  /// An eyelid: the skin, in the socket's shade.
  late final Paint lid = _fill(Color.lerp(base, shade, 0.7)!);

  /// The shade a head wrap throws on the forehead: deepest right under
  /// its edge (see [_wrapEdge], near enough an arc about this centre),
  /// gone a little way down.
  late final Paint underWrap =
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(50.3, 66.6),
          34,
          [
            deep.withValues(alpha: 0),
            deep.withValues(alpha: 0),
            deep.withValues(alpha: 0.24),
            deep.withValues(alpha: 0.85),
          ],
          const [0, 0.735, 0.83, 0.925],
        );
}

/// The shade a head throws on its circle, about the origin: soft, and
/// gone at its edge.
final Paint _groundShade =
    Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero,
        1,
        const [
          Color(0xFF000000),
          Color(0x99000000),
          Color(0x2E000000),
          Color(0x00000000),
        ],
        const [0, 0.4, 0.74, 1],
      );

/// The shade [face]'s head throws on its circle, close under the chin: it
/// sits there, not on top. Soft, and gone a little below, where the
/// circle's own colour runs on. [amount] is how much of it there is: all
/// of it under a head at rest, less as the head leaves.
///
/// Not part of the head's own drawing: it stays on the circle while the
/// head moves.
void _ground(Canvas canvas, DatingFace face, double amount) {
  if (amount <= 0) return;
  // The beard sits a little lower than a chin.
  final (y, deep) = face == DatingFace.bearded ? (72.6, 3.4) : (70.8, 4.0);
  canvas
    ..save()
    ..translate(51, y)
    ..scale(15, deep)
    ..drawCircle(
      Offset.zero,
      1,
      _groundShade
        ..color = Color.fromRGBO(0, 0, 0, 71 / 255 * amount.clamp(0, 1)),
    )
    ..restore();
}

/// The head in [skin], with its ears. Only the head (owner 2026-12-16): no
/// neck, no shoulders. [gloss] is how strong the light is where it lands
/// on the forehead: less on deep skin, which it would wash out.
void _bust(Canvas canvas, _Skin skin, {double gloss = 0.4}) {
  for (final side in const [-1.0, 1.0]) {
    final x = 50 + side * 20.6;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, 47), width: 8.8, height: 10.6),
      side < 0 ? skin.nearEar : skin.farEar,
    );
    // Its hollow.
    _glow(
      canvas,
      x - side * 0.2,
      47.4,
      2.5,
      3.5,
      skin.deep.withValues(alpha: 0.7),
    );
  }
  canvas
    ..drawPath(_head, skin.fill)
    ..drawPath(_head, skin.turn)
    ..save()
    ..clipPath(_head)
    ..drawPath(_head, skin.rim);
  // The light come back, soft along the far jaw.
  _glow(
    canvas,
    65.2,
    62.8,
    10,
    3.2,
    skin.light.withValues(alpha: 0.5),
    turn: -0.9,
  );
  // Where the light lands: the forehead, and a touch on the chin.
  _glow(
    canvas,
    44,
    31.5,
    11.5,
    6.6,
    _glint.withValues(alpha: gloss),
    turn: -0.3,
  );
  _glow(canvas, 48.4, 64.6, 4.4, 2.2, skin.light.withValues(alpha: 0.4));
  canvas.restore();
}

const Rect _eyeBox = Rect.fromLTRB(-3.6, -3.8, 3.6, 3.8);

/// The white of an eye, a little shaded under its lid; about the origin.
final Paint _eyeWhite =
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, -3.8),
        const Offset(0, 3.8),
        const [Color(0xFFC9C0CC), Color(0xFFFFFFFF), Color(0xFFECE6EC)],
        const [0, 0.45, 1],
      );

/// An iris: darker under the lid, the light pooling low in it.
Paint _iris(Color light, Color mid, Color dark) =>
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(0, 1.5),
        3.6,
        [light, mid, dark],
        const [0, 0.5, 1],
      );

final Paint _brownIris = _iris(
  const Color(0xFF9A6638),
  const Color(0xFF5B3519),
  const Color(0xFF2A160B),
);
final Paint _darkIris = _iris(
  const Color(0xFF7A4B28),
  const Color(0xFF442412),
  const Color(0xFF1E0F08),
);

/// The upper lid: a fold of skin over the top of the eye, its lashes
/// along its lower edge.
final Path _lid =
    Path()
      ..addArc(_eyeBox.inflate(0.15), math.pi * 1.1, math.pi * 0.8)
      ..quadraticBezierTo(0, -3.3, -3.566, -1.221)
      ..close();
final Path _lashes =
    Path()
      ..moveTo(-3.566, -1.221)
      ..quadraticBezierTo(0, -3.3, 3.566, -1.221);
final Path _crease =
    Path()..addArc(_eyeBox.inflate(0.15), math.pi * 1.14, math.pi * 0.72);
final Path _lowerLid = Path()..addArc(_eyeBox, math.pi * 0.2, math.pi * 0.6);

/// One eye at ([x], [y]): set into the face, a glossy dome under a lid
/// with lashes [lid] thick. [wing] (-1 or 1) carries the lid out to that side in a
/// small lash.
void _eye(
  Canvas canvas,
  double x,
  double y,
  _Skin skin,
  Paint iris, {
  double lid = 1,
  double wing = 0,
}) {
  // Its socket, under the brow.
  _glow(canvas, x, y - 1.3, 5.7, 5.3, skin.deep.withValues(alpha: 0.46));
  canvas
    ..save()
    ..translate(x, y)
    ..drawPath(
      _lowerLid.shift(const Offset(0, 0.5)),
      _line(skin.deep.withValues(alpha: 0.3), 0.7),
    )
    ..drawOval(_eyeBox, _eyeWhite)
    ..drawCircle(const Offset(0, 0.5), 2.9, iris)
    ..drawCircle(const Offset(0, 0.5), 1.38, _fill(const Color(0xFF140C0A)))
    // The light in it, and its echo low on the far side.
    ..drawCircle(const Offset(-1.0, -0.6), 0.9, _fill(_white))
    ..drawCircle(
      const Offset(1.0, 1.6),
      0.42,
      _fill(_white.withValues(alpha: 0.5)),
    )
    ..drawPath(_lid, skin.lid)
    ..drawPath(_crease, _line(skin.deep.withValues(alpha: 0.55), 0.6))
    ..drawPath(_lashes, _line(_ink, lid));
  if (wing != 0) {
    canvas.drawPath(
      Path()
        ..moveTo(wing * 3.4, -1.3)
        ..lineTo(wing * 4.9, -2.3),
      _line(_ink, lid * 0.75),
    );
  }
  canvas.restore();
}

final Path _noseUnder =
    Path()
      ..moveTo(47, 52.1)
      ..quadraticBezierTo(50, 55.4, 53, 52.1);

/// Two eyes, a nose that stands out of the face, and round cheeks.
void _features(
  Canvas canvas,
  _Skin skin, {
  required Paint iris,
  double eyeY = 46,
  double eyeGap = 8.6,
  double cheek = 0.3,
  double lid = 1,
  bool lashes = false,
  double nose = 1,
}) {
  for (final side in const [-1.0, 1.0]) {
    _glow(
      canvas,
      50 + side * 12.6,
      55,
      6.4,
      4.8,
      _blush.withValues(alpha: cheek),
    );
    _eye(
      canvas,
      50 + side * eyeGap,
      eyeY,
      skin,
      iris,
      lid: lid,
      wing: lashes ? side : 0,
    );
  }
  // The cheeks' gloss: more on the near one.
  _glow(canvas, 36.6, 52.8, 3.3, 2, _glint.withValues(alpha: 0.34), turn: -0.4);
  _glow(canvas, 62.4, 53, 2.6, 1.7, _glint.withValues(alpha: 0.16), turn: 0.4);
  // The nose: its bridge catching light, shade on its far side and under
  // it, then the ball of it and the point of gloss on its tip. [nose] is
  // how wide it is, against the others'.
  canvas
    ..save()
    ..translate(50, 0)
    ..scale(nose, 1)
    ..translate(-50, 0);
  _glow(canvas, 49.4, 47.4, 1.5, 3.8, _glint.withValues(alpha: 0.2));
  _glow(canvas, 53, 50.6, 2, 3, skin.deep.withValues(alpha: 0.36));
  _softLine(canvas, _noseUnder, skin.deep.withValues(alpha: 0.9), 1);
  _glow(canvas, 50, 50.9, 3.3, 2.9, skin.light.withValues(alpha: 0.75));
  _glow(canvas, 49.1, 50.1, 1.35, 1.15, _white.withValues(alpha: 0.75));
  canvas.restore();
}

/// The soft dents at a smile's two ends.
void _dimples(Canvas canvas, _Skin skin, double y, double half) {
  for (final side in const [-1.0, 1.0]) {
    _glow(
      canvas,
      50 + side * (half + 0.4),
      y - 0.1,
      1.7,
      1.7,
      skin.deep.withValues(alpha: 0.5),
    );
  }
}

/// A closed, easy smile, the lower lip in [lip] full under it.
void _smile(Canvas canvas, _Skin skin, {required Color lip, double y = 58.2}) {
  _dimples(canvas, skin, y, 6.4);
  canvas
    ..drawPath(_lens(45, 55, y + 1.7, 1.6, 3.5), _fill(lip))
    ..drawPath(
      Path()
        ..moveTo(43.6, y)
        ..quadraticBezierTo(50, y + 6.6, 56.4, y),
      _line(const Color(0xFF3F1D14), 1.6),
    );
  _glow(canvas, 49.4, y + 4.7, 2.6, 0.8, _glint.withValues(alpha: 0.5));
  // The chin rounding out under the lip.
  _glow(canvas, 50, y + 7.4, 3.4, 1, skin.deep.withValues(alpha: 0.3));
}

final Paint _teeth =
    Paint()
      ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 3.6), const [
        Color(0xFFFFFFFF),
        Color(0xFFE6DFE2),
      ]);

/// An open smile: the teeth, the dark of the mouth behind them, and lips
/// in [lip], the lower one [full] thick with its own gloss.
void _grin(
  Canvas canvas,
  _Skin skin, {
  required Color lip,
  double y = 58.2,
  double half = 6.6,
  double full = 1.9,
  double upper = 0.8,
  bool dimples = true,
}) {
  if (dimples) _dimples(canvas, skin, y, half);
  final x0 = 50 - half;
  final x1 = 50 + half;
  canvas
    ..drawPath(_lens(x0, x1, y, 1, 5.2), _fill(const Color(0xFF4A1519)))
    ..save()
    ..translate(0, y)
    ..drawPath(_lens(x0 + 0.5, x1 - 0.5, 0.2, 1, 3.3), _teeth)
    ..restore()
    ..drawPath(_lens(x0, x1, y, 5.2, 5.2 + full), _fill(lip));
  if (upper > 0) {
    canvas.drawPath(
      _lens(x0, x1, y, 1 - upper, 1),
      _fill(Color.lerp(lip, _ink, 0.28)!),
    );
  }
  _glow(
    canvas,
    49.3,
    y + 5.2 + full * 0.45,
    2.6,
    full * 0.36,
    _glint.withValues(alpha: 0.55),
  );
}

final Path _browNear =
    Path()
      ..moveTo(37.4, 1.3)
      ..quadraticBezierTo(41.2, -2.2, 46, -0.1);
final Path _browFar =
    Path()
      ..moveTo(62.6, 1.3)
      ..quadraticBezierTo(58.8, -2.2, 54, -0.1);

/// Brows with some thickness: their shade on the skin under them, a
/// little gloss on their top, more on the near one.
void _brows(
  Canvas canvas,
  _Skin skin,
  Color colour,
  Color sheen, {
  double y = 39.4,
  double width = 2.1,
}) {
  canvas
    ..save()
    ..translate(0, y);
  for (final brow in [_browNear, _browFar]) {
    canvas
      ..drawPath(
        brow.shift(const Offset(0.2, 1)),
        _line(skin.deep.withValues(alpha: 0.3), width),
      )
      ..drawPath(brow, _line(colour, width));
  }
  _glow(canvas, 41, -0.9, 2.8, 0.6, sheen.withValues(alpha: 0.6), turn: -0.3);
  _glow(canvas, 58.4, -1, 2.4, 0.55, sheen.withValues(alpha: 0.36), turn: 0.22);
  canvas.restore();
}

// The elder: grey curls and round glasses.

final _Skin _elderSkin = _Skin(
  glow: const Color(0xFFE9B88E),
  light: const Color(0xFFD39A6E),
  base: const Color(0xFFB97B52),
  shade: const Color(0xFF9A6240),
  deep: const Color(0xFF74442B),
);

final Paint _curlBack = _ballPaint(
  const Color(0xFFFFFFFF),
  const Color(0xFFE6E3EE),
  const Color(0xFFB9B2CC),
);
final Paint _curlFront = _ballPaint(
  const Color(0xFFFFFFFF),
  const Color(0xFFF1EFF6),
  const Color(0xFFC6C0D6),
);

/// The outer curls' edge: its width, in the face's units.
const double _curlEdge = 0.9;
final Paint _curlEdgePaint = _line(const Color(0xFF9F97B8), _curlEdge);

/// The curls behind the head, the lowest first: each one's lit top shows
/// over the shade of the one above.
const _elderBack = <(double, double, double)>[
  (27.5, 50, 7.5),
  (72.5, 50, 7.5),
  (29.5, 39, 10),
  (70.5, 39, 10),
  (33.5, 27.5, 10.5),
  (66.5, 27.5, 10.5),
  (57, 19.5, 11),
  (43, 19.5, 11),
];

/// The curls over the forehead, the far ones first.
const _elderFront = <(double, double, double)>[
  (63.5, 30, 6.6),
  (37, 29.5, 7),
  (55.5, 26.5, 7.4),
  (46, 26, 7.6),
];

const double _glassesY = 46.4;
const double _lensRadius = 7.3;

/// A lens, about the origin: the room's light across its upper left.
final Paint _lensFill =
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(-5, -5.5),
        const Offset(5, 5.5),
        [
          _white.withValues(alpha: 0.28),
          _white.withValues(alpha: 0.04),
          _white.withValues(alpha: 0.13),
        ],
        const [0, 0.5, 1],
      );

void _elder(Canvas canvas) {
  final skin = _elderSkin;
  const frames = Color(0xFF34264A);
  const framesLit = Color(0xFF9585BD);

  // A thin, soft grey-violet edge round the outer curls, so the white
  // reads on the grey middle circle (owner's grey, 2026-12-16): drawn
  // behind them, it shows only round their outside.
  for (final (x, y, r) in _elderBack) {
    canvas.drawCircle(Offset(x, y), r + _curlEdge / 2, _curlEdgePaint);
  }
  for (final (x, y, r) in _elderBack) {
    _ball(canvas, x, y, r, _curlBack);
  }
  _bust(canvas, skin);

  canvas
    ..save()
    ..clipPath(_head);
  // The fringe's shade on the forehead, and the glasses' on the cheeks.
  for (final (x, y, r) in _elderFront) {
    _glow(
      canvas,
      x + 0.8,
      y + 2.8,
      r + 2,
      r + 2,
      skin.deep.withValues(alpha: 0.7),
    );
  }
  for (final side in const [-1.0, 1.0]) {
    canvas.drawCircle(
      Offset(50 + side * 8.6 + 0.4, _glassesY + 1.1),
      _lensRadius,
      _line(skin.deep.withValues(alpha: 0.24), 1.7),
    );
  }
  canvas.restore();

  for (final (x, y, r) in _elderFront) {
    _ball(canvas, x, y, r, _curlFront);
  }

  _features(canvas, skin, iris: _brownIris, eyeY: _glassesY, lid: 0.95);
  _smile(canvas, skin, lip: const Color(0xFF9C5846));

  // Round glasses: glass with the light across it, frames with a lit edge.
  final frame = _line(frames, 1.9);
  for (final side in const [-1.0, 1.0]) {
    canvas
      ..save()
      ..translate(50 + side * 8.6, _glassesY)
      ..drawCircle(Offset.zero, _lensRadius, _lensFill)
      ..drawPath(
        Path()..addArc(
          Rect.fromCircle(center: Offset.zero, radius: _lensRadius - 2),
          math.pi * 1.08,
          math.pi * 0.34,
        ),
        _line(_white.withValues(alpha: 0.7), 1.1),
      )
      ..drawCircle(Offset.zero, _lensRadius, frame)
      ..drawPath(
        Path()..addArc(
          Rect.fromCircle(center: Offset.zero, radius: _lensRadius + 0.3),
          math.pi * 1.05,
          math.pi * 0.5,
        ),
        _line(framesLit, 0.7),
      )
      ..restore();
  }
  canvas.drawPath(
    Path()
      ..moveTo(48.7, _glassesY - 1.2)
      ..quadraticBezierTo(50, _glassesY - 2.4, 51.3, _glassesY - 1.2)
      ..moveTo(34.1, _glassesY - 0.8)
      ..lineTo(30.4, _glassesY - 1.8)
      ..moveTo(65.9, _glassesY - 0.8)
      ..lineTo(69.6, _glassesY - 1.8),
    frame,
  );
}

// The woman in the wrap: a head wrap knotted at the side, small earrings.

final _Skin _wrappedSkin = _Skin(
  glow: const Color(0xFFB98058),
  light: const Color(0xFF9C6444),
  base: const Color(0xFF7C4B31),
  shade: const Color(0xFF633A25),
  deep: const Color(0xFF452617),
);

const Color _wrapGlint = Color(0xFF8FE0CC);
const Color _wrapLight = Color(0xFF3FA590);
const Color _wrap = Color(0xFF17806F);
const Color _wrapDeep = Color(0xFF0F6558);
const Color _wrapDark = Color(0xFF07433B);

/// The wrap: full over the head, its edge low across the forehead and
/// over the tops of the ears.
final Path _wrapBody =
    Path()
      ..moveTo(27.6, 44.5)
      ..cubicTo(20, 24, 32.5, 6, 51, 6)
      ..cubicTo(69.5, 6, 80, 24, 72.4, 44.5)
      ..quadraticBezierTo(50, 25.5, 27.6, 44.5)
      ..close();
final Path _wrapEdge =
    Path()
      ..moveTo(27.6, 44.5)
      ..quadraticBezierTo(50, 25.5, 72.4, 44.5);

/// Its folds, running to the knot.
final List<Path> _wrapFolds = [
  Path()
    ..moveTo(24.5, 35)
    ..cubicTo(34, 21.5, 49, 15, 63, 17),
  Path()
    ..moveTo(29.5, 22.5)
    ..cubicTo(38, 13, 50, 10, 61, 13.5),
  Path()
    ..moveTo(40.5, 30.5)
    ..cubicTo(50, 24, 59, 21.5, 66, 21),
  Path()
    ..moveTo(75, 37)
    ..cubicTo(75.5, 30, 73, 25, 69, 21.5),
];

final Paint _wrapFill =
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(40, 14),
        44,
        const [Color(0xFF62C4AE), _wrapLight, _wrap, _wrapDeep, _wrapDark],
        const [0, 0.22, 0.55, 0.86, 1],
      );

final Paint _knotFill = _ballPaint(_wrapGlint, _wrapLight, _wrapDeep);
final Paint _bead = _ballPaint(
  const Color(0xFFFFC2B6),
  const Color(0xFFF26B5E),
  const Color(0xFFA9382F),
);

void _wrapped(Canvas canvas) {
  final skin = _wrappedSkin;

  _bust(canvas, skin);
  // Earrings, under the wrap's edge: two glossy beads.
  for (final side in const [-1.0, 1.0]) {
    final x = 50 + side * 20.8;
    _ball(canvas, x, 54.2, 2.5, _bead);
    canvas.drawCircle(
      Offset(x - 0.8, 53.3),
      0.6,
      _fill(_white.withValues(alpha: 0.85)),
    );
  }

  canvas
    // The wrap's shade on the forehead, then the wrap.
    ..drawPath(_head, skin.underWrap)
    ..drawPath(_wrapBody, _wrapFill)
    ..save()
    ..clipPath(_wrapBody);
  // Its far side, turning away.
  _glow(canvas, 75, 31, 10, 16, _wrapDark.withValues(alpha: 0.55));
  // Each fold: a furrow, and the light on the ridge over it.
  for (final fold in _wrapFolds) {
    _softLine(canvas, fold, _wrapDark.withValues(alpha: 0.8), 1.3);
    canvas.drawPath(
      fold.shift(const Offset(-0.4, -1.4)),
      _line(_wrapGlint.withValues(alpha: 0.6), 1),
    );
  }
  // The band along its edge, standing a little proud.
  canvas
    ..drawPath(_wrapEdge, _line(_wrapDeep, 6.6))
    ..drawPath(
      _wrapEdge.shift(const Offset(0, -3.4)),
      _line(_wrapGlint.withValues(alpha: 0.55), 0.8),
    );
  // The cloth's sheen.
  _glow(
    canvas,
    40.5,
    14.5,
    10.5,
    4.2,
    _white.withValues(alpha: 0.42),
    turn: -0.6,
  );
  canvas.restore();

  // The knot the folds run to, tucked in at the side: its shade on the
  // wrap, then the knot.
  canvas
    ..save()
    ..translate(64.5, 17.5)
    ..rotate(0.5);
  _glow(canvas, 0.6, 1.8, 9, 7, _wrapDark.withValues(alpha: 0.7));
  canvas
    ..save()
    ..scale(6.8, 5)
    ..drawCircle(Offset.zero, 1, _knotFill)
    ..restore()
    ..drawPath(
      Path()
        ..moveTo(-3.6, 0.8)
        ..quadraticBezierTo(0, -2.2, 3.6, 0.8),
      _line(_wrapDeep, 1.2),
    );
  _glow(canvas, -2.2, -2.2, 2.6, 1.4, _white.withValues(alpha: 0.7));
  canvas.restore();

  _brows(canvas, skin, const Color(0xFF2E1A12), skin.shade, y: 40.2);
  _features(
    canvas,
    skin,
    iris: _darkIris,
    eyeY: 46.8,
    cheek: 0.24,
    lid: 1.25,
    lashes: true,
  );
  _grin(canvas, skin, lip: const Color(0xFF8E3140));
}

// The man with the beard: a low cut and a neat, lined-up beard (owner
// 2026-12-16).

// A warm caramel brown (owner 2026-12-16: a little lighter): between the
// woman in the wrap and the elder.
final _Skin _beardedSkin = _Skin(
  glow: const Color(0xFFC8946A),
  light: const Color(0xFFB07A52),
  base: const Color(0xFF9A6440),
  shade: const Color(0xFF7C4D30),
  deep: const Color(0xFF55331F),
);

const Color _hairGlint = Color(0xFF94898F);
const Color _hairDark = Color(0xFF0C0809);

/// A low cut: short, even hair close to the head, a little closer still
/// at the sides. Its edge is lined up: softly rounded across the forehead,
/// a clean corner at each temple, straight down to the beard.
final Path _hair =
    Path()
      ..moveTo(29.9, 45.4)
      ..cubicTo(27.6, 30, 36.5, 19.2, 50, 19.2)
      ..cubicTo(63.5, 19.2, 72.4, 30, 70.1, 45.4)
      ..lineTo(67, 45.8)
      ..cubicTo(67, 42, 66.3, 39.6, 66.4, 35.6)
      ..quadraticBezierTo(66.3, 31.6, 61.5, 30)
      ..cubicTo(57.3, 28.6, 42.7, 28.6, 38.5, 30)
      ..quadraticBezierTo(33.7, 31.6, 33.6, 35.6)
      ..cubicTo(33.7, 39.6, 33, 42, 33, 45.8)
      ..close();

/// The hairline alone, temple to temple.
final Path _hairline =
    Path()
      ..moveTo(67, 45.8)
      ..cubicTo(67, 42, 66.3, 39.6, 66.4, 35.6)
      ..quadraticBezierTo(66.3, 31.6, 61.5, 30)
      ..cubicTo(57.3, 28.6, 42.7, 28.6, 38.5, 30)
      ..quadraticBezierTo(33.7, 31.6, 33.6, 35.6)
      ..cubicTo(33.7, 39.6, 33, 42, 33, 45.8);

/// The hair's far edge, where a little light comes back.
final Path _hairFarEdge =
    Path()
      ..moveTo(50, 19.2)
      ..cubicTo(63.5, 19.2, 72.4, 30, 70.1, 45.4);

final Paint _hairFill =
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(41, 22),
        36,
        const [
          Color(0xFF574C52),
          Color(0xFF30272B),
          Color(0xFF1B1517),
          _hairDark,
        ],
        const [0, 0.28, 0.62, 1],
      );
final Paint _hairRim = _line(_white, 2)
  ..shader = ui.Gradient.radial(const Offset(69.4, 30), 12, [
    _hairGlint.withValues(alpha: 0.36),
    _hairGlint.withValues(alpha: 0),
  ]);

/// The beard: short and close along the jaw from ear to ear, its line on
/// the cheek clean, up to a moustache that joins it round the mouth.
final Path _beard =
    Path()
      ..moveTo(29.8, 42.5)
      ..cubicTo(29.4, 59.2, 38.4, 70.6, 50, 70.6)
      ..cubicTo(61.6, 70.6, 70.6, 59.2, 70.2, 42.5)
      ..lineTo(67, 43.5)
      ..lineTo(67, 49.4)
      ..cubicTo(66.6, 55.6, 62, 58.4, 57.4, 56.6)
      ..cubicTo(55.6, 55.8, 53.2, 55.2, 51.4, 55.5)
      ..quadraticBezierTo(50, 56.2, 48.6, 55.5)
      ..cubicTo(46.8, 55.2, 44.4, 55.8, 42.6, 56.6)
      ..cubicTo(38, 58.4, 33.4, 55.6, 33, 49.4)
      ..lineTo(33, 43.5)
      ..close();

/// The beard's far edge, along the jaw.
final Path _beardFarEdge =
    Path()
      ..moveTo(50, 70.6)
      ..cubicTo(61.6, 70.6, 70.6, 59.2, 70.2, 42.5);

final Paint _beardFill =
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(39, 54),
        38,
        // A warm dark brown (owner 2026-12-16: lighter, with his skin).
        const [Color(0xFF7A5642), Color(0xFF4A3024), Color(0xFF261811)],
        const [0, 0.42, 1],
      );
final Paint _beardRim = _line(_white, 2.2)
  ..shader = ui.Gradient.radial(const Offset(66, 62.5), 13, [
    _hairGlint.withValues(alpha: 0.4),
    _hairGlint.withValues(alpha: 0),
  ]);

/// Hair and beard as one shape: where the cut fades at the temples.
final Path _hairAndBeard = Path.combine(PathOperation.union, _hair, _beard);

/// Fine dots through [within], [step] apart and a little off their rows:
/// the close grain of short hair. Two lots, for the dots that catch the
/// light and the ones in shade. Worked out once.
(Float32List, Float32List) _grain(Path within, double step, int seed) {
  final box = within.getBounds();
  final lit = <double>[];
  final shaded = <double>[];
  var state = seed;
  double next() {
    state = state * 16807 % 2147483647;
    return state / 2147483647;
  }

  var row = 0;
  for (var y = box.top + step / 2; y < box.bottom; y += step * 0.87, row++) {
    for (
      var x = box.left + (row.isEven ? 0 : step / 2);
      x < box.right;
      x += step
    ) {
      final at = Offset(
        x + (next() - 0.5) * step * 0.7,
        y + (next() - 0.5) * step * 0.7,
      );
      final catches = next() < 0.5;
      if (!within.contains(at)) continue;
      (catches ? lit : shaded)
        ..add(at.dx)
        ..add(at.dy);
    }
  }
  return (Float32List.fromList(lit), Float32List.fromList(shaded));
}

final (Float32List, Float32List) _hairGrain = _grain(_hair, 1.05, 7);
final (Float32List, Float32List) _beardGrain = _grain(_beard, 1.1, 11);

/// The dots that catch the light: bright on the near side, faint on the
/// far one.
final Paint _grainLit = _line(_white, 0.36)
  ..shader = ui.Gradient.radial(
    const Offset(38, 26),
    46,
    [
      _hairGlint.withValues(alpha: 0.5),
      _hairGlint.withValues(alpha: 0.24),
      _hairGlint.withValues(alpha: 0.08),
    ],
    const [0, 0.5, 1],
  );
final Paint _grainShaded = _line(_hairDark.withValues(alpha: 0.45), 0.4);

void _bearded(Canvas canvas) {
  final skin = _beardedSkin;

  _bust(canvas, skin, gloss: 0.3);
  // The hair's slight shade on the forehead, close under the hairline.
  canvas
    ..save()
    ..clipPath(_head);
  _softLine(
    canvas,
    _hairline.shift(const Offset(0.1, 0.5)),
    skin.deep.withValues(alpha: 0.6),
    0.8,
  );
  canvas.restore();

  _features(canvas, skin, iris: _darkIris, cheek: 0.2, nose: 1.12);

  // The beard, with the jaw's roundness: lit on the near cheek, a little
  // light back on its far edge, a soft rise for the moustache.
  canvas
    ..drawPath(_beard, _beardFill)
    ..save()
    ..clipPath(_beard)
    ..drawPath(_beardFarEdge, _beardRim);
  _glow(canvas, 38.5, 60, 5, 8, _hairGlint.withValues(alpha: 0.3), turn: 0.45);
  _glow(
    canvas,
    45.4,
    57.3,
    3.6,
    1.3,
    _hairGlint.withValues(alpha: 0.36),
    turn: -0.12,
  );
  _glow(
    canvas,
    54.6,
    57.3,
    3.2,
    1.2,
    _hairGlint.withValues(alpha: 0.2),
    turn: 0.12,
  );
  canvas
    ..drawRawPoints(PointMode.points, _beardGrain.$1, _grainLit)
    ..drawRawPoints(PointMode.points, _beardGrain.$2, _grainShaded)
    ..restore();
  _grin(
    canvas,
    skin,
    lip: const Color(0xFF8C4C40),
    y: 59.4,
    half: 5.6,
    full: 1.6,
    upper: 0.7,
    // In the beard: no skin at its corners.
    dimples: false,
  );

  canvas
    ..drawPath(_hair, _hairFill)
    ..save()
    ..clipPath(_hair)
    ..drawPath(_hairFarEdge, _hairRim);
  // Its sheen: soft, as short hair's is.
  _glow(
    canvas,
    40.5,
    24,
    9,
    3.2,
    _hairGlint.withValues(alpha: 0.5),
    turn: -0.5,
  );
  _glow(canvas, 57, 22.4, 6, 1.8, _hairGlint.withValues(alpha: 0.2), turn: 0.2);
  // Down each temple it runs into the beard, as light or as dark as the
  // beard is there.
  _glow(canvas, 31.3, 46.4, 3.4, 4.6, const Color(0xFF362C31));
  _glow(canvas, 68.7, 46.4, 3.4, 4.6, const Color(0xFF181214));
  canvas
    ..drawRawPoints(PointMode.points, _hairGrain.$1, _grainLit)
    ..drawRawPoints(PointMode.points, _hairGrain.$2, _grainShaded)
    ..restore()
    // The taper: at each temple the cut fades toward the skin, and the
    // beard comes in again below it.
    ..save()
    ..clipPath(_hairAndBeard);
  _glow(canvas, 31.4, 44.8, 3.4, 6, skin.base.withValues(alpha: 0.55));
  _glow(canvas, 68.6, 44.8, 3.4, 6, skin.shade.withValues(alpha: 0.55));
  canvas.restore();

  _brows(
    canvas,
    skin,
    const Color(0xFF1B1416),
    _hairGlint,
    y: 39.6,
    width: 2.3,
  );
}

// The second man (owner 2026-12-16), unlike the first in every way that
// shows at a glance: fair, warm skin, thick brown hair lifted off the
// forehead and swept across, and no beard, only the shade of one.

final _Skin _sweptSkin = _Skin(
  glow: const Color(0xFFFFE7D2),
  light: const Color(0xFFF6D2B4),
  base: const Color(0xFFE9B994),
  shade: const Color(0xFFD09A76),
  deep: const Color(0xFFA56E50),
);

const Color _sweptGlint = Color(0xFFD2A078);
const Color _sweptLight = Color(0xFF86593C);
const Color _sweptMid = Color(0xFF583826);
const Color _sweptDeep = Color(0xFF382117);
const Color _sweptDark = Color(0xFF1F120B);

/// His hair: short and close at the sides, full on top, lifted off the
/// forehead and carried over to the far side.
final Path _sweptHair =
    Path()
      ..moveTo(30.6, 43.6)
      ..cubicTo(28.6, 38, 28.6, 31, 31, 25.6)
      ..cubicTo(32.6, 15.6, 40.5, 6.6, 50.5, 6.2)
      ..cubicTo(61.5, 5.8, 71.2, 13.6, 72.4, 25.4)
      ..cubicTo(73, 31.5, 71.6, 38, 69.6, 43.6)
      ..lineTo(67.1, 44.2)
      ..cubicTo(67.2, 40.5, 67.2, 37.2, 65.8, 34)
      ..cubicTo(64, 30, 59.5, 28.4, 54, 28.2)
      ..cubicTo(48, 28, 42.5, 28.4, 38.6, 30)
      ..cubicTo(35.4, 31.4, 33.8, 34, 33.7, 37.2)
      ..cubicTo(33.6, 40, 33.2, 42.2, 33.1, 44.2)
      ..close();

/// Its edge on the forehead, temple to temple.
final Path _sweptHairline =
    Path()
      ..moveTo(67.1, 44.2)
      ..cubicTo(67.2, 40.5, 67.2, 37.2, 65.8, 34)
      ..cubicTo(64, 30, 59.5, 28.4, 54, 28.2)
      ..cubicTo(48, 28, 42.5, 28.4, 38.6, 30)
      ..cubicTo(35.4, 31.4, 33.8, 34, 33.7, 37.2)
      ..cubicTo(33.6, 40, 33.2, 42.2, 33.1, 44.2);

/// Its far edge, where a little light comes back.
final Path _sweptFarEdge =
    Path()
      ..moveTo(50.5, 6.2)
      ..cubicTo(61.5, 5.8, 71.2, 13.6, 72.4, 25.4)
      ..cubicTo(73, 31.5, 71.6, 38, 69.6, 43.6);

/// The locks: up from the forehead and over to the far side, and the
/// short hair combed back above the near ear.
final List<Path> _sweptLocks = [
  Path()
    ..moveTo(38.5, 29.6)
    ..cubicTo(37, 20, 44, 11.5, 56, 9.5),
  Path()
    ..moveTo(44, 28.5)
    ..cubicTo(43.5, 21, 51, 15, 63.5, 13.5),
  Path()
    ..moveTo(50.5, 28.2)
    ..cubicTo(51, 23, 58, 19, 68.5, 19.5),
  Path()
    ..moveTo(57.5, 28.6)
    ..cubicTo(59, 25.5, 64, 23.6, 70.8, 25.8),
  Path()
    ..moveTo(31.4, 40)
    ..cubicTo(30.6, 34, 31.8, 28.6, 34.8, 24.2),
];

final Paint _sweptFill =
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(42, 13),
        42,
        const [_sweptLight, _sweptMid, _sweptDeep, _sweptDark],
        const [0, 0.3, 0.66, 1],
      );
final Paint _sweptRim = _line(_white, 2)
  ..shader = ui.Gradient.radial(const Offset(70.4, 22), 15, [
    _sweptGlint.withValues(alpha: 0.4),
    _sweptGlint.withValues(alpha: 0),
  ]);

void _swept(Canvas canvas) {
  final skin = _sweptSkin;

  _bust(canvas, skin, gloss: 0.44);
  canvas
    ..save()
    ..clipPath(_head);
  // The hair's shade on the forehead, close under its edge.
  _softLine(
    canvas,
    _sweptHairline.shift(const Offset(0.2, 0.7)),
    skin.deep.withValues(alpha: 0.55),
    0.9,
  );
  // A day's growth: the faint shade of a beard along the jaw and over
  // the lip, no more.
  _glow(canvas, 50, 67.5, 20, 8.5, const Color(0x38503A2E));
  _glow(canvas, 50, 56.3, 7.4, 1.9, const Color(0x24503A2E));
  canvas.restore();

  canvas
    ..drawPath(_sweptHair, _sweptFill)
    ..save()
    ..clipPath(_sweptHair)
    ..drawPath(_sweptFarEdge, _sweptRim);
  // Its far side, turning away; the short sides, closer to the skin.
  _glow(canvas, 73, 33, 7.5, 14, _sweptDark.withValues(alpha: 0.62));
  _glow(canvas, 30.6, 40.5, 3.2, 6, skin.shade.withValues(alpha: 0.3));
  _glow(canvas, 69.6, 40.5, 3.2, 6, skin.deep.withValues(alpha: 0.22));
  // Each lock: a soft furrow, and a little light on the ridge over it.
  for (final lock in _sweptLocks) {
    _softLine(canvas, lock, _sweptDark.withValues(alpha: 0.5), 1.5);
    canvas.drawPath(
      lock.shift(const Offset(-0.5, -1.5)),
      _line(_sweptGlint.withValues(alpha: 0.2), 0.7),
    );
  }
  // The sheen over the top of the sweep, and where it rolls up from the
  // forehead.
  _glow(
    canvas,
    45,
    12.6,
    11,
    3.6,
    _sweptGlint.withValues(alpha: 0.58),
    turn: -0.5,
  );
  _glow(
    canvas,
    46.5,
    24.4,
    7,
    2,
    _sweptGlint.withValues(alpha: 0.26),
    turn: -0.06,
  );
  canvas.restore();

  _brows(
    canvas,
    skin,
    const Color(0xFF45291B),
    _sweptGlint,
    y: 39.5,
    width: 2.3,
  );
  _features(canvas, skin, iris: _brownIris, cheek: 0.17, nose: 1.02);
  _grin(
    canvas,
    skin,
    lip: const Color(0xFFB9705F),
    y: 58.4,
    half: 6.2,
    full: 1.5,
    upper: 0.7,
  );
}
