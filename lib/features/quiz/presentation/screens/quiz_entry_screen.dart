// lib/features/quiz/presentation/screens/quiz_entry_screen.dart

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/intro/presentation/widgets/intro_brief_layout.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_deck_body.dart';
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

  /// The big icon on its first page.
  IconData get _icon {
    switch (quizType) {
      case 'love_language':
        return Icons.volunteer_activism_outlined;
      case 'communication':
        return Icons.forum_outlined;
      case 'conflict':
        return Icons.handshake_outlined;
      case 'attachment':
      default:
        return Icons.all_inclusive;
    }
  }

  void _start(BuildContext context) {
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
  }

  // The intro's first page (owner 2026-12-16), the shared IntroBriefLayout,
  // and Start quiz at the bottom; no Docs or FAQs.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final quiet = textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurface.withValues(alpha: 0.7),
    );

    return Scaffold(
      backgroundColor: colorScheme.neutral,
      appBar: CircleAppBar(
        backgroundColor: colorScheme.neutral,
        leading: CircleBackButton(onPressed: () => Navigator.pop(context)),
      ),
      body: Column(
        children: [
          Expanded(
            child: IntroBriefLayout(
              icon: _icon,
              iconHeroTag: quizIconHeroTag(quizType),
              title: _title,
              subtitle: _questionCount,
              subtitleColor: colorScheme.primary,
              paragraph:
                  '$_description\n\nThere are no right or wrong answers. '
                  'Answer how you actually feel, not how you think you '
                  'should feel.',
              footer: [
                Gap(Spacing.lg.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: Spacing.xs),
                    Flexible(
                      child: Text(
                        'Your result is private. You choose whether to share it.',
                        style: quiet,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.all(Spacing.lg.w),
              child: AppButton(
                label: 'Start quiz',
                onPressed: () => _start(context),
                size: ButtonSize.large,
                width: double.infinity,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
