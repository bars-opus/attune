// lib/features/quiz/presentation/widgets/quiz_data_use.dart
//
// Owner 2026-12-16/17: every quiz result says what happens to it. One sheet
// for all four (attachment_data_use.dart holds the attachment notes).
//
// Each line below is true of the code today (checked 2026-12-17):
//   - conflict and communication: private unless shared (ShareQuizButton,
//     couples only; the partner sees the scores and summary, never the
//     answers or earlier results, and sharing can stop);
//   - shown in Know yourself; Healing's Pattern awareness shows them, and
//     generate-healing-portrait / generate-healing-post-mortem send the main
//     style to the AI provider;
//   - a shared one is read by generate-verdict ("Your monthly summary");
//     what feels loving never is (no_love_languages test);
//   - none is read by message or session analysis or Pulse (quiz_privacy
//     test; no reads in analyse-session or compute-pulse);
//   - what feels loving is shown in the journal's "Where you're starting"
//     card (journal_starting_point.dart) and read by no AI function;
//   - all in Download my data (data_export.sql: quiz_responses,
//     psych_profiles, psych_profile_history), all ON DELETE CASCADE.
// No promise about AI training (owner: none until the AI plan is paid).
import 'package:attune/core/utils/exports/export_screens.dart';

/// One heading and its sentence in the sheet.
class QuizDataUseNote {
  const QuizDataUseNote(this.title, this.body, this.icon);

  final String title;
  final String body;
  final IconData icon;
}

/// Opens the sheet: only the notes, nothing else (owner 2026-12-16).
Future<void> showQuizDataUse(
  BuildContext context, {
  required String title,
  required List<QuizDataUseNote> notes,
}) => BottomSheetUtils.showDocumentationBottomSheet<void>(
  context: context,
  backgroundColor: Theme.of(context).colorScheme.neutral,
  widget: _QuizDataUseSheet(title: title, notes: notes),
);

/// The link under a result's Retake or Change (owner 2026-12-17), in the
/// info colour, as the attachment note's link.
class QuizDataUseLink extends StatelessWidget {
  const QuizDataUseLink({super.key, required this.label, required this.notes});

  final String label;
  final List<QuizDataUseNote> notes;

  @override
  Widget build(BuildContext context) {
    final info =
        AppColors(Theme.of(context).brightness == Brightness.dark).info;
    return Center(
      child: TextButton(
        onPressed: () => showQuizDataUse(context, title: label, notes: notes),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: info,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Conflict and communication: the same promises, named for the quiz.
List<QuizDataUseNote> styleQuizDataUse(AppLocalizations loc, String quiz) => [
  QuizDataUseNote(
    loc.quiz_dataUseStyle1Title,
    loc.quiz_dataUseStyle1Body(quiz),
    Icons.lock_outline,
  ),
  QuizDataUseNote(
    loc.quiz_dataUseStyle2Title,
    loc.quiz_dataUseStyle2Body,
    Icons.info_outline,
  ),
  QuizDataUseNote(
    loc.quiz_dataUseStyle3Title,
    loc.quiz_dataUseStyle3Body,
    Icons.auto_awesome_outlined,
  ),
  QuizDataUseNote(
    loc.quiz_dataUseStyle4Title,
    loc.quiz_dataUseStyle4Body,
    Icons.block_outlined,
  ),
  QuizDataUseNote(
    loc.quiz_dataUseStyle5Title,
    loc.quiz_dataUseStyle5Body,
    Icons.tune,
  ),
];

/// What feels loving: never read by AI.
List<QuizDataUseNote> lovingDataUseNotes(AppLocalizations loc) => [
  QuizDataUseNote(
    loc.quiz_dataUseStyle1Title,
    loc.quiz_dataUseLove1Body,
    Icons.lock_outline,
  ),
  QuizDataUseNote(
    loc.quiz_dataUseStyle2Title,
    loc.quiz_dataUseLove2Body,
    Icons.info_outline,
  ),
  QuizDataUseNote(
    loc.quiz_dataUseLove3Title,
    loc.quiz_dataUseLove3Body,
    Icons.block_outlined,
  ),
  QuizDataUseNote(
    loc.quiz_dataUseStyle5Title,
    loc.quiz_dataUseLove4Body,
    Icons.tune,
  ),
];

class _QuizDataUseSheet extends StatelessWidget {
  const _QuizDataUseSheet({required this.title, required this.notes});

  final String title;
  final List<QuizDataUseNote> notes;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final info =
        AppColors(Theme.of(context).brightness == Brightness.dark).info;

    // A plain list, easy to read (owner 2026-12-17: no note boxes): an
    // icon, a short heading, then the sentence in full.
    Widget note(QuizDataUseNote n) => Padding(
      padding: EdgeInsets.only(bottom: Spacing.lg.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Icon(n.icon, size: 22, color: info),
          ),
          Gap(Spacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.title,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                Gap(Spacing.xs.h),
                Text(n.body, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        children: [
          // Reading only, as ReadAll: the round close alone on top, the
          // heading and the list start below it (owner 2026-12-17).
          const BottomSheetHeader(title: ''),
          Gap(20.h),
          Padding(
            padding: EdgeInsets.only(bottom: Spacing.xl.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Gap(Spacing.lg.h),
                for (final n in notes) note(n),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
