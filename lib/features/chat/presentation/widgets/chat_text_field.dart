import 'dart:async';
import 'dart:math' as math;
import 'package:attune/app/theme/chat_color_scheme.dart';

import 'package:attune/core/services/media/voice_recorder_service.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/core/ui/motion/icon_crossfade.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/ui/motion/scale_pop.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/widgets/chat_blur_scrim.dart';
import 'package:attune/features/chat/presentation/widgets/chat_liquid_grow.dart';
import 'package:attune/features/chat/presentation/widgets/rune_length_limiting_formatter.dart';
import 'voice_recording_bar.dart';
import 'voice_recording_scrim.dart';
import 'package:attune/features/chat/presentation/widgets/voice_mic_halo.dart';

/// The composer pill's elevation.
///
/// Public so anything that REPLACES the pill -- the staged-game bar --
/// can sit on the same surface rather than approximating it. Two
/// recipes for one visual role drift apart the first time either is
/// touched.
const List<BoxShadow> kComposerShadows = [
  BoxShadow(
    offset: Offset(0, 1),
    blurRadius: 1,
    spreadRadius: -1,
    color: Color(0x0F000000),
  ),
  BoxShadow(offset: Offset(0, 1), blurRadius: 1, color: Color(0x0A000000)),
  BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x08000000)),
];

Color _composerIconColor(ColorScheme colorScheme) {
  // The chat composer intentionally keys idle glyphs to the app's
  // background foreground token. Flutter now aliases this toward onSurface,
  // but keeping the token here preserves the requested visual contract in
  // one place.
  // ignore: deprecated_member_use
  return colorScheme.onBackground;
}

