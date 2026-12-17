import 'package:attune/features/quiz/presentation/widgets/quiz_result_reveal.dart';
import 'package:attune/app/routing/journal_intro_gates.dart';
import 'package:attune/features/subscriptions/presentation/plan_screen.dart';
import 'package:attune/features/help/presentation/feedback_screen.dart';
import 'package:attune/features/help/presentation/help_center_screen.dart';
import 'package:attune/core/notifications/presentation/screens/notification_settings_screen.dart';
import 'package:attune/app/app_info/app_info_screen.dart';
import 'package:attune/app/documentations/legal_documentation/widgets/all_legal_documentations_screen.dart';
import 'package:attune/app/documentations/user_manual/data/healing_docs.dart';
import 'package:attune/app/licenses_screen.dart';
import 'package:attune/core/intro/presentation/widgets/feature_intro_flow_gate.dart';
import 'package:attune/app/routing/app_route_observer.dart';
import 'package:attune/app/routing/conversation_extra.dart';
import 'package:attune/app/routing/routing_notifier.dart';
import 'package:attune/features/safety/presentation/outside_perspective_screen.dart';
import 'package:attune/features/appreciation/presentation/appreciation_jar_screen.dart';
import 'package:attune/features/onboarding/presentation/screens/ask2_flow.dart';
import 'package:attune/features/opinions/presentation/screen/muted_authors_screen.dart';
import 'package:attune/app/routing/sign_in_redirect.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/guest_age_gate_screen.dart';
import 'package:attune/features/auth/sign_up/domain/sign_up_draft.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/invite_landing_screen.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/youre_in_screen.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/sign_up_flow.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/under_age_stop_screen.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/start_intro_screen.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/welcome_screen.dart';
import 'package:attune/features/dating/routes/dating_routes.dart';
import 'package:attune/features/games/paint_ball/presentation/screens/paint_ball_battle_screen.dart';
import 'package:attune/features/games/paint_ball/presentation/screens/paint_ball_history_screen.dart';
import 'package:attune/features/games/paint_ball/presentation/screens/paint_ball_knockout_screen.dart';
import 'package:attune/features/games/paint_ball/presentation/screens/paint_ball_lobby_screen.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/platform/shell/games_hub_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_game_screen.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_game_screen.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_game_screen.dart';
import 'package:attune/features/games/constellation/prototype/constellation_prototype_screen.dart';
import 'package:attune/features/games/dots_and_boxes/prototype/dots_boxes_prototype_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_game_screen.dart';
import 'package:attune/features/onboarding/domain/home_state.dart'
    show AppPath, AppTab;
import 'package:attune/features/onboarding/presentation/screens/invite_partner_screen.dart';
import 'package:attune/features/relationships/presentation/screens/join_invite_screen.dart';
import 'package:attune/features/onboarding/presentation/screens/onboarding_gate_v2.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart'
    show
        coupleProfileEnabledProvider,
        flowCouplesV2Provider,
        flowFlagsKnownProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:attune/features/opinions/data/models/opinion_model.dart';
import 'package:attune/features/opinions/presentation/screen/anonymous_profile_screen.dart';
import 'package:attune/features/opinions/presentation/screen/comment_thread_screen.dart';
import 'package:attune/features/opinions/presentation/screen/edit_opinion_screen.dart';
import 'package:attune/features/opinions/presentation/screen/opinion_engagement_screen.dart';
import 'package:attune/features/opinions/presentation/screen/quote_compose_screen.dart';
import 'package:attune/features/opinions/presentation/screen/tag_browse_screen.dart';
import 'package:attune/features/opinions/presentation/screens/opinion_thread_loader.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/screens/chat_channel_loader.dart';
import 'package:attune/features/chat/presentation/screens/chat_import_screen.dart';
import 'package:attune/features/chat/presentation/screens/chat_insights_screen.dart';
import 'package:attune/features/chat/presentation/screens/chat_media_screen.dart';
import 'package:attune/features/chat/presentation/screens/chat_message_search_screen.dart';
import 'package:attune/features/chat/presentation/screens/chat_screen.dart';
import 'package:attune/features/chat/presentation/screens/ephemeral_camera_screen.dart';
import 'package:attune/features/chat/presentation/screens/ephemeral_video_viewer_screen.dart';
import 'package:attune/features/chat/presentation/screens/image_caption_screen.dart';
import 'package:attune/features/chat/presentation/screens/image_viewer_screen.dart';
import 'package:attune/features/chat/presentation/screens/previous_relationships_screen.dart';
import 'package:attune/features/chat/presentation/screens/starred_messages_screen.dart';
import 'package:attune/features/chat/presentation/screens/video_trim_screen.dart';
import 'package:attune/features/chat/presentation/screens/video_viewer_screen.dart';
import 'package:attune/features/healing/presentation/screens/healing_journey_screen.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_entry_screen.dart';
import 'package:attune/features/reflection_journal/presentation/screens/reflection_journal_screen.dart';
import 'package:attune/features/pulse/presentation/screens/checkin_complete_screen.dart';
import 'package:attune/features/pulse/presentation/screens/my_pulse_history_screen.dart';
import 'package:attune/features/pulse/presentation/screens/pulse_tab.dart';
import 'package:attune/features/pulse/presentation/screens/weekly_checkin_screen.dart';
import 'package:attune/features/reminders/presentation/screens/add_edit_reminder_screen.dart';
import 'package:attune/features/timeline/presentation/screens/log_moment_details_screen.dart';
import 'package:attune/features/timeline/presentation/screens/log_moment_type_screen.dart';
import 'package:attune/features/together/presentation/screens/together_screen.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart' show PlanningUnavailableScreen, planningRouteName;
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_todos_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_entry_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_completion_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_history_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_introduction_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_invitation_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_completion_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_question_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_reveal_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_waiting_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_create_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_list_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_history_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_overview_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/session_detail_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/session_history_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/this_or_that_custom_create_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/this_or_that_custom_list_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/this_or_that_session_router_screen.dart';
import 'package:attune/features/games/love_map/presentation/screens/love_map_screen.dart';
import 'package:attune/features/games/session_games/presentation/screens/session_game_flow_scaffold.dart';
import 'package:attune/features/community/presentation/screens/community_feed_screen.dart';
import 'package:attune/features/quiet_states/presentation/hidden_periods_screen.dart';
import 'package:attune/features/quiet_states/presentation/quiet_states_screen.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/domain/models/communication_style_result.dart';
import 'package:attune/features/quiz/domain/models/conflict_style_result.dart';
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/presentation/screens/attachment_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/screens/communication_style_loading_screen.dart';
import 'package:attune/features/quiz/presentation/screens/communication_style_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/screens/communication_style_result_screen.dart';
import 'package:attune/features/quiz/presentation/screens/conflict_style_loading_screen.dart';
import 'package:attune/features/quiz/presentation/screens/conflict_style_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/screens/conflict_style_result_screen.dart';
import 'package:attune/features/quiz/presentation/screens/love_language_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/screens/love_language_result_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/clinical_quiz_gate.dart';
import 'package:attune/features/quiz/presentation/screens/quiz_entry_screen.dart';
import 'package:attune/features/quiz/presentation/screens/quiz_loading_screen.dart';
import 'package:attune/features/quiz/presentation/screens/quiz_result_screen.dart';
import 'package:attune/features/quiz/presentation/screens/partner_quiz_result_screen.dart';
import 'package:attune/features/healing/data/models/healing_journey.dart';
import 'package:attune/features/healing/presentation/screens/healing_stage_screen.dart';
import 'package:attune/features/profile/widgets/profile_screen.dart';
import 'package:attune/core/notifications/presentation/screens/notification_inbox_screen.dart';
import 'package:attune/features/safety/domain/services/quick_exit_service.dart';
import 'package:attune/features/account/presentation/signed_in_devices_screen.dart';
import 'package:attune/features/data_export/presentation/data_export_screen.dart';
import 'package:attune/features/safety/presentation/screens/safety_pin_screen.dart';
import 'package:attune/features/safety/presentation/screens/safety_resources_screen.dart';
import 'package:attune/features/safety/presentation/screens/support_resources_v2_screen.dart'
    show SupportFocus;
import 'package:attune/features/settings/screens/language_screen.dart';
import 'package:attune/features/settings/screens/settings_screen.dart';
import 'package:attune/features/settings/screens/theme_screen.dart';
import 'package:attune/features/settings/presentation/screens/how_you_use_attune_screen.dart';
import 'package:attune/features/settings/presentation/screens/birth_date_settings_screen.dart';
import 'package:attune/features/settings/presentation/screens/app_icon_screen.dart';
import 'package:attune/features/safety/presentation/screens/report_child_concern_screen.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/couple_profile/presentation/about_us_entry.dart'
    show AboutUsRoutePage;
import 'package:attune/home/home_location.dart';
import 'package:attune/home/home_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/features/quiz/presentation/quiz_result_route.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:attune/features/chat/presentation/screens/streak_camera_screen.dart';

