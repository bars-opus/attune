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
  String get translator_registerGentle => 'Gentle (NVC)';

  @override
  String get translator_registerPlain => 'Plain words';

  @override
  String get translator_close => 'Close';

  @override
  String get translator_finding => 'Finding a better way to say this...';

  @override
  String get translator_findingHint => 'This usually takes a moment.';

  @override
  String get translator_rewriteFailed => 'Couldn\'t rewrite. Please try again.';

  @override
  String get translator_tryAgain => 'Try again';

  @override
  String get translator_whatYouWrote => 'What you wrote';

  @override
  String get translator_oneWay => 'One way to say this';

  @override
  String get translator_suggestionNote => 'This rewrite is a suggestion — it may not capture your exact meaning. Trust your instinct.';

  @override
  String get translator_sendMine => 'Send mine';

  @override
  String get translator_sendThis => 'Send this';

  @override
  String get translator_editThis => 'Edit this';

  @override
  String get translator_helpMeSay => 'Help me say this';

  @override
  String translator_underlyingNeed(String need) {
    return 'Underlying need: $need';
  }

  @override
  String get translator_limitReached => 'You\'ve used the translator a lot today. Try again tomorrow.';

  @override
  String get translator_need_respect => 'to be heard';

  @override
  String get translator_need_fairness => 'to feel fairly treated';

  @override
  String get translator_need_affection => 'to feel valued';

  @override
  String get translator_need_security => 'to feel safe';

  @override
  String get translator_need_autonomy => 'to have space';

  @override
  String get translator_need_rest => 'for relief';

  @override
  String get translator_need_communal_obligation => 'to honour family and community';

  @override
  String get verdict_coFraming => 'This is a pattern, not a verdict on either of you. Citing it as evidence in an argument usually backfires — if you want to talk about it, ask, don\'t quote.';

  @override
  String get verdict_title => 'Your monthly summary';

  @override
  String get verdict_notEnoughBody => 'Keep using Attune at your own pace and this summary will become available when there is enough to ground it.';

  @override
  String get verdict_strengths => 'Strengths';

  @override
  String get verdict_watchAreas => 'Watch areas';

  @override
  String get verdict_conversationStarter => 'One conversation starter';

  @override
  String get verdict_dismiss => 'Dismiss';

  @override
  String get verdict_notEnoughTitle => 'Not enough shared data yet';

  @override
  String get verdict_startCheckIn => 'Start a check-in';

  @override
  String get verdict_preparing => 'Your summary is being prepared';

  @override
  String get verdict_preparingBody => 'Check back shortly to see the patterns reflected in your shared data.';

  @override
  String get verdict_unavailable => 'Your summary is unavailable right now.';

  @override
  String get verdict_unavailableBody => 'Try again later.';

  @override
  String get toolkit_repair1 => 'Can we start over?';

  @override
  String get toolkit_repair2 => 'I see my part in this.';

  @override
  String get toolkit_repair3 => 'That came out wrong.';

  @override
  String get toolkit_repair4 => 'I\'m on your side, even now.';

  @override
  String get toolkit_repair5 => 'Can we slow down?';

  @override
  String get toolkit_repair6 => 'I need a minute, then I\'m back.';

  @override
  String get toolkit_apologyLine => 'A promise isn\'t a repair; an action is.';

  @override
  String get toolkit_noForgivenessNote => 'An apology doesn\'t need to ask for anything back.';

  @override
  String get toolkit_selfSoothing => '[DRAFT] Do something absorbing: a walk, music, a shower. Try not to rehearse the argument.';

  @override
  String get toolkit_returnPrompt => 'Time to check back in';

  @override
  String toolkit_backIn(int minutes) {
    return 'Back in about $minutes min';
  }

  @override
  String get toolkit_need_respect => 'to feel respected';

  @override
  String get toolkit_need_fairness => 'things to feel fair';

  @override
  String get toolkit_need_affection => 'to feel cared for';

  @override
  String get toolkit_need_security => 'to feel safe with you';

  @override
  String get toolkit_need_autonomy => 'some space';

  @override
  String get toolkit_need_rest => 'some rest';

  @override
  String get toolkit_need_communal_obligation => 'to honour my family and community';

  @override
  String toolkit_apology_did(String did) {
    return 'I\'m sorry I $did.';
  }

  @override
  String toolkit_apology_cost(String cost) {
    return 'I know that $cost.';
  }

  @override
  String toolkit_apology_repair(String repair) {
    return 'To make it right, I\'ll $repair.';
  }

  @override
  String toolkit_apology_different(String different) {
    return 'Next time, I\'ll $different.';
  }

  @override
  String toolkit_start_feeling(String observation, String feeling) {
    return 'When $observation, I feel $feeling.';
  }

  @override
  String toolkit_start_need(String need) {
    return 'I need $need.';
  }

  @override
  String toolkit_start_request(String request) {
    return 'Would you $request?';
  }

  @override
  String get toolkit_hm_title => 'In a hard moment';

  @override
  String get toolkit_hm_subtitle => 'Each one only fills your message text field. Nothing sends by itself.';

  @override
  String get toolkit_hm_pause => 'Take a pause';

  @override
  String get toolkit_hm_pauseSub => 'Step back, with a time to return';

  @override
  String get toolkit_hm_repair => 'Repair';

  @override
  String get toolkit_hm_repairSub => 'A short line to soften things';

  @override
  String get toolkit_hm_apologise => 'Help me apologise';

  @override
  String get toolkit_hm_apologiseSub => 'In your own words';

  @override
  String get toolkit_hm_start => 'Start a conversation';

  @override
  String get toolkit_hm_startSub => 'What happened, how it felt, what you need';

  @override
  String get toolkit_sendFailed => 'Couldn\'t send it. Try again.';

  @override
  String get toolkit_pauseTitle => 'Take a pause';

  @override
  String get toolkit_pauseSubtitle => 'Only you see the timer.';

  @override
  String get toolkit_send => 'Send';

  @override
  String get toolkit_endNow => 'End now';

  @override
  String get toolkit_notNow => 'Not now';

  @override
  String get toolkit_start_subtitle => 'What happened, not who they are.';

  @override
  String get toolkit_start_whatHappened => 'What happened';

  @override
  String get toolkit_start_howFelt => 'How it felt';

  @override
  String get toolkit_start_whatNeed => 'What I need';

  @override
  String get toolkit_start_whatAsking => 'What I am asking';

  @override
  String get toolkit_addToMessage => 'Add to message';

  @override
  String get toolkit_apology_whatDid => 'What I did';

  @override
  String get toolkit_apology_whatCost => 'What it cost you';

  @override
  String get toolkit_apology_whatRepair => 'What I\'ll do to repair it';

  @override
  String get toolkit_apology_whatDifferent => 'One thing I\'ll do differently';

  @override
  String get toolkit_more => 'More';

  @override
  String get toolkit_outsidePerspective => 'A trained outside perspective';

  @override
  String get toolkit_start_whenPrefix => 'When ';

  @override
  String get toolkit_start_feelPrefix => 'I feel ';

  @override
  String get toolkit_start_wouldYouPrefix => 'Would you ';

  @override
  String get toolkit_apology_didPrefix => 'I\'m sorry I ';

  @override
  String get toolkit_apology_costPrefix => 'I know that ';

  @override
  String get toolkit_apology_repairPrefix => 'To make it right, I\'ll ';

  @override
  String get toolkit_apology_differentPrefix => 'Next time, I\'ll ';

  @override
  String get community_vs => 'vs';

  @override
  String get community_entrySubtitle => 'See what other couples are asking';

  @override
  String get community_typeThisOrThat => 'This or That';

  @override
  String get community_typeTruth => 'Truth';

  @override
  String get community_typeDare => 'Dare';

  @override
  String get community_filterAll => 'All';

  @override
  String get community_filterConnecting => 'Connecting';

  @override
  String get community_filterRomantic => 'Romantic';

  @override
  String get community_filterPlayful => 'Playful';

  @override
  String get community_filterSpicy => 'Spicy';

  @override
  String get community_toneConnecting => '💙 Connecting';

  @override
  String get community_toneRomantic => '❤️ Romantic';

  @override
  String get community_tonePlayful => '😄 Playful';

  @override
  String get community_toneSpicy => '🔥 Spicy';

  @override
  String get community_toneIntimate => '🌙 Intimate';

  @override
  String community_loadFailed(String error) {
    return 'Failed to load community questions: $error';
  }

  @override
  String get community_title => 'Community questions';

  @override
  String get community_search => 'Search questions...';

  @override
  String get community_emptyTitle => 'No community questions yet';

  @override
  String get community_emptyBody => 'Browse our featured collection\nor share your own question.';

  @override
  String get community_browseFeatured => 'Browse featured';

  @override
  String get community_createQuestion => 'Create and share a question';

  @override
  String community_saveFailed(String error) {
    return 'Failed to save: $error';
  }

  @override
  String get community_reportTitle => 'Report question';

  @override
  String get community_reportWhy => 'Why are you reporting this question?';

  @override
  String get community_cancel => 'Cancel';

  @override
  String get community_reportThanks => 'Thank you for reporting. We will review it.';

  @override
  String get community_reasonInappropriate => 'Inappropriate';

  @override
  String get community_reasonOffensive => 'Offensive';

  @override
  String get community_report => 'Report';

  @override
  String community_usedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '1 time',
    );
    return 'Used $_temp0';
  }

  @override
  String get community_saved => '✓ Saved';

  @override
  String get community_save => 'Save →';

  @override
  String get subscriptions_couplesTitle => 'Go deeper together';

  @override
  String get subscriptions_soloTitle => 'More for you';

  @override
  String get subscriptions_couplesWhat => '36 Questions, AI insights and sessions, Pulse history, more packs';

  @override
  String subscriptions_couplesCovers(String couple) {
    return 'One plan covers $couple';
  }

  @override
  String get subscriptions_soloWhat => 'Journal reflections and your own Pulse history';

  @override
  String subscriptions_soloJustYou(String couple) {
    return 'Just for you — $couple features need Couples';
  }

  @override
  String subscriptions_trialLine(String date) {
    return 'You\'re on your free month until $date. Subscribing now starts your plan today.';
  }

  @override
  String subscriptions_annualPrice(String price) {
    return '$price / year';
  }

  @override
  String subscriptions_monthlyPrice(String price) {
    return '$price / month';
  }

  @override
  String subscriptions_coveredBy(String name, String couple) {
    return '$name already covers $couple.';
  }

  @override
  String get subscriptions_upgradeLine => 'Your Solo time left counts toward it.';

  @override
  String get subscriptions_unavailable => 'Plans aren\'t available on this build.';

  @override
  String get subscriptions_loadFailed => 'Plans couldn\'t load. Try again in a moment.';

  @override
  String get subscriptions_retry => 'Try again';

  @override
  String get subscriptions_restore => 'Restore purchases';

  @override
  String get subscriptions_terms => 'Terms';

  @override
  String get subscriptions_privacy => 'Privacy';

  @override
  String get subscriptions_purchased => 'You\'re all set.';

  @override
  String get subscriptions_pending => 'We\'ll unlock it as soon as the store confirms.';

  @override
  String get subscriptions_failed => 'That didn\'t go through. If you were charged, it will show here shortly.';

  @override
  String get subscriptions_restored => 'Restored.';

  @override
  String get subscriptions_nothingToRestore => 'No purchases found for this account.';

  @override
  String get subscriptions_restoreFailed => 'Couldn\'t restore right now. Try again in a moment.';

  @override
  String get subscriptions_alreadyHaveCouples => 'You already have Couples.';

  @override
  String get subscriptions_alreadyHaveSolo => 'You already have Solo.';

  @override
  String subscriptions_otherStorePlay(String plan) {
    return 'Your $plan plan is billed by Google Play. Cancel it there so you don\'t pay for both.';
  }

  @override
  String subscriptions_otherStoreApple(String plan) {
    return 'Your $plan plan is billed by the App Store. Cancel it there so you don\'t pay for both.';
  }

  @override
  String get subscriptions_planCouples => 'Couples';

  @override
  String get subscriptions_planSolo => 'Solo';

  @override
  String get subscriptions_planFree => 'Free';

  @override
  String get subscriptions_plusName => 'Plus';

  @override
  String subscriptions_plusFeature(String feature) {
    return '$feature, Plus feature';
  }

  @override
  String get subscriptions_partOfPlus => 'This is part of Plus.';

  @override
  String get subscriptions_yourPartner => 'Your partner';

  @override
  String get subscriptions_yourPartnerLower => 'your partner';

  @override
  String subscriptions_rowTrial(String date) {
    return 'Couples — free month until $date';
  }

  @override
  String subscriptions_rowCovered(String name) {
    return 'Couples — covered by $name';
  }

  @override
  String get subscriptions_paymentProblem => 'There\'s a problem with your payment. Your plan stays on while the store retries.';

  @override
  String subscriptions_redundant(String partner, String couple) {
    return '$partner\'s plan already covers $couple, so yours isn\'t needed right now. Attune can\'t cancel it for you — you can in your store settings. The time already paid can\'t be refunded by Attune.';
  }

  @override
  String subscriptions_partnerCovers(String partner, String couple) {
    return '$partner\'s plan covers $couple.';
  }

  @override
  String subscriptions_planYearly(String plan) {
    return '$plan — yearly';
  }

  @override
  String subscriptions_planMonthly(String plan) {
    return '$plan — monthly';
  }

  @override
  String subscriptions_renewsOn(String date) {
    return 'Renews on $date';
  }

  @override
  String subscriptions_endsOn(String date) {
    return 'Ends on $date';
  }

  @override
  String get subscriptions_couplesForTwo => 'Your Couples plan is for two. You can switch to Solo or cancel in your store settings.';

  @override
  String subscriptions_freeMonthUntil(String date) {
    return 'Your free month runs until $date.';
  }

  @override
  String get subscriptions_onFree => 'You\'re on the free plan.';

  @override
  String get subscriptions_paused => 'Paused — your plan is still active.';

  @override
  String get subscriptions_plan => 'Plan';

  @override
  String subscriptions_deleteNotice(String plan) {
    return 'Deleting your account doesn\'t cancel your $plan plan — the store keeps charging until you cancel it.';
  }

  @override
  String get subscriptions_manage => 'Manage subscription';

  @override
  String get subscriptions_manageGooglePlay => 'Manage in Google Play';

  @override
  String get subscriptions_manageAppStore => 'Manage in the App Store';

  @override
  String get subscriptions_switchToSolo => 'Switch to Solo';

  @override
  String get subscriptions_seePlans => 'See plans';

  @override
  String get subscriptions_loadingPlan => 'Loading your plan';

  @override
  String get subscriptions_loadingPlans => 'Loading plans';

  @override
  String get subscriptions_seeSolo => 'See Solo';

  @override
  String get subscriptions_manageYourPlan => 'Manage your plan';

  @override
  String get subscriptions_dismiss => 'Dismiss';

  @override
  String get help_signing_in_title => 'Signing in';

  @override
  String get help_signing_in_subtitle => 'Codes, numbers and being signed out';

  @override
  String get help_signing_in_q1 => 'My code hasn\'t arrived';

  @override
  String get help_signing_in_a1 => 'Check that the country and number are right, and that your phone has signal. When the countdown ends, tap \"Send a new code\". If WhatsApp is offered for your number, you can have the code sent there instead.';

  @override
  String get help_signing_in_q2 => 'It says my code is wrong';

  @override
  String get help_signing_in_a2 => 'Use the newest code: asking for a new one replaces the one before. Check the number above the boxes too; \"Wrong number? Change it\" is under them.';

  @override
  String get help_signing_in_q3 => 'I\'ve changed my phone number';

  @override
  String get help_signing_in_a3 => 'You sign in with the number your account has, so contact support before you lose the old one if you can. We\'ll need to be sure the account is yours, and a date of birth on its own is never enough.';

  @override
  String get help_signing_in_q4 => 'Why was I signed out?';

  @override
  String get help_signing_in_a4 => 'Your session may have ended, or the phone may have been signed out from another one (\"Where you\'re signed in\"). Sign in with the same number and your account is as you left it.';

  @override
  String get help_signing_in_q5 => 'It says my account is on hold';

  @override
  String get help_signing_in_a5 => 'Sometimes we need to check an account before it can be used. If you think it\'s a mistake, contact support. A held account can still download its data or be deleted.';

  @override
  String get help_signing_in_q6 => 'It says Attune is for adults, but I am one';

  @override
  String get help_signing_in_a6 => 'Attune is for people of 18 and over. If you entered the wrong date of birth, contact support.';

  @override
  String get help_account_title => 'Your account';

  @override
  String get help_account_subtitle => 'Your details, a break, or leaving';

  @override
  String get help_account_q1 => 'How do I change my name or photo?';

  @override
  String get help_account_a1 => 'Settings, then your profile.';

  @override
  String get help_account_q2 => 'My date of birth is wrong';

  @override
  String get help_account_a2 => 'Settings, then Date of birth. You can fix it once, in the first days after you join; after that, contact support. Other people only ever see your age.';

  @override
  String get help_account_q3 => 'Can I take a break without deleting my account?';

  @override
  String get help_account_a3 => 'Yes. You can pause a shared space, log out, or turn off chat notifications. None of these delete anything.';

  @override
  String get help_account_q4 => 'How do I delete my account?';

  @override
  String get help_account_a4 => 'Settings, at the bottom: Delete account. It\'s permanent, so download your data first if you\'d like a copy.';

  @override
  String get help_partner_title => 'Linking with your partner';

  @override
  String get help_partner_subtitle => 'Invites and codes';

  @override
  String get help_partner_q1 => 'How do I invite my partner?';

  @override
  String get help_partner_a1 => 'Open the Chat tab and share your invite link or code. When they join with it, your private space opens.';

  @override
  String get help_partner_q2 => 'My partner\'s code doesn\'t work';

  @override
  String get help_partner_a2 => 'Codes have 6 letters and numbers. Check it with the person who sent it. A code stops working once it has been used or has run out, so ask them for a new one.';

  @override
  String get help_partner_q3 => 'My partner joined but I still see the invite';

  @override
  String get help_partner_a3 => 'Close Attune fully and open it again with an internet connection. If it still shows the invite, check that they used your newest code.';

  @override
  String get help_chat_title => 'Chat and messages';

  @override
  String get help_chat_subtitle => 'Sending, reading and privacy in your chat';

  @override
  String get help_notifications_title => 'Notifications';

  @override
  String get help_notifications_subtitle => 'Getting them, and what they say';

  @override
  String get help_notifications_q1 => 'I\'m not getting notifications';

  @override
  String get help_notifications_a1 => 'Open Settings, then Notifications. Check that they are on for this phone and that chat notifications are on. A focus mode or battery saver on your phone can also hold them back.';

  @override
  String get help_notifications_q2 => 'Can a notification show what my partner wrote?';

  @override
  String get help_notifications_a2 => 'Only if you turn on \"Show message previews\" in Settings, then Notifications. Otherwise it says only that there is a new message.';

  @override
  String get help_privacy_title => 'Privacy and safety';

  @override
  String get help_privacy_subtitle => 'Who sees what, and staying safe';

  @override
  String get help_dating_title => 'Dating';

  @override
  String get help_dating_subtitle => 'Introductions, matches and your profile';

  @override
  String get help_together_title => 'Plans, journal and games';

  @override
  String get help_together_subtitle => 'The things you do together';

  @override
  String get help_yourself_title => 'Just for you';

  @override
  String get help_yourself_subtitle => 'Your journal, quizzes and Healing';

  @override
  String get help_not_working_title => 'Something isn\'t working';

  @override
  String get help_not_working_subtitle => 'Slow, stuck or not loading';

  @override
  String get help_not_working_q1 => 'A screen is stuck or will not load';

  @override
  String get help_not_working_a1 => 'Check your internet, then close Attune fully and open it again. Make sure you have the newest version.';

  @override
  String get help_not_working_q2 => 'Will I lose anything if I reinstall?';

  @override
  String get help_not_working_a2 => 'What is already sent or saved is kept with your account. Drafts and anything still waiting to send on that phone can be lost, so let them finish first.';

  @override
  String get help_not_working_q3 => 'How do I report a problem?';

  @override
  String get help_not_working_a3 => 'Settings, then Send feedback, and choose \"Write to us\". Tell us what you did and what happened.';

  @override
  String get help_survey_working_veryWell => 'Very well';

  @override
  String get help_survey_working_well => 'Well';

  @override
  String get help_survey_working_okay => 'It\'s okay';

  @override
  String get help_survey_working_notWell => 'Not very well';

  @override
  String get help_survey_working_badly => 'Badly';

  @override
  String get help_survey_withoutIt_very => 'Very disappointed';

  @override
  String get help_survey_withoutIt_somewhat => 'A little disappointed';

  @override
  String get help_survey_withoutIt_not => 'I wouldn\'t mind';

  @override
  String get help_survey_feature_chat => 'Chat';

  @override
  String get help_survey_feature_stories => 'Stories';

  @override
  String get help_survey_feature_plans => 'Calendar and reminders';

  @override
  String get help_survey_feature_couplesJournal => 'Couples journal';

  @override
  String get help_survey_feature_map => 'Map';

  @override
  String get help_survey_feature_games => 'Games';

  @override
  String get help_survey_feature_pulse => 'Pulse';

  @override
  String get help_survey_feature_aiHelp => 'Ask Attune';

  @override
  String get help_survey_feature_dating => 'Dating';

  @override
  String get help_survey_feature_quizzes => 'Quizzes';

  @override
  String get help_survey_feature_reflection => 'Reflection journal';

  @override
  String get help_survey_feature_healing => 'Healing';

  @override
  String get help_survey_feature_opinions => 'Opinions';

  @override
  String get help_survey_feature_other => 'Something else';

  @override
  String get help_survey_why_hardToFind => 'It\'s hard to find';

  @override
  String get help_survey_why_confusing => 'It\'s confusing';

  @override
  String get help_survey_why_slowOrBroken => 'It\'s slow, or doesn\'t work';

  @override
  String get help_survey_why_notNeeded => 'I don\'t need it';

  @override
  String get help_survey_why_uncomfortable => 'It makes me uncomfortable';

  @override
  String get help_survey_why_missing => 'It\'s missing something';

  @override
  String get help_feedback_notRead => 'Feedback isn\'t read straight away. If you need help now, open support.';

  @override
  String get help_feedback_thanksLine => 'Thank you. A person on our team reads every one.';

  @override
  String get help_feedback_writeHint => 'Please leave out private messages and other people\'s details. We can\'t reply from here; for an answer, use Help.';

  @override
  String get help_survey_it => 'it';

  @override
  String help_survey_q_leastWhy(String feature) {
    return 'What puts you off $feature?';
  }

  @override
  String help_survey_questionOf(int number, int total, String title) {
    return 'Question $number of $total. $title';
  }

  @override
  String help_survey_chooseUpTo(int count) {
    return 'Choose up to $count.';
  }

  @override
  String help_survey_outOf10(int number) {
    return '$number out of 10';
  }

  @override
  String get help_feedback_notInStore => 'Attune isn\'t in the store yet. Thank you for wanting to rate it.';

  @override
  String get help_feedback_rate => 'Rate Attune';

  @override
  String get help_feedback_rateSub => 'In the App Store or Google Play';

  @override
  String get help_feedback_survey => 'Take a short survey';

  @override
  String get help_feedback_surveySub => 'About two minutes, and you can skip anything';

  @override
  String get help_feedback_write => 'Write to us';

  @override
  String get help_feedback_writeSub => 'A suggestion, or something that went wrong';

  @override
  String get help_feedback_title => 'Send feedback';

  @override
  String get help_feedback_openSupport => 'Open support';

  @override
  String get help_feedback_limit => 'You\'ve sent a lot today. Please try again tomorrow.';

  @override
  String get help_feedback_invalid => 'We couldn\'t send that. Try writing it differently.';

  @override
  String get help_feedback_failed => 'We couldn\'t send that. Check your connection and try again.';

  @override
  String get help_feedback_thanks => 'Thank you';

  @override
  String get help_feedback_thanksBody => 'A person on our team reads every one.';

  @override
  String get help_done => 'Done';

  @override
  String get help_feedback_pictureTooBig => 'That picture is too big. Try another.';

  @override
  String get help_feedback_hintSuggestion => 'What would make Attune better?';

  @override
  String get help_feedback_hintProblem => 'What did you do, and what happened?';

  @override
  String get help_tooLong => 'That\'s a little long. Please shorten it.';

  @override
  String get help_feedback_kindSuggestion => 'A suggestion';

  @override
  String get help_feedback_kindProblem => 'Something went wrong';

  @override
  String get help_send => 'Send';

  @override
  String get help_feedback_screenshotHint => 'Optional. Leave out private messages; we delete it after 90 days.';

  @override
  String get help_feedback_addScreenshot => 'Add a screenshot';

  @override
  String get help_feedback_screenshotAdded => 'Screenshot added';

  @override
  String get help_feedback_yourScreenshot => 'Your screenshot';

  @override
  String get help_feedback_remove => 'Remove';

  @override
  String get help_title => 'Help';

  @override
  String get help_search => 'What do you need help with?';

  @override
  String get help_noAnswers => 'No answers for that';

  @override
  String get help_noAnswersBody => 'Try other words, or ask us.';

  @override
  String get help_stillNeed => 'Still need help?';

  @override
  String get help_emailUs => 'Email us and a person will answer.';

  @override
  String get help_survey_answerOne => 'Answer at least one question to send it.';

  @override
  String get help_survey_leaveTitle => 'Leave the survey?';

  @override
  String get help_survey_leaveBody => 'Your answers won\'t be sent.';

  @override
  String get help_survey_leave => 'Leave';

  @override
  String get help_survey_keepGoing => 'Keep going';

  @override
  String get help_survey_q_working => 'How is Attune working for you?';

  @override
  String get help_survey_q_withoutIt => 'How would you feel if you could no longer use Attune?';

  @override
  String get help_survey_q_usesMost => 'What do you use most?';

  @override
  String get help_survey_q_likesLeast => 'What do you like least?';

  @override
  String get help_survey_q_improve => 'What needs the most improvement?';

  @override
  String get help_survey_q_improveHow => 'How could we make it better?';

  @override
  String get help_survey_q_addFeature => 'Is there anything you\'d add to Attune?';

  @override
  String get help_survey_q_recommend => 'How likely are you to recommend Attune to someone you trust?';

  @override
  String get help_survey_q_anythingElse => 'Anything else you want us to know?';

  @override
  String get help_survey_chooseAny => 'Choose any that fit.';

  @override
  String get help_survey_scaleHint => '0 is not at all likely, 10 is very likely.';

  @override
  String get help_survey_leaveOutPrivate => 'Please leave out private messages and names.';

  @override
  String get help_survey_nothing => 'Nothing, I like it all';

  @override
  String get help_survey_ownWords => 'In your own words';

  @override
  String get help_survey_leaveTooltip => 'Leave the survey';

  @override
  String get help_continue => 'Continue';

  @override
  String get help_skip => 'Skip';

  @override
  String get location_for15Minutes => 'For 15 minutes';

  @override
  String get location_for1Hour => 'For 1 hour';

  @override
  String get location_for8Hours => 'For 8 hours';

  @override
  String get location_updatedJustNow => 'Updated just now';

  @override
  String location_updatedMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes ago',
      one: '1 minute ago',
    );
    return 'Updated $_temp0';
  }

  @override
  String location_updatedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours ago',
      one: '1 hour ago',
    );
    return 'Updated $_temp0';
  }

  @override
  String location_stopFailed(String time) {
    return 'Attune couldn\'t reach the internet to stop sharing. Your partner may still see your last location until you\'re back online. Sharing stops then, or at $time at the latest.';
  }

  @override
  String location_requestTooSoon(String time) {
    return 'You asked a little while ago. You can ask again after $time.';
  }

  @override
  String get location_requestNotOpen => 'You can\'t ask where your partner is in this chat right now.';

  @override
  String get location_requestFailed => 'Your request wasn\'t sent. Check your connection and try again.';

  @override
  String get location_youAskedPartner => 'You asked your partner where they are';

  @override
  String location_youAskedName(String name) {
    return 'You asked $name where they are';
  }

  @override
  String get location_partnerWouldLikePartner => 'Your partner would like to know where you are';

  @override
  String location_partnerWouldLikeName(String name) {
    return '$name would like to know where you are';
  }

  @override
  String get location_firstUseNote => 'Share your location only because you want to. No one, including your partner, should pressure you into it. If you feel pressured or unsafe, help is here.';

  @override
  String get location_emergency => 'In an emergency, call your local emergency number. Attune is not an emergency service.';

  @override
  String get location_frequentRequestNote => 'Being asked often where you are? You never have to share.';

  @override
  String get location_accuracyOneMetre => 'Accurate to about 1 metre';

  @override
  String location_accuracyKm(String km) {
    return 'Accurate to about $km km';
  }

  @override
  String location_accuracyMetres(int metres) {
    return 'Accurate to about $metres metres';
  }

  @override
  String location_distanceThousandKm(String thousands) {
    return '${thousands}k km';
  }

  @override
  String location_distanceKm(int km) {
    return '$km km';
  }

  @override
  String location_durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String location_durationHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String location_clockAm(String time) {
    return '${time}am';
  }

  @override
  String location_clockPm(String time) {
    return '${time}pm';
  }

  @override
  String get location_practicallyTogether => 'Practically together';

  @override
  String location_away(String time) {
    return '$time away';
  }

  @override
  String location_awayOnFoot(String time) {
    return '$time away on foot';
  }

  @override
  String location_byRoad(String time) {
    return '$time by road';
  }

  @override
  String location_theyInCity(String city) {
    return 'They in $city';
  }

  @override
  String location_nameInCity(String name, String city) {
    return '$name in $city';
  }

  @override
  String get location_togetherToday => 'Together today';

  @override
  String get location_togetherTomorrow => 'Together tomorrow';

  @override
  String location_daysUntilTogether(int days) {
    return '$days days until you\'re together';
  }

  @override
  String location_apartForNow(String distance) {
    return '$distance apart for now';
  }

  @override
  String location_apart(String distance) {
    return '$distance apart';
  }

  @override
  String location_clockWhereTheyAre(String time) {
    return '$time where they are';
  }

  @override
  String location_clockThere(String time) {
    return '$time there';
  }

  @override
  String get location_yourPartnerLower => 'your partner';

  @override
  String get location_notifTitle => 'Sharing your location';

  @override
  String get location_notifChannel => 'Live location';

  @override
  String location_notifText(String chatName, String until) {
    return 'Sharing your location with $chatName until $until';
  }

  @override
  String location_bannerSharing(String until) {
    return 'You\'re sharing your location until $until';
  }

  @override
  String get location_stop => 'Stop';

  @override
  String location_bubbleMineUntil(String until) {
    return 'You\'re sharing live location · until $until';
  }

  @override
  String location_bubbleTheirsUntil(String name, String until) {
    return '$name is sharing live location · until $until';
  }

  @override
  String get location_bubbleEnded => 'Live location ended';

  @override
  String get location_bubbleTitle => 'Live location';

  @override
  String get location_bubbleMapMine => 'Your live location';

  @override
  String location_bubbleMapTheirs(String name) {
    return '$name\'s location';
  }

  @override
  String location_mapOf(String mapLabel) {
    return 'A map of $mapLabel';
  }

  @override
  String get location_opensInMaps => 'Opens it in Maps';

  @override
  String location_bubbleStale(String name) {
    return '$name\'s phone hasn\'t sent an update for a while, so this may not be where they are now.';
  }

  @override
  String get location_stopSharing => 'Stop sharing';

  @override
  String get location_seeSupport => 'See support options';

  @override
  String get location_dismissNote => 'Dismiss this note';

  @override
  String get location_beforeYouAsk => 'Before you ask or share';

  @override
  String get location_continue => 'Continue';

  @override
  String get location_notNow => 'Not now';

  @override
  String get location_shareMine => 'Share my location';

  @override
  String get location_shareDistance => 'Share how far apart you are';

  @override
  String get location_shareDistanceSub => 'Shows distance, never a location';

  @override
  String get location_together => 'Together';

  @override
  String get location_close => 'Close';

  @override
  String get location_addPhoto => 'Add a photo';

  @override
  String get location_photoSentNote => 'The photo will be sent with the place.';

  @override
  String get location_removePhoto => 'Remove the photo';

  @override
  String get location_photo => 'Photo';

  @override
  String get location_opensFullScreen => 'Opens it full screen';

  @override
  String location_sharedLocation(String label) {
    return 'A shared location, $label';
  }

  @override
  String location_sharedLocationNote(String label, String note) {
    return 'A shared location, $label, with a note: $note';
  }

  @override
  String location_describedPhoto(String described) {
    return '$described, and a photo';
  }

  @override
  String get location_requestTitle => 'Request location';

  @override
  String get location_requestSending => 'Sending your request';

  @override
  String location_requestSub(String name) {
    return 'Ask $name where they are. They choose whether to share';
  }

  @override
  String get location_placeNotFound => 'That place couldn\'t be found on the map. Try another one.';

  @override
  String get location_addNote => 'Add a note';

  @override
  String get location_sendPhotoFailed => 'Your location wasn\'t sent because the photo couldn\'t be uploaded. Check your connection and try again.';

  @override
  String get location_sendFailed => 'Your location wasn\'t sent. Check your connection and try again.';

  @override
  String get location_refresh => 'Find where you are again';

  @override
  String get location_preciseTab => 'Precise location';

  @override
  String get location_nearbyTab => 'Nearby places';

  @override
  String get location_whatIsShared => 'What is shared';

  @override
  String get location_backToMe => 'Go back to where you are';

  @override
  String get location_searchHint => 'Search or enter an address';

  @override
  String get location_sendThis => 'Send this location';

  @override
  String get location_sendThisSub => 'The point under the pin on the map';

  @override
  String get location_sendCurrent => 'Send your current location';

  @override
  String get location_finding => 'Finding where you are';

  @override
  String get location_notFoundNow => 'Your location couldn\'t be found just now. Tap refresh at the top to try again, or search for a place in Nearby places.';

  @override
  String get location_moveMap => 'Move the map to choose a point.';

  @override
  String get location_searchResults => 'Search results';

  @override
  String get location_searchUnavailable => 'Search isn\'t available right now. Try again in a moment.';

  @override
  String get location_keepTyping => 'Keep typing to search for a place.';

  @override
  String get location_noMatch => 'No places match that search.';

  @override
  String get location_findingNearby => 'Finding nearby places';

  @override
  String get location_nearbyUnavailable => 'Nearby places can\'t be shown right now. You can still search for a place.';

  @override
  String get location_noNearby => 'No nearby places found';

  @override
  String get location_searchOrMove => 'Search for a place, or move the map in Precise location to choose a point.';

  @override
  String get location_loadingPlaces => 'Loading places';

  @override
  String get location_serviceOff => 'Location is turned off on this phone, so your current location is not shown. You can still search for a place, or turn location on in Settings.';

  @override
  String get location_noPermission => 'Attune can\'t see where you are, so your current location is not shown. You can still search for a place, or allow location for Attune in Settings.';

  @override
  String get location_openSettings => 'Open Settings';

  @override
  String get location_explainOne => 'Only the place you choose is sent, once, when you tap send. Your partner sees it in the chat as a small map with its name and your note, and can open it in Maps.';

  @override
  String get location_explainTwo => 'Attune never shares where you are on its own, and nothing updates after you send it. Within 5 minutes of sending, you can delete the message, and its place is deleted with it. After that, it stays in the chat.';

  @override
  String get location_explainThree => 'If you choose to share your live location, your partner sees where you are as you move, for 15 minutes, 1 hour or 8 hours. Only your latest location is kept, and it is deleted when sharing stops.';

  @override
  String get location_liveNoAccess => 'Attune can\'t see where you are, so your live location can\'t be shared. To share it, allow location for Attune in Settings.';

  @override
  String get location_liveNoFix => 'Your location couldn\'t be found just now, so nothing was shared. Try again in a moment.';

  @override
  String get location_liveFailed => 'Your live location wasn\'t shared. Check your connection and try again.';

  @override
  String get location_shareLive => 'Share live location';

  @override
  String get location_shareLiveSub => 'Your partner sees where you are as you move, for as long as you choose';

  @override
  String get location_share => 'Share';

  @override
  String get location_liveExplainOne => 'Your partner sees where you are in the chat, updating as you move, until the time you choose. You can stop sharing at any time.';

  @override
  String get location_liveExplainTwo => 'Only your latest location is kept, and it is deleted when sharing stops. Sharing also stops if you turn location off or sign out.';

  @override
  String get couple_widgetNothingYet => 'Nothing to show yet';

  @override
  String couple_widgetDays(int days) {
    return '$days days';
  }

  @override
  String get couple_widgetUntilTogether => 'until you\'re together';

  @override
  String get coupleMap_widgetToggle => 'Show distance on my home screen';

  @override
  String get coupleMap_widgetToggleSub => 'No names or places. Cleared by quick exit.';

  @override
  String get coupleMap_widgetPreview => 'Your home screen shows roughly this';

  @override
  String get coupleMap_widgetHowToIos => 'Touch and hold your home screen, tap +, then find Attune';

  @override
  String get coupleMap_widgetHowToAndroid => 'Touch and hold your home screen, tap Widgets, then find Attune';

  @override
  String get coupleMap_updateFailed => 'Couldn\'t update your area. Try again.';

  @override
  String get coupleMap_noPlacesToRemove => 'No places to remove';

  @override
  String coupleMap_removedPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return 'Removed $_temp0';
  }

  @override
  String coupleMap_pausedLeft(String left) {
    return 'Paused · $left left';
  }

  @override
  String coupleMap_approximate(String place) {
    return '$place · approximate';
  }

  @override
  String get coupleMap_pinToMap => 'Pin to our map';

  @override
  String coupleMap_pinToMapSub(String sub) {
    return 'Pin to our map. $sub';
  }

  @override
  String get coupleMap_sharing => 'Sharing';

  @override
  String get coupleMap_chipOff => 'Off';

  @override
  String get coupleMap_chipPaused => 'Paused';

  @override
  String coupleMap_chipPausedFor(String left) {
    return 'Paused · $left';
  }

  @override
  String get coupleMap_chipLocationOff => 'Location is off for Attune';

  @override
  String coupleMap_chipSharingWith(String name) {
    return 'Sharing my area with $name';
  }

  @override
  String coupleMap_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String coupleMap_hours(int hours) {
    return '$hours h';
  }

  @override
  String coupleMap_hoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get coupleMap_noticeNotSharing => 'See how far apart you are — shares your neighbourhood, never your address';

  @override
  String get coupleMap_noticeLocationOff => 'Turn on location for Attune to share your area';

  @override
  String get coupleMap_noticeJustYou => 'Just you on the map right now';

  @override
  String get coupleMap_together => 'Together';

  @override
  String coupleMap_togetherIn(String city) {
    return 'Together · $city';
  }

  @override
  String coupleMap_inCity(String city) {
    return 'in $city';
  }

  @override
  String get coupleMap_back => 'Back';

  @override
  String get coupleMap_satellite => 'Satellite view';

  @override
  String get coupleMap_mapView => 'Map view';

  @override
  String get coupleMap_storiesBoth => 'Stories: both of you';

  @override
  String get coupleMap_storiesMine => 'Stories: mine';

  @override
  String coupleMap_storiesPartner(String name) {
    return 'Stories: $name\'s';
  }

  @override
  String get coupleMap_recentre => 'Recentre on us';

  @override
  String get coupleMap_list => 'List';

  @override
  String get coupleMap_zoomIn => 'Zoom in';

  @override
  String get coupleMap_zoomOut => 'Zoom out';

  @override
  String get coupleMap_pinHint => 'Stories you pin from the camera appear here';

  @override
  String get coupleMap_pinPaused => 'Your area is paused';

  @override
  String get coupleMap_pinNearHome => 'This looks near your home area';

  @override
  String get coupleMap_pinNotFound => 'Couldn\'t find this place';

  @override
  String get coupleMap_pinAllow => 'Allow location for Attune to pin places';

  @override
  String get coupleMap_pinTurnOn => 'Turn on location to pin places';

  @override
  String get coupleMap_pinFinding => 'Finding this place…';

  @override
  String get coupleMap_asksLocation => 'Asks for location';

  @override
  String get coupleMap_opensSettings => 'Opens Settings';

  @override
  String get coupleMap_you => 'You';

  @override
  String get coupleMap_areaShared => 'Your area is shared';

  @override
  String get coupleMap_onMap => 'On the map';

  @override
  String get coupleMap_onOurMap => 'On our map';

  @override
  String get coupleMap_loadFailed => 'Couldn\'t load your map. Try again.';

  @override
  String get coupleMap_loading => 'Loading your map…';

  @override
  String coupleMap_chipSemantics(String label) {
    return 'Sharing: $label';
  }

  @override
  String get coupleMap_chipHint => 'Opens sharing settings';

  @override
  String get coupleMap_homeConfirmTitle => 'Use where you are right now as your home area?';

  @override
  String get coupleMap_homeConfirmBody => 'It stays on this phone. Pins near it start off.';

  @override
  String get coupleMap_useHere => 'Use here';

  @override
  String get coupleMap_cancel => 'Cancel';

  @override
  String get coupleMap_homeNotFound => 'Couldn\'t find where you are. Try again.';

  @override
  String get coupleMap_removeAllTitle => 'Remove all your places?';

  @override
  String get coupleMap_removeAllBody => 'Your stories stay.';

  @override
  String get coupleMap_removeAll => 'Remove all';

  @override
  String get coupleMap_untilTurnedOn => 'Until you turn it back on';

  @override
  String get coupleMap_backNextOpen => 'Then back at your next open';

  @override
  String get coupleMap_shareArea => 'Share my approximate area';

  @override
  String get coupleMap_shareAreaSub => 'Your neighbourhood, never your address. Updates when you open Attune.';

  @override
  String get coupleMap_pause1 => 'Pause for 1 hour';

  @override
  String get coupleMap_pause8 => 'Pause for 8 hours';

  @override
  String get coupleMap_pauseUntil => 'Pause until I resume';

  @override
  String get coupleMap_resume => 'Resume';

  @override
  String get coupleMap_pausedUntilResume => 'Paused until you resume';

  @override
  String get coupleMap_pauseNote => 'Pausing hides you from each other. Nobody is told.';

  @override
  String get coupleMap_warnHome => 'Warn me near home';

  @override
  String get coupleMap_warnHomeSub => 'Uses where you are now. Kept on this phone only.';

  @override
  String get coupleMap_homeSet => 'Home area set';

  @override
  String get coupleMap_homeSetSub => 'Pins near it start off';

  @override
  String get coupleMap_clearHome => 'Clear home area';

  @override
  String get coupleMap_clearHomeSub => 'Forget it on this phone';

  @override
  String get coupleMap_removeAllMine => 'Remove all my places';

  @override
  String get coupleMap_removeAllMineSub => 'Your stories stay';

  @override
  String get timeline_typeMilestone => 'Milestone';

  @override
  String get timeline_typeConflict => 'Conflict';

  @override
  String get timeline_typeHighlight => 'Highlight';

  @override
  String get timeline_typeFirst => 'First';

  @override
  String get timeline_typeAnniversary => 'Anniversary';

  @override
  String get timeline_typeWin => 'Win';

  @override
  String get timeline_logAMoment => 'Log a moment';

  @override
  String timeline_editType(String type) {
    return 'Edit $type';
  }

  @override
  String get timeline_whatHappenedTitle => 'What happened?';

  @override
  String get timeline_hintMilestone => 'e.g., Got engaged, Moved in together';

  @override
  String get timeline_hintConflict => 'e.g., Fight about plans, Disagreement about money';

  @override
  String get timeline_hintHighlight => 'e.g., Perfect date night, She made me laugh';

  @override
  String get timeline_hintFirst => 'e.g., First kiss, First trip together';

  @override
  String get timeline_hintAnniversary => 'e.g., 1 year together, Dating anniversary';

  @override
  String get timeline_hintDefault => 'Enter a title';

  @override
  String get timeline_you => 'You';

  @override
  String get timeline_partner => 'Partner';

  @override
  String timeline_storyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0';
  }

  @override
  String timeline_upcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upcoming',
      one: 'Upcoming',
    );
    return '$_temp0';
  }

  @override
  String get timeline_allMonths => 'All months';

  @override
  String get timeline_reminderFailed => 'Couldn\'t add that reminder — try again from Calendar.';

  @override
  String get timeline_chooseType => 'Choose what kind of moment it is.';

  @override
  String get timeline_giveTitle => 'Give it a title.';

  @override
  String get timeline_saveFailed => 'Couldn\'t save that moment. Please try again.';

  @override
  String get timeline_revisitTitle => 'Remind us to revisit this next year?';

  @override
  String get timeline_revisitBody => 'We\'ll nudge you both around this date each year.';

  @override
  String get timeline_revisitYes => 'Add it';

  @override
  String get timeline_revisitNo => 'Not now';

  @override
  String get timeline_whatKind => 'What kind of moment?';

  @override
  String get timeline_whenWasIt => 'When was it?';

  @override
  String get timeline_howDidItFeel => 'How did it feel?';

  @override
  String get timeline_save => 'Save';

  @override
  String get timeline_whatHappened => 'What happened';

  @override
  String get timeline_whatHappenedSub => 'A short title you\'ll both recognise. The note is just for detail.';

  @override
  String get timeline_titleLabel => 'Title';

  @override
  String get timeline_noteLabel => 'Note (optional)';

  @override
  String get timeline_noteHint => 'What happened? How did it feel?';

  @override
  String get timeline_when => 'When';

  @override
  String get timeline_whenSub => 'The day it happened. It can be years back.';

  @override
  String get timeline_dateLabel => 'Date';

  @override
  String get timeline_whoSees => 'Who sees it';

  @override
  String get timeline_whoSeesSub => 'Just for me keeps it off your partner\'s timeline. It still helps you look back.';

  @override
  String get timeline_justForMe => 'Just for me';

  @override
  String get timeline_howItFelt => 'How it felt';

  @override
  String get timeline_howItFeltSub => 'Optional. Leave it if you\'d rather not say.';

  @override
  String get timeline_notSet => 'Not set';

  @override
  String get timeline_moodDifficult => 'Difficult';

  @override
  String get timeline_moodAmazing => 'Amazing';

  @override
  String get timeline_typeScreenNote => 'Moments you log show on your shared timeline, so your partner sees them too. A conflict can be kept just for you.';

  @override
  String get timeline_loadingMonth => 'Loading this month';

  @override
  String get timeline_today => 'Today';

  @override
  String get timeline_tomorrow => 'Tomorrow';

  @override
  String timeline_emptyMonth(String monthName) {
    return 'Nothing in $monthName yet.';
  }

  @override
  String get timeline_emptyMonthSub => 'Tap + to add a moment, a reminder or a plan.';

  @override
  String timeline_thisWeek(String range) {
    return 'This week · $range';
  }

  @override
  String timeline_weekRange(int w, String range) {
    return 'Week $w · $range';
  }

  @override
  String get timeline_all => 'All';

  @override
  String timeline_week(int w) {
    return 'Week $w';
  }

  @override
  String timeline_emptyWeek(int week) {
    return 'Nothing in week $week.';
  }

  @override
  String get timeline_noRelationship => 'No active relationship found';

  @override
  String timeline_loadFailed(String error) {
    return 'Error loading calendar: $error';
  }

  @override
  String get timeline_momentSaved => 'Moment saved.';

  @override
  String get timeline_addCalendar => 'Add to the calendar';

  @override
  String get timeline_addCalendarSub => 'A time to keep: dinner at 7, the dentist, a busy afternoon';

  @override
  String get timeline_startPlan => 'Start a plan';

  @override
  String get timeline_startPlanSub => 'Lists, a budget and a countdown, in Planning';

  @override
  String get timeline_logAMomentSub => 'A milestone, conflict, highlight...';

  @override
  String get timeline_addReminder => 'Add a reminder';

  @override
  String get timeline_addReminderSub => 'Anniversary, birthday, or any date';

  @override
  String get timeline_iNoticed => 'I noticed…';

  @override
  String get timeline_iNoticedSub => 'A thank-you for something specific';

  @override
  String get timeline_shareWin => 'Share a win';

  @override
  String get timeline_shareWinSub => 'Good news, big or small';

  @override
  String timeline_addToDay(String date) {
    return 'Add to $date';
  }

  @override
  String get timeline_legendStory => 'Story';

  @override
  String get timeline_legendUpcoming => 'Upcoming';

  @override
  String get timeline_addToThisDay => 'Add to this day';

  @override
  String get timeline_whatsOn => 'What\'s on';

  @override
  String get timeline_dayEmpty => 'No moments or plans on this day.';

  @override
  String get timeline_loadingDay => 'Loading this day';

  @override
  String get timeline_loadingStories => 'Loading stories';

  @override
  String get timeline_dayStoriesFailed => 'Couldn\'t load this day\'s stories.';

  @override
  String get timeline_retry => 'Retry';

  @override
  String get timeline_monthStoriesFailed => 'Couldn\'t load this month\'s stories.';

  @override
  String get timeline_loadingMonthStories => 'Loading this month\'s stories';

  @override
  String get timeline_edit => 'Edit';

  @override
  String get timeline_delete => 'Delete';

  @override
  String get timeline_onlyYou => 'Only you can see this';

  @override
  String get timeline_mood => 'Mood:';

  @override
  String timeline_loggedBy(String loggedByName) {
    return 'Logged by: $loggedByName';
  }

  @override
  String get timeline_listEmptyTitle => 'Your relationship story starts here.';

  @override
  String get timeline_listEmptySub => 'Log your first moment — a milestone, a highlight, or even a conflict you worked through together.';

  @override
  String timeline_storiesFromDay(String label) {
    return 'Stories from this day, $label';
  }

  @override
  String get timeline_storiesWord => 'Stories';

  @override
  String get opinions_opinionWord => 'Opinion';

  @override
  String get opinions_report => 'Report';

  @override
  String get opinions_hide => 'Hide this opinion';

  @override
  String get opinions_hideSub => 'You will not see this in your feeds';

  @override
  String get opinions_mute => 'Mute this person';

  @override
  String get opinions_muteSub => 'Stop seeing their opinions';

  @override
  String get opinions_edit => 'Edit';

  @override
  String get opinions_editSub => 'Within 15 minutes of posting';

  @override
  String get opinions_copyText => 'Copy text';

  @override
  String get opinions_copied => 'Copied to clipboard';

  @override
  String get opinions_delete => 'Delete';

  @override
  String get opinions_reportThisOpinion => 'Report this opinion';

  @override
  String get opinions_reportThanks24 => 'Thank you. We will review this within 24 hours.';

  @override
  String get opinions_unavailable => 'This opinion is unavailable.';

  @override
  String get opinions_tabOpinions => 'Opinions';

  @override
  String get opinions_tabReposts => 'Reposts';

  @override
  String get opinions_tabBookmarks => 'Bookmarks';

  @override
  String get opinions_signInNeeded => 'Sign in to perform this action';

  @override
  String get opinions_following => 'Following.';

  @override
  String get opinions_unfollowFailed => 'Could not unfollow.';

  @override
  String get opinions_followFailed => 'Could not follow.';

  @override
  String get opinions_unfollow => 'Unfollow';

  @override
  String get opinions_follow => 'Follow';

  @override
  String get opinions_profileEmptyMine => 'You haven\'t posted any opinions yet';

  @override
  String get opinions_noOpinionsYet => 'No opinions yet';

  @override
  String get opinions_nothingReposted => 'Nothing reposted yet';

  @override
  String get opinions_nothingRepostedSub => 'Tap the repeat icon on any opinion to share it and keep it here.';

  @override
  String get opinions_nothingSaved => 'Nothing saved yet';

  @override
  String get opinions_nothingSavedSub => 'Tap the bookmark on any opinion to keep it here for later.';

  @override
  String get opinions_commentEditClosed => 'That comment can no longer be edited — the 15-minute window has closed.';

  @override
  String get opinions_commentLength => 'A comment must be between 1 and 5000 characters.';

  @override
  String get opinions_editSaveFailed => 'Could not save that edit.';

  @override
  String get opinions_deleteCommentTitle => 'Delete this comment?';

  @override
  String get opinions_cannotUndo => 'This cannot be undone.';

  @override
  String opinions_postCommentFailed(String e) {
    return 'Failed to post comment: $e';
  }

  @override
  String get opinions_noComments => 'No comments yet';

  @override
  String get opinions_noCommentsSub => 'What do you think? Feel free to drop your opinion';

  @override
  String get opinions_replyingTo => 'Replying to';

  @override
  String get opinions_addComment => 'Add a comment...';

  @override
  String get opinions_seeMore => 'See more';

  @override
  String get opinions_cancel => 'Cancel';

  @override
  String get opinions_saving => 'Saving…';

  @override
  String get opinions_save => 'Save';

  @override
  String get opinions_reply => 'Reply';

  @override
  String get opinions_likeFailed => 'Could not update your like.';

  @override
  String get opinions_reportThisComment => 'Report this comment';

  @override
  String get opinions_all => 'All';

  @override
  String get opinions_discoverEmptySub => 'Be the first to share your thoughts';

  @override
  String get opinions_writeFirst => 'Write your first opinion';

  @override
  String get opinions_editOpinion => 'Edit opinion';

  @override
  String get opinions_editHint => 'Say what you mean…';

  @override
  String get opinions_editRule => 'Edits are allowed within 15 minutes of posting. Edited posts show an \"edited\" label.';

  @override
  String get opinions_postEditClosed => 'That post can no longer be edited — the 15-minute window has closed.';

  @override
  String get opinions_opinionLength => 'Your opinion must be between 1 and 5000 characters.';

  @override
  String opinions_charsLeft(int remaining) {
    return '$remaining characters remaining';
  }

  @override
  String get opinions_followingLoggedOutTitle => 'No Opinions';

  @override
  String get opinions_followingLoggedOutSub => 'Log in to show opinions of people you follow';

  @override
  String get opinions_followingEmpty => 'You are not following anyone yet';

  @override
  String get opinions_followingEmptySub => 'Head to Discover to find voices you connect with';

  @override
  String get opinions_mutedTitle => 'Muted';

  @override
  String get opinions_noOneMuted => 'No one muted';

  @override
  String get opinions_noOneMutedSub => 'Mute someone from the menu on their opinion to stop seeing their posts in your feeds.';

  @override
  String opinions_mutedWhen(String mutedAt) {
    return 'Muted $mutedAt';
  }

  @override
  String get opinions_unmute => 'Unmute';

  @override
  String get opinions_unmuted => 'Unmuted. Their posts can appear again.';

  @override
  String get opinions_unmuteFailed => 'Could not unmute that person.';

  @override
  String get opinions_needPhonePost => 'Continue with phone number from Chat to post an opinion.';

  @override
  String get opinions_needPhoneQuote => 'Continue with phone number from Chat to quote opinions.';

  @override
  String opinions_postFailed(String e) {
    return 'Failed to post: $e';
  }

  @override
  String get opinions_post => 'Post';

  @override
  String get opinions_composeHint => 'What\'s on your mind?';

  @override
  String get opinions_shareHonestly => 'Share honestly';

  @override
  String get opinions_shareHonestlySub => 'Opinions are a public feed of honest thoughts about relationships and dating. Add tags so people going through the same thing can find it.';

  @override
  String get opinions_anonymous => 'Anonymous by design';

  @override
  String get opinions_anonymousSub => 'Others see only your handle and your relationship status at the time you post — never your name or photo. Keep details that could identify you or your partner out of it.';

  @override
  String get opinions_quotes => 'Quotes';

  @override
  String get opinions_engagement => 'Engagement';

  @override
  String get opinions_noQuotes => 'No quotes yet';

  @override
  String get opinions_noQuotesSub => 'When someone quotes this opinion to add their own thought, it shows up here.';

  @override
  String get opinions_noReposts => 'No reposts yet';

  @override
  String get opinions_noRepostsSub => 'When someone reposts this opinion, they show up here.';

  @override
  String get opinions_addTooltip => 'Add an opinion';

  @override
  String get opinions_tags => 'Tags';

  @override
  String get opinions_tabFollowing => 'Following';

  @override
  String get opinions_tabDiscover => 'Discover';

  @override
  String get opinions_quoteTitle => 'Quote opinion';

  @override
  String get opinions_quoteHint => 'Add your take…';

  @override
  String opinions_followingTag(String tag) {
    return 'Following #$tag.';
  }

  @override
  String get opinions_unfollowTagFailed => 'Could not unfollow that tag.';

  @override
  String get opinions_followTagFailed => 'Could not follow that tag.';

  @override
  String opinions_noTagged(String tag) {
    return 'No opinions tagged #$tag';
  }

  @override
  String get opinions_noTaggedSub => 'Tag an opinion with this when you post to start it off.';

  @override
  String get opinions_findByTag => 'Find opinions using a tag';

  @override
  String get opinions_noMatchingTag => 'No matching tag';

  @override
  String get opinions_noMatchingTagSub => 'Tags are a fixed list, so only these topics exist.';

  @override
  String get opinions_hidden => 'Hidden. You will not see this again.';

  @override
  String get opinions_hideFailed => 'Could not hide that.';

  @override
  String get opinions_muted => 'You won\'t see posts from this person anymore.';

  @override
  String get opinions_muteFailed => 'Could not mute that person.';

  @override
  String get opinions_unsaveFailed => 'Could not unsave that.';

  @override
  String get opinions_saveFailed => 'Could not save that.';

  @override
  String get opinions_repostOwn => 'You cannot repost your own opinion.';

  @override
  String get opinions_unrepostFailed => 'Could not undo that repost.';

  @override
  String get opinions_repostFailed => 'Could not repost that.';

  @override
  String get opinions_reactOwn => 'You cannot react to your own opinion.';

  @override
  String get opinions_someone => 'Someone';

  @override
  String get opinions_quotedGone => 'This opinion is no longer available';

  @override
  String opinions_followersSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' followers',
      one: ' follower',
    );
    return '$_temp0';
  }

  @override
  String opinions_commentsSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Comments',
      one: ' Comment',
    );
    return '$_temp0';
  }

  @override
  String opinions_agoWeeks(int n) {
    return '${n}w ago';
  }

  @override
  String opinions_agoDays(int n) {
    return '${n}d ago';
  }

  @override
  String opinions_agoHours(int n) {
    return '${n}h ago';
  }

  @override
  String opinions_agoMinutes(int n) {
    return '${n}m ago';
  }

  @override
  String get opinions_justNow => 'just now';

  @override
  String get opinions_reasonRealPerson => 'Identifies a real person';

  @override
  String get opinions_reasonHarmful => 'Harmful or dangerous content';

  @override
  String get opinions_reasonExplicit => 'Explicit sexual content';

  @override
  String get opinions_reasonHate => 'Hate speech or discrimination';

  @override
  String get opinions_reasonSpam => 'Spam';

  @override
  String get opinions_reasonOther => 'Other';

  @override
  String get stories_prepTooLong => 'That video is longer than a minute.';

  @override
  String get stories_prepTooShort => 'That video is too short. Hold a little longer.';

  @override
  String stories_prepCouldntPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'That photo couldn\'t be prepared. Try again.',
        'other': 'That video couldn\'t be prepared. Try again.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepNotSavedTry(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'That photo wasn\'t saved. Try again.',
        'other': 'That video wasn\'t saved. Try again.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntRead(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'That photo couldn\'t be read. Try again.',
        'other': 'That video couldn\'t be read. Try again.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntSave(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'That photo couldn\'t be saved. Try again.',
        'other': 'That video couldn\'t be saved. Try again.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_placeDropped => 'Shared without a place. We couldn\'t find where you are in time.';

  @override
  String get stories_signInToShare => 'Sign in again to share a story.';

  @override
  String get stories_couldNotPost => 'That could not be posted.';

  @override
  String stories_retryPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Couldn\'t prepare that photo. Tap Share to try again.',
        'other': 'Couldn\'t prepare that video. Tap Share to try again.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_noticePlaceDropped => 'Your story was shared without a place. We couldn\'t find where you are in time.';

  @override
  String get stories_noticeTooLong => 'Your story wasn\'t shared. That video is longer than a minute. Take a shorter one to share it.';

  @override
  String get stories_noticeTooShort => 'Your story wasn\'t shared. That video was too short. Hold a little longer next time.';

  @override
  String stories_noticePrepared(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your story wasn\'t shared. That photo couldn\'t be prepared. Take it again to share it.',
        'other': 'Your story wasn\'t shared. That video couldn\'t be prepared. Take it again to share it.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSaved(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your story wasn\'t shared. That photo wasn\'t saved. Take it again to share it.',
        'other': 'Your story wasn\'t shared. That video wasn\'t saved. Take it again to share it.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeUnreadable(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your story wasn\'t shared. That photo couldn\'t be read. Take it again to share it.',
        'other': 'Your story wasn\'t shared. That video couldn\'t be read. Take it again to share it.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSavedAfter(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your story wasn\'t shared. That photo couldn\'t be saved. Take it again to share it.',
        'other': 'Your story wasn\'t shared. That video couldn\'t be saved. Take it again to share it.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeOther(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your story wasn\'t shared. Something went wrong preparing that photo. Take it again to share it.',
        'other': 'Your story wasn\'t shared. Something went wrong preparing that video. Take it again to share it.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outMissing(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'This photo is no longer on this phone.',
        'other': 'This video is no longer on this phone.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outTooLarge(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'This photo is too large to post.',
        'other': 'This video is too large to post.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outRejected(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'This photo can\'t be posted.',
        'other': 'This video can\'t be posted.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outForbidden => 'You can\'t post to this story any more.';

  @override
  String stories_outInvalid(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'This photo couldn\'t be posted.',
        'other': 'This video couldn\'t be posted.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outSlow(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your connection was too slow to post this photo. Try again on Wi-Fi.',
        'other': 'Your connection was too slow to post this video. Try again on Wi-Fi.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outSignIn => 'Sign in again to post your story.';

  @override
  String get stories_outDefault => 'Your story could not be posted.';

  @override
  String get stories_pendingStuck => 'Still trying to post your story. It may already have posted, so check your story.';

  @override
  String get stories_pendingWaiting => 'Waiting for a connection. Your story will post when you\'re back online.';

  @override
  String get stories_posting => 'Posting your story…';

  @override
  String get stories_ringAdd => 'Add to your story';

  @override
  String stories_ringMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Your story, $_temp0';
  }

  @override
  String stories_ringPostingCount(int posted) {
    return 'Your story, posting, $posted posted';
  }

  @override
  String get stories_ringPosting => 'Your story, posting';

  @override
  String stories_ringPartnerAllSeen(String name, int active) {
    String _temp0 = intl.Intl.pluralLogic(
      active,
      locale: localeName,
      other: '$active items',
      one: '1 item',
    );
    return '$name\'s story, $_temp0, all seen';
  }

  @override
  String stories_ringPartnerNew(String name, int fresh, int active) {
    return '$name\'s story, $fresh new of $active';
  }

  @override
  String stories_dayRingMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Your stories from this day, $_temp0';
  }

  @override
  String stories_dayRingPartner(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$name\'s stories from this day, $_temp0';
  }

  @override
  String stories_dayRingPartnerUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Your partner\'s stories from this day, $_temp0';
  }

  @override
  String get stories_ringsOffline => 'You\'re offline';

  @override
  String get stories_ringsRefreshFailed => 'Couldn\'t refresh your stories';

  @override
  String get stories_ringsLoadFailed => 'Couldn\'t load your stories';

  @override
  String get stories_ringsShowingLast => 'Showing the last ones this phone saw.';

  @override
  String get stories_ringsTryAgain => 'Try again in a moment.';

  @override
  String get stories_ringsLoadOnline => 'They\'ll load when you\'re back online.';

  @override
  String get stories_stillPosting => 'Still posting. It\'ll be here in a moment.';

  @override
  String stories_orphaned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories for a previous relationship couldn\'t be posted.',
      one: 'A story for a previous relationship couldn\'t be posted.',
    );
    return '$_temp0';
  }

  @override
  String stories_countStories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0';
  }

  @override
  String get stories_pastOpenAgain => 'This space is open again. Delete these from the calendar.';

  @override
  String get stories_pastDeleteFailed => 'Couldn\'t delete. Please try again.';

  @override
  String get stories_pastDeleteOffline => 'Couldn\'t delete. Check your connection, then try again.';

  @override
  String get stories_pastTitle => 'Your stories from past chapters';

  @override
  String stories_pastSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0 only you can see and delete';
  }

  @override
  String get stories_pastIntro => 'Stories you posted in a shared space that\'s paused or has ended. Nobody can see them now. They stay until you delete them; a space that has ended is deleted, with its stories, 12 months after it closes.';

  @override
  String get stories_loadingYours => 'Loading your stories';

  @override
  String get stories_loadYoursFailed => 'Couldn\'t load your stories.';

  @override
  String get stories_tryAgain => 'Try again';

  @override
  String get stories_pastNothingLeft => 'Nothing left here.';

  @override
  String get stories_pastScreenTitle => 'Stories from past chapters';

  @override
  String get stories_pastDeleteTitle => 'Delete these stories?';

  @override
  String stories_pastDeleteCanDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return 'Your $_temp0 from this space will be deleted for good. If you want a copy, download your data first.';
  }

  @override
  String stories_pastDeleteNoDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return 'These can\'t be downloaded any more. Your $_temp0 from this space will be deleted for good.';
  }

  @override
  String get stories_delete => 'Delete';

  @override
  String get stories_pastDeleted => 'Deleted.';

  @override
  String stories_pastNotAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories are',
      one: '1 story is',
    );
    return 'Not all deleted: $_temp0 left. Try again.';
  }

  @override
  String get stories_pastDeleteOneTitle => 'Delete this story?';

  @override
  String get stories_pastDeleteOneBody => 'It will be deleted for good.';

  @override
  String stories_pastRange(String first, String last) {
    return '$first to $last';
  }

  @override
  String get stories_pastDeleting => 'Deleting…';

  @override
  String stories_pastDeleteAll(int count) {
    return 'Delete all $count';
  }

  @override
  String get stories_pastDeletingSem => 'Deleting your stories';

  @override
  String stories_pastDeleteAllSem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return 'Delete all $_temp0';
  }

  @override
  String get stories_hideThem => 'Hide them';

  @override
  String get stories_seeThem => 'See them';

  @override
  String get stories_couldntLoadThem => 'Couldn\'t load them.';

  @override
  String get stories_video => 'Video';

  @override
  String get stories_photo => 'Photo';

  @override
  String get stories_deleting => 'Deleting';

  @override
  String stories_pastDeleteItem(String kind, String date) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'video': 'Delete the video from $date',
        'other': 'Delete the photo from $date',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_chapterPaused => 'A paused space';

  @override
  String get stories_chapterClosed => 'A space that closed';

  @override
  String stories_chapterEnded(String date) {
    return 'A space that ended on $date';
  }

  @override
  String stories_discardTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Discard this photo?',
        'other': 'Discard this video?',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_discardBody => 'It hasn\'t been shared.';

  @override
  String get stories_keep => 'Keep';

  @override
  String get stories_discard => 'Discard';

  @override
  String get stories_camSaveFailed => 'That could not be saved. Try again.';

  @override
  String get stories_replyStillHere => 'That story is no longer available. Your reply is still here.';

  @override
  String stories_progressOf(int current, int total) {
    return 'Story $current of $total';
  }

  @override
  String get stories_paused => 'Paused';

  @override
  String get stories_playing => 'Playing';

  @override
  String get stories_deleteStoryTitle => 'Delete this story?';

  @override
  String get stories_deleteStoryBody => 'This removes it from the reel and the calendar permanently. This cannot be undone.';

  @override
  String get stories_cancel => 'Cancel';

  @override
  String get stories_deleteFailed => 'Could not delete this story.';

  @override
  String get stories_removePlaceTitle => 'Remove from our map?';

  @override
  String get stories_removePlaceBody => 'The story stays. Its place is removed for good.';

  @override
  String get stories_remove => 'Remove';

  @override
  String get stories_removePlaceFailed => 'Couldn\'t remove the place. Try again.';

  @override
  String get stories_replySent => 'Reply sent';

  @override
  String get stories_replyFailed => 'Could not send your reply.';

  @override
  String get stories_you => 'You';

  @override
  String get stories_partner => 'Partner';

  @override
  String get stories_removeFromMap => 'Remove from map';

  @override
  String get stories_deleteStory => 'Delete this story';

  @override
  String get stories_closeStory => 'Close story';

  @override
  String get stories_replyHint => 'Reply to story...';

  @override
  String get stories_sendReply => 'Send reply';

  @override
  String get stories_viewer => 'Story viewer';

  @override
  String get stories_viewerHintIos => 'Swipe up or right for the next story, swipe down or left for the previous one. To pause or play, use the Pause story action.';

  @override
  String get stories_viewerHintOther => 'Swipe up or right for the next story, swipe down or left for the previous one. Double-tap and hold to pause or play.';

  @override
  String get stories_playStory => 'Play story';

  @override
  String get stories_pauseStory => 'Pause story';

  @override
  String get stories_loadStoryFailed => 'Couldn\'t load this story.';

  @override
  String get stories_retry => 'Retry';

  @override
  String get stories_next => 'Next';

  @override
  String get stories_noneToShow => 'No stories to show.';

  @override
  String get stories_alreadyPosted => 'It has already posted. You can delete it from your story.';

  @override
  String get stories_mayHavePosted => 'It may already have posted — check your story.';

  @override
  String get stories_discardStuckBody => 'It may already have posted. Check your story first. If it hasn\'t, it can\'t be recovered.';

  @override
  String get stories_cancelStoryTitle => 'Cancel this story?';

  @override
  String get stories_cancelStoryBody => 'It hasn\'t been posted yet.';

  @override
  String get stories_keepPosting => 'Keep posting';

  @override
  String get stories_cancelStory => 'Cancel story';

  @override
  String get stories_discardNotPosted => 'It hasn\'t been posted, and it can\'t be recovered.';

  @override
  String get stories_discardOneTitle => 'Discard this story?';

  @override
  String get stories_discardManyTitle => 'Discard these stories?';

  @override
  String get stories_discardManyBody => 'They haven\'t been posted, and they can\'t be recovered.';

  @override
  String get stories_justNow => 'Just now';

  @override
  String stories_minutesShort(int n) {
    return '${n}m';
  }

  @override
  String stories_hoursShort(int n) {
    return '${n}h';
  }

  @override
  String get stories_seen => 'Seen';

  @override
  String stories_seenBy(String name) {
    return 'Seen by $name';
  }

  @override
  String get stories_reviewPhoto => 'Your photo, not shared yet';

  @override
  String get stories_reviewVideo => 'Your video, not shared yet';

  @override
  String get stories_retake => 'Retake';

  @override
  String get stories_share => 'Share';

  @override
  String get stories_sharing => 'Sharing…';

  @override
  String stories_spokenPostedDateTime(String date, String time) {
    return 'posted $date at $time';
  }

  @override
  String stories_spokenPostedAt(String time) {
    return 'posted at $time';
  }

  @override
  String get stories_spokenJustNow => 'just now';

  @override
  String stories_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String stories_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get stories_ok => 'OK';

  @override
  String get ai_ideas => 'Ideas';

  @override
  String get ai_nearby => 'Nearby';

  @override
  String get ai_justMe => 'Just me';

  @override
  String get ai_bothOfUs => 'Both of us';

  @override
  String get ai_start => 'Start';

  @override
  String get ai_approveAndStart => 'Approve and start';

  @override
  String get ai_reviewAgain => 'Review again';

  @override
  String get ai_checkAgain => 'Check again';

  @override
  String get ai_shareToChat => 'Share to chat';

  @override
  String get ai_shareWithPartner => 'Share with your partner';

  @override
  String get ai_discard => 'Discard';

  @override
  String get ai_endSession => 'End session';

  @override
  String get ai_includeRecent => 'Include recent messages';

  @override
  String get ai_shortened => 'Shortened';

  @override
  String get ai_waitingPartnerApprove => 'Waiting for your partner to approve.';

  @override
  String get ai_contextChanged => 'The context changed. Review it again before starting.';

  @override
  String get ai_emptyTranscript => 'Nothing here yet. Ask for something below.';

  @override
  String get ai_sessionEnded => 'This session has ended.';

  @override
  String get ai_sessionsUnavailable => 'Sessions are not available right now.';

  @override
  String get ai_genericRedirect => 'I can help with ideas or places nearby. Want to try one of those?';

  @override
  String get ai_supportResources => 'Support resources';

  @override
  String get ai_ok => 'OK';

  @override
  String get ai_whatKind => 'What kind?';

  @override
  String get ai_whoCanSee => 'Who can see it?';

  @override
  String get ai_reviewWhatAttuneSees => 'Review what Attune will see';

  @override
  String get ai_onlyYouCanSee => 'Only you can see this';

  @override
  String get ai_askForSomething => 'Ask for something';

  @override
  String get ai_draftExpired => 'This suggestion expired — ask again';

  @override
  String get ai_nearbyDisclosure => 'Attune will use your approximate location to suggest nearby places. This is only used for this request and is not stored.';

  @override
  String get ai_allow => 'Allow';

  @override
  String get ai_anythingSpecific => 'Anything specific? (optional)';

  @override
  String get ai_ideasHint => 'e.g. something low-key, indoors';

  @override
  String get ai_generate => 'Generate';

  @override
  String get ai_privatePreview => 'Private preview — only you can see this';

  @override
  String get ai_shareInChat => 'Share in chat';

  @override
  String get ai_editAsMine => 'Edit as my message';

  @override
  String get ai_close => 'Close';

  @override
  String get ai_getIdeas => 'Get ideas';

  @override
  String get ai_uncertaintyFraming => 'Attune cannot know what your partner meant. These are possible readings, not an answer.';

  @override
  String get ai_cannotReadMessage => 'Attune can\'t offer a read on this message.';

  @override
  String get ai_understandFooter => 'These are guesses from the words alone. Only they know what they meant. If this is about trust, a trained outside perspective helps more than a reading.';

  @override
  String get ai_possibleWaysToRead => 'Possible ways to read this';

  @override
  String get ai_readCleared => 'This read was cleared when you left Attune, to keep it private.';

  @override
  String get ai_readItAgain => 'Read it again';

  @override
  String get ai_possibleReadings => 'Possible readings';

  @override
  String get ai_youCouldSay => 'You could say';

  @override
  String get ai_safetyResources => 'Safety Resources';

  @override
  String get ai_trainedPerspective => 'A trained outside perspective';

  @override
  String get ai_shippedSafetyLine => 'If something does not feel safe, these contacts and planning resources may be useful.';

  @override
  String get ai_boundaryLine => 'A no is complete on its own. If you want to understand more, ask them when you\'re both calm.';

  @override
  String get ai_seeSupportOptions => 'See support options';

  @override
  String get ai_partnerStruggling => 'When your partner is struggling';

  @override
  String get ai_supporterDraft => '[DRAFT] If they might be in danger right now, call your local emergency number or stay with them and get help.';

  @override
  String get ai_writerDraft => '[DRAFT] It sounds like you\'re going through something hard. You don\'t have to handle it alone.';

  @override
  String get ai_askAttune => 'Ask Attune';

  @override
  String get ai_askLoadError => 'Couldn\'t load Ask Attune right now.';

  @override
  String get ai_bothMustAgree => 'Both partners must agree before either can use Ask Attune.';

  @override
  String get ai_reviewContinue => 'Review & continue';

  @override
  String get ai_waitingPartnerConsent => 'Waiting for your partner\'s consent';

  @override
  String get ai_getIdeasSubtitle => 'Create suggestions you can preview and choose to share.';

  @override
  String get ai_possibleWaysSubtitle => 'Private to you. Attune cannot know what your partner meant.';

  @override
  String get ai_ideasSubtitle => 'Brainstorm date themes, activities, gifts.';

  @override
  String get ai_nearbySubtitle => 'Find real places around a location you choose.';

  @override
  String get ai_consentTitle => 'AI assistance';

  @override
  String get ai_consentLoadError => 'Couldn\'t load AI assistance settings right now.';

  @override
  String get ai_consentRecordError => 'Couldn\'t record your consent. Please try again.';

  @override
  String get ai_consentWithdrawError => 'Couldn\'t withdraw consent. Please try again.';

  @override
  String get ai_withdrawTitle => 'Withdraw AI assistance consent?';

  @override
  String get ai_withdrawMessage => 'Neither you nor your partner will be able to use Ask Attune until consent is granted again.';

  @override
  String get ai_withdraw => 'Withdraw';

  @override
  String get ai_cancel => 'Cancel';

  @override
  String get ai_consentDisclosure => 'Ask Attune sends the text of the message you choose, and your reply if you send one, to a third-party AI provider so it can generate ideas or a private read on a message. This text is never used to train the provider\'s models, and it is not stored by the provider beyond what is needed to return the result. Both partners in this relationship must agree before either of you can use Ask Attune on any message.';

  @override
  String ai_policyVersion(String version) {
    return 'Policy version $version';
  }

  @override
  String get ai_decline => 'Decline';

  @override
  String get ai_iUnderstand => 'I understand';

  @override
  String get ai_youGrantedConsent => 'You\'ve granted consent.';

  @override
  String get ai_withdrawConsent => 'Withdraw consent';

  @override
  String get ai_attuneSuggestion => 'Attune suggestion';

  @override
  String get ai_placesByMapbox => 'Places by Mapbox';

  @override
  String get ai_addedToPlanning => 'Added to Planning';

  @override
  String get ai_addEventToPlanning => 'Add event to Planning';

  @override
  String get ai_addTaskToPlanning => 'Add task to Planning';

  @override
  String get ai_errApprovalRequired => 'Approve the context before asking for something.';

  @override
  String get ai_errBusy => 'Already working on this — hang on.';

  @override
  String get ai_errRequestConflict => 'That request was already sent with different details.';

  @override
  String get ai_errLimitReached => 'You\'ve reached the limit for now — try again later.';

  @override
  String ai_errTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Try again in $seconds seconds.',
      one: 'Try again in 1 second.',
    );
    return '$_temp0';
  }

  @override
  String get ai_errTryAgainLater => 'Try again later.';

  @override
  String get ai_errConsentWaiting => 'Waiting for your partner\'s consent.';

  @override
  String get ai_errSessionGone => 'This session is no longer available.';

  @override
  String get ai_errContextTooLarge => 'There is too much context — turn off recent messages and try again.';

  @override
  String get ai_errOverloaded => 'Attune is busy — try again shortly.';

  @override
  String get ai_errLocationNeeded => 'Location is needed for nearby places.';

  @override
  String get ai_errLocationStale => 'That location reading is stale — try again.';

  @override
  String get ai_errRequestFailed => 'That didn\'t go through — try again.';

  @override
  String get ai_errProviderUnreachable => 'Attune couldn\'t reach its provider — try again.';

  @override
  String get ai_errResultGone => 'That result is no longer available.';

  @override
  String get ai_errInvalid => 'Something about this request was invalid.';

  @override
  String get ai_errGeneric => 'Something went wrong — try again.';

  @override
  String get ai_errLocationRequired => 'Location is required for Nearby suggestions.';

  @override
  String get ai_errNothingNearby => 'Couldn\'t find anything nearby — try again.';

  @override
  String get ai_errMessageGone => 'This message is no longer available.';

  @override
  String get ai_errCannotHelp => 'Attune can\'t help with that request.';

  @override
  String get ai_errSignIn => 'Please sign in and try again.';

  @override
  String get ai_errResultGoneTryAgain => 'This result is no longer available — try again.';

  @override
  String ai_instructionTooLong(int max) {
    return 'Keep it under $max characters';
  }
}
