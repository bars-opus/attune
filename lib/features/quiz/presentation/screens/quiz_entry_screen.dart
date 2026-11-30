// lib/features/quiz/presentation/screens/quiz_entry_screen.dart

import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuizEntryScreen extends ConsumerWidget {
  final String
  quizType; // 'attachment', 'love_language', 'communication', 'conflict'

  const QuizEntryScreen({super.key, required this.quizType});

  String get _title {
    switch (quizType) {
      case 'attachment':
        return 'Attachment style';
      case 'love_language':
        return 'What feels loving';
      case 'communication':
        return 'Communication style';
      case 'conflict':
        return 'Conflict style';
      default:
        return 'Quiz';
    }
  }

  String get _questionCount {
    switch (quizType) {
      case 'attachment':
        return '25 questions · about 5 minutes';
      case 'love_language':
        return 'Five ratings · under a minute';
      case 'communication':
        return '20 questions · about 4 minutes';
      case 'conflict':
        return '18 questions · about 4 minutes';
      default:
        return '';
    }
  }

  String get _description {
    switch (quizType) {
      case 'attachment':
        return 'This quiz helps you understand how you tend to show up in relationships — and why.';
      case 'love_language':
        return 'What feels loving to you right now. Based on a popular framework, not a science. Change it any time.';
      case 'communication':
        return 'Understand your natural communication patterns under different conditions.';
      case 'conflict':
        return 'This reflection can help you notice approaches you may use during disagreement. Your response can change with the situation, relationship, culture, and sense of safety.';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: CircleAppBar(
        leading: CircleBackButton(
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _title,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Gap(Spacing.sm.h),
            Text(
              _questionCount,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            Gap(Spacing.xl.h),
            Text(_description, style: textTheme.bodyLarge),
            Gap(Spacing.lg.h),
            Container(
              padding: EdgeInsets.all(Spacing.md.w),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                  Gap(Spacing.sm.w),
                  Expanded(
                    child: Text(
                      'Your result is private. You choose whether to share it.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Gap(Spacing.lg.h),
            Container(
              padding: EdgeInsets.all(Spacing.md.w),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.3,
                ),
                borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'There are no right or wrong answers.',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Gap(Spacing.xs.h),
                  Text(
                    'Answer how you actually feel, not how you think you should feel.',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Spacer(),
            AppButton(
              label: 'Start quiz →',
              onPressed: () {
                switch (quizType) {
                  case 'love_language':
                    context.pushNamed('loveLanguageQuiz');
                    break;
                  case 'communication':
                    context.pushNamed('communicationStyleQuiz');
                    break;
                  case 'conflict':
                    context.pushNamed('conflictStyleQuiz');
                    break;
                  case 'attachment':
                  default:
                    context.pushNamed('attachmentQuiz', extra: quizType);
                }
              },
              size: ButtonSize.large,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}
