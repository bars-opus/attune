import 'dart:async';
import 'dart:math' as math;

import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_colors.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

/// A4's code field (Spec 1 §3.3): ONE text field, drawn as six boxes, so
/// the system's one-time-code autofill (AutofillHints.oneTimeCode, and the
/// Android SMS listener in W2c) fills it in one go. Digits only, at most six;
/// [onCompleted] fires once per complete code. An error about the code
/// turns the boxes red and is read out; only a wrong code ([shakeCount])
/// also shakes them, twice, when motion is allowed. An accepted code shows a
/// check that fades in over 150 ms.
class OneTimeCodeField extends StatefulWidget {
  const OneTimeCodeField({
    super.key,
    required this.controller,
    required this.semanticsLabel,
    required this.onCompleted,
    this.focusNode,
    this.enabled = true,
    this.errorText,
    this.errorCount = 0,
    this.shakeCount = 0,
    this.accepted = false,
    this.autofocus = true,
    this.onAcceptedShown,
  });

  static const length = 6;

  final TextEditingController controller;

  /// "Verification code, 6 digits".
  final String semanticsLabel;
  final ValueChanged<String> onCompleted;
  final FocusNode? focusNode;
  final bool enabled;

  /// What is wrong with the code ("didn't work", "expired"): shown under
  /// the boxes, which turn red, and read out when it appears or changes.
  final String? errorText;

  /// Raise on each failed check, so the same message is read out again.
  final int errorCount;

  /// Raise for a wrong code only (§3.3 A4): the boxes shake. Nothing else
  /// shakes them (review B4 I-2).
  final int shakeCount;
  final bool accepted;
  final bool autofocus;

  /// The accepted code's animation has finished (owner 2026-11-28: the
  /// boxes gather in the middle, become a circle, a check draws in): the
  /// flow moves on then, not on a timer.
  final VoidCallback? onAcceptedShown;

  @override
  State<OneTimeCodeField> createState() => _OneTimeCodeFieldState();
}