class RouteNames {
  static const String intro = '/intro';

  /// The first screen before any account (StartIntroScreen, 2026-11-26).
  static const String start = '/start';
  // Spec 1 W2 (§5.4): the v2 sign-in, all behind flow_signin_v2.
  static const String welcome = '/welcome';
  static const String signUp = '/signup';
  static const String guestAge = '/guest-age';
  static const String invite = '/invite';
  static const String ageStop = '/age-stop';

  /// Spec 1 W3a: R1 until W4b (InvitePartnerScreen).
  static const String invitePartner = '/invite-partner';

  /// "You're in": once, after a new account agrees to the terms (owner
  /// 2026-11-28).
  static const String youreIn = '/youre-in';

  /// Spec 1 W4b: RI-2 (signed in), RI-3 and RI-4 (JoinInviteScreen).
  static const String joinInvite = '/join-invite';
  static const String home = '/home';
  static const String settings = '/settings';
  static const String language = '/language';
  static const String theme = '/theme';
  static const String allLegalDocumentation = '/allLegalDocumentation';
  static const String appInfoScreen = '/appInfoScreen';
  static const String licenses = '/licenses';
  static const String safetyResources = SafetyResourcesScreen.routeName;
  static const String safetyPin = '/settings/safety-pin';

  /// Spec 1 W3c (§3.12).
  static const String howYouUseAttune = '/settings/how-you-use-attune';
  // Subscriptions phase 2: the person's plan.
  static const String planSettings = '/settings/plan';

  /// Spec 1 W6b (§3.15): your age and the one correction.
  static const String birthDateSettings = '/settings/date-of-birth';

  /// Spec 1 W6c (§3.15): Report a concern about a child.
  static const String reportChildConcern = '/settings/report-child-concern';

  /// Spec 1 W5 (§3.8, §5.4): About us; `draft` is this account's draft
  /// before linking (aboutUsLocation builds it).
  static const String aboutUs = '/about-us/:relationshipId';
  static const String signedInDevices = '/settings/signed-in-devices';

  /// Spec 2 W8b (R-80): App icon, for everyone (no lock).
  static const String appIcon = '/settings/app-icon';
  static const String dataExport = DataExportScreen.routeName;
  static const String quietStates = QuietStatesScreen.routeName;
  static const String hiddenPeriods = HiddenPeriodsScreen.routeName;
  static const String appreciationJar = AppreciationJarScreen.routeName;

  static const String splash = '/splash';
  static const String more = '/more';
  static const String login = '/login';
  static const String onboarding = '/onboarding';
  static const String loginOptions = '/loginOptions';
  static const String search = '/search';
  static const String chatScreen = '/chatScreen';
  static const String chatChannel = '/chat-channel';
  static const String previousRelationships = '/previous-relationships';
  static const String starredMessages = '/starred-messages';
  static const String chatMedia = '/chat-media';
  static const String chatMessageSearch = '/chat-message-search';
  static const String imageCaption = '/image-caption';
  static const String videoTrim = '/video-trim';
  static const String ephemeralCamera = '/ephemeral-camera';
  static const String streakCamera = '/streak-camera';
  static const String imageViewer = '/image-viewer';
  static const String videoViewer = '/video-viewer';
  static const String ephemeralVideoViewer = '/ephemeral-video-viewer';
  static const String editScreen = '/editScreen';
  static const String createUsername = '/createUsername';
  static const String verifyEmail = '/verifyEmail';
  static const String forgotPassword = '/forgot-password';
  static const String profileScreen = '/profile';
  static const String locationSearchScreen = '/locationSearchScreen';
  static const String nearYouShopsScreen = '/nearYouShopsScreen';
  static const String topRatedShopsScreen = '/topRatedShopsScreen';
  static const String premiumShopsScreen = '/premiumShopsScreen';
  static const String shopDetailsScreen = '/shopDetailsScreen';
  static const String calendar = '/calendar';
  static const String editBasics = '/editBasics';
  static const String freelancerLocation = '/freelancerLocation';
  static const String setHours = '/setHours';
  static const String manageServices = '/manageServices';
  static const String manageMedia = '/manageMedia';
  static const String previewShop = '/previewShop';
  static const String editShop = '/editShop';
  static const String shopCreation = '/shopCreation';
  static const String manageSocialLinks = '/manageSocialLinks';
  static const String manageAmenities = '/manageAmenities';
  static const String manageDocuments = '/manageDocuments';
  static const String manageAwards = '/manageAwards';
  static const String manageContacts = '/manageContacts';
  static const String draftsScreen = '/draftsScreen';
  static const String appointmentAssignWorkersScreen =
      '/appointmentAssignWorkersScreen';
  static const String shopReviewsScreen = '/shopReviewsScreen';
  static const String allShopWorkersScreen = '/allShopWorkersScreen';
  static const String ownerDashboardScreen = '/ownerDashboardScreen';
  static const String shopScheduleHub = '/shopScheduleHub';
  static const String paymentSettingsScreen = '/paymentSettingsScreen';
  static const String freelancerCreationDashboard =
      '/freelancerCreationDashboard';
  static const String freelancerBasicsScreen = '/freelancerBasicsScreen';
  static const String freelancerToolsScreen = '/freelancerToolsScreen';
  static const String myShopsScreen = '/myShopsScreen';
  static const String freelancerDetailsScreen = '/freelancerDetailsScreen';
  static const String freelancerPreviewScreen = '/freelancerPreviewScreen';
  static const String topRatedFreelancersScreen = '/topRatedFreelancersScreen';
  static const String nearYouFreelancersScreen = '/nearYouFreelancersScreen';
  static const String updatePasswordScreen = '/updatePasswordScreen';
  static const String passwordResetSentScreen = '/passwordResetSentScreen';
  static const String marketplace = '/marketplace';
  static const String productDetail = '/productDetail';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/orderConfirmation';
  static const String customerOrders = '/customerOrders';
  static const String customerOrderDetail = '/customerOrderDetail';
  static const String shopOrders = '/shopOrders';
  static const String shopOrderDetail = '/shopOrderDetail';
  static const String shopProducts = '/shopProducts';
  static const String productForm = '/productForm';
  static const String mutedAuthorsScreen = '/mutedAuthorsScreen';
  static const String ask2Flow = '/ask2/:relationshipId';
  static const String anonymousProfile = '/anonymousProfile';
  static const String commentThread = '/commentThread';
  static const String editOpinion = '/editOpinion';
  static const String quoteCompose = '/quoteCompose';
  static const String opinionEngagement = '/opinionEngagement';
  static const String tagBrowse = '/tagBrowse';
  static const String healingJourney = '/healingJourney';
  static const String reflectionJournal = '/reflectionJournal';
  static const String journalEntry = '/journalEntry';
  static const String pulse = '/pulse';
  // Subscriptions phase 3: Your weeks, the reader's own private Pulse.
  static const String myPulse = '/pulse/mine';
  static const String timeline = '/timeline';
  static const String together = '/together';
  static const String planning = '/planning';
  static const String planningEntry = '/planning/entry';
  // A grouped to-do reminder opens the To-dos list (plan 2026-12-03 Task 11).
  static const String planningTodos = '/planning/todos';
  static const String opinionLoader = '/opinionLoader';
  static const String addEditReminder = '/couples-calendar/add';
  static const String chatInsights = '/chatInsights';
  static const String chatImport = '/chatImport';
  static const String weeklyCheckin = '/weeklyCheckin';
  static const String checkinComplete = '/checkinComplete';
  static const String logMomentType = '/logMomentType';
  static const String quizEntry = '/quizEntry';
  static const String attachmentQuiz = '/attachmentQuiz';
  static const String attachmentQuizLoading = '/attachmentQuizLoading';
  static const String attachmentQuizResult = '/attachmentQuizResult';
  static const String conflictStyleQuiz = '/conflictStyleQuiz';
  static const String conflictStyleLoading = '/conflictStyleLoading';
  static const String conflictStyleResult = '/conflictStyleResult';
  static const String loveLanguageQuiz = '/loveLanguageQuiz';
  static const String loveLanguageResult = '/loveLanguageResult';
  static const String communicationStyleQuiz = '/communicationStyleQuiz';
  static const String communicationStyleLoading = '/communicationStyleLoading';
  static const String communicationStyleResult = '/communicationStyleResult';
  static const String partnerQuizResult = '/partnerQuizResult';
  static const String healingStage = '/healingStage';
  static const String logMomentDetails = '/logMomentDetails';
  static const String thirtySixChapterInvitation =
      '/thirtySixChapterInvitation';
  static const String thirtySixChapterIntroduction =
      '/thirtySixChapterIntroduction';
  static const String thirtySixQuestion = '/thirtySixQuestion';
  static const String thirtySixChapterCompletion =
      '/thirtySixChapterCompletion';
  static const String thirtySixWaiting = '/thirtySixWaiting';
  static const String thirtySixReveal = '/thirtySixReveal';
  static const String thirtySixJourneyCompletion =
      '/thirtySixJourneyCompletion';
  static const String thirtySixChapterHistory = '/thirtySixChapterHistory';
  static const String truthOrDareSessionRouter = '/truthOrDareSessionRouter';
  static const String customTruthOrDareList = '/customTruthOrDareList';
  static const String customTruthOrDareCreate = '/customTruthOrDareCreate';
  static const String truthOrDareHistory = '/truthOrDareHistory';
  static const String thirtySixEntry = '/thirtySixQuestions';
  static const String thirtySixJourneyOverview = '/thirtySixJourneyOverview';
  static const String thirtySixSession = '/thirtySixSession';
  static const String communityFeed = '/communityFeed';
  static const String thisOrThatSessionRouter = '/thisOrThatSessionRouter';
  static const String thisOrThatSessionHistory = '/thisOrThatSessionHistory';
  static const String thisOrThatSessionDetail = '/thisOrThatSessionDetail';
  static const String thisOrThatCustomList = '/thisOrThatCustomList';
  static const String thisOrThatCustomCreate = '/thisOrThatCustomCreate';
  static const String neutralScreen = '/neutralScreen';
  static const String notificationInbox = '/notificationInbox';
  static const String notificationSettings = '/settings/notifications';
  static const String help = HelpCenterScreen.routeName;
  static const String feedback = FeedbackScreen.routeName;
  static const String mirrorGame = '/mirrorGame';
  static const String slidingScaleGame = '/slidingScaleGame';
  static const String scenarioGame = '/scenarioGame';
  static const String loveMap = '/loveMap';
  static const String gamesHub = '/games/hub';
  static const String gameLanding = '/games/play/:gameType';
}

