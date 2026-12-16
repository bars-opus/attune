import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/constants.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_mark.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart'
    show FlowErrorLine;
import 'package:attune/features/help/presentation/survey_screen.dart';
import 'package:attune/features/help/data/feedback_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Picks a screenshot from the photos and makes it a JPEG of at most
/// 1600 px a side, with no location or other details kept; null when
/// nothing was chosen. Replaceable in tests.
final screenshotPickerProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return null;
    return FlutterImageCompress.compressWithFile(
      picked.path,
      minWidth: 1600,
      minHeight: 1600,
      quality: 80,
      format: CompressFormat.jpeg,
    );
  },
);

/// Opens the store's page for this phone, replaceable in tests.
final storeOpenerProvider = Provider<
  Future<void> Function(BuildContext context, String url)
>(
  (ref) =>
      (context, url) =>
          UrlLauncherUtils.launchUrlWithFeedback(context: context, url: url),
);

/// Settings -> Send feedback (owner 2026-12-01): rate the app, a short
/// survey, or write to us.
class FeedbackScreen extends ConsumerWidget {
  const FeedbackScreen({super.key});

  static const routeName = '/settings/feedback';

  /// Null until the app has a page in this phone's store.
  static String? storeUrl() => switch (defaultTargetPlatform) {
    TargetPlatform.iOS =>
      AppConstants.appStoreId.isEmpty
          ? null
          : 'https://apps.apple.com/app/id${AppConstants.appStoreId}'
              '?action=write-review',
    _ =>
      AppConstants.inPlayStore
          ? '${AppConstants.playStoreLink}${AppConstants.appPackageName}'
          : null,
  };

  void _rate(BuildContext context, WidgetRef ref) {
    final url = storeUrl();
    if (url == null) {
      context.showInfoSnackbar(
        AppLocalizations.of(context)!.help_feedback_notInStore,
      );
      return;
    }
    ref.read(storeOpenerProvider)(context, url);
  }

  void _open(BuildContext context, Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = [
      (
        Icons.star_outline_rounded,
        AppLocalizations.of(context)!.help_feedback_rate,
        AppLocalizations.of(context)!.help_feedback_rateSub,
        () => _rate(context, ref),
      ),
      (
        Icons.checklist_rounded,
        AppLocalizations.of(context)!.help_feedback_survey,
        AppLocalizations.of(context)!.help_feedback_surveySub,
        () => _open(context, const SurveyScreen()),
      ),
      (
        Icons.edit_outlined,
        AppLocalizations.of(context)!.help_feedback_write,
        AppLocalizations.of(context)!.help_feedback_writeSub,
        () => _open(context, const WriteToUsScreen()),
      ),
    ];
    return Scaffold(
      appBar: CircleAppBar(title: Text(AppLocalizations.of(context)!.help_feedback_title)),
      body: SafeArea(
        child: AppContentWidth(
          child: ListView(
            padding: const EdgeInsets.all(Spacing.md),
            children: [
              CardInkWell(
                margin: EdgeInsets.zero,
                enableFeedback: false,
                // Settings' groups' height (owner 2026-12-02).
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.md,
                  vertical: Spacing.lg,
                ),
                child: Column(
                  children: [
                    for (final (i, (icon, title, line, onTap)) in rows.indexed)
                      InfoRowWidget(
                        title: title,
                        subtitle: line,
                        icon: icon,
                        showAvatar: false,
                        showTrailingArrow: true,
                        showDivider: i < rows.length - 1,
                        onTap: onTap,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: Spacing.md),
              const _NotForEmergencies(),
            ],
          ),
        ),
      ),
    );
  }
}

/// What feedback is not for, and where that help is.
class _NotForEmergencies extends StatelessWidget {
  const _NotForEmergencies();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
        child: Text(
          AppLocalizations.of(context)!.help_feedback_notRead,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      FlowTextLink(
        label: AppLocalizations.of(context)!.help_feedback_openSupport,
        alignment: AlignmentDirectional.centerStart,
        onPressed: () => context.push(RouteNames.safetyResources),
      ),
    ],
  );
}

/// The send and its answer, shared by the form and the survey.
mixin FeedbackSending<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool busy = false;
  bool sent = false;
  String? error;

  Future<void> send(Future<FeedbackOutcome> Function() call) async {
    if (busy) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    final outcome = await call();
    if (!mounted) return;
    setState(() {
      busy = false;
      switch (outcome) {
        case FeedbackOutcome.sent:
          sent = true;
        case FeedbackOutcome.limit:
          error = AppLocalizations.of(context)!.help_feedback_limit;
        case FeedbackOutcome.invalid:
          error = AppLocalizations.of(context)!.help_feedback_invalid;
        case FeedbackOutcome.failed:
          error = AppLocalizations.of(context)!.help_feedback_failed;
      }
    });
    SemanticsService.announce(
      sent ? AppLocalizations.of(context)!.help_feedback_thanksLine : error!,
      Directionality.of(context),
    );
  }

