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

  /// Error shown when the couple's planning is closed (relationship ended or archived).
  ///
  /// In en, this message translates to:
  /// **'Planning is closed for this relationship.'**
  String get planning_errClosed;

  /// Error shown when the planning session is no longer signed in.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to keep planning.'**
  String get planning_errSignInAgain;

  /// Error shown when the plan or item you opened no longer exists.
  ///
  /// In en, this message translates to:
  /// **'That was removed by your partner.'**
  String get planning_errRemovedByPartner;

  /// Error shown when saving a plan that your partner saved first.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed this.'**
  String get planning_errPartnerChangedThis;

  /// Error when a plan page has the most blocks allowed.
  ///
  /// In en, this message translates to:
  /// **'This page is full. Remove a block to add another.'**
  String get planning_errLimitBlocksPerEntry;

  /// Error when a list block has the most items allowed.
  ///
  /// In en, this message translates to:
  /// **'This list is full. Start a new list to add more.'**
  String get planning_errLimitItemsPerBlock;

  /// Error when the most categories are in use.
  ///
  /// In en, this message translates to:
  /// **'You have the most categories allowed. Hide or delete one first.'**
  String get planning_errLimitCategories;

  /// Error when a text block is over its length limit.
  ///
  /// In en, this message translates to:
  /// **'That text is too long. Split it into two blocks.'**
  String get planning_errLimitTextTooLong;

  /// Error when 20 plans are already pinned in a category.
  ///
  /// In en, this message translates to:
  /// **'You can pin up to 20 plans here. Unpin one to pin this.'**
  String get planning_errLimitPinned;

  /// Error when a table block has 500 rows.
  ///
  /// In en, this message translates to:
  /// **'This table is full (500 rows). Start a new table to add more.'**
  String get planning_errLimitTableRows;

  /// Error when a saving goal has 5,000 entries.
  ///
  /// In en, this message translates to:
  /// **'This goal is full (5,000 entries). Start a new one to keep going.'**
  String get planning_errLimitContributions;

  /// Error when a habit already has a mark for that day.
  ///
  /// In en, this message translates to:
  /// **'Already counted for that day.'**
  String get planning_errHabitDayTaken;

  /// Error when a name or idea is already on the pick list.
  ///
  /// In en, this message translates to:
  /// **'That\'s already on the list.'**
  String get planning_errPickDuplicate;

  /// Error when a take-out would take an amount goal below zero. Deducted is the name of a goal line type.
  ///
  /// In en, this message translates to:
  /// **'That would take this goal below zero. Take back a \"Deducted\" line first.'**
  String get planning_errGoalBelowZero;

  /// Error when a photo block already holds 10 photos.
  ///
  /// In en, this message translates to:
  /// **'A photo block holds 10 photos. Add another photo block.'**
  String get planning_errLimitPhotos;

  /// Error for any other limit reached.
  ///
  /// In en, this message translates to:
  /// **'That is over the limit. Make it shorter and try again.'**
  String get planning_errLimitGeneric;

  /// Error when a title is missing or too long.
  ///
  /// In en, this message translates to:
  /// **'Give it a title (up to 120 characters).'**
  String get planning_errInvalidTitle;

  /// Error when a name is missing or too long.
  ///
  /// In en, this message translates to:
  /// **'Give it a name (up to 40 characters).'**
  String get planning_errInvalidName;

  /// Error when text is missing or too long.
  ///
  /// In en, this message translates to:
  /// **'Write something (up to 500 characters).'**
  String get planning_errInvalidText;

  /// Error when text formatting is not accepted.
  ///
  /// In en, this message translates to:
  /// **'Some formatting is not supported. Remove it and save again.'**
  String get planning_errInvalidAttribute;

  /// Error when a web address is not valid.
  ///
  /// In en, this message translates to:
  /// **'Enter a web address starting with http:// or https://.'**
  String get planning_errInvalidUrl;

  /// Error when an expense is missing its description or amount.
  ///
  /// In en, this message translates to:
  /// **'Enter what it was for and an amount like 12.50.'**
  String get planning_errInvalidAmount;

  /// Error when a split share is more than the expense amount.
  ///
  /// In en, this message translates to:
  /// **'Their share can\'t be more than the amount.'**
  String get planning_errInvalidSplitShare;

  /// Error when a split percentage is out of range.
  ///
  /// In en, this message translates to:
  /// **'Enter a percentage from 0 to 100'**
  String get planning_errInvalidSplitPct;

  /// Error when a bill is set to repeat other than monthly.
  ///
  /// In en, this message translates to:
  /// **'A bill can repeat every month only.'**
  String get planning_errInvalidRepeat;

  /// Error when a label is missing or too long.
  ///
  /// In en, this message translates to:
  /// **'Give it a name (up to 120 characters).'**
  String get planning_errInvalidLabel;

  /// Error when no currency is chosen.
  ///
  /// In en, this message translates to:
  /// **'Pick a currency.'**
  String get planning_errInvalidCurrency;

  /// Error when a table column has no name or too long a name.
  ///
  /// In en, this message translates to:
  /// **'Give every column a name (up to 40 characters).'**
  String get planning_errInvalidColumns;

  /// Error when a photo path is rejected.
  ///
  /// In en, this message translates to:
  /// **'That photo couldn\'t be added. Try another one.'**
  String get planning_errInvalidPhoto;

  /// Error for any other rejected input.
  ///
  /// In en, this message translates to:
  /// **'That could not be saved. Check it and try again.'**
  String get planning_errInvalidGeneric;

  /// Error when the network or server cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'Could not reach Attune. Check your connection and try again.'**
  String get planning_errNetworkError;

  /// Error text when an action needs Plus, the paid plan (the paywall normally opens instead).
  ///
  /// In en, this message translates to:
  /// **'This is part of Plus.'**
  String get planning_errPlusRequired;

  /// Tooltip on the search button in the couples journal app bar.
  ///
  /// In en, this message translates to:
  /// **'Search plans'**
  String get planning_homeSearchTooltip;

  /// Tooltip on the info button in the couples journal app bar that opens the documentation.
  ///
  /// In en, this message translates to:
  /// **'About the couples journal'**
  String get planning_homeAboutTooltip;

  /// Label of the Planning tab on the couples journal home screen.
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get planning_homeTabPlanning;

  /// Label of the Calendar tab on the couples journal home screen.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get planning_homeTabCalendar;

  /// Accessibility label of the skeleton shown while the journal categories load.
  ///
  /// In en, this message translates to:
  /// **'Loading categories'**
  String get planning_homeLoadingCategories;

  /// Row that expands the list of hidden planning categories; count is how many are hidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden ({count})'**
  String planning_homeHiddenCount(int count);

  /// Row at the end of the categories list and the title of the new category sheet.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get planning_homeNewCategory;

  /// Title of the info box on the journal home explaining that the journal is shared by the couple.
  ///
  /// In en, this message translates to:
  /// **'Shared by both of you'**
  String get planning_homeSharedTitle;

  /// Body of the shared journal info box on the journal home.
  ///
  /// In en, this message translates to:
  /// **'Everything here is shared: either of you can add, edit or delete any plan, and you both see every change. For thoughts just for you, use your Reflection Journal — only you can see it.'**
  String get planning_homeSharedBody;

  /// Title of the info box on the journal home about finishing or archiving a plan.
  ///
  /// In en, this message translates to:
  /// **'Done with a plan?'**
  String get planning_homeDoneTitle;

  /// Body of the info box about finishing or archiving a plan; Put away gently and Reopen are menu actions.
  ///
  /// In en, this message translates to:
  /// **'Mark it done, or choose \"Put away gently\" in its menu to archive it quietly — no one is notified, its reminders stop, and Reopen brings it back.'**
  String get planning_homeDoneBody;

  /// Heading above the list of gallery ideas in the new category sheet when none are suggested, and while they load.
  ///
  /// In en, this message translates to:
  /// **'Start from an idea'**
  String get planning_homeStartFromIdea;

  /// Heading above the suggested gallery ideas in the new category sheet.
  ///
  /// In en, this message translates to:
  /// **'Suggested for you'**
  String get planning_homeSuggestedForYou;

  /// Heading above the remaining gallery ideas in the new category sheet.
  ///
  /// In en, this message translates to:
  /// **'More ideas'**
  String get planning_homeMoreIdeas;

  /// Row in the new category sheet that starts an empty category.
  ///
  /// In en, this message translates to:
  /// **'Blank category'**
  String get planning_homeBlankCategory;

  /// Subtitle of the Blank category row.
  ///
  /// In en, this message translates to:
  /// **'Name it and build its template yourself'**
  String get planning_homeBlankCategoryHint;

  /// Accessibility label of the skeleton shown while gallery ideas load.
  ///
  /// In en, this message translates to:
  /// **'Loading ideas'**
  String get planning_homeLoadingIdeas;

  /// Calm error line in the new category sheet when the gallery ideas fail to load.
  ///
  /// In en, this message translates to:
  /// **'Ideas couldn\'t load. You can still start a blank category.'**
  String get planning_homeIdeasError;

  /// Text shown briefly while swiping towards the Map tab, before the map opens.
  ///
  /// In en, this message translates to:
  /// **'Opening the map…'**
  String get planning_homeOpeningMap;

  /// New plan sheet: help text at the top of the date range picker for trip dates.
  ///
  /// In en, this message translates to:
  /// **'Your dates'**
  String get planning_newPlanDatesHelp;

  /// New plan sheet: header of the trip destination step.
  ///
  /// In en, this message translates to:
  /// **'Where are you going?'**
  String get planning_newPlanWhereTitle;

  /// New plan sheet: header of the event date step when no event type is chosen.
  ///
  /// In en, this message translates to:
  /// **'When\'s the day?'**
  String get planning_newPlanWhenTitle;

  /// New plan sheet: header button on the last step, makes the plan.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get planning_newPlanCreate;

  /// New plan sheet: header button that goes to the next step.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get planning_newPlanNext;

  /// New plan sheet: label of the plan title field.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get planning_newPlanTitleLabel;

  /// New plan sheet: error under the title field when Next is tapped with no title.
  ///
  /// In en, this message translates to:
  /// **'Give it a title'**
  String get planning_newPlanTitleError;

  /// New plan sheet: segmented choice to start the plan from a template.
  ///
  /// In en, this message translates to:
  /// **'Use template'**
  String get planning_newPlanUseTemplate;

  /// New plan sheet: screen reader label of the Plus mark on the locked "Use template" choice; Plus is the paid plan.
  ///
  /// In en, this message translates to:
  /// **'Use template, Plus feature'**
  String get planning_newPlanUseTemplatePlus;

  /// New plan sheet: segmented choice to start a plan with no template.
  ///
  /// In en, this message translates to:
  /// **'Start blank'**
  String get planning_newPlanStartBlank;

  /// New plan sheet: shown under the title once a date idea is picked; {idea} is the idea's title in lower case.
  ///
  /// In en, this message translates to:
  /// **'We\'ll add what {idea} is about and things to try to the plan.'**
  String planning_newPlanIdeaPicked(String idea);

  /// New plan sheet: button that closes the sheet and opens the date idea library.
  ///
  /// In en, this message translates to:
  /// **'Need an idea? Browse ideas'**
  String get planning_newPlanBrowseIdeas;

  /// New plan sheet: trip dates choice for when the dates are known.
  ///
  /// In en, this message translates to:
  /// **'I know them'**
  String get planning_newPlanDatesKnown;

  /// New plan sheet: subtitle of the trip dates choice before dates are picked.
  ///
  /// In en, this message translates to:
  /// **'Pick the dates'**
  String get planning_newPlanPickDates;

  /// New plan sheet: trip dates choice for when the dates are not known yet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get planning_newPlanDatesLater;

  /// New plan sheet: subtitle of the Not yet dates choice.
  ///
  /// In en, this message translates to:
  /// **'Choose them together in the plan'**
  String get planning_newPlanDatesLaterSubtitle;

  /// New plan sheet: subtitle of a single-date choice before a date is picked.
  ///
  /// In en, this message translates to:
  /// **'Pick the date'**
  String get planning_newPlanPickDate;

  /// Label of the budget amount field, on the New plan sheet (budget question) and on the Set budget sheet of a Budget block.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get planning_newPlanBudget;

  /// New plan sheet: header of the goal step for a money goal.
  ///
  /// In en, this message translates to:
  /// **'How much are you saving toward?'**
  String get planning_newPlanDetailMoney;

  /// New plan sheet: header of the goal step for a counting goal.
  ///
  /// In en, this message translates to:
  /// **'What number are you aiming for?'**
  String get planning_newPlanDetailCount;

  /// New plan sheet: header of the goal step for a checklist goal.
  ///
  /// In en, this message translates to:
  /// **'When do you want it done?'**
  String get planning_newPlanDetailChecklist;

  /// New plan sheet: header of the goal step for a habit goal.
  ///
  /// In en, this message translates to:
  /// **'How many times a week?'**
  String get planning_newPlanDetailHabit;

  /// New plan sheet: label of the money goal's target amount field.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get planning_newPlanTarget;

  /// New plan sheet: label of the counting goal's target number field.
  ///
  /// In en, this message translates to:
  /// **'Target number'**
  String get planning_newPlanTargetNumber;

  /// New plan sheet: label of the money goal's amount saved so far.
  ///
  /// In en, this message translates to:
  /// **'Saved so far'**
  String get planning_newPlanSavedSoFar;

  /// New plan sheet: label of the counting goal's number done so far.
  ///
  /// In en, this message translates to:
  /// **'Done so far'**
  String get planning_newPlanDoneSoFar;

  /// New plan sheet: title of the trip destination choice.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get planning_newPlanDestination;

  /// New plan sheet: subtitle of the destination choice before a place is picked.
  ///
  /// In en, this message translates to:
  /// **'Search for a place'**
  String get planning_newPlanSearchPlace;

  /// New plan sheet: title of the event day choice.
  ///
  /// In en, this message translates to:
  /// **'The day'**
  String get planning_newPlanTheDay;

  /// New plan sheet: hint under the event day choice.
  ///
  /// In en, this message translates to:
  /// **'Not sure yet? Create it now and add the day later.'**
  String get planning_newPlanWhenLater;

  /// New plan sheet: title of the goal's target date row.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get planning_newPlanTargetDate;

  /// New plan sheet: error shown when Next is tapped on a question step with nothing chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose one, or tap Skip'**
  String get planning_newPlanChooseOne;

  /// New plan sheet: button under a question that makes the plan from the template as it is.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get planning_newPlanSkip;

  /// New plan sheet: a date range of different days, {start} and {end} are short dates.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String planning_newPlanRange(String start, String end);

  /// New plan sheet: screen reader label of the check mark on the chosen option.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get planning_newPlanSelected;

  /// New plan sheet: a wheel row for how many times a week a habit happens.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Once a week} other{{count} times a week}}'**
  String planning_newPlanTimesAWeek(int count);

  /// Countdown: label when the counted date is today (chip and big headline).
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get planning_countdownToday;

  /// Countdown: label when the counted date is tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get planning_countdownTomorrow;

  /// Countdown: short label when the counted date was yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get planning_countdownYesterday;

  /// Countdown: short label for how many days until the date.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day} other{{count} days}}'**
  String planning_countdownDaysAway(int count);

  /// Countdown: how many days ago the date was.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day ago} other{{count} days ago}}'**
  String planning_countdownDaysAgo(int count);

  /// Countdown chip: days left until the date.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day to go} other{{count} days to go}}'**
  String planning_countdownDaysToGo(int count);

  /// Countdown: header of the sheet where the person picks which date the countdown counts to.
  ///
  /// In en, this message translates to:
  /// **'Count to'**
  String get planning_countdownChooseTitle;

  /// Countdown: name used for a plan date that has no title.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get planning_countdownDateFallback;

  /// Countdown: option to count to one date.
  ///
  /// In en, this message translates to:
  /// **'A single date'**
  String get planning_countdownSingleDate;

  /// Countdown: option to count to a date range (start and end).
  ///
  /// In en, this message translates to:
  /// **'A start and an end date'**
  String get planning_countdownDateRange;

  /// Countdown: option to clear the plan's date.
  ///
  /// In en, this message translates to:
  /// **'Remove the date'**
  String get planning_countdownRemoveDate;

  /// Countdown snackbar: the partner saved a change at the same time, so their version is shown.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed the countdown. Showing theirs.'**
  String get planning_countdownPartnerChangedCountdown;

  /// Countdown snackbar: the partner changed the date at the same time, so their version is shown.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed this date. Showing theirs.'**
  String get planning_countdownPartnerChangedDate;

  /// Countdown: title shown when the block has no title.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get planning_countdownDefaultTitle;

  /// Countdown panel screen-reader label: title, chip, date line, and days gone.
  ///
  /// In en, this message translates to:
  /// **'Countdown, {title}. {chip}, {line}. {days}'**
  String planning_countdownSemantics(String title, String chip, String line, String days);

  /// Countdown screen-reader text: how many of the counted days have gone.
  ///
  /// In en, this message translates to:
  /// **'{gone} of {total, plural, one{{total} day} other{{total} days}} gone.'**
  String planning_countdownDaysGone(int gone, int total);

  /// Countdown screen-reader text while the couple is together on the trip or visit.
  ///
  /// In en, this message translates to:
  /// **'{day} of {total, plural, one{{total} day} other{{total} days}} together.'**
  String planning_countdownDaysTogether(int day, int total);

  /// Countdown chip/headline while the visit or trip is happening.
  ///
  /// In en, this message translates to:
  /// **'Together now'**
  String get planning_countdownTogetherNow;

  /// Countdown: which day of the visit it is.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {total}'**
  String planning_countdownDayOf(int day, int total);

  /// Countdown screen-reader text when the counted date has passed.
  ///
  /// In en, this message translates to:
  /// **'All its days have gone.'**
  String get planning_countdownAllDaysGone;

  /// Countdown chip when no date is set.
  ///
  /// In en, this message translates to:
  /// **'No date yet'**
  String get planning_countdownNoDateYet;

  /// Countdown: button/heading to choose the date to count to.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get planning_countdownPickDate;

  /// Countdown panel screen-reader label when there is no date.
  ///
  /// In en, this message translates to:
  /// **'Countdown, {title}. No date yet. Pick a date.'**
  String planning_countdownNoDateSemantics(String title);

  /// Countdown row naming the plan date it counts to.
  ///
  /// In en, this message translates to:
  /// **'Counts to: {title}'**
  String planning_countdownCountsTo(String title);

  /// Countdown with no date while the plan has a date poll.
  ///
  /// In en, this message translates to:
  /// **'Lock a date in the poll and the countdown starts.'**
  String get planning_countdownAddDateHintPoll;

  /// Countdown with no date.
  ///
  /// In en, this message translates to:
  /// **'Add a date to this plan and the countdown starts.'**
  String get planning_countdownAddDateHint;

  /// Countdown big number caption: the unit under the number (day or days).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{day} other{days}}'**
  String planning_countdownDayUnit(int count);

  /// Countdown big number caption under the days: days still to go.
  ///
  /// In en, this message translates to:
  /// **'to go'**
  String get planning_countdownToGoCaption;

  /// Countdown big number caption under the days: days that have passed.
  ///
  /// In en, this message translates to:
  /// **'ago'**
  String get planning_countdownAgoCaption;

  /// Countdown screen-reader label: headline then the quiet line.
  ///
  /// In en, this message translates to:
  /// **'Countdown. {headline}. {line}'**
  String planning_countdownSaid(String headline, String line);

  /// Countdown: name used for a date poll that has no title, inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'the poll'**
  String get planning_countdownThePoll;

  /// Countdown headline: the date option both partners chose.
  ///
  /// In en, this message translates to:
  /// **'{range} works for {couple}'**
  String planning_countdownReadyWorks(String range, String couple);

  /// Countdown: line under the date both partners chose.
  ///
  /// In en, this message translates to:
  /// **'Lock it in and the countdown starts.'**
  String get planning_countdownLockStarts;

  /// Countdown headline while the date poll is open.
  ///
  /// In en, this message translates to:
  /// **'Pick your dates'**
  String get planning_countdownPickYourDates;

  /// Countdown: the date poll has no options yet.
  ///
  /// In en, this message translates to:
  /// **'Suggest a few dates in {poll} and the countdown starts.'**
  String planning_countdownSuggestDates(String poll);

  /// Countdown: the date poll has options to vote on.
  ///
  /// In en, this message translates to:
  /// **'Mark the dates that work for you in {poll}.'**
  String planning_countdownMarkDates(String poll);

  /// Countdown button that scrolls to the date poll.
  ///
  /// In en, this message translates to:
  /// **'Go to {poll}'**
  String planning_countdownGoTo(String poll);

  /// Countdown screen-reader label while together.
  ///
  /// In en, this message translates to:
  /// **'Countdown. Together now. Day {day} of {total}'**
  String planning_countdownTogetherSemantics(int day, int total);

  /// Countdown button that locks the date option both partners chose.
  ///
  /// In en, this message translates to:
  /// **'Lock it in'**
  String get planning_countdownLockIt;

  /// Date idea library: the name of the "Beach day" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Beach day'**
  String get planning_dateIdea_beach_day_title;

  /// Date idea library: a sentence or two saying what the "Beach day" date idea is.
  ///
  /// In en, this message translates to:
  /// **'A whole day by the water with nowhere else to be. Salt air and sand slow you both down.'**
  String get planning_dateIdea_beach_day_about;

  /// Date idea library: thing to do number 1 on the "Beach day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pack a picnic and a speaker'**
  String get planning_dateIdea_beach_day_activity1;

  /// Date idea library: thing to do number 2 on the "Beach day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Build a sandcastle and judge each other\'s'**
  String get planning_dateIdea_beach_day_activity2;

  /// Date idea library: thing to do number 3 on the "Beach day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Swim, then nap under an umbrella'**
  String get planning_dateIdea_beach_day_activity3;

  /// Date idea library: thing to do number 4 on the "Beach day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stay for the sunset'**
  String get planning_dateIdea_beach_day_activity4;

  /// Date idea library: the name of the "Hiking" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Hiking'**
  String get planning_dateIdea_hiking_title;

  /// Date idea library: a sentence or two saying what the "Hiking" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Pick a trail and walk it side by side. Time on your feet gives you room to talk properly.'**
  String get planning_dateIdea_hiking_about;

  /// Date idea library: thing to do number 1 on the "Hiking" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a trail that suits you both'**
  String get planning_dateIdea_hiking_activity1;

  /// Date idea library: thing to do number 2 on the "Hiking" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring water and snacks to share'**
  String get planning_dateIdea_hiking_activity2;

  /// Date idea library: thing to do number 3 on the "Hiking" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stop at the best view for photos'**
  String get planning_dateIdea_hiking_activity3;

  /// Date idea library: thing to do number 4 on the "Hiking" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Swap stories on the way back'**
  String get planning_dateIdea_hiking_activity4;

  /// Date idea library: the name of the "Zoo" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Zoo'**
  String get planning_dateIdea_zoo_title;

  /// Date idea library: a sentence or two saying what the "Zoo" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Wander past the animals like kids again. It is easy to laugh together when a monkey steals the show.'**
  String get planning_dateIdea_zoo_about;

  /// Date idea library: thing to do number 1 on the "Zoo" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick your favourite animal each'**
  String get planning_dateIdea_zoo_activity1;

  /// Date idea library: thing to do number 2 on the "Zoo" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Guess what each animal is thinking'**
  String get planning_dateIdea_zoo_activity2;

  /// Date idea library: thing to do number 3 on the "Zoo" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share a snack by the pond'**
  String get planning_dateIdea_zoo_activity3;

  /// Date idea library: thing to do number 4 on the "Zoo" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take a silly photo at the gift shop'**
  String get planning_dateIdea_zoo_activity4;

  /// Date idea library: the name of the "Picnic in the park" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Picnic in the park'**
  String get planning_dateIdea_picnic_in_the_park_title;

  /// Date idea library: a sentence or two saying what the "Picnic in the park" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Spread a cloth under a tree and eat slowly. Simple food outside feels like a small holiday.'**
  String get planning_dateIdea_picnic_in_the_park_about;

  /// Date idea library: thing to do number 1 on the "Picnic in the park" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pack food you both love'**
  String get planning_dateIdea_picnic_in_the_park_activity1;

  /// Date idea library: thing to do number 2 on the "Picnic in the park" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring a blanket and a ball'**
  String get planning_dateIdea_picnic_in_the_park_activity2;

  /// Date idea library: thing to do number 3 on the "Picnic in the park" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Put your phones away for an hour'**
  String get planning_dateIdea_picnic_in_the_park_activity3;

  /// Date idea library: thing to do number 4 on the "Picnic in the park" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Lie back and name shapes in the clouds'**
  String get planning_dateIdea_picnic_in_the_park_activity4;

  /// Date idea library: the name of the "Sunset walk" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Sunset walk'**
  String get planning_dateIdea_sunset_walk_title;

  /// Date idea library: a sentence or two saying what the "Sunset walk" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Walk as the day cools and the sky changes colour. It is a gentle way to end the day together.'**
  String get planning_dateIdea_sunset_walk_about;

  /// Date idea library: thing to do number 1 on the "Sunset walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a route with a good view'**
  String get planning_dateIdea_sunset_walk_activity1;

  /// Date idea library: thing to do number 2 on the "Sunset walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Hold hands and walk slowly'**
  String get planning_dateIdea_sunset_walk_activity2;

  /// Date idea library: thing to do number 3 on the "Sunset walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Tell each other the best part of your day'**
  String get planning_dateIdea_sunset_walk_activity3;

  /// Date idea library: thing to do number 4 on the "Sunset walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take one photo of the sky'**
  String get planning_dateIdea_sunset_walk_activity4;

  /// Date idea library: the name of the "Stargazing" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Stargazing'**
  String get planning_dateIdea_stargazing_title;

  /// Date idea library: a sentence or two saying what the "Stargazing" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Find a dark spot and look up together. Feeling small under the sky makes your talk go deeper.'**
  String get planning_dateIdea_stargazing_about;

  /// Date idea library: thing to do number 1 on the "Stargazing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring a mat and a light blanket'**
  String get planning_dateIdea_stargazing_activity1;

  /// Date idea library: thing to do number 2 on the "Stargazing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find the brightest star and name it'**
  String get planning_dateIdea_stargazing_activity2;

  /// Date idea library: thing to do number 3 on the "Stargazing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share a wish each'**
  String get planning_dateIdea_stargazing_activity3;

  /// Date idea library: thing to do number 4 on the "Stargazing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stay till you spot a shooting star'**
  String get planning_dateIdea_stargazing_activity4;

  /// Date idea library: the name of the "Fishing" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Fishing'**
  String get planning_dateIdea_fishing_title;

  /// Date idea library: a sentence or two saying what the "Fishing" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Sit by the water with a line in and no hurry. Quiet waiting is good for easy conversation.'**
  String get planning_dateIdea_fishing_about;

  /// Date idea library: thing to do number 1 on the "Fishing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a calm spot by a river or lake'**
  String get planning_dateIdea_fishing_activity1;

  /// Date idea library: thing to do number 2 on the "Fishing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring snacks and cold drinks'**
  String get planning_dateIdea_fishing_activity2;

  /// Date idea library: thing to do number 3 on the "Fishing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'See who catches the first fish'**
  String get planning_dateIdea_fishing_activity3;

  /// Date idea library: thing to do number 4 on the "Fishing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Cook the catch if you can'**
  String get planning_dateIdea_fishing_activity4;

  /// Date idea library: the name of the "Botanical garden" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Botanical garden'**
  String get planning_dateIdea_botanical_garden_title;

  /// Date idea library: a sentence or two saying what the "Botanical garden" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Stroll through paths of flowers and unusual trees. It is calm, pretty and easy on the budget.'**
  String get planning_dateIdea_botanical_garden_about;

  /// Date idea library: thing to do number 1 on the "Botanical garden" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find the strangest plant you can'**
  String get planning_dateIdea_botanical_garden_activity1;

  /// Date idea library: thing to do number 2 on the "Botanical garden" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Sit on a bench and people-watch'**
  String get planning_dateIdea_botanical_garden_activity2;

  /// Date idea library: thing to do number 3 on the "Botanical garden" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take photos of each other among the flowers'**
  String get planning_dateIdea_botanical_garden_activity3;

  /// Date idea library: thing to do number 4 on the "Botanical garden" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a plant to grow at home'**
  String get planning_dateIdea_botanical_garden_activity4;

  /// Date idea library: the name of the "Bike ride" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Bike ride'**
  String get planning_dateIdea_bike_ride_title;

  /// Date idea library: a sentence or two saying what the "Bike ride" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Cycle somewhere you have never been. Moving side by side keeps you both in the same rhythm.'**
  String get planning_dateIdea_bike_ride_about;

  /// Date idea library: thing to do number 1 on the "Bike ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Plan a loop with a stop for a drink'**
  String get planning_dateIdea_bike_ride_activity1;

  /// Date idea library: thing to do number 2 on the "Bike ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Race to the next corner'**
  String get planning_dateIdea_bike_ride_activity2;

  /// Date idea library: thing to do number 3 on the "Bike ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Ride slowly and chat'**
  String get planning_dateIdea_bike_ride_activity3;

  /// Date idea library: thing to do number 4 on the "Bike ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stop at a view for a rest'**
  String get planning_dateIdea_bike_ride_activity4;

  /// Date idea library: the name of the "Sunrise watch" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Sunrise watch'**
  String get planning_dateIdea_sunrise_watch_title;

  /// Date idea library: a sentence or two saying what the "Sunrise watch" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Get up early and watch the day begin together. A quiet start like this stays in your memory.'**
  String get planning_dateIdea_sunrise_watch_about;

  /// Date idea library: thing to do number 1 on the "Sunrise watch" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a spot with a clear horizon'**
  String get planning_dateIdea_sunrise_watch_activity1;

  /// Date idea library: thing to do number 2 on the "Sunrise watch" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring a warm drink and a blanket'**
  String get planning_dateIdea_sunrise_watch_activity2;

  /// Date idea library: thing to do number 3 on the "Sunrise watch" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Say what you hope for the day'**
  String get planning_dateIdea_sunrise_watch_activity3;

  /// Date idea library: thing to do number 4 on the "Sunrise watch" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Have breakfast afterwards'**
  String get planning_dateIdea_sunrise_watch_activity4;

  /// Date idea library: the name of the "Bird watching" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Bird watching'**
  String get planning_dateIdea_bird_watching_title;

  /// Date idea library: a sentence or two saying what the "Bird watching" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Slow down and spot birds in a park or garden. Noticing small things together is a calm way to connect.'**
  String get planning_dateIdea_bird_watching_about;

  /// Date idea library: thing to do number 1 on the "Bird watching" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring a notebook to log what you see'**
  String get planning_dateIdea_bird_watching_activity1;

  /// Date idea library: thing to do number 2 on the "Bird watching" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Give each bird a funny name'**
  String get planning_dateIdea_bird_watching_activity2;

  /// Date idea library: thing to do number 3 on the "Bird watching" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Sit still and listen for calls'**
  String get planning_dateIdea_bird_watching_activity3;

  /// Date idea library: thing to do number 4 on the "Bird watching" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Compete for the rarest sighting'**
  String get planning_dateIdea_bird_watching_activity4;

  /// Date idea library: the name of the "Plant something together" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Plant something together'**
  String get planning_dateIdea_plant_something_together_title;

  /// Date idea library: a sentence or two saying what the "Plant something together" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Plant a seed, a tree or a pot of herbs that you two look after. Watching it grow gives you a shared project.'**
  String get planning_dateIdea_plant_something_together_about;

  /// Date idea library: thing to do number 1 on the "Plant something together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a plant you can both enjoy'**
  String get planning_dateIdea_plant_something_together_activity1;

  /// Date idea library: thing to do number 2 on the "Plant something together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Dig and pot it together'**
  String get planning_dateIdea_plant_something_together_activity2;

  /// Date idea library: thing to do number 3 on the "Plant something together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a name for it'**
  String get planning_dateIdea_plant_something_together_activity3;

  /// Date idea library: thing to do number 4 on the "Plant something together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set a day each week to water it'**
  String get planning_dateIdea_plant_something_together_activity4;

  /// Date idea library: the name of the "Lakeside stroll" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Lakeside stroll'**
  String get planning_dateIdea_lakeside_stroll_title;

  /// Date idea library: a sentence or two saying what the "Lakeside stroll" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Follow the edge of a lake, river or lagoon at an easy pace. Water makes people unwind.'**
  String get planning_dateIdea_lakeside_stroll_about;

  /// Date idea library: thing to do number 1 on the "Lakeside stroll" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Walk the full loop'**
  String get planning_dateIdea_lakeside_stroll_activity1;

  /// Date idea library: thing to do number 2 on the "Lakeside stroll" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Skip stones'**
  String get planning_dateIdea_lakeside_stroll_activity2;

  /// Date idea library: thing to do number 3 on the "Lakeside stroll" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find a bench to sit on'**
  String get planning_dateIdea_lakeside_stroll_activity3;

  /// Date idea library: thing to do number 4 on the "Lakeside stroll" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share a cold drink at the end'**
  String get planning_dateIdea_lakeside_stroll_activity4;

  /// Date idea library: the name of the "Bowling" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Bowling'**
  String get planning_dateIdea_bowling_title;

  /// Date idea library: a sentence or two saying what the "Bowling" date idea is.
  ///
  /// In en, this message translates to:
  /// **'A few rounds of friendly competition with plenty of laughs. Nobody is good at it, and that is the fun.'**
  String get planning_dateIdea_bowling_about;

  /// Date idea library: thing to do number 1 on the "Bowling" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make up silly team names'**
  String get planning_dateIdea_bowling_activity1;

  /// Date idea library: thing to do number 2 on the "Bowling" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bet a small prize on the winner'**
  String get planning_dateIdea_bowling_activity2;

  /// Date idea library: thing to do number 3 on the "Bowling" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try a trick shot each'**
  String get planning_dateIdea_bowling_activity3;

  /// Date idea library: thing to do number 4 on the "Bowling" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Celebrate every strike with a dance'**
  String get planning_dateIdea_bowling_activity4;

  /// Date idea library: the name of the "Ice skating" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Ice skating'**
  String get planning_dateIdea_ice_skating_title;

  /// Date idea library: a sentence or two saying what the "Ice skating" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Hold on, wobble and laugh as you glide around the rink. Helping each other stay upright builds trust.'**
  String get planning_dateIdea_ice_skating_about;

  /// Date idea library: thing to do number 1 on the "Ice skating" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Hold hands for the first lap'**
  String get planning_dateIdea_ice_skating_activity1;

  /// Date idea library: thing to do number 2 on the "Ice skating" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Race one lap each'**
  String get planning_dateIdea_ice_skating_activity2;

  /// Date idea library: thing to do number 3 on the "Ice skating" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take a break with a hot drink'**
  String get planning_dateIdea_ice_skating_activity3;

  /// Date idea library: thing to do number 4 on the "Ice skating" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try to skate backwards'**
  String get planning_dateIdea_ice_skating_activity4;

  /// Date idea library: the name of the "Dance class" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Dance class'**
  String get planning_dateIdea_dance_class_title;

  /// Date idea library: a sentence or two saying what the "Dance class" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Learn a few steps together from someone who knows how. Moving in time is a lovely way to connect.'**
  String get planning_dateIdea_dance_class_about;

  /// Date idea library: thing to do number 1 on the "Dance class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Sign up for a beginner class'**
  String get planning_dateIdea_dance_class_activity1;

  /// Date idea library: thing to do number 2 on the "Dance class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Laugh at your own mistakes'**
  String get planning_dateIdea_dance_class_activity2;

  /// Date idea library: thing to do number 3 on the "Dance class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Practise the steps at home'**
  String get planning_dateIdea_dance_class_activity3;

  /// Date idea library: thing to do number 4 on the "Dance class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a song to dance to'**
  String get planning_dateIdea_dance_class_activity4;

  /// Date idea library: the name of the "Swim together" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Swim together'**
  String get planning_dateIdea_swim_together_title;

  /// Date idea library: a sentence or two saying what the "Swim together" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Spend an afternoon in the pool, the sea or a river. It is a cool, easy way to play and exercise.'**
  String get planning_dateIdea_swim_together_about;

  /// Date idea library: thing to do number 1 on the "Swim together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Race each other one length'**
  String get planning_dateIdea_swim_together_activity1;

  /// Date idea library: thing to do number 2 on the "Swim together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Play a splash game'**
  String get planning_dateIdea_swim_together_activity2;

  /// Date idea library: thing to do number 3 on the "Swim together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Float and chat'**
  String get planning_dateIdea_swim_together_activity3;

  /// Date idea library: thing to do number 4 on the "Swim together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Dry off with a cold snack'**
  String get planning_dateIdea_swim_together_activity4;

  /// Date idea library: the name of the "Badminton or tennis" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Badminton or tennis'**
  String get planning_dateIdea_badminton_or_tennis_title;

  /// Date idea library: a sentence or two saying what the "Badminton or tennis" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Hit a ball back and forth and keep a friendly score. A little rivalry keeps things lively.'**
  String get planning_dateIdea_badminton_or_tennis_about;

  /// Date idea library: thing to do number 1 on the "Badminton or tennis" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Rally for as long as you can'**
  String get planning_dateIdea_badminton_or_tennis_activity1;

  /// Date idea library: thing to do number 2 on the "Badminton or tennis" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Play first to ten points'**
  String get planning_dateIdea_badminton_or_tennis_activity2;

  /// Date idea library: thing to do number 3 on the "Badminton or tennis" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Switch sides to even things out'**
  String get planning_dateIdea_badminton_or_tennis_activity3;

  /// Date idea library: thing to do number 4 on the "Badminton or tennis" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Loser buys the cold drinks'**
  String get planning_dateIdea_badminton_or_tennis_activity4;

  /// Date idea library: the name of the "Morning run" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Morning run'**
  String get planning_dateIdea_morning_run_title;

  /// Date idea library: a sentence or two saying what the "Morning run" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Run or jog at the same easy pace before the day starts. You finish feeling good and having done it together.'**
  String get planning_dateIdea_morning_run_about;

  /// Date idea library: thing to do number 1 on the "Morning run" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a flat, simple route'**
  String get planning_dateIdea_morning_run_activity1;

  /// Date idea library: thing to do number 2 on the "Morning run" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set a pace you both enjoy'**
  String get planning_dateIdea_morning_run_activity2;

  /// Date idea library: thing to do number 3 on the "Morning run" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Walk to cool down'**
  String get planning_dateIdea_morning_run_activity3;

  /// Date idea library: thing to do number 4 on the "Morning run" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stretch and have breakfast after'**
  String get planning_dateIdea_morning_run_activity4;

  /// Date idea library: the name of the "Yoga together" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Yoga together'**
  String get planning_dateIdea_yoga_together_title;

  /// Date idea library: a sentence or two saying what the "Yoga together" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Follow a gentle yoga routine side by side. It stretches your body and slows your mind.'**
  String get planning_dateIdea_yoga_together_about;

  /// Date idea library: thing to do number 1 on the "Yoga together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Roll out two mats or towels'**
  String get planning_dateIdea_yoga_together_activity1;

  /// Date idea library: thing to do number 2 on the "Yoga together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Follow a beginner video'**
  String get planning_dateIdea_yoga_together_activity2;

  /// Date idea library: thing to do number 3 on the "Yoga together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try a partner pose'**
  String get planning_dateIdea_yoga_together_activity3;

  /// Date idea library: thing to do number 4 on the "Yoga together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Finish with a few quiet minutes'**
  String get planning_dateIdea_yoga_together_activity4;

  /// Date idea library: the name of the "Mini golf" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Mini golf'**
  String get planning_dateIdea_mini_golf_title;

  /// Date idea library: a sentence or two saying what the "Mini golf" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Putt through silly obstacles and keep score. It is cheap, funny and easy for anyone.'**
  String get planning_dateIdea_mini_golf_about;

  /// Date idea library: thing to do number 1 on the "Mini golf" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Name your balls'**
  String get planning_dateIdea_mini_golf_activity1;

  /// Date idea library: thing to do number 2 on the "Mini golf" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Give each other a handicap'**
  String get planning_dateIdea_mini_golf_activity2;

  /// Date idea library: thing to do number 3 on the "Mini golf" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take a trick shot on the last hole'**
  String get planning_dateIdea_mini_golf_activity3;

  /// Date idea library: thing to do number 4 on the "Mini golf" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Winner picks the dessert'**
  String get planning_dateIdea_mini_golf_activity4;

  /// Date idea library: the name of the "Rock climbing" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Rock climbing'**
  String get planning_dateIdea_rock_climbing_title;

  /// Date idea library: a sentence or two saying what the "Rock climbing" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Try an indoor climbing wall and cheer each other on. Trusting each other on the rope builds closeness.'**
  String get planning_dateIdea_rock_climbing_about;

  /// Date idea library: thing to do number 1 on the "Rock climbing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Book a beginner session'**
  String get planning_dateIdea_rock_climbing_activity1;

  /// Date idea library: thing to do number 2 on the "Rock climbing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a route each'**
  String get planning_dateIdea_rock_climbing_activity2;

  /// Date idea library: thing to do number 3 on the "Rock climbing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Cheer from the ground'**
  String get planning_dateIdea_rock_climbing_activity3;

  /// Date idea library: thing to do number 4 on the "Rock climbing" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share a snack when you are done'**
  String get planning_dateIdea_rock_climbing_activity4;

  /// Date idea library: the name of the "Football kickabout" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Football kickabout'**
  String get planning_dateIdea_football_kickabout_title;

  /// Date idea library: a sentence or two saying what the "Football kickabout" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Kick a ball around an open field or street. Simple play, with room for friendly competition.'**
  String get planning_dateIdea_football_kickabout_about;

  /// Date idea library: thing to do number 1 on the "Football kickabout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take penalties against each other'**
  String get planning_dateIdea_football_kickabout_activity1;

  /// Date idea library: thing to do number 2 on the "Football kickabout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Play two-touch passing'**
  String get planning_dateIdea_football_kickabout_activity2;

  /// Date idea library: thing to do number 3 on the "Football kickabout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set up goals with shoes'**
  String get planning_dateIdea_football_kickabout_activity3;

  /// Date idea library: thing to do number 4 on the "Football kickabout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Shake hands and call it a draw'**
  String get planning_dateIdea_football_kickabout_activity4;

  /// Date idea library: the name of the "Roller skating" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Roller skating'**
  String get planning_dateIdea_roller_skating_title;

  /// Date idea library: a sentence or two saying what the "Roller skating" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Strap on skates and roll around a rink or smooth path. It feels playful and a little bit nostalgic.'**
  String get planning_dateIdea_roller_skating_about;

  /// Date idea library: thing to do number 1 on the "Roller skating" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Hold hands for the first lap'**
  String get planning_dateIdea_roller_skating_activity1;

  /// Date idea library: thing to do number 2 on the "Roller skating" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a throwback playlist'**
  String get planning_dateIdea_roller_skating_activity2;

  /// Date idea library: thing to do number 3 on the "Roller skating" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try a spin'**
  String get planning_dateIdea_roller_skating_activity3;

  /// Date idea library: thing to do number 4 on the "Roller skating" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Reward yourselves with a snack'**
  String get planning_dateIdea_roller_skating_activity4;

  /// Date idea library: the name of the "Couples workout" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Couples workout'**
  String get planning_dateIdea_couples_workout_title;

  /// Date idea library: a sentence or two saying what the "Couples workout" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Do a short home workout together and push each other along. Sweating side by side is a quiet kind of teamwork.'**
  String get planning_dateIdea_couples_workout_about;

  /// Date idea library: thing to do number 1 on the "Couples workout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick five simple exercises'**
  String get planning_dateIdea_couples_workout_activity1;

  /// Date idea library: thing to do number 2 on the "Couples workout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Count reps for each other'**
  String get planning_dateIdea_couples_workout_activity2;

  /// Date idea library: thing to do number 3 on the "Couples workout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Do a plank challenge'**
  String get planning_dateIdea_couples_workout_activity3;

  /// Date idea library: thing to do number 4 on the "Couples workout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Cool down with water and a stretch'**
  String get planning_dateIdea_couples_workout_activity4;

  /// Date idea library: the name of the "Walk and talk" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Walk and talk'**
  String get planning_dateIdea_walk_and_talk_title;

  /// Date idea library: a sentence or two saying what the "Walk and talk" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Go for a long brisk walk with no destination. Walking makes talking easier, especially about big things.'**
  String get planning_dateIdea_walk_and_talk_about;

  /// Date idea library: thing to do number 1 on the "Walk and talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a neighbourhood you do not know'**
  String get planning_dateIdea_walk_and_talk_activity1;

  /// Date idea library: thing to do number 2 on the "Walk and talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Leave your phones in your pockets'**
  String get planning_dateIdea_walk_and_talk_activity2;

  /// Date idea library: thing to do number 3 on the "Walk and talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Ask each other one big question'**
  String get planning_dateIdea_walk_and_talk_activity3;

  /// Date idea library: thing to do number 4 on the "Walk and talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'End at a snack spot'**
  String get planning_dateIdea_walk_and_talk_activity4;

  /// Date idea library: the name of the "Video games" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Video games'**
  String get planning_dateIdea_video_games_title;

  /// Date idea library: a sentence or two saying what the "Video games" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Pick a game you can play together, as a team or as rivals. Winning and losing together makes for good stories.'**
  String get planning_dateIdea_video_games_about;

  /// Date idea library: thing to do number 1 on the "Video games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a co-op game'**
  String get planning_dateIdea_video_games_activity1;

  /// Date idea library: thing to do number 2 on the "Video games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Have a quick rematch'**
  String get planning_dateIdea_video_games_activity2;

  /// Date idea library: thing to do number 3 on the "Video games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Let the loser pick the snacks'**
  String get planning_dateIdea_video_games_activity3;

  /// Date idea library: thing to do number 4 on the "Video games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Teach each other a new game'**
  String get planning_dateIdea_video_games_activity4;

  /// Date idea library: the name of the "Puzzle games" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Puzzle games'**
  String get planning_dateIdea_puzzle_games_title;

  /// Date idea library: a sentence or two saying what the "Puzzle games" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Work on riddles, brain teasers or logic puzzles side by side. Solving problems together feels good.'**
  String get planning_dateIdea_puzzle_games_about;

  /// Date idea library: thing to do number 1 on the "Puzzle games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a puzzle book or app'**
  String get planning_dateIdea_puzzle_games_activity1;

  /// Date idea library: thing to do number 2 on the "Puzzle games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Race to solve one each'**
  String get planning_dateIdea_puzzle_games_activity2;

  /// Date idea library: thing to do number 3 on the "Puzzle games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make up riddles for each other'**
  String get planning_dateIdea_puzzle_games_activity3;

  /// Date idea library: thing to do number 4 on the "Puzzle games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Celebrate every hard one you crack'**
  String get planning_dateIdea_puzzle_games_activity4;

  /// Date idea library: the name of the "Game night" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Game night'**
  String get planning_dateIdea_game_night_title;

  /// Date idea library: a sentence or two saying what the "Game night" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Clear the table and play your favourite games. It is easy, cheap and always gets you laughing.'**
  String get planning_dateIdea_game_night_about;

  /// Date idea library: thing to do number 1 on the "Game night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick three games to rotate'**
  String get planning_dateIdea_game_night_activity1;

  /// Date idea library: thing to do number 2 on the "Game night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Keep a running score'**
  String get planning_dateIdea_game_night_activity2;

  /// Date idea library: thing to do number 3 on the "Game night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set a silly prize'**
  String get planning_dateIdea_game_night_activity3;

  /// Date idea library: thing to do number 4 on the "Game night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make snacks to share'**
  String get planning_dateIdea_game_night_activity4;

  /// Date idea library: the name of the "Card tournament" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Card tournament'**
  String get planning_dateIdea_card_tournament_title;

  /// Date idea library: a sentence or two saying what the "Card tournament" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Play a few card games and keep a scoreboard across them. Small stakes make it exciting.'**
  String get planning_dateIdea_card_tournament_about;

  /// Date idea library: thing to do number 1 on the "Card tournament" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Play three different card games'**
  String get planning_dateIdea_card_tournament_activity1;

  /// Date idea library: thing to do number 2 on the "Card tournament" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Keep a scoreboard on paper'**
  String get planning_dateIdea_card_tournament_activity2;

  /// Date idea library: thing to do number 3 on the "Card tournament" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set a prize for the winner'**
  String get planning_dateIdea_card_tournament_activity3;

  /// Date idea library: thing to do number 4 on the "Card tournament" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Teach each other a game'**
  String get planning_dateIdea_card_tournament_activity4;

  /// Date idea library: the name of the "Trivia night" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Trivia night'**
  String get planning_dateIdea_trivia_night_title;

  /// Date idea library: a sentence or two saying what the "Trivia night" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Quiz each other on topics you know and topics you do not. You learn what the other one knows.'**
  String get planning_dateIdea_trivia_night_about;

  /// Date idea library: thing to do number 1 on the "Trivia night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Write ten questions each'**
  String get planning_dateIdea_trivia_night_activity1;

  /// Date idea library: thing to do number 2 on the "Trivia night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make a category for each other'**
  String get planning_dateIdea_trivia_night_activity2;

  /// Date idea library: thing to do number 3 on the "Trivia night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Keep score'**
  String get planning_dateIdea_trivia_night_activity3;

  /// Date idea library: thing to do number 4 on the "Trivia night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Loser does the dishes'**
  String get planning_dateIdea_trivia_night_activity4;

  /// Date idea library: the name of the "Scavenger hunt" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Scavenger hunt'**
  String get planning_dateIdea_scavenger_hunt_title;

  /// Date idea library: a sentence or two saying what the "Scavenger hunt" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Hide clues for each other around the house or neighbourhood. The chase is half the fun.'**
  String get planning_dateIdea_scavenger_hunt_about;

  /// Date idea library: thing to do number 1 on the "Scavenger hunt" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Write five clues each'**
  String get planning_dateIdea_scavenger_hunt_activity1;

  /// Date idea library: thing to do number 2 on the "Scavenger hunt" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Hide a small prize at the end'**
  String get planning_dateIdea_scavenger_hunt_activity2;

  /// Date idea library: thing to do number 3 on the "Scavenger hunt" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Time each other'**
  String get planning_dateIdea_scavenger_hunt_activity3;

  /// Date idea library: thing to do number 4 on the "Scavenger hunt" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Swap and go again'**
  String get planning_dateIdea_scavenger_hunt_activity4;

  /// Date idea library: the name of the "Escape room" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Escape room'**
  String get planning_dateIdea_escape_room_title;

  /// Date idea library: a sentence or two saying what the "Escape room" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Work together to crack puzzles before the clock runs out. It shows how well you think as a pair.'**
  String get planning_dateIdea_escape_room_about;

  /// Date idea library: thing to do number 1 on the "Escape room" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Book a room that suits beginners'**
  String get planning_dateIdea_escape_room_activity1;

  /// Date idea library: thing to do number 2 on the "Escape room" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Split up the puzzles'**
  String get planning_dateIdea_escape_room_activity2;

  /// Date idea library: thing to do number 3 on the "Escape room" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share your ideas out loud'**
  String get planning_dateIdea_escape_room_activity3;

  /// Date idea library: thing to do number 4 on the "Escape room" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Talk about it afterwards'**
  String get planning_dateIdea_escape_room_activity4;

  /// Date idea library: the name of the "Arcade visit" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Arcade visit'**
  String get planning_dateIdea_arcade_visit_title;

  /// Date idea library: a sentence or two saying what the "Arcade visit" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Spend an afternoon on classic arcade games and prizes. Pure play with nothing to prove.'**
  String get planning_dateIdea_arcade_visit_about;

  /// Date idea library: thing to do number 1 on the "Arcade visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set a token budget each'**
  String get planning_dateIdea_arcade_visit_activity1;

  /// Date idea library: thing to do number 2 on the "Arcade visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Race at a game'**
  String get planning_dateIdea_arcade_visit_activity2;

  /// Date idea library: thing to do number 3 on the "Arcade visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try to win a silly prize'**
  String get planning_dateIdea_arcade_visit_activity3;

  /// Date idea library: thing to do number 4 on the "Arcade visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share one big snack'**
  String get planning_dateIdea_arcade_visit_activity4;

  /// Date idea library: the name of the "Charades" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Charades'**
  String get planning_dateIdea_charades_title;

  /// Date idea library: a sentence or two saying what the "Charades" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Act out words with no sound and guess each other\'s. You will be laughing within minutes.'**
  String get planning_dateIdea_charades_about;

  /// Date idea library: thing to do number 1 on the "Charades" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Write words on small papers'**
  String get planning_dateIdea_charades_activity1;

  /// Date idea library: thing to do number 2 on the "Charades" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set a one minute timer'**
  String get planning_dateIdea_charades_activity2;

  /// Date idea library: thing to do number 3 on the "Charades" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Act out a film or a song'**
  String get planning_dateIdea_charades_activity3;

  /// Date idea library: thing to do number 4 on the "Charades" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try to make each other laugh'**
  String get planning_dateIdea_charades_activity4;

  /// Date idea library: the name of the "Ludo night" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Ludo night'**
  String get planning_dateIdea_ludo_night_title;

  /// Date idea library: a sentence or two saying what the "Ludo night" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Play a classic board game you both know from childhood. Friendly cheating is encouraged.'**
  String get planning_dateIdea_ludo_night_about;

  /// Date idea library: thing to do number 1 on the "Ludo night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Roll for who starts'**
  String get planning_dateIdea_ludo_night_activity1;

  /// Date idea library: thing to do number 2 on the "Ludo night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set a small prize'**
  String get planning_dateIdea_ludo_night_activity2;

  /// Date idea library: thing to do number 3 on the "Ludo night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Play a second round'**
  String get planning_dateIdea_ludo_night_activity3;

  /// Date idea library: thing to do number 4 on the "Ludo night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Tell childhood game stories'**
  String get planning_dateIdea_ludo_night_activity4;

  /// Date idea library: the name of the "Draw and guess" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Draw and guess'**
  String get planning_dateIdea_draw_and_guess_title;

  /// Date idea library: a sentence or two saying what the "Draw and guess" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Take turns drawing and guessing what it is. Bad drawings are what make it good.'**
  String get planning_dateIdea_draw_and_guess_about;

  /// Date idea library: thing to do number 1 on the "Draw and guess" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Write ideas on small papers'**
  String get planning_dateIdea_draw_and_guess_activity1;

  /// Date idea library: thing to do number 2 on the "Draw and guess" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Draw for thirty seconds'**
  String get planning_dateIdea_draw_and_guess_activity2;

  /// Date idea library: thing to do number 3 on the "Draw and guess" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try with your weaker hand'**
  String get planning_dateIdea_draw_and_guess_activity3;

  /// Date idea library: thing to do number 4 on the "Draw and guess" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Keep the best drawings'**
  String get planning_dateIdea_draw_and_guess_activity4;

  /// Date idea library: the name of the "Jigsaw puzzle" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Jigsaw puzzle'**
  String get planning_dateIdea_jigsaw_puzzle_title;

  /// Date idea library: a sentence or two saying what the "Jigsaw puzzle" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Spend an evening on a big jigsaw. You work on one thing together, and it ends with something to see.'**
  String get planning_dateIdea_jigsaw_puzzle_about;

  /// Date idea library: thing to do number 1 on the "Jigsaw puzzle" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Sort the edge pieces first'**
  String get planning_dateIdea_jigsaw_puzzle_activity1;

  /// Date idea library: thing to do number 2 on the "Jigsaw puzzle" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share a pot of tea'**
  String get planning_dateIdea_jigsaw_puzzle_activity2;

  /// Date idea library: thing to do number 3 on the "Jigsaw puzzle" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Put on some music'**
  String get planning_dateIdea_jigsaw_puzzle_activity3;

  /// Date idea library: thing to do number 4 on the "Jigsaw puzzle" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Frame it if you love it'**
  String get planning_dateIdea_jigsaw_puzzle_activity4;

  /// Date idea library: the name of the "Word games" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Word games'**
  String get planning_dateIdea_word_games_title;

  /// Date idea library: a sentence or two saying what the "Word games" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Play Scrabble, word chains or any word game. It is quiet and clever, and a good excuse to talk.'**
  String get planning_dateIdea_word_games_about;

  /// Date idea library: thing to do number 1 on the "Word games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Play a round of Scrabble'**
  String get planning_dateIdea_word_games_activity1;

  /// Date idea library: thing to do number 2 on the "Word games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try word chains in the car'**
  String get planning_dateIdea_word_games_activity2;

  /// Date idea library: thing to do number 3 on the "Word games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Invent a new word and its meaning'**
  String get planning_dateIdea_word_games_activity3;

  /// Date idea library: thing to do number 4 on the "Word games" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a theme for each round'**
  String get planning_dateIdea_word_games_activity4;

  /// Date idea library: the name of the "Oware or draughts" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Oware or draughts'**
  String get planning_dateIdea_oware_or_draughts_title;

  /// Date idea library: a sentence or two saying what the "Oware or draughts" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Play a classic strategy game across a board. Thinking in silence next to each other is a nice kind of closeness.'**
  String get planning_dateIdea_oware_or_draughts_about;

  /// Date idea library: thing to do number 1 on the "Oware or draughts" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set up the board with snacks'**
  String get planning_dateIdea_oware_or_draughts_activity1;

  /// Date idea library: thing to do number 2 on the "Oware or draughts" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Play best of three'**
  String get planning_dateIdea_oware_or_draughts_activity2;

  /// Date idea library: thing to do number 3 on the "Oware or draughts" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Let each other take back one move'**
  String get planning_dateIdea_oware_or_draughts_activity3;

  /// Date idea library: thing to do number 4 on the "Oware or draughts" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Teach the rules to a friend later'**
  String get planning_dateIdea_oware_or_draughts_activity4;

  /// Date idea library: the name of the "Movie night at home" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Movie night at home'**
  String get planning_dateIdea_movie_night_at_home_title;

  /// Date idea library: a sentence or two saying what the "Movie night at home" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Pick a film, dim the lights and settle in. It is easy and comfortable, and always a good evening.'**
  String get planning_dateIdea_movie_night_at_home_about;

  /// Date idea library: thing to do number 1 on the "Movie night at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take turns choosing the film'**
  String get planning_dateIdea_movie_night_at_home_activity1;

  /// Date idea library: thing to do number 2 on the "Movie night at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make popcorn or other snacks'**
  String get planning_dateIdea_movie_night_at_home_activity2;

  /// Date idea library: thing to do number 3 on the "Movie night at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set up pillows and blankets'**
  String get planning_dateIdea_movie_night_at_home_activity3;

  /// Date idea library: thing to do number 4 on the "Movie night at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Talk about the ending'**
  String get planning_dateIdea_movie_night_at_home_activity4;

  /// Date idea library: the name of the "Blanket fort" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Blanket fort'**
  String get planning_dateIdea_blanket_fort_title;

  /// Date idea library: a sentence or two saying what the "Blanket fort" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Build a fort from blankets and cushions and hide in it. You get to be kids again.'**
  String get planning_dateIdea_blanket_fort_about;

  /// Date idea library: thing to do number 1 on the "Blanket fort" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Use chairs and sheets for the frame'**
  String get planning_dateIdea_blanket_fort_activity1;

  /// Date idea library: thing to do number 2 on the "Blanket fort" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Add fairy lights if you have them'**
  String get planning_dateIdea_blanket_fort_activity2;

  /// Date idea library: thing to do number 3 on the "Blanket fort" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring in snacks and pillows'**
  String get planning_dateIdea_blanket_fort_activity3;

  /// Date idea library: thing to do number 4 on the "Blanket fort" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Read or watch something inside'**
  String get planning_dateIdea_blanket_fort_activity4;

  /// Date idea library: the name of the "Breakfast in bed" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Breakfast in bed'**
  String get planning_dateIdea_breakfast_in_bed_title;

  /// Date idea library: a sentence or two saying what the "Breakfast in bed" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Make breakfast and bring it to the bed. A slow start makes the whole day feel kinder.'**
  String get planning_dateIdea_breakfast_in_bed_about;

  /// Date idea library: thing to do number 1 on the "Breakfast in bed" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Cook something simple but special'**
  String get planning_dateIdea_breakfast_in_bed_activity1;

  /// Date idea library: thing to do number 2 on the "Breakfast in bed" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Add flowers or a note'**
  String get planning_dateIdea_breakfast_in_bed_activity2;

  /// Date idea library: thing to do number 3 on the "Breakfast in bed" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Eat slowly and talk'**
  String get planning_dateIdea_breakfast_in_bed_activity3;

  /// Date idea library: thing to do number 4 on the "Breakfast in bed" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Skip your phones until you are done'**
  String get planning_dateIdea_breakfast_in_bed_activity4;

  /// Date idea library: the name of the "Candlelit dinner at home" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Candlelit dinner at home'**
  String get planning_dateIdea_candlelit_dinner_at_home_title;

  /// Date idea library: a sentence or two saying what the "Candlelit dinner at home" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Set the table properly, light candles and cook a good meal. Making an effort at home feels special.'**
  String get planning_dateIdea_candlelit_dinner_at_home_about;

  /// Date idea library: thing to do number 1 on the "Candlelit dinner at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Plan a menu for two'**
  String get planning_dateIdea_candlelit_dinner_at_home_activity1;

  /// Date idea library: thing to do number 2 on the "Candlelit dinner at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set the table with care'**
  String get planning_dateIdea_candlelit_dinner_at_home_activity2;

  /// Date idea library: thing to do number 3 on the "Candlelit dinner at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Play soft music'**
  String get planning_dateIdea_candlelit_dinner_at_home_activity3;

  /// Date idea library: thing to do number 4 on the "Candlelit dinner at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share one thing you are grateful for'**
  String get planning_dateIdea_candlelit_dinner_at_home_activity4;

  /// Date idea library: the name of the "Photo album night" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Photo album night'**
  String get planning_dateIdea_photo_album_night_title;

  /// Date idea library: a sentence or two saying what the "Photo album night" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Look through old photos and remember good times. Seeing how far you have come feels warm.'**
  String get planning_dateIdea_photo_album_night_about;

  /// Date idea library: thing to do number 1 on the "Photo album night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick your favourite photo each'**
  String get planning_dateIdea_photo_album_night_activity1;

  /// Date idea library: thing to do number 2 on the "Photo album night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Tell the story behind each one'**
  String get planning_dateIdea_photo_album_night_activity2;

  /// Date idea library: thing to do number 3 on the "Photo album night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a few to print'**
  String get planning_dateIdea_photo_album_night_activity3;

  /// Date idea library: thing to do number 4 on the "Photo album night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Add a new photo of tonight'**
  String get planning_dateIdea_photo_album_night_activity4;

  /// Date idea library: the name of the "Indoor picnic" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Indoor picnic'**
  String get planning_dateIdea_indoor_picnic_title;

  /// Date idea library: a sentence or two saying what the "Indoor picnic" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Spread a cloth on the floor and eat like you are outside. Rain cannot cancel this one.'**
  String get planning_dateIdea_indoor_picnic_about;

  /// Date idea library: thing to do number 1 on the "Indoor picnic" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Lay out a cloth or a blanket'**
  String get planning_dateIdea_indoor_picnic_activity1;

  /// Date idea library: thing to do number 2 on the "Indoor picnic" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make finger food'**
  String get planning_dateIdea_indoor_picnic_activity2;

  /// Date idea library: thing to do number 3 on the "Indoor picnic" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Play some music'**
  String get planning_dateIdea_indoor_picnic_activity3;

  /// Date idea library: thing to do number 4 on the "Indoor picnic" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pretend you are on holiday'**
  String get planning_dateIdea_indoor_picnic_activity4;

  /// Date idea library: the name of the "Karaoke at home" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Karaoke at home'**
  String get planning_dateIdea_karaoke_at_home_title;

  /// Date idea library: a sentence or two saying what the "Karaoke at home" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Sing your favourite songs as badly or as well as you like. It is a great way to be silly together.'**
  String get planning_dateIdea_karaoke_at_home_about;

  /// Date idea library: thing to do number 1 on the "Karaoke at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find lyrics videos online'**
  String get planning_dateIdea_karaoke_at_home_activity1;

  /// Date idea library: thing to do number 2 on the "Karaoke at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make a playlist of duets'**
  String get planning_dateIdea_karaoke_at_home_activity2;

  /// Date idea library: thing to do number 3 on the "Karaoke at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a song for each other'**
  String get planning_dateIdea_karaoke_at_home_activity3;

  /// Date idea library: thing to do number 4 on the "Karaoke at home" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Give each other a score'**
  String get planning_dateIdea_karaoke_at_home_activity4;

  /// Date idea library: the name of the "Bake together" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Bake together'**
  String get planning_dateIdea_bake_together_title;

  /// Date idea library: a sentence or two saying what the "Bake together" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Bake a cake, bread or biscuits from scratch. The kitchen smells wonderful and you get something to share.'**
  String get planning_dateIdea_bake_together_about;

  /// Date idea library: thing to do number 1 on the "Bake together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a recipe you have not tried'**
  String get planning_dateIdea_bake_together_activity1;

  /// Date idea library: thing to do number 2 on the "Bake together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Divide up the steps'**
  String get planning_dateIdea_bake_together_activity2;

  /// Date idea library: thing to do number 3 on the "Bake together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Decorate it together'**
  String get planning_dateIdea_bake_together_activity3;

  /// Date idea library: thing to do number 4 on the "Bake together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share a slice with a neighbour'**
  String get planning_dateIdea_bake_together_activity4;

  /// Date idea library: the name of the "Read together" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Read together'**
  String get planning_dateIdea_read_together_title;

  /// Date idea library: a sentence or two saying what the "Read together" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Sit side by side and read, or read aloud to each other. It is a calm way to be close.'**
  String get planning_dateIdea_read_together_about;

  /// Date idea library: thing to do number 1 on the "Read together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick one book to read aloud'**
  String get planning_dateIdea_read_together_activity1;

  /// Date idea library: thing to do number 2 on the "Read together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Swap pages'**
  String get planning_dateIdea_read_together_activity2;

  /// Date idea library: thing to do number 3 on the "Read together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share a favourite line'**
  String get planning_dateIdea_read_together_activity3;

  /// Date idea library: thing to do number 4 on the "Read together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make tea or a warm drink'**
  String get planning_dateIdea_read_together_activity4;

  /// Date idea library: the name of the "Series marathon" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Series marathon'**
  String get planning_dateIdea_series_marathon_title;

  /// Date idea library: a sentence or two saying what the "Series marathon" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Pick a show and watch several episodes in a row. Having something you both follow gives you something to talk about.'**
  String get planning_dateIdea_series_marathon_about;

  /// Date idea library: thing to do number 1 on the "Series marathon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a new series together'**
  String get planning_dateIdea_series_marathon_activity1;

  /// Date idea library: thing to do number 2 on the "Series marathon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Prep snacks in advance'**
  String get planning_dateIdea_series_marathon_activity2;

  /// Date idea library: thing to do number 3 on the "Series marathon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pause to guess what happens'**
  String get planning_dateIdea_series_marathon_activity3;

  /// Date idea library: thing to do number 4 on the "Series marathon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Plan the next evening to continue'**
  String get planning_dateIdea_series_marathon_activity4;

  /// Date idea library: the name of the "Music swap night" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Music swap night'**
  String get planning_dateIdea_music_swap_night_title;

  /// Date idea library: a sentence or two saying what the "Music swap night" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Take turns playing songs that matter to you and say why. You learn a lot about each other through music.'**
  String get planning_dateIdea_music_swap_night_about;

  /// Date idea library: thing to do number 1 on the "Music swap night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose five songs each'**
  String get planning_dateIdea_music_swap_night_activity1;

  /// Date idea library: thing to do number 2 on the "Music swap night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Explain what each one means to you'**
  String get planning_dateIdea_music_swap_night_activity2;

  /// Date idea library: thing to do number 3 on the "Music swap night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make a shared playlist'**
  String get planning_dateIdea_music_swap_night_activity3;

  /// Date idea library: thing to do number 4 on the "Music swap night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Dance to the best one'**
  String get planning_dateIdea_music_swap_night_activity4;

  /// Date idea library: the name of the "Dream home planning" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Dream home planning'**
  String get planning_dateIdea_dream_home_planning_title;

  /// Date idea library: a sentence or two saying what the "Dream home planning" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Describe the home you would love to share one day and sketch it. It is a gentle way to talk about the future.'**
  String get planning_dateIdea_dream_home_planning_about;

  /// Date idea library: thing to do number 1 on the "Dream home planning" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Draw a rough floor plan'**
  String get planning_dateIdea_dream_home_planning_activity1;

  /// Date idea library: thing to do number 2 on the "Dream home planning" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick colours and furniture'**
  String get planning_dateIdea_dream_home_planning_activity2;

  /// Date idea library: thing to do number 3 on the "Dream home planning" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Decide where the garden goes'**
  String get planning_dateIdea_dream_home_planning_activity3;

  /// Date idea library: thing to do number 4 on the "Dream home planning" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Save a list of your top ideas'**
  String get planning_dateIdea_dream_home_planning_activity4;

  /// Date idea library: the name of the "Slow morning in" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Slow morning in'**
  String get planning_dateIdea_slow_morning_in_title;

  /// Date idea library: a sentence or two saying what the "Slow morning in" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Stay in, sleep a little later and do nothing in particular. Rest together is a gift in a busy week.'**
  String get planning_dateIdea_slow_morning_in_about;

  /// Date idea library: thing to do number 1 on the "Slow morning in" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make a long breakfast'**
  String get planning_dateIdea_slow_morning_in_activity1;

  /// Date idea library: thing to do number 2 on the "Slow morning in" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Read or listen to music'**
  String get planning_dateIdea_slow_morning_in_activity2;

  /// Date idea library: thing to do number 3 on the "Slow morning in" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stay in your pyjamas'**
  String get planning_dateIdea_slow_morning_in_activity3;

  /// Date idea library: thing to do number 4 on the "Slow morning in" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Go for a short walk if you feel like it'**
  String get planning_dateIdea_slow_morning_in_activity4;

  /// Date idea library: the name of the "Art class" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Art class'**
  String get planning_dateIdea_art_class_title;

  /// Date idea library: a sentence or two saying what the "Art class" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Learn to draw or paint with a teacher guiding you. You see each other try something new.'**
  String get planning_dateIdea_art_class_about;

  /// Date idea library: thing to do number 1 on the "Art class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a beginner class'**
  String get planning_dateIdea_art_class_activity1;

  /// Date idea library: thing to do number 2 on the "Art class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Paint the same thing and compare'**
  String get planning_dateIdea_art_class_activity2;

  /// Date idea library: thing to do number 3 on the "Art class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Frame your favourite piece'**
  String get planning_dateIdea_art_class_activity3;

  /// Date idea library: thing to do number 4 on the "Art class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Hang it at home'**
  String get planning_dateIdea_art_class_activity4;

  /// Date idea library: the name of the "Write poems" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Write poems'**
  String get planning_dateIdea_write_poems_title;

  /// Date idea library: a sentence or two saying what the "Write poems" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Write a short poem for each other and read it aloud. Even clumsy words from the heart mean a lot.'**
  String get planning_dateIdea_write_poems_about;

  /// Date idea library: thing to do number 1 on the "Write poems" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a theme or a memory'**
  String get planning_dateIdea_write_poems_activity1;

  /// Date idea library: thing to do number 2 on the "Write poems" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Write for ten minutes'**
  String get planning_dateIdea_write_poems_activity2;

  /// Date idea library: thing to do number 3 on the "Write poems" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Read yours out loud'**
  String get planning_dateIdea_write_poems_activity3;

  /// Date idea library: thing to do number 4 on the "Write poems" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Keep them in a shared notebook'**
  String get planning_dateIdea_write_poems_activity4;

  /// Date idea library: the name of the "Paint together" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Paint together'**
  String get planning_dateIdea_paint_together_title;

  /// Date idea library: a sentence or two saying what the "Paint together" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Set up paper and paints and make something side by side. There is no right or wrong here.'**
  String get planning_dateIdea_paint_together_about;

  /// Date idea library: thing to do number 1 on the "Paint together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Paint the same view and compare'**
  String get planning_dateIdea_paint_together_activity1;

  /// Date idea library: thing to do number 2 on the "Paint together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try painting with your eyes closed'**
  String get planning_dateIdea_paint_together_activity2;

  /// Date idea library: thing to do number 3 on the "Paint together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Hang your pieces on the wall'**
  String get planning_dateIdea_paint_together_activity3;

  /// Date idea library: thing to do number 4 on the "Paint together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Add dates to them'**
  String get planning_dateIdea_paint_together_activity4;

  /// Date idea library: the name of the "Pottery class" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Pottery class'**
  String get planning_dateIdea_pottery_class_title;

  /// Date idea library: a sentence or two saying what the "Pottery class" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Get your hands dirty shaping clay on a wheel or by hand. You will end up with something you made together.'**
  String get planning_dateIdea_pottery_class_about;

  /// Date idea library: thing to do number 1 on the "Pottery class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Book a beginner class'**
  String get planning_dateIdea_pottery_class_activity1;

  /// Date idea library: thing to do number 2 on the "Pottery class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make a mug for each other'**
  String get planning_dateIdea_pottery_class_activity2;

  /// Date idea library: thing to do number 3 on the "Pottery class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Laugh at the wobbly ones'**
  String get planning_dateIdea_pottery_class_activity3;

  /// Date idea library: thing to do number 4 on the "Pottery class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Collect them once fired'**
  String get planning_dateIdea_pottery_class_activity4;

  /// Date idea library: the name of the "Photo walk" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Photo walk'**
  String get planning_dateIdea_photo_walk_title;

  /// Date idea library: a sentence or two saying what the "Photo walk" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Walk around with a camera or phone and take pictures of what catches your eye. You see how the other sees the world.'**
  String get planning_dateIdea_photo_walk_about;

  /// Date idea library: thing to do number 1 on the "Photo walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a theme like doors or colours'**
  String get planning_dateIdea_photo_walk_activity1;

  /// Date idea library: thing to do number 2 on the "Photo walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take turns choosing subjects'**
  String get planning_dateIdea_photo_walk_activity2;

  /// Date idea library: thing to do number 3 on the "Photo walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take a portrait of each other'**
  String get planning_dateIdea_photo_walk_activity3;

  /// Date idea library: thing to do number 4 on the "Photo walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick your top three at the end'**
  String get planning_dateIdea_photo_walk_activity4;

  /// Date idea library: the name of the "Write a song" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Write a song'**
  String get planning_dateIdea_write_a_song_title;

  /// Date idea library: a sentence or two saying what the "Write a song" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Write the words, or a tune, for a song that is just yours. It does not need to be good to be special.'**
  String get planning_dateIdea_write_a_song_about;

  /// Date idea library: thing to do number 1 on the "Write a song" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic that matters to you'**
  String get planning_dateIdea_write_a_song_activity1;

  /// Date idea library: thing to do number 2 on the "Write a song" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Write a chorus together'**
  String get planning_dateIdea_write_a_song_activity2;

  /// Date idea library: thing to do number 3 on the "Write a song" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Hum a melody'**
  String get planning_dateIdea_write_a_song_activity3;

  /// Date idea library: thing to do number 4 on the "Write a song" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Record it on your phone'**
  String get planning_dateIdea_write_a_song_activity4;

  /// Date idea library: the name of the "Scrapbook" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Scrapbook'**
  String get planning_dateIdea_scrapbook_title;

  /// Date idea library: a sentence or two saying what the "Scrapbook" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Cut, stick and write memories into a book. It becomes something you can keep for years.'**
  String get planning_dateIdea_scrapbook_about;

  /// Date idea library: thing to do number 1 on the "Scrapbook" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Gather photos and tickets'**
  String get planning_dateIdea_scrapbook_activity1;

  /// Date idea library: thing to do number 2 on the "Scrapbook" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Write a line under each'**
  String get planning_dateIdea_scrapbook_activity2;

  /// Date idea library: thing to do number 3 on the "Scrapbook" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Decorate the pages'**
  String get planning_dateIdea_scrapbook_activity3;

  /// Date idea library: thing to do number 4 on the "Scrapbook" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Leave the last pages blank for later'**
  String get planning_dateIdea_scrapbook_activity4;

  /// Date idea library: the name of the "DIY gift" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'DIY gift'**
  String get planning_dateIdea_diy_gift_title;

  /// Date idea library: a sentence or two saying what the "DIY gift" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Make a small gift for someone you both love. Making it together is a gift in itself.'**
  String get planning_dateIdea_diy_gift_about;

  /// Date idea library: thing to do number 1 on the "DIY gift" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick someone to surprise'**
  String get planning_dateIdea_diy_gift_activity1;

  /// Date idea library: thing to do number 2 on the "DIY gift" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose something easy to make'**
  String get planning_dateIdea_diy_gift_activity2;

  /// Date idea library: thing to do number 3 on the "DIY gift" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Write a card together'**
  String get planning_dateIdea_diy_gift_activity3;

  /// Date idea library: thing to do number 4 on the "DIY gift" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Hide it until the day'**
  String get planning_dateIdea_diy_gift_activity4;

  /// Date idea library: the name of the "Learn an instrument" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Learn an instrument'**
  String get planning_dateIdea_learn_an_instrument_title;

  /// Date idea library: a sentence or two saying what the "Learn an instrument" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Pick up a guitar, keyboard or drum and learn a simple song together. Learning from scratch is easier when you are not alone.'**
  String get planning_dateIdea_learn_an_instrument_about;

  /// Date idea library: thing to do number 1 on the "Learn an instrument" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find a beginner tutorial'**
  String get planning_dateIdea_learn_an_instrument_activity1;

  /// Date idea library: thing to do number 2 on the "Learn an instrument" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Learn one simple song'**
  String get planning_dateIdea_learn_an_instrument_activity2;

  /// Date idea library: thing to do number 3 on the "Learn an instrument" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take turns playing and singing'**
  String get planning_dateIdea_learn_an_instrument_activity3;

  /// Date idea library: thing to do number 4 on the "Learn an instrument" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Play it for a friend later'**
  String get planning_dateIdea_learn_an_instrument_activity4;

  /// Date idea library: the name of the "Make a short film" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Make a short film'**
  String get planning_dateIdea_make_a_short_film_title;

  /// Date idea library: a sentence or two saying what the "Make a short film" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Film a little story on your phones. Planning and acting it together is a lot of fun.'**
  String get planning_dateIdea_make_a_short_film_about;

  /// Date idea library: thing to do number 1 on the "Make a short film" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Write a short story with a twist'**
  String get planning_dateIdea_make_a_short_film_activity1;

  /// Date idea library: thing to do number 2 on the "Make a short film" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Assign roles'**
  String get planning_dateIdea_make_a_short_film_activity2;

  /// Date idea library: thing to do number 3 on the "Make a short film" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Film in a few takes'**
  String get planning_dateIdea_make_a_short_film_activity3;

  /// Date idea library: thing to do number 4 on the "Make a short film" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Watch it with popcorn'**
  String get planning_dateIdea_make_a_short_film_activity4;

  /// Date idea library: the name of the "Sketch each other" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Sketch each other'**
  String get planning_dateIdea_sketch_each_other_title;

  /// Date idea library: a sentence or two saying what the "Sketch each other" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Draw each other\'s portraits, however they turn out. Looking carefully at someone is a kind of care.'**
  String get planning_dateIdea_sketch_each_other_about;

  /// Date idea library: thing to do number 1 on the "Sketch each other" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Sit facing each other'**
  String get planning_dateIdea_sketch_each_other_activity1;

  /// Date idea library: thing to do number 2 on the "Sketch each other" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Draw for ten minutes'**
  String get planning_dateIdea_sketch_each_other_activity2;

  /// Date idea library: thing to do number 3 on the "Sketch each other" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Swap and compare'**
  String get planning_dateIdea_sketch_each_other_activity3;

  /// Date idea library: thing to do number 4 on the "Sketch each other" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Keep the sketches'**
  String get planning_dateIdea_sketch_each_other_activity4;

  /// Date idea library: the name of the "Bead making" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Bead making'**
  String get planning_dateIdea_bead_making_title;

  /// Date idea library: a sentence or two saying what the "Bead making" date idea is.
  ///
  /// In en, this message translates to:
  /// **'String beads into bracelets or necklaces for each other. Small hands-on work lets you chat without pressure.'**
  String get planning_dateIdea_bead_making_about;

  /// Date idea library: thing to do number 1 on the "Bead making" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose colours for each other'**
  String get planning_dateIdea_bead_making_activity1;

  /// Date idea library: thing to do number 2 on the "Bead making" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a meaning for each colour'**
  String get planning_dateIdea_bead_making_activity2;

  /// Date idea library: thing to do number 3 on the "Bead making" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Swap the finished pieces'**
  String get planning_dateIdea_bead_making_activity3;

  /// Date idea library: thing to do number 4 on the "Bead making" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Wear them out'**
  String get planning_dateIdea_bead_making_activity4;

  /// Date idea library: the name of the "Tie-dye day" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Tie-dye day'**
  String get planning_dateIdea_tie_dye_day_title;

  /// Date idea library: a sentence or two saying what the "Tie-dye day" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Dye old cloth or tops in bright patterns. You will be surprised by how each one turns out.'**
  String get planning_dateIdea_tie_dye_day_about;

  /// Date idea library: thing to do number 1 on the "Tie-dye day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick plain cotton items'**
  String get planning_dateIdea_tie_dye_day_activity1;

  /// Date idea library: thing to do number 2 on the "Tie-dye day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Fold and tie in different ways'**
  String get planning_dateIdea_tie_dye_day_activity2;

  /// Date idea library: thing to do number 3 on the "Tie-dye day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Open them up together'**
  String get planning_dateIdea_tie_dye_day_activity3;

  /// Date idea library: thing to do number 4 on the "Tie-dye day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Hang them to dry'**
  String get planning_dateIdea_tie_dye_day_activity4;

  /// Date idea library: the name of the "Try a new restaurant" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Try a new restaurant'**
  String get planning_dateIdea_try_a_new_restaurant_title;

  /// Date idea library: a sentence or two saying what the "Try a new restaurant" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Pick somewhere neither of you has been and order something you do not usually eat. It is a small adventure over dinner.'**
  String get planning_dateIdea_try_a_new_restaurant_about;

  /// Date idea library: thing to do number 1 on the "Try a new restaurant" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a cuisine you have not tried'**
  String get planning_dateIdea_try_a_new_restaurant_activity1;

  /// Date idea library: thing to do number 2 on the "Try a new restaurant" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Order one dish each to share'**
  String get planning_dateIdea_try_a_new_restaurant_activity2;

  /// Date idea library: thing to do number 3 on the "Try a new restaurant" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Rate the meal out of ten'**
  String get planning_dateIdea_try_a_new_restaurant_activity3;

  /// Date idea library: thing to do number 4 on the "Try a new restaurant" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Decide if you will come back'**
  String get planning_dateIdea_try_a_new_restaurant_activity4;

  /// Date idea library: the name of the "Cook something new together" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Cook something new together'**
  String get planning_dateIdea_cook_something_new_together_title;

  /// Date idea library: a sentence or two saying what the "Cook something new together" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Choose a recipe you have never made and cook it side by side. Sharing the work makes the meal taste better.'**
  String get planning_dateIdea_cook_something_new_together_about;

  /// Date idea library: thing to do number 1 on the "Cook something new together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a recipe and shop for it'**
  String get planning_dateIdea_cook_something_new_together_activity1;

  /// Date idea library: thing to do number 2 on the "Cook something new together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Split the cooking jobs'**
  String get planning_dateIdea_cook_something_new_together_activity2;

  /// Date idea library: thing to do number 3 on the "Cook something new together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Taste as you go'**
  String get planning_dateIdea_cook_something_new_together_activity3;

  /// Date idea library: thing to do number 4 on the "Cook something new together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Eat by candlelight'**
  String get planning_dateIdea_cook_something_new_together_activity4;

  /// Date idea library: the name of the "Street food crawl" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Street food crawl'**
  String get planning_dateIdea_street_food_crawl_title;

  /// Date idea library: a sentence or two saying what the "Street food crawl" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Walk from stall to stall and try a bite at each. It is cheap, tasty and a good way to see your town.'**
  String get planning_dateIdea_street_food_crawl_about;

  /// Date idea library: thing to do number 1 on the "Street food crawl" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set a small budget each'**
  String get planning_dateIdea_street_food_crawl_activity1;

  /// Date idea library: thing to do number 2 on the "Street food crawl" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try something you cannot name'**
  String get planning_dateIdea_street_food_crawl_activity2;

  /// Date idea library: thing to do number 3 on the "Street food crawl" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Rate each stop'**
  String get planning_dateIdea_street_food_crawl_activity3;

  /// Date idea library: thing to do number 4 on the "Street food crawl" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Finish with something sweet'**
  String get planning_dateIdea_street_food_crawl_activity4;

  /// Date idea library: the name of the "Market trip and cook" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Market trip and cook'**
  String get planning_dateIdea_market_trip_and_cook_title;

  /// Date idea library: a sentence or two saying what the "Market trip and cook" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Shop at a local market together, then cook with what you bought. Choosing fresh food together is a pleasure.'**
  String get planning_dateIdea_market_trip_and_cook_about;

  /// Date idea library: thing to do number 1 on the "Market trip and cook" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick three ingredients each'**
  String get planning_dateIdea_market_trip_and_cook_activity1;

  /// Date idea library: thing to do number 2 on the "Market trip and cook" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Haggle together'**
  String get planning_dateIdea_market_trip_and_cook_activity2;

  /// Date idea library: thing to do number 3 on the "Market trip and cook" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Plan the meal on the way home'**
  String get planning_dateIdea_market_trip_and_cook_activity3;

  /// Date idea library: thing to do number 4 on the "Market trip and cook" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Cook and eat it that evening'**
  String get planning_dateIdea_market_trip_and_cook_activity4;

  /// Date idea library: the name of the "Wine tasting" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Wine tasting'**
  String get planning_dateIdea_wine_tasting_title;

  /// Date idea library: a sentence or two saying what the "Wine tasting" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Taste a few wines or juices and talk about what you notice. Slowing down to taste makes the evening feel special.'**
  String get planning_dateIdea_wine_tasting_about;

  /// Date idea library: thing to do number 1 on the "Wine tasting" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick three to try'**
  String get planning_dateIdea_wine_tasting_activity1;

  /// Date idea library: thing to do number 2 on the "Wine tasting" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Describe each flavour'**
  String get planning_dateIdea_wine_tasting_activity2;

  /// Date idea library: thing to do number 3 on the "Wine tasting" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pair them with snacks'**
  String get planning_dateIdea_wine_tasting_activity3;

  /// Date idea library: thing to do number 4 on the "Wine tasting" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a favourite'**
  String get planning_dateIdea_wine_tasting_activity4;

  /// Date idea library: the name of the "Pizza from scratch" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Pizza from scratch'**
  String get planning_dateIdea_pizza_from_scratch_title;

  /// Date idea library: a sentence or two saying what the "Pizza from scratch" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Make dough, roll it out and pile on toppings. Everyone gets exactly the pizza they want.'**
  String get planning_dateIdea_pizza_from_scratch_about;

  /// Date idea library: thing to do number 1 on the "Pizza from scratch" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make the dough together'**
  String get planning_dateIdea_pizza_from_scratch_activity1;

  /// Date idea library: thing to do number 2 on the "Pizza from scratch" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick toppings for each other'**
  String get planning_dateIdea_pizza_from_scratch_activity2;

  /// Date idea library: thing to do number 3 on the "Pizza from scratch" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bake and compare'**
  String get planning_dateIdea_pizza_from_scratch_activity3;

  /// Date idea library: thing to do number 4 on the "Pizza from scratch" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share a slice with a neighbour'**
  String get planning_dateIdea_pizza_from_scratch_activity4;

  /// Date idea library: the name of the "Dessert crawl" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Dessert crawl'**
  String get planning_dateIdea_dessert_crawl_title;

  /// Date idea library: a sentence or two saying what the "Dessert crawl" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Skip dinner and go from one sweet treat to the next. It is playful and a little bit rebellious.'**
  String get planning_dateIdea_dessert_crawl_about;

  /// Date idea library: thing to do number 1 on the "Dessert crawl" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick three sweet places'**
  String get planning_dateIdea_dessert_crawl_activity1;

  /// Date idea library: thing to do number 2 on the "Dessert crawl" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share one dessert at each'**
  String get planning_dateIdea_dessert_crawl_activity2;

  /// Date idea library: thing to do number 3 on the "Dessert crawl" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Rate them'**
  String get planning_dateIdea_dessert_crawl_activity3;

  /// Date idea library: thing to do number 4 on the "Dessert crawl" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose your overall winner'**
  String get planning_dateIdea_dessert_crawl_activity4;

  /// Date idea library: the name of the "Coffee or tea date" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Coffee or tea date'**
  String get planning_dateIdea_coffee_or_tea_date_title;

  /// Date idea library: a sentence or two saying what the "Coffee or tea date" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Pick a cosy cafe and sit with a hot drink for as long as you like. No rush, just time to talk.'**
  String get planning_dateIdea_coffee_or_tea_date_about;

  /// Date idea library: thing to do number 1 on the "Coffee or tea date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a place neither of you knows'**
  String get planning_dateIdea_coffee_or_tea_date_activity1;

  /// Date idea library: thing to do number 2 on the "Coffee or tea date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Order something new'**
  String get planning_dateIdea_coffee_or_tea_date_activity2;

  /// Date idea library: thing to do number 3 on the "Coffee or tea date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Ask each other three questions'**
  String get planning_dateIdea_coffee_or_tea_date_activity3;

  /// Date idea library: thing to do number 4 on the "Coffee or tea date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Leave your phones in your bags'**
  String get planning_dateIdea_coffee_or_tea_date_activity4;

  /// Date idea library: the name of the "Ice cream run" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Ice cream run'**
  String get planning_dateIdea_ice_cream_run_title;

  /// Date idea library: a sentence or two saying what the "Ice cream run" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Walk to your favourite ice cream spot and take your treats somewhere nice. It is cheap, sweet and always a good time.'**
  String get planning_dateIdea_ice_cream_run_about;

  /// Date idea library: thing to do number 1 on the "Ice cream run" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try a flavour you have never tried'**
  String get planning_dateIdea_ice_cream_run_activity1;

  /// Date idea library: thing to do number 2 on the "Ice cream run" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Swap scoops halfway'**
  String get planning_dateIdea_ice_cream_run_activity2;

  /// Date idea library: thing to do number 3 on the "Ice cream run" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find a bench to sit on'**
  String get planning_dateIdea_ice_cream_run_activity3;

  /// Date idea library: thing to do number 4 on the "Ice cream run" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Walk home slowly'**
  String get planning_dateIdea_ice_cream_run_activity4;

  /// Date idea library: the name of the "Backyard cookout" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Backyard cookout'**
  String get planning_dateIdea_backyard_cookout_title;

  /// Date idea library: a sentence or two saying what the "Backyard cookout" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Grill, fry or roast something outside and eat it fresh. Cooking outdoors makes it feel like a party for two.'**
  String get planning_dateIdea_backyard_cookout_about;

  /// Date idea library: thing to do number 1 on the "Backyard cookout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose what to grill'**
  String get planning_dateIdea_backyard_cookout_activity1;

  /// Date idea library: thing to do number 2 on the "Backyard cookout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Prep sides together'**
  String get planning_dateIdea_backyard_cookout_activity2;

  /// Date idea library: thing to do number 3 on the "Backyard cookout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Eat outside as it gets dark'**
  String get planning_dateIdea_backyard_cookout_activity3;

  /// Date idea library: thing to do number 4 on the "Backyard cookout" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share the cleanup'**
  String get planning_dateIdea_backyard_cookout_activity4;

  /// Date idea library: the name of the "Brunch date" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Brunch date'**
  String get planning_dateIdea_brunch_date_title;

  /// Date idea library: a sentence or two saying what the "Brunch date" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Meet late morning for a long, relaxed meal. It is a nice middle ground between breakfast and lunch.'**
  String get planning_dateIdea_brunch_date_about;

  /// Date idea library: thing to do number 1 on the "Brunch date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a spot with a good menu'**
  String get planning_dateIdea_brunch_date_activity1;

  /// Date idea library: thing to do number 2 on the "Brunch date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Order to share'**
  String get planning_dateIdea_brunch_date_activity2;

  /// Date idea library: thing to do number 3 on the "Brunch date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Linger over a second drink'**
  String get planning_dateIdea_brunch_date_activity3;

  /// Date idea library: thing to do number 4 on the "Brunch date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take a walk afterwards'**
  String get planning_dateIdea_brunch_date_activity4;

  /// Date idea library: the name of the "Cooking class" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Cooking class'**
  String get planning_dateIdea_cooking_class_title;

  /// Date idea library: a sentence or two saying what the "Cooking class" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Join a class and learn a new dish from a cook. You leave with a new skill and a full stomach.'**
  String get planning_dateIdea_cooking_class_about;

  /// Date idea library: thing to do number 1 on the "Cooking class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a dish from another culture'**
  String get planning_dateIdea_cooking_class_activity1;

  /// Date idea library: thing to do number 2 on the "Cooking class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Work as a team'**
  String get planning_dateIdea_cooking_class_activity2;

  /// Date idea library: thing to do number 3 on the "Cooking class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Taste each other\'s work'**
  String get planning_dateIdea_cooking_class_activity3;

  /// Date idea library: thing to do number 4 on the "Cooking class" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Cook it again at home'**
  String get planning_dateIdea_cooking_class_activity4;

  /// Date idea library: the name of the "Cook each other's favourite" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Cook each other\'s favourite'**
  String get planning_dateIdea_cook_each_others_favourite_title;

  /// Date idea library: a sentence or two saying what the "Cook each other's favourite" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Each of you cooks the dish the other loves most. It shows you pay attention to what matters to them.'**
  String get planning_dateIdea_cook_each_others_favourite_about;

  /// Date idea library: thing to do number 1 on the "Cook each other's favourite" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Ask for the recipe and the story'**
  String get planning_dateIdea_cook_each_others_favourite_activity1;

  /// Date idea library: thing to do number 2 on the "Cook each other's favourite" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Cook in the same kitchen'**
  String get planning_dateIdea_cook_each_others_favourite_activity2;

  /// Date idea library: thing to do number 3 on the "Cook each other's favourite" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Serve each other'**
  String get planning_dateIdea_cook_each_others_favourite_activity3;

  /// Date idea library: thing to do number 4 on the "Cook each other's favourite" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Say what you liked best'**
  String get planning_dateIdea_cook_each_others_favourite_activity4;

  /// Date idea library: the name of the "Fresh juice taste test" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Fresh juice taste test'**
  String get planning_dateIdea_fresh_juice_taste_test_title;

  /// Date idea library: a sentence or two saying what the "Fresh juice taste test" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Blend or squeeze different fruits and try combinations. It is healthy, colourful and easy.'**
  String get planning_dateIdea_fresh_juice_taste_test_about;

  /// Date idea library: thing to do number 1 on the "Fresh juice taste test" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Buy five fruits you like'**
  String get planning_dateIdea_fresh_juice_taste_test_activity1;

  /// Date idea library: thing to do number 2 on the "Fresh juice taste test" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Mix new combinations'**
  String get planning_dateIdea_fresh_juice_taste_test_activity2;

  /// Date idea library: thing to do number 3 on the "Fresh juice taste test" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Name each one'**
  String get planning_dateIdea_fresh_juice_taste_test_activity3;

  /// Date idea library: thing to do number 4 on the "Fresh juice taste test" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Vote for the best'**
  String get planning_dateIdea_fresh_juice_taste_test_activity4;

  /// Date idea library: the name of the "Museum visit" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Museum visit'**
  String get planning_dateIdea_museum_visit_title;

  /// Date idea library: a sentence or two saying what the "Museum visit" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Spend an afternoon looking at things from the past. You will find something to talk about in every room.'**
  String get planning_dateIdea_museum_visit_about;

  /// Date idea library: thing to do number 1 on the "Museum visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a museum neither of you has visited'**
  String get planning_dateIdea_museum_visit_activity1;

  /// Date idea library: thing to do number 2 on the "Museum visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose one favourite piece each'**
  String get planning_dateIdea_museum_visit_activity2;

  /// Date idea library: thing to do number 3 on the "Museum visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Guess the story behind an object'**
  String get planning_dateIdea_museum_visit_activity3;

  /// Date idea library: thing to do number 4 on the "Museum visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Have a snack afterwards'**
  String get planning_dateIdea_museum_visit_activity4;

  /// Date idea library: the name of the "Art gallery" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Art gallery'**
  String get planning_dateIdea_art_gallery_title;

  /// Date idea library: a sentence or two saying what the "Art gallery" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Walk through a gallery and say what you see in each piece. You will learn how the other thinks.'**
  String get planning_dateIdea_art_gallery_about;

  /// Date idea library: thing to do number 1 on the "Art gallery" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a piece you both like'**
  String get planning_dateIdea_art_gallery_activity1;

  /// Date idea library: thing to do number 2 on the "Art gallery" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick one you both dislike'**
  String get planning_dateIdea_art_gallery_activity2;

  /// Date idea library: thing to do number 3 on the "Art gallery" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Guess what the artist meant'**
  String get planning_dateIdea_art_gallery_activity3;

  /// Date idea library: thing to do number 4 on the "Art gallery" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Buy a small print'**
  String get planning_dateIdea_art_gallery_activity4;

  /// Date idea library: the name of the "Live music" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Live music'**
  String get planning_dateIdea_live_music_title;

  /// Date idea library: a sentence or two saying what the "Live music" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Go and hear a band, a singer or a choir in person. Sharing a live moment is hard to beat.'**
  String get planning_dateIdea_live_music_about;

  /// Date idea library: thing to do number 1 on the "Live music" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find a local show'**
  String get planning_dateIdea_live_music_activity1;

  /// Date idea library: thing to do number 2 on the "Live music" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Arrive early for a good spot'**
  String get planning_dateIdea_live_music_activity2;

  /// Date idea library: thing to do number 3 on the "Live music" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Sing along to what you know'**
  String get planning_dateIdea_live_music_activity3;

  /// Date idea library: thing to do number 4 on the "Live music" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Talk about your favourite song after'**
  String get planning_dateIdea_live_music_activity4;

  /// Date idea library: the name of the "Theatre show" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Theatre show'**
  String get planning_dateIdea_theatre_show_title;

  /// Date idea library: a sentence or two saying what the "Theatre show" date idea is.
  ///
  /// In en, this message translates to:
  /// **'See a play, a musical or a dance performance. Dressing up and watching a story live feels like an occasion.'**
  String get planning_dateIdea_theatre_show_about;

  /// Date idea library: thing to do number 1 on the "Theatre show" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a show that suits you both'**
  String get planning_dateIdea_theatre_show_activity1;

  /// Date idea library: thing to do number 2 on the "Theatre show" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Dress up a little'**
  String get planning_dateIdea_theatre_show_activity2;

  /// Date idea library: thing to do number 3 on the "Theatre show" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share a snack at the interval'**
  String get planning_dateIdea_theatre_show_activity3;

  /// Date idea library: thing to do number 4 on the "Theatre show" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Discuss the characters after'**
  String get planning_dateIdea_theatre_show_activity4;

  /// Date idea library: the name of the "History walk" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'History walk'**
  String get planning_dateIdea_history_walk_title;

  /// Date idea library: a sentence or two saying what the "History walk" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Walk through the old part of your town and read its stories. You will see familiar places in a new way.'**
  String get planning_dateIdea_history_walk_about;

  /// Date idea library: thing to do number 1 on the "History walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find a map or a guide online'**
  String get planning_dateIdea_history_walk_activity1;

  /// Date idea library: thing to do number 2 on the "History walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stop at each old building'**
  String get planning_dateIdea_history_walk_activity2;

  /// Date idea library: thing to do number 3 on the "History walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take a photo at every stop'**
  String get planning_dateIdea_history_walk_activity3;

  /// Date idea library: thing to do number 4 on the "History walk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Look up one story more afterwards'**
  String get planning_dateIdea_history_walk_activity4;

  /// Date idea library: the name of the "Bookshop browse" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Bookshop browse'**
  String get planning_dateIdea_bookshop_browse_title;

  /// Date idea library: a sentence or two saying what the "Bookshop browse" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Wander through a bookshop and choose a book for each other. A gift of a book says you know them.'**
  String get planning_dateIdea_bookshop_browse_about;

  /// Date idea library: thing to do number 1 on the "Bookshop browse" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set a small budget'**
  String get planning_dateIdea_bookshop_browse_activity1;

  /// Date idea library: thing to do number 2 on the "Bookshop browse" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a book for each other'**
  String get planning_dateIdea_bookshop_browse_activity2;

  /// Date idea library: thing to do number 3 on the "Bookshop browse" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Read the first page aloud'**
  String get planning_dateIdea_bookshop_browse_activity3;

  /// Date idea library: thing to do number 4 on the "Bookshop browse" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Have a drink after'**
  String get planning_dateIdea_bookshop_browse_activity4;

  /// Date idea library: the name of the "Learn a language" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Learn a language'**
  String get planning_dateIdea_learn_a_language_title;

  /// Date idea library: a sentence or two saying what the "Learn a language" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Learn a few phrases in a language you both want to learn. You get to practise on each other.'**
  String get planning_dateIdea_learn_a_language_about;

  /// Date idea library: thing to do number 1 on the "Learn a language" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a language'**
  String get planning_dateIdea_learn_a_language_activity1;

  /// Date idea library: thing to do number 2 on the "Learn a language" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Learn ten useful words'**
  String get planning_dateIdea_learn_a_language_activity2;

  /// Date idea library: thing to do number 3 on the "Learn a language" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Quiz each other'**
  String get planning_dateIdea_learn_a_language_activity3;

  /// Date idea library: thing to do number 4 on the "Learn a language" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Use them all week'**
  String get planning_dateIdea_learn_a_language_activity4;

  /// Date idea library: the name of the "Documentary night" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Documentary night'**
  String get planning_dateIdea_documentary_night_title;

  /// Date idea library: a sentence or two saying what the "Documentary night" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Watch a documentary on a topic you know little about. You will have plenty to talk about afterwards.'**
  String get planning_dateIdea_documentary_night_about;

  /// Date idea library: thing to do number 1 on the "Documentary night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take turns choosing the topic'**
  String get planning_dateIdea_documentary_night_activity1;

  /// Date idea library: thing to do number 2 on the "Documentary night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pause to share what surprised you'**
  String get planning_dateIdea_documentary_night_activity2;

  /// Date idea library: thing to do number 3 on the "Documentary night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Look up one thing it mentioned'**
  String get planning_dateIdea_documentary_night_activity3;

  /// Date idea library: thing to do number 4 on the "Documentary night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Decide what to watch next'**
  String get planning_dateIdea_documentary_night_activity4;

  /// Date idea library: the name of the "Open mic night" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Open mic night'**
  String get planning_dateIdea_open_mic_night_title;

  /// Date idea library: a sentence or two saying what the "Open mic night" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Go to an open mic and listen to local talent. It is lively and cheap, and anything can happen.'**
  String get planning_dateIdea_open_mic_night_about;

  /// Date idea library: thing to do number 1 on the "Open mic night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find a venue near you'**
  String get planning_dateIdea_open_mic_night_activity1;

  /// Date idea library: thing to do number 2 on the "Open mic night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a favourite act'**
  String get planning_dateIdea_open_mic_night_activity2;

  /// Date idea library: thing to do number 3 on the "Open mic night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Cheer loudly'**
  String get planning_dateIdea_open_mic_night_activity3;

  /// Date idea library: thing to do number 4 on the "Open mic night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Dare each other to perform'**
  String get planning_dateIdea_open_mic_night_activity4;

  /// Date idea library: the name of the "Local festival" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Local festival'**
  String get planning_dateIdea_local_festival_title;

  /// Date idea library: a sentence or two saying what the "Local festival" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Visit a festival, fair or parade in your area. Joining in with a crowd makes you feel part of something.'**
  String get planning_dateIdea_local_festival_about;

  /// Date idea library: thing to do number 1 on the "Local festival" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Look up what is on this month'**
  String get planning_dateIdea_local_festival_activity1;

  /// Date idea library: thing to do number 2 on the "Local festival" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try the festival food'**
  String get planning_dateIdea_local_festival_activity2;

  /// Date idea library: thing to do number 3 on the "Local festival" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Dance a little'**
  String get planning_dateIdea_local_festival_activity3;

  /// Date idea library: thing to do number 4 on the "Local festival" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take a group photo'**
  String get planning_dateIdea_local_festival_activity4;

  /// Date idea library: the name of the "Heritage site visit" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Heritage site visit'**
  String get planning_dateIdea_heritage_site_visit_title;

  /// Date idea library: a sentence or two saying what the "Heritage site visit" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Visit a historic place, castle or monument near you. Understanding where you come from adds depth to your day.'**
  String get planning_dateIdea_heritage_site_visit_about;

  /// Date idea library: thing to do number 1 on the "Heritage site visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Read a short history before you go'**
  String get planning_dateIdea_heritage_site_visit_activity1;

  /// Date idea library: thing to do number 2 on the "Heritage site visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Join a guided tour if there is one'**
  String get planning_dateIdea_heritage_site_visit_activity2;

  /// Date idea library: thing to do number 3 on the "Heritage site visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take a photo at the entrance'**
  String get planning_dateIdea_heritage_site_visit_activity3;

  /// Date idea library: thing to do number 4 on the "Heritage site visit" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Talk about what you learned'**
  String get planning_dateIdea_heritage_site_visit_activity4;

  /// Date idea library: the name of the "Library afternoon" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Library afternoon'**
  String get planning_dateIdea_library_afternoon_title;

  /// Date idea library: a sentence or two saying what the "Library afternoon" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Spend a quiet afternoon among the shelves and pick something new. It is free and calming.'**
  String get planning_dateIdea_library_afternoon_about;

  /// Date idea library: thing to do number 1 on the "Library afternoon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a book for each other'**
  String get planning_dateIdea_library_afternoon_activity1;

  /// Date idea library: thing to do number 2 on the "Library afternoon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Read side by side'**
  String get planning_dateIdea_library_afternoon_activity2;

  /// Date idea library: thing to do number 3 on the "Library afternoon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find a topic neither of you knows'**
  String get planning_dateIdea_library_afternoon_activity3;

  /// Date idea library: thing to do number 4 on the "Library afternoon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Borrow something to read together'**
  String get planning_dateIdea_library_afternoon_activity4;

  /// Date idea library: the name of the "Attend a talk" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Attend a talk'**
  String get planning_dateIdea_attend_a_talk_title;

  /// Date idea library: a sentence or two saying what the "Attend a talk" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Go to a free talk, lecture or workshop on a topic that interests you. Learning together gives you new things to share.'**
  String get planning_dateIdea_attend_a_talk_about;

  /// Date idea library: thing to do number 1 on the "Attend a talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Look up local events'**
  String get planning_dateIdea_attend_a_talk_activity1;

  /// Date idea library: thing to do number 2 on the "Attend a talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a topic you do not know'**
  String get planning_dateIdea_attend_a_talk_activity2;

  /// Date idea library: thing to do number 3 on the "Attend a talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Ask one question'**
  String get planning_dateIdea_attend_a_talk_activity3;

  /// Date idea library: thing to do number 4 on the "Attend a talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Chat about it over a drink'**
  String get planning_dateIdea_attend_a_talk_activity4;

  /// Date idea library: the name of the "Spa day" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Spa day'**
  String get planning_dateIdea_spa_day_title;

  /// Date idea library: a sentence or two saying what the "Spa day" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Spend a day being pampered at a spa or salon. Rest and care for each other recharges you both.'**
  String get planning_dateIdea_spa_day_about;

  /// Date idea library: thing to do number 1 on the "Spa day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Book a massage or facial'**
  String get planning_dateIdea_spa_day_activity1;

  /// Date idea library: thing to do number 2 on the "Spa day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Soak in the pool or sauna'**
  String get planning_dateIdea_spa_day_activity2;

  /// Date idea library: thing to do number 3 on the "Spa day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Wear your comfiest clothes'**
  String get planning_dateIdea_spa_day_activity3;

  /// Date idea library: thing to do number 4 on the "Spa day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stay for lunch afterwards'**
  String get planning_dateIdea_spa_day_activity4;

  /// Date idea library: the name of the "Home spa night" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Home spa night'**
  String get planning_dateIdea_home_spa_night_title;

  /// Date idea library: a sentence or two saying what the "Home spa night" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Turn your bathroom into a spa for the evening. It is cheap, easy and it feels indulgent.'**
  String get planning_dateIdea_home_spa_night_about;

  /// Date idea library: thing to do number 1 on the "Home spa night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make a face mask from kitchen items'**
  String get planning_dateIdea_home_spa_night_activity1;

  /// Date idea library: thing to do number 2 on the "Home spa night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Light candles and play soft music'**
  String get planning_dateIdea_home_spa_night_activity2;

  /// Date idea library: thing to do number 3 on the "Home spa night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Soak your feet in warm water'**
  String get planning_dateIdea_home_spa_night_activity3;

  /// Date idea library: thing to do number 4 on the "Home spa night" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Drink herbal tea'**
  String get planning_dateIdea_home_spa_night_activity4;

  /// Date idea library: the name of the "Foot massage swap" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Foot massage swap'**
  String get planning_dateIdea_foot_massage_swap_title;

  /// Date idea library: a sentence or two saying what the "Foot massage swap" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Give each other a gentle foot or hand massage. Caring touch helps both of you unwind.'**
  String get planning_dateIdea_foot_massage_swap_about;

  /// Date idea library: thing to do number 1 on the "Foot massage swap" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Warm some oil or lotion'**
  String get planning_dateIdea_foot_massage_swap_activity1;

  /// Date idea library: thing to do number 2 on the "Foot massage swap" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Massage for ten minutes each'**
  String get planning_dateIdea_foot_massage_swap_activity2;

  /// Date idea library: thing to do number 3 on the "Foot massage swap" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Ask what feels good'**
  String get planning_dateIdea_foot_massage_swap_activity3;

  /// Date idea library: thing to do number 4 on the "Foot massage swap" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Finish with a warm drink'**
  String get planning_dateIdea_foot_massage_swap_activity4;

  /// Date idea library: the name of the "Meditate together" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Meditate together'**
  String get planning_dateIdea_meditate_together_title;

  /// Date idea library: a sentence or two saying what the "Meditate together" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Sit still and breathe side by side for a few minutes. Doing nothing together is better than it sounds.'**
  String get planning_dateIdea_meditate_together_about;

  /// Date idea library: thing to do number 1 on the "Meditate together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a short guided session'**
  String get planning_dateIdea_meditate_together_activity1;

  /// Date idea library: thing to do number 2 on the "Meditate together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Sit comfortably facing each other'**
  String get planning_dateIdea_meditate_together_activity2;

  /// Date idea library: thing to do number 3 on the "Meditate together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Breathe slowly together'**
  String get planning_dateIdea_meditate_together_activity3;

  /// Date idea library: thing to do number 4 on the "Meditate together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share how you feel afterwards'**
  String get planning_dateIdea_meditate_together_activity4;

  /// Date idea library: the name of the "Nap date" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Nap date'**
  String get planning_dateIdea_nap_date_title;

  /// Date idea library: a sentence or two saying what the "Nap date" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Plan an afternoon nap together. Good rest is underrated, and it is nicer shared.'**
  String get planning_dateIdea_nap_date_about;

  /// Date idea library: thing to do number 1 on the "Nap date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Close the curtains'**
  String get planning_dateIdea_nap_date_activity1;

  /// Date idea library: thing to do number 2 on the "Nap date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Put your phones on silent'**
  String get planning_dateIdea_nap_date_activity2;

  /// Date idea library: thing to do number 3 on the "Nap date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set a thirty minute alarm'**
  String get planning_dateIdea_nap_date_activity3;

  /// Date idea library: thing to do number 4 on the "Nap date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Wake up with a cold drink'**
  String get planning_dateIdea_nap_date_activity4;

  /// Date idea library: the name of the "Lazy Sunday" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Lazy Sunday'**
  String get planning_dateIdea_lazy_sunday_title;

  /// Date idea library: a sentence or two saying what the "Lazy Sunday" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Make no plans and go at your own pace all day. It lets you both slow down after a busy week.'**
  String get planning_dateIdea_lazy_sunday_about;

  /// Date idea library: thing to do number 1 on the "Lazy Sunday" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Sleep in'**
  String get planning_dateIdea_lazy_sunday_activity1;

  /// Date idea library: thing to do number 2 on the "Lazy Sunday" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make a late breakfast'**
  String get planning_dateIdea_lazy_sunday_activity2;

  /// Date idea library: thing to do number 3 on the "Lazy Sunday" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a film for the afternoon'**
  String get planning_dateIdea_lazy_sunday_activity3;

  /// Date idea library: thing to do number 4 on the "Lazy Sunday" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stay in your comfy clothes'**
  String get planning_dateIdea_lazy_sunday_activity4;

  /// Date idea library: the name of the "Hammock afternoon" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Hammock afternoon'**
  String get planning_dateIdea_hammock_afternoon_title;

  /// Date idea library: a sentence or two saying what the "Hammock afternoon" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Hang a hammock or lay out a mat in the shade and rest. Gentle breeze, good company, nothing to do.'**
  String get planning_dateIdea_hammock_afternoon_about;

  /// Date idea library: thing to do number 1 on the "Hammock afternoon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find a shady spot'**
  String get planning_dateIdea_hammock_afternoon_activity1;

  /// Date idea library: thing to do number 2 on the "Hammock afternoon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring a cold drink'**
  String get planning_dateIdea_hammock_afternoon_activity2;

  /// Date idea library: thing to do number 3 on the "Hammock afternoon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Listen to the leaves'**
  String get planning_dateIdea_hammock_afternoon_activity3;

  /// Date idea library: thing to do number 4 on the "Hammock afternoon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Talk about nothing in particular'**
  String get planning_dateIdea_hammock_afternoon_activity4;

  /// Date idea library: the name of the "Tea and talk" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Tea and talk'**
  String get planning_dateIdea_tea_and_talk_title;

  /// Date idea library: a sentence or two saying what the "Tea and talk" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Make a pot of tea and have a long, slow conversation. It is a simple way to really catch up.'**
  String get planning_dateIdea_tea_and_talk_about;

  /// Date idea library: thing to do number 1 on the "Tea and talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Brew something you both like'**
  String get planning_dateIdea_tea_and_talk_activity1;

  /// Date idea library: thing to do number 2 on the "Tea and talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Ask about the best part of your week'**
  String get planning_dateIdea_tea_and_talk_activity2;

  /// Date idea library: thing to do number 3 on the "Tea and talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Ask about the hardest part'**
  String get planning_dateIdea_tea_and_talk_activity3;

  /// Date idea library: thing to do number 4 on the "Tea and talk" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Listen without fixing'**
  String get planning_dateIdea_tea_and_talk_activity4;

  /// Date idea library: the name of the "Gratitude evening" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Gratitude evening'**
  String get planning_dateIdea_gratitude_evening_title;

  /// Date idea library: a sentence or two saying what the "Gratitude evening" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Take turns saying what you are thankful for about each other and your life. It reminds you why you chose each other.'**
  String get planning_dateIdea_gratitude_evening_about;

  /// Date idea library: thing to do number 1 on the "Gratitude evening" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Write three things each'**
  String get planning_dateIdea_gratitude_evening_activity1;

  /// Date idea library: thing to do number 2 on the "Gratitude evening" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Read them out loud'**
  String get planning_dateIdea_gratitude_evening_activity2;

  /// Date idea library: thing to do number 3 on the "Gratitude evening" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Add a few more'**
  String get planning_dateIdea_gratitude_evening_activity3;

  /// Date idea library: thing to do number 4 on the "Gratitude evening" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Keep the notes in a jar'**
  String get planning_dateIdea_gratitude_evening_activity4;

  /// Date idea library: the name of the "Phone-free evening" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Phone-free evening'**
  String get planning_dateIdea_phone_free_evening_title;

  /// Date idea library: a sentence or two saying what the "Phone-free evening" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Switch off your phones for the whole evening. Full attention from each other is rare, and it feels good.'**
  String get planning_dateIdea_phone_free_evening_about;

  /// Date idea library: thing to do number 1 on the "Phone-free evening" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Put phones in another room'**
  String get planning_dateIdea_phone_free_evening_activity1;

  /// Date idea library: thing to do number 2 on the "Phone-free evening" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Cook or play a game'**
  String get planning_dateIdea_phone_free_evening_activity2;

  /// Date idea library: thing to do number 3 on the "Phone-free evening" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Light a candle'**
  String get planning_dateIdea_phone_free_evening_activity3;

  /// Date idea library: thing to do number 4 on the "Phone-free evening" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Notice how different it feels'**
  String get planning_dateIdea_phone_free_evening_activity4;

  /// Date idea library: the name of the "Pool day" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Pool day'**
  String get planning_dateIdea_pool_day_title;

  /// Date idea library: a sentence or two saying what the "Pool day" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Spend an afternoon lounging by a pool. Cool water and no plans make for an easy day.'**
  String get planning_dateIdea_pool_day_about;

  /// Date idea library: thing to do number 1 on the "Pool day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring a book and sunscreen'**
  String get planning_dateIdea_pool_day_activity1;

  /// Date idea library: thing to do number 2 on the "Pool day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Float together for a while'**
  String get planning_dateIdea_pool_day_activity2;

  /// Date idea library: thing to do number 3 on the "Pool day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share a cold snack'**
  String get planning_dateIdea_pool_day_activity3;

  /// Date idea library: thing to do number 4 on the "Pool day" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Race a lap for fun'**
  String get planning_dateIdea_pool_day_activity4;

  /// Date idea library: the name of the "Stretch and breathe" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Stretch and breathe'**
  String get planning_dateIdea_stretch_and_breathe_title;

  /// Date idea library: a sentence or two saying what the "Stretch and breathe" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Do a gentle stretching routine and slow your breathing. Your body will thank you both.'**
  String get planning_dateIdea_stretch_and_breathe_about;

  /// Date idea library: thing to do number 1 on the "Stretch and breathe" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Follow a short video'**
  String get planning_dateIdea_stretch_and_breathe_activity1;

  /// Date idea library: thing to do number 2 on the "Stretch and breathe" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stretch side by side'**
  String get planning_dateIdea_stretch_and_breathe_activity2;

  /// Date idea library: thing to do number 3 on the "Stretch and breathe" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Count breaths together'**
  String get planning_dateIdea_stretch_and_breathe_activity3;

  /// Date idea library: thing to do number 4 on the "Stretch and breathe" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Finish with a glass of water'**
  String get planning_dateIdea_stretch_and_breathe_activity4;

  /// Date idea library: the name of the "Sit by the water" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Sit by the water'**
  String get planning_dateIdea_sit_by_the_water_title;

  /// Date idea library: a sentence or two saying what the "Sit by the water" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Find a quiet spot near a lake, river or the sea and just sit. Water is soothing, and silence feels easy there.'**
  String get planning_dateIdea_sit_by_the_water_about;

  /// Date idea library: thing to do number 1 on the "Sit by the water" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring a blanket and some fruit'**
  String get planning_dateIdea_sit_by_the_water_activity1;

  /// Date idea library: thing to do number 2 on the "Sit by the water" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Watch the water'**
  String get planning_dateIdea_sit_by_the_water_activity2;

  /// Date idea library: thing to do number 3 on the "Sit by the water" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Talk or stay quiet'**
  String get planning_dateIdea_sit_by_the_water_activity3;

  /// Date idea library: thing to do number 4 on the "Sit by the water" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stay until the light changes'**
  String get planning_dateIdea_sit_by_the_water_activity4;

  /// Date idea library: the name of the "Night drive" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Night drive'**
  String get planning_dateIdea_night_drive_title;

  /// Date idea library: a sentence or two saying what the "Night drive" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Drive with the windows down and music on and no plan. Quiet roads at night feel like a secret.'**
  String get planning_dateIdea_night_drive_about;

  /// Date idea library: thing to do number 1 on the "Night drive" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a playlist you both love'**
  String get planning_dateIdea_night_drive_activity1;

  /// Date idea library: thing to do number 2 on the "Night drive" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a safe, quiet route'**
  String get planning_dateIdea_night_drive_activity2;

  /// Date idea library: thing to do number 3 on the "Night drive" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stop for a snack on the way'**
  String get planning_dateIdea_night_drive_activity3;

  /// Date idea library: thing to do number 4 on the "Night drive" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Park somewhere with a view'**
  String get planning_dateIdea_night_drive_activity4;

  /// Date idea library: the name of the "Explore a new town" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Explore a new town'**
  String get planning_dateIdea_explore_a_new_town_title;

  /// Date idea library: a sentence or two saying what the "Explore a new town" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Visit a town or neighbourhood you have never been to. Finding it together makes it your own.'**
  String get planning_dateIdea_explore_a_new_town_about;

  /// Date idea library: thing to do number 1 on the "Explore a new town" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a place within an hour or two'**
  String get planning_dateIdea_explore_a_new_town_activity1;

  /// Date idea library: thing to do number 2 on the "Explore a new town" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Wander without a map for a while'**
  String get planning_dateIdea_explore_a_new_town_activity2;

  /// Date idea library: thing to do number 3 on the "Explore a new town" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Eat at a local spot'**
  String get planning_dateIdea_explore_a_new_town_activity3;

  /// Date idea library: thing to do number 4 on the "Explore a new town" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find one thing to bring home'**
  String get planning_dateIdea_explore_a_new_town_activity4;

  /// Date idea library: the name of the "Weekend getaway" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Weekend getaway'**
  String get planning_dateIdea_weekend_getaway_title;

  /// Date idea library: a sentence or two saying what the "Weekend getaway" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Leave town for a night or two and see somewhere new. A change of scene lets you both really switch off.'**
  String get planning_dateIdea_weekend_getaway_about;

  /// Date idea library: thing to do number 1 on the "Weekend getaway" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a place that suits your budget'**
  String get planning_dateIdea_weekend_getaway_activity1;

  /// Date idea library: thing to do number 2 on the "Weekend getaway" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Plan one thing and leave the rest open'**
  String get planning_dateIdea_weekend_getaway_activity2;

  /// Date idea library: thing to do number 3 on the "Weekend getaway" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Eat a meal you will remember'**
  String get planning_dateIdea_weekend_getaway_activity3;

  /// Date idea library: thing to do number 4 on the "Weekend getaway" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take plenty of photos'**
  String get planning_dateIdea_weekend_getaway_activity4;

  /// Date idea library: the name of the "Hot air balloon" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Hot air balloon'**
  String get planning_dateIdea_hot_air_balloon_title;

  /// Date idea library: a sentence or two saying what the "Hot air balloon" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Float above the countryside at sunrise. It is a bucket list moment you share.'**
  String get planning_dateIdea_hot_air_balloon_about;

  /// Date idea library: thing to do number 1 on the "Hot air balloon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Book a flight on a clear day'**
  String get planning_dateIdea_hot_air_balloon_activity1;

  /// Date idea library: thing to do number 2 on the "Hot air balloon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Dress warmly'**
  String get planning_dateIdea_hot_air_balloon_activity2;

  /// Date idea library: thing to do number 3 on the "Hot air balloon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Hold hands as you rise'**
  String get planning_dateIdea_hot_air_balloon_activity3;

  /// Date idea library: thing to do number 4 on the "Hot air balloon" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Have breakfast after landing'**
  String get planning_dateIdea_hot_air_balloon_activity4;

  /// Date idea library: the name of the "Road trip" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Road trip'**
  String get planning_dateIdea_road_trip_title;

  /// Date idea library: a sentence or two saying what the "Road trip" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Pick a direction, fill the tank and go. The journey is the point.'**
  String get planning_dateIdea_road_trip_about;

  /// Date idea library: thing to do number 1 on the "Road trip" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Make a playlist together'**
  String get planning_dateIdea_road_trip_activity1;

  /// Date idea library: thing to do number 2 on the "Road trip" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pack snacks and water'**
  String get planning_dateIdea_road_trip_activity2;

  /// Date idea library: thing to do number 3 on the "Road trip" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Stop at anything interesting'**
  String get planning_dateIdea_road_trip_activity3;

  /// Date idea library: thing to do number 4 on the "Road trip" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take turns driving and navigating'**
  String get planning_dateIdea_road_trip_activity4;

  /// Date idea library: the name of the "Tourist in your city" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Tourist in your city'**
  String get planning_dateIdea_tourist_in_your_city_title;

  /// Date idea library: a sentence or two saying what the "Tourist in your city" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Spend a day visiting the places visitors go to, in your own town. You will find things you have never noticed.'**
  String get planning_dateIdea_tourist_in_your_city_about;

  /// Date idea library: thing to do number 1 on the "Tourist in your city" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Look up the top sights'**
  String get planning_dateIdea_tourist_in_your_city_activity1;

  /// Date idea library: thing to do number 2 on the "Tourist in your city" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take a photo at each'**
  String get planning_dateIdea_tourist_in_your_city_activity2;

  /// Date idea library: thing to do number 3 on the "Tourist in your city" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Eat like a tourist'**
  String get planning_dateIdea_tourist_in_your_city_activity3;

  /// Date idea library: thing to do number 4 on the "Tourist in your city" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Rate your own city out of ten'**
  String get planning_dateIdea_tourist_in_your_city_activity4;

  /// Date idea library: the name of the "Amusement park" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Amusement park'**
  String get planning_dateIdea_amusement_park_title;

  /// Date idea library: a sentence or two saying what the "Amusement park" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Ride the rides and eat the snacks like kids. Screaming together brings you closer than you would think.'**
  String get planning_dateIdea_amusement_park_about;

  /// Date idea library: thing to do number 1 on the "Amusement park" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick your must-do rides'**
  String get planning_dateIdea_amusement_park_activity1;

  /// Date idea library: thing to do number 2 on the "Amusement park" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Hold hands on the scary one'**
  String get planning_dateIdea_amusement_park_activity2;

  /// Date idea library: thing to do number 3 on the "Amusement park" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share something sweet'**
  String get planning_dateIdea_amusement_park_activity3;

  /// Date idea library: thing to do number 4 on the "Amusement park" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Win a prize at a stall'**
  String get planning_dateIdea_amusement_park_activity4;

  /// Date idea library: the name of the "Boat ride" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Boat ride'**
  String get planning_dateIdea_boat_ride_title;

  /// Date idea library: a sentence or two saying what the "Boat ride" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Take a boat across a lake, river or the sea. Being on the water changes how everything looks.'**
  String get planning_dateIdea_boat_ride_about;

  /// Date idea library: thing to do number 1 on the "Boat ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a short trip'**
  String get planning_dateIdea_boat_ride_activity1;

  /// Date idea library: thing to do number 2 on the "Boat ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring a light jacket'**
  String get planning_dateIdea_boat_ride_activity2;

  /// Date idea library: thing to do number 3 on the "Boat ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Watch the shore drift by'**
  String get planning_dateIdea_boat_ride_activity3;

  /// Date idea library: thing to do number 4 on the "Boat ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Share a snack on deck'**
  String get planning_dateIdea_boat_ride_activity4;

  /// Date idea library: the name of the "Camping" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Camping'**
  String get planning_dateIdea_camping_title;

  /// Date idea library: a sentence or two saying what the "Camping" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Spend a night under canvas or the stars. You will cook, chat and sleep far from the noise.'**
  String get planning_dateIdea_camping_about;

  /// Date idea library: thing to do number 1 on the "Camping" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a safe, quiet site'**
  String get planning_dateIdea_camping_activity1;

  /// Date idea library: thing to do number 2 on the "Camping" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pack food you can cook easily'**
  String get planning_dateIdea_camping_activity2;

  /// Date idea library: thing to do number 3 on the "Camping" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Build a fire if it is allowed'**
  String get planning_dateIdea_camping_activity3;

  /// Date idea library: thing to do number 4 on the "Camping" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Wake up early to see the sunrise'**
  String get planning_dateIdea_camping_activity4;

  /// Date idea library: the name of the "Volunteer together" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Volunteer together'**
  String get planning_dateIdea_volunteer_together_title;

  /// Date idea library: a sentence or two saying what the "Volunteer together" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Give an afternoon to a cause you both care about. Helping others as a pair feels good and shows what you value.'**
  String get planning_dateIdea_volunteer_together_about;

  /// Date idea library: thing to do number 1 on the "Volunteer together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Choose a cause you share'**
  String get planning_dateIdea_volunteer_together_activity1;

  /// Date idea library: thing to do number 2 on the "Volunteer together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Sign up for a short shift'**
  String get planning_dateIdea_volunteer_together_activity2;

  /// Date idea library: thing to do number 3 on the "Volunteer together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Talk about how it felt'**
  String get planning_dateIdea_volunteer_together_activity3;

  /// Date idea library: thing to do number 4 on the "Volunteer together" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Plan to do it again'**
  String get planning_dateIdea_volunteer_together_activity4;

  /// Date idea library: the name of the "Market wander" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Market wander'**
  String get planning_dateIdea_market_wander_title;

  /// Date idea library: a sentence or two saying what the "Market wander" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Stroll through a busy market with no list. Colour, noise and small treasures are everywhere.'**
  String get planning_dateIdea_market_wander_about;

  /// Date idea library: thing to do number 1 on the "Market wander" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Set a small budget each'**
  String get planning_dateIdea_market_wander_activity1;

  /// Date idea library: thing to do number 2 on the "Market wander" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find something for each other'**
  String get planning_dateIdea_market_wander_activity2;

  /// Date idea library: thing to do number 3 on the "Market wander" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Try a snack from a stall'**
  String get planning_dateIdea_market_wander_activity3;

  /// Date idea library: thing to do number 4 on the "Market wander" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bargain together'**
  String get planning_dateIdea_market_wander_activity4;

  /// Date idea library: the name of the "Random bus ride" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Random bus ride'**
  String get planning_dateIdea_random_bus_ride_title;

  /// Date idea library: a sentence or two saying what the "Random bus ride" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Hop on a bus or trotro, ride to the end of the line and see what is there. It costs almost nothing.'**
  String get planning_dateIdea_random_bus_ride_about;

  /// Date idea library: thing to do number 1 on the "Random bus ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a route you have never taken'**
  String get planning_dateIdea_random_bus_ride_activity1;

  /// Date idea library: thing to do number 2 on the "Random bus ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Get off at a stop that looks interesting'**
  String get planning_dateIdea_random_bus_ride_activity2;

  /// Date idea library: thing to do number 3 on the "Random bus ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find somewhere to eat'**
  String get planning_dateIdea_random_bus_ride_activity3;

  /// Date idea library: thing to do number 4 on the "Random bus ride" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Find your way home together'**
  String get planning_dateIdea_random_bus_ride_activity4;

  /// Date idea library: the name of the "Mystery date" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Mystery date'**
  String get planning_dateIdea_mystery_date_title;

  /// Date idea library: a sentence or two saying what the "Mystery date" date idea is.
  ///
  /// In en, this message translates to:
  /// **'One of you plans the whole day and keeps it secret. Trusting each other with the surprise is half the fun.'**
  String get planning_dateIdea_mystery_date_about;

  /// Date idea library: thing to do number 1 on the "Mystery date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick who plans'**
  String get planning_dateIdea_mystery_date_activity1;

  /// Date idea library: thing to do number 2 on the "Mystery date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Give only the time to meet'**
  String get planning_dateIdea_mystery_date_activity2;

  /// Date idea library: thing to do number 3 on the "Mystery date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Dress for anything'**
  String get planning_dateIdea_mystery_date_activity3;

  /// Date idea library: thing to do number 4 on the "Mystery date" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Swap roles next time'**
  String get planning_dateIdea_mystery_date_activity4;

  /// Date idea library: the name of the "Waterfall trip" date idea, shown in the idea list and used as the plan title.
  ///
  /// In en, this message translates to:
  /// **'Waterfall trip'**
  String get planning_dateIdea_waterfall_trip_title;

  /// Date idea library: a sentence or two saying what the "Waterfall trip" date idea is.
  ///
  /// In en, this message translates to:
  /// **'Walk to a waterfall and cool off in the mist. The sound and the green around you refresh you both.'**
  String get planning_dateIdea_waterfall_trip_about;

  /// Date idea library: thing to do number 1 on the "Waterfall trip" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Pick a safe, well-known trail'**
  String get planning_dateIdea_waterfall_trip_activity1;

  /// Date idea library: thing to do number 2 on the "Waterfall trip" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Bring water and a snack'**
  String get planning_dateIdea_waterfall_trip_activity2;

  /// Date idea library: thing to do number 3 on the "Waterfall trip" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Take photos in the spray'**
  String get planning_dateIdea_waterfall_trip_activity3;

  /// Date idea library: thing to do number 4 on the "Waterfall trip" date idea, shown as a bullet.
  ///
  /// In en, this message translates to:
  /// **'Rest and enjoy the sound'**
  String get planning_dateIdea_waterfall_trip_activity4;

  /// Confirm dialog title in a planning category's menu: reset its plan template.
  ///
  /// In en, this message translates to:
  /// **'Reset the template?'**
  String get planning_catScrResetTitle;

  /// Confirm dialog body for resetting a category's template to the built-in one.
  ///
  /// In en, this message translates to:
  /// **'New plans will start from Attune\'s version. Plans you already made are not changed.'**
  String get planning_catScrResetBody;

  /// Confirm button that resets a category's template.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get planning_catScrResetConfirm;

  /// Confirm dialog title for deleting a planning category; name is the category, count is how many plans it holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Delete {name} and its 1 plan?} other{Delete {name} and its {count} plans?}}'**
  String planning_catScrDeleteTitle(String name, int count);

  /// Confirm dialog body for deleting a planning category: it can be restored by support for 30 days.
  ///
  /// In en, this message translates to:
  /// **'You can ask support to restore it within 30 days.'**
  String get planning_catScrDeleteBody;

  /// Confirm button that deletes a planning category.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get planning_catScrDeleteConfirm;

  /// Tooltip and label of the three-dot menu button in a planning category's app bar.
  ///
  /// In en, this message translates to:
  /// **'Category options'**
  String get planning_catScrOptionsTooltip;

  /// Menu item in a category's options that opens its done and archived plans; also the title of that screen.
  ///
  /// In en, this message translates to:
  /// **'Done & archived'**
  String get planning_catScrMenuClosed;

  /// Menu item in a category's options that opens the plan template for editing.
  ///
  /// In en, this message translates to:
  /// **'Edit template'**
  String get planning_catScrMenuEditTemplate;

  /// Menu item in a category's options that opens the sheet to change its name, icon and colour.
  ///
  /// In en, this message translates to:
  /// **'Rename or restyle'**
  String get planning_catScrMenuEdit;

  /// Menu item in a category's options that shows a hidden category on Planning's home again.
  ///
  /// In en, this message translates to:
  /// **'Show on Planning'**
  String get planning_catScrMenuShow;

  /// Menu item in a category's options that hides the category from Planning's home.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get planning_catScrMenuHide;

  /// Menu item in a category's options that resets its template to Attune's version.
  ///
  /// In en, this message translates to:
  /// **'Reset template'**
  String get planning_catScrMenuReset;

  /// Menu item in a category's options that deletes the category.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get planning_catScrMenuDelete;

  /// Tooltip of the add button on the Notes category screen.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get planning_catScrNewNote;

  /// Tooltip of the add button on a planning category screen.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get planning_catScrNewPlan;

  /// Screen reader label while the notes list loads.
  ///
  /// In en, this message translates to:
  /// **'Loading notes'**
  String get planning_catScrLoadingNotes;

  /// Screen reader label while a category's plans load.
  ///
  /// In en, this message translates to:
  /// **'Loading plans'**
  String get planning_catScrLoadingPlans;

  /// Empty state title on the Notes category screen.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get planning_catScrNoNotes;

  /// Empty state title on a planning category screen.
  ///
  /// In en, this message translates to:
  /// **'No plans here yet'**
  String get planning_catScrNoPlans;

  /// Empty state line on the Notes category screen.
  ///
  /// In en, this message translates to:
  /// **'Write something down; you\'ll both see it.'**
  String get planning_catScrNoNotesDetail;

  /// Empty state line on a planning category screen.
  ///
  /// In en, this message translates to:
  /// **'Start a plan and you\'ll both see it here.'**
  String get planning_catScrNoPlansDetail;

  /// Empty state button on the Notes category screen that starts a new note.
  ///
  /// In en, this message translates to:
  /// **'Write one'**
  String get planning_catScrWriteOne;

  /// Empty state button on a planning category screen that starts a new plan.
  ///
  /// In en, this message translates to:
  /// **'Start one'**
  String get planning_catScrStartOne;

  /// Screen reader label while the next page of plans or dates loads.
  ///
  /// In en, this message translates to:
  /// **'Loading more'**
  String get planning_catScrLoadingMore;

  /// Button shown when the next page of a list failed to load; tapping retries.
  ///
  /// In en, this message translates to:
  /// **'Could not load more. Try again'**
  String get planning_catScrLoadMoreFailed;

  /// Empty state on the Done and archived screen.
  ///
  /// In en, this message translates to:
  /// **'Nothing finished yet'**
  String get planning_catScrNothingFinished;

  /// Section title above the pinned plans in a category list.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get planning_catScrPinned;

  /// Part of a plan row's subtitle: how many checklist items are ticked.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String planning_catScrChecklistDone(int done, int total);

  /// Row title and screen title for past date nights in the Date nights category.
  ///
  /// In en, this message translates to:
  /// **'Previous dates'**
  String get planning_catScrPreviousDates;

  /// Reminder card in Date nights for a recent date with nothing written yet; title is the date night's name.
  ///
  /// In en, this message translates to:
  /// **'How was {title}? Add what you loved.'**
  String planning_catScrLovedNudge(String title);

  /// Screen reader label while the date ideas card loads.
  ///
  /// In en, this message translates to:
  /// **'Loading date ideas'**
  String get planning_catScrLoadingDateIdeas;

  /// Button on the date ideas card that picks a random date idea.
  ///
  /// In en, this message translates to:
  /// **'Surprise us'**
  String get planning_catScrSurpriseUs;

  /// Button on the date ideas card that opens the ideas list.
  ///
  /// In en, this message translates to:
  /// **'Browse ideas'**
  String get planning_catScrBrowseIdeas;

  /// Heading of the date ideas card in the Date nights category.
  ///
  /// In en, this message translates to:
  /// **'Ready for a date night?'**
  String get planning_catScrReadyTitle;

  /// Body of the date ideas card in the Date nights category; Surprise us is the button's name.
  ///
  /// In en, this message translates to:
  /// **'Browse ideas and plan one you\'ll both love, or tap Surprise us and we\'ll pick one for you.'**
  String get planning_catScrReadyBody;

  /// Button on the date ideas card when the ideas failed to load; tapping retries.
  ///
  /// In en, this message translates to:
  /// **'Could not load ideas. Try again'**
  String get planning_catScrIdeasRetry;

  /// Privacy note on the date ideas card before any matching likes exist.
  ///
  /// In en, this message translates to:
  /// **'Like ideas as you browse. Your likes stay private until you both like the same one.'**
  String get planning_catScrLikesPrivate;

  /// Screen reader label while the previous dates list loads.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get planning_catScrLoading;

  /// Empty state on the Previous dates screen.
  ///
  /// In en, this message translates to:
  /// **'Date nights you\'ve had will show here.'**
  String get planning_catScrNoDatesYet;

  /// Template guide FAQ, shown at the end of every template guide only to a couple without Plus: the question asking why a new plan started blank.
  ///
  /// In en, this message translates to:
  /// **'Why did my new plan start blank?'**
  String get planning_guidePlusFaqQ;

  /// Template guide FAQ, shown at the end of every template guide only to a couple without Plus: the answer explaining that starting from a template is part of Plus (the paid plan), so the plan started blank. "Use template" is the button label on the New plan sheet.
  ///
  /// In en, this message translates to:
  /// **'Starting a plan from this template is part of Plus, so without Plus a new plan starts blank, and you can tap Use template to see Plus.'**
  String get planning_guidePlusFaqA;

  /// Title of the your own plans template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Your own plans'**
  String get planning_guideOwnPlans_title;

  /// Heading of the note on a plan for the your own plans template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How your own plans work'**
  String get planning_guideOwnPlans_heading;

  /// Title of the part of the your own plans template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your plan'**
  String get planning_guideOwnPlans_blocksTitle;

  /// The one-line note on a plan for the your own plans template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'Add the blocks you need with Insert, in the bar at the bottom of your plan.'**
  String get planning_guideOwnPlans_note;

  /// The "What it's for" text at the top of the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'A plan in a category you made starts blank, and you choose the blocks it needs.'**
  String get planning_guideOwnPlans_about;

  /// Step 1 of "How to use it" in the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap + on the category page and give your plan a title.'**
  String get planning_guideOwnPlans_step1;

  /// Step 2 of "How to use it" in the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Once you are in your plan, tap Insert in the bar at the bottom.'**
  String get planning_guideOwnPlans_step2;

  /// Step 3 of "How to use it" in the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap a block, such as Checklist, Date, Place or Budget, and it goes where your cursor is.'**
  String get planning_guideOwnPlans_step3;

  /// Step 4 of "How to use it" in the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'You can add more blocks as your plan grows.'**
  String get planning_guideOwnPlans_step4;

  /// Step 5 of "How to use it" in the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Come back any time, and your partner can add and change things too.'**
  String get planning_guideOwnPlans_step5;

  /// Tip 1 in the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Start with the one or two blocks you need, and add more later.'**
  String get planning_guideOwnPlans_tip1;

  /// Tip 2 in the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'A countdown counts to one date, so if your plan has more than one date, tap the countdown to pick which one it uses.'**
  String get planning_guideOwnPlans_tip2;

  /// Question 1 in the FAQs of the your own plans template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I make every new plan start with the same blocks?'**
  String get planning_guideOwnPlans_faq1Q;

  /// Answer to the question "Can I make every new plan start with the same blocks?" in the FAQs of the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Edit template in the category\'s menu, and new plans can then start from it.'**
  String get planning_guideOwnPlans_faq1A;

  /// Question 2 in the FAQs of the your own plans template guide.
  ///
  /// In en, this message translates to:
  /// **'Where does a new block go?'**
  String get planning_guideOwnPlans_faq2Q;

  /// Answer to the question "Where does a new block go?" in the FAQs of the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'It goes where your cursor is, and if there is no cursor, it goes after the block you last tapped, or at the end.'**
  String get planning_guideOwnPlans_faq2A;

  /// Question 3 in the FAQs of the your own plans template guide.
  ///
  /// In en, this message translates to:
  /// **'Will a date show on my calendar?'**
  String get planning_guideOwnPlans_faq3Q;

  /// Answer to the question "Will a date show on my calendar?" in the FAQs of the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, a date you set in a Date block shows in the Calendar tab.'**
  String get planning_guideOwnPlans_faq3A;

  /// Question 4 in the FAQs of the your own plans template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I move or delete a block?'**
  String get planning_guideOwnPlans_faq4Q;

  /// Answer to the question "Can I move or delete a block?" in the FAQs of the your own plans template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, open the block\'s menu and tap Move up, Move down or Delete.'**
  String get planning_guideOwnPlans_faq4A;

  /// Title of the date nights template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Date nights'**
  String get planning_guideDateNights_title;

  /// Heading of the note on a plan for the date nights template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How planning a date night works'**
  String get planning_guideDateNights_heading;

  /// Title of the part of the date nights template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your date night plan'**
  String get planning_guideDateNights_blocksTitle;

  /// The one-line note on a plan for the date nights template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'Plan a night out, count down to it, and keep your memories of it.'**
  String get planning_guideDateNights_note;

  /// The "What it's for" text at the top of the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Date nights helps you plan a night out, and afterwards it keeps what you loved and your photos.'**
  String get planning_guideDateNights_about;

  /// Step 1 of "How to use it" in the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you create a date night plan, you are asked \"When\'s the date?\", and if you are not sure yet, you can tap Skip.'**
  String get planning_guideDateNights_step1;

  /// Step 2 of "How to use it" in the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Fill in Where, and then write your plan in The plan.'**
  String get planning_guideDateNights_step2;

  /// Step 3 of "How to use it" in the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'If you have a link for the idea, add it in Idea link.'**
  String get planning_guideDateNights_step3;

  /// Step 4 of "How to use it" in the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add what you expect to spend in Expenses, which starts with Food, Drinks and Transport.'**
  String get planning_guideDateNights_step4;

  /// Step 5 of "How to use it" in the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'After the night, write what you loved and add your photos or videos to Memories.'**
  String get planning_guideDateNights_step5;

  /// Tip 1 in the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'If you are not sure what to do, tap Browse ideas or Surprise us on the Date nights page.'**
  String get planning_guideDateNights_tip1;

  /// Tip 2 in the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add the date as soon as you know it, because the countdown starts then.'**
  String get planning_guideDateNights_tip2;

  /// Tip 3 in the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Write what you loved soon after the night, since small things are easy to forget.'**
  String get planning_guideDateNights_tip3;

  /// Question 1 in the FAQs of the date nights template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I plan a date night before I know the date?'**
  String get planning_guideDateNights_faq1Q;

  /// Answer to the question "Can I plan a date night before I know the date?" in the FAQs of the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Skip when your date night plan asks for the date, and you can add the date later.'**
  String get planning_guideDateNights_faq1A;

  /// Question 2 in the FAQs of the date nights template guide.
  ///
  /// In en, this message translates to:
  /// **'Will the date show on my calendar?'**
  String get planning_guideDateNights_faq2Q;

  /// Answer to the question "Will the date show on my calendar?" in the FAQs of the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, the date in When shows in the Calendar tab.'**
  String get planning_guideDateNights_faq2A;

  /// Question 3 in the FAQs of the date nights template guide.
  ///
  /// In en, this message translates to:
  /// **'Does my date night show on the map?'**
  String get planning_guideDateNights_faq3Q;

  /// Answer to the question "Does my date night show on the map?" in the FAQs of the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, once Where has a place, it shows as a pin on the Map tab, and when you tap the pin, it opens your date night plan.'**
  String get planning_guideDateNights_faq3A;

  /// Question 4 in the FAQs of the date nights template guide.
  ///
  /// In en, this message translates to:
  /// **'Can my partner see the ideas I like?'**
  String get planning_guideDateNights_faq4Q;

  /// Answer to the question "Can my partner see the ideas I like?" in the FAQs of the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'No, your likes are private, and an idea only shows as liked when your partner likes it too.'**
  String get planning_guideDateNights_faq4A;

  /// Question 5 in the FAQs of the date nights template guide.
  ///
  /// In en, this message translates to:
  /// **'What does Surprise us do?'**
  String get planning_guideDateNights_faq5Q;

  /// Answer to the question "What does Surprise us do?" in the FAQs of the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'It picks a date idea at random and skips any idea you planned in the last 30 days, and you can tap Another to pick again.'**
  String get planning_guideDateNights_faq5A;

  /// Question 6 in the FAQs of the date nights template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I add a video to Memories?'**
  String get planning_guideDateNights_faq6Q;

  /// Answer to the question "Can I add a video to Memories?" in the FAQs of the date nights template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Add a video, and a video can be up to 3 minutes long.'**
  String get planning_guideDateNights_faq6A;

  /// Title of the diet template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Diet'**
  String get planning_guideDiet_title;

  /// Heading of the note on a plan for the diet template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How planning your meals works'**
  String get planning_guideDiet_heading;

  /// Title of the part of the diet template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your meal plan'**
  String get planning_guideDiet_blocksTitle;

  /// The one-line note on a plan for the diet template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'Plan your meals for the week and cook at home more often.'**
  String get planning_guideDiet_note;

  /// The "What it's for" text at the top of the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Diet helps you plan your meals for the week, and it also counts how often you cook at home.'**
  String get planning_guideDiet_about;

  /// Step 1 of "How to use it" in the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you create a meal plan, you are asked how many times a week you want to cook at home, and you can pick from 1 to 7.'**
  String get planning_guideDiet_step1;

  /// Step 2 of "How to use it" in the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Fill in the Meal plan table for each day.'**
  String get planning_guideDiet_step2;

  /// Step 3 of "How to use it" in the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add what you need to buy to Shopping.'**
  String get planning_guideDiet_step3;

  /// Step 4 of "How to use it" in the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Each time you cook at home, tap Did it today on Cook at home.'**
  String get planning_guideDiet_step4;

  /// Step 5 of "How to use it" in the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'If you forgot a day, tap Another day and pick it.'**
  String get planning_guideDiet_step5;

  /// Tip 1 in the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Pick a number you can keep, and tap Times a week whenever you want to change it.'**
  String get planning_guideDiet_tip1;

  /// Tip 2 in the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'A new week starts every Monday, and last week does not carry over.'**
  String get planning_guideDiet_tip2;

  /// Question 1 in the FAQs of the diet template guide.
  ///
  /// In en, this message translates to:
  /// **'How many times a week can I choose?'**
  String get planning_guideDiet_faq1Q;

  /// Answer to the question "How many times a week can I choose?" in the FAQs of the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'You can choose from once a week up to 7 times a week.'**
  String get planning_guideDiet_faq1A;

  /// Question 2 in the FAQs of the diet template guide.
  ///
  /// In en, this message translates to:
  /// **'Can my partner mark a day too?'**
  String get planning_guideDiet_faq2Q;

  /// Answer to the question "Can my partner mark a day too?" in the FAQs of the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, you or your partner can tap Did it today, and each day counts once.'**
  String get planning_guideDiet_faq2A;

  /// Question 3 in the FAQs of the diet template guide.
  ///
  /// In en, this message translates to:
  /// **'I forgot to tap yesterday, can I fix it?'**
  String get planning_guideDiet_faq3Q;

  /// Answer to the question "I forgot to tap yesterday, can I fix it?" in the FAQs of the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Another day, and you can pick any of the last 7 days.'**
  String get planning_guideDiet_faq3A;

  /// Question 4 in the FAQs of the diet template guide.
  ///
  /// In en, this message translates to:
  /// **'When does the week start again?'**
  String get planning_guideDiet_faq4Q;

  /// Answer to the question "When does the week start again?" in the FAQs of the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'It starts again every Monday.'**
  String get planning_guideDiet_faq4A;

  /// Question 5 in the FAQs of the diet template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I see how it has been going?'**
  String get planning_guideDiet_faq5Q;

  /// Answer to the question "Can I see how it has been going?" in the FAQs of the diet template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, Progress over time shows each past week as a bar.'**
  String get planning_guideDiet_faq5A;

  /// Title of the events template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get planning_guideEvents_title;

  /// Heading of the note on a plan for the events template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How planning an event works'**
  String get planning_guideEvents_heading;

  /// Title of the part of the events template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your event plan'**
  String get planning_guideEvents_blocksTitle;

  /// The one-line note on a plan for the events template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'Plan a big day, such as a wedding or a birthday, with everything in one place.'**
  String get planning_guideEvents_note;

  /// The "What it's for" text at the top of the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Events is for big days you plan with your partner, and it keeps the date, costs, bookings and guests in one plan.'**
  String get planning_guideEvents_about;

  /// Step 1 of "How to use it" in the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you create an event plan, you pick what you are celebrating, and then you add the day if you know it.'**
  String get planning_guideEvents_step1;

  /// Step 2 of "How to use it" in the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'On the cover, tap the name to rename your event.'**
  String get planning_guideEvents_step2;

  /// Step 3 of "How to use it" in the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add your amounts in Expenses, whose lines start with no amounts.'**
  String get planning_guideEvents_step3;

  /// Step 4 of "How to use it" in the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Work through To book, and tick each thing once it is booked.'**
  String get planning_guideEvents_step4;

  /// Step 5 of "How to use it" in the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add your guests to the Guests table.'**
  String get planning_guideEvents_step5;

  /// Tip 1 in the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Pick the kind when you start, because the To book list and the costs are made for that kind.'**
  String get planning_guideEvents_tip1;

  /// Tip 2 in the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap a count above the guest list, such as Coming, to see just those guests.'**
  String get planning_guideEvents_tip2;

  /// Tip 3 in the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add your caterer, your venue and your other suppliers to Suppliers, so you or your partner can call or text them from your event plan in one tap.'**
  String get planning_guideEvents_tip3;

  /// Question 1 in the FAQs of the events template guide.
  ///
  /// In en, this message translates to:
  /// **'What kinds of event can I pick?'**
  String get planning_guideEvents_faq1Q;

  /// Answer to the question "What kinds of event can I pick?" in the FAQs of the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'You can pick Wedding, Birthday, Anniversary, Engagement, Baby shower, Graduation, Party or Something else.'**
  String get planning_guideEvents_faq1A;

  /// Question 2 in the FAQs of the events template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I change the kind later?'**
  String get planning_guideEvents_faq2Q;

  /// Answer to the question "Can I change the kind later?" in the FAQs of the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap the kind under the name on the cover, and your lists stay as they are.'**
  String get planning_guideEvents_faq2A;

  /// Question 3 in the FAQs of the events template guide.
  ///
  /// In en, this message translates to:
  /// **'Does an anniversary have a guest list?'**
  String get planning_guideEvents_faq3Q;

  /// Answer to the question "Does an anniversary have a guest list?" in the FAQs of the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'No, if you pick Anniversary when you start, your event plan has no Guests table.'**
  String get planning_guideEvents_faq3A;

  /// Question 4 in the FAQs of the events template guide.
  ///
  /// In en, this message translates to:
  /// **'How many guests can I add?'**
  String get planning_guideEvents_faq4Q;

  /// Answer to the question "How many guests can I add?" in the FAQs of the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'You can add up to 500.'**
  String get planning_guideEvents_faq4A;

  /// Question 5 in the FAQs of the events template guide.
  ///
  /// In en, this message translates to:
  /// **'How do I see only the guests who are coming?'**
  String get planning_guideEvents_faq5Q;

  /// Answer to the question "How do I see only the guests who are coming?" in the FAQs of the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap Coming above the list, and tap it again to see everyone.'**
  String get planning_guideEvents_faq5A;

  /// Question 6 in the FAQs of the events template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I skip the questions?'**
  String get planning_guideEvents_faq6Q;

  /// Answer to the question "Can I skip the questions?" in the FAQs of the events template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Skip, and your event plan then starts from the template as it is.'**
  String get planning_guideEvents_faq6A;

  /// Title of the baby template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Baby'**
  String get planning_guideBaby_title;

  /// Heading of the note on a plan for the baby template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How planning for your baby works'**
  String get planning_guideBaby_heading;

  /// Title of the part of the baby template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your baby plan'**
  String get planning_guideBaby_blocksTitle;

  /// The one-line note on a plan for the baby template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'Get ready for your baby together, with the due date, the hospital bag and the nursery in one place.'**
  String get planning_guideBaby_note;

  /// The "What it's for" text at the top of the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Baby is for the months before your baby arrives, and it keeps the due date, what to pack, who to call and the names you like in one plan.'**
  String get planning_guideBaby_about;

  /// Step 1 of "How to use it" in the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you create a baby plan, add the due date if you know it, and the countdown counts to it.'**
  String get planning_guideBaby_step1;

  /// Step 2 of "How to use it" in the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tick off the hospital bag as you pack it, starting with what you need for mum.'**
  String get planning_guideBaby_step2;

  /// Step 3 of "How to use it" in the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add your midwife, your hospital and anyone else you may need to call to Midwife & hospital.'**
  String get planning_guideBaby_step3;

  /// Step 4 of "How to use it" in the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Work through the Nursery list as you get each thing ready.'**
  String get planning_guideBaby_step4;

  /// Step 5 of "How to use it" in the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add names to Names we like, and heart the ones you love.'**
  String get planning_guideBaby_step5;

  /// Tip 1 in the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Pack the hospital bag a few weeks before the due date, so it is ready if your baby comes early.'**
  String get planning_guideBaby_tip1;

  /// Tip 2 in the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Put the hospital and the midwife in first, so you or your partner can call them in one tap when the day comes.'**
  String get planning_guideBaby_tip2;

  /// Question 1 in the FAQs of the baby template guide.
  ///
  /// In en, this message translates to:
  /// **'Can my partner see the names I heart?'**
  String get planning_guideBaby_faq1Q;

  /// Answer to the question "Can my partner see the names I heart?" in the FAQs of the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'No, your hearts are private, and a name shows as loved only when you both heart it.'**
  String get planning_guideBaby_faq1A;

  /// Question 2 in the FAQs of the baby template guide.
  ///
  /// In en, this message translates to:
  /// **'What if the due date changes?'**
  String get planning_guideBaby_faq2Q;

  /// Answer to the question "What if the due date changes?" in the FAQs of the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap the due date and change it, and the countdown changes with it.'**
  String get planning_guideBaby_faq2A;

  /// Question 3 in the FAQs of the baby template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I add things to the hospital bag?'**
  String get planning_guideBaby_faq3Q;

  /// Answer to the question "Can I add things to the hospital bag?" in the FAQs of the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Add item at the bottom of the list, and you can delete the things you do not need.'**
  String get planning_guideBaby_faq3A;

  /// Question 4 in the FAQs of the baby template guide.
  ///
  /// In en, this message translates to:
  /// **'Will the due date show on my calendar?'**
  String get planning_guideBaby_faq4Q;

  /// Answer to the question "Will the due date show on my calendar?" in the FAQs of the baby template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, the due date shows in the Calendar tab.'**
  String get planning_guideBaby_faq4A;

  /// Title of the family template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get planning_guideFamily_title;

  /// Heading of the note on a plan for the family template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How planning for your family works'**
  String get planning_guideFamily_heading;

  /// Title of the part of the family template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your family plan'**
  String get planning_guideFamily_blocksTitle;

  /// The one-line note on a plan for the family template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'Keep track of the kids\' visits, fees and activities, and who to call, in one place.'**
  String get planning_guideFamily_note;

  /// The "What it's for" text at the top of the family template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Family is for running family life together, such as the kids\' appointments, school fees and activities, and the people you call for them.'**
  String get planning_guideFamily_about;

  /// Step 1 of "How to use it" in the family template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap + and give your family plan a title, such as This term.'**
  String get planning_guideFamily_step1;

  /// Step 2 of "How to use it" in the family template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tick off the Kids list as you go, and add each child\'s own things to it.'**
  String get planning_guideFamily_step2;

  /// Step 3 of "How to use it" in the family template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Set the next appointment, such as the doctor or the dentist, and it shows in the Calendar tab.'**
  String get planning_guideFamily_step3;

  /// Step 4 of "How to use it" in the family template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add the school, the doctor, the babysitter and anyone else you call to Who to call.'**
  String get planning_guideFamily_step4;

  /// Tip 1 in the family template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Start a new family plan each term, so each one keeps only what is happening now.'**
  String get planning_guideFamily_tip1;

  /// Tip 2 in the family template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add a contact to a to-do, such as Pay the school fees, so the school is one tap away when you need it.'**
  String get planning_guideFamily_tip2;

  /// Question 1 in the FAQs of the family template guide.
  ///
  /// In en, this message translates to:
  /// **'Can my partner add to it too?'**
  String get planning_guideFamily_faq1Q;

  /// Answer to the question "Can my partner add to it too?" in the FAQs of the family template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, plans are shared, so your partner can add, change or tick things off.'**
  String get planning_guideFamily_faq1A;

  /// Question 2 in the FAQs of the family template guide.
  ///
  /// In en, this message translates to:
  /// **'How do I call someone in Who to call?'**
  String get planning_guideFamily_faq2Q;

  /// Answer to the question "How do I call someone in Who to call?" in the FAQs of the family template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap the call button next to their name, or tap their name to text, email or save them to your phone.'**
  String get planning_guideFamily_faq2A;

  /// Question 3 in the FAQs of the family template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I have more than one appointment?'**
  String get planning_guideFamily_faq3Q;

  /// Answer to the question "Can I have more than one appointment?" in the FAQs of the family template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Insert and then Date to add another date, and each one shows in the Calendar tab.'**
  String get planning_guideFamily_faq3A;

  /// Title of the everyday template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Everyday'**
  String get planning_guideEveryday_title;

  /// Heading of the note on a plan for the everyday template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How your everyday plans work'**
  String get planning_guideEveryday_heading;

  /// Title of the part of the everyday template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your everyday plan'**
  String get planning_guideEveryday_blocksTitle;

  /// The one-line note on a plan for the everyday template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'A blank page for small notes and things you want to remember.'**
  String get planning_guideEveryday_note;

  /// The "What it's for" text at the top of the everyday template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Everyday starts as one blank page, and you can use it for anything that does not fit another category.'**
  String get planning_guideEveryday_about;

  /// Step 1 of "How to use it" in the everyday template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap + and give your everyday plan a title.'**
  String get planning_guideEveryday_step1;

  /// Step 2 of "How to use it" in the everyday template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Write straight into the page.'**
  String get planning_guideEveryday_step2;

  /// Step 3 of "How to use it" in the everyday template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap Home to add headings, colours and lists.'**
  String get planning_guideEveryday_step3;

  /// Step 4 of "How to use it" in the everyday template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap Insert to add a block, such as a checklist or a date, and it goes where your cursor is.'**
  String get planning_guideEveryday_step4;

  /// Tip 1 in the everyday template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Start with words only, and add blocks when you need them.'**
  String get planning_guideEveryday_tip1;

  /// Question 1 in the FAQs of the everyday template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I add a checklist later?'**
  String get planning_guideEveryday_faq1Q;

  /// Answer to the question "Can I add a checklist later?" in the FAQs of the everyday template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Insert and then Checklist, and it goes where your cursor is.'**
  String get planning_guideEveryday_faq1A;

  /// Question 2 in the FAQs of the everyday template guide.
  ///
  /// In en, this message translates to:
  /// **'Can my partner write in it too?'**
  String get planning_guideEveryday_faq2Q;

  /// Answer to the question "Can my partner write in it too?" in the FAQs of the everyday template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, plans are shared, so your partner can add, change or delete things in it.'**
  String get planning_guideEveryday_faq2A;

  /// Question 3 in the FAQs of the everyday template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I put a plan away without deleting it?'**
  String get planning_guideEveryday_faq3Q;

  /// Answer to the question "Can I put a plan away without deleting it?" in the FAQs of the everyday template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Put away gently in the plan\'s menu, and it moves to Done & archived, where you can open it and tap Reopen to bring it back.'**
  String get planning_guideEveryday_faq3A;

  /// Title of the goals template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get planning_guideGoals_title;

  /// Heading of the note on a plan for the goals template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How your goals work'**
  String get planning_guideGoals_heading;

  /// Title of the part of the goals template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your goal plan'**
  String get planning_guideGoals_blocksTitle;

  /// The one-line note on a plan for the goals template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'Pick something to work toward and track it together with your partner.'**
  String get planning_guideGoals_note;

  /// The "What it's for" text at the top of the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Goals helps you work toward something with your partner, whether it is money, a number, a list of steps or a habit.'**
  String get planning_guideGoals_about;

  /// Step 1 of "How to use it" in the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you create a goal plan, you are asked to pick a kind, which can be Reach an amount, Reach a number, Finish steps or Build a habit.'**
  String get planning_guideGoals_step1;

  /// Step 2 of "How to use it" in the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Next you pick a target date, and money and number goals also ask for a target, while a habit asks how many times a week.'**
  String get planning_guideGoals_step2;

  /// Step 3 of "How to use it" in the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Each time you put money or a number toward your goal, tap Add.'**
  String get planning_guideGoals_step3;

  /// Step 4 of "How to use it" in the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tick off the items in Steps, and a Finish steps goal moves along with each tick.'**
  String get planning_guideGoals_step4;

  /// Step 5 of "How to use it" in the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Write why it matters to you under Why this matters to us.'**
  String get planning_guideGoals_step5;

  /// Tip 1 in the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'If you are building a habit, tap Did it today each time you do it.'**
  String get planning_guideGoals_tip1;

  /// Tip 2 in the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Look at Progress over time to see how your goal has moved.'**
  String get planning_guideGoals_tip2;

  /// Tip 3 in the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Start small, because a small step each week still counts.'**
  String get planning_guideGoals_tip3;

  /// Question 1 in the FAQs of the goals template guide.
  ///
  /// In en, this message translates to:
  /// **'What kinds of goal are there?'**
  String get planning_guideGoals_faq1Q;

  /// Answer to the question "What kinds of goal are there?" in the FAQs of the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'There are four kinds, which are Reach an amount, Reach a number, Finish steps and Build a habit.'**
  String get planning_guideGoals_faq1A;

  /// Question 2 in the FAQs of the goals template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I change the kind later?'**
  String get planning_guideGoals_faq2Q;

  /// Answer to the question "Can I change the kind later?" in the FAQs of the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Change kind in the goal\'s menu, but once you have added something, a money goal cannot swap with a number or a habit.'**
  String get planning_guideGoals_faq2A;

  /// Question 3 in the FAQs of the goals template guide.
  ///
  /// In en, this message translates to:
  /// **'Does it show who added what?'**
  String get planning_guideGoals_faq3Q;

  /// Answer to the question "Does it show who added what?" in the FAQs of the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, each entry shows who added it and when, and nothing is added up per person.'**
  String get planning_guideGoals_faq3A;

  /// Question 4 in the FAQs of the goals template guide.
  ///
  /// In en, this message translates to:
  /// **'What happens when the goal is reached?'**
  String get planning_guideGoals_faq4Q;

  /// Answer to the question "What happens when the goal is reached?" in the FAQs of the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'You and your partner each see a small celebration once, and a Goal reached card then shows at the top of your goal plan.'**
  String get planning_guideGoals_faq4A;

  /// Question 5 in the FAQs of the goals template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I add a weekly check-in?'**
  String get planning_guideGoals_faq5Q;

  /// Answer to the question "Can I add a weekly check-in?" in the FAQs of the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, turn on Weekly check-in in the goal\'s menu, and then you and your partner can each add one line and a feeling, but it stays off until you turn it on.'**
  String get planning_guideGoals_faq5A;

  /// Question 6 in the FAQs of the goals template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I take back an amount I added?'**
  String get planning_guideGoals_faq6Q;

  /// Answer to the question "Can I take back an amount I added?" in the FAQs of the goals template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, swipe it right, and tap Undo if you change your mind.'**
  String get planning_guideGoals_faq6A;

  /// Title of the groceries template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get planning_guideGroceries_title;

  /// Heading of the note on a plan for the groceries template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How your groceries list works'**
  String get planning_guideGroceries_heading;

  /// Title of the part of the groceries template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your groceries list'**
  String get planning_guideGroceries_blocksTitle;

  /// The one-line note on a plan for the groceries template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'A shopping list that you share with your partner.'**
  String get planning_guideGroceries_note;

  /// The "What it's for" text at the top of the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Groceries is a shopping list that you and your partner share.'**
  String get planning_guideGroceries_about;

  /// Step 1 of "How to use it" in the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you create a groceries list, you are asked for your budget for the shop.'**
  String get planning_guideGroceries_step1;

  /// Step 2 of "How to use it" in the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add what you need, and each item goes under its aisle, such as Produce or Dairy.'**
  String get planning_guideGroceries_step2;

  /// Step 3 of "How to use it" in the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap an item to add how many and a price, and the list then shows an Estimated total.'**
  String get planning_guideGroceries_step3;

  /// Step 4 of "How to use it" in the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you are at the shop, tap I\'m at the shop, and your partner gets a message asking what to add.'**
  String get planning_guideGroceries_step4;

  /// Step 5 of "How to use it" in the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you finish, tap Done shopping and type what it came to.'**
  String get planning_guideGroceries_step5;

  /// Tip 1 in the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'If an item is in the wrong aisle, tap it and pick its aisle, and the list remembers it next time.'**
  String get planning_guideGroceries_tip1;

  /// Tip 2 in the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'If you often buy the same things, open Bought before and tap Add again.'**
  String get planning_guideGroceries_tip2;

  /// Question 1 in the FAQs of the groceries template guide.
  ///
  /// In en, this message translates to:
  /// **'What does my partner get when I\'m at the shop?'**
  String get planning_guideGroceries_faq1Q;

  /// Answer to the question "What does my partner get when I'm at the shop?" in the FAQs of the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'They get a message asking if there is anything to add, and what they add shows in your shop view, marked New.'**
  String get planning_guideGroceries_faq1A;

  /// Question 2 in the FAQs of the groceries template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I untick something I ticked by mistake?'**
  String get planning_guideGroceries_faq2Q;

  /// Answer to the question "Can I untick something I ticked by mistake?" in the FAQs of the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, in the shop view, tap the item again.'**
  String get planning_guideGroceries_faq2A;

  /// Question 3 in the FAQs of the groceries template guide.
  ///
  /// In en, this message translates to:
  /// **'Where do the aisles come from?'**
  String get planning_guideGroceries_faq3Q;

  /// Answer to the question "Where do the aisles come from?" in the FAQs of the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'The app picks one from the item\'s name, such as Produce or Dairy, and anything it does not know goes under Other.'**
  String get planning_guideGroceries_faq3A;

  /// Question 4 in the FAQs of the groceries template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I log what I spent?'**
  String get planning_guideGroceries_faq4Q;

  /// Answer to the question "Can I log what I spent?" in the FAQs of the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, turn on Log it as a shared expense in Done shopping, and it goes to Home & bills if you have that plan, and if not, it goes to the expenses in your groceries list.'**
  String get planning_guideGroceries_faq4A;

  /// Question 5 in the FAQs of the groceries template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I price an item by the kilo?'**
  String get planning_guideGroceries_faq5Q;

  /// Answer to the question "Can I price an item by the kilo?" in the FAQs of the groceries template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, pick a unit, such as kg or pack, and the price is then per unit.'**
  String get planning_guideGroceries_faq5A;

  /// Title of the home and bills template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Home & bills'**
  String get planning_guideHomeBills_title;

  /// Heading of the note on a plan for the home and bills template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How planning your home and bills works'**
  String get planning_guideHomeBills_heading;

  /// Title of the part of the home and bills template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your home and bills plan'**
  String get planning_guideHomeBills_blocksTitle;

  /// The one-line note on a plan for the home and bills template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'Keep track of the bills you share each month.'**
  String get planning_guideHomeBills_note;

  /// The "What it's for" text at the top of the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Home & bills keeps the bills for your home in one place, so you can see what is due, what is paid and what is left.'**
  String get planning_guideHomeBills_about;

  /// Step 1 of "How to use it" in the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you create a home and bills plan, you are asked for your monthly budget.'**
  String get planning_guideHomeBills_step1;

  /// Step 2 of "How to use it" in the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Bills starts with Rent, Electricity, Water, Internet and TV, and you tap a bill to add its amount.'**
  String get planning_guideHomeBills_step2;

  /// Step 3 of "How to use it" in the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Give each bill a due date, and it then shows in the Calendar tab.'**
  String get planning_guideHomeBills_step3;

  /// Step 4 of "How to use it" in the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you pay a bill, swipe it left to mark it paid.'**
  String get planning_guideHomeBills_step4;

  /// Step 5 of "How to use it" in the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap Add expense for any other bill.'**
  String get planning_guideHomeBills_step5;

  /// Tip 1 in the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Give each bill a due date, and you get a reminder the day before it is due.'**
  String get planning_guideHomeBills_tip1;

  /// Tip 2 in the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap Split costs in the plan\'s menu to share costs, and you can split each line equally or by an amount.'**
  String get planning_guideHomeBills_tip2;

  /// Tip 3 in the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'You can also split a line by a percentage.'**
  String get planning_guideHomeBills_tip3;

  /// Question 1 in the FAQs of the home and bills template guide.
  ///
  /// In en, this message translates to:
  /// **'Does a bill repeat?'**
  String get planning_guideHomeBills_faq1Q;

  /// Answer to the question "Does a bill repeat?" in the FAQs of the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, a bill with a due date repeats every month here, and once you pay it, it moves to its next due date.'**
  String get planning_guideHomeBills_faq1A;

  /// Question 2 in the FAQs of the home and bills template guide.
  ///
  /// In en, this message translates to:
  /// **'Can a bill repeat every 3 months or every year?'**
  String get planning_guideHomeBills_faq2Q;

  /// Answer to the question "Can a bill repeat every 3 months or every year?" in the FAQs of the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, open the bill and pick one under Repeats.'**
  String get planning_guideHomeBills_faq2A;

  /// Question 3 in the FAQs of the home and bills template guide.
  ///
  /// In en, this message translates to:
  /// **'I marked a bill paid by mistake, can I take it back?'**
  String get planning_guideHomeBills_faq3Q;

  /// Answer to the question "I marked a bill paid by mistake, can I take it back?" in the FAQs of the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, swipe it left again soon after to mark it unpaid.'**
  String get planning_guideHomeBills_faq3A;

  /// Question 4 in the FAQs of the home and bills template guide.
  ///
  /// In en, this message translates to:
  /// **'Will I get a reminder?'**
  String get planning_guideHomeBills_faq4Q;

  /// Answer to the question "Will I get a reminder?" in the FAQs of the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, it comes on the morning of the day before a bill is due.'**
  String get planning_guideHomeBills_faq4A;

  /// Question 5 in the FAQs of the home and bills template guide.
  ///
  /// In en, this message translates to:
  /// **'What is a top-up?'**
  String get planning_guideHomeBills_faq5Q;

  /// Answer to the question "What is a top-up?" in the FAQs of the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'A top-up is for things you pay ahead, such as electricity or data, so it has no due date, and you swipe it left to top it up and then say how much and who paid.'**
  String get planning_guideHomeBills_faq5A;

  /// Question 6 in the FAQs of the home and bills template guide.
  ///
  /// In en, this message translates to:
  /// **'Where can I keep the number for our landlord or a plumber?'**
  String get planning_guideHomeBills_faq6Q;

  /// Answer to the question "Where can I keep the number for our landlord or a plumber?" in the FAQs of the home and bills template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add them to Useful numbers in your home and bills plan, and you or your partner can then call or text them in one tap.'**
  String get planning_guideHomeBills_faq6A;

  /// Title of the notes template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get planning_guideNotes_title;

  /// Heading of the note on a plan for the notes template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How your notes work'**
  String get planning_guideNotes_heading;

  /// Title of the part of the notes template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your note'**
  String get planning_guideNotes_blocksTitle;

  /// The one-line note on a plan for the notes template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'A blank page to write on, with room to add more when you need it.'**
  String get planning_guideNotes_note;

  /// The "What it's for" text at the top of the notes template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Notes is a blank page that you share, where you write what you want and add blocks when you need them.'**
  String get planning_guideNotes_about;

  /// Step 1 of "How to use it" in the notes template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap + to start a new note.'**
  String get planning_guideNotes_step1;

  /// Step 2 of "How to use it" in the notes template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Write straight into the page.'**
  String get planning_guideNotes_step2;

  /// Step 3 of "How to use it" in the notes template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap Home to add headings, colours and lists.'**
  String get planning_guideNotes_step3;

  /// Step 4 of "How to use it" in the notes template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap Insert to add a checklist, a table, a date or more, and it goes where your cursor is.'**
  String get planning_guideNotes_step4;

  /// Tip 1 in the notes template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add blocks only when you need them, because a blank page is fine.'**
  String get planning_guideNotes_tip1;

  /// Tip 2 in the notes template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Your partner can add to your notes too.'**
  String get planning_guideNotes_tip2;

  /// Question 1 in the FAQs of the notes template guide.
  ///
  /// In en, this message translates to:
  /// **'Can my partner change my note?'**
  String get planning_guideNotes_faq1Q;

  /// Answer to the question "Can my partner change my note?" in the FAQs of the notes template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, notes are shared, so your partner can add, change or delete things in it.'**
  String get planning_guideNotes_faq1A;

  /// Question 2 in the FAQs of the notes template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I add a checklist or a photo?'**
  String get planning_guideNotes_faq2Q;

  /// Answer to the question "Can I add a checklist or a photo?" in the FAQs of the notes template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Insert and then Checklist or Photos.'**
  String get planning_guideNotes_faq2A;

  /// Question 3 in the FAQs of the notes template guide.
  ///
  /// In en, this message translates to:
  /// **'How many photos can one Photos block hold?'**
  String get planning_guideNotes_faq3Q;

  /// Answer to the question "How many photos can one Photos block hold?" in the FAQs of the notes template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'It can hold up to 10.'**
  String get planning_guideNotes_faq3A;

  /// Question 4 in the FAQs of the notes template guide.
  ///
  /// In en, this message translates to:
  /// **'I deleted a note by mistake, can I get it back?'**
  String get planning_guideNotes_faq4Q;

  /// Answer to the question "I deleted a note by mistake, can I get it back?" in the FAQs of the notes template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, tap Undo right after you swipe it away.'**
  String get planning_guideNotes_faq4A;

  /// Title of the todos template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'To-dos'**
  String get planning_guideTodos_title;

  /// Heading of the note on a plan for the todos template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How your to-dos work'**
  String get planning_guideTodos_heading;

  /// Title of the part of the todos template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your to-do list'**
  String get planning_guideTodos_blocksTitle;

  /// The one-line note on a plan for the todos template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'A short list of things to do this week.'**
  String get planning_guideTodos_note;

  /// The "What it's for" text at the top of the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'To-dos is a short list of things to do, and its items also show in the To-dos list on the Planning page.'**
  String get planning_guideTodos_about;

  /// Step 1 of "How to use it" in the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you create a to-do list, it starts with 3 to 5 to-dos picked from your About us answers.'**
  String get planning_guideTodos_step1;

  /// Step 2 of "How to use it" in the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap an item to give it a due date or to say who is on it.'**
  String get planning_guideTodos_step2;

  /// Step 3 of "How to use it" in the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'You can also give it a reminder or a repeat.'**
  String get planning_guideTodos_step3;

  /// Step 4 of "How to use it" in the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tick an item when it is done, and swipe it right to remove it.'**
  String get planning_guideTodos_step4;

  /// Step 5 of "How to use it" in the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'On the Planning page, tap See all on To-dos to see every to-do.'**
  String get planning_guideTodos_step5;

  /// Tip 1 in the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Say who is on an item, and then only that person gets its reminder.'**
  String get planning_guideTodos_tip1;

  /// Tip 2 in the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Remove the starter to-dos that do not fit you by swiping them right.'**
  String get planning_guideTodos_tip2;

  /// Question 1 in the FAQs of the todos template guide.
  ///
  /// In en, this message translates to:
  /// **'Where do I see all my to-dos?'**
  String get planning_guideTodos_faq1Q;

  /// Answer to the question "Where do I see all my to-dos?" in the FAQs of the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'On the Planning page, tap See all on To-dos, which lists open items that have a due date or someone on them, and bills with a due date show there too.'**
  String get planning_guideTodos_faq1A;

  /// Question 2 in the FAQs of the todos template guide.
  ///
  /// In en, this message translates to:
  /// **'Does an item in my to-do list need a date to show there?'**
  String get planning_guideTodos_faq2Q;

  /// Answer to the question "Does an item in my to-do list need a date to show there?" in the FAQs of the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'No, every open item in a to-do list shows in the list.'**
  String get planning_guideTodos_faq2A;

  /// Question 3 in the FAQs of the todos template guide.
  ///
  /// In en, this message translates to:
  /// **'When do reminders come?'**
  String get planning_guideTodos_faq3Q;

  /// Answer to the question "When do reminders come?" in the FAQs of the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'They come on the morning a to-do is due, and the person on it gets one, but if nobody is on it, you and your partner each get one.'**
  String get planning_guideTodos_faq3A;

  /// Question 4 in the FAQs of the todos template guide.
  ///
  /// In en, this message translates to:
  /// **'Will I be reminded again if it is overdue?'**
  String get planning_guideTodos_faq4Q;

  /// Answer to the question "Will I be reminded again if it is overdue?" in the FAQs of the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Once, because an overdue to-do gets one more reminder within a week, and after that it is not reminded again.'**
  String get planning_guideTodos_faq4A;

  /// Question 5 in the FAQs of the todos template guide.
  ///
  /// In en, this message translates to:
  /// **'What if nobody has taken an item?'**
  String get planning_guideTodos_faq5Q;

  /// Answer to the question "What if nobody has taken an item?" in the FAQs of the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'If it is due within a week, it shows under Needs you in the Calendar tab.'**
  String get planning_guideTodos_faq5A;

  /// Question 6 in the FAQs of the todos template guide.
  ///
  /// In en, this message translates to:
  /// **'Can I turn reminders off?'**
  String get planning_guideTodos_faq6Q;

  /// Answer to the question "Can I turn reminders off?" in the FAQs of the todos template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, go to Settings, then Notifications, and turn off To-do reminders.'**
  String get planning_guideTodos_faq6A;

  /// Title of the trips template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get planning_guideTrips_title;

  /// Heading of the note on a plan for the trips template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How planning a trip works'**
  String get planning_guideTrips_heading;

  /// Title of the part of the trips template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your trip plan'**
  String get planning_guideTrips_blocksTitle;

  /// The one-line note on a plan for the trips template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip with its dates, places, costs and what to pack.'**
  String get planning_guideTrips_note;

  /// The "What it's for" text at the top of the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Trips keeps everything for a trip in one plan, including the dates, the places, the costs and the packing list.'**
  String get planning_guideTrips_about;

  /// Step 1 of "How to use it" in the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you create a trip plan, you are asked if you know your dates, and you can also say where you are going.'**
  String get planning_guideTrips_step1;

  /// Step 2 of "How to use it" in the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Once you have created your trip plan, add photos to the Cover so they show at the top.'**
  String get planning_guideTrips_step2;

  /// Step 3 of "How to use it" in the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'If you do not have dates yet, tap Suggest dates in Pick dates, and then tap Works for me on the ones you can do.'**
  String get planning_guideTrips_step3;

  /// Step 4 of "How to use it" in the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add what the trip costs to Expenses, which starts with Flights and Stay.'**
  String get planning_guideTrips_step4;

  /// Step 5 of "How to use it" in the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Plan each day in the Itinerary, and tick off the Packing list before you go.'**
  String get planning_guideTrips_step5;

  /// Tip 1 in the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Once your trip has its dates, the Itinerary shows each day of the trip.'**
  String get planning_guideTrips_tip1;

  /// Tip 2 in the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to this day to add a plan to that day.'**
  String get planning_guideTrips_tip2;

  /// Tip 3 in the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add your hotel, your driver or your guide to Trip contacts, so you or your partner can call or text them from your trip plan in one tap.'**
  String get planning_guideTrips_tip3;

  /// Question 1 in the FAQs of the trips template guide.
  ///
  /// In en, this message translates to:
  /// **'What if I do not know the dates yet?'**
  String get planning_guideTrips_faq1Q;

  /// Answer to the question "What if I do not know the dates yet?" in the FAQs of the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap Not yet, and your trip plan keeps Pick dates so you can choose dates later.'**
  String get planning_guideTrips_faq1A;

  /// Question 2 in the FAQs of the trips template guide.
  ///
  /// In en, this message translates to:
  /// **'Why is there no Pick dates?'**
  String get planning_guideTrips_faq2Q;

  /// Answer to the question "Why is there no Pick dates?" in the FAQs of the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'You gave your dates when you created your trip plan, so they are in Dates and there is nothing to pick.'**
  String get planning_guideTrips_faq2A;

  /// Question 3 in the FAQs of the trips template guide.
  ///
  /// In en, this message translates to:
  /// **'Can my partner pick dates too?'**
  String get planning_guideTrips_faq3Q;

  /// Answer to the question "Can my partner pick dates too?" in the FAQs of the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, you each tap Works for me on the dates you can do, and when you both pick the same one, tap Lock it in and it becomes the date of your trip plan.'**
  String get planning_guideTrips_faq3A;

  /// Question 4 in the FAQs of the trips template guide.
  ///
  /// In en, this message translates to:
  /// **'Does the itinerary group things by day?'**
  String get planning_guideTrips_faq4Q;

  /// Answer to the question "Does the itinerary group things by day?" in the FAQs of the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, rows sit under their day and rows with no day sit at the end, and once your trip has its dates, empty days show too, for trips up to 31 days.'**
  String get planning_guideTrips_faq4A;

  /// Question 5 in the FAQs of the trips template guide.
  ///
  /// In en, this message translates to:
  /// **'Does my trip show on the calendar and map?'**
  String get planning_guideTrips_faq5Q;

  /// Answer to the question "Does my trip show on the calendar and map?" in the FAQs of the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Yes, the trip\'s dates show in the Calendar tab, and a trip with a Destination shows as a pin on the Map tab.'**
  String get planning_guideTrips_faq5A;

  /// Question 6 in the FAQs of the trips template guide.
  ///
  /// In en, this message translates to:
  /// **'Do my photos keep their location?'**
  String get planning_guideTrips_faq6Q;

  /// Answer to the question "Do my photos keep their location?" in the FAQs of the trips template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'No, location details are taken out before photos are saved.'**
  String get planning_guideTrips_faq6A;

  /// Title of the wishlist template guide, the sheet heading opened by Read more on a plan.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get planning_guideWishlist_title;

  /// Heading of the note on a plan for the wishlist template, above the one-line note.
  ///
  /// In en, this message translates to:
  /// **'How your wishlist works'**
  String get planning_guideWishlist_heading;

  /// Title of the part of the wishlist template guide that lists what each block in the plan does.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your wishlist'**
  String get planning_guideWishlist_blocksTitle;

  /// The one-line note on a plan for the wishlist template, above Read more.
  ///
  /// In en, this message translates to:
  /// **'Share what you would love, so gifts are easy to choose.'**
  String get planning_guideWishlist_note;

  /// The "What it's for" text at the top of the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Wishlist is a place for things you would love to have, and for gift ideas for your partner.'**
  String get planning_guideWishlist_about;

  /// Step 1 of "How to use it" in the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you create a wishlist, you are asked for your gift budget.'**
  String get planning_guideWishlist_step1;

  /// Step 2 of "How to use it" in the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap Add a wish and give it a name, and add a link, a price or notes if you like.'**
  String get planning_guideWishlist_step2;

  /// Step 3 of "How to use it" in the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'When you plan to buy one of your partner\'s wishes, tap I\'ll get this, and your partner will not see it.'**
  String get planning_guideWishlist_step3;

  /// Step 4 of "How to use it" in the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Keep gift ideas for your partner with Add an idea, which only you can see.'**
  String get planning_guideWishlist_step4;

  /// Step 5 of "How to use it" in the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'If you bought one of your own wishes, tap I got it.'**
  String get planning_guideWishlist_step5;

  /// Tip 1 in the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Add a link to a wish, and it can show a picture of the item.'**
  String get planning_guideWishlist_tip1;

  /// Tip 2 in the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Turn on Most wanted for the wishes you want most, and they show a star.'**
  String get planning_guideWishlist_tip2;

  /// Question 1 in the FAQs of the wishlist template guide.
  ///
  /// In en, this message translates to:
  /// **'Will my partner know I am getting a gift?'**
  String get planning_guideWishlist_faq1Q;

  /// Answer to the question "Will my partner know I am getting a gift?" in the FAQs of the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'No, your partner does not see that anyone is getting it.'**
  String get planning_guideWishlist_faq1A;

  /// Question 2 in the FAQs of the wishlist template guide.
  ///
  /// In en, this message translates to:
  /// **'How does my partner find out I gave it?'**
  String get planning_guideWishlist_faq2Q;

  /// Answer to the question "How does my partner find out I gave it?" in the FAQs of the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Open the wish\'s menu and tap Mark as given, and your partner then sees it as Received.'**
  String get planning_guideWishlist_faq2A;

  /// Question 3 in the FAQs of the wishlist template guide.
  ///
  /// In en, this message translates to:
  /// **'What if my partner removes a wish I was getting?'**
  String get planning_guideWishlist_faq3Q;

  /// Answer to the question "What if my partner removes a wish I was getting?" in the FAQs of the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'It moves to your Ideas, and you also see a short note about it.'**
  String get planning_guideWishlist_faq3A;

  /// Question 4 in the FAQs of the wishlist template guide.
  ///
  /// In en, this message translates to:
  /// **'Can my partner see my Ideas?'**
  String get planning_guideWishlist_faq4Q;

  /// Answer to the question "Can my partner see my Ideas?" in the FAQs of the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'No, only you can see them.'**
  String get planning_guideWishlist_faq4A;

  /// Question 5 in the FAQs of the wishlist template guide.
  ///
  /// In en, this message translates to:
  /// **'I bought my own wish, what do I do?'**
  String get planning_guideWishlist_faq5Q;

  /// Answer to the question "I bought my own wish, what do I do?" in the FAQs of the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Tap I got it, and it moves to the bottom, marked Got it, so your partner sees you got it and nobody buys it twice, and if you change your mind, tap Not yet in the wish\'s menu.'**
  String get planning_guideWishlist_faq5A;

  /// Question 6 in the FAQs of the wishlist template guide.
  ///
  /// In en, this message translates to:
  /// **'What is Ours — to sort?'**
  String get planning_guideWishlist_faq6Q;

  /// Answer to the question "What is Ours — to sort?" in the FAQs of the wishlist template guide. Button and block names in it are the app's own labels: use the same words the app uses for them.
  ///
  /// In en, this message translates to:
  /// **'Wishes that belong to nobody yet sit there, and you can move each one to My wishes or to your partner\'s wishes.'**
  String get planning_guideWishlist_faq6A;

  /// A number of steps in a goal or checklist, e.g. "3 steps".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} step} other{{count} steps}}'**
  String planning_progressStepCount(int count);

  /// First line of the pace note on a steps goal that has no progress yet.
  ///
  /// In en, this message translates to:
  /// **'Tick off a first step'**
  String get planning_progressPaceFirstStepLead;

  /// First line of the pace note on an amount or number goal that has no progress yet.
  ///
  /// In en, this message translates to:
  /// **'Add a first amount'**
  String get planning_progressPaceFirstAmountLead;

  /// Second line of the pace note when a goal has no progress yet.
  ///
  /// In en, this message translates to:
  /// **'to see your pace'**
  String get planning_progressPaceFirstRest;

  /// First line of the pace note when the goal date is in the past.
  ///
  /// In en, this message translates to:
  /// **'The date has passed'**
  String get planning_progressPaceOverdueLead;

  /// Second line of the pace note when the goal date has passed.
  ///
  /// In en, this message translates to:
  /// **'pick a new one when you\'re ready'**
  String get planning_progressPaceOverdueRest;

  /// First line of the pace note when the goal date is today.
  ///
  /// In en, this message translates to:
  /// **'The date is today'**
  String get planning_progressPaceTodayLead;

  /// Second line of the pace note on the goal date; amount is what is left, e.g. "2 steps".
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String planning_progressPaceTodayRest(String amount);

  /// First line of the pace note when the goal is on track.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get planning_progressPaceOnTrackLead;

  /// Second line of the pace note when on track; date is the goal date.
  ///
  /// In en, this message translates to:
  /// **'for {date}'**
  String planning_progressPaceOnTrackRest(String date);

  /// First line of the pace note when the goal is ahead of pace.
  ///
  /// In en, this message translates to:
  /// **'Ahead of pace'**
  String get planning_progressPaceAheadLead;

  /// Second line of the pace note when ahead; date is when the goal would finish.
  ///
  /// In en, this message translates to:
  /// **'done by {date} at this rate'**
  String planning_progressPaceAheadRest(String date);

  /// First line of the pace note when the goal is behind pace.
  ///
  /// In en, this message translates to:
  /// **'A little behind'**
  String get planning_progressPaceBehindLead;

  /// Second line of the pace note when behind; amount needed per day.
  ///
  /// In en, this message translates to:
  /// **'about {amount} a day would get you there'**
  String planning_progressPaceBehindDayRest(String amount);

  /// Second line of the pace note when behind; amount needed per week.
  ///
  /// In en, this message translates to:
  /// **'about {amount} a week would get you there'**
  String planning_progressPaceBehindWeekRest(String amount);

  /// Goal kind option: a money goal, in the kind picker.
  ///
  /// In en, this message translates to:
  /// **'Reach an amount'**
  String get planning_progressKindMoneyTitle;

  /// Description under the money goal kind option.
  ///
  /// In en, this message translates to:
  /// **'Add money toward a target'**
  String get planning_progressKindMoneySubtitle;

  /// Goal kind option: a counted goal, in the kind picker.
  ///
  /// In en, this message translates to:
  /// **'Reach a number'**
  String get planning_progressKindCountTitle;

  /// Description under the counted goal kind option.
  ///
  /// In en, this message translates to:
  /// **'Workouts, books, anything you count'**
  String get planning_progressKindCountSubtitle;

  /// Goal kind option: a steps goal, in the kind picker.
  ///
  /// In en, this message translates to:
  /// **'Finish steps'**
  String get planning_progressKindChecklistTitle;

  /// Description under the steps goal kind option.
  ///
  /// In en, this message translates to:
  /// **'Fills up as this plan\'s checklist is ticked'**
  String get planning_progressKindChecklistSubtitle;

  /// Goal kind option: a weekly habit goal, in the kind picker.
  ///
  /// In en, this message translates to:
  /// **'Build a habit'**
  String get planning_progressKindHabitTitle;

  /// Description under the habit goal kind option.
  ///
  /// In en, this message translates to:
  /// **'A few times a week, fresh every Monday'**
  String get planning_progressKindHabitSubtitle;

  /// Title of the sheet where you pick a goal kind.
  ///
  /// In en, this message translates to:
  /// **'What kind of goal?'**
  String get planning_progressKindPickerTitle;

  /// Title and field label of the dialog for a habit weekly target (1 to 7), and the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Times a week'**
  String get planning_progressTimesAWeek;

  /// Snackbar when your partner changed the goal at the same time as you.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed the progress. Showing theirs.'**
  String get planning_progressPartnerChangedProgress;

  /// Snackbar when your partner changed the goal target at the same time as you.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed the target. Showing theirs.'**
  String get planning_progressPartnerChangedTarget;

  /// Snackbar when you change a goal to a kind that cannot hold the amounts already added.
  ///
  /// In en, this message translates to:
  /// **'That kind can\'t hold what\'s already added.'**
  String get planning_progressKindCantHold;

  /// Who added something in a goal: the person reading.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get planning_progressWhoYou;

  /// Who added something in a goal: a member who has left.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get planning_progressWhoSomeone;

  /// Shown in place of a date in a goal contribution row, and as a day choice.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get planning_progressToday;

  /// Day choice in the "Which day?" sheet for a habit.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get planning_progressYesterday;

  /// Title of the dialog for adding an amount to a goal.
  ///
  /// In en, this message translates to:
  /// **'Add to the goal'**
  String get planning_progressAddTitle;

  /// Label of the amount field in the goal Add and Deduct dialogs (money or a count, depending on the goal).
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get planning_progressAmount;

  /// Button that adds an amount to a goal, and the check-in prompt button.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get planning_progressAdd;

  /// Title of the dialog for taking an amount out of a goal.
  ///
  /// In en, this message translates to:
  /// **'Deduct from the goal'**
  String get planning_progressDeductTitle;

  /// Button that takes an amount out of a goal.
  ///
  /// In en, this message translates to:
  /// **'Deduct'**
  String get planning_progressDeduct;

  /// Hint in the note field when deducting from a goal.
  ///
  /// In en, this message translates to:
  /// **'What it was for'**
  String get planning_progressDeductNoteHint;

  /// Example hint in the note field when adding to a goal.
  ///
  /// In en, this message translates to:
  /// **'Birthday money'**
  String get planning_progressNoteHintDefault;

  /// Label of the optional note field in the goal amount dialog.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get planning_progressNoteLabel;

  /// Helper line under the amount field when deducting; amount is what the goal holds.
  ///
  /// In en, this message translates to:
  /// **'{amount} in this goal'**
  String planning_progressInGoal(String amount);

  /// Title of the dialog for changing a goal target.
  ///
  /// In en, this message translates to:
  /// **'Change the target'**
  String get planning_progressChangeTargetTitle;

  /// Title of the dialog for setting a goal target.
  ///
  /// In en, this message translates to:
  /// **'Set the target'**
  String get planning_progressSetTargetTitle;

  /// Field label for the goal target amount.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get planning_progressTargetLabel;

  /// Title of the sheet where you choose which checklist a steps goal follows.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get planning_progressTrackTitle;

  /// Name of a checklist that has no title.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get planning_progressChecklistDefault;

  /// Under a checklist in the picker when it has no items.
  ///
  /// In en, this message translates to:
  /// **'No steps yet'**
  String get planning_progressNoStepsYet;

  /// Snackbar after a goal contribution is removed.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get planning_progressRemoved;

  /// Snackbar when a habit day was already counted and we do not know by whom.
  ///
  /// In en, this message translates to:
  /// **'Already counted for that day'**
  String get planning_progressCountedAlready;

  /// Snackbar when a habit day was already counted; name is who counted it.
  ///
  /// In en, this message translates to:
  /// **'{name} already counted that day'**
  String planning_progressCountedAlreadyBy(String name);

  /// Title of the sheet where you pick the day to count a habit.
  ///
  /// In en, this message translates to:
  /// **'Which day?'**
  String get planning_progressWhichDay;

  /// Under a day in the "Which day?" sheet when it was already counted.
  ///
  /// In en, this message translates to:
  /// **'Already counted'**
  String get planning_progressAlreadyCounted;

  /// Habit summary read by screen readers; count of times this week.
  ///
  /// In en, this message translates to:
  /// **'{count} this week'**
  String planning_progressThisWeek(int count);

  /// Habit summary read by screen readers; count so far and the weekly target.
  ///
  /// In en, this message translates to:
  /// **'{count} of {per} this week'**
  String planning_progressThisWeekOf(int count, int per);

  /// Habit goal: words shown right after the big rolling count of times done (the number is a separate animated number before it), meaning times this week.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get planning_progressThisWeekSuffix;

  /// Habit goal: words shown right after the big rolling count of times done (the number is a separate animated number before it); per is the weekly target, e.g. "3 of 5 this week".
  ///
  /// In en, this message translates to:
  /// **'of {per} this week'**
  String planning_progressThisWeekOfSuffix(int per);

  /// Quiet note when a habit reached its weekly target.
  ///
  /// In en, this message translates to:
  /// **'That\'s this week done'**
  String get planning_progressWeekDone;

  /// Disabled button when a habit is already counted today.
  ///
  /// In en, this message translates to:
  /// **'Counted today'**
  String get planning_progressCountedToday;

  /// Button that counts a habit for today.
  ///
  /// In en, this message translates to:
  /// **'Did it today'**
  String get planning_progressDidItToday;

  /// Button to count a habit for an earlier day.
  ///
  /// In en, this message translates to:
  /// **'Another day'**
  String get planning_progressAnotherDay;

  /// Note under a goal list that has more than 60 entries.
  ///
  /// In en, this message translates to:
  /// **'Showing the latest 60'**
  String get planning_progressLatest60;

  /// Label of a habit mark that has no text.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get planning_progressRowCounted;

  /// Label of a deduction that has no text.
  ///
  /// In en, this message translates to:
  /// **'Deducted'**
  String get planning_progressRowDeducted;

  /// Label of an added amount that has no text.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get planning_progressRowAdded;

  /// Screen reader label for a habit mark; who added it and when.
  ///
  /// In en, this message translates to:
  /// **'Counted, added by {who}, {when}'**
  String planning_progressSemCounted(String who, String when);

  /// Screen reader label for a deduction.
  ///
  /// In en, this message translates to:
  /// **'{amount} deducted by {who}, {when}'**
  String planning_progressSemDeducted(String amount, String who, String when);

  /// Screen reader label for an added amount.
  ///
  /// In en, this message translates to:
  /// **'{amount}, added by {who}, {when}'**
  String planning_progressSemAdded(String amount, String who, String when);

  /// Summary of a steps goal whose checklist has no items.
  ///
  /// In en, this message translates to:
  /// **'Add steps to a checklist in this plan'**
  String get planning_progressAddStepsPrompt;

  /// Steps goal summary: how many steps of its checklist are ticked off out of all of them.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String planning_progressStepsDone(int done, int total);

  /// Goal block summary for a goal with no target: how much has been added so far; amount is money (GH₵350.00) or a count (12).
  ///
  /// In en, this message translates to:
  /// **'{amount} so far'**
  String planning_progressSoFar(String amount);

  /// Goal block: words shown right after the big rolling amount of a goal with no target (the amount is a separate animated number before it), meaning the total so far.
  ///
  /// In en, this message translates to:
  /// **'so far'**
  String get planning_progressSoFarSuffix;

  /// Goal block summary for a goal with a target: how much there is out of the target. Both are amounts, either money (GH₵350.00) or a count (12).
  ///
  /// In en, this message translates to:
  /// **'{current} of {target}'**
  String planning_progressAmountOf(String current, String target);

  /// Screen reader label for how far a goal is.
  ///
  /// In en, this message translates to:
  /// **'{summary}, {percent} percent'**
  String planning_progressSemSummary(String summary, int percent);

  /// Title of a goal that has no title.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get planning_progressDefaultTitle;

  /// Shown when a goal is reached.
  ///
  /// In en, this message translates to:
  /// **'Reached 🎉'**
  String get planning_progressReached;

  /// Title of the note saying which checklist a steps goal follows.
  ///
  /// In en, this message translates to:
  /// **'Follows your {name} checklist'**
  String planning_progressFollowsTitle(String name);

  /// Body of the note on a steps goal.
  ///
  /// In en, this message translates to:
  /// **'Each item you tick on {name} counts as one step toward this goal.'**
  String planning_progressFollowsBody(String name);

  /// Body of the note on a steps goal when there is more than one checklist to choose from.
  ///
  /// In en, this message translates to:
  /// **'Each item you tick on {name} counts as one step toward this goal. Tap to follow a different checklist.'**
  String planning_progressFollowsBodyChoose(String name);

  /// Screen reader label for the checklist note.
  ///
  /// In en, this message translates to:
  /// **'{title}. {body}'**
  String planning_progressFollowsSem(String title, String body);

  /// Button that sets the goal target.
  ///
  /// In en, this message translates to:
  /// **'Set target'**
  String get planning_progressSetTarget;

  /// Button that changes the goal target.
  ///
  /// In en, this message translates to:
  /// **'Change target'**
  String get planning_progressChangeTarget;

  /// Screen reader label for a counted day dot in the habit week.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, counted'**
  String planning_progressDaySemCounted(String weekday);

  /// Screen reader label for an uncounted day dot in the habit week.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, not yet'**
  String planning_progressDaySemNotYet(String weekday);

  /// Heading above the goal chart.
  ///
  /// In en, this message translates to:
  /// **'Progress over time'**
  String get planning_progressOverTime;

  /// Title of the weekly check-in prompt on a goal.
  ///
  /// In en, this message translates to:
  /// **'How\'s it going?'**
  String get planning_progressCheckinTitle;

  /// Body of the weekly check-in prompt.
  ///
  /// In en, this message translates to:
  /// **'Add a line for this week'**
  String get planning_progressCheckinBody;

  /// Button that puts the check-in prompt off until next week.
  ///
  /// In en, this message translates to:
  /// **'Not this week'**
  String get planning_progressCheckinNotThisWeek;

  /// Heading of the list of goal check-ins.
  ///
  /// In en, this message translates to:
  /// **'How it\'s been going'**
  String get planning_progressStoryTitle;

  /// Under a check-in line; the week it belongs to.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String planning_progressWeekOf(String date);

  /// Button that shows all goal check-ins.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get planning_progressShowAll;

  /// Subtitle of the first part of a template guide, above the text saying what the plan type is for.
  ///
  /// In en, this message translates to:
  /// **'What it\'s for'**
  String get planning_guideSectionAbout;

  /// Title of the numbered steps part of a template guide.
  ///
  /// In en, this message translates to:
  /// **'How to use it'**
  String get planning_guideSectionSteps;

  /// Title of the tips part of a template guide.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get planning_guideSectionTips;

  /// Snackbar after a contact card or a plan was sent to the couple's chat. name is the contact or plan name; chatName is the chat's name (the couple's chosen name, or Couples).
  ///
  /// In en, this message translates to:
  /// **'{name} was sent to {chatName}.'**
  String planning_contactShareSent(String name, String chatName);

  /// Error snackbar when a contact card could not be sent to the couple's chat.
  ///
  /// In en, this message translates to:
  /// **'Your chat isn’t available right now, so the contact wasn’t sent.'**
  String get planning_contactShareContactFailed;

  /// Error snackbar when a plan could not be sent to the couple's chat.
  ///
  /// In en, this message translates to:
  /// **'Your chat isn’t available right now, so the plan wasn’t sent.'**
  String get planning_contactSharePlanFailed;

  /// Action on a contact's actions sheet that sends the contact card to the couple's chat.
  ///
  /// In en, this message translates to:
  /// **'Send in chat'**
  String get planning_contactShareSendInChat;

  /// Calm snackbar when a checklist item was changed by the partner first, so the partner's version is shown instead of the edit.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed this item. Showing theirs.'**
  String get planning_uiItemChanged;

  /// The Planning line on the Conversations card when the couple has no plans yet.
  ///
  /// In en, this message translates to:
  /// **'Start planning together'**
  String get planning_uiSummaryStart;

  /// The Planning line on the Conversations card for an overdue item without a date.
  ///
  /// In en, this message translates to:
  /// **'{title} was due'**
  String planning_uiSummaryOverdue(String title);

  /// The Planning line on the Conversations card for an overdue item that had a due date. date is a short date such as Mar 3.
  ///
  /// In en, this message translates to:
  /// **'{title} was due {date}'**
  String planning_uiSummaryOverdueOn(String title, String date);

  /// Shown where a plan's date is still empty; tapping it opens the date picker.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get planning_uiPickDate;

  /// Title of the Planning error state when a screen failed to load.
  ///
  /// In en, this message translates to:
  /// **'Could not load this'**
  String get planning_uiCouldNotLoad;

  /// Title of the Planning error state when the relationship has ended, so Planning can no longer be used.
  ///
  /// In en, this message translates to:
  /// **'Planning is closed'**
  String get planning_uiClosed;

  /// Screen reader label of the small dot on a plan or category that has something new from the partner.
  ///
  /// In en, this message translates to:
  /// **'New from your partner'**
  String get planning_uiNewFromPartner;

  /// Validation message under a web address field when the text is not a usable link.
  ///
  /// In en, this message translates to:
  /// **'Enter a web address, like airbnb.com/rooms/1'**
  String get planning_uiUrlHint;

  /// Name shown for a plan member who has no display name.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get planning_uiMemberPartner;

  /// Name shown when a plan member can't be found.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get planning_uiMemberSomeone;

  /// Empty state title when a Planning link opens without its plan (for example after the app was restored).
  ///
  /// In en, this message translates to:
  /// **'Planning unavailable.'**
  String get planning_uiUnavailable;

  /// Title of the row editor sheet in a planning table, numbered as the grid shows it.
  ///
  /// In en, this message translates to:
  /// **'Row {n}'**
  String planning_tableRowTitle(int n);

  /// Snackbar in a planning table when the partner saved the same row first, so their version is shown.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed this row. Showing theirs.'**
  String get planning_tablePartnerChangedRow;

  /// Snackbar after a table row is deleted.
  ///
  /// In en, this message translates to:
  /// **'Row removed'**
  String get planning_tableRowRemoved;

  /// Snackbar action in a planning table that takes back a removal.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get planning_tableUndo;

  /// Title of the contact form opened from an empty contact cell in a planning table.
  ///
  /// In en, this message translates to:
  /// **'Add a contact'**
  String get planning_tableAddContactTitle;

  /// Save button of the contact form opened from an empty contact cell in a planning table.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get planning_tableAddContactSave;

  /// Action in a table contact cell's menu, and the title of the form it opens, to change that contact.
  ///
  /// In en, this message translates to:
  /// **'Edit contact'**
  String get planning_tableEditContact;

  /// Action in a table contact cell's menu that clears the contact from the row.
  ///
  /// In en, this message translates to:
  /// **'Remove from this row'**
  String get planning_tableRemoveContactFromRow;

  /// Snackbar after a contact is cleared from a table row.
  ///
  /// In en, this message translates to:
  /// **'Removed {name} from this row'**
  String planning_tableContactRemovedSnack(String name);

  /// Tooltip of the add button in an empty contact cell of a planning table.
  ///
  /// In en, this message translates to:
  /// **'Add a contact to {column}'**
  String planning_tableAddContactTooltip(String column);

  /// Screen reader label of a ticked yes/no cell in a planning table.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get planning_tableYes;

  /// Screen reader label of an unticked yes/no cell in a planning table.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get planning_tableNo;

  /// Button under a day's rows in a day-by-day planning table that adds a row to that day.
  ///
  /// In en, this message translates to:
  /// **'Add to this day'**
  String get planning_tableAddToDay;

  /// Label of the totals row at the bottom of a planning table.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get planning_tableTotal;

  /// Screen reader label of a count chip that filters a planning table to the rows with that answer.
  ///
  /// In en, this message translates to:
  /// **'{label}, {count, plural, =1{1 row} other{{count} rows}}, filter'**
  String planning_tableFilterChipSemantics(String label, int count);

  /// Heading of a planning table block that has no title.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get planning_tableDefaultTitle;

  /// Tooltip of the button that opens the column editor of a planning table.
  ///
  /// In en, this message translates to:
  /// **'Edit columns'**
  String get planning_tableEditColumnsTooltip;

  /// Placeholder of the search field above a long planning table.
  ///
  /// In en, this message translates to:
  /// **'Search rows'**
  String get planning_tableSearchRows;

  /// Shown in place of a planning table when the search or filter matches no row.
  ///
  /// In en, this message translates to:
  /// **'No rows match'**
  String get planning_tableNoRowsMatch;

  /// Button under a long planning table that reveals more rows.
  ///
  /// In en, this message translates to:
  /// **'Show {shown} more of {total}'**
  String planning_tableShowMore(int shown, int total);

  /// Note under a filtered planning table: money totals still count every row.
  ///
  /// In en, this message translates to:
  /// **'Totals are for all rows'**
  String get planning_tableTotalsForAllRows;

  /// Under a planning table with several money columns: the sum of all its money columns together. The amount rolls up as it animates.
  ///
  /// In en, this message translates to:
  /// **'Total of all: {amount}'**
  String planning_tableTotalOfAll(String amount);

  /// Button under a planning table that adds a row.
  ///
  /// In en, this message translates to:
  /// **'Add row'**
  String get planning_tableAddRow;

  /// Error under a number field in the table row editor when the text is not a number.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get planning_tableEnterNumber;

  /// Error under a money field in the table row editor when the text is not an amount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 500'**
  String get planning_tableEnterAmount;

  /// The empty choice in a pick list in the table row editor.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get planning_tableNoAnswer;

  /// Shown in a table row editor date field when no date is set.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get planning_tableNoDate;

  /// Tooltip of the button that clears a date field in the table row editor.
  ///
  /// In en, this message translates to:
  /// **'Clear {column}'**
  String planning_tableClearField(String column);

  /// Segment in the table row editor's person field for the current user.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get planning_tableMe;

  /// Segment in the table row editor's person field for a partner with no name.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get planning_tablePartner;

  /// A choice value in the table row editor that the column no longer offers.
  ///
  /// In en, this message translates to:
  /// **'{option} (removed)'**
  String planning_tableRemovedOption(String option);

  /// Label of a column's name field in the column editor, and the fallback name of an unnamed date column.
  ///
  /// In en, this message translates to:
  /// **'Column {n}'**
  String planning_tableColumnN(int n);

  /// Switch in the column editor that turns a table with a date column into a day-by-day plan.
  ///
  /// In en, this message translates to:
  /// **'Group by day'**
  String get planning_tableGroupByDay;

  /// Label of a choice option's field in the column editor.
  ///
  /// In en, this message translates to:
  /// **'Option {n}'**
  String planning_tableOptionN(int n);

  /// Tooltip of the disabled remove button of a choice option that rows still use.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get planning_tableOptionInUse;

  /// Tooltip of the button that removes a choice option in the column editor.
  ///
  /// In en, this message translates to:
  /// **'Remove option'**
  String get planning_tableRemoveOption;

  /// Button in the column editor that adds an answer to a choice column.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get planning_tableAddOption;

  /// Column type name in the column editor.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get planning_tableTypeText;

  /// Column type name in the column editor.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get planning_tableTypeNumber;

  /// Column type name in the column editor.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get planning_tableTypeMoney;

  /// Column type name in the column editor.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get planning_tableTypeDate;

  /// Column type name in the column editor for a tick box column.
  ///
  /// In en, this message translates to:
  /// **'Yes / no'**
  String get planning_tableTypeYesNo;

  /// Column type name in the column editor for a column that picks one of the two people.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get planning_tableTypePerson;

  /// Column type name in the column editor for a column with a list of answers.
  ///
  /// In en, this message translates to:
  /// **'Choice'**
  String get planning_tableTypeChoice;

  /// Column type name in the column editor for a column of contact cards.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get planning_tableTypeContact;

  /// Error under a choice column's options: an option that rows use was left empty.
  ///
  /// In en, this message translates to:
  /// **'Name every option in use'**
  String get planning_tableOptionsNameEvery;

  /// Error under a choice column's options when it has none.
  ///
  /// In en, this message translates to:
  /// **'Add at least one option'**
  String get planning_tableOptionsAddOne;

  /// Error under a choice column's options when two have the same name.
  ///
  /// In en, this message translates to:
  /// **'Options must differ'**
  String get planning_tableOptionsDiffer;

  /// Error under a column name field in the column editor when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Name this column'**
  String get planning_tableNameColumn;

  /// Tooltip of the button that removes a column in the column editor.
  ///
  /// In en, this message translates to:
  /// **'Remove column'**
  String get planning_tableRemoveColumn;

  /// Note in the column editor explaining why Contact is no longer offered as a column type.
  ///
  /// In en, this message translates to:
  /// **'A table can have up to {max} Contact columns.'**
  String planning_tableMaxContactColumns(int max);

  /// Button in the column editor that adds a column.
  ///
  /// In en, this message translates to:
  /// **'Add column'**
  String get planning_tableAddColumn;

  /// Planning date night plan: the quiet info note shown in an empty Memories block, saying what goes there.
  ///
  /// In en, this message translates to:
  /// **'Keep the moments from this date here: the photos and videos you took together. Already shared them online? Just add the link. You can find this date again on your calendar and map.'**
  String get planning_infoMemoriesNote;

  /// Planning date night plan: the quiet info note under the Idea link block, saying what the link is for.
  ///
  /// In en, this message translates to:
  /// **'Saw a date like this online? Add the link to the post, video or photo that gave you the idea, so you can both look back at it while you plan.'**
  String get planning_infoIdeaLinkNote;

  /// Planning plan screen: underlined link at the end of the template guide note at the foot of a plan; opens the full guide.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get planning_notesReadMore;

  /// Planning plan screen: screen reader label of the Read more link under the guide note; names the guide it opens.
  ///
  /// In en, this message translates to:
  /// **'Read more: {title}'**
  String planning_notesReadMoreSemantics(String title);

  /// Planning checklist item: title of the sheet where you hand back an item your partner asked you to do.
  ///
  /// In en, this message translates to:
  /// **'Hand it back'**
  String get planning_metaHandBackTitle;

  /// Planning checklist item: label of the optional note field in the hand-it-back sheet.
  ///
  /// In en, this message translates to:
  /// **'A note (optional)'**
  String get planning_metaHandBackLabel;

  /// Planning checklist item: example text inside the optional note field when handing an item back.
  ///
  /// In en, this message translates to:
  /// **'Busy this week'**
  String get planning_metaHandBackHint;

  /// Planning checklist item: the due date line under an item.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String planning_metaDue(String date);

  /// Planning checklist item: screen reader label of the take-turns mark on a repeating item; the turn is 'Your turn' or the partner's turn.
  ///
  /// In en, this message translates to:
  /// **'Repeats, taking turns, {turn}'**
  String planning_metaRepeatsTurnsSemantics(String turn);

  /// Planning checklist item: screen reader label of the repeat icon on an item that repeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get planning_metaRepeats;

  /// Planning checklist item: screen reader label of the notes icon on an item that has notes.
  ///
  /// In en, this message translates to:
  /// **'Has notes'**
  String get planning_metaHasNotes;

  /// Planning checklist item: screen reader label of the contact (who to call) shown on an item.
  ///
  /// In en, this message translates to:
  /// **'Contact: {name}'**
  String planning_metaContactSemantics(String name);

  /// Planning checklist item: screen reader label of the sub-steps progress shown as done/total.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, one{{done} of {total} step done} other{{done} of {total} steps done}}'**
  String planning_metaStepsDoneSemantics(int done, int total);

  /// Planning checklist item: who ticked the item off; the name is a first name, 'You' or 'Your partner'.
  ///
  /// In en, this message translates to:
  /// **'{name} ticked this'**
  String planning_metaTickedThis(String name);

  /// Planning checklist item: shown on an item you ticked when your partner sent a heart for it.
  ///
  /// In en, this message translates to:
  /// **'{name} sent a heart'**
  String planning_metaSentHeart(String name);

  /// Planning checklist item: shown on an item you asked your partner to do, while they have not answered.
  ///
  /// In en, this message translates to:
  /// **'Asked {name}'**
  String planning_metaAsked(String name);

  /// Planning checklist item: shown when your partner handed back an item you asked them to do, without a note.
  ///
  /// In en, this message translates to:
  /// **'{name} handed this back'**
  String planning_metaHandedBack(String name);

  /// Planning checklist item: shown when your partner handed back an item you asked them to do, with their note.
  ///
  /// In en, this message translates to:
  /// **'{name} handed this back: {note}'**
  String planning_metaHandedBackNote(String name, String note);

  /// Planning checklist item: shown when your partner asked you to do the item; Accept and Hand back buttons follow.
  ///
  /// In en, this message translates to:
  /// **'{name} asked you'**
  String planning_metaAskedYou(String name);

  /// Planning checklist item: button to hand back an item your partner asked you to do.
  ///
  /// In en, this message translates to:
  /// **'Hand back'**
  String get planning_metaHandBack;

  /// Planning checklist item: tooltip of the heart button after you sent a heart; tapping takes it back.
  ///
  /// In en, this message translates to:
  /// **'Heart sent'**
  String get planning_metaHeartSent;

  /// Planning checklist item: tooltip of the heart button on your partner's ticked item.
  ///
  /// In en, this message translates to:
  /// **'Send a heart'**
  String get planning_metaSendHeart;

  /// Planning home and Recent screen: screen reader label of the pin icon on a pinned plan, and the heading of the pinned group.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get planning_recentPinned;

  /// Planning home: heading of the list of recently used plans.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get planning_recentTitle;

  /// Planning home Recent: button that opens the full list of plans.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get planning_recentSeeAll;

  /// Planning couples journal search: hint inside the search field.
  ///
  /// In en, this message translates to:
  /// **'Search your plans'**
  String get planning_searchHint;

  /// Planning couples journal search: title shown before anything is typed.
  ///
  /// In en, this message translates to:
  /// **'Search your couples journal'**
  String get planning_searchPromptTitle;

  /// Planning couples journal search: line under the title, saying what search covers and that it needs internet.
  ///
  /// In en, this message translates to:
  /// **'Find words in your plans: titles, notes and list items. It needs a connection.'**
  String get planning_searchPromptSubtitle;

  /// Planning couples journal search: reassurance shown under the error when a search could not run.
  ///
  /// In en, this message translates to:
  /// **'Your plans are still here when you clear the search.'**
  String get planning_searchFailedSubtitle;

  /// Planning reminder snooze sheet: title, offered after opening a plan from a reminder notification.
  ///
  /// In en, this message translates to:
  /// **'Remind me again'**
  String get planning_snoozeTitle;

  /// Planning reminder snooze sheet: button that closes the sheet without a new reminder.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get planning_snoozeNotNow;

  /// Planning reminder snooze sheet: option to be reminded again in one hour; the time is shown under it.
  ///
  /// In en, this message translates to:
  /// **'In 1 hour'**
  String get planning_snoozeInHour;

  /// Planning reminder snooze sheet: option to be reminded again at 09:00 tomorrow; the time is shown under it.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow morning'**
  String get planning_snoozeTomorrow;

  /// Planning budget pie chart: screen reader label of the chart; the currency code of the plan.
  ///
  /// In en, this message translates to:
  /// **'Spending breakdown in {currency}'**
  String planning_spendSemantics(String currency);

  /// Planning budget pie chart: legend entry for the amount already paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get planning_spendPaid;

  /// Planning budget pie chart: legend entry for the amount planned but not yet paid.
  ///
  /// In en, this message translates to:
  /// **'Not yet paid'**
  String get planning_spendUnpaid;

  /// Planning spending pie chart legend: amounts counted from a table, shopping list or wishlist the budget counts, which are neither paid nor unpaid expenses.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get planning_spendCounted;

  /// Planning budget pie chart: legend entry for the part of the budget not yet used.
  ///
  /// In en, this message translates to:
  /// **'Left in budget'**
  String get planning_spendLeft;

  /// Planning template guide (manual-style sheet): subtitle of the first section, which explains what the plan is for.
  ///
  /// In en, this message translates to:
  /// **'What it\'s for'**
  String get planning_guideAboutSubtitle;

  /// Planning template guide: title of the numbered steps section.
  ///
  /// In en, this message translates to:
  /// **'How to use it'**
  String get planning_guideStepsTitle;

  /// Planning template guide: title of the section that explains the plan's blocks; the thing is the kind of plan in lower case.
  ///
  /// In en, this message translates to:
  /// **'The blocks in your {thing}'**
  String planning_guideBlocksTitle(String thing);

  /// Planning template guide: title of the tips section.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get planning_guideTipsTitle;

  /// Planning plans list: screen reader label while the plans load.
  ///
  /// In en, this message translates to:
  /// **'Loading plans'**
  String get planning_skeletonLoadingPlans;

  /// Planning event plan cover: title of the rename sheet and screen reader hint on the event name.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get planning_coverRename;

  /// Planning event plan cover: label of the name field in the rename sheet.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get planning_coverRenameLabel;

  /// Planning event plan cover: screen reader hint on the kind pill under the event name.
  ///
  /// In en, this message translates to:
  /// **'Change the kind of event'**
  String get planning_coverChangeKindHint;

  /// Planning event plan cover: shown on the kind pill when no kind is chosen yet, and as the title of the kind picker sheet.
  ///
  /// In en, this message translates to:
  /// **'What kind of event?'**
  String get planning_coverKindPrompt;

  /// Planning plan row menu, swipe action and screen reader action: pin the plan to the top.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get planning_entryPin;

  /// Planning plan row menu, swipe action and screen reader action: remove the pin from the plan.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get planning_entryUnpin;

  /// Planning plan row menu, swipe action and screen reader action: delete the plan.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get planning_entryDelete;

  /// Planning plan row menu and screen reader action: send the plan to the partner in chat.
  ///
  /// In en, this message translates to:
  /// **'Send in chat'**
  String get planning_entrySendInChat;

  /// Planning plan row: snackbar after deleting a plan, with an Undo action.
  ///
  /// In en, this message translates to:
  /// **'Deleted {title}'**
  String planning_entryDeleted(String title);

  /// Planning plan row: snackbar action that restores the deleted plan.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get planning_entryUndo;

  /// Planning text ribbon: tooltip of the swatch that clears the highlight.
  ///
  /// In en, this message translates to:
  /// **'No highlight'**
  String get planning_ribbonHighlightNone;

  /// Planning text ribbon: tooltip of the swatch that resets the text colour.
  ///
  /// In en, this message translates to:
  /// **'Default text colour'**
  String get planning_ribbonTextColourDefault;

  /// Planning text ribbon: tooltip of a highlight colour swatch; color is a lower-case colour name such as yellow.
  ///
  /// In en, this message translates to:
  /// **'Highlight {color}'**
  String planning_ribbonHighlightToken(String color);

  /// Planning text ribbon: tooltip of a text colour swatch; color is a lower-case colour name such as blue.
  ///
  /// In en, this message translates to:
  /// **'Text {color}'**
  String planning_ribbonTextToken(String color);

  /// Planning text ribbon: colour name yellow, in lower case, used inside the swatch tooltips.
  ///
  /// In en, this message translates to:
  /// **'yellow'**
  String get planning_ribbonColorYellow;

  /// Planning text ribbon: colour name green, in lower case, used inside the swatch tooltips.
  ///
  /// In en, this message translates to:
  /// **'green'**
  String get planning_ribbonColorGreen;

  /// Planning text ribbon: colour name blue, in lower case, used inside the swatch tooltips.
  ///
  /// In en, this message translates to:
  /// **'blue'**
  String get planning_ribbonColorBlue;

  /// Planning text ribbon: colour name pink, in lower case, used inside the swatch tooltips.
  ///
  /// In en, this message translates to:
  /// **'pink'**
  String get planning_ribbonColorPink;

  /// Planning text ribbon: colour name purple, in lower case, used inside the swatch tooltips.
  ///
  /// In en, this message translates to:
  /// **'purple'**
  String get planning_ribbonColorPurple;

  /// Planning text ribbon: title of the sheet that picks normal text or a heading.
  ///
  /// In en, this message translates to:
  /// **'Paragraph style'**
  String get planning_ribbonParagraphStyle;

  /// Planning text ribbon: paragraph style option for ordinary text.
  ///
  /// In en, this message translates to:
  /// **'Normal text'**
  String get planning_ribbonNormalText;

  /// Planning text ribbon: paragraph style option for a heading of level 1, 2 or 3.
  ///
  /// In en, this message translates to:
  /// **'Heading {level}'**
  String planning_ribbonHeadingLevel(int level);

  /// Planning text ribbon: snackbar when text size is tapped while the cursor is in a heading.
  ///
  /// In en, this message translates to:
  /// **'Headings have their own size. Choose Normal text in Heading to size it.'**
  String get planning_ribbonHeadingsOwnSize;

  /// Planning text ribbon: title of the text size sheet and tooltip of its toolbar button.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get planning_ribbonTextSize;

  /// Planning text ribbon: text size option, small.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get planning_ribbonSizeSmall;

  /// Planning text ribbon: text size option, normal (clears the size).
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get planning_ribbonSizeNormal;

  /// Planning text ribbon: text size option, large.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get planning_ribbonSizeLarge;

  /// Planning text ribbon: text size option, huge.
  ///
  /// In en, this message translates to:
  /// **'Huge'**
  String get planning_ribbonSizeHuge;

  /// Planning text ribbon: hint shown on the Home tab while no text is being edited.
  ///
  /// In en, this message translates to:
  /// **'Tap into text to format it'**
  String get planning_ribbonTapIntoText;

  /// Planning text ribbon: tooltip of the toolbar button that opens the paragraph style sheet.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get planning_ribbonHeading;

  /// Planning text ribbon: tooltip of the toolbar button that opens the highlight colours.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get planning_ribbonHighlight;

  /// Planning text ribbon: tooltip of the toolbar button that opens the text colours.
  ///
  /// In en, this message translates to:
  /// **'Text colour'**
  String get planning_ribbonTextColour;

  /// Planning text ribbon: tab that formats the text under the cursor.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get planning_ribbonHome;

  /// Planning text ribbon: tab that adds a block to the plan.
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get planning_ribbonInsert;

  /// Bill amount sheet: error under the amount field when what was typed is not an amount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 250'**
  String get planning_billAmountError;

  /// Bill amount sheet: label of the amount field.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get planning_billAmountLabel;

  /// Bill amount sheet: label of the pick for which member paid the top-up.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get planning_billAmountPaidBy;

  /// Bill spending view: names the signed-in person in the line saying who paid what.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get planning_billSpendYou;

  /// Bill spending view: the Month choice of the period switch.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get planning_billSpendMonth;

  /// Bill spending view: the Quarter (three months) choice of the period switch.
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get planning_billSpendQuarter;

  /// Bill spending view: the Year choice of the period switch.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get planning_billSpendYear;

  /// Bill spending view: tooltip of the arrow that goes to the earlier period.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get planning_billSpendPrevious;

  /// Bill spending view: tooltip of the arrow that goes to the later period.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get planning_billSpendNext;

  /// Bill spending view: shown when the spending for the period could not be loaded, next to Try again.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load what was spent.'**
  String get planning_billSpendLoadError;

  /// Bill spending view: screen reader label of the loading skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading what was spent'**
  String get planning_billSpendLoading;

  /// Bill spending view: empty state when no bill was paid in the chosen month, quarter or year.
  ///
  /// In en, this message translates to:
  /// **'Nothing paid in this period.'**
  String get planning_billSpendEmpty;

  /// Bill spending view: title of the row with the total spent in the period.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get planning_billSpendTotal;

  /// Plan blocks: name of the Text block, in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get planning_toolTrayText;

  /// Plan blocks: name of the Checklist block, in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get planning_toolTrayChecklist;

  /// Plan blocks: name of the Date block, in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get planning_toolTrayDate;

  /// Plan blocks: name of the Table block, in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get planning_toolTrayTable;

  /// Plan blocks: name of the Photos block, in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get planning_toolTrayPhotos;

  /// Plan blocks: name of the Link block, in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get planning_toolTrayLink;

  /// Plan blocks: name of the Place block, in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get planning_toolTrayPlace;

  /// Plan blocks: name of the Expenses block, in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get planning_toolTrayExpenses;

  /// Plan blocks: name of the Budget block, in the Insert tray, as its default heading, as its first tab (beside Breakdown) and as the screen reader name of its gauge.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get planning_toolTrayBudget;

  /// Plan blocks: name of the Date poll block (partners vote on dates), in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Date poll'**
  String get planning_toolTrayDatePoll;

  /// Plan blocks: name of the Countdown block, in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get planning_toolTrayCountdown;

  /// Plan blocks: name of the Progress block, in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get planning_toolTrayProgress;

  /// Plan blocks: name of the Dual clock block (both partners' local times), in the Insert tray and as its default heading.
  ///
  /// In en, this message translates to:
  /// **'Dual clock'**
  String get planning_toolTrayDualClock;

  /// Plan blocks: name of the Contacts block (who to call for this plan), in the Insert tray.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get planning_toolTrayContacts;

  /// Plan blocks: name of the Wishlist block, in the Insert tray.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get planning_toolTrayWishlist;

  /// Plan blocks: name of the pick list block where each partner hearts options privately, in the Insert tray.
  ///
  /// In en, this message translates to:
  /// **'Heart privately'**
  String get planning_toolTrayPickList;

  /// Plan blocks: generic name for a block of a kind this app version does not know.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get planning_toolTrayBlock;

  /// Conflict sheet: default title when the partner saved a newer version of what is being edited.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed this'**
  String get planning_conflictTitle;

  /// Conflict sheet: heading above the partner's version of the text.
  ///
  /// In en, this message translates to:
  /// **'Their version:'**
  String get planning_conflictTheirVersion;

  /// Conflict sheet: heading above the signed-in person's own version of the text.
  ///
  /// In en, this message translates to:
  /// **'Your version:'**
  String get planning_conflictYourVersion;

  /// Conflict sheet: shown in place of a version that has no text.
  ///
  /// In en, this message translates to:
  /// **'(empty)'**
  String get planning_conflictEmpty;

  /// Conflict sheet: button that keeps my version and replaces the partner's.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get planning_conflictKeepMine;

  /// Conflict sheet: button that takes the partner's version and drops mine.
  ///
  /// In en, this message translates to:
  /// **'Use theirs'**
  String get planning_conflictUseTheirs;

  /// Conflict sheet: button that copies my version to the clipboard, then takes the partner's.
  ///
  /// In en, this message translates to:
  /// **'Copy mine, then use theirs'**
  String get planning_conflictCopyMine;

  /// Date block: snackbar when saving a date failed because the partner changed it first.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed this date. Showing theirs.'**
  String get planning_dateBlockChanged;

  /// Date block: choice row that sets one date.
  ///
  /// In en, this message translates to:
  /// **'A single date'**
  String get planning_dateBlockSingle;

  /// Date block: choice row that sets a start and an end date.
  ///
  /// In en, this message translates to:
  /// **'A start and an end date'**
  String get planning_dateBlockRange;

  /// Date block: choice row that removes the date.
  ///
  /// In en, this message translates to:
  /// **'Remove the date'**
  String get planning_dateBlockRemove;

  /// Date block: screen reader hint on the date text, which opens the choices.
  ///
  /// In en, this message translates to:
  /// **'Change or remove the date'**
  String get planning_dateBlockEditHint;

  /// Date block: default heading when no date is set yet, which asks for one.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get planning_dateBlockPick;

  /// Date poll block: button and picker title for suggesting a range of dates to vote on.
  ///
  /// In en, this message translates to:
  /// **'Suggest dates'**
  String get planning_datePollSuggest;

  /// Date poll block: snackbar after a suggested date option was deleted (has an Undo action).
  ///
  /// In en, this message translates to:
  /// **'Dates removed'**
  String get planning_datePollRemoved;

  /// Date poll block: empty state before any date was suggested.
  ///
  /// In en, this message translates to:
  /// **'Suggest a few dates and vote on what works.'**
  String get planning_datePollEmpty;

  /// Date poll block: screen reader label of a member's initials, meaning the option works for that member.
  ///
  /// In en, this message translates to:
  /// **'Works for {name}'**
  String planning_datePollWorksFor(String name);

  /// Date poll block: chip to mark a date option as working for me.
  ///
  /// In en, this message translates to:
  /// **'Works for me'**
  String get planning_datePollWorksForMe;

  /// Dual clock block: shown while the partner is not sharing their location.
  ///
  /// In en, this message translates to:
  /// **'Your partner\'s time shows here when they share their location.'**
  String get planning_dualClockWaiting;

  /// Dual clock block: caption under my own local time.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get planning_dualClockYou;

  /// Dual clock block: caption under the partner's local time, and the title when their city is unknown.
  ///
  /// In en, this message translates to:
  /// **'Them'**
  String get planning_dualClockThem;

  /// Done shopping sheet: title of the sheet that asks what the shop came to.
  ///
  /// In en, this message translates to:
  /// **'Done shopping'**
  String get planning_doneShoppingTitle;

  /// Done shopping sheet: label of the field for the shop's total.
  ///
  /// In en, this message translates to:
  /// **'What it came to'**
  String get planning_doneShoppingTotalLabel;

  /// Done shopping sheet: error when it is logged as an expense but no total was typed.
  ///
  /// In en, this message translates to:
  /// **'Type the total'**
  String get planning_doneShoppingTotalError;

  /// Done shopping sheet: switch to log the shop's total as a shared expense.
  ///
  /// In en, this message translates to:
  /// **'Log it as a shared expense'**
  String get planning_doneShoppingLog;

  /// Done shopping sheet: where the expense is logged when the trip is unknown (started offline); the server decides.
  ///
  /// In en, this message translates to:
  /// **'Goes to Home & bills if you have it, or this plan\'s expenses'**
  String get planning_doneShoppingGoesUnknown;

  /// Done shopping sheet: the expense is logged to a bill line in Home & bills.
  ///
  /// In en, this message translates to:
  /// **'Goes to {title} in Home & bills'**
  String planning_doneShoppingGoesBills(String title);

  /// Done shopping sheet: the expense is logged in this plan's expenses block.
  ///
  /// In en, this message translates to:
  /// **'Goes to this plan\'s expenses'**
  String get planning_doneShoppingGoesPlan;

  /// Goal check-in: the Great feeling chip, with its face.
  ///
  /// In en, this message translates to:
  /// **'Great 😄'**
  String get planning_goalFeelingGreat;

  /// Goal check-in: the Good feeling chip, with its face.
  ///
  /// In en, this message translates to:
  /// **'Good 🙂'**
  String get planning_goalFeelingGood;

  /// Goal check-in: the Okay feeling chip, with its face.
  ///
  /// In en, this message translates to:
  /// **'Okay 😐'**
  String get planning_goalFeelingOkay;

  /// Goal check-in: the Hard feeling chip, with its face.
  ///
  /// In en, this message translates to:
  /// **'Hard 😕'**
  String get planning_goalFeelingHard;

  /// Goal check-in sheet: title.
  ///
  /// In en, this message translates to:
  /// **'How\'s it going?'**
  String get planning_goalCheckinTitle;

  /// Goal check-in sheet: label of the one-line field about this week.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get planning_goalCheckinLabel;

  /// Goal check-in sheet: placeholder of the one-line field.
  ///
  /// In en, this message translates to:
  /// **'One line about this week'**
  String get planning_goalCheckinHint;

  /// Goal check-in sheet: button that deletes my check-in for this week.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get planning_goalCheckinDelete;

  /// Goal reached card: the title prefilled when sharing the reached goal as a win (cut to 80 characters).
  ///
  /// In en, this message translates to:
  /// **'We reached: {title}'**
  String planning_goalReachedWinTitle(String title);

  /// Goal reached card: heading of the card at the top of the plan.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get planning_goalReachedTitle;

  /// Goal reached card: says the couple reached the goal; couple is the chosen couple name.
  ///
  /// In en, this message translates to:
  /// **'{couple} reached \"{title}\"'**
  String planning_goalReachedBody(String couple, String title);

  /// Goal reached card: button that opens Share a win.
  ///
  /// In en, this message translates to:
  /// **'Share a win'**
  String get planning_goalReachedShare;

  /// Goal reached card: button that closes the card.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get planning_goalReachedClose;

  /// Place block: button to pick the place, shown while none is set.
  ///
  /// In en, this message translates to:
  /// **'Choose a place'**
  String get planning_placeBlockChoose;

  /// Place block: tooltip of the edit button next to the chosen place.
  ///
  /// In en, this message translates to:
  /// **'Change place'**
  String get planning_placeBlockChange;

  /// Place block: button that opens the place in the phone's maps app.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get planning_placeBlockOpenMaps;

  /// Place picker: shown when the place search failed; the typed name can still be used.
  ///
  /// In en, this message translates to:
  /// **'Search isn\'t available right now. You can still save the name.'**
  String get planning_placeBlockSearchUnavailable;

  /// Place picker: row that keeps what was typed as the place name.
  ///
  /// In en, this message translates to:
  /// **'Use \"{typed}\"'**
  String planning_placeBlockUseTyped(String typed);

  /// Place picker: subtitle of the row that keeps the typed name with no map location.
  ///
  /// In en, this message translates to:
  /// **'Without a map pin'**
  String get planning_placeBlockNoPin;

  /// Category editor sheet: title when changing an existing category.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get planning_categoryEditorEdit;

  /// Category editor sheet: label of the category name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get planning_categoryEditorName;

  /// Category editor sheet: example name shown as the field's placeholder.
  ///
  /// In en, this message translates to:
  /// **'Moving house'**
  String get planning_categoryEditorNameHint;

  /// Category editor sheet: heading above the icon choices.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get planning_categoryEditorIconHeading;

  /// Category editor sheet: screen reader label of one icon choice; name is the icon's own name.
  ///
  /// In en, this message translates to:
  /// **'Icon {name}'**
  String planning_categoryEditorIconLabel(String name);

  /// Category editor sheet: heading above the colour choices.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get planning_categoryEditorColourHeading;

  /// Category editor sheet: screen reader label of one colour choice; name is the colour's own name.
  ///
  /// In en, this message translates to:
  /// **'Colour {name}'**
  String planning_categoryEditorColourLabel(String name);

  /// Start a plan sheet (from the calendar's +): title.
  ///
  /// In en, this message translates to:
  /// **'Start a plan'**
  String get planning_startPlanTitle;

  /// Start a plan sheet: explains that the chosen kind of plan opens in Planning.
  ///
  /// In en, this message translates to:
  /// **'Which kind of plan? It opens in Planning, ready for lists, a budget and a countdown.'**
  String get planning_startPlanIntro;

  /// Start a plan sheet: shown when the categories could not be loaded, next to Try again.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your plans.'**
  String get planning_startPlanLoadError;

  /// Planning category row: how many plans are in the category.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} plan} other{{count} plans}}'**
  String planning_categoryTilePlans(int count);

  /// Planning category row: tooltip of the menu button; name is the category name.
  ///
  /// In en, this message translates to:
  /// **'More for {name}'**
  String planning_categoryTileMore(String name);

  /// Planning category row menu: opens the category.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get planning_categoryTileOpen;

  /// Planning category row menu: moves the category up the list.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get planning_categoryTileMoveUp;

  /// Planning category row menu: moves the category down the list.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get planning_categoryTileMoveDown;

  /// Planning category row menu: hides the category from the list.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get planning_categoryTileHide;

  /// Planning category row menu: brings a hidden category back.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get planning_categoryTileShow;

  /// Plan contact field: row (and sheet title) for adding a contact when none is set.
  ///
  /// In en, this message translates to:
  /// **'Add a contact'**
  String get planning_contactFieldAdd;

  /// Plan contact field: title of the contact form when a contact is already set.
  ///
  /// In en, this message translates to:
  /// **'Edit contact'**
  String get planning_contactFieldEdit;

  /// Plan contact field: save button of the contact form when adding a new contact.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get planning_contactFieldAddSave;

  /// Plan contact field: subtitle under a table column's name when it has no contact.
  ///
  /// In en, this message translates to:
  /// **'No contact yet'**
  String get planning_contactFieldNone;

  /// Plan contact field: tooltip of the clear button; name is the contact's name.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String planning_contactFieldRemove(String name);

  /// Plan contact: tooltip of the call button; name is the contact's name.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String planning_contactCall(String name);

  /// Plan contact chip: screen reader hint on a contact name in a table cell.
  ///
  /// In en, this message translates to:
  /// **'Opens what you can do with this contact'**
  String get planning_contactChipHint;

  /// Snackbar after choosing when to be reminded again about a checklist item.
  ///
  /// In en, this message translates to:
  /// **'We\'ll remind you again.'**
  String get planning_entScrRemindAgain;

  /// Snackbar when an edit made offline was removed by the partner; name is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'Something you changed offline was removed by {name}.'**
  String planning_entScrOfflineRemoved(String name);

  /// Snackbar when an edit made offline was removed by the partner, when their name is not known.
  ///
  /// In en, this message translates to:
  /// **'Something you changed offline was removed by your partner.'**
  String get planning_entScrOfflineRemovedNoName;

  /// Title of the sheet that asks which version to keep when the partner edited the same item; name is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'{name} changed this too'**
  String planning_entScrConflictTitle(String name);

  /// Title of the sheet that asks which version to keep when the partner edited the same item, when their name is not known.
  ///
  /// In en, this message translates to:
  /// **'Your partner changed this too'**
  String get planning_entScrConflictTitleNoName;

  /// Snackbar after a plan is put away gently; Done & archived is the list where it now sits.
  ///
  /// In en, this message translates to:
  /// **'Put away. It\'s in Done & archived.'**
  String get planning_entScrPutAwaySnack;

  /// Action on the snackbars after a plan or a block is removed.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get planning_entScrUndo;

  /// Snackbar after a plan is deleted; title is the plan's title.
  ///
  /// In en, this message translates to:
  /// **'Deleted {title}'**
  String planning_entScrDeleted(String title);

  /// Snackbar after a block is removed from a plan.
  ///
  /// In en, this message translates to:
  /// **'Block removed'**
  String get planning_entScrBlockRemoved;

  /// Title of the dialog that asks for a web address to add as a link block.
  ///
  /// In en, this message translates to:
  /// **'Add a link'**
  String get planning_entScrAddLinkTitle;

  /// Field label in the add a link dialog.
  ///
  /// In en, this message translates to:
  /// **'Web address'**
  String get planning_entScrAddLinkLabel;

  /// Example web address shown as the hint in the add a link dialog.
  ///
  /// In en, this message translates to:
  /// **'airbnb.com/rooms/…'**
  String get planning_entScrAddLinkHint;

  /// Title of the sheet that asks what a new pick list is for.
  ///
  /// In en, this message translates to:
  /// **'What are you choosing?'**
  String get planning_entScrChoosingTitle;

  /// Option in the pick list sheet: choosing names (for example for a baby).
  ///
  /// In en, this message translates to:
  /// **'Names'**
  String get planning_entScrChoosingNames;

  /// Subtitle of the Names option: private likes until both partners pick the same one.
  ///
  /// In en, this message translates to:
  /// **'Hearts stay private until you both love one'**
  String get planning_entScrChoosingNamesHint;

  /// Option in the pick list sheet: choosing ideas.
  ///
  /// In en, this message translates to:
  /// **'Ideas'**
  String get planning_entScrChoosingIdeas;

  /// Subtitle of the Ideas option: private likes until both partners pick the same one.
  ///
  /// In en, this message translates to:
  /// **'Likes stay private until you both like one'**
  String get planning_entScrChoosingIdeasHint;

  /// Option when adding a goal: save money toward a target.
  ///
  /// In en, this message translates to:
  /// **'Saving money'**
  String get planning_entScrGoalMoney;

  /// Subtitle of the Saving money goal option.
  ///
  /// In en, this message translates to:
  /// **'Add amounts toward a target'**
  String get planning_entScrGoalMoneyHint;

  /// Option when adding a goal: count things.
  ///
  /// In en, this message translates to:
  /// **'Counting something'**
  String get planning_entScrGoalCount;

  /// Subtitle of the Counting something goal option, with examples.
  ///
  /// In en, this message translates to:
  /// **'Workouts, books, nights cooked at home'**
  String get planning_entScrGoalCountHint;

  /// Option when adding a goal: follow the plan's checklist.
  ///
  /// In en, this message translates to:
  /// **'Following a checklist'**
  String get planning_entScrGoalChecklist;

  /// Subtitle of the Following a checklist goal option.
  ///
  /// In en, this message translates to:
  /// **'Fills up as this plan\'s checklist is ticked'**
  String get planning_entScrGoalChecklistHint;

  /// Shown in place of a block type this version of the app does not know.
  ///
  /// In en, this message translates to:
  /// **'This block needs a newer version of Attune.'**
  String get planning_entScrNewerVersion;

  /// Tooltip of the search button on the date ideas page.
  ///
  /// In en, this message translates to:
  /// **'Search ideas'**
  String get planning_entScrSearchIdeas;

  /// Tooltip of the three-dot menu button on a plan's page.
  ///
  /// In en, this message translates to:
  /// **'Plan options'**
  String get planning_entScrPlanOptions;

  /// Plan menu item that sends the plan as a card in the couple's chat.
  ///
  /// In en, this message translates to:
  /// **'Send in chat'**
  String get planning_entScrMenuSendInChat;

  /// Plan menu item that marks the plan done.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get planning_entScrMenuDone;

  /// Plan menu item that makes a done or archived plan active again.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get planning_entScrMenuReopen;

  /// Plan menu item that archives the plan quietly, with no notice to anyone.
  ///
  /// In en, this message translates to:
  /// **'Put away gently'**
  String get planning_entScrMenuPutAway;

  /// Plan menu item that copies the plan into a new one.
  ///
  /// In en, this message translates to:
  /// **'Start next one'**
  String get planning_entScrMenuNext;

  /// Plan menu item that starts splitting the plan's costs between the two of you.
  ///
  /// In en, this message translates to:
  /// **'Split costs'**
  String get planning_entScrMenuSplitOn;

  /// Plan menu item that stops splitting the plan's costs.
  ///
  /// In en, this message translates to:
  /// **'Stop splitting costs'**
  String get planning_entScrMenuSplitOff;

  /// Checked plan menu item: whether to be told when the partner changes the plan; name is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'Tell me when {name} changes this plan'**
  String planning_entScrMenuTellMe(String name);

  /// Checked plan menu item: whether to be told when the partner changes the plan, when their name is not known.
  ///
  /// In en, this message translates to:
  /// **'Tell me when your partner changes this plan'**
  String get planning_entScrMenuTellMeNoName;

  /// Menu item that deletes the plan or a block.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get planning_entScrMenuDelete;

  /// Screen reader label while a plan loads.
  ///
  /// In en, this message translates to:
  /// **'Loading plan'**
  String get planning_entScrLoadingPlan;

  /// Tooltip of the menu button on a block; name is the block's title or type.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String planning_entScrBlockOptions(String name);

  /// Block menu item that edits a link block's address.
  ///
  /// In en, this message translates to:
  /// **'Edit link'**
  String get planning_entScrBlockEditLink;

  /// Block menu item that changes a goal's kind.
  ///
  /// In en, this message translates to:
  /// **'Change kind'**
  String get planning_entScrBlockChangeKind;

  /// Checked block menu item: whether a goal asks how it is going each week.
  ///
  /// In en, this message translates to:
  /// **'Weekly check-in'**
  String get planning_entScrBlockCheckin;

  /// Block menu item that moves the block up the page.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get planning_entScrBlockUp;

  /// Block menu item that moves the block down the page.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get planning_entScrBlockDown;

  /// Expenses block menu item: order lines by due date.
  ///
  /// In en, this message translates to:
  /// **'Due soonest'**
  String get planning_entScrSortDue;

  /// Expenses block menu item: order lines as they were added.
  ///
  /// In en, this message translates to:
  /// **'Order added'**
  String get planning_entScrSortAdded;

  /// Expenses block menu item: order lines by amount, smallest first.
  ///
  /// In en, this message translates to:
  /// **'Lowest to highest'**
  String get planning_entScrSortLowest;

  /// Expenses block menu item: order lines by amount, largest first.
  ///
  /// In en, this message translates to:
  /// **'Highest to lowest'**
  String get planning_entScrSortHighest;

  /// Expenses block menu item: show lines paid by either of you.
  ///
  /// In en, this message translates to:
  /// **'Paid by anyone'**
  String get planning_entScrPaidByAnyone;

  /// Expenses block menu item: only show lines paid by this person.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name}'**
  String planning_entScrPaidBy(String name);

  /// Pill on a plan: how many offline changes have not reached the server yet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 change waiting to sync} other{{count} changes waiting to sync}}'**
  String planning_entScrChangesWaiting(int count);

  /// Button next to the waiting changes pill that tries to send them again.
  ///
  /// In en, this message translates to:
  /// **'Retry sync'**
  String get planning_entScrRetrySync;

  /// Pill on a plan: how many offline changes were rejected by the server.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 change couldn\'t be saved} other{{count} changes couldn\'t be saved}}'**
  String planning_entScrChangesDropped(int count);

  /// Banner on a category's template page.
  ///
  /// In en, this message translates to:
  /// **'Template. New plans start from this.'**
  String get planning_entScrTemplateNote;

  /// Screen reader hint of the date pill, which scrolls to the date block.
  ///
  /// In en, this message translates to:
  /// **'Show the date'**
  String get planning_entScrShowDate;

  /// Pill on a plan: how many checklist items are ticked.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String planning_entScrChecklistDone(int done, int total);

  /// Screen reader hint of the checklist pill, which scrolls to the checklist.
  ///
  /// In en, this message translates to:
  /// **'Show the checklist'**
  String get planning_entScrShowChecklist;

  /// Confirm dialog title for marking split costs as paid back.
  ///
  /// In en, this message translates to:
  /// **'Settle up?'**
  String get planning_entScrSettleTitle;

  /// Confirm dialog body for settling split costs.
  ///
  /// In en, this message translates to:
  /// **'Marks everything so far as paid back. New expenses start a fresh balance.'**
  String get planning_entScrSettleBody;

  /// Confirm button that settles split costs.
  ///
  /// In en, this message translates to:
  /// **'Settle'**
  String get planning_entScrSettleConfirm;

  /// Split card text when nobody owes anything.
  ///
  /// In en, this message translates to:
  /// **'All even'**
  String get planning_entScrAllEven;

  /// Split card line: who owes whom how much; amount is a formatted money value.
  ///
  /// In en, this message translates to:
  /// **'{debtor} owes {creditor} {amount}'**
  String planning_entScrOwes(String debtor, String creditor, String amount);

  /// Button on the split card that settles the balance.
  ///
  /// In en, this message translates to:
  /// **'Mark settled'**
  String get planning_entScrMarkSettled;

  /// Hint of the plan title field when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get planning_entScrTitleHint;

  /// Spent tab: how much more was paid in this period than in the one before it. Shown under the total or a bill.
  ///
  /// In en, this message translates to:
  /// **'{period, select, month{Up {percent}% on last month} quarter{Up {percent}% on last quarter} other{Up {percent}% on last year}}'**
  String planning_spendChangeUp(String period, int percent);

  /// Spent tab: how much less was paid in this period than in the one before it.
  ///
  /// In en, this message translates to:
  /// **'{period, select, month{Down {percent}% on last month} quarter{Down {percent}% on last quarter} other{Down {percent}% on last year}}'**
  String planning_spendChangeDown(String period, int percent);

  /// Spent tab: the amount paid is the same as in the period before.
  ///
  /// In en, this message translates to:
  /// **'{period, select, month{Same as last month} quarter{Same as last quarter} other{Same as last year}}'**
  String planning_spendChangeSame(String period);

  /// Small tag on a bill whose due date is today.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get planning_billDueToday;

  /// Small tag on a bill due within the next week.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Due in 1 day} other{Due in {count} days}}'**
  String planning_billDueInDays(int count);

  /// Line on a top-up item: the last top-up was made today.
  ///
  /// In en, this message translates to:
  /// **'Last top-up today'**
  String get planning_topupToday;

  /// Line on a top-up item: the last top-up was made yesterday.
  ///
  /// In en, this message translates to:
  /// **'Last top-up yesterday'**
  String get planning_topupYesterday;

  /// Line on a top-up item: the last top-up was made some days ago (up to a month).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Last top-up 1 day ago} other{Last top-up {count} days ago}}'**
  String planning_topupDaysAgo(int count);

  /// Line on a top-up item: the last top-up was made more than a month ago, on this day and month.
  ///
  /// In en, this message translates to:
  /// **'Last top-up on {date}'**
  String planning_topupOnDate(String date);

  /// Line on a bill: the month the last payment was for.
  ///
  /// In en, this message translates to:
  /// **'Paid for {month}'**
  String planning_billPaidFor(String month);

  /// Line on a bill with a payment that has no month it was for.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get planning_billPaid;

  /// Trip itinerary: heading over the rows that have no day yet.
  ///
  /// In en, this message translates to:
  /// **'No day yet'**
  String get planning_itineraryNoDay;

  /// Trip itinerary: heading over a day of the trip, followed by its date.
  ///
  /// In en, this message translates to:
  /// **'Day {number}'**
  String planning_itineraryDayNumber(int number);

  /// Heading over the baby names both partners chose.
  ///
  /// In en, this message translates to:
  /// **'You both love this'**
  String get planning_pickBothLove;

  /// Heading over the ideas both partners chose.
  ///
  /// In en, this message translates to:
  /// **'You both liked this'**
  String get planning_pickBothLiked;

  /// Date night idea: the month and year it was last done.
  ///
  /// In en, this message translates to:
  /// **'Last time: {date}'**
  String planning_pickLastTime(String date);

  /// Screen reader summary of a habit goal chart without a weekly target: this week's count and how many weeks the chart shows.
  ///
  /// In en, this message translates to:
  /// **'This week {count}; {weeks, plural, one{1 week shown} other{{weeks} weeks shown}}'**
  String planning_historyThisWeek(int count, int weeks);

  /// Screen reader summary of a habit goal chart with a weekly target: this week's count, the target and how many weeks the chart shows.
  ///
  /// In en, this message translates to:
  /// **'This week {count} of {target}; {weeks, plural, one{1 week shown} other{{weeks} weeks shown}}'**
  String planning_historyThisWeekOf(int count, int target, int weeks);

  /// Screen reader summary of a goal chart that has no progress yet.
  ///
  /// In en, this message translates to:
  /// **'No progress yet'**
  String get planning_historyNoProgress;

  /// Screen reader summary of a goal progress chart: where it started and where it is now.
  ///
  /// In en, this message translates to:
  /// **'From {from} on {fromDate} to {to} on {toDate}'**
  String planning_historyFromTo(String from, String fromDate, String to, String toDate);

  /// Screen reader summary of a goal progress chart with a target: where it started, where it is now and the target.
  ///
  /// In en, this message translates to:
  /// **'From {from} on {fromDate} to {to} on {toDate}, target {target}'**
  String planning_historyFromToTarget(String from, String fromDate, String to, String toDate, String target);

  /// Budget breakdown chart: name of a slice for a table row that has no text, by its row number.
  ///
  /// In en, this message translates to:
  /// **'Row {number}'**
  String planning_expenseRowN(int number);

  /// Budget breakdown chart: the slice for what is left of the budget.
  ///
  /// In en, this message translates to:
  /// **'Left in budget'**
  String get planning_expenseLeftInBudget;

  /// Budget breakdown chart: the slice that groups the smallest amounts together.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get planning_expenseOther;

  /// Snackbar in an Expenses block when the partner saved the same expense first, so their version is shown.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed this expense. Showing theirs.'**
  String get planning_expensePartnerChanged;

  /// Title of the sheet that asks the amount when paying a repeating bill.
  ///
  /// In en, this message translates to:
  /// **'How much this time?'**
  String get planning_expenseHowMuchThisTime;

  /// Snackbar when a bill was already changed elsewhere and the latest state is shown.
  ///
  /// In en, this message translates to:
  /// **'Showing the latest.'**
  String get planning_expenseShowingLatest;

  /// Snackbar when a bill was already paid by the partner and the latest state is shown.
  ///
  /// In en, this message translates to:
  /// **'Already paid. Showing the latest.'**
  String get planning_expenseAlreadyPaidLatest;

  /// Snackbar after a repeating bill is marked paid and has no next due date.
  ///
  /// In en, this message translates to:
  /// **'{item} paid for {month}.'**
  String planning_expenseBillPaid(String item, String month);

  /// Snackbar after a repeating bill is marked paid; says when it is next due.
  ///
  /// In en, this message translates to:
  /// **'{item} paid for {month}. Next due {date}'**
  String planning_expenseBillPaidNextDue(String item, String month, String date);

  /// Snackbar action in an Expenses block that takes back a payment or removal.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get planning_expenseUndo;

  /// Title of the amount sheet for a prepaid line, and the swipe action and row action that adds money to it.
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get planning_expenseTopUp;

  /// Snackbar after an expense line is deleted.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String planning_expenseRemoved(String name);

  /// Empty state of an Expenses block with no lines.
  ///
  /// In en, this message translates to:
  /// **'Nothing spent yet.'**
  String get planning_expenseNothingSpent;

  /// Empty state of an Expenses block filtered to one person who paid nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing paid by {name} yet.'**
  String planning_expenseNothingPaidBy(String name);

  /// Column heading above the expense lines' names.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get planning_expenseItemsHeader;

  /// Column heading above the expense lines' amounts.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get planning_expensePricesHeader;

  /// Swipe action and screen reader action on a paid expense line.
  ///
  /// In en, this message translates to:
  /// **'Mark as unpaid'**
  String get planning_expenseMarkUnpaid;

  /// Swipe action and screen reader action on an unpaid expense line.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get planning_expenseMarkPaid;

  /// Screen reader action that deletes an expense line.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get planning_expenseDelete;

  /// Due date shown under an expense line, and in the expense editor's due date row.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String planning_expenseDue(String date);

  /// Who paid a bill, when it was the current user, in the Paid for line under a repeating bill.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get planning_expenseYou;

  /// Screen reader label of the repeat icon on a bill that repeats every 3 months.
  ///
  /// In en, this message translates to:
  /// **'Repeats every 3 months'**
  String get planning_expenseRepeatsEvery3Months;

  /// Screen reader label of the repeat icon on a bill that repeats every year.
  ///
  /// In en, this message translates to:
  /// **'Repeats every year'**
  String get planning_expenseRepeatsEveryYear;

  /// Screen reader label of the repeat icon on a bill that repeats every month.
  ///
  /// In en, this message translates to:
  /// **'Repeats monthly'**
  String get planning_expenseRepeatsMonthly;

  /// Screen reader label of the initial circle on an expense line, and the note above totals filtered to one person.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name}'**
  String planning_expensePaidBySemantics(String name);

  /// Label of the paid subtotal row under an Expenses block.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get planning_expensePaid;

  /// Label of the left-to-pay subtotal row under an Expenses block.
  ///
  /// In en, this message translates to:
  /// **'Left to pay'**
  String get planning_expenseLeftToPay;

  /// Label of the total row under an Expenses block.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get planning_expenseTotal;

  /// Subtitle of the total row when every expense is paid.
  ///
  /// In en, this message translates to:
  /// **'All paid'**
  String get planning_expenseAllPaid;

  /// Button under an Expenses block, and the title of the editor sheet for a new expense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get planning_expenseAddExpense;

  /// Title of the expense editor sheet when changing an existing line.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get planning_expenseEditExpense;

  /// Heading of an Expenses block that has no title.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get planning_expenseDefaultTitle;

  /// Tab of an Expenses block that lists bills by due date.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get planning_expenseTabBills;

  /// Tab of an Expenses block that shows what has been spent as a chart.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get planning_expenseTabSpent;

  /// Label of the picker for the kind of expense line in the editor.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get planning_expenseKind;

  /// Expense kind: a bill that repeats.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get planning_expenseKindBill;

  /// Expense kind: money added to a prepaid line.
  ///
  /// In en, this message translates to:
  /// **'Top-up'**
  String get planning_expenseKindTopUp;

  /// Expense kind: a single payment that does not repeat.
  ///
  /// In en, this message translates to:
  /// **'One-off'**
  String get planning_expenseKindOneOff;

  /// Label of the picker for how often a bill repeats in the editor.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get planning_expenseRepeats;

  /// Repeat choice in the expense editor.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get planning_expenseEveryMonth;

  /// Repeat choice in the expense editor.
  ///
  /// In en, this message translates to:
  /// **'Every 3 months'**
  String get planning_expenseEvery3Months;

  /// Repeat choice in the expense editor.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get planning_expenseEveryYear;

  /// Label of the switch in the expense editor that makes a bill repeat every month.
  ///
  /// In en, this message translates to:
  /// **'Repeats every month'**
  String get planning_expenseRepeatsEveryMonth;

  /// Error under the What for field of the expense editor when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Say what it was for'**
  String get planning_expenseSayWhatFor;

  /// Error under the Amount field of the expense editor when the text is not an amount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 12.50'**
  String get planning_expenseEnterAmountLike;

  /// Error under the Amount field of the expense editor when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get planning_expenseEnterAmount;

  /// Error under the other person's share field when it is missing or higher than the amount.
  ///
  /// In en, this message translates to:
  /// **'Enter their share, up to the amount'**
  String get planning_expenseEnterShare;

  /// Error under the percentage field of the expense editor.
  ///
  /// In en, this message translates to:
  /// **'Enter a percentage from 0 to 100'**
  String get planning_expenseEnterPercent;

  /// Label of the field that names an expense in the editor.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get planning_expenseWhatFor;

  /// Placeholder of the What for field in the expense editor, with examples.
  ///
  /// In en, this message translates to:
  /// **'Dinner, taxi, tickets…'**
  String get planning_expenseWhatForHint;

  /// Label of the amount field in the expense editor.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get planning_expenseAmount;

  /// Shown in the expense editor's due date row when none is set.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get planning_expenseNoDueDate;

  /// Tooltip of the button that clears the due date in the expense editor.
  ///
  /// In en, this message translates to:
  /// **'Clear due date'**
  String get planning_expenseClearDueDate;

  /// Heading above the choice of who paid in the expense editor.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get planning_expensePaidByLabel;

  /// Segment in the expense editor's Paid by choice for the current user.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get planning_expenseMe;

  /// Segment in the expense editor's Paid by choice for a partner with no name.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get planning_expensePartner;

  /// Label of the picker for how an expense is split between the two people.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get planning_expenseSplit;

  /// Split choice: half each.
  ///
  /// In en, this message translates to:
  /// **'Equal'**
  String get planning_expenseSplitEqual;

  /// Split choice: the other person's share is a set amount.
  ///
  /// In en, this message translates to:
  /// **'An amount'**
  String get planning_expenseSplitAmount;

  /// Split choice: the other person's share is a percentage.
  ///
  /// In en, this message translates to:
  /// **'A percentage'**
  String get planning_expenseSplitPercent;

  /// Label of the field for what the person who did not pay owes.
  ///
  /// In en, this message translates to:
  /// **'The other person\'s share'**
  String get planning_expenseOtherShare;

  /// Helper text under the other person's share field.
  ///
  /// In en, this message translates to:
  /// **'What the one who did not pay owes'**
  String get planning_expenseOtherShareHelper;

  /// Label of the field for the other person's share as a percentage.
  ///
  /// In en, this message translates to:
  /// **'The other person\'s share (%)'**
  String get planning_expenseOtherSharePercent;

  /// Switch in the expense editor: split the amount half and half.
  ///
  /// In en, this message translates to:
  /// **'Split equally'**
  String get planning_expenseSplitEqually;

  /// Date idea library: heading of the group with the couple's own ideas.
  ///
  /// In en, this message translates to:
  /// **'Your own ideas'**
  String get planning_ideaLibOwnGroup;

  /// Date idea library: empty state when filters or search match no idea.
  ///
  /// In en, this message translates to:
  /// **'No ideas match. Try fewer filters.'**
  String get planning_ideaLibNoMatch;

  /// Date idea library: empty state in the Show all sheet when the category has no ideas left.
  ///
  /// In en, this message translates to:
  /// **'No ideas here now.'**
  String get planning_ideaLibNoneHere;

  /// Date idea library: screen-reader tooltip of the heart button on an idea.
  ///
  /// In en, this message translates to:
  /// **'Like {title}'**
  String planning_ideaLibLike(String title);

  /// Date idea card: label above the idea's description.
  ///
  /// In en, this message translates to:
  /// **'About this idea'**
  String get planning_ideaLibAbout;

  /// Date idea card: label above the list of things to do on this idea.
  ///
  /// In en, this message translates to:
  /// **'Things to do'**
  String get planning_ideaLibThingsToDo;

  /// Date idea sheet: button that adds the library idea to the couple's own ideas.
  ///
  /// In en, this message translates to:
  /// **'Add to our ideas'**
  String get planning_ideaLibAddToOurs;

  /// Date idea sheet: button that starts a date plan from the idea.
  ///
  /// In en, this message translates to:
  /// **'Plan this date'**
  String get planning_ideaLibPlanThis;

  /// Item details sheet (edit a to-do, list item or similar): stands in for the partner's first name when it is not known.
  ///
  /// In en, this message translates to:
  /// **'your partner'**
  String get planning_itemDetailsYourPartner;

  /// Item details sheet, Who's on it: the segment that assigns the item to the person using the app (beside the partner's name and the couple's name).
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get planning_itemDetailsWhoMe;

  /// Item details sheet (edit a to-do, list item or similar): button under Notes that deletes the item.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get planning_itemDetailsDelete;

  /// Item details sheet (edit a to-do, list item or similar): title of the time wheel for the reminder time.
  ///
  /// In en, this message translates to:
  /// **'Remind me at'**
  String get planning_itemDetailsRemindMeAt;

  /// Item details sheet (edit a to-do, list item or similar): note under the Who segments after choosing Ask; {name} is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'{name} will be asked when you save'**
  String planning_itemDetailsAskedOnSave(String name);

  /// Item details sheet (edit a to-do, list item or similar): button to ask the partner to do the item; {name} is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'Ask {name}'**
  String planning_itemDetailsAsk(String name);

  /// Item details sheet (edit a to-do, list item or similar): hint under Who's on it when there is no partner yet; {couple} is the couple's chat name.
  ///
  /// In en, this message translates to:
  /// **'Choose \"{couple}\" when it\'s for both of you.'**
  String planning_itemDetailsWhoHintSolo(String couple);

  /// Item details sheet (edit a to-do, list item or similar): hint under Who's on it; {couple} is the couple's chat name.
  ///
  /// In en, this message translates to:
  /// **'Pick who will do it, or \"{couple}\" if either of you can.'**
  String planning_itemDetailsWhoHintPick(String couple);

  /// Item details sheet (edit a to-do, list item or similar): hint under Who's on it when asking is possible; {couple} is the couple's chat name, {name} the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'Pick who will do it, or \"{couple}\" if either of you can. Ask {name} sends it to {name} to accept or decline.'**
  String planning_itemDetailsWhoHintPickAsk(String couple, String name);

  /// Item details sheet (edit a to-do, list item or similar): row title before a due date is set.
  ///
  /// In en, this message translates to:
  /// **'Add a due date'**
  String get planning_itemDetailsAddDueDate;

  /// Item details sheet (edit a to-do, list item or similar): row title once a due date is set; {date} is the date or date range.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String planning_itemDetailsDue(String date);

  /// Item details sheet (edit a to-do, list item or similar): tooltip of the button that removes the due date.
  ///
  /// In en, this message translates to:
  /// **'Clear due date'**
  String get planning_itemDetailsClearDueDate;

  /// Item details sheet (edit a to-do, list item or similar): label of the price field before a unit is chosen.
  ///
  /// In en, this message translates to:
  /// **'Price each'**
  String get planning_itemDetailsPriceEach;

  /// Item details sheet (edit a to-do, list item or similar): label of the price field once a unit such as kg is chosen.
  ///
  /// In en, this message translates to:
  /// **'Price per {unit}'**
  String planning_itemDetailsPricePerUnit(String unit);

  /// Item details sheet (edit a to-do, list item or similar): error under the price field.
  ///
  /// In en, this message translates to:
  /// **'Type a price'**
  String get planning_itemDetailsPriceError;

  /// Item details sheet (edit a to-do, list item or similar): label of the shop aisle picker.
  ///
  /// In en, this message translates to:
  /// **'Aisle'**
  String get planning_itemDetailsAisle;

  /// Item details sheet (edit a to-do, list item or similar): unit choice for an item with no unit.
  ///
  /// In en, this message translates to:
  /// **'No unit'**
  String get planning_itemDetailsNoUnit;

  /// Item details sheet (edit a to-do, list item or similar): label of the quantity field.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get planning_itemDetailsQuantity;

  /// Item details sheet (edit a to-do, list item or similar): error under the quantity field.
  ///
  /// In en, this message translates to:
  /// **'Type a number'**
  String get planning_itemDetailsQuantityError;

  /// Item details sheet (edit a to-do, list item or similar): label of the unit picker.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get planning_itemDetailsUnit;

  /// Item details sheet (edit a to-do, list item or similar): switch title for a repeating item that the two of them do in turns.
  ///
  /// In en, this message translates to:
  /// **'Take turns'**
  String get planning_itemDetailsTakeTurns;

  /// Item details sheet (edit a to-do, list item or similar): note under Take turns when it is the viewer's turn; {partner} is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'Swaps between you and {partner} each time it\'s done'**
  String planning_itemDetailsTurnsYouFirst(String partner);

  /// Item details sheet (edit a to-do, list item or similar): note under Take turns when it is the partner's turn; {partner} is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'Swaps between {partner} and you each time it\'s done'**
  String planning_itemDetailsTurnsPartnerFirst(String partner);

  /// Item details sheet (edit a to-do, list item or similar): switch title that keeps the item at the top of its section.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get planning_itemDetailsImportant;

  /// Item details sheet (edit a to-do, list item or similar): repeat choice, does not repeat.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get planning_itemDetailsRepeatNever;

  /// Item details sheet (edit a to-do, list item or similar): repeat choice.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get planning_itemDetailsRepeatDaily;

  /// Item details sheet (edit a to-do, list item or similar): repeat choice.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get planning_itemDetailsRepeatWeekly;

  /// Item details sheet (edit a to-do, list item or similar): repeat choice.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get planning_itemDetailsRepeatMonthly;

  /// Item details sheet (edit a to-do, list item or similar): repeat choice that lets the person pick weekdays.
  ///
  /// In en, this message translates to:
  /// **'Chosen days'**
  String get planning_itemDetailsRepeatDays;

  /// Item details sheet (edit a to-do, list item or similar): label of the repeat picker.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get planning_itemDetailsRepeat;

  /// Item details sheet (edit a to-do, list item or similar): note under Repeat when a repeat set the due date to today.
  ///
  /// In en, this message translates to:
  /// **'No due date yet, so it starts today.'**
  String get planning_itemDetailsStartsToday;

  /// Item details sheet (edit a to-do, list item or similar): screen reader label of a chosen weekday chip; {day} is the full weekday name.
  ///
  /// In en, this message translates to:
  /// **'{day}, selected'**
  String planning_itemDetailsDaySelected(String day);

  /// Item details sheet (edit a to-do, list item or similar): reminder choice.
  ///
  /// In en, this message translates to:
  /// **'On the day, in the morning'**
  String get planning_itemDetailsReminderMorning;

  /// Item details sheet (edit a to-do, list item or similar): reminder choice.
  ///
  /// In en, this message translates to:
  /// **'On the day, at a set time'**
  String get planning_itemDetailsReminderDayOf;

  /// Item details sheet (edit a to-do, list item or similar): reminder choice.
  ///
  /// In en, this message translates to:
  /// **'The day before, at a set time'**
  String get planning_itemDetailsReminderDayBefore;

  /// Item details sheet (edit a to-do, list item or similar): reminder choice.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get planning_itemDetailsReminderNone;

  /// Item details sheet (edit a to-do, list item or similar): label of the reminder picker.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get planning_itemDetailsReminder;

  /// Item details sheet (edit a to-do, list item or similar): helper under the reminder picker when there is no due date.
  ///
  /// In en, this message translates to:
  /// **'Add a due date above to get this reminder.'**
  String get planning_itemDetailsReminderNeedsDue;

  /// Item details sheet (edit a to-do, list item or similar): row title showing the chosen reminder time; {time} is a clock time.
  ///
  /// In en, this message translates to:
  /// **'Remind at {time}'**
  String planning_itemDetailsRemindAt(String time);

  /// Item details sheet (edit a to-do, list item or similar): tooltip of the button that removes a step.
  ///
  /// In en, this message translates to:
  /// **'Remove step'**
  String get planning_itemDetailsRemoveStep;

  /// Item details sheet (edit a to-do, list item or similar): label of the new step field.
  ///
  /// In en, this message translates to:
  /// **'New step'**
  String get planning_itemDetailsNewStep;

  /// Item details sheet (edit a to-do, list item or similar): hint of the new step field.
  ///
  /// In en, this message translates to:
  /// **'Add a step'**
  String get planning_itemDetailsAddStep;

  /// Item details sheet (edit a to-do, list item or similar): shown instead of the new step field once the step limit is reached.
  ///
  /// In en, this message translates to:
  /// **'{count} steps at most.'**
  String planning_itemDetailsStepsMax(int count);

  /// Item details sheet (edit a to-do, list item or similar): footer line before the date the item was added; {name} is who added it.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String planning_itemDetailsAddedBy(String name);

  /// Item details sheet (edit a to-do, list item or similar): footer line before the date the item was added, when the adder is unknown.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get planning_itemDetailsAdded;

  /// Item details sheet (edit a to-do, list item or similar): footer line before the date a repeating item was last done; {name} is who did it.
  ///
  /// In en, this message translates to:
  /// **'Last done by {name}'**
  String planning_itemDetailsLastDoneBy(String name);

  /// Item details sheet (edit a to-do, list item or similar): footer line before the date a repeating item was last done, when unknown who.
  ///
  /// In en, this message translates to:
  /// **'Last done'**
  String get planning_itemDetailsLastDone;

  /// Item details sheet (edit a to-do, list item or similar): header button that saves the item.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get planning_itemDetailsSave;

  /// Item details sheet (edit a to-do, list item or similar): title of the first card.
  ///
  /// In en, this message translates to:
  /// **'The item'**
  String get planning_itemDetailsCardItem;

  /// Item details sheet (edit a to-do, list item or similar): hint of the first card.
  ///
  /// In en, this message translates to:
  /// **'What it is and how much you need. Turn on Important to keep it at the top of its section.'**
  String get planning_itemDetailsCardItemHint;

  /// Item details sheet (edit a to-do, list item or similar): label of the item name field.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get planning_itemDetailsItemLabel;

  /// Item details sheet (edit a to-do, list item or similar): example shown in the empty item name field.
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get planning_itemDetailsItemHint;

  /// Item details sheet (edit a to-do, list item or similar): error under the item name field.
  ///
  /// In en, this message translates to:
  /// **'Type the item'**
  String get planning_itemDetailsItemError;

  /// Item details sheet (edit a to-do, list item or similar): title of the card for the section or aisle.
  ///
  /// In en, this message translates to:
  /// **'Where it goes'**
  String get planning_itemDetailsCardWhere;

  /// Item details sheet (edit a to-do, list item or similar): hint of the where card when the list has aisles.
  ///
  /// In en, this message translates to:
  /// **'Pick its aisle and your list follows the shop, so you can go round in order.'**
  String get planning_itemDetailsCardWhereAisleHint;

  /// Item details sheet (edit a to-do, list item or similar): hint of the where card when the list has sections.
  ///
  /// In en, this message translates to:
  /// **'Give it a section, like Dairy, and it sits with the other dairy items in your list.'**
  String get planning_itemDetailsCardWhereSectionHint;

  /// Item details sheet (edit a to-do, list item or similar): label of the section field.
  ///
  /// In en, this message translates to:
  /// **'Section (optional)'**
  String get planning_itemDetailsSectionLabel;

  /// Item details sheet (edit a to-do, list item or similar): example in the empty section field.
  ///
  /// In en, this message translates to:
  /// **'Like Produce or Dairy'**
  String get planning_itemDetailsSectionHint;

  /// Item details sheet (edit a to-do, list item or similar): title of the card for who does the item.
  ///
  /// In en, this message translates to:
  /// **'Who\'s on it'**
  String get planning_itemDetailsCardWho;

  /// Item details sheet (edit a to-do, list item or similar): title of the card for the due date, repeat and reminder.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get planning_itemDetailsCardWhen;

  /// Item details sheet (edit a to-do, list item or similar): hint of the When card with the full workspace.
  ///
  /// In en, this message translates to:
  /// **'Add a due date to get a reminder. Repeat brings it back each time it\'s ticked off.'**
  String get planning_itemDetailsCardWhenHint;

  /// Item details sheet (edit a to-do, list item or similar): hint of the When card in the basic view.
  ///
  /// In en, this message translates to:
  /// **'A due date shows when it needs doing.'**
  String get planning_itemDetailsCardWhenHintBasic;

  /// Item details sheet (edit a to-do, list item or similar): title of the steps card.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get planning_itemDetailsCardSteps;

  /// Item details sheet (edit a to-do, list item or similar): hint of the steps card.
  ///
  /// In en, this message translates to:
  /// **'Break it into smaller steps and tick each off as you go.'**
  String get planning_itemDetailsCardStepsHint;

  /// Item details sheet (edit a to-do, list item or similar): title of the contact card.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get planning_itemDetailsCardContact;

  /// Item details sheet (edit a to-do, list item or similar): hint of the contact card.
  ///
  /// In en, this message translates to:
  /// **'Who to call about it, like the plumber. When they have a number, the item shows a call button.'**
  String get planning_itemDetailsCardContactHint;

  /// Item details sheet (edit a to-do, list item or similar): title of the notes card.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get planning_itemDetailsCardNotes;

  /// Item details sheet (edit a to-do, list item or similar): hint of the notes card.
  ///
  /// In en, this message translates to:
  /// **'Anything worth remembering: a brand, a size, a link.'**
  String get planning_itemDetailsCardNotesHint;

  /// Item details sheet (edit a to-do, list item or similar): placeholder of the empty notes field.
  ///
  /// In en, this message translates to:
  /// **'Anything worth remembering'**
  String get planning_itemDetailsNotesHint;

  /// Date surprise: screen-reader label while the app is picking a random date idea.
  ///
  /// In en, this message translates to:
  /// **'Finding a date idea'**
  String get planning_surpriseFinding;

  /// Date surprise: text under the turning icon while a date idea is being picked.
  ///
  /// In en, this message translates to:
  /// **'Picking a date for you…'**
  String get planning_surprisePicking;

  /// Date surprise reveal: heading above a few activities for the picked date idea.
  ///
  /// In en, this message translates to:
  /// **'Things to try'**
  String get planning_surpriseThingsToTry;

  /// Sheet header when planning a date from an idea: asks whether to pick the date now.
  ///
  /// In en, this message translates to:
  /// **'When\'s the date?'**
  String get planning_surpriseWhen;

  /// Subtitle of the Not yet option: the date is chosen later, together, inside the plan.
  ///
  /// In en, this message translates to:
  /// **'Choose it together in the plan'**
  String get planning_surpriseNotYetHint;

  /// Date surprise sheet: empty state when there is no idea to suggest.
  ///
  /// In en, this message translates to:
  /// **'No ideas right now.'**
  String get planning_surpriseNone;

  /// Date surprise sheet: button that picks a different random date idea.
  ///
  /// In en, this message translates to:
  /// **'Another'**
  String get planning_surpriseAnother;

  /// Plan page, "How this plan works" section: heading of the note about the shopping block.
  ///
  /// In en, this message translates to:
  /// **'At the shop'**
  String get planning_featureNote_shoppingTitle;

  /// Plan page, "How this plan works" section: the note about the shopping block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Tap \"I\'m at the shop\" to let your partner know, and then shop aisle by aisle. If you add prices, you can see an Estimated total before you go.'**
  String get planning_featureNote_shoppingBody;

  /// Plan page, "How this plan works" section: heading of the note about the checklist block.
  ///
  /// In en, this message translates to:
  /// **'More than a tick'**
  String get planning_featureNote_checklistTitle;

  /// Plan page, "How this plan works" section: the note about the checklist block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Tap an item to give it a due date, a reminder, a repeat or someone who\'s on it, and swipe right to remove one.'**
  String get planning_featureNote_checklistBody;

  /// Plan page, "How this plan works" section: heading of the note about the goal block.
  ///
  /// In en, this message translates to:
  /// **'Track your goal'**
  String get planning_featureNote_goalTitle;

  /// Plan page, "How this plan works" section: the note about the goal block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Tap Add each time you put something toward it, and once there\'s a target and a date, the line above says how you\'re pacing. If you need to take a contribution back, swipe it right.'**
  String get planning_featureNote_goalBody;

  /// Plan page, "How this plan works" section: heading of the note about the steps block.
  ///
  /// In en, this message translates to:
  /// **'Steps add up'**
  String get planning_featureNote_stepsTitle;

  /// Plan page, "How this plan works" section: the note about the steps block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Each item you tick on the checklist it follows moves the goal along, and once there\'s a date, the line above says how you\'re pacing.'**
  String get planning_featureNote_stepsBody;

  /// Plan page, "How this plan works" section: heading of the note about the habit block.
  ///
  /// In en, this message translates to:
  /// **'A fresh week, every week'**
  String get planning_featureNote_habitTitle;

  /// Plan page, "How this plan works" section: the note about the habit block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Tap Did it today each time, or Another day for one you missed, and the week starts again every Monday.'**
  String get planning_featureNote_habitBody;

  /// Plan page, "How this plan works" section: heading of the note about the budget block.
  ///
  /// In en, this message translates to:
  /// **'Budget and Breakdown'**
  String get planning_featureNote_budgetTitle;

  /// Plan page, "How this plan works" section: the note about the budget block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Tap Counts to choose what it adds up, which can be every expense in the plan or a single list, and Breakdown shows where the money goes.'**
  String get planning_featureNote_budgetBody;

  /// Plan page, "How this plan works" section: heading of the note about the expenses block.
  ///
  /// In en, this message translates to:
  /// **'Paid or still to pay'**
  String get planning_featureNote_expensesTitle;

  /// Plan page, "How this plan works" section: the note about the expenses block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Swipe left to mark an expense paid, or swipe right to delete it, and the totals show what\'s paid and what\'s left to pay.'**
  String get planning_featureNote_expensesBody;

  /// Plan page, "How this plan works" section: heading of the note about the datePoll block.
  ///
  /// In en, this message translates to:
  /// **'Pick dates together'**
  String get planning_featureNote_datePollTitle;

  /// Plan page, "How this plan works" section: the note about the datePoll block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Suggest a few dates and tap Works for me on the ones you can do, and once everyone\'s in on one, Lock it in makes it the plan\'s date.'**
  String get planning_featureNote_datePollBody;

  /// Plan page, "How this plan works" section: heading of the note about the countdown block.
  ///
  /// In en, this message translates to:
  /// **'Counting down'**
  String get planning_featureNote_countdownTitle;

  /// Plan page, "How this plan works" section: the note about the countdown block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Tap the countdown to count to one of the plan\'s dates or to a date of its own, and it shows how many days are left.'**
  String get planning_featureNote_countdownBody;

  /// Plan page, "How this plan works" section: heading of the note about the dualClock block.
  ///
  /// In en, this message translates to:
  /// **'Your time and theirs'**
  String get planning_featureNote_dualClockTitle;

  /// Plan page, "How this plan works" section: the note about the dualClock block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'This shows your time and your partner\'s time, with their city, and it fills in when your partner shares their location.'**
  String get planning_featureNote_dualClockBody;

  /// Plan page, "How this plan works" section: heading of the note about the wishlist block.
  ///
  /// In en, this message translates to:
  /// **'Gifts stay a surprise'**
  String get planning_featureNote_wishlistTitle;

  /// Plan page, "How this plan works" section: the note about the wishlist block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Tap I\'ll get this on your partner\'s wish, which stays a surprise until you mark it given, or tap I got it on your own wish once you\'ve bought it yourself. Ideas for your partner are gifts you\'re thinking of getting them, and only you can see them.'**
  String get planning_featureNote_wishlistBody;

  /// Plan page, "How this plan works" section: heading of the note about the pickList block.
  ///
  /// In en, this message translates to:
  /// **'Hearts stay private'**
  String get planning_featureNote_pickListTitle;

  /// Plan page, "How this plan works" section: the note about the pickList block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'What you heart or like stays private until you both pick the same one, and then it shows as a match for you both.'**
  String get planning_featureNote_pickListBody;

  /// Plan page, "How this plan works" section: heading of the note about the contacts block.
  ///
  /// In en, this message translates to:
  /// **'Who to call'**
  String get planning_featureNote_contactsTitle;

  /// Plan page, "How this plan works" section: the note about the contacts block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Tap a contact to call, text or email them, or to save them to your phone, and swipe right to remove one.'**
  String get planning_featureNote_contactsBody;

  /// Plan page, "How this plan works" section: heading of the note about the table block.
  ///
  /// In en, this message translates to:
  /// **'Make the table yours'**
  String get planning_featureNote_tableTitle;

  /// Plan page, "How this plan works" section: the note about the table block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Tap the columns button to add money, dates, yes or no, and more. To edit a row, tap it, and to delete it, swipe it right.'**
  String get planning_featureNote_tableBody;

  /// Plan page, "How this plan works" section: heading of the note about the place block.
  ///
  /// In en, this message translates to:
  /// **'Find your way there'**
  String get planning_featureNote_placeTitle;

  /// Plan page, "How this plan works" section: the note about the place block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Tap Open in Maps to get there, and use the pencil to change the place.'**
  String get planning_featureNote_placeBody;

  /// Plan page, "How this plan works" section: heading of the note about the link block.
  ///
  /// In en, this message translates to:
  /// **'Links open in place'**
  String get planning_featureNote_linkTitle;

  /// Plan page, "How this plan works" section: the note about the link block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'A link shows a preview, and YouTube links play right here, and you can change it with Edit link in the block\'s menu.'**
  String get planning_featureNote_linkBody;

  /// Plan page, "How this plan works" section: heading of the note about the photo block.
  ///
  /// In en, this message translates to:
  /// **'Your photos'**
  String get planning_featureNote_photoTitle;

  /// Plan page, "How this plan works" section: the note about the photo block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'You can add up to 10 photos, and location details are taken out before they are saved. Swipe the pile to browse, and tap one to open it.'**
  String get planning_featureNote_photoBody;

  /// Plan page, "How this plan works" section: heading of the note about the date block.
  ///
  /// In en, this message translates to:
  /// **'On your calendar'**
  String get planning_featureNote_dateTitle;

  /// Plan page, "How this plan works" section: the note about the date block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'A date you set here shows on your shared calendar, with a countdown under it, and you can pick a single day or a start and an end.'**
  String get planning_featureNote_dateBody;

  /// Plan page, "How this plan works" section: heading of the note about the text block.
  ///
  /// In en, this message translates to:
  /// **'Write it your way'**
  String get planning_featureNote_textTitle;

  /// Plan page, "How this plan works" section: the note about the text block. Names of buttons in it (such as Add or Counts) match the button labels in that block.
  ///
  /// In en, this message translates to:
  /// **'Tap into the text and use Home for headings, colours and lists, and Insert adds a checklist, a date or more where your cursor is.'**
  String get planning_featureNote_textBody;

  /// Events: name of the kind of day "Wedding", on the kind picker and the event cover.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get planning_eventType_wedding;

  /// New plan sheet for an event of kind "Wedding": the question above the date wheel.
  ///
  /// In en, this message translates to:
  /// **'When\'s the wedding?'**
  String get planning_eventWhen_wedding;

  /// Events: name of the kind of day "Birthday", on the kind picker and the event cover.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get planning_eventType_birthday;

  /// New plan sheet for an event of kind "Birthday": the question above the date wheel.
  ///
  /// In en, this message translates to:
  /// **'When\'s the birthday?'**
  String get planning_eventWhen_birthday;

  /// Events: name of the kind of day "Anniversary", on the kind picker and the event cover.
  ///
  /// In en, this message translates to:
  /// **'Anniversary'**
  String get planning_eventType_anniversary;

  /// New plan sheet for an event of kind "Anniversary": the question above the date wheel.
  ///
  /// In en, this message translates to:
  /// **'When\'s the anniversary?'**
  String get planning_eventWhen_anniversary;

  /// Events: name of the kind of day "Engagement", on the kind picker and the event cover.
  ///
  /// In en, this message translates to:
  /// **'Engagement'**
  String get planning_eventType_engagement;

  /// New plan sheet for an event of kind "Engagement": the question above the date wheel.
  ///
  /// In en, this message translates to:
  /// **'When\'s the engagement?'**
  String get planning_eventWhen_engagement;

  /// Events: name of the kind of day "Baby shower", on the kind picker and the event cover.
  ///
  /// In en, this message translates to:
  /// **'Baby shower'**
  String get planning_eventType_babyShower;

  /// New plan sheet for an event of kind "Baby shower": the question above the date wheel.
  ///
  /// In en, this message translates to:
  /// **'When\'s the baby shower?'**
  String get planning_eventWhen_babyShower;

  /// Events: name of the kind of day "Graduation", on the kind picker and the event cover.
  ///
  /// In en, this message translates to:
  /// **'Graduation'**
  String get planning_eventType_graduation;

  /// New plan sheet for an event of kind "Graduation": the question above the date wheel.
  ///
  /// In en, this message translates to:
  /// **'When\'s the graduation?'**
  String get planning_eventWhen_graduation;

  /// Events: name of the kind of day "Party", on the kind picker and the event cover.
  ///
  /// In en, this message translates to:
  /// **'Party'**
  String get planning_eventType_party;

  /// New plan sheet for an event of kind "Party": the question above the date wheel.
  ///
  /// In en, this message translates to:
  /// **'When\'s the party?'**
  String get planning_eventWhen_party;

  /// Events: name of the kind of day "Something else", on the kind picker and the event cover.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get planning_eventType_other;

  /// New plan sheet for an event of kind "Something else": the question above the date wheel.
  ///
  /// In en, this message translates to:
  /// **'When\'s the day?'**
  String get planning_eventWhen_other;

  /// New plan sheet, Goals: question asked before the goal kind.
  ///
  /// In en, this message translates to:
  /// **'What are you working toward?'**
  String get planning_starter_goalPrompt;

  /// New plan sheet, Trips and Next visit: question asked before choosing dates.
  ///
  /// In en, this message translates to:
  /// **'Do you know your dates?'**
  String get planning_starter_datesPrompt;

  /// New plan sheet, Events: question asked before the kind of day.
  ///
  /// In en, this message translates to:
  /// **'What are you celebrating?'**
  String get planning_starter_eventPrompt;

  /// New plan sheet, Date nights: question asked before the date.
  ///
  /// In en, this message translates to:
  /// **'When\'s the date?'**
  String get planning_starter_dateNightPrompt;

  /// New plan sheet, Date nights: name of the date row before a date is picked.
  ///
  /// In en, this message translates to:
  /// **'The date'**
  String get planning_starter_dateNightLabel;

  /// New plan sheet, Baby: question asked before the due date.
  ///
  /// In en, this message translates to:
  /// **'When\'s the due date?'**
  String get planning_starter_babyPrompt;

  /// New plan sheet, Baby: name of the date row before a date is picked.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get planning_starter_babyLabel;

  /// New plan sheet, Diet: question asked before how many times a week.
  ///
  /// In en, this message translates to:
  /// **'How many times a week do you want to cook at home?'**
  String get planning_starter_dietPrompt;

  /// New plan sheet, Groceries: question asked before the budget amount.
  ///
  /// In en, this message translates to:
  /// **'What\'s your budget for the shop?'**
  String get planning_starter_groceriesPrompt;

  /// New plan sheet, Wishlist: question asked before the budget amount.
  ///
  /// In en, this message translates to:
  /// **'What\'s your gift budget?'**
  String get planning_starter_wishlistPrompt;

  /// New plan sheet, Home and bills: question asked before the budget amount.
  ///
  /// In en, this message translates to:
  /// **'What\'s your monthly budget?'**
  String get planning_starter_homeBillsPrompt;

  /// New plan sheet: example shown in the empty title field, for the trips kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Lisbon in May'**
  String get planning_titleHint_trips;

  /// New plan sheet: example shown in the empty title field, for the events kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Harold\'s 30th birthday'**
  String get planning_titleHint_events;

  /// New plan sheet: example shown in the empty title field, for the dateNights kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Picnic by the lake'**
  String get planning_titleHint_dateNights;

  /// New plan sheet: example shown in the empty title field, for the goals kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Run a 10k by June'**
  String get planning_titleHint_goals;

  /// New plan sheet: example shown in the empty title field, for the groceries kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Shopping for the week'**
  String get planning_titleHint_groceries;

  /// New plan sheet: example shown in the empty title field, for the homeBills kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Bills for September'**
  String get planning_titleHint_homeBills;

  /// New plan sheet: example shown in the empty title field, for the baby kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Getting ready for baby'**
  String get planning_titleHint_baby;

  /// New plan sheet: example shown in the empty title field, for the family kind of plan.
  ///
  /// In en, this message translates to:
  /// **'This school term'**
  String get planning_titleHint_family;

  /// New plan sheet: example shown in the empty title field, for the wedding kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Our wedding day'**
  String get planning_titleHint_wedding;

  /// New plan sheet: example shown in the empty title field, for the wishlist kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Things we\'d love for Christmas'**
  String get planning_titleHint_wishlist;

  /// New plan sheet: example shown in the empty title field, for the diet kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Eating well this month'**
  String get planning_titleHint_diet;

  /// New plan sheet: example shown in the empty title field, for the everyday kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Saturday errands'**
  String get planning_titleHint_everyday;

  /// New plan sheet: example shown in the empty title field, for the nextVisit kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Your visit in March'**
  String get planning_titleHint_nextVisit;

  /// New plan sheet: example shown in the empty title field, for the notes kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Ideas for the living room'**
  String get planning_titleHint_notes;

  /// New plan sheet: example shown in the empty title field, for the todos kind of plan.
  ///
  /// In en, this message translates to:
  /// **'This weekend'**
  String get planning_titleHint_todos;

  /// New plan sheet: example shown in the empty title field, for the default kind of plan.
  ///
  /// In en, this message translates to:
  /// **'Our next plan'**
  String get planning_titleHint_default;

  /// Text block on a plan: snackbar shown when saving found the block was removed by the partner.
  ///
  /// In en, this message translates to:
  /// **'Your partner removed this block.'**
  String get planning_inlineTextGone;

  /// Budget block: how a shopping list is named in the Counts row, when its estimated total is what the budget counts.
  ///
  /// In en, this message translates to:
  /// **'{title} (estimate)'**
  String planning_budgetSourceGroceries(String title);

  /// Budget block: how a table is named in the Counts row.
  ///
  /// In en, this message translates to:
  /// **'{title} (table)'**
  String planning_budgetSourceTable(String title);

  /// Budget block: how a wishlist is named in the Counts row.
  ///
  /// In en, this message translates to:
  /// **'{title} (your gifts)'**
  String planning_budgetSourceWishlist(String title);

  /// Budget block: name used for a shopping list that has no title.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get planning_budgetShoppingList;

  /// Budget block: name used for a wishlist that has no title.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get planning_budgetWishlist;

  /// Budget block, what-it-counts sheet: subtitle of a shopping list option.
  ///
  /// In en, this message translates to:
  /// **'{title} - estimated total'**
  String planning_budgetSubGroceries(String title);

  /// Budget block, what-it-counts sheet: subtitle of a table option.
  ///
  /// In en, this message translates to:
  /// **'Table - all its money columns'**
  String get planning_budgetSubTable;

  /// Budget block, what-it-counts sheet: subtitle of a wishlist option.
  ///
  /// In en, this message translates to:
  /// **'{title} - your gifts and ideas'**
  String planning_budgetSubWishlist(String title);

  /// Budget snackbar: the partner saved a change at the same time, so their version is shown.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed the budget. Showing theirs.'**
  String get planning_budgetPartnerChanged;

  /// Budget block: header of the sheet where the person chooses which expenses the budget counts.
  ///
  /// In en, this message translates to:
  /// **'What it counts'**
  String get planning_budgetWhatItCounts;

  /// Budget block: option to count every expense in the plan.
  ///
  /// In en, this message translates to:
  /// **'All expenses'**
  String get planning_budgetAllExpenses;

  /// Budget block: subtitle of the All expenses option.
  ///
  /// In en, this message translates to:
  /// **'Every expense in this plan'**
  String get planning_budgetAllExpensesHint;

  /// Budget block with no target set, counting a shopping list: its estimated total; amount is a money amount and rolls up as it animates.
  ///
  /// In en, this message translates to:
  /// **'No budget set. Estimated total: {amount}'**
  String planning_budgetNoneEstimated(String amount);

  /// Budget block with no target set: the amount spent so far; amount is a money amount and rolls up as it animates.
  ///
  /// In en, this message translates to:
  /// **'No budget set. Spent so far: {amount}'**
  String planning_budgetNoneSpent(String amount);

  /// Budget gauge headline when spending is above the target: by how much; amount is a money amount and rolls up as it animates.
  ///
  /// In en, this message translates to:
  /// **'{amount} over budget'**
  String planning_budgetOver(String amount);

  /// Budget gauge headline: how much of the budget is left; amount is a money amount and rolls up as it animates.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String planning_budgetLeft(String amount);

  /// Budget gauge: small line under the headline amount, giving the budget target, e.g. "of GH₵500.00" (out of the target).
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String planning_budgetOf(String amount);

  /// Budget block, under the gauge: the estimated total of the shopping list the budget counts; amount is a money amount and rolls up as it animates.
  ///
  /// In en, this message translates to:
  /// **'{amount} estimated'**
  String planning_budgetEstimatedAmount(String amount);

  /// Budget block, under the gauge: the amount spent so far; amount is a money amount and rolls up as it animates.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent'**
  String planning_budgetSpentAmount(String amount);

  /// Budget block: estimated totals in other currencies, shown but not added to the budget; amounts is a list of money amounts joined with " · ".
  ///
  /// In en, this message translates to:
  /// **'Also estimated {amounts} (not counted)'**
  String planning_budgetAlsoEstimated(String amounts);

  /// Budget block: amounts spent in other currencies, shown but not added to the budget; amounts is a list of money amounts joined with " · ".
  ///
  /// In en, this message translates to:
  /// **'Also spent {amounts} (not counted)'**
  String planning_budgetAlsoSpent(String amounts);

  /// Budget block row naming what the budget counts; tap to change.
  ///
  /// In en, this message translates to:
  /// **'Counts: {source}'**
  String planning_budgetCounts(String source);

  /// Budget block button and sheet header to set the budget amount.
  ///
  /// In en, this message translates to:
  /// **'Set budget'**
  String get planning_budgetSet;

  /// Budget block, Breakdown tab: empty state when there is too little to chart.
  ///
  /// In en, this message translates to:
  /// **'Add at least two amounts to see a breakdown.'**
  String get planning_budgetBreakdownEmpty;

  /// Budget block: tab that shows a chart of what the budget counts.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get planning_budgetTabBreakdown;

  /// Set budget sheet: warns that after switching currency, amounts in other currencies are left out of the budget.
  ///
  /// In en, this message translates to:
  /// **'Only {currency} amounts will count. {left} won\'t.'**
  String planning_budgetOnlyCurrency(String currency, String left);

  /// Set budget sheet: joins two money amounts (in other currencies) in the list of what will not count, used repeatedly to build "A and B and C".
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String planning_budgetAmountsJoin(String first, String second);

  /// Set budget sheet: error under the amount field when the amount cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 500'**
  String get planning_budgetEnterAmount;

  /// Snackbar after a checklist item is removed; item is its text.
  ///
  /// In en, this message translates to:
  /// **'Removed {item}'**
  String planning_checklistRemoved(String item);

  /// Screen reader label of the star on an important checklist item.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get planning_checklistImportant;

  /// Screen reader label of the initial showing who a checklist item is assigned to.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name}'**
  String planning_checklistAssignedTo(String name);

  /// Screen reader label of a ticked checklist item.
  ///
  /// In en, this message translates to:
  /// **'{item}, done'**
  String planning_checklistSemDone(String item);

  /// Screen reader label of an unticked checklist item.
  ///
  /// In en, this message translates to:
  /// **'{item}, not done'**
  String planning_checklistSemNotDone(String item);

  /// Screen reader label of a ticked shopping item that has a price.
  ///
  /// In en, this message translates to:
  /// **'{item}, {price}, done'**
  String planning_checklistSemPriceDone(String item, String price);

  /// Screen reader label of an unticked shopping item that has a price.
  ///
  /// In en, this message translates to:
  /// **'{item}, {price}, not done'**
  String planning_checklistSemPriceNotDone(String item, String price);

  /// Screen reader action that moves a checklist item up.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get planning_checklistMoveUp;

  /// Screen reader action that moves a checklist item down.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get planning_checklistMoveDown;

  /// Tooltip on the drag handle that reorders a checklist item.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get planning_checklistReorder;

  /// Under a checklist item that has a due date.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String planning_checklistDue(String date);

  /// Name used for the partner when no name is known.
  ///
  /// In en, this message translates to:
  /// **'Your partner'**
  String get planning_checklistYourPartner;

  /// Snackbar when you start a shopping trip without a connection; name is your partner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline, so {name} wasn\'t told.'**
  String planning_checklistOfflineNotTold(String name);

  /// Button that tells your partner you are at the shop.
  ///
  /// In en, this message translates to:
  /// **'I\'m at the shop'**
  String get planning_checklistAtTheShopButton;

  /// Banner on a shopping list while you are shopping.
  ///
  /// In en, this message translates to:
  /// **'You\'re at the shop'**
  String get planning_checklistYouAtShop;

  /// Banner on a shopping list while your partner is shopping.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s at the shop'**
  String planning_checklistPartnerAtShop(String name);

  /// Banner on a shopping list: when the shopping trip started.
  ///
  /// In en, this message translates to:
  /// **'since {time}'**
  String planning_checklistShopSince(String time);

  /// Button that opens the shop view of a shopping list.
  ///
  /// In en, this message translates to:
  /// **'Open shop view'**
  String get planning_checklistOpenShop;

  /// Title of a shopping list that has no title.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get planning_checklistShoppingList;

  /// Label above the estimated total of a shopping list.
  ///
  /// In en, this message translates to:
  /// **'Estimated total'**
  String get planning_checklistEstimatedTotal;

  /// Under the estimated total: how many items are not bought yet.
  ///
  /// In en, this message translates to:
  /// **'{count} still to buy'**
  String planning_checklistStillToBuy(int count);

  /// Under the estimated total: how many items have no price.
  ///
  /// In en, this message translates to:
  /// **'{count} without a price'**
  String planning_checklistWithoutPrice(int count);

  /// Button that shows the items already bought.
  ///
  /// In en, this message translates to:
  /// **'Bought before'**
  String get planning_checklistBoughtBefore;

  /// Screen reader label of the button that puts a bought item back on the list.
  ///
  /// In en, this message translates to:
  /// **'Add {item} again'**
  String planning_checklistAddAgainSem(String item);

  /// Button that puts a bought item back on the list.
  ///
  /// In en, this message translates to:
  /// **'Add again'**
  String get planning_checklistAddAgain;

  /// Button that shows all bought items.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get planning_checklistShowAll;

  /// Hint and screen reader label of the field that adds a checklist item.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get planning_checklistAddItem;

  /// Title of a checklist that has no title.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get planning_checklistDefaultTitle;

  /// Button that shows the items ticked off; count is how many.
  ///
  /// In en, this message translates to:
  /// **'{count} done'**
  String planning_checklistDoneCount(int count);

  /// Contacts block: empty state explaining what the block is for.
  ///
  /// In en, this message translates to:
  /// **'Keep the people this plan needs here, like the caterer or the hotel, so either of you can call them in one tap.'**
  String get planning_contactsEmpty;

  /// Contacts block snackbar after a contact is removed from the plan; has an Undo button.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String planning_contactsRemoved(String name);

  /// Contacts block: action in a contact's sheet that removes the contact from this plan (the contact card is not deleted elsewhere).
  ///
  /// In en, this message translates to:
  /// **'Remove from this plan'**
  String get planning_contactsRemoveFromPlan;

  /// Contacts block: screen-reader hint on a contact row.
  ///
  /// In en, this message translates to:
  /// **'Opens what you can do with this contact'**
  String get planning_contactsOpenHint;

  /// Contacts block: tooltip of the quick text-message button on a contact row.
  ///
  /// In en, this message translates to:
  /// **'Send a text to {name}'**
  String planning_contactsText(String name);

  /// Link block: title of the web address dialog when the block has no link yet, and the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Add link'**
  String get planning_linkAdd;

  /// Link block: screen-reader label of the YouTube video preview that plays the video when tapped.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get planning_linkPlayVideo;

  /// Link block: button under a YouTube video that opens it in the YouTube app or browser.
  ///
  /// In en, this message translates to:
  /// **'Open in YouTube'**
  String get planning_linkOpenYoutube;

  /// Snackbar when you and your partner both hearted the same name; name is the name.
  ///
  /// In en, this message translates to:
  /// **'You both love {name}'**
  String planning_pickListBothLoveName(String name);

  /// Snackbar when you and your partner both liked the same idea.
  ///
  /// In en, this message translates to:
  /// **'You both liked this'**
  String get planning_pickListBothLiked;

  /// Snackbar when you add a name or idea that is already on the list.
  ///
  /// In en, this message translates to:
  /// **'That\'s already on the list.'**
  String get planning_pickListAlreadyOnList;

  /// Snackbar after a library date idea is added to the couple ideas list.
  ///
  /// In en, this message translates to:
  /// **'Added {title} to your ideas'**
  String planning_pickListAddedToIdeas(String title);

  /// Snackbar after a name or idea is removed.
  ///
  /// In en, this message translates to:
  /// **'Removed {item}'**
  String planning_pickListRemoved(String item);

  /// Line in the idea sheet saying who added the idea; name is the member name.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String planning_pickListAddedBy(String name);

  /// Line in the idea sheet when you added the idea.
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get planning_pickListAddedByYou;

  /// Snackbar when your partner changed the same name or idea at the same time.
  ///
  /// In en, this message translates to:
  /// **'Your partner just changed this. Showing theirs.'**
  String get planning_pickListPartnerChanged;

  /// Tooltip on a heart you have given a name.
  ///
  /// In en, this message translates to:
  /// **'Loved, only you can see this'**
  String get planning_pickListLovedPrivate;

  /// Tooltip on a like you have given an idea.
  ///
  /// In en, this message translates to:
  /// **'Liked, only you can see this'**
  String get planning_pickListLikedPrivate;

  /// Tooltip on the heart button of a name.
  ///
  /// In en, this message translates to:
  /// **'Love {name}'**
  String planning_pickListLoveName(String name);

  /// Tooltip on the like button of an idea.
  ///
  /// In en, this message translates to:
  /// **'Like {idea}'**
  String planning_pickListLikeIdea(String idea);

  /// Small badge on a new match.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get planning_pickListNew;

  /// Title of a names list that has no title.
  ///
  /// In en, this message translates to:
  /// **'Names we like'**
  String get planning_pickListDefaultTitleNames;

  /// Title of an ideas list that has no title.
  ///
  /// In en, this message translates to:
  /// **'Ideas'**
  String get planning_pickListDefaultTitleIdeas;

  /// Screen reader label of the skeleton shown while a names or ideas list loads.
  ///
  /// In en, this message translates to:
  /// **'Loading the list'**
  String get planning_pickListLoadingList;

  /// Label of the field that adds a name.
  ///
  /// In en, this message translates to:
  /// **'Add a name'**
  String get planning_pickListAddNameLabel;

  /// Label of the field that adds an idea.
  ///
  /// In en, this message translates to:
  /// **'Add an idea'**
  String get planning_pickListAddIdeaLabel;

  /// Tooltip of the button that adds a name.
  ///
  /// In en, this message translates to:
  /// **'Add name'**
  String get planning_pickListAddNameTooltip;

  /// Tooltip of the button that adds an idea.
  ///
  /// In en, this message translates to:
  /// **'Add idea'**
  String get planning_pickListAddIdeaTooltip;

  /// Info note on a names template.
  ///
  /// In en, this message translates to:
  /// **'Hearts are added in each plan, not the template.'**
  String get planning_pickListTemplateNoteNames;

  /// Info note on an ideas template.
  ///
  /// In en, this message translates to:
  /// **'Likes are added in each plan, not the template.'**
  String get planning_pickListTemplateNoteIdeas;

  /// Info note on a names list about hearts being private.
  ///
  /// In en, this message translates to:
  /// **'Your hearts are private. A name shows here as loved only when you both heart it.'**
  String get planning_pickListPrivacyNames;

  /// Info note on an ideas list about likes being private.
  ///
  /// In en, this message translates to:
  /// **'Your likes are private. An idea shows as liked only when you both like it.'**
  String get planning_pickListPrivacyIdeas;

  /// Filter chip on a names list.
  ///
  /// In en, this message translates to:
  /// **'Only my hearts'**
  String get planning_pickListOnlyMyHearts;

  /// Filter chip on an ideas list.
  ///
  /// In en, this message translates to:
  /// **'Only my likes'**
  String get planning_pickListOnlyMyLikes;

  /// Hint of the search field of a names list.
  ///
  /// In en, this message translates to:
  /// **'Search names'**
  String get planning_pickListSearchNames;

  /// Hint of the search field of an ideas list.
  ///
  /// In en, this message translates to:
  /// **'Search ideas'**
  String get planning_pickListSearchIdeas;

  /// Number of names found by a search.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} name} other{{count} names}}'**
  String planning_pickListSearchCountNames(int count);

  /// Number of ideas found by a search.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} idea} other{{count} ideas}}'**
  String planning_pickListSearchCountIdeas(int count);

  /// Error under the name or idea field when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Write something'**
  String get planning_pickListWriteSomething;

  /// Title of the sheet that edits a name, and the label of its name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get planning_pickListSheetNameTitle;

  /// Label of the idea field in the idea sheet.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get planning_pickListSheetIdea;

  /// Label of the note field in the name and idea sheet.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get planning_pickListSheetNote;

  /// Hint of the note field when editing a name.
  ///
  /// In en, this message translates to:
  /// **'What it means, who it honours…'**
  String get planning_pickListSheetNoteHintNames;

  /// Hint of the note field when editing an idea.
  ///
  /// In en, this message translates to:
  /// **'Anything to remember'**
  String get planning_pickListSheetNoteHintIdeas;

  /// Label of the optional link field in the idea sheet.
  ///
  /// In en, this message translates to:
  /// **'Link (optional)'**
  String get planning_pickListSheetLink;

  /// Example hint of the link field in the idea sheet.
  ///
  /// In en, this message translates to:
  /// **'instagram.com/p/…'**
  String get planning_pickListSheetLinkHint;

  /// Row that deletes a name or idea in its sheet.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get planning_pickListSheetDelete;

  /// Button in the idea sheet that turns the idea into a date plan.
  ///
  /// In en, this message translates to:
  /// **'Plan this date'**
  String get planning_pickListSheetPlanDate;

  /// Screen reader hint on the privacy note that opens the manual.
  ///
  /// In en, this message translates to:
  /// **'Opens how hearts work'**
  String get planning_pickListNoteOpensHearts;

  /// Plan text block: placeholder shown in an empty text block.
  ///
  /// In en, this message translates to:
  /// **'Write something…'**
  String get planning_noteWritePlaceholder;

  /// Plan text block warning snackbar when the text is over the save limit.
  ///
  /// In en, this message translates to:
  /// **'That text is too long to save. Split it into two blocks.'**
  String get planning_noteTooLong;

  /// Plan text block snackbar when pasted formatting that the editor cannot keep was dropped on save.
  ///
  /// In en, this message translates to:
  /// **'Some formatting is not supported here and was removed.'**
  String get planning_noteFormattingRemoved;

  /// Plan text block snackbar after the person's own version is copied to the clipboard when resolving a save conflict.
  ///
  /// In en, this message translates to:
  /// **'Your text is copied.'**
  String get planning_noteCopied;

  /// Trip cover hero: screen reader label of the blank cover before any photo is added.
  ///
  /// In en, this message translates to:
  /// **'No cover photo yet. Use the camera to add one.'**
  String get planning_tripCoverNone;

  /// Trip cover hero: screen reader label of the cover when it has one photo.
  ///
  /// In en, this message translates to:
  /// **'Cover photo. Double tap to open.'**
  String get planning_tripCoverOne;

  /// Trip cover hero: screen reader label of the cover when it has several photos; {index} is the shown photo's number.
  ///
  /// In en, this message translates to:
  /// **'Cover photo {index} of {total}. Swipe for more. Double tap to open.'**
  String planning_tripCoverMany(int index, int total);

  /// Trip cover hero: button over the cover that opens the trip destination in maps.
  ///
  /// In en, this message translates to:
  /// **'See on map'**
  String get planning_tripCoverSeeOnMap;

  /// Trip cover hero: tooltip of the camera button over the cover.
  ///
  /// In en, this message translates to:
  /// **'Edit cover'**
  String get planning_tripCoverEdit;

  /// Trip cover hero: camera menu item that adds photos from the phone.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get planning_tripCoverAddPhotos;

  /// Trip cover hero: camera menu item that adds a photo from a web link.
  ///
  /// In en, this message translates to:
  /// **'Add from a link'**
  String get planning_tripCoverAddFromLink;

  /// Trip cover hero: camera menu item that removes the shown cover photo.
  ///
  /// In en, this message translates to:
  /// **'Remove this photo'**
  String get planning_tripCoverRemove;

  /// Wishlist block: title of the confirm dialog for marking a gift as given.
  ///
  /// In en, this message translates to:
  /// **'Mark as given?'**
  String get planning_wishlistGiveTitle;

  /// Wishlist block: message of the Mark as given dialog; {partner} is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'{partner} will see it as received.'**
  String planning_wishlistGiveMessage(String partner);

  /// Wishlist block: confirm button and menu item for marking a gift as given.
  ///
  /// In en, this message translates to:
  /// **'Mark as given'**
  String get planning_wishlistGiveConfirm;

  /// Wishlist block: title of the confirm dialog for removing a wish.
  ///
  /// In en, this message translates to:
  /// **'Remove this wish?'**
  String get planning_wishlistRemoveWishTitle;

  /// Wishlist block: message of the remove wish dialog; {wish} is the wish's name.
  ///
  /// In en, this message translates to:
  /// **'\"{wish}\" will be removed from the list.'**
  String planning_wishlistRemoveWishMessage(String wish);

  /// Wishlist block: confirm button and menu item that removes a wish or idea.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get planning_wishlistRemove;

  /// Wishlist block: title of the confirm dialog for removing a private gift idea.
  ///
  /// In en, this message translates to:
  /// **'Remove this idea?'**
  String get planning_wishlistRemoveIdeaTitle;

  /// Wishlist block: message of the remove idea dialog; {idea} is the idea's name.
  ///
  /// In en, this message translates to:
  /// **'\"{idea}\" will be removed from your ideas.'**
  String planning_wishlistRemoveIdeaMessage(String idea);

  /// Wishlist block: stands in for the partner's first name when it is not known.
  ///
  /// In en, this message translates to:
  /// **'Your partner'**
  String get planning_wishlistYourPartner;

  /// Wishlist block: heading when the block has no title of its own.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get planning_wishlistTitle;

  /// Wishlist block: shown on a template's wishlist block.
  ///
  /// In en, this message translates to:
  /// **'Wishes are added in each plan, not the template.'**
  String get planning_wishlistTemplateNote;

  /// Wishlist block: tooltip of the menu on a wish.
  ///
  /// In en, this message translates to:
  /// **'Wish options'**
  String get planning_wishlistOptions;

  /// Wishlist block: menu item that edits a wish or idea.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get planning_wishlistEdit;

  /// Wishlist block: menu item that undoes Got it on a wish.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get planning_wishlistNotYet;

  /// Wishlist block: private notice when the wisher got the wish themselves; {who} is the wisher's first name.
  ///
  /// In en, this message translates to:
  /// **'{who} got \'{wish}\' — no need to get it.'**
  String planning_wishlistNoticeGot(String who, String wish);

  /// Wishlist block: private notice when the wisher removed a wish the viewer was getting; {who} is the wisher's first name.
  ///
  /// In en, this message translates to:
  /// **'{who} removed \'{wish}\' — it\'s in your Ideas for {who}.'**
  String planning_wishlistNoticeRemoved(String who, String wish);

  /// Wishlist block: section title for wishes not yet assigned to either of them.
  ///
  /// In en, this message translates to:
  /// **'Ours — to sort'**
  String get planning_wishlistSectionOurs;

  /// Wishlist block: status shown on a wish that has been got.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get planning_wishlistGotIt;

  /// Wishlist block: status shown on a wish that was given as a gift.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get planning_wishlistGiven;

  /// Wishlist block: button on a shared wish saying they got it.
  ///
  /// In en, this message translates to:
  /// **'We got it'**
  String get planning_wishlistWeGotIt;

  /// Wishlist block: button that moves a shared wish to the viewer's wishes.
  ///
  /// In en, this message translates to:
  /// **'Move to my wishes'**
  String get planning_wishlistMoveToMine;

  /// Wishlist block: button that moves a shared wish to the partner's wishes; {partner} is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'Move to {partner}\'s wishes'**
  String planning_wishlistMoveToPartner(String partner);

  /// Wishlist block: section title for the viewer's own wishes.
  ///
  /// In en, this message translates to:
  /// **'My wishes'**
  String get planning_wishlistSectionMine;

  /// Wishlist block: status shown on the viewer's wish that the partner gave.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get planning_wishlistReceived;

  /// Wishlist block: button on the viewer's own wish saying they bought it themselves.
  ///
  /// In en, this message translates to:
  /// **'I got it'**
  String get planning_wishlistIGotIt;

  /// Wishlist block: button that opens the wish editor.
  ///
  /// In en, this message translates to:
  /// **'Add a wish'**
  String get planning_wishlistAddWish;

  /// Wishlist block: section title for the partner's wishes; {partner} is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'{partner}\'s wishes'**
  String planning_wishlistSectionPartner(String partner);

  /// Wishlist block: status on the partner's wish that they got themselves.
  ///
  /// In en, this message translates to:
  /// **'{partner} got this'**
  String planning_wishlistPartnerGotThis(String partner);

  /// Wishlist block: status on the partner's wish the viewer gave.
  ///
  /// In en, this message translates to:
  /// **'You gave this'**
  String get planning_wishlistYouGave;

  /// Wishlist block: status on the partner's wish that someone else gave.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get planning_wishlistGivenByPartner;

  /// Wishlist block: status on the partner's wish the viewer will get.
  ///
  /// In en, this message translates to:
  /// **'You\'re getting this'**
  String get planning_wishlistYoureGetting;

  /// Wishlist block: button on the partner's wish to say the viewer will get it.
  ///
  /// In en, this message translates to:
  /// **'I\'ll get this'**
  String get planning_wishlistIllGet;

  /// Wishlist block: tooltip of the menu on a wish the viewer is getting.
  ///
  /// In en, this message translates to:
  /// **'Gift options'**
  String get planning_wishlistGiftOptions;

  /// Wishlist block: menu item that undoes I'll get this.
  ///
  /// In en, this message translates to:
  /// **'Not getting it after all'**
  String get planning_wishlistNotGetting;

  /// Wishlist block: title of the private ideas box; {partner} is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'Ideas for {partner}'**
  String planning_wishlistIdeasTitle(String partner);

  /// Wishlist block: text of the private ideas box.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this.'**
  String get planning_wishlistIdeasPrivate;

  /// Wishlist block: tooltip of the menu on a private idea.
  ///
  /// In en, this message translates to:
  /// **'Idea options'**
  String get planning_wishlistIdeaOptions;

  /// Wishlist block: button that adds a private gift idea.
  ///
  /// In en, this message translates to:
  /// **'Add an idea'**
  String get planning_wishlistAddIdea;

  /// Wishlist block: total the viewer has spent on gifts; {partner} is the partner's first name, {amount} a money amount.
  ///
  /// In en, this message translates to:
  /// **'Your gifts for {partner}: {amount}'**
  String planning_wishlistGiftsTotal(String partner, String amount);

  /// Wishlist block: tooltip of the button that dismisses a notice.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get planning_wishlistDismiss;

  /// Wishlist block: screen reader label of the star on a most wanted wish.
  ///
  /// In en, this message translates to:
  /// **'Most wanted'**
  String get planning_wishlistMostWanted;

  /// Wish editor sheet: title when adding a wish.
  ///
  /// In en, this message translates to:
  /// **'Add a wish'**
  String get planning_wishEditorAddWish;

  /// Wish editor sheet: title when editing a wish.
  ///
  /// In en, this message translates to:
  /// **'Edit wish'**
  String get planning_wishEditorEditWish;

  /// Wish editor sheet: snackbar when the wish was changed elsewhere while editing.
  ///
  /// In en, this message translates to:
  /// **'This wish just changed. Showing the latest.'**
  String get planning_wishEditorChanged;

  /// Wish editor sheet: title when adding a private idea; {partner} is the partner's first name.
  ///
  /// In en, this message translates to:
  /// **'Add an idea for {partner}'**
  String planning_wishEditorAddIdea(String partner);

  /// Wish editor sheet: title when editing a private idea.
  ///
  /// In en, this message translates to:
  /// **'Edit idea'**
  String get planning_wishEditorEditIdea;

  /// Wish editor sheet: error under the name field when empty.
  ///
  /// In en, this message translates to:
  /// **'Name the wish'**
  String get planning_wishEditorNameError;

  /// Wish editor sheet: error under the price field when it cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Enter a price like 12.50'**
  String get planning_wishEditorPriceError;

  /// Wish editor sheet: header button that saves.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get planning_wishEditorSave;

  /// Wish editor sheet: label of the name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get planning_wishEditorName;

  /// Wish editor sheet: example in the empty name field.
  ///
  /// In en, this message translates to:
  /// **'Headphones, a weekend away…'**
  String get planning_wishEditorNameHint;

  /// Wish editor sheet: label of the link field.
  ///
  /// In en, this message translates to:
  /// **'Link (optional)'**
  String get planning_wishEditorLink;

  /// Wish editor sheet: example in the empty link field.
  ///
  /// In en, this message translates to:
  /// **'shop.example/item'**
  String get planning_wishEditorLinkHint;

  /// Wish editor sheet: label of the price field.
  ///
  /// In en, this message translates to:
  /// **'Price (optional)'**
  String get planning_wishEditorPrice;

  /// Wish editor sheet: label of the notes field.
  ///
  /// In en, this message translates to:
  /// **'Size, colour or notes'**
  String get planning_wishEditorNotes;

  /// Wish editor sheet: example in the empty notes field.
  ///
  /// In en, this message translates to:
  /// **'Medium, in blue'**
  String get planning_wishEditorNotesHint;

  /// Wish editor sheet: switch that marks the wish as most wanted.
  ///
  /// In en, this message translates to:
  /// **'Most wanted'**
  String get planning_wishEditorMostWanted;

  /// Photo block: warning when a picked video cannot be read.
  ///
  /// In en, this message translates to:
  /// **'That video couldn\'t be read. Try a different one.'**
  String get planning_photoVideoUnreadable;

  /// Photo block: warning when a video is too large.
  ///
  /// In en, this message translates to:
  /// **'That video is too big. Try a shorter one.'**
  String get planning_photoVideoTooBig;

  /// Photo block: warning when a video is longer than 3 minutes.
  ///
  /// In en, this message translates to:
  /// **'Videos can be up to 3 minutes. Trim it a little shorter.'**
  String get planning_photoVideoTooLong;

  /// Photo block: warning when a video's type is not supported.
  ///
  /// In en, this message translates to:
  /// **'That video type can\'t be used. Try another.'**
  String get planning_photoVideoTypeUnsupported;

  /// Photo block: warning for any other video problem.
  ///
  /// In en, this message translates to:
  /// **'That video couldn\'t be used. Try another.'**
  String get planning_photoVideoUnusable;

  /// Photo block: warning when one picked photo could not be used.
  ///
  /// In en, this message translates to:
  /// **'A photo couldn\'t be used. Try JPEG or PNG.'**
  String get planning_photoRejectedOne;

  /// Photo block: warning when several picked photos could not be used; {count} is how many.
  ///
  /// In en, this message translates to:
  /// **'{count} photos couldn\'t be used. Try JPEG or PNG.'**
  String planning_photoRejectedMany(int count);

  /// Photo block: title of the dialog that asks for a web address, and the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Add from a link'**
  String get planning_photoLinkTitle;

  /// Photo block: label of the web address field.
  ///
  /// In en, this message translates to:
  /// **'Web address'**
  String get planning_photoLinkLabel;

  /// Photo block: hint of the web address field.
  ///
  /// In en, this message translates to:
  /// **'A Pinterest pin, a page or an image'**
  String get planning_photoLinkHint;

  /// Photo block: title of the confirm dialog for removing a video.
  ///
  /// In en, this message translates to:
  /// **'Remove this video?'**
  String get planning_photoRemoveVideoTitle;

  /// Photo block: title of the confirm dialog for removing a photo.
  ///
  /// In en, this message translates to:
  /// **'Remove this photo?'**
  String get planning_photoRemovePhotoTitle;

  /// Photo block: message of the remove photo or video dialog.
  ///
  /// In en, this message translates to:
  /// **'It is removed for both of you.'**
  String get planning_photoRemoveMessage;

  /// Photo block: confirm button of the remove photo or video dialog.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get planning_photoRemoveConfirm;

  /// Photo block: heading when the block has no title of its own.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get planning_photoBlockTitle;

  /// Photo block: screen reader label of a stack of several photos or videos; {media} says what it holds, like 3 photos.
  ///
  /// In en, this message translates to:
  /// **'{media}. Swipe to browse. Double tap to open.'**
  String planning_photoSemMany(String media);

  /// Photo block: screen reader label of a stack with one photo or video; {media} says what it holds, like 1 photo.
  ///
  /// In en, this message translates to:
  /// **'{media}. Double tap to open.'**
  String planning_photoSemOne(String media);

  /// Photo block: progress while several photos upload.
  ///
  /// In en, this message translates to:
  /// **'Adding {n} of {total}'**
  String planning_photoAddingProgress(int n, int total);

  /// Photo block: progress while a video uploads.
  ///
  /// In en, this message translates to:
  /// **'Adding the video…'**
  String get planning_photoAddingVideo;

  /// Photo block: progress while a picture is fetched from a link.
  ///
  /// In en, this message translates to:
  /// **'Getting the picture…'**
  String get planning_photoGettingPicture;

  /// Photo block: button that adds photos from the phone.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get planning_photoAddPhotos;

  /// Photo block: button that adds a video.
  ///
  /// In en, this message translates to:
  /// **'Add a video'**
  String get planning_photoAddVideo;

  /// Photo block: title of the full-screen viewer; {current} is the shown photo's number.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String planning_photoViewerCount(int current, int total);

  /// Photo block: tooltip of the delete button in the viewer on a video.
  ///
  /// In en, this message translates to:
  /// **'Remove video'**
  String get planning_photoRemoveVideoTip;

  /// Photo block: tooltip of the delete button in the viewer on a photo.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get planning_photoRemovePhotoTip;

  /// Photo block: how many photos a stack holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} photo} other{{count} photos}}'**
  String planning_photoCountPhotos(int count);

  /// Photo block: how many videos a stack holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} video} other{{count} videos}}'**
  String planning_photoCountVideos(int count);

  /// Photo block: a stack with both; {photos} is like 2 photos, {videos} like 1 video.
  ///
  /// In en, this message translates to:
  /// **'{photos} and {videos}'**
  String planning_photoCountBoth(String photos, String videos);

  /// Photo block: error when a photo block is full.
  ///
  /// In en, this message translates to:
  /// **'This holds up to 10 photos. Remove one to add another.'**
  String get planning_photoLinkLimit;

  /// Photo block: error when too many links were sent.
  ///
  /// In en, this message translates to:
  /// **'Too many links at once. Try again in a minute.'**
  String get planning_photoLinkRateLimited;

  /// Photo block: error when a linked picture is too large.
  ///
  /// In en, this message translates to:
  /// **'That picture is too big. Try a smaller one.'**
  String get planning_photoLinkTooBig;

  /// Photo block: error when the photo block no longer exists.
  ///
  /// In en, this message translates to:
  /// **'This photo block was removed.'**
  String get planning_photoLinkBlockRemoved;

  /// Photo block: message when a linked picture is still being fetched.
  ///
  /// In en, this message translates to:
  /// **'Still getting it. It\'ll appear here if it works.'**
  String get planning_photoLinkStillWorking;

  /// Photo block: error when a link holds no usable picture.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find a picture at that link. Try the image\'s own address.'**
  String get planning_photoLinkNoImage;

  /// Photo block: generic error when a photo from a link could not be added.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add that photo right now. Try again in a moment.'**
  String get planning_photoLinkFailed;

  /// Date ideas library: name of the section "Outdoors & nature" (a group of ideas), shown as a tab or filter and under an idea.
  ///
  /// In en, this message translates to:
  /// **'Outdoors & nature'**
  String get planning_dateIdeaSection_outdoors;

  /// Date ideas library: name of the section "Active & sporty" (a group of ideas), shown as a tab or filter and under an idea.
  ///
  /// In en, this message translates to:
  /// **'Active & sporty'**
  String get planning_dateIdeaSection_active;

  /// Date ideas library: name of the section "Games & play" (a group of ideas), shown as a tab or filter and under an idea.
  ///
  /// In en, this message translates to:
  /// **'Games & play'**
  String get planning_dateIdeaSection_games;

  /// Date ideas library: name of the section "Cosy at home" (a group of ideas), shown as a tab or filter and under an idea.
  ///
  /// In en, this message translates to:
  /// **'Cosy at home'**
  String get planning_dateIdeaSection_home;

  /// Date ideas library: name of the section "Creative" (a group of ideas), shown as a tab or filter and under an idea.
  ///
  /// In en, this message translates to:
  /// **'Creative'**
  String get planning_dateIdeaSection_creative;

  /// Date ideas library: name of the section "Food & drink" (a group of ideas), shown as a tab or filter and under an idea.
  ///
  /// In en, this message translates to:
  /// **'Food & drink'**
  String get planning_dateIdeaSection_food;

  /// Date ideas library: name of the section "Culture & learning" (a group of ideas), shown as a tab or filter and under an idea.
  ///
  /// In en, this message translates to:
  /// **'Culture & learning'**
  String get planning_dateIdeaSection_culture;

  /// Date ideas library: name of the section "Relax & pamper" (a group of ideas), shown as a tab or filter and under an idea.
  ///
  /// In en, this message translates to:
  /// **'Relax & pamper'**
  String get planning_dateIdeaSection_relax;

  /// Date ideas library: name of the section "Adventures & outings" (a group of ideas), shown as a tab or filter and under an idea.
  ///
  /// In en, this message translates to:
  /// **'Adventures & outings'**
  String get planning_dateIdeaSection_adventure;

  /// Date ideas library: filter chip "Free" that narrows the ideas, also shown as a label under an idea.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get planning_dateIdeaFilter_free;

  /// Date ideas library: filter chip "At home" that narrows the ideas, also shown as a label under an idea.
  ///
  /// In en, this message translates to:
  /// **'At home'**
  String get planning_dateIdeaFilter_atHome;

  /// Date ideas library: filter chip "Daytime" that narrows the ideas, also shown as a label under an idea.
  ///
  /// In en, this message translates to:
  /// **'Daytime'**
  String get planning_dateIdeaFilter_daytime;

  /// Date ideas library: filter chip "Evening" that narrows the ideas, also shown as a label under an idea.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get planning_dateIdeaFilter_evening;

  /// Date ideas library: filter chip "Rainy day" that narrows the ideas, also shown as a label under an idea.
  ///
  /// In en, this message translates to:
  /// **'Rainy day'**
  String get planning_dateIdeaFilter_rainyDay;

  /// Planning Recent screen: screen reader label of the placeholder shown while more plans load.
  ///
  /// In en, this message translates to:
  /// **'Loading more'**
  String get planning_recentLoadingMore;

  /// Shopping trip screen: small badge on an item the partner added during this trip.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get planning_shopNew;

  /// Shopping trip screen: screen reader label of the placeholder shown while the list loads.
  ///
  /// In en, this message translates to:
  /// **'Loading list'**
  String get planning_shopLoadingList;

  /// Shopping trip screen: title when the list has no name of its own.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get planning_shopTitleFallback;

  /// Shopping trip screen: shown when every item on the list is ticked off.
  ///
  /// In en, this message translates to:
  /// **'Everything\'s ticked off.'**
  String get planning_shopAllTicked;

  /// Shopping trip screen: label of the field that adds an item to the list.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get planning_shopAddItem;

  /// Shopping trip screen: example item shown as a hint in the add item field.
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get planning_shopAddItemHint;

  /// Shopping trip screen: the estimated cost of what is left on the list; {amount} is a formatted money amount.
  ///
  /// In en, this message translates to:
  /// **'Estimated total {amount}'**
  String planning_shopEstimatedTotal(String amount);

  /// Shopping trip screen: button that ends the shopping trip.
  ///
  /// In en, this message translates to:
  /// **'Done shopping'**
  String get planning_shopDone;

  /// Shopping trip screen: snackbar when the trip's spending could not be logged.
  ///
  /// In en, this message translates to:
  /// **'Nothing was logged. Try again.'**
  String get planning_shopNothingLogged;

  /// Shopping trip screen: snackbar after the trip's spending is logged; {amount} is a formatted money amount, {plan} is the plan's title.
  ///
  /// In en, this message translates to:
  /// **'Logged {amount} in {plan}'**
  String planning_shopLogged(String amount, String plan);

  /// Shopping trip screen: stands in for the plan's title in the logged snackbar when the plan has none.
  ///
  /// In en, this message translates to:
  /// **'this plan'**
  String get planning_shopThisPlan;

  /// Shopping trip screen: snackbar when the trip cannot end because there is no connection.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. The trip stays open until you\'re back.'**
  String get planning_shopOffline;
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
