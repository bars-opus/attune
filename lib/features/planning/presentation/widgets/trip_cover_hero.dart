// A Trips plan's cover (owner 2026-12-07, after a "Photo Tour" listing
// reference): the Cover's photos edge to edge at the top, under the app
// bar's floating buttons, then a curved sheet holding the plan's title and
// pills. Several photos swipe. A camera button adds or removes them.
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/glass/glass_buttons.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/core/utils/location/map_launcher_helper.dart';
import 'package:attune/core/widgets/photo_source_sheet.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_models.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import 'photo_block_view.dart';

/// The cover's share of the screen's height (owner 2026-12-07: about 45%,
/// as the reference, so the trip's content isn't pushed too far down).
const double tripCoverShare = 0.45;

/// How far the sheet's rounded top rides up over the photo.
const double tripCoverSheetRadius = 28;

/// A Trips page's cover: on every Trips plan and template (owner
/// 2026-12-07). [block] is its first photo block, null when the couple
/// removed it (the camera makes a new one); [readOnly] on a template.
typedef PlanningTripCover = ({PlanningBlock? block, bool readOnly});

/// The cover for a Trips page; null for any other category.
PlanningTripCover? planningTripCover(
  PlanningEntryDetail d, {
  required String? templateKey,
}) {
  if (templateKey != 'trips') return null;
  // The block titled Cover, else the first photo block (review fix
  // 2026-12-07: another photo block moved above it isn't the cover).
  final photos = d.blocks.where((b) => b.type == PlanningBlockType.photo);
  return (
    block: photos.where((b) => b.title == 'Cover').firstOrNull ?? photos.firstOrNull,
    readOnly: d.entry.isTemplate,
  );
}

/// Where "See on map" goes: the Trips plan's Destination once it has a
/// place, else its first place block that has one.
PlanningPlace? planningTripPlace(PlanningEntryDetail d) {
  final places = [
    for (final b in d.blocks)
      if (b.place != null) b,
  ];
  final destination = places.where((b) => b.title == 'Destination');
  return (destination.firstOrNull ?? places.firstOrNull)?.place;
}

/// The cover's height on this screen.
double tripCoverHeight(BuildContext context) =>
    (MediaQuery.sizeOf(context).height * tripCoverShare).clamp(260.0, 560.0);

/// Opens the trip's place in a maps app. A hook for tests.
@visibleForTesting
Future<void> Function(PlanningPlace place) tripCoverOpenMaps =
    (place) => MapLauncherHelper.openMapLocation(
      lat: place.lat,
      lng: place.lng,
      address: place.address ?? place.name,
      label: place.name,
    );

class TripCoverHero extends ConsumerStatefulWidget {
  const TripCoverHero({
    super.key,
    required this.args,
    required this.block,
    required this.sheet,
    this.readOnly = false,
    this.place,
    this.scroll,
  });

  final PlanningEntryArgs args;

  /// The Cover photo block; null once removed: the camera adds a new one.
  final PlanningBlock? block;

  /// A template: shown as a trip looks, with no camera.
  final bool readOnly;

  /// What sits on the curved sheet: the title and pills.
  final Widget sheet;

  /// The trip's place: "See on map" shows once there is one.
  final PlanningPlace? place;

  /// The plan's list: pulled down past its top, the photo stretches to fill
  /// the gap instead of showing the page behind it.
  final ScrollController? scroll;

  @override
  ConsumerState<TripCoverHero> createState() => _TripCoverHeroState();
}

enum _CoverMenu { add, link, remove }

