// An Events plan's cover (owner 2026-12-08: first drawn for Date nights,
// "lets use this for events instead, it fits that more"): as Trips' cover,
// edge to edge under the floating app bar with the page's curved sheet over
// its foot, but painted rather than photographed: a glow in the kind's
// colour (a wedding violet, a birthday amber, an anniversary rose…), a few
// large faint copies of its icon drifting across it, and in the middle the
// icon in a frosted circle, gently floating, with the event's name under it
// (its title: tap to rename) and its kind (tap to change). Reduce motion:
// all still.
import 'dart:math' as math;

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_event_type.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import 'planning_event_type_grid.dart';
import 'trip_cover_hero.dart';

/// The cover's share of the screen's height: shorter than a trip's photo
/// (30% lower than first drawn, then a little taller so the kind clears
/// the sheet, owner 2026-12-08).
const double eventCoverShare = 0.28;

/// The cover's height on this screen.
double eventCoverHeight(BuildContext context) =>
    (MediaQuery.sizeOf(context).height * eventCoverShare).clamp(186.0, 342.0);

/// The app bar's round buttons and their margin, each side.
const double _clearOfButtons = 72;

/// Every Events plan has a cover (not the category's template).
bool planningHasEventCover(
  PlanningEntryDetail d, {
  required String? templateKey,
}) => templateKey == 'events' && !d.entry.isTemplate;

class PlanningEventCover extends ConsumerStatefulWidget {
  const PlanningEventCover({
    super.key,
    required this.args,
    required this.entry,
    required this.scroll,
    required this.sheet,
  });

  final PlanningEntryArgs args;
  final PlanningEntry entry;
  final ScrollController? scroll;

  /// What sits on the curved sheet: the pills (the title is on the cover).
  final Widget sheet;

  @override
  ConsumerState<PlanningEventCover> createState() =>
      _PlanningEventCoverState();
}

