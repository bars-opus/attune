// A sheet that walks through steps, one page each (owner 2026-12-08).
//
// The pages sit in a PageView. Its controller's position (0, 1, 2…, and
// everything in between while a page slides) drives the whole sheet, in the
// same frame:
//   - the sheet's height: the body is a SizedBox whose height blends the
//     two pages' heights by how far the slide has got, so the sheet grows
//     or shrinks exactly with the page, never after it;
//   - the pages themselves: the one arriving trails a little behind the
//     slide (parallax), fading and settling up into place;
//   - the header: the step's title rolls over to the next, the close
//     turns into a back arrow, and the progress bar fills.
// A step with text fields is `tall`: one fixed tall height, the same for
// every tall step, so typing (and the keyboard) never makes the sheet jump.
// Reduce motion: pages jump, nothing fades or trails.
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/readable_color.dart';
import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/core/widgets/dismiss_keyboard_on_tap.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One step of a [SteppedSheet].
class SheetStep {
  const SheetStep({
    required this.id,
    required this.title,
    required this.child,
    this.tall = false,
    this.actionLabel,
    this.showAction = true,
    this.onNext,
    this.onShown,
    this.onArrive,
  });

  /// Stable across rebuilds (keys the page).
  final String id;

  /// Shown in the header while this step is up.
  final String title;
  final Widget child;

  /// Has text fields: the sheet's fixed tall height while it's up.
  final bool tall;

  /// The header's button: "Next" by default, "Save" on the last step.
  final String? actionLabel;

  /// False hides the header's button (it fades out, the title stays put):
  /// e.g. a choice that moves on by itself, until one is chosen.
  final bool showAction;

  /// Runs on the header's button. False stays on this step (something is
  /// missing); on the last step it's where the sheet saves and closes.
  final FutureOr<bool> Function()? onNext;

  /// Once the step has slid fully in (e.g. focus its first field).
  final VoidCallback? onShown;

  /// As the step starts sliding in, going forward or back (e.g. replay
  /// its answers rising in).
  final VoidCallback? onArrive;
}

/// Moves a [SteppedSheet] from inside its pages (e.g. a choice that moves
/// on by itself).
class SteppedSheetController {
  _SteppedSheetState? _state;

  /// The step showing (0 before the sheet is up).
  int get index => _state?._index ?? 0;

  /// As the header's button: the step's check, then the next step.
  Future<void> next() => _state?._next() ?? Future.value();

  Future<void> back() => _state?._back() ?? Future.value();
}

/// Opens [builder]'s [SteppedSheet] as a bottom sheet: the app's sheet
/// width on a tablet, the neutral background.
Future<T?> showSteppedSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: Theme.of(context).colorScheme.neutral,
  constraints: BoxConstraints(
    maxWidth:
        MediaQuery.sizeOf(context).shortestSide > Breakpoints.mobile
            ? ContentWidth.sheet
            : double.infinity,
  ),
  builder: builder,
);

class SteppedSheet extends ConsumerStatefulWidget {
  const SteppedSheet({
    super.key,
    required this.steps,
    this.controller,
    this.accent,
    this.expand = false,
    this.initialStep = 0,
  });

  final List<SheetStep> steps;
  final SteppedSheetController? controller;

  /// The progress bar's colour (the primary colour by default).
  final Color? accent;

  /// Fills the space it's given (a full page) instead of sizing itself
  /// to each step.
  final bool expand;
  final int initialStep;

  /// How long one step takes to slide over (and the height with it).
  static const duration = Duration(milliseconds: 650);

  /// Quick off the mark, then a long soft landing (owner 2026-12-08): the
  /// page and the height set off together and slow gently into place.
  static const curve = Curves.easeOutQuart;

  /// The body of a step with text fields (the screen allowing).
  static const double tallBody = 650;

  @override
  ConsumerState<SteppedSheet> createState() => _SteppedSheetState();
}