/// GoRouter's `extra` carries exactly one object per route — these small
/// wrapper classes bundle multi-argument screens' params into one object
/// for routes that need more than a single Conversation/String, following
/// the same state.extra pattern every other route below already uses.

class VideoTrimRouteArgs {
  const VideoTrimRouteArgs({
    required this.sourcePath,
    required this.sourceDuration,
  });

  final String sourcePath;
  final Duration sourceDuration;
}

class ImageViewerRouteArgs {
  const ImageViewerRouteArgs({
    required this.images,
    required this.initialIndex,
  });

  final List<Message> images;
  final int initialIndex;
}

class VideoViewerRouteArgs {
  const VideoViewerRouteArgs({
    required this.videos,
    required this.initialIndex,
  });

  final List<Message> videos;
  final int initialIndex;
}

class EphemeralVideoViewerRouteArgs {
  const EphemeralVideoViewerRouteArgs({
    required this.messageId,
    required this.videoUrl,
    required this.conversation,
  });

  final String messageId;
  final String videoUrl;
  final Conversation conversation;
}

/// Lets code with no widget BuildContext of its own (e.g. a push
/// notification tap arriving from the OS, which has no guaranteed
/// context) still navigate. Read via appNavigatorKey.currentContext,
/// which is non-null any time the app has rendered at least one frame.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Polls (short bounded intervals) until GoRouter has actually parked on a
/// real, non-'/_invisible' route rather than still being mid-redirect from
/// createAppRouter's own initialLocation/redirect chain. A route's builder
/// only ever runs after redirect has resolved, so this is safe ground to
/// issue another context.go from.
///
/// A single addPostFrameCallback (one painted frame) is NOT the same
/// guarantee — it does not mean GoRouter's own boot sequence has fully
/// settled, which matters most in the first few frames right after
/// runApp when several .go() calls can be chained in quick succession
/// (main.dart's deep-link handler landing on the onboarding gate, which then
/// immediately issues its own follow-up .go()). Skipping this produced a
/// transient "Page not found" GoException that then self-corrected once
/// the chain finished — jarring even though it wasn't actually broken.
/// Returns null (giving up) after ~3s so a genuinely stuck boot doesn't
/// spin forever.
Future<BuildContext?> waitForRouterSettled() async {
  for (var attempt = 0; attempt < 30; attempt++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final context = appNavigatorKey.currentContext;
    if (context == null || !context.mounted) continue;
    final location =
        GoRouter.of(context).routerDelegate.currentConfiguration.uri.toString();
    if (location.isNotEmpty && location != '/_invisible') {
      return context;
    }
  }
  return null;
}

