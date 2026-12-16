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
  String get planning_errClosed => 'Die Planung ist für diese Beziehung geschlossen.';

  @override
  String get planning_errSignInAgain => 'Bitte melde dich erneut an, um weiter zu planen.';

  @override
  String get planning_errRemovedByPartner => 'Das wurde von deinem Partner entfernt.';

  @override
  String get planning_errPartnerChangedThis => 'Dein Partner hat das gerade geändert.';

  @override
  String get planning_errLimitBlocksPerEntry => 'Diese Seite ist voll. Entferne einen Block, um einen neuen hinzuzufügen.';

  @override
  String get planning_errLimitItemsPerBlock => 'Diese Liste ist voll. Beginne eine neue Liste, um mehr hinzuzufügen.';

  @override
  String get planning_errLimitCategories => 'Du hast die maximale Anzahl an Kategorien erreicht. Blende zuerst eine aus oder lösche sie.';

  @override
  String get planning_errLimitTextTooLong => 'Der Text ist zu lang. Teile ihn auf zwei Blöcke auf.';

  @override
  String get planning_errLimitPinned => 'Du kannst hier bis zu 20 Pläne anheften. Löse zuerst einen, um diesen anzuheften.';

  @override
  String get planning_errLimitTableRows => 'Diese Tabelle ist voll (500 Zeilen). Beginne eine neue Tabelle, um mehr hinzuzufügen.';

  @override
  String get planning_errLimitContributions => 'Dieses Ziel ist voll (5.000 Einträge). Beginne ein neues, um weiterzumachen.';

  @override
  String get planning_errHabitDayTaken => 'Für diesen Tag ist es schon gezählt.';

  @override
  String get planning_errPickDuplicate => 'Das steht schon auf der Liste.';

  @override
  String get planning_errGoalBelowZero => 'Damit würde dieses Ziel unter null fallen. Nimm zuerst eine Zeile „Abgezogen“ zurück.';

  @override
  String get planning_errLimitPhotos => 'Ein Fotoblock fasst 10 Fotos. Füge einen weiteren Fotoblock hinzu.';

  @override
  String get planning_errLimitGeneric => 'Das liegt über dem Limit. Kürze es und versuche es noch einmal.';

  @override
  String get planning_errInvalidTitle => 'Gib einen Titel ein (bis zu 120 Zeichen).';

  @override
  String get planning_errInvalidName => 'Gib einen Namen ein (bis zu 40 Zeichen).';

  @override
  String get planning_errInvalidText => 'Schreib etwas (bis zu 500 Zeichen).';

  @override
  String get planning_errInvalidAttribute => 'Manche Formatierungen werden nicht unterstützt. Entferne sie und speichere noch einmal.';

  @override
  String get planning_errInvalidUrl => 'Gib eine Webadresse ein, die mit http:// oder https:// beginnt.';

  @override
  String get planning_errInvalidAmount => 'Gib ein, wofür es war, und einen Betrag wie 12.50.';

  @override
  String get planning_errInvalidSplitShare => 'Der Anteil der anderen Person kann nicht höher sein als der Betrag.';

  @override
  String get planning_errInvalidSplitPct => 'Gib einen Prozentwert von 0 bis 100 ein';

  @override
  String get planning_errInvalidRepeat => 'Eine Rechnung kann sich nur jeden Monat wiederholen.';

  @override
  String get planning_errInvalidLabel => 'Gib einen Namen ein (bis zu 120 Zeichen).';

  @override
  String get planning_errInvalidCurrency => 'Wähle eine Währung.';

  @override
  String get planning_errInvalidColumns => 'Gib jeder Spalte einen Namen (bis zu 40 Zeichen).';

  @override
  String get planning_errInvalidPhoto => 'Das Foto konnte nicht hinzugefügt werden. Versuche ein anderes.';

  @override
  String get planning_errInvalidGeneric => 'Das konnte nicht gespeichert werden. Prüfe es und versuche es noch einmal.';

  @override
  String get planning_errNetworkError => 'Attune ist nicht erreichbar. Überprüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get planning_errPlusRequired => 'Das gehört zu Plus.';

  @override
  String get planning_homeSearchTooltip => 'Pläne durchsuchen';

  @override
  String get planning_homeAboutTooltip => 'Über das Paartagebuch';

  @override
  String get planning_homeTabPlanning => 'Planung';

  @override
  String get planning_homeTabCalendar => 'Kalender';

  @override
  String get planning_homeLoadingCategories => 'Kategorien werden geladen';

  @override
  String planning_homeHiddenCount(int count) {
    return 'Ausgeblendet ($count)';
  }

  @override
  String get planning_homeNewCategory => 'Neue Kategorie';

  @override
  String get planning_homeSharedTitle => 'Von euch beiden geteilt';

  @override
  String get planning_homeSharedBody => 'Alles hier ist geteilt: Ihr könnt beide jeden Plan hinzufügen, bearbeiten oder löschen, und ihr seht beide jede Änderung. Für Gedanken nur für dich nutze dein Reflexionstagebuch – nur du kannst es sehen.';

  @override
  String get planning_homeDoneTitle => 'Mit einem Plan fertig?';

  @override
  String get planning_homeDoneBody => 'Markiere ihn als erledigt oder wähle in seinem Menü „Sanft weglegen“, um ihn leise zu archivieren – niemand wird benachrichtigt, seine Erinnerungen enden, und „Wieder öffnen“ holt ihn zurück.';

  @override
  String get planning_homeStartFromIdea => 'Mit einer Idee beginnen';

  @override
  String get planning_homeSuggestedForYou => 'Für dich vorgeschlagen';

  @override
  String get planning_homeMoreIdeas => 'Weitere Ideen';

  @override
  String get planning_homeBlankCategory => 'Leere Kategorie';

  @override
  String get planning_homeBlankCategoryHint => 'Gib ihr einen Namen und baue die Vorlage selbst';

  @override
  String get planning_homeLoadingIdeas => 'Ideen werden geladen';

  @override
  String get planning_homeIdeasError => 'Die Ideen konnten nicht geladen werden. Du kannst trotzdem eine leere Kategorie beginnen.';

  @override
  String get planning_homeOpeningMap => 'Karte wird geöffnet …';

  @override
  String get planning_newPlanDatesHelp => 'Eure Daten';

  @override
  String get planning_newPlanWhereTitle => 'Wohin geht ihr?';

  @override
  String get planning_newPlanWhenTitle => 'Wann ist der Tag?';

  @override
  String get planning_newPlanCreate => 'Erstellen';

  @override
  String get planning_newPlanNext => 'Weiter';

  @override
  String get planning_newPlanTitleLabel => 'Titel';

  @override
  String get planning_newPlanTitleError => 'Gib einen Titel ein';

  @override
  String get planning_newPlanUseTemplate => 'Vorlage verwenden';

  @override
  String get planning_newPlanUseTemplatePlus => 'Vorlage verwenden, Plus-Funktion';

  @override
  String get planning_newPlanStartBlank => 'Leer beginnen';

  @override
  String planning_newPlanIdeaPicked(String idea) {
    return 'Wir fügen dem Plan hinzu, worum es bei $idea geht, und Dinge zum Ausprobieren.';
  }

  @override
  String get planning_newPlanBrowseIdeas => 'Brauchst du eine Idee? Ideen ansehen';

  @override
  String get planning_newPlanDatesKnown => 'Ich kenne sie';

  @override
  String get planning_newPlanPickDates => 'Daten wählen';

  @override
  String get planning_newPlanDatesLater => 'Noch nicht';

  @override
  String get planning_newPlanDatesLaterSubtitle => 'Wählt sie gemeinsam im Plan';

  @override
  String get planning_newPlanPickDate => 'Datum wählen';

  @override
  String get planning_newPlanBudget => 'Budget';

  @override
  String get planning_newPlanDetailMoney => 'Wie viel sparst du an?';

  @override
  String get planning_newPlanDetailCount => 'Welche Zahl möchtest du erreichen?';

  @override
  String get planning_newPlanDetailChecklist => 'Bis wann soll es erledigt sein?';

  @override
  String get planning_newPlanDetailHabit => 'Wie oft pro Woche?';

  @override
  String get planning_newPlanTarget => 'Ziel';

  @override
  String get planning_newPlanTargetNumber => 'Zielzahl';

  @override
  String get planning_newPlanSavedSoFar => 'Bisher gespart';

  @override
  String get planning_newPlanDoneSoFar => 'Bisher erledigt';

  @override
  String get planning_newPlanDestination => 'Reiseziel';

  @override
  String get planning_newPlanSearchPlace => 'Nach einem Ort suchen';

  @override
  String get planning_newPlanTheDay => 'Der Tag';

  @override
  String get planning_newPlanWhenLater => 'Noch unsicher? Erstelle ihn jetzt und füge den Tag später hinzu.';

  @override
  String get planning_newPlanTargetDate => 'Zieldatum';

  @override
  String get planning_newPlanChooseOne => 'Wähle eine Option oder tippe auf „Überspringen“';

  @override
  String get planning_newPlanSkip => 'Überspringen';

  @override
  String planning_newPlanRange(String start, String end) {
    return '$start bis $end';
  }

  @override
  String get planning_newPlanSelected => 'Ausgewählt';

  @override
  String planning_newPlanTimesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal pro Woche',
      one: 'Einmal pro Woche',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToday => 'Heute';

  @override
  String get planning_countdownTomorrow => 'Morgen';

  @override
  String get planning_countdownYesterday => 'Gestern';

  @override
  String planning_countdownDaysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor $count Tag',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'noch $count Tage',
      one: 'noch $count Tag',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownChooseTitle => 'Zählen bis';

  @override
  String get planning_countdownDateFallback => 'Datum';

  @override
  String get planning_countdownSingleDate => 'Ein einzelnes Datum';

  @override
  String get planning_countdownDateRange => 'Ein Start- und ein Enddatum';

  @override
  String get planning_countdownRemoveDate => 'Datum entfernen';

  @override
  String get planning_countdownPartnerChangedCountdown => 'Dein Partner hat den Countdown gerade geändert. Die Version deines Partners wird angezeigt.';

  @override
  String get planning_countdownPartnerChangedDate => 'Dein Partner hat dieses Datum gerade geändert. Die Version deines Partners wird angezeigt.';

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
      other: '$total Tagen',
      one: '$total Tag',
    );
    return '$gone von $_temp0 vergangen.';
  }

  @override
  String planning_countdownDaysTogether(int day, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Tagen',
      one: '$total Tag',
    );
    return '$day von $_temp0 zusammen.';
  }

  @override
  String get planning_countdownTogetherNow => 'Jetzt zusammen';

  @override
  String planning_countdownDayOf(int day, int total) {
    return 'Tag $day von $total';
  }

  @override
  String get planning_countdownAllDaysGone => 'Alle Tage sind vergangen.';

  @override
  String get planning_countdownNoDateYet => 'Noch kein Datum';

  @override
  String get planning_countdownPickDate => 'Datum wählen';

  @override
  String planning_countdownNoDateSemantics(String title) {
    return 'Countdown, $title. Noch kein Datum. Wähle ein Datum.';
  }

  @override
  String planning_countdownCountsTo(String title) {
    return 'Zählt bis: $title';
  }

  @override
  String get planning_countdownAddDateHintPoll => 'Lege in der Umfrage ein Datum fest, und der Countdown startet.';

  @override
  String get planning_countdownAddDateHint => 'Füge diesem Plan ein Datum hinzu, und der Countdown startet.';

  @override
  String planning_countdownDayUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToGoCaption => 'noch';

  @override
  String get planning_countdownAgoCaption => 'her';

  @override
  String planning_countdownSaid(String headline, String line) {
    return 'Countdown. $headline. $line';
  }

  @override
  String get planning_countdownThePoll => 'die Umfrage';

  @override
  String planning_countdownReadyWorks(String range, String couple) {
    return '$range passt für $couple';
  }

  @override
  String get planning_countdownLockStarts => 'Legt es fest, und der Countdown startet.';

  @override
  String get planning_countdownPickYourDates => 'Wählt eure Daten';

  @override
  String planning_countdownSuggestDates(String poll) {
    return 'Schlage in $poll ein paar Daten vor, und der Countdown startet.';
  }

  @override
  String planning_countdownMarkDates(String poll) {
    return 'Markiere in $poll die Daten, die für dich passen.';
  }

  @override
  String planning_countdownGoTo(String poll) {
    return 'Zu $poll';
  }

  @override
  String planning_countdownTogetherSemantics(int day, int total) {
    return 'Countdown. Jetzt zusammen. Tag $day von $total';
  }

  @override
  String get planning_countdownLockIt => 'Festlegen';

  @override
  String get planning_dateIdea_beach_day_title => 'Strandtag';

  @override
  String get planning_dateIdea_beach_day_about => 'Ein ganzer Tag am Wasser, ohne dass ihr woanders sein müsst. Salzluft und Sand machen euch beide ruhiger.';

  @override
  String get planning_dateIdea_beach_day_activity1 => 'Ein Picknick und einen Lautsprecher einpacken';

  @override
  String get planning_dateIdea_beach_day_activity2 => 'Eine Sandburg bauen und gegenseitig bewerten';

  @override
  String get planning_dateIdea_beach_day_activity3 => 'Schwimmen, dann unter dem Sonnenschirm dösen';

  @override
  String get planning_dateIdea_beach_day_activity4 => 'Bis zum Sonnenuntergang bleiben';

  @override
  String get planning_dateIdea_hiking_title => 'Wandern';

  @override
  String get planning_dateIdea_hiking_about => 'Sucht euch einen Weg und geht ihn Seite an Seite. Die Zeit auf den Beinen gibt euch Raum, richtig zu reden.';

  @override
  String get planning_dateIdea_hiking_activity1 => 'Einen Weg wählen, der euch beiden passt';

  @override
  String get planning_dateIdea_hiking_activity2 => 'Wasser und Snacks zum Teilen mitnehmen';

  @override
  String get planning_dateIdea_hiking_activity3 => 'An der schönsten Aussicht für Fotos anhalten';

  @override
  String get planning_dateIdea_hiking_activity4 => 'Auf dem Rückweg Geschichten austauschen';

  @override
  String get planning_dateIdea_zoo_title => 'Zoo';

  @override
  String get planning_dateIdea_zoo_about => 'Schlendert an den Tieren vorbei wie früher als Kinder. Man lacht leicht zusammen, wenn ein Affe die Show stiehlt.';

  @override
  String get planning_dateIdea_zoo_activity1 => 'Jeweils ein Lieblingstier wählen';

  @override
  String get planning_dateIdea_zoo_activity2 => 'Raten, was jedes Tier gerade denkt';

  @override
  String get planning_dateIdea_zoo_activity3 => 'Einen Snack am Teich teilen';

  @override
  String get planning_dateIdea_zoo_activity4 => 'Ein albernes Foto im Souvenirshop machen';

  @override
  String get planning_dateIdea_picnic_in_the_park_title => 'Picknick im Park';

  @override
  String get planning_dateIdea_picnic_in_the_park_about => 'Breitet eine Decke unter einem Baum aus und esst in Ruhe. Einfaches Essen im Freien fühlt sich wie ein kleiner Urlaub an.';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity1 => 'Essen einpacken, das ihr beide liebt';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity2 => 'Eine Decke und einen Ball mitbringen';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity3 => 'Die Handys für eine Stunde weglegen';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity4 => 'Euch zurücklehnen und Formen in den Wolken benennen';

  @override
  String get planning_dateIdea_sunset_walk_title => 'Sonnenuntergangsspaziergang';

  @override
  String get planning_dateIdea_sunset_walk_about => 'Geht spazieren, wenn der Tag abkühlt und der Himmel die Farbe wechselt. So endet der Tag sanft zusammen.';

  @override
  String get planning_dateIdea_sunset_walk_activity1 => 'Eine Route mit schöner Aussicht wählen';

  @override
  String get planning_dateIdea_sunset_walk_activity2 => 'Hand in Hand langsam gehen';

  @override
  String get planning_dateIdea_sunset_walk_activity3 => 'Euch den schönsten Teil eures Tages erzählen';

  @override
  String get planning_dateIdea_sunset_walk_activity4 => 'Ein Foto vom Himmel machen';

  @override
  String get planning_dateIdea_stargazing_title => 'Sterne beobachten';

  @override
  String get planning_dateIdea_stargazing_about => 'Sucht euch einen dunklen Ort und schaut gemeinsam nach oben. Sich unter dem Himmel klein zu fühlen, vertieft das Gespräch.';

  @override
  String get planning_dateIdea_stargazing_activity1 => 'Eine Matte und eine leichte Decke mitbringen';

  @override
  String get planning_dateIdea_stargazing_activity2 => 'Den hellsten Stern finden und benennen';

  @override
  String get planning_dateIdea_stargazing_activity3 => 'Euch jeweils etwas wünschen';

  @override
  String get planning_dateIdea_stargazing_activity4 => 'Bleiben, bis ihr eine Sternschnuppe seht';

  @override
  String get planning_dateIdea_fishing_title => 'Angeln';

  @override
  String get planning_dateIdea_fishing_about => 'Sitzt mit der Angel am Wasser, ohne Eile. Ruhiges Warten tut einem entspannten Gespräch gut.';

  @override
  String get planning_dateIdea_fishing_activity1 => 'Einen ruhigen Platz an einem Fluss oder See wählen';

  @override
  String get planning_dateIdea_fishing_activity2 => 'Snacks und kalte Getränke mitbringen';

  @override
  String get planning_dateIdea_fishing_activity3 => 'Schauen, wer den ersten Fisch fängt';

  @override
  String get planning_dateIdea_fishing_activity4 => 'Den Fang zubereiten, wenn möglich';

  @override
  String get planning_dateIdea_botanical_garden_title => 'Botanischer Garten';

  @override
  String get planning_dateIdea_botanical_garden_about => 'Schlendert durch Wege voller Blumen und ungewöhnlicher Bäume. Es ist ruhig, hübsch und schont das Budget.';

  @override
  String get planning_dateIdea_botanical_garden_activity1 => 'Die seltsamste Pflanze finden';

  @override
  String get planning_dateIdea_botanical_garden_activity2 => 'Auf einer Bank sitzen und Leute beobachten';

  @override
  String get planning_dateIdea_botanical_garden_activity3 => 'Fotos voneinander zwischen den Blumen machen';

  @override
  String get planning_dateIdea_botanical_garden_activity4 => 'Eine Pflanze für zu Hause aussuchen';

  @override
  String get planning_dateIdea_bike_ride_title => 'Radtour';

  @override
  String get planning_dateIdea_bike_ride_about => 'Fahrt irgendwohin, wo ihr noch nie wart. Nebeneinander zu fahren bringt euch beide in denselben Rhythmus.';

  @override
  String get planning_dateIdea_bike_ride_activity1 => 'Eine Runde mit Getränkepause planen';

  @override
  String get planning_dateIdea_bike_ride_activity2 => 'Um die Wette zur nächsten Ecke fahren';

  @override
  String get planning_dateIdea_bike_ride_activity3 => 'Langsam fahren und plaudern';

  @override
  String get planning_dateIdea_bike_ride_activity4 => 'An einer Aussicht eine Pause machen';

  @override
  String get planning_dateIdea_sunrise_watch_title => 'Sonnenaufgang erleben';

  @override
  String get planning_dateIdea_sunrise_watch_about => 'Steht früh auf und seht zusammen, wie der Tag beginnt. Ein ruhiger Start wie dieser bleibt in Erinnerung.';

  @override
  String get planning_dateIdea_sunrise_watch_activity1 => 'Einen Platz mit freiem Horizont wählen';

  @override
  String get planning_dateIdea_sunrise_watch_activity2 => 'Ein warmes Getränk und eine Decke mitbringen';

  @override
  String get planning_dateIdea_sunrise_watch_activity3 => 'Sagen, was ihr euch vom Tag erhofft';

  @override
  String get planning_dateIdea_sunrise_watch_activity4 => 'Danach frühstücken';

  @override
  String get planning_dateIdea_bird_watching_title => 'Vögel beobachten';

  @override
  String get planning_dateIdea_bird_watching_about => 'Werdet langsamer und spürt Vögel in einem Park oder Garten auf. Kleine Dinge gemeinsam zu bemerken verbindet auf ruhige Weise.';

  @override
  String get planning_dateIdea_bird_watching_activity1 => 'Ein Notizbuch mitbringen, um zu notieren, was ihr seht';

  @override
  String get planning_dateIdea_bird_watching_activity2 => 'Jedem Vogel einen lustigen Namen geben';

  @override
  String get planning_dateIdea_bird_watching_activity3 => 'Still sitzen und auf Rufe lauschen';

  @override
  String get planning_dateIdea_bird_watching_activity4 => 'Um die seltenste Sichtung wetteifern';

  @override
  String get planning_dateIdea_plant_something_together_title => 'Gemeinsam etwas pflanzen';

  @override
  String get planning_dateIdea_plant_something_together_about => 'Pflanzt einen Samen, einen Baum oder einen Topf Kräuter, um den ihr euch beide kümmert. Ihm beim Wachsen zuzusehen gibt euch ein gemeinsames Projekt.';

  @override
  String get planning_dateIdea_plant_something_together_activity1 => 'Eine Pflanze wählen, an der ihr beide Freude habt';

  @override
  String get planning_dateIdea_plant_something_together_activity2 => 'Gemeinsam graben und eintopfen';

  @override
  String get planning_dateIdea_plant_something_together_activity3 => 'Einen Namen für sie aussuchen';

  @override
  String get planning_dateIdea_plant_something_together_activity4 => 'Einen Tag pro Woche zum Gießen festlegen';

  @override
  String get planning_dateIdea_lakeside_stroll_title => 'Spaziergang am See';

  @override
  String get planning_dateIdea_lakeside_stroll_about => 'Folgt dem Ufer eines Sees, Flusses oder einer Lagune im gemütlichen Tempo. Wasser lässt Menschen zur Ruhe kommen.';

  @override
  String get planning_dateIdea_lakeside_stroll_activity1 => 'Die ganze Runde gehen';

  @override
  String get planning_dateIdea_lakeside_stroll_activity2 => 'Steine hüpfen lassen';

  @override
  String get planning_dateIdea_lakeside_stroll_activity3 => 'Eine Bank zum Sitzen finden';

  @override
  String get planning_dateIdea_lakeside_stroll_activity4 => 'Am Ende ein kaltes Getränk teilen';

  @override
  String get planning_dateIdea_bowling_title => 'Bowling';

  @override
  String get planning_dateIdea_bowling_about => 'Ein paar Runden freundlicher Wettkampf mit viel Gelächter. Niemand ist gut darin, und genau das macht den Spaß.';

  @override
  String get planning_dateIdea_bowling_activity1 => 'Alberne Teamnamen erfinden';

  @override
  String get planning_dateIdea_bowling_activity2 => 'Einen kleinen Preis auf den Sieg wetten';

  @override
  String get planning_dateIdea_bowling_activity3 => 'Jeweils einen Trickwurf versuchen';

  @override
  String get planning_dateIdea_bowling_activity4 => 'Jeden Strike mit einem Tanz feiern';

  @override
  String get planning_dateIdea_ice_skating_title => 'Eislaufen';

  @override
  String get planning_dateIdea_ice_skating_about => 'Haltet euch fest, wackelt und lacht, während ihr über die Bahn gleitet. Sich gegenseitig auf den Beinen zu halten schafft Vertrauen.';

  @override
  String get planning_dateIdea_ice_skating_activity1 => 'Die erste Runde Hand in Hand laufen';

  @override
  String get planning_dateIdea_ice_skating_activity2 => 'Je eine Runde um die Wette laufen';

  @override
  String get planning_dateIdea_ice_skating_activity3 => 'Mit einem heißen Getränk pausieren';

  @override
  String get planning_dateIdea_ice_skating_activity4 => 'Versuchen, rückwärts zu laufen';

  @override
  String get planning_dateIdea_dance_class_title => 'Tanzkurs';

  @override
  String get planning_dateIdea_dance_class_about => 'Lernt gemeinsam ein paar Schritte von jemandem, der es kann. Sich im Takt zu bewegen verbindet auf schöne Weise.';

  @override
  String get planning_dateIdea_dance_class_activity1 => 'Sich für einen Anfängerkurs anmelden';

  @override
  String get planning_dateIdea_dance_class_activity2 => 'Über die eigenen Fehler lachen';

  @override
  String get planning_dateIdea_dance_class_activity3 => 'Die Schritte zu Hause üben';

  @override
  String get planning_dateIdea_dance_class_activity4 => 'Ein Lied zum Tanzen aussuchen';

  @override
  String get planning_dateIdea_swim_together_title => 'Gemeinsam schwimmen';

  @override
  String get planning_dateIdea_swim_together_about => 'Verbringt einen Nachmittag im Pool, im Meer oder in einem Fluss. Das ist eine erfrischende, leichte Art, zu spielen und sich zu bewegen.';

  @override
  String get planning_dateIdea_swim_together_activity1 => 'Eine Bahn um die Wette schwimmen';

  @override
  String get planning_dateIdea_swim_together_activity2 => 'Ein Spritzspiel spielen';

  @override
  String get planning_dateIdea_swim_together_activity3 => 'Treiben lassen und plaudern';

  @override
  String get planning_dateIdea_swim_together_activity4 => 'Mit einem kühlen Snack trocknen';

  @override
  String get planning_dateIdea_badminton_or_tennis_title => 'Badminton oder Tennis';

  @override
  String get planning_dateIdea_badminton_or_tennis_about => 'Schlagt einen Ball hin und her und zählt freundschaftlich mit. Ein bisschen Rivalität hält es lebendig.';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity1 => 'So lange Ballwechsel spielen, wie ihr könnt';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity2 => 'Bis zehn Punkte spielen';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity3 => 'Die Seiten wechseln, um es auszugleichen';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity4 => 'Wer verliert, spendiert die kalten Getränke';

  @override
  String get planning_dateIdea_morning_run_title => 'Morgenlauf';

  @override
  String get planning_dateIdea_morning_run_about => 'Lauft oder joggt im selben gemütlichen Tempo, bevor der Tag beginnt. Ihr kommt mit einem guten Gefühl an, und ihr habt es gemeinsam geschafft.';

  @override
  String get planning_dateIdea_morning_run_activity1 => 'Eine flache, einfache Strecke wählen';

  @override
  String get planning_dateIdea_morning_run_activity2 => 'Ein Tempo wählen, das euch beiden gefällt';

  @override
  String get planning_dateIdea_morning_run_activity3 => 'Zum Abkühlen gehen';

  @override
  String get planning_dateIdea_morning_run_activity4 => 'Danach dehnen und frühstücken';

  @override
  String get planning_dateIdea_yoga_together_title => 'Gemeinsam Yoga';

  @override
  String get planning_dateIdea_yoga_together_about => 'Folgt einer sanften Yoga-Übung Seite an Seite. Sie dehnt den Körper und beruhigt den Kopf.';

  @override
  String get planning_dateIdea_yoga_together_activity1 => 'Zwei Matten oder Handtücher ausrollen';

  @override
  String get planning_dateIdea_yoga_together_activity2 => 'Einem Anfängervideo folgen';

  @override
  String get planning_dateIdea_yoga_together_activity3 => 'Eine Partnerübung ausprobieren';

  @override
  String get planning_dateIdea_yoga_together_activity4 => 'Mit ein paar stillen Minuten abschließen';

  @override
  String get planning_dateIdea_mini_golf_title => 'Minigolf';

  @override
  String get planning_dateIdea_mini_golf_about => 'Putte durch alberne Hindernisse und zählt mit. Das ist günstig, lustig und für alle leicht.';

  @override
  String get planning_dateIdea_mini_golf_activity1 => 'Euren Bällen Namen geben';

  @override
  String get planning_dateIdea_mini_golf_activity2 => 'Einander ein Handicap geben';

  @override
  String get planning_dateIdea_mini_golf_activity3 => 'Am letzten Loch einen Trickschlag versuchen';

  @override
  String get planning_dateIdea_mini_golf_activity4 => 'Wer gewinnt, sucht den Nachtisch aus';

  @override
  String get planning_dateIdea_rock_climbing_title => 'Klettern';

  @override
  String get planning_dateIdea_rock_climbing_about => 'Probiert eine Kletterwand in der Halle aus und feuert euch gegenseitig an. Sich am Seil zu vertrauen schafft Nähe.';

  @override
  String get planning_dateIdea_rock_climbing_activity1 => 'Eine Anfängerstunde buchen';

  @override
  String get planning_dateIdea_rock_climbing_activity2 => 'Euch jeweils eine Route aussuchen';

  @override
  String get planning_dateIdea_rock_climbing_activity3 => 'Vom Boden aus anfeuern';

  @override
  String get planning_dateIdea_rock_climbing_activity4 => 'Hinterher einen Snack teilen';

  @override
  String get planning_dateIdea_football_kickabout_title => 'Fußball kicken';

  @override
  String get planning_dateIdea_football_kickabout_about => 'Kickt einen Ball auf einer freien Wiese oder Straße herum. Einfaches Spielen, mit Platz für freundlichen Wettkampf.';

  @override
  String get planning_dateIdea_football_kickabout_activity1 => 'Elfmeter gegeneinander schießen';

  @override
  String get planning_dateIdea_football_kickabout_activity2 => 'Passen mit zwei Ballkontakten spielen';

  @override
  String get planning_dateIdea_football_kickabout_activity3 => 'Tore aus Schuhen aufbauen';

  @override
  String get planning_dateIdea_football_kickabout_activity4 => 'Euch die Hand geben und Unentschieden sagen';

  @override
  String get planning_dateIdea_roller_skating_title => 'Rollschuhlaufen';

  @override
  String get planning_dateIdea_roller_skating_about => 'Schnallt euch Rollschuhe an und rollt über eine Bahn oder einen glatten Weg. Das fühlt sich verspielt und ein bisschen nostalgisch an.';

  @override
  String get planning_dateIdea_roller_skating_activity1 => 'Die erste Runde Hand in Hand fahren';

  @override
  String get planning_dateIdea_roller_skating_activity2 => 'Eine Playlist aus alten Zeiten wählen';

  @override
  String get planning_dateIdea_roller_skating_activity3 => 'Eine Drehung probieren';

  @override
  String get planning_dateIdea_roller_skating_activity4 => 'Euch mit einem Snack belohnen';

  @override
  String get planning_dateIdea_couples_workout_title => 'Paar-Workout';

  @override
  String get planning_dateIdea_couples_workout_about => 'Macht zusammen ein kurzes Workout zu Hause und spornt euch gegenseitig an. Schulter an Schulter zu schwitzen ist eine stille Form von Teamarbeit.';

  @override
  String get planning_dateIdea_couples_workout_activity1 => 'Fünf einfache Übungen aussuchen';

  @override
  String get planning_dateIdea_couples_workout_activity2 => 'Füreinander die Wiederholungen zählen';

  @override
  String get planning_dateIdea_couples_workout_activity3 => 'Eine Plank-Challenge machen';

  @override
  String get planning_dateIdea_couples_workout_activity4 => 'Mit Wasser und Dehnen abkühlen';

  @override
  String get planning_dateIdea_walk_and_talk_title => 'Spazieren und reden';

  @override
  String get planning_dateIdea_walk_and_talk_about => 'Geht ohne Ziel zügig und lange spazieren. Beim Gehen redet es sich leichter, besonders über große Dinge.';

  @override
  String get planning_dateIdea_walk_and_talk_activity1 => 'Ein Viertel wählen, das ihr nicht kennt';

  @override
  String get planning_dateIdea_walk_and_talk_activity2 => 'Die Handys in den Taschen lassen';

  @override
  String get planning_dateIdea_walk_and_talk_activity3 => 'Euch gegenseitig eine große Frage stellen';

  @override
  String get planning_dateIdea_walk_and_talk_activity4 => 'An einem Snack-Spot enden';

  @override
  String get planning_dateIdea_video_games_title => 'Videospiele';

  @override
  String get planning_dateIdea_video_games_about => 'Wählt ein Spiel, das ihr zusammen spielen könnt, als Team oder als Rivalen. Gemeinsam zu gewinnen und zu verlieren gibt gute Geschichten.';

  @override
  String get planning_dateIdea_video_games_activity1 => 'Ein Koop-Spiel wählen';

  @override
  String get planning_dateIdea_video_games_activity2 => 'Eine schnelle Revanche spielen';

  @override
  String get planning_dateIdea_video_games_activity3 => 'Wer verliert, sucht die Snacks aus';

  @override
  String get planning_dateIdea_video_games_activity4 => 'Euch gegenseitig ein neues Spiel beibringen';

  @override
  String get planning_dateIdea_puzzle_games_title => 'Rätselspiele';

  @override
  String get planning_dateIdea_puzzle_games_about => 'Löst Rätsel, Knobelaufgaben oder Logikrätsel Seite an Seite. Gemeinsam Probleme zu lösen fühlt sich gut an.';

  @override
  String get planning_dateIdea_puzzle_games_activity1 => 'Ein Rätselbuch oder eine Rätsel-App wählen';

  @override
  String get planning_dateIdea_puzzle_games_activity2 => 'Um die Wette je ein Rätsel lösen';

  @override
  String get planning_dateIdea_puzzle_games_activity3 => 'Euch gegenseitig Rätsel ausdenken';

  @override
  String get planning_dateIdea_puzzle_games_activity4 => 'Jedes knifflige Rätsel feiern, das ihr knackt';

  @override
  String get planning_dateIdea_game_night_title => 'Spieleabend';

  @override
  String get planning_dateIdea_game_night_about => 'Räumt den Tisch frei und spielt eure Lieblingsspiele. Das ist einfach, günstig und bringt euch immer zum Lachen.';

  @override
  String get planning_dateIdea_game_night_activity1 => 'Drei Spiele zum Abwechseln aussuchen';

  @override
  String get planning_dateIdea_game_night_activity2 => 'Fortlaufend Punkte zählen';

  @override
  String get planning_dateIdea_game_night_activity3 => 'Einen albernen Preis festlegen';

  @override
  String get planning_dateIdea_game_night_activity4 => 'Snacks zum Teilen machen';

  @override
  String get planning_dateIdea_card_tournament_title => 'Kartenturnier';

  @override
  String get planning_dateIdea_card_tournament_about => 'Spielt ein paar Kartenspiele und führt eine Punktetafel über alle hinweg. Kleine Einsätze machen es spannend.';

  @override
  String get planning_dateIdea_card_tournament_activity1 => 'Drei verschiedene Kartenspiele spielen';

  @override
  String get planning_dateIdea_card_tournament_activity2 => 'Eine Punktetafel auf Papier führen';

  @override
  String get planning_dateIdea_card_tournament_activity3 => 'Einen Preis für den Sieg festlegen';

  @override
  String get planning_dateIdea_card_tournament_activity4 => 'Euch gegenseitig ein Spiel beibringen';

  @override
  String get planning_dateIdea_trivia_night_title => 'Quizabend';

  @override
  String get planning_dateIdea_trivia_night_about => 'Fragt euch gegenseitig Themen ab, die ihr kennt, und solche, die ihr nicht kennt. So lernt ihr, was die andere Person weiß.';

  @override
  String get planning_dateIdea_trivia_night_activity1 => 'Je zehn Fragen schreiben';

  @override
  String get planning_dateIdea_trivia_night_activity2 => 'Füreinander eine Kategorie erfinden';

  @override
  String get planning_dateIdea_trivia_night_activity3 => 'Punkte zählen';

  @override
  String get planning_dateIdea_trivia_night_activity4 => 'Wer verliert, spült ab';

  @override
  String get planning_dateIdea_scavenger_hunt_title => 'Schnitzeljagd';

  @override
  String get planning_dateIdea_scavenger_hunt_about => 'Versteckt füreinander Hinweise im Haus oder in der Nachbarschaft. Die Jagd ist der halbe Spaß.';

  @override
  String get planning_dateIdea_scavenger_hunt_activity1 => 'Je fünf Hinweise schreiben';

  @override
  String get planning_dateIdea_scavenger_hunt_activity2 => 'Am Ende einen kleinen Preis verstecken';

  @override
  String get planning_dateIdea_scavenger_hunt_activity3 => 'Euch gegenseitig die Zeit stoppen';

  @override
  String get planning_dateIdea_scavenger_hunt_activity4 => 'Tauschen und noch einmal los';

  @override
  String get planning_dateIdea_escape_room_title => 'Escape Room';

  @override
  String get planning_dateIdea_escape_room_about => 'Knackt gemeinsam Rätsel, bevor die Zeit abläuft. Es zeigt, wie gut ihr als Paar denkt.';

  @override
  String get planning_dateIdea_escape_room_activity1 => 'Einen Raum für Anfänger buchen';

  @override
  String get planning_dateIdea_escape_room_activity2 => 'Die Rätsel untereinander aufteilen';

  @override
  String get planning_dateIdea_escape_room_activity3 => 'Eure Ideen laut aussprechen';

  @override
  String get planning_dateIdea_escape_room_activity4 => 'Danach darüber reden';

  @override
  String get planning_dateIdea_arcade_visit_title => 'Spielhalle';

  @override
  String get planning_dateIdea_arcade_visit_about => 'Verbringt einen Nachmittag mit klassischen Arcade-Spielen und Preisen. Reines Spielen, ohne etwas beweisen zu müssen.';

  @override
  String get planning_dateIdea_arcade_visit_activity1 => 'Euch jeweils ein Budget an Spielmarken setzen';

  @override
  String get planning_dateIdea_arcade_visit_activity2 => 'An einem Spiel um die Wette spielen';

  @override
  String get planning_dateIdea_arcade_visit_activity3 => 'Versuchen, einen albernen Preis zu gewinnen';

  @override
  String get planning_dateIdea_arcade_visit_activity4 => 'Einen großen Snack teilen';

  @override
  String get planning_dateIdea_charades_title => 'Scharade';

  @override
  String get planning_dateIdea_charades_about => 'Stellt Wörter ohne Ton dar und ratet die der anderen Person. Ihr lacht schon nach wenigen Minuten.';

  @override
  String get planning_dateIdea_charades_activity1 => 'Wörter auf kleine Zettel schreiben';

  @override
  String get planning_dateIdea_charades_activity2 => 'Einen Timer auf eine Minute stellen';

  @override
  String get planning_dateIdea_charades_activity3 => 'Einen Film oder ein Lied darstellen';

  @override
  String get planning_dateIdea_charades_activity4 => 'Versuchen, euch gegenseitig zum Lachen zu bringen';

  @override
  String get planning_dateIdea_ludo_night_title => 'Ludo-Abend';

  @override
  String get planning_dateIdea_ludo_night_about => 'Spielt ein klassisches Brettspiel, das ihr beide aus der Kindheit kennt. Freundliches Schummeln ist erwünscht.';

  @override
  String get planning_dateIdea_ludo_night_activity1 => 'Auswürfeln, wer anfängt';

  @override
  String get planning_dateIdea_ludo_night_activity2 => 'Einen kleinen Preis festlegen';

  @override
  String get planning_dateIdea_ludo_night_activity3 => 'Eine zweite Runde spielen';

  @override
  String get planning_dateIdea_ludo_night_activity4 => 'Geschichten von Kinderspielen erzählen';

  @override
  String get planning_dateIdea_draw_and_guess_title => 'Zeichnen und raten';

  @override
  String get planning_dateIdea_draw_and_guess_about => 'Zeichnet abwechselnd und ratet, was es ist. Schlechte Zeichnungen machen es erst gut.';

  @override
  String get planning_dateIdea_draw_and_guess_activity1 => 'Ideen auf kleine Zettel schreiben';

  @override
  String get planning_dateIdea_draw_and_guess_activity2 => 'Dreißig Sekunden lang zeichnen';

  @override
  String get planning_dateIdea_draw_and_guess_activity3 => 'Es mit der schwächeren Hand versuchen';

  @override
  String get planning_dateIdea_draw_and_guess_activity4 => 'Die besten Zeichnungen behalten';

  @override
  String get planning_dateIdea_jigsaw_puzzle_title => 'Puzzle';

  @override
  String get planning_dateIdea_jigsaw_puzzle_about => 'Verbringt einen Abend an einem großen Puzzle. Ihr arbeitet gemeinsam an einer Sache, und am Ende gibt es etwas zu sehen.';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity1 => 'Zuerst die Randteile sortieren';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity2 => 'Eine Kanne Tee teilen';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity3 => 'Musik auflegen';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity4 => 'Es einrahmen, wenn ihr es liebt';

  @override
  String get planning_dateIdea_word_games_title => 'Wortspiele';

  @override
  String get planning_dateIdea_word_games_about => 'Spielt Scrabble, Wortketten oder ein anderes Wortspiel. Das ist ruhig und clever und ein guter Anlass zum Reden.';

  @override
  String get planning_dateIdea_word_games_activity1 => 'Eine Runde Scrabble spielen';

  @override
  String get planning_dateIdea_word_games_activity2 => 'Im Auto Wortketten probieren';

  @override
  String get planning_dateIdea_word_games_activity3 => 'Ein neues Wort samt Bedeutung erfinden';

  @override
  String get planning_dateIdea_word_games_activity4 => 'Für jede Runde ein Thema wählen';

  @override
  String get planning_dateIdea_oware_or_draughts_title => 'Oware oder Dame';

  @override
  String get planning_dateIdea_oware_or_draughts_about => 'Spielt ein klassisches Strategiespiel am Brett. Nebeneinander schweigend zu denken ist eine schöne Art von Nähe.';

  @override
  String get planning_dateIdea_oware_or_draughts_activity1 => 'Das Brett mit Snacks aufbauen';

  @override
  String get planning_dateIdea_oware_or_draughts_activity2 => 'Das Beste aus drei spielen';

  @override
  String get planning_dateIdea_oware_or_draughts_activity3 => 'Euch gegenseitig einen Zug zurücknehmen lassen';

  @override
  String get planning_dateIdea_oware_or_draughts_activity4 => 'Die Regeln später einem Freund beibringen';

  @override
  String get planning_dateIdea_movie_night_at_home_title => 'Filmabend zu Hause';

  @override
  String get planning_dateIdea_movie_night_at_home_about => 'Wählt einen Film, dimmt das Licht und macht es euch gemütlich. Das ist einfach und bequem und immer ein guter Abend.';

  @override
  String get planning_dateIdea_movie_night_at_home_activity1 => 'Euch beim Aussuchen des Films abwechseln';

  @override
  String get planning_dateIdea_movie_night_at_home_activity2 => 'Popcorn oder andere Snacks machen';

  @override
  String get planning_dateIdea_movie_night_at_home_activity3 => 'Kissen und Decken bereitlegen';

  @override
  String get planning_dateIdea_movie_night_at_home_activity4 => 'Über das Ende reden';

  @override
  String get planning_dateIdea_blanket_fort_title => 'Deckenburg';

  @override
  String get planning_dateIdea_blanket_fort_about => 'Baut aus Decken und Kissen eine Burg und versteckt euch darin. So werdet ihr wieder zu Kindern.';

  @override
  String get planning_dateIdea_blanket_fort_activity1 => 'Stühle und Laken als Gerüst nehmen';

  @override
  String get planning_dateIdea_blanket_fort_activity2 => 'Lichterketten dazu, falls vorhanden';

  @override
  String get planning_dateIdea_blanket_fort_activity3 => 'Snacks und Kissen hineinbringen';

  @override
  String get planning_dateIdea_blanket_fort_activity4 => 'Drinnen etwas lesen oder anschauen';

  @override
  String get planning_dateIdea_breakfast_in_bed_title => 'Frühstück im Bett';

  @override
  String get planning_dateIdea_breakfast_in_bed_about => 'Macht das Frühstück und bringt es ins Bett. Ein langsamer Start lässt den ganzen Tag freundlicher wirken.';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity1 => 'Etwas Einfaches, aber Besonderes kochen';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity2 => 'Blumen oder einen Zettel dazulegen';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity3 => 'Langsam essen und reden';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity4 => 'Die Handys bis zum Schluss weglegen';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_title => 'Dinner bei Kerzenschein zu Hause';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_about => 'Deckt den Tisch schön, zündet Kerzen an und kocht ein gutes Essen. Sich zu Hause Mühe zu geben fühlt sich besonders an.';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity1 => 'Ein Menü für zwei planen';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity2 => 'Den Tisch sorgfältig decken';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity3 => 'Leise Musik spielen';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity4 => 'Eine Sache teilen, für die ihr dankbar seid';

  @override
  String get planning_dateIdea_photo_album_night_title => 'Fotoalbum-Abend';

  @override
  String get planning_dateIdea_photo_album_night_about => 'Schaut euch alte Fotos an und erinnert euch an gute Zeiten. Zu sehen, wie weit ihr gekommen seid, fühlt sich warm an.';

  @override
  String get planning_dateIdea_photo_album_night_activity1 => 'Euch jeweils ein Lieblingsfoto aussuchen';

  @override
  String get planning_dateIdea_photo_album_night_activity2 => 'Die Geschichte hinter jedem erzählen';

  @override
  String get planning_dateIdea_photo_album_night_activity3 => 'Ein paar zum Ausdrucken wählen';

  @override
  String get planning_dateIdea_photo_album_night_activity4 => 'Ein neues Foto von heute Abend hinzufügen';

  @override
  String get planning_dateIdea_indoor_picnic_title => 'Picknick drinnen';

  @override
  String get planning_dateIdea_indoor_picnic_about => 'Breitet eine Decke auf dem Boden aus und esst, als wärt ihr draußen. Regen kann dieses Date nicht absagen.';

  @override
  String get planning_dateIdea_indoor_picnic_activity1 => 'Eine Decke oder ein Tuch ausbreiten';

  @override
  String get planning_dateIdea_indoor_picnic_activity2 => 'Fingerfood machen';

  @override
  String get planning_dateIdea_indoor_picnic_activity3 => 'Etwas Musik spielen';

  @override
  String get planning_dateIdea_indoor_picnic_activity4 => 'So tun, als wärt ihr im Urlaub';

  @override
  String get planning_dateIdea_karaoke_at_home_title => 'Karaoke zu Hause';

  @override
  String get planning_dateIdea_karaoke_at_home_about => 'Singt eure Lieblingslieder so schlecht oder so gut, wie ihr wollt. So lässt sich wunderbar gemeinsam albern sein.';

  @override
  String get planning_dateIdea_karaoke_at_home_activity1 => 'Online Videos mit Songtexten finden';

  @override
  String get planning_dateIdea_karaoke_at_home_activity2 => 'Eine Playlist mit Duetten machen';

  @override
  String get planning_dateIdea_karaoke_at_home_activity3 => 'Füreinander ein Lied aussuchen';

  @override
  String get planning_dateIdea_karaoke_at_home_activity4 => 'Euch gegenseitig bewerten';

  @override
  String get planning_dateIdea_bake_together_title => 'Gemeinsam backen';

  @override
  String get planning_dateIdea_bake_together_about => 'Backt einen Kuchen, ein Brot oder Kekse von Grund auf. Die Küche duftet wunderbar, und ihr habt etwas zum Teilen.';

  @override
  String get planning_dateIdea_bake_together_activity1 => 'Ein Rezept wählen, das ihr noch nicht probiert habt';

  @override
  String get planning_dateIdea_bake_together_activity2 => 'Die Schritte aufteilen';

  @override
  String get planning_dateIdea_bake_together_activity3 => 'Gemeinsam verzieren';

  @override
  String get planning_dateIdea_bake_together_activity4 => 'Ein Stück mit der Nachbarschaft teilen';

  @override
  String get planning_dateIdea_read_together_title => 'Gemeinsam lesen';

  @override
  String get planning_dateIdea_read_together_about => 'Sitzt nebeneinander und lest, oder lest euch gegenseitig vor. Das ist eine ruhige Art, nah zu sein.';

  @override
  String get planning_dateIdea_read_together_activity1 => 'Ein Buch zum Vorlesen wählen';

  @override
  String get planning_dateIdea_read_together_activity2 => 'Seiten abwechseln';

  @override
  String get planning_dateIdea_read_together_activity3 => 'Eine Lieblingszeile teilen';

  @override
  String get planning_dateIdea_read_together_activity4 => 'Tee oder ein warmes Getränk machen';

  @override
  String get planning_dateIdea_series_marathon_title => 'Serienmarathon';

  @override
  String get planning_dateIdea_series_marathon_about => 'Wählt eine Serie und schaut mehrere Folgen hintereinander. Etwas, dem ihr beide folgt, gibt euch Gesprächsstoff.';

  @override
  String get planning_dateIdea_series_marathon_activity1 => 'Gemeinsam eine neue Serie wählen';

  @override
  String get planning_dateIdea_series_marathon_activity2 => 'Snacks im Voraus vorbereiten';

  @override
  String get planning_dateIdea_series_marathon_activity3 => 'Pausieren und raten, was passiert';

  @override
  String get planning_dateIdea_series_marathon_activity4 => 'Den nächsten Abend zum Weiterschauen planen';

  @override
  String get planning_dateIdea_music_swap_night_title => 'Musik-Tauschabend';

  @override
  String get planning_dateIdea_music_swap_night_about => 'Spielt abwechselnd Lieder, die euch wichtig sind, und sagt, warum. Über Musik erfahrt ihr viel voneinander.';

  @override
  String get planning_dateIdea_music_swap_night_activity1 => 'Euch jeweils fünf Lieder aussuchen';

  @override
  String get planning_dateIdea_music_swap_night_activity2 => 'Erklären, was jedes für euch bedeutet';

  @override
  String get planning_dateIdea_music_swap_night_activity3 => 'Eine gemeinsame Playlist machen';

  @override
  String get planning_dateIdea_music_swap_night_activity4 => 'Zum besten Lied tanzen';

  @override
  String get planning_dateIdea_dream_home_planning_title => 'Traumhaus planen';

  @override
  String get planning_dateIdea_dream_home_planning_about => 'Beschreibt das Zuhause, das ihr eines Tages gern teilen würdet, und skizziert es. So lässt sich sanft über die Zukunft reden.';

  @override
  String get planning_dateIdea_dream_home_planning_activity1 => 'Einen groben Grundriss zeichnen';

  @override
  String get planning_dateIdea_dream_home_planning_activity2 => 'Farben und Möbel aussuchen';

  @override
  String get planning_dateIdea_dream_home_planning_activity3 => 'Entscheiden, wo der Garten hinkommt';

  @override
  String get planning_dateIdea_dream_home_planning_activity4 => 'Eine Liste eurer besten Ideen speichern';

  @override
  String get planning_dateIdea_slow_morning_in_title => 'Langsamer Morgen zu Hause';

  @override
  String get planning_dateIdea_slow_morning_in_about => 'Bleibt drinnen, schlaft etwas länger und tut nichts Bestimmtes. Gemeinsame Ruhe ist ein Geschenk in einer vollen Woche.';

  @override
  String get planning_dateIdea_slow_morning_in_activity1 => 'Ausgiebig frühstücken';

  @override
  String get planning_dateIdea_slow_morning_in_activity2 => 'Lesen oder Musik hören';

  @override
  String get planning_dateIdea_slow_morning_in_activity3 => 'Im Schlafanzug bleiben';

  @override
  String get planning_dateIdea_slow_morning_in_activity4 => 'Einen kurzen Spaziergang machen, wenn ihr Lust habt';

  @override
  String get planning_dateIdea_art_class_title => 'Malkurs';

  @override
  String get planning_dateIdea_art_class_about => 'Lernt zu zeichnen oder zu malen, mit einer Lehrperson, die euch anleitet. Ihr seht einander dabei zu, wie ihr etwas Neues probiert.';

  @override
  String get planning_dateIdea_art_class_activity1 => 'Einen Anfängerkurs wählen';

  @override
  String get planning_dateIdea_art_class_activity2 => 'Dasselbe malen und vergleichen';

  @override
  String get planning_dateIdea_art_class_activity3 => 'Euer Lieblingswerk einrahmen';

  @override
  String get planning_dateIdea_art_class_activity4 => 'Es zu Hause aufhängen';

  @override
  String get planning_dateIdea_write_poems_title => 'Gedichte schreiben';

  @override
  String get planning_dateIdea_write_poems_about => 'Schreibt füreinander ein kurzes Gedicht und lest es laut vor. Selbst unbeholfene Worte von Herzen bedeuten viel.';

  @override
  String get planning_dateIdea_write_poems_activity1 => 'Ein Thema oder eine Erinnerung wählen';

  @override
  String get planning_dateIdea_write_poems_activity2 => 'Zehn Minuten schreiben';

  @override
  String get planning_dateIdea_write_poems_activity3 => 'Euer Gedicht laut vorlesen';

  @override
  String get planning_dateIdea_write_poems_activity4 => 'Sie in einem gemeinsamen Notizbuch aufbewahren';

  @override
  String get planning_dateIdea_paint_together_title => 'Gemeinsam malen';

  @override
  String get planning_dateIdea_paint_together_about => 'Legt Papier und Farben bereit und gestaltet etwas Seite an Seite. Hier gibt es kein Richtig oder Falsch.';

  @override
  String get planning_dateIdea_paint_together_activity1 => 'Dieselbe Aussicht malen und vergleichen';

  @override
  String get planning_dateIdea_paint_together_activity2 => 'Mit geschlossenen Augen malen';

  @override
  String get planning_dateIdea_paint_together_activity3 => 'Eure Werke an die Wand hängen';

  @override
  String get planning_dateIdea_paint_together_activity4 => 'Datum darauf schreiben';

  @override
  String get planning_dateIdea_pottery_class_title => 'Töpferkurs';

  @override
  String get planning_dateIdea_pottery_class_about => 'Macht euch die Hände schmutzig und formt Ton auf der Scheibe oder von Hand. Am Ende habt ihr etwas, das ihr gemeinsam gemacht habt.';

  @override
  String get planning_dateIdea_pottery_class_activity1 => 'Einen Anfängerkurs buchen';

  @override
  String get planning_dateIdea_pottery_class_activity2 => 'Füreinander eine Tasse machen';

  @override
  String get planning_dateIdea_pottery_class_activity3 => 'Über die wackeligen Stücke lachen';

  @override
  String get planning_dateIdea_pottery_class_activity4 => 'Sie nach dem Brennen abholen';

  @override
  String get planning_dateIdea_photo_walk_title => 'Foto-Spaziergang';

  @override
  String get planning_dateIdea_photo_walk_about => 'Geht mit Kamera oder Handy los und fotografiert, was euch ins Auge fällt. So seht ihr, wie die andere Person die Welt sieht.';

  @override
  String get planning_dateIdea_photo_walk_activity1 => 'Ein Thema wie Türen oder Farben wählen';

  @override
  String get planning_dateIdea_photo_walk_activity2 => 'Euch beim Aussuchen der Motive abwechseln';

  @override
  String get planning_dateIdea_photo_walk_activity3 => 'Ein Porträt voneinander machen';

  @override
  String get planning_dateIdea_photo_walk_activity4 => 'Am Ende eure drei besten wählen';

  @override
  String get planning_dateIdea_write_a_song_title => 'Einen Song schreiben';

  @override
  String get planning_dateIdea_write_a_song_about => 'Schreibt den Text oder eine Melodie für einen Song, der nur euch gehört. Er muss nicht gut sein, um besonders zu sein.';

  @override
  String get planning_dateIdea_write_a_song_activity1 => 'Ein Thema wählen, das euch wichtig ist';

  @override
  String get planning_dateIdea_write_a_song_activity2 => 'Gemeinsam einen Refrain schreiben';

  @override
  String get planning_dateIdea_write_a_song_activity3 => 'Eine Melodie summen';

  @override
  String get planning_dateIdea_write_a_song_activity4 => 'Ihn mit dem Handy aufnehmen';

  @override
  String get planning_dateIdea_scrapbook_title => 'Erinnerungsbuch';

  @override
  String get planning_dateIdea_scrapbook_about => 'Schneidet, klebt und schreibt Erinnerungen in ein Buch. So entsteht etwas, das ihr jahrelang behalten könnt.';

  @override
  String get planning_dateIdea_scrapbook_activity1 => 'Fotos und Tickets sammeln';

  @override
  String get planning_dateIdea_scrapbook_activity2 => 'Unter jedes eine Zeile schreiben';

  @override
  String get planning_dateIdea_scrapbook_activity3 => 'Die Seiten verzieren';

  @override
  String get planning_dateIdea_scrapbook_activity4 => 'Die letzten Seiten für später leer lassen';

  @override
  String get planning_dateIdea_diy_gift_title => 'Selbstgemachtes Geschenk';

  @override
  String get planning_dateIdea_diy_gift_about => 'Macht ein kleines Geschenk für jemanden, den ihr beide liebt. Es gemeinsam zu machen ist schon ein Geschenk für sich.';

  @override
  String get planning_dateIdea_diy_gift_activity1 => 'Jemanden zum Überraschen aussuchen';

  @override
  String get planning_dateIdea_diy_gift_activity2 => 'Etwas wählen, das leicht zu machen ist';

  @override
  String get planning_dateIdea_diy_gift_activity3 => 'Gemeinsam eine Karte schreiben';

  @override
  String get planning_dateIdea_diy_gift_activity4 => 'Es bis zum Tag verstecken';

  @override
  String get planning_dateIdea_learn_an_instrument_title => 'Ein Instrument lernen';

  @override
  String get planning_dateIdea_learn_an_instrument_about => 'Nehmt eine Gitarre, ein Keyboard oder eine Trommel zur Hand und lernt zusammen ein einfaches Lied. Bei null anzufangen ist leichter, wenn man nicht allein ist.';

  @override
  String get planning_dateIdea_learn_an_instrument_activity1 => 'Ein Anfänger-Tutorial finden';

  @override
  String get planning_dateIdea_learn_an_instrument_activity2 => 'Ein einfaches Lied lernen';

  @override
  String get planning_dateIdea_learn_an_instrument_activity3 => 'Euch beim Spielen und Singen abwechseln';

  @override
  String get planning_dateIdea_learn_an_instrument_activity4 => 'Es später für Freunde spielen';

  @override
  String get planning_dateIdea_make_a_short_film_title => 'Einen Kurzfilm drehen';

  @override
  String get planning_dateIdea_make_a_short_film_about => 'Dreht mit euren Handys eine kleine Geschichte. Sie gemeinsam zu planen und zu spielen macht großen Spaß.';

  @override
  String get planning_dateIdea_make_a_short_film_activity1 => 'Eine kurze Geschichte mit Pointe schreiben';

  @override
  String get planning_dateIdea_make_a_short_film_activity2 => 'Rollen verteilen';

  @override
  String get planning_dateIdea_make_a_short_film_activity3 => 'In ein paar Takes drehen';

  @override
  String get planning_dateIdea_make_a_short_film_activity4 => 'Ihn mit Popcorn anschauen';

  @override
  String get planning_dateIdea_sketch_each_other_title => 'Einander zeichnen';

  @override
  String get planning_dateIdea_sketch_each_other_about => 'Zeichnet Porträts voneinander, egal wie sie werden. Jemanden genau anzuschauen ist eine Form von Fürsorge.';

  @override
  String get planning_dateIdea_sketch_each_other_activity1 => 'Euch gegenübersitzen';

  @override
  String get planning_dateIdea_sketch_each_other_activity2 => 'Zehn Minuten lang zeichnen';

  @override
  String get planning_dateIdea_sketch_each_other_activity3 => 'Tauschen und vergleichen';

  @override
  String get planning_dateIdea_sketch_each_other_activity4 => 'Die Skizzen behalten';

  @override
  String get planning_dateIdea_bead_making_title => 'Perlen auffädeln';

  @override
  String get planning_dateIdea_bead_making_about => 'Fädelt füreinander Perlen zu Armbändern oder Ketten auf. Kleine Handarbeit lässt euch ohne Druck plaudern.';

  @override
  String get planning_dateIdea_bead_making_activity1 => 'Füreinander Farben aussuchen';

  @override
  String get planning_dateIdea_bead_making_activity2 => 'Jeder Farbe eine Bedeutung geben';

  @override
  String get planning_dateIdea_bead_making_activity3 => 'Die fertigen Stücke tauschen';

  @override
  String get planning_dateIdea_bead_making_activity4 => 'Sie ausführen';

  @override
  String get planning_dateIdea_tie_dye_day_title => 'Batik-Tag';

  @override
  String get planning_dateIdea_tie_dye_day_about => 'Färbt alten Stoff oder Oberteile in bunten Mustern. Ihr werdet überrascht sein, wie jedes Stück wird.';

  @override
  String get planning_dateIdea_tie_dye_day_activity1 => 'Schlichte Baumwollteile aussuchen';

  @override
  String get planning_dateIdea_tie_dye_day_activity2 => 'Auf verschiedene Arten falten und binden';

  @override
  String get planning_dateIdea_tie_dye_day_activity3 => 'Sie gemeinsam aufmachen';

  @override
  String get planning_dateIdea_tie_dye_day_activity4 => 'Zum Trocknen aufhängen';

  @override
  String get planning_dateIdea_try_a_new_restaurant_title => 'Ein neues Restaurant ausprobieren';

  @override
  String get planning_dateIdea_try_a_new_restaurant_about => 'Sucht einen Ort, an dem keiner von euch war, und bestellt etwas, das ihr sonst nicht esst. Das ist ein kleines Abenteuer beim Abendessen.';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity1 => 'Eine Küche wählen, die ihr noch nicht probiert habt';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity2 => 'Je ein Gericht zum Teilen bestellen';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity3 => 'Das Essen auf einer Skala von zehn bewerten';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity4 => 'Entscheiden, ob ihr wiederkommt';

  @override
  String get planning_dateIdea_cook_something_new_together_title => 'Gemeinsam etwas Neues kochen';

  @override
  String get planning_dateIdea_cook_something_new_together_about => 'Wählt ein Rezept, das ihr noch nie gemacht habt, und kocht es Seite an Seite. Die Arbeit zu teilen lässt das Essen besser schmecken.';

  @override
  String get planning_dateIdea_cook_something_new_together_activity1 => 'Ein Rezept wählen und dafür einkaufen';

  @override
  String get planning_dateIdea_cook_something_new_together_activity2 => 'Die Kochaufgaben aufteilen';

  @override
  String get planning_dateIdea_cook_something_new_together_activity3 => 'Beim Kochen probieren';

  @override
  String get planning_dateIdea_cook_something_new_together_activity4 => 'Bei Kerzenschein essen';

  @override
  String get planning_dateIdea_street_food_crawl_title => 'Street-Food-Tour';

  @override
  String get planning_dateIdea_street_food_crawl_about => 'Geht von Stand zu Stand und probiert überall einen Bissen. Das ist günstig, lecker und eine gute Art, eure Stadt zu sehen.';

  @override
  String get planning_dateIdea_street_food_crawl_activity1 => 'Euch jeweils ein kleines Budget setzen';

  @override
  String get planning_dateIdea_street_food_crawl_activity2 => 'Etwas probieren, das ihr nicht benennen könnt';

  @override
  String get planning_dateIdea_street_food_crawl_activity3 => 'Jede Station bewerten';

  @override
  String get planning_dateIdea_street_food_crawl_activity4 => 'Mit etwas Süßem enden';

  @override
  String get planning_dateIdea_market_trip_and_cook_title => 'Marktbesuch und Kochen';

  @override
  String get planning_dateIdea_market_trip_and_cook_about => 'Kauft gemeinsam auf einem Markt in der Nähe ein und kocht dann mit dem, was ihr gekauft habt. Frisches Essen zusammen auszusuchen ist ein Vergnügen.';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity1 => 'Euch jeweils drei Zutaten aussuchen';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity2 => 'Gemeinsam handeln';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity3 => 'Auf dem Heimweg das Essen planen';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity4 => 'Am selben Abend kochen und essen';

  @override
  String get planning_dateIdea_wine_tasting_title => 'Weinprobe';

  @override
  String get planning_dateIdea_wine_tasting_about => 'Probiert ein paar Weine oder Säfte und redet darüber, was euch auffällt. Beim Probieren langsamer zu werden macht den Abend besonders.';

  @override
  String get planning_dateIdea_wine_tasting_activity1 => 'Drei zum Probieren aussuchen';

  @override
  String get planning_dateIdea_wine_tasting_activity2 => 'Jeden Geschmack beschreiben';

  @override
  String get planning_dateIdea_wine_tasting_activity3 => 'Sie mit Snacks kombinieren';

  @override
  String get planning_dateIdea_wine_tasting_activity4 => 'Einen Favoriten wählen';

  @override
  String get planning_dateIdea_pizza_from_scratch_title => 'Pizza von Grund auf';

  @override
  String get planning_dateIdea_pizza_from_scratch_about => 'Macht den Teig, rollt ihn aus und belegt ihn reichlich. Alle bekommen genau die Pizza, die sie wollen.';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity1 => 'Den Teig gemeinsam machen';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity2 => 'Füreinander den Belag aussuchen';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity3 => 'Backen und vergleichen';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity4 => 'Ein Stück mit der Nachbarschaft teilen';

  @override
  String get planning_dateIdea_dessert_crawl_title => 'Dessert-Tour';

  @override
  String get planning_dateIdea_dessert_crawl_about => 'Lasst das Abendessen aus und zieht von einer süßen Köstlichkeit zur nächsten. Das ist verspielt und ein bisschen rebellisch.';

  @override
  String get planning_dateIdea_dessert_crawl_activity1 => 'Drei süße Orte aussuchen';

  @override
  String get planning_dateIdea_dessert_crawl_activity2 => 'An jedem ein Dessert teilen';

  @override
  String get planning_dateIdea_dessert_crawl_activity3 => 'Sie bewerten';

  @override
  String get planning_dateIdea_dessert_crawl_activity4 => 'Euren Gesamtsieger wählen';

  @override
  String get planning_dateIdea_coffee_or_tea_date_title => 'Kaffee- oder Tee-Date';

  @override
  String get planning_dateIdea_coffee_or_tea_date_about => 'Sucht euch ein gemütliches Café und sitzt so lange mit einem heißen Getränk da, wie ihr wollt. Keine Eile, nur Zeit zum Reden.';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity1 => 'Einen Ort wählen, den keiner von euch kennt';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity2 => 'Etwas Neues bestellen';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity3 => 'Euch gegenseitig drei Fragen stellen';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity4 => 'Die Handys in den Taschen lassen';

  @override
  String get planning_dateIdea_ice_cream_run_title => 'Eis holen';

  @override
  String get planning_dateIdea_ice_cream_run_about => 'Geht zu eurer liebsten Eisdiele und nehmt eure Leckereien mit an einen schönen Ort. Das ist günstig, süß und immer eine gute Zeit.';

  @override
  String get planning_dateIdea_ice_cream_run_activity1 => 'Eine Sorte probieren, die ihr noch nie hattet';

  @override
  String get planning_dateIdea_ice_cream_run_activity2 => 'Auf halbem Weg die Kugeln tauschen';

  @override
  String get planning_dateIdea_ice_cream_run_activity3 => 'Eine Bank zum Sitzen finden';

  @override
  String get planning_dateIdea_ice_cream_run_activity4 => 'Langsam nach Hause laufen';

  @override
  String get planning_dateIdea_backyard_cookout_title => 'Grillen im Garten';

  @override
  String get planning_dateIdea_backyard_cookout_about => 'Grillt, bratet oder röstet draußen etwas und esst es frisch. Draußen zu kochen fühlt sich wie eine Party zu zweit an.';

  @override
  String get planning_dateIdea_backyard_cookout_activity1 => 'Aussuchen, was auf den Grill kommt';

  @override
  String get planning_dateIdea_backyard_cookout_activity2 => 'Beilagen gemeinsam vorbereiten';

  @override
  String get planning_dateIdea_backyard_cookout_activity3 => 'Draußen essen, wenn es dunkel wird';

  @override
  String get planning_dateIdea_backyard_cookout_activity4 => 'Das Aufräumen teilen';

  @override
  String get planning_dateIdea_brunch_date_title => 'Brunch-Date';

  @override
  String get planning_dateIdea_brunch_date_about => 'Trefft euch am späten Vormittag zu einem langen, entspannten Essen. Das ist eine schöne Mitte zwischen Frühstück und Mittagessen.';

  @override
  String get planning_dateIdea_brunch_date_activity1 => 'Einen Ort mit guter Karte wählen';

  @override
  String get planning_dateIdea_brunch_date_activity2 => 'Zum Teilen bestellen';

  @override
  String get planning_dateIdea_brunch_date_activity3 => 'Bei einem zweiten Getränk verweilen';

  @override
  String get planning_dateIdea_brunch_date_activity4 => 'Danach spazieren gehen';

  @override
  String get planning_dateIdea_cooking_class_title => 'Kochkurs';

  @override
  String get planning_dateIdea_cooking_class_about => 'Nehmt an einem Kurs teil und lernt ein neues Gericht von einer Köchin oder einem Koch. Ihr geht mit einer neuen Fähigkeit und vollem Magen heim.';

  @override
  String get planning_dateIdea_cooking_class_activity1 => 'Ein Gericht aus einer anderen Kultur wählen';

  @override
  String get planning_dateIdea_cooking_class_activity2 => 'Als Team arbeiten';

  @override
  String get planning_dateIdea_cooking_class_activity3 => 'Das Ergebnis des anderen probieren';

  @override
  String get planning_dateIdea_cooking_class_activity4 => 'Es zu Hause noch einmal kochen';

  @override
  String get planning_dateIdea_cook_each_others_favourite_title => 'Das Lieblingsessen der anderen Person kochen';

  @override
  String get planning_dateIdea_cook_each_others_favourite_about => 'Ihr kocht jeweils das Gericht, das die andere Person am liebsten mag. So zeigt ihr, dass ihr darauf achtet, was ihr wichtig ist.';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity1 => 'Nach dem Rezept und der Geschichte dazu fragen';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity2 => 'In derselben Küche kochen';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity3 => 'Einander auftischen';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity4 => 'Sagen, was euch am besten gefallen hat';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_title => 'Frischsaft-Verkostung';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_about => 'Püriert oder presst verschiedene Früchte und probiert Kombinationen. Das ist gesund, bunt und einfach.';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity1 => 'Fünf Früchte kaufen, die ihr mögt';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity2 => 'Neue Kombinationen mischen';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity3 => 'Jeder einen Namen geben';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity4 => 'Für die beste abstimmen';

  @override
  String get planning_dateIdea_museum_visit_title => 'Museumsbesuch';

  @override
  String get planning_dateIdea_museum_visit_about => 'Verbringt einen Nachmittag damit, Dinge aus der Vergangenheit anzuschauen. In jedem Raum findet ihr etwas zum Reden.';

  @override
  String get planning_dateIdea_museum_visit_activity1 => 'Ein Museum wählen, in dem keiner von euch war';

  @override
  String get planning_dateIdea_museum_visit_activity2 => 'Euch jeweils ein Lieblingsstück aussuchen';

  @override
  String get planning_dateIdea_museum_visit_activity3 => 'Die Geschichte hinter einem Objekt erraten';

  @override
  String get planning_dateIdea_museum_visit_activity4 => 'Danach einen Snack essen';

  @override
  String get planning_dateIdea_art_gallery_title => 'Kunstgalerie';

  @override
  String get planning_dateIdea_art_gallery_about => 'Geht durch eine Galerie und sagt, was ihr in jedem Werk seht. So lernt ihr, wie die andere Person denkt.';

  @override
  String get planning_dateIdea_art_gallery_activity1 => 'Ein Werk wählen, das euch beiden gefällt';

  @override
  String get planning_dateIdea_art_gallery_activity2 => 'Eines wählen, das euch beiden nicht gefällt';

  @override
  String get planning_dateIdea_art_gallery_activity3 => 'Raten, was die Künstlerin oder der Künstler gemeint hat';

  @override
  String get planning_dateIdea_art_gallery_activity4 => 'Einen kleinen Druck kaufen';

  @override
  String get planning_dateIdea_live_music_title => 'Live-Musik';

  @override
  String get planning_dateIdea_live_music_about => 'Hört euch eine Band, eine Sängerin oder einen Chor live an. Einen Live-Moment zu teilen ist schwer zu übertreffen.';

  @override
  String get planning_dateIdea_live_music_activity1 => 'Ein Konzert in der Nähe finden';

  @override
  String get planning_dateIdea_live_music_activity2 => 'Früh kommen, um einen guten Platz zu haben';

  @override
  String get planning_dateIdea_live_music_activity3 => 'Bei bekannten Liedern mitsingen';

  @override
  String get planning_dateIdea_live_music_activity4 => 'Danach über euer Lieblingslied reden';

  @override
  String get planning_dateIdea_theatre_show_title => 'Theaterabend';

  @override
  String get planning_dateIdea_theatre_show_about => 'Seht euch ein Theaterstück, ein Musical oder eine Tanzaufführung an. Sich schick zu machen und eine Geschichte live zu sehen, fühlt sich wie ein Anlass an.';

  @override
  String get planning_dateIdea_theatre_show_activity1 => 'Eine Aufführung wählen, die euch beiden passt';

  @override
  String get planning_dateIdea_theatre_show_activity2 => 'Euch ein bisschen schick machen';

  @override
  String get planning_dateIdea_theatre_show_activity3 => 'In der Pause einen Snack teilen';

  @override
  String get planning_dateIdea_theatre_show_activity4 => 'Danach über die Figuren sprechen';

  @override
  String get planning_dateIdea_history_walk_title => 'Geschichtsspaziergang';

  @override
  String get planning_dateIdea_history_walk_about => 'Geht durch den alten Teil eurer Stadt und lest ihre Geschichten. Vertraute Orte werdet ihr neu sehen.';

  @override
  String get planning_dateIdea_history_walk_activity1 => 'Online eine Karte oder einen Führer finden';

  @override
  String get planning_dateIdea_history_walk_activity2 => 'An jedem alten Gebäude stehen bleiben';

  @override
  String get planning_dateIdea_history_walk_activity3 => 'An jeder Station ein Foto machen';

  @override
  String get planning_dateIdea_history_walk_activity4 => 'Danach noch eine Geschichte nachlesen';

  @override
  String get planning_dateIdea_bookshop_browse_title => 'Buchhandlung durchstöbern';

  @override
  String get planning_dateIdea_bookshop_browse_about => 'Schlendert durch eine Buchhandlung und sucht füreinander ein Buch aus. Ein Buch zu schenken zeigt, dass ihr einander kennt.';

  @override
  String get planning_dateIdea_bookshop_browse_activity1 => 'Ein kleines Budget setzen';

  @override
  String get planning_dateIdea_bookshop_browse_activity2 => 'Füreinander ein Buch aussuchen';

  @override
  String get planning_dateIdea_bookshop_browse_activity3 => 'Die erste Seite laut vorlesen';

  @override
  String get planning_dateIdea_bookshop_browse_activity4 => 'Danach etwas trinken';

  @override
  String get planning_dateIdea_learn_a_language_title => 'Eine Sprache lernen';

  @override
  String get planning_dateIdea_learn_a_language_about => 'Lernt ein paar Sätze in einer Sprache, die ihr beide lernen wollt. Ihr könnt aneinander üben.';

  @override
  String get planning_dateIdea_learn_a_language_activity1 => 'Eine Sprache wählen';

  @override
  String get planning_dateIdea_learn_a_language_activity2 => 'Zehn nützliche Wörter lernen';

  @override
  String get planning_dateIdea_learn_a_language_activity3 => 'Euch gegenseitig abfragen';

  @override
  String get planning_dateIdea_learn_a_language_activity4 => 'Sie die ganze Woche benutzen';

  @override
  String get planning_dateIdea_documentary_night_title => 'Dokuabend';

  @override
  String get planning_dateIdea_documentary_night_about => 'Schaut eine Dokumentation zu einem Thema, über das ihr wenig wisst. Danach habt ihr jede Menge Gesprächsstoff.';

  @override
  String get planning_dateIdea_documentary_night_activity1 => 'Euch beim Aussuchen des Themas abwechseln';

  @override
  String get planning_dateIdea_documentary_night_activity2 => 'Pausieren und teilen, was euch überrascht hat';

  @override
  String get planning_dateIdea_documentary_night_activity3 => 'Etwas nachschlagen, das erwähnt wurde';

  @override
  String get planning_dateIdea_documentary_night_activity4 => 'Entscheiden, was ihr als Nächstes schaut';

  @override
  String get planning_dateIdea_open_mic_night_title => 'Open-Mic-Abend';

  @override
  String get planning_dateIdea_open_mic_night_about => 'Geht zu einer Open-Mic-Bühne und hört lokale Talente. Das ist lebendig und günstig, und alles kann passieren.';

  @override
  String get planning_dateIdea_open_mic_night_activity1 => 'Einen Veranstaltungsort in eurer Nähe finden';

  @override
  String get planning_dateIdea_open_mic_night_activity2 => 'Einen Lieblingsauftritt wählen';

  @override
  String get planning_dateIdea_open_mic_night_activity3 => 'Laut anfeuern';

  @override
  String get planning_dateIdea_open_mic_night_activity4 => 'Euch gegenseitig zum Auftritt herausfordern';

  @override
  String get planning_dateIdea_local_festival_title => 'Lokales Fest';

  @override
  String get planning_dateIdea_local_festival_about => 'Besucht ein Festival, einen Jahrmarkt oder einen Umzug in eurer Gegend. In einer Menge mitzumachen gibt das Gefühl, Teil von etwas zu sein.';

  @override
  String get planning_dateIdea_local_festival_activity1 => 'Nachschauen, was diesen Monat los ist';

  @override
  String get planning_dateIdea_local_festival_activity2 => 'Das Festessen probieren';

  @override
  String get planning_dateIdea_local_festival_activity3 => 'Ein bisschen tanzen';

  @override
  String get planning_dateIdea_local_festival_activity4 => 'Ein Gruppenfoto machen';

  @override
  String get planning_dateIdea_heritage_site_visit_title => 'Besuch einer historischen Stätte';

  @override
  String get planning_dateIdea_heritage_site_visit_about => 'Besucht einen historischen Ort, eine Burg oder ein Denkmal in eurer Nähe. Zu verstehen, woher ihr kommt, gibt eurem Tag Tiefe.';

  @override
  String get planning_dateIdea_heritage_site_visit_activity1 => 'Vorher eine kurze Geschichte lesen';

  @override
  String get planning_dateIdea_heritage_site_visit_activity2 => 'An einer Führung teilnehmen, falls es eine gibt';

  @override
  String get planning_dateIdea_heritage_site_visit_activity3 => 'Am Eingang ein Foto machen';

  @override
  String get planning_dateIdea_heritage_site_visit_activity4 => 'Darüber reden, was ihr gelernt habt';

  @override
  String get planning_dateIdea_library_afternoon_title => 'Bibliotheksnachmittag';

  @override
  String get planning_dateIdea_library_afternoon_about => 'Verbringt einen ruhigen Nachmittag zwischen den Regalen und sucht euch etwas Neues aus. Das ist kostenlos und beruhigend.';

  @override
  String get planning_dateIdea_library_afternoon_activity1 => 'Füreinander ein Buch aussuchen';

  @override
  String get planning_dateIdea_library_afternoon_activity2 => 'Nebeneinander lesen';

  @override
  String get planning_dateIdea_library_afternoon_activity3 => 'Ein Thema finden, das keiner von euch kennt';

  @override
  String get planning_dateIdea_library_afternoon_activity4 => 'Etwas zum gemeinsamen Lesen ausleihen';

  @override
  String get planning_dateIdea_attend_a_talk_title => 'Einen Vortrag besuchen';

  @override
  String get planning_dateIdea_attend_a_talk_about => 'Geht zu einem kostenlosen Vortrag, einer Vorlesung oder einem Workshop zu einem Thema, das euch interessiert. Gemeinsam zu lernen gibt euch Neues zum Teilen.';

  @override
  String get planning_dateIdea_attend_a_talk_activity1 => 'Veranstaltungen in der Nähe nachschlagen';

  @override
  String get planning_dateIdea_attend_a_talk_activity2 => 'Ein Thema wählen, das ihr nicht kennt';

  @override
  String get planning_dateIdea_attend_a_talk_activity3 => 'Eine Frage stellen';

  @override
  String get planning_dateIdea_attend_a_talk_activity4 => 'Bei einem Getränk darüber reden';

  @override
  String get planning_dateIdea_spa_day_title => 'Wellnesstag';

  @override
  String get planning_dateIdea_spa_day_about => 'Verbringt einen Tag und lasst euch in einem Spa oder Salon verwöhnen. Ruhe und Fürsorge füreinander laden euch beide auf.';

  @override
  String get planning_dateIdea_spa_day_activity1 => 'Eine Massage oder Gesichtsbehandlung buchen';

  @override
  String get planning_dateIdea_spa_day_activity2 => 'Im Pool oder in der Sauna entspannen';

  @override
  String get planning_dateIdea_spa_day_activity3 => 'Eure bequemsten Sachen tragen';

  @override
  String get planning_dateIdea_spa_day_activity4 => 'Danach zum Mittagessen bleiben';

  @override
  String get planning_dateIdea_home_spa_night_title => 'Spa-Abend zu Hause';

  @override
  String get planning_dateIdea_home_spa_night_about => 'Verwandelt euer Bad für den Abend in ein Spa. Das ist günstig, einfach und fühlt sich verwöhnend an.';

  @override
  String get planning_dateIdea_home_spa_night_activity1 => 'Eine Gesichtsmaske aus Küchenzutaten machen';

  @override
  String get planning_dateIdea_home_spa_night_activity2 => 'Kerzen anzünden und leise Musik spielen';

  @override
  String get planning_dateIdea_home_spa_night_activity3 => 'Die Füße in warmem Wasser baden';

  @override
  String get planning_dateIdea_home_spa_night_activity4 => 'Kräutertee trinken';

  @override
  String get planning_dateIdea_foot_massage_swap_title => 'Fußmassage im Wechsel';

  @override
  String get planning_dateIdea_foot_massage_swap_about => 'Massiert euch gegenseitig sanft die Füße oder Hände. Fürsorgliche Berührung hilft euch beiden, zur Ruhe zu kommen.';

  @override
  String get planning_dateIdea_foot_massage_swap_activity1 => 'Etwas Öl oder Lotion anwärmen';

  @override
  String get planning_dateIdea_foot_massage_swap_activity2 => 'Je zehn Minuten massieren';

  @override
  String get planning_dateIdea_foot_massage_swap_activity3 => 'Fragen, was sich gut anfühlt';

  @override
  String get planning_dateIdea_foot_massage_swap_activity4 => 'Mit einem warmen Getränk abschließen';

  @override
  String get planning_dateIdea_meditate_together_title => 'Gemeinsam meditieren';

  @override
  String get planning_dateIdea_meditate_together_about => 'Sitzt still und atmet ein paar Minuten Seite an Seite. Gemeinsam nichts zu tun ist besser, als es klingt.';

  @override
  String get planning_dateIdea_meditate_together_activity1 => 'Eine kurze geführte Sitzung wählen';

  @override
  String get planning_dateIdea_meditate_together_activity2 => 'Bequem einander gegenübersitzen';

  @override
  String get planning_dateIdea_meditate_together_activity3 => 'Gemeinsam langsam atmen';

  @override
  String get planning_dateIdea_meditate_together_activity4 => 'Danach teilen, wie ihr euch fühlt';

  @override
  String get planning_dateIdea_nap_date_title => 'Nickerchen-Date';

  @override
  String get planning_dateIdea_nap_date_about => 'Plant zusammen einen Mittagsschlaf. Guter Schlaf wird unterschätzt, und geteilt ist er schöner.';

  @override
  String get planning_dateIdea_nap_date_activity1 => 'Die Vorhänge zuziehen';

  @override
  String get planning_dateIdea_nap_date_activity2 => 'Die Handys stummschalten';

  @override
  String get planning_dateIdea_nap_date_activity3 => 'Einen Wecker auf dreißig Minuten stellen';

  @override
  String get planning_dateIdea_nap_date_activity4 => 'Mit einem kalten Getränk aufwachen';

  @override
  String get planning_dateIdea_lazy_sunday_title => 'Fauler Sonntag';

  @override
  String get planning_dateIdea_lazy_sunday_about => 'Macht keine Pläne und geht den ganzen Tag in eurem eigenen Tempo. So kommt ihr nach einer vollen Woche beide runter.';

  @override
  String get planning_dateIdea_lazy_sunday_activity1 => 'Ausschlafen';

  @override
  String get planning_dateIdea_lazy_sunday_activity2 => 'Spät frühstücken';

  @override
  String get planning_dateIdea_lazy_sunday_activity3 => 'Einen Film für den Nachmittag aussuchen';

  @override
  String get planning_dateIdea_lazy_sunday_activity4 => 'In bequemer Kleidung bleiben';

  @override
  String get planning_dateIdea_hammock_afternoon_title => 'Hängemattennachmittag';

  @override
  String get planning_dateIdea_hammock_afternoon_about => 'Spannt eine Hängematte auf oder legt eine Matte in den Schatten und ruht euch aus. Sanfte Brise, gute Gesellschaft, nichts zu tun.';

  @override
  String get planning_dateIdea_hammock_afternoon_activity1 => 'Einen schattigen Platz finden';

  @override
  String get planning_dateIdea_hammock_afternoon_activity2 => 'Ein kaltes Getränk mitbringen';

  @override
  String get planning_dateIdea_hammock_afternoon_activity3 => 'Dem Rascheln der Blätter lauschen';

  @override
  String get planning_dateIdea_hammock_afternoon_activity4 => 'Über nichts Bestimmtes reden';

  @override
  String get planning_dateIdea_tea_and_talk_title => 'Tee und Gespräch';

  @override
  String get planning_dateIdea_tea_and_talk_about => 'Kocht eine Kanne Tee und führt ein langes, ruhiges Gespräch. So holt ihr auf einfache Weise wirklich nach, was war.';

  @override
  String get planning_dateIdea_tea_and_talk_activity1 => 'Etwas aufbrühen, das ihr beide mögt';

  @override
  String get planning_dateIdea_tea_and_talk_activity2 => 'Nach dem schönsten Teil eurer Woche fragen';

  @override
  String get planning_dateIdea_tea_and_talk_activity3 => 'Nach dem schwersten Teil fragen';

  @override
  String get planning_dateIdea_tea_and_talk_activity4 => 'Zuhören, ohne zu lösen';

  @override
  String get planning_dateIdea_gratitude_evening_title => 'Dankbarkeitsabend';

  @override
  String get planning_dateIdea_gratitude_evening_about => 'Sagt abwechselnd, wofür ihr aneinander und an eurem Leben dankbar seid. Es erinnert euch daran, warum ihr euch füreinander entschieden habt.';

  @override
  String get planning_dateIdea_gratitude_evening_activity1 => 'Je drei Dinge aufschreiben';

  @override
  String get planning_dateIdea_gratitude_evening_activity2 => 'Sie laut vorlesen';

  @override
  String get planning_dateIdea_gratitude_evening_activity3 => 'Ein paar mehr hinzufügen';

  @override
  String get planning_dateIdea_gratitude_evening_activity4 => 'Die Zettel in einem Glas aufbewahren';

  @override
  String get planning_dateIdea_phone_free_evening_title => 'Handyfreier Abend';

  @override
  String get planning_dateIdea_phone_free_evening_about => 'Schaltet eure Handys den ganzen Abend aus. Die volle Aufmerksamkeit voneinander ist selten, und sie tut gut.';

  @override
  String get planning_dateIdea_phone_free_evening_activity1 => 'Die Handys in ein anderes Zimmer legen';

  @override
  String get planning_dateIdea_phone_free_evening_activity2 => 'Kochen oder ein Spiel spielen';

  @override
  String get planning_dateIdea_phone_free_evening_activity3 => 'Eine Kerze anzünden';

  @override
  String get planning_dateIdea_phone_free_evening_activity4 => 'Merken, wie anders es sich anfühlt';

  @override
  String get planning_dateIdea_pool_day_title => 'Pooltag';

  @override
  String get planning_dateIdea_pool_day_about => 'Verbringt einen Nachmittag entspannt am Pool. Kühles Wasser und keine Pläne machen den Tag leicht.';

  @override
  String get planning_dateIdea_pool_day_activity1 => 'Ein Buch und Sonnencreme mitbringen';

  @override
  String get planning_dateIdea_pool_day_activity2 => 'Eine Weile zusammen treiben';

  @override
  String get planning_dateIdea_pool_day_activity3 => 'Einen kalten Snack teilen';

  @override
  String get planning_dateIdea_pool_day_activity4 => 'Zum Spaß eine Bahn um die Wette schwimmen';

  @override
  String get planning_dateIdea_stretch_and_breathe_title => 'Dehnen und atmen';

  @override
  String get planning_dateIdea_stretch_and_breathe_about => 'Macht eine sanfte Dehnübung und verlangsamt euren Atem. Euer Körper wird es euch beiden danken.';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity1 => 'Einem kurzen Video folgen';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity2 => 'Seite an Seite dehnen';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity3 => 'Gemeinsam Atemzüge zählen';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity4 => 'Mit einem Glas Wasser abschließen';

  @override
  String get planning_dateIdea_sit_by_the_water_title => 'Am Wasser sitzen';

  @override
  String get planning_dateIdea_sit_by_the_water_about => 'Sucht einen ruhigen Platz an einem See, Fluss oder am Meer und sitzt einfach da. Wasser beruhigt, und Stille fällt dort leicht.';

  @override
  String get planning_dateIdea_sit_by_the_water_activity1 => 'Eine Decke und etwas Obst mitbringen';

  @override
  String get planning_dateIdea_sit_by_the_water_activity2 => 'Dem Wasser zusehen';

  @override
  String get planning_dateIdea_sit_by_the_water_activity3 => 'Reden oder schweigen';

  @override
  String get planning_dateIdea_sit_by_the_water_activity4 => 'Bleiben, bis sich das Licht verändert';

  @override
  String get planning_dateIdea_night_drive_title => 'Nachtfahrt';

  @override
  String get planning_dateIdea_night_drive_about => 'Fahrt mit heruntergekurbelten Fenstern und Musik, ohne Plan. Stille Straßen bei Nacht fühlen sich wie ein Geheimnis an.';

  @override
  String get planning_dateIdea_night_drive_activity1 => 'Eine Playlist wählen, die ihr beide liebt';

  @override
  String get planning_dateIdea_night_drive_activity2 => 'Eine sichere, ruhige Strecke wählen';

  @override
  String get planning_dateIdea_night_drive_activity3 => 'Unterwegs für einen Snack anhalten';

  @override
  String get planning_dateIdea_night_drive_activity4 => 'An einem Ort mit Aussicht parken';

  @override
  String get planning_dateIdea_explore_a_new_town_title => 'Eine neue Stadt erkunden';

  @override
  String get planning_dateIdea_explore_a_new_town_about => 'Besucht eine Stadt oder ein Viertel, in dem ihr noch nie wart. Es gemeinsam zu entdecken macht es zu eurem.';

  @override
  String get planning_dateIdea_explore_a_new_town_activity1 => 'Einen Ort innerhalb von ein, zwei Stunden wählen';

  @override
  String get planning_dateIdea_explore_a_new_town_activity2 => 'Eine Weile ohne Karte umherstreifen';

  @override
  String get planning_dateIdea_explore_a_new_town_activity3 => 'An einem lokalen Ort essen';

  @override
  String get planning_dateIdea_explore_a_new_town_activity4 => 'Eine Sache zum Mitnehmen finden';

  @override
  String get planning_dateIdea_weekend_getaway_title => 'Wochenendausflug';

  @override
  String get planning_dateIdea_weekend_getaway_about => 'Verlasst die Stadt für eine oder zwei Nächte und seht etwas Neues. Ein Tapetenwechsel lässt euch beide richtig abschalten.';

  @override
  String get planning_dateIdea_weekend_getaway_activity1 => 'Einen Ort wählen, der zu eurem Budget passt';

  @override
  String get planning_dateIdea_weekend_getaway_activity2 => 'Eine Sache planen und den Rest offen lassen';

  @override
  String get planning_dateIdea_weekend_getaway_activity3 => 'Ein Essen genießen, an das ihr euch erinnern werdet';

  @override
  String get planning_dateIdea_weekend_getaway_activity4 => 'Viele Fotos machen';

  @override
  String get planning_dateIdea_hot_air_balloon_title => 'Heißluftballon';

  @override
  String get planning_dateIdea_hot_air_balloon_about => 'Schwebt bei Sonnenaufgang über der Landschaft. Das ist ein Moment von der Löffelliste, den ihr teilt.';

  @override
  String get planning_dateIdea_hot_air_balloon_activity1 => 'Einen Flug an einem klaren Tag buchen';

  @override
  String get planning_dateIdea_hot_air_balloon_activity2 => 'Euch warm anziehen';

  @override
  String get planning_dateIdea_hot_air_balloon_activity3 => 'Beim Aufsteigen Händchen halten';

  @override
  String get planning_dateIdea_hot_air_balloon_activity4 => 'Nach der Landung frühstücken';

  @override
  String get planning_dateIdea_road_trip_title => 'Roadtrip';

  @override
  String get planning_dateIdea_road_trip_about => 'Wählt eine Richtung, tankt voll und fahrt los. Die Reise ist das Ziel.';

  @override
  String get planning_dateIdea_road_trip_activity1 => 'Gemeinsam eine Playlist machen';

  @override
  String get planning_dateIdea_road_trip_activity2 => 'Snacks und Wasser einpacken';

  @override
  String get planning_dateIdea_road_trip_activity3 => 'Bei allem Interessanten anhalten';

  @override
  String get planning_dateIdea_road_trip_activity4 => 'Euch beim Fahren und Navigieren abwechseln';

  @override
  String get planning_dateIdea_tourist_in_your_city_title => 'Touristen in der eigenen Stadt';

  @override
  String get planning_dateIdea_tourist_in_your_city_about => 'Verbringt einen Tag an den Orten, die Besucher sehen, in eurer eigenen Stadt. Ihr werdet Dinge entdecken, die euch nie aufgefallen sind.';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity1 => 'Die Top-Sehenswürdigkeiten nachschlagen';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity2 => 'An jeder ein Foto machen';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity3 => 'Wie Touristen essen';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity4 => 'Eure eigene Stadt auf einer Skala von zehn bewerten';

  @override
  String get planning_dateIdea_amusement_park_title => 'Freizeitpark';

  @override
  String get planning_dateIdea_amusement_park_about => 'Fahrt die Fahrgeschäfte und esst die Snacks wie Kinder. Gemeinsam zu kreischen bringt euch näher, als man denkt.';

  @override
  String get planning_dateIdea_amusement_park_activity1 => 'Eure Pflicht-Fahrgeschäfte aussuchen';

  @override
  String get planning_dateIdea_amusement_park_activity2 => 'Bei der gruseligen Bahn Händchen halten';

  @override
  String get planning_dateIdea_amusement_park_activity3 => 'Etwas Süßes teilen';

  @override
  String get planning_dateIdea_amusement_park_activity4 => 'An einer Bude einen Preis gewinnen';

  @override
  String get planning_dateIdea_boat_ride_title => 'Bootsfahrt';

  @override
  String get planning_dateIdea_boat_ride_about => 'Nehmt ein Boot über einen See, einen Fluss oder das Meer. Auf dem Wasser sieht alles anders aus.';

  @override
  String get planning_dateIdea_boat_ride_activity1 => 'Eine kurze Fahrt wählen';

  @override
  String get planning_dateIdea_boat_ride_activity2 => 'Eine leichte Jacke mitbringen';

  @override
  String get planning_dateIdea_boat_ride_activity3 => 'Zusehen, wie das Ufer vorbeizieht';

  @override
  String get planning_dateIdea_boat_ride_activity4 => 'An Deck einen Snack teilen';

  @override
  String get planning_dateIdea_camping_title => 'Camping';

  @override
  String get planning_dateIdea_camping_about => 'Verbringt eine Nacht unter Zeltplane oder Sternen. Ihr kocht, plaudert und schlaft weit weg vom Lärm.';

  @override
  String get planning_dateIdea_camping_activity1 => 'Einen sicheren, ruhigen Platz wählen';

  @override
  String get planning_dateIdea_camping_activity2 => 'Essen einpacken, das sich leicht kochen lässt';

  @override
  String get planning_dateIdea_camping_activity3 => 'Ein Feuer machen, falls es erlaubt ist';

  @override
  String get planning_dateIdea_camping_activity4 => 'Früh aufwachen, um den Sonnenaufgang zu sehen';

  @override
  String get planning_dateIdea_volunteer_together_title => 'Gemeinsam helfen';

  @override
  String get planning_dateIdea_volunteer_together_about => 'Schenkt einen Nachmittag einer Sache, die euch beiden am Herzen liegt. Als Paar anderen zu helfen fühlt sich gut an und zeigt, was euch wichtig ist.';

  @override
  String get planning_dateIdea_volunteer_together_activity1 => 'Ein gemeinsames Anliegen wählen';

  @override
  String get planning_dateIdea_volunteer_together_activity2 => 'Sich für eine kurze Schicht eintragen';

  @override
  String get planning_dateIdea_volunteer_together_activity3 => 'Darüber reden, wie es sich angefühlt hat';

  @override
  String get planning_dateIdea_volunteer_together_activity4 => 'Planen, es noch einmal zu tun';

  @override
  String get planning_dateIdea_market_wander_title => 'Über den Markt schlendern';

  @override
  String get planning_dateIdea_market_wander_about => 'Schlendert ohne Liste über einen belebten Markt. Farben, Lärm und kleine Schätze sind überall.';

  @override
  String get planning_dateIdea_market_wander_activity1 => 'Euch jeweils ein kleines Budget setzen';

  @override
  String get planning_dateIdea_market_wander_activity2 => 'Füreinander etwas finden';

  @override
  String get planning_dateIdea_market_wander_activity3 => 'Einen Snack von einem Stand probieren';

  @override
  String get planning_dateIdea_market_wander_activity4 => 'Gemeinsam feilschen';

  @override
  String get planning_dateIdea_random_bus_ride_title => 'Zufällige Busfahrt';

  @override
  String get planning_dateIdea_random_bus_ride_about => 'Steigt in einen Bus oder Trotro, fahrt bis zur Endhaltestelle und schaut, was dort ist. Das kostet fast nichts.';

  @override
  String get planning_dateIdea_random_bus_ride_activity1 => 'Eine Linie wählen, die ihr noch nie genommen habt';

  @override
  String get planning_dateIdea_random_bus_ride_activity2 => 'An einer Haltestelle aussteigen, die interessant aussieht';

  @override
  String get planning_dateIdea_random_bus_ride_activity3 => 'Einen Ort zum Essen finden';

  @override
  String get planning_dateIdea_random_bus_ride_activity4 => 'Gemeinsam nach Hause finden';

  @override
  String get planning_dateIdea_mystery_date_title => 'Überraschungs-Date';

  @override
  String get planning_dateIdea_mystery_date_about => 'Eine Person plant den ganzen Tag und hält ihn geheim. Einander die Überraschung anzuvertrauen ist der halbe Spaß.';

  @override
  String get planning_dateIdea_mystery_date_activity1 => 'Auswählen, wer plant';

  @override
  String get planning_dateIdea_mystery_date_activity2 => 'Nur die Uhrzeit zum Treffen nennen';

  @override
  String get planning_dateIdea_mystery_date_activity3 => 'Euch auf alles einstellen';

  @override
  String get planning_dateIdea_mystery_date_activity4 => 'Beim nächsten Mal die Rollen tauschen';

  @override
  String get planning_dateIdea_waterfall_trip_title => 'Ausflug zum Wasserfall';

  @override
  String get planning_dateIdea_waterfall_trip_about => 'Geht zu einem Wasserfall und kühlt euch im Sprühnebel ab. Das Rauschen und das Grün um euch erfrischen euch beide.';

  @override
  String get planning_dateIdea_waterfall_trip_activity1 => 'Einen sicheren, bekannten Weg wählen';

  @override
  String get planning_dateIdea_waterfall_trip_activity2 => 'Wasser und einen Snack mitbringen';

  @override
  String get planning_dateIdea_waterfall_trip_activity3 => 'Fotos in der Gischt machen';

  @override
  String get planning_dateIdea_waterfall_trip_activity4 => 'Ausruhen und das Rauschen genießen';

  @override
  String get planning_catScrResetTitle => 'Die Vorlage zurücksetzen?';

  @override
  String get planning_catScrResetBody => 'Neue Pläne beginnen mit der Version von Attune. Pläne, die du schon erstellt hast, bleiben unverändert.';

  @override
  String get planning_catScrResetConfirm => 'Zurücksetzen';

  @override
  String planning_catScrDeleteTitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name mit $count Plänen löschen?',
      one: '$name mit 1 Plan löschen?',
    );
    return '$_temp0';
  }

  @override
  String get planning_catScrDeleteBody => 'Du kannst den Support bitten, sie innerhalb von 30 Tagen wiederherzustellen.';

  @override
  String get planning_catScrDeleteConfirm => 'Löschen';

  @override
  String get planning_catScrOptionsTooltip => 'Kategorieoptionen';

  @override
  String get planning_catScrMenuClosed => 'Erledigt & archiviert';

  @override
  String get planning_catScrMenuEditTemplate => 'Vorlage bearbeiten';

  @override
  String get planning_catScrMenuEdit => 'Umbenennen oder Stil ändern';

  @override
  String get planning_catScrMenuShow => 'In der Planung anzeigen';

  @override
  String get planning_catScrMenuHide => 'Ausblenden';

  @override
  String get planning_catScrMenuReset => 'Vorlage zurücksetzen';

  @override
  String get planning_catScrMenuDelete => 'Kategorie löschen';

  @override
  String get planning_catScrNewNote => 'Neue Notiz';

  @override
  String get planning_catScrNewPlan => 'Neuer Plan';

  @override
  String get planning_catScrLoadingNotes => 'Notizen werden geladen';

  @override
  String get planning_catScrLoadingPlans => 'Pläne werden geladen';

  @override
  String get planning_catScrNoNotes => 'Noch keine Notizen';

  @override
  String get planning_catScrNoPlans => 'Hier gibt es noch keine Pläne';

  @override
  String get planning_catScrNoNotesDetail => 'Schreib etwas auf, dann seht ihr es beide.';

  @override
  String get planning_catScrNoPlansDetail => 'Beginne einen Plan, und ihr seht ihn beide hier.';

  @override
  String get planning_catScrWriteOne => 'Eine schreiben';

  @override
  String get planning_catScrStartOne => 'Einen beginnen';

  @override
  String get planning_catScrLoadingMore => 'Mehr wird geladen';

  @override
  String get planning_catScrLoadMoreFailed => 'Mehr konnte nicht geladen werden. Nochmal versuchen';

  @override
  String get planning_catScrNothingFinished => 'Noch nichts erledigt';

  @override
  String get planning_catScrPinned => 'Angeheftet';

  @override
  String planning_catScrChecklistDone(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get planning_catScrPreviousDates => 'Frühere Daten';

  @override
  String planning_catScrLovedNudge(String title) {
    return 'Wie war $title? Schreib auf, was dir gefallen hat.';
  }

  @override
  String get planning_catScrLoadingDateIdeas => 'Date-Ideen werden geladen';

  @override
  String get planning_catScrSurpriseUs => 'Überrasch uns';

  @override
  String get planning_catScrBrowseIdeas => 'Ideen ansehen';

  @override
  String get planning_catScrReadyTitle => 'Bereit für einen Date-Abend?';

  @override
  String get planning_catScrReadyBody => 'Sieh dir Ideen an und plane einen, der euch beiden gefällt, oder tippe auf „Überrasch uns“, und wir suchen einen für euch aus.';

  @override
  String get planning_catScrIdeasRetry => 'Ideen konnten nicht geladen werden. Nochmal versuchen';

  @override
  String get planning_catScrLikesPrivate => 'Markiere Ideen beim Stöbern mit „Gefällt mir“. Deine Likes bleiben privat, bis ihr beide dieselbe Idee mögt.';

  @override
  String get planning_catScrLoading => 'Wird geladen';

  @override
  String get planning_catScrNoDatesYet => 'Date-Abende, die ihr hattet, erscheinen hier.';

  @override
  String get planning_guidePlusFaqQ => 'Warum hat mein neuer Plan leer begonnen?';

  @override
  String get planning_guidePlusFaqA => 'Einen Plan aus dieser Vorlage zu beginnen gehört zu Plus. Ohne Plus beginnt ein neuer Plan leer, und du kannst auf „Vorlage verwenden“ tippen, um Plus zu sehen.';

  @override
  String get planning_guideOwnPlans_title => 'Eure eigenen Pläne';

  @override
  String get planning_guideOwnPlans_heading => 'So funktionieren eure eigenen Pläne';

  @override
  String get planning_guideOwnPlans_blocksTitle => 'Die Blöcke in deinem Plan';

  @override
  String get planning_guideOwnPlans_note => 'Füge die Blöcke, die du brauchst, mit „Einfügen“ hinzu, in der Leiste unten in deinem Plan.';

  @override
  String get planning_guideOwnPlans_about => 'Ein Plan in einer Kategorie, die du erstellt hast, beginnt leer, und du wählst die Blöcke, die er braucht.';

  @override
  String get planning_guideOwnPlans_step1 => 'Tippe auf der Kategorieseite auf + und gib deinem Plan einen Titel.';

  @override
  String get planning_guideOwnPlans_step2 => 'Tippe in deinem Plan unten in der Leiste auf „Einfügen“.';

  @override
  String get planning_guideOwnPlans_step3 => 'Tippe auf einen Block, zum Beispiel „Checkliste“, „Datum“, „Ort“ oder „Budget“, und er landet dort, wo dein Cursor ist.';

  @override
  String get planning_guideOwnPlans_step4 => 'Du kannst weitere Blöcke hinzufügen, wenn dein Plan wächst.';

  @override
  String get planning_guideOwnPlans_step5 => 'Komm jederzeit zurück, und dein Partner kann ebenfalls etwas hinzufügen und ändern.';

  @override
  String get planning_guideOwnPlans_tip1 => 'Beginne mit den ein oder zwei Blöcken, die du brauchst, und füge später weitere hinzu.';

  @override
  String get planning_guideOwnPlans_tip2 => 'Ein Countdown zählt bis zu einem Datum. Wenn dein Plan mehr als ein Datum hat, tippe auf den Countdown, um zu wählen, welches er nutzt.';

  @override
  String get planning_guideOwnPlans_faq1Q => 'Kann ich jeden neuen Plan mit denselben Blöcken beginnen lassen?';

  @override
  String get planning_guideOwnPlans_faq1A => 'Ja, tippe im Menü der Kategorie auf „Vorlage bearbeiten“, und neue Pläne können dann damit beginnen.';

  @override
  String get planning_guideOwnPlans_faq2Q => 'Wo landet ein neuer Block?';

  @override
  String get planning_guideOwnPlans_faq2A => 'Er landet dort, wo dein Cursor ist. Ist kein Cursor da, kommt er nach dem Block, auf den du zuletzt getippt hast, oder ans Ende.';

  @override
  String get planning_guideOwnPlans_faq3Q => 'Erscheint ein Datum in meinem Kalender?';

  @override
  String get planning_guideOwnPlans_faq3A => 'Ja, ein Datum, das du in einem Block „Datum“ festlegst, erscheint im Tab „Kalender“.';

  @override
  String get planning_guideOwnPlans_faq4Q => 'Kann ich einen Block verschieben oder löschen?';

  @override
  String get planning_guideOwnPlans_faq4A => 'Ja, öffne das Menü des Blocks und tippe auf „Nach oben“, „Nach unten“ oder „Löschen“.';

  @override
  String get planning_guideDateNights_title => 'Date-Abende';

  @override
  String get planning_guideDateNights_heading => 'So funktioniert die Planung eines Date-Abends';

  @override
  String get planning_guideDateNights_blocksTitle => 'Die Blöcke in deinem Date-Abend-Plan';

  @override
  String get planning_guideDateNights_note => 'Plant einen Abend zu zweit, zählt bis dahin herunter und bewahrt eure Erinnerungen daran auf.';

  @override
  String get planning_guideDateNights_about => '„Date-Abende“ hilft euch, einen Abend zu zweit zu planen, und bewahrt danach auf, was euch gefallen hat, und eure Fotos.';

  @override
  String get planning_guideDateNights_step1 => 'Wenn du einen Date-Abend-Plan erstellst, wirst du gefragt: „Wann ist das Date?“. Wenn du es noch nicht weißt, kannst du auf „Überspringen“ tippen.';

  @override
  String get planning_guideDateNights_step2 => 'Fülle „Wo“ aus und schreibe dann deinen Plan unter „Der Plan“.';

  @override
  String get planning_guideDateNights_step3 => 'Wenn du einen Link zur Idee hast, füge ihn unter „Ideen-Link“ hinzu.';

  @override
  String get planning_guideDateNights_step4 => 'Trage unter „Ausgaben“ ein, was du ausgeben willst. Dort stehen schon „Essen“, „Getränke“ und „Transport“.';

  @override
  String get planning_guideDateNights_step5 => 'Schreibe nach dem Abend auf, was euch gefallen hat, und füge deine Fotos oder Videos zu „Andenken“ hinzu.';

  @override
  String get planning_guideDateNights_tip1 => 'Wenn du nicht weißt, was ihr tun sollt, tippe auf der Seite „Date-Abende“ auf „Ideen ansehen“ oder „Überrasch uns“.';

  @override
  String get planning_guideDateNights_tip2 => 'Füge das Datum hinzu, sobald du es kennst, denn dann startet der Countdown.';

  @override
  String get planning_guideDateNights_tip3 => 'Schreibe bald nach dem Abend auf, was euch gefallen hat, denn kleine Dinge vergisst man leicht.';

  @override
  String get planning_guideDateNights_faq1Q => 'Kann ich einen Date-Abend planen, bevor ich das Datum kenne?';

  @override
  String get planning_guideDateNights_faq1A => 'Ja, tippe auf „Überspringen“, wenn dein Date-Abend-Plan nach dem Datum fragt, und du kannst es später hinzufügen.';

  @override
  String get planning_guideDateNights_faq2Q => 'Erscheint das Datum in meinem Kalender?';

  @override
  String get planning_guideDateNights_faq2A => 'Ja, das Datum unter „Wann“ erscheint im Tab „Kalender“.';

  @override
  String get planning_guideDateNights_faq3Q => 'Erscheint mein Date-Abend auf der Karte?';

  @override
  String get planning_guideDateNights_faq3A => 'Ja, sobald „Wo“ einen Ort hat, erscheint er als Pin im Tab „Karte“, und wenn du auf den Pin tippst, öffnet sich dein Date-Abend-Plan.';

  @override
  String get planning_guideDateNights_faq4Q => 'Kann mein Partner die Ideen sehen, die mir gefallen?';

  @override
  String get planning_guideDateNights_faq4A => 'Nein, deine Likes sind privat, und eine Idee wird erst als gemocht angezeigt, wenn sie auch deinem Partner gefällt.';

  @override
  String get planning_guideDateNights_faq5Q => 'Was macht „Überrasch uns“?';

  @override
  String get planning_guideDateNights_faq5A => 'Es wählt zufällig eine Date-Idee aus und überspringt jede Idee, die du in den letzten 30 Tagen geplant hast. Mit „Noch eine“ wählst du neu.';

  @override
  String get planning_guideDateNights_faq6Q => 'Kann ich ein Video zu „Andenken“ hinzufügen?';

  @override
  String get planning_guideDateNights_faq6A => 'Ja, tippe auf „Video hinzufügen“. Ein Video darf bis zu 3 Minuten lang sein.';

  @override
  String get planning_guideDiet_title => 'Ernährung';

  @override
  String get planning_guideDiet_heading => 'So funktioniert die Planung deiner Mahlzeiten';

  @override
  String get planning_guideDiet_blocksTitle => 'Die Blöcke in deinem Essensplan';

  @override
  String get planning_guideDiet_note => 'Plane deine Mahlzeiten für die Woche und koche öfter zu Hause.';

  @override
  String get planning_guideDiet_about => '„Ernährung“ hilft dir, deine Mahlzeiten für die Woche zu planen, und zählt auch, wie oft du zu Hause kochst.';

  @override
  String get planning_guideDiet_step1 => 'Wenn du einen Essensplan erstellst, wirst du gefragt, wie oft pro Woche du zu Hause kochen willst. Du kannst von 1 bis 7 wählen.';

  @override
  String get planning_guideDiet_step2 => 'Fülle die Tabelle „Speiseplan“ für jeden Tag aus.';

  @override
  String get planning_guideDiet_step3 => 'Trage unter „Einkaufen“ ein, was du kaufen musst.';

  @override
  String get planning_guideDiet_step4 => 'Tippe jedes Mal, wenn du zu Hause kochst, bei „Zu Hause kochen“ auf „Heute gemacht“.';

  @override
  String get planning_guideDiet_step5 => 'Wenn du einen Tag vergessen hast, tippe auf „Anderer Tag“ und wähle ihn aus.';

  @override
  String get planning_guideDiet_tip1 => 'Wähle eine Zahl, die du halten kannst, und tippe auf „Mal pro Woche“, wenn du sie ändern willst.';

  @override
  String get planning_guideDiet_tip2 => 'Jeden Montag beginnt eine neue Woche, und die letzte Woche wird nicht übertragen.';

  @override
  String get planning_guideDiet_faq1Q => 'Wie oft pro Woche kann ich wählen?';

  @override
  String get planning_guideDiet_faq1A => 'Du kannst von einmal pro Woche bis zu 7-mal pro Woche wählen.';

  @override
  String get planning_guideDiet_faq2Q => 'Kann mein Partner auch einen Tag markieren?';

  @override
  String get planning_guideDiet_faq2A => 'Ja, du oder dein Partner könnt auf „Heute gemacht“ tippen, und jeder Tag zählt einmal.';

  @override
  String get planning_guideDiet_faq3Q => 'Ich habe vergessen, gestern zu tippen. Kann ich das korrigieren?';

  @override
  String get planning_guideDiet_faq3A => 'Ja, tippe auf „Anderer Tag“, und du kannst jeden der letzten 7 Tage wählen.';

  @override
  String get planning_guideDiet_faq4Q => 'Wann beginnt die Woche neu?';

  @override
  String get planning_guideDiet_faq4A => 'Sie beginnt jeden Montag neu.';

  @override
  String get planning_guideDiet_faq5Q => 'Kann ich sehen, wie es bisher gelaufen ist?';

  @override
  String get planning_guideDiet_faq5A => 'Ja, „Fortschritt im Zeitverlauf“ zeigt jede vergangene Woche als Balken.';

  @override
  String get planning_guideEvents_title => 'Veranstaltungen';

  @override
  String get planning_guideEvents_heading => 'So funktioniert die Planung einer Veranstaltung';

  @override
  String get planning_guideEvents_blocksTitle => 'Die Blöcke in deinem Veranstaltungsplan';

  @override
  String get planning_guideEvents_note => 'Plane einen großen Tag, etwa eine Hochzeit oder einen Geburtstag, mit allem an einem Ort.';

  @override
  String get planning_guideEvents_about => '„Veranstaltungen“ ist für große Tage, die du mit deinem Partner planst, und hält Datum, Kosten, Buchungen und Gäste in einem Plan zusammen.';

  @override
  String get planning_guideEvents_step1 => 'Wenn du einen Veranstaltungsplan erstellst, wählst du, was ihr feiert, und fügst dann den Tag hinzu, wenn du ihn kennst.';

  @override
  String get planning_guideEvents_step2 => 'Tippe auf dem Titelbild auf den Namen, um deine Veranstaltung umzubenennen.';

  @override
  String get planning_guideEvents_step3 => 'Trage deine Beträge unter „Ausgaben“ ein, dessen Zeilen ohne Beträge beginnen.';

  @override
  String get planning_guideEvents_step4 => 'Arbeite „Zu buchen“ ab und hake jedes ab, sobald es gebucht ist.';

  @override
  String get planning_guideEvents_step5 => 'Füge deine Gäste zur Tabelle „Gäste“ hinzu.';

  @override
  String get planning_guideEvents_tip1 => 'Wähle die Art gleich am Anfang, denn die Liste „Zu buchen“ und die Kosten sind für diese Art gemacht.';

  @override
  String get planning_guideEvents_tip2 => 'Tippe über der Gästeliste auf eine Zahl, etwa „Zugesagt“, um nur diese Gäste zu sehen.';

  @override
  String get planning_guideEvents_tip3 => 'Füge deine Catering-Firma, deinen Veranstaltungsort und deine anderen Dienstleister zu „Dienstleister“ hinzu, damit du oder dein Partner sie mit einem Tippen aus eurem Veranstaltungsplan anrufen oder ihnen schreiben könnt.';

  @override
  String get planning_guideEvents_faq1Q => 'Welche Arten von Veranstaltungen kann ich wählen?';

  @override
  String get planning_guideEvents_faq1A => 'Du kannst „Hochzeit“, „Geburtstag“, „Jahrestag“, „Verlobung“, „Babyparty“, „Abschluss“, „Feier“ oder „Etwas anderes“ wählen.';

  @override
  String get planning_guideEvents_faq2Q => 'Kann ich die Art später ändern?';

  @override
  String get planning_guideEvents_faq2A => 'Ja, tippe auf dem Titelbild unter dem Namen auf die Art, und deine Listen bleiben, wie sie sind.';

  @override
  String get planning_guideEvents_faq3Q => 'Hat ein Jahrestag eine Gästeliste?';

  @override
  String get planning_guideEvents_faq3A => 'Nein, wenn du am Anfang „Jahrestag“ wählst, hat dein Veranstaltungsplan keine Tabelle „Gäste“.';

  @override
  String get planning_guideEvents_faq4Q => 'Wie viele Gäste kann ich hinzufügen?';

  @override
  String get planning_guideEvents_faq4A => 'Du kannst bis zu 500 hinzufügen.';

  @override
  String get planning_guideEvents_faq5Q => 'Wie sehe ich nur die Gäste, die kommen?';

  @override
  String get planning_guideEvents_faq5A => 'Tippe über der Liste auf „Zugesagt“, und tippe noch einmal, um alle zu sehen.';

  @override
  String get planning_guideEvents_faq6Q => 'Kann ich die Fragen überspringen?';

  @override
  String get planning_guideEvents_faq6A => 'Ja, tippe auf „Überspringen“, und dein Veranstaltungsplan beginnt dann mit der Vorlage, wie sie ist.';

  @override
  String get planning_guideBaby_title => 'Baby';

  @override
  String get planning_guideBaby_heading => 'So funktioniert die Planung für dein Baby';

  @override
  String get planning_guideBaby_blocksTitle => 'Die Blöcke in deinem Babyplan';

  @override
  String get planning_guideBaby_note => 'Bereitet euch gemeinsam auf euer Baby vor, mit Geburtstermin, Kliniktasche und Kinderzimmer an einem Ort.';

  @override
  String get planning_guideBaby_about => '„Baby“ ist für die Monate, bevor euer Baby ankommt, und hält Geburtstermin, Packliste, wen ihr anrufen könnt und die Namen, die euch gefallen, in einem Plan zusammen.';

  @override
  String get planning_guideBaby_step1 => 'Wenn du einen Babyplan erstellst, füge den Geburtstermin hinzu, wenn du ihn kennst, und der Countdown zählt bis dahin.';

  @override
  String get planning_guideBaby_step2 => 'Hake die Kliniktasche ab, während du packst, und beginne mit dem, was die gebärende Person braucht.';

  @override
  String get planning_guideBaby_step3 => 'Füge deine Hebamme, deine Klinik und alle anderen, die du vielleicht anrufen musst, zu „Hebamme & Klinik“ hinzu.';

  @override
  String get planning_guideBaby_step4 => 'Arbeite die Liste „Kinderzimmer“ ab, während du alles vorbereitest.';

  @override
  String get planning_guideBaby_step5 => 'Füge Namen zu „Namen, die uns gefallen“ hinzu und gib den Namen, die du liebst, ein Herz.';

  @override
  String get planning_guideBaby_tip1 => 'Packe die Kliniktasche ein paar Wochen vor dem Geburtstermin, damit sie bereit ist, falls dein Baby früher kommt.';

  @override
  String get planning_guideBaby_tip2 => 'Trage zuerst die Klinik und die Hebamme ein, damit du oder dein Partner sie mit einem Tippen anrufen könnt, wenn es so weit ist.';

  @override
  String get planning_guideBaby_faq1Q => 'Kann mein Partner die Namen sehen, denen ich ein Herz gebe?';

  @override
  String get planning_guideBaby_faq1A => 'Nein, deine Herzen sind privat, und ein Name wird erst als geliebt angezeigt, wenn ihr beide ihm ein Herz gebt.';

  @override
  String get planning_guideBaby_faq2Q => 'Was ist, wenn sich der Geburtstermin ändert?';

  @override
  String get planning_guideBaby_faq2A => 'Tippe auf den Geburtstermin und ändere ihn, und der Countdown ändert sich mit.';

  @override
  String get planning_guideBaby_faq3Q => 'Kann ich Dinge zur Kliniktasche hinzufügen?';

  @override
  String get planning_guideBaby_faq3A => 'Ja, tippe unten in der Liste auf „Eintrag hinzufügen“, und du kannst Dinge löschen, die du nicht brauchst.';

  @override
  String get planning_guideBaby_faq4Q => 'Erscheint der Geburtstermin in meinem Kalender?';

  @override
  String get planning_guideBaby_faq4A => 'Ja, der Geburtstermin erscheint im Tab „Kalender“.';

  @override
  String get planning_guideFamily_title => 'Familie';

  @override
  String get planning_guideFamily_heading => 'So funktioniert die Planung für deine Familie';

  @override
  String get planning_guideFamily_blocksTitle => 'Die Blöcke in deinem Familienplan';

  @override
  String get planning_guideFamily_note => 'Behalte Besuche, Gebühren und Aktivitäten der Kinder und wen du anrufen musst an einem Ort im Blick.';

  @override
  String get planning_guideFamily_about => '„Familie“ ist dafür da, das Familienleben gemeinsam zu organisieren, etwa Termine, Schulgebühren und Aktivitäten der Kinder und die Menschen, die ihr dafür anruft.';

  @override
  String get planning_guideFamily_step1 => 'Tippe auf + und gib deinem Familienplan einen Titel, zum Beispiel „Dieses Halbjahr“.';

  @override
  String get planning_guideFamily_step2 => 'Hake die Liste „Kinder“ nach und nach ab und füge die Dinge jedes Kindes hinzu.';

  @override
  String get planning_guideFamily_step3 => 'Lege den nächsten Termin fest, etwa bei der Ärztin oder beim Zahnarzt, und er erscheint im Tab „Kalender“.';

  @override
  String get planning_guideFamily_step4 => 'Füge die Schule, die Ärztin oder den Arzt, die Babysitterin oder den Babysitter und alle anderen, die du anrufst, zu „Wen anrufen“ hinzu.';

  @override
  String get planning_guideFamily_tip1 => 'Beginne jedes Halbjahr einen neuen Familienplan, damit jeder nur behält, was gerade ansteht.';

  @override
  String get planning_guideFamily_tip2 => 'Füge einer Aufgabe wie „Schulgebühren zahlen“ einen Kontakt hinzu, damit die Schule nur einen Tipp entfernt ist, wenn du sie brauchst.';

  @override
  String get planning_guideFamily_faq1Q => 'Kann mein Partner auch etwas hinzufügen?';

  @override
  String get planning_guideFamily_faq1A => 'Ja, Pläne sind geteilt, sodass dein Partner etwas hinzufügen, ändern oder abhaken kann.';

  @override
  String get planning_guideFamily_faq2Q => 'Wie rufe ich jemanden unter „Wen anrufen“ an?';

  @override
  String get planning_guideFamily_faq2A => 'Tippe neben dem Namen auf die Anruftaste, oder tippe auf den Namen, um eine Nachricht oder E-Mail zu schreiben oder die Person auf deinem Handy zu speichern.';

  @override
  String get planning_guideFamily_faq3Q => 'Kann ich mehr als einen Termin haben?';

  @override
  String get planning_guideFamily_faq3A => 'Ja, tippe auf „Einfügen“ und dann auf „Datum“, um ein weiteres Datum hinzuzufügen, und jedes erscheint im Tab „Kalender“.';

  @override
  String get planning_guideEveryday_title => 'Alltag';

  @override
  String get planning_guideEveryday_heading => 'So funktionieren deine Alltagspläne';

  @override
  String get planning_guideEveryday_blocksTitle => 'Die Blöcke in deinem Alltagsplan';

  @override
  String get planning_guideEveryday_note => 'Eine leere Seite für kleine Notizen und Dinge, die du dir merken willst.';

  @override
  String get planning_guideEveryday_about => '„Alltag“ beginnt als eine leere Seite, und du kannst sie für alles nutzen, was in keine andere Kategorie passt.';

  @override
  String get planning_guideEveryday_step1 => 'Tippe auf + und gib deinem Alltagsplan einen Titel.';

  @override
  String get planning_guideEveryday_step2 => 'Schreibe direkt auf die Seite.';

  @override
  String get planning_guideEveryday_step3 => 'Tippe auf „Start“, um Überschriften, Farben und Listen hinzuzufügen.';

  @override
  String get planning_guideEveryday_step4 => 'Tippe auf „Einfügen“, um einen Block wie eine Checkliste oder ein Datum hinzuzufügen, und er landet dort, wo dein Cursor ist.';

  @override
  String get planning_guideEveryday_tip1 => 'Beginne nur mit Worten und füge Blöcke hinzu, wenn du sie brauchst.';

  @override
  String get planning_guideEveryday_faq1Q => 'Kann ich später eine Checkliste hinzufügen?';

  @override
  String get planning_guideEveryday_faq1A => 'Ja, tippe auf „Einfügen“ und dann auf „Checkliste“, und sie landet dort, wo dein Cursor ist.';

  @override
  String get planning_guideEveryday_faq2Q => 'Kann mein Partner auch hineinschreiben?';

  @override
  String get planning_guideEveryday_faq2A => 'Ja, Pläne sind geteilt, sodass dein Partner etwas hinzufügen, ändern oder löschen kann.';

  @override
  String get planning_guideEveryday_faq3Q => 'Kann ich einen Plan weglegen, ohne ihn zu löschen?';

  @override
  String get planning_guideEveryday_faq3A => 'Ja, tippe im Menü des Plans auf „Sanft weglegen“, und er wandert zu „Erledigt & archiviert“. Dort kannst du ihn öffnen und auf „Wieder öffnen“ tippen, um ihn zurückzuholen.';

  @override
  String get planning_guideGoals_title => 'Ziele';

  @override
  String get planning_guideGoals_heading => 'So funktionieren deine Ziele';

  @override
  String get planning_guideGoals_blocksTitle => 'Die Blöcke in deinem Zielplan';

  @override
  String get planning_guideGoals_note => 'Wähle etwas, auf das du hinarbeitest, und verfolge es gemeinsam mit deinem Partner.';

  @override
  String get planning_guideGoals_about => '„Ziele“ hilft dir, gemeinsam mit deinem Partner auf etwas hinzuarbeiten, sei es Geld, eine Zahl, eine Liste von Schritten oder eine Gewohnheit.';

  @override
  String get planning_guideGoals_step1 => 'Wenn du einen Zielplan erstellst, wählst du eine Art: „Einen Betrag erreichen“, „Eine Zahl erreichen“, „Schritte abschließen“ oder „Eine Gewohnheit aufbauen“.';

  @override
  String get planning_guideGoals_step2 => 'Danach wählst du ein Zieldatum. Bei Geld- und Zahlenzielen wird auch ein Zielwert abgefragt, bei einer Gewohnheit, wie oft pro Woche.';

  @override
  String get planning_guideGoals_step3 => 'Tippe jedes Mal auf „Hinzufügen“, wenn du Geld oder eine Zahl zu deinem Ziel beiträgst.';

  @override
  String get planning_guideGoals_step4 => 'Hake die Einträge unter „Schritte“ ab, und ein Ziel „Schritte abschließen“ rückt mit jedem Haken vor.';

  @override
  String get planning_guideGoals_step5 => 'Schreibe unter „Warum uns das wichtig ist“, warum es dir wichtig ist.';

  @override
  String get planning_guideGoals_tip1 => 'Wenn du eine Gewohnheit aufbaust, tippe jedes Mal auf „Heute gemacht“, wenn du sie ausführst.';

  @override
  String get planning_guideGoals_tip2 => 'Schau dir „Fortschritt im Zeitverlauf“ an, um zu sehen, wie sich dein Ziel bewegt hat.';

  @override
  String get planning_guideGoals_tip3 => 'Fang klein an, denn auch ein kleiner Schritt pro Woche zählt.';

  @override
  String get planning_guideGoals_faq1Q => 'Welche Arten von Zielen gibt es?';

  @override
  String get planning_guideGoals_faq1A => 'Es gibt vier Arten: „Einen Betrag erreichen“, „Eine Zahl erreichen“, „Schritte abschließen“ und „Eine Gewohnheit aufbauen“.';

  @override
  String get planning_guideGoals_faq2Q => 'Kann ich die Art später ändern?';

  @override
  String get planning_guideGoals_faq2A => 'Ja, tippe im Menü des Ziels auf „Art ändern“. Sobald du aber etwas hinzugefügt hast, kann ein Geldziel nicht mehr zu einer Zahl oder einer Gewohnheit wechseln.';

  @override
  String get planning_guideGoals_faq3Q => 'Wird angezeigt, wer was hinzugefügt hat?';

  @override
  String get planning_guideGoals_faq3A => 'Ja, jeder Eintrag zeigt, wer ihn wann hinzugefügt hat, und nichts wird pro Person aufsummiert.';

  @override
  String get planning_guideGoals_faq4Q => 'Was passiert, wenn das Ziel erreicht ist?';

  @override
  String get planning_guideGoals_faq4A => 'Du und dein Partner seht jeweils einmal eine kleine Feier, und danach erscheint oben in eurem Zielplan eine Karte „Ziel erreicht“.';

  @override
  String get planning_guideGoals_faq5Q => 'Kann ich einen wöchentlichen Check-in hinzufügen?';

  @override
  String get planning_guideGoals_faq5A => 'Ja, schalte im Menü des Ziels „Wöchentlicher Check-in“ ein, und dann könnt du und dein Partner jeweils eine Zeile und ein Gefühl hinzufügen. Er bleibt aber aus, bis du ihn einschaltest.';

  @override
  String get planning_guideGoals_faq6Q => 'Kann ich einen Betrag zurücknehmen, den ich hinzugefügt habe?';

  @override
  String get planning_guideGoals_faq6A => 'Ja, wische ihn nach rechts, und tippe auf „Rückgängig“, wenn du es dir anders überlegst.';

  @override
  String get planning_guideGroceries_title => 'Einkäufe';

  @override
  String get planning_guideGroceries_heading => 'So funktioniert deine Einkaufsliste';

  @override
  String get planning_guideGroceries_blocksTitle => 'Die Blöcke in deiner Einkaufsliste';

  @override
  String get planning_guideGroceries_note => 'Eine Einkaufsliste, die du mit deinem Partner teilst.';

  @override
  String get planning_guideGroceries_about => '„Einkäufe“ ist eine Einkaufsliste, die du und dein Partner teilt.';

  @override
  String get planning_guideGroceries_step1 => 'Wenn du eine Einkaufsliste erstellst, wirst du nach deinem Budget für den Einkauf gefragt.';

  @override
  String get planning_guideGroceries_step2 => 'Füge hinzu, was du brauchst, und jeder Eintrag landet in seiner Abteilung, etwa „Obst & Gemüse“ oder „Milchprodukte“.';

  @override
  String get planning_guideGroceries_step3 => 'Tippe auf einen Eintrag, um Menge und Preis hinzuzufügen, und die Liste zeigt dann eine „Geschätzte Summe“.';

  @override
  String get planning_guideGroceries_step4 => 'Wenn du im Laden bist, tippe auf „Ich bin im Laden“, und dein Partner bekommt eine Nachricht mit der Frage, was hinzugefügt werden soll.';

  @override
  String get planning_guideGroceries_step5 => 'Wenn du fertig bist, tippe auf „Einkauf fertig“ und gib ein, wie viel es war.';

  @override
  String get planning_guideGroceries_tip1 => 'Wenn ein Eintrag in der falschen Abteilung ist, tippe darauf und wähle die Abteilung, und die Liste merkt es sich fürs nächste Mal.';

  @override
  String get planning_guideGroceries_tip2 => 'Wenn du oft dasselbe kaufst, öffne „Schon mal gekauft“ und tippe auf „Wieder hinzufügen“.';

  @override
  String get planning_guideGroceries_faq1Q => 'Was bekommt mein Partner, wenn ich im Laden bin?';

  @override
  String get planning_guideGroceries_faq1A => 'Dein Partner bekommt eine Nachricht mit der Frage, ob etwas hinzugefügt werden soll, und was hinzugefügt wird, erscheint in deiner Einkaufsansicht, markiert mit „Neu“.';

  @override
  String get planning_guideGroceries_faq2Q => 'Kann ich etwas abwählen, das ich versehentlich abgehakt habe?';

  @override
  String get planning_guideGroceries_faq2A => 'Ja, tippe in der Einkaufsansicht noch einmal auf den Eintrag.';

  @override
  String get planning_guideGroceries_faq3Q => 'Woher kommen die Abteilungen?';

  @override
  String get planning_guideGroceries_faq3A => 'Die App wählt eine anhand des Namens des Eintrags, etwa „Obst & Gemüse“ oder „Milchprodukte“, und alles, was sie nicht kennt, kommt unter „Sonstiges“.';

  @override
  String get planning_guideGroceries_faq4Q => 'Kann ich eintragen, was ich ausgegeben habe?';

  @override
  String get planning_guideGroceries_faq4A => 'Ja, schalte bei „Einkauf fertig“ „Als gemeinsame Ausgabe eintragen“ ein. Sie landet bei „Zuhause & Rechnungen“, wenn ihr diesen Plan habt, und sonst bei den Ausgaben in deiner Einkaufsliste.';

  @override
  String get planning_guideGroceries_faq5Q => 'Kann ich einen Eintrag pro Kilo bepreisen?';

  @override
  String get planning_guideGroceries_faq5A => 'Ja, wähle eine Einheit wie kg oder Packung, und der Preis gilt dann pro Einheit.';

  @override
  String get planning_guideHomeBills_title => 'Zuhause & Rechnungen';

  @override
  String get planning_guideHomeBills_heading => 'So funktioniert die Planung von Zuhause und Rechnungen';

  @override
  String get planning_guideHomeBills_blocksTitle => 'Die Blöcke in deinem Plan für Zuhause und Rechnungen';

  @override
  String get planning_guideHomeBills_note => 'Behalte die Rechnungen im Blick, die ihr jeden Monat teilt.';

  @override
  String get planning_guideHomeBills_about => '„Zuhause & Rechnungen“ hält die Rechnungen für euer Zuhause an einem Ort, damit du siehst, was fällig ist, was bezahlt ist und was übrig bleibt.';

  @override
  String get planning_guideHomeBills_step1 => 'Wenn du einen Plan für Zuhause und Rechnungen erstellst, wirst du nach deinem Monatsbudget gefragt.';

  @override
  String get planning_guideHomeBills_step2 => '„Rechnungen“ beginnt mit Miete, Strom, Wasser, Internet und TV, und du tippst auf eine Rechnung, um ihren Betrag hinzuzufügen.';

  @override
  String get planning_guideHomeBills_step3 => 'Gib jeder Rechnung ein Fälligkeitsdatum, und sie erscheint dann im Tab „Kalender“.';

  @override
  String get planning_guideHomeBills_step4 => 'Wenn du eine Rechnung bezahlst, wische sie nach links, um sie als bezahlt zu markieren.';

  @override
  String get planning_guideHomeBills_step5 => 'Tippe auf „Ausgabe hinzufügen“ für jede andere Rechnung.';

  @override
  String get planning_guideHomeBills_tip1 => 'Gib jeder Rechnung ein Fälligkeitsdatum, und du bekommst am Tag vor der Fälligkeit eine Erinnerung.';

  @override
  String get planning_guideHomeBills_tip2 => 'Tippe im Menü des Plans auf „Kosten teilen“, um Kosten aufzuteilen, und du kannst jede Zeile zu gleichen Teilen oder nach Betrag aufteilen.';

  @override
  String get planning_guideHomeBills_tip3 => 'Du kannst eine Zeile auch nach Prozentsatz aufteilen.';

  @override
  String get planning_guideHomeBills_faq1Q => 'Wiederholt sich eine Rechnung?';

  @override
  String get planning_guideHomeBills_faq1A => 'Ja, eine Rechnung mit Fälligkeitsdatum wiederholt sich hier jeden Monat, und sobald du sie bezahlst, rückt sie zum nächsten Fälligkeitsdatum.';

  @override
  String get planning_guideHomeBills_faq2Q => 'Kann sich eine Rechnung alle 3 Monate oder jedes Jahr wiederholen?';

  @override
  String get planning_guideHomeBills_faq2A => 'Ja, öffne die Rechnung und wähle unter „Wiederholt sich“ eine Option.';

  @override
  String get planning_guideHomeBills_faq3Q => 'Ich habe eine Rechnung versehentlich als bezahlt markiert, kann ich das rückgängig machen?';

  @override
  String get planning_guideHomeBills_faq3A => 'Ja, wische sie bald danach noch einmal nach links, um sie als unbezahlt zu markieren.';

  @override
  String get planning_guideHomeBills_faq4Q => 'Bekomme ich eine Erinnerung?';

  @override
  String get planning_guideHomeBills_faq4A => 'Ja, sie kommt am Morgen des Tages vor der Fälligkeit einer Rechnung.';

  @override
  String get planning_guideHomeBills_faq5Q => 'Was ist eine Aufladung?';

  @override
  String get planning_guideHomeBills_faq5A => 'Eine Aufladung ist für Dinge, die du im Voraus bezahlst, etwa Strom oder Daten, und hat deshalb kein Fälligkeitsdatum. Du wischst sie nach links, um aufzuladen, und gibst dann an, wie viel und wer bezahlt hat.';

  @override
  String get planning_guideHomeBills_faq6Q => 'Wo kann ich die Nummer unseres Vermieters oder eines Klempners speichern?';

  @override
  String get planning_guideHomeBills_faq6A => 'Füge sie unter „Wichtige Nummern“ in eurem Plan für Zuhause und Rechnungen hinzu, und du oder dein Partner könnt sie dann mit einem Tippen anrufen oder ihnen schreiben.';

  @override
  String get planning_guideNotes_title => 'Notizen';

  @override
  String get planning_guideNotes_heading => 'So funktionieren deine Notizen';

  @override
  String get planning_guideNotes_blocksTitle => 'Die Blöcke in deiner Notiz';

  @override
  String get planning_guideNotes_note => 'Eine leere Seite zum Schreiben, mit Platz für mehr, wenn du es brauchst.';

  @override
  String get planning_guideNotes_about => '„Notizen“ ist eine leere Seite, die ihr teilt. Du schreibst, was du willst, und fügst Blöcke hinzu, wenn du sie brauchst.';

  @override
  String get planning_guideNotes_step1 => 'Tippe auf +, um eine neue Notiz zu beginnen.';

  @override
  String get planning_guideNotes_step2 => 'Schreibe direkt auf die Seite.';

  @override
  String get planning_guideNotes_step3 => 'Tippe auf „Start“, um Überschriften, Farben und Listen hinzuzufügen.';

  @override
  String get planning_guideNotes_step4 => 'Tippe auf „Einfügen“, um eine Checkliste, eine Tabelle, ein Datum oder mehr hinzuzufügen, und es landet dort, wo dein Cursor ist.';

  @override
  String get planning_guideNotes_tip1 => 'Füge Blöcke nur hinzu, wenn du sie brauchst, denn eine leere Seite ist völlig in Ordnung.';

  @override
  String get planning_guideNotes_tip2 => 'Dein Partner kann auch zu deinen Notizen etwas hinzufügen.';

  @override
  String get planning_guideNotes_faq1Q => 'Kann mein Partner meine Notiz ändern?';

  @override
  String get planning_guideNotes_faq1A => 'Ja, Notizen sind geteilt, sodass dein Partner etwas hinzufügen, ändern oder löschen kann.';

  @override
  String get planning_guideNotes_faq2Q => 'Kann ich eine Checkliste oder ein Foto hinzufügen?';

  @override
  String get planning_guideNotes_faq2A => 'Ja, tippe auf „Einfügen“ und dann auf „Checkliste“ oder „Fotos“.';

  @override
  String get planning_guideNotes_faq3Q => 'Wie viele Fotos passen in einen Block „Fotos“?';

  @override
  String get planning_guideNotes_faq3A => 'Bis zu 10.';

  @override
  String get planning_guideNotes_faq4Q => 'Ich habe eine Notiz versehentlich gelöscht, kann ich sie zurückholen?';

  @override
  String get planning_guideNotes_faq4A => 'Ja, tippe direkt nach dem Wegwischen auf „Rückgängig“.';

  @override
  String get planning_guideTodos_title => 'Aufgaben';

  @override
  String get planning_guideTodos_heading => 'So funktionieren deine Aufgaben';

  @override
  String get planning_guideTodos_blocksTitle => 'Die Blöcke in deiner Aufgabenliste';

  @override
  String get planning_guideTodos_note => 'Eine kurze Liste von Dingen, die diese Woche zu tun sind.';

  @override
  String get planning_guideTodos_about => '„Aufgaben“ ist eine kurze Liste von Dingen, die zu tun sind, und ihre Einträge erscheinen auch in der Liste „Aufgaben“ auf der Seite „Planung“.';

  @override
  String get planning_guideTodos_step1 => 'Wenn du eine Aufgabenliste erstellst, beginnt sie mit 3 bis 5 Aufgaben, die aus deinen Antworten unter „Über uns“ ausgewählt werden.';

  @override
  String get planning_guideTodos_step2 => 'Tippe auf einen Eintrag, um ihm ein Fälligkeitsdatum zu geben oder festzulegen, wer dafür zuständig ist.';

  @override
  String get planning_guideTodos_step3 => 'Du kannst ihm auch eine Erinnerung oder eine Wiederholung geben.';

  @override
  String get planning_guideTodos_step4 => 'Hake einen Eintrag ab, wenn er erledigt ist, und wische ihn nach rechts, um ihn zu entfernen.';

  @override
  String get planning_guideTodos_step5 => 'Tippe auf der Seite „Planung“ bei „Aufgaben“ auf „Alle ansehen“, um jede Aufgabe zu sehen.';

  @override
  String get planning_guideTodos_tip1 => 'Lege fest, wer für einen Eintrag zuständig ist, und nur diese Person bekommt seine Erinnerung.';

  @override
  String get planning_guideTodos_tip2 => 'Entferne die Start-Aufgaben, die nicht zu dir passen, indem du sie nach rechts wischst.';

  @override
  String get planning_guideTodos_faq1Q => 'Wo sehe ich alle meine Aufgaben?';

  @override
  String get planning_guideTodos_faq1A => 'Tippe auf der Seite „Planung“ bei „Aufgaben“ auf „Alle ansehen“. Dort stehen offene Einträge mit Fälligkeitsdatum oder zuständiger Person, und Rechnungen mit Fälligkeitsdatum erscheinen dort ebenfalls.';

  @override
  String get planning_guideTodos_faq2Q => 'Braucht ein Eintrag in meiner Aufgabenliste ein Datum, damit er dort erscheint?';

  @override
  String get planning_guideTodos_faq2A => 'Nein, jeder offene Eintrag in einer Aufgabenliste erscheint in der Liste.';

  @override
  String get planning_guideTodos_faq3Q => 'Wann kommen die Erinnerungen?';

  @override
  String get planning_guideTodos_faq3A => 'Sie kommen am Morgen des Tages, an dem eine Aufgabe fällig ist, und die zuständige Person bekommt eine. Ist niemand zuständig, bekommt ihr beide jeweils eine.';

  @override
  String get planning_guideTodos_faq4Q => 'Werde ich noch einmal erinnert, wenn es überfällig ist?';

  @override
  String get planning_guideTodos_faq4A => 'Einmal, denn eine überfällige Aufgabe bekommt innerhalb einer Woche noch eine weitere Erinnerung, danach wird nicht mehr erinnert.';

  @override
  String get planning_guideTodos_faq5Q => 'Was ist, wenn niemand einen Eintrag übernommen hat?';

  @override
  String get planning_guideTodos_faq5A => 'Ist er innerhalb einer Woche fällig, erscheint er im Tab „Kalender“ unter „Braucht dich“.';

  @override
  String get planning_guideTodos_faq6Q => 'Kann ich Erinnerungen ausschalten?';

  @override
  String get planning_guideTodos_faq6A => 'Ja, gehe zu „Einstellungen“, dann zu „Benachrichtigungen“, und schalte „Erinnerungen an Aufgaben“ aus.';

  @override
  String get planning_guideTrips_title => 'Reisen';

  @override
  String get planning_guideTrips_heading => 'So funktioniert die Planung einer Reise';

  @override
  String get planning_guideTrips_blocksTitle => 'Die Blöcke in deinem Reiseplan';

  @override
  String get planning_guideTrips_note => 'Plane eine Reise mit Daten, Orten, Kosten und dem, was eingepackt werden muss.';

  @override
  String get planning_guideTrips_about => '„Reisen“ hält alles für eine Reise in einem Plan zusammen, darunter die Daten, die Orte, die Kosten und die Packliste.';

  @override
  String get planning_guideTrips_step1 => 'Wenn du einen Reiseplan erstellst, wirst du gefragt, ob du deine Daten kennst, und du kannst auch sagen, wohin es geht.';

  @override
  String get planning_guideTrips_step2 => 'Füge nach dem Erstellen deines Reiseplans Fotos zum „Titelbild“ hinzu, damit sie oben erscheinen.';

  @override
  String get planning_guideTrips_step3 => 'Wenn du noch keine Daten hast, tippe unter „Daten wählen“ auf „Daten vorschlagen“, und tippe dann bei denen, die für dich passen, auf „Passt mir“.';

  @override
  String get planning_guideTrips_step4 => 'Trage unter „Ausgaben“ ein, was die Reise kostet. Dort stehen schon „Flüge“ und „Unterkunft“.';

  @override
  String get planning_guideTrips_step5 => 'Plane jeden Tag im „Reiseplan“ und hake die „Packliste“ ab, bevor du losfährst.';

  @override
  String get planning_guideTrips_tip1 => 'Sobald deine Reise ihre Daten hat, zeigt der „Reiseplan“ jeden Tag der Reise.';

  @override
  String get planning_guideTrips_tip2 => 'Tippe auf „Zu diesem Tag hinzufügen“, um diesem Tag etwas zu planen.';

  @override
  String get planning_guideTrips_tip3 => 'Füge dein Hotel, deine Fahrerin oder deinen Fahrer oder deinen Guide zu „Reisekontakte“ hinzu, damit du oder dein Partner sie mit einem Tippen aus eurem Reiseplan anrufen oder ihnen schreiben könnt.';

  @override
  String get planning_guideTrips_faq1Q => 'Was ist, wenn ich die Daten noch nicht kenne?';

  @override
  String get planning_guideTrips_faq1A => 'Tippe auf „Noch nicht“, und dein Reiseplan behält „Daten wählen“, damit du die Daten später auswählen kannst.';

  @override
  String get planning_guideTrips_faq2Q => 'Warum gibt es kein „Daten wählen“?';

  @override
  String get planning_guideTrips_faq2A => 'Du hast deine Daten beim Erstellen deines Reiseplans angegeben, deshalb stehen sie unter „Daten“, und es gibt nichts zu wählen.';

  @override
  String get planning_guideTrips_faq3Q => 'Kann mein Partner auch Daten wählen?';

  @override
  String get planning_guideTrips_faq3A => 'Ja, ihr tippt jeweils bei den Daten, die für euch passen, auf „Passt mir“. Wenn ihr beide dasselbe wählt, tippe auf „Festlegen“, und es wird zum Datum deines Reiseplans.';

  @override
  String get planning_guideTrips_faq4Q => 'Gruppiert der Reiseplan Dinge nach Tagen?';

  @override
  String get planning_guideTrips_faq4A => 'Ja, Zeilen stehen unter ihrem Tag, und Zeilen ohne Tag stehen am Ende. Sobald deine Reise ihre Daten hat, erscheinen auch leere Tage, bei Reisen bis zu 31 Tagen.';

  @override
  String get planning_guideTrips_faq5Q => 'Erscheint meine Reise im Kalender und auf der Karte?';

  @override
  String get planning_guideTrips_faq5A => 'Ja, die Daten der Reise erscheinen im Tab „Kalender“, und eine Reise mit einem „Reiseziel“ erscheint als Pin im Tab „Karte“.';

  @override
  String get planning_guideTrips_faq6Q => 'Behalten meine Fotos ihren Standort?';

  @override
  String get planning_guideTrips_faq6A => 'Nein, Standortangaben werden entfernt, bevor Fotos gespeichert werden.';

  @override
  String get planning_guideWishlist_title => 'Wunschliste';

  @override
  String get planning_guideWishlist_heading => 'So funktioniert deine Wunschliste';

  @override
  String get planning_guideWishlist_blocksTitle => 'Die Blöcke in deiner Wunschliste';

  @override
  String get planning_guideWishlist_note => 'Teile, was du dir wünschst, damit Geschenke leicht zu wählen sind.';

  @override
  String get planning_guideWishlist_about => '„Wunschliste“ ist ein Ort für Dinge, die du gern hättest, und für Geschenkideen für deinen Partner.';

  @override
  String get planning_guideWishlist_step1 => 'Wenn du eine Wunschliste erstellst, wirst du nach deinem Geschenkbudget gefragt.';

  @override
  String get planning_guideWishlist_step2 => 'Tippe auf „Wunsch hinzufügen“, gib ihm einen Namen und füge auf Wunsch einen Link, einen Preis oder Notizen hinzu.';

  @override
  String get planning_guideWishlist_step3 => 'Wenn du einen Wunsch deines Partners erfüllen willst, tippe auf „Das besorge ich“, und dein Partner sieht es nicht.';

  @override
  String get planning_guideWishlist_step4 => 'Halte Geschenkideen für deinen Partner mit „Idee hinzufügen“ fest, die nur du sehen kannst.';

  @override
  String get planning_guideWishlist_step5 => 'Wenn du einen deiner eigenen Wünsche gekauft hast, tippe auf „Hab ich mir geholt“.';

  @override
  String get planning_guideWishlist_tip1 => 'Füge einem Wunsch einen Link hinzu, und er kann ein Bild des Artikels zeigen.';

  @override
  String get planning_guideWishlist_tip2 => 'Schalte „Am meisten gewünscht“ für die Wünsche ein, die du am meisten willst, und sie zeigen einen Stern.';

  @override
  String get planning_guideWishlist_faq1Q => 'Weiß mein Partner, dass ich ein Geschenk besorge?';

  @override
  String get planning_guideWishlist_faq1A => 'Nein, dein Partner sieht nicht, dass jemand es besorgt.';

  @override
  String get planning_guideWishlist_faq2Q => 'Wie erfährt mein Partner, dass ich es geschenkt habe?';

  @override
  String get planning_guideWishlist_faq2A => 'Öffne das Menü des Wunsches und tippe auf „Als geschenkt markieren“, und dein Partner sieht es dann als „Erhalten“.';

  @override
  String get planning_guideWishlist_faq3Q => 'Was ist, wenn mein Partner einen Wunsch entfernt, den ich besorgen wollte?';

  @override
  String get planning_guideWishlist_faq3A => 'Er wandert zu deinen „Ideen“, und du siehst dazu auch einen kurzen Hinweis.';

  @override
  String get planning_guideWishlist_faq4Q => 'Kann mein Partner meine „Ideen“ sehen?';

  @override
  String get planning_guideWishlist_faq4A => 'Nein, nur du kannst sie sehen.';

  @override
  String get planning_guideWishlist_faq5Q => 'Ich habe meinen eigenen Wunsch gekauft, was mache ich?';

  @override
  String get planning_guideWishlist_faq5A => 'Tippe auf „Hab ich mir geholt“, und er wandert nach unten, markiert mit „Besorgt“, damit dein Partner sieht, dass du ihn hast und ihn niemand doppelt kauft. Wenn du es dir anders überlegst, tippe im Menü des Wunsches auf „Noch nicht“.';

  @override
  String get planning_guideWishlist_faq6Q => 'Was ist „Unsere – zu sortieren“?';

  @override
  String get planning_guideWishlist_faq6A => 'Dort stehen Wünsche, die noch niemandem gehören, und du kannst jeden zu „Meine Wünsche“ oder zu den Wünschen deines Partners verschieben.';

  @override
  String planning_progressStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schritte',
      one: '$count Schritt',
    );
    return '$_temp0';
  }

  @override
  String get planning_progressPaceFirstStepLead => 'Hake einen ersten Schritt ab';

  @override
  String get planning_progressPaceFirstAmountLead => 'Füge einen ersten Betrag hinzu';

  @override
  String get planning_progressPaceFirstRest => 'um dein Tempo zu sehen';

  @override
  String get planning_progressPaceOverdueLead => 'Das Datum ist vorbei';

  @override
  String get planning_progressPaceOverdueRest => 'wähle ein neues, wenn du so weit bist';

  @override
  String get planning_progressPaceTodayLead => 'Das Datum ist heute';

  @override
  String planning_progressPaceTodayRest(String amount) {
    return 'noch $amount';
  }

  @override
  String get planning_progressPaceOnTrackLead => 'Im Plan';

  @override
  String planning_progressPaceOnTrackRest(String date) {
    return 'für den $date';
  }

  @override
  String get planning_progressPaceAheadLead => 'Vor dem Plan';

  @override
  String planning_progressPaceAheadRest(String date) {
    return 'bei diesem Tempo bis $date geschafft';
  }

  @override
  String get planning_progressPaceBehindLead => 'Etwas im Rückstand';

  @override
  String planning_progressPaceBehindDayRest(String amount) {
    return 'mit etwa $amount pro Tag kämst du ans Ziel';
  }

  @override
  String planning_progressPaceBehindWeekRest(String amount) {
    return 'mit etwa $amount pro Woche kämst du ans Ziel';
  }

  @override
  String get planning_progressKindMoneyTitle => 'Einen Betrag erreichen';

  @override
  String get planning_progressKindMoneySubtitle => 'Geld auf ein Ziel hin hinzufügen';

  @override
  String get planning_progressKindCountTitle => 'Eine Zahl erreichen';

  @override
  String get planning_progressKindCountSubtitle => 'Workouts, Bücher, alles, was du zählst';

  @override
  String get planning_progressKindChecklistTitle => 'Schritte abschließen';

  @override
  String get planning_progressKindChecklistSubtitle => 'Füllt sich, wenn die Checkliste dieses Plans abgehakt wird';

  @override
  String get planning_progressKindHabitTitle => 'Eine Gewohnheit aufbauen';

  @override
  String get planning_progressKindHabitSubtitle => 'Ein paar Mal pro Woche, jeden Montag neu';

  @override
  String get planning_progressKindPickerTitle => 'Was für ein Ziel?';

  @override
  String get planning_progressTimesAWeek => 'Mal pro Woche';

  @override
  String get planning_progressPartnerChangedProgress => 'Dein Partner hat den Fortschritt gerade geändert. Die Version deines Partners wird angezeigt.';

  @override
  String get planning_progressPartnerChangedTarget => 'Dein Partner hat das Ziel gerade geändert. Die Version deines Partners wird angezeigt.';

  @override
  String get planning_progressKindCantHold => 'Diese Art kann nicht aufnehmen, was schon hinzugefügt wurde.';

  @override
  String get planning_progressWhoYou => 'Du';

  @override
  String get planning_progressWhoSomeone => 'Jemand';

  @override
  String get planning_progressToday => 'Heute';

  @override
  String get planning_progressYesterday => 'Gestern';

  @override
  String get planning_progressAddTitle => 'Zum Ziel hinzufügen';

  @override
  String get planning_progressAmount => 'Betrag';

  @override
  String get planning_progressAdd => 'Hinzufügen';

  @override
  String get planning_progressDeductTitle => 'Vom Ziel abziehen';

  @override
  String get planning_progressDeduct => 'Abziehen';

  @override
  String get planning_progressDeductNoteHint => 'Wofür es war';

  @override
  String get planning_progressNoteHintDefault => 'Geburtstagsgeld';

  @override
  String get planning_progressNoteLabel => 'Notiz (optional)';

  @override
  String planning_progressInGoal(String amount) {
    return '$amount in diesem Ziel';
  }

  @override
  String get planning_progressChangeTargetTitle => 'Das Ziel ändern';

  @override
  String get planning_progressSetTargetTitle => 'Das Ziel festlegen';

  @override
  String get planning_progressTargetLabel => 'Ziel';

  @override
  String get planning_progressTrackTitle => 'Verfolgen';

  @override
  String get planning_progressChecklistDefault => 'Checkliste';

  @override
  String get planning_progressNoStepsYet => 'Noch keine Schritte';

  @override
  String get planning_progressRemoved => 'Entfernt';

  @override
  String get planning_progressCountedAlready => 'Für diesen Tag schon gezählt';

  @override
  String planning_progressCountedAlreadyBy(String name) {
    return '$name hat diesen Tag schon gezählt';
  }

  @override
  String get planning_progressWhichDay => 'Welcher Tag?';

  @override
  String get planning_progressAlreadyCounted => 'Schon gezählt';

  @override
  String planning_progressThisWeek(int count) {
    return '$count in dieser Woche';
  }

  @override
  String planning_progressThisWeekOf(int count, int per) {
    return '$count von $per in dieser Woche';
  }

  @override
  String get planning_progressThisWeekSuffix => 'in dieser Woche';

  @override
  String planning_progressThisWeekOfSuffix(int per) {
    return 'von $per in dieser Woche';
  }

  @override
  String get planning_progressWeekDone => 'Diese Woche ist geschafft';

  @override
  String get planning_progressCountedToday => 'Heute gezählt';

  @override
  String get planning_progressDidItToday => 'Heute gemacht';

  @override
  String get planning_progressAnotherDay => 'Anderer Tag';

  @override
  String get planning_progressLatest60 => 'Die letzten 60 werden angezeigt';

  @override
  String get planning_progressRowCounted => 'Gezählt';

  @override
  String get planning_progressRowDeducted => 'Abgezogen';

  @override
  String get planning_progressRowAdded => 'Hinzugefügt';

  @override
  String planning_progressSemCounted(String who, String when) {
    return 'Gezählt, hinzugefügt von $who, $when';
  }

  @override
  String planning_progressSemDeducted(String amount, String who, String when) {
    return '$amount abgezogen von $who, $when';
  }

  @override
  String planning_progressSemAdded(String amount, String who, String when) {
    return '$amount, hinzugefügt von $who, $when';
  }

  @override
  String get planning_progressAddStepsPrompt => 'Füge Schritte zu einer Checkliste in diesem Plan hinzu';

  @override
  String planning_progressStepsDone(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String planning_progressSoFar(String amount) {
    return '$amount bisher';
  }

  @override
  String get planning_progressSoFarSuffix => 'bisher';

  @override
  String planning_progressAmountOf(String current, String target) {
    return '$current von $target';
  }

  @override
  String planning_progressSemSummary(String summary, int percent) {
    return '$summary, $percent Prozent';
  }

  @override
  String get planning_progressDefaultTitle => 'Fortschritt';

  @override
  String get planning_progressReached => 'Erreicht 🎉';

  @override
  String planning_progressFollowsTitle(String name) {
    return 'Folgt deiner Checkliste „$name“';
  }

  @override
  String planning_progressFollowsBody(String name) {
    return 'Jeder Eintrag, den du in „$name“ abhakst, zählt als ein Schritt auf dieses Ziel hin.';
  }

  @override
  String planning_progressFollowsBodyChoose(String name) {
    return 'Jeder Eintrag, den du in „$name“ abhakst, zählt als ein Schritt auf dieses Ziel hin. Tippe, um einer anderen Checkliste zu folgen.';
  }

  @override
  String planning_progressFollowsSem(String title, String body) {
    return '$title. $body';
  }

  @override
  String get planning_progressSetTarget => 'Ziel festlegen';

  @override
  String get planning_progressChangeTarget => 'Ziel ändern';

  @override
  String planning_progressDaySemCounted(String weekday) {
    return '$weekday, gezählt';
  }

  @override
  String planning_progressDaySemNotYet(String weekday) {
    return '$weekday, noch nicht';
  }

  @override
  String get planning_progressOverTime => 'Fortschritt im Zeitverlauf';

  @override
  String get planning_progressCheckinTitle => 'Wie läuft es?';

  @override
  String get planning_progressCheckinBody => 'Füge eine Zeile für diese Woche hinzu';

  @override
  String get planning_progressCheckinNotThisWeek => 'Nicht diese Woche';

  @override
  String get planning_progressStoryTitle => 'Wie es bisher lief';

  @override
  String planning_progressWeekOf(String date) {
    return 'Woche vom $date';
  }

  @override
  String get planning_progressShowAll => 'Alle anzeigen';

  @override
  String get planning_guideSectionAbout => 'Wofür es da ist';

  @override
  String get planning_guideSectionSteps => 'So wird es genutzt';

  @override
  String get planning_guideSectionTips => 'Tipps';

  @override
  String planning_contactShareSent(String name, String chatName) {
    return '$name wurde an $chatName gesendet.';
  }

  @override
  String get planning_contactShareContactFailed => 'Euer Chat ist gerade nicht verfügbar, deshalb wurde der Kontakt nicht gesendet.';

  @override
  String get planning_contactSharePlanFailed => 'Euer Chat ist gerade nicht verfügbar, deshalb wurde der Plan nicht gesendet.';

  @override
  String get planning_contactShareSendInChat => 'Im Chat senden';

  @override
  String get planning_uiItemChanged => 'Dein Partner hat diesen Eintrag gerade geändert. Die Version deines Partners wird angezeigt.';

  @override
  String get planning_uiSummaryStart => 'Gemeinsam mit dem Planen beginnen';

  @override
  String planning_uiSummaryOverdue(String title) {
    return '$title war fällig';
  }

  @override
  String planning_uiSummaryOverdueOn(String title, String date) {
    return '$title war am $date fällig';
  }

  @override
  String get planning_uiPickDate => 'Datum wählen';

  @override
  String get planning_uiCouldNotLoad => 'Das konnte nicht geladen werden';

  @override
  String get planning_uiClosed => 'Die Planung ist geschlossen';

  @override
  String get planning_uiNewFromPartner => 'Neu von deinem Partner';

  @override
  String get planning_uiUrlHint => 'Gib eine Webadresse ein, zum Beispiel airbnb.com/rooms/1';

  @override
  String get planning_uiMemberPartner => 'Partner';

  @override
  String get planning_uiMemberSomeone => 'Jemand';

  @override
  String get planning_uiUnavailable => 'Die Planung ist nicht verfügbar.';

  @override
  String planning_tableRowTitle(int n) {
    return 'Zeile $n';
  }

  @override
  String get planning_tablePartnerChangedRow => 'Dein Partner hat diese Zeile gerade geändert. Die Version deines Partners wird angezeigt.';

  @override
  String get planning_tableRowRemoved => 'Zeile entfernt';

  @override
  String get planning_tableUndo => 'Rückgängig';

  @override
  String get planning_tableAddContactTitle => 'Kontakt hinzufügen';

  @override
  String get planning_tableAddContactSave => 'Hinzufügen';

  @override
  String get planning_tableEditContact => 'Kontakt bearbeiten';

  @override
  String get planning_tableRemoveContactFromRow => 'Aus dieser Zeile entfernen';

  @override
  String planning_tableContactRemovedSnack(String name) {
    return '$name aus dieser Zeile entfernt';
  }

  @override
  String planning_tableAddContactTooltip(String column) {
    return 'Kontakt zu $column hinzufügen';
  }

  @override
  String get planning_tableYes => 'Ja';

  @override
  String get planning_tableNo => 'Nein';

  @override
  String get planning_tableAddToDay => 'Zu diesem Tag hinzufügen';

  @override
  String get planning_tableTotal => 'Gesamt';

  @override
  String planning_tableFilterChipSemantics(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen',
      one: '1 Zeile',
    );
    return '$label, $_temp0, Filter';
  }

  @override
  String get planning_tableDefaultTitle => 'Tabelle';

  @override
  String get planning_tableEditColumnsTooltip => 'Spalten bearbeiten';

  @override
  String get planning_tableSearchRows => 'Zeilen durchsuchen';

  @override
  String get planning_tableNoRowsMatch => 'Keine passenden Zeilen';

  @override
  String planning_tableShowMore(int shown, int total) {
    return '$shown weitere von $total anzeigen';
  }

  @override
  String get planning_tableTotalsForAllRows => 'Die Summen gelten für alle Zeilen';

  @override
  String planning_tableTotalOfAll(String amount) {
    return 'Summe aller: $amount';
  }

  @override
  String get planning_tableAddRow => 'Zeile hinzufügen';

  @override
  String get planning_tableEnterNumber => 'Gib eine Zahl ein';

  @override
  String get planning_tableEnterAmount => 'Gib einen Betrag ein, zum Beispiel 500';

  @override
  String get planning_tableNoAnswer => 'Keine Antwort';

  @override
  String get planning_tableNoDate => 'Kein Datum';

  @override
  String planning_tableClearField(String column) {
    return '$column leeren';
  }

  @override
  String get planning_tableMe => 'Ich';

  @override
  String get planning_tablePartner => 'Partner';

  @override
  String planning_tableRemovedOption(String option) {
    return '$option (entfernt)';
  }

  @override
  String planning_tableColumnN(int n) {
    return 'Spalte $n';
  }

  @override
  String get planning_tableGroupByDay => 'Nach Tag gruppieren';

  @override
  String planning_tableOptionN(int n) {
    return 'Option $n';
  }

  @override
  String get planning_tableOptionInUse => 'In Verwendung';

  @override
  String get planning_tableRemoveOption => 'Option entfernen';

  @override
  String get planning_tableAddOption => 'Option hinzufügen';

  @override
  String get planning_tableTypeText => 'Text';

  @override
  String get planning_tableTypeNumber => 'Zahl';

  @override
  String get planning_tableTypeMoney => 'Geld';

  @override
  String get planning_tableTypeDate => 'Datum';

  @override
  String get planning_tableTypeYesNo => 'Ja / Nein';

  @override
  String get planning_tableTypePerson => 'Person';

  @override
  String get planning_tableTypeChoice => 'Auswahl';

  @override
  String get planning_tableTypeContact => 'Kontakt';

  @override
  String get planning_tableOptionsNameEvery => 'Gib jeder verwendeten Option einen Namen';

  @override
  String get planning_tableOptionsAddOne => 'Füge mindestens eine Option hinzu';

  @override
  String get planning_tableOptionsDiffer => 'Die Optionen müssen sich unterscheiden';

  @override
  String get planning_tableNameColumn => 'Gib dieser Spalte einen Namen';

  @override
  String get planning_tableRemoveColumn => 'Spalte entfernen';

  @override
  String planning_tableMaxContactColumns(int max) {
    return 'Eine Tabelle kann bis zu $max Kontaktspalten haben.';
  }

  @override
  String get planning_tableAddColumn => 'Spalte hinzufügen';

  @override
  String get planning_infoMemoriesNote => 'Bewahre hier die Momente dieses Dates auf: die Fotos und Videos, die ihr zusammen gemacht habt. Schon online geteilt? Füge einfach den Link hinzu. Dieses Date findest du auch in deinem Kalender und auf der Karte wieder.';

  @override
  String get planning_infoIdeaLinkNote => 'Ein solches Date online gesehen? Füge den Link zum Beitrag, Video oder Foto hinzu, das dich auf die Idee gebracht hat, damit ihr beide beim Planen darauf zurückschauen könnt.';

  @override
  String get planning_notesReadMore => 'Mehr lesen';

  @override
  String planning_notesReadMoreSemantics(String title) {
    return 'Mehr lesen: $title';
  }

  @override
  String get planning_metaHandBackTitle => 'Zurückgeben';

  @override
  String get planning_metaHandBackLabel => 'Eine Notiz (optional)';

  @override
  String get planning_metaHandBackHint => 'Diese Woche beschäftigt';

  @override
  String planning_metaDue(String date) {
    return 'Fällig $date';
  }

  @override
  String planning_metaRepeatsTurnsSemantics(String turn) {
    return 'Wiederholt sich, abwechselnd, $turn';
  }

  @override
  String get planning_metaRepeats => 'Wiederholt sich';

  @override
  String get planning_metaHasNotes => 'Hat Notizen';

  @override
  String planning_metaContactSemantics(String name) {
    return 'Kontakt: $name';
  }

  @override
  String planning_metaStepsDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done von $total Schritten erledigt',
      one: '$done von $total Schritt erledigt',
    );
    return '$_temp0';
  }

  @override
  String planning_metaTickedThis(String name) {
    return '$name hat das abgehakt';
  }

  @override
  String planning_metaSentHeart(String name) {
    return '$name hat ein Herz geschickt';
  }

  @override
  String planning_metaAsked(String name) {
    return '$name gefragt';
  }

  @override
  String planning_metaHandedBack(String name) {
    return '$name hat das zurückgegeben';
  }

  @override
  String planning_metaHandedBackNote(String name, String note) {
    return '$name hat das zurückgegeben: $note';
  }

  @override
  String planning_metaAskedYou(String name) {
    return '$name hat dich gefragt';
  }

  @override
  String get planning_metaHandBack => 'Zurückgeben';

  @override
  String get planning_metaHeartSent => 'Herz gesendet';

  @override
  String get planning_metaSendHeart => 'Ein Herz senden';

  @override
  String get planning_recentPinned => 'Angeheftet';

  @override
  String get planning_recentTitle => 'Zuletzt';

  @override
  String get planning_recentSeeAll => 'Alle ansehen';

  @override
  String get planning_searchHint => 'Deine Pläne durchsuchen';

  @override
  String get planning_searchPromptTitle => 'Durchsuche euer Paartagebuch';

  @override
  String get planning_searchPromptSubtitle => 'Finde Wörter in euren Plänen: Titel, Notizen und Listeneinträge. Dafür brauchst du eine Verbindung.';

  @override
  String get planning_searchFailedSubtitle => 'Deine Pläne sind noch da, wenn du die Suche löschst.';

  @override
  String get planning_snoozeTitle => 'Erinnere mich noch einmal';

  @override
  String get planning_snoozeNotNow => 'Nicht jetzt';

  @override
  String get planning_snoozeInHour => 'In 1 Stunde';

  @override
  String get planning_snoozeTomorrow => 'Morgen früh';

  @override
  String planning_spendSemantics(String currency) {
    return 'Ausgabenübersicht in $currency';
  }

  @override
  String get planning_spendPaid => 'Bezahlt';

  @override
  String get planning_spendUnpaid => 'Noch nicht bezahlt';

  @override
  String get planning_spendCounted => 'Mitgezählt';

  @override
  String get planning_spendLeft => 'Im Budget übrig';

  @override
  String get planning_guideAboutSubtitle => 'Wofür es da ist';

  @override
  String get planning_guideStepsTitle => 'So wird es genutzt';

  @override
  String planning_guideBlocksTitle(String thing) {
    return 'Die Blöcke in diesem Plan: $thing';
  }

  @override
  String get planning_guideTipsTitle => 'Tipps';

  @override
  String get planning_skeletonLoadingPlans => 'Pläne werden geladen';

  @override
  String get planning_coverRename => 'Umbenennen';

  @override
  String get planning_coverRenameLabel => 'Titel';

  @override
  String get planning_coverChangeKindHint => 'Die Art der Veranstaltung ändern';

  @override
  String get planning_coverKindPrompt => 'Was für eine Veranstaltung?';

  @override
  String get planning_entryPin => 'Anheften';

  @override
  String get planning_entryUnpin => 'Lösen';

  @override
  String get planning_entryDelete => 'Löschen';

  @override
  String get planning_entrySendInChat => 'Im Chat senden';

  @override
  String planning_entryDeleted(String title) {
    return '$title gelöscht';
  }

  @override
  String get planning_entryUndo => 'Rückgängig';

  @override
  String get planning_ribbonHighlightNone => 'Keine Hervorhebung';

  @override
  String get planning_ribbonTextColourDefault => 'Standard-Textfarbe';

  @override
  String planning_ribbonHighlightToken(String color) {
    return 'Hervorhebung $color';
  }

  @override
  String planning_ribbonTextToken(String color) {
    return 'Text $color';
  }

  @override
  String get planning_ribbonColorYellow => 'gelb';

  @override
  String get planning_ribbonColorGreen => 'grün';

  @override
  String get planning_ribbonColorBlue => 'blau';

  @override
  String get planning_ribbonColorPink => 'rosa';

  @override
  String get planning_ribbonColorPurple => 'lila';

  @override
  String get planning_ribbonParagraphStyle => 'Absatzformat';

  @override
  String get planning_ribbonNormalText => 'Normaler Text';

  @override
  String planning_ribbonHeadingLevel(int level) {
    return 'Überschrift $level';
  }

  @override
  String get planning_ribbonHeadingsOwnSize => 'Überschriften haben ihre eigene Größe. Wähle unter „Überschrift“ die Option „Normaler Text“, um die Größe zu ändern.';

  @override
  String get planning_ribbonTextSize => 'Textgröße';

  @override
  String get planning_ribbonSizeSmall => 'Klein';

  @override
  String get planning_ribbonSizeNormal => 'Normal';

  @override
  String get planning_ribbonSizeLarge => 'Groß';

  @override
  String get planning_ribbonSizeHuge => 'Riesig';

  @override
  String get planning_ribbonTapIntoText => 'Tippe in den Text, um ihn zu formatieren';

  @override
  String get planning_ribbonHeading => 'Überschrift';

  @override
  String get planning_ribbonHighlight => 'Hervorhebung';

  @override
  String get planning_ribbonTextColour => 'Textfarbe';

  @override
  String get planning_ribbonHome => 'Start';

  @override
  String get planning_ribbonInsert => 'Einfügen';

  @override
  String get planning_billAmountError => 'Gib einen Betrag ein, zum Beispiel 250';

  @override
  String get planning_billAmountLabel => 'Betrag';

  @override
  String get planning_billAmountPaidBy => 'Bezahlt von';

  @override
  String get planning_billSpendYou => 'Du';

  @override
  String get planning_billSpendMonth => 'Monat';

  @override
  String get planning_billSpendQuarter => 'Quartal';

  @override
  String get planning_billSpendYear => 'Jahr';

  @override
  String get planning_billSpendPrevious => 'Zurück';

  @override
  String get planning_billSpendNext => 'Weiter';

  @override
  String get planning_billSpendLoadError => 'Die Ausgaben konnten nicht geladen werden.';

  @override
  String get planning_billSpendLoading => 'Ausgaben werden geladen';

  @override
  String get planning_billSpendEmpty => 'In diesem Zeitraum wurde nichts bezahlt.';

  @override
  String get planning_billSpendTotal => 'Gesamt';

  @override
  String get planning_toolTrayText => 'Text';

  @override
  String get planning_toolTrayChecklist => 'Checkliste';

  @override
  String get planning_toolTrayDate => 'Datum';

  @override
  String get planning_toolTrayTable => 'Tabelle';

  @override
  String get planning_toolTrayPhotos => 'Fotos';

  @override
  String get planning_toolTrayLink => 'Link';

  @override
  String get planning_toolTrayPlace => 'Ort';

  @override
  String get planning_toolTrayExpenses => 'Ausgaben';

  @override
  String get planning_toolTrayBudget => 'Budget';

  @override
  String get planning_toolTrayDatePoll => 'Terminumfrage';

  @override
  String get planning_toolTrayCountdown => 'Countdown';

  @override
  String get planning_toolTrayProgress => 'Fortschritt';

  @override
  String get planning_toolTrayDualClock => 'Doppeluhr';

  @override
  String get planning_toolTrayContacts => 'Kontakte';

  @override
  String get planning_toolTrayWishlist => 'Wunschliste';

  @override
  String get planning_toolTrayPickList => 'Privat mit Herz markieren';

  @override
  String get planning_toolTrayBlock => 'Block';

  @override
  String get planning_conflictTitle => 'Dein Partner hat das gerade geändert';

  @override
  String get planning_conflictTheirVersion => 'Version deines Partners:';

  @override
  String get planning_conflictYourVersion => 'Deine Version:';

  @override
  String get planning_conflictEmpty => '(leer)';

  @override
  String get planning_conflictKeepMine => 'Meine behalten';

  @override
  String get planning_conflictUseTheirs => 'Die deines Partners verwenden';

  @override
  String get planning_conflictCopyMine => 'Meine kopieren, dann die deines Partners verwenden';

  @override
  String get planning_dateBlockChanged => 'Dein Partner hat dieses Datum gerade geändert. Die Version deines Partners wird angezeigt.';

  @override
  String get planning_dateBlockSingle => 'Ein einzelnes Datum';

  @override
  String get planning_dateBlockRange => 'Ein Start- und ein Enddatum';

  @override
  String get planning_dateBlockRemove => 'Datum entfernen';

  @override
  String get planning_dateBlockEditHint => 'Das Datum ändern oder entfernen';

  @override
  String get planning_dateBlockPick => 'Datum wählen';

  @override
  String get planning_datePollSuggest => 'Daten vorschlagen';

  @override
  String get planning_datePollRemoved => 'Daten entfernt';

  @override
  String get planning_datePollEmpty => 'Schlagt ein paar Daten vor und stimmt ab, was passt.';

  @override
  String planning_datePollWorksFor(String name) {
    return 'Passt für $name';
  }

  @override
  String get planning_datePollWorksForMe => 'Passt mir';

  @override
  String get planning_dualClockWaiting => 'Die Zeit deines Partners erscheint hier, wenn dein Partner den Standort teilt.';

  @override
  String get planning_dualClockYou => 'Du';

  @override
  String get planning_dualClockThem => 'Partner';

  @override
  String get planning_doneShoppingTitle => 'Einkauf fertig';

  @override
  String get planning_doneShoppingTotalLabel => 'Wie viel es war';

  @override
  String get planning_doneShoppingTotalError => 'Gib die Summe ein';

  @override
  String get planning_doneShoppingLog => 'Als gemeinsame Ausgabe eintragen';

  @override
  String get planning_doneShoppingGoesUnknown => 'Landet bei „Zuhause & Rechnungen“, falls ihr das habt, oder in den Ausgaben dieses Plans';

  @override
  String planning_doneShoppingGoesBills(String title) {
    return 'Landet bei „$title“ in „Zuhause & Rechnungen“';
  }

  @override
  String get planning_doneShoppingGoesPlan => 'Landet in den Ausgaben dieses Plans';

  @override
  String get planning_goalFeelingGreat => 'Super 😄';

  @override
  String get planning_goalFeelingGood => 'Gut 🙂';

  @override
  String get planning_goalFeelingOkay => 'Okay 😐';

  @override
  String get planning_goalFeelingHard => 'Schwer 😕';

  @override
  String get planning_goalCheckinTitle => 'Wie läuft es?';

  @override
  String get planning_goalCheckinLabel => 'Diese Woche';

  @override
  String get planning_goalCheckinHint => 'Eine Zeile zu dieser Woche';

  @override
  String get planning_goalCheckinDelete => 'Löschen';

  @override
  String planning_goalReachedWinTitle(String title) {
    return 'Wir haben erreicht: $title';
  }

  @override
  String get planning_goalReachedTitle => 'Ziel erreicht';

  @override
  String planning_goalReachedBody(String couple, String title) {
    return '$couple: „$title“ erreicht';
  }

  @override
  String get planning_goalReachedShare => 'Einen Erfolg teilen';

  @override
  String get planning_goalReachedClose => 'Schließen';

  @override
  String get planning_placeBlockChoose => 'Einen Ort wählen';

  @override
  String get planning_placeBlockChange => 'Ort ändern';

  @override
  String get planning_placeBlockOpenMaps => 'In Karten öffnen';

  @override
  String get planning_placeBlockSearchUnavailable => 'Die Suche ist gerade nicht verfügbar. Du kannst den Namen trotzdem speichern.';

  @override
  String planning_placeBlockUseTyped(String typed) {
    return '„$typed“ verwenden';
  }

  @override
  String get planning_placeBlockNoPin => 'Ohne Kartenpin';

  @override
  String get planning_categoryEditorEdit => 'Kategorie bearbeiten';

  @override
  String get planning_categoryEditorName => 'Name';

  @override
  String get planning_categoryEditorNameHint => 'Umzug';

  @override
  String get planning_categoryEditorIconHeading => 'Symbol';

  @override
  String planning_categoryEditorIconLabel(String name) {
    return 'Symbol $name';
  }

  @override
  String get planning_categoryEditorColourHeading => 'Farbe';

  @override
  String planning_categoryEditorColourLabel(String name) {
    return 'Farbe $name';
  }

  @override
  String get planning_startPlanTitle => 'Einen Plan beginnen';

  @override
  String get planning_startPlanIntro => 'Welche Art von Plan? Er öffnet sich in der Planung, bereit für Listen, ein Budget und einen Countdown.';

  @override
  String get planning_startPlanLoadError => 'Deine Pläne konnten nicht geladen werden.';

  @override
  String planning_categoryTilePlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pläne',
      one: '$count Plan',
    );
    return '$_temp0';
  }

  @override
  String planning_categoryTileMore(String name) {
    return 'Mehr für $name';
  }

  @override
  String get planning_categoryTileOpen => 'Öffnen';

  @override
  String get planning_categoryTileMoveUp => 'Nach oben';

  @override
  String get planning_categoryTileMoveDown => 'Nach unten';

  @override
  String get planning_categoryTileHide => 'Ausblenden';

  @override
  String get planning_categoryTileShow => 'Wieder anzeigen';

  @override
  String get planning_contactFieldAdd => 'Kontakt hinzufügen';

  @override
  String get planning_contactFieldEdit => 'Kontakt bearbeiten';

  @override
  String get planning_contactFieldAddSave => 'Hinzufügen';

  @override
  String get planning_contactFieldNone => 'Noch kein Kontakt';

  @override
  String planning_contactFieldRemove(String name) {
    return '$name entfernen';
  }

  @override
  String planning_contactCall(String name) {
    return '$name anrufen';
  }

  @override
  String get planning_contactChipHint => 'Öffnet, was du mit diesem Kontakt tun kannst';

  @override
  String get planning_entScrRemindAgain => 'Wir erinnern dich noch einmal.';

  @override
  String planning_entScrOfflineRemoved(String name) {
    return 'Etwas, das du offline geändert hast, wurde von $name entfernt.';
  }

  @override
  String get planning_entScrOfflineRemovedNoName => 'Etwas, das du offline geändert hast, wurde von deinem Partner entfernt.';

  @override
  String planning_entScrConflictTitle(String name) {
    return '$name hat das auch geändert';
  }

  @override
  String get planning_entScrConflictTitleNoName => 'Dein Partner hat das auch geändert';

  @override
  String get planning_entScrPutAwaySnack => 'Weggelegt. Du findest es unter „Erledigt & archiviert“.';

  @override
  String get planning_entScrUndo => 'Rückgängig';

  @override
  String planning_entScrDeleted(String title) {
    return '$title gelöscht';
  }

  @override
  String get planning_entScrBlockRemoved => 'Block entfernt';

  @override
  String get planning_entScrAddLinkTitle => 'Link hinzufügen';

  @override
  String get planning_entScrAddLinkLabel => 'Webadresse';

  @override
  String get planning_entScrAddLinkHint => 'airbnb.com/rooms/…';

  @override
  String get planning_entScrChoosingTitle => 'Was wählt ihr aus?';

  @override
  String get planning_entScrChoosingNames => 'Namen';

  @override
  String get planning_entScrChoosingNamesHint => 'Herzen bleiben privat, bis ihr beide einen liebt';

  @override
  String get planning_entScrChoosingIdeas => 'Ideen';

  @override
  String get planning_entScrChoosingIdeasHint => 'Likes bleiben privat, bis ihr beide eine mögt';

  @override
  String get planning_entScrGoalMoney => 'Geld sparen';

  @override
  String get planning_entScrGoalMoneyHint => 'Beträge auf ein Ziel hin hinzufügen';

  @override
  String get planning_entScrGoalCount => 'Etwas zählen';

  @override
  String get planning_entScrGoalCountHint => 'Workouts, Bücher, Abende, an denen ihr zu Hause gekocht habt';

  @override
  String get planning_entScrGoalChecklist => 'Einer Checkliste folgen';

  @override
  String get planning_entScrGoalChecklistHint => 'Füllt sich, wenn die Checkliste dieses Plans abgehakt wird';

  @override
  String get planning_entScrNewerVersion => 'Dieser Block braucht eine neuere Version von Attune.';

  @override
  String get planning_entScrSearchIdeas => 'Ideen durchsuchen';

  @override
  String get planning_entScrPlanOptions => 'Planoptionen';

  @override
  String get planning_entScrMenuSendInChat => 'Im Chat senden';

  @override
  String get planning_entScrMenuDone => 'Als erledigt markieren';

  @override
  String get planning_entScrMenuReopen => 'Wieder öffnen';

  @override
  String get planning_entScrMenuPutAway => 'Sanft weglegen';

  @override
  String get planning_entScrMenuNext => 'Nächsten beginnen';

  @override
  String get planning_entScrMenuSplitOn => 'Kosten teilen';

  @override
  String get planning_entScrMenuSplitOff => 'Kosten nicht mehr teilen';

  @override
  String planning_entScrMenuTellMe(String name) {
    return 'Sag mir Bescheid, wenn $name diesen Plan ändert';
  }

  @override
  String get planning_entScrMenuTellMeNoName => 'Sag mir Bescheid, wenn dein Partner diesen Plan ändert';

  @override
  String get planning_entScrMenuDelete => 'Löschen';

  @override
  String get planning_entScrLoadingPlan => 'Plan wird geladen';

  @override
  String planning_entScrBlockOptions(String name) {
    return 'Optionen für $name';
  }

  @override
  String get planning_entScrBlockEditLink => 'Link bearbeiten';

  @override
  String get planning_entScrBlockChangeKind => 'Art ändern';

  @override
  String get planning_entScrBlockCheckin => 'Wöchentlicher Check-in';

  @override
  String get planning_entScrBlockUp => 'Nach oben';

  @override
  String get planning_entScrBlockDown => 'Nach unten';

  @override
  String get planning_entScrSortDue => 'Zuerst fällig';

  @override
  String get planning_entScrSortAdded => 'In der Reihenfolge des Hinzufügens';

  @override
  String get planning_entScrSortLowest => 'Niedrigster zuerst';

  @override
  String get planning_entScrSortHighest => 'Höchster zuerst';

  @override
  String get planning_entScrPaidByAnyone => 'Von beliebiger Person bezahlt';

  @override
  String planning_entScrPaidBy(String name) {
    return 'Bezahlt von $name';
  }

  @override
  String planning_entScrChangesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen warten auf die Synchronisierung',
      one: '1 Änderung wartet auf die Synchronisierung',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrRetrySync => 'Synchronisierung wiederholen';

  @override
  String planning_entScrChangesDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen konnten nicht gespeichert werden',
      one: '1 Änderung konnte nicht gespeichert werden',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrTemplateNote => 'Vorlage. Neue Pläne beginnen damit.';

  @override
  String get planning_entScrShowDate => 'Das Datum anzeigen';

  @override
  String planning_entScrChecklistDone(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get planning_entScrShowChecklist => 'Die Checkliste anzeigen';

  @override
  String get planning_entScrSettleTitle => 'Ausgleichen?';

  @override
  String get planning_entScrSettleBody => 'Markiert alles bisher als zurückgezahlt. Neue Ausgaben beginnen mit einem neuen Saldo.';

  @override
  String get planning_entScrSettleConfirm => 'Ausgleichen';

  @override
  String get planning_entScrAllEven => 'Alles ausgeglichen';

  @override
  String planning_entScrOwes(String debtor, String creditor, String amount) {
    return '$debtor schuldet $creditor $amount';
  }

  @override
  String get planning_entScrMarkSettled => 'Als ausgeglichen markieren';

  @override
  String get planning_entScrTitleHint => 'Titel';

  @override
  String planning_spendChangeUp(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': '$percent % mehr als im Vormonat',
        'quarter': '$percent % mehr als im Vorquartal',
        'other': '$percent % mehr als im Vorjahr',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeDown(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': '$percent % weniger als im Vormonat',
        'quarter': '$percent % weniger als im Vorquartal',
        'other': '$percent % weniger als im Vorjahr',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeSame(String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'Gleich wie im Vormonat',
        'quarter': 'Gleich wie im Vorquartal',
        'other': 'Gleich wie im Vorjahr',
      },
    );
    return '$_temp0';
  }

  @override
  String get planning_billDueToday => 'Heute fällig';

  @override
  String planning_billDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count Tagen fällig',
      one: 'In 1 Tag fällig',
    );
    return '$_temp0';
  }

  @override
  String get planning_topupToday => 'Zuletzt heute aufgeladen';

  @override
  String get planning_topupYesterday => 'Zuletzt gestern aufgeladen';

  @override
  String planning_topupDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zuletzt vor $count Tagen aufgeladen',
      one: 'Zuletzt vor 1 Tag aufgeladen',
    );
    return '$_temp0';
  }

  @override
  String planning_topupOnDate(String date) {
    return 'Zuletzt am $date aufgeladen';
  }

  @override
  String planning_billPaidFor(String month) {
    return 'Bezahlt für $month';
  }

  @override
  String get planning_billPaid => 'Bezahlt';

  @override
  String get planning_itineraryNoDay => 'Noch kein Tag';

  @override
  String planning_itineraryDayNumber(int number) {
    return 'Tag $number';
  }

  @override
  String get planning_pickBothLove => 'Ihr beide liebt das';

  @override
  String get planning_pickBothLiked => 'Ihr beide mögt das';

  @override
  String planning_pickLastTime(String date) {
    return 'Zuletzt: $date';
  }

  @override
  String planning_historyThisWeek(int count, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks Wochen angezeigt',
      one: '1 Woche angezeigt',
    );
    return 'Diese Woche $count; $_temp0';
  }

  @override
  String planning_historyThisWeekOf(int count, int target, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks Wochen angezeigt',
      one: '1 Woche angezeigt',
    );
    return 'Diese Woche $count von $target; $_temp0';
  }

  @override
  String get planning_historyNoProgress => 'Noch kein Fortschritt';

  @override
  String planning_historyFromTo(String from, String fromDate, String to, String toDate) {
    return 'Von $from am $fromDate bis $to am $toDate';
  }

  @override
  String planning_historyFromToTarget(String from, String fromDate, String to, String toDate, String target) {
    return 'Von $from am $fromDate bis $to am $toDate, Ziel $target';
  }

  @override
  String planning_expenseRowN(int number) {
    return 'Zeile $number';
  }

  @override
  String get planning_expenseLeftInBudget => 'Im Budget übrig';

  @override
  String get planning_expenseOther => 'Sonstiges';

  @override
  String get planning_expensePartnerChanged => 'Dein Partner hat diese Ausgabe gerade geändert. Die Version deines Partners wird angezeigt.';

  @override
  String get planning_expenseHowMuchThisTime => 'Wie viel diesmal?';

  @override
  String get planning_expenseShowingLatest => 'Der neueste Stand wird angezeigt.';

  @override
  String get planning_expenseAlreadyPaidLatest => 'Schon bezahlt. Der neueste Stand wird angezeigt.';

  @override
  String planning_expenseBillPaid(String item, String month) {
    return '$item für $month bezahlt.';
  }

  @override
  String planning_expenseBillPaidNextDue(String item, String month, String date) {
    return '$item für $month bezahlt. Nächste Fälligkeit $date';
  }

  @override
  String get planning_expenseUndo => 'Rückgängig';

  @override
  String get planning_expenseTopUp => 'Aufladen';

  @override
  String planning_expenseRemoved(String name) {
    return '$name entfernt';
  }

  @override
  String get planning_expenseNothingSpent => 'Noch nichts ausgegeben.';

  @override
  String planning_expenseNothingPaidBy(String name) {
    return '$name hat noch nichts bezahlt.';
  }

  @override
  String get planning_expenseItemsHeader => 'Posten';

  @override
  String get planning_expensePricesHeader => 'Preise';

  @override
  String get planning_expenseMarkUnpaid => 'Als unbezahlt markieren';

  @override
  String get planning_expenseMarkPaid => 'Als bezahlt markieren';

  @override
  String get planning_expenseDelete => 'Löschen';

  @override
  String planning_expenseDue(String date) {
    return 'Fällig $date';
  }

  @override
  String get planning_expenseYou => 'Du';

  @override
  String get planning_expenseRepeatsEvery3Months => 'Wiederholt sich alle 3 Monate';

  @override
  String get planning_expenseRepeatsEveryYear => 'Wiederholt sich jedes Jahr';

  @override
  String get planning_expenseRepeatsMonthly => 'Wiederholt sich monatlich';

  @override
  String planning_expensePaidBySemantics(String name) {
    return 'Bezahlt von $name';
  }

  @override
  String get planning_expensePaid => 'Bezahlt';

  @override
  String get planning_expenseLeftToPay => 'Noch zu zahlen';

  @override
  String get planning_expenseTotal => 'Gesamt';

  @override
  String get planning_expenseAllPaid => 'Alles bezahlt';

  @override
  String get planning_expenseAddExpense => 'Ausgabe hinzufügen';

  @override
  String get planning_expenseEditExpense => 'Ausgabe bearbeiten';

  @override
  String get planning_expenseDefaultTitle => 'Ausgaben';

  @override
  String get planning_expenseTabBills => 'Rechnungen';

  @override
  String get planning_expenseTabSpent => 'Ausgegeben';

  @override
  String get planning_expenseKind => 'Art';

  @override
  String get planning_expenseKindBill => 'Rechnung';

  @override
  String get planning_expenseKindTopUp => 'Aufladung';

  @override
  String get planning_expenseKindOneOff => 'Einmalig';

  @override
  String get planning_expenseRepeats => 'Wiederholt sich';

  @override
  String get planning_expenseEveryMonth => 'Jeden Monat';

  @override
  String get planning_expenseEvery3Months => 'Alle 3 Monate';

  @override
  String get planning_expenseEveryYear => 'Jedes Jahr';

  @override
  String get planning_expenseRepeatsEveryMonth => 'Wiederholt sich jeden Monat';

  @override
  String get planning_expenseSayWhatFor => 'Sag, wofür es war';

  @override
  String get planning_expenseEnterAmountLike => 'Gib einen Betrag ein, zum Beispiel 12.50';

  @override
  String get planning_expenseEnterAmount => 'Gib einen Betrag ein';

  @override
  String get planning_expenseEnterShare => 'Gib den Anteil der anderen Person ein, höchstens den Betrag';

  @override
  String get planning_expenseEnterPercent => 'Gib einen Prozentwert von 0 bis 100 ein';

  @override
  String get planning_expenseWhatFor => 'Wofür';

  @override
  String get planning_expenseWhatForHint => 'Abendessen, Taxi, Tickets …';

  @override
  String get planning_expenseAmount => 'Betrag';

  @override
  String get planning_expenseNoDueDate => 'Kein Fälligkeitsdatum';

  @override
  String get planning_expenseClearDueDate => 'Fälligkeitsdatum löschen';

  @override
  String get planning_expensePaidByLabel => 'Bezahlt von';

  @override
  String get planning_expenseMe => 'Ich';

  @override
  String get planning_expensePartner => 'Partner';

  @override
  String get planning_expenseSplit => 'Aufteilung';

  @override
  String get planning_expenseSplitEqual => 'Gleich';

  @override
  String get planning_expenseSplitAmount => 'Ein Betrag';

  @override
  String get planning_expenseSplitPercent => 'Ein Prozentsatz';

  @override
  String get planning_expenseOtherShare => 'Der Anteil der anderen Person';

  @override
  String get planning_expenseOtherShareHelper => 'Was die Person schuldet, die nicht bezahlt hat';

  @override
  String get planning_expenseOtherSharePercent => 'Der Anteil der anderen Person (%)';

  @override
  String get planning_expenseSplitEqually => 'Zu gleichen Teilen aufteilen';

  @override
  String get planning_ideaLibOwnGroup => 'Eure eigenen Ideen';

  @override
  String get planning_ideaLibNoMatch => 'Keine Ideen passen. Versuche weniger Filter.';

  @override
  String get planning_ideaLibNoneHere => 'Hier gibt es gerade keine Ideen.';

  @override
  String planning_ideaLibLike(String title) {
    return 'Gefällt mir: $title';
  }

  @override
  String get planning_ideaLibAbout => 'Über diese Idee';

  @override
  String get planning_ideaLibThingsToDo => 'Was ihr tun könnt';

  @override
  String get planning_ideaLibAddToOurs => 'Zu unseren Ideen hinzufügen';

  @override
  String get planning_ideaLibPlanThis => 'Dieses Date planen';

  @override
  String get planning_itemDetailsYourPartner => 'deinen Partner';

  @override
  String get planning_itemDetailsWhoMe => 'Ich';

  @override
  String get planning_itemDetailsDelete => 'Löschen';

  @override
  String get planning_itemDetailsRemindMeAt => 'Erinnere mich um';

  @override
  String planning_itemDetailsAskedOnSave(String name) {
    return 'Beim Speichern fragen wir $name';
  }

  @override
  String planning_itemDetailsAsk(String name) {
    return '$name fragen';
  }

  @override
  String planning_itemDetailsWhoHintSolo(String couple) {
    return 'Wähle „$couple“, wenn es für euch beide ist.';
  }

  @override
  String planning_itemDetailsWhoHintPick(String couple) {
    return 'Wähle, wer es macht, oder „$couple“, wenn es jeder von euch tun kann.';
  }

  @override
  String planning_itemDetailsWhoHintPickAsk(String couple, String name) {
    return 'Wähle, wer es macht, oder „$couple“, wenn es jeder von euch tun kann. „$name fragen“ schickt es an $name zum Annehmen oder Ablehnen.';
  }

  @override
  String get planning_itemDetailsAddDueDate => 'Fälligkeitsdatum hinzufügen';

  @override
  String planning_itemDetailsDue(String date) {
    return 'Fällig $date';
  }

  @override
  String get planning_itemDetailsClearDueDate => 'Fälligkeitsdatum löschen';

  @override
  String get planning_itemDetailsPriceEach => 'Preis pro Stück';

  @override
  String planning_itemDetailsPricePerUnit(String unit) {
    return 'Preis pro $unit';
  }

  @override
  String get planning_itemDetailsPriceError => 'Gib einen Preis ein';

  @override
  String get planning_itemDetailsAisle => 'Abteilung';

  @override
  String get planning_itemDetailsNoUnit => 'Keine Einheit';

  @override
  String get planning_itemDetailsQuantity => 'Menge';

  @override
  String get planning_itemDetailsQuantityError => 'Gib eine Zahl ein';

  @override
  String get planning_itemDetailsUnit => 'Einheit';

  @override
  String get planning_itemDetailsTakeTurns => 'Abwechselnd';

  @override
  String planning_itemDetailsTurnsYouFirst(String partner) {
    return 'Wechselt jedes Mal zwischen dir und $partner, wenn es erledigt wird';
  }

  @override
  String planning_itemDetailsTurnsPartnerFirst(String partner) {
    return 'Wechselt jedes Mal zwischen $partner und dir, wenn es erledigt wird';
  }

  @override
  String get planning_itemDetailsImportant => 'Wichtig';

  @override
  String get planning_itemDetailsRepeatNever => 'Nie';

  @override
  String get planning_itemDetailsRepeatDaily => 'Jeden Tag';

  @override
  String get planning_itemDetailsRepeatWeekly => 'Jede Woche';

  @override
  String get planning_itemDetailsRepeatMonthly => 'Jeden Monat';

  @override
  String get planning_itemDetailsRepeatDays => 'Bestimmte Tage';

  @override
  String get planning_itemDetailsRepeat => 'Wiederholung';

  @override
  String get planning_itemDetailsStartsToday => 'Noch kein Fälligkeitsdatum, deshalb beginnt es heute.';

  @override
  String planning_itemDetailsDaySelected(String day) {
    return '$day, ausgewählt';
  }

  @override
  String get planning_itemDetailsReminderMorning => 'Am Tag selbst, morgens';

  @override
  String get planning_itemDetailsReminderDayOf => 'Am Tag selbst, zu einer festen Uhrzeit';

  @override
  String get planning_itemDetailsReminderDayBefore => 'Am Tag davor, zu einer festen Uhrzeit';

  @override
  String get planning_itemDetailsReminderNone => 'Keine Erinnerung';

  @override
  String get planning_itemDetailsReminder => 'Erinnerung';

  @override
  String get planning_itemDetailsReminderNeedsDue => 'Füge oben ein Fälligkeitsdatum hinzu, um diese Erinnerung zu bekommen.';

  @override
  String planning_itemDetailsRemindAt(String time) {
    return 'Erinnerung um $time';
  }

  @override
  String get planning_itemDetailsRemoveStep => 'Schritt entfernen';

  @override
  String get planning_itemDetailsNewStep => 'Neuer Schritt';

  @override
  String get planning_itemDetailsAddStep => 'Schritt hinzufügen';

  @override
  String planning_itemDetailsStepsMax(int count) {
    return 'Höchstens $count Schritte.';
  }

  @override
  String planning_itemDetailsAddedBy(String name) {
    return 'Hinzugefügt von $name';
  }

  @override
  String get planning_itemDetailsAdded => 'Hinzugefügt';

  @override
  String planning_itemDetailsLastDoneBy(String name) {
    return 'Zuletzt erledigt von $name';
  }

  @override
  String get planning_itemDetailsLastDone => 'Zuletzt erledigt';

  @override
  String get planning_itemDetailsSave => 'Speichern';

  @override
  String get planning_itemDetailsCardItem => 'Der Eintrag';

  @override
  String get planning_itemDetailsCardItemHint => 'Was es ist und wie viel du brauchst. Schalte „Wichtig“ ein, um es oben in seinem Bereich zu halten.';

  @override
  String get planning_itemDetailsItemLabel => 'Eintrag';

  @override
  String get planning_itemDetailsItemHint => 'Milch';

  @override
  String get planning_itemDetailsItemError => 'Gib den Eintrag ein';

  @override
  String get planning_itemDetailsCardWhere => 'Wohin es gehört';

  @override
  String get planning_itemDetailsCardWhereAisleHint => 'Wähle die Abteilung, und deine Liste folgt dem Laden, sodass du der Reihe nach durchgehen kannst.';

  @override
  String get planning_itemDetailsCardWhereSectionHint => 'Gib ihm einen Bereich wie „Milchprodukte“, und es steht bei den anderen Milchprodukten in deiner Liste.';

  @override
  String get planning_itemDetailsSectionLabel => 'Bereich (optional)';

  @override
  String get planning_itemDetailsSectionHint => 'Zum Beispiel „Obst & Gemüse“ oder „Milchprodukte“';

  @override
  String get planning_itemDetailsCardWho => 'Wer ist zuständig';

  @override
  String get planning_itemDetailsCardWhen => 'Wann';

  @override
  String get planning_itemDetailsCardWhenHint => 'Füge ein Fälligkeitsdatum hinzu, um eine Erinnerung zu bekommen. „Wiederholung“ bringt es jedes Mal zurück, wenn es abgehakt wird.';

  @override
  String get planning_itemDetailsCardWhenHintBasic => 'Ein Fälligkeitsdatum zeigt, wann es erledigt werden muss.';

  @override
  String get planning_itemDetailsCardSteps => 'Schritte';

  @override
  String get planning_itemDetailsCardStepsHint => 'Teile es in kleinere Schritte auf und hake jeden ab, während du vorankommst.';

  @override
  String get planning_itemDetailsCardContact => 'Kontakt';

  @override
  String get planning_itemDetailsCardContactHint => 'Wen du dafür anrufen kannst, zum Beispiel den Klempner. Hat die Person eine Nummer, zeigt der Eintrag eine Anruftaste.';

  @override
  String get planning_itemDetailsCardNotes => 'Notizen';

  @override
  String get planning_itemDetailsCardNotesHint => 'Alles, was sich zu merken lohnt: eine Marke, eine Größe, ein Link.';

  @override
  String get planning_itemDetailsNotesHint => 'Alles, was sich zu merken lohnt';

  @override
  String get planning_surpriseFinding => 'Eine Date-Idee wird gesucht';

  @override
  String get planning_surprisePicking => 'Ein Date wird für dich ausgesucht …';

  @override
  String get planning_surpriseThingsToTry => 'Zum Ausprobieren';

  @override
  String get planning_surpriseWhen => 'Wann ist das Date?';

  @override
  String get planning_surpriseNotYetHint => 'Wählt es gemeinsam im Plan';

  @override
  String get planning_surpriseNone => 'Gerade keine Ideen.';

  @override
  String get planning_surpriseAnother => 'Noch eine';

  @override
  String get planning_featureNote_shoppingTitle => 'Im Laden';

  @override
  String get planning_featureNote_shoppingBody => 'Tippe auf „Ich bin im Laden“, damit dein Partner Bescheid weiß, und kaufe dann Abteilung für Abteilung ein. Wenn du Preise hinzufügst, siehst du vor dem Einkauf eine „Geschätzte Summe“.';

  @override
  String get planning_featureNote_checklistTitle => 'Mehr als ein Haken';

  @override
  String get planning_featureNote_checklistBody => 'Tippe auf einen Eintrag, um ihm ein Fälligkeitsdatum, eine Erinnerung, eine Wiederholung oder eine zuständige Person zu geben, und wische nach rechts, um einen zu entfernen.';

  @override
  String get planning_featureNote_goalTitle => 'Verfolge dein Ziel';

  @override
  String get planning_featureNote_goalBody => 'Tippe jedes Mal auf „Hinzufügen“, wenn du etwas beiträgst. Sobald es ein Ziel und ein Datum gibt, zeigt die Zeile darüber, wie du im Tempo liegst. Wenn du einen Beitrag zurücknehmen willst, wische ihn nach rechts.';

  @override
  String get planning_featureNote_stepsTitle => 'Schritte summieren sich';

  @override
  String get planning_featureNote_stepsBody => 'Jeder Eintrag, den du in der Checkliste abhakst, der es folgt, bringt das Ziel voran, und sobald es ein Datum gibt, zeigt die Zeile darüber, wie du im Tempo liegst.';

  @override
  String get planning_featureNote_habitTitle => 'Jede Woche neu';

  @override
  String get planning_featureNote_habitBody => 'Tippe jedes Mal auf „Heute gemacht“, oder auf „Anderer Tag“ für einen, den du verpasst hast, und die Woche beginnt jeden Montag neu.';

  @override
  String get planning_featureNote_budgetTitle => 'Budget und Aufschlüsselung';

  @override
  String get planning_featureNote_budgetBody => 'Tippe auf „Zählt“, um zu wählen, was zusammengerechnet wird, etwa jede Ausgabe im Plan oder eine einzelne Liste, und „Aufschlüsselung“ zeigt, wohin das Geld geht.';

  @override
  String get planning_featureNote_expensesTitle => 'Bezahlt oder noch zu zahlen';

  @override
  String get planning_featureNote_expensesBody => 'Wische nach links, um eine Ausgabe als bezahlt zu markieren, oder nach rechts, um sie zu löschen, und die Summen zeigen, was bezahlt ist und was noch zu zahlen ist.';

  @override
  String get planning_featureNote_datePollTitle => 'Gemeinsam Daten wählen';

  @override
  String get planning_featureNote_datePollBody => 'Schlage ein paar Daten vor und tippe bei denen, die für dich passen, auf „Passt mir“. Sobald alle bei einem zugestimmt haben, macht „Festlegen“ es zum Datum des Plans.';

  @override
  String get planning_featureNote_countdownTitle => 'Der Countdown läuft';

  @override
  String get planning_featureNote_countdownBody => 'Tippe auf den Countdown, um bis zu einem der Daten des Plans oder zu einem eigenen Datum zu zählen, und er zeigt, wie viele Tage noch bleiben.';

  @override
  String get planning_featureNote_dualClockTitle => 'Deine Zeit und die deines Partners';

  @override
  String get planning_featureNote_dualClockBody => 'Das zeigt deine Zeit und die Zeit deines Partners samt Stadt, und es füllt sich, wenn dein Partner den Standort teilt.';

  @override
  String get planning_featureNote_wishlistTitle => 'Geschenke bleiben eine Überraschung';

  @override
  String get planning_featureNote_wishlistBody => 'Tippe bei einem Wunsch deines Partners auf „Das besorge ich“, und er bleibt eine Überraschung, bis du ihn als geschenkt markierst. Oder tippe bei deinem eigenen Wunsch auf „Hab ich mir geholt“, sobald du ihn selbst gekauft hast. „Ideen“ für deinen Partner sind Geschenke, die du dir überlegst, und nur du kannst sie sehen.';

  @override
  String get planning_featureNote_pickListTitle => 'Herzen bleiben privat';

  @override
  String get planning_featureNote_pickListBody => 'Was du mit einem Herz oder „Gefällt mir“ markierst, bleibt privat, bis ihr beide dasselbe wählt, und dann erscheint es für euch beide als Treffer.';

  @override
  String get planning_featureNote_contactsTitle => 'Wen anrufen';

  @override
  String get planning_featureNote_contactsBody => 'Tippe auf einen Kontakt, um anzurufen, eine Nachricht oder E-Mail zu schreiben oder ihn auf deinem Handy zu speichern, und wische nach rechts, um einen zu entfernen.';

  @override
  String get planning_featureNote_tableTitle => 'Mach die Tabelle zu deiner';

  @override
  String get planning_featureNote_tableBody => 'Tippe auf die Spaltentaste, um Geld, Daten, Ja oder Nein und mehr hinzuzufügen. Zum Bearbeiten tippe auf eine Zeile, zum Löschen wische sie nach rechts.';

  @override
  String get planning_featureNote_placeTitle => 'Finde den Weg dorthin';

  @override
  String get planning_featureNote_placeBody => 'Tippe auf „In Karten öffnen“, um hinzukommen, und ändere den Ort mit dem Stift.';

  @override
  String get planning_featureNote_linkTitle => 'Links öffnen sich an Ort und Stelle';

  @override
  String get planning_featureNote_linkBody => 'Ein Link zeigt eine Vorschau, YouTube-Links spielen direkt hier ab, und du kannst ihn im Menü des Blocks mit „Link bearbeiten“ ändern.';

  @override
  String get planning_featureNote_photoTitle => 'Deine Fotos';

  @override
  String get planning_featureNote_photoBody => 'Du kannst bis zu 10 Fotos hinzufügen, und Standortangaben werden entfernt, bevor sie gespeichert werden. Wische über den Stapel, um zu blättern, und tippe auf eins, um es zu öffnen.';

  @override
  String get planning_featureNote_dateTitle => 'In deinem Kalender';

  @override
  String get planning_featureNote_dateBody => 'Ein Datum, das du hier festlegst, erscheint in eurem gemeinsamen Kalender mit einem Countdown darunter, und du kannst einen einzelnen Tag oder einen Start und ein Ende wählen.';

  @override
  String get planning_featureNote_textTitle => 'Schreibe es auf deine Art';

  @override
  String get planning_featureNote_textBody => 'Tippe in den Text und nutze „Start“ für Überschriften, Farben und Listen. „Einfügen“ fügt eine Checkliste, ein Datum oder mehr dort ein, wo dein Cursor ist.';

  @override
  String get planning_eventType_wedding => 'Hochzeit';

  @override
  String get planning_eventWhen_wedding => 'Wann ist die Hochzeit?';

  @override
  String get planning_eventType_birthday => 'Geburtstag';

  @override
  String get planning_eventWhen_birthday => 'Wann ist der Geburtstag?';

  @override
  String get planning_eventType_anniversary => 'Jahrestag';

  @override
  String get planning_eventWhen_anniversary => 'Wann ist der Jahrestag?';

  @override
  String get planning_eventType_engagement => 'Verlobung';

  @override
  String get planning_eventWhen_engagement => 'Wann ist die Verlobung?';

  @override
  String get planning_eventType_babyShower => 'Babyparty';

  @override
  String get planning_eventWhen_babyShower => 'Wann ist die Babyparty?';

  @override
  String get planning_eventType_graduation => 'Abschluss';

  @override
  String get planning_eventWhen_graduation => 'Wann ist der Abschluss?';

  @override
  String get planning_eventType_party => 'Feier';

  @override
  String get planning_eventWhen_party => 'Wann ist die Feier?';

  @override
  String get planning_eventType_other => 'Etwas anderes';

  @override
  String get planning_eventWhen_other => 'Wann ist der Tag?';

  @override
  String get planning_starter_goalPrompt => 'Worauf arbeitest du hin?';

  @override
  String get planning_starter_datesPrompt => 'Kennst du eure Daten?';

  @override
  String get planning_starter_eventPrompt => 'Was feiert ihr?';

  @override
  String get planning_starter_dateNightPrompt => 'Wann ist das Date?';

  @override
  String get planning_starter_dateNightLabel => 'Das Date';

  @override
  String get planning_starter_babyPrompt => 'Wann ist der Geburtstermin?';

  @override
  String get planning_starter_babyLabel => 'Geburtstermin';

  @override
  String get planning_starter_dietPrompt => 'Wie oft pro Woche möchtest du zu Hause kochen?';

  @override
  String get planning_starter_groceriesPrompt => 'Was ist dein Budget für den Einkauf?';

  @override
  String get planning_starter_wishlistPrompt => 'Was ist dein Geschenkbudget?';

  @override
  String get planning_starter_homeBillsPrompt => 'Was ist dein Monatsbudget?';

  @override
  String get planning_titleHint_trips => 'Lissabon im Mai';

  @override
  String get planning_titleHint_events => 'Jans 30. Geburtstag';

  @override
  String get planning_titleHint_dateNights => 'Picknick am See';

  @override
  String get planning_titleHint_goals => 'Bis Juni einen 10-km-Lauf schaffen';

  @override
  String get planning_titleHint_groceries => 'Einkauf für die Woche';

  @override
  String get planning_titleHint_homeBills => 'Rechnungen für September';

  @override
  String get planning_titleHint_baby => 'Bereit fürs Baby';

  @override
  String get planning_titleHint_family => 'Dieses Schulhalbjahr';

  @override
  String get planning_titleHint_wedding => 'Unser Hochzeitstag';

  @override
  String get planning_titleHint_wishlist => 'Was wir uns zu Weihnachten wünschen';

  @override
  String get planning_titleHint_diet => 'Dieses Monat gut essen';

  @override
  String get planning_titleHint_everyday => 'Besorgungen am Samstag';

  @override
  String get planning_titleHint_nextVisit => 'Euer Besuch im März';

  @override
  String get planning_titleHint_notes => 'Ideen fürs Wohnzimmer';

  @override
  String get planning_titleHint_todos => 'Dieses Wochenende';

  @override
  String get planning_titleHint_default => 'Unser nächster Plan';

  @override
  String get planning_inlineTextGone => 'Dein Partner hat diesen Block entfernt.';

  @override
  String planning_budgetSourceGroceries(String title) {
    return '$title (Schätzung)';
  }

  @override
  String planning_budgetSourceTable(String title) {
    return '$title (Tabelle)';
  }

  @override
  String planning_budgetSourceWishlist(String title) {
    return '$title (deine Geschenke)';
  }

  @override
  String get planning_budgetShoppingList => 'Einkaufsliste';

  @override
  String get planning_budgetWishlist => 'Wunschliste';

  @override
  String planning_budgetSubGroceries(String title) {
    return '$title - geschätzte Summe';
  }

  @override
  String get planning_budgetSubTable => 'Tabelle - alle ihre Geldspalten';

  @override
  String planning_budgetSubWishlist(String title) {
    return '$title - deine Geschenke und Ideen';
  }

  @override
  String get planning_budgetPartnerChanged => 'Dein Partner hat das Budget gerade geändert. Die Version deines Partners wird angezeigt.';

  @override
  String get planning_budgetWhatItCounts => 'Was gezählt wird';

  @override
  String get planning_budgetAllExpenses => 'Alle Ausgaben';

  @override
  String get planning_budgetAllExpensesHint => 'Jede Ausgabe in diesem Plan';

  @override
  String planning_budgetNoneEstimated(String amount) {
    return 'Kein Budget festgelegt. Geschätzte Summe: $amount';
  }

  @override
  String planning_budgetNoneSpent(String amount) {
    return 'Kein Budget festgelegt. Bisher ausgegeben: $amount';
  }

  @override
  String planning_budgetOver(String amount) {
    return '$amount über dem Budget';
  }

  @override
  String planning_budgetLeft(String amount) {
    return '$amount übrig';
  }

  @override
  String planning_budgetOf(String amount) {
    return 'von $amount';
  }

  @override
  String planning_budgetEstimatedAmount(String amount) {
    return '$amount geschätzt';
  }

  @override
  String planning_budgetSpentAmount(String amount) {
    return '$amount ausgegeben';
  }

  @override
  String planning_budgetAlsoEstimated(String amounts) {
    return 'Außerdem geschätzt $amounts (nicht mitgezählt)';
  }

  @override
  String planning_budgetAlsoSpent(String amounts) {
    return 'Außerdem ausgegeben $amounts (nicht mitgezählt)';
  }

  @override
  String planning_budgetCounts(String source) {
    return 'Zählt: $source';
  }

  @override
  String get planning_budgetSet => 'Budget festlegen';

  @override
  String get planning_budgetBreakdownEmpty => 'Füge mindestens zwei Beträge hinzu, um eine Aufschlüsselung zu sehen.';

  @override
  String get planning_budgetTabBreakdown => 'Aufschlüsselung';

  @override
  String planning_budgetOnlyCurrency(String currency, String left) {
    return 'Nur Beträge in $currency werden mitgezählt. $left nicht.';
  }

  @override
  String planning_budgetAmountsJoin(String first, String second) {
    return '$first und $second';
  }

  @override
  String get planning_budgetEnterAmount => 'Gib einen Betrag ein, zum Beispiel 500';

  @override
  String planning_checklistRemoved(String item) {
    return '$item entfernt';
  }

  @override
  String get planning_checklistImportant => 'Wichtig';

  @override
  String planning_checklistAssignedTo(String name) {
    return 'Zugewiesen an $name';
  }

  @override
  String planning_checklistSemDone(String item) {
    return '$item, erledigt';
  }

  @override
  String planning_checklistSemNotDone(String item) {
    return '$item, nicht erledigt';
  }

  @override
  String planning_checklistSemPriceDone(String item, String price) {
    return '$item, $price, erledigt';
  }

  @override
  String planning_checklistSemPriceNotDone(String item, String price) {
    return '$item, $price, nicht erledigt';
  }

  @override
  String get planning_checklistMoveUp => 'Nach oben';

  @override
  String get planning_checklistMoveDown => 'Nach unten';

  @override
  String get planning_checklistReorder => 'Neu anordnen';

  @override
  String planning_checklistDue(String date) {
    return 'Fällig $date';
  }

  @override
  String get planning_checklistYourPartner => 'Dein Partner';

  @override
  String planning_checklistOfflineNotTold(String name) {
    return 'Du bist offline, deshalb wurde $name nicht benachrichtigt.';
  }

  @override
  String get planning_checklistAtTheShopButton => 'Ich bin im Laden';

  @override
  String get planning_checklistYouAtShop => 'Du bist im Laden';

  @override
  String planning_checklistPartnerAtShop(String name) {
    return '$name ist im Laden';
  }

  @override
  String planning_checklistShopSince(String time) {
    return 'seit $time';
  }

  @override
  String get planning_checklistOpenShop => 'Einkaufsansicht öffnen';

  @override
  String get planning_checklistShoppingList => 'Einkaufsliste';

  @override
  String get planning_checklistEstimatedTotal => 'Geschätzte Summe';

  @override
  String planning_checklistStillToBuy(int count) {
    return 'Noch $count zu kaufen';
  }

  @override
  String planning_checklistWithoutPrice(int count) {
    return '$count ohne Preis';
  }

  @override
  String get planning_checklistBoughtBefore => 'Schon mal gekauft';

  @override
  String planning_checklistAddAgainSem(String item) {
    return '$item wieder hinzufügen';
  }

  @override
  String get planning_checklistAddAgain => 'Wieder hinzufügen';

  @override
  String get planning_checklistShowAll => 'Alle anzeigen';

  @override
  String get planning_checklistAddItem => 'Eintrag hinzufügen';

  @override
  String get planning_checklistDefaultTitle => 'Checkliste';

  @override
  String planning_checklistDoneCount(int count) {
    return '$count erledigt';
  }

  @override
  String get planning_contactsEmpty => 'Halte hier die Menschen fest, die dieser Plan braucht, etwa die Catering-Firma oder das Hotel, damit ihr beide sie mit einem Tippen anrufen könnt.';

  @override
  String planning_contactsRemoved(String name) {
    return '$name entfernt';
  }

  @override
  String get planning_contactsRemoveFromPlan => 'Aus diesem Plan entfernen';

  @override
  String get planning_contactsOpenHint => 'Öffnet, was du mit diesem Kontakt tun kannst';

  @override
  String planning_contactsText(String name) {
    return '$name eine Nachricht senden';
  }

  @override
  String get planning_linkAdd => 'Link hinzufügen';

  @override
  String get planning_linkPlayVideo => 'Video abspielen';

  @override
  String get planning_linkOpenYoutube => 'In YouTube öffnen';

  @override
  String planning_pickListBothLoveName(String name) {
    return 'Ihr beide liebt $name';
  }

  @override
  String get planning_pickListBothLiked => 'Ihr beide mögt das';

  @override
  String get planning_pickListAlreadyOnList => 'Das steht schon auf der Liste.';

  @override
  String planning_pickListAddedToIdeas(String title) {
    return '$title zu deinen Ideen hinzugefügt';
  }

  @override
  String planning_pickListRemoved(String item) {
    return '$item entfernt';
  }

  @override
  String planning_pickListAddedBy(String name) {
    return 'Hinzugefügt von $name';
  }

  @override
  String get planning_pickListAddedByYou => 'Von dir hinzugefügt';

  @override
  String get planning_pickListPartnerChanged => 'Dein Partner hat das gerade geändert. Die Version deines Partners wird angezeigt.';

  @override
  String get planning_pickListLovedPrivate => 'Mit Herz markiert, nur du kannst das sehen';

  @override
  String get planning_pickListLikedPrivate => 'Mit „Gefällt mir“ markiert, nur du kannst das sehen';

  @override
  String planning_pickListLoveName(String name) {
    return 'Herz für $name';
  }

  @override
  String planning_pickListLikeIdea(String idea) {
    return 'Gefällt mir: $idea';
  }

  @override
  String get planning_pickListNew => 'Neu';

  @override
  String get planning_pickListDefaultTitleNames => 'Namen, die uns gefallen';

  @override
  String get planning_pickListDefaultTitleIdeas => 'Ideen';

  @override
  String get planning_pickListLoadingList => 'Liste wird geladen';

  @override
  String get planning_pickListAddNameLabel => 'Einen Namen hinzufügen';

  @override
  String get planning_pickListAddIdeaLabel => 'Idee hinzufügen';

  @override
  String get planning_pickListAddNameTooltip => 'Namen hinzufügen';

  @override
  String get planning_pickListAddIdeaTooltip => 'Idee hinzufügen';

  @override
  String get planning_pickListTemplateNoteNames => 'Herzen werden in jedem Plan hinzugefügt, nicht in der Vorlage.';

  @override
  String get planning_pickListTemplateNoteIdeas => 'Likes werden in jedem Plan hinzugefügt, nicht in der Vorlage.';

  @override
  String get planning_pickListPrivacyNames => 'Deine Herzen sind privat. Ein Name erscheint hier erst als geliebt, wenn ihr beide ihm ein Herz gebt.';

  @override
  String get planning_pickListPrivacyIdeas => 'Deine Likes sind privat. Eine Idee erscheint erst als gemocht, wenn sie euch beiden gefällt.';

  @override
  String get planning_pickListOnlyMyHearts => 'Nur meine Herzen';

  @override
  String get planning_pickListOnlyMyLikes => 'Nur meine Likes';

  @override
  String get planning_pickListSearchNames => 'Namen durchsuchen';

  @override
  String get planning_pickListSearchIdeas => 'Ideen durchsuchen';

  @override
  String planning_pickListSearchCountNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Namen',
      one: '$count Name',
    );
    return '$_temp0';
  }

  @override
  String planning_pickListSearchCountIdeas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ideen',
      one: '$count Idee',
    );
    return '$_temp0';
  }

  @override
  String get planning_pickListWriteSomething => 'Schreib etwas';

  @override
  String get planning_pickListSheetNameTitle => 'Name';

  @override
  String get planning_pickListSheetIdea => 'Idee';

  @override
  String get planning_pickListSheetNote => 'Notiz';

  @override
  String get planning_pickListSheetNoteHintNames => 'Was er bedeutet, wen er ehrt …';

  @override
  String get planning_pickListSheetNoteHintIdeas => 'Etwas, das du dir merken willst';

  @override
  String get planning_pickListSheetLink => 'Link (optional)';

  @override
  String get planning_pickListSheetLinkHint => 'instagram.com/p/…';

  @override
  String get planning_pickListSheetDelete => 'Löschen';

  @override
  String get planning_pickListSheetPlanDate => 'Dieses Date planen';

  @override
  String get planning_pickListNoteOpensHearts => 'Öffnet, wie Herzen funktionieren';

  @override
  String get planning_noteWritePlaceholder => 'Schreib etwas …';

  @override
  String get planning_noteTooLong => 'Der Text ist zu lang zum Speichern. Teile ihn auf zwei Blöcke auf.';

  @override
  String get planning_noteFormattingRemoved => 'Manche Formatierungen werden hier nicht unterstützt und wurden entfernt.';

  @override
  String get planning_noteCopied => 'Dein Text ist kopiert.';

  @override
  String get planning_tripCoverNone => 'Noch kein Titelfoto. Füge mit der Kamera eins hinzu.';

  @override
  String get planning_tripCoverOne => 'Titelfoto. Doppeltippen zum Öffnen.';

  @override
  String planning_tripCoverMany(int index, int total) {
    return 'Titelfoto $index von $total. Wische für mehr. Doppeltippen zum Öffnen.';
  }

  @override
  String get planning_tripCoverSeeOnMap => 'Auf der Karte ansehen';

  @override
  String get planning_tripCoverEdit => 'Titelbild bearbeiten';

  @override
  String get planning_tripCoverAddPhotos => 'Fotos hinzufügen';

  @override
  String get planning_tripCoverAddFromLink => 'Über einen Link hinzufügen';

  @override
  String get planning_tripCoverRemove => 'Dieses Foto entfernen';

  @override
  String get planning_wishlistGiveTitle => 'Als geschenkt markieren?';

  @override
  String planning_wishlistGiveMessage(String partner) {
    return '$partner sieht es als erhalten.';
  }

  @override
  String get planning_wishlistGiveConfirm => 'Als geschenkt markieren';

  @override
  String get planning_wishlistRemoveWishTitle => 'Diesen Wunsch entfernen?';

  @override
  String planning_wishlistRemoveWishMessage(String wish) {
    return '„$wish“ wird von der Liste entfernt.';
  }

  @override
  String get planning_wishlistRemove => 'Entfernen';

  @override
  String get planning_wishlistRemoveIdeaTitle => 'Diese Idee entfernen?';

  @override
  String planning_wishlistRemoveIdeaMessage(String idea) {
    return '„$idea“ wird aus deinen Ideen entfernt.';
  }

  @override
  String get planning_wishlistYourPartner => 'Dein Partner';

  @override
  String get planning_wishlistTitle => 'Wunschliste';

  @override
  String get planning_wishlistTemplateNote => 'Wünsche werden in jedem Plan hinzugefügt, nicht in der Vorlage.';

  @override
  String get planning_wishlistOptions => 'Wunschoptionen';

  @override
  String get planning_wishlistEdit => 'Bearbeiten';

  @override
  String get planning_wishlistNotYet => 'Noch nicht';

  @override
  String planning_wishlistNoticeGot(String who, String wish) {
    return '$who hat sich „$wish“ selbst geholt – du musst es nicht besorgen.';
  }

  @override
  String planning_wishlistNoticeRemoved(String who, String wish) {
    return '$who hat „$wish“ entfernt – es steht jetzt in deinen Ideen für $who.';
  }

  @override
  String get planning_wishlistSectionOurs => 'Unsere – zu sortieren';

  @override
  String get planning_wishlistGotIt => 'Besorgt';

  @override
  String get planning_wishlistGiven => 'Geschenkt';

  @override
  String get planning_wishlistWeGotIt => 'Haben wir';

  @override
  String get planning_wishlistMoveToMine => 'Zu meinen Wünschen verschieben';

  @override
  String planning_wishlistMoveToPartner(String partner) {
    return 'Zu den Wünschen von $partner verschieben';
  }

  @override
  String get planning_wishlistSectionMine => 'Meine Wünsche';

  @override
  String get planning_wishlistReceived => 'Erhalten';

  @override
  String get planning_wishlistIGotIt => 'Hab ich mir geholt';

  @override
  String get planning_wishlistAddWish => 'Wunsch hinzufügen';

  @override
  String planning_wishlistSectionPartner(String partner) {
    return 'Wünsche von $partner';
  }

  @override
  String planning_wishlistPartnerGotThis(String partner) {
    return '$partner hat sich das geholt';
  }

  @override
  String get planning_wishlistYouGave => 'Du hast das geschenkt';

  @override
  String get planning_wishlistGivenByPartner => 'Geschenkt';

  @override
  String get planning_wishlistYoureGetting => 'Du besorgst das';

  @override
  String get planning_wishlistIllGet => 'Das besorge ich';

  @override
  String get planning_wishlistGiftOptions => 'Geschenkoptionen';

  @override
  String get planning_wishlistNotGetting => 'Doch nicht besorgen';

  @override
  String planning_wishlistIdeasTitle(String partner) {
    return 'Ideen für $partner';
  }

  @override
  String get planning_wishlistIdeasPrivate => 'Nur du kannst das sehen.';

  @override
  String get planning_wishlistIdeaOptions => 'Ideenoptionen';

  @override
  String get planning_wishlistAddIdea => 'Idee hinzufügen';

  @override
  String planning_wishlistGiftsTotal(String partner, String amount) {
    return 'Deine Geschenke für $partner: $amount';
  }

  @override
  String get planning_wishlistDismiss => 'Schließen';

  @override
  String get planning_wishlistMostWanted => 'Am meisten gewünscht';

  @override
  String get planning_wishEditorAddWish => 'Wunsch hinzufügen';

  @override
  String get planning_wishEditorEditWish => 'Wunsch bearbeiten';

  @override
  String get planning_wishEditorChanged => 'Dieser Wunsch hat sich gerade geändert. Der neueste Stand wird angezeigt.';

  @override
  String planning_wishEditorAddIdea(String partner) {
    return 'Idee für $partner hinzufügen';
  }

  @override
  String get planning_wishEditorEditIdea => 'Idee bearbeiten';

  @override
  String get planning_wishEditorNameError => 'Gib dem Wunsch einen Namen';

  @override
  String get planning_wishEditorPriceError => 'Gib einen Preis ein, zum Beispiel 12.50';

  @override
  String get planning_wishEditorSave => 'Speichern';

  @override
  String get planning_wishEditorName => 'Name';

  @override
  String get planning_wishEditorNameHint => 'Kopfhörer, ein Wochenende weg …';

  @override
  String get planning_wishEditorLink => 'Link (optional)';

  @override
  String get planning_wishEditorLinkHint => 'shop.example/item';

  @override
  String get planning_wishEditorPrice => 'Preis (optional)';

  @override
  String get planning_wishEditorNotes => 'Größe, Farbe oder Notizen';

  @override
  String get planning_wishEditorNotesHint => 'Mittel, in Blau';

  @override
  String get planning_wishEditorMostWanted => 'Am meisten gewünscht';

  @override
  String get planning_photoVideoUnreadable => 'Das Video konnte nicht gelesen werden. Versuche ein anderes.';

  @override
  String get planning_photoVideoTooBig => 'Das Video ist zu groß. Versuche ein kürzeres.';

  @override
  String get planning_photoVideoTooLong => 'Videos dürfen bis zu 3 Minuten lang sein. Kürze es ein wenig.';

  @override
  String get planning_photoVideoTypeUnsupported => 'Dieser Videotyp kann nicht verwendet werden. Versuche einen anderen.';

  @override
  String get planning_photoVideoUnusable => 'Das Video konnte nicht verwendet werden. Versuche ein anderes.';

  @override
  String get planning_photoRejectedOne => 'Ein Foto konnte nicht verwendet werden. Versuche JPEG oder PNG.';

  @override
  String planning_photoRejectedMany(int count) {
    return '$count Fotos konnten nicht verwendet werden. Versuche JPEG oder PNG.';
  }

  @override
  String get planning_photoLinkTitle => 'Über einen Link hinzufügen';

  @override
  String get planning_photoLinkLabel => 'Webadresse';

  @override
  String get planning_photoLinkHint => 'Ein Pinterest-Pin, eine Seite oder ein Bild';

  @override
  String get planning_photoRemoveVideoTitle => 'Dieses Video entfernen?';

  @override
  String get planning_photoRemovePhotoTitle => 'Dieses Foto entfernen?';

  @override
  String get planning_photoRemoveMessage => 'Es wird für euch beide entfernt.';

  @override
  String get planning_photoRemoveConfirm => 'Entfernen';

  @override
  String get planning_photoBlockTitle => 'Fotos';

  @override
  String planning_photoSemMany(String media) {
    return '$media. Wische zum Blättern. Doppeltippen zum Öffnen.';
  }

  @override
  String planning_photoSemOne(String media) {
    return '$media. Doppeltippen zum Öffnen.';
  }

  @override
  String planning_photoAddingProgress(int n, int total) {
    return '$n von $total wird hinzugefügt';
  }

  @override
  String get planning_photoAddingVideo => 'Video wird hinzugefügt …';

  @override
  String get planning_photoGettingPicture => 'Bild wird geholt …';

  @override
  String get planning_photoAddPhotos => 'Fotos hinzufügen';

  @override
  String get planning_photoAddVideo => 'Video hinzufügen';

  @override
  String planning_photoViewerCount(int current, int total) {
    return '$current von $total';
  }

  @override
  String get planning_photoRemoveVideoTip => 'Video entfernen';

  @override
  String get planning_photoRemovePhotoTip => 'Foto entfernen';

  @override
  String planning_photoCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos',
      one: '$count Foto',
    );
    return '$_temp0';
  }

  @override
  String planning_photoCountVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Videos',
      one: '$count Video',
    );
    return '$_temp0';
  }

  @override
  String planning_photoCountBoth(String photos, String videos) {
    return '$photos und $videos';
  }

  @override
  String get planning_photoLinkLimit => 'Hier passen bis zu 10 Fotos. Entferne eins, um ein weiteres hinzuzufügen.';

  @override
  String get planning_photoLinkRateLimited => 'Zu viele Links auf einmal. Versuche es in einer Minute noch einmal.';

  @override
  String get planning_photoLinkTooBig => 'Das Bild ist zu groß. Versuche ein kleineres.';

  @override
  String get planning_photoLinkBlockRemoved => 'Dieser Fotoblock wurde entfernt.';

  @override
  String get planning_photoLinkStillWorking => 'Wird noch geholt. Es erscheint hier, wenn es klappt.';

  @override
  String get planning_photoLinkNoImage => 'Unter diesem Link wurde kein Bild gefunden. Versuche die eigene Adresse des Bildes.';

  @override
  String get planning_photoLinkFailed => 'Das Foto konnte gerade nicht hinzugefügt werden. Versuche es gleich noch einmal.';

  @override
  String get planning_dateIdeaSection_outdoors => 'Draußen & Natur';

  @override
  String get planning_dateIdeaSection_active => 'Aktiv & sportlich';

  @override
  String get planning_dateIdeaSection_games => 'Spiele & Spaß';

  @override
  String get planning_dateIdeaSection_home => 'Gemütlich zu Hause';

  @override
  String get planning_dateIdeaSection_creative => 'Kreativ';

  @override
  String get planning_dateIdeaSection_food => 'Essen & Trinken';

  @override
  String get planning_dateIdeaSection_culture => 'Kultur & Lernen';

  @override
  String get planning_dateIdeaSection_relax => 'Entspannen & Verwöhnen';

  @override
  String get planning_dateIdeaSection_adventure => 'Abenteuer & Ausflüge';

  @override
  String get planning_dateIdeaFilter_free => 'Kostenlos';

  @override
  String get planning_dateIdeaFilter_atHome => 'Zu Hause';

  @override
  String get planning_dateIdeaFilter_daytime => 'Tagsüber';

  @override
  String get planning_dateIdeaFilter_evening => 'Abends';

  @override
  String get planning_dateIdeaFilter_rainyDay => 'Regentag';

  @override
  String get planning_recentLoadingMore => 'Mehr wird geladen';

  @override
  String get planning_shopNew => 'Neu';

  @override
  String get planning_shopLoadingList => 'Liste wird geladen';

  @override
  String get planning_shopTitleFallback => 'Einkaufsliste';

  @override
  String get planning_shopAllTicked => 'Alles ist abgehakt.';

  @override
  String get planning_shopAddItem => 'Eintrag hinzufügen';

  @override
  String get planning_shopAddItemHint => 'Milch';

  @override
  String planning_shopEstimatedTotal(String amount) {
    return 'Geschätzte Summe $amount';
  }

  @override
  String get planning_shopDone => 'Einkauf fertig';

  @override
  String get planning_shopNothingLogged => 'Es wurde nichts eingetragen. Versuche es noch einmal.';

  @override
  String planning_shopLogged(String amount, String plan) {
    return '$amount in $plan eingetragen';
  }

  @override
  String get planning_shopThisPlan => 'diesem Plan';

  @override
  String get planning_shopOffline => 'Du bist offline. Der Einkauf bleibt offen, bis du wieder verbunden bist.';
}
