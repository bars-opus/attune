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
