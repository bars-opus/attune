import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_burst.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/feel/game_tile_paint.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_selection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How one tile of the board is drawn.
enum WordHuntTileLook { plain, selected, missed, word }

/// The first that holds: the word, the selection (under the finger, or
/// sent and not yet answered), a miss, plain.
WordHuntTileLook wordHuntTileLook(
  WordHuntCell cell, {
  List<WordHuntCell>? dragging,
  List<WordHuntCell>? sent,
  List<WordHuntCell>? missed,
  List<WordHuntCell>? word,
}) {
  if (word?.contains(cell) ?? false) return WordHuntTileLook.word;
  if ((dragging?.contains(cell) ?? false) || (sent?.contains(cell) ?? false)) {
    return WordHuntTileLook.selected;
  }
  if (missed?.contains(cell) ?? false) return WordHuntTileLook.missed;
  return WordHuntTileLook.plain;
}

/// The selection's yellow, and the find's burst.
const Color _selectedFace = Color(0xFFFFC53D);

/// The word's green: the game's colour.
const Color _wordFace = GameColors.wordHunt;

/// A tile's face for [look]. A selected face sits on its shadow, so its
/// shadow is never seen.
Color wordHuntTileFace(WordHuntTileLook look) => switch (look) {
  WordHuntTileLook.plain => GameTheme.tile,
  WordHuntTileLook.selected => _selectedFace,
  WordHuntTileLook.missed => GameTheme.mutedOnGround,
  WordHuntTileLook.word => _wordFace,
};

/// Where the tiles of a board of [pitch] (one cell's side) sit.
@immutable
class WordHuntTileMetrics {
  const WordHuntTileMetrics(this.pitch)
    : inset = pitch * 0.04,
      depth = pitch * 0.08,
      face = pitch - 2 * pitch * 0.04 - pitch * 0.08,
      radius = pitch * 0.2;

  final double pitch;
  final double inset;

  /// How far the shadow sits below the face; it sits [depth] *
  /// [GameTile.lean] to the right.
  final double depth;
  final double face;
  final double radius;

  double get letterSize => face * 0.62;

  /// The face, unpressed.
  Rect faceAt(int row, int col) =>
      Rect.fromLTWH(col * pitch + inset, row * pitch + inset, face, face);

  /// The cell a finger at [local] is over. The finger need not be on a
  /// face, and past an edge it holds the edge.
  WordHuntCell cellAt(Offset local) => WordHuntCell(
    (local.dy / pitch).floor().clamp(0, 9),
    (local.dx / pitch).floor().clamp(0, 9),
  );
}

/// The letter's style: [family] from the screen, so the board draws in the
/// app's font; never scaled with the text size, because the tile is not.
TextStyle wordHuntLetterStyle(double size, TextStyle family) => TextStyle(
  fontFamily: family.fontFamily,
  fontFamilyFallback: family.fontFamilyFallback,
  color: GameTheme.tileInk,
  fontSize: size,
  fontWeight: FontWeight.w800,
  height: 1.0,
);

/// One tile: [paintGameTile]'s two shapes, then its laid-out [letter]
/// centred on the face by its capital, which moves with the face when
/// [pressed].
void paintWordHuntTile(
  Canvas canvas,
  WordHuntTileMetrics metrics,
  int row,
  int col, {
  required Color face,
  bool pressed = false,
  TextPainter? letter,
  Offset shift = Offset.zero,
}) {
  final rect = metrics.faceAt(row, col).shift(shift);
  paintGameTile(
    canvas,
    rect,
    color: face,
    radius: metrics.radius,
    depth: metrics.depth,
    pressed: pressed ? 1 : 0,
  );
  if (letter == null) return;
  _paintLetter(canvas, metrics, rect, pressed: pressed, letter: letter);
}

/// How far a found word's green sits inside its white face: pitch * 0.07.
const double _rimShare = 0.07;

/// A found word's tile: the plain white tile, then the green face inset by
/// pitch * [_rimShare] on each side, then its letter. The white rim
/// keeps the tile's edge at 3:1 on the header's green, where a green face
/// would all but vanish; one extra fill, no layer or clip.
void _paintWordTile(
  Canvas canvas,
  WordHuntTileMetrics metrics,
  int row,
  int col, {
  TextPainter? letter,
  Offset shift = Offset.zero,
}) {
  paintWordHuntTile(canvas, metrics, row, col, face: GameTheme.tile, shift: shift);
  final rect = metrics.faceAt(row, col).shift(shift);
  final rim = metrics.pitch * _rimShare;
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      rect.deflate(rim),
      Radius.circular(math.max(0, metrics.radius - rim)),
    ),
    Paint()..color = _wordFace,
  );
  if (letter == null) return;
  _paintLetter(canvas, metrics, rect, pressed: false, letter: letter);
}

