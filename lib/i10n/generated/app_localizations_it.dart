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
  String get manual_aboutAttuneTitle => 'About Attune';

  @override
  String get manual_aboutAttuneSubtitle => 'Why we built this, and what we\'ll never do';

  @override
  String get manual_aboutTheBetTitle => 'The idea behind Attune';

  @override
  String get manual_aboutTheBetSubtitle => 'Your own conversation, turned into honest insight';

  @override
  String get manual_aboutPatternBlindnessTitle => 'Most people repeat the same patterns, not because they\'re broken';

  @override
  String get manual_aboutPatternBlindnessContent => 'Nobody gets objective insight into their own relationship. Memory holds onto the worst moments, not the times things were repaired well. Advice is generic — it\'s never actually about you. And real support is often expensive, hard to find, or something people feel they can\'t admit to needing.';

  @override
  String get manual_aboutTheBetItselfTitle => 'Our bet';

  @override
  String get manual_aboutTheBetItselfContent => 'The raw material for real self-knowledge already exists — it\'s the conversation you and your partner already have. Attune reads it quietly, never interrupting or judging, and over time surfaces what no friend or quiz ever could: your own patterns, in your own words.';

  @override
  String get manual_aboutBeyondCouplesTitle => 'It doesn\'t end when a relationship does';

  @override
  String get manual_aboutBeyondCouplesSubtitle => 'For singles, healing, and starting again';

  @override
  String get manual_aboutLifecycleTitle => 'A companion through the whole arc';

  @override
  String get manual_aboutLifecycleContent => 'Relationships end — so Attune doesn\'t stop there. A private healing journey helps you make sense of an ending, on your own timeline. And when you\'re genuinely ready (never rushed, never based on loneliness), Dating Mode can introduce you to a few people, based on what you both say you want — not a photo, not a swipe.';

  @override
  String get manual_aboutHelpScarceContent => 'Attune is not therapy, and never claims to be. But where real support is genuinely hard to reach, honest, carefully reviewed insight can still make a real difference.';

  @override
  String get manual_aboutNeverDoTitle => 'What Attune will never do';

  @override
  String get manual_aboutNeverDoSubtitle => 'These aren\'t promises we can quietly walk back';

  @override
  String get manual_aboutNeverListBullet1 => 'No streaks, badges, or leaderboards — ever, under any name.';

  @override
  String get manual_aboutNeverListBullet2 => 'No engagement-driven notifications designed to pull you back in.';

  @override
  String get manual_aboutNeverListBullet3 => 'No scorecard that ranks you against your partner.';

  @override
  String get manual_aboutNeverListBullet4 => 'No swipe mechanics, \"they liked you\" queues, or dating urgency tactics.';

  @override
  String get manual_aboutNeverListBullet5 => 'No selling your data, and never training AI models on your private conversations.';

  @override
  String get manual_aboutNeverListBullet6 => 'No telling you what to decide about your own relationship — ever.';

  @override
  String get manual_aboutArchitectureNotMarketingContent => 'These rules aren\'t just policy — many of them are built directly into how the app is engineered, so they can\'t quietly change later just because it might be more profitable to do so.';

  @override
  String get manual_aboutSoulTitle => 'The one thing to remember';

  @override
  String get manual_aboutSoulLineContent => 'Attune is designed to be worth returning to — not designed to make leaving feel painful.';

  @override
  String get manual_faqAboutTherapyQuestion => 'Is Attune a replacement for therapy?';

  @override
  String get manual_faqAboutTherapyAnswer => 'No. Attune is not therapy, treatment, or a clinical service, and it never claims to be. It\'s a tool for self-knowledge and reflection — where real professional support is what you need, we\'ll always point you toward it rather than pretend to replace it.';

  @override
  String get manual_faqAboutDataSoldQuestion => 'Is my data ever sold or used to train AI models?';

  @override
  String get manual_faqAboutDataSoldAnswer => 'No, never. This is a permanent rule, not a policy that could change — your private conversations are never sold and never used to train AI models.';

  @override
  String get manual_faqAboutGamificationQuestion => 'Why doesn\'t Attune have streaks or badges like other apps?';

  @override
  String get manual_faqAboutGamificationAnswer => 'It\'s a deliberate choice, not an oversight. Attune is built to be worth returning to on its own merits — never to make you feel guilty or anxious about missing a day.';

  @override
  String get manual_faqAboutTellDecideQuestion => 'Will Attune ever tell me what to do about my relationship?';

  @override
  String get manual_faqAboutTellDecideAnswer => 'No. Attune can share honest, sourced observations, but it never tells you whether to stay, leave, or what to decide about your own relationship. That\'s always yours to decide.';

  @override
  String get manual_faqAboutDeleteAccountQuestion => 'What happens to my data if I delete my account?';

  @override
  String get manual_faqAboutDeleteAccountAnswer => 'Your account, messages, photos, quiz answers, journal, Healing and insights are deleted, and your photos are removed from storage. If you are in a shared space, it ends without notifying your partner; your messages, photos and game answers are removed from it. Shared history such as Pulse stays with the space until it is deleted, 12 months after it closes. Safety records are kept in anonymised form only, as the law requires.';

  @override
  String get manual_faqAboutDownloadDataQuestion => 'Can I download my data?';

  @override
  String get manual_faqAboutDownloadDataAnswer => 'Yes, at any time: Settings → Download my data. You get a file with your messages and the photos you shared, plans, calendar, your stories, check-ins, journal and quiz answers. After a shared space ends you can still download it for up to 30 days. It includes the insights and readouts Attune showed you, but never anything about safety, never your partner\'s private items, and never the behind-the-scenes analysis of your chats. A large download comes in a few parts. It is kept for 7 days.';

  @override
  String get manual_aboutUsTitle => 'About us';

  @override
  String get manual_aboutUsSubtitle => 'A few shared answers about your relationship';

  @override
  String get manual_aboutUsWhatTitle => 'What About us is';

  @override
  String get manual_aboutUsWhatSubtitle => 'Short questions, every one skippable';

  @override
  String get manual_aboutUsQuestionsTitle => 'The questions';

  @override
  String get manual_aboutUsQuestionsBullet1 => 'Your relationship: dating, engaged, married, or in your own words.';

  @override
  String get manual_aboutUsQuestionsBullet2 => 'When you got together, as a month and year, a full date, or just the year.';

  @override
  String get manual_aboutUsQuestionsBullet3 => 'If you are married, the year of your ceremony (up to two).';

  @override
  String get manual_aboutUsQuestionsBullet4 => 'How you live, and whether there are children in your life together.';

  @override
  String get manual_aboutUsQuestionsBullet5 => 'Whether to remember your anniversary.';

  @override
  String get manual_aboutUsNeverScoredContent => 'Either of you can change these. It\'s never used to score or type you.';

  @override
  String get manual_aboutUsWhereTitle => 'Where to find it';

  @override
  String get manual_aboutUsWhereSubtitle => 'Before and after your partner joins';

  @override
  String get manual_aboutUsBeforeTitle => 'While your invite is waiting';

  @override
  String get manual_aboutUsBeforeContent => 'Your answers are a draft only you can see. When your partner joins, your answers become your shared About us.';

  @override
  String get manual_aboutUsAfterTitle => 'After your partner joins';

  @override
  String get manual_aboutUsAfterContent => 'In Settings, open Your relationship, then About us. Under each answer you can see who changed it last, and when.';

  @override
  String get manual_aboutUsAnniversaryTitle => 'Your anniversary';

  @override
  String get manual_aboutUsAnniversaryContent => 'If you choose a date to remember, Together keeps one yearly reminder for it. Change or turn it off in About us.';

  @override
  String get manual_faqAboutUsToldQuestion => 'Does my partner get a notification when I change About us?';

  @override
  String get manual_faqAboutUsToldAnswer => 'No. There is no notification and no feed. Your partner sees the change, with your name, next time your partner opens About us.';

  @override
  String get manual_appreciationTitle => '\"I noticed…\" and your jar';

  @override
  String get manual_appreciationSubtitle => 'Small, specific thanks — and a private place to keep the ones you receive';

  @override
  String get manual_appreciationNoteTitle => 'Sending a note';

  @override
  String get manual_appreciationNoteSubtitle => 'Specific beats sweeping';

  @override
  String get manual_appreciationWhereTitle => 'Where to find it';

  @override
  String get manual_appreciationWhereContent => 'In Chat, tap the heart at the top to open Quick actions and choose \"I noticed…\". You can also tap + in Planning → Calendar and choose \"I noticed…\".';

  @override
  String get manual_appreciationFormTitle => 'You write the middle';

  @override
  String get manual_appreciationFormContent => 'The note reads \"I noticed you … . Thank you.\" — you fill in what you noticed, like \"remembered Mum\'s appointment\". It arrives in your chat as an ordinary message with a small leaf.';

  @override
  String get manual_appreciationThankfulTitle => 'Another way to say it';

  @override
  String get manual_appreciationThankfulContent => 'If you prefer, turn on \"Thankful for you\" phrasing in Settings. Then you can also choose \"Thankful for you because … .\" This setting stays on your phone.';

  @override
  String get manual_appreciationTipContent => 'Name one small, real thing. \"You made the morning easy\" lands far better than \"You\'re the best\".';

  @override
  String get manual_appreciationJarTitle => 'Your appreciation jar';

  @override
  String get manual_appreciationJarSubtitle => 'Notes you chose to keep';

  @override
  String get manual_appreciationJarSaveTitle => 'Keep the ones that matter';

  @override
  String get manual_appreciationJarSaveContent => 'Long-press a note you received and choose \"Save to my jar\". Open \"Your appreciation jar\" on the Conversations home to read them again. You can remove any note from your jar.';

  @override
  String get manual_appreciationJarPrivateContent => 'Your jar is yours alone. Your partner never sees what you kept, and nothing counts how many notes either of you sent or saved.';

  @override
  String get manual_appreciationNeverTitle => 'What never happens';

  @override
  String get manual_appreciationNeverSubtitle => 'No quotas, no reminders';

  @override
  String get manual_appreciationNeverListBullet1 => 'No streaks, counts or \"you haven\'t thanked them\" reminders.';

  @override
  String get manual_appreciationNeverListBullet2 => 'Notes are never read by Attune\'s AI and never affect Pulse.';

  @override
  String get manual_appreciationNeverListBullet3 => 'A note can\'t be edited after sending, so it always says what you meant. You can delete it like any message.';

  @override
  String get manual_faqAppreciationSavedQuestion => 'Is my partner told when I save their note?';

  @override
  String get manual_faqAppreciationSavedAnswer => 'No. Saving to your jar is private. Nothing on their side changes.';

  @override
  String get manual_faqAppreciationEndedQuestion => 'What happens to my jar if our relationship ends?';

  @override
  String get manual_faqAppreciationEndedAnswer => 'You can read your jar while your chat is still readable. Download my data includes the notes you kept.';

  @override
  String get manual_attachmentStyleQuizTitle => 'Attachment Style Quiz';

  @override
  String get manual_attachmentStyleQuizSubtitle => 'A snapshot of how you tend to show up in relationships';

  @override
  String get manual_attachWhatItIsTitle => 'What it is';

  @override
  String get manual_attachWhatItIsSubtitle => 'A spectrum, not a fixed label';

  @override
  String get manual_attachIntroTitle => 'Rooted in real research';

  @override
  String get manual_attachIntroContent => '25 questions, about 5 minutes, exploring two dimensions psychologists use to understand how people connect: how much you worry about a partner\'s availability, and how comfortable you are with closeness and depending on others.';

  @override
  String get manual_attachNotFixedContent => 'Your result is a snapshot of how you tend to show up right now — never presented as a permanent identity. Attachment tendencies genuinely shift with time, growth, and experience, and you can retake this quiz any time to see how things have changed.';

  @override
  String get manual_attachResultTitle => 'Your result';

  @override
  String get manual_attachResultSubtitle => 'Warm language, real spectrum data';

  @override
  String get manual_attachResultShowsTitle => 'What you\'ll see';

  @override
  String get manual_attachResultShowsContent => 'Your result includes a named type (like \"Secure\" or \"Anxious-secure\") with a warm, plain-language description, plus the actual spectrum breakdown behind it — not just a label with nothing underneath.';

  @override
  String get manual_attachNoBadWordsContent => 'Your result never uses words like \"disorder,\" \"broken,\" or \"toxic\" — even the more challenging patterns are described with genuine warmth and framed as something you can work with, not something wrong with you.';

  @override
  String get manual_attachPrivacyTitle => 'Privacy and sharing';

  @override
  String get manual_attachPrivacySubtitle => 'Yours until you choose otherwise';

  @override
  String get manual_attachPrivateDefaultTitle => 'Private by default';

  @override
  String get manual_attachPrivateDefaultContent => 'Your result is private and stays that way unless you explicitly choose to share it with your partner. Nothing is shared automatically, ever.';

  @override
  String get manual_faqAttachPermanentQuestion => 'Is my attachment style permanent?';

  @override
  String get manual_faqAttachPermanentAnswer => 'No — it\'s presented as how you tend to show up right now, not a fixed identity. Attachment tendencies can and do shift with growth, therapy, and life experience.';

  @override
  String get manual_faqAttachPartnerSeesQuestion => 'Can my partner see my result without my permission?';

  @override
  String get manual_faqAttachPartnerSeesAnswer => 'No — your result is private by default. It\'s only ever visible to your partner if you explicitly choose to share it.';

  @override
  String get manual_faqAttachRetakeQuestion => 'Can I retake the quiz?';

  @override
  String get manual_faqAttachRetakeAnswer => 'Yes, any time. Your new result replaces the old one, and past results are kept so you can track how you\'ve changed over time.';

  @override
  String get manual_faqAttachDiagnosisQuestion => 'Is this a clinical diagnosis?';

  @override
  String get manual_faqAttachDiagnosisAnswer => 'No. This is a self-reflection tool based on established attachment research, not a clinical assessment or diagnosis of any kind.';

  @override
  String get manual_chatTitle => 'Chat';

  @override
  String get manual_chatSubtitle => 'Your private space to talk with your partner';

  @override
  String get manual_chatWhatItIsTitle => 'What Chat is';

  @override
  String get manual_chatWhatItIsSubtitle => 'A private conversation, just the two of you';

  @override
  String get manual_chatPurposeTitle => 'Built for the two of you';

  @override
  String get manual_chatPurposeContent => 'Chat is where you and your partner talk, day to day. It works like messaging apps you already know — send a message, see when it\'s delivered, see when it\'s read.';

  @override
  String get manual_chatNotPublicTitle => 'It\'s not a public or group space';

  @override
  String get manual_chatNotPublicContent => 'Chat is only ever between you and your one active partner. There\'s no group chat, no strangers, no public feed here — that lives in other parts of the app, like Opinions.';

  @override
  String get manual_chatEncryptionNoteContent => 'Chat is not end-to-end encrypted the way some messaging apps are. Attune\'s servers can access message content because that access is what lets features like the monthly readout, Pulse, and pattern insights work — always with your explicit awareness, never hidden. You can read exactly what Attune does and doesn\'t do with your messages in Settings → Privacy.';

  @override
  String get manual_chatSendingTitle => 'Sending messages';

  @override
  String get manual_chatSendingSubtitle => 'What the ticks and statuses mean';

  @override
  String get manual_chatStatusesTitle => 'Message statuses';

  @override
  String get manual_chatStatusesContent => 'Every message you send moves through a few stages:';

  @override
  String get manual_chatStatusesBullet1 => '**Sending:** Your message is on its way — this can happen instantly, or take a moment if you\'re on a weak connection.';

  @override
  String get manual_chatStatusesBullet2 => '**Sent:** It\'s reached Attune\'s servers.';

  @override
  String get manual_chatStatusesBullet3 => '**Delivered:** It\'s reached your partner\'s device.';

  @override
  String get manual_chatStatusesBullet4 => '**Read:** Your partner has opened the conversation and seen it.';

  @override
  String get manual_chatOfflineTitle => 'What happens if you lose connection';

  @override
  String get manual_chatOfflineContent => 'If you send a message with no internet connection, it waits in a queue on your device and sends automatically the moment you\'re back online — you don\'t need to do anything or resend it yourself.';

  @override
  String get manual_chatFailedContent => 'If a message truly can\'t be sent — for example, your account lost access to the conversation — you\'ll see a clear \"failed\" mark with the option to retry or remove it. A message only ever shows as failed when it genuinely needs your attention, never for an ordinary retry happening quietly in the background.';

  @override
  String get manual_chatPhotosTitle => 'Sharing photos';

  @override
  String get manual_chatPhotosSubtitle => 'Coming to Chat';

  @override
  String get manual_chatPhotosIntroTitle => 'Private photo sharing';

  @override
  String get manual_chatPhotosIntroContent => 'Chat will support sending a photo alongside your message. Photos are stored privately — only you and your partner can view them, using a temporary secure link generated each time, never a public URL. Location and other identifying details are automatically stripped from any photo before it\'s stored.';

  @override
  String get manual_chatTranslatorTitle => '\"Help me say this\"';

  @override
  String get manual_chatTranslatorSubtitle => 'Get help wording a hard message';

  @override
  String get manual_chatTranslatorWhatTitle => 'What it does';

  @override
  String get manual_chatTranslatorWhatContent => 'While writing a message, you can tap \"Help me say this\" to get a suggested rewrite that says what you mean without escalating a hard conversation. This is entirely optional and only appears when you have text already typed.';

  @override
  String get manual_chatTranslatorControlTitle => 'You\'re always in control';

  @override
  String get manual_chatTranslatorControlContent => 'Nothing is sent automatically. You choose to:';

  @override
  String get manual_chatTranslatorControlBullet1 => 'Send your original message as written';

  @override
  String get manual_chatTranslatorControlBullet2 => 'Send the suggested rewrite instead';

  @override
  String get manual_chatTranslatorControlBullet3 => 'Edit the rewrite before sending';

  @override
  String get manual_chatTranslatorInvisibleContent => 'Your partner only ever sees the final message you chose to send — there\'s no label or indicator showing a rewrite was used. What you draft before sending is private to you, even from your partner.';

  @override
  String get manual_chatImportTitle => 'Bringing in past conversations';

  @override
  String get manual_chatImportSubtitle => 'An optional, both-partners-required feature';

  @override
  String get manual_chatImportWhatTitle => 'What it is';

  @override
  String get manual_chatImportWhatContent => 'If your relationship existed before Attune, you can choose to import a previous conversation history (starting with WhatsApp exports) so the app has more to work with sooner — rather than starting from nothing.';

  @override
  String get manual_chatImportConsentTitle => 'Both of you must agree — no exceptions';

  @override
  String get manual_chatImportConsentContent => 'This is never a one-person decision. If you request an import, your partner sees a plain-language explanation of exactly what will happen and must independently approve it before anything is imported. Your partner is never shown the message content while deciding — only what the import would involve. If they decline, you\'re only told they chose not to proceed; their reasoning, if any, is never shared with you.';

  @override
  String get manual_chatImportAnalyzedTitle => 'Imported messages are treated like real messages';

  @override
  String get manual_chatImportAnalyzedContent => 'Once both of you agree, imported messages become part of your Attune chat history, dated as they actually happened, and are read by the same systems that read new messages — including safety checks. This is disclosed clearly before either of you agrees, so there are no surprises later.';

  @override
  String get manual_chatImportDeleteContent => 'Either partner can delete imported history at any time, independently — you don\'t need your partner\'s permission to remove it, only to add it in the first place.';

  @override
  String get manual_chatRelationshipStatesTitle => 'When a relationship changes';

  @override
  String get manual_chatRelationshipStatesSubtitle => 'What happens to your chat history';

  @override
  String get manual_chatStatesListTitle => 'Chat follows your relationship status';

  @override
  String get manual_chatStatesListBullet1 => '**Active:** Full chat — send and read freely.';

  @override
  String get manual_chatStatesListBullet2 => '**Paused or ended:** You can still read your history, but you can no longer send new messages. After an ending, this lasts 30 days.';

  @override
  String get manual_chatStatesListBullet3 => '**Archived:** The chat becomes inaccessible, and anything cached on your device is cleared. This normally happens automatically if either of you later starts a new active relationship on Attune.';

  @override
  String get manual_chatReflectionsSeparateContent => 'Personal Reflections (your private journal) is completely separate from Chat — nothing you write there is ever inserted into a conversation or shown to your partner.';

  @override
  String get manual_faqChatEncryptedQuestion => 'Is my chat end-to-end encrypted?';

  @override
  String get manual_faqChatEncryptedAnswer => 'No — not the way some messaging apps are. Your messages are encrypted in transit and at rest, but Attune\'s servers can process message content, because that\'s what powers features like Pulse, pattern insights, and the monthly readout. This is disclosed openly, never hidden, and you can read the full detail in Settings → Privacy.';

  @override
  String get manual_faqChatWhoSeesQuestion => 'Can anyone besides my partner read my messages?';

  @override
  String get manual_faqChatWhoSeesAnswer => 'No other user can. Only you and your current active partner can read your conversation. Attune\'s automated systems may process messages for the features described in Settings → Privacy, but message content is never shown to another person, never used to train AI models, and never appears in logs or analytics.';

  @override
  String get manual_faqChatGroupQuestion => 'Can I chat with more than one person?';

  @override
  String get manual_faqChatGroupAnswer => 'Chat is one-to-one, just you and your current partner. There\'s no group chat inside Attune\'s Chat feature.';

  @override
  String get manual_faqChatLostInternetQuestion => 'What happens if I send a message with no internet?';

  @override
  String get manual_faqChatLostInternetAnswer => 'It\'s saved on your device and sent automatically as soon as you\'re back online. You don\'t need to resend it yourself.';

  @override
  String get manual_faqChatTranslatorVisibleQuestion => 'Will my partner know I used \"Help me say this\"?';

  @override
  String get manual_faqChatTranslatorVisibleAnswer => 'No. Your partner only ever sees the final message you choose to send — there\'s no indicator or label showing you used the rewrite tool.';

  @override
  String get manual_faqChatImportForceQuestion => 'Can my partner import our old messages without my say-so?';

  @override
  String get manual_faqChatImportForceAnswer => 'No. Importing a previous conversation always requires both of you to independently agree, in full, after seeing the same plain-language explanation. Neither of you can approve it on the other\'s behalf, and there\'s no way to import with only one person\'s consent.';

  @override
  String get manual_faqChatEndedRelationshipQuestion => 'Can I still read old messages after my relationship ends?';

  @override
  String get manual_faqChatEndedRelationshipAnswer => 'Yes, for a while. After either of you ends your shared space, the chat stays readable for both of you for 30 days, and neither of you can send. Then it closes, and it is deleted 12 months after it closes.';

  @override
  String get manual_faqChatEndingNoticeQuestion => 'Does my partner get told when I end our shared space?';

  @override
  String get manual_faqChatEndingNoticeAnswer => 'Your partner isn\'t sent a notification, a text or an email. They see that it has ended the next time they open Attune.';

  @override
  String get manual_faqChatSealQuestion => 'Can I close the chat for myself before the 30 days are up?';

  @override
  String get manual_faqChatSealAnswer => 'Yes. Tap Seal my side now. The chat closes for you straight away and can\'t be opened again; your partner keeps their 30 days and isn\'t told.';

  @override
  String get manual_faqChatPauseQuestion => 'Can we take a break without ending?';

  @override
  String get manual_faqChatPauseAnswer => 'Yes. In Settings, tap Pause our shared space. The chat becomes read-only for both of you and nothing new is shared. Either of you can resume or end it within 30 days; after 30 days with no decision, it ends.';

  @override
  String get manual_faqChatReflectionsQuestion => 'Is what I write in Personal Reflections shared in Chat?';

  @override
  String get manual_faqChatReflectionsAnswer => 'Never. Personal Reflections is a completely separate, private space. Nothing you write there is ever inserted into a conversation or made visible to your partner.';

  @override
  String get manual_faqChatQuietHoursQuestion => 'Why do some notifications arrive at 8 in the morning?';

  @override
  String get manual_faqChatQuietHoursAnswer => 'Attune holds notifications between 10 pm and 8 am in your time zone and sends them at 8 am instead — nothing is lost. Messages that arrive overnight become one notification per conversation, and none at all if you read them first. Safety resources, alarms set for shortly before a plan, and moves in a game you\'re playing right now are never held.';

  @override
  String get manual_faqChatPatternQuestion => 'Can I change the chat background or use my own photo?';

  @override
  String get manual_faqChatPatternAnswer => 'Yes. Tap the chat\'s name to open Chat details, then Settings → Chat background. Choose the Attune pattern, Plain (just the background colour) or Your photo. Your photo is used as soon as you pick it, with a dim layer so messages stay easy to read; change how dim in its preview, turn on Show pattern to draw the Attune pattern over your photo and set how strong it is (it turns dark on a bright photo so it still shows), or choose another photo there. Your choice and your photo stay on your phone only: nothing is uploaded, and your partner keeps their own background. The photo is removed from your phone if your shared space ends or you sign out. If your phone has Increase Contrast on, the pattern starts off.';

  @override
  String get manual_faqChatSeasonsQuestion => 'Does the chat pattern change for special days?';

  @override
  String get manual_faqChatSeasonsAnswer => 'On your anniversary, on birthdays you saved in Together and on milestone days (day 90, 6 months, day 500, then every 1,000 days) your chat shows a pattern for the day. Seasons show too: New Year, Valentine\'s Day, Christmas, Easter, Ramadan, Eid al-Fitr and Eid al-Adha all start on, and you can turn off any you don\'t keep in the chat\'s settings, under Seasonal patterns. Tap Preview under any of them to see its pattern on your own chat background first. Ramadan and Eid follow the Umm al-Qura calendar, so they may be a day off from your local moon sighting. Those choices are yours alone and stay on your phone. Whatever your background (the Attune pattern, Plain or your own photo), a special day still brings its garland, its greeting and its moment, which plays the first time you open the chat each day of the occasion. Only the day\'s pattern needs a pattern: with your photo it shows over it when Show pattern is on for your photo, and with Plain it doesn\'t show. Nothing celebratory shows while your shared space is paused or ended, or while you\'re in a quiet time.';

  @override
  String get manual_chessTitle => 'Chess';

  @override
  String get manual_chessSubtitle => 'A real game of chess, at your own pace';

  @override
  String get manual_chessPlayingTitle => 'Playing';

  @override
  String get manual_chessPlayingSubtitle => 'One move at a time, whenever you have a minute';

  @override
  String get manual_chessTurnsTitle => 'Taking turns';

  @override
  String get manual_chessTurnsContent => 'You and your partner take turns to move one piece, and White moves first. Tap Play on Chess\'s page to invite your partner, and a card for the game appears in your chat. Until your partner joins you can cancel the invitation, and when your partner invites you, you can join the game or tap Not now.';

  @override
  String get manual_chessWhiteTitle => 'Who plays White';

  @override
  String get manual_chessWhiteContent => 'Whoever accepts the invitation plays White and makes the first move, as in the other games. So if you take turns inviting, you take turns playing White. The invitation says who plays White, and the board is always drawn from your own side.';

  @override
  String get manual_chessNoClockTitle => 'There is no clock';

  @override
  String get manual_chessNoClockContent => 'Move whenever you have a minute. A move you make shows on your partner\'s board when they have the game open, and their newest move plays once on your board when you open the game after they moved. A tap on the board ends that replay.';

  @override
  String get manual_chessNotificationsContent => 'When it becomes your move, a notification says \"Your move\" about a minute later, unless you have played in the meantime. It never names the game, your partner or the move. Your partner\'s draw offer sends the same notification, and the end of a game sends \"Game finished\".';

  @override
  String get manual_chessLearningTitle => 'Learning as you play';

  @override
  String get manual_chessLearningSubtitle => 'The board shows you, and tells you why';

  @override
  String get manual_chessTouchTitle => 'Touch a piece';

  @override
  String get manual_chessTouchContent => 'Touch one of your pieces to see every square it can go to. A dot is a free square, and a ring is a piece you can take. Touch a marked square to move there. If a piece has nowhere to go, the board says so, and if you touch your partner\'s piece, it says whose it is.';

  @override
  String get manual_chessWhyTitle => 'Why a move is not allowed';

  @override
  String get manual_chessWhyContent => 'If you touch a square your piece cannot go to, the line under whose move it is says why, for example that another piece is in the way, or that the move would leave your king in check.';

  @override
  String get manual_chessSwitchTitle => 'Show where pieces can go';

  @override
  String get manual_chessSwitchContent => 'This switch is in the game\'s settings, under the gear, and it is on to begin with. Switch it off and the board no longer marks the squares, but it still tells you why a move is not allowed. The switch is kept on your phone only.';

  @override
  String get manual_chessPiecesTitle => 'How the pieces move';

  @override
  String get manual_chessPiecesContent => 'The round button with the cap beside your name opens How the pieces move whenever you want a reminder. It shows each of the six pieces with a sentence and a small board, then check, checkmate, castling, taking in passing, promotion and draws.';

  @override
  String get manual_chessTutorialTitle => 'The first game\'s tour';

  @override
  String get manual_chessTutorialContent => 'Your first game shows a short tour of the board once, and it says which colour you play. You can see it again with How to play in the game\'s settings.';

  @override
  String get manual_chessSpecialTitle => 'Special moves';

  @override
  String get manual_chessSpecialSubtitle => 'Castling, taking in passing and promotion';

  @override
  String get manual_chessCastlingTitle => 'Castling';

  @override
  String get manual_chessCastlingContent => 'Once in a game your king can move two squares towards a rook, and the rook jumps over it. Neither may have moved, the squares between them must be empty, and the king may not be in check or cross an attacked square. To castle, touch your king and then the square two along.';

  @override
  String get manual_chessEnPassantTitle => 'Taking in passing';

  @override
  String get manual_chessEnPassantContent => 'When your partner\'s pawn moves two squares and lands beside your pawn, you may take it on your very next move as if it had moved one. When you touch your pawn, the board rings the empty square it moves to, and the pawn beside it is taken.';

  @override
  String get manual_chessPromotionTitle => 'Promotion';

  @override
  String get manual_chessPromotionContent => 'A pawn that reaches the last row becomes a queen, a rook, a bishop or a knight, and you choose which. Nothing is sent until you choose, and if you close the choice, your pawn stays where it was.';

  @override
  String get manual_chessEndingTitle => 'How a game ends';

  @override
  String get manual_chessEndingSubtitle => 'Checkmate, resigning, a draw, or a game left too long';

  @override
  String get manual_chessCheckmateTitle => 'Checkmate';

  @override
  String get manual_chessCheckmateContent => 'When a king is attacked and no move can save it, that is checkmate and the game is over. The result says who won and how, and shows the final position.';

  @override
  String get manual_chessResignTitle => 'Resigning';

  @override
  String get manual_chessResignContent => 'Once you have each made your first move, Resign in the game\'s settings asks first, then ends the game and your partner wins. It is the only way to leave a game in play, besides a draw you both agree.';

  @override
  String get manual_chessDrawsTitle => 'The five draws';

  @override
  String get manual_chessDrawsContent => 'A game is drawn when the player to move has no move they are allowed to make and is not in check, which is stalemate. It is also drawn as soon as the same position comes up three times, when 75 moves each go by with no capture and no pawn move, when neither of you has enough pieces left to give checkmate, or when you both agree. These draws happen on their own, with nothing to claim, and a checkmate on the same move still wins.';

  @override
  String get manual_chessLeftTitle => 'A game left for 14 days';

  @override
  String get manual_chessLeftContent => 'If nobody moves for 14 days, the game ends with no winner. It then says that nobody moved for 14 days and how many moves were played, and you can start a new one from Chess\'s page whenever you like.';

  @override
  String get manual_chessBeforeBegunTitle => 'Ending a game before it has begun';

  @override
  String get manual_chessBeforeBegunContent => 'An invitation that nobody answers ends after 48 hours. After your partner joins, and until you have each made your first move, End game in the game\'s settings asks first, then ends the game with no result, so it does not count.';

  @override
  String get manual_chessPauseContent => 'If your shared space is paused or ended, a game of chess in play ends with no winner.';

  @override
  String get manual_chessDrawOfferTitle => 'Offering a draw';

  @override
  String get manual_chessDrawOfferSubtitle => 'Both of you agree, and nobody wins';

  @override
  String get manual_chessOfferTitle => 'Making an offer';

  @override
  String get manual_chessOfferContent => 'Tap Offer a draw at any time while the game is in play. Attune asks first, because if your partner accepts, the game ends with no winner. Only one offer can be open at a time, and after an offer you can offer again once you have each made another move. If your partner keeps playing instead of accepting, the board tells you, so you know the game goes on.';

  @override
  String get manual_chessAnswerTitle => 'Answering an offer';

  @override
  String get manual_chessAnswerContent => 'When your partner offers a draw, a line under the board says so, below whose move it is, and you can tap Accept the draw or Keep playing. If you move instead of answering, the offer is declined. If the one who offered moves, the offer stays open.';

  @override
  String get manual_chessOfferCrossedContent => 'If your partner moves while you are deciding to offer a draw, your offer is not sent, so it is never attached to a position you have not seen. Look at the board and offer again if you still want to.';

  @override
  String get manual_chessHistoryTitle => 'Past games and the move list';

  @override
  String get manual_chessHistorySubtitle => 'Every move, and every finished game';

  @override
  String get manual_chessMovesTitle => 'The moves so far';

  @override
  String get manual_chessMovesContent => 'See the moves, under the board and on the result, lists every move of the game in order, says who plays White, and marks the newest move. A line under the heading explains the short letters, such as N for a knight and x for a capture. With a screen reader each row is read in words, such as knight to f3.';

  @override
  String get manual_chessPastTitle => 'Past games';

  @override
  String get manual_chessPastContent => 'On Chess\'s page, See the last game opens the latest result, and Past games lists your finished games, newest first, each with how it ended, including which kind of draw it was. Tap one to see its result and its moves. Play again on a result invites your partner to the next game, and they play White.';

  @override
  String get manual_faqChessTakeBackQuestion => 'Can I take a move back?';

  @override
  String get manual_faqChessTakeBackAnswer => 'No. A move counts as soon as it is sent. If a move has spoiled the game for you, you can offer your partner a draw, or play on.';

  @override
  String get manual_faqChessWhyDrawQuestion => 'Why did the game end in a draw?';

  @override
  String get manual_faqChessWhyDrawAnswer => 'The result says which draw it was. The player to move had no move and was not in check, or the same position came up three times, or 75 moves each went by with no capture and no pawn move, or neither of you had enough pieces left to give checkmate, or you agreed a draw. The first four happen on their own.';

  @override
  String get manual_faqChessCastleQuestion => 'Why can I not castle?';

  @override
  String get manual_faqChessCastleAnswer => 'Your king must not have moved, and that rook must not have moved or been taken. The squares between them must be empty, and your king may not be in check or move through or onto an attacked square. Touch your king, then the square two along from it. If that square is empty, the board tells you which of these is in the way. If one of your own pieces stands there, the board picks that piece up instead, because the squares between are not empty yet.';

  @override
  String get manual_communicationQuizTitle => 'Communication Style Quiz';

  @override
  String get manual_communicationQuizSubtitle => 'How you tend to communicate when it matters most';

  @override
  String get manual_commWhatItIsTitle => 'What it is';

  @override
  String get manual_commWhatItIsSubtitle => 'Noticing your patterns under pressure';

  @override
  String get manual_commIntroTitle => '20 questions, about 4 minutes';

  @override
  String get manual_commIntroContent => 'This quiz helps you notice how you tend to report communicating — especially when expressing needs, facing disagreement, or feeling pressure. It measures four familiar tendencies: assertive, passive, aggressive, and passive-aggressive.';

  @override
  String get manual_commSelfReportContent => 'This is a self-report snapshot, not a diagnosis, fixed identity, or moral judgment. It reflects how you see yourself, which naturally shifts depending on the relationship, the setting, and how safe you feel.';

  @override
  String get manual_commResultTitle => 'Your result';

  @override
  String get manual_commResultSubtitle => 'All four tendencies, honestly framed';

  @override
  String get manual_commResultShapeTitle => 'Four independent scores';

  @override
  String get manual_commResultShapeContent => 'You\'ll see a score for each of the four tendencies — they don\'t need to add up to 100%, because it\'s entirely normal to lean toward more than one depending on the situation. Your primary and secondary tendencies are highlighted.';

  @override
  String get manual_commNoAccusationContent => 'You\'ll never see your result phrased as an accusation, like \"you are passive-aggressive.\" Instead it\'s framed gently: \"your answers suggest you may lean toward direct communication in many situations.\"';

  @override
  String get manual_commWhereUsedTitle => 'Where this result is (and isn\'t) used';

  @override
  String get manual_commWhereUsedSubtitle => 'Only where it genuinely helps';

  @override
  String get manual_commTranslatorUseTitle => 'A gentle assist for the Conflict Translator';

  @override
  String get manual_commTranslatorUseContent => 'Your Conflict Translator suggestions may lean on your current tendency as soft, optional context — never a diagnosis, and the tool works perfectly fine even if you\'ve never taken this quiz.';

  @override
  String get manual_commNotUsedElsewhereContent => 'This result is never used to compute your Pulse Score or generate a couple-level compatibility verdict — it stays a personal self-awareness tool.';

  @override
  String get manual_faqCommAddUpQuestion => 'Should my four scores add up to 100%?';

  @override
  String get manual_faqCommAddUpAnswer => 'No — each of the four tendencies is scored independently, since it\'s completely normal to lean toward more than one depending on the situation.';

  @override
  String get manual_faqCommPulseQuestion => 'Does this result affect my Pulse Score?';

  @override
  String get manual_faqCommPulseAnswer => 'No — this quiz result is never used in Pulse Score calculations or any couple-level compatibility summary. It\'s strictly a personal self-awareness tool.';

  @override
  String get manual_faqCommAccusationQuestion => 'Will my result label me as \"aggressive\" or similar?';

  @override
  String get manual_faqCommAccusationAnswer => 'No. Result copy is always framed gently and non-accusatorially — for example, \"your answers suggest you may lean toward direct communication\" rather than a blunt label.';

  @override
  String get manual_faqCommTranslatorRequiredQuestion => 'Do I need to take this quiz for the Conflict Translator to work?';

  @override
  String get manual_faqCommTranslatorRequiredAnswer => 'No — the Conflict Translator works perfectly well without it. This quiz only adds soft, optional personalization if you\'ve taken it.';

  @override
  String get manual_communityQuestionsTitle => 'Community Questions';

  @override
  String get manual_communityQuestionsSubtitle => 'Borrow a great game question from the community, or share your own';

  @override
  String get manual_communityWhatItIsTitle => 'What it is';

  @override
  String get manual_communityWhatItIsSubtitle => 'A shared bank of custom game questions';

  @override
  String get manual_communityIntroTitle => 'Questions other users chose to share';

  @override
  String get manual_communityIntroContent => 'When you write a custom Truth, Dare, or This or That question, you can choose to share it with the wider Attune community instead of keeping it private to you and your partner. Community Questions is where you can browse everyone\'s shared questions and save the ones you like into your own bank.';

  @override
  String get manual_communityOptionalContent => 'Sharing to the community is entirely your choice — custom questions default to private, and sharing them further with the whole community is a separate, deliberate step beyond just sharing with your partner.';

  @override
  String get manual_communityBrowsingTitle => 'Finding a question';

  @override
  String get manual_communityBrowsingSubtitle => 'Search, filter, and save';

  @override
  String get manual_communityFiltersTitle => 'Filtering by type and tone';

  @override
  String get manual_communityFiltersContent => 'You can filter the community feed by question type (Truth, Dare, or This or That) and by tone, or search directly for something specific.';

  @override
  String get manual_communitySaveTitle => 'Saving a question';

  @override
  String get manual_communitySaveContent => 'Each question shows how many times it\'s been used across the community. Tap \"Save\" to add a question you like into your own personal bank, ready to come up in your own games.';

  @override
  String get manual_faqCommunityWhoWroteQuestion => 'Can I see who wrote a community question?';

  @override
  String get manual_faqCommunityWhoWroteAnswer => 'No — shared community questions don\'t show who wrote them, consistent with how custom questions work everywhere else in the app.';

  @override
  String get manual_faqCommunityShareDefaultQuestion => 'Are my custom questions shared with the community automatically?';

  @override
  String get manual_faqCommunityShareDefaultAnswer => 'No. Custom questions start private to you, and sharing to the wider community is a separate, deliberate choice beyond just sharing with your partner.';

  @override
  String get manual_faqCommunitySaveEffectQuestion => 'What happens when I save a community question?';

  @override
  String get manual_faqCommunitySaveEffectAnswer => 'It\'s added to your own personal question bank, so it can come up during your own future game sessions — just like a question you wrote yourself.';

  @override
  String get manual_faqCommunityReportQuestion => 'What if I see an inappropriate community question?';

  @override
  String get manual_faqCommunityReportAnswer => 'You can report it the same way you\'d report any custom question elsewhere in the app — reported questions are pulled from circulation for review.';

  @override
  String get manual_conflictStyleQuizTitle => 'Conflict Style Quiz';

  @override
  String get manual_conflictStyleQuizSubtitle => 'How you tend to approach disagreement';

  @override
  String get manual_conflictWhatItIsTitle => 'What it is';

  @override
  String get manual_conflictWhatItIsSubtitle => 'No approach is universally right';

  @override
  String get manual_conflictIntroTitle => '18 questions, about 4 minutes';

  @override
  String get manual_conflictIntroContent => 'This quiz reflects on the approaches you may use during disagreement: collaborating, competing, avoiding, accommodating, and compromising. You\'ll see how much you lean toward each — not just one label.';

  @override
  String get manual_conflictNoGoodBadContent => 'No conflict style is universally good or bad. Context, safety, power, and culture all shape which approach makes sense at a given moment — avoiding or accommodating can genuinely be the right call sometimes, and direct engagement isn\'t always safe or appropriate.';

  @override
  String get manual_conflictResultTitle => 'Your result';

  @override
  String get manual_conflictResultSubtitle => 'Five independent tendencies';

  @override
  String get manual_conflictFiveScoresContent => 'You\'ll see a score for all five tendencies, with your primary and secondary approaches highlighted. Framing stays gentle throughout — \"your answers lean toward avoiding in the situations you considered,\" never \"you are avoidant.\"';

  @override
  String get manual_conflictScopeTitle => 'What this doesn\'t determine';

  @override
  String get manual_conflictScopeSubtitle => 'A reflection tool, not a grade';

  @override
  String get manual_conflictNotUsedContent => 'This result never affects your Pulse Score, feeds into a couple-level verdict, or scores your conflict-handling skill. It\'s for your own self-awareness, and it stays private unless you choose to share it.';

  @override
  String get manual_faqConflictBadStyleQuestion => 'Is one conflict style considered the \"best\" one?';

  @override
  String get manual_faqConflictBadStyleAnswer => 'No — no style is universally good or bad. Context, safety, and the relationship all shape which approach genuinely makes sense in a given moment.';

  @override
  String get manual_faqConflictPulseQuestion => 'Does my result affect my Pulse Score?';

  @override
  String get manual_faqConflictPulseAnswer => 'No — this quiz result is never used to compute Pulse Score or any couple-level relationship metric.';

  @override
  String get manual_faqConflictTkiQuestion => 'Is this the official Thomas-Kilmann Conflict Mode Instrument?';

  @override
  String get manual_faqConflictTkiAnswer => 'No — this is an Attune-authored reflection tool inspired by the general five-mode conflict framework, not the proprietary TKI, and it is not a clinically validated assessment.';

  @override
  String get manual_faqConflictPrivateQuestion => 'Is my result private?';

  @override
  String get manual_faqConflictPrivateAnswer => 'Yes — private by default, shared with your partner only if you explicitly choose to.';

  @override
  String get manual_conflictTranslatorTitle => 'Conflict Translator';

  @override
  String get manual_conflictTranslatorSubtitle => 'Help finding clearer words for a hard message';

  @override
  String get manual_ctWhatItIsTitle => 'What it is';

  @override
  String get manual_ctWhatItIsSubtitle => 'A private thinking tool, not autocorrect';

  @override
  String get manual_ctIntroTitle => 'Help expressing a hard feeling clearly';

  @override
  String get manual_ctIntroContent => 'When you\'re composing a message and it\'s hitting an accusatory or heated note, you can tap \"Help me say this\" to see an alternative phrasing — one that tries to express what you actually need, rather than what you\'re frustrated about.';

  @override
  String get manual_ctPullOnlyContent => 'This tool only ever appears when you ask for it. Attune never pops it up automatically or suggests you should rephrase something — the composer stays exactly as quiet as always unless you tap the button yourself.';

  @override
  String get manual_ctUsingTitle => 'How to use it';

  @override
  String get manual_ctUsingSubtitle => 'Compare, then choose';

  @override
  String get manual_ctSheetTitle => 'Side by side';

  @override
  String get manual_ctSheetContent => 'Tapping \"Help me say this\" opens a sheet showing what you wrote next to one suggested rewrite — not several options to pick from, just one clear alternative. Below it, you may see a short note about the underlying need behind your message, like \"underlying need: to be heard.\"';

  @override
  String get manual_ctChoicesTitle => 'Three choices, all yours';

  @override
  String get manual_ctChoicesBullet1 => '**Send mine** — send your original message, unchanged.';

  @override
  String get manual_ctChoicesBullet2 => '**Send this** — send the suggested rewrite instead.';

  @override
  String get manual_ctChoicesBullet3 => '**Edit this** — take the rewrite as a starting point and adjust it yourself before sending.';

  @override
  String get manual_ctRegisterTitle => 'Gentle or plain';

  @override
  String get manual_ctRegisterContent => 'At the top of the sheet, choose \"Gentle (NVC)\" for a feelings-and-needs phrasing, or \"Plain words\" to keep your own way of speaking. Attune remembers your choice on this phone, and switching asks again.';

  @override
  String get manual_ctLowConfidenceTitle => 'When the rewrite isn\'t confident';

  @override
  String get manual_ctLowConfidenceContent => 'If the suggestion isn\'t especially confident, you\'ll see a note saying so — a reminder to trust your own instinct over the suggestion when it doesn\'t quite land.';

  @override
  String get manual_ctPrivacyTitle => 'Complete privacy';

  @override
  String get manual_ctPrivacySubtitle => 'Your partner never knows you used it';

  @override
  String get manual_ctRecipientUnawareTitle => 'No trace, no label';

  @override
  String get manual_ctRecipientUnawareContent => 'Whichever message you end up sending — original, rewrite, or your own edit — it arrives as a completely ordinary message. There\'s no label, no indicator, no \"polished with Attune\" badge. Your partner has no way to tell the translator was ever involved.';

  @override
  String get manual_ctOnlyMessageTitle => 'Only your message is sent';

  @override
  String get manual_ctOnlyMessageContent => 'To suggest a rewrite, Attune sends only the message you\'re writing — not your profile, your quiz results or anything about your partner.';

  @override
  String get manual_ctSupportInsteadContent => 'If what you wrote suggests you might be hurting or unsafe, you\'ll see support options instead of a rewrite. Your draft stays in your message box.';

  @override
  String get manual_ctNoRecordContent => 'Your draft and the suggested rewrite aren\'t kept as a saved record once you\'ve made your choice — the tool is for that one moment of composing, not a running log.';

  @override
  String get manual_ctMeaningTitle => 'It won\'t change what you mean';

  @override
  String get manual_ctMeaningSubtitle => 'Clearer, not softer';

  @override
  String get manual_ctPreservesMeaningTitle => 'Your actual concern stays intact';

  @override
  String get manual_ctPreservesMeaningContent => 'The rewrite is built to preserve what you\'re genuinely trying to say — it won\'t soften a real concern into nothing, or make you sound like you\'re apologizing for something you haven\'t decided you\'re sorry for. If what you wrote is already clear, the \"rewrite\" may simply be your own message back to you.';

  @override
  String get manual_faqCtPartnerKnowsQuestion => 'Will my partner know I used \"Help me say this\"?';

  @override
  String get manual_faqCtPartnerKnowsAnswer => 'No, never. Whatever you choose to send — your original, the rewrite, or your own edit — arrives as a completely ordinary message with no label or indicator attached.';

  @override
  String get manual_faqCtAutomaticQuestion => 'Does the app ever suggest a rewrite automatically?';

  @override
  String get manual_faqCtAutomaticAnswer => 'No. This tool only ever appears when you explicitly tap \"Help me say this\" — Attune never interrupts your typing to suggest a rephrase on its own.';

  @override
  String get manual_faqCtMultipleOptionsQuestion => 'Can I get more than one rewrite option?';

  @override
  String get manual_faqCtMultipleOptionsAnswer => 'No — you\'ll see one suggested rewrite at a time. If it doesn\'t feel right, you can edit it yourself or simply send your original message instead.';

  @override
  String get manual_faqCtSoftenConcernQuestion => 'Will it soften a real concern I have?';

  @override
  String get manual_faqCtSoftenConcernAnswer => 'It\'s built not to. The rewrite aims to preserve your actual meaning and shouldn\'t turn a legitimate concern into nothing, or add false warmth that isn\'t genuinely yours.';

  @override
  String get manual_faqCtLimitQuestion => 'Is there a limit on how often I can use it?';

  @override
  String get manual_faqCtLimitAnswer => 'Yes — up to 30 rewrites a day. Switching between Gentle and Plain words counts as a new one. If you reach the limit, the sheet tells you and you can try again tomorrow; you can always send your own message.';

  @override
  String get manual_faqCtSavedQuestion => 'Is my draft or the rewrite saved anywhere?';

  @override
  String get manual_faqCtSavedAnswer => 'No — once you\'ve made your choice and sent (or dismissed) the sheet, the draft and suggested rewrite aren\'t kept as a stored record. Attune only notes, without any words, that the tool was used and which need it picked up.';

  @override
  String get manual_contactsTitle => 'Contacts';

  @override
  String get manual_contactsSubtitle => 'Keep the people your plans need, like the caterer or the hotel, where you can both reach them';

  @override
  String get manual_contactsChatTitle => 'Sharing a contact in the chat';

  @override
  String get manual_contactsChatSubtitle => 'A name and a number your partner can use straight away';

  @override
  String get manual_contactsChatSendTitle => 'Send a contact';

  @override
  String get manual_contactsChatSendContent => 'In your chat, tap the attachments button next to where you type and choose Contact. You can type the name and number yourself, or tap Choose from my contacts to fill them in from your phone, and then tap Send.';

  @override
  String get manual_contactsChatCardTitle => 'What your partner sees';

  @override
  String get manual_contactsChatCardContent => 'Your partner sees a card with the name, what the person does if you added it, and the first number. When either of you taps the card, you can call, text, send a WhatsApp message, email, copy a number or save the person to your phone\'s contacts. WhatsApp is offered for a number written with its country code, such as +233 24 123 4567.';

  @override
  String get manual_contactsChatEditContent => 'A contact you sent cannot be edited, so if a number was wrong, delete the message and send the contact again.';

  @override
  String get manual_contactsBlockTitle => 'The Contacts block in a plan';

  @override
  String get manual_contactsBlockSubtitle => 'Everyone a plan needs, one tap away';

  @override
  String get manual_contactsBlockAddTitle => 'Add a Contacts block';

  @override
  String get manual_contactsBlockAddContent => 'In a plan, tap Insert in the bar at the bottom and choose Contacts. New Events, Trips, Baby, Family and Home & bills plans already have one, called Suppliers, Trip contacts, Midwife & hospital, Who to call and Useful numbers.';

  @override
  String get manual_contactsBlockPeopleTitle => 'Add the people';

  @override
  String get manual_contactsBlockPeopleContent => 'Tap Add a contact, then type a name, what they do (such as Caterer) and up to three numbers and two email addresses, or tap Choose from my contacts to fill them in from your phone.';

  @override
  String get manual_contactsBlockUseTitle => 'Call, text or share';

  @override
  String get manual_contactsBlockUseContentOn => 'A contact with a number has Call and Text buttons on its row. Tap the row for everything else, including Send in chat, which sends the contact to your chat, and Edit contact.';

  @override
  String get manual_contactsBlockUseContentOff => 'A contact with a number has Call and Text buttons on its row. Tap the row for everything else, including Edit contact.';

  @override
  String get manual_contactsBlockRemoveTitle => 'Remove a contact';

  @override
  String get manual_contactsBlockRemoveContent => 'Swipe a contact to the right, or tap it and choose Remove from this plan, and tap Undo straight away if you change your mind.';

  @override
  String get manual_contactsTablesTodosTitle => 'Contacts in tables and to-dos';

  @override
  String get manual_contactsTablesTodosSubtitle => 'The right person next to the right thing';

  @override
  String get manual_contactsTableColumnTitle => 'A Contact column';

  @override
  String get manual_contactsTableColumnContent => 'In a table, tap Edit columns, then Add column, and choose Contact. Each row then has a place for one person, such as the supplier for each booking, and you tap the name to call, text or edit them. A table can have up to 3 Contact columns.';

  @override
  String get manual_contactsTodoTitle => 'A contact on a to-do';

  @override
  String get manual_contactsTodoContent => 'Open a checklist item or a to-do, choose Edit details and add a contact under Contact. If the contact has a number, a call button shows on the to-do until it is ticked off.';

  @override
  String get manual_contactsPrivacyTitle => 'Your contacts stay private';

  @override
  String get manual_contactsPrivacySubtitle => 'Only the person you pick, and only for the two of you';

  @override
  String get manual_contactsPrivacyPointsTitle => 'What Attune does and does not do';

  @override
  String get manual_contactsPrivacyPointsBullet1 => 'Attune never asks to read your phone\'s contacts. When you tap Choose from my contacts, your phone opens its own list, and Attune only gets the one person you pick.';

  @override
  String get manual_contactsPrivacyPointsBullet2 => 'A contact is shared only with your partner, in your chat or in your plans.';

  @override
  String get manual_contactsPrivacyPointsBullet3 => 'Numbers and email addresses never appear in notifications, which say only that a contact was shared.';

  @override
  String get manual_contactsPrivacyPointsBullet4 => 'Search looks only at a contact\'s name and what they do, never at a number or an email address.';

  @override
  String get manual_contactsPrivacyPointsBullet5 => 'Contacts are part of Download my data, and they are deleted with the plan, the message or your account.';

  @override
  String get manual_faqContactsPermissionQuestion => 'Why doesn\'t Attune ask for access to my contacts?';

  @override
  String get manual_faqContactsPermissionAnswer => 'It doesn\'t need it, because your phone shows its own list and hands Attune only the person you choose, so nothing else in your contacts is ever read.';

  @override
  String get manual_faqContactsExistingPlanQuestion => 'Why doesn\'t my older plan have a Contacts block?';

  @override
  String get manual_faqContactsExistingPlanAnswer => 'Only new plans start with one, so in a plan you already have, tap Insert and choose Contacts to add it.';

  @override
  String get manual_faqContactsPartnerQuestion => 'Can my partner change a contact I added to a plan?';

  @override
  String get manual_faqContactsPartnerAnswer => 'Yes, plans are shared, so either of you can add, edit or remove a contact.';

  @override
  String get manual_coupleMapTitle => 'Your map';

  @override
  String get manual_coupleMapSubtitle => 'How far apart you are, and the stories you chose to pin — never your address';

  @override
  String get manual_mapAreaTitle => 'Sharing your area';

  @override
  String get manual_mapAreaSubtitle => 'Your neighbourhood, never your address';

  @override
  String get manual_mapAreaHowTitle => 'Both of you choose';

  @override
  String get manual_mapAreaHowContent => 'Tap the chip at the top left of the map and turn on \"Share my approximate area\". You each see the other only when you have both turned it on.';

  @override
  String get manual_mapAreaRoughTitle => 'Rough on purpose';

  @override
  String get manual_mapAreaRoughBullet1 => 'Your area shows as a soft circle about a kilometre or more across — never a dot or a street.';

  @override
  String get manual_mapAreaRoughBullet2 => 'It updates only when you open Attune. Nothing tracks you in the background.';

  @override
  String get manual_mapAreaRoughBullet3 => 'After a few hours it fades; after 8 hours it disappears until you open the app again.';

  @override
  String get manual_mapAreaDistanceTitle => 'How far apart';

  @override
  String get manual_mapAreaDistanceContent => 'A card shows roughly how far apart you are, the time where they are, and the days until you\'re together if you\'ve planned it. When you\'re close it just says \"Together\".';

  @override
  String get manual_mapPauseTitle => 'Pausing and stopping';

  @override
  String get manual_mapPauseSubtitle => 'Silent, and both ways';

  @override
  String get manual_mapPauseHowTitle => 'Pause for a while';

  @override
  String get manual_mapPauseHowContent => 'Pause for 1 hour, 8 hours or until you resume. While either of you is paused, neither sees the other.';

  @override
  String get manual_mapPauseSilentContent => 'Nobody is told. When one of you pauses or stops, the other just sees \"Just you on the map right now\" — the same as when an area is simply out of date.';

  @override
  String get manual_mapPinsTitle => 'Story pins';

  @override
  String get manual_mapPinsSubtitle => 'Only the places you choose';

  @override
  String get manual_mapPinsHowTitle => 'Pin a story when you post it';

  @override
  String get manual_mapPinsHowContent => 'Turn on \"Pin to our map\" in the camera before posting. It starts off the first time, then remembers your last choice. Older stories are never pinned for you.';

  @override
  String get manual_mapPinsRemoveTitle => 'Remove a pin any time';

  @override
  String get manual_mapPinsRemoveContent => 'Open your story and tap \"Remove from map\" — the story stays, its place is gone for good. Or use \"Remove all my places\" in the sharing sheet.';

  @override
  String get manual_mapPinsHomeTitle => 'Warn me near home';

  @override
  String get manual_mapPinsHomeContent => 'Set your home area and pins near it start off, so you don\'t pin your front door by accident. Your home area is kept on this phone only.';

  @override
  String get manual_mapWidgetTitle => 'On your home screen';

  @override
  String get manual_mapWidgetSubtitle => 'Distance, discreetly';

  @override
  String get manual_mapWidgetHowTitle => 'An optional widget';

  @override
  String get manual_mapWidgetHowContent => 'Turn on \"Show distance on my home screen\" in the sharing sheet, then add the Attune widget from your phone\'s widget list. It shows roughly how far apart you are — no names or places — and quick exit clears it.';

  @override
  String get manual_faqMapHistoryQuestion => 'Can my partner see where I\'ve been?';

  @override
  String get manual_faqMapHistoryAnswer => 'No. Only your current rough area is kept, and it is replaced each time you open the app. There is no history, no \"last seen\" and no arrive or leave alerts.';

  @override
  String get manual_faqMapEndQuestion => 'What happens to the map if our relationship ends?';

  @override
  String get manual_faqMapEndAnswer => 'Both areas and every story pin are removed from the shared map.';

  @override
  String get manual_couplesJournalTitle => 'Couples journal';

  @override
  String get manual_couplesJournalSubtitle => 'Why you share one, and how to make the most of it';

  @override
  String get manual_couplesJournalWhyTitle => 'Why a couples journal';

  @override
  String get manual_couplesJournalWhySubtitle => 'One shared place, so nothing lives in one head';

  @override
  String get manual_couplesJournalSharedTitle => 'Shared on purpose';

  @override
  String get manual_couplesJournalSharedContent => 'Plans usually end up scattered across chats, screenshots and one person\'s memory. The couples journal keeps them in one place you both own: either of you can add, change or delete anything, and you both see every change.';

  @override
  String get manual_couplesJournalLoadTitle => 'A lighter load';

  @override
  String get manual_couplesJournalLoadContent => 'When the lists, the dates and the money are written down where you can both see them, neither of you has to be the one who remembers everything.';

  @override
  String get manual_couplesJournalNameTitle => 'It carries your name';

  @override
  String get manual_couplesJournalNameContent => 'It uses the name you chose for your chat — for example \"The Harolds\' journal\". Until you choose one, it is just \"Couples journal\".';

  @override
  String get manual_couplesJournalPrivateContent => 'Plans here are shared with your partner. For thoughts only you should see, use your **Reflection journal**.';

  @override
  String get manual_couplesJournalInsideTitle => 'What\'s inside';

  @override
  String get manual_couplesJournalInsideSubtitle => 'Three tabs, one journal';

  @override
  String get manual_couplesJournalTabsTitle => 'Planning, Calendar and Map';

  @override
  String get manual_couplesJournalTabsBullet1 => '**Planning:** categories like Trips, Groceries and Goals, each holding your plans.';

  @override
  String get manual_couplesJournalTabsBullet2 => '**Calendar:** dates, rituals and plans — and what needs an answer from you.';

  @override
  String get manual_couplesJournalTabsBullet3 => '**Map:** roughly how far apart you are, and the stories you pinned (when available).';

  @override
  String get manual_couplesJournalDotTitle => 'The dot';

  @override
  String get manual_couplesJournalDotContent => 'A dot on a plan means your partner added or changed it since you last opened it. Its category shows a dot too, and so does the journal in Conversations. Open the plan and the dots go.';

  @override
  String get manual_couplesJournalSearchTitle => 'Search your plans';

  @override
  String get manual_couplesJournalSearchContent => 'To find a plan, tap the search circle at the top right, beside help: the bar at the top becomes the search field and the plans that match fill the page, newest first. It looks in titles, notes and list items, and needs a connection. A gift your partner claimed or a private idea is never searched. Opening a plan and coming back keeps your search; Cancel, or going back, closes it.';

  @override
  String get manual_couplesJournalWaysTitle => 'Ways to use it';

  @override
  String get manual_couplesJournalWaysSubtitle => 'However your life together looks';

  @override
  String get manual_couplesJournalLivingTitle => 'Living together';

  @override
  String get manual_couplesJournalLivingContent => 'Home & bills starts with your usual bills: add each one\'s amount and due date, tick it off once it\'s paid, and the budget adds them up. Groceries is a shared checklist, and \"Settle up?\" helps you even out. A to-do nobody has taken shows for both of you under \"Needs you\" in Calendar.';

  @override
  String get manual_couplesJournalDistanceTitle => 'Long distance';

  @override
  String get manual_couplesJournalDistanceContent => 'Add a Countdown to your next visit and a Dual clock so you always know the time where the other is. When you have both turned it on, the Map shows roughly how far apart you are.';

  @override
  String get manual_couplesJournalTripTitle => 'A trip or a big day';

  @override
  String get manual_couplesJournalTripContent => 'Start from Trips: each new trip comes with a date poll to agree on dates, a countdown, a budget, shared expenses and a packing list.';

  @override
  String get manual_couplesJournalDatingTitle => 'Dating, not living together';

  @override
  String get manual_couplesJournalDatingContent => 'Plan the next one in Date nights and note what you loved afterwards. A weekly ritual on the Calendar keeps time for each other without anyone having to ask.';

  @override
  String get manual_couplesJournalGoalsTitle => 'Working toward something';

  @override
  String get manual_couplesJournalGoalsContent => 'In Goals, each goal comes with a target date and a countdown to it, a place to say why it matters to you, and its steps. Its progress bar fills a segment for each step you tick off, and says whether you\'re on track for the date — and what a week would take if you\'re a little behind.';

  @override
  String get manual_couplesJournalTenseTitle => 'When things feel tense';

  @override
  String get manual_couplesJournalTenseContent => 'If a plan has become a sore point, choose \"Put away gently\" in its menu: it is archived without telling anyone, and Reopen brings it back when you are ready.';

  @override
  String get manual_couplesJournalNotForArgumentsContent => 'The journal is for doing things together, not for keeping score or settling arguments. Nothing in it ranks who did more.';

  @override
  String get manual_couplesJournalHabitsTitle => 'Good habits';

  @override
  String get manual_couplesJournalHabitsSubtitle => 'Small things that keep it working';

  @override
  String get manual_couplesJournalOwnerTitle => 'Give to-dos an owner';

  @override
  String get manual_couplesJournalOwnerContent => 'A checklist item with someone\'s name on it doesn\'t fall between you.';

  @override
  String get manual_couplesJournalSuggestTitle => 'Suggest, don\'t decide';

  @override
  String get manual_couplesJournalSuggestContent => 'On the Calendar, a plan that involves your partner is a proposal: they pick a time or decline.';

  @override
  String get manual_couplesJournalTemplatesTitle => 'Use templates';

  @override
  String get manual_couplesJournalTemplatesContent => 'Give a category a template, and every new plan in it starts with the blocks you always use.';

  @override
  String get manual_couplesJournalMoreTitle => 'Read more';

  @override
  String get manual_couplesJournalMoreSubtitle => 'Each part has its own guide';

  @override
  String get manual_couplesJournalLinkPlanningContent => 'Categories, blocks, polls, money and putting a plan away';

  @override
  String get manual_couplesJournalLinkTogetherContent => 'Dates, rituals, proposals and calendar links';

  @override
  String get manual_couplesJournalLinkMapContent => 'Distance, approximate areas and story pins';

  @override
  String get manual_couplesJournalLinkReflectionContent => 'Your private journal, for thoughts just for you';

  @override
  String get manual_couplesJournalLinkLifecycleContent => 'What happens to your shared space if you pause or end it';

  @override
  String get manual_faqCouplesJournalSeeQuestion => 'Can my partner see everything in it?';

  @override
  String get manual_faqCouplesJournalSeeAnswer => 'Plans, lists and money in the couples journal are shared with your partner. On the Calendar you can add a private or surprise event that only you see. For private thoughts, use your Reflection journal.';

  @override
  String get manual_faqCouplesJournalReflectionQuestion => 'Is this the same as my Reflection journal?';

  @override
  String get manual_faqCouplesJournalReflectionAnswer => 'No. The couples journal is shared with your partner; your Reflection journal is private, and only you can see it.';

  @override
  String get manual_faqCouplesJournalDotQuestion => 'Why is there a dot on a plan or a category?';

  @override
  String get manual_faqCouplesJournalDotAnswer => 'Your partner added or changed a plan since you last opened it. The dot shows on the plan, in Recent and on its category; open the plan and they go. A plan put away gently never shows one.';

  @override
  String get manual_faqCouplesJournalEitherQuestion => 'Can either of us change or delete things?';

  @override
  String get manual_faqCouplesJournalEitherAnswer => 'Yes. Either of you can add, change or delete anything in it, and you both see every change. Nothing in it ranks who did more.';

  @override
  String get manual_faqCouplesJournalSetAsideQuestion => 'A plan has become a sore point. Can we set it aside?';

  @override
  String get manual_faqCouplesJournalSetAsideAnswer => 'Yes. Choose \"Put away gently\" in the plan\'s menu: it is archived without telling anyone, and Reopen brings it back when you are ready.';

  @override
  String get manual_datingModeTitle => 'Dating';

  @override
  String get manual_datingModeSubtitle => 'Up to 3 introductions a day, never a swipe deck';

  @override
  String get manual_datingWhatItIsTitle => 'What Dating is';

  @override
  String get manual_datingWhatItIsSubtitle => 'A few introductions, chosen with care';

  @override
  String get manual_datingIntroTitle => 'Up to 3 introductions a day';

  @override
  String get manual_datingIntroContent => 'Dating introduces you to up to 3 people a day, in Today, at a time you choose. Each introduction says why you two were introduced, from what you both said you want and may show, and that Attune can\'t predict chemistry. An introduction waits for you for seven days, with no countdown. If nobody is a good fit, Today says so: Attune never relaxes what you asked for to fill a day, and you can widen who you meet yourself. There is no swipe deck, no browsing, no counters and no streaks. If you turn on the daily note, Attune sends \"You have something new in Attune.\" at your time, only when something is new.';

  @override
  String get manual_datingNotPredictionContent => 'Attune can\'t predict chemistry; meeting is how you find out.';

  @override
  String get manual_datingWhoTitle => 'Who can use it';

  @override
  String get manual_datingWhoContent => 'Dating is for adults whose account is in good standing, who aren\'t married or in a relationship, in a country where Attune has opened Dating. Healing never decides when you can date. If your relationship ended on Attune, Dating opens for you when your shared space closes, 30 days after it ended, or sooner if you both close it.';

  @override
  String get manual_datingInputsContent => 'Nothing from your journal, quizzes or Healing is used to introduce you. Your answers are never used for ads, never sold, and never read by AI.';

  @override
  String get manual_datingSetupTitle => 'Setting up';

  @override
  String get manual_datingSetupSubtitle => 'One question per screen';

  @override
  String get manual_datingSetupStepsTitle => 'Twelve short steps';

  @override
  String get manual_datingSetupStepsContent => 'You choose what you\'re looking for, where you are, how you describe yourself, who you\'d like to meet, children and, if you like, faith. Then you add 2 to 6 photos and answer 2 short prompts. You can stop at any step and carry on later.';

  @override
  String get manual_datingSetupPrivateTitle => 'What stays private';

  @override
  String get manual_datingSetupPrivateContent => 'Nobody ever sees who you\'d like to meet, your exact location or your date of birth. Your gender, faith and marriage history appear on your profile only if you choose.';

  @override
  String get manual_datingSetupPhotosTitle => 'Your photos';

  @override
  String get manual_datingSetupPhotosContent => 'Every photo is checked before anyone sees it. Photos with children can\'t be used. From your account\'s 30th day you can choose to show your photos only after you\'re both interested.';

  @override
  String get manual_datingSetupVerifyTitle => 'Checking it\'s you';

  @override
  String get manual_datingSetupVerifyContent => 'Before your first introduction, a short video selfie checks that you\'re a real person and that your photos are you, and it can confirm you\'re over 18. The video is deleted straight away, and Attune keeps only whether the check passed. The video check flashes colours on your screen; if flashing lights affect you, you can check another way. If the video can\'t confirm your age, you check with your ID instead. If you check with your ID first, a short video or two quick photos then check that your photos are you. If the date of birth on your ID doesn\'t match the one you gave us, you can correct your date of birth and check again. If the ID check fails, Dating isn\'t available on your account; if you think that\'s wrong, contact support. If the video check doesn\'t work for you, a person can look at two quick photos to check it\'s you. That checks it\'s you, not your age.';

  @override
  String get manual_datingInterestTitle => 'Interest and matches';

  @override
  String get manual_datingInterestSubtitle => 'Both of you, or nothing';

  @override
  String get manual_datingDoubleOptInTitle => 'A match needs both of you';

  @override
  String get manual_datingDoubleOptInContent => 'You answer each introduction with \"Interested\" or \"Not for me\", and you can undo \"Not for me\" for a few seconds. Nobody is told you passed or that you\'re interested. A match appears only when you\'re both interested: you each see \"You and (the person\'s name) are both interested\" once, in Today. Some photos stay hidden until you\'re both interested; you see them once you match. Under \"More\", \"Block\" ends an introduction for both of you: the other person isn\'t told, and you\'re never introduced again, even if the other person makes a new account with the same number.';

  @override
  String get manual_datingFormerPartnerTitle => 'Former partners are never introduced';

  @override
  String get manual_datingFormerPartnerContent => 'A former Attune partner is never introduced to you, even if either of you later makes a new account.';

  @override
  String get manual_datingNeverIntroduceTitle => 'Never introduce me to these numbers';

  @override
  String get manual_datingNeverIntroduceContent => 'In Dating settings you can add up to 50 phone numbers, with a name only you see. Attune will never introduce you to the person who uses one, now or later, and they\'re never told. Attune keeps a code made from each number, not the number. Adding a number always says \"Added.\", whoever it belongs to. An introduction already made is taken away; a conversation already going is ended with Block.';

  @override
  String get manual_datingOtherCountriesTitle => 'Other countries';

  @override
  String get manual_datingOtherCountriesContent => 'Introductions stay in your country unless you choose another one in Dating settings, once you\'re verified and your account is 14 days old. You\'re only introduced across a border to verified people whose accounts are at least 14 days old and who chose your country too. Scams often start with someone abroad: never send money to someone you haven\'t met.';

  @override
  String get manual_datingChatTitle => 'Conversations';

  @override
  String get manual_datingChatContent => 'When you match, you can write to each other in Conversations: text only, up to 1,000 characters. Phone numbers, emails, usernames and links show as \"•••\" until you both tap Swap contacts, which you can offer from three days after you match; once you\'ve both swapped, it can\'t be undone. There are no read receipts, and nobody can see when you\'re online or typing. The shield at the top of a conversation lets you report, block, unmatch, close kindly, plan a meet, say you\'ve met, or find safety resources. Unmatching ends the conversation for both of you, and you won\'t be introduced again.';

  @override
  String get manual_datingMeetTitle => 'Getting to know each other, and meeting';

  @override
  String get manual_datingMeetContent => 'A new conversation can start with a few questions you both answer; you see each other\'s answer once you\'ve both replied, and you can skip any of them. After a week, and again after three weeks, Attune asks gently how it\'s going. If you\'d like to stop, Close kindly sends a short, kind message and ends the conversation for both of you. Before you meet, Plan a meet has a short safety checklist. Share my plan sends the time and place to someone you trust; it never includes the other person\'s name or photo. Attune never saves where you\'re meeting: your plan stays on your phone only while Attune is open, and quick exit forgets it. Only the check-in time you ask for is kept, so Attune can send it. Check on me sends you one plain notification, \"A quick check-in from Attune.\", three hours after the meet; it needs notifications on for Attune, and Attune tells you if they\'re off. Get help asks first, then shows your country\'s emergency numbers, and offers a text you send yourself to someone you trust. Tap We met when you have; Attune then stops asking how it\'s going.';

  @override
  String get manual_datingMoneyContent => 'Never send money, account details or mobile money to someone you haven\'t met in person, whatever the story. If someone asks, report them from the shield at the top of the conversation.';

  @override
  String get manual_datingReportTitle => 'Reporting, and if your account is restricted';

  @override
  String get manual_datingReportContent => 'Report someone from the shield in a conversation, from a safety card, from a card on Today, or from a conversation that ended in the last 30 days. Choose what happened and, if you like, tell us more. A person reviews every report. The other person is never told who reported them or what you wrote. Reporting never bans anyone by itself: for the most serious reports, a profile is paused straight away only when separate reports, or a report and another safety signal, point the same way, and a person then looks into it. If your Dating account is restricted, Dating shows why. If your Dating account is suspended, you can appeal once; a different person from the one who made the decision looks at your appeal, usually within 7 days. A pause while we look into a report has no appeal unless it was carried over from an earlier account: it ends with a decision. An age check has no appeal either: it ends when you verify your age with support. The rest of Attune works as usual.';

  @override
  String get manual_datingPrivacyOnPhoneTitle => 'On your phone';

  @override
  String get manual_datingPrivacyOnPhoneSubtitle => 'Discreet by design';

  @override
  String get manual_datingNotificationsTitle => 'Plain notifications';

  @override
  String get manual_datingNotificationsContent => 'Dating notifications never mention Dating. They show only \"Attune\" and a short line: \"You have something new in Attune.\", \"A quick check-in from Attune.\" for a check-in you asked for, or, for something you asked to be told about, \"Something you asked about is ready in Attune.\" Tapping one opens Me; a check-in opens \"How did it go?\", after your Safety PIN if Dating is locked.';

  @override
  String get manual_datingLockTitle => 'The Dating lock';

  @override
  String get manual_datingLockContent => 'If someone else uses your phone, you can lock Dating with your Safety PIN in Dating settings, and ask for the PIN every time Attune opens.';

  @override
  String get manual_datingNewPhoneTitle => 'A new phone';

  @override
  String get manual_datingNewPhoneContent => 'On a new phone, a phone restored from a backup, or after a problem with your phone or the app, Dating asks you to check it\'s you before it shows anything: a short video check, or a person looks at two quick photos. It never asks for your ID again. Dating keeps working on up to three of your phones, and a phone you haven\'t used for Dating in 180 days needs the check again. If you started setting up Dating on another phone and hadn\'t passed the check yet, you start again on this one, so your answers stay private. Starting again keeps your \"Never introduce me\" list, and you can still delete it from Leave Dating and delete my data. People kept on your list from before stay protected but aren\'t shown, and can\'t be removed one at a time: to remove them, leave Dating and delete your data. If Attune can\'t check your phone at all, close Attune and open it again; if that keeps happening, contact support.';

  @override
  String get manual_datingScreenTitle => 'Screenshots and quick exit';

  @override
  String get manual_datingScreenContent => 'On Android, a screenshot or a screen recording of Dating\'s pages comes out blank. An iPhone or iPad can\'t block a screenshot, so Attune hides its screen in the app switcher and blurs Dating\'s pages while the screen is being recorded or shared. Dating\'s photos are never saved to your phone or your gallery. Quick exit forgets everything Dating was showing; your Dating lock and your Safety PIN stay as they are.';

  @override
  String get manual_datingAppIconTitle => 'A plain app icon';

  @override
  String get manual_datingAppIconContent => 'App icon, in Settings or in Dating settings, changes Attune\'s icon on your home screen to a plain one; its name stays the same. An iPhone or iPad shows a message when it changes; on Android your phone may close Attune while it changes, and the icon may move or leave your home screen (it stays in your app list). Quick exit and signing out never change it back: only you do, in App icon.';

  @override
  String get manual_datingAwayTitle => 'When you travel';

  @override
  String get manual_datingAwayContent => 'If you\'re in a country where Dating isn\'t open, or where some introductions aren\'t allowed, Attune hides Dating, or those introductions, on this phone while you\'re there and makes no new ones. Your conversations are safe and come back when you leave. Me shows only a short line and \"What this means\": the note and its choices (keep it hidden, show it on this phone anyway, pause Dating, set a PIN) are on their own page, behind your Dating lock if it\'s on. It never comes as a notification.';

  @override
  String get manual_datingControlTitle => 'Pausing and leaving';

  @override
  String get manual_datingControlSubtitle => 'Whenever you want';

  @override
  String get manual_datingPauseTitle => 'Pause Dating';

  @override
  String get manual_datingPauseContent => 'Pausing means nobody new sees you, and your conversations stay open. Nobody is told.';

  @override
  String get manual_datingLeaveTitle => 'Leave Dating and delete my data';

  @override
  String get manual_datingLeaveContent => 'Leaving deletes your Dating profile, photos, prompts, who you\'d like to meet, your gender and faith answers, your settings and your private notes straight away. Your conversations are kept for 30 days so either of you can still report a problem, then deleted. Only if your account is restricted or you\'ve blocked someone, a code made from your phone number, never the number itself, is kept for safety for up to 2 years. A record of when you agreed to Dating\'s terms and when you left is kept. Your \"Never introduce me\" list is kept only if you tick the box to keep it in case you come back; it holds codes, not numbers.';

  @override
  String get manual_datingNotAutoRelationshipContent => 'A match never creates an Attune relationship on its own. Becoming a couple on Attune is a separate step you both choose.';

  @override
  String get manual_faqDatingWhenAvailableQuestion => 'When can I use Dating?';

  @override
  String get manual_faqDatingWhenAvailableAnswer => 'When you choose, as an adult whose account is in good standing, who isn\'t married or in a relationship, in a country where Dating is open. Healing never decides it. If your relationship ended on Attune, Dating opens for you when your shared space closes, 30 days after it ended, or sooner if you both close it; you can set up Dating in the meantime.';

  @override
  String get manual_faqDatingSwipeQuestion => 'Is Dating a swiping app?';

  @override
  String get manual_faqDatingSwipeAnswer => 'No. There is no swipe deck, no browsing and no counters. You get up to 3 introductions a day, each with the reasons you two were introduced.';

  @override
  String get manual_faqDatingNotOpenQuestion => 'Why isn\'t Dating open where I live?';

  @override
  String get manual_faqDatingNotOpenAnswer => 'Attune opens Dating one country at a time, so it can keep it safe and well looked after. You can ask to be told when it opens where you are.';

  @override
  String get manual_faqDatingRejectionVisibleQuestion => 'Will someone know if I said \"Not for me\"?';

  @override
  String get manual_faqDatingRejectionVisibleAnswer => 'No. Nobody is told you passed. A match appears only when you\'re both interested.';

  @override
  String get manual_faqDatingWhoSeesQuestion => 'Who sees my answers?';

  @override
  String get manual_faqDatingWhoSeesAnswer => 'Nobody sees who you\'d like to meet, your exact location or your date of birth. Your gender, faith and marriage history show on your profile only if you turn them on.';

  @override
  String get manual_faqDatingMoneyRequestQuestion => 'A match is asking me for money. Is that normal?';

  @override
  String get manual_faqDatingMoneyRequestAnswer => 'No. Never send money, account details or mobile money to someone you haven\'t met in person, whatever the reason. Report it from the conversation.';

  @override
  String get manual_faqDatingLeaveQuestion => 'What happens to my data if I leave?';

  @override
  String get manual_faqDatingLeaveAnswer => 'Your Dating profile, photos and answers are deleted straight away. Conversations are kept for 30 days so either of you can report a problem, then deleted. Only if your account is restricted or you\'ve blocked someone, a code made from your phone number, never the number itself, is kept for safety for up to 2 years. A record of when you agreed to Dating\'s terms and when you left is kept. Your \"Never introduce me\" list is kept only if you choose to keep it when you leave.';

  @override
  String get manual_gamesTitle => 'Games';

  @override
  String get manual_gamesSubtitle => 'Playful ways to connect with your partner';

  @override
  String get manual_gamesOverviewTitle => 'What Games are for';

  @override
  String get manual_gamesOverviewSubtitle => 'Connection, not competition';

  @override
  String get manual_gamesPurposeTitle => 'Play together, learn about each other';

  @override
  String get manual_gamesPurposeContent => 'Attune\'s Games are short, structured activities you and your partner play together — answering the same questions, comparing choices, and seeing where you match. They\'re designed to spark real conversation, not to score or rank you.';

  @override
  String get manual_gamesListTitle => 'Seven games';

  @override
  String get manual_gamesListBullet1 => '**This or That:** Quick choices, shared reveals.';

  @override
  String get manual_gamesListBullet2 => '**Truth or Dare:** Playful prompts for two.';

  @override
  String get manual_gamesListBullet3 => '**36 Questions:** A slow, guided way to feel closer.';

  @override
  String get manual_gamesListBullet4 => '**Word Hunt:** One hidden word. Find it your own way.';

  @override
  String get manual_gamesListBullet5 => '**Snakes and Ladders:** No questions, just a die.';

  @override
  String get manual_gamesListBullet6 => '**Chess:** A real game of chess, at your own pace.';

  @override
  String get manual_gamesListBullet7 => '**Pool:** 8-ball, one shot at a time.';

  @override
  String get manual_gamesComingSoonContent => 'The other games in Games are marked Coming soon. They can\'t be started yet.';

  @override
  String get manual_gamesHubTitle => 'Finding a game';

  @override
  String get manual_gamesHubSubtitle => 'Games, and a page for each game';

  @override
  String get manual_gamesOpenHubTitle => 'Games and In play';

  @override
  String get manual_gamesOpenHubContent => 'The games button in your chat opens Games. In play lists the games you and your partner have in progress. Where the app knows whose move it is, a row says Your turn, or Waiting for followed by your partner\'s name (Waiting for your partner when the name isn\'t known); where it can\'t tell, the row just names the game.';

  @override
  String get manual_gamesPageTitle => 'A page for each game';

  @override
  String get manual_gamesPageContent => 'Each game has its own page with one button that says what you can do now: Play, Join, Your turn, Waiting for followed by your partner\'s name (Waiting for your partner when the name isn\'t known), or Play again. When the app can\'t tell whose move it is, the button says Open game. Under it are the game\'s rows — such as its tones, your own questions and Past games — and \"?\" explains how to play.';

  @override
  String get manual_gamesPlayInvitesTitle => 'Play sends the invitation';

  @override
  String get manual_gamesPlayInvitesContent => 'Play makes the invitation, and a card for the game appears in your chat. Tapping the card opens that game.';

  @override
  String get manual_gamesSettingsTitle => 'The gear';

  @override
  String get manual_gamesSettingsContent => 'The gear on a game\'s screens holds Sound effects and Vibration. They\'re kept on this phone and apply to every game.';

  @override
  String get manual_gamesLeavingTitle => 'Leaving a game';

  @override
  String get manual_gamesLeavingSubtitle => 'What it does differs by game';

  @override
  String get manual_gamesLeaveByGameTitle => 'The way out, game by game';

  @override
  String get manual_gamesLeaveByGameContent => 'What leaving does differs by game, and each game\'s own topic says more. In the gear\'s settings:';

  @override
  String get manual_gamesLeaveByGameBullet1 => '**This or That:** there\'s no Leave row in the settings. The game waits for you, with any pick you\'ve made saved.';

  @override
  String get manual_gamesLeaveByGameBullet2 => '**Truth or Dare:** Leave game asks first, then ends the game for you and your partner.';

  @override
  String get manual_gamesLeaveByGameBullet3 => '**36 Questions:** End journey asks first, then ends the journey for you and your partner.';

  @override
  String get manual_gamesLeaveByGameBullet4 => '**Word Hunt:** during your hunt, Stop looking ends only your own looking. Before anyone has started, End this hunt asks first, then ends the hunt for you and your partner.';

  @override
  String get manual_gamesLeaveByGameBullet5 => '**Snakes and Ladders:** End this game asks first, then ends the game for you and your partner.';

  @override
  String get manual_gamesLeaveByGameBullet6 => '**Chess:** until you have each made your first move, End game asks first, then ends the game with no result. After that, Resign asks first, then ends the game and your partner wins.';

  @override
  String get manual_gamesLeaveByGameBullet7 => '**Pool:** until two shots have been taken, End game asks first, then ends the game with no result. After that, Resign asks first, then ends the game and your partner wins.';

  @override
  String get manual_gamesPausingTitle => 'Coming back to a game';

  @override
  String get manual_gamesPausingSubtitle => 'Life happens — your game waits for you';

  @override
  String get manual_gamesResumeTitle => 'Where it stands now';

  @override
  String get manual_gamesResumeContent => 'If you close the app mid-game, opening the game again reads it afresh and shows where it stands now, including any move your partner made meanwhile.';

  @override
  String get manual_gamesHistoryTitle => 'Looking back';

  @override
  String get manual_gamesHistoryContent => 'Finished games are listed under Past games on the pages of This or That, Truth or Dare, Word Hunt, Snakes and Ladders, Chess and Pool. In 36 Questions, Your journey and each chapter\'s answers hold what you wrote.';

  @override
  String get manual_gamesNotificationsTitle => 'Notifications';

  @override
  String get manual_gamesNotificationsSubtitle => 'A short note when a game needs you';

  @override
  String get manual_gamesPushWhenTitle => 'When you hear from a game';

  @override
  String get manual_gamesPushWhenContent => 'Attune sends you a notification:';

  @override
  String get manual_gamesPushWhenBullet1 => 'When it becomes your move: \"Your move\" and \"A game is waiting for you.\"';

  @override
  String get manual_gamesPushWhenBullet2 => 'When your partner invites you: \"A game is waiting\".';

  @override
  String get manual_gamesPushWhenBullet3 => 'When your partner joins a game you started: \"Game started\" and \"Your partner has joined.\" In Snakes and Ladders whoever joins rolls first, so you hear \"Your move\" after their roll instead.';

  @override
  String get manual_gamesPushWhenBullet4 => 'When your partner finishes a game: \"Game finished\".';

  @override
  String get manual_gamesPushWhenBullet5 => 'In This or That, when your partner sends you a reminder: \"Your move\" and \"A game is waiting for you.\"';

  @override
  String get manual_gamesPushTimingTitle => 'About a minute later';

  @override
  String get manual_gamesPushTimingContent => 'A move\'s notification comes about a minute after the move, and not at all if you\'ve played in the meantime. A finished game\'s is not sent if you\'ve already seen how it ended. None is sent when a game is left, declined or runs out. Between 10 pm and 8 am your time, a game\'s notification waits until 8 am, unless the game is being played right now.';

  @override
  String get manual_gamesPushPrivateContent => 'A game\'s notification never names the game, so anyone who sees your lock screen can\'t tell what you\'re playing. It says one short line: that a game is waiting, that it\'s your move, that your partner has joined, or that the game has finished. It never says what anyone answered, picked or rolled. Inside Attune, the game\'s name shows as usual.';

  @override
  String get manual_gamesPushTapTitle => 'Tapping a notification';

  @override
  String get manual_gamesPushTapContent => 'Tapping a game\'s notification opens that game, even when Attune was closed. If that game can\'t be opened, Games opens instead.';

  @override
  String get manual_gamesPushOffContent => 'To stop them, switch off Enable Push Notifications in Settings → Notifications. That stops every push from Attune, not only the games\'.';

  @override
  String get manual_faqGamesScoreQuestion => 'Do Games keep score or rank us?';

  @override
  String get manual_faqGamesScoreAnswer => 'No. Games are about connection, not competition or scoring you against other couples. Matches are just a fun way to notice where you align — there\'s no leaderboard or grade attached.';

  @override
  String get manual_faqGamesComingSoonQuestion => 'Why can\'t I start some of the games?';

  @override
  String get manual_faqGamesComingSoonAnswer => 'Those are marked Coming soon. For now you can play This or That, Truth or Dare, 36 Questions, Word Hunt, Snakes and Ladders, Chess and Pool.';

  @override
  String get manual_faqGamesSeePartnerFirstQuestion => 'Can I see my partner\'s answer before I submit mine?';

  @override
  String get manual_faqGamesSeePartnerFirstAnswer => 'No. In This or That and 36 Questions, answers stay hidden from each other until you\'ve both answered. That\'s intentional, so your answer is genuinely yours and not influenced by seeing theirs first.';

  @override
  String get manual_faqGamesLeftMidGameQuestion => 'What happens if I close the app in the middle of a game?';

  @override
  String get manual_faqGamesLeftMidGameAnswer => 'Your game is kept. Opening the game again shows where it stands now, including any move your partner made meanwhile.';

  @override
  String get manual_faqGamesPushDelayQuestion => 'Why does a \"Your move\" notification come a minute after the move?';

  @override
  String get manual_faqGamesPushDelayAnswer => 'Attune waits about a minute, and sends nothing if you\'ve played in the meantime, so you aren\'t notified about a game you\'re already playing.';

  @override
  String get manual_faqGamesPushLockScreenQuestion => 'Can someone who sees my lock screen read our game?';

  @override
  String get manual_faqGamesPushLockScreenAnswer => 'No. A game\'s notification says only the game\'s name and that it\'s your move, that your partner has joined, or that the game has finished. It never shows what anyone answered, picked or rolled, or the game\'s tone.';

  @override
  String get manual_hardMomentTitle => 'In a hard moment';

  @override
  String get manual_hardMomentSubtitle => 'A pause, a repair, an apology or a gentler start — in your own words';

  @override
  String get manual_hardMomentWhatTitle => 'What this is';

  @override
  String get manual_hardMomentWhatSubtitle => 'Four small tools for when things get heated';

  @override
  String get manual_hardMomentWhereTitle => 'Where to find it';

  @override
  String get manual_hardMomentWhereContent => 'In Chat, tap the heart at the top and choose \"In a hard moment\". You get four tools: Take a pause, Repair, Help me apologise and Start a conversation. You can also long-press the send button to open Repair straight away.';

  @override
  String get manual_hardMomentNeverSendsContent => 'Nothing here sends on its own. Repair, apology and conversation tools only fill in your message box — you can change every word, or not send it at all. Take a pause sends one fixed message, and only when you tap Send.';

  @override
  String get manual_hardMomentPauseTitle => 'Take a pause';

  @override
  String get manual_hardMomentPauseSubtitle => 'Step back, with a time to come back';

  @override
  String get manual_hardMomentPauseHowTitle => 'A message that names your return';

  @override
  String get manual_hardMomentPauseHowContent => 'Choose one of three short messages and tap Send. Each one says you are stepping back for a set time and that you will come back — for example: \"I\'m getting flooded. I\'m stepping back for 30 minutes, not away from you. I\'ll come back.\" It arrives as an ordinary message.';

  @override
  String get manual_hardMomentPauseTimerTitle => 'A timer only you can see';

  @override
  String get manual_hardMomentPauseTimerContent => 'A small card above your message box counts down your break, with a reminder to do something calming. When the time is up it says \"Time to check back in\" and offers Start a conversation. Your partner never sees a timer.';

  @override
  String get manual_hardMomentPauseReplyTitle => 'One optional reply';

  @override
  String get manual_hardMomentPauseReplyContent => 'Your partner may see a one-tap reply under your pause: \"Okay. I\'ll be here.\" It is offered once, for up to an hour, and only until they write anything else. They never have to use it.';

  @override
  String get manual_hardMomentPauseResearchContent => 'A break of twenty minutes or more, with a stated return, lets the body settle after a heated moment. Saying when you\'ll be back is what keeps a pause from feeling like walking away.';

  @override
  String get manual_hardMomentRepairTitle => 'Repair';

  @override
  String get manual_hardMomentRepairSubtitle => 'A short line to soften things';

  @override
  String get manual_hardMomentRepairListTitle => 'Six phrases to start from';

  @override
  String get manual_hardMomentRepairListContent => 'Tap one and it is added to your message:';

  @override
  String get manual_hardMomentRepairListBullet1 => 'Can we start over?';

  @override
  String get manual_hardMomentRepairListBullet2 => 'I see my part in this.';

  @override
  String get manual_hardMomentRepairListBullet3 => 'That came out wrong.';

  @override
  String get manual_hardMomentRepairListBullet4 => 'I\'m on your side, even now.';

  @override
  String get manual_hardMomentRepairListBullet5 => 'Can we slow down?';

  @override
  String get manual_hardMomentRepairListBullet6 => 'I need a minute, then I\'m back.';

  @override
  String get manual_hardMomentApologyTitle => 'Help me apologise';

  @override
  String get manual_hardMomentApologySubtitle => 'In your own words';

  @override
  String get manual_hardMomentApologyFieldsTitle => 'Four short prompts';

  @override
  String get manual_hardMomentApologyFieldsContent => 'Fill in as many as you like; the first is the only one you need:';

  @override
  String get manual_hardMomentApologyFieldsBullet1 => '**What I did**';

  @override
  String get manual_hardMomentApologyFieldsBullet2 => '**What it cost you**';

  @override
  String get manual_hardMomentApologyFieldsBullet3 => '**What I\'ll do to repair it**';

  @override
  String get manual_hardMomentApologyFieldsBullet4 => '**One thing I\'ll do differently**';

  @override
  String get manual_hardMomentApologyActionContent => 'A promise isn\'t a repair; an action is. The apology never asks for forgiveness, and your partner is never asked to accept it — there is no \"forgiven\" button and no record that you apologised.';

  @override
  String get manual_hardMomentStartTitle => 'Start a conversation';

  @override
  String get manual_hardMomentStartSubtitle => 'What happened, how it felt, what you need';

  @override
  String get manual_hardMomentStartHowTitle => 'A gentler first sentence';

  @override
  String get manual_hardMomentStartHowContent => 'Write what happened (\"When…\") and how it felt (\"I feel…\"). Then, if you like, pick a need and say what you\'re asking for. The app joins them into one sentence for your message box.';

  @override
  String get manual_hardMomentStartTipContent => 'Describe what happened, not who they are. \"When plans change at the last minute, I feel unsettled\" opens a conversation; \"You always ruin plans\" closes one.';

  @override
  String get manual_hardMomentNeverTitle => 'What never happens';

  @override
  String get manual_hardMomentNeverSubtitle => 'No counts, no records, no scoreboard';

  @override
  String get manual_hardMomentNeverListBullet1 => 'Nothing counts how often either of you paused, repaired or apologised.';

  @override
  String get manual_hardMomentNeverListBullet2 => 'Your partner is never told which tool you used.';

  @override
  String get manual_hardMomentNeverListBullet3 => 'A pause and its reply are never read by Attune\'s AI and never affect Pulse.';

  @override
  String get manual_hardMomentNeverListBullet4 => 'No tool appears on its own or nudges you to use it.';

  @override
  String get manual_hardMomentOutsideContent => 'If a disagreement keeps coming back, or you feel unsafe, the menu (⋮) in each tool opens \"A trained outside perspective\", and from there \"Find support\" lists helplines near you. Safety resources is also in Settings, any time.';

  @override
  String get manual_faqHardMomentWhatQuestion => 'What counts as a hard moment?';

  @override
  String get manual_faqHardMomentWhatAnswer => 'Any time a conversation between you starts to hurt more than it helps. You might notice you are typing faster, reading their message for what is wrong with it, wanting to win rather than understand, or going quiet because anything you say will come out sharp. It can be a big disagreement or a small one that landed badly on a long day.\n\nEvery couple has these moments. They are not a sign that something is wrong with you or your relationship. What matters most is what you do next, and these tools are there to help with that next step.\n\nThey are made for ordinary disagreements between two people who both feel safe. If you are ever afraid of your partner, see \"What if I feel unsafe?\" below.';

  @override
  String get manual_faqHardMomentPauseWhenQuestion => 'When is it time to take a pause?';

  @override
  String get manual_faqHardMomentPauseWhenAnswer => 'When you can feel that you are too upset to listen. Your heart is racing, your thoughts are running ahead, or you are about to send something you would not say if you were calm. That is often called being flooded, and nobody can listen well while it lasts.\n\nFor example: a conversation about money is turning into a quick back-and-forth, and you notice you are rereading their last message to find the next thing to answer. You could send:\n\n\"I\'m getting flooded. I\'m stepping back for 30 minutes, not away from you. I\'ll come back.\"\n\nThen do something that calms you, rather than going over the argument in your head. When your timer ends, come back, even if it is only to say you are ready to talk again. Coming back when you said you would is what makes a pause feel safe for your partner rather than like being left.';

  @override
  String get manual_faqHardMomentRepairUseQuestion => 'How might I use the repair phrases?';

  @override
  String get manual_faqHardMomentRepairUseAnswer => 'A repair is a small move that turns a conversation back toward each other. It works best early and kept short, and you can add your own words after it. Some examples:\n\n• You snapped about the dishes and it sounded harsher than you meant: \"That came out wrong.\" Then say what you did mean.\n• You are both repeating the same points and getting nowhere: \"Can we start over?\"\n• You realise they have a point: \"I see my part in this.\" Then name the part, in a sentence.\n• They seem hurt or have gone quiet after you disagreed: \"I\'m on your side, even now.\"\n• Messages are flying faster than either of you can think: \"Can we slow down?\"\n• You need a moment, but not a full break: \"I need a minute, then I\'m back.\"\n\nA repair does not always land the first time, and that is all right. Trying again a little later still counts.';

  @override
  String get manual_faqHardMomentApologyExampleQuestion => 'What does a good apology sound like?';

  @override
  String get manual_faqHardMomentApologyExampleAnswer => 'It names what you did, shows you understand what it cost them, and says what you will actually do. It does not explain the hurt away or ask for anything back.\n\nFor example, you forgot to pick your partner up from the station. In Help me apologise you might write that you forgot to pick them up, that they waited in the cold and felt like an afterthought, what you will do to put it right, and what you will do differently. Your message box would then read:\n\n\"I\'m sorry I forgot to pick you up from the station. I know that you waited in the cold for forty minutes and felt like an afterthought. To make it right, I\'ll set a reminder for every Thursday. Next time, I\'ll check the calendar before I say yes to anything else.\"\n\nTry to leave out \"but\" and \"if you felt\", which tend to undo an apology. And give your partner time: they may need a while before they are ready to answer.';

  @override
  String get manual_faqHardMomentStartExampleQuestion => 'How do I bring something up without starting a fight?';

  @override
  String get manual_faqHardMomentStartExampleAnswer => 'Start with what happened and how it felt, rather than with what is wrong with them. The first sentence often sets the tone for the whole conversation.\n\nFor example, weekend plans keep getting made before the two of you have talked. In Start a conversation you might write what happens, how you feel, choose a need, and say what you are asking for. Your message box would then read:\n\n\"When weekend plans get made before we\'ve talked, I feel left out. I need things to feel fair. Would you check with me before saying yes?\"\n\nCompare that with \"You never ask me about anything.\" Both are about the same thing, but the first invites your partner in, while the second asks them to defend themselves. It also helps to choose a time when you are both calm, rather than in the middle of the moment itself.';

  @override
  String get manual_faqHardMomentNotLandingQuestion => 'What if my partner doesn\'t respond the way I hoped?';

  @override
  String get manual_faqHardMomentNotLandingAnswer => 'These tools can help you say things more kindly, but they cannot decide how your partner feels or replies. They may need time, they may still be upset, or they may see things differently, and none of that means you used the tools wrongly.\n\nYou can give them space, take a pause yourself, or come back to it later. If the same disagreement keeps coming back however you approach it, talking with someone trained to help couples can make a real difference. You will find \"A trained outside perspective\" in the menu (⋮) of each tool.';

  @override
  String get manual_faqHardMomentUnsafeQuestion => 'What if I feel unsafe?';

  @override
  String get manual_faqHardMomentUnsafeAnswer => 'These tools are for disagreements where you both feel safe. If you are afraid of your partner, or if a conversation involves threats, control, or anyone being hurt, please do not use them to smooth things over. It is never your job to repair harm that someone else is doing to you.\n\nYour safety comes first. Open the menu (⋮) in any tool, choose \"A trained outside perspective\", then \"Find support\" for helplines near you. Safety resources is also in Settings, any time. If you are in danger right now, call your local emergency number.';

  @override
  String get manual_faqHardMomentPartnerQuestion => 'Does my partner see that I used one of these tools?';

  @override
  String get manual_faqHardMomentPartnerAnswer => 'Only what you choose to send. A pause arrives as an ordinary message; anything from Repair, Help me apologise or Start a conversation is just text in your message, which you can edit or delete before sending. No label, count or notification says a tool was used.';

  @override
  String get manual_faqHardMomentReplyMissingQuestion => 'Why don\'t I see \"Okay. I\'ll be here.\" under my partner\'s pause?';

  @override
  String get manual_faqHardMomentReplyMissingAnswer => 'The reply is offered for an hour after the pause, and only until you write something else. After that it disappears — you can always reply in your own words.';

  @override
  String get manual_faqHardMomentTimerQuestion => 'Can I end my pause early?';

  @override
  String get manual_faqHardMomentTimerAnswer => 'Yes. Tap \"End now\" on the card above your message box. The timer lives only on your phone, so nobody else sees it start or stop.';

  @override
  String get manual_faqHardMomentEditQuestion => 'Can I edit a pause after sending it?';

  @override
  String get manual_faqHardMomentEditAnswer => 'No — pause messages and their reply can\'t be edited, so they always say exactly what was chosen. You can delete one, like any message.';

  @override
  String get manual_healingTitle => 'Healing Mode';

  @override
  String get manual_healingSubtitle => 'A private, self-paced journey after a relationship ends';

  @override
  String get manual_healingWhatItIsTitle => 'What Healing Mode is';

  @override
  String get manual_healingWhatItIsSubtitle => 'Not therapy — a private way to make sense of things';

  @override
  String get manual_healingPurposeTitle => 'A private journey, at your own pace';

  @override
  String get manual_healingPurposeContent => 'Healing Mode helps you make meaning from a relationship that\'s ended — noticing your own patterns, reflecting honestly, and deciding for yourself whether and when you feel ready to date again. It\'s entirely private: your former partner is never notified that you\'ve started it, how far you\'ve gotten, or what you\'ve written.';

  @override
  String get manual_healingNotTherapyContent => 'Healing Mode is not therapy, treatment, or a clinical diagnosis. It doesn\'t tell you who was right, assign blame, or guess at what your former partner was thinking or feeling.';

  @override
  String get manual_healingWhoTitle => 'Available even without a past Attune relationship';

  @override
  String get manual_healingWhoContent => 'If you\'re processing a recent breakup that didn\'t happen on Attune, you can still start a journey using a self-reported date. And if you\'re not coming out of a relationship at all, you can take a shorter readiness-only journey instead — it\'s never labeled as \"healing\" and skips anything that assumes a past relationship.';

  @override
  String get manual_healingStagesTitle => 'The five stages';

  @override
  String get manual_healingStagesSubtitle => 'Sequential, but always at your own pace';

  @override
  String get manual_healingStageListBullet1 => '**1. Reflection:** Three optional private journal prompts — nothing is required, and you can leave any of them blank.';

  @override
  String get manual_healingStageListBullet2 => '**2. Relationship reflection:** One grounded, non-blaming observation drawn from your own answers — shown only when there\'s genuinely enough to say something meaningful.';

  @override
  String get manual_healingStageListBullet3 => '**3. Pattern awareness:** A look at your own quiz-based tendencies, clearly labeled as self-report, never presented as a fixed diagnosis.';

  @override
  String get manual_healingStageListBullet4 => '**4. Personal pattern portrait:** A short, tentative synthesis focused entirely on you — never your former partner.';

  @override
  String get manual_healingStageListBullet5 => '**5. Readiness check-in:** A short set of self-report questions reflecting how you feel today, not a test you can pass or fail.';

  @override
  String get manual_healingPauseContent => 'You can pause and come back to any stage whenever you\'re ready — there\'s no penalty or time pressure for taking a break.';

  @override
  String get manual_healingPrivacyTitle => 'What stays private';

  @override
  String get manual_healingPrivacySubtitle => 'Strict boundaries, by design';

  @override
  String get manual_healingBoundariesTitle => 'Only your own data, ever';

  @override
  String get manual_healingBoundariesContent => 'Healing Mode only ever draws on things that belong to you: your own reflections, your own quiz results, and neutral, de-identified patterns — never your former partner\'s private messages, journal entries, or profile. Nothing here ever enables contact with a former partner, and an ended chat stays exactly as read-only as it already was.';

  @override
  String get manual_healingSafetyResourcesContent => 'Safety resources and the quick-exit gesture remain available on every screen throughout Healing Mode, exactly like everywhere else in the app.';

  @override
  String get manual_healingSupportFirstTitle => 'When a reflection sounds very hard';

  @override
  String get manual_healingSupportFirstContent => 'If what you write in your reflection sounds like you may be going through something very hard, Attune doesn\'t write a relationship reflection or a portrait from it. It shows you a way to reach support instead. Only you see it, and nothing about it is kept. \"Need support now?\" is always at the end of your reflection.';

  @override
  String get manual_healingAndDatingTitle => 'Healing and Dating';

  @override
  String get manual_healingAndDatingSubtitle => 'Healing is there for you; it never decides when you can date';

  @override
  String get manual_healingNeverDecidesTitle => 'Healing never decides when you can date';

  @override
  String get manual_healingNeverDecidesContent => 'Healing is there to help, at your own pace, and it\'s never required. Finishing the journey, or your readiness check-in, doesn\'t decide when you can date, and nothing from Healing is used to introduce you to anyone.';

  @override
  String get manual_healingScoreNotVerdictContent => 'Your readiness score reflects how you answered today — it\'s not a permanent verdict on you, and it can change as you do.';

  @override
  String get manual_faqHealingPartnerNotifiedQuestion => 'Will my former partner know I\'m using Healing Mode?';

  @override
  String get manual_faqHealingPartnerNotifiedAnswer => 'No, never. Your former partner is never told that you\'ve started a journey, how far along you are, what you\'ve written, or your readiness score.';

  @override
  String get manual_faqHealingNoAttuneRelationshipQuestion => 'Can I use Healing Mode for a breakup that didn\'t happen on Attune?';

  @override
  String get manual_faqHealingNoAttuneRelationshipAnswer => 'Yes. You can self-report the date of a recent breakup and start a journey — some stages will rely on your own reflection rather than couple-based evidence, since there\'s no Attune relationship data to draw from.';

  @override
  String get manual_faqHealingNeverPartneredQuestion => 'I\'ve never had a relationship on Attune — can I still use this?';

  @override
  String get manual_faqHealingNeverPartneredAnswer => 'Yes, through the readiness-only journey. It\'s a shorter path that skips anything assuming a past relationship, and it\'s never labeled as \"healing\" since there\'s nothing to heal from.';

  @override
  String get manual_faqHealingDiagnosisQuestion => 'Does Healing Mode diagnose me or my relationship?';

  @override
  String get manual_faqHealingDiagnosisAnswer => 'No. It never uses clinical labels, never assigns blame, and never claims to know what your former partner was thinking or feeling. It offers tentative, evidence-grounded observations about you, always with room for you to disagree.';

  @override
  String get manual_faqHealingSkipQuestion => 'What if I don\'t want to answer some of the prompts?';

  @override
  String get manual_faqHealingSkipAnswer => 'That\'s completely fine. Reflection prompts are optional, and you can complete a stage with empty answers after confirming. Nothing is required to move forward.';

  @override
  String get manual_faqHealingAndDatingQuestion => 'Does finishing the journey decide when I can date?';

  @override
  String get manual_faqHealingAndDatingAnswer => 'No. Healing never decides that, and nothing from it is used to introduce you. Dating has its own steps and its own consent, and nothing happens automatically.';

  @override
  String get manual_howYouUseAttuneTitle => 'How you use Attune';

  @override
  String get manual_howYouUseAttuneSubtitle => 'With your partner, meeting someone, or just for you, and how to change it';

  @override
  String get manual_howPathsTitle => 'Three ways to use Attune';

  @override
  String get manual_howPathsSubtitle => 'Choose one; change it any time';

  @override
  String get manual_howPathsListTitle => 'The three ways';

  @override
  String get manual_howPathsListBullet1 => 'With my partner: a private space for the two of you. Your second tab is Chat.';

  @override
  String get manual_howPathsListBullet2 => 'To meet someone: a few introductions a day, only when it\'s mutual. Your second tab is Me, with Dating at the top.';

  @override
  String get manual_howPathsListBullet3 => 'Just for me: a private journal, quizzes and Healing, single or not. Your second tab is Me.';

  @override
  String get manual_howPathsYoursContent => 'Your journal, quizzes and Healing stay yours whichever you choose.';

  @override
  String get manual_howChangeTitle => 'Changing how you use Attune';

  @override
  String get manual_howChangeSubtitle => 'Settings → How you use Attune';

  @override
  String get manual_howChangeWhereTitle => 'Where to change it';

  @override
  String get manual_howChangeWhereContent => 'Go to Settings → How you use Attune and choose another way. Nobody is told when you change it.';

  @override
  String get manual_howChangeSharedTitle => 'If you share a space with a partner';

  @override
  String get manual_howChangeSharedContent => 'To use Attune another way, pause or end your shared space first. Pausing keeps it, read-only, for up to 30 days.';

  @override
  String get manual_howChangeInviteTitle => 'If your invite is still waiting';

  @override
  String get manual_howChangeInviteContent => 'Changing to another way cancels your invite: the code stops working, and nobody is told.';

  @override
  String get manual_howChangeDatingTitle => 'Dating and a partner';

  @override
  String get manual_howChangeDatingContent => 'Inviting a partner pauses Dating: your introductions stop and your Dating profile is hidden. Nobody is told.';

  @override
  String get manual_howReminderTitle => 'A reminder to write';

  @override
  String get manual_howReminderSubtitle => 'Only if you set one';

  @override
  String get manual_howReminderSetTitle => 'Setting it';

  @override
  String get manual_howReminderSetContent => 'In Your space, or Settings → Notifications, tap \"Remind me to write\", switch on \"Remind me\", and choose one or more days and a time from 8:00 AM to 9:59 PM. Each change is saved as you make it. The notification just says \"A few quiet minutes for you, if you\'d like.\"';

  @override
  String get manual_faqHowToldQuestion => 'Is anyone told when I change how I use Attune?';

  @override
  String get manual_faqHowToldAnswer => 'No. Nobody is told, not a partner, not a match, not anyone who invited you.';

  @override
  String get manual_loveLanguageQuizTitle => 'What feels loving';

  @override
  String get manual_loveLanguageQuizSubtitle => 'What feels loving to you right now';

  @override
  String get manual_loveLangWhatItIsTitle => 'What it is';

  @override
  String get manual_loveLangWhatItIsSubtitle => 'Self-awareness, not a matching test';

  @override
  String get manual_loveLangIntroTitle => 'Five ratings, under a minute';

  @override
  String get manual_loveLangIntroContent => 'Rate five ways of feeling cared for (words, time together, help, touch and small gifts) as not really, a little or a lot. You can add the moments they matter most, like when you\'re stressed or celebrating.';

  @override
  String get manual_loveLangFrameworkContent => 'Based on a popular framework, not a science. There\'s no type and no \"your love language is\"; what feels loving changes with the week you\'re having.';

  @override
  String get manual_loveLangNotCompatibilityContent => 'It\'s never used to score compatibility or in your monthly readout. Research hasn\'t found that \"matching\" predicts anything about a relationship, so Attune never treats it that way.';

  @override
  String get manual_faqLoveLangMatchingQuestion => 'Does it matter if ours are different?';

  @override
  String get manual_faqLoveLangMatchingAnswer => 'No. Different answers are just useful to know; Attune never suggests a difference is a problem.';

  @override
  String get manual_faqLoveLangCompatibilityQuestion => 'Is this used anywhere as a compatibility score?';

  @override
  String get manual_faqLoveLangCompatibilityAnswer => 'No, never. It\'s for you, and it isn\'t read by the monthly readout or any matching.';

  @override
  String get manual_faqLoveLangRetakeQuestion => 'Can I change my answers?';

  @override
  String get manual_faqLoveLangRetakeAnswer => 'Yes, any time. If you shared them, your partner sees the newest version.';

  @override
  String get manual_faqLoveLangShareQuestion => 'Is it shared with my partner automatically?';

  @override
  String get manual_faqLoveLangShareAnswer => 'No. It\'s private unless you choose to share it.';

  @override
  String get manual_opinionsTitle => 'Opinions';

  @override
  String get manual_opinionsSubtitle => 'Anonymous, honest thoughts from people navigating the same things';

  @override
  String get manual_opinionsWhatItIsTitle => 'What it is';

  @override
  String get manual_opinionsWhatItIsSubtitle => 'A public, text-only feed — fully anonymous';

  @override
  String get manual_opinionsIntroTitle => 'Say what you actually think, anonymously';

  @override
  String get manual_opinionsIntroContent => 'Opinions is a public, text-only feed where you can share honest thoughts about relationships, dating, and everything in between — completely anonymously. No name, no photo, no username appears anywhere.';

  @override
  String get manual_opinionsStatusOnlyTitle => 'The only identity shown';

  @override
  String get manual_opinionsStatusOnlyContent => 'Every post shows just your relationship status (like \"Single\" or \"Taken\") and how long ago it was posted — nothing else that could identify you. If you change your status later, your older posts still show the status you had when you wrote them.';

  @override
  String get manual_opinionsInternalOnlyContent => 'Your account is still linked to your posts internally, purely for moderation and spam prevention — but this link is never exposed to other users, in any screen or any way.';

  @override
  String get manual_opinionsFeedTitle => 'The feed';

  @override
  String get manual_opinionsFeedSubtitle => 'Following and Discover';

  @override
  String get manual_opinionsFollowingTabTitle => 'Following';

  @override
  String get manual_opinionsFollowingTabContent => 'Shows posts from the anonymous accounts you\'ve chosen to follow, newest first. It starts empty for new users — head to Discover to find voices you connect with.';

  @override
  String get manual_opinionsDiscoverTabTitle => 'Discover';

  @override
  String get manual_opinionsDiscoverTabContent => 'Shows posts from everyone, with posts from people sharing your relationship status surfaced a bit higher — otherwise ordered by genuine engagement, not by any hidden AI targeting. There\'s no algorithm trying to keep you scrolling; it\'s simple, rule-based ordering.';

  @override
  String get manual_opinionsPostingTitle => 'Posting and interacting';

  @override
  String get manual_opinionsPostingSubtitle => 'Text only, up to 5,000 characters';

  @override
  String get manual_opinionsPostRulesTitle => 'Writing a post';

  @override
  String get manual_opinionsPostRulesContent => 'Posts are text-only — no images, video, or link previews — up to 5,000 characters. You\'ll always be asked to confirm before it goes live.';

  @override
  String get manual_opinionsEditDeleteTitle => 'Editing and deleting';

  @override
  String get manual_opinionsEditDeleteContent => 'You can edit a post within 15 minutes of posting it; after that, it\'s permanently fixed. You can delete any of your own posts at any time, with no time limit.';

  @override
  String get manual_opinionsReactionsTitle => 'Likes, dislikes, and comments';

  @override
  String get manual_opinionsReactionsContent => 'You can like or dislike a post (never both at once), and leave comments up to 5,000 characters. Comments can\'t be edited after posting, only deleted.';

  @override
  String get manual_opinionsNoOwnLikeContent => 'You can\'t like or dislike your own posts — that\'s intentional, not a bug.';

  @override
  String get manual_opinionsSafetyTitle => 'Keeping Opinions safe';

  @override
  String get manual_opinionsSafetyContent => 'Posts, comments and edits can\'t include phone numbers, emails, links or usernames, words that attack people for who they are, or sexual content. If something is held back, you\'ll see why, and your words stay there for you to change. \"Need support now?\" is in compose and in every post and comment menu. If you\'re worried about someone, report it with \"Someone may be at risk\": a person on our team looks at it, and it never hides the post or comment.';

  @override
  String get manual_opinionsFollowingProfilesTitle => 'Following and profiles';

  @override
  String get manual_opinionsFollowingProfilesSubtitle => 'Anonymous-to-anonymous';

  @override
  String get manual_opinionsFollowTitle => 'Following someone';

  @override
  String get manual_opinionsFollowContent => 'You can follow any anonymous account from their post — this simply follows their anonymous identity, never their real one. Tap anywhere on a post card to open their anonymous profile, showing just their status, follower count, and their posts — nothing that could reveal who they really are.';

  @override
  String get manual_faqOpinionsWhoSeesNameQuestion => 'Can anyone see my name or photo on Opinions?';

  @override
  String get manual_faqOpinionsWhoSeesNameAnswer => 'No, never. Opinions is fully anonymous — no name, photo, or username appears anywhere in the feed, comments, or profiles.';

  @override
  String get manual_faqOpinionsIdentifiableQuestion => 'Is there any way someone could figure out who I am from my posts?';

  @override
  String get manual_faqOpinionsIdentifiableAnswer => 'Your posts show only your relationship status and post time — nothing else. Your account is linked internally only for moderation purposes and is never exposed to other users.';

  @override
  String get manual_faqOpinionsEditWindowQuestion => 'Can I edit a post after I\'ve shared it?';

  @override
  String get manual_faqOpinionsEditWindowAnswer => 'Yes, within 15 minutes of posting. After that window, the post is permanently fixed — though you can always delete it entirely, with no time limit.';

  @override
  String get manual_faqOpinionsStatusChangeQuestion => 'If I change my relationship status, do my old posts update too?';

  @override
  String get manual_faqOpinionsStatusChangeAnswer => 'No — each post keeps the status you had at the moment you posted it, so your history stays accurate to how things were at the time.';

  @override
  String get manual_faqOpinionsAlgorithmQuestion => 'Is Discover using AI to target what I see?';

  @override
  String get manual_faqOpinionsAlgorithmAnswer => 'No. Discover uses simple, rule-based ordering — favoring posts from people who share your relationship status and genuine engagement — never AI-driven targeting or hidden personalization.';

  @override
  String get manual_paintBallTitle => 'Paint Ball';

  @override
  String get manual_paintBallSubtitle => 'A playful guessing game about reading your partner';

  @override
  String get manual_paintballWhatItIsTitle => 'What it is';

  @override
  String get manual_paintballWhatItIsSubtitle => 'Fast, light, and a little suspenseful';

  @override
  String get manual_paintballIntroTitle => 'A quick turn-based match';

  @override
  String get manual_paintballIntroContent => 'Paint Ball is a playful prediction game. Each of you starts with 3 lives. On every turn you choose where to hide and where you think your partner hid, then the server reveals whether you read them correctly. It is asynchronous, so you do not need to be online at the same time.';

  @override
  String get manual_paintballToneTitle => 'A playful game by default';

  @override
  String get manual_paintballToneContent => 'Paint Ball defaults to Playful, with Connecting and Romantic available for a warmer ending prompt. Spicy and Intimate are not offered here.';

  @override
  String get manual_paintballPlayingTitle => 'How to play';

  @override
  String get manual_paintballPlayingSubtitle => 'Hide, predict, and learn their pattern';

  @override
  String get manual_paintballFiringTitle => 'Choose two positions';

  @override
  String get manual_paintballFiringContent => 'On your turn, choose one of three shields to hide behind and one of your partner\'s three shields to target. Both choices are submitted together. Your shot hits only when it matches the place your partner chose on their previous turn.';

  @override
  String get manual_paintballLivesTitle => 'Opening move and lives';

  @override
  String get manual_paintballLivesContent => 'The first shot is a free opening because your partner has not hidden yet. After that, a hit removes one life and a miss removes none. The reveal tells you where your partner really was, giving you a clue for your next guess.';

  @override
  String get manual_paintballPenaltyTitle => 'The penalty';

  @override
  String get manual_paintballPenaltySubtitle => 'A fun consequence, never a forced one';

  @override
  String get manual_paintballPenaltyWhatTitle => 'One Truth or Dare prompt';

  @override
  String get manual_paintballPenaltyWhatContent => 'Whoever runs out of lives receives one Truth or Dare prompt drawn from Attune\'s existing prompt system, with the same tone and moderation rules used everywhere else in the app.';

  @override
  String get manual_paintballDeclinableContent => 'You can always decline the penalty with zero consequence — there\'s no punishment, no note, and nothing tracked against you for skipping it. It\'s there for fun, never as pressure.';

  @override
  String get manual_faqPaintballOnlineQuestion => 'Do we both need to be online at the same time to play?';

  @override
  String get manual_faqPaintballOnlineAnswer => 'No — Paint Ball is asynchronous. You take turns whenever it\'s convenient, and you\'ll see the result the next time you check the game, whether or not your partner is currently online.';

  @override
  String get manual_faqPaintballDeclinePenaltyQuestion => 'What happens if I decline the penalty prompt?';

  @override
  String get manual_faqPaintballDeclinePenaltyAnswer => 'Nothing bad — declining is always an option with no consequence attached. The penalty is meant to be a fun moment, not something you\'re forced into.';

  @override
  String get manual_faqPaintballIntimateToneQuestion => 'Can we play Paint Ball at the Spicy or Intimate tone?';

  @override
  String get manual_faqPaintballIntimateToneAnswer => 'No. Paint Ball offers Playful, Connecting, and Romantic. Its final prompt is always optional, but Spicy and Intimate are still kept out of this game.';

  @override
  String get manual_faqPaintballLoseProgressQuestion => 'What happens if I close the app mid-match?';

  @override
  String get manual_faqPaintballLoseProgressAnswer => 'Your progress is safe — lives and turns are tracked on the server, so reopening the app shows you exactly where the match stands.';

  @override
  String get manual_planningTitle => 'Planning';

  @override
  String get manual_planningSubtitle => 'One shared place for trips, lists, money and everything you\'re planning';

  @override
  String get manual_planningWhatTitle => 'What Planning is';

  @override
  String get manual_planningWhatSubtitle => 'Shared between the two of you';

  @override
  String get manual_planningSharedTitle => 'Your couple\'s journal';

  @override
  String get manual_planningSharedContent => 'Planning is shared: either of you can add, change or delete anything in it. It carries the name you chose for your chat.';

  @override
  String get manual_planningTabsTitle => 'Three tabs';

  @override
  String get manual_planningTabsBullet1 => '**Planning:** your to-dos, then your categories and plans, with what you worked on recently.';

  @override
  String get manual_planningTabsBullet2 => '**Calendar:** your Together calendar — dates, rituals, plans and memories.';

  @override
  String get manual_planningTabsBullet3 => '**Map:** where each of you roughly is, and the stories you pinned (when available).';

  @override
  String get manual_planningPlansTitle => 'Categories and plans';

  @override
  String get manual_planningPlansSubtitle => 'Start blank or from an idea';

  @override
  String get manual_planningCategoriesTitle => 'Categories';

  @override
  String get manual_planningCategoriesContent => 'Group your plans into categories like Trips or Home. Create one from scratch or start from an idea, then reorder, hide or rename it from its menu.';

  @override
  String get manual_planningEntriesTitle => 'Plans';

  @override
  String get manual_planningEntriesContent => 'Inside a category, swipe a plan right to delete it (with Undo) or left to pin it. In a plan\'s menu you can mark it done, reopen it, or start the next one.';

  @override
  String get manual_planningNewDotTitle => 'New from your partner';

  @override
  String get manual_planningNewDotContent => 'A dot on a plan means your partner changed it since you last opened it; its category and Recent show one too. Opening the plan clears them.';

  @override
  String get manual_planningPutAwayTitle => 'Put away gently';

  @override
  String get manual_planningPutAwayContent => 'For a plan you no longer want in front of you, choose \"Put away gently\" in its menu. It moves to Done & archived without a sound: no notice to anyone, its countdown reminders stop, and it leaves Recent and the calendar. Reopen it any time.';

  @override
  String get manual_planningTemplateContent => 'Each category can have a template, so every new plan in it starts with the same blocks.';

  @override
  String get manual_planningTemplateQuestionContent => 'Some templates ask one question when you start a plan: Goals asks what you\'re working toward, Trips and Next visit your dates, Events what you\'re celebrating and when, Baby the due date, Diet how often you\'ll cook at home, and Groceries, Wishlist and Home & bills your budget. Your answer fills the plan so it\'s ready to use. Tap Skip to start from the template as it is.';

  @override
  String get manual_planningBlocksTitle => 'Building a plan';

  @override
  String get manual_planningBlocksSubtitle => 'Add the blocks you need';

  @override
  String get manual_planningBlocksListTitle => 'Blocks';

  @override
  String get manual_planningBlocksListContent => 'A plan is made of blocks you add and arrange:';

  @override
  String get manual_planningBlocksListBullet1 => 'Text, Checklist, Table, Photos, Link and Place.';

  @override
  String get manual_planningBlocksListBullet2 => 'Date, Date poll, Countdown and Dual clock.';

  @override
  String get manual_planningBlocksListBullet3 => 'Expenses, Budget and Progress.';

  @override
  String get manual_planningTodosTitle => 'To-dos nobody has taken';

  @override
  String get manual_planningTodosContent => 'A checklist item with no owner, due within a week, shows for each of you under \"Needs you\" in Calendar until someone takes it on.';

  @override
  String get manual_planningPollsTitle => 'Date polls';

  @override
  String get manual_planningPollsContent => 'Offer a few dates and each pick the ones that work. Until you vote, the poll waits for you under \"Needs you\".';

  @override
  String get manual_planningLinksContent => 'A countdown counts to one date and a progress bar tracks one checklist, due by one date. Each says which (\"Counts to\", \"Tracks\", \"By\"); with more than one to choose from, tap it to pick another. Adding or moving blocks never changes it.';

  @override
  String get manual_planningMoneyTitle => 'Money, without a scoreboard';

  @override
  String get manual_planningMoneyContent => 'Expenses can be split, and \"Settle up?\" helps you even out — but Attune never ranks who paid more.';

  @override
  String get manual_planningBudgetTitle => 'Budgets';

  @override
  String get manual_planningBudgetContent => 'A budget counts all of the plan\'s expenses, or just one Expenses block or table — tap \"Counts\" to choose. A new budget follows the plan\'s only expenses or money table by itself, so a plan can have one budget for flights and another for food. Its Breakdown tab shows what it counts as a chart: paid, not yet paid, and what\'s left.';

  @override
  String get manual_planningBillsTitle => 'Bills';

  @override
  String get manual_planningBillsContentOn => 'Give an expense a due date and it shows on the Calendar that day, marked as a bill. In Home & bills a bill repeats every month by itself: mark it paid and it moves on to next month.';

  @override
  String get manual_planningBillsContentOff => 'Give an expense a due date and it shows on the Calendar that day, marked as a bill. \"Start the next one\" carries your bills into a new plan, unpaid, with past due dates moved to the next month.';

  @override
  String get manual_planningTableTotalContent => 'A table with a money column shows its total in a row underneath. With two or more money columns, a total of all of them follows.';

  @override
  String get manual_planningDictationTitle => 'Talk instead of typing';

  @override
  String get manual_planningDictationContent => 'Tap the mic in a plan\'s title, a checklist item, a table cell, an expense or a note, or in the bar above the keyboard while you write, and say what you want to write. Your words appear lighter as you speak, then settle where the cursor is. Tap the mic again, tap Done, or pause, and it stops. Nothing is saved until the plan saves it, just as with typing.';

  @override
  String get manual_planningDictationPrivacyContent => 'Attune doesn\'t record or keep anything you say. Your phone\'s own speech recognition turns it into text, on the phone itself where it can; where it can\'t, your phone may use Apple\'s or Google\'s speech service, as the keyboard\'s own dictation does.';

  @override
  String get manual_planningTodosRemindersTitle => 'To-dos and reminders';

  @override
  String get manual_planningTodosRemindersSubtitle => 'What\'s yours, and a nudge on the day';

  @override
  String get manual_planningTodosViewTitle => 'To-dos';

  @override
  String get manual_planningTodosViewContent => 'Every checklist item with an owner or a due date, from every plan, in one list at the top of Planning. Show yours, everything in your journal, or what\'s overdue, and tick things off right there. Bills with a due date in Home & bills are listed too; tap one to open its plan.';

  @override
  String get manual_planningTodoRemindersTitle => 'A reminder on the day';

  @override
  String get manual_planningTodoRemindersContent => 'On the morning a to-do is due, its owner gets one reminder; with no owner, each of you does. In Home & bills it comes the day before. Several on one day arrive as one. A to-do that goes past its day gets one more reminder within the week.';

  @override
  String get manual_planningGoalNudgesTitle => 'Goal nudges';

  @override
  String get manual_planningGoalNudgesContent => 'Turn on Goal nudges in Settings → Notifications to hear, at most once a week, about a goal that\'s behind its pace.';

  @override
  String get manual_planningTodosTurnsTitle => 'Take turns';

  @override
  String get manual_planningTodosTurnsContent => 'Give a repeating to-do an owner and turn on Take turns in its details. Each time it\'s done it goes to the other of you, and its reminder follows. Undo puts it back. Choose your couple as the owner to stop taking turns.';

  @override
  String get manual_planningTodosTodayUpcomingTitle => 'Today and Upcoming';

  @override
  String get manual_planningTodosTodayUpcomingContent => 'Today shows everything due today, yours and your partner\'s, bills included. Upcoming shows what\'s next, grouped by day. The tab with your couple\'s name shows everything.';

  @override
  String get manual_planningRemindersQuietContent => 'Reminders come in your own morning, and stop while you\'re in a quiet patch. Turn them off any time in Settings → Notifications.';

  @override
  String get manual_planningStartersTitle => 'Starter categories';

  @override
  String get manual_planningStartersSubtitle => 'Fitted to what you shared in About us';

  @override
  String get manual_planningStartersFitTitle => 'Fitted to About us';

  @override
  String get manual_planningStartersFitContent => 'Planning adds categories when it fits what you shared in About us: your relationship, how you live, and whether there are children in your life together. Every couple gets Events, expecting couples get Baby, long-distance couples get Next visit, and couples with children get Family. Home & bills, Groceries and Diet are added unless you\'ve said you live apart, and journals that have them keep them. A category isn\'t added if your journal already has one like it.';

  @override
  String get manual_planningStartersTodosTitle => 'To-dos';

  @override
  String get manual_planningStartersTodosContent => 'Your journal gets a To-dos category. Its template, This week, starts with three to five to-dos picked for where you are, like a wedding budget, the next visit, or the kids\' check-ups. Anything open in a To-dos plan shows in the To-dos list at the top of Planning, even without an owner or a date.';

  @override
  String get manual_planningStartersEventsTitle => 'Events';

  @override
  String get manual_planningStartersEventsContent => 'Events holds your big days: a wedding, a birthday, an anniversary, an engagement, a baby shower, a graduation, a party or something else. When you start one, pick what you\'re celebrating and, if you know it, the day. The plan opens on a cover in that event\'s colour, with a countdown, a budget, the usual costs for that kind of day ready for your amounts, and a list of what to book. A wedding\'s list includes the customary rites for engaged couples. Tap the name on the cover to rename it, or the kind under it to change it.';

  @override
  String get manual_planningStartersChangesTitle => 'When your answers change';

  @override
  String get manual_planningStartersChangesContent => 'A category that newly fits appears the next time you open Planning. Nothing is ever removed, hidden or moved for you. If life changes, Events, Baby, Family and Next visit can be deleted, and they won\'t come back. A template nobody has edited updates to fit; one you\'ve edited stays as you left it.';

  @override
  String get manual_planningStartersIdeasContent => 'Under New category, ideas that fit you are listed first, under Suggested for you. Ideas already in your journal aren\'t shown again.';

  @override
  String get manual_planningItemDetailsTitle => 'Details on an item';

  @override
  String get manual_planningItemDetailsSubtitle => 'Who, when, how often, and a little nudge';

  @override
  String get manual_planningDetailsEditTitle => 'Edit details';

  @override
  String get manual_planningDetailsEditContent => 'Open a checklist item or a to-do and choose Edit details. Add a quantity and unit, star it as Important (it moves to the top of its section), pick its section, and say who\'s on it: you, your partner, or the two of you. Give it a due date, a repeat (every day, week, month or chosen days), a few steps (up to 20) and notes. The details come in groups (The item, Where it goes, Who\'s on it, When, Steps and Notes), each with a line saying how it works.';

  @override
  String get manual_planningDetailsSeenTitle => 'What a row shows';

  @override
  String get manual_planningDetailsSeenContent => 'A row shows who ticked it and when, how many steps are done (1/3), and small marks for notes and repeats.';

  @override
  String get manual_planningAskTitle => 'Ask your partner';

  @override
  String get manual_planningAskContent => 'Choose Ask on an item to hand it to your partner. They can Accept it, or Hand it back with a note if they like.';

  @override
  String get manual_planningHeartsTitle => 'Send a heart';

  @override
  String get manual_planningHeartsContent => 'When your partner ticks something off, send a heart. It\'s just a small thank-you; nothing is counted.';

  @override
  String get manual_planningItemRemindersTitle => 'Reminders';

  @override
  String get manual_planningItemRemindersContent => 'Choose the morning of the day, a time on the day, or a time the day before, or no reminder. When a reminder arrives, tap it to be reminded again in an hour or tomorrow morning.';

  @override
  String get manual_planningActivitySwitchTitle => 'Hear when your partner changes a plan';

  @override
  String get manual_planningActivitySwitchContent => 'In a plan\'s menu, turn on \"Tell me when your partner changes this plan\". You\'ll hear about it at most once every three hours, with changes gathered together.';

  @override
  String get manual_planningReorderTitle => 'Put things in order';

  @override
  String get manual_planningReorderContent => 'Press and drag an item to move it. With a screen reader, use Move up and Move down.';

  @override
  String get manual_planningOfflineConflictTitle => 'If you both changed the same item';

  @override
  String get manual_planningOfflineConflictContent => 'Edits, deletes, moves and expense lines you make offline are kept and sent later. If your partner changed the same item meanwhile, you choose Keep mine or Use theirs.';

  @override
  String get manual_planningWishlistTitle => 'Wishlist and gifts';

  @override
  String get manual_planningWishlistSubtitle => 'What you would love, and the surprises you plan';

  @override
  String get manual_planningWishAddTitle => 'Add your wishes';

  @override
  String get manual_planningWishAddContent => 'In a Wishlist, choose Add a wish. Give it a name, and if you like a link, a price, a size or colour, and a star for Most wanted. A link shows a small picture of the item. Things you listed together sit under Ours — to sort until one of you moves them to your own wishes or your partner\'s.';

  @override
  String get manual_planningWishSecretTitle => 'Getting a gift stays a surprise';

  @override
  String get manual_planningWishSecretContent => 'On your partner\'s wishes, choose I\'ll get this. They never see who is getting what, or that anyone is. When you have given it, choose Mark as given and it shows to them as received. If they remove a wish you were getting, it moves into your Ideas and you get a short note.';

  @override
  String get manual_planningWishIdeasTitle => 'Your private ideas';

  @override
  String get manual_planningWishIdeasContent => 'Ideas for your partner are only for you: they never see them. A budget can follow a Wishlist; it then counts only your own gifts and ideas, so each of you sees your own.';

  @override
  String get manual_planningWishGotTitle => 'When you get it yourself';

  @override
  String get manual_planningWishGotContent => 'Bought one of your own wishes? Choose I got it. It moves to the bottom as Got it, and your partner sees you got it, so nobody buys it twice. If they were getting it, only they are told, with a short note. Changed your mind? Choose Not yet in the wish\'s menu. On things you listed together, either of you can choose We got it.';

  @override
  String get manual_planningGroceriesTitle => 'Groceries';

  @override
  String get manual_planningGroceriesSubtitle => 'One shared shopping list, sorted by aisle';

  @override
  String get manual_planningGroceriesPricesTitle => 'Prices and the Estimated total';

  @override
  String get manual_planningGroceriesPricesContent => 'Tap an item to add how many and a price each (or per kilo, per pack). The list shows an Estimated total of what is still to buy. A budget can follow the list and count that estimate.';

  @override
  String get manual_planningGroceriesAislesTitle => 'Aisles sort themselves';

  @override
  String get manual_planningGroceriesAislesContent => 'New items go under the aisle they belong to, like Produce or Dairy. If one lands in the wrong aisle, move it or pick its aisle in the item details. The plan remembers, so next time it goes where you put it.';

  @override
  String get manual_planningGroceriesAgainTitle => 'Bought before';

  @override
  String get manual_planningGroceriesAgainContent => 'Ticked items gather under Bought before. Choose Add again to put one back on the list, with its amount and price.';

  @override
  String get manual_planningGroceriesShopTitle => 'I\'m at the shop';

  @override
  String get manual_planningGroceriesShopContent => 'Choose I\'m at the shop when you get there. Your partner gets one note asking if there is anything to add, and what they add shows up on your screen straight away, marked New. The shop view has large rows, sorted by aisle; tick as you go, and tap again to untick.';

  @override
  String get manual_planningGroceriesDoneTitle => 'Done shopping';

  @override
  String get manual_planningGroceriesDoneContent => 'When you are done, type what it came to. You can log it as a shared expense: it goes to Home & bills if you have that plan, or to this plan\'s expenses.';

  @override
  String get manual_planningGoalsTitle => 'Goals';

  @override
  String get manual_planningGoalsSubtitle => 'Reach a number, finish steps, or build a habit';

  @override
  String get manual_planningGoalsKindsTitle => 'Kinds of goal';

  @override
  String get manual_planningGoalsKindsContent => 'When you add a Progress block, choose what kind of goal it is: reach an amount of money, reach a number, finish the steps in a checklist, or build a habit. Change kind in the block\'s menu switches it later; once something has been added, money and counted goals can\'t swap with each other.';

  @override
  String get manual_planningGoalsHabitsTitle => 'Habits';

  @override
  String get manual_planningGoalsHabitsContent => 'A habit counts days: choose how many times a week, from 1 to 7, and tap Did it today. One mark a day for your couple, whoever taps it, and Another day lets you add one from the last week. The week starts fresh every Monday. Diet\'s Cook at home is a habit.';

  @override
  String get manual_planningGoalsWhoWhenTitle => 'Who and when';

  @override
  String get manual_planningGoalsWhoWhenContent => 'Each contribution says who added it and when, so you can see how it came together. Nothing is added up by person.';

  @override
  String get manual_planningGoalsChartTitle => 'Progress over time';

  @override
  String get manual_planningGoalsChartContent => 'Under the bar, a chart shows how the goal has moved since it started. A habit shows its recent weeks as bars.';

  @override
  String get manual_planningGoalsCheckinTitle => 'A weekly check-in';

  @override
  String get manual_planningGoalsCheckinContent => 'Turn on Weekly check-in in a goal\'s menu, and each of you can add one line and a feeling about the week. They\'re kept as the goal\'s story under How it\'s been going. It\'s off until you turn it on, nothing is counted, and there are no reminders.';

  @override
  String get manual_planningGoalsReachedTitle => 'Reaching a goal';

  @override
  String get manual_planningGoalsReachedContent => 'When a goal is reached, each of you sees it celebrated once, on your own phone. From there you can Share a win.';

  @override
  String get manual_planningMoneyBigDaysTitle => 'Money and big days';

  @override
  String get manual_planningMoneyBigDaysSubtitle => 'Bills that repeat, fair splits, guests and names';

  @override
  String get manual_planningBillsRepeatTitle => 'Bills that repeat';

  @override
  String get manual_planningBillsRepeatContent => 'In Home & bills, a bill with a due date repeats every month. Mark it paid and that month is kept, and the bill moves on to the same day next month. You\'re reminded the day before it is due. Paid by mistake? Undo takes it back for a few minutes. \"Repeats every month\" in the bill turns it on or off, in any plan.';

  @override
  String get manual_planningSplitPercentTitle => 'Splitting a bill';

  @override
  String get manual_planningSplitPercentContent => 'With split on, each expense can be shared equally, by an amount, or by a percentage: say what share the other person owes, and you see what that comes to.';

  @override
  String get manual_planningGuestListTitle => 'The guest list';

  @override
  String get manual_planningGuestListContent => 'An event\'s guest list holds up to 500 guests, each with an RSVP and a meal. The answers are counted above the list: tap one to see just those guests, and tap it again to see everyone. With a long list you can search too. Any table can have a choice column like these.';

  @override
  String get manual_planningPrivateHeartsTitle => 'Private hearts';

  @override
  String get manual_planningPrivateHeartsContent => 'In a list of names (or ideas), each of you can heart the ones you like. Your hearts are private: nothing in Attune shows your heart to your partner. Only a name you both heart shows, under \"You both love this\". A heart sends no notification. Your own hearts are included in Download my data.';

  @override
  String get manual_planningRestTitle => 'Date nights, trips and visits';

  @override
  String get manual_planningRestSubtitle => 'Ideas to share, days to fill, dates to pick';

  @override
  String get manual_planningDateIdeasTitle => 'Date ideas';

  @override
  String get manual_planningDateIdeasBullet1 => '**Ideas:** Date nights starts with a few everyday ideas, plus any you picked when you set up Planning. Either of you can add, change or remove them. Browse ideas opens the list, and Surprise us picks one for you.';

  @override
  String get manual_planningDateIdeasBullet2 => '**By kind:** under \"You both liked this\", your ideas and over a hundred more sit in their kinds: outdoors, active, games, at home, creative, food, culture, relax and outings (your own wording first, as Your own ideas). Show all opens every idea of a kind. Filter by Free, At home, Daytime, Evening or Rainy day, or search with the magnifier at the top. Tap one to see what it is and things to do; like it or add it and it joins your ideas.';

  @override
  String get manual_planningDateIdeasBullet3 => '**Likes are private:** nothing in Attune shows your like to your partner. Only an idea you both like shows, as \"You both liked this\". A like sends no notification, and your own likes are in Download my data.';

  @override
  String get manual_planningDateIdeasBullet4 => '**A link on an idea:** add a link (a post, a venue\'s page) and it shows a preview, as a wish does.';

  @override
  String get manual_planningDateIdeasBullet5 => '**Surprise us:** picks a date idea at random from every kind, the library\'s and your own, on your phone only. If it\'s one you both liked, it says so. It leaves out ideas you planned in the last 30 days. Another picks again, without repeating until it has shown them all.';

  @override
  String get manual_planningDateIdeasBullet6 => '**Plan this date:** asks \"When\'s the date?\" (or Not yet), then makes a plan you both see, with the idea\'s note under \"The plan\" and its address in the Idea link. A new Date nights plan asks the same.';

  @override
  String get manual_planningDateIdeasBullet7 => '**New plan (+):** as you type the title, matching ideas from the library show up. Pick one and what it is about, with things to try, goes into The plan. Not sure yet? Tap \"Need an idea? Browse ideas\" to look through them first.';

  @override
  String get manual_planningDateIdeasBullet8 => '**Last time:** an idea you\'ve done shows the month you last did it. No counts.';

  @override
  String get manual_planningDateIdeasBullet9 => '**Each plan:** a countdown to the date, When, Where, The plan, an Idea link, a Budget with its Expenses (Food, Drinks and Transport to start), What we loved and Memories (photos and videos you took together, or the link if you already posted them; videos up to 3 minutes).';

  @override
  String get manual_planningDateIdeasBullet10 => '**On your calendar and map:** a date night shows on its day in the calendar, and on the map at its Where with a heart pin. A trip shows on its days once it has its dates (given when you start it, or locked in with Pick dates), and at its Destination with a plane pin. Tap any of them to open the plan.';

  @override
  String get manual_planningDateIdeasBullet11 => '**A date\'s page:** opens on the idea\'s icon in its own colour, with the date\'s name under it. Tap the name to rename it. Once the date is over, the first photo in its Memories takes the icon\'s place.';

  @override
  String get manual_planningDateIdeasBullet12 => '**Previous dates:** the date nights you\'ve had, newest first, with where you went, what you loved and your first memory photo. Tap one to open it.';

  @override
  String get manual_planningDateIdeasBullet13 => '**What we loved:** for a few days after a date, Date nights asks \"How was it?\" until you write what you loved. Not now hides it on your phone. It never sends a notification.';

  @override
  String get manual_planningTripDaysTitle => 'A trip, day by day';

  @override
  String get manual_planningTripDaysContent => 'A trip\'s itinerary groups its plans by day. Once the trip has its dates, every day shows, empty ones too, so you can fill them: Add to this day starts a row on that day. Plans with no day yet sit at the end. \"Group by day\" in Edit columns turns it on or off for any table with a date column.';

  @override
  String get manual_planningPickYourDatesTitle => 'Pick your dates';

  @override
  String get manual_planningPickYourDatesContent => 'Before your dates are locked, a visit\'s countdown helps you pick them: suggest a few dates in the poll, mark the ones that work for you, and when you both chose the same dates, Lock it in. Then it counts down. During the visit it shows the day you\'re on, and afterwards how long ago it was.';

  @override
  String get manual_planningBillsSpentTitle => 'Bills and what you spent';

  @override
  String get manual_planningBillsSpentSubtitle => 'What\'s due, top-ups, and where the money went';

  @override
  String get manual_planningBillsDueTitle => 'What\'s due first';

  @override
  String get manual_planningBillsDueContent => 'In a block with bills, what\'s overdue comes first, then what\'s due soonest, then the rest. A bill due within a week says so: Overdue, Due today, or Due in a few days. Another order is in the block\'s menu.';

  @override
  String get manual_planningBillsKindsTitle => 'Bills, top-ups and one-offs';

  @override
  String get manual_planningBillsKindsBullet1 => '**Bill:** repeats every month, every 3 months or every year. When you mark it paid, you\'re asked how much it was this time; that amount is kept, and next time starts from it.';

  @override
  String get manual_planningBillsKindsBullet2 => '**Top-up:** for prepaid electricity, data and the like. It has no due date. Swipe it and tap Top up to say how much and who paid; the line shows your last top-up.';

  @override
  String get manual_planningBillsKindsBullet3 => '**One-off:** paid once, then struck through.';

  @override
  String get manual_planningBillsSpentTabTitle => 'What you spent';

  @override
  String get manual_planningBillsSpentTabContent => 'Spent shows what your bills and top-ups came to this month, this quarter or this year, and Previous goes back further. You see the total, each bill from the most to the least, and how it compares with the period before. With split on, it shows who paid what.';

  @override
  String get manual_faqPlanningPartnerEditQuestion => 'Can my partner change a plan I made?';

  @override
  String get manual_faqPlanningPartnerEditAnswer => 'Yes. Planning is shared, so either of you can add, edit or delete anything in it.';

  @override
  String get manual_faqPlanningOfflineQuestion => 'What if I edit while offline?';

  @override
  String get manual_faqPlanningOfflineAnswer => 'Your changes are kept and sent when you\'re back online. A plan shows when a change is still waiting, with a way to retry.';

  @override
  String get manual_plansTitle => 'Plans';

  @override
  String get manual_plansSubtitle => 'What\'s free, what Plus adds, and how a plan works';

  @override
  String get manual_plansWhatTitle => 'What\'s free and what Plus adds';

  @override
  String get manual_plansWhatSubtitle => 'The everyday app is free';

  @override
  String get manual_plansFreeTitle => 'Free, always';

  @override
  String get manual_plansFreeContent => 'Chat and everything in it, the weekly check-in and this week\'s Pulse score, Planning and the calendar, writing in your journal and searching it, and games in the Connecting, Romantic and Playful tones, plus Word Hunt, Snakes and Ladders, Chess and Pool.';

  @override
  String get manual_plansCouplesTitle => 'Couples';

  @override
  String get manual_plansCouplesContent => 'Adds new 36 Questions journeys, the Spicy and Intimate game tones, AI insights and sessions (Ask Attune, ideas for a free evening, Fill in on an event), Pulse history, plan templates and the plan gallery, and the Home & bills extras. A Plus mark shows next to each of these.';

  @override
  String get manual_plansSoloTitle => 'Solo';

  @override
  String get manual_plansSoloContent => 'Adds things just for you: journal reflections and Patterns, and Your weeks, your own Pulse week by week. Nothing in Solo is shared or about your partner.';

  @override
  String get manual_plansSafetyContent => 'Help when things are hard is never part of a plan: quick exit, your Safety PIN, support resources, the safety check and the conflict translator stay free for everyone.';

  @override
  String get manual_plansHowTitle => 'How a plan works';

  @override
  String get manual_plansHowSubtitle => 'One plan for the two of you';

  @override
  String get manual_plansCoverTitle => 'One Couples plan covers you and your partner';

  @override
  String get manual_plansCoverContent => 'One Couples plan covers you and your partner. If your partner already has one, you are covered too, and Settings > Plan says so.';

  @override
  String get manual_plansTrialTitle => 'A free month';

  @override
  String get manual_plansTrialContent => 'When you link with your partner you get a free month of Couples. No card is needed and nothing renews by itself. Subscribing during it starts your plan that day.';

  @override
  String get manual_plansMadeStaysTitle => 'What you made stays yours';

  @override
  String get manual_plansMadeStaysContent => 'If a plan ends, everything you already made stays yours: journeys and chapters under way, plans made from templates, bills, reflections and insights. Only starting something new needs a plan. Accepting your partner\'s invitation is always free.';

  @override
  String get manual_plansManageTitle => 'Restore and manage';

  @override
  String get manual_plansManageContent => 'On a new phone, open Settings > Plan and tap Restore purchases. To change or cancel, open Settings > Plan; changes are made in the App Store or Google Play account you paid with.';

  @override
  String get manual_plansNotesTitle => 'Reminders and notes';

  @override
  String get manual_plansNotesSubtitle => 'Quiet, and only about your plan';

  @override
  String get manual_plansRemindersTitle => 'Your free month';

  @override
  String get manual_plansRemindersContent => 'You get two reminders about your free month: one a few days before it ends and one on its last day, as a notification and a note in Settings > Plan. They say what you have been using, only by name. Things only you opened, like Ask Attune or Pulse history, are never named to your partner. Nothing changes on its own when the month ends.';

  @override
  String get manual_plansRelationshipEndsTitle => 'If your relationship ends';

  @override
  String get manual_plansRelationshipEndsContent => 'If your relationship ends while a Couples plan covers you, the shared extras stop for you and your partner, and everything you made stays. If it was your partner\'s plan, a note in Settings > Plan explains it, and Solo is there if you\'d like your own extras. If it was your plan, it keeps your own extras on until it ends, and you can switch to Solo or cancel in your store settings.';

  @override
  String get manual_plansLapsedTitle => 'If your plan ends';

  @override
  String get manual_plansLapsedContent => 'If your own plan ends or a payment problem stops it, Settings > Plan says what ended and when. There are no pop-ups about it.';

  @override
  String get manual_faqPlansPartnerPaysQuestion => 'My partner pays. Do I need a plan too?';

  @override
  String get manual_faqPlansPartnerPaysAnswer => 'No. One Couples plan covers you and your partner. Solo is only for the extras that are just for you.';

  @override
  String get manual_faqPlansEndedQuestion => 'What happens when a plan ends?';

  @override
  String get manual_faqPlansEndedAnswer => 'Nothing you made goes away. You can finish what you started and read everything you have; only new Plus things need a plan again.';

  @override
  String get manual_poolTitle => 'Pool';

  @override
  String get manual_poolSubtitle => '8-ball, one shot at a time';

  @override
  String get manual_poolPlayingTitle => 'Playing';

  @override
  String get manual_poolPlayingSubtitle => 'One shot at a time, whenever you have a minute';

  @override
  String get manual_poolTurnsTitle => 'Taking turns';

  @override
  String get manual_poolTurnsContent => 'Pool is a game of 8-ball for the two of you. Tap Play on Pool\'s page to invite your partner, and a card for the game appears in your chat. Until your partner joins you can cancel the invitation, and when your partner invites you, you can join the game or tap Not now.';

  @override
  String get manual_poolBreakerTitle => 'Who breaks';

  @override
  String get manual_poolBreakerContent => 'Whoever accepts the invitation takes the first shot, the break, as in the other games. So if you take turns inviting, you take turns breaking. The invitation says who breaks.';

  @override
  String get manual_poolNoClockTitle => 'There is no clock';

  @override
  String get manual_poolNoClockContent => 'There is no clock. Shoot whenever you have a minute, and your partner is told when it is their shot.';

  @override
  String get manual_poolNotificationsContent => 'When the turn passes to you, a notification says \"Your move\" about a minute later. A run of shots by your partner sends one notification, not one for each shot, and it never names the game, your partner or a ball. The end of a game sends \"Game finished\".';

  @override
  String get manual_poolShotTitle => 'Taking a shot';

  @override
  String get manual_poolShotSubtitle => 'Aim, pull the cue and let go';

  @override
  String get manual_poolAimTitle => 'Aiming';

  @override
  String get manual_poolAimContent => 'Drag anywhere on the table to aim, and use the ruler under the table to turn the aim a little at a time. The aim line shows a ring where the cue ball will be when it touches the first ball, where that ball will go, and where the cue ball goes after it. If the first ball in line is one you may not hit first, its ring is crossed out in red. On a small phone a magnifier shows the ring close up while you aim.';

  @override
  String get manual_poolPullTitle => 'Pulling the cue';

  @override
  String get manual_poolPullContent => 'Pull the cue to the right to choose how hard to hit, and let go to shoot. Slide it back to the start to cancel. The shot plays on your phone at once, and it is sent while the balls roll.';

  @override
  String get manual_poolSpinTitle => 'Spin';

  @override
  String get manual_poolSpinContent => 'Tap the cue ball button to choose where the cue strikes the cue ball, which gives it spin. Striking it low brings the cue ball back after it hits, striking it high makes it follow, and striking it to one side makes it come off a cushion wider or shorter. The spin goes back to the middle after every shot.';

  @override
  String get manual_poolInHandTitle => 'The cue ball in hand';

  @override
  String get manual_poolInHandContent => 'When you have the cue ball in hand, it starts where it may go down, and you can drag it anywhere on the table, except on another ball or in a pocket. On the break it has to go behind the line. You can shoot without moving it.';

  @override
  String get manual_poolHowToPlayTitle => 'How to play, in five lines';

  @override
  String get manual_poolHowToPlayBullet1 => 'Drag anywhere on the table to aim, and use the ruler under the table to turn the aim a little at a time.';

  @override
  String get manual_poolHowToPlayBullet2 => 'Pull the cue to the right to choose how hard to hit, and let go to shoot. Slide it back to the start to cancel.';

  @override
  String get manual_poolHowToPlayBullet3 => 'Tap the cue ball button to choose where the cue strikes the cue ball, which gives it spin.';

  @override
  String get manual_poolHowToPlayBullet4 => 'You and your partner take turns. Pocket all of your balls, solids or stripes, then call a pocket and put the 8 ball in it to win.';

  @override
  String get manual_poolHowToPlayBullet5 => 'There is no clock. Shoot whenever you have a minute, and your partner is told when it is their shot.';

  @override
  String get manual_poolSettingsTitle => 'The game\'s settings';

  @override
  String get manual_poolSettingsContent => 'The gear holds two switches that are kept on your phone only. Show the aim line is on to begin with, and switched off it hides the lines the table draws before a shot. Step controls is off to begin with, and switched on it puts buttons in place of dragging, so you can aim with Aim at…, choose how hard to hit from five steps, set the spin and shoot with taps alone, which also suits a screen reader. How to play in the gear shows the first game\'s tour again.';

  @override
  String get manual_poolRulesTitle => 'The rules';

  @override
  String get manual_poolRulesSubtitle => 'The break, solids and stripes, and the 8 ball';

  @override
  String get manual_poolBreakTitle => 'The break';

  @override
  String get manual_poolBreakContent => 'The game starts with the break. Place the cue ball anywhere behind the line and shoot into the rack. A ball has to go into a pocket, or four balls have to reach a cushion, or the break is a foul. If the 8 ball goes in on the break, it is put back on its spot.';

  @override
  String get manual_poolGroupsTitle => 'Solids and stripes';

  @override
  String get manual_poolGroupsContent => 'After the break the table is open, so nobody has solids or stripes yet, and you may aim at any ball except the 8 ball. The first ball pocketed on a shot with no foul decides the groups. If it is a solid, numbered 1 to 7, whoever shot it has the solids, and the other player has the stripes, numbered 9 to 15. Both phones say who has which.';

  @override
  String get manual_poolGoodShotTitle => 'A good shot';

  @override
  String get manual_poolGoodShotContent => 'The cue ball has to touch one of your own balls first. Then a ball has to go into a pocket, or a ball has to reach a cushion. If one of your own balls goes in, you shoot again, and otherwise the turn passes to your partner.';

  @override
  String get manual_poolEightTitle => 'The 8 ball and its pocket';

  @override
  String get manual_poolEightContent => 'When all your balls are gone, you are on the 8 ball. Tap the pocket you will put it in, then shoot. The cue ball has to touch the 8 ball first. You call a pocket only for the 8 ball, so any other ball that goes in counts, wherever it falls.';

  @override
  String get manual_poolRulesSheetContent => 'The rules are in the game too. Why? under a foul opens them at the rule that foul broke.';

  @override
  String get manual_poolFoulsTitle => 'Fouls';

  @override
  String get manual_poolFoulsSubtitle => 'What a foul is, and what follows';

  @override
  String get manual_poolFoulListTitle => 'The fouls, as the game says them';

  @override
  String get manual_poolFoulListBullet1 => 'The cue ball did not touch any ball.';

  @override
  String get manual_poolFoulListBullet2 => 'While the table is open, the cue ball may not touch the 8 ball first.';

  @override
  String get manual_poolFoulListBullet3 => 'The cue ball has to touch one of your own balls first.';

  @override
  String get manual_poolFoulListBullet4 => 'You are on the 8 ball, so the cue ball has to touch it first.';

  @override
  String get manual_poolFoulListBullet5 => 'After the cue ball touched a ball, no ball went into a pocket or reached a cushion.';

  @override
  String get manual_poolFoulListBullet6 => 'The cue ball went into a pocket.';

  @override
  String get manual_poolFoulListBullet7 => 'On the break, a ball has to go into a pocket or four balls have to reach a cushion.';

  @override
  String get manual_poolFoulAfterTitle => 'Ball in hand';

  @override
  String get manual_poolFoulAfterContent => 'After every foul, the break included, the turn passes and the other player has the cue ball in hand, so they can place it anywhere on the table. A ball that went into a pocket on a foul stays down, whoever\'s it was, but it does not decide solids and stripes.';

  @override
  String get manual_poolFoulWhyTitle => 'Why a shot was a foul';

  @override
  String get manual_poolFoulWhyContent => 'The line under the table says what happened in one sentence, then what follows from it. Tap Why? beside it to open the rules at the one that shot broke.';

  @override
  String get manual_poolEndingTitle => 'How a game ends';

  @override
  String get manual_poolEndingSubtitle => 'The 8 ball, resigning, 200 shots, or a game left too long';

  @override
  String get manual_poolWinLoseTitle => 'Winning and losing';

  @override
  String get manual_poolWinLoseContent => 'You win by pocketing the 8 ball in the pocket you called. You lose if you pocket it before your own balls are gone, in a pocket you did not call, or on a foul. The result says who won and how, and shows the table as it was left.';

  @override
  String get manual_poolDrawTitle => 'A draw after 200 shots';

  @override
  String get manual_poolDrawContent => 'If nobody has won after 200 shots between you, the game is a draw.';

  @override
  String get manual_poolResignTitle => 'Resigning';

  @override
  String get manual_poolResignContent => 'Once two shots have been taken, Resign in the game\'s settings asks first, then ends the game and your partner wins. It is the only way to leave a game in play.';

  @override
  String get manual_poolLeftTitle => 'A game left for 14 days';

  @override
  String get manual_poolLeftContent => 'If nobody shoots for 14 days, the game ends with no winner. It then says that nobody shot for 14 days and how many shots were taken, and you can start a new one from Pool\'s page whenever you like.';

  @override
  String get manual_poolBeforeBegunTitle => 'Ending a game before it has begun';

  @override
  String get manual_poolBeforeBegunContent => 'An invitation that nobody answers ends after 48 hours. After your partner joins, and until two shots have been taken, End game in the game\'s settings asks first, then ends the game with no result, so it does not count.';

  @override
  String get manual_poolPauseContent => 'If your shared space is paused or ended, a game of pool in play ends with no winner.';

  @override
  String get manual_poolHistoryTitle => 'Your partner\'s shots and past games';

  @override
  String get manual_poolHistorySubtitle => 'Every shot replayed, and every finished game';

  @override
  String get manual_poolReplayTitle => 'Your partner\'s shots';

  @override
  String get manual_poolReplayContent => 'When you open the game after your partner has shot, each of their shots plays on your table in order, with a short pause between them, and the line under the table says what each one did. The top of the screen counts them. Skip takes you straight to the table as it is now. Each shot plays only once on your phone, so opening the game again replays nothing.';

  @override
  String get manual_poolPastTitle => 'Past games';

  @override
  String get manual_poolPastContent => 'On Pool\'s page, See the last game opens the latest result, and Past games lists your finished games, newest first, each with how it ended. Tap one to see its result and the table as it was left. Play again on a result invites your partner to the next game, and they break.';

  @override
  String get manual_faqPoolTakeBackQuestion => 'Can I take a shot back?';

  @override
  String get manual_faqPoolTakeBackAnswer => 'No. A shot counts as soon as it is sent. Before you let go, you can slide the cue back to the start to cancel it.';

  @override
  String get manual_faqPoolNotSentQuestion => 'What if my shot does not send?';

  @override
  String get manual_faqPoolNotSentAnswer => 'The shot plays to its end, then the balls go back to where they stood and the game says your shot did not send. Check your connection and tap Send again, which sends that same shot, so the balls do not get a second try. If the game could not check a shot, it says that the shot did not count, and you can take it again.';

  @override
  String get manual_faqPoolCallQuestion => 'Why do I have to call a pocket?';

  @override
  String get manual_faqPoolCallAnswer => 'Only the 8 ball needs a called pocket, so a game is never won by accident. Every other ball counts wherever it goes in. When you are on the 8 ball, tap the pocket you will put it in before you shoot.';

  @override
  String get manual_privacyDataTitle => 'Your privacy and data';

  @override
  String get manual_privacyDataSubtitle => 'What your partner can see, what stays yours, and how to take it with you';

  @override
  String get manual_privacySeenTitle => 'Read ticks and \"seen\"';

  @override
  String get manual_privacySeenSubtitle => 'Only when you both agree';

  @override
  String get manual_privacySeenSettingTitle => 'One setting, both of you';

  @override
  String get manual_privacySeenSettingContent => '\"Show when we\'ve seen things\", in the Pulse tab of your chat, controls read ticks and story \"seen\" marks. They show only when you have both turned it on. Either of you can turn it off at any time, and the other isn\'t told.';

  @override
  String get manual_privacySeenTicksTitle => 'What the ticks mean';

  @override
  String get manual_privacySeenTicksBullet1 => '**One tick:** sent.';

  @override
  String get manual_privacySeenTicksBullet2 => '**Two grey ticks:** delivered to their phone.';

  @override
  String get manual_privacySeenTicksBullet3 => '**Two coloured ticks:** read — only while the setting is on for both of you.';

  @override
  String get manual_privacySeenNeverLaterContent => 'Anything read while the setting is off is never revealed later, even if you both turn it on again.';

  @override
  String get manual_privacyYoursTitle => 'What stays yours';

  @override
  String get manual_privacyYoursSubtitle => 'Private by default';

  @override
  String get manual_privacyYoursListBullet1 => 'Your weekly check-in answers and your emotional-safety score (\"Your week\" in Pulse) — only you see them.';

  @override
  String get manual_privacyYoursListBullet2 => 'Your journal, your appreciation jar and anything you mark quiet.';

  @override
  String get manual_privacyYoursListBullet3 => 'Your love-language and quiz answers, unless you choose to share a result.';

  @override
  String get manual_privacyHidePeriodTitle => 'Hide a period';

  @override
  String get manual_privacyHidePeriodSubtitle => 'Dates that never come back as memories';

  @override
  String get manual_privacyHidePeriodHowTitle => 'For dates you\'d rather not revisit';

  @override
  String get manual_privacyHidePeriodHowContent => 'Go to Settings → Hide a period and choose the dates. Nothing from them comes back in \"On this day\" or memory prompts for you. Nothing is deleted, and your partner isn\'t told.';

  @override
  String get manual_privacyDevicesTitle => 'Where you\'re signed in';

  @override
  String get manual_privacyDevicesSubtitle => 'See and sign out other phones';

  @override
  String get manual_privacyDevicesHowTitle => 'Your phones, at a glance';

  @override
  String get manual_privacyDevicesHowContent => 'Settings → \"Where you\'re signed in\" lists each phone on your account, when it signed in and when it was last active. \"Sign out all other devices\" signs out every phone except this one; another phone can take up to an hour to notice.';

  @override
  String get manual_privacyDevicesNoticeContent => 'If a new device signs in to your account, Attune shows a notice the next time you open it, with a link to review your devices.';

  @override
  String get manual_privacyExportTitle => 'Download my data';

  @override
  String get manual_privacyExportSubtitle => 'A copy of what\'s yours';

  @override
  String get manual_privacyExportHowTitle => 'Ask, then download';

  @override
  String get manual_privacyExportHowContent => 'Go to Settings → Download my data and tap \"Prepare my download\". You can leave the screen while it\'s prepared. When it\'s ready, download it as one or more ZIP files within 7 days.';

  @override
  String get manual_privacyExportIncludesTitle => 'What\'s included';

  @override
  String get manual_privacyExportIncludesBullet1 => 'Your messages and the photos you shared, plans, calendar, reminders and moments.';

  @override
  String get manual_privacyExportIncludesBullet2 => 'Your own stories, check-ins, journal and quiz answers.';

  @override
  String get manual_privacyExportIncludesBullet3 => 'The insights and monthly readouts Attune showed you, and your settings.';

  @override
  String get manual_privacyExportNeverContent => 'It never includes anything about safety, the behind-the-scenes analysis of your chats, or your partner\'s private data.';

  @override
  String get manual_privacyExportLimitsTitle => 'How often';

  @override
  String get manual_privacyExportLimitsContent => 'One download is prepared at a time, and you can ask for a new one 24 hours after the last one was ready. If you set a Safety PIN, Attune asks for it before preparing or downloading.';

  @override
  String get manual_privacyExportPastStoriesTitle => 'Your stories from past chapters';

  @override
  String get manual_privacyExportPastStoriesContent => 'If a shared space is paused or has ended, the stories you posted there show up on Download my data, under \"Your stories from past chapters\", by date and kind, for you alone. Delete them one by one or all at once.';

  @override
  String get manual_faqPrivacySeenDefaultQuestion => 'Why don\'t I see read ticks?';

  @override
  String get manual_faqPrivacySeenDefaultAnswer => 'Read ticks show only when you have both turned on \"Show when we\'ve seen things\". For new couples it starts off. Turn it on together whenever you like.';

  @override
  String get manual_faqPrivacyExportEndedQuestion => 'Can I download our chat after we\'ve ended?';

  @override
  String get manual_faqPrivacyExportEndedAnswer => 'Yes, for the 30 days the chat stays readable, unless you sealed your side. After that it no longer appears in a download.';

  @override
  String get manual_faqPrivacyDeleteAccountQuestion => 'What happens if I delete my account?';

  @override
  String get manual_faqPrivacyDeleteAccountAnswer => 'Your account and your personal data are deleted. A shared space you were in is ended without a notification, and your partner keeps their 30 days to read it.';

  @override
  String get manual_pulseTitle => 'Pulse';

  @override
  String get manual_pulseSubtitle => 'Your relationship\'s weekly health picture, built from real moments';

  @override
  String get manual_pulseScoreWhatTitle => 'What Pulse Score is';

  @override
  String get manual_pulseScoreWhatSubtitle => 'Four shared dimensions, one weekly picture';

  @override
  String get manual_pulseIntroTitle => 'A picture built from real data';

  @override
  String get manual_pulseIntroContent => 'Your Pulse Score is a weekly snapshot of your relationship, built from things that actually happened together — the moments you\'ve both logged, how your conversations are going, and the games you play. Your private weekly check-in never feeds it. It\'s recalculated every week, so it reflects where things stand now, not a permanent grade.';

  @override
  String get manual_pulseDimensionsTitle => 'The four shared dimensions';

  @override
  String get manual_pulseDimensionsBullet1 => '**Communication (27% of the shared score)** — how clearly and kindly you express things and respond to each other.';

  @override
  String get manual_pulseDimensionsBullet2 => '**Connection (27%)** — emotional closeness and active investment in the relationship.';

  @override
  String get manual_pulseDimensionsBullet3 => '**Conflict Health (24%)** — not whether you disagree, but how well disagreements get handled.';

  @override
  String get manual_pulseDimensionsBullet4 => '**Alignment (22%)** — whether you feel like you\'re moving in the same direction.';

  @override
  String get manual_pulseEmotionalSafetyPrivateTitle => 'Emotional safety is yours alone';

  @override
  String get manual_pulseEmotionalSafetyPrivateContent => 'Emotional safety is not part of the shared score. Each of you gets your own, in Your week on the Pulse screen, built from your own check-in and the moments you both logged. Your partner never sees it, and you never see theirs.';

  @override
  String get manual_pulsePlusTitle => 'With a plan';

  @override
  String get manual_pulsePlusContent => 'This week\'s score and the check-in are free. Couples adds Pulse history, the trend over past weeks. Solo adds Your weeks, your own Emotional safety week by week, under Your week.';

  @override
  String get manual_pulseConfidenceContent => 'Early on, some dimensions show lower confidence simply because there isn\'t much data yet — that\'s honesty, not a bad score. Confidence grows naturally as you use the app more.';

  @override
  String get manual_timelineWhatTitle => 'The Timeline';

  @override
  String get manual_timelineWhatSubtitle => 'Your shared relationship story';

  @override
  String get manual_timelineIntroTitle => 'A shared, visible log';

  @override
  String get manual_timelineIntroContent => 'The Timeline is where you and your partner log moments — milestones, highlights, conflicts you\'ve worked through, firsts, anniversaries. Every moment either of you logs is visible to both of you right away; there are no private moments here.';

  @override
  String get manual_timelineTypesTitle => 'Types of moments';

  @override
  String get manual_timelineTypesBullet1 => '**Milestone** — a meaningful step forward together';

  @override
  String get manual_timelineTypesBullet2 => '**Highlight** — a moment worth remembering';

  @override
  String get manual_timelineTypesBullet3 => '**Conflict** — a disagreement, especially one you worked through';

  @override
  String get manual_timelineTypesBullet4 => '**First** — the first time something happened';

  @override
  String get manual_timelineTypesBullet5 => '**Anniversary** — a date worth marking';

  @override
  String get manual_timelineEditContent => 'Only the person who logged a moment can edit or delete it. Deleting is permanent and always asks for confirmation first.';

  @override
  String get manual_pulseCheckinTitle => 'The weekly check-in';

  @override
  String get manual_pulseCheckinSubtitle => 'A quick, honest pulse-taking';

  @override
  String get manual_checkinWhatTitle => 'A few minutes, once a week';

  @override
  String get manual_checkinWhatContent => 'A short weekly check-in that only you can see. Your answers never feed the shared score or move it, so nothing you say can be worked out from a number your partner sees. They show in Your week, with your private Emotional safety.';

  @override
  String get manual_checkinReminderTitle => 'A Sunday reminder';

  @override
  String get manual_checkinReminderContent => 'If you haven\'t checked in that week, Attune sends one gentle reminder on Sunday evening, around 6pm your time: \"A minute to look back on your week.\" It names nobody, and it stops while your space is paused or has ended.';

  @override
  String get manual_checkinOptionalContent => 'The check-in is entirely optional. Skipping it changes nothing on the shared score and is not shown to your partner.';

  @override
  String get manual_faqPulseLowScoreQuestion => 'What does a low Pulse Score mean?';

  @override
  String get manual_faqPulseLowScoreAnswer => 'It\'s a reflection of the data from a specific week, not a permanent judgment on your relationship. Scores naturally move week to week — a lower week doesn\'t erase the ones before it, and a difficult week that gets logged honestly (including conflicts worked through) is exactly what the score is meant to capture.';

  @override
  String get manual_faqPulsePartnerEditQuestion => 'Can my partner edit or delete a moment I logged?';

  @override
  String get manual_faqPulsePartnerEditAnswer => 'No — only the person who logged a moment can edit or delete it. Your partner can see it, but the entry stays under your control.';

  @override
  String get manual_faqPulsePrivateMomentQuestion => 'Can I log a moment privately, just for myself?';

  @override
  String get manual_faqPulsePrivateMomentAnswer => 'No — everything on the Timeline is shared and visible to both partners immediately. If you want something private, the Reflection Journal is the right place for that instead.';

  @override
  String get manual_faqPulseWhenComputedQuestion => 'When is my Pulse Score updated?';

  @override
  String get manual_faqPulseWhenComputedAnswer => 'It recalculates weekly. You can also tap refresh to recompute on demand, once every 24 hours each — if you\'ve refreshed recently, the app tells you when you can run it again.';

  @override
  String get manual_faqPulseNoDataQuestion => 'Why don\'t I see a Pulse Score yet?';

  @override
  String get manual_faqPulseNoDataAnswer => 'You\'ll need at least a week of activity and one completed check-in before your first score appears. This ensures the score reflects something real rather than guessing from nothing.';

  @override
  String get manual_faqPulseConfidenceLowQuestion => 'Why does a dimension show \"low confidence\"?';

  @override
  String get manual_faqPulseConfidenceLowAnswer => 'Some dimensions rely on data sources — like ongoing chat analysis — that build up gradually as you use the app. Low confidence just means there isn\'t much evidence yet, not that anything is wrong.';

  @override
  String get manual_quietStatesTitle => 'Quiet for a while';

  @override
  String get manual_quietStatesSubtitle => 'When celebrations feel like too much, Attune can go quiet for you';

  @override
  String get manual_quietWhatTitle => 'What it does';

  @override
  String get manual_quietWhatSubtitle => 'Fewer celebrations, for you only';

  @override
  String get manual_quietWhereTitle => 'Turning it on';

  @override
  String get manual_quietWhereContent => 'Go to Settings → Quiet for a while and choose \"Having a hard time\" or \"Going through a loss\". It ends on its own after 14 days, or tap \"End now\" any time.';

  @override
  String get manual_quietEffectsTitle => 'What goes quiet';

  @override
  String get manual_quietEffectsBullet1 => 'No sparkles or goal-reached celebrations.';

  @override
  String get manual_quietEffectsBullet2 => 'A plainer daily summary.';

  @override
  String get manual_quietEffectsBullet3 => 'No \"On this day\" memories or memory prompts.';

  @override
  String get manual_quietEffectsBullet4 => 'No celebration cards for wins.';

  @override
  String get manual_quietEffectsBullet5 => 'Gentler Love map questions and date ideas.';

  @override
  String get manual_quietPrivateContent => 'Only you can see that it is on. Your partner\'s app doesn\'t change, and they are not told.';

  @override
  String get manual_quietLineTitle => 'If you want to tell them';

  @override
  String get manual_quietLineContent => 'When you turn it on, Attune offers you one optional message you can send: \"I\'m in a heavy patch. I may be quieter; it isn\'t about you.\" You can send it or not — it\'s only offered once.';

  @override
  String get manual_quietSupportTitle => 'Ask for support';

  @override
  String get manual_quietSupportSubtitle => 'Say what would help, without having to find the words';

  @override
  String get manual_quietSupportHowTitle => 'A few ready lines';

  @override
  String get manual_quietSupportHowContent => 'In Chat, tap the heart at the top to open Quick actions and choose \"Ask for support\". Pick what would help — for example \"I need to vent. Can you just listen for a bit?\" — and it is added to your message for you to edit or send.';

  @override
  String get manual_faqQuietPartnerQuestion => 'Will my partner notice anything?';

  @override
  String get manual_faqQuietPartnerAnswer => 'Nothing in their app changes, and they are never told. The only way they know is if you send the optional message or tell them yourself.';

  @override
  String get manual_faqQuietLongerQuestion => 'Can I keep it on for longer than 14 days?';

  @override
  String get manual_faqQuietLongerAnswer => 'Turn it on again when it ends. It stops on its own so that the app never stays quiet without you choosing it.';

  @override
  String get manual_reflectionJournalTitle => 'Reflection Journal';

  @override
  String get manual_reflectionJournalSubtitle => 'A private space to write, always available';

  @override
  String get manual_journalWhyItExistsTitle => 'Why it exists';

  @override
  String get manual_journalWhyItExistsSubtitle => 'Not a consolation prize — a place for everyone';

  @override
  String get manual_journalWhyGapTitle => 'Somewhere to write, regardless of relationship status';

  @override
  String get manual_journalWhyGapContent => 'Before this existed, anyone not in an active couple got routed toward Healing Mode by default — a journey built specifically for processing a breakup. That made no sense for someone who\'s single by choice, waiting on a partner to join, or simply wants to reflect on an ordinary day. The Reflection Journal closes that gap: a real writing space for Personal-mode users, not a fallback screen.';

  @override
  String get manual_journalWhyNotDownloadOneTitle => 'Why use this instead of a dedicated journaling app?';

  @override
  String get manual_journalWhyHonestyContent => 'Every claim the AI makes is sourced to your own words, confidence is always hedged, and there are no streaks or engagement mechanics pushing you to write. That restraint is deliberate — most journaling apps compete on features or gamification; this one competes on trustworthiness.';

  @override
  String get manual_journalWhatItIsTitle => 'What it is';

  @override
  String get manual_journalWhatItIsSubtitle => 'Always available, whoever you are';

  @override
  String get manual_journalIntroTitle => 'A private journal, not tied to a relationship';

  @override
  String get manual_journalIntroContent => 'The Reflection Journal is your own private space to write — available to anyone using Attune, whether you\'re single, between relationships, waiting on a partner invite, or in an active relationship. It has nothing to do with your relationship status.';

  @override
  String get manual_journalNeverSharedContent => 'Nothing you write here is ever shown to a partner, used as evidence, or combined into any couple-level view. It stays yours.';

  @override
  String get manual_journalVsHealingTitle => 'How this differs from Healing Mode';

  @override
  String get manual_journalVsHealingContent => 'Healing Mode is a structured, multi-stage journey specifically for processing a breakup. The Reflection Journal is simpler and always available — a place to write freely about anything, any day, with no stages or eligibility requirements.';

  @override
  String get manual_journalWritingTitle => 'Writing an entry';

  @override
  String get manual_journalWritingSubtitle => 'Freeform, with an optional nudge';

  @override
  String get manual_journalFreeformTitle => 'Write whatever\'s on your mind';

  @override
  String get manual_journalFreeformContent => 'There\'s no required format or length. Each time you sit down to write, you\'ll see an optional daily prompt for inspiration — you can write from it, ignore it, or dismiss it entirely. It\'s never required.';

  @override
  String get manual_journalSavedImmediatelyContent => 'Once you save, your entry appears right away. A gentle reflection may follow shortly after — there\'s no need to wait for it before moving on.';

  @override
  String get manual_journalHowToUseWellTitle => 'Getting the most out of it';

  @override
  String get manual_journalHowToUseWellContent => 'Write like nobody\'s reading — because nobody is. The reflections and patterns get more useful the more honestly and regularly you write, but \"regularly\" is whatever pace suits you: there\'s no schedule to keep. A few real sentences about what actually happened beats a polished paragraph every time; the analysis works from specifics, not summaries.';

  @override
  String get manual_journalDictationTitle => 'Talk instead of typing';

  @override
  String get manual_journalDictationContent => 'Tap the mic in your entry\'s title, or in the bar above the keyboard while you write, and say it instead. Your words appear as you speak and settle where the cursor is. They stay private, like everything you write here.';

  @override
  String get manual_journalDictationPrivacyContent => 'Attune doesn\'t record or keep anything you say. Your phone\'s own speech recognition turns it into text, on the phone itself where it can; where it can\'t, your phone may use Apple\'s or Google\'s speech service, as the keyboard\'s own dictation does.';

  @override
  String get manual_journalSavingSearchTitle => 'Saving and search';

  @override
  String get manual_journalSavingSearchContent => 'Your writing is kept on this phone, locked, until it reaches your journal. If you\'re offline, \"Not saved yet\" shows at the top; it saves by itself when you\'re back. If you changed the same part on another device, you\'ll be asked which to keep the next time you open the entry. To search your entries, tap the search circle at the top right, beside help: the bar at the top becomes the search field and the results fill the page (it needs a connection). Opening a result and coming back keeps your search. Cancel, or going back, closes it. Nothing you write is ever shared.';

  @override
  String get manual_journalReflectionsTitle => 'What the reflections are';

  @override
  String get manual_journalReflectionsSubtitle => 'Grounded in your own words, never a verdict';

  @override
  String get manual_journalAiScopeTitle => 'Sourced only from what you wrote';

  @override
  String get manual_journalAiScopeContent => 'After an entry with enough content, you may see a short, warm reflection — noticing a tone or a feeling that came through in your own words. It never diagnoses you, never tells you what to do, and never uses clinical labels.';

  @override
  String get manual_journalShortEntriesContent => 'Very short entries don\'t get a reflection — there\'s simply not enough there to say anything meaningful, so nothing is forced.';

  @override
  String get manual_journalPatternsTitle => 'Patterns across entries';

  @override
  String get manual_journalPatternsContent => 'Once you\'ve written a handful of entries, a Patterns view becomes available, gently pointing out themes that have shown up more than once across your writing — always sourced to specific entries, never invented.';

  @override
  String get manual_journalPlusTitle => 'With a plan';

  @override
  String get manual_journalPlusContent => 'Writing and search are free. Reflections and Patterns are part of Solo; any reflection you already have stays.';

  @override
  String get manual_journalSupportFirstTitle => 'When an entry sounds very hard';

  @override
  String get manual_journalSupportFirstContent => 'If an entry sounds like you may be going through something very hard, Attune doesn\'t write a reflection. It shows you a way to reach support instead. Only you see it, and nothing about it is kept.';

  @override
  String get manual_journalControlTitle => 'You\'re always in control';

  @override
  String get manual_journalControlSubtitle => 'Edit, delete, and nothing else';

  @override
  String get manual_journalEditTitle => 'Editing an entry';

  @override
  String get manual_journalEditContent => 'You can edit any entry at any time. Editing regenerates its reflection to match the new content — the old reflection is never left dangling on text you\'ve since changed.';

  @override
  String get manual_journalDeleteTitle => 'Deleting an entry';

  @override
  String get manual_journalDeleteContent => 'Deleting is permanent — you\'ll be asked to confirm first, and there\'s no way to undo it afterward. Once confirmed, the entry and its reflection are both gone.';

  @override
  String get manual_journalNoGamificationContentOn => 'There are no streaks and no badges. No reminders unless you set one. Writing here is entirely on your own terms.';

  @override
  String get manual_journalNoGamificationContentOff => 'There are no streaks, no badges, and no reminders nagging you to write. Writing here is entirely on your own terms.';

  @override
  String get manual_faqJournalWhoCanUseQuestion => 'Who can use the Reflection Journal?';

  @override
  String get manual_faqJournalWhoCanUseAnswer => 'Anyone. It\'s not tied to relationship status — single, waiting on a partner invite, or in an active relationship, the journal is always available to you.';

  @override
  String get manual_faqJournalWhyNeededQuestion => 'Why does Attune have a journal at all?';

  @override
  String get manual_faqJournalWhyNeededAnswer => 'Before this existed, anyone outside an active couple was routed toward Healing Mode by default — a journey built specifically for breakups. That left no real writing space for someone who\'s single by choice, waiting on a partner, or just wants to reflect on an ordinary day. The Reflection Journal fills that gap.';

  @override
  String get manual_faqJournalVsOtherAppsQuestion => 'Why use this instead of a journaling app from the App Store or Play Store?';

  @override
  String get manual_faqJournalPartnerSeesQuestion => 'Can my partner see what I write?';

  @override
  String get manual_faqJournalPartnerSeesAnswer => 'No, never. Entries are completely private to you and are never shown to a partner, used as evidence, or combined into any shared view.';

  @override
  String get manual_faqJournalNoReflectionQuestion => 'Why didn\'t I get a reflection on my entry?';

  @override
  String get manual_faqJournalNoReflectionAnswer => 'Very short entries don\'t get one — there simply isn\'t enough written to say something meaningful. Write a bit more and a reflection is more likely to appear.';

  @override
  String get manual_faqJournalEditReflectionQuestion => 'What happens to the reflection if I edit my entry?';

  @override
  String get manual_faqJournalEditReflectionAnswer => 'Editing regenerates the reflection to match your updated content, so it never stays attached to text you\'ve since changed.';

  @override
  String get manual_faqJournalDeleteUndoQuestion => 'Can I undo a deleted entry?';

  @override
  String get manual_faqJournalDeleteUndoAnswer => 'No — deletion is permanent once confirmed. You\'ll always be asked to confirm first, precisely because there\'s no way to bring it back afterward.';

  @override
  String get manual_faqJournalVsHealingQuestion => 'What\'s the difference between this and Healing Mode?';

  @override
  String get manual_faqJournalVsHealingAnswer => 'Healing Mode is a structured, multi-stage journey specifically for processing a breakup. The Reflection Journal is simpler, always available regardless of relationship status, and has no stages or eligibility requirements.';

  @override
  String get manual_faqJournalStreaksQuestion => 'Does the journal track streaks or remind me to write daily?';

  @override
  String get manual_faqJournalStreaksAnswerOn => 'No streaks or badges, and no reminders unless you set one (Your space → Remind me to write). Writing here is entirely optional and on your own schedule.';

  @override
  String get manual_faqJournalStreaksAnswerOff => 'No. There are no streaks, badges, or nagging reminders — writing here is entirely optional and on your own schedule.';

  @override
  String get manual_relationshipLifecycleTitle => 'Pausing, ending and your space';

  @override
  String get manual_relationshipLifecycleSubtitle => 'What happens to your shared space if you pause or end it';

  @override
  String get manual_lifecyclePauseTitle => 'Pausing';

  @override
  String get manual_lifecyclePauseSubtitle => 'Time out, without ending anything';

  @override
  String get manual_lifecyclePauseHowTitle => 'Either of you can pause';

  @override
  String get manual_lifecyclePauseHowContent => 'Go to Settings → \"Pause our shared space\". Your partner won\'t get a notification.';

  @override
  String get manual_lifecyclePauseWhatTitle => 'What a pause does';

  @override
  String get manual_lifecyclePauseWhatBullet1 => 'Chat becomes read-only for both of you: you can read, not send.';

  @override
  String get manual_lifecyclePauseWhatBullet2 => 'Stories and the story calendar are hidden for both of you until you resume.';

  @override
  String get manual_lifecyclePauseWhatBullet3 => 'Nothing new is shared — no reactions, places, ticks or \"here now\" signals.';

  @override
  String get manual_lifecyclePauseWhatBullet4 => 'Pending notifications and reminders for your space stop.';

  @override
  String get manual_lifecyclePauseWhatBullet5 => 'Calendar links keep working until the space ends.';

  @override
  String get manual_lifecyclePauseWhatBullet6 => 'Paint Ball, Word Hunt, Snakes and Ladders, Chess and Pool end; other games wait.';

  @override
  String get manual_lifecyclePauseDecideTitle => '30 days to decide';

  @override
  String get manual_lifecyclePauseDecideContent => 'Either of you can resume or end it within 30 days. The Chat screen shows how many days are left. If neither of you decides, the space ends on its own after 30 days.';

  @override
  String get manual_lifecycleEndTitle => 'Ending';

  @override
  String get manual_lifecycleEndSubtitle => 'Quietly, and with time to read';

  @override
  String get manual_lifecycleEndHowTitle => 'Either of you can end it, alone';

  @override
  String get manual_lifecycleEndHowContent => 'Go to Settings → \"End relationship\". Your partner won\'t get a notification. The next time they open Attune, they see a short note that the shared space has ended — with no reason and no way to reply.';

  @override
  String get manual_lifecycleEndWindowTitle => '30 days to read';

  @override
  String get manual_lifecycleEndWindowContent => 'After an ending, you can both still read your chat for 30 days. In that time you can download what you shared (Settings → Download my data).';

  @override
  String get manual_lifecycleEndStoriesTitle => 'Your stories';

  @override
  String get manual_lifecycleEndStoriesContent => 'Stories close for both of you when the space ends. In those 30 days you can download your own stories from Settings → Download my data, and delete them there any time. Sealing your side ends this at once: your stories leave your download and can\'t be fetched again, so download first if you want a copy.';

  @override
  String get manual_lifecycleEndSealTitle => 'Seal your side now';

  @override
  String get manual_lifecycleEndSealContent => 'If you don\'t want the 30 days, choose \"Seal my side now\". Your chat closes for you straight away and can\'t be opened again. It closes only for you — your partner keeps their 30 days unless they seal too. Download first if you want a copy.';

  @override
  String get manual_lifecycleEndHealingContent => 'After an ending, Healing is there to help you make sense of it, privately and at your own pace.';

  @override
  String get manual_lifecycleAfterTitle => 'After the 30 days';

  @override
  String get manual_lifecycleAfterSubtitle => 'Closed, then deleted';

  @override
  String get manual_lifecycleAfterListTitle => 'When a space closes';

  @override
  String get manual_lifecycleAfterListBullet1 => '30 days after an ending, or when you have both sealed.';

  @override
  String get manual_lifecycleAfterListBullet2 => 'Straight away if either of you starts a new relationship on Attune.';

  @override
  String get manual_lifecycleAfterDeleteTitle => 'Deleted after 12 months';

  @override
  String get manual_lifecycleAfterDeleteContent => 'A closed space is deleted 12 months after it closes, photos included. What stays is only yours: your own journal, check-ins, insights and Healing.';

  @override
  String get manual_lifecycleAfterNewContent => 'To start a new relationship on Attune, end your current one first. Opening someone else\'s invite while you are in an active or paused space won\'t accept it.';

  @override
  String get manual_faqLifecycleNotifyQuestion => 'Will my partner be notified if I pause or end?';

  @override
  String get manual_faqLifecycleNotifyAnswer => 'No. Neither a pause nor an ending sends a notification, text or email. They find out the next time they open Attune.';

  @override
  String get manual_faqLifecycleSealedQuestion => 'Does my partner know if I sealed my side?';

  @override
  String get manual_faqLifecycleSealedAnswer => 'No. Sealing closes the chat for you only, and nothing tells them you did it.';

  @override
  String get manual_faqLifecycleResumeQuestion => 'Can we undo an ending?';

  @override
  String get manual_faqLifecycleResumeAnswer => 'An ending can\'t be undone. A pause can be resumed by either of you within its 30 days.';

  @override
  String get manual_faqLifecyclePreviousQuestion => 'Where do I find a chat that has ended?';

  @override
  String get manual_faqLifecyclePreviousAnswer => 'During its 30 days it is under Previous relationships, read-only. Once it closes it is no longer shown.';

  @override
  String get manual_safetyCheckTitle => 'Private safety check-in';

  @override
  String get manual_safetyCheckSubtitle => 'Four questions about how safe you feel — only you ever see it';

  @override
  String get manual_safetyCheckWhatTitle => 'What it is';

  @override
  String get manual_safetyCheckWhatSubtitle => 'A short, private check-in';

  @override
  String get manual_safetyCheckQuestionsTitle => 'Four questions, three answers';

  @override
  String get manual_safetyCheckQuestionsContent => 'Four short questions about how safe you feel in your relationship. Each one can be answered Yes, No or Prefer not to say. It takes under a minute.';

  @override
  String get manual_safetyCheckWhereTitle => 'Where you\'ll find it';

  @override
  String get manual_safetyCheckWhereBullet1 => 'In Safety resources, any time.';

  @override
  String get manual_safetyCheckWhereBullet2 => 'In Pulse, offered every 90 days.';

  @override
  String get manual_safetyCheckWhereBullet3 => 'Once, at the end of the second set of getting-to-know-you questions.';

  @override
  String get manual_safetyCheckSkipContent => 'You can skip it whenever it is offered. Skipping changes nothing.';

  @override
  String get manual_safetyCheckPrivateTitle => 'Completely private';

  @override
  String get manual_safetyCheckPrivateSubtitle => 'Not your partner, not a score, not stored';

  @override
  String get manual_safetyCheckPrivateListBullet1 => 'Your answers are never stored — not by your partner, not by Attune.';

  @override
  String get manual_safetyCheckPrivateListBullet2 => 'Your partner is never told you took it, or what you said.';

  @override
  String get manual_safetyCheckPrivateListBullet3 => 'It is never part of Pulse, the monthly readout or any score.';

  @override
  String get manual_safetyCheckPrivateListBullet4 => 'The row that offers it looks the same whatever you answered.';

  @override
  String get manual_safetyCheckAfterTitle => 'What happens after';

  @override
  String get manual_safetyCheckAfterContent => 'If any answer is Yes, you\'ll see support options straight away, once. If you chose Prefer not to say for all four, you\'ll see a simple link to support. Otherwise you just see a thank-you.';

  @override
  String get manual_safetyCheckEmergencyContent => 'This check-in is not an emergency service. If you are in danger right now, call your local emergency number.';

  @override
  String get manual_safetyCheckOutsideTitle => 'A trained outside perspective';

  @override
  String get manual_safetyCheckOutsideSubtitle => 'What couples counselling is, and how to find it';

  @override
  String get manual_safetyCheckOutsideWhatTitle => 'A resource, never a recommendation';

  @override
  String get manual_safetyCheckOutsideWhatContent => 'A short page about what couples counselling is, what to look for in someone, and how to find support where you live. It is reachable from Pulse, Settings, the Understand feature and the \"In a hard moment\" tools. Attune never tells you that your relationship \"needs\" it.';

  @override
  String get manual_faqSafetyCheckPartnerQuestion => 'Can my partner find out I took the check-in?';

  @override
  String get manual_faqSafetyCheckPartnerAnswer => 'No. Nothing on their phone changes, and nothing they can open shows whether you took it or what you answered. Your answers themselves are never saved anywhere.';

  @override
  String get manual_faqSafetyCheckAgainQuestion => 'Can I take it again?';

  @override
  String get manual_faqSafetyCheckAgainAnswer => 'Yes, whenever you like, from Safety resources. Pulse offers it again every 90 days.';

  @override
  String get manual_faqSafetyCheckPausedQuestion => 'Can I take it while our relationship is paused?';

  @override
  String get manual_faqSafetyCheckPausedAnswer => 'Yes. The check-in is about you, so it is open while a relationship is active or paused.';

  @override
  String get manual_safetyTitle => 'Safety & Support Resources';

  @override
  String get manual_safetySubtitle => 'Quiet, private support — always available, never advertised loudly';

  @override
  String get manual_safetyWhatItIsTitle => 'What this is';

  @override
  String get manual_safetyWhatItIsSubtitle => 'Quiet routing to real help, honestly limited';

  @override
  String get manual_safetyIntroTitle => 'Support resources, not monitoring';

  @override
  String get manual_safetyIntroContent => 'Attune includes a quiet safety net: if certain concerning language appears in a message you receive, support resources may quietly become available to you — with no accusation made, and no action taken against your partner.';

  @override
  String get manual_safetyHonestLimitsContent => 'This is a best-effort resource-routing feature, not human monitoring, a clinical assessment, or emergency dispatch. It cannot promise to catch everything, and it cannot contact help on your behalf — you always stay in control of what happens next.';

  @override
  String get manual_safetyRecipientOnlyTitle => 'Only ever routed to you';

  @override
  String get manual_safetyRecipientOnlyContent => 'If this system ever surfaces resources, it\'s always to the person receiving a message, never the sender. Your partner is never told a match happened, never notified, and nothing about the delivery of that message looks any different to them.';

  @override
  String get manual_safetyNoPunishmentTitle => 'What never happens';

  @override
  String get manual_safetyNoPunishmentSubtitle => 'No accusation, no penalty, ever';

  @override
  String get manual_safetyNoActionListBullet1 => 'No message is ever blocked, delayed, or modified.';

  @override
  String get manual_safetyNoActionListBullet2 => 'No account is locked, restricted, or reported automatically.';

  @override
  String get manual_safetyNoActionListBullet3 => 'The copy you see never says a partner is abusive or dangerous.';

  @override
  String get manual_safetyNoActionListBullet4 => 'Dismissing a resource screen never weakens future protection for you.';

  @override
  String get manual_safetyNoActionListBullet5 => 'Nothing here is ever used to train an AI model.';

  @override
  String get manual_safetyFreeAccessContent => 'Support resources and Quick Exit are always free — never behind a paywall, never gated by relationship status.';

  @override
  String get manual_safetyResourcesScreenTitle => 'The Support Resources screen';

  @override
  String get manual_safetyResourcesScreenSubtitle => 'Available any time, with or without a trigger';

  @override
  String get manual_safetyManualAccessTitle => 'You can open it whenever you want';

  @override
  String get manual_safetyManualAccessContent => 'This screen isn\'t only reachable when something triggers it — you can open it manually any time from Settings, no explanation needed and nothing logged as unusual.';

  @override
  String get manual_safetyCallingConfirmTitle => 'Confirmed before anything happens';

  @override
  String get manual_safetyCallingConfirmContent => 'The app never auto-dials a number or opens a website on your behalf — you\'re always asked to confirm first. It will also gently remind you that calls or browsing history may be visible if you\'re on a shared or monitored device.';

  @override
  String get manual_safetyResourcesByCountryTitle => 'Help for where you are';

  @override
  String get manual_safetyResourcesByCountryContent => 'Support resources shows checked helplines for your country, with emergency numbers first. Apart from emergency numbers, help that isn\'t the police is marked \"Not the police\". If we don\'t have a checked list for your country yet, \"Find a helpline\" opens an international directory. You can change the country; your choice isn\'t saved on your phone. It works offline too.';

  @override
  String get manual_safetyNoEraseClaimContent => 'Attune cannot promise to erase evidence of your internet or call activity on a device — please keep that in mind if a device you\'re using isn\'t fully private to you.';

  @override
  String get manual_safetyQuickExitTitle => 'Quick Exit';

  @override
  String get manual_safetyQuickExitSubtitle => 'Leave the app instantly, from anywhere';

  @override
  String get manual_safetyQuickExitHowTitle => 'How to trigger it';

  @override
  String get manual_safetyQuickExitHowContent => 'From any screen in the app, triple-tap the top centre of the screen within about two seconds to leave at once. Attune shows a neutral, unbranded screen, and on Android it also closes. It works even offline.';

  @override
  String get manual_safetyQuickExitButtonContent => 'There\'s also a clearly labeled \"Quick exit\" button on the Support Resources screen itself, for anyone who prefers a visible button over the gesture.';

  @override
  String get manual_safetyPinTitle => 'Returning to the app afterward';

  @override
  String get manual_safetyPinContent => 'You can set a Safety PIN in Settings → Safety PIN, or from Support Resources. After a quick exit, Attune asks for it before it opens again, and you can choose to be asked every time Attune opens. If you forget it, sign out and sign back in with your phone number. Nothing is erased. Without a PIN, a quick exit signs you out instead.';

  @override
  String get manual_safetyQuickExitClearsContent => 'Quick exit also empties Attune\'s home-screen and lock-screen cards and clears the map\'s saved images and your home area from this phone.';

  @override
  String get manual_safetyAppSwitcherTitle => 'App switcher privacy';

  @override
  String get manual_safetyAppSwitcherContent => 'Separately from Quick Exit, Attune covers sensitive content with a neutral image whenever you switch away to another app, so a glance at your app switcher doesn\'t reveal what you were looking at.';

  @override
  String get manual_safetyAppIconTitle => 'A plain app icon';

  @override
  String get manual_safetyAppIconContent => 'Settings → App icon changes Attune\'s icon on your home screen to a plain one; its name stays the same. An iPhone or iPad shows a message when it changes. On Android your phone may close Attune while it changes, and the icon may move or leave your home screen; it stays in your app list. Quick exit and signing out never change it back: only you do, in App icon.';

  @override
  String get manual_faqSafetyPartnerNotifiedQuestion => 'If resources appear for me, does my partner get told anything?';

  @override
  String get manual_faqSafetyPartnerNotifiedAnswer => 'No, never. Your partner is never notified, and nothing about how their message was delivered changes in any way they could notice.';

  @override
  String get manual_faqSafetyActionTakenQuestion => 'Does anything happen to my partner\'s account if this triggers?';

  @override
  String get manual_faqSafetyActionTakenAnswer => 'No. No message is blocked, no account is locked or reported, and no automatic action is taken against anyone. This feature only ever routes quiet support resources to you.';

  @override
  String get manual_faqSafetyGuaranteeQuestion => 'Can I rely on this to always catch a dangerous message?';

  @override
  String get manual_faqSafetyGuaranteeAnswer => 'No — please don\'t treat it that way. This is a best-effort feature with real limits, not comprehensive monitoring, a clinical assessment, or an emergency service. If you\'re in immediate danger, contact local emergency services directly.';

  @override
  String get manual_faqSafetyAccessAnytimeQuestion => 'Can I open the resources screen without something triggering it?';

  @override
  String get manual_faqSafetyAccessAnytimeAnswer => 'Yes — it\'s always available manually from Settings, any time, for any reason. You don\'t need a trigger to use it.';

  @override
  String get manual_faqSafetyDismissEffectQuestion => 'If I dismiss the resources screen, does that turn off future protection?';

  @override
  String get manual_faqSafetyDismissEffectAnswer => 'No. Dismissing only closes that particular screen — it never disables detection or weakens protection for you going forward.';

  @override
  String get manual_faqSafetyQuickExitPinQuestion => 'What does the Safety PIN do?';

  @override
  String get manual_faqSafetyQuickExitPinAnswer => 'It stops someone who picks up your phone after a quick exit from opening Attune. It is separate from your phone\'s lock, fingerprint or face. Set it in Settings → Safety PIN. Too many wrong tries make Attune wait before the next one. If you forget it, sign out and sign back in with your phone number.';

  @override
  String get manual_faqSafetyEraseHistoryQuestion => 'Can Attune erase my browsing or call history?';

  @override
  String get manual_faqSafetyEraseHistoryAnswer => 'No — Attune cannot make claims about erasing evidence of activity on your device. If you\'re concerned about a shared or monitored device, please keep that limitation in mind.';

  @override
  String get manual_faqSafetySignedInQuestion => 'Can I see where my account is signed in?';

  @override
  String get manual_faqSafetySignedInAnswer => 'Yes. Settings → Where you\'re signed in lists every phone signed in to your account. You can sign out all the others at once; it can take up to an hour for another phone to notice.';

  @override
  String get manual_shareAWinTitle => 'Share a win';

  @override
  String get manual_shareAWinSubtitle => 'Good news, big or small — and a nudge for your partner to ask about it';

  @override
  String get manual_winHowTitle => 'Sharing good news';

  @override
  String get manual_winHowSubtitle => 'A moment worth celebrating';

  @override
  String get manual_winWhereTitle => 'Where to find it';

  @override
  String get manual_winWhereContent => 'In Chat, tap the heart at the top, then Quick actions, and choose \"Share a win\"; or tap + in Planning → Calendar and choose \"Share a win\". Write what happened in a few words and, if you like, add a note.';

  @override
  String get manual_winPartnerTitle => 'What your partner sees';

  @override
  String get manual_winPartnerContent => 'The win also appears in your chat with a small trophy, and under it your partner can tap \"What was the best part?\" to start a reply they can edit. For three days, they also see a card on their Together screen that says you shared a win. There is no push notification.';

  @override
  String get manual_winMomentTitle => 'Kept with your moments';

  @override
  String get manual_winMomentContent => 'The win is saved as one of your shared moments, so it stays part of your story together.';

  @override
  String get manual_winTipContent => 'How a partner responds to good news matters as much as how they respond to bad news. Asking \"what was the best part?\" is the whole point of the card.';

  @override
  String get manual_faqWinQuietQuestion => 'Why can\'t I see my partner\'s win card?';

  @override
  String get manual_faqWinQuietAnswer => 'Cards show for three days. If you\'ve turned on Quiet for a while, celebration cards stay hidden until it ends.';

  @override
  String get manual_snakesAndLaddersTitle => 'Snakes and Ladders';

  @override
  String get manual_snakesAndLaddersSubtitle => 'No questions, just a die';

  @override
  String get manual_snlBoardTitle => 'The board';

  @override
  String get manual_snlBoardSubtitle => 'A hundred squares, ladders and snakes';

  @override
  String get manual_snlIntroTitle => 'Take turns rolling one die';

  @override
  String get manual_snlIntroContent => 'You and your partner take turns rolling one die, and your token moves that many squares up a board of 100. Land at the foot of a ladder and you climb to its top; land on a snake\'s head and you slide down to its tail.';

  @override
  String get manual_snlTokensTitle => 'Your token and your partner\'s';

  @override
  String get manual_snlTokensContent => 'You are a yellow disc and your partner a blue diamond. Under where each token is, one line says what the last roll did and one says whose roll it is.';

  @override
  String get manual_snlNoClockContent => 'There is no clock. Roll whenever you like.';

  @override
  String get manual_snlPlayingTitle => 'Playing a game';

  @override
  String get manual_snlPlayingSubtitle => 'From the invitation to 100';

  @override
  String get manual_snlInviteTitle => 'Starting a game';

  @override
  String get manual_snlInviteContent => 'Tap Play on Snakes and Ladders\' page to invite your partner; a card for the game appears in your chat. Whoever joins has the opening roll. Until your partner joins you can cancel the invitation. When your partner invites you, you can join the game or tap Not now.';

  @override
  String get manual_snlRollTitle => 'A roll';

  @override
  String get manual_snlRollContent => 'On your turn, pull the die down and let go. The further you pull, the more it tumbles before it lands. The number it lands on is still pure chance. Then your token walks square by square, and climbs a ladder or slides down a snake.';

  @override
  String get manual_snlReplayTitle => 'Your partner\'s move';

  @override
  String get manual_snlReplayContent => 'Your partner\'s move plays on your phone when it arrives, and once more when you open the game after they rolled. A tap ends the replay. Your own last roll is never replayed.';

  @override
  String get manual_snlExactTitle => 'The exact number for 100';

  @override
  String get manual_snlExactContent => 'You need the exact number to land on 100. Roll more and your token turns back from 100. From square 94 on, the line that says whose roll it is gives you the exact number you need.';

  @override
  String get manual_snlResultTitle => 'Reaching 100';

  @override
  String get manual_snlResultSubtitle => 'Said the same way to each of you';

  @override
  String get manual_snlResultWhatTitle => 'The result';

  @override
  String get manual_snlResultWhatContent => 'The game ends when one of you reaches 100. The result says \"You reached 100\" or names your partner, the same for each of you but for the name. It also shows what the last roll did, how many rolls the game took, and the final board.';

  @override
  String get manual_snlResultAgainTitle => 'Play again and Past games';

  @override
  String get manual_snlResultAgainContent => 'Play again starts a new game; if your partner has already started the next one, it opens that. On Snakes and Ladders\' page, See the last game opens the latest result, and Past games lists your finished games.';

  @override
  String get manual_snlLeavingTitle => 'Ending a game';

  @override
  String get manual_snlLeavingSubtitle => 'It ends for you and your partner';

  @override
  String get manual_snlEndGameTitle => 'End this game';

  @override
  String get manual_snlEndGameContent => 'While a game is in play, End this game in the settings (the gear) asks first, then ends the game for you and your partner. Nobody reaches 100, and the game shows how far each of you got.';

  @override
  String get manual_faqSnlScoreQuestion => 'Does the game keep score?';

  @override
  String get manual_faqSnlScoreAnswer => 'No. The result says who reached 100, and it reads the same for each of you but for the name.';

  @override
  String get manual_faqSnlFirstRollQuestion => 'Who rolls first?';

  @override
  String get manual_faqSnlFirstRollAnswer => 'Whoever joins the game has the opening roll.';

  @override
  String get manual_faqSnlMissedMoveQuestion => 'I wasn\'t watching when my partner rolled. Can I see it?';

  @override
  String get manual_faqSnlMissedMoveAnswer => 'Yes. Their move plays once more when you open the game after they rolled. A tap ends the replay.';

  @override
  String get manual_streaksTitle => 'Streaks';

  @override
  String get manual_streaksSubtitle => 'Quick camera moments your partner sees once, then they are gone';

  @override
  String get manual_streakSendTitle => 'Sending a streak';

  @override
  String get manual_streakSendSubtitle => 'Hold, record, send';

  @override
  String get manual_streakWhereTitle => 'Where to find it';

  @override
  String get manual_streakWhereContent => 'In Chat, with the message box empty, tap the camera next to it. Tap to take a photo, or press and hold to record a video. Long videos are split into parts of up to 60 seconds.';

  @override
  String get manual_streakReviewTitle => 'Look before you send';

  @override
  String get manual_streakReviewContent => 'You see what you recorded before it goes. Send it, or cancel and nothing is sent.';

  @override
  String get manual_streakNotSentTitle => 'If it does not send';

  @override
  String get manual_streakNotSentContent => 'On a weak connection the streak keeps trying. If it cannot send, it shows \"Not sent\" with Retry, so you always know it did not reach your partner.';

  @override
  String get manual_streakViewTitle => 'Seen once, then gone';

  @override
  String get manual_streakViewSubtitle => 'What your partner gets';

  @override
  String get manual_streakOnceTitle => 'One view by default';

  @override
  String get manual_streakOnceContent => 'Your partner can watch a streak once. A view only counts once the photo or video is actually on their screen, so a slow connection never uses it up.';

  @override
  String get manual_streakReplaysTitle => 'Replays, if you allow them';

  @override
  String get manual_streakReplaysContent => 'Turn on Allow streak replays in chat settings and your partner can watch each streak you send up to 3 times.';

  @override
  String get manual_streakWindowTitle => 'A 30-minute window';

  @override
  String get manual_streakWindowContent => 'Once your partner opens a streak, any views left can be used within the next 30 minutes. After that it reads \"Opened\" and can no longer be played.';

  @override
  String get manual_streakGoneTitle => 'Not kept';

  @override
  String get manual_streakGoneContent => 'When a streak has been watched or its time is up, the photo or video is deleted from Attune. Streaks are not part of Download my data.';

  @override
  String get manual_streakTipContent => 'A streak is for the moment itself. For something you both want to keep, send a photo or video instead.';

  @override
  String get manual_faqStreakExpiredQuestion => 'Why does a streak say \"Expired\"?';

  @override
  String get manual_faqStreakExpiredAnswer => 'It was opened but never shown, for example on a bad connection, and its 30 minutes ran out. Nobody saw it, and it cannot be played any more.';

  @override
  String get manual_faqStreakRewatchQuestion => 'Can I watch a streak I sent?';

  @override
  String get manual_faqStreakRewatchAnswer => 'Yes, until your partner opens it. After that it is theirs to watch, within the same limits.';

  @override
  String get manual_thirtySixQuestionsTitle => '36 Questions';

  @override
  String get manual_thirtySixQuestionsSubtitle => 'A guided journey toward closeness, one chapter at a time';

  @override
  String get manual_tsqWhatItIsTitle => 'What it is';

  @override
  String get manual_tsqWhatItIsSubtitle => 'Based on a well-known closeness study';

  @override
  String get manual_tsqIntroTitle => 'Three chapters, thirty-six questions';

  @override
  String get manual_tsqIntroContent => 'This journey adapts a well-known 1997 psychology study designed to build closeness through structured conversation. It\'s organized into 3 chapters of 12 questions each, moving gradually from light and easy to genuinely vulnerable.';

  @override
  String get manual_tsqChaptersTitle => 'The three chapters';

  @override
  String get manual_tsqChaptersBullet1 => '**Chapter 1 — Warm Up:** Light, easy questions — preferences, memories, everyday closeness.';

  @override
  String get manual_tsqChaptersBullet2 => '**Chapter 2 — Deeper:** Values, family, emotional needs, hopes, and what makes you feel seen.';

  @override
  String get manual_tsqChaptersBullet3 => '**Chapter 3 — Vulnerable:** Fear, loss, healing, the future, trust, and truly being known.';

  @override
  String get manual_tsqBoundariesContent => 'This journey never asks you to disclose past trauma or abuse, list what you dislike about your partner, or make a commitment decision. It\'s built to deepen understanding, not extract confession.';

  @override
  String get manual_tsqPlayingTitle => 'How a chapter works';

  @override
  String get manual_tsqPlayingSubtitle => 'Answer, then reveal together';

  @override
  String get manual_tsqAnsweringTitle => 'Writing your answers';

  @override
  String get manual_tsqAnsweringContent => 'Each question gets a written answer — a sentence or two is plenty, up to 400 characters. Your partner only sees your answer once you\'ve both submitted for that question.';

  @override
  String get manual_tsqWaitingTitle => 'Waiting and the reveal';

  @override
  String get manual_tsqWaitingContent => 'You answer at your own pace: after an answer, Next question takes you straight on, without waiting for your partner. Each question\'s answers open as soon as you have both answered it, never before. Answers that opened while you were on a later question are shown first, one at a time, the next time you play.';

  @override
  String get manual_tsqSkipTitle => 'Skipping a question';

  @override
  String get manual_tsqSkipContent => 'Each chapter has two skips, shared by you and your partner. A question can\'t be skipped once your partner has answered it.';

  @override
  String get manual_tsqCeremonyTitle => 'Finishing a chapter';

  @override
  String get manual_tsqCeremonyContent => 'Completing all 12 questions in a chapter shows a short completion moment, sometimes with a gentle observation about a theme that came up in your answers — always warm, never a verdict on your relationship.';

  @override
  String get manual_tsqOptInTitle => 'Going deeper is always a choice';

  @override
  String get manual_tsqOptInSubtitle => 'Both of you decide, every time';

  @override
  String get manual_tsqMutualOptinTitle => 'Fresh consent for every chapter';

  @override
  String get manual_tsqMutualOptinContent => 'Finishing a chapter never moves you into the next one by itself. To go on, one of you invites the other to the next chapter — the app asks first — and the chapter begins when your partner joins.';

  @override
  String get manual_tsqOrderContent => 'Chapters unlock in order — you can\'t jump ahead to Chapter 3\'s vulnerable questions without genuinely completing Chapters 1 and 2 first. The gradual pace is part of how this journey is designed to work.';

  @override
  String get manual_tsqReflectionTitle => 'The journey reflection';

  @override
  String get manual_tsqReflectionSubtitle => 'A gentle summary, only when there\'s enough to say';

  @override
  String get manual_tsqReflectionWhatTitle => 'A thread across your answers';

  @override
  String get manual_tsqReflectionWhatContent => 'After all three chapters are complete, you may see a short reflection pointing at a theme that showed up across your answers — written warmly, grounded in what you both actually wrote, never a diagnosis of your relationship.';

  @override
  String get manual_tsqReflectionOptionalContent => 'This reflection only appears when there\'s genuinely enough material to say something meaningful and specific. If there isn\'t, you may not see one at all — that\'s intentional, so nothing gets said that isn\'t really grounded in what you wrote.';

  @override
  String get manual_tsqJourneyTitle => 'Your journey';

  @override
  String get manual_tsqJourneySubtitle => 'The chapters, your answers, and ending it';

  @override
  String get manual_tsqLandingRowsTitle => 'The chapters as they stand';

  @override
  String get manual_tsqLandingRowsContent => '36 Questions\' page shows the three chapters as they stand — Start here, In progress, Completed or Next — and Your journey once you\'ve begun. Its button says Play, Join, Your turn, or Waiting for followed by your partner\'s name (Waiting for your partner when the name isn\'t known).';

  @override
  String get manual_tsqYourJourneyTitle => 'Your journey and the chapters\' answers';

  @override
  String get manual_tsqYourJourneyContent => 'Your journey lists the three chapters with what each offers. A chapter\'s answers can be read during and after it: your partner\'s answer shows only once you\'ve each answered, and you can remove your own answer after a confirmation.';

  @override
  String get manual_tsqEndJourneyContent => 'End journey, in the settings of a chapter in play and on Your journey, asks first. It ends the journey for you and your partner, and the chapter in play with it. A new journey starts again from Chapter 1.';

  @override
  String get manual_faqTsqLengthQuestion => 'How long does this journey take?';

  @override
  String get manual_faqTsqLengthAnswer => 'Each chapter is about 20 minutes, and there are 3 chapters. There\'s no time pressure between chapters — you can take a break for a day, a week, or longer, and pick up right where you left off once you\'re both ready.';

  @override
  String get manual_faqTsqSkipPenaltyQuestion => 'What happens if I skip a question?';

  @override
  String get manual_faqTsqSkipPenaltyAnswer => 'A new question takes its place, with no penalty or note attached. A chapter has two skips, shared by you and your partner, and a question your partner has already answered can\'t be skipped.';

  @override
  String get manual_faqTsqOneJourneyQuestion => 'Can we start a second journey while one is in progress?';

  @override
  String get manual_faqTsqOneJourneyAnswer => 'No — a relationship can only have one 36 Questions journey in progress at a time. You\'ll need to finish or end the current one before starting another.';

  @override
  String get manual_faqTsqTraumaQuestion => 'Will this journey ask about past trauma or abuse?';

  @override
  String get manual_faqTsqTraumaAnswer => 'No. Questions that push toward disclosing trauma, listing grievances about your partner, or making a commitment decision are explicitly excluded from every chapter, by design.';

  @override
  String get manual_faqTsqReflectionMissingQuestion => 'Why didn\'t we get a journey reflection at the end?';

  @override
  String get manual_faqTsqReflectionMissingAnswer => 'A reflection only appears when there\'s enough usable material across your answers to say something genuinely grounded and specific. If several answers were skipped or removed, the reflection may not appear — that\'s intentional, not an error.';

  @override
  String get manual_faqTsqAdvanceAutomaticQuestion => 'Does the next chapter start automatically when we finish one?';

  @override
  String get manual_faqTsqAdvanceAutomaticAnswer => 'No. Every chapter requires both of you to explicitly choose to continue — nothing advances on its own. You\'re always free to stop after any chapter.';

  @override
  String get manual_thisOrThatTitle => 'This or That';

  @override
  String get manual_thisOrThatSubtitle => 'Fast, fun binary choices — see how you match';

  @override
  String get manual_totHowItWorksTitle => 'How it works';

  @override
  String get manual_totHowItWorksSubtitle => 'Ten quick questions, no wrong answers';

  @override
  String get manual_totIntroTitle => 'Answer all ten, then see if you match';

  @override
  String get manual_totIntroContent => 'A game is ten simple either-or questions, like \"Pizza or Pasta?\" You each answer all ten on your own phone, in your own time, then lock your answers in. Neither of you sees the other\'s picks until you have both locked in. Then the reveal turns every answer over, one question at a time, and shows where you matched.';

  @override
  String get manual_totLengthTitle => 'Quick by design';

  @override
  String get manual_totLengthContent => 'A full game is 10 questions, usually around 5 minutes — short enough to play during a coffee break, with no pressure to get things \"right.\" There are no wrong answers here.';

  @override
  String get manual_totChangeAnswerContent => 'Before you lock in, you can change any answer: the review lists all ten, and tapping one takes you back to it. Once you have locked in, your answers stay as they are.';

  @override
  String get manual_totLandingTitle => 'Starting a game';

  @override
  String get manual_totLandingSubtitle => 'This or That\'s page';

  @override
  String get manual_totTonesTitle => 'Five tones';

  @override
  String get manual_totTonesContent => 'On This or That\'s page, pick a tone to start a game:';

  @override
  String get manual_totTonesBullet1 => '**Connecting:** Easy questions that bring you closer.';

  @override
  String get manual_totTonesBullet2 => '**Romantic:** Soft, affectionate, and a little dreamy.';

  @override
  String get manual_totTonesBullet3 => '**Playful:** Silly choices and surprising debates.';

  @override
  String get manual_totTonesBullet4 => '**Spicy:** Flirty choices with extra heat.';

  @override
  String get manual_totTonesBullet5 => '**Intimate:** Deeper adult questions, with consent.';

  @override
  String get manual_totIntimateContent => 'Intimate first asks you to choose it together: the tone includes adult questions for committed couples, and your partner will also be asked before the game begins.';

  @override
  String get manual_totLandingRowsTitle => 'Your questions and Past games';

  @override
  String get manual_totLandingRowsContent => 'Your questions holds the questions you write yourself. Past games lists your finished games.';

  @override
  String get manual_totChoosingSourceTitle => 'Your questions in a game';

  @override
  String get manual_totChoosingSourceSubtitle => 'Shared questions join the ten';

  @override
  String get manual_totSourceTurnTitle => 'How the ten are chosen';

  @override
  String get manual_totSourceTurnContent => 'When your partner accepts a game, the ten questions are dealt for the tone you picked. Up to three of them can be questions one of you wrote and shared for that tone; the rest come from the preset deck.';

  @override
  String get manual_totCustomQuestionsTitle => 'Writing your own questions';

  @override
  String get manual_totCustomQuestionsSubtitle => 'Make the game personal';

  @override
  String get manual_totCustomWhatTitle => 'Two options, your way';

  @override
  String get manual_totCustomWhatContent => 'You can create your own binary question with two custom options (and optional emoji for each) to make the game feel personal to your relationship — inside jokes, shared memories, anything you like.';

  @override
  String get manual_totCustomSharingTitle => 'Sharing and privacy';

  @override
  String get manual_totCustomSharingContent => 'By default, a custom question you create is shared with your partner so it can come up during play. You can choose to make one private instead, keeping it just for your own reference.';

  @override
  String get manual_totEndingTitle => 'Finishing a session';

  @override
  String get manual_totEndingSubtitle => 'Your match count, and one moment worth remembering';

  @override
  String get manual_totEndScreenTitle => 'The end screen';

  @override
  String get manual_totEndScreenContent => 'After the reveal, you\'ll see how many times you matched, plus one \"most interesting pick\" — usually the question where your answers differed most, or an especially memorable one. From there you can play again or try another game.';

  @override
  String get manual_totOneActiveContent => 'You can have one This or That game with your partner at a time. While it\'s under way, This or That\'s page hides the tones, and its button opens the game in progress.';

  @override
  String get manual_totReminderTitle => 'Send a reminder';

  @override
  String get manual_totReminderSubtitle => 'A gentle nudge, only in This or That';

  @override
  String get manual_totReminderWhenTitle => 'When you can send one';

  @override
  String get manual_totReminderWhenContent => 'This or That is the only game with a reminder. When you\'ve locked in your answers and your partner hasn\'t, Send a reminder appears on This or That\'s page two hours after you locked in; the waiting screen offers the same nudge. Once one is sent, it isn\'t offered again for four hours.';

  @override
  String get manual_totReminderWordsContent => 'The reminder is sent to your partner as a notification that says only \"Your move\" and \"A game is waiting for you.\" — not the game, not your name, not the question, not your pick.';

  @override
  String get manual_faqTotSeePartnerFirstQuestion => 'Can I see my partner\'s answer before I pick mine?';

  @override
  String get manual_faqTotSeePartnerFirstAnswer => 'No — you each answer all ten on your own, and your partner\'s answers stay hidden until you have both locked in. That keeps your picks genuinely your own.';

  @override
  String get manual_faqTotChangeMindQuestion => 'Can I change my answer after picking?';

  @override
  String get manual_faqTotChangeMindAnswer => 'Yes, until you lock in. The review lists all ten answers; tap one to change it. Once you lock in, your answers stay as they are.';

  @override
  String get manual_faqTotLowMatchQuestion => 'What if we don\'t match very often?';

  @override
  String get manual_faqTotLowMatchAnswer => 'That\'s completely normal, and there\'s no penalty for it. This or That isn\'t about scoring high — differing answers are often the most interesting conversation starters.';

  @override
  String get manual_faqTotCustomDefaultQuestion => 'Are my custom questions shared with my partner automatically?';

  @override
  String get manual_faqTotCustomDefaultAnswer => 'By default, yes — custom questions are shared so they can appear during play. You can mark one as private if you\'d rather keep it to yourself.';

  @override
  String get manual_faqTotSecondGameQuestion => 'Can we play a second game while one is already going?';

  @override
  String get manual_faqTotSecondGameAnswer => 'Not for This or That — only one game can be under way with your partner at a time. While it is, This or That\'s page hides the tones, and its button opens the game in progress.';

  @override
  String get manual_togetherTitle => 'Together calendar';

  @override
  String get manual_togetherSubtitle => 'Your dates, rituals and plans — suggested, never imposed';

  @override
  String get manual_togetherWhatTitle => 'What you\'ll see';

  @override
  String get manual_togetherWhatSubtitle => 'Planning → Calendar';

  @override
  String get manual_togetherSectionsTitle => 'From today to your story';

  @override
  String get manual_togetherSectionsBullet1 => '**Needs you:** suggestions waiting for your answer, to-dos nobody has taken, polls to vote on.';

  @override
  String get manual_togetherSectionsBullet2 => '**Today and This week:** what\'s planned, and when you\'re both free.';

  @override
  String get manual_togetherSectionsBullet3 => '**Rituals:** the regular things you\'ve agreed to, like a weekly date night.';

  @override
  String get manual_togetherSectionsBullet4 => '**Coming up:** birthdays, anniversaries and plans ahead.';

  @override
  String get manual_togetherSectionsBullet5 => '**Our story:** recent moments and \"On this day\" from earlier years.';

  @override
  String get manual_togetherSwitchTitle => 'Agenda or Month';

  @override
  String get manual_togetherSwitchContent => 'Switch between a running list and a month view at the top.';

  @override
  String get manual_togetherSuggestTitle => 'Suggesting, not deciding';

  @override
  String get manual_togetherSuggestSubtitle => 'Anything that involves your partner is a proposal';

  @override
  String get manual_togetherProposalsTitle => 'Proposals';

  @override
  String get manual_togetherProposalsContent => 'Suggest a plan with up to three times; your partner picks one or declines. A suggestion nobody answers quietly expires after 7 days.';

  @override
  String get manual_togetherRitualsTitle => 'Rituals';

  @override
  String get manual_togetherRitualsContent => 'Agree once on a weekly or fortnightly ritual and it fills itself in ahead. Either of you can skip a week, move it, pause it or end it.';

  @override
  String get manual_togetherNoScoresContent => 'No streaks, badges or counts — skipping a ritual is never held against anyone.';

  @override
  String get manual_togetherSettingsTitle => 'Calendar preferences';

  @override
  String get manual_togetherSettingsSubtitle => 'Everything is off until you turn it on';

  @override
  String get manual_togetherSettingsListTitle => 'Your choices';

  @override
  String get manual_togetherSettingsListBullet1 => '**Morning summary:** one note at 8am when something involves you.';

  @override
  String get manual_togetherSettingsListBullet2 => '**Free time together:** shows when you\'re both free. Only the fact that you\'re busy leaves your phone — never titles, places or people.';

  @override
  String get manual_togetherSettingsListBullet3 => '**Home screen and lock screen:** show your next plan discreetly. Anyone who sees your phone can see it; quick exit clears it.';

  @override
  String get manual_togetherSettingsListBullet4 => '**Your phone\'s calendar or a calendar link:** add your plans to Google, Apple or Outlook. Titles and places stay hidden unless you turn them on.';

  @override
  String get manual_togetherLinkPrivateContent => 'Anyone with your calendar link can see your Together calendar, so keep it to yourself. You can get a new link or turn it off any time; ending a relationship turns both links off.';

  @override
  String get manual_faqTogetherPrivateEventQuestion => 'Can I add something my partner can\'t see?';

  @override
  String get manual_faqTogetherPrivateEventAnswer => 'Yes. A private or surprise event is shown only to you — in the app, in your calendar link and in \"free time\" — until you choose otherwise.';

  @override
  String get manual_faqTogetherFreeOffQuestion => 'What happens when I turn off Free time together?';

  @override
  String get manual_faqTogetherFreeOffAnswer => 'Your busy times are deleted straight away, and your partner isn\'t told.';

  @override
  String get manual_truthOrDareTitle => 'Truth or Dare';

  @override
  String get manual_truthOrDareSubtitle => 'A classic game, reimagined for two people';

  @override
  String get manual_todHowItWorksTitle => 'How it works';

  @override
  String get manual_todHowItWorksSubtitle => 'You choose the envelope';

  @override
  String get manual_todIntroTitle => 'Choose an envelope';

  @override
  String get manual_todIntroContent => 'On your turn you see two envelopes, Truth and Dare, and you choose one. It opens to your question or your dare, and your partner watches it open on their phone at the same moment.';

  @override
  String get manual_todTurnsTitle => 'Taking turns';

  @override
  String get manual_todTurnsContent => 'Whoever accepted the invite goes first, and then you take turns. Ten rounds make up a full game, which takes about 15 minutes.';

  @override
  String get manual_todTruthTitle => 'If you get a Truth';

  @override
  String get manual_todTruthContent => 'You\'ll see a question and a text box. Write your answer (up to 200 characters) and submit — your partner will see what you wrote once you do.';

  @override
  String get manual_todDareTitle => 'If you get a Dare';

  @override
  String get manual_todDareContent => 'You\'ll see something to do in real life. Once you\'ve done it, tap Done, and your partner confirms it with Yes, they did it, or Not yet. A dare your partner hasn\'t confirmed stays open, and you can tap Done again once you\'ve done it.';

  @override
  String get manual_todReadingTitle => 'One answers, the other reads';

  @override
  String get manual_todReadingContent => 'Only the player whose turn it is answers a truth. The other reads the answer and taps Next round, and until then the one who answered sees that their partner is reading it.';

  @override
  String get manual_todResultTitle => 'The result and the end';

  @override
  String get manual_todResultContent => 'Each round\'s result names whoever answered. The game ends on a shared screen, where Play again starts a new game in the same tone.';

  @override
  String get manual_todLandingTitle => 'Starting a game';

  @override
  String get manual_todLandingSubtitle => 'Truth or Dare\'s page';

  @override
  String get manual_todTonesTitle => 'Five tones';

  @override
  String get manual_todTonesContent => 'On Truth or Dare\'s page, pick a tone to start a game. The tone shapes the truths and dares you get:';

  @override
  String get manual_todTonesBullet1 => '**Connecting:** Warm questions and gentle dares.';

  @override
  String get manual_todTonesBullet2 => '**Romantic:** Soft, close and affectionate.';

  @override
  String get manual_todTonesBullet3 => '**Playful:** Silly truths and sillier dares.';

  @override
  String get manual_todTonesBullet4 => '**Spicy:** Flirty, with extra heat.';

  @override
  String get manual_todTonesBullet5 => '**Intimate:** Adult prompts, and each of you is asked first.';

  @override
  String get manual_todIntimateContent => 'Intimate asks you to confirm before the game is made, and your partner will need to confirm before the game starts.';

  @override
  String get manual_todLandingRowsTitle => 'Your prompts and Past games';

  @override
  String get manual_todLandingRowsContent => 'Your prompts holds the truths and dares you write yourself. Past games lists your finished games.';

  @override
  String get manual_todCustomTitle => 'Writing your own';

  @override
  String get manual_todCustomSubtitle => 'Custom Truths and Dares, private by default';

  @override
  String get manual_todCustomCreateTitle => 'Create your own questions';

  @override
  String get manual_todCustomCreateContent => 'You can write your own Truths or Dares (up to 200 characters) and choose a tone for them. When you create one, it starts out private to you — your partner won\'t see it unless you explicitly choose to share it.';

  @override
  String get manual_todCustomReportTitle => 'Reporting a question';

  @override
  String get manual_todCustomReportContent => 'If your partner shares a custom question you\'d rather not see again, you can report it. Since only the two of you ever see it, a single report is enough to pull it out of rotation right away — the creator gets a generic notice, not the specifics of why.';

  @override
  String get manual_todSafetyPrivacyTitle => 'Safety and your history';

  @override
  String get manual_todSafetyPrivacySubtitle => 'What\'s kept, and what looks out for you';

  @override
  String get manual_todSafetyCheckTitle => 'A light safety check on Truth answers';

  @override
  String get manual_todSafetyCheckContent => 'Truth answers pass through the same safety check used elsewhere in Attune. If something concerning comes up, the game doesn\'t interrupt or flag it to you — but the reader may quietly be shown supportive resources. This is a light-touch safety net, not moderation of your answers.';

  @override
  String get manual_todHistoryTitle => 'What your session history shows';

  @override
  String get manual_todHistoryContent => 'Your Games history for Truth or Dare shows only the shape of a past session — date, tone, and how many Truths versus Dares — not the full answers themselves. Right after a session, you can still review the round details before moving on.';

  @override
  String get manual_todDisclosureContent => 'Before you submit a Truth answer, the screen tells you plainly that it\'s stored in your game history and your partner will see it — no surprises about where your words go.';

  @override
  String get manual_todLeavingTitle => 'Leaving a game';

  @override
  String get manual_todLeavingSubtitle => 'It ends for you and your partner';

  @override
  String get manual_todLeaveGameTitle => 'Leave game';

  @override
  String get manual_todLeaveGameContent => 'Leave game, in the settings (the gear) of a game in play, asks first, then ends the game for you and your partner.';

  @override
  String get manual_faqTodChooseTypeQuestion => 'Can I choose Truth or Dare myself?';

  @override
  String get manual_faqTodChooseTypeAnswer => 'Yes. On your turn you choose the Truth envelope or the Dare envelope, and it opens to a question or a dare in the game\'s tone.';

  @override
  String get manual_faqTodDareConfirmQuestion => 'What happens after I tap Done on a dare?';

  @override
  String get manual_faqTodDareConfirmAnswer => 'Your partner is asked whether you did it. If they tap Yes, they did it, the game moves on to their turn. If they tap Not yet, the dare stays open until you tap Done again.';

  @override
  String get manual_faqTodNextRoundQuestion => 'Who taps Next round?';

  @override
  String get manual_faqTodNextRoundAnswer => 'The partner who is reading. The one who answered sees that their partner is reading it until then.';

  @override
  String get manual_faqTodCustomPrivateQuestion => 'Are my custom questions visible to my partner automatically?';

  @override
  String get manual_faqTodCustomPrivateAnswer => 'No. Every custom Truth or Dare you write starts private to you. Your partner only sees it if you explicitly choose to share it.';

  @override
  String get manual_faqTodDareProofQuestion => 'Do I need to send proof I completed a Dare?';

  @override
  String get manual_faqTodDareProofAnswer => 'No. You tap Done once you\'ve done it in real life, and your partner, who was there, confirms it. No photo or video is needed.';

  @override
  String get manual_faqTodHistoryFullQuestion => 'Can I go back and read old Truth answers later?';

  @override
  String get manual_faqTodHistoryFullAnswer => 'Your saved session history shows only counts and tone, not the full answers. You can review full round details right after finishing a session, but the history list itself keeps only the metadata, not the content.';

  @override
  String get manual_verdictTitle => 'Monthly readout';

  @override
  String get manual_verdictSubtitle => 'A monthly, sourced summary of your relationship — never a judgment';

  @override
  String get manual_verdictWhatItIsTitle => 'What the monthly readout is';

  @override
  String get manual_verdictWhatItIsSubtitle => 'A summary, not a grade';

  @override
  String get manual_verdictIntroTitle => 'What your data actually shows';

  @override
  String get manual_verdictIntroContent => 'Once a month, the monthly readout pulls together everything already known about your relationship — your Pulse history, shared patterns, and recent activity — into a short, sourced summary. It tells you what the data shows, offers one conversation starter, and stops there.';

  @override
  String get manual_verdictNotJudgmentContent => 'The monthly readout never judges, diagnoses, scores, or ranks your relationship. It never tells you whether to stay together, and it\'s never compared against other couples.';

  @override
  String get manual_verdictSharedTitle => 'Shared, and only about the relationship';

  @override
  String get manual_verdictSharedContent => 'Both of you see the same readout. It only ever describes relationship-level patterns — never which of you specifically did what. If it mentions a pattern like pursuing and withdrawing, it won\'t say who was doing which.';

  @override
  String get manual_verdictContentsTitle => 'What\'s inside a monthly readout';

  @override
  String get manual_verdictContentsSubtitle => 'Headline, strengths, one thing to watch';

  @override
  String get manual_verdictStructureBullet1 => '**A headline** — a short, factual observation about the month.';

  @override
  String get manual_verdictStructureBullet2 => '**Strengths** — one to three things that went well, each backed by specific evidence.';

  @override
  String get manual_verdictStructureBullet3 => '**Watch areas** — one to three things worth paying attention to, also evidence-backed.';

  @override
  String get manual_verdictStructureBullet4 => '**One action** — a single optional conversation starter, phrased as an invitation, never an instruction.';

  @override
  String get manual_verdictSourcesContent => 'Every claim in a monthly readout links back to something specific — a Pulse score trend, a pattern that showed up in shared sessions, or a logged event. You can always tap to see exactly what a claim is based on.';

  @override
  String get manual_verdictConfidenceTitle => 'How confidence works';

  @override
  String get manual_verdictConfidenceSubtitle => 'Always labeled, never hidden';

  @override
  String get manual_verdictConfidenceVisibleTitle => 'Confidence is always shown';

  @override
  String get manual_verdictConfidenceVisibleContent => 'Every readout shows how much data it\'s based on — for example, \"Based on 9 weeks of data.\" This is never hidden, so you always know how much to weigh a given month\'s summary.';

  @override
  String get manual_verdictHedgingTitle => 'Language matches the evidence';

  @override
  String get manual_verdictHedgingContent => 'Stronger claims are only stated directly when there\'s genuinely strong evidence behind them. Weaker evidence gets hedged language, like \"some patterns suggest\" — the monthly readout is always honest about how sure it actually is.';

  @override
  String get manual_verdictEligibilityTitle => 'When you\'ll get one';

  @override
  String get manual_verdictEligibilitySubtitle => 'Only when there\'s enough real data';

  @override
  String get manual_verdictEligibilityExplainTitle => 'A real minimum, not a guess';

  @override
  String get manual_verdictEligibilityExplainContent => 'A monthly readout is only generated once your relationship has built up enough history — several weeks of Pulse scores and a handful of analyzed sessions. Below that threshold, you\'ll see an honest empty state rather than a monthly readout stretched thin from too little data.';

  @override
  String get manual_verdictOncePerMonthContent => 'One readout is generated per calendar month, at the start of the following month. You can\'t regenerate or create multiple versions of the same month\'s readout.';

  @override
  String get manual_verdictNoSafetyContent => 'The monthly readout never includes anything related to safety detections or crisis resources — that\'s handled entirely separately, and independently accessible whenever you need it.';

  @override
  String get manual_faqVerdictGradeQuestion => 'Is the monthly readout a score or grade for our relationship?';

  @override
  String get manual_faqVerdictGradeAnswer => 'No. There\'s no overall score, ranking, or grade — the monthly readout describes specific, sourced patterns from your data and stops there. It never scores your relationship\'s worth or health.';

  @override
  String get manual_faqVerdictWhoDidWhatQuestion => 'Does the monthly readout say which of us did something specific?';

  @override
  String get manual_faqVerdictWhoDidWhatAnswer => 'No. It only ever describes relationship-level patterns, never attributing a specific behavior to one partner by name. That kind of personal detail stays in your own private insights, never the shared readout.';

  @override
  String get manual_faqVerdictNoVerdictQuestion => 'Why haven\'t we gotten a monthly readout yet?';

  @override
  String get manual_faqVerdictNoVerdictAnswer => 'A monthly readout requires a minimum amount of relationship history — several weeks of Pulse scores and analyzed sessions. Until that threshold is reached, you\'ll see an honest empty state instead of a thin, unreliable summary.';

  @override
  String get manual_faqVerdictRegenerateQuestion => 'Can we regenerate this month\'s readout?';

  @override
  String get manual_faqVerdictRegenerateAnswer => 'No — one readout exists per calendar month, generated once. It reflects a fixed snapshot of your data from that period rather than being regenerable on demand.';

  @override
  String get manual_faqVerdictEvidenceQuestion => 'Can I see what a monthly readout claim is actually based on?';

  @override
  String get manual_faqVerdictEvidenceAnswer => 'Yes — every claim links to specific evidence, and you can tap it to see the source, the time window, and how much data supports it.';

  @override
  String get manual_faqVerdictTellsDecideQuestion => 'Will the monthly readout tell us whether to stay together?';

  @override
  String get manual_faqVerdictTellsDecideAnswer => 'No, never. The monthly readout describes what the data shows and offers one optional conversation starter — it never tells you what to decide about your relationship.';

  @override
  String get manual_wordHuntTitle => 'Word Hunt';

  @override
  String get manual_wordHuntSubtitle => 'One hidden word. Find it your own way.';

  @override
  String get manual_whWhatItIsTitle => 'What a hunt is';

  @override
  String get manual_whWhatItIsSubtitle => 'One word, one grid, two hunters';

  @override
  String get manual_whIntroTitle => 'One hidden word';

  @override
  String get manual_whIntroContent => 'One word is hidden in a grid of letters. It can run in any direction, backwards and diagonally too. To mark it, drag across its letters.';

  @override
  String get manual_whAloneTitle => 'Each of you hunts alone';

  @override
  String get manual_whAloneContent => 'You and your partner hunt for the same word in the same grid, each on your own and whenever you like. Your clock starts when you tap Start, and you each have 10 minutes. You see nothing of your partner\'s hunt until you have both finished.';

  @override
  String get manual_whNoScoreContent => 'Nothing is scored either way, and a wrong guess costs nothing.';

  @override
  String get manual_whPlayingTitle => 'Playing a hunt';

  @override
  String get manual_whPlayingSubtitle => 'From the invitation to the result';

  @override
  String get manual_whInviteTitle => 'Starting a hunt';

  @override
  String get manual_whInviteContent => 'Tap Play on Word Hunt\'s page to invite your partner; a card for the hunt appears in your chat. Your partner can join the hunt or tap Not now, and until they join you can cancel the invitation.';

  @override
  String get manual_whStartTitle => 'Start';

  @override
  String get manual_whStartContent => 'Once the hunt is joined, the Start step tells you how long the word is. Nothing is timed until you tap Start, so you can begin whenever you are ready.';

  @override
  String get manual_whClockTitle => 'The clock';

  @override
  String get manual_whClockContent => 'In the last minute the clock counts down. At zero the board locks and \"Time is up.\" shows.';

  @override
  String get manual_whWaitTitle => 'Waiting for your partner';

  @override
  String get manual_whWaitContent => 'When you find the word, or your time runs out, you wait for your partner. The wait shows nothing of theirs, and becomes the result by itself once they have finished.';

  @override
  String get manual_whResultTitle => 'The result';

  @override
  String get manual_whResultSubtitle => 'Shared, never ranked';

  @override
  String get manual_whResultWhatTitle => 'What the result shows';

  @override
  String get manual_whResultWhatContent => 'When each of you has finished, the result opens: the word, your two times side by side, and where the word was on the board, also for whoever did not find it.';

  @override
  String get manual_whResultAgainTitle => 'Play again and Past games';

  @override
  String get manual_whResultAgainContent => 'Play again starts a new hunt. On Word Hunt\'s page, See the last hunt opens the latest result, and Past games lists your finished hunts.';

  @override
  String get manual_whLeavingTitle => 'Leaving a hunt';

  @override
  String get manual_whLeavingSubtitle => 'What each way out ends';

  @override
  String get manual_whStopLookingTitle => 'Stop looking';

  @override
  String get manual_whStopLookingContent => 'During your hunt, Stop looking in the settings (the gear) asks first, then ends only your own looking. Back, while your clock runs, asks the same question. You see where the word was when your partner has finished too.';

  @override
  String get manual_whEndHuntTitle => 'End this hunt';

  @override
  String get manual_whEndHuntContent => 'On the Start step, while nobody has started looking, End this hunt in the settings asks first, then ends the hunt for you and your partner.';

  @override
  String get manual_whEndRefusedContent => 'If your partner has already started, the hunt can no longer be ended, and you see \"This hunt could not be ended. It may already have begun.\"';

  @override
  String get manual_faqWhTogetherQuestion => 'Do we have to play at the same time?';

  @override
  String get manual_faqWhTogetherAnswer => 'No. You each hunt on your own, whenever you like. Your clock starts only when you tap Start.';

  @override
  String get manual_faqWhPartnerProgressQuestion => 'Can I see how my partner is doing?';

  @override
  String get manual_faqWhPartnerProgressAnswer => 'No. The wait shows nothing of your partner\'s hunt. You see both times, and where the word was, once each of you has finished.';

  @override
  String get manual_faqWhStopQuestion => 'Does Stop looking end the hunt for my partner?';

  @override
  String get manual_faqWhStopAnswer => 'No. Stop looking ends only your own looking. Your partner can still finish theirs, and the result opens when they have.';

  @override
  String get manual_faqWhEndedUnplayedQuestion => 'What does \"This hunt ended before it was played.\" mean?';

  @override
  String get manual_faqWhEndedUnplayedAnswer => 'The invitation was cancelled, declined, or ran out before the hunt was played. You can start a new one from Word Hunt whenever you like.';

  @override
  String get manual_journalWhyNotDownloadOneContentOn => 'A standalone journal app will usually beat Attune on raw journaling features — tags, exports, themes. What it can\'t offer is the connection to the rest of your relational picture. Your entries here are read for tone and communication patterns using the same NVC-informed lens Attune applies elsewhere, so what you write becomes part of understanding how you relate to others over time — never sent anywhere, never seen by anyone else, but not writing into a void either.';

  @override
  String get manual_journalWhyNotDownloadOneContentOff => 'A standalone journal app will usually beat Attune on raw journaling features — tags, search, exports, themes. What it can\'t offer is the connection to the rest of your relational picture. Your entries here are read for tone and communication patterns using the same NVC-informed lens Attune applies elsewhere, so what you write becomes part of understanding how you relate to others over time — never sent anywhere, never seen by anyone else, but not writing into a void either.';

  @override
  String get manual_faqJournalVsOtherAppsAnswerOn => 'A dedicated journaling app will usually have more features — tags, exports, themes. What it won\'t have is the connection to the rest of your relational picture: your entries here are read for tone and communication patterns using the same lens Attune applies elsewhere, so your writing becomes part of understanding how you relate to others over time, without ever leaving your account. If you just want a feature-rich standalone journal, a dedicated app may serve you better — Attune\'s journal is about that connection, not about out-featuring them.';

  @override
  String get manual_faqJournalVsOtherAppsAnswerOff => 'A dedicated journaling app will usually have more features — tags, search, exports, themes. What it won\'t have is the connection to the rest of your relational picture: your entries here are read for tone and communication patterns using the same lens Attune applies elsewhere, so your writing becomes part of understanding how you relate to others over time, without ever leaving your account. If you just want a feature-rich standalone journal, a dedicated app may serve you better — Attune\'s journal is about that connection, not about out-featuring them.';

  @override
  String get manual_faqCategoryContacts => 'Contacts';

  @override
  String get manual_faqCategoryPlans => 'Plans';

  @override
  String get manual_faqCategoryGoodThings => 'Good things';

  @override
  String get manual_faqCategorySafety => 'Safety';

  @override
  String get manual_faqCategoryQuiet => 'Quiet';

  @override
  String get manual_faqCategoryAttachmentQuiz => 'Attachment Quiz';

  @override
  String get manual_faqCategory36Questions => '36 Questions';

  @override
  String get manual_faqCategoryYourSpace => 'Your space';

  @override
  String get manual_faqCategoryGames => 'Games';

  @override
  String get manual_faqCategoryThisOrThat => 'This or That';

  @override
  String get manual_faqCategoryTogether => 'Together';

  @override
  String get manual_faqCategoryMonthlyReadout => 'Monthly readout';

  @override
  String get manual_faqCategoryChess => 'Chess';

  @override
  String get manual_faqCategoryHardMoments => 'Hard moments';

  @override
  String get manual_faqCategoryCouplesJournal => 'Couples journal';

  @override
  String get manual_faqCategoryPrivacy => 'Privacy';

  @override
  String get manual_faqCategoryYourData => 'Your data';

  @override
  String get manual_faqCategoryPool => 'Pool';

  @override
  String get manual_faqCategoryConflictTranslator => 'Conflict Translator';

  @override
  String get manual_faqCategoryAboutUs => 'About us';

  @override
  String get manual_faqCategoryHealingMode => 'Healing Mode';

  @override
  String get manual_faqCategoryMap => 'Map';

  @override
  String get manual_faqCategoryReflectionJournal => 'Reflection Journal';

  @override
  String get manual_faqCategoryPulse => 'Pulse';

  @override
  String get manual_faqCategoryOpinions => 'Opinions';

  @override
  String get manual_faqCategoryWordHunt => 'Word Hunt';

  @override
  String get manual_faqCategoryWhatFeelsLoving => 'What feels loving';

  @override
  String get manual_faqCategoryAboutAttune => 'About Attune';

  @override
  String get manual_faqCategoryHowYouUseAttune => 'How you use Attune';

  @override
  String get manual_faqCategorySnakesAndLadders => 'Snakes and Ladders';

  @override
  String get manual_faqCategoryDating => 'Dating';

  @override
  String get manual_faqCategoryCommunityQuestions => 'Community Questions';

  @override
  String get manual_faqCategoryChat => 'Chat';

  @override
  String get manual_faqCategoryPaintBall => 'Paint Ball';

  @override
  String get manual_faqCategoryCommunicationQuiz => 'Communication Quiz';

  @override
  String get manual_faqCategoryInTheMoment => 'In the moment';

  @override
  String get manual_faqCategoryPlanning => 'Planning';

  @override
  String get manual_faqCategoryConflictStyleQuiz => 'Conflict Style Quiz';

  @override
  String get manual_faqCategoryTruthOrDare => 'Truth or Dare';

  @override
  String get manual_faqCategoryGeneral => 'General';

  @override
  String get manual_groupStartHere => 'Getting started with Attune';

  @override
  String get manual_groupTalking => 'Talking to each other as couples';

  @override
  String get manual_groupUnderstanding => 'Understanding each other as couples';

  @override
  String get manual_groupTogether => 'Doing things together';

  @override
  String get manual_groupDating => 'Meeting someone';

  @override
  String get manual_groupHealing => 'Just for you (Healing)';

  @override
  String get manual_groupRelationship => 'Your relationship journey';

  @override
  String get manual_searchHint => 'Search the guides';

  @override
  String manual_noMatch(String query) {
    return 'No guides match \"$query\".';
  }

  @override
  String get manual_calloutWarning => 'Warning';

  @override
  String get manual_calloutTip => 'Pro Tip';

  @override
  String get manual_calloutImportant => 'Important';

  @override
  String get manual_tabGuide => 'Guide';

  @override
  String get manual_tabFaqs => 'FAQs';

  @override
  String get manual_tabRelated => 'Related';

  @override
  String get manual_legalAgree => 'I Agree';

  @override
  String get manual_legalDecline => 'Decline';

  @override
  String get manual_legalReadMore => 'Read More';
}
