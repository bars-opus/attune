// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Nano Embryo';

  @override
  String get appDescription => 'Your innovative app';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonLogin => 'Login';

  @override
  String get commonLogout => 'Logout';

  @override
  String get commonDone => 'Done';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonAccept => 'Accept';

  @override
  String get commonReject => 'Reject';

  @override
  String get introGetStarted => 'Get Started';

  @override
  String get actionsBlock => 'Block user';

  @override
  String get actionsReport => 'Report user';

  @override
  String get actionsSend => 'Send to chat';

  @override
  String get actionsShare => 'Share';

  @override
  String get actionsCopy => 'Copy link';

  @override
  String get appInfoVersion => 'Version';

  @override
  String get appInfoSupportEmail => 'Support email';

  @override
  String get appInfoAbout => 'Love, dating and you, in one calm place.';

  @override
  String get appInfoVersionCopied => 'Version copied';

  @override
  String get appInfoCopyVersionHint => 'Copies it, for a message to support';

  @override
  String get appInfoWhy => 'Why Attune';

  @override
  String get appInfoWhySubtitle => 'What we are building, and why';

  @override
  String get appInfoWebsite => 'Website';

  @override
  String get appInfoLicences => 'Open-source licences';

  @override
  String get appInfoLicencesSubtitle => 'The software Attune is built with';

  @override
  String introTitle(String appName) {
    return 'Welcome to $appName';
  }

  @override
  String get introFeature1Title => 'See Your Progress';

  @override
  String get introFeature1Description => 'Track your development milestones with detailed analytics and insights';

  @override
  String get introFeature2Title => 'Explore Templates';

  @override
  String get introFeature2Description => 'Discover pre-built components and screens for rapid development';

  @override
  String get introFeature3Title => 'Get Started Quickly';

  @override
  String get introFeature3Description => 'Jumpstart your project with zero-config setup and best practices';

  @override
  String get appleSignIn => 'Sign in with Apple';

  @override
  String get googleSignIn => 'Sign in with Google';

  @override
  String get appleRegister => 'Continue with Apple';

  @override
  String get googleRegister => 'Continue with Google';

  @override
  String get emailAndPassword => 'Enter email and password';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get legalConsentPart1 => 'Kindly read the ';

  @override
  String get legalConsentPart2 => 'terms and conditions';

  @override
  String legalConsentPart3(String appName) {
    return ' and other legal documents that govern your use of $appName.';
  }

  @override
  String get emailTitle => 'Email';

  @override
  String get passwordTitle => 'Password';

  @override
  String get loginEmailLabel => 'Email address';

  @override
  String get loginEmailHint => 'Enter your email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordHint => 'Enter your password';

  @override
  String get loginForgotPasswordPart1 => 'Have you forgotten your password? ';

  @override
  String get loginForgotPasswordPart2 => 'Tap here';

  @override
  String get loginForgotPasswordPart3 => ' to reset your password?';

  @override
  String get commonConfirmPasswordLabel => 'Confirm Password';

  @override
  String get commonConfirmPasswordHint => 'Please confirm your password';

  @override
  String get commonPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get commonPasswordConfirmRequired => 'Please confirm your password';

  @override
  String commonFieldIsValid(String field) {
    return '$field is valid';
  }

  @override
  String get commonPleaseWait => 'Please wait for the current operation to complete';

  @override
  String get commonUnexpectedError => 'An unexpected error occurred. Please try again.';

  @override
  String get commonSomethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get commonEnterEmailAndRetry => 'Please enter your email address and try again';

  @override
  String get commonLearnMore => 'Learn more';

  @override
  String get authSignUpVerificationSent => 'Verification email sent! Please check your inbox.';

  @override
  String authSignUpFailed(String error) {
    return 'Sign-up failed: $error';
  }

  @override
  String get authForgotPasswordTitle => 'Forgot your password?';

  @override
  String get authForgotPasswordSubtitle => 'Enter your email and we\'ll send you a link to reset your password.';

  @override
  String get authSendResetLink => 'Send reset link';

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get authUsernameScreenTitle => 'Choose your username';

  @override
  String get authUsernameScreenSubtitle => 'This is how others will see you. You can change it later.';

  @override
  String get authUsernameLabel => 'Username';

  @override
  String get authUsernameHint => 'Enter a username';

  @override
  String authUsernameMinLength(int min) {
    return 'Username must be at least $min characters';
  }

  @override
  String authUsernameMaxLength(int max) {
    return 'Username must be at most $max characters';
  }

  @override
  String get authUsernameFormatError => 'Only letters, numbers, and underscores are allowed';

  @override
  String get authUsernameTaken => 'This username is already taken';

  @override
  String get authUsernameCheckError => 'Unable to check username availability. Please try again.';

  @override
  String get authUsernameSaveError => 'Could not save your username. Please try again.';

  @override
  String get authUsernameSavedSuccess => 'Username saved successfully!';

  @override
  String get authUpdatePasswordTitle => 'Create new password';

  @override
  String get authUpdatePasswordButton => 'Update password';

  @override
  String get authUpdatePasswordSuccess => 'Password updated successfully. Please sign in again.';

  @override
  String get authPasswordResetSentTitle => 'Check your email';

  @override
  String get authPasswordResetSentBody => 'We sent a password reset link to';

  @override
  String get authPasswordResetSentNote => 'Tap the link in the email to set a new password. The link expires in 1 hour.';

  @override
  String get authGuestHello => 'Hello!';

  @override
  String authGuestOverview(String appName) {
    return 'You\'re browsing $appName as a guest. Sign in with your phone number to start your shared space with your partner — it takes a few seconds.';
  }

  @override
  String authIntroTitle(String appName) {
    return 'Welcome to\n$appName';
  }

  @override
  String get authIntroSubtitle => 'Welcome to the platform we built for you. Enjoy and have fun — the best is waiting.';

  @override
  String get authReadLegalities => 'Read legalities';

  @override
  String get authPasswordRequired => 'Please enter your password';

  @override
  String get authCreatingAccount => 'Creating account...';

  @override
  String get authAccountCreatedSuccess => 'Account created successfully!';

  @override
  String get authCheckEmailToConfirm => 'Please check your email to confirm your account';

  @override
  String get authSigningInWithGoogle => 'Signing in with Google...';

  @override
  String authGoogleSignInFailed(String error) {
    return 'Google sign-in failed: $error';
  }

  @override
  String get authAuthenticatingWithApple => 'Authenticating with Apple...';

  @override
  String authAppleSignInFailed(String error) {
    return 'Apple sign-in failed: $error';
  }

  @override
  String get authSendingResetEmail => 'Sending reset email...';

  @override
  String get authResetEmailSent => 'Reset email sent. Check your inbox.';

  @override
  String authPasswordResetFailed(String error) {
    return 'Password reset failed: $error';
  }

  @override
  String get authVerifyEmailTitle => 'Check your email';

  @override
  String get authVerifyEmailSubtitle => 'We sent a confirmation link to';

  @override
  String get authVerifyEmailNote => 'Tap the link in the email to verify your account and continue.';

  @override
  String get authConfirmationResent => 'Confirmation email resent. Check your inbox.';

  @override
  String get authResendFailed => 'Failed to resend email. Please try again.';

  @override
  String get authResendEmailButton => 'Resend confirmation email';

  @override
  String authResendEmailCooldown(int seconds) {
    return 'Resend email (${seconds}s)';
  }

  @override
  String get currencySelectorPlaceholder => 'Select currency';

  @override
  String get currencySelectorNoSelected => 'No currency selected';

  @override
  String get currencySelectorTitle => 'Select Currency';

  @override
  String get currencySelectorSearchHint => 'Search by currency, code, or flag...';

  @override
  String get currencySelectorNoResults => 'No currencies found';

  @override
  String get discoverScreenTitle => 'Discover';

  @override
  String get discoverSearchHint => 'Search...';

  @override
  String get discoverAllShopsRegion => 'All shops in your region';

  @override
  String get discoverAllFreelancers => 'All freelancers near you';

  @override
  String get discoverMarketplaceTitle => 'Marketplace';

  @override
  String get discoverMarketplaceSubtitle => 'Shop beauty products with cash on delivery';

  @override
  String get discoverBrowseProducts => 'Browse products';

  @override
  String get discoverMyOrders => 'My orders';

  @override
  String get discoverCartTooltip => 'Cart';

  @override
  String get homeScheduleTabLabel => 'Schedule';

  @override
  String get homeDashboardTabLabel => 'Dashboard';

  @override
  String get homeMapTabLabel => 'Map';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationEmailInvalid => 'Please enter a valid email address';

  @override
  String validationPasswordLength(int minLength) {
    return 'Password must be at least $minLength characters';
  }

  @override
  String get validationPasswordUppercase => 'Password must include at least one uppercase letter';

  @override
  String get loggingInIndicatorText => 'Logging in...';

  @override
  String get loginSuccessful => 'Login successful!\nWelcome back';

  @override
  String get errorLoginFailed => 'Login failed. Please check your credentials';

  @override
  String get errorNetwork => 'Network error. Please check your connection';

  @override
  String get homeTitle => 'Home';

  @override
  String get profileTitle => 'Profile';

  @override
  String get chatTitle => 'Chat';

  @override
  String get editProfileNameFieldTitle => 'Name';

  @override
  String get editProfileNameFieldLabel => 'Full name';

  @override
  String get editProfileUserFieldNameTitle => 'Username';

  @override
  String get editProfileUsernameFieldLabel => '@username';

  @override
  String get editProfileBioFieldTitle => 'Bio';

  @override
  String get editProfileBioFieldLabel => 'Tell us about yourself';

  @override
  String get editProfileScreenTitle => 'Edit profile';

  @override
  String get editProfileSettingTitle => 'Account Settings';

  @override
  String get editProfileSettingSubtitle => 'Manage your account';

  @override
  String get editProfileScreenEditShopTitle => 'Edit Shop';

  @override
  String get editProfileScreenEditShopSubtitle => 'Change your shop information';

  @override
  String get languageScreenSubtitle => 'Choose your preferred language for the app interface.\nThis will not affect your device settings.';

  @override
  String get languageScreeUseDeviceLang => 'Use Device Language.';

  @override
  String get languageScreeUseDeviceLangNote => 'This will reset to match your device system language.';

  @override
  String get settingsScreenTitle => 'Settings';

  @override
  String get accountSectionTitle => 'Account';

  @override
  String get profileItemTitle => 'Profile';

  @override
  String get profileItemSubtitle => 'Manage your personal data';

  @override
  String get locationItemTitle => 'Change Location';

  @override
  String get locationItemSubtitle => 'Change your current city';

  @override
  String get saveItemTitle => 'Saved Contents';

  @override
  String get saveItemSubtitle => 'Contents you have saved';

  @override
  String get notificationsItemTitle => 'Notifications';

  @override
  String get notificationsItemSubtitle => 'Chat, to-dos and goal nudges';

  @override
  String get mutedItemTitle => 'Muted Accounts';

  @override
  String get mutedItemSubtitle => 'Anonymous Opinions accounts you\'ve muted';

  @override
  String get qrCodeItemTitle => 'Share QR Code';

  @override
  String get qrCodeItemSubtitle => 'Share your account QR code';

  @override
  String get shareProfileItemTitle => 'Share Profile';

  @override
  String get shareProfileItemSubtitle => 'Share your profile with friends';

  @override
  String get appSettingsSectionTitle => 'App Settings';

  @override
  String get appSettingsSectionSubtitle => 'Customize your experience';

  @override
  String get themeItemTitle => 'Theme';

  @override
  String get themeItemSubtitle => 'Light, Dark, or System';

  @override
  String get languageItemTitle => 'Language';

  @override
  String get languageItemSubtitle => 'Change app language';

  @override
  String get biometricItemTitle => 'Biometric Login';

  @override
  String get biometricItemSubtitle => 'Use Face ID or Touch ID';

  @override
  String get supportSectionTitle => 'Support';

  @override
  String get guideItemTitle => 'User Guide';

  @override
  String get guideItemSubtitle => 'Documentation and tutorials';

  @override
  String get helpItemTitle => 'Help';

  @override
  String get helpItemSubtitle => 'Answers, and how to reach us';

  @override
  String get feedbackItemTitle => 'Send Feedback';

  @override
  String get feedbackItemSubtitle => 'Share your thoughts';

  @override
  String get rateItemTitle => 'Rate the App';

  @override
  String get rateItemSubtitle => 'Leave a review';

  @override
  String appInfoItemTitle(String appName) {
    return 'About $appName';
  }

  @override
  String get appInfoItemSubtitle => 'Version, links and licences';

  @override
  String get legalSectionTitle => 'Legal';

  @override
  String get termsItemTitle => 'Terms, Privacy & Policies';

  @override
  String get termsItemSubtitle => 'Read our terms';

  @override
  String get licensesItemTitle => 'Open Source Licenses';

  @override
  String get licensesItemSubtitle => 'Third-party libraries and licenses';

  @override
  String get accountActionsSectionTitle => 'Account Actions';

  @override
  String get deactivateItemTitle => 'Deactivate';

  @override
  String get deactivateItemSubtitle => 'Deactivate out of your account';

  @override
  String get deleteItemTitle => 'Delete Account';

  @override
  String get deleteItemSubtitle => 'Permanently remove your account';

  @override
  String get logoutItemTitle => 'Log Out';

  @override
  String get logoutItemSubtitle => 'Sign out of your account';

  @override
  String get logoutFailed => 'Couldn\'t sign you out. Check your connection and try again.';

  @override
  String get loadingDefaultMessage => 'Loading...';

  @override
  String get emptyStateNoDataTitle => 'Nothing here yet';

  @override
  String get emptyStateNoDataSubtitle => 'When there\'s something to show, it\'ll appear here.';

  @override
  String get emptyStateNoResultsTitle => 'No matches';

  @override
  String get emptyStateNoResultsSubtitle => 'Try a different word or filter.';

  @override
  String get emptyStateNoInternetTitle => 'You\'re offline';

  @override
  String get emptyStateNoInternetSubtitle => 'Check your connection and try again.';

  @override
  String get emptyStateNoMessagesTitle => 'No messages yet';

  @override
  String get emptyStateNoMessagesSubtitle => 'Say hello to start your conversation.';

  @override
  String get emptyStateRefresh => 'Refresh';

  @override
  String get emptyStateClearFilters => 'Clear filters';

  @override
  String get emptyStateRetry => 'Try again';

  @override
  String get emptyStateStartChat => 'Say hello';

  @override
  String get errorNetworkTitle => 'Connection Error';

  @override
  String get errorNetworkSubtitle => 'Unable to connect to the server. Check your internet connection.';

  @override
  String get errorServerTitle => 'Server Error';

  @override
  String get errorServerSubtitle => 'Something went wrong on our end. Please try again later.';

  @override
  String get errorClientTitle => 'Request Error';

  @override
  String get errorClientSubtitle => 'There was a problem with your request. Please check and try again.';

  @override
  String get errorParsingTitle => 'Data Error';

  @override
  String errorParsingSubtitle(String dataType) {
    return 'Unable to process the $dataType. This might be a temporary issue.';
  }

  @override
  String get errorPermissionTitle => 'Access Denied';

  @override
  String errorPermissionSubtitle(String dataType) {
    return 'You don\'t have permission to access this $dataType.';
  }

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String errorGenericSubtitle(String dataType) {
    return 'An unexpected error occurred while loading $dataType. Please try again.';
  }

  @override
  String get errorRetry => 'Try again';

  @override
  String get errorCheckSettings => 'Check settings';

  @override
  String get errorReport => 'Report issue';

  @override
  String get errorGoBack => 'Go back';

  @override
  String get errorRefresh => 'Refresh';

  @override
  String get errorRequestAccess => 'Request access';

  @override
  String get errorContactSupport => 'Contact support';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String privacyPolicyContent(String appName) {
    return 'This Privacy Policy explains how Bars Opus, Ltd. (\"we\", \"us\", \"our\") collects, uses, and protects your information when you use $appName.\n\nWe collect information you provide directly, such as when you create an account, complete your profile, or contact support. We automatically collect certain information about your device and how you use $appName. We use cookies and similar tracking technologies to track activity and hold certain information.\n\nWe use the information we collect to provide, maintain, and improve $appName. We may share your information with third-party service providers who perform services on our behalf. We may disclose your information if required by law or to protect our rights and safety.\n\nYou have the right to access, correct, or delete your personal information. We implement appropriate technical and organizational measures to protect your information. We may update this Privacy Policy from time to time. We will notify you of any changes.';
  }

  @override
  String privacyPolicyFooter(String appName, DateTime currentDate) {
    final intl.DateFormat currentDateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String currentDateString = currentDateDateFormat.format(currentDate);

    return '$appName Privacy Policy - Last updated: $currentDateString';
  }

  @override
  String get termsTitle => 'Terms of Service';

  @override
  String get childSafetyTitle => 'Child Safety Standards';

  @override
  String termsContent(String appName, String supportEmail) {
    return 'These Terms of Service (\"Terms\") govern your access to and use of $appName. By accessing or using $appName, you agree to be bound by these Terms.\n\nYou must be at least 13 years old to use $appName. You are responsible for safeguarding your account credentials and for all activities under your account. You may not use $appName for any illegal or unauthorized purpose.\n\nWe reserve the right to modify, suspend, or discontinue $appName at any time. All content included in $appName is the property of Bars Opus, Ltd. or its licensors.\n\nWe may terminate or suspend your access to $appName immediately if you violate these Terms. These Terms shall be governed by and construed in accordance with the laws of England and Wales.\n\nFor any questions about these Terms, please contact us at $supportEmail.';
  }

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get dashboardSubtitle => 'Manage your shop activities efficiently';

  @override
  String get dashboardSectionTitle => 'Dashboard';

  @override
  String get dashboardSectionSubtitle => 'Overview of your shop\'s performance and key metrics';

  @override
  String get dashboardPayoutTitle => 'Request Payout';

  @override
  String get dashboardPayoutContent => 'Shop owners can request weekly payouts. Navigate to the Earnings section, review your balance, and submit a payout request. Funds typically process within 3-5 business days.';

  @override
  String get dashboardAnalyticsTitle => 'Analytics Dashboard';

  @override
  String get dashboardAnalyticsContent => 'Track your shop\'s performance with real-time analytics. Monitor sales trends, customer engagement, and inventory levels through interactive charts and reports.';

  @override
  String get dashboardScreenshotTitle => 'Dashboard Overview';

  @override
  String get dashboardScreenshotContent => 'The main dashboard provides a comprehensive view of your shop\'s key metrics, recent activities, and quick access to essential features.';

  @override
  String get categoryFeatures => 'Features';

  @override
  String get categoryDashboard => 'Dashboard';

  @override
  String get faqDashboard1Question => 'When can I request a payout?';

  @override
  String get faqDashboard1Answer => 'You can request your payout once a week, every Saturday. The weekly cutoff is Friday at 11:59 PM. Payouts are processed within 3-5 business days.';

  @override
  String get faqDashboard2Question => 'Where do I request my payout?';

  @override
  String get faqDashboard2Answer => 'Navigate to your dashboard and click on the \'Earnings\' section. From there, you\'ll see your current balance and a \'Request Payout\' button. Follow the prompts to complete your request.';

  @override
  String get profileScreenCantChatWithYourself => 'You can\'t chat with yourself';

  @override
  String get profileScreenStartingConversation => 'Starting conversation...';

  @override
  String get profileScreenNoActiveSession => 'No active session — please log in again.';

  @override
  String get profileScreenSignInToChatMessage => 'You have to sign in to send a message';

  @override
  String get profileScreenFollowFeatureComingSoon => 'Follow feature coming soon';

  @override
  String get profileScreenEnterBioPlaceholder => 'Enter a bio so people can know you';

  @override
  String get profileScreenNoBioYet => 'No bio yet';

  @override
  String get profileScreenErrorLoadingProfileBody => 'Unable to load profile. Check your internet and try again.';

  @override
  String get profileScreenLoadingNotifications => 'Loading...';

  @override
  String get profileHeaderBookingsStatLabel => 'Bookings';

  @override
  String get profileHeaderOrdersStatLabel => 'Orders';

  @override
  String get profileHeaderEditProfileButton => 'Edit profile';

  @override
  String get profileHeaderMessageButton => 'Message';

  @override
  String get editableProfileAvatarTakePhoto => 'Take a photo';

  @override
  String get editableProfileAvatarChooseGallery => 'Choose from gallery';

  @override
  String get editProfileScreenAccountTypeLabel => 'Account Type';

  @override
  String get editProfileScreenAccountTypeSubtitle => 'Select how you want to use this app. This determines what features are available to you.';

  @override
  String get editProfileScreenUpdatingAccountType => 'Updating account type...';

  @override
  String get editProfileScreenPleaseLogIn => 'Please log in';

  @override
  String get editProfileScreenNameLabel => 'Name';

  @override
  String get editProfileScreenNameHint => 'Enter your name';

  @override
  String get editProfileScreenUsernameLabel => 'Username';

  @override
  String get editProfileScreenUsernameHint => 'Enter username';

  @override
  String get editProfileScreenBioLabel => 'Bio';

  @override
  String get editProfileScreenBioHint => 'Tell something about yourself';

  @override
  String get editProfileScreenEditWorkProfileTitle => 'Edit work profile';

  @override
  String get profileTabsAppointments => 'Appointments';

  @override
  String get profileTabsBuys => 'Buys';

  @override
  String get profileTabsSaves => 'Saves';

  @override
  String get searchScreenSearchHint => 'Search shops, professionals, products...';

  @override
  String get searchScreenNoResultsFound => 'No results found';

  @override
  String searchScreenNoResultsCategory(String category) {
    return 'No $category found';
  }

  @override
  String searchScreenSearchedFor(String query) {
    return 'Searched for: \"$query\"';
  }

  @override
  String get searchScreenSomethingWentWrong => 'Something went wrong';

  @override
  String get searchAppBarSearchHint => 'Search...';

  @override
  String get searchSuggestionsHint => 'Search for shops, professionals for home service, or hair products to buy';

  @override
  String get searchSuggestionsRecentSearches => 'Recent Searches';

  @override
  String get searchSuggestionsClearAll => 'Clear All';

  @override
  String get searchEmptyStateNoResults => 'No results found';

  @override
  String searchEmptyStateCouldNotFind(String query) {
    return 'We couldn\'t find anything for \"$query\"';
  }

  @override
  String get searchEmptyStateTryThese => 'Try these instead:';

  @override
  String get searchResultsShopsHeader => 'Shops';

  @override
  String get searchResultsSeeAll => 'See all';

  @override
  String searchResultsTitle(String category) {
    return '$category Results';
  }

  @override
  String searchResultsSearchingFor(String query) {
    return 'Searching for \"$query\"';
  }

  @override
  String get searchResultsTryDifferent => 'Try different keywords or remove filters';

  @override
  String get searchResultsSomethingWentWrong => 'Something went wrong';

  @override
  String nearYouShopsTitle(int km) {
    return 'Near You\nwithin ${km}km';
  }

  @override
  String nearYouShopsBody(int km) {
    return 'Shops located within $km km of your current location, shown from closest to farthest. Simply set your location once, and we\'ll show you what\'s nearby—whether you\'re at home, work, or exploring a new neighborhood. Handy for last‑minute bookings or when you prefer to walk.';
  }

  @override
  String get nearYouShopsEmptyNoFilter => 'No shops found nearby';

  @override
  String nearYouShopsEmptyWithFilter(String luxury) {
    return 'No $luxury shops found nearby';
  }

  @override
  String nearYouShopsEmptySubtitle(String location) {
    return 'Shops in $location would be shown here once they become available';
  }

  @override
  String get premiumShopsScreenTitle => 'Premium Shops';

  @override
  String get premiumShopsEmpty => 'No premium shops found';

  @override
  String get premiumShopsHorizontalTitle => 'Premium shops\nfor premium looks';

  @override
  String get premiumShopsHorizontalBody => 'Handpicked high‑end salons and spas offering luxury experiences. These shops are classified as Luxury or Ultra‑Luxury based on their services, pricing, and customer reviews. Perfect when you\'re looking for that extra touch of elegance.';

  @override
  String get premiumShopsHorizontalEmptyNoFilter => 'No premium shops available';

  @override
  String premiumShopsHorizontalEmptyWithFilter(String luxury) {
    return 'No $luxury premium shops available';
  }

  @override
  String get premiumShopsHorizontalEmptySubtitle => 'Shops would be shown here once they become available';

  @override
  String get topRatedShopsHorizontalTitle => 'Top Rated';

  @override
  String topRatedShopsHorizontalTitleWithLocation(String location) {
    return 'Top Rated \nin $location';
  }

  @override
  String get topRatedShopsHorizontalBody => 'Shops with the highest customer ratings (4.5+ stars) and a solid number of reviews. These are the favorites among our community—consistently praised for quality, service, and professionalism. A great place to start if you want reliable, crowd‑approved options.';

  @override
  String get topRatedShopsHorizontalEmptyNoFilter => 'No top rated shops available';

  @override
  String topRatedShopsHorizontalEmptyWithFilter(String luxury) {
    return 'No $luxury premium shops available';
  }

  @override
  String get topRatedShopsHorizontalEmptySubtitle => 'Shops would be shown here once they become available';

  @override
  String get topRatedShopsScreenTitle => 'Top Rated Shops';

  @override
  String get topRatedShopsEmpty => 'No top rated shops found';

  @override
  String get nearYouFreelancersScreenTitle => 'Freelancers near you';

  @override
  String get nearYouFreelancersEmpty => 'No freelancers found nearby';

  @override
  String get nearYouFreelancersEmptySubtitle => 'Try expanding your search area or change location';

  @override
  String get topRatedFreelancersScreenTitle => 'Top rated freelancers';

  @override
  String get topRatedFreelancersEmpty => 'No top rated freelancers found';

  @override
  String get topRatedFreelancersEmptySubtitle => 'Try adjusting your search area';

  @override
  String topRatedFreelancersHorizontalTitle(String location) {
    return 'Top Rated \nin $location';
  }

  @override
  String get topRatedFreelancersHorizontalBody => 'Handpicked high‑end professionals offering luxury experiences. These freelancers are classified as top rated based on their work quality, pricing, and customer reviews. Perfect when you\'re looking for that extra touch of excellence.';

  @override
  String nearYouFreelancersHorizontalTitle(String location) {
    return 'Freelancers Near You in $location';
  }

  @override
  String get nearYouFreelancersHorizontalBody => 'Skilled professionals located near you. These freelancers are available for quick bookings and offer convenient, local service. Perfect when you\'re looking for reliability and proximity.';

  @override
  String get nearYouFreelancersHorizontalEmpty => 'No top rated freelancers available';

  @override
  String get nearYouFreelancersHorizontalEmptySubtitle => 'Freelancers would be shown here once they become available';

  @override
  String get shopNoLocationSetTitle => 'Set your location to discover';

  @override
  String get shopNoLocationSetContent => 'Set your location to discover premium and top rated shops near you.';

  @override
  String get providerTypeShops => 'Shops';

  @override
  String get providerTypeFreelancers => 'Freelancers';

  @override
  String get providerTypeBuy => 'Buy';

  @override
  String get luxuryLevelChipsAll => 'All';

  @override
  String get searchRadiusSliderTitle => 'Explore radius';

  @override
  String searchRadiusSliderSubtitle(int km) {
    return 'Showing results within ${km}km of your location';
  }

  @override
  String validationPasswordMaxLength(int max) {
    return 'Password must be at most $max characters';
  }

  @override
  String get validationPasswordRepeatingChars => 'Password contains too many repeating characters';

  @override
  String get validationPasswordSequential => 'Password contains sequential characters';

  @override
  String validationPhoneDigits(int digits) {
    return 'Phone number must be $digits digits';
  }

  @override
  String get validationPhoneUK => 'Invalid UK phone number';

  @override
  String validationUrlScheme(String schemes) {
    return 'URL must start with $schemes';
  }

  @override
  String get validationUrlDomain => 'Invalid domain name';

  @override
  String get validationUrlPublicAddress => 'URL must point to a public address';

  @override
  String validationNameMaxLength(String field, int max) {
    return '$field must be at most $max characters';
  }

  @override
  String validationNameConsecutiveChars(String field) {
    return '$field cannot contain consecutive hyphens or spaces';
  }

  @override
  String get validationCreditCardFormat => 'Please enter a valid credit card number';

  @override
  String get validationCreditCardInvalid => 'Invalid credit card number';

  @override
  String get validationDatePastNotAllowed => 'Date cannot be in the past';

  @override
  String get validationPostalCodeZip => 'Please enter a valid ZIP code (e.g., 12345 or 12345-6789)';

  @override
  String get validationPostalCodeCanadian => 'Please enter a valid Canadian postal code (e.g., A1A 1A1)';

  @override
  String get validationPostalCodeGeneric => 'Please enter a valid postal code';

  @override
  String get validationSSNFormat => 'Please enter a valid SSN (e.g., 123-45-6789)';

  @override
  String get validationSSNInvalid => 'Invalid SSN';

  @override
  String get validationEmailTooLong => 'Email is too long (max 254 characters)';

  @override
  String get validationEmailLocalPartTooLong => 'Local part of email is too long';

  @override
  String get categoriesAll => 'All';

  @override
  String get categoriesSalon => 'Salons';

  @override
  String get categoriesBarbershop => 'Barbershops';

  @override
  String get categoriesSpa => 'Spas';

  @override
  String get categoriesNailSalon => 'Nail Salons';

  @override
  String get categoriesLashStudio => 'Lash Studios';

  @override
  String get categoriesWaxing => 'Waxing';

  @override
  String get categoriesMassage => 'Massage';

  @override
  String get categoriesMakeup => 'Makeup';

  @override
  String get categoriesSkincare => 'Skincare';

  @override
  String get luxuryLevelModerate => 'Moderate';

  @override
  String get luxuryLevelLuxury => 'Luxury';

  @override
  String get luxuryLevelUltraLuxury => 'Ultra Luxury';

  @override
  String get flow_continue => 'Continue';

  @override
  String get flow_close => 'Close';

  @override
  String flow_progressSemantics(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get flow_back => 'Back';

  @override
  String flow_listTwo(String first, String second) {
    return '$first and $second';
  }

  @override
  String get flow_countryUk => 'the UK';

  @override
  String get flow_countryUs => 'the US';

  @override
  String get flow_welcomeTitle => 'Love, dating and you, in one calm place.';

  @override
  String get flow_pathRelationshipTitle => 'With my partner';

  @override
  String get flow_pathRelationshipLine => 'A private space for the two of you.';

  @override
  String get flow_pathDatingTitle => 'To meet someone';

  @override
  String get flow_pathDatingLine => 'A few introductions a day. Only when it\'s mutual.';

  @override
  String get flow_pathJustMeTitle => 'Just for me';

  @override
  String get flow_pathJustMeLine => 'A private journal, quizzes and Healing, single or not.';

  @override
  String flow_welcomeCardSemantics(String title, String line) {
    return '$title. $line';
  }

  @override
  String get flow_welcomeGetStarted => 'Get started';

  @override
  String get flow_welcomeHaveAccount => 'I already have an account';

  @override
  String get flow_welcomeHaveInvite => 'I have an invite';

  @override
  String get flow_welcomeReadOpinions => 'Read Opinions first';

  @override
  String get flow_welcomeFooter => 'Your phone number is required to sign in.\nAttune is for adults 18+.';

  @override
  String get flow_readMore => 'Read more';

  @override
  String get flow_welcomeChangeAnyTime => 'You can change this later in Settings.';

  @override
  String get flow_linkTerms => 'Terms';

  @override
  String get flow_linkPrivacy => 'Privacy';

  @override
  String get flow_previewRelationshipTitle => 'With your partner';

  @override
  String get flow_previewRelationshipLine1 => 'Chat, plans and memories only you two can see.';

  @override
  String get flow_previewRelationshipLine2 => 'Your journal stays yours. Your partner never sees it.';

  @override
  String get flow_previewRelationshipLine3 => 'Invite your partner with a link or a code.';

  @override
  String get flow_previewDatingTitle => 'Meeting someone';

  @override
  String get flow_previewDatingLine1 => 'Up to 3 introductions a day, chosen for what you both want.';

  @override
  String get flow_previewDatingLine2 => 'A match only when you both say yes.';

  @override
  String get flow_previewDatingLine3 => 'A live video selfie checks your age before your first introduction.';

  @override
  String flow_previewDatingCountries(String countries) {
    return 'Dating is open in $countries. More countries later.';
  }

  @override
  String get flow_previewJustMeTitle => 'Just for you';

  @override
  String get flow_previewJustMeLine1 => 'A journal only you can read.';

  @override
  String get flow_previewJustMeLine2 => 'Short quizzes about how you connect.';

  @override
  String get flow_previewJustMeLine3 => 'Healing, after a breakup or a loss.';

  @override
  String get flow_previewJustMeLine4 => 'Single, partnered or in between.';

  @override
  String get flow_guestAgeTitle => 'What year were you born?';

  @override
  String get flow_guestAgeHint => 'We ask everyone. It stays on this phone.';

  @override
  String get flow_guestAgeLabel => 'Year';

  @override
  String get flow_guestAgeSemantics => 'Year you were born, 4 digits';

  @override
  String get flow_yearFourDigits => 'Enter the year with 4 digits, like 1994.';

  @override
  String get flow_yearFuture => 'That year is in the future.';

  @override
  String get flow_yearCheck => 'Check the year.';

  @override
  String get flow_ageStopTitle => 'Attune is for adults';

  @override
  String get flow_ageStopBody => 'You need to be 18 or older to use Attune. We haven\'t saved anything you entered.';

  @override
  String get flow_ageStopServerLead => 'We couldn\'t create your account.';

  @override
  String get flow_ageStopYouthLink => 'Support for young people';

  @override
  String get flow_ageStopYouthLine => 'Find someone to talk to.';

  @override
  String get flow_inviteTitle => 'You\'ve been invited to Attune';

  @override
  String get flow_inviteBody => 'Someone invited you to a private space on Attune. Create your account to see who it is and to join.';

  @override
  String get flow_inviteCreate => 'Create an account';

  @override
  String get flow_inviteCodeTitle => 'Enter your invite code';

  @override
  String get flow_inviteCodeLabel => 'Invite code';

  @override
  String get flow_inviteCodeError => 'Codes have 6 letters and numbers. Check it with the person who sent it.';

  @override
  String get flow_tryAgain => 'Try again';

  @override
  String get flow_nameTitle => 'What would you like to be called?';

  @override
  String get flow_nameHint => 'It\'s how your partner, or someone you meet here, will see you.';

  @override
  String get flow_nameTitleRelationship => 'Glad you\'ll use Attune with your partner.';

  @override
  String get flow_nameTitleDating => 'Let\'s get you ready to meet someone.';

  @override
  String get flow_nameTitleJustMe => 'A journey just for you.';

  @override
  String get flow_nameHintRelationship => 'What would you like to be called?\nIt\'s how your partner will see you.';

  @override
  String get flow_nameHintDating => 'What would you like to be called?\nIt\'s how the people you meet here will see you.';

  @override
  String get flow_nameHintJustMe => 'What would you like to be called?\nFor now it\'s just for you. If you meet someone or add your partner later, it\'s how they\'ll see you.';

  @override
  String get flow_nameLabel => 'Your name';

  @override
  String get flow_nameNeedsLetter => 'Add a name with at least one letter.';

  @override
  String get flow_nameTooLong => 'Use 40 characters or fewer.';

  @override
  String get flow_dobTitle => 'What\'s your date of birth?';

  @override
  String flow_dobTitleAge(String name, String age) {
    return '$name, $age';
  }

  @override
  String flow_dobTitleNamed(String name) {
    return '$name, what\'s your date of birth?';
  }

  @override
  String get flow_dobHint => 'We only ever show your age, never your birthday.';

  @override
  String get flow_dobHintRelationship => 'It helps make your time together with your partner personal. Attune is for adults 18+.';

  @override
  String get flow_dobHintDating => 'We use your age to introduce you to people in the age range you\'re after, and only ever show your age. Attune is for adults 18+, and a false date breaks our terms.';

  @override
  String get flow_dobHintJustMe => 'Attune is for adults 18+. Adding your date of birth confirms you\'re 18 or over, and a false date breaks our terms. We only ever show your age.';

  @override
  String flow_dobExample(String example) {
    return 'For example, $example';
  }

  @override
  String get flow_dobDayHint => 'DD';

  @override
  String get flow_dobMonthHint => 'MM';

  @override
  String get flow_dobYearHint => 'YYYY';

  @override
  String get flow_dobDay => 'Day';

  @override
  String get flow_dobMonth => 'Month';

  @override
  String get flow_dobYear => 'Year';

  @override
  String get flow_dobDaySemantics => 'Day of birth';

  @override
  String get flow_dobMonthSemantics => 'Month of birth';

  @override
  String get flow_dobYearSemantics => 'Year of birth';

  @override
  String get flow_dobDayRange => 'Day must be between 1 and 31.';

  @override
  String get flow_dobMonthRange => 'Month must be between 1 and 12.';

  @override
  String get flow_dobYearDigits => 'Year must have 4 digits.';

  @override
  String get flow_dobNoSuchDate => 'That date doesn\'t exist. Check the day and month.';

  @override
  String get flow_dobFuture => 'That date is in the future.';

  @override
  String get flow_dobCheckYear => 'Check the year.';

  @override
  String flow_dobAgeShort(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age yrs',
      one: '1 yr',
    );
    return '$_temp0';
  }

  @override
  String flow_dobAge(int age) {
    return 'that makes you $age.';
  }

  @override
  String get flow_dobPickerLabel => 'Date of birth';

  @override
  String get flow_dobPickerEmpty => 'Choose your date';

  @override
  String get flow_dobTypeInstead => 'Type it instead';

  @override
  String get flow_dobUseWheel => 'Choose it on a wheel';

  @override
  String get flow_notifyTitle => 'Stay close to what matters.';

  @override
  String get flow_notifyTitleRelationship => 'Know when your partner reaches out.';

  @override
  String get flow_notifyTitleDating => 'Don\'t miss someone new.';

  @override
  String get flow_notifyTitleJustMe => 'A gentle nudge, only when you want one.';

  @override
  String get flow_notifyHint => 'Turn on notifications so Attune can let you know. You can change this any time in Settings.';

  @override
  String get flow_notifyPartnerMessages => 'Messages from your partner';

  @override
  String get flow_notifyPartnerMessagesLine => 'So you can reply while it matters.';

  @override
  String get flow_notifyPlans => 'Plans and reminders';

  @override
  String get flow_notifyPlansLine => 'Dates, plans and the days you don\'t want to forget.';

  @override
  String get flow_notifyMoments => 'Check-ins and moments';

  @override
  String get flow_notifyMomentsLine => 'When your partner shares something with you.';

  @override
  String get flow_notifyIntroductions => 'New introductions';

  @override
  String get flow_notifyIntroductionsLine => 'A few a day, when someone is introduced to you.';

  @override
  String get flow_notifyMutual => 'When it\'s mutual';

  @override
  String get flow_notifyMutualLine => 'The moment you both say yes.';

  @override
  String get flow_notifyMessages => 'Messages';

  @override
  String get flow_notifyMessagesLine => 'When someone you\'ve matched with writes.';

  @override
  String get flow_notifyReminders => 'Reminders you set';

  @override
  String get flow_notifyRemindersLine => 'Only if you ask for one, like a journal reminder.';

  @override
  String get flow_notifyCheckIns => 'Gentle check-ins';

  @override
  String get flow_notifyCheckInsLine => 'A quiet moment to see how you\'re doing.';

  @override
  String get flow_notifyNotices => 'Important notices';

  @override
  String get flow_notifyNoticesLine => 'About your account and your safety.';

  @override
  String get youreIn_title => 'Welcome to Attune.';

  @override
  String youreIn_titleNamed(String name) {
    return 'Welcome, $name.';
  }

  @override
  String get youreIn_hintRelationship => 'We\'d like to officially welcome you to Attune. We have all the tools you need to connect and build a stronger bond with your partner. Here\'s what\'s waiting for the two of you.';

  @override
  String get youreIn_hintDating => 'We\'d like to officially welcome you to Attune. We have all the tools you need to meet someone with care, at your own pace. Here\'s what\'s waiting for you.';

  @override
  String get youreIn_hintJustMe => 'We\'d like to officially welcome you to Attune. We have all the tools you need to understand yourself and grow, single or not. Here\'s what\'s waiting for you.';

  @override
  String get youreIn_partnerChat => 'Your private chat';

  @override
  String get youreIn_partnerChatLine => 'A space just for the two of you.';

  @override
  String get youreIn_partnerTogether => 'Together';

  @override
  String get youreIn_partnerTogetherLine => 'Plans, dates and the days that matter.';

  @override
  String get youreIn_partnerCheckIns => 'Check-ins and games';

  @override
  String get youreIn_partnerCheckInsLine => 'Little ways to stay close.';

  @override
  String get youreIn_datingIntros => 'A few introductions a day';

  @override
  String get youreIn_datingIntrosLine => 'Chosen with care, never an endless feed.';

  @override
  String get youreIn_datingMutual => 'Only when it\'s mutual';

  @override
  String get youreIn_datingMutualLine => 'You chat only when you both say yes.';

  @override
  String get youreIn_datingSafety => 'Safety built in';

  @override
  String get youreIn_datingSafetyLine => 'Verification, pause and quick exit, whenever you need them.';

  @override
  String get youreIn_meJournal => 'A private journal';

  @override
  String get youreIn_meJournalLine => 'Only you can read it.';

  @override
  String get youreIn_meQuizzes => 'Quizzes';

  @override
  String get youreIn_meQuizzesLine => 'Learn how you love and connect.';

  @override
  String get youreIn_meHealing => 'Healing';

  @override
  String get youreIn_meHealingLine => 'Gentle support, at your own pace.';

  @override
  String get youreIn_begin => 'Let\'s begin';

  @override
  String get youreIn_invite => 'Invite your partner';

  @override
  String get youreIn_skip => 'Skip for now';

  @override
  String get youreIn_openGuide => 'Opens its guide';

  @override
  String get flow_phoneTitle => 'What\'s your phone number?';

  @override
  String get flow_phoneHint => 'We\'ll text you a code to sign in. We never show your number to anyone.';

  @override
  String get flow_phoneLabel => 'Phone number';

  @override
  String get flow_phoneCountryLabel => 'Country';

  @override
  String flow_phoneCountrySemantics(String country, String code) {
    return 'Country, $country, $code';
  }

  @override
  String get flow_phoneChooseCountry => 'Choose your country';

  @override
  String get flow_phoneSend => 'Text me a code';

  @override
  String get flow_phoneTooShort => 'Check the number. It looks too short.';

  @override
  String get flow_phoneTooLong => 'Check the number. It looks too long.';

  @override
  String flow_phoneWrongCountry(String country) {
    return 'That doesn\'t look like a $country number. Check the country.';
  }

  @override
  String get flow_sending => 'Sending your code…';

  @override
  String get flow_sendFailed => 'We couldn\'t send a code. Try again or try WhatsApp.';

  @override
  String get flow_sendFailedSms => 'We couldn\'t send a code. Try again.';

  @override
  String flow_tooManyCodes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Too many codes. Try again in $minutes minutes.',
      one: 'Too many codes. Try again in 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String get flow_tooManyTries => 'Too many tries. Try again in a few minutes.';

  @override
  String get flow_accountChecking => 'Checking your account…';

  @override
  String get flow_accountCheckFailedTitle => 'We couldn\'t check your account';

  @override
  String get flow_accountCheckFailedBody => 'Check your connection and try again.';

  @override
  String get flow_phoneUnavailable => 'Phone sign-in is unavailable right now. Please try again later.';

  @override
  String get flow_codeTitle => 'Enter the code';

  @override
  String flow_codeSubtitle(String number) {
    return 'We sent a 6-digit code to $number.';
  }

  @override
  String get flow_codeChangeNumber => 'Wrong number? Change it';

  @override
  String flow_codeResendIn(String time) {
    return 'Send a new code in $time';
  }

  @override
  String get flow_codeResend => 'Send a new code';

  @override
  String get flow_codeNewest => 'Use the newest code.';

  @override
  String get flow_codeSemantics => 'Verification code, 6 digits';

  @override
  String get flow_codeWrong => 'That code didn\'t work. Check it and try again.';

  @override
  String get flow_codeExpired => 'That code has expired. Send a new one.';

  @override
  String get flow_codeAccepted => 'Code accepted';

  @override
  String get flow_codeCheckFailed => 'We couldn\'t check the code right now. Try again.';

  @override
  String get flow_consentTitle => 'Before you start';

  @override
  String get flow_consentUpdatedTitle => 'We\'ve updated our terms';

  @override
  String get flow_consentAdults => 'Attune is for adults. Everyone here is 18 or older.';

  @override
  String get flow_consentAi => 'Some Attune features use AI to give you private suggestions. In a shared space they can read your chat with your partner, and only after you both agree. What it suggests to one of you is never shown to the other.';

  @override
  String get flow_consentData => 'You can download everything you\'ve added, and delete your account, any time.';

  @override
  String get flow_consentTermsLink => 'Terms of use';

  @override
  String get flow_consentPrivacyLink => 'Privacy policy';

  @override
  String get flow_consentAiLink => 'More about AI in Attune';

  @override
  String get flow_consentReadFirst => 'For transparency, these are worth reading before you continue.';

  @override
  String get flow_consentGuidesLink => 'User guides';

  @override
  String get flow_consentAgree => 'Agree and continue';

  @override
  String get flow_consentNotNow => 'Not now';

  @override
  String get flow_signupPhoneRequired => 'Phone sign-in is unavailable right now.';

  @override
  String get flow_saveFailed => 'We couldn\'t save that. Try again.';

  @override
  String get flow_noAccountTitle => 'We couldn\'t find an Attune account for this number';

  @override
  String get flow_noAccountBody => 'You can create one now.';

  @override
  String get flow_noAccountCreate => 'Create an account';

  @override
  String get flow_noAccountOtherNumber => 'Use a different number';

  @override
  String flow_welcomeBack(String name) {
    return 'Welcome back, $name.';
  }

  @override
  String get flow_welcomeBackNoName => 'Welcome back.';

  @override
  String get flow_joinTitle => 'Join Attune';

  @override
  String get flow_joinBody => 'A private space for couples, a few introductions a day for singles, and a journal just for you.';

  @override
  String get flow_phoneWhatsApp => 'Send by WhatsApp instead';

  @override
  String get flow_phoneReadOpinions => 'Continue as guest';

  @override
  String flow_whatsAppTitle(String number) {
    return 'Is WhatsApp on $number?';
  }

  @override
  String get flow_whatsAppBody => 'We\'ll send the code to WhatsApp on this number. If WhatsApp is on a different number, we\'ll text you instead.';

  @override
  String get flow_whatsAppYes => 'Yes, send it to WhatsApp';

  @override
  String get flow_whatsAppNo => 'No, text me';

  @override
  String get flow_codeTryWhatsApp => 'Try WhatsApp';

  @override
  String get flow_codeCallMe => 'Call me with the code';

  @override
  String flow_codeCalling(String number) {
    return 'We\'re calling $number now. The code is read out twice.';
  }

  @override
  String get flow_tabMe => 'Me';

  @override
  String get flow_tabSignIn => 'Sign in';

  @override
  String get flow_pathTitle => 'How would you like to use Attune?';

  @override
  String get flow_pathJustMeLineFull => 'A private journal, quizzes and Healing, single or not.';

  @override
  String flow_pathNotOpen(String country) {
    return 'Not open in $country yet';
  }

  @override
  String get flow_pathFooter => 'You can change this any time. Your journal and quizzes are yours whichever you choose.';

  @override
  String get flow_pathAlreadyInvited => 'My partner already invited me';

  @override
  String get flow_pathGroupSemantics => 'Choose one of three';

  @override
  String get flow_pathDatingOffline => 'Dating needs a connection. Try again when you\'re online.';

  @override
  String get flow_cancel => 'Cancel';

  @override
  String get flow_cancelInviteTitle => 'Cancel your invite?';

  @override
  String get flow_cancelInviteBody => 'Your invite code will stop working. Your partner won\'t be told.';

  @override
  String flow_cancelInviteBodyNamed(String name) {
    return 'Your invite code will stop working. $name won\'t be told.';
  }

  @override
  String get flow_cancelInviteConfirm => 'Cancel invite and switch';

  @override
  String get flow_cancelInviteKeep => 'Keep invite';

  @override
  String get flow_pauseDatingTitle => 'Inviting a partner pauses Dating';

  @override
  String get flow_pauseDatingBody => 'Your introductions stop and your Dating profile is hidden. Nobody is told.';

  @override
  String get flow_switchOffline => 'You\'re offline. Try again when you\'re connected.';

  @override
  String get flow_dobAddTitle => 'Add your date of birth';

  @override
  String get flow_holdTitle => 'We need to check your account';

  @override
  String get flow_holdBody => 'You can\'t use Attune while we do this. If you think this is a mistake, contact support.';

  @override
  String get flow_holdContact => 'Contact support';

  @override
  String get flow_deleteMyAccount => 'Delete my account';

  @override
  String get flow_downloadMyData => 'Download my data';

  @override
  String get flow_accountNotReady => 'Finish setting up your account first.';

  @override
  String get flow_accountNotReadyAction => 'Finish setting up';

  @override
  String get flow_signOut => 'Sign out';

  @override
  String get flow_updateTitle => 'Update Attune to continue';

  @override
  String get flow_updateBody => 'This version of Attune can\'t finish setting up your account. Update the app from your app store, then open it again.';

  @override
  String get flow_checkOfflineTitle => 'We couldn\'t check your account';

  @override
  String get flow_checkOfflineBody => 'Check your connection, then try again.';

  @override
  String get flow_invitePartnerTitle => 'Invite your partner';

  @override
  String get flow_invitePartnerBody => 'Send a link. When your partner joins, your private space opens.';

  @override
  String get flow_invitePartnerCreate => 'Create my invite';

  @override
  String get flow_invitePartnerLater => 'Invite later';

  @override
  String get flow_invitePartnerDone => 'Done';

  @override
  String get flow_pathOpenSpace => 'You\'re in a shared space. To use Attune another way, end it or pause it first.';

  @override
  String get flow_inviteCodeRefused => 'This code didn\'t work. It may have expired or been used. Ask for a new one.';

  @override
  String get flow_inviteCodeAlreadyIn => 'You\'re already in a shared space, so this invite can\'t be used.';

  @override
  String get flow_inviteCodeOffline => 'We couldn\'t check that code. Try again when you\'re online.';

  @override
  String get flow_ageStopAccountBody => 'You need to be 18 or older to use Attune. Your account is on hold.';

  @override
  String get flow_spaceTitle => 'Your space';

  @override
  String get flow_settingsTooltip => 'Settings';

  @override
  String get flow_spaceJournal => 'Journal';

  @override
  String get flow_spaceJournalLine => 'Notes only you can read';

  @override
  String get flow_spaceQuizzes => 'Quizzes';

  @override
  String get flow_spaceQuizzesLine => 'Short, private, about you';

  @override
  String get flow_spaceHealing => 'Healing';

  @override
  String get flow_spaceHealingLine => 'After a breakup or a loss';

  @override
  String get flow_firstStartHere => 'Personal journal';

  @override
  String get flow_firstWriteNote => 'Write your first note';

  @override
  String get flow_firstWriteNoteLine => 'A private place to put your day and your thoughts into words.';

  @override
  String get flow_firstQuiz => 'Take a 3-minute look at how you connect';

  @override
  String get flow_firstQuizLine => 'A short, private quiz on how you tend to love and lean on people.';

  @override
  String get flow_firstSaved => 'Saved, just for you.';

  @override
  String get flow_moreWays => 'More ways to use Attune';

  @override
  String get flow_moreInvite => 'Invite a partner';

  @override
  String get flow_justMeSheetTitle => 'Use Attune just for you?';

  @override
  String get flow_justMeSheetBody => 'Dating will be paused and hidden. Nobody is told. You can delete your Dating profile from Dating settings.';

  @override
  String get flow_justMeSheetSwitch => 'Switch';

  @override
  String get flow_waitWriteNote => 'Write a first note';

  @override
  String get flow_waitQuiz => 'A quiz about you, for you';

  @override
  String get flow_waitReceipts => 'When your partner joins, read receipts start off. You can each turn them on later.';

  @override
  String get flow_inviteMenu => 'Invite options';

  @override
  String get flow_cancelThisInvite => 'Cancel this invite';

  @override
  String get flow_cancelThisInviteTitle => 'Cancel this invite?';

  @override
  String get flow_cancelThisInviteConfirm => 'Cancel invite';

  @override
  String flow_waitReceiptsNamed(String partnerFirstName) {
    return 'When your partner joins, read receipts start off. You and $partnerFirstName can each turn them on later.';
  }

  @override
  String get flow_slotDatingTitle => 'Dating';

  @override
  String get flow_slotReadyToDate => 'Ready to\nmeet someone?';

  @override
  String get flow_slotDatingHow => 'Attune introduces you to up to 3 people a day, at a time you choose, and tells you why you two were introduced. There is no swiping and no browsing, and you can only talk when you both say yes.';

  @override
  String get flow_slotDatingBody => 'Up to 3 introductions a day. A match only when you both say yes.';

  @override
  String get flow_slotSetUp => 'Set up Dating';

  @override
  String get flow_slotNotReady => 'Not ready? Use Attune just for me';

  @override
  String flow_slotNotOpenTitle(String country) {
    return 'Dating isn\'t open in $country yet';
  }

  @override
  String flow_slotNotOpenBody(String countries) {
    return 'Dating is open in $countries. We\'re adding countries one at a time.';
  }

  @override
  String flow_slotChangeCountry(String country) {
    return 'Not in $country? Change';
  }

  @override
  String get flow_slotChooseCountry => 'Choose your country';

  @override
  String get flow_slotClosedTitle => 'Dating isn\'t open yet';

  @override
  String get flow_slotClosedBody => 'It opens one country at a time. Your journal, quizzes and Healing are here meanwhile.';

  @override
  String flow_slotGentleWait(String date) {
    return 'Dating opens for you on $date.';
  }

  @override
  String get flow_slotGentleWaitWhy => 'This pause is because your relationship ended here. It isn\'t a judgement about you.';

  @override
  String get flow_slotHealing => 'Healing is here if you want it';

  @override
  String get flow_slotLocked => 'Dating is locked';

  @override
  String get flow_slotLockedLine => 'Enter your Safety PIN to show it';

  @override
  String get flow_lockTitle => 'Dating lock';

  @override
  String get flow_lockSubtitle => 'Ask for your Safety PIN before showing Dating.';

  @override
  String get flow_slotGentleWaitNoDate => 'Dating opens for you after a pause.';

  @override
  String get flow_pushTurnOn => 'Turn on';

  @override
  String get flow_pushAskR2 => 'Get a heads-up when your partner joins';

  @override
  String flow_pushAskR2Named(String name) {
    return 'Get a heads-up when $name joins';
  }

  @override
  String get flow_reminderTitle => 'Remind me to write';

  @override
  String get flow_reminderOff => 'Off';

  @override
  String flow_reminderWhen(String days, String time) {
    return '$days at $time';
  }

  @override
  String get flow_weekdaysMon => 'Mondays';

  @override
  String get flow_weekdaysTue => 'Tuesdays';

  @override
  String get flow_weekdaysWed => 'Wednesdays';

  @override
  String get flow_weekdaysThu => 'Thursdays';

  @override
  String get flow_weekdaysFri => 'Fridays';

  @override
  String get flow_weekdaysSat => 'Saturdays';

  @override
  String get flow_weekdaysSun => 'Sundays';

  @override
  String get flow_weekdayMon => 'Mon';

  @override
  String get flow_weekdayTue => 'Tue';

  @override
  String get flow_weekdayWed => 'Wed';

  @override
  String get flow_weekdayThu => 'Thu';

  @override
  String get flow_weekdayFri => 'Fri';

  @override
  String get flow_weekdaySat => 'Sat';

  @override
  String get flow_weekdaySun => 'Sun';

  @override
  String get flow_reminderSheetTitle => 'When should we remind you?';

  @override
  String get flow_reminderSwitch => 'Remind me';

  @override
  String get flow_reminderDays => 'Days';

  @override
  String get flow_reminderEveryDay => 'Every day';

  @override
  String get flow_reminderWeekdaysAll => 'Weekdays';

  @override
  String get flow_reminderWeekends => 'Weekends';

  @override
  String get flow_reminderPickDay => 'Choose at least one day.';

  @override
  String flow_reminderTimeHint(String start, String end) {
    return '$start - $end';
  }

  @override
  String get flow_reminderDay => 'Day';

  @override
  String get flow_reminderTime => 'Time';

  @override
  String get flow_reminderChangeTime => 'Change time';

  @override
  String get flow_reminderTurnOn => 'Turn on';

  @override
  String get flow_reminderTurnOff => 'Turn off';

  @override
  String get flow_reminderNeedsPush => 'Reminders need notifications.';

  @override
  String get flow_reminderTurnOnPush => 'Turn on notifications';

  @override
  String get flow_reminderReadFailed => 'We couldn\'t load your reminder. Try again.';

  @override
  String flow_reminderQuietHours(String start, String end) {
    return 'Reminders can be set from $start to $end.';
  }

  @override
  String get flow_howTitle => 'How you use Attune';

  @override
  String get flow_howSubtitle => 'In a relationship, dating, or just for you';

  @override
  String get flow_howFooter => 'Your journal, quizzes and Healing stay yours whichever you choose. Nobody is told when you change this.';

  @override
  String flow_sharedOpenTitle(String name) {
    return 'You\'re in a shared space with $name';
  }

  @override
  String get flow_yourPartner => 'your partner';

  @override
  String get flow_sharedOpenBody => 'To use Attune another way, end it first. Pausing keeps it, read-only, for up to 30 days.';

  @override
  String get flow_sharedPause => 'Pause our shared space';

  @override
  String get flow_sharedEnd => 'End relationship';

  @override
  String get flow_notNow => 'Not now';

  @override
  String get flow_joinAlreadyIn => 'You\'re already in a relationship on Attune. End it first to join a new one.';

  @override
  String get flow_joinNotPossible => 'We couldn\'t link these accounts. If you think this is wrong, contact support.';

  @override
  String get flow_joinOwn => 'This is your own invite. Send it to your partner instead.';

  @override
  String get flow_joinInvalid => 'We couldn\'t find that invite. Check the code with the person who sent it.';

  @override
  String get flow_joinTryLater => 'You\'ve checked a lot of codes. Try again in a little while.';

  @override
  String get flow_inviteErrorSignUp => 'Finish setting up your account first, then try again.';

  @override
  String get flow_inviteErrorCap => 'You already have 3 invites waiting. Cancel one before you send another.';

  @override
  String get flow_inviteErrorAgeRequired => 'Add your date of birth first, then send your invite.';

  @override
  String get flow_inviteErrorTryAgain => 'We couldn\'t make your invite. Try again.';

  @override
  String flow_inviteMsgSimpleOpen(String name) {
    return 'Hi $name, I\'d like us to try Attune together. It\'s a private space just for the two of us.';
  }

  @override
  String get flow_inviteMsgSimpleOpenNoName => 'Hi, I\'d like us to try Attune together. It\'s a private space just for the two of us.';

  @override
  String flow_inviteMsgSimpleGet(String link) {
    return 'Get the app: $link';
  }

  @override
  String flow_inviteMsgCasualOpen(String name) {
    return 'Hey $name! I found an app for couples and thought of us. Private, just you and me.';
  }

  @override
  String get flow_inviteMsgCasualOpenNoName => 'Hey! I found an app for couples and thought of us. Private, just you and me.';

  @override
  String flow_inviteMsgCasualGet(String link) {
    return 'Get it here: $link';
  }

  @override
  String flow_inviteMsgPidginOpen(String name) {
    return '$name, make we try Attune. Na private space for only you and me.';
  }

  @override
  String get flow_inviteMsgPidginOpenNoName => 'Make we try Attune. Na private space for only you and me.';

  @override
  String flow_inviteMsgPidginGet(String link) {
    return 'Download am: $link';
  }

  @override
  String get flow_inviteMsgTapAgain => 'Installed it already? Tap the link again to join me.';

  @override
  String flow_inviteMsgYourCode(String code) {
    return 'Your code: $code';
  }

  @override
  String get flow_inviteMsgFoundMyself => 'I found this myself. I just thought it\'d be nice.';

  @override
  String get flow_inviteCodeServerError => 'Something went wrong on our side. Try again.';

  @override
  String flow_invitePartnerBodyNamed(String name) {
    return 'Send a link. When $name joins, your private space opens.';
  }

  @override
  String get flow_r1NameLabel => 'Their first name (optional)';

  @override
  String get flow_r1NameHelper => 'Used in your message and on this phone only.';

  @override
  String get flow_r1ToneTitle => 'How should it sound?';

  @override
  String get flow_r1ToneGroup => 'Choose one of the message styles';

  @override
  String get flow_r1ToneSimple => 'Simple';

  @override
  String get flow_r1ToneCasual => 'Casual';

  @override
  String get flow_r1TonePidgin => 'Pidgin';

  @override
  String get flow_r1FoundMyselfToggle => 'Add: \'I found this myself. I just thought it\'d be nice.\'';

  @override
  String get flow_r1PreviewTitle => 'What your partner will see';

  @override
  String flow_r1PreviewTitleNamed(String name) {
    return 'What $name will see';
  }

  @override
  String get flow_r1Making => 'Making your invite';

  @override
  String get flow_r1CodePending => '(your code)';

  @override
  String get flow_r1SendWhatsApp => 'Send on WhatsApp';

  @override
  String get flow_r1ShareOther => 'Share another way';

  @override
  String get flow_r1ShowQr => 'Show QR code';

  @override
  String get flow_r1CopyCode => 'Copy code';

  @override
  String get flow_r1CodeCopied => 'Code copied.';

  @override
  String get flow_r1QrTitle => 'Your invite code';

  @override
  String get flow_r1QrSemantics => 'A QR code for your invite link';

  @override
  String flow_inviteCodeSemantics(String code) {
    return 'Invite code $code';
  }

  @override
  String flow_ri3Title(String name) {
    return 'Join $name?';
  }

  @override
  String get flow_ri3TitleUnnamed => 'Join your partner?';

  @override
  String flow_ri3Body(String name) {
    return '$name invited you to a private space on Attune.';
  }

  @override
  String get flow_ri3BodyUnnamed => 'Your partner invited you to a private space on Attune.';

  @override
  String flow_ri3Button(String name) {
    return 'Join $name';
  }

  @override
  String get flow_ri3ButtonUnnamed => 'Join';

  @override
  String get flow_joinOtherWay => 'Not what you expected? Choose another way to use Attune';

  @override
  String get flow_joinEnterAgain => 'Enter the code again';

  @override
  String get flow_joinExpiredTitle => 'This invite has expired.';

  @override
  String flow_joinExpired(String name) {
    return 'Ask $name to send a new one.';
  }

  @override
  String get flow_joinExpiredUnnamed => 'Ask the person who sent it to send a new one.';

  @override
  String flow_joinAskWhatsApp(String name) {
    return 'Ask $name on WhatsApp';
  }

  @override
  String get flow_joinAskWhatsAppUnnamed => 'Ask on WhatsApp';

  @override
  String flow_joinExpiredMessage(String name) {
    return 'Hi $name, my Attune invite expired. Could you send me a new one?';
  }

  @override
  String get flow_joinExpiredMessageUnnamed => 'Hi, my Attune invite expired. Could you send me a new one?';

  @override
  String get flow_joinChecking => 'Checking your invite';

  @override
  String flow_linkedTitle(String couple) {
    return 'Welcome, $couple';
  }

  @override
  String flow_linkedBody(String name) {
    return 'Your private space with $name is open.';
  }

  @override
  String get flow_linkedBodyUnnamed => 'Your private space with your partner is open.';

  @override
  String flow_pushAskR4(String name) {
    return 'Get notified when $name messages you';
  }

  @override
  String get flow_pushAskR4Unnamed => 'Get notified when your partner messages you';

  @override
  String get flow_inviteErrorNotPossible => 'We couldn\'t make your invite. If you think this is wrong, contact support.';

  @override
  String get flow_guideWaitLine => 'We\'ll suggest a private reflection space if this takes a little while.';

  @override
  String get flow_guideReflectTitle => 'A private space while you wait';

  @override
  String get flow_guideReflectBody => 'Your reflections stay private to you.';

  @override
  String get flow_guideOpenJournal => 'Open your journal';

  @override
  String get flow_guideWeekTitle => 'It\'s been a week';

  @override
  String flow_guideWeekBody(String name) {
    return 'Your invite to $name has run its week. What would you like to do?';
  }

  @override
  String get flow_guideWeekBodyUnnamed => 'Your invite to your partner has run its week. What would you like to do?';

  @override
  String get flow_guideKeepWaiting => 'Keep waiting';

  @override
  String get flow_guideSendNew => 'Send a new invite';

  @override
  String get flow_guideSendNewHelper => 'Send it to the same number or a different one.';

  @override
  String get flow_guideOnMyOwn => 'Use Attune on my own for now';

  @override
  String flow_day30(String name) {
    return 'Want to send $name a new invite?';
  }

  @override
  String get flow_day30Unnamed => 'Want to send your partner a new invite?';

  @override
  String get flow_day30Dismiss => 'Dismiss';

  @override
  String get flow_r3SendAgain => 'Send again';

  @override
  String flow_invitePartnerNamed(String name) {
    return 'Invite $name';
  }

  @override
  String get aboutUs_title => 'About us';

  @override
  String aboutUs_step(int step, int total) {
    return '$step of $total';
  }

  @override
  String aboutUs_stepSemantics(int step, int total) {
    return 'Question $step of $total';
  }

  @override
  String get aboutUs_skip => 'Skip';

  @override
  String get aboutUs_done => 'Done';

  @override
  String get aboutUs_save => 'Save';

  @override
  String get aboutUs_saving => 'Saving…';

  @override
  String get aboutUs_saved => 'Saved';

  @override
  String get aboutUs_moreAboutBody => 'Either of you can change these. It\'s never used to score or type you.';

  @override
  String aboutUs_moreAboutDraft(String name) {
    return 'Before $name joins, your answers are a draft only you can see. When $name joins, your answers become your shared About us.';
  }

  @override
  String get aboutUs_moreAboutDraftUnnamed => 'Before your partner joins, your answers are a draft only you can see. When your partner joins, your answers become your shared About us.';

  @override
  String get aboutUs_stageQuestion => 'What best describes you two right now?';

  @override
  String get aboutUs_stageDating => 'Dating';

  @override
  String get aboutUs_stageEngaged => 'Engaged';

  @override
  String get aboutUs_stageMarried => 'Married';

  @override
  String get aboutUs_stageOther => 'Something else';

  @override
  String get aboutUs_stageEngagedHelper => 'Planning to marry, including after the knocking and before the wedding.';

  @override
  String get aboutUs_stageMarriedHelper => 'Any kind of marriage: customary, religious or civil.';

  @override
  String get aboutUs_stageWordsLabel => 'In your own words';

  @override
  String get aboutUs_sinceQuestion => 'When did you two get together?';

  @override
  String get aboutUs_sinceWhy => 'So we can remember your anniversary. If you\'re not sure of the exact date, pick one close to something memorable from that time.';

  @override
  String get aboutUs_monthLabel => 'Month';

  @override
  String get aboutUs_yearLabel => 'Year';

  @override
  String get aboutUs_dayLabel => 'Day';

  @override
  String get aboutUs_monthOptional => 'Month (optional)';

  @override
  String get aboutUs_dayOptional => 'Day (optional)';

  @override
  String get aboutUs_notSure => 'Not sure';

  @override
  String get aboutUs_sinceChoose => 'Choose a date';

  @override
  String aboutUs_togetherYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get aboutUs_togetherToday => 'Starting today';

  @override
  String aboutUs_anniversaryIn(String span) {
    return 'Your next anniversary is in $span';
  }

  @override
  String get aboutUs_anniversaryIsToday => 'Your anniversary is today';

  @override
  String get aboutUs_stageCheerDating => 'Getting to know each other is its own adventure.';

  @override
  String get aboutUs_stageCheerEngaged => 'A promise made. Here\'s to the road ahead.';

  @override
  String get aboutUs_stageCheerMarried => 'Two lives, one story. Here\'s to every chapter.';

  @override
  String get aboutUs_stageCheerOther => 'Every relationship is its own story. Yours is too.';

  @override
  String get aboutUs_livingCheerTogether => 'Sharing a home, and all the everyday moments in it.';

  @override
  String get aboutUs_livingCheerNearby => 'Close by, with a little space of your own.';

  @override
  String get aboutUs_livingCheerFar => 'Miles apart, and still close.';

  @override
  String get aboutUs_cheerNew => 'Every story starts somewhere. Here\'s to yours.';

  @override
  String get aboutUs_cheerYears => 'Look how far you\'ve come together.';

  @override
  String get aboutUs_cheerFive => 'Years of choosing each other.';

  @override
  String get aboutUs_cheerDecade => 'A decade and more. That\'s something to celebrate.';

  @override
  String get aboutUs_sinceSuggestions => 'Suggested dates';

  @override
  String get aboutUs_errorFuture => 'That date is in the future.';

  @override
  String get aboutUs_errorNoSuchDate => 'Check the day and month.';

  @override
  String get aboutUs_errorNeedsYear => 'Choose a year.';

  @override
  String get aboutUs_marryQuestion => 'What year did you marry?';

  @override
  String aboutUs_ceremonyN(int n) {
    return 'Ceremony $n';
  }

  @override
  String get aboutUs_ceremonyLabelGroup => 'What kind of ceremony? (optional)';

  @override
  String get aboutUs_labelCustomary => 'Customary';

  @override
  String get aboutUs_labelChurch => 'Church';

  @override
  String get aboutUs_labelMosque => 'Mosque';

  @override
  String get aboutUs_labelCivil => 'Civil';

  @override
  String get aboutUs_labelOther => 'Other';

  @override
  String get aboutUs_addCeremony => 'Had more than one ceremony? Add another';

  @override
  String get aboutUs_removeCeremony => 'Remove this ceremony';

  @override
  String get aboutUs_livingQuestion => 'How do you two live?';

  @override
  String get aboutUs_livingTogether => 'Together';

  @override
  String get aboutUs_livingApartNearby => 'Apart, nearby';

  @override
  String get aboutUs_livingLongDistance => 'Long distance';

  @override
  String get aboutUs_livingWhy => 'So plans, maps and reminders fit how you live.';

  @override
  String get aboutUs_childrenQuestion => 'Are there children in your life together?';

  @override
  String get aboutUs_childrenNo => 'No';

  @override
  String get aboutUs_childrenYes => 'Yes';

  @override
  String get aboutUs_childrenExpecting => 'We\'re expecting';

  @override
  String get aboutUs_childrenPreferNot => 'Prefer not to say';

  @override
  String get aboutUs_childrenWhy => 'So ideas and reminders suit your family.';

  @override
  String get aboutUs_anniversaryQuestion => 'Should we remind you of your anniversary?';

  @override
  String get aboutUs_anniversarySwitch => 'Remind us';

  @override
  String get aboutUs_anniversaryTogether => 'The day you got together';

  @override
  String aboutUs_anniversaryCeremony(String label, String year) {
    return '$label ceremony, $year';
  }

  @override
  String aboutUs_anniversaryCeremonyPlain(String year) {
    return 'Ceremony, $year';
  }

  @override
  String get aboutUs_anniversaryWhatDay => 'What day was it?';

  @override
  String get aboutUs_rowSince => 'Together since';

  @override
  String get aboutUs_rowStage => 'Your relationship';

  @override
  String get aboutUs_rowCeremonies => 'Your ceremonies';

  @override
  String get aboutUs_rowLiving => 'How you live';

  @override
  String get aboutUs_rowChildren => 'Children';

  @override
  String get aboutUs_rowAnniversary => 'Anniversary reminder';

  @override
  String get aboutUs_notAnswered => 'Not answered yet';

  @override
  String get aboutUs_anniversaryOff => 'Off';

  @override
  String aboutUs_ceremonyLine(String label, String year) {
    return '$label, $year';
  }

  @override
  String aboutUs_changedBy(String name) {
    return 'Changed by $name';
  }

  @override
  String get aboutUs_changedByYou => 'Changed by you';

  @override
  String get aboutUs_changedByPartner => 'Changed by your partner';

  @override
  String get aboutUs_footer => 'Either of you can change these. It\'s never used to score or type you.';

  @override
  String aboutUs_readOnlyUntil(String date) {
    return 'You can read this until $date.';
  }

  @override
  String get aboutUs_pendingSync => 'Saved on this phone. It will be shared when you\'re back online.';

  @override
  String get aboutUs_loadFailed => 'We couldn\'t load About us. Check your connection and try again.';

  @override
  String get aboutUs_answerQuestions => 'Answer a few questions';

  @override
  String get aboutUs_rowEditHint => 'Change';

  @override
  String get aboutUs_errorAnniversaryNeedsDay => 'Your anniversary reminder needs the full date. Choose the day, or turn the reminder off first.';

  @override
  String get aboutUs_errorReadOnly => 'About us can\'t be changed right now.';

  @override
  String get aboutUs_errorWordsTooLong => 'Use 40 characters or fewer.';

  @override
  String get aboutUs_cardTitle => 'About us';

  @override
  String aboutUs_cardBody(String name) {
    return 'A few easy questions about you two. Skip any of them. $name sees your answers after joining.';
  }

  @override
  String get aboutUs_cardBodyUnnamed => 'A few easy questions about you two. Skip any of them. Your partner sees your answers after joining.';

  @override
  String aboutUs_chatCardBody(String couple) {
    return 'A few quick answers so plans, reminders and ideas fit $couple.';
  }

  @override
  String get aboutUs_chatCardBodyUnnamed => 'A few quick answers so plans, reminders and ideas fit your relationship.';

  @override
  String get aboutUs_chatCardHidden => 'Hidden. About us stays in Settings, under Your relationship.';

  @override
  String get aboutUs_settingsSubtitle => 'When you got together, where you live and more';

  @override
  String get aboutUs_reminderFollows => 'This reminder follows About us';

  @override
  String get aboutUs_reminderChange => 'Change in About us';

  @override
  String get aboutUs_reminderStopTitle => 'Your anniversary reminder will stop';

  @override
  String get aboutUs_reminderStopBody => 'It follows this ceremony\'s date. It can follow the day you got together instead.';

  @override
  String get aboutUs_reminderStopOff => 'Turn it off';

  @override
  String get aboutUs_reminderOffline => 'We couldn\'t check this reminder. Check your connection and try again.';

  @override
  String get aboutUs_reminderTimes => 'Reminder times and note';

  @override
  String get aboutUs_reminderLocked => 'Its date, title and type follow About us.';

  @override
  String get aboutUs_anniversaryHandMade => 'You already have an anniversary reminder, so we won\'t add another.';

  @override
  String get flow_dormantTitle => 'Welcome to Attune';

  @override
  String get flow_dormantBody => 'Let\'s get you set up.';

  @override
  String get flow_dormantNew => 'I\'m new to Attune';

  @override
  String get flow_dormantUsedBefore => 'Used Attune before on this number? Contact support';

  @override
  String get flow_dormantFailed => 'We couldn\'t reach Attune. Check your connection and try again.';

  @override
  String get flow_dormantTryLater => 'Too many tries. Try again in an hour.';

  @override
  String get flow_dormantExpired => 'That took too long. Enter your number again.';

  @override
  String get flow_freshStartTitle => 'One more code to finish';

  @override
  String flow_freshStartBody(String phone) {
    return 'We\'ll send a new code to $phone.';
  }

  @override
  String get flow_freshStartSend => 'Send code';

  @override
  String get flow_dobSettingsTitle => 'Date of birth';

  @override
  String get flow_dobSettingsSubtitle => 'Only your age is shown, never the date';

  @override
  String flow_dobSettingsAge(int age) {
    return 'Your age: $age';
  }

  @override
  String get flow_dobSettingsNoAge => 'We don\'t have your date of birth yet.';

  @override
  String flow_dobSettingsFixUntil(String date) {
    return 'If it\'s wrong, you can fix it once, until $date.';
  }

  @override
  String get flow_dobSettingsContact => 'To change this, contact support.';

  @override
  String get flow_dobSettingsFix => 'Fix a mistake';

  @override
  String get flow_dobFixTitle => 'Fix your date of birth';

  @override
  String get flow_dobFixSaved => 'Saved.';

  @override
  String get flow_dobSettingsLoadFailed => 'We couldn\'t load this. Check your connection and try again.';

  @override
  String get support_childReportTitle => 'Report a concern about a child';

  @override
  String get support_childReportSubtitle => 'A person on our team reads every report';

  @override
  String get support_childReportBody => 'Tell us what you saw and where. A person on our team reads every report. If a child is in danger right now, call your local emergency number.';

  @override
  String get support_childReportWhere => 'Where did you see it?';

  @override
  String get support_childReportChat => 'Chat';

  @override
  String get support_childReportStories => 'Stories';

  @override
  String get support_childReportOpinions => 'Opinions';

  @override
  String get support_childReportDating => 'Dating';

  @override
  String get support_childReportElsewhere => 'Somewhere else';

  @override
  String get support_childReportDetails => 'What did you see?';

  @override
  String get support_childReportNoScreenshot => 'Please don\'t screenshot, save or forward anything you saw. Tell us where it is, and we\'ll find it.';

  @override
  String support_childReportCount(int count, int max) {
    return '$count of $max';
  }

  @override
  String get support_childReportSend => 'Send report';

  @override
  String get support_childReportThanks => 'Thank you. We\'ve received your report.';

  @override
  String support_childReportLimit(String email) {
    return 'You\'ve sent 5 reports today. To tell us more, email $email.';
  }

  @override
  String get support_childReportFailed => 'We couldn\'t send this. Check your connection and try again.';

  @override
  String get support_childReportDone => 'Done';

  @override
  String get support_childReportTooLong => 'This is too long. Keep it to 2,000 characters or fewer.';

  @override
  String support_childReportInvalid(String email) {
    return 'We couldn\'t send this as written. Make it shorter and try again, or email $email.';
  }

  @override
  String get support_resourcesTitle => 'Support resources';

  @override
  String get support_resourcesIntro => 'If something does not feel safe, these contacts and planning resources may be useful.';

  @override
  String get support_resourcesNoEmergencyService => 'Attune cannot assess an emergency or contact help for you.';

  @override
  String get support_quickExit => 'Quick exit';

  @override
  String get support_quickExitHowTitle => 'How exit now works';

  @override
  String get support_quickExitHow => 'Attune is covered at once. Behind the cover it clears what it keeps on this phone: the home-screen widget and lock-screen plan, saved map tiles and pins, and story pictures. The next time Attune opens, it asks for your Safety PIN if you have set one. On Android, Attune also closes. On an iPhone, swipe up to leave.';

  @override
  String get support_quickExitBody => 'Tap to exit the app and show a neutral screen.';

  @override
  String get support_exitNow => 'Exit now';

  @override
  String get support_notNow => 'Not relevant right now';

  @override
  String support_helpFor(String country) {
    return 'Help for $country';
  }

  @override
  String get support_changeCountry => 'Change';

  @override
  String support_changeCountryLabel(String country) {
    return 'Change country. Now showing $country';
  }

  @override
  String get support_chooseCountry => 'Choose your country to see help near you.';

  @override
  String get support_chooseCountryButton => 'Choose a country';

  @override
  String get support_loading => 'Looking for help near you';

  @override
  String get support_emergencyHeading => 'In an emergency';

  @override
  String get support_anywhereHeading => 'Anywhere in the world';

  @override
  String get support_categoryEmergency => 'Emergency';

  @override
  String get support_categoryDv => 'Domestic abuse';

  @override
  String get support_categoryCrisis => 'Someone to talk to now';

  @override
  String get support_categorySexualAssault => 'Sexual assault';

  @override
  String get support_categorySextortion => 'Threats to share images';

  @override
  String get support_categoryChildSafety => 'A child at risk';

  @override
  String get support_categoryYouth => 'For young people';

  @override
  String get support_categoryLgbtqLegal => 'LGBTQ+ and legal help';

  @override
  String get support_categoryGrief => 'Grief';

  @override
  String get support_categoryPerinatal => 'Pregnancy and after birth';

  @override
  String get support_categoryAddiction => 'Alcohol, drugs and gambling';

  @override
  String get support_categoryFinancialControl => 'Money and control';

  @override
  String get support_notPolice => 'Not the police';

  @override
  String get support_police => 'Police';

  @override
  String support_call(String number) {
    return 'Call $number';
  }

  @override
  String support_text(String number) {
    return 'Text $number';
  }

  @override
  String get support_whatsapp => 'WhatsApp';

  @override
  String get support_website => 'Website';

  @override
  String support_callConfirmTitle(String number) {
    return 'Call $number?';
  }

  @override
  String get support_callConfirmBody => 'Calls may show in your phone\'s call history.';

  @override
  String get support_callConfirmCall => 'Call';

  @override
  String support_textConfirmTitle(String number) {
    return 'Text $number?';
  }

  @override
  String get support_textConfirmBody => 'Messages may stay on your phone.';

  @override
  String support_linkConfirmTitle(String site) {
    return 'Open $site?';
  }

  @override
  String get support_linkConfirmBody => 'It may show in your browser history.';

  @override
  String get support_open => 'Open';

  @override
  String get support_cancel => 'Cancel';

  @override
  String support_unsupported(String country) {
    return 'We don\'t have a checked list for $country yet.';
  }

  @override
  String support_noFocusList(String country) {
    return 'We don\'t have a checked list for this in $country yet.';
  }

  @override
  String get support_findHelpline => 'Find a helpline';

  @override
  String get support_localEmergency => 'In an emergency, call your local emergency number.';

  @override
  String get support_griefTitle => 'Grief support';

  @override
  String get support_youthTitle => 'Support for young people';

  @override
  String get support_writeInJournal => 'Write about it in your journal';

  @override
  String get support_settingsTitle => 'Find support';

  @override
  String get support_settingsSubtitle => 'Helplines for where you are';

  @override
  String get support_cannotOpen => 'That didn\'t open here. Try it from another phone or computer.';

  @override
  String get flow_healingChoiceTitle => 'What happened?';

  @override
  String get flow_healingBreakup => 'A breakup';

  @override
  String get flow_healingLoss => 'Someone I love died';

  @override
  String get support_whatsappConfirmBody => 'The chat may stay in WhatsApp on your phone.';

  @override
  String get support_back => 'Back';

  @override
  String get opinions_filterContactInfo => 'Phone numbers, emails, links and usernames can\'t go in Opinions. They can identify you or someone else. Take it out and post again.';

  @override
  String get opinions_filterSlur => 'This includes a word that attacks people for who they are. Opinions doesn\'t allow it.';

  @override
  String get opinions_filterExplicit => 'Opinions doesn\'t allow sexual content. You can describe what happened without explicit words.';

  @override
  String get opinions_filterQuoted => 'The comment you\'re replying to can\'t be quoted in Opinions. Your own words are fine. Close the reply and post again.';

  @override
  String get opinions_filterPollOption => 'It\'s in one of your poll options.';

  @override
  String get support_needSupportNow => 'Need support now?';

  @override
  String get opinions_reportAtRisk => 'Someone may be at risk';

  @override
  String get opinions_atRiskThanks => 'Thank you. A person on our team will look at this soon. If someone is in danger right now, call your local emergency number.';

  @override
  String get opinions_atRiskSeeNumbers => 'See emergency numbers';

  @override
  String get opinions_atRiskClose => 'Close';

  @override
  String get opinions_reportFailed => 'Couldn\'t send your report. Please try again.';

  @override
  String get opinions_reportSent => 'Thank you. Your report has been sent.';

  @override
  String get opinions_reportSending => 'Sending your report';

  @override
  String get journal_supportCardBody => 'If things feel heavy right now, you don\'t have to carry it alone. Support is here if you want it.';

  @override
  String get journal_supportSeeSupport => 'See support';

  @override
  String get journal_supportNotNow => 'Not now';

  @override
  String get journal_supportPatternsAway => 'Patterns will show here again later';

  @override
  String get journal_supportPatternsAwayBody => 'Your entries are saved and stay private to you.';

  @override
  String get journalPurpose_title => 'What would you like this journal for?';

  @override
  String get journalPurpose_hint => 'Your first entry will start with a question that fits. Nothing here is shared.';

  @override
  String get journalPurpose_understand => 'To understand myself';

  @override
  String get journalPurpose_workThrough => 'To work through something';

  @override
  String get journalPurpose_patterns => 'To notice my patterns';

  @override
  String get journalPurpose_skip => 'Skip';

  @override
  String get journalStart_title => 'Where you\'re starting';

  @override
  String get journalStart_bodyNone => 'A short quiz can give your patterns a place to start. It\'s up to you.';

  @override
  String get journalStart_bodySome => 'From your quizzes.';

  @override
  String get journalStart_lovingOffer => 'What feels loving';

  @override
  String get journalStart_lovingOfferHint => 'Five ratings, under a minute';

  @override
  String get journalStart_attachmentOffer => 'Attachment style';

  @override
  String get journalStart_attachmentOfferHint => '25 questions, about 5 minutes';

  @override
  String journalStart_lovingLine(String ways) {
    return 'What feels loving to you: $ways.';
  }

  @override
  String journalStart_lovingLineLittle(String ways) {
    return 'What feels loving to you, a little: $ways.';
  }

  @override
  String journalStart_attachmentLine(String sentence) {
    return 'How you tend to connect: $sentence';
  }

  @override
  String get journalStart_seeMore => 'See more';

  @override
  String get journalStart_loading => 'Loading where you\'re starting';

  @override
  String get dating_gentleWaitTitle => 'Before you begin';

  @override
  String dating_gentleWaitBody(String endDate, String openDate) {
    return 'Your relationship on Attune ended on $endDate. Dating opens for you on $openDate, when your shared space closes. If you both close it sooner, Dating opens then.';
  }

  @override
  String get dating_gentleWaitNotJudgement => 'This pause is because your relationship ended here. It isn\'t a judgement about you.';

  @override
  String get dating_gentleWaitQuestionsTitle => 'Three questions, just for you';

  @override
  String get dating_gentleWaitQuestionsHint => 'Only you can see these, and nothing is scored.';

  @override
  String get dating_gentleWaitQuestion1 => 'What do you want to carry into your next relationship?';

  @override
  String get dating_gentleWaitQuestion2 => 'What are you hoping for now?';

  @override
  String get dating_gentleWaitQuestion3 => 'How will you know if you need more time?';

  @override
  String dating_gentleWaitAnswerCount(int count, int max) {
    return '$count of $max characters';
  }

  @override
  String get dating_gentleWaitSave => 'Save my answers';

  @override
  String get dating_gentleWaitSaved => 'Your answers are saved.';

  @override
  String get dating_gentleWaitHealing => 'Healing is here if you want it. It\'s there to help, and it\'s never required.';

  @override
  String get dating_gentleWaitSetUp => 'Set up Dating now';

  @override
  String get dating_offline => 'You\'re offline. Dating needs a connection.';

  @override
  String get dating_connectToSave => 'Connect to save this answer.';

  @override
  String get dating_errorGeneric => 'Something went wrong. Try again.';

  @override
  String get dating_retry => 'Retry';

  @override
  String get dating_gentleWaitClear => 'Clear my answers';

  @override
  String get dating_gentleWaitCleared => 'Your answers are cleared.';

  @override
  String get dating_gentleWaitBusy => 'This is taking a little longer than usual. Your answers are still here, so try again in a moment.';

  @override
  String get dating_busy => 'This is taking a little longer than usual. Try again in a moment.';

  @override
  String get dating_gentleWaitClearBusy => 'This is taking a little longer than usual. Try clearing again in a moment.';

  @override
  String dating_gentleWaitBodyNoShortcut(String endDate, String openDate) {
    return 'Your relationship on Attune ended on $endDate. Dating opens for you on $openDate.';
  }

  @override
  String get dating_unlockButton => 'Enter my PIN';

  @override
  String get dating_sectionReverify => 'Confirm it\'s you on this phone to see Dating.';

  @override
  String get dating_gentleWaitNotEligible => 'Dating isn\'t available on this account right now, so your answers weren\'t saved.';

  @override
  String get dating_countryUk => 'the United Kingdom';

  @override
  String dating_countryWithRegions(String country, String regions) {
    return '$country ($regions)';
  }

  @override
  String dating_sectionNotOpen(String country) {
    return 'Dating isn\'t open in $country yet.';
  }

  @override
  String dating_sectionRegionOpenOnly(String regions) {
    return 'Dating is open in $regions for now.';
  }

  @override
  String get dating_tellMe => 'Tell me when it\'s here';

  @override
  String dating_tellMeRegion(String region) {
    return 'Tell me when it\'s open in $region';
  }

  @override
  String get dating_tellMeDone => 'We\'ll let you know. You can turn this off in Settings.';

  @override
  String get dating_tellMeOff => 'Turn this off';

  @override
  String dating_notOpenTitle(String country) {
    return 'Dating isn\'t open in $country yet';
  }

  @override
  String dating_notOpenBody(String countries) {
    return 'Attune opens Dating one country at a time, so we can keep it safe and well looked after. It\'s open in $countries now.';
  }

  @override
  String dating_notOpenRegionTitle(String regions) {
    return 'Dating is open in $regions for now';
  }

  @override
  String get dating_notOpenRegionBody => 'We\'re opening other regions as soon as we can look after them well.';

  @override
  String get dating_justForMe => 'Use Attune just for me';

  @override
  String get dating_sectionNotStarted => 'Meet a few people a day. Only when it\'s mutual.';

  @override
  String get dating_sectionFinish => 'Finish setting up Dating';

  @override
  String dating_sectionFirstDrop(String date, String time) {
    return 'Your first introductions arrive $date at $time.';
  }

  @override
  String get dating_sectionActive => 'Dating is on. Your introductions will show here.';

  @override
  String get dating_sectionPaused => 'Dating is paused. Nobody new sees you.';

  @override
  String get dating_resume => 'Resume';

  @override
  String get dating_sectionPausedRelationship => 'Dating is paused while you have a shared space on Attune.';

  @override
  String dating_sectionSameGenderNote(String country) {
    return 'Introductions between people of the same gender aren\'t available in $country now. We\'ve removed that choice from your profile.';
  }

  @override
  String get dating_why => 'Why?';

  @override
  String dating_whyBody(String country) {
    return 'In $country, relationships between people of the same gender can carry legal risk, and people have been targeted through dating apps, including by people they know. Until we can protect people properly here, Attune only introduces men and women to each other. Nothing you choose here is stored unless you continue. We\'ll look at this again after legal advice and talking with local groups.';
  }

  @override
  String get dating_close => 'Close';

  @override
  String get dating_chooseAgain => 'Choose again';

  @override
  String get dating_sectionAway => 'Dating is hidden while you\'re away.';

  @override
  String get dating_sectionRestricted => 'Your Dating account is restricted. The rest of Attune works as usual.';

  @override
  String get dating_sectionHold => 'Your Dating profile is paused while we look into something.';

  @override
  String get dating_sectionAgeReview => 'We need to confirm your age before you can use Dating.';

  @override
  String get dating_sectionUnavailable => 'Dating isn\'t available on this account right now.';

  @override
  String get dating_sectionLockedLabel => 'Dating, locked';

  @override
  String get dating_settingsTitle => 'Dating settings';

  @override
  String get dating_settingsNotice => 'Tell me when Dating opens';

  @override
  String get dating_settingsClearReflection => 'Clear my answers to the three questions';

  @override
  String get dating_errorPathNotDating => 'Choose Dating in How you use Attune to carry on.';

  @override
  String get dating_openHowYouUse => 'How you use Attune';

  @override
  String get dating_errorResumeGates => 'Dating can\'t resume on this account right now.';

  @override
  String get dating_errorConsent => 'Agree to Dating\'s terms again to carry on.';

  @override
  String get dating_errorIncomplete => 'Finish setting up Dating first.';

  @override
  String get dating_errorRateLimited => 'You\'ve done this a lot today. Try again tomorrow.';

  @override
  String get dating_region_gh_af => 'Ahafo';

  @override
  String get dating_region_gh_ah => 'Ashanti';

  @override
  String get dating_region_gh_bo => 'Bono';

  @override
  String get dating_region_gh_be => 'Bono East';

  @override
  String get dating_region_gh_cp => 'Central';

  @override
  String get dating_region_gh_ep => 'Eastern';

  @override
  String get dating_region_gh_aa => 'Greater Accra';

  @override
  String get dating_region_gh_ne => 'North East';

  @override
  String get dating_region_gh_np => 'Northern';

  @override
  String get dating_region_gh_ot => 'Oti';

  @override
  String get dating_region_gh_sv => 'Savannah';

  @override
  String get dating_region_gh_ue => 'Upper East';

  @override
  String get dating_region_gh_uw => 'Upper West';

  @override
  String get dating_region_gh_tv => 'Volta';

  @override
  String get dating_region_gh_wp => 'Western';

  @override
  String get dating_region_gh_wn => 'Western North';

  @override
  String get dating_side_gh_accra => 'Accra';

  @override
  String get dating_side_gh_tema => 'Tema and Ashaiman';

  @override
  String get dating_side_gh_kumasi => 'Kumasi';

  @override
  String get dating_side_gh_outside_kumasi => 'Outside Kumasi';

  @override
  String get dating_region_gb_tlc => 'North East';

  @override
  String get dating_region_gb_tld => 'North West';

  @override
  String get dating_region_gb_tle => 'Yorkshire and the Humber';

  @override
  String get dating_region_gb_tlf => 'East Midlands';

  @override
  String get dating_region_gb_tlg => 'West Midlands';

  @override
  String get dating_region_gb_tlh => 'East of England';

  @override
  String get dating_region_gb_tli => 'London';

  @override
  String get dating_region_gb_tlj => 'South East';

  @override
  String get dating_region_gb_tlk => 'South West';

  @override
  String get dating_region_gb_tll => 'Wales';

  @override
  String get dating_region_gb_tlm => 'Scotland';

  @override
  String get dating_region_gb_tln => 'Northern Ireland';

  @override
  String get dating_noticeNotEligible => 'We can\'t set this up on this account.';

  @override
  String get dating_faith_christian => 'Christian';

  @override
  String get dating_faith_muslim => 'Muslim';

  @override
  String get dating_faith_traditional => 'Traditional';

  @override
  String get dating_faith_hindu => 'Hindu';

  @override
  String get dating_faith_sikh => 'Sikh';

  @override
  String get dating_faith_jewish => 'Jewish';

  @override
  String get dating_faith_buddhist => 'Buddhist';

  @override
  String get dating_faith_other => 'Other';

  @override
  String get dating_faith_none => 'None';

  @override
  String get dating_faith_prefer_not_to_say => 'Prefer not to say';

  @override
  String get dating_denomination_catholic => 'Catholic';

  @override
  String get dating_denomination_anglican => 'Anglican';

  @override
  String get dating_denomination_methodist => 'Methodist';

  @override
  String get dating_denomination_presbyterian => 'Presbyterian';

  @override
  String get dating_denomination_pentecostal_charismatic => 'Pentecostal or Charismatic';

  @override
  String get dating_denomination_seventh_day_adventist => 'Seventh-day Adventist';

  @override
  String get dating_denomination_other_christian => 'Other Christian';

  @override
  String get dating_denomination_church_of_england_anglican => 'Church of England or Anglican';

  @override
  String get dating_denomination_orthodox => 'Orthodox';

  @override
  String dating_stepOf(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get dating_skip => 'Skip';

  @override
  String get dating_continue => 'Continue';

  @override
  String get dating_notAvailableHere => 'This choice isn\'t available here.';

  @override
  String get dating_contactFilter => 'Contact details can\'t go on your profile. You can swap them in a chat when you\'re both ready.';

  @override
  String get dating_kindnessFilter => 'Please rephrase this so it\'s kind to everyone.';

  @override
  String get dating_countryChangeLimited => 'You can change your Dating country once every 30 days.';

  @override
  String get dating_howTitle => 'How Dating works';

  @override
  String get dating_how1 => 'Up to 3 introductions a day, at a time you choose.';

  @override
  String get dating_how2 => 'Saying \'Interested\' is private. You only match when you\'re both interested.';

  @override
  String get dating_how3 => 'Dating chats are separate from the rest of Attune. Phone numbers stay hidden until you both choose to swap.';

  @override
  String get dating_how4 => 'Before your first introduction, a short video selfie checks your age and that your photos are you. The video is deleted straight away.';

  @override
  String get dating_how5 => 'You\'ll add at least 2 photos and answer 2 short questions.';

  @override
  String dating_how6(String date) {
    return 'Your first introductions can arrive from $date.';
  }

  @override
  String dating_how7(String countries) {
    return 'Dating is open in $countries.';
  }

  @override
  String get dating_how8 => 'Setting up uses about 15 MB of data, mostly for the video check.';

  @override
  String get dating_setUpLater => 'Set up later';

  @override
  String get dating_justMeDone => 'You\'re on \'Just for me\'.';

  @override
  String get dating_undo => 'Undo';

  @override
  String get dating_lookingTitle => 'What are you looking for?';

  @override
  String get dating_intentMarriage => 'Marriage';

  @override
  String get dating_intentCommitted => 'A committed relationship';

  @override
  String get dating_intentCompanionship => 'Companionship, at my own pace';

  @override
  String get dating_intentNotSure => 'Not sure yet';

  @override
  String get dating_timelineQ => 'When would you like to marry?';

  @override
  String get dating_timelineSoon => 'In the next year or two';

  @override
  String get dating_timelineFew => 'In a few years';

  @override
  String get dating_timelineNone => 'No set time';

  @override
  String get dating_timelineShow => 'Show this on my profile';

  @override
  String get dating_attestation => 'I\'m not married in any form (customary, religious or civil), I\'m not separated from a spouse, and I\'m not in a relationship.';

  @override
  String get dating_attestationHelper => 'Dating on Attune is for people who are free to start a relationship.';

  @override
  String get dating_attestationError => 'Please confirm you\'re free to start a relationship.';

  @override
  String get dating_separatedLink => 'I\'m separated but not divorced';

  @override
  String get dating_separatedSheet => 'Dating isn\'t open to you yet. Once your divorce is final, you\'re welcome here. Attune just for me is open to you now.';

  @override
  String get dating_marriedBefore => 'Married before? (optional)';

  @override
  String get dating_maritalNever => 'Never';

  @override
  String get dating_maritalDivorced => 'Divorced';

  @override
  String get dating_maritalWidowed => 'Widowed';

  @override
  String get dating_maritalShow => 'Show on my profile';

  @override
  String get dating_whereTitle => 'Where are you?';

  @override
  String get dating_countryLabel => 'Country';

  @override
  String get dating_regionLabel => 'Region';

  @override
  String get dating_countryNotListed => 'My country isn\'t listed';

  @override
  String dating_regionClosed(String regions) {
    return 'Dating is open in $regions for now. We\'re opening other regions as soon as we can look after them well.';
  }

  @override
  String dating_sideLabel(String region) {
    return 'Which side of $region? (optional)';
  }

  @override
  String get dating_sideEither => 'Either side';

  @override
  String get dating_scopeQ => 'How far would you like to meet people?';

  @override
  String get dating_scopeSide => 'My side';

  @override
  String get dating_scopeRegion => 'My region';

  @override
  String dating_scopeCountry(String country) {
    return 'Anywhere in $country';
  }

  @override
  String get dating_abroadRow => 'Also open to people in other countries';

  @override
  String get dating_abroadDisabled => 'Available once you\'re verified and your account is 14 days old.';

  @override
  String get dating_whereHelper => 'We never use your exact location. Others see your region only.';

  @override
  String get dating_search => 'Search';

  @override
  String get dating_choose => 'Choose';

  @override
  String get dating_privacyTitle => 'Your answers stay private';

  @override
  String get dating_privacyWhyHead => 'Why we ask';

  @override
  String get dating_privacyWhoHead => 'Who sees what';

  @override
  String get dating_privacyNeverHead => 'What we never do';

  @override
  String get dating_privacyProtectedHead => 'How it\'s protected';

  @override
  String get dating_privacyLeavingHead => 'Leaving';

  @override
  String get dating_privacyWhy => 'The next questions are about you and who you\'d like to meet. We use your answers only to introduce you to people who\'d like to meet you too.';

  @override
  String get dating_privacyWho => 'Nobody ever sees who you\'d like to meet. Your gender, faith and marriage history appear on your profile only if you choose. We never collect your exact location.';

  @override
  String get dating_privacyNever => 'Nothing from your journal, quizzes or Healing is used to introduce you. Your answers are never used for ads, never sold, and never read by AI.';

  @override
  String get dating_privacyProtected => 'These answers are stored encrypted. The people who review reports can\'t see them.';

  @override
  String get dating_privacyLeaving => 'You can leave Dating at any time, and these answers are deleted.';

  @override
  String get dating_privacyConsent => 'I agree that Attune can use my answers about my gender and who I\'d like to meet to introduce me.';

  @override
  String get dating_datingTerms => 'Dating terms';

  @override
  String get dating_privacyNotice => 'Privacy notice';

  @override
  String get dating_agreeContinue => 'Agree and continue';

  @override
  String get dating_youTitle => 'Which best describes you?';

  @override
  String get dating_identityWoman => 'Woman';

  @override
  String get dating_identityMan => 'Man';

  @override
  String get dating_identityNonBinary => 'Non-binary';

  @override
  String get dating_moreSpecific => 'Add something more specific';

  @override
  String get dating_specificTransWoman => 'Trans woman';

  @override
  String get dating_specificTransMan => 'Trans man';

  @override
  String get dating_specificGenderfluid => 'Genderfluid';

  @override
  String get dating_specificGenderqueer => 'Genderqueer';

  @override
  String get dating_specificAgender => 'Agender';

  @override
  String get dating_specificIntersex => 'Intersex';

  @override
  String get dating_specificOwnWords => 'In my own words';

  @override
  String get dating_specificInvalid => 'Use letters, spaces and hyphens only, up to 30.';

  @override
  String get dating_nbPoolsQ => 'Should we also introduce you to people looking for:';

  @override
  String get dating_poolWomen => 'Women';

  @override
  String get dating_poolMen => 'Men';

  @override
  String get dating_nbPoolsHelper => 'People open to everyone can always be introduced to you.';

  @override
  String get dating_pronouns => 'Pronouns (optional)';

  @override
  String get dating_genderShow => 'Show my gender on my profile';

  @override
  String get dating_youHelper => 'We use this only to introduce you to people who want to meet someone like you.';

  @override
  String dating_offCountryLine(String country) {
    return 'In $country, Dating introduces men and women to each other for now. If neither of these fits you, Dating can\'t introduce you safely here yet.';
  }

  @override
  String get dating_supportForYou => 'Support for you';

  @override
  String get dating_meetTitle => 'Who would you like to meet?';

  @override
  String get dating_seekMen => 'Men';

  @override
  String get dating_seekWomen => 'Women';

  @override
  String get dating_seekEveryone => 'Everyone';

  @override
  String get dating_meetPrivate => 'Only you can see this. It\'s never on your profile.';

  @override
  String get dating_offMeetMen => 'You\'ll be introduced to men.';

  @override
  String get dating_offMeetWomen => 'You\'ll be introduced to women.';

  @override
  String dating_offMeetLine(String country) {
    return 'In $country, Attune introduces men and women to each other for now.';
  }

  @override
  String dating_ages(int min, int max) {
    return 'Ages $min to $max';
  }

  @override
  String dating_agesYoungest(int age) {
    return 'Youngest $age';
  }

  @override
  String dating_agesOldest(int age) {
    return 'Oldest $age';
  }

  @override
  String get dating_noteTitle => 'Before you save this';

  @override
  String dating_notePhone(String country) {
    return 'Your phone number is from $country, where relationships between people of the same gender can carry legal risk, and people have been targeted through dating apps, including by people they know.';
  }

  @override
  String get dating_noteThen => 'Attune never shows who you\'d like to meet, never shows distance, and keeps Dating out of your notifications. You can also set a PIN, use a plain app icon, and leave Dating at any time to delete these answers.';

  @override
  String get dating_noteSave => 'Save';

  @override
  String get dating_noteSetPin => 'Set a PIN first';

  @override
  String get dating_noteBack => 'Go back';

  @override
  String get dating_childrenTitle => 'Children';

  @override
  String get dating_childrenHaveQ => 'Do you have children?';

  @override
  String get dating_yes => 'Yes';

  @override
  String get dating_no => 'No';

  @override
  String get dating_childrenWantQ => 'Do you want children (or more children)?';

  @override
  String get dating_openToIt => 'Open to it';

  @override
  String get dating_childrenMustMatch => 'Only introduce me to people whose answer fits mine';

  @override
  String get dating_childrenExcludeParents => 'I\'d rather not meet people who have children';

  @override
  String get dating_childrenHelper => 'We never ask for your children\'s names or ages, and photos with children can\'t be used.';

  @override
  String get dating_faithTitle => 'Faith';

  @override
  String get dating_optional => 'Optional';

  @override
  String get dating_denomination => 'Denomination (optional)';

  @override
  String get dating_importanceQ => 'How much does sharing a faith matter to you?';

  @override
  String get dating_importanceNo => 'It doesn\'t matter';

  @override
  String get dating_importanceNice => 'Nice if we share';

  @override
  String get dating_importanceMust => 'We must share it';

  @override
  String get dating_faithShow => 'Show my faith on my profile';

  @override
  String get dating_faithConsent => 'Faith is sensitive information. I agree that Attune can use it to introduce me.';

  @override
  String get dating_faithConsentError => 'Please agree, or choose Skip.';

  @override
  String get dating_agesYoungestLabel => 'Youngest';

  @override
  String get dating_agesOldestLabel => 'Oldest';

  @override
  String get dating_photosTitle => 'Add your photos';

  @override
  String get dating_photosBody => 'Add 2 to 6 photos. Clear, recent photos of just you work best.';

  @override
  String get dating_photoAdd => 'Add photo';

  @override
  String dating_photoPreparing(int n) {
    return 'Preparing photo $n…';
  }

  @override
  String dating_photoUploading(int n) {
    return 'Uploading photo $n…';
  }

  @override
  String get dating_photoChecking => 'Checking…';

  @override
  String get dating_photoReady => 'Ready';

  @override
  String get dating_photoReview => 'Needs a person to check it. That usually takes less than a day.';

  @override
  String dating_photoFaceUnclear(int n) {
    return 'Photo $n: we couldn\'t see your face clearly.';
  }

  @override
  String dating_photoTooSmall(int n) {
    return 'Photo $n is too small.';
  }

  @override
  String dating_photoChild(int n) {
    return 'Photo $n: photos with children can\'t be used on Dating. Crop to just you?';
  }

  @override
  String get dating_photoCrop => 'Crop';

  @override
  String dating_photoCantUse(int n) {
    return 'Photo $n can\'t be used.';
  }

  @override
  String dating_photoFailed(int n) {
    return 'Photo $n didn\'t upload. Try again.';
  }

  @override
  String dating_photoSlot(int n, String state) {
    return 'Photo $n of 6, $state';
  }

  @override
  String get dating_photoMoveEarlier => 'Move earlier';

  @override
  String get dating_photoMoveLater => 'Move later';

  @override
  String get dating_photoRemove => 'Remove';

  @override
  String get dating_photoReplace => 'Replace';

  @override
  String get dating_photoCaption => 'Add a caption (only you see it)';

  @override
  String get dating_photoCaptionLabel => 'Caption';

  @override
  String get dating_photoSave => 'Save';

  @override
  String get dating_photosAfterMutual => 'Show my photos only after we\'re both interested';

  @override
  String dating_photosAfterMutualFrom(String date) {
    return 'Available from $date. New accounts show their photos for the first 30 days, which helps stop fake profiles.';
  }

  @override
  String get dating_photosData => 'Each photo uses about 300 KB.';

  @override
  String get dating_photosOffline => 'You\'re offline. Add photos when you\'re connected.';

  @override
  String get dating_promptsTitle => 'A little about you';

  @override
  String get dating_promptsBody => 'Answer 2 of these. Short is fine.';

  @override
  String get dating_prompt_perfect_sunday => 'A perfect Sunday for me looks like…';

  @override
  String get dating_prompt_feel_at_home => 'I feel most at home when…';

  @override
  String get dating_prompt_friends_say => 'My friends would say I\'m…';

  @override
  String get dating_prompt_looking_for => 'I\'m looking for someone who…';

  @override
  String get dating_prompt_small_thing => 'A small thing that makes my day…';

  @override
  String get dating_prompt_win_me_over => 'The way to win me over is…';

  @override
  String get dating_prompt_learning_to => 'I\'m learning to…';

  @override
  String get dating_prompt_family_describe => 'My family would describe me as…';

  @override
  String get dating_prompt_place_love => 'A kind of place I love spending time…';

  @override
  String get dating_prompt_ask_me_about => 'Ask me about…';

  @override
  String get dating_promptTooShort => 'At least 10 characters.';

  @override
  String dating_photoPickFailed(int n) {
    return 'Photo $n: your photos couldn\'t be opened. Check that Attune can use them in Settings, then try again.';
  }

  @override
  String dating_photoCropFailed(int n) {
    return 'Photo $n couldn\'t be cropped. Try again.';
  }

  @override
  String get dating_textInvisible => 'Some emoji and symbols can\'t be used here. Try taking them out.';

  @override
  String get dating_promptNeedsWords => 'Add a few words, not just emoji or symbols.';

  @override
  String get dating_verifyTitle => 'Verify it\'s you';

  @override
  String get dating_verifyBody => 'A short video selfie checks that you\'re a real person, that your photos are you, and that you\'re over 18. The video is deleted at once. We keep only whether it passed.';

  @override
  String get dating_previewTitle => 'This is what others see';

  @override
  String get dating_previewNever => 'Never shown: who you\'d like to meet, your exact location, your date of birth.';

  @override
  String get dating_previewUnavailable => 'Your preview can\'t be shown right now.';

  @override
  String get dating_tryAgain => 'Try again';

  @override
  String get dating_nameLabel => 'First name';

  @override
  String get dating_nameHelper => 'Use your first name or what friends call you.';

  @override
  String get dating_nameInvalid => 'Use 1 to 30 characters.';

  @override
  String get dating_save => 'Save';

  @override
  String get dating_editName => 'Edit first name';

  @override
  String get dating_editLooking => 'Edit what you\'re looking for';

  @override
  String get dating_editWhere => 'Edit where you are';

  @override
  String get dating_editPrompts => 'Edit your answers';

  @override
  String get dating_editChildren => 'Edit children';

  @override
  String get dating_editAbout => 'Edit what you show about yourself';

  @override
  String get dating_editPhotos => 'Edit photos';

  @override
  String get dating_pushDigest => 'Tell me about new introductions and matches, at most once a day.';

  @override
  String get dating_pushTurnOn => 'Turn on';

  @override
  String get dating_pushDigestOn => 'We\'ll tell you about new introductions and matches, at most once a day.';

  @override
  String get dating_pushMessages => 'Tell me when someone messages me';

  @override
  String dating_cardHeading(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_cardMarriage => 'Looking for marriage';

  @override
  String get dating_cardMarriageSoon => 'Looking for marriage, in the next year or two';

  @override
  String get dating_cardMarriageFew => 'Looking for marriage, in a few years';

  @override
  String get dating_cardMarriageNone => 'Looking for marriage, with no set time';

  @override
  String get dating_cardCommitted => 'Looking for a committed relationship';

  @override
  String get dating_cardCompanionship => 'Looking for companionship, at a comfortable pace';

  @override
  String get dating_cardNotSure => 'Not sure yet';

  @override
  String get dating_cardHasChildren => 'Has children';

  @override
  String get dating_cardNoChildren => 'No children';

  @override
  String get dating_cardWantsChildren => 'Wants children';

  @override
  String get dating_cardNoWantChildren => 'Doesn\'t want children';

  @override
  String get dating_cardOpenChildren => 'Open to children';

  @override
  String get dating_cardPhotosLater => 'Photos appear after you\'re both interested.';

  @override
  String get dating_cardShowPhotos => 'Show photos (about 1 MB)';

  @override
  String dating_cardPhoto(int n, int count) {
    return 'Photo $n of $count';
  }

  @override
  String get dating_readyTitle => 'You\'re all set';

  @override
  String dating_readyFirst(String date, String time) {
    return 'Your first introductions arrive $date at $time.';
  }

  @override
  String get dating_readyChangeTime => 'Change time';

  @override
  String get dating_readyTimeTitle => 'Pick a time when you have a few quiet minutes.';

  @override
  String get dating_readyWhile => 'While you wait';

  @override
  String get dating_readyJournal => 'Write in your journal';

  @override
  String get dating_readySharedQ => 'Does anyone else use this phone?';

  @override
  String get dating_readyLock => 'Lock Dating with your PIN';

  @override
  String get dating_readyEveryOpen => 'Ask for my PIN every time Attune opens';

  @override
  String get dating_done => 'Done';

  @override
  String get dating_readyGates => 'We still need to check it\'s you before introductions start.';

  @override
  String get dating_editFaith => 'Edit faith';

  @override
  String get dating_editMarital => 'Edit marital status';

  @override
  String dating_cardPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get dating_settingsTime => 'Introduction time';

  @override
  String get dating_settingsWho => 'Who I\'d like to meet';

  @override
  String get dating_settingsAges => 'Ages';

  @override
  String dating_settingsAgesValue(int min, int max) {
    return '$min to $max';
  }

  @override
  String get dating_settingsHowFar => 'How far';

  @override
  String get dating_settingsPhotosAfter => 'Photos after mutual interest';

  @override
  String get dating_settingsDataSaver => 'Data saver';

  @override
  String get dating_settingsDataSaverSub => 'Show photos only when I tap';

  @override
  String get dating_settingsNotifications => 'Notifications';

  @override
  String get dating_settingsPause => 'Pause Dating';

  @override
  String get dating_pausedLine => 'Dating is paused. Nobody new sees you, and your conversations stay open.';

  @override
  String get dating_settingsResume => 'Resume Dating';

  @override
  String get dating_settingsLeave => 'Leave Dating and delete my data';

  @override
  String get dating_leaveTitle => 'Leave Dating?';

  @override
  String get dating_leaveNow => 'Deleted now: your Dating profile, photos, prompts, who you\'d like to meet, your gender and faith answers, your settings and your private notes.';

  @override
  String get dating_leave30 => 'Kept for 30 days, then deleted: your conversations, so either of you can still report a problem.';

  @override
  String get dating_leaveSafety => 'Kept for safety, for up to 2 years, only if your account is restricted or you\'ve blocked someone: a code made from your phone number, never the number itself.';

  @override
  String get dating_leaveRecord => 'Kept as a record: when you agreed to Dating\'s terms and when you left.';

  @override
  String get dating_leaveKeepList => 'Keep my \'Never introduce me\' list in case I come back. It holds codes, not numbers.';

  @override
  String get dating_leaveConfirm => 'Leave and delete';

  @override
  String get dating_leavePause => 'Pause instead';

  @override
  String get dating_leftDone => 'You\'ve left Dating. You can set it up again any time.';

  @override
  String get dating_leftSuspended => 'You\'ve left Dating.';

  @override
  String dating_photoRemoveQ(int n) {
    return 'Remove photo $n?';
  }

  @override
  String get dating_photoRemoveBody => 'It\'s deleted at once. A photo you add later is checked again before anyone sees it.';

  @override
  String get dating_photoKeep => 'Keep it';

  @override
  String get dating_verifyStatusLink => 'See where it is';

  @override
  String get dating_sectionPausedVerification => 'Dating is paused until you verify it\'s you again.';

  @override
  String get dating_capturePromptCloser => 'Move the phone a little closer';

  @override
  String get dating_capturePromptHold => 'Hold still';

  @override
  String get dating_capturePromptDone => 'Done';

  @override
  String get dating_capturePracticeTitle => 'Practice check';

  @override
  String get dating_capturePracticeBody => 'This is a practice check for testing. Nothing is recorded. Pick what the check should answer.';

  @override
  String get dating_captureCancel => 'Cancel';

  @override
  String get dating_verifyTip1 => 'Face a window or a lamp, not away from it.';

  @override
  String get dating_verifyTip2 => 'Take off sunglasses. Glasses are fine without glare.';

  @override
  String get dating_verifyTip3 => 'Hold the phone at eye level.';

  @override
  String get dating_verifyLightWarning => 'This check flashes colours on your screen. If flashing lights affect you, choose \'Check another way\'.';

  @override
  String get dating_verifyConsent => 'I agree that Attune and its verification partner can use my face to check my age and match my photos. Nothing is kept after the check.';

  @override
  String get dating_verifyStart => 'Start video check';

  @override
  String get dating_verifyAnotherWay => 'Check another way';

  @override
  String get dating_verifyAnotherBody => 'You can check with your ID. Or a person can look at two quick photos to check it\'s you (this doesn\'t confirm your age).';

  @override
  String get dating_verifyUseId => 'Check with my ID';

  @override
  String get dating_verifyAskPerson => 'Ask a person to review it';

  @override
  String get dating_verifyResume => 'Let\'s pick up where you left off.';

  @override
  String get dating_verifyVerified => 'You\'re verified.';

  @override
  String get dating_verifyRetry => 'That didn\'t work. Let\'s try again.';

  @override
  String get dating_verifyStillNotWorking => 'Still not working? You can check another way.';

  @override
  String get dating_verifyUnder25 => 'We couldn\'t confirm your age from the video. That\'s common for people under 25. Let\'s check with your ID instead.';

  @override
  String get dating_verifyUncertain => 'The video couldn\'t confirm your age this time. Let\'s check with your ID instead.';

  @override
  String dating_verifyPhotoMismatch(int n) {
    return 'Photo $n doesn\'t look like the video. Change that photo, or ask a person to review it.';
  }

  @override
  String get dating_verifyChangePhoto => 'Change that photo';

  @override
  String get dating_verifyWhichId => 'Which ID do you have?';

  @override
  String get dating_verifyIdThanks => 'Thanks. Most checks finish in a few minutes. Some need a person, which takes up to 24 hours.';

  @override
  String get dating_verifyCheckAgain => 'Check again';

  @override
  String get dating_verifyDobMismatch => 'The date of birth on your ID doesn\'t match the one you gave us. A person will check this within 24 hours.';

  @override
  String get dating_verifyAgeNotConfirmed => 'We couldn\'t confirm your age, so Dating isn\'t available on this account. If you think this is wrong, contact support.';

  @override
  String get dating_verifyFarBelow => 'We need to check a few things on your account. Contact support if you have questions.';

  @override
  String get dating_verifyWaiting => 'A person is checking. This usually takes less than a day. We\'ll show the result here.';

  @override
  String get dating_verifyNetwork => 'That didn\'t go through. Try again.';

  @override
  String get dating_verifyTryAgain => 'Try again';

  @override
  String get dating_verifyUnavailable => 'Checking isn\'t available right now. Try again later.';

  @override
  String get dating_verifyPhotosFirst => 'Add two photos first, then check it\'s you.';

  @override
  String get dating_humanTitle => 'Take two quick photos';

  @override
  String get dating_humanBody => 'Take each photo with your camera. A person checks the photos are you, and the photos are deleted after the check.';

  @override
  String dating_humanTake(int n) {
    return 'Take photo $n';
  }

  @override
  String dating_humanPhotoLabel(int n, String state) {
    return 'Photo $n of 2, $state';
  }

  @override
  String get dating_humanDone => 'Done';

  @override
  String get dating_humanToDo => 'not taken yet';

  @override
  String get dating_humanSend => 'Send for review';

  @override
  String get dating_humanPhotoFailed => 'That photo didn\'t go through. Take it again.';

  @override
  String get dating_gestureThreeFingers => 'Hold up three fingers next to your face';

  @override
  String get dating_gestureLeftEar => 'Touch your left ear';

  @override
  String get dating_gestureThumbsUp => 'Give a thumbs up';

  @override
  String get dating_id_ghana_card => 'Ghana Card';

  @override
  String get dating_id_passport => 'Passport';

  @override
  String get dating_id_uk_driving_licence => 'UK photocard driving licence';

  @override
  String get dating_verifyRateLimited => 'You\'ve started a lot of checks. Try again later.';

  @override
  String get dating_verifyStillChecking => 'We\'re still checking your video. Check again in a moment.';

  @override
  String get dating_verifyAskedForId => 'A person asked to see your ID. Check with your ID next.';

  @override
  String get dating_verifyFixDob => 'Change my date of birth';

  @override
  String get dating_verifyOpenPhotos => 'Go to my photos';

  @override
  String get dating_sectionVerifyingNeutral => 'We\'re checking it\'s you. This usually takes less than a day.';

  @override
  String get dating_verifyAgeConfirmed => 'Your age is confirmed. Now we check it\'s you: a short video, or a person can look at two quick photos.';

  @override
  String get dating_verifyConsentAgain => 'Tick the box to agree to the check, then start again.';

  @override
  String get dating_verifyLightWarningPerson => 'This check flashes colours on your screen. If flashing lights affect you, ask a person to review it instead.';

  @override
  String get dating_reverifyBody => 'Welcome back. Before we show Dating on this phone, please do a quick video check. It\'s how we keep your conversations yours.';

  @override
  String get dating_reverifyRestart => 'You started setting up Dating on another phone. To keep your answers private, start again here.';

  @override
  String get dating_startAgain => 'Start again';

  @override
  String get dating_reverifyRestartKeeps => 'Your \'Never introduce me\' list stays. You can delete it from Leave Dating and delete my data.';

  @override
  String get dating_reverifyRestartWhy => 'This can also happen on the same phone after a problem with the phone or the app.';

  @override
  String get dating_deviceUnavailable => 'We can\'t check this phone right now. Close Attune and open it again. If this keeps happening, contact support.';

  @override
  String get dating_reverifyPhotosElsewhere => 'This check needs two approved photos. You can change your photos on a phone where you already use Dating, or leave Dating and delete your data.';

  @override
  String dating_neverIntroduceKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people from before stay protected. To remove them, leave Dating and delete your data.',
      one: '1 person from before stays protected. To remove this protection, leave Dating and delete your data.',
    );
    return '$_temp0';
  }

  @override
  String get dating_verifyResultPending => 'We\'re still checking. Check again in a moment.';

  @override
  String get dating_humanCameraDenied => 'Attune needs your camera for these photos. Tap Take photo and choose Allow, or allow the camera in your phone\'s Settings.';

  @override
  String get dating_humanCameraBlocked => 'Attune can\'t use your camera right now. To take these photos, allow the camera for Attune in your phone\'s Settings.';

  @override
  String get dating_openSettings => 'Open Settings';

  @override
  String get dating_verifySessionElsewhere => 'A check is already open on another phone. Finish it there, or try again later.';

  @override
  String get dating_cardWhyTitle => 'Why you two were introduced';

  @override
  String get dating_cardChemistry => 'Attune can\'t predict chemistry; meeting is how you find out.';

  @override
  String get dating_reasonMarriageSoon => 'You both said marriage, in the next year or two.';

  @override
  String get dating_reasonMarriageFew => 'You both said marriage, in a few years.';

  @override
  String get dating_reasonMarriageNone => 'You both said marriage, with no set time.';

  @override
  String get dating_reasonSameMarriage => 'You\'re both looking for marriage.';

  @override
  String get dating_reasonSameCommitted => 'You\'re both looking for a committed relationship.';

  @override
  String get dating_reasonSameCompanionship => 'You\'re both looking for companionship, at a comfortable pace.';

  @override
  String get dating_reasonSameNotSure => 'You\'re both still working out what you\'re looking for.';

  @override
  String get dating_reasonCompatible => 'You both want something committed.';

  @override
  String get dating_reasonChildrenYes => 'You both want children.';

  @override
  String get dating_reasonChildrenNo => 'Neither of you wants children.';

  @override
  String get dating_reasonChildrenHave => 'You both have children.';

  @override
  String dating_reasonSameFaith(String faith) {
    return 'You\'re both $faith.';
  }

  @override
  String get dating_reasonFaithMatters => 'Faith matters a lot to you both.';

  @override
  String get dating_reasonFamilyEarly => 'You both want family involved early.';

  @override
  String get dating_reasonFamilyWhenSerious => 'You both want family involved once it\'s serious.';

  @override
  String get dating_reasonFamilyOwn => 'You\'d both make the decision yourselves first.';

  @override
  String dating_reasonSamePlace(String place) {
    return 'You\'re both in $place.';
  }

  @override
  String get dating_reasonAcrossBorders => 'You\'re both open to meeting across borders.';

  @override
  String get dating_todayTitle => 'Today';

  @override
  String dating_todayBeforeDrop(String time) {
    return 'Your introductions arrive at $time.';
  }

  @override
  String dating_todayEmpty(String region) {
    return 'No good fit today. Attune is still small in $region. We\'ll introduce you when there\'s a good fit.';
  }

  @override
  String get dating_todayEmptyNoRegion => 'No good fit today. We\'ll introduce you when there\'s a good fit.';

  @override
  String get dating_todayQueueFull => 'You have introductions waiting. New ones arrive after you\'ve looked at these.';

  @override
  String get dating_todayPausedChats => 'You have 3 conversations going. New introductions start again when one ends or you meet.';

  @override
  String get dating_todayWaiting => 'Still waiting for you';

  @override
  String get dating_todayWiden => 'Widen who I meet';

  @override
  String dating_widenAges(int min, int max) {
    return 'Ages: $min–$max';
  }

  @override
  String dating_widenHowFar(String scope) {
    return 'How far: $scope';
  }

  @override
  String get dating_widenCountry => 'Anywhere in my country';

  @override
  String get dating_cardInterested => 'Interested';

  @override
  String get dating_cardNotForMe => 'Not for me';

  @override
  String dating_cardNoted(String name) {
    return 'Noted. If $name is interested too, you\'ll both see it here.';
  }

  @override
  String get dating_cardNotForMeDone => 'Not for me.';

  @override
  String get dating_cardGone => 'This isn\'t available any more.';

  @override
  String get dating_familyQuestion => 'One more question, if you like: How involved would you like family to be?';

  @override
  String get dating_familyEarly => 'Involved early';

  @override
  String get dating_familyWhenSerious => 'Involved once it\'s serious';

  @override
  String get dating_familyOwn => 'Our decision first';

  @override
  String get dating_familySkip => 'Skip';

  @override
  String dating_quietNote(String region) {
    return 'It\'s quiet in $region right now. Widening your ages or area can help, or you can pause and come back later.';
  }

  @override
  String dating_momentTitle(String name) {
    return 'You and $name are both interested.';
  }

  @override
  String get dating_momentBody => 'There\'s no rush. Say hello when you\'re ready.';

  @override
  String get dating_momentSayHello => 'Say hello';

  @override
  String get dating_momentLater => 'Later';

  @override
  String get dating_sectionOpenToday => 'Open Today';

  @override
  String get dating_quietNoteNoRegion => 'It\'s quiet right now. Widening your ages or area can help, or you can pause and come back later.';

  @override
  String get dating_todayLaterNoTime => 'Your next introductions arrive at the time you chose.';

  @override
  String get dating_todayNothingNew => 'Nothing new right now.';

  @override
  String get dating_cardNotedNoName => 'Noted. If it\'s mutual, you\'ll both see it here.';

  @override
  String get dating_momentTitleNoName => 'You\'re both interested.';

  @override
  String get dating_cardMore => 'More';

  @override
  String dating_cardMoreLabel(String name) {
    return 'More for $name';
  }

  @override
  String get dating_cardBlock => 'Block';

  @override
  String dating_blockRow(String name) {
    return 'Block $name';
  }

  @override
  String dating_blockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String dating_blockBody(String name) {
    return '$name won\'t be told. You won\'t be introduced again, even if $name makes a new account with the same number.';
  }

  @override
  String get dating_blockCancel => 'Cancel';

  @override
  String dating_blockDone(String name) {
    return 'You\'ve blocked $name. $name won\'t be told, and you won\'t be introduced again.';
  }

  @override
  String get dating_cardMoreNoName => 'More options';

  @override
  String get dating_blockRowNoName => 'Block this person';

  @override
  String get dating_blockTitleNoName => 'Block this person?';

  @override
  String get dating_blockBodyNoName => 'This person won\'t be told. You won\'t be introduced again, even if this person makes a new account with the same number.';

  @override
  String get dating_blockDoneNoName => 'You\'ve blocked this person. This person won\'t be told, and you won\'t be introduced again.';

  @override
  String get dating_neverTitle => 'Never introduce me to these numbers';

  @override
  String get dating_neverBody => 'Add a phone number and Attune will never introduce you to the person who uses it, now or later. They\'re never told.';

  @override
  String get dating_neverCode => 'We keep a code made from the number, not the number itself.';

  @override
  String get dating_neverNumber => 'Phone number';

  @override
  String dating_neverCountryCode(String code) {
    return 'Country code $code';
  }

  @override
  String get dating_neverLabel => 'A name only you\'ll see (optional)';

  @override
  String get dating_neverAdd => 'Add';

  @override
  String get dating_neverAdded => 'Added.';

  @override
  String dating_neverRow(String label, String digits) {
    return '$label · ending $digits';
  }

  @override
  String dating_neverRowNoLabel(String digits) {
    return 'Ending $digits';
  }

  @override
  String get dating_neverRemove => 'Remove';

  @override
  String dating_neverRemoveLabel(String row) {
    return 'Remove $row';
  }

  @override
  String get dating_neverCheckNumber => 'Check the number and try again.';

  @override
  String get dating_neverCheckLabel => 'Use up to 20 letters, with no numbers.';

  @override
  String get dating_neverLimit => 'You can add up to 50 numbers.';

  @override
  String dating_neverRowSpoken(String label, String digits) {
    return '$label, ending $digits';
  }

  @override
  String get dating_neverRemoveTitle => 'Remove this number?';

  @override
  String get dating_neverRemoveBody => 'You could be introduced to this person again.';

  @override
  String get dating_neverKeep => 'Keep';

  @override
  String get dating_neverNotNow => 'Numbers can\'t be added right now.';

  @override
  String get dating_neverCountryTitle => 'Country code';

  @override
  String get dating_neverCountrySearch => 'Search by country or code';

  @override
  String get dating_neverCountryNone => 'No country found.';

  @override
  String get dating_abroadTitle => 'Other countries';

  @override
  String get dating_abroadCard => 'Scams often start with someone abroad: a soldier, an oil-rig worker, a crypto \'mentor\'. Never send money to someone you haven\'t met. Cross-border introductions are only with verified people whose accounts are at least 14 days old.';

  @override
  String dating_abroadTurnOn(String country) {
    return 'Turn on for $country';
  }

  @override
  String get dating_abroadNotNow => 'Not now';

  @override
  String get dating_abroadNone => 'No other country is open to you yet.';

  @override
  String get dating_abroadAllOff => 'Turn off every other country';

  @override
  String get dating_abroadAllOffTitle => 'Turn off every other country?';

  @override
  String get dating_abroadAllOffBody => 'You\'ll only be introduced to people in your own country. To turn a country on again, use a phone Dating trusts.';

  @override
  String get dating_abroadAllOffKeep => 'Keep';

  @override
  String get dating_abroadAllOffConfirm => 'Turn off';

  @override
  String get dating_abroadAllOffDone => 'Done. Introductions stay in your own country.';

  @override
  String dating_neverRemoveTitleNamed(String label, String digits) {
    return 'Remove $label, ending $digits?';
  }

  @override
  String dating_neverRemoveTitleNoName(String digits) {
    return 'Remove the number ending $digits?';
  }

  @override
  String get dating_abroadAllOffBodyNotYet => 'You\'ll only be introduced to people in your own country. You can turn a country on again once you\'re verified and your account is 14 days old.';

  @override
  String get dating_chatsTitle => 'Conversations';

  @override
  String get dating_chatsEmpty => 'When you and someone are both interested, your conversation appears here.';

  @override
  String get dating_chatsEnded => 'Ended in the last 30 days';

  @override
  String get dating_chatsNoMessage => 'No messages yet.';

  @override
  String dating_chatsYouSaid(String text) {
    return 'You: $text';
  }

  @override
  String get dating_chatsNew => 'new message';

  @override
  String dating_chatTitle(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_chatTitleNoName => 'Your match';

  @override
  String get dating_chatSafety => 'Safety';

  @override
  String get dating_chatSafetyLabel => 'Safety options for this conversation';

  @override
  String get dating_chatSafetyUnmatch => 'Unmatch';

  @override
  String get dating_chatSafetyResources => 'Safety resources';

  @override
  String get dating_chatComposerHint => 'Write a message';

  @override
  String get dating_chatSend => 'Send';

  @override
  String get dating_chatSending => 'Sending…';

  @override
  String get dating_chatNotSent => 'Not sent. Tap to try again.';

  @override
  String get dating_chatOffline => 'You\'re offline. Your message is still here; send it when you\'re back.';

  @override
  String get dating_chatYou => 'You';

  @override
  String get dating_chatThem => 'Your match';

  @override
  String get dating_chatMaskedLabel => 'hidden contact detail';

  @override
  String get dating_chatMaskedTitle => 'Hidden for now';

  @override
  String get dating_chatMaskedExplain => 'Hidden until you both tap Swap contacts. This keeps your number private while you get to know each other.';

  @override
  String get dating_chatOk => 'OK';

  @override
  String get dating_chatLoadOlder => 'Show earlier messages';

  @override
  String get dating_chatEnded => 'This conversation has ended.';

  @override
  String get dating_chatRestricted => 'You can\'t send messages right now.';

  @override
  String get dating_chatSwap => 'Swap contacts';

  @override
  String dating_chatSwapFrom(String when) {
    return 'Swap contacts (from $when)';
  }

  @override
  String get dating_chatSwapSheetBody => 'When you both tap Swap, phone numbers, emails and usernames in this chat stop being hidden. You can\'t undo it once you\'ve both swapped.';

  @override
  String get dating_chatSwapCard => 'On WhatsApp, Attune can\'t help inside the chat. Sextortion often starts with a video call.';

  @override
  String get dating_chatSwapConfirm => 'Swap';

  @override
  String get dating_chatSwapNotYet => 'Not yet';

  @override
  String dating_chatSwapOffered(String name) {
    return 'You offered to swap. $name hasn\'t yet.';
  }

  @override
  String get dating_chatSwapOfferedNoName => 'You offered to swap. Your match hasn\'t yet.';

  @override
  String get dating_chatSwapCancel => 'Cancel';

  @override
  String dating_chatSwapTheirs(String name) {
    return '$name offered to swap contacts.';
  }

  @override
  String get dating_chatSwapTheirsNoName => 'Your match offered to swap contacts.';

  @override
  String get dating_chatSwapDone => 'Contacts are visible now.';

  @override
  String dating_unmatchTitle(String name) {
    return 'Unmatch $name?';
  }

  @override
  String dating_unmatchBody(String name) {
    return 'You won\'t be introduced again. $name will see that the conversation has ended.';
  }

  @override
  String get dating_unmatchTitleNoName => 'Unmatch this person?';

  @override
  String get dating_unmatchBodyNoName => 'You won\'t be introduced again. This person will see that the conversation has ended.';

  @override
  String get dating_unmatchConfirm => 'Unmatch';

  @override
  String get dating_chatPaused => 'Messages are paused for now. Try again later.';

  @override
  String get dating_chatNotSentFinal => 'Not sent.';

  @override
  String dating_chatCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get dating_chatTooLong => 'This message is over 1,000 characters. Shorten it to send.';

  @override
  String dating_safetySexualPressure(String name) {
    return 'Messages like this can feel like pressure. You don\'t have to reply. You can block or report $name at any time.';
  }

  @override
  String dating_safetyHarassment(String name) {
    return 'Nobody should talk to you like this. You can block or report $name.';
  }

  @override
  String get dating_safetyContactMigration => 'It\'s safer to keep talking here until you\'ve met. Your number stays hidden until you both tap Swap contacts.';

  @override
  String get dating_safetyMeetPrivate => 'For a first meeting, choose a public place and get there and back on your own. Someone who\'s right for you will understand.';

  @override
  String dating_safetyThreat(String number) {
    return 'If someone threatens you, your safety comes first. Keep the messages and report here. If you\'re in danger now, call $number.';
  }

  @override
  String get dating_safetyThreatNoNumber => 'If someone threatens you, your safety comes first. Keep the messages and report here. If you\'re in danger now, call your local emergency number.';

  @override
  String get dating_safetyFinancial => 'Asking for money early is the most common scam pattern. You don\'t owe anyone money, airtime or mobile money to meet. Never send money to someone you haven\'t met.';

  @override
  String dating_safetySextortion(String resource) {
    return 'If someone threatens to share pictures or videos of you: don\'t pay, keep the messages, and report here. You can also contact $resource. This isn\'t your fault.';
  }

  @override
  String get dating_safetySextortionNoResource => 'If someone threatens to share pictures or videos of you: don\'t pay, keep the messages, and report here. Safety resources has people who can help. This isn\'t your fault.';

  @override
  String get dating_safetyChildAccess => 'Questions about someone\'s children this early can be a warning sign. You don\'t have to share anything about your children.';

  @override
  String get dating_safetyDismiss => 'Dismiss';

  @override
  String get dating_cardThisPerson => 'this person';

  @override
  String get dating_guidedTitle => 'Start with a question?';

  @override
  String get dating_guidedAnswer => 'Answer';

  @override
  String get dating_guidedSkip => 'Skip this one';

  @override
  String dating_guidedWaiting(String name) {
    return '$name will see your answer once $name answers too.';
  }

  @override
  String dating_guidedTip(String name) {
    return 'Tip: ask a follow-up about something $name said.';
  }

  @override
  String get dating_guided_good_saturday => 'What does a good Saturday look like for you?';

  @override
  String get dating_guided_food_every_week => 'What\'s a food you could eat every week?';

  @override
  String get dating_guided_looking_forward => 'What are you looking forward to this month?';

  @override
  String get dating_guided_proud_of => 'What\'s something you\'re proud of that people don\'t usually ask about?';

  @override
  String get dating_guided_laugh_with => 'Who do you laugh with most?';

  @override
  String get dating_guided_where_you_grew_up => 'What did you learn from the place you grew up?';

  @override
  String get dating_guided_good_relationship => 'What does a good relationship look like to you, day to day?';

  @override
  String get dating_guided_time_with_family => 'How do you like to spend time with family?';

  @override
  String get dating_guided_before_first_meeting => 'What would you want someone to know before a first meeting?';

  @override
  String get dating_timeboxDay7 => 'Plan a first meet?';

  @override
  String get dating_timeboxNotYet => 'Not yet';

  @override
  String get dating_timeboxDay21 => 'Keep chatting, or close kindly?';

  @override
  String get dating_timeboxKeep => 'Keep chatting';

  @override
  String get dating_closeKindly => 'Close kindly';

  @override
  String get dating_closeKindlyTitle => 'Send this and end the conversation?';

  @override
  String get dating_closeKindlyMessage => 'Thank you for chatting with me. I don\'t think we\'re a match, and I wish you well.';

  @override
  String get dating_closeKindlySend => 'Send and end';

  @override
  String get dating_weMet => 'We met';

  @override
  String get dating_weMetNoted => 'Noted that you met.';

  @override
  String get dating_guidedWaitingNoName => 'Your answer will show once you\'ve both answered.';

  @override
  String get dating_planTitle => 'Plan a meet';

  @override
  String get dating_planCheck1 => 'Meet in a public place you both know.';

  @override
  String get dating_planCheck2 => 'Get there and back on your own.';

  @override
  String get dating_planCheck3 => 'Tell someone you trust where you\'ll be.';

  @override
  String get dating_planCheck4 => 'Keep chatting here until you\'re sure.';

  @override
  String get dating_planCheck5 => 'Never send money to someone you haven\'t met.';

  @override
  String get dating_planWhen => 'When?';

  @override
  String get dating_planPickWhen => 'Choose a date and time';

  @override
  String get dating_planWhere => 'Where?';

  @override
  String get dating_planWhereHint => 'A public place you both know';

  @override
  String get dating_planShare => 'Share my plan';

  @override
  String get dating_planSms => 'Send as text message';

  @override
  String dating_planShareText(String date, String time, String place, String checkin) {
    return 'I\'m meeting someone from Attune on $date at $time at $place. I\'ll check in by $checkin.';
  }

  @override
  String get dating_planCheckOnMe => 'Check on me';

  @override
  String dating_planCheckinSet(String day, String time) {
    return 'Attune will check on you on $day at $time.';
  }

  @override
  String get dating_planCheckinNoPush => 'Attune can\'t send notifications to this phone, so the check-in won\'t reach you here. Use Share my plan to tell someone you trust.';

  @override
  String get dating_planCheckOnMeOffline => 'Check on me needs a connection.';

  @override
  String get dating_planCheckinUnknown => 'Attune couldn\'t check whether a check-in is set. You can still cancel one.';

  @override
  String get dating_planCheckinCancel => 'Cancel the check-in';

  @override
  String get dating_planCheckinInvalid => 'Choose a meet time that\'s still ahead, within the next week.';

  @override
  String get dating_checkinTitle => 'How did it go?';

  @override
  String get dating_checkinOk => 'I\'m OK';

  @override
  String get dating_checkinHelp => 'Get help';

  @override
  String get dating_checkinNotNow => 'Not now';

  @override
  String get dating_checkinHelpTitle => 'Show emergency numbers?';

  @override
  String get dating_checkinHelpShow => 'Show';

  @override
  String get dating_checkinMessageSomeone => 'Message someone you trust';

  @override
  String dating_checkinHelpText(String place) {
    return 'I need help. I\'m at $place. Please call me.';
  }

  @override
  String get dating_checkinHelpTextNoPlace => 'I need help. Please call me.';

  @override
  String get dating_guidedAnswerHint => 'Write your answer';

  @override
  String dating_reportTitle(String name) {
    return 'Report $name';
  }

  @override
  String get dating_reportTitleNoName => 'Report this person';

  @override
  String get dating_report => 'Report';

  @override
  String get dating_reportWhat => 'What happened?';

  @override
  String get dating_reportUnderage => 'They might be under 18';

  @override
  String get dating_reportCsam => 'Sexual content involving a child';

  @override
  String get dating_reportChildSafety => 'Asked about or for access to children';

  @override
  String get dating_reportThreatToLife => 'Threatened to kill or seriously hurt someone';

  @override
  String get dating_reportSextortion => 'Threatening to share images of me';

  @override
  String get dating_reportMoney => 'Asked me for money';

  @override
  String get dating_reportThreats => 'Threatened me';

  @override
  String get dating_reportEntrapment => 'I think it\'s a fake profile set up to trap people';

  @override
  String get dating_reportHarassment => 'Harassing me';

  @override
  String get dating_reportExplicit => 'Sent sexual messages I didn\'t want';

  @override
  String get dating_reportImpersonation => 'Using someone else\'s photos or identity';

  @override
  String get dating_reportMarried => 'Married or in a relationship';

  @override
  String get dating_reportSpam => 'Spam or selling something';

  @override
  String get dating_reportOther => 'Something else';

  @override
  String get dating_reportMore => 'Tell us more (optional)';

  @override
  String dating_reportBlock(String name) {
    return 'Also block $name';
  }

  @override
  String get dating_reportBlockNoName => 'Also block this person';

  @override
  String get dating_reportSend => 'Send report';

  @override
  String get dating_reportOffline => 'You\'re offline. Your report will need a connection; nothing has been sent.';

  @override
  String get dating_reportSentTitle => 'Thanks for telling us';

  @override
  String dating_reportSent(String within, String number) {
    return 'A person reviews every report, and we aim to look at reports like this within $within. If you\'re in danger now, call $number.';
  }

  @override
  String dating_reportSentNoNumber(String within) {
    return 'A person reviews every report, and we aim to look at reports like this within $within. If you\'re in danger now, call your local emergency number.';
  }

  @override
  String dating_reportSentTesting(String number) {
    return 'In testing, reports go to the test review queue. If you\'re in danger now, call $number.';
  }

  @override
  String get dating_reportSentTestingNoNumber => 'In testing, reports go to the test review queue. If you\'re in danger now, call your local emergency number.';

  @override
  String dating_reportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String dating_reportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get dating_reportScam => 'You did the right thing. Scammers are skilled; this isn\'t on you.';

  @override
  String get dating_endedReportLine => 'You can still report a problem for 30 days.';

  @override
  String dating_reportNotBlocked(String name) {
    return 'Your report was sent, but blocking $name didn\'t go through. You can try again later.';
  }

  @override
  String get dating_reportNotBlockedNoName => 'Your report was sent, but blocking this person didn\'t go through. You can try again later.';

  @override
  String dating_reportSentNoTime(String number) {
    return 'Your report is in the review queue. If you\'re in danger now, call $number.';
  }

  @override
  String get dating_reportSentNoTimeNoNumber => 'Your report is in the review queue. If you\'re in danger now, call your local emergency number.';

  @override
  String dating_reportNotBlockedEnded(String name) {
    return 'Your report was sent, but blocking $name didn\'t go through.';
  }

  @override
  String get dating_reportNotBlockedEndedNoName => 'Your report was sent, but blocking this person didn\'t go through.';

  @override
  String dating_reportDanger(String number) {
    return 'If you\'re in danger now, call $number.';
  }

  @override
  String get dating_reportDangerNoNumber => 'If you\'re in danger now, call your local emergency number.';

  @override
  String get dating_restrictedSeeWhy => 'See why';

  @override
  String get dating_restrictedLoading => 'Checking your Dating account.';

  @override
  String get dating_restrictedNone => 'Nothing is restricting your Dating account.';

  @override
  String dating_restrictedAbout(String label) {
    return 'About: $label';
  }

  @override
  String dating_restrictedReason(String label) {
    return 'Reason: $label.';
  }

  @override
  String get dating_restrictedHold => 'Your Dating profile is paused while we look into a report. This isn\'t a decision yet. We aim to finish within 24 hours.';

  @override
  String get dating_restrictedVerifyId => 'Verify with ID';

  @override
  String dating_restrictedUntil(String date) {
    return 'Your Dating account is restricted until $date.';
  }

  @override
  String get dating_restrictedMeans => 'What this means: you can\'t be introduced or send Dating messages until then. The rest of Attune works as usual.';

  @override
  String get dating_restrictedClosed => 'Your Dating account has been closed.';

  @override
  String get dating_appeal => 'Appeal';

  @override
  String get dating_appealHint => 'Tell us what happened';

  @override
  String get dating_appealSend => 'Send appeal';

  @override
  String get dating_appealSent => 'Appeal sent. A different person from the one who made the first decision will look at it within 7 days.';

  @override
  String get dating_appealAccepted => 'Your appeal was accepted. Dating is open again.';

  @override
  String get dating_appealRejected => 'We looked again and the decision stands.';

  @override
  String get dating_reasonUnderage => 'Concerns about age';

  @override
  String get dating_reasonCsam => 'Sexual content involving a child';

  @override
  String get dating_reasonChildSafety => 'The safety of children';

  @override
  String get dating_reasonThreatToLife => 'Threatening to kill or seriously hurt someone';

  @override
  String get dating_reasonSextortion => 'Threatening to share someone\'s images';

  @override
  String get dating_reasonMoney => 'Asking for money';

  @override
  String get dating_reasonThreats => 'Threatening someone';

  @override
  String get dating_reasonEntrapment => 'A profile set up to trap people';

  @override
  String get dating_reasonHarassment => 'Harassment';

  @override
  String get dating_reasonExplicit => 'Sexual messages someone didn\'t want';

  @override
  String get dating_reasonImpersonation => 'Using someone else\'s photos or identity';

  @override
  String get dating_reasonMarried => 'Being married or in a relationship';

  @override
  String get dating_reasonSpam => 'Spam or selling';

  @override
  String get dating_reasonOther => 'Breaking Dating\'s rules';

  @override
  String get dating_appealOnce => 'You can appeal once. Add anything you\'d like us to know before you send it.';

  @override
  String dating_appealCount(int count, int max) {
    return 'Optional. $count of $max characters';
  }

  @override
  String get dating_appealAcceptedPaused => 'Your appeal was accepted. Resume Dating when you\'re ready.';

  @override
  String dating_restrictedVerifyHelp(String email) {
    return 'Verify with ID opens an email to our support team at $email. Attach a photo of an official ID that shows your date of birth.';
  }

  @override
  String dating_restrictedNoMail(String email) {
    return 'No email app opened. You can write to $email.';
  }

  @override
  String get dating_restrictedHoldPlain => 'Your Dating profile is paused while we look into something.';

  @override
  String dating_restrictedIdCode(String code) {
    return 'Include this code in your email: $code';
  }

  @override
  String get dating_unlockCaptureLine => 'Stop recording or sharing your screen to enter your PIN.';

  @override
  String get dating_tripAwayTitle => 'Dating is hidden while you\'re away';

  @override
  String dating_tripAwayBody(String country) {
    return 'While you\'re in $country, your Dating section is hidden on this phone and nobody new is introduced to you. Your conversations are safe and come back when you leave.';
  }

  @override
  String get dating_tripAwayBodyNoPlace => 'While you\'re away, your Dating section is hidden on this phone and nobody new is introduced to you. Your conversations are safe and come back when you leave.';

  @override
  String get dating_tripSameGenderTitle => 'Some introductions are paused while you\'re away';

  @override
  String dating_tripSameGenderBody(String country) {
    return 'While you\'re in $country, introductions between people of the same gender are switched off for you, and the ones you have are hidden on this phone. They come back when you leave.';
  }

  @override
  String get dating_tripSameGenderBodyNoPlace => 'While you\'re away, introductions between people of the same gender are switched off for you, and the ones you have are hidden on this phone. They come back when you leave.';

  @override
  String get dating_tripKeepHidden => 'Keep it hidden';

  @override
  String get dating_tripShowAnyway => 'Show it on this phone anyway';

  @override
  String get dating_tripPause => 'Pause Dating';

  @override
  String get dating_tripSetPin => 'Set a PIN';

  @override
  String get dating_tripMore => 'What this means';

  @override
  String get dating_appealSentTesting => 'Appeal sent. A different person from the one who made the first decision will look at it.';

  @override
  String get appIcon_title => 'App icon';

  @override
  String get appIcon_intro => 'Some people like their apps to look plain. The icon on your home screen changes; Attune works the same.';

  @override
  String get appIcon_attune => 'Attune';

  @override
  String get appIcon_plain => 'Plain';

  @override
  String get appIcon_ios => 'You\'ll see a message when the icon changes.';

  @override
  String get appIcon_android => 'Your phone may close Attune while the icon changes, and the icon may move or leave your home screen. It stays in your app list.';

  @override
  String get appIcon_failed => 'That didn\'t change. Try again.';

  @override
  String get appIcon_unsupported => 'This phone can\'t change Attune\'s icon.';

  @override
  String get dating_readyPlainIcon => 'Some people like their apps to look plain.';

  @override
  String get dating_readyPlainIconButton => 'Choose an app icon';

  @override
  String get dating_linkBecome => 'Become a couple on Attune';

  @override
  String get dating_linkAgreeingTitle => 'What are we agreeing to?';

  @override
  String get dating_linkAgreeingBody => 'Your Dating profiles pause for both of you. You\'ll share a private space for the two of you. Either of you can end it at any time.';

  @override
  String dating_linkKeep(String name) {
    return 'Keep our first messages as a \'How we met\' card (only if $name agrees too)';
  }

  @override
  String dating_linkAsk(String name) {
    return 'Ask $name';
  }

  @override
  String get dating_linkNotNow => 'Not now';

  @override
  String dating_linkAskedYou(String name) {
    return '$name would like to become a couple on Attune.';
  }

  @override
  String get dating_linkSee => 'See what this means';

  @override
  String get dating_linkYes => 'Yes, let\'s';

  @override
  String get dating_linkNotRightNow => 'Not right now';

  @override
  String dating_linkNotReady(String name) {
    return '$name isn\'t ready yet.';
  }

  @override
  String get dating_linkDecided => 'You decided together.';

  @override
  String get dating_linkDecidedBody => 'Your Dating profiles are paused.';

  @override
  String get dating_linkOffline => 'You\'re offline. Nothing has changed yet.';

  @override
  String dating_linkAsked(String name) {
    return 'You\'ve asked $name.';
  }

  @override
  String get dating_linkTakeBack => 'Take it back';

  @override
  String get dating_linkUnavailable => 'This isn\'t possible right now.';

  @override
  String dating_linkMatchedChip(String date) {
    return 'The day you matched: $date';
  }

  @override
  String get dating_linkOfferTitle => 'Delete your Dating profile and preferences?';

  @override
  String get dating_linkOfferBody => 'You can set up Dating again later.';

  @override
  String get dating_linkOfferDelete => 'Delete my Dating data';

  @override
  String get dating_linkOfferKeep => 'Keep for now';

  @override
  String get dating_howWeMetRow => 'How we met';

  @override
  String get dating_howWeMetRowHint => 'Opens your first messages';

  @override
  String get dating_howWeMetIntro => 'Your first messages, as you both saw them.';

  @override
  String get dating_howWeMetYou => 'You';

  @override
  String get dating_howWeMetThem => 'Your partner';

  @override
  String get todos_title => 'To-dos';

  @override
  String get todos_seeAll => 'See all';

  @override
  String get todos_filterMine => 'Mine';

  @override
  String get todos_filterCouple => 'Both of us';

  @override
  String get todos_filterOverdue => 'Overdue';

  @override
  String get todos_assigneeYou => 'You';

  @override
  String get todos_assigneePartner => 'Your partner';

  @override
  String get todos_overdue => 'Overdue';

  @override
  String get todos_emptyMine => 'Nothing on your list';

  @override
  String get todos_emptyCouple => 'No to-dos yet';

  @override
  String get todos_emptyOverdue => 'Nothing overdue';

  @override
  String get todos_emptyDetail => 'Add it in the To-dos category, or give any checklist item an owner or a due date, and it shows here.';

  @override
  String get todos_loading => 'Loading to-dos';

  @override
  String get todos_ticked => 'Ticked off';

  @override
  String get todos_undo => 'Undo';

  @override
  String get todos_alreadyDone => 'Already done. It has moved on.';

  @override
  String get todos_truncated => 'Showing the first 200.';

  @override
  String todos_notDone(String text) {
    return '$text, not done';
  }

  @override
  String get todos_bill => 'Bill';

  @override
  String todos_billSemantics(String text, String date, String plan) {
    return '$text, bill due $date, in $plan';
  }

  @override
  String todos_billOverdueSemantics(String text, String date, String plan) {
    return '$text, bill overdue since $date, in $plan';
  }

  @override
  String get todos_openPlan => 'Open plan';

  @override
  String get todos_changeDue => 'Change due date';

  @override
  String get todos_noDue => 'No due date';

  @override
  String get todos_assignTo => 'Assign to';

  @override
  String get todos_editDetails => 'Edit details';

  @override
  String get todos_assignMe => 'Me';

  @override
  String get todos_assignNoOne => 'No one';

  @override
  String get todos_filterDone => 'Done';

  @override
  String get todos_emptyDone => 'Nothing ticked off in the last 30 days.';

  @override
  String get todos_doneTruncated => 'Older ones stay in their plans.';

  @override
  String todos_done(String text) {
    return '$text, done';
  }

  @override
  String get todos_tickedByYou => 'Ticked by you';

  @override
  String todos_tickedBy(String name) {
    return 'Ticked by $name';
  }

  @override
  String get todos_tickedByPartner => 'Ticked by your partner';

  @override
  String get todos_unticked => 'Unticked';

  @override
  String get todos_yourTurn => 'Your turn';

  @override
  String todos_partnerTurn(String name) {
    return '$name\'s turn';
  }

  @override
  String get todos_filterToday => 'Today';

  @override
  String get todos_filterUpcoming => 'Upcoming';

  @override
  String get todos_emptyToday => 'Nothing due today';

  @override
  String get todos_emptyUpcoming => 'Nothing coming up';

  @override
  String get todos_emptyDatedDetail => 'Give a to-do a due date and it shows here.';

  @override
  String get todos_tomorrow => 'Tomorrow';

  @override
  String get notif_planningSection => 'Planning';

  @override
  String get notif_todoReminders => 'To-do reminders';

  @override
  String get notif_todoRemindersSub => 'One morning reminder on the day a to-do is due.';

  @override
  String get notif_goalNudges => 'Goal nudges';

  @override
  String get notif_goalNudgesSub => 'At most once a week, when a goal falls behind its pace.';

  @override
  String get dictation_dictate => 'Dictate';

  @override
  String get dictation_stop => 'Stop dictating';

  @override
  String get dictation_listening => 'Listening';

  @override
  String get dictation_stopped => 'Stopped dictating';

  @override
  String get dictation_permissionTitle => 'Talk instead of typing';

  @override
  String get dictation_permissionBody => 'Attune turns what you say into text, right where you\'re writing. It listens only while the mic is on and doesn\'t record or keep anything you say. Your phone\'s own speech recognition does the listening, on the phone itself where it can; where it can\'t, your phone may use Apple\'s or Google\'s speech service, as the keyboard\'s own dictation does.';

  @override
  String get dictation_permissionContinue => 'Continue';

  @override
  String get dictation_permissionNotNow => 'Not now';

  @override
  String get dictation_needsPermission => 'Dictation needs the microphone. Tap the mic again when you\'re ready.';

  @override
  String get dictation_needsPermissionInSettings => 'Dictation needs the microphone and speech recognition. You can turn them on in Settings.';

  @override
  String get dictation_openSettings => 'Open settings';

  @override
  String get dictation_unavailable => 'Dictation isn\'t available on this phone.';

  @override
  String get dictation_noSpeech => 'Didn\'t catch that. Try again when you\'re ready.';

  @override
  String get dictation_network => 'Dictation isn\'t available right now. Your text is as you left it.';

  @override
  String get dictation_busy => 'Your phone\'s speech service is busy. Try again in a moment.';

  @override
  String get dictation_voiceMessageRecording => 'Finish your voice message first.';

  @override
  String get dictation_full => 'That\'s as much as fits here.';

  @override
  String get dictation_languageUnavailable => 'Dictation isn\'t available in this language on this phone.';

  @override
  String get dictation_offlineUnavailable => 'Dictation needs your phone\'s offline speech for this language.';

  @override
  String get planningSetup_title => 'Set up your journal';

  @override
  String get planningSetup_skip => 'Skip setup';

  @override
  String get planningSetup_weddingQuestion => 'When\'s the wedding?';

  @override
  String get planningSetup_weddingHint => 'It goes in Events, with a countdown to the day.';

  @override
  String get planningSetup_weddingRow => 'The day';

  @override
  String get planningSetup_visitQuestion => 'When\'s your next visit?';

  @override
  String get planningSetup_visitHint => 'It goes in a plan for the visit, with a countdown.';

  @override
  String get planningSetup_visitRow => 'Next visit';

  @override
  String get planningSetup_chooseDate => 'Choose a date';

  @override
  String get planningSetup_notSure => 'Not sure yet';

  @override
  String get planningSetup_billsQuestion => 'Which bills do you share?';

  @override
  String get planningSetup_billsHint => 'This month\'s bills plan starts with these.';

  @override
  String get planningSetup_billRent => 'Rent';

  @override
  String get planningSetup_billElectricity => 'Electricity';

  @override
  String get planningSetup_billWater => 'Water';

  @override
  String get planningSetup_billInternet => 'Internet';

  @override
  String get planningSetup_billTv => 'TV';

  @override
  String get planningSetup_billOther => 'Something else';

  @override
  String get planningSetup_ideasQuestion => 'What do you like doing on a date?';

  @override
  String get planningSetup_ideasHint => 'They go on a list of date ideas.';

  @override
  String get planningSetup_ideaDinnerOut => 'Dinner out';

  @override
  String get planningSetup_ideaMovies => 'Movies';

  @override
  String get planningSetup_ideaCooking => 'Cooking together';

  @override
  String get planningSetup_ideaWalks => 'Walks';

  @override
  String get planningSetup_ideaLiveMusic => 'Live music';

  @override
  String get planningSetup_ideaGamesNight => 'Games night';

  @override
  String get planningSetup_ideaNewFood => 'Trying new food';

  @override
  String get planningSetup_picksQuestion => 'What\'s on your minds right now?';

  @override
  String get planningSetup_picksHint => 'Choose any. Each one starts a plan.';

  @override
  String get planningSetup_pickTrip => 'A trip';

  @override
  String get planningSetup_pickSaving => 'Saving for something';

  @override
  String get planningSetup_pickMoving => 'Moving house';

  @override
  String get planningSetup_pickWedding => 'Our wedding';

  @override
  String get planningSetup_pickBaby => 'A baby on the way';

  @override
  String get planningSetup_pickTodos => 'Everyday to-dos';

  @override
  String get planningSetup_finish => 'Finish';

  @override
  String get planningSetup_failed => 'Your journal couldn\'t be set up just now. Check your connection and try again.';

  @override
  String get planningSetup_ready => 'Your journal is ready.';

  @override
  String get planningSetup_alreadySetUp => 'Your journal is already set up.';

  @override
  String planningSetup_setUpBy(String name) {
    return '$name set up your journal.';
  }

  @override
  String partnerTicks_one(String name, String task) {
    return '$name ticked off \"$task\".';
  }

  @override
  String partnerTicks_many(String name, int count) {
    return '$name ticked off $count to-dos.';
  }

  @override
  String partnerTicks_oneUnnamed(String task) {
    return 'Your partner ticked off \"$task\".';
  }

  @override
  String partnerTicks_manyUnnamed(int count) {
    return 'Your partner ticked off $count to-dos.';
  }

  @override
  String get partnerTicks_see => 'See';

  @override
  String get planning_errClosed => 'Planning is closed for this relationship.';

  @override
  String get planning_errSignInAgain => 'Please sign in again to keep planning.';

  @override
  String get planning_errRemovedByPartner => 'That was removed by your partner.';

  @override
  String get planning_errPartnerChangedThis => 'Your partner just changed this.';

  @override
  String get planning_errLimitBlocksPerEntry => 'This page is full. Remove a block to add another.';

  @override
  String get planning_errLimitItemsPerBlock => 'This list is full. Start a new list to add more.';

  @override
  String get planning_errLimitCategories => 'You have the most categories allowed. Hide or delete one first.';

  @override
  String get planning_errLimitTextTooLong => 'That text is too long. Split it into two blocks.';

  @override
  String get planning_errLimitPinned => 'You can pin up to 20 plans here. Unpin one to pin this.';

  @override
  String get planning_errLimitTableRows => 'This table is full (500 rows). Start a new table to add more.';

  @override
  String get planning_errLimitContributions => 'This goal is full (5,000 entries). Start a new one to keep going.';

  @override
  String get planning_errHabitDayTaken => 'Already counted for that day.';

  @override
  String get planning_errPickDuplicate => 'That\'s already on the list.';

  @override
  String get planning_errGoalBelowZero => 'That would take this goal below zero. Take back a \"Deducted\" line first.';

  @override
  String get planning_errLimitPhotos => 'A photo block holds 10 photos. Add another photo block.';

  @override
  String get planning_errLimitGeneric => 'That is over the limit. Make it shorter and try again.';

  @override
  String get planning_errInvalidTitle => 'Give it a title (up to 120 characters).';

  @override
  String get planning_errInvalidName => 'Give it a name (up to 40 characters).';

  @override
  String get planning_errInvalidText => 'Write something (up to 500 characters).';

  @override
  String get planning_errInvalidAttribute => 'Some formatting is not supported. Remove it and save again.';

  @override
  String get planning_errInvalidUrl => 'Enter a web address starting with http:// or https://.';

  @override
  String get planning_errInvalidAmount => 'Enter what it was for and an amount like 12.50.';

  @override
  String get planning_errInvalidSplitShare => 'Their share can\'t be more than the amount.';

  @override
  String get planning_errInvalidSplitPct => 'Enter a percentage from 0 to 100';

  @override
  String get planning_errInvalidRepeat => 'A bill can repeat every month only.';

  @override
  String get planning_errInvalidLabel => 'Give it a name (up to 120 characters).';

  @override
  String get planning_errInvalidCurrency => 'Pick a currency.';

  @override
  String get planning_errInvalidColumns => 'Give every column a name (up to 40 characters).';

  @override
  String get planning_errInvalidPhoto => 'That photo couldn\'t be added. Try another one.';

  @override
  String get planning_errInvalidGeneric => 'That could not be saved. Check it and try again.';

  @override
  String get planning_errNetworkError => 'Could not reach Attune. Check your connection and try again.';

  @override
  String get planning_errPlusRequired => 'This is part of Plus.';

  @override
  String get planning_homeSearchTooltip => 'Search plans';

  @override
  String get planning_homeAboutTooltip => 'About the couples journal';

  @override
  String get planning_homeTabPlanning => 'Planning';

  @override
  String get planning_homeTabCalendar => 'Calendar';

  @override
  String get planning_homeLoadingCategories => 'Loading categories';

  @override
  String planning_homeHiddenCount(int count) {
    return 'Hidden ($count)';
  }

  @override
  String get planning_homeNewCategory => 'New category';

  @override
  String get planning_homeSharedTitle => 'Shared by both of you';

  @override
  String get planning_homeSharedBody => 'Everything here is shared: either of you can add, edit or delete any plan, and you both see every change. For thoughts just for you, use your Reflection Journal — only you can see it.';

  @override
  String get planning_homeDoneTitle => 'Done with a plan?';

  @override
  String get planning_homeDoneBody => 'Mark it done, or choose \"Put away gently\" in its menu to archive it quietly — no one is notified, its reminders stop, and Reopen brings it back.';

  @override
  String get planning_homeStartFromIdea => 'Start from an idea';

  @override
  String get planning_homeSuggestedForYou => 'Suggested for you';

  @override
  String get planning_homeMoreIdeas => 'More ideas';

  @override
  String get planning_homeBlankCategory => 'Blank category';

  @override
  String get planning_homeBlankCategoryHint => 'Name it and build its template yourself';

  @override
  String get planning_homeLoadingIdeas => 'Loading ideas';

  @override
  String get planning_homeIdeasError => 'Ideas couldn\'t load. You can still start a blank category.';

  @override
  String get planning_homeOpeningMap => 'Opening the map…';

  @override
  String get planning_newPlanDatesHelp => 'Your dates';

  @override
  String get planning_newPlanWhereTitle => 'Where are you going?';

  @override
  String get planning_newPlanWhenTitle => 'When\'s the day?';

  @override
  String get planning_newPlanCreate => 'Create';

  @override
  String get planning_newPlanNext => 'Next';

  @override
  String get planning_newPlanTitleLabel => 'Title';

  @override
  String get planning_newPlanTitleError => 'Give it a title';

  @override
  String get planning_newPlanUseTemplate => 'Use template';

  @override
  String get planning_newPlanUseTemplatePlus => 'Use template, Plus feature';

  @override
  String get planning_newPlanStartBlank => 'Start blank';

  @override
  String planning_newPlanIdeaPicked(String idea) {
    return 'We\'ll add what $idea is about and things to try to the plan.';
  }

  @override
  String get planning_newPlanBrowseIdeas => 'Need an idea? Browse ideas';

  @override
  String get planning_newPlanDatesKnown => 'I know them';

  @override
  String get planning_newPlanPickDates => 'Pick the dates';

  @override
  String get planning_newPlanDatesLater => 'Not yet';

  @override
  String get planning_newPlanDatesLaterSubtitle => 'Choose them together in the plan';

  @override
  String get planning_newPlanPickDate => 'Pick the date';

  @override
  String get planning_newPlanBudget => 'Budget';

  @override
  String get planning_newPlanDetailMoney => 'How much are you saving toward?';

  @override
  String get planning_newPlanDetailCount => 'What number are you aiming for?';

  @override
  String get planning_newPlanDetailChecklist => 'When do you want it done?';

  @override
  String get planning_newPlanDetailHabit => 'How many times a week?';

  @override
  String get planning_newPlanTarget => 'Target';

  @override
  String get planning_newPlanTargetNumber => 'Target number';

  @override
  String get planning_newPlanSavedSoFar => 'Saved so far';

  @override
  String get planning_newPlanDoneSoFar => 'Done so far';

  @override
  String get planning_newPlanDestination => 'Destination';

  @override
  String get planning_newPlanSearchPlace => 'Search for a place';

  @override
  String get planning_newPlanTheDay => 'The day';

  @override
  String get planning_newPlanWhenLater => 'Not sure yet? Create it now and add the day later.';

  @override
  String get planning_newPlanTargetDate => 'Target date';

  @override
  String get planning_newPlanChooseOne => 'Choose one, or tap Skip';

  @override
  String get planning_newPlanSkip => 'Skip';

  @override
  String planning_newPlanRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get planning_newPlanSelected => 'Selected';

  @override
  String planning_newPlanTimesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times a week',
      one: 'Once a week',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToday => 'Today';

  @override
  String get planning_countdownTomorrow => 'Tomorrow';

  @override
  String get planning_countdownYesterday => 'Yesterday';

  @override
  String planning_countdownDaysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '$count day ago',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days to go',
      one: '$count day to go',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownChooseTitle => 'Count to';

  @override
  String get planning_countdownDateFallback => 'Date';

  @override
  String get planning_countdownSingleDate => 'A single date';

  @override
  String get planning_countdownDateRange => 'A start and an end date';

  @override
  String get planning_countdownRemoveDate => 'Remove the date';

  @override
  String get planning_countdownPartnerChangedCountdown => 'Your partner just changed the countdown. Showing theirs.';

  @override
  String get planning_countdownPartnerChangedDate => 'Your partner just changed this date. Showing theirs.';

  @override
  String get planning_countdownDefaultTitle => 'Countdown';

  @override
  String planning_countdownSemantics(String title, String chip, String line, String days) {
    return 'Countdown, $title. $chip, $line. $days';
  }

  @override
  String planning_countdownDaysGone(int gone, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total days',
      one: '$total day',
    );
    return '$gone of $_temp0 gone.';
  }

  @override
  String planning_countdownDaysTogether(int day, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total days',
      one: '$total day',
    );
    return '$day of $_temp0 together.';
  }

  @override
  String get planning_countdownTogetherNow => 'Together now';

  @override
  String planning_countdownDayOf(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String get planning_countdownAllDaysGone => 'All its days have gone.';

  @override
  String get planning_countdownNoDateYet => 'No date yet';

  @override
  String get planning_countdownPickDate => 'Pick a date';

  @override
  String planning_countdownNoDateSemantics(String title) {
    return 'Countdown, $title. No date yet. Pick a date.';
  }

  @override
  String planning_countdownCountsTo(String title) {
    return 'Counts to: $title';
  }

  @override
  String get planning_countdownAddDateHintPoll => 'Lock a date in the poll and the countdown starts.';

  @override
  String get planning_countdownAddDateHint => 'Add a date to this plan and the countdown starts.';

  @override
  String planning_countdownDayUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToGoCaption => 'to go';

  @override
  String get planning_countdownAgoCaption => 'ago';

  @override
  String planning_countdownSaid(String headline, String line) {
    return 'Countdown. $headline. $line';
  }

  @override
  String get planning_countdownThePoll => 'the poll';

  @override
  String planning_countdownReadyWorks(String range, String couple) {
    return '$range works for $couple';
  }

  @override
  String get planning_countdownLockStarts => 'Lock it in and the countdown starts.';

  @override
  String get planning_countdownPickYourDates => 'Pick your dates';

  @override
  String planning_countdownSuggestDates(String poll) {
    return 'Suggest a few dates in $poll and the countdown starts.';
  }

  @override
  String planning_countdownMarkDates(String poll) {
    return 'Mark the dates that work for you in $poll.';
  }

  @override
  String planning_countdownGoTo(String poll) {
    return 'Go to $poll';
  }

  @override
  String planning_countdownTogetherSemantics(int day, int total) {
    return 'Countdown. Together now. Day $day of $total';
  }

  @override
  String get planning_countdownLockIt => 'Lock it in';

  @override
  String get planning_dateIdea_beach_day_title => 'Beach day';

  @override
  String get planning_dateIdea_beach_day_about => 'A whole day by the water with nowhere else to be. Salt air and sand slow you both down.';

  @override
  String get planning_dateIdea_beach_day_activity1 => 'Pack a picnic and a speaker';

  @override
  String get planning_dateIdea_beach_day_activity2 => 'Build a sandcastle and judge each other\'s';

  @override
  String get planning_dateIdea_beach_day_activity3 => 'Swim, then nap under an umbrella';

  @override
  String get planning_dateIdea_beach_day_activity4 => 'Stay for the sunset';

  @override
  String get planning_dateIdea_hiking_title => 'Hiking';

  @override
  String get planning_dateIdea_hiking_about => 'Pick a trail and walk it side by side. Time on your feet gives you room to talk properly.';

  @override
  String get planning_dateIdea_hiking_activity1 => 'Choose a trail that suits you both';

  @override
  String get planning_dateIdea_hiking_activity2 => 'Bring water and snacks to share';

  @override
  String get planning_dateIdea_hiking_activity3 => 'Stop at the best view for photos';

  @override
  String get planning_dateIdea_hiking_activity4 => 'Swap stories on the way back';

  @override
  String get planning_dateIdea_zoo_title => 'Zoo';

  @override
  String get planning_dateIdea_zoo_about => 'Wander past the animals like kids again. It is easy to laugh together when a monkey steals the show.';

  @override
  String get planning_dateIdea_zoo_activity1 => 'Pick your favourite animal each';

  @override
  String get planning_dateIdea_zoo_activity2 => 'Guess what each animal is thinking';

  @override
  String get planning_dateIdea_zoo_activity3 => 'Share a snack by the pond';

  @override
  String get planning_dateIdea_zoo_activity4 => 'Take a silly photo at the gift shop';

  @override
  String get planning_dateIdea_picnic_in_the_park_title => 'Picnic in the park';

  @override
  String get planning_dateIdea_picnic_in_the_park_about => 'Spread a cloth under a tree and eat slowly. Simple food outside feels like a small holiday.';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity1 => 'Pack food you both love';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity2 => 'Bring a blanket and a ball';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity3 => 'Put your phones away for an hour';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity4 => 'Lie back and name shapes in the clouds';

  @override
  String get planning_dateIdea_sunset_walk_title => 'Sunset walk';

  @override
  String get planning_dateIdea_sunset_walk_about => 'Walk as the day cools and the sky changes colour. It is a gentle way to end the day together.';

  @override
  String get planning_dateIdea_sunset_walk_activity1 => 'Pick a route with a good view';

  @override
  String get planning_dateIdea_sunset_walk_activity2 => 'Hold hands and walk slowly';

  @override
  String get planning_dateIdea_sunset_walk_activity3 => 'Tell each other the best part of your day';

  @override
  String get planning_dateIdea_sunset_walk_activity4 => 'Take one photo of the sky';

  @override
  String get planning_dateIdea_stargazing_title => 'Stargazing';

  @override
  String get planning_dateIdea_stargazing_about => 'Find a dark spot and look up together. Feeling small under the sky makes your talk go deeper.';

  @override
  String get planning_dateIdea_stargazing_activity1 => 'Bring a mat and a light blanket';

  @override
  String get planning_dateIdea_stargazing_activity2 => 'Find the brightest star and name it';

  @override
  String get planning_dateIdea_stargazing_activity3 => 'Share a wish each';

  @override
  String get planning_dateIdea_stargazing_activity4 => 'Stay till you spot a shooting star';

  @override
  String get planning_dateIdea_fishing_title => 'Fishing';

  @override
  String get planning_dateIdea_fishing_about => 'Sit by the water with a line in and no hurry. Quiet waiting is good for easy conversation.';

  @override
  String get planning_dateIdea_fishing_activity1 => 'Pick a calm spot by a river or lake';

  @override
  String get planning_dateIdea_fishing_activity2 => 'Bring snacks and cold drinks';

  @override
  String get planning_dateIdea_fishing_activity3 => 'See who catches the first fish';

  @override
  String get planning_dateIdea_fishing_activity4 => 'Cook the catch if you can';

  @override
  String get planning_dateIdea_botanical_garden_title => 'Botanical garden';

  @override
  String get planning_dateIdea_botanical_garden_about => 'Stroll through paths of flowers and unusual trees. It is calm, pretty and easy on the budget.';

  @override
  String get planning_dateIdea_botanical_garden_activity1 => 'Find the strangest plant you can';

  @override
  String get planning_dateIdea_botanical_garden_activity2 => 'Sit on a bench and people-watch';

  @override
  String get planning_dateIdea_botanical_garden_activity3 => 'Take photos of each other among the flowers';

  @override
  String get planning_dateIdea_botanical_garden_activity4 => 'Pick a plant to grow at home';

  @override
  String get planning_dateIdea_bike_ride_title => 'Bike ride';

  @override
  String get planning_dateIdea_bike_ride_about => 'Cycle somewhere you have never been. Moving side by side keeps you both in the same rhythm.';

  @override
  String get planning_dateIdea_bike_ride_activity1 => 'Plan a loop with a stop for a drink';

  @override
  String get planning_dateIdea_bike_ride_activity2 => 'Race to the next corner';

  @override
  String get planning_dateIdea_bike_ride_activity3 => 'Ride slowly and chat';

  @override
  String get planning_dateIdea_bike_ride_activity4 => 'Stop at a view for a rest';

  @override
  String get planning_dateIdea_sunrise_watch_title => 'Sunrise watch';

  @override
  String get planning_dateIdea_sunrise_watch_about => 'Get up early and watch the day begin together. A quiet start like this stays in your memory.';

  @override
  String get planning_dateIdea_sunrise_watch_activity1 => 'Pick a spot with a clear horizon';

  @override
  String get planning_dateIdea_sunrise_watch_activity2 => 'Bring a warm drink and a blanket';

  @override
  String get planning_dateIdea_sunrise_watch_activity3 => 'Say what you hope for the day';

  @override
  String get planning_dateIdea_sunrise_watch_activity4 => 'Have breakfast afterwards';

  @override
  String get planning_dateIdea_bird_watching_title => 'Bird watching';

  @override
  String get planning_dateIdea_bird_watching_about => 'Slow down and spot birds in a park or garden. Noticing small things together is a calm way to connect.';

  @override
  String get planning_dateIdea_bird_watching_activity1 => 'Bring a notebook to log what you see';

  @override
  String get planning_dateIdea_bird_watching_activity2 => 'Give each bird a funny name';

  @override
  String get planning_dateIdea_bird_watching_activity3 => 'Sit still and listen for calls';

  @override
  String get planning_dateIdea_bird_watching_activity4 => 'Compete for the rarest sighting';

  @override
  String get planning_dateIdea_plant_something_together_title => 'Plant something together';

  @override
  String get planning_dateIdea_plant_something_together_about => 'Plant a seed, a tree or a pot of herbs that you two look after. Watching it grow gives you a shared project.';

  @override
  String get planning_dateIdea_plant_something_together_activity1 => 'Choose a plant you can both enjoy';

  @override
  String get planning_dateIdea_plant_something_together_activity2 => 'Dig and pot it together';

  @override
  String get planning_dateIdea_plant_something_together_activity3 => 'Pick a name for it';

  @override
  String get planning_dateIdea_plant_something_together_activity4 => 'Set a day each week to water it';

  @override
  String get planning_dateIdea_lakeside_stroll_title => 'Lakeside stroll';

  @override
  String get planning_dateIdea_lakeside_stroll_about => 'Follow the edge of a lake, river or lagoon at an easy pace. Water makes people unwind.';

  @override
  String get planning_dateIdea_lakeside_stroll_activity1 => 'Walk the full loop';

  @override
  String get planning_dateIdea_lakeside_stroll_activity2 => 'Skip stones';

  @override
  String get planning_dateIdea_lakeside_stroll_activity3 => 'Find a bench to sit on';

  @override
  String get planning_dateIdea_lakeside_stroll_activity4 => 'Share a cold drink at the end';

  @override
  String get planning_dateIdea_bowling_title => 'Bowling';

  @override
  String get planning_dateIdea_bowling_about => 'A few rounds of friendly competition with plenty of laughs. Nobody is good at it, and that is the fun.';

  @override
  String get planning_dateIdea_bowling_activity1 => 'Make up silly team names';

  @override
  String get planning_dateIdea_bowling_activity2 => 'Bet a small prize on the winner';

  @override
  String get planning_dateIdea_bowling_activity3 => 'Try a trick shot each';

  @override
  String get planning_dateIdea_bowling_activity4 => 'Celebrate every strike with a dance';

  @override
  String get planning_dateIdea_ice_skating_title => 'Ice skating';

  @override
  String get planning_dateIdea_ice_skating_about => 'Hold on, wobble and laugh as you glide around the rink. Helping each other stay upright builds trust.';

  @override
  String get planning_dateIdea_ice_skating_activity1 => 'Hold hands for the first lap';

  @override
  String get planning_dateIdea_ice_skating_activity2 => 'Race one lap each';

  @override
  String get planning_dateIdea_ice_skating_activity3 => 'Take a break with a hot drink';

  @override
  String get planning_dateIdea_ice_skating_activity4 => 'Try to skate backwards';

  @override
  String get planning_dateIdea_dance_class_title => 'Dance class';

  @override
  String get planning_dateIdea_dance_class_about => 'Learn a few steps together from someone who knows how. Moving in time is a lovely way to connect.';

  @override
  String get planning_dateIdea_dance_class_activity1 => 'Sign up for a beginner class';

  @override
  String get planning_dateIdea_dance_class_activity2 => 'Laugh at your own mistakes';

  @override
  String get planning_dateIdea_dance_class_activity3 => 'Practise the steps at home';

  @override
  String get planning_dateIdea_dance_class_activity4 => 'Pick a song to dance to';

  @override
  String get planning_dateIdea_swim_together_title => 'Swim together';

  @override
  String get planning_dateIdea_swim_together_about => 'Spend an afternoon in the pool, the sea or a river. It is a cool, easy way to play and exercise.';

  @override
  String get planning_dateIdea_swim_together_activity1 => 'Race each other one length';

  @override
  String get planning_dateIdea_swim_together_activity2 => 'Play a splash game';

  @override
  String get planning_dateIdea_swim_together_activity3 => 'Float and chat';

  @override
  String get planning_dateIdea_swim_together_activity4 => 'Dry off with a cold snack';

  @override
  String get planning_dateIdea_badminton_or_tennis_title => 'Badminton or tennis';

  @override
  String get planning_dateIdea_badminton_or_tennis_about => 'Hit a ball back and forth and keep a friendly score. A little rivalry keeps things lively.';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity1 => 'Rally for as long as you can';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity2 => 'Play first to ten points';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity3 => 'Switch sides to even things out';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity4 => 'Loser buys the cold drinks';

  @override
  String get planning_dateIdea_morning_run_title => 'Morning run';

  @override
  String get planning_dateIdea_morning_run_about => 'Run or jog at the same easy pace before the day starts. You finish feeling good and having done it together.';

  @override
  String get planning_dateIdea_morning_run_activity1 => 'Pick a flat, simple route';

  @override
  String get planning_dateIdea_morning_run_activity2 => 'Set a pace you both enjoy';

  @override
  String get planning_dateIdea_morning_run_activity3 => 'Walk to cool down';

  @override
  String get planning_dateIdea_morning_run_activity4 => 'Stretch and have breakfast after';

  @override
  String get planning_dateIdea_yoga_together_title => 'Yoga together';

  @override
  String get planning_dateIdea_yoga_together_about => 'Follow a gentle yoga routine side by side. It stretches your body and slows your mind.';

  @override
  String get planning_dateIdea_yoga_together_activity1 => 'Roll out two mats or towels';

  @override
  String get planning_dateIdea_yoga_together_activity2 => 'Follow a beginner video';

  @override
  String get planning_dateIdea_yoga_together_activity3 => 'Try a partner pose';

  @override
  String get planning_dateIdea_yoga_together_activity4 => 'Finish with a few quiet minutes';

  @override
  String get planning_dateIdea_mini_golf_title => 'Mini golf';

  @override
  String get planning_dateIdea_mini_golf_about => 'Putt through silly obstacles and keep score. It is cheap, funny and easy for anyone.';

  @override
  String get planning_dateIdea_mini_golf_activity1 => 'Name your balls';

  @override
  String get planning_dateIdea_mini_golf_activity2 => 'Give each other a handicap';

  @override
  String get planning_dateIdea_mini_golf_activity3 => 'Take a trick shot on the last hole';

  @override
  String get planning_dateIdea_mini_golf_activity4 => 'Winner picks the dessert';

  @override
  String get planning_dateIdea_rock_climbing_title => 'Rock climbing';

  @override
  String get planning_dateIdea_rock_climbing_about => 'Try an indoor climbing wall and cheer each other on. Trusting each other on the rope builds closeness.';

  @override
  String get planning_dateIdea_rock_climbing_activity1 => 'Book a beginner session';

  @override
  String get planning_dateIdea_rock_climbing_activity2 => 'Pick a route each';

  @override
  String get planning_dateIdea_rock_climbing_activity3 => 'Cheer from the ground';

  @override
  String get planning_dateIdea_rock_climbing_activity4 => 'Share a snack when you are done';

  @override
  String get planning_dateIdea_football_kickabout_title => 'Football kickabout';

  @override
  String get planning_dateIdea_football_kickabout_about => 'Kick a ball around an open field or street. Simple play, with room for friendly competition.';

  @override
  String get planning_dateIdea_football_kickabout_activity1 => 'Take penalties against each other';

  @override
  String get planning_dateIdea_football_kickabout_activity2 => 'Play two-touch passing';

  @override
  String get planning_dateIdea_football_kickabout_activity3 => 'Set up goals with shoes';

  @override
  String get planning_dateIdea_football_kickabout_activity4 => 'Shake hands and call it a draw';

  @override
  String get planning_dateIdea_roller_skating_title => 'Roller skating';

  @override
  String get planning_dateIdea_roller_skating_about => 'Strap on skates and roll around a rink or smooth path. It feels playful and a little bit nostalgic.';

  @override
  String get planning_dateIdea_roller_skating_activity1 => 'Hold hands for the first lap';

  @override
  String get planning_dateIdea_roller_skating_activity2 => 'Pick a throwback playlist';

  @override
  String get planning_dateIdea_roller_skating_activity3 => 'Try a spin';

  @override
  String get planning_dateIdea_roller_skating_activity4 => 'Reward yourselves with a snack';

  @override
  String get planning_dateIdea_couples_workout_title => 'Couples workout';

  @override
  String get planning_dateIdea_couples_workout_about => 'Do a short home workout together and push each other along. Sweating side by side is a quiet kind of teamwork.';

  @override
  String get planning_dateIdea_couples_workout_activity1 => 'Pick five simple exercises';

  @override
  String get planning_dateIdea_couples_workout_activity2 => 'Count reps for each other';

  @override
  String get planning_dateIdea_couples_workout_activity3 => 'Do a plank challenge';

  @override
  String get planning_dateIdea_couples_workout_activity4 => 'Cool down with water and a stretch';

  @override
  String get planning_dateIdea_walk_and_talk_title => 'Walk and talk';

  @override
  String get planning_dateIdea_walk_and_talk_about => 'Go for a long brisk walk with no destination. Walking makes talking easier, especially about big things.';

  @override
  String get planning_dateIdea_walk_and_talk_activity1 => 'Pick a neighbourhood you do not know';

  @override
  String get planning_dateIdea_walk_and_talk_activity2 => 'Leave your phones in your pockets';

  @override
  String get planning_dateIdea_walk_and_talk_activity3 => 'Ask each other one big question';

  @override
  String get planning_dateIdea_walk_and_talk_activity4 => 'End at a snack spot';

  @override
  String get planning_dateIdea_video_games_title => 'Video games';

  @override
  String get planning_dateIdea_video_games_about => 'Pick a game you can play together, as a team or as rivals. Winning and losing together makes for good stories.';

  @override
  String get planning_dateIdea_video_games_activity1 => 'Choose a co-op game';

  @override
  String get planning_dateIdea_video_games_activity2 => 'Have a quick rematch';

  @override
  String get planning_dateIdea_video_games_activity3 => 'Let the loser pick the snacks';

  @override
  String get planning_dateIdea_video_games_activity4 => 'Teach each other a new game';

  @override
  String get planning_dateIdea_puzzle_games_title => 'Puzzle games';

  @override
  String get planning_dateIdea_puzzle_games_about => 'Work on riddles, brain teasers or logic puzzles side by side. Solving problems together feels good.';

  @override
  String get planning_dateIdea_puzzle_games_activity1 => 'Pick a puzzle book or app';

  @override
  String get planning_dateIdea_puzzle_games_activity2 => 'Race to solve one each';

  @override
  String get planning_dateIdea_puzzle_games_activity3 => 'Make up riddles for each other';

  @override
  String get planning_dateIdea_puzzle_games_activity4 => 'Celebrate every hard one you crack';

  @override
  String get planning_dateIdea_game_night_title => 'Game night';

  @override
  String get planning_dateIdea_game_night_about => 'Clear the table and play your favourite games. It is easy, cheap and always gets you laughing.';

  @override
  String get planning_dateIdea_game_night_activity1 => 'Pick three games to rotate';

  @override
  String get planning_dateIdea_game_night_activity2 => 'Keep a running score';

  @override
  String get planning_dateIdea_game_night_activity3 => 'Set a silly prize';

  @override
  String get planning_dateIdea_game_night_activity4 => 'Make snacks to share';

  @override
  String get planning_dateIdea_card_tournament_title => 'Card tournament';

  @override
  String get planning_dateIdea_card_tournament_about => 'Play a few card games and keep a scoreboard across them. Small stakes make it exciting.';

  @override
  String get planning_dateIdea_card_tournament_activity1 => 'Play three different card games';

  @override
  String get planning_dateIdea_card_tournament_activity2 => 'Keep a scoreboard on paper';

  @override
  String get planning_dateIdea_card_tournament_activity3 => 'Set a prize for the winner';

  @override
  String get planning_dateIdea_card_tournament_activity4 => 'Teach each other a game';

  @override
  String get planning_dateIdea_trivia_night_title => 'Trivia night';

  @override
  String get planning_dateIdea_trivia_night_about => 'Quiz each other on topics you know and topics you do not. You learn what the other one knows.';

  @override
  String get planning_dateIdea_trivia_night_activity1 => 'Write ten questions each';

  @override
  String get planning_dateIdea_trivia_night_activity2 => 'Make a category for each other';

  @override
  String get planning_dateIdea_trivia_night_activity3 => 'Keep score';

  @override
  String get planning_dateIdea_trivia_night_activity4 => 'Loser does the dishes';

  @override
  String get planning_dateIdea_scavenger_hunt_title => 'Scavenger hunt';

  @override
  String get planning_dateIdea_scavenger_hunt_about => 'Hide clues for each other around the house or neighbourhood. The chase is half the fun.';

  @override
  String get planning_dateIdea_scavenger_hunt_activity1 => 'Write five clues each';

  @override
  String get planning_dateIdea_scavenger_hunt_activity2 => 'Hide a small prize at the end';

  @override
  String get planning_dateIdea_scavenger_hunt_activity3 => 'Time each other';

  @override
  String get planning_dateIdea_scavenger_hunt_activity4 => 'Swap and go again';

  @override
  String get planning_dateIdea_escape_room_title => 'Escape room';

  @override
  String get planning_dateIdea_escape_room_about => 'Work together to crack puzzles before the clock runs out. It shows how well you think as a pair.';

  @override
  String get planning_dateIdea_escape_room_activity1 => 'Book a room that suits beginners';

  @override
  String get planning_dateIdea_escape_room_activity2 => 'Split up the puzzles';

  @override
  String get planning_dateIdea_escape_room_activity3 => 'Share your ideas out loud';

  @override
  String get planning_dateIdea_escape_room_activity4 => 'Talk about it afterwards';

  @override
  String get planning_dateIdea_arcade_visit_title => 'Arcade visit';

  @override
  String get planning_dateIdea_arcade_visit_about => 'Spend an afternoon on classic arcade games and prizes. Pure play with nothing to prove.';

  @override
  String get planning_dateIdea_arcade_visit_activity1 => 'Set a token budget each';

  @override
  String get planning_dateIdea_arcade_visit_activity2 => 'Race at a game';

  @override
  String get planning_dateIdea_arcade_visit_activity3 => 'Try to win a silly prize';

  @override
  String get planning_dateIdea_arcade_visit_activity4 => 'Share one big snack';

  @override
  String get planning_dateIdea_charades_title => 'Charades';

  @override
  String get planning_dateIdea_charades_about => 'Act out words with no sound and guess each other\'s. You will be laughing within minutes.';

  @override
  String get planning_dateIdea_charades_activity1 => 'Write words on small papers';

  @override
  String get planning_dateIdea_charades_activity2 => 'Set a one minute timer';

  @override
  String get planning_dateIdea_charades_activity3 => 'Act out a film or a song';

  @override
  String get planning_dateIdea_charades_activity4 => 'Try to make each other laugh';

  @override
  String get planning_dateIdea_ludo_night_title => 'Ludo night';

  @override
  String get planning_dateIdea_ludo_night_about => 'Play a classic board game you both know from childhood. Friendly cheating is encouraged.';

  @override
  String get planning_dateIdea_ludo_night_activity1 => 'Roll for who starts';

  @override
  String get planning_dateIdea_ludo_night_activity2 => 'Set a small prize';

  @override
  String get planning_dateIdea_ludo_night_activity3 => 'Play a second round';

  @override
  String get planning_dateIdea_ludo_night_activity4 => 'Tell childhood game stories';

  @override
  String get planning_dateIdea_draw_and_guess_title => 'Draw and guess';

  @override
  String get planning_dateIdea_draw_and_guess_about => 'Take turns drawing and guessing what it is. Bad drawings are what make it good.';

  @override
  String get planning_dateIdea_draw_and_guess_activity1 => 'Write ideas on small papers';

  @override
  String get planning_dateIdea_draw_and_guess_activity2 => 'Draw for thirty seconds';

  @override
  String get planning_dateIdea_draw_and_guess_activity3 => 'Try with your weaker hand';

  @override
  String get planning_dateIdea_draw_and_guess_activity4 => 'Keep the best drawings';

  @override
  String get planning_dateIdea_jigsaw_puzzle_title => 'Jigsaw puzzle';

  @override
  String get planning_dateIdea_jigsaw_puzzle_about => 'Spend an evening on a big jigsaw. You work on one thing together, and it ends with something to see.';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity1 => 'Sort the edge pieces first';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity2 => 'Share a pot of tea';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity3 => 'Put on some music';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity4 => 'Frame it if you love it';

  @override
  String get planning_dateIdea_word_games_title => 'Word games';

  @override
  String get planning_dateIdea_word_games_about => 'Play Scrabble, word chains or any word game. It is quiet and clever, and a good excuse to talk.';

  @override
  String get planning_dateIdea_word_games_activity1 => 'Play a round of Scrabble';

  @override
  String get planning_dateIdea_word_games_activity2 => 'Try word chains in the car';

  @override
  String get planning_dateIdea_word_games_activity3 => 'Invent a new word and its meaning';

  @override
  String get planning_dateIdea_word_games_activity4 => 'Pick a theme for each round';

  @override
  String get planning_dateIdea_oware_or_draughts_title => 'Oware or draughts';

  @override
  String get planning_dateIdea_oware_or_draughts_about => 'Play a classic strategy game across a board. Thinking in silence next to each other is a nice kind of closeness.';

  @override
  String get planning_dateIdea_oware_or_draughts_activity1 => 'Set up the board with snacks';

  @override
  String get planning_dateIdea_oware_or_draughts_activity2 => 'Play best of three';

  @override
  String get planning_dateIdea_oware_or_draughts_activity3 => 'Let each other take back one move';

  @override
  String get planning_dateIdea_oware_or_draughts_activity4 => 'Teach the rules to a friend later';

  @override
  String get planning_dateIdea_movie_night_at_home_title => 'Movie night at home';

  @override
  String get planning_dateIdea_movie_night_at_home_about => 'Pick a film, dim the lights and settle in. It is easy and comfortable, and always a good evening.';

  @override
  String get planning_dateIdea_movie_night_at_home_activity1 => 'Take turns choosing the film';

  @override
  String get planning_dateIdea_movie_night_at_home_activity2 => 'Make popcorn or other snacks';

  @override
  String get planning_dateIdea_movie_night_at_home_activity3 => 'Set up pillows and blankets';

  @override
  String get planning_dateIdea_movie_night_at_home_activity4 => 'Talk about the ending';

  @override
  String get planning_dateIdea_blanket_fort_title => 'Blanket fort';

  @override
  String get planning_dateIdea_blanket_fort_about => 'Build a fort from blankets and cushions and hide in it. You get to be kids again.';

  @override
  String get planning_dateIdea_blanket_fort_activity1 => 'Use chairs and sheets for the frame';

  @override
  String get planning_dateIdea_blanket_fort_activity2 => 'Add fairy lights if you have them';

  @override
  String get planning_dateIdea_blanket_fort_activity3 => 'Bring in snacks and pillows';

  @override
  String get planning_dateIdea_blanket_fort_activity4 => 'Read or watch something inside';

  @override
  String get planning_dateIdea_breakfast_in_bed_title => 'Breakfast in bed';

  @override
  String get planning_dateIdea_breakfast_in_bed_about => 'Make breakfast and bring it to the bed. A slow start makes the whole day feel kinder.';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity1 => 'Cook something simple but special';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity2 => 'Add flowers or a note';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity3 => 'Eat slowly and talk';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity4 => 'Skip your phones until you are done';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_title => 'Candlelit dinner at home';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_about => 'Set the table properly, light candles and cook a good meal. Making an effort at home feels special.';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity1 => 'Plan a menu for two';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity2 => 'Set the table with care';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity3 => 'Play soft music';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity4 => 'Share one thing you are grateful for';

  @override
  String get planning_dateIdea_photo_album_night_title => 'Photo album night';

  @override
  String get planning_dateIdea_photo_album_night_about => 'Look through old photos and remember good times. Seeing how far you have come feels warm.';

  @override
  String get planning_dateIdea_photo_album_night_activity1 => 'Pick your favourite photo each';

  @override
  String get planning_dateIdea_photo_album_night_activity2 => 'Tell the story behind each one';

  @override
  String get planning_dateIdea_photo_album_night_activity3 => 'Choose a few to print';

  @override
  String get planning_dateIdea_photo_album_night_activity4 => 'Add a new photo of tonight';

  @override
  String get planning_dateIdea_indoor_picnic_title => 'Indoor picnic';

  @override
  String get planning_dateIdea_indoor_picnic_about => 'Spread a cloth on the floor and eat like you are outside. Rain cannot cancel this one.';

  @override
  String get planning_dateIdea_indoor_picnic_activity1 => 'Lay out a cloth or a blanket';

  @override
  String get planning_dateIdea_indoor_picnic_activity2 => 'Make finger food';

  @override
  String get planning_dateIdea_indoor_picnic_activity3 => 'Play some music';

  @override
  String get planning_dateIdea_indoor_picnic_activity4 => 'Pretend you are on holiday';

  @override
  String get planning_dateIdea_karaoke_at_home_title => 'Karaoke at home';

  @override
  String get planning_dateIdea_karaoke_at_home_about => 'Sing your favourite songs as badly or as well as you like. It is a great way to be silly together.';

  @override
  String get planning_dateIdea_karaoke_at_home_activity1 => 'Find lyrics videos online';

  @override
  String get planning_dateIdea_karaoke_at_home_activity2 => 'Make a playlist of duets';

  @override
  String get planning_dateIdea_karaoke_at_home_activity3 => 'Pick a song for each other';

  @override
  String get planning_dateIdea_karaoke_at_home_activity4 => 'Give each other a score';

  @override
  String get planning_dateIdea_bake_together_title => 'Bake together';

  @override
  String get planning_dateIdea_bake_together_about => 'Bake a cake, bread or biscuits from scratch. The kitchen smells wonderful and you get something to share.';

  @override
  String get planning_dateIdea_bake_together_activity1 => 'Pick a recipe you have not tried';

  @override
  String get planning_dateIdea_bake_together_activity2 => 'Divide up the steps';

  @override
  String get planning_dateIdea_bake_together_activity3 => 'Decorate it together';

  @override
  String get planning_dateIdea_bake_together_activity4 => 'Share a slice with a neighbour';

  @override
  String get planning_dateIdea_read_together_title => 'Read together';

  @override
  String get planning_dateIdea_read_together_about => 'Sit side by side and read, or read aloud to each other. It is a calm way to be close.';

  @override
  String get planning_dateIdea_read_together_activity1 => 'Pick one book to read aloud';

  @override
  String get planning_dateIdea_read_together_activity2 => 'Swap pages';

  @override
  String get planning_dateIdea_read_together_activity3 => 'Share a favourite line';

  @override
  String get planning_dateIdea_read_together_activity4 => 'Make tea or a warm drink';

  @override
  String get planning_dateIdea_series_marathon_title => 'Series marathon';

  @override
  String get planning_dateIdea_series_marathon_about => 'Pick a show and watch several episodes in a row. Having something you both follow gives you something to talk about.';

  @override
  String get planning_dateIdea_series_marathon_activity1 => 'Choose a new series together';

  @override
  String get planning_dateIdea_series_marathon_activity2 => 'Prep snacks in advance';

  @override
  String get planning_dateIdea_series_marathon_activity3 => 'Pause to guess what happens';

  @override
  String get planning_dateIdea_series_marathon_activity4 => 'Plan the next evening to continue';

  @override
  String get planning_dateIdea_music_swap_night_title => 'Music swap night';

  @override
  String get planning_dateIdea_music_swap_night_about => 'Take turns playing songs that matter to you and say why. You learn a lot about each other through music.';

  @override
  String get planning_dateIdea_music_swap_night_activity1 => 'Choose five songs each';

  @override
  String get planning_dateIdea_music_swap_night_activity2 => 'Explain what each one means to you';

  @override
  String get planning_dateIdea_music_swap_night_activity3 => 'Make a shared playlist';

  @override
  String get planning_dateIdea_music_swap_night_activity4 => 'Dance to the best one';

  @override
  String get planning_dateIdea_dream_home_planning_title => 'Dream home planning';

  @override
  String get planning_dateIdea_dream_home_planning_about => 'Describe the home you would love to share one day and sketch it. It is a gentle way to talk about the future.';

  @override
  String get planning_dateIdea_dream_home_planning_activity1 => 'Draw a rough floor plan';

  @override
  String get planning_dateIdea_dream_home_planning_activity2 => 'Pick colours and furniture';

  @override
  String get planning_dateIdea_dream_home_planning_activity3 => 'Decide where the garden goes';

  @override
  String get planning_dateIdea_dream_home_planning_activity4 => 'Save a list of your top ideas';

  @override
  String get planning_dateIdea_slow_morning_in_title => 'Slow morning in';

  @override
  String get planning_dateIdea_slow_morning_in_about => 'Stay in, sleep a little later and do nothing in particular. Rest together is a gift in a busy week.';

  @override
  String get planning_dateIdea_slow_morning_in_activity1 => 'Make a long breakfast';

  @override
  String get planning_dateIdea_slow_morning_in_activity2 => 'Read or listen to music';

  @override
  String get planning_dateIdea_slow_morning_in_activity3 => 'Stay in your pyjamas';

  @override
  String get planning_dateIdea_slow_morning_in_activity4 => 'Go for a short walk if you feel like it';

  @override
  String get planning_dateIdea_art_class_title => 'Art class';

  @override
  String get planning_dateIdea_art_class_about => 'Learn to draw or paint with a teacher guiding you. You see each other try something new.';

  @override
  String get planning_dateIdea_art_class_activity1 => 'Pick a beginner class';

  @override
  String get planning_dateIdea_art_class_activity2 => 'Paint the same thing and compare';

  @override
  String get planning_dateIdea_art_class_activity3 => 'Frame your favourite piece';

  @override
  String get planning_dateIdea_art_class_activity4 => 'Hang it at home';

  @override
  String get planning_dateIdea_write_poems_title => 'Write poems';

  @override
  String get planning_dateIdea_write_poems_about => 'Write a short poem for each other and read it aloud. Even clumsy words from the heart mean a lot.';

  @override
  String get planning_dateIdea_write_poems_activity1 => 'Pick a theme or a memory';

  @override
  String get planning_dateIdea_write_poems_activity2 => 'Write for ten minutes';

  @override
  String get planning_dateIdea_write_poems_activity3 => 'Read yours out loud';

  @override
  String get planning_dateIdea_write_poems_activity4 => 'Keep them in a shared notebook';

  @override
  String get planning_dateIdea_paint_together_title => 'Paint together';

  @override
  String get planning_dateIdea_paint_together_about => 'Set up paper and paints and make something side by side. There is no right or wrong here.';

  @override
  String get planning_dateIdea_paint_together_activity1 => 'Paint the same view and compare';

  @override
  String get planning_dateIdea_paint_together_activity2 => 'Try painting with your eyes closed';

  @override
  String get planning_dateIdea_paint_together_activity3 => 'Hang your pieces on the wall';

  @override
  String get planning_dateIdea_paint_together_activity4 => 'Add dates to them';

  @override
  String get planning_dateIdea_pottery_class_title => 'Pottery class';

  @override
  String get planning_dateIdea_pottery_class_about => 'Get your hands dirty shaping clay on a wheel or by hand. You will end up with something you made together.';

  @override
  String get planning_dateIdea_pottery_class_activity1 => 'Book a beginner class';

  @override
  String get planning_dateIdea_pottery_class_activity2 => 'Make a mug for each other';

  @override
  String get planning_dateIdea_pottery_class_activity3 => 'Laugh at the wobbly ones';

  @override
  String get planning_dateIdea_pottery_class_activity4 => 'Collect them once fired';

  @override
  String get planning_dateIdea_photo_walk_title => 'Photo walk';

  @override
  String get planning_dateIdea_photo_walk_about => 'Walk around with a camera or phone and take pictures of what catches your eye. You see how the other sees the world.';

  @override
  String get planning_dateIdea_photo_walk_activity1 => 'Pick a theme like doors or colours';

  @override
  String get planning_dateIdea_photo_walk_activity2 => 'Take turns choosing subjects';

  @override
  String get planning_dateIdea_photo_walk_activity3 => 'Take a portrait of each other';

  @override
  String get planning_dateIdea_photo_walk_activity4 => 'Pick your top three at the end';

  @override
  String get planning_dateIdea_write_a_song_title => 'Write a song';

  @override
  String get planning_dateIdea_write_a_song_about => 'Write the words, or a tune, for a song that is just yours. It does not need to be good to be special.';

  @override
  String get planning_dateIdea_write_a_song_activity1 => 'Choose a topic that matters to you';

  @override
  String get planning_dateIdea_write_a_song_activity2 => 'Write a chorus together';

  @override
  String get planning_dateIdea_write_a_song_activity3 => 'Hum a melody';

  @override
  String get planning_dateIdea_write_a_song_activity4 => 'Record it on your phone';

  @override
  String get planning_dateIdea_scrapbook_title => 'Scrapbook';

  @override
  String get planning_dateIdea_scrapbook_about => 'Cut, stick and write memories into a book. It becomes something you can keep for years.';

  @override
  String get planning_dateIdea_scrapbook_activity1 => 'Gather photos and tickets';

  @override
  String get planning_dateIdea_scrapbook_activity2 => 'Write a line under each';

  @override
  String get planning_dateIdea_scrapbook_activity3 => 'Decorate the pages';

  @override
  String get planning_dateIdea_scrapbook_activity4 => 'Leave the last pages blank for later';

  @override
  String get planning_dateIdea_diy_gift_title => 'DIY gift';

  @override
  String get planning_dateIdea_diy_gift_about => 'Make a small gift for someone you both love. Making it together is a gift in itself.';

  @override
  String get planning_dateIdea_diy_gift_activity1 => 'Pick someone to surprise';

  @override
  String get planning_dateIdea_diy_gift_activity2 => 'Choose something easy to make';

  @override
  String get planning_dateIdea_diy_gift_activity3 => 'Write a card together';

  @override
  String get planning_dateIdea_diy_gift_activity4 => 'Hide it until the day';

  @override
  String get planning_dateIdea_learn_an_instrument_title => 'Learn an instrument';

  @override
  String get planning_dateIdea_learn_an_instrument_about => 'Pick up a guitar, keyboard or drum and learn a simple song together. Learning from scratch is easier when you are not alone.';

  @override
  String get planning_dateIdea_learn_an_instrument_activity1 => 'Find a beginner tutorial';

  @override
  String get planning_dateIdea_learn_an_instrument_activity2 => 'Learn one simple song';

  @override
  String get planning_dateIdea_learn_an_instrument_activity3 => 'Take turns playing and singing';

  @override
  String get planning_dateIdea_learn_an_instrument_activity4 => 'Play it for a friend later';

  @override
  String get planning_dateIdea_make_a_short_film_title => 'Make a short film';

  @override
  String get planning_dateIdea_make_a_short_film_about => 'Film a little story on your phones. Planning and acting it together is a lot of fun.';

  @override
  String get planning_dateIdea_make_a_short_film_activity1 => 'Write a short story with a twist';

  @override
  String get planning_dateIdea_make_a_short_film_activity2 => 'Assign roles';

  @override
  String get planning_dateIdea_make_a_short_film_activity3 => 'Film in a few takes';

  @override
  String get planning_dateIdea_make_a_short_film_activity4 => 'Watch it with popcorn';

  @override
  String get planning_dateIdea_sketch_each_other_title => 'Sketch each other';

  @override
  String get planning_dateIdea_sketch_each_other_about => 'Draw each other\'s portraits, however they turn out. Looking carefully at someone is a kind of care.';

  @override
  String get planning_dateIdea_sketch_each_other_activity1 => 'Sit facing each other';

  @override
  String get planning_dateIdea_sketch_each_other_activity2 => 'Draw for ten minutes';

  @override
  String get planning_dateIdea_sketch_each_other_activity3 => 'Swap and compare';

  @override
  String get planning_dateIdea_sketch_each_other_activity4 => 'Keep the sketches';

  @override
  String get planning_dateIdea_bead_making_title => 'Bead making';

  @override
  String get planning_dateIdea_bead_making_about => 'String beads into bracelets or necklaces for each other. Small hands-on work lets you chat without pressure.';

  @override
  String get planning_dateIdea_bead_making_activity1 => 'Choose colours for each other';

  @override
  String get planning_dateIdea_bead_making_activity2 => 'Pick a meaning for each colour';

  @override
  String get planning_dateIdea_bead_making_activity3 => 'Swap the finished pieces';

  @override
  String get planning_dateIdea_bead_making_activity4 => 'Wear them out';

  @override
  String get planning_dateIdea_tie_dye_day_title => 'Tie-dye day';

  @override
  String get planning_dateIdea_tie_dye_day_about => 'Dye old cloth or tops in bright patterns. You will be surprised by how each one turns out.';

  @override
  String get planning_dateIdea_tie_dye_day_activity1 => 'Pick plain cotton items';

  @override
  String get planning_dateIdea_tie_dye_day_activity2 => 'Fold and tie in different ways';

  @override
  String get planning_dateIdea_tie_dye_day_activity3 => 'Open them up together';

  @override
  String get planning_dateIdea_tie_dye_day_activity4 => 'Hang them to dry';

  @override
  String get planning_dateIdea_try_a_new_restaurant_title => 'Try a new restaurant';

  @override
  String get planning_dateIdea_try_a_new_restaurant_about => 'Pick somewhere neither of you has been and order something you do not usually eat. It is a small adventure over dinner.';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity1 => 'Choose a cuisine you have not tried';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity2 => 'Order one dish each to share';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity3 => 'Rate the meal out of ten';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity4 => 'Decide if you will come back';

  @override
  String get planning_dateIdea_cook_something_new_together_title => 'Cook something new together';

  @override
  String get planning_dateIdea_cook_something_new_together_about => 'Choose a recipe you have never made and cook it side by side. Sharing the work makes the meal taste better.';

  @override
  String get planning_dateIdea_cook_something_new_together_activity1 => 'Pick a recipe and shop for it';

  @override
  String get planning_dateIdea_cook_something_new_together_activity2 => 'Split the cooking jobs';

  @override
  String get planning_dateIdea_cook_something_new_together_activity3 => 'Taste as you go';

  @override
  String get planning_dateIdea_cook_something_new_together_activity4 => 'Eat by candlelight';

  @override
  String get planning_dateIdea_street_food_crawl_title => 'Street food crawl';

  @override
  String get planning_dateIdea_street_food_crawl_about => 'Walk from stall to stall and try a bite at each. It is cheap, tasty and a good way to see your town.';

  @override
  String get planning_dateIdea_street_food_crawl_activity1 => 'Set a small budget each';

  @override
  String get planning_dateIdea_street_food_crawl_activity2 => 'Try something you cannot name';

  @override
  String get planning_dateIdea_street_food_crawl_activity3 => 'Rate each stop';

  @override
  String get planning_dateIdea_street_food_crawl_activity4 => 'Finish with something sweet';

  @override
  String get planning_dateIdea_market_trip_and_cook_title => 'Market trip and cook';

  @override
  String get planning_dateIdea_market_trip_and_cook_about => 'Shop at a local market together, then cook with what you bought. Choosing fresh food together is a pleasure.';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity1 => 'Pick three ingredients each';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity2 => 'Haggle together';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity3 => 'Plan the meal on the way home';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity4 => 'Cook and eat it that evening';

  @override
  String get planning_dateIdea_wine_tasting_title => 'Wine tasting';

  @override
  String get planning_dateIdea_wine_tasting_about => 'Taste a few wines or juices and talk about what you notice. Slowing down to taste makes the evening feel special.';

  @override
  String get planning_dateIdea_wine_tasting_activity1 => 'Pick three to try';

  @override
  String get planning_dateIdea_wine_tasting_activity2 => 'Describe each flavour';

  @override
  String get planning_dateIdea_wine_tasting_activity3 => 'Pair them with snacks';

  @override
  String get planning_dateIdea_wine_tasting_activity4 => 'Choose a favourite';

  @override
  String get planning_dateIdea_pizza_from_scratch_title => 'Pizza from scratch';

  @override
  String get planning_dateIdea_pizza_from_scratch_about => 'Make dough, roll it out and pile on toppings. Everyone gets exactly the pizza they want.';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity1 => 'Make the dough together';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity2 => 'Pick toppings for each other';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity3 => 'Bake and compare';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity4 => 'Share a slice with a neighbour';

  @override
  String get planning_dateIdea_dessert_crawl_title => 'Dessert crawl';

  @override
  String get planning_dateIdea_dessert_crawl_about => 'Skip dinner and go from one sweet treat to the next. It is playful and a little bit rebellious.';

  @override
  String get planning_dateIdea_dessert_crawl_activity1 => 'Pick three sweet places';

  @override
  String get planning_dateIdea_dessert_crawl_activity2 => 'Share one dessert at each';

  @override
  String get planning_dateIdea_dessert_crawl_activity3 => 'Rate them';

  @override
  String get planning_dateIdea_dessert_crawl_activity4 => 'Choose your overall winner';

  @override
  String get planning_dateIdea_coffee_or_tea_date_title => 'Coffee or tea date';

  @override
  String get planning_dateIdea_coffee_or_tea_date_about => 'Pick a cosy cafe and sit with a hot drink for as long as you like. No rush, just time to talk.';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity1 => 'Pick a place neither of you knows';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity2 => 'Order something new';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity3 => 'Ask each other three questions';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity4 => 'Leave your phones in your bags';

  @override
  String get planning_dateIdea_ice_cream_run_title => 'Ice cream run';

  @override
  String get planning_dateIdea_ice_cream_run_about => 'Walk to your favourite ice cream spot and take your treats somewhere nice. It is cheap, sweet and always a good time.';

  @override
  String get planning_dateIdea_ice_cream_run_activity1 => 'Try a flavour you have never tried';

  @override
  String get planning_dateIdea_ice_cream_run_activity2 => 'Swap scoops halfway';

  @override
  String get planning_dateIdea_ice_cream_run_activity3 => 'Find a bench to sit on';

  @override
  String get planning_dateIdea_ice_cream_run_activity4 => 'Walk home slowly';

  @override
  String get planning_dateIdea_backyard_cookout_title => 'Backyard cookout';

  @override
  String get planning_dateIdea_backyard_cookout_about => 'Grill, fry or roast something outside and eat it fresh. Cooking outdoors makes it feel like a party for two.';

  @override
  String get planning_dateIdea_backyard_cookout_activity1 => 'Choose what to grill';

  @override
  String get planning_dateIdea_backyard_cookout_activity2 => 'Prep sides together';

  @override
  String get planning_dateIdea_backyard_cookout_activity3 => 'Eat outside as it gets dark';

  @override
  String get planning_dateIdea_backyard_cookout_activity4 => 'Share the cleanup';

  @override
  String get planning_dateIdea_brunch_date_title => 'Brunch date';

  @override
  String get planning_dateIdea_brunch_date_about => 'Meet late morning for a long, relaxed meal. It is a nice middle ground between breakfast and lunch.';

  @override
  String get planning_dateIdea_brunch_date_activity1 => 'Pick a spot with a good menu';

  @override
  String get planning_dateIdea_brunch_date_activity2 => 'Order to share';

  @override
  String get planning_dateIdea_brunch_date_activity3 => 'Linger over a second drink';

  @override
  String get planning_dateIdea_brunch_date_activity4 => 'Take a walk afterwards';

  @override
  String get planning_dateIdea_cooking_class_title => 'Cooking class';

  @override
  String get planning_dateIdea_cooking_class_about => 'Join a class and learn a new dish from a cook. You leave with a new skill and a full stomach.';

  @override
  String get planning_dateIdea_cooking_class_activity1 => 'Choose a dish from another culture';

  @override
  String get planning_dateIdea_cooking_class_activity2 => 'Work as a team';

  @override
  String get planning_dateIdea_cooking_class_activity3 => 'Taste each other\'s work';

  @override
  String get planning_dateIdea_cooking_class_activity4 => 'Cook it again at home';

  @override
  String get planning_dateIdea_cook_each_others_favourite_title => 'Cook each other\'s favourite';

  @override
  String get planning_dateIdea_cook_each_others_favourite_about => 'Each of you cooks the dish the other loves most. It shows you pay attention to what matters to them.';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity1 => 'Ask for the recipe and the story';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity2 => 'Cook in the same kitchen';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity3 => 'Serve each other';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity4 => 'Say what you liked best';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_title => 'Fresh juice taste test';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_about => 'Blend or squeeze different fruits and try combinations. It is healthy, colourful and easy.';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity1 => 'Buy five fruits you like';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity2 => 'Mix new combinations';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity3 => 'Name each one';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity4 => 'Vote for the best';

  @override
  String get planning_dateIdea_museum_visit_title => 'Museum visit';

  @override
  String get planning_dateIdea_museum_visit_about => 'Spend an afternoon looking at things from the past. You will find something to talk about in every room.';

  @override
  String get planning_dateIdea_museum_visit_activity1 => 'Pick a museum neither of you has visited';

  @override
  String get planning_dateIdea_museum_visit_activity2 => 'Choose one favourite piece each';

  @override
  String get planning_dateIdea_museum_visit_activity3 => 'Guess the story behind an object';

  @override
  String get planning_dateIdea_museum_visit_activity4 => 'Have a snack afterwards';

  @override
  String get planning_dateIdea_art_gallery_title => 'Art gallery';

  @override
  String get planning_dateIdea_art_gallery_about => 'Walk through a gallery and say what you see in each piece. You will learn how the other thinks.';

  @override
  String get planning_dateIdea_art_gallery_activity1 => 'Pick a piece you both like';

  @override
  String get planning_dateIdea_art_gallery_activity2 => 'Pick one you both dislike';

  @override
  String get planning_dateIdea_art_gallery_activity3 => 'Guess what the artist meant';

  @override
  String get planning_dateIdea_art_gallery_activity4 => 'Buy a small print';

  @override
  String get planning_dateIdea_live_music_title => 'Live music';

  @override
  String get planning_dateIdea_live_music_about => 'Go and hear a band, a singer or a choir in person. Sharing a live moment is hard to beat.';

  @override
  String get planning_dateIdea_live_music_activity1 => 'Find a local show';

  @override
  String get planning_dateIdea_live_music_activity2 => 'Arrive early for a good spot';

  @override
  String get planning_dateIdea_live_music_activity3 => 'Sing along to what you know';

  @override
  String get planning_dateIdea_live_music_activity4 => 'Talk about your favourite song after';

  @override
  String get planning_dateIdea_theatre_show_title => 'Theatre show';

  @override
  String get planning_dateIdea_theatre_show_about => 'See a play, a musical or a dance performance. Dressing up and watching a story live feels like an occasion.';

  @override
  String get planning_dateIdea_theatre_show_activity1 => 'Pick a show that suits you both';

  @override
  String get planning_dateIdea_theatre_show_activity2 => 'Dress up a little';

  @override
  String get planning_dateIdea_theatre_show_activity3 => 'Share a snack at the interval';

  @override
  String get planning_dateIdea_theatre_show_activity4 => 'Discuss the characters after';

  @override
  String get planning_dateIdea_history_walk_title => 'History walk';

  @override
  String get planning_dateIdea_history_walk_about => 'Walk through the old part of your town and read its stories. You will see familiar places in a new way.';

  @override
  String get planning_dateIdea_history_walk_activity1 => 'Find a map or a guide online';

  @override
  String get planning_dateIdea_history_walk_activity2 => 'Stop at each old building';

  @override
  String get planning_dateIdea_history_walk_activity3 => 'Take a photo at every stop';

  @override
  String get planning_dateIdea_history_walk_activity4 => 'Look up one story more afterwards';

  @override
  String get planning_dateIdea_bookshop_browse_title => 'Bookshop browse';

  @override
  String get planning_dateIdea_bookshop_browse_about => 'Wander through a bookshop and choose a book for each other. A gift of a book says you know them.';

  @override
  String get planning_dateIdea_bookshop_browse_activity1 => 'Set a small budget';

  @override
  String get planning_dateIdea_bookshop_browse_activity2 => 'Choose a book for each other';

  @override
  String get planning_dateIdea_bookshop_browse_activity3 => 'Read the first page aloud';

  @override
  String get planning_dateIdea_bookshop_browse_activity4 => 'Have a drink after';

  @override
  String get planning_dateIdea_learn_a_language_title => 'Learn a language';

  @override
  String get planning_dateIdea_learn_a_language_about => 'Learn a few phrases in a language you both want to learn. You get to practise on each other.';

  @override
  String get planning_dateIdea_learn_a_language_activity1 => 'Pick a language';

  @override
  String get planning_dateIdea_learn_a_language_activity2 => 'Learn ten useful words';

  @override
  String get planning_dateIdea_learn_a_language_activity3 => 'Quiz each other';

  @override
  String get planning_dateIdea_learn_a_language_activity4 => 'Use them all week';

  @override
  String get planning_dateIdea_documentary_night_title => 'Documentary night';

  @override
  String get planning_dateIdea_documentary_night_about => 'Watch a documentary on a topic you know little about. You will have plenty to talk about afterwards.';

  @override
  String get planning_dateIdea_documentary_night_activity1 => 'Take turns choosing the topic';

  @override
  String get planning_dateIdea_documentary_night_activity2 => 'Pause to share what surprised you';

  @override
  String get planning_dateIdea_documentary_night_activity3 => 'Look up one thing it mentioned';

  @override
  String get planning_dateIdea_documentary_night_activity4 => 'Decide what to watch next';

  @override
  String get planning_dateIdea_open_mic_night_title => 'Open mic night';

  @override
  String get planning_dateIdea_open_mic_night_about => 'Go to an open mic and listen to local talent. It is lively and cheap, and anything can happen.';

  @override
  String get planning_dateIdea_open_mic_night_activity1 => 'Find a venue near you';

  @override
  String get planning_dateIdea_open_mic_night_activity2 => 'Pick a favourite act';

  @override
  String get planning_dateIdea_open_mic_night_activity3 => 'Cheer loudly';

  @override
  String get planning_dateIdea_open_mic_night_activity4 => 'Dare each other to perform';

  @override
  String get planning_dateIdea_local_festival_title => 'Local festival';

  @override
  String get planning_dateIdea_local_festival_about => 'Visit a festival, fair or parade in your area. Joining in with a crowd makes you feel part of something.';

  @override
  String get planning_dateIdea_local_festival_activity1 => 'Look up what is on this month';

  @override
  String get planning_dateIdea_local_festival_activity2 => 'Try the festival food';

  @override
  String get planning_dateIdea_local_festival_activity3 => 'Dance a little';

  @override
  String get planning_dateIdea_local_festival_activity4 => 'Take a group photo';

  @override
  String get planning_dateIdea_heritage_site_visit_title => 'Heritage site visit';

  @override
  String get planning_dateIdea_heritage_site_visit_about => 'Visit a historic place, castle or monument near you. Understanding where you come from adds depth to your day.';

  @override
  String get planning_dateIdea_heritage_site_visit_activity1 => 'Read a short history before you go';

  @override
  String get planning_dateIdea_heritage_site_visit_activity2 => 'Join a guided tour if there is one';

  @override
  String get planning_dateIdea_heritage_site_visit_activity3 => 'Take a photo at the entrance';

  @override
  String get planning_dateIdea_heritage_site_visit_activity4 => 'Talk about what you learned';

  @override
  String get planning_dateIdea_library_afternoon_title => 'Library afternoon';

  @override
  String get planning_dateIdea_library_afternoon_about => 'Spend a quiet afternoon among the shelves and pick something new. It is free and calming.';

  @override
  String get planning_dateIdea_library_afternoon_activity1 => 'Choose a book for each other';

  @override
  String get planning_dateIdea_library_afternoon_activity2 => 'Read side by side';

  @override
  String get planning_dateIdea_library_afternoon_activity3 => 'Find a topic neither of you knows';

  @override
  String get planning_dateIdea_library_afternoon_activity4 => 'Borrow something to read together';

  @override
  String get planning_dateIdea_attend_a_talk_title => 'Attend a talk';

  @override
  String get planning_dateIdea_attend_a_talk_about => 'Go to a free talk, lecture or workshop on a topic that interests you. Learning together gives you new things to share.';

  @override
  String get planning_dateIdea_attend_a_talk_activity1 => 'Look up local events';

  @override
  String get planning_dateIdea_attend_a_talk_activity2 => 'Pick a topic you do not know';

  @override
  String get planning_dateIdea_attend_a_talk_activity3 => 'Ask one question';

  @override
  String get planning_dateIdea_attend_a_talk_activity4 => 'Chat about it over a drink';

  @override
  String get planning_dateIdea_spa_day_title => 'Spa day';

  @override
  String get planning_dateIdea_spa_day_about => 'Spend a day being pampered at a spa or salon. Rest and care for each other recharges you both.';

  @override
  String get planning_dateIdea_spa_day_activity1 => 'Book a massage or facial';

  @override
  String get planning_dateIdea_spa_day_activity2 => 'Soak in the pool or sauna';

  @override
  String get planning_dateIdea_spa_day_activity3 => 'Wear your comfiest clothes';

  @override
  String get planning_dateIdea_spa_day_activity4 => 'Stay for lunch afterwards';

  @override
  String get planning_dateIdea_home_spa_night_title => 'Home spa night';

  @override
  String get planning_dateIdea_home_spa_night_about => 'Turn your bathroom into a spa for the evening. It is cheap, easy and it feels indulgent.';

  @override
  String get planning_dateIdea_home_spa_night_activity1 => 'Make a face mask from kitchen items';

  @override
  String get planning_dateIdea_home_spa_night_activity2 => 'Light candles and play soft music';

  @override
  String get planning_dateIdea_home_spa_night_activity3 => 'Soak your feet in warm water';

  @override
  String get planning_dateIdea_home_spa_night_activity4 => 'Drink herbal tea';

  @override
  String get planning_dateIdea_foot_massage_swap_title => 'Foot massage swap';

  @override
  String get planning_dateIdea_foot_massage_swap_about => 'Give each other a gentle foot or hand massage. Caring touch helps both of you unwind.';

  @override
  String get planning_dateIdea_foot_massage_swap_activity1 => 'Warm some oil or lotion';

  @override
  String get planning_dateIdea_foot_massage_swap_activity2 => 'Massage for ten minutes each';

  @override
  String get planning_dateIdea_foot_massage_swap_activity3 => 'Ask what feels good';

  @override
  String get planning_dateIdea_foot_massage_swap_activity4 => 'Finish with a warm drink';

  @override
  String get planning_dateIdea_meditate_together_title => 'Meditate together';

  @override
  String get planning_dateIdea_meditate_together_about => 'Sit still and breathe side by side for a few minutes. Doing nothing together is better than it sounds.';

  @override
  String get planning_dateIdea_meditate_together_activity1 => 'Pick a short guided session';

  @override
  String get planning_dateIdea_meditate_together_activity2 => 'Sit comfortably facing each other';

  @override
  String get planning_dateIdea_meditate_together_activity3 => 'Breathe slowly together';

  @override
  String get planning_dateIdea_meditate_together_activity4 => 'Share how you feel afterwards';

  @override
  String get planning_dateIdea_nap_date_title => 'Nap date';

  @override
  String get planning_dateIdea_nap_date_about => 'Plan an afternoon nap together. Good rest is underrated, and it is nicer shared.';

  @override
  String get planning_dateIdea_nap_date_activity1 => 'Close the curtains';

  @override
  String get planning_dateIdea_nap_date_activity2 => 'Put your phones on silent';

  @override
  String get planning_dateIdea_nap_date_activity3 => 'Set a thirty minute alarm';

  @override
  String get planning_dateIdea_nap_date_activity4 => 'Wake up with a cold drink';

  @override
  String get planning_dateIdea_lazy_sunday_title => 'Lazy Sunday';

  @override
  String get planning_dateIdea_lazy_sunday_about => 'Make no plans and go at your own pace all day. It lets you both slow down after a busy week.';

  @override
  String get planning_dateIdea_lazy_sunday_activity1 => 'Sleep in';

  @override
  String get planning_dateIdea_lazy_sunday_activity2 => 'Make a late breakfast';

  @override
  String get planning_dateIdea_lazy_sunday_activity3 => 'Pick a film for the afternoon';

  @override
  String get planning_dateIdea_lazy_sunday_activity4 => 'Stay in your comfy clothes';

  @override
  String get planning_dateIdea_hammock_afternoon_title => 'Hammock afternoon';

  @override
  String get planning_dateIdea_hammock_afternoon_about => 'Hang a hammock or lay out a mat in the shade and rest. Gentle breeze, good company, nothing to do.';

  @override
  String get planning_dateIdea_hammock_afternoon_activity1 => 'Find a shady spot';

  @override
  String get planning_dateIdea_hammock_afternoon_activity2 => 'Bring a cold drink';

  @override
  String get planning_dateIdea_hammock_afternoon_activity3 => 'Listen to the leaves';

  @override
  String get planning_dateIdea_hammock_afternoon_activity4 => 'Talk about nothing in particular';

  @override
  String get planning_dateIdea_tea_and_talk_title => 'Tea and talk';

  @override
  String get planning_dateIdea_tea_and_talk_about => 'Make a pot of tea and have a long, slow conversation. It is a simple way to really catch up.';

  @override
  String get planning_dateIdea_tea_and_talk_activity1 => 'Brew something you both like';

  @override
  String get planning_dateIdea_tea_and_talk_activity2 => 'Ask about the best part of your week';

  @override
  String get planning_dateIdea_tea_and_talk_activity3 => 'Ask about the hardest part';

  @override
  String get planning_dateIdea_tea_and_talk_activity4 => 'Listen without fixing';

  @override
  String get planning_dateIdea_gratitude_evening_title => 'Gratitude evening';

  @override
  String get planning_dateIdea_gratitude_evening_about => 'Take turns saying what you are thankful for about each other and your life. It reminds you why you chose each other.';

  @override
  String get planning_dateIdea_gratitude_evening_activity1 => 'Write three things each';

  @override
  String get planning_dateIdea_gratitude_evening_activity2 => 'Read them out loud';

  @override
  String get planning_dateIdea_gratitude_evening_activity3 => 'Add a few more';

  @override
  String get planning_dateIdea_gratitude_evening_activity4 => 'Keep the notes in a jar';

  @override
  String get planning_dateIdea_phone_free_evening_title => 'Phone-free evening';

  @override
  String get planning_dateIdea_phone_free_evening_about => 'Switch off your phones for the whole evening. Full attention from each other is rare, and it feels good.';

  @override
  String get planning_dateIdea_phone_free_evening_activity1 => 'Put phones in another room';

  @override
  String get planning_dateIdea_phone_free_evening_activity2 => 'Cook or play a game';

  @override
  String get planning_dateIdea_phone_free_evening_activity3 => 'Light a candle';

  @override
  String get planning_dateIdea_phone_free_evening_activity4 => 'Notice how different it feels';

  @override
  String get planning_dateIdea_pool_day_title => 'Pool day';

  @override
  String get planning_dateIdea_pool_day_about => 'Spend an afternoon lounging by a pool. Cool water and no plans make for an easy day.';

  @override
  String get planning_dateIdea_pool_day_activity1 => 'Bring a book and sunscreen';

  @override
  String get planning_dateIdea_pool_day_activity2 => 'Float together for a while';

  @override
  String get planning_dateIdea_pool_day_activity3 => 'Share a cold snack';

  @override
  String get planning_dateIdea_pool_day_activity4 => 'Race a lap for fun';

  @override
  String get planning_dateIdea_stretch_and_breathe_title => 'Stretch and breathe';

  @override
  String get planning_dateIdea_stretch_and_breathe_about => 'Do a gentle stretching routine and slow your breathing. Your body will thank you both.';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity1 => 'Follow a short video';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity2 => 'Stretch side by side';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity3 => 'Count breaths together';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity4 => 'Finish with a glass of water';

  @override
  String get planning_dateIdea_sit_by_the_water_title => 'Sit by the water';

  @override
  String get planning_dateIdea_sit_by_the_water_about => 'Find a quiet spot near a lake, river or the sea and just sit. Water is soothing, and silence feels easy there.';

  @override
  String get planning_dateIdea_sit_by_the_water_activity1 => 'Bring a blanket and some fruit';

  @override
  String get planning_dateIdea_sit_by_the_water_activity2 => 'Watch the water';

  @override
  String get planning_dateIdea_sit_by_the_water_activity3 => 'Talk or stay quiet';

  @override
  String get planning_dateIdea_sit_by_the_water_activity4 => 'Stay until the light changes';

  @override
  String get planning_dateIdea_night_drive_title => 'Night drive';

  @override
  String get planning_dateIdea_night_drive_about => 'Drive with the windows down and music on and no plan. Quiet roads at night feel like a secret.';

  @override
  String get planning_dateIdea_night_drive_activity1 => 'Pick a playlist you both love';

  @override
  String get planning_dateIdea_night_drive_activity2 => 'Choose a safe, quiet route';

  @override
  String get planning_dateIdea_night_drive_activity3 => 'Stop for a snack on the way';

  @override
  String get planning_dateIdea_night_drive_activity4 => 'Park somewhere with a view';

  @override
  String get planning_dateIdea_explore_a_new_town_title => 'Explore a new town';

  @override
  String get planning_dateIdea_explore_a_new_town_about => 'Visit a town or neighbourhood you have never been to. Finding it together makes it your own.';

  @override
  String get planning_dateIdea_explore_a_new_town_activity1 => 'Pick a place within an hour or two';

  @override
  String get planning_dateIdea_explore_a_new_town_activity2 => 'Wander without a map for a while';

  @override
  String get planning_dateIdea_explore_a_new_town_activity3 => 'Eat at a local spot';

  @override
  String get planning_dateIdea_explore_a_new_town_activity4 => 'Find one thing to bring home';

  @override
  String get planning_dateIdea_weekend_getaway_title => 'Weekend getaway';

  @override
  String get planning_dateIdea_weekend_getaway_about => 'Leave town for a night or two and see somewhere new. A change of scene lets you both really switch off.';

  @override
  String get planning_dateIdea_weekend_getaway_activity1 => 'Choose a place that suits your budget';

  @override
  String get planning_dateIdea_weekend_getaway_activity2 => 'Plan one thing and leave the rest open';

  @override
  String get planning_dateIdea_weekend_getaway_activity3 => 'Eat a meal you will remember';

  @override
  String get planning_dateIdea_weekend_getaway_activity4 => 'Take plenty of photos';

  @override
  String get planning_dateIdea_hot_air_balloon_title => 'Hot air balloon';

  @override
  String get planning_dateIdea_hot_air_balloon_about => 'Float above the countryside at sunrise. It is a bucket list moment you share.';

  @override
  String get planning_dateIdea_hot_air_balloon_activity1 => 'Book a flight on a clear day';

  @override
  String get planning_dateIdea_hot_air_balloon_activity2 => 'Dress warmly';

  @override
  String get planning_dateIdea_hot_air_balloon_activity3 => 'Hold hands as you rise';

  @override
  String get planning_dateIdea_hot_air_balloon_activity4 => 'Have breakfast after landing';

  @override
  String get planning_dateIdea_road_trip_title => 'Road trip';

  @override
  String get planning_dateIdea_road_trip_about => 'Pick a direction, fill the tank and go. The journey is the point.';

  @override
  String get planning_dateIdea_road_trip_activity1 => 'Make a playlist together';

  @override
  String get planning_dateIdea_road_trip_activity2 => 'Pack snacks and water';

  @override
  String get planning_dateIdea_road_trip_activity3 => 'Stop at anything interesting';

  @override
  String get planning_dateIdea_road_trip_activity4 => 'Take turns driving and navigating';

  @override
  String get planning_dateIdea_tourist_in_your_city_title => 'Tourist in your city';

  @override
  String get planning_dateIdea_tourist_in_your_city_about => 'Spend a day visiting the places visitors go to, in your own town. You will find things you have never noticed.';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity1 => 'Look up the top sights';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity2 => 'Take a photo at each';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity3 => 'Eat like a tourist';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity4 => 'Rate your own city out of ten';

  @override
  String get planning_dateIdea_amusement_park_title => 'Amusement park';

  @override
  String get planning_dateIdea_amusement_park_about => 'Ride the rides and eat the snacks like kids. Screaming together brings you closer than you would think.';

  @override
  String get planning_dateIdea_amusement_park_activity1 => 'Pick your must-do rides';

  @override
  String get planning_dateIdea_amusement_park_activity2 => 'Hold hands on the scary one';

  @override
  String get planning_dateIdea_amusement_park_activity3 => 'Share something sweet';

  @override
  String get planning_dateIdea_amusement_park_activity4 => 'Win a prize at a stall';

  @override
  String get planning_dateIdea_boat_ride_title => 'Boat ride';

  @override
  String get planning_dateIdea_boat_ride_about => 'Take a boat across a lake, river or the sea. Being on the water changes how everything looks.';

  @override
  String get planning_dateIdea_boat_ride_activity1 => 'Pick a short trip';

  @override
  String get planning_dateIdea_boat_ride_activity2 => 'Bring a light jacket';

  @override
  String get planning_dateIdea_boat_ride_activity3 => 'Watch the shore drift by';

  @override
  String get planning_dateIdea_boat_ride_activity4 => 'Share a snack on deck';

  @override
  String get planning_dateIdea_camping_title => 'Camping';

  @override
  String get planning_dateIdea_camping_about => 'Spend a night under canvas or the stars. You will cook, chat and sleep far from the noise.';

  @override
  String get planning_dateIdea_camping_activity1 => 'Pick a safe, quiet site';

  @override
  String get planning_dateIdea_camping_activity2 => 'Pack food you can cook easily';

  @override
  String get planning_dateIdea_camping_activity3 => 'Build a fire if it is allowed';

  @override
  String get planning_dateIdea_camping_activity4 => 'Wake up early to see the sunrise';

  @override
  String get planning_dateIdea_volunteer_together_title => 'Volunteer together';

  @override
  String get planning_dateIdea_volunteer_together_about => 'Give an afternoon to a cause you both care about. Helping others as a pair feels good and shows what you value.';

  @override
  String get planning_dateIdea_volunteer_together_activity1 => 'Choose a cause you share';

  @override
  String get planning_dateIdea_volunteer_together_activity2 => 'Sign up for a short shift';

  @override
  String get planning_dateIdea_volunteer_together_activity3 => 'Talk about how it felt';

  @override
  String get planning_dateIdea_volunteer_together_activity4 => 'Plan to do it again';

  @override
  String get planning_dateIdea_market_wander_title => 'Market wander';

  @override
  String get planning_dateIdea_market_wander_about => 'Stroll through a busy market with no list. Colour, noise and small treasures are everywhere.';

  @override
  String get planning_dateIdea_market_wander_activity1 => 'Set a small budget each';

  @override
  String get planning_dateIdea_market_wander_activity2 => 'Find something for each other';

  @override
  String get planning_dateIdea_market_wander_activity3 => 'Try a snack from a stall';

  @override
  String get planning_dateIdea_market_wander_activity4 => 'Bargain together';

  @override
  String get planning_dateIdea_random_bus_ride_title => 'Random bus ride';

  @override
  String get planning_dateIdea_random_bus_ride_about => 'Hop on a bus or trotro, ride to the end of the line and see what is there. It costs almost nothing.';

  @override
  String get planning_dateIdea_random_bus_ride_activity1 => 'Pick a route you have never taken';

  @override
  String get planning_dateIdea_random_bus_ride_activity2 => 'Get off at a stop that looks interesting';

  @override
  String get planning_dateIdea_random_bus_ride_activity3 => 'Find somewhere to eat';

  @override
  String get planning_dateIdea_random_bus_ride_activity4 => 'Find your way home together';

  @override
  String get planning_dateIdea_mystery_date_title => 'Mystery date';

  @override
  String get planning_dateIdea_mystery_date_about => 'One of you plans the whole day and keeps it secret. Trusting each other with the surprise is half the fun.';

  @override
  String get planning_dateIdea_mystery_date_activity1 => 'Pick who plans';

  @override
  String get planning_dateIdea_mystery_date_activity2 => 'Give only the time to meet';

  @override
  String get planning_dateIdea_mystery_date_activity3 => 'Dress for anything';

  @override
  String get planning_dateIdea_mystery_date_activity4 => 'Swap roles next time';

  @override
  String get planning_dateIdea_waterfall_trip_title => 'Waterfall trip';

  @override
  String get planning_dateIdea_waterfall_trip_about => 'Walk to a waterfall and cool off in the mist. The sound and the green around you refresh you both.';

  @override
  String get planning_dateIdea_waterfall_trip_activity1 => 'Pick a safe, well-known trail';

  @override
  String get planning_dateIdea_waterfall_trip_activity2 => 'Bring water and a snack';

  @override
  String get planning_dateIdea_waterfall_trip_activity3 => 'Take photos in the spray';

  @override
  String get planning_dateIdea_waterfall_trip_activity4 => 'Rest and enjoy the sound';

  @override
  String get planning_catScrResetTitle => 'Reset the template?';

  @override
  String get planning_catScrResetBody => 'New plans will start from Attune\'s version. Plans you already made are not changed.';

  @override
  String get planning_catScrResetConfirm => 'Reset';

  @override
  String planning_catScrDeleteTitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $name and its $count plans?',
      one: 'Delete $name and its 1 plan?',
    );
    return '$_temp0';
  }

  @override
  String get planning_catScrDeleteBody => 'You can ask support to restore it within 30 days.';

  @override
  String get planning_catScrDeleteConfirm => 'Delete';

  @override
  String get planning_catScrOptionsTooltip => 'Category options';

  @override
  String get planning_catScrMenuClosed => 'Done & archived';

  @override
  String get planning_catScrMenuEditTemplate => 'Edit template';

  @override
  String get planning_catScrMenuEdit => 'Rename or restyle';

  @override
  String get planning_catScrMenuShow => 'Show on Planning';

  @override
  String get planning_catScrMenuHide => 'Hide';

  @override
  String get planning_catScrMenuReset => 'Reset template';

  @override
  String get planning_catScrMenuDelete => 'Delete category';

  @override
  String get planning_catScrNewNote => 'New note';

  @override
  String get planning_catScrNewPlan => 'New plan';

  @override
  String get planning_catScrLoadingNotes => 'Loading notes';

  @override
  String get planning_catScrLoadingPlans => 'Loading plans';

  @override
  String get planning_catScrNoNotes => 'No notes yet';

  @override
  String get planning_catScrNoPlans => 'No plans here yet';

  @override
  String get planning_catScrNoNotesDetail => 'Write something down; you\'ll both see it.';

  @override
  String get planning_catScrNoPlansDetail => 'Start a plan and you\'ll both see it here.';

  @override
  String get planning_catScrWriteOne => 'Write one';

  @override
  String get planning_catScrStartOne => 'Start one';

  @override
  String get planning_catScrLoadingMore => 'Loading more';

  @override
  String get planning_catScrLoadMoreFailed => 'Could not load more. Try again';

  @override
  String get planning_catScrNothingFinished => 'Nothing finished yet';

  @override
  String get planning_catScrPinned => 'Pinned';

  @override
  String planning_catScrChecklistDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get planning_catScrPreviousDates => 'Previous dates';

  @override
  String planning_catScrLovedNudge(String title) {
    return 'How was $title? Add what you loved.';
  }

  @override
  String get planning_catScrLoadingDateIdeas => 'Loading date ideas';

  @override
  String get planning_catScrSurpriseUs => 'Surprise us';

  @override
  String get planning_catScrBrowseIdeas => 'Browse ideas';

  @override
  String get planning_catScrReadyTitle => 'Ready for a date night?';

  @override
  String get planning_catScrReadyBody => 'Browse ideas and plan one you\'ll both love, or tap Surprise us and we\'ll pick one for you.';

  @override
  String get planning_catScrIdeasRetry => 'Could not load ideas. Try again';

  @override
  String get planning_catScrLikesPrivate => 'Like ideas as you browse. Your likes stay private until you both like the same one.';

  @override
  String get planning_catScrLoading => 'Loading';

  @override
  String get planning_catScrNoDatesYet => 'Date nights you\'ve had will show here.';

  @override
  String get planning_guidePlusFaqQ => 'Why did my new plan start blank?';

  @override
  String get planning_guidePlusFaqA => 'Starting a plan from this template is part of Plus, so without Plus a new plan starts blank, and you can tap Use template to see Plus.';

  @override
  String get planning_guideOwnPlans_title => 'Your own plans';

  @override
  String get planning_guideOwnPlans_heading => 'How your own plans work';

  @override
  String get planning_guideOwnPlans_blocksTitle => 'The blocks in your plan';

  @override
  String get planning_guideOwnPlans_note => 'Add the blocks you need with Insert, in the bar at the bottom of your plan.';

  @override
  String get planning_guideOwnPlans_about => 'A plan in a category you made starts blank, and you choose the blocks it needs.';

  @override
  String get planning_guideOwnPlans_step1 => 'Tap + on the category page and give your plan a title.';

  @override
  String get planning_guideOwnPlans_step2 => 'Once you are in your plan, tap Insert in the bar at the bottom.';

  @override
  String get planning_guideOwnPlans_step3 => 'Tap a block, such as Checklist, Date, Place or Budget, and it goes where your cursor is.';

  @override
  String get planning_guideOwnPlans_step4 => 'You can add more blocks as your plan grows.';

  @override
  String get planning_guideOwnPlans_step5 => 'Come back any time, and your partner can add and change things too.';

  @override
  String get planning_guideOwnPlans_tip1 => 'Start with the one or two blocks you need, and add more later.';

  @override
  String get planning_guideOwnPlans_tip2 => 'A countdown counts to one date, so if your plan has more than one date, tap the countdown to pick which one it uses.';

  @override
  String get planning_guideOwnPlans_faq1Q => 'Can I make every new plan start with the same blocks?';

  @override
  String get planning_guideOwnPlans_faq1A => 'Yes, tap Edit template in the category\'s menu, and new plans can then start from it.';

  @override
  String get planning_guideOwnPlans_faq2Q => 'Where does a new block go?';

  @override
  String get planning_guideOwnPlans_faq2A => 'It goes where your cursor is, and if there is no cursor, it goes after the block you last tapped, or at the end.';

  @override
  String get planning_guideOwnPlans_faq3Q => 'Will a date show on my calendar?';

  @override
  String get planning_guideOwnPlans_faq3A => 'Yes, a date you set in a Date block shows in the Calendar tab.';

  @override
  String get planning_guideOwnPlans_faq4Q => 'Can I move or delete a block?';

  @override
  String get planning_guideOwnPlans_faq4A => 'Yes, open the block\'s menu and tap Move up, Move down or Delete.';

  @override
  String get planning_guideDateNights_title => 'Date nights';

  @override
  String get planning_guideDateNights_heading => 'How planning a date night works';

  @override
  String get planning_guideDateNights_blocksTitle => 'The blocks in your date night plan';

  @override
  String get planning_guideDateNights_note => 'Plan a night out, count down to it, and keep your memories of it.';

  @override
  String get planning_guideDateNights_about => 'Date nights helps you plan a night out, and afterwards it keeps what you loved and your photos.';

  @override
  String get planning_guideDateNights_step1 => 'When you create a date night plan, you are asked \"When\'s the date?\", and if you are not sure yet, you can tap Skip.';

  @override
  String get planning_guideDateNights_step2 => 'Fill in Where, and then write your plan in The plan.';

  @override
  String get planning_guideDateNights_step3 => 'If you have a link for the idea, add it in Idea link.';

  @override
  String get planning_guideDateNights_step4 => 'Add what you expect to spend in Expenses, which starts with Food, Drinks and Transport.';

  @override
  String get planning_guideDateNights_step5 => 'After the night, write what you loved and add your photos or videos to Memories.';

  @override
  String get planning_guideDateNights_tip1 => 'If you are not sure what to do, tap Browse ideas or Surprise us on the Date nights page.';

  @override
  String get planning_guideDateNights_tip2 => 'Add the date as soon as you know it, because the countdown starts then.';

  @override
  String get planning_guideDateNights_tip3 => 'Write what you loved soon after the night, since small things are easy to forget.';

  @override
  String get planning_guideDateNights_faq1Q => 'Can I plan a date night before I know the date?';

  @override
  String get planning_guideDateNights_faq1A => 'Yes, tap Skip when your date night plan asks for the date, and you can add the date later.';

  @override
  String get planning_guideDateNights_faq2Q => 'Will the date show on my calendar?';

  @override
  String get planning_guideDateNights_faq2A => 'Yes, the date in When shows in the Calendar tab.';

  @override
  String get planning_guideDateNights_faq3Q => 'Does my date night show on the map?';

  @override
  String get planning_guideDateNights_faq3A => 'Yes, once Where has a place, it shows as a pin on the Map tab, and when you tap the pin, it opens your date night plan.';

  @override
  String get planning_guideDateNights_faq4Q => 'Can my partner see the ideas I like?';

  @override
  String get planning_guideDateNights_faq4A => 'No, your likes are private, and an idea only shows as liked when your partner likes it too.';

  @override
  String get planning_guideDateNights_faq5Q => 'What does Surprise us do?';

  @override
  String get planning_guideDateNights_faq5A => 'It picks a date idea at random and skips any idea you planned in the last 30 days, and you can tap Another to pick again.';

  @override
  String get planning_guideDateNights_faq6Q => 'Can I add a video to Memories?';

  @override
  String get planning_guideDateNights_faq6A => 'Yes, tap Add a video, and a video can be up to 3 minutes long.';

  @override
  String get planning_guideDiet_title => 'Diet';

  @override
  String get planning_guideDiet_heading => 'How planning your meals works';

  @override
  String get planning_guideDiet_blocksTitle => 'The blocks in your meal plan';

  @override
  String get planning_guideDiet_note => 'Plan your meals for the week and cook at home more often.';

  @override
  String get planning_guideDiet_about => 'Diet helps you plan your meals for the week, and it also counts how often you cook at home.';

  @override
  String get planning_guideDiet_step1 => 'When you create a meal plan, you are asked how many times a week you want to cook at home, and you can pick from 1 to 7.';

  @override
  String get planning_guideDiet_step2 => 'Fill in the Meal plan table for each day.';

  @override
  String get planning_guideDiet_step3 => 'Add what you need to buy to Shopping.';

  @override
  String get planning_guideDiet_step4 => 'Each time you cook at home, tap Did it today on Cook at home.';

  @override
  String get planning_guideDiet_step5 => 'If you forgot a day, tap Another day and pick it.';

  @override
  String get planning_guideDiet_tip1 => 'Pick a number you can keep, and tap Times a week whenever you want to change it.';

  @override
  String get planning_guideDiet_tip2 => 'A new week starts every Monday, and last week does not carry over.';

  @override
  String get planning_guideDiet_faq1Q => 'How many times a week can I choose?';

  @override
  String get planning_guideDiet_faq1A => 'You can choose from once a week up to 7 times a week.';

  @override
  String get planning_guideDiet_faq2Q => 'Can my partner mark a day too?';

  @override
  String get planning_guideDiet_faq2A => 'Yes, you or your partner can tap Did it today, and each day counts once.';

  @override
  String get planning_guideDiet_faq3Q => 'I forgot to tap yesterday, can I fix it?';

  @override
  String get planning_guideDiet_faq3A => 'Yes, tap Another day, and you can pick any of the last 7 days.';

  @override
  String get planning_guideDiet_faq4Q => 'When does the week start again?';

  @override
  String get planning_guideDiet_faq4A => 'It starts again every Monday.';

  @override
  String get planning_guideDiet_faq5Q => 'Can I see how it has been going?';

  @override
  String get planning_guideDiet_faq5A => 'Yes, Progress over time shows each past week as a bar.';

  @override
  String get planning_guideEvents_title => 'Events';

  @override
  String get planning_guideEvents_heading => 'How planning an event works';

  @override
  String get planning_guideEvents_blocksTitle => 'The blocks in your event plan';

  @override
  String get planning_guideEvents_note => 'Plan a big day, such as a wedding or a birthday, with everything in one place.';

  @override
  String get planning_guideEvents_about => 'Events is for big days you plan with your partner, and it keeps the date, costs, bookings and guests in one plan.';

  @override
  String get planning_guideEvents_step1 => 'When you create an event plan, you pick what you are celebrating, and then you add the day if you know it.';

  @override
  String get planning_guideEvents_step2 => 'On the cover, tap the name to rename your event.';

  @override
  String get planning_guideEvents_step3 => 'Add your amounts in Expenses, whose lines start with no amounts.';

  @override
  String get planning_guideEvents_step4 => 'Work through To book, and tick each thing once it is booked.';

  @override
  String get planning_guideEvents_step5 => 'Add your guests to the Guests table.';

  @override
  String get planning_guideEvents_tip1 => 'Pick the kind when you start, because the To book list and the costs are made for that kind.';

  @override
  String get planning_guideEvents_tip2 => 'Tap a count above the guest list, such as Coming, to see just those guests.';

  @override
  String get planning_guideEvents_tip3 => 'Add your caterer, your venue and your other suppliers to Suppliers, so you or your partner can call or text them from your event plan in one tap.';

  @override
  String get planning_guideEvents_faq1Q => 'What kinds of event can I pick?';

  @override
  String get planning_guideEvents_faq1A => 'You can pick Wedding, Birthday, Anniversary, Engagement, Baby shower, Graduation, Party or Something else.';

  @override
  String get planning_guideEvents_faq2Q => 'Can I change the kind later?';

  @override
  String get planning_guideEvents_faq2A => 'Yes, tap the kind under the name on the cover, and your lists stay as they are.';

  @override
  String get planning_guideEvents_faq3Q => 'Does an anniversary have a guest list?';

  @override
  String get planning_guideEvents_faq3A => 'No, if you pick Anniversary when you start, your event plan has no Guests table.';

  @override
  String get planning_guideEvents_faq4Q => 'How many guests can I add?';

  @override
  String get planning_guideEvents_faq4A => 'You can add up to 500.';

  @override
  String get planning_guideEvents_faq5Q => 'How do I see only the guests who are coming?';

  @override
  String get planning_guideEvents_faq5A => 'Tap Coming above the list, and tap it again to see everyone.';

  @override
  String get planning_guideEvents_faq6Q => 'Can I skip the questions?';

  @override
  String get planning_guideEvents_faq6A => 'Yes, tap Skip, and your event plan then starts from the template as it is.';

  @override
  String get planning_guideBaby_title => 'Baby';

  @override
  String get planning_guideBaby_heading => 'How planning for your baby works';

  @override
  String get planning_guideBaby_blocksTitle => 'The blocks in your baby plan';

  @override
  String get planning_guideBaby_note => 'Get ready for your baby together, with the due date, the hospital bag and the nursery in one place.';

  @override
  String get planning_guideBaby_about => 'Baby is for the months before your baby arrives, and it keeps the due date, what to pack, who to call and the names you like in one plan.';

  @override
  String get planning_guideBaby_step1 => 'When you create a baby plan, add the due date if you know it, and the countdown counts to it.';

  @override
  String get planning_guideBaby_step2 => 'Tick off the hospital bag as you pack it, starting with what you need for mum.';

  @override
  String get planning_guideBaby_step3 => 'Add your midwife, your hospital and anyone else you may need to call to Midwife & hospital.';

  @override
  String get planning_guideBaby_step4 => 'Work through the Nursery list as you get each thing ready.';

  @override
  String get planning_guideBaby_step5 => 'Add names to Names we like, and heart the ones you love.';

  @override
  String get planning_guideBaby_tip1 => 'Pack the hospital bag a few weeks before the due date, so it is ready if your baby comes early.';

  @override
  String get planning_guideBaby_tip2 => 'Put the hospital and the midwife in first, so you or your partner can call them in one tap when the day comes.';

  @override
  String get planning_guideBaby_faq1Q => 'Can my partner see the names I heart?';

  @override
  String get planning_guideBaby_faq1A => 'No, your hearts are private, and a name shows as loved only when you both heart it.';

  @override
  String get planning_guideBaby_faq2Q => 'What if the due date changes?';

  @override
  String get planning_guideBaby_faq2A => 'Tap the due date and change it, and the countdown changes with it.';

  @override
  String get planning_guideBaby_faq3Q => 'Can I add things to the hospital bag?';

  @override
  String get planning_guideBaby_faq3A => 'Yes, tap Add item at the bottom of the list, and you can delete the things you do not need.';

  @override
  String get planning_guideBaby_faq4Q => 'Will the due date show on my calendar?';

  @override
  String get planning_guideBaby_faq4A => 'Yes, the due date shows in the Calendar tab.';

  @override
  String get planning_guideFamily_title => 'Family';

  @override
  String get planning_guideFamily_heading => 'How planning for your family works';

  @override
  String get planning_guideFamily_blocksTitle => 'The blocks in your family plan';

  @override
  String get planning_guideFamily_note => 'Keep track of the kids\' visits, fees and activities, and who to call, in one place.';

  @override
  String get planning_guideFamily_about => 'Family is for running family life together, such as the kids\' appointments, school fees and activities, and the people you call for them.';

  @override
  String get planning_guideFamily_step1 => 'Tap + and give your family plan a title, such as This term.';

  @override
  String get planning_guideFamily_step2 => 'Tick off the Kids list as you go, and add each child\'s own things to it.';

  @override
  String get planning_guideFamily_step3 => 'Set the next appointment, such as the doctor or the dentist, and it shows in the Calendar tab.';

  @override
  String get planning_guideFamily_step4 => 'Add the school, the doctor, the babysitter and anyone else you call to Who to call.';

  @override
  String get planning_guideFamily_tip1 => 'Start a new family plan each term, so each one keeps only what is happening now.';

  @override
  String get planning_guideFamily_tip2 => 'Add a contact to a to-do, such as Pay the school fees, so the school is one tap away when you need it.';

  @override
  String get planning_guideFamily_faq1Q => 'Can my partner add to it too?';

  @override
  String get planning_guideFamily_faq1A => 'Yes, plans are shared, so your partner can add, change or tick things off.';

  @override
  String get planning_guideFamily_faq2Q => 'How do I call someone in Who to call?';

  @override
  String get planning_guideFamily_faq2A => 'Tap the call button next to their name, or tap their name to text, email or save them to your phone.';

  @override
  String get planning_guideFamily_faq3Q => 'Can I have more than one appointment?';

  @override
  String get planning_guideFamily_faq3A => 'Yes, tap Insert and then Date to add another date, and each one shows in the Calendar tab.';

  @override
  String get planning_guideEveryday_title => 'Everyday';

  @override
  String get planning_guideEveryday_heading => 'How your everyday plans work';

  @override
  String get planning_guideEveryday_blocksTitle => 'The blocks in your everyday plan';

  @override
  String get planning_guideEveryday_note => 'A blank page for small notes and things you want to remember.';

  @override
  String get planning_guideEveryday_about => 'Everyday starts as one blank page, and you can use it for anything that does not fit another category.';

  @override
  String get planning_guideEveryday_step1 => 'Tap + and give your everyday plan a title.';

  @override
  String get planning_guideEveryday_step2 => 'Write straight into the page.';

  @override
  String get planning_guideEveryday_step3 => 'Tap Home to add headings, colours and lists.';

  @override
  String get planning_guideEveryday_step4 => 'Tap Insert to add a block, such as a checklist or a date, and it goes where your cursor is.';

  @override
  String get planning_guideEveryday_tip1 => 'Start with words only, and add blocks when you need them.';

  @override
  String get planning_guideEveryday_faq1Q => 'Can I add a checklist later?';

  @override
  String get planning_guideEveryday_faq1A => 'Yes, tap Insert and then Checklist, and it goes where your cursor is.';

  @override
  String get planning_guideEveryday_faq2Q => 'Can my partner write in it too?';

  @override
  String get planning_guideEveryday_faq2A => 'Yes, plans are shared, so your partner can add, change or delete things in it.';

  @override
  String get planning_guideEveryday_faq3Q => 'Can I put a plan away without deleting it?';

  @override
  String get planning_guideEveryday_faq3A => 'Yes, tap Put away gently in the plan\'s menu, and it moves to Done & archived, where you can open it and tap Reopen to bring it back.';

  @override
  String get planning_guideGoals_title => 'Goals';

  @override
  String get planning_guideGoals_heading => 'How your goals work';

  @override
  String get planning_guideGoals_blocksTitle => 'The blocks in your goal plan';

  @override
  String get planning_guideGoals_note => 'Pick something to work toward and track it together with your partner.';

  @override
  String get planning_guideGoals_about => 'Goals helps you work toward something with your partner, whether it is money, a number, a list of steps or a habit.';

  @override
  String get planning_guideGoals_step1 => 'When you create a goal plan, you are asked to pick a kind, which can be Reach an amount, Reach a number, Finish steps or Build a habit.';

  @override
  String get planning_guideGoals_step2 => 'Next you pick a target date, and money and number goals also ask for a target, while a habit asks how many times a week.';

  @override
  String get planning_guideGoals_step3 => 'Each time you put money or a number toward your goal, tap Add.';

  @override
  String get planning_guideGoals_step4 => 'Tick off the items in Steps, and a Finish steps goal moves along with each tick.';

  @override
  String get planning_guideGoals_step5 => 'Write why it matters to you under Why this matters to us.';

  @override
  String get planning_guideGoals_tip1 => 'If you are building a habit, tap Did it today each time you do it.';

  @override
  String get planning_guideGoals_tip2 => 'Look at Progress over time to see how your goal has moved.';

  @override
  String get planning_guideGoals_tip3 => 'Start small, because a small step each week still counts.';

  @override
  String get planning_guideGoals_faq1Q => 'What kinds of goal are there?';

  @override
  String get planning_guideGoals_faq1A => 'There are four kinds, which are Reach an amount, Reach a number, Finish steps and Build a habit.';

  @override
  String get planning_guideGoals_faq2Q => 'Can I change the kind later?';

  @override
  String get planning_guideGoals_faq2A => 'Yes, tap Change kind in the goal\'s menu, but once you have added something, a money goal cannot swap with a number or a habit.';

  @override
  String get planning_guideGoals_faq3Q => 'Does it show who added what?';

  @override
  String get planning_guideGoals_faq3A => 'Yes, each entry shows who added it and when, and nothing is added up per person.';

  @override
  String get planning_guideGoals_faq4Q => 'What happens when the goal is reached?';

  @override
  String get planning_guideGoals_faq4A => 'You and your partner each see a small celebration once, and a Goal reached card then shows at the top of your goal plan.';

  @override
  String get planning_guideGoals_faq5Q => 'Can I add a weekly check-in?';

  @override
  String get planning_guideGoals_faq5A => 'Yes, turn on Weekly check-in in the goal\'s menu, and then you and your partner can each add one line and a feeling, but it stays off until you turn it on.';

  @override
  String get planning_guideGoals_faq6Q => 'Can I take back an amount I added?';

  @override
  String get planning_guideGoals_faq6A => 'Yes, swipe it right, and tap Undo if you change your mind.';

  @override
  String get planning_guideGroceries_title => 'Groceries';

  @override
  String get planning_guideGroceries_heading => 'How your groceries list works';

  @override
  String get planning_guideGroceries_blocksTitle => 'The blocks in your groceries list';

  @override
  String get planning_guideGroceries_note => 'A shopping list that you share with your partner.';

  @override
  String get planning_guideGroceries_about => 'Groceries is a shopping list that you and your partner share.';

  @override
  String get planning_guideGroceries_step1 => 'When you create a groceries list, you are asked for your budget for the shop.';

  @override
  String get planning_guideGroceries_step2 => 'Add what you need, and each item goes under its aisle, such as Produce or Dairy.';

  @override
  String get planning_guideGroceries_step3 => 'Tap an item to add how many and a price, and the list then shows an Estimated total.';

  @override
  String get planning_guideGroceries_step4 => 'When you are at the shop, tap I\'m at the shop, and your partner gets a message asking what to add.';

  @override
  String get planning_guideGroceries_step5 => 'When you finish, tap Done shopping and type what it came to.';

  @override
  String get planning_guideGroceries_tip1 => 'If an item is in the wrong aisle, tap it and pick its aisle, and the list remembers it next time.';

  @override
  String get planning_guideGroceries_tip2 => 'If you often buy the same things, open Bought before and tap Add again.';

  @override
  String get planning_guideGroceries_faq1Q => 'What does my partner get when I\'m at the shop?';

  @override
  String get planning_guideGroceries_faq1A => 'They get a message asking if there is anything to add, and what they add shows in your shop view, marked New.';

  @override
  String get planning_guideGroceries_faq2Q => 'Can I untick something I ticked by mistake?';

  @override
  String get planning_guideGroceries_faq2A => 'Yes, in the shop view, tap the item again.';

  @override
  String get planning_guideGroceries_faq3Q => 'Where do the aisles come from?';

  @override
  String get planning_guideGroceries_faq3A => 'The app picks one from the item\'s name, such as Produce or Dairy, and anything it does not know goes under Other.';

  @override
  String get planning_guideGroceries_faq4Q => 'Can I log what I spent?';

  @override
  String get planning_guideGroceries_faq4A => 'Yes, turn on Log it as a shared expense in Done shopping, and it goes to Home & bills if you have that plan, and if not, it goes to the expenses in your groceries list.';

  @override
  String get planning_guideGroceries_faq5Q => 'Can I price an item by the kilo?';

  @override
  String get planning_guideGroceries_faq5A => 'Yes, pick a unit, such as kg or pack, and the price is then per unit.';

  @override
  String get planning_guideHomeBills_title => 'Home & bills';

  @override
  String get planning_guideHomeBills_heading => 'How planning your home and bills works';

  @override
  String get planning_guideHomeBills_blocksTitle => 'The blocks in your home and bills plan';

  @override
  String get planning_guideHomeBills_note => 'Keep track of the bills you share each month.';

  @override
  String get planning_guideHomeBills_about => 'Home & bills keeps the bills for your home in one place, so you can see what is due, what is paid and what is left.';

  @override
  String get planning_guideHomeBills_step1 => 'When you create a home and bills plan, you are asked for your monthly budget.';

  @override
  String get planning_guideHomeBills_step2 => 'Bills starts with Rent, Electricity, Water, Internet and TV, and you tap a bill to add its amount.';

  @override
  String get planning_guideHomeBills_step3 => 'Give each bill a due date, and it then shows in the Calendar tab.';

  @override
  String get planning_guideHomeBills_step4 => 'When you pay a bill, swipe it left to mark it paid.';

  @override
  String get planning_guideHomeBills_step5 => 'Tap Add expense for any other bill.';

  @override
  String get planning_guideHomeBills_tip1 => 'Give each bill a due date, and you get a reminder the day before it is due.';

  @override
  String get planning_guideHomeBills_tip2 => 'Tap Split costs in the plan\'s menu to share costs, and you can split each line equally or by an amount.';

  @override
  String get planning_guideHomeBills_tip3 => 'You can also split a line by a percentage.';

  @override
  String get planning_guideHomeBills_faq1Q => 'Does a bill repeat?';

  @override
  String get planning_guideHomeBills_faq1A => 'Yes, a bill with a due date repeats every month here, and once you pay it, it moves to its next due date.';

  @override
  String get planning_guideHomeBills_faq2Q => 'Can a bill repeat every 3 months or every year?';

  @override
  String get planning_guideHomeBills_faq2A => 'Yes, open the bill and pick one under Repeats.';

  @override
  String get planning_guideHomeBills_faq3Q => 'I marked a bill paid by mistake, can I take it back?';

  @override
  String get planning_guideHomeBills_faq3A => 'Yes, swipe it left again soon after to mark it unpaid.';

  @override
  String get planning_guideHomeBills_faq4Q => 'Will I get a reminder?';

  @override
  String get planning_guideHomeBills_faq4A => 'Yes, it comes on the morning of the day before a bill is due.';

  @override
  String get planning_guideHomeBills_faq5Q => 'What is a top-up?';

  @override
  String get planning_guideHomeBills_faq5A => 'A top-up is for things you pay ahead, such as electricity or data, so it has no due date, and you swipe it left to top it up and then say how much and who paid.';

  @override
  String get planning_guideHomeBills_faq6Q => 'Where can I keep the number for our landlord or a plumber?';

  @override
  String get planning_guideHomeBills_faq6A => 'Add them to Useful numbers in your home and bills plan, and you or your partner can then call or text them in one tap.';

  @override
  String get planning_guideNotes_title => 'Notes';

  @override
  String get planning_guideNotes_heading => 'How your notes work';

  @override
  String get planning_guideNotes_blocksTitle => 'The blocks in your note';

  @override
  String get planning_guideNotes_note => 'A blank page to write on, with room to add more when you need it.';

  @override
  String get planning_guideNotes_about => 'Notes is a blank page that you share, where you write what you want and add blocks when you need them.';

  @override
  String get planning_guideNotes_step1 => 'Tap + to start a new note.';

  @override
  String get planning_guideNotes_step2 => 'Write straight into the page.';

  @override
  String get planning_guideNotes_step3 => 'Tap Home to add headings, colours and lists.';

  @override
  String get planning_guideNotes_step4 => 'Tap Insert to add a checklist, a table, a date or more, and it goes where your cursor is.';

  @override
  String get planning_guideNotes_tip1 => 'Add blocks only when you need them, because a blank page is fine.';

  @override
  String get planning_guideNotes_tip2 => 'Your partner can add to your notes too.';

  @override
  String get planning_guideNotes_faq1Q => 'Can my partner change my note?';

  @override
  String get planning_guideNotes_faq1A => 'Yes, notes are shared, so your partner can add, change or delete things in it.';

  @override
  String get planning_guideNotes_faq2Q => 'Can I add a checklist or a photo?';

  @override
  String get planning_guideNotes_faq2A => 'Yes, tap Insert and then Checklist or Photos.';

  @override
  String get planning_guideNotes_faq3Q => 'How many photos can one Photos block hold?';

  @override
  String get planning_guideNotes_faq3A => 'It can hold up to 10.';

  @override
  String get planning_guideNotes_faq4Q => 'I deleted a note by mistake, can I get it back?';

  @override
  String get planning_guideNotes_faq4A => 'Yes, tap Undo right after you swipe it away.';

  @override
  String get planning_guideTodos_title => 'To-dos';

  @override
  String get planning_guideTodos_heading => 'How your to-dos work';

  @override
  String get planning_guideTodos_blocksTitle => 'The blocks in your to-do list';

  @override
  String get planning_guideTodos_note => 'A short list of things to do this week.';

  @override
  String get planning_guideTodos_about => 'To-dos is a short list of things to do, and its items also show in the To-dos list on the Planning page.';

  @override
  String get planning_guideTodos_step1 => 'When you create a to-do list, it starts with 3 to 5 to-dos picked from your About us answers.';

  @override
  String get planning_guideTodos_step2 => 'Tap an item to give it a due date or to say who is on it.';

  @override
  String get planning_guideTodos_step3 => 'You can also give it a reminder or a repeat.';

  @override
  String get planning_guideTodos_step4 => 'Tick an item when it is done, and swipe it right to remove it.';

  @override
  String get planning_guideTodos_step5 => 'On the Planning page, tap See all on To-dos to see every to-do.';

  @override
  String get planning_guideTodos_tip1 => 'Say who is on an item, and then only that person gets its reminder.';

  @override
  String get planning_guideTodos_tip2 => 'Remove the starter to-dos that do not fit you by swiping them right.';

  @override
  String get planning_guideTodos_faq1Q => 'Where do I see all my to-dos?';

  @override
  String get planning_guideTodos_faq1A => 'On the Planning page, tap See all on To-dos, which lists open items that have a due date or someone on them, and bills with a due date show there too.';

  @override
  String get planning_guideTodos_faq2Q => 'Does an item in my to-do list need a date to show there?';

  @override
  String get planning_guideTodos_faq2A => 'No, every open item in a to-do list shows in the list.';

  @override
  String get planning_guideTodos_faq3Q => 'When do reminders come?';

  @override
  String get planning_guideTodos_faq3A => 'They come on the morning a to-do is due, and the person on it gets one, but if nobody is on it, you and your partner each get one.';

  @override
  String get planning_guideTodos_faq4Q => 'Will I be reminded again if it is overdue?';

  @override
  String get planning_guideTodos_faq4A => 'Once, because an overdue to-do gets one more reminder within a week, and after that it is not reminded again.';

  @override
  String get planning_guideTodos_faq5Q => 'What if nobody has taken an item?';

  @override
  String get planning_guideTodos_faq5A => 'If it is due within a week, it shows under Needs you in the Calendar tab.';

  @override
  String get planning_guideTodos_faq6Q => 'Can I turn reminders off?';

  @override
  String get planning_guideTodos_faq6A => 'Yes, go to Settings, then Notifications, and turn off To-do reminders.';

  @override
  String get planning_guideTrips_title => 'Trips';

  @override
  String get planning_guideTrips_heading => 'How planning a trip works';

  @override
  String get planning_guideTrips_blocksTitle => 'The blocks in your trip plan';

  @override
  String get planning_guideTrips_note => 'Plan a trip with its dates, places, costs and what to pack.';

  @override
  String get planning_guideTrips_about => 'Trips keeps everything for a trip in one plan, including the dates, the places, the costs and the packing list.';

  @override
  String get planning_guideTrips_step1 => 'When you create a trip plan, you are asked if you know your dates, and you can also say where you are going.';

  @override
  String get planning_guideTrips_step2 => 'Once you have created your trip plan, add photos to the Cover so they show at the top.';

  @override
  String get planning_guideTrips_step3 => 'If you do not have dates yet, tap Suggest dates in Pick dates, and then tap Works for me on the ones you can do.';

  @override
  String get planning_guideTrips_step4 => 'Add what the trip costs to Expenses, which starts with Flights and Stay.';

  @override
  String get planning_guideTrips_step5 => 'Plan each day in the Itinerary, and tick off the Packing list before you go.';

  @override
  String get planning_guideTrips_tip1 => 'Once your trip has its dates, the Itinerary shows each day of the trip.';

  @override
  String get planning_guideTrips_tip2 => 'Tap Add to this day to add a plan to that day.';

  @override
  String get planning_guideTrips_tip3 => 'Add your hotel, your driver or your guide to Trip contacts, so you or your partner can call or text them from your trip plan in one tap.';

  @override
  String get planning_guideTrips_faq1Q => 'What if I do not know the dates yet?';

  @override
  String get planning_guideTrips_faq1A => 'Tap Not yet, and your trip plan keeps Pick dates so you can choose dates later.';

  @override
  String get planning_guideTrips_faq2Q => 'Why is there no Pick dates?';

  @override
  String get planning_guideTrips_faq2A => 'You gave your dates when you created your trip plan, so they are in Dates and there is nothing to pick.';

  @override
  String get planning_guideTrips_faq3Q => 'Can my partner pick dates too?';

  @override
  String get planning_guideTrips_faq3A => 'Yes, you each tap Works for me on the dates you can do, and when you both pick the same one, tap Lock it in and it becomes the date of your trip plan.';

  @override
  String get planning_guideTrips_faq4Q => 'Does the itinerary group things by day?';

  @override
  String get planning_guideTrips_faq4A => 'Yes, rows sit under their day and rows with no day sit at the end, and once your trip has its dates, empty days show too, for trips up to 31 days.';

  @override
  String get planning_guideTrips_faq5Q => 'Does my trip show on the calendar and map?';

  @override
  String get planning_guideTrips_faq5A => 'Yes, the trip\'s dates show in the Calendar tab, and a trip with a Destination shows as a pin on the Map tab.';

  @override
  String get planning_guideTrips_faq6Q => 'Do my photos keep their location?';

  @override
  String get planning_guideTrips_faq6A => 'No, location details are taken out before photos are saved.';

  @override
  String get planning_guideWishlist_title => 'Wishlist';

  @override
  String get planning_guideWishlist_heading => 'How your wishlist works';

  @override
  String get planning_guideWishlist_blocksTitle => 'The blocks in your wishlist';

  @override
  String get planning_guideWishlist_note => 'Share what you would love, so gifts are easy to choose.';

  @override
  String get planning_guideWishlist_about => 'Wishlist is a place for things you would love to have, and for gift ideas for your partner.';

  @override
  String get planning_guideWishlist_step1 => 'When you create a wishlist, you are asked for your gift budget.';

  @override
  String get planning_guideWishlist_step2 => 'Tap Add a wish and give it a name, and add a link, a price or notes if you like.';

  @override
  String get planning_guideWishlist_step3 => 'When you plan to buy one of your partner\'s wishes, tap I\'ll get this, and your partner will not see it.';

  @override
  String get planning_guideWishlist_step4 => 'Keep gift ideas for your partner with Add an idea, which only you can see.';

  @override
  String get planning_guideWishlist_step5 => 'If you bought one of your own wishes, tap I got it.';

  @override
  String get planning_guideWishlist_tip1 => 'Add a link to a wish, and it can show a picture of the item.';

  @override
  String get planning_guideWishlist_tip2 => 'Turn on Most wanted for the wishes you want most, and they show a star.';

  @override
  String get planning_guideWishlist_faq1Q => 'Will my partner know I am getting a gift?';

  @override
  String get planning_guideWishlist_faq1A => 'No, your partner does not see that anyone is getting it.';

  @override
  String get planning_guideWishlist_faq2Q => 'How does my partner find out I gave it?';

  @override
  String get planning_guideWishlist_faq2A => 'Open the wish\'s menu and tap Mark as given, and your partner then sees it as Received.';

  @override
  String get planning_guideWishlist_faq3Q => 'What if my partner removes a wish I was getting?';

  @override
  String get planning_guideWishlist_faq3A => 'It moves to your Ideas, and you also see a short note about it.';

  @override
  String get planning_guideWishlist_faq4Q => 'Can my partner see my Ideas?';

  @override
  String get planning_guideWishlist_faq4A => 'No, only you can see them.';

  @override
  String get planning_guideWishlist_faq5Q => 'I bought my own wish, what do I do?';

  @override
  String get planning_guideWishlist_faq5A => 'Tap I got it, and it moves to the bottom, marked Got it, so your partner sees you got it and nobody buys it twice, and if you change your mind, tap Not yet in the wish\'s menu.';

  @override
  String get planning_guideWishlist_faq6Q => 'What is Ours — to sort?';

  @override
  String get planning_guideWishlist_faq6A => 'Wishes that belong to nobody yet sit there, and you can move each one to My wishes or to your partner\'s wishes.';

  @override
  String planning_progressStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '$count step',
    );
    return '$_temp0';
  }

  @override
  String get planning_progressPaceFirstStepLead => 'Tick off a first step';

  @override
  String get planning_progressPaceFirstAmountLead => 'Add a first amount';

  @override
  String get planning_progressPaceFirstRest => 'to see your pace';

  @override
  String get planning_progressPaceOverdueLead => 'The date has passed';

  @override
  String get planning_progressPaceOverdueRest => 'pick a new one when you\'re ready';

  @override
  String get planning_progressPaceTodayLead => 'The date is today';

  @override
  String planning_progressPaceTodayRest(String amount) {
    return '$amount to go';
  }

  @override
  String get planning_progressPaceOnTrackLead => 'On track';

  @override
  String planning_progressPaceOnTrackRest(String date) {
    return 'for $date';
  }

  @override
  String get planning_progressPaceAheadLead => 'Ahead of pace';

  @override
  String planning_progressPaceAheadRest(String date) {
    return 'done by $date at this rate';
  }

  @override
  String get planning_progressPaceBehindLead => 'A little behind';

  @override
  String planning_progressPaceBehindDayRest(String amount) {
    return 'about $amount a day would get you there';
  }

  @override
  String planning_progressPaceBehindWeekRest(String amount) {
    return 'about $amount a week would get you there';
  }

  @override
  String get planning_progressKindMoneyTitle => 'Reach an amount';

  @override
  String get planning_progressKindMoneySubtitle => 'Add money toward a target';

  @override
  String get planning_progressKindCountTitle => 'Reach a number';

  @override
  String get planning_progressKindCountSubtitle => 'Workouts, books, anything you count';

  @override
  String get planning_progressKindChecklistTitle => 'Finish steps';

  @override
  String get planning_progressKindChecklistSubtitle => 'Fills up as this plan\'s checklist is ticked';

  @override
  String get planning_progressKindHabitTitle => 'Build a habit';

  @override
  String get planning_progressKindHabitSubtitle => 'A few times a week, fresh every Monday';

  @override
  String get planning_progressKindPickerTitle => 'What kind of goal?';

  @override
  String get planning_progressTimesAWeek => 'Times a week';

  @override
  String get planning_progressPartnerChangedProgress => 'Your partner just changed the progress. Showing theirs.';

  @override
  String get planning_progressPartnerChangedTarget => 'Your partner just changed the target. Showing theirs.';

  @override
  String get planning_progressKindCantHold => 'That kind can\'t hold what\'s already added.';

  @override
  String get planning_progressWhoYou => 'You';

  @override
  String get planning_progressWhoSomeone => 'Someone';

  @override
  String get planning_progressToday => 'Today';

  @override
  String get planning_progressYesterday => 'Yesterday';

  @override
  String get planning_progressAddTitle => 'Add to the goal';

  @override
  String get planning_progressAmount => 'Amount';

  @override
  String get planning_progressAdd => 'Add';

  @override
  String get planning_progressDeductTitle => 'Deduct from the goal';

  @override
  String get planning_progressDeduct => 'Deduct';

  @override
  String get planning_progressDeductNoteHint => 'What it was for';

  @override
  String get planning_progressNoteHintDefault => 'Birthday money';

  @override
  String get planning_progressNoteLabel => 'Note (optional)';

  @override
  String planning_progressInGoal(String amount) {
    return '$amount in this goal';
  }

  @override
  String get planning_progressChangeTargetTitle => 'Change the target';

  @override
  String get planning_progressSetTargetTitle => 'Set the target';

  @override
  String get planning_progressTargetLabel => 'Target';

  @override
  String get planning_progressTrackTitle => 'Track';

  @override
  String get planning_progressChecklistDefault => 'Checklist';

  @override
  String get planning_progressNoStepsYet => 'No steps yet';

  @override
  String get planning_progressRemoved => 'Removed';

  @override
  String get planning_progressCountedAlready => 'Already counted for that day';

  @override
  String planning_progressCountedAlreadyBy(String name) {
    return '$name already counted that day';
  }

  @override
  String get planning_progressWhichDay => 'Which day?';

  @override
  String get planning_progressAlreadyCounted => 'Already counted';

  @override
  String planning_progressThisWeek(int count) {
    return '$count this week';
  }

  @override
  String planning_progressThisWeekOf(int count, int per) {
    return '$count of $per this week';
  }

  @override
  String get planning_progressThisWeekSuffix => 'this week';

  @override
  String planning_progressThisWeekOfSuffix(int per) {
    return 'of $per this week';
  }

  @override
  String get planning_progressWeekDone => 'That\'s this week done';

  @override
  String get planning_progressCountedToday => 'Counted today';

  @override
  String get planning_progressDidItToday => 'Did it today';

  @override
  String get planning_progressAnotherDay => 'Another day';

  @override
  String get planning_progressLatest60 => 'Showing the latest 60';

  @override
  String get planning_progressRowCounted => 'Counted';

  @override
  String get planning_progressRowDeducted => 'Deducted';

  @override
  String get planning_progressRowAdded => 'Added';

  @override
  String planning_progressSemCounted(String who, String when) {
    return 'Counted, added by $who, $when';
  }

  @override
  String planning_progressSemDeducted(String amount, String who, String when) {
    return '$amount deducted by $who, $when';
  }

  @override
  String planning_progressSemAdded(String amount, String who, String when) {
    return '$amount, added by $who, $when';
  }

  @override
  String get planning_progressAddStepsPrompt => 'Add steps to a checklist in this plan';

  @override
  String planning_progressStepsDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String planning_progressSoFar(String amount) {
    return '$amount so far';
  }

  @override
  String get planning_progressSoFarSuffix => 'so far';

  @override
  String planning_progressAmountOf(String current, String target) {
    return '$current of $target';
  }

  @override
  String planning_progressSemSummary(String summary, int percent) {
    return '$summary, $percent percent';
  }

  @override
  String get planning_progressDefaultTitle => 'Progress';

  @override
  String get planning_progressReached => 'Reached 🎉';

  @override
  String planning_progressFollowsTitle(String name) {
    return 'Follows your $name checklist';
  }

  @override
  String planning_progressFollowsBody(String name) {
    return 'Each item you tick on $name counts as one step toward this goal.';
  }

  @override
  String planning_progressFollowsBodyChoose(String name) {
    return 'Each item you tick on $name counts as one step toward this goal. Tap to follow a different checklist.';
  }

  @override
  String planning_progressFollowsSem(String title, String body) {
    return '$title. $body';
  }

  @override
  String get planning_progressSetTarget => 'Set target';

  @override
  String get planning_progressChangeTarget => 'Change target';

  @override
  String planning_progressDaySemCounted(String weekday) {
    return '$weekday, counted';
  }

  @override
  String planning_progressDaySemNotYet(String weekday) {
    return '$weekday, not yet';
  }

  @override
  String get planning_progressOverTime => 'Progress over time';

  @override
  String get planning_progressCheckinTitle => 'How\'s it going?';

  @override
  String get planning_progressCheckinBody => 'Add a line for this week';

  @override
  String get planning_progressCheckinNotThisWeek => 'Not this week';

  @override
  String get planning_progressStoryTitle => 'How it\'s been going';

  @override
  String planning_progressWeekOf(String date) {
    return 'Week of $date';
  }

  @override
  String get planning_progressShowAll => 'Show all';

  @override
  String get planning_guideSectionAbout => 'What it\'s for';

  @override
  String get planning_guideSectionSteps => 'How to use it';

  @override
  String get planning_guideSectionTips => 'Tips';

  @override
  String planning_contactShareSent(String name, String chatName) {
    return '$name was sent to $chatName.';
  }

  @override
  String get planning_contactShareContactFailed => 'Your chat isn’t available right now, so the contact wasn’t sent.';

  @override
  String get planning_contactSharePlanFailed => 'Your chat isn’t available right now, so the plan wasn’t sent.';

  @override
  String get planning_contactShareSendInChat => 'Send in chat';

  @override
  String get planning_uiItemChanged => 'Your partner just changed this item. Showing theirs.';

  @override
  String get planning_uiSummaryStart => 'Start planning together';

  @override
  String planning_uiSummaryOverdue(String title) {
    return '$title was due';
  }

  @override
  String planning_uiSummaryOverdueOn(String title, String date) {
    return '$title was due $date';
  }

  @override
  String get planning_uiPickDate => 'Pick a date';

  @override
  String get planning_uiCouldNotLoad => 'Could not load this';

  @override
  String get planning_uiClosed => 'Planning is closed';

  @override
  String get planning_uiNewFromPartner => 'New from your partner';

  @override
  String get planning_uiUrlHint => 'Enter a web address, like airbnb.com/rooms/1';

  @override
  String get planning_uiMemberPartner => 'Partner';

  @override
  String get planning_uiMemberSomeone => 'Someone';

  @override
  String get planning_uiUnavailable => 'Planning unavailable.';

  @override
  String planning_tableRowTitle(int n) {
    return 'Row $n';
  }

  @override
  String get planning_tablePartnerChangedRow => 'Your partner just changed this row. Showing theirs.';

  @override
  String get planning_tableRowRemoved => 'Row removed';

  @override
  String get planning_tableUndo => 'Undo';

  @override
  String get planning_tableAddContactTitle => 'Add a contact';

  @override
  String get planning_tableAddContactSave => 'Add';

  @override
  String get planning_tableEditContact => 'Edit contact';

  @override
  String get planning_tableRemoveContactFromRow => 'Remove from this row';

  @override
  String planning_tableContactRemovedSnack(String name) {
    return 'Removed $name from this row';
  }

  @override
  String planning_tableAddContactTooltip(String column) {
    return 'Add a contact to $column';
  }

  @override
  String get planning_tableYes => 'Yes';

  @override
  String get planning_tableNo => 'No';

  @override
  String get planning_tableAddToDay => 'Add to this day';

  @override
  String get planning_tableTotal => 'Total';

  @override
  String planning_tableFilterChipSemantics(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows',
      one: '1 row',
    );
    return '$label, $_temp0, filter';
  }

  @override
  String get planning_tableDefaultTitle => 'Table';

  @override
  String get planning_tableEditColumnsTooltip => 'Edit columns';

  @override
  String get planning_tableSearchRows => 'Search rows';

  @override
  String get planning_tableNoRowsMatch => 'No rows match';

  @override
  String planning_tableShowMore(int shown, int total) {
    return 'Show $shown more of $total';
  }

  @override
  String get planning_tableTotalsForAllRows => 'Totals are for all rows';

  @override
  String get planning_tableTotalOfAll => 'Total of all: ';

  @override
  String get planning_tableAddRow => 'Add row';

  @override
  String get planning_tableEnterNumber => 'Enter a number';

  @override
  String get planning_tableEnterAmount => 'Enter an amount like 500';

  @override
  String get planning_tableNoAnswer => 'No answer';

  @override
  String get planning_tableNoDate => 'No date';

  @override
  String planning_tableClearField(String column) {
    return 'Clear $column';
  }

  @override
  String get planning_tableMe => 'Me';

  @override
  String get planning_tablePartner => 'Partner';

  @override
  String planning_tableRemovedOption(String option) {
    return '$option (removed)';
  }

  @override
  String planning_tableColumnN(int n) {
    return 'Column $n';
  }

  @override
  String get planning_tableGroupByDay => 'Group by day';

  @override
  String planning_tableOptionN(int n) {
    return 'Option $n';
  }

  @override
  String get planning_tableOptionInUse => 'In use';

  @override
  String get planning_tableRemoveOption => 'Remove option';

  @override
  String get planning_tableAddOption => 'Add option';

  @override
  String get planning_tableTypeText => 'Text';

  @override
  String get planning_tableTypeNumber => 'Number';

  @override
  String get planning_tableTypeMoney => 'Money';

  @override
  String get planning_tableTypeDate => 'Date';

  @override
  String get planning_tableTypeYesNo => 'Yes / no';

  @override
  String get planning_tableTypePerson => 'Person';

  @override
  String get planning_tableTypeChoice => 'Choice';

  @override
  String get planning_tableTypeContact => 'Contact';

  @override
  String get planning_tableOptionsNameEvery => 'Name every option in use';

  @override
  String get planning_tableOptionsAddOne => 'Add at least one option';

  @override
  String get planning_tableOptionsDiffer => 'Options must differ';

  @override
  String get planning_tableNameColumn => 'Name this column';

  @override
  String get planning_tableRemoveColumn => 'Remove column';

  @override
  String planning_tableMaxContactColumns(int max) {
    return 'A table can have up to $max Contact columns.';
  }

  @override
  String get planning_tableAddColumn => 'Add column';

  @override
  String get planning_infoMemoriesNote => 'Keep the moments from this date here: the photos and videos you took together. Already shared them online? Just add the link. You can find this date again on your calendar and map.';

  @override
  String get planning_infoIdeaLinkNote => 'Saw a date like this online? Add the link to the post, video or photo that gave you the idea, so you can both look back at it while you plan.';

  @override
  String get planning_notesReadMore => 'Read more';

  @override
  String planning_notesReadMoreSemantics(String title) {
    return 'Read more: $title';
  }

  @override
  String get planning_metaHandBackTitle => 'Hand it back';

  @override
  String get planning_metaHandBackLabel => 'A note (optional)';

  @override
  String get planning_metaHandBackHint => 'Busy this week';

  @override
  String planning_metaDue(String date) {
    return 'Due $date';
  }

  @override
  String planning_metaRepeatsTurnsSemantics(String turn) {
    return 'Repeats, taking turns, $turn';
  }

  @override
  String get planning_metaRepeats => 'Repeats';

  @override
  String get planning_metaHasNotes => 'Has notes';

  @override
  String planning_metaContactSemantics(String name) {
    return 'Contact: $name';
  }

  @override
  String planning_metaStepsDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total steps done',
      one: '$done of $total step done',
    );
    return '$_temp0';
  }

  @override
  String planning_metaTickedThis(String name) {
    return '$name ticked this';
  }

  @override
  String planning_metaSentHeart(String name) {
    return '$name sent a heart';
  }

  @override
  String planning_metaAsked(String name) {
    return 'Asked $name';
  }

  @override
  String planning_metaHandedBack(String name) {
    return '$name handed this back';
  }

  @override
  String planning_metaHandedBackNote(String name, String note) {
    return '$name handed this back: $note';
  }

  @override
  String planning_metaAskedYou(String name) {
    return '$name asked you';
  }

  @override
  String get planning_metaHandBack => 'Hand back';

  @override
  String get planning_metaHeartSent => 'Heart sent';

  @override
  String get planning_metaSendHeart => 'Send a heart';

  @override
  String get planning_recentPinned => 'Pinned';

  @override
  String get planning_recentTitle => 'Recent';

  @override
  String get planning_recentSeeAll => 'See all';

  @override
  String get planning_searchHint => 'Search your plans';

  @override
  String get planning_searchPromptTitle => 'Search your couples journal';

  @override
  String get planning_searchPromptSubtitle => 'Find words in your plans: titles, notes and list items. It needs a connection.';

  @override
  String get planning_searchFailedSubtitle => 'Your plans are still here when you clear the search.';

  @override
  String get planning_snoozeTitle => 'Remind me again';

  @override
  String get planning_snoozeNotNow => 'Not now';

  @override
  String get planning_snoozeInHour => 'In 1 hour';

  @override
  String get planning_snoozeTomorrow => 'Tomorrow morning';

  @override
  String planning_spendSemantics(String currency) {
    return 'Spending breakdown in $currency';
  }

  @override
  String get planning_spendPaid => 'Paid';

  @override
  String get planning_spendUnpaid => 'Not yet paid';

  @override
  String get planning_spendCounted => 'Counted';

  @override
  String get planning_spendLeft => 'Left in budget';

  @override
  String get planning_guideAboutSubtitle => 'What it\'s for';

  @override
  String get planning_guideStepsTitle => 'How to use it';

  @override
  String planning_guideBlocksTitle(String thing) {
    return 'The blocks in your $thing';
  }

  @override
  String get planning_guideTipsTitle => 'Tips';

  @override
  String get planning_skeletonLoadingPlans => 'Loading plans';

  @override
  String get planning_coverRename => 'Rename';

  @override
  String get planning_coverRenameLabel => 'Title';

  @override
  String get planning_coverChangeKindHint => 'Change the kind of event';

  @override
  String get planning_coverKindPrompt => 'What kind of event?';

  @override
  String get planning_entryPin => 'Pin';

  @override
  String get planning_entryUnpin => 'Unpin';

  @override
  String get planning_entryDelete => 'Delete';

  @override
  String get planning_entrySendInChat => 'Send in chat';

  @override
  String planning_entryDeleted(String title) {
    return 'Deleted $title';
  }

  @override
  String get planning_entryUndo => 'Undo';

  @override
  String get planning_ribbonHighlightNone => 'No highlight';

  @override
  String get planning_ribbonTextColourDefault => 'Default text colour';

  @override
  String planning_ribbonHighlightToken(String color) {
    return 'Highlight $color';
  }

  @override
  String planning_ribbonTextToken(String color) {
    return 'Text $color';
  }

  @override
  String get planning_ribbonColorYellow => 'yellow';

  @override
  String get planning_ribbonColorGreen => 'green';

  @override
  String get planning_ribbonColorBlue => 'blue';

  @override
  String get planning_ribbonColorPink => 'pink';

  @override
  String get planning_ribbonColorPurple => 'purple';

  @override
  String get planning_ribbonParagraphStyle => 'Paragraph style';

  @override
  String get planning_ribbonNormalText => 'Normal text';

  @override
  String planning_ribbonHeadingLevel(int level) {
    return 'Heading $level';
  }

  @override
  String get planning_ribbonHeadingsOwnSize => 'Headings have their own size. Choose Normal text in Heading to size it.';

  @override
  String get planning_ribbonTextSize => 'Text size';

  @override
  String get planning_ribbonSizeSmall => 'Small';

  @override
  String get planning_ribbonSizeNormal => 'Normal';

  @override
  String get planning_ribbonSizeLarge => 'Large';

  @override
  String get planning_ribbonSizeHuge => 'Huge';

  @override
  String get planning_ribbonTapIntoText => 'Tap into text to format it';

  @override
  String get planning_ribbonHeading => 'Heading';

  @override
  String get planning_ribbonHighlight => 'Highlight';

  @override
  String get planning_ribbonTextColour => 'Text colour';

  @override
  String get planning_ribbonHome => 'Home';

  @override
  String get planning_ribbonInsert => 'Insert';

  @override
  String get planning_billAmountError => 'Enter an amount like 250';

  @override
  String get planning_billAmountLabel => 'Amount';

  @override
  String get planning_billAmountPaidBy => 'Paid by';

  @override
  String get planning_billSpendYou => 'You';

  @override
  String get planning_billSpendMonth => 'Month';

  @override
  String get planning_billSpendQuarter => 'Quarter';

  @override
  String get planning_billSpendYear => 'Year';

  @override
  String get planning_billSpendPrevious => 'Previous';

  @override
  String get planning_billSpendNext => 'Next';

  @override
  String get planning_billSpendLoadError => 'Couldn\'t load what was spent.';

  @override
  String get planning_billSpendLoading => 'Loading what was spent';

  @override
  String get planning_billSpendEmpty => 'Nothing paid in this period.';

  @override
  String get planning_billSpendTotal => 'Total';

  @override
  String get planning_toolTrayText => 'Text';

  @override
  String get planning_toolTrayChecklist => 'Checklist';

  @override
  String get planning_toolTrayDate => 'Date';

  @override
  String get planning_toolTrayTable => 'Table';

  @override
  String get planning_toolTrayPhotos => 'Photos';

  @override
  String get planning_toolTrayLink => 'Link';

  @override
  String get planning_toolTrayPlace => 'Place';

  @override
  String get planning_toolTrayExpenses => 'Expenses';

  @override
  String get planning_toolTrayBudget => 'Budget';

  @override
  String get planning_toolTrayDatePoll => 'Date poll';

  @override
  String get planning_toolTrayCountdown => 'Countdown';

  @override
  String get planning_toolTrayProgress => 'Progress';

  @override
  String get planning_toolTrayDualClock => 'Dual clock';

  @override
  String get planning_toolTrayContacts => 'Contacts';

  @override
  String get planning_toolTrayWishlist => 'Wishlist';

  @override
  String get planning_toolTrayPickList => 'Heart privately';

  @override
  String get planning_toolTrayBlock => 'Block';

  @override
  String get planning_conflictTitle => 'Your partner just changed this';

  @override
  String get planning_conflictTheirVersion => 'Their version:';

  @override
  String get planning_conflictYourVersion => 'Your version:';

  @override
  String get planning_conflictEmpty => '(empty)';

  @override
  String get planning_conflictKeepMine => 'Keep mine';

  @override
  String get planning_conflictUseTheirs => 'Use theirs';

  @override
  String get planning_conflictCopyMine => 'Copy mine, then use theirs';

  @override
  String get planning_dateBlockChanged => 'Your partner just changed this date. Showing theirs.';

  @override
  String get planning_dateBlockSingle => 'A single date';

  @override
  String get planning_dateBlockRange => 'A start and an end date';

  @override
  String get planning_dateBlockRemove => 'Remove the date';

  @override
  String get planning_dateBlockEditHint => 'Change or remove the date';

  @override
  String get planning_dateBlockPick => 'Pick a date';

  @override
  String get planning_datePollSuggest => 'Suggest dates';

  @override
  String get planning_datePollRemoved => 'Dates removed';

  @override
  String get planning_datePollEmpty => 'Suggest a few dates and vote on what works.';

  @override
  String planning_datePollWorksFor(String name) {
    return 'Works for $name';
  }

  @override
  String get planning_datePollWorksForMe => 'Works for me';

  @override
  String get planning_dualClockWaiting => 'Your partner\'s time shows here when they share their location.';

  @override
  String get planning_dualClockYou => 'You';

  @override
  String get planning_dualClockThem => 'Them';

  @override
  String get planning_doneShoppingTitle => 'Done shopping';

  @override
  String get planning_doneShoppingTotalLabel => 'What it came to';

  @override
  String get planning_doneShoppingTotalError => 'Type the total';

  @override
  String get planning_doneShoppingLog => 'Log it as a shared expense';

  @override
  String get planning_doneShoppingGoesUnknown => 'Goes to Home & bills if you have it, or this plan\'s expenses';

  @override
  String planning_doneShoppingGoesBills(String title) {
    return 'Goes to $title in Home & bills';
  }

  @override
  String get planning_doneShoppingGoesPlan => 'Goes to this plan\'s expenses';

  @override
  String get planning_goalFeelingGreat => 'Great 😄';

  @override
  String get planning_goalFeelingGood => 'Good 🙂';

  @override
  String get planning_goalFeelingOkay => 'Okay 😐';

  @override
  String get planning_goalFeelingHard => 'Hard 😕';

  @override
  String get planning_goalCheckinTitle => 'How\'s it going?';

  @override
  String get planning_goalCheckinLabel => 'This week';

  @override
  String get planning_goalCheckinHint => 'One line about this week';

  @override
  String get planning_goalCheckinDelete => 'Delete';

  @override
  String planning_goalReachedWinTitle(String title) {
    return 'We reached: $title';
  }

  @override
  String get planning_goalReachedTitle => 'Goal reached';

  @override
  String planning_goalReachedBody(String couple, String title) {
    return '$couple reached \"$title\"';
  }

  @override
  String get planning_goalReachedShare => 'Share a win';

  @override
  String get planning_goalReachedClose => 'Close';

  @override
  String get planning_placeBlockChoose => 'Choose a place';

  @override
  String get planning_placeBlockChange => 'Change place';

  @override
  String get planning_placeBlockOpenMaps => 'Open in Maps';

  @override
  String get planning_placeBlockSearchUnavailable => 'Search isn\'t available right now. You can still save the name.';

  @override
  String planning_placeBlockUseTyped(String typed) {
    return 'Use \"$typed\"';
  }

  @override
  String get planning_placeBlockNoPin => 'Without a map pin';

  @override
  String get planning_categoryEditorEdit => 'Edit category';

  @override
  String get planning_categoryEditorName => 'Name';

  @override
  String get planning_categoryEditorNameHint => 'Moving house';

  @override
  String get planning_categoryEditorIconHeading => 'Icon';

  @override
  String planning_categoryEditorIconLabel(String name) {
    return 'Icon $name';
  }

  @override
  String get planning_categoryEditorColourHeading => 'Colour';

  @override
  String planning_categoryEditorColourLabel(String name) {
    return 'Colour $name';
  }

  @override
  String get planning_startPlanTitle => 'Start a plan';

  @override
  String get planning_startPlanIntro => 'Which kind of plan? It opens in Planning, ready for lists, a budget and a countdown.';

  @override
  String get planning_startPlanLoadError => 'Couldn\'t load your plans.';

  @override
  String planning_categoryTilePlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans',
      one: '$count plan',
    );
    return '$_temp0';
  }

  @override
  String planning_categoryTileMore(String name) {
    return 'More for $name';
  }

  @override
  String get planning_categoryTileOpen => 'Open';

  @override
  String get planning_categoryTileMoveUp => 'Move up';

  @override
  String get planning_categoryTileMoveDown => 'Move down';

  @override
  String get planning_categoryTileHide => 'Hide';

  @override
  String get planning_categoryTileShow => 'Show again';

  @override
  String get planning_contactFieldAdd => 'Add a contact';

  @override
  String get planning_contactFieldEdit => 'Edit contact';

  @override
  String get planning_contactFieldAddSave => 'Add';

  @override
  String get planning_contactFieldNone => 'No contact yet';

  @override
  String planning_contactFieldRemove(String name) {
    return 'Remove $name';
  }

  @override
  String planning_contactCall(String name) {
    return 'Call $name';
  }

  @override
  String get planning_contactChipHint => 'Opens what you can do with this contact';

  @override
  String get planning_entScrRemindAgain => 'We\'ll remind you again.';

  @override
  String planning_entScrOfflineRemoved(String name) {
    return 'Something you changed offline was removed by $name.';
  }

  @override
  String get planning_entScrOfflineRemovedNoName => 'Something you changed offline was removed by your partner.';

  @override
  String planning_entScrConflictTitle(String name) {
    return '$name changed this too';
  }

  @override
  String get planning_entScrConflictTitleNoName => 'Your partner changed this too';

  @override
  String get planning_entScrPutAwaySnack => 'Put away. It\'s in Done & archived.';

  @override
  String get planning_entScrUndo => 'Undo';

  @override
  String planning_entScrDeleted(String title) {
    return 'Deleted $title';
  }

  @override
  String get planning_entScrBlockRemoved => 'Block removed';

  @override
  String get planning_entScrAddLinkTitle => 'Add a link';

  @override
  String get planning_entScrAddLinkLabel => 'Web address';

  @override
  String get planning_entScrAddLinkHint => 'airbnb.com/rooms/…';

  @override
  String get planning_entScrChoosingTitle => 'What are you choosing?';

  @override
  String get planning_entScrChoosingNames => 'Names';

  @override
  String get planning_entScrChoosingNamesHint => 'Hearts stay private until you both love one';

  @override
  String get planning_entScrChoosingIdeas => 'Ideas';

  @override
  String get planning_entScrChoosingIdeasHint => 'Likes stay private until you both like one';

  @override
  String get planning_entScrPickListNames => 'Names we like';

  @override
  String get planning_entScrPickListIdeas => 'Ideas';

  @override
  String get planning_entScrGoalMoney => 'Saving money';

  @override
  String get planning_entScrGoalMoneyHint => 'Add amounts toward a target';

  @override
  String get planning_entScrGoalCount => 'Counting something';

  @override
  String get planning_entScrGoalCountHint => 'Workouts, books, nights cooked at home';

  @override
  String get planning_entScrGoalChecklist => 'Following a checklist';

  @override
  String get planning_entScrGoalChecklistHint => 'Fills up as this plan\'s checklist is ticked';

  @override
  String get planning_entScrNewerVersion => 'This block needs a newer version of Attune.';

  @override
  String get planning_entScrSearchIdeas => 'Search ideas';

  @override
  String get planning_entScrPlanOptions => 'Plan options';

  @override
  String get planning_entScrMenuSendInChat => 'Send in chat';

  @override
  String get planning_entScrMenuDone => 'Mark done';

  @override
  String get planning_entScrMenuReopen => 'Reopen';

  @override
  String get planning_entScrMenuPutAway => 'Put away gently';

  @override
  String get planning_entScrMenuNext => 'Start next one';

  @override
  String get planning_entScrMenuSplitOn => 'Split costs';

  @override
  String get planning_entScrMenuSplitOff => 'Stop splitting costs';

  @override
  String planning_entScrMenuTellMe(String name) {
    return 'Tell me when $name changes this plan';
  }

  @override
  String get planning_entScrMenuTellMeNoName => 'Tell me when your partner changes this plan';

  @override
  String get planning_entScrMenuDelete => 'Delete';

  @override
  String get planning_entScrLoadingPlan => 'Loading plan';

  @override
  String planning_entScrBlockOptions(String name) {
    return 'Options for $name';
  }

  @override
  String get planning_entScrBlockEditLink => 'Edit link';

  @override
  String get planning_entScrBlockChangeKind => 'Change kind';

  @override
  String get planning_entScrBlockCheckin => 'Weekly check-in';

  @override
  String get planning_entScrBlockUp => 'Move up';

  @override
  String get planning_entScrBlockDown => 'Move down';

  @override
  String get planning_entScrSortDue => 'Due soonest';

  @override
  String get planning_entScrSortAdded => 'Order added';

  @override
  String get planning_entScrSortLowest => 'Lowest to highest';

  @override
  String get planning_entScrSortHighest => 'Highest to lowest';

  @override
  String get planning_entScrPaidByAnyone => 'Paid by anyone';

  @override
  String planning_entScrPaidBy(String name) {
    return 'Paid by $name';
  }

  @override
  String planning_entScrChangesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to sync',
      one: '1 change waiting to sync',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrRetrySync => 'Retry sync';

  @override
  String planning_entScrChangesDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes couldn\'t be saved',
      one: '1 change couldn\'t be saved',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrTemplateNote => 'Template. New plans start from this.';

  @override
  String get planning_entScrShowDate => 'Show the date';

  @override
  String planning_entScrChecklistDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get planning_entScrShowChecklist => 'Show the checklist';

  @override
  String get planning_entScrSettleTitle => 'Settle up?';

  @override
  String get planning_entScrSettleBody => 'Marks everything so far as paid back. New expenses start a fresh balance.';

  @override
  String get planning_entScrSettleConfirm => 'Settle';

  @override
  String get planning_entScrAllEven => 'All even';

  @override
  String planning_entScrOwes(String debtor, String creditor, String amount) {
    return '$debtor owes $creditor $amount';
  }

  @override
  String get planning_entScrMarkSettled => 'Mark settled';

  @override
  String get planning_entScrTitleHint => 'Title';

  @override
  String planning_spendChangeUp(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'Up $percent% on last month',
        'quarter': 'Up $percent% on last quarter',
        'other': 'Up $percent% on last year',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeDown(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'Down $percent% on last month',
        'quarter': 'Down $percent% on last quarter',
        'other': 'Down $percent% on last year',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeSame(String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'Same as last month',
        'quarter': 'Same as last quarter',
        'other': 'Same as last year',
      },
    );
    return '$_temp0';
  }

  @override
  String get planning_billDueToday => 'Due today';

  @override
  String planning_billDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Due in $count days',
      one: 'Due in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get planning_topupToday => 'Last top-up today';

  @override
  String get planning_topupYesterday => 'Last top-up yesterday';

  @override
  String planning_topupDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last top-up $count days ago',
      one: 'Last top-up 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String planning_topupOnDate(String date) {
    return 'Last top-up on $date';
  }

  @override
  String planning_billPaidFor(String month) {
    return 'Paid for $month';
  }

  @override
  String get planning_billPaid => 'Paid';

  @override
  String get planning_itineraryNoDay => 'No day yet';

  @override
  String planning_itineraryDayNumber(int number) {
    return 'Day $number';
  }

  @override
  String get planning_pickBothLove => 'You both love this';

  @override
  String get planning_pickBothLiked => 'You both liked this';

  @override
  String planning_pickLastTime(String date) {
    return 'Last time: $date';
  }

  @override
  String planning_historyThisWeek(int count, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks shown',
      one: '1 week shown',
    );
    return 'This week $count; $_temp0';
  }

  @override
  String planning_historyThisWeekOf(int count, int target, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks shown',
      one: '1 week shown',
    );
    return 'This week $count of $target; $_temp0';
  }

  @override
  String get planning_historyNoProgress => 'No progress yet';

  @override
  String planning_historyFromTo(String from, String fromDate, String to, String toDate) {
    return 'From $from on $fromDate to $to on $toDate';
  }

  @override
  String planning_historyFromToTarget(String from, String fromDate, String to, String toDate, String target) {
    return 'From $from on $fromDate to $to on $toDate, target $target';
  }

  @override
  String planning_expenseRowN(int number) {
    return 'Row $number';
  }

  @override
  String get planning_expenseLeftInBudget => 'Left in budget';

  @override
  String get planning_expenseOther => 'Other';

  @override
  String get planning_expensePartnerChanged => 'Your partner just changed this expense. Showing theirs.';

  @override
  String get planning_expenseHowMuchThisTime => 'How much this time?';

  @override
  String get planning_expenseShowingLatest => 'Showing the latest.';

  @override
  String get planning_expenseAlreadyPaidLatest => 'Already paid. Showing the latest.';

  @override
  String planning_expenseBillPaid(String item, String month) {
    return '$item paid for $month.';
  }

  @override
  String planning_expenseBillPaidNextDue(String item, String month, String date) {
    return '$item paid for $month. Next due $date';
  }

  @override
  String get planning_expenseUndo => 'Undo';

  @override
  String get planning_expenseTopUp => 'Top up';

  @override
  String planning_expenseRemoved(String name) {
    return 'Removed $name';
  }

  @override
  String get planning_expenseNothingSpent => 'Nothing spent yet.';

  @override
  String planning_expenseNothingPaidBy(String name) {
    return 'Nothing paid by $name yet.';
  }

  @override
  String get planning_expenseItemsHeader => 'Items';

  @override
  String get planning_expensePricesHeader => 'Prices';

  @override
  String get planning_expenseMarkUnpaid => 'Mark as unpaid';

  @override
  String get planning_expenseMarkPaid => 'Mark as paid';

  @override
  String get planning_expenseDelete => 'Delete';

  @override
  String planning_expenseDue(String date) {
    return 'Due $date';
  }

  @override
  String get planning_expenseYou => 'You';

  @override
  String get planning_expenseRepeatsEvery3Months => 'Repeats every 3 months';

  @override
  String get planning_expenseRepeatsEveryYear => 'Repeats every year';

  @override
  String get planning_expenseRepeatsMonthly => 'Repeats monthly';

  @override
  String planning_expensePaidBySemantics(String name) {
    return 'Paid by $name';
  }

  @override
  String get planning_expensePaid => 'Paid';

  @override
  String get planning_expenseLeftToPay => 'Left to pay';

  @override
  String get planning_expenseTotal => 'Total';

  @override
  String get planning_expenseAllPaid => 'All paid';

  @override
  String get planning_expenseAddExpense => 'Add expense';

  @override
  String get planning_expenseEditExpense => 'Edit expense';

  @override
  String get planning_expenseDefaultTitle => 'Expenses';

  @override
  String get planning_expenseTabBills => 'Bills';

  @override
  String get planning_expenseTabSpent => 'Spent';

  @override
  String get planning_expenseKind => 'Kind';

  @override
  String get planning_expenseKindBill => 'Bill';

  @override
  String get planning_expenseKindTopUp => 'Top-up';

  @override
  String get planning_expenseKindOneOff => 'One-off';

  @override
  String get planning_expenseRepeats => 'Repeats';

  @override
  String get planning_expenseEveryMonth => 'Every month';

  @override
  String get planning_expenseEvery3Months => 'Every 3 months';

  @override
  String get planning_expenseEveryYear => 'Every year';

  @override
  String get planning_expenseRepeatsEveryMonth => 'Repeats every month';

  @override
  String get planning_expenseSayWhatFor => 'Say what it was for';

  @override
  String get planning_expenseEnterAmountLike => 'Enter an amount like 12.50';

  @override
  String get planning_expenseEnterAmount => 'Enter an amount';

  @override
  String get planning_expenseEnterShare => 'Enter their share, up to the amount';

  @override
  String get planning_expenseEnterPercent => 'Enter a percentage from 0 to 100';

  @override
  String get planning_expenseWhatFor => 'What for';

  @override
  String get planning_expenseWhatForHint => 'Dinner, taxi, tickets…';

  @override
  String get planning_expenseAmount => 'Amount';

  @override
  String get planning_expenseNoDueDate => 'No due date';

  @override
  String get planning_expenseClearDueDate => 'Clear due date';

  @override
  String get planning_expensePaidByLabel => 'Paid by';

  @override
  String get planning_expenseMe => 'Me';

  @override
  String get planning_expensePartner => 'Partner';

  @override
  String get planning_expenseSplit => 'Split';

  @override
  String get planning_expenseSplitEqual => 'Equal';

  @override
  String get planning_expenseSplitAmount => 'An amount';

  @override
  String get planning_expenseSplitPercent => 'A percentage';

  @override
  String get planning_expenseOtherShare => 'The other person\'s share';

  @override
  String get planning_expenseOtherShareHelper => 'What the one who did not pay owes';

  @override
  String get planning_expenseOtherSharePercent => 'The other person\'s share (%)';

  @override
  String get planning_expenseSplitEqually => 'Split equally';

  @override
  String get planning_ideaLibOwnGroup => 'Your own ideas';

  @override
  String get planning_ideaLibNoMatch => 'No ideas match. Try fewer filters.';

  @override
  String get planning_ideaLibNoneHere => 'No ideas here now.';

  @override
  String planning_ideaLibLike(String title) {
    return 'Like $title';
  }

  @override
  String get planning_ideaLibAbout => 'About this idea';

  @override
  String get planning_ideaLibThingsToDo => 'Things to do';

  @override
  String get planning_ideaLibAddToOurs => 'Add to our ideas';

  @override
  String get planning_ideaLibPlanThis => 'Plan this date';

  @override
  String get planning_itemDetailsYourPartner => 'your partner';

  @override
  String get planning_itemDetailsDelete => 'Delete';

  @override
  String get planning_itemDetailsRemindMeAt => 'Remind me at';

  @override
  String planning_itemDetailsAskedOnSave(String name) {
    return '$name will be asked when you save';
  }

  @override
  String planning_itemDetailsAsk(String name) {
    return 'Ask $name';
  }

  @override
  String planning_itemDetailsWhoHintSolo(String couple) {
    return 'Choose \"$couple\" when it\'s for both of you.';
  }

  @override
  String planning_itemDetailsWhoHintPick(String couple) {
    return 'Pick who will do it, or \"$couple\" if either of you can.';
  }

  @override
  String planning_itemDetailsWhoHintPickAsk(String couple, String name) {
    return 'Pick who will do it, or \"$couple\" if either of you can. Ask $name sends it to $name to accept or decline.';
  }

  @override
  String get planning_itemDetailsAddDueDate => 'Add a due date';

  @override
  String planning_itemDetailsDue(String date) {
    return 'Due $date';
  }

  @override
  String get planning_itemDetailsClearDueDate => 'Clear due date';

  @override
  String get planning_itemDetailsPriceEach => 'Price each';

  @override
  String planning_itemDetailsPricePerUnit(String unit) {
    return 'Price per $unit';
  }

  @override
  String get planning_itemDetailsPriceError => 'Type a price';

  @override
  String get planning_itemDetailsAisle => 'Aisle';

  @override
  String get planning_itemDetailsNoUnit => 'No unit';

  @override
  String get planning_itemDetailsQuantity => 'Quantity';

  @override
  String get planning_itemDetailsQuantityError => 'Type a number';

  @override
  String get planning_itemDetailsUnit => 'Unit';

  @override
  String get planning_itemDetailsTakeTurns => 'Take turns';

  @override
  String planning_itemDetailsTurnsYouFirst(String partner) {
    return 'Swaps between you and $partner each time it\'s done';
  }

  @override
  String planning_itemDetailsTurnsPartnerFirst(String partner) {
    return 'Swaps between $partner and you each time it\'s done';
  }

  @override
  String get planning_itemDetailsImportant => 'Important';

  @override
  String get planning_itemDetailsRepeatNever => 'Never';

  @override
  String get planning_itemDetailsRepeatDaily => 'Every day';

  @override
  String get planning_itemDetailsRepeatWeekly => 'Every week';

  @override
  String get planning_itemDetailsRepeatMonthly => 'Every month';

  @override
  String get planning_itemDetailsRepeatDays => 'Chosen days';

  @override
  String get planning_itemDetailsRepeat => 'Repeat';

  @override
  String get planning_itemDetailsStartsToday => 'No due date yet, so it starts today.';

  @override
  String planning_itemDetailsDaySelected(String day) {
    return '$day, selected';
  }

  @override
  String get planning_itemDetailsReminderMorning => 'On the day, in the morning';

  @override
  String get planning_itemDetailsReminderDayOf => 'On the day, at a set time';

  @override
  String get planning_itemDetailsReminderDayBefore => 'The day before, at a set time';

  @override
  String get planning_itemDetailsReminderNone => 'No reminder';

  @override
  String get planning_itemDetailsReminder => 'Reminder';

  @override
  String get planning_itemDetailsReminderNeedsDue => 'Add a due date above to get this reminder.';

  @override
  String planning_itemDetailsRemindAt(String time) {
    return 'Remind at $time';
  }

  @override
  String get planning_itemDetailsRemoveStep => 'Remove step';

  @override
  String get planning_itemDetailsNewStep => 'New step';

  @override
  String get planning_itemDetailsAddStep => 'Add a step';

  @override
  String planning_itemDetailsStepsMax(int count) {
    return '$count steps at most.';
  }

  @override
  String planning_itemDetailsAddedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get planning_itemDetailsAdded => 'Added';

  @override
  String planning_itemDetailsLastDoneBy(String name) {
    return 'Last done by $name';
  }

  @override
  String get planning_itemDetailsLastDone => 'Last done';

  @override
  String get planning_itemDetailsSave => 'Save';

  @override
  String get planning_itemDetailsCardItem => 'The item';

  @override
  String get planning_itemDetailsCardItemHint => 'What it is and how much you need. Turn on Important to keep it at the top of its section.';

  @override
  String get planning_itemDetailsItemLabel => 'Item';

  @override
  String get planning_itemDetailsItemHint => 'Milk';

  @override
  String get planning_itemDetailsItemError => 'Type the item';

  @override
  String get planning_itemDetailsCardWhere => 'Where it goes';

  @override
  String get planning_itemDetailsCardWhereAisleHint => 'Pick its aisle and your list follows the shop, so you can go round in order.';

  @override
  String get planning_itemDetailsCardWhereSectionHint => 'Give it a section, like Dairy, and it sits with the other dairy items in your list.';

  @override
  String get planning_itemDetailsSectionLabel => 'Section (optional)';

  @override
  String get planning_itemDetailsSectionHint => 'Like Produce or Dairy';

  @override
  String get planning_itemDetailsCardWho => 'Who\'s on it';

  @override
  String get planning_itemDetailsCardWhen => 'When';

  @override
  String get planning_itemDetailsCardWhenHint => 'Add a due date to get a reminder. Repeat brings it back each time it\'s ticked off.';

  @override
  String get planning_itemDetailsCardWhenHintBasic => 'A due date shows when it needs doing.';

  @override
  String get planning_itemDetailsCardSteps => 'Steps';

  @override
  String get planning_itemDetailsCardStepsHint => 'Break it into smaller steps and tick each off as you go.';

  @override
  String get planning_itemDetailsCardContact => 'Contact';

  @override
  String get planning_itemDetailsCardContactHint => 'Who to call about it, like the plumber. When they have a number, the item shows a call button.';

  @override
  String get planning_itemDetailsCardNotes => 'Notes';

  @override
  String get planning_itemDetailsCardNotesHint => 'Anything worth remembering: a brand, a size, a link.';

  @override
  String get planning_itemDetailsNotesHint => 'Anything worth remembering';

  @override
  String get planning_surpriseFinding => 'Finding a date idea';

  @override
  String get planning_surprisePicking => 'Picking a date for you…';

  @override
  String get planning_surpriseThingsToTry => 'Things to try';

  @override
  String get planning_surpriseWhen => 'When\'s the date?';

  @override
  String get planning_surpriseNotYetHint => 'Choose it together in the plan';

  @override
  String get planning_surpriseNone => 'No ideas right now.';

  @override
  String get planning_surpriseAnother => 'Another';

  @override
  String get planning_featureNote_shoppingTitle => 'At the shop';

  @override
  String get planning_featureNote_shoppingBody => 'Tap \"I\'m at the shop\" to let your partner know, and then shop aisle by aisle. If you add prices, you can see an Estimated total before you go.';

  @override
  String get planning_featureNote_checklistTitle => 'More than a tick';

  @override
  String get planning_featureNote_checklistBody => 'Tap an item to give it a due date, a reminder, a repeat or someone who\'s on it, and swipe right to remove one.';

  @override
  String get planning_featureNote_goalTitle => 'Track your goal';

  @override
  String get planning_featureNote_goalBody => 'Tap Add each time you put something toward it, and once there\'s a target and a date, the line above says how you\'re pacing. If you need to take a contribution back, swipe it right.';

  @override
  String get planning_featureNote_stepsTitle => 'Steps add up';

  @override
  String get planning_featureNote_stepsBody => 'Each item you tick on the checklist it follows moves the goal along, and once there\'s a date, the line above says how you\'re pacing.';

  @override
  String get planning_featureNote_habitTitle => 'A fresh week, every week';

  @override
  String get planning_featureNote_habitBody => 'Tap Did it today each time, or Another day for one you missed, and the week starts again every Monday.';

  @override
  String get planning_featureNote_budgetTitle => 'Budget and Breakdown';

  @override
  String get planning_featureNote_budgetBody => 'Tap Counts to choose what it adds up, which can be every expense in the plan or a single list, and Breakdown shows where the money goes.';

  @override
  String get planning_featureNote_expensesTitle => 'Paid or still to pay';

  @override
  String get planning_featureNote_expensesBody => 'Swipe left to mark an expense paid, or swipe right to delete it, and the totals show what\'s paid and what\'s left to pay.';

  @override
  String get planning_featureNote_datePollTitle => 'Pick dates together';

  @override
  String get planning_featureNote_datePollBody => 'Suggest a few dates and tap Works for me on the ones you can do, and once everyone\'s in on one, Lock it in makes it the plan\'s date.';

  @override
  String get planning_featureNote_countdownTitle => 'Counting down';

  @override
  String get planning_featureNote_countdownBody => 'Tap the countdown to count to one of the plan\'s dates or to a date of its own, and it shows how many days are left.';

  @override
  String get planning_featureNote_dualClockTitle => 'Your time and theirs';

  @override
  String get planning_featureNote_dualClockBody => 'This shows your time and your partner\'s time, with their city, and it fills in when your partner shares their location.';

  @override
  String get planning_featureNote_wishlistTitle => 'Gifts stay a surprise';

  @override
  String get planning_featureNote_wishlistBody => 'Tap I\'ll get this on your partner\'s wish, which stays a surprise until you mark it given, or tap I got it on your own wish once you\'ve bought it yourself. Ideas for your partner are gifts you\'re thinking of getting them, and only you can see them.';

  @override
  String get planning_featureNote_pickListTitle => 'Hearts stay private';

  @override
  String get planning_featureNote_pickListBody => 'What you heart or like stays private until you both pick the same one, and then it shows as a match for you both.';

  @override
  String get planning_featureNote_contactsTitle => 'Who to call';

  @override
  String get planning_featureNote_contactsBody => 'Tap a contact to call, text or email them, or to save them to your phone, and swipe right to remove one.';

  @override
  String get planning_featureNote_tableTitle => 'Make the table yours';

  @override
  String get planning_featureNote_tableBody => 'Tap the columns button to add money, dates, yes or no, and more. To edit a row, tap it, and to delete it, swipe it right.';

  @override
  String get planning_featureNote_placeTitle => 'Find your way there';

  @override
  String get planning_featureNote_placeBody => 'Tap Open in Maps to get there, and use the pencil to change the place.';

  @override
  String get planning_featureNote_linkTitle => 'Links open in place';

  @override
  String get planning_featureNote_linkBody => 'A link shows a preview, and YouTube links play right here, and you can change it with Edit link in the block\'s menu.';

  @override
  String get planning_featureNote_photoTitle => 'Your photos';

  @override
  String get planning_featureNote_photoBody => 'You can add up to 10 photos, and location details are taken out before they are saved. Swipe the pile to browse, and tap one to open it.';

  @override
  String get planning_featureNote_dateTitle => 'On your calendar';

  @override
  String get planning_featureNote_dateBody => 'A date you set here shows on your shared calendar, with a countdown under it, and you can pick a single day or a start and an end.';

  @override
  String get planning_featureNote_textTitle => 'Write it your way';

  @override
  String get planning_featureNote_textBody => 'Tap into the text and use Home for headings, colours and lists, and Insert adds a checklist, a date or more where your cursor is.';

  @override
  String get planning_eventType_wedding => 'Wedding';

  @override
  String get planning_eventWhen_wedding => 'When\'s the wedding?';

  @override
  String get planning_eventType_birthday => 'Birthday';

  @override
  String get planning_eventWhen_birthday => 'When\'s the birthday?';

  @override
  String get planning_eventType_anniversary => 'Anniversary';

  @override
  String get planning_eventWhen_anniversary => 'When\'s the anniversary?';

  @override
  String get planning_eventType_engagement => 'Engagement';

  @override
  String get planning_eventWhen_engagement => 'When\'s the engagement?';

  @override
  String get planning_eventType_babyShower => 'Baby shower';

  @override
  String get planning_eventWhen_babyShower => 'When\'s the baby shower?';

  @override
  String get planning_eventType_graduation => 'Graduation';

  @override
  String get planning_eventWhen_graduation => 'When\'s the graduation?';

  @override
  String get planning_eventType_party => 'Party';

  @override
  String get planning_eventWhen_party => 'When\'s the party?';

  @override
  String get planning_eventType_other => 'Something else';

  @override
  String get planning_eventWhen_other => 'When\'s the day?';

  @override
  String get planning_starter_goalPrompt => 'What are you working toward?';

  @override
  String get planning_starter_datesPrompt => 'Do you know your dates?';

  @override
  String get planning_starter_eventPrompt => 'What are you celebrating?';

  @override
  String get planning_starter_dateNightPrompt => 'When\'s the date?';

  @override
  String get planning_starter_dateNightLabel => 'The date';

  @override
  String get planning_starter_babyPrompt => 'When\'s the due date?';

  @override
  String get planning_starter_babyLabel => 'Due date';

  @override
  String get planning_starter_dietPrompt => 'How many times a week do you want to cook at home?';

  @override
  String get planning_starter_groceriesPrompt => 'What\'s your budget for the shop?';

  @override
  String get planning_starter_wishlistPrompt => 'What\'s your gift budget?';

  @override
  String get planning_starter_homeBillsPrompt => 'What\'s your monthly budget?';

  @override
  String get planning_titleHint_trips => 'Lisbon in May';

  @override
  String get planning_titleHint_events => 'Harold\'s 30th birthday';

  @override
  String get planning_titleHint_dateNights => 'Picnic by the lake';

  @override
  String get planning_titleHint_goals => 'Run a 10k by June';

  @override
  String get planning_titleHint_groceries => 'Shopping for the week';

  @override
  String get planning_titleHint_homeBills => 'Bills for September';

  @override
  String get planning_titleHint_baby => 'Getting ready for baby';

  @override
  String get planning_titleHint_family => 'This school term';

  @override
  String get planning_titleHint_wedding => 'Our wedding day';

  @override
  String get planning_titleHint_wishlist => 'Things we\'d love for Christmas';

  @override
  String get planning_titleHint_diet => 'Eating well this month';

  @override
  String get planning_titleHint_everyday => 'Saturday errands';

  @override
  String get planning_titleHint_nextVisit => 'Your visit in March';

  @override
  String get planning_titleHint_notes => 'Ideas for the living room';

  @override
  String get planning_titleHint_todos => 'This weekend';

  @override
  String get planning_titleHint_default => 'Our next plan';

  @override
  String get planning_inlineTextGone => 'Your partner removed this block.';

  @override
  String planning_budgetSourceGroceries(String title) {
    return '$title (estimate)';
  }

  @override
  String planning_budgetSourceTable(String title) {
    return '$title (table)';
  }

  @override
  String planning_budgetSourceWishlist(String title) {
    return '$title (your gifts)';
  }

  @override
  String get planning_budgetShoppingList => 'Shopping list';

  @override
  String get planning_budgetWishlist => 'Wishlist';

  @override
  String planning_budgetSubGroceries(String title) {
    return '$title - estimated total';
  }

  @override
  String get planning_budgetSubTable => 'Table - all its money columns';

  @override
  String planning_budgetSubWishlist(String title) {
    return '$title - your gifts and ideas';
  }

  @override
  String get planning_budgetPartnerChanged => 'Your partner just changed the budget. Showing theirs.';

  @override
  String get planning_budgetWhatItCounts => 'What it counts';

  @override
  String get planning_budgetAllExpenses => 'All expenses';

  @override
  String get planning_budgetAllExpensesHint => 'Every expense in this plan';

  @override
  String planning_budgetNoneEstimated(String amount) {
    return 'No budget set. Estimated total: $amount';
  }

  @override
  String planning_budgetNoneSpent(String amount) {
    return 'No budget set. Spent so far: $amount';
  }

  @override
  String planning_budgetOver(String amount) {
    return '$amount over budget';
  }

  @override
  String planning_budgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String planning_budgetOf(String amount) {
    return 'of $amount';
  }

  @override
  String planning_budgetEstimatedAmount(String amount) {
    return '$amount estimated';
  }

  @override
  String planning_budgetSpentAmount(String amount) {
    return '$amount spent';
  }

  @override
  String planning_budgetAlsoEstimated(String amounts) {
    return 'Also estimated $amounts (not counted)';
  }

  @override
  String planning_budgetAlsoSpent(String amounts) {
    return 'Also spent $amounts (not counted)';
  }

  @override
  String planning_budgetCounts(String source) {
    return 'Counts: $source';
  }

  @override
  String get planning_budgetSet => 'Set budget';

  @override
  String get planning_budgetBreakdownEmpty => 'Add at least two amounts to see a breakdown.';

  @override
  String get planning_budgetTabBreakdown => 'Breakdown';

  @override
  String planning_budgetOnlyCurrency(String currency, String left) {
    return 'Only $currency amounts will count. $left won\'t.';
  }

  @override
  String planning_budgetAmountsJoin(String first, String second) {
    return '$first and $second';
  }

  @override
  String get planning_budgetEnterAmount => 'Enter an amount like 500';

  @override
  String planning_checklistRemoved(String item) {
    return 'Removed $item';
  }

  @override
  String get planning_checklistImportant => 'Important';

  @override
  String planning_checklistAssignedTo(String name) {
    return 'Assigned to $name';
  }

  @override
  String planning_checklistSemDone(String item) {
    return '$item, done';
  }

  @override
  String planning_checklistSemNotDone(String item) {
    return '$item, not done';
  }

  @override
  String planning_checklistSemPriceDone(String item, String price) {
    return '$item, $price, done';
  }

  @override
  String planning_checklistSemPriceNotDone(String item, String price) {
    return '$item, $price, not done';
  }

  @override
  String get planning_checklistMoveUp => 'Move up';

  @override
  String get planning_checklistMoveDown => 'Move down';

  @override
  String get planning_checklistReorder => 'Reorder';

  @override
  String planning_checklistDue(String date) {
    return 'Due $date';
  }

  @override
  String get planning_checklistYourPartner => 'Your partner';

  @override
  String planning_checklistOfflineNotTold(String name) {
    return 'You\'re offline, so $name wasn\'t told.';
  }

  @override
  String get planning_checklistAtTheShopButton => 'I\'m at the shop';

  @override
  String get planning_checklistYouAtShop => 'You\'re at the shop';

  @override
  String planning_checklistPartnerAtShop(String name) {
    return '$name\'s at the shop';
  }

  @override
  String planning_checklistShopSince(String time) {
    return 'since $time';
  }

  @override
  String get planning_checklistOpenShop => 'Open shop view';

  @override
  String get planning_checklistShoppingList => 'Shopping list';

  @override
  String get planning_checklistEstimatedTotal => 'Estimated total';

  @override
  String planning_checklistStillToBuy(int count) {
    return '$count still to buy';
  }

  @override
  String planning_checklistWithoutPrice(int count) {
    return '$count without a price';
  }

  @override
  String get planning_checklistBoughtBefore => 'Bought before';

  @override
  String planning_checklistAddAgainSem(String item) {
    return 'Add $item again';
  }

  @override
  String get planning_checklistAddAgain => 'Add again';

  @override
  String get planning_checklistShowAll => 'Show all';

  @override
  String get planning_checklistAddItem => 'Add item';

  @override
  String get planning_checklistDefaultTitle => 'Checklist';

  @override
  String planning_checklistDoneCount(int count) {
    return '$count done';
  }

  @override
  String get planning_contactsEmpty => 'Keep the people this plan needs here, like the caterer or the hotel, so either of you can call them in one tap.';

  @override
  String planning_contactsRemoved(String name) {
    return 'Removed $name';
  }

  @override
  String get planning_contactsRemoveFromPlan => 'Remove from this plan';

  @override
  String get planning_contactsOpenHint => 'Opens what you can do with this contact';

  @override
  String planning_contactsText(String name) {
    return 'Send a text to $name';
  }

  @override
  String get planning_linkAdd => 'Add link';

  @override
  String get planning_linkPlayVideo => 'Play video';

  @override
  String get planning_linkOpenYoutube => 'Open in YouTube';

  @override
  String planning_pickListBothLoveName(String name) {
    return 'You both love $name';
  }

  @override
  String get planning_pickListBothLiked => 'You both liked this';

  @override
  String get planning_pickListAlreadyOnList => 'That\'s already on the list.';

  @override
  String planning_pickListAddedToIdeas(String title) {
    return 'Added $title to your ideas';
  }

  @override
  String planning_pickListRemoved(String item) {
    return 'Removed $item';
  }

  @override
  String planning_pickListAddedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get planning_pickListAddedByYou => 'Added by you';

  @override
  String get planning_pickListPartnerChanged => 'Your partner just changed this. Showing theirs.';

  @override
  String get planning_pickListLovedPrivate => 'Loved, only you can see this';

  @override
  String get planning_pickListLikedPrivate => 'Liked, only you can see this';

  @override
  String planning_pickListLoveName(String name) {
    return 'Love $name';
  }

  @override
  String planning_pickListLikeIdea(String idea) {
    return 'Like $idea';
  }

  @override
  String get planning_pickListNew => 'New';

  @override
  String get planning_pickListDefaultTitleNames => 'Names we like';

  @override
  String get planning_pickListDefaultTitleIdeas => 'Ideas';

  @override
  String get planning_pickListLoadingList => 'Loading the list';

  @override
  String get planning_pickListAddNameLabel => 'Add a name';

  @override
  String get planning_pickListAddIdeaLabel => 'Add an idea';

  @override
  String get planning_pickListAddNameTooltip => 'Add name';

  @override
  String get planning_pickListAddIdeaTooltip => 'Add idea';

  @override
  String get planning_pickListTemplateNoteNames => 'Hearts are added in each plan, not the template.';

  @override
  String get planning_pickListTemplateNoteIdeas => 'Likes are added in each plan, not the template.';

  @override
  String get planning_pickListPrivacyNames => 'Your hearts are private. A name shows here as loved only when you both heart it.';

  @override
  String get planning_pickListPrivacyIdeas => 'Your likes are private. An idea shows as liked only when you both like it.';

  @override
  String get planning_pickListOnlyMyHearts => 'Only my hearts';

  @override
  String get planning_pickListOnlyMyLikes => 'Only my likes';

  @override
  String get planning_pickListSearchNames => 'Search names';

  @override
  String get planning_pickListSearchIdeas => 'Search ideas';

  @override
  String planning_pickListSearchCountNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count names',
      one: '$count name',
    );
    return '$_temp0';
  }

  @override
  String planning_pickListSearchCountIdeas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ideas',
      one: '$count idea',
    );
    return '$_temp0';
  }

  @override
  String get planning_pickListWriteSomething => 'Write something';

  @override
  String get planning_pickListSheetNameTitle => 'Name';

  @override
  String get planning_pickListSheetIdea => 'Idea';

  @override
  String get planning_pickListSheetNote => 'Note';

  @override
  String get planning_pickListSheetNoteHintNames => 'What it means, who it honours…';

  @override
  String get planning_pickListSheetNoteHintIdeas => 'Anything to remember';

  @override
  String get planning_pickListSheetLink => 'Link (optional)';

  @override
  String get planning_pickListSheetLinkHint => 'instagram.com/p/…';

  @override
  String get planning_pickListSheetDelete => 'Delete';

  @override
  String get planning_pickListSheetPlanDate => 'Plan this date';

  @override
  String get planning_pickListNoteOpensHearts => 'Opens how hearts work';

  @override
  String get planning_noteWritePlaceholder => 'Write something…';

  @override
  String get planning_noteTooLong => 'That text is too long to save. Split it into two blocks.';

  @override
  String get planning_noteFormattingRemoved => 'Some formatting is not supported here and was removed.';

  @override
  String get planning_noteCopied => 'Your text is copied.';

  @override
  String get planning_tripCoverNone => 'No cover photo yet. Use the camera to add one.';

  @override
  String get planning_tripCoverOne => 'Cover photo. Double tap to open.';

  @override
  String planning_tripCoverMany(int index, int total) {
    return 'Cover photo $index of $total. Swipe for more. Double tap to open.';
  }

  @override
  String get planning_tripCoverSeeOnMap => 'See on map';

  @override
  String get planning_tripCoverEdit => 'Edit cover';

  @override
  String get planning_tripCoverAddPhotos => 'Add photos';

  @override
  String get planning_tripCoverAddFromLink => 'Add from a link';

  @override
  String get planning_tripCoverRemove => 'Remove this photo';

  @override
  String get planning_wishlistGiveTitle => 'Mark as given?';

  @override
  String planning_wishlistGiveMessage(String partner) {
    return '$partner will see it as received.';
  }

  @override
  String get planning_wishlistGiveConfirm => 'Mark as given';

  @override
  String get planning_wishlistRemoveWishTitle => 'Remove this wish?';

  @override
  String planning_wishlistRemoveWishMessage(String wish) {
    return '\"$wish\" will be removed from the list.';
  }

  @override
  String get planning_wishlistRemove => 'Remove';

  @override
  String get planning_wishlistRemoveIdeaTitle => 'Remove this idea?';

  @override
  String planning_wishlistRemoveIdeaMessage(String idea) {
    return '\"$idea\" will be removed from your ideas.';
  }

  @override
  String get planning_wishlistYourPartner => 'Your partner';

  @override
  String get planning_wishlistTitle => 'Wishlist';

  @override
  String get planning_wishlistTemplateNote => 'Wishes are added in each plan, not the template.';

  @override
  String get planning_wishlistOptions => 'Wish options';

  @override
  String get planning_wishlistEdit => 'Edit';

  @override
  String get planning_wishlistNotYet => 'Not yet';

  @override
  String planning_wishlistNoticeGot(String who, String wish) {
    return '$who got \'$wish\' — no need to get it.';
  }

  @override
  String planning_wishlistNoticeRemoved(String who, String wish) {
    return '$who removed \'$wish\' — it\'s in your Ideas for $who.';
  }

  @override
  String get planning_wishlistSectionOurs => 'Ours — to sort';

  @override
  String get planning_wishlistGotIt => 'Got it';

  @override
  String get planning_wishlistGiven => 'Given';

  @override
  String get planning_wishlistWeGotIt => 'We got it';

  @override
  String get planning_wishlistMoveToMine => 'Move to my wishes';

  @override
  String planning_wishlistMoveToPartner(String partner) {
    return 'Move to $partner\'s wishes';
  }

  @override
  String get planning_wishlistSectionMine => 'My wishes';

  @override
  String get planning_wishlistReceived => 'Received';

  @override
  String get planning_wishlistIGotIt => 'I got it';

  @override
  String get planning_wishlistAddWish => 'Add a wish';

  @override
  String planning_wishlistSectionPartner(String partner) {
    return '$partner\'s wishes';
  }

  @override
  String planning_wishlistPartnerGotThis(String partner) {
    return '$partner got this';
  }

  @override
  String get planning_wishlistYouGave => 'You gave this';

  @override
  String get planning_wishlistGivenByPartner => 'Given';

  @override
  String get planning_wishlistYoureGetting => 'You\'re getting this';

  @override
  String get planning_wishlistIllGet => 'I\'ll get this';

  @override
  String get planning_wishlistGiftOptions => 'Gift options';

  @override
  String get planning_wishlistNotGetting => 'Not getting it after all';

  @override
  String planning_wishlistIdeasTitle(String partner) {
    return 'Ideas for $partner';
  }

  @override
  String get planning_wishlistIdeasPrivate => 'Only you can see this.';

  @override
  String get planning_wishlistIdeaOptions => 'Idea options';

  @override
  String get planning_wishlistAddIdea => 'Add an idea';

  @override
  String planning_wishlistGiftsTotal(String partner, String amount) {
    return 'Your gifts for $partner: $amount';
  }

  @override
  String get planning_wishlistDismiss => 'Dismiss';

  @override
  String get planning_wishlistMostWanted => 'Most wanted';

  @override
  String get planning_wishEditorAddWish => 'Add a wish';

  @override
  String get planning_wishEditorEditWish => 'Edit wish';

  @override
  String get planning_wishEditorChanged => 'This wish just changed. Showing the latest.';

  @override
  String planning_wishEditorAddIdea(String partner) {
    return 'Add an idea for $partner';
  }

  @override
  String get planning_wishEditorEditIdea => 'Edit idea';

  @override
  String get planning_wishEditorNameError => 'Name the wish';

  @override
  String get planning_wishEditorPriceError => 'Enter a price like 12.50';

  @override
  String get planning_wishEditorSave => 'Save';

  @override
  String get planning_wishEditorName => 'Name';

  @override
  String get planning_wishEditorNameHint => 'Headphones, a weekend away…';

  @override
  String get planning_wishEditorLink => 'Link (optional)';

  @override
  String get planning_wishEditorLinkHint => 'shop.example/item';

  @override
  String get planning_wishEditorPrice => 'Price (optional)';

  @override
  String get planning_wishEditorNotes => 'Size, colour or notes';

  @override
  String get planning_wishEditorNotesHint => 'Medium, in blue';

  @override
  String get planning_wishEditorMostWanted => 'Most wanted';

  @override
  String get planning_photoVideoUnreadable => 'That video couldn\'t be read. Try a different one.';

  @override
  String get planning_photoVideoTooBig => 'That video is too big. Try a shorter one.';

  @override
  String get planning_photoVideoTooLong => 'Videos can be up to 3 minutes. Trim it a little shorter.';

  @override
  String get planning_photoVideoTypeUnsupported => 'That video type can\'t be used. Try another.';

  @override
  String get planning_photoVideoUnusable => 'That video couldn\'t be used. Try another.';

  @override
  String get planning_photoRejectedOne => 'A photo couldn\'t be used. Try JPEG or PNG.';

  @override
  String planning_photoRejectedMany(int count) {
    return '$count photos couldn\'t be used. Try JPEG or PNG.';
  }

  @override
  String get planning_photoLinkTitle => 'Add from a link';

  @override
  String get planning_photoLinkLabel => 'Web address';

  @override
  String get planning_photoLinkHint => 'A Pinterest pin, a page or an image';

  @override
  String get planning_photoRemoveVideoTitle => 'Remove this video?';

  @override
  String get planning_photoRemovePhotoTitle => 'Remove this photo?';

  @override
  String get planning_photoRemoveMessage => 'It is removed for both of you.';

  @override
  String get planning_photoRemoveConfirm => 'Remove';

  @override
  String get planning_photoBlockTitle => 'Photos';

  @override
  String planning_photoSemMany(String media) {
    return '$media. Swipe to browse. Double tap to open.';
  }

  @override
  String planning_photoSemOne(String media) {
    return '$media. Double tap to open.';
  }

  @override
  String planning_photoAddingProgress(int n, int total) {
    return 'Adding $n of $total';
  }

  @override
  String get planning_photoAddingVideo => 'Adding the video…';

  @override
  String get planning_photoGettingPicture => 'Getting the picture…';

  @override
  String get planning_photoAddPhotos => 'Add photos';

  @override
  String get planning_photoAddVideo => 'Add a video';

  @override
  String planning_photoViewerCount(int current, int total) {
    return '$current of $total';
  }

  @override
  String get planning_photoRemoveVideoTip => 'Remove video';

  @override
  String get planning_photoRemovePhotoTip => 'Remove photo';

  @override
  String planning_photoCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String planning_photoCountVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '$count video',
    );
    return '$_temp0';
  }

  @override
  String planning_photoCountBoth(String photos, String videos) {
    return '$photos and $videos';
  }

  @override
  String get planning_photoLinkLimit => 'This holds up to 10 photos. Remove one to add another.';

  @override
  String get planning_photoLinkRateLimited => 'Too many links at once. Try again in a minute.';

  @override
  String get planning_photoLinkTooBig => 'That picture is too big. Try a smaller one.';

  @override
  String get planning_photoLinkBlockRemoved => 'This photo block was removed.';

  @override
  String get planning_photoLinkStillWorking => 'Still getting it. It\'ll appear here if it works.';

  @override
  String get planning_photoLinkNoImage => 'Couldn\'t find a picture at that link. Try the image\'s own address.';

  @override
  String get planning_photoLinkFailed => 'Couldn\'t add that photo right now. Try again in a moment.';

  @override
  String get planning_dateIdeaSection_outdoors => 'Outdoors & nature';

  @override
  String get planning_dateIdeaSection_active => 'Active & sporty';

  @override
  String get planning_dateIdeaSection_games => 'Games & play';

  @override
  String get planning_dateIdeaSection_home => 'Cosy at home';

  @override
  String get planning_dateIdeaSection_creative => 'Creative';

  @override
  String get planning_dateIdeaSection_food => 'Food & drink';

  @override
  String get planning_dateIdeaSection_culture => 'Culture & learning';

  @override
  String get planning_dateIdeaSection_relax => 'Relax & pamper';

  @override
  String get planning_dateIdeaSection_adventure => 'Adventures & outings';

  @override
  String get planning_dateIdeaFilter_free => 'Free';

  @override
  String get planning_dateIdeaFilter_atHome => 'At home';

  @override
  String get planning_dateIdeaFilter_daytime => 'Daytime';

  @override
  String get planning_dateIdeaFilter_evening => 'Evening';

  @override
  String get planning_dateIdeaFilter_rainyDay => 'Rainy day';

  @override
  String get planning_recentLoadingMore => 'Loading more';

  @override
  String get planning_shopNew => 'New';

  @override
  String get planning_shopLoadingList => 'Loading list';

  @override
  String get planning_shopTitleFallback => 'Shopping list';

  @override
  String get planning_shopAllTicked => 'Everything\'s ticked off.';

  @override
  String get planning_shopAddItem => 'Add item';

  @override
  String get planning_shopAddItemHint => 'Milk';

  @override
  String planning_shopEstimatedTotal(String amount) {
    return 'Estimated total $amount';
  }

  @override
  String get planning_shopDone => 'Done shopping';

  @override
  String get planning_shopNothingLogged => 'Nothing was logged. Try again.';

  @override
  String planning_shopLogged(String amount, String plan) {
    return 'Logged $amount in $plan';
  }

  @override
  String get planning_shopThisPlan => 'this plan';

  @override
  String get planning_shopOffline => 'You\'re offline. The trip stays open until you\'re back.';
}
