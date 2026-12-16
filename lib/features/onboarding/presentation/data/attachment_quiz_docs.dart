import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/onboarding/domain/onboarding_models.dart';

/// Documentation shown right before the attachment quiz — explains what the
/// quiz is, why Attune asks it, and how the answers get used, so the 26
/// questions that follow don't feel like an unexplained wall of prompts.
///
/// The copy branches on [mode]. A single user's most common objection is
/// "why am I answering relationship questions when I'm not in one?", so the
/// Personal-mode copy answers that head-on rather than reusing couples copy
/// that talks about a partner they don't have. Per ATTUNE_MASTER_SPEC
/// "Onboarding fork", the quiz is deliberately up front for singles —
/// self-initiated self-knowledge is the value, not a partner comparison.
class AttachmentQuizDocs implements DocumentationModule {
  AttachmentQuizDocs({this.mode});

  /// The mode picked on the previous step, if any. Null when shown outside the
  /// onboarding flow (e.g. the general documentation registry), where the copy
  /// falls back to a mode-neutral explanation.
  final OnboardingMode? mode;

  /// Couples and couples-pending share the partner-facing copy; personal and
  /// an unknown mode do not.
  bool get _isRelationship => mode?.isRelationshipTrack ?? false;

  /// True only for a user who explicitly said they are single, as opposed to
  /// a null mode outside the onboarding flow — the "you're single, here's why
  /// this still matters" framing would be confusing without that context.
  bool get _isSingle => mode == OnboardingMode.personal;

  @override
  String get id => 'attachmentQuiz';

  @override
  IconData get icon => Icons.psychology_outlined;

  @override
  int get order => 1;

  @override
  String getTitle(BuildContext context) =>
      AppLocalizations.of(context)!.onboarding_attachDocTitle;

  @override
  String getSubtitle(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final count = attachmentQuestions.length;
    if (_isSingle) {
      return loc.onboarding_attachDocSubtitleSingle(count);
    }
    return loc.onboarding_attachDocSubtitleCouple(count);
  }

  @override
  List<ManualSection> getSections(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final count = attachmentQuestions.length;
    return [
    ManualSection(
      id: 'attachmentQuiz',
      title: mode?.labelOf(loc) ?? loc.onboarding_attachDocSectionTitle,
      subtitle: loc.onboarding_attachDocSectionSubtitle,
      icon: Icons.psychology_outlined,
      category: 'Onboarding',
      order: 1,
      contents: [
        ManualContent(
          id: 'quiz_what',
          title: loc.onboarding_docWhatYoureAboutToDo,
          numberPrefix: '1',
          content: loc.onboarding_attachDocWhat(count),
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'quiz_how',
          title: loc.onboarding_docHowEachQuestionWorks,
          numberPrefix: '2',
          content: loc.onboarding_attachDocHowIntro(count),
          type: ManualContentType.bulletList,
          bulletPoints: [
            loc.onboarding_attachDocHow1(count),
            loc.onboarding_attachDocHow2,
            loc.onboarding_attachDocHow3,
            loc.onboarding_attachDocHow4,
            loc.onboarding_attachDocHow5,
            loc.onboarding_attachDocHow6,
          ],
        ),
        if (_isSingle)
          ManualContent(
            id: 'quiz_why_single',
            title: loc.onboarding_attachDocWhySingleTitle,
            numberPrefix: '3',
            content: loc.onboarding_attachDocWhySingleIntro,
            type: ManualContentType.bulletList,
            bulletPoints: [
              loc.onboarding_attachDocWhySingle1,
              loc.onboarding_attachDocWhySingle2,
              loc.onboarding_attachDocWhySingle3,
              loc.onboarding_attachDocWhySingle4,
            ],
          )
        else
          ManualContent(
            id: 'quiz_why_couple',
            title: loc.onboarding_docWhyWeAsk,
            numberPrefix: '3',
            content: loc.onboarding_attachDocWhyCoupleIntro,
            type: ManualContentType.bulletList,
            bulletPoints: [
              loc.onboarding_attachDocWhyCouple1,
              loc.onboarding_attachDocWhyCouple2,
              loc.onboarding_attachDocWhyCouple3,
            ],
          ),
        ManualContent(
          id: 'quiz_honesty',
          title: '',
          content: loc.onboarding_attachDocHonesty,
          type: ManualContentType.tip,
        ),
        ManualContent(
          id: 'quiz_privacy',
          title: '',
          content:
              _isRelationship
                  ? loc.onboarding_attachDocPrivacyCouple
                  : loc.onboarding_attachDocPrivacySingle,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];
  }

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return [
      FAQModel(
        id: 'faq_attachment_quiz_1',
        question: loc.onboarding_attachDocFaq1Q,
        answer: loc.onboarding_attachDocFaq1A,
        category: 'Onboarding',
        order: 1,
      ),
      if (_isSingle) ...[
        FAQModel(
          id: 'faq_attachment_quiz_single_relevance',
          question: loc.onboarding_attachDocFaqRelevanceQ,
        answer: loc.onboarding_attachDocFaqRelevanceA,
          category: 'Onboarding',
          order: 2,
        ),
        FAQModel(
          id: 'faq_attachment_quiz_single_answering',
          question: loc.onboarding_attachDocFaqAnsweringQ,
        answer: loc.onboarding_attachDocFaqAnsweringA,
          category: 'Onboarding',
          order: 3,
        ),
        FAQModel(
          id: 'faq_attachment_quiz_single_wait',
          question: loc.onboarding_attachDocFaqWaitQ,
        answer: loc.onboarding_attachDocFaqWaitA,
          category: 'Onboarding',
          order: 4,
        ),
      ] else
        FAQModel(
          id: 'faq_attachment_quiz_2',
          question: loc.onboarding_attachDocFaqPartnerQ,
        answer: loc.onboarding_attachDocFaqPartnerA,
          category: 'Onboarding',
          order: 2,
        ),
      FAQModel(
        id: 'faq_attachment_quiz_3',
        question: loc.onboarding_attachDocFaqRetakeQ,
        answer: loc.onboarding_attachDocFaqRetakeA,
        category: 'Onboarding',
        order: 5,
      ),
    ];
  }
}
