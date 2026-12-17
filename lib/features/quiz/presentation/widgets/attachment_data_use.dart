// lib/features/quiz/presentation/widgets/attachment_data_use.dart
//
// Owner 2026-12-16: be open about what happens to an attachment result.
// Each line is true of the code today (checked 2026-12-16):
//   - private: no share path, a partner can't open one (Spec 5, F9 (3));
//   - shown in the journal's "Where you're starting" card
//     (journal_starting_point.dart);
//   - read by Healing's portrait and post-mortem, which send it to the AI
//     provider (generate-healing-portrait, generate-healing-post-mortem);
//   - never read by the couple readout (attachment can't be shared), the
//     session or message analysis (attachment_privacy / quiz_privacy
//     tests), or Pulse;
//   - in Download my data (data_export.sql), deleted with the account
//     (psych_profiles ON DELETE CASCADE).
// No promise about AI training (owner: none until the AI plan is paid).
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_data_use.dart';

/// Opens the sheet: only the notes, nothing else (owner 2026-12-16).
Future<void> showAttachmentDataUse(BuildContext context) {
  final loc = AppLocalizations.of(context)!;
  return showQuizDataUse(
    context,
    title: loc.quiz_attachmentDataUseTitle,
    notes: attachmentDataUseNotes(loc),
  );
}

/// What happens to an attachment result (checked 2026-12-16, above).
List<QuizDataUseNote> attachmentDataUseNotes(AppLocalizations loc) => [
  QuizDataUseNote(
    loc.quiz_dataUseAttachment1Title,
    loc.quiz_dataUseAttachment1Body,
    Icons.lock_outline,
  ),
  QuizDataUseNote(
    loc.quiz_dataUseStyle2Title,
    loc.quiz_dataUseAttachment2Body,
    Icons.info_outline,
  ),
  QuizDataUseNote(
    loc.quiz_dataUseStyle3Title,
    loc.quiz_dataUseAttachment3Body,
    Icons.auto_awesome_outlined,
  ),
  QuizDataUseNote(
    loc.quiz_dataUseStyle4Title,
    loc.quiz_dataUseAttachment4Body,
    Icons.block_outlined,
  ),
  QuizDataUseNote(
    loc.quiz_dataUseStyle5Title,
    loc.quiz_dataUseAttachment5Body,
    Icons.tune,
  ),
];