/// [letter] centred on the face [rect] by its capital, moved with the face
/// when [pressed].
void _paintLetter(
  Canvas canvas,
  WordHuntTileMetrics metrics,
  Rect rect, {
  required bool pressed,
  required TextPainter letter,
}) {
  final placed =
      pressed
          ? rect.shift(Offset(metrics.depth * GameTile.lean, metrics.depth))
          : rect;
  // Centred by the capital, not the text box: a capital is about 0.7 em
  // tall above the baseline (0.71 in Roboto, 0.70 in the iOS system font),
  // and the box's room for descenders would sit it high on the face.
  final baseline = letter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  letter.paint(
    canvas,
    Offset(
      placed.center.dx - letter.width / 2,
      placed.center.dy - baseline + 0.35 * metrics.letterSize,
    ),
  );
}

/// The game: a 10x10 of white letter tiles, painted on one canvas.
///
/// One pan detector, one painter inside a repaint boundary, one burst over
/// it. No tile is a widget; a screen reader's cells come from the painter.
class WordHuntTileBoard extends ConsumerStatefulWidget {
  const WordHuntTileBoard({
    super.key,
    required this.grid,
    required this.wordLength,
    this.onGuess,
    this.sent,
    this.missed,
    this.misses = 0,
    this.word,
    this.wordText,
    this.celebrate = 0,
  });

  /// Ten strings of ten letters.
  final List<String> grid;

  /// A selection stops at this length.
  final int wordLength;

  /// A released selection: from 2 to [wordLength] cells, first cell first.
  /// One shorter than the word is a miss on the phone and must never be
  /// sent to the server (it refuses it). Null: no touch, no cell nodes.
  final ValueChanged<List<WordHuntCell>>? onGuess;

  /// The last released guess not yet answered.
  final List<WordHuntCell>? sent;

  /// Marked each time [misses] goes up.
  final List<WordHuntCell>? missed;
  final int misses;

  /// The word's cells.
  final List<WordHuntCell>? word;

  /// For [WordHuntStrings.placementLabel(l)], with [word].
  final String? wordText;

  /// Raise to play the burst over [word].
  final int celebrate;

  /// Counts the letters laid out, so a test can see they are not laid out
  /// on every paint.
  @visibleForTesting
  static int debugLetterLayouts = 0;

  @override
  ConsumerState<WordHuntTileBoard> createState() => _WordHuntTileBoardState();
}

