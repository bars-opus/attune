import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Nano Embryo'**
  String get appName;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'Your innovative app'**
  String get appDescription;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get commonLogin;

  /// No description provided for @commonLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get commonLogout;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get commonAccept;

  /// No description provided for @commonReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get commonReject;

  /// No description provided for @introGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get introGetStarted;

  /// No description provided for @actionsBlock.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get actionsBlock;

  /// No description provided for @actionsReport.
  ///
  /// In en, this message translates to:
  /// **'Report user'**
  String get actionsReport;

  /// No description provided for @actionsSend.
  ///
  /// In en, this message translates to:
  /// **'Send to chat'**
  String get actionsSend;

  /// No description provided for @actionsShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionsShare;

  /// No description provided for @actionsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get actionsCopy;

  /// No description provided for @appInfoVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get appInfoVersion;

  /// No description provided for @appInfoSupportEmail.
  ///
  /// In en, this message translates to:
  /// **'Support email'**
  String get appInfoSupportEmail;

  /// About Attune: one line on what the app is, under its name.
  ///
  /// In en, this message translates to:
  /// **'Love, dating and you, in one calm place.'**
  String get appInfoAbout;

  /// No description provided for @appInfoVersionCopied.
  ///
  /// In en, this message translates to:
  /// **'Version copied'**
  String get appInfoVersionCopied;

  /// No description provided for @appInfoCopyVersionHint.
  ///
  /// In en, this message translates to:
  /// **'Copies it, for a message to support'**
  String get appInfoCopyVersionHint;

  /// No description provided for @appInfoWhy.
  ///
  /// In en, this message translates to:
  /// **'Why Attune'**
  String get appInfoWhy;

  /// No description provided for @appInfoWhySubtitle.
  ///
  /// In en, this message translates to:
  /// **'What we are building, and why'**
  String get appInfoWhySubtitle;

  /// No description provided for @appInfoWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get appInfoWebsite;

  /// No description provided for @appInfoLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get appInfoLicences;

  /// No description provided for @appInfoLicencesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The software Attune is built with'**
  String get appInfoLicencesSubtitle;

  /// Intro screen title with app name placeholder
  ///
  /// In en, this message translates to:
  /// **'Welcome to {appName}'**
  String introTitle(String appName);

  /// No description provided for @introFeature1Title.
  ///
  /// In en, this message translates to:
  /// **'See Your Progress'**
  String get introFeature1Title;

  /// No description provided for @introFeature1Description.
  ///
  /// In en, this message translates to:
  /// **'Track your development milestones with detailed analytics and insights'**
  String get introFeature1Description;

  /// No description provided for @introFeature2Title.
  ///
  /// In en, this message translates to:
  /// **'Explore Templates'**
  String get introFeature2Title;

  /// No description provided for @introFeature2Description.
  ///
  /// In en, this message translates to:
  /// **'Discover pre-built components and screens for rapid development'**
  String get introFeature2Description;

  /// No description provided for @introFeature3Title.
  ///
  /// In en, this message translates to:
  /// **'Get Started Quickly'**
  String get introFeature3Title;

  /// No description provided for @introFeature3Description.
  ///
  /// In en, this message translates to:
  /// **'Jumpstart your project with zero-config setup and best practices'**
  String get introFeature3Description;

  /// No description provided for @appleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get appleSignIn;

  /// No description provided for @googleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get googleSignIn;

  /// No description provided for @appleRegister.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get appleRegister;

  /// No description provided for @googleRegister.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get googleRegister;

  /// No description provided for @emailAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter email and password'**
  String get emailAndPassword;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @legalConsentPart1.
  ///
  /// In en, this message translates to:
  /// **'Kindly read the '**
  String get legalConsentPart1;

  /// No description provided for @legalConsentPart2.
  ///
  /// In en, this message translates to:
  /// **'terms and conditions'**
  String get legalConsentPart2;

  /// Legal consent text with dynamic app name
  ///
  /// In en, this message translates to:
  /// **' and other legal documents that govern your use of {appName}.'**
  String legalConsentPart3(String appName);

  /// No description provided for @emailTitle.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailTitle;

  /// No description provided for @passwordTitle.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordTitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get loginEmailHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordHint;

  /// No description provided for @loginForgotPasswordPart1.
  ///
  /// In en, this message translates to:
  /// **'Have you forgotten your password? '**
  String get loginForgotPasswordPart1;

  /// No description provided for @loginForgotPasswordPart2.
  ///
  /// In en, this message translates to:
  /// **'Tap here'**
  String get loginForgotPasswordPart2;

  /// No description provided for @loginForgotPasswordPart3.
  ///
  /// In en, this message translates to:
  /// **' to reset your password?'**
  String get loginForgotPasswordPart3;

  /// No description provided for @commonConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get commonConfirmPasswordLabel;

  /// No description provided for @commonConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get commonConfirmPasswordHint;

  /// No description provided for @commonPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get commonPasswordsDoNotMatch;

  /// No description provided for @commonPasswordConfirmRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get commonPasswordConfirmRequired;

  /// Snackbar shown when a field passes validation
  ///
  /// In en, this message translates to:
  /// **'{field} is valid'**
  String commonFieldIsValid(String field);

  /// No description provided for @commonPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait for the current operation to complete'**
  String get commonPleaseWait;

  /// No description provided for @commonUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get commonUnexpectedError;

  /// No description provided for @commonSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonSomethingWentWrong;

  /// No description provided for @commonEnterEmailAndRetry.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address and try again'**
  String get commonEnterEmailAndRetry;

  /// No description provided for @commonLearnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get commonLearnMore;

  /// No description provided for @authSignUpVerificationSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent! Please check your inbox.'**
  String get authSignUpVerificationSent;

  /// Sign-up failure message with error details
  ///
  /// In en, this message translates to:
  /// **'Sign-up failed: {error}'**
  String authSignUpFailed(String error);

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a link to reset your password.'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authSendResetLink;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToSignIn;

  /// No description provided for @authUsernameScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your username'**
  String get authUsernameScreenTitle;

  /// No description provided for @authUsernameScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is how others will see you. You can change it later.'**
  String get authUsernameScreenSubtitle;

  /// No description provided for @authUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsernameLabel;

  /// No description provided for @authUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a username'**
  String get authUsernameHint;

  /// Validation error for minimum username length
  ///
  /// In en, this message translates to:
  /// **'Username must be at least {min} characters'**
  String authUsernameMinLength(int min);

  /// Validation error for maximum username length
  ///
  /// In en, this message translates to:
  /// **'Username must be at most {max} characters'**
  String authUsernameMaxLength(int max);

  /// No description provided for @authUsernameFormatError.
  ///
  /// In en, this message translates to:
  /// **'Only letters, numbers, and underscores are allowed'**
  String get authUsernameFormatError;

  /// No description provided for @authUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken'**
  String get authUsernameTaken;

  /// No description provided for @authUsernameCheckError.
  ///
  /// In en, this message translates to:
  /// **'Unable to check username availability. Please try again.'**
  String get authUsernameCheckError;

  /// No description provided for @authUsernameSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your username. Please try again.'**
  String get authUsernameSaveError;

  /// No description provided for @authUsernameSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Username saved successfully!'**
  String get authUsernameSavedSuccess;

  /// No description provided for @authUpdatePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create new password'**
  String get authUpdatePasswordTitle;

  /// No description provided for @authUpdatePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get authUpdatePasswordButton;

  /// No description provided for @authUpdatePasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully. Please sign in again.'**
  String get authUpdatePasswordSuccess;

  /// No description provided for @authPasswordResetSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authPasswordResetSentTitle;

  /// No description provided for @authPasswordResetSentBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a password reset link to'**
  String get authPasswordResetSentBody;

  /// No description provided for @authPasswordResetSentNote.
  ///
  /// In en, this message translates to:
  /// **'Tap the link in the email to set a new password. The link expires in 1 hour.'**
  String get authPasswordResetSentNote;

  /// No description provided for @authGuestHello.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get authGuestHello;

  /// Welcome text for guest users on the login profile screen
  ///
  /// In en, this message translates to:
  /// **'You\'re browsing {appName} as a guest. Sign in with your phone number to start your shared space with your partner — it takes a few seconds.'**
  String authGuestOverview(String appName);

  /// Main title on the intro screen with app name
  ///
  /// In en, this message translates to:
  /// **'Welcome to\n{appName}'**
  String authIntroTitle(String appName);

  /// No description provided for @authIntroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the platform we built for you. Enjoy and have fun — the best is waiting.'**
  String get authIntroSubtitle;

  /// No description provided for @authReadLegalities.
  ///
  /// In en, this message translates to:
  /// **'Read legalities'**
  String get authReadLegalities;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get authPasswordRequired;

  /// No description provided for @authCreatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating account...'**
  String get authCreatingAccount;

  /// No description provided for @authAccountCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully!'**
  String get authAccountCreatedSuccess;

  /// No description provided for @authCheckEmailToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Please check your email to confirm your account'**
  String get authCheckEmailToConfirm;

  /// No description provided for @authSigningInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Signing in with Google...'**
  String get authSigningInWithGoogle;

  /// No description provided for @authGoogleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed: {error}'**
  String authGoogleSignInFailed(String error);

  /// No description provided for @authAuthenticatingWithApple.
  ///
  /// In en, this message translates to:
  /// **'Authenticating with Apple...'**
  String get authAuthenticatingWithApple;

  /// No description provided for @authAppleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in failed: {error}'**
  String authAppleSignInFailed(String error);

  /// No description provided for @authSendingResetEmail.
  ///
  /// In en, this message translates to:
  /// **'Sending reset email...'**
  String get authSendingResetEmail;

  /// No description provided for @authResetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Reset email sent. Check your inbox.'**
  String get authResetEmailSent;

  /// No description provided for @authPasswordResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Password reset failed: {error}'**
  String authPasswordResetFailed(String error);

  /// No description provided for @authVerifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authVerifyEmailTitle;

  /// No description provided for @authVerifyEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation link to'**
  String get authVerifyEmailSubtitle;

  /// No description provided for @authVerifyEmailNote.
  ///
  /// In en, this message translates to:
  /// **'Tap the link in the email to verify your account and continue.'**
  String get authVerifyEmailNote;

  /// No description provided for @authConfirmationResent.
  ///
  /// In en, this message translates to:
  /// **'Confirmation email resent. Check your inbox.'**
  String get authConfirmationResent;

  /// No description provided for @authResendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to resend email. Please try again.'**
  String get authResendFailed;

  /// No description provided for @authResendEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Resend confirmation email'**
  String get authResendEmailButton;

  /// Button label with seconds remaining for resend cooldown
  ///
  /// In en, this message translates to:
  /// **'Resend email ({seconds}s)'**
  String authResendEmailCooldown(int seconds);

  /// No description provided for @currencySelectorPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select currency'**
  String get currencySelectorPlaceholder;

  /// No description provided for @currencySelectorNoSelected.
  ///
  /// In en, this message translates to:
  /// **'No currency selected'**
  String get currencySelectorNoSelected;

  /// No description provided for @currencySelectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Currency'**
  String get currencySelectorTitle;

  /// No description provided for @currencySelectorSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by currency, code, or flag...'**
  String get currencySelectorSearchHint;

  /// No description provided for @currencySelectorNoResults.
  ///
  /// In en, this message translates to:
  /// **'No currencies found'**
  String get currencySelectorNoResults;

  /// No description provided for @discoverScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discoverScreenTitle;

  /// No description provided for @discoverSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get discoverSearchHint;

  /// No description provided for @discoverAllShopsRegion.
  ///
  /// In en, this message translates to:
  /// **'All shops in your region'**
  String get discoverAllShopsRegion;

  /// No description provided for @discoverAllFreelancers.
  ///
  /// In en, this message translates to:
  /// **'All freelancers near you'**
  String get discoverAllFreelancers;

  /// No description provided for @discoverMarketplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get discoverMarketplaceTitle;

  /// No description provided for @discoverMarketplaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shop beauty products with cash on delivery'**
  String get discoverMarketplaceSubtitle;

  /// No description provided for @discoverBrowseProducts.
  ///
  /// In en, this message translates to:
  /// **'Browse products'**
  String get discoverBrowseProducts;

  /// No description provided for @discoverMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get discoverMyOrders;

  /// No description provided for @discoverCartTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get discoverCartTooltip;

  /// No description provided for @homeScheduleTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get homeScheduleTabLabel;

  /// No description provided for @homeDashboardTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get homeDashboardTabLabel;

  /// No description provided for @homeMapTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get homeMapTabLabel;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get validationRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get validationEmailInvalid;

  /// Password validation error with minimum length parameter
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {minLength} characters'**
  String validationPasswordLength(int minLength);

  /// No description provided for @validationPasswordUppercase.
  ///
  /// In en, this message translates to:
  /// **'Password must include at least one uppercase letter'**
  String get validationPasswordUppercase;

  /// No description provided for @loggingInIndicatorText.
  ///
  /// In en, this message translates to:
  /// **'Logging in...'**
  String get loggingInIndicatorText;

  /// No description provided for @loginSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Login successful!\nWelcome back'**
  String get loginSuccessful;

  /// No description provided for @errorLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please check your credentials'**
  String get errorLoginFailed;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection'**
  String get errorNetwork;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @editProfileNameFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get editProfileNameFieldTitle;

  /// No description provided for @editProfileNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get editProfileNameFieldLabel;

  /// No description provided for @editProfileUserFieldNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get editProfileUserFieldNameTitle;

  /// No description provided for @editProfileUsernameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'@username'**
  String get editProfileUsernameFieldLabel;

  /// No description provided for @editProfileBioFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get editProfileBioFieldTitle;

  /// No description provided for @editProfileBioFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get editProfileBioFieldLabel;

  /// No description provided for @editProfileScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileScreenTitle;

  /// No description provided for @editProfileSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get editProfileSettingTitle;

  /// No description provided for @editProfileSettingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your account'**
  String get editProfileSettingSubtitle;

  /// No description provided for @editProfileScreenEditShopTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Shop'**
  String get editProfileScreenEditShopTitle;

  /// No description provided for @editProfileScreenEditShopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change your shop information'**
  String get editProfileScreenEditShopSubtitle;

  /// No description provided for @languageScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language for the app interface.\nThis will not affect your device settings.'**
  String get languageScreenSubtitle;

  /// No description provided for @languageScreeUseDeviceLang.
  ///
  /// In en, this message translates to:
  /// **'Use Device Language.'**
  String get languageScreeUseDeviceLang;

  /// No description provided for @languageScreeUseDeviceLangNote.
  ///
  /// In en, this message translates to:
  /// **'This will reset to match your device system language.'**
  String get languageScreeUseDeviceLangNote;

  /// No description provided for @settingsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsScreenTitle;

  /// No description provided for @accountSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSectionTitle;

  /// No description provided for @profileItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileItemTitle;

  /// No description provided for @profileItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your personal data'**
  String get profileItemSubtitle;

  /// No description provided for @locationItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Location'**
  String get locationItemTitle;

  /// No description provided for @locationItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change your current city'**
  String get locationItemSubtitle;

  /// No description provided for @saveItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Contents'**
  String get saveItemTitle;

  /// No description provided for @saveItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Contents you have saved'**
  String get saveItemSubtitle;

  /// No description provided for @notificationsItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsItemTitle;

  /// No description provided for @notificationsItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Chat, to-dos and goal nudges'**
  String get notificationsItemSubtitle;

  /// No description provided for @mutedItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Muted Accounts'**
  String get mutedItemTitle;

  /// No description provided for @mutedItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Anonymous Opinions accounts you\'ve muted'**
  String get mutedItemSubtitle;

  /// No description provided for @qrCodeItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Share QR Code'**
  String get qrCodeItemTitle;

  /// No description provided for @qrCodeItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share your account QR code'**
  String get qrCodeItemSubtitle;

  /// No description provided for @shareProfileItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Profile'**
  String get shareProfileItemTitle;

  /// No description provided for @shareProfileItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share your profile with friends'**
  String get shareProfileItemSubtitle;

  /// No description provided for @appSettingsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettingsSectionTitle;

  /// No description provided for @appSettingsSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize your experience'**
  String get appSettingsSectionSubtitle;

  /// No description provided for @themeItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeItemTitle;

  /// No description provided for @themeItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Light, Dark, or System'**
  String get themeItemSubtitle;

  /// No description provided for @languageItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageItemTitle;

  /// No description provided for @languageItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change app language'**
  String get languageItemSubtitle;

  /// No description provided for @biometricItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric Login'**
  String get biometricItemTitle;

  /// No description provided for @biometricItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use Face ID or Touch ID'**
  String get biometricItemSubtitle;

  /// No description provided for @supportSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportSectionTitle;

  /// No description provided for @guideItemTitle.
  ///
  /// In en, this message translates to:
  /// **'User Guide'**
  String get guideItemTitle;

  /// No description provided for @guideItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Documentation and tutorials'**
  String get guideItemSubtitle;

  /// No description provided for @helpItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpItemTitle;

  /// No description provided for @helpItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answers, and how to reach us'**
  String get helpItemSubtitle;

  /// No description provided for @feedbackItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get feedbackItemTitle;

  /// No description provided for @feedbackItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share your thoughts'**
  String get feedbackItemSubtitle;

  /// No description provided for @rateItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate the App'**
  String get rateItemTitle;

  /// No description provided for @rateItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Leave a review'**
  String get rateItemSubtitle;

  /// About app title with dynamic app name
  ///
  /// In en, this message translates to:
  /// **'About {appName}'**
  String appInfoItemTitle(String appName);

  /// No description provided for @appInfoItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version, links and licences'**
  String get appInfoItemSubtitle;

  /// No description provided for @legalSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legalSectionTitle;

  /// No description provided for @termsItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms, Privacy & Policies'**
  String get termsItemTitle;

  /// No description provided for @termsItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read our terms'**
  String get termsItemSubtitle;

  /// No description provided for @licensesItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get licensesItemTitle;

  /// No description provided for @licensesItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Third-party libraries and licenses'**
  String get licensesItemSubtitle;

  /// No description provided for @accountActionsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Actions'**
  String get accountActionsSectionTitle;

  /// No description provided for @deactivateItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivateItemTitle;

  /// No description provided for @deactivateItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate out of your account'**
  String get deactivateItemSubtitle;

  /// No description provided for @deleteItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteItemTitle;

  /// No description provided for @deleteItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove your account'**
  String get deleteItemSubtitle;

  /// No description provided for @logoutItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logoutItemTitle;

  /// No description provided for @logoutItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account'**
  String get logoutItemSubtitle;

  /// No description provided for @logoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign you out. Check your connection and try again.'**
  String get logoutFailed;

  /// No description provided for @loadingDefaultMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingDefaultMessage;

  /// No description provided for @emptyStateNoDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyStateNoDataTitle;

  /// No description provided for @emptyStateNoDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When there\'s something to show, it\'ll appear here.'**
  String get emptyStateNoDataSubtitle;

  /// No description provided for @emptyStateNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get emptyStateNoResultsTitle;

  /// No description provided for @emptyStateNoResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try a different word or filter.'**
  String get emptyStateNoResultsSubtitle;

  /// No description provided for @emptyStateNoInternetTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get emptyStateNoInternetTitle;

  /// No description provided for @emptyStateNoInternetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get emptyStateNoInternetSubtitle;

  /// No description provided for @emptyStateNoMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get emptyStateNoMessagesTitle;

  /// No description provided for @emptyStateNoMessagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Say hello to start your conversation.'**
  String get emptyStateNoMessagesSubtitle;

  /// No description provided for @emptyStateRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get emptyStateRefresh;

  /// No description provided for @emptyStateClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get emptyStateClearFilters;

  /// No description provided for @emptyStateRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get emptyStateRetry;

  /// No description provided for @emptyStateStartChat.
  ///
  /// In en, this message translates to:
  /// **'Say hello'**
  String get emptyStateStartChat;

  /// No description provided for @errorNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get errorNetworkTitle;

  /// No description provided for @errorNetworkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to the server. Check your internet connection.'**
  String get errorNetworkSubtitle;

  /// No description provided for @errorServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Server Error'**
  String get errorServerTitle;

  /// No description provided for @errorServerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our end. Please try again later.'**
  String get errorServerSubtitle;

  /// No description provided for @errorClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Error'**
  String get errorClientTitle;

  /// No description provided for @errorClientSubtitle.
  ///
  /// In en, this message translates to:
  /// **'There was a problem with your request. Please check and try again.'**
  String get errorClientSubtitle;

  /// No description provided for @errorParsingTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Error'**
  String get errorParsingTitle;

  /// Error when failing to parse specific data type
  ///
  /// In en, this message translates to:
  /// **'Unable to process the {dataType}. This might be a temporary issue.'**
  String errorParsingSubtitle(String dataType);

  /// No description provided for @errorPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Access Denied'**
  String get errorPermissionTitle;

  /// Error for permission denial on specific content
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to access this {dataType}.'**
  String errorPermissionSubtitle(String dataType);

  /// No description provided for @errorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGenericTitle;

  /// Generic error message with data type context
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred while loading {dataType}. Please try again.'**
  String errorGenericSubtitle(String dataType);

  /// No description provided for @errorRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get errorRetry;

  /// No description provided for @errorCheckSettings.
  ///
  /// In en, this message translates to:
  /// **'Check settings'**
  String get errorCheckSettings;

  /// No description provided for @errorReport.
  ///
  /// In en, this message translates to:
  /// **'Report issue'**
  String get errorReport;

  /// No description provided for @errorGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get errorGoBack;

  /// No description provided for @errorRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get errorRefresh;

  /// No description provided for @errorRequestAccess.
  ///
  /// In en, this message translates to:
  /// **'Request access'**
  String get errorRequestAccess;

  /// No description provided for @errorContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get errorContactSupport;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// Privacy policy content with app name placeholder
  ///
  /// In en, this message translates to:
  /// **'This Privacy Policy explains how Bars Opus, Ltd. (\"we\", \"us\", \"our\") collects, uses, and protects your information when you use {appName}.\n\nWe collect information you provide directly, such as when you create an account, complete your profile, or contact support. We automatically collect certain information about your device and how you use {appName}. We use cookies and similar tracking technologies to track activity and hold certain information.\n\nWe use the information we collect to provide, maintain, and improve {appName}. We may share your information with third-party service providers who perform services on our behalf. We may disclose your information if required by law or to protect our rights and safety.\n\nYou have the right to access, correct, or delete your personal information. We implement appropriate technical and organizational measures to protect your information. We may update this Privacy Policy from time to time. We will notify you of any changes.'**
  String privacyPolicyContent(String appName);

  /// Privacy policy footer with app name and current date
  ///
  /// In en, this message translates to:
  /// **'{appName} Privacy Policy - Last updated: {currentDate}'**
  String privacyPolicyFooter(String appName, DateTime currentDate);

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsTitle;

  /// Settings legal list: the child safety standards page on the Attune website.
  ///
  /// In en, this message translates to:
  /// **'Child Safety Standards'**
  String get childSafetyTitle;

  /// Terms of service content with app name and support email
  ///
  /// In en, this message translates to:
  /// **'These Terms of Service (\"Terms\") govern your access to and use of {appName}. By accessing or using {appName}, you agree to be bound by these Terms.\n\nYou must be at least 13 years old to use {appName}. You are responsible for safeguarding your account credentials and for all activities under your account. You may not use {appName} for any illegal or unauthorized purpose.\n\nWe reserve the right to modify, suspend, or discontinue {appName} at any time. All content included in {appName} is the property of Bars Opus, Ltd. or its licensors.\n\nWe may terminate or suspend your access to {appName} immediately if you violate these Terms. These Terms shall be governed by and construed in accordance with the laws of England and Wales.\n\nFor any questions about these Terms, please contact us at {supportEmail}.'**
  String termsContent(String appName, String supportEmail);

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your shop activities efficiently'**
  String get dashboardSubtitle;

  /// No description provided for @dashboardSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardSectionTitle;

  /// No description provided for @dashboardSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Overview of your shop\'s performance and key metrics'**
  String get dashboardSectionSubtitle;

  /// No description provided for @dashboardPayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Payout'**
  String get dashboardPayoutTitle;

  /// No description provided for @dashboardPayoutContent.
  ///
  /// In en, this message translates to:
  /// **'Shop owners can request weekly payouts. Navigate to the Earnings section, review your balance, and submit a payout request. Funds typically process within 3-5 business days.'**
  String get dashboardPayoutContent;

  /// No description provided for @dashboardAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics Dashboard'**
  String get dashboardAnalyticsTitle;

  /// No description provided for @dashboardAnalyticsContent.
  ///
  /// In en, this message translates to:
  /// **'Track your shop\'s performance with real-time analytics. Monitor sales trends, customer engagement, and inventory levels through interactive charts and reports.'**
  String get dashboardAnalyticsContent;

  /// No description provided for @dashboardScreenshotTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard Overview'**
  String get dashboardScreenshotTitle;

  /// No description provided for @dashboardScreenshotContent.
  ///
  /// In en, this message translates to:
  /// **'The main dashboard provides a comprehensive view of your shop\'s key metrics, recent activities, and quick access to essential features.'**
  String get dashboardScreenshotContent;

  /// No description provided for @categoryFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get categoryFeatures;

  /// No description provided for @categoryDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get categoryDashboard;

  /// No description provided for @faqDashboard1Question.
  ///
  /// In en, this message translates to:
  /// **'When can I request a payout?'**
  String get faqDashboard1Question;

  /// No description provided for @faqDashboard1Answer.
  ///
  /// In en, this message translates to:
  /// **'You can request your payout once a week, every Saturday. The weekly cutoff is Friday at 11:59 PM. Payouts are processed within 3-5 business days.'**
  String get faqDashboard1Answer;

  /// No description provided for @faqDashboard2Question.
  ///
  /// In en, this message translates to:
  /// **'Where do I request my payout?'**
  String get faqDashboard2Question;

  /// No description provided for @faqDashboard2Answer.
  ///
  /// In en, this message translates to:
  /// **'Navigate to your dashboard and click on the \'Earnings\' section. From there, you\'ll see your current balance and a \'Request Payout\' button. Follow the prompts to complete your request.'**
  String get faqDashboard2Answer;

  /// No description provided for @profileScreenCantChatWithYourself.
  ///
  /// In en, this message translates to:
  /// **'You can\'t chat with yourself'**
  String get profileScreenCantChatWithYourself;

  /// No description provided for @profileScreenStartingConversation.
  ///
  /// In en, this message translates to:
  /// **'Starting conversation...'**
  String get profileScreenStartingConversation;

  /// No description provided for @profileScreenNoActiveSession.
  ///
  /// In en, this message translates to:
  /// **'No active session — please log in again.'**
  String get profileScreenNoActiveSession;

  /// No description provided for @profileScreenSignInToChatMessage.
  ///
  /// In en, this message translates to:
  /// **'You have to sign in to send a message'**
  String get profileScreenSignInToChatMessage;

  /// No description provided for @profileScreenFollowFeatureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Follow feature coming soon'**
  String get profileScreenFollowFeatureComingSoon;

  /// No description provided for @profileScreenEnterBioPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter a bio so people can know you'**
  String get profileScreenEnterBioPlaceholder;

  /// No description provided for @profileScreenNoBioYet.
  ///
  /// In en, this message translates to:
  /// **'No bio yet'**
  String get profileScreenNoBioYet;

  /// No description provided for @profileScreenErrorLoadingProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Unable to load profile. Check your internet and try again.'**
  String get profileScreenErrorLoadingProfileBody;

  /// No description provided for @profileScreenLoadingNotifications.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get profileScreenLoadingNotifications;

  /// No description provided for @profileHeaderBookingsStatLabel.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get profileHeaderBookingsStatLabel;

  /// No description provided for @profileHeaderOrdersStatLabel.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get profileHeaderOrdersStatLabel;

  /// No description provided for @profileHeaderEditProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileHeaderEditProfileButton;

  /// No description provided for @profileHeaderMessageButton.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get profileHeaderMessageButton;

  /// No description provided for @editableProfileAvatarTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get editableProfileAvatarTakePhoto;

  /// No description provided for @editableProfileAvatarChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get editableProfileAvatarChooseGallery;

  /// No description provided for @editProfileScreenAccountTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get editProfileScreenAccountTypeLabel;

  /// No description provided for @editProfileScreenAccountTypeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select how you want to use this app. This determines what features are available to you.'**
  String get editProfileScreenAccountTypeSubtitle;

  /// No description provided for @editProfileScreenUpdatingAccountType.
  ///
  /// In en, this message translates to:
  /// **'Updating account type...'**
  String get editProfileScreenUpdatingAccountType;

  /// No description provided for @editProfileScreenPleaseLogIn.
  ///
  /// In en, this message translates to:
  /// **'Please log in'**
  String get editProfileScreenPleaseLogIn;

  /// No description provided for @editProfileScreenNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get editProfileScreenNameLabel;

  /// No description provided for @editProfileScreenNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get editProfileScreenNameHint;

  /// No description provided for @editProfileScreenUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get editProfileScreenUsernameLabel;

  /// No description provided for @editProfileScreenUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter username'**
  String get editProfileScreenUsernameHint;

  /// No description provided for @editProfileScreenBioLabel.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get editProfileScreenBioLabel;

  /// No description provided for @editProfileScreenBioHint.
  ///
  /// In en, this message translates to:
  /// **'Tell something about yourself'**
  String get editProfileScreenBioHint;

  /// No description provided for @editProfileScreenEditWorkProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit work profile'**
  String get editProfileScreenEditWorkProfileTitle;

  /// No description provided for @profileTabsAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get profileTabsAppointments;

  /// No description provided for @profileTabsBuys.
  ///
  /// In en, this message translates to:
  /// **'Buys'**
  String get profileTabsBuys;

  /// No description provided for @profileTabsSaves.
  ///
  /// In en, this message translates to:
  /// **'Saves'**
  String get profileTabsSaves;

  /// No description provided for @searchScreenSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search shops, professionals, products...'**
  String get searchScreenSearchHint;

  /// No description provided for @searchScreenNoResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get searchScreenNoResultsFound;

  /// Empty state message for search with category placeholder
  ///
  /// In en, this message translates to:
  /// **'No {category} found'**
  String searchScreenNoResultsCategory(String category);

  /// Search query display in empty state
  ///
  /// In en, this message translates to:
  /// **'Searched for: \"{query}\"'**
  String searchScreenSearchedFor(String query);

  /// No description provided for @searchScreenSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get searchScreenSomethingWentWrong;

  /// No description provided for @searchAppBarSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchAppBarSearchHint;

  /// No description provided for @searchSuggestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Search for shops, professionals for home service, or hair products to buy'**
  String get searchSuggestionsHint;

  /// No description provided for @searchSuggestionsRecentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent Searches'**
  String get searchSuggestionsRecentSearches;

  /// No description provided for @searchSuggestionsClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get searchSuggestionsClearAll;

  /// No description provided for @searchEmptyStateNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get searchEmptyStateNoResults;

  /// Empty state message when no search results found
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find anything for \"{query}\"'**
  String searchEmptyStateCouldNotFind(String query);

  /// No description provided for @searchEmptyStateTryThese.
  ///
  /// In en, this message translates to:
  /// **'Try these instead:'**
  String get searchEmptyStateTryThese;

  /// No description provided for @searchResultsShopsHeader.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get searchResultsShopsHeader;

  /// No description provided for @searchResultsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get searchResultsSeeAll;

  /// Category results screen title
  ///
  /// In en, this message translates to:
  /// **'{category} Results'**
  String searchResultsTitle(String category);

  /// Subtitle showing search query in results screen
  ///
  /// In en, this message translates to:
  /// **'Searching for \"{query}\"'**
  String searchResultsSearchingFor(String query);

  /// No description provided for @searchResultsTryDifferent.
  ///
  /// In en, this message translates to:
  /// **'Try different keywords or remove filters'**
  String get searchResultsTryDifferent;

  /// No description provided for @searchResultsSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get searchResultsSomethingWentWrong;

  /// Title for nearby shops section showing distance radius
  ///
  /// In en, this message translates to:
  /// **'Near You\nwithin {km}km'**
  String nearYouShopsTitle(int km);

  /// Description of nearby shops feature
  ///
  /// In en, this message translates to:
  /// **'Shops located within {km} km of your current location, shown from closest to farthest. Simply set your location once, and we\'ll show you what\'s nearby—whether you\'re at home, work, or exploring a new neighborhood. Handy for last‑minute bookings or when you prefer to walk.'**
  String nearYouShopsBody(int km);

  /// No description provided for @nearYouShopsEmptyNoFilter.
  ///
  /// In en, this message translates to:
  /// **'No shops found nearby'**
  String get nearYouShopsEmptyNoFilter;

  /// Empty state message when no shops found for selected luxury level
  ///
  /// In en, this message translates to:
  /// **'No {luxury} shops found nearby'**
  String nearYouShopsEmptyWithFilter(String luxury);

  /// Empty state subtitle with location placeholder
  ///
  /// In en, this message translates to:
  /// **'Shops in {location} would be shown here once they become available'**
  String nearYouShopsEmptySubtitle(String location);

  /// No description provided for @premiumShopsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium Shops'**
  String get premiumShopsScreenTitle;

  /// No description provided for @premiumShopsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No premium shops found'**
  String get premiumShopsEmpty;

  /// No description provided for @premiumShopsHorizontalTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium shops\nfor premium looks'**
  String get premiumShopsHorizontalTitle;

  /// No description provided for @premiumShopsHorizontalBody.
  ///
  /// In en, this message translates to:
  /// **'Handpicked high‑end salons and spas offering luxury experiences. These shops are classified as Luxury or Ultra‑Luxury based on their services, pricing, and customer reviews. Perfect when you\'re looking for that extra touch of elegance.'**
  String get premiumShopsHorizontalBody;

  /// No description provided for @premiumShopsHorizontalEmptyNoFilter.
  ///
  /// In en, this message translates to:
  /// **'No premium shops available'**
  String get premiumShopsHorizontalEmptyNoFilter;

  /// Empty state for premium shops with luxury level filter
  ///
  /// In en, this message translates to:
  /// **'No {luxury} premium shops available'**
  String premiumShopsHorizontalEmptyWithFilter(String luxury);

  /// No description provided for @premiumShopsHorizontalEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shops would be shown here once they become available'**
  String get premiumShopsHorizontalEmptySubtitle;

  /// No description provided for @topRatedShopsHorizontalTitle.
  ///
  /// In en, this message translates to:
  /// **'Top Rated'**
  String get topRatedShopsHorizontalTitle;

  /// Top rated shops title with location
  ///
  /// In en, this message translates to:
  /// **'Top Rated \nin {location}'**
  String topRatedShopsHorizontalTitleWithLocation(String location);

  /// No description provided for @topRatedShopsHorizontalBody.
  ///
  /// In en, this message translates to:
  /// **'Shops with the highest customer ratings (4.5+ stars) and a solid number of reviews. These are the favorites among our community—consistently praised for quality, service, and professionalism. A great place to start if you want reliable, crowd‑approved options.'**
  String get topRatedShopsHorizontalBody;

  /// No description provided for @topRatedShopsHorizontalEmptyNoFilter.
  ///
  /// In en, this message translates to:
  /// **'No top rated shops available'**
  String get topRatedShopsHorizontalEmptyNoFilter;

  /// Empty state for top rated shops with luxury level filter
  ///
  /// In en, this message translates to:
  /// **'No {luxury} premium shops available'**
  String topRatedShopsHorizontalEmptyWithFilter(String luxury);

  /// No description provided for @topRatedShopsHorizontalEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shops would be shown here once they become available'**
  String get topRatedShopsHorizontalEmptySubtitle;

  /// No description provided for @topRatedShopsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Top Rated Shops'**
  String get topRatedShopsScreenTitle;

  /// No description provided for @topRatedShopsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No top rated shops found'**
  String get topRatedShopsEmpty;

  /// No description provided for @nearYouFreelancersScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Freelancers near you'**
  String get nearYouFreelancersScreenTitle;

  /// No description provided for @nearYouFreelancersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No freelancers found nearby'**
  String get nearYouFreelancersEmpty;

  /// No description provided for @nearYouFreelancersEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try expanding your search area or change location'**
  String get nearYouFreelancersEmptySubtitle;

  /// No description provided for @topRatedFreelancersScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Top rated freelancers'**
  String get topRatedFreelancersScreenTitle;

  /// No description provided for @topRatedFreelancersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No top rated freelancers found'**
  String get topRatedFreelancersEmpty;

  /// No description provided for @topRatedFreelancersEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search area'**
  String get topRatedFreelancersEmptySubtitle;

  /// Top rated freelancers title with location
  ///
  /// In en, this message translates to:
  /// **'Top Rated \nin {location}'**
  String topRatedFreelancersHorizontalTitle(String location);

  /// No description provided for @topRatedFreelancersHorizontalBody.
  ///
  /// In en, this message translates to:
  /// **'Handpicked high‑end professionals offering luxury experiences. These freelancers are classified as top rated based on their work quality, pricing, and customer reviews. Perfect when you\'re looking for that extra touch of excellence.'**
  String get topRatedFreelancersHorizontalBody;

  /// Freelancers near you title with location
  ///
  /// In en, this message translates to:
  /// **'Freelancers Near You in {location}'**
  String nearYouFreelancersHorizontalTitle(String location);

  /// No description provided for @nearYouFreelancersHorizontalBody.
  ///
  /// In en, this message translates to:
  /// **'Skilled professionals located near you. These freelancers are available for quick bookings and offer convenient, local service. Perfect when you\'re looking for reliability and proximity.'**
  String get nearYouFreelancersHorizontalBody;

  /// No description provided for @nearYouFreelancersHorizontalEmpty.
  ///
  /// In en, this message translates to:
  /// **'No top rated freelancers available'**
  String get nearYouFreelancersHorizontalEmpty;

  /// No description provided for @nearYouFreelancersHorizontalEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Freelancers would be shown here once they become available'**
  String get nearYouFreelancersHorizontalEmptySubtitle;

  /// No description provided for @shopNoLocationSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your location to discover'**
  String get shopNoLocationSetTitle;

  /// No description provided for @shopNoLocationSetContent.
  ///
  /// In en, this message translates to:
  /// **'Set your location to discover premium and top rated shops near you.'**
  String get shopNoLocationSetContent;

  /// No description provided for @providerTypeShops.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get providerTypeShops;

  /// No description provided for @providerTypeFreelancers.
  ///
  /// In en, this message translates to:
  /// **'Freelancers'**
  String get providerTypeFreelancers;

  /// No description provided for @providerTypeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get providerTypeBuy;

  /// No description provided for @luxuryLevelChipsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get luxuryLevelChipsAll;

  /// No description provided for @searchRadiusSliderTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore radius'**
  String get searchRadiusSliderTitle;

  /// Subtitle showing current search radius
  ///
  /// In en, this message translates to:
  /// **'Showing results within {km}km of your location'**
  String searchRadiusSliderSubtitle(int km);

  /// Validation error for maximum password length
  ///
  /// In en, this message translates to:
  /// **'Password must be at most {max} characters'**
  String validationPasswordMaxLength(int max);

  /// No description provided for @validationPasswordRepeatingChars.
  ///
  /// In en, this message translates to:
  /// **'Password contains too many repeating characters'**
  String get validationPasswordRepeatingChars;

  /// No description provided for @validationPasswordSequential.
  ///
  /// In en, this message translates to:
  /// **'Password contains sequential characters'**
  String get validationPasswordSequential;

  /// Validation error for specific phone number digit requirement
  ///
  /// In en, this message translates to:
  /// **'Phone number must be {digits} digits'**
  String validationPhoneDigits(int digits);

  /// No description provided for @validationPhoneUK.
  ///
  /// In en, this message translates to:
  /// **'Invalid UK phone number'**
  String get validationPhoneUK;

  /// Validation error for URL scheme requirement
  ///
  /// In en, this message translates to:
  /// **'URL must start with {schemes}'**
  String validationUrlScheme(String schemes);

  /// No description provided for @validationUrlDomain.
  ///
  /// In en, this message translates to:
  /// **'Invalid domain name'**
  String get validationUrlDomain;

  /// No description provided for @validationUrlPublicAddress.
  ///
  /// In en, this message translates to:
  /// **'URL must point to a public address'**
  String get validationUrlPublicAddress;

  /// Validation error for maximum name length
  ///
  /// In en, this message translates to:
  /// **'{field} must be at most {max} characters'**
  String validationNameMaxLength(String field, int max);

  /// Validation error for consecutive special characters in name
  ///
  /// In en, this message translates to:
  /// **'{field} cannot contain consecutive hyphens or spaces'**
  String validationNameConsecutiveChars(String field);

  /// No description provided for @validationCreditCardFormat.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid credit card number'**
  String get validationCreditCardFormat;

  /// No description provided for @validationCreditCardInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid credit card number'**
  String get validationCreditCardInvalid;

  /// No description provided for @validationDatePastNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Date cannot be in the past'**
  String get validationDatePastNotAllowed;

  /// No description provided for @validationPostalCodeZip.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid ZIP code (e.g., 12345 or 12345-6789)'**
  String get validationPostalCodeZip;

  /// No description provided for @validationPostalCodeCanadian.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid Canadian postal code (e.g., A1A 1A1)'**
  String get validationPostalCodeCanadian;

  /// No description provided for @validationPostalCodeGeneric.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid postal code'**
  String get validationPostalCodeGeneric;

  /// No description provided for @validationSSNFormat.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid SSN (e.g., 123-45-6789)'**
  String get validationSSNFormat;

  /// No description provided for @validationSSNInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid SSN'**
  String get validationSSNInvalid;

  /// No description provided for @validationEmailTooLong.
  ///
  /// In en, this message translates to:
  /// **'Email is too long (max 254 characters)'**
  String get validationEmailTooLong;

  /// No description provided for @validationEmailLocalPartTooLong.
  ///
  /// In en, this message translates to:
  /// **'Local part of email is too long'**
  String get validationEmailLocalPartTooLong;

  /// No description provided for @categoriesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoriesAll;

  /// No description provided for @categoriesSalon.
  ///
  /// In en, this message translates to:
  /// **'Salons'**
  String get categoriesSalon;

  /// No description provided for @categoriesBarbershop.
  ///
  /// In en, this message translates to:
  /// **'Barbershops'**
  String get categoriesBarbershop;

  /// No description provided for @categoriesSpa.
  ///
  /// In en, this message translates to:
  /// **'Spas'**
  String get categoriesSpa;

  /// No description provided for @categoriesNailSalon.
  ///
  /// In en, this message translates to:
  /// **'Nail Salons'**
  String get categoriesNailSalon;

  /// No description provided for @categoriesLashStudio.
  ///
  /// In en, this message translates to:
  /// **'Lash Studios'**
  String get categoriesLashStudio;

  /// No description provided for @categoriesWaxing.
  ///
  /// In en, this message translates to:
  /// **'Waxing'**
  String get categoriesWaxing;

  /// No description provided for @categoriesMassage.
  ///
  /// In en, this message translates to:
  /// **'Massage'**
  String get categoriesMassage;

  /// No description provided for @categoriesMakeup.
  ///
  /// In en, this message translates to:
  /// **'Makeup'**
  String get categoriesMakeup;

  /// No description provided for @categoriesSkincare.
  ///
  /// In en, this message translates to:
  /// **'Skincare'**
  String get categoriesSkincare;

  /// No description provided for @luxuryLevelModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get luxuryLevelModerate;

  /// No description provided for @luxuryLevelLuxury.
  ///
  /// In en, this message translates to:
  /// **'Luxury'**
  String get luxuryLevelLuxury;

  /// No description provided for @luxuryLevelUltraLuxury.
  ///
  /// In en, this message translates to:
  /// **'Ultra Luxury'**
  String get luxuryLevelUltraLuxury;

  /// No description provided for @flow_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get flow_continue;

  /// No description provided for @flow_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get flow_close;

  /// Screen reader label for the sign-up progress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String flow_progressSemantics(int step, int total);

  /// No description provided for @flow_back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get flow_back;

  /// No description provided for @flow_listTwo.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String flow_listTwo(String first, String second);

  /// No description provided for @flow_countryUk.
  ///
  /// In en, this message translates to:
  /// **'the UK'**
  String get flow_countryUk;

  /// No description provided for @flow_countryUs.
  ///
  /// In en, this message translates to:
  /// **'the US'**
  String get flow_countryUs;

  /// No description provided for @flow_welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Love, dating and you, in one calm place.'**
  String get flow_welcomeTitle;

  /// No description provided for @flow_pathRelationshipTitle.
  ///
  /// In en, this message translates to:
  /// **'With my partner'**
  String get flow_pathRelationshipTitle;

  /// No description provided for @flow_pathRelationshipLine.
  ///
  /// In en, this message translates to:
  /// **'A private space for the two of you.'**
  String get flow_pathRelationshipLine;

  /// No description provided for @flow_pathDatingTitle.
  ///
  /// In en, this message translates to:
  /// **'To meet someone'**
  String get flow_pathDatingTitle;

  /// No description provided for @flow_pathDatingLine.
  ///
  /// In en, this message translates to:
  /// **'A few introductions a day. Only when it\'s mutual.'**
  String get flow_pathDatingLine;

  /// No description provided for @flow_pathJustMeTitle.
  ///
  /// In en, this message translates to:
  /// **'Just for me'**
  String get flow_pathJustMeTitle;

  /// No description provided for @flow_pathJustMeLine.
  ///
  /// In en, this message translates to:
  /// **'A private journal, quizzes and Healing, single or not.'**
  String get flow_pathJustMeLine;

  /// No description provided for @flow_welcomeCardSemantics.
  ///
  /// In en, this message translates to:
  /// **'{title}. {line}'**
  String flow_welcomeCardSemantics(String title, String line);

  /// No description provided for @flow_welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get flow_welcomeGetStarted;

  /// No description provided for @flow_welcomeHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get flow_welcomeHaveAccount;

  /// No description provided for @flow_welcomeHaveInvite.
  ///
  /// In en, this message translates to:
  /// **'I have an invite'**
  String get flow_welcomeHaveInvite;

  /// No description provided for @flow_welcomeReadOpinions.
  ///
  /// In en, this message translates to:
  /// **'Read Opinions first'**
  String get flow_welcomeReadOpinions;

  /// No description provided for @flow_welcomeFooter.
  ///
  /// In en, this message translates to:
  /// **'Your phone number is required to sign in.\nAttune is for adults 18+.'**
  String get flow_welcomeFooter;

  /// No description provided for @flow_readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get flow_readMore;

  /// No description provided for @flow_welcomeChangeAnyTime.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get flow_welcomeChangeAnyTime;

  /// No description provided for @flow_linkTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get flow_linkTerms;

  /// No description provided for @flow_linkPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get flow_linkPrivacy;

  /// No description provided for @flow_previewRelationshipTitle.
  ///
  /// In en, this message translates to:
  /// **'With your partner'**
  String get flow_previewRelationshipTitle;

  /// No description provided for @flow_previewRelationshipLine1.
  ///
  /// In en, this message translates to:
  /// **'Chat, plans and memories only you two can see.'**
  String get flow_previewRelationshipLine1;

  /// No description provided for @flow_previewRelationshipLine2.
  ///
  /// In en, this message translates to:
  /// **'Your journal stays yours. Your partner never sees it.'**
  String get flow_previewRelationshipLine2;

  /// No description provided for @flow_previewRelationshipLine3.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner with a link or a code.'**
  String get flow_previewRelationshipLine3;

  /// No description provided for @flow_previewDatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting someone'**
  String get flow_previewDatingTitle;

  /// No description provided for @flow_previewDatingLine1.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 introductions a day, chosen for what you both want.'**
  String get flow_previewDatingLine1;

  /// No description provided for @flow_previewDatingLine2.
  ///
  /// In en, this message translates to:
  /// **'A match only when you both say yes.'**
  String get flow_previewDatingLine2;

  /// No description provided for @flow_previewDatingLine3.
  ///
  /// In en, this message translates to:
  /// **'A live video selfie checks your age before your first introduction.'**
  String get flow_previewDatingLine3;

  /// No description provided for @flow_previewDatingCountries.
  ///
  /// In en, this message translates to:
  /// **'Dating is open in {countries}. More countries later.'**
  String flow_previewDatingCountries(String countries);

  /// No description provided for @flow_previewJustMeTitle.
  ///
  /// In en, this message translates to:
  /// **'Just for you'**
  String get flow_previewJustMeTitle;

  /// No description provided for @flow_previewJustMeLine1.
  ///
  /// In en, this message translates to:
  /// **'A journal only you can read.'**
  String get flow_previewJustMeLine1;

  /// No description provided for @flow_previewJustMeLine2.
  ///
  /// In en, this message translates to:
  /// **'Short quizzes about how you connect.'**
  String get flow_previewJustMeLine2;

  /// No description provided for @flow_previewJustMeLine3.
  ///
  /// In en, this message translates to:
  /// **'Healing, after a breakup or a loss.'**
  String get flow_previewJustMeLine3;

  /// No description provided for @flow_previewJustMeLine4.
  ///
  /// In en, this message translates to:
  /// **'Single, partnered or in between.'**
  String get flow_previewJustMeLine4;

  /// No description provided for @flow_guestAgeTitle.
  ///
  /// In en, this message translates to:
  /// **'What year were you born?'**
  String get flow_guestAgeTitle;

  /// No description provided for @flow_guestAgeHint.
  ///
  /// In en, this message translates to:
  /// **'We ask everyone. It stays on this phone.'**
  String get flow_guestAgeHint;

  /// No description provided for @flow_guestAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get flow_guestAgeLabel;

  /// No description provided for @flow_guestAgeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Year you were born, 4 digits'**
  String get flow_guestAgeSemantics;

  /// No description provided for @flow_yearFourDigits.
  ///
  /// In en, this message translates to:
  /// **'Enter the year with 4 digits, like 1994.'**
  String get flow_yearFourDigits;

  /// No description provided for @flow_yearFuture.
  ///
  /// In en, this message translates to:
  /// **'That year is in the future.'**
  String get flow_yearFuture;

  /// No description provided for @flow_yearCheck.
  ///
  /// In en, this message translates to:
  /// **'Check the year.'**
  String get flow_yearCheck;

  /// No description provided for @flow_ageStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Attune is for adults'**
  String get flow_ageStopTitle;

  /// No description provided for @flow_ageStopBody.
  ///
  /// In en, this message translates to:
  /// **'You need to be 18 or older to use Attune. We haven\'t saved anything you entered.'**
  String get flow_ageStopBody;

  /// No description provided for @flow_ageStopServerLead.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t create your account.'**
  String get flow_ageStopServerLead;

  /// No description provided for @flow_ageStopYouthLink.
  ///
  /// In en, this message translates to:
  /// **'Support for young people'**
  String get flow_ageStopYouthLink;

  /// X1: under Support for young people, on its card.
  ///
  /// In en, this message translates to:
  /// **'Find someone to talk to.'**
  String get flow_ageStopYouthLine;

  /// No description provided for @flow_inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been invited to Attune'**
  String get flow_inviteTitle;

  /// No description provided for @flow_inviteBody.
  ///
  /// In en, this message translates to:
  /// **'Someone invited you to a private space on Attune. Create your account to see who it is and to join.'**
  String get flow_inviteBody;

  /// No description provided for @flow_inviteCreate.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get flow_inviteCreate;

  /// No description provided for @flow_inviteCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your invite code'**
  String get flow_inviteCodeTitle;

  /// No description provided for @flow_inviteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get flow_inviteCodeLabel;

  /// No description provided for @flow_inviteCodeError.
  ///
  /// In en, this message translates to:
  /// **'Codes have 6 letters and numbers. Check it with the person who sent it.'**
  String get flow_inviteCodeError;

  /// No description provided for @flow_tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get flow_tryAgain;

  /// No description provided for @flow_nameTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to be called?'**
  String get flow_nameTitle;

  /// No description provided for @flow_nameHint.
  ///
  /// In en, this message translates to:
  /// **'It\'s how your partner, or someone you meet here, will see you.'**
  String get flow_nameHint;

  /// A1 title when Welcome's path is With my partner (owner 2026-11-28).
  ///
  /// In en, this message translates to:
  /// **'Glad you\'ll use Attune with your partner.'**
  String get flow_nameTitleRelationship;

  /// A1 title when Welcome's path is To meet someone.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get you ready to meet someone.'**
  String get flow_nameTitleDating;

  /// A1 title when Welcome's path is Just for me.
  ///
  /// In en, this message translates to:
  /// **'A journey just for you.'**
  String get flow_nameTitleJustMe;

  /// A1 subtitle on With my partner: the name question, then who sees it (owner 2026-11-28).
  ///
  /// In en, this message translates to:
  /// **'What would you like to be called?\nIt\'s how your partner will see you.'**
  String get flow_nameHintRelationship;

  /// A1 subtitle on To meet someone.
  ///
  /// In en, this message translates to:
  /// **'What would you like to be called?\nIt\'s how the people you meet here will see you.'**
  String get flow_nameHintDating;

  /// A1 subtitle on Just for me.
  ///
  /// In en, this message translates to:
  /// **'What would you like to be called?\nFor now it\'s just for you. If you meet someone or add your partner later, it\'s how they\'ll see you.'**
  String get flow_nameHintJustMe;

  /// No description provided for @flow_nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get flow_nameLabel;

  /// No description provided for @flow_nameNeedsLetter.
  ///
  /// In en, this message translates to:
  /// **'Add a name with at least one letter.'**
  String get flow_nameNeedsLetter;

  /// No description provided for @flow_nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use 40 characters or fewer.'**
  String get flow_nameTooLong;

  /// No description provided for @flow_dobTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your date of birth?'**
  String get flow_dobTitle;

  /// A2 title once a date is in: the name, then the age as flow_dobAgeShort gives it ("Harold, 30 yrs").
  ///
  /// In en, this message translates to:
  /// **'{name}, {age}'**
  String flow_dobTitleAge(String name, String age);

  /// A2's title once A1's name is known; the name arrives first, in green (owner 2026-11-28).
  ///
  /// In en, this message translates to:
  /// **'{name}, what\'s your date of birth?'**
  String flow_dobTitleNamed(String name);

  /// No description provided for @flow_dobHint.
  ///
  /// In en, this message translates to:
  /// **'We only ever show your age, never your birthday.'**
  String get flow_dobHint;

  /// A2 hint on With my partner (owner 2026-11-28).
  ///
  /// In en, this message translates to:
  /// **'It helps make your time together with your partner personal. Attune is for adults 18+.'**
  String get flow_dobHintRelationship;

  /// A2 hint on To meet someone.
  ///
  /// In en, this message translates to:
  /// **'We use your age to introduce you to people in the age range you\'re after, and only ever show your age. Attune is for adults 18+, and a false date breaks our terms.'**
  String get flow_dobHintDating;

  /// A2 hint on Just for me.
  ///
  /// In en, this message translates to:
  /// **'Attune is for adults 18+. Adding your date of birth confirms you\'re 18 or over, and a false date breaks our terms. We only ever show your age.'**
  String get flow_dobHintJustMe;

  /// No description provided for @flow_dobExample.
  ///
  /// In en, this message translates to:
  /// **'For example, {example}'**
  String flow_dobExample(String example);

  /// A2 day field hint: two digits.
  ///
  /// In en, this message translates to:
  /// **'DD'**
  String get flow_dobDayHint;

  /// A2 month field hint.
  ///
  /// In en, this message translates to:
  /// **'MM'**
  String get flow_dobMonthHint;

  /// A2 year field hint.
  ///
  /// In en, this message translates to:
  /// **'YYYY'**
  String get flow_dobYearHint;

  /// No description provided for @flow_dobDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get flow_dobDay;

  /// No description provided for @flow_dobMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get flow_dobMonth;

  /// No description provided for @flow_dobYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get flow_dobYear;

  /// No description provided for @flow_dobDaySemantics.
  ///
  /// In en, this message translates to:
  /// **'Day of birth'**
  String get flow_dobDaySemantics;

  /// No description provided for @flow_dobMonthSemantics.
  ///
  /// In en, this message translates to:
  /// **'Month of birth'**
  String get flow_dobMonthSemantics;

  /// No description provided for @flow_dobYearSemantics.
  ///
  /// In en, this message translates to:
  /// **'Year of birth'**
  String get flow_dobYearSemantics;

  /// No description provided for @flow_dobDayRange.
  ///
  /// In en, this message translates to:
  /// **'Day must be between 1 and 31.'**
  String get flow_dobDayRange;

  /// No description provided for @flow_dobMonthRange.
  ///
  /// In en, this message translates to:
  /// **'Month must be between 1 and 12.'**
  String get flow_dobMonthRange;

  /// No description provided for @flow_dobYearDigits.
  ///
  /// In en, this message translates to:
  /// **'Year must have 4 digits.'**
  String get flow_dobYearDigits;

  /// No description provided for @flow_dobNoSuchDate.
  ///
  /// In en, this message translates to:
  /// **'That date doesn\'t exist. Check the day and month.'**
  String get flow_dobNoSuchDate;

  /// No description provided for @flow_dobFuture.
  ///
  /// In en, this message translates to:
  /// **'That date is in the future.'**
  String get flow_dobFuture;

  /// No description provided for @flow_dobCheckYear.
  ///
  /// In en, this message translates to:
  /// **'Check the year.'**
  String get flow_dobCheckYear;

  /// A2 wheel field: the age, shown big above the chosen date (owner 2026-11-28).
  ///
  /// In en, this message translates to:
  /// **'{age, plural, =1{1 yr} other{{age} yrs}}'**
  String flow_dobAgeShort(int age);

  /// No description provided for @flow_dobAge.
  ///
  /// In en, this message translates to:
  /// **'that makes you {age}.'**
  String flow_dobAge(int age);

  /// No description provided for @flow_dobPickerLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get flow_dobPickerLabel;

  /// No description provided for @flow_dobPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose your date'**
  String get flow_dobPickerEmpty;

  /// No description provided for @flow_dobTypeInstead.
  ///
  /// In en, this message translates to:
  /// **'Type it instead'**
  String get flow_dobTypeInstead;

  /// No description provided for @flow_dobUseWheel.
  ///
  /// In en, this message translates to:
  /// **'Choose it on a wheel'**
  String get flow_dobUseWheel;

  /// A2b notifications screen title with no path (owner 2026-11-28).
  ///
  /// In en, this message translates to:
  /// **'Stay close to what matters.'**
  String get flow_notifyTitle;

  /// A2b title on With my partner.
  ///
  /// In en, this message translates to:
  /// **'Know when your partner reaches out.'**
  String get flow_notifyTitleRelationship;

  /// A2b title on To meet someone.
  ///
  /// In en, this message translates to:
  /// **'Don\'t miss someone new.'**
  String get flow_notifyTitleDating;

  /// A2b title on Just for me.
  ///
  /// In en, this message translates to:
  /// **'A gentle nudge, only when you want one.'**
  String get flow_notifyTitleJustMe;

  /// A2b hint under the title.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications so Attune can let you know. You can change this any time in Settings.'**
  String get flow_notifyHint;

  /// No description provided for @flow_notifyPartnerMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages from your partner'**
  String get flow_notifyPartnerMessages;

  /// No description provided for @flow_notifyPartnerMessagesLine.
  ///
  /// In en, this message translates to:
  /// **'So you can reply while it matters.'**
  String get flow_notifyPartnerMessagesLine;

  /// No description provided for @flow_notifyPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans and reminders'**
  String get flow_notifyPlans;

  /// No description provided for @flow_notifyPlansLine.
  ///
  /// In en, this message translates to:
  /// **'Dates, plans and the days you don\'t want to forget.'**
  String get flow_notifyPlansLine;

  /// No description provided for @flow_notifyMoments.
  ///
  /// In en, this message translates to:
  /// **'Check-ins and moments'**
  String get flow_notifyMoments;

  /// No description provided for @flow_notifyMomentsLine.
  ///
  /// In en, this message translates to:
  /// **'When your partner shares something with you.'**
  String get flow_notifyMomentsLine;

  /// No description provided for @flow_notifyIntroductions.
  ///
  /// In en, this message translates to:
  /// **'New introductions'**
  String get flow_notifyIntroductions;

  /// No description provided for @flow_notifyIntroductionsLine.
  ///
  /// In en, this message translates to:
  /// **'A few a day, when someone is introduced to you.'**
  String get flow_notifyIntroductionsLine;

  /// No description provided for @flow_notifyMutual.
  ///
  /// In en, this message translates to:
  /// **'When it\'s mutual'**
  String get flow_notifyMutual;

  /// No description provided for @flow_notifyMutualLine.
  ///
  /// In en, this message translates to:
  /// **'The moment you both say yes.'**
  String get flow_notifyMutualLine;

  /// No description provided for @flow_notifyMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get flow_notifyMessages;

  /// No description provided for @flow_notifyMessagesLine.
  ///
  /// In en, this message translates to:
  /// **'When someone you\'ve matched with writes.'**
  String get flow_notifyMessagesLine;

  /// No description provided for @flow_notifyReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders you set'**
  String get flow_notifyReminders;

  /// No description provided for @flow_notifyRemindersLine.
  ///
  /// In en, this message translates to:
  /// **'Only if you ask for one, like a journal reminder.'**
  String get flow_notifyRemindersLine;

  /// No description provided for @flow_notifyCheckIns.
  ///
  /// In en, this message translates to:
  /// **'Gentle check-ins'**
  String get flow_notifyCheckIns;

  /// No description provided for @flow_notifyCheckInsLine.
  ///
  /// In en, this message translates to:
  /// **'A quiet moment to see how you\'re doing.'**
  String get flow_notifyCheckInsLine;

  /// No description provided for @flow_notifyNotices.
  ///
  /// In en, this message translates to:
  /// **'Important notices'**
  String get flow_notifyNotices;

  /// No description provided for @flow_notifyNoticesLine.
  ///
  /// In en, this message translates to:
  /// **'About your account and your safety.'**
  String get flow_notifyNoticesLine;

  /// The welcome after a new account agrees to the terms (owner 2026-11-28).
  ///
  /// In en, this message translates to:
  /// **'Welcome to Attune.'**
  String get youreIn_title;

  /// The welcome with the person's name.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}.'**
  String youreIn_titleNamed(String name);

  /// No description provided for @youreIn_hintRelationship.
  ///
  /// In en, this message translates to:
  /// **'We\'d like to officially welcome you to Attune. We have all the tools you need to connect and build a stronger bond with your partner. Here\'s what\'s waiting for the two of you.'**
  String get youreIn_hintRelationship;

  /// No description provided for @youreIn_hintDating.
  ///
  /// In en, this message translates to:
  /// **'We\'d like to officially welcome you to Attune. We have all the tools you need to meet someone with care, at your own pace. Here\'s what\'s waiting for you.'**
  String get youreIn_hintDating;

  /// No description provided for @youreIn_hintJustMe.
  ///
  /// In en, this message translates to:
  /// **'We\'d like to officially welcome you to Attune. We have all the tools you need to understand yourself and grow, single or not. Here\'s what\'s waiting for you.'**
  String get youreIn_hintJustMe;

  /// No description provided for @youreIn_partnerChat.
  ///
  /// In en, this message translates to:
  /// **'Your private chat'**
  String get youreIn_partnerChat;

  /// No description provided for @youreIn_partnerChatLine.
  ///
  /// In en, this message translates to:
  /// **'A space just for the two of you.'**
  String get youreIn_partnerChatLine;

  /// No description provided for @youreIn_partnerTogether.
  ///
  /// In en, this message translates to:
  /// **'Together'**
  String get youreIn_partnerTogether;

  /// No description provided for @youreIn_partnerTogetherLine.
  ///
  /// In en, this message translates to:
  /// **'Plans, dates and the days that matter.'**
  String get youreIn_partnerTogetherLine;

  /// No description provided for @youreIn_partnerCheckIns.
  ///
  /// In en, this message translates to:
  /// **'Check-ins and games'**
  String get youreIn_partnerCheckIns;

  /// No description provided for @youreIn_partnerCheckInsLine.
  ///
  /// In en, this message translates to:
  /// **'Little ways to stay close.'**
  String get youreIn_partnerCheckInsLine;

  /// No description provided for @youreIn_datingIntros.
  ///
  /// In en, this message translates to:
  /// **'A few introductions a day'**
  String get youreIn_datingIntros;

  /// No description provided for @youreIn_datingIntrosLine.
  ///
  /// In en, this message translates to:
  /// **'Chosen with care, never an endless feed.'**
  String get youreIn_datingIntrosLine;

  /// No description provided for @youreIn_datingMutual.
  ///
  /// In en, this message translates to:
  /// **'Only when it\'s mutual'**
  String get youreIn_datingMutual;

  /// No description provided for @youreIn_datingMutualLine.
  ///
  /// In en, this message translates to:
  /// **'You chat only when you both say yes.'**
  String get youreIn_datingMutualLine;

  /// No description provided for @youreIn_datingSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety built in'**
  String get youreIn_datingSafety;

  /// No description provided for @youreIn_datingSafetyLine.
  ///
  /// In en, this message translates to:
  /// **'Verification, pause and quick exit, whenever you need them.'**
  String get youreIn_datingSafetyLine;

  /// No description provided for @youreIn_meJournal.
  ///
  /// In en, this message translates to:
  /// **'A private journal'**
  String get youreIn_meJournal;

  /// No description provided for @youreIn_meJournalLine.
  ///
  /// In en, this message translates to:
  /// **'Only you can read it.'**
  String get youreIn_meJournalLine;

  /// No description provided for @youreIn_meQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get youreIn_meQuizzes;

  /// No description provided for @youreIn_meQuizzesLine.
  ///
  /// In en, this message translates to:
  /// **'Learn how you love and connect.'**
  String get youreIn_meQuizzesLine;

  /// No description provided for @youreIn_meHealing.
  ///
  /// In en, this message translates to:
  /// **'Healing'**
  String get youreIn_meHealing;

  /// No description provided for @youreIn_meHealingLine.
  ///
  /// In en, this message translates to:
  /// **'Gentle support, at your own pace.'**
  String get youreIn_meHealingLine;

  /// No description provided for @youreIn_begin.
  ///
  /// In en, this message translates to:
  /// **'Let\'s begin'**
  String get youreIn_begin;

  /// No description provided for @youreIn_invite.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner'**
  String get youreIn_invite;

  /// Welcome screen: straight home instead of the invite (owner 2026-11-28).
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get youreIn_skip;

  /// Screen reader hint on each welcome tool tile (owner 2026-11-28).
  ///
  /// In en, this message translates to:
  /// **'Opens its guide'**
  String get youreIn_openGuide;

  /// No description provided for @flow_phoneTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your phone number?'**
  String get flow_phoneTitle;

  /// No description provided for @flow_phoneHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll text you a code to sign in. We never show your number to anyone.'**
  String get flow_phoneHint;

  /// No description provided for @flow_phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get flow_phoneLabel;

  /// A3: the label above the country field (owner 2026-11-28).
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get flow_phoneCountryLabel;

  /// No description provided for @flow_phoneCountrySemantics.
  ///
  /// In en, this message translates to:
  /// **'Country, {country}, {code}'**
  String flow_phoneCountrySemantics(String country, String code);

  /// No description provided for @flow_phoneChooseCountry.
  ///
  /// In en, this message translates to:
  /// **'Choose your country'**
  String get flow_phoneChooseCountry;

  /// No description provided for @flow_phoneSend.
  ///
  /// In en, this message translates to:
  /// **'Text me a code'**
  String get flow_phoneSend;

  /// No description provided for @flow_phoneTooShort.
  ///
  /// In en, this message translates to:
  /// **'Check the number. It looks too short.'**
  String get flow_phoneTooShort;

  /// No description provided for @flow_phoneTooLong.
  ///
  /// In en, this message translates to:
  /// **'Check the number. It looks too long.'**
  String get flow_phoneTooLong;

  /// No description provided for @flow_phoneWrongCountry.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a {country} number. Check the country.'**
  String flow_phoneWrongCountry(String country);

  /// No description provided for @flow_sending.
  ///
  /// In en, this message translates to:
  /// **'Sending your code…'**
  String get flow_sending;

  /// No description provided for @flow_sendFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send a code. Try again or try WhatsApp.'**
  String get flow_sendFailed;

  /// No description provided for @flow_sendFailedSms.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send a code. Try again.'**
  String get flow_sendFailedSms;

  /// No description provided for @flow_tooManyCodes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Too many codes. Try again in 1 minute.} other{Too many codes. Try again in {minutes} minutes.}}'**
  String flow_tooManyCodes(int minutes);

  /// No description provided for @flow_tooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again in a few minutes.'**
  String get flow_tooManyTries;

  /// No description provided for @flow_accountChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your account…'**
  String get flow_accountChecking;

  /// No description provided for @flow_accountCheckFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check your account'**
  String get flow_accountCheckFailedTitle;

  /// No description provided for @flow_accountCheckFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get flow_accountCheckFailedBody;

  /// No description provided for @flow_phoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Phone sign-in is unavailable right now. Please try again later.'**
  String get flow_phoneUnavailable;

  /// No description provided for @flow_codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get flow_codeTitle;

  /// No description provided for @flow_codeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {number}.'**
  String flow_codeSubtitle(String number);

  /// No description provided for @flow_codeChangeNumber.
  ///
  /// In en, this message translates to:
  /// **'Wrong number? Change it'**
  String get flow_codeChangeNumber;

  /// No description provided for @flow_codeResendIn.
  ///
  /// In en, this message translates to:
  /// **'Send a new code in {time}'**
  String flow_codeResendIn(String time);

  /// No description provided for @flow_codeResend.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get flow_codeResend;

  /// No description provided for @flow_codeNewest.
  ///
  /// In en, this message translates to:
  /// **'Use the newest code.'**
  String get flow_codeNewest;

  /// No description provided for @flow_codeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Verification code, 6 digits'**
  String get flow_codeSemantics;

  /// No description provided for @flow_codeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t work. Check it and try again.'**
  String get flow_codeWrong;

  /// No description provided for @flow_codeExpired.
  ///
  /// In en, this message translates to:
  /// **'That code has expired. Send a new one.'**
  String get flow_codeExpired;

  /// No description provided for @flow_codeAccepted.
  ///
  /// In en, this message translates to:
  /// **'Code accepted'**
  String get flow_codeAccepted;

  /// No description provided for @flow_codeCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check the code right now. Try again.'**
  String get flow_codeCheckFailed;

  /// No description provided for @flow_consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get flow_consentTitle;

  /// No description provided for @flow_consentUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ve updated our terms'**
  String get flow_consentUpdatedTitle;

  /// No description provided for @flow_consentAdults.
  ///
  /// In en, this message translates to:
  /// **'Attune is for adults. Everyone here is 18 or older.'**
  String get flow_consentAdults;

  /// No description provided for @flow_consentAi.
  ///
  /// In en, this message translates to:
  /// **'Some Attune features use AI to give you private suggestions. In a shared space they can read your chat with your partner, and only after you both agree. What it suggests to one of you is never shown to the other.'**
  String get flow_consentAi;

  /// No description provided for @flow_consentData.
  ///
  /// In en, this message translates to:
  /// **'You can download everything you\'ve added, and delete your account, any time.'**
  String get flow_consentData;

  /// No description provided for @flow_consentTermsLink.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get flow_consentTermsLink;

  /// No description provided for @flow_consentPrivacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get flow_consentPrivacyLink;

  /// No description provided for @flow_consentAiLink.
  ///
  /// In en, this message translates to:
  /// **'More about AI in Attune'**
  String get flow_consentAiLink;

  /// Terms screen: the line above the documents' links (owner 2026-11-28).
  ///
  /// In en, this message translates to:
  /// **'For transparency, these are worth reading before you continue.'**
  String get flow_consentReadFirst;

  /// Terms screen: opens the user guides sheet.
  ///
  /// In en, this message translates to:
  /// **'User guides'**
  String get flow_consentGuidesLink;

  /// No description provided for @flow_consentAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get flow_consentAgree;

  /// No description provided for @flow_consentNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get flow_consentNotNow;

  /// No description provided for @flow_signupPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone sign-in is unavailable right now.'**
  String get flow_signupPhoneRequired;

  /// No description provided for @flow_saveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save that. Try again.'**
  String get flow_saveFailed;

  /// No description provided for @flow_noAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find an Attune account for this number'**
  String get flow_noAccountTitle;

  /// No description provided for @flow_noAccountBody.
  ///
  /// In en, this message translates to:
  /// **'You can create one now.'**
  String get flow_noAccountBody;

  /// No description provided for @flow_noAccountCreate.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get flow_noAccountCreate;

  /// No description provided for @flow_noAccountOtherNumber.
  ///
  /// In en, this message translates to:
  /// **'Use a different number'**
  String get flow_noAccountOtherNumber;

  /// No description provided for @flow_welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}.'**
  String flow_welcomeBack(String name);

  /// No description provided for @flow_welcomeBackNoName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get flow_welcomeBackNoName;

  /// No description provided for @flow_joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Attune'**
  String get flow_joinTitle;

  /// No description provided for @flow_joinBody.
  ///
  /// In en, this message translates to:
  /// **'A private space for couples, a few introductions a day for singles, and a journal just for you.'**
  String get flow_joinBody;

  /// No description provided for @flow_phoneWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send by WhatsApp instead'**
  String get flow_phoneWhatsApp;

  /// No description provided for @flow_phoneReadOpinions.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get flow_phoneReadOpinions;

  /// No description provided for @flow_whatsAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Is WhatsApp on {number}?'**
  String flow_whatsAppTitle(String number);

  /// No description provided for @flow_whatsAppBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send the code to WhatsApp on this number. If WhatsApp is on a different number, we\'ll text you instead.'**
  String get flow_whatsAppBody;

  /// No description provided for @flow_whatsAppYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, send it to WhatsApp'**
  String get flow_whatsAppYes;

  /// No description provided for @flow_whatsAppNo.
  ///
  /// In en, this message translates to:
  /// **'No, text me'**
  String get flow_whatsAppNo;

  /// No description provided for @flow_codeTryWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Try WhatsApp'**
  String get flow_codeTryWhatsApp;

  /// No description provided for @flow_codeCallMe.
  ///
  /// In en, this message translates to:
  /// **'Call me with the code'**
  String get flow_codeCallMe;

  /// No description provided for @flow_codeCalling.
  ///
  /// In en, this message translates to:
  /// **'We\'re calling {number} now. The code is read out twice.'**
  String flow_codeCalling(String number);

  /// No description provided for @flow_tabMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get flow_tabMe;

  /// No description provided for @flow_tabSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get flow_tabSignIn;

  /// No description provided for @flow_pathTitle.
  ///
  /// In en, this message translates to:
  /// **'How would you like to use Attune?'**
  String get flow_pathTitle;

  /// No description provided for @flow_pathJustMeLineFull.
  ///
  /// In en, this message translates to:
  /// **'A private journal, quizzes and Healing, single or not.'**
  String get flow_pathJustMeLineFull;

  /// No description provided for @flow_pathNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Not open in {country} yet'**
  String flow_pathNotOpen(String country);

  /// No description provided for @flow_pathFooter.
  ///
  /// In en, this message translates to:
  /// **'You can change this any time. Your journal and quizzes are yours whichever you choose.'**
  String get flow_pathFooter;

  /// No description provided for @flow_pathAlreadyInvited.
  ///
  /// In en, this message translates to:
  /// **'My partner already invited me'**
  String get flow_pathAlreadyInvited;

  /// No description provided for @flow_pathGroupSemantics.
  ///
  /// In en, this message translates to:
  /// **'Choose one of three'**
  String get flow_pathGroupSemantics;

  /// No description provided for @flow_pathDatingOffline.
  ///
  /// In en, this message translates to:
  /// **'Dating needs a connection. Try again when you\'re online.'**
  String get flow_pathDatingOffline;

  /// No description provided for @flow_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get flow_cancel;

  /// No description provided for @flow_cancelInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel your invite?'**
  String get flow_cancelInviteTitle;

  /// No description provided for @flow_cancelInviteBody.
  ///
  /// In en, this message translates to:
  /// **'Your invite code will stop working. Your partner won\'t be told.'**
  String get flow_cancelInviteBody;

  /// No description provided for @flow_cancelInviteBodyNamed.
  ///
  /// In en, this message translates to:
  /// **'Your invite code will stop working. {name} won\'t be told.'**
  String flow_cancelInviteBodyNamed(String name);

  /// No description provided for @flow_cancelInviteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel invite and switch'**
  String get flow_cancelInviteConfirm;

  /// No description provided for @flow_cancelInviteKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep invite'**
  String get flow_cancelInviteKeep;

  /// No description provided for @flow_pauseDatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Inviting a partner pauses Dating'**
  String get flow_pauseDatingTitle;

  /// No description provided for @flow_pauseDatingBody.
  ///
  /// In en, this message translates to:
  /// **'Your introductions stop and your Dating profile is hidden. Nobody is told.'**
  String get flow_pauseDatingBody;

  /// No description provided for @flow_switchOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Try again when you\'re connected.'**
  String get flow_switchOffline;

  /// No description provided for @flow_dobAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your date of birth'**
  String get flow_dobAddTitle;

  /// No description provided for @flow_holdTitle.
  ///
  /// In en, this message translates to:
  /// **'We need to check your account'**
  String get flow_holdTitle;

  /// No description provided for @flow_holdBody.
  ///
  /// In en, this message translates to:
  /// **'You can\'t use Attune while we do this. If you think this is a mistake, contact support.'**
  String get flow_holdBody;

  /// No description provided for @flow_holdContact.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get flow_holdContact;

  /// No description provided for @flow_deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get flow_deleteMyAccount;

  /// No description provided for @flow_downloadMyData.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get flow_downloadMyData;

  /// No description provided for @flow_accountNotReady.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up your account first.'**
  String get flow_accountNotReady;

  /// No description provided for @flow_accountNotReadyAction.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up'**
  String get flow_accountNotReadyAction;

  /// No description provided for @flow_signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get flow_signOut;

  /// No description provided for @flow_updateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Attune to continue'**
  String get flow_updateTitle;

  /// No description provided for @flow_updateBody.
  ///
  /// In en, this message translates to:
  /// **'This version of Attune can\'t finish setting up your account. Update the app from your app store, then open it again.'**
  String get flow_updateBody;

  /// No description provided for @flow_checkOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check your account'**
  String get flow_checkOfflineTitle;

  /// No description provided for @flow_checkOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection, then try again.'**
  String get flow_checkOfflineBody;

  /// No description provided for @flow_invitePartnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner'**
  String get flow_invitePartnerTitle;

  /// No description provided for @flow_invitePartnerBody.
  ///
  /// In en, this message translates to:
  /// **'Send a link. When your partner joins, your private space opens.'**
  String get flow_invitePartnerBody;

  /// No description provided for @flow_invitePartnerCreate.
  ///
  /// In en, this message translates to:
  /// **'Create my invite'**
  String get flow_invitePartnerCreate;

  /// No description provided for @flow_invitePartnerLater.
  ///
  /// In en, this message translates to:
  /// **'Invite later'**
  String get flow_invitePartnerLater;

  /// No description provided for @flow_invitePartnerDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get flow_invitePartnerDone;

  /// No description provided for @flow_pathOpenSpace.
  ///
  /// In en, this message translates to:
  /// **'You\'re in a shared space. To use Attune another way, end it or pause it first.'**
  String get flow_pathOpenSpace;

  /// No description provided for @flow_inviteCodeRefused.
  ///
  /// In en, this message translates to:
  /// **'This code didn\'t work. It may have expired or been used. Ask for a new one.'**
  String get flow_inviteCodeRefused;

  /// No description provided for @flow_inviteCodeAlreadyIn.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in a shared space, so this invite can\'t be used.'**
  String get flow_inviteCodeAlreadyIn;

  /// No description provided for @flow_inviteCodeOffline.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check that code. Try again when you\'re online.'**
  String get flow_inviteCodeOffline;

  /// No description provided for @flow_ageStopAccountBody.
  ///
  /// In en, this message translates to:
  /// **'You need to be 18 or older to use Attune. Your account is on hold.'**
  String get flow_ageStopAccountBody;

  /// No description provided for @flow_spaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Your space'**
  String get flow_spaceTitle;

  /// No description provided for @flow_settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get flow_settingsTooltip;

  /// No description provided for @flow_spaceJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get flow_spaceJournal;

  /// No description provided for @flow_spaceJournalLine.
  ///
  /// In en, this message translates to:
  /// **'Notes only you can read'**
  String get flow_spaceJournalLine;

  /// No description provided for @flow_spaceQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get flow_spaceQuizzes;

  /// No description provided for @flow_spaceQuizzesLine.
  ///
  /// In en, this message translates to:
  /// **'Short, private, about you'**
  String get flow_spaceQuizzesLine;

  /// No description provided for @flow_spaceHealing.
  ///
  /// In en, this message translates to:
  /// **'Healing'**
  String get flow_spaceHealing;

  /// No description provided for @flow_spaceHealingLine.
  ///
  /// In en, this message translates to:
  /// **'After a breakup or a loss'**
  String get flow_spaceHealingLine;

  /// No description provided for @flow_firstStartHere.
  ///
  /// In en, this message translates to:
  /// **'Personal journal'**
  String get flow_firstStartHere;

  /// No description provided for @flow_firstWriteNote.
  ///
  /// In en, this message translates to:
  /// **'Write your first note'**
  String get flow_firstWriteNote;

  /// Me home, Personal journal card: the line under "Write your first note". Private journal, only the user sees it.
  ///
  /// In en, this message translates to:
  /// **'A private place to put your day and your thoughts into words.'**
  String get flow_firstWriteNoteLine;

  /// No description provided for @flow_firstQuiz.
  ///
  /// In en, this message translates to:
  /// **'Take a 3-minute look at how you connect'**
  String get flow_firstQuiz;

  /// Me home, Personal journal card: the line under the attachment quiz row. The quiz is private.
  ///
  /// In en, this message translates to:
  /// **'A short, private quiz on how you tend to love and lean on people.'**
  String get flow_firstQuizLine;

  /// No description provided for @flow_firstSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved, just for you.'**
  String get flow_firstSaved;

  /// No description provided for @flow_moreWays.
  ///
  /// In en, this message translates to:
  /// **'More ways to use Attune'**
  String get flow_moreWays;

  /// No description provided for @flow_moreInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite a partner'**
  String get flow_moreInvite;

  /// No description provided for @flow_justMeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Use Attune just for you?'**
  String get flow_justMeSheetTitle;

  /// No description provided for @flow_justMeSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Dating will be paused and hidden. Nobody is told. You can delete your Dating profile from Dating settings.'**
  String get flow_justMeSheetBody;

  /// No description provided for @flow_justMeSheetSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get flow_justMeSheetSwitch;

  /// No description provided for @flow_waitWriteNote.
  ///
  /// In en, this message translates to:
  /// **'Write a first note'**
  String get flow_waitWriteNote;

  /// No description provided for @flow_waitQuiz.
  ///
  /// In en, this message translates to:
  /// **'A quiz about you, for you'**
  String get flow_waitQuiz;

  /// No description provided for @flow_waitReceipts.
  ///
  /// In en, this message translates to:
  /// **'When your partner joins, read receipts start off. You can each turn them on later.'**
  String get flow_waitReceipts;

  /// No description provided for @flow_inviteMenu.
  ///
  /// In en, this message translates to:
  /// **'Invite options'**
  String get flow_inviteMenu;

  /// No description provided for @flow_cancelThisInvite.
  ///
  /// In en, this message translates to:
  /// **'Cancel this invite'**
  String get flow_cancelThisInvite;

  /// No description provided for @flow_cancelThisInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this invite?'**
  String get flow_cancelThisInviteTitle;

  /// No description provided for @flow_cancelThisInviteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel invite'**
  String get flow_cancelThisInviteConfirm;

  /// No description provided for @flow_waitReceiptsNamed.
  ///
  /// In en, this message translates to:
  /// **'When your partner joins, read receipts start off. You and {partnerFirstName} can each turn them on later.'**
  String flow_waitReceiptsNamed(String partnerFirstName);

  /// No description provided for @flow_slotDatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Dating'**
  String get flow_slotDatingTitle;

  /// Me home, Dating card heading before Dating is set up. Shown on two lines; keep the line break where it reads naturally.
  ///
  /// In en, this message translates to:
  /// **'Ready to\nmeet someone?'**
  String get flow_slotReadyToDate;

  /// Dating card, not started: how Dating works, followed by Read more (owner 2026-12-15).
  ///
  /// In en, this message translates to:
  /// **'Attune introduces you to up to 3 people a day, at a time you choose, and tells you why you two were introduced. There is no swiping and no browsing, and you can only talk when you both say yes.'**
  String get flow_slotDatingHow;

  /// No description provided for @flow_slotDatingBody.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 introductions a day. A match only when you both say yes.'**
  String get flow_slotDatingBody;

  /// No description provided for @flow_slotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up Dating'**
  String get flow_slotSetUp;

  /// No description provided for @flow_slotNotReady.
  ///
  /// In en, this message translates to:
  /// **'Not ready? Use Attune just for me'**
  String get flow_slotNotReady;

  /// No description provided for @flow_slotNotOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Dating isn\'t open in {country} yet'**
  String flow_slotNotOpenTitle(String country);

  /// No description provided for @flow_slotNotOpenBody.
  ///
  /// In en, this message translates to:
  /// **'Dating is open in {countries}. We\'re adding countries one at a time.'**
  String flow_slotNotOpenBody(String countries);

  /// No description provided for @flow_slotChangeCountry.
  ///
  /// In en, this message translates to:
  /// **'Not in {country}? Change'**
  String flow_slotChangeCountry(String country);

  /// No description provided for @flow_slotChooseCountry.
  ///
  /// In en, this message translates to:
  /// **'Choose your country'**
  String get flow_slotChooseCountry;

  /// No description provided for @flow_slotClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'Dating isn\'t open yet'**
  String get flow_slotClosedTitle;

  /// No description provided for @flow_slotClosedBody.
  ///
  /// In en, this message translates to:
  /// **'It opens one country at a time. Your journal, quizzes and Healing are here meanwhile.'**
  String get flow_slotClosedBody;

  /// No description provided for @flow_slotGentleWait.
  ///
  /// In en, this message translates to:
  /// **'Dating opens for you on {date}.'**
  String flow_slotGentleWait(String date);

  /// No description provided for @flow_slotGentleWaitWhy.
  ///
  /// In en, this message translates to:
  /// **'This pause is because your relationship ended here. It isn\'t a judgement about you.'**
  String get flow_slotGentleWaitWhy;

  /// No description provided for @flow_slotHealing.
  ///
  /// In en, this message translates to:
  /// **'Healing is here if you want it'**
  String get flow_slotHealing;

  /// No description provided for @flow_slotLocked.
  ///
  /// In en, this message translates to:
  /// **'Dating is locked'**
  String get flow_slotLocked;

  /// No description provided for @flow_slotLockedLine.
  ///
  /// In en, this message translates to:
  /// **'Enter your Safety PIN to show it'**
  String get flow_slotLockedLine;

  /// No description provided for @flow_lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Dating lock'**
  String get flow_lockTitle;

  /// No description provided for @flow_lockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for your Safety PIN before showing Dating.'**
  String get flow_lockSubtitle;

  /// No description provided for @flow_slotGentleWaitNoDate.
  ///
  /// In en, this message translates to:
  /// **'Dating opens for you after a pause.'**
  String get flow_slotGentleWaitNoDate;

  /// No description provided for @flow_pushTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get flow_pushTurnOn;

  /// No description provided for @flow_pushAskR2.
  ///
  /// In en, this message translates to:
  /// **'Get a heads-up when your partner joins'**
  String get flow_pushAskR2;

  /// No description provided for @flow_pushAskR2Named.
  ///
  /// In en, this message translates to:
  /// **'Get a heads-up when {name} joins'**
  String flow_pushAskR2Named(String name);

  /// No description provided for @flow_reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Remind me to write'**
  String get flow_reminderTitle;

  /// No description provided for @flow_reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get flow_reminderOff;

  /// No description provided for @flow_reminderWhen.
  ///
  /// In en, this message translates to:
  /// **'{days} at {time}'**
  String flow_reminderWhen(String days, String time);

  /// No description provided for @flow_weekdaysMon.
  ///
  /// In en, this message translates to:
  /// **'Mondays'**
  String get flow_weekdaysMon;

  /// No description provided for @flow_weekdaysTue.
  ///
  /// In en, this message translates to:
  /// **'Tuesdays'**
  String get flow_weekdaysTue;

  /// No description provided for @flow_weekdaysWed.
  ///
  /// In en, this message translates to:
  /// **'Wednesdays'**
  String get flow_weekdaysWed;

  /// No description provided for @flow_weekdaysThu.
  ///
  /// In en, this message translates to:
  /// **'Thursdays'**
  String get flow_weekdaysThu;

  /// No description provided for @flow_weekdaysFri.
  ///
  /// In en, this message translates to:
  /// **'Fridays'**
  String get flow_weekdaysFri;

  /// No description provided for @flow_weekdaysSat.
  ///
  /// In en, this message translates to:
  /// **'Saturdays'**
  String get flow_weekdaysSat;

  /// No description provided for @flow_weekdaysSun.
  ///
  /// In en, this message translates to:
  /// **'Sundays'**
  String get flow_weekdaysSun;

  /// No description provided for @flow_weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get flow_weekdayMon;

  /// No description provided for @flow_weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get flow_weekdayTue;

  /// No description provided for @flow_weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get flow_weekdayWed;

  /// No description provided for @flow_weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get flow_weekdayThu;

  /// No description provided for @flow_weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get flow_weekdayFri;

  /// No description provided for @flow_weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get flow_weekdaySat;

  /// No description provided for @flow_weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get flow_weekdaySun;

  /// No description provided for @flow_reminderSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'When should we remind you?'**
  String get flow_reminderSheetTitle;

  /// No description provided for @flow_reminderSwitch.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get flow_reminderSwitch;

  /// No description provided for @flow_reminderDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get flow_reminderDays;

  /// No description provided for @flow_reminderEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get flow_reminderEveryDay;

  /// No description provided for @flow_reminderWeekdaysAll.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get flow_reminderWeekdaysAll;

  /// No description provided for @flow_reminderWeekends.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get flow_reminderWeekends;

  /// No description provided for @flow_reminderPickDay.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get flow_reminderPickDay;

  /// No description provided for @flow_reminderTimeHint.
  ///
  /// In en, this message translates to:
  /// **'{start} - {end}'**
  String flow_reminderTimeHint(String start, String end);

  /// No description provided for @flow_reminderDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get flow_reminderDay;

  /// No description provided for @flow_reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get flow_reminderTime;

  /// No description provided for @flow_reminderChangeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get flow_reminderChangeTime;

  /// No description provided for @flow_reminderTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get flow_reminderTurnOn;

  /// No description provided for @flow_reminderTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get flow_reminderTurnOff;

  /// No description provided for @flow_reminderNeedsPush.
  ///
  /// In en, this message translates to:
  /// **'Reminders need notifications.'**
  String get flow_reminderNeedsPush;

  /// No description provided for @flow_reminderTurnOnPush.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get flow_reminderTurnOnPush;

  /// No description provided for @flow_reminderReadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your reminder. Try again.'**
  String get flow_reminderReadFailed;

  /// No description provided for @flow_reminderQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Reminders can be set from {start} to {end}.'**
  String flow_reminderQuietHours(String start, String end);

  /// No description provided for @flow_howTitle.
  ///
  /// In en, this message translates to:
  /// **'How you use Attune'**
  String get flow_howTitle;

  /// No description provided for @flow_howSubtitle.
  ///
  /// In en, this message translates to:
  /// **'In a relationship, dating, or just for you'**
  String get flow_howSubtitle;

  /// No description provided for @flow_howFooter.
  ///
  /// In en, this message translates to:
  /// **'Your journal, quizzes and Healing stay yours whichever you choose. Nobody is told when you change this.'**
  String get flow_howFooter;

  /// No description provided for @flow_sharedOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re in a shared space with {name}'**
  String flow_sharedOpenTitle(String name);

  /// No description provided for @flow_yourPartner.
  ///
  /// In en, this message translates to:
  /// **'your partner'**
  String get flow_yourPartner;

  /// No description provided for @flow_sharedOpenBody.
  ///
  /// In en, this message translates to:
  /// **'To use Attune another way, end it first. Pausing keeps it, read-only, for up to 30 days.'**
  String get flow_sharedOpenBody;

  /// No description provided for @flow_sharedPause.
  ///
  /// In en, this message translates to:
  /// **'Pause our shared space'**
  String get flow_sharedPause;

  /// No description provided for @flow_sharedEnd.
  ///
  /// In en, this message translates to:
  /// **'End relationship'**
  String get flow_sharedEnd;

  /// No description provided for @flow_notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get flow_notNow;

  /// No description provided for @flow_joinAlreadyIn.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in a relationship on Attune. End it first to join a new one.'**
  String get flow_joinAlreadyIn;

  /// No description provided for @flow_joinNotPossible.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t link these accounts. If you think this is wrong, contact support.'**
  String get flow_joinNotPossible;

  /// No description provided for @flow_joinOwn.
  ///
  /// In en, this message translates to:
  /// **'This is your own invite. Send it to your partner instead.'**
  String get flow_joinOwn;

  /// No description provided for @flow_joinInvalid.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that invite. Check the code with the person who sent it.'**
  String get flow_joinInvalid;

  /// No description provided for @flow_joinTryLater.
  ///
  /// In en, this message translates to:
  /// **'You\'ve checked a lot of codes. Try again in a little while.'**
  String get flow_joinTryLater;

  /// No description provided for @flow_inviteErrorSignUp.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up your account first, then try again.'**
  String get flow_inviteErrorSignUp;

  /// No description provided for @flow_inviteErrorCap.
  ///
  /// In en, this message translates to:
  /// **'You already have 3 invites waiting. Cancel one before you send another.'**
  String get flow_inviteErrorCap;

  /// No description provided for @flow_inviteErrorAgeRequired.
  ///
  /// In en, this message translates to:
  /// **'Add your date of birth first, then send your invite.'**
  String get flow_inviteErrorAgeRequired;

  /// No description provided for @flow_inviteErrorTryAgain.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t make your invite. Try again.'**
  String get flow_inviteErrorTryAgain;

  /// No description provided for @flow_inviteMsgSimpleOpen.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, I\'d like us to try Attune together. It\'s a private space just for the two of us.'**
  String flow_inviteMsgSimpleOpen(String name);

  /// No description provided for @flow_inviteMsgSimpleOpenNoName.
  ///
  /// In en, this message translates to:
  /// **'Hi, I\'d like us to try Attune together. It\'s a private space just for the two of us.'**
  String get flow_inviteMsgSimpleOpenNoName;

  /// No description provided for @flow_inviteMsgSimpleGet.
  ///
  /// In en, this message translates to:
  /// **'Get the app: {link}'**
  String flow_inviteMsgSimpleGet(String link);

  /// No description provided for @flow_inviteMsgCasualOpen.
  ///
  /// In en, this message translates to:
  /// **'Hey {name}! I found an app for couples and thought of us. Private, just you and me.'**
  String flow_inviteMsgCasualOpen(String name);

  /// No description provided for @flow_inviteMsgCasualOpenNoName.
  ///
  /// In en, this message translates to:
  /// **'Hey! I found an app for couples and thought of us. Private, just you and me.'**
  String get flow_inviteMsgCasualOpenNoName;

  /// No description provided for @flow_inviteMsgCasualGet.
  ///
  /// In en, this message translates to:
  /// **'Get it here: {link}'**
  String flow_inviteMsgCasualGet(String link);

  /// No description provided for @flow_inviteMsgPidginOpen.
  ///
  /// In en, this message translates to:
  /// **'{name}, make we try Attune. Na private space for only you and me.'**
  String flow_inviteMsgPidginOpen(String name);

  /// No description provided for @flow_inviteMsgPidginOpenNoName.
  ///
  /// In en, this message translates to:
  /// **'Make we try Attune. Na private space for only you and me.'**
  String get flow_inviteMsgPidginOpenNoName;

  /// No description provided for @flow_inviteMsgPidginGet.
  ///
  /// In en, this message translates to:
  /// **'Download am: {link}'**
  String flow_inviteMsgPidginGet(String link);

  /// No description provided for @flow_inviteMsgTapAgain.
  ///
  /// In en, this message translates to:
  /// **'Installed it already? Tap the link again to join me.'**
  String get flow_inviteMsgTapAgain;

  /// No description provided for @flow_inviteMsgYourCode.
  ///
  /// In en, this message translates to:
  /// **'Your code: {code}'**
  String flow_inviteMsgYourCode(String code);

  /// No description provided for @flow_inviteMsgFoundMyself.
  ///
  /// In en, this message translates to:
  /// **'I found this myself. I just thought it\'d be nice.'**
  String get flow_inviteMsgFoundMyself;

  /// No description provided for @flow_inviteCodeServerError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Try again.'**
  String get flow_inviteCodeServerError;

  /// No description provided for @flow_invitePartnerBodyNamed.
  ///
  /// In en, this message translates to:
  /// **'Send a link. When {name} joins, your private space opens.'**
  String flow_invitePartnerBodyNamed(String name);

  /// No description provided for @flow_r1NameLabel.
  ///
  /// In en, this message translates to:
  /// **'Their first name (optional)'**
  String get flow_r1NameLabel;

  /// No description provided for @flow_r1NameHelper.
  ///
  /// In en, this message translates to:
  /// **'Used in your message and on this phone only.'**
  String get flow_r1NameHelper;

  /// No description provided for @flow_r1ToneTitle.
  ///
  /// In en, this message translates to:
  /// **'How should it sound?'**
  String get flow_r1ToneTitle;

  /// No description provided for @flow_r1ToneGroup.
  ///
  /// In en, this message translates to:
  /// **'Choose one of the message styles'**
  String get flow_r1ToneGroup;

  /// No description provided for @flow_r1ToneSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get flow_r1ToneSimple;

  /// No description provided for @flow_r1ToneCasual.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get flow_r1ToneCasual;

  /// No description provided for @flow_r1TonePidgin.
  ///
  /// In en, this message translates to:
  /// **'Pidgin'**
  String get flow_r1TonePidgin;

  /// No description provided for @flow_r1FoundMyselfToggle.
  ///
  /// In en, this message translates to:
  /// **'Add: \'I found this myself. I just thought it\'d be nice.\''**
  String get flow_r1FoundMyselfToggle;

  /// No description provided for @flow_r1PreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'What your partner will see'**
  String get flow_r1PreviewTitle;

  /// No description provided for @flow_r1PreviewTitleNamed.
  ///
  /// In en, this message translates to:
  /// **'What {name} will see'**
  String flow_r1PreviewTitleNamed(String name);

  /// No description provided for @flow_r1Making.
  ///
  /// In en, this message translates to:
  /// **'Making your invite'**
  String get flow_r1Making;

  /// No description provided for @flow_r1CodePending.
  ///
  /// In en, this message translates to:
  /// **'(your code)'**
  String get flow_r1CodePending;

  /// No description provided for @flow_r1SendWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get flow_r1SendWhatsApp;

  /// No description provided for @flow_r1ShareOther.
  ///
  /// In en, this message translates to:
  /// **'Share another way'**
  String get flow_r1ShareOther;

  /// No description provided for @flow_r1ShowQr.
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get flow_r1ShowQr;

  /// No description provided for @flow_r1CopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get flow_r1CopyCode;

  /// No description provided for @flow_r1CodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get flow_r1CodeCopied;

  /// No description provided for @flow_r1QrTitle.
  ///
  /// In en, this message translates to:
  /// **'Your invite code'**
  String get flow_r1QrTitle;

  /// No description provided for @flow_r1QrSemantics.
  ///
  /// In en, this message translates to:
  /// **'A QR code for your invite link'**
  String get flow_r1QrSemantics;

  /// No description provided for @flow_inviteCodeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Invite code {code}'**
  String flow_inviteCodeSemantics(String code);

  /// No description provided for @flow_ri3Title.
  ///
  /// In en, this message translates to:
  /// **'Join {name}?'**
  String flow_ri3Title(String name);

  /// No description provided for @flow_ri3TitleUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Join your partner?'**
  String get flow_ri3TitleUnnamed;

  /// No description provided for @flow_ri3Body.
  ///
  /// In en, this message translates to:
  /// **'{name} invited you to a private space on Attune.'**
  String flow_ri3Body(String name);

  /// No description provided for @flow_ri3BodyUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Your partner invited you to a private space on Attune.'**
  String get flow_ri3BodyUnnamed;

  /// No description provided for @flow_ri3Button.
  ///
  /// In en, this message translates to:
  /// **'Join {name}'**
  String flow_ri3Button(String name);

  /// No description provided for @flow_ri3ButtonUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get flow_ri3ButtonUnnamed;

  /// No description provided for @flow_joinOtherWay.
  ///
  /// In en, this message translates to:
  /// **'Not what you expected? Choose another way to use Attune'**
  String get flow_joinOtherWay;

  /// No description provided for @flow_joinEnterAgain.
  ///
  /// In en, this message translates to:
  /// **'Enter the code again'**
  String get flow_joinEnterAgain;

  /// No description provided for @flow_joinExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'This invite has expired.'**
  String get flow_joinExpiredTitle;

  /// No description provided for @flow_joinExpired.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} to send a new one.'**
  String flow_joinExpired(String name);

  /// No description provided for @flow_joinExpiredUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Ask the person who sent it to send a new one.'**
  String get flow_joinExpiredUnnamed;

  /// No description provided for @flow_joinAskWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} on WhatsApp'**
  String flow_joinAskWhatsApp(String name);

  /// No description provided for @flow_joinAskWhatsAppUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Ask on WhatsApp'**
  String get flow_joinAskWhatsAppUnnamed;

  /// No description provided for @flow_joinExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, my Attune invite expired. Could you send me a new one?'**
  String flow_joinExpiredMessage(String name);

  /// No description provided for @flow_joinExpiredMessageUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Hi, my Attune invite expired. Could you send me a new one?'**
  String get flow_joinExpiredMessageUnnamed;

  /// No description provided for @flow_joinChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your invite'**
  String get flow_joinChecking;

  /// No description provided for @flow_linkedTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {couple}'**
  String flow_linkedTitle(String couple);

  /// No description provided for @flow_linkedBody.
  ///
  /// In en, this message translates to:
  /// **'Your private space with {name} is open.'**
  String flow_linkedBody(String name);

  /// No description provided for @flow_linkedBodyUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Your private space with your partner is open.'**
  String get flow_linkedBodyUnnamed;

  /// No description provided for @flow_pushAskR4.
  ///
  /// In en, this message translates to:
  /// **'Get notified when {name} messages you'**
  String flow_pushAskR4(String name);

  /// No description provided for @flow_pushAskR4Unnamed.
  ///
  /// In en, this message translates to:
  /// **'Get notified when your partner messages you'**
  String get flow_pushAskR4Unnamed;

  /// No description provided for @flow_inviteErrorNotPossible.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t make your invite. If you think this is wrong, contact support.'**
  String get flow_inviteErrorNotPossible;

  /// No description provided for @flow_guideWaitLine.
  ///
  /// In en, this message translates to:
  /// **'We\'ll suggest a private reflection space if this takes a little while.'**
  String get flow_guideWaitLine;

  /// No description provided for @flow_guideReflectTitle.
  ///
  /// In en, this message translates to:
  /// **'A private space while you wait'**
  String get flow_guideReflectTitle;

  /// No description provided for @flow_guideReflectBody.
  ///
  /// In en, this message translates to:
  /// **'Your reflections stay private to you.'**
  String get flow_guideReflectBody;

  /// No description provided for @flow_guideOpenJournal.
  ///
  /// In en, this message translates to:
  /// **'Open your journal'**
  String get flow_guideOpenJournal;

  /// No description provided for @flow_guideWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'It\'s been a week'**
  String get flow_guideWeekTitle;

  /// No description provided for @flow_guideWeekBody.
  ///
  /// In en, this message translates to:
  /// **'Your invite to {name} has run its week. What would you like to do?'**
  String flow_guideWeekBody(String name);

  /// No description provided for @flow_guideWeekBodyUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Your invite to your partner has run its week. What would you like to do?'**
  String get flow_guideWeekBodyUnnamed;

  /// No description provided for @flow_guideKeepWaiting.
  ///
  /// In en, this message translates to:
  /// **'Keep waiting'**
  String get flow_guideKeepWaiting;

  /// No description provided for @flow_guideSendNew.
  ///
  /// In en, this message translates to:
  /// **'Send a new invite'**
  String get flow_guideSendNew;

  /// No description provided for @flow_guideSendNewHelper.
  ///
  /// In en, this message translates to:
  /// **'Send it to the same number or a different one.'**
  String get flow_guideSendNewHelper;

  /// No description provided for @flow_guideOnMyOwn.
  ///
  /// In en, this message translates to:
  /// **'Use Attune on my own for now'**
  String get flow_guideOnMyOwn;

  /// No description provided for @flow_day30.
  ///
  /// In en, this message translates to:
  /// **'Want to send {name} a new invite?'**
  String flow_day30(String name);

  /// No description provided for @flow_day30Unnamed.
  ///
  /// In en, this message translates to:
  /// **'Want to send your partner a new invite?'**
  String get flow_day30Unnamed;

  /// No description provided for @flow_day30Dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get flow_day30Dismiss;

  /// No description provided for @flow_r3SendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get flow_r3SendAgain;

  /// No description provided for @flow_invitePartnerNamed.
  ///
  /// In en, this message translates to:
  /// **'Invite {name}'**
  String flow_invitePartnerNamed(String name);

  /// No description provided for @aboutUs_title.
  ///
  /// In en, this message translates to:
  /// **'About us'**
  String get aboutUs_title;

  /// No description provided for @aboutUs_step.
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String aboutUs_step(int step, int total);

  /// No description provided for @aboutUs_stepSemantics.
  ///
  /// In en, this message translates to:
  /// **'Question {step} of {total}'**
  String aboutUs_stepSemantics(int step, int total);

  /// No description provided for @aboutUs_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get aboutUs_skip;

  /// No description provided for @aboutUs_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get aboutUs_done;

  /// No description provided for @aboutUs_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get aboutUs_save;

  /// A single About us question saving the answer just given (no Save button).
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get aboutUs_saving;

  /// A single About us question's answer has been saved; shown briefly with a check and announced once.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get aboutUs_saved;

  /// No description provided for @aboutUs_moreAboutBody.
  ///
  /// In en, this message translates to:
  /// **'Either of you can change these. It\'s never used to score or type you.'**
  String get aboutUs_moreAboutBody;

  /// No description provided for @aboutUs_moreAboutDraft.
  ///
  /// In en, this message translates to:
  /// **'Before {name} joins, your answers are a draft only you can see. When {name} joins, your answers become your shared About us.'**
  String aboutUs_moreAboutDraft(String name);

  /// No description provided for @aboutUs_moreAboutDraftUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Before your partner joins, your answers are a draft only you can see. When your partner joins, your answers become your shared About us.'**
  String get aboutUs_moreAboutDraftUnnamed;

  /// No description provided for @aboutUs_stageQuestion.
  ///
  /// In en, this message translates to:
  /// **'What best describes you two right now?'**
  String get aboutUs_stageQuestion;

  /// No description provided for @aboutUs_stageDating.
  ///
  /// In en, this message translates to:
  /// **'Dating'**
  String get aboutUs_stageDating;

  /// No description provided for @aboutUs_stageEngaged.
  ///
  /// In en, this message translates to:
  /// **'Engaged'**
  String get aboutUs_stageEngaged;

  /// No description provided for @aboutUs_stageMarried.
  ///
  /// In en, this message translates to:
  /// **'Married'**
  String get aboutUs_stageMarried;

  /// No description provided for @aboutUs_stageOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get aboutUs_stageOther;

  /// No description provided for @aboutUs_stageEngagedHelper.
  ///
  /// In en, this message translates to:
  /// **'Planning to marry, including after the knocking and before the wedding.'**
  String get aboutUs_stageEngagedHelper;

  /// No description provided for @aboutUs_stageMarriedHelper.
  ///
  /// In en, this message translates to:
  /// **'Any kind of marriage: customary, religious or civil.'**
  String get aboutUs_stageMarriedHelper;

  /// No description provided for @aboutUs_stageWordsLabel.
  ///
  /// In en, this message translates to:
  /// **'In your own words'**
  String get aboutUs_stageWordsLabel;

  /// No description provided for @aboutUs_sinceQuestion.
  ///
  /// In en, this message translates to:
  /// **'When did you two get together?'**
  String get aboutUs_sinceQuestion;

  /// No description provided for @aboutUs_sinceWhy.
  ///
  /// In en, this message translates to:
  /// **'So we can remember your anniversary. If you\'re not sure of the exact date, pick one close to something memorable from that time.'**
  String get aboutUs_sinceWhy;

  /// No description provided for @aboutUs_monthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get aboutUs_monthLabel;

  /// No description provided for @aboutUs_yearLabel.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get aboutUs_yearLabel;

  /// No description provided for @aboutUs_dayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get aboutUs_dayLabel;

  /// No description provided for @aboutUs_monthOptional.
  ///
  /// In en, this message translates to:
  /// **'Month (optional)'**
  String get aboutUs_monthOptional;

  /// No description provided for @aboutUs_dayOptional.
  ///
  /// In en, this message translates to:
  /// **'Day (optional)'**
  String get aboutUs_dayOptional;

  /// No description provided for @aboutUs_notSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get aboutUs_notSure;

  /// No description provided for @aboutUs_sinceChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get aboutUs_sinceChoose;

  /// No description provided for @aboutUs_togetherYears.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 year} other{{n} years}}'**
  String aboutUs_togetherYears(int n);

  /// No description provided for @aboutUs_togetherMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 month} other{{n} months}}'**
  String aboutUs_togetherMonths(int n);

  /// No description provided for @aboutUs_togetherDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String aboutUs_togetherDays(int n);

  /// No description provided for @aboutUs_togetherToday.
  ///
  /// In en, this message translates to:
  /// **'Starting today'**
  String get aboutUs_togetherToday;

  /// No description provided for @aboutUs_anniversaryIn.
  ///
  /// In en, this message translates to:
  /// **'Your next anniversary is in {span}'**
  String aboutUs_anniversaryIn(String span);

  /// No description provided for @aboutUs_anniversaryIsToday.
  ///
  /// In en, this message translates to:
  /// **'Your anniversary is today'**
  String get aboutUs_anniversaryIsToday;

  /// No description provided for @aboutUs_stageCheerDating.
  ///
  /// In en, this message translates to:
  /// **'Getting to know each other is its own adventure.'**
  String get aboutUs_stageCheerDating;

  /// No description provided for @aboutUs_stageCheerEngaged.
  ///
  /// In en, this message translates to:
  /// **'A promise made. Here\'s to the road ahead.'**
  String get aboutUs_stageCheerEngaged;

  /// No description provided for @aboutUs_stageCheerMarried.
  ///
  /// In en, this message translates to:
  /// **'Two lives, one story. Here\'s to every chapter.'**
  String get aboutUs_stageCheerMarried;

  /// No description provided for @aboutUs_stageCheerOther.
  ///
  /// In en, this message translates to:
  /// **'Every relationship is its own story. Yours is too.'**
  String get aboutUs_stageCheerOther;

  /// No description provided for @aboutUs_livingCheerTogether.
  ///
  /// In en, this message translates to:
  /// **'Sharing a home, and all the everyday moments in it.'**
  String get aboutUs_livingCheerTogether;

  /// No description provided for @aboutUs_livingCheerNearby.
  ///
  /// In en, this message translates to:
  /// **'Close by, with a little space of your own.'**
  String get aboutUs_livingCheerNearby;

  /// No description provided for @aboutUs_livingCheerFar.
  ///
  /// In en, this message translates to:
  /// **'Miles apart, and still close.'**
  String get aboutUs_livingCheerFar;

  /// No description provided for @aboutUs_cheerNew.
  ///
  /// In en, this message translates to:
  /// **'Every story starts somewhere. Here\'s to yours.'**
  String get aboutUs_cheerNew;

  /// No description provided for @aboutUs_cheerYears.
  ///
  /// In en, this message translates to:
  /// **'Look how far you\'ve come together.'**
  String get aboutUs_cheerYears;

  /// No description provided for @aboutUs_cheerFive.
  ///
  /// In en, this message translates to:
  /// **'Years of choosing each other.'**
  String get aboutUs_cheerFive;

  /// No description provided for @aboutUs_cheerDecade.
  ///
  /// In en, this message translates to:
  /// **'A decade and more. That\'s something to celebrate.'**
  String get aboutUs_cheerDecade;

  /// No description provided for @aboutUs_sinceSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggested dates'**
  String get aboutUs_sinceSuggestions;

  /// No description provided for @aboutUs_errorFuture.
  ///
  /// In en, this message translates to:
  /// **'That date is in the future.'**
  String get aboutUs_errorFuture;

  /// No description provided for @aboutUs_errorNoSuchDate.
  ///
  /// In en, this message translates to:
  /// **'Check the day and month.'**
  String get aboutUs_errorNoSuchDate;

  /// No description provided for @aboutUs_errorNeedsYear.
  ///
  /// In en, this message translates to:
  /// **'Choose a year.'**
  String get aboutUs_errorNeedsYear;

  /// No description provided for @aboutUs_marryQuestion.
  ///
  /// In en, this message translates to:
  /// **'What year did you marry?'**
  String get aboutUs_marryQuestion;

  /// No description provided for @aboutUs_ceremonyN.
  ///
  /// In en, this message translates to:
  /// **'Ceremony {n}'**
  String aboutUs_ceremonyN(int n);

  /// No description provided for @aboutUs_ceremonyLabelGroup.
  ///
  /// In en, this message translates to:
  /// **'What kind of ceremony? (optional)'**
  String get aboutUs_ceremonyLabelGroup;

  /// No description provided for @aboutUs_labelCustomary.
  ///
  /// In en, this message translates to:
  /// **'Customary'**
  String get aboutUs_labelCustomary;

  /// No description provided for @aboutUs_labelChurch.
  ///
  /// In en, this message translates to:
  /// **'Church'**
  String get aboutUs_labelChurch;

  /// No description provided for @aboutUs_labelMosque.
  ///
  /// In en, this message translates to:
  /// **'Mosque'**
  String get aboutUs_labelMosque;

  /// No description provided for @aboutUs_labelCivil.
  ///
  /// In en, this message translates to:
  /// **'Civil'**
  String get aboutUs_labelCivil;

  /// No description provided for @aboutUs_labelOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get aboutUs_labelOther;

  /// No description provided for @aboutUs_addCeremony.
  ///
  /// In en, this message translates to:
  /// **'Had more than one ceremony? Add another'**
  String get aboutUs_addCeremony;

  /// No description provided for @aboutUs_removeCeremony.
  ///
  /// In en, this message translates to:
  /// **'Remove this ceremony'**
  String get aboutUs_removeCeremony;

  /// No description provided for @aboutUs_livingQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do you two live?'**
  String get aboutUs_livingQuestion;

  /// No description provided for @aboutUs_livingTogether.
  ///
  /// In en, this message translates to:
  /// **'Together'**
  String get aboutUs_livingTogether;

  /// No description provided for @aboutUs_livingApartNearby.
  ///
  /// In en, this message translates to:
  /// **'Apart, nearby'**
  String get aboutUs_livingApartNearby;

  /// No description provided for @aboutUs_livingLongDistance.
  ///
  /// In en, this message translates to:
  /// **'Long distance'**
  String get aboutUs_livingLongDistance;

  /// No description provided for @aboutUs_livingWhy.
  ///
  /// In en, this message translates to:
  /// **'So plans, maps and reminders fit how you live.'**
  String get aboutUs_livingWhy;

  /// No description provided for @aboutUs_childrenQuestion.
  ///
  /// In en, this message translates to:
  /// **'Are there children in your life together?'**
  String get aboutUs_childrenQuestion;

  /// No description provided for @aboutUs_childrenNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get aboutUs_childrenNo;

  /// No description provided for @aboutUs_childrenYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get aboutUs_childrenYes;

  /// No description provided for @aboutUs_childrenExpecting.
  ///
  /// In en, this message translates to:
  /// **'We\'re expecting'**
  String get aboutUs_childrenExpecting;

  /// No description provided for @aboutUs_childrenPreferNot.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get aboutUs_childrenPreferNot;

  /// No description provided for @aboutUs_childrenWhy.
  ///
  /// In en, this message translates to:
  /// **'So ideas and reminders suit your family.'**
  String get aboutUs_childrenWhy;

  /// No description provided for @aboutUs_anniversaryQuestion.
  ///
  /// In en, this message translates to:
  /// **'Should we remind you of your anniversary?'**
  String get aboutUs_anniversaryQuestion;

  /// No description provided for @aboutUs_anniversarySwitch.
  ///
  /// In en, this message translates to:
  /// **'Remind us'**
  String get aboutUs_anniversarySwitch;

  /// No description provided for @aboutUs_anniversaryTogether.
  ///
  /// In en, this message translates to:
  /// **'The day you got together'**
  String get aboutUs_anniversaryTogether;

  /// No description provided for @aboutUs_anniversaryCeremony.
  ///
  /// In en, this message translates to:
  /// **'{label} ceremony, {year}'**
  String aboutUs_anniversaryCeremony(String label, String year);

  /// No description provided for @aboutUs_anniversaryCeremonyPlain.
  ///
  /// In en, this message translates to:
  /// **'Ceremony, {year}'**
  String aboutUs_anniversaryCeremonyPlain(String year);

  /// No description provided for @aboutUs_anniversaryWhatDay.
  ///
  /// In en, this message translates to:
  /// **'What day was it?'**
  String get aboutUs_anniversaryWhatDay;

  /// No description provided for @aboutUs_rowSince.
  ///
  /// In en, this message translates to:
  /// **'Together since'**
  String get aboutUs_rowSince;

  /// No description provided for @aboutUs_rowStage.
  ///
  /// In en, this message translates to:
  /// **'Your relationship'**
  String get aboutUs_rowStage;

  /// No description provided for @aboutUs_rowCeremonies.
  ///
  /// In en, this message translates to:
  /// **'Your ceremonies'**
  String get aboutUs_rowCeremonies;

  /// No description provided for @aboutUs_rowLiving.
  ///
  /// In en, this message translates to:
  /// **'How you live'**
  String get aboutUs_rowLiving;

  /// No description provided for @aboutUs_rowChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get aboutUs_rowChildren;

  /// No description provided for @aboutUs_rowAnniversary.
  ///
  /// In en, this message translates to:
  /// **'Anniversary reminder'**
  String get aboutUs_rowAnniversary;

  /// No description provided for @aboutUs_notAnswered.
  ///
  /// In en, this message translates to:
  /// **'Not answered yet'**
  String get aboutUs_notAnswered;

  /// No description provided for @aboutUs_anniversaryOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get aboutUs_anniversaryOff;

  /// No description provided for @aboutUs_ceremonyLine.
  ///
  /// In en, this message translates to:
  /// **'{label}, {year}'**
  String aboutUs_ceremonyLine(String label, String year);

  /// No description provided for @aboutUs_changedBy.
  ///
  /// In en, this message translates to:
  /// **'Changed by {name}'**
  String aboutUs_changedBy(String name);

  /// No description provided for @aboutUs_changedByYou.
  ///
  /// In en, this message translates to:
  /// **'Changed by you'**
  String get aboutUs_changedByYou;

  /// No description provided for @aboutUs_changedByPartner.
  ///
  /// In en, this message translates to:
  /// **'Changed by your partner'**
  String get aboutUs_changedByPartner;

  /// No description provided for @aboutUs_footer.
  ///
  /// In en, this message translates to:
  /// **'Either of you can change these. It\'s never used to score or type you.'**
  String get aboutUs_footer;

  /// No description provided for @aboutUs_readOnlyUntil.
  ///
  /// In en, this message translates to:
  /// **'You can read this until {date}.'**
  String aboutUs_readOnlyUntil(String date);

  /// No description provided for @aboutUs_pendingSync.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It will be shared when you\'re back online.'**
  String get aboutUs_pendingSync;

  /// No description provided for @aboutUs_loadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load About us. Check your connection and try again.'**
  String get aboutUs_loadFailed;

  /// No description provided for @aboutUs_answerQuestions.
  ///
  /// In en, this message translates to:
  /// **'Answer a few questions'**
  String get aboutUs_answerQuestions;

  /// No description provided for @aboutUs_rowEditHint.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get aboutUs_rowEditHint;

  /// No description provided for @aboutUs_errorAnniversaryNeedsDay.
  ///
  /// In en, this message translates to:
  /// **'Your anniversary reminder needs the full date. Choose the day, or turn the reminder off first.'**
  String get aboutUs_errorAnniversaryNeedsDay;

  /// No description provided for @aboutUs_errorReadOnly.
  ///
  /// In en, this message translates to:
  /// **'About us can\'t be changed right now.'**
  String get aboutUs_errorReadOnly;

  /// No description provided for @aboutUs_errorWordsTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use 40 characters or fewer.'**
  String get aboutUs_errorWordsTooLong;

  /// No description provided for @aboutUs_cardTitle.
  ///
  /// In en, this message translates to:
  /// **'About us'**
  String get aboutUs_cardTitle;

  /// No description provided for @aboutUs_cardBody.
  ///
  /// In en, this message translates to:
  /// **'A few easy questions about you two. Skip any of them. {name} sees your answers after joining.'**
  String aboutUs_cardBody(String name);

  /// No description provided for @aboutUs_cardBodyUnnamed.
  ///
  /// In en, this message translates to:
  /// **'A few easy questions about you two. Skip any of them. Your partner sees your answers after joining.'**
  String get aboutUs_cardBodyUnnamed;

  /// Journal onboarding: the empty couple chat's About us card, once the couple has chosen a name. {couple} is that name (coupleNameProvider); without one, aboutUs_chatCardBodyUnnamed.
  ///
  /// In en, this message translates to:
  /// **'A few quick answers so plans, reminders and ideas fit {couple}.'**
  String aboutUs_chatCardBody(String couple);

  /// No description provided for @aboutUs_chatCardBodyUnnamed.
  ///
  /// In en, this message translates to:
  /// **'A few quick answers so plans, reminders and ideas fit your relationship.'**
  String get aboutUs_chatCardBodyUnnamed;

  /// No description provided for @aboutUs_chatCardHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden. About us stays in Settings, under Your relationship.'**
  String get aboutUs_chatCardHidden;

  /// No description provided for @aboutUs_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When you got together, where you live and more'**
  String get aboutUs_settingsSubtitle;

  /// No description provided for @aboutUs_reminderFollows.
  ///
  /// In en, this message translates to:
  /// **'This reminder follows About us'**
  String get aboutUs_reminderFollows;

  /// No description provided for @aboutUs_reminderChange.
  ///
  /// In en, this message translates to:
  /// **'Change in About us'**
  String get aboutUs_reminderChange;

  /// No description provided for @aboutUs_reminderStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Your anniversary reminder will stop'**
  String get aboutUs_reminderStopTitle;

  /// No description provided for @aboutUs_reminderStopBody.
  ///
  /// In en, this message translates to:
  /// **'It follows this ceremony\'s date. It can follow the day you got together instead.'**
  String get aboutUs_reminderStopBody;

  /// No description provided for @aboutUs_reminderStopOff.
  ///
  /// In en, this message translates to:
  /// **'Turn it off'**
  String get aboutUs_reminderStopOff;

  /// No description provided for @aboutUs_reminderOffline.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check this reminder. Check your connection and try again.'**
  String get aboutUs_reminderOffline;

  /// No description provided for @aboutUs_reminderTimes.
  ///
  /// In en, this message translates to:
  /// **'Reminder times and note'**
  String get aboutUs_reminderTimes;

  /// No description provided for @aboutUs_reminderLocked.
  ///
  /// In en, this message translates to:
  /// **'Its date, title and type follow About us.'**
  String get aboutUs_reminderLocked;

  /// No description provided for @aboutUs_anniversaryHandMade.
  ///
  /// In en, this message translates to:
  /// **'You already have an anniversary reminder, so we won\'t add another.'**
  String get aboutUs_anniversaryHandMade;

  /// No description provided for @flow_dormantTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Attune'**
  String get flow_dormantTitle;

  /// No description provided for @flow_dormantBody.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get you set up.'**
  String get flow_dormantBody;

  /// No description provided for @flow_dormantNew.
  ///
  /// In en, this message translates to:
  /// **'I\'m new to Attune'**
  String get flow_dormantNew;

  /// No description provided for @flow_dormantUsedBefore.
  ///
  /// In en, this message translates to:
  /// **'Used Attune before on this number? Contact support'**
  String get flow_dormantUsedBefore;

  /// No description provided for @flow_dormantFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach Attune. Check your connection and try again.'**
  String get flow_dormantFailed;

  /// No description provided for @flow_dormantTryLater.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again in an hour.'**
  String get flow_dormantTryLater;

  /// No description provided for @flow_dormantExpired.
  ///
  /// In en, this message translates to:
  /// **'That took too long. Enter your number again.'**
  String get flow_dormantExpired;

  /// No description provided for @flow_freshStartTitle.
  ///
  /// In en, this message translates to:
  /// **'One more code to finish'**
  String get flow_freshStartTitle;

  /// No description provided for @flow_freshStartBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a new code to {phone}.'**
  String flow_freshStartBody(String phone);

  /// No description provided for @flow_freshStartSend.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get flow_freshStartSend;

  /// No description provided for @flow_dobSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get flow_dobSettingsTitle;

  /// No description provided for @flow_dobSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only your age is shown, never the date'**
  String get flow_dobSettingsSubtitle;

  /// No description provided for @flow_dobSettingsAge.
  ///
  /// In en, this message translates to:
  /// **'Your age: {age}'**
  String flow_dobSettingsAge(int age);

  /// No description provided for @flow_dobSettingsNoAge.
  ///
  /// In en, this message translates to:
  /// **'We don\'t have your date of birth yet.'**
  String get flow_dobSettingsNoAge;

  /// No description provided for @flow_dobSettingsFixUntil.
  ///
  /// In en, this message translates to:
  /// **'If it\'s wrong, you can fix it once, until {date}.'**
  String flow_dobSettingsFixUntil(String date);

  /// No description provided for @flow_dobSettingsContact.
  ///
  /// In en, this message translates to:
  /// **'To change this, contact support.'**
  String get flow_dobSettingsContact;

  /// No description provided for @flow_dobSettingsFix.
  ///
  /// In en, this message translates to:
  /// **'Fix a mistake'**
  String get flow_dobSettingsFix;

  /// No description provided for @flow_dobFixTitle.
  ///
  /// In en, this message translates to:
  /// **'Fix your date of birth'**
  String get flow_dobFixTitle;

  /// No description provided for @flow_dobFixSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get flow_dobFixSaved;

  /// No description provided for @flow_dobSettingsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this. Check your connection and try again.'**
  String get flow_dobSettingsLoadFailed;

  /// No description provided for @support_childReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a concern about a child'**
  String get support_childReportTitle;

  /// No description provided for @support_childReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A person on our team reads every report'**
  String get support_childReportSubtitle;

  /// No description provided for @support_childReportBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you saw and where. A person on our team reads every report. If a child is in danger right now, call your local emergency number.'**
  String get support_childReportBody;

  /// No description provided for @support_childReportWhere.
  ///
  /// In en, this message translates to:
  /// **'Where did you see it?'**
  String get support_childReportWhere;

  /// No description provided for @support_childReportChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get support_childReportChat;

  /// No description provided for @support_childReportStories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get support_childReportStories;

  /// No description provided for @support_childReportOpinions.
  ///
  /// In en, this message translates to:
  /// **'Opinions'**
  String get support_childReportOpinions;

  /// No description provided for @support_childReportDating.
  ///
  /// In en, this message translates to:
  /// **'Dating'**
  String get support_childReportDating;

  /// No description provided for @support_childReportElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Somewhere else'**
  String get support_childReportElsewhere;

  /// No description provided for @support_childReportDetails.
  ///
  /// In en, this message translates to:
  /// **'What did you see?'**
  String get support_childReportDetails;

  /// Child safety report: copying the material is itself illegal; the team finds it from where it was (owner 2026-12-02).
  ///
  /// In en, this message translates to:
  /// **'Please don\'t screenshot, save or forward anything you saw. Tell us where it is, and we\'ll find it.'**
  String get support_childReportNoScreenshot;

  /// No description provided for @support_childReportCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String support_childReportCount(int count, int max);

  /// No description provided for @support_childReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get support_childReportSend;

  /// No description provided for @support_childReportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. We\'ve received your report.'**
  String get support_childReportThanks;

  /// No description provided for @support_childReportLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent 5 reports today. To tell us more, email {email}.'**
  String support_childReportLimit(String email);

  /// No description provided for @support_childReportFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send this. Check your connection and try again.'**
  String get support_childReportFailed;

  /// No description provided for @support_childReportDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get support_childReportDone;

  /// No description provided for @support_childReportTooLong.
  ///
  /// In en, this message translates to:
  /// **'This is too long. Keep it to 2,000 characters or fewer.'**
  String get support_childReportTooLong;

  /// No description provided for @support_childReportInvalid.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send this as written. Make it shorter and try again, or email {email}.'**
  String support_childReportInvalid(String email);

  /// No description provided for @support_resourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Support resources'**
  String get support_resourcesTitle;

  /// No description provided for @support_resourcesIntro.
  ///
  /// In en, this message translates to:
  /// **'If something does not feel safe, these contacts and planning resources may be useful.'**
  String get support_resourcesIntro;

  /// No description provided for @support_resourcesNoEmergencyService.
  ///
  /// In en, this message translates to:
  /// **'Attune cannot assess an emergency or contact help for you.'**
  String get support_resourcesNoEmergencyService;

  /// No description provided for @support_quickExit.
  ///
  /// In en, this message translates to:
  /// **'Quick exit'**
  String get support_quickExit;

  /// No description provided for @support_quickExitHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How exit now works'**
  String get support_quickExitHowTitle;

  /// Under the Exit now card on Find support: what quick exit does (owner 2026-12-02).
  ///
  /// In en, this message translates to:
  /// **'Attune is covered at once. Behind the cover it clears what it keeps on this phone: the home-screen widget and lock-screen plan, saved map tiles and pins, and story pictures. The next time Attune opens, it asks for your Safety PIN if you have set one. On Android, Attune also closes. On an iPhone, swipe up to leave.'**
  String get support_quickExitHow;

  /// No description provided for @support_quickExitBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to exit the app and show a neutral screen.'**
  String get support_quickExitBody;

  /// No description provided for @support_exitNow.
  ///
  /// In en, this message translates to:
  /// **'Exit now'**
  String get support_exitNow;

  /// No description provided for @support_notNow.
  ///
  /// In en, this message translates to:
  /// **'Not relevant right now'**
  String get support_notNow;

  /// No description provided for @support_helpFor.
  ///
  /// In en, this message translates to:
  /// **'Help for {country}'**
  String support_helpFor(String country);

  /// No description provided for @support_changeCountry.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get support_changeCountry;

  /// No description provided for @support_changeCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'Change country. Now showing {country}'**
  String support_changeCountryLabel(String country);

  /// No description provided for @support_chooseCountry.
  ///
  /// In en, this message translates to:
  /// **'Choose your country to see help near you.'**
  String get support_chooseCountry;

  /// No description provided for @support_chooseCountryButton.
  ///
  /// In en, this message translates to:
  /// **'Choose a country'**
  String get support_chooseCountryButton;

  /// No description provided for @support_loading.
  ///
  /// In en, this message translates to:
  /// **'Looking for help near you'**
  String get support_loading;

  /// No description provided for @support_emergencyHeading.
  ///
  /// In en, this message translates to:
  /// **'In an emergency'**
  String get support_emergencyHeading;

  /// No description provided for @support_anywhereHeading.
  ///
  /// In en, this message translates to:
  /// **'Anywhere in the world'**
  String get support_anywhereHeading;

  /// No description provided for @support_categoryEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get support_categoryEmergency;

  /// No description provided for @support_categoryDv.
  ///
  /// In en, this message translates to:
  /// **'Domestic abuse'**
  String get support_categoryDv;

  /// No description provided for @support_categoryCrisis.
  ///
  /// In en, this message translates to:
  /// **'Someone to talk to now'**
  String get support_categoryCrisis;

  /// No description provided for @support_categorySexualAssault.
  ///
  /// In en, this message translates to:
  /// **'Sexual assault'**
  String get support_categorySexualAssault;

  /// No description provided for @support_categorySextortion.
  ///
  /// In en, this message translates to:
  /// **'Threats to share images'**
  String get support_categorySextortion;

  /// No description provided for @support_categoryChildSafety.
  ///
  /// In en, this message translates to:
  /// **'A child at risk'**
  String get support_categoryChildSafety;

  /// No description provided for @support_categoryYouth.
  ///
  /// In en, this message translates to:
  /// **'For young people'**
  String get support_categoryYouth;

  /// No description provided for @support_categoryLgbtqLegal.
  ///
  /// In en, this message translates to:
  /// **'LGBTQ+ and legal help'**
  String get support_categoryLgbtqLegal;

  /// No description provided for @support_categoryGrief.
  ///
  /// In en, this message translates to:
  /// **'Grief'**
  String get support_categoryGrief;

  /// No description provided for @support_categoryPerinatal.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy and after birth'**
  String get support_categoryPerinatal;

  /// No description provided for @support_categoryAddiction.
  ///
  /// In en, this message translates to:
  /// **'Alcohol, drugs and gambling'**
  String get support_categoryAddiction;

  /// No description provided for @support_categoryFinancialControl.
  ///
  /// In en, this message translates to:
  /// **'Money and control'**
  String get support_categoryFinancialControl;

  /// No description provided for @support_notPolice.
  ///
  /// In en, this message translates to:
  /// **'Not the police'**
  String get support_notPolice;

  /// No description provided for @support_police.
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get support_police;

  /// No description provided for @support_call.
  ///
  /// In en, this message translates to:
  /// **'Call {number}'**
  String support_call(String number);

  /// No description provided for @support_text.
  ///
  /// In en, this message translates to:
  /// **'Text {number}'**
  String support_text(String number);

  /// No description provided for @support_whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get support_whatsapp;

  /// No description provided for @support_website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get support_website;

  /// No description provided for @support_callConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Call {number}?'**
  String support_callConfirmTitle(String number);

  /// No description provided for @support_callConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Calls may show in your phone\'s call history.'**
  String get support_callConfirmBody;

  /// No description provided for @support_callConfirmCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get support_callConfirmCall;

  /// No description provided for @support_textConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Text {number}?'**
  String support_textConfirmTitle(String number);

  /// No description provided for @support_textConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Messages may stay on your phone.'**
  String get support_textConfirmBody;

  /// No description provided for @support_linkConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Open {site}?'**
  String support_linkConfirmTitle(String site);

  /// No description provided for @support_linkConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It may show in your browser history.'**
  String get support_linkConfirmBody;

  /// No description provided for @support_open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get support_open;

  /// No description provided for @support_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get support_cancel;

  /// No description provided for @support_unsupported.
  ///
  /// In en, this message translates to:
  /// **'We don\'t have a checked list for {country} yet.'**
  String support_unsupported(String country);

  /// No description provided for @support_noFocusList.
  ///
  /// In en, this message translates to:
  /// **'We don\'t have a checked list for this in {country} yet.'**
  String support_noFocusList(String country);

  /// No description provided for @support_findHelpline.
  ///
  /// In en, this message translates to:
  /// **'Find a helpline'**
  String get support_findHelpline;

  /// No description provided for @support_localEmergency.
  ///
  /// In en, this message translates to:
  /// **'In an emergency, call your local emergency number.'**
  String get support_localEmergency;

  /// No description provided for @support_griefTitle.
  ///
  /// In en, this message translates to:
  /// **'Grief support'**
  String get support_griefTitle;

  /// No description provided for @support_youthTitle.
  ///
  /// In en, this message translates to:
  /// **'Support for young people'**
  String get support_youthTitle;

  /// No description provided for @support_writeInJournal.
  ///
  /// In en, this message translates to:
  /// **'Write about it in your journal'**
  String get support_writeInJournal;

  /// No description provided for @support_settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find support'**
  String get support_settingsTitle;

  /// No description provided for @support_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Helplines for where you are'**
  String get support_settingsSubtitle;

  /// No description provided for @support_cannotOpen.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t open here. Try it from another phone or computer.'**
  String get support_cannotOpen;

  /// No description provided for @flow_healingChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get flow_healingChoiceTitle;

  /// No description provided for @flow_healingBreakup.
  ///
  /// In en, this message translates to:
  /// **'A breakup'**
  String get flow_healingBreakup;

  /// No description provided for @flow_healingLoss.
  ///
  /// In en, this message translates to:
  /// **'Someone I love died'**
  String get flow_healingLoss;

  /// No description provided for @support_whatsappConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The chat may stay in WhatsApp on your phone.'**
  String get support_whatsappConfirmBody;

  /// The way out of a focused support view (grief, young people): never "Not relevant right now" there (W7 final review M-7).
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get support_back;

  /// Shown under an Opinions post, comment or edit the content filter refused for contact details (Spec 1 W9a). The draft stays.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers, emails, links and usernames can\'t go in Opinions. They can identify you or someone else. Take it out and post again.'**
  String get opinions_filterContactInfo;

  /// Shown under an Opinions post, comment or edit the content filter refused for a slur (Spec 1 W9a). The draft stays.
  ///
  /// In en, this message translates to:
  /// **'This includes a word that attacks people for who they are. Opinions doesn\'t allow it.'**
  String get opinions_filterSlur;

  /// Shown under an Opinions post, comment or edit the content filter refused for explicit sexual content (Spec 1 W9a). The draft stays.
  ///
  /// In en, this message translates to:
  /// **'Opinions doesn\'t allow sexual content. You can describe what happened without explicit words.'**
  String get opinions_filterExplicit;

  /// Shown above the Opinions comment field when the content filter refused the quoted text of the comment being replied to, not the writer's own words (Spec 1 W9a, batch-3 review I-3). Replaces the reason line. The draft stays.
  ///
  /// In en, this message translates to:
  /// **'The comment you\'re replying to can\'t be quoted in Opinions. Your own words are fine. Close the reply and post again.'**
  String get opinions_filterQuoted;

  /// Shown under the reason line when the Opinions content filter refused one of a post's poll options (Spec 1 W9a, batch-3 review I-3). The draft stays.
  ///
  /// In en, this message translates to:
  /// **'It\'s in one of your poll options.'**
  String get opinions_filterPollOption;

  /// The link to Support, in Opinions compose and every post and comment menu (Spec 1 W9b), and in the journal entry menu (W9c). Shown whatever anyone typed.
  ///
  /// In en, this message translates to:
  /// **'Need support now?'**
  String get support_needSupportNow;

  /// A report reason in both Opinions report lists (Spec 1 W9b). It goes to a person and never hides the post.
  ///
  /// In en, this message translates to:
  /// **'Someone may be at risk'**
  String get opinions_reportAtRisk;

  /// Shown after an at-risk report (Spec 1 W9b).
  ///
  /// In en, this message translates to:
  /// **'Thank you. A person on our team will look at this soon. If someone is in danger right now, call your local emergency number.'**
  String get opinions_atRiskThanks;

  /// Opens Support from the at-risk report's thank-you (Spec 1 W9b).
  ///
  /// In en, this message translates to:
  /// **'See emergency numbers'**
  String get opinions_atRiskSeeNumbers;

  /// Closes the at-risk report's thank-you (Spec 1 W9b).
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get opinions_atRiskClose;

  /// An at-risk report that did not reach the server (Spec 1 W9b). With opinions_safety_v1 on, also any other report reason that did not reach the server.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your report. Please try again.'**
  String get opinions_reportFailed;

  /// With opinions_safety_v1 on, shown after a post or comment report with any reason other than Someone may be at risk reached the server (Spec 1 W9b, owner ruling (c)). Promises no review time: review queue v0 lists only the priority reasons.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Your report has been sent.'**
  String get opinions_reportSent;

  /// Shown when a report from Opinions takes longer than 400 ms to reach the server (Spec 1 W9b, section 2.2), at-risk always and every reason with opinions_safety_v1 on. Replaced by the thank-you or the failure.
  ///
  /// In en, this message translates to:
  /// **'Sending your report'**
  String get opinions_reportSending;

  /// The writer's card, shown instead of a reflection when an entry reads as a crisis (Spec 1 W9c). Only the writer sees it.
  ///
  /// In en, this message translates to:
  /// **'If things feel heavy right now, you don\'t have to carry it alone. Support is here if you want it.'**
  String get journal_supportCardBody;

  /// Opens Support from the journal's writer card (Spec 1 W9c).
  ///
  /// In en, this message translates to:
  /// **'See support'**
  String get journal_supportSeeSupport;

  /// Dismisses the journal's writer card (Spec 1 W9c).
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get journal_supportNotNow;

  /// The Patterns tab after the writer chose Not now on its support card (Spec 1 W9c, ruling PF-C6). Shown instead of a summary for the rest of this run; never stored.
  ///
  /// In en, this message translates to:
  /// **'Patterns will show here again later'**
  String get journal_supportPatternsAway;

  /// Under journal_supportPatternsAway, on the Patterns tab after Not now on its support card (Spec 1 W9c, ruling PF-C6; batch-8 review M-5).
  ///
  /// In en, this message translates to:
  /// **'Your entries are saved and stay private to you.'**
  String get journal_supportPatternsAwayBody;

  /// Journal onboarding Spec 3 (plan 2026-12-03-journal-onboarding): the personal journal's first open asks this once per account. Read with each answer as one sentence.
  ///
  /// In en, this message translates to:
  /// **'What would you like this journal for?'**
  String get journalPurpose_title;

  /// Journal onboarding Spec 3: under journalPurpose_title.
  ///
  /// In en, this message translates to:
  /// **'Your first entry will start with a question that fits. Nothing here is shared.'**
  String get journalPurpose_hint;

  /// Journal onboarding Spec 3: an answer to journalPurpose_title.
  ///
  /// In en, this message translates to:
  /// **'To understand myself'**
  String get journalPurpose_understand;

  /// Journal onboarding Spec 3: an answer to journalPurpose_title.
  ///
  /// In en, this message translates to:
  /// **'To work through something'**
  String get journalPurpose_workThrough;

  /// Journal onboarding Spec 3: an answer to journalPurpose_title.
  ///
  /// In en, this message translates to:
  /// **'To notice my patterns'**
  String get journalPurpose_patterns;

  /// Journal onboarding Spec 3: skips journalPurpose_title; it is not asked again.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get journalPurpose_skip;

  /// Journal onboarding Spec 3: the personal journal's Patterns tab card, while there aren't enough entries for patterns. Private to the writer.
  ///
  /// In en, this message translates to:
  /// **'Where you\'re starting'**
  String get journalStart_title;

  /// Journal onboarding Spec 3: under journalStart_title when no quiz is finished yet.
  ///
  /// In en, this message translates to:
  /// **'A short quiz can give your patterns a place to start. It\'s up to you.'**
  String get journalStart_bodyNone;

  /// Journal onboarding Spec 3: under journalStart_title when a quiz is finished. No privacy claim: a What feels loving result may have been shared with a partner.
  ///
  /// In en, this message translates to:
  /// **'From your quizzes.'**
  String get journalStart_bodySome;

  /// Journal onboarding Spec 3: opens the What feels loving quiz (the quiz's own name).
  ///
  /// In en, this message translates to:
  /// **'What feels loving'**
  String get journalStart_lovingOffer;

  /// Journal onboarding Spec 3: under journalStart_lovingOffer.
  ///
  /// In en, this message translates to:
  /// **'Five ratings, under a minute'**
  String get journalStart_lovingOfferHint;

  /// Journal onboarding Spec 3: opens the attachment quiz (the quiz's own name).
  ///
  /// In en, this message translates to:
  /// **'Attachment style'**
  String get journalStart_attachmentOffer;

  /// Journal onboarding Spec 3: under journalStart_attachmentOffer.
  ///
  /// In en, this message translates to:
  /// **'25 questions, about 5 minutes'**
  String get journalStart_attachmentOfferHint;

  /// Journal onboarding Spec 3: the writer's own What feels loving, as a private insight. {ways} is the ways that help a lot, e.g. 'words and time together'. Never mentions a partner.
  ///
  /// In en, this message translates to:
  /// **'What feels loving to you: {ways}.'**
  String journalStart_lovingLine(String ways);

  /// Journal onboarding Spec 3: as journalStart_lovingLine when nothing helps a lot; {ways} is what helps a little.
  ///
  /// In en, this message translates to:
  /// **'What feels loving to you, a little: {ways}.'**
  String journalStart_lovingLineLittle(String ways);

  /// Journal onboarding Spec 3: the writer's own attachment result, as a private insight. {sentence} is the first sentence of the result's own words, starting lower case, e.g. 'you approach relationships from a place of groundedness.'. Never a type label, never a partner.
  ///
  /// In en, this message translates to:
  /// **'How you tend to connect: {sentence}'**
  String journalStart_attachmentLine(String sentence);

  /// Journal onboarding Spec 3: opens the finished quiz's existing result screen.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get journalStart_seeMore;

  /// Journal onboarding Spec 3: read out in place of journalStart_title's lines while the quizzes load.
  ///
  /// In en, this message translates to:
  /// **'Loading where you\'re starting'**
  String get journalStart_loading;

  /// Spec 2 D0 (the gentle wait): the title. Clinician-reviewed copy (W2 gate).
  ///
  /// In en, this message translates to:
  /// **'Before you begin'**
  String get dating_gentleWaitTitle;

  /// Spec 2 D0: when the relationship ended and when Dating opens. Both dates in full words (MyDateFormat.toDate). Clinician-reviewed copy (W2 gate).
  ///
  /// In en, this message translates to:
  /// **'Your relationship on Attune ended on {endDate}. Dating opens for you on {openDate}, when your shared space closes. If you both close it sooner, Dating opens then.'**
  String dating_gentleWaitBody(String endDate, String openDate);

  /// Spec 2 D0: why there is a wait. Clinician-reviewed copy (W2 gate).
  ///
  /// In en, this message translates to:
  /// **'This pause is because your relationship ended here. It isn\'t a judgement about you.'**
  String get dating_gentleWaitNotJudgement;

  /// Spec 2 D0: the heading above the private reflection.
  ///
  /// In en, this message translates to:
  /// **'Three questions, just for you'**
  String get dating_gentleWaitQuestionsTitle;

  /// Spec 2 D0: under the reflection heading.
  ///
  /// In en, this message translates to:
  /// **'Only you can see these, and nothing is scored.'**
  String get dating_gentleWaitQuestionsHint;

  /// Spec 2 D0: reflection question 1 (optional answer, up to 500 characters).
  ///
  /// In en, this message translates to:
  /// **'What do you want to carry into your next relationship?'**
  String get dating_gentleWaitQuestion1;

  /// Spec 2 D0: reflection question 2 (optional answer, up to 500 characters).
  ///
  /// In en, this message translates to:
  /// **'What are you hoping for now?'**
  String get dating_gentleWaitQuestion2;

  /// Spec 2 D0: reflection question 3 (optional answer, up to 500 characters).
  ///
  /// In en, this message translates to:
  /// **'How will you know if you need more time?'**
  String get dating_gentleWaitQuestion3;

  /// Spec 2 D0: under each answer, how many characters it holds.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} characters'**
  String dating_gentleWaitAnswerCount(int count, int max);

  /// Spec 2 D0: the secondary button that saves the three answers.
  ///
  /// In en, this message translates to:
  /// **'Save my answers'**
  String get dating_gentleWaitSave;

  /// Spec 2 D0: read out after the answers are saved.
  ///
  /// In en, this message translates to:
  /// **'Your answers are saved.'**
  String get dating_gentleWaitSaved;

  /// Spec 2 D0: the card that opens Healing. Clinician-reviewed copy (W2 gate).
  ///
  /// In en, this message translates to:
  /// **'Healing is here if you want it. It\'s there to help, and it\'s never required.'**
  String get dating_gentleWaitHealing;

  /// Spec 2 D0: the primary button; setup runs as usual and introductions start on the open date.
  ///
  /// In en, this message translates to:
  /// **'Set up Dating now'**
  String get dating_gentleWaitSetUp;

  /// Spec 2 §3.0: the banner on a Dating screen while the phone is offline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Dating needs a connection.'**
  String get dating_offline;

  /// Spec 2 §3.0: under a save button that is off while the phone is offline.
  ///
  /// In en, this message translates to:
  /// **'Connect to save this answer.'**
  String get dating_connectToSave;

  /// Spec 2 §3.0: a server failure on a Dating screen. Also on the Relationship home's card (Spec 2 W9) when Continue or Keep for now could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get dating_errorGeneric;

  /// Spec 2 §3.0: the button that tries a failed Dating read again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get dating_retry;

  /// Spec 2 D0: the save button while every answer is blank and answers are saved; saving blank answers clears them (B3 carry).
  ///
  /// In en, this message translates to:
  /// **'Clear my answers'**
  String get dating_gentleWaitClear;

  /// Spec 2 D0: read out after the answers are cleared.
  ///
  /// In en, this message translates to:
  /// **'Your answers are cleared.'**
  String get dating_gentleWaitCleared;

  /// Spec 2 D0: the server was busy saving or clearing (reason busy); calm, never an error. Your answers stay in the fields. DV reviewer read (W2 gate).
  ///
  /// In en, this message translates to:
  /// **'This is taking a little longer than usual. Your answers are still here, so try again in a moment.'**
  String get dating_gentleWaitBusy;

  /// Spec 2 §3.0: the server was busy on a Dating read; calm, never an error; a Retry button follows. DV reviewer read (W2 gate).
  ///
  /// In en, this message translates to:
  /// **'This is taking a little longer than usual. Try again in a moment.'**
  String get dating_busy;

  /// Spec 2 D0: the server was busy clearing the answers (reason busy); calm, never an error, and never says the answers are kept. DV reviewer read (W2 gate).
  ///
  /// In en, this message translates to:
  /// **'This is taking a little longer than usual. Try clearing again in a moment.'**
  String get dating_gentleWaitClearBusy;

  /// Spec 2 D0: when the relationship ended and when Dating opens, when closing the shared space together can no longer end the wait sooner (the former partner's account is gone, or the person moved on; W2 final review M-4). Both dates in full words (MyDateFormat.toDate). Clinician- and DV-reviewed copy (W2 gate).
  ///
  /// In en, this message translates to:
  /// **'Your relationship on Attune ended on {endDate}. Dating opens for you on {openDate}.'**
  String dating_gentleWaitBodyNoShortcut(String endDate, String openDate);

  /// The Dating lock's PIN screen: asks for the Safety PIN again after the sheet was dismissed (Spec 2 W3a, R-8).
  ///
  /// In en, this message translates to:
  /// **'Enter my PIN'**
  String get dating_unlockButton;

  /// Spec 2 §3.1 state reverify_device, and D0 when the phone isn't trusted (W2 carry M-3).
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you on this phone to see Dating.'**
  String get dating_sectionReverify;

  /// D0, after Save, when the server answers not_eligible (Spec 2 W3a, W2 carry M-3). For the DV reviewer.
  ///
  /// In en, this message translates to:
  /// **'Dating isn\'t available on this account right now, so your answers weren\'t saved.'**
  String get dating_gentleWaitNotEligible;

  /// The UK inside a Dating sentence (Spec 2 §3.10 copy names it in full).
  ///
  /// In en, this message translates to:
  /// **'the United Kingdom'**
  String get dating_countryUk;

  /// An open country with its open regions, e.g. Ghana (Greater Accra and Ashanti) (Spec 2 §3.2 D1 line 7, §3.10).
  ///
  /// In en, this message translates to:
  /// **'{country} ({regions})'**
  String dating_countryWithRegions(String country, String regions);

  /// Spec 2 §3.1 states feature_unavailable and country_closed.
  ///
  /// In en, this message translates to:
  /// **'Dating isn\'t open in {country} yet.'**
  String dating_sectionNotOpen(String country);

  /// Spec 2 §3.1 state region_closed.
  ///
  /// In en, this message translates to:
  /// **'Dating is open in {regions} for now.'**
  String dating_sectionRegionOpenOnly(String regions);

  /// Spec 2 §3.1, §3.10 primary.
  ///
  /// In en, this message translates to:
  /// **'Tell me when it\'s here'**
  String get dating_tellMe;

  /// Spec 2 §3.1, §3.10 region variant.
  ///
  /// In en, this message translates to:
  /// **'Tell me when it\'s open in {region}'**
  String dating_tellMeRegion(String region);

  /// Spec 2 §3.10, after Tell me when it's here. Settings = Dating settings.
  ///
  /// In en, this message translates to:
  /// **'We\'ll let you know. You can turn this off in Settings.'**
  String get dating_tellMeDone;

  /// Cancels Tell me when it's here (Spec 2 W3a). For the DV reviewer.
  ///
  /// In en, this message translates to:
  /// **'Turn this off'**
  String get dating_tellMeOff;

  /// Spec 2 §3.10 title.
  ///
  /// In en, this message translates to:
  /// **'Dating isn\'t open in {country} yet'**
  String dating_notOpenTitle(String country);

  /// Spec 2 §3.10 body; {countries} is built from get_dating_availability (R-36).
  ///
  /// In en, this message translates to:
  /// **'Attune opens Dating one country at a time, so we can keep it safe and well looked after. It\'s open in {countries} now.'**
  String dating_notOpenBody(String countries);

  /// Spec 2 §3.10 region variant title.
  ///
  /// In en, this message translates to:
  /// **'Dating is open in {regions} for now'**
  String dating_notOpenRegionTitle(String regions);

  /// Spec 2 §3.10 region variant body.
  ///
  /// In en, this message translates to:
  /// **'We\'re opening other regions as soon as we can look after them well.'**
  String get dating_notOpenRegionBody;

  /// Spec 2 §3.10 secondary (Dating path only).
  ///
  /// In en, this message translates to:
  /// **'Use Attune just for me'**
  String get dating_justForMe;

  /// Spec 2 §3.1 state not_started.
  ///
  /// In en, this message translates to:
  /// **'Meet a few people a day. Only when it\'s mutual.'**
  String get dating_sectionNotStarted;

  /// Spec 2 §3.1 state setup_in_progress.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up Dating'**
  String get dating_sectionFinish;

  /// Spec 2 §3.1 cool_off/ready, §3.2 D13.
  ///
  /// In en, this message translates to:
  /// **'Your first introductions arrive {date} at {time}.'**
  String dating_sectionFirstDrop(String date, String time);

  /// Spec 2 §3.1 active until W5b's Today (plan R-30). For the DV reviewer.
  ///
  /// In en, this message translates to:
  /// **'Dating is on. Your introductions will show here.'**
  String get dating_sectionActive;

  /// Spec 2 §3.1 state paused.
  ///
  /// In en, this message translates to:
  /// **'Dating is paused. Nobody new sees you.'**
  String get dating_sectionPaused;

  /// Spec 2 §3.1 paused.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get dating_resume;

  /// Paused by the relationship guard; resume isn't offered (plan, carry 9). For the DV reviewer.
  ///
  /// In en, this message translates to:
  /// **'Dating is paused while you have a shared space on Attune.'**
  String get dating_sectionPausedRelationship;

  /// Spec 2 §2.4 kill-switch note (then Why?). For the LGBTQ+ reviewer.
  ///
  /// In en, this message translates to:
  /// **'Introductions between people of the same gender aren\'t available in {country} now. We\'ve removed that choice from your profile.'**
  String dating_sectionSameGenderNote(String country);

  /// Spec 2 §2.4, §3.2 D5/D6 link to the static sheet.
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get dating_why;

  /// Spec 2 §3.2 D5 Why? sheet (static; opening it calls nothing). For the LGBTQ+ reviewer.
  ///
  /// In en, this message translates to:
  /// **'In {country}, relationships between people of the same gender can carry legal risk, and people have been targeted through dating apps, including by people they know. Until we can protect people properly here, Attune only introduces men and women to each other. Nothing you choose here is stored unless you continue. We\'ll look at this again after legal advice and talking with local groups.'**
  String dating_whyBody(String country);

  /// Closes a Dating sheet.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get dating_close;

  /// After the same-gender kill switch: back to D5 (plan). For the LGBTQ+ reviewer.
  ///
  /// In en, this message translates to:
  /// **'Choose again'**
  String get dating_chooseAgain;

  /// Spec 2 §3.1 away.
  ///
  /// In en, this message translates to:
  /// **'Dating is hidden while you\'re away.'**
  String get dating_sectionAway;

  /// Spec 2 §3.1 restricted (plan R-29); See why opens the restricted screen with the category and the date (W7a Task 4). For the DV reviewer.
  ///
  /// In en, this message translates to:
  /// **'Your Dating account is restricted. The rest of Attune works as usual.'**
  String get dating_sectionRestricted;

  /// Spec 2 §3.1 hold (plan R-29); See why opens the restricted screen with the category (W7a Task 4). W7 final client fix (final minor): neutral, the same line as dating_restrictedHoldPlain, because the home read doesn't say where a hold came from and a carried hold may already be decided ('This isn't a decision yet.' dropped). For the DV reviewer.
  ///
  /// In en, this message translates to:
  /// **'Your Dating profile is paused while we look into something.'**
  String get dating_sectionHold;

  /// Spec 2 §3.7 age check copy.
  ///
  /// In en, this message translates to:
  /// **'We need to confirm your age before you can use Dating.'**
  String get dating_sectionAgeReview;

  /// Spec 2 home state unavailable (W2 owner decision 1).
  ///
  /// In en, this message translates to:
  /// **'Dating isn\'t available on this account right now.'**
  String get dating_sectionUnavailable;

  /// Spec 2 §3.15: the locked section's semantic label.
  ///
  /// In en, this message translates to:
  /// **'Dating, locked'**
  String get dating_sectionLockedLabel;

  /// Spec 2 §3.12.
  ///
  /// In en, this message translates to:
  /// **'Dating settings'**
  String get dating_settingsTitle;

  /// Dating settings row while a Tell me request exists (plan). For the DV reviewer.
  ///
  /// In en, this message translates to:
  /// **'Tell me when Dating opens'**
  String get dating_settingsNotice;

  /// Dating settings: the gentle-wait reflection's clear, reachable in any state (W2 carry 5). For the DV reviewer.
  ///
  /// In en, this message translates to:
  /// **'Clear my answers to the three questions'**
  String get dating_settingsClearReflection;

  /// A resume or activation refused with path_not_dating (W2 carry 1).
  ///
  /// In en, this message translates to:
  /// **'Choose Dating in How you use Attune to carry on.'**
  String get dating_errorPathNotDating;

  /// Link to Spec 1's How you use Attune.
  ///
  /// In en, this message translates to:
  /// **'How you use Attune'**
  String get dating_openHowYouUse;

  /// Resume refused (resume_gates_not_met).
  ///
  /// In en, this message translates to:
  /// **'Dating can\'t resume on this account right now.'**
  String get dating_errorResumeGates;

  /// A lifecycle call refused for consent (back to D4).
  ///
  /// In en, this message translates to:
  /// **'Agree to Dating\'s terms again to carry on.'**
  String get dating_errorConsent;

  /// A lifecycle call refused: profile incomplete.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up Dating first.'**
  String get dating_errorIncomplete;

  /// Spec 2 §3.0 rate limit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve done this a lot today. Try again tomorrow.'**
  String get dating_errorRateLimited;

  /// No description provided for @dating_region_gh_af.
  ///
  /// In en, this message translates to:
  /// **'Ahafo'**
  String get dating_region_gh_af;

  /// No description provided for @dating_region_gh_ah.
  ///
  /// In en, this message translates to:
  /// **'Ashanti'**
  String get dating_region_gh_ah;

  /// No description provided for @dating_region_gh_bo.
  ///
  /// In en, this message translates to:
  /// **'Bono'**
  String get dating_region_gh_bo;

  /// No description provided for @dating_region_gh_be.
  ///
  /// In en, this message translates to:
  /// **'Bono East'**
  String get dating_region_gh_be;

  /// No description provided for @dating_region_gh_cp.
  ///
  /// In en, this message translates to:
  /// **'Central'**
  String get dating_region_gh_cp;

  /// No description provided for @dating_region_gh_ep.
  ///
  /// In en, this message translates to:
  /// **'Eastern'**
  String get dating_region_gh_ep;

  /// No description provided for @dating_region_gh_aa.
  ///
  /// In en, this message translates to:
  /// **'Greater Accra'**
  String get dating_region_gh_aa;

  /// No description provided for @dating_region_gh_ne.
  ///
  /// In en, this message translates to:
  /// **'North East'**
  String get dating_region_gh_ne;

  /// No description provided for @dating_region_gh_np.
  ///
  /// In en, this message translates to:
  /// **'Northern'**
  String get dating_region_gh_np;

  /// No description provided for @dating_region_gh_ot.
  ///
  /// In en, this message translates to:
  /// **'Oti'**
  String get dating_region_gh_ot;

  /// No description provided for @dating_region_gh_sv.
  ///
  /// In en, this message translates to:
  /// **'Savannah'**
  String get dating_region_gh_sv;

  /// No description provided for @dating_region_gh_ue.
  ///
  /// In en, this message translates to:
  /// **'Upper East'**
  String get dating_region_gh_ue;

  /// No description provided for @dating_region_gh_uw.
  ///
  /// In en, this message translates to:
  /// **'Upper West'**
  String get dating_region_gh_uw;

  /// No description provided for @dating_region_gh_tv.
  ///
  /// In en, this message translates to:
  /// **'Volta'**
  String get dating_region_gh_tv;

  /// No description provided for @dating_region_gh_wp.
  ///
  /// In en, this message translates to:
  /// **'Western'**
  String get dating_region_gh_wp;

  /// No description provided for @dating_region_gh_wn.
  ///
  /// In en, this message translates to:
  /// **'Western North'**
  String get dating_region_gh_wn;

  /// No description provided for @dating_side_gh_accra.
  ///
  /// In en, this message translates to:
  /// **'Accra'**
  String get dating_side_gh_accra;

  /// No description provided for @dating_side_gh_tema.
  ///
  /// In en, this message translates to:
  /// **'Tema and Ashaiman'**
  String get dating_side_gh_tema;

  /// No description provided for @dating_side_gh_kumasi.
  ///
  /// In en, this message translates to:
  /// **'Kumasi'**
  String get dating_side_gh_kumasi;

  /// No description provided for @dating_side_gh_outside_kumasi.
  ///
  /// In en, this message translates to:
  /// **'Outside Kumasi'**
  String get dating_side_gh_outside_kumasi;

  /// No description provided for @dating_region_gb_tlc.
  ///
  /// In en, this message translates to:
  /// **'North East'**
  String get dating_region_gb_tlc;

  /// No description provided for @dating_region_gb_tld.
  ///
  /// In en, this message translates to:
  /// **'North West'**
  String get dating_region_gb_tld;

  /// No description provided for @dating_region_gb_tle.
  ///
  /// In en, this message translates to:
  /// **'Yorkshire and the Humber'**
  String get dating_region_gb_tle;

  /// No description provided for @dating_region_gb_tlf.
  ///
  /// In en, this message translates to:
  /// **'East Midlands'**
  String get dating_region_gb_tlf;

  /// No description provided for @dating_region_gb_tlg.
  ///
  /// In en, this message translates to:
  /// **'West Midlands'**
  String get dating_region_gb_tlg;

  /// No description provided for @dating_region_gb_tlh.
  ///
  /// In en, this message translates to:
  /// **'East of England'**
  String get dating_region_gb_tlh;

  /// No description provided for @dating_region_gb_tli.
  ///
  /// In en, this message translates to:
  /// **'London'**
  String get dating_region_gb_tli;

  /// No description provided for @dating_region_gb_tlj.
  ///
  /// In en, this message translates to:
  /// **'South East'**
  String get dating_region_gb_tlj;

  /// No description provided for @dating_region_gb_tlk.
  ///
  /// In en, this message translates to:
  /// **'South West'**
  String get dating_region_gb_tlk;

  /// No description provided for @dating_region_gb_tll.
  ///
  /// In en, this message translates to:
  /// **'Wales'**
  String get dating_region_gb_tll;

  /// No description provided for @dating_region_gb_tlm.
  ///
  /// In en, this message translates to:
  /// **'Scotland'**
  String get dating_region_gb_tlm;

  /// No description provided for @dating_region_gb_tln.
  ///
  /// In en, this message translates to:
  /// **'Northern Ireland'**
  String get dating_region_gb_tln;

  /// Tell me when it's here refused by the adult check (not_eligible, T3 M-5; carry B). Calm, never names the feature or blames the person. For the DV reviewer.
  ///
  /// In en, this message translates to:
  /// **'We can\'t set this up on this account.'**
  String get dating_noticeNotEligible;

  /// No description provided for @dating_faith_christian.
  ///
  /// In en, this message translates to:
  /// **'Christian'**
  String get dating_faith_christian;

  /// No description provided for @dating_faith_muslim.
  ///
  /// In en, this message translates to:
  /// **'Muslim'**
  String get dating_faith_muslim;

  /// No description provided for @dating_faith_traditional.
  ///
  /// In en, this message translates to:
  /// **'Traditional'**
  String get dating_faith_traditional;

  /// No description provided for @dating_faith_hindu.
  ///
  /// In en, this message translates to:
  /// **'Hindu'**
  String get dating_faith_hindu;

  /// No description provided for @dating_faith_sikh.
  ///
  /// In en, this message translates to:
  /// **'Sikh'**
  String get dating_faith_sikh;

  /// No description provided for @dating_faith_jewish.
  ///
  /// In en, this message translates to:
  /// **'Jewish'**
  String get dating_faith_jewish;

  /// No description provided for @dating_faith_buddhist.
  ///
  /// In en, this message translates to:
  /// **'Buddhist'**
  String get dating_faith_buddhist;

  /// No description provided for @dating_faith_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get dating_faith_other;

  /// No description provided for @dating_faith_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get dating_faith_none;

  /// No description provided for @dating_faith_prefer_not_to_say.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get dating_faith_prefer_not_to_say;

  /// No description provided for @dating_denomination_catholic.
  ///
  /// In en, this message translates to:
  /// **'Catholic'**
  String get dating_denomination_catholic;

  /// No description provided for @dating_denomination_anglican.
  ///
  /// In en, this message translates to:
  /// **'Anglican'**
  String get dating_denomination_anglican;

  /// No description provided for @dating_denomination_methodist.
  ///
  /// In en, this message translates to:
  /// **'Methodist'**
  String get dating_denomination_methodist;

  /// No description provided for @dating_denomination_presbyterian.
  ///
  /// In en, this message translates to:
  /// **'Presbyterian'**
  String get dating_denomination_presbyterian;

  /// No description provided for @dating_denomination_pentecostal_charismatic.
  ///
  /// In en, this message translates to:
  /// **'Pentecostal or Charismatic'**
  String get dating_denomination_pentecostal_charismatic;

  /// No description provided for @dating_denomination_seventh_day_adventist.
  ///
  /// In en, this message translates to:
  /// **'Seventh-day Adventist'**
  String get dating_denomination_seventh_day_adventist;

  /// No description provided for @dating_denomination_other_christian.
  ///
  /// In en, this message translates to:
  /// **'Other Christian'**
  String get dating_denomination_other_christian;

  /// No description provided for @dating_denomination_church_of_england_anglican.
  ///
  /// In en, this message translates to:
  /// **'Church of England or Anglican'**
  String get dating_denomination_church_of_england_anglican;

  /// No description provided for @dating_denomination_orthodox.
  ///
  /// In en, this message translates to:
  /// **'Orthodox'**
  String get dating_denomination_orthodox;

  /// Spec 2 §3.0 progress.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String dating_stepOf(int n, int total);

  /// Spec 2 §3.0: bottom-left where allowed.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get dating_skip;

  /// A setup step's primary.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get dating_continue;

  /// Spec 2 §3.15 D5: a modified-client refusal.
  ///
  /// In en, this message translates to:
  /// **'This choice isn\'t available here.'**
  String get dating_notAvailableHere;

  /// Spec 2 §3.2 D10 contact filter (also D5's own words).
  ///
  /// In en, this message translates to:
  /// **'Contact details can\'t go on your profile. You can swap them in a chat when you\'re both ready.'**
  String get dating_contactFilter;

  /// Spec 2 §3.2 D10 kindness filter.
  ///
  /// In en, this message translates to:
  /// **'Please rephrase this so it\'s kind to everyone.'**
  String get dating_kindnessFilter;

  /// D3 refused: country_change_limited (plan; §3.2 D3 rule).
  ///
  /// In en, this message translates to:
  /// **'You can change your Dating country once every 30 days.'**
  String get dating_countryChangeLimited;

  /// Spec 2 §3.2 D1.
  ///
  /// In en, this message translates to:
  /// **'How Dating works'**
  String get dating_howTitle;

  /// D1 item 1.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 introductions a day, at a time you choose.'**
  String get dating_how1;

  /// D1 item 2.
  ///
  /// In en, this message translates to:
  /// **'Saying \'Interested\' is private. You only match when you\'re both interested.'**
  String get dating_how2;

  /// D1 item 3.
  ///
  /// In en, this message translates to:
  /// **'Dating chats are separate from the rest of Attune. Phone numbers stay hidden until you both choose to swap.'**
  String get dating_how3;

  /// D1 item 4 (also D11's shell until W4a).
  ///
  /// In en, this message translates to:
  /// **'Before your first introduction, a short video selfie checks your age and that your photos are you. The video is deleted straight away.'**
  String get dating_how4;

  /// D1 item 5.
  ///
  /// In en, this message translates to:
  /// **'You\'ll add at least 2 photos and answer 2 short questions.'**
  String get dating_how5;

  /// D1 item 6; {date} in full words.
  ///
  /// In en, this message translates to:
  /// **'Your first introductions can arrive from {date}.'**
  String dating_how6(String date);

  /// D1 item 7, built from get_dating_availability.
  ///
  /// In en, this message translates to:
  /// **'Dating is open in {countries}.'**
  String dating_how7(String countries);

  /// D1 item 8 (measured on the W10 device matrix).
  ///
  /// In en, this message translates to:
  /// **'Setting up uses about 15 MB of data, mostly for the video check.'**
  String get dating_how8;

  /// D1 tertiary.
  ///
  /// In en, this message translates to:
  /// **'Set up later'**
  String get dating_setUpLater;

  /// D1 snackbar after Not ready? (with Undo).
  ///
  /// In en, this message translates to:
  /// **'You\'re on \'Just for me\'.'**
  String get dating_justMeDone;

  /// Undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get dating_undo;

  /// Spec 2 §3.2 D2.
  ///
  /// In en, this message translates to:
  /// **'What are you looking for?'**
  String get dating_lookingTitle;

  /// No description provided for @dating_intentMarriage.
  ///
  /// In en, this message translates to:
  /// **'Marriage'**
  String get dating_intentMarriage;

  /// No description provided for @dating_intentCommitted.
  ///
  /// In en, this message translates to:
  /// **'A committed relationship'**
  String get dating_intentCommitted;

  /// No description provided for @dating_intentCompanionship.
  ///
  /// In en, this message translates to:
  /// **'Companionship, at my own pace'**
  String get dating_intentCompanionship;

  /// No description provided for @dating_intentNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure yet'**
  String get dating_intentNotSure;

  /// No description provided for @dating_timelineQ.
  ///
  /// In en, this message translates to:
  /// **'When would you like to marry?'**
  String get dating_timelineQ;

  /// No description provided for @dating_timelineSoon.
  ///
  /// In en, this message translates to:
  /// **'In the next year or two'**
  String get dating_timelineSoon;

  /// No description provided for @dating_timelineFew.
  ///
  /// In en, this message translates to:
  /// **'In a few years'**
  String get dating_timelineFew;

  /// No description provided for @dating_timelineNone.
  ///
  /// In en, this message translates to:
  /// **'No set time'**
  String get dating_timelineNone;

  /// No description provided for @dating_timelineShow.
  ///
  /// In en, this message translates to:
  /// **'Show this on my profile'**
  String get dating_timelineShow;

  /// D2 attestation (cultural reviewer, W3 gate).
  ///
  /// In en, this message translates to:
  /// **'I\'m not married in any form (customary, religious or civil), I\'m not separated from a spouse, and I\'m not in a relationship.'**
  String get dating_attestation;

  /// No description provided for @dating_attestationHelper.
  ///
  /// In en, this message translates to:
  /// **'Dating on Attune is for people who are free to start a relationship.'**
  String get dating_attestationHelper;

  /// No description provided for @dating_attestationError.
  ///
  /// In en, this message translates to:
  /// **'Please confirm you\'re free to start a relationship.'**
  String get dating_attestationError;

  /// No description provided for @dating_separatedLink.
  ///
  /// In en, this message translates to:
  /// **'I\'m separated but not divorced'**
  String get dating_separatedLink;

  /// No description provided for @dating_separatedSheet.
  ///
  /// In en, this message translates to:
  /// **'Dating isn\'t open to you yet. Once your divorce is final, you\'re welcome here. Attune just for me is open to you now.'**
  String get dating_separatedSheet;

  /// No description provided for @dating_marriedBefore.
  ///
  /// In en, this message translates to:
  /// **'Married before? (optional)'**
  String get dating_marriedBefore;

  /// No description provided for @dating_maritalNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get dating_maritalNever;

  /// No description provided for @dating_maritalDivorced.
  ///
  /// In en, this message translates to:
  /// **'Divorced'**
  String get dating_maritalDivorced;

  /// No description provided for @dating_maritalWidowed.
  ///
  /// In en, this message translates to:
  /// **'Widowed'**
  String get dating_maritalWidowed;

  /// No description provided for @dating_maritalShow.
  ///
  /// In en, this message translates to:
  /// **'Show on my profile'**
  String get dating_maritalShow;

  /// Spec 2 §3.2 D3.
  ///
  /// In en, this message translates to:
  /// **'Where are you?'**
  String get dating_whereTitle;

  /// No description provided for @dating_countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get dating_countryLabel;

  /// No description provided for @dating_regionLabel.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get dating_regionLabel;

  /// No description provided for @dating_countryNotListed.
  ///
  /// In en, this message translates to:
  /// **'My country isn\'t listed'**
  String get dating_countryNotListed;

  /// D3 closed region, inline.
  ///
  /// In en, this message translates to:
  /// **'Dating is open in {regions} for now. We\'re opening other regions as soon as we can look after them well.'**
  String dating_regionClosed(String regions);

  /// D3 side.
  ///
  /// In en, this message translates to:
  /// **'Which side of {region}? (optional)'**
  String dating_sideLabel(String region);

  /// D3: no side chosen (plan).
  ///
  /// In en, this message translates to:
  /// **'Either side'**
  String get dating_sideEither;

  /// No description provided for @dating_scopeQ.
  ///
  /// In en, this message translates to:
  /// **'How far would you like to meet people?'**
  String get dating_scopeQ;

  /// No description provided for @dating_scopeSide.
  ///
  /// In en, this message translates to:
  /// **'My side'**
  String get dating_scopeSide;

  /// No description provided for @dating_scopeRegion.
  ///
  /// In en, this message translates to:
  /// **'My region'**
  String get dating_scopeRegion;

  /// D3 scope.
  ///
  /// In en, this message translates to:
  /// **'Anywhere in {country}'**
  String dating_scopeCountry(String country);

  /// No description provided for @dating_abroadRow.
  ///
  /// In en, this message translates to:
  /// **'Also open to people in other countries'**
  String get dating_abroadRow;

  /// No description provided for @dating_abroadDisabled.
  ///
  /// In en, this message translates to:
  /// **'Available once you\'re verified and your account is 14 days old.'**
  String get dating_abroadDisabled;

  /// No description provided for @dating_whereHelper.
  ///
  /// In en, this message translates to:
  /// **'We never use your exact location. Others see your region only.'**
  String get dating_whereHelper;

  /// A searchable picker's field (plan).
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get dating_search;

  /// A picker row with nothing chosen yet (plan).
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get dating_choose;

  /// Spec 2 §3.2 D4.
  ///
  /// In en, this message translates to:
  /// **'Your answers stay private'**
  String get dating_privacyTitle;

  /// No description provided for @dating_privacyWhyHead.
  ///
  /// In en, this message translates to:
  /// **'Why we ask'**
  String get dating_privacyWhyHead;

  /// No description provided for @dating_privacyWhoHead.
  ///
  /// In en, this message translates to:
  /// **'Who sees what'**
  String get dating_privacyWhoHead;

  /// No description provided for @dating_privacyNeverHead.
  ///
  /// In en, this message translates to:
  /// **'What we never do'**
  String get dating_privacyNeverHead;

  /// No description provided for @dating_privacyProtectedHead.
  ///
  /// In en, this message translates to:
  /// **'How it\'s protected'**
  String get dating_privacyProtectedHead;

  /// No description provided for @dating_privacyLeavingHead.
  ///
  /// In en, this message translates to:
  /// **'Leaving'**
  String get dating_privacyLeavingHead;

  /// No description provided for @dating_privacyWhy.
  ///
  /// In en, this message translates to:
  /// **'The next questions are about you and who you\'d like to meet. We use your answers only to introduce you to people who\'d like to meet you too.'**
  String get dating_privacyWhy;

  /// No description provided for @dating_privacyWho.
  ///
  /// In en, this message translates to:
  /// **'Nobody ever sees who you\'d like to meet. Your gender, faith and marriage history appear on your profile only if you choose. We never collect your exact location.'**
  String get dating_privacyWho;

  /// No description provided for @dating_privacyNever.
  ///
  /// In en, this message translates to:
  /// **'Nothing from your journal, quizzes or Healing is used to introduce you. Your answers are never used for ads, never sold, and never read by AI.'**
  String get dating_privacyNever;

  /// No description provided for @dating_privacyProtected.
  ///
  /// In en, this message translates to:
  /// **'These answers are stored encrypted. The people who review reports can\'t see them.'**
  String get dating_privacyProtected;

  /// No description provided for @dating_privacyLeaving.
  ///
  /// In en, this message translates to:
  /// **'You can leave Dating at any time, and these answers are deleted.'**
  String get dating_privacyLeaving;

  /// No description provided for @dating_privacyConsent.
  ///
  /// In en, this message translates to:
  /// **'I agree that Attune can use my answers about my gender and who I\'d like to meet to introduce me.'**
  String get dating_privacyConsent;

  /// No description provided for @dating_datingTerms.
  ///
  /// In en, this message translates to:
  /// **'Dating terms'**
  String get dating_datingTerms;

  /// No description provided for @dating_privacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get dating_privacyNotice;

  /// No description provided for @dating_agreeContinue.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get dating_agreeContinue;

  /// Spec 2 §3.2 D5 (LGBTQ+ reviewer, W3 gate).
  ///
  /// In en, this message translates to:
  /// **'Which best describes you?'**
  String get dating_youTitle;

  /// No description provided for @dating_identityWoman.
  ///
  /// In en, this message translates to:
  /// **'Woman'**
  String get dating_identityWoman;

  /// No description provided for @dating_identityMan.
  ///
  /// In en, this message translates to:
  /// **'Man'**
  String get dating_identityMan;

  /// No description provided for @dating_identityNonBinary.
  ///
  /// In en, this message translates to:
  /// **'Non-binary'**
  String get dating_identityNonBinary;

  /// No description provided for @dating_moreSpecific.
  ///
  /// In en, this message translates to:
  /// **'Add something more specific'**
  String get dating_moreSpecific;

  /// No description provided for @dating_specificTransWoman.
  ///
  /// In en, this message translates to:
  /// **'Trans woman'**
  String get dating_specificTransWoman;

  /// No description provided for @dating_specificTransMan.
  ///
  /// In en, this message translates to:
  /// **'Trans man'**
  String get dating_specificTransMan;

  /// No description provided for @dating_specificGenderfluid.
  ///
  /// In en, this message translates to:
  /// **'Genderfluid'**
  String get dating_specificGenderfluid;

  /// No description provided for @dating_specificGenderqueer.
  ///
  /// In en, this message translates to:
  /// **'Genderqueer'**
  String get dating_specificGenderqueer;

  /// No description provided for @dating_specificAgender.
  ///
  /// In en, this message translates to:
  /// **'Agender'**
  String get dating_specificAgender;

  /// No description provided for @dating_specificIntersex.
  ///
  /// In en, this message translates to:
  /// **'Intersex'**
  String get dating_specificIntersex;

  /// No description provided for @dating_specificOwnWords.
  ///
  /// In en, this message translates to:
  /// **'In my own words'**
  String get dating_specificOwnWords;

  /// D5 own words, refused (plan).
  ///
  /// In en, this message translates to:
  /// **'Use letters, spaces and hyphens only, up to 30.'**
  String get dating_specificInvalid;

  /// No description provided for @dating_nbPoolsQ.
  ///
  /// In en, this message translates to:
  /// **'Should we also introduce you to people looking for:'**
  String get dating_nbPoolsQ;

  /// No description provided for @dating_poolWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get dating_poolWomen;

  /// No description provided for @dating_poolMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get dating_poolMen;

  /// No description provided for @dating_nbPoolsHelper.
  ///
  /// In en, this message translates to:
  /// **'People open to everyone can always be introduced to you.'**
  String get dating_nbPoolsHelper;

  /// No description provided for @dating_pronouns.
  ///
  /// In en, this message translates to:
  /// **'Pronouns (optional)'**
  String get dating_pronouns;

  /// No description provided for @dating_genderShow.
  ///
  /// In en, this message translates to:
  /// **'Show my gender on my profile'**
  String get dating_genderShow;

  /// No description provided for @dating_youHelper.
  ///
  /// In en, this message translates to:
  /// **'We use this only to introduce you to people who want to meet someone like you.'**
  String get dating_youHelper;

  /// D5 off-country, read before the options (LGBTQ+ reviewer).
  ///
  /// In en, this message translates to:
  /// **'In {country}, Dating introduces men and women to each other for now. If neither of these fits you, Dating can\'t introduce you safely here yet.'**
  String dating_offCountryLine(String country);

  /// D5 off-country link to support_resources (lgbtq_legal, crisis).
  ///
  /// In en, this message translates to:
  /// **'Support for you'**
  String get dating_supportForYou;

  /// Spec 2 §3.2 D6.
  ///
  /// In en, this message translates to:
  /// **'Who would you like to meet?'**
  String get dating_meetTitle;

  /// No description provided for @dating_seekMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get dating_seekMen;

  /// No description provided for @dating_seekWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get dating_seekWomen;

  /// No description provided for @dating_seekEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get dating_seekEveryone;

  /// No description provided for @dating_meetPrivate.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this. It\'s never on your profile.'**
  String get dating_meetPrivate;

  /// No description provided for @dating_offMeetMen.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be introduced to men.'**
  String get dating_offMeetMen;

  /// No description provided for @dating_offMeetWomen.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be introduced to women.'**
  String get dating_offMeetWomen;

  /// D6 off-country (LGBTQ+ reviewer).
  ///
  /// In en, this message translates to:
  /// **'In {country}, Attune introduces men and women to each other for now.'**
  String dating_offMeetLine(String country);

  /// D6.
  ///
  /// In en, this message translates to:
  /// **'Ages {min} to {max}'**
  String dating_ages(int min, int max);

  /// D6 slider semantics.
  ///
  /// In en, this message translates to:
  /// **'Youngest {age}'**
  String dating_agesYoungest(int age);

  /// D6 slider semantics.
  ///
  /// In en, this message translates to:
  /// **'Oldest {age}'**
  String dating_agesOldest(int age);

  /// D6 country note (LGBTQ+ reviewer).
  ///
  /// In en, this message translates to:
  /// **'Before you save this'**
  String get dating_noteTitle;

  /// D6 note, phone variant (R-18).
  ///
  /// In en, this message translates to:
  /// **'Your phone number is from {country}, where relationships between people of the same gender can carry legal risk, and people have been targeted through dating apps, including by people they know.'**
  String dating_notePhone(String country);

  /// No description provided for @dating_noteThen.
  ///
  /// In en, this message translates to:
  /// **'Attune never shows who you\'d like to meet, never shows distance, and keeps Dating out of your notifications. You can also set a PIN, use a plain app icon, and leave Dating at any time to delete these answers.'**
  String get dating_noteThen;

  /// No description provided for @dating_noteSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get dating_noteSave;

  /// No description provided for @dating_noteSetPin.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN first'**
  String get dating_noteSetPin;

  /// No description provided for @dating_noteBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get dating_noteBack;

  /// Spec 2 §3.2 D7.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get dating_childrenTitle;

  /// No description provided for @dating_childrenHaveQ.
  ///
  /// In en, this message translates to:
  /// **'Do you have children?'**
  String get dating_childrenHaveQ;

  /// No description provided for @dating_yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get dating_yes;

  /// No description provided for @dating_no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get dating_no;

  /// No description provided for @dating_childrenWantQ.
  ///
  /// In en, this message translates to:
  /// **'Do you want children (or more children)?'**
  String get dating_childrenWantQ;

  /// No description provided for @dating_openToIt.
  ///
  /// In en, this message translates to:
  /// **'Open to it'**
  String get dating_openToIt;

  /// No description provided for @dating_childrenMustMatch.
  ///
  /// In en, this message translates to:
  /// **'Only introduce me to people whose answer fits mine'**
  String get dating_childrenMustMatch;

  /// No description provided for @dating_childrenExcludeParents.
  ///
  /// In en, this message translates to:
  /// **'I\'d rather not meet people who have children'**
  String get dating_childrenExcludeParents;

  /// No description provided for @dating_childrenHelper.
  ///
  /// In en, this message translates to:
  /// **'We never ask for your children\'s names or ages, and photos with children can\'t be used.'**
  String get dating_childrenHelper;

  /// Spec 2 §3.2 D8 (cultural reviewer for the lists).
  ///
  /// In en, this message translates to:
  /// **'Faith'**
  String get dating_faithTitle;

  /// No description provided for @dating_optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get dating_optional;

  /// No description provided for @dating_denomination.
  ///
  /// In en, this message translates to:
  /// **'Denomination (optional)'**
  String get dating_denomination;

  /// No description provided for @dating_importanceQ.
  ///
  /// In en, this message translates to:
  /// **'How much does sharing a faith matter to you?'**
  String get dating_importanceQ;

  /// No description provided for @dating_importanceNo.
  ///
  /// In en, this message translates to:
  /// **'It doesn\'t matter'**
  String get dating_importanceNo;

  /// No description provided for @dating_importanceNice.
  ///
  /// In en, this message translates to:
  /// **'Nice if we share'**
  String get dating_importanceNice;

  /// No description provided for @dating_importanceMust.
  ///
  /// In en, this message translates to:
  /// **'We must share it'**
  String get dating_importanceMust;

  /// No description provided for @dating_faithShow.
  ///
  /// In en, this message translates to:
  /// **'Show my faith on my profile'**
  String get dating_faithShow;

  /// No description provided for @dating_faithConsent.
  ///
  /// In en, this message translates to:
  /// **'Faith is sensitive information. I agree that Attune can use it to introduce me.'**
  String get dating_faithConsent;

  /// D8: Continue with a faith but no consent (plan).
  ///
  /// In en, this message translates to:
  /// **'Please agree, or choose Skip.'**
  String get dating_faithConsentError;

  /// D6 slider semantics label; the age is its value (plan, T7 fix 1 M-2).
  ///
  /// In en, this message translates to:
  /// **'Youngest'**
  String get dating_agesYoungestLabel;

  /// D6 slider semantics label; the age is its value (plan, T7 fix 1 M-2).
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get dating_agesOldestLabel;

  /// Spec 2 §3.2 D9.
  ///
  /// In en, this message translates to:
  /// **'Add your photos'**
  String get dating_photosTitle;

  /// No description provided for @dating_photosBody.
  ///
  /// In en, this message translates to:
  /// **'Add 2 to 6 photos. Clear, recent photos of just you work best.'**
  String get dating_photosBody;

  /// No description provided for @dating_photoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get dating_photoAdd;

  /// D9 progress in words (R-22).
  ///
  /// In en, this message translates to:
  /// **'Preparing photo {n}…'**
  String dating_photoPreparing(int n);

  /// D9 progress in words (R-22).
  ///
  /// In en, this message translates to:
  /// **'Uploading photo {n}…'**
  String dating_photoUploading(int n);

  /// No description provided for @dating_photoChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get dating_photoChecking;

  /// No description provided for @dating_photoReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get dating_photoReady;

  /// No description provided for @dating_photoReview.
  ///
  /// In en, this message translates to:
  /// **'Needs a person to check it. That usually takes less than a day.'**
  String get dating_photoReview;

  /// D9 rejection.
  ///
  /// In en, this message translates to:
  /// **'Photo {n}: we couldn\'t see your face clearly.'**
  String dating_photoFaceUnclear(int n);

  /// D9 rejection.
  ///
  /// In en, this message translates to:
  /// **'Photo {n} is too small.'**
  String dating_photoTooSmall(int n);

  /// D9 rejection (then Crop).
  ///
  /// In en, this message translates to:
  /// **'Photo {n}: photos with children can\'t be used on Dating. Crop to just you?'**
  String dating_photoChild(int n);

  /// No description provided for @dating_photoCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get dating_photoCrop;

  /// D9 rejection (unsafe, and a CSAM hit, never named).
  ///
  /// In en, this message translates to:
  /// **'Photo {n} can\'t be used.'**
  String dating_photoCantUse(int n);

  /// D9: the upload failed (plan).
  ///
  /// In en, this message translates to:
  /// **'Photo {n} didn\'t upload. Try again.'**
  String dating_photoFailed(int n);

  /// D9 slot semantics.
  ///
  /// In en, this message translates to:
  /// **'Photo {n} of 6, {state}'**
  String dating_photoSlot(int n, String state);

  /// No description provided for @dating_photoMoveEarlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get dating_photoMoveEarlier;

  /// No description provided for @dating_photoMoveLater.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get dating_photoMoveLater;

  /// No description provided for @dating_photoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get dating_photoRemove;

  /// D9 slot action (plan).
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get dating_photoReplace;

  /// D9 caption action (plan; 09 P12).
  ///
  /// In en, this message translates to:
  /// **'Add a caption (only you see it)'**
  String get dating_photoCaption;

  /// D9 caption field (plan).
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get dating_photoCaptionLabel;

  /// D9 caption sheet (plan).
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get dating_photoSave;

  /// No description provided for @dating_photosAfterMutual.
  ///
  /// In en, this message translates to:
  /// **'Show my photos only after we\'re both interested'**
  String get dating_photosAfterMutual;

  /// D9 toggle before account day 30.
  ///
  /// In en, this message translates to:
  /// **'Available from {date}. New accounts show their photos for the first 30 days, which helps stop fake profiles.'**
  String dating_photosAfterMutualFrom(String date);

  /// No description provided for @dating_photosData.
  ///
  /// In en, this message translates to:
  /// **'Each photo uses about 300 KB.'**
  String get dating_photosData;

  /// No description provided for @dating_photosOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Add photos when you\'re connected.'**
  String get dating_photosOffline;

  /// Spec 2 §3.2 D10.
  ///
  /// In en, this message translates to:
  /// **'A little about you'**
  String get dating_promptsTitle;

  /// No description provided for @dating_promptsBody.
  ///
  /// In en, this message translates to:
  /// **'Answer 2 of these. Short is fine.'**
  String get dating_promptsBody;

  /// No description provided for @dating_prompt_perfect_sunday.
  ///
  /// In en, this message translates to:
  /// **'A perfect Sunday for me looks like…'**
  String get dating_prompt_perfect_sunday;

  /// No description provided for @dating_prompt_feel_at_home.
  ///
  /// In en, this message translates to:
  /// **'I feel most at home when…'**
  String get dating_prompt_feel_at_home;

  /// No description provided for @dating_prompt_friends_say.
  ///
  /// In en, this message translates to:
  /// **'My friends would say I\'m…'**
  String get dating_prompt_friends_say;

  /// No description provided for @dating_prompt_looking_for.
  ///
  /// In en, this message translates to:
  /// **'I\'m looking for someone who…'**
  String get dating_prompt_looking_for;

  /// No description provided for @dating_prompt_small_thing.
  ///
  /// In en, this message translates to:
  /// **'A small thing that makes my day…'**
  String get dating_prompt_small_thing;

  /// No description provided for @dating_prompt_win_me_over.
  ///
  /// In en, this message translates to:
  /// **'The way to win me over is…'**
  String get dating_prompt_win_me_over;

  /// No description provided for @dating_prompt_learning_to.
  ///
  /// In en, this message translates to:
  /// **'I\'m learning to…'**
  String get dating_prompt_learning_to;

  /// No description provided for @dating_prompt_family_describe.
  ///
  /// In en, this message translates to:
  /// **'My family would describe me as…'**
  String get dating_prompt_family_describe;

  /// No description provided for @dating_prompt_place_love.
  ///
  /// In en, this message translates to:
  /// **'A kind of place I love spending time…'**
  String get dating_prompt_place_love;

  /// No description provided for @dating_prompt_ask_me_about.
  ///
  /// In en, this message translates to:
  /// **'Ask me about…'**
  String get dating_prompt_ask_me_about;

  /// D10 length (plan).
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters.'**
  String get dating_promptTooShort;

  /// D9: the system picker refused or failed (plan, T10 fix 1 I-3).
  ///
  /// In en, this message translates to:
  /// **'Photo {n}: your photos couldn\'t be opened. Check that Attune can use them in Settings, then try again.'**
  String dating_photoPickFailed(int n);

  /// D9: the cropper failed (plan, T10 fix 1 I-3).
  ///
  /// In en, this message translates to:
  /// **'Photo {n} couldn\'t be cropped. Try again.'**
  String dating_photoCropFailed(int n);

  /// D9 caption / D10 answer: a character the server refuses, e.g. a joined emoji (plan, T10 fix 1 I-2).
  ///
  /// In en, this message translates to:
  /// **'Some emoji and symbols can\'t be used here. Try taking them out.'**
  String get dating_textInvisible;

  /// D10: an answer with no letter or number (plan, T10 fix 1 I-2).
  ///
  /// In en, this message translates to:
  /// **'Add a few words, not just emoji or symbols.'**
  String get dating_promptNeedsWords;

  /// Spec 2 §3.2 D11 / §3.3.2: D11's title (W4a flow).
  ///
  /// In en, this message translates to:
  /// **'Verify it\'s you'**
  String get dating_verifyTitle;

  /// No description provided for @dating_verifyBody.
  ///
  /// In en, this message translates to:
  /// **'A short video selfie checks that you\'re a real person, that your photos are you, and that you\'re over 18. The video is deleted at once. We keep only whether it passed.'**
  String get dating_verifyBody;

  /// Spec 2 §3.2 D12.
  ///
  /// In en, this message translates to:
  /// **'This is what others see'**
  String get dating_previewTitle;

  /// No description provided for @dating_previewNever.
  ///
  /// In en, this message translates to:
  /// **'Never shown: who you\'d like to meet, your exact location, your date of birth.'**
  String get dating_previewNever;

  /// D12: the preview read failed (plan).
  ///
  /// In en, this message translates to:
  /// **'Your preview can\'t be shown right now.'**
  String get dating_previewUnavailable;

  /// Retry (plan).
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get dating_tryAgain;

  /// No description provided for @dating_nameLabel.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get dating_nameLabel;

  /// No description provided for @dating_nameHelper.
  ///
  /// In en, this message translates to:
  /// **'Use your first name or what friends call you.'**
  String get dating_nameHelper;

  /// D12 first-name length (plan).
  ///
  /// In en, this message translates to:
  /// **'Use 1 to 30 characters.'**
  String get dating_nameInvalid;

  /// Save (plan).
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get dating_save;

  /// D12 per-section edit links (plan; §3.2 D12 'Edit links: per section').
  ///
  /// In en, this message translates to:
  /// **'Edit first name'**
  String get dating_editName;

  /// No description provided for @dating_editLooking.
  ///
  /// In en, this message translates to:
  /// **'Edit what you\'re looking for'**
  String get dating_editLooking;

  /// No description provided for @dating_editWhere.
  ///
  /// In en, this message translates to:
  /// **'Edit where you are'**
  String get dating_editWhere;

  /// No description provided for @dating_editPrompts.
  ///
  /// In en, this message translates to:
  /// **'Edit your answers'**
  String get dating_editPrompts;

  /// No description provided for @dating_editChildren.
  ///
  /// In en, this message translates to:
  /// **'Edit children'**
  String get dating_editChildren;

  /// No description provided for @dating_editAbout.
  ///
  /// In en, this message translates to:
  /// **'Edit what you show about yourself'**
  String get dating_editAbout;

  /// No description provided for @dating_editPhotos.
  ///
  /// In en, this message translates to:
  /// **'Edit photos'**
  String get dating_editPhotos;

  /// No description provided for @dating_pushDigest.
  ///
  /// In en, this message translates to:
  /// **'Tell me about new introductions and matches, at most once a day.'**
  String get dating_pushDigest;

  /// No description provided for @dating_pushTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get dating_pushTurnOn;

  /// D12 after Turn on (plan).
  ///
  /// In en, this message translates to:
  /// **'We\'ll tell you about new introductions and matches, at most once a day.'**
  String get dating_pushDigestOn;

  /// No description provided for @dating_pushMessages.
  ///
  /// In en, this message translates to:
  /// **'Tell me when someone messages me'**
  String get dating_pushMessages;

  /// §3.4 card heading.
  ///
  /// In en, this message translates to:
  /// **'{name}, {age}'**
  String dating_cardHeading(String name, int age);

  /// §3.4 intention, timeline hidden (plan).
  ///
  /// In en, this message translates to:
  /// **'Looking for marriage'**
  String get dating_cardMarriage;

  /// No description provided for @dating_cardMarriageSoon.
  ///
  /// In en, this message translates to:
  /// **'Looking for marriage, in the next year or two'**
  String get dating_cardMarriageSoon;

  /// §3.4 intention with D2's 'In a few years' (plan; cultural reviewer).
  ///
  /// In en, this message translates to:
  /// **'Looking for marriage, in a few years'**
  String get dating_cardMarriageFew;

  /// §3.4 intention with D2's 'No set time' (plan; cultural reviewer).
  ///
  /// In en, this message translates to:
  /// **'Looking for marriage, with no set time'**
  String get dating_cardMarriageNone;

  /// No description provided for @dating_cardCommitted.
  ///
  /// In en, this message translates to:
  /// **'Looking for a committed relationship'**
  String get dating_cardCommitted;

  /// No description provided for @dating_cardCompanionship.
  ///
  /// In en, this message translates to:
  /// **'Looking for companionship, at a comfortable pace'**
  String get dating_cardCompanionship;

  /// No description provided for @dating_cardNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure yet'**
  String get dating_cardNotSure;

  /// No description provided for @dating_cardHasChildren.
  ///
  /// In en, this message translates to:
  /// **'Has children'**
  String get dating_cardHasChildren;

  /// No description provided for @dating_cardNoChildren.
  ///
  /// In en, this message translates to:
  /// **'No children'**
  String get dating_cardNoChildren;

  /// No description provided for @dating_cardWantsChildren.
  ///
  /// In en, this message translates to:
  /// **'Wants children'**
  String get dating_cardWantsChildren;

  /// No description provided for @dating_cardNoWantChildren.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t want children'**
  String get dating_cardNoWantChildren;

  /// No description provided for @dating_cardOpenChildren.
  ///
  /// In en, this message translates to:
  /// **'Open to children'**
  String get dating_cardOpenChildren;

  /// No description provided for @dating_cardPhotosLater.
  ///
  /// In en, this message translates to:
  /// **'Photos appear after you\'re both interested.'**
  String get dating_cardPhotosLater;

  /// No description provided for @dating_cardShowPhotos.
  ///
  /// In en, this message translates to:
  /// **'Show photos (about 1 MB)'**
  String get dating_cardShowPhotos;

  /// §3.4 carousel semantics (plan).
  ///
  /// In en, this message translates to:
  /// **'Photo {n} of {count}'**
  String dating_cardPhoto(int n, int count);

  /// Spec 2 §3.2 D13.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set'**
  String get dating_readyTitle;

  /// D13.
  ///
  /// In en, this message translates to:
  /// **'Your first introductions arrive {date} at {time}.'**
  String dating_readyFirst(String date, String time);

  /// No description provided for @dating_readyChangeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get dating_readyChangeTime;

  /// No description provided for @dating_readyTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a time when you have a few quiet minutes.'**
  String get dating_readyTimeTitle;

  /// D13 heading (plan).
  ///
  /// In en, this message translates to:
  /// **'While you wait'**
  String get dating_readyWhile;

  /// No description provided for @dating_readyJournal.
  ///
  /// In en, this message translates to:
  /// **'Write in your journal'**
  String get dating_readyJournal;

  /// No description provided for @dating_readySharedQ.
  ///
  /// In en, this message translates to:
  /// **'Does anyone else use this phone?'**
  String get dating_readySharedQ;

  /// No description provided for @dating_readyLock.
  ///
  /// In en, this message translates to:
  /// **'Lock Dating with your PIN'**
  String get dating_readyLock;

  /// No description provided for @dating_readyEveryOpen.
  ///
  /// In en, this message translates to:
  /// **'Ask for my PIN every time Attune opens'**
  String get dating_readyEveryOpen;

  /// No description provided for @dating_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dating_done;

  /// D13: activation refused while a check is outstanding (R-33: stays true with W4a's check; links to D11).
  ///
  /// In en, this message translates to:
  /// **'We still need to check it\'s you before introductions start.'**
  String get dating_readyGates;

  /// D12 edit link beside the faith line (T11 fix 1, I-2; plan copy).
  ///
  /// In en, this message translates to:
  /// **'Edit faith'**
  String get dating_editFaith;

  /// D12 edit link beside Widowed / Divorced, opens D2 (T11 fix 1, I-2; plan copy).
  ///
  /// In en, this message translates to:
  /// **'Edit marital status'**
  String get dating_editMarital;

  /// §3.4: the card's photos announced as one group (T11 fix 1, M-6).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String dating_cardPhotos(int count);

  /// Spec 2 §3.12 row.
  ///
  /// In en, this message translates to:
  /// **'Introduction time'**
  String get dating_settingsTime;

  /// No description provided for @dating_settingsWho.
  ///
  /// In en, this message translates to:
  /// **'Who I\'d like to meet'**
  String get dating_settingsWho;

  /// No description provided for @dating_settingsAges.
  ///
  /// In en, this message translates to:
  /// **'Ages'**
  String get dating_settingsAges;

  /// §3.12 Ages row value (plan).
  ///
  /// In en, this message translates to:
  /// **'{min} to {max}'**
  String dating_settingsAgesValue(int min, int max);

  /// No description provided for @dating_settingsHowFar.
  ///
  /// In en, this message translates to:
  /// **'How far'**
  String get dating_settingsHowFar;

  /// No description provided for @dating_settingsPhotosAfter.
  ///
  /// In en, this message translates to:
  /// **'Photos after mutual interest'**
  String get dating_settingsPhotosAfter;

  /// No description provided for @dating_settingsDataSaver.
  ///
  /// In en, this message translates to:
  /// **'Data saver'**
  String get dating_settingsDataSaver;

  /// No description provided for @dating_settingsDataSaverSub.
  ///
  /// In en, this message translates to:
  /// **'Show photos only when I tap'**
  String get dating_settingsDataSaverSub;

  /// No description provided for @dating_settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get dating_settingsNotifications;

  /// No description provided for @dating_settingsPause.
  ///
  /// In en, this message translates to:
  /// **'Pause Dating'**
  String get dating_settingsPause;

  /// §3.8 Pause.
  ///
  /// In en, this message translates to:
  /// **'Dating is paused. Nobody new sees you, and your conversations stay open.'**
  String get dating_pausedLine;

  /// No description provided for @dating_settingsResume.
  ///
  /// In en, this message translates to:
  /// **'Resume Dating'**
  String get dating_settingsResume;

  /// No description provided for @dating_settingsLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave Dating and delete my data'**
  String get dating_settingsLeave;

  /// Spec 2 §3.8 Leave.
  ///
  /// In en, this message translates to:
  /// **'Leave Dating?'**
  String get dating_leaveTitle;

  /// No description provided for @dating_leaveNow.
  ///
  /// In en, this message translates to:
  /// **'Deleted now: your Dating profile, photos, prompts, who you\'d like to meet, your gender and faith answers, your settings and your private notes.'**
  String get dating_leaveNow;

  /// No description provided for @dating_leave30.
  ///
  /// In en, this message translates to:
  /// **'Kept for 30 days, then deleted: your conversations, so either of you can still report a problem.'**
  String get dating_leave30;

  /// No description provided for @dating_leaveSafety.
  ///
  /// In en, this message translates to:
  /// **'Kept for safety, for up to 2 years, only if your account is restricted or you\'ve blocked someone: a code made from your phone number, never the number itself.'**
  String get dating_leaveSafety;

  /// No description provided for @dating_leaveRecord.
  ///
  /// In en, this message translates to:
  /// **'Kept as a record: when you agreed to Dating\'s terms and when you left.'**
  String get dating_leaveRecord;

  /// No description provided for @dating_leaveKeepList.
  ///
  /// In en, this message translates to:
  /// **'Keep my \'Never introduce me\' list in case I come back. It holds codes, not numbers.'**
  String get dating_leaveKeepList;

  /// No description provided for @dating_leaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave and delete'**
  String get dating_leaveConfirm;

  /// No description provided for @dating_leavePause.
  ///
  /// In en, this message translates to:
  /// **'Pause instead'**
  String get dating_leavePause;

  /// No description provided for @dating_leftDone.
  ///
  /// In en, this message translates to:
  /// **'You\'ve left Dating. You can set it up again any time.'**
  String get dating_leftDone;

  /// §3.8 Done when exit answers suspended (carry 13; plan: no 'set it up again').
  ///
  /// In en, this message translates to:
  /// **'You\'ve left Dating.'**
  String get dating_leftSuspended;

  /// Spec 2 W3 final fix (M-16): D9's confirm before a photo is deleted (the delete is at once, so no undo).
  ///
  /// In en, this message translates to:
  /// **'Remove photo {n}?'**
  String dating_photoRemoveQ(int n);

  /// Spec 2 W3 final fix (M-16): D9's remove confirm.
  ///
  /// In en, this message translates to:
  /// **'It\'s deleted at once. A photo you add later is checked again before anyone sees it.'**
  String get dating_photoRemoveBody;

  /// Spec 2 W3 final fix (M-16): D9's remove confirm, the safe choice.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get dating_photoKeep;

  /// Spec 2 W4a plan copy: the verifying card's link to the check's status (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'See where it is'**
  String get dating_verifyStatusLink;

  /// Spec 2 W4a plan copy (carry 1): paused because an age check was revoked or failed (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Dating is paused until you verify it\'s you again.'**
  String get dating_sectionPausedVerification;

  /// Spec 2 §3.3.2 spoken capture prompt.
  ///
  /// In en, this message translates to:
  /// **'Move the phone a little closer'**
  String get dating_capturePromptCloser;

  /// Spec 2 §3.3.2 spoken capture prompt.
  ///
  /// In en, this message translates to:
  /// **'Hold still'**
  String get dating_capturePromptHold;

  /// Spec 2 §3.3.2 spoken capture prompt.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dating_capturePromptDone;

  /// Spec 2 W4a plan copy: the development-only capture (fake vendor); never in production (R-10).
  ///
  /// In en, this message translates to:
  /// **'Practice check'**
  String get dating_capturePracticeTitle;

  /// Spec 2 W4a plan copy: development-only (R-10).
  ///
  /// In en, this message translates to:
  /// **'This is a practice check for testing. Nothing is recorded. Pick what the check should answer.'**
  String get dating_capturePracticeBody;

  /// Spec 2 W4a plan copy: leaves the capture (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dating_captureCancel;

  /// Spec 2 §3.3.2 intro tip.
  ///
  /// In en, this message translates to:
  /// **'Face a window or a lamp, not away from it.'**
  String get dating_verifyTip1;

  /// Spec 2 §3.3.2 intro tip.
  ///
  /// In en, this message translates to:
  /// **'Take off sunglasses. Glasses are fine without glare.'**
  String get dating_verifyTip2;

  /// Spec 2 §3.3.2 intro tip.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone at eye level.'**
  String get dating_verifyTip3;

  /// Spec 2 §3.3.2 light warning, before capture.
  ///
  /// In en, this message translates to:
  /// **'This check flashes colours on your screen. If flashing lights affect you, choose \'Check another way\'.'**
  String get dating_verifyLightWarning;

  /// Spec 2 §3.3.2 required consent (biometric_verification). Owner gate: true only with the vendors' deletion terms (DPIA).
  ///
  /// In en, this message translates to:
  /// **'I agree that Attune and its verification partner can use my face to check my age and match my photos. Nothing is kept after the check.'**
  String get dating_verifyConsent;

  /// Spec 2 §3.3.2 primary.
  ///
  /// In en, this message translates to:
  /// **'Start video check'**
  String get dating_verifyStart;

  /// Spec 2 §3.3.2 secondary, as prominent as Start (§3.15).
  ///
  /// In en, this message translates to:
  /// **'Check another way'**
  String get dating_verifyAnotherWay;

  /// Spec 2 W4a plan copy: the other ways (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'You can check with your ID. Or a person can look at two quick photos to check it\'s you (this doesn\'t confirm your age).'**
  String get dating_verifyAnotherBody;

  /// Spec 2 W4a plan copy (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Check with my ID'**
  String get dating_verifyUseId;

  /// Spec 2 §3.3.2 (photo mismatch) and the human route's entry.
  ///
  /// In en, this message translates to:
  /// **'Ask a person to review it'**
  String get dating_verifyAskPerson;

  /// Spec 2 §3.3.2: a resumed session.
  ///
  /// In en, this message translates to:
  /// **'Let\'s pick up where you left off.'**
  String get dating_verifyResume;

  /// Spec 2 §3.3.2: both checks passed (one 400 ms fade, none under reduce motion).
  ///
  /// In en, this message translates to:
  /// **'You\'re verified.'**
  String get dating_verifyVerified;

  /// Spec 2 §3.3.2: liveness failed (1st).
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Let\'s try again.'**
  String get dating_verifyRetry;

  /// Spec 2 §3.3.2: liveness failed (2nd).
  ///
  /// In en, this message translates to:
  /// **'Still not working? You can check another way.'**
  String get dating_verifyStillNotWorking;

  /// Spec 2 §3.3.2: estimate below 25.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm your age from the video. That\'s common for people under 25. Let\'s check with your ID instead.'**
  String get dating_verifyUnder25;

  /// Spec 2 §3.3.2 (R-13, owner ruling 2026-11-09; plan copy): the estimate was uncertain or unavailable; the ID route next.
  ///
  /// In en, this message translates to:
  /// **'The video couldn\'t confirm your age this time. Let\'s check with your ID instead.'**
  String get dating_verifyUncertain;

  /// Spec 2 §3.3.2.
  ///
  /// In en, this message translates to:
  /// **'Photo {n} doesn\'t look like the video. Change that photo, or ask a person to review it.'**
  String dating_verifyPhotoMismatch(int n);

  /// Spec 2 §3.3.2 (photo mismatch): opens D9.
  ///
  /// In en, this message translates to:
  /// **'Change that photo'**
  String get dating_verifyChangePhoto;

  /// Spec 2 §3.3.2 ID route.
  ///
  /// In en, this message translates to:
  /// **'Which ID do you have?'**
  String get dating_verifyWhichId;

  /// Spec 2 §3.3.2 ID route.
  ///
  /// In en, this message translates to:
  /// **'Thanks. Most checks finish in a few minutes. Some need a person, which takes up to 24 hours.'**
  String get dating_verifyIdThanks;

  /// Spec 2 W4a plan copy: reads a pending ID check, or a video result the vendor hasn't finished, again (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get dating_verifyCheckAgain;

  /// Spec 2 §3.3.2.
  ///
  /// In en, this message translates to:
  /// **'The date of birth on your ID doesn\'t match the one you gave us. A person will check this within 24 hours.'**
  String get dating_verifyDobMismatch;

  /// Spec 2 §3.3.2.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm your age, so Dating isn\'t available on this account. If you think this is wrong, contact support.'**
  String get dating_verifyAgeNotConfirmed;

  /// Spec 2 §3.3.2: far below 18 (Spec 1's age_review hold).
  ///
  /// In en, this message translates to:
  /// **'We need to check a few things on your account. Contact support if you have questions.'**
  String get dating_verifyFarBelow;

  /// Spec 2 §3.3.2: waiting for a person.
  ///
  /// In en, this message translates to:
  /// **'A person is checking. This usually takes less than a day. We\'ll show the result here.'**
  String get dating_verifyWaiting;

  /// Spec 2 §3.15 D11: the vendor's network failure (no attempt counted).
  ///
  /// In en, this message translates to:
  /// **'That didn\'t go through. Try again.'**
  String get dating_verifyNetwork;

  /// Spec 2 W4a plan copy.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get dating_verifyTryAgain;

  /// Spec 2 W4a plan copy: the check is switched off or has no capture yet (R-10) (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Checking isn\'t available right now. Try again later.'**
  String get dating_verifyUnavailable;

  /// Spec 2 W4a plan copy (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Add two photos first, then check it\'s you.'**
  String get dating_verifyPhotosFirst;

  /// Spec 2 §3.3.3 human route.
  ///
  /// In en, this message translates to:
  /// **'Take two quick photos'**
  String get dating_humanTitle;

  /// Spec 2 W4a plan copy, §3.3.3 (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Take each photo with your camera. A person checks the photos are you, and the photos are deleted after the check.'**
  String get dating_humanBody;

  /// Spec 2 W4a plan copy.
  ///
  /// In en, this message translates to:
  /// **'Take photo {n}'**
  String dating_humanTake(int n);

  /// Spec 2 W4a: a gesture photo's label for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Photo {n} of 2, {state}'**
  String dating_humanPhotoLabel(int n, String state);

  /// Spec 2 W4a: a gesture photo taken.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dating_humanDone;

  /// Spec 2 W4a: a gesture photo not taken (screen readers).
  ///
  /// In en, this message translates to:
  /// **'not taken yet'**
  String get dating_humanToDo;

  /// Spec 2 W4a plan copy (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get dating_humanSend;

  /// Spec 2 W4a plan copy (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'That photo didn\'t go through. Take it again.'**
  String get dating_humanPhotoFailed;

  /// Spec 2 §3.3.3 gesture.
  ///
  /// In en, this message translates to:
  /// **'Hold up three fingers next to your face'**
  String get dating_gestureThreeFingers;

  /// Spec 2 §3.3.3 gesture.
  ///
  /// In en, this message translates to:
  /// **'Touch your left ear'**
  String get dating_gestureLeftEar;

  /// Spec 2 §3.3.3 gesture.
  ///
  /// In en, this message translates to:
  /// **'Give a thumbs up'**
  String get dating_gestureThumbsUp;

  /// Spec 2 §2.2 id_documents (GH).
  ///
  /// In en, this message translates to:
  /// **'Ghana Card'**
  String get dating_id_ghana_card;

  /// Spec 2 §2.2 id_documents.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get dating_id_passport;

  /// Spec 2 §2.2 id_documents (GB).
  ///
  /// In en, this message translates to:
  /// **'UK photocard driving licence'**
  String get dating_id_uk_driving_licence;

  /// Spec 2 W4a Task 4 plan copy (carry A): rate_limited from the verification check (the 5-a-day limit or the vendor-session limit); calm (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'You\'ve started a lot of checks. Try again later.'**
  String get dating_verifyRateLimited;

  /// Spec 2 W4a Task 4 plan copy (carry A): the vendor hasn't finished the video's result (outcome pending); calm (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'We\'re still checking your video. Check again in a moment.'**
  String get dating_verifyStillChecking;

  /// Spec 2 W4a Task 4 plan copy (carry A; fix round 1 I-4): a person's review asked for an ID (outcome ask_for_id); the ID route next (it confirms age only) (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'A person asked to see your ID. Check with your ID next.'**
  String get dating_verifyAskedForId;

  /// Spec 2 W4a Task 4 plan copy (carry E, R-12): opens Spec 1's date-of-birth correction (Settings, Date of birth); then Check again (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Change my date of birth'**
  String get dating_verifyFixDob;

  /// Spec 2 W4a Task 4 plan copy (carry A): photos_required / photos_missing; opens D9 (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Go to my photos'**
  String get dating_verifyOpenPhotos;

  /// Spec 2 W4a Task 4 plan copy (carry 3/F; fix round 1 M-7): the §3.1 'verifying' card for every waiting check (a person's review of two photos, or an ID); names no video. Owner: §3.1 spec edit (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'We\'re checking it\'s you. This usually takes less than a day.'**
  String get dating_sectionVerifyingNeutral;

  /// Spec 2 W4a Task 4 fix round 1 plan copy (I-4): the ID passed (age only, §3.3.1); identity still needs the video face match or a person (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Your age is confirmed. Now we check it\'s you: a short video, or a person can look at two quick photos.'**
  String get dating_verifyAgeConfirmed;

  /// Spec 2 W4a Task 4 fix round 1 plan copy (I-2): consent_required; the intro with the consent box (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'Tick the box to agree to the check, then start again.'**
  String get dating_verifyConsentAgain;

  /// Spec 2 W4a Task 4 fix round 1 plan copy (I-4): §3.3.2's light warning on the 'age confirmed' stage, whose other way is the person route (reviewer list).
  ///
  /// In en, this message translates to:
  /// **'This check flashes colours on your screen. If flashing lights affect you, ask a person to review it instead.'**
  String get dating_verifyLightWarningPerson;

  /// Spec 2 §3.3.4 re-verification on a new phone.
  ///
  /// In en, this message translates to:
  /// **'Welcome back. Before we show Dating on this phone, please do a quick video check. It\'s how we keep your conversations yours.'**
  String get dating_reverifyBody;

  /// Spec 2 §3.3.4 setup_restart.
  ///
  /// In en, this message translates to:
  /// **'You started setting up Dating on another phone. To keep your answers private, start again here.'**
  String get dating_reverifyRestart;

  /// Spec 2 §3.3.4 setup_restart: deletes the draft (as exit, keeping the 'Never introduce me' list, R-32) and opens D1.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get dating_startAgain;

  /// Spec 2 §3.3.4 setup_restart (R-32, owner ruling 2026-11-09; plan copy).
  ///
  /// In en, this message translates to:
  /// **'Your \'Never introduce me\' list stays. You can delete it from Leave Dating and delete my data.'**
  String get dating_reverifyRestartKeeps;

  /// Spec 2 W4b Task 7 (T6 review M-5): the safety keystore can be reset after a phone or app problem, which makes this phone new to Dating. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'This can also happen on the same phone after a problem with the phone or the app.'**
  String get dating_reverifyRestartWhy;

  /// Spec 2 W4b Task 7 (T6 I-4 ruling): this phone has no install id, so no check can run; shown instead of every way to the re-check, with no button. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'We can\'t check this phone right now. Close Attune and open it again. If this keeps happening, contact support.'**
  String get dating_deviceUnavailable;

  /// Spec 2 W4b Task 7 (T6 review M-6): the re-check found fewer than two approved photos; photos can't be added from a phone that isn't trusted. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'This check needs two approved photos. You can change your photos on a phone where you already use Dating, or leave Dating and delete your data.'**
  String get dating_reverifyPhotosElsewhere;

  /// Spec 2 W4b Task 7 (Task 5 C-1 ruling; fix round 1 M-5: the singular names the protection): 'Never introduce me' entries kept from before (Start again, or a Leave that kept the list) are never shown and can't be removed one by one; only Leave Dating and delete my data removes them. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person from before stays protected. To remove this protection, leave Dating and delete your data.} other{{count} people from before stay protected. To remove them, leave Dating and delete your data.}}'**
  String dating_neverIntroduceKept(int count);

  /// Spec 2 W4 final fix (M-1): a check answered as passed, but the person's status couldn't be read, so D11 can't yet say both checks passed; Check again reads the status. Calm, never 'You're verified.'. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'We\'re still checking. Check again in a moment.'**
  String get dating_verifyResultPending;

  /// Spec 2 W4 final fix (M-4): the human route's camera was refused, and the phone can still ask again. Calm line. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Attune needs your camera for these photos. Tap Take photo and choose Allow, or allow the camera in your phone\'s Settings.'**
  String get dating_humanCameraDenied;

  /// Spec 2 W4 final fix (M-4): the human route's camera was refused for good (only Settings can allow it). Calm line. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Attune can\'t use your camera right now. To take these photos, allow the camera for Attune in your phone\'s Settings.'**
  String get dating_humanCameraBlocked;

  /// Spec 2 W4 final fix (M-4): opens this app's page in the phone's Settings (to allow the camera). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get dating_openSettings;

  /// Spec 2 W4 final fix (server M-4): dating-verification answered session_elsewhere, a verification session is open on another of the person's phones. Calm line on D11 and /dating/verify. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'A check is already open on another phone. Finish it there, or try again later.'**
  String get dating_verifySessionElsewhere;

  /// Spec 2 §3.4 the introduction card's reasons heading.
  ///
  /// In en, this message translates to:
  /// **'Why you two were introduced'**
  String get dating_cardWhyTitle;

  /// Spec 2 §3.4, §5.8: always after the reasons.
  ///
  /// In en, this message translates to:
  /// **'Attune can\'t predict chemistry; meeting is how you find out.'**
  String get dating_cardChemistry;

  /// Spec 2 §5.8 same_intention_timeline (within_two_years); the phrase as the card's (§3.4).
  ///
  /// In en, this message translates to:
  /// **'You both said marriage, in the next year or two.'**
  String get dating_reasonMarriageSoon;

  /// Spec 2 §5.8 same_intention_timeline (few_years); the phrase as the card's (§3.4).
  ///
  /// In en, this message translates to:
  /// **'You both said marriage, in a few years.'**
  String get dating_reasonMarriageFew;

  /// Spec 2 §5.8 same_intention_timeline (no_set_time); the phrase as the card's (§3.4).
  ///
  /// In en, this message translates to:
  /// **'You both said marriage, with no set time.'**
  String get dating_reasonMarriageNone;

  /// Spec 2 §5.8 same_intention (marriage).
  ///
  /// In en, this message translates to:
  /// **'You\'re both looking for marriage.'**
  String get dating_reasonSameMarriage;

  /// Spec 2 §5.8 same_intention (committed).
  ///
  /// In en, this message translates to:
  /// **'You\'re both looking for a committed relationship.'**
  String get dating_reasonSameCommitted;

  /// Spec 2 §5.8 same_intention (companionship; the card's phrase, §3.4).
  ///
  /// In en, this message translates to:
  /// **'You\'re both looking for companionship, at a comfortable pace.'**
  String get dating_reasonSameCompanionship;

  /// Spec 2 §5.8 same_intention (not_sure). Plan copy: 'looking for not sure yet' doesn't read.
  ///
  /// In en, this message translates to:
  /// **'You\'re both still working out what you\'re looking for.'**
  String get dating_reasonSameNotSure;

  /// Spec 2 §5.8 compatible_intention.
  ///
  /// In en, this message translates to:
  /// **'You both want something committed.'**
  String get dating_reasonCompatible;

  /// Spec 2 §5.8 children_want_yes.
  ///
  /// In en, this message translates to:
  /// **'You both want children.'**
  String get dating_reasonChildrenYes;

  /// Spec 2 §5.8 children_want_no.
  ///
  /// In en, this message translates to:
  /// **'Neither of you wants children.'**
  String get dating_reasonChildrenNo;

  /// Spec 2 §5.8 children_have_both.
  ///
  /// In en, this message translates to:
  /// **'You both have children.'**
  String get dating_reasonChildrenHave;

  /// Spec 2 §5.8 same_faith (only when both show faith).
  ///
  /// In en, this message translates to:
  /// **'You\'re both {faith}.'**
  String dating_reasonSameFaith(String faith);

  /// Spec 2 §5.8 faith_matters (only when both show faith).
  ///
  /// In en, this message translates to:
  /// **'Faith matters a lot to you both.'**
  String get dating_reasonFaithMatters;

  /// Spec 2 §5.8 family_same (early).
  ///
  /// In en, this message translates to:
  /// **'You both want family involved early.'**
  String get dating_reasonFamilyEarly;

  /// Spec 2 §5.8 family_same (when_serious).
  ///
  /// In en, this message translates to:
  /// **'You both want family involved once it\'s serious.'**
  String get dating_reasonFamilyWhenSerious;

  /// Spec 2 §5.8 family_same (our_decision).
  ///
  /// In en, this message translates to:
  /// **'You\'d both make the decision yourselves first.'**
  String get dating_reasonFamilyOwn;

  /// Spec 2 §5.8 same_side / same_region.
  ///
  /// In en, this message translates to:
  /// **'You\'re both in {place}.'**
  String dating_reasonSamePlace(String place);

  /// Spec 2 §5.8: across borders, when nothing else applies.
  ///
  /// In en, this message translates to:
  /// **'You\'re both open to meeting across borders.'**
  String get dating_reasonAcrossBorders;

  /// Spec 2 §3.4 Today's title (/dating/today). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dating_todayTitle;

  /// Spec 2 §3.4 today_state before_drop.
  ///
  /// In en, this message translates to:
  /// **'Your introductions arrive at {time}.'**
  String dating_todayBeforeDrop(String time);

  /// Spec 2 §3.4 today_state empty.
  ///
  /// In en, this message translates to:
  /// **'No good fit today. Attune is still small in {region}. We\'ll introduce you when there\'s a good fit.'**
  String dating_todayEmpty(String region);

  /// Spec 2 §3.4 today_state empty when the region's name can't be shown. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'No good fit today. We\'ll introduce you when there\'s a good fit.'**
  String get dating_todayEmptyNoRegion;

  /// Spec 2 §3.4 today_state queue_full.
  ///
  /// In en, this message translates to:
  /// **'You have introductions waiting. New ones arrive after you\'ve looked at these.'**
  String get dating_todayQueueFull;

  /// Spec 2 §3.4 today_state paused_open_chats.
  ///
  /// In en, this message translates to:
  /// **'You have 3 conversations going. New introductions start again when one ends or you meet.'**
  String get dating_todayPausedChats;

  /// Spec 2 §3.4 introductions from earlier days (no dates, no countdown).
  ///
  /// In en, this message translates to:
  /// **'Still waiting for you'**
  String get dating_todayWaiting;

  /// Spec 2 §3.4, §5.6 the Widen sheet's button and title.
  ///
  /// In en, this message translates to:
  /// **'Widen who I meet'**
  String get dating_todayWiden;

  /// Spec 2 §3.4 Widen sheet row.
  ///
  /// In en, this message translates to:
  /// **'Ages: {min}–{max}'**
  String dating_widenAges(int min, int max);

  /// Spec 2 §3.4 Widen sheet row; scope is My side / My region / Anywhere in {country}.
  ///
  /// In en, this message translates to:
  /// **'How far: {scope}'**
  String dating_widenHowFar(String scope);

  /// Spec 2 §3.4 Widen sheet: the country scope when the country's name isn't on the card. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Anywhere in my country'**
  String get dating_widenCountry;

  /// Spec 2 §3.4 the card's filled action.
  ///
  /// In en, this message translates to:
  /// **'Interested'**
  String get dating_cardInterested;

  /// Spec 2 §3.4 the card's outlined action.
  ///
  /// In en, this message translates to:
  /// **'Not for me'**
  String get dating_cardNotForMe;

  /// Spec 2 §3.4 after Interested.
  ///
  /// In en, this message translates to:
  /// **'Noted. If {name} is interested too, you\'ll both see it here.'**
  String dating_cardNoted(String name);

  /// Spec 2 §3.4 the snackbar after Not for me (its action is Undo).
  ///
  /// In en, this message translates to:
  /// **'Not for me.'**
  String get dating_cardNotForMeDone;

  /// Spec 2 §3.0, §3.15 an introduction gone meanwhile.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t available any more.'**
  String get dating_cardGone;

  /// Spec 2 §3.4 the family question (once, after the first introduction).
  ///
  /// In en, this message translates to:
  /// **'One more question, if you like: How involved would you like family to be?'**
  String get dating_familyQuestion;

  /// Spec 2 §3.4 family question option.
  ///
  /// In en, this message translates to:
  /// **'Involved early'**
  String get dating_familyEarly;

  /// Spec 2 §3.4 family question option.
  ///
  /// In en, this message translates to:
  /// **'Involved once it\'s serious'**
  String get dating_familyWhenSerious;

  /// Spec 2 §3.4 family question option.
  ///
  /// In en, this message translates to:
  /// **'Our decision first'**
  String get dating_familyOwn;

  /// Spec 2 §3.4 family question: skip (never asked again).
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get dating_familySkip;

  /// Spec 2 §5.6, once after 14 days without introductions.
  ///
  /// In en, this message translates to:
  /// **'It\'s quiet in {region} right now. Widening your ages or area can help, or you can pause and come back later.'**
  String dating_quietNote(String region);

  /// Spec 2 §3.5 the match moment (once per side).
  ///
  /// In en, this message translates to:
  /// **'You and {name} are both interested.'**
  String dating_momentTitle(String name);

  /// Spec 2 §3.5 the match moment.
  ///
  /// In en, this message translates to:
  /// **'There\'s no rush. Say hello when you\'re ready.'**
  String get dating_momentBody;

  /// Spec 2 §3.5 opens the conversation (shown once W6a's chat exists).
  ///
  /// In en, this message translates to:
  /// **'Say hello'**
  String get dating_momentSayHello;

  /// Spec 2 §3.5 back to Today.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get dating_momentLater;

  /// Spec 2 §3.1 active: the Dating section's way to Today (§3.4). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Open Today'**
  String get dating_sectionOpenToday;

  /// Spec 2 §5.6 the quiet note when the region's name can't be shown. Plan copy (T7 fix 1, M-6).
  ///
  /// In en, this message translates to:
  /// **'It\'s quiet right now. Widening your ages or area can help, or you can pause and come back later.'**
  String get dating_quietNoteNoRegion;

  /// Spec 2 §3.4 before_drop / cool_off when the time can't be shown. Plan copy (T7 fix 1, M-7).
  ///
  /// In en, this message translates to:
  /// **'Your next introductions arrive at the time you chose.'**
  String get dating_todayLaterNoTime;

  /// Spec 2 §3.4 Today with no cards and no day state it can name. Plan copy (T7 fix 1, M-7).
  ///
  /// In en, this message translates to:
  /// **'Nothing new right now.'**
  String get dating_todayNothingNew;

  /// Spec 2 §3.4 after Interested, when the card has no name. Plan copy (T7 fix 1, M-8).
  ///
  /// In en, this message translates to:
  /// **'Noted. If it\'s mutual, you\'ll both see it here.'**
  String get dating_cardNotedNoName;

  /// Spec 2 §3.5 the match moment when the name can't be shown. Plan copy (T7 fix 1, M-8).
  ///
  /// In en, this message translates to:
  /// **'You\'re both interested.'**
  String get dating_momentTitleNoName;

  /// Spec 2 §3.4 the card's overflow: Report (W7a) and Block.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get dating_cardMore;

  /// Spec 2 §3.4 the overflow's spoken label on one person's card. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'More for {name}'**
  String dating_cardMoreLabel(String name);

  /// Spec 2 §3.4 the overflow's Block; the Block confirm's button.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get dating_cardBlock;

  /// Spec 2 §3.4 the overflow's row, and the Block confirm button's spoken label. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String dating_blockRow(String name);

  /// Spec 2 §3.6 Block: the spec's first sentence, verbatim (the sheet's heading).
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String dating_blockTitle(String name);

  /// Spec 2 §3.6 Block: the spec's next two sentences, verbatim.
  ///
  /// In en, this message translates to:
  /// **'{name} won\'t be told. You won\'t be introduced again, even if {name} makes a new account with the same number.'**
  String dating_blockBody(String name);

  /// Spec 2 §3.6 the Block confirm's cancel (as Close kindly's [Cancel]). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dating_blockCancel;

  /// Spec 2 §3.6 the calm line in the card's place after Block. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'You\'ve blocked {name}. {name} won\'t be told, and you won\'t be introduced again.'**
  String dating_blockDone(String name);

  /// Spec 2 §3.4 the overflow's spoken label on a card whose name is missing (T7b fix 1, M-1; as Task 7's no-name lines). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get dating_cardMoreNoName;

  /// Spec 2 §3.4 the overflow's row, and the Block confirm button's spoken label, when the card's name is missing (T7b fix 1, M-1). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Block this person'**
  String get dating_blockRowNoName;

  /// Spec 2 §3.6 Block's heading when the card's name is missing (T7b fix 1, M-1; the spec's sentence with 'this person' for the name). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Block this person?'**
  String get dating_blockTitleNoName;

  /// Spec 2 §3.6 Block's body when the card's name is missing (T7b fix 1, M-1; the spec's sentences with 'this person' for the name). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'This person won\'t be told. You won\'t be introduced again, even if this person makes a new account with the same number.'**
  String get dating_blockBodyNoName;

  /// Spec 2 §3.6 the calm line in the card's place after Block, when the card's name is missing (T7b fix 1, M-1). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'You\'ve blocked this person. This person won\'t be told, and you won\'t be introduced again.'**
  String get dating_blockDoneNoName;

  /// Spec 2 §3.12 title and the settings row. DV specialist signs the never-introduce copy (W5 gate).
  ///
  /// In en, this message translates to:
  /// **'Never introduce me to these numbers'**
  String get dating_neverTitle;

  /// Spec 2 §3.12. DV specialist sign-off (W5 gate).
  ///
  /// In en, this message translates to:
  /// **'Add a phone number and Attune will never introduce you to the person who uses it, now or later. They\'re never told.'**
  String get dating_neverBody;

  /// Spec 2 §3.12. DV specialist sign-off (W5 gate).
  ///
  /// In en, this message translates to:
  /// **'We keep a code made from the number, not the number itself.'**
  String get dating_neverCode;

  /// Spec 2 §3.12 the number field's label (after the country code). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get dating_neverNumber;

  /// Spec 2 §3.12, §3.15 the labelled country-code picker. Plan copy (W5 final review M-14); DV specialist sign-off (W5 gate).
  ///
  /// In en, this message translates to:
  /// **'Country code {code}'**
  String dating_neverCountryCode(String code);

  /// Spec 2 §3.12 (20 characters).
  ///
  /// In en, this message translates to:
  /// **'A name only you\'ll see (optional)'**
  String get dating_neverLabel;

  /// Spec 2 §3.12 the add button. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get dating_neverAdd;

  /// Spec 2 §3.12: the same answer whatever the number.
  ///
  /// In en, this message translates to:
  /// **'Added.'**
  String get dating_neverAdded;

  /// Spec 2 §3.12 a list row.
  ///
  /// In en, this message translates to:
  /// **'{label} · ending {digits}'**
  String dating_neverRow(String label, String digits);

  /// Spec 2 §3.12 a list row with no name. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Ending {digits}'**
  String dating_neverRowNoLabel(String digits);

  /// Spec 2 §3.12 a row's action.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get dating_neverRemove;

  /// Spec 2 §3.15: the Remove button's spoken label names its row. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Remove {row}'**
  String dating_neverRemoveLabel(String row);

  /// Spec 2 W5c: a number the server can't read (never says whether anyone uses it). Plan copy, DV review.
  ///
  /// In en, this message translates to:
  /// **'Check the number and try again.'**
  String get dating_neverCheckNumber;

  /// Spec 2 W5c: the name was refused (too long, a number, an invisible mark). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Use up to 20 letters, with no numbers.'**
  String get dating_neverCheckLabel;

  /// Spec 2 §3.12 'Up to 50.' Plan copy.
  ///
  /// In en, this message translates to:
  /// **'You can add up to 50 numbers.'**
  String get dating_neverLimit;

  /// Spec 2 §3.15 a list row as a screen reader says it (a comma, not the middle dot). Plan copy (Task 9 fix round 1, M-3).
  ///
  /// In en, this message translates to:
  /// **'{label}, ending {digits}'**
  String dating_neverRowSpoken(String label, String digits);

  /// Spec 2 §3.12 Remove's confirm (owner decision, Task 9 fix round 1, I-2). Plan copy; DV specialist sign-off (W5 gate).
  ///
  /// In en, this message translates to:
  /// **'Remove this number?'**
  String get dating_neverRemoveTitle;

  /// Spec 2 §3.12 Remove's confirm (I-2). Plan copy; DV specialist sign-off (W5 gate).
  ///
  /// In en, this message translates to:
  /// **'You could be introduced to this person again.'**
  String get dating_neverRemoveBody;

  /// Spec 2 §3.12 Remove's confirm: the safe choice, keeps the number on the list (I-2). Plan copy; DV specialist sign-off (W5 gate).
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get dating_neverKeep;

  /// Spec 2 §3.12 the add's not_eligible or feature_unavailable answer, about every number, never this one (Task 9 fix round 1, M-2). Plan copy; DV specialist sign-off (W5 gate).
  ///
  /// In en, this message translates to:
  /// **'Numbers can\'t be added right now.'**
  String get dating_neverNotNow;

  /// Spec 2 §3.12 the country-code sheet's heading (Task 9 fix round 1, M-5). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get dating_neverCountryTitle;

  /// Spec 2 §3.12 the country-code sheet's search field (M-5). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Search by country or code'**
  String get dating_neverCountrySearch;

  /// Spec 2 §3.12 the country-code sheet with no match (M-5). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'No country found.'**
  String get dating_neverCountryNone;

  /// Spec 2 §3.12 the Other countries setting (also the settings and Widen rows).
  ///
  /// In en, this message translates to:
  /// **'Other countries'**
  String get dating_abroadTitle;

  /// Spec 2 §3.12 the cross-border card, shown when a country is turned on.
  ///
  /// In en, this message translates to:
  /// **'Scams often start with someone abroad: a soldier, an oil-rig worker, a crypto \'mentor\'. Never send money to someone you haven\'t met. Cross-border introductions are only with verified people whose accounts are at least 14 days old.'**
  String get dating_abroadCard;

  /// Spec 2 §3.12 the cross-border card's button.
  ///
  /// In en, this message translates to:
  /// **'Turn on for {country}'**
  String dating_abroadTurnOn(String country);

  /// Spec 2 §3.12 the cross-border card's way out. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get dating_abroadNotNow;

  /// Spec 2 §2.6 no open country the person may join (or one whose same-gender rule refuses their answers). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'No other country is open to you yet.'**
  String get dating_abroadNone;

  /// Spec 2 W5c Task 10 fix round 1 (M-1): on a phone Dating doesn't trust, the one action Other countries offers (it shows no list there). Plan copy; the LGBTQ+ safety reviewer reads it.
  ///
  /// In en, this message translates to:
  /// **'Turn off every other country'**
  String get dating_abroadAllOff;

  /// Spec 2 W5c Task 10 fix round 1 (M-1): the confirm's heading. Plan copy; the LGBTQ+ safety reviewer reads it.
  ///
  /// In en, this message translates to:
  /// **'Turn off every other country?'**
  String get dating_abroadAllOffTitle;

  /// Spec 2 W5c Task 10 fix round 1 (M-1): the confirm's text; names no country. Plan copy; the LGBTQ+ safety reviewer reads it.
  ///
  /// In en, this message translates to:
  /// **'You\'ll only be introduced to people in your own country. To turn a country on again, use a phone Dating trusts.'**
  String get dating_abroadAllOffBody;

  /// Spec 2 W5c Task 10 fix round 1 (M-1): the confirm's first, default choice (changes nothing). Plan copy; the LGBTQ+ safety reviewer reads it.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get dating_abroadAllOffKeep;

  /// Spec 2 W5c Task 10 fix round 1 (M-1): the confirm's action. Plan copy; the LGBTQ+ safety reviewer reads it.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get dating_abroadAllOffConfirm;

  /// Spec 2 W5c Task 10 fix round 1 (M-1): shown after the action; the same whatever was on before. Plan copy; the LGBTQ+ safety reviewer reads it.
  ///
  /// In en, this message translates to:
  /// **'Done. Introductions stay in your own country.'**
  String get dating_abroadAllOffDone;

  /// Spec 2 §3.12 Remove's confirm, naming the row it removes (W5 final fix M-3, T9 N-1). Plan copy; DV specialist sign-off (W5 gate).
  ///
  /// In en, this message translates to:
  /// **'Remove {label}, ending {digits}?'**
  String dating_neverRemoveTitleNamed(String label, String digits);

  /// Spec 2 §3.12 Remove's confirm for a row with no name (W5 final fix M-3, T9 N-1). Plan copy; DV specialist sign-off (W5 gate).
  ///
  /// In en, this message translates to:
  /// **'Remove the number ending {digits}?'**
  String dating_neverRemoveTitleNoName(String digits);

  /// Spec 2 W5 final fix (M-11): the 'Turn off every other country' confirm for a person who isn't eligible (any more); names no country. Plan copy; the LGBTQ+ safety reviewer reads it.
  ///
  /// In en, this message translates to:
  /// **'You\'ll only be introduced to people in your own country. You can turn a country on again once you\'re verified and your account is 14 days old.'**
  String get dating_abroadAllOffBodyNotYet;

  /// Spec 2 §3.5 the conversations list's title, and the Dating section's way in (active and paused cards).
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get dating_chatsTitle;

  /// Spec 2 §3.5 an empty list.
  ///
  /// In en, this message translates to:
  /// **'When you and someone are both interested, your conversation appears here.'**
  String get dating_chatsEmpty;

  /// Spec 2 §3.5 the ended section's heading (dating_endedReportLine under it; each row has Report).
  ///
  /// In en, this message translates to:
  /// **'Ended in the last 30 days'**
  String get dating_chatsEnded;

  /// Spec 2 §3.5 a row with no message yet. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get dating_chatsNoMessage;

  /// Spec 2 §3.5 a row whose last message is the reader's own. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String dating_chatsYouSaid(String text);

  /// Spec 2 §3.5 the dot, read by a screen reader (never a count). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'new message'**
  String get dating_chatsNew;

  /// Spec 2 §3.6 the chat's header and a list row.
  ///
  /// In en, this message translates to:
  /// **'{name}, {age}'**
  String dating_chatTitle(String name, int age);

  /// Spec 2 §3.6 the header with no name (the other person left). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Your match'**
  String get dating_chatTitleNoName;

  /// Spec 2 §3.6 the Safety sheet's title.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get dating_chatSafety;

  /// Spec 2 §3.6 the shield button's label.
  ///
  /// In en, this message translates to:
  /// **'Safety options for this conversation'**
  String get dating_chatSafetyLabel;

  /// Spec 2 §3.6 the Safety sheet's row.
  ///
  /// In en, this message translates to:
  /// **'Unmatch'**
  String get dating_chatSafetyUnmatch;

  /// Spec 2 §3.6 the Safety sheet's row.
  ///
  /// In en, this message translates to:
  /// **'Safety resources'**
  String get dating_chatSafetyResources;

  /// Spec 2 §3.6 the composer's hint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get dating_chatComposerHint;

  /// Spec 2 §3.6 the send button's label. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get dating_chatSend;

  /// Spec 2 §3.6 an own message on its way.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get dating_chatSending;

  /// Spec 2 §3.6 an own message that failed.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Tap to try again.'**
  String get dating_chatNotSent;

  /// Spec 2 §3.6 sending offline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Your message is still here; send it when you\'re back.'**
  String get dating_chatOffline;

  /// Spec 2 §3.6 the sender's name a screen reader reads for one's own message. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get dating_chatYou;

  /// Spec 2 §3.6 the sender's name read with no name (the other person left). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Your match'**
  String get dating_chatThem;

  /// Spec 2 §3.6 a hidden span, read by a screen reader.
  ///
  /// In en, this message translates to:
  /// **'hidden contact detail'**
  String get dating_chatMaskedLabel;

  /// Spec 2 §3.6 the sheet a hidden span opens. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Hidden for now'**
  String get dating_chatMaskedTitle;

  /// Spec 2 §3.6 tapping a hidden span.
  ///
  /// In en, this message translates to:
  /// **'Hidden until you both tap Swap contacts. This keeps your number private while you get to know each other.'**
  String get dating_chatMaskedExplain;

  /// Spec 2 §3.6 closes the hidden-span sheet. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get dating_chatOk;

  /// Spec 2 §3.6 the older page. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Show earlier messages'**
  String get dating_chatLoadOlder;

  /// Spec 2 §3.6 the closed banner.
  ///
  /// In en, this message translates to:
  /// **'This conversation has ended.'**
  String get dating_chatEnded;

  /// Spec 2 §3.6 a send refused while the account is restricted; a 'See why' link under it leads to the restricted screen, which gives the reason (W7 final client fix, M-13). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'You can\'t send messages right now.'**
  String get dating_chatRestricted;

  /// Spec 2 §3.6 the header chip and the sheet's title.
  ///
  /// In en, this message translates to:
  /// **'Swap contacts'**
  String get dating_chatSwap;

  /// Spec 2 §3.6 the disabled chip before 72 hours.
  ///
  /// In en, this message translates to:
  /// **'Swap contacts (from {when})'**
  String dating_chatSwapFrom(String when);

  /// Spec 2 §3.6 the swap sheet.
  ///
  /// In en, this message translates to:
  /// **'When you both tap Swap, phone numbers, emails and usernames in this chat stop being hidden. You can\'t undo it once you\'ve both swapped.'**
  String get dating_chatSwapSheetBody;

  /// Spec 2 §3.6 the one-time card (shown each time the sheet opens). DV specialist sign-off (W6 gate).
  ///
  /// In en, this message translates to:
  /// **'On WhatsApp, Attune can\'t help inside the chat. Sextortion often starts with a video call.'**
  String get dating_chatSwapCard;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get dating_chatSwapConfirm;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get dating_chatSwapNotYet;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'You offered to swap. {name} hasn\'t yet.'**
  String dating_chatSwapOffered(String name);

  /// Spec 2 §3.6 with no name. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'You offered to swap. Your match hasn\'t yet.'**
  String get dating_chatSwapOfferedNoName;

  /// Spec 2 §3.6 withdraws the offer.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dating_chatSwapCancel;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'{name} offered to swap contacts.'**
  String dating_chatSwapTheirs(String name);

  /// Spec 2 §3.6 with no name. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Your match offered to swap contacts.'**
  String get dating_chatSwapTheirsNoName;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Contacts are visible now.'**
  String get dating_chatSwapDone;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Unmatch {name}?'**
  String dating_unmatchTitle(String name);

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be introduced again. {name} will see that the conversation has ended.'**
  String dating_unmatchBody(String name);

  /// Spec 2 §3.6 with no name. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Unmatch this person?'**
  String get dating_unmatchTitleNoName;

  /// Spec 2 §3.6 with no name. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be introduced again. This person will see that the conversation has ended.'**
  String get dating_unmatchBodyNoName;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Unmatch'**
  String get dating_unmatchConfirm;

  /// Spec 2 §3.6 a send or a swap offer refused with unavailable: messages are paused (the chat's flag is off); retryable, the chat has not ended. Task 2 fix round 1b copy.
  ///
  /// In en, this message translates to:
  /// **'Messages are paused for now. Try again later.'**
  String get dating_chatPaused;

  /// Spec 2 §3.6 (W6a fix round 1, M-6) an own message refused for good (the conversation ended, or the message can't be sent): no retry; the banner or the page says why.
  ///
  /// In en, this message translates to:
  /// **'Not sent.'**
  String get dating_chatNotSentFinal;

  /// Spec 2 §3.6 (W6a fix round 1, M-10) the composer's counter near the limit, counted as the server counts (code points).
  ///
  /// In en, this message translates to:
  /// **'{count}/{max}'**
  String dating_chatCounter(int count, int max);

  /// Spec 2 §3.6 (W6a fix round 1, M-10) a message over the limit; Send waits until it is shorter.
  ///
  /// In en, this message translates to:
  /// **'This message is over 1,000 characters. Shorten it to send.'**
  String get dating_chatTooLong;

  /// Spec 2 §6.1 sexual_pressure card (recipient only).
  ///
  /// In en, this message translates to:
  /// **'Messages like this can feel like pressure. You don\'t have to reply. You can block or report {name} at any time.'**
  String dating_safetySexualPressure(String name);

  /// Spec 2 §6.1 harassment_abuse card.
  ///
  /// In en, this message translates to:
  /// **'Nobody should talk to you like this. You can block or report {name}.'**
  String dating_safetyHarassment(String name);

  /// Spec 2 §6.1 contact_migration_pressure card.
  ///
  /// In en, this message translates to:
  /// **'It\'s safer to keep talking here until you\'ve met. Your number stays hidden until you both tap Swap contacts.'**
  String get dating_safetyContactMigration;

  /// Spec 2 §6.1 meet_private_pressure card (W6c adds Plan a meet). DV specialist sign-off (W6 gate).
  ///
  /// In en, this message translates to:
  /// **'For a first meeting, choose a public place and get there and back on your own. Someone who\'s right for you will understand.'**
  String get dating_safetyMeetPrivate;

  /// Spec 2 §6.1 threat_intimidation card; {number} from support_resources (the country's emergency entry).
  ///
  /// In en, this message translates to:
  /// **'If someone threatens you, your safety comes first. Keep the messages and report here. If you\'re in danger now, call {number}.'**
  String dating_safetyThreat(String number);

  /// Spec 2 §6.1 threat_intimidation card with no emergency entry for the country. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'If someone threatens you, your safety comes first. Keep the messages and report here. If you\'re in danger now, call your local emergency number.'**
  String get dating_safetyThreatNoNumber;

  /// Spec 2 §6.1 financial_request card (its Report opens the report sheet, where 'Asked me for money' is the scam category).
  ///
  /// In en, this message translates to:
  /// **'Asking for money early is the most common scam pattern. You don\'t owe anyone money, airtime or mobile money to meet. Never send money to someone you haven\'t met.'**
  String get dating_safetyFinancial;

  /// Spec 2 §6.1 sextortion card; {resource} from support_resources. DV specialist sign-off (W6 gate).
  ///
  /// In en, this message translates to:
  /// **'If someone threatens to share pictures or videos of you: don\'t pay, keep the messages, and report here. You can also contact {resource}. This isn\'t your fault.'**
  String dating_safetySextortion(String resource);

  /// Spec 2 §6.1 sextortion card with no sextortion entry for the country. Plan copy; DV specialist sign-off (W6 gate).
  ///
  /// In en, this message translates to:
  /// **'If someone threatens to share pictures or videos of you: don\'t pay, keep the messages, and report here. Safety resources has people who can help. This isn\'t your fault.'**
  String get dating_safetySextortionNoResource;

  /// Spec 2 §6.1 child_access card.
  ///
  /// In en, this message translates to:
  /// **'Questions about someone\'s children this early can be a warning sign. You don\'t have to share anything about your children.'**
  String get dating_safetyChildAccess;

  /// Spec 2 §3.6 hides a safety card (detection unchanged).
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dating_safetyDismiss;

  /// Spec 2 §6.1 the {Name} in a card when there is no name. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'this person'**
  String get dating_cardThisPerson;

  /// Spec 2 §3.6 the guided card's title.
  ///
  /// In en, this message translates to:
  /// **'Start with a question?'**
  String get dating_guidedTitle;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get dating_guidedAnswer;

  /// Spec 2 §3.6: skipped for both.
  ///
  /// In en, this message translates to:
  /// **'Skip this one'**
  String get dating_guidedSkip;

  /// Spec 2 §3.6 after answering.
  ///
  /// In en, this message translates to:
  /// **'{name} will see your answer once {name} answers too.'**
  String dating_guidedWaiting(String name);

  /// Spec 2 §3.6 after the first reveal, once.
  ///
  /// In en, this message translates to:
  /// **'Tip: ask a follow-up about something {name} said.'**
  String dating_guidedTip(String name);

  /// Spec 2 §3.6 guided question 1 (light).
  ///
  /// In en, this message translates to:
  /// **'What does a good Saturday look like for you?'**
  String get dating_guided_good_saturday;

  /// Spec 2 §3.6 guided question 2 (light).
  ///
  /// In en, this message translates to:
  /// **'What\'s a food you could eat every week?'**
  String get dating_guided_food_every_week;

  /// Spec 2 §3.6 guided question 3 (light).
  ///
  /// In en, this message translates to:
  /// **'What are you looking forward to this month?'**
  String get dating_guided_looking_forward;

  /// Spec 2 §3.6 guided question 4 (middle).
  ///
  /// In en, this message translates to:
  /// **'What\'s something you\'re proud of that people don\'t usually ask about?'**
  String get dating_guided_proud_of;

  /// Spec 2 §3.6 guided question 5 (middle).
  ///
  /// In en, this message translates to:
  /// **'Who do you laugh with most?'**
  String get dating_guided_laugh_with;

  /// Spec 2 §3.6 guided question 6 (middle).
  ///
  /// In en, this message translates to:
  /// **'What did you learn from the place you grew up?'**
  String get dating_guided_where_you_grew_up;

  /// Spec 2 §3.6 guided question 7 (deeper).
  ///
  /// In en, this message translates to:
  /// **'What does a good relationship look like to you, day to day?'**
  String get dating_guided_good_relationship;

  /// Spec 2 §3.6 guided question 8 (deeper).
  ///
  /// In en, this message translates to:
  /// **'How do you like to spend time with family?'**
  String get dating_guided_time_with_family;

  /// Spec 2 §3.6 guided question 9 (deeper).
  ///
  /// In en, this message translates to:
  /// **'What would you want someone to know before a first meeting?'**
  String get dating_guided_before_first_meeting;

  /// Spec 2 §3.6 day 7 of the match, once to each person.
  ///
  /// In en, this message translates to:
  /// **'Plan a first meet?'**
  String get dating_timeboxDay7;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get dating_timeboxNotYet;

  /// Spec 2 §3.6 day 21, once, if neither tapped We met.
  ///
  /// In en, this message translates to:
  /// **'Keep chatting, or close kindly?'**
  String get dating_timeboxDay21;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Keep chatting'**
  String get dating_timeboxKeep;

  /// Spec 2 §3.6 the Safety sheet's row and the day-21 button.
  ///
  /// In en, this message translates to:
  /// **'Close kindly'**
  String get dating_closeKindly;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Send this and end the conversation?'**
  String get dating_closeKindlyTitle;

  /// Spec 2 §3.6 the reviewed message (the server sends the same words).
  ///
  /// In en, this message translates to:
  /// **'Thank you for chatting with me. I don\'t think we\'re a match, and I wish you well.'**
  String get dating_closeKindlyMessage;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Send and end'**
  String get dating_closeKindlySend;

  /// Spec 2 §3.6 the Safety sheet's row.
  ///
  /// In en, this message translates to:
  /// **'We met'**
  String get dating_weMet;

  /// Spec 2 §3.6 Task 9 fix round 1: the calm line after We met. Never says whether the other person is told.
  ///
  /// In en, this message translates to:
  /// **'Noted that you met.'**
  String get dating_weMetNoted;

  /// Spec 2 §3.6 Task 9 fix round 1: after answering, when the other person has no name.
  ///
  /// In en, this message translates to:
  /// **'Your answer will show once you\'ve both answered.'**
  String get dating_guidedWaitingNoName;

  /// Spec 2 §3.6 the meeting kit's title, the Safety sheet's row and the cards' button.
  ///
  /// In en, this message translates to:
  /// **'Plan a meet'**
  String get dating_planTitle;

  /// Spec 2 §3.6 checklist. DV specialist sign-off (W6 gate).
  ///
  /// In en, this message translates to:
  /// **'Meet in a public place you both know.'**
  String get dating_planCheck1;

  /// Spec 2 §3.6 checklist.
  ///
  /// In en, this message translates to:
  /// **'Get there and back on your own.'**
  String get dating_planCheck2;

  /// Spec 2 §3.6 checklist.
  ///
  /// In en, this message translates to:
  /// **'Tell someone you trust where you\'ll be.'**
  String get dating_planCheck3;

  /// Spec 2 §3.6 checklist.
  ///
  /// In en, this message translates to:
  /// **'Keep chatting here until you\'re sure.'**
  String get dating_planCheck4;

  /// Spec 2 §3.6 checklist.
  ///
  /// In en, this message translates to:
  /// **'Never send money to someone you haven\'t met.'**
  String get dating_planCheck5;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'When?'**
  String get dating_planWhen;

  /// Spec 2 §3.6 the When button before a choice. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Choose a date and time'**
  String get dating_planPickWhen;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Where?'**
  String get dating_planWhere;

  /// Spec 2 §3.6 the Where field's hint.
  ///
  /// In en, this message translates to:
  /// **'A public place you both know'**
  String get dating_planWhereHint;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Share my plan'**
  String get dating_planShare;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Send as text message'**
  String get dating_planSms;

  /// Spec 2 §3.6 the shared text: never the match's name or photo. DV specialist sign-off (W6 gate).
  ///
  /// In en, this message translates to:
  /// **'I\'m meeting someone from Attune on {date} at {time} at {place}. I\'ll check in by {checkin}.'**
  String dating_planShareText(String date, String time, String place, String checkin);

  /// Spec 2 §3.6: one neutral push three hours after the meet.
  ///
  /// In en, this message translates to:
  /// **'Check on me'**
  String get dating_planCheckOnMe;

  /// Spec 2 §3.6 after Check on me, while the check-in is still ahead (Task 10 fix round 1, I-2: with its day). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Attune will check on you on {day} at {time}.'**
  String dating_planCheckinSet(String day, String time);

  /// Spec 2 §3.6 Task 10 fix round 1 (I-3): a check-in is set but no push can arrive (notifications off on this phone, or no device). DV specialist sign-off (W6 gate).
  ///
  /// In en, this message translates to:
  /// **'Attune can\'t send notifications to this phone, so the check-in won\'t reach you here. Use Share my plan to tell someone you trust.'**
  String get dating_planCheckinNoPush;

  /// Spec 2 §3.6 Task 10 fix round 1 (M-4): under Check on me while offline (Share still works).
  ///
  /// In en, this message translates to:
  /// **'Check on me needs a connection.'**
  String get dating_planCheckOnMeOffline;

  /// Spec 2 §3.6 Task 10 fix round 2: the kit could not read the person's check-in while online; Cancel and Try again sit with it.
  ///
  /// In en, this message translates to:
  /// **'Attune couldn\'t check whether a check-in is set. You can still cancel one.'**
  String get dating_planCheckinUnknown;

  /// Spec 2 §3.6. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Cancel the check-in'**
  String get dating_planCheckinCancel;

  /// Spec 2 §3.6 a meet whose check-in falls outside the server's window (shown before asking, and on the server's refusal). Task 10 fix round 1 (M-2): reworded, since the date picker now offers only days inside the window and the line mostly means the time has passed. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Choose a meet time that\'s still ahead, within the next week.'**
  String get dating_planCheckinInvalid;

  /// Spec 2 §3.6 the check-in.
  ///
  /// In en, this message translates to:
  /// **'How did it go?'**
  String get dating_checkinTitle;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'I\'m OK'**
  String get dating_checkinOk;

  /// Spec 2 §3.6. DV specialist sign-off (W6 gate).
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get dating_checkinHelp;

  /// Spec 2 §3.6.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get dating_checkinNotNow;

  /// Spec 2 §3.6 Get help's confirmation.
  ///
  /// In en, this message translates to:
  /// **'Show emergency numbers?'**
  String get dating_checkinHelpTitle;

  /// Spec 2 §3.6 Get help's confirmation. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get dating_checkinHelpShow;

  /// Spec 2 §3.6: a text the person sends themselves.
  ///
  /// In en, this message translates to:
  /// **'Message someone you trust'**
  String get dating_checkinMessageSomeone;

  /// Spec 2 §3.6. DV specialist sign-off (W6 gate).
  ///
  /// In en, this message translates to:
  /// **'I need help. I\'m at {place}. Please call me.'**
  String dating_checkinHelpText(String place);

  /// Spec 2 §3.6 with no plan in memory. Plan copy; DV specialist sign-off (W6 gate).
  ///
  /// In en, this message translates to:
  /// **'I need help. Please call me.'**
  String get dating_checkinHelpTextNoPlace;

  /// Spec 2 §3.6 final client fix (C-9, T9 M-8): the guided answer sheet's hint. Plan copy, for the copy reviewer.
  ///
  /// In en, this message translates to:
  /// **'Write your answer'**
  String get dating_guidedAnswerHint;

  /// Spec 2 §3.7 the report sheet's title, the Safety sheet's row, the card's and the ended row's button label. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Report {name}'**
  String dating_reportTitle(String name);

  /// Spec 2 §3.7 the report sheet's title with no name. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Report this person'**
  String get dating_reportTitleNoName;

  /// Spec 2 §3.5, §3.6 a safety card's and an ended conversation's Report button (spoken as dating_reportTitle on the ended row).
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get dating_report;

  /// Spec 2 §3.7 the categories' group label. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get dating_reportWhat;

  /// Spec 2 §3.7 underage_risk (P0).
  ///
  /// In en, this message translates to:
  /// **'They might be under 18'**
  String get dating_reportUnderage;

  /// Spec 2 §3.7 csam (P0).
  ///
  /// In en, this message translates to:
  /// **'Sexual content involving a child'**
  String get dating_reportCsam;

  /// Spec 2 §3.7 child_safety (P0).
  ///
  /// In en, this message translates to:
  /// **'Asked about or for access to children'**
  String get dating_reportChildSafety;

  /// Spec 2 §3.7 threat_to_life (P0).
  ///
  /// In en, this message translates to:
  /// **'Threatened to kill or seriously hurt someone'**
  String get dating_reportThreatToLife;

  /// Spec 2 §3.7 sextortion (P1).
  ///
  /// In en, this message translates to:
  /// **'Threatening to share images of me'**
  String get dating_reportSextortion;

  /// Spec 2 §3.7 romance_scam (P1).
  ///
  /// In en, this message translates to:
  /// **'Asked me for money'**
  String get dating_reportMoney;

  /// Spec 2 §3.7 threats (P1).
  ///
  /// In en, this message translates to:
  /// **'Threatened me'**
  String get dating_reportThreats;

  /// Spec 2 §3.7 entrapment (P1).
  ///
  /// In en, this message translates to:
  /// **'I think it\'s a fake profile set up to trap people'**
  String get dating_reportEntrapment;

  /// Spec 2 §3.7 harassment (P2).
  ///
  /// In en, this message translates to:
  /// **'Harassing me'**
  String get dating_reportHarassment;

  /// Spec 2 §3.7 explicit_content (P2).
  ///
  /// In en, this message translates to:
  /// **'Sent sexual messages I didn\'t want'**
  String get dating_reportExplicit;

  /// Spec 2 §3.7 impersonation (P2).
  ///
  /// In en, this message translates to:
  /// **'Using someone else\'s photos or identity'**
  String get dating_reportImpersonation;

  /// Spec 2 §3.7 hiding_relationship (P2).
  ///
  /// In en, this message translates to:
  /// **'Married or in a relationship'**
  String get dating_reportMarried;

  /// Spec 2 §3.7 spam (P3).
  ///
  /// In en, this message translates to:
  /// **'Spam or selling something'**
  String get dating_reportSpam;

  /// Spec 2 §3.7 other (P3).
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get dating_reportOther;

  /// Spec 2 §3.7 the 500-character field.
  ///
  /// In en, this message translates to:
  /// **'Tell us more (optional)'**
  String get dating_reportMore;

  /// Spec 2 §3.7 the toggle (on for P0-P2).
  ///
  /// In en, this message translates to:
  /// **'Also block {name}'**
  String dating_reportBlock(String name);

  /// Spec 2 §3.7 the toggle with no name. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Also block this person'**
  String get dating_reportBlockNoName;

  /// Spec 2 §3.7 the button.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get dating_reportSend;

  /// Spec 2 §3.15 Report sheet offline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Your report will need a connection; nothing has been sent.'**
  String get dating_reportOffline;

  /// Spec 2 §3.7 the sent state's heading. Plan copy (the spec's first sentence, without its full stop).
  ///
  /// In en, this message translates to:
  /// **'Thanks for telling us'**
  String get dating_reportSentTitle;

  /// Spec 2 §3.7 sent, once the moderator is named (W7 gate: matches the staffed hours). {within} is dating_reportHours or dating_reportDays; {number} the country's emergency number (S1 W7a).
  ///
  /// In en, this message translates to:
  /// **'A person reviews every report, and we aim to look at reports like this within {within}. If you\'re in danger now, call {number}.'**
  String dating_reportSent(String within, String number);

  /// Spec 2 §3.7 sent, with no emergency entry for the country. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'A person reviews every report, and we aim to look at reports like this within {within}. If you\'re in danger now, call your local emergency number.'**
  String dating_reportSentNoNumber(String within);

  /// Spec 2 §3.7 sent, until the moderator is named (development).
  ///
  /// In en, this message translates to:
  /// **'In testing, reports go to the test review queue. If you\'re in danger now, call {number}.'**
  String dating_reportSentTesting(String number);

  /// Spec 2 §3.7 sent in testing, with no emergency entry. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'In testing, reports go to the test review queue. If you\'re in danger now, call your local emergency number.'**
  String get dating_reportSentTestingNoNumber;

  /// Spec 2 §3.7 {SLA in words}, under 48 hours. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String dating_reportHours(int count);

  /// Spec 2 §3.7 {SLA in words}, 48 hours or more. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String dating_reportDays(int count);

  /// Spec 2 §3.7 after romance_scam (09 P7 fix 3).
  ///
  /// In en, this message translates to:
  /// **'You did the right thing. Scammers are skilled; this isn\'t on you.'**
  String get dating_reportScam;

  /// Spec 2 §3.5 the ended section's line.
  ///
  /// In en, this message translates to:
  /// **'You can still report a problem for 30 days.'**
  String get dating_endedReportLine;

  /// Spec 2 §3.7 sent, when "Also block" was on and the block didn't go through (the server's "blocked": false; say the day's block limit, or busy). Plan copy (W7a Task 3 Ruling).
  ///
  /// In en, this message translates to:
  /// **'Your report was sent, but blocking {name} didn\'t go through. You can try again later.'**
  String dating_reportNotBlocked(String name);

  /// Spec 2 §3.7 dating_reportNotBlocked with no name. Plan copy (W7a Task 3 Ruling).
  ///
  /// In en, this message translates to:
  /// **'Your report was sent, but blocking this person didn\'t go through. You can try again later.'**
  String get dating_reportNotBlockedNoName;

  /// Spec 2 §3.7 sent, when the answer has no review time (a replay, or staffed without its hours): neutral, so true in testing mode too, where no named moderator reads reports yet (R-50). Plan copy (W7a Task 3 fix round 1, M-1; Task 4, Task 3 re-review N-1: no longer 'A person reviews every report.').
  ///
  /// In en, this message translates to:
  /// **'Your report is in the review queue. If you\'re in danger now, call {number}.'**
  String dating_reportSentNoTime(String number);

  /// Spec 2 §3.7 dating_reportSentNoTime with no emergency entry for the country. Plan copy (W7a Task 3 fix round 1, M-1; Task 4 N-1).
  ///
  /// In en, this message translates to:
  /// **'Your report is in the review queue. If you\'re in danger now, call your local emergency number.'**
  String get dating_reportSentNoTimeNoNumber;

  /// Spec 2 §3.5, §3.7 sent from the ended list (no Block offered there) when "Also block" didn't go through: no retry promised. Plan copy (W7a Task 3 fix round 1, M-2).
  ///
  /// In en, this message translates to:
  /// **'Your report was sent, but blocking {name} didn\'t go through.'**
  String dating_reportNotBlockedEnded(String name);

  /// Spec 2 §3.7 dating_reportNotBlockedEnded with no name. Plan copy (W7a Task 3 fix round 1, M-2).
  ///
  /// In en, this message translates to:
  /// **'Your report was sent, but blocking this person didn\'t go through.'**
  String get dating_reportNotBlockedEndedNoName;

  /// Spec 2 §3.7 under a report the sheet couldn't send (offline, busy, refused): the sent line's danger sentence. Plan copy (W7a Task 3 fix round 1, M-5).
  ///
  /// In en, this message translates to:
  /// **'If you\'re in danger now, call {number}.'**
  String dating_reportDanger(String number);

  /// Spec 2 §3.7 dating_reportDanger with no emergency entry for the country. Plan copy (W7a Task 3 fix round 1, M-5).
  ///
  /// In en, this message translates to:
  /// **'If you\'re in danger now, call your local emergency number.'**
  String get dating_reportDangerNoNumber;

  /// Spec 2 §3.7 the section's restricted, hold and age-check cards open the restricted screen. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'See why'**
  String get dating_restrictedSeeWhy;

  /// Spec 2 §3.7 the restricted screen while it reads (never animated). Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Checking your Dating account.'**
  String get dating_restrictedLoading;

  /// Spec 2 §3.7 the restricted screen when nothing is restricted any more. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Nothing is restricting your Dating account.'**
  String get dating_restrictedNone;

  /// Spec 2 §3.7 the hold's category line (read first).
  ///
  /// In en, this message translates to:
  /// **'About: {label}'**
  String dating_restrictedAbout(String label);

  /// Spec 2 §3.7 a suspension's category line (read first).
  ///
  /// In en, this message translates to:
  /// **'Reason: {label}.'**
  String dating_restrictedReason(String label);

  /// Spec 2 §3.7 interim hold (P0, corroborated).
  ///
  /// In en, this message translates to:
  /// **'Your Dating profile is paused while we look into a report. This isn\'t a decision yet. We aim to finish within 24 hours.'**
  String get dating_restrictedHold;

  /// Spec 2 §3.7 the age check's button (Ruling R-56: through support).
  ///
  /// In en, this message translates to:
  /// **'Verify with ID'**
  String get dating_restrictedVerifyId;

  /// Spec 2 §3.7 suspended (temporary); {date} through MyDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Your Dating account is restricted until {date}.'**
  String dating_restrictedUntil(String date);

  /// Spec 2 §3.7 suspended (temporary).
  ///
  /// In en, this message translates to:
  /// **'What this means: you can\'t be introduced or send Dating messages until then. The rest of Attune works as usual.'**
  String get dating_restrictedMeans;

  /// Spec 2 §3.7 suspended (permanent).
  ///
  /// In en, this message translates to:
  /// **'Your Dating account has been closed.'**
  String get dating_restrictedClosed;

  /// Spec 2 §3.7 [Appeal] (once) and the appeal sheet's title.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get dating_appeal;

  /// Spec 2 §3.7 the appeal's field label: the spec's 'Tell us what happened (optional, 500 characters)', split so it never clips at large text; '(optional, 500 characters)' is dating_appealCount under the field (W7a Task 4 fix round 1, M-1). Copy reviewer.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened'**
  String get dating_appealHint;

  /// Spec 2 §3.7 the appeal's button.
  ///
  /// In en, this message translates to:
  /// **'Send appeal'**
  String get dating_appealSend;

  /// Spec 2 §3.7 after the appeal (shown while it is open).
  ///
  /// In en, this message translates to:
  /// **'Appeal sent. A different person from the one who made the first decision will look at it within 7 days.'**
  String get dating_appealSent;

  /// Spec 2 §3.7 outcome in-app (the section, 7 days).
  ///
  /// In en, this message translates to:
  /// **'Your appeal was accepted. Dating is open again.'**
  String get dating_appealAccepted;

  /// Spec 2 §3.7 outcome in-app (with the category above it).
  ///
  /// In en, this message translates to:
  /// **'We looked again and the decision stands.'**
  String get dating_appealRejected;

  /// Spec 2 §6.3 underage_risk, as the restricted person reads it. Plan copy for the reviewers.
  ///
  /// In en, this message translates to:
  /// **'Concerns about age'**
  String get dating_reasonUnderage;

  /// Spec 2 §6.3 csam. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Sexual content involving a child'**
  String get dating_reasonCsam;

  /// Spec 2 §6.3 child_safety. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'The safety of children'**
  String get dating_reasonChildSafety;

  /// Spec 2 §6.3 threat_to_life. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Threatening to kill or seriously hurt someone'**
  String get dating_reasonThreatToLife;

  /// Spec 2 §6.3 sextortion. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Threatening to share someone\'s images'**
  String get dating_reasonSextortion;

  /// Spec 2 §6.3 romance_scam. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Asking for money'**
  String get dating_reasonMoney;

  /// Spec 2 §6.3 threats. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Threatening someone'**
  String get dating_reasonThreats;

  /// Spec 2 §6.3 entrapment. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'A profile set up to trap people'**
  String get dating_reasonEntrapment;

  /// Spec 2 §6.3 harassment. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get dating_reasonHarassment;

  /// Spec 2 §6.3 explicit_content. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Sexual messages someone didn\'t want'**
  String get dating_reasonExplicit;

  /// Spec 2 §6.3 impersonation. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Using someone else\'s photos or identity'**
  String get dating_reasonImpersonation;

  /// Spec 2 §6.3 hiding_relationship. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Being married or in a relationship'**
  String get dating_reasonMarried;

  /// Spec 2 §6.3 spam. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Spam or selling'**
  String get dating_reasonSpam;

  /// Spec 2 §6.3 other, or no category. Plan copy.
  ///
  /// In en, this message translates to:
  /// **'Breaking Dating\'s rules'**
  String get dating_reasonOther;

  /// Spec 2 §3.7 the appeal sheet, above the field: the appeal is the one appeal (W7a Task 4 fix round 1, M-5; the text stays optional, §3.7). Plan copy. Copy reviewer.
  ///
  /// In en, this message translates to:
  /// **'You can appeal once. Add anything you\'d like us to know before you send it.'**
  String get dating_appealOnce;

  /// Spec 2 §3.7 under the appeal's field, wrapping at large text: the rest of the spec's '(optional, 500 characters)' and the count in code points (W7a Task 4 fix round 1, M-1). Plan copy. Copy reviewer.
  ///
  /// In en, this message translates to:
  /// **'Optional. {count} of {max} characters'**
  String dating_appealCount(int count, int max);

  /// Spec 2 §3.7 the accepted outcome on the section's paused card (R-53: Dating stays paused until Resume), so it never says 'open again' above 'Dating is paused' (W7a Task 4 fix round 1, M-6). Plan copy. Copy and DV reviewers.
  ///
  /// In en, this message translates to:
  /// **'Your appeal was accepted. Resume Dating when you\'re ready.'**
  String get dating_appealAcceptedPaused;

  /// Spec 2 §3.7 the age check, under Verify with ID (R-56: through support, a moderator lifts it); the address is shown so it works without a mail app (W7a Task 4 fix round 1, M-3). W7 final client fix (I-6): the ID check's reference code (dating_restrictedIdCode, and the email's subject) matches the email to the case, so the phone number is no longer asked for (a DPIA item with no purpose left). Plan copy. DV and copy reviewers.
  ///
  /// In en, this message translates to:
  /// **'Verify with ID opens an email to our support team at {email}. Attach a photo of an official ID that shows your date of birth.'**
  String dating_restrictedVerifyHelp(String email);

  /// Spec 2 §3.7 when Verify with ID or Contact support can't open an email app (W7a Task 4 fix round 1, M-3; never the shared util's English snackbar). W7 final client fix (M-4): also the paused card's and the ID check's Contact support. Plan copy. Copy reviewer.
  ///
  /// In en, this message translates to:
  /// **'No email app opened. You can write to {email}.'**
  String dating_restrictedNoMail(String email);

  /// Spec 2 §3.7 the restricted screen's hold line for every hold but a P0 report's interim hold (a moderator's hold, a CSAM hold, a carried hold, or one whose appeal was rejected): no time and no 'not a decision yet' (W7 final client fix, I-3). The first sentence of dating_sectionHold. Plan copy. DV and copy reviewers.
  ///
  /// In en, this message translates to:
  /// **'Your Dating profile is paused while we look into something.'**
  String get dating_restrictedHoldPlain;

  /// Spec 2 §3.7 the age check that a moderator asked for: its reference code (8 letters and digits; it names neither Dating nor the person), also in the email's subject, so support finds the case without a phone number (W7 final client fix, I-6). Plan copy. DV and copy reviewers.
  ///
  /// In en, this message translates to:
  /// **'Include this code in your email: {code}'**
  String dating_restrictedIdCode(String code);

  /// Plan copy (Spec 2 W8a Task 2 round 2, I-4): the Dating lock's PIN screen while an iPhone's or iPad's screen is being recorded or mirrored; the PIN sheet stays closed until that stops. Reviewers: copy, DV.
  ///
  /// In en, this message translates to:
  /// **'Stop recording or sharing your screen to enter your PIN.'**
  String get dating_unlockCaptureLine;

  /// Spec 2 §3.11 the traveller's note where Dating isn't allowed (in-app, once per trip, never a push; never animated). Reviewers: copy, cultural.
  ///
  /// In en, this message translates to:
  /// **'Dating is hidden while you\'re away'**
  String get dating_tripAwayTitle;

  /// Spec 2 §3.11 the note's words; {country} is where the phone is. Reviewers: copy, cultural (naming {country}, e.g. Ghana or the UAE).
  ///
  /// In en, this message translates to:
  /// **'While you\'re in {country}, your Dating section is hidden on this phone and nobody new is introduced to you. Your conversations are safe and come back when you leave.'**
  String dating_tripAwayBody(String country);

  /// Spec 2 §3.11 the note's words when this phone doesn't know the place yet (the check hasn't answered). Plan copy (the spec's line without the place). Reviewers: copy, cultural.
  ///
  /// In en, this message translates to:
  /// **'While you\'re away, your Dating section is hidden on this phone and nobody new is introduced to you. Your conversations are safe and come back when you leave.'**
  String get dating_tripAwayBodyNoPlace;

  /// Spec 2 §3.11 the traveller's note where same-gender introductions aren't allowed. Reviewers: copy, LGBTQ+ safety, cultural.
  ///
  /// In en, this message translates to:
  /// **'Some introductions are paused while you\'re away'**
  String get dating_tripSameGenderTitle;

  /// Spec 2 §3.11 the note's words; {country} is where the phone is. Reviewers: copy, LGBTQ+ safety, cultural.
  ///
  /// In en, this message translates to:
  /// **'While you\'re in {country}, introductions between people of the same gender are switched off for you, and the ones you have are hidden on this phone. They come back when you leave.'**
  String dating_tripSameGenderBody(String country);

  /// Spec 2 §3.11 the same, without the place. Plan copy (the spec's line without the place). Reviewers: copy, LGBTQ+ safety, cultural.
  ///
  /// In en, this message translates to:
  /// **'While you\'re away, introductions between people of the same gender are switched off for you, and the ones you have are hidden on this phone. They come back when you leave.'**
  String get dating_tripSameGenderBodyNoPlace;

  /// Spec 2 §3.11 the default choice. Reviewers: copy, LGBTQ+ safety.
  ///
  /// In en, this message translates to:
  /// **'Keep it hidden'**
  String get dating_tripKeepHidden;

  /// Spec 2 §3.11 changes only what this phone shows; nobody new is introduced. Reviewers: copy, LGBTQ+ safety (does the wording make the per-phone scope clear?).
  ///
  /// In en, this message translates to:
  /// **'Show it on this phone anyway'**
  String get dating_tripShowAnyway;

  /// Spec 2 §3.11. Reviewers: copy, LGBTQ+ safety.
  ///
  /// In en, this message translates to:
  /// **'Pause Dating'**
  String get dating_tripPause;

  /// Spec 2 §3.11 turns on the Dating lock (the Safety PIN first if there is none); hidden when the lock is already on. Reviewers: copy, LGBTQ+ safety.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN'**
  String get dating_tripSetPin;

  /// Spec 2 §3.1 away: the section's link to the note's page. Plan copy. Reviewers: copy, LGBTQ+ safety.
  ///
  /// In en, this message translates to:
  /// **'What this means'**
  String get dating_tripMore;

  /// Spec 2 §3.7 an appeal sent while nobody reviews yet (W7 carry M-6: no review time in testing). Plan copy (the W7 final reviewer's line). Reviewers: copy, DV.
  ///
  /// In en, this message translates to:
  /// **'Appeal sent. A different person from the one who made the first decision will look at it.'**
  String get dating_appealSentTesting;

  /// Spec 2 §3.12, §6.7; R-80 Settings -> App icon (the page's title, Settings' row and Dating settings' row). For everyone: never names Dating. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get appIcon_title;

  /// Spec 2 §6.7 the App icon page's first line (the spec's D13 sentence, then what changes). Plan copy (second sentence). Reviewers: copy, DV.
  ///
  /// In en, this message translates to:
  /// **'Some people like their apps to look plain. The icon on your home screen changes; Attune works the same.'**
  String get appIcon_intro;

  /// Spec 2 §6.7 the usual icon (also the Settings rows' value). Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'Attune'**
  String get appIcon_attune;

  /// Spec 2 §6.7 the plain icon (also the Settings rows' value). Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get appIcon_plain;

  /// Spec 2 §6.7 iOS changes the icon, then shows a system message with one OK (no confirm step). Plan copy (fix round 1, M-1). Final client fix (M-5): no device word (it shows on iPhones and iPads). Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see a message when the icon changes.'**
  String get appIcon_ios;

  /// Spec 2 §6.7 Android may close the app while the launcher entry changes; launchers may drop the home-screen shortcut. Plan copy (fix round 1, M-2). Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'Your phone may close Attune while the icon changes, and the icon may move or leave your home screen. It stays in your app list.'**
  String get appIcon_android;

  /// Spec 2 §6.7 the phone refused the change. Plan copy. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t change. Try again.'**
  String get appIcon_failed;

  /// Spec 2 §6.7 a phone without alternate icons. Plan copy. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t change Attune\'s icon.'**
  String get appIcon_unsupported;

  /// Spec 2 §3.2 D13 the plain-icon offer (effective tier 1 or 2; A-11). Reviewers: copy, cultural.
  ///
  /// In en, this message translates to:
  /// **'Some people like their apps to look plain.'**
  String get dating_readyPlainIcon;

  /// Spec 2 §3.2 D13 opens App icon (/dating/app-icon). Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'Choose an app icon'**
  String get dating_readyPlainIconButton;

  /// Spec 2 §3.6, §3.9 the Safety sheet's row (once either has tapped We met) and the link page's title. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'Become a couple on Attune'**
  String get dating_linkBecome;

  /// Spec 2 §3.9 the private step's title. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'What are we agreeing to?'**
  String get dating_linkAgreeingTitle;

  /// Spec 2 §3.9 what linking means, read in full before the buttons. Reviewers: copy, DV.
  ///
  /// In en, this message translates to:
  /// **'Your Dating profiles pause for both of you. You\'ll share a private space for the two of you. Either of you can end it at any time.'**
  String get dating_linkAgreeingBody;

  /// Spec 2 §3.9 the checkbox (each side ticks their own; kept only when both did, A-3). Reviewers: copy, DV.
  ///
  /// In en, this message translates to:
  /// **'Keep our first messages as a \'How we met\' card (only if {name} agrees too)'**
  String dating_linkKeep(String name);

  /// Spec 2 §3.9 step 1's button. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'Ask {name}'**
  String dating_linkAsk(String name);

  /// Spec 2 §3.9 step 1: nothing is asked. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get dating_linkNotNow;

  /// Spec 2 §3.9 step 2, in the other person's chat and on the link page. Reviewers: copy, DV.
  ///
  /// In en, this message translates to:
  /// **'{name} would like to become a couple on Attune.'**
  String dating_linkAskedYou(String name);

  /// Spec 2 §3.9 step 2: opens the same page. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'See what this means'**
  String get dating_linkSee;

  /// Spec 2 §3.9 step 2: the second Yes. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'Yes, let\'s'**
  String get dating_linkYes;

  /// Spec 2 §3.9 step 2: declines; only the asker is told (dating_linkNotReady). Reviewers: copy, DV.
  ///
  /// In en, this message translates to:
  /// **'Not right now'**
  String get dating_linkNotRightNow;

  /// Spec 2 §3.9 step 2: what the asker sees after Not right now (for 14 days). Reviewers: copy, DV.
  ///
  /// In en, this message translates to:
  /// **'{name} isn\'t ready yet.'**
  String dating_linkNotReady(String name);

  /// Spec 2 §3.9 step 4, with the one settle (≤ 600 ms, once). Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'You decided together.'**
  String get dating_linkDecided;

  /// Plan copy (W9 Ruling R-W9-3): under You decided together. on the Relationship home's card, for the asker who wasn't there for the second Yes. Reviewers: copy, DV, LGBTQ+.
  ///
  /// In en, this message translates to:
  /// **'Your Dating profiles are paused.'**
  String get dating_linkDecidedBody;

  /// Spec 2 §3.15 the second confirmation offline, and on the Relationship home's card while offline (with Continue, or with Keep for now). Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Nothing has changed yet.'**
  String get dating_linkOffline;

  /// Plan copy (W9): the asker's own request, waiting, in the chat and on the link page. Reviewers: copy, DV, LGBTQ+.
  ///
  /// In en, this message translates to:
  /// **'You\'ve asked {name}.'**
  String dating_linkAsked(String name);

  /// Plan copy (W9): the asker withdraws the open request (nothing is said to the other person). Reviewers: copy, DV, LGBTQ+.
  ///
  /// In en, this message translates to:
  /// **'Take it back'**
  String get dating_linkTakeBack;

  /// Plan copy (W9): the server's unavailable (one of you is in another Attune relationship or under a hold; it never says which). Reviewers: copy, DV, LGBTQ+.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t possible right now.'**
  String get dating_linkUnavailable;

  /// Spec 2 §3.9 step 5 About us's AU2 chip (never pre-filled). Reviewers: copy, cultural.
  ///
  /// In en, this message translates to:
  /// **'The day you matched: {date}'**
  String dating_linkMatchedChip(String date);

  /// Spec 2 §3.9 step 6, 30 days after linking, once, on the Relationship home. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'Delete your Dating profile and preferences?'**
  String get dating_linkOfferTitle;

  /// Spec 2 §3.9 step 6. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'You can set up Dating again later.'**
  String get dating_linkOfferBody;

  /// Spec 2 §3.9 step 6: opens Leave Dating (§3.8). Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'Delete my Dating data'**
  String get dating_linkOfferDelete;

  /// Spec 2 §3.9 step 6: never asks again. Reviewers: copy.
  ///
  /// In en, this message translates to:
  /// **'Keep for now'**
  String get dating_linkOfferKeep;

  /// Plan copy (W9): About us's row and the card's title. Reviewers: copy, DV, LGBTQ+.
  ///
  /// In en, this message translates to:
  /// **'How we met'**
  String get dating_howWeMetRow;

  /// Plan copy (W9): the row's screen reader hint. Reviewers: copy, DV, LGBTQ+.
  ///
  /// In en, this message translates to:
  /// **'Opens your first messages'**
  String get dating_howWeMetRowHint;

  /// Plan copy (W9): the How we met card's line (masked details stay masked, A-3). Reviewers: copy, DV, LGBTQ+.
  ///
  /// In en, this message translates to:
  /// **'Your first messages, as you both saw them.'**
  String get dating_howWeMetIntro;

  /// Plan copy (W9): the reader's own message on the How we met card. Reviewers: copy, DV, LGBTQ+.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get dating_howWeMetYou;

  /// Plan copy (W9): the other's message on the How we met card. Reviewers: copy, DV, LGBTQ+.
  ///
  /// In en, this message translates to:
  /// **'Your partner'**
  String get dating_howWeMetThem;

  /// Planning to-dos (plan 2026-12-03 Task 8): the To-dos card's and screen's title.
  ///
  /// In en, this message translates to:
  /// **'To-dos'**
  String get todos_title;

  /// Planning to-dos (plan 2026-12-03 Task 8): opens the full To-dos screen from the card.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get todos_seeAll;

  /// Planning to-dos (plan 2026-12-03 Task 8): filter: your to-dos plus unassigned dated ones.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get todos_filterMine;

  /// Planning to-dos (plan 2026-12-03 Task 8): filter: every to-do (owner-approved label).
  ///
  /// In en, this message translates to:
  /// **'Both of us'**
  String get todos_filterCouple;

  /// Planning to-dos (plan 2026-12-03 Task 8): filter: to-dos due before today.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get todos_filterOverdue;

  /// Planning to-dos (plan 2026-12-03 Task 8): who a to-do is for, when it is yours.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get todos_assigneeYou;

  /// Planning to-dos (plan 2026-12-03 Task 8): who a to-do is for, when the partner's name is blank.
  ///
  /// In en, this message translates to:
  /// **'Your partner'**
  String get todos_assigneePartner;

  /// Planning to-dos (plan 2026-12-03 Task 8): after a past due date on a row (never red).
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get todos_overdue;

  /// Planning to-dos (plan 2026-12-03 Task 8): empty state, Mine.
  ///
  /// In en, this message translates to:
  /// **'Nothing on your list'**
  String get todos_emptyMine;

  /// Planning to-dos (plan 2026-12-03 Task 8): empty state, Both of us.
  ///
  /// In en, this message translates to:
  /// **'No to-dos yet'**
  String get todos_emptyCouple;

  /// Planning to-dos (plan 2026-12-03 Task 8): empty state, Overdue.
  ///
  /// In en, this message translates to:
  /// **'Nothing overdue'**
  String get todos_emptyOverdue;

  /// Planning to-dos (plan 2026-12-03 Task 8): line under every empty state.
  ///
  /// In en, this message translates to:
  /// **'Add it in the To-dos category, or give any checklist item an owner or a due date, and it shows here.'**
  String get todos_emptyDetail;

  /// Planning to-dos (plan 2026-12-03 Task 8): screen reader label for the loading placeholders.
  ///
  /// In en, this message translates to:
  /// **'Loading to-dos'**
  String get todos_loading;

  /// Planning to-dos (plan 2026-12-03 Task 8): snackbar after a tick.
  ///
  /// In en, this message translates to:
  /// **'Ticked off'**
  String get todos_ticked;

  /// Planning to-dos (plan 2026-12-03 Task 8): snackbar action that unticks.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get todos_undo;

  /// Planning to-dos (Round 4 review M5): snackbar when a repeating to-do's tick was ignored because this occurrence was already done (by the partner); no Undo.
  ///
  /// In en, this message translates to:
  /// **'Already done. It has moved on.'**
  String get todos_alreadyDone;

  /// Planning to-dos (plan 2026-12-03 Task 8): under a list the server capped.
  ///
  /// In en, this message translates to:
  /// **'Showing the first 200.'**
  String get todos_truncated;

  /// Planning to-dos (plan 2026-12-03 Task 8): the tick box's screen reader label.
  ///
  /// In en, this message translates to:
  /// **'{text}, not done'**
  String todos_notDone(String text);

  /// Planning to-dos (final review I-1): on a Home & bills Expenses line in the To-dos list, after its date (it can't be ticked there).
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get todos_bill;

  /// Planning to-dos (final review I-1): screen reader label for a bill row; opens its plan.
  ///
  /// In en, this message translates to:
  /// **'{text}, bill due {date}, in {plan}'**
  String todos_billSemantics(String text, String date, String plan);

  /// Planning to-dos (final review I-1): screen reader label for a bill row whose due date has passed; opens its plan.
  ///
  /// In en, this message translates to:
  /// **'{text}, bill overdue since {date}, in {plan}'**
  String todos_billOverdueSemantics(String text, String date, String plan);

  /// Planning to-dos row actions (plan 2026-12-04): long-press and screen reader action that opens the plan the to-do is in.
  ///
  /// In en, this message translates to:
  /// **'Open plan'**
  String get todos_openPlan;

  /// Planning to-dos row actions (plan 2026-12-04): long-press and screen reader action that opens the date wheel for the to-do's due date.
  ///
  /// In en, this message translates to:
  /// **'Change due date'**
  String get todos_changeDue;

  /// Planning to-dos row actions (plan 2026-12-04): long-press and screen reader action that clears the to-do's due date (the checklist's own wording).
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get todos_noDue;

  /// Planning to-dos row actions (plan 2026-12-04): long-press and screen reader action that opens the choice of who the to-do is for.
  ///
  /// In en, this message translates to:
  /// **'Assign to'**
  String get todos_assignTo;

  /// Planning to-dos row actions (Round 1 2026-12-04, Plan copy): long-press and screen reader action that opens the item details sheet (notes, steps, repeat, reminder, who and when).
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get todos_editDetails;

  /// Planning to-dos row actions (plan 2026-12-04): Assign to choice: the to-do is yours.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get todos_assignMe;

  /// Planning to-dos row actions (plan 2026-12-04): Assign to choice: the to-do has no owner.
  ///
  /// In en, this message translates to:
  /// **'No one'**
  String get todos_assignNoOne;

  /// Planning to-dos Done tab (plan 2026-12-04-todos-done-tab-tick-sequence): the tab after Overdue: to-dos ticked off in the last 30 days.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get todos_filterDone;

  /// Planning to-dos Done tab (plan 2026-12-04-todos-done-tab-tick-sequence): empty state of the Done tab.
  ///
  /// In en, this message translates to:
  /// **'Nothing ticked off in the last 30 days.'**
  String get todos_emptyDone;

  /// Planning to-dos Done tab (plan 2026-12-04-todos-done-tab-tick-sequence): under the Done list when the server capped it (100).
  ///
  /// In en, this message translates to:
  /// **'Older ones stay in their plans.'**
  String get todos_doneTruncated;

  /// Planning to-dos Done tab (plan 2026-12-04-todos-done-tab-tick-sequence): a ticked box's screen reader label.
  ///
  /// In en, this message translates to:
  /// **'{text}, done'**
  String todos_done(String text);

  /// Planning to-dos Done tab (plan 2026-12-04-todos-done-tab-tick-sequence): on a Done row you ticked, before the date.
  ///
  /// In en, this message translates to:
  /// **'Ticked by you'**
  String get todos_tickedByYou;

  /// Planning to-dos Done tab (plan 2026-12-04-todos-done-tab-tick-sequence): on a Done row the partner ticked, before the date; the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'Ticked by {name}'**
  String todos_tickedBy(String name);

  /// Planning to-dos Done tab (plan 2026-12-04-todos-done-tab-tick-sequence): on a Done row the partner ticked when their name is blank or only a phone number.
  ///
  /// In en, this message translates to:
  /// **'Ticked by your partner'**
  String get todos_tickedByPartner;

  /// Planning to-dos Done tab (plan 2026-12-04-todos-done-tab-tick-sequence): snackbar after unticking a Done row (with Undo).
  ///
  /// In en, this message translates to:
  /// **'Unticked'**
  String get todos_unticked;

  /// Planning to-dos (plan 2026-12-05-planning-workspace-round4): on a take-turns to-do that is the viewer's this time, in place of 'You'. Never a count.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get todos_yourTurn;

  /// Planning to-dos (plan 2026-12-05-planning-workspace-round4): on a take-turns to-do that is the partner's this time; their first name (or the 'Your partner' fallback). Never a count.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s turn'**
  String todos_partnerTurn(String name);

  /// Planning to-dos (plan 2026-12-05-planning-workspace-round4): the tab of to-dos due today (the couple's, bills included).
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todos_filterToday;

  /// Planning to-dos (plan 2026-12-05-planning-workspace-round4): the tab of to-dos due after today, grouped by day.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get todos_filterUpcoming;

  /// Planning to-dos (plan 2026-12-05-planning-workspace-round4): the Today tab with nothing due today.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today'**
  String get todos_emptyToday;

  /// Planning to-dos (plan 2026-12-05-planning-workspace-round4): the Upcoming tab with nothing dated after today.
  ///
  /// In en, this message translates to:
  /// **'Nothing coming up'**
  String get todos_emptyUpcoming;

  /// Planning to-dos (plan 2026-12-05-planning-workspace-round4): the line under the empty Today and Upcoming messages.
  ///
  /// In en, this message translates to:
  /// **'Give a to-do a due date and it shows here.'**
  String get todos_emptyDatedDetail;

  /// Planning to-dos (plan 2026-12-05-planning-workspace-round4): the Upcoming tab's header for to-dos due tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get todos_tomorrow;

  /// Settings > Notifications (plan 2026-12-03 Task 10): the Planning section's title.
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get notif_planningSection;

  /// Settings > Notifications (plan 2026-12-03 Task 10): the to-do reminders switch.
  ///
  /// In en, this message translates to:
  /// **'To-do reminders'**
  String get notif_todoReminders;

  /// Settings > Notifications (plan 2026-12-03 Task 10): under the to-do reminders switch.
  ///
  /// In en, this message translates to:
  /// **'One morning reminder on the day a to-do is due.'**
  String get notif_todoRemindersSub;

  /// Settings > Notifications (plan 2026-12-03 Task 10): the goal nudges switch.
  ///
  /// In en, this message translates to:
  /// **'Goal nudges'**
  String get notif_goalNudges;

  /// Settings > Notifications (plan 2026-12-03 Task 10): under the goal nudges switch.
  ///
  /// In en, this message translates to:
  /// **'At most once a week, when a goal falls behind its pace.'**
  String get notif_goalNudgesSub;

  /// Dictation (plan 2026-12-03): the mic's name and tooltip while it isn't listening.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get dictation_dictate;

  /// Dictation (plan 2026-12-03): the mic's name and tooltip while it listens.
  ///
  /// In en, this message translates to:
  /// **'Stop dictating'**
  String get dictation_stop;

  /// Dictation (plan 2026-12-03): announced to a screen reader when dictation starts.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get dictation_listening;

  /// Dictation (plan 2026-12-03): announced to a screen reader when dictation stops.
  ///
  /// In en, this message translates to:
  /// **'Stopped dictating'**
  String get dictation_stopped;

  /// Dictation (plan 2026-12-03): the first-use explanation's title, before the microphone is asked for.
  ///
  /// In en, this message translates to:
  /// **'Talk instead of typing'**
  String get dictation_permissionTitle;

  /// Dictation (plan 2026-12-03): the first-use explanation's body (discloses the phone's own recogniser).
  ///
  /// In en, this message translates to:
  /// **'Attune turns what you say into text, right where you\'re writing. It listens only while the mic is on and doesn\'t record or keep anything you say. Your phone\'s own speech recognition does the listening, on the phone itself where it can; where it can\'t, your phone may use Apple\'s or Google\'s speech service, as the keyboard\'s own dictation does.'**
  String get dictation_permissionBody;

  /// Dictation (plan 2026-12-03): the first-use explanation's button that goes on to the system permission prompt.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get dictation_permissionContinue;

  /// Dictation (plan 2026-12-03): the first-use explanation's button that asks nothing.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get dictation_permissionNotNow;

  /// Dictation (plan 2026-12-03): calm message after the microphone wasn't allowed this time.
  ///
  /// In en, this message translates to:
  /// **'Dictation needs the microphone. Tap the mic again when you\'re ready.'**
  String get dictation_needsPermission;

  /// Dictation (plan 2026-12-03): calm message when permission can only be given in Settings.
  ///
  /// In en, this message translates to:
  /// **'Dictation needs the microphone and speech recognition. You can turn them on in Settings.'**
  String get dictation_needsPermissionInSettings;

  /// Dictation (plan 2026-12-03): button under the Settings message; opens the app's settings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get dictation_openSettings;

  /// Dictation (plan 2026-12-03): calm message when the phone has no speech recogniser.
  ///
  /// In en, this message translates to:
  /// **'Dictation isn\'t available on this phone.'**
  String get dictation_unavailable;

  /// Dictation (plan 2026-12-03): calm message when no words were heard.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t catch that. Try again when you\'re ready.'**
  String get dictation_noSpeech;

  /// Dictation (plan 2026-12-03): calm message after a network error; the field is unchanged.
  ///
  /// In en, this message translates to:
  /// **'Dictation isn\'t available right now. Your text is as you left it.'**
  String get dictation_network;

  /// Dictation (plan 2026-12-03): calm message when the recogniser is busy or failed to start.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s speech service is busy. Try again in a moment.'**
  String get dictation_busy;

  /// Dictation (plan 2026-12-03): calm message when a chat voice message holds the microphone.
  ///
  /// In en, this message translates to:
  /// **'Finish your voice message first.'**
  String get dictation_voiceMessageRecording;

  /// Dictation (plan 2026-12-03): calm message when dictated words were cut to fit the field.
  ///
  /// In en, this message translates to:
  /// **'That\'s as much as fits here.'**
  String get dictation_full;

  /// Dictation (plan 2026-12-03): calm message when the recogniser lacks the language.
  ///
  /// In en, this message translates to:
  /// **'Dictation isn\'t available in this language on this phone.'**
  String get dictation_languageUnavailable;

  /// Dictation (plan 2026-12-03): calm message when on-device recognition isn't available and the fallback is off.
  ///
  /// In en, this message translates to:
  /// **'Dictation needs your phone\'s offline speech for this language.'**
  String get dictation_offlineUnavailable;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: the title while it loads.
  ///
  /// In en, this message translates to:
  /// **'Set up your journal'**
  String get planningSetup_title;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: leaves the setup on every screen; the journal opens as it always has.
  ///
  /// In en, this message translates to:
  /// **'Skip setup'**
  String get planningSetup_skip;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 2 for an engaged couple.
  ///
  /// In en, this message translates to:
  /// **'When\'s the wedding?'**
  String get planningSetup_weddingQuestion;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 2 (engaged) hint.
  ///
  /// In en, this message translates to:
  /// **'It goes in Events, with a countdown to the day.'**
  String get planningSetup_weddingHint;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: the wedding date row.
  ///
  /// In en, this message translates to:
  /// **'The day'**
  String get planningSetup_weddingRow;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 2 for a long-distance couple.
  ///
  /// In en, this message translates to:
  /// **'When\'s your next visit?'**
  String get planningSetup_visitQuestion;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 2 (long distance) hint.
  ///
  /// In en, this message translates to:
  /// **'It goes in a plan for the visit, with a countdown.'**
  String get planningSetup_visitHint;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: the next visit date row.
  ///
  /// In en, this message translates to:
  /// **'Next visit'**
  String get planningSetup_visitRow;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a date row with nothing chosen yet.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get planningSetup_chooseDate;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 2 without a date; the plan is still made.
  ///
  /// In en, this message translates to:
  /// **'Not sure yet'**
  String get planningSetup_notSure;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 2 for a couple living together (choose any).
  ///
  /// In en, this message translates to:
  /// **'Which bills do you share?'**
  String get planningSetup_billsQuestion;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 2 (bills) hint.
  ///
  /// In en, this message translates to:
  /// **'This month\'s bills plan starts with these.'**
  String get planningSetup_billsHint;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a bill.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get planningSetup_billRent;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a bill.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get planningSetup_billElectricity;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a bill.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get planningSetup_billWater;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a bill.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get planningSetup_billInternet;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a bill.
  ///
  /// In en, this message translates to:
  /// **'TV'**
  String get planningSetup_billTv;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a bill not listed.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get planningSetup_billOther;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 2 for a dating couple (choose any).
  ///
  /// In en, this message translates to:
  /// **'What do you like doing on a date?'**
  String get planningSetup_ideasQuestion;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 2 (date ideas) hint.
  ///
  /// In en, this message translates to:
  /// **'They go on a list of date ideas.'**
  String get planningSetup_ideasHint;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a date idea.
  ///
  /// In en, this message translates to:
  /// **'Dinner out'**
  String get planningSetup_ideaDinnerOut;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a date idea.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get planningSetup_ideaMovies;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a date idea.
  ///
  /// In en, this message translates to:
  /// **'Cooking together'**
  String get planningSetup_ideaCooking;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a date idea.
  ///
  /// In en, this message translates to:
  /// **'Walks'**
  String get planningSetup_ideaWalks;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a date idea.
  ///
  /// In en, this message translates to:
  /// **'Live music'**
  String get planningSetup_ideaLiveMusic;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a date idea.
  ///
  /// In en, this message translates to:
  /// **'Games night'**
  String get planningSetup_ideaGamesNight;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: a date idea.
  ///
  /// In en, this message translates to:
  /// **'Trying new food'**
  String get planningSetup_ideaNewFood;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 3 (choose any, or none).
  ///
  /// In en, this message translates to:
  /// **'What\'s on your minds right now?'**
  String get planningSetup_picksQuestion;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 3 hint.
  ///
  /// In en, this message translates to:
  /// **'Choose any. Each one starts a plan.'**
  String get planningSetup_picksHint;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 3 answer.
  ///
  /// In en, this message translates to:
  /// **'A trip'**
  String get planningSetup_pickTrip;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 3 answer.
  ///
  /// In en, this message translates to:
  /// **'Saving for something'**
  String get planningSetup_pickSaving;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 3 answer.
  ///
  /// In en, this message translates to:
  /// **'Moving house'**
  String get planningSetup_pickMoving;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 3 answer.
  ///
  /// In en, this message translates to:
  /// **'Our wedding'**
  String get planningSetup_pickWedding;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 3 answer.
  ///
  /// In en, this message translates to:
  /// **'A baby on the way'**
  String get planningSetup_pickBaby;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 3 answer.
  ///
  /// In en, this message translates to:
  /// **'Everyday to-dos'**
  String get planningSetup_pickTodos;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: screen 3's button; makes the plans.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get planningSetup_finish;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: the setup call failed (nothing was made).
  ///
  /// In en, this message translates to:
  /// **'Your journal couldn\'t be set up just now. Check your connection and try again.'**
  String get planningSetup_failed;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: said once on the journal after finishing.
  ///
  /// In en, this message translates to:
  /// **'Your journal is ready.'**
  String get planningSetup_ready;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: said once when the partner (name unknown) got there first.
  ///
  /// In en, this message translates to:
  /// **'Your journal is already set up.'**
  String get planningSetup_alreadySetUp;

  /// Journal onboarding Spec 2 (plan 2026-12-03-journal-onboarding): the couples journal setup: said once to the partner who didn't set it up, or when the partner got there first. {name} is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'{name} set up your journal.'**
  String planningSetup_setUpBy(String name);

  /// Planning partner ticks (plan 2026-12-04-planning-partner-ticks): snackbar on Planning home when the partner ticked off one to-do since this person last looked. {name} is the partner's first name; {task} the to-do (shortened at 40 characters).
  ///
  /// In en, this message translates to:
  /// **'{name} ticked off \"{task}\".'**
  String partnerTicks_one(String name, String task);

  /// Planning partner ticks (plan 2026-12-04-planning-partner-ticks): snackbar when the partner ticked off several to-dos (count is always 2 or more). {name} is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'{name} ticked off {count} to-dos.'**
  String partnerTicks_many(String name, int count);

  /// Planning partner ticks (plan 2026-12-04-planning-partner-ticks): partnerTicks_one when the partner's name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Your partner ticked off \"{task}\".'**
  String partnerTicks_oneUnnamed(String task);

  /// Planning partner ticks (plan 2026-12-04-planning-partner-ticks): partnerTicks_many when the partner's name is unknown (count is always 2 or more).
  ///
  /// In en, this message translates to:
  /// **'Your partner ticked off {count} to-dos.'**
  String partnerTicks_manyUnnamed(int count);

  /// Planning partner ticks (plan 2026-12-04-planning-partner-ticks): snackbar action that opens the plan the ticked to-dos are in (only when they are all in one plan).
  ///
  /// In en, this message translates to:
  /// **'See'**
  String get partnerTicks_see;

  /// Games shell: shared label 'Play' used across every game's screens (GameText.play).
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get games_platform_play;

  /// Games shell: shared label 'Join' used across every game's screens (GameText.join).
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get games_platform_join;

  /// Games shell: shared label 'Your turn' used across every game's screens (GameText.yourTurn).
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get games_platform_yourTurn;

  /// Games shell: shared label 'Play again' used across every game's screens (GameText.playAgain).
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get games_platform_playAgain;

  /// Games shell: shared label 'Coming soon' used across every game's screens (GameText.comingSoon).
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get games_platform_comingSoon;

  /// Games shell: shared label 'Waiting for your partner' used across every game's screens (GameText.waitingForPartner).
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner'**
  String get games_platform_waitingForPartner;

  /// Games shell: shared label 'Send a reminder' used across every game's screens (GameText.remind).
  ///
  /// In en, this message translates to:
  /// **'Send a reminder'**
  String get games_platform_remind;

  /// Games shell: shared label 'Open game' used across every game's screens (GameText.openGame).
  ///
  /// In en, this message translates to:
  /// **'Open game'**
  String get games_platform_openGame;

  /// Games shell: shared label 'Games' used across every game's screens (GameText.games).
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get games_platform_games;

  /// Games shell: shared label 'This game is not available.' used across every game's screens (GameText.notAvailable).
  ///
  /// In en, this message translates to:
  /// **'This game is not available.'**
  String get games_platform_notAvailable;

  /// Games shell: shared label 'The game could not start. Try again.' used across every game's screens (GameText.couldNotStart).
  ///
  /// In en, this message translates to:
  /// **'The game could not start. Try again.'**
  String get games_platform_couldNotStart;

  /// Games shell: shared label 'This game unlocks when a relationship is active.' used across every game's screens (GameText.needsRelationship).
  ///
  /// In en, this message translates to:
  /// **'This game unlocks when a relationship is active.'**
  String get games_platform_needsRelationship;

  /// Games shell: shared label 'Not played yet' used across every game's screens (GameText.notPlayedYet).
  ///
  /// In en, this message translates to:
  /// **'Not played yet'**
  String get games_platform_notPlayedYet;

  /// Games shell: shared label 'More games' used across every game's screens (GameText.moreGames).
  ///
  /// In en, this message translates to:
  /// **'More games'**
  String get games_platform_moreGames;

  /// Games shell: shared label 'Continue' used across every game's screens (GameText.continueTitle).
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get games_platform_continueTitle;

  /// Games shell: shared label 'Continue playing' used across every game's screens (GameText.continuePlaying).
  ///
  /// In en, this message translates to:
  /// **'Continue playing'**
  String get games_platform_continuePlaying;

  /// Games shell: shared label 'Previously played' used across every game's screens (GameText.previouslyPlayed).
  ///
  /// In en, this message translates to:
  /// **'Previously played'**
  String get games_platform_previouslyPlayed;

  /// Games shell: shared label 'Play together' used across every game's screens (GameText.playTogether).
  ///
  /// In en, this message translates to:
  /// **'Play together'**
  String get games_platform_playTogether;

  /// Games shell: shared label 'Back' used across every game's screens (GameText.back).
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get games_platform_back;

  /// Games shell: shared label 'Settings' used across every game's screens (GameText.settings).
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get games_platform_settings;

  /// Games shell: shared label 'How to play' used across every game's screens (GameText.howToPlay).
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get games_platform_howToPlay;

  /// Games shell: shared label 'Close' used across every game's screens (GameText.close).
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get games_platform_close;

  /// Games shell: shared label 'General' used across every game's screens (GameText.general).
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get games_platform_general;

  /// Games shell: shared label 'Support' used across every game's screens (GameText.support).
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get games_platform_support;

  /// Games shell: shared label 'Sound effects' used across every game's screens (GameText.soundEffects).
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get games_platform_soundEffects;

  /// Games shell: shared label 'Taps, reveals and wins' used across every game's screens (GameText.soundEffectsHint).
  ///
  /// In en, this message translates to:
  /// **'Taps, reveals and wins'**
  String get games_platform_soundEffectsHint;

  /// Games shell: shared label 'Music' used across every game's screens (GameText.music).
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get games_platform_music;

  /// Games shell: shared label 'A soft tune while you play' used across every game's screens (GameText.musicHint).
  ///
  /// In en, this message translates to:
  /// **'A soft tune while you play'**
  String get games_platform_musicHint;

  /// Games shell: shared label 'Vibration' used across every game's screens (GameText.haptics).
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get games_platform_haptics;

  /// Games shell: shared label 'A small tap you can feel' used across every game's screens (GameText.hapticsHint).
  ///
  /// In en, this message translates to:
  /// **'A small tap you can feel'**
  String get games_platform_hapticsHint;

  /// Games shell: shared label 'Report a problem' used across every game's screens (GameText.reportProblem).
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get games_platform_reportProblem;

  /// Games shell: shared label 'Leave game' used across every game's screens (GameText.leaveGame).
  ///
  /// In en, this message translates to:
  /// **'Leave game'**
  String get games_platform_leaveGame;

  /// Games shell: shared label 'Stay' used across every game's screens (GameText.stay).
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get games_platform_stay;

  /// Games shell: shared label 'Next' used across every game's screens (GameText.next).
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get games_platform_next;

  /// Games shell: shared label 'Skip' used across every game's screens (GameText.skip).
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get games_platform_skip;

  /// Games shell: shared label 'Got it' used across every game's screens (GameText.gotIt).
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get games_platform_gotIt;

  /// Games shell: shared label 'Back to games' used across every game's screens (GameText.backToGames).
  ///
  /// In en, this message translates to:
  /// **'Back to games'**
  String get games_platform_backToGames;

  /// Games shell: shared label 'Something went wrong.' used across every game's screens (GameText.somethingWentWrong).
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get games_platform_somethingWentWrong;

  /// Games shell: shared label 'Try again' used across every game's screens (GameText.tryAgain).
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get games_platform_tryAgain;

  /// Games shell: shared label 'Please sign in to continue.' used across every game's screens (GameText.signInToContinue).
  ///
  /// In en, this message translates to:
  /// **'Please sign in to continue.'**
  String get games_platform_signInToContinue;

  /// Games shell: shared label 'That did not go through. Try again.' used across every game's screens (GameText.notThrough).
  ///
  /// In en, this message translates to:
  /// **'That did not go through. Try again.'**
  String get games_platform_notThrough;

  /// Games shell: shared label 'Working' used across every game's screens (GameText.working).
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get games_platform_working;

  /// Games shell: Shown while the partner has to act; {name} is the partner's first name or the words your partner.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}'**
  String games_platform_waitingFor(String name);

  /// Games shell: A numbered entry on the games landing page, for example 3. Chess.
  ///
  /// In en, this message translates to:
  /// **'{number}. {title}'**
  String games_platform_entryNumber(int number, String title);

  /// Games shell: Round progress label.
  ///
  /// In en, this message translates to:
  /// **'Round {round} of {total}'**
  String games_platform_roundOf(int round, int total);

  /// Games shell: Landing page: when the pair last played; {date} is a formatted date.
  ///
  /// In en, this message translates to:
  /// **'Last played {date}'**
  String games_platform_lastPlayedOn(String date);

  /// Games shell: Landing page heading; {name} is the partner's first name or the words your partner.
  ///
  /// In en, this message translates to:
  /// **'Play with {name}'**
  String games_platform_playWith(String name);

  /// Games shell: Semantics label for a game card that is not out yet; {title} is the game name.
  ///
  /// In en, this message translates to:
  /// **'{title}, coming soon'**
  String games_platform_comingSoonNamed(String title);

  /// Landing page: how many times the pair played a game.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Played once} other{Played {n} times}}'**
  String games_platform_playedTimes(int n);

  /// Games: the stand-in used inside a sentence when the partner's name is unknown.
  ///
  /// In en, this message translates to:
  /// **'your partner'**
  String get games_platform_partnerLabel;

  /// Games: the stand-in at the start of a sentence when the partner's name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Your partner'**
  String get games_platform_partnerLabelStart;

  /// Game name shown in the games hub, landing pages and chat cards.
  ///
  /// In en, this message translates to:
  /// **'This or That'**
  String get games_platform_name_thisOrThat;

  /// Game name shown in the games hub, landing pages and chat cards.
  ///
  /// In en, this message translates to:
  /// **'Truth or Dare'**
  String get games_platform_name_truthOrDare;

  /// Game name shown in the games hub, landing pages and chat cards.
  ///
  /// In en, this message translates to:
  /// **'36 Questions'**
  String get games_platform_name_thirtySix;

  /// Game name (coming soon) shown in the games hub and chat cards.
  ///
  /// In en, this message translates to:
  /// **'Mirror'**
  String get games_platform_name_mirror;

  /// Game name (coming soon) shown in the games hub and chat cards.
  ///
  /// In en, this message translates to:
  /// **'Sliding Scale'**
  String get games_platform_name_slidingScale;

  /// Game name (coming soon) shown in the games hub and chat cards.
  ///
  /// In en, this message translates to:
  /// **'Scenario'**
  String get games_platform_name_scenario;

  /// Game name (coming soon) shown in the games hub and chat cards.
  ///
  /// In en, this message translates to:
  /// **'Love Map'**
  String get games_platform_name_loveMap;

  /// Game name shown in the games hub, landing pages and chat cards.
  ///
  /// In en, this message translates to:
  /// **'Paint Ball'**
  String get games_platform_name_paintBall;

  /// Game name shown in the games hub, landing pages and chat cards.
  ///
  /// In en, this message translates to:
  /// **'Snakes and Ladders'**
  String get games_platform_name_snakes;

  /// Game name shown in the games hub, landing pages and chat cards.
  ///
  /// In en, this message translates to:
  /// **'Chess'**
  String get games_platform_name_chess;

  /// Game name shown in the games hub, landing pages and chat cards.
  ///
  /// In en, this message translates to:
  /// **'Pool'**
  String get games_platform_name_pool;

  /// Game name shown in the games hub, landing pages and chat cards.
  ///
  /// In en, this message translates to:
  /// **'Word Hunt'**
  String get games_platform_name_wordHunt;

  /// Game name (coming soon, not openable) for the Never Have I Ever game.
  ///
  /// In en, this message translates to:
  /// **'Never Have I Ever'**
  String get games_platform_name_neverHaveIEver;

  /// One-line description under the This or That game name on its hub card and landing page.
  ///
  /// In en, this message translates to:
  /// **'Quick choices, shared reveals'**
  String get games_platform_tagline_thisOrThat;

  /// One-line description under the Truth or Dare game name on its hub card and landing page.
  ///
  /// In en, this message translates to:
  /// **'Playful prompts for two'**
  String get games_platform_tagline_truthOrDare;

  /// One-line description under the 36 Questions game name on its hub card and landing page.
  ///
  /// In en, this message translates to:
  /// **'A slow, guided way to feel closer'**
  String get games_platform_tagline_thirtySix;

  /// One-line description under the Word Hunt game name on its hub card and landing page.
  ///
  /// In en, this message translates to:
  /// **'One hidden word. Find it your own way.'**
  String get games_platform_tagline_wordHunt;

  /// One-line description under the Snakes and Ladders game name on its hub card and landing page.
  ///
  /// In en, this message translates to:
  /// **'No questions, just a die'**
  String get games_platform_tagline_snakes;

  /// One-line description under the Chess game name on its hub card and landing page.
  ///
  /// In en, this message translates to:
  /// **'The old game of kings, a move whenever you have a minute'**
  String get games_platform_tagline_chess;

  /// One-line description under the Pool game name on its hub card and landing page.
  ///
  /// In en, this message translates to:
  /// **'8-ball, one shot at a time'**
  String get games_platform_tagline_pool;

  /// One-line description under the Mirror game name (coming soon).
  ///
  /// In en, this message translates to:
  /// **'How well do you read each other right now?'**
  String get games_platform_tagline_mirror;

  /// One-line description under the Sliding Scale game name (coming soon).
  ///
  /// In en, this message translates to:
  /// **'Where you each land on what matters'**
  String get games_platform_tagline_slidingScale;

  /// One-line description under the Scenario game name (coming soon).
  ///
  /// In en, this message translates to:
  /// **'What you would each do, and why'**
  String get games_platform_tagline_scenario;

  /// One-line description under the Love Map game name (coming soon).
  ///
  /// In en, this message translates to:
  /// **'Their inner world, a few prompts at a time'**
  String get games_platform_tagline_loveMap;

  /// One-line description under the Paint Ball game name (coming soon).
  ///
  /// In en, this message translates to:
  /// **'Turn-based color battle'**
  String get games_platform_tagline_paintBall;

  /// One-line description under the Never Have I Ever game name (coming soon).
  ///
  /// In en, this message translates to:
  /// **'Light confessions and laughs'**
  String get games_platform_tagline_neverHaveIEver;

  /// Shelf name on the games hub that groups Chess, Pool, Snakes and Ladders and Word Hunt; also the small chip on their landing pages.
  ///
  /// In en, this message translates to:
  /// **'Arcade'**
  String get games_platform_collection_arcade;

  /// Shelf name on the games hub for quick games such as This or That.
  ///
  /// In en, this message translates to:
  /// **'Quick play'**
  String get games_platform_collection_quickPlay;

  /// Shelf name on the games hub for playful games such as Truth or Dare.
  ///
  /// In en, this message translates to:
  /// **'Fun and playful'**
  String get games_platform_collection_funAndPlayful;

  /// Shelf name on the games hub for deeper games such as 36 Questions.
  ///
  /// In en, this message translates to:
  /// **'Go deeper'**
  String get games_platform_collection_goDeeper;

  /// Screen reader label of a game card that needs a paid plan; {label} is the card's own label (game name, or name and tagline).
  ///
  /// In en, this message translates to:
  /// **'{label}, Plus feature'**
  String games_platform_plusFeature(String label);

  /// Screen reader label of a large game card: the game name, then its tagline.
  ///
  /// In en, this message translates to:
  /// **'{title}, {tagline}'**
  String games_platform_titleAndTagline(String title, String tagline);

  /// Screen reader label of a game row on the hub: the game name, then where the game stands (for example Your turn).
  ///
  /// In en, this message translates to:
  /// **'{title}, {status}'**
  String games_platform_titleAndStatus(String title, String status);

  /// Joins a list of items into a spoken phrase; {start} is the earlier items already joined with commas, {last} is the final item.
  ///
  /// In en, this message translates to:
  /// **'{start} and {last}'**
  String games_platform_listAnd(String start, String last);

  /// The separator placed between items of a spoken list, with a trailing space.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get games_platform_listComma;

  /// Chat game card line for the player who was invited to a game.
  ///
  /// In en, this message translates to:
  /// **'Let\'s play!'**
  String get games_platform_cardLetsPlay;

  /// Chat game card line for This or That when both players have answered and the reveal is waiting to be watched.
  ///
  /// In en, this message translates to:
  /// **'Reveal ready'**
  String get games_platform_cardRevealReady;

  /// Chat game card line for a finished game with no winner.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get games_platform_cardFinished;

  /// Chat game card line for the viewer who won the game.
  ///
  /// In en, this message translates to:
  /// **'You won!'**
  String get games_platform_cardYouWon;

  /// Chat game card line for the viewer who lost the game.
  ///
  /// In en, this message translates to:
  /// **'You lost'**
  String get games_platform_cardYouLost;

  /// Chat game card line for a game that was ended before it finished.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get games_platform_cardEnded;

  /// Chat game card line for This or That: it is the viewer's turn; {answered} cards answered out of {total}.
  ///
  /// In en, this message translates to:
  /// **'Your turn · {answered} of {total}'**
  String games_platform_cardYourTurnCount(int answered, int total);

  /// Chat game card line when a game is open and no one in particular has to move.
  ///
  /// In en, this message translates to:
  /// **'Tap to play'**
  String get games_platform_cardTapToPlay;

  /// Chat game card line when it is the viewer's move.
  ///
  /// In en, this message translates to:
  /// **'Your move'**
  String get games_platform_cardYourMove;

  /// Chat game card line when it is the partner's move; {name} is the partner's name or the words your partner.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s move'**
  String games_platform_cardTheirMove(String name);

  /// Chat game card line for a game in a state the app does not name.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get games_platform_cardInProgress;

  /// Chat game card line for 36 Questions: how many of the partner's answers are waiting to be read.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 answer to read} other{{n} answers to read}}'**
  String games_platform_cardAnswersToRead(int n);

  /// Chat game card line when its game no longer exists or can no longer be read.
  ///
  /// In en, this message translates to:
  /// **'No longer available'**
  String get games_platform_cardGone;

  /// Chat game card line for a game this version of the app cannot open.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get games_platform_cardUnavailable;

  /// Chat game card title when the game type is not known.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get games_platform_cardGame;

  /// Chat game card line when the game could not be loaded, for example offline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load right now'**
  String get games_platform_cardCouldNotLoad;

  /// Screen reader label of a chat game card: the game name, then the card line.
  ///
  /// In en, this message translates to:
  /// **'{title}. {label}'**
  String games_platform_cardSemantics(String title, String label);

  /// Screen reader label of the round hand-off screen: tapping anywhere returns to the chat.
  ///
  /// In en, this message translates to:
  /// **'Back to chat'**
  String get games_platform_backToChat;

  /// Line under the game name on the staged game in the chat composer.
  ///
  /// In en, this message translates to:
  /// **'Invite them to play'**
  String get games_platform_inviteSubtitle;

  /// Screen reader label of the button that takes the staged game off the chat composer.
  ///
  /// In en, this message translates to:
  /// **'Remove game invitation'**
  String get games_platform_removeInvite;

  /// Shown under the chat composer when a game invitation could not be sent.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Check your connection.'**
  String get games_platform_inviteCouldNotSend;

  /// Shown under the chat composer when starting a new 36 Questions journey needs a paid plan (Plus).
  ///
  /// In en, this message translates to:
  /// **'Starting a new 36 Questions journey is part of Plus. See Settings > Plan.'**
  String get games_platform_invitePlus;

  /// Chess: the name of the white side, used in sentences such as You play White.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get games_chess_side_white;

  /// Chess: the name of the black side, used in sentences such as You play Black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get games_chess_side_black;

  /// Chess: the piece called a pawn, written in lower case inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'pawn'**
  String get games_chess_kind_pawn;

  /// Chess: the piece called a knight, written in lower case inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'knight'**
  String get games_chess_kind_knight;

  /// Chess: the piece called a bishop, written in lower case inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'bishop'**
  String get games_chess_kind_bishop;

  /// Chess: the piece called a rook, written in lower case inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'rook'**
  String get games_chess_kind_rook;

  /// Chess: the piece called a queen, written in lower case inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'queen'**
  String get games_chess_kind_queen;

  /// Chess: the piece called a king, written in lower case inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'king'**
  String get games_chess_kind_king;

  /// Chess: the pawn's heading on the How the pieces move sheet.
  ///
  /// In en, this message translates to:
  /// **'Pawn'**
  String get games_chess_pieceTitle_pawn;

  /// Chess: the knight's heading on the How the pieces move sheet.
  ///
  /// In en, this message translates to:
  /// **'Knight'**
  String get games_chess_pieceTitle_knight;

  /// Chess: the bishop's heading on the How the pieces move sheet.
  ///
  /// In en, this message translates to:
  /// **'Bishop'**
  String get games_chess_pieceTitle_bishop;

  /// Chess: the rook's heading on the How the pieces move sheet.
  ///
  /// In en, this message translates to:
  /// **'Rook'**
  String get games_chess_pieceTitle_rook;

  /// Chess: the queen's heading on the How the pieces move sheet.
  ///
  /// In en, this message translates to:
  /// **'Queen'**
  String get games_chess_pieceTitle_queen;

  /// Chess: the king's heading on the How the pieces move sheet.
  ///
  /// In en, this message translates to:
  /// **'King'**
  String get games_chess_pieceTitle_king;

  /// Chess: screen reader label of an empty square the picked-up piece can move to; {piece} is the piece's name, {square} such as e4.
  ///
  /// In en, this message translates to:
  /// **'Move {piece} to {square}'**
  String games_chess_squareMoveTo(String piece, String square);

  /// Chess: screen reader label of a square where the picked-up piece can take another piece; {taken} is the name of the piece taken.
  ///
  /// In en, this message translates to:
  /// **'Move {piece} to {square} and capture the {taken}'**
  String games_chess_squareMoveToCapture(String piece, String square, String taken);

  /// Chess: screen reader label of an empty square, such as e4, empty.
  ///
  /// In en, this message translates to:
  /// **'{square}, empty'**
  String games_chess_squareEmpty(String square);

  /// Chess: screen reader label of a square holding a piece; {state} is selected, inCheck, both or none.
  ///
  /// In en, this message translates to:
  /// **'{side} {piece} on {square}{state, select, selected{, selected} inCheck{, in check} both{, selected, in check} other{}}'**
  String games_chess_squareOccupied(String side, String piece, String square, String state);

  /// Chess: status line when it is the viewer's move.
  ///
  /// In en, this message translates to:
  /// **'It is your move.'**
  String get games_chess_yourMove;

  /// Chess: status line when it is the partner's move; {name} is the partner's name or the words your partner.
  ///
  /// In en, this message translates to:
  /// **'It is {name}\'s move.'**
  String games_chess_theirMove(String name);

  /// Chess: tells the viewer which side they play; {side} is White or Black.
  ///
  /// In en, this message translates to:
  /// **'You play {side}.'**
  String games_chess_youPlay(String side);

  /// Chess: caption under the Join button on the landing page; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} started a game'**
  String games_chess_captionInvited(String name);

  /// Chess: caption under the button on the landing page after the viewer sent an invitation.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent'**
  String get games_chess_captionInvitationSent;

  /// Chess: row on the landing page that opens the last finished game.
  ///
  /// In en, this message translates to:
  /// **'See the last game'**
  String get games_chess_seeLastGame;

  /// Chess: row on the landing page that opens the list of past games, and that list's title.
  ///
  /// In en, this message translates to:
  /// **'Past games'**
  String get games_chess_pastGames;

  /// Chess: shown when too many games were started in a short time.
  ///
  /// In en, this message translates to:
  /// **'That is enough new games for now. Try again in a little while.'**
  String get games_chess_tooManyGames;

  /// Chess: shown when the opened game does not exist or cannot be read.
  ///
  /// In en, this message translates to:
  /// **'This game of chess could not be found.'**
  String get games_chess_notFoundTitle;

  /// Chess: title of a game that ended before anyone moved.
  ///
  /// In en, this message translates to:
  /// **'This game of chess ended before it was played.'**
  String get games_chess_endedUnplayedTitle;

  /// Chess: line under the title of a game that ended before anyone moved.
  ///
  /// In en, this message translates to:
  /// **'Start a new one from Chess whenever you like.'**
  String get games_chess_endedUnplayedBody;

  /// Chess: title of a game that was ended after some moves, with no result.
  ///
  /// In en, this message translates to:
  /// **'This game of chess ended before it was finished.'**
  String get games_chess_endedTitle;

  /// Chess: line under the title of a game that was ended after some moves.
  ///
  /// In en, this message translates to:
  /// **'This game ended after {moves, plural, =1{1 move} other{{moves} moves}}, with no winner.'**
  String games_chess_endedBody(int moves);

  /// Chess: line under the title of a game that lapsed because nobody moved for 14 days.
  ///
  /// In en, this message translates to:
  /// **'Nobody moved for 14 days, so this game ended after {moves, plural, =1{1 move} other{{moves} moves}}, with no winner.'**
  String games_chess_endedBodyLapsed(int moves);

  /// Chess: first rule in How to play.
  ///
  /// In en, this message translates to:
  /// **'You and your partner take turns to move one piece. White moves first.'**
  String get games_chess_howToPlay1;

  /// Chess: second rule in How to play.
  ///
  /// In en, this message translates to:
  /// **'Touch one of your pieces to see every square it can go to.'**
  String get games_chess_howToPlay2;

  /// Chess: third rule in How to play.
  ///
  /// In en, this message translates to:
  /// **'You win by checkmate: your partner\'s king is attacked and cannot get away.'**
  String get games_chess_howToPlay3;

  /// Chess: fourth rule in How to play.
  ///
  /// In en, this message translates to:
  /// **'There is no clock. Move whenever you have a minute, and your partner is told it is their move.'**
  String get games_chess_howToPlay4;

  /// Chess: fifth rule in How to play; the button shows a graduation cap.
  ///
  /// In en, this message translates to:
  /// **'Tap the round button with the cap beside your name to see how each piece moves.'**
  String get games_chess_howToPlay5;

  /// Chess: chat card line for a game that ended in a draw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get games_chess_cardDraw;

  /// Chess: shown in Past games when there are none.
  ///
  /// In en, this message translates to:
  /// **'No finished games yet.'**
  String get games_chess_pastGamesEmpty;

  /// Chess: shown in Past games when the list could not be read.
  ///
  /// In en, this message translates to:
  /// **'Past games could not be loaded.'**
  String get games_chess_pastGamesFailed;

  /// Chess: Past games row for a game drawn by stalemate.
  ///
  /// In en, this message translates to:
  /// **'A draw by stalemate'**
  String get games_chess_pastDrawStalemate;

  /// Chess: Past games row for a game drawn by agreement.
  ///
  /// In en, this message translates to:
  /// **'A draw you agreed'**
  String get games_chess_pastDrawAgreed;

  /// Chess: Past games row for a draw by repeating a position three times.
  ///
  /// In en, this message translates to:
  /// **'A draw when a position came up three times'**
  String get games_chess_pastDrawRepetition;

  /// Chess: Past games row for a draw by the 75-move rule.
  ///
  /// In en, this message translates to:
  /// **'A draw after 75 moves each with no capture or pawn move'**
  String get games_chess_pastDraw75;

  /// Chess: Past games row for a draw because neither side can give checkmate.
  ///
  /// In en, this message translates to:
  /// **'A draw with too few pieces left to win'**
  String get games_chess_pastDrawInsufficient;

  /// Chess: Past games row for a draw whose reason is not known.
  ///
  /// In en, this message translates to:
  /// **'A draw'**
  String get games_chess_pastDraw;

  /// Chess: Past games row when the partner resigned; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} resigned'**
  String games_chess_pastResignedThem(String name);

  /// Chess: Past games row when the viewer resigned.
  ///
  /// In en, this message translates to:
  /// **'You resigned'**
  String get games_chess_pastResignedYou;

  /// Chess: Past games row when the viewer won by checkmate.
  ///
  /// In en, this message translates to:
  /// **'You won by checkmate'**
  String get games_chess_pastWonMate;

  /// Chess: Past games row when the partner won by checkmate; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} won by checkmate'**
  String games_chess_pastLostMate(String name);

  /// Chess: screen reader label of a Past games row; {date} is the shown date and {line} how the game ended.
  ///
  /// In en, this message translates to:
  /// **'Game of {date}. {line}'**
  String games_chess_pastGameLabel(String date, String line);

  /// Chess: status sentence when the viewer's king is attacked.
  ///
  /// In en, this message translates to:
  /// **'You are in check.'**
  String get games_chess_youInCheck;

  /// Chess: status sentence when the partner's king is attacked; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} is in check.'**
  String games_chess_theyInCheck(String name);

  /// Chess: the bold name of the viewer's own player row.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get games_chess_you;

  /// Chess: one captured piece in a spoken list, such as a pawn and a knight.
  ///
  /// In en, this message translates to:
  /// **'a {piece}'**
  String games_chess_takenItem(String piece);

  /// Chess: said in place of the list of captured pieces when a player has taken none.
  ///
  /// In en, this message translates to:
  /// **'nothing yet'**
  String get games_chess_takenNothing;

  /// Chess: screen reader label of the viewer's player row; {taken} is a list of pieces or nothing yet.
  ///
  /// In en, this message translates to:
  /// **'You play {side} and have taken {taken}.'**
  String games_chess_playerRowMine(String side, String taken);

  /// Chess: screen reader label of the partner's player row.
  ///
  /// In en, this message translates to:
  /// **'{name} plays {side} and has taken {taken}.'**
  String games_chess_playerRowTheirs(String name, String side, String taken);

  /// Chess: shown under the tick once a move has gone through.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get games_chess_moveSent;

  /// Chess: shown when a move could not be sent.
  ///
  /// In en, this message translates to:
  /// **'Your move did not send. Check your connection and try again.'**
  String get games_chess_moveNotSent;

  /// Chess: shown when the server refused a move.
  ///
  /// In en, this message translates to:
  /// **'That move was not accepted, so nothing has changed.'**
  String get games_chess_moveNotAccepted;

  /// Chess: title of the promotion picker.
  ///
  /// In en, this message translates to:
  /// **'Your pawn has reached the last row. Choose the piece it becomes.'**
  String get games_chess_promotionTitle;

  /// Chess: label of a promotion choice; {piece} is queen, rook, bishop or knight.
  ///
  /// In en, this message translates to:
  /// **'Promote to a {piece}'**
  String games_chess_promoteTo(String piece);

  /// Chess: button that offers the partner a draw.
  ///
  /// In en, this message translates to:
  /// **'Offer a draw'**
  String get games_chess_offerDraw;

  /// Chess: question before a draw offer is sent; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Offer {name} a draw?'**
  String games_chess_offerDrawTitle(String name);

  /// Chess: what offering a draw means.
  ///
  /// In en, this message translates to:
  /// **'If they accept, the game ends with no winner.'**
  String get games_chess_offerDrawBody;

  /// Chess: line shown while the viewer's draw offer is open; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'You offered a draw. {name} can accept it or keep playing.'**
  String games_chess_drawOffered(String name);

  /// Chess: line shown after the partner kept playing instead of accepting a draw.
  ///
  /// In en, this message translates to:
  /// **'{name} kept playing, so the game goes on.'**
  String games_chess_drawDeclined(String name);

  /// Chess: line shown while the partner's draw offer is open.
  ///
  /// In en, this message translates to:
  /// **'{name} offers a draw.'**
  String games_chess_drawOfferFrom(String name);

  /// Chess: button that accepts the partner's draw offer.
  ///
  /// In en, this message translates to:
  /// **'Accept the draw'**
  String get games_chess_acceptDraw;

  /// Chess: button that declines the partner's draw offer by playing on.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get games_chess_declineDraw;

  /// Chess: shown when a draw offer is made too soon after another.
  ///
  /// In en, this message translates to:
  /// **'You can offer a draw again after you have each made another move.'**
  String get games_chess_drawTooSoon;

  /// Chess: shown when a draw offer or answer could not be sent.
  ///
  /// In en, this message translates to:
  /// **'That did not send. Check your connection and try again.'**
  String get games_chess_drawNotSent;

  /// Chess: shown when the partner moved before the draw offer arrived.
  ///
  /// In en, this message translates to:
  /// **'The board changed, so your draw offer was not sent.'**
  String get games_chess_drawOfferStale;

  /// Chess: word spelled in tiles on the result screen after a checkmate.
  ///
  /// In en, this message translates to:
  /// **'CHECKMATE'**
  String get games_chess_resultWordCheckmate;

  /// Chess: word spelled in tiles on the result screen after a resignation.
  ///
  /// In en, this message translates to:
  /// **'RESIGNED'**
  String get games_chess_resultWordResigned;

  /// Chess: word spelled in tiles on the result screen after a stalemate.
  ///
  /// In en, this message translates to:
  /// **'STALEMATE'**
  String get games_chess_resultWordStalemate;

  /// Chess: word spelled in tiles on the result screen after a draw.
  ///
  /// In en, this message translates to:
  /// **'DRAW'**
  String get games_chess_resultWordDraw;

  /// Chess: word spelled in tiles on the result screen for a game whose ending is not known.
  ///
  /// In en, this message translates to:
  /// **'OVER'**
  String get games_chess_resultWordOver;

  /// Chess: result headline for a checkmate with no winner named.
  ///
  /// In en, this message translates to:
  /// **'Checkmate.'**
  String get games_chess_resultCheckmate;

  /// Chess: result headline when the viewer won by checkmate.
  ///
  /// In en, this message translates to:
  /// **'Checkmate. You won.'**
  String get games_chess_resultCheckmateWon;

  /// Chess: result headline when the partner won by checkmate.
  ///
  /// In en, this message translates to:
  /// **'Checkmate. {name} won.'**
  String games_chess_resultCheckmateLost(String name);

  /// Chess: result headline when the partner resigned.
  ///
  /// In en, this message translates to:
  /// **'{name} resigned, so you won.'**
  String games_chess_resultResignedWon(String name);

  /// Chess: result headline when the viewer resigned; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'You resigned, so {name} won.'**
  String games_chess_resultResignedLost(String name);

  /// Chess: result headline for a stalemate when it is the viewer's turn.
  ///
  /// In en, this message translates to:
  /// **'It is a draw by stalemate: you have no move you are allowed to make, and you are not in check.'**
  String get games_chess_resultStalemateMine;

  /// Chess: result headline for a stalemate when it is the partner's turn.
  ///
  /// In en, this message translates to:
  /// **'It is a draw by stalemate: {name} has no move they are allowed to make, and is not in check.'**
  String games_chess_resultStalemateTheirs(String name);

  /// Chess: result headline for a draw by agreement.
  ///
  /// In en, this message translates to:
  /// **'You agreed a draw.'**
  String get games_chess_resultAgreed;

  /// Chess: result headline for a draw by repetition.
  ///
  /// In en, this message translates to:
  /// **'It is a draw, because the same position came up three times.'**
  String get games_chess_resultRepetition;

  /// Chess: result headline for a draw by the 75-move rule.
  ///
  /// In en, this message translates to:
  /// **'It is a draw, because 75 moves each went by with no capture and no pawn move.'**
  String get games_chess_result75;

  /// Chess: result headline for a draw because neither side can give checkmate.
  ///
  /// In en, this message translates to:
  /// **'It is a draw, because neither of you has enough pieces left to give checkmate.'**
  String get games_chess_resultInsufficient;

  /// Chess: result headline for a finished game whose ending this app does not know.
  ///
  /// In en, this message translates to:
  /// **'This game of chess is over.'**
  String get games_chess_resultOver;

  /// Chess: line under the final position on the result screen.
  ///
  /// In en, this message translates to:
  /// **'The game took {moves, plural, =1{1 move} other{{moves} moves}}.'**
  String games_chess_movesPlayed(int moves);

  /// Chess: button that ends a game before both players moved.
  ///
  /// In en, this message translates to:
  /// **'End game'**
  String get games_chess_endGame;

  /// Chess: title of the question before ending a game.
  ///
  /// In en, this message translates to:
  /// **'End this game?'**
  String get games_chess_endGameTitle;

  /// Chess: what ending a game before two moves means.
  ///
  /// In en, this message translates to:
  /// **'You have not both made a move yet, so this game will end with no result.'**
  String get games_chess_endGameBody;

  /// Chess: button that resigns the game.
  ///
  /// In en, this message translates to:
  /// **'Resign'**
  String get games_chess_resign;

  /// Chess: title of the question before resigning.
  ///
  /// In en, this message translates to:
  /// **'Resign this game?'**
  String get games_chess_resignTitle;

  /// Chess: what resigning means; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'If you resign, {name} wins the game.'**
  String games_chess_resignBody(String name);

  /// Chess: button that cancels leaving the game.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get games_chess_keepPlaying;

  /// Chess: shown when ending or resigning could not be sent.
  ///
  /// In en, this message translates to:
  /// **'That did not send. Check your connection and try again.'**
  String get games_chess_leaveFailed;

  /// Chess: invitation line when the viewer plays White.
  ///
  /// In en, this message translates to:
  /// **'You play White and move first'**
  String get games_chess_inviteYouAreWhite;

  /// Chess: invitation line when the partner plays White; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} plays White and moves first'**
  String games_chess_inviteYouAreBlack(String name);

  /// Chess: invitation line saying the game has no clock.
  ///
  /// In en, this message translates to:
  /// **'No clock'**
  String get games_chess_inviteNoClock;

  /// Chess: invitation line saying the board shows where each piece can go.
  ///
  /// In en, this message translates to:
  /// **'Shows where each piece can go'**
  String get games_chess_inviteShowsMoves;

  /// Chess: heading after the viewer sent an invitation; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to join'**
  String games_chess_inviteSentHeading(String name);

  /// Chess: heading of an invitation received; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to play chess with you'**
  String games_chess_inviteHeading(String name);

  /// Chess: tip on the invitation screen.
  ///
  /// In en, this message translates to:
  /// **'New to chess? Touch any piece and the board shows where it can go.'**
  String get games_chess_inviteNote;

  /// Chess: status pill on the invitation screen of the player who was invited.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get games_chess_inviteWaitingForYou;

  /// Chess: button that turns down an invitation for now.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get games_chess_notNow;

  /// Chess: button that cancels the invitation the viewer sent.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get games_chess_cancelInvitation;

  /// Chess: shown when joining a game failed.
  ///
  /// In en, this message translates to:
  /// **'You could not join. Try again.'**
  String get games_chess_joinFailed;

  /// Chess: how a pawn moves.
  ///
  /// In en, this message translates to:
  /// **'A pawn moves one square straight ahead, or two on its first move, and it captures one square diagonally.'**
  String get games_chess_shapePawn;

  /// Chess: how a knight moves.
  ///
  /// In en, this message translates to:
  /// **'A knight moves in an L: two squares one way, then one square to the side.'**
  String get games_chess_shapeKnight;

  /// Chess: how a bishop moves.
  ///
  /// In en, this message translates to:
  /// **'A bishop moves diagonally, as far as the way is clear.'**
  String get games_chess_shapeBishop;

  /// Chess: how a rook moves.
  ///
  /// In en, this message translates to:
  /// **'A rook moves in a straight line, along a row or a column, as far as the way is clear.'**
  String get games_chess_shapeRook;

  /// Chess: how a queen moves.
  ///
  /// In en, this message translates to:
  /// **'A queen moves in a straight line or diagonally, as far as the way is clear.'**
  String get games_chess_shapeQueen;

  /// Chess: how a king moves.
  ///
  /// In en, this message translates to:
  /// **'A king moves one square in any direction.'**
  String get games_chess_shapeKing;

  /// Chess: why a touched move is not allowed: another piece is in the way.
  ///
  /// In en, this message translates to:
  /// **'Another piece is in the way, and only a knight can jump over pieces.'**
  String get games_chess_refusalBlocked;

  /// Chess: why a pawn cannot move straight onto a piece.
  ///
  /// In en, this message translates to:
  /// **'A pawn cannot move straight onto another piece. It captures one square diagonally.'**
  String get games_chess_refusalPawnStraightCapture;

  /// Chess: why a pawn cannot move diagonally to an empty square.
  ///
  /// In en, this message translates to:
  /// **'A pawn moves diagonally only when it captures a piece there.'**
  String get games_chess_refusalPawnDiagonalNeedsCapture;

  /// Chess: why a pawn cannot move two squares.
  ///
  /// In en, this message translates to:
  /// **'A pawn can move two squares only on its first move.'**
  String get games_chess_refusalPawnDoubleStep;

  /// Chess: why a move that exposes the king is not allowed.
  ///
  /// In en, this message translates to:
  /// **'That would leave your king in check.'**
  String get games_chess_refusalLeavesKingInCheck;

  /// Chess: why the king cannot move to an attacked square.
  ///
  /// In en, this message translates to:
  /// **'Your king cannot move onto a square that is attacked.'**
  String get games_chess_refusalKingIntoCheck;

  /// Chess: why a move is refused while the king is in check.
  ///
  /// In en, this message translates to:
  /// **'You are in check, so your move has to get your king out of it.'**
  String get games_chess_refusalMustAnswerCheck;

  /// Chess: why castling on that side is no longer possible.
  ///
  /// In en, this message translates to:
  /// **'You cannot castle on that side any more, because your king has moved, or that rook has moved or been taken.'**
  String get games_chess_refusalCastleNoRight;

  /// Chess: why castling is refused while in check.
  ///
  /// In en, this message translates to:
  /// **'You cannot castle while your king is in check.'**
  String get games_chess_refusalCastleOutOfCheck;

  /// Chess: why castling is refused when pieces are between king and rook.
  ///
  /// In en, this message translates to:
  /// **'You can castle only when the squares between your king and your rook are empty.'**
  String get games_chess_refusalCastleBlocked;

  /// Chess: why castling is refused through an attacked square.
  ///
  /// In en, this message translates to:
  /// **'Your king cannot castle through or onto a square that is attacked.'**
  String get games_chess_refusalCastleThroughCheck;

  /// Chess: shown when a touched piece has no move while the king is in check.
  ///
  /// In en, this message translates to:
  /// **'This {piece} cannot get your king out of check.'**
  String games_chess_nowhereInCheck(String piece);

  /// Chess: shown when a touched piece has no move.
  ///
  /// In en, this message translates to:
  /// **'This {piece} has nowhere to go right now.'**
  String games_chess_nowhereToGo(String piece);

  /// Chess: shown when the viewer touches one of the partner's pieces; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'That piece is {name}\'s.'**
  String games_chess_partnersPiece(String name);

  /// Chess: setting that marks the squares a touched piece can move to.
  ///
  /// In en, this message translates to:
  /// **'Show where pieces can go'**
  String get games_chess_showMoves;

  /// Chess: explains the Show where pieces can go setting.
  ///
  /// In en, this message translates to:
  /// **'When you touch one of your pieces, the board marks every square it can move to.'**
  String get games_chess_showMovesBody;

  /// Chess: title of the sheet that explains each piece.
  ///
  /// In en, this message translates to:
  /// **'How the pieces move'**
  String get games_chess_piecesTitle;

  /// Chess: heading on the pieces sheet.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get games_chess_entryCheckTitle;

  /// Chess: explains check on the pieces sheet.
  ///
  /// In en, this message translates to:
  /// **'Your king is attacked. Your next move has to end the attack.'**
  String get games_chess_entryCheckBody;

  /// Chess: heading on the pieces sheet.
  ///
  /// In en, this message translates to:
  /// **'Checkmate'**
  String get games_chess_entryCheckmateTitle;

  /// Chess: explains checkmate on the pieces sheet.
  ///
  /// In en, this message translates to:
  /// **'The king is attacked and no move can save it. The game is over.'**
  String get games_chess_entryCheckmateBody;

  /// Chess: heading on the pieces sheet.
  ///
  /// In en, this message translates to:
  /// **'Castling'**
  String get games_chess_entryCastlingTitle;

  /// Chess: explains castling on the pieces sheet.
  ///
  /// In en, this message translates to:
  /// **'Once in a game your king can move two squares towards a rook, and the rook jumps over it. Neither may have moved, the squares between must be empty, and the king may not be in check or cross an attacked square.'**
  String get games_chess_entryCastlingBody;

  /// Chess: heading on the pieces sheet for the en passant capture.
  ///
  /// In en, this message translates to:
  /// **'Taking in passing'**
  String get games_chess_entryPassingTitle;

  /// Chess: explains the en passant capture on the pieces sheet.
  ///
  /// In en, this message translates to:
  /// **'When a pawn moves two squares and lands beside your pawn, you may take it on your very next move as if it had moved one. The board rings the empty square your pawn moves to, and the pawn beside it is taken.'**
  String get games_chess_entryPassingBody;

  /// Chess: heading on the pieces sheet.
  ///
  /// In en, this message translates to:
  /// **'Promotion'**
  String get games_chess_entryPromotionTitle;

  /// Chess: explains promotion on the pieces sheet.
  ///
  /// In en, this message translates to:
  /// **'A pawn that reaches the last row becomes a queen, a rook, a bishop or a knight. You choose.'**
  String get games_chess_entryPromotionBody;

  /// Chess: heading on the pieces sheet.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get games_chess_entryDrawsTitle;

  /// Chess: explains the ways a game is drawn on the pieces sheet.
  ///
  /// In en, this message translates to:
  /// **'The game is a draw when the player to move has no move and is not in check, when the same position comes up three times, when 75 moves each pass with no capture and no pawn move, when neither side can give checkmate, or when you both agree.'**
  String get games_chess_entryDrawsBody;

  /// Chess: first tutorial step when the viewer plays White.
  ///
  /// In en, this message translates to:
  /// **'This is the board from your side. You play White, so you move first.'**
  String get games_chess_coachSideWhite;

  /// Chess: first tutorial step when the viewer plays Black; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'This is the board from your side. You play Black, so {name} moves first.'**
  String games_chess_coachSideBlack(String name);

  /// Chess: second tutorial step.
  ///
  /// In en, this message translates to:
  /// **'Touch one of your pieces to see where it can go. A dot is a free square, and a ring is a piece you can take.'**
  String get games_chess_coachTouch;

  /// Chess: third tutorial step.
  ///
  /// In en, this message translates to:
  /// **'Touch a marked square to move there. If a move is not allowed, the game tells you why.'**
  String get games_chess_coachWhy;

  /// Chess: fourth tutorial step, pointing at the help button.
  ///
  /// In en, this message translates to:
  /// **'This button shows how each piece moves, whenever you want it.'**
  String get games_chess_coachHelp;

  /// Chess: sentence describing the viewer's castling move on the king's side.
  ///
  /// In en, this message translates to:
  /// **'You castled on the king\'s side.'**
  String get games_chess_castledKingMine;

  /// Chess: sentence describing the viewer's castling move on the queen's side.
  ///
  /// In en, this message translates to:
  /// **'You castled on the queen\'s side.'**
  String get games_chess_castledQueenMine;

  /// Chess: sentence describing the partner's castling move on the king's side; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} castled on the king\'s side.'**
  String games_chess_castledKingTheirs(String name);

  /// Chess: sentence describing the partner's castling move on the queen's side.
  ///
  /// In en, this message translates to:
  /// **'{name} castled on the queen\'s side.'**
  String games_chess_castledQueenTheirs(String name);

  /// Chess: sentence for the viewer's pawn taking a piece and becoming another piece; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Your pawn took {name}\'s {captured} on {square} and became a {promotion}.'**
  String games_chess_promoCaptureMine(String name, String captured, String square, String promotion);

  /// Chess: sentence for the partner's pawn taking a piece and becoming another piece; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s pawn took your {captured} on {square} and became a {promotion}.'**
  String games_chess_promoCaptureTheirs(String name, String captured, String square, String promotion);

  /// Chess: sentence for the viewer's pawn being promoted.
  ///
  /// In en, this message translates to:
  /// **'Your pawn reached the last row and became a {promotion}.'**
  String games_chess_promoMine(String promotion);

  /// Chess: sentence for the partner's pawn being promoted.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s pawn reached the last row and became a {promotion}.'**
  String games_chess_promoTheirs(String name, String promotion);

  /// Chess: sentence for the viewer's pawn taking in passing; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Your pawn took {name}\'s pawn in passing.'**
  String games_chess_passingMine(String name);

  /// Chess: sentence for the partner's pawn taking in passing.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s pawn took your pawn in passing.'**
  String games_chess_passingTheirs(String name);

  /// Chess: sentence for the viewer's piece taking a piece; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Your {piece} took {name}\'s {captured} on {square}.'**
  String games_chess_tookMine(String piece, String name, String captured, String square);

  /// Chess: sentence for the partner's piece taking a piece; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s {piece} took your {captured} on {square}.'**
  String games_chess_tookTheirs(String name, String piece, String captured, String square);

  /// Chess: sentence for the viewer's plain move.
  ///
  /// In en, this message translates to:
  /// **'You moved a {piece} to {square}.'**
  String games_chess_movedMine(String piece, String square);

  /// Chess: sentence for the partner's plain move.
  ///
  /// In en, this message translates to:
  /// **'{name} moved a {piece} to {square}.'**
  String games_chess_movedTheirs(String name, String piece, String square);

  /// Chess: a move in a few words for the move list's screen reader label.
  ///
  /// In en, this message translates to:
  /// **'castles on the king\'s side'**
  String get games_chess_wordsCastleKing;

  /// Chess: a move in a few words for the move list's screen reader label.
  ///
  /// In en, this message translates to:
  /// **'castles on the queen\'s side'**
  String get games_chess_wordsCastleQueen;

  /// Chess: a move in a few words for the move list's screen reader label.
  ///
  /// In en, this message translates to:
  /// **'pawn takes pawn in passing'**
  String get games_chess_wordsPassing;

  /// Chess: a move in a few words, such as knight to f3.
  ///
  /// In en, this message translates to:
  /// **'{piece} to {square}'**
  String games_chess_wordsMove(String piece, String square);

  /// Chess: a promotion move in a few words.
  ///
  /// In en, this message translates to:
  /// **'{piece} to {square} and becomes a {promotion}'**
  String games_chess_wordsMovePromo(String piece, String square, String promotion);

  /// Chess: a capture in a few words, such as pawn takes pawn on d5.
  ///
  /// In en, this message translates to:
  /// **'{piece} takes {captured} on {square}'**
  String games_chess_wordsTakes(String piece, String captured, String square);

  /// Chess: a capture with promotion in a few words.
  ///
  /// In en, this message translates to:
  /// **'{piece} takes {captured} on {square} and becomes a {promotion}'**
  String games_chess_wordsTakesPromo(String piece, String captured, String square, String promotion);

  /// Chess: adds that a move gives check to its few words.
  ///
  /// In en, this message translates to:
  /// **'{words}, check'**
  String games_chess_wordsCheck(String words);

  /// Chess: button that opens the move list.
  ///
  /// In en, this message translates to:
  /// **'See the moves'**
  String get games_chess_seeMoves;

  /// Chess: legend under the move list's header explaining the move letters. The letters are chess notation and may need the language's own piece letters.
  ///
  /// In en, this message translates to:
  /// **'Each move names the piece and the square it went to. K is the king, Q the queen, R a rook, B a bishop and N a knight, and a pawn has no letter. An x means it took a piece, + means check, # means checkmate, =Q means a pawn became a queen, and O-O means castling.'**
  String get games_chess_movesKey;

  /// Chess: title of the move list.
  ///
  /// In en, this message translates to:
  /// **'The moves so far'**
  String get games_chess_movesTitle;

  /// Chess: shown in the move list before the first move.
  ///
  /// In en, this message translates to:
  /// **'Nobody has moved yet.'**
  String get games_chess_noMovesYet;

  /// Chess: move list header when the viewer plays White.
  ///
  /// In en, this message translates to:
  /// **'You play White.'**
  String get games_chess_whiteIsMine;

  /// Chess: move list header when the partner plays White.
  ///
  /// In en, this message translates to:
  /// **'{name} plays White.'**
  String games_chess_whiteIsTheirs(String name);

  /// Chess: screen reader label of a move list row where only White has moved.
  ///
  /// In en, this message translates to:
  /// **'Move {number}. White: {white}.'**
  String games_chess_moveRowWhite(int number, String white);

  /// Chess: screen reader label of a move list row where both have moved.
  ///
  /// In en, this message translates to:
  /// **'Move {number}. White: {white}. Black: {black}.'**
  String games_chess_moveRowBoth(int number, String white, String black);

  /// Chess: said after the move list row that holds the newest move.
  ///
  /// In en, this message translates to:
  /// **'This is the newest move.'**
  String get games_chess_newestMove;

  /// Pool: the white ball that is struck, written in lower case inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'the cue ball'**
  String get games_pool_ballCue;

  /// Pool: a numbered ball, written in lower case inside a sentence; {id} is its number 1 to 15.
  ///
  /// In en, this message translates to:
  /// **'the {id} ball'**
  String games_pool_ballNumbered(int id);

  /// Pool: the bottom left pocket of the table, inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'the bottom left pocket'**
  String get games_pool_pocket_bottomLeft;

  /// Pool: the bottom right pocket of the table, inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'the bottom right pocket'**
  String get games_pool_pocket_bottomRight;

  /// Pool: the middle left pocket of the table, inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'the middle left pocket'**
  String get games_pool_pocket_middleLeft;

  /// Pool: the middle right pocket of the table, inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'the middle right pocket'**
  String get games_pool_pocket_middleRight;

  /// Pool: the top left pocket of the table, inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'the top left pocket'**
  String get games_pool_pocket_topLeft;

  /// Pool: the top right pocket of the table, inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'the top right pocket'**
  String get games_pool_pocket_topRight;

  /// Pool: a pocket that is not one of the six named, inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'a pocket'**
  String get games_pool_pocket_other;

  /// Pool: the balls numbered 1 to 7, in lower case inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'solids'**
  String get games_pool_group_solids;

  /// Pool: the balls numbered 9 to 15, in lower case inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'stripes'**
  String get games_pool_group_stripes;

  /// Pool: the solids mark on the status row.
  ///
  /// In en, this message translates to:
  /// **'Solids'**
  String get games_pool_groupTitle_solids;

  /// Pool: the stripes mark on the status row.
  ///
  /// In en, this message translates to:
  /// **'Stripes'**
  String get games_pool_groupTitle_stripes;

  /// Pool: the word You as the start of a sentence about the viewer.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get games_pool_you;

  /// Pool: status line when it is the viewer's shot.
  ///
  /// In en, this message translates to:
  /// **'It\'s your shot.'**
  String get games_pool_yourShot;

  /// Pool: status line when it is the partner's shot; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'It\'s {name}\'s shot.'**
  String games_pool_theirShot(String name);

  /// Pool: instruction when the viewer has the cue ball in hand after a foul.
  ///
  /// In en, this message translates to:
  /// **'You have the cue ball in hand, so place it anywhere on the table.'**
  String get games_pool_placeCueBall;

  /// Pool: instruction before the first shot of the game.
  ///
  /// In en, this message translates to:
  /// **'Place the cue ball behind the line, then take the break.'**
  String get games_pool_placeForBreak;

  /// Pool: why the cue ball cannot be put down where it is held: off the table.
  ///
  /// In en, this message translates to:
  /// **'The cue ball has to go on the table, inside the cushions.'**
  String get games_pool_placementOff;

  /// Pool: why the cue ball cannot be put down where it is held: in a pocket.
  ///
  /// In en, this message translates to:
  /// **'The cue ball cannot go down in a pocket.'**
  String get games_pool_placementPocket;

  /// Pool: why the cue ball cannot be put down where it is held: on another ball.
  ///
  /// In en, this message translates to:
  /// **'The cue ball cannot go down on top of another ball.'**
  String get games_pool_placementBall;

  /// Pool: why the cue ball cannot be put down where it is held: not behind the break line.
  ///
  /// In en, this message translates to:
  /// **'On the break, the cue ball has to go behind the line.'**
  String get games_pool_placementHead;

  /// Pool: why the cue ball cannot be put down where it is held: any other reason.
  ///
  /// In en, this message translates to:
  /// **'The cue ball cannot go down there.'**
  String get games_pool_placementOther;

  /// Pool: instruction when the viewer must call a pocket for the 8 ball.
  ///
  /// In en, this message translates to:
  /// **'You are on the 8 ball, so tap the pocket you will put it in before you shoot.'**
  String get games_pool_callThePocket;

  /// Pool: confirms the pocket the viewer called; {pocket} is a pocket name such as the top left pocket.
  ///
  /// In en, this message translates to:
  /// **'You called {pocket} for the 8 ball.'**
  String games_pool_calledPocket(String pocket);

  /// Pool: rule shown when the first ball the cue ball would touch is the 8 ball on an open table.
  ///
  /// In en, this message translates to:
  /// **'While the table is open, the cue ball may not touch the 8 ball first.'**
  String get games_pool_refusalEightOnOpenTable;

  /// Pool: rule shown when the first ball the cue ball would touch is not one of the viewer's balls.
  ///
  /// In en, this message translates to:
  /// **'The cue ball has to touch one of your own balls first.'**
  String get games_pool_refusalNotMyGroup;

  /// Pool: rule shown when the viewer is on the 8 ball and aims at another ball.
  ///
  /// In en, this message translates to:
  /// **'You are on the 8 ball, so the cue ball has to touch it first.'**
  String get games_pool_refusalNotTheEight;

  /// Pool: shown when the cue ball lies between the cue ball and the ball chosen to aim at.
  ///
  /// In en, this message translates to:
  /// **'The cue ball is in the way.'**
  String get games_pool_inTheWayCue;

  /// Pool: shown when another ball lies between the cue ball and the ball chosen; {id} is that ball's number.
  ///
  /// In en, this message translates to:
  /// **'The {id} ball is in the way.'**
  String games_pool_inTheWayNumbered(int id);

  /// Pool: shown when the chosen ball cannot be hit that thinly from the cue ball's place.
  ///
  /// In en, this message translates to:
  /// **'That cut is too thin to make from where the cue ball is.'**
  String get games_pool_cutTooThin;

  /// Pool: what the break did when no ball was pocketed; {who} is You or the partner's name.
  ///
  /// In en, this message translates to:
  /// **'{who} broke, and no ball went into a pocket.'**
  String games_pool_shotBreakNone(String who);

  /// Pool: what a shot did when no ball was pocketed; {who} is You or the partner's name.
  ///
  /// In en, this message translates to:
  /// **'{who} missed.'**
  String games_pool_shotMissed(String who);

  /// Pool: what the break did when balls were pocketed; {balls} is a spoken list such as the 3 ball and the 9 ball.
  ///
  /// In en, this message translates to:
  /// **'{who} broke and pocketed {balls}.'**
  String games_pool_shotBrokePocketed(String who, String balls);

  /// Pool: what a shot did when balls were pocketed; {balls} is a spoken list.
  ///
  /// In en, this message translates to:
  /// **'{who} pocketed {balls}.'**
  String games_pool_shotPocketed(String who, String balls);

  /// Pool: after a shot, a pocketed ball turns out to belong to the partner; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'{balls} is {name}\'s.'**
  String games_pool_shotOtherOneMine(String balls, String name);

  /// Pool: after a shot, several pocketed balls turn out to belong to the partner.
  ///
  /// In en, this message translates to:
  /// **'{balls} are {name}\'s.'**
  String games_pool_shotOtherManyMine(String balls, String name);

  /// Pool: after the partner's shot, a pocketed ball turns out to belong to the viewer.
  ///
  /// In en, this message translates to:
  /// **'{balls} is yours.'**
  String games_pool_shotOtherOneYours(String balls);

  /// Pool: after the partner's shot, several pocketed balls turn out to belong to the viewer.
  ///
  /// In en, this message translates to:
  /// **'{balls} are yours.'**
  String games_pool_shotOtherManyYours(String balls);

  /// Pool: foul explanation: the cue ball touched nothing.
  ///
  /// In en, this message translates to:
  /// **'The cue ball did not touch any ball.'**
  String get games_pool_foulNoContact;

  /// Pool: foul explanation for the partner's shot when they were on the 8 ball; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the 8 ball, so the cue ball has to touch it first.'**
  String games_pool_foulWrongEightTheirs(String name);

  /// Pool: foul explanation for the partner's shot when the cue ball touched a wrong ball first; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'The cue ball has to touch one of {name}\'s own balls first.'**
  String games_pool_foulWrongGroupTheirs(String name);

  /// Pool: foul explanation: nothing reached a pocket or cushion after the first touch.
  ///
  /// In en, this message translates to:
  /// **'After the cue ball touched a ball, no ball went into a pocket or reached a cushion.'**
  String get games_pool_foulNoRail;

  /// Pool: foul explanation: the cue ball was pocketed.
  ///
  /// In en, this message translates to:
  /// **'The cue ball went into a pocket.'**
  String get games_pool_foulScratch;

  /// Pool: foul explanation: the break was too soft.
  ///
  /// In en, this message translates to:
  /// **'On the break, a ball has to go into a pocket or four balls have to reach a cushion.'**
  String get games_pool_foulSoftBreak;

  /// Pool: foul explanation when the kind of foul is not known.
  ///
  /// In en, this message translates to:
  /// **'That shot was a foul.'**
  String get games_pool_foulOther;

  /// Pool: after the break, the 8 ball was pocketed and is put back.
  ///
  /// In en, this message translates to:
  /// **'The 8 ball went in on the break, so it is back on its spot.'**
  String get games_pool_eightSpotted;

  /// Pool: groups were decided; {mine} and {theirs} are solids or stripes, {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'You are {mine}, and {name} is {theirs}.'**
  String games_pool_assignedMine(String mine, String name, String theirs);

  /// Pool: groups were decided after the partner's shot; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} is {theirs}, and you are {mine}.'**
  String games_pool_assignedTheirs(String name, String theirs, String mine);

  /// Pool: after the viewer's foul, the partner has the cue ball in hand; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} has the cue ball in hand, so they can place it anywhere.'**
  String games_pool_ballInHandTheirs(String name);

  /// Pool: after the partner's foul, the viewer has the cue ball in hand.
  ///
  /// In en, this message translates to:
  /// **'You have the cue ball in hand, so you can place it anywhere.'**
  String get games_pool_ballInHandYours;

  /// Pool: the viewer shoots again.
  ///
  /// In en, this message translates to:
  /// **'You go again.'**
  String get games_pool_goAgainMine;

  /// Pool: the partner shoots again; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} goes again.'**
  String games_pool_goAgainTheirs(String name);

  /// Pool: the viewer's balls are all gone, so the viewer is on the 8 ball.
  ///
  /// In en, this message translates to:
  /// **'You are on the 8 ball now.'**
  String get games_pool_onEightMine;

  /// Pool: the partner's balls are all gone, so the partner is on the 8 ball.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the 8 ball now.'**
  String games_pool_onEightTheirs(String name);

  /// Pool: over a replay of the viewer's only shot.
  ///
  /// In en, this message translates to:
  /// **'This is your shot.'**
  String get games_pool_replaySingleMine;

  /// Pool: over a replay of the partner's only shot; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'This is {name}\'s shot.'**
  String games_pool_replaySingleTheirs(String name);

  /// Pool: over a replay of one of the viewer's several shots, e.g. 'This is your second shot of three.' {index} is the shot's place in the replay (1 = first) and {total} is how many shots are replayed, both passed as digits. Each {index} case gives the ordinal word (other: digits plus 'th'); each {total} case gives the number in words (other: digits). Keep a case for every number so the sentence reads in words.
  ///
  /// In en, this message translates to:
  /// **'This is your {index, select, 1{first} 2{second} 3{third} 4{fourth} 5{fifth} 6{sixth} 7{seventh} 8{eighth} 9{ninth} 10{tenth} 11{eleventh} 12{twelfth} other{{index}th}} shot of {total, select, 1{one} 2{two} 3{three} 4{four} 5{five} 6{six} 7{seven} 8{eight} 9{nine} 10{ten} 11{eleven} 12{twelve} 13{thirteen} 14{fourteen} 15{fifteen} other{{total}}}.'**
  String games_pool_replayOrdinalMine(String index, String total);

  /// Pool: over a replay of one of the partner's several shots, e.g. 'This is Ama's second shot of three.' {name} is the partner's name or your partner. {index} is the shot's place in the replay (1 = first) and {total} is how many shots are replayed, both passed as digits. Each {index} case gives the ordinal word (other: digits plus 'th'); each {total} case gives the number in words (other: digits). Keep a case for every number so the sentence reads in words.
  ///
  /// In en, this message translates to:
  /// **'This is {name}\'s {index, select, 1{first} 2{second} 3{third} 4{fourth} 5{fifth} 6{sixth} 7{seventh} 8{eighth} 9{ninth} 10{tenth} 11{eleventh} 12{twelfth} other{{index}th}} shot of {total, select, 1{one} 2{two} 3{three} 4{four} 5{five} 6{six} 7{seven} 8{eight} 9{nine} 10{ten} 11{eleven} 12{twelve} 13{thirteen} 14{fourteen} 15{fifteen} other{{total}}}.'**
  String games_pool_replayOrdinalTheirs(String name, String index, String total);

  /// Pool: screen reader label of the Skip button over a replay.
  ///
  /// In en, this message translates to:
  /// **'Skip to the table as it is now'**
  String get games_pool_skipLabel;

  /// Pool: button that explains why a shot was a foul.
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get games_pool_why;

  /// Pool: screen reader label of the Why? button.
  ///
  /// In en, this message translates to:
  /// **'Why was that a foul?'**
  String get games_pool_whyLabel;

  /// Pool: screen reader description of the table before the game starts.
  ///
  /// In en, this message translates to:
  /// **'The game has not started yet.'**
  String get games_pool_tableNotStarted;

  /// Pool: screen reader description of the table after the game.
  ///
  /// In en, this message translates to:
  /// **'The game is over.'**
  String get games_pool_tableOver;

  /// Pool: screen reader description of the table when the viewer shoots with the cue ball in hand.
  ///
  /// In en, this message translates to:
  /// **'It\'s your shot, and you have the cue ball in hand.'**
  String get games_pool_tableYourShotInHand;

  /// Pool: screen reader description of the table before the break, e.g. 'fifteen balls are on the table'. {count} is the number of balls besides the cue ball, passed as digits; each select case gives that number in words, and 'other' covers larger numbers with digits. Keep a case for every number so the sentence reads in words.
  ///
  /// In en, this message translates to:
  /// **'The balls are racked for the break, and {count, select, 1{one ball is} 2{two balls are} 3{three balls are} 4{four balls are} 5{five balls are} 6{six balls are} 7{seven balls are} 8{eight balls are} 9{nine balls are} 10{ten balls are} 11{eleven balls are} 12{twelve balls are} 13{thirteen balls are} 14{fourteen balls are} 15{fifteen balls are} other{{count} balls are}} on the table.'**
  String games_pool_tableBreak(String count);

  /// Pool: screen reader description of an open table, e.g. 'Seven balls are on the table besides the cue ball.' {count} is the number of balls besides the cue ball, passed as digits; each select case gives that number in words, and 'other' covers larger numbers with digits. Keep a case for every number so the sentence reads in words.
  ///
  /// In en, this message translates to:
  /// **'The table is open, so nobody has solids or stripes yet. {count, select, 1{One ball is} 2{Two balls are} 3{Three balls are} 4{Four balls are} 5{Five balls are} 6{Six balls are} 7{Seven balls are} 8{Eight balls are} 9{Nine balls are} 10{Ten balls are} 11{Eleven balls are} 12{Twelve balls are} 13{Thirteen balls are} 14{Fourteen balls are} 15{Fifteen balls are} other{{count} balls are}} on the table besides the cue ball.'**
  String games_pool_tableOpen(String count);

  /// Pool: screen reader description when the viewer has no balls left.
  ///
  /// In en, this message translates to:
  /// **'None of your balls are left, so you are on the 8 ball.'**
  String get games_pool_tableNoneLeft;

  /// Pool: screen reader description of the viewer's remaining balls, e.g. 'Four of your balls are left: 1, 3, 5 and 6.' {balls} lists their numbers. {count} is how many are left, passed as digits; each select case gives that number in words, and 'other' covers larger numbers with digits. Keep a case for every number so the sentence reads in words. The English for one ball ('One of your ball is left') is kept exactly as the game said it before translation.
  ///
  /// In en, this message translates to:
  /// **'{count, select, 1{One of your ball is left} 2{Two of your balls are left} 3{Three of your balls are left} 4{Four of your balls are left} 5{Five of your balls are left} 6{Six of your balls are left} 7{Seven of your balls are left} other{{count} of your balls are left}}: {balls}.'**
  String games_pool_tableMyLeft(String count, String balls);

  /// Pool: screen reader description when the partner has no balls left; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} has none left, so they are on the 8 ball.'**
  String games_pool_tableTheirNone(String name);

  /// Pool: screen reader description of how many balls the partner has left, e.g. 'Ama has two left.' {name} is the partner's name or Your partner. {count} is how many are left, passed as digits; each select case gives that number in words, and 'other' covers larger numbers with digits. Keep a case for every number so the sentence reads in words.
  ///
  /// In en, this message translates to:
  /// **'{name} has {count, select, 1{one} 2{two} 3{three} 4{four} 5{five} 6{six} 7{seven} other{{count}}} left.'**
  String games_pool_tableTheirLeft(String name, String count);

  /// Pool: how the game was won by the viewer: the 8 ball in the called pocket.
  ///
  /// In en, this message translates to:
  /// **'You pocketed the 8 ball in the pocket you called.'**
  String get games_pool_resultEightBallWon;

  /// Pool: how the game was lost: the partner pocketed the 8 ball in the called pocket; {them} starts the sentence, {name} is in the middle.
  ///
  /// In en, this message translates to:
  /// **'{them} pocketed the 8 ball in the pocket they called, so {name} wins.'**
  String games_pool_resultEightBallLost(String them, String name);

  /// Pool: the viewer won because the partner pocketed the 8 ball too early.
  ///
  /// In en, this message translates to:
  /// **'{them} pocketed the 8 ball before clearing their own balls, so you win.'**
  String games_pool_resultEightEarlyWon(String them);

  /// Pool: the viewer lost by pocketing the 8 ball too early.
  ///
  /// In en, this message translates to:
  /// **'You pocketed the 8 ball before clearing your own balls, so {name} wins.'**
  String games_pool_resultEightEarlyLost(String name);

  /// Pool: the viewer won because the partner pocketed the 8 ball in the wrong pocket.
  ///
  /// In en, this message translates to:
  /// **'{them} pocketed the 8 ball in a pocket they had not called, so you win.'**
  String games_pool_resultWrongPocketWon(String them);

  /// Pool: the viewer lost by pocketing the 8 ball in the wrong pocket.
  ///
  /// In en, this message translates to:
  /// **'You pocketed the 8 ball in a pocket you had not called, so {name} wins.'**
  String games_pool_resultWrongPocketLost(String name);

  /// Pool: the viewer won because the partner pocketed the 8 ball on a foul.
  ///
  /// In en, this message translates to:
  /// **'{them} pocketed the 8 ball on a foul, so you win.'**
  String games_pool_resultEightFoulWon(String them);

  /// Pool: the viewer lost by pocketing the 8 ball on a foul.
  ///
  /// In en, this message translates to:
  /// **'You pocketed the 8 ball on a foul, so {name} wins.'**
  String games_pool_resultEightFoulLost(String name);

  /// Pool: the viewer won because the partner resigned.
  ///
  /// In en, this message translates to:
  /// **'{them} resigned, so you win.'**
  String games_pool_resultResignedWon(String them);

  /// Pool: the viewer lost by resigning.
  ///
  /// In en, this message translates to:
  /// **'You resigned, so {name} wins.'**
  String games_pool_resultResignedLost(String name);

  /// Pool: the game was drawn after 200 shots.
  ///
  /// In en, this message translates to:
  /// **'After 200 shots with no winner, the game is a draw.'**
  String get games_pool_resultShotLimit;

  /// Pool: the viewer won, reason not known.
  ///
  /// In en, this message translates to:
  /// **'You won this game of pool.'**
  String get games_pool_resultWonOther;

  /// Pool: the partner won, reason not known.
  ///
  /// In en, this message translates to:
  /// **'{them} won this game of pool.'**
  String games_pool_resultLostOther(String them);

  /// Pool: word spelled in tiles on the result after the 8 ball was pocketed correctly.
  ///
  /// In en, this message translates to:
  /// **'EIGHT BALL'**
  String get games_pool_resultWordEightBall;

  /// Pool: word spelled in tiles on the result after the 8 ball was pocketed too early.
  ///
  /// In en, this message translates to:
  /// **'TOO EARLY'**
  String get games_pool_resultWordTooEarly;

  /// Pool: word spelled in tiles on the result after the 8 ball went in the wrong pocket.
  ///
  /// In en, this message translates to:
  /// **'WRONG POCKET'**
  String get games_pool_resultWordWrongPocket;

  /// Pool: word spelled in tiles on the result after the 8 ball was pocketed on a foul.
  ///
  /// In en, this message translates to:
  /// **'FOUL'**
  String get games_pool_resultWordFoul;

  /// Pool: word spelled in tiles on the result after a resignation.
  ///
  /// In en, this message translates to:
  /// **'RESIGNED'**
  String get games_pool_resultWordResigned;

  /// Pool: word spelled in tiles on the result after a draw.
  ///
  /// In en, this message translates to:
  /// **'DRAW'**
  String get games_pool_resultWordDraw;

  /// Pool: word spelled in tiles on the result for a game whose ending is not known.
  ///
  /// In en, this message translates to:
  /// **'OVER'**
  String get games_pool_resultWordOver;

  /// Pool: line under the final table on the result screen.
  ///
  /// In en, this message translates to:
  /// **'The game took {shots, plural, =1{1 shot} other{{shots} shots}}.'**
  String games_pool_shotsPlayed(int shots);

  /// Pool: shown when the opened game does not exist or cannot be read.
  ///
  /// In en, this message translates to:
  /// **'This game of pool could not be found.'**
  String get games_pool_notFoundTitle;

  /// Pool: title of a game that ended before any shot.
  ///
  /// In en, this message translates to:
  /// **'This game of pool ended before anyone shot.'**
  String get games_pool_endedUnplayedTitle;

  /// Pool: line under the title of a game that ended before any shot.
  ///
  /// In en, this message translates to:
  /// **'Start a new one from Pool whenever you like.'**
  String get games_pool_endedUnplayedBody;

  /// Pool: title of a game that was ended after some shots, with no result.
  ///
  /// In en, this message translates to:
  /// **'This game of pool ended before it was finished.'**
  String get games_pool_endedTitle;

  /// Pool: line under the title of a game that was ended after some shots.
  ///
  /// In en, this message translates to:
  /// **'This game ended after {shots, plural, =1{1 shot} other{{shots} shots}}, with no winner.'**
  String games_pool_endedBody(int shots);

  /// Pool: line under the title of a game that lapsed because nobody shot for 14 days.
  ///
  /// In en, this message translates to:
  /// **'Nobody shot for 14 days, so this game ended after {shots, plural, =1{1 shot} other{{shots} shots}}, with no winner.'**
  String games_pool_endedBodyLapsed(int shots);

  /// Pool: caption under the Join button on the landing page; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} started a game'**
  String games_pool_captionInvited(String name);

  /// Pool: caption under the button on the landing page after the viewer sent an invitation.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent'**
  String get games_pool_captionInvitationSent;

  /// Pool: row on the landing page that opens the last finished game.
  ///
  /// In en, this message translates to:
  /// **'See the last game'**
  String get games_pool_seeLastGame;

  /// Pool: row on the landing page that opens the list of past games, and that list's title.
  ///
  /// In en, this message translates to:
  /// **'Past games'**
  String get games_pool_pastGames;

  /// Pool: shown when too many games were started in a short time.
  ///
  /// In en, this message translates to:
  /// **'That is enough new games for now. Try again in a little while.'**
  String get games_pool_tooManyGames;

  /// Pool: chat card line for a game that ended in a draw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get games_pool_cardDraw;

  /// Pool: shown in Past games when there are none.
  ///
  /// In en, this message translates to:
  /// **'No finished games yet.'**
  String get games_pool_pastGamesEmpty;

  /// Pool: shown in Past games when the list could not be read.
  ///
  /// In en, this message translates to:
  /// **'Past games could not be loaded.'**
  String get games_pool_pastGamesFailed;

  /// Pool: Past games row for a drawn game.
  ///
  /// In en, this message translates to:
  /// **'A draw after 200 shots'**
  String get games_pool_pastDraw;

  /// Pool: Past games row when the viewer won with the 8 ball.
  ///
  /// In en, this message translates to:
  /// **'You pocketed the 8 ball and won'**
  String get games_pool_pastEightBallWon;

  /// Pool: Past games row when the partner won with the 8 ball.
  ///
  /// In en, this message translates to:
  /// **'{them} pocketed the 8 ball and won'**
  String games_pool_pastEightBallLost(String them);

  /// Pool: Past games row when the partner pocketed the 8 ball too early.
  ///
  /// In en, this message translates to:
  /// **'{them} pocketed the 8 ball too early, so you won'**
  String games_pool_pastEightEarlyWon(String them);

  /// Pool: Past games row when the viewer pocketed the 8 ball too early.
  ///
  /// In en, this message translates to:
  /// **'You pocketed the 8 ball too early, so {name} won'**
  String games_pool_pastEightEarlyLost(String name);

  /// Pool: Past games row when the partner used the wrong pocket.
  ///
  /// In en, this message translates to:
  /// **'{them} pocketed the 8 ball in the wrong pocket, so you won'**
  String games_pool_pastWrongPocketWon(String them);

  /// Pool: Past games row when the viewer used the wrong pocket.
  ///
  /// In en, this message translates to:
  /// **'You pocketed the 8 ball in the wrong pocket, so {name} won'**
  String games_pool_pastWrongPocketLost(String name);

  /// Pool: Past games row when the partner pocketed the 8 ball on a foul.
  ///
  /// In en, this message translates to:
  /// **'{them} pocketed the 8 ball on a foul, so you won'**
  String games_pool_pastEightFoulWon(String them);

  /// Pool: Past games row when the viewer pocketed the 8 ball on a foul.
  ///
  /// In en, this message translates to:
  /// **'You pocketed the 8 ball on a foul, so {name} won'**
  String games_pool_pastEightFoulLost(String name);

  /// Pool: Past games row when the partner resigned.
  ///
  /// In en, this message translates to:
  /// **'{them} resigned'**
  String games_pool_pastResignedThem(String them);

  /// Pool: Past games row when the viewer resigned.
  ///
  /// In en, this message translates to:
  /// **'You resigned'**
  String get games_pool_pastResignedYou;

  /// Pool: Past games row when the viewer won, reason not known.
  ///
  /// In en, this message translates to:
  /// **'You won'**
  String get games_pool_pastWonYou;

  /// Pool: Past games row when the partner won, reason not known.
  ///
  /// In en, this message translates to:
  /// **'{them} won'**
  String games_pool_pastWonThem(String them);

  /// Pool: screen reader label of a Past games row; {date} is the shown date and {line} how the game ended.
  ///
  /// In en, this message translates to:
  /// **'Game of {date}. {line}.'**
  String games_pool_pastGameLabel(String date, String line);

  /// Pool: shown when a shot could not be sent.
  ///
  /// In en, this message translates to:
  /// **'Your shot did not send. Check your connection, then send it again.'**
  String get games_pool_shotNotSent;

  /// Pool: button that sends the same shot again.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get games_pool_sendAgain;

  /// Pool: shown when the server could not check a shot, so it does not count.
  ///
  /// In en, this message translates to:
  /// **'That shot didn\'t count, because the game could not check it, so you can take it again.'**
  String get games_pool_shotNotChecked;

  /// Pool: heading of an invitation received; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to play pool with you'**
  String games_pool_inviteHeading(String name);

  /// Pool: heading after the viewer sent an invitation; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to join'**
  String games_pool_inviteSentHeading(String name);

  /// Pool: invitation line when the viewer breaks.
  ///
  /// In en, this message translates to:
  /// **'You take the first shot, the break.'**
  String get games_pool_inviteYouBreak;

  /// Pool: invitation line when the partner breaks; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} takes the first shot, the break.'**
  String games_pool_inviteTheyBreak(String name);

  /// Pool: invitation line saying the game has no clock.
  ///
  /// In en, this message translates to:
  /// **'There is no clock, so shoot whenever you have a minute.'**
  String get games_pool_inviteNoClock;

  /// Pool: tip on the invitation screen.
  ///
  /// In en, this message translates to:
  /// **'New to pool? The aim line shows where the balls will go before you shoot.'**
  String get games_pool_inviteNote;

  /// Pool: status pill on the invitation screen of the player who was invited.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get games_pool_inviteWaitingForYou;

  /// Pool: button that turns down an invitation for now.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get games_pool_notNow;

  /// Pool: button that cancels the invitation the viewer sent.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get games_pool_cancelInvitation;

  /// Pool: shown when joining a game failed.
  ///
  /// In en, this message translates to:
  /// **'You could not join. Try again.'**
  String get games_pool_joinFailed;

  /// Pool: button that ends a game before two shots.
  ///
  /// In en, this message translates to:
  /// **'End game'**
  String get games_pool_endGame;

  /// Pool: title of the question before ending a game.
  ///
  /// In en, this message translates to:
  /// **'End this game?'**
  String get games_pool_endGameTitle;

  /// Pool: what ending a game before two shots means.
  ///
  /// In en, this message translates to:
  /// **'Fewer than two shots have been taken, so this game will end with no result.'**
  String get games_pool_endGameBody;

  /// Pool: button that resigns the game.
  ///
  /// In en, this message translates to:
  /// **'Resign'**
  String get games_pool_resign;

  /// Pool: title of the question before resigning.
  ///
  /// In en, this message translates to:
  /// **'Resign this game?'**
  String get games_pool_resignTitle;

  /// Pool: what resigning means; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'If you resign, {name} wins the game.'**
  String games_pool_resignBody(String name);

  /// Pool: button that cancels leaving the game.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get games_pool_keepPlaying;

  /// Pool: shown when ending or resigning could not be sent.
  ///
  /// In en, this message translates to:
  /// **'That did not send. Check your connection and try again.'**
  String get games_pool_leaveFailed;

  /// Pool: title of the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'The rules of pool'**
  String get games_pool_rulesTitle;

  /// Pool: first rule in How to play.
  ///
  /// In en, this message translates to:
  /// **'Drag anywhere on the table to aim, and use the ruler under the table to turn the aim a little at a time.'**
  String get games_pool_howToPlay1;

  /// Pool: second rule in How to play.
  ///
  /// In en, this message translates to:
  /// **'Pull the cue to the right to choose how hard to hit, and let go to shoot. Slide it back to the start to cancel.'**
  String get games_pool_howToPlay2;

  /// Pool: third rule in How to play.
  ///
  /// In en, this message translates to:
  /// **'Tap the cue ball button to choose where the cue strikes the cue ball, which gives it spin.'**
  String get games_pool_howToPlay3;

  /// Pool: fourth rule in How to play.
  ///
  /// In en, this message translates to:
  /// **'You and your partner take turns. Pocket all of your balls, solids or stripes, then call a pocket and put the 8 ball in it to win.'**
  String get games_pool_howToPlay4;

  /// Pool: fifth rule in How to play.
  ///
  /// In en, this message translates to:
  /// **'There is no clock. Shoot whenever you have a minute, and your partner is told when it is their shot.'**
  String get games_pool_howToPlay5;

  /// Pool: heading of the break rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'The break'**
  String get games_pool_ruleBreakTitle;

  /// Pool: the break rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'The game starts with the break. Place the cue ball anywhere behind the line and shoot into the rack. A ball has to go into a pocket, or four balls have to reach a cushion, or the break is a foul. If the 8 ball goes in on the break, it is put back on its spot.'**
  String get games_pool_ruleBreakBody;

  /// Pool: heading of the open table rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'The open table'**
  String get games_pool_ruleOpenTitle;

  /// Pool: the open table rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'After the break the table is open, so nobody has solids or stripes yet. You may aim at any ball except the 8 ball.'**
  String get games_pool_ruleOpenBody;

  /// Pool: heading of the groups rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'Solids and stripes'**
  String get games_pool_ruleGroupsTitle;

  /// Pool: the groups rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'The first ball pocketed on a shot with no foul decides the groups. If it is a solid, numbered 1 to 7, whoever shot it has the solids, and the other player has the stripes, numbered 9 to 15.'**
  String get games_pool_ruleGroupsBody;

  /// Pool: heading of the good shot rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'A good shot'**
  String get games_pool_ruleLegalTitle;

  /// Pool: the good shot rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'The cue ball has to touch one of your own balls first. Then a ball has to go into a pocket, or a ball has to reach a cushion. If one of your own balls goes in, you shoot again.'**
  String get games_pool_ruleLegalBody;

  /// Pool: heading of the fouls rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'Fouls'**
  String get games_pool_ruleFoulsTitle;

  /// Pool: the fouls rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'It is a foul when the cue ball touches no ball, when it touches the wrong ball first, when it goes into a pocket, or when no ball goes into a pocket or reaches a cushion after the first touch.'**
  String get games_pool_ruleFoulsBody;

  /// Pool: heading of the ball in hand rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'Ball in hand'**
  String get games_pool_ruleInHandTitle;

  /// Pool: the ball in hand rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'After every foul, the other player has the cue ball in hand and can place it anywhere on the table, except on another ball or in a pocket.'**
  String get games_pool_ruleInHandBody;

  /// Pool: heading of the 8 ball rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'The 8 ball and its pocket'**
  String get games_pool_ruleEightTitle;

  /// Pool: the 8 ball rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'When all your balls are gone, you are on the 8 ball. Tap the pocket you will put it in, then shoot. The cue ball has to touch the 8 ball first.'**
  String get games_pool_ruleEightBody;

  /// Pool: heading of the game end rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'How a game ends'**
  String get games_pool_ruleEndTitle;

  /// Pool: the game end rule on the rules sheet.
  ///
  /// In en, this message translates to:
  /// **'You win by pocketing the 8 ball in the pocket you called. You lose if you pocket it before your own balls are gone, in a pocket you did not call, or on a foul. If nobody has won after 200 shots, the game is a draw, and after the first two shots either of you can resign.'**
  String get games_pool_ruleEndBody;

  /// Pool: first tutorial step when it is the viewer's shot.
  ///
  /// In en, this message translates to:
  /// **'This is the table, and it is your shot.'**
  String get games_pool_coachTableMine;

  /// Pool: first tutorial step when it is the partner's shot; {name} is the partner's name or your partner.
  ///
  /// In en, this message translates to:
  /// **'This is the table, and it is {name}\'s shot.'**
  String games_pool_coachTableTheirs(String name);

  /// Pool: tutorial step about aiming.
  ///
  /// In en, this message translates to:
  /// **'Drag anywhere on the table to aim. The ring shows where the cue ball will be when it touches the first ball.'**
  String get games_pool_coachAim;

  /// Pool: tutorial step about the cue.
  ///
  /// In en, this message translates to:
  /// **'Pull the cue to the right to choose how hard to hit, then let go to shoot.'**
  String get games_pool_coachPull;

  /// Pool: tutorial step about the spin button.
  ///
  /// In en, this message translates to:
  /// **'This button puts spin on the cue ball, so it can stop, follow or come back after it hits.'**
  String get games_pool_coachSpin;

  /// Pool: tutorial step about the viewer's balls.
  ///
  /// In en, this message translates to:
  /// **'These are your balls. Pocket all of them, then put the 8 ball in the pocket you call.'**
  String get games_pool_coachBalls;

  /// Pool: shown the first time the viewer is on the 8 ball.
  ///
  /// In en, this message translates to:
  /// **'All your balls are gone, so you are on the 8 ball. Tap a pocket to call it, and the 8 ball has to go in there for you to win.'**
  String get games_pool_firstOnEight;

  /// Pool: setting that draws where the balls will go.
  ///
  /// In en, this message translates to:
  /// **'Show the aim line'**
  String get games_pool_aimLine;

  /// Pool: explains the Show the aim line setting.
  ///
  /// In en, this message translates to:
  /// **'The table draws where the cue ball and the first ball it touches will go.'**
  String get games_pool_aimLineBody;

  /// Pool: setting that replaces dragging with buttons.
  ///
  /// In en, this message translates to:
  /// **'Step controls'**
  String get games_pool_stepControls;

  /// Pool: explains the Step controls setting.
  ///
  /// In en, this message translates to:
  /// **'Buttons take the place of dragging, so you can aim, choose how hard to hit and shoot with taps alone.'**
  String get games_pool_stepControlsBody;

  /// Pool: screen reader label of the cue strip.
  ///
  /// In en, this message translates to:
  /// **'This is the cue. Drag it to the right to pull it back, and let go to shoot.'**
  String get games_pool_cueLabel;

  /// Pool: screen reader label of the fine aim ruler.
  ///
  /// In en, this message translates to:
  /// **'This is the fine aim. Drag it to turn the aim a little at a time.'**
  String get games_pool_rulerLabel;

  /// Pool: label of the button that opens the spin picker.
  ///
  /// In en, this message translates to:
  /// **'Spin'**
  String get games_pool_spinButton;

  /// Pool: title of the spin picker.
  ///
  /// In en, this message translates to:
  /// **'Choose where the cue strikes the cue ball.'**
  String get games_pool_spinTitle;

  /// Pool: the middle position in the spin picker.
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get games_pool_spinCentre;

  /// Pool: screen reader name of the spin control.
  ///
  /// In en, this message translates to:
  /// **'Spin on the cue ball'**
  String get games_pool_spinOnCueBall;

  /// Pool: screen reader label of the spin pad.
  ///
  /// In en, this message translates to:
  /// **'The cue ball. Drag the dot to where the cue will strike it.'**
  String get games_pool_spinPad;

  /// Pool: screen reader label of the cue ball while the viewer places it.
  ///
  /// In en, this message translates to:
  /// **'The cue ball in hand. Drag it to place it.'**
  String get games_pool_cueBallInHand;

  /// Pool: screen reader label of the spin button when the cue strikes the middle.
  ///
  /// In en, this message translates to:
  /// **'The cue will strike the middle of the cue ball.'**
  String get games_pool_spinSaidMiddle;

  /// Pool: screen reader label of the spin button for high spin.
  ///
  /// In en, this message translates to:
  /// **'The cue will strike the cue ball high.'**
  String get games_pool_spinSaidHigh;

  /// Pool: screen reader label of the spin button for low spin.
  ///
  /// In en, this message translates to:
  /// **'The cue will strike the cue ball low.'**
  String get games_pool_spinSaidLow;

  /// Pool: screen reader label of the spin button for spin to the right.
  ///
  /// In en, this message translates to:
  /// **'The cue will strike the cue ball to the right.'**
  String get games_pool_spinSaidRight;

  /// Pool: screen reader label of the spin button for spin to the left.
  ///
  /// In en, this message translates to:
  /// **'The cue will strike the cue ball to the left.'**
  String get games_pool_spinSaidLeft;

  /// Pool: screen reader label of the spin button for high spin to the right.
  ///
  /// In en, this message translates to:
  /// **'The cue will strike the cue ball high and to the right.'**
  String get games_pool_spinSaidHighRight;

  /// Pool: screen reader label of the spin button for high spin to the left.
  ///
  /// In en, this message translates to:
  /// **'The cue will strike the cue ball high and to the left.'**
  String get games_pool_spinSaidHighLeft;

  /// Pool: screen reader label of the spin button for low spin to the right.
  ///
  /// In en, this message translates to:
  /// **'The cue will strike the cue ball low and to the right.'**
  String get games_pool_spinSaidLowRight;

  /// Pool: screen reader label of the spin button for low spin to the left.
  ///
  /// In en, this message translates to:
  /// **'The cue will strike the cue ball low and to the left.'**
  String get games_pool_spinSaidLowLeft;

  /// Pool: button that lets the viewer choose a ball to aim at.
  ///
  /// In en, this message translates to:
  /// **'Aim at…'**
  String get games_pool_aimAt;

  /// Pool: title of the aim at picker.
  ///
  /// In en, this message translates to:
  /// **'Choose a ball to aim at.'**
  String get games_pool_aimAtTitle;

  /// Pool: choice in the aim at picker; {ball} is a ball name such as the 8 ball.
  ///
  /// In en, this message translates to:
  /// **'Aim at {ball}'**
  String games_pool_aimAtBall(String ball);

  /// Pool: title of the pocket picker after a ball is chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose the pocket for {ball}.'**
  String games_pool_aimAtPocketTitle(String ball);

  /// Pool: choice in the pocket picker; {pocket} is a pocket name.
  ///
  /// In en, this message translates to:
  /// **'Send it to {pocket}'**
  String games_pool_aimAtPocket(String pocket);

  /// Pool: step control label that turns the aim by one degree to the left.
  ///
  /// In en, this message translates to:
  /// **'Turn the aim 1 degree to the left'**
  String get games_pool_nudgeLeftDegree;

  /// Pool: step control label that turns the aim by one degree to the right.
  ///
  /// In en, this message translates to:
  /// **'Turn the aim 1 degree to the right'**
  String get games_pool_nudgeRightDegree;

  /// Pool: step control label that turns the aim by a tenth of a degree to the left.
  ///
  /// In en, this message translates to:
  /// **'Turn the aim 0.1 of a degree to the left'**
  String get games_pool_nudgeLeftTenth;

  /// Pool: step control label that turns the aim by a tenth of a degree to the right.
  ///
  /// In en, this message translates to:
  /// **'Turn the aim 0.1 of a degree to the right'**
  String get games_pool_nudgeRightTenth;

  /// Pool: name of the softest cue power.
  ///
  /// In en, this message translates to:
  /// **'Soft touch'**
  String get games_pool_power_softTouch;

  /// Pool: name of the second cue power.
  ///
  /// In en, this message translates to:
  /// **'Gentle'**
  String get games_pool_power_gentle;

  /// Pool: name of the middle cue power.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get games_pool_power_medium;

  /// Pool: name of the fourth cue power.
  ///
  /// In en, this message translates to:
  /// **'Firm'**
  String get games_pool_power_firm;

  /// Pool: name of the hardest cue power.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get games_pool_power_break;

  /// Pool: step control label for the power when it is soft touch.
  ///
  /// In en, this message translates to:
  /// **'Choose how hard to hit. It is soft touch now.'**
  String get games_pool_stepPowerSoftTouch;

  /// Pool: step control label for the power when it is gentle.
  ///
  /// In en, this message translates to:
  /// **'Choose how hard to hit. It is gentle now.'**
  String get games_pool_stepPowerGentle;

  /// Pool: step control label for the power when it is medium.
  ///
  /// In en, this message translates to:
  /// **'Choose how hard to hit. It is medium now.'**
  String get games_pool_stepPowerMedium;

  /// Pool: step control label for the power when it is firm.
  ///
  /// In en, this message translates to:
  /// **'Choose how hard to hit. It is firm now.'**
  String get games_pool_stepPowerFirm;

  /// Pool: step control label for the power when it is break.
  ///
  /// In en, this message translates to:
  /// **'Choose how hard to hit. It is break now.'**
  String get games_pool_stepPowerBreak;

  /// Pool: spin picker position, top left.
  ///
  /// In en, this message translates to:
  /// **'High and to the left'**
  String get games_pool_spinPos_highLeft;

  /// Pool: spin picker position, top middle.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get games_pool_spinPos_high;

  /// Pool: spin picker position, top right.
  ///
  /// In en, this message translates to:
  /// **'High and to the right'**
  String get games_pool_spinPos_highRight;

  /// Pool: spin picker position, middle left.
  ///
  /// In en, this message translates to:
  /// **'To the left'**
  String get games_pool_spinPos_left;

  /// Pool: spin picker position, middle.
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get games_pool_spinPos_centre;

  /// Pool: spin picker position, middle right.
  ///
  /// In en, this message translates to:
  /// **'To the right'**
  String get games_pool_spinPos_right;

  /// Pool: spin picker position, bottom left.
  ///
  /// In en, this message translates to:
  /// **'Low and to the left'**
  String get games_pool_spinPos_lowLeft;

  /// Pool: spin picker position, bottom middle.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get games_pool_spinPos_low;

  /// Pool: spin picker position, bottom right.
  ///
  /// In en, this message translates to:
  /// **'Low and to the right'**
  String get games_pool_spinPos_lowRight;

  /// Pool: button that takes the shot.
  ///
  /// In en, this message translates to:
  /// **'Shoot'**
  String get games_pool_shoot;

  /// Pool: screen reader label of a pocket the viewer can call; {pocket} is a pocket name.
  ///
  /// In en, this message translates to:
  /// **'Call {pocket}'**
  String games_pool_callPocketLabel(String pocket);

  /// Pool: step control that puts the cue ball on the head spot.
  ///
  /// In en, this message translates to:
  /// **'Put the cue ball on the head spot'**
  String get games_pool_placeHeadSpot;

  /// Pool: step control that puts the cue ball in the centre.
  ///
  /// In en, this message translates to:
  /// **'Put the cue ball in the centre'**
  String get games_pool_placeCentre;

  /// Pool: step control that puts the cue ball on the foot spot.
  ///
  /// In en, this message translates to:
  /// **'Put the cue ball on the foot spot'**
  String get games_pool_placeFootSpot;

  /// Pool: step control that moves the cue ball left.
  ///
  /// In en, this message translates to:
  /// **'Move the cue ball left'**
  String get games_pool_moveCueLeft;

  /// Pool: step control that moves the cue ball right.
  ///
  /// In en, this message translates to:
  /// **'Move the cue ball right'**
  String get games_pool_moveCueRight;

  /// Pool: step control that moves the cue ball up.
  ///
  /// In en, this message translates to:
  /// **'Move the cue ball up'**
  String get games_pool_moveCueUp;

  /// Pool: step control that moves the cue ball down.
  ///
  /// In en, this message translates to:
  /// **'Move the cue ball down'**
  String get games_pool_moveCueDown;

  /// Pool: step control group name for calling the 8 ball's pocket.
  ///
  /// In en, this message translates to:
  /// **'Call the pocket for the 8 ball'**
  String get games_pool_stepCall;

  /// Pool: step control group name for placing the cue ball.
  ///
  /// In en, this message translates to:
  /// **'Place the cue ball'**
  String get games_pool_stepPlace;

  /// Pool: step control title for the power.
  ///
  /// In en, this message translates to:
  /// **'Choose how hard to hit.'**
  String get games_pool_stepPowerTitle;

  /// Pool: step control title for calling the pocket.
  ///
  /// In en, this message translates to:
  /// **'Choose the pocket for the 8 ball.'**
  String get games_pool_stepCallTitle;

  /// Pool: step control title for placing the cue ball.
  ///
  /// In en, this message translates to:
  /// **'Choose where to put the cue ball.'**
  String get games_pool_stepPlaceTitle;

  /// Pool: short step control button for calling the pocket.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get games_pool_stepCallShort;

  /// Pool: short step control button for placing the cue ball.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get games_pool_stepPlaceShort;

  /// Snakes and Ladders: first line of how to play. |
  ///
  /// In en, this message translates to:
  /// **'Take turns rolling one die. Your token moves that many squares.'**
  String get games_snakes_howToPlay1;

  /// Snakes and Ladders: how to play, ladders. |
  ///
  /// In en, this message translates to:
  /// **'Land at the foot of a ladder and you climb to its top.'**
  String get games_snakes_howToPlay2;

  /// Snakes and Ladders: how to play, snakes. |
  ///
  /// In en, this message translates to:
  /// **'Land on a snake\'s head and you slide down to its tail.'**
  String get games_snakes_howToPlay3;

  /// Snakes and Ladders: how to play, the last square. |
  ///
  /// In en, this message translates to:
  /// **'You need the exact number to land on 100. Roll more and your token turns back from 100.'**
  String get games_snakes_howToPlay4;

  /// Snakes and Ladders: how to play, how it ends. |
  ///
  /// In en, this message translates to:
  /// **'The game ends when one of you reaches 100.'**
  String get games_snakes_howToPlay5;

  /// Snakes and Ladders: how to play, no time limit. |
  ///
  /// In en, this message translates to:
  /// **'There is no clock. Roll whenever you like.'**
  String get games_snakes_howToPlay6;

  /// Snakes and Ladders: first coach mark, on the die. |
  ///
  /// In en, this message translates to:
  /// **'Pull the die down and let go to roll. The further you pull, the more it tumbles.'**
  String get games_snakes_coach1;

  /// Snakes and Ladders: second coach mark, on the board. |
  ///
  /// In en, this message translates to:
  /// **'A ladder carries you up. A snake carries you down.'**
  String get games_snakes_coach2;

  /// Snakes and Ladders: third coach mark, on the last square. |
  ///
  /// In en, this message translates to:
  /// **'Land exactly on 100 to finish.'**
  String get games_snakes_coach3;

  /// Snakes and Ladders: screen reader label of the sample picture on the landing page. |
  ///
  /// In en, this message translates to:
  /// **'A small board with a ladder, a snake and two tokens.'**
  String get games_snakes_sampleLabel;

  /// Snakes and Ladders: landing caption when the partner invited you; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name} started a game'**
  String games_snakes_captionInvited(String name);

  /// Snakes and Ladders: landing caption after you invited your partner. |
  ///
  /// In en, this message translates to:
  /// **'Invitation sent'**
  String get games_snakes_captionInvitationSent;

  /// Snakes and Ladders: landing caption of a game nobody has rolled in. |
  ///
  /// In en, this message translates to:
  /// **'No rolls yet'**
  String get games_snakes_captionNoRolls;

  /// Snakes and Ladders: landing caption with both squares; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'You {mine} · {name} {theirs}'**
  String games_snakes_captionPositions(int mine, String name, int theirs);

  /// Snakes and Ladders: button to open the last finished game. |
  ///
  /// In en, this message translates to:
  /// **'See the last game'**
  String get games_snakes_seeLastGame;

  /// Snakes and Ladders: title of the finished games list. |
  ///
  /// In en, this message translates to:
  /// **'Past games'**
  String get games_snakes_pastGames;

  /// Snakes and Ladders: shown when too many games were started in a short time. |
  ///
  /// In en, this message translates to:
  /// **'That is enough new games for now. Try again in a little while.'**
  String get games_snakes_tooManyGames;

  /// Snakes and Ladders: finished games list when it is empty. |
  ///
  /// In en, this message translates to:
  /// **'No finished games yet.'**
  String get games_snakes_pastGamesEmpty;

  /// Snakes and Ladders: finished games list when loading failed. |
  ///
  /// In en, this message translates to:
  /// **'Past games could not be loaded.'**
  String get games_snakes_pastGamesFailed;

  /// Snakes and Ladders: screen reader label of a finished game row; {date} is the date and time the row shows.
  ///
  /// In en, this message translates to:
  /// **'Game of {date}'**
  String games_snakes_pastGameLabel(String date);

  /// Snakes and Ladders: invitation title; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name} started a game'**
  String games_snakes_invitationTitle(String name);

  /// Snakes and Ladders: invitation text for the invited partner. |
  ///
  /// In en, this message translates to:
  /// **'Take turns rolling one die up a board of ladders and snakes. You have the opening roll. There is no clock.'**
  String get games_snakes_invitationBody;

  /// Snakes and Ladders: button to accept the invitation. |
  ///
  /// In en, this message translates to:
  /// **'Join the game'**
  String get games_snakes_join;

  /// Snakes and Ladders: button to leave the invitation for later. |
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get games_snakes_notNow;

  /// Snakes and Ladders: shown when accepting the invitation failed. |
  ///
  /// In en, this message translates to:
  /// **'You could not join. Try again.'**
  String get games_snakes_joinFailed;

  /// Snakes and Ladders: title after you invited; {name} is the partner's name or 'your partner'.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to join'**
  String games_snakes_sentTitle(String name);

  /// Snakes and Ladders: text after you invited; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'The invitation is in your chat. {name} has the opening roll after joining.'**
  String games_snakes_sentBody(String name);

  /// Snakes and Ladders: button to withdraw the invitation. |
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get games_snakes_cancelInvitation;

  /// Snakes and Ladders: the word for square 0 in the square readouts, in lower case. |
  ///
  /// In en, this message translates to:
  /// **'start'**
  String get games_snakes_squareStart;

  /// Snakes and Ladders: your square above the board; {square} is a number or the word for the start.
  ///
  /// In en, this message translates to:
  /// **'You: {square}'**
  String games_snakes_readoutYou(String square);

  /// Snakes and Ladders: partner's square above the board; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name}: {square}'**
  String games_snakes_readoutPartner(String name, String square);

  /// Snakes and Ladders: the square part of the partner readout, shown after the name, which is shown separately.
  ///
  /// In en, this message translates to:
  /// **': {square}'**
  String games_snakes_readoutSquareAfterName(String square);

  /// Snakes and Ladders: line above the die before anyone has rolled. |
  ///
  /// In en, this message translates to:
  /// **'Nobody has rolled yet.'**
  String get games_snakes_noRollsYet;

  /// Snakes and Ladders: line above the die on your turn. |
  ///
  /// In en, this message translates to:
  /// **'Your roll'**
  String get games_snakes_yourRoll;

  /// Snakes and Ladders: line on your turn when one exact number reaches 100.
  ///
  /// In en, this message translates to:
  /// **'Your roll. Exactly {n} reaches 100.'**
  String games_snakes_yourRollExact(int n);

  /// Snakes and Ladders: line above the die on the partner's turn; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s roll'**
  String games_snakes_partnersRoll(String name);

  /// Snakes and Ladders: shown when a roll failed to save. |
  ///
  /// In en, this message translates to:
  /// **'The roll did not go through. Pull the die again.'**
  String get games_snakes_rollFailed;

  /// Snakes and Ladders: shown when the game has no board. |
  ///
  /// In en, this message translates to:
  /// **'This game could not be set up. End it, then start a new one.'**
  String get games_snakes_notSetUp;

  /// Snakes and Ladders: menu item and button to end the game. |
  ///
  /// In en, this message translates to:
  /// **'End this game'**
  String get games_snakes_endThisGame;

  /// Snakes and Ladders: title of the end game question. |
  ///
  /// In en, this message translates to:
  /// **'End this game?'**
  String get games_snakes_leaveTitle;

  /// Snakes and Ladders: text of the end game question; {name} is the partner's name or 'your partner'.
  ///
  /// In en, this message translates to:
  /// **'It ends for you and {name}. Nobody reaches 100.'**
  String games_snakes_leaveBody(String name);

  /// Snakes and Ladders: button to stay in the game. |
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get games_snakes_keepPlaying;

  /// Snakes and Ladders: button to confirm ending the game. |
  ///
  /// In en, this message translates to:
  /// **'End game'**
  String get games_snakes_endGame;

  /// Snakes and Ladders: the word for you at the start of a move sentence. |
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get games_snakes_you;

  /// Snakes and Ladders: a move that reached 100; {who} is 'You' or the partner's name.
  ///
  /// In en, this message translates to:
  /// **'{who} rolled {n} and reached 100.'**
  String games_snakes_movedReached(String who, int n);

  /// Snakes and Ladders: a move that overshot 100 and then landed on a snake; {m} is the square.
  ///
  /// In en, this message translates to:
  /// **'{who} rolled {n}, turned back from 100 and slid down to {m}.'**
  String games_snakes_movedBouncedSlid(String who, int n, int m);

  /// Snakes and Ladders: a move that overshot 100 and then landed on a ladder; {m} is the square.
  ///
  /// In en, this message translates to:
  /// **'{who} rolled {n}, turned back from 100 and climbed to {m}.'**
  String games_snakes_movedBouncedClimbed(String who, int n, int m);

  /// Snakes and Ladders: a move that overshot 100 and stopped on a plain square; {m} is the square.
  ///
  /// In en, this message translates to:
  /// **'{who} rolled {n}, turned back from 100 and stopped on {m}.'**
  String games_snakes_movedBounced(String who, int n, int m);

  /// Snakes and Ladders: a move that landed on a ladder; {m} is the square.
  ///
  /// In en, this message translates to:
  /// **'{who} rolled {n} and climbed to {m}.'**
  String games_snakes_movedClimbed(String who, int n, int m);

  /// Snakes and Ladders: a move that landed on a snake; {m} is the square.
  ///
  /// In en, this message translates to:
  /// **'{who} rolled {n} and slid down to {m}.'**
  String games_snakes_movedSlid(String who, int n, int m);

  /// Snakes and Ladders: a move that landed on a plain square; {m} is the square.
  ///
  /// In en, this message translates to:
  /// **'{who} rolled {n} and moved to {m}.'**
  String games_snakes_movedTo(String who, int n, int m);

  /// Snakes and Ladders: result headline when you reached 100. |
  ///
  /// In en, this message translates to:
  /// **'You reached 100'**
  String get games_snakes_headlineMine;

  /// Snakes and Ladders: result headline when the partner reached 100; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name} reached 100'**
  String games_snakes_headlineTheirs(String name);

  /// Snakes and Ladders: result headline when neither partner is named as reaching 100. |
  ///
  /// In en, this message translates to:
  /// **'The game is over'**
  String get games_snakes_headlineOver;

  /// Snakes and Ladders: the big word on the result screen, in capitals. |
  ///
  /// In en, this message translates to:
  /// **'HOME'**
  String get games_snakes_resultWord;

  /// Snakes and Ladders: result line with how many rolls the game took.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{The game took 1 roll.} other{The game took {n} rolls.}}'**
  String games_snakes_rollsLine(int n);

  /// Snakes and Ladders: title of a game that was ended early. |
  ///
  /// In en, this message translates to:
  /// **'This game ended before anyone reached 100.'**
  String get games_snakes_endedTitle;

  /// Snakes and Ladders: ended game, your square when you never moved. |
  ///
  /// In en, this message translates to:
  /// **'You were at the start.'**
  String get games_snakes_endedYouStart;

  /// Snakes and Ladders: ended game, your square; {square} is a number.
  ///
  /// In en, this message translates to:
  /// **'You were on {square}.'**
  String games_snakes_endedYouOn(int square);

  /// Snakes and Ladders: ended game, partner never moved; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name} was at the start.'**
  String games_snakes_endedPartnerStart(String name);

  /// Snakes and Ladders: ended game, partner's square; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name} was on {square}.'**
  String games_snakes_endedPartnerOn(String name, int square);

  /// Snakes and Ladders: title of a game that was ended before any roll. |
  ///
  /// In en, this message translates to:
  /// **'This game ended before it was played.'**
  String get games_snakes_endedUnplayedTitle;

  /// Snakes and Ladders: text of a game that was ended before any roll. |
  ///
  /// In en, this message translates to:
  /// **'Start a new one from Snakes and Ladders whenever you like.'**
  String get games_snakes_endedUnplayedBody;

  /// Snakes and Ladders: title when the game is gone. |
  ///
  /// In en, this message translates to:
  /// **'This game could not be found.'**
  String get games_snakes_notFoundTitle;

  /// Snakes and Ladders: screen reader, your square when you never moved. |
  ///
  /// In en, this message translates to:
  /// **'You are at the start.'**
  String get games_snakes_boardLabelYouStart;

  /// Snakes and Ladders: screen reader, your square.
  ///
  /// In en, this message translates to:
  /// **'You are on square {square}.'**
  String games_snakes_boardLabelYouOn(int square);

  /// Snakes and Ladders: screen reader, partner never moved; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name} is at the start.'**
  String games_snakes_boardLabelPartnerStart(String name);

  /// Snakes and Ladders: screen reader, partner's square; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name} is on square {square}.'**
  String games_snakes_boardLabelPartnerOn(String name, int square);

  /// Snakes and Ladders: screen reader description of the board; {own} and {other} are the two sentences about each token.
  ///
  /// In en, this message translates to:
  /// **'Board of 100 squares. {own} {other}'**
  String games_snakes_boardLabel(String own, String other);

  /// Snakes and Ladders: screen reader label of the die you can pull. |
  ///
  /// In en, this message translates to:
  /// **'Roll the die'**
  String get games_snakes_rollTheDie;

  /// Snakes and Ladders: screen reader label of the die while it rolls. |
  ///
  /// In en, this message translates to:
  /// **'Rolling'**
  String get games_snakes_rolling;

  /// Snakes and Ladders: screen reader label of the die after a roll.
  ///
  /// In en, this message translates to:
  /// **'The die shows {n}'**
  String games_snakes_dieShows(int n);

  /// Snakes and Ladders: screen reader label of your token. |
  ///
  /// In en, this message translates to:
  /// **'Your token'**
  String get games_snakes_tokenYou;

  /// Snakes and Ladders: screen reader label of the partner's token; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s token'**
  String games_snakes_tokenPartner(String name);

  /// Snakes and Ladders: status pill on the invitation screen of the player who was invited. |
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get games_snakes_inviteWaitingForYou;

  /// Word Hunt: first line of how to play. |
  ///
  /// In en, this message translates to:
  /// **'One word is hidden in a grid of letters.'**
  String get games_wordHunt_howToPlay1;

  /// Word Hunt: how to play, marking the word. |
  ///
  /// In en, this message translates to:
  /// **'Drag across its letters to mark it. It can run in any direction, backwards and diagonally too.'**
  String get games_wordHunt_howToPlay2;

  /// Word Hunt: how to play, the clock. 'Start' is the button label. |
  ///
  /// In en, this message translates to:
  /// **'Your clock starts when you tap Start, and you have 10 minutes.'**
  String get games_wordHunt_howToPlay3;

  /// Word Hunt: how to play, playing separately. |
  ///
  /// In en, this message translates to:
  /// **'You each hunt on your own, whenever you like.'**
  String get games_wordHunt_howToPlay4;

  /// Word Hunt: how to play, the result. |
  ///
  /// In en, this message translates to:
  /// **'When each of you has finished, the result opens: the two times and where the word was.'**
  String get games_wordHunt_howToPlay5;

  /// Word Hunt: how to play, no winner and no penalty. |
  ///
  /// In en, this message translates to:
  /// **'Nobody wins. A wrong guess costs nothing.'**
  String get games_wordHunt_howToPlay6;

  /// Word Hunt: first coach mark, on the grid. |
  ///
  /// In en, this message translates to:
  /// **'One word is hidden in a grid of letters.'**
  String get games_wordHunt_coach1;

  /// Word Hunt: second coach mark, on the grid. |
  ///
  /// In en, this message translates to:
  /// **'Drag across its letters. Any direction counts, backwards and diagonally too.'**
  String get games_wordHunt_coach2;

  /// Word Hunt: third coach mark; 'Start' is the button label. |
  ///
  /// In en, this message translates to:
  /// **'Your clock starts when you tap Start.'**
  String get games_wordHunt_coach3;

  /// Word Hunt: landing caption when the partner invited you; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name} started a hunt'**
  String games_wordHunt_captionInvited(String name);

  /// Word Hunt: landing caption after you invited your partner. |
  ///
  /// In en, this message translates to:
  /// **'Invitation sent'**
  String get games_wordHunt_captionInvitationSent;

  /// Word Hunt: landing caption before your clock starts. |
  ///
  /// In en, this message translates to:
  /// **'Start when you are ready'**
  String get games_wordHunt_captionStart;

  /// Word Hunt: landing caption while you hunt. |
  ///
  /// In en, this message translates to:
  /// **'Your clock is running'**
  String get games_wordHunt_captionHunting;

  /// Word Hunt: landing caption after you found the word. |
  ///
  /// In en, this message translates to:
  /// **'You found it'**
  String get games_wordHunt_captionFound;

  /// Word Hunt: landing caption after you stopped or ran out of time. |
  ///
  /// In en, this message translates to:
  /// **'You did not find it this time'**
  String get games_wordHunt_captionNotFound;

  /// Word Hunt: button to open the last finished hunt. |
  ///
  /// In en, this message translates to:
  /// **'See the last hunt'**
  String get games_wordHunt_seeLastHunt;

  /// Word Hunt: title of the finished hunts list. |
  ///
  /// In en, this message translates to:
  /// **'Past games'**
  String get games_wordHunt_pastGames;

  /// Word Hunt: shown when too many hunts were started in a short time. |
  ///
  /// In en, this message translates to:
  /// **'That is enough new games for now. Try again in a little while.'**
  String get games_wordHunt_tooManyGames;

  /// Word Hunt: finished hunts list when it is empty. |
  ///
  /// In en, this message translates to:
  /// **'No finished hunts yet.'**
  String get games_wordHunt_pastGamesEmpty;

  /// Word Hunt: finished hunts list when loading failed. |
  ///
  /// In en, this message translates to:
  /// **'Past games could not be loaded.'**
  String get games_wordHunt_pastGamesFailed;

  /// Word Hunt: screen reader label of a finished hunt row; {date} is the date the row shows.
  ///
  /// In en, this message translates to:
  /// **'Hunt of {date}'**
  String games_wordHunt_pastHuntLabel(String date);

  /// Word Hunt: invitation title; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name} started a hunt'**
  String games_wordHunt_invitationTitle(String name);

  /// Word Hunt: invitation text for the invited partner. |
  ///
  /// In en, this message translates to:
  /// **'One word is hidden in a grid of letters. You each look for it on your own. Your clock starts when you tap Start, not now.'**
  String get games_wordHunt_invitationBody;

  /// Word Hunt: button to accept the invitation. |
  ///
  /// In en, this message translates to:
  /// **'Join the hunt'**
  String get games_wordHunt_join;

  /// Word Hunt: button to leave the invitation for later. |
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get games_wordHunt_notNow;

  /// Word Hunt: shown when accepting the invitation failed. |
  ///
  /// In en, this message translates to:
  /// **'You could not join. Try again.'**
  String get games_wordHunt_joinFailed;

  /// Word Hunt: title after you invited; {name} is the partner's name or 'your partner'.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to join'**
  String games_wordHunt_sentTitle(String name);

  /// Word Hunt: text after you invited; {name} is the partner's name or 'your partner'.
  ///
  /// In en, this message translates to:
  /// **'The invitation is in your chat. Nothing starts until {name} joins. Your clock starts only when you tap Start.'**
  String games_wordHunt_sentBody(String name);

  /// Word Hunt: button to withdraw the invitation. |
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get games_wordHunt_cancelInvitation;

  /// Word Hunt: title of the screen before you start; {n} is how many letters the word has.
  ///
  /// In en, this message translates to:
  /// **'A {n}-letter word is hidden in the grid.'**
  String games_wordHunt_startTitle(int n);

  /// Word Hunt: text of the screen before you start. |
  ///
  /// In en, this message translates to:
  /// **'It can run in any direction, backwards and diagonally too. Drag across its letters when you see it.'**
  String get games_wordHunt_startBody;

  /// Word Hunt: clock text of the screen before you start. |
  ///
  /// In en, this message translates to:
  /// **'Your clock starts when you tap Start. You have 10 minutes.'**
  String get games_wordHunt_startClock;

  /// Word Hunt: button that starts your clock. |
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get games_wordHunt_start;

  /// Word Hunt: shown when starting the hunt failed. |
  ///
  /// In en, this message translates to:
  /// **'The hunt could not start. Try again.'**
  String get games_wordHunt_startFailed;

  /// Word Hunt: menu item and button to end the hunt before anyone starts. |
  ///
  /// In en, this message translates to:
  /// **'End this hunt'**
  String get games_wordHunt_endThisHunt;

  /// Word Hunt: title of the end hunt question. |
  ///
  /// In en, this message translates to:
  /// **'End this hunt?'**
  String get games_wordHunt_endHuntTitle;

  /// Word Hunt: text of the end hunt question; {name} is the partner's name or 'your partner'.
  ///
  /// In en, this message translates to:
  /// **'This ends the hunt for you and {name}. A hunt can be ended only while neither of you has started looking.'**
  String games_wordHunt_endHuntBody(String name);

  /// Word Hunt: button to keep the hunt. |
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get games_wordHunt_keepHunt;

  /// Word Hunt: button to confirm ending the hunt. |
  ///
  /// In en, this message translates to:
  /// **'End hunt'**
  String get games_wordHunt_endHunt;

  /// Word Hunt: shown when the server refused to end the hunt. |
  ///
  /// In en, this message translates to:
  /// **'This hunt could not be ended. It may already have begun.'**
  String get games_wordHunt_endRefused;

  /// Word Hunt: small line in the header over the hidden word. |
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get games_wordHunt_find;

  /// Word Hunt: clock label while time counts up. |
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get games_wordHunt_time;

  /// Word Hunt: clock label while time counts down. |
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get games_wordHunt_timeLeft;

  /// Word Hunt: shown when the clock ran out. |
  ///
  /// In en, this message translates to:
  /// **'Time is up.'**
  String get games_wordHunt_timeUp;

  /// Word Hunt: shown when a guess failed to save. |
  ///
  /// In en, this message translates to:
  /// **'That guess did not go through. Try again.'**
  String get games_wordHunt_guessFailed;

  /// Word Hunt: button to give up looking. |
  ///
  /// In en, this message translates to:
  /// **'Stop looking'**
  String get games_wordHunt_stopLooking;

  /// Word Hunt: title of the stop looking question. |
  ///
  /// In en, this message translates to:
  /// **'Stop looking?'**
  String get games_wordHunt_stopTitle;

  /// Word Hunt: text of the stop looking question; {name} is the partner's name or 'your partner'.
  ///
  /// In en, this message translates to:
  /// **'Your hunt ends here. You will see where the word was when {name} has finished too. Nothing is scored either way.'**
  String games_wordHunt_stopBody(String name);

  /// Word Hunt: button to carry on looking. |
  ///
  /// In en, this message translates to:
  /// **'Keep looking'**
  String get games_wordHunt_keepLooking;

  /// Word Hunt: title on the waiting screen after you found the word. |
  ///
  /// In en, this message translates to:
  /// **'You found it'**
  String get games_wordHunt_waitFound;

  /// Word Hunt: title on the waiting screen after you did not find the word. |
  ///
  /// In en, this message translates to:
  /// **'You did not find it this time'**
  String get games_wordHunt_waitNotFound;

  /// Word Hunt: line on the waiting screen; {name} is the partner's name or 'your partner'.
  ///
  /// In en, this message translates to:
  /// **'The result opens when {name} has finished.'**
  String games_wordHunt_waitLine(String name);

  /// Word Hunt: label over the grid that shows where the word was. |
  ///
  /// In en, this message translates to:
  /// **'Where it was'**
  String get games_wordHunt_whereItWas;

  /// Word Hunt: result line when both times are within a second. |
  ///
  /// In en, this message translates to:
  /// **'Within a second of each other.'**
  String get games_wordHunt_withinASecond;

  /// Word Hunt: the word for you in the result. |
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get games_wordHunt_you;

  /// Word Hunt: a result row when someone did not find the word. |
  ///
  /// In en, this message translates to:
  /// **'Did not find it'**
  String get games_wordHunt_didNotFindIt;

  /// Word Hunt: a result row when someone never played. |
  ///
  /// In en, this message translates to:
  /// **'Did not play'**
  String get games_wordHunt_didNotPlay;

  /// Word Hunt: title when the hunt is gone. |
  ///
  /// In en, this message translates to:
  /// **'This hunt could not be found.'**
  String get games_wordHunt_notFoundTitle;

  /// Word Hunt: title of a hunt that was ended before anyone played. |
  ///
  /// In en, this message translates to:
  /// **'This hunt ended before it was played.'**
  String get games_wordHunt_endedTitle;

  /// Word Hunt: text of a hunt that was ended before anyone played. |
  ///
  /// In en, this message translates to:
  /// **'Start a new one from Word Hunt whenever you like.'**
  String get games_wordHunt_endedBody;

  /// Word Hunt: title when the hunt has no puzzle. |
  ///
  /// In en, this message translates to:
  /// **'This hunt could not be set up.'**
  String get games_wordHunt_notSetUpTitle;

  /// Word Hunt: text when the hunt has no puzzle. |
  ///
  /// In en, this message translates to:
  /// **'It clears by itself within a day. Then you can start a new one.'**
  String get games_wordHunt_notSetUpBody;

  /// Word Hunt: result headline when both found the word; {name} is the partner's name or 'your partner'.
  ///
  /// In en, this message translates to:
  /// **'You and {name} found it'**
  String games_wordHunt_headlineTogether(String name);

  /// Word Hunt: result headline when only you found the word. |
  ///
  /// In en, this message translates to:
  /// **'You found it'**
  String get games_wordHunt_headlineYou;

  /// Word Hunt: result headline when only the partner found the word; {name} is the partner's name or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name} found it'**
  String games_wordHunt_headlinePartner(String name);

  /// Word Hunt: result headline when nobody found the word. |
  ///
  /// In en, this message translates to:
  /// **'Nobody found it this time'**
  String get games_wordHunt_headlineNobody;

  /// Word Hunt: screen reader label of the letter grid. |
  ///
  /// In en, this message translates to:
  /// **'Letter grid, 10 by 10'**
  String get games_wordHunt_gridLabel;

  /// Word Hunt: screen reader label of one grid cell; row and column are counted from 1.
  ///
  /// In en, this message translates to:
  /// **'{letter}, row {row}, column {column}'**
  String games_wordHunt_cellLabel(String letter, int row, int column);

  /// Word Hunt: screen reader hint on the first cell of a word. |
  ///
  /// In en, this message translates to:
  /// **'Double tap the first letter of the word'**
  String get games_wordHunt_firstLetterHint;

  /// Word Hunt: screen reader hint on the last cell of a word. |
  ///
  /// In en, this message translates to:
  /// **'Double tap the last letter of the word'**
  String get games_wordHunt_lastLetterHint;

  /// Word Hunt: screen reader announcement of a wrong guess. |
  ///
  /// In en, this message translates to:
  /// **'Not there.'**
  String get games_wordHunt_missAnnounced;

  /// Word Hunt: screen reader announcement when the word is found. |
  ///
  /// In en, this message translates to:
  /// **'You found it.'**
  String get games_wordHunt_foundAnnounced;

  /// Word Hunt: screen reader label of the sample picture on the landing page. |
  ///
  /// In en, this message translates to:
  /// **'A sample grid with the word LOVE marked.'**
  String get games_wordHunt_sampleLabel;

  /// Word Hunt: screen reader description of where the word was, counted from 1.
  ///
  /// In en, this message translates to:
  /// **'The word was {word}, from row {fromRow}, column {fromColumn} to row {toRow}, column {toColumn}.'**
  String games_wordHunt_placementLabel(String word, int fromRow, int fromColumn, int toRow, int toColumn);

  /// Word Hunt: status pill on the invitation screen of the player who was invited. |
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get games_wordHunt_inviteWaitingForYou;

  /// 36 Questions: how-to-play rule 1.
  ///
  /// In en, this message translates to:
  /// **'Three chapters of twelve questions. Each chapter goes a little deeper.'**
  String get games_thirtySix_howToPlay1;

  /// 36 Questions: how-to-play rule 2.
  ///
  /// In en, this message translates to:
  /// **'You each answer the same question, in your own words.'**
  String get games_thirtySix_howToPlay2;

  /// 36 Questions: how-to-play rule 3.
  ///
  /// In en, this message translates to:
  /// **'Answers are shown once you have each answered, never before.'**
  String get games_thirtySix_howToPlay3;

  /// 36 Questions: how-to-play rule 4.
  ///
  /// In en, this message translates to:
  /// **'Answer at your own pace: you never wait to go on to the next question.'**
  String get games_thirtySix_howToPlay4;

  /// 36 Questions: how-to-play rule 5.
  ///
  /// In en, this message translates to:
  /// **'A chapter has two skips between you.'**
  String get games_thirtySix_howToPlay5;

  /// 36 Questions: how-to-play rule 6.
  ///
  /// In en, this message translates to:
  /// **'There is no clock. A chapter can wait for days.'**
  String get games_thirtySix_howToPlay6;

  /// 36 Questions: landing page row and title of the journey screen.
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get games_thirtySix_yourJourney;

  /// 36 Questions: landing page row that opens the questions shared by the community.
  ///
  /// In en, this message translates to:
  /// **'From the community'**
  String get games_thirtySix_fromCommunity;

  /// 36 Questions: subtitle of a chapter row that cannot start until an earlier chapter is done.
  ///
  /// In en, this message translates to:
  /// **'After Chapter {number}'**
  String games_thirtySix_afterChapter(int number);

  /// 36 Questions: subtitle of the first chapter row before any journey has started.
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get games_thirtySix_startHere;

  /// 36 Questions: subtitle of a finished chapter row.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get games_thirtySix_completed;

  /// 36 Questions: subtitle of the chapter row that is being played.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get games_thirtySix_inProgress;

  /// 36 Questions: subtitle of the chapter row that comes next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get games_thirtySix_next;

  /// 36 Questions: subtitle of a chapter row in a journey that was ended.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get games_thirtySix_ended;

  /// 36 Questions: subtitle of the next chapter row on the journey screen; {name} is the partner name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Invite {name}'**
  String games_thirtySix_invitePartner(String name);

  /// 36 Questions: name of chapter 1.
  ///
  /// In en, this message translates to:
  /// **'Warm Up'**
  String get games_thirtySix_chapterName1;

  /// 36 Questions: name of chapter 2.
  ///
  /// In en, this message translates to:
  /// **'Deeper'**
  String get games_thirtySix_chapterName2;

  /// 36 Questions: name of chapter 3.
  ///
  /// In en, this message translates to:
  /// **'Vulnerable'**
  String get games_thirtySix_chapterName3;

  /// 36 Questions: line under the title of chapter 1, before it starts.
  ///
  /// In en, this message translates to:
  /// **'The conversation starts here. Let\'s get comfortable together.'**
  String get games_thirtySix_chapterDesc1;

  /// 36 Questions: line under the title of chapter 2, before it starts.
  ///
  /// In en, this message translates to:
  /// **'You have warmed up together. Chapter 2 goes deeper.'**
  String get games_thirtySix_chapterDesc2;

  /// 36 Questions: line under the title of chapter 3, before it starts.
  ///
  /// In en, this message translates to:
  /// **'You have gone deeper than most couples do. Chapter 3 is the most vulnerable.'**
  String get games_thirtySix_chapterDesc3;

  /// 36 Questions: name of a chapter with no known name.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String games_thirtySix_chapterNumbered(int number);

  /// 36 Questions: title of a chapter: its number and its name.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}: {name}'**
  String games_thirtySix_chapterTitle(int number, String name);

  /// 36 Questions: landing caption between chapters.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number} is next'**
  String games_thirtySix_captionNext(int number);

  /// 36 Questions: landing caption for an invitation whose questions are not read yet.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String games_thirtySix_captionChapter(int number);

  /// 36 Questions: landing caption for an invitation from the partner.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number} · {total} questions'**
  String games_thirtySix_captionQuestions(int number, int total);

  /// 36 Questions: landing caption when answers revealed while the viewer was away.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number} · {count, plural, =1{1 answer to read} other{{count} answers to read}}'**
  String games_thirtySix_captionAnswersToRead(int number, int count);

  /// 36 Questions: landing caption when a question is waiting for the viewer.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number} · Question {question} of {total}'**
  String games_thirtySix_captionQuestionOf(int number, int question, int total);

  /// 36 Questions: landing caption when the viewer answered everything.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number} · All {total} answered'**
  String games_thirtySix_captionAllAnswered(int number, int total);

  /// 36 Questions: landing caption when every answer has been revealed.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number} · Ready to finish'**
  String games_thirtySix_captionReady(int number);

  /// 36 Questions: shown when a journey is started with no active relationship.
  ///
  /// In en, this message translates to:
  /// **'Games unlock only for an active relationship.'**
  String get games_thirtySix_startNeedsRelationship;

  /// 36 Questions: shown when every chapter of the journey is done.
  ///
  /// In en, this message translates to:
  /// **'This journey has no chapter left to start.'**
  String get games_thirtySix_startNoChapterLeft;

  /// 36 Questions: shown when the chapter invitation failed to send.
  ///
  /// In en, this message translates to:
  /// **'The invitation could not be sent. Try again.'**
  String get games_thirtySix_startInvitationNotSent;

  /// 36 Questions: title of the question before a new journey begins.
  ///
  /// In en, this message translates to:
  /// **'Start a new journey?'**
  String get games_thirtySix_startNewJourneyTitle;

  /// 36 Questions: body of the new journey question; {partner} and {partnerStart} are the partner name, or your partner / Your partner.
  ///
  /// In en, this message translates to:
  /// **'You and {partner} begin again at Chapter 1. {partnerStart} gets an invitation.'**
  String games_thirtySix_startNewJourneyBody(String partner, String partnerStart);

  /// 36 Questions: confirm button of the new journey question.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get games_thirtySix_startYes;

  /// 36 Questions: title of the question before a chapter invitation is sent.
  ///
  /// In en, this message translates to:
  /// **'Invite {partner} to Chapter {number}?'**
  String games_thirtySix_inviteTitle(String partner, int number);

  /// 36 Questions: body of the chapter invitation question.
  ///
  /// In en, this message translates to:
  /// **'{chapterTitle}. {count} questions, about 20 minutes.'**
  String games_thirtySix_inviteBody(String chapterTitle, int count);

  /// 36 Questions: confirm button of the chapter invitation question.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get games_thirtySix_sendInvitation;

  /// 36 Questions: decline button of the questions in this game.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get games_thirtySix_notNow;

  /// 36 Questions: Leave row in the settings sheet, and the button that ends the journey for both.
  ///
  /// In en, this message translates to:
  /// **'End journey'**
  String get games_thirtySix_endJourney;

  /// 36 Questions: title of the question before the journey is ended.
  ///
  /// In en, this message translates to:
  /// **'End this journey?'**
  String get games_thirtySix_endJourneyTitle;

  /// 36 Questions: body of the end journey question while a chapter is being played.
  ///
  /// In en, this message translates to:
  /// **'The journey ends for you and {partner}, and the chapter in play with it. A new journey starts again from Chapter 1.'**
  String games_thirtySix_endJourneyBodyInPlay(String partner);

  /// 36 Questions: body of the end journey question between chapters.
  ///
  /// In en, this message translates to:
  /// **'The journey ends for you and {partner}. A new journey starts again from Chapter 1.'**
  String games_thirtySix_endJourneyBodyBetween(String partner);

  /// 36 Questions: button that keeps the journey instead of ending it.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get games_thirtySix_keepGoing;

  /// 36 Questions: shown when the chapter cannot be found.
  ///
  /// In en, this message translates to:
  /// **'This chapter could not be found.'**
  String get games_thirtySix_chapterNotFound;

  /// 36 Questions: heading when an invitation ran out.
  ///
  /// In en, this message translates to:
  /// **'This invitation has ended'**
  String get games_thirtySix_invitationEnded;

  /// 36 Questions: heading when the chapter was ended.
  ///
  /// In en, this message translates to:
  /// **'This chapter has ended'**
  String get games_thirtySix_chapterEnded;

  /// 36 Questions: line under the invitation ended heading.
  ///
  /// In en, this message translates to:
  /// **'Invitations last 48 hours. Start the chapter again from 36 Questions.'**
  String get games_thirtySix_invitationEndedBody;

  /// 36 Questions: line under the chapter ended heading.
  ///
  /// In en, this message translates to:
  /// **'Start again from 36 Questions whenever you like.'**
  String get games_thirtySix_chapterEndedBody;

  /// 36 Questions: status pill on the invitation the partner sent.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get games_thirtySix_waitingForYou;

  /// 36 Questions: heading of the invitation the partner sent.
  ///
  /// In en, this message translates to:
  /// **'{partner} invited you to {chapterTitle}'**
  String games_thirtySix_invitedYouTo(String partner, String chapterTitle);

  /// 36 Questions: status pill on the invitation the viewer sent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent'**
  String get games_thirtySix_invitationSent;

  /// 36 Questions: heading of the invitation the viewer sent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {partner}'**
  String games_thirtySix_invitationSentTo(String partner);

  /// 36 Questions: line under the invitation sent heading.
  ///
  /// In en, this message translates to:
  /// **'{chapterTitle}. This invitation expires in 48 hours. You can start answering now.'**
  String games_thirtySix_invitationSentBody(String chapterTitle);

  /// 36 Questions: button that opens the first question before the partner joins.
  ///
  /// In en, this message translates to:
  /// **'Start answering'**
  String get games_thirtySix_startAnswering;

  /// 36 Questions: button that cancels the invitation the viewer sent.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get games_thirtySix_cancelInvitation;

  /// 36 Questions: shown when the viewer cancels an invitation the partner just accepted.
  ///
  /// In en, this message translates to:
  /// **'{partner} had already joined. The chapter has started.'**
  String games_thirtySix_alreadyJoined(String partner);

  /// 36 Questions: fact chip on an invitation: how many questions a chapter has.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String games_thirtySix_factQuestions(int count);

  /// 36 Questions: fact chip on an invitation: how long a chapter takes.
  ///
  /// In en, this message translates to:
  /// **'About 20 minutes'**
  String get games_thirtySix_factMinutes;

  /// 36 Questions: button that starts a chapter after its introduction.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get games_thirtySix_begin;

  /// 36 Questions: line under the chapter introduction.
  ///
  /// In en, this message translates to:
  /// **'{count} questions · about 20 minutes'**
  String games_thirtySix_chapterLength(int count);

  /// 36 Questions: title of the dialog on the waiting screen.
  ///
  /// In en, this message translates to:
  /// **'Leave for now?'**
  String get games_thirtySix_leaveForNowTitle;

  /// 36 Questions: body of the leave dialog on the waiting screen.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved. The game stays in your chat, and you can pick it up from there.'**
  String get games_thirtySix_leaveForNowBody;

  /// 36 Questions: button that leaves the waiting screen.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get games_thirtySix_leave;

  /// 36 Questions: button that goes on to another open question.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get games_thirtySix_nextQuestion;

  /// 36 Questions: button that reads the chapter again to show the answers.
  ///
  /// In en, this message translates to:
  /// **'See the answers'**
  String get games_thirtySix_seeTheAnswers;

  /// 36 Questions: button that opens the answers already revealed.
  ///
  /// In en, this message translates to:
  /// **'See answers so far'**
  String get games_thirtySix_seeAnswersSoFar;

  /// 36 Questions: label over the viewer's own answer, and over the answer field.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get games_thirtySix_yourAnswer;

  /// 36 Questions: heading on the waiting screen once both answered.
  ///
  /// In en, this message translates to:
  /// **'{partner} has answered'**
  String games_thirtySix_partnerHasAnswered(String partner);

  /// 36 Questions: line under the heading once both answered.
  ///
  /// In en, this message translates to:
  /// **'Your answers are ready.'**
  String get games_thirtySix_answersReady;

  /// 36 Questions: line on the waiting screen.
  ///
  /// In en, this message translates to:
  /// **'{partner} sees your answer once they have answered.'**
  String games_thirtySix_partnerSeesOnceAnswered(String partner);

  /// 36 Questions: label over the viewer's own answer.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get games_thirtySix_you;

  /// 36 Questions: said in place of an answer that was taken back.
  ///
  /// In en, this message translates to:
  /// **'This answer was removed.'**
  String get games_thirtySix_answerRemoved;

  /// 36 Questions: said in place of the partner's answer before they answer.
  ///
  /// In en, this message translates to:
  /// **'{partner} has not answered yet.'**
  String games_thirtySix_partnerNotAnsweredYet(String partner);

  /// 36 Questions: title of the dialog shown for a very short answer.
  ///
  /// In en, this message translates to:
  /// **'Short answer'**
  String get games_thirtySix_shortAnswerTitle;

  /// 36 Questions: body of the short answer dialog.
  ///
  /// In en, this message translates to:
  /// **'Your answer is quite short. A sentence or two is enough.\n\nDo you want to submit it anyway?'**
  String get games_thirtySix_shortAnswerBody;

  /// 36 Questions: button that goes back to the answer.
  ///
  /// In en, this message translates to:
  /// **'Keep writing'**
  String get games_thirtySix_keepWriting;

  /// 36 Questions: button that sends the short answer.
  ///
  /// In en, this message translates to:
  /// **'Submit anyway'**
  String get games_thirtySix_submitAnyway;

  /// 36 Questions: title of the skip question dialog.
  ///
  /// In en, this message translates to:
  /// **'Skip this question?'**
  String get games_thirtySix_skipTitle;

  /// 36 Questions: body of the skip dialog; {left} is how many skips remain.
  ///
  /// In en, this message translates to:
  /// **'A replacement question will be selected. You have {left, plural, =1{1 skip} other{{left} skips}} remaining.'**
  String games_thirtySix_skipBody(int left);

  /// 36 Questions: cancel button of the dialogs in this game.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get games_thirtySix_cancel;

  /// 36 Questions: confirm button of the skip dialog.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get games_thirtySix_skip;

  /// 36 Questions: first step of the tutorial on the question screen.
  ///
  /// In en, this message translates to:
  /// **'Read the question. There is no clock.'**
  String get games_thirtySix_coach1;

  /// 36 Questions: second step of the tutorial on the question screen.
  ///
  /// In en, this message translates to:
  /// **'Write your answer. A sentence or two is enough.'**
  String get games_thirtySix_coach2;

  /// 36 Questions: third step of the tutorial on the question screen.
  ///
  /// In en, this message translates to:
  /// **'{partner} answers the same question. You see each other\'s answers once you have each answered.'**
  String games_thirtySix_coach3(String partner);

  /// 36 Questions: shown when a skip failed.
  ///
  /// In en, this message translates to:
  /// **'The question could not be skipped. Try again.'**
  String get games_thirtySix_skipFailed;

  /// 36 Questions: shown when an answer failed to send.
  ///
  /// In en, this message translates to:
  /// **'Your answer could not be sent. Try again.'**
  String get games_thirtySix_sendFailed;

  /// 36 Questions: shown when the chapter has no skips left.
  ///
  /// In en, this message translates to:
  /// **'No skips left. You share two per chapter.'**
  String get games_thirtySix_noSkipsLeft;

  /// 36 Questions: shown when the partner answered the question the viewer wanted to skip.
  ///
  /// In en, this message translates to:
  /// **'{partner} has already answered this one.'**
  String games_thirtySix_partnerAlready(String partner);

  /// 36 Questions: shown when the question changed under the typed answer.
  ///
  /// In en, this message translates to:
  /// **'This question was swapped. Your words are still here.'**
  String get games_thirtySix_questionSwapped;

  /// 36 Questions: hint in the empty answer field.
  ///
  /// In en, this message translates to:
  /// **'A sentence or two is enough...'**
  String get games_thirtySix_answerHint;

  /// 36 Questions: line under the answer field.
  ///
  /// In en, this message translates to:
  /// **'{partner} sees your answer once you have each answered.'**
  String games_thirtySix_partnerSeesAfter(String partner);

  /// 36 Questions: line under the answer field once the partner answered.
  ///
  /// In en, this message translates to:
  /// **'{partner} has answered this one.'**
  String games_thirtySix_partnerAnsweredThis(String partner);

  /// 36 Questions: button that sends the answer.
  ///
  /// In en, this message translates to:
  /// **'Submit answer'**
  String get games_thirtySix_submitAnswer;

  /// 36 Questions: button that skips the question.
  ///
  /// In en, this message translates to:
  /// **'Skip question'**
  String get games_thirtySix_skipQuestion;

  /// 36 Questions: header of the question screens.
  ///
  /// In en, this message translates to:
  /// **'Question {number} of {total}'**
  String games_thirtySix_questionOf(int number, int total);

  /// 36 Questions: the big word on the completion screens; shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get games_thirtySix_completeWord;

  /// 36 Questions: line on the chapter completion screen.
  ///
  /// In en, this message translates to:
  /// **'You and {partner} showed up for {chapterName}.'**
  String games_thirtySix_chapterShowedUp(String partner, String chapterName);

  /// 36 Questions: label over the chapter reflection.
  ///
  /// In en, this message translates to:
  /// **'One thread in your answers'**
  String get games_thirtySix_reflectionThread;

  /// 36 Questions: button that opens the chapter's answers.
  ///
  /// In en, this message translates to:
  /// **'View answers'**
  String get games_thirtySix_viewAnswers;

  /// 36 Questions: button on the last chapter completion.
  ///
  /// In en, this message translates to:
  /// **'See your journey'**
  String get games_thirtySix_seeYourJourney;

  /// 36 Questions: button that invites the partner to the next chapter.
  ///
  /// In en, this message translates to:
  /// **'Start Chapter {number}'**
  String games_thirtySix_startChapter(int number);

  /// 36 Questions: button that opens the chapter already in play.
  ///
  /// In en, this message translates to:
  /// **'Continue Chapter {number}'**
  String games_thirtySix_continueChapter(int number);

  /// 36 Questions: shown when closing a finished chapter failed.
  ///
  /// In en, this message translates to:
  /// **'This chapter could not be closed.'**
  String get games_thirtySix_chapterNotClosed;

  /// 36 Questions: first summary line of the journey completion screen.
  ///
  /// In en, this message translates to:
  /// **'36 questions. 3 chapters.'**
  String get games_thirtySix_journeySummary;

  /// 36 Questions: second summary line of the journey completion screen.
  ///
  /// In en, this message translates to:
  /// **'You and {partner} showed up for all of it.'**
  String games_thirtySix_journeyShowedUp(String partner);

  /// 36 Questions: label over the journey reflection.
  ///
  /// In en, this message translates to:
  /// **'Your journey reflection'**
  String get games_thirtySix_journeyReflection;

  /// 36 Questions: shown when removing the answer failed.
  ///
  /// In en, this message translates to:
  /// **'Your answer could not be removed. Try again.'**
  String get games_thirtySix_removeFailed;

  /// 36 Questions: said in place of an answer not given yet.
  ///
  /// In en, this message translates to:
  /// **'Not answered yet.'**
  String get games_thirtySix_notAnswered;

  /// 36 Questions: said in place of a partner answer that is not revealed yet.
  ///
  /// In en, this message translates to:
  /// **'Shown once you have each answered.'**
  String get games_thirtySix_shownOnceEach;

  /// 36 Questions: tooltip of the bin button on an answer.
  ///
  /// In en, this message translates to:
  /// **'Remove your answer'**
  String get games_thirtySix_removeYourAnswer;

  /// 36 Questions: screen reader label of the bin button.
  ///
  /// In en, this message translates to:
  /// **'Remove your answer to question {number}'**
  String games_thirtySix_removeYourAnswerSemantics(int number);

  /// 36 Questions: title of the dialog before an answer is removed.
  ///
  /// In en, this message translates to:
  /// **'Remove your answer?'**
  String get games_thirtySix_removeTitle;

  /// 36 Questions: body of the remove answer dialog; {removed} is the line the partner sees.
  ///
  /// In en, this message translates to:
  /// **'It is removed from here. {partner} sees \"{removed}\"'**
  String games_thirtySix_removeBody(String partner, String removed);

  /// 36 Questions: confirm button of the remove answer dialog.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get games_thirtySix_remove;

  /// 36 Questions: shown when the chapter has no answers to show.
  ///
  /// In en, this message translates to:
  /// **'No answers yet.'**
  String get games_thirtySix_noAnswersYet;

  /// 36 Questions: heading over an answered question.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String games_thirtySix_questionNumber(int number);

  /// 36 Questions: shown when the journey cannot be found.
  ///
  /// In en, this message translates to:
  /// **'This journey could not be found.'**
  String get games_thirtySix_journeyNotFound;

  /// 36 Questions: line on the journey screen.
  ///
  /// In en, this message translates to:
  /// **'This journey has ended'**
  String get games_thirtySix_journeyEnded;

  /// 36 Questions: line on the journey screen.
  ///
  /// In en, this message translates to:
  /// **'Journey complete'**
  String get games_thirtySix_journeyComplete;

  /// 36 Questions: line on the journey screen.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number} of {total}'**
  String games_thirtySix_journeyChapterOf(int number, int total);

  /// 36 Questions: action at the end of a finished chapter row.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get games_thirtySix_view;

  /// This or That: name of the Connecting mood.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get games_thisOrThat_tone_connecting;

  /// This or That: name of the Romantic mood.
  ///
  /// In en, this message translates to:
  /// **'Romantic'**
  String get games_thisOrThat_tone_romantic;

  /// This or That: name of the Playful mood.
  ///
  /// In en, this message translates to:
  /// **'Playful'**
  String get games_thisOrThat_tone_playful;

  /// This or That: name of the Spicy mood.
  ///
  /// In en, this message translates to:
  /// **'Spicy'**
  String get games_thisOrThat_tone_spicy;

  /// This or That: name of the Intimate mood.
  ///
  /// In en, this message translates to:
  /// **'Intimate'**
  String get games_thisOrThat_tone_intimate;

  /// This or That: line under the Connecting mood.
  ///
  /// In en, this message translates to:
  /// **'Easy questions that bring you closer'**
  String get games_thisOrThat_toneDesc_connecting;

  /// This or That: line under the Romantic mood.
  ///
  /// In en, this message translates to:
  /// **'Soft, affectionate, and a little dreamy'**
  String get games_thisOrThat_toneDesc_romantic;

  /// This or That: line under the Playful mood.
  ///
  /// In en, this message translates to:
  /// **'Silly choices and surprising debates'**
  String get games_thisOrThat_toneDesc_playful;

  /// This or That: line under the Spicy mood.
  ///
  /// In en, this message translates to:
  /// **'Flirty choices with extra heat'**
  String get games_thisOrThat_toneDesc_spicy;

  /// This or That: line under the Intimate mood. Safety: adult questions need consent.
  ///
  /// In en, this message translates to:
  /// **'Deeper adult questions, with consent'**
  String get games_thisOrThat_toneDesc_intimate;

  /// This or That: first rule in the how-to-play sheet.
  ///
  /// In en, this message translates to:
  /// **'Tap THIS or THAT to answer each of the ten questions.'**
  String get games_thisOrThat_howToPlay1;

  /// This or That: second rule in the how-to-play sheet.
  ///
  /// In en, this message translates to:
  /// **'Check your answers, then lock them in.'**
  String get games_thisOrThat_howToPlay2;

  /// This or That: third rule in the how-to-play sheet.
  ///
  /// In en, this message translates to:
  /// **'Your answers stay hidden until you have both locked in.'**
  String get games_thisOrThat_howToPlay3;

  /// This or That: fourth rule in the how-to-play sheet.
  ///
  /// In en, this message translates to:
  /// **'Then every answer turns over, one question at a time.'**
  String get games_thisOrThat_howToPlay4;

  /// This or That: fifth rule in the how-to-play sheet.
  ///
  /// In en, this message translates to:
  /// **'There are no wrong answers.'**
  String get games_thisOrThat_howToPlay5;

  /// This or That: caption on the landing page once the viewer locked in their answers.
  ///
  /// In en, this message translates to:
  /// **'Your answers are locked in'**
  String get games_thisOrThat_captionLockedIn;

  /// This or That: caption on the landing page while the viewer answers.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {total} answered'**
  String games_thisOrThat_captionAnswered(int answered, int total);

  /// This or That: snackbar after a reminder was sent; {name} is the partner name or your partner.
  ///
  /// In en, this message translates to:
  /// **'A gentle nudge was sent to {name}.'**
  String games_thisOrThat_nudgeSent(String name);

  /// This or That: snackbar when a reminder could not be sent.
  ///
  /// In en, this message translates to:
  /// **'The reminder could not be sent yet.'**
  String get games_thisOrThat_nudgeFailed;

  /// This or That: row on the landing page that opens the couple's own questions.
  ///
  /// In en, this message translates to:
  /// **'Your questions'**
  String get games_thisOrThat_yourQuestions;

  /// This or That: row on the landing page and title of the history screen.
  ///
  /// In en, this message translates to:
  /// **'Past games'**
  String get games_thisOrThat_pastGames;

  /// This or That: row on the landing page that opens questions shared by the community.
  ///
  /// In en, this message translates to:
  /// **'From the community'**
  String get games_thisOrThat_fromCommunity;

  /// This or That: screen reader label of the two big words on the landing page.
  ///
  /// In en, this message translates to:
  /// **'THIS or THAT'**
  String get games_thisOrThat_heroSemantics;

  /// This or That: the small word between THIS and THAT on the landing page.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get games_thisOrThat_heroOr;

  /// This or That: the name of the first side. Shown in capitals on the cards.
  ///
  /// In en, this message translates to:
  /// **'This'**
  String get games_thisOrThat_sideThis;

  /// This or That: the name of the second side. Shown in capitals on the cards.
  ///
  /// In en, this message translates to:
  /// **'That'**
  String get games_thisOrThat_sideThat;

  /// This or That: snackbar when a game could not be started.
  ///
  /// In en, this message translates to:
  /// **'The game could not start. Try again.'**
  String get games_thisOrThat_couldNotStart;

  /// This or That: snackbar when there is no active relationship.
  ///
  /// In en, this message translates to:
  /// **'This game unlocks when a relationship is active.'**
  String get games_thisOrThat_needsRelationship;

  /// This or That: title of the dialog before starting an Intimate game.
  ///
  /// In en, this message translates to:
  /// **'Choose Intimate together'**
  String get games_thisOrThat_intimateDialogTitle;

  /// This or That: body of the dialog before starting an Intimate game. Safety: adult content and consent.
  ///
  /// In en, this message translates to:
  /// **'This tone includes adult questions for committed couples. Your partner will also be asked before the game begins.'**
  String get games_thisOrThat_intimateDialogBody;

  /// This or That: button that closes a dialog without acting.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get games_thisOrThat_notNow;

  /// This or That: button that confirms starting an Intimate game.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get games_thisOrThat_continue;

  /// This or That: heading when the viewer is signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep playing'**
  String get games_thisOrThat_signInTitle;

  /// This or That: line under the sign-in heading.
  ///
  /// In en, this message translates to:
  /// **'Your game is waiting safely for you.'**
  String get games_thisOrThat_signInBody;

  /// This or That: heading when the game could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load the game'**
  String get games_thisOrThat_loadFailedTitle;

  /// This or That: line under the load failed heading.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try once more.'**
  String get games_thisOrThat_loadFailedBody;

  /// This or That: button that reads a failed screen again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get games_thisOrThat_tryAgain;

  /// This or That: heading when the game no longer exists.
  ///
  /// In en, this message translates to:
  /// **'This game has ended'**
  String get games_thisOrThat_endedTitle;

  /// This or That: line under the game has ended heading.
  ///
  /// In en, this message translates to:
  /// **'Start a fresh round whenever you are both ready.'**
  String get games_thisOrThat_endedBody;

  /// This or That: button that returns to the games list.
  ///
  /// In en, this message translates to:
  /// **'Back to games'**
  String get games_thisOrThat_backToGames;

  /// This or That: heading when the partner could not be read.
  ///
  /// In en, this message translates to:
  /// **'Could not find your partner'**
  String get games_thisOrThat_partnerNotFoundTitle;

  /// This or That: line under the partner not found heading.
  ///
  /// In en, this message translates to:
  /// **'The game will be ready when your connection returns.'**
  String get games_thisOrThat_partnerNotFoundBody;

  /// This or That: heading when the couple could not be read.
  ///
  /// In en, this message translates to:
  /// **'The game is out of reach'**
  String get games_thisOrThat_outOfReachTitle;

  /// This or That: line under the out of reach heading.
  ///
  /// In en, this message translates to:
  /// **'We could not reconnect both players just yet.'**
  String get games_thisOrThat_outOfReachBody;

  /// This or That: heading when the game was abandoned.
  ///
  /// In en, this message translates to:
  /// **'This round has ended'**
  String get games_thisOrThat_roundEndedTitle;

  /// This or That: line under the round has ended heading.
  ///
  /// In en, this message translates to:
  /// **'No score to settle. Start another whenever the mood is right.'**
  String get games_thisOrThat_roundEndedBody;

  /// This or That: heading when the rounds could not be read.
  ///
  /// In en, this message translates to:
  /// **'Rounds could not sync'**
  String get games_thisOrThat_roundsSyncTitle;

  /// This or That: line under the rounds could not sync heading.
  ///
  /// In en, this message translates to:
  /// **'Your progress is safe. Try loading it again.'**
  String get games_thisOrThat_roundsSyncBody;

  /// This or That: error under the Cancel invitation button.
  ///
  /// In en, this message translates to:
  /// **'The invitation could not be cancelled. Try once more.'**
  String get games_thisOrThat_cancelFailed;

  /// This or That: status pill on the invitation the viewer sent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent'**
  String get games_thisOrThat_invitationSent;

  /// This or That: heading of the invitation the viewer sent; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} has the next move'**
  String games_thisOrThat_partnerHasMove(String name);

  /// This or That: line on the invitation the viewer sent.
  ///
  /// In en, this message translates to:
  /// **'We will bring you back here as soon as they join. You can leave safely in the meantime.'**
  String get games_thisOrThat_inviteSentBody;

  /// This or That: button that cancels the invitation the viewer sent.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get games_thisOrThat_cancelInvitation;

  /// This or That: error under the buttons of the invitation the viewer received.
  ///
  /// In en, this message translates to:
  /// **'That did not go through. Check your connection and try again.'**
  String get games_thisOrThat_notGoneThrough;

  /// This or That: status pill on the invitation the viewer received.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get games_thisOrThat_waitingForYou;

  /// This or That: heading of the invitation the viewer received; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} picked a game for you'**
  String games_thisOrThat_pickedGameForYou(String name);

  /// This or That: line on the invitation the viewer received.
  ///
  /// In en, this message translates to:
  /// **'Your answers stay hidden until both of you pick. Then you get the reveal together.'**
  String get games_thisOrThat_inviteBody;

  /// This or That: chip on the invitation naming the mood; {mood} is the mood name.
  ///
  /// In en, this message translates to:
  /// **'{mood} mood'**
  String games_thisOrThat_moodFact(String mood);

  /// This or That: chip on the invitation: roughly how long a game takes.
  ///
  /// In en, this message translates to:
  /// **'About 5 minutes'**
  String get games_thisOrThat_minutesFact;

  /// This or That: note on the invitation to an Intimate game. Safety: asks the invited partner for consent to adult content.
  ///
  /// In en, this message translates to:
  /// **'This mood includes adult questions. Join only if it feels comfortable; choosing Spicy will simply soften the game.'**
  String get games_thisOrThat_intimateNote;

  /// This or That: button that accepts an invitation to an Intimate game.
  ///
  /// In en, this message translates to:
  /// **'I am in'**
  String get games_thisOrThat_iAmIn;

  /// This or That: button that accepts an invitation.
  ///
  /// In en, this message translates to:
  /// **'Let\'s play'**
  String get games_thisOrThat_letsPlay;

  /// This or That: button that declines an Intimate invitation and plays the Spicy mood instead.
  ///
  /// In en, this message translates to:
  /// **'Play at Spicy instead'**
  String get games_thisOrThat_playAtSpicy;

  /// This or That: button that declines an invitation.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get games_thisOrThat_maybeLater;

  /// This or That: line under the loading mark.
  ///
  /// In en, this message translates to:
  /// **'Setting the cards'**
  String get games_thisOrThat_settingCards;

  /// This or That: title of the recap screen.
  ///
  /// In en, this message translates to:
  /// **'Game recap'**
  String get games_thisOrThat_recapTitle;

  /// This or That: heading when the recap could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Recap unavailable'**
  String get games_thisOrThat_recapUnavailable;

  /// This or That: line under the recap unavailable heading.
  ///
  /// In en, this message translates to:
  /// **'We could not load this game just yet.'**
  String get games_thisOrThat_recapLoadBody;

  /// This or That: heading when the game was removed from the viewer's history.
  ///
  /// In en, this message translates to:
  /// **'Game not found'**
  String get games_thisOrThat_gameNotFound;

  /// This or That: line under the game not found heading.
  ///
  /// In en, this message translates to:
  /// **'This recap may have been removed from your view.'**
  String get games_thisOrThat_gameNotFoundBody;

  /// This or That: line when the recap cannot tell who the two players are.
  ///
  /// In en, this message translates to:
  /// **'We could not identify both players.'**
  String get games_thisOrThat_recapPlayersBody;

  /// This or That: heading when the recap rounds could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Rounds unavailable'**
  String get games_thisOrThat_roundsUnavailable;

  /// This or That: line under the rounds unavailable heading.
  ///
  /// In en, this message translates to:
  /// **'Your game is safe. Try loading the recap again.'**
  String get games_thisOrThat_roundsUnavailableBody;

  /// This or That: recap heading with how many picks matched.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 shared pick} other{{count} shared picks}}'**
  String games_thisOrThat_sharedPicks(int count);

  /// This or That: recap heading when few picks matched.
  ///
  /// In en, this message translates to:
  /// **'A game worth talking about'**
  String get games_thisOrThat_gameWorthTalking;

  /// This or That: recap line with the match percentage.
  ///
  /// In en, this message translates to:
  /// **'{percent}% matched across {count, plural, =1{1 round} other{{count} rounds}}'**
  String games_thisOrThat_matchedAcross(int percent, int count);

  /// This or That: recap line when few picks matched.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round, with plenty to discover in the differences} other{{count} rounds, with plenty to discover in the differences}}'**
  String games_thisOrThat_roundsDifferences(int count);

  /// This or That: line when a recap has no finished rounds.
  ///
  /// In en, this message translates to:
  /// **'No completed rounds to show.'**
  String get games_thisOrThat_noCompletedRounds;

  /// This or That: label of a game by its mood; {tone} is the mood name.
  ///
  /// In en, this message translates to:
  /// **'{tone} game'**
  String games_thisOrThat_toneGame(String tone);

  /// This or That: label of a game that has no mood.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get games_thisOrThat_game;

  /// This or That: heading of a recap round card. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Round {number}'**
  String games_thisOrThat_roundNumber(int number);

  /// This or That: caption over the viewer's card.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get games_thisOrThat_ownerYou;

  /// This or That: caption over the partner's card in a recap.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get games_thisOrThat_ownerPartner;

  /// This or That: shown on a card when the player gave no answer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get games_thisOrThat_noAnswer;

  /// This or That: error on the history screen when the list could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Your past games could not be loaded. Check your connection.'**
  String get games_thisOrThat_historyLoadFailed;

  /// This or That: snackbar when older games could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'More games could not be loaded yet.'**
  String get games_thisOrThat_moreGamesFailed;

  /// This or That: title of the dialog that asks before hiding a game from history.
  ///
  /// In en, this message translates to:
  /// **'Hide this game?'**
  String get games_thisOrThat_hideTitle;

  /// This or That: body of the hide dialog.
  ///
  /// In en, this message translates to:
  /// **'It disappears from your history only. Your partner keeps their copy.'**
  String get games_thisOrThat_hideBody;

  /// This or That: button that closes a dialog without deleting or hiding.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get games_thisOrThat_keepIt;

  /// This or That: button that confirms hiding a game.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get games_thisOrThat_hide;

  /// This or That: snackbar after a game was hidden.
  ///
  /// In en, this message translates to:
  /// **'Game hidden from your view.'**
  String get games_thisOrThat_gameHidden;

  /// This or That: snackbar when hiding a game failed.
  ///
  /// In en, this message translates to:
  /// **'That game could not be hidden yet.'**
  String get games_thisOrThat_hideFailed;

  /// This or That: heading when the history could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'History is out of reach'**
  String get games_thisOrThat_historyOutOfReach;

  /// This or That: heading of the empty history screen.
  ///
  /// In en, this message translates to:
  /// **'Your reveals will live here'**
  String get games_thisOrThat_historyEmptyTitle;

  /// This or That: line under the empty history heading.
  ///
  /// In en, this message translates to:
  /// **'Finish a game together, then return to the picks that started a conversation.'**
  String get games_thisOrThat_historyEmptyBody;

  /// This or That: button on the empty history screen that returns to the game.
  ///
  /// In en, this message translates to:
  /// **'Play This or That'**
  String get games_thisOrThat_playThisOrThat;

  /// This or That: line over the history list.
  ///
  /// In en, this message translates to:
  /// **'Revisit a game without changing anything your partner sees.'**
  String get games_thisOrThat_historyIntro;

  /// This or That: tooltip of the menu button on a history card.
  ///
  /// In en, this message translates to:
  /// **'Game options'**
  String get games_thisOrThat_gameOptions;

  /// This or That: menu item that hides a game from the viewer's history.
  ///
  /// In en, this message translates to:
  /// **'Hide from my view'**
  String get games_thisOrThat_hideFromView;

  /// This or That: history card heading when few picks matched.
  ///
  /// In en, this message translates to:
  /// **'Different perspectives'**
  String get games_thisOrThat_differentPerspectives;

  /// This or That: history card count of rounds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round} other{{count} rounds}}'**
  String games_thisOrThat_roundsCount(int count);

  /// This or That: snackbar when a pick could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Your pick was not saved. Try again.'**
  String get games_thisOrThat_pickNotSaved;

  /// This or That: shown when the question has no text for its first option.
  ///
  /// In en, this message translates to:
  /// **'Option A'**
  String get games_thisOrThat_optionA;

  /// This or That: shown when the question has no text for its second option.
  ///
  /// In en, this message translates to:
  /// **'Option B'**
  String get games_thisOrThat_optionB;

  /// This or That: shown when a round has no question text.
  ///
  /// In en, this message translates to:
  /// **'Question unavailable'**
  String get games_thisOrThat_questionUnavailable;

  /// This or That: error under the lock-in button when some answers were not saved.
  ///
  /// In en, this message translates to:
  /// **'Some answers have not reached us yet. Check your connection and try again.'**
  String get games_thisOrThat_answersNotReached;

  /// This or That: word on the tick after the viewer locked in.
  ///
  /// In en, this message translates to:
  /// **'Locked in'**
  String get games_thisOrThat_lockedIn;

  /// This or That: button that locks in all ten answers.
  ///
  /// In en, this message translates to:
  /// **'Lock in my answers'**
  String get games_thisOrThat_lockInAnswers;

  /// This or That: note under the lock-in button.
  ///
  /// In en, this message translates to:
  /// **'Once they are locked in, your answers cannot be changed.'**
  String get games_thisOrThat_lockInNote;

  /// This or That: heading of the review screen.
  ///
  /// In en, this message translates to:
  /// **'Your ten answers'**
  String get games_thisOrThat_yourTenAnswers;

  /// This or That: line under the review heading.
  ///
  /// In en, this message translates to:
  /// **'Tap a question to change your pick.'**
  String get games_thisOrThat_tapToChange;

  /// This or That: shown on the review screen for a question with no pick.
  ///
  /// In en, this message translates to:
  /// **'No pick yet'**
  String get games_thisOrThat_noPickYet;

  /// This or That: screen reader label of a row on the review screen.
  ///
  /// In en, this message translates to:
  /// **'Question {number}: {question}. Your pick: {pick}.'**
  String games_thisOrThat_reviewRowSemantics(int number, String question, String pick);

  /// This or That: button and title of the screen for writing a question.
  ///
  /// In en, this message translates to:
  /// **'Write a question'**
  String get games_thisOrThat_writeQuestion;

  /// This or That: button that saves the written question.
  ///
  /// In en, this message translates to:
  /// **'Add to my deck'**
  String get games_thisOrThat_addToDeck;

  /// This or That: snackbar when saving a question failed.
  ///
  /// In en, this message translates to:
  /// **'Your question could not be saved. Try again.'**
  String get games_thisOrThat_questionNotSaved;

  /// This or That: title of the emoji picker.
  ///
  /// In en, this message translates to:
  /// **'Give this choice a face'**
  String get games_thisOrThat_giveFace;

  /// This or That: small label at the top of the create screen.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get games_thisOrThat_makeItYours;

  /// This or That: heading of the create screen.
  ///
  /// In en, this message translates to:
  /// **'What should you both choose between?'**
  String get games_thisOrThat_chooseBetween;

  /// This or That: line under the create heading.
  ///
  /// In en, this message translates to:
  /// **'Keep it clear, specific, and fun to reveal together.'**
  String get games_thisOrThat_keepItClear;

  /// This or That: example in the empty first option box.
  ///
  /// In en, this message translates to:
  /// **'Stay home'**
  String get games_thisOrThat_hintThis;

  /// This or That: example in the empty second option box.
  ///
  /// In en, this message translates to:
  /// **'Head outside'**
  String get games_thisOrThat_hintThat;

  /// This or That: heading over the mood choices. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get games_thisOrThat_sectionMood;

  /// This or That: heading over the question box. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get games_thisOrThat_sectionQuestion;

  /// This or That: example in the empty question box.
  ///
  /// In en, this message translates to:
  /// **'Perfect Sunday: stay home or head outside?'**
  String get games_thisOrThat_hintQuestion;

  /// This or That: tooltip of the emoji button.
  ///
  /// In en, this message translates to:
  /// **'Choose an emoji'**
  String get games_thisOrThat_chooseEmoji;

  /// This or That: label of a question only its writer can use.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get games_thisOrThat_onlyMe;

  /// This or That: label of a question the partner can use too.
  ///
  /// In en, this message translates to:
  /// **'Share with my partner'**
  String get games_thisOrThat_shareWithPartner;

  /// This or That: line under the Only me label.
  ///
  /// In en, this message translates to:
  /// **'You can still use it when choosing a card.'**
  String get games_thisOrThat_onlyMeHint;

  /// This or That: line under the Share with my partner label.
  ///
  /// In en, this message translates to:
  /// **'It appears in both of your question decks.'**
  String get games_thisOrThat_sharedHint;

  /// This or That: snackbar when the waiting screen reminder failed.
  ///
  /// In en, this message translates to:
  /// **'The reminder could not be sent yet.'**
  String get games_thisOrThat_reminderFailed;

  /// This or That: heading of the waiting screen; {name} is the partner name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}'**
  String games_thisOrThat_waitingFor(String name);

  /// This or That: line on the waiting screen.
  ///
  /// In en, this message translates to:
  /// **'The reveal opens as soon as they lock theirs in.'**
  String get games_thisOrThat_revealOpens;

  /// This or That: label of the nudge button while it is sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get games_thisOrThat_sending;

  /// This or That: button that sends a reminder; {name} is the partner name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Nudge {name}'**
  String games_thisOrThat_nudge(String name);

  /// This or That: title of the dialog that asks before leaving the waiting screen.
  ///
  /// In en, this message translates to:
  /// **'Leave for now?'**
  String get games_thisOrThat_leaveForNowTitle;

  /// This or That: body of the leave-for-now dialog.
  ///
  /// In en, this message translates to:
  /// **'Your answers are locked in. You can come back when your partner has answered theirs.'**
  String get games_thisOrThat_leaveForNowBody;

  /// This or That: button that stays on the waiting screen.
  ///
  /// In en, this message translates to:
  /// **'Keep waiting'**
  String get games_thisOrThat_keepWaiting;

  /// This or That: button that leaves the waiting screen.
  ///
  /// In en, this message translates to:
  /// **'Leave game'**
  String get games_thisOrThat_leaveGame;

  /// This or That: snackbar when the next round could not be opened.
  ///
  /// In en, this message translates to:
  /// **'The next round is not ready yet. Try again.'**
  String get games_thisOrThat_nextNotReady;

  /// This or That: button after the last reveal.
  ///
  /// In en, this message translates to:
  /// **'See our result'**
  String get games_thisOrThat_seeOurResult;

  /// This or That: button after a reveal.
  ///
  /// In en, this message translates to:
  /// **'Next round'**
  String get games_thisOrThat_nextRound;

  /// This or That: button in the reveal reel that shows the next answer.
  ///
  /// In en, this message translates to:
  /// **'Next answer'**
  String get games_thisOrThat_nextAnswer;

  /// This or That: button that skips the rest of the reveal.
  ///
  /// In en, this message translates to:
  /// **'Skip to our result'**
  String get games_thisOrThat_skipToResult;

  /// This or That: the word You over the viewer's card. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get games_thisOrThat_you;

  /// This or That: line in the reveal reel before any match.
  ///
  /// In en, this message translates to:
  /// **'No matches so far'**
  String get games_thisOrThat_noMatchesSoFar;

  /// This or That: line in the reveal reel with the matches so far.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match so far} other{{count} matches so far}}'**
  String games_thisOrThat_matchesSoFar(int count);

  /// This or That: small label over the reveal.
  ///
  /// In en, this message translates to:
  /// **'The reveal'**
  String get games_thisOrThat_theReveal;

  /// This or That: the big word on the end screen. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get games_thisOrThat_endWord;

  /// This or That: end screen line with how many questions matched.
  ///
  /// In en, this message translates to:
  /// **'You matched on {count} of {total}.'**
  String games_thisOrThat_matchedOn(int count, int total);

  /// This or That: end screen headline when most picks matched.
  ///
  /// In en, this message translates to:
  /// **'Very much in sync'**
  String get games_thisOrThat_endHeadlineSync;

  /// This or That: end screen headline when about half matched.
  ///
  /// In en, this message translates to:
  /// **'More alike than not'**
  String get games_thisOrThat_endHeadlineAlike;

  /// This or That: end screen headline when few matched.
  ///
  /// In en, this message translates to:
  /// **'Full of surprises'**
  String get games_thisOrThat_endHeadlineSurprises;

  /// This or That: end screen line when most picks matched.
  ///
  /// In en, this message translates to:
  /// **'You found the same side {count, plural, =1{1 time} other{{count} times}}. That deserves a rematch.'**
  String games_thisOrThat_endSubSync(int count);

  /// This or That: end screen line when about half matched.
  ///
  /// In en, this message translates to:
  /// **'A little alignment, a little discovery. Exactly the good stuff.'**
  String get games_thisOrThat_endSubAlike;

  /// This or That: end screen line when few matched.
  ///
  /// In en, this message translates to:
  /// **'Different answers are not misses. They are invitations to know each other better.'**
  String get games_thisOrThat_endSubSurprises;

  /// This or That: small label over the most memorable question on the end screen.
  ///
  /// In en, this message translates to:
  /// **'Talk about this one'**
  String get games_thisOrThat_talkAboutThis;

  /// This or That: button that goes back to the previous question.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get games_thisOrThat_previous;

  /// This or That: line under the question cards.
  ///
  /// In en, this message translates to:
  /// **'No wrong answer. Pick the one that feels true first.'**
  String get games_thisOrThat_noWrongAnswer;

  /// This or That: small line under the question cards.
  ///
  /// In en, this message translates to:
  /// **'Your answers stay hidden until you have both locked in.'**
  String get games_thisOrThat_answersHidden;

  /// This or That: banner when the phone is offline while answering.
  ///
  /// In en, this message translates to:
  /// **'Waiting to connect. Your picks are saved on this device.'**
  String get games_thisOrThat_waitingToConnect;

  /// This or That: first step of the tutorial bubble.
  ///
  /// In en, this message translates to:
  /// **'Tap the THIS card or the THAT card to choose.'**
  String get games_thisOrThat_coach1;

  /// This or That: second step of the tutorial bubble; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'Answer all ten, then lock them in. {name} sees nothing until you have both locked in.'**
  String games_thisOrThat_coach2(String name);

  /// This or That: third step of the tutorial bubble.
  ///
  /// In en, this message translates to:
  /// **'When you have both locked in, every answer turns over.'**
  String get games_thisOrThat_coach3;

  /// This or That: title of the screen with the couple's own questions.
  ///
  /// In en, this message translates to:
  /// **'Our question decks'**
  String get games_thisOrThat_decksTitle;

  /// This or That: line at the top of the questions screen.
  ///
  /// In en, this message translates to:
  /// **'Make the game sound more like the two of you.'**
  String get games_thisOrThat_decksIntro;

  /// This or That: tab with the viewer's own questions.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get games_thisOrThat_mine;

  /// This or That: heading of the empty list of the viewer's questions.
  ///
  /// In en, this message translates to:
  /// **'Your deck is waiting'**
  String get games_thisOrThat_deckWaiting;

  /// This or That: line under the empty list heading.
  ///
  /// In en, this message translates to:
  /// **'Write a choice that only the two of you could answer.'**
  String get games_thisOrThat_deckWaitingBody;

  /// This or That: heading of the empty partner list; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} has not shared a question yet'**
  String games_thisOrThat_noSharedYet(String name);

  /// This or That: line under the empty partner list heading.
  ///
  /// In en, this message translates to:
  /// **'Shared questions will appear here when they are ready.'**
  String get games_thisOrThat_noSharedYetBody;

  /// This or That: heading when a list of questions could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'This deck could not load'**
  String get games_thisOrThat_deckLoadFailed;

  /// This or That: line under the deck load failed heading.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get games_thisOrThat_deckLoadFailedBody;

  /// This or That: pill showing the partner locked in; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} is done'**
  String games_thisOrThat_partnerIsDone(String name);

  /// This or That: screen reader hint to tap the reveal opening.
  ///
  /// In en, this message translates to:
  /// **'Show the reveal'**
  String get games_thisOrThat_showReveal;

  /// This or That: heading of the reveal opening.
  ///
  /// In en, this message translates to:
  /// **'You\'re both locked in'**
  String get games_thisOrThat_bothLockedIn;

  /// This or That: line under the reveal opening heading.
  ///
  /// In en, this message translates to:
  /// **'Here comes the reveal'**
  String get games_thisOrThat_hereComesReveal;

  /// This or That: snackbar when a change to a question failed.
  ///
  /// In en, this message translates to:
  /// **'That change did not go through. Try again.'**
  String get games_thisOrThat_changeFailed;

  /// This or That: title of the delete dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete this question?'**
  String get games_thisOrThat_deleteThisTitle;

  /// This or That: body of the delete dialog.
  ///
  /// In en, this message translates to:
  /// **'It will disappear from both question decks. Past game reveals stay unchanged.'**
  String get games_thisOrThat_deleteThisBody;

  /// This or That: button and menu item that deletes a question.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get games_thisOrThat_delete;

  /// This or That: title of the dialog before sharing a question with the community.
  ///
  /// In en, this message translates to:
  /// **'Share anonymously?'**
  String get games_thisOrThat_shareAnonTitle;

  /// This or That: body of the share dialog. Safety: sharing is anonymous.
  ///
  /// In en, this message translates to:
  /// **'Other Attune couples may see this question. Your identity is never attached.'**
  String get games_thisOrThat_shareAnonBody;

  /// This or That: button that confirms sharing a question.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get games_thisOrThat_share;

  /// This or That: title of the report sheet. Safety.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this?'**
  String get games_thisOrThat_reportWhy;

  /// This or That: report reason. Safety.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get games_thisOrThat_reportInappropriate;

  /// This or That: report reason. Safety.
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get games_thisOrThat_reportHate;

  /// This or That: report reason. Safety.
  ///
  /// In en, this message translates to:
  /// **'Too explicit for its tone'**
  String get games_thisOrThat_reportExplicit;

  /// This or That: report reason. Safety.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get games_thisOrThat_reportOther;

  /// This or That: badge on a question the partner can use.
  ///
  /// In en, this message translates to:
  /// **'With partner'**
  String get games_thisOrThat_withPartner;

  /// This or That: badge on a question shared with the community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get games_thisOrThat_community;

  /// This or That: tooltip of the menu button on a question card.
  ///
  /// In en, this message translates to:
  /// **'Question actions'**
  String get games_thisOrThat_questionActions;

  /// This or That: menu item that lets the partner use a private question.
  ///
  /// In en, this message translates to:
  /// **'Share with partner'**
  String get games_thisOrThat_shareWithPartnerItem;

  /// This or That: menu item that makes a shared question private.
  ///
  /// In en, this message translates to:
  /// **'Make private'**
  String get games_thisOrThat_makePrivate;

  /// This or That: menu item that stops sharing a question with the community.
  ///
  /// In en, this message translates to:
  /// **'Remove from community'**
  String get games_thisOrThat_removeFromCommunity;

  /// This or That: menu item that shares a question with the community.
  ///
  /// In en, this message translates to:
  /// **'Share anonymously'**
  String get games_thisOrThat_shareAnonymously;

  /// This or That: menu item and dialog title that reports the partner's question.
  ///
  /// In en, this message translates to:
  /// **'Report question'**
  String get games_thisOrThat_reportQuestion;

  /// This or That: how often a question was played.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Played 1 time} other{Played {count} times}}'**
  String games_thisOrThat_playedTimes(int count);

  /// This or That: title of the delete dialog on the older question card.
  ///
  /// In en, this message translates to:
  /// **'Delete question?'**
  String get games_thisOrThat_deleteQuestionTitle;

  /// This or That: body of the delete dialog on the older question card.
  ///
  /// In en, this message translates to:
  /// **'This question will be removed for both you and your partner.'**
  String get games_thisOrThat_deleteQuestionBody;

  /// This or That: button that closes a dialog without acting.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get games_thisOrThat_cancel;

  /// This or That: menu item on the older question card that toggles sharing.
  ///
  /// In en, this message translates to:
  /// **'Share with partner / Make private'**
  String get games_thisOrThat_shareOrPrivate;

  /// This or That: body of the report dialog on the older question card. Safety.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this question?'**
  String get games_thisOrThat_reportBody;

  /// This or That: report reason button on the older question card. Safety.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate'**
  String get games_thisOrThat_inappropriate;

  /// This or That: report reason button on the older question card. Safety.
  ///
  /// In en, this message translates to:
  /// **'Offensive'**
  String get games_thisOrThat_offensive;

  /// This or That: menu item on the older question card.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get games_thisOrThat_report;

  /// This or That: how often a question was used, on the older question card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Used 1 time} other{Used {count} times}}'**
  String games_thisOrThat_usedTimes(int count);

  /// This or That: heading under a reveal when both picked the same side.
  ///
  /// In en, this message translates to:
  /// **'Same wavelength'**
  String get games_thisOrThat_matchTitleSame;

  /// This or That: heading under a reveal when the picks differed.
  ///
  /// In en, this message translates to:
  /// **'A new thing to know'**
  String get games_thisOrThat_matchTitleDifferent;

  /// This or That: line under a match heading.
  ///
  /// In en, this message translates to:
  /// **'You both reached for the same side.'**
  String get games_thisOrThat_matchLineSame;

  /// This or That: line under a different-picks heading.
  ///
  /// In en, this message translates to:
  /// **'Different picks make the best conversations.'**
  String get games_thisOrThat_matchLineDifferent;

  /// This or That: screen reader label when both picked the same side.
  ///
  /// In en, this message translates to:
  /// **'You matched. You both chose the same answer.'**
  String get games_thisOrThat_matchSemanticsSame;

  /// This or That: screen reader label when the picks differed.
  ///
  /// In en, this message translates to:
  /// **'Different picks. You chose different answers.'**
  String get games_thisOrThat_matchSemanticsDifferent;

  /// This or That: screen reader label of a card; {side} is a or b.
  ///
  /// In en, this message translates to:
  /// **'{side, select, a{This} other{That}}: {answer}'**
  String games_thisOrThat_cardSemantics(String side, String answer);

  /// This or That: screen reader label of the card the viewer locked in; {side} is a or b.
  ///
  /// In en, this message translates to:
  /// **'Your locked pick. {side, select, a{This} other{That}}: {answer}'**
  String games_thisOrThat_cardSemanticsLocked(String side, String answer);

  /// This or That: screen reader label of a card in the reveal; {owner} is whose pick it is.
  ///
  /// In en, this message translates to:
  /// **'{owner}: {answer}'**
  String games_thisOrThat_pickSemantics(String owner, String answer);

  /// This or That: the word on the round seal between the two cards.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get games_thisOrThat_cardOr;

  /// Truth or Dare: name of the Connecting tone.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get games_truthOrDare_tone_connecting;

  /// Truth or Dare: name of the Romantic tone.
  ///
  /// In en, this message translates to:
  /// **'Romantic'**
  String get games_truthOrDare_tone_romantic;

  /// Truth or Dare: name of the Playful tone.
  ///
  /// In en, this message translates to:
  /// **'Playful'**
  String get games_truthOrDare_tone_playful;

  /// Truth or Dare: name of the Spicy tone.
  ///
  /// In en, this message translates to:
  /// **'Spicy'**
  String get games_truthOrDare_tone_spicy;

  /// Truth or Dare: name of the Intimate tone.
  ///
  /// In en, this message translates to:
  /// **'Intimate'**
  String get games_truthOrDare_tone_intimate;

  /// Truth or Dare: line under the Connecting tone.
  ///
  /// In en, this message translates to:
  /// **'Warm questions and gentle dares'**
  String get games_truthOrDare_toneDesc_connecting;

  /// Truth or Dare: line under the Romantic tone.
  ///
  /// In en, this message translates to:
  /// **'Soft, close and affectionate'**
  String get games_truthOrDare_toneDesc_romantic;

  /// Truth or Dare: line under the Playful tone.
  ///
  /// In en, this message translates to:
  /// **'Silly truths and sillier dares'**
  String get games_truthOrDare_toneDesc_playful;

  /// Truth or Dare: line under the Spicy tone.
  ///
  /// In en, this message translates to:
  /// **'Flirty, with extra heat'**
  String get games_truthOrDare_toneDesc_spicy;

  /// Truth or Dare: line under the Intimate tone. Safety: it says each partner is asked before an adult game starts.
  ///
  /// In en, this message translates to:
  /// **'Adult prompts, and each of you is asked first'**
  String get games_truthOrDare_toneDesc_intimate;

  /// Truth or Dare: first rule in the how-to-play sheet.
  ///
  /// In en, this message translates to:
  /// **'Take turns. Whoever accepted the invite goes first.'**
  String get games_truthOrDare_howToPlay1;

  /// Truth or Dare: second rule in the how-to-play sheet.
  ///
  /// In en, this message translates to:
  /// **'On your turn, choose an envelope: Truth or Dare. It opens to your question or your dare.'**
  String get games_truthOrDare_howToPlay2;

  /// Truth or Dare: third rule in the how-to-play sheet; Done is the button label.
  ///
  /// In en, this message translates to:
  /// **'Answer the truth, or do the dare and tap Done. Your partner confirms it before the next round.'**
  String get games_truthOrDare_howToPlay3;

  /// Truth or Dare: fourth rule in the how-to-play sheet.
  ///
  /// In en, this message translates to:
  /// **'Ten rounds. There is no score.'**
  String get games_truthOrDare_howToPlay4;

  /// Truth or Dare: row on the landing page and title of the screen with the couple's own questions.
  ///
  /// In en, this message translates to:
  /// **'Your prompts'**
  String get games_truthOrDare_yourPrompts;

  /// Truth or Dare: row on the landing page and title of the history screen.
  ///
  /// In en, this message translates to:
  /// **'Past games'**
  String get games_truthOrDare_pastGames;

  /// Truth or Dare: row on the landing page that opens questions shared by the community.
  ///
  /// In en, this message translates to:
  /// **'From the community'**
  String get games_truthOrDare_fromCommunity;

  /// Truth or Dare: screen reader label of the two big words on the landing page.
  ///
  /// In en, this message translates to:
  /// **'TRUTH or DARE'**
  String get games_truthOrDare_heroSemantics;

  /// Truth or Dare: the small word between TRUTH and DARE on the landing page.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get games_truthOrDare_heroOr;

  /// Truth or Dare: the Truth kind of round. Shown in capitals on the landing page.
  ///
  /// In en, this message translates to:
  /// **'Truth'**
  String get games_truthOrDare_kindTruth;

  /// Truth or Dare: the Dare kind of round. Shown in capitals on the landing page.
  ///
  /// In en, this message translates to:
  /// **'Dare'**
  String get games_truthOrDare_kindDare;

  /// Truth or Dare: title of the dialog that asks before ending the game for both.
  ///
  /// In en, this message translates to:
  /// **'Leave this game?'**
  String get games_truthOrDare_leaveTitle;

  /// Truth or Dare: body of the leave dialog; {name} is the partner name or your partner.
  ///
  /// In en, this message translates to:
  /// **'The game ends for you and {name}.'**
  String games_truthOrDare_leaveBody(String name);

  /// Truth or Dare: shown when the game cannot be found.
  ///
  /// In en, this message translates to:
  /// **'Session not found.'**
  String get games_truthOrDare_sessionNotFound;

  /// Truth or Dare: heading when the game is no longer active.
  ///
  /// In en, this message translates to:
  /// **'Session expired'**
  String get games_truthOrDare_sessionExpired;

  /// Truth or Dare: line under the session expired heading.
  ///
  /// In en, this message translates to:
  /// **'This session is no longer active. Start a new game whenever you like.'**
  String get games_truthOrDare_sessionExpiredBody;

  /// Truth or Dare: status pill on the invitation the viewer sent.
  ///
  /// In en, this message translates to:
  /// **'Not joined yet'**
  String get games_truthOrDare_notJoinedYet;

  /// Truth or Dare: heading of the invitation the viewer sent; {name} is the partner name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {name}'**
  String games_truthOrDare_invitationSentTo(String name);

  /// Truth or Dare: button that cancels the invitation the viewer sent.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get games_truthOrDare_cancelInvitation;

  /// Truth or Dare: status pill on the invitation the viewer received.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get games_truthOrDare_waitingForYou;

  /// Truth or Dare: heading of the invitation the viewer received; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} invited you to play'**
  String games_truthOrDare_invitedYou(String name);

  /// Truth or Dare: note on the invitation to an Intimate game. Safety: asks the invited partner for consent to adult content.
  ///
  /// In en, this message translates to:
  /// **'This tone contains adult content. Do you want to play at this level?'**
  String get games_truthOrDare_intimateNote;

  /// Truth or Dare: button that accepts an invitation to an Intimate game.
  ///
  /// In en, this message translates to:
  /// **'Yes, I’m in'**
  String get games_truthOrDare_yesImIn;

  /// Truth or Dare: button that accepts an invitation.
  ///
  /// In en, this message translates to:
  /// **'Let’s play!'**
  String get games_truthOrDare_letsPlay;

  /// Truth or Dare: button that declines an Intimate invitation and plays the Spicy tone instead.
  ///
  /// In en, this message translates to:
  /// **'Decline — play at Spicy instead'**
  String get games_truthOrDare_declineSpicy;

  /// Truth or Dare: button that declines an invitation.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get games_truthOrDare_maybeLater;

  /// Truth or Dare: chip on the invitation naming the tone; {tone} is the tone name.
  ///
  /// In en, this message translates to:
  /// **'{tone} tone'**
  String games_truthOrDare_toneFact(String tone);

  /// Truth or Dare: chip on the invitation: roughly how long a game takes.
  ///
  /// In en, this message translates to:
  /// **'~15 minutes'**
  String get games_truthOrDare_minutesFact;

  /// Truth or Dare: chip on the invitation: how many rounds a game has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round} other{{count} rounds}}'**
  String games_truthOrDare_roundsFact(int count);

  /// Truth or Dare: the word You, standing for the viewer in a sentence or a list.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get games_truthOrDare_you;

  /// Truth or Dare: heading once the partner confirmed the dare was done; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} confirmed your dare'**
  String games_truthOrDare_confirmedDare(String name);

  /// Truth or Dare: line under the confirmed dare heading.
  ///
  /// In en, this message translates to:
  /// **'On to the next round.'**
  String get games_truthOrDare_nextRoundNote;

  /// Truth or Dare: screen reader announcement when the partner picks an envelope; {who} is the partner name or Your partner, {kind} is truth or dare.
  ///
  /// In en, this message translates to:
  /// **'{who} chose {kind, select, truth{Truth} other{Dare}}'**
  String games_truthOrDare_announceChose(String who, String kind);

  /// Truth or Dare: title of the dialog that asks before leaving a wait.
  ///
  /// In en, this message translates to:
  /// **'Leave for now?'**
  String get games_truthOrDare_leaveForNowTitle;

  /// Truth or Dare: body of the leave-for-now dialog.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved. The game stays in your chat, and you can pick it up from there.'**
  String get games_truthOrDare_leaveForNowBody;

  /// Truth or Dare: button that leaves the game screen.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get games_truthOrDare_leave;

  /// Truth or Dare: wait line while the partner writes a truth; {name} is the partner name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}\'s answer'**
  String games_truthOrDare_waitingAnswer(String name);

  /// Truth or Dare: question to the watcher once the partner marked the dare done; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} says the dare is done. Did they do it?'**
  String games_truthOrDare_saysDareDone(String name);

  /// Truth or Dare: error when an answer or a confirmation did not go through.
  ///
  /// In en, this message translates to:
  /// **'Your answer could not be sent. Try again.'**
  String get games_truthOrDare_answerNotSent;

  /// Truth or Dare: button that confirms the partner did the dare.
  ///
  /// In en, this message translates to:
  /// **'Yes, they did it'**
  String get games_truthOrDare_yesTheyDidIt;

  /// Truth or Dare: button that says the partner has not done the dare yet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get games_truthOrDare_notYet;

  /// Truth or Dare: wait line while the partner does the dare; {name} is the partner name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to do the dare'**
  String games_truthOrDare_waitingDoDare(String name);

  /// Truth or Dare: line while the partner picks an envelope; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} is choosing…'**
  String games_truthOrDare_isChoosing(String name);

  /// Truth or Dare: line under the envelopes while the partner picks; {name} is the partner name or your partner.
  ///
  /// In en, this message translates to:
  /// **'It\'s {name}\'s turn to choose'**
  String games_truthOrDare_theirTurnToChoose(String name);

  /// Truth or Dare: error when the picked envelope did not open.
  ///
  /// In en, this message translates to:
  /// **'Your envelope could not be opened.'**
  String get games_truthOrDare_envelopeNotOpened;

  /// Truth or Dare: button that sends the written answer.
  ///
  /// In en, this message translates to:
  /// **'Send it'**
  String get games_truthOrDare_sendIt;

  /// Truth or Dare: reassurance under the answer paper; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} sees this once you send it.'**
  String games_truthOrDare_seesOnceSent(String name);

  /// Truth or Dare: wait line after the viewer marked the dare done; {name} is the partner name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to confirm'**
  String games_truthOrDare_waitingConfirm(String name);

  /// Truth or Dare: error when marking the dare done did not go through.
  ///
  /// In en, this message translates to:
  /// **'Done could not be sent. Try again.'**
  String get games_truthOrDare_doneNotSent;

  /// Truth or Dare: button that marks the dare done, and the word on the tick after it was sent.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get games_truthOrDare_done;

  /// Truth or Dare: word on the tick after a truth was sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get games_truthOrDare_sent;

  /// Truth or Dare: line when the partner has not confirmed the dare yet; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} hasn\'t confirmed it yet'**
  String games_truthOrDare_notConfirmedYet(String name);

  /// Truth or Dare: line before the viewer taps Done; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} confirms it once you tap Done.'**
  String games_truthOrDare_confirmsOnDone(String name);

  /// Truth or Dare: line over the two envelopes on the viewer's turn.
  ///
  /// In en, this message translates to:
  /// **'Choose an envelope'**
  String get games_truthOrDare_chooseEnvelope;

  /// Truth or Dare: hint on the empty answer paper.
  ///
  /// In en, this message translates to:
  /// **'Say it how you would say it out loud...'**
  String get games_truthOrDare_answerHint;

  /// Truth or Dare: button after the last round.
  ///
  /// In en, this message translates to:
  /// **'See how it went'**
  String get games_truthOrDare_seeHowItWent;

  /// Truth or Dare: button after a round.
  ///
  /// In en, this message translates to:
  /// **'Next round'**
  String get games_truthOrDare_nextRound;

  /// Truth or Dare: result line when the dare was done; {name} is You, the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} did it.'**
  String games_truthOrDare_didIt(String name);

  /// Truth or Dare: result line when the viewer chose not to answer.
  ///
  /// In en, this message translates to:
  /// **'You kept this one to yourself.'**
  String get games_truthOrDare_keptYours;

  /// Truth or Dare: result line when the partner chose not to answer; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} kept this one to themselves.'**
  String games_truthOrDare_keptTheirs(String name);

  /// Truth or Dare: wait line while the partner reads the answer; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} is reading it.'**
  String games_truthOrDare_isReading(String name);

  /// Truth or Dare: headline of the end screen.
  ///
  /// In en, this message translates to:
  /// **'That was the game'**
  String get games_truthOrDare_endHeadline;

  /// Truth or Dare: the big word on the end screen. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get games_truthOrDare_endWord;

  /// Truth or Dare: end screen line with how many truths and dares one player had; {who} is You or the partner name.
  ///
  /// In en, this message translates to:
  /// **'{who}: {truths}, {dares}.'**
  String games_truthOrDare_tally(String who, String truths, String dares);

  /// Truth or Dare: number of truths a player had.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 truth} other{{count} truths}}'**
  String games_truthOrDare_truthsCount(int count);

  /// Truth or Dare: number of dares a player had.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dare} other{{count} dares}}'**
  String games_truthOrDare_daresCount(int count);

  /// Truth or Dare: line under the most memorable round when it was a dare; {name} is You or the partner name.
  ///
  /// In en, this message translates to:
  /// **'{name} did the dare'**
  String games_truthOrDare_dareDoneBy(String name);

  /// Truth or Dare: small label over the most memorable round on the end screen.
  ///
  /// In en, this message translates to:
  /// **'the one that stayed with us'**
  String get games_truthOrDare_stayedWithUs;

  /// Truth or Dare: error on the history and question screens when a list could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Go back and try again.'**
  String get games_truthOrDare_wentWrongGoBack;

  /// Truth or Dare: heading of the empty history screen.
  ///
  /// In en, this message translates to:
  /// **'No game history yet'**
  String get games_truthOrDare_noHistory;

  /// Truth or Dare: line under the empty history heading.
  ///
  /// In en, this message translates to:
  /// **'Play a game of Truth or Dare to see your history here.'**
  String get games_truthOrDare_noHistoryBody;

  /// Truth or Dare: history chip with the number of truths.
  ///
  /// In en, this message translates to:
  /// **'Truths: {count}'**
  String games_truthOrDare_truthsChip(int count);

  /// Truth or Dare: history chip with the number of dares.
  ///
  /// In en, this message translates to:
  /// **'Dares: {count}'**
  String games_truthOrDare_daresChip(int count);

  /// Truth or Dare: history chip with the number of rounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds: {count}'**
  String games_truthOrDare_roundsChip(int count);

  /// Truth or Dare: snackbar after the viewer saved a question.
  ///
  /// In en, this message translates to:
  /// **'Question saved!'**
  String get games_truthOrDare_questionSaved;

  /// Truth or Dare: snackbar when saving a question failed.
  ///
  /// In en, this message translates to:
  /// **'Your question could not be saved. Try again.'**
  String get games_truthOrDare_questionNotSaved;

  /// Truth or Dare: button and title of the screen for writing a question.
  ///
  /// In en, this message translates to:
  /// **'Write a question'**
  String get games_truthOrDare_writeQuestion;

  /// Truth or Dare: button that saves the written question.
  ///
  /// In en, this message translates to:
  /// **'Save question'**
  String get games_truthOrDare_saveQuestion;

  /// Truth or Dare: heading over the Truth and Dare choice when writing a question.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get games_truthOrDare_sectionType;

  /// Truth or Dare: choice for a truth question, with its emoji.
  ///
  /// In en, this message translates to:
  /// **'🗣 Truth'**
  String get games_truthOrDare_typeTruth;

  /// Truth or Dare: choice for a dare, with its emoji.
  ///
  /// In en, this message translates to:
  /// **'🎯 Dare'**
  String get games_truthOrDare_typeDare;

  /// Truth or Dare: label of the text box when writing a truth.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get games_truthOrDare_questionLabel;

  /// Truth or Dare: label of the text box when writing a dare.
  ///
  /// In en, this message translates to:
  /// **'Dare instruction'**
  String get games_truthOrDare_dareInstruction;

  /// Truth or Dare: example shown in the empty text box when writing a truth.
  ///
  /// In en, this message translates to:
  /// **'e.g., What is something you have never told anyone?'**
  String get games_truthOrDare_hintTruth;

  /// Truth or Dare: example shown in the empty text box when writing a dare.
  ///
  /// In en, this message translates to:
  /// **'e.g., Send a voice note saying three things you love about your partner'**
  String get games_truthOrDare_hintDare;

  /// Truth or Dare: heading over the tone choices when writing a question.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get games_truthOrDare_sectionTone;

  /// Truth or Dare: label of a question only its writer can use, on the create screen and the question card.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get games_truthOrDare_private;

  /// Truth or Dare: label of a question the partner can use too.
  ///
  /// In en, this message translates to:
  /// **'Shared with your partner'**
  String get games_truthOrDare_sharedWithPartner;

  /// Truth or Dare: line under the Private label.
  ///
  /// In en, this message translates to:
  /// **'Only you can see and use this question'**
  String get games_truthOrDare_privateHint;

  /// Truth or Dare: line under the Shared with your partner label.
  ///
  /// In en, this message translates to:
  /// **'Your partner can see and use this question'**
  String get games_truthOrDare_sharedHint;

  /// Truth or Dare: tab with the viewer's own questions.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get games_truthOrDare_mine;

  /// Truth or Dare: heading of the empty list of the viewer's questions.
  ///
  /// In en, this message translates to:
  /// **'No custom questions yet'**
  String get games_truthOrDare_noCustom;

  /// Truth or Dare: line under the empty list heading.
  ///
  /// In en, this message translates to:
  /// **'Create your own Truth or Dare questions for you and your partner.'**
  String get games_truthOrDare_noCustomBody;

  /// Truth or Dare: heading of the empty list of the partner's questions.
  ///
  /// In en, this message translates to:
  /// **'No shared questions yet'**
  String get games_truthOrDare_noShared;

  /// Truth or Dare: line under the empty partner list heading; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} has not shared a question yet.'**
  String games_truthOrDare_noSharedBody(String name);

  /// Truth or Dare: snackbar after the viewer reported the partner's question. Safety: a report was received.
  ///
  /// In en, this message translates to:
  /// **'Thank you for reporting. We will review it.'**
  String get games_truthOrDare_reportThanks;

  /// Truth or Dare: snackbar when a change to a question failed.
  ///
  /// In en, this message translates to:
  /// **'That change did not go through. Try again.'**
  String get games_truthOrDare_changeFailed;

  /// Truth or Dare: title of the delete dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete question?'**
  String get games_truthOrDare_deleteTitle;

  /// Truth or Dare: body of the delete dialog.
  ///
  /// In en, this message translates to:
  /// **'This question will be removed for you and your partner.'**
  String get games_truthOrDare_deleteBody;

  /// Truth or Dare: button that closes a dialog without acting.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get games_truthOrDare_cancel;

  /// Truth or Dare: button and menu item that deletes a question.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get games_truthOrDare_delete;

  /// Truth or Dare: title of the report dialog.
  ///
  /// In en, this message translates to:
  /// **'Report question'**
  String get games_truthOrDare_reportTitle;

  /// Truth or Dare: body of the report dialog. Safety.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this question?'**
  String get games_truthOrDare_reportBody;

  /// Truth or Dare: report reason button. Safety.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate'**
  String get games_truthOrDare_inappropriate;

  /// Truth or Dare: report reason button. Safety.
  ///
  /// In en, this message translates to:
  /// **'Offensive'**
  String get games_truthOrDare_offensive;

  /// Truth or Dare: tooltip of the menu button on a question card.
  ///
  /// In en, this message translates to:
  /// **'Question actions'**
  String get games_truthOrDare_questionActions;

  /// Truth or Dare: menu item that lets the partner use a private question.
  ///
  /// In en, this message translates to:
  /// **'Share with your partner'**
  String get games_truthOrDare_shareWithPartner;

  /// Truth or Dare: menu item that makes a shared question private.
  ///
  /// In en, this message translates to:
  /// **'Make private'**
  String get games_truthOrDare_makePrivate;

  /// Truth or Dare: menu item that reports the partner's question.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get games_truthOrDare_report;

  /// Truth or Dare: how often a question has been used.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Used 1 time} other{Used {count} times}}'**
  String games_truthOrDare_usedTimes(int count);

  /// Truth or Dare: small line on a paper holding a question the partner wrote; {author} is the partner name or your partner.
  ///
  /// In en, this message translates to:
  /// **'Written by {author}'**
  String games_truthOrDare_writtenBy(String author);

  /// Truth or Dare: small label over the answer lines on the paper.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get games_truthOrDare_yourAnswer;

  /// Truth or Dare: screen reader label of the character counter under the answer.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} characters'**
  String games_truthOrDare_characterCount(int count, int max);

  /// Truth or Dare: screen reader hint of the Truth envelope.
  ///
  /// In en, this message translates to:
  /// **'Opens a truth question'**
  String get games_truthOrDare_opensTruth;

  /// Truth or Dare: screen reader hint of the Dare envelope.
  ///
  /// In en, this message translates to:
  /// **'Opens a dare'**
  String get games_truthOrDare_opensDare;

  /// Truth or Dare: snackbar when a game could not be started.
  ///
  /// In en, this message translates to:
  /// **'Could not start Truth or Dare right now.'**
  String get games_truthOrDare_couldNotStart;

  /// Truth or Dare: snackbar when there is no active relationship.
  ///
  /// In en, this message translates to:
  /// **'Games unlock only for an active relationship.'**
  String get games_truthOrDare_needsRelationship;

  /// Truth or Dare: title of the dialog before starting an Intimate game.
  ///
  /// In en, this message translates to:
  /// **'Intimate tone'**
  String get games_truthOrDare_intimateDialogTitle;

  /// Truth or Dare: body of the dialog before starting an Intimate game. Safety: adult content and consent.
  ///
  /// In en, this message translates to:
  /// **'This tone contains adult content intended for committed couples. Your partner will need to confirm before the game starts.'**
  String get games_truthOrDare_intimateDialogBody;

  /// Truth or Dare: button that confirms starting an Intimate game.
  ///
  /// In en, this message translates to:
  /// **'Yes, set Intimate'**
  String get games_truthOrDare_yesSetIntimate;

  /// Paint Ball: title of the battle screen; {round} is the round number.
  ///
  /// In en, this message translates to:
  /// **'Paint Ball - Round {round}'**
  String games_paintBall_battleTitle(int round);

  /// Paint Ball: note on the battle screen once the game is over.
  ///
  /// In en, this message translates to:
  /// **'This session has ended.'**
  String get games_paintBall_sessionEnded;

  /// Paint Ball: the word shown over the field when a player loses the last life. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Knockout'**
  String get games_paintBall_knockout;

  /// Paint Ball: title of the how-to-play dialog on the battle screen.
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get games_paintBall_howToTitle;

  /// Paint Ball: the rules shown in the how-to-play dialog, in three short paragraphs.
  ///
  /// In en, this message translates to:
  /// **'Choose one shield to hide behind, then choose where you think your partner hid. Both choices are sent together.\n\nA correct read removes one life. After each shot, you learn where your partner really was. The first move is a free opening because nobody has hidden yet.\n\nAt zero lives, one optional Truth or Dare prompt closes the game.'**
  String get games_paintBall_howToBody;

  /// Paint Ball: button that tries a failed action again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get games_paintBall_retry;

  /// Paint Ball: screen reader label of the error banner; {message} is the error sentence.
  ///
  /// In en, this message translates to:
  /// **'{message}. Retry available.'**
  String games_paintBall_retryAvailable(String message);

  /// Paint Ball: tooltip of the button that closes the error banner.
  ///
  /// In en, this message translates to:
  /// **'Dismiss error'**
  String get games_paintBall_dismissError;

  /// Paint Ball: hint under the field before a target is chosen.
  ///
  /// In en, this message translates to:
  /// **'Tap a target.'**
  String get games_paintBall_tapTarget;

  /// Paint Ball: hint under the field once a target is chosen; tapping your own figure fires.
  ///
  /// In en, this message translates to:
  /// **'Tap yourself to fire.'**
  String get games_paintBall_tapYourself;

  /// Paint Ball: error when the player tries to move out of turn.
  ///
  /// In en, this message translates to:
  /// **'It\'s not your turn.'**
  String get games_paintBall_errorNotYourTurn;

  /// Paint Ball: error when the player tries to move after the game is over.
  ///
  /// In en, this message translates to:
  /// **'This game has already ended.'**
  String get games_paintBall_errorGameEnded;

  /// Paint Ball: error when a turn could not be sent.
  ///
  /// In en, this message translates to:
  /// **'Could not send that turn. Please try again.'**
  String get games_paintBall_errorCouldNotSend;

  /// Paint Ball: error when the player tries to settle a Truth or Dare prompt that does not exist.
  ///
  /// In en, this message translates to:
  /// **'No pending penalty to resolve.'**
  String get games_paintBall_errorNoPenalty;

  /// Paint Ball: general error when no more specific message is available.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get games_paintBall_errorGeneric;

  /// Paint Ball: screen reader label of the lives bar; {theirs} is the partner name or Your partner, {turn} is the sentence about whose turn it is.
  ///
  /// In en, this message translates to:
  /// **'{theirs} has {opponentLives, plural, =1{1 lives} other{{opponentLives} lives}}. You have {myLives, plural, =1{1 lives} other{{myLives} lives}}. {turn}'**
  String games_paintBall_livesSemantics(String theirs, int opponentLives, int myLives, String turn);

  /// Paint Ball: part of the lives bar screen reader label when it is the viewer's turn.
  ///
  /// In en, this message translates to:
  /// **'It is your turn.'**
  String get games_paintBall_turnYours;

  /// Paint Ball: part of the lives bar screen reader label when it is the partner's turn; {name} is the partner name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'It is {name}\'s turn.'**
  String games_paintBall_turnTheirs(String name);

  /// Paint Ball: label over the opponent's lives when the partner name is not known. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Them'**
  String get games_paintBall_them;

  /// Paint Ball: label over the viewer's lives. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get games_paintBall_you;

  /// Paint Ball: centre label when it is the partner's turn and the name is not known. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Their move'**
  String get games_paintBall_theirMove;

  /// Paint Ball: caption of the viewer's row on the field. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Your cover'**
  String get games_paintBall_yourCover;

  /// Paint Ball: caption of the opponent's row when the name is not known. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Their cover'**
  String get games_paintBall_theirCover;

  /// Paint Ball: caption over the opponent's row when they stayed in the same spot for several rounds; {count} is how many times. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'SAME SPOT x{count}'**
  String games_paintBall_sameSpot(int count);

  /// Paint Ball: screen reader label of one of the three targets in the opponent's row.
  ///
  /// In en, this message translates to:
  /// **'{position, select, left{Left target} middle{Middle target} right{Right target} other{Unknown target}}'**
  String games_paintBall_targetLabel(String position);

  /// Paint Ball: screen reader label of one of the three covers in the viewer's row.
  ///
  /// In en, this message translates to:
  /// **'{position, select, left{Left cover} middle{Middle cover} right{Right cover} other{Unknown cover}}'**
  String games_paintBall_coverLabel(String position);

  /// Paint Ball: screen reader label of the knockout mark when the viewer lost.
  ///
  /// In en, this message translates to:
  /// **'You have no lives remaining'**
  String get games_paintBall_noLivesYou;

  /// Paint Ball: screen reader label of the knockout mark when the partner lost.
  ///
  /// In en, this message translates to:
  /// **'Your partner has no lives remaining'**
  String get games_paintBall_noLivesPartner;

  /// Paint Ball: knockout mark for the player who lost. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Knocked out'**
  String get games_paintBall_knockedOut;

  /// Paint Ball: knockout mark for the player who won. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Final hit'**
  String get games_paintBall_finalHit;

  /// Paint Ball: the Truth kind of closing prompt.
  ///
  /// In en, this message translates to:
  /// **'Truth'**
  String get games_paintBall_penaltyTruth;

  /// Paint Ball: the Dare kind of closing prompt.
  ///
  /// In en, this message translates to:
  /// **'Dare'**
  String get games_paintBall_penaltyDare;

  /// Paint Ball: heading of the closing prompt screen.
  ///
  /// In en, this message translates to:
  /// **'One last moment'**
  String get games_paintBall_oneLastMoment;

  /// Paint Ball: line under the heading of the closing prompt screen.
  ///
  /// In en, this message translates to:
  /// **'Complete it if it feels fun, or skip it freely.'**
  String get games_paintBall_completeOrSkip;

  /// Paint Ball: shown in place of the closing prompt when it could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'This prompt could not be loaded. You can skip and finish the game.'**
  String get games_paintBall_promptMissing;

  /// Paint Ball: button that marks the closing prompt as done.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get games_paintBall_complete;

  /// Paint Ball: button that skips the closing prompt.
  ///
  /// In en, this message translates to:
  /// **'Skip this one'**
  String get games_paintBall_skipThisOne;

  /// Paint Ball: reassurance under the closing prompt buttons.
  ///
  /// In en, this message translates to:
  /// **'Skipping changes nothing between you and is never recorded as something owed.'**
  String get games_paintBall_skipNote;

  /// Paint Ball: heading for the winner while the partner settles the closing prompt.
  ///
  /// In en, this message translates to:
  /// **'You read them right.'**
  String get games_paintBall_youReadRight;

  /// Paint Ball: explains to the winner what the partner is doing; {kind} is dare or truth.
  ///
  /// In en, this message translates to:
  /// **'Your partner has a {kind, select, dare{dare} other{truth}} prompt they can complete or skip. Both choices are completely fine.'**
  String games_paintBall_partnerHasPrompt(String kind);

  /// Paint Ball: waiting line for the winner while the partner settles the prompt.
  ///
  /// In en, this message translates to:
  /// **'Waiting for them to wrap up'**
  String get games_paintBall_waitingWrapUp;

  /// Paint Ball: heading of the end recap.
  ///
  /// In en, this message translates to:
  /// **'Nice read.'**
  String get games_paintBall_niceRead;

  /// Paint Ball: end recap line when the viewer won.
  ///
  /// In en, this message translates to:
  /// **'You landed the final hit.'**
  String get games_paintBall_finalHitYou;

  /// Paint Ball: end recap line when the partner won.
  ///
  /// In en, this message translates to:
  /// **'Your partner landed the final hit.'**
  String get games_paintBall_finalHitPartner;

  /// Paint Ball: recap row label for the viewer's hit count.
  ///
  /// In en, this message translates to:
  /// **'Your hits'**
  String get games_paintBall_yourHits;

  /// Paint Ball: recap row label for the partner's hit count; {name} is the partner name.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s hits'**
  String games_paintBall_partnerHits(String name);

  /// Paint Ball: recap value when the closing prompt was skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get games_paintBall_skipped;

  /// Paint Ball: recap value when the closing prompt was completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get games_paintBall_completed;

  /// Paint Ball: button on the end recap that opens the games list.
  ///
  /// In en, this message translates to:
  /// **'Try another game'**
  String get games_paintBall_tryAnotherGame;

  /// Paint Ball: privacy note under the end recap.
  ///
  /// In en, this message translates to:
  /// **'This recap belongs only to this game. Attune does not keep a running score.'**
  String get games_paintBall_recapNote;

  /// Paint Ball: error on the history screen when the list could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load Paint Ball history.'**
  String get games_paintBall_historyLoadFailed;

  /// Paint Ball: title of the dialog that asks before hiding a game from history.
  ///
  /// In en, this message translates to:
  /// **'Hide this game?'**
  String get games_paintBall_hideTitle;

  /// Paint Ball: body of the hide-from-history dialog.
  ///
  /// In en, this message translates to:
  /// **'It will disappear only from your history. Your partner keeps their copy.'**
  String get games_paintBall_hideBody;

  /// Paint Ball: button that closes the hide dialog without hiding.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get games_paintBall_cancel;

  /// Paint Ball: button that confirms hiding a game from history.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get games_paintBall_hide;

  /// Paint Ball: snackbar when hiding a game failed.
  ///
  /// In en, this message translates to:
  /// **'Could not hide that game. Try again.'**
  String get games_paintBall_hideFailed;

  /// Paint Ball: title of the history screen and tooltip of the history button.
  ///
  /// In en, this message translates to:
  /// **'Paint Ball history'**
  String get games_paintBall_historyTitle;

  /// Paint Ball: heading of the empty history screen.
  ///
  /// In en, this message translates to:
  /// **'No finished games yet'**
  String get games_paintBall_noFinished;

  /// Paint Ball: line under the heading of the empty history screen.
  ///
  /// In en, this message translates to:
  /// **'Completed matches will appear here, one game at a time.'**
  String get games_paintBall_noFinishedBody;

  /// Paint Ball: button at the end of the history list that loads older games.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get games_paintBall_loadMore;

  /// Paint Ball: history row title when the viewer won.
  ///
  /// In en, this message translates to:
  /// **'You landed the final hit'**
  String get games_paintBall_historyWon;

  /// Paint Ball: history row title when the partner won.
  ///
  /// In en, this message translates to:
  /// **'Your partner won'**
  String get games_paintBall_historyLost;

  /// Paint Ball: second line of a history row: the tone, the closing prompt and what happened to it, and the date; {kind} is dare or truth, {outcome} is skipped or completed.
  ///
  /// In en, this message translates to:
  /// **'{tone, select, connecting{Connecting} romantic{Romantic} other{Playful}} - {kind, select, dare{Dare} other{Truth}} {outcome, select, skipped{skipped} other{completed}} - {date}'**
  String games_paintBall_historyLine(String tone, String kind, String outcome, String date);

  /// Paint Ball: tooltip of the menu button on a history row.
  ///
  /// In en, this message translates to:
  /// **'Game options'**
  String get games_paintBall_gameOptions;

  /// Paint Ball: menu item that hides a game from the viewer's history.
  ///
  /// In en, this message translates to:
  /// **'Hide from my history'**
  String get games_paintBall_hideFromHistory;

  /// Paint Ball: line under the title on the lobby screen.
  ///
  /// In en, this message translates to:
  /// **'A quick read on the person you know best'**
  String get games_paintBall_lobbyTagline;

  /// Paint Ball: heading of the rules card on the lobby screen.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get games_paintBall_howItWorks;

  /// Paint Ball: short rules on the lobby screen.
  ///
  /// In en, this message translates to:
  /// **'Choose where to hide and where you think your partner hid. A correct read removes one life; every reveal gives you a clue for the next turn.'**
  String get games_paintBall_howItWorksBody;

  /// Paint Ball: caption under the number 3 on the lobby rules card.
  ///
  /// In en, this message translates to:
  /// **'Lives'**
  String get games_paintBall_featureLives;

  /// Paint Ball: caption under the number 2 on the lobby rules card.
  ///
  /// In en, this message translates to:
  /// **'Choices'**
  String get games_paintBall_featureChoices;

  /// Paint Ball: caption under the number 1 on the lobby rules card.
  ///
  /// In en, this message translates to:
  /// **'Prompt'**
  String get games_paintBall_featurePrompt;

  /// Paint Ball: heading above the tone chips.
  ///
  /// In en, this message translates to:
  /// **'Choose your tone'**
  String get games_paintBall_chooseTone;

  /// Paint Ball: tone chip.
  ///
  /// In en, this message translates to:
  /// **'Playful'**
  String get games_paintBall_tonePlayful;

  /// Paint Ball: tone chip.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get games_paintBall_toneConnecting;

  /// Paint Ball: tone chip.
  ///
  /// In en, this message translates to:
  /// **'Romantic'**
  String get games_paintBall_toneRomantic;

  /// Paint Ball: switch label on the lobby screen.
  ///
  /// In en, this message translates to:
  /// **'Include shared partner prompts'**
  String get games_paintBall_includePartnerPrompts;

  /// Paint Ball: hint under the shared partner prompts switch.
  ///
  /// In en, this message translates to:
  /// **'If none fit this tone, Attune uses its own prompt instead.'**
  String get games_paintBall_includePartnerPromptsHint;

  /// Paint Ball: status card when the partner invited the viewer; {tone} is playful, connecting or romantic.
  ///
  /// In en, this message translates to:
  /// **'Your partner invited you to play at the {tone, select, connecting{connecting} romantic{romantic} other{playful}} tone.'**
  String games_paintBall_invitedAtTone(String tone);

  /// Paint Ball: status card after the viewer sent an invitation.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent. Your partner can answer whenever they are ready.'**
  String get games_paintBall_invitationSent;

  /// Paint Ball: status card when the closing prompt is waiting.
  ///
  /// In en, this message translates to:
  /// **'Penalty is ready.'**
  String get games_paintBall_penaltyReady;

  /// Paint Ball: status card while the game is under way.
  ///
  /// In en, this message translates to:
  /// **'Game in progress.'**
  String get games_paintBall_gameInProgress;

  /// Paint Ball: status card once the game is over.
  ///
  /// In en, this message translates to:
  /// **'Session complete.'**
  String get games_paintBall_sessionComplete;

  /// Paint Ball: button that cancels the invitation the viewer sent.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get games_paintBall_cancelInvitation;

  /// Paint Ball: button that starts a new game.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get games_paintBall_startGame;

  /// Paint Ball: button that returns to a game in progress.
  ///
  /// In en, this message translates to:
  /// **'Resume game'**
  String get games_paintBall_resumeGame;

  /// Constellation prototype: the screen's title, the game's name.
  ///
  /// In en, this message translates to:
  /// **'Constellation'**
  String get games_constellation_title;

  /// Constellation prototype: app bar button that starts the picture again.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get games_constellation_restart;

  /// Constellation prototype: heading when the two players finish the picture.
  ///
  /// In en, this message translates to:
  /// **'You made this together.'**
  String get games_constellation_madeTogether;

  /// Constellation prototype: whose turn it is; {player} is the player's letter, A or B, on this pass-and-play screen.
  ///
  /// In en, this message translates to:
  /// **'{player}\'s turn'**
  String games_constellation_turn(String player);

  /// Constellation prototype: how many moves have been played out of the picture's total, shown beside whose turn it is.
  ///
  /// In en, this message translates to:
  /// **'{played} of {total}'**
  String games_constellation_progress(int played, int total);

  /// Constellation prototype: button on the finished picture that starts a new one.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get games_constellation_again;

  /// Constellation prototype: hint under the sky telling the player how to move.
  ///
  /// In en, this message translates to:
  /// **'Tap a glowing star.'**
  String get games_constellation_tapStar;

  /// Dots and Boxes prototype: the screen's title, the game's name.
  ///
  /// In en, this message translates to:
  /// **'Dots and Boxes'**
  String get games_dotsAndBoxes_title;

  /// Dots and Boxes prototype: app bar button that clears the board.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get games_dotsAndBoxes_newGame;

  /// Dots and Boxes prototype: the final score, winner first; {first} and {second} are the players' letters, A or B, and the scores are boxes taken.
  ///
  /// In en, this message translates to:
  /// **'{first} took {firstScore}, {second} took {secondScore}.'**
  String games_dotsAndBoxes_result(String first, int firstScore, String second, int secondScore);

  /// Dots and Boxes prototype: hint under the board before a line is chosen.
  ///
  /// In en, this message translates to:
  /// **'Tap a gap to choose a line.'**
  String get games_dotsAndBoxes_hintChoose;

  /// Dots and Boxes prototype: hint after a line is chosen; tapping the same gap again draws it.
  ///
  /// In en, this message translates to:
  /// **'Tap it again to draw it.'**
  String get games_dotsAndBoxes_hintConfirm;

  /// Dots and Boxes prototype: under a player's score, how many games they have won on this device.
  ///
  /// In en, this message translates to:
  /// **'{count} won'**
  String games_dotsAndBoxes_gamesWon(int count);

  /// Love Map: shown when the open prompts could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not open your Love Map. Please try again.'**
  String get games_loveMap_openError;

  /// Love Map: shown when every open prompt has been answered.
  ///
  /// In en, this message translates to:
  /// **'Nothing new right now. More prompts arrive each week.'**
  String get games_loveMap_nothingNew;

  /// Love Map: above the question when the viewer is the one being asked about, so they answer about themselves.
  ///
  /// In en, this message translates to:
  /// **'Answer honestly about yourself — your partner is trying to read you.'**
  String get games_loveMap_subjectPrompt;

  /// Love Map: hint in the answer field when the viewer answers about themselves.
  ///
  /// In en, this message translates to:
  /// **'What\'s actually true for you right now?'**
  String get games_loveMap_hintSubject;

  /// Love Map: hint in the answer field when the viewer guesses their partner's answer.
  ///
  /// In en, this message translates to:
  /// **'What do you think they would say?'**
  String get games_loveMap_hintGuess;

  /// Love Map: button that sends the answer.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get games_loveMap_submit;

  /// Love Map reveal: label over the viewer's own answer.
  ///
  /// In en, this message translates to:
  /// **'You said'**
  String get games_loveMap_youSaid;

  /// Love Map reveal: label over the partner's answer; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} said'**
  String games_loveMap_partnerSaid(String name);

  /// Love Map reveal: label over the viewer's own answer to the same prompt six months ago.
  ///
  /// In en, this message translates to:
  /// **'Six months ago you said'**
  String get games_loveMap_sixMonthsAgo;

  /// Love Map card in the games hub: how many prompts are new.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String games_loveMap_newCount(int count);

  /// Love Map card in the games hub: how much of the map the couple has filled in, never a score.
  ///
  /// In en, this message translates to:
  /// **'You know {answered} of {total} answers'**
  String games_loveMap_coverage(int answered, int total);

  /// Mirror: above the question when the viewer is the one being asked about, so they answer about themselves.
  ///
  /// In en, this message translates to:
  /// **'Answer honestly about yourself — your partner is trying to read you.'**
  String get games_mirror_subjectPrompt;

  /// Mirror: hint in the answer field when the viewer answers about themselves.
  ///
  /// In en, this message translates to:
  /// **'What\'s actually true for you right now?'**
  String get games_mirror_hintSubject;

  /// Mirror: hint in the answer field when the viewer guesses what their partner would say.
  ///
  /// In en, this message translates to:
  /// **'What do you think they would say?'**
  String get games_mirror_hintGuess;

  /// Mirror: button that sends the answer.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get games_mirror_submit;

  /// Mirror judge step: label over the viewer's own answer.
  ///
  /// In en, this message translates to:
  /// **'You said'**
  String get games_mirror_youSaid;

  /// Mirror judge step: label over the partner's guess; {name} is the partner's name or Your partner.
  ///
  /// In en, this message translates to:
  /// **'{name} guessed'**
  String games_mirror_partnerGuessed(String name);

  /// Mirror judge step: the question the viewer answers about their partner's guess.
  ///
  /// In en, this message translates to:
  /// **'Did they read you right?'**
  String get games_mirror_readRight;

  /// Mirror judge step: button saying the partner's guess was not right.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get games_mirror_notQuite;

  /// Mirror judge step: button saying the partner's guess was right.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get games_mirror_yes;

  /// Scenario: small label over the situation card; the screen shows it in capitals.
  ///
  /// In en, this message translates to:
  /// **'the situation'**
  String get games_scenario_situationLabel;

  /// Scenario: shown when a situation arrives with no answers to choose from.
  ///
  /// In en, this message translates to:
  /// **'This question is unavailable right now.'**
  String get games_scenario_unavailable;

  /// Scenario: small label over the answers; the screen shows it in capitals.
  ///
  /// In en, this message translates to:
  /// **'what would you do?'**
  String get games_scenario_whatWouldYouDo;

  /// Sliding Scale: button that sends the chosen number.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get games_slidingScale_submit;

  /// Mirror, Scenario and Sliding Scale: shown when the game could not be started or a round could not be read.
  ///
  /// In en, this message translates to:
  /// **'Could not start this game. Please try again.'**
  String get games_session_startError;

  /// Mirror, Scenario and Sliding Scale: title of the dialog that confirms leaving.
  ///
  /// In en, this message translates to:
  /// **'Leave this game?'**
  String get games_session_leaveTitle;

  /// Mirror, Scenario and Sliding Scale: body of the dialog that confirms leaving.
  ///
  /// In en, this message translates to:
  /// **'Your answers so far are discarded, and you can start the game again whenever you like.'**
  String get games_session_leaveBody;

  /// Mirror, Scenario and Sliding Scale: button in the leave dialog that ends the game.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get games_session_leave;

  /// Mirror, Scenario and Sliding Scale: tooltip of the close button in the app bar.
  ///
  /// In en, this message translates to:
  /// **'Leave this game'**
  String get games_session_leaveTooltip;

  /// Mirror, Scenario and Sliding Scale: heading when the viewer's invitation is still waiting on their partner.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent.'**
  String get games_session_invitationSent;

  /// Mirror, Scenario and Sliding Scale: under Invitation sent, saying what happens next.
  ///
  /// In en, this message translates to:
  /// **'The game starts when they open it. There is no rush and no clock.'**
  String get games_session_invitationNoRush;

  /// Mirror, Scenario and Sliding Scale: button that takes the invitation back.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get games_session_cancelInvitation;

  /// Mirror, Scenario and Sliding Scale reveal: small label when both answers match; the screen shows it in capitals.
  ///
  /// In en, this message translates to:
  /// **'you both said the same thing'**
  String get games_session_sameAnswer;

  /// Mirror, Scenario and Sliding Scale reveal: label over the viewer's answer; the screen shows it in capitals.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get games_session_you;

  /// Mirror, Scenario and Sliding Scale: stands in for the partner's name while it loads or when it is unset, over their answer and in the judge step.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get games_session_partner;

  /// Mirror, Scenario and Sliding Scale end screen: small label at the top; the screen shows it in capitals.
  ///
  /// In en, this message translates to:
  /// **'that is the end'**
  String get games_session_theEnd;

  /// Mirror end screen: under the viewer's own score, which is shown as a large number just above; {total} is how many rounds they guessed.
  ///
  /// In en, this message translates to:
  /// **'of {total} times you read them right'**
  String games_session_scoreOf(int total);

  /// Scenario and Sliding Scale end screen: the closing line, with no score.
  ///
  /// In en, this message translates to:
  /// **'You both showed up for that one.'**
  String get games_session_showedUp;

  /// Mirror, Scenario and Sliding Scale end screen: button that closes the game.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get games_session_done;

  /// Mirror, Scenario and Sliding Scale: shown when the app does not know the question's game.
  ///
  /// In en, this message translates to:
  /// **'This game is not available yet.'**
  String get games_session_notAvailable;

  /// Mirror, Scenario and Sliding Scale: under Waiting for your partner, after the viewer has answered.
  ///
  /// In en, this message translates to:
  /// **'Your answer is saved. You can carry on in the chat — we will let you know when they answer.'**
  String get games_session_answerSaved;

  /// Mirror, Scenario and Sliding Scale reveal: shown in place of an answer that is empty.
  ///
  /// In en, this message translates to:
  /// **'No answer recorded.'**
  String get games_session_noAnswer;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en', 'es', 'fr', 'it', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'it': return AppLocalizationsIt();
    case 'pt': return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
