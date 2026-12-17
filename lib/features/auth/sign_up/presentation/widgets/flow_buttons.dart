import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'dart:async';

import 'package:attune/app/documentations/legal_documentation/data/legal_documentation_data.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/ui/motion/step_motion.dart';
import 'package:attune/core/utils/constants.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_colors.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

/// The sign-in screens' buttons (Spec 1 §2.2–§2.3). Material 3 buttons from
/// the theme's colour scheme, at least 48 dp tall, with labels that wrap and
/// follow the phone's text size. Unlike AppButton they never pin the text
/// scale or play an entry animation, which §2.3 and the "never animated"
/// screens (X1, consent) need.
class FlowPrimaryButton extends StatefulWidget {
  const FlowPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.heroTag,
  });

  final String label;
  final VoidCallback? onPressed;

  /// When set, the button flies in from (or back to) the button with the
  /// same tag on the screen before, as [flowStartHeroTag]. Null: no hero.
  final Object? heroTag;

  /// Takes no taps at once, keeping its colours; only a wait longer than
  /// [ringDelay] swaps the label for a small progress ring, so a quick step
  /// never flashes one (§2.2).
  final bool busy;

  /// §2.2: nothing under 400 ms; past that, say something is happening.
  static const ringDelay = Duration(milliseconds: 400);

  @override
  State<FlowPrimaryButton> createState() => _FlowPrimaryButtonState();
}

class _FlowPrimaryButtonState extends State<FlowPrimaryButton> {
  Timer? _ringTimer;
  bool _showRing = false;

  /// Every button with a hero tag that is on screen, by tag: between two
  /// steps of one route the arriving one finds the leaving one here.
  static final Map<Object, Set<_FlowPrimaryButtonState>> _live = {};

  /// Arriving: where the leaving button with the same tag was, relative to
  /// this one. It shows there first, then glides home (owner 2026-11-28).
  Offset? _from;
  bool _looking = false;

  /// Leaving: an arriving button has taken over from this one.
  _FlowPrimaryButtonState? _successor;

  @override
  void initState() {
    super.initState();
    if (widget.busy) _startRingTimer();
    final tag = widget.heroTag;
    if (tag != null) _live.putIfAbsent(tag, () => {}).add(this);
  }

  /// This button's place in a step change, as of its last build (read by
  /// other buttons, never through this one's context).
  StepMotionPhase? _phase;