class _WordHuntTileBoardState extends ConsumerState<WordHuntTileBoard>
    with TickerProviderStateMixin {
  AppLocalizations get l => AppLocalizations.of(context)!;

  WordHuntSelection? _selection;
  (int, int)? _lockedDirection;
  int _lastLength = 0;

  /// The first letter tapped on the screen-reader path.
  WordHuntCell? _tapAnchor;

  /// The miss being shown, and its way back to plain: 0 is grey, 1 white.
  List<WordHuntCell>? _missShown;
  Timer? _missTimer;
  late final AnimationController _missFade = AnimationController(vsync: this)
    ..addStatusListener(_onMissFade);

  /// The head-shake "no" on a miss (owner 2026-12-14): the dragged tiles
  /// sway side to side as they go grey, damped, and the shake travels down
  /// the word letter by letter. Never under Reduce Motion.
  late final AnimationController _missShake = AnimationController(
    vsync: this,
    duration: GameMotion.burst,
  )..addListener(_feelShake);

  /// The shake's second beat has been felt: a "no" is two shakes of the
  /// head, so the phone taps once as it starts (the wrong sound) and once
  /// on the return swing.
  bool _shakeFelt = true;

  /// Where on the shake the second beat lands.
  static const double _shakeBeat = 0.4;

  /// The wave on a find (owner 2026-12-14): the word's tiles hop one after
  /// another along the word as the green lands, under the burst. Its length
  /// is set from the word when it starts. Never under Reduce Motion.
  late final AnimationController _findWave = AnimationController(
    vsync: this,
    duration: GameMotion.enter,
  )..addListener(_feelWave);

  /// Letters of the found word whose hop has been felt. The first is the
  /// screen's found sound; each after it ticks as it leaves the board, so
  /// the find ripples under the finger.
  int _hopsFelt = 0;

  void _feelShake() {
    if (_shakeFelt || _missShake.value < _shakeBeat) return;
    _shakeFelt = true;
    ref.read(gameFeedbackProvider).tick();
  }

  void _feelWave() {
    final letters = widget.word?.length ?? 0;
    final elapsed = _findWave.duration! * _findWave.value;
    final started = math.min(
      letters - 1,
      elapsed.inMicroseconds ~/ GameMotion.stagger.inMicroseconds,
    );
    while (_hopsFelt < started) {
      _hopsFelt++;
      ref.read(gameFeedbackProvider).tick();
    }
  }

  /// One laid-out letter per distinct letter, for one pitch and font. A
  /// new map when they are laid out again, so the painter sees the change.
  Map<String, TextPainter> _letters = {};
  double? _lettersPitch;
  String? _lettersFamily;
  List<String>? _lettersFallback;

  /// The finger the selection follows: the first down. Every other is
  /// ignored until it lifts.
  int? _pointer;
  Offset? _pointerAt;

  /// The pan has won its touch: from here the first finger's moves extend
  /// the selection, whichever finger the pan itself is following.
  bool _panWon = false;

  bool get _takesTouch => widget.onGuess != null;

  @override
  void didUpdateWidget(WordHuntTileBoard old) {
    super.didUpdateWidget(old);
    if (widget.misses > old.misses) {
      _showMiss();
      // Heard and felt whatever the motion setting: sound is not motion.
      ref.read(gameFeedbackProvider).fire(GameEvent.wrong);
      if (!MediaQuery.disableAnimationsOf(context)) {
        _shakeFelt = false;
        _missShake.forward(from: 0);
      }
    }
    if (widget.celebrate > old.celebrate &&
        !MediaQuery.disableAnimationsOf(context) &&
        (widget.word?.isNotEmpty ?? false)) {
      _findWave.duration =
          GameMotion.enter + GameMotion.stagger * (widget.word!.length - 1);
      _hopsFelt = 0;
      _findWave.forward(from: 0);
    }
    if (!_takesTouch) {
      // The listener has gone with the touch: no finger is followed now.
      _pointer = null;
      _pointerAt = null;
      _panWon = false;
    }
    if (!_takesTouch && (_selection != null || _tapAnchor != null)) {
      _selection = null;
      _lockedDirection = null;
      _tapAnchor = null;
    }
  }

  @override
  void dispose() {
    // A finger still down keeps sending its moves and its lift to the
    // listener it landed on: none is followed once the board has gone.
    _pointer = null;
    _pointerAt = null;
    _panWon = false;
    _missTimer?.cancel();
    _missFade.dispose();
    _missShake.dispose();
    _findWave.dispose();
    _disposeLetters();
    super.dispose();
  }

  void _disposeLetters() {
    for (final letter in _letters.values) {
      letter.dispose();
    }
    _letters.clear();
  }

  Map<String, TextPainter> _lettersFor(double pitch, TextStyle family) {
    // Keyed on what a letter is drawn with: the size and the font. The
    // colour or weight around the board (a theme fading) changes nothing.
    if (_lettersPitch != pitch ||
        _lettersFamily != family.fontFamily ||
        !listEquals(_lettersFallback, family.fontFamilyFallback)) {
      _disposeLetters();
      _letters = {};
      _lettersPitch = pitch;
      _lettersFamily = family.fontFamily;
      _lettersFallback = family.fontFamilyFallback;
    }
    // A letter already laid out at this size is looked up, not laid out:
    // only a new grid's new letters are.
    final style = wordHuntLetterStyle(
      WordHuntTileMetrics(pitch).letterSize,
      family,
    );
    for (final row in widget.grid) {
      for (final letter in row.split('')) {
        _letters.putIfAbsent(letter, () {
          WordHuntTileBoard.debugLetterLayouts++;
          return TextPainter(
            text: TextSpan(text: letter, style: style),
            textDirection: TextDirection.ltr,
            textScaler: TextScaler.noScaling,
          )..layout();
        });
      }
    }
    return _letters;
  }

  // ---- A miss: a state held for missShown, then back to plain.

  void _showMiss() {
    _missTimer?.cancel();
    _missFade.stop();
    _missFade.value = 0;
    _missShown = widget.missed;
    _missTimer = Timer(WordHuntTiming.missShown, _endMiss);
    unawaited(
      SemanticsService.announce(
        WordHuntStrings.missAnnounced(l),
        Directionality.of(context),
      ),
    );
  }

  void _endMiss() {
    if (!mounted) return;
    // Zero under reduce motion: plain at once, and nothing left to draw.
    _missFade.animateTo(1, duration: GameMotion.of(context, GameMotion.settle));
  }

  void _onMissFade(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    if (_missShown == null) return;
    setState(() => _missShown = null);
  }

  // ---- A drag.

  void _begin(WordHuntCell cell) {
    setState(() {
      _tapAnchor = null;
      _selection = WordHuntSelection.at(cell);
      _lockedDirection = null;
      _lastLength = 1;
    });
    ref.read(gameFeedbackProvider).fire(GameEvent.tap);
  }

  void _moveTo(WordHuntCell cell) {
    final selection = _selection;
    if (selection == null) return;

    final anchor = selection.anchor;
    final dRow = cell.row - anchor.row;
    final dCol = cell.col - anchor.col;

    // The direction locks two cells out and unlocks only back on the
    // anchor, so a wobble near a diagonal holds its line.
    if (dRow == 0 && dCol == 0) {
      _lockedDirection = null;
    } else if (_lockedDirection == null &&
        (dRow.abs() >= 2 || dCol.abs() >= 2)) {
      _lockedDirection = WordHuntSelection.nearestDirection(
        dRow: dRow,
        dCol: dCol,
      );
    }

    final next = WordHuntSelection.extend(
      anchor: anchor,
      target: cell,
      maxLength: widget.wordLength,
      lockedDirection: _lockedDirection,
    );
    if (next == selection) return;
    setState(() => _selection = next);

    // Once per letter entered, not per frame.
    if (next.length > _lastLength) {
      ref.read(gameFeedbackProvider).tick();
    }
    _lastLength = next.length;
  }

  void _release() {
    final selection = _selection;
    _drop();
    if (selection == null || selection.length < 2) return;
    widget.onGuess?.call(List<WordHuntCell>.unmodifiable(selection.cells));
  }

  // ---- The first finger, read from the pointer events themselves: the pan
  // follows whichever finger moved last, and a cancel arrives as its end.

  void _pointerDown(PointerDownEvent event) {
    if (!mounted || _pointer != null) return;
    _pointer = event.pointer;
    _pointerAt = event.localPosition;
  }

  void _pointerMove(PointerMoveEvent event, WordHuntTileMetrics metrics) {
    if (!mounted || event.pointer != _pointer) return;
    _pointerAt = event.localPosition;
    if (_panWon) _moveTo(metrics.cellAt(event.localPosition));
  }

  void _pointerUp(PointerUpEvent event) {
    if (!mounted || event.pointer != _pointer) return;
    _pointer = null;
    _pointerAt = null;
    _panWon = false;
    _release();
  }

  void _pointerCancel(PointerCancelEvent event) {
    if (!mounted || event.pointer != _pointer) return;
    _pointer = null;
    _pointerAt = null;
    _panWon = false;
    // Taken by the system: dropped, before the pan reports it as an end.
    _drop();
  }

  void _drop() {
    if (_selection == null && _lockedDirection == null) return;
    setState(() {
      _selection = null;
      _lockedDirection = null;
    });
  }

  // ---- The screen-reader path: the first letter, then the last.

  void _tapCell(WordHuntCell cell) {
    final onGuess = widget.onGuess;
    if (onGuess == null) return;
    final anchor = _tapAnchor;
    if (anchor == null) {
      setState(() {
        _tapAnchor = cell;
        _selection = WordHuntSelection.at(cell);
        _lockedDirection = null;
      });
      ref.read(gameFeedbackProvider).fire(GameEvent.tap);
      return;
    }
    final selection = WordHuntSelection.extend(
      anchor: anchor,
      target: cell,
      maxLength: widget.wordLength,
    );
    if (anchor != cell && selection.cells.last != cell) {
      // Off every line from the first letter, or further than the word is
      // long: not a guess the player made. Nothing is handed over, the
      // first letter stays marked, and what to do is said again.
      unawaited(
        SemanticsService.announce(
          WordHuntStrings.lastLetterHint(l),
          Directionality.of(context),
        ),
      );
      return;
    }
    setState(() {
      _tapAnchor = null;
      _selection = null;
    });
    if (anchor == cell || selection.length < 2) return;
    onGuess(List<WordHuntCell>.unmodifiable(selection.cells));
  }

  @override
  Widget build(BuildContext context) {
    final family = DefaultTextStyle.of(context).style;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = _sideOf(constraints);
        final metrics = WordHuntTileMetrics(side / 10);
        final letters = _lettersFor(metrics.pitch, family);
        final word = widget.word;
        final takesTouch = _takesTouch;

        final painter = _TilesPainter(
          grid: widget.grid,
          metrics: metrics,
          letters: letters,
          dragging: _selection?.cells,
          sent: widget.sent,
          missed: _missShown,
          word: word,
          missFade: _missFade,
          missShake: _missShake,
          findWave: _findWave,
          anchor: _tapAnchor,
          onTapCell: takesTouch ? _tapCell : null,
          l: AppLocalizations.of(context)!,
        );

        final burstAt =
            word == null || word.isEmpty
                ? Offset(side / 2, side / 2)
                : Rect.fromPoints(
                  metrics.faceAt(word.first.row, word.first.col).center,
                  metrics.faceAt(word.last.row, word.last.col).center,
                ).center;
        final burstSize = metrics.pitch * 4;

        final Widget tiles = RepaintBoundary(
          child: CustomPaint(painter: painter),
        );

        // One Stack whether or not the board takes touch: only the tiles
        // gain or lose the detector, so the burst keeps its State and plays
        // when a find locks the board in the same build.
        final board = Semantics(
          container: true,
          excludeSemantics: !takesTouch,
          label:
              !takesTouch &&
                      word != null &&
                      word.isNotEmpty &&
                      widget.wordText != null
                  ? WordHuntStrings.placementLabel(l, widget.wordText!, word)
                  : WordHuntStrings.gridLabel(l),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child:
                    takesTouch
                        ? Listener(
                          onPointerDown: _pointerDown,
                          onPointerMove: (e) => _pointerMove(e, metrics),
                          onPointerUp: _pointerUp,
                          onPointerCancel: _pointerCancel,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            // Begun on the finger going down, so the first
                            // cell is the one touched, not the one the finger
                            // is over once the pan is sure (about a cell on).
                            onPanDown:
                                (d) => _begin(metrics.cellAt(d.localPosition)),
                            // Won: the first finger's place, not the pan's,
                            // so a second finger does not move the selection.
                            onPanStart: (_) {
                              _panWon = true;
                              final at = _pointerAt;
                              if (at != null) _moveTo(metrics.cellAt(at));
                            },
                            onPanEnd: (_) {
                              _panWon = false;
                              _release();
                            },
                            onPanCancel: () {
                              _panWon = false;
                              _drop();
                            },
                            child: tiles,
                          ),
                        )
                        : tiles,
              ),
              Positioned(
                left: burstAt.dx - burstSize / 2,
                top: burstAt.dy - burstSize / 2,
                child: GameBurst(
                  count: widget.celebrate,
                  color: _selectedFace,
                  size: burstSize,
                ),
              ),
            ],
          ),
        );

        return SizedBox.square(dimension: side, child: board);
      },
    );
  }

  static double _sideOf(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    if (width.isFinite && height.isFinite) return math.min(width, height);
    if (width.isFinite) return width;
    if (height.isFinite) return height;
    return 0;
  }
}