class _PlanningEventCoverState extends ConsumerState<PlanningEventCover>
    with SingleTickerProviderStateMixin {
  // A slow loop, twice, then at rest: the icon floats, the faint icons
  // drift (not forever: no endless work on an open plan).
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _loop.stop();
      _loop.value = 0;
    } else if (!_loop.isAnimating && _loop.value == 0) {
      _loop.repeat(count: 2);
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  Future<void> _rename() async {
    final title = await askPlanningText(
      context,
      title: 'Rename',
      label: 'Title',
      initial: widget.entry.title,
      maxLength: 120,
    );
    final t = title?.trim();
    if (t == null || t.isEmpty || t == widget.entry.title || !mounted) return;
    try {
      await ref.read(planningEntryProvider(widget.args).notifier).rename(t);
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  /// The kind, from the same tiles as the New plan sheet.
  Future<void> _changeKind() async {
    final now = PlanningEventType.of(widget.entry.eventType);
    final picked = await showPlanningEventTypeSheet(context, selected: now);
    if (picked == null || picked == now || !mounted) return;
    try {
      await ref
          .read(planningEntryProvider(widget.args).notifier)
          .setEventType(picked.key);
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final height = eventCoverHeight(context);
    final title = widget.entry.title;
    final look = planningEventLook(widget.entry.eventType);
    final kind = PlanningEventType.of(widget.entry.eventType);
    // The light scheme's primary: deep enough for white, in either theme.
    final deep = planningTextTone(look.color, Brightness.light);
    final soft = planningTone(context, look.color).container;
    return LayoutBuilder(
      builder: (context, box) {
        final screen = media.size.width;
        final side = ((screen - box.maxWidth) / 2).clamp(0.0, double.infinity);
        return PlanningFullBleed(
          width: screen,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // The glow: deep at the top (the clock and buttons stay
              // readable), soft where the sheet meets it.
              PlanningCoverStretch(
                scroll: widget.scroll,
                top: 0,
                height: height,
                child: DecoratedBox(
                  key: const ValueKey('event-cover-glow'),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [deep, Color.lerp(deep, soft, 0.55)!],
                    ),
                  ),
                  child: ExcludeSemantics(
                    child: ClipRect(
                      child: AnimatedBuilder(
                        animation: _loop,
                        builder:
                            (context, _) => CustomPaint(
                              painter: _DriftingIcons(
                                icon: look.icon,
                                color: Colors.white.withValues(alpha: 0.10),
                                t: _loop.value,
                              ),
                            ),
                      ),
                    ),
                  ),
                ),
              ),
              // The name and the kind, centred in the space under the bar
              // (no centre icon, owner 2026-12-08: the faint icons carry it).
              PlanningCoverStretch(
                scroll: widget.scroll,
                top: 0,
                height: height,
                grow: false,
                child: Padding(
                  // From under the clock, clear of the back and menu
                  // circles either side: the shorter cover needs the room.
                  padding: EdgeInsets.fromLTRB(
                    side + _clearOfButtons,
                    media.padding.top,
                    side + _clearOfButtons,
                    tripCoverSheetRadius,
                  ),
                  // A little above the middle (owner 2026-12-08), with the
                  // whole space to grow in, so the text isn't shrunk.
                  child: Align(
                    alignment: const Alignment(0, -0.8),
                    // A long name or large text scales down, never spills.
                    child: _FitDown(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            button: true,
                            header: true,
                            hint: 'Rename',
                            child: GestureDetector(
                              key: const ValueKey('event-cover-title'),
                              behavior: HitTestBehavior.opaque,
                              onTap: _rename,
                              child: Text(
                                title,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.displaySmall?.copyWith(
                                  fontSize: 40,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x33000000),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: Spacing.sm),
                          // The kind, on a frosted pill: tap to change.
                          Semantics(
                            button: true,
                            hint: 'Change the kind of event',
                            child: Material(
                              key: const ValueKey('event-cover-kind'),
                              color: Colors.white.withValues(alpha: 0.18),
                              shape: const StadiumBorder(),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: _changeKind,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: Spacing.md,
                                    vertical: Spacing.xs + 2,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          kind?.label ?? 'What kind of event?',
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Icon(
                                        Icons.expand_more_rounded,
                                        size: 22,
                                        color: Colors.white.withValues(
                                          alpha: 0.85,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // The sheet: its rounded top over the glow's foot.
              Padding(
                padding: EdgeInsets.only(top: height - tripCoverSheetRadius),
                child: DecoratedBox(
                  key: const ValueKey('event-cover-sheet'),
                  decoration: BoxDecoration(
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
            ],
          ),
        );
      },
    );
  }
}

/// [child] at the space's width, scaled down (never up) to fit its height.
class _FitDown extends StatelessWidget {
  const _FitDown({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder:
        (context, box) => FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(width: box.maxWidth, child: child),
        ),
  );
}

/// A few large, faint copies of the kind's icon, scattered and slowly
/// drifting ([t] 0..1 is one loop).
class _DriftingIcons extends CustomPainter {
  _DriftingIcons({required this.icon, required this.color, required this.t});

  final IconData icon;
  final Color color;
  final double t;

  // Where each sits (share of width, height), its size and its turn.
  static const _spots = [
    (0.10, 0.30, 64.0, -0.35),
    (0.86, 0.22, 84.0, 0.30),
    (0.20, 0.82, 72.0, 0.20),
    (0.92, 0.78, 56.0, -0.25),
    (0.55, 0.10, 44.0, 0.15),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (i, (x, y, s, turn)) in _spots.indexed) {
      final phase = t * 2 * math.pi + i;
      final dx = 6 * math.sin(phase);
      final dy = 8 * math.cos(phase * 0.8);
      final tp = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontSize: s,
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas
        ..save()
        ..translate(x * size.width + dx, y * size.height + dy)
        ..rotate(turn + 0.05 * math.sin(phase))
        ..translate(-tp.width / 2, -tp.height / 2);
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_DriftingIcons old) =>
      old.t != t || old.icon != icon || old.color != color;
}

/// The kinds of day in a sheet; the one picked, or null when dismissed.
Future<PlanningEventType?> showPlanningEventTypeSheet(
  BuildContext context, {
  PlanningEventType? selected,
}) => BottomSheetUtils.showDocumentationBottomSheet<PlanningEventType>(
  context: context,
  backgroundColor: Theme.of(context).colorScheme.neutral,
  // Just the header and the tiles (owner 2026-12-08), taller with large
  // text.
  maxHeight: 340,
  widget: Builder(
    builder:
        (context) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BottomSheetHeader(
              title: 'What kind of event?',
              showAction: false,
              close: true,
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: Spacing.lg),
                child: PlanningEventTypeGrid(
                  selected: selected,
                  onSelected:
                      (t) => popPlanningSheet<PlanningEventType>(context, t),
                ),
              ),
            ),
          ],
        ),
  ),
);
