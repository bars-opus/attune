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
  String get chat_cameraDeniedStreak => 'Attune needs camera access to record a streak.';

  @override
  String get chat_cameraDeniedStory => 'Attune needs camera access to share a story.';

  @override
  String get chat_cameraDeniedChat => 'Attune needs camera access to take photos and videos.';

  @override
  String get chat_cameraNone => 'No camera available.';

  @override
  String get chat_cameraMicNeeded => 'Video needs microphone access.';

  @override
  String get chat_cameraMicNeededPhotoOrSettings => 'Video needs microphone access. Tap for a photo, or allow the microphone in Settings.';

  @override
  String get chat_cameraRecordStartFailed => 'Could not start recording.';

  @override
  String get chat_cameraRecordSaveFailed => 'Could not save that recording.';

  @override
  String get chat_cameraPhotoFailed => 'Could not take that photo.';

  @override
  String get chat_streakSendFailed => 'That streak could not be sent.';

  @override
  String get chat_cameraPhotoSendFailed => 'That photo could not be sent.';

  @override
  String get chat_cameraCaptureFailed => 'That could not be captured.';

  @override
  String get chat_cameraClose => 'Close camera';

  @override
  String get chat_openSettings => 'Open Settings';

  @override
  String get chat_settings => 'Settings';

  @override
  String get chat_cameraSwitch => 'Switch camera';

  @override
  String get chat_cameraShutterHint => 'Tap for photo · Hold for video';

  @override
  String get chat_cameraShutterLabelPhotoVideo => 'Take photo, hold for video';

  @override
  String get chat_cameraShutterLabelVideo => 'Hold to record';

  @override
  String get chat_channelUnavailableTitle => 'This conversation isn\'t available';

  @override
  String get chat_channelUnavailableBody => 'It may have ended, or it can\'t be reached right now.';

  @override
  String get chat_goBack => 'Go back';

  @override
  String get chat_inviteCreateFailed => 'Could not create the invite.';

  @override
  String get chat_inviteUpdateFailed => 'Could not update your invite.';

  @override
  String get chat_inviteLoadFailed => 'Could not load your invite.';

  @override
  String get chat_invitesUnavailable => 'Invites are unavailable right now. Please try again later.';

  @override
  String get chat_invitePartner => 'Invite your partner';

  @override
  String get chat_invitePendingOverview => 'Once your partner accepts and completes their own onboarding, a private chat will open for the two of you.';

  @override
  String get chat_inviteNoneOverview => 'Welcome back to Attune. To start bonding with your partner, send them an invite.';

  @override
  String get chat_invitePendingHeading => 'Your invite\nis pending';

  @override
  String get chat_inviteHeading => 'Invite\nYour Partner';

  @override
  String get chat_inviteSubheading => 'A private space to build a stronger bond.';

  @override
  String get chat_personalReflectionsSubtitle => 'A private space for your own reflection work. This never sends messages to anyone, just reflections to heal after a breakup or think things through.';

  @override
  String get chat_personalReflections => 'Personal reflections';

  @override
  String get chat_healingEntrySubtitle => 'Start a private healing journey, even if it wasn\'t tracked in Attune.';

  @override
  String get chat_healingEntryTitle => 'Healing from a breakup?';

  @override
  String get chat_couplesOnlySubtitle => 'A shared chat opens once you and a partner are both connected.';

  @override
  String get chat_couplesOnlyTitle => 'Chat is for couples';

  @override
  String get chat_tryAgain => 'Try again';

  @override
  String get chat_signInToView => 'Sign in to view your relationship chat.';

  @override
  String get chat_importUnavailable => 'Import details are unavailable right now.';

  @override
  String get chat_importFileUnreadable => 'The selected file could not be read on this device.';

  @override
  String get chat_importExportUnreadable => 'We couldn\'t read this WhatsApp export.';

  @override
  String get chat_importChooseSameExport => 'Choose the same export that both partners approved.';

  @override
  String get chat_importActionFailed => 'That import action could not be completed. Please try again.';

  @override
  String get chat_importTitle => 'Import chat history';

  @override
  String get chat_importDeclinedTitle => 'Import not proceeding';

  @override
  String get chat_importDeclinedBody => 'Your partner chose not to proceed. Their reason remains private. A new request can be made after the cooldown.';

  @override
  String get chat_importWaitingTitle => 'Waiting for your partner';

  @override
  String get chat_importWaitingBody => 'They can approve or decline privately. There is no automatic approval.';

  @override
  String get chat_importApprovedTitle => 'Import approved';

  @override
  String get chat_importApprovedBody => 'Your partner can now reselect the approved export and begin the import.';

  @override
  String get chat_importHistory => 'Imported history';

  @override
  String chat_importProgress(int imported, int expected) {
    return '$imported of $expected messages';
  }

  @override
  String get chat_importConsentTitle => 'Before either of you agrees';

  @override
  String get chat_importConsentBody => 'Messages will be added with their original dates. Both partners’ words will be checked by the same relationship-intelligence and Safety systems used for new Attune messages. A historical safety match may surface a generic resource notification today. Imported evidence is labeled and receives reduced interpretive confidence. Either partner may decline privately or delete the imported history later.';

  @override
  String get chat_importCompleteTitle => 'Import complete';

  @override
  String get chat_importInProgressTitle => 'Import in progress';

  @override
  String get chat_importSafetyPending => 'Messages are imported. Safety checks must finish before completion.';

  @override
  String get chat_importCompleteBody => 'The imported messages are now part of this relationship chat.';

  @override
  String get chat_importProcessing => 'The import is being processed safely.';

  @override
  String get chat_importRevoke => 'Revoke consent and remove imported data';

  @override
  String get chat_importDecisionTitle => 'Your decision';

  @override
  String get chat_importDecisionBody => 'No message content is shown before you decide. Declining shares no reason.';

  @override
  String get chat_importApprove => 'Approve import';

  @override
  String get chat_importDecline => 'Decline';

  @override
  String get chat_delete => 'Delete';

  @override
  String get chat_importChooseExport => 'Choose a WhatsApp export';

  @override
  String get chat_importRequestConsent => 'Request partner consent';

  @override
  String get chat_importConsentReceived => 'Consent received';

  @override
  String get chat_importBegin => 'Begin import';

  @override
  String get chat_importSelectFile => 'Select .txt or .zip';

  @override
  String get chat_importChooseDifferent => 'Choose a different export';

  @override
  String chat_importTextMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count text messages',
      one: '1 text message',
    );
    return '$_temp0';
  }

  @override
  String chat_importWhoIs(String name) {
    return '“$name” is';
  }

  @override
  String get chat_importMe => 'Me';

  @override
  String chat_insightsTitle(String name) {
    return '$name insights';
  }

  @override
  String get chat_insightsPlus => 'New insights are part of Plus.';

  @override
  String get chat_insightsEmptyTitle => 'No shared-pattern insights are ready yet.';

  @override
  String get chat_insightsEmptyBody => 'As more relationship data settles, Attune will surface private reflections here.';

  @override
  String get chat_insightsErrorTitle => 'Insights are unavailable right now.';

  @override
  String get chat_insightsErrorBody => 'Please try again shortly.';

  @override
  String get chat_insightTranslator => 'Translator pattern';

  @override
  String get chat_insightGeneric => 'Relationship insight';

  @override
  String get chat_mediaImages => 'Images';

  @override
  String get chat_mediaVideos => 'Videos';

  @override
  String get chat_mediaAudio => 'Audio';

  @override
  String get chat_mediaLinks => 'Links';

  @override
  String get chat_mediaDocuments => 'Documents';

  @override
  String get chat_mediaNoLinks => 'No links yet';

  @override
  String get chat_mediaNoDocuments => 'No documents yet';

  @override
  String get chat_mediaImagesLoadFailed => 'Couldn\'t load images.';

  @override
  String get chat_mediaVideosLoadFailed => 'Couldn\'t load videos.';

  @override
  String get chat_mediaNoImages => 'No images yet';

  @override
  String get chat_mediaNoVideos => 'No videos yet';

  @override
  String get chat_mediaAudioLoadFailed => 'Couldn\'t load audio.';

  @override
  String get chat_mediaNoAudio => 'No audio yet';

  @override
  String get chat_searchMessages => 'Search messages';

  @override
  String get chat_searchPrompt => 'Search for messages in this chat';

  @override
  String get chat_jumpTooFar => 'That message is too far back to jump to.';

  @override
  String get chat_jumpNotFound => 'Couldn\'t find that message.';

  @override
  String get chat_videoNotYetPhoto => 'Videos can\'t be sent here yet. Tap the shutter for a photo.';

  @override
  String get chat_photoSaveFailed => 'That photo could not be saved.';

  @override
  String get chat_shareContact => 'Share a contact';

  @override
  String get chat_send => 'Send';

  @override
  String get chat_videoUnreadable => 'That video could not be read. Try a different one.';

  @override
  String get chat_photosAccessNeeded => 'Attune needs access to your photos. You can allow it in Settings.';

  @override
  String get chat_photoOpenFailed => 'That photo could not be opened. Try a different one.';

  @override
  String get chat_photosSkippedOne => 'One photo could not be opened.';

  @override
  String chat_photosSkippedMany(int count) {
    return '$count photos could not be opened.';
  }

  @override
  String get chat_videoLeftOutOne => 'Videos can\'t be sent here yet, so the video was left out.';

  @override
  String get chat_videoLeftOutMany => 'Videos can\'t be sent here yet, so the videos were left out.';

  @override
  String get chat_videoUnreadableOne => 'One video could not be read, so it was left out.';

  @override
  String chat_videoUnreadableMany(int count) {
    return '$count videos could not be read, so they were left out.';
  }

  @override
  String get chat_askAttune => 'Ask Attune';

  @override
  String get chat_askAttuneSubtitle => 'Talk it through with Attune';

  @override
  String get chat_askSupport => 'Ask for support';

  @override
  String get chat_askSupportSubtitle => 'Let them know you need them';

  @override
  String get chat_hardMoment => 'In a hard moment';

  @override
  String get chat_hardMomentSubtitle => 'Slow things down together';

  @override
  String get chat_quickActions => 'Quick actions';

  @override
  String get chat_quickActionsSubtitle => 'Add to the calendar, a note or a win';

  @override
  String get chat_translatorUnavailable => 'Translator unavailable right now. Your draft is still here.';

  @override
  String get chat_findingMessage => 'Finding that message…';

  @override
  String get chat_readOnly => 'This conversation is read-only.';

  @override
  String get chat_bannerSyncFailed => 'Could not sync';

  @override
  String get chat_retry => 'Retry';

  @override
  String get chat_bannerArchived => 'Conversation archived';

  @override
  String get chat_bannerReadOnlyBody => 'This chat is read-only.';

  @override
  String get chat_offline => 'Offline';

  @override
  String get chat_bannerOfflineBody => 'Messages will queue locally until you reconnect.';

  @override
  String get chat_bannerReadOnlyTitle => 'Read-only';

  @override
  String get chat_syncing => 'Syncing';

  @override
  String get chat_partnerActive => '\nActive in this chat';

  @override
  String get chat_quickActionsHide => 'Hide quick actions';

  @override
  String get chat_gameInviteSubtitle => 'Invite them to play';

  @override
  String get chat_jarSaved => 'Saved to your jar';

  @override
  String get chat_jarRemoved => 'Removed from your jar';

  @override
  String get chat_couldntTryAgain => 'Couldn\'t do that. Try again.';

  @override
  String get chat_noLongerAvailable => 'This conversation is no longer available.';

  @override
  String get chat_copied => 'Copied to clipboard';

  @override
  String get chat_linkCopied => 'Link copied';

  @override
  String get chat_starFailed => 'Couldn\'t star the message. Try again.';

  @override
  String get chat_unstarFailed => 'Couldn\'t unstar the message. Try again.';

  @override
  String get chat_pinFailed => 'Couldn\'t pin the message. You may already have 3 pinned messages.';

  @override
  String get chat_unpinFailed => 'Couldn\'t unpin the message. Try again.';

  @override
  String get chat_reactFailed => 'Couldn\'t add your reaction. Try again.';

  @override
  String get chat_unreactFailed => 'Couldn\'t remove your reaction. Try again.';

  @override
  String get chat_winAsk => 'What was the best part?';

  @override
  String get chat_deleteMessageTitle => 'Delete message?';

  @override
  String get chat_deleteMessageBody => 'This cannot be undone.';

  @override
  String get chat_cancel => 'Cancel';

  @override
  String get chat_deleteFailed => 'Couldn\'t delete the message. Try again.';

  @override
  String get chat_editMessage => 'Edit message';

  @override
  String get chat_save => 'Save';

  @override
  String get chat_editFailed => 'Couldn\'t save your edit. Try again.';

  @override
  String get chat_editHistoryFailed => 'Couldn\'t load the edit history right now.';

  @override
  String get chat_editHistory => 'Edit history';

  @override
  String get chat_youDeletedMessage => 'You deleted this message';

  @override
  String get chat_messageDeleted => 'This message was deleted';

  @override
  String get chat_replyingToYou => 'Replying to you';

  @override
  String chat_replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chat_partnerFallback => 'Partner';

  @override
  String get chat_yourPartnerLower => 'your partner';

  @override
  String get chat_syncedJustNow => 'Synced just now';

  @override
  String chat_syncedSecondsAgo(int count) {
    return 'Synced ${count}s ago';
  }

  @override
  String chat_syncedMinutesAgo(int count) {
    return 'Synced ${count}m ago';
  }

  @override
  String chat_syncedHoursAgo(int count) {
    return 'Synced ${count}h ago';
  }

  @override
  String chat_bannerOfflineQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages queued. They will send when you reconnect.',
      one: '1 message queued. They will send when you reconnect.',
    );
    return '$_temp0';
  }

  @override
  String get chat_noRelationshipChat => 'No relationship chat is available yet.';

  @override
  String get chat_reload => 'Reload chat';

  @override
  String get chat_ephemeralCameraDenied => 'Camera access is needed to record.';

  @override
  String get chat_ephemeralTooLong => 'That recording is too long.';

  @override
  String get chat_ephemeralPrepareFailed => 'Could not prepare that video. Try again.';

  @override
  String get chat_ephemeralTooShort => 'That clip is too short.';

  @override
  String get chat_ephemeralUnavailable => 'That video is no longer available.';

  @override
  String get chat_alreadyViewed => 'Already viewed';

  @override
  String get chat_videoPlayFailed => 'Couldn\'t play this video';

  @override
  String get chat_tapToClose => 'Tap to close';

  @override
  String get chat_addCaption => 'Add a caption';

  @override
  String get chat_goToMessage => 'Go to message';

  @override
  String get chat_photoRetry => 'Photo didn\'t load. Tap to retry';

  @override
  String get chat_videoRetry => 'Video didn\'t load. Tap to retry';

  @override
  String get chat_videoDownloading => 'Downloading video';

  @override
  String chat_positionOf(int index, int total) {
    return '$index of $total';
  }

  @override
  String get chat_removeDocument => 'Remove this document';

  @override
  String get chat_removeVideo => 'Remove this video';

  @override
  String get chat_removePhoto => 'Remove this photo';

  @override
  String chat_videoCutLength(String sending, String total) {
    return '$sending of $total will be sent';
  }

  @override
  String get chat_trim => 'Trim';

  @override
  String chat_videoMaxLength(int minutes) {
    return 'Videos can be up to $minutes minutes, so the start is sent. Trim to choose a different part.';
  }

  @override
  String get chat_messageInfo => 'Message info';

  @override
  String get chat_messageInfoNone => 'No delivery details yet.';

  @override
  String get chat_infoDeleted => 'Deleted';

  @override
  String get chat_infoSent => 'Sent';

  @override
  String get chat_infoEdited => 'Edited';

  @override
  String get chat_infoDelivered => 'Delivered';

  @override
  String get chat_infoRead => 'Read';

  @override
  String get chat_infoFailed => 'Failed to send';

  @override
  String get chat_infoViewed => 'Viewed';

  @override
  String get chat_infoYouViewed => 'You viewed this';

  @override
  String get chat_previousRelationships => 'Previous relationships';

  @override
  String get chat_previousNone => 'No previous relationships.';

  @override
  String get chat_planSearch => 'Search your plans';

  @override
  String get chat_planLoadFailed => 'Your plans couldn\'t be loaded. Check your connection and try again.';

  @override
  String get chat_planLoading => 'Loading plans';

  @override
  String get chat_starredMessages => 'Starred messages';

  @override
  String get chat_starredNone => 'No starred messages yet.';

  @override
  String get chat_starredLoadFailed => 'Couldn\'t load starred messages.';

  @override
  String get chat_streakLoadFailed => 'Couldn\'t load this streak. Try again in a moment.';

  @override
  String get chat_streakGone => 'This streak is no longer available.';

  @override
  String get chat_trimVideo => 'Trim video';

  @override
  String get chat_useClip => 'Use this clip';

  @override
  String get chat_planNone => 'You have no plans yet. The trips, goals and date nights you make in Planning show here, ready to share.';

  @override
  String chat_infoDateAtTime(String date, String time) {
    return '$date at $time';
  }

  @override
  String get chat_signInToAccess => 'Sign in to access chat.';

  @override
  String get chat_backgroundPattern => 'Attune pattern';

  @override
  String get chat_backgroundPatternSubtitle => 'With day patterns on special days';

  @override
  String get chat_backgroundPlain => 'Plain';

  @override
  String get chat_backgroundPlainSubtitle => 'Just the background colour';

  @override
  String get chat_backgroundPhoto => 'Your photo';

  @override
  String get chat_backgroundPhotoInUse => 'In use. It stays on this phone.';

  @override
  String get chat_backgroundPhotoPick => 'From your photos. It stays on this phone.';

  @override
  String get chat_backgroundPrivate => 'Only you see your background. Your partner keeps their own.';

  @override
  String get chat_sampleDinner => 'Dinner at ours tonight?';

  @override
  String get chat_sampleDessert => 'Yes! I’ll bring dessert';

  @override
  String get chat_backgroundDim => 'Dim';

  @override
  String chat_percent(int value) {
    return '$value percent';
  }

  @override
  String get chat_backgroundShowPattern => 'Show pattern';

  @override
  String get chat_backgroundShowPatternSubtitle => 'Over your photo; set how strong below';

  @override
  String get chat_backgroundPatternOpacity => 'Pattern opacity';

  @override
  String chat_backgroundPatternOpacityValue(int value) {
    return 'Pattern opacity $value percent';
  }

  @override
  String get chat_backgroundChooseAnother => 'Choose another photo';

  @override
  String get chat_happyBirthday => 'Happy birthday';

  @override
  String chat_sampleGreeting(String greeting) {
    return '$greeting, my love';
  }

  @override
  String get chat_sampleGreetingReply => 'And to you! Dinner at ours tonight?';

  @override
  String get chat_dayGarlandCaption => 'On Conversations and in your chat';

  @override
  String get chat_dayPlay => 'Play the moment';

  @override
  String get chat_yourPartner => 'Your partner';

  @override
  String get chat_dayNoteOff => 'Turn this on to see it in your chat on the day.';

  @override
  String get chat_dayNoteContrast => 'Increase Contrast is on, so your chat stays plain. The garland, greeting and moment still come on the day.';

  @override
  String get chat_dayNotePhoto => 'Your photo stays. The garland, greeting and moment still come on the day; turn on Show pattern for your photo to see the pattern too.';

  @override
  String get chat_dayNotePlain => 'Your chat stays Plain. The garland, greeting and moment still come on the day; choose the Attune pattern to see the pattern too.';

  @override
  String get chat_messageHint => 'Message';

  @override
  String get chat_tapToRetry => 'Tap to retry';

  @override
  String get chat_sayHello => 'Say hello';

  @override
  String get chat_sayHelloTo => 'Say hello to';

  @override
  String chat_sayHelloToName(String name) {
    return 'Say hello to $name';
  }

  @override
  String get chat_emptyHint => 'Whenever you are ready, here are a few things you can do in this chat.';

  @override
  String get chat_contactGone => 'This contact is no longer available';

  @override
  String get chat_contact => 'Contact';

  @override
  String chat_contactCardLabel(String name) {
    return 'Contact card for $name';
  }

  @override
  String get chat_contactCardHint => 'Shows ways to reach them';

  @override
  String get chat_fileOpensHint => 'Opens the file';

  @override
  String get chat_fileDownloadFailed => 'That file could not be downloaded. Check your connection.';

  @override
  String get chat_fileGone => 'That file is no longer available.';

  @override
  String get chat_stopSending => 'Stop sending';

  @override
  String get chat_greetingOpensTogether => 'Opens your time together';

  @override
  String get chat_planRemoved => 'This plan was removed';

  @override
  String chat_planIn(String category) {
    return 'Plan in $category';
  }

  @override
  String get chat_plan => 'Plan';

  @override
  String get chat_planOpensHint => 'Opens the plan';

  @override
  String get chat_quickActionsClose => 'Close quick actions';

  @override
  String get chat_detailsAboutSubtitle => 'About your relationship';

  @override
  String get chat_detailsShareLocation => 'Share my location';

  @override
  String get chat_detailsShareLocationSubtitle => 'Shares your neighbourhood, never your address.';

  @override
  String get chat_detailsShareLocationFailed => 'Couldn\'t update location sharing. Try again.';

  @override
  String get chat_detailsEnd => 'End relationship';

  @override
  String get chat_detailsEndSubtitle => 'Your chat stays readable for 30 days, then closes';

  @override
  String get chat_detailsSearch => 'Search';

  @override
  String get chat_detailsSearchSubtitle => 'Look for a message in this chat';

  @override
  String get chat_detailsMedia => 'Media, docs and links';

  @override
  String get chat_detailsMediaSubtitle => 'Media exchanged in this chat';

  @override
  String get chat_detailsStarredSubtitle => 'Messages you\'ve starred, just for you';

  @override
  String get chat_detailsExport => 'Export chat history';

  @override
  String get chat_detailsExportSubtitle => 'Export read-only chat from Attune';

  @override
  String get chat_detailsImportOff => 'Cannot import chats right now.';

  @override
  String get chat_detailsImportSubtitle => 'Bring in a previous conversation from other platforms like WhatsApp';

  @override
  String get chat_detailsBackground => 'Chat background';

  @override
  String get chat_detailsSeasons => 'Seasonal patterns';

  @override
  String get chat_detailsSeasonsSubtitle => 'Your anniversary, and the seasons you celebrate';

  @override
  String get chat_detailsPreviousSubtitle => 'Read-only chat history from past relationships';

  @override
  String get chat_detailsReplays => 'Allow streak replays';

  @override
  String get chat_detailsReplaysSubtitle => 'They can rewatch your streaks up to 3 times instead of once';

  @override
  String get chat_attachPhotosVideos => 'Photos & videos';

  @override
  String get chat_attachCamera => 'Camera';

  @override
  String get chat_attachPlans => 'Plans';

  @override
  String get chat_attachLocation => 'Location';

  @override
  String get chat_micAccessNeeded => 'Attune needs microphone access to send voice messages';

  @override
  String get chat_recordStartFailed => 'Could not start recording. Please try again.';

  @override
  String get chat_recordSendFailed => 'That recording could not be sent. Please try again.';

  @override
  String get chat_recordHold => 'Hold to record a voice message';

  @override
  String get chat_leaveAttune => 'Leave Attune';

  @override
  String get chat_helpMeSay => 'Help me say this';

  @override
  String get chat_games => 'Games';

  @override
  String get chat_attachments => 'Attachments';

  @override
  String get chat_sendGameInvite => 'Send game invitation';

  @override
  String get chat_sendMessage => 'Send message';

  @override
  String get chat_jarTitle => 'Your appreciation jar';

  @override
  String get chat_jarSubtitle => 'The notes you kept';

  @override
  String get chat_journalSubtitle => 'Reflection journal';

  @override
  String get chat_planningStart => 'Start planning together';

  @override
  String get chat_togetherAddHint => 'Add when you got together';

  @override
  String get chat_togetherOpenHint => 'Your time together';

  @override
  String get chat_daysTop => 'days';

  @override
  String get chat_daysBottom => 'together';

  @override
  String get chat_seeAll => 'See all';

  @override
  String get chat_calendar => 'Calendar';

  @override
  String get chat_loading => 'Loading chat';

  @override
  String get chat_linkOpenFailed => 'Couldn\'t open that link.';

  @override
  String chat_todayAtTime(String time) {
    return 'Today at $time';
  }

  @override
  String get chat_reply => 'Reply';

  @override
  String get chat_copy => 'Copy';

  @override
  String get chat_copyLink => 'Copy link';

  @override
  String get chat_unstar => 'Unstar';

  @override
  String get chat_star => 'Star';

  @override
  String get chat_unpin => 'Unpin';

  @override
  String get chat_pin => 'Pin';

  @override
  String get chat_info => 'Info';

  @override
  String get chat_jarRemove => 'Remove from my jar';

  @override
  String get chat_jarSave => 'Save to my jar';

  @override
  String get chat_edit => 'Edit';

  @override
  String chat_importDateRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String chat_photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Photos',
      one: '1 Photo',
    );
    return '$_temp0';
  }

  @override
  String chat_mediaPhotosAndVideos(int photos, int videos) {
    String _temp0 = intl.Intl.pluralLogic(
      photos,
      locale: localeName,
      other: '$photos Photos',
      one: '1 Photo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      videos,
      locale: localeName,
      other: '$videos Videos',
      one: '1 Video',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String chat_mediaGroupLabel(String summary, int index, int total) {
    return '$summary. Item $index of $total. Swipe horizontally to browse. Double tap to open.';
  }

  @override
  String get chat_dateToday => 'Today';

  @override
  String get chat_dateYesterday => 'Yesterday';

  @override
  String get chat_seasonNewYear => 'New Year';

  @override
  String get chat_seasonValentines => 'Valentine\'s Day';

  @override
  String get chat_seasonChristmas => 'Christmas';

  @override
  String get chat_seasonEaster => 'Easter';

  @override
  String get chat_seasonRamadan => 'Ramadan';

  @override
  String get chat_seasonEidAlFitr => 'Eid al-Fitr';

  @override
  String get chat_seasonEidAlAdha => 'Eid al-Adha';

  @override
  String get chat_seasonNewYearWhen => '31 December to 2 January';

  @override
  String get chat_seasonValentinesWhen => '14 February';

  @override
  String get chat_seasonChristmasWhen => '24 to 26 December';

  @override
  String get chat_seasonEasterWhen => 'Good Friday to Easter Monday';

  @override
  String get chat_seasonRamadanWhen => 'The whole month';

  @override
  String get chat_seasonEidAlFitrWhen => 'The 3 days after Ramadan';

  @override
  String get chat_seasonEidAlAdhaWhen => 'The 4 days of Eid';

  @override
  String get chat_seasonsPhotoNote => 'Using your photo. On the day the garland, greeting and moment still come; the day\'s pattern shows when you turn on Show pattern for your photo.';

  @override
  String get chat_seasonsFooter => 'Only you see your choices. They stay on this phone. Ramadan and Eid follow the Umm al-Qura calendar, so they may be a day off from your local moon sighting.';

  @override
  String get chat_previewAnniversary => 'Preview anniversary';

  @override
  String get chat_previewAnniversaryGreeting => 'Happy anniversary 💛';

  @override
  String get chat_previewMilestone => 'Preview milestone';

  @override
  String get chat_previewMilestoneGreeting => 'Day 1,000 together 💛';

  @override
  String get chat_previewBirthday => 'Preview birthday';

  @override
  String get chat_previewBirthdayGreeting => 'Ama\'s birthday 🎂';

  @override
  String get chat_seasonsAnniversary => 'Anniversary and milestones';

  @override
  String get chat_seasonsAnniversarySubtitle => 'Your anniversary, birthdays you saved, day 90, 6 months, day 500, then every 1,000 days';

  @override
  String get chat_preview => 'Preview';

  @override
  String chat_videoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Videos',
      one: '1 Video',
    );
    return '$_temp0';
  }

  @override
  String chat_overLimitPaste(String limit) {
    return 'That was too long to paste in full. We kept what fits in the $limit-character limit.';
  }

  @override
  String chat_messageTooLong(String limit) {
    return 'That message is too long. The limit is $limit characters. Trim it a little and try again.';
  }

  @override
  String chat_unreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
    );
    return '$_temp0';
  }

  @override
  String chat_jumpToNewestCount(int count) {
    return 'Jump to newest, $count new';
  }

  @override
  String get chat_jumpToNewest => 'Jump to newest message';

  @override
  String chat_reactionMine(String emoji) {
    return 'Your reaction $emoji';
  }

  @override
  String chat_reactionPartner(String emoji) {
    return 'Partner reaction $emoji';
  }

  @override
  String get chat_statusQueued => 'Queued';

  @override
  String get chat_statusSending => 'Sending';

  @override
  String get chat_statusFailed => 'Failed';

  @override
  String chat_messageStatus(String status) {
    return 'Message status: $status';
  }

  @override
  String get chat_streakPlay => 'Play';

  @override
  String chat_streakPlayCount(int count) {
    return 'Play ${count}x';
  }

  @override
  String get chat_videoCancelling => 'Cancelling…';

  @override
  String get chat_videoPrepareHint => 'This can take a moment for longer clips.';

  @override
  String chat_voiceSpokenPosition(String position, String total) {
    return '$position of $total';
  }

  @override
  String chat_voiceSpokenSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String chat_voiceSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String chat_voiceSpokenMinutesSeconds(int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    String _temp1 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String chat_voiceSpeed(String speed) {
    return 'Playback speed $speed';
  }

  @override
  String get chat_storyGone => 'Story no longer available';

  @override
  String get chat_importedFromWhatsApp => 'Imported from WhatsApp';

  @override
  String get chat_originalDeleted => 'Original message deleted';

  @override
  String get chat_reactionsSearch => 'Search reactions';

  @override
  String get chat_reactionsNone => 'No reactions found';

  @override
  String get chat_back => 'Back';

  @override
  String get chat_noticedNoteLabel => 'An I noticed note';

  @override
  String get chat_winLabel => 'A win';

  @override
  String get chat_videoExpired => 'Video expired';

  @override
  String get chat_unsupportedMessage => 'Unsupported message';

  @override
  String get chat_editedOpensHistory => 'Edited. Shows edit history';

  @override
  String get chat_moveUp => 'Move up';

  @override
  String get chat_moveDown => 'Move down';

  @override
  String get chat_cancelReply => 'Cancel reply';

  @override
  String get chat_streakNotSentLabel => 'Streak not sent';

  @override
  String get chat_notSentRetry => 'Not sent. Tap to retry';

  @override
  String get chat_notSent => 'Not sent';

  @override
  String get chat_streakExpired => 'Streak expired';

  @override
  String get chat_streakLockHint => 'Swipe up to record hands-free';

  @override
  String get chat_videoPlayRetry => 'Couldn\'t play the video. Tap to retry.';

  @override
  String get chat_videoPreparing => 'Preparing video';

  @override
  String get chat_voicePlayFailed => 'That voice message could not play';

  @override
  String get chat_voiceLoading => 'Loading voice message';

  @override
  String get chat_voicePause => 'Pause voice message';

  @override
  String get chat_voicePlay => 'Play voice message';

  @override
  String get chat_voicePosition => 'Voice message position';

  @override
  String get chat_recordReleaseCancelLabel => 'Release to cancel recording';

  @override
  String chat_recordingSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return 'Recording voice message, $_temp0';
  }

  @override
  String get chat_recordDelete => 'Delete recording';

  @override
  String get chat_recordReleaseCancel => 'Release to cancel';

  @override
  String get chat_recordSlideCancel => 'slide to cancel';

  @override
  String get chat_recordResume => 'Resume recording';

  @override
  String get chat_recordPause => 'Pause recording';

  @override
  String get chat_recordSend => 'Send voice message';

  @override
  String get chat_editHistoryCurrent => 'Current';

  @override
  String get chat_homeJournals => 'Journals';

  @override
  String get chat_homeTogether => 'Together';

  @override
  String get chat_close => 'Close';

  @override
  String get chat_loadingLabel => 'Loading';

  @override
  String get chat_fileOpening => 'Opening';

  @override
  String get chat_share => 'Share';

  @override
  String get chat_starred => 'Starred';

  @override
  String get chat_remove => 'Remove';

  @override
  String get chat_previewNone => 'No messages yet';

  @override
  String chat_previewPlanNamed(String name) {
    return 'Plan: $name';
  }

  @override
  String get chat_previewDocument => 'Document';

  @override
  String chat_previewDocumentNamed(String name) {
    return 'Document: $name';
  }

  @override
  String get chat_previewAskedMine => 'You asked where they are';

  @override
  String get chat_previewAskedTheirs => 'Asked where you are';

  @override
  String get chat_previewPhoto => 'Photo';

  @override
  String get chat_previewVideo => 'Video';

  @override
  String get chat_previewVoice => 'Voice message';

  @override
  String get chat_previewStreak => 'Streak';

  @override
  String get chat_previewGame => 'Game';

  @override
  String get chat_previewLocation => 'Location';

  @override
  String get chat_previewLiveLocation => 'Live location';

  @override
  String get chat_previewWin => 'Win';

  @override
  String chat_previewWithCaption(String label, String caption) {
    return '$label: $caption';
  }

  @override
  String get chat_seenReceiptsTitle => 'Show when we\'ve seen things';

  @override
  String get chat_seenReceiptsAsk1Line => 'Read receipts are off to start. Turn them on together whenever you like.';

  @override
  String get chat_seenReceiptsFailure => 'Couldn\'t update this setting. Try again.';

  @override
  String get chat_seenReceiptsOn => 'On for both of you. Read ticks and story seen marks show. Either of you can turn this off.';

  @override
  String get chat_seenReceiptsMineOn => 'Turns on once you\'ve both turned it on.';

  @override
  String get chat_seenReceiptsOff => 'Off. Read ticks and story seen marks stay hidden for both of you. Turn it on together whenever you like.';

  @override
  String get chat_archivedReason => 'This conversation has been archived and is no longer available.';

  @override
  String get chat_readOnlyReason => 'This relationship chat is read-only.';

  @override
  String get chat_jarOpensHint => 'Opens the jar';

  @override
  String get chat_couplesTitle => 'Couples';

  @override
  String get chat_streakSending => 'Sending…';

  @override
  String get chat_streakOpened => 'Opened';

  @override
  String chat_secondsShort(int count) {
    return '${count}s';
  }

  @override
  String get chat_fileFallbackName => 'File';

  @override
  String get chat_greetingNewYear => 'Happy New Year';

  @override
  String get chat_greetingValentines => 'Happy Valentine\'s';

  @override
  String get chat_greetingChristmas => 'Merry Christmas';

  @override
  String get chat_greetingEaster => 'Happy Easter';

  @override
  String get chat_greetingRamadan => 'Ramadan Mubarak';

  @override
  String get chat_greetingEid => 'Eid Mubarak';

  @override
  String get chat_greetingAnniversary => 'Happy anniversary 💛';

  @override
  String get chat_greetingSixMonths => '6 months together 💛';

  @override
  String chat_greetingDayCount(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    return 'Day $daysString together 💛';
  }

  @override
  String chat_greetingBirthday(String title) {
    return '$title 🎂';
  }

  @override
  String get chat_errOffline => 'You appear to be offline. Your message will send when you reconnect.';

  @override
  String get chat_errNoAccess => 'You no longer have access to this conversation.';

  @override
  String get chat_errArchived => 'This conversation has been archived.';

  @override
  String get chat_errPayloadInvalid => 'This message could not be sent.';

  @override
  String get chat_errVoiceTooLong => 'That voice message is too long to send.';

  @override
  String get chat_errVideoTooLarge => 'That video is too large to send — try a shorter clip.';

  @override
  String get chat_errFileTooLarge => 'That file is larger than 25 MB, so it can\'t be sent.';

  @override
  String get chat_errPhotoTooLarge => 'That photo is too large to send.';

  @override
  String get chat_errVoiceFailed => 'That voice message could not be sent. Try recording it again.';

  @override
  String get chat_errVideoFailed => 'That video could not be sent. Try a different one.';

  @override
  String get chat_errFileFailed => 'That file could not be sent. Try a different one.';

  @override
  String get chat_errImageFailed => 'That image could not be sent. Try a different one.';

  @override
  String get chat_errRateLimited => 'You\'re sending very quickly. Please wait a moment and try again.';

  @override
  String get chat_errUnavailable => 'Chat is temporarily unavailable. Please try again shortly.';

  @override
  String get chat_errNotSent => 'Message not sent. Tap to retry.';

  @override
  String get chat_errLoadOffline => 'You appear to be offline. Your messages will refresh when you reconnect.';

  @override
  String get chat_errLoadFailed => 'Your messages couldn\'t load right now. Try again in a moment.';

  @override
  String get chat_errConversationGone => 'This conversation is no longer available.';

  @override
  String get chat_errConversationGoneAccount => 'This conversation is no longer available for this account.';

  @override
  String get chat_errImageGone => 'That image is no longer available.';

  @override
  String get chat_errVoiceGone => 'That voice message is no longer available.';

  @override
  String get chat_errFileGone => 'That file is no longer available.';

  @override
  String get chat_errStreakGone => 'That streak is no longer available.';

  @override
  String get chat_errVideoGone => 'That video is no longer available.';

  @override
  String get chat_errVideoTooLongSend => 'That video is too long to send.';

  @override
  String get chat_errImageType => 'That file type is not supported. Choose a JPG, PNG, or WebP image.';

  @override
  String get chat_errImageTooLarge => 'That image is too large to send. Try a smaller one.';

  @override
  String get chat_errImageUnreadable => 'That image could not be read. Try a different one.';

  @override
  String get chat_errVideoType => 'That file type is not supported. Choose an MP4 or MOV video.';

  @override
  String get chat_errVideoOver500 => 'That video is more than 500MB. Trim it shorter or compress it before sending.';

  @override
  String get chat_errVideoCompress => 'That video couldn\'t be compressed small enough to send. Try trimming it shorter.';

  @override
  String get chat_errVideoOver3Min => 'That video is too long. Trim it to 3 minutes or less.';

  @override
  String get chat_errClipTooShort => 'That clip is too short to send.';

  @override
  String get chat_errVideoUnreadable => 'That video could not be read. Try a different one.';

  @override
  String get chat_errVideoPrepare => 'Could not prepare that video. Try again.';

  @override
  String get chat_errMediaPrepare => 'That media could not be prepared. Try choosing it again.';

  @override
  String get chat_errUnsentOne => 'Your unsent message can\'t be delivered — this chat is read-only now. You can remove it.';

  @override
  String chat_errUnsentMany(int count) {
    return 'Your $count unsent messages can\'t be delivered — this chat is read-only now. You can remove them.';
  }

  @override
  String get chat_fileUnsupported => 'That kind of file can\'t be sent here. You can send PDF, Word, Excel, PowerPoint, text and CSV files.';

  @override
  String get chat_fileTooLarge => 'That file is larger than 25 MB, so it can\'t be sent here.';

  @override
  String get chat_fileUnreadable => 'That file could not be opened. Try a different one.';

  @override
  String get chat_fileLeftOutOne => 'One of the documents couldn\'t be sent, so it was left out. You can send PDF, Word, Excel, PowerPoint, text and CSV files up to 25 MB.';

  @override
  String chat_fileLeftOutMany(int count) {
    return '$count of the documents couldn\'t be sent, so they were left out. You can send PDF, Word, Excel, PowerPoint, text and CSV files up to 25 MB.';
  }

  @override
  String get chat_importErrEmptyOrLarge => 'This export is empty or exceeds the allowed file size.';

  @override
  String get chat_importErrFileType => 'Choose a WhatsApp .txt or .zip export without media.';

  @override
  String get chat_importErrParticipants => 'This export contains more than two participant labels.';

  @override
  String get chat_importErrTooManyMessages => 'This export contains more messages than can be imported safely.';

  @override
  String get chat_importErrNotTwoPerson => 'We couldn\'t read this as a two-person WhatsApp export.';

  @override
  String get chat_importErrArchiveText => 'The WhatsApp archive must contain exactly one text export.';

  @override
  String get chat_importErrTextTooLarge => 'The text export is too large.';

  @override
  String get chat_importErrDate => 'We couldn\'t read one of the dates in this WhatsApp export.';

  @override
  String get chat_nameEnter => 'Enter a name for your chat.';

  @override
  String get chat_nameTooLong => 'Keep it under 30 characters.';

  @override
  String get chat_you => 'You';

  @override
  String get chat_streakExpiredShort => 'Expired';
}