class _TilesPainter extends CustomPainter {
  _TilesPainter({
    required this.grid,
    required this.metrics,
    required this.letters,
    required this.dragging,
    required this.sent,
    required this.missed,
    required this.word,
    required this.missFade,
    required this.missShake,
    required this.findWave,
    required this.anchor,
    required this.onTapCell,
    required this.l,
  }) : super(repaint: Listenable.merge([missFade, missShake, findWave]));

  final AppLocalizations l;
  final List<String> grid;
  final WordHuntTileMetrics metrics;
  final Map<String, TextPainter> letters;
  final List<WordHuntCell>? dragging;
  final List<WordHuntCell>? sent;
  final List<WordHuntCell>? missed;
  final List<WordHuntCell>? word;

  /// A miss's way back to plain: 0 grey, 1 white.
  final Animation<double> missFade;

  /// The head-shake on a miss and the hop along a found word. At rest (0
  /// or 1) neither moves a tile, so a still board paints exactly as before.
  final Animation<double> missShake;
  final Animation<double> findWave;

  /// How far the shake sways, as a share of a tile's pitch.
  static const double _sway = 0.09;

  /// How high a found tile hops, as a share of a tile's pitch.
  static const double _hop = 0.22;

  /// How far behind each letter's shake starts, as a share of the whole.
  static const double _lag = 0.12;

