// Dictation (speech to text in place): the one mic button, for plain fields
// and text blocks alike (plan docs/superpowers/plans/2026-12-03-dictation.md,
// Task 8).
//
// idle: a mic outline. Tapped: a filled mic in a thin ring on the same frame
// (getting ready). Listening: the mic morphs into a stop glyph on a soft
// disc, with a level ring that breathes with the voice. Committed words in a
// plain field fade in over the settle. Reduce motion: every state is
// instant, the ring still. Start and stop are announced; a calm message
// shows above the mic when dictation can't go on.
import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/dictation/dictation_config.dart';
import 'package:attune/core/dictation/dictation_frame.dart';
import 'package:attune/core/dictation/dictation_machine.dart' hide Feedback;
import 'package:attune/core/dictation/dictation_providers.dart';
import 'package:attune/core/dictation/dictation_session.dart';
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/dictation/widgets/dictation_message_bubble.dart';
import 'package:attune/core/ui/motion/icon_crossfade.dart';
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:attune/core/dictation/widgets/dictation_message_bubble.dart'
    show dictationMessageText;

class DictationMicButton extends ConsumerStatefulWidget {
  const DictationMicButton({
    super.key,
    required this.target,
    this.enabled = true,
  });

  final DictationTarget target;

  /// False: shown greyed and does nothing (a read-only or disabled field).
  final bool enabled;

  @override
  ConsumerState<DictationMicButton> createState() => _DictationMicButtonState();
}

/// The stop disc's diameter inside the 48dp button.
const double _discSize = 36;

