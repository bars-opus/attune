import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/onboarding/domain/onboarding_models.dart';

/// Documentation shown right before the anchors step — explains what an
/// "anchor" is and why Attune asks for them in the user's own words, so the
/// three open questions that follow don't feel like an unexplained detour
/// after the attachment quiz.
///
/// The copy branches on [mode] the same way AttachmentQuizDocs does: a
/// single user answers about themselves and their own history, a couples
/// user answers about their partner and the relationship.
class AnchorsDocs implements DocumentationModule {
  AnchorsDocs({this.mode});

  /// The mode picked earlier in onboarding, if any. Null when shown outside
  /// the onboarding flow, where the copy falls back to a mode-neutral
  /// explanation.
  final OnboardingMode? mode;

  bool get _isRelationship => mode?.isRelationshipTrack ?? false;

  bool get _isSingle => mode == OnboardingMode.personal;

  @override
  String get id => 'anchors';

  @override
  IconData get icon => Icons.anchor_outlined;

  @override
  int get order => 2;

  @override
  String getTitle(BuildContext context) =>
      AppLocalizations.of(context)!.onboarding_anchorsDocTitle;

  @override
  String getSubtitle(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    if (_isSingle) {
      return loc.onboarding_anchorsDocSubtitleSingle;
    }
    return loc.onboarding_anchorsDocSubtitleCouple;
  }

  @override
  List<ManualSection> getSections(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return [
    ManualSection(
      id: 'anchors',
      title: mode?.labelOf(loc) ?? loc.onboarding_anchorsDocSectionTitle,
      subtitle: loc.onboarding_anchorsDocSectionSubtitle,
      icon: Icons.anchor_outlined,
      category: 'Onboarding',
      order: 2,
      contents: [
        ManualContent(
          id: 'anchors_what',
          title: loc.onboarding_docWhatYoureAboutToDo,
          numberPrefix: '1',
          content: loc.onboarding_anchorsDocWhat,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'anchors_how',
          title: loc.onboarding_docHowEachQuestionWorks,
          numberPrefix: '2',
          content: loc.onboarding_anchorsDocHowIntro,
          type: ManualContentType.bulletList,
          bulletPoints: [
            loc.onboarding_anchorsDocHow1,
            loc.onboarding_anchorsDocHow2,
            loc.onboarding_anchorsDocHow3,
            loc.onboarding_anchorsDocHow4,
            loc.onboarding_anchorsDocHow5,
          ],
        ),
        if (_isSingle)
          ManualContent(
            id: 'anchors_why_single',
            title: loc.onboarding_docWhyWeAsk,
            numberPrefix: '3',
            content: loc.onboarding_anchorsDocWhySingleIntro,
            type: ManualContentType.bulletList,
            bulletPoints: [
              loc.onboarding_anchorsDocWhySingle1,
              loc.onboarding_anchorsDocWhySingle2,
              loc.onboarding_anchorsDocWhySingle3,
            ],
          )
        else
          ManualContent(
            id: 'anchors_why_couple',
            title: loc.onboarding_docWhyWeAsk,
            numberPrefix: '3',
            content: loc.onboarding_anchorsDocWhyCoupleIntro,
            type: ManualContentType.bulletList,
            bulletPoints: [
              loc.onboarding_anchorsDocWhyCouple1,
              loc.onboarding_anchorsDocWhyCouple2,
              loc.onboarding_anchorsDocWhyCouple3,
            ],
          ),
        ManualContent(
          id: 'anchors_honesty',
          title: '',
          content: loc.onboarding_anchorsDocHonesty,
          type: ManualContentType.tip,
        ),
        ManualContent(
          id: 'anchors_privacy',
          title: '',
          content:
              _isRelationship
                  ? loc.onboarding_anchorsDocPrivacyCouple
                  : loc.onboarding_anchorsDocPrivacySingle,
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
        id: 'faq_anchors_1',
        question: loc.onboarding_anchorsDocFaq1Q,
        answer: loc.onboarding_anchorsDocFaq1A,
        category: 'Onboarding',
        order: 1,
      ),
      FAQModel(
        id: 'faq_anchors_2',
        question: loc.onboarding_anchorsDocFaq2Q,
        answer: loc.onboarding_anchorsDocFaq2A,
        category: 'Onboarding',
        order: 2,
      ),
      if (!_isSingle)
        FAQModel(
          id: 'faq_anchors_partner',
          question: loc.onboarding_anchorsDocFaqPartnerQ,
          answer: loc.onboarding_anchorsDocFaqPartnerA,
          category: 'Onboarding',
          order: 3,
        ),
      FAQModel(
        id: 'faq_anchors_3',
        question: loc.onboarding_anchorsDocFaq3Q,
        answer: loc.onboarding_anchorsDocFaq3A,
        category: 'Onboarding',
        order: 4,
      ),
    ];
  }
}
