// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Nano Embryo';

  @override
  String get appDescription => 'La tua app innovativa';

  @override
  String get commonContinue => 'Continua';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonLogin => 'Accedi';

  @override
  String get commonLogout => 'Esci';

  @override
  String get commonDone => 'Fatto';

  @override
  String get commonRetry => 'Riprova';

  @override
  String get commonAccept => 'Accetta';

  @override
  String get commonReject => 'Rifiuta';

  @override
  String get introGetStarted => 'Inizia';

  @override
  String get actionsBlock => 'Blocca utente';

  @override
  String get actionsReport => 'Segnala utente';

  @override
  String get actionsSend => 'Invia alla chat';

  @override
  String get actionsShare => 'Condividi';

  @override
  String get actionsCopy => 'Copia link';

  @override
  String get appInfoVersion => 'Versione';

  @override
  String get appInfoSupportEmail => 'Email di Supporto';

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
    return 'Benvenuto su $appName';
  }

  @override
  String get introFeature1Title => 'Vedi il Tuo Progresso';

  @override
  String get introFeature1Description => 'Traccia le tue pietre miliari di sviluppo con analisi dettagliate e approfondimenti';

  @override
  String get introFeature2Title => 'Esplora i Modelli';

  @override
  String get introFeature2Description => 'Scopri componenti e schermate pre-costruiti per uno sviluppo rapido';

  @override
  String get introFeature3Title => 'Inizia Rapidamente';

  @override
  String get introFeature3Description => 'Avvia il tuo progetto con configurazione zero e best practice';

  @override
  String get appleSignIn => 'Accedi con Apple';

  @override
  String get googleSignIn => 'Accedi con Google';

  @override
  String get appleRegister => 'Registrati con Apple';

  @override
  String get googleRegister => 'Registrati con Google';

  @override
  String get emailAndPassword => 'Inserisci email e password';

  @override
  String get signInTitle => 'Accedi';

  @override
  String get createAccount => 'Crea account';

  @override
  String get legalConsentPart1 => 'Si prega di leggere i ';

  @override
  String get legalConsentPart2 => 'termini e condizioni';

  @override
  String legalConsentPart3(String appName) {
    return ' e altri documenti legali che disciplinano il tuo utilizzo di $appName.';
  }

  @override
  String get emailTitle => 'Email';

  @override
  String get passwordTitle => 'Password';

  @override
  String get loginEmailLabel => 'Indirizzo email';

  @override
  String get loginEmailHint => 'Inserisci la tua email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordHint => 'Inserisci la tua password';

  @override
  String get loginForgotPasswordPart1 => 'Hai dimenticato la tua password? ';

  @override
  String get loginForgotPasswordPart2 => 'Tocca qui';

  @override
  String get loginForgotPasswordPart3 => ' per reimpostare la tua password?';

  @override
  String get commonConfirmPasswordLabel => 'Conferma password';

  @override
  String get commonConfirmPasswordHint => 'Conferma la tua password';

  @override
  String get commonPasswordsDoNotMatch => 'Le password non coincidono';

  @override
  String get commonPasswordConfirmRequired => 'Conferma la tua password';

  @override
  String commonFieldIsValid(String field) {
    return '$field è valido';
  }

  @override
  String get commonPleaseWait => 'Attendi il completamento dell\'operazione corrente';

  @override
  String get commonUnexpectedError => 'Si è verificato un errore imprevisto. Per favore riprova.';

  @override
  String get commonSomethingWentWrong => 'Qualcosa è andato storto. Per favore riprova.';

  @override
  String get commonEnterEmailAndRetry => 'Inserisci il tuo indirizzo email e riprova';

  @override
  String get commonLearnMore => 'Scopri di più';

  @override
  String get authSignUpVerificationSent => 'Email di verifica inviata! Controlla la tua posta in arrivo.';

  @override
  String authSignUpFailed(String error) {
    return 'Registrazione fallita: $error';
  }

  @override
  String get authForgotPasswordTitle => 'Password dimenticata?';

  @override
  String get authForgotPasswordSubtitle => 'Inserisci la tua email e ti invieremo un collegamento per ripristinare la tua password.';

  @override
  String get authSendResetLink => 'Invia link di ripristino';

  @override
  String get authBackToSignIn => 'Torna all\'accesso';

  @override
  String get authUsernameScreenTitle => 'Scegli il tuo nome utente';

  @override
  String get authUsernameScreenSubtitle => 'Così è come ti vedono gli altri. Puoi cambiarlo in seguito.';

  @override
  String get authUsernameLabel => 'Nome utente';

  @override
  String get authUsernameHint => 'Inserisci un nome utente';

  @override
  String authUsernameMinLength(int min) {
    return 'Il nome utente deve contenere almeno $min caratteri';
  }

  @override
  String authUsernameMaxLength(int max) {
    return 'Il nome utente deve contenere al massimo $max caratteri';
  }

  @override
  String get authUsernameFormatError => 'Sono consentiti solo lettere, numeri e trattini bassi';

  @override
  String get authUsernameTaken => 'Questo nome utente è già stato preso';

  @override
  String get authUsernameCheckError => 'Impossibile controllare la disponibilità. Per favore riprova.';

  @override
  String get authUsernameSaveError => 'Impossibile salvare il tuo nome utente. Per favore riprova.';

  @override
  String get authUsernameSavedSuccess => 'Nome utente salvato con successo!';

  @override
  String get authUpdatePasswordTitle => 'Crea una nuova password';

  @override
  String get authUpdatePasswordButton => 'Aggiorna password';

  @override
  String get authUpdatePasswordSuccess => 'Password aggiornata con successo. Per favore accedi di nuovo.';

  @override
  String get authPasswordResetSentTitle => 'Controlla la tua email';

  @override
  String get authPasswordResetSentBody => 'Abbiamo inviato un collegamento di ripristino password a';

  @override
  String get authPasswordResetSentNote => 'Tocca il collegamento nell\'email per impostare una nuova password. Il collegamento scade in 1 ora.';

  @override
  String get authGuestHello => 'Ciao!';

  @override
  String authGuestOverview(String appName) {
    return 'Stai navigando $appName come ospite. Accedi con il tuo numero di telefono per iniziare il vostro spazio condiviso con il tuo partner – bastano pochi secondi.';
  }

  @override
  String authIntroTitle(String appName) {
    return 'Benvenuto in\n$appName';
  }

  @override
  String get authIntroSubtitle => 'Benvenuto sulla piattaforma che abbiamo creato per te. Divertiti – il meglio ti aspetta.';

  @override
  String get authReadLegalities => 'Leggi le informazioni legali';

  @override
  String get authPasswordRequired => 'Per favore inserisci la tua password';

  @override
  String get authCreatingAccount => 'Creazione dell\'account in corso...';

  @override
  String get authAccountCreatedSuccess => 'Account creato con successo!';

  @override
  String get authCheckEmailToConfirm => 'Controlla la tua email per confermare il tuo account';

  @override
  String get authSigningInWithGoogle => 'Accesso con Google...';

  @override
  String authGoogleSignInFailed(String error) {
    return 'Accesso Google non riuscito: $error';
  }

  @override
  String get authAuthenticatingWithApple => 'Autenticazione con Apple...';

  @override
  String authAppleSignInFailed(String error) {
    return 'Accesso Apple non riuscito: $error';
  }

  @override
  String get authSendingResetEmail => 'Invio dell\'email di ripristino...';

  @override
  String get authResetEmailSent => 'Email di ripristino inviata. Controlla la tua posta in arrivo.';

  @override
  String authPasswordResetFailed(String error) {
    return 'Ripristino password non riuscito: $error';
  }

  @override
  String get authVerifyEmailTitle => 'Controlla la tua email';

  @override
  String get authVerifyEmailSubtitle => 'Abbiamo inviato un collegamento di conferma a';

  @override
  String get authVerifyEmailNote => 'Tocca il collegamento nell\'email per verificare il tuo account e continuare.';

  @override
  String get authConfirmationResent => 'Email di conferma reinviata. Controlla la tua posta in arrivo.';

  @override
  String get authResendFailed => 'Impossibile inviare l\'email. Per favore riprova.';

  @override
  String get authResendEmailButton => 'Reinvia email di conferma';

  @override
  String authResendEmailCooldown(int seconds) {
    return 'Reinvia email (${seconds}s)';
  }

  @override
  String get currencySelectorPlaceholder => 'Seleziona valuta';

  @override
  String get currencySelectorNoSelected => 'Nessuna valuta selezionata';

  @override
  String get currencySelectorTitle => 'Seleziona valuta';

  @override
  String get currencySelectorSearchHint => 'Cerca per valuta, codice o bandiera...';

  @override
  String get currencySelectorNoResults => 'Nessuna valuta trovata';

  @override
  String get discoverScreenTitle => 'Scopri';

  @override
  String get discoverSearchHint => 'Cerca...';

  @override
  String get discoverAllShopsRegion => 'Tutti i negozi nella tua regione';

  @override
  String get discoverAllFreelancers => 'Tutti i freelance vicino a te';

  @override
  String get discoverMarketplaceTitle => 'Mercato';

  @override
  String get discoverMarketplaceSubtitle => 'Acquista prodotti di bellezza con consegna alla ricezione';

  @override
  String get discoverBrowseProducts => 'Sfoglia prodotti';

  @override
  String get discoverMyOrders => 'I miei ordini';

  @override
  String get discoverCartTooltip => 'Carrello';

  @override
  String get homeScheduleTabLabel => 'Calendario';

  @override
  String get homeDashboardTabLabel => 'Pannello di controllo';

  @override
  String get homeMapTabLabel => 'Mappa';

  @override
  String get validationRequired => 'Questo campo è obbligatorio';

  @override
  String get validationEmailInvalid => 'Inserisci un indirizzo email valido';

  @override
  String validationPasswordLength(int minLength) {
    return 'La password deve contenere almeno $minLength caratteri';
  }

  @override
  String get validationPasswordUppercase => 'La password deve includere almeno una lettera maiuscola';

  @override
  String get loggingInIndicatorText => 'Accesso in corso...';

  @override
  String get loginSuccessful => 'Accesso riuscito!\nBentornato';

  @override
  String get errorLoginFailed => 'Accesso fallito. Controlla le tue credenziali';

  @override
  String get errorNetwork => 'Errore di rete. Controlla la tua connessione';

  @override
  String get homeTitle => 'Home';

  @override
  String get profileTitle => 'Profilo';

  @override
  String get chatTitle => 'Chat';

  @override
  String get editProfileNameFieldTitle => 'Nome';

  @override
  String get editProfileNameFieldLabel => 'Nome completo';

  @override
  String get editProfileUserFieldNameTitle => 'Nome utente';

  @override
  String get editProfileUsernameFieldLabel => '@nomeutente';

  @override
  String get editProfileBioFieldTitle => 'Biografia';

  @override
  String get editProfileBioFieldLabel => 'Raccontaci di te';

  @override
  String get editProfileScreenTitle => 'Modifica profilo';

  @override
  String get editProfileSettingTitle => 'Impostazioni account';

  @override
  String get editProfileSettingSubtitle => 'Gestisci il tuo account';

  @override
  String get editProfileScreenEditShopTitle => 'Modifica Negozio';

  @override
  String get editProfileScreenEditShopSubtitle => 'Modifica le informazioni del tuo negozio';

  @override
  String get languageScreenSubtitle => 'Scegli la tua lingua preferita per l\'interfaccia dell\'app. Questo non influirà sulle impostazioni del tuo dispositivo.';

  @override
  String get languageScreeUseDeviceLang => 'Usa la lingua del dispositivo.';

  @override
  String get languageScreeUseDeviceLangNote => 'Questo verrà reimpostato per corrispondere alla lingua del sistema del tuo dispositivo.';

  @override
  String get settingsScreenTitle => 'Impostazioni';

  @override
  String get accountSectionTitle => 'Account';

  @override
  String get accountSectionSubtitle => '';

  @override
  String get profileItemTitle => 'Profilo';

  @override
  String get profileItemSubtitle => 'Gestisci i tuoi dati personali';

  @override
  String get locationItemTitle => 'Cambia Posizione';

  @override
  String get locationItemSubtitle => 'Cambia la tua città attuale';

  @override
  String get saveItemTitle => 'Contenuti Salvati';

  @override
  String get saveItemSubtitle => 'Contenuti che hai salvato';

  @override
  String get notificationsItemTitle => 'Notifiche';

  @override
  String get notificationsItemSubtitle => 'Notifiche della chat e anteprime';

  @override
  String get mutedItemTitle => 'Account Silenziati';

  @override
  String get mutedItemSubtitle => 'Account anonimi di Opinions che hai silenziato';

  @override
  String get qrCodeItemTitle => 'Condividi Codice QR';

  @override
  String get qrCodeItemSubtitle => 'Condividi il tuo codice QR dell\'account';

  @override
  String get shareProfileItemTitle => 'Condividi Profilo';

  @override
  String get shareProfileItemSubtitle => 'Condividi il tuo profilo con gli amici';

  @override
  String get appSettingsSectionTitle => 'Impostazioni App';

  @override
  String get appSettingsSectionSubtitle => 'Personalizza la tua esperienza';

  @override
  String get themeItemTitle => 'Tema';

  @override
  String get themeItemSubtitle => 'Chiaro, Scuro o Sistema';

  @override
  String get languageItemTitle => 'Lingua';

  @override
  String get languageItemSubtitle => 'Cambia la lingua dell\'app';

  @override
  String get biometricItemTitle => 'Accesso Biometrico';

  @override
  String get biometricItemSubtitle => 'Usa Face ID o Touch ID';

  @override
  String get supportSectionTitle => 'Supporto';

  @override
  String get supportSectionSubtitle => '';

  @override
  String get guideItemTitle => 'Guida Utente';

  @override
  String get guideItemSubtitle => 'Documentazione e tutorial';

  @override
  String get helpItemTitle => 'Aiuto';

  @override
  String get helpItemSubtitle => 'Risposte e contatti';

  @override
  String get feedbackItemTitle => 'Invia Feedback';

  @override
  String get feedbackItemSubtitle => 'Condividi i tuoi pensieri';

  @override
  String get rateItemTitle => 'Valuta l\'App';

  @override
  String get rateItemSubtitle => 'Lascia una recensione';

  @override
  String appInfoItemTitle(String appName) {
    return 'Informazioni su $appName';
  }

  @override
  String get appInfoItemSubtitle => 'Version, links and licences';

  @override
  String get legalSectionTitle => 'Legale';

  @override
  String get legalSectionSubtitle => '';

  @override
  String get termsItemTitle => 'Termini, Privacy e Politiche';

  @override
  String get termsItemSubtitle => 'Leggi i nostri termini';

  @override
  String get licensesItemTitle => 'Licenze Open Source';

  @override
  String get licensesItemSubtitle => 'Librerie e licenze di terze parti';

  @override
  String get accountActionsSectionTitle => 'Azioni Account';

  @override
  String get accountActionsSectionSubtitle => '';

  @override
  String get deactivateItemTitle => 'Disattiva';

  @override
  String get deactivateItemSubtitle => 'Disattiva il tuo account';

  @override
  String get deleteItemTitle => 'Elimina Account';

  @override
  String get deleteItemSubtitle => 'Rimuovi permanentemente il tuo account';

  @override
  String get logoutItemTitle => 'Esci';

  @override
  String get logoutItemSubtitle => 'Esci dal tuo account';

  @override
  String get logoutFailed => 'Couldn\'t sign you out. Check your connection and try again.';

  @override
  String get loadingDefaultMessage => 'Caricamento...';

  @override
  String get emptyStateNoDataTitle => 'Ancora niente qui';

  @override
  String get emptyStateNoDataSubtitle => 'Quando ci sarà qualcosa da mostrare, apparirà qui.';

  @override
  String get emptyStateNoResultsTitle => 'Nessuna corrispondenza';

  @override
  String get emptyStateNoResultsSubtitle => 'Prova con un\'altra parola o un altro filtro.';

  @override
  String get emptyStateNoInternetTitle => 'Sei offline';

  @override
  String get emptyStateNoInternetSubtitle => 'Controlla la tua connessione e riprova.';

  @override
  String get emptyStateNoMessagesTitle => 'Ancora nessun messaggio';

  @override
  String get emptyStateNoMessagesSubtitle => 'Saluta per iniziare la vostra conversazione.';

  @override
  String get emptyStateRefresh => 'Aggiorna';

  @override
  String get emptyStateClearFilters => 'Cancella filtri';

  @override
  String get emptyStateRetry => 'Riprova';

  @override
  String get emptyStateStartChat => 'Saluta';

  @override
  String get errorNetworkTitle => 'Errore di connessione';

  @override
  String get errorNetworkSubtitle => 'Impossibile connettersi al server. Controlla la tua connessione internet.';

  @override
  String get errorServerTitle => 'Errore del server';

  @override
  String get errorServerSubtitle => 'Qualcosa è andato storto dalla nostra parte. Per favore, riprova più tardi.';

  @override
  String get errorClientTitle => 'Errore della richiesta';

  @override
  String get errorClientSubtitle => 'C\'è stato un problema con la tua richiesta. Per favore, controlla e riprova.';

  @override
  String get errorParsingTitle => 'Errore dati';

  @override
  String errorParsingSubtitle(String dataType) {
    return 'Impossibile elaborare il/la $dataType. Potrebbe essere un problema temporaneo.';
  }

  @override
  String get errorPermissionTitle => 'Accesso negato';

  @override
  String errorPermissionSubtitle(String dataType) {
    return 'Non hai il permesso di accedere a questo/questa $dataType.';
  }

  @override
  String get errorGenericTitle => 'Qualcosa è andato storto';

  @override
  String errorGenericSubtitle(String dataType) {
    return 'Si è verificato un errore imprevisto durante il caricamento di $dataType. Per favore, riprova.';
  }

  @override
  String get errorRetry => 'Riprova';

  @override
  String get errorCheckSettings => 'Controlla impostazioni';

  @override
  String get errorReport => 'Segnala problema';

  @override
  String get errorGoBack => 'Indietro';

  @override
  String get errorRefresh => 'Aggiorna';

  @override
  String get errorRequestAccess => 'Richiedi accesso';

  @override
  String get errorContactSupport => 'Contatta supporto';

  @override
  String get privacyPolicyTitle => 'Informativa sulla Privacy';

  @override
  String privacyPolicyContent(String appName) {
    return 'Questa Informativa sulla Privacy spiega come Bars Opus, Ltd. (\"noi\", \"nostro\") raccoglie, utilizza e protegge le tue informazioni quando utilizzi $appName.\n\nRaccogliamo le informazioni che fornisci direttamente, come quando crei un account, completi il tuo profilo o contatti il supporto. Raccogliamo automaticamente alcune informazioni sul tuo dispositivo e su come utilizzi $appName. Utilizziamo cookie e tecnologie di tracciamento simili per tracciare l\'attività e conservare determinate informazioni.\n\nUtilizziamo le informazioni che raccogliamo per fornire, mantenere e migliorare $appName. Possiamo condividere le tue informazioni con fornitori di servizi di terze parti che svolgono servizi per nostro conto. Possiamo divulgare le tue informazioni se richiesto dalla legge o per proteggere i nostri diritti e la nostra sicurezza.\n\nHai il diritto di accedere, correggere o cancellare le tue informazioni personali. Implementiamo misure tecniche e organizzative appropriate per proteggere le tue informazioni. Possiamo aggiornare questa Informativa sulla Privacy di volta in volta. Ti informeremo di eventuali modifiche.';
  }

  @override
  String privacyPolicyFooter(String appName, DateTime currentDate) {
    final intl.DateFormat currentDateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String currentDateString = currentDateDateFormat.format(currentDate);

    return 'Informativa sulla Privacy di $appName - Ultimo aggiornamento: $currentDateString';
  }

  @override
  String get termsTitle => 'Termini di Servizio';

  @override
  String get childSafetyTitle => 'Child Safety Standards';

  @override
  String termsContent(String appName, String supportEmail) {
    return 'Questi Termini di Servizio (\"Termini\") disciplinano il tuo accesso e utilizzo di $appName. Accedendo o utilizzando $appName, accetti di essere vincolato da questi Termini.\n\nDevi avere almeno 13 anni per utilizzare $appName. Sei responsabile della protezione delle tue credenziali dell\'account e di tutte le attività sotto il tuo account. Non puoi utilizzare $appName per scopi illegali o non autorizzati.\n\nCi riserviamo il diritto di modificare, sospendere o interrompere $appName in qualsiasi momento. Tutti i contenuti inclusi in $appName sono di proprietà di Bars Opus, Ltd. o dei suoi licenzianti.\n\nPossiamo terminare o sospendere il tuo accesso a $appName immediatamente se violi questi Termini. Questi Termini saranno regolati e interpretati in conformità con le leggi dell\'Inghilterra e del Galles.\n\nPer qualsiasi domanda su questi Termini, contattaci a $supportEmail.';
  }

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get dashboardSubtitle => 'Gestisci le attività del tuo negozio in modo efficiente';

  @override
  String get dashboardSectionTitle => 'Dashboard';

  @override
  String get dashboardSectionSubtitle => 'Panoramica delle prestazioni e delle metriche chiave del tuo negozio';

  @override
  String get dashboardPayoutTitle => 'Richiedi Pagamento';

  @override
  String get dashboardPayoutContent => 'I proprietari di negozi possono richiedere pagamenti settimanali. Naviga alla sezione Guadagni, rivedi il tuo saldo e invia una richiesta di pagamento. I fondi vengono generalmente elaborati entro 3-5 giorni lavorativi.';

  @override
  String get dashboardAnalyticsTitle => 'Dashboard Analitica';

  @override
  String get dashboardAnalyticsContent => 'Traccia le prestazioni del tuo negozio con analisi in tempo reale. Monitora le tendenze delle vendite, l\'impegno dei clienti e i livelli di inventario tramite grafici interattivi e report.';

  @override
  String get dashboardScreenshotTitle => 'Panoramica Dashboard';

  @override
  String get dashboardScreenshotContent => 'La dashboard principale fornisce una visione completa delle metriche chiave del tuo negozio, delle attività recenti e di un accesso rapido alle funzionalità essenziali.';

  @override
  String get categoryFeatures => 'Caratteristiche';

  @override
  String get categoryDashboard => 'Dashboard';

  @override
  String get faqDashboard1Question => 'Quando posso richiedere un pagamento?';

  @override
  String get faqDashboard1Answer => 'Puoi richiedere il tuo pagamento una volta alla settimana, ogni sabato. Il taglio settimanale è venerdì alle 23:59. I pagamenti vengono elaborati entro 3-5 giorni lavorativi.';

  @override
  String get faqDashboard2Question => 'Dove posso richiedere il mio pagamento?';

  @override
  String get faqDashboard2Answer => 'Naviga nella tua dashboard e fai clic sulla sezione \'Guadagni\'. Da lì vedrai il tuo saldo attuale e un pulsante \'Richiedi Pagamento\'. Segui le istruzioni per completare la tua richiesta.';

  @override
  String get profileScreenCantChatWithYourself => 'Non puoi chattare con te stesso';

  @override
  String get profileScreenStartingConversation => 'Avvio della conversazione...';

  @override
  String get profileScreenNoActiveSession => 'Nessuna sessione attiva — accedi di nuovo.';

  @override
  String get profileScreenSignInToChatMessage => 'Devi accedere per inviare un messaggio';

  @override
  String get profileScreenFollowFeatureComingSoon => 'La funzione di follow arriva presto';

  @override
  String get profileScreenEnterBioPlaceholder => 'Inserisci una biografia in modo che le persone ti conoscano';

  @override
  String get profileScreenNoBioYet => 'Nessuna biografia ancora';

  @override
  String get profileScreenErrorLoadingProfileBody => 'Impossibile caricare il profilo. Controlla la tua connessione Internet e riprova.';

  @override
  String get profileScreenLoadingNotifications => 'Caricamento...';

  @override
  String get profileHeaderBookingsStatLabel => 'Prenotazioni';

  @override
  String get profileHeaderOrdersStatLabel => 'Ordini';

  @override
  String get profileHeaderEditProfileButton => 'Modifica profilo';

  @override
  String get profileHeaderMessageButton => 'Messaggio';

  @override
  String get editableProfileAvatarTakePhoto => 'Scatta una foto';

  @override
  String get editableProfileAvatarChooseGallery => 'Scegli dalla galleria';

  @override
  String get editProfileScreenAccountTypeLabel => 'Tipo di account';

  @override
  String get editProfileScreenAccountTypeSubtitle => 'Seleziona come desideri utilizzare questa app. Questo determina quali funzionalità sono disponibili per te.';

  @override
  String get editProfileScreenUpdatingAccountType => 'Aggiornamento del tipo di account...';

  @override
  String get editProfileScreenPleaseLogIn => 'Accedi per favore';

  @override
  String get editProfileScreenNameLabel => 'Nome';

  @override
  String get editProfileScreenNameHint => 'Inserisci il tuo nome';

  @override
  String get editProfileScreenUsernameLabel => 'Nome utente';

  @override
  String get editProfileScreenUsernameHint => 'Inserisci il nome utente';

  @override
  String get editProfileScreenBioLabel => 'Biografia';

  @override
  String get editProfileScreenBioHint => 'Raccontaci qualcosa su di te';

  @override
  String get editProfileScreenEditWorkProfileTitle => 'Modifica profilo di lavoro';

  @override
  String get profileTabsAppointments => 'Appuntamenti';

  @override
  String get profileTabsBuys => 'Acquisti';

  @override
  String get profileTabsSaves => 'Salvataggi';

  @override
  String get searchScreenSearchHint => 'Cerca negozi, professionisti, prodotti...';

  @override
  String get searchScreenNoResultsFound => 'Nessun risultato trovato';

  @override
  String searchScreenNoResultsCategory(String category) {
    return 'Nessun $category trovato';
  }

  @override
  String searchScreenSearchedFor(String query) {
    return 'Ricercato: \"$query\"';
  }

  @override
  String get searchScreenSomethingWentWrong => 'Qualcosa è andato storto';

  @override
  String get searchAppBarSearchHint => 'Cerca...';

  @override
  String get searchSuggestionsHint => 'Cerca negozi, professionisti di servizi a domicilio o prodotti per capelli da acquistare';

  @override
  String get searchSuggestionsRecentSearches => 'Ricerche recenti';

  @override
  String get searchSuggestionsClearAll => 'Cancella tutto';

  @override
  String get searchEmptyStateNoResults => 'Nessun risultato trovato';

  @override
  String searchEmptyStateCouldNotFind(String query) {
    return 'Non abbiamo trovato nulla per \"$query\"';
  }

  @override
  String get searchEmptyStateTryThese => 'Prova questi:';

  @override
  String get searchResultsShopsHeader => 'Negozi';

  @override
  String get searchResultsSeeAll => 'Vedi tutto';

  @override
  String searchResultsTitle(String category) {
    return 'Risultati di $category';
  }

  @override
  String searchResultsSearchingFor(String query) {
    return 'Ricerca di \"$query\"';
  }

  @override
  String get searchResultsTryDifferent => 'Prova parole chiave diverse o rimuovi i filtri';

  @override
  String get searchResultsSomethingWentWrong => 'Qualcosa è andato storto';

  @override
  String nearYouShopsTitle(int km) {
    return 'Vicino a te\nentro ${km}km';
  }

  @override
  String nearYouShopsBody(int km) {
    return 'Negozi situati entro $km km dalla tua posizione attuale, mostrati dal più vicino al più lontano. Semplicemente imposta la tua posizione una volta, e ti mostreremo cosa c\'è vicino—sia che tu sia a casa, al lavoro o che stia esplorando un nuovo quartiere. Utile per prenotazioni last-minute o quando preferisci camminare.';
  }

  @override
  String get nearYouShopsEmptyNoFilter => 'Nessun negozio trovato nelle vicinanze';

  @override
  String nearYouShopsEmptyWithFilter(String luxury) {
    return 'Nessun negozio $luxury trovato nelle vicinanze';
  }

  @override
  String nearYouShopsEmptySubtitle(String location) {
    return 'I negozi a $location verranno mostrati qui una volta che saranno disponibili';
  }

  @override
  String get premiumShopsScreenTitle => 'Negozi Premium';

  @override
  String get premiumShopsEmpty => 'Nessun negozio premium trovato';

  @override
  String get premiumShopsHorizontalTitle => 'Negozi premium\nper look premium';

  @override
  String get premiumShopsHorizontalBody => 'Saloni e spa di lusso selezionati che offrono esperienze lussuose. Questi negozi sono classificati come Lusso o Ultra-Lusso in base ai loro servizi, prezzi e recensioni dei clienti. Perfetto quando cerchi quel tocco extra di eleganza.';

  @override
  String get premiumShopsHorizontalEmptyNoFilter => 'Nessun negozio premium disponibile';

  @override
  String premiumShopsHorizontalEmptyWithFilter(String luxury) {
    return 'Nessun negozio premium $luxury disponibile';
  }

  @override
  String get premiumShopsHorizontalEmptySubtitle => 'I negozi verranno mostrati qui una volta disponibili';

  @override
  String get topRatedShopsHorizontalTitle => 'Meglio valutati';

  @override
  String topRatedShopsHorizontalTitleWithLocation(String location) {
    return 'Meglio valutati \na $location';
  }

  @override
  String get topRatedShopsHorizontalBody => 'Negozi con le valutazioni più alte dei clienti (4,5+ stelle) e molte recensioni. Questi sono i preferiti della nostra comunità—costantemente elogiati per qualità, servizio e professionalità. Un ottimo punto di partenza se cerchi opzioni affidabili e approvate dalla folla.';

  @override
  String get topRatedShopsHorizontalEmptyNoFilter => 'Nessun negozio meglio valutato disponibile';

  @override
  String topRatedShopsHorizontalEmptyWithFilter(String luxury) {
    return 'Nessun negozio premium $luxury disponibile';
  }

  @override
  String get topRatedShopsHorizontalEmptySubtitle => 'I negozi verranno mostrati qui una volta disponibili';

  @override
  String get topRatedShopsScreenTitle => 'Negozi Meglio Valutati';

  @override
  String get topRatedShopsEmpty => 'Nessun negozio meglio valutato trovato';

  @override
  String get nearYouFreelancersScreenTitle => 'Freelancer vicino a te';

  @override
  String get nearYouFreelancersEmpty => 'Nessun freelancer trovato nelle vicinanze';

  @override
  String get nearYouFreelancersEmptySubtitle => 'Prova ad espandere la tua area di ricerca o cambia posizione';

  @override
  String get topRatedFreelancersScreenTitle => 'Freelancer meglio valutati';

  @override
  String get topRatedFreelancersEmpty => 'Nessun freelancer meglio valutato trovato';

  @override
  String get topRatedFreelancersEmptySubtitle => 'Prova ad adattare la tua area di ricerca';

  @override
  String topRatedFreelancersHorizontalTitle(String location) {
    return 'Meglio valutati \na $location';
  }

  @override
  String get topRatedFreelancersHorizontalBody => 'Professionisti di alto livello selezionati che offrono esperienze lussuose. Questi freelancer sono classificati come meglio valutati in base alla qualità del loro lavoro, prezzi e recensioni dei clienti. Perfetto per quel tocco extra di eccellenza.';

  @override
  String nearYouFreelancersHorizontalTitle(String location) {
    return 'Freelancer Vicino a Te a $location';
  }

  @override
  String get nearYouFreelancersHorizontalBody => 'Professionisti qualificati ubicati vicino a te. Questi freelancer sono disponibili per prenotazioni rapide e offrono servizio locale conveniente. Perfetto quando cerchi affidabilità e prossimità.';

  @override
  String get nearYouFreelancersHorizontalEmpty => 'Nessun freelancer meglio valutato disponibile';

  @override
  String get nearYouFreelancersHorizontalEmptySubtitle => 'I freelancer verranno mostrati qui una volta disponibili';

  @override
  String get shopNoLocationSetTitle => 'Imposta la tua posizione per scoprire';

  @override
  String get shopNoLocationSetContent => 'Imposta la tua posizione per scoprire negozi premium e ben valutati vicino a te.';

  @override
  String get providerTypeShops => 'Negozi';

  @override
  String get providerTypeFreelancers => 'Freelancer';

  @override
  String get providerTypeBuy => 'Acquista';

  @override
  String get luxuryLevelChipsAll => 'Tutti';

  @override
  String get searchRadiusSliderTitle => 'Raggio di esplorazione';

  @override
  String searchRadiusSliderSubtitle(int km) {
    return 'Visualizzazione risultati entro ${km}km dalla tua posizione';
  }

  @override
  String validationPasswordMaxLength(int max) {
    return 'La password non deve superare $max caratteri';
  }

  @override
  String get validationPasswordRepeatingChars => 'La password contiene troppi caratteri ripetuti';

  @override
  String get validationPasswordSequential => 'La password contiene caratteri sequenziali';

  @override
  String validationPhoneDigits(int digits) {
    return 'Il numero di telefono deve contenere $digits cifre';
  }

  @override
  String get validationPhoneUK => 'Numero di telefono britannico non valido';

  @override
  String validationUrlScheme(String schemes) {
    return 'L\'URL deve iniziare con $schemes';
  }

  @override
  String get validationUrlDomain => 'Nome di dominio non valido';

  @override
  String get validationUrlPublicAddress => 'L\'URL deve puntare a un indirizzo pubblico';

  @override
  String validationNameMaxLength(String field, int max) {
    return '$field non deve superare $max caratteri';
  }

  @override
  String validationNameConsecutiveChars(String field) {
    return '$field non può contenere trattini o spazi consecutivi';
  }

  @override
  String get validationCreditCardFormat => 'Per favore inserisci un numero di carta di credito valido';

  @override
  String get validationCreditCardInvalid => 'Numero di carta di credito non valido';

  @override
  String get validationDatePastNotAllowed => 'La data non può essere nel passato';

  @override
  String get validationPostalCodeZip => 'Per favore inserisci un codice postale valido (es. 12345 o 12345-6789)';

  @override
  String get validationPostalCodeCanadian => 'Per favore inserisci un codice postale canadese valido (es. A1A 1A1)';

  @override
  String get validationPostalCodeGeneric => 'Per favore inserisci un codice postale valido';

  @override
  String get validationSSNFormat => 'Per favore inserisci un SSN valido (es. 123-45-6789)';

  @override
  String get validationSSNInvalid => 'SSN non valido';

  @override
  String get validationEmailTooLong => 'L\'indirizzo email è troppo lungo (max. 254 caratteri)';

  @override
  String get validationEmailLocalPartTooLong => 'La parte locale dell\'indirizzo email è troppo lunga';

  @override
  String get categoriesAll => 'Tutti';

  @override
  String get categoriesSalon => 'Saloni';

  @override
  String get categoriesBarbershop => 'Barberie';

  @override
  String get categoriesSpa => 'Spa';

  @override
  String get categoriesNailSalon => 'Saloni per Unghie';

  @override
  String get categoriesLashStudio => 'Studi di Ciglia';

  @override
  String get categoriesWaxing => 'Depilazione';

  @override
  String get categoriesMassage => 'Massaggio';

  @override
  String get categoriesMakeup => 'Trucco';

  @override
  String get categoriesSkincare => 'Cura della Pelle';

  @override
  String get luxuryLevelModerate => 'Moderato';

  @override
  String get luxuryLevelLuxury => 'Lusso';

  @override
  String get luxuryLevelUltraLuxury => 'Ultra Lusso';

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
}