GoRouter createAppRouter(RoutingNotifier routingNotifier) {
  return GoRouter(
    navigatorKey: appNavigatorKey,
    observers: [appRouteObserver],
    debugLogDiagnostics: kDebugMode,
    initialLocation: '/_invisible',
    refreshListenable: routingNotifier,
    // Spec 1 W2: the first-launch rules and the v2 sign-in rules live in
    // sign_in_redirect.dart (flag off: today's rule, unchanged).
    redirect:
        (context, state) => appRedirect(
          routingNotifier,
          state.matchedLocation,
          entry: state.uri.queryParameters['entry'],
        ),
    routes: [
      GoRoute(
        path: '/_invisible',
        builder: (context, state) => const _InvisibleRoute(),
      ),
      GoRoute(
        path: RouteNames.intro,
        name: 'intro',
        // The old intro is gone (2026-11-26): an old link opens the new one.
        redirect: (context, state) => RouteNames.start,
      ),
      GoRoute(
        path: RouteNames.home,
        name: 'home',
        // Spec 1 W3a (§3.11): /home?tab=chat|me opens Tab 2.
        builder:
            (context, state) => HomeScreen(
              tabRequest:
                  state.uri.queryParameters.containsKey('tab')
                      ? state.uri.query
                      : null,
            ),
      ),
      // Spec 1 W2 (§5.4): the v2 sign-in routes, reached only under
      // flow_signin_v2 (the redirect above sends a stray visit home).
      GoRoute(
        path: RouteNames.start,
        name: 'start',
        builder: (context, state) => const StartIntroScreen(),
      ),
      GoRoute(
        path: RouteNames.welcome,
        name: 'welcome',
        // `back`: the guest tab's own, passed on to sign-up (fix round I-2).
        // A cross-fade from the green intro, not a slide (owner 2026-11-27).
        pageBuilder:
            (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              transitionDuration: WelcomeScreen.transitionDuration,
              reverseTransitionDuration: WelcomeScreen.transitionDuration,
              transitionsBuilder: WelcomeScreen.transition,
              child: WelcomeScreen(
                backTo: state.uri.queryParameters['back'],
                path: AppPath.values.asNameMap()[state.uri.queryParameters['path']],
              ),
            ),
      ),
      GoRoute(
        path: RouteNames.signUp,
        name: 'signUp',
        // Welcome to A1 moves like a step (owner 2026-11-28).
        pageBuilder: (context, state) {
          final query = state.uri.queryParameters;
          final entry = SignUpEntry.fromWire(query['entry']);
          final flow = SignUpFlow(
            entry: entry,
            backTo: query['back'],
            // Owner 2026-11-26: the path Welcome's card chose, for a new
            // account only.
            path:
                entry == SignUpEntry.newAccount
                    ? AppPath.values.asNameMap()[query['path']]
                    : null,
          );
          return CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: SignUpFlow.transitionDuration,
            reverseTransitionDuration: SignUpFlow.transitionDuration,
            transitionsBuilder: SignUpFlow.transition,
            child: flow,
          );
        },
      ),
      GoRoute(
        path: RouteNames.guestAge,
        name: 'guestAge',
        builder: (context, state) => const GuestAgeGateScreen(),
      ),
      GoRoute(
        path: RouteNames.invite,
        name: 'invite',
        // A fresh key per invite link (main.dart), so a link that lands on
        // RI-2 shows RI-1.
        builder:
            (context, state) =>
                InviteLandingScreen(key: ValueKey<Object?>(state.extra)),
      ),
      GoRoute(
        path: RouteNames.ageStop,
        name: 'ageStop',
        // Never animated (§2.2): no route transition either.
        pageBuilder:
            (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: UnderAgeStopScreen(
                serverRefused: state.uri.queryParameters['from'] == 'server',
                accountHeld: state.uri.queryParameters['from'] == 'account',
              ),
            ),
      ),
      // The old phone login is gone (2026-11-26): an old link to /login
      // opens the intro, whose "I already have an account" signs in.
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        redirect: (context, state) => RouteNames.start,
      ),
      GoRoute(
        path: RouteNames.onboarding,
        name: 'onboarding',
        // The v2 gate, whatever the flags say (entry gates fix 4). The old
        // debug preview (`extra: true`) is gone with the legacy flow.
        builder:
            (context, state) => OnboardingEntry(
              // W4b: RI-3's hold refusal (an extra, never from a link).
              held: state.extra is OnboardingHeld,
            ),
      ),
      // "You're in" (owner 2026-11-28): after a new account's terms, on to
      // where it was going. Signed in only.
      GoRoute(
        path: RouteNames.youreIn,
        redirect:
            (context, state) =>
                routingNotifier.isSignedIn ? null : RouteNames.start,
        pageBuilder:
            (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              transitionDuration: SignUpFlow.transitionDuration,
              reverseTransitionDuration: SignUpFlow.transitionDuration,
              transitionsBuilder: SignUpFlow.transition,
              // Checked, never taken from the link as it is (checklist 2.1).
              child: YoureInScreen(
                next: YoureInScreen.safeNext(state.uri.queryParameters['next']),
                path: AppPath.fromWire(state.uri.queryParameters['path']),
                name: YoureInScreen.safeName(state.extra),
              ),
            ),
      ),
      // Spec 1 W3a (§3.8 R1, §3.12): the invite screen from Me or Settings;
      // `switch=1` makes creating the invite the switch to Relationship,
      // `paused=1` says the Dating pause was already confirmed.
      GoRoute(
        path: RouteNames.invitePartner,
        name: 'invitePartner',
        // B3 review #8: for a signed-in account only.
        redirect:
            (context, state) =>
                routingNotifier.isSignedIn ? null : RouteNames.login,
        builder:
            (context, state) => InvitePartnerScreen(
              switchPath: state.uri.queryParameters['switch'] == '1',
              pauseConfirmed: state.uri.queryParameters['paused'] == '1',
              onDone:
                  () => GoRouter.of(context).go(homeLocation(tab: AppTab.chat)),
            ),
      ),
      // Spec 1 W4b (§3.8 RI-3, D9): the one place a stored invite is
      // accepted, after an explicit "Join {name}"; signed-in only.
      // Final review #6: RI-3 is flow_couples_v2's; with it off (or
      // unreadable) a typed or deep /join-invite goes home, never RI-3.
      GoRoute(
        path: RouteNames.joinInvite,
        name: 'joinInvite',
        redirect: (context, state) {
          if (!routingNotifier.isSignedIn) return RouteNames.login;
          return _couplesV2(context) ? null : RouteNames.home;
        },
        builder:
            (context, state) => JoinInviteScreen(
              onDone: () => GoRouter.of(context).go(RouteNames.home),
              onJoined:
                  () => GoRouter.of(context).go(homeLocation(tab: AppTab.chat)),
              onChooseAnotherWay:
                  (firstChoice) => GoRouter.of(context).go(
                    firstChoice
                        ? RouteNames.onboarding
                        : RouteNames.howYouUseAttune,
                  ),
              onNeedsAccount:
                  () => GoRouter.of(context).go(RouteNames.onboarding),
              // The acceptor's own hold: the gate's H1 path.
              onHeld:
                  () => GoRouter.of(context).go(
                    RouteNames.onboarding,
                    extra: OnboardingGateV2.heldExtra,
                  ),
            ),
      ),
      GoRoute(
        path: RouteNames.profileScreen,
        name: 'profile',
        builder: (context, state) {
          final currentUserId = routeExtra<String>(state) ?? _currentUserId();
          return ProfileScreen(
            currentUserId: currentUserId,
            profileUserId: currentUserId,
          );
        },
      ),
      GoRoute(
        path: RouteNames.anonymousProfile,
        name: 'anonymousProfile',
        builder: (context, state) {
          final authorHandle = routeExtra<String>(state);
          if (authorHandle == null) {
            return const Scaffold(
              body: Center(child: Text('Profile unavailable.')),
            );
          }
          return AnonymousProfileScreen(authorHandle: authorHandle);
        },
      ),
      GoRoute(
        path: RouteNames.commentThread,
        name: 'commentThread',
        builder: (context, state) {
          final opinion = routeExtra<OpinionModel>(state);
          if (opinion == null) {
            return const Scaffold(
              body: Center(child: Text('Opinion unavailable.')),
            );
          }
          return CommentThreadScreen(opinionId: opinion.id, opinion: opinion);
        },
      ),
      GoRoute(
        path: RouteNames.editOpinion,
        name: 'editOpinion',
        builder: (context, state) {
          final opinion = routeExtra<OpinionModel>(state);
          if (opinion == null) {
            return const Scaffold(
              body: Center(child: Text('Opinion unavailable.')),
            );
          }
          return EditOpinionScreen(opinion: opinion);
        },
      ),
      GoRoute(
        path: RouteNames.quoteCompose,
        name: 'quoteCompose',
        builder: (context, state) {
          final opinion = routeExtra<OpinionModel>(state);
          if (opinion == null) {
            return const Scaffold(
              body: Center(child: Text('Opinion unavailable.')),
            );
          }
          return QuoteComposeScreen(quotedOpinion: opinion);
        },
      ),
      GoRoute(
        path: RouteNames.opinionEngagement,
        name: 'opinionEngagement',
        builder: (context, state) {
          // Record rather than a bare id: the screen needs to open on
          // whichever count was tapped, so the tab index travels with it.
          final args = routeExtra<({String opinionId, int initialTab})>(state);
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Opinion unavailable.')),
            );
          }
          return OpinionEngagementScreen(
            opinionId: args.opinionId,
            initialTab: args.initialTab,
          );
        },
      ),
      GoRoute(
        path: RouteNames.tagBrowse,
        name: 'tagBrowse',
        builder: (context, state) {
          final tagSlug = routeExtra<String>(state);
          if (tagSlug == null) {
            return const Scaffold(body: Center(child: Text('Tag missing.')));
          }
          return TagBrowseScreen(tagSlug: tagSlug);
        },
      ),
      GoRoute(
        path: RouteNames.healingJourney,
        name: 'healingJourney',
        builder:
            (context, state) => FeatureIntroFlowGate(
              module: HealingDocs(),
              briefParagraph:
                  'Healing Mode is private and self-paced. It\'s not therapy, it '
                  'doesn\'t diagnose you or your relationship, and your former '
                  'partner is never told you\'re using it.',
              launchLabel: 'Enter Healing Mode',
              buildFeature: () => const HealingJourneyScreen(),
            ),
      ),
      GoRoute(
        path: RouteNames.reflectionJournal,
        name: 'reflectionJournal',
        // Its intro first, once (owner 2026-12-16).
        builder:
            (context, state) => personalJournalIntroGate(
              buildFeature: () => const ReflectionJournalScreen(),
            ),
      ),
      GoRoute(
        path: RouteNames.journalEntry,
        name: 'journalEntry',
        builder: (context, state) {
          final args = state.extra! as JournalEntryArgs;
          return JournalEntryScreen(entryId: args.entryId, isNew: args.isNew, prompt: args.prompt);
        },
      ),
      GoRoute(
        path: RouteNames.pulse,
        name: 'pulse',
        // Chat details (owner 2026-12-09); extra picks the tab it opens on.
        builder:
            (context, state) => PulseTab(
              initialTab:
                  routeExtra<ChatDetailsTab>(state) ?? ChatDetailsTab.settings,
            ),
      ),
      GoRoute(
        path: RouteNames.myPulse,
        name: 'myPulse',
        builder: (context, state) => const MyPulseHistoryScreen(),
      ),
      GoRoute(
        path: RouteNames.timeline,
        name: 'timeline',
        // An alias for old links and notifications (Together plan 1b R7).
        builder: (context, state) => const TogetherScreen(),
      ),
      GoRoute(
        path: RouteNames.together,
        name: 'together',
        builder: (context, state) => const TogetherScreen(),
      ),
      GoRoute(
        path: RouteNames.planning,
        name: 'planning',
        builder: (context, state) {
          final relationshipId = routeExtra<String>(state);
          if (relationshipId == null) {
            return const PlanningUnavailableScreen();
          }
          // The couples journal's intro first, once (owner 2026-12-16).
          return couplesJournalIntroGate(
            buildFeature:
                () => PlanningHomeScreen(
                  relationshipId: relationshipId,
                  // The distance widget's link asks for Map (widget spec §6.5).
                  initialTab: planningTabFromQuery(state.uri.queryParameters['tab']),
                ),
          );
        },
      ),
      GoRoute(
        // A Planning push (poll, countdown) opens its plan. Named like the
        // in-app Planning routes so an ended relationship closes it too.
        path: RouteNames.planningEntry,
        name: planningRouteName,
        builder: (context, state) {
          final target = routeExtra<({String relationshipId, String entryId})>(state);
          if (target == null) {
            return const PlanningUnavailableScreen();
          }
          return PlanningEntryScreen(
            relationshipId: target.relationshipId,
            entryId: target.entryId,
            // A to-do reminder opens the plan at its item (?item=).
            highlightItemId: state.uri.queryParameters['item'],
            // A reminder push offers "Remind me again" (?reminder=1).
            offerSnooze: state.uri.queryParameters['reminder'] == '1',
          );
        },
      ),
      GoRoute(
        // A to-do reminder for several things opens the To-dos list (plan
        // 2026-12-03 Task 11). extra: the relationship id.
        path: RouteNames.planningTodos,
        name: 'planning_todos',
        builder: (context, state) {
          final relationshipId = routeExtra<String>(state);
          if (relationshipId == null) {
            return const PlanningUnavailableScreen();
          }
          return PlanningTodosScreen(relationshipId: relationshipId);
        },
      ),
      GoRoute(
        path: RouteNames.opinionLoader,
        name: 'opinionLoader',
        builder: (context, state) {
          final opinionId = routeExtra<String>(state);
          if (opinionId == null) {
            return const Scaffold(
              body: Center(child: Text('Opinion unavailable.')),
            );
          }
          return OpinionThreadLoader(opinionId: opinionId);
        },
      ),
      GoRoute(
        path: RouteNames.addEditReminder,
        name: 'addEditReminder',
        builder: (context, state) => const AddEditReminderScreen(),
      ),
      GoRoute(
        path: RouteNames.chatInsights,
        name: 'chatInsights',
        builder: (context, state) {
          final args =
              routeExtra<({String relationshipId, String partnerName})>(state);
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Insights unavailable.')),
            );
          }
          return ChatInsightsScreen(
            relationshipId: args.relationshipId,
            partnerName: args.partnerName,
          );
        },
      ),
      GoRoute(
        path: RouteNames.chatImport,
        name: 'chatImport',
        builder: (context, state) {
          final conversation = conversationFromRouteExtra(state.extra);
          if (conversation == null) {
            return const Scaffold(
              body: Center(child: Text('Conversation unavailable.')),
            );
          }
          return ChatImportScreen(conversation: conversation);
        },
      ),
      GoRoute(
        path: RouteNames.weeklyCheckin,
        name: 'weeklyCheckin',
        builder: (context, state) => const WeeklyCheckinScreen(),
      ),
      GoRoute(
        path: RouteNames.checkinComplete,
        name: 'checkinComplete',
        builder: (context, state) => const CheckinCompleteScreen(),
      ),
      GoRoute(
        path: RouteNames.logMomentType,
        name: 'logMomentType',
        builder:
            (context, state) =>
                LogMomentTypeScreen(initialDate: routeExtra<DateTime>(state)),
      ),
      GoRoute(
        path: RouteNames.quizEntry,
        name: 'quizEntry',
        builder: (context, state) {
          final quizType = routeExtra<String>(state) ?? 'attachment';
          return QuizEntryScreen(quizType: quizType);
        },
      ),
      GoRoute(
        path: RouteNames.attachmentQuiz,
        name: 'attachmentQuiz',
        builder: (context, state) {
          final quizType = routeExtra<String>(state) ?? 'attachment';
          return AttachmentQuizScreen(quizType: quizType);
        },
      ),
      GoRoute(
        path: RouteNames.attachmentQuizLoading,
        name: 'attachmentQuizLoading',
        builder: (context, state) {
          final args =
              state.extra
                  as ({
                    Map<int, int?> answers,
                    String quizType,
                    Function(AttachmentResult) onComplete,
                  })?;
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Quiz unavailable.')),
            );
          }
          return QuizLoadingScreen(
            answers: args.answers,
            quizType: args.quizType,
            onComplete: args.onComplete,
          );
        },
      ),
      GoRoute(
        path: RouteNames.attachmentQuizResult,
        name: 'attachmentQuizResult',
        // Just after its quiz: fades in over the analysing screen
        // (owner 2026-12-17).
        pageBuilder: (context, state) => quizResultPage(
          key: state.pageKey,
          name: state.name,
          reveal: state.uri.queryParameters['reveal'] == '1',
          child: Builder(
            builder: (context) {
                final args =
                    routeExtra<({AttachmentResult result, String quizType})>(state);
                if (args == null) {
                  return Scaffold(
                    body: Center(
                      child: Text(AppLocalizations.of(context)!.app_resultUnavailable),
                    ),
                  );
                }
                return QuizResultScreen(
                  result: args.result,
                  quizType: args.quizType,
                  reveal: quizRevealOf(state),
                );
            },
          ),
        ),
      ),
      GoRoute(
        path: RouteNames.conflictStyleQuiz,
        name: 'conflictStyleQuiz',
        // Spec 5 (R5-6): behind clinical sign-off.
        builder:
            (context, state) =>
                const ClinicalQuizGate(child: ConflictStyleQuizScreen()),
      ),
      GoRoute(
        path: RouteNames.conflictStyleLoading,
        name: 'conflictStyleLoading',
        builder: (context, state) {
          final args =
              state.extra
                  as ({
                    ConflictStyleResult result,
                    Map<int, int?> answers,
                    Function(ConflictStyleResult) onComplete,
                  })?;
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Quiz unavailable.')),
            );
          }
          return ClinicalQuizGate(
            child: ConflictStyleLoadingScreen(
              result: args.result,
              answers: args.answers,
              onComplete: args.onComplete,
            ),
          );
        },
      ),
      GoRoute(
        path: RouteNames.conflictStyleResult,
        name: 'conflictStyleResult',
        // Just after its quiz: fades in over the analysing screen
        // (owner 2026-12-17).
        pageBuilder: (context, state) => quizResultPage(
          key: state.pageKey,
          name: state.name,
          reveal: state.uri.queryParameters['reveal'] == '1',
          child: Builder(
            builder: (context) {
                final result = routeExtra<ConflictStyleResult>(state);
                if (result == null) {
                  return Scaffold(
                    body: Center(
                      child: Text(AppLocalizations.of(context)!.app_resultUnavailable),
                    ),
                  );
                }
                return ClinicalQuizGate(
                  child: ConflictStyleResultScreen(
                    result: result,
                    reveal: quizRevealOf(state),
                  ),
                );
            },
          ),
        ),
      ),
      GoRoute(
        path: RouteNames.loveLanguageQuiz,
        name: 'loveLanguageQuiz',
        // Spec 5 (R5-5): the editor, from the current answers when changing.
        builder:
            (context, state) => LoveLanguageQuizScreen(
              initial: routeExtra<LoveLanguageResult>(state),
            ),
      ),
      GoRoute(
        path: RouteNames.loveLanguageResult,
        name: 'loveLanguageResult',
        // Just after its quiz: fades in over the analysing screen
        // (owner 2026-12-17).
        pageBuilder: (context, state) => quizResultPage(
          key: state.pageKey,
          name: state.name,
          reveal: state.uri.queryParameters['reveal'] == '1',
          child: Builder(
            builder: (context) {
                final result = routeExtra<LoveLanguageResult>(state);
                if (result == null) {
                  return Scaffold(
                    body: Center(
                      child: Text(AppLocalizations.of(context)!.app_resultUnavailable),
                    ),
                  );
                }
                return LoveLanguageResultScreen(
                  result: result,
                  reveal: quizRevealOf(state),
                );
            },
          ),
        ),
      ),
      GoRoute(
        path: RouteNames.communicationStyleQuiz,
        name: 'communicationStyleQuiz',
        // Spec 5 (R5-6): behind clinical sign-off.
        builder:
            (context, state) =>
                const ClinicalQuizGate(child: CommunicationStyleQuizScreen()),
      ),
      GoRoute(
        path: RouteNames.communicationStyleLoading,
        name: 'communicationStyleLoading',
        builder: (context, state) {
          final args =
              state.extra
                  as ({
                    CommunicationStyleResult result,
                    Map<int, int?> answers,
                    Function(CommunicationStyleResult) onComplete,
                  })?;
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Quiz unavailable.')),
            );
          }
          return ClinicalQuizGate(
            child: CommunicationStyleLoadingScreen(
              result: args.result,
              answers: args.answers,
              onComplete: args.onComplete,
            ),
          );
        },
      ),
      GoRoute(
        path: RouteNames.communicationStyleResult,
        name: 'communicationStyleResult',
        // Just after its quiz: fades in over the analysing screen
        // (owner 2026-12-17).
        pageBuilder: (context, state) => quizResultPage(
          key: state.pageKey,
          name: state.name,
          reveal: state.uri.queryParameters['reveal'] == '1',
          child: Builder(
            builder: (context) {
                final result = routeExtra<CommunicationStyleResult>(state);
                if (result == null) {
                  return Scaffold(
                    body: Center(
                      child: Text(AppLocalizations.of(context)!.app_resultUnavailable),
                    ),
                  );
                }
                return ClinicalQuizGate(
                  child: CommunicationStyleResultScreen(
                    result: result,
                    reveal: quizRevealOf(state),
                  ),
                );
            },
          ),
        ),
      ),
      GoRoute(
        path: RouteNames.partnerQuizResult,
        name: 'partnerQuizResult',
        builder: (context, state) {
          final args = routeExtra<({String quizType, String partnerId})>(state);
          if (args == null) {
            return Scaffold(
              body: Center(
                child: Text(AppLocalizations.of(context)!.app_resultUnavailable),
              ),
            );
          }
          return PartnerQuizResultScreen(
            quizType: args.quizType,
            partnerId: args.partnerId,
          );
        },
      ),
      GoRoute(
        path: RouteNames.healingStage,
        name: 'healingStage',
        builder: (context, state) {
          final args = routeExtra<({HealingJourney journey, int stage})>(state);
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Journey unavailable.')),
            );
          }
          return HealingStageScreen(journey: args.journey, stage: args.stage);
        },
      ),
      // Spec 2 W3a (§3.14): the Dating routes, behind the Dating lock.
      ...datingRoutes(signedIn: () => routingNotifier.isSignedIn),
      GoRoute(
        path: RouteNames.logMomentDetails,
        name: 'logMomentDetails',
        builder: (context, state) {
          final args =
              state.extra
                  as ({
                    String eventType,
                    String? editEventId,
                    Map<String, dynamic>? initialData,
                  })?;
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Moment unavailable.')),
            );
          }
          return LogMomentDetailsScreen(
            eventType: args.eventType,
            editEventId: args.editEventId,
            initialData: args.initialData,
          );
        },
      ),
      GoRoute(
        path: RouteNames.thirtySixChapterInvitation,
        name: 'thirtySixChapterInvitation',
        builder: (context, state) {
          final args =
              state.extra
                  as ({String sessionId, int chapter, bool isInitiator})?;
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Chapter unavailable.')),
            );
          }
          return ThirtySixChapterInvitationScreen(
            sessionId: args.sessionId,
            chapter: args.chapter,
            isInitiator: args.isInitiator,
          );
        },
      ),
      GoRoute(
        path: RouteNames.thirtySixChapterIntroduction,
        name: 'thirtySixChapterIntroduction',
        builder: (context, state) {
          final args = routeExtra<({String sessionId, int chapter})>(state);
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Chapter unavailable.')),
            );
          }
          return ThirtySixChapterIntroductionScreen(
            sessionId: args.sessionId,
            chapter: args.chapter,
          );
        },
      ),
      GoRoute(
        path: RouteNames.thirtySixQuestion,
        name: 'thirtySixQuestion',
        builder: (context, state) {
          final args = routeExtra<({String sessionId, int chapter})>(state);
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Chapter unavailable.')),
            );
          }
          return ThirtySixQuestionScreen(
            sessionId: args.sessionId,
            chapter: args.chapter,
          );
        },
      ),
      GoRoute(
        path: RouteNames.thirtySixChapterCompletion,
        name: 'thirtySixChapterCompletion',
        builder: (context, state) {
          final args = routeExtra<({String sessionId, int chapter})>(state);
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Chapter unavailable.')),
            );
          }
          return ThirtySixChapterCompletionScreen(
            sessionId: args.sessionId,
            chapter: args.chapter,
          );
        },
      ),
      GoRoute(
        path: RouteNames.thirtySixWaiting,
        name: 'thirtySixWaiting',
        builder: (context, state) {
          final args =
              state.extra
                  as ({
                    String sessionId,
                    String roundId,
                    int roundNumber,
                    int totalRounds,
                    int chapter,
                    String questionText,
                    String answerText,
                  })?;
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Round unavailable.')),
            );
          }
          return ThirtySixWaitingScreen(
            sessionId: args.sessionId,
            roundId: args.roundId,
            roundNumber: args.roundNumber,
            totalRounds: args.totalRounds,
            chapter: args.chapter,
            questionText: args.questionText,
            answerText: args.answerText,
          );
        },
      ),
      GoRoute(
        path: RouteNames.thirtySixReveal,
        name: 'thirtySixReveal',
        builder: (context, state) {
          final args =
              state.extra
                  as ({
                    String sessionId,
                    String roundId,
                    int roundNumber,
                    int totalRounds,
                    int chapter,
                    String questionText,
                    String userAnswer,
                  })?;
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Round unavailable.')),
            );
          }
          return ThirtySixRevealScreen(
            sessionId: args.sessionId,
            roundId: args.roundId,
            roundNumber: args.roundNumber,
            totalRounds: args.totalRounds,
            chapter: args.chapter,
            questionText: args.questionText,
            userAnswer: args.userAnswer,
          );
        },
      ),
      GoRoute(
        path: RouteNames.thirtySixJourneyCompletion,
        name: 'thirtySixJourneyCompletion',
        builder: (context, state) {
          final sessionId = routeExtra<String>(state);
          if (sessionId == null) {
            return const Scaffold(
              body: Center(child: Text('Journey unavailable.')),
            );
          }
          return ThirtySixJourneyCompletionScreen(sessionId: sessionId);
        },
      ),
      GoRoute(
        path: RouteNames.thirtySixChapterHistory,
        name: 'thirtySixChapterHistory',
        builder: (context, state) {
          final args = routeExtra<({String sessionId, int chapter})>(state);
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Chapter unavailable.')),
            );
          }
          return ThirtySixChapterHistoryScreen(
            sessionId: args.sessionId,
            chapter: args.chapter,
          );
        },
      ),
      GoRoute(
        path: RouteNames.truthOrDareSessionRouter,
        name: 'truthOrDareSessionRouter',
        builder: (context, state) {
          final sessionId = routeExtra<String>(state);
          if (sessionId == null) {
            return const Scaffold(
              body: Center(child: Text('Session unavailable.')),
            );
          }
          return TruthOrDareSessionRouterScreen(sessionId: sessionId);
        },
      ),
      GoRoute(
        path: RouteNames.customTruthOrDareList,
        name: 'customTruthOrDareList',
        builder: (context, state) => const CustomTruthOrDareListScreen(),
      ),
      GoRoute(
        path: RouteNames.customTruthOrDareCreate,
        name: 'customTruthOrDareCreate',
        builder: (context, state) => const CustomTruthOrDareCreateScreen(),
      ),
      GoRoute(
        path: RouteNames.truthOrDareHistory,
        name: 'truthOrDareHistory',
        builder: (context, state) => const TruthOrDareHistoryScreen(),
      ),
      GoRoute(
        // The old way into 36 Questions, kept for a stale link: the screen
        // replaces itself with the game's landing page and creates nothing.
        path: RouteNames.thirtySixEntry,
        name: 'thirtySixQuestions',
        builder: (context, state) => const ThirtySixEntryScreen(),
      ),
      GoRoute(
        path: RouteNames.thirtySixJourneyOverview,
        name: 'thirtySixJourneyOverview',
        builder: (context, state) {
          final journeyId = routeExtra<String>(state);
          if (journeyId == null) {
            return const Scaffold(
              body: Center(child: Text('Journey unavailable.')),
            );
          }
          return ThirtySixJourneyOverviewScreen(journeyId: journeyId);
        },
      ),
      GoRoute(
        path: RouteNames.thirtySixSession,
        name: 'thirtySixSession',
        builder: (context, state) {
          final sessionId = routeExtra<String>(state);
          if (sessionId == null) {
            return const Scaffold(
              body: Center(child: Text('Chapter unavailable.')),
            );
          }
          return ThirtySixSessionRouterScreen(sessionId: sessionId);
        },
      ),
      GoRoute(
        path: RouteNames.communityFeed,
        name: 'communityFeed',
        // ?type= opens the feed already narrowed to one game's questions,
        // so a game linking here lands on its own rather than everything.
        builder:
            (context, state) => CommunityFeedScreen(
              initialTypeFilter: state.uri.queryParameters['type'],
            ),
      ),
      GoRoute(
        path: RouteNames.thisOrThatSessionRouter,
        name: 'thisOrThatSessionRouter',
        builder: (context, state) {
          final sessionId = routeExtra<String>(state);
          if (sessionId == null) {
            return const Scaffold(
              body: Center(child: Text('Session unavailable.')),
            );
          }
          return ThisOrThatSessionRouterScreen(sessionId: sessionId);
        },
      ),
      GoRoute(
        path: RouteNames.mirrorGame,
        name: 'mirrorGame',
        builder:
            (context, state) =>
                const SessionGameFlowScaffold(gameType: 'mirror'),
      ),
      GoRoute(
        path: RouteNames.slidingScaleGame,
        name: 'slidingScaleGame',
        builder:
            (context, state) =>
                const SessionGameFlowScaffold(gameType: 'sliding_scale'),
      ),
      GoRoute(
        path: RouteNames.scenarioGame,
        name: 'scenarioGame',
        builder:
            (context, state) =>
                const SessionGameFlowScaffold(gameType: 'scenario'),
      ),
      GoRoute(
        path: RouteNames.loveMap,
        name: 'loveMap',
        builder: (context, state) => const LoveMapScreen(),
      ),
      GoRoute(
        path: RouteNames.thisOrThatSessionHistory,
        name: 'thisOrThatSessionHistory',
        builder: (context, state) => const SessionHistoryScreen(),
      ),
      GoRoute(
        path: RouteNames.thisOrThatSessionDetail,
        name: 'thisOrThatSessionDetail',
        builder: (context, state) {
          final sessionId = routeExtra<String>(state);
          if (sessionId == null) {
            return const Scaffold(
              body: Center(child: Text('Session unavailable.')),
            );
          }
          return SessionDetailScreen(sessionId: sessionId);
        },
      ),
      GoRoute(
        path: RouteNames.thisOrThatCustomList,
        name: 'thisOrThatCustomList',
        builder: (context, state) => const ThisOrThatCustomListScreen(),
      ),
      GoRoute(
        path: RouteNames.thisOrThatCustomCreate,
        name: 'thisOrThatCustomCreate',
        builder: (context, state) => const ThisOrThatCustomCreateScreen(),
      ),
      GoRoute(
        path: RouteNames.neutralScreen,
        name: 'neutralScreen',
        builder: (context, state) => const NeutralScreen(),
      ),
      GoRoute(
        path: RouteNames.help,
        name: 'help',
        builder: (context, state) => const HelpCenterScreen(),
      ),
      GoRoute(
        path: RouteNames.feedback,
        name: 'feedback',
        builder: (context, state) => const FeedbackScreen(),
      ),
      GoRoute(
        path: RouteNames.notificationSettings,
        name: 'notificationSettings',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.notificationInbox,
        name: 'notificationInbox',
        builder: (context, state) => const NotificationInboxScreen(),
      ),
      GoRoute(
        path: RouteNames.chatScreen,
        name: 'chatScreen',
        builder: (context, state) {
          final conversation = conversationFromRouteExtra(state.extra);
          if (conversation == null) {
            return const Scaffold(
              body: Center(child: Text('Conversation unavailable.')),
            );
          }
          return ChatScreen(
            conversation: conversation,
            initialJumpToMessageId: state.uri.queryParameters['jumpTo'],
            initialDraft: state.uri.queryParameters['draft'],
          );
        },
      ),
      GoRoute(
        path: RouteNames.chatChannel,
        name: 'chatChannel',
        builder: (context, state) {
          final relationshipId =
              state.uri.queryParameters['relationshipId'] ?? '';
          return ChatChannelLoader(relationshipId: relationshipId);
        },
      ),
      GoRoute(
        path: RouteNames.previousRelationships,
        name: 'previousRelationships',
        builder: (context, state) => const PreviousRelationshipsScreen(),
      ),
      GoRoute(
        path: RouteNames.starredMessages,
        name: 'starredMessages',
        builder: (context, state) {
          final conversation = conversationFromRouteExtra(state.extra);
          if (conversation == null) {
            return const Scaffold(
              body: Center(child: Text('Conversation unavailable.')),
            );
          }
          return StarredMessagesScreen(conversation: conversation);
        },
      ),
      GoRoute(
        path: RouteNames.chatMedia,
        name: 'chatMedia',
        builder: (context, state) {
          final conversation = conversationFromRouteExtra(state.extra);
          if (conversation == null) {
            return const Scaffold(
              body: Center(child: Text('Conversation unavailable.')),
            );
          }
          return ChatMediaScreen(conversation: conversation);
        },
      ),
      GoRoute(
        path: RouteNames.chatMessageSearch,
        name: 'chatMessageSearch',
        builder: (context, state) {
          final conversation = conversationFromRouteExtra(state.extra);
          if (conversation == null) {
            return const Scaffold(
              body: Center(child: Text('Conversation unavailable.')),
            );
          }
          return ChatMessageSearchScreen(conversation: conversation);
        },
      ),
      GoRoute(
        path: RouteNames.imageCaption,
        name: 'imageCaption',
        builder: (context, state) {
          final imagePath = routeExtra<String>(state);
          if (imagePath == null) {
            return const Scaffold(
              body: Center(child: Text('Image unavailable.')),
            );
          }
          return ImageCaptionScreen(imagePath: imagePath);
        },
      ),
      GoRoute(
        path: RouteNames.videoTrim,
        name: 'videoTrim',
        builder: (context, state) {
          final args = routeExtra<VideoTrimRouteArgs>(state);
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Video unavailable.')),
            );
          }
          return VideoTrimScreen(
            sourcePath: args.sourcePath,
            sourceDuration: args.sourceDuration,
          );
        },
      ),
      GoRoute(
        path: RouteNames.ephemeralCamera,
        name: 'ephemeralCamera',
        builder: (context, state) {
          final conversation = conversationFromRouteExtra(state.extra);
          if (conversation == null) {
            return const Scaffold(
              body: Center(child: Text('Conversation unavailable.')),
            );
          }
          return EphemeralCameraScreen(conversation: conversation);
        },
      ),
      GoRoute(
        path: RouteNames.streakCamera,
        name: 'streakCamera',
        builder: (context, state) {
          final conversation = conversationFromRouteExtra(state.extra);
          if (conversation == null) {
            return const Scaffold(
              body: Center(child: Text('Conversation unavailable.')),
            );
          }
          return StreakCameraScreen(conversation: conversation);
        },
      ),
      GoRoute(
        path: RouteNames.imageViewer,
        name: 'imageViewer',
        builder: (context, state) {
          final args = routeExtra<ImageViewerRouteArgs>(state);
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Images unavailable.')),
            );
          }
          return ImageViewerScreen(
            images: args.images,
            initialIndex: args.initialIndex,
          );
        },
      ),
      GoRoute(
        path: RouteNames.videoViewer,
        name: 'videoViewer',
        builder: (context, state) {
          final args = routeExtra<VideoViewerRouteArgs>(state);
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Videos unavailable.')),
            );
          }
          return VideoViewerScreen(
            videos: args.videos,
            initialIndex: args.initialIndex,
          );
        },
      ),
      GoRoute(
        path: RouteNames.ephemeralVideoViewer,
        name: 'ephemeralVideoViewer',
        builder: (context, state) {
          final args = routeExtra<EphemeralVideoViewerRouteArgs>(state);
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Video unavailable.')),
            );
          }
          return EphemeralVideoViewerScreen(
            messageId: args.messageId,
            videoUrl: args.videoUrl,
            conversation: args.conversation,
          );
        },
      ),
      GoRoute(
        path: RouteNames.settings,
        name: 'settings',
        builder: (context, state) {
          final currentUserId = routeExtra<String>(state) ?? _currentUserId();
          return SettingsScreen(currentUserId: currentUserId);
        },
      ),
      GoRoute(
        path: RouteNames.language,
        name: 'language',
        pageBuilder:
            (context, state) =>
                MaterialPage(key: state.pageKey, child: const LanguageScreen()),
      ),

      GoRoute(
        path: RouteNames.theme,
        name: 'theme',
        pageBuilder:
            (context, state) =>
                MaterialPage(key: state.pageKey, child: const ThemeScreen()),
      ),
      GoRoute(
        path: RouteNames.licenses,
        name: 'licenses',
        builder: (context, state) => const LicensesScreen(),
      ),
      GoRoute(
        path: RouteNames.safetyResources,
        name: 'safetyResources',
        // Spec 1 W7a: `?focus=grief|youth` narrows the v2 screen.
        builder:
            (context, state) => SafetyResourcesScreen(
              focus: SupportFocus.parse(state.uri.queryParameters['focus']),
            ),
      ),
      GoRoute(
        path: RouteNames.safetyPin,
        name: 'safetyPin',
        builder: (context, state) => const SafetyPinScreen(),
      ),
      GoRoute(
        path: RouteNames.howYouUseAttune,
        name: 'howYouUseAttune',
        // ?dating=0: from Me inside an ending window (ruling M-4).
        builder:
            (context, state) => HowYouUseAttuneScreen(
              offerDating: state.uri.queryParameters['dating'] != '0',
            ),
      ),
      // Subscriptions phase 2: shown from Settings only while subscriptions are on.
      GoRoute(
        path: RouteNames.planSettings,
        name: 'planSettings',
        builder: (context, state) => const PlanScreen(),
      ),
      // Spec 1 W6b (§3.15): signed-in only.
      GoRoute(
        path: RouteNames.birthDateSettings,
        name: 'birthDateSettings',
        redirect:
            (context, state) =>
                routingNotifier.isSignedIn ? null : RouteNames.login,
        builder: (context, state) => const BirthDateSettingsScreen(),
      ),
      // Spec 1 W6c (§3.15): signed-in only (the report needs the account).
      GoRoute(
        path: RouteNames.reportChildConcern,
        name: 'reportChildConcern',
        redirect:
            (context, state) =>
                routingNotifier.isSignedIn ? null : RouteNames.login,
        builder: (context, state) => const ReportChildConcernScreen(),
      ),
      // Spec 1 W5 (§3.8): About us, signed in and couple_profile on; with
      // it off (or unreadable) a typed or deep /about-us goes home. While
      // the signed-in flags aren't known yet, the page waits for them
      // (unknown is not off) and decides then.
      GoRoute(
        path: RouteNames.aboutUs,
        name: 'aboutUs',
        redirect: (context, state) {
          if (!routingNotifier.isSignedIn) return RouteNames.login;
          return _coupleProfile(context) ? null : RouteNames.home;
        },
        builder: (context, state) {
          final id = state.pathParameters['relationshipId'];
          final extra = state.extra;
          return AboutUsRoutePage(
            onUnavailable: () => GoRouter.of(context).go(RouteNames.home),
            target:
                id == null || id == 'draft'
                    ? const AboutUsTarget.draft()
                    : AboutUsTarget.shared(id),
            partnerName: extra is String ? extra : null,
            onClose: () {
              final router = GoRouter.of(context);
              if (router.canPop()) {
                router.pop();
              } else {
                router.go(RouteNames.home);
              }
            },
          );
        },
      ),
      GoRoute(
        path: RouteNames.signedInDevices,
        name: 'signedInDevices',
        builder: (context, state) => const SignedInDevicesScreen(),
      ),
      // Spec 2 W8b (R-80): App icon, for everyone; the phone's own setting.
      GoRoute(
        path: RouteNames.appIcon,
        name: 'appIcon',
        builder: (context, state) => const AppIconScreen(),
      ),
      GoRoute(
        path: RouteNames.dataExport,
        name: 'dataExport',
        builder: (context, state) => const DataExportScreen(),
      ),
      GoRoute(
        path: OutsidePerspectiveScreen.routeName,
        name: 'outsidePerspective',
        // Spec 8 (B10): closed while its flag is off (settings audit).
        redirect: (context, state) => outsidePerspectiveRedirect(context),
        builder: (context, state) => const OutsidePerspectiveScreen(),
      ),
      GoRoute(
        path: RouteNames.quietStates,
        name: 'quietStates',
        builder: (context, state) => const QuietStatesScreen(),
      ),
      GoRoute(
        path: RouteNames.hiddenPeriods,
        name: 'hiddenPeriods',
        builder: (context, state) => const HiddenPeriodsScreen(),
      ),
      GoRoute(
        path: RouteNames.appreciationJar,
        name: 'appreciationJar',
        builder: (context, state) => const AppreciationJarScreen(),
      ),
      GoRoute(
        path: RouteNames.allLegalDocumentation,
        name: 'allLegalDocumentation',
        builder: (context, state) => const AllLegalDocumentationsScreen(),
      ),
      GoRoute(
        path: RouteNames.appInfoScreen,
        name: 'appInfoScreen',
        builder: (context, state) => const AppInfoScreen(),
      ),

      GoRoute(
        path: RouteNames.mutedAuthorsScreen,
        name: 'mutedAuthorsScreen',
        builder: (context, state) => const MutedAuthorsScreen(),
      ),
      GoRoute(
        path: '/games/paint-ball/lobby/:relationshipId',
        name: 'paintBallLobby',
        builder: (context, state) {
          final relationshipId = state.pathParameters['relationshipId']!;
          return PaintBallLobbyScreen(relationshipId: relationshipId);
        },
      ),
      GoRoute(
        path: '/games/paint-ball/battle/:sessionId',
        name: 'paintBallBattle',
        builder: (context, state) {
          final sessionId = state.pathParameters['sessionId']!;
          return PaintBallBattleScreen(sessionId: sessionId);
        },
      ),
      GoRoute(
        path: '/games/paint-ball/history/:relationshipId',
        name: 'paintBallHistory',
        builder: (context, state) {
          final relationshipId = state.pathParameters['relationshipId']!;
          return PaintBallHistoryScreen(relationshipId: relationshipId);
        },
      ),
      GoRoute(
        path: '/games/paint-ball/knockout/:sessionId',
        name: 'paintBallKnockout',
        builder: (context, state) {
          final sessionId = state.pathParameters['sessionId']!;
          return PaintBallKnockoutScreen(sessionId: sessionId);
        },
      ),
      // One Snakes and Ladders route: the game's session route. A chat card,
      // the hub and the landing page open it with ?session=. Opened with none,
      // it shows the couple's open game or puts the landing page in its place;
      // it never starts a game.
      GoRoute(
        path: '/games/snakes/:relationshipId',
        name: 'snakesGame',
        builder: (context, state) {
          final relationshipId = state.pathParameters['relationshipId']!;
          return SnakesGameScreen(
            relationshipId: relationshipId,
            // The session to show. Absent: the screen looks for the couple's open
            // game, and never starts one.
            sessionId: state.uri.queryParameters['session'],
          );
        },
      ),
      // One chess route, as with Snakes and Ladders: the game's session
      // route, opened with ?session=. With none it shows the open game or the
      // landing page, and never starts one.
      GoRoute(
        path: '/games/chess/:relationshipId',
        name: 'chessGame',
        builder: (context, state) {
          final relationshipId = state.pathParameters['relationshipId']!;
          return ChessGameScreen(
            relationshipId: relationshipId,
            sessionId: state.uri.queryParameters['session'],
          );
        },
      ),
      // One pool route, as with chess: the game's session route, opened with
      // ?session=. With none it shows the open game or the landing page, and
      // never starts one.
      GoRoute(
        path: '/games/pool/:relationshipId',
        name: 'poolGame',
        builder: (context, state) {
          final relationshipId = state.pathParameters['relationshipId']!;
          return PoolGameScreen(
            relationshipId: relationshipId,
            sessionId: state.uri.queryParameters['session'],
          );
        },
      ),
      // PROTOTYPE ROUTE. CONSTELLATION_GAME_SPEC.md §4.4c: the scene
      // graph turned out to be mechanical, so this exists to test the two
      // things a spec cannot -- whether a game with no stakes is worth
      // opening, and whether the finished picture reads as something two
      // people made. Not in the games sheet.
      GoRoute(
        path: '/games/constellation/prototype',
        name: 'constellationPrototype',
        builder: (context, state) => const ConstellationPrototypeScreen(),
      ),
      // PROTOTYPE ROUTE, not a shipped game. DOTS_AND_BOXES_SPEC.md §15
      // recommends against building the real thing; this pass-and-play
      // build exists to answer whether one partner wins every time.
      // Reachable only by typing the path -- deliberately not in the
      // games sheet, so it cannot be found by accident.
      GoRoute(
        path: '/games/dots-and-boxes/prototype',
        name: 'dotsBoxesPrototype',
        builder: (context, state) => const DotsBoxesPrototypeScreen(),
      ),
      // One Word Hunt route, as with Snakes and Ladders: the game's session
      // route, opened with ?session=. With none it shows the open hunt or the
      // landing page, and never starts one.
      GoRoute(
        path: '/games/word-hunt/:relationshipId',
        name: 'wordHuntGame',
        builder: (context, state) {
          final relationshipId = state.pathParameters['relationshipId']!;
          return WordHuntGameScreen(
            relationshipId: relationshipId,
            sessionId: state.uri.queryParameters['session'],
          );
        },
      ),
      GoRoute(
        path: RouteNames.gamesHub,
        name: 'gamesHub',
        builder: (context, state) => const GamesHubScreen(),
      ),
      GoRoute(
        path: RouteNames.gameLanding,
        name: 'gameLanding',
        builder: (context, state) => GameLandingPage(
          gameType: state.pathParameters['gameType'] ?? '',
        ),
      ),
      GoRoute(
        path: RouteNames.ask2Flow,
        builder: (context, state) {
          final relationshipId = state.pathParameters['relationshipId']!;
          return Ask2Flow(relationshipId: relationshipId);
        },
      ),
    ],
  );
}

