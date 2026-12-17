import 'dart:async';
import 'dart:io';

import 'package:attune/app/theme/chat_color_scheme.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/core/widgets/app_radio.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/chat/presentation/day_look/day_effect.dart';
import 'package:attune/features/chat/presentation/day_look/day_garland.dart';
import 'package:attune/features/chat/presentation/day_look/day_hat.dart';
import 'package:attune/features/chat/presentation/day_look/day_look.dart';
import 'package:attune/features/chat/presentation/widgets/attune_chat_wallpaper.dart';
import 'package:attune/features/chat/presentation/widgets/chat_date_chip.dart';
import 'package:attune/features/settings/data/chat_background_photo.dart';
import 'package:attune/features/settings/data/chat_pattern_preference.dart';
import 'package:attune/features/settings/data/chat_seasons_preference.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Picks a photo from the phone's photos at screen size; null when the
/// person backs out. Overridden in tests.
final chatBackgroundPickerProvider = Provider<Future<File?> Function()>(
  (ref) => () async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1440,
      maxHeight: 2560,
      imageQuality: 85,
    );
    return picked == null ? null : File(picked.path);
  },
);

/// Chat background (owner 2026-12-10): the Attune pattern, plain, or your
/// own photo. Yours, on this phone; your partner keeps their own.
Future<void> showChatBackgroundSheet(BuildContext context) =>
    BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.neutral,
      // Wider choices (owner 2026-12-10): the sheet's own side padding
      // down from 32.
      padding: Spacing.sm,
      // Only as tall as its three choices (owner 2026-12-10); it still
      // grows with large text.
      maxHeight: 420.h,
      widget: const ChatBackgroundSheet(),
    );

enum ChatBackgroundChoice { pattern, plain, photo }

/// The choice in use: a photo first, else the Show pattern setting.
ChatBackgroundChoice chatBackgroundChoice(
  WidgetRef ref, {
  required bool highContrast,
}) {
  if (ref.watch(chatBackgroundPhotoProvider) != null) {
    return ChatBackgroundChoice.photo;
  }
  return chatPatternShown(
        ref.watch(chatPatternPreferenceProvider),
        highContrast: highContrast,
      )
      ? ChatBackgroundChoice.pattern
      : ChatBackgroundChoice.plain;
}

class ChatBackgroundSheet extends ConsumerStatefulWidget {
  const ChatBackgroundSheet({super.key});

  @override
  ConsumerState<ChatBackgroundSheet> createState() =>
      _ChatBackgroundSheetState();
}

class _ChatBackgroundSheetState extends ConsumerState<ChatBackgroundSheet> {
  bool _busy = false;

  Future<void> _usePattern(bool shown) async {
    await ref.read(chatBackgroundPhotoProvider.notifier).clear();
    await ref.read(chatPatternPreferenceProvider.notifier).setShown(shown);
  }

