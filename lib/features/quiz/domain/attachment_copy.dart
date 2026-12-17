// lib/features/quiz/domain/attachment_copy.dart
//
// The words for each attachment result type: its name, the short description
// and the three practice lines. Kept out of the scoring service so they can
// be shown in the person's language. A middle-range score is one of the four
// recognised styles with a lean, never a blended name (owner 2026-12-17).
import 'package:attune/i10n/generated/app_localizations.dart';

String attachmentDisplayName(AppLocalizations loc, String type) {
  switch (type) {
    case 'secure':
      return loc.quiz_attachmentName_secure;
    case 'anxious':
      return loc.quiz_attachmentName_anxious;
    case 'avoidant':
      return loc.quiz_attachmentName_avoidant;
    case 'fearful':
      return loc.quiz_attachmentName_fearful;
    case 'anxious_secure':
      return loc.quiz_attachmentLeanName_anxiousSecure;
    case 'secure_avoidant':
      return loc.quiz_attachmentLeanName_secureAvoidant;
    case 'anxious_avoidant':
      return loc.quiz_attachmentLeanName_anxiousAvoidant;
    case 'avoidant_anxious':
      return loc.quiz_attachmentLeanName_avoidantAnxious;
    case 'fearful_secure':
      return loc.quiz_attachmentLeanName_fearfulSecure;
    default:
      return loc.quiz_attachmentName_secure;
  }
}

String attachmentPoeticDescription(AppLocalizations loc, String type) {
  switch (type) {
    case 'secure':
      return loc.quiz_attachmentPoetic_secure;
    case 'anxious':
      return loc.quiz_attachmentPoetic_anxious;
    case 'avoidant':
      return loc.quiz_attachmentPoetic_avoidant;
    case 'fearful':
      return loc.quiz_attachmentPoetic_fearful;
    case 'anxious_secure':
      return loc.quiz_attachmentPoetic_anxiousSecure;
    case 'secure_avoidant':
      return loc.quiz_attachmentPoetic_secureAvoidant;
    case 'anxious_avoidant':
      return loc.quiz_attachmentPoetic_anxiousAvoidant;
    case 'avoidant_anxious':
      return loc.quiz_attachmentPoetic_avoidantAnxious;
    case 'fearful_secure':
      return loc.quiz_attachmentPoetic_fearfulSecure;
    default:
      return '';
  }
}

List<String> attachmentPracticeBullets(AppLocalizations loc, String type) {
  switch (type) {
    case 'secure':
      return [
        loc.quiz_attachmentPractice_secure1,
        loc.quiz_attachmentPractice_secure2,
        loc.quiz_attachmentPractice_secure3,
      ];
    case 'anxious':
      return [
        loc.quiz_attachmentPractice_anxious1,
        loc.quiz_attachmentPractice_anxious2,
        loc.quiz_attachmentPractice_anxious3,
      ];
    case 'avoidant':
      return [
        loc.quiz_attachmentPractice_avoidant1,
        loc.quiz_attachmentPractice_avoidant2,
        loc.quiz_attachmentPractice_avoidant3,
      ];
    case 'fearful':
      return [
        loc.quiz_attachmentPractice_fearful1,
        loc.quiz_attachmentPractice_fearful2,
        loc.quiz_attachmentPractice_fearful3Soft,
      ];
    case 'anxious_secure':
      return [
        loc.quiz_attachmentPractice_anxiousSecure1,
        loc.quiz_attachmentPractice_anxiousSecure2,
        loc.quiz_attachmentPractice_anxiousSecure3,
      ];
    case 'secure_avoidant':
      return [
        loc.quiz_attachmentPractice_secureAvoidant1,
        loc.quiz_attachmentPractice_secureAvoidant2,
        loc.quiz_attachmentPractice_secureAvoidant3,
      ];
    case 'anxious_avoidant':
      return [
        loc.quiz_attachmentPractice_anxiousAvoidant1,
        loc.quiz_attachmentPractice_anxiousAvoidant2,
        loc.quiz_attachmentPractice_anxiousAvoidant3Soft,
      ];
    case 'avoidant_anxious':
      return [
        loc.quiz_attachmentPractice_avoidantAnxious1,
        loc.quiz_attachmentPractice_avoidantAnxious2,
        loc.quiz_attachmentPractice_avoidantAnxious3,
      ];
    case 'fearful_secure':
      return [
        loc.quiz_attachmentPractice_fearfulSecure1,
        loc.quiz_attachmentPractice_fearfulSecure2,
        loc.quiz_attachmentPractice_fearfulSecure3,
      ];
    default:
      return const [];
  }
}
