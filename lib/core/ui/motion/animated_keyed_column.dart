import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'motion_tokens.dart';
import 'reduce_motion.dart';
import 'settle_in.dart';

/// A column whose children animate as the list changes: a new child grows
/// open and fades in, a removed one fades out while its space closes, and
/// a child that changes place glides from where it was to where it now is.
///
/// Children are matched across rebuilds by their keys, which must be unique.
/// Moves are worked out before the frame is drawn, from each child's last
/// height, so nothing flashes at its new place first. With reduce motion on,
/// every change lands at once.
///
/// Under an [AnimatedKeyedTravel], a child that leaves one column and turns
/// up in another (a plan pinned into the Pinned section) glides across
/// between them instead of closing in one and opening in the other.
///
/// Universal: knows nothing about what the children are.
class AnimatedKeyedColumn extends StatefulWidget {
  const AnimatedKeyedColumn({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.appear = false,
    this.cascadeIn = false,
    this.cascadeDelay = Duration.zero,
    this.cascadeStep,
    this.onEmptied,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;

  /// The children it first opens with grow in too (a section that appears
  /// in a list already on screen). Off: they are simply there.
  final bool appear;

  /// The children it first opens with settle in one after another (a fade
  /// and a small rise, as [Stagger]), without growing: a list arriving on
  /// screen. Children added later open as usual. Off: they are simply there.
  final bool cascadeIn;

  /// With [cascadeIn]: a pause before the first row moves, and (when set)
  /// how long after one row the next starts, so they arrive strictly one
  /// after another. Unset: all start together, each a little longer.
  final Duration cascadeDelay;
  final Duration? cascadeStep;

  /// Runs once it has nothing left to show: every child gone, after its
  /// close (at once with reduce motion), or none to begin with. A list that
  /// kept this column alive to close (an emptied section) drops it then.
  final VoidCallback? onEmptied;

  @override
  State<AnimatedKeyedColumn> createState() => _AnimatedKeyedColumnState();
}

class _Entry {
  _Entry(this.key, this.widget, {required this.presence, required this.move});

  final Key key;
  Widget widget;

  /// 0 = not there (or gone), 1 = fully open.
  final AnimationController presence;
  late final CurvedAnimation opening = CurvedAnimation(
    parent: presence,
    curve: kMakeRoomCurve,
    // Leaving: fast first, slowing in (owner 2026-12-04).
    reverseCurve: kLeaveRoomCurve,
  );

  /// 0 = at [from] (its old place), 1 = settled.
  final AnimationController move;
  Offset from = Offset.zero;
  bool leaving = false;

  /// Settles in over this long (one of the rows the column opened with,
  /// under [AnimatedKeyedColumn.cascadeIn]); null: no settle.
  Duration? cascade;

  /// How long its settle waits first (cascadeStep).
  Duration cascadeWait = Duration.zero;

  /// Measures the child at its full height (inside the size transition).
  final GlobalKey measure = GlobalKey();
  double height = 0;
  double width = 0;

  /// Arriving from another column under the same [AnimatedKeyedTravel]:
  /// its place there (followed while it closes), and how far its flight
  /// has got. Its copy in the overlay ([portal]) is what shows meanwhile.
  _Entry? flightFrom;

  /// Where it set off from when its old place is no longer laid out (a
  /// rebuilt row): taken by [AnimatedKeyedTravelState.capture].
  Rect? flightStart;

  /// Its place on screen (under a travel scope), while attached.
  RenderBox? box;

  /// Its last place, taken just before a change that rebuilds the row.
  Rect? captured;

  /// It went to another column: hidden here until it has closed, or until
  /// it is put back.
  bool departed = false;

  double flightWidth = 0;
  AnimationController? flight;
  final OverlayPortalController portal = OverlayPortalController();

  double get openHeight => height * presence.value;
  double translateY(double t) => from.dy * (1 - t);

  void dispose() {
    opening.dispose();
    presence.dispose();
    move.dispose();
    flight?.dispose();
  }
}

class _AnimatedKeyedColumnState extends State<AnimatedKeyedColumn> with TickerProviderStateMixin {
  late List<_Entry> _entries = [
    for (final (i, c) in widget.children.indexed)
      _create(c, shown: !widget.appear)
        // As [Stagger]: each a little longer, capped so a long list
        // doesn't keep arriving.
        ..cascade = !widget.cascadeIn
            ? null
            : widget.cascadeStep != null
                ? const Duration(milliseconds: 320)
                : const Duration(milliseconds: 260) + const Duration(milliseconds: 50) * (i < 8 ? i : 8)
        ..cascadeWait = widget.cascadeIn && widget.cascadeStep != null
            ? widget.cascadeDelay + widget.cascadeStep! * (i < 8 ? i : 8)
            : (widget.cascadeIn ? widget.cascadeDelay : Duration.zero),
  ];

  /// The [AnimatedKeyedTravel] above, if any (looked up once).
  _TravelRegistry? _travel;
  bool _joined = false;
  bool _disposed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_joined) return;
    _joined = true;
    _travel = context.getInheritedWidgetOfExactType<_TravelScope>()?.registry;
    final instant = reduceMotionOf(context);
    if (widget.appear) {
      for (final e in _entries) {
        instant ? e.presence.value = 1 : e.presence.forward();
      }
    }
    // A column that opens holding a child another column showed a moment
    // ago (a new Pinned section with the plan just pinned) flies it in.
    if (_travel != null && !instant) {
      for (final e in _entries) {
        _flyIn(e, attached: false);
      }
    }
    _reportIfEmpty();
  }