  /// Where [cell] is drawn right now: swaying in the head-shake, up in the
  /// word's hop, or in place.
  Offset _shiftOf(WordHuntCell cell) {
    final m = missed;
    final shake = missShake.value;
    if (m != null && shake > 0 && shake < 1) {
      final i = m.indexOf(cell);
      if (i >= 0) {
        // Each letter runs the same damped sway, a lag after the one
        // before, so the "no" travels down the word the finger drew.
        final n = m.length;
        final t = ((shake * (1 + _lag * (n - 1))) - _lag * i).clamp(0.0, 1.0);
        final sway = math.sin(t * 2 * math.pi * 2.5) * (1 - t);
        return Offset(metrics.pitch * _sway * sway, 0);
      }
    }
    final w = word;
    final wave = findWave.value;
    if (w != null && wave > 0 && wave < 1) {
      final i = w.indexOf(cell);
      if (i >= 0) {
        // One hop per letter, each a stagger after the one before: up fast,
        // down soft (the ease is in the hop's own time).
        final total =
            GameMotion.enter.inMicroseconds +
            GameMotion.stagger.inMicroseconds * (w.length - 1);
        final start = GameMotion.stagger.inMicroseconds * i / total;
        final span = GameMotion.enter.inMicroseconds / total;
        final t = ((wave - start) / span).clamp(0.0, 1.0);
        final hop = math.sin(math.pi * Curves.easeOutCubic.transform(t));
        return Offset(0, -metrics.pitch * _hop * hop);
      }
    }
    return Offset.zero;
  }

