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
  String get actionsSend => 'Invia in chat';

  @override
  String get actionsShare => 'Condividi';

  @override
  String get actionsCopy => 'Copia link';

  @override
  String get appInfoVersion => 'Versione';

  @override
  String get appInfoSupportEmail => 'Email di assistenza';

  @override
  String get appInfoAbout => 'Amore, incontri e te, in un unico posto tranquillo.';

  @override
  String get appInfoVersionCopied => 'Versione copiata';

  @override
  String get appInfoCopyVersionHint => 'La copia, per un messaggio all\'assistenza';

  @override
  String get appInfoWhy => 'Perché Attune';

  @override
  String get appInfoWhySubtitle => 'Cosa stiamo costruendo, e perché';

  @override
  String get appInfoWebsite => 'Sito web';

  @override
  String get appInfoLicences => 'Licenze open source';

  @override
  String get appInfoLicencesSubtitle => 'Il software con cui è costruita Attune';

  @override
  String introTitle(String appName) {
    return 'Ti diamo il benvenuto in $appName';
  }

  @override
  String get introFeature1Title => 'Guarda i tuoi progressi';

  @override
  String get introFeature1Description => 'Segui le tue tappe di crescita con analisi e approfondimenti dettagliati';

  @override
  String get introFeature2Title => 'Esplora i modelli';

  @override
  String get introFeature2Description => 'Scopri componenti e schermate già pronti per uno sviluppo rapido';

  @override
  String get introFeature3Title => 'Parti subito';

  @override
  String get introFeature3Description => 'Dai slancio al tuo progetto con una configurazione zero e le migliori pratiche';

  @override
  String get appleSignIn => 'Accedi con Apple';

  @override
  String get googleSignIn => 'Accedi con Google';

  @override
  String get appleRegister => 'Continua con Apple';

  @override
  String get googleRegister => 'Continua con Google';

  @override
  String get emailAndPassword => 'Inserisci email e password';

  @override
  String get signInTitle => 'Accedi';

  @override
  String get createAccount => 'Crea account';

  @override
  String get legalConsentPart1 => 'Leggi con attenzione i ';

  @override
  String get legalConsentPart2 => 'termini e condizioni';

  @override
  String legalConsentPart3(String appName) {
    return ' e gli altri documenti legali che regolano il tuo utilizzo di $appName.';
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
  String get loginForgotPasswordPart1 => 'Hai dimenticato la password? ';

  @override
  String get loginForgotPasswordPart2 => 'Tocca qui';

  @override
  String get loginForgotPasswordPart3 => ' per reimpostarla.';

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
  String get commonPleaseWait => 'Attendi il completamento dell\'operazione in corso';

  @override
  String get commonUnexpectedError => 'Si è verificato un errore imprevisto. Riprova.';

  @override
  String get commonSomethingWentWrong => 'Qualcosa è andato storto. Riprova.';

  @override
  String get commonEnterEmailAndRetry => 'Inserisci il tuo indirizzo email e riprova';

  @override
  String get commonLearnMore => 'Scopri di più';

  @override
  String get authSignUpVerificationSent => 'Email di verifica inviata. Controlla la tua posta.';

  @override
  String authSignUpFailed(String error) {
    return 'Registrazione non riuscita: $error';
  }

  @override
  String get authForgotPasswordTitle => 'Hai dimenticato la password?';

  @override
  String get authForgotPasswordSubtitle => 'Inserisci la tua email e ti invieremo un link per reimpostare la password.';

  @override
  String get authSendResetLink => 'Invia il link di reimpostazione';

  @override
  String get authBackToSignIn => 'Torna all\'accesso';

  @override
  String get authUsernameScreenTitle => 'Scegli il tuo nome utente';

  @override
  String get authUsernameScreenSubtitle => 'È così che ti vedranno gli altri. Puoi cambiarlo più tardi.';

  @override
  String get authUsernameLabel => 'Nome utente';

  @override
  String get authUsernameHint => 'Inserisci un nome utente';

  @override
  String authUsernameMinLength(int min) {
    return 'Il nome utente deve avere almeno $min caratteri';
  }

  @override
  String authUsernameMaxLength(int max) {
    return 'Il nome utente deve avere al massimo $max caratteri';
  }

  @override
  String get authUsernameFormatError => 'Sono consentiti solo lettere, numeri e trattini bassi';

  @override
  String get authUsernameTaken => 'Questo nome utente è già in uso';

  @override
  String get authUsernameCheckError => 'Non riesco a verificare se il nome utente è disponibile. Riprova.';

  @override
  String get authUsernameSaveError => 'Non è stato possibile salvare il tuo nome utente. Riprova.';

  @override
  String get authUsernameSavedSuccess => 'Nome utente salvato';

  @override
  String get authUpdatePasswordTitle => 'Crea una nuova password';

  @override
  String get authUpdatePasswordButton => 'Aggiorna password';

  @override
  String get authUpdatePasswordSuccess => 'Password aggiornata. Accedi di nuovo.';

  @override
  String get authPasswordResetSentTitle => 'Controlla la tua email';

  @override
  String get authPasswordResetSentBody => 'Abbiamo inviato un link per reimpostare la password a';

  @override
  String get authPasswordResetSentNote => 'Tocca il link nell\'email per impostare una nuova password. Il link scade tra 1 ora.';

  @override
  String get authGuestHello => 'Ciao!';

  @override
  String authGuestOverview(String appName) {
    return 'Stai navigando in $appName come ospite. Accedi con il tuo numero di telefono per iniziare il vostro spazio condiviso con il tuo partner: bastano pochi secondi.';
  }

  @override
  String authIntroTitle(String appName) {
    return 'Ti diamo il benvenuto in\n$appName';
  }

  @override
  String get authIntroSubtitle => 'Questa è la piattaforma che abbiamo costruito per te. Divertiti: il meglio ti aspetta.';

  @override
  String get authReadLegalities => 'Leggi le note legali';

  @override
  String get authPasswordRequired => 'Inserisci la tua password';

  @override
  String get authCreatingAccount => 'Creazione dell\'account...';

  @override
  String get authAccountCreatedSuccess => 'Account creato';

  @override
  String get authCheckEmailToConfirm => 'Controlla la tua email per confermare l\'account';

  @override
  String get authSigningInWithGoogle => 'Accesso con Google in corso...';

  @override
  String authGoogleSignInFailed(String error) {
    return 'Accesso con Google non riuscito: $error';
  }

  @override
  String get authAuthenticatingWithApple => 'Autenticazione con Apple in corso...';

  @override
  String authAppleSignInFailed(String error) {
    return 'Accesso con Apple non riuscito: $error';
  }

  @override
  String get authSendingResetEmail => 'Invio dell\'email di reimpostazione...';

  @override
  String get authResetEmailSent => 'Email di reimpostazione inviata. Controlla la tua posta.';

  @override
  String authPasswordResetFailed(String error) {
    return 'Reimpostazione della password non riuscita: $error';
  }

  @override
  String get authVerifyEmailTitle => 'Controlla la tua email';

  @override
  String get authVerifyEmailSubtitle => 'Abbiamo inviato un link di conferma a';

  @override
  String get authVerifyEmailNote => 'Tocca il link nell\'email per verificare il tuo account e continuare.';

  @override
  String get authConfirmationResent => 'Email di conferma inviata di nuovo. Controlla la tua posta.';

  @override
  String get authResendFailed => 'Non è stato possibile inviare di nuovo l\'email. Riprova.';

  @override
  String get authResendEmailButton => 'Invia di nuovo l\'email di conferma';

  @override
  String authResendEmailCooldown(int seconds) {
    return 'Invia di nuovo l\'email (${seconds}s)';
  }

  @override
  String get currencySelectorPlaceholder => 'Seleziona la valuta';

  @override
  String get currencySelectorNoSelected => 'Nessuna valuta selezionata';

  @override
  String get currencySelectorTitle => 'Seleziona la valuta';

  @override
  String get currencySelectorSearchHint => 'Cerca per valuta, codice o bandiera...';

  @override
  String get currencySelectorNoResults => 'Nessuna valuta trovata';

  @override
  String get discoverScreenTitle => 'Scopri';

  @override
  String get discoverSearchHint => 'Cerca...';

  @override
  String get discoverAllShopsRegion => 'Tutti i negozi della tua zona';

  @override
  String get discoverAllFreelancers => 'Tutti i freelance vicino a te';

  @override
  String get discoverMarketplaceTitle => 'Marketplace';

  @override
  String get discoverMarketplaceSubtitle => 'Acquista prodotti di bellezza con pagamento alla consegna';

  @override
  String get discoverBrowseProducts => 'Sfoglia i prodotti';

  @override
  String get discoverMyOrders => 'I miei ordini';

  @override
  String get discoverCartTooltip => 'Carrello';

  @override
  String get homeScheduleTabLabel => 'Programma';

  @override
  String get homeDashboardTabLabel => 'Dashboard';

  @override
  String get homeMapTabLabel => 'Mappa';

  @override
  String get validationRequired => 'Questo campo è obbligatorio';

  @override
  String get validationEmailInvalid => 'Inserisci un indirizzo email valido';

  @override
  String validationPasswordLength(int minLength) {
    return 'La password deve avere almeno $minLength caratteri';
  }

  @override
  String get validationPasswordUppercase => 'La password deve contenere almeno una lettera maiuscola';

  @override
  String get loggingInIndicatorText => 'Accesso in corso...';

  @override
  String get loginSuccessful => 'Accesso riuscito\nChe bello rivederti';

  @override
  String get errorLoginFailed => 'Accesso non riuscito. Controlla le tue credenziali';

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
  String get editProfileNameFieldLabel => 'Nome e cognome';

  @override
  String get editProfileUserFieldNameTitle => 'Nome utente';

  @override
  String get editProfileUsernameFieldLabel => '@nomeutente';

  @override
  String get editProfileBioFieldTitle => 'Bio';

  @override
  String get editProfileBioFieldLabel => 'Raccontaci di te';

  @override
  String get editProfileScreenTitle => 'Modifica il profilo';

  @override
  String get editProfileSettingTitle => 'Impostazioni dell\'account';

  @override
  String get editProfileSettingSubtitle => 'Gestisci il tuo account';

  @override
  String get editProfileScreenEditShopTitle => 'Modifica il negozio';

  @override
  String get editProfileScreenEditShopSubtitle => 'Cambia le informazioni del tuo negozio';

  @override
  String get languageScreenSubtitle => 'Scegli la lingua che preferisci per l\'interfaccia dell\'app.\nNon cambierà le impostazioni del tuo dispositivo.';

  @override
  String get languageScreeUseDeviceLang => 'Usa la lingua del dispositivo.';

  @override
  String get languageScreeUseDeviceLangNote => 'Tornerà alla lingua di sistema del tuo dispositivo.';

  @override
  String get settingsScreenTitle => 'Impostazioni';

  @override
  String get accountSectionTitle => 'Account';

  @override
  String get profileItemTitle => 'Profilo';

  @override
  String get profileItemSubtitle => 'Gestisci i tuoi dati personali';

  @override
  String get locationItemTitle => 'Cambia posizione';

  @override
  String get locationItemSubtitle => 'Cambia la tua città attuale';

  @override
  String get saveItemTitle => 'Contenuti salvati';

  @override
  String get saveItemSubtitle => 'I contenuti che hai salvato';

  @override
  String get notificationsItemTitle => 'Notifiche';

  @override
  String get notificationsItemSubtitle => 'Chat, cose da fare e promemoria sugli obiettivi';

  @override
  String get mutedItemTitle => 'Account silenziati';

  @override
  String get mutedItemSubtitle => 'Gli account anonimi di Opinioni che hai silenziato';

  @override
  String get qrCodeItemTitle => 'Condividi il codice QR';

  @override
  String get qrCodeItemSubtitle => 'Condividi il codice QR del tuo account';

  @override
  String get shareProfileItemTitle => 'Condividi il profilo';

  @override
  String get shareProfileItemSubtitle => 'Condividi il tuo profilo con gli amici';

  @override
  String get appSettingsSectionTitle => 'Impostazioni dell\'app';

  @override
  String get appSettingsSectionSubtitle => 'Personalizza la tua esperienza';

  @override
  String get themeItemTitle => 'Tema';

  @override
  String get themeItemSubtitle => 'Chiaro, scuro o di sistema';

  @override
  String get languageItemTitle => 'Lingua';

  @override
  String get languageItemSubtitle => 'Cambia la lingua dell\'app';

  @override
  String get biometricItemTitle => 'Accesso biometrico';

  @override
  String get biometricItemSubtitle => 'Usa Face ID o Touch ID';

  @override
  String get supportSectionTitle => 'Assistenza';

  @override
  String get guideItemTitle => 'Guida per l\'utente';

  @override
  String get guideItemSubtitle => 'Documentazione e tutorial';

  @override
  String get helpItemTitle => 'Aiuto';

  @override
  String get helpItemSubtitle => 'Risposte e come contattarci';

  @override
  String get feedbackItemTitle => 'Invia un feedback';

  @override
  String get feedbackItemSubtitle => 'Condividi i tuoi pensieri';

  @override
  String get rateItemTitle => 'Valuta l\'app';

  @override
  String get rateItemSubtitle => 'Lascia una recensione';

  @override
  String appInfoItemTitle(String appName) {
    return 'Informazioni su $appName';
  }

  @override
  String get appInfoItemSubtitle => 'Versione, link e licenze';

  @override
  String get legalSectionTitle => 'Note legali';

  @override
  String get termsItemTitle => 'Termini, privacy e normative';

  @override
  String get termsItemSubtitle => 'Leggi i nostri termini';

  @override
  String get licensesItemTitle => 'Licenze open source';

  @override
  String get licensesItemSubtitle => 'Librerie e licenze di terze parti';

  @override
  String get accountActionsSectionTitle => 'Azioni sull\'account';

  @override
  String get deactivateItemTitle => 'Disattiva';

  @override
  String get deactivateItemSubtitle => 'Disattiva il tuo account';

  @override
  String get deleteItemTitle => 'Elimina l\'account';

  @override
  String get deleteItemSubtitle => 'Rimuovi definitivamente il tuo account';

  @override
  String get logoutItemTitle => 'Esci';

  @override
  String get logoutItemSubtitle => 'Esci dal tuo account';

  @override
  String get logoutFailed => 'Non è stato possibile farti uscire. Controlla la connessione e riprova.';

  @override
  String get loadingDefaultMessage => 'Caricamento...';

  @override
  String get emptyStateNoDataTitle => 'Ancora niente qui';

  @override
  String get emptyStateNoDataSubtitle => 'Quando ci sarà qualcosa da mostrare, apparirà qui.';

  @override
  String get emptyStateNoResultsTitle => 'Nessun risultato';

  @override
  String get emptyStateNoResultsSubtitle => 'Prova con un\'altra parola o un altro filtro.';

  @override
  String get emptyStateNoInternetTitle => 'Sei offline';

  @override
  String get emptyStateNoInternetSubtitle => 'Controlla la connessione e riprova.';

  @override
  String get emptyStateNoMessagesTitle => 'Ancora nessun messaggio';

  @override
  String get emptyStateNoMessagesSubtitle => 'Saluta per iniziare la vostra conversazione.';

  @override
  String get emptyStateRefresh => 'Aggiorna';

  @override
  String get emptyStateClearFilters => 'Cancella i filtri';

  @override
  String get emptyStateRetry => 'Riprova';

  @override
  String get emptyStateStartChat => 'Saluta';

  @override
  String get errorNetworkTitle => 'Errore di connessione';

  @override
  String get errorNetworkSubtitle => 'Non riesco a collegarmi al server. Controlla la tua connessione a internet.';

  @override
  String get errorServerTitle => 'Errore del server';

  @override
  String get errorServerSubtitle => 'Qualcosa è andato storto da parte nostra. Riprova più tardi.';

  @override
  String get errorClientTitle => 'Errore nella richiesta';

  @override
  String get errorClientSubtitle => 'C\'è stato un problema con la tua richiesta. Controlla e riprova.';

  @override
  String get errorParsingTitle => 'Errore nei dati';

  @override
  String errorParsingSubtitle(String dataType) {
    return 'Non riesco a elaborare $dataType. Potrebbe essere un problema temporaneo.';
  }

  @override
  String get errorPermissionTitle => 'Accesso negato';

  @override
  String errorPermissionSubtitle(String dataType) {
    return 'Non hai il permesso di accedere a questo contenuto: $dataType.';
  }

  @override
  String get errorGenericTitle => 'Qualcosa è andato storto';

  @override
  String errorGenericSubtitle(String dataType) {
    return 'Si è verificato un errore imprevisto durante il caricamento di $dataType. Riprova.';
  }

  @override
  String get errorRetry => 'Riprova';

  @override
  String get errorCheckSettings => 'Controlla le impostazioni';

  @override
  String get errorReport => 'Segnala il problema';

  @override
  String get errorGoBack => 'Torna indietro';

  @override
  String get errorRefresh => 'Aggiorna';

  @override
  String get errorRequestAccess => 'Richiedi l\'accesso';

  @override
  String get errorContactSupport => 'Contatta l\'assistenza';

  @override
  String get privacyPolicyTitle => 'Informativa sulla privacy';

  @override
  String privacyPolicyContent(String appName) {
    return 'Questa Informativa sulla privacy spiega come Bars Opus, Ltd. (\"noi\", \"nostro\") raccoglie, usa e protegge le tue informazioni quando usi $appName.\n\nRaccogliamo le informazioni che ci fornisci direttamente, ad esempio quando crei un account, completi il tuo profilo o contatti l\'assistenza. Raccogliamo automaticamente alcune informazioni sul tuo dispositivo e su come usi $appName. Usiamo cookie e tecnologie di tracciamento simili per monitorare l\'attività e conservare determinate informazioni.\n\nUsiamo le informazioni che raccogliamo per fornire, mantenere e migliorare $appName. Possiamo condividere le tue informazioni con fornitori di servizi terzi che svolgono servizi per nostro conto. Possiamo divulgare le tue informazioni se la legge lo richiede o per proteggere i nostri diritti e la nostra sicurezza.\n\nHai il diritto di accedere alle tue informazioni personali, correggerle o eliminarle. Adottiamo misure tecniche e organizzative adeguate per proteggere le tue informazioni. Possiamo aggiornare questa Informativa sulla privacy di tanto in tanto. Ti avviseremo di eventuali modifiche.';
  }

  @override
  String privacyPolicyFooter(String appName, DateTime currentDate) {
    final intl.DateFormat currentDateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String currentDateString = currentDateDateFormat.format(currentDate);

    return 'Informativa sulla privacy di $appName - Ultimo aggiornamento: $currentDateString';
  }

  @override
  String get termsTitle => 'Termini di servizio';

  @override
  String get childSafetyTitle => 'Standard per la sicurezza dei minori';

  @override
  String termsContent(String appName, String supportEmail) {
    return 'Questi Termini di servizio (\"Termini\") regolano il tuo accesso a $appName e il suo utilizzo. Accedendo a $appName o usandolo, accetti di essere vincolato da questi Termini.\n\nDevi avere almeno 13 anni per usare $appName. Sei responsabile della protezione delle credenziali del tuo account e di tutte le attività svolte con il tuo account. Non puoi usare $appName per scopi illegali o non autorizzati.\n\nCi riserviamo il diritto di modificare, sospendere o interrompere $appName in qualsiasi momento. Tutti i contenuti inclusi in $appName sono di proprietà di Bars Opus, Ltd. o dei suoi licenzianti.\n\nPossiamo terminare o sospendere immediatamente il tuo accesso a $appName se violi questi Termini. Questi Termini sono regolati e interpretati in conformità alle leggi di Inghilterra e Galles.\n\nPer qualsiasi domanda su questi Termini, scrivici a $supportEmail.';
  }

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get dashboardSubtitle => 'Gestisci in modo efficiente le attività del tuo negozio';

  @override
  String get dashboardSectionTitle => 'Dashboard';

  @override
  String get dashboardSectionSubtitle => 'Panoramica delle prestazioni e dei dati principali del tuo negozio';

  @override
  String get dashboardPayoutTitle => 'Richiedi un pagamento';

  @override
  String get dashboardPayoutContent => 'I titolari di negozi possono richiedere pagamenti settimanali. Vai alla sezione Guadagni, controlla il tuo saldo e invia una richiesta di pagamento. I fondi di solito vengono elaborati entro 3-5 giorni lavorativi.';

  @override
  String get dashboardAnalyticsTitle => 'Dashboard analitica';

  @override
  String get dashboardAnalyticsContent => 'Segui le prestazioni del tuo negozio con analisi in tempo reale. Controlla l\'andamento delle vendite, il coinvolgimento dei clienti e i livelli di magazzino con grafici e report interattivi.';

  @override
  String get dashboardScreenshotTitle => 'Panoramica della dashboard';

  @override
  String get dashboardScreenshotContent => 'La dashboard principale offre una visione completa dei dati chiave del tuo negozio, delle attività recenti e un accesso rapido alle funzioni essenziali.';

  @override
  String get categoryFeatures => 'Funzioni';

  @override
  String get categoryDashboard => 'Dashboard';

  @override
  String get faqDashboard1Question => 'Quando posso richiedere un pagamento?';

  @override
  String get faqDashboard1Answer => 'Puoi richiedere il pagamento una volta a settimana, ogni sabato. La scadenza settimanale è venerdì alle 23:59. I pagamenti vengono elaborati entro 3-5 giorni lavorativi.';

  @override
  String get faqDashboard2Question => 'Dove richiedo il pagamento?';

  @override
  String get faqDashboard2Answer => 'Vai alla tua dashboard e tocca la sezione \"Guadagni\". Lì vedrai il tuo saldo attuale e un pulsante \"Richiedi un pagamento\". Segui le indicazioni per completare la richiesta.';

  @override
  String get profileScreenCantChatWithYourself => 'Non puoi scrivere a te stesso';

  @override
  String get profileScreenStartingConversation => 'Avvio della conversazione...';

  @override
  String get profileScreenNoActiveSession => 'Nessuna sessione attiva: accedi di nuovo.';

  @override
  String get profileScreenSignInToChatMessage => 'Devi accedere per inviare un messaggio';

  @override
  String get profileScreenFollowFeatureComingSoon => 'La funzione Segui arriverà presto';

  @override
  String get profileScreenEnterBioPlaceholder => 'Scrivi una bio, così le persone possono conoscerti';

  @override
  String get profileScreenNoBioYet => 'Ancora nessuna bio';

  @override
  String get profileScreenErrorLoadingProfileBody => 'Non riesco a caricare il profilo. Controlla la connessione a internet e riprova.';

  @override
  String get profileScreenLoadingNotifications => 'Caricamento...';

  @override
  String get profileHeaderBookingsStatLabel => 'Prenotazioni';

  @override
  String get profileHeaderOrdersStatLabel => 'Ordini';

  @override
  String get profileHeaderEditProfileButton => 'Modifica il profilo';

  @override
  String get profileHeaderMessageButton => 'Messaggio';

  @override
  String get editableProfileAvatarTakePhoto => 'Scatta una foto';

  @override
  String get editableProfileAvatarChooseGallery => 'Scegli dalla galleria';

  @override
  String get editProfileScreenAccountTypeLabel => 'Tipo di account';

  @override
  String get editProfileScreenAccountTypeSubtitle => 'Seleziona come vuoi usare questa app. Questo determina quali funzioni hai a disposizione.';

  @override
  String get editProfileScreenUpdatingAccountType => 'Aggiornamento del tipo di account...';

  @override
  String get editProfileScreenPleaseLogIn => 'Accedi';

  @override
  String get editProfileScreenNameLabel => 'Nome';

  @override
  String get editProfileScreenNameHint => 'Inserisci il tuo nome';

  @override
  String get editProfileScreenUsernameLabel => 'Nome utente';

  @override
  String get editProfileScreenUsernameHint => 'Inserisci il nome utente';

  @override
  String get editProfileScreenBioLabel => 'Bio';

  @override
  String get editProfileScreenBioHint => 'Racconta qualcosa di te';

  @override
  String get editProfileScreenEditWorkProfileTitle => 'Modifica il profilo di lavoro';

  @override
  String get profileTabsAppointments => 'Appuntamenti';

  @override
  String get profileTabsBuys => 'Acquisti';

  @override
  String get profileTabsSaves => 'Salvati';

  @override
  String get searchScreenSearchHint => 'Cerca negozi, professionisti, prodotti...';

  @override
  String get searchScreenNoResultsFound => 'Nessun risultato trovato';

  @override
  String searchScreenNoResultsCategory(String category) {
    return 'Nessun risultato per $category';
  }

  @override
  String searchScreenSearchedFor(String query) {
    return 'Hai cercato: \"$query\"';
  }

  @override
  String get searchScreenSomethingWentWrong => 'Qualcosa è andato storto';

  @override
  String get searchAppBarSearchHint => 'Cerca...';

  @override
  String get searchSuggestionsHint => 'Cerca negozi, professionisti per servizi a domicilio o prodotti per capelli da acquistare';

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
  String get searchEmptyStateTryThese => 'Prova invece con questi:';

  @override
  String get searchResultsShopsHeader => 'Negozi';

  @override
  String get searchResultsSeeAll => 'Vedi tutto';

  @override
  String searchResultsTitle(String category) {
    return 'Risultati: $category';
  }

  @override
  String searchResultsSearchingFor(String query) {
    return 'Ricerca di \"$query\"';
  }

  @override
  String get searchResultsTryDifferent => 'Prova con parole chiave diverse o rimuovi i filtri';

  @override
  String get searchResultsSomethingWentWrong => 'Qualcosa è andato storto';

  @override
  String nearYouShopsTitle(int km) {
    return 'Vicino a te\nentro $km km';
  }

  @override
  String nearYouShopsBody(int km) {
    return 'Negozi entro $km km dalla tua posizione attuale, dal più vicino al più lontano. Imposta la tua posizione una sola volta e ti mostreremo cosa c\'è nei dintorni, che tu sia a casa, al lavoro o in un quartiere nuovo. Utile per prenotazioni dell\'ultimo minuto o quando preferisci andare a piedi.';
  }

  @override
  String get nearYouShopsEmptyNoFilter => 'Nessun negozio trovato nelle vicinanze';

  @override
  String nearYouShopsEmptyWithFilter(String luxury) {
    return 'Nessun negozio $luxury trovato nelle vicinanze';
  }

  @override
  String nearYouShopsEmptySubtitle(String location) {
    return 'I negozi di $location compariranno qui quando saranno disponibili';
  }

  @override
  String get premiumShopsScreenTitle => 'Negozi premium';

  @override
  String get premiumShopsEmpty => 'Nessun negozio premium trovato';

  @override
  String get premiumShopsHorizontalTitle => 'Negozi premium\nper un look premium';

  @override
  String get premiumShopsHorizontalBody => 'Saloni e spa di alta gamma scelti con cura, che offrono esperienze di lusso. Questi negozi sono classificati come Luxury o Ultra-Luxury in base ai servizi, ai prezzi e alle recensioni dei clienti. Perfetti quando cerchi un tocco in più di eleganza.';

  @override
  String get premiumShopsHorizontalEmptyNoFilter => 'Nessun negozio premium disponibile';

  @override
  String premiumShopsHorizontalEmptyWithFilter(String luxury) {
    return 'Nessun negozio premium $luxury disponibile';
  }

  @override
  String get premiumShopsHorizontalEmptySubtitle => 'I negozi compariranno qui quando saranno disponibili';

  @override
  String get topRatedShopsHorizontalTitle => 'I più apprezzati';

  @override
  String topRatedShopsHorizontalTitleWithLocation(String location) {
    return 'I più apprezzati \na $location';
  }

  @override
  String get topRatedShopsHorizontalBody => 'Negozi con le valutazioni più alte dei clienti (4,5+ stelle) e un buon numero di recensioni. Sono i preferiti della nostra community, sempre apprezzati per qualità, servizio e professionalità. Un ottimo punto di partenza se vuoi opzioni affidabili e approvate da tanti.';

  @override
  String get topRatedShopsHorizontalEmptyNoFilter => 'Nessun negozio molto apprezzato disponibile';

  @override
  String topRatedShopsHorizontalEmptyWithFilter(String luxury) {
    return 'Nessun negozio premium $luxury disponibile';
  }

  @override
  String get topRatedShopsHorizontalEmptySubtitle => 'I negozi compariranno qui quando saranno disponibili';

  @override
  String get topRatedShopsScreenTitle => 'Negozi più apprezzati';

  @override
  String get topRatedShopsEmpty => 'Nessun negozio molto apprezzato trovato';

  @override
  String get nearYouFreelancersScreenTitle => 'Freelance vicino a te';

  @override
  String get nearYouFreelancersEmpty => 'Nessun freelance trovato nelle vicinanze';

  @override
  String get nearYouFreelancersEmptySubtitle => 'Prova ad ampliare l\'area di ricerca o a cambiare posizione';

  @override
  String get topRatedFreelancersScreenTitle => 'Freelance più apprezzati';

  @override
  String get topRatedFreelancersEmpty => 'Nessun freelance molto apprezzato trovato';

  @override
  String get topRatedFreelancersEmptySubtitle => 'Prova a modificare l\'area di ricerca';

  @override
  String topRatedFreelancersHorizontalTitle(String location) {
    return 'I più apprezzati \na $location';
  }

  @override
  String get topRatedFreelancersHorizontalBody => 'Professionisti di alta gamma scelti con cura, che offrono esperienze di lusso. Questi freelance sono classificati come molto apprezzati in base alla qualità del lavoro, ai prezzi e alle recensioni dei clienti. Perfetti quando cerchi quel tocco in più di eccellenza.';

  @override
  String nearYouFreelancersHorizontalTitle(String location) {
    return 'Freelance vicino a te a $location';
  }

  @override
  String get nearYouFreelancersHorizontalBody => 'Professionisti qualificati vicino a te. Questi freelance sono disponibili per prenotazioni rapide e offrono un servizio comodo e locale. Perfetti quando cerchi affidabilità e vicinanza.';

  @override
  String get nearYouFreelancersHorizontalEmpty => 'Nessun freelance molto apprezzato disponibile';

  @override
  String get nearYouFreelancersHorizontalEmptySubtitle => 'I freelance compariranno qui quando saranno disponibili';

  @override
  String get shopNoLocationSetTitle => 'Imposta la tua posizione per scoprire';

  @override
  String get shopNoLocationSetContent => 'Imposta la tua posizione per scoprire i negozi premium e più apprezzati vicino a te.';

  @override
  String get providerTypeShops => 'Negozi';

  @override
  String get providerTypeFreelancers => 'Freelance';

  @override
  String get providerTypeBuy => 'Acquista';

  @override
  String get luxuryLevelChipsAll => 'Tutti';

  @override
  String get searchRadiusSliderTitle => 'Raggio di ricerca';

  @override
  String searchRadiusSliderSubtitle(int km) {
    return 'Risultati entro $km km dalla tua posizione';
  }

  @override
  String validationPasswordMaxLength(int max) {
    return 'La password deve avere al massimo $max caratteri';
  }

  @override
  String get validationPasswordRepeatingChars => 'La password contiene troppi caratteri ripetuti';

  @override
  String get validationPasswordSequential => 'La password contiene caratteri in sequenza';

  @override
  String validationPhoneDigits(int digits) {
    return 'Il numero di telefono deve avere $digits cifre';
  }

  @override
  String get validationPhoneUK => 'Numero di telefono del Regno Unito non valido';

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
    return '$field deve avere al massimo $max caratteri';
  }

  @override
  String validationNameConsecutiveChars(String field) {
    return '$field non può contenere trattini o spazi consecutivi';
  }

  @override
  String get validationCreditCardFormat => 'Inserisci un numero di carta di credito valido';

  @override
  String get validationCreditCardInvalid => 'Numero di carta di credito non valido';

  @override
  String get validationDatePastNotAllowed => 'La data non può essere nel passato';

  @override
  String get validationPostalCodeZip => 'Inserisci un codice ZIP valido (ad es. 12345 o 12345-6789)';

  @override
  String get validationPostalCodeCanadian => 'Inserisci un codice postale canadese valido (ad es. A1A 1A1)';

  @override
  String get validationPostalCodeGeneric => 'Inserisci un codice postale valido';

  @override
  String get validationSSNFormat => 'Inserisci un SSN valido (ad es. 123-45-6789)';

  @override
  String get validationSSNInvalid => 'SSN non valido';

  @override
  String get validationEmailTooLong => 'L\'email è troppo lunga (massimo 254 caratteri)';

  @override
  String get validationEmailLocalPartTooLong => 'La parte locale dell\'email è troppo lunga';

  @override
  String get categoriesAll => 'Tutti';

  @override
  String get categoriesSalon => 'Saloni';

  @override
  String get categoriesBarbershop => 'Barbieri';

  @override
  String get categoriesSpa => 'Spa';

  @override
  String get categoriesNailSalon => 'Centri unghie';

  @override
  String get categoriesLashStudio => 'Studi ciglia';

  @override
  String get categoriesWaxing => 'Ceretta';

  @override
  String get categoriesMassage => 'Massaggi';

  @override
  String get categoriesMakeup => 'Trucco';

  @override
  String get categoriesSkincare => 'Cura della pelle';

  @override
  String get luxuryLevelModerate => 'Moderato';

  @override
  String get luxuryLevelLuxury => 'Lusso';

  @override
  String get luxuryLevelUltraLuxury => 'Ultra lusso';

  @override
  String get flow_continue => 'Continua';

  @override
  String get flow_close => 'Chiudi';

  @override
  String flow_progressSemantics(int step, int total) {
    return 'Passo $step di $total';
  }

  @override
  String get flow_back => 'Indietro';

  @override
  String flow_listTwo(String first, String second) {
    return '$first e $second';
  }

  @override
  String get flow_countryUk => 'il Regno Unito';

  @override
  String get flow_countryUs => 'gli Stati Uniti';

  @override
  String get flow_welcomeTitle => 'Amore, incontri e te, in un unico posto tranquillo.';

  @override
  String get flow_pathRelationshipTitle => 'Con il mio partner';

  @override
  String get flow_pathRelationshipLine => 'Uno spazio privato per voi due.';

  @override
  String get flow_pathDatingTitle => 'Per conoscere qualcuno';

  @override
  String get flow_pathDatingLine => 'Poche presentazioni al giorno. Solo quando c\'è reciprocità.';

  @override
  String get flow_pathJustMeTitle => 'Solo per me';

  @override
  String get flow_pathJustMeLine => 'Un diario privato, quiz e Guarigione, che tu sia single o no.';

  @override
  String flow_welcomeCardSemantics(String title, String line) {
    return '$title. $line';
  }

  @override
  String get flow_welcomeGetStarted => 'Inizia';

  @override
  String get flow_welcomeHaveAccount => 'Ho già un account';

  @override
  String get flow_welcomeHaveInvite => 'Ho un invito';

  @override
  String get flow_welcomeReadOpinions => 'Leggi prima le Opinioni';

  @override
  String get flow_welcomeFooter => 'Per accedere serve il tuo numero di telefono.\nAttune è per adulti dai 18 anni.';

  @override
  String get flow_readMore => 'Leggi di più';

  @override
  String get flow_welcomeChangeAnyTime => 'Potrai cambiarlo più tardi in Impostazioni.';

  @override
  String get flow_linkTerms => 'Termini';

  @override
  String get flow_linkPrivacy => 'Privacy';

  @override
  String get flow_previewRelationshipTitle => 'Con il tuo partner';

  @override
  String get flow_previewRelationshipLine1 => 'Chat, piani e ricordi che solo voi due potete vedere.';

  @override
  String get flow_previewRelationshipLine2 => 'Il tuo diario resta tuo. Il tuo partner non lo vede mai.';

  @override
  String get flow_previewRelationshipLine3 => 'Invita il tuo partner con un link o un codice.';

  @override
  String get flow_previewDatingTitle => 'Conoscere qualcuno';

  @override
  String get flow_previewDatingLine1 => 'Fino a 3 presentazioni al giorno, scelte in base a ciò che volete entrambi.';

  @override
  String get flow_previewDatingLine2 => 'Un match solo quando dite sì entrambi.';

  @override
  String get flow_previewDatingLine3 => 'Un selfie video dal vivo verifica la tua età prima della tua prima presentazione.';

  @override
  String flow_previewDatingCountries(String countries) {
    return 'Gli Incontri sono aperti in $countries. Altri paesi più avanti.';
  }

  @override
  String get flow_previewJustMeTitle => 'Solo per te';

  @override
  String get flow_previewJustMeLine1 => 'Un diario che solo tu puoi leggere.';

  @override
  String get flow_previewJustMeLine2 => 'Brevi quiz su come ti leghi agli altri.';

  @override
  String get flow_previewJustMeLine3 => 'Guarigione, dopo una rottura o una perdita.';

  @override
  String get flow_previewJustMeLine4 => 'Single, in coppia o una via di mezzo.';

  @override
  String get flow_guestAgeTitle => 'Qual è il tuo anno di nascita?';

  @override
  String get flow_guestAgeHint => 'Lo chiediamo a tutti. Resta su questo telefono.';

  @override
  String get flow_guestAgeLabel => 'Anno';

  @override
  String get flow_guestAgeSemantics => 'Anno di nascita, 4 cifre';

  @override
  String get flow_yearFourDigits => 'Inserisci l\'anno con 4 cifre, ad esempio 1994.';

  @override
  String get flow_yearFuture => 'Quell\'anno è nel futuro.';

  @override
  String get flow_yearCheck => 'Controlla l\'anno.';

  @override
  String get flow_ageStopTitle => 'Attune è per gli adulti';

  @override
  String get flow_ageStopBody => 'Devi avere almeno 18 anni per usare Attune. Non abbiamo salvato nulla di ciò che hai inserito.';

  @override
  String get flow_ageStopServerLead => 'Non è stato possibile creare il tuo account.';

  @override
  String get flow_ageStopYouthLink => 'Supporto per i giovani';

  @override
  String get flow_ageStopYouthLine => 'Trova qualcuno con cui parlare.';

  @override
  String get flow_inviteTitle => 'Hai ricevuto un invito su Attune';

  @override
  String get flow_inviteBody => 'Qualcuno ti ha invitato in uno spazio privato su Attune. Crea il tuo account per vedere chi è e per unirti.';

  @override
  String get flow_inviteCreate => 'Crea un account';

  @override
  String get flow_inviteCodeTitle => 'Inserisci il tuo codice d\'invito';

  @override
  String get flow_inviteCodeLabel => 'Codice d\'invito';

  @override
  String get flow_inviteCodeError => 'I codici sono di 6 caratteri tra lettere e numeri. Controlla con la persona che te lo ha inviato.';

  @override
  String get flow_tryAgain => 'Riprova';

  @override
  String get flow_nameTitle => 'Come vuoi che ti chiamiamo?';

  @override
  String get flow_nameHint => 'È come ti vedrà il tuo partner, o qualcuno che conosci qui.';

  @override
  String get flow_nameTitleRelationship => 'Siamo contenti che userai Attune con il tuo partner.';

  @override
  String get flow_nameTitleDating => 'Prepariamoci a farti conoscere qualcuno.';

  @override
  String get flow_nameTitleJustMe => 'Un percorso solo per te.';

  @override
  String get flow_nameHintRelationship => 'Come vuoi che ti chiamiamo?\nÈ come ti vedrà il tuo partner.';

  @override
  String get flow_nameHintDating => 'Come vuoi che ti chiamiamo?\nÈ come ti vedranno le persone che conosci qui.';

  @override
  String get flow_nameHintJustMe => 'Come vuoi che ti chiamiamo?\nPer ora è solo per te. Se conosci qualcuno o aggiungi il tuo partner più avanti, è come ti vedrà.';

  @override
  String get flow_nameLabel => 'Il tuo nome';

  @override
  String get flow_nameNeedsLetter => 'Aggiungi un nome con almeno una lettera.';

  @override
  String get flow_nameTooLong => 'Usa al massimo 40 caratteri.';

  @override
  String get flow_dobTitle => 'Qual è la tua data di nascita?';

  @override
  String flow_dobTitleAge(String name, String age) {
    return '$name, $age';
  }

  @override
  String flow_dobTitleNamed(String name) {
    return '$name, qual è la tua data di nascita?';
  }

  @override
  String get flow_dobHint => 'Mostriamo sempre e solo la tua età, mai il tuo compleanno.';

  @override
  String get flow_dobHintRelationship => 'Aiuta a rendere personale il tempo che passi con il tuo partner. Attune è per adulti dai 18 anni.';

  @override
  String get flow_dobHintDating => 'Usiamo la tua età per presentarti persone della fascia d\'età che cerchi, e mostriamo sempre e solo l\'età. Attune è per adulti dai 18 anni, e una data falsa viola i nostri termini.';

  @override
  String get flow_dobHintJustMe => 'Attune è per adulti dai 18 anni. Aggiungere la tua data di nascita conferma che hai 18 anni o più, e una data falsa viola i nostri termini. Mostriamo sempre e solo la tua età.';

  @override
  String flow_dobExample(String example) {
    return 'Ad esempio, $example';
  }

  @override
  String get flow_dobDayHint => 'GG';

  @override
  String get flow_dobMonthHint => 'MM';

  @override
  String get flow_dobYearHint => 'AAAA';

  @override
  String get flow_dobDay => 'Giorno';

  @override
  String get flow_dobMonth => 'Mese';

  @override
  String get flow_dobYear => 'Anno';

  @override
  String get flow_dobDaySemantics => 'Giorno di nascita';

  @override
  String get flow_dobMonthSemantics => 'Mese di nascita';

  @override
  String get flow_dobYearSemantics => 'Anno di nascita';

  @override
  String get flow_dobDayRange => 'Il giorno deve essere tra 1 e 31.';

  @override
  String get flow_dobMonthRange => 'Il mese deve essere tra 1 e 12.';

  @override
  String get flow_dobYearDigits => 'L\'anno deve avere 4 cifre.';

  @override
  String get flow_dobNoSuchDate => 'Questa data non esiste. Controlla giorno e mese.';

  @override
  String get flow_dobFuture => 'Quella data è nel futuro.';

  @override
  String get flow_dobCheckYear => 'Controlla l\'anno.';

  @override
  String flow_dobAgeShort(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age anni',
      one: '1 anno',
    );
    return '$_temp0';
  }

  @override
  String flow_dobAge(int age) {
    return 'hai $age anni.';
  }

  @override
  String get flow_dobPickerLabel => 'Data di nascita';

  @override
  String get flow_dobPickerEmpty => 'Scegli la tua data';

  @override
  String get flow_dobTypeInstead => 'Scrivila a mano';

  @override
  String get flow_dobUseWheel => 'Sceglila con la rotella';

  @override
  String get flow_notifyTitle => 'Resta vicino a ciò che conta.';

  @override
  String get flow_notifyTitleRelationship => 'Scopri quando il tuo partner si fa sentire.';

  @override
  String get flow_notifyTitleDating => 'Non perderti nessuna novità.';

  @override
  String get flow_notifyTitleJustMe => 'Un promemoria gentile, solo quando lo vuoi.';

  @override
  String get flow_notifyHint => 'Attiva le notifiche così Attune può avvisarti. Puoi cambiarle in qualsiasi momento in Impostazioni.';

  @override
  String get flow_notifyPartnerMessages => 'Messaggi dal tuo partner';

  @override
  String get flow_notifyPartnerMessagesLine => 'Così puoi rispondere quando conta.';

  @override
  String get flow_notifyPlans => 'Piani e promemoria';

  @override
  String get flow_notifyPlansLine => 'Appuntamenti, piani e i giorni che non vuoi dimenticare.';

  @override
  String get flow_notifyMoments => 'Check-in e momenti';

  @override
  String get flow_notifyMomentsLine => 'Quando il tuo partner condivide qualcosa con te.';

  @override
  String get flow_notifyIntroductions => 'Nuove presentazioni';

  @override
  String get flow_notifyIntroductionsLine => 'Poche al giorno, quando ti viene presentata una persona.';

  @override
  String get flow_notifyMutual => 'Quando c\'è reciprocità';

  @override
  String get flow_notifyMutualLine => 'Nel momento in cui dite sì entrambi.';

  @override
  String get flow_notifyMessages => 'Messaggi';

  @override
  String get flow_notifyMessagesLine => 'Quando scrive qualcuno con cui hai un match.';

  @override
  String get flow_notifyReminders => 'Promemoria che imposti';

  @override
  String get flow_notifyRemindersLine => 'Solo se ne chiedi uno, come un promemoria per il diario.';

  @override
  String get flow_notifyCheckIns => 'Check-in gentili';

  @override
  String get flow_notifyCheckInsLine => 'Un momento di calma per vedere come stai.';

  @override
  String get flow_notifyNotices => 'Avvisi importanti';

  @override
  String get flow_notifyNoticesLine => 'Sul tuo account e sulla tua sicurezza.';

  @override
  String get youreIn_title => 'Ti diamo il benvenuto in Attune.';

  @override
  String youreIn_titleNamed(String name) {
    return 'Ti diamo il benvenuto, $name.';
  }

  @override
  String get youreIn_hintRelationship => 'Vogliamo darti ufficialmente il benvenuto in Attune. Abbiamo tutti gli strumenti che ti servono per creare un legame più forte con il tuo partner. Ecco cosa vi aspetta.';

  @override
  String get youreIn_hintDating => 'Vogliamo darti ufficialmente il benvenuto in Attune. Abbiamo tutti gli strumenti che ti servono per conoscere qualcuno con cura, ai tuoi tempi. Ecco cosa ti aspetta.';

  @override
  String get youreIn_hintJustMe => 'Vogliamo darti ufficialmente il benvenuto in Attune. Abbiamo tutti gli strumenti che ti servono per capirti e crescere, che tu sia single o no. Ecco cosa ti aspetta.';

  @override
  String get youreIn_partnerChat => 'La vostra chat privata';

  @override
  String get youreIn_partnerChatLine => 'Uno spazio solo per voi due.';

  @override
  String get youreIn_partnerTogether => 'Insieme';

  @override
  String get youreIn_partnerTogetherLine => 'Piani, appuntamenti e i giorni che contano.';

  @override
  String get youreIn_partnerCheckIns => 'Check-in e giochi';

  @override
  String get youreIn_partnerCheckInsLine => 'Piccoli modi per restare vicini.';

  @override
  String get youreIn_datingIntros => 'Poche presentazioni al giorno';

  @override
  String get youreIn_datingIntrosLine => 'Scelte con cura, mai un flusso infinito.';

  @override
  String get youreIn_datingMutual => 'Solo quando c\'è reciprocità';

  @override
  String get youreIn_datingMutualLine => 'Chattate solo quando dite sì entrambi.';

  @override
  String get youreIn_datingSafety => 'Sicurezza integrata';

  @override
  String get youreIn_datingSafetyLine => 'Verifica, pausa e uscita rapida, quando ti servono.';

  @override
  String get youreIn_meJournal => 'Un diario privato';

  @override
  String get youreIn_meJournalLine => 'Solo tu puoi leggerlo.';

  @override
  String get youreIn_meQuizzes => 'Quiz';

  @override
  String get youreIn_meQuizzesLine => 'Scopri come ami e come ti leghi agli altri.';

  @override
  String get youreIn_meHealing => 'Guarigione';

  @override
  String get youreIn_meHealingLine => 'Un sostegno gentile, ai tuoi tempi.';

  @override
  String get youreIn_begin => 'Cominciamo';

  @override
  String get youreIn_invite => 'Invita il tuo partner';

  @override
  String get youreIn_skip => 'Salta per ora';

  @override
  String get youreIn_openGuide => 'Apre la sua guida';

  @override
  String get flow_phoneTitle => 'Qual è il tuo numero di telefono?';

  @override
  String get flow_phoneHint => 'Ti invieremo un codice per SMS per accedere. Non mostriamo mai il tuo numero a nessuno.';

  @override
  String get flow_phoneLabel => 'Numero di telefono';

  @override
  String get flow_phoneCountryLabel => 'Paese';

  @override
  String flow_phoneCountrySemantics(String country, String code) {
    return 'Paese, $country, $code';
  }

  @override
  String get flow_phoneChooseCountry => 'Scegli il tuo paese';

  @override
  String get flow_phoneSend => 'Inviami un codice per SMS';

  @override
  String get flow_phoneTooShort => 'Controlla il numero. Sembra troppo corto.';

  @override
  String get flow_phoneTooLong => 'Controlla il numero. Sembra troppo lungo.';

  @override
  String flow_phoneWrongCountry(String country) {
    return 'Non sembra un numero di $country. Controlla il paese.';
  }

  @override
  String get flow_sending => 'Invio del codice…';

  @override
  String get flow_sendFailed => 'Non è stato possibile inviare un codice. Riprova o prova con WhatsApp.';

  @override
  String get flow_sendFailedSms => 'Non è stato possibile inviare un codice. Riprova.';

  @override
  String flow_tooManyCodes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Troppi codici. Riprova tra $minutes minuti.',
      one: 'Troppi codici. Riprova tra 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String get flow_tooManyTries => 'Troppi tentativi. Riprova tra qualche minuto.';

  @override
  String get flow_accountChecking => 'Controllo del tuo account…';

  @override
  String get flow_accountCheckFailedTitle => 'Non è stato possibile controllare il tuo account';

  @override
  String get flow_accountCheckFailedBody => 'Controlla la connessione e riprova.';

  @override
  String get flow_phoneUnavailable => 'L\'accesso con il telefono non è disponibile al momento. Riprova più tardi.';

  @override
  String get flow_codeTitle => 'Inserisci il codice';

  @override
  String flow_codeSubtitle(String number) {
    return 'Abbiamo inviato un codice di 6 cifre a $number.';
  }

  @override
  String get flow_codeChangeNumber => 'Numero sbagliato? Cambialo';

  @override
  String flow_codeResendIn(String time) {
    return 'Invia un nuovo codice tra $time';
  }

  @override
  String get flow_codeResend => 'Invia un nuovo codice';

  @override
  String get flow_codeNewest => 'Usa il codice più recente.';

  @override
  String get flow_codeSemantics => 'Codice di verifica, 6 cifre';

  @override
  String get flow_codeWrong => 'Quel codice non ha funzionato. Controllalo e riprova.';

  @override
  String get flow_codeExpired => 'Quel codice è scaduto. Inviane uno nuovo.';

  @override
  String get flow_codeAccepted => 'Codice accettato';

  @override
  String get flow_codeCheckFailed => 'Non è stato possibile controllare il codice adesso. Riprova.';

  @override
  String get flow_consentTitle => 'Prima di iniziare';

  @override
  String get flow_consentUpdatedTitle => 'Abbiamo aggiornato i nostri termini';

  @override
  String get flow_consentAdults => 'Attune è per gli adulti. Tutte le persone qui hanno 18 anni o più.';

  @override
  String get flow_consentAi => 'Alcune funzioni di Attune usano l\'IA per darti suggerimenti privati. In uno spazio condiviso possono leggere la tua chat con il tuo partner, e solo dopo che avete acconsentito entrambi. Ciò che suggerisce a uno di voi non viene mai mostrato all\'altro.';

  @override
  String get flow_consentData => 'Puoi scaricare tutto ciò che hai aggiunto, ed eliminare il tuo account, in qualsiasi momento.';

  @override
  String get flow_consentTermsLink => 'Termini d\'uso';

  @override
  String get flow_consentPrivacyLink => 'Informativa sulla privacy';

  @override
  String get flow_consentAiLink => 'Di più sull\'IA in Attune';

  @override
  String get flow_consentReadFirst => 'Per trasparenza, vale la pena leggere questi documenti prima di continuare.';

  @override
  String get flow_consentGuidesLink => 'Guide per l\'utente';

  @override
  String get flow_consentAgree => 'Accetta e continua';

  @override
  String get flow_consentNotNow => 'Non ora';

  @override
  String get flow_signupPhoneRequired => 'L\'accesso con il telefono non è disponibile al momento.';

  @override
  String get flow_saveFailed => 'Non è stato possibile salvarlo. Riprova.';

  @override
  String get flow_noAccountTitle => 'Non abbiamo trovato un account Attune per questo numero';

  @override
  String get flow_noAccountBody => 'Puoi crearne uno adesso.';

  @override
  String get flow_noAccountCreate => 'Crea un account';

  @override
  String get flow_noAccountOtherNumber => 'Usa un altro numero';

  @override
  String flow_welcomeBack(String name) {
    return 'Che bello rivederti, $name.';
  }

  @override
  String get flow_welcomeBackNoName => 'Che bello rivederti.';

  @override
  String get flow_joinTitle => 'Unisciti ad Attune';

  @override
  String get flow_joinBody => 'Uno spazio privato per le coppie, poche presentazioni al giorno per i single e un diario solo per te.';

  @override
  String get flow_phoneWhatsApp => 'Invia con WhatsApp';

  @override
  String get flow_phoneReadOpinions => 'Continua come ospite';

  @override
  String flow_whatsAppTitle(String number) {
    return 'WhatsApp è attivo su $number?';
  }

  @override
  String get flow_whatsAppBody => 'Invieremo il codice su WhatsApp a questo numero. Se WhatsApp è su un altro numero, ti invieremo invece un SMS.';

  @override
  String get flow_whatsAppYes => 'Sì, invialo su WhatsApp';

  @override
  String get flow_whatsAppNo => 'No, inviami un SMS';

  @override
  String get flow_codeTryWhatsApp => 'Prova con WhatsApp';

  @override
  String get flow_codeCallMe => 'Chiamami con il codice';

  @override
  String flow_codeCalling(String number) {
    return 'Stiamo chiamando $number adesso. Il codice viene letto due volte.';
  }

  @override
  String get flow_tabMe => 'Io';

  @override
  String get flow_tabSignIn => 'Accedi';

  @override
  String get flow_pathTitle => 'Come vuoi usare Attune?';

  @override
  String get flow_pathJustMeLineFull => 'Un diario privato, quiz e Guarigione, che tu sia single o no.';

  @override
  String flow_pathNotOpen(String country) {
    return 'Non ancora aperto in $country';
  }

  @override
  String get flow_pathFooter => 'Puoi cambiare in qualsiasi momento. Il tuo diario e i tuoi quiz sono tuoi, qualunque cosa scelga.';

  @override
  String get flow_pathAlreadyInvited => 'Ho già ricevuto l\'invito dal mio partner';

  @override
  String get flow_pathGroupSemantics => 'Scegline una su tre';

  @override
  String get flow_pathDatingOffline => 'Gli Incontri richiedono una connessione. Riprova quando sei online.';

  @override
  String get flow_cancel => 'Annulla';

  @override
  String get flow_cancelInviteTitle => 'Vuoi annullare il tuo invito?';

  @override
  String get flow_cancelInviteBody => 'Il tuo codice d\'invito smetterà di funzionare. Il tuo partner non verrà avvisato.';

  @override
  String flow_cancelInviteBodyNamed(String name) {
    return 'Il tuo codice d\'invito smetterà di funzionare. $name non verrà avvisato.';
  }

  @override
  String get flow_cancelInviteConfirm => 'Annulla l\'invito e cambia';

  @override
  String get flow_cancelInviteKeep => 'Mantieni l\'invito';

  @override
  String get flow_pauseDatingTitle => 'Invitare un partner mette in pausa gli Incontri';

  @override
  String get flow_pauseDatingBody => 'Le tue presentazioni si fermano e il tuo profilo Incontri viene nascosto. Nessuno viene avvisato.';

  @override
  String get flow_switchOffline => 'Sei offline. Riprova quando c\'è di nuovo connessione.';

  @override
  String get flow_dobAddTitle => 'Aggiungi la tua data di nascita';

  @override
  String get flow_holdTitle => 'Dobbiamo controllare il tuo account';

  @override
  String get flow_holdBody => 'Non puoi usare Attune mentre lo facciamo. Se pensi che sia un errore, contatta l\'assistenza.';

  @override
  String get flow_holdContact => 'Contatta l\'assistenza';

  @override
  String get flow_deleteMyAccount => 'Elimina il mio account';

  @override
  String get flow_downloadMyData => 'Scarica i miei dati';

  @override
  String get flow_accountNotReady => 'Prima finisci di configurare il tuo account.';

  @override
  String get flow_accountNotReadyAction => 'Finisci la configurazione';

  @override
  String get flow_signOut => 'Esci';

  @override
  String get flow_updateTitle => 'Aggiorna Attune per continuare';

  @override
  String get flow_updateBody => 'Questa versione di Attune non può completare la configurazione del tuo account. Aggiorna l\'app dal tuo app store, poi aprila di nuovo.';

  @override
  String get flow_checkOfflineTitle => 'Non è stato possibile controllare il tuo account';

  @override
  String get flow_checkOfflineBody => 'Controlla la connessione, poi riprova.';

  @override
  String get flow_invitePartnerTitle => 'Invita il tuo partner';

  @override
  String get flow_invitePartnerBody => 'Invia un link. Quando il tuo partner si unisce, il vostro spazio privato si apre.';

  @override
  String get flow_invitePartnerCreate => 'Crea il mio invito';

  @override
  String get flow_invitePartnerLater => 'Invita più tardi';

  @override
  String get flow_invitePartnerDone => 'Fatto';

  @override
  String get flow_pathOpenSpace => 'Sei in uno spazio condiviso. Per usare Attune in un altro modo, concludilo o mettilo prima in pausa.';

  @override
  String get flow_inviteCodeRefused => 'Questo codice non ha funzionato. Potrebbe essere scaduto o già stato usato. Chiedine uno nuovo.';

  @override
  String get flow_inviteCodeAlreadyIn => 'Sei già in uno spazio condiviso, quindi questo invito non può essere usato.';

  @override
  String get flow_inviteCodeOffline => 'Non è stato possibile controllare quel codice. Riprova quando sei online.';

  @override
  String get flow_ageStopAccountBody => 'Devi avere almeno 18 anni per usare Attune. Il tuo account è sospeso.';

  @override
  String get flow_spaceTitle => 'Il tuo spazio';

  @override
  String get flow_settingsTooltip => 'Impostazioni';

  @override
  String get flow_spaceJournal => 'Diario';

  @override
  String get flow_spaceJournalLine => 'Note che solo tu puoi leggere';

  @override
  String get flow_spaceQuizzes => 'Quiz';

  @override
  String get flow_spaceQuizzesLine => 'Brevi, privati, su di te';

  @override
  String get flow_spaceHealing => 'Guarigione';

  @override
  String get flow_spaceHealingLine => 'Dopo una rottura o una perdita';

  @override
  String get flow_firstStartHere => 'Diario personale';

  @override
  String get flow_firstWriteNote => 'Scrivi la tua prima nota';

  @override
  String get flow_firstWriteNoteLine => 'Un posto privato dove mettere in parole la tua giornata e i tuoi pensieri.';

  @override
  String get flow_firstQuiz => 'Dai uno sguardo di 3 minuti a come ti leghi agli altri';

  @override
  String get flow_firstQuizLine => 'Un breve quiz privato su come tendi ad amare e ad appoggiarti agli altri.';

  @override
  String get flow_firstSaved => 'Salvato, solo per te.';

  @override
  String get flow_moreWays => 'Altri modi di usare Attune';

  @override
  String get flow_moreInvite => 'Invita un partner';

  @override
  String get flow_justMeSheetTitle => 'Vuoi usare Attune solo per te?';

  @override
  String get flow_justMeSheetBody => 'Gli Incontri verranno messi in pausa e nascosti. Nessuno viene avvisato. Puoi eliminare il tuo profilo Incontri dalle impostazioni degli Incontri.';

  @override
  String get flow_justMeSheetSwitch => 'Cambia';

  @override
  String get flow_waitWriteNote => 'Scrivi una prima nota';

  @override
  String get flow_waitQuiz => 'Un quiz su di te, per te';

  @override
  String get flow_waitReceipts => 'Quando il tuo partner si unisce, le conferme di lettura sono disattivate. Potrete attivarle più tardi, ciascuno per sé.';

  @override
  String get flow_inviteMenu => 'Opzioni dell\'invito';

  @override
  String get flow_cancelThisInvite => 'Annulla questo invito';

  @override
  String get flow_cancelThisInviteTitle => 'Vuoi annullare questo invito?';

  @override
  String get flow_cancelThisInviteConfirm => 'Annulla l\'invito';

  @override
  String flow_waitReceiptsNamed(String partnerFirstName) {
    return 'Quando il tuo partner si unisce, le conferme di lettura sono disattivate. Tu e $partnerFirstName potrete attivarle più tardi, ciascuno per sé.';
  }

  @override
  String get flow_slotDatingTitle => 'Incontri';

  @override
  String get flow_slotReadyToDate => 'Pronto a\nconoscere qualcuno?';

  @override
  String get flow_slotDatingHow => 'Attune ti presenta fino a 3 persone al giorno, all’ora che scegli tu, e ti dice perché vi ha presentati. Niente swipe e niente sfogliare profili, e potete parlare solo quando dite sì tutti e due.';

  @override
  String get flow_slotDatingBody => 'Fino a 3 presentazioni al giorno. Un match solo quando dite sì entrambi.';

  @override
  String get flow_slotSetUp => 'Configura gli Incontri';

  @override
  String get flow_slotNotReady => 'Non sei pronto? Usa Attune solo per me';

  @override
  String flow_slotNotOpenTitle(String country) {
    return 'Gli Incontri non sono ancora aperti in $country';
  }

  @override
  String flow_slotNotOpenBody(String countries) {
    return 'Gli Incontri sono aperti in $countries. Aggiungiamo i paesi uno alla volta.';
  }

  @override
  String flow_slotChangeCountry(String country) {
    return 'Non sei in $country? Cambia';
  }

  @override
  String get flow_slotChooseCountry => 'Scegli il tuo paese';

  @override
  String get flow_slotClosedTitle => 'Gli Incontri non sono ancora aperti';

  @override
  String get flow_slotClosedBody => 'Aprono un paese alla volta. Nel frattempo trovi qui il tuo diario, i quiz e Guarigione.';

  @override
  String flow_slotGentleWait(String date) {
    return 'Gli Incontri si aprono per te il $date.';
  }

  @override
  String get flow_slotGentleWaitWhy => 'Questa pausa c\'è perché la tua relazione è finita qui. Non è un giudizio su di te.';

  @override
  String get flow_slotHealing => 'Guarigione è qui, se la vuoi';

  @override
  String get flow_slotLocked => 'Gli Incontri sono bloccati';

  @override
  String get flow_slotLockedLine => 'Inserisci il tuo PIN di sicurezza per mostrarli';

  @override
  String get flow_lockTitle => 'Blocco degli Incontri';

  @override
  String get flow_lockSubtitle => 'Chiede il tuo PIN di sicurezza prima di mostrare gli Incontri.';

  @override
  String get flow_slotGentleWaitNoDate => 'Gli Incontri si aprono per te dopo una pausa.';

  @override
  String get flow_pushTurnOn => 'Attiva';

  @override
  String get flow_pushAskR2 => 'Ricevi un avviso quando il tuo partner si unisce';

  @override
  String flow_pushAskR2Named(String name) {
    return 'Ricevi un avviso quando $name si unisce';
  }

  @override
  String get flow_reminderTitle => 'Ricordami di scrivere';

  @override
  String get flow_reminderOff => 'Disattivato';

  @override
  String flow_reminderWhen(String days, String time) {
    return '$days alle $time';
  }

  @override
  String get flow_weekdaysMon => 'Ogni lunedì';

  @override
  String get flow_weekdaysTue => 'Ogni martedì';

  @override
  String get flow_weekdaysWed => 'Ogni mercoledì';

  @override
  String get flow_weekdaysThu => 'Ogni giovedì';

  @override
  String get flow_weekdaysFri => 'Ogni venerdì';

  @override
  String get flow_weekdaysSat => 'Ogni sabato';

  @override
  String get flow_weekdaysSun => 'Ogni domenica';

  @override
  String get flow_weekdayMon => 'Lun';

  @override
  String get flow_weekdayTue => 'Mar';

  @override
  String get flow_weekdayWed => 'Mer';

  @override
  String get flow_weekdayThu => 'Gio';

  @override
  String get flow_weekdayFri => 'Ven';

  @override
  String get flow_weekdaySat => 'Sab';

  @override
  String get flow_weekdaySun => 'Dom';

  @override
  String get flow_reminderSheetTitle => 'Quando vuoi che ti ricordiamo?';

  @override
  String get flow_reminderSwitch => 'Ricordamelo';

  @override
  String get flow_reminderDays => 'Giorni';

  @override
  String get flow_reminderEveryDay => 'Ogni giorno';

  @override
  String get flow_reminderWeekdaysAll => 'Giorni feriali';

  @override
  String get flow_reminderWeekends => 'Fine settimana';

  @override
  String get flow_reminderPickDay => 'Scegli almeno un giorno.';

  @override
  String flow_reminderTimeHint(String start, String end) {
    return '$start - $end';
  }

  @override
  String get flow_reminderDay => 'Giorno';

  @override
  String get flow_reminderTime => 'Ora';

  @override
  String get flow_reminderChangeTime => 'Cambia l\'ora';

  @override
  String get flow_reminderTurnOn => 'Attiva';

  @override
  String get flow_reminderTurnOff => 'Disattiva';

  @override
  String get flow_reminderNeedsPush => 'I promemoria hanno bisogno delle notifiche.';

  @override
  String get flow_reminderTurnOnPush => 'Attiva le notifiche';

  @override
  String get flow_reminderReadFailed => 'Non è stato possibile caricare il tuo promemoria. Riprova.';

  @override
  String flow_reminderQuietHours(String start, String end) {
    return 'I promemoria si possono impostare dalle $start alle $end.';
  }

  @override
  String get flow_howTitle => 'Come usi Attune';

  @override
  String get flow_howSubtitle => 'In una relazione, per conoscere qualcuno, o solo per te';

  @override
  String get flow_howFooter => 'Il tuo diario, i quiz e Guarigione restano tuoi, qualunque cosa scelga. Nessuno viene avvisato quando lo cambi.';

  @override
  String flow_sharedOpenTitle(String name) {
    return 'Sei in uno spazio condiviso con $name';
  }

  @override
  String get flow_yourPartner => 'il tuo partner';

  @override
  String get flow_sharedOpenBody => 'Per usare Attune in un altro modo, concludilo prima. La pausa lo conserva, in sola lettura, fino a 30 giorni.';

  @override
  String get flow_sharedPause => 'Metti in pausa il nostro spazio condiviso';

  @override
  String get flow_sharedEnd => 'Concludi la relazione';

  @override
  String get flow_notNow => 'Non ora';

  @override
  String get flow_joinAlreadyIn => 'Sei già in una relazione su Attune. Concludila prima per unirti a una nuova.';

  @override
  String get flow_joinNotPossible => 'Non è stato possibile collegare questi account. Se pensi che sia un errore, contatta l\'assistenza.';

  @override
  String get flow_joinOwn => 'Questo è il tuo stesso invito. Invialo invece al tuo partner.';

  @override
  String get flow_joinInvalid => 'Non abbiamo trovato quell\'invito. Controlla il codice con la persona che te lo ha inviato.';

  @override
  String get flow_joinTryLater => 'Hai controllato molti codici. Riprova tra un po\'.';

  @override
  String get flow_inviteErrorSignUp => 'Prima finisci di configurare il tuo account, poi riprova.';

  @override
  String get flow_inviteErrorCap => 'Hai già 3 inviti in attesa. Annullane uno prima di inviarne un altro.';

  @override
  String get flow_inviteErrorAgeRequired => 'Prima aggiungi la tua data di nascita, poi invia il tuo invito.';

  @override
  String get flow_inviteErrorTryAgain => 'Non è stato possibile creare il tuo invito. Riprova.';

  @override
  String flow_inviteMsgSimpleOpen(String name) {
    return 'Ciao $name, mi piacerebbe provare Attune insieme a te. È uno spazio privato solo per noi due.';
  }

  @override
  String get flow_inviteMsgSimpleOpenNoName => 'Ciao, mi piacerebbe provare Attune insieme a te. È uno spazio privato solo per noi due.';

  @override
  String flow_inviteMsgSimpleGet(String link) {
    return 'Scarica l\'app: $link';
  }

  @override
  String flow_inviteMsgCasualOpen(String name) {
    return 'Ehi $name! Ho trovato un\'app per coppie e ho pensato a noi. Privata, solo io e te.';
  }

  @override
  String get flow_inviteMsgCasualOpenNoName => 'Ehi! Ho trovato un\'app per coppie e ho pensato a noi. Privata, solo io e te.';

  @override
  String flow_inviteMsgCasualGet(String link) {
    return 'Prendila qui: $link';
  }

  @override
  String flow_inviteMsgPidginOpen(String name) {
    return '$name, proviamo Attune. È uno spazio privato solo per me e te.';
  }

  @override
  String get flow_inviteMsgPidginOpenNoName => 'Proviamo Attune. È uno spazio privato solo per me e te.';

  @override
  String flow_inviteMsgPidginGet(String link) {
    return 'Scaricala: $link';
  }

  @override
  String get flow_inviteMsgTapAgain => 'L\'hai già installata? Tocca di nuovo il link per unirti a me.';

  @override
  String flow_inviteMsgYourCode(String code) {
    return 'Il tuo codice: $code';
  }

  @override
  String get flow_inviteMsgFoundMyself => 'L\'ho trovata io. Ho solo pensato che sarebbe stato bello.';

  @override
  String get flow_inviteCodeServerError => 'Qualcosa è andato storto da parte nostra. Riprova.';

  @override
  String flow_invitePartnerBodyNamed(String name) {
    return 'Invia un link. Quando $name si unisce, il vostro spazio privato si apre.';
  }

  @override
  String get flow_r1NameLabel => 'Il suo nome (facoltativo)';

  @override
  String get flow_r1NameHelper => 'Usato solo nel tuo messaggio e su questo telefono.';

  @override
  String get flow_r1ToneTitle => 'Che tono vuoi dare?';

  @override
  String get flow_r1ToneGroup => 'Scegli uno degli stili del messaggio';

  @override
  String get flow_r1ToneSimple => 'Semplice';

  @override
  String get flow_r1ToneCasual => 'Informale';

  @override
  String get flow_r1TonePidgin => 'Pidgin';

  @override
  String get flow_r1FoundMyselfToggle => 'Aggiungi: \'L\'ho trovata io. Ho solo pensato che sarebbe stato bello.\'';

  @override
  String get flow_r1PreviewTitle => 'Cosa vedrà il tuo partner';

  @override
  String flow_r1PreviewTitleNamed(String name) {
    return 'Cosa vedrà $name';
  }

  @override
  String get flow_r1Making => 'Creazione del tuo invito';

  @override
  String get flow_r1CodePending => '(il tuo codice)';

  @override
  String get flow_r1SendWhatsApp => 'Invia su WhatsApp';

  @override
  String get flow_r1ShareOther => 'Condividi in un altro modo';

  @override
  String get flow_r1ShowQr => 'Mostra il codice QR';

  @override
  String get flow_r1CopyCode => 'Copia il codice';

  @override
  String get flow_r1CodeCopied => 'Codice copiato.';

  @override
  String get flow_r1QrTitle => 'Il tuo codice d\'invito';

  @override
  String get flow_r1QrSemantics => 'Un codice QR per il tuo link d\'invito';

  @override
  String flow_inviteCodeSemantics(String code) {
    return 'Codice d\'invito $code';
  }

  @override
  String flow_ri3Title(String name) {
    return 'Vuoi unirti a $name?';
  }

  @override
  String get flow_ri3TitleUnnamed => 'Vuoi unirti al tuo partner?';

  @override
  String flow_ri3Body(String name) {
    return '$name ti ha invitato in uno spazio privato su Attune.';
  }

  @override
  String get flow_ri3BodyUnnamed => 'Il tuo partner ti ha invitato in uno spazio privato su Attune.';

  @override
  String flow_ri3Button(String name) {
    return 'Unisciti a $name';
  }

  @override
  String get flow_ri3ButtonUnnamed => 'Unisciti';

  @override
  String get flow_joinOtherWay => 'Non è quello che ti aspettavi? Scegli un altro modo di usare Attune';

  @override
  String get flow_joinEnterAgain => 'Inserisci di nuovo il codice';

  @override
  String get flow_joinExpiredTitle => 'Questo invito è scaduto.';

  @override
  String flow_joinExpired(String name) {
    return 'Chiedi a $name di inviartene uno nuovo.';
  }

  @override
  String get flow_joinExpiredUnnamed => 'Chiedi alla persona che lo ha inviato di mandartene uno nuovo.';

  @override
  String flow_joinAskWhatsApp(String name) {
    return 'Chiedi a $name su WhatsApp';
  }

  @override
  String get flow_joinAskWhatsAppUnnamed => 'Chiedi su WhatsApp';

  @override
  String flow_joinExpiredMessage(String name) {
    return 'Ciao $name, il mio invito ad Attune è scaduto. Puoi mandarmene uno nuovo?';
  }

  @override
  String get flow_joinExpiredMessageUnnamed => 'Ciao, il mio invito ad Attune è scaduto. Puoi mandarmene uno nuovo?';

  @override
  String get flow_joinChecking => 'Controllo del tuo invito';

  @override
  String flow_linkedTitle(String couple) {
    return 'Benvenuti, $couple';
  }

  @override
  String flow_linkedBody(String name) {
    return 'Il tuo spazio privato con $name è aperto.';
  }

  @override
  String get flow_linkedBodyUnnamed => 'Il tuo spazio privato con il tuo partner è aperto.';

  @override
  String flow_pushAskR4(String name) {
    return 'Ricevi una notifica quando $name ti scrive';
  }

  @override
  String get flow_pushAskR4Unnamed => 'Ricevi una notifica quando il tuo partner ti scrive';

  @override
  String get flow_inviteErrorNotPossible => 'Non è stato possibile creare il tuo invito. Se pensi che sia un errore, contatta l\'assistenza.';

  @override
  String get flow_guideWaitLine => 'Se ci vuole un po\', ti suggeriremo uno spazio privato di riflessione.';

  @override
  String get flow_guideReflectTitle => 'Uno spazio privato mentre aspetti';

  @override
  String get flow_guideReflectBody => 'Le tue riflessioni restano private, solo tue.';

  @override
  String get flow_guideOpenJournal => 'Apri il tuo diario';

  @override
  String get flow_guideWeekTitle => 'È passata una settimana';

  @override
  String flow_guideWeekBody(String name) {
    return 'Il tuo invito a $name ha esaurito la sua settimana. Cosa vuoi fare?';
  }

  @override
  String get flow_guideWeekBodyUnnamed => 'Il tuo invito al tuo partner ha esaurito la sua settimana. Cosa vuoi fare?';

  @override
  String get flow_guideKeepWaiting => 'Continua ad aspettare';

  @override
  String get flow_guideSendNew => 'Invia un nuovo invito';

  @override
  String get flow_guideSendNewHelper => 'Invialo allo stesso numero o a uno diverso.';

  @override
  String get flow_guideOnMyOwn => 'Per ora uso Attune da solo';

  @override
  String flow_day30(String name) {
    return 'Vuoi inviare a $name un nuovo invito?';
  }

  @override
  String get flow_day30Unnamed => 'Vuoi inviare al tuo partner un nuovo invito?';

  @override
  String get flow_day30Dismiss => 'Chiudi';

  @override
  String get flow_r3SendAgain => 'Invia di nuovo';

  @override
  String flow_invitePartnerNamed(String name) {
    return 'Invita $name';
  }

  @override
  String get aboutUs_title => 'Su di noi';

  @override
  String aboutUs_step(int step, int total) {
    return '$step di $total';
  }

  @override
  String aboutUs_stepSemantics(int step, int total) {
    return 'Domanda $step di $total';
  }

  @override
  String get aboutUs_skip => 'Salta';

  @override
  String get aboutUs_done => 'Fatto';

  @override
  String get aboutUs_save => 'Salva';

  @override
  String get aboutUs_saving => 'Salvataggio…';

  @override
  String get aboutUs_saved => 'Salvato';

  @override
  String get aboutUs_moreAboutBody => 'Ognuno di voi può modificarle. Non vengono mai usate per darvi un punteggio o un tipo.';

  @override
  String aboutUs_moreAboutDraft(String name) {
    return 'Prima che $name si unisca, le tue risposte sono una bozza che solo tu puoi vedere. Quando $name si unisce, le tue risposte diventano il vostro Su di noi condiviso.';
  }

  @override
  String get aboutUs_moreAboutDraftUnnamed => 'Prima che il tuo partner si unisca, le tue risposte sono una bozza che solo tu puoi vedere. Quando il tuo partner si unisce, le tue risposte diventano il vostro Su di noi condiviso.';

  @override
  String get aboutUs_stageQuestion => 'Cosa descrive meglio voi due in questo momento?';

  @override
  String get aboutUs_stageDating => 'Ci frequentiamo';

  @override
  String get aboutUs_stageEngaged => 'Fidanzati';

  @override
  String get aboutUs_stageMarried => 'Sposati';

  @override
  String get aboutUs_stageOther => 'Qualcos\'altro';

  @override
  String get aboutUs_stageEngagedHelper => 'Avete in programma di sposarvi, compreso il periodo dopo la richiesta formale alla famiglia e prima del matrimonio.';

  @override
  String get aboutUs_stageMarriedHelper => 'Qualsiasi tipo di matrimonio: tradizionale, religioso o civile.';

  @override
  String get aboutUs_stageWordsLabel => 'Con parole tue';

  @override
  String get aboutUs_sinceQuestion => 'Quando vi siete messi insieme?';

  @override
  String get aboutUs_sinceWhy => 'Così possiamo ricordare il vostro anniversario. Se non sei sicuro della data esatta, scegline una vicina a qualcosa di memorabile di quel periodo.';

  @override
  String get aboutUs_monthLabel => 'Mese';

  @override
  String get aboutUs_yearLabel => 'Anno';

  @override
  String get aboutUs_dayLabel => 'Giorno';

  @override
  String get aboutUs_monthOptional => 'Mese (facoltativo)';

  @override
  String get aboutUs_dayOptional => 'Giorno (facoltativo)';

  @override
  String get aboutUs_notSure => 'Non sono sicuro';

  @override
  String get aboutUs_sinceChoose => 'Scegli una data';

  @override
  String aboutUs_togetherYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n anni',
      one: '1 anno',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get aboutUs_togetherToday => 'Si comincia oggi';

  @override
  String aboutUs_anniversaryIn(String span) {
    return 'Il vostro prossimo anniversario è tra $span';
  }

  @override
  String get aboutUs_anniversaryIsToday => 'Il vostro anniversario è oggi';

  @override
  String get aboutUs_stageCheerDating => 'Conoscersi è un\'avventura a sé.';

  @override
  String get aboutUs_stageCheerEngaged => 'Una promessa fatta. Alla strada che avete davanti.';

  @override
  String get aboutUs_stageCheerMarried => 'Due vite, una storia. A ogni capitolo.';

  @override
  String get aboutUs_stageCheerOther => 'Ogni relazione è una storia a sé. Anche la vostra.';

  @override
  String get aboutUs_livingCheerTogether => 'Una casa condivisa, e tutti i momenti di ogni giorno che ci vivono dentro.';

  @override
  String get aboutUs_livingCheerNearby => 'Vicini, ognuno con un piccolo spazio proprio.';

  @override
  String get aboutUs_livingCheerFar => 'A chilometri di distanza, eppure vicini.';

  @override
  String get aboutUs_cheerNew => 'Ogni storia comincia da qualche parte. Alla vostra.';

  @override
  String get aboutUs_cheerYears => 'Guardate quanta strada avete fatto insieme.';

  @override
  String get aboutUs_cheerFive => 'Anni passati a scegliervi.';

  @override
  String get aboutUs_cheerDecade => 'Dieci anni e più. È qualcosa da festeggiare.';

  @override
  String get aboutUs_sinceSuggestions => 'Date suggerite';

  @override
  String get aboutUs_errorFuture => 'Quella data è nel futuro.';

  @override
  String get aboutUs_errorNoSuchDate => 'Controlla giorno e mese.';

  @override
  String get aboutUs_errorNeedsYear => 'Scegli un anno.';

  @override
  String get aboutUs_marryQuestion => 'In che anno vi siete sposati?';

  @override
  String aboutUs_ceremonyN(int n) {
    return 'Cerimonia $n';
  }

  @override
  String get aboutUs_ceremonyLabelGroup => 'Che tipo di cerimonia? (facoltativo)';

  @override
  String get aboutUs_labelCustomary => 'Tradizionale';

  @override
  String get aboutUs_labelChurch => 'In chiesa';

  @override
  String get aboutUs_labelMosque => 'In moschea';

  @override
  String get aboutUs_labelCivil => 'Civile';

  @override
  String get aboutUs_labelOther => 'Altro';

  @override
  String get aboutUs_addCeremony => 'Avete avuto più di una cerimonia? Aggiungine un\'altra';

  @override
  String get aboutUs_removeCeremony => 'Rimuovi questa cerimonia';

  @override
  String get aboutUs_livingQuestion => 'Come vivete voi due?';

  @override
  String get aboutUs_livingTogether => 'Insieme';

  @override
  String get aboutUs_livingApartNearby => 'Separati, ma vicini';

  @override
  String get aboutUs_livingLongDistance => 'A distanza';

  @override
  String get aboutUs_livingWhy => 'Così piani, mappe e promemoria si adattano a come vivete.';

  @override
  String get aboutUs_childrenQuestion => 'Ci sono figli nella vostra vita insieme?';

  @override
  String get aboutUs_childrenNo => 'No';

  @override
  String get aboutUs_childrenYes => 'Sì';

  @override
  String get aboutUs_childrenExpecting => 'Ne stiamo aspettando uno';

  @override
  String get aboutUs_childrenPreferNot => 'Preferisco non dirlo';

  @override
  String get aboutUs_childrenWhy => 'Così idee e promemoria si adattano alla vostra famiglia.';

  @override
  String get aboutUs_anniversaryQuestion => 'Vuoi che vi ricordiamo il vostro anniversario?';

  @override
  String get aboutUs_anniversarySwitch => 'Ricordacelo';

  @override
  String get aboutUs_anniversaryTogether => 'Il giorno in cui vi siete messi insieme';

  @override
  String aboutUs_anniversaryCeremony(String label, String year) {
    return 'Cerimonia $label, $year';
  }

  @override
  String aboutUs_anniversaryCeremonyPlain(String year) {
    return 'Cerimonia, $year';
  }

  @override
  String get aboutUs_anniversaryWhatDay => 'Che giorno era?';

  @override
  String get aboutUs_rowSince => 'Insieme dal';

  @override
  String get aboutUs_rowStage => 'La vostra relazione';

  @override
  String get aboutUs_rowCeremonies => 'Le vostre cerimonie';

  @override
  String get aboutUs_rowLiving => 'Come vivete';

  @override
  String get aboutUs_rowChildren => 'Figli';

  @override
  String get aboutUs_rowAnniversary => 'Promemoria dell\'anniversario';

  @override
  String get aboutUs_notAnswered => 'Ancora senza risposta';

  @override
  String get aboutUs_anniversaryOff => 'Disattivato';

  @override
  String aboutUs_ceremonyLine(String label, String year) {
    return '$label, $year';
  }

  @override
  String aboutUs_changedBy(String name) {
    return 'Modificato da $name';
  }

  @override
  String get aboutUs_changedByYou => 'Modificato da te';

  @override
  String get aboutUs_changedByPartner => 'Modificato dal tuo partner';

  @override
  String get aboutUs_footer => 'Ognuno di voi può modificarle. Non vengono mai usate per darvi un punteggio o un tipo.';

  @override
  String aboutUs_readOnlyUntil(String date) {
    return 'Puoi leggerlo fino al $date.';
  }

  @override
  String get aboutUs_pendingSync => 'Salvato su questo telefono. Verrà condiviso quando sarai di nuovo online.';

  @override
  String get aboutUs_loadFailed => 'Non è stato possibile caricare Su di noi. Controlla la connessione e riprova.';

  @override
  String get aboutUs_answerQuestions => 'Rispondi ad alcune domande';

  @override
  String get aboutUs_rowEditHint => 'Modifica';

  @override
  String get aboutUs_errorAnniversaryNeedsDay => 'Il promemoria dell\'anniversario ha bisogno della data completa. Scegli il giorno, oppure disattiva prima il promemoria.';

  @override
  String get aboutUs_errorReadOnly => 'Su di noi non può essere modificato in questo momento.';

  @override
  String get aboutUs_errorWordsTooLong => 'Usa al massimo 40 caratteri.';

  @override
  String get aboutUs_cardTitle => 'Su di noi';

  @override
  String aboutUs_cardBody(String name) {
    return 'Poche domande semplici su voi due. Puoi saltarne qualsiasi. $name vede le tue risposte dopo essersi unito.';
  }

  @override
  String get aboutUs_cardBodyUnnamed => 'Poche domande semplici su voi due. Puoi saltarne qualsiasi. Il tuo partner vede le tue risposte dopo essersi unito.';

  @override
  String aboutUs_chatCardBody(String couple) {
    return 'Poche risposte veloci perché piani, promemoria e idee si adattino a $couple.';
  }

  @override
  String get aboutUs_chatCardBodyUnnamed => 'Poche risposte veloci perché piani, promemoria e idee si adattino alla vostra relazione.';

  @override
  String get aboutUs_chatCardHidden => 'Nascosto. Su di noi resta in Impostazioni, sotto La vostra relazione.';

  @override
  String get aboutUs_settingsSubtitle => 'Quando vi siete messi insieme, dove vivete e altro';

  @override
  String get aboutUs_reminderFollows => 'Questo promemoria segue Su di noi';

  @override
  String get aboutUs_reminderChange => 'Modifica in Su di noi';

  @override
  String get aboutUs_reminderStopTitle => 'Il promemoria del vostro anniversario si fermerà';

  @override
  String get aboutUs_reminderStopBody => 'Segue la data di questa cerimonia. Può invece seguire il giorno in cui vi siete messi insieme.';

  @override
  String get aboutUs_reminderStopOff => 'Disattivalo';

  @override
  String get aboutUs_reminderOffline => 'Non è stato possibile controllare questo promemoria. Controlla la connessione e riprova.';

  @override
  String get aboutUs_reminderTimes => 'Orari del promemoria e nota';

  @override
  String get aboutUs_reminderLocked => 'La sua data, il titolo e il tipo seguono Su di noi.';

  @override
  String get aboutUs_anniversaryHandMade => 'Hai già un promemoria dell\'anniversario, quindi non ne aggiungiamo un altro.';

  @override
  String get flow_dormantTitle => 'Ti diamo il benvenuto in Attune';

  @override
  String get flow_dormantBody => 'Prepariamo tutto per te.';

  @override
  String get flow_dormantNew => 'Sono nuovo su Attune';

  @override
  String get flow_dormantUsedBefore => 'Hai già usato Attune con questo numero? Contatta l\'assistenza';

  @override
  String get flow_dormantFailed => 'Non siamo riusciti a raggiungere Attune. Controlla la connessione e riprova.';

  @override
  String get flow_dormantTryLater => 'Troppi tentativi. Riprova tra un\'ora.';

  @override
  String get flow_dormantExpired => 'Ci è voluto troppo tempo. Inserisci di nuovo il tuo numero.';

  @override
  String get flow_freshStartTitle => 'Ancora un codice per finire';

  @override
  String flow_freshStartBody(String phone) {
    return 'Invieremo un nuovo codice a $phone.';
  }

  @override
  String get flow_freshStartSend => 'Invia il codice';

  @override
  String get flow_dobSettingsTitle => 'Data di nascita';

  @override
  String get flow_dobSettingsSubtitle => 'Si vede solo la tua età, mai la data';

  @override
  String flow_dobSettingsAge(int age) {
    return 'La tua età: $age';
  }

  @override
  String get flow_dobSettingsNoAge => 'Non abbiamo ancora la tua data di nascita.';

  @override
  String flow_dobSettingsFixUntil(String date) {
    return 'Se è sbagliata, puoi correggerla una sola volta, fino al $date.';
  }

  @override
  String get flow_dobSettingsContact => 'Per cambiarla, contatta l\'assistenza.';

  @override
  String get flow_dobSettingsFix => 'Correggi un errore';

  @override
  String get flow_dobFixTitle => 'Correggi la tua data di nascita';

  @override
  String get flow_dobFixSaved => 'Salvato.';

  @override
  String get flow_dobSettingsLoadFailed => 'Non è stato possibile caricarlo. Controlla la connessione e riprova.';

  @override
  String get support_childReportTitle => 'Segnala una preoccupazione per un minore';

  @override
  String get support_childReportSubtitle => 'Una persona del nostro team legge ogni segnalazione';

  @override
  String get support_childReportBody => 'Dicci cosa hai visto e dove. Una persona del nostro team legge ogni segnalazione. Se un minore è in pericolo in questo momento, chiama il numero di emergenza locale.';

  @override
  String get support_childReportWhere => 'Dove l\'hai visto?';

  @override
  String get support_childReportChat => 'Chat';

  @override
  String get support_childReportStories => 'Storie';

  @override
  String get support_childReportOpinions => 'Opinioni';

  @override
  String get support_childReportDating => 'Incontri';

  @override
  String get support_childReportElsewhere => 'Altrove';

  @override
  String get support_childReportDetails => 'Cosa hai visto?';

  @override
  String get support_childReportNoScreenshot => 'Per favore non fare screenshot, non salvare e non inoltrare nulla di ciò che hai visto. Dicci dove si trova e lo troveremo noi.';

  @override
  String support_childReportCount(int count, int max) {
    return '$count di $max';
  }

  @override
  String get support_childReportSend => 'Invia la segnalazione';

  @override
  String get support_childReportThanks => 'Grazie. Abbiamo ricevuto la tua segnalazione.';

  @override
  String support_childReportLimit(String email) {
    return 'Hai inviato 5 segnalazioni oggi. Per dirci di più, scrivi a $email.';
  }

  @override
  String get support_childReportFailed => 'Non è stato possibile inviarla. Controlla la connessione e riprova.';

  @override
  String get support_childReportDone => 'Fatto';

  @override
  String get support_childReportTooLong => 'Il testo è troppo lungo. Usa al massimo 2.000 caratteri.';

  @override
  String support_childReportInvalid(String email) {
    return 'Non è stato possibile inviarla così com\'è scritta. Accorciala e riprova, oppure scrivi a $email.';
  }

  @override
  String get support_resourcesTitle => 'Risorse di supporto';

  @override
  String get support_resourcesIntro => 'Se qualcosa non ti sembra sicuro, questi contatti e queste risorse per pianificare la tua sicurezza possono esserti utili.';

  @override
  String get support_resourcesNoEmergencyService => 'Attune non può valutare un\'emergenza né contattare aiuto per te.';

  @override
  String get support_quickExit => 'Uscita rapida';

  @override
  String get support_quickExitHowTitle => 'Come funziona Esci subito';

  @override
  String get support_quickExitHow => 'Attune viene coperta subito. Dietro la copertura cancella ciò che conserva su questo telefono: il widget della schermata Home e il piano nella schermata di blocco, le mappe e i segnaposto salvati, e le immagini delle storie. La prossima volta che Attune si apre, chiede il tuo PIN di sicurezza se ne hai impostato uno. Su Android, Attune si chiude anche. Su iPhone, scorri verso l\'alto per uscire.';

  @override
  String get support_quickExitBody => 'Tocca per uscire dall\'app e mostrare una schermata neutra.';

  @override
  String get support_exitNow => 'Esci subito';

  @override
  String get support_notNow => 'Non è rilevante adesso';

  @override
  String support_helpFor(String country) {
    return 'Aiuto per $country';
  }

  @override
  String get support_changeCountry => 'Cambia';

  @override
  String support_changeCountryLabel(String country) {
    return 'Cambia paese. Ora si vede $country';
  }

  @override
  String get support_chooseCountry => 'Scegli il tuo paese per vedere gli aiuti vicino a te.';

  @override
  String get support_chooseCountryButton => 'Scegli un paese';

  @override
  String get support_loading => 'Cerco aiuto vicino a te';

  @override
  String get support_emergencyHeading => 'In caso di emergenza';

  @override
  String get support_anywhereHeading => 'Ovunque nel mondo';

  @override
  String get support_categoryEmergency => 'Emergenza';

  @override
  String get support_categoryDv => 'Violenza domestica';

  @override
  String get support_categoryCrisis => 'Qualcuno con cui parlare adesso';

  @override
  String get support_categorySexualAssault => 'Violenza sessuale';

  @override
  String get support_categorySextortion => 'Minacce di diffondere immagini';

  @override
  String get support_categoryChildSafety => 'Un minore a rischio';

  @override
  String get support_categoryYouth => 'Per i giovani';

  @override
  String get support_categoryLgbtqLegal => 'LGBTQ+ e aiuto legale';

  @override
  String get support_categoryGrief => 'Lutto';

  @override
  String get support_categoryPerinatal => 'Gravidanza e dopo il parto';

  @override
  String get support_categoryAddiction => 'Alcol, droghe e gioco d\'azzardo';

  @override
  String get support_categoryFinancialControl => 'Denaro e controllo';

  @override
  String get support_notPolice => 'Non la polizia';

  @override
  String get support_police => 'Polizia';

  @override
  String support_call(String number) {
    return 'Chiama $number';
  }

  @override
  String support_text(String number) {
    return 'Invia un SMS a $number';
  }

  @override
  String get support_whatsapp => 'WhatsApp';

  @override
  String get support_website => 'Sito web';

  @override
  String support_callConfirmTitle(String number) {
    return 'Vuoi chiamare $number?';
  }

  @override
  String get support_callConfirmBody => 'Le chiamate possono comparire nella cronologia chiamate del tuo telefono.';

  @override
  String get support_callConfirmCall => 'Chiama';

  @override
  String support_textConfirmTitle(String number) {
    return 'Vuoi inviare un SMS a $number?';
  }

  @override
  String get support_textConfirmBody => 'I messaggi possono restare sul tuo telefono.';

  @override
  String support_linkConfirmTitle(String site) {
    return 'Vuoi aprire $site?';
  }

  @override
  String get support_linkConfirmBody => 'Può comparire nella cronologia del tuo browser.';

  @override
  String get support_open => 'Apri';

  @override
  String get support_cancel => 'Annulla';

  @override
  String support_unsupported(String country) {
    return 'Non abbiamo ancora un elenco verificato per $country.';
  }

  @override
  String support_noFocusList(String country) {
    return 'Non abbiamo ancora un elenco verificato per questo in $country.';
  }

  @override
  String get support_findHelpline => 'Trova una linea di aiuto';

  @override
  String get support_localEmergency => 'In caso di emergenza, chiama il numero di emergenza locale.';

  @override
  String get support_griefTitle => 'Supporto per il lutto';

  @override
  String get support_youthTitle => 'Supporto per i giovani';

  @override
  String get support_writeInJournal => 'Scrivine nel tuo diario';

  @override
  String get support_settingsTitle => 'Trova supporto';

  @override
  String get support_settingsSubtitle => 'Linee di aiuto per dove ti trovi';

  @override
  String get support_cannotOpen => 'Non si è aperto qui. Provalo da un altro telefono o da un computer.';

  @override
  String get flow_healingChoiceTitle => 'Cos\'è successo?';

  @override
  String get flow_healingBreakup => 'Una rottura';

  @override
  String get flow_healingLoss => 'È morta una persona che amo';

  @override
  String get support_whatsappConfirmBody => 'La chat può restare in WhatsApp sul tuo telefono.';

  @override
  String get support_back => 'Indietro';

  @override
  String get opinions_filterContactInfo => 'Numeri di telefono, email, link e nomi utente non possono comparire in Opinioni. Possono identificare te o un\'altra persona. Toglili e pubblica di nuovo.';

  @override
  String get opinions_filterSlur => 'Contiene una parola che attacca le persone per ciò che sono. Opinioni non la consente.';

  @override
  String get opinions_filterExplicit => 'Opinioni non consente contenuti sessuali. Puoi descrivere cos\'è successo senza parole esplicite.';

  @override
  String get opinions_filterQuoted => 'Il commento a cui stai rispondendo non può essere citato in Opinioni. Le tue parole vanno bene. Chiudi la risposta e pubblica di nuovo.';

  @override
  String get opinions_filterPollOption => 'È in una delle opzioni del tuo sondaggio.';

  @override
  String get support_needSupportNow => 'Hai bisogno di supporto adesso?';

  @override
  String get opinions_reportAtRisk => 'Qualcuno potrebbe essere in pericolo';

  @override
  String get opinions_atRiskThanks => 'Grazie. Una persona del nostro team lo guarderà presto. Se qualcuno è in pericolo adesso, chiama il numero di emergenza locale.';

  @override
  String get opinions_atRiskSeeNumbers => 'Vedi i numeri di emergenza';

  @override
  String get opinions_atRiskClose => 'Chiudi';

  @override
  String get opinions_reportFailed => 'Non è stato possibile inviare la tua segnalazione. Riprova.';

  @override
  String get opinions_reportSent => 'Grazie. La tua segnalazione è stata inviata.';

  @override
  String get opinions_reportSending => 'Invio della tua segnalazione';

  @override
  String get journal_supportCardBody => 'Se le cose ti sembrano pesanti in questo momento, non devi portarle da solo. Il supporto è qui se lo vuoi.';

  @override
  String get journal_supportSeeSupport => 'Vedi il supporto';

  @override
  String get journal_supportNotNow => 'Non ora';

  @override
  String get journal_supportPatternsAway => 'Gli schemi torneranno qui più tardi';

  @override
  String get journal_supportPatternsAwayBody => 'Le tue voci sono salvate e restano private, solo tue.';

  @override
  String get journalPurpose_title => 'Per cosa vorresti usare questo diario?';

  @override
  String get journalPurpose_hint => 'La tua prima voce partirà da una domanda adatta. Qui nulla viene condiviso.';

  @override
  String get journalPurpose_understand => 'Per capire me stesso';

  @override
  String get journalPurpose_workThrough => 'Per elaborare qualcosa';

  @override
  String get journalPurpose_patterns => 'Per notare i miei schemi';

  @override
  String get journalPurpose_skip => 'Salta';

  @override
  String get journalStart_title => 'Da dove parti';

  @override
  String get journalStart_bodyNone => 'Un breve quiz può dare ai tuoi schemi un punto di partenza. Sta a te.';

  @override
  String get journalStart_bodySome => 'Dai tuoi quiz.';

  @override
  String get journalStart_lovingOffer => 'Cosa ti fa sentire amato';

  @override
  String get journalStart_lovingOfferHint => 'Cinque valutazioni, meno di un minuto';

  @override
  String get journalStart_attachmentOffer => 'Stile di attaccamento';

  @override
  String get journalStart_attachmentOfferHint => '25 domande, circa 5 minuti';

  @override
  String journalStart_lovingLine(String ways) {
    return 'Cosa ti fa sentire amato: $ways.';
  }

  @override
  String journalStart_lovingLineLittle(String ways) {
    return 'Cosa ti fa sentire amato, un po\': $ways.';
  }

  @override
  String journalStart_attachmentLine(String sentence) {
    return 'Come tendi a creare legami: $sentence';
  }

  @override
  String get journalStart_seeMore => 'Vedi di più';

  @override
  String get journalStart_loading => 'Caricamento di da dove parti';

  @override
  String get dating_gentleWaitTitle => 'Prima di cominciare';

  @override
  String dating_gentleWaitBody(String endDate, String openDate) {
    return 'La tua relazione su Attune è finita il $endDate. Gli Incontri si aprono per te il $openDate, quando il vostro spazio condiviso si chiude. Se lo chiudete entrambi prima, gli Incontri si aprono allora.';
  }

  @override
  String get dating_gentleWaitNotJudgement => 'Questa pausa c\'è perché la tua relazione è finita qui. Non è un giudizio su di te.';

  @override
  String get dating_gentleWaitQuestionsTitle => 'Tre domande, solo per te';

  @override
  String get dating_gentleWaitQuestionsHint => 'Solo tu puoi vederle, e non viene dato nessun punteggio.';

  @override
  String get dating_gentleWaitQuestion1 => 'Cosa vuoi portare con te nella tua prossima relazione?';

  @override
  String get dating_gentleWaitQuestion2 => 'Cosa speri adesso?';

  @override
  String get dating_gentleWaitQuestion3 => 'Come capirai se hai bisogno di più tempo?';

  @override
  String dating_gentleWaitAnswerCount(int count, int max) {
    return '$count di $max caratteri';
  }

  @override
  String get dating_gentleWaitSave => 'Salva le mie risposte';

  @override
  String get dating_gentleWaitSaved => 'Le tue risposte sono salvate.';

  @override
  String get dating_gentleWaitHealing => 'Guarigione è qui se la vuoi. Esiste per aiutare, e non è mai obbligatoria.';

  @override
  String get dating_gentleWaitSetUp => 'Configura ora gli Incontri';

  @override
  String get dating_offline => 'Sei offline. Gli Incontri richiedono una connessione.';

  @override
  String get dating_connectToSave => 'Collegati per salvare questa risposta.';

  @override
  String get dating_errorGeneric => 'Qualcosa è andato storto. Riprova.';

  @override
  String get dating_retry => 'Riprova';

  @override
  String get dating_gentleWaitClear => 'Cancella le mie risposte';

  @override
  String get dating_gentleWaitCleared => 'Le tue risposte sono cancellate.';

  @override
  String get dating_gentleWaitBusy => 'Ci sta mettendo un po\' più del solito. Le tue risposte sono ancora qui, quindi riprova tra un attimo.';

  @override
  String get dating_busy => 'Ci sta mettendo un po\' più del solito. Riprova tra un attimo.';

  @override
  String get dating_gentleWaitClearBusy => 'Ci sta mettendo un po\' più del solito. Prova a cancellarle di nuovo tra un attimo.';

  @override
  String dating_gentleWaitBodyNoShortcut(String endDate, String openDate) {
    return 'La tua relazione su Attune è finita il $endDate. Gli Incontri si aprono per te il $openDate.';
  }

  @override
  String get dating_unlockButton => 'Inserisci il mio PIN';

  @override
  String get dating_sectionReverify => 'Conferma che sei tu su questo telefono per vedere gli Incontri.';

  @override
  String get dating_gentleWaitNotEligible => 'Gli Incontri non sono disponibili su questo account al momento, quindi le tue risposte non sono state salvate.';

  @override
  String get dating_countryUk => 'il Regno Unito';

  @override
  String dating_countryWithRegions(String country, String regions) {
    return '$country ($regions)';
  }

  @override
  String dating_sectionNotOpen(String country) {
    return 'Gli Incontri non sono ancora aperti in $country.';
  }

  @override
  String dating_sectionRegionOpenOnly(String regions) {
    return 'Per ora gli Incontri sono aperti in $regions.';
  }

  @override
  String get dating_tellMe => 'Avvisami quando arrivano';

  @override
  String dating_tellMeRegion(String region) {
    return 'Avvisami quando si aprono in $region';
  }

  @override
  String get dating_tellMeDone => 'Ti avviseremo. Puoi disattivarlo in Impostazioni.';

  @override
  String get dating_tellMeOff => 'Disattiva questo avviso';

  @override
  String dating_notOpenTitle(String country) {
    return 'Gli Incontri non sono ancora aperti in $country';
  }

  @override
  String dating_notOpenBody(String countries) {
    return 'Attune apre gli Incontri un paese alla volta, così possiamo mantenerli sicuri e ben curati. Ora sono aperti in $countries.';
  }

  @override
  String dating_notOpenRegionTitle(String regions) {
    return 'Per ora gli Incontri sono aperti in $regions';
  }

  @override
  String get dating_notOpenRegionBody => 'Apriremo le altre regioni appena potremo prendercene cura bene.';

  @override
  String get dating_justForMe => 'Usa Attune solo per me';

  @override
  String get dating_sectionNotStarted => 'Conosci qualche persona al giorno. Solo quando c\'è reciprocità.';

  @override
  String get dating_sectionFinish => 'Finisci di configurare gli Incontri';

  @override
  String dating_sectionFirstDrop(String date, String time) {
    return 'Le tue prime presentazioni arrivano il $date alle $time.';
  }

  @override
  String get dating_sectionActive => 'Gli Incontri sono attivi. Le tue presentazioni compariranno qui.';

  @override
  String get dating_sectionPaused => 'Gli Incontri sono in pausa. Nessuna nuova persona ti vede.';

  @override
  String get dating_resume => 'Riprendi';

  @override
  String get dating_sectionPausedRelationship => 'Gli Incontri sono in pausa finché hai uno spazio condiviso su Attune.';

  @override
  String dating_sectionSameGenderNote(String country) {
    return 'Le presentazioni tra persone dello stesso genere non sono disponibili in $country al momento. Abbiamo rimosso questa scelta dal tuo profilo.';
  }

  @override
  String get dating_why => 'Perché?';

  @override
  String dating_whyBody(String country) {
    return 'In $country, le relazioni tra persone dello stesso genere possono comportare rischi legali, e delle persone sono state prese di mira tramite le app di incontri, anche da persone che conoscevano. Finché non potremo proteggere le persone come si deve qui, Attune presenta tra loro solo uomini e donne. Nulla di ciò che scegli qui viene conservato se non continui. Riesamineremo la questione dopo una consulenza legale e il confronto con i gruppi locali.';
  }

  @override
  String get dating_close => 'Chiudi';

  @override
  String get dating_chooseAgain => 'Scegli di nuovo';

  @override
  String get dating_sectionAway => 'Gli Incontri sono nascosti mentre sei via.';

  @override
  String get dating_sectionRestricted => 'Il tuo account Incontri è limitato. Il resto di Attune funziona come al solito.';

  @override
  String get dating_sectionHold => 'Il tuo profilo Incontri è in pausa mentre controlliamo una cosa.';

  @override
  String get dating_sectionAgeReview => 'Dobbiamo confermare la tua età prima che tu possa usare gli Incontri.';

  @override
  String get dating_sectionUnavailable => 'Gli Incontri non sono disponibili su questo account al momento.';

  @override
  String get dating_sectionLockedLabel => 'Incontri, bloccati';

  @override
  String get dating_settingsTitle => 'Impostazioni degli Incontri';

  @override
  String get dating_settingsNotice => 'Avvisami quando si aprono gli Incontri';

  @override
  String get dating_settingsClearReflection => 'Cancella le mie risposte alle tre domande';

  @override
  String get dating_errorPathNotDating => 'Scegli Incontri in Come usi Attune per continuare.';

  @override
  String get dating_openHowYouUse => 'Come usi Attune';

  @override
  String get dating_errorResumeGates => 'Gli Incontri non possono riprendere su questo account al momento.';

  @override
  String get dating_errorConsent => 'Accetta di nuovo i termini degli Incontri per continuare.';

  @override
  String get dating_errorIncomplete => 'Prima finisci di configurare gli Incontri.';

  @override
  String get dating_errorRateLimited => 'Lo hai fatto molte volte oggi. Riprova domani.';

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
  String get dating_side_gh_tema => 'Tema e Ashaiman';

  @override
  String get dating_side_gh_kumasi => 'Kumasi';

  @override
  String get dating_side_gh_outside_kumasi => 'Fuori da Kumasi';

  @override
  String get dating_region_gb_tlc => 'Nord-Est';

  @override
  String get dating_region_gb_tld => 'Nord-Ovest';

  @override
  String get dating_region_gb_tle => 'Yorkshire e Humber';

  @override
  String get dating_region_gb_tlf => 'East Midlands';

  @override
  String get dating_region_gb_tlg => 'West Midlands';

  @override
  String get dating_region_gb_tlh => 'Inghilterra orientale';

  @override
  String get dating_region_gb_tli => 'Londra';

  @override
  String get dating_region_gb_tlj => 'Sud-Est';

  @override
  String get dating_region_gb_tlk => 'Sud-Ovest';

  @override
  String get dating_region_gb_tll => 'Galles';

  @override
  String get dating_region_gb_tlm => 'Scozia';

  @override
  String get dating_region_gb_tln => 'Irlanda del Nord';

  @override
  String get dating_noticeNotEligible => 'Non possiamo configurarlo su questo account.';

  @override
  String get dating_faith_christian => 'Cristianesimo';

  @override
  String get dating_faith_muslim => 'Islam';

  @override
  String get dating_faith_traditional => 'Religione tradizionale';

  @override
  String get dating_faith_hindu => 'Induismo';

  @override
  String get dating_faith_sikh => 'Sikhismo';

  @override
  String get dating_faith_jewish => 'Ebraismo';

  @override
  String get dating_faith_buddhist => 'Buddismo';

  @override
  String get dating_faith_other => 'Altro';

  @override
  String get dating_faith_none => 'Nessuna';

  @override
  String get dating_faith_prefer_not_to_say => 'Preferisco non dirlo';

  @override
  String get dating_denomination_catholic => 'Cattolicesimo';

  @override
  String get dating_denomination_anglican => 'Anglicanesimo';

  @override
  String get dating_denomination_methodist => 'Metodismo';

  @override
  String get dating_denomination_presbyterian => 'Presbiterianesimo';

  @override
  String get dating_denomination_pentecostal_charismatic => 'Pentecostalismo o movimento carismatico';

  @override
  String get dating_denomination_seventh_day_adventist => 'Avventismo del settimo giorno';

  @override
  String get dating_denomination_other_christian => 'Altre confessioni cristiane';

  @override
  String get dating_denomination_church_of_england_anglican => 'Chiesa d\'Inghilterra o anglicana';

  @override
  String get dating_denomination_orthodox => 'Ortodossia';

  @override
  String dating_stepOf(int n, int total) {
    return 'Passo $n di $total';
  }

  @override
  String get dating_skip => 'Salta';

  @override
  String get dating_continue => 'Continua';

  @override
  String get dating_notAvailableHere => 'Questa scelta non è disponibile qui.';

  @override
  String get dating_contactFilter => 'I recapiti non possono comparire sul tuo profilo. Potete scambiarli in una chat quando siete pronti entrambi.';

  @override
  String get dating_kindnessFilter => 'Riformula, per favore, in modo che sia gentile con tutti.';

  @override
  String get dating_countryChangeLimited => 'Puoi cambiare il paese dei tuoi Incontri una volta ogni 30 giorni.';

  @override
  String get dating_howTitle => 'Come funzionano gli Incontri';

  @override
  String get dating_how1 => 'Fino a 3 presentazioni al giorno, a un\'ora che scegli tu.';

  @override
  String get dating_how2 => 'Dire \'Mi interessa\' è privato. Fate match solo quando vi interessate entrambi.';

  @override
  String get dating_how3 => 'Le chat degli Incontri sono separate dal resto di Attune. I numeri di telefono restano nascosti finché non scegliete entrambi di scambiarli.';

  @override
  String get dating_how4 => 'Prima della tua prima presentazione, un breve selfie video verifica la tua età e che le tue foto siano tue. Il video viene eliminato subito.';

  @override
  String get dating_how5 => 'Aggiungerai almeno 2 foto e risponderai a 2 brevi domande.';

  @override
  String dating_how6(String date) {
    return 'Le tue prime presentazioni possono arrivare dal $date.';
  }

  @override
  String dating_how7(String countries) {
    return 'Gli Incontri sono aperti in $countries.';
  }

  @override
  String get dating_how8 => 'La configurazione usa circa 15 MB di dati, soprattutto per la verifica video.';

  @override
  String get dating_setUpLater => 'Configura più tardi';

  @override
  String get dating_justMeDone => 'Sei su \'Solo per me\'.';

  @override
  String get dating_undo => 'Annulla';

  @override
  String get dating_lookingTitle => 'Che cosa cerchi?';

  @override
  String get dating_intentMarriage => 'Il matrimonio';

  @override
  String get dating_intentCommitted => 'Una relazione seria';

  @override
  String get dating_intentCompanionship => 'Compagnia, ai miei tempi';

  @override
  String get dating_intentNotSure => 'Non lo so ancora';

  @override
  String get dating_timelineQ => 'Quando ti piacerebbe sposarti?';

  @override
  String get dating_timelineSoon => 'Entro uno o due anni';

  @override
  String get dating_timelineFew => 'Tra qualche anno';

  @override
  String get dating_timelineNone => 'Nessun momento preciso';

  @override
  String get dating_timelineShow => 'Mostralo sul mio profilo';

  @override
  String get dating_attestation => 'Non sono sposato in nessuna forma (tradizionale, religiosa o civile), non sono separato da un coniuge e non sono in una relazione.';

  @override
  String get dating_attestationHelper => 'Gli Incontri su Attune sono per le persone libere di iniziare una relazione.';

  @override
  String get dating_attestationError => 'Conferma di essere libero di iniziare una relazione.';

  @override
  String get dating_separatedLink => 'Sono separato ma non divorziato';

  @override
  String get dating_separatedSheet => 'Gli Incontri non sono ancora aperti per te. Quando il tuo divorzio sarà definitivo, sarai il benvenuto. Attune solo per me è aperto per te fin da ora.';

  @override
  String get dating_marriedBefore => 'Sposato in passato? (facoltativo)';

  @override
  String get dating_maritalNever => 'Mai';

  @override
  String get dating_maritalDivorced => 'Divorziato';

  @override
  String get dating_maritalWidowed => 'Vedovo';

  @override
  String get dating_maritalShow => 'Mostralo sul mio profilo';

  @override
  String get dating_whereTitle => 'Dove ti trovi?';

  @override
  String get dating_countryLabel => 'Paese';

  @override
  String get dating_regionLabel => 'Regione';

  @override
  String get dating_countryNotListed => 'Il mio paese non è nell\'elenco';

  @override
  String dating_regionClosed(String regions) {
    return 'Per ora gli Incontri sono aperti in $regions. Apriremo le altre regioni appena potremo prendercene cura bene.';
  }

  @override
  String dating_sideLabel(String region) {
    return 'Quale lato di $region? (facoltativo)';
  }

  @override
  String get dating_sideEither => 'Indifferente';

  @override
  String get dating_scopeQ => 'Fino a che distanza vuoi conoscere persone?';

  @override
  String get dating_scopeSide => 'Il mio lato';

  @override
  String get dating_scopeRegion => 'La mia regione';

  @override
  String dating_scopeCountry(String country) {
    return 'Ovunque in $country';
  }

  @override
  String get dating_abroadRow => 'Aperto anche a persone di altri paesi';

  @override
  String get dating_abroadDisabled => 'Disponibile quando sei verificato e il tuo account ha 14 giorni.';

  @override
  String get dating_whereHelper => 'Non usiamo mai la tua posizione esatta. Gli altri vedono solo la tua regione.';

  @override
  String get dating_search => 'Cerca';

  @override
  String get dating_choose => 'Scegli';

  @override
  String get dating_privacyTitle => 'Le tue risposte restano private';

  @override
  String get dating_privacyWhyHead => 'Perché lo chiediamo';

  @override
  String get dating_privacyWhoHead => 'Chi vede cosa';

  @override
  String get dating_privacyNeverHead => 'Cosa non facciamo mai';

  @override
  String get dating_privacyProtectedHead => 'Come è protetto';

  @override
  String get dating_privacyLeavingHead => 'Andarsene';

  @override
  String get dating_privacyWhy => 'Le prossime domande riguardano te e chi vorresti conoscere. Usiamo le tue risposte solo per presentarti persone che vorrebbero conoscerti a loro volta.';

  @override
  String get dating_privacyWho => 'Nessuno vede mai chi vorresti conoscere. Il tuo genere, la tua fede e il tuo passato matrimoniale compaiono sul tuo profilo solo se lo scegli tu. Non raccogliamo mai la tua posizione esatta.';

  @override
  String get dating_privacyNever => 'Niente del tuo diario, dei quiz o di Guarigione viene usato per presentarti persone. Le tue risposte non vengono mai usate per la pubblicità, non vengono mai vendute e non vengono mai lette dall\'IA.';

  @override
  String get dating_privacyProtected => 'Queste risposte sono conservate cifrate. Le persone che esaminano le segnalazioni non possono vederle.';

  @override
  String get dating_privacyLeaving => 'Puoi lasciare gli Incontri in qualsiasi momento, e queste risposte vengono eliminate.';

  @override
  String get dating_privacyConsent => 'Accetto che Attune usi le mie risposte sul mio genere e su chi vorrei conoscere per presentarmi delle persone.';

  @override
  String get dating_datingTerms => 'Termini degli Incontri';

  @override
  String get dating_privacyNotice => 'Informativa sulla privacy';

  @override
  String get dating_agreeContinue => 'Accetta e continua';

  @override
  String get dating_youTitle => 'Cosa ti descrive meglio?';

  @override
  String get dating_identityWoman => 'Donna';

  @override
  String get dating_identityMan => 'Uomo';

  @override
  String get dating_identityNonBinary => 'Non binario';

  @override
  String get dating_moreSpecific => 'Aggiungi qualcosa di più specifico';

  @override
  String get dating_specificTransWoman => 'Donna trans';

  @override
  String get dating_specificTransMan => 'Uomo trans';

  @override
  String get dating_specificGenderfluid => 'Genderfluid';

  @override
  String get dating_specificGenderqueer => 'Genderqueer';

  @override
  String get dating_specificAgender => 'Agender';

  @override
  String get dating_specificIntersex => 'Intersex';

  @override
  String get dating_specificOwnWords => 'Con parole mie';

  @override
  String get dating_specificInvalid => 'Usa solo lettere, spazi e trattini, fino a 30.';

  @override
  String get dating_nbPoolsQ => 'Vuoi che ti presentiamo anche persone che cercano:';

  @override
  String get dating_poolWomen => 'Donne';

  @override
  String get dating_poolMen => 'Uomini';

  @override
  String get dating_nbPoolsHelper => 'Le persone aperte a tutti possono sempre esserti presentate.';

  @override
  String get dating_pronouns => 'Pronomi (facoltativo)';

  @override
  String get dating_genderShow => 'Mostra il mio genere sul mio profilo';

  @override
  String get dating_youHelper => 'Lo usiamo solo per presentarti persone che vogliono conoscere qualcuno come te.';

  @override
  String dating_offCountryLine(String country) {
    return 'In $country, per ora gli Incontri presentano tra loro uomini e donne. Se nessuna di queste opzioni fa per te, gli Incontri non possono ancora presentarti persone in sicurezza qui.';
  }

  @override
  String get dating_supportForYou => 'Supporto per te';

  @override
  String get dating_meetTitle => 'Chi vorresti conoscere?';

  @override
  String get dating_seekMen => 'Uomini';

  @override
  String get dating_seekWomen => 'Donne';

  @override
  String get dating_seekEveryone => 'Tutti';

  @override
  String get dating_meetPrivate => 'Solo tu puoi vederlo. Non compare mai sul tuo profilo.';

  @override
  String get dating_offMeetMen => 'Ti verranno presentati uomini.';

  @override
  String get dating_offMeetWomen => 'Ti verranno presentate donne.';

  @override
  String dating_offMeetLine(String country) {
    return 'In $country, per ora Attune presenta tra loro uomini e donne.';
  }

  @override
  String dating_ages(int min, int max) {
    return 'Da $min a $max anni';
  }

  @override
  String dating_agesYoungest(int age) {
    return 'Minimo $age';
  }

  @override
  String dating_agesOldest(int age) {
    return 'Massimo $age';
  }

  @override
  String get dating_noteTitle => 'Prima di salvare';

  @override
  String dating_notePhone(String country) {
    return 'Il tuo numero di telefono è di $country, dove le relazioni tra persone dello stesso genere possono comportare rischi legali, e delle persone sono state prese di mira tramite le app di incontri, anche da persone che conoscevano.';
  }

  @override
  String get dating_noteThen => 'Attune non mostra mai chi vorresti conoscere, non mostra mai la distanza e tiene gli Incontri fuori dalle tue notifiche. Puoi anche impostare un PIN, usare un\'icona dell\'app neutra e lasciare gli Incontri in qualsiasi momento per eliminare queste risposte.';

  @override
  String get dating_noteSave => 'Salva';

  @override
  String get dating_noteSetPin => 'Prima imposta un PIN';

  @override
  String get dating_noteBack => 'Torna indietro';

  @override
  String get dating_childrenTitle => 'Figli';

  @override
  String get dating_childrenHaveQ => 'Hai figli?';

  @override
  String get dating_yes => 'Sì';

  @override
  String get dating_no => 'No';

  @override
  String get dating_childrenWantQ => 'Vuoi figli (o altri figli)?';

  @override
  String get dating_openToIt => 'Sono aperto all\'idea';

  @override
  String get dating_childrenMustMatch => 'Presentami solo persone la cui risposta è compatibile con la mia';

  @override
  String get dating_childrenExcludeParents => 'Preferisco non conoscere persone che hanno figli';

  @override
  String get dating_childrenHelper => 'Non chiediamo mai i nomi o l\'età dei tuoi figli, e le foto con dei bambini non possono essere usate.';

  @override
  String get dating_faithTitle => 'Fede';

  @override
  String get dating_optional => 'Facoltativo';

  @override
  String get dating_denomination => 'Confessione (facoltativo)';

  @override
  String get dating_importanceQ => 'Quanto è importante per te condividere una fede?';

  @override
  String get dating_importanceNo => 'Non è importante';

  @override
  String get dating_importanceNice => 'Meglio se la condividiamo';

  @override
  String get dating_importanceMust => 'Dobbiamo condividerla';

  @override
  String get dating_faithShow => 'Mostra la mia fede sul mio profilo';

  @override
  String get dating_faithConsent => 'La fede è un\'informazione sensibile. Accetto che Attune la usi per presentarmi delle persone.';

  @override
  String get dating_faithConsentError => 'Accetta, per favore, oppure scegli Salta.';

  @override
  String get dating_agesYoungestLabel => 'Minimo';

  @override
  String get dating_agesOldestLabel => 'Massimo';

  @override
  String get dating_photosTitle => 'Aggiungi le tue foto';

  @override
  String get dating_photosBody => 'Aggiungi da 2 a 6 foto. Foto chiare e recenti di te da solo funzionano meglio.';

  @override
  String get dating_photoAdd => 'Aggiungi una foto';

  @override
  String dating_photoPreparing(int n) {
    return 'Preparazione della foto $n…';
  }

  @override
  String dating_photoUploading(int n) {
    return 'Caricamento della foto $n…';
  }

  @override
  String get dating_photoChecking => 'Controllo…';

  @override
  String get dating_photoReady => 'Pronta';

  @override
  String get dating_photoReview => 'Deve controllarla una persona. Di solito ci vuole meno di un giorno.';

  @override
  String dating_photoFaceUnclear(int n) {
    return 'Foto $n: non siamo riusciti a vedere chiaramente il tuo viso.';
  }

  @override
  String dating_photoTooSmall(int n) {
    return 'La foto $n è troppo piccola.';
  }

  @override
  String dating_photoChild(int n) {
    return 'Foto $n: le foto con dei bambini non possono essere usate negli Incontri. Vuoi ritagliare solo te?';
  }

  @override
  String get dating_photoCrop => 'Ritaglia';

  @override
  String dating_photoCantUse(int n) {
    return 'La foto $n non può essere usata.';
  }

  @override
  String dating_photoFailed(int n) {
    return 'La foto $n non è stata caricata. Riprova.';
  }

  @override
  String dating_photoSlot(int n, String state) {
    return 'Foto $n di 6, $state';
  }

  @override
  String get dating_photoMoveEarlier => 'Sposta prima';

  @override
  String get dating_photoMoveLater => 'Sposta dopo';

  @override
  String get dating_photoRemove => 'Rimuovi';

  @override
  String get dating_photoReplace => 'Sostituisci';

  @override
  String get dating_photoCaption => 'Aggiungi una didascalia (solo tu la vedi)';

  @override
  String get dating_photoCaptionLabel => 'Didascalia';

  @override
  String get dating_photoSave => 'Salva';

  @override
  String get dating_photosAfterMutual => 'Mostra le mie foto solo dopo che ci interessiamo entrambi';

  @override
  String dating_photosAfterMutualFrom(String date) {
    return 'Disponibile dal $date. Gli account nuovi mostrano le foto per i primi 30 giorni, il che aiuta a fermare i profili falsi.';
  }

  @override
  String get dating_photosData => 'Ogni foto usa circa 300 KB.';

  @override
  String get dating_photosOffline => 'Sei offline. Aggiungi le foto quando c\'è connessione.';

  @override
  String get dating_promptsTitle => 'Un po\' su di te';

  @override
  String get dating_promptsBody => 'Rispondi a 2 di queste. Anche in breve va bene.';

  @override
  String get dating_prompt_perfect_sunday => 'Per me una domenica perfetta è…';

  @override
  String get dating_prompt_feel_at_home => 'Mi sento più a casa quando…';

  @override
  String get dating_prompt_friends_say => 'I miei amici direbbero che sono…';

  @override
  String get dating_prompt_looking_for => 'Cerco qualcuno che…';

  @override
  String get dating_prompt_small_thing => 'Una piccola cosa che mi migliora la giornata…';

  @override
  String get dating_prompt_win_me_over => 'Il modo per conquistarmi è…';

  @override
  String get dating_prompt_learning_to => 'Sto imparando a…';

  @override
  String get dating_prompt_family_describe => 'La mia famiglia mi descriverebbe come…';

  @override
  String get dating_prompt_place_love => 'Un tipo di posto in cui amo passare il tempo…';

  @override
  String get dating_prompt_ask_me_about => 'Chiedimi di…';

  @override
  String get dating_promptTooShort => 'Almeno 10 caratteri.';

  @override
  String dating_photoPickFailed(int n) {
    return 'Foto $n: non è stato possibile aprire le tue foto. Controlla in Impostazioni che Attune possa usarle, poi riprova.';
  }

  @override
  String dating_photoCropFailed(int n) {
    return 'Non è stato possibile ritagliare la foto $n. Riprova.';
  }

  @override
  String get dating_textInvisible => 'Alcune emoji e simboli non possono essere usati qui. Prova a toglierli.';

  @override
  String get dating_promptNeedsWords => 'Aggiungi qualche parola, non solo emoji o simboli.';

  @override
  String get dating_verifyTitle => 'Verifica che sei tu';

  @override
  String get dating_verifyBody => 'Un breve selfie video verifica che sei una persona reale, che le tue foto sono tue e che hai più di 18 anni. Il video viene eliminato subito. Conserviamo solo l\'esito.';

  @override
  String get dating_previewTitle => 'Questo è ciò che vedono gli altri';

  @override
  String get dating_previewNever => 'Non vengono mai mostrati: chi vorresti conoscere, la tua posizione esatta, la tua data di nascita.';

  @override
  String get dating_previewUnavailable => 'Non è possibile mostrare la tua anteprima adesso.';

  @override
  String get dating_tryAgain => 'Riprova';

  @override
  String get dating_nameLabel => 'Nome';

  @override
  String get dating_nameHelper => 'Usa il tuo nome o come ti chiamano gli amici.';

  @override
  String get dating_nameInvalid => 'Usa da 1 a 30 caratteri.';

  @override
  String get dating_save => 'Salva';

  @override
  String get dating_editName => 'Modifica il nome';

  @override
  String get dating_editLooking => 'Modifica cosa cerchi';

  @override
  String get dating_editWhere => 'Modifica dove ti trovi';

  @override
  String get dating_editPrompts => 'Modifica le tue risposte';

  @override
  String get dating_editChildren => 'Modifica i figli';

  @override
  String get dating_editAbout => 'Modifica ciò che mostri di te';

  @override
  String get dating_editPhotos => 'Modifica le foto';

  @override
  String get dating_pushDigest => 'Avvisami delle nuove presentazioni e dei match, al massimo una volta al giorno.';

  @override
  String get dating_pushTurnOn => 'Attiva';

  @override
  String get dating_pushDigestOn => 'Ti avviseremo delle nuove presentazioni e dei match, al massimo una volta al giorno.';

  @override
  String get dating_pushMessages => 'Avvisami quando qualcuno mi scrive';

  @override
  String dating_cardHeading(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_cardMarriage => 'Cerca il matrimonio';

  @override
  String get dating_cardMarriageSoon => 'Cerca il matrimonio, entro uno o due anni';

  @override
  String get dating_cardMarriageFew => 'Cerca il matrimonio, tra qualche anno';

  @override
  String get dating_cardMarriageNone => 'Cerca il matrimonio, senza un momento preciso';

  @override
  String get dating_cardCommitted => 'Cerca una relazione seria';

  @override
  String get dating_cardCompanionship => 'Cerca compagnia, con un ritmo comodo';

  @override
  String get dating_cardNotSure => 'Non è ancora sicuro';

  @override
  String get dating_cardHasChildren => 'Ha figli';

  @override
  String get dating_cardNoChildren => 'Non ha figli';

  @override
  String get dating_cardWantsChildren => 'Vuole figli';

  @override
  String get dating_cardNoWantChildren => 'Non vuole figli';

  @override
  String get dating_cardOpenChildren => 'Aperto all\'idea di avere figli';

  @override
  String get dating_cardPhotosLater => 'Le foto compaiono dopo che vi interessate entrambi.';

  @override
  String get dating_cardShowPhotos => 'Mostra le foto (circa 1 MB)';

  @override
  String dating_cardPhoto(int n, int count) {
    return 'Foto $n di $count';
  }

  @override
  String get dating_readyTitle => 'È tutto pronto';

  @override
  String dating_readyFirst(String date, String time) {
    return 'Le tue prime presentazioni arrivano il $date alle $time.';
  }

  @override
  String get dating_readyChangeTime => 'Cambia l\'ora';

  @override
  String get dating_readyTimeTitle => 'Scegli un momento in cui hai qualche minuto di tranquillità.';

  @override
  String get dating_readyWhile => 'Mentre aspetti';

  @override
  String get dating_readyJournal => 'Scrivi nel tuo diario';

  @override
  String get dating_readySharedQ => 'Qualcun altro usa questo telefono?';

  @override
  String get dating_readyLock => 'Blocca gli Incontri con il tuo PIN';

  @override
  String get dating_readyEveryOpen => 'Chiedi il mio PIN ogni volta che Attune si apre';

  @override
  String get dating_done => 'Fatto';

  @override
  String get dating_readyGates => 'Dobbiamo ancora verificare che sei tu prima che inizino le presentazioni.';

  @override
  String get dating_editFaith => 'Modifica la fede';

  @override
  String get dating_editMarital => 'Modifica lo stato civile';

  @override
  String dating_cardPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String get dating_settingsTime => 'Ora delle presentazioni';

  @override
  String get dating_settingsWho => 'Chi vorrei conoscere';

  @override
  String get dating_settingsAges => 'Età';

  @override
  String dating_settingsAgesValue(int min, int max) {
    return 'da $min a $max';
  }

  @override
  String get dating_settingsHowFar => 'Fino a che distanza';

  @override
  String get dating_settingsPhotosAfter => 'Foto dopo l\'interesse reciproco';

  @override
  String get dating_settingsDataSaver => 'Risparmio dati';

  @override
  String get dating_settingsDataSaverSub => 'Mostra le foto solo quando le tocco';

  @override
  String get dating_settingsNotifications => 'Notifiche';

  @override
  String get dating_settingsPause => 'Metti in pausa gli Incontri';

  @override
  String get dating_pausedLine => 'Gli Incontri sono in pausa. Nessuna nuova persona ti vede, e le tue conversazioni restano aperte.';

  @override
  String get dating_settingsResume => 'Riprendi gli Incontri';

  @override
  String get dating_settingsLeave => 'Lascia gli Incontri ed elimina i miei dati';

  @override
  String get dating_leaveTitle => 'Vuoi lasciare gli Incontri?';

  @override
  String get dating_leaveNow => 'Eliminati subito: il tuo profilo Incontri, le foto, le risposte, chi vorresti conoscere, le risposte su genere e fede, le tue impostazioni e le tue note private.';

  @override
  String get dating_leave30 => 'Conservate per 30 giorni, poi eliminate: le tue conversazioni, così che ciascuno di voi possa ancora segnalare un problema.';

  @override
  String get dating_leaveSafety => 'Conservato per sicurezza, fino a 2 anni, solo se il tuo account è limitato o hai bloccato qualcuno: un codice ricavato dal tuo numero di telefono, mai il numero stesso.';

  @override
  String get dating_leaveRecord => 'Conservato come registro: quando hai accettato i termini degli Incontri e quando hai lasciato gli Incontri.';

  @override
  String get dating_leaveKeepList => 'Conserva il mio elenco \'Non presentarmi mai\' nel caso in cui torni. Contiene codici, non numeri.';

  @override
  String get dating_leaveConfirm => 'Lascia ed elimina';

  @override
  String get dating_leavePause => 'Metti invece in pausa';

  @override
  String get dating_leftDone => 'Hai lasciato gli Incontri. Puoi configurarli di nuovo in qualsiasi momento.';

  @override
  String get dating_leftSuspended => 'Hai lasciato gli Incontri.';

  @override
  String dating_photoRemoveQ(int n) {
    return 'Vuoi rimuovere la foto $n?';
  }

  @override
  String get dating_photoRemoveBody => 'Viene eliminata subito. Una foto che aggiungerai in seguito viene controllata di nuovo prima che qualcuno la veda.';

  @override
  String get dating_photoKeep => 'Tienila';

  @override
  String get dating_verifyStatusLink => 'Vedi a che punto è';

  @override
  String get dating_sectionPausedVerification => 'Gli Incontri sono in pausa finché non verifichi di nuovo che sei tu.';

  @override
  String get dating_capturePromptCloser => 'Avvicina un po\' il telefono';

  @override
  String get dating_capturePromptHold => 'Resta fermo';

  @override
  String get dating_capturePromptDone => 'Fatto';

  @override
  String get dating_capturePracticeTitle => 'Verifica di prova';

  @override
  String get dating_capturePracticeBody => 'Questa è una verifica di prova, per fare dei test. Non viene registrato nulla. Scegli cosa deve rispondere la verifica.';

  @override
  String get dating_captureCancel => 'Annulla';

  @override
  String get dating_verifyTip1 => 'Rivolgiti verso una finestra o una lampada, non dalla parte opposta.';

  @override
  String get dating_verifyTip2 => 'Togli gli occhiali da sole. Gli occhiali da vista vanno bene se non c\'è riflesso.';

  @override
  String get dating_verifyTip3 => 'Tieni il telefono all\'altezza degli occhi.';

  @override
  String get dating_verifyLightWarning => 'Questa verifica fa lampeggiare dei colori sullo schermo. Se le luci lampeggianti ti danno fastidio, scegli \'Verifica in un altro modo\'.';

  @override
  String get dating_verifyConsent => 'Accetto che Attune e il suo partner per la verifica usino il mio viso per controllare la mia età e confrontare le mie foto. Dopo la verifica non viene conservato nulla.';

  @override
  String get dating_verifyStart => 'Inizia la verifica video';

  @override
  String get dating_verifyAnotherWay => 'Verifica in un altro modo';

  @override
  String get dating_verifyAnotherBody => 'Puoi verificare con il tuo documento d\'identità. Oppure una persona può guardare due foto veloci per controllare che sei tu (questo non conferma la tua età).';

  @override
  String get dating_verifyUseId => 'Verifica con il mio documento';

  @override
  String get dating_verifyAskPerson => 'Chiedi a una persona di controllare';

  @override
  String get dating_verifyResume => 'Riprendiamo da dove eri rimasto.';

  @override
  String get dating_verifyVerified => 'Sei verificato.';

  @override
  String get dating_verifyRetry => 'Non ha funzionato. Riproviamo.';

  @override
  String get dating_verifyStillNotWorking => 'Ancora non funziona? Puoi verificare in un altro modo.';

  @override
  String get dating_verifyUnder25 => 'Non siamo riusciti a confermare la tua età dal video. È comune per le persone sotto i 25 anni. Verifichiamo invece con il tuo documento d\'identità.';

  @override
  String get dating_verifyUncertain => 'Questa volta il video non ha potuto confermare la tua età. Verifichiamo invece con il tuo documento d\'identità.';

  @override
  String dating_verifyPhotoMismatch(int n) {
    return 'La foto $n non assomiglia al video. Cambia quella foto, oppure chiedi a una persona di controllare.';
  }

  @override
  String get dating_verifyChangePhoto => 'Cambia quella foto';

  @override
  String get dating_verifyWhichId => 'Quale documento d\'identità hai?';

  @override
  String get dating_verifyIdThanks => 'Grazie. La maggior parte delle verifiche finisce in pochi minuti. Alcune richiedono una persona, e ci vogliono fino a 24 ore.';

  @override
  String get dating_verifyCheckAgain => 'Controlla di nuovo';

  @override
  String get dating_verifyDobMismatch => 'La data di nascita sul tuo documento non corrisponde a quella che ci hai dato. Una persona la controllerà entro 24 ore.';

  @override
  String get dating_verifyAgeNotConfirmed => 'Non siamo riusciti a confermare la tua età, quindi gli Incontri non sono disponibili su questo account. Se pensi che sia un errore, contatta l\'assistenza.';

  @override
  String get dating_verifyFarBelow => 'Dobbiamo controllare alcune cose sul tuo account. Contatta l\'assistenza se hai domande.';

  @override
  String get dating_verifyWaiting => 'Una persona sta controllando. Di solito ci vuole meno di un giorno. Mostreremo qui il risultato.';

  @override
  String get dating_verifyNetwork => 'Non è andata a buon fine. Riprova.';

  @override
  String get dating_verifyTryAgain => 'Riprova';

  @override
  String get dating_verifyUnavailable => 'La verifica non è disponibile al momento. Riprova più tardi.';

  @override
  String get dating_verifyPhotosFirst => 'Prima aggiungi due foto, poi verifica che sei tu.';

  @override
  String get dating_humanTitle => 'Scatta due foto veloci';

  @override
  String get dating_humanBody => 'Scatta ogni foto con la tua fotocamera. Una persona controlla che le foto siano tue, e le foto vengono eliminate dopo la verifica.';

  @override
  String dating_humanTake(int n) {
    return 'Scatta la foto $n';
  }

  @override
  String dating_humanPhotoLabel(int n, String state) {
    return 'Foto $n di 2, $state';
  }

  @override
  String get dating_humanDone => 'Fatto';

  @override
  String get dating_humanToDo => 'non ancora scattata';

  @override
  String get dating_humanSend => 'Invia per il controllo';

  @override
  String get dating_humanPhotoFailed => 'Quella foto non è andata a buon fine. Scattala di nuovo.';

  @override
  String get dating_gestureThreeFingers => 'Alza tre dita accanto al viso';

  @override
  String get dating_gestureLeftEar => 'Tocca l\'orecchio sinistro';

  @override
  String get dating_gestureThumbsUp => 'Fai il pollice in su';

  @override
  String get dating_id_ghana_card => 'Ghana Card';

  @override
  String get dating_id_passport => 'Passaporto';

  @override
  String get dating_id_uk_driving_licence => 'Patente britannica con foto (photocard)';

  @override
  String get dating_verifyRateLimited => 'Hai avviato molte verifiche. Riprova più tardi.';

  @override
  String get dating_verifyStillChecking => 'Stiamo ancora controllando il tuo video. Controlla di nuovo tra un attimo.';

  @override
  String get dating_verifyAskedForId => 'Una persona ha chiesto di vedere il tuo documento. Verifica ora con il tuo documento.';

  @override
  String get dating_verifyFixDob => 'Cambia la mia data di nascita';

  @override
  String get dating_verifyOpenPhotos => 'Vai alle mie foto';

  @override
  String get dating_sectionVerifyingNeutral => 'Stiamo verificando che sei tu. Di solito ci vuole meno di un giorno.';

  @override
  String get dating_verifyAgeConfirmed => 'La tua età è confermata. Ora verifichiamo che sei tu: con un breve video, oppure una persona può guardare due foto veloci.';

  @override
  String get dating_verifyConsentAgain => 'Spunta la casella per accettare la verifica, poi ricomincia.';

  @override
  String get dating_verifyLightWarningPerson => 'Questa verifica fa lampeggiare dei colori sullo schermo. Se le luci lampeggianti ti danno fastidio, chiedi invece a una persona di controllare.';

  @override
  String get dating_reverifyBody => 'Ci fa piacere rivederti. Prima di mostrare gli Incontri su questo telefono, fai una rapida verifica video. È il modo in cui manteniamo le tue conversazioni solo tue.';

  @override
  String get dating_reverifyRestart => 'Hai iniziato a configurare gli Incontri su un altro telefono. Per mantenere private le tue risposte, ricomincia da qui.';

  @override
  String get dating_startAgain => 'Ricomincia';

  @override
  String get dating_reverifyRestartKeeps => 'Il tuo elenco \'Non presentarmi mai\' resta. Puoi eliminarlo da Lascia gli Incontri ed elimina i miei dati.';

  @override
  String get dating_reverifyRestartWhy => 'Può succedere anche sullo stesso telefono dopo un problema con il telefono o con l\'app.';

  @override
  String get dating_deviceUnavailable => 'Non possiamo controllare questo telefono al momento. Chiudi Attune e aprila di nuovo. Se continua a succedere, contatta l\'assistenza.';

  @override
  String get dating_reverifyPhotosElsewhere => 'Questa verifica richiede due foto approvate. Puoi cambiare le tue foto su un telefono dove usi già gli Incontri, oppure lasciare gli Incontri ed eliminare i tuoi dati.';

  @override
  String dating_neverIntroduceKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persone di prima restano protette. Per rimuoverle, lascia gli Incontri ed elimina i tuoi dati.',
      one: '1 persona di prima resta protetta. Per rimuovere questa protezione, lascia gli Incontri ed elimina i tuoi dati.',
    );
    return '$_temp0';
  }

  @override
  String get dating_verifyResultPending => 'Stiamo ancora controllando. Controlla di nuovo tra un attimo.';

  @override
  String get dating_humanCameraDenied => 'Attune ha bisogno della tua fotocamera per queste foto. Tocca Scatta la foto e scegli Consenti, oppure consenti la fotocamera nelle Impostazioni del telefono.';

  @override
  String get dating_humanCameraBlocked => 'Attune non può usare la tua fotocamera al momento. Per scattare queste foto, consenti la fotocamera per Attune nelle Impostazioni del telefono.';

  @override
  String get dating_openSettings => 'Apri le Impostazioni';

  @override
  String get dating_verifySessionElsewhere => 'Una verifica è già aperta su un altro telefono. Finiscila lì, oppure riprova più tardi.';

  @override
  String get dating_cardWhyTitle => 'Perché vi abbiamo presentati';

  @override
  String get dating_cardChemistry => 'Attune non può prevedere l\'intesa; per scoprirla bisogna conoscersi.';

  @override
  String get dating_reasonMarriageSoon => 'Entrambi avete detto matrimonio, entro uno o due anni.';

  @override
  String get dating_reasonMarriageFew => 'Entrambi avete detto matrimonio, tra qualche anno.';

  @override
  String get dating_reasonMarriageNone => 'Entrambi avete detto matrimonio, senza un momento preciso.';

  @override
  String get dating_reasonSameMarriage => 'Entrambi cercate il matrimonio.';

  @override
  String get dating_reasonSameCommitted => 'Entrambi cercate una relazione seria.';

  @override
  String get dating_reasonSameCompanionship => 'Entrambi cercate compagnia, con un ritmo comodo.';

  @override
  String get dating_reasonSameNotSure => 'Entrambi state ancora capendo cosa cercate.';

  @override
  String get dating_reasonCompatible => 'Entrambi volete qualcosa di serio.';

  @override
  String get dating_reasonChildrenYes => 'Entrambi volete dei figli.';

  @override
  String get dating_reasonChildrenNo => 'Nessuno dei due vuole figli.';

  @override
  String get dating_reasonChildrenHave => 'Entrambi avete figli.';

  @override
  String dating_reasonSameFaith(String faith) {
    return 'Condividete la stessa fede: $faith.';
  }

  @override
  String get dating_reasonFaithMatters => 'La fede conta molto per entrambi.';

  @override
  String get dating_reasonFamilyEarly => 'Entrambi volete la famiglia coinvolta fin dall\'inizio.';

  @override
  String get dating_reasonFamilyWhenSerious => 'Entrambi volete la famiglia coinvolta quando la cosa si fa seria.';

  @override
  String get dating_reasonFamilyOwn => 'Entrambi prendereste prima la decisione da soli.';

  @override
  String dating_reasonSamePlace(String place) {
    return 'Siete entrambi a $place.';
  }

  @override
  String get dating_reasonAcrossBorders => 'Siete entrambi aperti a conoscervi oltre i confini.';

  @override
  String get dating_todayTitle => 'Oggi';

  @override
  String dating_todayBeforeDrop(String time) {
    return 'Le tue presentazioni arrivano alle $time.';
  }

  @override
  String dating_todayEmpty(String region) {
    return 'Oggi nessuna persona adatta. Attune è ancora piccola a $region. Ti presenteremo qualcuno quando ci sarà una persona adatta.';
  }

  @override
  String get dating_todayEmptyNoRegion => 'Oggi nessuna persona adatta. Ti presenteremo qualcuno quando ci sarà una persona adatta.';

  @override
  String get dating_todayQueueFull => 'Hai delle presentazioni in attesa. Ne arriveranno di nuove dopo che avrai guardato queste.';

  @override
  String get dating_todayPausedChats => 'Hai 3 conversazioni in corso. Le nuove presentazioni ricominciano quando una finisce o ci si incontra.';

  @override
  String get dating_todayWaiting => 'Ancora in attesa di te';

  @override
  String get dating_todayWiden => 'Allarga chi conosco';

  @override
  String dating_widenAges(int min, int max) {
    return 'Età: $min–$max';
  }

  @override
  String dating_widenHowFar(String scope) {
    return 'Fino a che distanza: $scope';
  }

  @override
  String get dating_widenCountry => 'Ovunque nel mio paese';

  @override
  String get dating_cardInterested => 'Mi interessa';

  @override
  String get dating_cardNotForMe => 'Non fa per me';

  @override
  String dating_cardNoted(String name) {
    return 'Annotato. Se anche a $name interessi, lo vedrete entrambi qui.';
  }

  @override
  String get dating_cardNotForMeDone => 'Non fa per me.';

  @override
  String get dating_cardGone => 'Non è più disponibile.';

  @override
  String get dating_familyQuestion => 'Ancora una domanda, se ti va: quanto vorresti che la famiglia fosse coinvolta?';

  @override
  String get dating_familyEarly => 'Coinvolta fin dall\'inizio';

  @override
  String get dating_familyWhenSerious => 'Coinvolta quando si fa seria';

  @override
  String get dating_familyOwn => 'Prima la nostra decisione';

  @override
  String get dating_familySkip => 'Salta';

  @override
  String dating_quietNote(String region) {
    return 'Al momento a $region è tranquillo. Allargare le età o la zona può aiutare, oppure puoi mettere in pausa e tornare più tardi.';
  }

  @override
  String dating_momentTitle(String name) {
    return 'Tu e $name vi interessate a vicenda.';
  }

  @override
  String get dating_momentBody => 'Non c\'è fretta. Saluta quando sei pronto.';

  @override
  String get dating_momentSayHello => 'Saluta';

  @override
  String get dating_momentLater => 'Più tardi';

  @override
  String get dating_sectionOpenToday => 'Apri Oggi';

  @override
  String get dating_quietNoteNoRegion => 'Al momento è tranquillo. Allargare le età o la zona può aiutare, oppure puoi mettere in pausa e tornare più tardi.';

  @override
  String get dating_todayLaterNoTime => 'Le tue prossime presentazioni arrivano all\'ora che hai scelto.';

  @override
  String get dating_todayNothingNew => 'Niente di nuovo per ora.';

  @override
  String get dating_cardNotedNoName => 'Annotato. Se c\'è reciprocità, lo vedrete entrambi qui.';

  @override
  String get dating_momentTitleNoName => 'Vi interessate a vicenda.';

  @override
  String get dating_cardMore => 'Altro';

  @override
  String dating_cardMoreLabel(String name) {
    return 'Altro per $name';
  }

  @override
  String get dating_cardBlock => 'Blocca';

  @override
  String dating_blockRow(String name) {
    return 'Blocca $name';
  }

  @override
  String dating_blockTitle(String name) {
    return 'Vuoi bloccare $name?';
  }

  @override
  String dating_blockBody(String name) {
    return '$name non verrà avvisato. Non ti verrà presentato di nuovo, anche se $name crea un nuovo account con lo stesso numero.';
  }

  @override
  String get dating_blockCancel => 'Annulla';

  @override
  String dating_blockDone(String name) {
    return 'Hai bloccato $name. $name non verrà avvisato, e non ti verrà presentato di nuovo.';
  }

  @override
  String get dating_cardMoreNoName => 'Altre opzioni';

  @override
  String get dating_blockRowNoName => 'Blocca questa persona';

  @override
  String get dating_blockTitleNoName => 'Vuoi bloccare questa persona?';

  @override
  String get dating_blockBodyNoName => 'Questa persona non verrà avvisata. Non ti verrà presentata di nuovo, anche se crea un nuovo account con lo stesso numero.';

  @override
  String get dating_blockDoneNoName => 'Hai bloccato questa persona. Questa persona non verrà avvisata, e non ti verrà presentata di nuovo.';

  @override
  String get dating_neverTitle => 'Non presentarmi mai a questi numeri';

  @override
  String get dating_neverBody => 'Aggiungi un numero di telefono e Attune non ti presenterà mai la persona che lo usa, né ora né in futuro. Non viene mai avvisata.';

  @override
  String get dating_neverCode => 'Conserviamo un codice ricavato dal numero, non il numero stesso.';

  @override
  String get dating_neverNumber => 'Numero di telefono';

  @override
  String dating_neverCountryCode(String code) {
    return 'Prefisso internazionale $code';
  }

  @override
  String get dating_neverLabel => 'Un nome che vedrai solo tu (facoltativo)';

  @override
  String get dating_neverAdd => 'Aggiungi';

  @override
  String get dating_neverAdded => 'Aggiunto.';

  @override
  String dating_neverRow(String label, String digits) {
    return '$label · termina con $digits';
  }

  @override
  String dating_neverRowNoLabel(String digits) {
    return 'Termina con $digits';
  }

  @override
  String get dating_neverRemove => 'Rimuovi';

  @override
  String dating_neverRemoveLabel(String row) {
    return 'Rimuovi $row';
  }

  @override
  String get dating_neverCheckNumber => 'Controlla il numero e riprova.';

  @override
  String get dating_neverCheckLabel => 'Usa fino a 20 lettere, senza numeri.';

  @override
  String get dating_neverLimit => 'Puoi aggiungere fino a 50 numeri.';

  @override
  String dating_neverRowSpoken(String label, String digits) {
    return '$label, termina con $digits';
  }

  @override
  String get dating_neverRemoveTitle => 'Vuoi rimuovere questo numero?';

  @override
  String get dating_neverRemoveBody => 'Questa persona potrebbe esserti presentata di nuovo.';

  @override
  String get dating_neverKeep => 'Mantieni';

  @override
  String get dating_neverNotNow => 'Al momento non si possono aggiungere numeri.';

  @override
  String get dating_neverCountryTitle => 'Prefisso internazionale';

  @override
  String get dating_neverCountrySearch => 'Cerca per paese o prefisso';

  @override
  String get dating_neverCountryNone => 'Nessun paese trovato.';

  @override
  String get dating_abroadTitle => 'Altri paesi';

  @override
  String get dating_abroadCard => 'Le truffe spesso iniziano con qualcuno all\'estero: un soldato, un operaio su una piattaforma petrolifera, un \'mentore\' di criptovalute. Non inviare mai denaro a qualcuno che non hai incontrato. Le presentazioni tra paesi diversi avvengono solo con persone verificate i cui account hanno almeno 14 giorni.';

  @override
  String dating_abroadTurnOn(String country) {
    return 'Attiva per $country';
  }

  @override
  String get dating_abroadNotNow => 'Non ora';

  @override
  String get dating_abroadNone => 'Nessun altro paese è ancora aperto per te.';

  @override
  String get dating_abroadAllOff => 'Disattiva tutti gli altri paesi';

  @override
  String get dating_abroadAllOffTitle => 'Vuoi disattivare tutti gli altri paesi?';

  @override
  String get dating_abroadAllOffBody => 'Ti verranno presentate solo persone del tuo paese. Per attivare di nuovo un paese, usa un telefono di cui gli Incontri si fidano.';

  @override
  String get dating_abroadAllOffKeep => 'Mantieni';

  @override
  String get dating_abroadAllOffConfirm => 'Disattiva';

  @override
  String get dating_abroadAllOffDone => 'Fatto. Le presentazioni restano nel tuo paese.';

  @override
  String dating_neverRemoveTitleNamed(String label, String digits) {
    return 'Vuoi rimuovere $label, che termina con $digits?';
  }

  @override
  String dating_neverRemoveTitleNoName(String digits) {
    return 'Vuoi rimuovere il numero che termina con $digits?';
  }

  @override
  String get dating_abroadAllOffBodyNotYet => 'Ti verranno presentate solo persone del tuo paese. Potrai attivare di nuovo un paese quando sarai verificato e il tuo account avrà 14 giorni.';

  @override
  String get dating_chatsTitle => 'Conversazioni';

  @override
  String get dating_chatsEmpty => 'Quando tu e un\'altra persona vi interessate a vicenda, la vostra conversazione compare qui.';

  @override
  String get dating_chatsEnded => 'Terminate negli ultimi 30 giorni';

  @override
  String get dating_chatsNoMessage => 'Ancora nessun messaggio.';

  @override
  String dating_chatsYouSaid(String text) {
    return 'Tu: $text';
  }

  @override
  String get dating_chatsNew => 'nuovo messaggio';

  @override
  String dating_chatTitle(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_chatTitleNoName => 'Il tuo match';

  @override
  String get dating_chatSafety => 'Sicurezza';

  @override
  String get dating_chatSafetyLabel => 'Opzioni di sicurezza per questa conversazione';

  @override
  String get dating_chatSafetyUnmatch => 'Annulla il match';

  @override
  String get dating_chatSafetyResources => 'Risorse per la sicurezza';

  @override
  String get dating_chatComposerHint => 'Scrivi un messaggio';

  @override
  String get dating_chatSend => 'Invia';

  @override
  String get dating_chatSending => 'Invio…';

  @override
  String get dating_chatNotSent => 'Non inviato. Tocca per riprovare.';

  @override
  String get dating_chatOffline => 'Sei offline. Il tuo messaggio è ancora qui; invialo quando torni online.';

  @override
  String get dating_chatYou => 'Tu';

  @override
  String get dating_chatThem => 'Il tuo match';

  @override
  String get dating_chatMaskedLabel => 'recapito nascosto';

  @override
  String get dating_chatMaskedTitle => 'Nascosto per ora';

  @override
  String get dating_chatMaskedExplain => 'Nascosto finché non toccate entrambi Scambiate i recapiti. Così il tuo numero resta privato mentre vi conoscete.';

  @override
  String get dating_chatOk => 'OK';

  @override
  String get dating_chatLoadOlder => 'Mostra i messaggi precedenti';

  @override
  String get dating_chatEnded => 'Questa conversazione è terminata.';

  @override
  String get dating_chatRestricted => 'Al momento non puoi inviare messaggi.';

  @override
  String get dating_chatSwap => 'Scambiate i recapiti';

  @override
  String dating_chatSwapFrom(String when) {
    return 'Scambiate i recapiti (da $when)';
  }

  @override
  String get dating_chatSwapSheetBody => 'Quando toccate entrambi Scambia, i numeri di telefono, le email e i nomi utente in questa chat smettono di essere nascosti. Non puoi annullare una volta che avete scambiato entrambi.';

  @override
  String get dating_chatSwapCard => 'Su WhatsApp, Attune non può aiutarti dentro la chat. La sextortion spesso comincia con una videochiamata.';

  @override
  String get dating_chatSwapConfirm => 'Scambia';

  @override
  String get dating_chatSwapNotYet => 'Non ancora';

  @override
  String dating_chatSwapOffered(String name) {
    return 'Hai proposto di scambiare. $name non ancora.';
  }

  @override
  String get dating_chatSwapOfferedNoName => 'Hai proposto di scambiare. Il tuo match non ancora.';

  @override
  String get dating_chatSwapCancel => 'Annulla';

  @override
  String dating_chatSwapTheirs(String name) {
    return '$name ha proposto di scambiare i recapiti.';
  }

  @override
  String get dating_chatSwapTheirsNoName => 'Il tuo match ha proposto di scambiare i recapiti.';

  @override
  String get dating_chatSwapDone => 'Ora i recapiti sono visibili.';

  @override
  String dating_unmatchTitle(String name) {
    return 'Vuoi annullare il match con $name?';
  }

  @override
  String dating_unmatchBody(String name) {
    return 'Non ti verrà presentato di nuovo. $name vedrà che la conversazione è terminata.';
  }

  @override
  String get dating_unmatchTitleNoName => 'Vuoi annullare il match con questa persona?';

  @override
  String get dating_unmatchBodyNoName => 'Non ti verrà presentata di nuovo. Questa persona vedrà che la conversazione è terminata.';

  @override
  String get dating_unmatchConfirm => 'Annulla il match';

  @override
  String get dating_chatPaused => 'I messaggi sono in pausa per ora. Riprova più tardi.';

  @override
  String get dating_chatNotSentFinal => 'Non inviato.';

  @override
  String dating_chatCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get dating_chatTooLong => 'Questo messaggio supera i 1.000 caratteri. Accorcialo per inviarlo.';

  @override
  String dating_safetySexualPressure(String name) {
    return 'Messaggi come questo possono essere vissuti come una pressione. Non c\'è nessun obbligo di rispondere. Puoi bloccare o segnalare $name in qualsiasi momento.';
  }

  @override
  String dating_safetyHarassment(String name) {
    return 'Nessuno dovrebbe parlarti così. Puoi bloccare o segnalare $name.';
  }

  @override
  String get dating_safetyContactMigration => 'È più sicuro continuare a parlare qui finché non vi siete incontrati. Il tuo numero resta nascosto finché non toccate entrambi Scambiate i recapiti.';

  @override
  String get dating_safetyMeetPrivate => 'Per un primo incontro, scegli un luogo pubblico e vai e torna da solo. Chi è giusto per te capirà.';

  @override
  String dating_safetyThreat(String number) {
    return 'Se qualcuno ti minaccia, la tua sicurezza viene prima di tutto. Conserva i messaggi e segnala qui. Se sei in pericolo adesso, chiama $number.';
  }

  @override
  String get dating_safetyThreatNoNumber => 'Se qualcuno ti minaccia, la tua sicurezza viene prima di tutto. Conserva i messaggi e segnala qui. Se sei in pericolo adesso, chiama il numero di emergenza locale.';

  @override
  String get dating_safetyFinancial => 'Chiedere denaro all\'inizio è la truffa più comune. Non devi niente a nessuno, né denaro, né ricariche telefoniche, né mobile money, per incontrarti. Non inviare mai denaro a qualcuno che non hai incontrato.';

  @override
  String dating_safetySextortion(String resource) {
    return 'Se qualcuno minaccia di condividere tue immagini o video: non pagare, conserva i messaggi e segnala qui. Puoi anche contattare $resource. Non è colpa tua.';
  }

  @override
  String get dating_safetySextortionNoResource => 'Se qualcuno minaccia di condividere tue immagini o video: non pagare, conserva i messaggi e segnala qui. In Risorse per la sicurezza trovi persone che possono aiutarti. Non è colpa tua.';

  @override
  String get dating_safetyChildAccess => 'Domande sui figli di qualcuno così presto possono essere un segnale d\'allarme. Non devi condividere nulla sui tuoi figli.';

  @override
  String get dating_safetyDismiss => 'Chiudi';

  @override
  String get dating_cardThisPerson => 'questa persona';

  @override
  String get dating_guidedTitle => 'Vuoi iniziare con una domanda?';

  @override
  String get dating_guidedAnswer => 'Rispondi';

  @override
  String get dating_guidedSkip => 'Salta questa';

  @override
  String dating_guidedWaiting(String name) {
    return '$name vedrà la tua risposta quando risponderà anche lui o lei.';
  }

  @override
  String dating_guidedTip(String name) {
    return 'Suggerimento: fai una domanda di approfondimento su qualcosa che ha detto $name.';
  }

  @override
  String get dating_guided_good_saturday => 'Com\'è per te un bel sabato?';

  @override
  String get dating_guided_food_every_week => 'Qual è un cibo che potresti mangiare ogni settimana?';

  @override
  String get dating_guided_looking_forward => 'Cosa aspetti con piacere questo mese?';

  @override
  String get dating_guided_proud_of => 'Di cosa sei fiero e di cui di solito le persone non chiedono?';

  @override
  String get dating_guided_laugh_with => 'Con chi ridi di più?';

  @override
  String get dating_guided_where_you_grew_up => 'Cosa hai imparato dal posto in cui sei cresciuto?';

  @override
  String get dating_guided_good_relationship => 'Com\'è per te una bella relazione, giorno dopo giorno?';

  @override
  String get dating_guided_time_with_family => 'Come ti piace passare il tempo con la famiglia?';

  @override
  String get dating_guided_before_first_meeting => 'Cosa vorresti che qualcuno sapesse prima di un primo incontro?';

  @override
  String get dating_timeboxDay7 => 'Vuoi organizzare un primo incontro?';

  @override
  String get dating_timeboxNotYet => 'Non ancora';

  @override
  String get dating_timeboxDay21 => 'Continuate a chattare, o chiudete con gentilezza?';

  @override
  String get dating_timeboxKeep => 'Continuate a chattare';

  @override
  String get dating_closeKindly => 'Chiudi con gentilezza';

  @override
  String get dating_closeKindlyTitle => 'Vuoi inviare questo e chiudere la conversazione?';

  @override
  String get dating_closeKindlyMessage => 'Grazie per aver chiacchierato con me. Non credo che siamo fatti l\'uno per l\'altra, e ti auguro il meglio.';

  @override
  String get dating_closeKindlySend => 'Invia e chiudi';

  @override
  String get dating_weMet => 'Ci siamo incontrati';

  @override
  String get dating_weMetNoted => 'Annotato che vi siete incontrati.';

  @override
  String get dating_guidedWaitingNoName => 'La tua risposta comparirà quando avrete risposto entrambi.';

  @override
  String get dating_planTitle => 'Organizza un incontro';

  @override
  String get dating_planCheck1 => 'Incontratevi in un luogo pubblico che conoscete entrambi.';

  @override
  String get dating_planCheck2 => 'Vai e torna da solo.';

  @override
  String get dating_planCheck3 => 'Dì a una persona di cui ti fidi dove sarai.';

  @override
  String get dating_planCheck4 => 'Continuate a chattare qui finché non siete sicuri.';

  @override
  String get dating_planCheck5 => 'Non inviare mai denaro a qualcuno che non hai incontrato.';

  @override
  String get dating_planWhen => 'Quando?';

  @override
  String get dating_planPickWhen => 'Scegli una data e un\'ora';

  @override
  String get dating_planWhere => 'Dove?';

  @override
  String get dating_planWhereHint => 'Un luogo pubblico che conoscete entrambi';

  @override
  String get dating_planShare => 'Condividi il mio piano';

  @override
  String get dating_planSms => 'Invia come SMS';

  @override
  String dating_planShareText(String date, String time, String place, String checkin) {
    return 'Incontro una persona conosciuta su Attune il $date alle $time a $place. Mi farò sentire entro $checkin.';
  }

  @override
  String get dating_planCheckOnMe => 'Controllate come sto';

  @override
  String dating_planCheckinSet(String day, String time) {
    return 'Attune ti scriverà per sapere come stai il $day alle $time.';
  }

  @override
  String get dating_planCheckinNoPush => 'Attune non può inviare notifiche a questo telefono, quindi il controllo non ti raggiungerà qui. Usa Condividi il mio piano per avvisare una persona di cui ti fidi.';

  @override
  String get dating_planCheckOnMeOffline => 'Controllate come sto richiede una connessione.';

  @override
  String get dating_planCheckinUnknown => 'Attune non è riuscita a controllare se è impostato un controllo. Puoi comunque annullarne uno.';

  @override
  String get dating_planCheckinCancel => 'Annulla il controllo';

  @override
  String get dating_planCheckinInvalid => 'Scegli un orario dell\'incontro ancora nel futuro, entro la prossima settimana.';

  @override
  String get dating_checkinTitle => 'Com\'è andata?';

  @override
  String get dating_checkinOk => 'Sto bene';

  @override
  String get dating_checkinHelp => 'Chiedi aiuto';

  @override
  String get dating_checkinNotNow => 'Non ora';

  @override
  String get dating_checkinHelpTitle => 'Vuoi vedere i numeri di emergenza?';

  @override
  String get dating_checkinHelpShow => 'Mostra';

  @override
  String get dating_checkinMessageSomeone => 'Scrivi a una persona di cui ti fidi';

  @override
  String dating_checkinHelpText(String place) {
    return 'Ho bisogno di aiuto. Sono a $place. Per favore chiamami.';
  }

  @override
  String get dating_checkinHelpTextNoPlace => 'Ho bisogno di aiuto. Per favore chiamami.';

  @override
  String get dating_guidedAnswerHint => 'Scrivi la tua risposta';

  @override
  String dating_reportTitle(String name) {
    return 'Segnala $name';
  }

  @override
  String get dating_reportTitleNoName => 'Segnala questa persona';

  @override
  String get dating_report => 'Segnala';

  @override
  String get dating_reportWhat => 'Cos\'è successo?';

  @override
  String get dating_reportUnderage => 'Potrebbe avere meno di 18 anni';

  @override
  String get dating_reportCsam => 'Contenuti sessuali che coinvolgono un minore';

  @override
  String get dating_reportChildSafety => 'Ha fatto domande sui minori o chiesto di avvicinarli';

  @override
  String get dating_reportThreatToLife => 'Ha minacciato di uccidere o ferire gravemente qualcuno';

  @override
  String get dating_reportSextortion => 'Minaccia di condividere immagini di me';

  @override
  String get dating_reportMoney => 'Mi ha chiesto denaro';

  @override
  String get dating_reportThreats => 'Mi ha minacciato';

  @override
  String get dating_reportEntrapment => 'Credo che sia un profilo falso creato per tendere trappole alle persone';

  @override
  String get dating_reportHarassment => 'Mi molesta';

  @override
  String get dating_reportExplicit => 'Ha inviato messaggi sessuali che non volevo';

  @override
  String get dating_reportImpersonation => 'Usa le foto o l\'identità di qualcun altro';

  @override
  String get dating_reportMarried => 'Sposato o in una relazione';

  @override
  String get dating_reportSpam => 'Spam o vendita di qualcosa';

  @override
  String get dating_reportOther => 'Qualcos\'altro';

  @override
  String get dating_reportMore => 'Raccontaci di più (facoltativo)';

  @override
  String dating_reportBlock(String name) {
    return 'Blocca anche $name';
  }

  @override
  String get dating_reportBlockNoName => 'Blocca anche questa persona';

  @override
  String get dating_reportSend => 'Invia la segnalazione';

  @override
  String get dating_reportOffline => 'Sei offline. La tua segnalazione richiede una connessione; non è stato inviato nulla.';

  @override
  String get dating_reportSentTitle => 'Grazie per avercelo detto';

  @override
  String dating_reportSent(String within, String number) {
    return 'Una persona esamina ogni segnalazione, e puntiamo a guardare segnalazioni come questa entro $within. Se sei in pericolo adesso, chiama $number.';
  }

  @override
  String dating_reportSentNoNumber(String within) {
    return 'Una persona esamina ogni segnalazione, e puntiamo a guardare segnalazioni come questa entro $within. Se sei in pericolo adesso, chiama il numero di emergenza locale.';
  }

  @override
  String dating_reportSentTesting(String number) {
    return 'In fase di test, le segnalazioni vanno alla coda di revisione di prova. Se sei in pericolo adesso, chiama $number.';
  }

  @override
  String get dating_reportSentTestingNoNumber => 'In fase di test, le segnalazioni vanno alla coda di revisione di prova. Se sei in pericolo adesso, chiama il numero di emergenza locale.';

  @override
  String dating_reportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore',
      one: '1 ora',
    );
    return '$_temp0';
  }

  @override
  String dating_reportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get dating_reportScam => 'Hai fatto la cosa giusta. I truffatori sono abili; non è colpa tua.';

  @override
  String get dating_endedReportLine => 'Puoi ancora segnalare un problema per 30 giorni.';

  @override
  String dating_reportNotBlocked(String name) {
    return 'La tua segnalazione è stata inviata, ma il blocco di $name non è andato a buon fine. Puoi riprovare più tardi.';
  }

  @override
  String get dating_reportNotBlockedNoName => 'La tua segnalazione è stata inviata, ma il blocco di questa persona non è andato a buon fine. Puoi riprovare più tardi.';

  @override
  String dating_reportSentNoTime(String number) {
    return 'La tua segnalazione è nella coda di revisione. Se sei in pericolo adesso, chiama $number.';
  }

  @override
  String get dating_reportSentNoTimeNoNumber => 'La tua segnalazione è nella coda di revisione. Se sei in pericolo adesso, chiama il numero di emergenza locale.';

  @override
  String dating_reportNotBlockedEnded(String name) {
    return 'La tua segnalazione è stata inviata, ma il blocco di $name non è andato a buon fine.';
  }

  @override
  String get dating_reportNotBlockedEndedNoName => 'La tua segnalazione è stata inviata, ma il blocco di questa persona non è andato a buon fine.';

  @override
  String dating_reportDanger(String number) {
    return 'Se sei in pericolo adesso, chiama $number.';
  }

  @override
  String get dating_reportDangerNoNumber => 'Se sei in pericolo adesso, chiama il numero di emergenza locale.';

  @override
  String get dating_restrictedSeeWhy => 'Scopri perché';

  @override
  String get dating_restrictedLoading => 'Controllo del tuo account Incontri.';

  @override
  String get dating_restrictedNone => 'Nulla limita il tuo account Incontri.';

  @override
  String dating_restrictedAbout(String label) {
    return 'Riguardo a: $label';
  }

  @override
  String dating_restrictedReason(String label) {
    return 'Motivo: $label.';
  }

  @override
  String get dating_restrictedHold => 'Il tuo profilo Incontri è in pausa mentre esaminiamo una segnalazione. Non è ancora una decisione. Puntiamo a finire entro 24 ore.';

  @override
  String get dating_restrictedVerifyId => 'Verifica con il documento';

  @override
  String dating_restrictedUntil(String date) {
    return 'Il tuo account Incontri è limitato fino al $date.';
  }

  @override
  String get dating_restrictedMeans => 'Cosa significa: fino ad allora non puoi ricevere presentazioni né inviare messaggi negli Incontri. Il resto di Attune funziona come al solito.';

  @override
  String get dating_restrictedClosed => 'Il tuo account Incontri è stato chiuso.';

  @override
  String get dating_appeal => 'Ricorso';

  @override
  String get dating_appealHint => 'Raccontaci cos\'è successo';

  @override
  String get dating_appealSend => 'Invia il ricorso';

  @override
  String get dating_appealSent => 'Ricorso inviato. Una persona diversa da quella che ha preso la prima decisione lo esaminerà entro 7 giorni.';

  @override
  String get dating_appealAccepted => 'Il tuo ricorso è stato accolto. Gli Incontri sono di nuovo aperti.';

  @override
  String get dating_appealRejected => 'Abbiamo riesaminato e la decisione resta.';

  @override
  String get dating_reasonUnderage => 'Dubbi sull\'età';

  @override
  String get dating_reasonCsam => 'Contenuti sessuali che coinvolgono un minore';

  @override
  String get dating_reasonChildSafety => 'La sicurezza dei minori';

  @override
  String get dating_reasonThreatToLife => 'Minacce di uccidere o ferire gravemente qualcuno';

  @override
  String get dating_reasonSextortion => 'Minacce di condividere le immagini di qualcuno';

  @override
  String get dating_reasonMoney => 'Richieste di denaro';

  @override
  String get dating_reasonThreats => 'Minacce a qualcuno';

  @override
  String get dating_reasonEntrapment => 'Un profilo creato per tendere trappole alle persone';

  @override
  String get dating_reasonHarassment => 'Molestie';

  @override
  String get dating_reasonExplicit => 'Messaggi sessuali non voluti';

  @override
  String get dating_reasonImpersonation => 'Uso delle foto o dell\'identità di qualcun altro';

  @override
  String get dating_reasonMarried => 'Essere sposati o in una relazione';

  @override
  String get dating_reasonSpam => 'Spam o vendite';

  @override
  String get dating_reasonOther => 'Violazione delle regole degli Incontri';

  @override
  String get dating_appealOnce => 'Puoi fare ricorso una sola volta. Aggiungi tutto ciò che vuoi farci sapere prima di inviarlo.';

  @override
  String dating_appealCount(int count, int max) {
    return 'Facoltativo. $count di $max caratteri';
  }

  @override
  String get dating_appealAcceptedPaused => 'Il tuo ricorso è stato accolto. Riprendi gli Incontri quando sei pronto.';

  @override
  String dating_restrictedVerifyHelp(String email) {
    return 'Verifica con il documento apre un\'email al nostro team di assistenza all\'indirizzo $email. Allega una foto di un documento d\'identità ufficiale che mostri la tua data di nascita.';
  }

  @override
  String dating_restrictedNoMail(String email) {
    return 'Non si è aperta nessuna app di posta. Puoi scrivere a $email.';
  }

  @override
  String get dating_restrictedHoldPlain => 'Il tuo profilo Incontri è in pausa mentre controlliamo una cosa.';

  @override
  String dating_restrictedIdCode(String code) {
    return 'Includi questo codice nella tua email: $code';
  }

  @override
  String get dating_unlockCaptureLine => 'Interrompi la registrazione o la condivisione dello schermo per inserire il tuo PIN.';

  @override
  String get dating_tripAwayTitle => 'Gli Incontri sono nascosti mentre sei via';

  @override
  String dating_tripAwayBody(String country) {
    return 'Mentre sei in $country, la tua sezione Incontri è nascosta su questo telefono e nessuna nuova persona ti viene presentata. Le tue conversazioni sono al sicuro e tornano quando te ne vai.';
  }

  @override
  String get dating_tripAwayBodyNoPlace => 'Mentre sei via, la tua sezione Incontri è nascosta su questo telefono e nessuna nuova persona ti viene presentata. Le tue conversazioni sono al sicuro e tornano quando rientri.';

  @override
  String get dating_tripSameGenderTitle => 'Alcune presentazioni sono in pausa mentre sei via';

  @override
  String dating_tripSameGenderBody(String country) {
    return 'Mentre sei in $country, le presentazioni tra persone dello stesso genere sono disattivate per te, e quelle che hai sono nascoste su questo telefono. Tornano quando te ne vai.';
  }

  @override
  String get dating_tripSameGenderBodyNoPlace => 'Mentre sei via, le presentazioni tra persone dello stesso genere sono disattivate per te, e quelle che hai sono nascoste su questo telefono. Tornano quando rientri.';

  @override
  String get dating_tripKeepHidden => 'Tienilo nascosto';

  @override
  String get dating_tripShowAnyway => 'Mostralo comunque su questo telefono';

  @override
  String get dating_tripPause => 'Metti in pausa gli Incontri';

  @override
  String get dating_tripSetPin => 'Imposta un PIN';

  @override
  String get dating_tripMore => 'Cosa significa';

  @override
  String get dating_appealSentTesting => 'Ricorso inviato. Una persona diversa da quella che ha preso la prima decisione lo esaminerà.';

  @override
  String get appIcon_title => 'Icona dell\'app';

  @override
  String get appIcon_intro => 'Ad alcune persone piace che le app abbiano un aspetto semplice. L\'icona nella tua schermata Home cambia; Attune funziona allo stesso modo.';

  @override
  String get appIcon_attune => 'Attune';

  @override
  String get appIcon_plain => 'Semplice';

  @override
  String get appIcon_ios => 'Vedrai un messaggio quando l\'icona cambia.';

  @override
  String get appIcon_android => 'Il tuo telefono potrebbe chiudere Attune mentre l\'icona cambia, e l\'icona potrebbe spostarsi o sparire dalla schermata Home. Resta nell\'elenco delle app.';

  @override
  String get appIcon_failed => 'Non è cambiato. Riprova.';

  @override
  String get appIcon_unsupported => 'Questo telefono non può cambiare l\'icona di Attune.';

  @override
  String get dating_readyPlainIcon => 'Ad alcune persone piace che le app abbiano un aspetto semplice.';

  @override
  String get dating_readyPlainIconButton => 'Scegli un\'icona dell\'app';

  @override
  String get dating_linkBecome => 'Diventate una coppia su Attune';

  @override
  String get dating_linkAgreeingTitle => 'A cosa stiamo acconsentendo?';

  @override
  String get dating_linkAgreeingBody => 'I vostri profili Incontri vanno in pausa per entrambi. Condividerete uno spazio privato solo per voi due. Ciascuno di voi può concluderlo in qualsiasi momento.';

  @override
  String dating_linkKeep(String name) {
    return 'Conserva i nostri primi messaggi come una scheda \'Come ci siamo conosciuti\' (solo se acconsente anche $name)';
  }

  @override
  String dating_linkAsk(String name) {
    return 'Chiedi a $name';
  }

  @override
  String get dating_linkNotNow => 'Non ora';

  @override
  String dating_linkAskedYou(String name) {
    return '$name vorrebbe diventare una coppia con te su Attune.';
  }

  @override
  String get dating_linkSee => 'Vedi cosa significa';

  @override
  String get dating_linkYes => 'Sì, facciamolo';

  @override
  String get dating_linkNotRightNow => 'Non adesso';

  @override
  String dating_linkNotReady(String name) {
    return '$name non è ancora pronto.';
  }

  @override
  String get dating_linkDecided => 'Avete deciso insieme.';

  @override
  String get dating_linkDecidedBody => 'I vostri profili Incontri sono in pausa.';

  @override
  String get dating_linkOffline => 'Sei offline. Non è ancora cambiato nulla.';

  @override
  String dating_linkAsked(String name) {
    return 'Hai chiesto a $name.';
  }

  @override
  String get dating_linkTakeBack => 'Ritira la richiesta';

  @override
  String get dating_linkUnavailable => 'Al momento non è possibile.';

  @override
  String dating_linkMatchedChip(String date) {
    return 'Il giorno del vostro match: $date';
  }

  @override
  String get dating_linkOfferTitle => 'Vuoi eliminare il tuo profilo e le tue preferenze degli Incontri?';

  @override
  String get dating_linkOfferBody => 'Potrai configurare di nuovo gli Incontri più tardi.';

  @override
  String get dating_linkOfferDelete => 'Elimina i miei dati degli Incontri';

  @override
  String get dating_linkOfferKeep => 'Per ora tienili';

  @override
  String get dating_howWeMetRow => 'Come ci siamo conosciuti';

  @override
  String get dating_howWeMetRowHint => 'Apre i vostri primi messaggi';

  @override
  String get dating_howWeMetIntro => 'I vostri primi messaggi, come li avete visti entrambi.';

  @override
  String get dating_howWeMetYou => 'Tu';

  @override
  String get dating_howWeMetThem => 'Il tuo partner';

  @override
  String get todos_title => 'Cose da fare';

  @override
  String get todos_seeAll => 'Vedi tutto';

  @override
  String get todos_filterMine => 'Mie';

  @override
  String get todos_filterCouple => 'Di entrambi';

  @override
  String get todos_filterOverdue => 'In ritardo';

  @override
  String get todos_assigneeYou => 'Tu';

  @override
  String get todos_assigneePartner => 'Il tuo partner';

  @override
  String get todos_overdue => 'In ritardo';

  @override
  String get todos_emptyMine => 'Niente nella tua lista';

  @override
  String get todos_emptyCouple => 'Ancora nessuna cosa da fare';

  @override
  String get todos_emptyOverdue => 'Niente in ritardo';

  @override
  String get todos_emptyDetail => 'Aggiungila nella categoria Cose da fare, oppure dai a una voce di una lista un responsabile o una scadenza, e comparirà qui.';

  @override
  String get todos_loading => 'Caricamento delle cose da fare';

  @override
  String get todos_ticked => 'Spuntata';

  @override
  String get todos_undo => 'Annulla';

  @override
  String get todos_alreadyDone => 'Già fatta. È passata alla successiva.';

  @override
  String get todos_truncated => 'Si vedono le prime 200.';

  @override
  String todos_notDone(String text) {
    return '$text, da fare';
  }

  @override
  String get todos_bill => 'Bolletta';

  @override
  String todos_billSemantics(String text, String date, String plan) {
    return '$text, bolletta in scadenza il $date, in $plan';
  }

  @override
  String todos_billOverdueSemantics(String text, String date, String plan) {
    return '$text, bolletta in ritardo dal $date, in $plan';
  }

  @override
  String get todos_openPlan => 'Apri il piano';

  @override
  String get todos_changeDue => 'Cambia la scadenza';

  @override
  String get todos_noDue => 'Nessuna scadenza';

  @override
  String get todos_assignTo => 'Assegna a';

  @override
  String get todos_editDetails => 'Modifica i dettagli';

  @override
  String get todos_assignMe => 'Me';

  @override
  String get todos_assignNoOne => 'Nessuno';

  @override
  String get todos_filterDone => 'Fatte';

  @override
  String get todos_emptyDone => 'Niente spuntato negli ultimi 30 giorni.';

  @override
  String get todos_doneTruncated => 'Quelle più vecchie restano nei loro piani.';

  @override
  String todos_done(String text) {
    return '$text, fatta';
  }

  @override
  String get todos_tickedByYou => 'Spuntata da te';

  @override
  String todos_tickedBy(String name) {
    return 'Spuntata da $name';
  }

  @override
  String get todos_tickedByPartner => 'Spuntata dal tuo partner';

  @override
  String get todos_unticked => 'Spunta tolta';

  @override
  String get todos_yourTurn => 'Tocca a te';

  @override
  String todos_partnerTurn(String name) {
    return 'Tocca a $name';
  }

  @override
  String get todos_filterToday => 'Oggi';

  @override
  String get todos_filterUpcoming => 'In arrivo';

  @override
  String get todos_emptyToday => 'Niente in scadenza oggi';

  @override
  String get todos_emptyUpcoming => 'Niente in arrivo';

  @override
  String get todos_emptyDatedDetail => 'Dai una scadenza a una cosa da fare e comparirà qui.';

  @override
  String get todos_tomorrow => 'Domani';

  @override
  String get notif_planningSection => 'Pianificazione';

  @override
  String get notif_todoReminders => 'Promemoria delle cose da fare';

  @override
  String get notif_todoRemindersSub => 'Un promemoria al mattino del giorno in cui scade una cosa da fare.';

  @override
  String get notif_goalNudges => 'Spunti sugli obiettivi';

  @override
  String get notif_goalNudgesSub => 'Al massimo una volta a settimana, quando un obiettivo resta indietro rispetto al ritmo.';

  @override
  String get dictation_dictate => 'Detta';

  @override
  String get dictation_stop => 'Smetti di dettare';

  @override
  String get dictation_listening => 'In ascolto';

  @override
  String get dictation_stopped => 'Dettatura interrotta';

  @override
  String get dictation_permissionTitle => 'Parla invece di scrivere';

  @override
  String get dictation_permissionBody => 'Attune trasforma ciò che dici in testo, proprio dove stai scrivendo. Ascolta solo mentre il microfono è acceso e non registra né conserva nulla di ciò che dici. Il riconoscimento vocale del tuo telefono fa l\'ascolto, sul telefono stesso dove può; dove non può, il tuo telefono può usare il servizio vocale di Apple o di Google, come fa la dettatura della tastiera.';

  @override
  String get dictation_permissionContinue => 'Continua';

  @override
  String get dictation_permissionNotNow => 'Non ora';

  @override
  String get dictation_needsPermission => 'La dettatura ha bisogno del microfono. Tocca di nuovo il microfono quando sei pronto.';

  @override
  String get dictation_needsPermissionInSettings => 'La dettatura ha bisogno del microfono e del riconoscimento vocale. Puoi attivarli nelle Impostazioni.';

  @override
  String get dictation_openSettings => 'Apri le impostazioni';

  @override
  String get dictation_unavailable => 'La dettatura non è disponibile su questo telefono.';

  @override
  String get dictation_noSpeech => 'Non ho capito. Riprova quando sei pronto.';

  @override
  String get dictation_network => 'La dettatura non è disponibile al momento. Il tuo testo è com\'era.';

  @override
  String get dictation_busy => 'Il servizio vocale del tuo telefono è occupato. Riprova tra un attimo.';

  @override
  String get dictation_voiceMessageRecording => 'Prima finisci il tuo messaggio vocale.';

  @override
  String get dictation_full => 'Più di così qui non ci sta.';

  @override
  String get dictation_languageUnavailable => 'La dettatura non è disponibile in questa lingua su questo telefono.';

  @override
  String get dictation_offlineUnavailable => 'La dettatura ha bisogno del riconoscimento vocale offline del tuo telefono per questa lingua.';

  @override
  String get planningSetup_title => 'Configura il tuo diario';

  @override
  String get planningSetup_skip => 'Salta la configurazione';

  @override
  String get planningSetup_weddingQuestion => 'Quando è il matrimonio?';

  @override
  String get planningSetup_weddingHint => 'Finisce in Eventi, con un conto alla rovescia fino al giorno.';

  @override
  String get planningSetup_weddingRow => 'Il giorno';

  @override
  String get planningSetup_visitQuestion => 'Quando è la vostra prossima visita?';

  @override
  String get planningSetup_visitHint => 'Finisce in un piano per la visita, con un conto alla rovescia.';

  @override
  String get planningSetup_visitRow => 'Prossima visita';

  @override
  String get planningSetup_chooseDate => 'Scegli una data';

  @override
  String get planningSetup_notSure => 'Non lo so ancora';

  @override
  String get planningSetup_billsQuestion => 'Quali bollette dividete?';

  @override
  String get planningSetup_billsHint => 'Il piano delle bollette di questo mese parte da queste.';

  @override
  String get planningSetup_billRent => 'Affitto';

  @override
  String get planningSetup_billElectricity => 'Luce';

  @override
  String get planningSetup_billWater => 'Acqua';

  @override
  String get planningSetup_billInternet => 'Internet';

  @override
  String get planningSetup_billTv => 'TV';

  @override
  String get planningSetup_billOther => 'Qualcos\'altro';

  @override
  String get planningSetup_ideasQuestion => 'Cosa ti piace fare a un appuntamento?';

  @override
  String get planningSetup_ideasHint => 'Finiscono in un elenco di idee per gli appuntamenti.';

  @override
  String get planningSetup_ideaDinnerOut => 'Cena fuori';

  @override
  String get planningSetup_ideaMovies => 'Cinema';

  @override
  String get planningSetup_ideaCooking => 'Cucinare insieme';

  @override
  String get planningSetup_ideaWalks => 'Passeggiate';

  @override
  String get planningSetup_ideaLiveMusic => 'Musica dal vivo';

  @override
  String get planningSetup_ideaGamesNight => 'Serata di giochi';

  @override
  String get planningSetup_ideaNewFood => 'Assaggiare cibi nuovi';

  @override
  String get planningSetup_picksQuestion => 'A cosa state pensando in questo momento?';

  @override
  String get planningSetup_picksHint => 'Scegline quante vuoi. Ognuna avvia un piano.';

  @override
  String get planningSetup_pickTrip => 'Un viaggio';

  @override
  String get planningSetup_pickSaving => 'Risparmiare per qualcosa';

  @override
  String get planningSetup_pickMoving => 'Un trasloco';

  @override
  String get planningSetup_pickWedding => 'Il nostro matrimonio';

  @override
  String get planningSetup_pickBaby => 'Un bambino in arrivo';

  @override
  String get planningSetup_pickTodos => 'Cose da fare di ogni giorno';

  @override
  String get planningSetup_finish => 'Fine';

  @override
  String get planningSetup_failed => 'Non è stato possibile configurare il tuo diario in questo momento. Controlla la connessione e riprova.';

  @override
  String get planningSetup_ready => 'Il tuo diario è pronto.';

  @override
  String get planningSetup_alreadySetUp => 'Il tuo diario è già configurato.';

  @override
  String planningSetup_setUpBy(String name) {
    return '$name ha configurato il vostro diario.';
  }

  @override
  String partnerTicks_one(String name, String task) {
    return '$name ha spuntato \"$task\".';
  }

  @override
  String partnerTicks_many(String name, int count) {
    return '$name ha spuntato $count cose da fare.';
  }

  @override
  String partnerTicks_oneUnnamed(String task) {
    return 'Il tuo partner ha spuntato \"$task\".';
  }

  @override
  String partnerTicks_manyUnnamed(int count) {
    return 'Il tuo partner ha spuntato $count cose da fare.';
  }

  @override
  String get partnerTicks_see => 'Vedi';

  @override
  String get translator_registerGentle => 'Gentile (CNV)';

  @override
  String get translator_registerPlain => 'Parole semplici';

  @override
  String get translator_close => 'Chiudi';

  @override
  String get translator_finding => 'Sto cercando un modo migliore per dirlo...';

  @override
  String get translator_findingHint => 'Di solito ci vuole un momento.';

  @override
  String get translator_rewriteFailed => 'Non è stato possibile riscrivere. Riprova.';

  @override
  String get translator_tryAgain => 'Riprova';

  @override
  String get translator_whatYouWrote => 'Quello che hai scritto';

  @override
  String get translator_oneWay => 'Un modo per dirlo';

  @override
  String get translator_suggestionNote => 'Questa riscrittura è solo un suggerimento: potrebbe non rendere esattamente quello che intendi. Fidati del tuo istinto.';

  @override
  String get translator_sendMine => 'Invia il mio';

  @override
  String get translator_sendThis => 'Invia questo';

  @override
  String get translator_editThis => 'Modifica questo';

  @override
  String get translator_helpMeSay => 'Aiutami a dirlo';

  @override
  String translator_underlyingNeed(String need) {
    return 'Bisogno di fondo: $need';
  }

  @override
  String get translator_limitReached => 'Oggi hai usato molto il traduttore. Riprova domani.';

  @override
  String get translator_need_respect => 'ascolto';

  @override
  String get translator_need_fairness => 'un trattamento equo';

  @override
  String get translator_need_affection => 'sentirsi apprezzati';

  @override
  String get translator_need_security => 'sicurezza';

  @override
  String get translator_need_autonomy => 'spazio';

  @override
  String get translator_need_rest => 'sollievo';

  @override
  String get translator_need_communal_obligation => 'onorare la famiglia e la comunità';

  @override
  String get verdict_coFraming => 'Questo è uno schema ricorrente, non un verdetto su nessuno dei due. Usarlo come prova in una discussione di solito si ritorce contro: se vuoi parlarne, chiedi, non citare.';

  @override
  String get verdict_title => 'Il tuo riepilogo mensile';

  @override
  String get verdict_notEnoughBody => 'Continua a usare Attune coi tuoi tempi e questo riepilogo sarà disponibile quando ci saranno abbastanza elementi su cui basarlo.';

  @override
  String get verdict_strengths => 'Punti di forza';

  @override
  String get verdict_watchAreas => 'Aree da tenere d\'occhio';

  @override
  String get verdict_conversationStarter => 'Uno spunto di conversazione';

  @override
  String get verdict_dismiss => 'Chiudi';

  @override
  String get verdict_notEnoughTitle => 'Ancora pochi dati condivisi';

  @override
  String get verdict_startCheckIn => 'Inizia un check-in';

  @override
  String get verdict_preparing => 'Il tuo riepilogo è in preparazione';

  @override
  String get verdict_preparingBody => 'Ripassa tra poco per vedere gli schemi che emergono dai vostri dati condivisi.';

  @override
  String get verdict_unavailable => 'Il tuo riepilogo non è disponibile in questo momento.';

  @override
  String get verdict_unavailableBody => 'Riprova più tardi.';

  @override
  String get toolkit_repair1 => 'Possiamo ricominciare?';

  @override
  String get toolkit_repair2 => 'Vedo la mia parte in tutto questo.';

  @override
  String get toolkit_repair3 => 'Mi è uscito male.';

  @override
  String get toolkit_repair4 => 'Sto dalla tua parte, anche adesso.';

  @override
  String get toolkit_repair5 => 'Possiamo rallentare?';

  @override
  String get toolkit_repair6 => 'Mi serve un minuto, poi torno.';

  @override
  String get toolkit_apologyLine => 'Una promessa non è una riparazione; un\'azione sì.';

  @override
  String get toolkit_noForgivenessNote => 'Delle scuse non devono chiedere nulla in cambio.';

  @override
  String get toolkit_selfSoothing => '[DRAFT] Fai qualcosa che ti assorba: una passeggiata, della musica, una doccia. Cerca di non rimuginare sulla discussione.';

  @override
  String get toolkit_returnPrompt => 'È ora di riprendere il contatto';

  @override
  String toolkit_backIn(int minutes) {
    return 'Torno tra circa $minutes min';
  }

  @override
  String get toolkit_need_respect => 'di ricevere rispetto';

  @override
  String get toolkit_need_fairness => 'di equità';

  @override
  String get toolkit_need_affection => 'di sentire che tieni a me';

  @override
  String get toolkit_need_security => 'di sentirmi al sicuro con te';

  @override
  String get toolkit_need_autonomy => 'di un po\' di spazio';

  @override
  String get toolkit_need_rest => 'di un po\' di riposo';

  @override
  String get toolkit_need_communal_obligation => 'di onorare la mia famiglia e la mia comunità';

  @override
  String toolkit_apology_did(String did) {
    return 'Mi dispiace di $did.';
  }

  @override
  String toolkit_apology_cost(String cost) {
    return 'So che $cost.';
  }

  @override
  String toolkit_apology_repair(String repair) {
    return 'Per sistemare le cose, $repair.';
  }

  @override
  String toolkit_apology_different(String different) {
    return 'La prossima volta, $different.';
  }

  @override
  String toolkit_start_feeling(String observation, String feeling) {
    return 'Quando $observation, mi sento $feeling.';
  }

  @override
  String toolkit_start_need(String need) {
    return 'Ho bisogno $need.';
  }

  @override
  String toolkit_start_request(String request) {
    return 'Ti andrebbe di $request?';
  }

  @override
  String get toolkit_hm_title => 'In un momento difficile';

  @override
  String get toolkit_hm_subtitle => 'Ognuno compila solo il campo del messaggio. Non viene inviato nulla da solo.';

  @override
  String get toolkit_hm_pause => 'Fai una pausa';

  @override
  String get toolkit_hm_pauseSub => 'Fai un passo indietro, con un orario per tornare';

  @override
  String get toolkit_hm_repair => 'Riparazione';

  @override
  String get toolkit_hm_repairSub => 'Una frase breve per addolcire le cose';

  @override
  String get toolkit_hm_apologise => 'Aiutami a chiedere scusa';

  @override
  String get toolkit_hm_apologiseSub => 'Con parole tue';

  @override
  String get toolkit_hm_start => 'Inizia una conversazione';

  @override
  String get toolkit_hm_startSub => 'Cosa è successo, come ti ha fatto sentire, di cosa hai bisogno';

  @override
  String get toolkit_sendFailed => 'Non è stato possibile inviarlo. Riprova.';

  @override
  String get toolkit_pauseTitle => 'Fai una pausa';

  @override
  String get toolkit_pauseSubtitle => 'Solo tu vedi il timer.';

  @override
  String get toolkit_send => 'Invia';

  @override
  String get toolkit_endNow => 'Termina ora';

  @override
  String get toolkit_notNow => 'Non ora';

  @override
  String get toolkit_start_subtitle => 'Cosa è successo, non chi è l\'altra persona.';

  @override
  String get toolkit_start_whatHappened => 'Cosa è successo';

  @override
  String get toolkit_start_howFelt => 'Come ti ha fatto sentire';

  @override
  String get toolkit_start_whatNeed => 'Di cosa ho bisogno';

  @override
  String get toolkit_start_whatAsking => 'Cosa sto chiedendo';

  @override
  String get toolkit_addToMessage => 'Aggiungi al messaggio';

  @override
  String get toolkit_apology_whatDid => 'Cosa ho fatto';

  @override
  String get toolkit_apology_whatCost => 'Cosa ti è costato';

  @override
  String get toolkit_apology_whatRepair => 'Cosa farò per rimediare';

  @override
  String get toolkit_apology_whatDifferent => 'Una cosa che farò diversamente';

  @override
  String get toolkit_more => 'Altro';

  @override
  String get toolkit_outsidePerspective => 'Un punto di vista esterno qualificato';

  @override
  String get toolkit_start_whenPrefix => 'Quando ';

  @override
  String get toolkit_start_feelPrefix => 'Mi sento ';

  @override
  String get toolkit_start_wouldYouPrefix => 'Ti andrebbe di ';

  @override
  String get toolkit_apology_didPrefix => 'Mi dispiace di ';

  @override
  String get toolkit_apology_costPrefix => 'So che ';

  @override
  String get toolkit_apology_repairPrefix => 'Per sistemare le cose, ';

  @override
  String get toolkit_apology_differentPrefix => 'La prossima volta, ';

  @override
  String get community_vs => 'contro';

  @override
  String get community_entrySubtitle => 'Scopri cosa si chiedono le altre coppie';

  @override
  String get community_typeThisOrThat => 'Questo o quello';

  @override
  String get community_typeTruth => 'Verità';

  @override
  String get community_typeDare => 'Obbligo';

  @override
  String get community_filterAll => 'Tutte';

  @override
  String get community_filterConnecting => 'Che avvicina';

  @override
  String get community_filterRomantic => 'Romantiche';

  @override
  String get community_filterPlayful => 'Giocose';

  @override
  String get community_filterSpicy => 'Piccanti';

  @override
  String get community_toneConnecting => '💙 Che avvicina';

  @override
  String get community_toneRomantic => '❤️ Romantica';

  @override
  String get community_tonePlayful => '😄 Giocosa';

  @override
  String get community_toneSpicy => '🔥 Piccante';

  @override
  String get community_toneIntimate => '🌙 Intima';

  @override
  String community_loadFailed(String error) {
    return 'Impossibile caricare le domande della community: $error';
  }

  @override
  String get community_title => 'Domande della community';

  @override
  String get community_search => 'Cerca domande...';

  @override
  String get community_emptyTitle => 'Ancora nessuna domanda della community';

  @override
  String get community_emptyBody => 'Sfoglia la nostra raccolta in evidenza\no condividi una tua domanda.';

  @override
  String get community_browseFeatured => 'Sfoglia in evidenza';

  @override
  String get community_createQuestion => 'Crea e condividi una domanda';

  @override
  String community_saveFailed(String error) {
    return 'Salvataggio non riuscito: $error';
  }

  @override
  String get community_reportTitle => 'Segnala la domanda';

  @override
  String get community_reportWhy => 'Perché stai segnalando questa domanda?';

  @override
  String get community_cancel => 'Annulla';

  @override
  String get community_reportThanks => 'Grazie per la segnalazione. La esamineremo.';

  @override
  String get community_reasonInappropriate => 'Inappropriata';

  @override
  String get community_reasonOffensive => 'Offensiva';

  @override
  String get community_report => 'Segnala';

  @override
  String community_usedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volte',
      one: '1 volta',
    );
    return 'Usata $_temp0';
  }

  @override
  String get community_saved => '✓ Salvata';

  @override
  String get community_save => 'Salva →';

  @override
  String get subscriptions_couplesTitle => 'Approfondite insieme';

  @override
  String get subscriptions_soloTitle => 'Di più per te';

  @override
  String get subscriptions_couplesWhat => '36 domande, approfondimenti e sessioni con l\'AI, cronologia di Pulse, più pacchetti';

  @override
  String subscriptions_couplesCovers(String couple) {
    return 'Un solo piano copre $couple';
  }

  @override
  String get subscriptions_soloWhat => 'Riflessioni del diario e la tua cronologia di Pulse';

  @override
  String subscriptions_soloJustYou(String couple) {
    return 'Solo per te: le funzioni di $couple richiedono Couples';
  }

  @override
  String subscriptions_trialLine(String date) {
    return 'Hai il mese gratuito fino al $date. Abbonarti adesso fa partire il tuo piano da oggi.';
  }

  @override
  String subscriptions_annualPrice(String price) {
    return '$price / anno';
  }

  @override
  String subscriptions_monthlyPrice(String price) {
    return '$price / mese';
  }

  @override
  String subscriptions_coveredBy(String name, String couple) {
    return '$name copre già $couple.';
  }

  @override
  String get subscriptions_upgradeLine => 'Il tempo Solo che ti resta viene conteggiato.';

  @override
  String get subscriptions_unavailable => 'I piani non sono disponibili in questa versione.';

  @override
  String get subscriptions_loadFailed => 'Impossibile caricare i piani. Riprova tra un momento.';

  @override
  String get subscriptions_retry => 'Riprova';

  @override
  String get subscriptions_restore => 'Ripristina acquisti';

  @override
  String get subscriptions_terms => 'Termini';

  @override
  String get subscriptions_privacy => 'Privacy';

  @override
  String get subscriptions_purchased => 'Tutto pronto.';

  @override
  String get subscriptions_pending => 'Lo sbloccheremo appena lo store conferma.';

  @override
  String get subscriptions_failed => 'Non è andata a buon fine. Se ti è stato addebitato qualcosa, comparirà qui a breve.';

  @override
  String get subscriptions_restored => 'Ripristinato.';

  @override
  String get subscriptions_nothingToRestore => 'Nessun acquisto trovato per questo account.';

  @override
  String get subscriptions_restoreFailed => 'Impossibile ripristinare in questo momento. Riprova tra un momento.';

  @override
  String get subscriptions_alreadyHaveCouples => 'Hai già Couples.';

  @override
  String get subscriptions_alreadyHaveSolo => 'Hai già Solo.';

  @override
  String subscriptions_otherStorePlay(String plan) {
    return 'Il tuo piano $plan è fatturato da Google Play. Annullalo lì per non pagare due volte.';
  }

  @override
  String subscriptions_otherStoreApple(String plan) {
    return 'Il tuo piano $plan è fatturato dall\'App Store. Annullalo lì per non pagare due volte.';
  }

  @override
  String get subscriptions_planCouples => 'Couples';

  @override
  String get subscriptions_planSolo => 'Solo';

  @override
  String get subscriptions_planFree => 'Gratuito';

  @override
  String get subscriptions_plusName => 'Plus';

  @override
  String subscriptions_plusFeature(String feature) {
    return '$feature, funzione Plus';
  }

  @override
  String get subscriptions_partOfPlus => 'Fa parte di Plus.';

  @override
  String get subscriptions_yourPartner => 'Il tuo partner';

  @override
  String get subscriptions_yourPartnerLower => 'il tuo partner';

  @override
  String subscriptions_rowTrial(String date) {
    return 'Couples — mese gratuito fino al $date';
  }

  @override
  String subscriptions_rowCovered(String name) {
    return 'Couples — coperto da $name';
  }

  @override
  String get subscriptions_paymentProblem => 'C\'è un problema con il tuo pagamento. Il tuo piano resta attivo mentre lo store riprova.';

  @override
  String subscriptions_redundant(String partner, String couple) {
    return '$partner ha già un piano che copre $couple, quindi il tuo non serve per ora. Attune non può annullarlo al posto tuo: puoi farlo dalle impostazioni dello store. Il periodo già pagato non può essere rimborsato da Attune.';
  }

  @override
  String subscriptions_partnerCovers(String partner, String couple) {
    return '$partner ha un piano che copre $couple.';
  }

  @override
  String subscriptions_planYearly(String plan) {
    return '$plan — annuale';
  }

  @override
  String subscriptions_planMonthly(String plan) {
    return '$plan — mensile';
  }

  @override
  String subscriptions_renewsOn(String date) {
    return 'Si rinnova il $date';
  }

  @override
  String subscriptions_endsOn(String date) {
    return 'Termina il $date';
  }

  @override
  String get subscriptions_couplesForTwo => 'Il tuo piano Couples è per due persone. Puoi passare a Solo o annullarlo dalle impostazioni dello store.';

  @override
  String subscriptions_freeMonthUntil(String date) {
    return 'Il tuo mese gratuito dura fino al $date.';
  }

  @override
  String get subscriptions_onFree => 'Hai il piano gratuito.';

  @override
  String get subscriptions_paused => 'In pausa — il tuo piano è ancora attivo.';

  @override
  String get subscriptions_plan => 'Piano';

  @override
  String subscriptions_deleteNotice(String plan) {
    return 'Eliminare il tuo account non annulla il tuo piano $plan: lo store continua ad addebitarlo finché non lo annulli.';
  }

  @override
  String get subscriptions_manage => 'Gestisci l\'abbonamento';

  @override
  String get subscriptions_manageGooglePlay => 'Gestisci su Google Play';

  @override
  String get subscriptions_manageAppStore => 'Gestisci nell\'App Store';

  @override
  String get subscriptions_switchToSolo => 'Passa a Solo';

  @override
  String get subscriptions_seePlans => 'Vedi i piani';

  @override
  String get subscriptions_loadingPlan => 'Caricamento del tuo piano';

  @override
  String get subscriptions_loadingPlans => 'Caricamento dei piani';

  @override
  String get subscriptions_seeSolo => 'Vedi Solo';

  @override
  String get subscriptions_manageYourPlan => 'Gestisci il tuo piano';

  @override
  String get subscriptions_dismiss => 'Chiudi';

  @override
  String get help_signing_in_title => 'Accesso';

  @override
  String get help_signing_in_subtitle => 'Codici, numeri e disconnessioni';

  @override
  String get help_signing_in_q1 => 'Il mio codice non è arrivato';

  @override
  String get help_signing_in_a1 => 'Controlla che il paese e il numero siano giusti e che il telefono abbia campo. Quando il conto alla rovescia finisce, tocca \"Invia un nuovo codice\". Se per il tuo numero è disponibile WhatsApp, puoi farti mandare il codice lì.';

  @override
  String get help_signing_in_q2 => 'Dice che il mio codice è sbagliato';

  @override
  String get help_signing_in_a2 => 'Usa il codice più recente: richiederne uno nuovo sostituisce il precedente. Controlla anche il numero sopra le caselle; \"Numero sbagliato? Cambialo\" è sotto di esse.';

  @override
  String get help_signing_in_q3 => 'Ho cambiato numero di telefono';

  @override
  String get help_signing_in_a3 => 'Accedi con il numero che ha il tuo account, quindi se puoi contatta l\'assistenza prima di perdere il vecchio. Dovremo essere sicuri che l\'account sia tuo, e la sola data di nascita non basta mai.';

  @override
  String get help_signing_in_q4 => 'Perché la mia sessione si è chiusa?';

  @override
  String get help_signing_in_a4 => 'La tua sessione potrebbe essere terminata, oppure il telefono potrebbe essere stato disconnesso da un altro (\"Dove hai effettuato l\'accesso\"). Accedi con lo stesso numero e il tuo account sarà come lo avevi lasciato.';

  @override
  String get help_signing_in_q5 => 'Dice che il mio account è in sospeso';

  @override
  String get help_signing_in_a5 => 'A volte dobbiamo controllare un account prima che possa essere usato. Se pensi che sia un errore, contatta l\'assistenza. Un account in sospeso può comunque scaricare i propri dati o essere eliminato.';

  @override
  String get help_signing_in_q6 => 'Dice che Attune è per adulti, ma io lo sono';

  @override
  String get help_signing_in_a6 => 'Attune è per persone dai 18 anni in su. Se hai inserito una data di nascita sbagliata, contatta l\'assistenza.';

  @override
  String get help_account_title => 'Il tuo account';

  @override
  String get help_account_subtitle => 'I tuoi dati, una pausa o l\'uscita';

  @override
  String get help_account_q1 => 'Come cambio il mio nome o la mia foto?';

  @override
  String get help_account_a1 => 'Impostazioni, poi il tuo profilo.';

  @override
  String get help_account_q2 => 'La mia data di nascita è sbagliata';

  @override
  String get help_account_a2 => 'Impostazioni, poi Data di nascita. Puoi correggerla una sola volta, nei primi giorni dopo l\'iscrizione; dopo, contatta l\'assistenza. Gli altri vedono sempre e solo la tua età.';

  @override
  String get help_account_q3 => 'Posso fare una pausa senza eliminare il mio account?';

  @override
  String get help_account_a3 => 'Sì. Puoi mettere in pausa uno spazio condiviso, uscire dall\'account o disattivare le notifiche della chat. Nessuna di queste azioni elimina qualcosa.';

  @override
  String get help_account_q4 => 'Come elimino il mio account?';

  @override
  String get help_account_a4 => 'Impostazioni, in fondo: Elimina l\'account. È definitivo, quindi scarica prima i tuoi dati se ne vuoi una copia.';

  @override
  String get help_partner_title => 'Collegarsi con il partner';

  @override
  String get help_partner_subtitle => 'Inviti e codici';

  @override
  String get help_partner_q1 => 'Come invito il mio partner?';

  @override
  String get help_partner_a1 => 'Apri la scheda Chat e condividi il tuo link o codice di invito. Quando il tuo partner entra con quello, il vostro spazio privato si apre.';

  @override
  String get help_partner_q2 => 'Il codice del mio partner non funziona';

  @override
  String get help_partner_a2 => 'I codici sono di 6 caratteri, tra lettere e numeri. Controllalo con la persona che lo ha inviato. Un codice smette di funzionare quando è stato usato o è scaduto, quindi chiedine uno nuovo.';

  @override
  String get help_partner_q3 => 'Il mio partner è entrato ma vedo ancora l\'invito';

  @override
  String get help_partner_a3 => 'Chiudi del tutto Attune e riaprilo con una connessione a internet. Se mostra ancora l\'invito, controlla che abbia usato il tuo codice più recente.';

  @override
  String get help_chat_title => 'Chat e messaggi';

  @override
  String get help_chat_subtitle => 'Invio, lettura e privacy nella tua chat';

  @override
  String get help_notifications_title => 'Notifiche';

  @override
  String get help_notifications_subtitle => 'Come riceverle e cosa dicono';

  @override
  String get help_notifications_q1 => 'Non ricevo le notifiche';

  @override
  String get help_notifications_a1 => 'Apri Impostazioni, poi Notifiche. Controlla che siano attive per questo telefono e che lo siano anche quelle della chat. Anche una modalità di concentrazione o il risparmio batteria del telefono possono bloccarle.';

  @override
  String get help_notifications_q2 => 'Una notifica può mostrare cosa ha scritto il mio partner?';

  @override
  String get help_notifications_a2 => 'Solo se attivi \"Mostra anteprime dei messaggi\" in Impostazioni, poi Notifiche. Altrimenti dice solo che c\'è un nuovo messaggio.';

  @override
  String get help_privacy_title => 'Privacy e sicurezza';

  @override
  String get help_privacy_subtitle => 'Chi vede cosa, e come restare al sicuro';

  @override
  String get help_dating_title => 'Incontri';

  @override
  String get help_dating_subtitle => 'Presentazioni, match e il tuo profilo';

  @override
  String get help_together_title => 'Piani, diario e giochi';

  @override
  String get help_together_subtitle => 'Le cose che fate insieme';

  @override
  String get help_yourself_title => 'Solo per te';

  @override
  String get help_yourself_subtitle => 'Il tuo diario, i quiz e Guarigione';

  @override
  String get help_not_working_title => 'Qualcosa non funziona';

  @override
  String get help_not_working_subtitle => 'Lento, bloccato o non si carica';

  @override
  String get help_not_working_q1 => 'Una schermata è bloccata o non si carica';

  @override
  String get help_not_working_a1 => 'Controlla la tua connessione a internet, poi chiudi del tutto Attune e riaprilo. Assicurati di avere l\'ultima versione.';

  @override
  String get help_not_working_q2 => 'Perderò qualcosa se reinstallo?';

  @override
  String get help_not_working_a2 => 'Quello che è già stato inviato o salvato resta con il tuo account. Le bozze e tutto ciò che su quel telefono è ancora in attesa di invio possono andare perse, quindi lascia che finiscano prima.';

  @override
  String get help_not_working_q3 => 'Come segnalo un problema?';

  @override
  String get help_not_working_a3 => 'Impostazioni, poi Invia un feedback, e scegli \"Scrivici\". Raccontaci cosa hai fatto e cosa è successo.';

  @override
  String get help_survey_working_veryWell => 'Molto bene';

  @override
  String get help_survey_working_well => 'Bene';

  @override
  String get help_survey_working_okay => 'Così così';

  @override
  String get help_survey_working_notWell => 'Non molto bene';

  @override
  String get help_survey_working_badly => 'Male';

  @override
  String get help_survey_withoutIt_very => 'Ne sentirei molto la mancanza';

  @override
  String get help_survey_withoutIt_somewhat => 'Ne sentirei un po\' la mancanza';

  @override
  String get help_survey_withoutIt_not => 'Non mi dispiacerebbe';

  @override
  String get help_survey_feature_chat => 'Chat';

  @override
  String get help_survey_feature_stories => 'Storie';

  @override
  String get help_survey_feature_plans => 'Calendario e promemoria';

  @override
  String get help_survey_feature_couplesJournal => 'Diario di coppia';

  @override
  String get help_survey_feature_map => 'Mappa';

  @override
  String get help_survey_feature_games => 'Giochi';

  @override
  String get help_survey_feature_pulse => 'Pulse';

  @override
  String get help_survey_feature_aiHelp => 'Chiedi ad Attune';

  @override
  String get help_survey_feature_dating => 'Incontri';

  @override
  String get help_survey_feature_quizzes => 'Quiz';

  @override
  String get help_survey_feature_reflection => 'Diario di riflessione';

  @override
  String get help_survey_feature_healing => 'Guarigione';

  @override
  String get help_survey_feature_opinions => 'Opinioni';

  @override
  String get help_survey_feature_other => 'Altro';

  @override
  String get help_survey_why_hardToFind => 'È difficile da trovare';

  @override
  String get help_survey_why_confusing => 'È confuso';

  @override
  String get help_survey_why_slowOrBroken => 'È lento o non funziona';

  @override
  String get help_survey_why_notNeeded => 'Non mi serve';

  @override
  String get help_survey_why_uncomfortable => 'Mi mette a disagio';

  @override
  String get help_survey_why_missing => 'Gli manca qualcosa';

  @override
  String get help_feedback_notRead => 'I feedback non vengono letti subito. Se hai bisogno di aiuto adesso, apri l\'assistenza.';

  @override
  String get help_feedback_thanksLine => 'Grazie. Una persona del nostro team li legge tutti.';

  @override
  String get help_feedback_writeHint => 'Evita di includere messaggi privati e dati di altre persone. Da qui non possiamo risponderti; per una risposta usa Aiuto.';

  @override
  String get help_survey_it => 'questo';

  @override
  String help_survey_q_leastWhy(String feature) {
    return 'Cosa non ti convince di $feature?';
  }

  @override
  String help_survey_questionOf(int number, int total, String title) {
    return 'Domanda $number di $total. $title';
  }

  @override
  String help_survey_chooseUpTo(int count) {
    return 'Scegline fino a $count.';
  }

  @override
  String help_survey_outOf10(int number) {
    return '$number su 10';
  }

  @override
  String get help_feedback_notInStore => 'Attune non è ancora nello store. Grazie per aver voluto valutarla.';

  @override
  String get help_feedback_rate => 'Valuta Attune';

  @override
  String get help_feedback_rateSub => 'Nell\'App Store o su Google Play';

  @override
  String get help_feedback_survey => 'Rispondi a un breve sondaggio';

  @override
  String get help_feedback_surveySub => 'Circa due minuti, e puoi saltare qualsiasi domanda';

  @override
  String get help_feedback_write => 'Scrivici';

  @override
  String get help_feedback_writeSub => 'Un suggerimento, o qualcosa che è andato storto';

  @override
  String get help_feedback_title => 'Invia un feedback';

  @override
  String get help_feedback_openSupport => 'Apri l\'assistenza';

  @override
  String get help_feedback_limit => 'Ne hai inviati molti oggi. Riprova domani.';

  @override
  String get help_feedback_invalid => 'Non siamo riusciti a inviarlo. Prova a scriverlo in modo diverso.';

  @override
  String get help_feedback_failed => 'Non siamo riusciti a inviarlo. Controlla la connessione e riprova.';

  @override
  String get help_feedback_thanks => 'Grazie';

  @override
  String get help_feedback_thanksBody => 'Una persona del nostro team li legge tutti.';

  @override
  String get help_done => 'Fatto';

  @override
  String get help_feedback_pictureTooBig => 'Quell\'immagine è troppo grande. Provane un\'altra.';

  @override
  String get help_feedback_hintSuggestion => 'Cosa renderebbe Attune migliore?';

  @override
  String get help_feedback_hintProblem => 'Cosa hai fatto e cosa è successo?';

  @override
  String get help_tooLong => 'È un po\' lungo. Accorcialo.';

  @override
  String get help_feedback_kindSuggestion => 'Un suggerimento';

  @override
  String get help_feedback_kindProblem => 'Qualcosa è andato storto';

  @override
  String get help_send => 'Invia';

  @override
  String get help_feedback_screenshotHint => 'Facoltativo. Escludi i messaggi privati; lo eliminiamo dopo 90 giorni.';

  @override
  String get help_feedback_addScreenshot => 'Aggiungi uno screenshot';

  @override
  String get help_feedback_screenshotAdded => 'Screenshot aggiunto';

  @override
  String get help_feedback_yourScreenshot => 'Il tuo screenshot';

  @override
  String get help_feedback_remove => 'Rimuovi';

  @override
  String get help_title => 'Aiuto';

  @override
  String get help_search => 'Con cosa hai bisogno di aiuto?';

  @override
  String get help_noAnswers => 'Nessuna risposta per questo';

  @override
  String get help_noAnswersBody => 'Prova con altre parole, o chiedici.';

  @override
  String get help_stillNeed => 'Hai ancora bisogno di aiuto?';

  @override
  String get help_emailUs => 'Scrivici via email e ti risponderà una persona.';

  @override
  String get help_survey_answerOne => 'Rispondi ad almeno una domanda per inviarlo.';

  @override
  String get help_survey_leaveTitle => 'Uscire dal sondaggio?';

  @override
  String get help_survey_leaveBody => 'Le tue risposte non verranno inviate.';

  @override
  String get help_survey_leave => 'Esci';

  @override
  String get help_survey_keepGoing => 'Continua';

  @override
  String get help_survey_q_working => 'Come ti trovi con Attune?';

  @override
  String get help_survey_q_withoutIt => 'Come ti sentiresti se non potessi più usare Attune?';

  @override
  String get help_survey_q_usesMost => 'Cosa usi di più?';

  @override
  String get help_survey_q_likesLeast => 'Cosa ti piace meno?';

  @override
  String get help_survey_q_improve => 'Cosa andrebbe migliorato di più?';

  @override
  String get help_survey_q_improveHow => 'Come potremmo renderlo migliore?';

  @override
  String get help_survey_q_addFeature => 'C\'è qualcosa che aggiungeresti ad Attune?';

  @override
  String get help_survey_q_recommend => 'Quanto è probabile che consiglieresti Attune a una persona di cui ti fidi?';

  @override
  String get help_survey_q_anythingElse => 'Altro che vuoi farci sapere?';

  @override
  String get help_survey_chooseAny => 'Scegli quelle che ti rappresentano.';

  @override
  String get help_survey_scaleHint => '0 è per niente probabile, 10 è molto probabile.';

  @override
  String get help_survey_leaveOutPrivate => 'Evita di includere messaggi privati e nomi.';

  @override
  String get help_survey_nothing => 'Niente, mi piace tutto';

  @override
  String get help_survey_ownWords => 'Con parole tue';

  @override
  String get help_survey_leaveTooltip => 'Esci dal sondaggio';

  @override
  String get help_continue => 'Continua';

  @override
  String get help_skip => 'Salta';

  @override
  String get location_for15Minutes => 'Per 15 minuti';

  @override
  String get location_for1Hour => 'Per 1 ora';

  @override
  String get location_for8Hours => 'Per 8 ore';

  @override
  String get location_updatedJustNow => 'Aggiornato proprio ora';

  @override
  String location_updatedMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuti fa',
      one: '1 minuto fa',
    );
    return 'Aggiornato $_temp0';
  }

  @override
  String location_updatedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ore fa',
      one: '1 ora fa',
    );
    return 'Aggiornato $_temp0';
  }

  @override
  String location_stopFailed(String time) {
    return 'Attune non è riuscita a connettersi a internet per interrompere la condivisione. Il tuo partner potrebbe continuare a vedere la tua ultima posizione finché non torni online. La condivisione si interrompe allora, o al più tardi alle $time.';
  }

  @override
  String location_requestTooSoon(String time) {
    return 'Hai chiesto poco fa. Puoi chiedere di nuovo dopo le $time.';
  }

  @override
  String get location_requestNotOpen => 'In questa chat non puoi chiedere dove si trova il tuo partner in questo momento.';

  @override
  String get location_requestFailed => 'La tua richiesta non è stata inviata. Controlla la connessione e riprova.';

  @override
  String get location_youAskedPartner => 'Hai chiesto al tuo partner dove si trova';

  @override
  String location_youAskedName(String name) {
    return 'Hai chiesto dove si trova $name';
  }

  @override
  String get location_partnerWouldLikePartner => 'Il tuo partner vorrebbe sapere dove ti trovi';

  @override
  String location_partnerWouldLikeName(String name) {
    return '$name vorrebbe sapere dove ti trovi';
  }

  @override
  String get location_firstUseNote => 'Condividi la tua posizione solo perché lo vuoi. Nessuno, nemmeno il tuo partner, dovrebbe metterti pressione. Se ti senti sotto pressione o non al sicuro, qui c\'è aiuto.';

  @override
  String get location_emergency => 'In caso di emergenza, chiama il tuo numero di emergenza locale. Attune non è un servizio di emergenza.';

  @override
  String get location_frequentRequestNote => 'Ti chiedono spesso dove sei? Non devi mai condividerlo.';

  @override
  String get location_accuracyOneMetre => 'Precisione di circa 1 metro';

  @override
  String location_accuracyKm(String km) {
    return 'Precisione di circa $km km';
  }

  @override
  String location_accuracyMetres(int metres) {
    return 'Precisione di circa $metres metri';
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
      other: '$hours ore',
      one: '1 ora',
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
  String get location_practicallyTogether => 'Praticamente insieme';

  @override
  String location_away(String time) {
    return 'A $time di distanza';
  }

  @override
  String location_awayOnFoot(String time) {
    return 'A $time a piedi';
  }

  @override
  String location_byRoad(String time) {
    return 'A $time in auto';
  }

  @override
  String location_theyInCity(String city) {
    return 'Il tuo partner a $city';
  }

  @override
  String location_nameInCity(String name, String city) {
    return '$name a $city';
  }

  @override
  String get location_togetherToday => 'Insieme oggi';

  @override
  String get location_togetherTomorrow => 'Insieme domani';

  @override
  String location_daysUntilTogether(int days) {
    return 'Mancano $days giorni a quando sarete insieme';
  }

  @override
  String location_apartForNow(String distance) {
    return '$distance di distanza per ora';
  }

  @override
  String location_apart(String distance) {
    return '$distance di distanza';
  }

  @override
  String location_clockWhereTheyAre(String time) {
    return '$time dove si trova';
  }

  @override
  String location_clockThere(String time) {
    return '$time lì';
  }

  @override
  String get location_yourPartnerLower => 'il tuo partner';

  @override
  String get location_notifTitle => 'Condivisione della tua posizione';

  @override
  String get location_notifChannel => 'Posizione in tempo reale';

  @override
  String location_notifText(String chatName, String until) {
    return 'Stai condividendo la tua posizione con $chatName fino alle $until';
  }

  @override
  String location_bannerSharing(String until) {
    return 'Stai condividendo la tua posizione fino alle $until';
  }

  @override
  String get location_stop => 'Interrompi';

  @override
  String location_bubbleMineUntil(String until) {
    return 'Stai condividendo la posizione in tempo reale · fino alle $until';
  }

  @override
  String location_bubbleTheirsUntil(String name, String until) {
    return '$name sta condividendo la posizione in tempo reale · fino alle $until';
  }

  @override
  String get location_bubbleEnded => 'Posizione in tempo reale terminata';

  @override
  String get location_bubbleTitle => 'Posizione in tempo reale';

  @override
  String get location_bubbleMapMine => 'La tua posizione in tempo reale';

  @override
  String location_bubbleMapTheirs(String name) {
    return 'Posizione di $name';
  }

  @override
  String location_mapOf(String mapLabel) {
    return 'Una mappa di $mapLabel';
  }

  @override
  String get location_opensInMaps => 'La apre in Mappe';

  @override
  String location_bubbleStale(String name) {
    return 'Il telefono di $name non invia aggiornamenti da un po\', quindi questo potrebbe non essere il punto in cui si trova ora.';
  }

  @override
  String get location_stopSharing => 'Interrompi la condivisione';

  @override
  String get location_seeSupport => 'Vedi le opzioni di supporto';

  @override
  String get location_dismissNote => 'Chiudi questa nota';

  @override
  String get location_beforeYouAsk => 'Prima di chiedere o condividere';

  @override
  String get location_continue => 'Continua';

  @override
  String get location_notNow => 'Non ora';

  @override
  String get location_shareMine => 'Condividi la mia posizione';

  @override
  String get location_shareDistance => 'Condividi a che distanza siete';

  @override
  String get location_shareDistanceSub => 'Mostra la distanza, mai una posizione';

  @override
  String get location_together => 'Insieme';

  @override
  String get location_close => 'Chiudi';

  @override
  String get location_addPhoto => 'Aggiungi una foto';

  @override
  String get location_photoSentNote => 'La foto verrà inviata insieme al luogo.';

  @override
  String get location_removePhoto => 'Rimuovi la foto';

  @override
  String get location_photo => 'Foto';

  @override
  String get location_opensFullScreen => 'La apre a schermo intero';

  @override
  String location_sharedLocation(String label) {
    return 'Una posizione condivisa, $label';
  }

  @override
  String location_sharedLocationNote(String label, String note) {
    return 'Una posizione condivisa, $label, con una nota: $note';
  }

  @override
  String location_describedPhoto(String described) {
    return '$described, e una foto';
  }

  @override
  String get location_requestTitle => 'Chiedi la posizione';

  @override
  String get location_requestSending => 'Invio della tua richiesta';

  @override
  String location_requestSub(String name) {
    return 'Chiedi dove si trova $name. Può scegliere se condividerla';
  }

  @override
  String get location_placeNotFound => 'Non è stato possibile trovare quel luogo sulla mappa. Provane un altro.';

  @override
  String get location_addNote => 'Aggiungi una nota';

  @override
  String get location_sendPhotoFailed => 'La tua posizione non è stata inviata perché non è stato possibile caricare la foto. Controlla la connessione e riprova.';

  @override
  String get location_sendFailed => 'La tua posizione non è stata inviata. Controlla la connessione e riprova.';

  @override
  String get location_refresh => 'Trova di nuovo dove ti trovi';

  @override
  String get location_preciseTab => 'Posizione precisa';

  @override
  String get location_nearbyTab => 'Luoghi vicini';

  @override
  String get location_whatIsShared => 'Cosa viene condiviso';

  @override
  String get location_backToMe => 'Torna a dove ti trovi';

  @override
  String get location_searchHint => 'Cerca o inserisci un indirizzo';

  @override
  String get location_sendThis => 'Invia questa posizione';

  @override
  String get location_sendThisSub => 'Il punto sotto lo spillo sulla mappa';

  @override
  String get location_sendCurrent => 'Invia la tua posizione attuale';

  @override
  String get location_finding => 'Sto cercando dove ti trovi';

  @override
  String get location_notFoundNow => 'Non è stato possibile trovare la tua posizione proprio ora. Tocca aggiorna in alto per riprovare, oppure cerca un luogo in Luoghi vicini.';

  @override
  String get location_moveMap => 'Sposta la mappa per scegliere un punto.';

  @override
  String get location_searchResults => 'Risultati della ricerca';

  @override
  String get location_searchUnavailable => 'La ricerca non è disponibile in questo momento. Riprova tra un momento.';

  @override
  String get location_keepTyping => 'Continua a scrivere per cercare un luogo.';

  @override
  String get location_noMatch => 'Nessun luogo corrisponde a questa ricerca.';

  @override
  String get location_findingNearby => 'Sto cercando i luoghi vicini';

  @override
  String get location_nearbyUnavailable => 'Al momento non è possibile mostrare i luoghi vicini. Puoi comunque cercare un luogo.';

  @override
  String get location_noNearby => 'Nessun luogo vicino trovato';

  @override
  String get location_searchOrMove => 'Cerca un luogo, oppure sposta la mappa in Posizione precisa per scegliere un punto.';

  @override
  String get location_loadingPlaces => 'Caricamento dei luoghi';

  @override
  String get location_serviceOff => 'La localizzazione è disattivata su questo telefono, quindi la tua posizione attuale non viene mostrata. Puoi comunque cercare un luogo, oppure attivare la localizzazione in Impostazioni.';

  @override
  String get location_noPermission => 'Attune non può vedere dove ti trovi, quindi la tua posizione attuale non viene mostrata. Puoi comunque cercare un luogo, oppure consentire la posizione ad Attune in Impostazioni.';

  @override
  String get location_openSettings => 'Apri Impostazioni';

  @override
  String get location_explainOne => 'Viene inviato solo il luogo che scegli, una volta, quando tocchi invia. Il tuo partner lo vede nella chat come una piccola mappa con il suo nome e la tua nota, e può aprirlo in Mappe.';

  @override
  String get location_explainTwo => 'Attune non condivide mai da sola dove ti trovi, e dopo l\'invio nulla si aggiorna. Entro 5 minuti dall\'invio puoi eliminare il messaggio, e il suo luogo viene eliminato con esso. Dopo, resta nella chat.';

  @override
  String get location_explainThree => 'Se scegli di condividere la tua posizione in tempo reale, il tuo partner vede dove ti trovi mentre ti muovi, per 15 minuti, 1 ora o 8 ore. Viene conservata solo la tua ultima posizione, e viene eliminata quando la condivisione termina.';

  @override
  String get location_liveNoAccess => 'Attune non può vedere dove ti trovi, quindi la tua posizione in tempo reale non può essere condivisa. Per condividerla, consenti la posizione ad Attune in Impostazioni.';

  @override
  String get location_liveNoFix => 'Non è stato possibile trovare la tua posizione proprio ora, quindi non è stato condiviso nulla. Riprova tra un momento.';

  @override
  String get location_liveFailed => 'La tua posizione in tempo reale non è stata condivisa. Controlla la connessione e riprova.';

  @override
  String get location_shareLive => 'Condividi la posizione in tempo reale';

  @override
  String get location_shareLiveSub => 'Il tuo partner vede dove ti trovi mentre ti muovi, per il tempo che scegli';

  @override
  String get location_share => 'Condividi';

  @override
  String get location_liveExplainOne => 'Il tuo partner vede dove ti trovi nella chat, con aggiornamenti mentre ti muovi, fino all\'ora che scegli. Puoi interrompere la condivisione in qualsiasi momento.';

  @override
  String get location_liveExplainTwo => 'Viene conservata solo la tua ultima posizione, e viene eliminata quando la condivisione termina. La condivisione termina anche se disattivi la localizzazione o esci dall\'account.';

  @override
  String get couple_widgetNothingYet => 'Ancora niente da mostrare';

  @override
  String couple_widgetDays(int days) {
    return '$days giorni';
  }

  @override
  String get couple_widgetUntilTogether => 'a quando sarete insieme';

  @override
  String get coupleMap_widgetToggle => 'Mostra la distanza nella mia schermata Home';

  @override
  String get coupleMap_widgetToggleSub => 'Nessun nome né luogo. Cancellato dall\'uscita rapida.';

  @override
  String get coupleMap_widgetPreview => 'La tua schermata Home mostra più o meno questo';

  @override
  String get coupleMap_widgetHowToIos => 'Tieni premuta la schermata Home, tocca +, poi cerca Attune';

  @override
  String get coupleMap_widgetHowToAndroid => 'Tieni premuta la schermata Home, tocca Widget, poi cerca Attune';

  @override
  String get coupleMap_updateFailed => 'Non è stato possibile aggiornare la tua zona. Riprova.';

  @override
  String get coupleMap_noPlacesToRemove => 'Nessun luogo da rimuovere';

  @override
  String coupleMap_removedPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rimossi $count luoghi',
      one: 'Rimosso 1 luogo',
    );
    return '$_temp0';
  }

  @override
  String coupleMap_pausedLeft(String left) {
    return 'In pausa · ancora $left';
  }

  @override
  String coupleMap_approximate(String place) {
    return '$place · approssimativo';
  }

  @override
  String get coupleMap_pinToMap => 'Fissa sulla nostra mappa';

  @override
  String coupleMap_pinToMapSub(String sub) {
    return 'Fissa sulla nostra mappa. $sub';
  }

  @override
  String get coupleMap_sharing => 'Condivisione';

  @override
  String get coupleMap_chipOff => 'Disattivata';

  @override
  String get coupleMap_chipPaused => 'In pausa';

  @override
  String coupleMap_chipPausedFor(String left) {
    return 'In pausa · $left';
  }

  @override
  String get coupleMap_chipLocationOff => 'La posizione è disattivata per Attune';

  @override
  String coupleMap_chipSharingWith(String name) {
    return 'Condivido la mia zona con $name';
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
  String get coupleMap_noticeNotSharing => 'Scopri a che distanza siete: condivide il tuo quartiere, mai il tuo indirizzo';

  @override
  String get coupleMap_noticeLocationOff => 'Attiva la posizione per Attune per condividere la tua zona';

  @override
  String get coupleMap_noticeJustYou => 'Al momento sulla mappa ci sei solo tu';

  @override
  String get coupleMap_together => 'Insieme';

  @override
  String coupleMap_togetherIn(String city) {
    return 'Insieme · $city';
  }

  @override
  String coupleMap_inCity(String city) {
    return 'a $city';
  }

  @override
  String get coupleMap_back => 'Indietro';

  @override
  String get coupleMap_satellite => 'Vista satellite';

  @override
  String get coupleMap_mapView => 'Vista mappa';

  @override
  String get coupleMap_storiesBoth => 'Storie: di tutti e due';

  @override
  String get coupleMap_storiesMine => 'Storie: mie';

  @override
  String coupleMap_storiesPartner(String name) {
    return 'Storie: $name';
  }

  @override
  String get coupleMap_recentre => 'Ricentra su di noi';

  @override
  String get coupleMap_list => 'Elenco';

  @override
  String get coupleMap_zoomIn => 'Ingrandisci';

  @override
  String get coupleMap_zoomOut => 'Riduci';

  @override
  String get coupleMap_pinHint => 'Le storie che fissi dalla fotocamera appaiono qui';

  @override
  String get coupleMap_pinPaused => 'La tua zona è in pausa';

  @override
  String get coupleMap_pinNearHome => 'Sembra vicino alla tua zona di casa';

  @override
  String get coupleMap_pinNotFound => 'Non è stato possibile trovare questo luogo';

  @override
  String get coupleMap_pinAllow => 'Consenti la posizione ad Attune per fissare i luoghi';

  @override
  String get coupleMap_pinTurnOn => 'Attiva la posizione per fissare i luoghi';

  @override
  String get coupleMap_pinFinding => 'Sto cercando questo luogo…';

  @override
  String get coupleMap_asksLocation => 'Chiede la posizione';

  @override
  String get coupleMap_opensSettings => 'Apre Impostazioni';

  @override
  String get coupleMap_you => 'Tu';

  @override
  String get coupleMap_areaShared => 'La tua zona è condivisa';

  @override
  String get coupleMap_onMap => 'Sulla mappa';

  @override
  String get coupleMap_onOurMap => 'Sulla nostra mappa';

  @override
  String get coupleMap_loadFailed => 'Non è stato possibile caricare la tua mappa. Riprova.';

  @override
  String get coupleMap_loading => 'Caricamento della tua mappa…';

  @override
  String coupleMap_chipSemantics(String label) {
    return 'Condivisione: $label';
  }

  @override
  String get coupleMap_chipHint => 'Apre le impostazioni di condivisione';

  @override
  String get coupleMap_homeConfirmTitle => 'Usare il punto in cui ti trovi adesso come zona di casa?';

  @override
  String get coupleMap_homeConfirmBody => 'Resta su questo telefono. I punti fissati vicino a essa partono disattivati.';

  @override
  String get coupleMap_useHere => 'Usa questo punto';

  @override
  String get coupleMap_cancel => 'Annulla';

  @override
  String get coupleMap_homeNotFound => 'Non è stato possibile trovare dove ti trovi. Riprova.';

  @override
  String get coupleMap_removeAllTitle => 'Rimuovere tutti i tuoi luoghi?';

  @override
  String get coupleMap_removeAllBody => 'Le tue storie restano.';

  @override
  String get coupleMap_removeAll => 'Rimuovi tutti';

  @override
  String get coupleMap_untilTurnedOn => 'Finché non la riattivi';

  @override
  String get coupleMap_backNextOpen => 'Poi di nuovo attiva alla prossima apertura';

  @override
  String get coupleMap_shareArea => 'Condividi la mia zona approssimativa';

  @override
  String get coupleMap_shareAreaSub => 'Il tuo quartiere, mai il tuo indirizzo. Si aggiorna quando apri Attune.';

  @override
  String get coupleMap_pause1 => 'Pausa di 1 ora';

  @override
  String get coupleMap_pause8 => 'Pausa di 8 ore';

  @override
  String get coupleMap_pauseUntil => 'Pausa finché non riprendo';

  @override
  String get coupleMap_resume => 'Riprendi';

  @override
  String get coupleMap_pausedUntilResume => 'In pausa finché non riprendi';

  @override
  String get coupleMap_pauseNote => 'La pausa vi nasconde a vicenda. Nessuno viene avvisato.';

  @override
  String get coupleMap_warnHome => 'Avvisami vicino a casa';

  @override
  String get coupleMap_warnHomeSub => 'Usa il punto in cui ti trovi adesso. Resta solo su questo telefono.';

  @override
  String get coupleMap_homeSet => 'Zona di casa impostata';

  @override
  String get coupleMap_homeSetSub => 'I punti fissati vicino a essa partono disattivati';

  @override
  String get coupleMap_clearHome => 'Cancella la zona di casa';

  @override
  String get coupleMap_clearHomeSub => 'Dimenticala su questo telefono';

  @override
  String get coupleMap_removeAllMine => 'Rimuovi tutti i miei luoghi';

  @override
  String get coupleMap_removeAllMineSub => 'Le tue storie restano';

  @override
  String get timeline_typeMilestone => 'Traguardo';

  @override
  String get timeline_typeConflict => 'Conflitto';

  @override
  String get timeline_typeHighlight => 'Momento speciale';

  @override
  String get timeline_typeFirst => 'Prima volta';

  @override
  String get timeline_typeAnniversary => 'Anniversario';

  @override
  String get timeline_typeWin => 'Vittoria';

  @override
  String get timeline_logAMoment => 'Registra un momento';

  @override
  String timeline_editType(String type) {
    return 'Modifica: $type';
  }

  @override
  String get timeline_whatHappenedTitle => 'Cosa è successo?';

  @override
  String get timeline_hintMilestone => 'ad es. Ci siamo fidanzati, Siamo andati a vivere insieme';

  @override
  String get timeline_hintConflict => 'ad es. Litigio sui programmi, Disaccordo sui soldi';

  @override
  String get timeline_hintHighlight => 'ad es. Serata di coppia perfetta, Mi ha fatto ridere tantissimo';

  @override
  String get timeline_hintFirst => 'ad es. Primo bacio, Primo viaggio insieme';

  @override
  String get timeline_hintAnniversary => 'ad es. 1 anno insieme, Anniversario di fidanzamento';

  @override
  String get timeline_hintDefault => 'Inserisci un titolo';

  @override
  String get timeline_you => 'Tu';

  @override
  String get timeline_partner => 'Partner';

  @override
  String timeline_storyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count storie',
      one: '1 storia',
    );
    return '$_temp0';
  }

  @override
  String timeline_upcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in arrivo',
      one: 'In arrivo',
    );
    return '$_temp0';
  }

  @override
  String get timeline_allMonths => 'Tutti i mesi';

  @override
  String get timeline_reminderFailed => 'Non è stato possibile aggiungere quel promemoria: riprova dal Calendario.';

  @override
  String get timeline_chooseType => 'Scegli che tipo di momento è.';

  @override
  String get timeline_giveTitle => 'Dagli un titolo.';

  @override
  String get timeline_saveFailed => 'Non è stato possibile salvare quel momento. Riprova.';

  @override
  String get timeline_revisitTitle => 'Vuoi un promemoria per ripensarci il prossimo anno?';

  @override
  String get timeline_revisitBody => 'Vi avviseremo entrambi più o meno in questa data ogni anno.';

  @override
  String get timeline_revisitYes => 'Aggiungilo';

  @override
  String get timeline_revisitNo => 'Non ora';

  @override
  String get timeline_whatKind => 'Che tipo di momento?';

  @override
  String get timeline_whenWasIt => 'Quando è stato?';

  @override
  String get timeline_howDidItFeel => 'Come è stato viverlo?';

  @override
  String get timeline_save => 'Salva';

  @override
  String get timeline_whatHappened => 'Cosa è successo';

  @override
  String get timeline_whatHappenedSub => 'Un titolo breve che riconoscerete entrambi. La nota serve solo per i dettagli.';

  @override
  String get timeline_titleLabel => 'Titolo';

  @override
  String get timeline_noteLabel => 'Nota (facoltativa)';

  @override
  String get timeline_noteHint => 'Cosa è successo? Come è stato viverlo?';

  @override
  String get timeline_when => 'Quando';

  @override
  String get timeline_whenSub => 'Il giorno in cui è successo. Può essere anche di anni fa.';

  @override
  String get timeline_dateLabel => 'Data';

  @override
  String get timeline_whoSees => 'Chi lo vede';

  @override
  String get timeline_whoSeesSub => 'Solo per me lo tiene fuori dalla cronologia del tuo partner. Ti aiuta comunque a ripensarci.';

  @override
  String get timeline_justForMe => 'Solo per me';

  @override
  String get timeline_howItFelt => 'Come è stato viverlo';

  @override
  String get timeline_howItFeltSub => 'Facoltativo. Lascia stare se preferisci non dirlo.';

  @override
  String get timeline_notSet => 'Non impostato';

  @override
  String get timeline_moodDifficult => 'Difficile';

  @override
  String get timeline_moodAmazing => 'Fantastico';

  @override
  String get timeline_typeScreenNote => 'I momenti che registri compaiono nella vostra cronologia condivisa, quindi li vede anche il tuo partner. Un conflitto può restare solo per te.';

  @override
  String get timeline_loadingMonth => 'Caricamento di questo mese';

  @override
  String get timeline_today => 'Oggi';

  @override
  String get timeline_tomorrow => 'Domani';

  @override
  String timeline_emptyMonth(String monthName) {
    return 'Ancora niente a $monthName.';
  }

  @override
  String get timeline_emptyMonthSub => 'Tocca + per aggiungere un momento, un promemoria o un piano.';

  @override
  String timeline_thisWeek(String range) {
    return 'Questa settimana · $range';
  }

  @override
  String timeline_weekRange(int w, String range) {
    return 'Settimana $w · $range';
  }

  @override
  String get timeline_all => 'Tutte';

  @override
  String timeline_week(int w) {
    return 'Settimana $w';
  }

  @override
  String timeline_emptyWeek(int week) {
    return 'Niente nella settimana $week.';
  }

  @override
  String get timeline_noRelationship => 'Nessuna relazione attiva trovata';

  @override
  String timeline_loadFailed(String error) {
    return 'Errore nel caricamento del calendario: $error';
  }

  @override
  String get timeline_momentSaved => 'Momento salvato.';

  @override
  String get timeline_addCalendar => 'Aggiungi al calendario';

  @override
  String get timeline_addCalendarSub => 'Un orario da tenere: cena alle 7, il dentista, un pomeriggio impegnato';

  @override
  String get timeline_startPlan => 'Inizia un piano';

  @override
  String get timeline_startPlanSub => 'Elenchi, un budget e un conto alla rovescia, in Pianificazione';

  @override
  String get timeline_logAMomentSub => 'Un traguardo, un conflitto, un momento speciale...';

  @override
  String get timeline_addReminder => 'Aggiungi un promemoria';

  @override
  String get timeline_addReminderSub => 'Un anniversario, un compleanno o qualsiasi data';

  @override
  String get timeline_iNoticed => 'Ho notato…';

  @override
  String get timeline_iNoticedSub => 'Un grazie per qualcosa di specifico';

  @override
  String get timeline_shareWin => 'Condividi una vittoria';

  @override
  String get timeline_shareWinSub => 'Una bella notizia, grande o piccola';

  @override
  String timeline_addToDay(String date) {
    return 'Aggiungi al $date';
  }

  @override
  String get timeline_legendStory => 'Storia';

  @override
  String get timeline_legendUpcoming => 'In arrivo';

  @override
  String get timeline_addToThisDay => 'Aggiungi a questo giorno';

  @override
  String get timeline_whatsOn => 'Cosa c\'è';

  @override
  String get timeline_dayEmpty => 'Nessun momento o piano in questo giorno.';

  @override
  String get timeline_loadingDay => 'Caricamento di questo giorno';

  @override
  String get timeline_loadingStories => 'Caricamento delle storie';

  @override
  String get timeline_dayStoriesFailed => 'Non è stato possibile caricare le storie di questo giorno.';

  @override
  String get timeline_retry => 'Riprova';

  @override
  String get timeline_monthStoriesFailed => 'Non è stato possibile caricare le storie di questo mese.';

  @override
  String get timeline_loadingMonthStories => 'Caricamento delle storie di questo mese';

  @override
  String get timeline_edit => 'Modifica';

  @override
  String get timeline_delete => 'Elimina';

  @override
  String get timeline_onlyYou => 'Solo tu puoi vederlo';

  @override
  String get timeline_mood => 'Umore:';

  @override
  String timeline_loggedBy(String loggedByName) {
    return 'Registrato da: $loggedByName';
  }

  @override
  String get timeline_listEmptyTitle => 'La storia della vostra relazione inizia qui.';

  @override
  String get timeline_listEmptySub => 'Registra il tuo primo momento: un traguardo, un momento speciale, o anche un conflitto che avete superato insieme.';

  @override
  String timeline_storiesFromDay(String label) {
    return 'Storie di questo giorno, $label';
  }

  @override
  String get timeline_storiesWord => 'Storie';

  @override
  String get opinions_opinionWord => 'Opinione';

  @override
  String get opinions_report => 'Segnala';

  @override
  String get opinions_hide => 'Nascondi questa opinione';

  @override
  String get opinions_hideSub => 'Non la vedrai più nei tuoi feed';

  @override
  String get opinions_mute => 'Silenzia questa persona';

  @override
  String get opinions_muteSub => 'Smetti di vedere le sue opinioni';

  @override
  String get opinions_edit => 'Modifica';

  @override
  String get opinions_editSub => 'Entro 15 minuti dalla pubblicazione';

  @override
  String get opinions_copyText => 'Copia il testo';

  @override
  String get opinions_copied => 'Copiato negli appunti';

  @override
  String get opinions_delete => 'Elimina';

  @override
  String get opinions_reportThisOpinion => 'Segnala questa opinione';

  @override
  String get opinions_reportThanks24 => 'Grazie. La esamineremo entro 24 ore.';

  @override
  String get opinions_unavailable => 'Questa opinione non è disponibile.';

  @override
  String get opinions_tabOpinions => 'Opinioni';

  @override
  String get opinions_tabReposts => 'Repost';

  @override
  String get opinions_tabBookmarks => 'Salvate';

  @override
  String get opinions_signInNeeded => 'Accedi per eseguire questa azione';

  @override
  String get opinions_following => 'Ora segui.';

  @override
  String get opinions_unfollowFailed => 'Non è stato possibile smettere di seguire.';

  @override
  String get opinions_followFailed => 'Non è stato possibile seguire.';

  @override
  String get opinions_unfollow => 'Smetti di seguire';

  @override
  String get opinions_follow => 'Segui';

  @override
  String get opinions_profileEmptyMine => 'Non hai ancora pubblicato nessuna opinione';

  @override
  String get opinions_noOpinionsYet => 'Ancora nessuna opinione';

  @override
  String get opinions_nothingReposted => 'Ancora nessun repost';

  @override
  String get opinions_nothingRepostedSub => 'Tocca l\'icona di ripetizione su qualsiasi opinione per condividerla e tenerla qui.';

  @override
  String get opinions_nothingSaved => 'Ancora niente di salvato';

  @override
  String get opinions_nothingSavedSub => 'Tocca il segnalibro su qualsiasi opinione per tenerla qui per dopo.';

  @override
  String get opinions_commentEditClosed => 'Quel commento non può più essere modificato: la finestra di 15 minuti si è chiusa.';

  @override
  String get opinions_commentLength => 'Un commento deve avere tra 1 e 5000 caratteri.';

  @override
  String get opinions_editSaveFailed => 'Non è stato possibile salvare quella modifica.';

  @override
  String get opinions_deleteCommentTitle => 'Eliminare questo commento?';

  @override
  String get opinions_cannotUndo => 'Questa azione non può essere annullata.';

  @override
  String opinions_postCommentFailed(String e) {
    return 'Pubblicazione del commento non riuscita: $e';
  }

  @override
  String get opinions_noComments => 'Ancora nessun commento';

  @override
  String get opinions_noCommentsSub => 'Cosa ne pensi? Dì pure la tua';

  @override
  String get opinions_replyingTo => 'Risposta a';

  @override
  String get opinions_addComment => 'Aggiungi un commento...';

  @override
  String get opinions_seeMore => 'Vedi altro';

  @override
  String get opinions_cancel => 'Annulla';

  @override
  String get opinions_saving => 'Salvataggio…';

  @override
  String get opinions_save => 'Salva';

  @override
  String get opinions_reply => 'Rispondi';

  @override
  String get opinions_likeFailed => 'Non è stato possibile aggiornare il tuo like.';

  @override
  String get opinions_reportThisComment => 'Segnala questo commento';

  @override
  String get opinions_all => 'Tutti';

  @override
  String get opinions_discoverEmptySub => 'Sii la prima persona a condividere il tuo pensiero';

  @override
  String get opinions_writeFirst => 'Scrivi la tua prima opinione';

  @override
  String get opinions_editOpinion => 'Modifica l\'opinione';

  @override
  String get opinions_editHint => 'Di\' quello che pensi…';

  @override
  String get opinions_editRule => 'Le modifiche sono consentite entro 15 minuti dalla pubblicazione. I post modificati mostrano l\'etichetta \"modificato\".';

  @override
  String get opinions_postEditClosed => 'Quel post non può più essere modificato: la finestra di 15 minuti si è chiusa.';

  @override
  String get opinions_opinionLength => 'La tua opinione deve avere tra 1 e 5000 caratteri.';

  @override
  String opinions_charsLeft(int remaining) {
    return '$remaining caratteri rimanenti';
  }

  @override
  String get opinions_followingLoggedOutTitle => 'Nessuna opinione';

  @override
  String get opinions_followingLoggedOutSub => 'Accedi per vedere le opinioni delle persone che segui';

  @override
  String get opinions_followingEmpty => 'Non segui ancora nessuno';

  @override
  String get opinions_followingEmptySub => 'Vai su Scopri per trovare voci in cui ti riconosci';

  @override
  String get opinions_mutedTitle => 'Silenziati';

  @override
  String get opinions_noOneMuted => 'Nessuno silenziato';

  @override
  String get opinions_noOneMutedSub => 'Silenzia qualcuno dal menu della sua opinione per smettere di vedere i suoi post nei tuoi feed.';

  @override
  String opinions_mutedWhen(String mutedAt) {
    return 'Silenziamento: $mutedAt';
  }

  @override
  String get opinions_unmute => 'Riattiva';

  @override
  String get opinions_unmuted => 'Riattivato. I suoi post possono riapparire.';

  @override
  String get opinions_unmuteFailed => 'Non è stato possibile riattivare quella persona.';

  @override
  String get opinions_needPhonePost => 'Continua con il numero di telefono dalla Chat per pubblicare un\'opinione.';

  @override
  String get opinions_needPhoneQuote => 'Continua con il numero di telefono dalla Chat per citare le opinioni.';

  @override
  String opinions_postFailed(String e) {
    return 'Pubblicazione non riuscita: $e';
  }

  @override
  String get opinions_post => 'Pubblica';

  @override
  String get opinions_composeHint => 'Cosa hai in mente?';

  @override
  String get opinions_shareHonestly => 'Condividi con sincerità';

  @override
  String get opinions_shareHonestlySub => 'Le opinioni sono un feed pubblico di pensieri sinceri sulle relazioni e sugli incontri. Aggiungi dei tag così chi sta vivendo la stessa cosa può trovarla.';

  @override
  String get opinions_anonymous => 'Anonime per scelta';

  @override
  String get opinions_anonymousSub => 'Gli altri vedono solo il tuo nome utente e lo stato della tua relazione nel momento in cui pubblichi, mai il tuo nome o la tua foto. Tieni fuori i dettagli che potrebbero identificare te o il tuo partner.';

  @override
  String get opinions_quotes => 'Citazioni';

  @override
  String get opinions_engagement => 'Interazioni';

  @override
  String get opinions_noQuotes => 'Ancora nessuna citazione';

  @override
  String get opinions_noQuotesSub => 'Quando qualcuno cita questa opinione per aggiungere un suo pensiero, compare qui.';

  @override
  String get opinions_noReposts => 'Ancora nessun repost';

  @override
  String get opinions_noRepostsSub => 'Quando qualcuno ripubblica questa opinione, compare qui.';

  @override
  String get opinions_addTooltip => 'Aggiungi un\'opinione';

  @override
  String get opinions_tags => 'Tag';

  @override
  String get opinions_tabFollowing => 'Seguiti';

  @override
  String get opinions_tabDiscover => 'Scopri';

  @override
  String get opinions_quoteTitle => 'Cita l\'opinione';

  @override
  String get opinions_quoteHint => 'Aggiungi il tuo punto di vista…';

  @override
  String opinions_followingTag(String tag) {
    return 'Ora segui #$tag.';
  }

  @override
  String get opinions_unfollowTagFailed => 'Non è stato possibile smettere di seguire quel tag.';

  @override
  String get opinions_followTagFailed => 'Non è stato possibile seguire quel tag.';

  @override
  String opinions_noTagged(String tag) {
    return 'Nessuna opinione con il tag #$tag';
  }

  @override
  String get opinions_noTaggedSub => 'Quando pubblichi, aggiungi questo tag a un\'opinione per iniziare.';

  @override
  String get opinions_findByTag => 'Trova opinioni con un tag';

  @override
  String get opinions_noMatchingTag => 'Nessun tag corrispondente';

  @override
  String get opinions_noMatchingTagSub => 'I tag sono un elenco fisso, quindi esistono solo questi argomenti.';

  @override
  String get opinions_hidden => 'Nascosta. Non la vedrai più.';

  @override
  String get opinions_hideFailed => 'Non è stato possibile nasconderla.';

  @override
  String get opinions_muted => 'Non vedrai più i post di questa persona.';

  @override
  String get opinions_muteFailed => 'Non è stato possibile silenziare quella persona.';

  @override
  String get opinions_unsaveFailed => 'Non è stato possibile rimuoverla dai salvati.';

  @override
  String get opinions_saveFailed => 'Non è stato possibile salvarla.';

  @override
  String get opinions_repostOwn => 'Non puoi ripubblicare la tua stessa opinione.';

  @override
  String get opinions_unrepostFailed => 'Non è stato possibile annullare quel repost.';

  @override
  String get opinions_repostFailed => 'Non è stato possibile ripubblicarla.';

  @override
  String get opinions_reactOwn => 'Non puoi reagire alla tua stessa opinione.';

  @override
  String get opinions_someone => 'Qualcuno';

  @override
  String get opinions_quotedGone => 'Questa opinione non è più disponibile';

  @override
  String opinions_followersSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' follower',
      one: ' follower',
    );
    return '$_temp0';
  }

  @override
  String opinions_commentsSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' commenti',
      one: ' commento',
    );
    return '$_temp0';
  }

  @override
  String opinions_agoWeeks(int n) {
    return '$n sett fa';
  }

  @override
  String opinions_agoDays(int n) {
    return '$n g fa';
  }

  @override
  String opinions_agoHours(int n) {
    return '$n h fa';
  }

  @override
  String opinions_agoMinutes(int n) {
    return '$n min fa';
  }

  @override
  String get opinions_justNow => 'adesso';

  @override
  String get opinions_reasonRealPerson => 'Identifica una persona reale';

  @override
  String get opinions_reasonHarmful => 'Contenuti dannosi o pericolosi';

  @override
  String get opinions_reasonExplicit => 'Contenuti sessuali espliciti';

  @override
  String get opinions_reasonHate => 'Discorsi d\'odio o discriminazione';

  @override
  String get opinions_reasonSpam => 'Spam';

  @override
  String get opinions_reasonOther => 'Altro';

  @override
  String get stories_prepTooLong => 'Quel video dura più di un minuto.';

  @override
  String get stories_prepTooShort => 'Quel video è troppo breve. Tieni premuto un po\' di più.';

  @override
  String stories_prepCouldntPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Non è stato possibile preparare quella foto. Riprova.',
        'other': 'Non è stato possibile preparare quel video. Riprova.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepNotSavedTry(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Quella foto non è stata salvata. Riprova.',
        'other': 'Quel video non è stato salvato. Riprova.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntRead(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Non è stato possibile leggere quella foto. Riprova.',
        'other': 'Non è stato possibile leggere quel video. Riprova.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntSave(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Non è stato possibile salvare quella foto. Riprova.',
        'other': 'Non è stato possibile salvare quel video. Riprova.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_placeDropped => 'Condivisa senza un luogo. Non siamo riusciti a trovare dove ti trovi in tempo.';

  @override
  String get stories_signInToShare => 'Accedi di nuovo per condividere una storia.';

  @override
  String get stories_couldNotPost => 'Non è stato possibile pubblicarla.';

  @override
  String stories_retryPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Non è stato possibile preparare quella foto. Tocca Condividi per riprovare.',
        'other': 'Non è stato possibile preparare quel video. Tocca Condividi per riprovare.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_noticePlaceDropped => 'La tua storia è stata condivisa senza un luogo. Non siamo riusciti a trovare dove ti trovi in tempo.';

  @override
  String get stories_noticeTooLong => 'La tua storia non è stata condivisa. Quel video dura più di un minuto. Registrane uno più breve per condividerla.';

  @override
  String get stories_noticeTooShort => 'La tua storia non è stata condivisa. Quel video era troppo breve. La prossima volta tieni premuto un po\' di più.';

  @override
  String stories_noticePrepared(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'La tua storia non è stata condivisa. Non è stato possibile preparare quella foto. Scattala di nuovo per condividerla.',
        'other': 'La tua storia non è stata condivisa. Non è stato possibile preparare quel video. Giralo di nuovo per condividerla.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSaved(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'La tua storia non è stata condivisa. Quella foto non è stata salvata. Scattala di nuovo per condividerla.',
        'other': 'La tua storia non è stata condivisa. Quel video non è stato salvato. Giralo di nuovo per condividerla.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeUnreadable(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'La tua storia non è stata condivisa. Non è stato possibile leggere quella foto. Scattala di nuovo per condividerla.',
        'other': 'La tua storia non è stata condivisa. Non è stato possibile leggere quel video. Giralo di nuovo per condividerla.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSavedAfter(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'La tua storia non è stata condivisa. Non è stato possibile salvare quella foto. Scattala di nuovo per condividerla.',
        'other': 'La tua storia non è stata condivisa. Non è stato possibile salvare quel video. Giralo di nuovo per condividerla.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeOther(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'La tua storia non è stata condivisa. Qualcosa è andato storto nella preparazione di quella foto. Scattala di nuovo per condividerla.',
        'other': 'La tua storia non è stata condivisa. Qualcosa è andato storto nella preparazione di quel video. Giralo di nuovo per condividerlo.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outMissing(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Questa foto non è più su questo telefono.',
        'other': 'Questo video non è più su questo telefono.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outTooLarge(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Questa foto è troppo grande per essere pubblicata.',
        'other': 'Questo video è troppo grande per essere pubblicato.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outRejected(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Questa foto non può essere pubblicata.',
        'other': 'Questo video non può essere pubblicato.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outForbidden => 'Non puoi più pubblicare in questa storia.';

  @override
  String stories_outInvalid(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Non è stato possibile pubblicare questa foto.',
        'other': 'Non è stato possibile pubblicare questo video.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outSlow(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'La tua connessione era troppo lenta per pubblicare questa foto. Riprova con il Wi-Fi.',
        'other': 'La tua connessione era troppo lenta per pubblicare questo video. Riprova con il Wi-Fi.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outSignIn => 'Accedi di nuovo per pubblicare la tua storia.';

  @override
  String get stories_outDefault => 'Non è stato possibile pubblicare la tua storia.';

  @override
  String get stories_pendingStuck => 'Sto ancora cercando di pubblicare la tua storia. Potrebbe essere già stata pubblicata, quindi controlla la tua storia.';

  @override
  String get stories_pendingWaiting => 'In attesa di connessione. La tua storia verrà pubblicata quando torni online.';

  @override
  String get stories_posting => 'Pubblicazione della tua storia…';

  @override
  String get stories_ringAdd => 'Aggiungi alla tua storia';

  @override
  String stories_ringMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
    );
    return 'La tua storia, $_temp0';
  }

  @override
  String stories_ringPostingCount(int posted) {
    return 'La tua storia, in pubblicazione, $posted pubblicati';
  }

  @override
  String get stories_ringPosting => 'La tua storia, in pubblicazione';

  @override
  String stories_ringPartnerAllSeen(String name, int active) {
    String _temp0 = intl.Intl.pluralLogic(
      active,
      locale: localeName,
      other: '$active elementi',
      one: '1 elemento',
    );
    return 'Storia di $name, $_temp0, tutti visti';
  }

  @override
  String stories_ringPartnerNew(String name, int fresh, int active) {
    return 'Storia di $name, $fresh nuovi su $active';
  }

  @override
  String stories_dayRingMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
    );
    return 'Le tue storie di questo giorno, $_temp0';
  }

  @override
  String stories_dayRingPartner(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
    );
    return 'Le storie di $name di questo giorno, $_temp0';
  }

  @override
  String stories_dayRingPartnerUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
    );
    return 'Le storie del tuo partner di questo giorno, $_temp0';
  }

  @override
  String get stories_ringsOffline => 'Sei offline';

  @override
  String get stories_ringsRefreshFailed => 'Non è stato possibile aggiornare le tue storie';

  @override
  String get stories_ringsLoadFailed => 'Non è stato possibile caricare le tue storie';

  @override
  String get stories_ringsShowingLast => 'Mostro le ultime che questo telefono ha visto.';

  @override
  String get stories_ringsTryAgain => 'Riprova tra un momento.';

  @override
  String get stories_ringsLoadOnline => 'Si caricheranno quando torni online.';

  @override
  String get stories_stillPosting => 'Ancora in pubblicazione. Sarà qui tra un momento.';

  @override
  String stories_orphaned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non è stato possibile pubblicare $count storie di una relazione precedente.',
      one: 'Non è stato possibile pubblicare una storia di una relazione precedente.',
    );
    return '$_temp0';
  }

  @override
  String stories_countStories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count storie',
      one: '1 storia',
    );
    return '$_temp0';
  }

  @override
  String get stories_pastOpenAgain => 'Questo spazio è di nuovo aperto. Eliminale dal calendario.';

  @override
  String get stories_pastDeleteFailed => 'Non è stato possibile eliminare. Riprova.';

  @override
  String get stories_pastDeleteOffline => 'Non è stato possibile eliminare. Controlla la connessione, poi riprova.';

  @override
  String get stories_pastTitle => 'Le tue storie dei capitoli passati';

  @override
  String stories_pastSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count storie che solo tu puoi vedere ed eliminare',
      one: '1 storia che solo tu puoi vedere ed eliminare',
    );
    return '$_temp0';
  }

  @override
  String get stories_pastIntro => 'Storie che hai pubblicato in uno spazio condiviso in pausa o terminato. Nessuno può vederle ora. Restano finché non le elimini; uno spazio terminato viene eliminato, insieme alle sue storie, 12 mesi dopo la chiusura.';

  @override
  String get stories_loadingYours => 'Caricamento delle tue storie';

  @override
  String get stories_loadYoursFailed => 'Non è stato possibile caricare le tue storie.';

  @override
  String get stories_tryAgain => 'Riprova';

  @override
  String get stories_pastNothingLeft => 'Qui non resta più nulla.';

  @override
  String get stories_pastScreenTitle => 'Storie dei capitoli passati';

  @override
  String get stories_pastDeleteTitle => 'Eliminare queste storie?';

  @override
  String stories_pastDeleteCanDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le tue $count storie di questo spazio verranno eliminate definitivamente.',
      one: 'La tua storia di questo spazio verrà eliminata definitivamente.',
    );
    return '$_temp0 Se ne vuoi una copia, scarica prima i tuoi dati.';
  }

  @override
  String stories_pastDeleteNoDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le tue $count storie di questo spazio verranno eliminate definitivamente.',
      one: 'La tua storia di questo spazio verrà eliminata definitivamente.',
    );
    return 'Non possono più essere scaricate. $_temp0';
  }

  @override
  String get stories_delete => 'Elimina';

  @override
  String get stories_pastDeleted => 'Eliminate.';

  @override
  String stories_pastNotAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'restano $count storie',
      one: 'resta 1 storia',
    );
    return 'Non tutte eliminate: $_temp0. Riprova.';
  }

  @override
  String get stories_pastDeleteOneTitle => 'Eliminare questa storia?';

  @override
  String get stories_pastDeleteOneBody => 'Verrà eliminata definitivamente.';

  @override
  String stories_pastRange(String first, String last) {
    return 'dal $first al $last';
  }

  @override
  String get stories_pastDeleting => 'Eliminazione…';

  @override
  String stories_pastDeleteAll(int count) {
    return 'Elimina tutte e $count';
  }

  @override
  String get stories_pastDeletingSem => 'Eliminazione delle tue storie';

  @override
  String stories_pastDeleteAllSem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elimina tutte e $count le storie',
      one: 'Elimina 1 storia',
    );
    return '$_temp0';
  }

  @override
  String get stories_hideThem => 'Nascondile';

  @override
  String get stories_seeThem => 'Mostrale';

  @override
  String get stories_couldntLoadThem => 'Non è stato possibile caricarle.';

  @override
  String get stories_video => 'Video';

  @override
  String get stories_photo => 'Foto';

  @override
  String get stories_deleting => 'Eliminazione';

  @override
  String stories_pastDeleteItem(String kind, String date) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'video': 'Elimina il video del $date',
        'other': 'Elimina la foto del $date',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_chapterPaused => 'Uno spazio in pausa';

  @override
  String get stories_chapterClosed => 'Uno spazio chiuso';

  @override
  String stories_chapterEnded(String date) {
    return 'Uno spazio terminato il $date';
  }

  @override
  String stories_discardTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Scartare questa foto?',
        'other': 'Scartare questo video?',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_discardBody => 'Non è stato condiviso.';

  @override
  String get stories_keep => 'Tieni';

  @override
  String get stories_discard => 'Scarta';

  @override
  String get stories_camSaveFailed => 'Non è stato possibile salvarlo. Riprova.';

  @override
  String get stories_replyStillHere => 'Quella storia non è più disponibile. La tua risposta è ancora qui.';

  @override
  String stories_progressOf(int current, int total) {
    return 'Storia $current di $total';
  }

  @override
  String get stories_paused => 'In pausa';

  @override
  String get stories_playing => 'In riproduzione';

  @override
  String get stories_deleteStoryTitle => 'Eliminare questa storia?';

  @override
  String get stories_deleteStoryBody => 'La rimuove definitivamente dalla sequenza e dal calendario. Questa azione non può essere annullata.';

  @override
  String get stories_cancel => 'Annulla';

  @override
  String get stories_deleteFailed => 'Non è stato possibile eliminare questa storia.';

  @override
  String get stories_removePlaceTitle => 'Rimuovere dalla nostra mappa?';

  @override
  String get stories_removePlaceBody => 'La storia resta. Il suo luogo viene rimosso definitivamente.';

  @override
  String get stories_remove => 'Rimuovi';

  @override
  String get stories_removePlaceFailed => 'Non è stato possibile rimuovere il luogo. Riprova.';

  @override
  String get stories_replySent => 'Risposta inviata';

  @override
  String get stories_replyFailed => 'Non è stato possibile inviare la tua risposta.';

  @override
  String get stories_you => 'Tu';

  @override
  String get stories_partner => 'Partner';

  @override
  String get stories_removeFromMap => 'Rimuovi dalla mappa';

  @override
  String get stories_deleteStory => 'Elimina questa storia';

  @override
  String get stories_closeStory => 'Chiudi la storia';

  @override
  String get stories_replyHint => 'Rispondi alla storia...';

  @override
  String get stories_sendReply => 'Invia la risposta';

  @override
  String get stories_viewer => 'Visualizzatore di storie';

  @override
  String get stories_viewerHintIos => 'Scorri verso l\'alto o verso destra per la storia successiva, verso il basso o verso sinistra per la precedente. Per mettere in pausa o riprodurre, usa l\'azione Metti in pausa la storia.';

  @override
  String get stories_viewerHintOther => 'Scorri verso l\'alto o verso destra per la storia successiva, verso il basso o verso sinistra per la precedente. Tocca due volte e tieni premuto per mettere in pausa o riprodurre.';

  @override
  String get stories_playStory => 'Riproduci la storia';

  @override
  String get stories_pauseStory => 'Metti in pausa la storia';

  @override
  String get stories_loadStoryFailed => 'Non è stato possibile caricare questa storia.';

  @override
  String get stories_retry => 'Riprova';

  @override
  String get stories_next => 'Avanti';

  @override
  String get stories_noneToShow => 'Nessuna storia da mostrare.';

  @override
  String get stories_alreadyPosted => 'È già stata pubblicata. Puoi eliminarla dalla tua storia.';

  @override
  String get stories_mayHavePosted => 'Potrebbe essere già stata pubblicata: controlla la tua storia.';

  @override
  String get stories_discardStuckBody => 'Potrebbe essere già stata pubblicata. Controlla prima la tua storia. Se non lo è, non può essere recuperata.';

  @override
  String get stories_cancelStoryTitle => 'Annullare questa storia?';

  @override
  String get stories_cancelStoryBody => 'Non è ancora stata pubblicata.';

  @override
  String get stories_keepPosting => 'Continua a pubblicare';

  @override
  String get stories_cancelStory => 'Annulla la storia';

  @override
  String get stories_discardNotPosted => 'Non è stata pubblicata e non può essere recuperata.';

  @override
  String get stories_discardOneTitle => 'Scartare questa storia?';

  @override
  String get stories_discardManyTitle => 'Scartare queste storie?';

  @override
  String get stories_discardManyBody => 'Non sono state pubblicate e non possono essere recuperate.';

  @override
  String get stories_justNow => 'Adesso';

  @override
  String stories_minutesShort(int n) {
    return '$n min';
  }

  @override
  String stories_hoursShort(int n) {
    return '$n h';
  }

  @override
  String get stories_seen => 'Vista';

  @override
  String stories_seenBy(String name) {
    return 'Vista da $name';
  }

  @override
  String get stories_reviewPhoto => 'La tua foto, non ancora condivisa';

  @override
  String get stories_reviewVideo => 'Il tuo video, non ancora condiviso';

  @override
  String get stories_retake => 'Rifai';

  @override
  String get stories_share => 'Condividi';

  @override
  String get stories_sharing => 'Condivisione…';

  @override
  String stories_spokenPostedDateTime(String date, String time) {
    return 'pubblicata il $date alle $time';
  }

  @override
  String stories_spokenPostedAt(String time) {
    return 'pubblicata alle $time';
  }

  @override
  String get stories_spokenJustNow => 'adesso';

  @override
  String stories_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti fa',
      one: '1 minuto fa',
    );
    return '$_temp0';
  }

  @override
  String stories_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore fa',
      one: '1 ora fa',
    );
    return '$_temp0';
  }

  @override
  String get stories_ok => 'OK';

  @override
  String get ai_ideas => 'Idee';

  @override
  String get ai_nearby => 'Nelle vicinanze';

  @override
  String get ai_justMe => 'Solo io';

  @override
  String get ai_bothOfUs => 'Tutti e due';

  @override
  String get ai_start => 'Inizia';

  @override
  String get ai_approveAndStart => 'Approva e inizia';

  @override
  String get ai_reviewAgain => 'Rivedi di nuovo';

  @override
  String get ai_checkAgain => 'Controlla di nuovo';

  @override
  String get ai_shareToChat => 'Condividi nella chat';

  @override
  String get ai_shareWithPartner => 'Condividi con il tuo partner';

  @override
  String get ai_discard => 'Scarta';

  @override
  String get ai_endSession => 'Termina la sessione';

  @override
  String get ai_includeRecent => 'Includi i messaggi recenti';

  @override
  String get ai_shortened => 'Abbreviato';

  @override
  String get ai_waitingPartnerApprove => 'In attesa che il tuo partner approvi.';

  @override
  String get ai_contextChanged => 'Il contesto è cambiato. Rivedilo prima di iniziare.';

  @override
  String get ai_emptyTranscript => 'Ancora niente qui. Chiedi qualcosa qui sotto.';

  @override
  String get ai_sessionEnded => 'Questa sessione è terminata.';

  @override
  String get ai_sessionsUnavailable => 'Le sessioni non sono disponibili in questo momento.';

  @override
  String get ai_genericRedirect => 'Posso aiutarti con idee o luoghi nelle vicinanze. Vuoi provare una di queste?';

  @override
  String get ai_supportResources => 'Risorse di supporto';

  @override
  String get ai_ok => 'OK';

  @override
  String get ai_whatKind => 'Di che tipo?';

  @override
  String get ai_whoCanSee => 'Chi può vederlo?';

  @override
  String get ai_reviewWhatAttuneSees => 'Rivedi cosa vedrà Attune';

  @override
  String get ai_onlyYouCanSee => 'Solo tu puoi vederlo';

  @override
  String get ai_askForSomething => 'Chiedi qualcosa';

  @override
  String get ai_draftExpired => 'Questo suggerimento è scaduto: chiedi di nuovo';

  @override
  String get ai_nearbyDisclosure => 'Attune userà la tua posizione approssimativa per suggerire luoghi nelle vicinanze. Viene usata solo per questa richiesta e non viene memorizzata.';

  @override
  String get ai_allow => 'Consenti';

  @override
  String get ai_anythingSpecific => 'Qualcosa di specifico? (facoltativo)';

  @override
  String get ai_ideasHint => 'ad es. qualcosa di tranquillo, al chiuso';

  @override
  String get ai_generate => 'Genera';

  @override
  String get ai_privatePreview => 'Anteprima privata: solo tu puoi vederla';

  @override
  String get ai_shareInChat => 'Condividi nella chat';

  @override
  String get ai_editAsMine => 'Modifica come mio messaggio';

  @override
  String get ai_close => 'Chiudi';

  @override
  String get ai_getIdeas => 'Ottieni idee';

  @override
  String get ai_uncertaintyFraming => 'Attune non può sapere cosa intendesse il tuo partner. Queste sono possibili interpretazioni, non una risposta.';

  @override
  String get ai_cannotReadMessage => 'Attune non può offrire una lettura di questo messaggio.';

  @override
  String get ai_understandFooter => 'Sono supposizioni basate solo sulle parole. Solo l\'altra persona sa cosa intendeva. Se si tratta di fiducia, un punto di vista esterno qualificato aiuta più di una lettura.';

  @override
  String get ai_possibleWaysToRead => 'Possibili modi di leggere questo messaggio';

  @override
  String get ai_readCleared => 'Questa lettura è stata cancellata quando hai lasciato Attune, per mantenerla privata.';

  @override
  String get ai_readItAgain => 'Leggilo di nuovo';

  @override
  String get ai_possibleReadings => 'Possibili letture';

  @override
  String get ai_youCouldSay => 'Potresti dire';

  @override
  String get ai_safetyResources => 'Risorse di sicurezza';

  @override
  String get ai_trainedPerspective => 'Un punto di vista esterno qualificato';

  @override
  String get ai_shippedSafetyLine => 'Se qualcosa non ti sembra sicuro, questi contatti e queste risorse di pianificazione potrebbero esserti utili.';

  @override
  String get ai_boundaryLine => 'Un no è già completo così. Se vuoi capire di più, chiedi quando c\'è calma per tutti e due.';

  @override
  String get ai_seeSupportOptions => 'Vedi le opzioni di supporto';

  @override
  String get ai_partnerStruggling => 'Quando il tuo partner è in difficoltà';

  @override
  String get ai_supporterDraft => '[DRAFT] Se quella persona rischia di essere in pericolo in questo momento, chiama il tuo numero di emergenza locale oppure resta con lei e chiedi aiuto.';

  @override
  String get ai_writerDraft => '[DRAFT] Sembra che tu stia attraversando qualcosa di difficile. Non devi affrontarlo in solitudine.';

  @override
  String get ai_askAttune => 'Chiedi ad Attune';

  @override
  String get ai_askLoadError => 'Non è stato possibile caricare Chiedi ad Attune in questo momento.';

  @override
  String get ai_bothMustAgree => 'Entrambi i partner devono essere d\'accordo prima che uno dei due possa usare Chiedi ad Attune.';

  @override
  String get ai_reviewContinue => 'Rivedi e continua';

  @override
  String get ai_waitingPartnerConsent => 'In attesa del consenso del tuo partner';

  @override
  String get ai_getIdeasSubtitle => 'Crea suggerimenti che puoi vedere in anteprima e scegliere se condividere.';

  @override
  String get ai_possibleWaysSubtitle => 'Privato, solo per te. Attune non può sapere cosa intendesse il tuo partner.';

  @override
  String get ai_ideasSubtitle => 'Fai brainstorming su temi per le serate di coppia, attività, regali.';

  @override
  String get ai_nearbySubtitle => 'Trova luoghi reali intorno a una posizione che scegli.';

  @override
  String get ai_consentTitle => 'Assistenza IA';

  @override
  String get ai_consentLoadError => 'Non è stato possibile caricare le impostazioni dell\'assistenza IA in questo momento.';

  @override
  String get ai_consentRecordError => 'Non è stato possibile registrare il tuo consenso. Riprova.';

  @override
  String get ai_consentWithdrawError => 'Non è stato possibile revocare il consenso. Riprova.';

  @override
  String get ai_withdrawTitle => 'Revocare il consenso all\'assistenza IA?';

  @override
  String get ai_withdrawMessage => 'Né tu né il tuo partner potrete usare Chiedi ad Attune finché il consenso non verrà concesso di nuovo.';

  @override
  String get ai_withdraw => 'Revoca';

  @override
  String get ai_cancel => 'Annulla';

  @override
  String get ai_consentDisclosure => 'Chiedi ad Attune invia il testo del messaggio che scegli, e la tua risposta se ne invii una, a un fornitore di IA terzo, così che possa generare idee o una lettura privata di un messaggio. Questo testo non viene mai usato per addestrare i modelli del fornitore e non viene conservato dal fornitore oltre a quanto necessario per restituire il risultato. Entrambi i partner di questa relazione devono essere d\'accordo prima che uno dei due possa usare Chiedi ad Attune su qualsiasi messaggio.';

  @override
  String ai_policyVersion(String version) {
    return 'Versione dell\'informativa $version';
  }

  @override
  String get ai_decline => 'Rifiuta';

  @override
  String get ai_iUnderstand => 'Ho capito';

  @override
  String get ai_youGrantedConsent => 'Hai dato il tuo consenso.';

  @override
  String get ai_withdrawConsent => 'Revoca il consenso';

  @override
  String get ai_attuneSuggestion => 'Suggerimento di Attune';

  @override
  String get ai_placesByMapbox => 'Luoghi forniti da Mapbox';

  @override
  String get ai_addedToPlanning => 'Aggiunto a Pianificazione';

  @override
  String get ai_addEventToPlanning => 'Aggiungi l\'evento a Pianificazione';

  @override
  String get ai_addTaskToPlanning => 'Aggiungi l\'attività a Pianificazione';

  @override
  String get ai_errApprovalRequired => 'Approva il contesto prima di chiedere qualcosa.';

  @override
  String get ai_errBusy => 'Ci sto già lavorando: un attimo.';

  @override
  String get ai_errRequestConflict => 'Quella richiesta era già stata inviata con dettagli diversi.';

  @override
  String get ai_errLimitReached => 'Hai raggiunto il limite per ora: riprova più tardi.';

  @override
  String ai_errTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Riprova tra $seconds secondi.',
      one: 'Riprova tra 1 secondo.',
    );
    return '$_temp0';
  }

  @override
  String get ai_errTryAgainLater => 'Riprova più tardi.';

  @override
  String get ai_errConsentWaiting => 'In attesa del consenso del tuo partner.';

  @override
  String get ai_errSessionGone => 'Questa sessione non è più disponibile.';

  @override
  String get ai_errContextTooLarge => 'Il contesto è troppo ampio: disattiva i messaggi recenti e riprova.';

  @override
  String get ai_errOverloaded => 'Attune è occupata: riprova tra poco.';

  @override
  String get ai_errLocationNeeded => 'Serve la posizione per i luoghi nelle vicinanze.';

  @override
  String get ai_errLocationStale => 'Quella rilevazione della posizione è obsoleta: riprova.';

  @override
  String get ai_errRequestFailed => 'Non è andata a buon fine: riprova.';

  @override
  String get ai_errProviderUnreachable => 'Attune non è riuscita a contattare il suo fornitore: riprova.';

  @override
  String get ai_errResultGone => 'Quel risultato non è più disponibile.';

  @override
  String get ai_errInvalid => 'Qualcosa in questa richiesta non era valido.';

  @override
  String get ai_errGeneric => 'Qualcosa è andato storto: riprova.';

  @override
  String get ai_errLocationRequired => 'La posizione è necessaria per i suggerimenti nelle vicinanze.';

  @override
  String get ai_errNothingNearby => 'Non ho trovato niente nelle vicinanze: riprova.';

  @override
  String get ai_errMessageGone => 'Questo messaggio non è più disponibile.';

  @override
  String get ai_errCannotHelp => 'Attune non può aiutarti con questa richiesta.';

  @override
  String get ai_errSignIn => 'Accedi e riprova.';

  @override
  String get ai_errResultGoneTryAgain => 'Questo risultato non è più disponibile: riprova.';

  @override
  String ai_instructionTooLong(int max) {
    return 'Resta sotto i $max caratteri';
  }
}
