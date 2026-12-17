// lib/core/documentation/documentation_registry.dart
import 'package:attune/app/documentations/user_manual/data/about_attune_docs.dart';
import 'package:attune/app/documentations/user_manual/data/appreciation_docs.dart';
import 'package:attune/app/documentations/user_manual/data/chess_docs.dart';
import 'package:attune/app/documentations/user_manual/data/contacts_docs.dart';
import 'package:attune/app/documentations/user_manual/data/couple_map_docs.dart';
import 'package:attune/app/documentations/user_manual/data/couples_journal_docs.dart';
import 'package:attune/app/documentations/user_manual/data/hard_moment_docs.dart';
import 'package:attune/app/documentations/user_manual/data/how_you_use_attune_docs.dart';
import 'package:attune/app/documentations/user_manual/data/about_us_docs.dart';
import 'package:attune/app/documentations/user_manual/data/planning_docs.dart';
import 'package:attune/app/documentations/user_manual/data/plans_docs.dart';
import 'package:attune/app/documentations/user_manual/data/pool_docs.dart';
import 'package:attune/app/documentations/user_manual/data/privacy_data_docs.dart';
import 'package:attune/app/documentations/user_manual/data/quiet_states_docs.dart';
import 'package:attune/app/documentations/user_manual/data/relationship_lifecycle_docs.dart';
import 'package:attune/app/documentations/user_manual/data/safety_check_docs.dart';
import 'package:attune/app/documentations/user_manual/data/share_a_win_docs.dart';
import 'package:attune/app/documentations/user_manual/data/streaks_docs.dart';
import 'package:attune/app/documentations/user_manual/data/together_docs.dart';
import 'package:attune/app/documentations/user_manual/data/attachment_style_quiz_docs.dart';
import 'package:attune/app/documentations/user_manual/data/attachment_styles_docs.dart';
import 'package:attune/app/documentations/user_manual/data/chat_docs.dart';
import 'package:attune/app/documentations/user_manual/data/communication_style_quiz_docs.dart';
import 'package:attune/app/documentations/user_manual/data/community_questions_docs.dart';
import 'package:attune/app/documentations/user_manual/data/conflict_style_quiz_docs.dart';
import 'package:attune/app/documentations/user_manual/data/conflict_translator_docs.dart';
import 'package:attune/app/documentations/user_manual/data/dating_mode_docs.dart';
import 'package:attune/app/documentations/user_manual/data/games_docs.dart';
import 'package:attune/app/documentations/user_manual/data/healing_docs.dart';
import 'package:attune/app/documentations/user_manual/data/love_language_quiz_docs.dart';
import 'package:attune/app/documentations/user_manual/data/opinions_docs.dart';
import 'package:attune/app/documentations/user_manual/data/pulse_docs.dart';
import 'package:attune/app/documentations/user_manual/data/reflection_journal_docs.dart';
import 'package:attune/app/documentations/user_manual/data/safety_docs.dart';
import 'package:attune/app/documentations/user_manual/data/snakes_and_ladders_docs.dart';
import 'package:attune/app/documentations/user_manual/data/thirty_six_questions_docs.dart';
import 'package:attune/app/documentations/user_manual/data/this_or_that_docs.dart';
import 'package:attune/app/documentations/user_manual/data/truth_or_dare_docs.dart';
import 'package:attune/app/documentations/user_manual/data/verdict_docs.dart';
import 'package:attune/app/documentations/user_manual/data/word_hunt_docs.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart';
import 'package:attune/features/chat/domain/services/chat_feature_flags.dart';
import 'package:attune/features/dating/domain/services/dating_feature_flags.dart';
import 'package:attune/features/onboarding/presentation/data/anchors_docs.dart';

/// Every manual topic, registered once. A topic that explains a feature
/// behind a feature flag declares it in [_requiredFlags] and is listed only
/// while every one of its flags is on, so nobody reads about a feature they
/// cannot find.
class DocumentationRegistry {
  static final Map<String, DocumentationModule> _idMap = {};

