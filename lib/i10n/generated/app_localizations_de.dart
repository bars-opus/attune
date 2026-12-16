// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Nano Embryo';

  @override
  String get appDescription => 'Deine innovative App';

  @override
  String get commonContinue => 'Weiter';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonLogin => 'Anmelden';

  @override
  String get commonLogout => 'Abmelden';

  @override
  String get commonDone => 'Fertig';

  @override
  String get commonRetry => 'Nochmal versuchen';

  @override
  String get commonAccept => 'Annehmen';

  @override
  String get commonReject => 'Ablehnen';

  @override
  String get introGetStarted => 'Los geht\'s';

  @override
  String get actionsBlock => 'Nutzer blockieren';

  @override
  String get actionsReport => 'Nutzer melden';

  @override
  String get actionsSend => 'In den Chat senden';

  @override
  String get actionsShare => 'Teilen';

  @override
  String get actionsCopy => 'Link kopieren';

  @override
  String get appInfoVersion => 'Version';

  @override
  String get appInfoSupportEmail => 'Support-E-Mail';

  @override
  String get appInfoAbout => 'Liebe, Dating und du, an einem ruhigen Ort.';

  @override
  String get appInfoVersionCopied => 'Version kopiert';

  @override
  String get appInfoCopyVersionHint => 'Kopiert sie, für eine Nachricht an den Support';

  @override
  String get appInfoWhy => 'Warum Attune';

  @override
  String get appInfoWhySubtitle => 'Was wir aufbauen und warum';

  @override
  String get appInfoWebsite => 'Website';

  @override
  String get appInfoLicences => 'Open-Source-Lizenzen';

  @override
  String get appInfoLicencesSubtitle => 'Die Software, mit der Attune gebaut ist';

  @override
  String introTitle(String appName) {
    return 'Willkommen bei $appName';
  }

  @override
  String get introFeature1Title => 'Sieh deinen Fortschritt';

  @override
  String get introFeature1Description => 'Verfolge deine Entwicklungsschritte mit detaillierten Analysen und Einblicken';

  @override
  String get introFeature2Title => 'Entdecke Vorlagen';

  @override
  String get introFeature2Description => 'Entdecke fertige Bausteine und Bildschirme für eine schnelle Entwicklung';

  @override
  String get introFeature3Title => 'Schnell loslegen';

  @override
  String get introFeature3Description => 'Starte dein Projekt ohne Konfiguration und mit bewährten Vorgehensweisen';

  @override
  String get appleSignIn => 'Mit Apple anmelden';

  @override
  String get googleSignIn => 'Mit Google anmelden';

  @override
  String get appleRegister => 'Weiter mit Apple';

  @override
  String get googleRegister => 'Weiter mit Google';

  @override
  String get emailAndPassword => 'E-Mail und Passwort eingeben';

  @override
  String get signInTitle => 'Anmelden';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get legalConsentPart1 => 'Bitte lies die ';

  @override
  String get legalConsentPart2 => 'Nutzungsbedingungen';

  @override
  String legalConsentPart3(String appName) {
    return ' und die anderen rechtlichen Dokumente, die deine Nutzung von $appName regeln.';
  }

  @override
  String get emailTitle => 'E-Mail';

  @override
  String get passwordTitle => 'Passwort';

  @override
  String get loginEmailLabel => 'E-Mail-Adresse';

  @override
  String get loginEmailHint => 'Gib deine E-Mail-Adresse ein';

  @override
  String get loginPasswordLabel => 'Passwort';

  @override
  String get loginPasswordHint => 'Gib dein Passwort ein';

  @override
  String get loginForgotPasswordPart1 => 'Hast du dein Passwort vergessen? ';

  @override
  String get loginForgotPasswordPart2 => 'Tippe hier';

  @override
  String get loginForgotPasswordPart3 => ', um dein Passwort zurückzusetzen.';

  @override
  String get commonConfirmPasswordLabel => 'Passwort bestätigen';

  @override
  String get commonConfirmPasswordHint => 'Bitte bestätige dein Passwort';

  @override
  String get commonPasswordsDoNotMatch => 'Die Passwörter stimmen nicht überein';

  @override
  String get commonPasswordConfirmRequired => 'Bitte bestätige dein Passwort';

  @override
  String commonFieldIsValid(String field) {
    return '$field ist gültig';
  }

  @override
  String get commonPleaseWait => 'Bitte warte, bis der aktuelle Vorgang abgeschlossen ist';

  @override
  String get commonUnexpectedError => 'Ein unerwarteter Fehler ist aufgetreten. Bitte versuche es noch einmal.';

  @override
  String get commonSomethingWentWrong => 'Etwas ist schiefgelaufen. Bitte versuche es noch einmal.';

  @override
  String get commonEnterEmailAndRetry => 'Bitte gib deine E-Mail-Adresse ein und versuche es noch einmal';

  @override
  String get commonLearnMore => 'Mehr erfahren';

  @override
  String get authSignUpVerificationSent => 'Bestätigungs-E-Mail gesendet! Bitte sieh in deinem Posteingang nach.';

  @override
  String authSignUpFailed(String error) {
    return 'Registrierung fehlgeschlagen: $error';
  }

  @override
  String get authForgotPasswordTitle => 'Passwort vergessen?';

  @override
  String get authForgotPasswordSubtitle => 'Gib deine E-Mail-Adresse ein, dann schicken wir dir einen Link zum Zurücksetzen deines Passworts.';

  @override
  String get authSendResetLink => 'Link zum Zurücksetzen senden';

  @override
  String get authBackToSignIn => 'Zurück zur Anmeldung';

  @override
  String get authUsernameScreenTitle => 'Wähle deinen Benutzernamen';

  @override
  String get authUsernameScreenSubtitle => 'So sehen dich andere. Du kannst ihn später ändern.';

  @override
  String get authUsernameLabel => 'Benutzername';

  @override
  String get authUsernameHint => 'Gib einen Benutzernamen ein';

  @override
  String authUsernameMinLength(int min) {
    return 'Der Benutzername muss mindestens $min Zeichen lang sein';
  }

  @override
  String authUsernameMaxLength(int max) {
    return 'Der Benutzername darf höchstens $max Zeichen lang sein';
  }

  @override
  String get authUsernameFormatError => 'Erlaubt sind nur Buchstaben, Zahlen und Unterstriche';

  @override
  String get authUsernameTaken => 'Dieser Benutzername ist schon vergeben';

  @override
  String get authUsernameCheckError => 'Wir konnten nicht prüfen, ob der Benutzername frei ist. Bitte versuche es noch einmal.';

  @override
  String get authUsernameSaveError => 'Dein Benutzername konnte nicht gespeichert werden. Bitte versuche es noch einmal.';

  @override
  String get authUsernameSavedSuccess => 'Benutzername gespeichert!';

  @override
  String get authUpdatePasswordTitle => 'Neues Passwort erstellen';

  @override
  String get authUpdatePasswordButton => 'Passwort ändern';

  @override
  String get authUpdatePasswordSuccess => 'Passwort geändert. Bitte melde dich erneut an.';

  @override
  String get authPasswordResetSentTitle => 'Sieh in deinem Postfach nach';

  @override
  String get authPasswordResetSentBody => 'Wir haben einen Link zum Zurücksetzen des Passworts gesendet an';

  @override
  String get authPasswordResetSentNote => 'Tippe auf den Link in der E-Mail, um ein neues Passwort festzulegen. Der Link läuft nach 1 Stunde ab.';

  @override
  String get authGuestHello => 'Hallo!';

  @override
  String authGuestOverview(String appName) {
    return 'Du stöberst gerade als Gast in $appName. Melde dich mit deiner Telefonnummer an, um deinen gemeinsamen Raum mit deinem Partner zu starten. Das dauert nur wenige Sekunden.';
  }

  @override
  String authIntroTitle(String appName) {
    return 'Willkommen bei\n$appName';
  }

  @override
  String get authIntroSubtitle => 'Willkommen auf der Plattform, die wir für dich gebaut haben. Viel Freude, das Beste wartet schon.';

  @override
  String get authReadLegalities => 'Rechtliches lesen';

  @override
  String get authPasswordRequired => 'Bitte gib dein Passwort ein';

  @override
  String get authCreatingAccount => 'Konto wird erstellt …';

  @override
  String get authAccountCreatedSuccess => 'Konto erstellt!';

  @override
  String get authCheckEmailToConfirm => 'Bitte bestätige dein Konto über die E-Mail, die wir dir geschickt haben';

  @override
  String get authSigningInWithGoogle => 'Anmeldung mit Google …';

  @override
  String authGoogleSignInFailed(String error) {
    return 'Anmeldung mit Google fehlgeschlagen: $error';
  }

  @override
  String get authAuthenticatingWithApple => 'Authentifizierung mit Apple …';

  @override
  String authAppleSignInFailed(String error) {
    return 'Anmeldung mit Apple fehlgeschlagen: $error';
  }

  @override
  String get authSendingResetEmail => 'E-Mail zum Zurücksetzen wird gesendet …';

  @override
  String get authResetEmailSent => 'E-Mail zum Zurücksetzen gesendet. Sieh in deinem Posteingang nach.';

  @override
  String authPasswordResetFailed(String error) {
    return 'Zurücksetzen des Passworts fehlgeschlagen: $error';
  }

  @override
  String get authVerifyEmailTitle => 'Sieh in deinem Postfach nach';

  @override
  String get authVerifyEmailSubtitle => 'Wir haben einen Bestätigungslink gesendet an';

  @override
  String get authVerifyEmailNote => 'Tippe auf den Link in der E-Mail, um dein Konto zu bestätigen und fortzufahren.';

  @override
  String get authConfirmationResent => 'Bestätigungs-E-Mail erneut gesendet. Sieh in deinem Posteingang nach.';

  @override
  String get authResendFailed => 'Die E-Mail konnte nicht erneut gesendet werden. Bitte versuche es noch einmal.';

  @override
  String get authResendEmailButton => 'Bestätigungs-E-Mail erneut senden';

  @override
  String authResendEmailCooldown(int seconds) {
    return 'E-Mail erneut senden ($seconds s)';
  }

  @override
  String get currencySelectorPlaceholder => 'Währung wählen';

  @override
  String get currencySelectorNoSelected => 'Keine Währung ausgewählt';

  @override
  String get currencySelectorTitle => 'Währung wählen';

  @override
  String get currencySelectorSearchHint => 'Nach Währung, Code oder Flagge suchen …';

  @override
  String get currencySelectorNoResults => 'Keine Währungen gefunden';

  @override
  String get discoverScreenTitle => 'Entdecken';

  @override
  String get discoverSearchHint => 'Suchen …';

  @override
  String get discoverAllShopsRegion => 'Alle Shops in deiner Region';

  @override
  String get discoverAllFreelancers => 'Alle Freelancer in deiner Nähe';

  @override
  String get discoverMarketplaceTitle => 'Marktplatz';

  @override
  String get discoverMarketplaceSubtitle => 'Kaufe Beauty-Produkte mit Barzahlung bei Lieferung';

  @override
  String get discoverBrowseProducts => 'Produkte durchstöbern';

  @override
  String get discoverMyOrders => 'Meine Bestellungen';

  @override
  String get discoverCartTooltip => 'Warenkorb';

  @override
  String get homeScheduleTabLabel => 'Zeitplan';

  @override
  String get homeDashboardTabLabel => 'Übersicht';

  @override
  String get homeMapTabLabel => 'Karte';

  @override
  String get validationRequired => 'Dieses Feld ist erforderlich';

  @override
  String get validationEmailInvalid => 'Bitte gib eine gültige E-Mail-Adresse ein';

  @override
  String validationPasswordLength(int minLength) {
    return 'Das Passwort muss mindestens $minLength Zeichen lang sein';
  }

  @override
  String get validationPasswordUppercase => 'Das Passwort muss mindestens einen Großbuchstaben enthalten';

  @override
  String get loggingInIndicatorText => 'Anmeldung läuft …';

  @override
  String get loginSuccessful => 'Anmeldung erfolgreich!\nWillkommen zurück';

  @override
  String get errorLoginFailed => 'Anmeldung fehlgeschlagen. Bitte überprüfe deine Zugangsdaten';

  @override
  String get errorNetwork => 'Netzwerkfehler. Bitte überprüfe deine Verbindung';

  @override
  String get homeTitle => 'Start';

  @override
  String get profileTitle => 'Profil';

  @override
  String get chatTitle => 'Chat';

  @override
  String get editProfileNameFieldTitle => 'Name';

  @override
  String get editProfileNameFieldLabel => 'Vollständiger Name';

  @override
  String get editProfileUserFieldNameTitle => 'Benutzername';

  @override
  String get editProfileUsernameFieldLabel => '@benutzername';

  @override
  String get editProfileBioFieldTitle => 'Bio';

  @override
  String get editProfileBioFieldLabel => 'Erzähl uns von dir';

  @override
  String get editProfileScreenTitle => 'Profil bearbeiten';

  @override
  String get editProfileSettingTitle => 'Kontoeinstellungen';

  @override
  String get editProfileSettingSubtitle => 'Verwalte dein Konto';

  @override
  String get editProfileScreenEditShopTitle => 'Shop bearbeiten';

  @override
  String get editProfileScreenEditShopSubtitle => 'Ändere die Informationen zu deinem Shop';

  @override
  String get languageScreenSubtitle => 'Wähle deine bevorzugte Sprache für die App-Oberfläche.\nDeine Geräteeinstellungen ändern sich dadurch nicht.';

  @override
  String get languageScreeUseDeviceLang => 'Gerätesprache verwenden.';

  @override
  String get languageScreeUseDeviceLangNote => 'Die Sprache wird zurückgesetzt und entspricht dann der Systemsprache deines Geräts.';

  @override
  String get settingsScreenTitle => 'Einstellungen';

  @override
  String get accountSectionTitle => 'Konto';

  @override
  String get profileItemTitle => 'Profil';

  @override
  String get profileItemSubtitle => 'Verwalte deine persönlichen Daten';

  @override
  String get locationItemTitle => 'Standort ändern';

  @override
  String get locationItemSubtitle => 'Ändere deine aktuelle Stadt';

  @override
  String get saveItemTitle => 'Gespeicherte Inhalte';

  @override
  String get saveItemSubtitle => 'Inhalte, die du gespeichert hast';

  @override
  String get notificationsItemTitle => 'Benachrichtigungen';

  @override
  String get notificationsItemSubtitle => 'Chat, Aufgaben und Zielerinnerungen';

  @override
  String get mutedItemTitle => 'Stummgeschaltete Konten';

  @override
  String get mutedItemSubtitle => 'Anonyme Meinungen-Konten, die du stummgeschaltet hast';

  @override
  String get qrCodeItemTitle => 'QR-Code teilen';

  @override
  String get qrCodeItemSubtitle => 'Teile den QR-Code deines Kontos';

  @override
  String get shareProfileItemTitle => 'Profil teilen';

  @override
  String get shareProfileItemSubtitle => 'Teile dein Profil mit Freunden';

  @override
  String get appSettingsSectionTitle => 'App-Einstellungen';

  @override
  String get appSettingsSectionSubtitle => 'Passe dein Erlebnis an';

  @override
  String get themeItemTitle => 'Design';

  @override
  String get themeItemSubtitle => 'Hell, Dunkel oder System';

  @override
  String get languageItemTitle => 'Sprache';

  @override
  String get languageItemSubtitle => 'App-Sprache ändern';

  @override
  String get biometricItemTitle => 'Biometrische Anmeldung';

  @override
  String get biometricItemSubtitle => 'Face ID oder Touch ID verwenden';

  @override
  String get supportSectionTitle => 'Support';

  @override
  String get guideItemTitle => 'Benutzerhandbuch';

  @override
  String get guideItemSubtitle => 'Dokumentation und Anleitungen';

  @override
  String get helpItemTitle => 'Hilfe';

  @override
  String get helpItemSubtitle => 'Antworten und wie du uns erreichst';

  @override
  String get feedbackItemTitle => 'Feedback senden';

  @override
  String get feedbackItemSubtitle => 'Teile deine Gedanken mit uns';

  @override
  String get rateItemTitle => 'App bewerten';

  @override
  String get rateItemSubtitle => 'Hinterlasse eine Bewertung';

  @override
  String appInfoItemTitle(String appName) {
    return 'Über $appName';
  }

  @override
  String get appInfoItemSubtitle => 'Version, Links und Lizenzen';

  @override
  String get legalSectionTitle => 'Rechtliches';

  @override
  String get termsItemTitle => 'Nutzungsbedingungen, Datenschutz und Richtlinien';

  @override
  String get termsItemSubtitle => 'Lies unsere Bedingungen';

  @override
  String get licensesItemTitle => 'Open-Source-Lizenzen';

  @override
  String get licensesItemSubtitle => 'Bibliotheken und Lizenzen von Drittanbietern';

  @override
  String get accountActionsSectionTitle => 'Kontoaktionen';

  @override
  String get deactivateItemTitle => 'Deaktivieren';

  @override
  String get deactivateItemSubtitle => 'Dein Konto deaktivieren';

  @override
  String get deleteItemTitle => 'Konto löschen';

  @override
  String get deleteItemSubtitle => 'Dein Konto dauerhaft entfernen';

  @override
  String get logoutItemTitle => 'Abmelden';

  @override
  String get logoutItemSubtitle => 'Von deinem Konto abmelden';

  @override
  String get logoutFailed => 'Du konntest nicht abgemeldet werden. Überprüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get loadingDefaultMessage => 'Lädt …';

  @override
  String get emptyStateNoDataTitle => 'Hier ist noch nichts';

  @override
  String get emptyStateNoDataSubtitle => 'Sobald es etwas zu zeigen gibt, erscheint es hier.';

  @override
  String get emptyStateNoResultsTitle => 'Keine Treffer';

  @override
  String get emptyStateNoResultsSubtitle => 'Versuche es mit einem anderen Wort oder Filter.';

  @override
  String get emptyStateNoInternetTitle => 'Du bist offline';

  @override
  String get emptyStateNoInternetSubtitle => 'Überprüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get emptyStateNoMessagesTitle => 'Noch keine Nachrichten';

  @override
  String get emptyStateNoMessagesSubtitle => 'Sag Hallo, um euer Gespräch zu beginnen.';

  @override
  String get emptyStateRefresh => 'Aktualisieren';

  @override
  String get emptyStateClearFilters => 'Filter zurücksetzen';

  @override
  String get emptyStateRetry => 'Nochmal versuchen';

  @override
  String get emptyStateStartChat => 'Hallo sagen';

  @override
  String get errorNetworkTitle => 'Verbindungsfehler';

  @override
  String get errorNetworkSubtitle => 'Die Verbindung zum Server ist nicht möglich. Überprüfe deine Internetverbindung.';

  @override
  String get errorServerTitle => 'Serverfehler';

  @override
  String get errorServerSubtitle => 'Bei uns ist etwas schiefgelaufen. Bitte versuche es später noch einmal.';

  @override
  String get errorClientTitle => 'Anfragefehler';

  @override
  String get errorClientSubtitle => 'Mit deiner Anfrage gab es ein Problem. Bitte überprüfe sie und versuche es noch einmal.';

  @override
  String get errorParsingTitle => 'Datenfehler';

  @override
  String errorParsingSubtitle(String dataType) {
    return '$dataType konnte nicht verarbeitet werden. Das kann ein vorübergehendes Problem sein.';
  }

  @override
  String get errorPermissionTitle => 'Zugriff verweigert';

  @override
  String errorPermissionSubtitle(String dataType) {
    return 'Du hast keine Berechtigung, auf $dataType zuzugreifen.';
  }

  @override
  String get errorGenericTitle => 'Etwas ist schiefgelaufen';

  @override
  String errorGenericSubtitle(String dataType) {
    return 'Beim Laden von $dataType ist ein unerwarteter Fehler aufgetreten. Bitte versuche es noch einmal.';
  }

  @override
  String get errorRetry => 'Nochmal versuchen';

  @override
  String get errorCheckSettings => 'Einstellungen prüfen';

  @override
  String get errorReport => 'Problem melden';

  @override
  String get errorGoBack => 'Zurück';

  @override
  String get errorRefresh => 'Aktualisieren';

  @override
  String get errorRequestAccess => 'Zugriff anfragen';

  @override
  String get errorContactSupport => 'Support kontaktieren';

  @override
  String get privacyPolicyTitle => 'Datenschutzerklärung';

  @override
  String privacyPolicyContent(String appName) {
    return 'Diese Datenschutzerklärung erklärt, wie Bars Opus, Ltd. („wir“, „uns“) deine Informationen erhebt, verwendet und schützt, wenn du $appName nutzt.\n\nWir erheben Informationen, die du uns direkt gibst, zum Beispiel wenn du ein Konto erstellst, dein Profil ausfüllst oder den Support kontaktierst. Wir erfassen außerdem automatisch bestimmte Informationen über dein Gerät und darüber, wie du $appName nutzt. Wir verwenden Cookies und ähnliche Tracking-Technologien, um Aktivitäten nachzuverfolgen und bestimmte Informationen zu speichern.\n\nWir verwenden die erhobenen Informationen, um $appName bereitzustellen, zu betreiben und zu verbessern. Wir können deine Informationen an externe Dienstleister weitergeben, die in unserem Auftrag Leistungen erbringen. Wir können deine Informationen offenlegen, wenn das gesetzlich vorgeschrieben ist oder um unsere Rechte und unsere Sicherheit zu schützen.\n\nDu hast das Recht, auf deine personenbezogenen Daten zuzugreifen, sie zu berichtigen oder zu löschen. Wir setzen geeignete technische und organisatorische Maßnahmen ein, um deine Informationen zu schützen. Wir können diese Datenschutzerklärung von Zeit zu Zeit aktualisieren. Über Änderungen informieren wir dich.';
  }

  @override
  String privacyPolicyFooter(String appName, DateTime currentDate) {
    final intl.DateFormat currentDateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String currentDateString = currentDateDateFormat.format(currentDate);

    return 'Datenschutzerklärung von $appName - Zuletzt aktualisiert: $currentDateString';
  }

  @override
  String get termsTitle => 'Nutzungsbedingungen';

  @override
  String get childSafetyTitle => 'Standards zum Schutz von Kindern';

  @override
  String termsContent(String appName, String supportEmail) {
    return 'Diese Nutzungsbedingungen („Bedingungen“) regeln deinen Zugriff auf $appName und deine Nutzung von $appName. Indem du auf $appName zugreifst oder es nutzt, erklärst du dich an diese Bedingungen gebunden.\n\nDu musst mindestens 13 Jahre alt sein, um $appName zu nutzen. Du bist dafür verantwortlich, deine Zugangsdaten zu schützen, und für alle Aktivitäten unter deinem Konto. Du darfst $appName nicht für rechtswidrige oder unbefugte Zwecke nutzen.\n\nWir behalten uns das Recht vor, $appName jederzeit zu ändern, auszusetzen oder einzustellen. Alle Inhalte in $appName sind Eigentum von Bars Opus, Ltd. oder seiner Lizenzgeber.\n\nWir können deinen Zugang zu $appName sofort beenden oder aussetzen, wenn du gegen diese Bedingungen verstößt. Diese Bedingungen unterliegen dem Recht von England und Wales und werden nach diesem ausgelegt.\n\nBei Fragen zu diesen Bedingungen kontaktiere uns unter $supportEmail.';
  }

  @override
  String get dashboardTitle => 'Übersicht';

  @override
  String get dashboardSubtitle => 'Verwalte die Aktivitäten deines Shops effizient';

  @override
  String get dashboardSectionTitle => 'Übersicht';

  @override
  String get dashboardSectionSubtitle => 'Überblick über die Leistung und die wichtigsten Kennzahlen deines Shops';

  @override
  String get dashboardPayoutTitle => 'Auszahlung anfordern';

  @override
  String get dashboardPayoutContent => 'Shop-Inhaber können wöchentliche Auszahlungen anfordern. Öffne den Bereich „Einnahmen“, prüfe dein Guthaben und sende eine Auszahlungsanfrage. Die Beträge werden in der Regel innerhalb von 3 bis 5 Werktagen bearbeitet.';

  @override
  String get dashboardAnalyticsTitle => 'Analyse-Übersicht';

  @override
  String get dashboardAnalyticsContent => 'Verfolge die Leistung deines Shops mit Echtzeit-Analysen. Behalte Verkaufstrends, Kundenbindung und Lagerbestände über interaktive Diagramme und Berichte im Blick.';

  @override
  String get dashboardScreenshotTitle => 'Übersicht auf einen Blick';

  @override
  String get dashboardScreenshotContent => 'Die Hauptübersicht zeigt dir die wichtigsten Kennzahlen deines Shops, die letzten Aktivitäten und einen schnellen Zugang zu den wichtigsten Funktionen.';

  @override
  String get categoryFeatures => 'Funktionen';

  @override
  String get categoryDashboard => 'Übersicht';

  @override
  String get faqDashboard1Question => 'Wann kann ich eine Auszahlung anfordern?';

  @override
  String get faqDashboard1Answer => 'Du kannst deine Auszahlung einmal pro Woche anfordern, jeden Samstag. Einsendeschluss ist jeweils freitags um 23:59 Uhr. Auszahlungen werden innerhalb von 3 bis 5 Werktagen bearbeitet.';

  @override
  String get faqDashboard2Question => 'Wo fordere ich meine Auszahlung an?';

  @override
  String get faqDashboard2Answer => 'Öffne deine Übersicht und tippe auf den Bereich „Einnahmen“. Dort siehst du dein aktuelles Guthaben und die Schaltfläche „Auszahlung anfordern“. Folge den Schritten, um deine Anfrage abzuschließen.';

  @override
  String get profileScreenCantChatWithYourself => 'Du kannst nicht mit dir selbst chatten';

  @override
  String get profileScreenStartingConversation => 'Gespräch wird gestartet …';

  @override
  String get profileScreenNoActiveSession => 'Keine aktive Sitzung. Bitte melde dich erneut an.';

  @override
  String get profileScreenSignInToChatMessage => 'Du musst dich anmelden, um eine Nachricht zu senden';

  @override
  String get profileScreenFollowFeatureComingSoon => 'Die Folgen-Funktion kommt bald';

  @override
  String get profileScreenEnterBioPlaceholder => 'Schreib eine Bio, damit die Leute dich kennenlernen können';

  @override
  String get profileScreenNoBioYet => 'Noch keine Bio';

  @override
  String get profileScreenErrorLoadingProfileBody => 'Das Profil konnte nicht geladen werden. Überprüfe deine Internetverbindung und versuche es noch einmal.';

  @override
  String get profileScreenLoadingNotifications => 'Lädt …';

  @override
  String get profileHeaderBookingsStatLabel => 'Buchungen';

  @override
  String get profileHeaderOrdersStatLabel => 'Bestellungen';

  @override
  String get profileHeaderEditProfileButton => 'Profil bearbeiten';

  @override
  String get profileHeaderMessageButton => 'Nachricht';

  @override
  String get editableProfileAvatarTakePhoto => 'Foto aufnehmen';

  @override
  String get editableProfileAvatarChooseGallery => 'Aus der Galerie wählen';

  @override
  String get editProfileScreenAccountTypeLabel => 'Kontotyp';

  @override
  String get editProfileScreenAccountTypeSubtitle => 'Wähle, wie du diese App nutzen möchtest. Davon hängt ab, welche Funktionen dir zur Verfügung stehen.';

  @override
  String get editProfileScreenUpdatingAccountType => 'Kontotyp wird aktualisiert …';

  @override
  String get editProfileScreenPleaseLogIn => 'Bitte melde dich an';

  @override
  String get editProfileScreenNameLabel => 'Name';

  @override
  String get editProfileScreenNameHint => 'Gib deinen Namen ein';

  @override
  String get editProfileScreenUsernameLabel => 'Benutzername';

  @override
  String get editProfileScreenUsernameHint => 'Gib einen Benutzernamen ein';

  @override
  String get editProfileScreenBioLabel => 'Bio';

  @override
  String get editProfileScreenBioHint => 'Erzähl etwas über dich';

  @override
  String get editProfileScreenEditWorkProfileTitle => 'Berufsprofil bearbeiten';

  @override
  String get profileTabsAppointments => 'Termine';

  @override
  String get profileTabsBuys => 'Käufe';

  @override
  String get profileTabsSaves => 'Gespeichert';

  @override
  String get searchScreenSearchHint => 'Shops, Fachleute, Produkte suchen …';

  @override
  String get searchScreenNoResultsFound => 'Keine Ergebnisse gefunden';

  @override
  String searchScreenNoResultsCategory(String category) {
    return 'Keine Ergebnisse für $category gefunden';
  }

  @override
  String searchScreenSearchedFor(String query) {
    return 'Gesucht nach: „$query“';
  }

  @override
  String get searchScreenSomethingWentWrong => 'Etwas ist schiefgelaufen';

  @override
  String get searchAppBarSearchHint => 'Suchen …';

  @override
  String get searchSuggestionsHint => 'Suche nach Shops, Fachleuten für Hausbesuche oder Haarprodukten zum Kaufen';

  @override
  String get searchSuggestionsRecentSearches => 'Letzte Suchen';

  @override
  String get searchSuggestionsClearAll => 'Alle löschen';

  @override
  String get searchEmptyStateNoResults => 'Keine Ergebnisse gefunden';

  @override
  String searchEmptyStateCouldNotFind(String query) {
    return 'Wir haben nichts zu „$query“ gefunden';
  }

  @override
  String get searchEmptyStateTryThese => 'Probiere stattdessen diese:';

  @override
  String get searchResultsShopsHeader => 'Shops';

  @override
  String get searchResultsSeeAll => 'Alle ansehen';

  @override
  String searchResultsTitle(String category) {
    return 'Ergebnisse für $category';
  }

  @override
  String searchResultsSearchingFor(String query) {
    return 'Suche nach „$query“';
  }

  @override
  String get searchResultsTryDifferent => 'Probiere andere Suchbegriffe oder entferne Filter';

  @override
  String get searchResultsSomethingWentWrong => 'Etwas ist schiefgelaufen';

  @override
  String nearYouShopsTitle(int km) {
    return 'In deiner Nähe\nim Umkreis von $km km';
  }

  @override
  String nearYouShopsBody(int km) {
    return 'Shops im Umkreis von $km km um deinen aktuellen Standort, sortiert vom nächsten zum entferntesten. Lege deinen Standort einfach einmal fest, und wir zeigen dir, was in der Nähe ist, ob du zu Hause, bei der Arbeit oder in einem neuen Viertel unterwegs bist. Praktisch für kurzfristige Buchungen oder wenn du lieber zu Fuß gehst.';
  }

  @override
  String get nearYouShopsEmptyNoFilter => 'Keine Shops in der Nähe gefunden';

  @override
  String nearYouShopsEmptyWithFilter(String luxury) {
    return 'Keine $luxury-Shops in der Nähe gefunden';
  }

  @override
  String nearYouShopsEmptySubtitle(String location) {
    return 'Shops in $location werden hier angezeigt, sobald sie verfügbar sind';
  }

  @override
  String get premiumShopsScreenTitle => 'Premium-Shops';

  @override
  String get premiumShopsEmpty => 'Keine Premium-Shops gefunden';

  @override
  String get premiumShopsHorizontalTitle => 'Premium-Shops\nfür Premium-Looks';

  @override
  String get premiumShopsHorizontalBody => 'Handverlesene hochwertige Salons und Spas mit Luxuserlebnissen. Diese Shops gelten nach ihren Leistungen, Preisen und Kundenbewertungen als Luxus oder Ultra-Luxus. Ideal, wenn du das gewisse Etwas an Eleganz suchst.';

  @override
  String get premiumShopsHorizontalEmptyNoFilter => 'Keine Premium-Shops verfügbar';

  @override
  String premiumShopsHorizontalEmptyWithFilter(String luxury) {
    return 'Keine $luxury-Premium-Shops verfügbar';
  }

  @override
  String get premiumShopsHorizontalEmptySubtitle => 'Shops werden hier angezeigt, sobald sie verfügbar sind';

  @override
  String get topRatedShopsHorizontalTitle => 'Bestbewertet';

  @override
  String topRatedShopsHorizontalTitleWithLocation(String location) {
    return 'Bestbewertet \nin $location';
  }

  @override
  String get topRatedShopsHorizontalBody => 'Shops mit den besten Kundenbewertungen (ab 4,5 Sternen) und einer soliden Anzahl an Bewertungen. Sie sind die Favoriten unserer Community und werden immer wieder für Qualität, Service und Professionalität gelobt. Ein guter Anfang, wenn du verlässliche Optionen suchst, die viele schätzen.';

  @override
  String get topRatedShopsHorizontalEmptyNoFilter => 'Keine bestbewerteten Shops verfügbar';

  @override
  String topRatedShopsHorizontalEmptyWithFilter(String luxury) {
    return 'Keine $luxury-Premium-Shops verfügbar';
  }

  @override
  String get topRatedShopsHorizontalEmptySubtitle => 'Shops werden hier angezeigt, sobald sie verfügbar sind';

  @override
  String get topRatedShopsScreenTitle => 'Bestbewertete Shops';

  @override
  String get topRatedShopsEmpty => 'Keine bestbewerteten Shops gefunden';

  @override
  String get nearYouFreelancersScreenTitle => 'Freelancer in deiner Nähe';

  @override
  String get nearYouFreelancersEmpty => 'Keine Freelancer in der Nähe gefunden';

  @override
  String get nearYouFreelancersEmptySubtitle => 'Vergrößere deinen Suchbereich oder ändere den Standort';

  @override
  String get topRatedFreelancersScreenTitle => 'Bestbewertete Freelancer';

  @override
  String get topRatedFreelancersEmpty => 'Keine bestbewerteten Freelancer gefunden';

  @override
  String get topRatedFreelancersEmptySubtitle => 'Passe deinen Suchbereich an';

  @override
  String topRatedFreelancersHorizontalTitle(String location) {
    return 'Bestbewertet \nin $location';
  }

  @override
  String get topRatedFreelancersHorizontalBody => 'Handverlesene hochwertige Fachleute mit Luxuserlebnissen. Diese Freelancer gelten nach Qualität ihrer Arbeit, Preisen und Kundenbewertungen als bestbewertet. Ideal, wenn du das gewisse Etwas an Exzellenz suchst.';

  @override
  String nearYouFreelancersHorizontalTitle(String location) {
    return 'Freelancer in deiner Nähe in $location';
  }

  @override
  String get nearYouFreelancersHorizontalBody => 'Qualifizierte Fachleute in deiner Nähe. Diese Freelancer sind für kurzfristige Buchungen verfügbar und bieten bequemen Service vor Ort. Ideal, wenn dir Verlässlichkeit und Nähe wichtig sind.';

  @override
  String get nearYouFreelancersHorizontalEmpty => 'Keine bestbewerteten Freelancer verfügbar';

  @override
  String get nearYouFreelancersHorizontalEmptySubtitle => 'Freelancer werden hier angezeigt, sobald sie verfügbar sind';

  @override
  String get shopNoLocationSetTitle => 'Lege deinen Standort fest, um zu entdecken';

  @override
  String get shopNoLocationSetContent => 'Lege deinen Standort fest, um Premium-Shops und bestbewertete Shops in deiner Nähe zu entdecken.';

  @override
  String get providerTypeShops => 'Shops';

  @override
  String get providerTypeFreelancers => 'Freelancer';

  @override
  String get providerTypeBuy => 'Kaufen';

  @override
  String get luxuryLevelChipsAll => 'Alle';

  @override
  String get searchRadiusSliderTitle => 'Suchradius';

  @override
  String searchRadiusSliderSubtitle(int km) {
    return 'Ergebnisse im Umkreis von $km km um deinen Standort';
  }

  @override
  String validationPasswordMaxLength(int max) {
    return 'Das Passwort darf höchstens $max Zeichen lang sein';
  }

  @override
  String get validationPasswordRepeatingChars => 'Das Passwort enthält zu viele sich wiederholende Zeichen';

  @override
  String get validationPasswordSequential => 'Das Passwort enthält aufeinanderfolgende Zeichen';

  @override
  String validationPhoneDigits(int digits) {
    return 'Die Telefonnummer muss $digits Ziffern haben';
  }

  @override
  String get validationPhoneUK => 'Ungültige britische Telefonnummer';

  @override
  String validationUrlScheme(String schemes) {
    return 'Die URL muss mit $schemes beginnen';
  }

  @override
  String get validationUrlDomain => 'Ungültiger Domainname';

  @override
  String get validationUrlPublicAddress => 'Die URL muss auf eine öffentliche Adresse verweisen';

  @override
  String validationNameMaxLength(String field, int max) {
    return '$field darf höchstens $max Zeichen lang sein';
  }

  @override
  String validationNameConsecutiveChars(String field) {
    return '$field darf keine aufeinanderfolgenden Bindestriche oder Leerzeichen enthalten';
  }

  @override
  String get validationCreditCardFormat => 'Bitte gib eine gültige Kreditkartennummer ein';

  @override
  String get validationCreditCardInvalid => 'Ungültige Kreditkartennummer';

  @override
  String get validationDatePastNotAllowed => 'Das Datum darf nicht in der Vergangenheit liegen';

  @override
  String get validationPostalCodeZip => 'Bitte gib eine gültige US-Postleitzahl ein (z. B. 12345 oder 12345-6789)';

  @override
  String get validationPostalCodeCanadian => 'Bitte gib eine gültige kanadische Postleitzahl ein (z. B. A1A 1A1)';

  @override
  String get validationPostalCodeGeneric => 'Bitte gib eine gültige Postleitzahl ein';

  @override
  String get validationSSNFormat => 'Bitte gib eine gültige Sozialversicherungsnummer (SSN) ein (z. B. 123-45-6789)';

  @override
  String get validationSSNInvalid => 'Ungültige Sozialversicherungsnummer (SSN)';

  @override
  String get validationEmailTooLong => 'Die E-Mail-Adresse ist zu lang (höchstens 254 Zeichen)';

  @override
  String get validationEmailLocalPartTooLong => 'Der lokale Teil der E-Mail-Adresse ist zu lang';

  @override
  String get categoriesAll => 'Alle';

  @override
  String get categoriesSalon => 'Salons';

  @override
  String get categoriesBarbershop => 'Barbershops';

  @override
  String get categoriesSpa => 'Spas';

  @override
  String get categoriesNailSalon => 'Nagelstudios';

  @override
  String get categoriesLashStudio => 'Wimpernstudios';

  @override
  String get categoriesWaxing => 'Waxing';

  @override
  String get categoriesMassage => 'Massage';

  @override
  String get categoriesMakeup => 'Make-up';

  @override
  String get categoriesSkincare => 'Hautpflege';

  @override
  String get luxuryLevelModerate => 'Gehoben';

  @override
  String get luxuryLevelLuxury => 'Luxus';

  @override
  String get luxuryLevelUltraLuxury => 'Ultra-Luxus';

  @override
  String get flow_continue => 'Weiter';

  @override
  String get flow_close => 'Schließen';

  @override
  String flow_progressSemantics(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String get flow_back => 'Zurück';

  @override
  String flow_listTwo(String first, String second) {
    return '$first und $second';
  }

  @override
  String get flow_countryUk => 'dem Vereinigten Königreich';

  @override
  String get flow_countryUs => 'den USA';

  @override
  String get flow_welcomeTitle => 'Liebe, Dating und du, an einem ruhigen Ort.';

  @override
  String get flow_pathRelationshipTitle => 'Mit meinem Partner';

  @override
  String get flow_pathRelationshipLine => 'Ein privater Raum für euch beide.';

  @override
  String get flow_pathDatingTitle => 'Um jemanden kennenzulernen';

  @override
  String get flow_pathDatingLine => 'Ein paar Vorschläge am Tag. Nur wenn es auf Gegenseitigkeit beruht.';

  @override
  String get flow_pathJustMeTitle => 'Nur für mich';

  @override
  String get flow_pathJustMeLine => 'Ein privates Tagebuch, Quizze und Heilung, ob Single oder nicht.';

  @override
  String flow_welcomeCardSemantics(String title, String line) {
    return '$title. $line';
  }

  @override
  String get flow_welcomeGetStarted => 'Los geht\'s';

  @override
  String get flow_welcomeHaveAccount => 'Ich habe schon ein Konto';

  @override
  String get flow_welcomeHaveInvite => 'Ich habe eine Einladung';

  @override
  String get flow_welcomeReadOpinions => 'Erst Meinungen lesen';

  @override
  String get flow_welcomeFooter => 'Zum Anmelden brauchst du deine Telefonnummer.\nAttune ist für Erwachsene ab 18.';

  @override
  String get flow_readMore => 'Mehr lesen';

  @override
  String get flow_welcomeChangeAnyTime => 'Du kannst das später in den Einstellungen ändern.';

  @override
  String get flow_linkTerms => 'Bedingungen';

  @override
  String get flow_linkPrivacy => 'Datenschutz';

  @override
  String get flow_previewRelationshipTitle => 'Mit deinem Partner';

  @override
  String get flow_previewRelationshipLine1 => 'Chat, Pläne und Erinnerungen, die nur ihr zwei seht.';

  @override
  String get flow_previewRelationshipLine2 => 'Dein Tagebuch bleibt deins. Dein Partner sieht es nie.';

  @override
  String get flow_previewRelationshipLine3 => 'Lade deinen Partner mit einem Link oder einem Code ein.';

  @override
  String get flow_previewDatingTitle => 'Jemanden kennenlernen';

  @override
  String get flow_previewDatingLine1 => 'Bis zu 3 Vorschläge am Tag, ausgewählt nach dem, was ihr beide wollt.';

  @override
  String get flow_previewDatingLine2 => 'Ein Match nur, wenn ihr beide Ja sagt.';

  @override
  String get flow_previewDatingLine3 => 'Ein Live-Video-Selfie prüft dein Alter, bevor du deinen ersten Vorschlag bekommst.';

  @override
  String flow_previewDatingCountries(String countries) {
    return 'Dating ist in $countries verfügbar. Weitere Länder folgen später.';
  }

  @override
  String get flow_previewJustMeTitle => 'Nur für dich';

  @override
  String get flow_previewJustMeLine1 => 'Ein Tagebuch, das nur du lesen kannst.';

  @override
  String get flow_previewJustMeLine2 => 'Kurze Quizze darüber, wie du dich verbindest.';

  @override
  String get flow_previewJustMeLine3 => 'Heilung, nach einer Trennung oder einem Verlust.';

  @override
  String get flow_previewJustMeLine4 => 'Single, in einer Beziehung oder irgendwo dazwischen.';

  @override
  String get flow_guestAgeTitle => 'In welchem Jahr bist du geboren?';

  @override
  String get flow_guestAgeHint => 'Wir fragen alle. Es bleibt auf diesem Telefon.';

  @override
  String get flow_guestAgeLabel => 'Jahr';

  @override
  String get flow_guestAgeSemantics => 'Geburtsjahr, 4 Ziffern';

  @override
  String get flow_yearFourDigits => 'Gib das Jahr mit 4 Ziffern ein, zum Beispiel 1994.';

  @override
  String get flow_yearFuture => 'Dieses Jahr liegt in der Zukunft.';

  @override
  String get flow_yearCheck => 'Prüfe das Jahr.';

  @override
  String get flow_ageStopTitle => 'Attune ist für Erwachsene';

  @override
  String get flow_ageStopBody => 'Du musst mindestens 18 sein, um Attune zu nutzen. Wir haben nichts von dem gespeichert, was du eingegeben hast.';

  @override
  String get flow_ageStopServerLead => 'Wir konnten dein Konto nicht erstellen.';

  @override
  String get flow_ageStopYouthLink => 'Hilfe für junge Menschen';

  @override
  String get flow_ageStopYouthLine => 'Finde jemanden zum Reden.';

  @override
  String get flow_inviteTitle => 'Du wurdest zu Attune eingeladen';

  @override
  String get flow_inviteBody => 'Jemand hat dich in einen privaten Raum auf Attune eingeladen. Erstelle dein Konto, um zu sehen, wer es ist, und um beizutreten.';

  @override
  String get flow_inviteCreate => 'Konto erstellen';

  @override
  String get flow_inviteCodeTitle => 'Gib deinen Einladungscode ein';

  @override
  String get flow_inviteCodeLabel => 'Einladungscode';

  @override
  String get flow_inviteCodeError => 'Codes bestehen aus 6 Buchstaben und Zahlen. Prüfe ihn bei der Person, die ihn dir geschickt hat.';

  @override
  String get flow_tryAgain => 'Nochmal versuchen';

  @override
  String get flow_nameTitle => 'Wie möchtest du genannt werden?';

  @override
  String get flow_nameHint => 'So sieht dich dein Partner oder jemand, den du hier kennenlernst.';

  @override
  String get flow_nameTitleRelationship => 'Schön, dass du Attune mit deinem Partner nutzt.';

  @override
  String get flow_nameTitleDating => 'Machen wir dich bereit, jemanden kennenzulernen.';

  @override
  String get flow_nameTitleJustMe => 'Eine Reise nur für dich.';

  @override
  String get flow_nameHintRelationship => 'Wie möchtest du genannt werden?\nSo sieht dich dein Partner.';

  @override
  String get flow_nameHintDating => 'Wie möchtest du genannt werden?\nSo sehen dich die Menschen, die du hier kennenlernst.';

  @override
  String get flow_nameHintJustMe => 'Wie möchtest du genannt werden?\nVorerst ist es nur für dich. Wenn du jemanden kennenlernst oder später deinen Partner hinzufügst, sehen sie dich so.';

  @override
  String get flow_nameLabel => 'Dein Name';

  @override
  String get flow_nameNeedsLetter => 'Gib einen Namen mit mindestens einem Buchstaben ein.';

  @override
  String get flow_nameTooLong => 'Nutze höchstens 40 Zeichen.';

  @override
  String get flow_dobTitle => 'Wann hast du Geburtstag?';

  @override
  String flow_dobTitleAge(String name, String age) {
    return '$name, $age';
  }

  @override
  String flow_dobTitleNamed(String name) {
    return '$name, wann hast du Geburtstag?';
  }

  @override
  String get flow_dobHint => 'Wir zeigen immer nur dein Alter, nie deinen Geburtstag.';

  @override
  String get flow_dobHintRelationship => 'So wird eure gemeinsame Zeit persönlicher. Attune ist für Erwachsene ab 18.';

  @override
  String get flow_dobHintDating => 'Wir nutzen dein Alter, um dir Menschen im gewünschten Altersbereich vorzuschlagen, und zeigen immer nur dein Alter. Attune ist für Erwachsene ab 18, und ein falsches Datum verstößt gegen unsere Bedingungen.';

  @override
  String get flow_dobHintJustMe => 'Attune ist für Erwachsene ab 18. Mit deinem Geburtsdatum bestätigst du, dass du 18 oder älter bist, und ein falsches Datum verstößt gegen unsere Bedingungen. Wir zeigen immer nur dein Alter.';

  @override
  String flow_dobExample(String example) {
    return 'Zum Beispiel $example';
  }

  @override
  String get flow_dobDayHint => 'TT';

  @override
  String get flow_dobMonthHint => 'MM';

  @override
  String get flow_dobYearHint => 'JJJJ';

  @override
  String get flow_dobDay => 'Tag';

  @override
  String get flow_dobMonth => 'Monat';

  @override
  String get flow_dobYear => 'Jahr';

  @override
  String get flow_dobDaySemantics => 'Geburtstag';

  @override
  String get flow_dobMonthSemantics => 'Geburtsmonat';

  @override
  String get flow_dobYearSemantics => 'Geburtsjahr';

  @override
  String get flow_dobDayRange => 'Der Tag muss zwischen 1 und 31 liegen.';

  @override
  String get flow_dobMonthRange => 'Der Monat muss zwischen 1 und 12 liegen.';

  @override
  String get flow_dobYearDigits => 'Das Jahr muss 4 Ziffern haben.';

  @override
  String get flow_dobNoSuchDate => 'Dieses Datum gibt es nicht. Prüfe Tag und Monat.';

  @override
  String get flow_dobFuture => 'Dieses Datum liegt in der Zukunft.';

  @override
  String get flow_dobCheckYear => 'Prüfe das Jahr.';

  @override
  String flow_dobAgeShort(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age J.',
      one: '1 J.',
    );
    return '$_temp0';
  }

  @override
  String flow_dobAge(int age) {
    return 'damit bist du $age.';
  }

  @override
  String get flow_dobPickerLabel => 'Geburtsdatum';

  @override
  String get flow_dobPickerEmpty => 'Datum wählen';

  @override
  String get flow_dobTypeInstead => 'Stattdessen eintippen';

  @override
  String get flow_dobUseWheel => 'Mit dem Rad wählen';

  @override
  String get flow_notifyTitle => 'Bleib nah an dem, was zählt.';

  @override
  String get flow_notifyTitleRelationship => 'Erfahre, wenn sich dein Partner meldet.';

  @override
  String get flow_notifyTitleDating => 'Verpasse niemanden Neues.';

  @override
  String get flow_notifyTitleJustMe => 'Ein sanfter Hinweis, nur wenn du einen willst.';

  @override
  String get flow_notifyHint => 'Schalte Benachrichtigungen ein, damit Attune dir Bescheid geben kann. Du kannst das jederzeit in den Einstellungen ändern.';

  @override
  String get flow_notifyPartnerMessages => 'Nachrichten von deinem Partner';

  @override
  String get flow_notifyPartnerMessagesLine => 'Damit du antworten kannst, solange es zählt.';

  @override
  String get flow_notifyPlans => 'Pläne und Erinnerungen';

  @override
  String get flow_notifyPlansLine => 'Dates, Pläne und die Tage, die du nicht vergessen willst.';

  @override
  String get flow_notifyMoments => 'Check-ins und Momente';

  @override
  String get flow_notifyMomentsLine => 'Wenn dein Partner etwas mit dir teilt.';

  @override
  String get flow_notifyIntroductions => 'Neue Vorschläge';

  @override
  String get flow_notifyIntroductionsLine => 'Ein paar am Tag, wenn dir jemand vorgeschlagen wird.';

  @override
  String get flow_notifyMutual => 'Wenn es auf Gegenseitigkeit beruht';

  @override
  String get flow_notifyMutualLine => 'In dem Moment, in dem ihr beide Ja sagt.';

  @override
  String get flow_notifyMessages => 'Nachrichten';

  @override
  String get flow_notifyMessagesLine => 'Wenn jemand schreibt, mit dem du ein Match hast.';

  @override
  String get flow_notifyReminders => 'Erinnerungen, die du einstellst';

  @override
  String get flow_notifyRemindersLine => 'Nur wenn du eine möchtest, zum Beispiel eine Tagebuch-Erinnerung.';

  @override
  String get flow_notifyCheckIns => 'Sanfte Check-ins';

  @override
  String get flow_notifyCheckInsLine => 'Ein ruhiger Moment, um zu sehen, wie es dir geht.';

  @override
  String get flow_notifyNotices => 'Wichtige Hinweise';

  @override
  String get flow_notifyNoticesLine => 'Zu deinem Konto und deiner Sicherheit.';

  @override
  String get youreIn_title => 'Willkommen bei Attune.';

  @override
  String youreIn_titleNamed(String name) {
    return 'Willkommen, $name.';
  }

  @override
  String get youreIn_hintRelationship => 'Wir heißen dich offiziell bei Attune willkommen. Wir haben alles, was du brauchst, um dich mit deinem Partner zu verbinden und eure Bindung zu stärken. Das erwartet euch beide.';

  @override
  String get youreIn_hintDating => 'Wir heißen dich offiziell bei Attune willkommen. Wir haben alles, was du brauchst, um jemanden mit Sorgfalt und in deinem eigenen Tempo kennenzulernen. Das erwartet dich.';

  @override
  String get youreIn_hintJustMe => 'Wir heißen dich offiziell bei Attune willkommen. Wir haben alles, was du brauchst, um dich selbst zu verstehen und zu wachsen, ob Single oder nicht. Das erwartet dich.';

  @override
  String get youreIn_partnerChat => 'Euer privater Chat';

  @override
  String get youreIn_partnerChatLine => 'Ein Raum nur für euch beide.';

  @override
  String get youreIn_partnerTogether => 'Zusammen';

  @override
  String get youreIn_partnerTogetherLine => 'Pläne, Dates und die Tage, die zählen.';

  @override
  String get youreIn_partnerCheckIns => 'Check-ins und Spiele';

  @override
  String get youreIn_partnerCheckInsLine => 'Kleine Wege, einander nah zu bleiben.';

  @override
  String get youreIn_datingIntros => 'Ein paar Vorschläge am Tag';

  @override
  String get youreIn_datingIntrosLine => 'Mit Sorgfalt ausgewählt, nie ein endloser Feed.';

  @override
  String get youreIn_datingMutual => 'Nur auf Gegenseitigkeit';

  @override
  String get youreIn_datingMutualLine => 'Ihr chattet nur, wenn ihr beide Ja sagt.';

  @override
  String get youreIn_datingSafety => 'Sicherheit von Anfang an';

  @override
  String get youreIn_datingSafetyLine => 'Verifizierung, Pause und Schnellausstieg, wann immer du sie brauchst.';

  @override
  String get youreIn_meJournal => 'Ein privates Tagebuch';

  @override
  String get youreIn_meJournalLine => 'Nur du kannst es lesen.';

  @override
  String get youreIn_meQuizzes => 'Quizze';

  @override
  String get youreIn_meQuizzesLine => 'Finde heraus, wie du liebst und dich verbindest.';

  @override
  String get youreIn_meHealing => 'Heilung';

  @override
  String get youreIn_meHealingLine => 'Sanfte Unterstützung, in deinem eigenen Tempo.';

  @override
  String get youreIn_begin => 'Los geht\'s';

  @override
  String get youreIn_invite => 'Partner einladen';

  @override
  String get youreIn_skip => 'Vorerst überspringen';

  @override
  String get youreIn_openGuide => 'Öffnet die Anleitung';

  @override
  String get flow_phoneTitle => 'Wie lautet deine Telefonnummer?';

  @override
  String get flow_phoneHint => 'Wir schicken dir einen Code per SMS zum Anmelden. Wir zeigen deine Nummer niemandem.';

  @override
  String get flow_phoneLabel => 'Telefonnummer';

  @override
  String get flow_phoneCountryLabel => 'Land';

  @override
  String flow_phoneCountrySemantics(String country, String code) {
    return 'Land, $country, $code';
  }

  @override
  String get flow_phoneChooseCountry => 'Wähle dein Land';

  @override
  String get flow_phoneSend => 'Code per SMS senden';

  @override
  String get flow_phoneTooShort => 'Prüfe die Nummer. Sie wirkt zu kurz.';

  @override
  String get flow_phoneTooLong => 'Prüfe die Nummer. Sie wirkt zu lang.';

  @override
  String flow_phoneWrongCountry(String country) {
    return 'Das sieht nicht nach einer Nummer aus $country aus. Prüfe das Land.';
  }

  @override
  String get flow_sending => 'Dein Code wird gesendet …';

  @override
  String get flow_sendFailed => 'Wir konnten keinen Code senden. Versuche es noch einmal oder nutze WhatsApp.';

  @override
  String get flow_sendFailedSms => 'Wir konnten keinen Code senden. Versuche es noch einmal.';

  @override
  String flow_tooManyCodes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Zu viele Codes. Versuche es in $minutes Minuten noch einmal.',
      one: 'Zu viele Codes. Versuche es in 1 Minute noch einmal.',
    );
    return '$_temp0';
  }

  @override
  String get flow_tooManyTries => 'Zu viele Versuche. Versuche es in ein paar Minuten noch einmal.';

  @override
  String get flow_accountChecking => 'Dein Konto wird geprüft …';

  @override
  String get flow_accountCheckFailedTitle => 'Wir konnten dein Konto nicht prüfen';

  @override
  String get flow_accountCheckFailedBody => 'Überprüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get flow_phoneUnavailable => 'Die Anmeldung per Telefon ist gerade nicht verfügbar. Bitte versuche es später noch einmal.';

  @override
  String get flow_codeTitle => 'Gib den Code ein';

  @override
  String flow_codeSubtitle(String number) {
    return 'Wir haben einen 6-stelligen Code an $number gesendet.';
  }

  @override
  String get flow_codeChangeNumber => 'Falsche Nummer? Ändern';

  @override
  String flow_codeResendIn(String time) {
    return 'Neuen Code senden in $time';
  }

  @override
  String get flow_codeResend => 'Neuen Code senden';

  @override
  String get flow_codeNewest => 'Nutze den neuesten Code.';

  @override
  String get flow_codeSemantics => 'Bestätigungscode, 6 Ziffern';

  @override
  String get flow_codeWrong => 'Dieser Code hat nicht funktioniert. Prüfe ihn und versuche es noch einmal.';

  @override
  String get flow_codeExpired => 'Dieser Code ist abgelaufen. Sende einen neuen.';

  @override
  String get flow_codeAccepted => 'Code akzeptiert';

  @override
  String get flow_codeCheckFailed => 'Wir konnten den Code gerade nicht prüfen. Versuche es noch einmal.';

  @override
  String get flow_consentTitle => 'Bevor du loslegst';

  @override
  String get flow_consentUpdatedTitle => 'Wir haben unsere Bedingungen aktualisiert';

  @override
  String get flow_consentAdults => 'Attune ist für Erwachsene. Alle hier sind 18 oder älter.';

  @override
  String get flow_consentAi => 'Einige Funktionen von Attune nutzen KI, um dir private Vorschläge zu machen. In einem gemeinsamen Raum kann sie euren Chat lesen, und nur nachdem ihr beide zugestimmt habt. Was sie einem von euch vorschlägt, wird dem anderen nie gezeigt.';

  @override
  String get flow_consentData => 'Du kannst jederzeit alles herunterladen, was du hinzugefügt hast, und dein Konto löschen.';

  @override
  String get flow_consentTermsLink => 'Nutzungsbedingungen';

  @override
  String get flow_consentPrivacyLink => 'Datenschutzerklärung';

  @override
  String get flow_consentAiLink => 'Mehr über KI in Attune';

  @override
  String get flow_consentReadFirst => 'Aus Transparenzgründen lohnt es sich, diese zu lesen, bevor du fortfährst.';

  @override
  String get flow_consentGuidesLink => 'Benutzerhandbücher';

  @override
  String get flow_consentAgree => 'Zustimmen und weiter';

  @override
  String get flow_consentNotNow => 'Nicht jetzt';

  @override
  String get flow_signupPhoneRequired => 'Die Anmeldung per Telefon ist gerade nicht verfügbar.';

  @override
  String get flow_saveFailed => 'Das konnten wir nicht speichern. Versuche es noch einmal.';

  @override
  String get flow_noAccountTitle => 'Wir haben für diese Nummer kein Attune-Konto gefunden';

  @override
  String get flow_noAccountBody => 'Du kannst jetzt eines erstellen.';

  @override
  String get flow_noAccountCreate => 'Konto erstellen';

  @override
  String get flow_noAccountOtherNumber => 'Andere Nummer verwenden';

  @override
  String flow_welcomeBack(String name) {
    return 'Willkommen zurück, $name.';
  }

  @override
  String get flow_welcomeBackNoName => 'Willkommen zurück.';

  @override
  String get flow_joinTitle => 'Attune beitreten';

  @override
  String get flow_joinBody => 'Ein privater Raum für Paare, ein paar Vorschläge am Tag für Singles und ein Tagebuch nur für dich.';

  @override
  String get flow_phoneWhatsApp => 'Stattdessen per WhatsApp senden';

  @override
  String get flow_phoneReadOpinions => 'Als Gast fortfahren';

  @override
  String flow_whatsAppTitle(String number) {
    return 'Ist WhatsApp auf $number aktiv?';
  }

  @override
  String get flow_whatsAppBody => 'Wir senden den Code an WhatsApp auf dieser Nummer. Wenn WhatsApp auf einer anderen Nummer läuft, schicken wir dir stattdessen eine SMS.';

  @override
  String get flow_whatsAppYes => 'Ja, an WhatsApp senden';

  @override
  String get flow_whatsAppNo => 'Nein, per SMS senden';

  @override
  String get flow_codeTryWhatsApp => 'WhatsApp probieren';

  @override
  String get flow_codeCallMe => 'Code per Anruf erhalten';

  @override
  String flow_codeCalling(String number) {
    return 'Wir rufen jetzt $number an. Der Code wird zweimal vorgelesen.';
  }

  @override
  String get flow_tabMe => 'Ich';

  @override
  String get flow_tabSignIn => 'Anmelden';

  @override
  String get flow_pathTitle => 'Wie möchtest du Attune nutzen?';

  @override
  String get flow_pathJustMeLineFull => 'Ein privates Tagebuch, Quizze und Heilung, ob Single oder nicht.';

  @override
  String flow_pathNotOpen(String country) {
    return 'In $country noch nicht verfügbar';
  }

  @override
  String get flow_pathFooter => 'Du kannst das jederzeit ändern. Dein Tagebuch und deine Quizze gehören dir, egal was du wählst.';

  @override
  String get flow_pathAlreadyInvited => 'Mein Partner hat mich schon eingeladen';

  @override
  String get flow_pathGroupSemantics => 'Wähle eine von drei Optionen';

  @override
  String get flow_pathDatingOffline => 'Dating braucht eine Verbindung. Versuche es noch einmal, wenn du online bist.';

  @override
  String get flow_cancel => 'Abbrechen';

  @override
  String get flow_cancelInviteTitle => 'Deine Einladung zurückziehen?';

  @override
  String get flow_cancelInviteBody => 'Dein Einladungscode funktioniert dann nicht mehr. Dein Partner erfährt es nicht.';

  @override
  String flow_cancelInviteBodyNamed(String name) {
    return 'Dein Einladungscode funktioniert dann nicht mehr. $name erfährt es nicht.';
  }

  @override
  String get flow_cancelInviteConfirm => 'Einladung zurückziehen und wechseln';

  @override
  String get flow_cancelInviteKeep => 'Einladung behalten';

  @override
  String get flow_pauseDatingTitle => 'Wenn du einen Partner einlädst, pausiert Dating';

  @override
  String get flow_pauseDatingBody => 'Deine Vorschläge hören auf und dein Dating-Profil wird ausgeblendet. Niemand erfährt es.';

  @override
  String get flow_switchOffline => 'Du bist offline. Versuche es noch einmal, wenn du verbunden bist.';

  @override
  String get flow_dobAddTitle => 'Geburtsdatum hinzufügen';

  @override
  String get flow_holdTitle => 'Wir müssen dein Konto prüfen';

  @override
  String get flow_holdBody => 'Solange wir das tun, kannst du Attune nicht nutzen. Wenn du glaubst, dass das ein Fehler ist, kontaktiere den Support.';

  @override
  String get flow_holdContact => 'Support kontaktieren';

  @override
  String get flow_deleteMyAccount => 'Mein Konto löschen';

  @override
  String get flow_downloadMyData => 'Meine Daten herunterladen';

  @override
  String get flow_accountNotReady => 'Schließe zuerst die Einrichtung deines Kontos ab.';

  @override
  String get flow_accountNotReadyAction => 'Einrichtung abschließen';

  @override
  String get flow_signOut => 'Abmelden';

  @override
  String get flow_updateTitle => 'Aktualisiere Attune, um fortzufahren';

  @override
  String get flow_updateBody => 'Diese Version von Attune kann die Einrichtung deines Kontos nicht abschließen. Aktualisiere die App in deinem App-Store und öffne sie dann erneut.';

  @override
  String get flow_checkOfflineTitle => 'Wir konnten dein Konto nicht prüfen';

  @override
  String get flow_checkOfflineBody => 'Überprüfe deine Verbindung und versuche es dann noch einmal.';

  @override
  String get flow_invitePartnerTitle => 'Lade deinen Partner ein';

  @override
  String get flow_invitePartnerBody => 'Sende einen Link. Sobald dein Partner beitritt, öffnet sich euer privater Raum.';

  @override
  String get flow_invitePartnerCreate => 'Meine Einladung erstellen';

  @override
  String get flow_invitePartnerLater => 'Später einladen';

  @override
  String get flow_invitePartnerDone => 'Fertig';

  @override
  String get flow_pathOpenSpace => 'Du bist in einem gemeinsamen Raum. Um Attune anders zu nutzen, beende ihn oder pausiere ihn zuerst.';

  @override
  String get flow_inviteCodeRefused => 'Dieser Code hat nicht funktioniert. Er ist vielleicht abgelaufen oder schon verwendet worden. Bitte um einen neuen.';

  @override
  String get flow_inviteCodeAlreadyIn => 'Du bist schon in einem gemeinsamen Raum, deshalb kann diese Einladung nicht verwendet werden.';

  @override
  String get flow_inviteCodeOffline => 'Wir konnten diesen Code nicht prüfen. Versuche es noch einmal, wenn du online bist.';

  @override
  String get flow_ageStopAccountBody => 'Du musst mindestens 18 sein, um Attune zu nutzen. Dein Konto ist angehalten.';

  @override
  String get flow_spaceTitle => 'Dein Raum';

  @override
  String get flow_settingsTooltip => 'Einstellungen';

  @override
  String get flow_spaceJournal => 'Tagebuch';

  @override
  String get flow_spaceJournalLine => 'Notizen, die nur du lesen kannst';

  @override
  String get flow_spaceQuizzes => 'Quizze';

  @override
  String get flow_spaceQuizzesLine => 'Kurz, privat, über dich';

  @override
  String get flow_spaceHealing => 'Heilung';

  @override
  String get flow_spaceHealingLine => 'Nach einer Trennung oder einem Verlust';

  @override
  String get flow_firstStartHere => 'Persönliches Tagebuch';

  @override
  String get flow_firstWriteNote => 'Schreib deine erste Notiz';

  @override
  String get flow_firstWriteNoteLine => 'Ein privater Ort, an dem du deinen Tag und deine Gedanken in Worte fasst.';

  @override
  String get flow_firstQuiz => 'Wirf in 3 Minuten einen Blick darauf, wie du dich verbindest';

  @override
  String get flow_firstQuizLine => 'Ein kurzes, privates Quiz darüber, wie du liebst und dich auf andere stützt.';

  @override
  String get flow_firstSaved => 'Gespeichert, nur für dich.';

  @override
  String get flow_moreWays => 'Weitere Möglichkeiten, Attune zu nutzen';

  @override
  String get flow_moreInvite => 'Partner einladen';

  @override
  String get flow_justMeSheetTitle => 'Attune nur für dich nutzen?';

  @override
  String get flow_justMeSheetBody => 'Dating wird pausiert und ausgeblendet. Niemand erfährt es. Dein Dating-Profil kannst du in den Dating-Einstellungen löschen.';

  @override
  String get flow_justMeSheetSwitch => 'Wechseln';

  @override
  String get flow_waitWriteNote => 'Eine erste Notiz schreiben';

  @override
  String get flow_waitQuiz => 'Ein Quiz über dich, für dich';

  @override
  String get flow_waitReceipts => 'Wenn dein Partner beitritt, sind Lesebestätigungen zunächst aus. Ihr könnt sie später beide einschalten.';

  @override
  String get flow_inviteMenu => 'Einladungsoptionen';

  @override
  String get flow_cancelThisInvite => 'Diese Einladung zurückziehen';

  @override
  String get flow_cancelThisInviteTitle => 'Diese Einladung zurückziehen?';

  @override
  String get flow_cancelThisInviteConfirm => 'Einladung zurückziehen';

  @override
  String flow_waitReceiptsNamed(String partnerFirstName) {
    return 'Wenn dein Partner beitritt, sind Lesebestätigungen zunächst aus. Du und $partnerFirstName könnt sie später beide einschalten.';
  }

  @override
  String get flow_slotDatingTitle => 'Dating';

  @override
  String get flow_slotReadyToDate => 'Bereit, jemanden\nkennenzulernen?';

  @override
  String get flow_slotDatingHow => 'Attune stellt dir bis zu 3 Menschen am Tag vor, zu einer Uhrzeit, die du wählst, und sagt dir, warum ihr euch vorgestellt wurdet. Es gibt kein Wischen und kein Stöbern, und ihr könnt erst schreiben, wenn ihr beide Ja sagt.';

  @override
  String get flow_slotDatingBody => 'Bis zu 3 Vorschläge am Tag. Ein Match nur, wenn ihr beide Ja sagt.';

  @override
  String get flow_slotSetUp => 'Dating einrichten';

  @override
  String get flow_slotNotReady => 'Noch nicht bereit? Nutze Attune nur für dich';

  @override
  String flow_slotNotOpenTitle(String country) {
    return 'Dating ist in $country noch nicht verfügbar';
  }

  @override
  String flow_slotNotOpenBody(String countries) {
    return 'Dating ist in $countries verfügbar. Wir nehmen nach und nach weitere Länder dazu.';
  }

  @override
  String flow_slotChangeCountry(String country) {
    return 'Nicht in $country? Ändern';
  }

  @override
  String get flow_slotChooseCountry => 'Wähle dein Land';

  @override
  String get flow_slotClosedTitle => 'Dating ist noch nicht verfügbar';

  @override
  String get flow_slotClosedBody => 'Es wird Land für Land geöffnet. Dein Tagebuch, deine Quizze und Heilung sind in der Zwischenzeit da.';

  @override
  String flow_slotGentleWait(String date) {
    return 'Dating öffnet sich für dich am $date.';
  }

  @override
  String get flow_slotGentleWaitWhy => 'Diese Pause gibt es, weil deine Beziehung hier beendet wurde. Es ist kein Urteil über dich.';

  @override
  String get flow_slotHealing => 'Heilung ist da, wenn du sie möchtest';

  @override
  String get flow_slotLocked => 'Dating ist gesperrt';

  @override
  String get flow_slotLockedLine => 'Gib deine Sicherheits-PIN ein, um es anzuzeigen';

  @override
  String get flow_lockTitle => 'Dating-Sperre';

  @override
  String get flow_lockSubtitle => 'Vor dem Anzeigen von Dating nach deiner Sicherheits-PIN fragen.';

  @override
  String get flow_slotGentleWaitNoDate => 'Dating öffnet sich für dich nach einer Pause.';

  @override
  String get flow_pushTurnOn => 'Einschalten';

  @override
  String get flow_pushAskR2 => 'Erhalte einen Hinweis, wenn dein Partner beitritt';

  @override
  String flow_pushAskR2Named(String name) {
    return 'Erhalte einen Hinweis, wenn $name beitritt';
  }

  @override
  String get flow_reminderTitle => 'Erinnere mich ans Schreiben';

  @override
  String get flow_reminderOff => 'Aus';

  @override
  String flow_reminderWhen(String days, String time) {
    return '$days um $time';
  }

  @override
  String get flow_weekdaysMon => 'Montags';

  @override
  String get flow_weekdaysTue => 'Dienstags';

  @override
  String get flow_weekdaysWed => 'Mittwochs';

  @override
  String get flow_weekdaysThu => 'Donnerstags';

  @override
  String get flow_weekdaysFri => 'Freitags';

  @override
  String get flow_weekdaysSat => 'Samstags';

  @override
  String get flow_weekdaysSun => 'Sonntags';

  @override
  String get flow_weekdayMon => 'Mo';

  @override
  String get flow_weekdayTue => 'Di';

  @override
  String get flow_weekdayWed => 'Mi';

  @override
  String get flow_weekdayThu => 'Do';

  @override
  String get flow_weekdayFri => 'Fr';

  @override
  String get flow_weekdaySat => 'Sa';

  @override
  String get flow_weekdaySun => 'So';

  @override
  String get flow_reminderSheetTitle => 'Wann sollen wir dich erinnern?';

  @override
  String get flow_reminderSwitch => 'Erinnere mich';

  @override
  String get flow_reminderDays => 'Tage';

  @override
  String get flow_reminderEveryDay => 'Jeden Tag';

  @override
  String get flow_reminderWeekdaysAll => 'Werktage';

  @override
  String get flow_reminderWeekends => 'Wochenenden';

  @override
  String get flow_reminderPickDay => 'Wähle mindestens einen Tag.';

  @override
  String flow_reminderTimeHint(String start, String end) {
    return '$start - $end';
  }

  @override
  String get flow_reminderDay => 'Tag';

  @override
  String get flow_reminderTime => 'Uhrzeit';

  @override
  String get flow_reminderChangeTime => 'Uhrzeit ändern';

  @override
  String get flow_reminderTurnOn => 'Einschalten';

  @override
  String get flow_reminderTurnOff => 'Ausschalten';

  @override
  String get flow_reminderNeedsPush => 'Erinnerungen brauchen Benachrichtigungen.';

  @override
  String get flow_reminderTurnOnPush => 'Benachrichtigungen einschalten';

  @override
  String get flow_reminderReadFailed => 'Wir konnten deine Erinnerung nicht laden. Versuche es noch einmal.';

  @override
  String flow_reminderQuietHours(String start, String end) {
    return 'Erinnerungen können von $start bis $end eingestellt werden.';
  }

  @override
  String get flow_howTitle => 'Wie du Attune nutzt';

  @override
  String get flow_howSubtitle => 'In einer Beziehung, beim Dating oder nur für dich';

  @override
  String get flow_howFooter => 'Dein Tagebuch, deine Quizze und Heilung bleiben deine, egal was du wählst. Niemand erfährt es, wenn du das änderst.';

  @override
  String flow_sharedOpenTitle(String name) {
    return 'Du bist in einem gemeinsamen Raum mit $name';
  }

  @override
  String get flow_yourPartner => 'deinem Partner';

  @override
  String get flow_sharedOpenBody => 'Um Attune anders zu nutzen, beende ihn zuerst. Beim Pausieren bleibt er bis zu 30 Tage lang erhalten, nur zum Lesen.';

  @override
  String get flow_sharedPause => 'Unseren gemeinsamen Raum pausieren';

  @override
  String get flow_sharedEnd => 'Beziehung beenden';

  @override
  String get flow_notNow => 'Nicht jetzt';

  @override
  String get flow_joinAlreadyIn => 'Du bist auf Attune schon in einer Beziehung. Beende sie zuerst, um einer neuen beizutreten.';

  @override
  String get flow_joinNotPossible => 'Wir konnten diese Konten nicht verbinden. Wenn du glaubst, dass das falsch ist, kontaktiere den Support.';

  @override
  String get flow_joinOwn => 'Das ist deine eigene Einladung. Schick sie stattdessen an deinen Partner.';

  @override
  String get flow_joinInvalid => 'Wir haben diese Einladung nicht gefunden. Prüfe den Code bei der Person, die ihn dir geschickt hat.';

  @override
  String get flow_joinTryLater => 'Du hast viele Codes geprüft. Versuche es in einer Weile noch einmal.';

  @override
  String get flow_inviteErrorSignUp => 'Schließe zuerst die Einrichtung deines Kontos ab und versuche es dann noch einmal.';

  @override
  String get flow_inviteErrorCap => 'Du hast schon 3 offene Einladungen. Ziehe eine zurück, bevor du eine weitere sendest.';

  @override
  String get flow_inviteErrorAgeRequired => 'Füge zuerst dein Geburtsdatum hinzu und sende dann deine Einladung.';

  @override
  String get flow_inviteErrorTryAgain => 'Wir konnten deine Einladung nicht erstellen. Versuche es noch einmal.';

  @override
  String flow_inviteMsgSimpleOpen(String name) {
    return 'Hallo $name, ich würde gern mit dir Attune ausprobieren. Es ist ein privater Raum nur für uns beide.';
  }

  @override
  String get flow_inviteMsgSimpleOpenNoName => 'Hallo, ich würde gern mit dir Attune ausprobieren. Es ist ein privater Raum nur für uns beide.';

  @override
  String flow_inviteMsgSimpleGet(String link) {
    return 'Hol dir die App: $link';
  }

  @override
  String flow_inviteMsgCasualOpen(String name) {
    return 'Hey $name! Ich habe eine App für Paare gefunden und dabei an uns gedacht. Privat, nur du und ich.';
  }

  @override
  String get flow_inviteMsgCasualOpenNoName => 'Hey! Ich habe eine App für Paare gefunden und dabei an uns gedacht. Privat, nur du und ich.';

  @override
  String flow_inviteMsgCasualGet(String link) {
    return 'Hier bekommst du sie: $link';
  }

  @override
  String flow_inviteMsgPidginOpen(String name) {
    return '$name, lass uns Attune ausprobieren. Das ist ein privater Raum nur für dich und mich.';
  }

  @override
  String get flow_inviteMsgPidginOpenNoName => 'Lass uns Attune ausprobieren. Das ist ein privater Raum nur für dich und mich.';

  @override
  String flow_inviteMsgPidginGet(String link) {
    return 'Lad sie dir runter: $link';
  }

  @override
  String get flow_inviteMsgTapAgain => 'Schon installiert? Tippe noch einmal auf den Link, um mir beizutreten.';

  @override
  String flow_inviteMsgYourCode(String code) {
    return 'Dein Code: $code';
  }

  @override
  String get flow_inviteMsgFoundMyself => 'Ich habe das selbst gefunden. Ich dachte nur, es wäre schön.';

  @override
  String get flow_inviteCodeServerError => 'Bei uns ist etwas schiefgelaufen. Versuche es noch einmal.';

  @override
  String flow_invitePartnerBodyNamed(String name) {
    return 'Sende einen Link. Sobald $name beitritt, öffnet sich euer privater Raum.';
  }

  @override
  String get flow_r1NameLabel => 'Vorname (optional)';

  @override
  String get flow_r1NameHelper => 'Wird nur in deiner Nachricht und auf diesem Telefon verwendet.';

  @override
  String get flow_r1ToneTitle => 'Wie soll es klingen?';

  @override
  String get flow_r1ToneGroup => 'Wähle einen Nachrichtenstil';

  @override
  String get flow_r1ToneSimple => 'Schlicht';

  @override
  String get flow_r1ToneCasual => 'Locker';

  @override
  String get flow_r1TonePidgin => 'Pidgin';

  @override
  String get flow_r1FoundMyselfToggle => 'Hinzufügen: „Ich habe das selbst gefunden. Ich dachte nur, es wäre schön.“';

  @override
  String get flow_r1PreviewTitle => 'Das sieht dein Partner';

  @override
  String flow_r1PreviewTitleNamed(String name) {
    return 'Das sieht $name';
  }

  @override
  String get flow_r1Making => 'Deine Einladung wird erstellt';

  @override
  String get flow_r1CodePending => '(dein Code)';

  @override
  String get flow_r1SendWhatsApp => 'Per WhatsApp senden';

  @override
  String get flow_r1ShareOther => 'Anders teilen';

  @override
  String get flow_r1ShowQr => 'QR-Code zeigen';

  @override
  String get flow_r1CopyCode => 'Code kopieren';

  @override
  String get flow_r1CodeCopied => 'Code kopiert.';

  @override
  String get flow_r1QrTitle => 'Dein Einladungscode';

  @override
  String get flow_r1QrSemantics => 'Ein QR-Code für deinen Einladungslink';

  @override
  String flow_inviteCodeSemantics(String code) {
    return 'Einladungscode $code';
  }

  @override
  String flow_ri3Title(String name) {
    return '$name beitreten?';
  }

  @override
  String get flow_ri3TitleUnnamed => 'Deinem Partner beitreten?';

  @override
  String flow_ri3Body(String name) {
    return '$name hat dich in einen privaten Raum auf Attune eingeladen.';
  }

  @override
  String get flow_ri3BodyUnnamed => 'Dein Partner hat dich in einen privaten Raum auf Attune eingeladen.';

  @override
  String flow_ri3Button(String name) {
    return '$name beitreten';
  }

  @override
  String get flow_ri3ButtonUnnamed => 'Beitreten';

  @override
  String get flow_joinOtherWay => 'Nicht das, was du erwartet hast? Wähle eine andere Art, Attune zu nutzen';

  @override
  String get flow_joinEnterAgain => 'Code noch einmal eingeben';

  @override
  String get flow_joinExpiredTitle => 'Diese Einladung ist abgelaufen.';

  @override
  String flow_joinExpired(String name) {
    return 'Bitte $name, dir eine neue zu schicken.';
  }

  @override
  String get flow_joinExpiredUnnamed => 'Bitte die Person, die sie geschickt hat, dir eine neue zu schicken.';

  @override
  String flow_joinAskWhatsApp(String name) {
    return '$name auf WhatsApp fragen';
  }

  @override
  String get flow_joinAskWhatsAppUnnamed => 'Auf WhatsApp fragen';

  @override
  String flow_joinExpiredMessage(String name) {
    return 'Hallo $name, meine Attune-Einladung ist abgelaufen. Könntest du mir eine neue schicken?';
  }

  @override
  String get flow_joinExpiredMessageUnnamed => 'Hallo, meine Attune-Einladung ist abgelaufen. Könntest du mir eine neue schicken?';

  @override
  String get flow_joinChecking => 'Deine Einladung wird geprüft';

  @override
  String flow_linkedTitle(String couple) {
    return 'Willkommen, $couple';
  }

  @override
  String flow_linkedBody(String name) {
    return 'Dein privater Raum mit $name ist geöffnet.';
  }

  @override
  String get flow_linkedBodyUnnamed => 'Dein privater Raum mit deinem Partner ist geöffnet.';

  @override
  String flow_pushAskR4(String name) {
    return 'Benachrichtigt werden, wenn $name dir schreibt';
  }

  @override
  String get flow_pushAskR4Unnamed => 'Benachrichtigt werden, wenn dein Partner dir schreibt';

  @override
  String get flow_inviteErrorNotPossible => 'Wir konnten deine Einladung nicht erstellen. Wenn du glaubst, dass das falsch ist, kontaktiere den Support.';

  @override
  String get flow_guideWaitLine => 'Wenn es etwas länger dauert, schlagen wir dir einen privaten Raum zum Nachdenken vor.';

  @override
  String get flow_guideReflectTitle => 'Ein privater Raum, während du wartest';

  @override
  String get flow_guideReflectBody => 'Deine Gedanken bleiben privat und gehören nur dir.';

  @override
  String get flow_guideOpenJournal => 'Tagebuch öffnen';

  @override
  String get flow_guideWeekTitle => 'Es ist eine Woche her';

  @override
  String flow_guideWeekBody(String name) {
    return 'Deine Einladung an $name ist eine Woche lang gelaufen. Was möchtest du tun?';
  }

  @override
  String get flow_guideWeekBodyUnnamed => 'Deine Einladung an deinen Partner ist eine Woche lang gelaufen. Was möchtest du tun?';

  @override
  String get flow_guideKeepWaiting => 'Weiter warten';

  @override
  String get flow_guideSendNew => 'Neue Einladung senden';

  @override
  String get flow_guideSendNewHelper => 'Sende sie an dieselbe oder an eine andere Nummer.';

  @override
  String get flow_guideOnMyOwn => 'Attune vorerst allein nutzen';

  @override
  String flow_day30(String name) {
    return 'Möchtest du $name eine neue Einladung senden?';
  }

  @override
  String get flow_day30Unnamed => 'Möchtest du deinem Partner eine neue Einladung senden?';

  @override
  String get flow_day30Dismiss => 'Ausblenden';

  @override
  String get flow_r3SendAgain => 'Nochmal senden';

  @override
  String flow_invitePartnerNamed(String name) {
    return '$name einladen';
  }

  @override
  String get aboutUs_title => 'Über uns';

  @override
  String aboutUs_step(int step, int total) {
    return '$step von $total';
  }

  @override
  String aboutUs_stepSemantics(int step, int total) {
    return 'Frage $step von $total';
  }

  @override
  String get aboutUs_skip => 'Überspringen';

  @override
  String get aboutUs_done => 'Fertig';

  @override
  String get aboutUs_save => 'Speichern';

  @override
  String get aboutUs_saving => 'Wird gespeichert …';

  @override
  String get aboutUs_saved => 'Gespeichert';

  @override
  String get aboutUs_moreAboutBody => 'Ihr könnt das beide ändern. Es wird nie benutzt, um euch zu bewerten oder einzuordnen.';

  @override
  String aboutUs_moreAboutDraft(String name) {
    return 'Bevor $name beitritt, sind deine Antworten ein Entwurf, den nur du siehst. Sobald $name beitritt, werden deine Antworten zu eurem gemeinsamen Über uns.';
  }

  @override
  String get aboutUs_moreAboutDraftUnnamed => 'Bevor dein Partner beitritt, sind deine Antworten ein Entwurf, den nur du siehst. Sobald dein Partner beitritt, werden deine Antworten zu eurem gemeinsamen Über uns.';

  @override
  String get aboutUs_stageQuestion => 'Was beschreibt euch beide gerade am besten?';

  @override
  String get aboutUs_stageDating => 'Wir daten';

  @override
  String get aboutUs_stageEngaged => 'Verlobt';

  @override
  String get aboutUs_stageMarried => 'Verheiratet';

  @override
  String get aboutUs_stageOther => 'Etwas anderes';

  @override
  String get aboutUs_stageEngagedHelper => 'Ihr plant zu heiraten, auch nach dem traditionellen Antrittsbesuch („Knocking“) und vor der Hochzeit.';

  @override
  String get aboutUs_stageMarriedHelper => 'Jede Art von Ehe: traditionell, religiös oder standesamtlich.';

  @override
  String get aboutUs_stageWordsLabel => 'In deinen eigenen Worten';

  @override
  String get aboutUs_sinceQuestion => 'Seit wann seid ihr zusammen?';

  @override
  String get aboutUs_sinceWhy => 'Damit wir an euren Jahrestag denken können. Wenn du das genaue Datum nicht kennst, wähle eines, das nah an etwas Besonderem aus dieser Zeit liegt.';

  @override
  String get aboutUs_monthLabel => 'Monat';

  @override
  String get aboutUs_yearLabel => 'Jahr';

  @override
  String get aboutUs_dayLabel => 'Tag';

  @override
  String get aboutUs_monthOptional => 'Monat (optional)';

  @override
  String get aboutUs_dayOptional => 'Tag (optional)';

  @override
  String get aboutUs_notSure => 'Nicht sicher';

  @override
  String get aboutUs_sinceChoose => 'Datum wählen';

  @override
  String aboutUs_togetherYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Jahre',
      one: '1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Monate',
      one: '1 Monat',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get aboutUs_togetherToday => 'Ab heute';

  @override
  String aboutUs_anniversaryIn(String span) {
    return 'Euer nächster Jahrestag ist in $span';
  }

  @override
  String get aboutUs_anniversaryIsToday => 'Euer Jahrestag ist heute';

  @override
  String get aboutUs_stageCheerDating => 'Sich kennenzulernen ist ein eigenes Abenteuer.';

  @override
  String get aboutUs_stageCheerEngaged => 'Ein Versprechen ist gegeben. Auf den Weg, der vor euch liegt.';

  @override
  String get aboutUs_stageCheerMarried => 'Zwei Leben, eine Geschichte. Auf jedes Kapitel.';

  @override
  String get aboutUs_stageCheerOther => 'Jede Beziehung ist ihre eigene Geschichte. Eure auch.';

  @override
  String get aboutUs_livingCheerTogether => 'Ein gemeinsames Zuhause und all die Momente des Alltags darin.';

  @override
  String get aboutUs_livingCheerNearby => 'Nah beieinander, mit ein wenig Raum für euch.';

  @override
  String get aboutUs_livingCheerFar => 'Weit voneinander entfernt und trotzdem nah.';

  @override
  String get aboutUs_cheerNew => 'Jede Geschichte beginnt irgendwo. Auf eure.';

  @override
  String get aboutUs_cheerYears => 'Seht, wie weit ihr gemeinsam gekommen seid.';

  @override
  String get aboutUs_cheerFive => 'Jahre, in denen ihr euch immer wieder füreinander entschieden habt.';

  @override
  String get aboutUs_cheerDecade => 'Ein Jahrzehnt und mehr. Das ist es wert, gefeiert zu werden.';

  @override
  String get aboutUs_sinceSuggestions => 'Vorgeschlagene Daten';

  @override
  String get aboutUs_errorFuture => 'Dieses Datum liegt in der Zukunft.';

  @override
  String get aboutUs_errorNoSuchDate => 'Prüfe Tag und Monat.';

  @override
  String get aboutUs_errorNeedsYear => 'Wähle ein Jahr.';

  @override
  String get aboutUs_marryQuestion => 'In welchem Jahr habt ihr geheiratet?';

  @override
  String aboutUs_ceremonyN(int n) {
    return 'Feier $n';
  }

  @override
  String get aboutUs_ceremonyLabelGroup => 'Was für eine Feier? (optional)';

  @override
  String get aboutUs_labelCustomary => 'Traditionell';

  @override
  String get aboutUs_labelChurch => 'Kirchlich';

  @override
  String get aboutUs_labelMosque => 'Moschee';

  @override
  String get aboutUs_labelCivil => 'Standesamtlich';

  @override
  String get aboutUs_labelOther => 'Andere';

  @override
  String get aboutUs_addCeremony => 'Gab es mehr als eine Feier? Füge eine weitere hinzu';

  @override
  String get aboutUs_removeCeremony => 'Diese Feier entfernen';

  @override
  String get aboutUs_livingQuestion => 'Wie wohnt ihr?';

  @override
  String get aboutUs_livingTogether => 'Zusammen';

  @override
  String get aboutUs_livingApartNearby => 'Getrennt, in der Nähe';

  @override
  String get aboutUs_livingLongDistance => 'Fernbeziehung';

  @override
  String get aboutUs_livingWhy => 'Damit Pläne, Karten und Erinnerungen dazu passen, wie ihr lebt.';

  @override
  String get aboutUs_childrenQuestion => 'Gibt es Kinder in eurem gemeinsamen Leben?';

  @override
  String get aboutUs_childrenNo => 'Nein';

  @override
  String get aboutUs_childrenYes => 'Ja';

  @override
  String get aboutUs_childrenExpecting => 'Wir erwarten ein Kind';

  @override
  String get aboutUs_childrenPreferNot => 'Möchte ich nicht sagen';

  @override
  String get aboutUs_childrenWhy => 'Damit Ideen und Erinnerungen zu eurer Familie passen.';

  @override
  String get aboutUs_anniversaryQuestion => 'Sollen wir euch an euren Jahrestag erinnern?';

  @override
  String get aboutUs_anniversarySwitch => 'Erinnert uns';

  @override
  String get aboutUs_anniversaryTogether => 'Der Tag, an dem ihr zusammengekommen seid';

  @override
  String aboutUs_anniversaryCeremony(String label, String year) {
    return 'Feier ($label), $year';
  }

  @override
  String aboutUs_anniversaryCeremonyPlain(String year) {
    return 'Feier, $year';
  }

  @override
  String get aboutUs_anniversaryWhatDay => 'Welcher Tag war es?';

  @override
  String get aboutUs_rowSince => 'Zusammen seit';

  @override
  String get aboutUs_rowStage => 'Eure Beziehung';

  @override
  String get aboutUs_rowCeremonies => 'Eure Feiern';

  @override
  String get aboutUs_rowLiving => 'Wie ihr lebt';

  @override
  String get aboutUs_rowChildren => 'Kinder';

  @override
  String get aboutUs_rowAnniversary => 'Erinnerung an den Jahrestag';

  @override
  String get aboutUs_notAnswered => 'Noch nicht beantwortet';

  @override
  String get aboutUs_anniversaryOff => 'Aus';

  @override
  String aboutUs_ceremonyLine(String label, String year) {
    return '$label, $year';
  }

  @override
  String aboutUs_changedBy(String name) {
    return 'Geändert von $name';
  }

  @override
  String get aboutUs_changedByYou => 'Von dir geändert';

  @override
  String get aboutUs_changedByPartner => 'Von deinem Partner geändert';

  @override
  String get aboutUs_footer => 'Ihr könnt das beide ändern. Es wird nie benutzt, um euch zu bewerten oder einzuordnen.';

  @override
  String aboutUs_readOnlyUntil(String date) {
    return 'Du kannst das bis $date lesen.';
  }

  @override
  String get aboutUs_pendingSync => 'Auf diesem Telefon gespeichert. Es wird geteilt, sobald du wieder online bist.';

  @override
  String get aboutUs_loadFailed => 'Wir konnten Über uns nicht laden. Überprüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get aboutUs_answerQuestions => 'Ein paar Fragen beantworten';

  @override
  String get aboutUs_rowEditHint => 'Ändern';

  @override
  String get aboutUs_errorAnniversaryNeedsDay => 'Für die Erinnerung an euren Jahrestag brauchen wir das vollständige Datum. Wähle den Tag oder schalte die Erinnerung zuerst aus.';

  @override
  String get aboutUs_errorReadOnly => 'Über uns kann gerade nicht geändert werden.';

  @override
  String get aboutUs_errorWordsTooLong => 'Nutze höchstens 40 Zeichen.';

  @override
  String get aboutUs_cardTitle => 'Über uns';

  @override
  String aboutUs_cardBody(String name) {
    return 'Ein paar leichte Fragen zu euch beiden. Du kannst jede überspringen. Nach dem Beitritt sieht $name deine Antworten.';
  }

  @override
  String get aboutUs_cardBodyUnnamed => 'Ein paar leichte Fragen zu euch beiden. Du kannst jede überspringen. Nach dem Beitritt sieht dein Partner deine Antworten.';

  @override
  String aboutUs_chatCardBody(String couple) {
    return 'Ein paar kurze Antworten, damit Pläne, Erinnerungen und Ideen zu $couple passen.';
  }

  @override
  String get aboutUs_chatCardBodyUnnamed => 'Ein paar kurze Antworten, damit Pläne, Erinnerungen und Ideen zu eurer Beziehung passen.';

  @override
  String get aboutUs_chatCardHidden => 'Ausgeblendet. Über uns bleibt in den Einstellungen unter „Eure Beziehung“.';

  @override
  String get aboutUs_settingsSubtitle => 'Wann ihr zusammengekommen seid, wo ihr wohnt und mehr';

  @override
  String get aboutUs_reminderFollows => 'Diese Erinnerung folgt Über uns';

  @override
  String get aboutUs_reminderChange => 'In Über uns ändern';

  @override
  String get aboutUs_reminderStopTitle => 'Die Erinnerung an euren Jahrestag hört auf';

  @override
  String get aboutUs_reminderStopBody => 'Sie folgt dem Datum dieser Feier. Sie kann stattdessen dem Tag folgen, an dem ihr zusammengekommen seid.';

  @override
  String get aboutUs_reminderStopOff => 'Ausschalten';

  @override
  String get aboutUs_reminderOffline => 'Wir konnten diese Erinnerung nicht prüfen. Überprüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get aboutUs_reminderTimes => 'Erinnerungszeiten und Notiz';

  @override
  String get aboutUs_reminderLocked => 'Datum, Titel und Art folgen Über uns.';

  @override
  String get aboutUs_anniversaryHandMade => 'Du hast schon eine Erinnerung an einen Jahrestag, deshalb fügen wir keine weitere hinzu.';

  @override
  String get flow_dormantTitle => 'Willkommen bei Attune';

  @override
  String get flow_dormantBody => 'Richten wir dich ein.';

  @override
  String get flow_dormantNew => 'Ich bin neu bei Attune';

  @override
  String get flow_dormantUsedBefore => 'Attune schon mit dieser Nummer genutzt? Kontaktiere den Support';

  @override
  String get flow_dormantFailed => 'Wir konnten Attune nicht erreichen. Überprüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get flow_dormantTryLater => 'Zu viele Versuche. Versuche es in einer Stunde noch einmal.';

  @override
  String get flow_dormantExpired => 'Das hat zu lange gedauert. Gib deine Nummer noch einmal ein.';

  @override
  String get flow_freshStartTitle => 'Noch ein Code zum Abschluss';

  @override
  String flow_freshStartBody(String phone) {
    return 'Wir senden einen neuen Code an $phone.';
  }

  @override
  String get flow_freshStartSend => 'Code senden';

  @override
  String get flow_dobSettingsTitle => 'Geburtsdatum';

  @override
  String get flow_dobSettingsSubtitle => 'Nur dein Alter wird angezeigt, nie das Datum';

  @override
  String flow_dobSettingsAge(int age) {
    return 'Dein Alter: $age';
  }

  @override
  String get flow_dobSettingsNoAge => 'Wir haben dein Geburtsdatum noch nicht.';

  @override
  String flow_dobSettingsFixUntil(String date) {
    return 'Wenn es falsch ist, kannst du es einmal korrigieren, bis $date.';
  }

  @override
  String get flow_dobSettingsContact => 'Um das zu ändern, kontaktiere den Support.';

  @override
  String get flow_dobSettingsFix => 'Einen Fehler korrigieren';

  @override
  String get flow_dobFixTitle => 'Geburtsdatum korrigieren';

  @override
  String get flow_dobFixSaved => 'Gespeichert.';

  @override
  String get flow_dobSettingsLoadFailed => 'Wir konnten das nicht laden. Überprüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get support_childReportTitle => 'Ein Anliegen zu einem Kind melden';

  @override
  String get support_childReportSubtitle => 'Ein Mensch aus unserem Team liest jede Meldung';

  @override
  String get support_childReportBody => 'Sag uns, was du gesehen hast und wo. Ein Mensch aus unserem Team liest jede Meldung. Wenn ein Kind gerade in Gefahr ist, ruf die örtliche Notrufnummer an.';

  @override
  String get support_childReportWhere => 'Wo hast du es gesehen?';

  @override
  String get support_childReportChat => 'Chat';

  @override
  String get support_childReportStories => 'Storys';

  @override
  String get support_childReportOpinions => 'Meinungen';

  @override
  String get support_childReportDating => 'Dating';

  @override
  String get support_childReportElsewhere => 'Woanders';

  @override
  String get support_childReportDetails => 'Was hast du gesehen?';

  @override
  String get support_childReportNoScreenshot => 'Bitte mach keine Screenshots von dem, was du gesehen hast, und speichere oder leite nichts davon weiter. Sag uns, wo es ist, und wir finden es.';

  @override
  String support_childReportCount(int count, int max) {
    return '$count von $max';
  }

  @override
  String get support_childReportSend => 'Meldung senden';

  @override
  String get support_childReportThanks => 'Danke. Wir haben deine Meldung erhalten.';

  @override
  String support_childReportLimit(String email) {
    return 'Du hast heute 5 Meldungen gesendet. Wenn du uns mehr mitteilen möchtest, schreib eine E-Mail an $email.';
  }

  @override
  String get support_childReportFailed => 'Wir konnten das nicht senden. Überprüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get support_childReportDone => 'Fertig';

  @override
  String get support_childReportTooLong => 'Das ist zu lang. Halte es bei höchstens 2.000 Zeichen.';

  @override
  String support_childReportInvalid(String email) {
    return 'Wir konnten das so nicht senden. Kürze den Text und versuche es noch einmal oder schreib eine E-Mail an $email.';
  }

  @override
  String get support_resourcesTitle => 'Hilfsangebote';

  @override
  String get support_resourcesIntro => 'Wenn sich etwas nicht sicher anfühlt, können diese Kontakte und Planungshilfen nützlich sein.';

  @override
  String get support_resourcesNoEmergencyService => 'Attune kann einen Notfall nicht einschätzen und für dich keine Hilfe rufen.';

  @override
  String get support_quickExit => 'Schnellausstieg';

  @override
  String get support_quickExitHowTitle => 'So funktioniert „Jetzt verlassen“';

  @override
  String get support_quickExitHow => 'Attune wird sofort verdeckt. Hinter der Abdeckung löscht Attune, was es auf diesem Telefon speichert: das Widget auf dem Home-Bildschirm und den Plan auf dem Sperrbildschirm, gespeicherte Kartenkacheln und Pins sowie Story-Bilder. Beim nächsten Öffnen von Attune wirst du nach deiner Sicherheits-PIN gefragt, falls du eine festgelegt hast. Auf Android wird Attune außerdem geschlossen. Auf einem iPhone wischst du nach oben, um die App zu verlassen.';

  @override
  String get support_quickExitBody => 'Tippe, um die App zu verlassen und einen neutralen Bildschirm zu zeigen.';

  @override
  String get support_exitNow => 'Jetzt verlassen';

  @override
  String get support_notNow => 'Gerade nicht relevant';

  @override
  String support_helpFor(String country) {
    return 'Hilfe in $country';
  }

  @override
  String get support_changeCountry => 'Ändern';

  @override
  String support_changeCountryLabel(String country) {
    return 'Land ändern. Gerade angezeigt: Hilfe in $country';
  }

  @override
  String get support_chooseCountry => 'Wähle dein Land, um Hilfe in deiner Nähe zu sehen.';

  @override
  String get support_chooseCountryButton => 'Land wählen';

  @override
  String get support_loading => 'Hilfe in deiner Nähe wird gesucht';

  @override
  String get support_emergencyHeading => 'Im Notfall';

  @override
  String get support_anywhereHeading => 'Überall auf der Welt';

  @override
  String get support_categoryEmergency => 'Notfall';

  @override
  String get support_categoryDv => 'Häusliche Gewalt';

  @override
  String get support_categoryCrisis => 'Jemand zum Reden, jetzt';

  @override
  String get support_categorySexualAssault => 'Sexuelle Gewalt';

  @override
  String get support_categorySextortion => 'Drohungen, Bilder zu verbreiten';

  @override
  String get support_categoryChildSafety => 'Ein Kind in Gefahr';

  @override
  String get support_categoryYouth => 'Für junge Menschen';

  @override
  String get support_categoryLgbtqLegal => 'LGBTQ+ und rechtliche Hilfe';

  @override
  String get support_categoryGrief => 'Trauer';

  @override
  String get support_categoryPerinatal => 'Schwangerschaft und die Zeit nach der Geburt';

  @override
  String get support_categoryAddiction => 'Alkohol, Drogen und Glücksspiel';

  @override
  String get support_categoryFinancialControl => 'Geld und Kontrolle';

  @override
  String get support_notPolice => 'Nicht die Polizei';

  @override
  String get support_police => 'Polizei';

  @override
  String support_call(String number) {
    return '$number anrufen';
  }

  @override
  String support_text(String number) {
    return 'SMS an $number';
  }

  @override
  String get support_whatsapp => 'WhatsApp';

  @override
  String get support_website => 'Website';

  @override
  String support_callConfirmTitle(String number) {
    return '$number anrufen?';
  }

  @override
  String get support_callConfirmBody => 'Anrufe können in der Anrufliste deines Telefons erscheinen.';

  @override
  String get support_callConfirmCall => 'Anrufen';

  @override
  String support_textConfirmTitle(String number) {
    return 'SMS an $number senden?';
  }

  @override
  String get support_textConfirmBody => 'Nachrichten können auf deinem Telefon bleiben.';

  @override
  String support_linkConfirmTitle(String site) {
    return '$site öffnen?';
  }

  @override
  String get support_linkConfirmBody => 'Es kann in deinem Browserverlauf erscheinen.';

  @override
  String get support_open => 'Öffnen';

  @override
  String get support_cancel => 'Abbrechen';

  @override
  String support_unsupported(String country) {
    return 'Für Hilfe in $country haben wir noch keine geprüfte Liste.';
  }

  @override
  String support_noFocusList(String country) {
    return 'Dafür haben wir in $country noch keine geprüfte Liste.';
  }

  @override
  String get support_findHelpline => 'Eine Hotline finden';

  @override
  String get support_localEmergency => 'Im Notfall ruf die örtliche Notrufnummer an.';

  @override
  String get support_griefTitle => 'Hilfe bei Trauer';

  @override
  String get support_youthTitle => 'Hilfe für junge Menschen';

  @override
  String get support_writeInJournal => 'Schreib in deinem Tagebuch darüber';

  @override
  String get support_settingsTitle => 'Hilfe finden';

  @override
  String get support_settingsSubtitle => 'Hotlines für deinen Standort';

  @override
  String get support_cannotOpen => 'Das hat sich hier nicht geöffnet. Versuche es von einem anderen Telefon oder Computer.';

  @override
  String get flow_healingChoiceTitle => 'Was ist passiert?';

  @override
  String get flow_healingBreakup => 'Eine Trennung';

  @override
  String get flow_healingLoss => 'Jemand, den ich liebe, ist gestorben';

  @override
  String get support_whatsappConfirmBody => 'Der Chat kann in WhatsApp auf deinem Telefon bleiben.';

  @override
  String get support_back => 'Zurück';

  @override
  String get opinions_filterContactInfo => 'Telefonnummern, E-Mail-Adressen, Links und Benutzernamen dürfen nicht in Meinungen stehen. Sie können dich oder jemand anderen identifizieren. Nimm sie heraus und poste noch einmal.';

  @override
  String get opinions_filterSlur => 'Das enthält ein Wort, das Menschen für das angreift, was sie sind. Meinungen erlaubt das nicht.';

  @override
  String get opinions_filterExplicit => 'Meinungen erlaubt keine sexuellen Inhalte. Du kannst beschreiben, was passiert ist, ohne explizite Wörter.';

  @override
  String get opinions_filterQuoted => 'Der Kommentar, auf den du antwortest, kann in Meinungen nicht zitiert werden. Deine eigenen Worte sind in Ordnung. Schließe die Antwort und poste noch einmal.';

  @override
  String get opinions_filterPollOption => 'Es steht in einer deiner Umfrageoptionen.';

  @override
  String get support_needSupportNow => 'Brauchst du jetzt Hilfe?';

  @override
  String get opinions_reportAtRisk => 'Jemand ist möglicherweise gefährdet';

  @override
  String get opinions_atRiskThanks => 'Danke. Ein Mensch aus unserem Team sieht sich das bald an. Wenn jemand gerade in Gefahr ist, ruf die örtliche Notrufnummer an.';

  @override
  String get opinions_atRiskSeeNumbers => 'Notrufnummern ansehen';

  @override
  String get opinions_atRiskClose => 'Schließen';

  @override
  String get opinions_reportFailed => 'Deine Meldung konnte nicht gesendet werden. Bitte versuche es noch einmal.';

  @override
  String get opinions_reportSent => 'Danke. Deine Meldung wurde gesendet.';

  @override
  String get opinions_reportSending => 'Deine Meldung wird gesendet';

  @override
  String get journal_supportCardBody => 'Wenn sich gerade alles schwer anfühlt, musst du es nicht allein tragen. Hilfe ist da, wenn du sie möchtest.';

  @override
  String get journal_supportSeeSupport => 'Hilfe ansehen';

  @override
  String get journal_supportNotNow => 'Nicht jetzt';

  @override
  String get journal_supportPatternsAway => 'Muster erscheinen hier später wieder';

  @override
  String get journal_supportPatternsAwayBody => 'Deine Einträge sind gespeichert und bleiben privat bei dir.';

  @override
  String get journalPurpose_title => 'Wofür möchtest du dieses Tagebuch nutzen?';

  @override
  String get journalPurpose_hint => 'Dein erster Eintrag beginnt mit einer passenden Frage. Nichts hier wird geteilt.';

  @override
  String get journalPurpose_understand => 'Um mich selbst zu verstehen';

  @override
  String get journalPurpose_workThrough => 'Um etwas zu verarbeiten';

  @override
  String get journalPurpose_patterns => 'Um meine Muster zu erkennen';

  @override
  String get journalPurpose_skip => 'Überspringen';

  @override
  String get journalStart_title => 'Wo du anfängst';

  @override
  String get journalStart_bodyNone => 'Ein kurzes Quiz kann deinen Mustern einen Anfang geben. Du entscheidest.';

  @override
  String get journalStart_bodySome => 'Aus deinen Quizzen.';

  @override
  String get journalStart_lovingOffer => 'Was sich liebevoll anfühlt';

  @override
  String get journalStart_lovingOfferHint => 'Fünf Bewertungen, unter einer Minute';

  @override
  String get journalStart_attachmentOffer => 'Bindungsstil';

  @override
  String get journalStart_attachmentOfferHint => '25 Fragen, etwa 5 Minuten';

  @override
  String journalStart_lovingLine(String ways) {
    return 'Was sich für dich liebevoll anfühlt: $ways.';
  }

  @override
  String journalStart_lovingLineLittle(String ways) {
    return 'Was sich für dich ein wenig liebevoll anfühlt: $ways.';
  }

  @override
  String journalStart_attachmentLine(String sentence) {
    return 'Wie du dich tendenziell verbindest: $sentence';
  }

  @override
  String get journalStart_seeMore => 'Mehr ansehen';

  @override
  String get journalStart_loading => 'Dein Startpunkt wird geladen';

  @override
  String get dating_gentleWaitTitle => 'Bevor du beginnst';

  @override
  String dating_gentleWaitBody(String endDate, String openDate) {
    return 'Deine Beziehung auf Attune endete am $endDate. Dating öffnet sich für dich am $openDate, wenn euer gemeinsamer Raum schließt. Wenn ihr beide ihn früher schließt, öffnet sich Dating dann.';
  }

  @override
  String get dating_gentleWaitNotJudgement => 'Diese Pause gibt es, weil deine Beziehung hier beendet wurde. Es ist kein Urteil über dich.';

  @override
  String get dating_gentleWaitQuestionsTitle => 'Drei Fragen, nur für dich';

  @override
  String get dating_gentleWaitQuestionsHint => 'Nur du kannst sie sehen, und nichts wird bewertet.';

  @override
  String get dating_gentleWaitQuestion1 => 'Was möchtest du in deine nächste Beziehung mitnehmen?';

  @override
  String get dating_gentleWaitQuestion2 => 'Was erhoffst du dir jetzt?';

  @override
  String get dating_gentleWaitQuestion3 => 'Woran merkst du, dass du mehr Zeit brauchst?';

  @override
  String dating_gentleWaitAnswerCount(int count, int max) {
    return '$count von $max Zeichen';
  }

  @override
  String get dating_gentleWaitSave => 'Meine Antworten speichern';

  @override
  String get dating_gentleWaitSaved => 'Deine Antworten sind gespeichert.';

  @override
  String get dating_gentleWaitHealing => 'Heilung ist da, wenn du sie möchtest. Sie soll helfen und ist nie Pflicht.';

  @override
  String get dating_gentleWaitSetUp => 'Dating jetzt einrichten';

  @override
  String get dating_offline => 'Du bist offline. Dating braucht eine Verbindung.';

  @override
  String get dating_connectToSave => 'Verbinde dich, um diese Antwort zu speichern.';

  @override
  String get dating_errorGeneric => 'Etwas ist schiefgelaufen. Versuche es noch einmal.';

  @override
  String get dating_retry => 'Nochmal versuchen';

  @override
  String get dating_gentleWaitClear => 'Meine Antworten löschen';

  @override
  String get dating_gentleWaitCleared => 'Deine Antworten sind gelöscht.';

  @override
  String get dating_gentleWaitBusy => 'Das dauert etwas länger als sonst. Deine Antworten sind noch da, versuche es also gleich noch einmal.';

  @override
  String get dating_busy => 'Das dauert etwas länger als sonst. Versuche es gleich noch einmal.';

  @override
  String get dating_gentleWaitClearBusy => 'Das dauert etwas länger als sonst. Versuche gleich noch einmal, sie zu löschen.';

  @override
  String dating_gentleWaitBodyNoShortcut(String endDate, String openDate) {
    return 'Deine Beziehung auf Attune endete am $endDate. Dating öffnet sich für dich am $openDate.';
  }

  @override
  String get dating_unlockButton => 'PIN eingeben';

  @override
  String get dating_sectionReverify => 'Bestätige auf diesem Telefon, dass du es bist, um Dating zu sehen.';

  @override
  String get dating_gentleWaitNotEligible => 'Dating ist für dieses Konto gerade nicht verfügbar, deshalb wurden deine Antworten nicht gespeichert.';

  @override
  String get dating_countryUk => 'dem Vereinigten Königreich';

  @override
  String dating_countryWithRegions(String country, String regions) {
    return '$country ($regions)';
  }

  @override
  String dating_sectionNotOpen(String country) {
    return 'Dating ist in $country noch nicht verfügbar.';
  }

  @override
  String dating_sectionRegionOpenOnly(String regions) {
    return 'Dating ist vorerst in $regions verfügbar.';
  }

  @override
  String get dating_tellMe => 'Sag mir Bescheid, wenn es so weit ist';

  @override
  String dating_tellMeRegion(String region) {
    return 'Sag mir Bescheid, wenn es in $region verfügbar ist';
  }

  @override
  String get dating_tellMeDone => 'Wir geben dir Bescheid. Du kannst das in den Einstellungen ausschalten.';

  @override
  String get dating_tellMeOff => 'Ausschalten';

  @override
  String dating_notOpenTitle(String country) {
    return 'Dating ist in $country noch nicht verfügbar';
  }

  @override
  String dating_notOpenBody(String countries) {
    return 'Attune öffnet Dating Land für Land, damit wir es sicher und gut betreut halten können. Jetzt ist es in $countries verfügbar.';
  }

  @override
  String dating_notOpenRegionTitle(String regions) {
    return 'Dating ist vorerst in $regions verfügbar';
  }

  @override
  String get dating_notOpenRegionBody => 'Wir öffnen weitere Regionen, sobald wir sie gut betreuen können.';

  @override
  String get dating_justForMe => 'Attune nur für mich nutzen';

  @override
  String get dating_sectionNotStarted => 'Lerne jeden Tag ein paar Menschen kennen. Nur wenn es auf Gegenseitigkeit beruht.';

  @override
  String get dating_sectionFinish => 'Dating fertig einrichten';

  @override
  String dating_sectionFirstDrop(String date, String time) {
    return 'Deine ersten Vorschläge kommen $date um $time.';
  }

  @override
  String get dating_sectionActive => 'Dating ist an. Deine Vorschläge erscheinen hier.';

  @override
  String get dating_sectionPaused => 'Dating ist pausiert. Niemand Neues sieht dich.';

  @override
  String get dating_resume => 'Fortsetzen';

  @override
  String get dating_sectionPausedRelationship => 'Dating ist pausiert, solange du einen gemeinsamen Raum auf Attune hast.';

  @override
  String dating_sectionSameGenderNote(String country) {
    return 'Vorschläge zwischen Menschen desselben Geschlechts sind in $country gerade nicht verfügbar. Wir haben diese Auswahl aus deinem Profil entfernt.';
  }

  @override
  String get dating_why => 'Warum?';

  @override
  String dating_whyBody(String country) {
    return 'In $country können Beziehungen zwischen Menschen desselben Geschlechts ein rechtliches Risiko bergen, und Menschen wurden über Dating-Apps gezielt angegriffen, auch von Menschen, die sie kennen. Solange wir die Menschen hier nicht richtig schützen können, schlägt Attune nur Männer und Frauen einander vor. Nichts, was du hier auswählst, wird gespeichert, solange du nicht fortfährst. Wir prüfen das nach rechtlicher Beratung und Gesprächen mit lokalen Gruppen erneut.';
  }

  @override
  String get dating_close => 'Schließen';

  @override
  String get dating_chooseAgain => 'Neu wählen';

  @override
  String get dating_sectionAway => 'Dating ist ausgeblendet, solange du weg bist.';

  @override
  String get dating_sectionRestricted => 'Dein Dating-Konto ist eingeschränkt. Der Rest von Attune funktioniert wie gewohnt.';

  @override
  String get dating_sectionHold => 'Dein Dating-Profil ist pausiert, während wir etwas prüfen.';

  @override
  String get dating_sectionAgeReview => 'Wir müssen dein Alter bestätigen, bevor du Dating nutzen kannst.';

  @override
  String get dating_sectionUnavailable => 'Dating ist für dieses Konto gerade nicht verfügbar.';

  @override
  String get dating_sectionLockedLabel => 'Dating, gesperrt';

  @override
  String get dating_settingsTitle => 'Dating-Einstellungen';

  @override
  String get dating_settingsNotice => 'Sag mir Bescheid, wenn Dating öffnet';

  @override
  String get dating_settingsClearReflection => 'Meine Antworten auf die drei Fragen löschen';

  @override
  String get dating_errorPathNotDating => 'Wähle Dating unter „Wie du Attune nutzt“, um fortzufahren.';

  @override
  String get dating_openHowYouUse => 'Wie du Attune nutzt';

  @override
  String get dating_errorResumeGates => 'Dating kann für dieses Konto gerade nicht fortgesetzt werden.';

  @override
  String get dating_errorConsent => 'Stimme den Bedingungen von Dating erneut zu, um fortzufahren.';

  @override
  String get dating_errorIncomplete => 'Richte Dating zuerst fertig ein.';

  @override
  String get dating_errorRateLimited => 'Du hast das heute schon oft getan. Versuche es morgen noch einmal.';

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
  String get dating_side_gh_tema => 'Tema und Ashaiman';

  @override
  String get dating_side_gh_kumasi => 'Kumasi';

  @override
  String get dating_side_gh_outside_kumasi => 'Außerhalb von Kumasi';

  @override
  String get dating_region_gb_tlc => 'Nordosten';

  @override
  String get dating_region_gb_tld => 'Nordwesten';

  @override
  String get dating_region_gb_tle => 'Yorkshire und Humber';

  @override
  String get dating_region_gb_tlf => 'East Midlands';

  @override
  String get dating_region_gb_tlg => 'West Midlands';

  @override
  String get dating_region_gb_tlh => 'Osten Englands';

  @override
  String get dating_region_gb_tli => 'London';

  @override
  String get dating_region_gb_tlj => 'Südosten';

  @override
  String get dating_region_gb_tlk => 'Südwesten';

  @override
  String get dating_region_gb_tll => 'Wales';

  @override
  String get dating_region_gb_tlm => 'Schottland';

  @override
  String get dating_region_gb_tln => 'Nordirland';

  @override
  String get dating_noticeNotEligible => 'Wir können das für dieses Konto nicht einrichten.';

  @override
  String get dating_faith_christian => 'Christlich';

  @override
  String get dating_faith_muslim => 'Muslimisch';

  @override
  String get dating_faith_traditional => 'Traditionell';

  @override
  String get dating_faith_hindu => 'Hinduistisch';

  @override
  String get dating_faith_sikh => 'Sikh';

  @override
  String get dating_faith_jewish => 'Jüdisch';

  @override
  String get dating_faith_buddhist => 'Buddhistisch';

  @override
  String get dating_faith_other => 'Andere';

  @override
  String get dating_faith_none => 'Keine';

  @override
  String get dating_faith_prefer_not_to_say => 'Möchte ich nicht sagen';

  @override
  String get dating_denomination_catholic => 'Katholisch';

  @override
  String get dating_denomination_anglican => 'Anglikanisch';

  @override
  String get dating_denomination_methodist => 'Methodistisch';

  @override
  String get dating_denomination_presbyterian => 'Presbyterianisch';

  @override
  String get dating_denomination_pentecostal_charismatic => 'Pfingstlich oder charismatisch';

  @override
  String get dating_denomination_seventh_day_adventist => 'Siebenten-Tags-Adventisten';

  @override
  String get dating_denomination_other_christian => 'Andere christliche Richtung';

  @override
  String get dating_denomination_church_of_england_anglican => 'Church of England oder anglikanisch';

  @override
  String get dating_denomination_orthodox => 'Orthodox';

  @override
  String dating_stepOf(int n, int total) {
    return 'Schritt $n von $total';
  }

  @override
  String get dating_skip => 'Überspringen';

  @override
  String get dating_continue => 'Weiter';

  @override
  String get dating_notAvailableHere => 'Diese Auswahl ist hier nicht verfügbar.';

  @override
  String get dating_contactFilter => 'Kontaktdaten dürfen nicht in dein Profil. Ihr könnt sie in einem Chat austauschen, wenn ihr beide bereit seid.';

  @override
  String get dating_kindnessFilter => 'Bitte formuliere das so um, dass es für alle freundlich ist.';

  @override
  String get dating_countryChangeLimited => 'Du kannst dein Dating-Land nur einmal alle 30 Tage ändern.';

  @override
  String get dating_howTitle => 'So funktioniert Dating';

  @override
  String get dating_how1 => 'Bis zu 3 Vorschläge am Tag, zu einer Uhrzeit, die du wählst.';

  @override
  String get dating_how2 => '„Interessiert“ zu sagen ist privat. Ein Match entsteht nur, wenn ihr beide interessiert seid.';

  @override
  String get dating_how3 => 'Dating-Chats sind vom Rest von Attune getrennt. Telefonnummern bleiben verborgen, bis ihr beide euch entscheidet, sie auszutauschen.';

  @override
  String get dating_how4 => 'Vor deinem ersten Vorschlag prüft ein kurzes Video-Selfie dein Alter und dass deine Fotos von dir sind. Das Video wird sofort gelöscht.';

  @override
  String get dating_how5 => 'Du fügst mindestens 2 Fotos hinzu und beantwortest 2 kurze Fragen.';

  @override
  String dating_how6(String date) {
    return 'Deine ersten Vorschläge können ab $date kommen.';
  }

  @override
  String dating_how7(String countries) {
    return 'Dating ist in $countries verfügbar.';
  }

  @override
  String get dating_how8 => 'Die Einrichtung braucht etwa 15 MB Daten, vor allem für die Videoprüfung.';

  @override
  String get dating_setUpLater => 'Später einrichten';

  @override
  String get dating_justMeDone => 'Du bist bei „Nur für mich“.';

  @override
  String get dating_undo => 'Rückgängig';

  @override
  String get dating_lookingTitle => 'Wonach suchst du?';

  @override
  String get dating_intentMarriage => 'Ehe';

  @override
  String get dating_intentCommitted => 'Eine feste Beziehung';

  @override
  String get dating_intentCompanionship => 'Gesellschaft, in meinem eigenen Tempo';

  @override
  String get dating_intentNotSure => 'Noch nicht sicher';

  @override
  String get dating_timelineQ => 'Wann möchtest du heiraten?';

  @override
  String get dating_timelineSoon => 'In ein bis zwei Jahren';

  @override
  String get dating_timelineFew => 'In ein paar Jahren';

  @override
  String get dating_timelineNone => 'Kein fester Zeitpunkt';

  @override
  String get dating_timelineShow => 'Das in meinem Profil zeigen';

  @override
  String get dating_attestation => 'Ich bin in keiner Form verheiratet (traditionell, religiös oder standesamtlich), ich lebe nicht getrennt von einem Ehepartner und ich bin nicht in einer Beziehung.';

  @override
  String get dating_attestationHelper => 'Dating auf Attune ist für Menschen, die frei sind, eine Beziehung zu beginnen.';

  @override
  String get dating_attestationError => 'Bitte bestätige, dass du frei bist, eine Beziehung zu beginnen.';

  @override
  String get dating_separatedLink => 'Ich lebe getrennt, bin aber nicht geschieden';

  @override
  String get dating_separatedSheet => 'Dating steht dir noch nicht offen. Sobald deine Scheidung rechtskräftig ist, bist du hier willkommen. „Attune nur für mich“ steht dir schon jetzt offen.';

  @override
  String get dating_marriedBefore => 'Schon einmal verheiratet gewesen? (optional)';

  @override
  String get dating_maritalNever => 'Nie';

  @override
  String get dating_maritalDivorced => 'Geschieden';

  @override
  String get dating_maritalWidowed => 'Verwitwet';

  @override
  String get dating_maritalShow => 'In meinem Profil zeigen';

  @override
  String get dating_whereTitle => 'Wo bist du?';

  @override
  String get dating_countryLabel => 'Land';

  @override
  String get dating_regionLabel => 'Region';

  @override
  String get dating_countryNotListed => 'Mein Land ist nicht dabei';

  @override
  String dating_regionClosed(String regions) {
    return 'Dating ist vorerst in $regions verfügbar. Wir öffnen weitere Regionen, sobald wir sie gut betreuen können.';
  }

  @override
  String dating_sideLabel(String region) {
    return 'Welche Seite von $region? (optional)';
  }

  @override
  String get dating_sideEither => 'Beide Seiten';

  @override
  String get dating_scopeQ => 'Wie weit weg möchtest du Menschen treffen?';

  @override
  String get dating_scopeSide => 'Meine Seite';

  @override
  String get dating_scopeRegion => 'Meine Region';

  @override
  String dating_scopeCountry(String country) {
    return 'Überall in $country';
  }

  @override
  String get dating_abroadRow => 'Auch offen für Menschen in anderen Ländern';

  @override
  String get dating_abroadDisabled => 'Verfügbar, sobald du verifiziert bist und dein Konto 14 Tage alt ist.';

  @override
  String get dating_whereHelper => 'Wir nutzen nie deinen genauen Standort. Andere sehen nur deine Region.';

  @override
  String get dating_search => 'Suchen';

  @override
  String get dating_choose => 'Wählen';

  @override
  String get dating_privacyTitle => 'Deine Antworten bleiben privat';

  @override
  String get dating_privacyWhyHead => 'Warum wir fragen';

  @override
  String get dating_privacyWhoHead => 'Wer was sieht';

  @override
  String get dating_privacyNeverHead => 'Was wir nie tun';

  @override
  String get dating_privacyProtectedHead => 'Wie es geschützt ist';

  @override
  String get dating_privacyLeavingHead => 'Austreten';

  @override
  String get dating_privacyWhy => 'Die nächsten Fragen drehen sich um dich und darum, wen du gern kennenlernen würdest. Wir nutzen deine Antworten nur, um dich Menschen vorzuschlagen, die dich ebenfalls kennenlernen möchten.';

  @override
  String get dating_privacyWho => 'Niemand sieht je, wen du gern kennenlernen würdest. Dein Geschlecht, dein Glaube und deine Ehegeschichte erscheinen nur in deinem Profil, wenn du es möchtest. Wir erfassen nie deinen genauen Standort.';

  @override
  String get dating_privacyNever => 'Nichts aus deinem Tagebuch, deinen Quizzen oder Heilung wird genutzt, um dich vorzuschlagen. Deine Antworten werden nie für Werbung verwendet, nie verkauft und nie von KI gelesen.';

  @override
  String get dating_privacyProtected => 'Diese Antworten werden verschlüsselt gespeichert. Die Menschen, die Meldungen prüfen, können sie nicht sehen.';

  @override
  String get dating_privacyLeaving => 'Du kannst Dating jederzeit verlassen, und diese Antworten werden gelöscht.';

  @override
  String get dating_privacyConsent => 'Ich stimme zu, dass Attune meine Antworten zu meinem Geschlecht und dazu, wen ich gern kennenlernen würde, nutzen darf, um mich vorzuschlagen.';

  @override
  String get dating_datingTerms => 'Dating-Bedingungen';

  @override
  String get dating_privacyNotice => 'Datenschutzhinweis';

  @override
  String get dating_agreeContinue => 'Zustimmen und weiter';

  @override
  String get dating_youTitle => 'Was beschreibt dich am besten?';

  @override
  String get dating_identityWoman => 'Frau';

  @override
  String get dating_identityMan => 'Mann';

  @override
  String get dating_identityNonBinary => 'Nichtbinär';

  @override
  String get dating_moreSpecific => 'Etwas Genaueres hinzufügen';

  @override
  String get dating_specificTransWoman => 'Trans Frau';

  @override
  String get dating_specificTransMan => 'Trans Mann';

  @override
  String get dating_specificGenderfluid => 'Genderfluid';

  @override
  String get dating_specificGenderqueer => 'Genderqueer';

  @override
  String get dating_specificAgender => 'Agender';

  @override
  String get dating_specificIntersex => 'Intergeschlechtlich';

  @override
  String get dating_specificOwnWords => 'In meinen eigenen Worten';

  @override
  String get dating_specificInvalid => 'Nutze nur Buchstaben, Leerzeichen und Bindestriche, bis zu 30.';

  @override
  String get dating_nbPoolsQ => 'Sollen wir dir auch Menschen vorschlagen, die suchen:';

  @override
  String get dating_poolWomen => 'Frauen';

  @override
  String get dating_poolMen => 'Männer';

  @override
  String get dating_nbPoolsHelper => 'Menschen, die für alle offen sind, können dir immer vorgeschlagen werden.';

  @override
  String get dating_pronouns => 'Pronomen (optional)';

  @override
  String get dating_genderShow => 'Mein Geschlecht in meinem Profil zeigen';

  @override
  String get dating_youHelper => 'Wir nutzen das nur, um dich Menschen vorzuschlagen, die jemanden wie dich kennenlernen möchten.';

  @override
  String dating_offCountryLine(String country) {
    return 'In $country schlägt Dating vorerst nur Männer und Frauen einander vor. Wenn keine dieser Optionen zu dir passt, kann Dating dich hier noch nicht sicher vorschlagen.';
  }

  @override
  String get dating_supportForYou => 'Hilfe für dich';

  @override
  String get dating_meetTitle => 'Wen möchtest du kennenlernen?';

  @override
  String get dating_seekMen => 'Männer';

  @override
  String get dating_seekWomen => 'Frauen';

  @override
  String get dating_seekEveryone => 'Alle';

  @override
  String get dating_meetPrivate => 'Nur du kannst das sehen. Es steht nie in deinem Profil.';

  @override
  String get dating_offMeetMen => 'Dir werden Männer vorgeschlagen.';

  @override
  String get dating_offMeetWomen => 'Dir werden Frauen vorgeschlagen.';

  @override
  String dating_offMeetLine(String country) {
    return 'In $country schlägt Attune vorerst nur Männer und Frauen einander vor.';
  }

  @override
  String dating_ages(int min, int max) {
    return 'Alter $min bis $max';
  }

  @override
  String dating_agesYoungest(int age) {
    return 'Mindestens $age';
  }

  @override
  String dating_agesOldest(int age) {
    return 'Höchstens $age';
  }

  @override
  String get dating_noteTitle => 'Bevor du das speicherst';

  @override
  String dating_notePhone(String country) {
    return 'Deine Telefonnummer stammt aus $country, wo Beziehungen zwischen Menschen desselben Geschlechts ein rechtliches Risiko bergen können und Menschen über Dating-Apps gezielt angegriffen wurden, auch von Menschen, die sie kennen.';
  }

  @override
  String get dating_noteThen => 'Attune zeigt nie, wen du gern kennenlernen würdest, zeigt nie Entfernungen und hält Dating aus deinen Benachrichtigungen heraus. Du kannst außerdem eine PIN festlegen, ein schlichtes App-Symbol nutzen und Dating jederzeit verlassen, um diese Antworten zu löschen.';

  @override
  String get dating_noteSave => 'Speichern';

  @override
  String get dating_noteSetPin => 'Zuerst eine PIN festlegen';

  @override
  String get dating_noteBack => 'Zurück';

  @override
  String get dating_childrenTitle => 'Kinder';

  @override
  String get dating_childrenHaveQ => 'Hast du Kinder?';

  @override
  String get dating_yes => 'Ja';

  @override
  String get dating_no => 'Nein';

  @override
  String get dating_childrenWantQ => 'Wünschst du dir Kinder (oder weitere Kinder)?';

  @override
  String get dating_openToIt => 'Offen dafür';

  @override
  String get dating_childrenMustMatch => 'Schlage mir nur Menschen vor, deren Antwort zu meiner passt';

  @override
  String get dating_childrenExcludeParents => 'Ich möchte lieber keine Menschen treffen, die Kinder haben';

  @override
  String get dating_childrenHelper => 'Wir fragen nie nach den Namen oder dem Alter deiner Kinder, und Fotos mit Kindern dürfen nicht verwendet werden.';

  @override
  String get dating_faithTitle => 'Glaube';

  @override
  String get dating_optional => 'Optional';

  @override
  String get dating_denomination => 'Konfession (optional)';

  @override
  String get dating_importanceQ => 'Wie wichtig ist es dir, denselben Glauben zu teilen?';

  @override
  String get dating_importanceNo => 'Das ist mir egal';

  @override
  String get dating_importanceNice => 'Schön, wenn wir ihn teilen';

  @override
  String get dating_importanceMust => 'Wir müssen ihn teilen';

  @override
  String get dating_faithShow => 'Meinen Glauben in meinem Profil zeigen';

  @override
  String get dating_faithConsent => 'Glaube ist eine sensible Information. Ich stimme zu, dass Attune sie nutzen darf, um mich vorzuschlagen.';

  @override
  String get dating_faithConsentError => 'Bitte stimme zu oder wähle „Überspringen“.';

  @override
  String get dating_agesYoungestLabel => 'Mindestens';

  @override
  String get dating_agesOldestLabel => 'Höchstens';

  @override
  String get dating_photosTitle => 'Füge deine Fotos hinzu';

  @override
  String get dating_photosBody => 'Füge 2 bis 6 Fotos hinzu. Klare, aktuelle Fotos von dir allein funktionieren am besten.';

  @override
  String get dating_photoAdd => 'Foto hinzufügen';

  @override
  String dating_photoPreparing(int n) {
    return 'Foto $n wird vorbereitet …';
  }

  @override
  String dating_photoUploading(int n) {
    return 'Foto $n wird hochgeladen …';
  }

  @override
  String get dating_photoChecking => 'Wird geprüft …';

  @override
  String get dating_photoReady => 'Bereit';

  @override
  String get dating_photoReview => 'Muss von einem Menschen geprüft werden. Das dauert meist weniger als einen Tag.';

  @override
  String dating_photoFaceUnclear(int n) {
    return 'Foto $n: Wir konnten dein Gesicht nicht deutlich erkennen.';
  }

  @override
  String dating_photoTooSmall(int n) {
    return 'Foto $n ist zu klein.';
  }

  @override
  String dating_photoChild(int n) {
    return 'Foto $n: Fotos mit Kindern dürfen bei Dating nicht verwendet werden. Auf dich allein zuschneiden?';
  }

  @override
  String get dating_photoCrop => 'Zuschneiden';

  @override
  String dating_photoCantUse(int n) {
    return 'Foto $n kann nicht verwendet werden.';
  }

  @override
  String dating_photoFailed(int n) {
    return 'Foto $n wurde nicht hochgeladen. Versuche es noch einmal.';
  }

  @override
  String dating_photoSlot(int n, String state) {
    return 'Foto $n von 6, $state';
  }

  @override
  String get dating_photoMoveEarlier => 'Weiter nach vorn';

  @override
  String get dating_photoMoveLater => 'Weiter nach hinten';

  @override
  String get dating_photoRemove => 'Entfernen';

  @override
  String get dating_photoReplace => 'Ersetzen';

  @override
  String get dating_photoCaption => 'Bildunterschrift hinzufügen (nur du siehst sie)';

  @override
  String get dating_photoCaptionLabel => 'Bildunterschrift';

  @override
  String get dating_photoSave => 'Speichern';

  @override
  String get dating_photosAfterMutual => 'Meine Fotos erst zeigen, wenn wir beide interessiert sind';

  @override
  String dating_photosAfterMutualFrom(String date) {
    return 'Verfügbar ab $date. Neue Konten zeigen ihre Fotos in den ersten 30 Tagen, was hilft, gefälschte Profile zu verhindern.';
  }

  @override
  String get dating_photosData => 'Jedes Foto braucht etwa 300 KB.';

  @override
  String get dating_photosOffline => 'Du bist offline. Füge Fotos hinzu, wenn du verbunden bist.';

  @override
  String get dating_promptsTitle => 'Ein bisschen über dich';

  @override
  String get dating_promptsBody => 'Beantworte 2 davon. Kurz ist in Ordnung.';

  @override
  String get dating_prompt_perfect_sunday => 'So sieht mein perfekter Sonntag aus …';

  @override
  String get dating_prompt_feel_at_home => 'Am meisten zu Hause fühle ich mich, wenn …';

  @override
  String get dating_prompt_friends_say => 'Meine Freunde würden sagen, ich bin …';

  @override
  String get dating_prompt_looking_for => 'Ich suche jemanden, der …';

  @override
  String get dating_prompt_small_thing => 'Eine Kleinigkeit, die meinen Tag schön macht …';

  @override
  String get dating_prompt_win_me_over => 'Mich gewinnt man, indem …';

  @override
  String get dating_prompt_learning_to => 'Ich lerne gerade …';

  @override
  String get dating_prompt_family_describe => 'Meine Familie würde mich beschreiben als …';

  @override
  String get dating_prompt_place_love => 'Ein Ort, an dem ich gern Zeit verbringe …';

  @override
  String get dating_prompt_ask_me_about => 'Frag mich nach …';

  @override
  String get dating_promptTooShort => 'Mindestens 10 Zeichen.';

  @override
  String dating_photoPickFailed(int n) {
    return 'Foto $n: Deine Fotos konnten nicht geöffnet werden. Prüfe in den Einstellungen, ob Attune sie nutzen darf, und versuche es dann noch einmal.';
  }

  @override
  String dating_photoCropFailed(int n) {
    return 'Foto $n konnte nicht zugeschnitten werden. Versuche es noch einmal.';
  }

  @override
  String get dating_textInvisible => 'Einige Emojis und Symbole können hier nicht verwendet werden. Versuche, sie zu entfernen.';

  @override
  String get dating_promptNeedsWords => 'Füge ein paar Wörter hinzu, nicht nur Emojis oder Symbole.';

  @override
  String get dating_verifyTitle => 'Bestätige, dass du es bist';

  @override
  String get dating_verifyBody => 'Ein kurzes Video-Selfie prüft, dass du ein echter Mensch bist, dass deine Fotos von dir sind und dass du über 18 bist. Das Video wird sofort gelöscht. Wir speichern nur, ob die Prüfung bestanden wurde.';

  @override
  String get dating_previewTitle => 'So sehen dich andere';

  @override
  String get dating_previewNever => 'Nie gezeigt: wen du gern kennenlernen würdest, dein genauer Standort, dein Geburtsdatum.';

  @override
  String get dating_previewUnavailable => 'Deine Vorschau kann gerade nicht angezeigt werden.';

  @override
  String get dating_tryAgain => 'Nochmal versuchen';

  @override
  String get dating_nameLabel => 'Vorname';

  @override
  String get dating_nameHelper => 'Nutze deinen Vornamen oder so, wie Freunde dich nennen.';

  @override
  String get dating_nameInvalid => 'Nutze 1 bis 30 Zeichen.';

  @override
  String get dating_save => 'Speichern';

  @override
  String get dating_editName => 'Vornamen bearbeiten';

  @override
  String get dating_editLooking => 'Bearbeiten, wonach du suchst';

  @override
  String get dating_editWhere => 'Bearbeiten, wo du bist';

  @override
  String get dating_editPrompts => 'Deine Antworten bearbeiten';

  @override
  String get dating_editChildren => 'Kinder bearbeiten';

  @override
  String get dating_editAbout => 'Bearbeiten, was du über dich zeigst';

  @override
  String get dating_editPhotos => 'Fotos bearbeiten';

  @override
  String get dating_pushDigest => 'Sag mir Bescheid über neue Vorschläge und Matches, höchstens einmal am Tag.';

  @override
  String get dating_pushTurnOn => 'Einschalten';

  @override
  String get dating_pushDigestOn => 'Wir sagen dir Bescheid über neue Vorschläge und Matches, höchstens einmal am Tag.';

  @override
  String get dating_pushMessages => 'Sag mir Bescheid, wenn mir jemand schreibt';

  @override
  String dating_cardHeading(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_cardMarriage => 'Sucht die Ehe';

  @override
  String get dating_cardMarriageSoon => 'Sucht die Ehe, in ein bis zwei Jahren';

  @override
  String get dating_cardMarriageFew => 'Sucht die Ehe, in ein paar Jahren';

  @override
  String get dating_cardMarriageNone => 'Sucht die Ehe, ohne festen Zeitpunkt';

  @override
  String get dating_cardCommitted => 'Sucht eine feste Beziehung';

  @override
  String get dating_cardCompanionship => 'Sucht Gesellschaft, in angenehmem Tempo';

  @override
  String get dating_cardNotSure => 'Noch nicht sicher';

  @override
  String get dating_cardHasChildren => 'Hat Kinder';

  @override
  String get dating_cardNoChildren => 'Keine Kinder';

  @override
  String get dating_cardWantsChildren => 'Wünscht sich Kinder';

  @override
  String get dating_cardNoWantChildren => 'Wünscht sich keine Kinder';

  @override
  String get dating_cardOpenChildren => 'Offen für Kinder';

  @override
  String get dating_cardPhotosLater => 'Fotos erscheinen, sobald ihr beide interessiert seid.';

  @override
  String get dating_cardShowPhotos => 'Fotos zeigen (etwa 1 MB)';

  @override
  String dating_cardPhoto(int n, int count) {
    return 'Foto $n von $count';
  }

  @override
  String get dating_readyTitle => 'Alles bereit';

  @override
  String dating_readyFirst(String date, String time) {
    return 'Deine ersten Vorschläge kommen $date um $time.';
  }

  @override
  String get dating_readyChangeTime => 'Uhrzeit ändern';

  @override
  String get dating_readyTimeTitle => 'Wähle eine Uhrzeit, zu der du ein paar ruhige Minuten hast.';

  @override
  String get dating_readyWhile => 'Während du wartest';

  @override
  String get dating_readyJournal => 'In dein Tagebuch schreiben';

  @override
  String get dating_readySharedQ => 'Nutzt noch jemand anderes dieses Telefon?';

  @override
  String get dating_readyLock => 'Dating mit deiner PIN sperren';

  @override
  String get dating_readyEveryOpen => 'Jedes Mal nach meiner PIN fragen, wenn Attune geöffnet wird';

  @override
  String get dating_done => 'Fertig';

  @override
  String get dating_readyGates => 'Wir müssen noch prüfen, dass du es bist, bevor die Vorschläge beginnen.';

  @override
  String get dating_editFaith => 'Glauben bearbeiten';

  @override
  String get dating_editMarital => 'Familienstand bearbeiten';

  @override
  String dating_cardPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos',
      one: '1 Foto',
    );
    return '$_temp0';
  }

  @override
  String get dating_settingsTime => 'Uhrzeit der Vorschläge';

  @override
  String get dating_settingsWho => 'Wen ich kennenlernen möchte';

  @override
  String get dating_settingsAges => 'Alter';

  @override
  String dating_settingsAgesValue(int min, int max) {
    return '$min bis $max';
  }

  @override
  String get dating_settingsHowFar => 'Wie weit';

  @override
  String get dating_settingsPhotosAfter => 'Fotos nach gegenseitigem Interesse';

  @override
  String get dating_settingsDataSaver => 'Datensparmodus';

  @override
  String get dating_settingsDataSaverSub => 'Fotos nur zeigen, wenn ich tippe';

  @override
  String get dating_settingsNotifications => 'Benachrichtigungen';

  @override
  String get dating_settingsPause => 'Dating pausieren';

  @override
  String get dating_pausedLine => 'Dating ist pausiert. Niemand Neues sieht dich, und deine Unterhaltungen bleiben offen.';

  @override
  String get dating_settingsResume => 'Dating fortsetzen';

  @override
  String get dating_settingsLeave => 'Dating verlassen und meine Daten löschen';

  @override
  String get dating_leaveTitle => 'Dating verlassen?';

  @override
  String get dating_leaveNow => 'Sofort gelöscht: dein Dating-Profil, deine Fotos, deine Antworten, wen du gern kennenlernen würdest, deine Angaben zu Geschlecht und Glauben, deine Einstellungen und deine privaten Notizen.';

  @override
  String get dating_leave30 => '30 Tage lang aufbewahrt, dann gelöscht: deine Unterhaltungen, damit ihr beide weiterhin ein Problem melden könnt.';

  @override
  String get dating_leaveSafety => 'Aus Sicherheitsgründen bis zu 2 Jahre aufbewahrt, nur wenn dein Konto eingeschränkt ist oder du jemanden blockiert hast: ein aus deiner Telefonnummer erzeugter Code, nie die Nummer selbst.';

  @override
  String get dating_leaveRecord => 'Als Nachweis aufbewahrt: wann du den Bedingungen von Dating zugestimmt hast und wann du gegangen bist.';

  @override
  String get dating_leaveKeepList => 'Meine Liste „Nie vorschlagen“ behalten, falls ich zurückkomme. Sie enthält Codes, keine Nummern.';

  @override
  String get dating_leaveConfirm => 'Verlassen und löschen';

  @override
  String get dating_leavePause => 'Stattdessen pausieren';

  @override
  String get dating_leftDone => 'Du hast Dating verlassen. Du kannst es jederzeit wieder einrichten.';

  @override
  String get dating_leftSuspended => 'Du hast Dating verlassen.';

  @override
  String dating_photoRemoveQ(int n) {
    return 'Foto $n entfernen?';
  }

  @override
  String get dating_photoRemoveBody => 'Es wird sofort gelöscht. Ein Foto, das du später hinzufügst, wird erneut geprüft, bevor es jemand sieht.';

  @override
  String get dating_photoKeep => 'Behalten';

  @override
  String get dating_verifyStatusLink => 'Status ansehen';

  @override
  String get dating_sectionPausedVerification => 'Dating ist pausiert, bis du erneut bestätigst, dass du es bist.';

  @override
  String get dating_capturePromptCloser => 'Halte das Telefon etwas näher';

  @override
  String get dating_capturePromptHold => 'Halte still';

  @override
  String get dating_capturePromptDone => 'Fertig';

  @override
  String get dating_capturePracticeTitle => 'Probeprüfung';

  @override
  String get dating_capturePracticeBody => 'Das ist eine Probeprüfung zum Testen. Nichts wird aufgezeichnet. Wähle, was die Prüfung antworten soll.';

  @override
  String get dating_captureCancel => 'Abbrechen';

  @override
  String get dating_verifyTip1 => 'Dreh dich zu einem Fenster oder einer Lampe, nicht von ihr weg.';

  @override
  String get dating_verifyTip2 => 'Nimm die Sonnenbrille ab. Eine Brille ist in Ordnung, wenn sie nicht spiegelt.';

  @override
  String get dating_verifyTip3 => 'Halte das Telefon auf Augenhöhe.';

  @override
  String get dating_verifyLightWarning => 'Bei dieser Prüfung blinken Farben auf deinem Bildschirm. Wenn dich blinkende Lichter beeinträchtigen, wähle „Anders prüfen“.';

  @override
  String get dating_verifyConsent => 'Ich stimme zu, dass Attune und sein Verifizierungspartner mein Gesicht nutzen dürfen, um mein Alter zu prüfen und meine Fotos abzugleichen. Nach der Prüfung wird nichts gespeichert.';

  @override
  String get dating_verifyStart => 'Videoprüfung starten';

  @override
  String get dating_verifyAnotherWay => 'Anders prüfen';

  @override
  String get dating_verifyAnotherBody => 'Du kannst mit deinem Ausweis prüfen. Oder ein Mensch sieht sich zwei kurze Fotos an, um zu prüfen, dass du es bist (das bestätigt dein Alter nicht).';

  @override
  String get dating_verifyUseId => 'Mit meinem Ausweis prüfen';

  @override
  String get dating_verifyAskPerson => 'Einen Menschen prüfen lassen';

  @override
  String get dating_verifyResume => 'Machen wir dort weiter, wo du aufgehört hast.';

  @override
  String get dating_verifyVerified => 'Du bist verifiziert.';

  @override
  String get dating_verifyRetry => 'Das hat nicht geklappt. Versuchen wir es noch einmal.';

  @override
  String get dating_verifyStillNotWorking => 'Klappt es immer noch nicht? Du kannst anders prüfen.';

  @override
  String get dating_verifyUnder25 => 'Wir konnten dein Alter aus dem Video nicht bestätigen. Das ist bei Menschen unter 25 häufig. Prüfen wir stattdessen mit deinem Ausweis.';

  @override
  String get dating_verifyUncertain => 'Das Video konnte dein Alter dieses Mal nicht bestätigen. Prüfen wir stattdessen mit deinem Ausweis.';

  @override
  String dating_verifyPhotoMismatch(int n) {
    return 'Foto $n sieht nicht aus wie das Video. Ändere dieses Foto oder lass einen Menschen es prüfen.';
  }

  @override
  String get dating_verifyChangePhoto => 'Dieses Foto ändern';

  @override
  String get dating_verifyWhichId => 'Welchen Ausweis hast du?';

  @override
  String get dating_verifyIdThanks => 'Danke. Die meisten Prüfungen sind in ein paar Minuten fertig. Manche brauchen einen Menschen, das dauert bis zu 24 Stunden.';

  @override
  String get dating_verifyCheckAgain => 'Erneut prüfen';

  @override
  String get dating_verifyDobMismatch => 'Das Geburtsdatum auf deinem Ausweis stimmt nicht mit dem überein, das du uns genannt hast. Ein Mensch prüft das innerhalb von 24 Stunden.';

  @override
  String get dating_verifyAgeNotConfirmed => 'Wir konnten dein Alter nicht bestätigen, deshalb ist Dating für dieses Konto nicht verfügbar. Wenn du glaubst, dass das falsch ist, kontaktiere den Support.';

  @override
  String get dating_verifyFarBelow => 'Wir müssen ein paar Dinge in deinem Konto prüfen. Kontaktiere den Support, wenn du Fragen hast.';

  @override
  String get dating_verifyWaiting => 'Ein Mensch prüft gerade. Das dauert meist weniger als einen Tag. Wir zeigen das Ergebnis hier.';

  @override
  String get dating_verifyNetwork => 'Das ist nicht durchgegangen. Versuche es noch einmal.';

  @override
  String get dating_verifyTryAgain => 'Nochmal versuchen';

  @override
  String get dating_verifyUnavailable => 'Die Prüfung ist gerade nicht verfügbar. Versuche es später noch einmal.';

  @override
  String get dating_verifyPhotosFirst => 'Füge zuerst zwei Fotos hinzu und bestätige dann, dass du es bist.';

  @override
  String get dating_humanTitle => 'Mach zwei kurze Fotos';

  @override
  String get dating_humanBody => 'Mach jedes Foto mit deiner Kamera. Ein Mensch prüft, dass die Fotos von dir sind, und die Fotos werden nach der Prüfung gelöscht.';

  @override
  String dating_humanTake(int n) {
    return 'Foto $n aufnehmen';
  }

  @override
  String dating_humanPhotoLabel(int n, String state) {
    return 'Foto $n von 2, $state';
  }

  @override
  String get dating_humanDone => 'Fertig';

  @override
  String get dating_humanToDo => 'noch nicht aufgenommen';

  @override
  String get dating_humanSend => 'Zur Prüfung senden';

  @override
  String get dating_humanPhotoFailed => 'Dieses Foto ist nicht durchgegangen. Nimm es noch einmal auf.';

  @override
  String get dating_gestureThreeFingers => 'Halte drei Finger neben dein Gesicht';

  @override
  String get dating_gestureLeftEar => 'Berühre dein linkes Ohr';

  @override
  String get dating_gestureThumbsUp => 'Zeige einen Daumen nach oben';

  @override
  String get dating_id_ghana_card => 'Ghana Card';

  @override
  String get dating_id_passport => 'Reisepass';

  @override
  String get dating_id_uk_driving_licence => 'Britischer Führerschein im Kartenformat mit Foto';

  @override
  String get dating_verifyRateLimited => 'Du hast viele Prüfungen gestartet. Versuche es später noch einmal.';

  @override
  String get dating_verifyStillChecking => 'Wir prüfen dein Video noch. Prüfe in einem Moment erneut.';

  @override
  String get dating_verifyAskedForId => 'Ein Mensch hat darum gebeten, deinen Ausweis zu sehen. Prüfe als Nächstes mit deinem Ausweis.';

  @override
  String get dating_verifyFixDob => 'Mein Geburtsdatum ändern';

  @override
  String get dating_verifyOpenPhotos => 'Zu meinen Fotos';

  @override
  String get dating_sectionVerifyingNeutral => 'Wir prüfen, dass du es bist. Das dauert meist weniger als einen Tag.';

  @override
  String get dating_verifyAgeConfirmed => 'Dein Alter ist bestätigt. Jetzt prüfen wir, dass du es bist: mit einem kurzen Video, oder ein Mensch sieht sich zwei kurze Fotos an.';

  @override
  String get dating_verifyConsentAgain => 'Setze das Häkchen, um der Prüfung zuzustimmen, und starte dann erneut.';

  @override
  String get dating_verifyLightWarningPerson => 'Bei dieser Prüfung blinken Farben auf deinem Bildschirm. Wenn dich blinkende Lichter beeinträchtigen, lass stattdessen einen Menschen prüfen.';

  @override
  String get dating_reverifyBody => 'Willkommen zurück. Bevor wir Dating auf diesem Telefon zeigen, mach bitte eine kurze Videoprüfung. So bleiben deine Unterhaltungen deine.';

  @override
  String get dating_reverifyRestart => 'Du hast die Einrichtung von Dating auf einem anderen Telefon begonnen. Um deine Antworten privat zu halten, beginne hier noch einmal von vorn.';

  @override
  String get dating_startAgain => 'Neu beginnen';

  @override
  String get dating_reverifyRestartKeeps => 'Deine Liste „Nie vorschlagen“ bleibt erhalten. Du kannst sie unter „Dating verlassen und meine Daten löschen“ löschen.';

  @override
  String get dating_reverifyRestartWhy => 'Das kann auch auf demselben Telefon nach einem Problem mit dem Telefon oder der App passieren.';

  @override
  String get dating_deviceUnavailable => 'Wir können dieses Telefon gerade nicht prüfen. Schließe Attune und öffne es erneut. Wenn das weiter passiert, kontaktiere den Support.';

  @override
  String get dating_reverifyPhotosElsewhere => 'Für diese Prüfung braucht es zwei genehmigte Fotos. Du kannst deine Fotos auf einem Telefon ändern, auf dem du Dating schon nutzt, oder Dating verlassen und deine Daten löschen.';

  @override
  String dating_neverIntroduceKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen von früher bleiben geschützt. Um sie zu entfernen, verlasse Dating und lösche deine Daten.',
      one: '1 Person von früher bleibt geschützt. Um diesen Schutz aufzuheben, verlasse Dating und lösche deine Daten.',
    );
    return '$_temp0';
  }

  @override
  String get dating_verifyResultPending => 'Wir prüfen noch. Prüfe in einem Moment erneut.';

  @override
  String get dating_humanCameraDenied => 'Attune braucht deine Kamera für diese Fotos. Tippe auf „Foto aufnehmen“ und wähle „Erlauben“, oder erlaube die Kamera in den Einstellungen deines Telefons.';

  @override
  String get dating_humanCameraBlocked => 'Attune kann deine Kamera gerade nicht nutzen. Um diese Fotos aufzunehmen, erlaube die Kamera für Attune in den Einstellungen deines Telefons.';

  @override
  String get dating_openSettings => 'Einstellungen öffnen';

  @override
  String get dating_verifySessionElsewhere => 'Auf einem anderen Telefon läuft schon eine Prüfung. Schließe sie dort ab oder versuche es später noch einmal.';

  @override
  String get dating_cardWhyTitle => 'Warum euch einander vorgeschlagen wurde';

  @override
  String get dating_cardChemistry => 'Attune kann Chemie nicht vorhersagen; sich zu treffen ist der Weg, es herauszufinden.';

  @override
  String get dating_reasonMarriageSoon => 'Ihr habt beide Ehe gesagt, in ein bis zwei Jahren.';

  @override
  String get dating_reasonMarriageFew => 'Ihr habt beide Ehe gesagt, in ein paar Jahren.';

  @override
  String get dating_reasonMarriageNone => 'Ihr habt beide Ehe gesagt, ohne festen Zeitpunkt.';

  @override
  String get dating_reasonSameMarriage => 'Ihr sucht beide die Ehe.';

  @override
  String get dating_reasonSameCommitted => 'Ihr sucht beide eine feste Beziehung.';

  @override
  String get dating_reasonSameCompanionship => 'Ihr sucht beide Gesellschaft, in angenehmem Tempo.';

  @override
  String get dating_reasonSameNotSure => 'Ihr findet beide noch heraus, wonach ihr sucht.';

  @override
  String get dating_reasonCompatible => 'Ihr wollt beide etwas Festes.';

  @override
  String get dating_reasonChildrenYes => 'Ihr wünscht euch beide Kinder.';

  @override
  String get dating_reasonChildrenNo => 'Keiner von euch wünscht sich Kinder.';

  @override
  String get dating_reasonChildrenHave => 'Ihr habt beide Kinder.';

  @override
  String dating_reasonSameFaith(String faith) {
    return 'Ihr teilt beide denselben Glauben: $faith.';
  }

  @override
  String get dating_reasonFaithMatters => 'Glaube ist euch beiden sehr wichtig.';

  @override
  String get dating_reasonFamilyEarly => 'Ihr wollt beide, dass die Familie früh eingebunden wird.';

  @override
  String get dating_reasonFamilyWhenSerious => 'Ihr wollt beide, dass die Familie eingebunden wird, sobald es ernst wird.';

  @override
  String get dating_reasonFamilyOwn => 'Ihr würdet beide die Entscheidung zuerst selbst treffen.';

  @override
  String dating_reasonSamePlace(String place) {
    return 'Ihr seid beide in $place.';
  }

  @override
  String get dating_reasonAcrossBorders => 'Ihr seid beide offen dafür, euch über Grenzen hinweg zu treffen.';

  @override
  String get dating_todayTitle => 'Heute';

  @override
  String dating_todayBeforeDrop(String time) {
    return 'Deine Vorschläge kommen um $time.';
  }

  @override
  String dating_todayEmpty(String region) {
    return 'Heute passt niemand gut. Attune ist in $region noch klein. Wir schlagen dir jemanden vor, sobald es gut passt.';
  }

  @override
  String get dating_todayEmptyNoRegion => 'Heute passt niemand gut. Wir schlagen dir jemanden vor, sobald es gut passt.';

  @override
  String get dating_todayQueueFull => 'Du hast Vorschläge, die warten. Neue kommen, nachdem du diese angesehen hast.';

  @override
  String get dating_todayPausedChats => 'Du hast 3 laufende Unterhaltungen. Neue Vorschläge beginnen wieder, wenn eine endet oder ihr euch trefft.';

  @override
  String get dating_todayWaiting => 'Wartet noch auf dich';

  @override
  String get dating_todayWiden => 'Meinen Kreis erweitern';

  @override
  String dating_widenAges(int min, int max) {
    return 'Alter: $min–$max';
  }

  @override
  String dating_widenHowFar(String scope) {
    return 'Wie weit: $scope';
  }

  @override
  String get dating_widenCountry => 'Überall in meinem Land';

  @override
  String get dating_cardInterested => 'Interessiert';

  @override
  String get dating_cardNotForMe => 'Nichts für mich';

  @override
  String dating_cardNoted(String name) {
    return 'Notiert. Wenn $name auch interessiert ist, seht ihr es beide hier.';
  }

  @override
  String get dating_cardNotForMeDone => 'Nichts für mich.';

  @override
  String get dating_cardGone => 'Das ist nicht mehr verfügbar.';

  @override
  String get dating_familyQuestion => 'Noch eine Frage, wenn du magst: Wie sehr soll die Familie eingebunden sein?';

  @override
  String get dating_familyEarly => 'Früh eingebunden';

  @override
  String get dating_familyWhenSerious => 'Eingebunden, sobald es ernst wird';

  @override
  String get dating_familyOwn => 'Zuerst unsere Entscheidung';

  @override
  String get dating_familySkip => 'Überspringen';

  @override
  String dating_quietNote(String region) {
    return 'In $region ist es gerade ruhig. Es kann helfen, Alter oder Gebiet zu erweitern, oder du pausierst und kommst später wieder.';
  }

  @override
  String dating_momentTitle(String name) {
    return 'Du und $name, ihr seid beide interessiert.';
  }

  @override
  String get dating_momentBody => 'Es eilt nicht. Sag Hallo, wenn du bereit bist.';

  @override
  String get dating_momentSayHello => 'Hallo sagen';

  @override
  String get dating_momentLater => 'Später';

  @override
  String get dating_sectionOpenToday => 'Heute öffnen';

  @override
  String get dating_quietNoteNoRegion => 'Gerade ist es ruhig. Es kann helfen, Alter oder Gebiet zu erweitern, oder du pausierst und kommst später wieder.';

  @override
  String get dating_todayLaterNoTime => 'Deine nächsten Vorschläge kommen zu der Uhrzeit, die du gewählt hast.';

  @override
  String get dating_todayNothingNew => 'Gerade nichts Neues.';

  @override
  String get dating_cardNotedNoName => 'Notiert. Wenn es auf Gegenseitigkeit beruht, seht ihr es beide hier.';

  @override
  String get dating_momentTitleNoName => 'Ihr seid beide interessiert.';

  @override
  String get dating_cardMore => 'Mehr';

  @override
  String dating_cardMoreLabel(String name) {
    return 'Mehr zu $name';
  }

  @override
  String get dating_cardBlock => 'Blockieren';

  @override
  String dating_blockRow(String name) {
    return '$name blockieren';
  }

  @override
  String dating_blockTitle(String name) {
    return '$name blockieren?';
  }

  @override
  String dating_blockBody(String name) {
    return '$name erfährt es nicht. Dir wird $name nicht noch einmal vorgeschlagen, auch wenn $name ein neues Konto mit derselben Nummer erstellt.';
  }

  @override
  String get dating_blockCancel => 'Abbrechen';

  @override
  String dating_blockDone(String name) {
    return 'Du hast $name blockiert. $name erfährt es nicht, und dir wird $name nicht noch einmal vorgeschlagen.';
  }

  @override
  String get dating_cardMoreNoName => 'Weitere Optionen';

  @override
  String get dating_blockRowNoName => 'Diese Person blockieren';

  @override
  String get dating_blockTitleNoName => 'Diese Person blockieren?';

  @override
  String get dating_blockBodyNoName => 'Diese Person erfährt es nicht. Dir wird sie nicht noch einmal vorgeschlagen, auch wenn sie ein neues Konto mit derselben Nummer erstellt.';

  @override
  String get dating_blockDoneNoName => 'Du hast diese Person blockiert. Sie erfährt es nicht, und dir wird sie nicht noch einmal vorgeschlagen.';

  @override
  String get dating_neverTitle => 'Mir diese Nummern nie vorschlagen';

  @override
  String get dating_neverBody => 'Füge eine Telefonnummer hinzu, und Attune schlägt dir die Person, die sie nutzt, nie vor, weder jetzt noch später. Sie erfährt es nie.';

  @override
  String get dating_neverCode => 'Wir speichern einen aus der Nummer erzeugten Code, nicht die Nummer selbst.';

  @override
  String get dating_neverNumber => 'Telefonnummer';

  @override
  String dating_neverCountryCode(String code) {
    return 'Ländervorwahl $code';
  }

  @override
  String get dating_neverLabel => 'Ein Name, den nur du siehst (optional)';

  @override
  String get dating_neverAdd => 'Hinzufügen';

  @override
  String get dating_neverAdded => 'Hinzugefügt.';

  @override
  String dating_neverRow(String label, String digits) {
    return '$label · endet auf $digits';
  }

  @override
  String dating_neverRowNoLabel(String digits) {
    return 'Endet auf $digits';
  }

  @override
  String get dating_neverRemove => 'Entfernen';

  @override
  String dating_neverRemoveLabel(String row) {
    return '$row entfernen';
  }

  @override
  String get dating_neverCheckNumber => 'Prüfe die Nummer und versuche es noch einmal.';

  @override
  String get dating_neverCheckLabel => 'Nutze bis zu 20 Buchstaben, ohne Zahlen.';

  @override
  String get dating_neverLimit => 'Du kannst bis zu 50 Nummern hinzufügen.';

  @override
  String dating_neverRowSpoken(String label, String digits) {
    return '$label, endet auf $digits';
  }

  @override
  String get dating_neverRemoveTitle => 'Diese Nummer entfernen?';

  @override
  String get dating_neverRemoveBody => 'Dir könnte diese Person wieder vorgeschlagen werden.';

  @override
  String get dating_neverKeep => 'Behalten';

  @override
  String get dating_neverNotNow => 'Nummern können gerade nicht hinzugefügt werden.';

  @override
  String get dating_neverCountryTitle => 'Ländervorwahl';

  @override
  String get dating_neverCountrySearch => 'Nach Land oder Vorwahl suchen';

  @override
  String get dating_neverCountryNone => 'Kein Land gefunden.';

  @override
  String get dating_abroadTitle => 'Andere Länder';

  @override
  String get dating_abroadCard => 'Betrug beginnt oft mit jemandem im Ausland: einem Soldaten, einem Arbeiter auf einer Bohrinsel, einem Krypto-„Mentor“. Schicke nie Geld an jemanden, den du nicht getroffen hast. Vorschläge über Grenzen hinweg gibt es nur mit verifizierten Menschen, deren Konten mindestens 14 Tage alt sind.';

  @override
  String dating_abroadTurnOn(String country) {
    return 'Für $country einschalten';
  }

  @override
  String get dating_abroadNotNow => 'Nicht jetzt';

  @override
  String get dating_abroadNone => 'Dir steht noch kein anderes Land offen.';

  @override
  String get dating_abroadAllOff => 'Alle anderen Länder ausschalten';

  @override
  String get dating_abroadAllOffTitle => 'Alle anderen Länder ausschalten?';

  @override
  String get dating_abroadAllOffBody => 'Dir werden nur Menschen aus deinem eigenen Land vorgeschlagen. Um ein Land wieder einzuschalten, nutze ein Telefon, dem Dating vertraut.';

  @override
  String get dating_abroadAllOffKeep => 'Behalten';

  @override
  String get dating_abroadAllOffConfirm => 'Ausschalten';

  @override
  String get dating_abroadAllOffDone => 'Fertig. Vorschläge bleiben in deinem eigenen Land.';

  @override
  String dating_neverRemoveTitleNamed(String label, String digits) {
    return '$label, endet auf $digits, entfernen?';
  }

  @override
  String dating_neverRemoveTitleNoName(String digits) {
    return 'Die Nummer, die auf $digits endet, entfernen?';
  }

  @override
  String get dating_abroadAllOffBodyNotYet => 'Dir werden nur Menschen aus deinem eigenen Land vorgeschlagen. Du kannst ein Land wieder einschalten, sobald du verifiziert bist und dein Konto 14 Tage alt ist.';

  @override
  String get dating_chatsTitle => 'Unterhaltungen';

  @override
  String get dating_chatsEmpty => 'Wenn du und jemand beide interessiert seid, erscheint eure Unterhaltung hier.';

  @override
  String get dating_chatsEnded => 'In den letzten 30 Tagen beendet';

  @override
  String get dating_chatsNoMessage => 'Noch keine Nachrichten.';

  @override
  String dating_chatsYouSaid(String text) {
    return 'Du: $text';
  }

  @override
  String get dating_chatsNew => 'neue Nachricht';

  @override
  String dating_chatTitle(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_chatTitleNoName => 'Dein Match';

  @override
  String get dating_chatSafety => 'Sicherheit';

  @override
  String get dating_chatSafetyLabel => 'Sicherheitsoptionen für diese Unterhaltung';

  @override
  String get dating_chatSafetyUnmatch => 'Match auflösen';

  @override
  String get dating_chatSafetyResources => 'Sicherheitsangebote';

  @override
  String get dating_chatComposerHint => 'Nachricht schreiben';

  @override
  String get dating_chatSend => 'Senden';

  @override
  String get dating_chatSending => 'Wird gesendet …';

  @override
  String get dating_chatNotSent => 'Nicht gesendet. Tippe, um es noch einmal zu versuchen.';

  @override
  String get dating_chatOffline => 'Du bist offline. Deine Nachricht ist noch da; sende sie, wenn du wieder online bist.';

  @override
  String get dating_chatYou => 'Du';

  @override
  String get dating_chatThem => 'Dein Match';

  @override
  String get dating_chatMaskedLabel => 'verborgene Kontaktangabe';

  @override
  String get dating_chatMaskedTitle => 'Vorerst verborgen';

  @override
  String get dating_chatMaskedExplain => 'Verborgen, bis ihr beide auf „Kontakte tauschen“ tippt. So bleibt deine Nummer privat, während ihr euch kennenlernt.';

  @override
  String get dating_chatOk => 'OK';

  @override
  String get dating_chatLoadOlder => 'Frühere Nachrichten zeigen';

  @override
  String get dating_chatEnded => 'Diese Unterhaltung ist beendet.';

  @override
  String get dating_chatRestricted => 'Du kannst gerade keine Nachrichten senden.';

  @override
  String get dating_chatSwap => 'Kontakte tauschen';

  @override
  String dating_chatSwapFrom(String when) {
    return 'Kontakte tauschen (ab $when)';
  }

  @override
  String get dating_chatSwapSheetBody => 'Wenn ihr beide auf „Tauschen“ tippt, sind Telefonnummern, E-Mail-Adressen und Benutzernamen in diesem Chat nicht mehr verborgen. Das lässt sich nicht rückgängig machen, sobald ihr beide getauscht habt.';

  @override
  String get dating_chatSwapCard => 'Auf WhatsApp kann Attune im Chat nicht helfen. Sextortion beginnt oft mit einem Videoanruf.';

  @override
  String get dating_chatSwapConfirm => 'Tauschen';

  @override
  String get dating_chatSwapNotYet => 'Noch nicht';

  @override
  String dating_chatSwapOffered(String name) {
    return 'Du hast angeboten, Kontakte zu tauschen. $name hat noch nicht zugestimmt.';
  }

  @override
  String get dating_chatSwapOfferedNoName => 'Du hast angeboten, Kontakte zu tauschen. Dein Match hat noch nicht zugestimmt.';

  @override
  String get dating_chatSwapCancel => 'Abbrechen';

  @override
  String dating_chatSwapTheirs(String name) {
    return '$name hat angeboten, Kontakte zu tauschen.';
  }

  @override
  String get dating_chatSwapTheirsNoName => 'Dein Match hat angeboten, Kontakte zu tauschen.';

  @override
  String get dating_chatSwapDone => 'Die Kontakte sind jetzt sichtbar.';

  @override
  String dating_unmatchTitle(String name) {
    return 'Match mit $name auflösen?';
  }

  @override
  String dating_unmatchBody(String name) {
    return 'Dir wird $name nicht noch einmal vorgeschlagen. $name sieht, dass die Unterhaltung beendet ist.';
  }

  @override
  String get dating_unmatchTitleNoName => 'Match mit dieser Person auflösen?';

  @override
  String get dating_unmatchBodyNoName => 'Dir wird diese Person nicht noch einmal vorgeschlagen. Sie sieht, dass die Unterhaltung beendet ist.';

  @override
  String get dating_unmatchConfirm => 'Match auflösen';

  @override
  String get dating_chatPaused => 'Nachrichten sind vorerst pausiert. Versuche es später noch einmal.';

  @override
  String get dating_chatNotSentFinal => 'Nicht gesendet.';

  @override
  String dating_chatCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get dating_chatTooLong => 'Diese Nachricht ist länger als 1.000 Zeichen. Kürze sie, um sie zu senden.';

  @override
  String dating_safetySexualPressure(String name) {
    return 'Nachrichten wie diese können sich wie Druck anfühlen. Du musst nicht antworten. Du kannst $name jederzeit blockieren oder melden.';
  }

  @override
  String dating_safetyHarassment(String name) {
    return 'Niemand sollte so mit dir reden. Du kannst $name blockieren oder melden.';
  }

  @override
  String get dating_safetyContactMigration => 'Es ist sicherer, hier weiterzureden, bis ihr euch getroffen habt. Deine Nummer bleibt verborgen, bis ihr beide auf „Kontakte tauschen“ tippt.';

  @override
  String get dating_safetyMeetPrivate => 'Wähle für ein erstes Treffen einen öffentlichen Ort und komm allein hin und allein wieder weg. Wer zu dir passt, wird das verstehen.';

  @override
  String dating_safetyThreat(String number) {
    return 'Wenn dich jemand bedroht, geht deine Sicherheit vor. Bewahre die Nachrichten auf und melde es hier. Wenn du gerade in Gefahr bist, ruf $number an.';
  }

  @override
  String get dating_safetyThreatNoNumber => 'Wenn dich jemand bedroht, geht deine Sicherheit vor. Bewahre die Nachrichten auf und melde es hier. Wenn du gerade in Gefahr bist, ruf die örtliche Notrufnummer an.';

  @override
  String get dating_safetyFinancial => 'Früh nach Geld zu fragen ist das häufigste Betrugsmuster. Du schuldest niemandem Geld, Guthaben oder Mobile Money, um dich zu treffen. Schicke nie Geld an jemanden, den du nicht getroffen hast.';

  @override
  String dating_safetySextortion(String resource) {
    return 'Wenn jemand droht, Bilder oder Videos von dir zu verbreiten: Zahle nicht, bewahre die Nachrichten auf und melde es hier. Du kannst auch $resource kontaktieren. Das ist nicht deine Schuld.';
  }

  @override
  String get dating_safetySextortionNoResource => 'Wenn jemand droht, Bilder oder Videos von dir zu verbreiten: Zahle nicht, bewahre die Nachrichten auf und melde es hier. Unter „Sicherheitsangebote“ findest du Menschen, die helfen können. Das ist nicht deine Schuld.';

  @override
  String get dating_safetyChildAccess => 'Fragen nach den Kindern von jemandem können so früh ein Warnzeichen sein. Du musst nichts über deine Kinder preisgeben.';

  @override
  String get dating_safetyDismiss => 'Ausblenden';

  @override
  String get dating_cardThisPerson => 'diese Person';

  @override
  String get dating_guidedTitle => 'Mit einer Frage beginnen?';

  @override
  String get dating_guidedAnswer => 'Antworten';

  @override
  String get dating_guidedSkip => 'Diese überspringen';

  @override
  String dating_guidedWaiting(String name) {
    return '$name sieht deine Antwort, sobald $name auch geantwortet hat.';
  }

  @override
  String dating_guidedTip(String name) {
    return 'Tipp: Frag nach etwas, das $name gesagt hat.';
  }

  @override
  String get dating_guided_good_saturday => 'Wie sieht für dich ein guter Samstag aus?';

  @override
  String get dating_guided_food_every_week => 'Welches Essen könntest du jede Woche essen?';

  @override
  String get dating_guided_looking_forward => 'Worauf freust du dich in diesem Monat?';

  @override
  String get dating_guided_proud_of => 'Worauf bist du stolz, wonach die Leute meist nicht fragen?';

  @override
  String get dating_guided_laugh_with => 'Mit wem lachst du am meisten?';

  @override
  String get dating_guided_where_you_grew_up => 'Was hast du von dem Ort gelernt, an dem du aufgewachsen bist?';

  @override
  String get dating_guided_good_relationship => 'Wie sieht für dich eine gute Beziehung im Alltag aus?';

  @override
  String get dating_guided_time_with_family => 'Wie verbringst du gern Zeit mit der Familie?';

  @override
  String get dating_guided_before_first_meeting => 'Was sollte jemand vor einem ersten Treffen über dich wissen?';

  @override
  String get dating_timeboxDay7 => 'Ein erstes Treffen planen?';

  @override
  String get dating_timeboxNotYet => 'Noch nicht';

  @override
  String get dating_timeboxDay21 => 'Weiter chatten oder freundlich beenden?';

  @override
  String get dating_timeboxKeep => 'Weiter chatten';

  @override
  String get dating_closeKindly => 'Freundlich beenden';

  @override
  String get dating_closeKindlyTitle => 'Das senden und die Unterhaltung beenden?';

  @override
  String get dating_closeKindlyMessage => 'Danke für das Gespräch mit mir. Ich glaube nicht, dass wir zusammenpassen, und wünsche dir alles Gute.';

  @override
  String get dating_closeKindlySend => 'Senden und beenden';

  @override
  String get dating_weMet => 'Wir haben uns getroffen';

  @override
  String get dating_weMetNoted => 'Notiert, dass ihr euch getroffen habt.';

  @override
  String get dating_guidedWaitingNoName => 'Deine Antwort erscheint, sobald ihr beide geantwortet habt.';

  @override
  String get dating_planTitle => 'Ein Treffen planen';

  @override
  String get dating_planCheck1 => 'Triff dich an einem öffentlichen Ort, den ihr beide kennt.';

  @override
  String get dating_planCheck2 => 'Komm allein hin und allein wieder weg.';

  @override
  String get dating_planCheck3 => 'Sag jemandem, dem du vertraust, wo du sein wirst.';

  @override
  String get dating_planCheck4 => 'Chatte hier weiter, bis du dir sicher bist.';

  @override
  String get dating_planCheck5 => 'Schicke nie Geld an jemanden, den du nicht getroffen hast.';

  @override
  String get dating_planWhen => 'Wann?';

  @override
  String get dating_planPickWhen => 'Datum und Uhrzeit wählen';

  @override
  String get dating_planWhere => 'Wo?';

  @override
  String get dating_planWhereHint => 'Ein öffentlicher Ort, den ihr beide kennt';

  @override
  String get dating_planShare => 'Meinen Plan teilen';

  @override
  String get dating_planSms => 'Als SMS senden';

  @override
  String dating_planShareText(String date, String time, String place, String checkin) {
    return 'Ich treffe mich am $date um $time bei $place mit jemandem von Attune. Ich melde mich bis $checkin.';
  }

  @override
  String get dating_planCheckOnMe => 'Bei mir nachfragen';

  @override
  String dating_planCheckinSet(String day, String time) {
    return 'Attune fragt am $day um $time bei dir nach.';
  }

  @override
  String get dating_planCheckinNoPush => 'Attune kann diesem Telefon keine Benachrichtigungen senden, deshalb erreicht dich die Nachfrage hier nicht. Nutze „Meinen Plan teilen“, um jemandem zu sagen, dem du vertraust.';

  @override
  String get dating_planCheckOnMeOffline => '„Bei mir nachfragen“ braucht eine Verbindung.';

  @override
  String get dating_planCheckinUnknown => 'Attune konnte nicht prüfen, ob eine Nachfrage eingerichtet ist. Du kannst trotzdem eine abbrechen.';

  @override
  String get dating_planCheckinCancel => 'Nachfrage abbrechen';

  @override
  String get dating_planCheckinInvalid => 'Wähle eine Treffzeit, die noch bevorsteht, innerhalb der nächsten Woche.';

  @override
  String get dating_checkinTitle => 'Wie war es?';

  @override
  String get dating_checkinOk => 'Mir geht es gut';

  @override
  String get dating_checkinHelp => 'Hilfe holen';

  @override
  String get dating_checkinNotNow => 'Nicht jetzt';

  @override
  String get dating_checkinHelpTitle => 'Notrufnummern anzeigen?';

  @override
  String get dating_checkinHelpShow => 'Anzeigen';

  @override
  String get dating_checkinMessageSomeone => 'Jemandem schreiben, dem du vertraust';

  @override
  String dating_checkinHelpText(String place) {
    return 'Ich brauche Hilfe. Ich bin bei $place. Bitte ruf mich an.';
  }

  @override
  String get dating_checkinHelpTextNoPlace => 'Ich brauche Hilfe. Bitte ruf mich an.';

  @override
  String get dating_guidedAnswerHint => 'Schreib deine Antwort';

  @override
  String dating_reportTitle(String name) {
    return '$name melden';
  }

  @override
  String get dating_reportTitleNoName => 'Diese Person melden';

  @override
  String get dating_report => 'Melden';

  @override
  String get dating_reportWhat => 'Was ist passiert?';

  @override
  String get dating_reportUnderage => 'Die Person ist vielleicht unter 18';

  @override
  String get dating_reportCsam => 'Sexuelle Inhalte mit einem Kind';

  @override
  String get dating_reportChildSafety => 'Hat nach Kindern oder nach Zugang zu Kindern gefragt';

  @override
  String get dating_reportThreatToLife => 'Hat gedroht, jemanden zu töten oder schwer zu verletzen';

  @override
  String get dating_reportSextortion => 'Droht, Bilder von mir zu verbreiten';

  @override
  String get dating_reportMoney => 'Hat mich um Geld gebeten';

  @override
  String get dating_reportThreats => 'Hat mich bedroht';

  @override
  String get dating_reportEntrapment => 'Ich glaube, es ist ein gefälschtes Profil, um Menschen in eine Falle zu locken';

  @override
  String get dating_reportHarassment => 'Belästigt mich';

  @override
  String get dating_reportExplicit => 'Hat sexuelle Nachrichten geschickt, die ich nicht wollte';

  @override
  String get dating_reportImpersonation => 'Nutzt die Fotos oder die Identität einer anderen Person';

  @override
  String get dating_reportMarried => 'Verheiratet oder in einer Beziehung';

  @override
  String get dating_reportSpam => 'Spam oder Verkauf von etwas';

  @override
  String get dating_reportOther => 'Etwas anderes';

  @override
  String get dating_reportMore => 'Erzähl uns mehr (optional)';

  @override
  String dating_reportBlock(String name) {
    return '$name auch blockieren';
  }

  @override
  String get dating_reportBlockNoName => 'Diese Person auch blockieren';

  @override
  String get dating_reportSend => 'Meldung senden';

  @override
  String get dating_reportOffline => 'Du bist offline. Für deine Meldung brauchst du eine Verbindung; es wurde nichts gesendet.';

  @override
  String get dating_reportSentTitle => 'Danke, dass du es uns sagst';

  @override
  String dating_reportSent(String within, String number) {
    return 'Ein Mensch prüft jede Meldung, und wir wollen Meldungen wie diese innerhalb von $within ansehen. Wenn du gerade in Gefahr bist, ruf $number an.';
  }

  @override
  String dating_reportSentNoNumber(String within) {
    return 'Ein Mensch prüft jede Meldung, und wir wollen Meldungen wie diese innerhalb von $within ansehen. Wenn du gerade in Gefahr bist, ruf die örtliche Notrufnummer an.';
  }

  @override
  String dating_reportSentTesting(String number) {
    return 'Im Test gehen Meldungen an die Test-Prüfwarteschlange. Wenn du gerade in Gefahr bist, ruf $number an.';
  }

  @override
  String get dating_reportSentTestingNoNumber => 'Im Test gehen Meldungen an die Test-Prüfwarteschlange. Wenn du gerade in Gefahr bist, ruf die örtliche Notrufnummer an.';

  @override
  String dating_reportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String dating_reportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tagen',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get dating_reportScam => 'Du hast das Richtige getan. Betrüger sind geschickt; das liegt nicht an dir.';

  @override
  String get dating_endedReportLine => 'Du kannst ein Problem noch 30 Tage lang melden.';

  @override
  String dating_reportNotBlocked(String name) {
    return 'Deine Meldung wurde gesendet, aber das Blockieren von $name ist nicht durchgegangen. Du kannst es später noch einmal versuchen.';
  }

  @override
  String get dating_reportNotBlockedNoName => 'Deine Meldung wurde gesendet, aber das Blockieren dieser Person ist nicht durchgegangen. Du kannst es später noch einmal versuchen.';

  @override
  String dating_reportSentNoTime(String number) {
    return 'Deine Meldung ist in der Prüfwarteschlange. Wenn du gerade in Gefahr bist, ruf $number an.';
  }

  @override
  String get dating_reportSentNoTimeNoNumber => 'Deine Meldung ist in der Prüfwarteschlange. Wenn du gerade in Gefahr bist, ruf die örtliche Notrufnummer an.';

  @override
  String dating_reportNotBlockedEnded(String name) {
    return 'Deine Meldung wurde gesendet, aber das Blockieren von $name ist nicht durchgegangen.';
  }

  @override
  String get dating_reportNotBlockedEndedNoName => 'Deine Meldung wurde gesendet, aber das Blockieren dieser Person ist nicht durchgegangen.';

  @override
  String dating_reportDanger(String number) {
    return 'Wenn du gerade in Gefahr bist, ruf $number an.';
  }

  @override
  String get dating_reportDangerNoNumber => 'Wenn du gerade in Gefahr bist, ruf die örtliche Notrufnummer an.';

  @override
  String get dating_restrictedSeeWhy => 'Warum?';

  @override
  String get dating_restrictedLoading => 'Dein Dating-Konto wird geprüft.';

  @override
  String get dating_restrictedNone => 'Nichts schränkt dein Dating-Konto ein.';

  @override
  String dating_restrictedAbout(String label) {
    return 'Betrifft: $label';
  }

  @override
  String dating_restrictedReason(String label) {
    return 'Grund: $label.';
  }

  @override
  String get dating_restrictedHold => 'Dein Dating-Profil ist pausiert, während wir einer Meldung nachgehen. Das ist noch keine Entscheidung. Wir wollen innerhalb von 24 Stunden fertig sein.';

  @override
  String get dating_restrictedVerifyId => 'Mit Ausweis verifizieren';

  @override
  String dating_restrictedUntil(String date) {
    return 'Dein Dating-Konto ist bis $date eingeschränkt.';
  }

  @override
  String get dating_restrictedMeans => 'Was das bedeutet: Bis dahin werden dir keine Vorschläge gemacht, und du kannst keine Dating-Nachrichten senden. Der Rest von Attune funktioniert wie gewohnt.';

  @override
  String get dating_restrictedClosed => 'Dein Dating-Konto wurde geschlossen.';

  @override
  String get dating_appeal => 'Einspruch';

  @override
  String get dating_appealHint => 'Erzähl uns, was passiert ist';

  @override
  String get dating_appealSend => 'Einspruch senden';

  @override
  String get dating_appealSent => 'Einspruch gesendet. Eine andere Person als die, die die erste Entscheidung getroffen hat, sieht ihn sich innerhalb von 7 Tagen an.';

  @override
  String get dating_appealAccepted => 'Dein Einspruch wurde angenommen. Dating ist wieder offen.';

  @override
  String get dating_appealRejected => 'Wir haben noch einmal geprüft, und die Entscheidung bleibt bestehen.';

  @override
  String get dating_reasonUnderage => 'Bedenken zum Alter';

  @override
  String get dating_reasonCsam => 'Sexuelle Inhalte mit einem Kind';

  @override
  String get dating_reasonChildSafety => 'Die Sicherheit von Kindern';

  @override
  String get dating_reasonThreatToLife => 'Drohung, jemanden zu töten oder schwer zu verletzen';

  @override
  String get dating_reasonSextortion => 'Drohung, Bilder von jemandem zu verbreiten';

  @override
  String get dating_reasonMoney => 'Um Geld bitten';

  @override
  String get dating_reasonThreats => 'Jemanden bedrohen';

  @override
  String get dating_reasonEntrapment => 'Ein Profil, das Menschen in eine Falle locken soll';

  @override
  String get dating_reasonHarassment => 'Belästigung';

  @override
  String get dating_reasonExplicit => 'Sexuelle Nachrichten, die jemand nicht wollte';

  @override
  String get dating_reasonImpersonation => 'Die Fotos oder die Identität einer anderen Person nutzen';

  @override
  String get dating_reasonMarried => 'Verheiratet oder in einer Beziehung sein';

  @override
  String get dating_reasonSpam => 'Spam oder Verkauf';

  @override
  String get dating_reasonOther => 'Verstoß gegen die Regeln von Dating';

  @override
  String get dating_appealOnce => 'Du kannst einmal Einspruch einlegen. Schreib alles auf, was wir wissen sollen, bevor du ihn sendest.';

  @override
  String dating_appealCount(int count, int max) {
    return 'Optional. $count von $max Zeichen';
  }

  @override
  String get dating_appealAcceptedPaused => 'Dein Einspruch wurde angenommen. Setze Dating fort, wenn du bereit bist.';

  @override
  String dating_restrictedVerifyHelp(String email) {
    return '„Mit Ausweis verifizieren“ öffnet eine E-Mail an unser Support-Team unter $email. Hänge ein Foto eines amtlichen Ausweises an, auf dem dein Geburtsdatum zu sehen ist.';
  }

  @override
  String dating_restrictedNoMail(String email) {
    return 'Es wurde keine E-Mail-App geöffnet. Du kannst an $email schreiben.';
  }

  @override
  String get dating_restrictedHoldPlain => 'Dein Dating-Profil ist pausiert, während wir etwas prüfen.';

  @override
  String dating_restrictedIdCode(String code) {
    return 'Gib diesen Code in deiner E-Mail an: $code';
  }

  @override
  String get dating_unlockCaptureLine => 'Beende die Bildschirmaufnahme oder -freigabe, um deine PIN einzugeben.';

  @override
  String get dating_tripAwayTitle => 'Dating ist ausgeblendet, solange du weg bist';

  @override
  String dating_tripAwayBody(String country) {
    return 'Solange du in $country bist, ist dein Dating-Bereich auf diesem Telefon ausgeblendet, und dir wird niemand Neues vorgeschlagen. Deine Unterhaltungen sind sicher und kommen zurück, wenn du abreist.';
  }

  @override
  String get dating_tripAwayBodyNoPlace => 'Solange du weg bist, ist dein Dating-Bereich auf diesem Telefon ausgeblendet, und dir wird niemand Neues vorgeschlagen. Deine Unterhaltungen sind sicher und kommen zurück, wenn du zurück bist.';

  @override
  String get dating_tripSameGenderTitle => 'Einige Vorschläge sind pausiert, solange du weg bist';

  @override
  String dating_tripSameGenderBody(String country) {
    return 'Solange du in $country bist, sind Vorschläge zwischen Menschen desselben Geschlechts für dich ausgeschaltet, und die, die du hast, sind auf diesem Telefon ausgeblendet. Sie kommen zurück, wenn du abreist.';
  }

  @override
  String get dating_tripSameGenderBodyNoPlace => 'Solange du weg bist, sind Vorschläge zwischen Menschen desselben Geschlechts für dich ausgeschaltet, und die, die du hast, sind auf diesem Telefon ausgeblendet. Sie kommen zurück, wenn du zurück bist.';

  @override
  String get dating_tripKeepHidden => 'Ausgeblendet lassen';

  @override
  String get dating_tripShowAnyway => 'Trotzdem auf diesem Telefon zeigen';

  @override
  String get dating_tripPause => 'Dating pausieren';

  @override
  String get dating_tripSetPin => 'PIN festlegen';

  @override
  String get dating_tripMore => 'Was das bedeutet';

  @override
  String get dating_appealSentTesting => 'Einspruch gesendet. Eine andere Person als die, die die erste Entscheidung getroffen hat, sieht ihn sich an.';

  @override
  String get appIcon_title => 'App-Symbol';

  @override
  String get appIcon_intro => 'Manche Menschen mögen es, wenn ihre Apps schlicht aussehen. Das Symbol auf deinem Home-Bildschirm ändert sich; Attune funktioniert genauso.';

  @override
  String get appIcon_attune => 'Attune';

  @override
  String get appIcon_plain => 'Schlicht';

  @override
  String get appIcon_ios => 'Du siehst eine Meldung, wenn sich das Symbol ändert.';

  @override
  String get appIcon_android => 'Dein Telefon schließt Attune möglicherweise, während sich das Symbol ändert, und das Symbol kann sich verschieben oder von deinem Home-Bildschirm verschwinden. In deiner App-Liste bleibt es.';

  @override
  String get appIcon_failed => 'Das hat sich nicht geändert. Versuche es noch einmal.';

  @override
  String get appIcon_unsupported => 'Dieses Telefon kann das Symbol von Attune nicht ändern.';

  @override
  String get dating_readyPlainIcon => 'Manche Menschen mögen es, wenn ihre Apps schlicht aussehen.';

  @override
  String get dating_readyPlainIconButton => 'App-Symbol wählen';

  @override
  String get dating_linkBecome => 'Auf Attune ein Paar werden';

  @override
  String get dating_linkAgreeingTitle => 'Wozu stimmen wir zu?';

  @override
  String get dating_linkAgreeingBody => 'Eure Dating-Profile werden für euch beide pausiert. Ihr teilt einen privaten Raum für euch beide. Jeder von euch kann ihn jederzeit beenden.';

  @override
  String dating_linkKeep(String name) {
    return 'Unsere ersten Nachrichten als Karte „So haben wir uns kennengelernt“ behalten (nur wenn $name auch zustimmt)';
  }

  @override
  String dating_linkAsk(String name) {
    return '$name fragen';
  }

  @override
  String get dating_linkNotNow => 'Nicht jetzt';

  @override
  String dating_linkAskedYou(String name) {
    return '$name möchte mit dir auf Attune ein Paar werden.';
  }

  @override
  String get dating_linkSee => 'Ansehen, was das bedeutet';

  @override
  String get dating_linkYes => 'Ja, machen wir';

  @override
  String get dating_linkNotRightNow => 'Gerade nicht';

  @override
  String dating_linkNotReady(String name) {
    return '$name ist noch nicht so weit.';
  }

  @override
  String get dating_linkDecided => 'Ihr habt euch gemeinsam entschieden.';

  @override
  String get dating_linkDecidedBody => 'Eure Dating-Profile sind pausiert.';

  @override
  String get dating_linkOffline => 'Du bist offline. Noch hat sich nichts geändert.';

  @override
  String dating_linkAsked(String name) {
    return 'Du hast $name gefragt.';
  }

  @override
  String get dating_linkTakeBack => 'Zurücknehmen';

  @override
  String get dating_linkUnavailable => 'Das ist gerade nicht möglich.';

  @override
  String dating_linkMatchedChip(String date) {
    return 'Der Tag, an dem ihr ein Match hattet: $date';
  }

  @override
  String get dating_linkOfferTitle => 'Dein Dating-Profil und deine Einstellungen löschen?';

  @override
  String get dating_linkOfferBody => 'Du kannst Dating später wieder einrichten.';

  @override
  String get dating_linkOfferDelete => 'Meine Dating-Daten löschen';

  @override
  String get dating_linkOfferKeep => 'Vorerst behalten';

  @override
  String get dating_howWeMetRow => 'So haben wir uns kennengelernt';

  @override
  String get dating_howWeMetRowHint => 'Öffnet eure ersten Nachrichten';

  @override
  String get dating_howWeMetIntro => 'Eure ersten Nachrichten, so wie ihr beide sie gesehen habt.';

  @override
  String get dating_howWeMetYou => 'Du';

  @override
  String get dating_howWeMetThem => 'Dein Partner';

  @override
  String get todos_title => 'Aufgaben';

  @override
  String get todos_seeAll => 'Alle ansehen';

  @override
  String get todos_filterMine => 'Meine';

  @override
  String get todos_filterCouple => 'Wir beide';

  @override
  String get todos_filterOverdue => 'Überfällig';

  @override
  String get todos_assigneeYou => 'Du';

  @override
  String get todos_assigneePartner => 'Dein Partner';

  @override
  String get todos_overdue => 'Überfällig';

  @override
  String get todos_emptyMine => 'Nichts auf deiner Liste';

  @override
  String get todos_emptyCouple => 'Noch keine Aufgaben';

  @override
  String get todos_emptyOverdue => 'Nichts überfällig';

  @override
  String get todos_emptyDetail => 'Füge sie in der Kategorie „Aufgaben“ hinzu oder gib einem Checklistenpunkt eine zuständige Person oder ein Fälligkeitsdatum, dann erscheint er hier.';

  @override
  String get todos_loading => 'Aufgaben werden geladen';

  @override
  String get todos_ticked => 'Abgehakt';

  @override
  String get todos_undo => 'Rückgängig';

  @override
  String get todos_alreadyDone => 'Schon erledigt. Es ist weitergezogen.';

  @override
  String get todos_truncated => 'Die ersten 200 werden angezeigt.';

  @override
  String todos_notDone(String text) {
    return '$text, nicht erledigt';
  }

  @override
  String get todos_bill => 'Rechnung';

  @override
  String todos_billSemantics(String text, String date, String plan) {
    return '$text, Rechnung fällig am $date, in $plan';
  }

  @override
  String todos_billOverdueSemantics(String text, String date, String plan) {
    return '$text, Rechnung überfällig seit $date, in $plan';
  }

  @override
  String get todos_openPlan => 'Plan öffnen';

  @override
  String get todos_changeDue => 'Fälligkeitsdatum ändern';

  @override
  String get todos_noDue => 'Kein Fälligkeitsdatum';

  @override
  String get todos_assignTo => 'Zuweisen an';

  @override
  String get todos_editDetails => 'Details bearbeiten';

  @override
  String get todos_assignMe => 'Mir';

  @override
  String get todos_assignNoOne => 'Niemandem';

  @override
  String get todos_filterDone => 'Erledigt';

  @override
  String get todos_emptyDone => 'In den letzten 30 Tagen wurde nichts abgehakt.';

  @override
  String get todos_doneTruncated => 'Ältere bleiben in ihren Plänen.';

  @override
  String todos_done(String text) {
    return '$text, erledigt';
  }

  @override
  String get todos_tickedByYou => 'Von dir abgehakt';

  @override
  String todos_tickedBy(String name) {
    return 'Von $name abgehakt';
  }

  @override
  String get todos_tickedByPartner => 'Von deinem Partner abgehakt';

  @override
  String get todos_unticked => 'Haken entfernt';

  @override
  String get todos_yourTurn => 'Du bist dran';

  @override
  String todos_partnerTurn(String name) {
    return '$name ist dran';
  }

  @override
  String get todos_filterToday => 'Heute';

  @override
  String get todos_filterUpcoming => 'Bevorstehend';

  @override
  String get todos_emptyToday => 'Heute nichts fällig';

  @override
  String get todos_emptyUpcoming => 'Nichts steht an';

  @override
  String get todos_emptyDatedDetail => 'Gib einer Aufgabe ein Fälligkeitsdatum, dann erscheint sie hier.';

  @override
  String get todos_tomorrow => 'Morgen';

  @override
  String get notif_planningSection => 'Planung';

  @override
  String get notif_todoReminders => 'Aufgaben-Erinnerungen';

  @override
  String get notif_todoRemindersSub => 'Eine Erinnerung am Morgen des Tages, an dem eine Aufgabe fällig ist.';

  @override
  String get notif_goalNudges => 'Ziel-Erinnerungen';

  @override
  String get notif_goalNudgesSub => 'Höchstens einmal pro Woche, wenn ein Ziel hinter seinem Tempo zurückliegt.';

  @override
  String get dictation_dictate => 'Diktieren';

  @override
  String get dictation_stop => 'Diktieren beenden';

  @override
  String get dictation_listening => 'Hört zu';

  @override
  String get dictation_stopped => 'Diktieren beendet';

  @override
  String get dictation_permissionTitle => 'Sprechen statt tippen';

  @override
  String get dictation_permissionBody => 'Attune wandelt das, was du sagst, in Text um, genau dort, wo du schreibst. Es hört nur zu, solange das Mikrofon an ist, und nimmt nichts von dem auf oder speichert es, was du sagst. Die Spracherkennung deines Telefons übernimmt das Zuhören, nach Möglichkeit auf dem Telefon selbst; wo das nicht geht, nutzt dein Telefon möglicherweise den Sprachdienst von Apple oder Google, so wie das Diktat deiner Tastatur.';

  @override
  String get dictation_permissionContinue => 'Weiter';

  @override
  String get dictation_permissionNotNow => 'Nicht jetzt';

  @override
  String get dictation_needsPermission => 'Diktieren braucht das Mikrofon. Tippe noch einmal auf das Mikrofon, wenn du bereit bist.';

  @override
  String get dictation_needsPermissionInSettings => 'Diktieren braucht das Mikrofon und die Spracherkennung. Du kannst sie in den Einstellungen einschalten.';

  @override
  String get dictation_openSettings => 'Einstellungen öffnen';

  @override
  String get dictation_unavailable => 'Diktieren ist auf diesem Telefon nicht verfügbar.';

  @override
  String get dictation_noSpeech => 'Das habe ich nicht verstanden. Versuche es noch einmal, wenn du bereit bist.';

  @override
  String get dictation_network => 'Diktieren ist gerade nicht verfügbar. Dein Text ist so, wie du ihn verlassen hast.';

  @override
  String get dictation_busy => 'Der Sprachdienst deines Telefons ist beschäftigt. Versuche es gleich noch einmal.';

  @override
  String get dictation_voiceMessageRecording => 'Beende zuerst deine Sprachnachricht.';

  @override
  String get dictation_full => 'Mehr passt hier nicht hinein.';

  @override
  String get dictation_languageUnavailable => 'Diktieren ist in dieser Sprache auf diesem Telefon nicht verfügbar.';

  @override
  String get dictation_offlineUnavailable => 'Diktieren braucht die Offline-Spracherkennung deines Telefons für diese Sprache.';

  @override
  String get planningSetup_title => 'Dein Tagebuch einrichten';

  @override
  String get planningSetup_skip => 'Einrichtung überspringen';

  @override
  String get planningSetup_weddingQuestion => 'Wann ist die Hochzeit?';

  @override
  String get planningSetup_weddingHint => 'Sie kommt in „Ereignisse“, mit einem Countdown bis zum Tag.';

  @override
  String get planningSetup_weddingRow => 'Der Tag';

  @override
  String get planningSetup_visitQuestion => 'Wann ist euer nächster Besuch?';

  @override
  String get planningSetup_visitHint => 'Er kommt in einen Plan für den Besuch, mit einem Countdown.';

  @override
  String get planningSetup_visitRow => 'Nächster Besuch';

  @override
  String get planningSetup_chooseDate => 'Datum wählen';

  @override
  String get planningSetup_notSure => 'Noch nicht sicher';

  @override
  String get planningSetup_billsQuestion => 'Welche Rechnungen teilt ihr?';

  @override
  String get planningSetup_billsHint => 'Der Rechnungsplan dieses Monats beginnt mit diesen.';

  @override
  String get planningSetup_billRent => 'Miete';

  @override
  String get planningSetup_billElectricity => 'Strom';

  @override
  String get planningSetup_billWater => 'Wasser';

  @override
  String get planningSetup_billInternet => 'Internet';

  @override
  String get planningSetup_billTv => 'TV';

  @override
  String get planningSetup_billOther => 'Etwas anderes';

  @override
  String get planningSetup_ideasQuestion => 'Was unternehmt ihr gern bei einem Date?';

  @override
  String get planningSetup_ideasHint => 'Sie kommen auf eine Liste mit Date-Ideen.';

  @override
  String get planningSetup_ideaDinnerOut => 'Essen gehen';

  @override
  String get planningSetup_ideaMovies => 'Kino';

  @override
  String get planningSetup_ideaCooking => 'Zusammen kochen';

  @override
  String get planningSetup_ideaWalks => 'Spaziergänge';

  @override
  String get planningSetup_ideaLiveMusic => 'Live-Musik';

  @override
  String get planningSetup_ideaGamesNight => 'Spieleabend';

  @override
  String get planningSetup_ideaNewFood => 'Neues Essen probieren';

  @override
  String get planningSetup_picksQuestion => 'Was beschäftigt euch gerade?';

  @override
  String get planningSetup_picksHint => 'Wähle beliebig viele. Jedes startet einen Plan.';

  @override
  String get planningSetup_pickTrip => 'Eine Reise';

  @override
  String get planningSetup_pickSaving => 'Auf etwas sparen';

  @override
  String get planningSetup_pickMoving => 'Umzug';

  @override
  String get planningSetup_pickWedding => 'Unsere Hochzeit';

  @override
  String get planningSetup_pickBaby => 'Ein Baby ist unterwegs';

  @override
  String get planningSetup_pickTodos => 'Alltägliche Aufgaben';

  @override
  String get planningSetup_finish => 'Fertig';

  @override
  String get planningSetup_failed => 'Dein Tagebuch konnte gerade nicht eingerichtet werden. Überprüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get planningSetup_ready => 'Dein Tagebuch ist bereit.';

  @override
  String get planningSetup_alreadySetUp => 'Dein Tagebuch ist schon eingerichtet.';

  @override
  String planningSetup_setUpBy(String name) {
    return '$name hat euer Tagebuch eingerichtet.';
  }

  @override
  String partnerTicks_one(String name, String task) {
    return '$name hat „$task“ abgehakt.';
  }

  @override
  String partnerTicks_many(String name, int count) {
    return '$name hat $count Aufgaben abgehakt.';
  }

  @override
  String partnerTicks_oneUnnamed(String task) {
    return 'Dein Partner hat „$task“ abgehakt.';
  }

  @override
  String partnerTicks_manyUnnamed(int count) {
    return 'Dein Partner hat $count Aufgaben abgehakt.';
  }

  @override
  String get partnerTicks_see => 'Ansehen';

  @override
  String get translator_registerGentle => 'Sanft (GFK)';

  @override
  String get translator_registerPlain => 'Klare Worte';

  @override
  String get translator_close => 'Schließen';

  @override
  String get translator_finding => 'Ich suche eine bessere Formulierung ...';

  @override
  String get translator_findingHint => 'Das dauert meist einen Moment.';

  @override
  String get translator_rewriteFailed => 'Das Umschreiben hat nicht geklappt. Bitte versuche es noch einmal.';

  @override
  String get translator_tryAgain => 'Nochmal versuchen';

  @override
  String get translator_whatYouWrote => 'Das hast du geschrieben';

  @override
  String get translator_oneWay => 'Eine Möglichkeit, es zu sagen';

  @override
  String get translator_suggestionNote => 'Diese Umformulierung ist ein Vorschlag – sie trifft vielleicht nicht genau, was du meinst. Vertrau deinem Gefühl.';

  @override
  String get translator_sendMine => 'Meine senden';

  @override
  String get translator_sendThis => 'Diese senden';

  @override
  String get translator_editThis => 'Bearbeiten';

  @override
  String get translator_helpMeSay => 'Hilf mir beim Formulieren';

  @override
  String translator_underlyingNeed(String need) {
    return 'Zugrunde liegendes Bedürfnis: $need';
  }

  @override
  String get translator_limitReached => 'Du hast den Übersetzer heute schon oft genutzt. Versuche es morgen wieder.';

  @override
  String get translator_need_respect => 'gehört zu werden';

  @override
  String get translator_need_fairness => 'fair behandelt zu werden';

  @override
  String get translator_need_affection => 'Wertschätzung zu spüren';

  @override
  String get translator_need_security => 'sich sicher zu fühlen';

  @override
  String get translator_need_autonomy => 'Freiraum zu haben';

  @override
  String get translator_need_rest => 'Entlastung';

  @override
  String get translator_need_communal_obligation => 'Familie und Gemeinschaft zu ehren';

  @override
  String get verdict_coFraming => 'Das ist ein Muster, kein Urteil über euch beide. Es in einem Streit als Beweis anzuführen, geht meist nach hinten los – wenn du darüber reden willst, frag nach, statt zu zitieren.';

  @override
  String get verdict_title => 'Eure Monatsübersicht';

  @override
  String get verdict_notEnoughBody => 'Nutze Attune weiter in deinem Tempo, und diese Übersicht steht bereit, sobald es genug Grundlage dafür gibt.';

  @override
  String get verdict_strengths => 'Stärken';

  @override
  String get verdict_watchAreas => 'Im Blick behalten';

  @override
  String get verdict_conversationStarter => 'Ein Gesprächseinstieg';

  @override
  String get verdict_dismiss => 'Schließen';

  @override
  String get verdict_notEnoughTitle => 'Noch nicht genug gemeinsame Daten';

  @override
  String get verdict_startCheckIn => 'Check-in starten';

  @override
  String get verdict_preparing => 'Deine Übersicht wird vorbereitet';

  @override
  String get verdict_preparingBody => 'Schau gleich noch einmal vorbei, um die Muster in euren gemeinsamen Daten zu sehen.';

  @override
  String get verdict_unavailable => 'Deine Übersicht ist gerade nicht verfügbar.';

  @override
  String get verdict_unavailableBody => 'Versuche es später noch einmal.';

  @override
  String get toolkit_repair1 => 'Können wir noch einmal von vorn anfangen?';

  @override
  String get toolkit_repair2 => 'Ich sehe meinen Anteil daran.';

  @override
  String get toolkit_repair3 => 'Das ist falsch rübergekommen.';

  @override
  String get toolkit_repair4 => 'Ich stehe auf deiner Seite, auch jetzt.';

  @override
  String get toolkit_repair5 => 'Können wir langsamer machen?';

  @override
  String get toolkit_repair6 => 'Ich brauche kurz eine Minute, dann bin ich wieder da.';

  @override
  String get toolkit_apologyLine => 'Ein Versprechen ist keine Wiedergutmachung, eine Tat ist es.';

  @override
  String get toolkit_noForgivenessNote => 'Eine Entschuldigung muss nichts zurückverlangen.';

  @override
  String get toolkit_selfSoothing => '[DRAFT] Tu etwas, das dich ganz einnimmt: ein Spaziergang, Musik, eine Dusche. Versuche, den Streit nicht im Kopf durchzuspielen.';

  @override
  String get toolkit_returnPrompt => 'Zeit für ein Wiedersehen';

  @override
  String toolkit_backIn(int minutes) {
    return 'In etwa $minutes Min. zurück';
  }

  @override
  String get toolkit_need_respect => 'Respekt';

  @override
  String get toolkit_need_fairness => 'Fairness';

  @override
  String get toolkit_need_affection => 'Zuneigung';

  @override
  String get toolkit_need_security => 'Sicherheit bei dir';

  @override
  String get toolkit_need_autonomy => 'etwas Freiraum';

  @override
  String get toolkit_need_rest => 'etwas Ruhe';

  @override
  String get toolkit_need_communal_obligation => 'Raum, meine Familie und Gemeinschaft zu ehren';

  @override
  String toolkit_apology_did(String did) {
    return 'Es tut mir leid, dass ich $did.';
  }

  @override
  String toolkit_apology_cost(String cost) {
    return 'Ich weiß, dass $cost.';
  }

  @override
  String toolkit_apology_repair(String repair) {
    return 'Um es wiedergutzumachen, werde ich $repair.';
  }

  @override
  String toolkit_apology_different(String different) {
    return 'Nächstes Mal werde ich $different.';
  }

  @override
  String toolkit_start_feeling(String observation, String feeling) {
    return 'Wenn $observation, fühle ich mich $feeling.';
  }

  @override
  String toolkit_start_need(String need) {
    return 'Ich brauche $need.';
  }

  @override
  String toolkit_start_request(String request) {
    return 'Würdest du $request?';
  }

  @override
  String get toolkit_hm_title => 'In einem schwierigen Moment';

  @override
  String get toolkit_hm_subtitle => 'Jedes Werkzeug füllt nur dein Nachrichtenfeld. Nichts wird von selbst gesendet.';

  @override
  String get toolkit_hm_pause => 'Eine Pause nehmen';

  @override
  String get toolkit_hm_pauseSub => 'Einen Schritt zurück, mit einer Zeit zur Rückkehr';

  @override
  String get toolkit_hm_repair => 'Wiedergutmachung';

  @override
  String get toolkit_hm_repairSub => 'Ein kurzer Satz, der die Stimmung weicher macht';

  @override
  String get toolkit_hm_apologise => 'Hilf mir beim Entschuldigen';

  @override
  String get toolkit_hm_apologiseSub => 'In deinen eigenen Worten';

  @override
  String get toolkit_hm_start => 'Ein Gespräch beginnen';

  @override
  String get toolkit_hm_startSub => 'Was passiert ist, wie es sich anfühlte, was du brauchst';

  @override
  String get toolkit_sendFailed => 'Das Senden hat nicht geklappt. Versuche es noch einmal.';

  @override
  String get toolkit_pauseTitle => 'Eine Pause nehmen';

  @override
  String get toolkit_pauseSubtitle => 'Nur du siehst den Timer.';

  @override
  String get toolkit_send => 'Senden';

  @override
  String get toolkit_endNow => 'Jetzt beenden';

  @override
  String get toolkit_notNow => 'Nicht jetzt';

  @override
  String get toolkit_start_subtitle => 'Was passiert ist, nicht wer jemand ist.';

  @override
  String get toolkit_start_whatHappened => 'Was passiert ist';

  @override
  String get toolkit_start_howFelt => 'Wie es sich anfühlte';

  @override
  String get toolkit_start_whatNeed => 'Was ich brauche';

  @override
  String get toolkit_start_whatAsking => 'Worum ich bitte';

  @override
  String get toolkit_addToMessage => 'Zur Nachricht hinzufügen';

  @override
  String get toolkit_apology_whatDid => 'Was ich getan habe';

  @override
  String get toolkit_apology_whatCost => 'Was es dich gekostet hat';

  @override
  String get toolkit_apology_whatRepair => 'Was ich tun werde, um es wiedergutzumachen';

  @override
  String get toolkit_apology_whatDifferent => 'Eine Sache, die ich anders machen werde';

  @override
  String get toolkit_more => 'Mehr';

  @override
  String get toolkit_outsidePerspective => 'Ein geschulter Blick von außen';

  @override
  String get toolkit_start_whenPrefix => 'Wenn ';

  @override
  String get toolkit_start_feelPrefix => 'Ich fühle mich ';

  @override
  String get toolkit_start_wouldYouPrefix => 'Würdest du ';

  @override
  String get toolkit_apology_didPrefix => 'Es tut mir leid, dass ich ';

  @override
  String get toolkit_apology_costPrefix => 'Ich weiß, dass ';

  @override
  String get toolkit_apology_repairPrefix => 'Um es wiedergutzumachen, werde ich ';

  @override
  String get toolkit_apology_differentPrefix => 'Nächstes Mal werde ich ';

  @override
  String get community_vs => 'vs.';

  @override
  String get community_entrySubtitle => 'Sieh, was andere Paare fragen';

  @override
  String get community_typeThisOrThat => 'Entweder oder';

  @override
  String get community_typeTruth => 'Wahrheit';

  @override
  String get community_typeDare => 'Pflicht';

  @override
  String get community_filterAll => 'Alle';

  @override
  String get community_filterConnecting => 'Verbindend';

  @override
  String get community_filterRomantic => 'Romantisch';

  @override
  String get community_filterPlayful => 'Verspielt';

  @override
  String get community_filterSpicy => 'Pikant';

  @override
  String get community_toneConnecting => '💙 Verbindend';

  @override
  String get community_toneRomantic => '❤️ Romantisch';

  @override
  String get community_tonePlayful => '😄 Verspielt';

  @override
  String get community_toneSpicy => '🔥 Pikant';

  @override
  String get community_toneIntimate => '🌙 Intim';

  @override
  String community_loadFailed(String error) {
    return 'Community-Fragen konnten nicht geladen werden: $error';
  }

  @override
  String get community_title => 'Community-Fragen';

  @override
  String get community_search => 'Fragen suchen ...';

  @override
  String get community_emptyTitle => 'Noch keine Community-Fragen';

  @override
  String get community_emptyBody => 'Stöbere in unserer ausgewählten Sammlung\noder teile deine eigene Frage.';

  @override
  String get community_browseFeatured => 'Ausgewählte ansehen';

  @override
  String get community_createQuestion => 'Frage erstellen und teilen';

  @override
  String community_saveFailed(String error) {
    return 'Speichern fehlgeschlagen: $error';
  }

  @override
  String get community_reportTitle => 'Frage melden';

  @override
  String get community_reportWhy => 'Warum meldest du diese Frage?';

  @override
  String get community_cancel => 'Abbrechen';

  @override
  String get community_reportThanks => 'Danke für deine Meldung. Wir sehen sie uns an.';

  @override
  String get community_reasonInappropriate => 'Unangemessen';

  @override
  String get community_reasonOffensive => 'Beleidigend';

  @override
  String get community_report => 'Melden';

  @override
  String community_usedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal verwendet',
      one: '1-mal verwendet',
    );
    return '$_temp0';
  }

  @override
  String get community_saved => '✓ Gespeichert';

  @override
  String get community_save => 'Speichern →';

  @override
  String get subscriptions_couplesTitle => 'Gemeinsam tiefer gehen';

  @override
  String get subscriptions_soloTitle => 'Mehr für dich';

  @override
  String get subscriptions_couplesWhat => '36 Fragen, KI-Einblicke und -Sitzungen, Pulse-Verlauf, mehr Pakete';

  @override
  String subscriptions_couplesCovers(String couple) {
    return 'Ein Tarif deckt $couple ab';
  }

  @override
  String get subscriptions_soloWhat => 'Tagebuch-Reflexionen und dein eigener Pulse-Verlauf';

  @override
  String subscriptions_soloJustYou(String couple) {
    return 'Nur für dich – Funktionen für $couple brauchen Couples';
  }

  @override
  String subscriptions_trialLine(String date) {
    return 'Du hast bis $date deinen kostenlosen Monat. Wenn du jetzt abonnierst, beginnt dein Tarif heute.';
  }

  @override
  String subscriptions_annualPrice(String price) {
    return '$price / Jahr';
  }

  @override
  String subscriptions_monthlyPrice(String price) {
    return '$price / Monat';
  }

  @override
  String subscriptions_coveredBy(String name, String couple) {
    return '$name deckt $couple bereits ab.';
  }

  @override
  String get subscriptions_upgradeLine => 'Deine verbleibende Solo-Zeit wird angerechnet.';

  @override
  String get subscriptions_unavailable => 'Tarife sind in dieser Version nicht verfügbar.';

  @override
  String get subscriptions_loadFailed => 'Die Tarife konnten nicht geladen werden. Versuche es gleich noch einmal.';

  @override
  String get subscriptions_retry => 'Nochmal versuchen';

  @override
  String get subscriptions_restore => 'Käufe wiederherstellen';

  @override
  String get subscriptions_terms => 'Bedingungen';

  @override
  String get subscriptions_privacy => 'Datenschutz';

  @override
  String get subscriptions_purchased => 'Alles bereit.';

  @override
  String get subscriptions_pending => 'Wir schalten es frei, sobald der Store es bestätigt.';

  @override
  String get subscriptions_failed => 'Das hat nicht geklappt. Falls dir etwas berechnet wurde, erscheint es in Kürze hier.';

  @override
  String get subscriptions_restored => 'Wiederhergestellt.';

  @override
  String get subscriptions_nothingToRestore => 'Für dieses Konto wurden keine Käufe gefunden.';

  @override
  String get subscriptions_restoreFailed => 'Die Wiederherstellung hat gerade nicht geklappt. Versuche es gleich noch einmal.';

  @override
  String get subscriptions_alreadyHaveCouples => 'Du hast bereits Couples.';

  @override
  String get subscriptions_alreadyHaveSolo => 'Du hast bereits Solo.';

  @override
  String subscriptions_otherStorePlay(String plan) {
    return 'Dein Tarif $plan wird über Google Play abgerechnet. Kündige ihn dort, damit du nicht für beide zahlst.';
  }

  @override
  String subscriptions_otherStoreApple(String plan) {
    return 'Dein Tarif $plan wird über den App Store abgerechnet. Kündige ihn dort, damit du nicht für beide zahlst.';
  }

  @override
  String get subscriptions_planCouples => 'Couples';

  @override
  String get subscriptions_planSolo => 'Solo';

  @override
  String get subscriptions_planFree => 'Kostenlos';

  @override
  String get subscriptions_plusName => 'Plus';

  @override
  String subscriptions_plusFeature(String feature) {
    return '$feature, Plus-Funktion';
  }

  @override
  String get subscriptions_partOfPlus => 'Das gehört zu Plus.';

  @override
  String get subscriptions_yourPartner => 'Dein Partner';

  @override
  String get subscriptions_yourPartnerLower => 'dein Partner';

  @override
  String subscriptions_rowTrial(String date) {
    return 'Couples – kostenloser Monat bis $date';
  }

  @override
  String subscriptions_rowCovered(String name) {
    return 'Couples – $name deckt es ab';
  }

  @override
  String get subscriptions_paymentProblem => 'Mit deiner Zahlung gibt es ein Problem. Dein Tarif bleibt aktiv, während der Store es erneut versucht.';

  @override
  String subscriptions_redundant(String partner, String couple) {
    return 'Der Tarif von $partner deckt $couple bereits ab, deiner wird gerade nicht gebraucht. Attune kann ihn nicht für dich kündigen – das geht in den Einstellungen deines Stores. Bereits bezahlte Zeit kann Attune nicht erstatten.';
  }

  @override
  String subscriptions_partnerCovers(String partner, String couple) {
    return 'Der Tarif von $partner deckt $couple ab.';
  }

  @override
  String subscriptions_planYearly(String plan) {
    return '$plan – jährlich';
  }

  @override
  String subscriptions_planMonthly(String plan) {
    return '$plan – monatlich';
  }

  @override
  String subscriptions_renewsOn(String date) {
    return 'Verlängert sich am $date';
  }

  @override
  String subscriptions_endsOn(String date) {
    return 'Endet am $date';
  }

  @override
  String get subscriptions_couplesForTwo => 'Dein Couples-Tarif ist für zwei. In den Einstellungen deines Stores kannst du zu Solo wechseln oder kündigen.';

  @override
  String subscriptions_freeMonthUntil(String date) {
    return 'Dein kostenloser Monat läuft bis $date.';
  }

  @override
  String get subscriptions_onFree => 'Du nutzt den kostenlosen Tarif.';

  @override
  String get subscriptions_paused => 'Pausiert – dein Tarif ist weiterhin aktiv.';

  @override
  String get subscriptions_plan => 'Tarif';

  @override
  String subscriptions_deleteNotice(String plan) {
    return 'Wenn du dein Konto löschst, wird dein Tarif $plan nicht gekündigt – der Store bucht weiter ab, bis du ihn kündigst.';
  }

  @override
  String get subscriptions_manage => 'Abo verwalten';

  @override
  String get subscriptions_manageGooglePlay => 'In Google Play verwalten';

  @override
  String get subscriptions_manageAppStore => 'Im App Store verwalten';

  @override
  String get subscriptions_switchToSolo => 'Zu Solo wechseln';

  @override
  String get subscriptions_seePlans => 'Tarife ansehen';

  @override
  String get subscriptions_loadingPlan => 'Dein Tarif wird geladen';

  @override
  String get subscriptions_loadingPlans => 'Tarife werden geladen';

  @override
  String get subscriptions_seeSolo => 'Solo ansehen';

  @override
  String get subscriptions_manageYourPlan => 'Tarif verwalten';

  @override
  String get subscriptions_dismiss => 'Schließen';

  @override
  String get help_signing_in_title => 'Anmelden';

  @override
  String get help_signing_in_subtitle => 'Codes, Nummern und Abmeldungen';

  @override
  String get help_signing_in_q1 => 'Mein Code ist nicht angekommen';

  @override
  String get help_signing_in_a1 => 'Prüfe, ob Land und Nummer stimmen und dein Handy Empfang hat. Wenn der Countdown abgelaufen ist, tippe auf „Neuen Code senden“. Wenn für deine Nummer WhatsApp angeboten wird, kannst du den Code auch dorthin schicken lassen.';

  @override
  String get help_signing_in_q2 => 'Es heißt, mein Code sei falsch';

  @override
  String get help_signing_in_a2 => 'Nimm den neuesten Code: Ein neuer Code ersetzt den vorherigen. Prüfe auch die Nummer über den Feldern; „Falsche Nummer? Ändern“ steht darunter.';

  @override
  String get help_signing_in_q3 => 'Ich habe meine Telefonnummer geändert';

  @override
  String get help_signing_in_a3 => 'Du meldest dich mit der Nummer an, die zu deinem Konto gehört. Melde dich also beim Support, bevor du die alte verlierst, wenn möglich. Wir müssen sicher sein, dass das Konto dir gehört, und ein Geburtsdatum allein reicht nie.';

  @override
  String get help_signing_in_q4 => 'Warum wurde ich abgemeldet?';

  @override
  String get help_signing_in_a4 => 'Deine Sitzung ist vielleicht abgelaufen, oder das Handy wurde von einem anderen aus abgemeldet („Wo du angemeldet bist“). Melde dich mit derselben Nummer an, und dein Konto ist so, wie du es verlassen hast.';

  @override
  String get help_signing_in_q5 => 'Es heißt, mein Konto sei gesperrt';

  @override
  String get help_signing_in_a5 => 'Manchmal müssen wir ein Konto prüfen, bevor es genutzt werden kann. Wenn du glaubst, dass es ein Irrtum ist, melde dich beim Support. Ein gesperrtes Konto kann trotzdem seine Daten herunterladen oder gelöscht werden.';

  @override
  String get help_signing_in_q6 => 'Es heißt, Attune sei für Erwachsene, aber ich bin erwachsen';

  @override
  String get help_signing_in_a6 => 'Attune ist für Menschen ab 18. Wenn du ein falsches Geburtsdatum eingegeben hast, melde dich beim Support.';

  @override
  String get help_account_title => 'Dein Konto';

  @override
  String get help_account_subtitle => 'Deine Angaben, eine Pause oder der Abschied';

  @override
  String get help_account_q1 => 'Wie ändere ich meinen Namen oder mein Foto?';

  @override
  String get help_account_a1 => 'Einstellungen, dann dein Profil.';

  @override
  String get help_account_q2 => 'Mein Geburtsdatum ist falsch';

  @override
  String get help_account_a2 => 'Einstellungen, dann Geburtsdatum. Du kannst es in den ersten Tagen nach dem Beitritt einmal korrigieren; danach melde dich beim Support. Andere sehen immer nur dein Alter.';

  @override
  String get help_account_q3 => 'Kann ich eine Pause einlegen, ohne mein Konto zu löschen?';

  @override
  String get help_account_a3 => 'Ja. Du kannst einen gemeinsamen Raum pausieren, dich abmelden oder Chat-Benachrichtigungen ausschalten. Nichts davon löscht etwas.';

  @override
  String get help_account_q4 => 'Wie lösche ich mein Konto?';

  @override
  String get help_account_a4 => 'Einstellungen, ganz unten: Konto löschen. Das ist endgültig, lade also zuerst deine Daten herunter, wenn du eine Kopie möchtest.';

  @override
  String get help_partner_title => 'Mit deinem Partner verbinden';

  @override
  String get help_partner_subtitle => 'Einladungen und Codes';

  @override
  String get help_partner_q1 => 'Wie lade ich meinen Partner ein?';

  @override
  String get help_partner_a1 => 'Öffne den Tab Chat und teile deinen Einladungslink oder Code. Sobald dein Partner damit beitritt, öffnet sich euer privater Raum.';

  @override
  String get help_partner_q2 => 'Der Code meines Partners funktioniert nicht';

  @override
  String get help_partner_a2 => 'Codes bestehen aus 6 Buchstaben und Zahlen. Prüfe ihn mit der Person, die ihn geschickt hat. Ein Code funktioniert nicht mehr, sobald er benutzt wurde oder abgelaufen ist; bitte um einen neuen.';

  @override
  String get help_partner_q3 => 'Mein Partner ist beigetreten, aber ich sehe noch die Einladung';

  @override
  String get help_partner_a3 => 'Schließe Attune ganz und öffne es mit Internetverbindung neu. Wenn die Einladung noch angezeigt wird, prüfe, ob dein Partner deinen neuesten Code benutzt hat.';

  @override
  String get help_chat_title => 'Chat und Nachrichten';

  @override
  String get help_chat_subtitle => 'Senden, Lesen und Privatsphäre in eurem Chat';

  @override
  String get help_notifications_title => 'Benachrichtigungen';

  @override
  String get help_notifications_subtitle => 'Wie du sie bekommst und was sie sagen';

  @override
  String get help_notifications_q1 => 'Ich bekomme keine Benachrichtigungen';

  @override
  String get help_notifications_a1 => 'Öffne Einstellungen, dann Benachrichtigungen. Prüfe, ob sie für dieses Handy und für den Chat eingeschaltet sind. Auch ein Fokusmodus oder Energiesparmodus deines Handys kann sie zurückhalten.';

  @override
  String get help_notifications_q2 => 'Kann eine Benachrichtigung zeigen, was mein Partner geschrieben hat?';

  @override
  String get help_notifications_a2 => 'Nur wenn du „Nachrichtenvorschau anzeigen“ unter Einstellungen, dann Benachrichtigungen einschaltest. Sonst steht nur, dass es eine neue Nachricht gibt.';

  @override
  String get help_privacy_title => 'Privatsphäre und Sicherheit';

  @override
  String get help_privacy_subtitle => 'Wer was sieht und wie du sicher bleibst';

  @override
  String get help_dating_title => 'Dating';

  @override
  String get help_dating_subtitle => 'Vorstellungen, Matches und dein Profil';

  @override
  String get help_together_title => 'Pläne, Tagebuch und Spiele';

  @override
  String get help_together_subtitle => 'Was ihr gemeinsam macht';

  @override
  String get help_yourself_title => 'Nur für dich';

  @override
  String get help_yourself_subtitle => 'Dein Tagebuch, Quizze und Heilung';

  @override
  String get help_not_working_title => 'Etwas funktioniert nicht';

  @override
  String get help_not_working_subtitle => 'Langsam, hängt oder lädt nicht';

  @override
  String get help_not_working_q1 => 'Ein Bildschirm hängt oder lädt nicht';

  @override
  String get help_not_working_a1 => 'Prüfe dein Internet, schließe dann Attune ganz und öffne es neu. Achte darauf, dass du die neueste Version hast.';

  @override
  String get help_not_working_q2 => 'Geht beim Neuinstallieren etwas verloren?';

  @override
  String get help_not_working_a2 => 'Was schon gesendet oder gespeichert ist, bleibt bei deinem Konto. Entwürfe und alles, was auf diesem Handy noch aufs Senden wartet, können verloren gehen; lass es also vorher fertig senden.';

  @override
  String get help_not_working_q3 => 'Wie melde ich ein Problem?';

  @override
  String get help_not_working_a3 => 'Einstellungen, dann Feedback senden, und wähle „Schreib uns“. Erzähl uns, was du gemacht hast und was passiert ist.';

  @override
  String get help_survey_working_veryWell => 'Sehr gut';

  @override
  String get help_survey_working_well => 'Gut';

  @override
  String get help_survey_working_okay => 'Es geht';

  @override
  String get help_survey_working_notWell => 'Nicht so gut';

  @override
  String get help_survey_working_badly => 'Schlecht';

  @override
  String get help_survey_withoutIt_very => 'Sehr enttäuscht';

  @override
  String get help_survey_withoutIt_somewhat => 'Ein wenig enttäuscht';

  @override
  String get help_survey_withoutIt_not => 'Wäre mir egal';

  @override
  String get help_survey_feature_chat => 'Chat';

  @override
  String get help_survey_feature_stories => 'Storys';

  @override
  String get help_survey_feature_plans => 'Kalender und Erinnerungen';

  @override
  String get help_survey_feature_couplesJournal => 'Paartagebuch';

  @override
  String get help_survey_feature_map => 'Karte';

  @override
  String get help_survey_feature_games => 'Spiele';

  @override
  String get help_survey_feature_pulse => 'Pulse';

  @override
  String get help_survey_feature_aiHelp => 'Attune fragen';

  @override
  String get help_survey_feature_dating => 'Dating';

  @override
  String get help_survey_feature_quizzes => 'Quizze';

  @override
  String get help_survey_feature_reflection => 'Reflexionstagebuch';

  @override
  String get help_survey_feature_healing => 'Heilung';

  @override
  String get help_survey_feature_opinions => 'Meinungen';

  @override
  String get help_survey_feature_other => 'Etwas anderes';

  @override
  String get help_survey_why_hardToFind => 'Es ist schwer zu finden';

  @override
  String get help_survey_why_confusing => 'Es ist verwirrend';

  @override
  String get help_survey_why_slowOrBroken => 'Es ist langsam oder funktioniert nicht';

  @override
  String get help_survey_why_notNeeded => 'Ich brauche es nicht';

  @override
  String get help_survey_why_uncomfortable => 'Es ist mir unangenehm';

  @override
  String get help_survey_why_missing => 'Es fehlt etwas';

  @override
  String get help_feedback_notRead => 'Feedback wird nicht sofort gelesen. Wenn du jetzt Hilfe brauchst, öffne den Support.';

  @override
  String get help_feedback_thanksLine => 'Danke. Ein Mensch aus unserem Team liest jede Nachricht.';

  @override
  String get help_feedback_writeHint => 'Bitte lass private Nachrichten und Angaben zu anderen Menschen weg. Wir können von hier aus nicht antworten; für eine Antwort nutze die Hilfe.';

  @override
  String get help_survey_it => 'Attune';

  @override
  String help_survey_q_leastWhy(String feature) {
    return 'Was stört dich an $feature?';
  }

  @override
  String help_survey_questionOf(int number, int total, String title) {
    return 'Frage $number von $total. $title';
  }

  @override
  String help_survey_chooseUpTo(int count) {
    return 'Wähle bis zu $count.';
  }

  @override
  String help_survey_outOf10(int number) {
    return '$number von 10';
  }

  @override
  String get help_feedback_notInStore => 'Attune ist noch nicht im Store. Danke, dass du es bewerten möchtest.';

  @override
  String get help_feedback_rate => 'Attune bewerten';

  @override
  String get help_feedback_rateSub => 'Im App Store oder bei Google Play';

  @override
  String get help_feedback_survey => 'Kurze Umfrage ausfüllen';

  @override
  String get help_feedback_surveySub => 'Etwa zwei Minuten, und du kannst alles überspringen';

  @override
  String get help_feedback_write => 'Schreib uns';

  @override
  String get help_feedback_writeSub => 'Ein Vorschlag oder etwas, das schiefgelaufen ist';

  @override
  String get help_feedback_title => 'Feedback senden';

  @override
  String get help_feedback_openSupport => 'Support öffnen';

  @override
  String get help_feedback_limit => 'Du hast heute schon viel gesendet. Bitte versuche es morgen wieder.';

  @override
  String get help_feedback_invalid => 'Das konnten wir nicht senden. Versuche, es anders zu formulieren.';

  @override
  String get help_feedback_failed => 'Das konnten wir nicht senden. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get help_feedback_thanks => 'Danke';

  @override
  String get help_feedback_thanksBody => 'Ein Mensch aus unserem Team liest jede Nachricht.';

  @override
  String get help_done => 'Fertig';

  @override
  String get help_feedback_pictureTooBig => 'Das Bild ist zu groß. Probiere ein anderes.';

  @override
  String get help_feedback_hintSuggestion => 'Was würde Attune besser machen?';

  @override
  String get help_feedback_hintProblem => 'Was hast du getan, und was ist passiert?';

  @override
  String get help_tooLong => 'Das ist etwas lang. Bitte kürze es.';

  @override
  String get help_feedback_kindSuggestion => 'Ein Vorschlag';

  @override
  String get help_feedback_kindProblem => 'Etwas ist schiefgelaufen';

  @override
  String get help_send => 'Senden';

  @override
  String get help_feedback_screenshotHint => 'Optional. Lass private Nachrichten weg; wir löschen ihn nach 90 Tagen.';

  @override
  String get help_feedback_addScreenshot => 'Screenshot hinzufügen';

  @override
  String get help_feedback_screenshotAdded => 'Screenshot hinzugefügt';

  @override
  String get help_feedback_yourScreenshot => 'Dein Screenshot';

  @override
  String get help_feedback_remove => 'Entfernen';

  @override
  String get help_title => 'Hilfe';

  @override
  String get help_search => 'Wobei brauchst du Hilfe?';

  @override
  String get help_noAnswers => 'Dazu gibt es keine Antworten';

  @override
  String get help_noAnswersBody => 'Probiere andere Wörter oder frag uns.';

  @override
  String get help_stillNeed => 'Brauchst du noch Hilfe?';

  @override
  String get help_emailUs => 'Schreib uns eine E-Mail, und ein Mensch antwortet.';

  @override
  String get help_survey_answerOne => 'Beantworte mindestens eine Frage, um sie zu senden.';

  @override
  String get help_survey_leaveTitle => 'Umfrage verlassen?';

  @override
  String get help_survey_leaveBody => 'Deine Antworten werden nicht gesendet.';

  @override
  String get help_survey_leave => 'Verlassen';

  @override
  String get help_survey_keepGoing => 'Weitermachen';

  @override
  String get help_survey_q_working => 'Wie gut funktioniert Attune für dich?';

  @override
  String get help_survey_q_withoutIt => 'Wie würdest du dich fühlen, wenn du Attune nicht mehr nutzen könntest?';

  @override
  String get help_survey_q_usesMost => 'Was nutzt du am meisten?';

  @override
  String get help_survey_q_likesLeast => 'Was gefällt dir am wenigsten?';

  @override
  String get help_survey_q_improve => 'Was muss am meisten verbessert werden?';

  @override
  String get help_survey_q_improveHow => 'Wie könnten wir es besser machen?';

  @override
  String get help_survey_q_addFeature => 'Gibt es etwas, das du zu Attune hinzufügen würdest?';

  @override
  String get help_survey_q_recommend => 'Wie wahrscheinlich ist es, dass du Attune jemandem empfiehlst, dem du vertraust?';

  @override
  String get help_survey_q_anythingElse => 'Möchtest du uns noch etwas mitteilen?';

  @override
  String get help_survey_chooseAny => 'Wähle alles, was passt.';

  @override
  String get help_survey_scaleHint => '0 heißt gar nicht wahrscheinlich, 10 heißt sehr wahrscheinlich.';

  @override
  String get help_survey_leaveOutPrivate => 'Bitte lass private Nachrichten und Namen weg.';

  @override
  String get help_survey_nothing => 'Nichts, mir gefällt alles';

  @override
  String get help_survey_ownWords => 'In deinen eigenen Worten';

  @override
  String get help_survey_leaveTooltip => 'Umfrage verlassen';

  @override
  String get help_continue => 'Weiter';

  @override
  String get help_skip => 'Überspringen';

  @override
  String get location_for15Minutes => '15 Minuten lang';

  @override
  String get location_for1Hour => '1 Stunde lang';

  @override
  String get location_for8Hours => '8 Stunden lang';

  @override
  String get location_updatedJustNow => 'Gerade aktualisiert';

  @override
  String location_updatedMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'vor $minutes Minuten',
      one: 'vor 1 Minute',
    );
    return 'Aktualisiert $_temp0';
  }

  @override
  String location_updatedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'vor $hours Stunden',
      one: 'vor 1 Stunde',
    );
    return 'Aktualisiert $_temp0';
  }

  @override
  String location_stopFailed(String time) {
    return 'Attune konnte das Internet nicht erreichen, um das Teilen zu beenden. Dein Partner sieht vielleicht noch deinen letzten Standort, bis du wieder online bist. Dann endet das Teilen, spätestens aber um $time.';
  }

  @override
  String location_requestTooSoon(String time) {
    return 'Du hast vor Kurzem gefragt. Du kannst nach $time erneut fragen.';
  }

  @override
  String get location_requestNotOpen => 'Du kannst in diesem Chat gerade nicht fragen, wo dein Partner ist.';

  @override
  String get location_requestFailed => 'Deine Anfrage wurde nicht gesendet. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get location_youAskedPartner => 'Du hast deinen Partner gefragt, wo die Person gerade ist';

  @override
  String location_youAskedName(String name) {
    return 'Du hast $name gefragt, wo die Person gerade ist';
  }

  @override
  String get location_partnerWouldLikePartner => 'Dein Partner möchte wissen, wo du bist';

  @override
  String location_partnerWouldLikeName(String name) {
    return '$name möchte wissen, wo du bist';
  }

  @override
  String get location_firstUseNote => 'Teile deinen Standort nur, weil du es willst. Niemand, auch dein Partner nicht, sollte dich dazu drängen. Wenn du dich gedrängt oder unsicher fühlst, gibt es Hilfe.';

  @override
  String get location_emergency => 'Ruf im Notfall die örtliche Notrufnummer an. Attune ist kein Notdienst.';

  @override
  String get location_frequentRequestNote => 'Wirst du oft gefragt, wo du bist? Du musst nie teilen.';

  @override
  String get location_accuracyOneMetre => 'Auf etwa 1 Meter genau';

  @override
  String location_accuracyKm(String km) {
    return 'Auf etwa $km km genau';
  }

  @override
  String location_accuracyMetres(int metres) {
    return 'Auf etwa $metres Meter genau';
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
    return '$minutes Min.';
  }

  @override
  String location_durationHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours Std.',
      one: '1 Std.',
    );
    return '$_temp0';
  }

  @override
  String location_clockAm(String time) {
    return '$time am';
  }

  @override
  String location_clockPm(String time) {
    return '$time pm';
  }

  @override
  String get location_practicallyTogether => 'Fast zusammen';

  @override
  String location_away(String time) {
    return '$time entfernt';
  }

  @override
  String location_awayOnFoot(String time) {
    return '$time zu Fuß entfernt';
  }

  @override
  String location_byRoad(String time) {
    return '$time Fahrt';
  }

  @override
  String location_theyInCity(String city) {
    return 'Die Person in $city';
  }

  @override
  String location_nameInCity(String name, String city) {
    return '$name in $city';
  }

  @override
  String get location_togetherToday => 'Heute zusammen';

  @override
  String get location_togetherTomorrow => 'Morgen zusammen';

  @override
  String location_daysUntilTogether(int days) {
    return 'Noch $days Tage, bis ihr zusammen seid';
  }

  @override
  String location_apartForNow(String distance) {
    return 'Vorerst $distance voneinander entfernt';
  }

  @override
  String location_apart(String distance) {
    return '$distance voneinander entfernt';
  }

  @override
  String location_clockWhereTheyAre(String time) {
    return '$time dort, wo die Person ist';
  }

  @override
  String location_clockThere(String time) {
    return '$time dort';
  }

  @override
  String get location_yourPartnerLower => 'dein Partner';

  @override
  String get location_notifTitle => 'Du teilst deinen Standort';

  @override
  String get location_notifChannel => 'Live-Standort';

  @override
  String location_notifText(String chatName, String until) {
    return 'Du teilst deinen Standort mit $chatName bis $until';
  }

  @override
  String location_bannerSharing(String until) {
    return 'Du teilst deinen Standort bis $until';
  }

  @override
  String get location_stop => 'Beenden';

  @override
  String location_bubbleMineUntil(String until) {
    return 'Du teilst deinen Live-Standort · bis $until';
  }

  @override
  String location_bubbleTheirsUntil(String name, String until) {
    return '$name teilt den Live-Standort · bis $until';
  }

  @override
  String get location_bubbleEnded => 'Live-Standort beendet';

  @override
  String get location_bubbleTitle => 'Live-Standort';

  @override
  String get location_bubbleMapMine => 'Dein Live-Standort';

  @override
  String location_bubbleMapTheirs(String name) {
    return 'Standort von $name';
  }

  @override
  String location_mapOf(String mapLabel) {
    return 'Eine Karte von $mapLabel';
  }

  @override
  String get location_opensInMaps => 'Öffnet ihn in Karten';

  @override
  String location_bubbleStale(String name) {
    return 'Das Handy von $name hat seit einer Weile kein Update gesendet, daher ist das vielleicht nicht der aktuelle Standort.';
  }

  @override
  String get location_stopSharing => 'Teilen beenden';

  @override
  String get location_seeSupport => 'Hilfsangebote ansehen';

  @override
  String get location_dismissNote => 'Diesen Hinweis ausblenden';

  @override
  String get location_beforeYouAsk => 'Bevor du fragst oder teilst';

  @override
  String get location_continue => 'Weiter';

  @override
  String get location_notNow => 'Nicht jetzt';

  @override
  String get location_shareMine => 'Meinen Standort teilen';

  @override
  String get location_shareDistance => 'Teile, wie weit ihr voneinander entfernt seid';

  @override
  String get location_shareDistanceSub => 'Zeigt die Entfernung, nie einen Standort';

  @override
  String get location_together => 'Zusammen';

  @override
  String get location_close => 'Schließen';

  @override
  String get location_addPhoto => 'Foto hinzufügen';

  @override
  String get location_photoSentNote => 'Das Foto wird mit dem Ort gesendet.';

  @override
  String get location_removePhoto => 'Foto entfernen';

  @override
  String get location_photo => 'Foto';

  @override
  String get location_opensFullScreen => 'Öffnet es im Vollbild';

  @override
  String location_sharedLocation(String label) {
    return 'Ein geteilter Standort, $label';
  }

  @override
  String location_sharedLocationNote(String label, String note) {
    return 'Ein geteilter Standort, $label, mit einer Notiz: $note';
  }

  @override
  String location_describedPhoto(String described) {
    return '$described, und ein Foto';
  }

  @override
  String get location_requestTitle => 'Standort anfragen';

  @override
  String get location_requestSending => 'Deine Anfrage wird gesendet';

  @override
  String location_requestSub(String name) {
    return '$name entscheidet, ob der Standort geteilt wird';
  }

  @override
  String get location_placeNotFound => 'Dieser Ort wurde auf der Karte nicht gefunden. Probiere einen anderen.';

  @override
  String get location_addNote => 'Notiz hinzufügen';

  @override
  String get location_sendPhotoFailed => 'Dein Standort wurde nicht gesendet, weil das Foto nicht hochgeladen werden konnte. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get location_sendFailed => 'Dein Standort wurde nicht gesendet. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get location_refresh => 'Deinen Standort neu suchen';

  @override
  String get location_preciseTab => 'Genauer Standort';

  @override
  String get location_nearbyTab => 'Orte in der Nähe';

  @override
  String get location_whatIsShared => 'Was geteilt wird';

  @override
  String get location_backToMe => 'Zurück zu deinem Standort';

  @override
  String get location_searchHint => 'Suchen oder Adresse eingeben';

  @override
  String get location_sendThis => 'Diesen Standort senden';

  @override
  String get location_sendThisSub => 'Der Punkt unter der Nadel auf der Karte';

  @override
  String get location_sendCurrent => 'Deinen aktuellen Standort senden';

  @override
  String get location_finding => 'Dein Standort wird gesucht';

  @override
  String get location_notFoundNow => 'Dein Standort konnte gerade nicht gefunden werden. Tippe oben auf Aktualisieren, um es noch einmal zu versuchen, oder such unter „Orte in der Nähe“ nach einem Ort.';

  @override
  String get location_moveMap => 'Verschiebe die Karte, um einen Punkt zu wählen.';

  @override
  String get location_searchResults => 'Suchergebnisse';

  @override
  String get location_searchUnavailable => 'Die Suche ist gerade nicht verfügbar. Versuche es gleich noch einmal.';

  @override
  String get location_keepTyping => 'Tippe weiter, um nach einem Ort zu suchen.';

  @override
  String get location_noMatch => 'Keine Orte passen zu dieser Suche.';

  @override
  String get location_findingNearby => 'Orte in der Nähe werden gesucht';

  @override
  String get location_nearbyUnavailable => 'Orte in der Nähe können gerade nicht angezeigt werden. Du kannst trotzdem nach einem Ort suchen.';

  @override
  String get location_noNearby => 'Keine Orte in der Nähe gefunden';

  @override
  String get location_searchOrMove => 'Such nach einem Ort oder verschiebe die Karte unter „Genauer Standort“, um einen Punkt zu wählen.';

  @override
  String get location_loadingPlaces => 'Orte werden geladen';

  @override
  String get location_serviceOff => 'Die Ortung ist auf diesem Handy ausgeschaltet, daher wird dein aktueller Standort nicht angezeigt. Du kannst trotzdem nach einem Ort suchen oder die Ortung in den Einstellungen einschalten.';

  @override
  String get location_noPermission => 'Attune kann nicht sehen, wo du bist, daher wird dein aktueller Standort nicht angezeigt. Du kannst trotzdem nach einem Ort suchen oder in den Einstellungen die Ortung für Attune erlauben.';

  @override
  String get location_openSettings => 'Einstellungen öffnen';

  @override
  String get location_explainOne => 'Nur der Ort, den du wählst, wird gesendet, einmalig, wenn du auf Senden tippst. Dein Partner sieht ihn im Chat als kleine Karte mit Namen und deiner Notiz und kann ihn in Karten öffnen.';

  @override
  String get location_explainTwo => 'Attune teilt nie von sich aus, wo du bist, und nach dem Senden wird nichts mehr aktualisiert. Bis zu 5 Minuten nach dem Senden kannst du die Nachricht löschen, und ihr Ort wird mitgelöscht. Danach bleibt sie im Chat.';

  @override
  String get location_explainThree => 'Wenn du deinen Live-Standort teilst, sieht dein Partner, wo du bist, während du dich bewegst, für 15 Minuten, 1 Stunde oder 8 Stunden. Nur dein letzter Standort wird gespeichert und gelöscht, sobald das Teilen endet.';

  @override
  String get location_liveNoAccess => 'Attune kann nicht sehen, wo du bist, daher kann dein Live-Standort nicht geteilt werden. Um ihn zu teilen, erlaube in den Einstellungen die Ortung für Attune.';

  @override
  String get location_liveNoFix => 'Dein Standort konnte gerade nicht gefunden werden, daher wurde nichts geteilt. Versuche es gleich noch einmal.';

  @override
  String get location_liveFailed => 'Dein Live-Standort wurde nicht geteilt. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get location_shareLive => 'Live-Standort teilen';

  @override
  String get location_shareLiveSub => 'Dein Partner sieht, wo du bist, während du dich bewegst, so lange du es festlegst';

  @override
  String get location_share => 'Teilen';

  @override
  String get location_liveExplainOne => 'Dein Partner sieht im Chat, wo du bist, und die Anzeige wird aktualisiert, während du dich bewegst, bis zur gewählten Zeit. Du kannst das Teilen jederzeit beenden.';

  @override
  String get location_liveExplainTwo => 'Nur dein letzter Standort wird gespeichert und gelöscht, sobald das Teilen endet. Das Teilen endet auch, wenn du die Ortung ausschaltest oder dich abmeldest.';

  @override
  String get couple_widgetNothingYet => 'Noch nichts anzuzeigen';

  @override
  String couple_widgetDays(int days) {
    return '$days Tage';
  }

  @override
  String get couple_widgetUntilTogether => 'bis ihr zusammen seid';

  @override
  String get coupleMap_widgetToggle => 'Entfernung auf meinem Startbildschirm zeigen';

  @override
  String get coupleMap_widgetToggleSub => 'Keine Namen oder Orte. Wird durch den Schnellausstieg gelöscht.';

  @override
  String get coupleMap_widgetPreview => 'Dein Startbildschirm zeigt etwa das hier';

  @override
  String get coupleMap_widgetHowToIos => 'Halte den Startbildschirm gedrückt, tippe auf +, und such dann Attune';

  @override
  String get coupleMap_widgetHowToAndroid => 'Halte den Startbildschirm gedrückt, tippe auf Widgets, und such dann Attune';

  @override
  String get coupleMap_updateFailed => 'Deine Gegend konnte nicht aktualisiert werden. Versuche es noch einmal.';

  @override
  String get coupleMap_noPlacesToRemove => 'Keine Orte zu entfernen';

  @override
  String coupleMap_removedPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Orte entfernt',
      one: '1 Ort entfernt',
    );
    return '$_temp0';
  }

  @override
  String coupleMap_pausedLeft(String left) {
    return 'Pausiert · noch $left';
  }

  @override
  String coupleMap_approximate(String place) {
    return '$place · ungefähr';
  }

  @override
  String get coupleMap_pinToMap => 'An unsere Karte anheften';

  @override
  String coupleMap_pinToMapSub(String sub) {
    return 'An unsere Karte anheften. $sub';
  }

  @override
  String get coupleMap_sharing => 'Teilen';

  @override
  String get coupleMap_chipOff => 'Aus';

  @override
  String get coupleMap_chipPaused => 'Pausiert';

  @override
  String coupleMap_chipPausedFor(String left) {
    return 'Pausiert · $left';
  }

  @override
  String get coupleMap_chipLocationOff => 'Ortung für Attune ist aus';

  @override
  String coupleMap_chipSharingWith(String name) {
    return 'Ich teile meine Gegend · $name';
  }

  @override
  String coupleMap_minutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String coupleMap_hours(int hours) {
    return '$hours Std.';
  }

  @override
  String coupleMap_hoursMinutes(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String get coupleMap_noticeNotSharing => 'Sieh, wie weit ihr voneinander entfernt seid – geteilt wird dein Viertel, nie deine Adresse';

  @override
  String get coupleMap_noticeLocationOff => 'Schalte die Ortung für Attune ein, um deine Gegend zu teilen';

  @override
  String get coupleMap_noticeJustYou => 'Gerade nur du auf der Karte';

  @override
  String get coupleMap_together => 'Zusammen';

  @override
  String coupleMap_togetherIn(String city) {
    return 'Zusammen · $city';
  }

  @override
  String coupleMap_inCity(String city) {
    return 'in $city';
  }

  @override
  String get coupleMap_back => 'Zurück';

  @override
  String get coupleMap_satellite => 'Satellitenansicht';

  @override
  String get coupleMap_mapView => 'Kartenansicht';

  @override
  String get coupleMap_storiesBoth => 'Storys: ihr beide';

  @override
  String get coupleMap_storiesMine => 'Storys: meine';

  @override
  String coupleMap_storiesPartner(String name) {
    return 'Storys: $name';
  }

  @override
  String get coupleMap_recentre => 'Auf uns zentrieren';

  @override
  String get coupleMap_list => 'Liste';

  @override
  String get coupleMap_zoomIn => 'Vergrößern';

  @override
  String get coupleMap_zoomOut => 'Verkleinern';

  @override
  String get coupleMap_pinHint => 'Storys, die du von der Kamera aus anheftest, erscheinen hier';

  @override
  String get coupleMap_pinPaused => 'Deine Gegend ist pausiert';

  @override
  String get coupleMap_pinNearHome => 'Das scheint nah an deiner Heimatgegend zu sein';

  @override
  String get coupleMap_pinNotFound => 'Dieser Ort wurde nicht gefunden';

  @override
  String get coupleMap_pinAllow => 'Erlaube Attune die Ortung, um Orte anzuheften';

  @override
  String get coupleMap_pinTurnOn => 'Schalte die Ortung ein, um Orte anzuheften';

  @override
  String get coupleMap_pinFinding => 'Dieser Ort wird gesucht …';

  @override
  String get coupleMap_asksLocation => 'Fragt nach der Ortung';

  @override
  String get coupleMap_opensSettings => 'Öffnet die Einstellungen';

  @override
  String get coupleMap_you => 'Du';

  @override
  String get coupleMap_areaShared => 'Deine Gegend wird geteilt';

  @override
  String get coupleMap_onMap => 'Auf der Karte';

  @override
  String get coupleMap_onOurMap => 'Auf unserer Karte';

  @override
  String get coupleMap_loadFailed => 'Deine Karte konnte nicht geladen werden. Versuche es noch einmal.';

  @override
  String get coupleMap_loading => 'Deine Karte wird geladen …';

  @override
  String coupleMap_chipSemantics(String label) {
    return 'Teilen: $label';
  }

  @override
  String get coupleMap_chipHint => 'Öffnet die Teilen-Einstellungen';

  @override
  String get coupleMap_homeConfirmTitle => 'Deinen aktuellen Ort als Heimatgegend verwenden?';

  @override
  String get coupleMap_homeConfirmBody => 'Er bleibt auf diesem Handy. Pins in der Nähe sind zunächst aus.';

  @override
  String get coupleMap_useHere => 'Hier verwenden';

  @override
  String get coupleMap_cancel => 'Abbrechen';

  @override
  String get coupleMap_homeNotFound => 'Dein Standort konnte nicht gefunden werden. Versuche es noch einmal.';

  @override
  String get coupleMap_removeAllTitle => 'Alle deine Orte entfernen?';

  @override
  String get coupleMap_removeAllBody => 'Deine Storys bleiben.';

  @override
  String get coupleMap_removeAll => 'Alle entfernen';

  @override
  String get coupleMap_untilTurnedOn => 'Bis du es wieder einschaltest';

  @override
  String get coupleMap_backNextOpen => 'Danach wieder beim nächsten Öffnen';

  @override
  String get coupleMap_shareArea => 'Meine ungefähre Gegend teilen';

  @override
  String get coupleMap_shareAreaSub => 'Dein Viertel, nie deine Adresse. Wird aktualisiert, wenn du Attune öffnest.';

  @override
  String get coupleMap_pause1 => '1 Stunde pausieren';

  @override
  String get coupleMap_pause8 => '8 Stunden pausieren';

  @override
  String get coupleMap_pauseUntil => 'Pausieren, bis ich fortsetze';

  @override
  String get coupleMap_resume => 'Fortsetzen';

  @override
  String get coupleMap_pausedUntilResume => 'Pausiert, bis du fortsetzt';

  @override
  String get coupleMap_pauseNote => 'Beim Pausieren seid ihr füreinander unsichtbar. Niemand wird informiert.';

  @override
  String get coupleMap_warnHome => 'Mich in der Nähe von zu Hause warnen';

  @override
  String get coupleMap_warnHomeSub => 'Nutzt deinen aktuellen Ort. Bleibt nur auf diesem Handy.';

  @override
  String get coupleMap_homeSet => 'Heimatgegend festgelegt';

  @override
  String get coupleMap_homeSetSub => 'Pins in der Nähe sind zunächst aus';

  @override
  String get coupleMap_clearHome => 'Heimatgegend löschen';

  @override
  String get coupleMap_clearHomeSub => 'Auf diesem Handy vergessen';

  @override
  String get coupleMap_removeAllMine => 'Alle meine Orte entfernen';

  @override
  String get coupleMap_removeAllMineSub => 'Deine Storys bleiben';

  @override
  String get timeline_typeMilestone => 'Meilenstein';

  @override
  String get timeline_typeConflict => 'Konflikt';

  @override
  String get timeline_typeHighlight => 'Highlight';

  @override
  String get timeline_typeFirst => 'Erstes Mal';

  @override
  String get timeline_typeAnniversary => 'Jahrestag';

  @override
  String get timeline_typeWin => 'Erfolg';

  @override
  String get timeline_logAMoment => 'Einen Moment festhalten';

  @override
  String timeline_editType(String type) {
    return '$type bearbeiten';
  }

  @override
  String get timeline_whatHappenedTitle => 'Was ist passiert?';

  @override
  String get timeline_hintMilestone => 'z. B. Verlobung, Zusammengezogen';

  @override
  String get timeline_hintConflict => 'z. B. Streit über Pläne, Meinungsverschiedenheit über Geld';

  @override
  String get timeline_hintHighlight => 'z. B. Perfekter Date-Abend, Wir haben Tränen gelacht';

  @override
  String get timeline_hintFirst => 'z. B. Erster Kuss, Erste gemeinsame Reise';

  @override
  String get timeline_hintAnniversary => 'z. B. 1 Jahr zusammen, Jahrestag des Kennenlernens';

  @override
  String get timeline_hintDefault => 'Titel eingeben';

  @override
  String get timeline_you => 'Du';

  @override
  String get timeline_partner => 'Partner';

  @override
  String timeline_storyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Storys',
      one: '1 Story',
    );
    return '$_temp0';
  }

  @override
  String timeline_upcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anstehend',
      one: 'Anstehend',
    );
    return '$_temp0';
  }

  @override
  String get timeline_allMonths => 'Alle Monate';

  @override
  String get timeline_reminderFailed => 'Die Erinnerung konnte nicht hinzugefügt werden. Versuche es noch einmal im Kalender.';

  @override
  String get timeline_chooseType => 'Wähle, was für ein Moment es ist.';

  @override
  String get timeline_giveTitle => 'Gib ihm einen Titel.';

  @override
  String get timeline_saveFailed => 'Der Moment konnte nicht gespeichert werden. Bitte versuche es noch einmal.';

  @override
  String get timeline_revisitTitle => 'Sollen wir euch nächstes Jahr daran erinnern?';

  @override
  String get timeline_revisitBody => 'Wir erinnern euch beide jedes Jahr um dieses Datum.';

  @override
  String get timeline_revisitYes => 'Hinzufügen';

  @override
  String get timeline_revisitNo => 'Nicht jetzt';

  @override
  String get timeline_whatKind => 'Was für ein Moment?';

  @override
  String get timeline_whenWasIt => 'Wann war es?';

  @override
  String get timeline_howDidItFeel => 'Wie hat es sich angefühlt?';

  @override
  String get timeline_save => 'Speichern';

  @override
  String get timeline_whatHappened => 'Was passiert ist';

  @override
  String get timeline_whatHappenedSub => 'Ein kurzer Titel, den ihr beide erkennt. Die Notiz ist nur für Details.';

  @override
  String get timeline_titleLabel => 'Titel';

  @override
  String get timeline_noteLabel => 'Notiz (optional)';

  @override
  String get timeline_noteHint => 'Was ist passiert? Wie hat es sich angefühlt?';

  @override
  String get timeline_when => 'Wann';

  @override
  String get timeline_whenSub => 'Der Tag, an dem es passiert ist. Es kann Jahre her sein.';

  @override
  String get timeline_dateLabel => 'Datum';

  @override
  String get timeline_whoSees => 'Wer es sieht';

  @override
  String get timeline_whoSeesSub => '„Nur für mich“ hält es aus der Zeitleiste deines Partners heraus. Es hilft dir trotzdem beim Zurückblicken.';

  @override
  String get timeline_justForMe => 'Nur für mich';

  @override
  String get timeline_howItFelt => 'Wie es sich anfühlte';

  @override
  String get timeline_howItFeltSub => 'Optional. Lass es offen, wenn du es lieber nicht sagen möchtest.';

  @override
  String get timeline_notSet => 'Nicht gesetzt';

  @override
  String get timeline_moodDifficult => 'Schwierig';

  @override
  String get timeline_moodAmazing => 'Wunderbar';

  @override
  String get timeline_typeScreenNote => 'Momente, die du festhältst, erscheinen auf eurer gemeinsamen Zeitleiste, dein Partner sieht sie also auch. Ein Konflikt kann nur für dich bleiben.';

  @override
  String get timeline_loadingMonth => 'Dieser Monat wird geladen';

  @override
  String get timeline_today => 'Heute';

  @override
  String get timeline_tomorrow => 'Morgen';

  @override
  String timeline_emptyMonth(String monthName) {
    return 'Im $monthName gibt es noch nichts.';
  }

  @override
  String get timeline_emptyMonthSub => 'Tippe auf +, um einen Moment, eine Erinnerung oder einen Plan hinzuzufügen.';

  @override
  String timeline_thisWeek(String range) {
    return 'Diese Woche · $range';
  }

  @override
  String timeline_weekRange(int w, String range) {
    return 'Woche $w · $range';
  }

  @override
  String get timeline_all => 'Alle';

  @override
  String timeline_week(int w) {
    return 'Woche $w';
  }

  @override
  String timeline_emptyWeek(int week) {
    return 'In Woche $week gibt es nichts.';
  }

  @override
  String get timeline_noRelationship => 'Keine aktive Beziehung gefunden';

  @override
  String timeline_loadFailed(String error) {
    return 'Fehler beim Laden des Kalenders: $error';
  }

  @override
  String get timeline_momentSaved => 'Moment gespeichert.';

  @override
  String get timeline_addCalendar => 'Zum Kalender hinzufügen';

  @override
  String get timeline_addCalendarSub => 'Ein Termin: Abendessen um 7, der Zahnarzt, ein voller Nachmittag';

  @override
  String get timeline_startPlan => 'Einen Plan beginnen';

  @override
  String get timeline_startPlanSub => 'Listen, ein Budget und ein Countdown, in der Planung';

  @override
  String get timeline_logAMomentSub => 'Ein Meilenstein, ein Konflikt, ein Highlight ...';

  @override
  String get timeline_addReminder => 'Erinnerung hinzufügen';

  @override
  String get timeline_addReminderSub => 'Jahrestag, Geburtstag oder ein beliebiges Datum';

  @override
  String get timeline_iNoticed => 'Mir ist aufgefallen …';

  @override
  String get timeline_iNoticedSub => 'Ein Dankeschön für etwas Bestimmtes';

  @override
  String get timeline_shareWin => 'Einen Erfolg teilen';

  @override
  String get timeline_shareWinSub => 'Gute Neuigkeiten, groß oder klein';

  @override
  String timeline_addToDay(String date) {
    return 'Zum $date hinzufügen';
  }

  @override
  String get timeline_legendStory => 'Story';

  @override
  String get timeline_legendUpcoming => 'Anstehend';

  @override
  String get timeline_addToThisDay => 'Zu diesem Tag hinzufügen';

  @override
  String get timeline_whatsOn => 'Was ansteht';

  @override
  String get timeline_dayEmpty => 'Keine Momente oder Pläne an diesem Tag.';

  @override
  String get timeline_loadingDay => 'Dieser Tag wird geladen';

  @override
  String get timeline_loadingStories => 'Storys werden geladen';

  @override
  String get timeline_dayStoriesFailed => 'Die Storys dieses Tages konnten nicht geladen werden.';

  @override
  String get timeline_retry => 'Nochmal versuchen';

  @override
  String get timeline_monthStoriesFailed => 'Die Storys dieses Monats konnten nicht geladen werden.';

  @override
  String get timeline_loadingMonthStories => 'Storys dieses Monats werden geladen';

  @override
  String get timeline_edit => 'Bearbeiten';

  @override
  String get timeline_delete => 'Löschen';

  @override
  String get timeline_onlyYou => 'Nur du kannst das sehen';

  @override
  String get timeline_mood => 'Stimmung:';

  @override
  String timeline_loggedBy(String loggedByName) {
    return 'Festgehalten von: $loggedByName';
  }

  @override
  String get timeline_listEmptyTitle => 'Hier beginnt eure Beziehungsgeschichte.';

  @override
  String get timeline_listEmptySub => 'Halte deinen ersten Moment fest – einen Meilenstein, ein Highlight oder sogar einen Konflikt, den ihr gemeinsam gelöst habt.';

  @override
  String timeline_storiesFromDay(String label) {
    return 'Storys von diesem Tag, $label';
  }

  @override
  String get timeline_storiesWord => 'Storys';

  @override
  String get opinions_opinionWord => 'Meinung';

  @override
  String get opinions_report => 'Melden';

  @override
  String get opinions_hide => 'Diese Meinung ausblenden';

  @override
  String get opinions_hideSub => 'Du siehst sie nicht mehr in deinen Feeds';

  @override
  String get opinions_mute => 'Diese Person stummschalten';

  @override
  String get opinions_muteSub => 'Ihre Meinungen nicht mehr sehen';

  @override
  String get opinions_edit => 'Bearbeiten';

  @override
  String get opinions_editSub => 'Innerhalb von 15 Minuten nach dem Posten';

  @override
  String get opinions_copyText => 'Text kopieren';

  @override
  String get opinions_copied => 'In die Zwischenablage kopiert';

  @override
  String get opinions_delete => 'Löschen';

  @override
  String get opinions_reportThisOpinion => 'Diese Meinung melden';

  @override
  String get opinions_reportThanks24 => 'Danke. Wir sehen uns das innerhalb von 24 Stunden an.';

  @override
  String get opinions_unavailable => 'Diese Meinung ist nicht verfügbar.';

  @override
  String get opinions_tabOpinions => 'Meinungen';

  @override
  String get opinions_tabReposts => 'Reposts';

  @override
  String get opinions_tabBookmarks => 'Lesezeichen';

  @override
  String get opinions_signInNeeded => 'Melde dich an, um das zu tun';

  @override
  String get opinions_following => 'Du folgst jetzt.';

  @override
  String get opinions_unfollowFailed => 'Entfolgen hat nicht geklappt.';

  @override
  String get opinions_followFailed => 'Folgen hat nicht geklappt.';

  @override
  String get opinions_unfollow => 'Entfolgen';

  @override
  String get opinions_follow => 'Folgen';

  @override
  String get opinions_profileEmptyMine => 'Du hast noch keine Meinungen gepostet';

  @override
  String get opinions_noOpinionsYet => 'Noch keine Meinungen';

  @override
  String get opinions_nothingReposted => 'Noch nichts repostet';

  @override
  String get opinions_nothingRepostedSub => 'Tippe bei einer Meinung auf das Wiederholen-Symbol, um sie zu teilen und hier zu behalten.';

  @override
  String get opinions_nothingSaved => 'Noch nichts gespeichert';

  @override
  String get opinions_nothingSavedSub => 'Tippe bei einer Meinung auf das Lesezeichen, um sie für später hier zu behalten.';

  @override
  String get opinions_commentEditClosed => 'Dieser Kommentar kann nicht mehr bearbeitet werden – das 15-Minuten-Fenster ist vorbei.';

  @override
  String get opinions_commentLength => 'Ein Kommentar muss zwischen 1 und 5000 Zeichen lang sein.';

  @override
  String get opinions_editSaveFailed => 'Die Änderung konnte nicht gespeichert werden.';

  @override
  String get opinions_deleteCommentTitle => 'Diesen Kommentar löschen?';

  @override
  String get opinions_cannotUndo => 'Das lässt sich nicht rückgängig machen.';

  @override
  String opinions_postCommentFailed(String e) {
    return 'Kommentar konnte nicht gepostet werden: $e';
  }

  @override
  String get opinions_noComments => 'Noch keine Kommentare';

  @override
  String get opinions_noCommentsSub => 'Was denkst du? Sag gern deine Meinung';

  @override
  String get opinions_replyingTo => 'Antwort an';

  @override
  String get opinions_addComment => 'Kommentar hinzufügen ...';

  @override
  String get opinions_seeMore => 'Mehr anzeigen';

  @override
  String get opinions_cancel => 'Abbrechen';

  @override
  String get opinions_saving => 'Wird gespeichert …';

  @override
  String get opinions_save => 'Speichern';

  @override
  String get opinions_reply => 'Antworten';

  @override
  String get opinions_likeFailed => 'Dein Like konnte nicht aktualisiert werden.';

  @override
  String get opinions_reportThisComment => 'Diesen Kommentar melden';

  @override
  String get opinions_all => 'Alle';

  @override
  String get opinions_discoverEmptySub => 'Sei die erste Person, die ihre Gedanken teilt';

  @override
  String get opinions_writeFirst => 'Schreib deine erste Meinung';

  @override
  String get opinions_editOpinion => 'Meinung bearbeiten';

  @override
  String get opinions_editHint => 'Sag, was du meinst …';

  @override
  String get opinions_editRule => 'Bearbeiten ist innerhalb von 15 Minuten nach dem Posten möglich. Bearbeitete Beiträge zeigen die Kennzeichnung „bearbeitet“.';

  @override
  String get opinions_postEditClosed => 'Dieser Beitrag kann nicht mehr bearbeitet werden – das 15-Minuten-Fenster ist vorbei.';

  @override
  String get opinions_opinionLength => 'Deine Meinung muss zwischen 1 und 5000 Zeichen lang sein.';

  @override
  String opinions_charsLeft(int remaining) {
    return 'Noch $remaining Zeichen';
  }

  @override
  String get opinions_followingLoggedOutTitle => 'Keine Meinungen';

  @override
  String get opinions_followingLoggedOutSub => 'Melde dich an, um die Meinungen der Menschen zu sehen, denen du folgst';

  @override
  String get opinions_followingEmpty => 'Du folgst noch niemandem';

  @override
  String get opinions_followingEmptySub => 'Geh zu Entdecken, um Stimmen zu finden, die dich ansprechen';

  @override
  String get opinions_mutedTitle => 'Stummgeschaltet';

  @override
  String get opinions_noOneMuted => 'Niemand stummgeschaltet';

  @override
  String get opinions_noOneMutedSub => 'Schalte jemanden über das Menü bei seiner oder ihrer Meinung stumm, um die Beiträge nicht mehr in deinen Feeds zu sehen.';

  @override
  String opinions_mutedWhen(String mutedAt) {
    return 'Stummgeschaltet $mutedAt';
  }

  @override
  String get opinions_unmute => 'Stummschaltung aufheben';

  @override
  String get opinions_unmuted => 'Stummschaltung aufgehoben. Die Beiträge können wieder erscheinen.';

  @override
  String get opinions_unmuteFailed => 'Die Stummschaltung konnte nicht aufgehoben werden.';

  @override
  String get opinions_needPhonePost => 'Mach im Chat mit der Telefonnummer weiter, um eine Meinung zu posten.';

  @override
  String get opinions_needPhoneQuote => 'Mach im Chat mit der Telefonnummer weiter, um Meinungen zu zitieren.';

  @override
  String opinions_postFailed(String e) {
    return 'Posten fehlgeschlagen: $e';
  }

  @override
  String get opinions_post => 'Posten';

  @override
  String get opinions_composeHint => 'Was beschäftigt dich?';

  @override
  String get opinions_shareHonestly => 'Ehrlich teilen';

  @override
  String get opinions_shareHonestlySub => 'Meinungen sind ein öffentlicher Feed mit ehrlichen Gedanken über Beziehungen und Dating. Füge Tags hinzu, damit Menschen in derselben Situation ihn finden.';

  @override
  String get opinions_anonymous => 'Anonym von Grund auf';

  @override
  String get opinions_anonymousSub => 'Andere sehen nur dein Kürzel und deinen Beziehungsstatus zum Zeitpunkt des Postens – nie deinen Namen oder dein Foto. Lass Angaben weg, die dich oder deinen Partner erkennbar machen könnten.';

  @override
  String get opinions_quotes => 'Zitate';

  @override
  String get opinions_engagement => 'Interaktionen';

  @override
  String get opinions_noQuotes => 'Noch keine Zitate';

  @override
  String get opinions_noQuotesSub => 'Wenn jemand diese Meinung zitiert, um einen eigenen Gedanken hinzuzufügen, erscheint das hier.';

  @override
  String get opinions_noReposts => 'Noch keine Reposts';

  @override
  String get opinions_noRepostsSub => 'Wenn jemand diese Meinung repostet, erscheint die Person hier.';

  @override
  String get opinions_addTooltip => 'Meinung hinzufügen';

  @override
  String get opinions_tags => 'Tags';

  @override
  String get opinions_tabFollowing => 'Folge ich';

  @override
  String get opinions_tabDiscover => 'Entdecken';

  @override
  String get opinions_quoteTitle => 'Meinung zitieren';

  @override
  String get opinions_quoteHint => 'Füge deine Sicht hinzu …';

  @override
  String opinions_followingTag(String tag) {
    return 'Du folgst jetzt #$tag.';
  }

  @override
  String get opinions_unfollowTagFailed => 'Dem Tag konnte nicht entfolgt werden.';

  @override
  String get opinions_followTagFailed => 'Dem Tag konnte nicht gefolgt werden.';

  @override
  String opinions_noTagged(String tag) {
    return 'Keine Meinungen mit #$tag';
  }

  @override
  String get opinions_noTaggedSub => 'Versieh eine Meinung beim Posten mit diesem Tag, um den Anfang zu machen.';

  @override
  String get opinions_findByTag => 'Meinungen über einen Tag finden';

  @override
  String get opinions_noMatchingTag => 'Kein passender Tag';

  @override
  String get opinions_noMatchingTagSub => 'Tags sind eine feste Liste, es gibt also nur diese Themen.';

  @override
  String get opinions_hidden => 'Ausgeblendet. Du siehst das nicht mehr.';

  @override
  String get opinions_hideFailed => 'Das konnte nicht ausgeblendet werden.';

  @override
  String get opinions_muted => 'Du siehst keine Beiträge dieser Person mehr.';

  @override
  String get opinions_muteFailed => 'Die Person konnte nicht stummgeschaltet werden.';

  @override
  String get opinions_unsaveFailed => 'Das konnte nicht aus den Lesezeichen entfernt werden.';

  @override
  String get opinions_saveFailed => 'Das konnte nicht gespeichert werden.';

  @override
  String get opinions_repostOwn => 'Du kannst deine eigene Meinung nicht reposten.';

  @override
  String get opinions_unrepostFailed => 'Der Repost konnte nicht rückgängig gemacht werden.';

  @override
  String get opinions_repostFailed => 'Das konnte nicht repostet werden.';

  @override
  String get opinions_reactOwn => 'Du kannst nicht auf deine eigene Meinung reagieren.';

  @override
  String get opinions_someone => 'Jemand';

  @override
  String get opinions_quotedGone => 'Diese Meinung ist nicht mehr verfügbar';

  @override
  String opinions_followersSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Follower',
      one: ' Follower',
    );
    return '$_temp0';
  }

  @override
  String opinions_commentsSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Kommentare',
      one: ' Kommentar',
    );
    return '$_temp0';
  }

  @override
  String opinions_agoWeeks(int n) {
    return 'vor $n Wo.';
  }

  @override
  String opinions_agoDays(int n) {
    return 'vor $n T.';
  }

  @override
  String opinions_agoHours(int n) {
    return 'vor $n Std.';
  }

  @override
  String opinions_agoMinutes(int n) {
    return 'vor $n Min.';
  }

  @override
  String get opinions_justNow => 'gerade eben';

  @override
  String get opinions_reasonRealPerson => 'Nennt eine reale Person';

  @override
  String get opinions_reasonHarmful => 'Schädliche oder gefährliche Inhalte';

  @override
  String get opinions_reasonExplicit => 'Explizite sexuelle Inhalte';

  @override
  String get opinions_reasonHate => 'Hassrede oder Diskriminierung';

  @override
  String get opinions_reasonSpam => 'Spam';

  @override
  String get opinions_reasonOther => 'Sonstiges';

  @override
  String get stories_prepTooLong => 'Das Video ist länger als eine Minute.';

  @override
  String get stories_prepTooShort => 'Das Video ist zu kurz. Halte etwas länger gedrückt.';

  @override
  String stories_prepCouldntPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Das Foto konnte nicht vorbereitet werden. Versuche es noch einmal.',
        'other': 'Das Video konnte nicht vorbereitet werden. Versuche es noch einmal.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepNotSavedTry(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Das Foto wurde nicht gespeichert. Versuche es noch einmal.',
        'other': 'Das Video wurde nicht gespeichert. Versuche es noch einmal.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntRead(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Das Foto konnte nicht gelesen werden. Versuche es noch einmal.',
        'other': 'Das Video konnte nicht gelesen werden. Versuche es noch einmal.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntSave(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Das Foto konnte nicht gespeichert werden. Versuche es noch einmal.',
        'other': 'Das Video konnte nicht gespeichert werden. Versuche es noch einmal.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_placeDropped => 'Ohne Ort geteilt. Wir konnten nicht rechtzeitig herausfinden, wo du bist.';

  @override
  String get stories_signInToShare => 'Melde dich erneut an, um eine Story zu teilen.';

  @override
  String get stories_couldNotPost => 'Das konnte nicht gepostet werden.';

  @override
  String stories_retryPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Das Foto konnte nicht vorbereitet werden. Tippe auf Teilen, um es noch einmal zu versuchen.',
        'other': 'Das Video konnte nicht vorbereitet werden. Tippe auf Teilen, um es noch einmal zu versuchen.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_noticePlaceDropped => 'Deine Story wurde ohne Ort geteilt. Wir konnten nicht rechtzeitig herausfinden, wo du bist.';

  @override
  String get stories_noticeTooLong => 'Deine Story wurde nicht geteilt. Das Video ist länger als eine Minute. Nimm ein kürzeres auf, um es zu teilen.';

  @override
  String get stories_noticeTooShort => 'Deine Story wurde nicht geteilt. Das Video war zu kurz. Halte beim nächsten Mal etwas länger gedrückt.';

  @override
  String stories_noticePrepared(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Deine Story wurde nicht geteilt. Das Foto konnte nicht vorbereitet werden. Nimm es noch einmal auf, um es zu teilen.',
        'other': 'Deine Story wurde nicht geteilt. Das Video konnte nicht vorbereitet werden. Nimm es noch einmal auf, um es zu teilen.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSaved(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Deine Story wurde nicht geteilt. Das Foto wurde nicht gespeichert. Nimm es noch einmal auf, um es zu teilen.',
        'other': 'Deine Story wurde nicht geteilt. Das Video wurde nicht gespeichert. Nimm es noch einmal auf, um es zu teilen.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeUnreadable(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Deine Story wurde nicht geteilt. Das Foto konnte nicht gelesen werden. Nimm es noch einmal auf, um es zu teilen.',
        'other': 'Deine Story wurde nicht geteilt. Das Video konnte nicht gelesen werden. Nimm es noch einmal auf, um es zu teilen.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSavedAfter(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Deine Story wurde nicht geteilt. Das Foto konnte nicht gespeichert werden. Nimm es noch einmal auf, um es zu teilen.',
        'other': 'Deine Story wurde nicht geteilt. Das Video konnte nicht gespeichert werden. Nimm es noch einmal auf, um es zu teilen.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeOther(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Deine Story wurde nicht geteilt. Beim Vorbereiten des Fotos ist etwas schiefgegangen. Nimm es noch einmal auf, um es zu teilen.',
        'other': 'Deine Story wurde nicht geteilt. Beim Vorbereiten des Videos ist etwas schiefgegangen. Nimm es noch einmal auf, um es zu teilen.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outMissing(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Dieses Foto ist nicht mehr auf diesem Handy.',
        'other': 'Dieses Video ist nicht mehr auf diesem Handy.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outTooLarge(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Dieses Foto ist zu groß zum Posten.',
        'other': 'Dieses Video ist zu groß zum Posten.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outRejected(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Dieses Foto kann nicht gepostet werden.',
        'other': 'Dieses Video kann nicht gepostet werden.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outForbidden => 'Du kannst in dieser Story nicht mehr posten.';

  @override
  String stories_outInvalid(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Dieses Foto konnte nicht gepostet werden.',
        'other': 'Dieses Video konnte nicht gepostet werden.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outSlow(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Deine Verbindung war zu langsam, um dieses Foto zu posten. Versuche es noch einmal im WLAN.',
        'other': 'Deine Verbindung war zu langsam, um dieses Video zu posten. Versuche es noch einmal im WLAN.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outSignIn => 'Melde dich erneut an, um deine Story zu posten.';

  @override
  String get stories_outDefault => 'Deine Story konnte nicht gepostet werden.';

  @override
  String get stories_pendingStuck => 'Deine Story wird weiter zu posten versucht. Sie wurde vielleicht schon gepostet, schau also in deiner Story nach.';

  @override
  String get stories_pendingWaiting => 'Warte auf eine Verbindung. Deine Story wird gepostet, sobald du wieder online bist.';

  @override
  String get stories_posting => 'Deine Story wird gepostet …';

  @override
  String get stories_ringAdd => 'Zu deiner Story hinzufügen';

  @override
  String stories_ringMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Beiträge',
      one: '1 Beitrag',
    );
    return 'Deine Story, $_temp0';
  }

  @override
  String stories_ringPostingCount(int posted) {
    return 'Deine Story, wird gepostet, $posted gepostet';
  }

  @override
  String get stories_ringPosting => 'Deine Story, wird gepostet';

  @override
  String stories_ringPartnerAllSeen(String name, int active) {
    String _temp0 = intl.Intl.pluralLogic(
      active,
      locale: localeName,
      other: '$active Beiträge',
      one: '1 Beitrag',
    );
    return 'Story von $name, $_temp0, alle gesehen';
  }

  @override
  String stories_ringPartnerNew(String name, int fresh, int active) {
    return 'Story von $name, $fresh neu von $active';
  }

  @override
  String stories_dayRingMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Beiträge',
      one: '1 Beitrag',
    );
    return 'Deine Storys von diesem Tag, $_temp0';
  }

  @override
  String stories_dayRingPartner(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Beiträge',
      one: '1 Beitrag',
    );
    return 'Storys von $name von diesem Tag, $_temp0';
  }

  @override
  String stories_dayRingPartnerUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Beiträge',
      one: '1 Beitrag',
    );
    return 'Storys deines Partners von diesem Tag, $_temp0';
  }

  @override
  String get stories_ringsOffline => 'Du bist offline';

  @override
  String get stories_ringsRefreshFailed => 'Deine Storys konnten nicht aktualisiert werden';

  @override
  String get stories_ringsLoadFailed => 'Deine Storys konnten nicht geladen werden';

  @override
  String get stories_ringsShowingLast => 'Zeigt die letzten, die dieses Handy gesehen hat.';

  @override
  String get stories_ringsTryAgain => 'Versuche es gleich noch einmal.';

  @override
  String get stories_ringsLoadOnline => 'Sie werden geladen, sobald du wieder online bist.';

  @override
  String get stories_stillPosting => 'Wird noch gepostet. Gleich ist sie da.';

  @override
  String stories_orphaned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Storys für eine frühere Beziehung konnten nicht gepostet werden.',
      one: 'Eine Story für eine frühere Beziehung konnte nicht gepostet werden.',
    );
    return '$_temp0';
  }

  @override
  String stories_countStories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Storys',
      one: '1 Story',
    );
    return '$_temp0';
  }

  @override
  String get stories_pastOpenAgain => 'Dieser Raum ist wieder offen. Lösche diese im Kalender.';

  @override
  String get stories_pastDeleteFailed => 'Löschen nicht möglich. Bitte versuche es noch einmal.';

  @override
  String get stories_pastDeleteOffline => 'Löschen nicht möglich. Prüfe deine Verbindung und versuche es dann noch einmal.';

  @override
  String get stories_pastTitle => 'Deine Storys aus früheren Kapiteln';

  @override
  String stories_pastSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Storys',
      one: '1 Story',
    );
    return '$_temp0, die nur du sehen und löschen kannst';
  }

  @override
  String get stories_pastIntro => 'Storys, die du in einem gemeinsamen Raum gepostet hast, der pausiert ist oder beendet wurde. Niemand kann sie jetzt sehen. Sie bleiben, bis du sie löschst; ein beendeter Raum wird mit seinen Storys 12 Monate nach dem Abschluss gelöscht.';

  @override
  String get stories_loadingYours => 'Deine Storys werden geladen';

  @override
  String get stories_loadYoursFailed => 'Deine Storys konnten nicht geladen werden.';

  @override
  String get stories_tryAgain => 'Nochmal versuchen';

  @override
  String get stories_pastNothingLeft => 'Hier ist nichts mehr.';

  @override
  String get stories_pastScreenTitle => 'Storys aus früheren Kapiteln';

  @override
  String get stories_pastDeleteTitle => 'Diese Storys löschen?';

  @override
  String stories_pastDeleteCanDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deine $count Storys aus diesem Raum werden endgültig gelöscht.',
      one: 'Deine Story aus diesem Raum wird endgültig gelöscht.',
    );
    return '$_temp0 Wenn du eine Kopie möchtest, lade zuerst deine Daten herunter.';
  }

  @override
  String stories_pastDeleteNoDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deine $count Storys aus diesem Raum werden endgültig gelöscht.',
      one: 'Deine Story aus diesem Raum wird endgültig gelöscht.',
    );
    return 'Diese können nicht mehr heruntergeladen werden. $_temp0';
  }

  @override
  String get stories_delete => 'Löschen';

  @override
  String get stories_pastDeleted => 'Gelöscht.';

  @override
  String stories_pastNotAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Storys sind',
      one: '1 Story ist',
    );
    return 'Nicht alles gelöscht: $_temp0 noch übrig. Versuche es noch einmal.';
  }

  @override
  String get stories_pastDeleteOneTitle => 'Diese Story löschen?';

  @override
  String get stories_pastDeleteOneBody => 'Sie wird endgültig gelöscht.';

  @override
  String stories_pastRange(String first, String last) {
    return '$first bis $last';
  }

  @override
  String get stories_pastDeleting => 'Wird gelöscht …';

  @override
  String stories_pastDeleteAll(int count) {
    return 'Alle $count löschen';
  }

  @override
  String get stories_pastDeletingSem => 'Deine Storys werden gelöscht';

  @override
  String stories_pastDeleteAllSem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Storys',
      one: '1 Story',
    );
    return 'Alle $_temp0 löschen';
  }

  @override
  String get stories_hideThem => 'Ausblenden';

  @override
  String get stories_seeThem => 'Ansehen';

  @override
  String get stories_couldntLoadThem => 'Sie konnten nicht geladen werden.';

  @override
  String get stories_video => 'Video';

  @override
  String get stories_photo => 'Foto';

  @override
  String get stories_deleting => 'Wird gelöscht';

  @override
  String stories_pastDeleteItem(String kind, String date) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'video': 'Das Video vom $date löschen',
        'other': 'Das Foto vom $date löschen',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_chapterPaused => 'Ein pausierter Raum';

  @override
  String get stories_chapterClosed => 'Ein Raum, der geschlossen wurde';

  @override
  String stories_chapterEnded(String date) {
    return 'Ein Raum, der am $date endete';
  }

  @override
  String stories_discardTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Dieses Foto verwerfen?',
        'other': 'Dieses Video verwerfen?',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_discardBody => 'Es wurde nicht geteilt.';

  @override
  String get stories_keep => 'Behalten';

  @override
  String get stories_discard => 'Verwerfen';

  @override
  String get stories_camSaveFailed => 'Das konnte nicht gespeichert werden. Versuche es noch einmal.';

  @override
  String get stories_replyStillHere => 'Diese Story ist nicht mehr verfügbar. Deine Antwort ist noch da.';

  @override
  String stories_progressOf(int current, int total) {
    return 'Story $current von $total';
  }

  @override
  String get stories_paused => 'Pausiert';

  @override
  String get stories_playing => 'Wiedergabe';

  @override
  String get stories_deleteStoryTitle => 'Diese Story löschen?';

  @override
  String get stories_deleteStoryBody => 'Dadurch wird sie dauerhaft aus dem Reel und dem Kalender entfernt. Das lässt sich nicht rückgängig machen.';

  @override
  String get stories_cancel => 'Abbrechen';

  @override
  String get stories_deleteFailed => 'Diese Story konnte nicht gelöscht werden.';

  @override
  String get stories_removePlaceTitle => 'Von unserer Karte entfernen?';

  @override
  String get stories_removePlaceBody => 'Die Story bleibt. Ihr Ort wird endgültig entfernt.';

  @override
  String get stories_remove => 'Entfernen';

  @override
  String get stories_removePlaceFailed => 'Der Ort konnte nicht entfernt werden. Versuche es noch einmal.';

  @override
  String get stories_replySent => 'Antwort gesendet';

  @override
  String get stories_replyFailed => 'Deine Antwort konnte nicht gesendet werden.';

  @override
  String get stories_you => 'Du';

  @override
  String get stories_partner => 'Partner';

  @override
  String get stories_removeFromMap => 'Von der Karte entfernen';

  @override
  String get stories_deleteStory => 'Diese Story löschen';

  @override
  String get stories_closeStory => 'Story schließen';

  @override
  String get stories_replyHint => 'Auf Story antworten ...';

  @override
  String get stories_sendReply => 'Antwort senden';

  @override
  String get stories_viewer => 'Story-Ansicht';

  @override
  String get stories_viewerHintIos => 'Wische nach oben oder rechts für die nächste Story, nach unten oder links für die vorherige. Zum Pausieren oder Abspielen nutze die Aktion „Story pausieren“.';

  @override
  String get stories_viewerHintOther => 'Wische nach oben oder rechts für die nächste Story, nach unten oder links für die vorherige. Tippe doppelt und halte, um zu pausieren oder abzuspielen.';

  @override
  String get stories_playStory => 'Story abspielen';

  @override
  String get stories_pauseStory => 'Story pausieren';

  @override
  String get stories_loadStoryFailed => 'Diese Story konnte nicht geladen werden.';

  @override
  String get stories_retry => 'Nochmal versuchen';

  @override
  String get stories_next => 'Weiter';

  @override
  String get stories_noneToShow => 'Keine Storys zum Anzeigen.';

  @override
  String get stories_alreadyPosted => 'Sie wurde bereits gepostet. Du kannst sie aus deiner Story löschen.';

  @override
  String get stories_mayHavePosted => 'Sie wurde vielleicht schon gepostet – schau in deiner Story nach.';

  @override
  String get stories_discardStuckBody => 'Sie wurde vielleicht schon gepostet. Schau zuerst in deiner Story nach. Wenn nicht, kann sie nicht wiederhergestellt werden.';

  @override
  String get stories_cancelStoryTitle => 'Diese Story abbrechen?';

  @override
  String get stories_cancelStoryBody => 'Sie wurde noch nicht gepostet.';

  @override
  String get stories_keepPosting => 'Weiter posten';

  @override
  String get stories_cancelStory => 'Story abbrechen';

  @override
  String get stories_discardNotPosted => 'Sie wurde nicht gepostet und kann nicht wiederhergestellt werden.';

  @override
  String get stories_discardOneTitle => 'Diese Story verwerfen?';

  @override
  String get stories_discardManyTitle => 'Diese Storys verwerfen?';

  @override
  String get stories_discardManyBody => 'Sie wurden nicht gepostet und können nicht wiederhergestellt werden.';

  @override
  String get stories_justNow => 'Gerade eben';

  @override
  String stories_minutesShort(int n) {
    return '$n Min.';
  }

  @override
  String stories_hoursShort(int n) {
    return '$n Std.';
  }

  @override
  String get stories_seen => 'Gesehen';

  @override
  String stories_seenBy(String name) {
    return 'Gesehen von $name';
  }

  @override
  String get stories_reviewPhoto => 'Dein Foto, noch nicht geteilt';

  @override
  String get stories_reviewVideo => 'Dein Video, noch nicht geteilt';

  @override
  String get stories_retake => 'Neu aufnehmen';

  @override
  String get stories_share => 'Teilen';

  @override
  String get stories_sharing => 'Wird geteilt …';

  @override
  String stories_spokenPostedDateTime(String date, String time) {
    return 'gepostet am $date um $time';
  }

  @override
  String stories_spokenPostedAt(String time) {
    return 'gepostet um $time';
  }

  @override
  String get stories_spokenJustNow => 'gerade eben';

  @override
  String stories_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Minuten',
      one: 'vor 1 Minute',
    );
    return '$_temp0';
  }

  @override
  String stories_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Stunden',
      one: 'vor 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String get stories_ok => 'OK';

  @override
  String get ai_ideas => 'Ideen';

  @override
  String get ai_nearby => 'In der Nähe';

  @override
  String get ai_justMe => 'Nur ich';

  @override
  String get ai_bothOfUs => 'Wir beide';

  @override
  String get ai_start => 'Starten';

  @override
  String get ai_approveAndStart => 'Freigeben und starten';

  @override
  String get ai_reviewAgain => 'Noch einmal prüfen';

  @override
  String get ai_checkAgain => 'Erneut prüfen';

  @override
  String get ai_shareToChat => 'Im Chat teilen';

  @override
  String get ai_shareWithPartner => 'Mit deinem Partner teilen';

  @override
  String get ai_discard => 'Verwerfen';

  @override
  String get ai_endSession => 'Sitzung beenden';

  @override
  String get ai_includeRecent => 'Letzte Nachrichten einbeziehen';

  @override
  String get ai_shortened => 'Gekürzt';

  @override
  String get ai_waitingPartnerApprove => 'Warte darauf, dass dein Partner zustimmt.';

  @override
  String get ai_contextChanged => 'Der Kontext hat sich geändert. Prüfe ihn vor dem Start noch einmal.';

  @override
  String get ai_emptyTranscript => 'Hier ist noch nichts. Frag unten nach etwas.';

  @override
  String get ai_sessionEnded => 'Diese Sitzung ist beendet.';

  @override
  String get ai_sessionsUnavailable => 'Sitzungen sind gerade nicht verfügbar.';

  @override
  String get ai_genericRedirect => 'Ich kann bei Ideen oder Orten in der Nähe helfen. Möchtest du eines davon probieren?';

  @override
  String get ai_supportResources => 'Hilfsangebote';

  @override
  String get ai_ok => 'OK';

  @override
  String get ai_whatKind => 'Was für eine?';

  @override
  String get ai_whoCanSee => 'Wer kann es sehen?';

  @override
  String get ai_reviewWhatAttuneSees => 'Prüfe, was Attune sehen wird';

  @override
  String get ai_onlyYouCanSee => 'Nur du kannst das sehen';

  @override
  String get ai_askForSomething => 'Frag nach etwas';

  @override
  String get ai_draftExpired => 'Dieser Vorschlag ist abgelaufen – frag noch einmal';

  @override
  String get ai_nearbyDisclosure => 'Attune verwendet deinen ungefähren Standort, um Orte in der Nähe vorzuschlagen. Er wird nur für diese Anfrage verwendet und nicht gespeichert.';

  @override
  String get ai_allow => 'Erlauben';

  @override
  String get ai_anythingSpecific => 'Etwas Bestimmtes? (optional)';

  @override
  String get ai_ideasHint => 'z. B. etwas Entspanntes, drinnen';

  @override
  String get ai_generate => 'Erstellen';

  @override
  String get ai_privatePreview => 'Private Vorschau – nur du kannst das sehen';

  @override
  String get ai_shareInChat => 'Im Chat teilen';

  @override
  String get ai_editAsMine => 'Als meine Nachricht bearbeiten';

  @override
  String get ai_close => 'Schließen';

  @override
  String get ai_getIdeas => 'Ideen holen';

  @override
  String get ai_uncertaintyFraming => 'Attune kann nicht wissen, was dein Partner gemeint hat. Das sind mögliche Deutungen, keine Antwort.';

  @override
  String get ai_cannotReadMessage => 'Attune kann zu dieser Nachricht keine Deutung anbieten.';

  @override
  String get ai_understandFooter => 'Das sind Vermutungen allein aus den Worten. Nur die Person selbst weiß, was gemeint war. Wenn es um Vertrauen geht, hilft ein geschulter Blick von außen mehr als eine Deutung.';

  @override
  String get ai_possibleWaysToRead => 'Mögliche Deutungen';

  @override
  String get ai_readCleared => 'Diese Deutung wurde gelöscht, als du Attune verlassen hast, damit sie privat bleibt.';

  @override
  String get ai_readItAgain => 'Noch einmal deuten';

  @override
  String get ai_possibleReadings => 'Mögliche Deutungen';

  @override
  String get ai_youCouldSay => 'Du könntest sagen';

  @override
  String get ai_safetyResources => 'Sicherheitshilfen';

  @override
  String get ai_trainedPerspective => 'Ein geschulter Blick von außen';

  @override
  String get ai_shippedSafetyLine => 'Wenn sich etwas nicht sicher anfühlt, können diese Kontakte und Planungshilfen nützlich sein.';

  @override
  String get ai_boundaryLine => 'Ein Nein ist für sich allein vollständig. Wenn du mehr verstehen möchtest, frag nach, wenn ihr beide ruhig seid.';

  @override
  String get ai_seeSupportOptions => 'Hilfsangebote ansehen';

  @override
  String get ai_partnerStruggling => 'Wenn dein Partner es schwer hat';

  @override
  String get ai_supporterDraft => '[DRAFT] Wenn die Person gerade in Gefahr sein könnte, ruf die örtliche Notrufnummer an oder bleib bei ihr und hol Hilfe.';

  @override
  String get ai_writerDraft => '[DRAFT] Es klingt, als würdest du gerade etwas Schweres durchmachen. Du musst damit nicht allein fertigwerden.';

  @override
  String get ai_askAttune => 'Attune fragen';

  @override
  String get ai_askLoadError => '„Attune fragen“ konnte gerade nicht geladen werden.';

  @override
  String get ai_bothMustAgree => 'Ihr müsst beide zustimmen, bevor ihr „Attune fragen“ nutzen könnt.';

  @override
  String get ai_reviewContinue => 'Prüfen und weiter';

  @override
  String get ai_waitingPartnerConsent => 'Warte auf die Einwilligung deines Partners';

  @override
  String get ai_getIdeasSubtitle => 'Erstelle Vorschläge, die du ansehen und dann teilen kannst.';

  @override
  String get ai_possibleWaysSubtitle => 'Nur für dich. Attune kann nicht wissen, was dein Partner gemeint hat.';

  @override
  String get ai_ideasSubtitle => 'Ideen für Date-Themen, Aktivitäten und Geschenke sammeln.';

  @override
  String get ai_nearbySubtitle => 'Finde echte Orte rund um einen Ort deiner Wahl.';

  @override
  String get ai_consentTitle => 'KI-Unterstützung';

  @override
  String get ai_consentLoadError => 'Die Einstellungen zur KI-Unterstützung konnten gerade nicht geladen werden.';

  @override
  String get ai_consentRecordError => 'Deine Einwilligung konnte nicht gespeichert werden. Bitte versuche es noch einmal.';

  @override
  String get ai_consentWithdrawError => 'Die Einwilligung konnte nicht widerrufen werden. Bitte versuche es noch einmal.';

  @override
  String get ai_withdrawTitle => 'Einwilligung zur KI-Unterstützung widerrufen?';

  @override
  String get ai_withdrawMessage => 'Weder du noch dein Partner könnt „Attune fragen“ nutzen, bis die Einwilligung wieder erteilt wird.';

  @override
  String get ai_withdraw => 'Widerrufen';

  @override
  String get ai_cancel => 'Abbrechen';

  @override
  String get ai_consentDisclosure => '„Attune fragen“ sendet den Text der Nachricht, die du auswählst, und deine Antwort, falls du eine sendest, an einen KI-Anbieter eines Drittanbieters, damit dieser Ideen oder eine private Deutung zu einer Nachricht erstellen kann. Dieser Text wird nie zum Training der Modelle des Anbieters verwendet und vom Anbieter nicht länger gespeichert, als nötig ist, um das Ergebnis zurückzugeben. Beide Partner in dieser Beziehung müssen zustimmen, bevor ihr „Attune fragen“ für irgendeine Nachricht nutzen könnt.';

  @override
  String ai_policyVersion(String version) {
    return 'Richtlinienversion $version';
  }

  @override
  String get ai_decline => 'Ablehnen';

  @override
  String get ai_iUnderstand => 'Ich verstehe';

  @override
  String get ai_youGrantedConsent => 'Du hast deine Einwilligung erteilt.';

  @override
  String get ai_withdrawConsent => 'Einwilligung widerrufen';

  @override
  String get ai_attuneSuggestion => 'Vorschlag von Attune';

  @override
  String get ai_placesByMapbox => 'Orte von Mapbox';

  @override
  String get ai_addedToPlanning => 'Zur Planung hinzugefügt';

  @override
  String get ai_addEventToPlanning => 'Termin zur Planung hinzufügen';

  @override
  String get ai_addTaskToPlanning => 'Aufgabe zur Planung hinzufügen';

  @override
  String get ai_errApprovalRequired => 'Gib den Kontext frei, bevor du nach etwas fragst.';

  @override
  String get ai_errBusy => 'Wird schon bearbeitet – einen Moment.';

  @override
  String get ai_errRequestConflict => 'Diese Anfrage wurde schon mit anderen Angaben gesendet.';

  @override
  String get ai_errLimitReached => 'Du hast das Limit vorerst erreicht – versuche es später noch einmal.';

  @override
  String ai_errTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Versuche es in $seconds Sekunden noch einmal.',
      one: 'Versuche es in 1 Sekunde noch einmal.',
    );
    return '$_temp0';
  }

  @override
  String get ai_errTryAgainLater => 'Versuche es später noch einmal.';

  @override
  String get ai_errConsentWaiting => 'Warte auf die Einwilligung deines Partners.';

  @override
  String get ai_errSessionGone => 'Diese Sitzung ist nicht mehr verfügbar.';

  @override
  String get ai_errContextTooLarge => 'Es gibt zu viel Kontext – schalte die letzten Nachrichten aus und versuche es noch einmal.';

  @override
  String get ai_errOverloaded => 'Attune ist ausgelastet – versuche es gleich noch einmal.';

  @override
  String get ai_errLocationNeeded => 'Für Orte in der Nähe wird der Standort gebraucht.';

  @override
  String get ai_errLocationStale => 'Diese Standortangabe ist veraltet – versuche es noch einmal.';

  @override
  String get ai_errRequestFailed => 'Das hat nicht geklappt – versuche es noch einmal.';

  @override
  String get ai_errProviderUnreachable => 'Attune konnte seinen Anbieter nicht erreichen – versuche es noch einmal.';

  @override
  String get ai_errResultGone => 'Dieses Ergebnis ist nicht mehr verfügbar.';

  @override
  String get ai_errInvalid => 'Etwas an dieser Anfrage war ungültig.';

  @override
  String get ai_errGeneric => 'Etwas ist schiefgelaufen – versuche es noch einmal.';

  @override
  String get ai_errLocationRequired => 'Für Vorschläge in der Nähe wird der Standort benötigt.';

  @override
  String get ai_errNothingNearby => 'In der Nähe wurde nichts gefunden – versuche es noch einmal.';

  @override
  String get ai_errMessageGone => 'Diese Nachricht ist nicht mehr verfügbar.';

  @override
  String get ai_errCannotHelp => 'Bei dieser Anfrage kann Attune nicht helfen.';

  @override
  String get ai_errSignIn => 'Bitte melde dich an und versuche es noch einmal.';

  @override
  String get ai_errResultGoneTryAgain => 'Dieses Ergebnis ist nicht mehr verfügbar – versuche es noch einmal.';

  @override
  String ai_instructionTooLong(int max) {
    return 'Halte es unter $max Zeichen';
  }
}
