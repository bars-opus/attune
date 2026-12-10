// The glass menu: the button's own glass pops open into it, as Apple's
// Liquid Glass menus do (WWDC25 "Meet Liquid Glass", owner 2026-11-27).
// It grows both ways at once from the button's shape on a soft spring,
// bulging a touch past its size and settling. The rows come in as it settles. Closing runs it back into the
// button, faster.
import 'dart:math' as math;

import 'package:attune/core/ui/glass/liquid_glass.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One row of a glass menu.
@immutable
class GlassMenuItem<T> {
  const GlassMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.destructive = false,
    this.enabled = true,
    this.checked,
    this.dividerAbove = false,
    this.subtitle,
  });

  final T value;
  final String label;
  final IconData? icon;

  /// A second, quieter line under the label (owner 2026-12-08: the
  /// calendar's + menu keeps its explanations); the row grows to fit.
  final String? subtitle;

  /// Shown in the error colour (Delete, Remove, Leave).
  final bool destructive;
  final bool enabled;

  /// A choice row (as CheckedPopupMenuItem): true shows a tick, false keeps
  /// the tick's room so the labels line up; null is a plain row.
  final bool? checked;

  /// A thin line above this row, starting a new group (as PopupMenuDivider).
  final bool dividerAbove;
}

const double _dividerHeight = 13;

/// The room for a row divider (the app's own [AppDivider]).
const double _rowDividerHeight = 1;

/// A row with a subtitle: room for the label and two short lines.
const double _subtitleRowHeight = 76;

/// Opens a glass menu grown from [anchorRect] (global coordinates); returns
/// the chosen item's value, or null when dismissed.
Future<T?> showGlassMenu<T>({
  required BuildContext context,
  required Rect anchorRect,
  required List<GlassMenuItem<T>> items,
  double width = 248,
  bool rowDividers = false,
  GlassVariant variant = GlassVariant.thick,
}) {
  HapticFeedback.selectionClick();
  return Navigator.of(context).push<T>(
    _GlassMenuRoute<T>(
      anchorRect: anchorRect,
      items: items,
      width: width,
      rowDividers: rowDividers,
      variant: variant,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: Navigator.of(context).context,
      ),
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    ),
  );
}

/// A button that opens a glass menu (a stand-in for PopupMenuButton).
class GlassMenuButton<T> extends StatelessWidget {
  const GlassMenuButton({
    super.key,
    required this.itemBuilder,
    required this.onSelected,
    this.icon,
    this.circleIcon,
    this.tooltip,
    this.child,
    this.enabled = true,
  });

  final List<GlassMenuItem<T>> Function(BuildContext context) itemBuilder;
  final ValueChanged<T> onSelected;
  final Widget? icon;

  /// An app bar's menu: this icon in the app's white circle, instead of
  /// [icon] (owner 2026-11-30).
  final IconData? circleIcon;
  final String? tooltip;

  /// The anchor, instead of the default icon button.
  final Widget? child;
  final bool enabled;

  Future<void> _open(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final items = itemBuilder(context);
    // As PopupMenuButton: no rows, no menu.
    if (items.isEmpty) return;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final value = await showGlassMenu<T>(context: context, anchorRect: rect, items: items);
    // The button may be gone by the time the menu closes (final review I2).
    if (value != null && context.mounted) onSelected(value);
  }

  @override
  Widget build(BuildContext context) {
    final label = tooltip ?? MaterialLocalizations.of(context).showMenuTooltip;
    return Builder(
      builder: (context) {
        if (child != null) {
          return Semantics(
            button: true,
            enabled: enabled,
            label: label,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: enabled ? () => _open(context) : null,
              child: child,
            ),
          );
        }
        if (circleIcon case final circleIcon?) {
          return CircleIconButton(
            icon: circleIcon,
            tooltip: label,
            onPressed: enabled ? () => _open(context) : null,
          );
        }
        // As PopupMenuButton: the platform's "more" icon, in the colour
        // around it (an app bar's, or the surrounding icon theme's).
        return IconButton(
          tooltip: label,
          icon: icon ?? Icon(Icons.adaptive.more),
          color: IconTheme.of(context).color,
          onPressed: enabled ? () => _open(context) : null,
        );
      },
    );
  }
}

class _GlassMenuRoute<T> extends PopupRoute<T> {
  _GlassMenuRoute({
    required this.anchorRect,
    required this.items,
    required this.width,
    this.rowDividers = false,
    this.variant = GlassVariant.thick,
    required this.capturedThemes,
    required this.barrierLabel,
  });