  /// Between two steps of one route a Hero can't fly: the arriving button
  /// appears exactly over the leaving one (same place, same look), and
  /// once the step's chrome is in, the leaving one goes and this one glides
  /// to its own place. Across routes the Hero itself flies, as before.
  void _findPredecessor(StepMotion motion) {
    if (_from != null || _looking || motion.reduce) return;
    final tag = widget.heroTag;
    if (tag == null) return;
    _looking = true;
    // After the frame: by then the leaving step has rebuilt as leaving.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _looking = false;
      if (!mounted || _from != null || _phase != StepMotionPhase.arriving) {
        return;
      }
      _FlowPrimaryButtonState? from;
      for (final other in _live[tag] ?? const <_FlowPrimaryButtonState>{}) {
        if (other != this && other._phase == StepMotionPhase.leaving) {
          from = other;
        }
      }
      if (from == null) return;
      final mine = context.findRenderObject();
      final theirs = from.context.findRenderObject();
      if (mine is! RenderBox || theirs is! RenderBox) return;
      if (!mine.attached || !theirs.attached) return;
      if (!mine.hasSize || !theirs.hasSize) return;
      final delta =
          theirs.localToGlobal(Offset.zero) - mine.localToGlobal(Offset.zero);
      if (delta.distance < 1) return;
      from._successor = this;
      setState(() => _from = delta);
    });
  }


  @override
  void didUpdateWidget(covariant FlowPrimaryButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new tag: registered under it, not the old one (review 2.14).
    if (oldWidget.heroTag != widget.heroTag) {
      final old = oldWidget.heroTag;
      if (old != null) _live[old]?.remove(this);
      final tag = widget.heroTag;
      if (tag != null) _live.putIfAbsent(tag, () => {}).add(this);
    }
    if (widget.busy && !oldWidget.busy) {
      _startRingTimer();
    } else if (!widget.busy && oldWidget.busy) {
      _ringTimer?.cancel();
      _showRing = false;
    }
  }

  void _startRingTimer() {
    _ringTimer?.cancel();
    _ringTimer = Timer(FlowPrimaryButton.ringDelay, () {
      if (mounted) setState(() => _showRing = true);
    });
  }

  @override
  void deactivate() {
    // Out of the tree (maybe for good): never someone's predecessor now.
    _phase = null;
    super.deactivate();
  }

  @override
  void dispose() {
    _ringTimer?.cancel();
    final tag = widget.heroTag;
    if (tag != null) _live[tag]?.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final button = _button(context);
    final motion = StepMotion.maybeOf(context);
    _phase = motion?.phase;
    if (motion == null || widget.heroTag == null) return button;
    if (motion.phase == StepMotionPhase.arriving) _findPredecessor(motion);
    // One wrapper chain throughout (no remount at the end of a change).
    return AnimatedBuilder(
      animation: motion.animation,
      child: button,
      builder: (context, child) {
        const hold = StepMotionChrome.handOver;
        final t = motion.animation.value;
        var offset = Offset.zero;
        var visible = true;
        final from = _from;
        if (motion.phase == StepMotionPhase.arriving && from != null) {
          final p = Curves.easeInOutCubic.transform(
            ((t - hold) / (1 - hold)).clamp(0.0, 1.0),
          );
          offset = from * (1 - p);
        } else if (motion.phase == StepMotionPhase.leaving &&
            (_successor?.mounted ?? false) &&
            t >= hold) {
          // The arriving button covers this one exactly by now.
          visible = false;
        }
        return Opacity(
          opacity: visible ? 1 : 0,
          child: Transform.translate(offset: offset, child: child),
        );
      },
    );
  }

  Widget _button(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = flowAccent(context);
    final busy = widget.busy;
    final label = widget.label;
    final button = SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed:
            busy || widget.onPressed == null
                ? null
                : () {
                  // The keyboard goes as the step's action is tapped, not
                  // only when the next step arrives (owner 2026-11-28).
                  FocusManager.instance.primaryFocus?.unfocus();
                  widget.onPressed!();
                },
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: colorScheme.onPrimary,
          // Busy is not disabled: the button keeps its look while it waits.
          disabledBackgroundColor: busy ? accent : null,
          disabledForegroundColor: busy ? colorScheme.onPrimary : null,
          minimumSize: const Size.fromHeight(48),
          padding: EdgeInsets.symmetric(
            horizontal: Spacing.md.w,
            vertical: Spacing.sm.h,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadiusTokens.xlAll,
          ),
        ),
        child:
            busy && _showRing
                ? SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.onPrimary,
                    semanticsLabel: label,
                  ),
                )
                : Text(label, textAlign: TextAlign.center),
      ),
    );
    final tag = widget.heroTag;
    if (tag == null) return button;
    return Hero(tag: tag, flightShuttleBuilder: flowButtonShuttle, child: button);
  }
}

/// The intro's Get started and Welcome's Continue: one button that moves
/// between the two screens (owner 2026-11-27).
const Object flowStartHeroTag = 'flow-start-button';

/// Welcome's back button and A1's: one button that holds still while the
/// screen changes under it (owner 2026-11-28).
const Object flowBackHeroTag = 'flow-back-button';

/// The hero flight between two different buttons: the shape follows the
/// flight while the first button fades into the second, so the colours
/// and the label change on the way, not at the end.
Widget flowButtonShuttle(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromContext,
  BuildContext toContext,
) {
  final from = (fromContext.widget as Hero).child;
  final to = (toContext.widget as Hero).child;
  // The route's animation runs 0→1 on push and 1→0 on pop, so the later
  // screen's button is shown in proportion to it either way.
  final later = direction == HeroFlightDirection.push ? to : from;
  final earlier = direction == HeroFlightDirection.push ? from : to;
  return Material(
    type: MaterialType.transparency,
    child: AnimatedBuilder(
      animation: animation,
      builder:
          (context, _) => Stack(
            fit: StackFit.expand,
            children: [
              Opacity(opacity: 1 - animation.value, child: earlier),
              Opacity(opacity: animation.value, child: later),
            ],
          ),
    ),
  );
}

class FlowSecondaryButton extends StatefulWidget {
  const FlowSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.textStyle,
    this.outlined = true,
  });

  final String label;

  /// False: no border, the label alone (owner 2026-12-17: Dating's "Not
  /// ready?"). Every other use keeps its outline.
  final bool outlined;

  /// The label's style; null keeps the theme's (owner 2026-12-15: Dating's
  /// "Not ready?" is a size smaller).
  final TextStyle? textStyle;
  final VoidCallback? onPressed;

  /// As [FlowPrimaryButton.busy]: takes no taps at once, keeping its
  /// colours, and only a wait longer than [FlowPrimaryButton.ringDelay]
  /// swaps the label for a small progress ring. A screen that runs this
  /// button's action shows its progress here, not on the primary.
  final bool busy;

  @override
  State<FlowSecondaryButton> createState() => _FlowSecondaryButtonState();
}