  /// Topic id -> the feature flags that must all be on to list it.
  static const Map<String, List<String>> _requiredFlags = {
    'hardMoment': [
      ChatFeatureFlags.conflictToolkit,
      ChatFeatureFlags.privateSafetyCheck,
    ],
    'safetyCheck': [ChatFeatureFlags.privateSafetyCheck],
    'appreciation': [ChatFeatureFlags.appreciationNotes],
    'shareAWin': [ChatFeatureFlags.shareAWin],
    'streaks': [ChatFeatureFlags.ephemeralVideo, ChatFeatureFlags.videoSharing],
    'quietStates': [ChatFeatureFlags.quietStates],
    'coupleMap': [ChatFeatureFlags.coupleMap],
    // These two reflections wait for clinical sign-off.
    'communicationQuiz': [ChatFeatureFlags.quizClinicalSignoff],
    'conflictStyleQuiz': [ChatFeatureFlags.quizClinicalSignoff],
    // Spec 1 W3c: the paths (flow_paths_v2 needs flow_signin_v2).
    'howYouUseAttune': ['flow_signin_v2', 'flow_paths_v2'],
    // Spec 1 W5: About us (couple_profile needs flow_couples_v2, which
    // needs flow_paths_v2, which needs flow_signin_v2).
    'aboutUs': [
      'flow_signin_v2',
      'flow_paths_v2',
      'flow_couples_v2',
      'couple_profile',
    ],
    // Spec 2 W3c: Dating (dating_mode_enabled is read through
    // get_dating_home, R-35).
    'datingMode': [
      'flow_signin_v2',
      'flow_paths_v2',
      DatingFeatureFlags.datingModeEnabled,
    ],
    // Subscriptions phase 3: Plans, only while subscriptions are on.
    'plans': ['subscriptions_enabled'],
  };

  static List<String> requiredFlags(String moduleId) =>
      _requiredFlags[moduleId] ?? const [];

  /// Passage id -> the flags that must all be on to show it: a sentence in
  /// an ungated topic about a feature behind flags (B7 ruling M-3).
  static const Map<String, List<String>> _passageFlags = {
    // Spec 1 W3c: the journal reminder (Your space, Settings).
    'journalReminder': ['flow_signin_v2', 'flow_paths_v2'],
    // Spec 2 W8b (R-80): Settings -> App icon (the row's own flags).
    'appIcon': ['flow_signin_v2', 'flow_paths_v2'],
    // Spec 1 W7a: help for the country you're in (Support resources v2).
    'supportResourcesV2': ['support_resources_v2'],
    // Spec 1 W9b: the content filter, the support link, the at-risk reason.
    'opinionsSafety': ['opinions_safety_v1'],
    // Dictation (plan 2026-12-03).
    'dictation': ['dictation'],
    // Journal: saving offline and search (plan 2026-12-05).
    'journalOfflineSearch': ['journal_offline_search'],
    // Planning workspace Round 1: item details, Ask, hearts, reminders,
    // reordering; the activity switch also needs the server's push flag.
    'planningWorkspace': ['planning_workspace_r1'],
    'planningActivity': ['planning_workspace_r1', 'planning_activity_push'],
    // Planning workspace Round 2: Wishlist and gifts.
    'planningWishlist': ['planning_workspace_r2'],
    // Planning workspace Round 3: Groceries.
    'planningGroceries': ['planning_workspace_r3'],
    // Planning workspace Round 4: To-dos (take turns, Today / Upcoming).
    'planningTodosR4': ['planning_workspace_r4'],
    // Planning workspace Round 5: Goals.
    'planningGoalsR5': ['planning_workspace_r5'],
    // Planning workspace Round 6: Money and big days.
    'planningMoneyR6': ['planning_workspace_r6'],
    // Planning workspace Round 7: date ideas, trip days, pick your dates.
    'planningRestR7': ['planning_workspace_r7'],
    // Home & bills v2: due order, longer repeats, top-ups, Spent.
    'planningBillsV2': ['planning_workspace_r6', 'planning_bills_v2'],
    // Subscriptions phase 3: what Plus adds in Pulse and the journal.
    'pulsePlus': ['subscriptions_enabled'],
    'journalPlus': ['subscriptions_enabled'],
    // Contacts phase 1: sharing a contact in the chat (the Contacts topic).
    'contactSharing': [ChatFeatureFlags.contactSharing],
  };

  static bool passageVisible(String passageId, Set<String> enabledFlags) =>
      (_passageFlags[passageId] ?? const []).every(enabledFlags.contains);

  /// Every flag any topic or passage depends on (read once by
  /// documentationFlagsProvider).
  static Set<String> get allRequiredFlags => {
    for (final flags in _requiredFlags.values) ...flags,
    for (final flags in _passageFlags.values) ...flags,
  };