  final Rect anchorRect;
  final List<GlassMenuItem<T>> items;
  final double width;
  final bool rowDividers;
  final GlassVariant variant;
  final CapturedThemes capturedThemes;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => const Color(0x14000000);

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 560);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 220);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return capturedThemes.wrap(
      _GlassMenuBody<T>(
        animation: animation,
        anchorRect: anchorRect,
        items: items,
        width: width,
        rowDividers: rowDividers,
        variant: variant,
      ),
    );
  }
}

/// A damped spring: past the end by about 6%, then back, as liquid settles.
class _LiquidSpring extends Curve {
  const _LiquidSpring();

  @override
  double transformInternal(double t) =>
      1 - math.exp(-7 * t) * math.cos(8 * t);
}

const Curve _pour = _LiquidSpring();

/// The glass menus' spring, for other shapes grown from a button (the
/// chat's Quick actions, owner 2026-12-10).
const Curve liquidPour = _pour;

class _GlassMenuBody<T> extends StatelessWidget {
  const _GlassMenuBody({
    required this.animation,
    required this.anchorRect,
    required this.items,
    required this.width,
    this.rowDividers = false,
    this.variant = GlassVariant.thick,
  });

  /// How solid the glass is.
  final GlassVariant variant;

  final Animation<double> animation;
  final Rect anchorRect;
  final List<GlassMenuItem<T>> items;
  final double width;

  /// The app's thin line between every two rows (none under the last).
  final bool rowDividers;

  static const double _rowHeight = 48;
  static const double _pad = 6;
  static const double _radius = 22;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final textScale = media.textScaler.scale(16) / 16;
    final rowHeight = _rowHeight * math.max(1.0, textScale);
    final tallRow = _subtitleRowHeight * math.max(1.0, textScale);
    double heightOf(GlassMenuItem<T> i) => i.subtitle == null ? rowHeight : tallRow;
    final screen = media.size;
    final safe = media.padding;
    final menuWidth = math.min(width * math.max(1.0, textScale * 0.9), screen.width - 32);
    final menuHeight = math.min(
      items.fold<double>(0, (sum, i) => sum + heightOf(i)) +
          items.where((i) => i.dividerAbove).length * _dividerHeight +
          (rowDividers ? (items.length - 1) * _rowDividerHeight : 0) +
          _pad * 2,
      screen.height - safe.top - safe.bottom - 32,
    );