/// Spec 1 W5: couple_profile, effective (an unreadable container is off);
/// true while the signed-in flags aren't known yet, so AboutUsRoutePage
/// waits for them instead of a never-cached phone going home for good.
bool _coupleProfile(BuildContext context) {
  try {
    final container = ProviderScope.containerOf(context, listen: false);
    return !container.read(flowFlagsKnownProvider) ||
        container.read(coupleProfileEnabledProvider);
  } catch (_) {
    return false;
  }
}

/// Spec 8 (B10; plan review P1, M10): the outside perspective carries
/// clinician placeholders, so a typed or deep link stays closed (back to
/// Settings) while private_safety_check is off, unread, or can't be read,
/// as the Settings row does.
@visibleForTesting
String? outsidePerspectiveRedirect(BuildContext context) {
  try {
    final on = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(outsidePerspectiveEnabledProvider);
    return on ? null : RouteNames.settings;
  } catch (_) {
    return RouteNames.settings;
  }
}

/// flow_couples_v2, effective, from the app's providers; off when they
/// can't be read (final review #6).
bool _couplesV2(BuildContext context) {
  try {
    return ProviderScope.containerOf(
      context,
      listen: false,
    ).read(flowCouplesV2Provider);
  } catch (_) {
    return false;
  }
}

String _currentUserId() {
  try {
    return Supabase.instance.client.auth.currentUser?.id ?? '';
  } catch (_) {
    return '';
  }
}

class _InvisibleRoute extends StatelessWidget {
  const _InvisibleRoute();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SizedBox.shrink());
  }
}
