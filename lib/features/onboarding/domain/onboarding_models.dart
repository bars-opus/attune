enum OnboardingMode { personal, couplesPending, couples }

extension OnboardingModeLabel on OnboardingMode {
  String get label {
    switch (this) {
      case OnboardingMode.personal:
        return 'Single';
      case OnboardingMode.couplesPending:
        return 'Waiting for partner';
      case OnboardingMode.couples:
        return 'In a relationship';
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
const personalAnchorPrompts = <String>[
  'What do you most want to understand about yourself in relationships?',
  'What pattern from past relationships are you trying to do differently?',
  'What does a steady relationship feel like to you?',
];

/// Three example answers per [personalAnchorPrompts] entry, same index order.
/// Shown as a bulleted hint under the field so an empty box never has to
/// carry the full weight of "what kind of answer goes here."
const personalAnchorExamples = <List<String>>[
  [
    'I shut down instead of saying what\'s bothering me',
    'I want to know why I pick partners who feel unavailable',
    'I\'m not sure if I actually like being alone or just fear closeness',
  ],
  [
    'Stop assuming they\'ll leave before giving them a reason to stay',
    'Speak up earlier instead of waiting until I\'m already resentful',
    'Let someone in slower, but more honestly',
  ],
  [
    'Being able to disagree without either of us panicking',
    'Knowing where I stand even on a quiet, uneventful day',
    'Coming back to each other after a bad moment, not just avoiding it',
  ],
];

const relationshipAnchorPrompts = <String>[
  'What\'s one thing you genuinely admire about your partner?',
  'What\'s one thing you\'re hoping this relationship gives you more of?',
  'What\'s one pattern from past relationships you\'re trying to do differently?',
];

/// Three example answers per [relationshipAnchorPrompts] entry, same index
/// order. See [personalAnchorExamples] for why these exist.
const relationshipAnchorExamples = <List<String>>[
  [
    'How they stay calm when I\'m spiraling',
    'The way they remember small things I mentioned once',
    'Their patience when I need time before I can talk about something',
  ],
  [
    'More reassurance without having to ask for it',
    'Feeling like a team when things get hard, not opponents',
    'More easy, unplanned time together',
  ],
  [
    'Bringing up problems earlier instead of letting them build up',
    'Not going quiet when I\'m actually hurt',
    'Trusting instead of needing constant proof',
  ],
];