  /// IDs of modules related to [moduleId], shown as a "Related" tab in
  /// DocumentationTabView. One level only: a related module's own related
  /// ids are not consulted. Gated topics are dropped by the tab view while
  /// their flags are off.
  static List<String> getRelatedModuleIds(String moduleId) {
    switch (moduleId) {
      case 'games':
        return const [
          'thisOrThat',
          'truthOrDare',
          'thirtySixQuestions',
          'wordHunt',
          'snakesAndLadders',
          'chess',
          'pool',
        ];
      case 'safety':
        return const ['safetyCheck', 'privacyData', 'relationshipLifecycle'];
      case 'chat':
        return const ['hardMoment', 'appreciation', 'streaks', 'privacyData'];
      case 'pulse':
        return const ['safetyCheck', 'privacyData'];
      case 'hardMoment':
        return const ['conflictTranslator', 'safetyCheck'];
      case 'quietStates':
        return const ['appreciation', 'shareAWin'];
      case 'privacyData':
        return const ['relationshipLifecycle', 'safety'];
      case 'conflictTranslator':
        return const ['hardMoment'];
      case 'couplesJournal':
        return const [
          'planning',
          'together',
          'coupleMap',
          'reflectionJournal',
          'relationshipLifecycle',
        ];
      case 'planning':
        return const ['together', 'coupleMap', 'contacts'];
      case 'contacts':
        return const ['planning', 'chat', 'privacyData'];
      // The attachment deep dive (owner 2026-12-17): the quiz guide points
      // to it, and it points to Safety ("help is here").
      case 'attachmentStyleQuiz':
        return const ['attachmentStyles'];
      case 'attachmentStyles':
        return const ['attachmentStyleQuiz', 'safety'];
      default:
        return const [];
    }
  }

  static bool _initialized = false;

  /// Registers every topic, once; later calls do nothing. Lookups call it
  /// too, so a help button opened before any screen set the registry up
  /// still finds its topic and related topics.
  static void initialize() {
    if (_initialized) return;
    _initialized = true;
    for (final module in <DocumentationModule>[
      AboutAttuneDocs(),
      ChatDocs(),
      GamesDocs(),
      TruthOrDareDocs(),
      ThisOrThatDocs(),
      ThirtySixQuestionsDocs(),
      WordHuntDocs(),
      SnakesAndLaddersDocs(),
      ChessDocs(),
      PoolDocs(),
      HealingDocs(),
      ReflectionJournalDocs(),
      PulseDocs(),
      VerdictDocs(),
      ConflictTranslatorDocs(),
      SafetyDocs(),
      AnchorsDocs(),
      DatingModeDocs(),
      OpinionsDocs(),
      CommunityQuestionsDocs(),
      AttachmentStyleQuizDocs(),
      AttachmentStylesDocs(),
      CommunicationStyleQuizDocs(),
      ConflictStyleQuizDocs(),
      LoveLanguageQuizDocs(),
      PrivacyDataDocs(),
      RelationshipLifecycleDocs(),
      SafetyCheckDocs(),
      HardMomentDocs(),
      AppreciationDocs(),
      ShareAWinDocs(),
      StreaksDocs(),
      QuietStatesDocs(),
      CouplesJournalDocs(),
      PlanningDocs(),
      ContactsDocs(),
      TogetherDocs(),
      CoupleMapDocs(),
      HowYouUseAttuneDocs(),
      AboutUsDocs(),
      PlansDocs(),
    ]) {
      registerModule(module);
    }
  }

  /// All modules, sorted by order.
  static List<DocumentationModule> getAllModules() {
    initialize();
    return _idMap.values.toList()..sort((a, b) => a.order.compareTo(b.order));
  }

  /// The modules to list for someone whose enabled flags are [enabledFlags]:
  /// every ungated topic, and each gated one whose flags are all on. Before
  /// sign-in pass an empty set.
  static List<DocumentationModule> visibleModules(Set<String> enabledFlags) {
    return getAllModules()
        .where((m) => requiredFlags(m.id).every(enabledFlags.contains))
        .toList();
  }

  static DocumentationModule? getById(String id) {
    initialize();
    return _idMap[id];
  }

  static void registerModule(DocumentationModule module) {
    _idMap[module.id] = module;
  }
}
