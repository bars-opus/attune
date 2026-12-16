// lib/features/quiz/presentation/screens/partner_quiz_result_screen.dart
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/domain/models/communication_style_result.dart';
import 'package:attune/features/quiz/domain/models/conflict_style_result.dart';
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/domain/models/shared_quiz_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/screens/love_language_result_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/clinical_quiz_gate.dart';
import 'package:attune/features/quiz/presentation/widgets/spectrum_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PartnerQuizResultScreen extends ConsumerWidget {
  final String quizType;
  final String partnerId;

  const PartnerQuizResultScreen({
    super.key,
    required this.quizType,
    required this.partnerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Spec 5 (R5-6): communication and conflict wait for clinical sign-off.
    if (quizType == 'communication' || quizType == 'conflict') {
      return ClinicalQuizGate(child: _screen(context, ref));
    }
    return _screen(context, ref);
  }

  Widget _screen(BuildContext context, WidgetRef ref) {
    // Spec 5 (research 06 §3 F9 (3)): an attachment result is about the
    // person who took it, so a partner never opens one (the server holds no
    // attachment share either).
    if (quizType == 'attachment') {
      return Scaffold(
        appBar: CircleAppBar(),
        body: Padding(
          padding: EdgeInsets.all(Spacing.lg.w),
          child: Text(
            AppLocalizations.of(context)!.quiz_partnerAttachmentStays,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }
    final partnerResultAsync = ref.watch(
      partnerQuizResultProvider((quizType, partnerId)),
    );
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: CircleAppBar(
        title: Text(switch (quizType) {
          'love_language' => AppLocalizations.of(context)!.quiz_partnerLoveTitle,
          'communication' => AppLocalizations.of(context)!.quiz_partnerCommTitle,
          'conflict' => AppLocalizations.of(context)!.quiz_partnerConflictTitle,
          _ => AppLocalizations.of(context)!.quiz_partnerDefaultTitle,
        }, style: textTheme.titleMedium),
      ),
      body: partnerResultAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:
            (error, _) => Center(
              child: ErrorStateWidget.from(
                error,
                onRetry:
                    () => ref.invalidate(
                      partnerQuizResultProvider((quizType, partnerId)),
                    ),
              ),
            ),
        data: (result) {
          if (result == null) {
            return Center(
              child: EmptyStateWidget(
                type: EmptyStateType.custom,
                icon: Icons.insights_outlined,
                title: AppLocalizations.of(context)!.quiz_partnerNotAvailable,
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(Spacing.lg.w),
            child: _buildContent(context, result, colorScheme, textTheme),
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    SharedQuizResult result,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    switch (result.quizType) {
      case 'love_language':
        return _buildLoveLanguageContent(
          context,
          result.loveLanguageResult!,
          textTheme,
        );
      case 'communication':
        return _buildCommunicationContent(
          context,
          result.communicationStyleResult!,
          colorScheme,
          textTheme,
        );
      case 'conflict':
        return _buildConflictContent(
          context,
          result.conflictStyleResult!,
          colorScheme,
          textTheme,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  // Spec 5 (R5-5): what feels loving to them right now, grouped; no type.
  Widget _buildLoveLanguageContent(
    BuildContext context,
    LoveLanguageResult result,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.quiz_frameworkNote,
          style: textTheme.bodySmall,
        ),
        Gap(Spacing.lg.h),
        ...LovingWayGroups(result: result).build(context),
        if (result.moments.isNotEmpty) ...[
          Text(AppLocalizations.of(context)!.quiz_especially, style: textTheme.titleMedium),
          Gap(Spacing.sm.h),
          Wrap(
            spacing: Spacing.sm.w,
            runSpacing: Spacing.sm.h,
            children: [
              for (final m in LovingMoment.values)
                if (result.moments.contains(m)) Chip(label: Text(m.labelFor(AppLocalizations.of(context)!))),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCommunicationContent(
    BuildContext context,
    CommunicationStyleResult result,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          result.getPrimaryDisplay(AppLocalizations.of(context)!),
          style: textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.primary,
          ),
        ),
        Gap(Spacing.md.h),
        Text(result.getSummary(AppLocalizations.of(context)!), style: textTheme.bodyLarge),
        Gap(Spacing.xl.h),
        Text(
          AppLocalizations.of(context)!.quiz_theirSpectrum,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        Gap(Spacing.md.h),
        ...result.spectrumData.map(
          (item) => Padding(
            padding: EdgeInsets.only(bottom: Spacing.sm.h),
            child: SpectrumBar(
              label: CommunicationStyleResult.displayNameOf(
                AppLocalizations.of(context)!,
                item['key'] as String,
              ),
              percentage: item['value'] as int,
              color: colorScheme.primary.withValues(
                alpha: item['key'] == result.primary ? 1 : 0.45,
              ),
              animation: const AlwaysStoppedAnimation<double>(1),
            ),
          ),
        ),
        Gap(Spacing.xl.h),
        Text(
          AppLocalizations.of(context)!.quiz_whatThisMeans,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        Gap(Spacing.md.h),
        Text(result.getDescription(AppLocalizations.of(context)!), style: textTheme.bodyMedium),
        Gap(Spacing.xl.h),
        _buildDisclaimer(
          colorScheme,
          textTheme,
          AppLocalizations.of(context)!.quiz_partnerCommNote,
        ),
      ],
    );
  }

  Widget _buildConflictContent(
    BuildContext context,
    ConflictStyleResult result,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          result.isTied || result.isMixed
              ? result.getMixedDisplay(AppLocalizations.of(context)!)
              : result.getPrimaryDisplay(AppLocalizations.of(context)!),
          style: textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.primary,
          ),
        ),
        Gap(Spacing.md.h),
        Text(result.getSummary(AppLocalizations.of(context)!), style: textTheme.bodyLarge),
        Gap(Spacing.xl.h),
        Text(
          AppLocalizations.of(context)!.quiz_theirSpectrum,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        Gap(Spacing.md.h),
        ...result.spectrumData.map(
          (item) => Padding(
            padding: EdgeInsets.only(bottom: Spacing.sm.h),
            child: SpectrumBar(
              label: CommunicationStyleResult.displayNameOf(
                AppLocalizations.of(context)!,
                item['key'] as String,
              ),
              percentage: item['value'] as int,
              color: colorScheme.primary.withValues(
                alpha: item['key'] == result.primary ? 1 : 0.45,
              ),
              animation: const AlwaysStoppedAnimation<double>(1),
            ),
          ),
        ),
        Gap(Spacing.xl.h),
        Text(
          AppLocalizations.of(context)!.quiz_whatThisMeans,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        Gap(Spacing.md.h),
        Text(result.getDescription(AppLocalizations.of(context)!), style: textTheme.bodyMedium),
        Gap(Spacing.xl.h),
        _buildDisclaimer(
          colorScheme,
          textTheme,
          AppLocalizations.of(context)!.quiz_partnerConflictNote,
        ),
      ],
    );
  }

  Widget _buildDisclaimer(
    ColorScheme colorScheme,
    TextTheme textTheme,
    String text,
  ) {
    return Container(
      padding: EdgeInsets.all(Spacing.md.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
      ),
      child: Text(
        text,
        style: textTheme.bodySmall,
        textAlign: TextAlign.center,
      ),
    );
  }
}