  final WordHuntCell? anchor;

  /// Null: no cell nodes.
  final ValueChanged<WordHuntCell>? onTapCell;

  @override
  void paint(Canvas canvas, Size size) {
    if (metrics.pitch <= 0) return;
    for (var row = 0; row < 10 && row < grid.length; row++) {
      final line = grid[row];
      for (var col = 0; col < 10 && col < line.length; col++) {
        final cell = WordHuntCell(row, col);
        final look = wordHuntTileLook(
          cell,
          dragging: dragging,
          sent: sent,
          missed: missed,
          word: word,
        );
        final shift = _shiftOf(cell);
        if (look == WordHuntTileLook.word) {
          _paintWordTile(
            canvas,
            metrics,
            row,
            col,
            letter: letters[line[col]],
            shift: shift,
          );
          continue;
        }
        final face =
            look == WordHuntTileLook.missed
                ? Color.lerp(
                  GameTheme.mutedOnGround,
                  GameTheme.tile,
                  missFade.value,
                )!
                : wordHuntTileFace(look);
        paintWordHuntTile(
          canvas,
          metrics,
          row,
          col,
          face: face,
          pressed: look == WordHuntTileLook.selected,
          letter: letters[line[col]],
          shift: shift,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TilesPainter old) =>
      old.l != l ||
      !listEquals(old.grid, grid) ||
      old.metrics.pitch != metrics.pitch ||
      !identical(old.letters, letters) ||
      !listEquals(old.dragging, dragging) ||
      !listEquals(old.sent, sent) ||
      !listEquals(old.missed, missed) ||
      !listEquals(old.word, word);

  @override
  SemanticsBuilderCallback? get semanticsBuilder {
    final onTap = onTapCell;
    if (onTap == null) return null;
    return (size) => [
      for (var row = 0; row < 10 && row < grid.length; row++)
        for (var col = 0; col < 10 && col < grid[row].length; col++)
          CustomPainterSemantics(
            rect: Rect.fromLTWH(
              col * metrics.pitch,
              row * metrics.pitch,
              metrics.pitch,
              metrics.pitch,
            ),
            properties: SemanticsProperties(
              label: WordHuntStrings.cellLabel(l, 
                grid[row][col],
                row + 1,
                col + 1,
              ),
              button: true,
              selected: anchor == WordHuntCell(row, col),
              hint:
                  anchor == null
                      ? WordHuntStrings.firstLetterHint(l)
                      : WordHuntStrings.lastLetterHint(l),
              textDirection: TextDirection.ltr,
              onTap: () => onTap(WordHuntCell(row, col)),
            ),
          ),
    ];
  }

  @override
  bool shouldRebuildSemantics(_TilesPainter old) =>
      !listEquals(old.grid, grid) ||
      old.metrics.pitch != metrics.pitch ||
      old.anchor != anchor ||
      (old.onTapCell == null) != (onTapCell == null);
}
