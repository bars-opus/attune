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

  String _title(AppLocalizations loc) {
    switch (quizType) {
      case 'attachment':
        return loc.quiz_attachmentStyleTitle;
      case 'love_language':
        return loc.quiz_loveLanguageTitle;
      case 'communication':
        return loc.quiz_communicationStyleTitle;
      case 'conflict':
        return loc.quiz_conflictStyleTitle;
      default:
        return loc.quiz_titleDefault;
    }
  }

  String _questionCount(AppLocalizations loc) {
    switch (quizType) {
      case 'attachment':
        return loc.quiz_questionCount(25, 5);
      case 'love_language':
        return loc.quiz_loveLanguageCount;
      case 'communication':
        return loc.quiz_questionCount(20, 4);
      case 'conflict':
        return loc.quiz_questionCount(18, 4);
      default:
        return '';
    }
  }

  String _description(AppLocalizations loc) {
    switch (quizType) {
      case 'attachment':
        return loc.quiz_entryAttachment;
      case 'love_language':
        return loc.quiz_entryLoveLanguage;
      case 'communication':
        return loc.quiz_entryCommunication;
      case 'conflict':
        return loc.quiz_entryConflict;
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
    final loc = AppLocalizations.of(context)!;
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
              title: _title(loc),
              subtitle: _questionCount(loc),
              subtitleColor: colorScheme.primary,
              paragraph:
                  '${_description(loc)}\n\n${loc.quiz_entryNoRightAnswers}',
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
                        loc.quiz_entryPrivate,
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
                label: loc.profile_startQuiz,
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