  void _reportIfEmpty() {
    if (widget.onEmptied == null || _entries.isNotEmpty) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _entries.isEmpty) widget.onEmptied?.call();
    });
  }

  /// Starts [e]'s flight if another column under the same travel scope
  /// shows it (or showed it, for a row rebuilt by the change). Any other
  /// flight of the same child stops: it now goes here.
  bool _flyIn(_Entry e, {required bool attached}) {
    final travel = _travel;
    final from = travel?.departure(e.key, this);
    if (travel == null || from == null) return false;
    travel.cancel(e.key);
    from.entry.departed = true;
    e.flight?.dispose();
    e
      ..flightFrom = from.entry
      ..flightStart = from.start
      ..flightWidth = from.width;
    final flight = e.flight = AnimationController(vsync: this, duration: kReorderDuration);
    flight.forward().whenCompleteOrCancel(() => _land(e, flight));
    travel.fly(e.key, e);
    if (!attached) {
      e.portal.show();
    } else {
      // Its overlay is already built: shown after this frame (never during
      // a build).
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_disposed && _entries.contains(e) && e.flight == flight && flight.isAnimating) e.portal.show();
      });
    }
    return true;
  }

  void _land(_Entry e, AnimationController flight) {
    if (e.flight != flight) return; // a newer flight took over
    _travel?.land(e.key, e);
    if (!_disposed && _entries.contains(e) && e.portal.isShowing) e.portal.hide();
  }

  _Entry _create(Widget child, {required bool shown}) {
    assert(child.key != null, 'AnimatedKeyedColumn children need keys');
    return _Entry(
      child.key!,
      child,
      presence: AnimationController(vsync: this, duration: kMakeRoomDuration, value: shown ? 1 : 0),
      move: AnimationController(vsync: this, duration: kReorderDuration, value: 1),
    );
  }

  @override
  void didUpdateWidget(AnimatedKeyedColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    final instant = reduceMotionOf(context);
    final old = _entries;

    // Where each child is on screen right now: its place in the column so
    // far, plus any move still in progress.
    final visualTop = <Key, double>{};
    var top = 0.0;
    for (final e in old) {
      visualTop[e.key] = top + e.translateY(kReorderCurve.transform(e.move.value));
      top += e.openHeight;
    }

    final byKey = {for (final e in old) e.key: e};
    final next = <_Entry>[];
    final created = <_Entry>{};
    for (final child in widget.children) {
      var e = byKey.remove(child.key);
      if (e == null) {
        e = _create(child, shown: instant);
        created.add(e);
        if (!instant) {
          e.presence.forward();
          if (_travel != null) _flyIn(e, attached: false);
        }
      } else {
        e.widget = child;
        if (e.leaving) {
          e.leaving = false; // put back (Undo) while it was leaving
          e.presence.forward();
        }
        if (e.departed) {
          // Put back while it was on its way elsewhere (pin, then unpin at
          // once): it flies back from wherever it went, never left hidden.
          e.departed = false;
          final back = _travel != null && !instant && _flyIn(e, attached: true);
          if (!back) _travel?.cancel(e.key);
        }
      }
      next.add(e);
    }

    // What's no longer listed leaves from where it was.
    for (final gone in byKey.values) {
      if (instant) {
        _travel?.forget(gone.key, this);
        gone.dispose();
        continue;
      }
      if (!gone.leaving) {
        gone.leaving = true;
        gone.presence.reverse().then((_) {
          if (!mounted || !gone.leaving) return;
          setState(() => _entries.remove(gone));
          _travel?.forget(gone.key, this);
          gone.dispose();
          if (_entries.isEmpty) widget.onEmptied?.call();
        });
      }
      final i = old.indexOf(gone);
      final before = old.take(i).toList().reversed.where(next.contains);
      next.insert(before.isEmpty ? 0 : next.indexOf(before.first) + 1, gone);
    }

    // Each child that stays glides from where it was to its new place.
    top = 0;
    for (final e in next) {
      final from = visualTop[e.key];
      if (!created.contains(e) && from != null && !instant && (from - top).abs() > 0.5) {
        e.from = Offset(0, from - top);
        e.move
          ..value = 0
          ..forward();
      } else if (instant || from == null) {
        e.from = Offset.zero;
        e.move.value = 1;
      }
      top += created.contains(e) ? 0 : e.openHeight;
    }
    _entries = next;
    if (instant) _reportIfEmpty();
  }

  /// Keeps each child's full height for working out the next move.
  void _remeasure() {
    for (final e in _entries) {
      final box = e.measure.currentContext?.findRenderObject();
      if (box is RenderBox && box.hasSize) {
        e.height = box.size.height;
        e.width = box.size.width;
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final e in _entries) {
      _travel?.forget(e.key, this);
      _travel?.land(e.key, e);
      e.dispose();
    }
    super.dispose();
  }

  /// [e]'s child as it sits in the column; under a travel scope, hidden
  /// while it (or its twin) is flying, with the flying copy in the overlay.
  Widget _slot(_Entry e) {
    final cascade = e.cascade;
    final child = KeyedSubtree(
      key: e.measure,
      // Kept round it after it has settled, so its state stays put.
      child: cascade == null ? e.widget : SettleIn(duration: cascade, delay: e.cascadeWait, child: e.widget),
    );
    final travel = _travel;
    if (travel == null) return child;
    // Only where it is now: a leaving or departed copy must not take the
    // key back from the column it went to.
    if (!e.leaving && !e.departed) travel.seen(e.key, this, e);
    return OverlayPortal(
      controller: e.portal,
      overlayChildBuilder: (context) {
        final flight = e.flight;
        final from = e.flightFrom;
        if (flight == null || from == null) return const SizedBox.shrink();
        return IgnorePointer(
          child: ExcludeSemantics(
            child: _Traveller(
              from: from,
              start: e.flightStart,
              width: e.flightWidth,
              slot: e,
              registry: travel,
              progress: flight,
              child: travel.decorate?.call(context, e.widget) ?? e.widget,
            ),
          ),
        );
      },
      child: _TravelHide(registry: travel, entry: e, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _remeasure();
    });
    return Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final e in _entries)
          KeyedSubtree(
            key: ObjectKey(e),
            child: AnimatedBuilder(
              animation: e.move,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, e.translateY(kReorderCurve.transform(e.move.value))),
                child: child,
              ),
              child: _Opening(
                factor: e.opening,
                child: FadeTransition(
                  opacity: e.presence,
                  // A frame of motion repaints only what moves or resizes,
                  // never every row of a long list.
                  child: RepaintBoundary(child: _slot(e)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A child opening or closing (as SizeTransition, from the top), clipped
/// only top and bottom and only while it moves: a card's outline and
/// shadow show in full beside it, and at rest it is not clipped at all.
class _Opening extends AnimatedWidget {
  const _Opening({required Animation<double> factor, required this.child}) : super(listenable: factor);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = (listenable as Animation<double>).value;
    return ClipRect(
      clipper: const _TopBottomClip(),
      clipBehavior: f >= 1 ? Clip.none : Clip.hardEdge,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        heightFactor: f < 0 ? 0 : f,
        child: child,
      ),
    );
  }
}

class _TopBottomClip extends CustomClipper<Rect> {
  const _TopBottomClip();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-1e5, 0, size.width + 1e5, size.height);

  @override
  bool shouldReclip(_TopBottomClip oldClipper) => false;
}

/// Lets children travel between the [AnimatedKeyedColumn]s under it: one
/// that leaves a column and turns up in another in the same change (a plan
/// pinned into the Pinned section, or unpinned back among its dates) glides
/// from its old place on screen to its new one, over the list, while its
/// old place closes and its new one opens. Wrap the scrolling list (not the
/// app bar): the flying copy stays inside it, under the screen's floating
/// button and snack bars.
///
/// With reduce motion, it lands at once (the columns do).
class AnimatedKeyedTravel extends StatefulWidget {
  const AnimatedKeyedTravel({super.key, required this.child, this.decorate});

  final Widget child;

  /// Dresses the flying copy (for example as a lifted card, when rows sit
  /// in a card that does not travel with them).
  final Widget Function(BuildContext context, Widget child)? decorate;

  @override
  State<AnimatedKeyedTravel> createState() => AnimatedKeyedTravelState();
}

class AnimatedKeyedTravelState extends State<AnimatedKeyedTravel> {
  final _registry = _TravelRegistry();

  /// Notes where every child is now, just before a change that rebuilds
  /// rows rather than moving them (a reordered list whose rows are keyed
  /// afresh): they still fly from there. Call outside a build (in the
  /// action itself); forgotten after the next frame.
  void capture() => _registry.capture();

  @override
  void dispose() {
    _registry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _registry.decorate = widget.decorate;
    return _TravelScope(
      registry: _registry,
      // Its own overlay: flying copies paint over the list only, below the
      // screen's floating button and snack bars.
      child: Overlay.wrap(child: _TravelArea(registry: _registry, child: widget.child)),
    );
  }
}

class _TravelScope extends InheritedWidget {
  const _TravelScope({required this.registry, required super.child});
  final _TravelRegistry registry;

  @override
  bool updateShouldNotify(_TravelScope oldWidget) => registry != oldWidget.registry;
}

/// Which column shows each child, and which children are flying. Notifies
/// when a flight starts or lands, so the places it left and lands in hide
/// and show again.
class _TravelRegistry extends ChangeNotifier {
  /// The travel area, while attached: flights are clipped to it.
  RenderBox? area;
  Widget Function(BuildContext, Widget)? decorate;

  final _seen = <Key, ({Object owner, _Entry entry})>{};
  final _flying = <Key, _Entry>{};

  void seen(Key key, Object owner, _Entry entry) => _seen[key] = (owner: owner, entry: entry);

  void forget(Key key, Object owner) {
    if (_seen[key]?.owner == owner) _seen.remove(key);
  }

  void capture() {
    final taken = <_Entry>[];
    for (final s in _seen.values) {
      final box = s.entry.box;
      if (box == null || !box.attached || !box.hasSize) continue;
      s.entry.captured = box.localToGlobal(Offset.zero) & box.size;
      taken.add(s.entry);
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      for (final e in taken) {
        e.captured = null;
      }
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  /// [key]'s place in another column than [asker], if it has one. Only
  /// the key: positions are read when painting, never during a build (a
  /// position taken by [capture] before the change is used as is).
  ({_Entry entry, double width, Rect? start})? departure(Key key, Object asker) {
    final s = _seen[key];
    if (s == null || s.owner == asker || s.entry.width == 0) return null;
    if (s.entry.box == null && s.entry.captured == null) return null;
    return (entry: s.entry, width: s.entry.width, start: s.entry.captured);
  }

  bool flying(Key key) => _flying.containsKey(key);

  bool _disposed = false;

  void fly(Key key, _Entry entry) {
    if (_disposed) return;
    _flying[key] = entry;
    notifyListeners();
  }

  /// Also when a flight is cut short (its column or the screen went).
  void land(Key key, _Entry entry) {
    if (_disposed || _flying[key] != entry) return;
    _flying.remove(key);
    notifyListeners();
  }

  /// Stops [key]'s flight, if any (it was put back, or goes elsewhere).
  void cancel(Key key) {
    if (_disposed) return;
    final e = _flying.remove(key);
    notifyListeners();
    e?.flight?.stop();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// The travel area's box, for clipping flights to it.
class _TravelArea extends SingleChildRenderObjectWidget {
  const _TravelArea({required this.registry, super.child});
  final _TravelRegistry registry;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTravelArea(registry);
}

class _RenderTravelArea extends RenderProxyBox {
  _RenderTravelArea(this._registry);
  final _TravelRegistry _registry;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _registry.area = this;
  }

  @override
  void detach() {
    if (_registry.area == this) _registry.area = null;
    super.detach();
  }
}

/// A child's place in its column, shown only while it is not flying and
/// has not gone to another column (then its old place closes empty). While
/// hidden it takes no taps and says nothing to a screen reader.
class _TravelHide extends SingleChildRenderObjectWidget {
  const _TravelHide({required this.registry, required this.entry, super.child});

  final _TravelRegistry registry;
  final _Entry entry;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTravelHide(registry, entry);

  @override
  void updateRenderObject(BuildContext context, _RenderTravelHide renderObject) => renderObject.entry = entry;
}

class _RenderTravelHide extends RenderProxyBox {
  _RenderTravelHide(this._registry, this._entry);

  final _TravelRegistry _registry;

  _Entry _entry;
  set entry(_Entry value) {
    if (value == _entry) return;
    if (_entry.box == this) _entry.box = null;
    _entry = value;
    if (attached) value.box = this;
    _changed();
  }

  bool get _hidden => _entry.departed || _registry.flying(_entry.key);

  void _changed() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _entry.box = this;
    _registry.addListener(_changed);
  }

  @override
  void detach() {
    _registry.removeListener(_changed);
    if (_entry.box == this) _entry.box = null;
    super.detach();
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !_hidden && super.hitTest(result, position: position);

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (!_hidden) super.visitChildrenForSemantics(visitor);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_hidden) return;
    super.paint(context, offset);
  }
}

/// The flying copy, in the travel overlay: from where the child was to
/// where its new place is right now (followed every frame, as the columns
/// open and close around it, never past it), clipped to the travel area.
class _Traveller extends SingleChildRenderObjectWidget {
  const _Traveller({
    required this.from,
    required this.start,
    required this.width,
    required this.slot,
    required this.registry,
    required this.progress,
    super.child,
  });

  final _Entry from;
  final Rect? start;

  /// Its width where it was (the same where it goes: one list).
  final double width;
  final _Entry slot;
  final _TravelRegistry registry;
  final Animation<double> progress;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTraveller(from, start, width, slot, registry, progress);

  @override
  void updateRenderObject(BuildContext context, _RenderTraveller renderObject) => renderObject
    ..from = from
    ..width = width
    ..slot = slot;
}

class _RenderTraveller extends RenderProxyBox {
  _RenderTraveller(this.from, this._from, this._width, this.slot, this.registry, this.progress);

  _Entry from;
  double _width;
  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  _Entry slot;
  final _TravelRegistry registry;
  final Animation<double> progress;

  /// Where it set off from, as last seen (its old place, while that is
  /// still there and closing; else where it was taken before the change).
  Rect? _from;

  /// Which way it goes (set on its first frame): it never passes its new
  /// place that way, even when that place is still settling.
  bool? _down;

  /// Where the copy was last painted, for hit tests and positions.
  Offset _at = Offset.zero;
  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    progress.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    progress.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  void performLayout() {
    child?.layout(BoxConstraints.tightFor(width: _width), parentUsesSize: false);
    size = constraints.biggest.isFinite ? constraints.biggest : constraints.smallest;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.translate(_at.dx, _at.dy);

  static Rect? _rectOf(RenderObject? box) {
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    final to = _rectOf(slot.box);
    final from = _from = _rectOf(this.from.box) ?? _from ?? to;
    if (child == null || to == null || from == null) return;
    final start = globalToLocal(from.topLeft);
    final end = globalToLocal(to.topLeft);
    final down = _down ??= end.dy >= start.dy;
    final at = Offset.lerp(start, end, kReorderCurve.transform(progress.value))!;
    _at = Offset(at.dx, down ? (at.dy < end.dy ? at.dy : end.dy) : (at.dy > end.dy ? at.dy : end.dy));
    final area = _rectOf(registry.area);
    final clip = area == null ? Offset.zero & size : globalToLocal(area.topLeft) & area.size;
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      clip,
      (context, offset) => context.paintChild(child, offset + _at),
      oldLayer: _clip.layer,
    );
  }
}