class _TripCoverHeroState extends ConsumerState<TripCoverHero> {
  final _pages = PageController();
  int _index = 0;
  bool _busy = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(VoidCallback busy) action) async {
    try {
      await action(() {
        if (mounted) setState(() => _busy = true);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The Cover to add to: this one, else a new one made now (the couple
  /// removed theirs). Null when that fails (already said why).
  Future<PlanningBlock?> _cover() async {
    final block = widget.block;
    if (block != null) return block;
    try {
      return await ref
          .read(planningEntryProvider(widget.args).notifier)
          .addBlock(PlanningBlockType.photo, payload: {'title': 'Cover'});
    } catch (e) {
      if (mounted) showPlanningError(context, e);
      return null;
    }
  }

  final _cameraKey = GlobalKey();

  Future<void> _menu(_CoverMenu m) async {
    final paths = widget.block?.photoPaths ?? const <String>[];
    switch (m) {
      case _CoverMenu.add:
        await _run((busy) async {
          if (widget.block == null) busy();
          final block = await _cover();
          if (block == null || !mounted) return;
          await addPlanningPhotos(
            context,
            ref,
            widget.args,
            block,
            onBusy: (_, __) => busy(),
            // The source menu grows from the same camera button.
            anchor: _cameraKey.currentContext == null ? null : globalRectOf(_cameraKey.currentContext!),
          );
        });
      case _CoverMenu.link:
        // A removed Cover comes back first, even if the link is then
        // cancelled: an empty Cover is just the trip's blank cover.
        await _run((busy) async {
          final block = await _cover();
          if (block == null || !mounted) return;
          await addPlanningPhotoFromLink(
            context,
            ref,
            widget.args,
            block,
            onBusy: busy,
          );
        });
      case _CoverMenu.remove:
        final block = widget.block;
        if (block == null || paths.isEmpty) return;
        final i = _index.clamp(0, paths.length - 1);
        await removePlanningPhoto(
          context,
          ref,
          widget.args,
          block.id,
          paths[i],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final paths = widget.block?.photoPaths ?? const <String>[];
    final media = MediaQuery.of(context);
    final scheme = Theme.of(context).colorScheme;
    final height = tripCoverHeight(context);
    final place = widget.place;
    final index = paths.isEmpty ? 0 : _index.clamp(0, paths.length - 1);
    return LayoutBuilder(
      builder: (context, box) {
        // The list's own width; the cover and sheet run the screen's whole
        // width, and the sheet's content lines up with the blocks below.
        final screen = media.size.width;
        final side = ((screen - box.maxWidth) / 2).clamp(0.0, double.infinity);
        return PlanningFullBleed(
          width: screen,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              PlanningCoverStretch(
                scroll: widget.scroll,
                top: 0,
                height: height,
                child:
                    paths.isEmpty
                        // No photo yet: a grey blank; the camera adds one.
                        ? Semantics(
                          label: l.planning_tripCoverNone,
                          child: ColoredBox(
                            key: const ValueKey('trip-cover-blank'),
                            color: scheme.surfaceContainerHighest,
                          ),
                        )
                        : Semantics(
                          label:
                              paths.length == 1
                                  ? l.planning_tripCoverOne
                                  : l.planning_tripCoverMany(
                                    index + 1,
                                    paths.length,
                                  ),
                          child: PageView.builder(
                            key: const ValueKey('trip-cover-pages'),
                            controller: _pages,
                            itemCount: paths.length,
                            onPageChanged: (i) => setState(() => _index = i),
                            itemBuilder:
                                (_, i) => GestureDetector(
                                  onTap:
                                      () => openPlanningPhotos(
                                        context,
                                        widget.args,
                                        widget.block!,
                                        i,
                                      ),
                                  // A video's poster, never the file (102700).
                                  child: PlanningStoredImage(
                                    path: planningPosterPath(paths[i]),
                                    borderRadius: BorderRadius.zero,
                                  ),
                                ),
                          ),
                        ),
              ),
              // A soft shade at the top: the time and the floating buttons
              // stay readable on a bright photo.
              PlanningCoverStretch(
                scroll: widget.scroll,
                top: 0,
                height: media.padding.top + kToolbarHeight + Spacing.xl,
                grow: false,
                child: const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x73000000), Color(0x00000000)],
                      ),
                    ),
                  ),
                ),
              ),
              // The sheet: its rounded top over the photo's foot.
              Padding(
                padding: EdgeInsets.only(top: height - tripCoverSheetRadius),
                child: DecoratedBox(
                  key: const ValueKey('trip-cover-sheet'),
                  decoration: BoxDecoration(
                    // The app's neutral, so the sheet runs on into the page.
                    color: scheme.neutral,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(tripCoverSheetRadius),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      side + Spacing.md,
                      Spacing.md,
                      side + Spacing.md,
                      Spacing.sm,
                    ),
                    child: widget.sheet,
                  ),
                ),
              ),
              if (paths.length > 1)
                Positioned(
                  left: side + Spacing.md,
                  top: height - tripCoverSheetRadius - Spacing.md - 28,
                  child: ExcludeSemantics(
                    child: Container(
                      key: const ValueKey('trip-cover-counter'),
                      height: 28,
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.smMd,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0x8A000000),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${index + 1} / ${paths.length}',
                        style: Theme.of(
                          context,
                        ).textTheme.labelMedium?.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              // "See on map" where a listing's "Photo tour" sits, then the
              // camera: add from the phone or a link, or remove this one.
              Positioned(
                right: side + Spacing.md,
                top: height - tripCoverSheetRadius - Spacing.md - 44,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (place != null) ...[
                      GlassCapsuleButton(
                        key: const ValueKey('trip-cover-map'),
                        label: l.planning_tripCoverSeeOnMap,
                        icon: Icons.map_outlined,
                        onPressed: () => tripCoverOpenMaps(place),
                      ),
                      if (!widget.readOnly) const SizedBox(width: Spacing.sm),
                    ],
                    // A template is looked at, not changed: no camera.
                    if (!widget.readOnly)
                      SizedBox.square(
                        dimension: 44,
                        // Busy (adding or removing): the camera dims and
                        // waits; a bar on the sheet shows the work.
                        child: IgnorePointer(
                          ignoring: _busy,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 150),
                            opacity: _busy ? 0.5 : 1,
                            child: GlassMenuButton<_CoverMenu>(
                              key: _cameraKey,
                              tooltip: l.planning_tripCoverEdit,
                              circleIcon: Icons.photo_camera_outlined,
                              onSelected: _menu,
                              itemBuilder:
                                  (_) => [
                                    if (paths.length < 10) ...[
                                      GlassMenuItem(
                                        value: _CoverMenu.add,
                                        label: l.planning_tripCoverAddPhotos,
                                      ),
                                      GlassMenuItem(
                                        value: _CoverMenu.link,
                                        label: l.planning_tripCoverAddFromLink,
                                      ),
                                    ],
                                    if (paths.isNotEmpty)
                                      GlassMenuItem(
                                        value: _CoverMenu.remove,
                                        label: l.planning_tripCoverRemove,
                                        destructive: true,
                                        dividerAbove: true,
                                      ),
                                  ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Work under way on the cover: a thin bar at the sheet's top,
              // as the photo block shows an upload (no spinner here).
              if (_busy)
                Positioned(
                  key: const ValueKey('trip-cover-busy'),
                  left: side + tripCoverSheetRadius,
                  right: side + tripCoverSheetRadius,
                  top: height - tripCoverSheetRadius + Spacing.xs,
                  child: const ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                    child: LinearProgressIndicator(minHeight: 3),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Lays [child] out [width] wide — wider than the list row it sits in —
/// centred on the row, so a cover runs edge to edge while the list keeps
/// its side padding. Its height is the child's.
class PlanningFullBleed extends SingleChildRenderObjectWidget {
  const PlanningFullBleed({super.key, required this.width, super.child});

  final double width;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderPlanningFullBleed(width);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPlanningFullBleed renderObject,
  ) => renderObject.width = width;
}

class RenderPlanningFullBleed extends RenderProxyBox {
  RenderPlanningFullBleed(this._width);

  double _width;
  set width(double v) {
    if (v == _width) return;
    _width = v;
    markNeedsLayout();
  }

  double get _dx => (size.width - _width) / 2;

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    final w = _width < constraints.maxWidth ? constraints.maxWidth : _width;
    c.layout(
      BoxConstraints(
        minWidth: w,
        maxWidth: w,
        maxHeight: constraints.maxHeight,
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(Size(constraints.maxWidth, c.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c != null) context.paintChild(c, offset + Offset(_dx, 0));
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translate(_dx);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final c = child;
    if (c == null) return false;
    return result.addWithPaintOffset(
      offset: Offset(_dx, 0),
      position: position,
      hitTest:
          (result, transformed) => c.hitTest(result, position: transformed),
    );
  }
}

/// A layer pinned to the cover's top: while the list is pulled down past its
/// top, it rides up to the screen's top and (with [grow]) grows to fill.
/// Shared by the Trips and Date nights covers.
class PlanningCoverStretch extends StatelessWidget {
  const PlanningCoverStretch({
    super.key,
    required this.scroll,
    required this.top,
    required this.height,
    required this.child,
    this.grow = true,
  });

  final ScrollController? scroll;
  final double top;
  final double height;
  final bool grow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scroll = this.scroll;
    if (scroll == null) {
      return Positioned(
        top: top,
        left: 0,
        right: 0,
        height: height,
        child: child,
      );
    }
    return ListenableBuilder(
      listenable: scroll,
      child: child,
      builder: (context, child) {
        final pull =
            scroll.hasClients && scroll.positions.length == 1
                ? (-scroll.offset).clamp(0.0, double.infinity)
                : 0.0;
        return Positioned(
          top: top - pull,
          left: 0,
          right: 0,
          height: grow ? height + pull : height,
          child: child!,
        );
      },
    );
  }
}

/// The plan's bar over a cover: see-through, white clock and title, while
/// the photo is under it; solid once the sheet scrolls up to it, so the
/// title and buttons never sit on the plan's text.
class TripCoverAppBar extends StatefulWidget implements PreferredSizeWidget {
  const TripCoverAppBar({
    super.key,
    required this.scroll,
    required this.enabled,
    required this.builder,
    this.coverHeight = tripCoverHeight,
  });

  /// The cover's height (Trips' by default; a Date nights cover is shorter).
  final double Function(BuildContext) coverHeight;

  final ScrollController scroll;

  /// False: no cover; always the plain bar.
  final bool enabled;

  /// The bar, [overCover] true while it floats on the photo.
  final PreferredSizeWidget Function(bool overCover) builder;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<TripCoverAppBar> createState() => _TripCoverAppBarState();
}

class _TripCoverAppBarState extends State<TripCoverAppBar> {
  bool _overCover = true;

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_check);
  }

  @override
  void didUpdateWidget(TripCoverAppBar old) {
    super.didUpdateWidget(old);
    if (old.scroll != widget.scroll) {
      old.scroll.removeListener(_check);
      widget.scroll.addListener(_check);
    }
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_check);
    super.dispose();
  }

  void _check() {
    final s = widget.scroll;
    if (!s.hasClients || s.positions.length != 1) return;
    // Solid once the sheet's top reaches the bar's foot.
    final under =
        widget.coverHeight(context) -
        tripCoverSheetRadius -
        MediaQuery.paddingOf(context).top -
        kToolbarHeight;
    final over = s.offset < under;
    if (over != _overCover) setState(() => _overCover = over);
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(widget.enabled && _overCover);
}