  Widget thanks() => FlowFrame(
    centered: true,
    header: const FlowMark.icon(Icons.favorite_outline_rounded),
    title: AppLocalizations.of(context)!.help_feedback_thanks,
    hint: AppLocalizations.of(context)!.help_feedback_thanksBody,
    body: const SizedBox.shrink(),
    actions: [
      FlowPrimaryButton(
        label: AppLocalizations.of(context)!.help_done,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}

/// A suggestion, or something that went wrong.
class WriteToUsScreen extends ConsumerStatefulWidget {
  const WriteToUsScreen({super.key});

  @override
  ConsumerState<WriteToUsScreen> createState() => _WriteToUsScreenState();
}

class _WriteToUsScreenState extends ConsumerState<WriteToUsScreen>
    with FeedbackSending {
  static const maxLength = 2000;

  final _details = TextEditingController();
  FeedbackKind _kind = FeedbackKind.suggestion;

  /// Something went wrong only: one optional screenshot (owner 2026-12-02).
  Uint8List? _screenshot;
  bool _picking = false;

  Future<void> _pickScreenshot() async {
    if (_picking || busy) return;
    setState(() => _picking = true);
    Uint8List? bytes;
    try {
      bytes = await ref.read(screenshotPickerProvider)();
    } catch (_) {
      bytes = null;
    }
    if (!mounted) return;
    setState(() {
      _picking = false;
      if (bytes == null) return;
      if (bytes.length > FeedbackService.maxScreenshotBytes) {
        error = AppLocalizations.of(context)!.help_feedback_pictureTooBig;
      } else {
        _screenshot = bytes;
        error = null;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _details.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  // As the server counts: code points.
  int get _length => _details.text.trim().runes.length;

  @override
  Widget build(BuildContext context) {
    if (sent) return thanks();
    final theme = Theme.of(context);
    final tooLong = _length > maxLength;
    return FlowFrame(
      title: AppLocalizations.of(context)!.help_feedback_write,
      hint: AppLocalizations.of(context)!.help_feedback_writeHint,
      onBack: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The words first, then what kind they are, in one card (owner
          // 2026-12-02).
          CardInkWell(
            margin: EdgeInsets.zero,
            enableFeedback: false,
            padding: const EdgeInsets.all(Spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FeedbackWordsField(
                  controller: _details,
                  autofocus: true,
                  label:
                      _kind == FeedbackKind.suggestion
                          ? AppLocalizations.of(context)!.help_feedback_hintSuggestion
                          : AppLocalizations.of(context)!.help_feedback_hintProblem,
                ),
                if (tooLong) ...[
                  const SizedBox(height: Spacing.sm),
                  FlowErrorLine(
                    text: AppLocalizations.of(context)!.help_tooLong,
                    style: theme.textTheme.bodyMedium,
                    liveRegion: true,
                  ),
                ],
                if (_kind == FeedbackKind.problem) ...[
                  const SizedBox(height: Spacing.md),
                  _ScreenshotPicker(
                    screenshot: _screenshot,
                    busy: _picking,
                    onPick: _pickScreenshot,
                    onRemove: () => setState(() => _screenshot = null),
                  ),
                ],
                const SizedBox(height: Spacing.md),
                AppChoiceCard(
                  label: AppLocalizations.of(context)!.help_feedback_kindSuggestion,
                  selected: _kind == FeedbackKind.suggestion,
                  onTap: () => setState(() => _kind = FeedbackKind.suggestion),
                ),
                AppChoiceCard(
                  label: AppLocalizations.of(context)!.help_feedback_kindProblem,
                  selected: _kind == FeedbackKind.problem,
                  onTap: () => setState(() => _kind = FeedbackKind.problem),
                ),
              ],
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: Spacing.sm),
            // Read out by send(), once per failure.
            FlowErrorLine(text: error!, style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
      actions: [
        FlowPrimaryButton(
          label: AppLocalizations.of(context)!.help_send,
          busy: busy,
          onPressed:
              _length == 0 || tooLong
                  ? null
                  : () => send(
                    () => ref
                        .read(feedbackServiceProvider)
                        .write(
                          _kind,
                          _details.text,
                          screenshot:
                              _kind == FeedbackKind.problem
                                  ? _screenshot
                                  : null,
                        ),
                  ),
        ),
      ],
    );
  }
}

/// Something went wrong: add one screenshot, or see it with Remove.
class _ScreenshotPicker extends StatelessWidget {
  const _ScreenshotPicker({
    required this.screenshot,
    required this.busy,
    required this.onPick,
    required this.onRemove,
  });

  final Uint8List? screenshot;
  final bool busy;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final shot = screenshot;
    final note = AppLocalizations.of(context)!.help_feedback_screenshotHint;
    // The app's row (owner 2026-12-02): a picture icon, or the picture.
    if (shot == null) {
      return InfoRowWidget(
        title: AppLocalizations.of(context)!.help_feedback_addScreenshot,
        subtitle: note,
        icon: Icons.add_photo_alternate_outlined,
        showDivider: false,
        showTrailingArrow: !busy,
        trailing:
            busy
                ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                : null,
        onTap: busy ? null : onPick,
      );
    }
    return InfoRowWidget(
      title: AppLocalizations.of(context)!.help_feedback_screenshotAdded,
      subtitle: note,
      leadingWidget: ClipRRect(
        borderRadius: BorderRadiusTokens.mdAll,
        child: Semantics(
          image: true,
          label: AppLocalizations.of(context)!.help_feedback_yourScreenshot,
          child: Image.memory(
            shot,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        ),
      ),
      showDivider: false,
      // The sign-up flow's quiet link: its colour reads at 4.5:1.
      trailing: FlowTextLink(label: AppLocalizations.of(context)!.help_feedback_remove, onPressed: onRemove),
    );
  }
}

/// The app's own text field, for an answer in the person's words. Merged,
/// so the label above it is the field's name to a screen reader.
class FeedbackWordsField extends StatelessWidget {
  const FeedbackWordsField({
    super.key,
    required this.controller,
    required this.label,
    this.focusNode,
    this.autofocus = false,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: AppTextFormField(
      controller: controller,
      label: label,
      focusNode: focusNode,
      autofocus: autofocus,
      onChanged: onChanged,
      minLines: 4,
      maxLines: 8,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.sentences,
    ),
  );
}
