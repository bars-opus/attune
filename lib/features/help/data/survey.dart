// The survey's questions and answers (owner 2026-12-01). The wire values
// are the only ones send_app_feedback takes (20261201120000_app_feedback).
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:flutter/foundation.dart';

enum SurveyWorking {
  veryWell('very_well', 'Very well'),
  well('well', 'Well'),
  okay('okay', "It's okay"),
  notWell('not_well', 'Not very well'),
  badly('badly', 'Badly');

  const SurveyWorking(this.wire, this.label);

  final String wire;
  final String label;
}

/// "How would you feel if you could no longer use Attune?"
enum SurveyWithoutIt {
  very('very', 'Very disappointed'),
  somewhat('somewhat', 'A little disappointed'),
  not('not', "I wouldn't mind");

  const SurveyWithoutIt(this.wire, this.label);

  final String wire;
  final String label;
}

/// What Attune can do, in the words people know it by.
enum SurveyFeature {
  chat('chat', 'Chat', {AppPath.relationship}),
  stories('stories', 'Stories', {AppPath.relationship}),
  plans('plans', 'Calendar and reminders', {AppPath.relationship}),
  couplesJournal('couples_journal', 'Couples journal', {AppPath.relationship}),
  map('map', 'Map', {AppPath.relationship}),
  games('games', 'Games', {AppPath.relationship}),
  pulse('pulse', 'Pulse', {AppPath.relationship}),
  aiHelp('ai_help', 'Ask Attune', {AppPath.relationship}),
  dating('dating', 'Dating', {AppPath.dating}),
  quizzes('quizzes', 'Quizzes', {}),
  reflection('reflection', 'Reflection journal', {}),
  healing('healing', 'Healing', {AppPath.dating, AppPath.justMe}),
  opinions('opinions', 'Opinions', {}),
  other('other', 'Something else', {});

  const SurveyFeature(this.wire, this.label, this._paths);

  final String wire;
  final String label;

  /// The ways of using Attune it belongs to; empty: all of them.
  final Set<AppPath> _paths;

  /// What to ask about: only what this person can have met. Dating is
  /// asked only of someone who uses it, and an unknown path is asked about
  /// what everyone has.
  static List<SurveyFeature> forPerson({
    required AppPath? path,
    bool usesDating = false,
    bool hasMap = false,
  }) => [
    for (final f in values)
      if (switch (f) {
        dating => usesDating,
        map => hasMap && path == AppPath.relationship,
        _ => f._paths.isEmpty || f._paths.contains(path),
      })
        f,
  ];
}

enum SurveyWhy {
  hardToFind('hard_to_find', "It's hard to find"),
  confusing('confusing', "It's confusing"),
  slowOrBroken('slow_or_broken', "It's slow, or doesn't work"),
  notNeeded('not_needed', "I don't need it"),
  uncomfortable('uncomfortable', 'It makes me uncomfortable'),
  missing('missing_something', "It's missing something");

  const SurveyWhy(this.wire, this.label);

  final String wire;
  final String label;
}

/// One page each, in this order.
enum SurveyPage {
  working,
  withoutIt,
  usesMost,
  likesLeast,
  leastWhy,
  improve,
  improveHow,
  addFeature,
  recommend,
  anythingElse,
}

/// The answers so far. Every one may be left out.
class SurveyAnswers {
  SurveyWorking? working;
  SurveyWithoutIt? withoutIt;
  SurveyFeature? usesMost;

  /// Null while unanswered; [likesAll] is "nothing".
  SurveyFeature? likesLeast;
  bool likesAll = false;
  final Set<SurveyWhy> leastWhy = {};

  /// At most [maxImprove], in the order chosen.
  final List<SurveyFeature> improve = [];
  String improveHow = '';
  String addFeature = '';

  /// 0 to 10.
  int? recommend;
  String anythingElse = '';

  static const maxImprove = 3;

  /// The server's limit, in code points.
  static const maxWords = 500;

  static bool tooLong(String words) => words.trim().runes.length > maxWords;

  /// Whether [page] is asked at all, given the answers before it.
  bool asks(SurveyPage page) => switch (page) {
    SurveyPage.leastWhy => likesLeast != null,
    SurveyPage.improveHow => improve.isNotEmpty,
    _ => true,
  };

  bool answered(SurveyPage page) => switch (page) {
    SurveyPage.working => working != null,
    SurveyPage.withoutIt => withoutIt != null,
    SurveyPage.usesMost => usesMost != null,
    SurveyPage.likesLeast => likesLeast != null || likesAll,
    SurveyPage.leastWhy => leastWhy.isNotEmpty,
    SurveyPage.improve => improve.isNotEmpty,
    SurveyPage.improveHow => improveHow.trim().isNotEmpty,
    SurveyPage.addFeature => addFeature.trim().isNotEmpty,
    SurveyPage.recommend => recommend != null,
    SurveyPage.anythingElse => anythingElse.trim().isNotEmpty,
  };

  /// Too long to send, on the page that asks for words.
  bool blocked(SurveyPage page) => switch (page) {
    SurveyPage.improveHow => tooLong(improveHow),
    SurveyPage.addFeature => tooLong(addFeature),
    SurveyPage.anythingElse => tooLong(anythingElse),
    _ => false,
  };

  bool get isEmpty => toJson().isEmpty;

  Map<String, Object> toJson() => {
    if (working != null) 'working': working!.wire,
    if (withoutIt != null) 'without_it': withoutIt!.wire,
    if (usesMost != null) 'uses_most': usesMost!.wire,
    if (likesLeast != null)
      'likes_least': likesLeast!.wire
    else if (likesAll)
      'likes_least': 'none',
    // Asked only about a feature liked least, so never kept without one.
    if (asks(SurveyPage.leastWhy) && leastWhy.isNotEmpty)
      'least_why': [
        for (final why in SurveyWhy.values)
          if (leastWhy.contains(why)) why.wire,
      ],
    if (improve.isNotEmpty) 'improve': [for (final f in improve) f.wire],
    if (asks(SurveyPage.improveHow) && improveHow.trim().isNotEmpty)
      'improve_how': improveHow.trim(),
    if (addFeature.trim().isNotEmpty) 'add_feature': addFeature.trim(),
    if (recommend != null) 'recommend': recommend!,
    if (anythingElse.trim().isNotEmpty) 'anything_else': anythingElse.trim(),
  };

  @visibleForTesting
  static Set<String> get keys => {
    'working',
    'without_it',
    'uses_most',
    'likes_least',
    'least_why',
    'improve',
    'improve_how',
    'add_feature',
    'recommend',
    'anything_else',
  };
}