class _DictationMicButtonState extends ConsumerState<DictationMicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _settle;

  final LayerLink _link = LayerLink();
  final OverlayPortalController _portal = OverlayPortalController();
  DictationMessage? _message;
  int _messageKey = 0;
  bool _below = false;
  double _room = double.infinity;
  Timer? _hold;
  bool _reduce = false;

  DictationTextEditingController? _text;
  int _settleSeen = 0;

  AppLocalizations get _l =>
      AppLocalizations.of(context) ?? lookupAppLocalizations(const Locale('en'));

  @override
  void initState() {
    super.initState();
    _settle = AnimationController(
      vsync: this,
      duration: kDictationSettleDuration,
    )..addListener(_onSettleTick);
    _attach(widget.target);
  }

  @override
  void didUpdateWidget(DictationMicButton old) {
    super.didUpdateWidget(old);
    if (old.target != widget.target) {
      _detach();
      _attach(widget.target);
    }
  }

  @override
  void dispose() {
    _hold?.cancel();
    _detach();
    _settle.dispose();
    super.dispose();
  }

  // ─── The settle (plain fields) ────────────────────────────────────────

  void _attach(DictationTarget t) {
    if (t is! DictationTextEditingController) return;
    _text = t;
    _settleSeen = t.settleSerial;
    t.addListener(_onText);
  }

  void _detach() {
    final t = _text;
    _text = null;
    _settle.stop();
    if (t == null) return;
    t.removeListener(_onText);
    // Nobody drives it any more: let it land at full (after the frame; the
    // field may be rebuilding).
    if (t.settlingRange != null) {
      runOutsideDictationFrame(() => t.setSettleProgress(1));
    }
  }

  void _onText() {
    final t = _text;
    if (t == null || !mounted || t.settleSerial == _settleSeen) return;
    _settleSeen = t.settleSerial;
    if (t.settlingRange == null) return;
    if (_reduce) {
      t.setSettleProgress(1);
    } else {
      _settle.forward(from: 0);
    }
  }

  void _onSettleTick() =>
      _text?.setSettleProgress(kDictationSettleCurve.transform(_settle.value));

  // ─── Session ──────────────────────────────────────────────────────────

  DictationPhase _phaseIn(DictationUiState? s) =>
      s != null && s.machine.targetId == widget.target.dictationId
          ? s.machine.phase
          : DictationPhase.idle;

  static bool _active(DictationPhase p) =>
      p == DictationPhase.listening || p == DictationPhase.finalising;

  void _onSession(DictationUiState? prev, DictationUiState next) {
    if (!mounted) return;
    final was = _phaseIn(prev);
    final now = _phaseIn(next);
    if (!_active(was) && now == DictationPhase.listening) {
      _announce(_l.dictation_listening);
    } else if (_active(was) && now == DictationPhase.idle) {
      _announce(_l.dictation_stopped);
    }
    final m = next.message;
    if (m != null &&
        next.messageTargetId == widget.target.dictationId &&
        next.messageSerial != (prev?.messageSerial ?? 0)) {
      _showMessage(m);
    }
  }

  void _announce(String text) =>
      SemanticsService.announce(text, Directionality.of(context));

  void _tap() {
    _hideMessage();
    unawaited(
      ref
          .read(dictationSessionProvider.notifier)
          .toggle(widget.target, explain: _explain),
    );
  }

  /// The calm first-use explanation; "Not now" asks nothing.
  Future<bool> _explain() async {
    if (!mounted) return false;
    final l = _l;
    return ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.info,
      title: l.dictation_permissionTitle,
      message: l.dictation_permissionBody,
      confirmText: l.dictation_permissionContinue,
      cancelText: l.dictation_permissionNotNow,
    );
  }

  // ─── Message ──────────────────────────────────────────────────────────

  void _showMessage(DictationMessage m) {
    _hold?.cancel();
    final box = context.findRenderObject();
    if (box is RenderBox && box.attached && box.hasSize) {
      // Above the mic, unless a field near the top leaves too little room;
      // the bubble scrolls inside whatever room its side has.
      final media = MediaQuery.of(context);
      final top = box.localToGlobal(Offset.zero).dy;
      final above = top - media.padding.top - Spacing.sm;
      final below =
          media.size.height -
          (top + box.size.height) -
          media.viewInsets.bottom -
          media.padding.bottom -
          Spacing.sm;
      _below = above < 160 && below > above;
      _room = (_below ? below : above).clamp(kMinInteractiveDimension, double.infinity);
    }
    setState(() {
      _message = m;
      _messageKey++;
    });
    _portal.show();
    _hold = Timer(kDictationMessageHold, _hideMessage);
  }

  void _hideMessage() {
    _hold?.cancel();
    _hold = null;
    if (!mounted || _message == null) return;
    _portal.hide();
    setState(() => _message = null);
  }

  void _openSettings() {
    _hideMessage();
    unawaited(ref.read(dictationPermissionsProvider).openSettings());
  }

  Widget _overlay(BuildContext context) {
    final m = _message;
    if (m == null) return const SizedBox.shrink();
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final x = rtl ? -1.0 : 1.0; // the bubble's trailing edge meets the mic's
    return Align(
      alignment: Alignment.topLeft,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: Alignment(x, _below ? 1 : -1),
        followerAnchor: Alignment(x, _below ? -1 : 1),
        offset: Offset(0, _below ? Spacing.xs : -Spacing.xs),
        child: TapRegion(
          onTapOutside: (_) => _hideMessage(),
          child: _Appear(
            key: ValueKey(_messageKey),
            reduce: _reduce,
            fromBelow: !_below,
            child: DictationMessageBubble(
              message: m,
              onDismiss: _hideMessage,
              maxHeight: _room,
              onOpenSettings:
                  m == DictationMessage.needsPermissionInSettings
                      ? _openSettings
                      : null,
            ),
          ),
        ),
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    ref.listen<DictationUiState>(dictationSessionProvider, _onSession);
    final id = widget.target.dictationId;
    // Only this mic's phase: other fields' partials don't rebuild it.
    final phase = ref.watch(
      dictationSessionProvider.select(
        (s) =>
            s.machine.targetId == id ? s.machine.phase : DictationPhase.idle,
      ),
    );
    final level = ref.read(dictationSessionProvider.notifier).level;
    _reduce = reduceMotionOf(context);
    final l = _l;
    final scheme = Theme.of(context).colorScheme;
    final enabled = widget.enabled;
    final active = _active(phase);
    final morph = _reduce ? Duration.zero : kDictationMorphDuration;
    final label = active ? l.dictation_stop : l.dictation_dictate;

    final iconColor =
        !enabled
            ? scheme.onSurface.withValues(alpha: 0.38)
            : switch (phase) {
              DictationPhase.idle => scheme.onSurfaceVariant,
              DictationPhase.preparing => scheme.primary,
              _ => scheme.onPrimaryContainer,
            };
    final glyph = Icon(
      switch (phase) {
        DictationPhase.idle => Icons.mic_none_rounded,
        DictationPhase.preparing => Icons.mic_rounded,
        _ => Icons.stop_rounded,
      },
      // listening and finalising share the stop glyph: no crossfade between.
      key: ValueKey(active ? 'active' : phase.name),
      size: 24,
      color: iconColor,
    );

    final face = SizedBox.square(
      dimension: kMinInteractiveDimension,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The level ring, behind the disc; it fades out while finishing.
          RepaintBoundary(
            child: AnimatedOpacity(
              opacity: phase == DictationPhase.listening ? 1 : 0,
              duration: morph,
              child: _LevelRing(
                level: level,
                reduce: _reduce,
                listening: phase == DictationPhase.listening,
                color: scheme.primary.withValues(alpha: 0.24),
              ),
            ),
          ),
          // The stop disc grows in under the glyph.
          AnimatedScale(
            scale: active ? 1 : 0.5,
            duration: morph,
            curve: kDictationSettleCurve,
            child: AnimatedOpacity(
              opacity: active ? 1 : 0,
              duration: morph,
              curve: kDictationSettleCurve,
              child: Container(
                width: _discSize,
                height: _discSize,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          // Getting ready: the ring fades in and out with the disc (gone
          // once faded, so nothing spins unseen).
          AnimatedSwitcher(
            duration: morph,
            switchInCurve: kDictationSettleCurve,
            switchOutCurve: kDictationSettleCurve,
            child:
                phase == DictationPhase.preparing
                    ? SizedBox.square(
                      key: const ValueKey('preparing'),
                      dimension: _discSize,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: scheme.primary.withValues(alpha: 0.6),
                        // Reduce motion: a still arc instead of a spinner.
                        value: _reduce ? 0.75 : null,
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
          IconCrossfade(duration: kDictationMorphDuration, child: glyph),
        ],
      ),
    );

    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: _overlay,
        child: Semantics(
          button: true,
          enabled: enabled,
          label: label,
          child: Tooltip(
            message: label,
            excludeFromSemantics: true,
            child: InkResponse(
              onTap: enabled ? _tap : null,
              radius: kMinInteractiveDimension / 2,
              highlightShape: BoxShape.circle,
              child: face,
            ),
          ),
        ),
      ),
    );
  }
}

/// Follows the smoothed level (0..1): radius 18 + 6·level, so a quiet room
/// hides it behind the disc and a voice breathes it out to the button's
/// edge. Each new reading eases over [kDictationLevelResponse], so the ring
/// glides between readings instead of stepping.
class _LevelRing extends StatelessWidget {
  const _LevelRing({
    required this.level,
    required this.reduce,
    required this.listening,
    required this.color,
  });

  final ValueListenable<double> level;
  final bool reduce;
  final bool listening;
  final Color color;

  static const double _base = _discSize / 2;
  static const double _swing = (kMinInteractiveDimension - _discSize) / 2;

  Widget _paint(double radius) => CustomPaint(
    size: const Size.square(kMinInteractiveDimension),
    painter: DictationLevelRingPainter(radius: radius, color: color),
  );

  @override
  Widget build(BuildContext context) {
    if (reduce) return _paint(20);
    return ValueListenableBuilder<double>(
      valueListenable: level,
      builder:
          (_, v, __) => TweenAnimationBuilder<double>(
            tween: Tween<double>(end: listening ? v.clamp(0.0, 1.0) : 0),
            duration: kDictationLevelResponse,
            curve: Curves.easeOut,
            builder: (_, x, __) => _paint(_base + _swing * x),
          ),
    );
  }
}

/// A soft filled circle centred in its box.
class DictationLevelRingPainter extends CustomPainter {
  const DictationLevelRingPainter({required this.radius, required this.color});

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      radius,
      Paint()
        ..color = color
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(DictationLevelRingPainter old) =>
      old.radius != radius || old.color != color;
}

/// The message's entrance: a short fade with a 4dp lift toward the mic's
/// opposite side. Reduce motion: there at once.
class _Appear extends StatelessWidget {
  const _Appear({
    super.key,
    required this.reduce,
    required this.fromBelow,
    required this.child,
  });

  final bool reduce;
  final bool fromBelow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduce) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: kSelectionDuration,
      curve: kDictationSettleCurve,
      builder:
          (_, t, c) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (fromBelow ? 1 : -1) * Spacing.xs * (1 - t)),
              child: c,
            ),
          ),
      child: child,
    );
  }
}