class _OneTimeCodeFieldState extends State<OneTimeCodeField>
    with TickerProviderStateMixin {
  /// A correct code: the boxes gather in the middle (0–0.4), become one
  /// green circle (0.38–0.62), a check draws in it (0.6–0.95). With reduce
  /// motion only the check fades in over the same short hold as before.
  late final AnimationController _accept = AnimationController(
    vsync: this,
    duration: _acceptDuration,
  )..addStatusListener((status) {
    if (status == AnimationStatus.completed) widget.onAcceptedShown?.call();
  });

  static const _acceptDuration = kCodeAcceptedAnimation;

  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  /// The caret blinking in the box the next digit goes to (from the old
  /// login screen's look, owner 2026-11-26); steady with reduce motion. A
  /// timer, as EditableText's own cursor: nothing animates between blinks,
  /// so the screen (and a test's pumpAndSettle) can settle.
  Timer? _blink;
  bool _caretOn = true;
  String? _lastCompleted;
  FocusNode? _ownFocus;

  /// Focused when checking a code (or sending one) disabled the field: the
  /// focus, and so the keyboard, comes back with it for the next try.
  bool _refocus = false;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    _focus.addListener(_focusChanged);
  }

  void _focusChanged() {
    if (!mounted) return;
    setState(() {});
    _syncBlink();
  }

  void _syncBlink() {
    final blinking = _focus.hasFocus && widget.enabled && !widget.accepted && !reduceMotionOf(context);
    if (blinking && _blink == null) {
      _blink = Timer.periodic(const Duration(milliseconds: 530), (_) {
        if (mounted) setState(() => _caretOn = !_caretOn);
      });
    } else if (!blinking && _blink != null) {
      _blink?.cancel();
      _blink = null;
      if (!_caretOn) setState(() => _caretOn = true);
    }
  }

  @override
  void didUpdateWidget(covariant OneTimeCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
    final error = widget.errorText;
    if (error != null &&
        (error != oldWidget.errorText ||
            widget.errorCount != oldWidget.errorCount)) {
      SemanticsService.announce(error, Directionality.of(context));
      _lastCompleted = null;
    }
    if (widget.accepted && !oldWidget.accepted) {
      _accept.duration =
          reduceMotionOf(context) ? kCodeAcceptedHold : _acceptDuration;
      _accept.forward(from: 0);
    } else if (!widget.accepted && oldWidget.accepted) {
      _accept.value = 0;
    }
    if (widget.shakeCount != oldWidget.shakeCount && !reduceMotionOf(context)) {
      _shake.forward(from: 0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncBlink();
    });
    if (oldWidget.enabled && !widget.enabled) {
      _refocus = _focus.hasFocus;
    } else if (!oldWidget.enabled && widget.enabled && _refocus) {
      _refocus = false;
      // After the frame: the field takes focus only once it is enabled.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.enabled) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.removeListener(_focusChanged);
    _shake.dispose();
    _accept.dispose();
    _blink?.cancel();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _changed() {
    final code = widget.controller.text;
    setState(() {});
    if (code.length == OneTimeCodeField.length && code != _lastCompleted) {
      _lastCompleted = code;
      widget.onCompleted(code);
    } else if (code.length < OneTimeCodeField.length) {
      _lastCompleted = null;
    }
  }

  double _phase(double t, double begin, double end) =>
      ((t - begin) / (end - begin)).clamp(0.0, 1.0);

  /// Box [i] sliding to the middle as the code is accepted, its digit and
  /// then the box itself fading as the circle takes over.
  Widget _gather(int i, Widget box) {
    if (reduceMotionOf(context)) return box;
    return Expanded(
      child: LayoutBuilder(
        builder:
            (context, size) => AnimatedBuilder(
              animation: _accept,
              child: box,
              builder: (context, child) {
                final t = _accept.value;
                // Easing in: they set off gently, then close in (owner
                // 2026-11-29).
                final gather = Curves.easeInCubic.transform(
                  _phase(t, 0, 0.4),
                );
                final merge = Curves.easeIn.transform(
                  _phase(t, 0.38, 0.62),
                );
                // From its own place to the middle of the six.
                final dx =
                    (OneTimeCodeField.length / 2 - 0.5 - i) *
                    size.maxWidth *
                    gather;
                return Opacity(
                  opacity: 1 - merge,
                  child: Transform.translate(
                    offset: Offset(dx, 0),
                    child: Transform.scale(
                      scale: 1 - 0.15 * gather,
                      child: child,
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }

  /// The six boxes, with the green circle and its check over the middle
  /// once they have gathered.
  Widget _gathering(double boxHeight, Widget boxes) {
    if (reduceMotionOf(context)) return boxes;
    final accent = flowAccent(context);
    final onAccent = Theme.of(context).colorScheme.onPrimary;
    return AnimatedBuilder(
      animation: _accept,
      child: boxes,
      builder: (context, boxes) {
        final t = _accept.value;
        final merge = Curves.easeIn.transform(_phase(t, 0.38, 0.62));
        final tick = Curves.easeInOutCubic.transform(_phase(t, 0.6, 0.95));
        final pop = Curves.easeOutBack.transform(merge);
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            boxes!,
            if (t > 0.38)
              Opacity(
                opacity: Curves.easeOut.transform(merge),
                child: Transform.scale(
                  scale: 0.6 + 0.4 * pop,
                  child: Container(
                    width: boxHeight * 1.15,
                    height: boxHeight * 1.15,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                    child: CustomPaint(
                      painter: _CheckPainter(progress: tick, color: onAccent),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final code = widget.controller.text;
    final hasError = widget.errorText != null;
    final boxHeight =
        52 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);

    Widget box(int index) {
      final filled = index < code.length;
      final active = index == code.length && widget.enabled;
      final color =
          hasError
              ? colorScheme.error
              : widget.accepted
              ? flowAccent(context)
              : active
              ? flowAccent(context)
              : colorScheme.outline;
      final cell = Container(
          height: boxHeight,
          margin: const EdgeInsetsDirectional.symmetric(horizontal: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color, width: active || hasError ? 2 : 1),
          ),
          // A digit pops into its box; the box waiting for the next one
          // shows a blinking caret (from the old login screen's look).
          child: AnimatedSwitcher(
            duration: reduceMotionOf(context) ? Duration.zero : const Duration(milliseconds: 180),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: Tween(begin: 0.6, end: 1.0).animate(animation), child: child),
            ),
            child: filled
                ? Text(
                    code[index],
                    key: ValueKey('d$index${code[index]}'),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : active && _focus.hasFocus && !widget.accepted
                ? AnimatedOpacity(
                    key: ValueKey('c$index'),
                    opacity: _caretOn ? 1 : 0,
                    duration: const Duration(milliseconds: 120),
                    child: Container(
                      width: 2,
                      height: boxHeight * 0.42,
                      decoration: BoxDecoration(
                        color: flowAccent(context),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  )
                : SizedBox.shrink(key: ValueKey('e$index')),
          ),
        );
      // Reduce motion: the box as it always was. Otherwise [_gather] gives
      // it its share of the row.
      return reduceMotionOf(context) ? Expanded(child: cell) : cell;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedBuilder(
          animation: _shake,
          builder: (context, child) {
            final t = _shake.value;
            final dx = math.sin(t * math.pi * 4) * 8 * (1 - t);
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
          child: Stack(
            children: [
              ExcludeSemantics(
                child: Directionality(
                  // Digits read left to right in every language.
                  textDirection: TextDirection.ltr,
                  child: _gathering(
                    boxHeight,
                    Row(
                      children: [
                        for (var i = 0; i < OneTimeCodeField.length; i++)
                          _gather(i, box(i)),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Semantics(
                  label: widget.semanticsLabel,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    autofocus: widget.autofocus,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(OneTimeCodeField.length),
                    ],
                    showCursor: false,
                    enableInteractiveSelection: false,
                    style: const TextStyle(color: Colors.transparent),
                    // The boxes behind are the field's look: the theme's
                    // borders and fill must not draw over them.
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      filled: false,
                      isCollapsed: true,
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Reduce motion: the check under the boxes, as before. Otherwise
        // the boxes themselves become it.
        if (reduceMotionOf(context))
          AnimatedOpacity(
            opacity: widget.accepted ? 1 : 0,
            duration: kSelectionDuration,
            child: Icon(Icons.check_circle, color: flowAccent(context), size: 32),
          ),
        if (hasError)
          FlowErrorLine(
            text: widget.errorText!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
      ],
    );
  }
}

/// A check mark drawn in as [progress] goes from 0 to 1.
class _CheckPainter extends CustomPainter {
  _CheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final path =
        Path()
          ..moveTo(size.width * 0.28, size.height * 0.52)
          ..lineTo(size.width * 0.44, size.height * 0.67)
          ..lineTo(size.width * 0.73, size.height * 0.36);
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.09
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.progress != progress || old.color != color;
}