class ChatTextField extends StatefulWidget {
  const ChatTextField({
    super.key,
    required this.controller,
    required this.onSend,
    this.onAttachImage,
    this.onAttachVideo,
    this.onOpenTranslator,
    this.onVoiceMessageRecorded,
    this.onCaptureVideo,
    this.onAttachFile,
    this.onAttachCamera,
    this.onSharePlan,
    this.onShareContact,
    this.onSharePlace,
    this.onSendLongPress,
    this.onOpenGames,
    this.showAttachImage = false,
    this.showAttachVideo = false,
    this.showTranslator = false,
    this.showVoiceMessage = false,
    this.recorderFactory,
    this.showCaptureVideo = false,
    this.showGames = false,
    this.gameStaged = false,
    this.sendWithoutText = false,
    this.aiMode = false,
    this.onAiButtonTap,
    this.enabled = true,
    this.hintText,
    this.focusNode,
    this.composerTextKey,
    this.sendButtonColor,
    this.onSendButtonColor,
    this.haptics = const SystemHaptics(),
    this.recordingHaptics = const PlatformRecordingHaptics(),
    this.soundService,
    this.soundsEnabled = false,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback? onAttachImage;
  final VoidCallback? onAttachVideo;
  final VoidCallback? onOpenTranslator;

  /// Called once a press-and-hold recording completes with a valid
  /// (>= VoiceRecorderService.minDuration) recording. Not called at all for
  /// a slide-to-cancel or a too-short tap — those are silently discarded
  /// per the design spec.
  final void Function(VoiceRecording recording)? onVoiceMessageRecorded;

  /// Opens the ephemeral (view-once) "streak" camera capture flow.
  final VoidCallback? onCaptureVideo;

  /// Opens the share-a-place sheet. Null hides the Location entry.
  final VoidCallback? onSharePlace;

  // Spec 7's moments and Spec 8's "In a hard moment" moved to Chat details
  // (owner 2026-12-09): the attachment sheet keeps only things to send.

  /// Spec 8 (B3 (b)): long-press on send opens the repair tray; it never
  /// sends.
  final VoidCallback? onSendLongPress;

  /// File attach — placeholder for now, wired into the '+' sheet.
  final VoidCallback? onAttachFile;

  /// The ordinary camera (owner 2026-12-11): a photo or a video sent as a
  /// normal message, never a streak. Null hides the entry.
  final VoidCallback? onAttachCamera;

  /// Shares one of the couple's plans (owner 2026-12-11). Null hides it.
  final VoidCallback? onSharePlan;

  /// Shares a contact card (Contacts phase 1, 2026-12-11). Null hides it.
  final VoidCallback? onShareContact;

  /// Games entry point — placeholder for now, surfaced as its own composer
  /// action rather than hidden inside the attachment sheet.
  final VoidCallback? onOpenGames;

  final bool showAttachImage;
  final bool showAttachVideo;
  final bool showTranslator;
  final bool showVoiceMessage;

  /// Builds the recorder. Injectable so widget tests can drive the
  /// press/lock/cancel gestures without a microphone.
  final VoiceRecorderService Function()? recorderFactory;
  final bool showCaptureVideo;
  final bool showGames;

  /// A game is staged above the composer, waiting to be sent.
  ///
  /// Changes what the composer is FOR. It is no longer "write a message
  /// or attach something" -- the thing being sent is already chosen, and
  /// the field is now an optional note about it. So the attachment and
  /// voice entries leave (you cannot caption a game with a photo), the
  /// games icon stays so the choice can be changed, and Send is always
  /// available because there is something to send even with no text.
  final bool gameStaged;

  /// Send is live with no text: something is already being sent and the
  /// field is only its caption (a plan in ChatCardCaptionSheet, owner
  /// 2026-12-11). Unlike [gameStaged] nothing else in the composer changes.
  final bool sendWithoutText;

  /// The composer is addressing an AI session rather than the chat
  /// (spec §3.3).
  ///
  /// The same argument [gameStaged] makes, for a different payload: AI
  /// Send addresses the SESSION, not a message, and §4's nine commands
  /// take text. So the controls that send something other than text --
  /// attachments, the streak camera, the games picker, the microphone --
  /// have nowhere to put their payload and leave, exactly as they do
  /// for a staged game. §3.3's "restore on exit" is satisfied by this
  /// being read from the widget on every build and never copied into
  /// [State]: flipping it back rebuilds the full row.
  ///
  /// DEFAULTS FALSE AND MUST STAY SO. `ai_assist_enabled` is off in
  /// every environment and flips only after Plan D ships, and this
  /// widget has FOUR construction sites of which three are not chat
  /// (`debate_room_screen.dart`, `comment_thread_screen.dart`,
  /// `image_caption_screen.dart`). A caller that names neither this nor
  /// [onAiButtonTap] gets the composer unchanged, which
  /// `chat_text_field_ai_mode_test.dart`'s first group pins.
  final bool aiMode;

  /// Opens (or leaves) the AI session surface. **Null hides the entry
  /// point entirely, and that is the capability gate.**
  ///
  /// This widget reads no providers -- every optional control here is
  /// switched by a nullable callback plus a `show*` flag supplied by
  /// whoever builds it, and the AI button follows that convention
  /// rather than introducing the first `ref.watch` into a composer
  /// shared by four screens. The §12 capability read
  /// (`aiSessionCapabilitiesProvider`, field `.assist`) therefore lands
  /// at the chat construction site, which already has a `WidgetRef` and
  /// already resolves `showAttachImage`, `showTranslator` and
  /// `showVoiceMessage` from providers the same way. Plan D's Task 9
  /// owns that wiring; until it lands nothing passes this, so no AI
  /// button is drawn anywhere.
  ///
  /// Kept visible while [aiMode] is true: removing the control that
  /// entered the mode would leave no way out, which is the reason the
  /// games icon survives [gameStaged].
  final VoidCallback? onAiButtonTap;

  final bool enabled;
  /// Null shows the default "Message" hint.
  final String? hintText;

  /// Overrides the send button's fill AND the text field's focused border
  /// color, which otherwise both default to colorScheme.primary. Null (the
  /// default) keeps those defaults — 1:1 chat has no notion of "side" to
  /// tint by. DebateRoomScreen passes its FOR/AGAINST color here so the
  /// whole composer matches the side it's about to post to, the same way
  /// ForumPostBubble's own bubbles are tinted by side rather than always
  /// primary. Ignored when null.
  final Color? sendButtonColor;

  /// The icon's contrast color against [sendButtonColor] — e.g.
  /// colorScheme.onPrimary / colorScheme.onError, the same token pairing
  /// ForumPostBubble uses for its own bubble content. Only meaningful
  /// alongside [sendButtonColor]; ignored when that's null (the theme
  /// default IconButtonTheme already supplies the right onPrimary pairing).
  final Color? onSendButtonColor;

  /// Injected so tests can count the three transitions that must buzz:
  /// press-to-record, swipe-to-lock, and crossing into cancel.
  final Haptics haptics;

  /// Keeps iOS haptics physically available while the microphone owns the
  /// audio session. The recorder can reconfigure that session during start,
  /// so this is reasserted after [VoiceRecorderService.start] completes.
  final RecordingHaptics recordingHaptics;

  /// Optional because this composer is reused outside chat. ChatScreen
  /// supplies the shared sound service and the user's sound preference.
  final SoundService? soundService;
  final bool soundsEnabled;

  /// Optional external focus node — e.g. so a caller can programmatically
  /// focus the field (tapping "Reply" on a comment) without owning its
  /// own separately-created, never-attached FocusNode.
  final FocusNode? focusNode;

  /// Optional key on the editable text region. ChatScreen uses its measured
  /// screen rectangle as the launch point for the outgoing payload flight.
  final Key? composerTextKey;

  @override
  State<ChatTextField> createState() => _ChatTextFieldState();
}

/// A tappable icon with a small, fixed hit box — deliberately NOT
/// IconButton/AppIconButton, both of which reserve a much larger padded
/// tap target that made the composer row look sparse. GestureDetector
/// around a bare Icon keeps the row visually tight while still giving a
/// full, comfortable ~40x40 tap target via a transparent HitTestBehavior.
/// A composer action drawn outside the message pill on its own circular
/// surface. The attachment and microphone/send controls use this treatment.
///
/// Separate from [_ComposerIcon] because the two answer different
/// questions. Icons inside the pill act on the message being written and
/// sit on the pill's own surface; a satellite opens something else
/// entirely, and carries its own ground to say so.
/// A round composer control that sits BESIDE the pill rather than in it.
///
/// Public so the staged-game bar can use the real thing: it replaces the
/// composer, and its cancel and send controls are the same kind of
/// button as the camera satellite here. A local copy would drift from
/// this one the first time either was touched.
class ComposerSatellite extends StatelessWidget {
  const ComposerSatellite({
    super.key,
    this.icon,
    required this.onTap,
    this.tooltip,
    this.child,
    this.fillColor,
    this.iconColor,
    this.onLongPress,
  }) : assert(icon != null || child != null, 'Provide either icon or child');

  final IconData? icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final Widget? child;
  final Color? fillColor;
  final Color? iconColor;
  final VoidCallback? onLongPress;

  /// The satellite's diameter. Public so a caller can reserve the same
  /// space the composer does.
  static const double size = 48;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final enabled = onTap != null;

    final button = Semantics(
      button: true,
      label: tooltip,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.38,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: kComposerShadows,
          ),
          child: Material(
            color: fillColor ?? Theme.of(context).chatControlSurface,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              onLongPress: onLongPress,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: size,
                height: size,
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: 25,
                    color: iconColor ?? _composerIconColor(colorScheme),
                  ),
                  child: Center(child: child ?? Icon(icon)),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// Circular composer ground for gesture-owning controls such as the
/// press-and-drag microphone. It paints the same surface as a satellite
/// without inserting another gesture recognizer above the child.
class _ComposerSatelliteSurface extends StatelessWidget {
  const _ComposerSatelliteSurface({required this.child, required this.enabled});

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.38,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: kComposerShadows,
        ),
        child: Material(
          color: Theme.of(context).chatControlSurface,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: ComposerSatellite.size,
            height: ComposerSatellite.size,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _ComposerIcon extends StatelessWidget {
  const _ComposerIcon({
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.child,
    this.iconColor,
  }) : assert(icon != null || child != null, 'Provide either icon or child');

  final IconData? icon;
  final VoidCallback? onTap;
  final String? tooltip;

  /// Overrides the default Icon(icon) — used by the mic/send slots, which
  /// need IconCrossfade wrapping the glyph rather than a bare Icon.
  final Widget? child;

  final Color? iconColor;

  static const double _tapSize = 40;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final resolvedIconColor = iconColor ?? _composerIconColor(color);
    final content = IconTheme.merge(
      data: IconThemeData(color: resolvedIconColor, size: 24),
      child: child ?? Icon(icon),
    );

    final button = Opacity(
      opacity: onTap != null ? 1.0 : 0.38,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: _tapSize,
          height: _tapSize,
          child: Center(child: content),
        ),
      ),
    );

    if (tooltip == null || tooltip!.isEmpty) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class _ChatAttachAction {
  const _ChatAttachAction({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback? onTap;
}

class _ChatAttachScrim extends StatelessWidget {
  const _ChatAttachScrim({
    required this.animation,
    required this.anchorRect,
    required this.actions,
    required this.onDismiss,
    required this.onAction,
  });

  final Animation<double> animation;
  final Rect anchorRect;
  final List<_ChatAttachAction> actions;
  final VoidCallback onDismiss;
  final ValueChanged<_ChatAttachAction> onAction;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final horizontalInset = 24.w;
    final maxWidth = media.size.width - (horizontalInset * 2);
    final minMenuWidth = math.min(190.w, maxWidth);
    final maxMenuWidth = math.max(minMenuWidth, math.min(360.w, maxWidth));
    final longestTitleWidth =
        actions
            .map((action) => action.title.length)
            .fold<int>(
              0,
              (longest, length) => length > longest ? length : longest,
            ) *
        12.0.w;
    final menuWidth =
        (longestTitleWidth + 118.w)
            .clamp(minMenuWidth, maxMenuWidth)
            .toDouble();
    final maxRight = math.max(
      horizontalInset,
      media.size.width - menuWidth - horizontalInset,
    );
    final right =
        (media.size.width - anchorRect.right)
            .clamp(horizontalInset, maxRight)
            .toDouble();
    final rowHeight = 54.h;
    final gap = 8.h;
    final closeGap = 14.h;
    final closeSize = 48.h;
    final menuHeight =
        (actions.length * rowHeight) +
        ((actions.length - 1) * gap) +
        closeGap +
        closeSize;
    // The highest the menu can sit and still fit below the status bar. On a
    // short screen (landscape, large text, every option on) that is below
    // the lowest it may sit, and clamp() threw with the bounds crossed: the
    // menu then sits as low as allowed (owner 2026-12-12).
    final minBottom = media.padding.bottom + 86.h;
    final maxBottom = math.max(
      minBottom,
      media.size.height - menuHeight - media.padding.top - 32.h,
    );
    final bottom =
        (media.size.height - anchorRect.top + 18.h)
            .clamp(minBottom, maxBottom)
            .toDouble();
    final rowsMaxHeight = math.max(
      0.0,
      media.size.height -
          bottom -
          media.padding.top -
          16.h -
          closeGap -
          closeSize,
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(animation.value);
        return Stack(
          children: [
            Positioned.fill(
              child: ChatBlurScrim(progress: t, onTap: onDismiss),
            ),
            Positioned(
              right: right,
              bottom: bottom,
              width: menuWidth,
              child: Material(
                color: Colors.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Room left below the status bar. On a short screen the
                    // rows scroll there, the ones nearest the paperclip
                    // showing first; otherwise this is just their height.
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: rowsMaxHeight),
                      child: SingleChildScrollView(
                        reverse: true,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (
                              var index = 0;
                              index < actions.length;
                              index++
                            ) ...[
                              // As Quick actions (owner 2026-12-10): the
                              // close button grows out of the paperclip, the
                              // rows cascade up above it, each growing
                              // liquid.
                              _ChatAttachFloatingRow(
                                action: actions[index],
                                closing:
                                    animation.status ==
                                    AnimationStatus.reverse,
                                value: animation.value,
                                cascadeIndex: actions.length - index,
                                onTap: () => onAction(actions[index]),
                              ),
                              if (index != actions.length - 1)
                                SizedBox(height: gap),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: closeGap),
                    _ChatAttachCloseButton(
                      value: animation.value,
                      closing: animation.status == AnimationStatus.reverse,
                      buttonRect: anchorRect,
                      onTap: onDismiss,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ChatAttachFloatingRow extends StatelessWidget {
  const _ChatAttachFloatingRow({
    required this.action,
    required this.onTap,
    required this.value,
    required this.cascadeIndex,
    this.closing = false,
  });

  final _ChatAttachAction action;
  final VoidCallback onTap;

  /// The menu's linear 0 to 1 (1 to 0 when closing).
  final double value;

  /// 1 for the row just above the close button, counting up the menu
  /// (0 is the close button, grown from the paperclip).
  final int cascadeIndex;

  final bool closing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foreground =
        action.onTap == null
            ? colorScheme.onSurface.withValues(alpha: 0.42)
            : colorScheme.onSurface;
    final surface =
        action.onTap == null
            ? colorScheme.surface.withValues(alpha: 0.72)
            : colorScheme.surface;

    final row = Material(
            color: surface,
            borderRadius: BorderRadius.circular(40),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: action.onTap == null ? null : onTap,
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(22.w, 0, 8.w, 0),
                child: SizedBox(
                  height: 54.h,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(end: 18.w),
                          child: Text(
                            action.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              color: foreground,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      _ChatAttachTrailingIcon(
                        icon: action.icon,
                        foreground: foreground,
                      ),
                    ],
                  ),
                ),
              ),
              ),
            );
    final fill = surface;
    return LiquidCascade(
      progress: liquidStagger(value, cascadeIndex),
      closing: closing,
      fill: fill,
      child: row,
    );
  }
}

class _ChatAttachTrailingIcon extends StatelessWidget {
  const _ChatAttachTrailingIcon({required this.icon, required this.foreground});

  final IconData icon;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 40.h,
      height: 40.h,
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: 0.08),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: foreground, size: 22.h),
    );
  }
}

class _ChatAttachCloseButton extends StatelessWidget {
  const _ChatAttachCloseButton({
    required this.value,
    required this.closing,
    required this.buttonRect,
    required this.onTap,
  });

  /// The menu's linear 0 to 1 (1 to 0 when closing).
  final double value;
  final bool closing;

  /// The paperclip, on screen: the close button grows out of it and back
  /// into it, as Quick actions' first pill does from the heart (owner
  /// 2026-12-10).
  final Rect buttonRect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LiquidGrow(
      originRect: buttonRect,
      value: value,
      closing: closing,
      fill: colorScheme.surface,
      child: Material(
        color: colorScheme.surface,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox.square(
            dimension: 48.h,
            child: Icon(
              Icons.close_rounded,
              color: colorScheme.onSurface,
              size: 26.h,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatTextFieldState extends State<ChatTextField>
    with TickerProviderStateMixin {
  int _sendPulse = 0;

  /// One instance per field: it remembers whether the person was already
  /// told during this at-limit episode, so rapid keystrokes at the limit
  /// show a single notice.
  late final RuneLengthLimitingTextInputFormatter _limitFormatter =
      RuneLengthLimitingTextInputFormatter(
        Message.maxContentRunes,
        onTruncated: _onDraftTruncated,
      );

  void _onDraftTruncated() {
    if (!mounted) return;
    context.showWarningSnackbar(
      overLimitPasteNotice(AppLocalizations.of(context)!),
    );
  }

  VoiceRecorderService? _recorder;
  bool _isRecording = false;

  /// True between the press and start() completing. The gesture can end
  /// inside that window, which must not be dropped.
  bool _startInFlight = false;
  bool _releasedDuringStart = false;
  bool _isCancelling = false;
  Duration _elapsed = Duration.zero;
  Timer? _elapsedTicker;

  /// Held vs locked. In the locked stage the finger is up and the bar's own
  /// delete/pause/send controls drive the recording instead of the gesture.
  VoiceRecordingStage _stage = VoiceRecordingStage.held;
  bool _isPaused = false;

  /// Leaving the screen pauses a recording in progress (stories Wave 3).
  late final AppLifecycleListener _lifecycle;

  /// A real leave (hidden/paused) landed while start() was still running:
  /// pause the recording as soon as it has started.
  bool _awayDuringStart = false;

  /// This leave already locked and paused the recording: the rest of an
  /// inactive -> hidden -> paused burst does nothing (and buzzes nothing).
  bool _awayPausing = false;

  /// How far the finger has travelled toward the lock (0.0-1.0), driving
  /// the lock pill's fill/rise.
  double _lockProgress = 0.0;

  /// Rolling live-amplitude history for the recording waveform. Capped at
  /// [_maxLevels] because only the newest samples are ever drawn — an
  /// unbounded list would grow for the full 5-minute maximum recording
  /// while the extra samples stayed permanently off-screen.
  final List<double> _levels = <double>[];
  static const int _maxLevels = 96;

  // Drag-LEFT-to-cancel threshold, in logical pixels from the initial press
  // point. Chosen to be comfortably beyond an accidental small finger
  // wobble during a normal hold, but well within a deliberate drag.
  /// Deliberately BELOW the lock threshold. A leftward swipe carries
  /// upward drift, so a cancel that completes later than the lock never
  /// fires at all -- the recording locks and then sends, which is the
  /// opposite of what the user asked for.
  static const double _cancelDragThreshold = 56.0;

  /// Upward drag distance that locks the recording. Larger than the cancel
  /// threshold's counterpart because locking is the stickier, harder-to-
  /// undo outcome — an accidental lock strands the user in a recording
  /// they have to explicitly delete.
  /// Matches where VoiceLockPill is actually drawn (62px above the
  /// composer). The threshold was 100px against a pill at 62, so the
  /// finger reached the padlock and nothing happened -- it locked only
  /// 38px PAST the visible target, which reads as the gesture not
  /// working at all.
  static const double _lockDragThreshold = 62.0;

  bool get _hasText => widget.controller.text.trim().isNotEmpty;

  int _estimatedComposerLines({
    required BuildContext context,
    required TextStyle style,
    required double maxWidth,
  }) {
    final text = widget.controller.text;
    if (text.isEmpty) return 1;

    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      maxLines: 5,
    )..layout(maxWidth: maxWidth.clamp(1.0, double.infinity));

    final lines = painter.computeLineMetrics().length;
    painter.dispose();
    return lines.clamp(1, 5);
  }

  /// Drives the recording scrim's fade. An OverlayEntry rather than a
  /// route: a route pushed mid-gesture moves the pointer to a new
  /// Navigator layer and breaks the drag lock and cancel both read from.
  late final AnimationController _scrimController;
  OverlayEntry? _scrimEntry;
  late final AnimationController _attachController;
  OverlayEntry? _attachEntry;

  /// Measures where the mic actually sits, so the scrim can draw it at the
  /// same point rather than at a computed guess.
  final GlobalKey _micKey = GlobalKey();
  final GlobalKey _attachKey = GlobalKey();

  /// The scrim reads its live values from here rather than from a rebuild
  /// of this State. An OverlayEntry is a separate element subtree, so
  /// marking it dirty from this widget's build() is the framework's
  /// "markNeedsBuild during build" error; a notifier lets the overlay
  /// rebuild itself on its own schedule.
  final ValueNotifier<VoiceScrimData> _scrimData = ValueNotifier(
    const VoiceScrimData(),
  );

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state == AppLifecycleState.resumed) {
          _awayPausing = false;
          _awayDuringStart = false;
          return;
        }
        // Only a real leave: the first-use microphone alert is an
        // `inactive` alone, and must not cut a recording still starting.
        if (_startInFlight &&
            (state == AppLifecycleState.hidden ||
                state == AppLifecycleState.paused)) {
          _awayDuringStart = true;
        }
        _onAppAway();
      },
    );
    _scrimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 180),
    );
    _attachController = AnimationController(
      vsync: this,
      // As Quick actions (owner 2026-12-10).
      duration: chatLiquidOpenDuration,
      reverseDuration: chatLiquidCloseDuration,
    );
  }

  void _showScrim() {
    if (_scrimEntry != null) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final box = _micKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final micRect = box.localToGlobal(Offset.zero) & box.size;

    final entry = OverlayEntry(
      builder:
          (_) => VoiceRecordingScrim(
            animation: _scrimController,
            data: _scrimData,
            micRect: micRect,
            onCancel:
                () => unawaited(_cancelRecording(fromDeleteControl: true)),
            onSend: () => unawaited(_finishRecording()),
            onTogglePause: () => unawaited(_togglePause()),
          ),
    );
    _scrimEntry = entry;
    overlay.insert(entry);
    _syncScrim();
    _scrimController.forward();
  }

  /// Pushes the live values the scrim draws. Writing a notifier rather
  /// than marking the entry dirty keeps this safe to call from build.
  void _syncScrim() {
    if (_scrimEntry == null) return;
    _scrimData.value = VoiceScrimData(
      elapsed: _elapsed,
      amplitude: _levels.isEmpty ? 0.0 : _levels.last,
      levels: List<double>.unmodifiable(_levels),
      isCancelling: _isCancelling,
      progress:
          _elapsed.inMilliseconds /
          VoiceRecorderService.maxDuration.inMilliseconds,
      lockProgress: _lockProgress,
      isLocked: _stage == VoiceRecordingStage.locked,
      isPaused: _isPaused,
    );
  }

  Future<void> _hideScrim() async {
    final entry = _scrimEntry;
    if (entry == null) return;
    // The field is NOT cleared before the await: dispose() reads it to
    // decide whether an overlay still needs taking down, and a dispose
    // landing inside the fade would otherwise see null, skip removal, and
    // leave the scrim covering the whole app forever.
    try {
      await _scrimController.reverse();
    } on TickerCanceled {
      // Disposed mid-fade; dispose() owns the removal from here.
      return;
    }
    if (!identical(_scrimEntry, entry)) return;
    _scrimEntry = null;
    entry.remove();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _lifecycle.dispose();
    _elapsedTicker?.cancel();
    // Removed directly, not via _hideScrim: an overlay entry outlives this
    // State unless taken down here, and awaiting a reverse during dispose
    // would tick a disposed controller.
    _scrimEntry?.remove();
    _scrimEntry = null;
    _attachEntry?.remove();
    _attachEntry = null;
    _scrimController.dispose();
    _attachController.dispose();
    _scrimData.dispose();
    // Detach the level listener before disposing — the service disposes its
    // ValueNotifier, and a listener still attached to it would fire against
    // a disposed notifier.
    final recorder = _recorder;
    if (recorder != null) _releaseRecorder(recorder);
    unawaited(widget.recordingHaptics.disable());
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  /// Send works with an empty field: a staged game, or a caption screen.
  bool get _sendableEmpty => widget.gameStaged || widget.sendWithoutText;

  void _handleSend() {
    // A staged game is sendable on its own: the caption is optional.
    if (!(widget.enabled && (_hasText || _sendableEmpty))) return;
    final focusNode = widget.focusNode;
    final retainComposerFocus = focusNode?.hasFocus ?? false;
    setState(() => _sendPulse++);
    widget.onSend();

    // Sending is a continuation of composing, so a send-triggered rebuild or
    // platform keyboard action must not strand focus on the root scope. Do
    // this on the next frame (after the controller clear/rebuild), but never
    // steal focus if the send navigated away or the composer was already
    // unfocused. There is no async completion hook here, so a user dismissing
    // the keyboard after this frame remains in control.
    if (retainComposerFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted ||
            widget.focusNode != focusNode ||
            ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
        focusNode?.requestFocus();
      });
    }
  }

  void _handleAttachTap(BuildContext context) {
    _showAttachOverlay();
  }

  List<_ChatAttachAction> _attachActions() {
    return [
      // One entry for both (owner 2026-12-11): the phone's own gallery,
      // photos and videos together, several at once, as WhatsApp and
      // iMessage have it. The chat decides what may be picked.
      if (widget.showAttachImage || widget.showAttachVideo)
        _ChatAttachAction(
          title: AppLocalizations.of(context)!.chat_attachPhotosVideos,
          icon: Icons.photo_library_outlined,
          onTap:
              widget.showAttachImage
                  ? widget.onAttachImage
                  : widget.onAttachVideo,
        ),
      if (widget.onAttachCamera != null)
        _ChatAttachAction(
          title: AppLocalizations.of(context)!.chat_attachCamera,
          icon: Icons.photo_camera_outlined,
          onTap: widget.onAttachCamera,
        ),
      if (widget.onAttachFile != null)
        _ChatAttachAction(
          // Documents, not Files (owner 2026-12-12): it takes documents
          // only (PDF, Word, Excel, PowerPoint, text, CSV), as WhatsApp's.
          title: AppLocalizations.of(context)!.chat_mediaDocuments,
          icon: Icons.insert_drive_file_outlined,
          onTap: widget.onAttachFile,
        ),
      if (widget.onSharePlan != null)
        _ChatAttachAction(
          title: AppLocalizations.of(context)!.chat_attachPlans,
          icon: Icons.event_note_outlined,
          onTap: widget.onSharePlan,
        ),
      if (widget.onShareContact != null)
        _ChatAttachAction(
          title: AppLocalizations.of(context)!.chat_contact,
          icon: Icons.person_outline,
          onTap: widget.onShareContact,
        ),
      _ChatAttachAction(
        title: AppLocalizations.of(context)!.chat_attachLocation,
        icon: Icons.location_on_outlined,
        // Was wired to onAttachFile, which would have opened a file
        // picker. Now shares a place the user describes themselves.
        onTap: widget.onSharePlace,
      ),
    ];
  }

  void _showAttachOverlay() {
    if (_attachEntry != null) {
      unawaited(_hideAttachOverlay());
      return;
    }

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final box = _attachKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final anchorRect = box.localToGlobal(Offset.zero) & box.size;
    final actions = _attachActions();
    if (actions.isEmpty) return;

    final entry = OverlayEntry(
      builder:
          (_) => _ChatAttachScrim(
            animation: _attachController,
            anchorRect: anchorRect,
            actions: actions,
            onDismiss: () => unawaited(_hideAttachOverlay()),
            onAction: (action) => unawaited(_selectAttachAction(action)),
          ),
    );

    _attachEntry = entry;
    overlay.insert(entry);
    widget.haptics.light();
    _attachController.forward(from: 0);
  }

  Future<void> _selectAttachAction(_ChatAttachAction action) async {
    await _hideAttachOverlay();
    if (!mounted) return;
    action.onTap?.call();
  }

  Future<void> _hideAttachOverlay() async {
    final entry = _attachEntry;
    if (entry == null) return;
    try {
      await _attachController.reverse();
    } on TickerCanceled {
      return;
    }
    if (!identical(_attachEntry, entry)) return;
    _attachEntry = null;
    entry.remove();
  }

  Future<void> _startRecording() async {
    if (!widget.enabled || _isRecording || _startInFlight) return;
    _startInFlight = true;
    _releasedDuringStart = false;
    _dragOffset = Offset.zero;
    // This native opt-in must happen before the physical haptic. iOS
    // suppresses haptics while an audio-input session is active by default;
    // enabling it on every take also covers immediate repeat recordings.
    await widget.recordingHaptics.enable();
    if (!mounted) {
      _startInFlight = false;
      return;
    }
    widget.haptics.light();
    // Raised BEFORE the permission and start awaits, not after: on a
    // first-ever recording the OS permission sheet can sit up for seconds,
    // and the finger was held on the mic with nothing on screen the whole
    // time (checklist 5.2 — first feedback within 200ms even when the full
    // operation is bounded by an external dependency).
    _showScrim();

    final recorder = (widget.recorderFactory ?? VoiceRecorderService.new)();
    final granted = await recorder.requestPermission();
    if (!granted) {
      recorder.dispose();
      unawaited(widget.recordingHaptics.disable());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.chat_micAccessNeeded,
          ),
          action: SnackBarAction(
            label: AppLocalizations.of(context)!.chat_settings,
            onPressed: () {
              openAppSettings();
            },
          ),
        ),
      );
      _startInFlight = false;
      unawaited(_hideScrim());
      return;
    }

    try {
      await recorder.start();
      // The record plugin may replace AVAudioSession configuration while it
      // starts. Reassert after that configuration has settled.
      await widget.recordingHaptics.enable();
    } on VoiceRecordingException {
      recorder.dispose();
      unawaited(widget.recordingHaptics.disable());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.chat_recordStartFailed),
        ),
      );
      _startInFlight = false;
      unawaited(_hideScrim());
      return;
    }

    // Elapsed comes from the service (which subtracts paused spans) rather
    // than a local wall-clock difference, so the timer the user watches and
    // the durationMs eventually persisted can never disagree.
    _elapsedTicker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted) return;
      setState(() => _elapsed = recorder.elapsed);
      _syncScrim();
    });

    recorder.currentLevel.addListener(_onLevel);

    setState(() {
      _recorder = recorder;
      _isRecording = true;
      _isCancelling = false;
      _stage = VoiceRecordingStage.held;
      _isPaused = false;
      _lockProgress = 0.0;
      _levels.clear();
      _elapsed = Duration.zero;
    });

    _startInFlight = false;
    final awayDuringStart = _awayDuringStart;
    _awayDuringStart = false;

    // The finger came up while start() was still awaiting permission or the
    // plugin. Without this the end handler already returned (it saw
    // _isRecording == false) and nothing would ever stop the recorder --
    // the mic would stay live with no UI attached to it.
    if (_releasedDuringStart) {
      _releasedDuringStart = false;
      await _finishRecording();
      return;
    }
    // Attune left while this was starting (fix round 1): no microphone
    // behind the cover.
    if (awayDuringStart &&
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      _onAppAway();
    }
  }

  /// Appends one live amplitude sample, dropping the oldest once the
  /// on-screen capacity is exceeded.
  void _onLevel() {
    final recorder = _recorder;
    if (recorder == null || !mounted) return;
    setState(() {
      _levels.add(recorder.currentLevel.value);
      if (_levels.length > _maxLevels) _levels.removeAt(0);
    });
    _syncScrim();
  }

  /// Detaches this widget from a recorder and releases it. Centralized
  /// because every teardown path (cancel, send, dispose, error) must
  /// remove the level listener before disposing — a listener left attached
  /// to a disposed notifier throws on the next sample.
  void _releaseRecorder(VoiceRecorderService recorder) {
    recorder.currentLevel.removeListener(_onLevel);
    recorder.dispose();
    if (identical(_recorder, recorder)) _recorder = null;
  }

  /// Accumulated drag from the press origin. Pan reports deltas, where
  /// long-press reported an absolute offset from origin.
  Offset _dragOffset = Offset.zero;

  void _onRecordPointerMove(Offset delta) {
    _dragOffset += delta;
    _applyRecordDrag(_dragOffset);
  }

  void _applyRecordDrag(Offset offset) {
    if (!_isRecording) return;
    // Once locked the finger is irrelevant — the bar's own controls take
    // over, and further drag must not re-arm cancel.
    if (_stage == VoiceRecordingStage.locked) return;

    final up = -offset.dy;

    // Cancel is a LEFTWARD drag (matching the "slide to cancel ‹" hint and
    // WhatsApp's own gesture); lock is an UPWARD one. Previously cancel was
    // bound to the upward drag, which is the same direction as the lock —
    // the two would have been indistinguishable.
    final isCancelling = -offset.dx > _cancelDragThreshold;
    final lockProgress = (up / _lockDragThreshold).clamp(0.0, 1.0);

    if (up >= _lockDragThreshold && !isCancelling) {
      _lockRecording();
      return;
    }

    // Rising edge only: firing on every move while the finger is left of
    // the threshold turns one gesture into a continuous rattle.
    if (isCancelling && !_isCancelling) widget.haptics.medium();

    if (isCancelling != _isCancelling || lockProgress != _lockProgress) {
      setState(() {
        _isCancelling = isCancelling;
        _lockProgress = lockProgress;
      });
      _syncScrim();
    }
  }

  /// Promotes a held recording to the locked stage: the finger can lift
  /// and recording continues under the bar's delete/pause/send controls.
  void _lockRecording({bool haptic = true}) {
    if (_stage == VoiceRecordingStage.locked) return;
    if (haptic) widget.haptics.medium();
    setState(() {
      _stage = VoiceRecordingStage.locked;
      _isCancelling = false;
      _lockProgress = 1.0;
    });
    _syncScrim();
  }

  Future<void> _onRecordDragEnd() async {
    // Released before start() finished: remember it, and _startRecording
    // finishes the recording as soon as it has one to finish.
    if (_startInFlight) {
      _releasedDuringStart = true;
      return;
    }
    if (!_isRecording) return;
    // Locked: lifting the finger is exactly what locking is FOR. Recording
    // continues; the bar's delete/pause/send controls own it from here.
    if (_stage == VoiceRecordingStage.locked) return;

    if (_isCancelling) {
      await _cancelRecording();
      return;
    }
    await _finishRecording();
  }

  /// Discards the recording and its file. Shared by the slide-to-cancel
  /// gesture and the locked stage's delete button.
  Future<void> _cancelRecording({bool fromDeleteControl = false}) async {
    final recorder = _recorder;
    // A slide-to-cancel already buzzed as the finger crossed its threshold;
    // the explicit locked delete button has no earlier destructive beat.
    if (recorder != null && fromDeleteControl) widget.haptics.medium();
    _stopTicker();
    if (mounted) {
      setState(() {
        _isRecording = false;
        _isCancelling = false;
        _stage = VoiceRecordingStage.held;
        _isPaused = false;
        _lockProgress = 0.0;
        _levels.clear();
      });
    }
    if (recorder == null) return;
    try {
      await recorder.cancel();
    } finally {
      _releaseRecorder(recorder);
      await widget.recordingHaptics.disable();
    }
    _playSound(AppSound.voiceDelete);
  }

  /// Stops and hands off the recording. Shared by releasing the hold and
  /// the locked stage's send button.
  Future<void> _finishRecording() async {
    final recorder = _recorder;
    if (recorder != null) widget.haptics.medium();
    _stopTicker();
    if (mounted) {
      setState(() {
        _isRecording = false;
        _isCancelling = false;
        _stage = VoiceRecordingStage.held;
        _isPaused = false;
        _lockProgress = 0.0;
        _levels.clear();
      });
    }

    if (recorder == null) return;

    VoiceRecording? completed;
    try {
      final recording = await recorder.stop();
      if (recording.durationMs >=
          VoiceRecorderService.minDuration.inMilliseconds) {
        completed = recording;
      }
      // A too-short recording is silently discarded per the design spec —
      // no callback, no error.
    } on VoiceRecordingException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.chat_recordSendFailed,
            ),
          ),
        );
      }
    } finally {
      _releaseRecorder(recorder);
      await widget.recordingHaptics.disable();
    }

    if (completed != null) {
      // The recorder is closed before any app audio is allowed to play, so
      // this confirmation cannot become part of the voice note itself.
      _playSound(AppSound.voiceSend);
      widget.onVoiceMessageRecorded?.call(completed);
    }
  }

  /// Stories Wave 3: the chat stays mounted behind the privacy cover now,
  /// so leaving Attune no longer disposes, and loses, a recording. One in
  /// progress is locked (if still held) and paused instead -- kept for the
  /// person to resume, send or delete -- and the microphone stops. A
  /// recording still starting is left alone: the first-use microphone
  /// alert is itself an `inactive`.
  void _onAppAway() {
    if (!_isRecording || _startInFlight || _awayPausing) return;
    // Silent (fix round 1): nobody feels a buzz behind the cover, and a
    // burst of states would otherwise buzz once per state.
    _awayPausing = true;
    if (_stage != VoiceRecordingStage.locked) _lockRecording(haptic: false);
    if (!(_recorder?.isPaused ?? true)) {
      unawaited(_togglePause(haptic: false));
    }
  }

  /// The system took the touch (a Control Centre pull, an Android swipe
  /// home, a call) -- not the person lifting their finger. A held
  /// recording is locked and kept for the bar's controls, never sent; the
  /// leave that follows pauses it (fix round 1). A start still in flight
  /// or a slide-to-cancel keeps the release path.
  void _onRecordPointerCancel() {
    if (_isRecording &&
        !_startInFlight &&
        _stage == VoiceRecordingStage.held &&
        !_isCancelling) {
      _lockRecording();
      return;
    }
    unawaited(_onRecordDragEnd());
  }

  /// Locked-stage pause/resume. A failure here leaves the recording
  /// running rather than desyncing the UI from the recorder's real state.
  Future<void> _togglePause({bool haptic = true}) async {
    final recorder = _recorder;
    if (recorder == null) return;
    try {
      if (recorder.isPaused) {
        await recorder.resume();
      } else {
        await recorder.pause();
      }
    } on VoiceRecordingException {
      return;
    }
    if (mounted) {
      setState(() => _isPaused = recorder.isPaused);
      _syncScrim();
    }
    if (!haptic) return;
    if (recorder.isPaused) {
      widget.haptics.medium();
    } else {
      widget.haptics.light();
    }
  }

  void _playSound(AppSound sound) {
    if (!widget.soundsEnabled) return;
    widget.soundService?.play(sound);
  }

  /// Called by both stop paths — cancel and finish — and nowhere else,
  /// so taking the scrim down here means neither path can leave it up.
  void _stopTicker() {
    _elapsedTicker?.cancel();
    _elapsedTicker = null;
    unawaited(_hideScrim());
  }

  @override
  Widget build(BuildContext context) {
    // A staged game is the attachment. Offering the sheet as well would
    // invite a photo the send path has nowhere to put. AI mode is the
    // same problem: the send path is a session command (§4.1), which
    // carries text only.
    final showAttachSheet =
        !widget.gameStaged &&
        !widget.aiMode &&
        (widget.showAttachImage ||
            widget.showAttachVideo ||
            widget.onAttachCamera != null ||
            widget.onSharePlan != null ||
            widget.onShareContact != null ||
            widget.onAttachFile != null ||
            // Location is always in the sheet: with every other entry
            // switched off, the paperclip still leads to it.
            widget.onSharePlace != null);
    final colorScheme = Theme.of(context).colorScheme;

    // Extracted so the recording composer can place the SAME mic
    // beside the bar. Previously the bar replaced the entire icon
    // row, so the mic, its halo and its progress ring were not on
    // screen at all while recording.
    // Reads the mic's laid-out position. Null before first layout, which
    // is why the scrim is raised after the recording state is set rather
    // than before.
    final micSlot = Semantics(
      key: _micKey,
      button: true,
      label: AppLocalizations.of(context)!.chat_recordHold,
      // Press, not long-press: the mic is a
      // press-and-hold control, so binding start to
      // onLongPressStart gave it a ~500ms dead zone in
      // which the user is already holding, sees nothing,
      // and gets no recording at all if they release.
      // A raw pan recognizer starts on touch-down and
      // reports drags in the same gesture, which is what
      // lock (up) and cancel (left) need.
      // A raw Listener rather than GestureDetector's
      // pan callbacks: pan does not report an end for a
      // press with no movement, so a quick
      // press-and-release never stopped the recorder.
      // Pointer events always pair down with up/cancel.
      child: Listener(
        onPointerDown: (_) => unawaited(_startRecording()),
        onPointerMove: (event) => _onRecordPointerMove(event.delta),
        onPointerUp: (_) => unawaited(_onRecordDragEnd()),
        onPointerCancel: (_) => _onRecordPointerCancel(),
        behavior: HitTestBehavior.opaque,
        child: Opacity(
          opacity: widget.enabled ? 1.0 : 0.38,
          child: SizedBox(
            width: _ComposerIcon._tapSize,
            height: _ComposerIcon._tapSize,
            child: Center(
              child: VoiceMicHalo(
                amplitude: _levels.isEmpty ? 0.0 : _levels.last,
                isRecording: _isRecording,
                isLocked: _stage == VoiceRecordingStage.locked,
                progress:
                    _elapsed.inMilliseconds /
                    VoiceRecorderService.maxDuration.inMilliseconds,
                // While recording, VoiceMicHalo sets onPrimary against
                // its filled disc; overriding it here would paint the
                // glyph the same colour as the surface behind it.
                child: IconTheme.merge(
                  data: IconThemeData(
                    color:
                        _isRecording ? null : _composerIconColor(colorScheme),
                    size: 24,
                  ),
                  child: IconCrossfade(
                    child: Icon(
                      _isRecording ? Icons.mic_rounded : Icons.mic_none_rounded,
                      key: ValueKey(_isRecording),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final composer = Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child:
      // The scrim owns every recording control in BOTH stages now —
      // counter, waveform, delete, and (once locked) send and pause.
      // The composer keeps only its ordinary icon row, whose mic slot
      // still holds the gesture and the position the scrim measures.
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // The AI session entry point. Null callback -> nothing here at
          // all, not a disabled button: this is the §12 capability gate
          // (Ruling 19) and a greyed-out control would advertise an
          // unlaunched feature, which is the disclosure
          // 20260712150000_dating_flag_defense_in_depth.sql exists to
          // prevent. Constructed exactly as the camera satellite below
          // is, inside the same AnimatedSize so entering and leaving
          // the mode does not jump the row's width.
          AnimatedSize(
            duration:
                reduceMotionOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            alignment: Alignment.centerLeft,
            child:
                widget.onAiButtonTap == null
                    ? const SizedBox.shrink()
                    : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ComposerSatellite(
                          icon: Icons.auto_awesome,
                          onTap:
                              widget.enabled ? widget.onAiButtonTap : null,
                          tooltip:
                              widget.aiMode ? AppLocalizations.of(context)!.chat_leaveAttune : AppLocalizations.of(context)!.chat_askAttune,
                          fillColor:
                              widget.aiMode ? colorScheme.primary : null,
                          iconColor:
                              widget.aiMode
                                  ? colorScheme.onPrimary
                                  : _composerIconColor(colorScheme),
                        ),
                        const SizedBox(width: Spacing.sm),
                      ],
                    ),
          ),
          AnimatedSize(
            duration:
                reduceMotionOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            alignment: Alignment.centerLeft,
            child:
                // Gone while a game is staged, for the same reason the
                // attachment sheet is: the thing being sent is already
                // chosen, and a streak video is not something you send
                // alongside a game invitation. Gone in AI mode because
                // a streak video cannot be a session turn.
                widget.showCaptureVideo &&
                        !_hasText &&
                        !widget.gameStaged &&
                        !widget.aiMode
                    ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ComposerSatellite(
                          icon: Icons.photo_camera_outlined,
                          onTap: widget.enabled ? widget.onCaptureVideo : null,
                          tooltip: AppLocalizations.of(context)!.chat_attachCamera,
                          iconColor: _composerIconColor(colorScheme),
                        ),
                        const SizedBox(width: Spacing.sm),
                      ],
                    )
                    : const SizedBox.shrink(),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final textStyle = Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontSize: 18, height: 1.25);
                // Must agree with what the trailing `if`s below
                // actually render, or the line-count estimate that
                // drives the pill's height is measured against a width
                // the text does not have. AI mode drops the games icon,
                // so it drops this slot with it.
                //
                // `!widget.aiMode` here is an EQUIVALENT MUTANT and is
                // disclosed as such rather than claimed as tested:
                // deleting it changes no rendered output, so no test
                // kills it. The games branch requires `!_hasText`, and
                // `_estimatedComposerLines` returns 1 on empty text
                // BEFORE consulting `maxWidth`, so the slot count
                // cannot reach the geometry in the only state where
                // this conjunct is live. Kept because the expression's
                // contract is "agrees with what is rendered", and a
                // future change decoupling the games icon from
                // `_hasText` would make the disagreement load-bearing
                // with no test to catch it.
                final visibleTrailingIconSlots =
                    widget.showTranslator ||
                            (!_hasText && widget.showGames && !widget.aiMode)
                        ? 1
                        : 0;
                final textWidth =
                    constraints.maxWidth -
                    (Spacing.sm * 4) -
                    (visibleTrailingIconSlots * _ComposerIcon._tapSize);
                final lineCount = _estimatedComposerLines(
                  context: context,
                  style: textStyle ?? const TextStyle(fontSize: 18),
                  maxWidth: textWidth,
                );
                final expansion =
                    ((lineCount - 1) / 4).clamp(0.0, 1.0).toDouble();
                final reduceMotion = reduceMotionOf(context);
                final radius =
                    lineCount == 1
                        ? BorderRadiusTokens.full
                        : 34 - 4 * expansion;
                final verticalPadding = 2.0 + (6.0 * expansion);
                final textVerticalPadding = Spacing.sm + (2.0 * expansion);

                // No AnimatedSize at all under reduce motion: with a zero
                // duration inside this LayoutBuilder it resizes during its
                // own layout and trips the framework's "mutated in its own
                // performLayout" assert.
                return _AnimatedSizeUnlessInstant(
                  duration:
                      reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    key: const ValueKey('composer-pill'),
                    duration:
                        reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: EdgeInsets.symmetric(
                      horizontal: Spacing.sm,
                      vertical: verticalPadding,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).chatControlSurface,
                      borderRadius: BorderRadius.circular(radius),
                      boxShadow: kComposerShadows,
                    ),
                    child: Row(
                      crossAxisAlignment:
                          lineCount > 1
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: TextField(
                            key: widget.composerTextKey,
                            inputFormatters: [_limitFormatter],
                            controller: widget.controller,
                            focusNode: widget.focusNode,
                            enabled: widget.enabled,
                            minLines: 1,
                            maxLines: 5,
                            textInputAction: TextInputAction.newline,
                            onSubmitted: (_) => _handleSend(),
                            style: textStyle,
                            decoration: InputDecoration(
                              // The app-wide InputDecorationTheme sets
                              // filled: true with a surface colour. Overriding
                              // only the borders left a square-cornered filled
                              // rectangle inside this rounded pill, whose corners
                              // showed past the curve at the left edge. The pill
                              // already paints the background.
                              filled: false,
                              hintText:
                                  widget.hintText ??
                                  AppLocalizations.of(context)!.chat_messageHint,
                              hintStyle: Theme.of(
                                context,
                              ).textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.5,
                                ),
                                fontSize: 18,
                              ),
                              isDense: true,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: textVerticalPadding,
                                horizontal: Spacing.sm,
                              ),
                            ),
                          ),
                        ),
                        if (widget.showTranslator)
                          AnimatedSize(
                            duration:
                                reduceMotion
                                    ? Duration.zero
                                    : const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.centerLeft,
                            child: AnimatedOpacity(
                              duration:
                                  reduceMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 150),
                              opacity: _hasText ? 1.0 : 0.0,
                              child:
                                  _hasText
                                      ? _ComposerIcon(
                                        icon: Icons.help_outline_rounded,
                                        onTap:
                                            widget.enabled
                                                ? widget.onOpenTranslator
                                                : null,
                                        tooltip: AppLocalizations.of(context)!.chat_helpMeSay,
                                      )
                                      : const SizedBox(
                                        height: _ComposerIcon._tapSize,
                                      ),
                            ),
                          ),
                        // Normally hidden once typing starts, to make
                        // room. Kept while a game is staged: it is the
                        // only way back to the picker to change it.
                        // Gone in AI mode: unlike a staged game, there
                        // is no "change the choice" role for it here,
                        // and a game invitation is not a session turn.
                        if ((!_hasText || widget.gameStaged) &&
                            widget.showGames &&
                            !widget.aiMode)
                          _ComposerIcon(
                            icon: Icons.sports_esports_outlined,
                            onTap: widget.enabled ? widget.onOpenGames : null,
                            tooltip: AppLocalizations.of(context)!.chat_games,
                            iconColor: _composerIconColor(colorScheme),
                          ),
                        if (!_hasText && showAttachSheet)
                          KeyedSubtree(
                            key: _attachKey,
                            child: _ComposerIcon(
                              icon: Icons.attach_file_rounded,
                              onTap:
                                  widget.enabled
                                      ? () => _handleAttachTap(context)
                                      : null,
                              tooltip: AppLocalizations.of(context)!.chat_attachments,
                              iconColor: _composerIconColor(colorScheme),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: Spacing.sm),
          // A staged game is always sendable, with or without a caption,
          // so the mic gives up its slot: you cannot narrate a game
          // invitation with a voice note, and an empty-looking Send with
          // nothing to press would be a dead end.
          if (!_hasText &&
              widget.showVoiceMessage &&
              !_sendableEmpty &&
              !widget.aiMode)
            _ComposerSatelliteSurface(enabled: widget.enabled, child: micSlot)
          // `|| widget.aiMode` so the trailing slot is never empty once
          // the mic leaves: without it an AI-mode composer with no text
          // and showVoiceMessage true would render neither branch and
          // leave a 48pt hole beside the pill. Send is drawn disabled
          // there, the state this satellite already models.
          else if (_hasText ||
              _sendableEmpty ||
              widget.aiMode ||
              !widget.showVoiceMessage)
            ComposerSatellite(
              icon: null,
              onTap:
                  widget.enabled && (_hasText || _sendableEmpty)
                      ? _handleSend
                      : null,
              onLongPress: widget.enabled ? widget.onSendLongPress : null,
              tooltip:
                  widget.gameStaged ? AppLocalizations.of(context)!.chat_sendGameInvite : AppLocalizations.of(context)!.chat_sendMessage,
              fillColor:
                  _hasText || _sendableEmpty
                      ? widget.sendButtonColor ?? colorScheme.primary
                      : Theme.of(context).chatControlSurface,
              iconColor:
                  _hasText || _sendableEmpty
                      ? widget.onSendButtonColor ?? colorScheme.onPrimary
                      : _composerIconColor(colorScheme),
              child: IconCrossfade(
                child: ScalePop(
                  key: const ValueKey('send'),
                  trigger: _sendPulse,
                  child: const Icon(Icons.send_rounded),
                ),
              ),
            ),
        ],
      ),
    );

    // No Stack and no lock pill here any more: the scrim draws the pill
    // (and the mic) above the backdrop, positioned from the mic's measured
    // rect rather than from an arithmetic guess at its inset.
    // While recording, the scrim covers the composer but its icons still
    // hit-test underneath: the scrim's delete button overlaps the leading
    // icon, and whichever wins the gesture arena decides what a tap does.
    // The mic keeps its own pointers — it owns the live gesture.
    return SafeArea(
      top: false,
      // The send button and the other composer satellites live beside the
      // TextField, so without a shared tap region Flutter treats pressing one
      // as an outside tap and drops the field's focus before its callback
      // runs. Keep the whole composer in the field's tap region: explicit
      // taps elsewhere on ChatScreen can still dismiss the keyboard.
      child: TextFieldTapRegion(
        child: IgnorePointer(ignoring: _isRecording, child: composer),
      ),
    );
  }
}

/// [AnimatedSize], or just [child] when [duration] is zero (reduce motion):
/// a zero-duration AnimatedSize still resizes inside its own layout, which
/// the framework asserts against when its parent is a LayoutBuilder.
class _AnimatedSizeUnlessInstant extends StatelessWidget {
  const _AnimatedSizeUnlessInstant({
    required this.duration,
    required this.curve,
    required this.alignment,
    required this.child,
  });

  final Duration duration;
  final Curve curve;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (duration == Duration.zero) return child;
    return AnimatedSize(
      duration: duration,
      curve: curve,
      alignment: alignment,
      child: child,
    );
  }
}