    // Hang the menu from the side of the button nearer the screen's edge;
    // a button near the middle opens it centred on itself.
    final openRight = anchorRect.center.dx < screen.width / 2;
    final centred = (anchorRect.center.dx - screen.width / 2).abs() < screen.width * 0.15;
    final left = (centred
            ? anchorRect.center.dx - menuWidth / 2
            : openRight
                ? anchorRect.left
                : anchorRect.right - menuWidth)
        .clamp(16.0, screen.width - menuWidth - 16);
    final roomBelow = screen.height - safe.bottom - anchorRect.bottom - 8;
    final below = roomBelow >= menuHeight || roomBelow >= anchorRect.top - safe.top;
    final top = below
        ? math.min(anchorRect.bottom + 8, screen.height - safe.bottom - menuHeight - 8)
        : math.max(anchorRect.top - 8 - menuHeight, safe.top + 8);
    final target = Rect.fromLTWH(left, top, menuWidth, menuHeight);
    final reduceMotion = media.disableAnimations;
    // A long list (a select's years) opens with the ticked row in the
    // middle, as a dropdown opens at its value.
    var scrollTo = 0.0;
    final ticked = items.indexWhere((i) => i.checked == true);
    if (ticked > 0) {
      double at(int n) =>
          items.take(n).fold<double>(0, (sum, i) => sum + heightOf(i)) +
          items.take(n + 1).where((i) => i.dividerAbove).length * _dividerHeight;
      final content = at(items.length) + _pad * 2;
      scrollTo = (_pad + at(ticked) - (menuHeight - rowHeight) / 2)
          .clamp(0.0, math.max(0.0, content - menuHeight));
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final raw = animation.value;
        final forward = animation.status != AnimationStatus.reverse;
        double ease(double begin, double end) {
          final t = ((raw - begin) / (end - begin)).clamp(0.0, 1.0);
          return forward ? _pour.transform(t) : Curves.easeInCubic.transform(t);
        }

        // Both ways at once, from the button's own shape; the spring takes
        // it a touch past the menu's size and back.
        final t = reduceMotion ? 1.0 : ease(0.0, 1.0);
        final rect = Rect.fromLTRB(
          _lerp(anchorRect.left, target.left, t),
          _lerp(anchorRect.top, target.top, t),
          _lerp(anchorRect.right, target.right, t),
          _lerp(anchorRect.bottom, target.bottom, t),
        );
        final m = t.clamp(0.0, 1.0);
        final radius = _lerp(anchorRect.shortestSide / 2, _radius, m);
        final contentOpacity = reduceMotion
            ? raw
            : ((raw - (forward ? 0.38 : 0.0)) / (forward ? 0.45 : 0.6)).clamp(0.0, 1.0);

        return Stack(
          children: [
            Positioned.fromRect(
              rect: rect,
              child: LiquidGlass(
                variant: variant,
                borderRadius: BorderRadius.circular(radius),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: OverflowBox(
                    alignment: Alignment(
                      centred ? 0 : (openRight ? -1 : 1),
                      below ? -1 : 1,
                    ),
                    minWidth: target.width,
                    maxWidth: target.width,
                    minHeight: target.height,
                    maxHeight: target.height,
                    child: Opacity(
                      opacity: contentOpacity,
                      child: _MenuRows<T>(
                        items: items,
                        rowHeight: rowHeight,
                        tallRowHeight: tallRow,
                        rowDividers: rowDividers,
                        scrollTo: scrollTo,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}

class _MenuRows<T> extends StatefulWidget {
  const _MenuRows({
    required this.items,
    required this.rowHeight,
    required this.tallRowHeight,
    this.rowDividers = false,
    this.scrollTo = 0,
  });

  final bool rowDividers;

  final List<GlassMenuItem<T>> items;
  final double rowHeight;

  /// A row with a subtitle.
  final double tallRowHeight;

  /// Where the list opens (the ticked row), set once.
  final double scrollTo;

  @override
  State<_MenuRows<T>> createState() => _MenuRowsState<T>();
}

class _MenuRowsState<T> extends State<_MenuRows<T>> {
  late final _scroll = ScrollController(initialScrollOffset: widget.scrollTo);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final rowHeight = widget.rowHeight;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // As PopupMenu's: a route of its own to a screen reader (review I4).
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: MaterialLocalizations.of(context).popupMenuLabel,
      child: Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.all(_GlassMenuBody._pad),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (n, item) in items.indexed) ...[
              if (widget.rowDividers && n > 0)
                const SizedBox(
                  height: _rowDividerHeight,
                  child: Center(child: AppDivider(indent: 14, endIndent: 14)),
                ),
              if (item.dividerAbove)
                SizedBox(
                  height: _dividerHeight,
                  child: Center(
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      indent: 14,
                      endIndent: 14,
                      color: scheme.onSurface.withValues(alpha: 0.12),
                    ),
                  ),
                ),
              _MenuRow<T>(
                item: item,
                height: item.subtitle == null ? rowHeight : widget.tallRowHeight,
                scheme: scheme,
                theme: theme,
              ),
            ],
          ],
        ),
      ),
      ),
    );
  }
}

class _MenuRow<T> extends StatelessWidget {
  const _MenuRow({required this.item, required this.height, required this.scheme, required this.theme});

  final GlassMenuItem<T> item;
  final double height;
  final ColorScheme scheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final base = item.destructive ? scheme.error : scheme.onSurface;
    final fg = item.enabled ? base : base.withValues(alpha: 0.38);
    return Semantics(
      button: true,
      enabled: item.enabled,
      checked: item.checked,
      child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: item.enabled
          ? () {
              HapticFeedback.selectionClick();
              Navigator.of(context).pop(item.value);
            }
          : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              if (item.checked != null) ...[
                SizedBox(
                  width: 21,
                  child: item.checked!
                      ? Icon(Icons.check_rounded, size: 21, color: fg)
                      : null,
                ),
                const SizedBox(width: 14),
              ],
              if (item.icon != null) ...[
                Icon(item.icon, size: 21, color: fg),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: item.subtitle == null
                    ? Text(
                        item.label,
                        style: theme.textTheme.bodyLarge?.copyWith(color: fg),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: fg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.subtitle!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: fg.withValues(alpha: item.enabled ? 0.7 : 0.38),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