  /// A photo: picked, saved at once (owner 2026-12-10), then its preview
  /// to set the dim or choose another. Backing out of the pick changes
  /// nothing.
  Future<void> _pickPhoto() async {
    if (_busy) return;
    setState(() => _busy = true);
    ChatBackgroundPhoto? saved;
    try {
      final file = await ref.read(chatBackgroundPickerProvider)();
      if (file == null || !mounted) return;
      final notifier = ref.read(chatBackgroundPhotoProvider.notifier);
      await notifier.save(
        file,
        dim:
            ref.read(chatBackgroundPhotoProvider)?.dim ??
            ChatBackgroundPhoto.defaultDim,
      );
      saved = ref.read(chatBackgroundPhotoProvider);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (saved != null && mounted) await _adjust(saved);
  }

  /// The photo set: its preview. The dim saves as the slider settles;
  /// "Choose another photo" goes on to pick a new one.
  Future<void> _adjust(ChatBackgroundPhoto photo) async {
    final notifier = ref.read(chatBackgroundPhotoProvider.notifier);
    final another = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder:
            (_) => ChatBackgroundPreviewScreen(
              photo: FileImage(photo.file),
              initialDim: photo.dim,
              initialShowPattern: photo.showPattern,
              initialPatternOpacity: photo.patternOpacity,
              onPatternOpacitySaved:
                  (value) => unawaited(notifier.setPatternOpacity(value)),
              onDimSaved: (dim) => unawaited(notifier.setDim(dim)),
              onShowPatternSaved:
                  (value) => unawaited(notifier.setShowPattern(value)),
            ),
      ),
    );
    if (another == true && mounted) await _pickPhoto();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final choice = chatBackgroundChoice(
      ref,
      highContrast: MediaQuery.highContrastOf(context),
    );
    final photo = ref.watch(chatBackgroundPhotoProvider);
    // A radio choice: the radio as its prefix (owner 2026-12-10).
    Widget radioRow(
      ChatBackgroundChoice value,
      String label,
      String helper,
      VoidCallback onTap,
    ) {
      final selected = choice == value;
      return Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: InfoRowWidget(
          title: label,
          subtitle: helper,
          leadingWidget: AppRadio(
            selected: selected,
            duration:
                reduceMotionOf(context) ? Duration.zero : kSelectionDuration,
          ),
          showAvatar: false,
          showTrailingArrow: false,
          showDivider: true,
          onTap:
              _busy
                  ? null
                  : () {
                    if (!selected) selectionHaptic();
                    onTap();
                  },
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        children: [
          const BottomSheetHeader(title: ''),
          const Gap(Spacing.sm),
          // One card, like Chat settings (owner 2026-12-10).
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Spacing.xs.w),
            child: CardInkWell(
              child: Column(
                children: [
                  radioRow(
                    ChatBackgroundChoice.pattern,
                    AppLocalizations.of(context)!.chat_backgroundPattern,
                    AppLocalizations.of(context)!.chat_backgroundPatternSubtitle,
                    () => unawaited(_usePattern(true)),
                  ),
                  radioRow(
                    ChatBackgroundChoice.plain,
                    AppLocalizations.of(context)!.chat_backgroundPlain,
                    AppLocalizations.of(context)!.chat_backgroundPlainSubtitle,
                    () => unawaited(_usePattern(false)),
                  ),
                  // A page of its own (the preview): an arrow, no radio.
                  InfoRowWidget(
                    title: AppLocalizations.of(context)!.chat_backgroundPhoto,
                    subtitle:
                        choice == ChatBackgroundChoice.photo
                            ? AppLocalizations.of(context)!.chat_backgroundPhotoInUse
                            : AppLocalizations.of(context)!.chat_backgroundPhotoPick,
                    icon: Icons.photo_outlined,
                    iconColor: Colors.grey,
                    showAvatar: false,
                    showTrailingArrow: true,
                    showDivider: false,
                    onTap:
                        _busy
                            ? null
                            : () => unawaited(
                              photo == null ? _pickPhoto() : _adjust(photo),
                            ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Spacing.xs.w,
              vertical: Spacing.sm,
            ),
            child: Text(
              AppLocalizations.of(context)!.chat_backgroundPrivate,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The saved photo behind a sample of the chat, with its dim: the dim
/// saves as the slider settles ([onDimSaved]); "Choose another photo" pops
/// true.
class ChatBackgroundPreviewScreen extends StatefulWidget {
  const ChatBackgroundPreviewScreen({
    super.key,
    required this.photo,
    required this.initialDim,
    required this.onDimSaved,
    this.initialShowPattern = false,
    this.onShowPatternSaved,
    this.initialPatternOpacity = ChatBackgroundPhoto.defaultPatternOpacity,
    this.onPatternOpacitySaved,
  });

  final ImageProvider photo;
  final double initialDim;
  final ValueChanged<double> onDimSaved;

  /// The pattern over the photo (owner 2026-12-10), saved as it's switched.
  final bool initialShowPattern;
  final ValueChanged<bool>? onShowPatternSaved;

  /// The pattern's strength, saved as its slider settles.
  final double initialPatternOpacity;
  final ValueChanged<double>? onPatternOpacitySaved;

  @override
  State<ChatBackgroundPreviewScreen> createState() =>
      _ChatBackgroundPreviewScreenState();
}

class _ChatBackgroundPreviewScreenState
    extends State<ChatBackgroundPreviewScreen> {
  late double _dim = widget.initialDim;
  late bool _pattern = widget.initialShowPattern;
  late double _patternOpacity = widget.initialPatternOpacity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      // White over the photo, which sits under a dark layer (owner
      // 2026-12-10).
      appBar: CircleAppBar(
        title: Text(
          AppLocalizations.of(context)!.chat_preview,
          key: const ValueKey('chat_background_preview_title'),
          style: const TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: AttuneChatWallpaper(
        photo: widget.photo,
        photoDim: _dim,
        // As in the chat: Increase Contrast keeps it off.
        photoPattern: _pattern && !MediaQuery.highContrastOf(context),
        photoPatternOpacity: _patternOpacity,
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              _SampleBubble(text: AppLocalizations.of(context)!.chat_sampleDinner, mine: false),
              _SampleBubble(text: AppLocalizations.of(context)!.chat_sampleDessert, mine: true),
              const Gap(Spacing.lg),
              Container(
                key: const ValueKey('chat-background-panel'),
                margin: EdgeInsets.all(Spacing.md.w),
                padding: EdgeInsets.all(Spacing.md.w),
                // Rounder and a little see-through (owner 2026-12-10).
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.85),
                  borderRadius: BorderRadiusTokens.floatingNavAll,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.of(context)!.chat_backgroundDim, style: theme.textTheme.titleSmall),
                    Slider(
                      key: const ValueKey('chat_background_dim'),
                      value: _dim,
                      max: ChatBackgroundPhoto.maxDim,
                      label: AppLocalizations.of(context)!.chat_backgroundDim,
                      semanticFormatterCallback:
                          (v) =>
                              AppLocalizations.of(context)!.chat_percent((v / ChatBackgroundPhoto.maxDim * 100).round()),
                      onChanged: (v) => setState(() => _dim = v),
                      onChangeEnd: widget.onDimSaved,
                    ),
                    InfoRowWidget(
                      key: const ValueKey('chat_background_pattern_toggle'),
                      title: AppLocalizations.of(context)!.chat_backgroundShowPattern,
                      subtitle: AppLocalizations.of(context)!.chat_backgroundShowPatternSubtitle,
                      icon: Icons.wallpaper_rounded,
                      iconColor: Colors.grey,
                      isToggleItem: true,
                      showAvatar: false,
                      showTrailingArrow: false,
                      showDivider: false,
                      toggleValue: _pattern,
                      onToggleChanged: (value) {
                        setState(() => _pattern = value);
                        widget.onShowPatternSaved?.call(value);
                      },
                    ),
                    if (_pattern) ...[
                      Text(
                        AppLocalizations.of(context)!.chat_backgroundPatternOpacity,
                        style: theme.textTheme.titleSmall,
                      ),
                      Slider(
                        key: const ValueKey('chat_background_pattern_opacity'),
                        value: _patternOpacity,
                        min: ChatBackgroundPhoto.minPatternOpacity,
                        max: ChatBackgroundPhoto.maxPatternOpacity,
                        label: AppLocalizations.of(context)!.chat_backgroundPatternOpacity,
                        semanticFormatterCallback:
                            (v) =>
                                AppLocalizations.of(context)!.chat_backgroundPatternOpacityValue(((v - ChatBackgroundPhoto.minPatternOpacity) / (ChatBackgroundPhoto.maxPatternOpacity - ChatBackgroundPhoto.minPatternOpacity) * 100).round()),
                        onChanged: (v) => setState(() => _patternOpacity = v),
                        onChangeEnd: widget.onPatternOpacitySaved,
                      ),
                    ],
                    const Gap(Spacing.sm),
                    AppButton(
                      label: AppLocalizations.of(context)!.chat_backgroundChooseAnother,
                      width: double.infinity,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A day's look on this person's own chat background (owner 2026-12-10):
/// the pattern in the day's colour, over their photo when they use one; the
/// garland that hangs over Conversations; the header hat; the greeting, a
/// message carrying it with the day's reaction; and the day's moment,
/// played on opening and again on "Play the moment". Always drawn, so they
/// can see it; a note says when their settings would keep it from showing.
class ChatSeasonPreviewScreen extends ConsumerStatefulWidget {
  /// A season's preview.
  ChatSeasonPreviewScreen({super.key, required ChatSeason this.season})
    : pattern = season.pattern,
      greeting = season.greeting;

  /// The couple's own day: the anniversary or a milestone.
  const ChatSeasonPreviewScreen.personal({
    super.key,
    required this.pattern,
    required this.greeting,
  }) : season = null;

  /// The season, or none for the anniversary and milestones.
  final ChatSeason? season;
  final ChatPatternKey pattern;
  final String greeting;

  /// Why the day wouldn't show, or null when it would ([season] none: the
  /// anniversary and milestones).
  static String? noteFor(
    AppLocalizations loc,
    WidgetRef ref,
    ChatSeason? season, {
    required bool highContrast,
  }) {
    final photo = ref.watch(chatBackgroundPhotoProvider);
    final choice = ref.watch(chatSeasonsPreferenceProvider);
    final on =
        season == null ? choice.personal : choice.seasons.contains(season);
    if (!on) return loc.chat_dayNoteOff;
    // Every background gets the garland, greeting and moment (owner
    // 2026-12-10); only the pattern itself waits on the background.
    if (highContrast) {
      return loc.chat_dayNoteContrast;
    }
    if (photo != null && !photo.showPattern) {
      return loc.chat_dayNotePhoto;
    }
    if (photo == null &&
        chatBackgroundChoice(ref, highContrast: false) ==
            ChatBackgroundChoice.plain) {
      return loc.chat_dayNotePlain;
    }
    return null;
  }

  @override
  ConsumerState<ChatSeasonPreviewScreen> createState() =>
      _ChatSeasonPreviewScreenState();
}

class _ChatSeasonPreviewScreenState
    extends ConsumerState<ChatSeasonPreviewScreen> {
  final _effect = GlobalKey<DayEffectLayerState>();
  Timer? _welcome;

  DayLook? get _look => dayLookFor(widget.pattern);

  @override
  void initState() {
    super.initState();
    // The day's moment, as it plays on the day (after the page arrives).
    _welcome = Timer(const Duration(milliseconds: 450), _play);
  }

  @override
  void dispose() {
    _welcome?.cancel();
    super.dispose();
  }

  void _play() {
    final look = _look;
    if (mounted && look != null) _effect.currentState?.play(look);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final look = _look;
    final photo = ref.watch(chatBackgroundPhotoProvider);
    final note = ChatSeasonPreviewScreen.noteFor(
      AppLocalizations.of(context)!,
      ref,
      widget.season,
      highContrast: MediaQuery.highContrastOf(context),
    );
    final onPhoto = photo != null;
    final caption = theme.textTheme.bodySmall?.copyWith(
      color: onPhoto ? Colors.white70 : theme.colorScheme.onSurfaceVariant,
    );
    // What the partner might write ("Ama's birthday" is the day's chip).
    final greeting =
        widget.season?.greetingText(AppLocalizations.of(context)!) ??
        widget.greeting;
    final plainGreeting =
        widget.pattern == ChatPatternKey.birthday
            ? AppLocalizations.of(context)!.chat_happyBirthday
            : greeting.replaceAll('💛', '').trim();
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CircleAppBar(
        title: Text(
          AppLocalizations.of(context)!.chat_preview,
          key: const ValueKey('chat_season_preview_title'),
          // White over the photo's dark layer, as in the photo preview.
          style: onPhoto ? const TextStyle(color: Colors.white) : null,
        ),
        centerTitle: true,
        systemOverlayStyle: onPhoto ? SystemUiOverlayStyle.light : null,
      ),
      body: DayLookScope(
        look: look,
        child: Stack(
          children: [
            Positioned.fill(
              child: AttuneChatWallpaper(
                key: const ValueKey('chat_season_preview_wallpaper'),
                patternAsset: widget.pattern.asset,
                patternTint: look?.tint(theme.brightness),
                photo: onPhoto ? FileImage(photo.file) : null,
                photoDim: photo?.dim ?? ChatBackgroundPhoto.defaultDim,
                photoPattern: true,
                photoPatternOpacity:
                    photo?.patternOpacity ??
                    ChatBackgroundPhoto.defaultPatternOpacity,
                child: const SizedBox.expand(),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  // The garland, as it hangs over Conversations.
                  if (look != null) ...[
                    SizedBox(
                      key: const ValueKey('chat_season_preview_garland'),
                      height: garlandHeight(look.garland),
                      child: DayGarland(look: look),
                    ),
                    Text(AppLocalizations.of(context)!.chat_dayGarlandCaption, style: caption),
                    const Gap(Spacing.md),
                  ],
                  // The chat's header, the partner wearing the day's hat.
                  const _SampleHeader(),
                  const Gap(Spacing.sm),
                  Center(child: ChatDateChip(label: greeting)),
                  const Spacer(),
                  _SampleBubble(
                    text: AppLocalizations.of(context)!.chat_sampleGreeting(plainGreeting),
                    mine: false,
                    reaction: look?.emoji,
                  ),
                  _SampleBubble(
                    text: AppLocalizations.of(context)!.chat_sampleGreetingReply,
                    mine: true,
                  ),
                  const Gap(Spacing.md),
                  if (look != null && !reduceMotionOf(context))
                    AppButton(
                      key: const ValueKey('chat_season_preview_play'),
                      label: AppLocalizations.of(context)!.chat_dayPlay,
                      variant: ButtonVariant.text,
                      onPressed: _play,
                    ),
                  if (note != null)
                    Container(
                      key: const ValueKey('chat_season_preview_note'),
                      width: double.infinity,
                      margin: EdgeInsets.all(Spacing.md.w),
                      padding: EdgeInsets.all(Spacing.md.w),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(
                          alpha: 0.85,
                        ),
                        borderRadius: BorderRadiusTokens.floatingNavAll,
                      ),
                      child: Text(note, style: theme.textTheme.bodyMedium),
                    )
                  else
                    const Gap(Spacing.md),
                ],
              ),
            ),
            Positioned.fill(child: DayEffectLayer(key: _effect)),
          ],
        ),
      ),
    );
  }
}

/// The chat header's middle pill, for the preview only: the partner's
/// avatar (wearing the day's hat) and a name.
class _SampleHeader extends StatelessWidget {
  const _SampleHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
        decoration: BoxDecoration(
          color: theme.chatControlSurface,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DayHatted(
              size: 40,
              child: CircleAvatar(
                radius: 20,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                child: Icon(
                  Icons.person_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const Gap(Spacing.sm),
            Text(AppLocalizations.of(context)!.chat_yourPartner, style: theme.textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}

/// A chat bubble's look, for the preview only.
class _SampleBubble extends StatelessWidget {
  const _SampleBubble({required this.text, required this.mine, this.reaction});

  final String text;
  final bool mine;

  /// A reaction on it (the day's emoji), if any.
  final String? reaction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).chatColors;
    final bubble = Container(
      margin: EdgeInsets.symmetric(
        horizontal: Spacing.md.w,
        vertical: Spacing.xs,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm,
      ),
      decoration: BoxDecoration(
        color: mine ? colors.senderBubble : colors.receiverBubble,
        borderRadius: BorderRadius.circular(BorderRadiusTokens.lg),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: mine ? colors.onSenderBubble : colors.onReceiverBubble,
        ),
      ),
    );
    final emoji = reaction;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child:
          emoji == null
              ? bubble
              : Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: bubble,
                  ),
                  Positioned(
                    right: Spacing.md.w + 6,
                    bottom: 0,
                    child: Container(
                      key: const ValueKey('chat_season_preview_reaction'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.receiverBubble,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: colors.background,
                          width: 2,
                        ),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 14)),
                    ),
                  ),
                ],
              ),
    );
  }
}
