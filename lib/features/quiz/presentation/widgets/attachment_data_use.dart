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

/// The link's words, in the snapshot note and as the sheet's title.
const attachmentDataUseTitle = 'How your attachment result is used';

/// Opens the sheet: only the notes, nothing else (owner 2026-12-16).
Future<void> showAttachmentDataUse(BuildContext context) => showQuizDataUse(
  context,
  title: attachmentDataUseTitle,
  notes: attachmentDataUse,
);

/// What happens to an attachment result (checked 2026-12-16, above).
const attachmentDataUse = [
  QuizDataUseNote(
    'Only you can see it',
    'Your attachment result is private to you. Your partner never sees it, '
        'and there is no way to share it, even by mistake.',
    Icons.lock_outline,
  ),
  QuizDataUseNote(
    'Where it shows up',
    'It shapes the "Where you\'re starting" card in your journal\'s Patterns '
        'tab. If you use Healing, it also helps write your healing portrait '
        'and your reflection on the relationship.',
    Icons.info_outline,
  ),
  QuizDataUseNote(
    'When AI reads it',
    'Only Healing sends your result to our AI provider, together with what '
        'you wrote there, so it can write your portrait and reflection for '
        'you. Nothing else in the app sends it to AI.',
    Icons.auto_awesome_outlined,
  ),
  QuizDataUseNote(
    'What it is never used for',
    'It is never part of your couple\'s shared readout, the analysis of your '
        'conversations, your chat or your Pulse score.',
    Icons.block_outlined,
  ),
  QuizDataUseNote(
    'Yours to change or remove',
    'You can retake the quiz whenever you like, and the new result replaces '
        'the old one. It is included when you download your data, and it is '
        'deleted when you delete your account.',
    Icons.tune,
  ),
];