class _FlowSecondaryButtonState extends State<FlowSecondaryButton> {
  Timer? _ringTimer;
  bool _showRing = false;

  @override
  void initState() {
    super.initState();
    if (widget.busy) _startRingTimer();
  }

  @override
  void didUpdateWidget(covariant FlowSecondaryButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.busy && !oldWidget.busy) {
      _startRingTimer();
    } else if (!widget.busy && oldWidget.busy) {
      _ringTimer?.cancel();
      _showRing = false;
    }
  }

  void _startRingTimer() {
    _ringTimer?.cancel();
    _ringTimer = Timer(FlowPrimaryButton.ringDelay, () {
      if (mounted) setState(() => _showRing = true);
    });
  }

  @override
  void dispose() {
    _ringTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = flowAccent(context);
    final busy = widget.busy;
    final label = widget.label;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed:
            busy || widget.onPressed == null
                ? null
                : () {
                  // The keyboard goes as the step's action is tapped, not
                  // only when the next step arrives (owner 2026-11-28).
                  FocusManager.instance.primaryFocus?.unfocus();
                  widget.onPressed!();
                },
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          // Busy is not disabled: the button keeps its look while it waits.
          disabledForegroundColor: busy ? accent : null,
          side: widget.outlined ? BorderSide(color: accent) : BorderSide.none,
          textStyle: widget.textStyle,
          minimumSize: const Size.fromHeight(48),
          padding: EdgeInsets.symmetric(
            horizontal: Spacing.md.w,
            vertical: Spacing.sm.h,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadiusTokens.xlAll,
          ),
        ),
        child:
            busy && _showRing
                ? SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: accent,
                    semanticsLabel: label,
                  ),
                )
                : Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// A text link with a 48 dp target.
class FlowTextLink extends StatelessWidget {
  const FlowTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.alignment = AlignmentDirectional.center,
  });

  final String label;
  final VoidCallback onPressed;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: flowAccent(context),
          minimumSize: const Size(48, 48),
          padding: EdgeInsets.symmetric(horizontal: Spacing.sm.w),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// Opens a legal page in the in-app browser; false when it could not.
/// Tests replace it.
@visibleForTesting
Future<bool> Function(Uri url) legalPageOpener = _openInAppBrowser;

Future<bool> _openInAppBrowser(Uri url) async {
  try {
    return await launchUrl(url, mode: LaunchMode.inAppBrowserView);
  } catch (error) {
    debugPrint('[legal] could not open ${url.path}: ${error.runtimeType}');
    return false;
  }
}

/// The full Terms of Service on the Attune website, in the in-app browser
/// (owner 2026-11-27). Offline or with no browser, the read-only copy in the
/// app's documentation sheet opens instead. Welcome's, consent's and Dating
/// privacy's Terms links use it.
Future<void> showTermsSheet(BuildContext context) async {
  if (await legalPageOpener(Uri.parse(AppConstants.termsOfServiceUrl))) return;
  if (!context.mounted) return;
  await BottomSheetUtils.showDocumentationBottomSheet<void>(
    context: context,
    document: LegalDocumentationData.termsOfService(context),
    showButtons: false,
  );
}

/// Child Safety Standards on the Attune website, in the in-app browser
/// (owner 2026-12-02). There is no copy in the app, so offline it says so.
Future<void> showChildSafetyPage(BuildContext context) async {
  if (await legalPageOpener(Uri.parse(AppConstants.childSafetyUrl))) return;
  if (!context.mounted) return;
  context.showErrorSnackbar(
    AppLocalizations.of(context)!.auth_childSafetyPageFailed,
  );
}

/// The full Privacy Policy on the Attune website, in the in-app browser,
/// with the same fallback as [showTermsSheet].
Future<void> showPrivacySheet(BuildContext context) async {
  if (await legalPageOpener(Uri.parse(AppConstants.privacyPolicyUrl))) return;
  if (!context.mounted) return;
  await BottomSheetUtils.showDocumentationBottomSheet<void>(
    context: context,
    document: LegalDocumentationData.privacyPolicy(context),
    showButtons: false,
  );
}
