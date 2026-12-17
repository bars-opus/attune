// The survey's questions and answers (owner 2026-12-01). The wire values
// are the only ones send_app_feedback takes (20261201120000_app_feedback).
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';

enum SurveyWorking {
  veryWell('very_well'),
  well('well'),
  okay('okay'),
  notWell('not_well'),
  badly('badly');

  const SurveyWorking(this.wire);

  final String wire;
}

/// "How would you feel if you could no longer use Attune?"
enum SurveyWithoutIt {
  very('very'),
  somewhat('somewhat'),
  not('not');

  const SurveyWithoutIt(this.wire);

  final String wire;
}

/// What Attune can do, in the words people know it by.
enum SurveyFeature {
  chat('chat', {AppPath.relationship}),
  stories('stories', {AppPath.relationship}),
  plans('plans', {AppPath.relationship}),
  couplesJournal('couples_journal', {AppPath.relationship}),
  map('map', {AppPath.relationship}),
  games('games', {AppPath.relationship}),
  pulse('pulse', {AppPath.relationship}),
  aiHelp('ai_help', {AppPath.relationship}),
  dating('dating', {AppPath.dating}),
  quizzes('quizzes', {}),
  reflection('reflection', {}),
  healing('healing', {AppPath.dating, AppPath.justMe}),
  opinions('opinions', {}),
  other('other', {});

  const SurveyFeature(this.wire, this._paths);

  final String wire;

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
  hardToFind('hard_to_find'),
  confusing('confusing'),
  slowOrBroken('slow_or_broken'),
  notNeeded('not_needed'),
  uncomfortable('uncomfortable'),
  missing('missing_something');

  const SurveyWhy(this.wire);

  final String wire;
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

extension SurveyWorkingLabel on SurveyWorking {
  /// What a person reads for this choice.
  String label(AppLocalizations l) => switch (this) {
    SurveyWorking.veryWell => l.help_survey_working_veryWell,
    SurveyWorking.well => l.help_survey_working_well,
    SurveyWorking.okay => l.help_survey_working_okay,
    SurveyWorking.notWell => l.help_survey_working_notWell,
    SurveyWorking.badly => l.help_survey_working_badly,
  };
}

extension SurveyWithoutItLabel on SurveyWithoutIt {
  /// What a person reads for this choice.
  String label(AppLocalizations l) => switch (this) {
    SurveyWithoutIt.very => l.help_survey_withoutIt_very,
    SurveyWithoutIt.somewhat => l.help_survey_withoutIt_somewhat,
    SurveyWithoutIt.not => l.help_survey_withoutIt_not,
  };
}

extension SurveyFeatureLabel on SurveyFeature {
  /// What a person reads for this choice.
  String label(AppLocalizations l) => switch (this) {
    SurveyFeature.chat => l.help_survey_feature_chat,
    SurveyFeature.stories => l.help_survey_feature_stories,
    SurveyFeature.plans => l.help_survey_feature_plans,
    SurveyFeature.couplesJournal => l.help_survey_feature_couplesJournal,
    SurveyFeature.map => l.help_survey_feature_map,
    SurveyFeature.games => l.help_survey_feature_games,
    SurveyFeature.pulse => l.help_survey_feature_pulse,
    SurveyFeature.aiHelp => l.help_survey_feature_aiHelp,
    SurveyFeature.dating => l.help_survey_feature_dating,
    SurveyFeature.quizzes => l.help_survey_feature_quizzes,
    SurveyFeature.reflection => l.help_survey_feature_reflection,
    SurveyFeature.healing => l.help_survey_feature_healing,
    SurveyFeature.opinions => l.help_survey_feature_opinions,
    SurveyFeature.other => l.help_survey_feature_other,
  };
}

extension SurveyWhyLabel on SurveyWhy {
  /// What a person reads for this choice.
  String label(AppLocalizations l) => switch (this) {
    SurveyWhy.hardToFind => l.help_survey_why_hardToFind,
    SurveyWhy.confusing => l.help_survey_why_confusing,
    SurveyWhy.slowOrBroken => l.help_survey_why_slowOrBroken,
    SurveyWhy.notNeeded => l.help_survey_why_notNeeded,
    SurveyWhy.uncomfortable => l.help_survey_why_uncomfortable,
    SurveyWhy.missing => l.help_survey_why_missing,
  };
}
