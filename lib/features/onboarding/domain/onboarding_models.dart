import 'package:attune/i10n/generated/app_localizations.dart';

enum OnboardingMode { personal, couplesPending, couples }

extension OnboardingModeLabel on OnboardingMode {
  String labelOf(AppLocalizations loc) {
    switch (this) {
      case OnboardingMode.personal:
        return loc.onboarding_modeSingle;
      case OnboardingMode.couplesPending:
        return loc.onboarding_modeWaitingForPartner;
      case OnboardingMode.couples:
        return loc.onboarding_modeInRelationship;
    }
  }

  bool get isRelationshipTrack {
    return this == OnboardingMode.couples ||
        this == OnboardingMode.couplesPending;
  }

  String get remoteModeName {
    return this == OnboardingMode.personal ? 'personal' : 'couples';
  }
}

// Owner 2026-12-16: Ask 2's unscored 25-question reflection set was removed;
// the attachment quiz is Know yourself's (lib/features/quiz), and its Read
// more stories now carry those scenarios.

/// The anchor questions for a person on their own, in order.
List<String> personalAnchorPromptsOf(AppLocalizations loc) => [
  loc.onboarding_anchorsPersonalPrompt1,
  loc.onboarding_anchorsPersonalPrompt2,
  loc.onboarding_anchorsPersonalPrompt3,
];

/// Three example answers per [personalAnchorPromptsOf] entry, same index order.
/// Shown as a bulleted hint under the field so an empty box never has to
/// carry the full weight of "what kind of answer goes here."
List<List<String>> personalAnchorExamplesOf(AppLocalizations loc) => [
  [
    loc.onboarding_anchorsPersonalExample1a,
    loc.onboarding_anchorsPersonalExample1b,
    loc.onboarding_anchorsPersonalExample1c,
  ],
  [
    loc.onboarding_anchorsPersonalExample2a,
    loc.onboarding_anchorsPersonalExample2b,
    loc.onboarding_anchorsPersonalExample2c,
  ],
  [
    loc.onboarding_anchorsPersonalExample3a,
    loc.onboarding_anchorsPersonalExample3b,
    loc.onboarding_anchorsPersonalExample3c,
  ],
];

/// The anchor questions for a person in a relationship, in order.
List<String> relationshipAnchorPromptsOf(AppLocalizations loc) => [
  loc.onboarding_anchorsCouplePrompt1,
  loc.onboarding_anchorsCouplePrompt2,
  loc.onboarding_anchorsCouplePrompt3,
];

/// Three example answers per [relationshipAnchorPromptsOf] entry, same index
/// order. See [personalAnchorExamplesOf] for why these exist.
List<List<String>> relationshipAnchorExamplesOf(AppLocalizations loc) => [
  [
    loc.onboarding_anchorsCoupleExample1a,
    loc.onboarding_anchorsCoupleExample1b,
    loc.onboarding_anchorsCoupleExample1c,
  ],
  [
    loc.onboarding_anchorsCoupleExample2a,
    loc.onboarding_anchorsCoupleExample2b,
    loc.onboarding_anchorsCoupleExample2c,
  ],
  [
    loc.onboarding_anchorsCoupleExample3a,
    loc.onboarding_anchorsCoupleExample3b,
    loc.onboarding_anchorsCoupleExample3c,
  ],
];