class _SteppedSheetState extends ConsumerState<SteppedSheet>
    with SingleTickerProviderStateMixin {
  late final PageController _pages = PageController(
    initialPage: widget.initialStep,
  );
  late int _index = widget.initialStep;

  /// Each step's natural height, as laid out.
  final Map<int, double> _measured = {};
  bool _busy = false;

  // At rest the height still follows the page when its content changes (a
  // switch shows a row, an error appears): a short ease, not a jump.
  late final AnimationController _settle;
  double? _from;
  double? _to;
  double? _last;

  static const _pagePadding = EdgeInsets.fromLTRB(
    Spacing.md,
    Spacing.sm,
    Spacing.md,
    Spacing.lg,
  );

  List<SheetStep> get _steps => widget.steps;
  int get _lastIndex => _steps.length - 1;
  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  /// Where the pages are: whole while at rest, fractional mid-slide.
  double get _page =>
      _pages.hasClients && _pages.position.haveDimensions
          ? (_pages.page ?? _index.toDouble())
          : _index.toDouble();

  @override
  void initState() {
    super.initState();
    _settle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      value: 1,
    );
    widget.controller?._state = this;
    // Opening on a step with a field: the keyboard comes up with the sheet.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusFirstField(_index);
    });
  }

  @override
  void didUpdateWidget(SteppedSheet old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?._state = null;
      widget.controller?._state = this;
    }
    if (_index > _lastIndex) _index = math.max(0, _lastIndex);
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller?._state = null;
    _pages.dispose();
    for (final scope in _scopes.values) {
      scope.dispose();
    }
    _settle.dispose();
    super.dispose();
  }

  // ---- moving ----

  Future<void> _next() async {
    if (_busy || _steps.isEmpty) return;
    final step = _steps[_index];
    if (step.onNext != null) {
      _busy = true;
      bool ok;
      try {
        ok = await step.onNext!();
      } finally {
        _busy = false;
      }
      if (!ok || !mounted) return;
    }
    if (_index < _lastIndex) await _go(_index + 1);
  }

  Future<void> _back() async {
    if (_index > 0) await _go(_index - 1);
  }

  Future<void> _go(int to) async {
    FocusScope.of(context).unfocus();
    setState(() => _index = to);
    ref.read(hapticsProvider).selection();
    _steps[to].onArrive?.call();
    if (!_pages.hasClients) return;
    if (_reduceMotion) {
      _pages.jumpToPage(to);
    } else {
      await _pages.animateToPage(
        to,
        duration: SteppedSheet.duration,
        curve: SteppedSheet.curve,
      );
    }
    if (!mounted || _index != to) return;
    _focusFirstField(to);
    _steps[to].onShown?.call();
  }

  /// Each page's own focus scope, to find its first field.
  final Map<int, FocusScopeNode> _scopes = {};
  FocusScopeNode _scopeFor(int i) =>
      _scopes[i] ??= FocusScopeNode(debugLabel: 'stepped-sheet-page-$i');

  /// A step with a text field always brings the keyboard up as it lands,
  /// going forward or back (owner 2026-12-08): its first field is focused.
  void _focusFirstField(int i) {
    if (i < 0 || i > _lastIndex) return;
    for (final node in _scopeFor(i).descendants) {
      final ctx = node.context;
      if (ctx == null || !node.canRequestFocus || node.skipTraversal) {
        continue;
      }
      final field = ctx.findAncestorWidgetOfExactType<EditableText>();
      if (field != null && !field.readOnly) {
        node.requestFocus();
        return;
      }
    }
  }

  void _measuredStep(int i, double height) {
    if ((_measured[i] ?? -1) == height) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _measured[i] = height);
    });
  }

  // ---- the height ----

  /// The tallest the body may be: under the status bar, the handle, the
  /// header and the progress.
  double _maxBody(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    // The header with its progress takes ~74; the sheet's drag handle (48)
    // sits outside, so it's only taken off when guessing from the screen.
    final room = _room ?? MediaQuery.sizeOf(context).height - pad.top - 48;
    return math.max(200, room - pad.bottom - 76);
  }

  /// The height the sheet may take, as its parent allows.
  double? _room;

  /// A tall step's body: one height for all of them.
  double _tallBody(BuildContext context) =>
      math.min(_maxBody(context), SteppedSheet.tallBody);

  double _stepBody(BuildContext context, int i) {
    if (_steps[i].tall) return _tallBody(context);
    final natural = _measured[i];
    // Not laid out yet: as tall as the step it follows, until it is.
    if (natural == null) return _last ?? _tallBody(context) * 0.6;
    return math.min(natural + _pagePadding.vertical, _maxBody(context));
  }

  /// The body's height for page position [p]: the two steps' heights,
  /// blended by how far the slide has got.
  double _bodyFor(BuildContext context, double p) {
    final i = p.floor().clamp(0, _lastIndex);
    final j = math.min(i + 1, _lastIndex);
    final t = (p - i).clamp(0.0, 1.0);
    return lerpDouble(_stepBody(context, i), _stepBody(context, j), t)!;
  }

  double _bodyHeight(BuildContext context) {
    final p = _page;
    final target = _bodyFor(context, p);
    final moving = (p - p.roundToDouble()).abs() > 0.0005;
    // The step showing hasn't been laid out yet (the sheet is opening):
    // its real height lands next frame without easing.
    final unmeasured =
        !moving && !_steps[_index].tall && _measured[_index] == null;
    if (unmeasured) {
      _last = null;
      return target;
    }
    if (moving || _reduceMotion || _last == null) {
      _from = _to = target;
      _last = target;
      return target;
    }
    if (((_to ?? target) - target).abs() > 0.5) {
      // Content changed at rest: ease from where it is to where it fits.
      _from = _last;
      _to = target;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _settle.forward(from: 0);
      });
    }
    _to ??= target;
    final h =
        lerpDouble(
          _from ?? target,
          _to!,
          Curves.easeOutCubic.transform(_settle.value),
        )!;
    _last = h;
    return h;
  }

  // ---- build ----

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Light colours (a highlight's yellow) darkened until they show on the
    // sheet: 3:1, as for any shape that has to be seen.
    final accent = readableOn(
      widget.accent ?? scheme.primary,
      scheme.neutral,
      minimum: 3,
    );
    final pager = PageView.builder(
      controller: _pages,
      // Only the header moves between steps (each has its own check).
      physics: const NeverScrollableScrollPhysics(),
      // The steps either side are laid out too, so their heights are known
      // before they slide in.
      allowImplicitScrolling: true,
      itemCount: _steps.length,
      itemBuilder: (context, i) => _pageFor(context, i),
    );
    return LayoutBuilder(
      builder: (context, box) {
        _room = box.maxHeight.isFinite ? box.maxHeight : null;
        // A tap outside any field puts the keyboard away (the app's rule
        // for every sheet with a field).
        return DismissKeyboardOnTap(child: _column(context, accent, pager));
      },
    );
  }

  Widget _column(BuildContext context, Color accent, Widget pager) {
    return Column(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedBuilder(
          animation: _pages,
          builder: (context, _) => _header(context, accent),
        ),
        if (widget.expand)
          Expanded(child: pager)
        else
          // The height is worked out from the page position every frame,
          // so it moves with the slide, not after it.
          AnimatedBuilder(
            animation: Listenable.merge([_pages, _settle]),
            builder:
                (context, child) =>
                    SizedBox(height: _bodyHeight(context), child: child),
            child: pager,
          ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom),
      ],
    );
  }

  Widget _pageFor(BuildContext context, int i) {
    final step = _steps[i];
    final current = i == _index;
    final content = SingleChildScrollView(
      primary: false,
      padding: _pagePadding.copyWith(
        // A tall step keeps its fields above the keyboard by scrolling,
        // not by the sheet changing height.
        bottom:
            _pagePadding.bottom +
            (step.tall ? MediaQuery.viewInsetsOf(context).bottom : 0),
      ),
      child: _Measure(
        onHeight: (h) => _measuredStep(i, h),
        child: FocusScope(node: _scopeFor(i), child: step.child),
      ),
    );
    return KeyedSubtree(
      key: ValueKey('stepped-sheet-${step.id}'),
      child: IgnorePointer(
        ignoring: !current,
        child: ExcludeFocus(
          excluding: !current,
          child: ExcludeSemantics(
            excluding: !current,
            child: LayoutBuilder(
              builder:
                  (context, box) => AnimatedBuilder(
                    animation: _pages,
                    builder: (context, child) {
                      if (_reduceMotion) return child!;
                      // -1..1: how far this page is from being the one up.
                      final d = (i - _page).clamp(-1.0, 1.0);
                      final a = d.abs();
                      return Opacity(
                        opacity: (1 - a * 0.75).clamp(0.0, 1.0),
                        child: Transform.translate(
                          // Trails the slide a little, and settles up.
                          offset: Offset(-d * box.maxWidth * 0.12, a * 12),
                          child: Transform.scale(
                            scale: 1 - a * 0.03,
                            alignment: Alignment.topCenter,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: content,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, Color accent) {
    if (_steps.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final p = _page;
    final back = p.clamp(0.0, 1.0);
    final i = p.floor().clamp(0, _lastIndex);
    final j = math.min(i + 1, _lastIndex);
    final action =
        _steps[_index].actionLabel ?? (_index == _lastIndex ? 'Save' : 'Next');
    final tooltips = MaterialLocalizations.of(context);
    return Padding(
      // Even either side, so the title sits in the middle of the sheet.
      padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  // The close turns into a back arrow as the first step leaves.
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: Stack(
                      children: [
                        IgnorePointer(
                          ignoring: back > 0.5,
                          child: Opacity(
                            opacity: 1 - back,
                            child: CircleIconButton(
                              icon: Icons.close,
                              size: 44,
                              tooltip: tooltips.closeButtonTooltip,
                              onPressed: () => Navigator.maybePop(context),
                            ),
                          ),
                        ),
                        IgnorePointer(
                          ignoring: back <= 0.5,
                          child: Opacity(
                            opacity: back,
                            child: CircleIconButton(
                              icon: circleBackIcon(context),
                              size: 44,
                              tooltip: tooltips.backButtonTooltip,
                              onPressed: _back,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child:
                        _steps[_index].showAction
                            ? PillTextButton(
                              key: ValueKey(action),
                              label: action,
                              onPressed: _next,
                            )
                            : const SizedBox.shrink(key: ValueKey('no-action')),
                  ),
                ],
              ),
              // The step's title, centred on the sheet, rolls over to the next
              // one's (clear of the buttons either side).
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 84),
                child: Semantics(
                  header: true,
                  label: _steps[_index].title,
                  excludeSemantics: true,
                  child: ClipRect(
                    child: SizedBox(
                      height: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          for (final k in {i, j})
                            _rollingTitle(theme, _steps[k].title, k - p),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_steps.length > 1) ...[
            const SizedBox(height: Spacing.sm),
            _progress(theme, accent, p),
          ],
        ],
      ),
    );
  }

  Widget _rollingTitle(ThemeData theme, String title, double d) {
    final a = d.abs().clamp(0.0, 1.0);
    if (a >= 1) return const SizedBox.shrink();
    return Opacity(
      opacity: _reduceMotion ? (a < 0.5 ? 1 : 0) : 1 - a,
      child: Transform.translate(
        offset: Offset(0, _reduceMotion ? 0 : d * 18),
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  /// One dot a step (owner 2026-12-08). The step showing is a pill; as
  /// the pages slide it flows from one dot to the next (the one leaving
  /// shrinks as the one arriving stretches), and the dots behind stay lit
  /// so the way so far reads at a glance.
  Widget _progress(ThemeData theme, Color accent, double p) {
    const dot = 6.0;
    const pill = 26.0;
    final total = _steps.length;
    return Semantics(
      label: 'Step ${_index + 1} of $total',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 14,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var k = 0; k < total; k++) ...[
                if (k > 0) const SizedBox(width: 6),
                Builder(
                  builder: (_) {
                    // 1 while this step is up, 0 a step or more away.
                    final near = Curves.easeInOut.transform(
                      (1 - (p - k).abs()).clamp(0.0, 1.0),
                    );
                    // Passed (or being reached): lit.
                    final lit = (p - k + 1).clamp(0.0, 1.0);
                    final color =
                        Color.lerp(
                          accent.withValues(alpha: 0.18),
                          accent,
                          math.max(near, lit),
                        )!;
                    return Container(
                      width: lerpDouble(dot, pill, near),
                      height: dot,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(dot),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Reports its child's laid-out height.
class _Measure extends SingleChildRenderObjectWidget {
  const _Measure({required this.onHeight, required super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasure(onHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasure render) =>
      render.onHeight = onHeight;
}

class _RenderMeasure extends RenderProxyBox {
  _RenderMeasure(this.onHeight);

  ValueChanged<double> onHeight;

  @override
  void performLayout() {
    super.performLayout();
    onHeight(size.height);
  }
}
