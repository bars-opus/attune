// lib/features/quiz/presentation/screens/quiz_result_screen.dart

import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:attune/app/theme/app_colors.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/line_with_read_more.dart';
import 'package:attune/features/quiz/data/local/quiz_progress_store.dart';
import 'package:attune/features/quiz/domain/attachment_copy.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/presentation/widgets/attachment_data_use.dart';
import 'package:attune/features/quiz/presentation/widgets/attachment_deep_dive.dart';
import 'package:attune/features/quiz/presentation/widgets/attachment_result_deep_dive.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_page.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_reveal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/confirm_retake.dart';

class QuizResultScreen extends ConsumerStatefulWidget {
  final AttachmentResult result;
  final String quizType;

  const QuizResultScreen({
    super.key,
    required this.result,
    required this.quizType,
    this.reveal = false,
  });

  /// True right after finishing: the result card is revealed first.
  final bool reveal;

  @override
  ConsumerState<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends ConsumerState<QuizResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _revealController;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
  }

  /// The card is face up: the rest of the result follows.
  void _onRevealed() {
    if (!mounted) return;
    setState(() => _showDetails = true);
    _revealController.forward();
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final loc = AppLocalizations.of(context)!;
    final shares = {
      loc.quiz_spectrumSecure: r.securePercentage,
      loc.quiz_spectrumAnxious: r.anxiousPercentage,
      loc.quiz_spectrumAvoidant: r.avoidantPercentage,
      loc.quiz_spectrumFearful: r.fearfulPercentage,
    };
    final top = shares.values.reduce((a, b) => a > b ? a : b);
    return QuizResultPage(
      onClose: _leave,
      header: [
        // Your card (owner 2026-12-16).
        QuizResultReveal(
          icon: Icons.all_inclusive,
          eyebrow: loc.quiz_attachmentYourStyle,
          title: attachmentDisplayName(loc, r.resultType),
          subtitle: attachmentPoeticDescription(loc, r.resultType),
          reveal: widget.reveal,
          onRevealed: _onRevealed,
        ),
        Gap(Spacing.xl.h),
        QuizSpectrumStrip(
          animation: _revealController,
          items: [
            for (final MapEntry(:key, :value) in shares.entries)
              QuizSpectrumItem(label: key, value: value, main: value == top),
          ],
        ),
        // Teach what the styles are (owner 2026-12-17).
        Gap(Spacing.md.h),
        const AttachmentDeepDiveLink(),
      ],
      sheet: _showDetails
          ? FadeTransition(
              opacity: _revealController,
              child: _details(context),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _details(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final loc = AppLocalizations.of(context)!;
    final info = AppColors(
      Theme.of(context).brightness == Brightness.dark,
    ).info;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Snapshot disclaimer
        SemanticContainerWidget(
          title: '',
          content: '',
          // The app's info note (owner 2026-12-16).
          icon: Icons.info_outline,
          backgroundColor: info.withValues(alpha: 0.1),
          borderColor: info,
          iconColor: info,
          textTheme: textTheme,
          // The link opens what happens to this result (owner
          // 2026-12-16), in place of a Read more.
          child: LineWithReadMore(
            line: loc.quiz_attachmentSnapshot,
            linkLabel: loc.quiz_attachmentDataUseTitle,
            linkColor: info,
            ownLine: true,
            style: textTheme.bodySmall,
            color: colorScheme.onSurface,
            onReadMore: () => showAttachmentDataUse(context),
          ),
        ),
        Gap(Spacing.md.h),
        // Instrument caveat (Spec 5, research 06 §3 F9).
        Text(
          loc.quiz_attachmentCaveat,
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Gap(Spacing.xl.h),
        _buildActionButtons(context),
        // A deep dive into this result, in place of What this means in
        // practice, after the buttons (owner 2026-12-17).
        Gap(Spacing.xl.h),
        AttachmentResultDeepDiveSection(type: widget.result.resultType),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    // No share action: an attachment result is about you (Spec 5, F9 (3)).
    return Column(
      children: [
        // Retake only; the close icon leaves (owner 2026-12-17).
        SizedBox(
          width: double.infinity,
          child: AppButton(
            label: AppLocalizations.of(context)!.quiz_retake,
            onPressed: () => _retakeQuiz(),
            size: ButtonSize.medium,
            variant: ButtonVariant.outline,
          ),
        ),
      ],
    );
  }

  /// The quiz flow's routes, by name (app_router.dart).
  static const _quizFlow = {
    'quizEntry',
    'attachmentQuiz',
    'attachmentQuizLoading',
    'attachmentQuizResult',
  };

  /// Leaves the quiz flow only, landing where it was opened from; opened
  /// from the first route (Me, Profile), that is the first route, as before.
  void _leave() => Navigator.popUntil(
    context,
    (route) => route.isFirst || !_quizFlow.contains(route.settings.name),
  );

  void _retakeQuiz() async {
    if (!await confirmRetake(context)) return;
    // Clear any saved progress for this quiz
    final prefs = await SharedPreferences.getInstance();
    final progressStore = QuizProgressStore(prefs);
    await progressStore.clearProgress(widget.quizType);

    if (!mounted) return;
    // Leaves the quiz flow and starts it again on top of wherever it was
    // opened from (the journal, the relationship space, Me), rather than
    // replacing the whole stack (fix round 1, I-3).
    final router = GoRouter.of(context);
    _leave();
    router.pushNamed('quizEntry', extra: 'attachment');
  }
}
