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
  String get planning_errClosed => 'La pianificazione è chiusa per questa relazione.';

  @override
  String get planning_errSignInAgain => 'Accedi di nuovo per continuare a pianificare.';

  @override
  String get planning_errRemovedByPartner => 'Il tuo partner l\'ha eliminato.';

  @override
  String get planning_errPartnerChangedThis => 'Il tuo partner ha appena modificato questo elemento.';

  @override
  String get planning_errLimitBlocksPerEntry => 'Questa pagina è piena. Rimuovi un blocco per aggiungerne un altro.';

  @override
  String get planning_errLimitItemsPerBlock => 'Questo elenco è pieno. Creane uno nuovo per aggiungere altro.';

  @override
  String get planning_errLimitCategories => 'Hai raggiunto il numero massimo di categorie. Nascondine o eliminane una prima.';

  @override
  String get planning_errLimitTextTooLong => 'Il testo è troppo lungo. Dividilo in due blocchi.';

  @override
  String get planning_errLimitPinned => 'Qui puoi fissare fino a 20 piani. Togline uno per fissare questo.';

  @override
  String get planning_errLimitTableRows => 'Questa tabella è piena (500 righe). Creane una nuova per aggiungere altro.';

  @override
  String get planning_errLimitContributions => 'Questo obiettivo è pieno (5.000 voci). Creane uno nuovo per continuare.';

  @override
  String get planning_errHabitDayTaken => 'Già conteggiato per quel giorno.';

  @override
  String get planning_errPickDuplicate => 'È già nell\'elenco.';

  @override
  String get planning_errGoalBelowZero => 'Così l\'obiettivo scenderebbe sotto zero. Prima annulla una riga \"Detratto\".';

  @override
  String get planning_errLimitPhotos => 'Un blocco foto contiene 10 foto. Aggiungi un altro blocco foto.';

  @override
  String get planning_errLimitGeneric => 'Hai superato il limite. Accorcia e riprova.';

  @override
  String get planning_errInvalidTitle => 'Dagli un titolo (massimo 120 caratteri).';

  @override
  String get planning_errInvalidName => 'Dagli un nome (massimo 40 caratteri).';

  @override
  String get planning_errInvalidText => 'Scrivi qualcosa (massimo 500 caratteri).';

  @override
  String get planning_errInvalidAttribute => 'Una parte della formattazione non è supportata. Rimuovila e salva di nuovo.';

  @override
  String get planning_errInvalidUrl => 'Inserisci un indirizzo web che inizi con http:// o https://.';

  @override
  String get planning_errInvalidAmount => 'Inserisci per cosa era e un importo come 12,50.';

  @override
  String get planning_errInvalidSplitShare => 'La loro quota non può superare l\'importo.';

  @override
  String get planning_errInvalidSplitPct => 'Inserisci una percentuale da 0 a 100';

  @override
  String get planning_errInvalidRepeat => 'Una bolletta può ripetersi solo ogni mese.';

  @override
  String get planning_errInvalidLabel => 'Dagli un nome (massimo 120 caratteri).';

  @override
  String get planning_errInvalidCurrency => 'Scegli una valuta.';

  @override
  String get planning_errInvalidColumns => 'Dai un nome a ogni colonna (massimo 40 caratteri).';

  @override
  String get planning_errInvalidPhoto => 'Non è stato possibile aggiungere quella foto. Provane un\'altra.';

  @override
  String get planning_errInvalidGeneric => 'Non è stato possibile salvare. Controlla e riprova.';

  @override
  String get planning_errNetworkError => 'Impossibile raggiungere Attune. Controlla la connessione e riprova.';

  @override
  String get planning_errPlusRequired => 'Questo fa parte di Plus.';

  @override
  String get planning_homeSearchTooltip => 'Cerca piani';

  @override
  String get planning_homeAboutTooltip => 'Informazioni sul diario di coppia';

  @override
  String get planning_homeTabPlanning => 'Pianificazione';

  @override
  String get planning_homeTabCalendar => 'Calendario';

  @override
  String get planning_homeLoadingCategories => 'Caricamento delle categorie';

  @override
  String planning_homeHiddenCount(int count) {
    return 'Nascoste ($count)';
  }

  @override
  String get planning_homeNewCategory => 'Nuova categoria';

  @override
  String get planning_homeSharedTitle => 'Condiviso da voi due';

  @override
  String get planning_homeSharedBody => 'Qui tutto è condiviso: ognuno di voi può aggiungere, modificare o eliminare qualsiasi piano, e vedete entrambi ogni modifica. Per i pensieri solo tuoi, usa il tuo Diario di riflessione: lo vedi solo tu.';

  @override
  String get planning_homeDoneTitle => 'Hai finito con un piano?';

  @override
  String get planning_homeDoneBody => 'Segnalo come fatto, oppure scegli \"Metti da parte con calma\" nel suo menu per archiviarlo in silenzio: nessuno riceve notifiche, i suoi promemoria si fermano e Riapri lo riporta indietro.';

  @override
  String get planning_homeStartFromIdea => 'Parti da un\'idea';

  @override
  String get planning_homeSuggestedForYou => 'Consigliate per te';

  @override
  String get planning_homeMoreIdeas => 'Altre idee';

  @override
  String get planning_homeBlankCategory => 'Categoria vuota';

  @override
  String get planning_homeBlankCategoryHint => 'Dalle un nome e costruisci tu il suo modello';

  @override
  String get planning_homeLoadingIdeas => 'Caricamento delle idee';

  @override
  String get planning_homeIdeasError => 'Impossibile caricare le idee. Puoi comunque iniziare con una categoria vuota.';

  @override
  String get planning_homeOpeningMap => 'Apertura della mappa…';

  @override
  String get planning_newPlanDatesHelp => 'Le vostre date';

  @override
  String get planning_newPlanWhereTitle => 'Dove andate?';

  @override
  String get planning_newPlanWhenTitle => 'Quando è il giorno?';

  @override
  String get planning_newPlanCreate => 'Crea';

  @override
  String get planning_newPlanNext => 'Avanti';

  @override
  String get planning_newPlanTitleLabel => 'Titolo';

  @override
  String get planning_newPlanTitleError => 'Dagli un titolo';

  @override
  String get planning_newPlanUseTemplate => 'Usa il modello';

  @override
  String get planning_newPlanUseTemplatePlus => 'Usa il modello, funzione Plus';

  @override
  String get planning_newPlanStartBlank => 'Inizia da zero';

  @override
  String planning_newPlanIdeaPicked(String idea) {
    return 'Aggiungeremo al piano di che cosa parla $idea e alcune cose da provare.';
  }

  @override
  String get planning_newPlanBrowseIdeas => 'Ti serve un\'idea? Sfoglia le idee';

  @override
  String get planning_newPlanDatesKnown => 'Le conosco';

  @override
  String get planning_newPlanPickDates => 'Scegli le date';

  @override
  String get planning_newPlanDatesLater => 'Non ancora';

  @override
  String get planning_newPlanDatesLaterSubtitle => 'Sceglietele insieme nel piano';

  @override
  String get planning_newPlanPickDate => 'Scegli la data';

  @override
  String get planning_newPlanBudget => 'Budget';

  @override
  String get planning_newPlanDetailMoney => 'Per quanto stai risparmiando?';

  @override
  String get planning_newPlanDetailCount => 'Che numero vuoi raggiungere?';

  @override
  String get planning_newPlanDetailChecklist => 'Per quando vuoi completarlo?';

  @override
  String get planning_newPlanDetailHabit => 'Quante volte a settimana?';

  @override
  String get planning_newPlanTarget => 'Obiettivo';

  @override
  String get planning_newPlanTargetNumber => 'Numero obiettivo';

  @override
  String get planning_newPlanSavedSoFar => 'Risparmiato finora';

  @override
  String get planning_newPlanDoneSoFar => 'Fatto finora';

  @override
  String get planning_newPlanDestination => 'Destinazione';

  @override
  String get planning_newPlanSearchPlace => 'Cerca un luogo';

  @override
  String get planning_newPlanTheDay => 'Il giorno';

  @override
  String get planning_newPlanWhenLater => 'Non sei ancora sicuro? Crealo ora e aggiungi il giorno più tardi.';

  @override
  String get planning_newPlanTargetDate => 'Data obiettivo';

  @override
  String get planning_newPlanChooseOne => 'Scegline una, oppure tocca Salta';

  @override
  String get planning_newPlanSkip => 'Salta';

  @override
  String planning_newPlanRange(String start, String end) {
    return 'dal $start al $end';
  }

  @override
  String get planning_newPlanSelected => 'Selezionato';

  @override
  String planning_newPlanTimesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volte a settimana',
      one: 'Una volta a settimana',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToday => 'Oggi';

  @override
  String get planning_countdownTomorrow => 'Domani';

  @override
  String get planning_countdownYesterday => 'Ieri';

  @override
  String planning_countdownDaysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '$count giorno',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni fa',
      one: '$count giorno fa',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mancano $count giorni',
      one: 'manca $count giorno',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownChooseTitle => 'Conta fino a';

  @override
  String get planning_countdownDateFallback => 'Data';

  @override
  String get planning_countdownSingleDate => 'Una singola data';

  @override
  String get planning_countdownDateRange => 'Una data di inizio e una di fine';

  @override
  String get planning_countdownRemoveDate => 'Rimuovi la data';

  @override
  String get planning_countdownPartnerChangedCountdown => 'Il tuo partner ha appena modificato il conto alla rovescia. Mostriamo il suo.';

  @override
  String get planning_countdownPartnerChangedDate => 'Il tuo partner ha appena modificato questa data. Mostriamo la sua.';

  @override
  String get planning_countdownDefaultTitle => 'Conto alla rovescia';

  @override
  String planning_countdownSemantics(String title, String chip, String line, String days) {
    return 'Conto alla rovescia, $title. $chip, $line. $days';
  }

  @override
  String planning_countdownDaysGone(int gone, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total giorni',
      one: '$total giorno',
    );
    return '$gone di $_temp0 trascorsi.';
  }

  @override
  String planning_countdownDaysTogether(int day, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total giorni',
      one: '$total giorno',
    );
    return '$day di $_temp0 insieme.';
  }

  @override
  String get planning_countdownTogetherNow => 'Insieme adesso';

  @override
  String planning_countdownDayOf(int day, int total) {
    return 'Giorno $day di $total';
  }

  @override
  String get planning_countdownAllDaysGone => 'Tutti i suoi giorni sono trascorsi.';

  @override
  String get planning_countdownNoDateYet => 'Ancora nessuna data';

  @override
  String get planning_countdownPickDate => 'Scegli una data';

  @override
  String planning_countdownNoDateSemantics(String title) {
    return 'Conto alla rovescia, $title. Ancora nessuna data. Scegli una data.';
  }

  @override
  String planning_countdownCountsTo(String title) {
    return 'Conta fino a: $title';
  }

  @override
  String get planning_countdownAddDateHintPoll => 'Fissa una data nel sondaggio e il conto alla rovescia parte.';

  @override
  String get planning_countdownAddDateHint => 'Aggiungi una data a questo piano e il conto alla rovescia parte.';

  @override
  String planning_countdownDayUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'giorni',
      one: 'giorno',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToGoCaption => 'alla data';

  @override
  String get planning_countdownAgoCaption => 'fa';

  @override
  String planning_countdownSaid(String headline, String line) {
    return 'Conto alla rovescia. $headline. $line';
  }

  @override
  String get planning_countdownThePoll => 'il sondaggio';

  @override
  String planning_countdownReadyWorks(String range, String couple) {
    return '$range va bene per $couple';
  }

  @override
  String get planning_countdownLockStarts => 'Confermala e il conto alla rovescia parte.';

  @override
  String get planning_countdownPickYourDates => 'Scegliete le vostre date';

  @override
  String planning_countdownSuggestDates(String poll) {
    return 'Proponi qualche data in $poll e il conto alla rovescia parte.';
  }

  @override
  String planning_countdownMarkDates(String poll) {
    return 'Segna in $poll le date che vanno bene per te.';
  }

  @override
  String planning_countdownGoTo(String poll) {
    return 'Vai a $poll';
  }

  @override
  String planning_countdownTogetherSemantics(int day, int total) {
    return 'Conto alla rovescia. Insieme adesso. Giorno $day di $total';
  }

  @override
  String get planning_countdownLockIt => 'Conferma';

  @override
  String get planning_dateIdea_beach_day_title => 'Giornata al mare';

  @override
  String get planning_dateIdea_beach_day_about => 'Un\'intera giornata in riva all\'acqua, senza altro da fare. L\'aria salmastra e la sabbia vi fanno rallentare entrambi.';

  @override
  String get planning_dateIdea_beach_day_activity1 => 'Preparate un picnic e portate una cassa';

  @override
  String get planning_dateIdea_beach_day_activity2 => 'Costruite un castello di sabbia e giudicate a vicenda il vostro';

  @override
  String get planning_dateIdea_beach_day_activity3 => 'Fate il bagno, poi un pisolino sotto l\'ombrellone';

  @override
  String get planning_dateIdea_beach_day_activity4 => 'Restate fino al tramonto';

  @override
  String get planning_dateIdea_hiking_title => 'Escursione';

  @override
  String get planning_dateIdea_hiking_about => 'Scegliete un sentiero e percorretelo fianco a fianco. Camminare insieme vi lascia il tempo di parlare davvero.';

  @override
  String get planning_dateIdea_hiking_activity1 => 'Scegliete un sentiero adatto a entrambi';

  @override
  String get planning_dateIdea_hiking_activity2 => 'Portate acqua e snack da condividere';

  @override
  String get planning_dateIdea_hiking_activity3 => 'Fermatevi al punto panoramico più bello per le foto';

  @override
  String get planning_dateIdea_hiking_activity4 => 'Scambiatevi storie sulla via del ritorno';

  @override
  String get planning_dateIdea_zoo_title => 'Zoo';

  @override
  String get planning_dateIdea_zoo_about => 'Passeggiate tra gli animali come due bambini. È facile ridere insieme quando una scimmia ruba la scena.';

  @override
  String get planning_dateIdea_zoo_activity1 => 'Scegliete ciascuno il vostro animale preferito';

  @override
  String get planning_dateIdea_zoo_activity2 => 'Indovinate a cosa pensa ogni animale';

  @override
  String get planning_dateIdea_zoo_activity3 => 'Dividetevi uno snack vicino allo stagno';

  @override
  String get planning_dateIdea_zoo_activity4 => 'Fatevi una foto buffa al negozio di souvenir';

  @override
  String get planning_dateIdea_picnic_in_the_park_title => 'Picnic al parco';

  @override
  String get planning_dateIdea_picnic_in_the_park_about => 'Stendete un telo sotto un albero e mangiate con calma. Un cibo semplice all\'aperto sembra una piccola vacanza.';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity1 => 'Portate cibo che amate entrambi';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity2 => 'Portate una coperta e un pallone';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity3 => 'Mettete via il telefono per un\'ora';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity4 => 'Sdraiatevi e cercate forme nelle nuvole';

  @override
  String get planning_dateIdea_sunset_walk_title => 'Passeggiata al tramonto';

  @override
  String get planning_dateIdea_sunset_walk_about => 'Camminate mentre il giorno si rinfresca e il cielo cambia colore. È un modo dolce di chiudere la giornata insieme.';

  @override
  String get planning_dateIdea_sunset_walk_activity1 => 'Scegliete un percorso con una bella vista';

  @override
  String get planning_dateIdea_sunset_walk_activity2 => 'Tenetevi per mano e camminate piano';

  @override
  String get planning_dateIdea_sunset_walk_activity3 => 'Raccontatevi la parte più bella della giornata';

  @override
  String get planning_dateIdea_sunset_walk_activity4 => 'Scattate una foto al cielo';

  @override
  String get planning_dateIdea_stargazing_title => 'Osservare le stelle';

  @override
  String get planning_dateIdea_stargazing_about => 'Trovate un posto buio e guardate in su insieme. Sentirsi piccoli sotto il cielo rende le vostre parole più profonde.';

  @override
  String get planning_dateIdea_stargazing_activity1 => 'Portate un telo e una coperta leggera';

  @override
  String get planning_dateIdea_stargazing_activity2 => 'Trovate la stella più luminosa e datele un nome';

  @override
  String get planning_dateIdea_stargazing_activity3 => 'Esprimete un desiderio ciascuno';

  @override
  String get planning_dateIdea_stargazing_activity4 => 'Restate finché non vedete una stella cadente';

  @override
  String get planning_dateIdea_fishing_title => 'Pesca';

  @override
  String get planning_dateIdea_fishing_about => 'Sedetevi in riva all\'acqua con la lenza in acqua e senza fretta. L\'attesa tranquilla fa nascere conversazioni facili.';

  @override
  String get planning_dateIdea_fishing_activity1 => 'Scegliete un posto calmo vicino a un fiume o a un lago';

  @override
  String get planning_dateIdea_fishing_activity2 => 'Portate snack e bevande fresche';

  @override
  String get planning_dateIdea_fishing_activity3 => 'Vedete chi prende il primo pesce';

  @override
  String get planning_dateIdea_fishing_activity4 => 'Cucinate il pescato, se potete';

  @override
  String get planning_dateIdea_botanical_garden_title => 'Orto botanico';

  @override
  String get planning_dateIdea_botanical_garden_about => 'Passeggiate tra viali di fiori e alberi insoliti. È un\'uscita calma, bella e leggera per il budget.';

  @override
  String get planning_dateIdea_botanical_garden_activity1 => 'Trovate la pianta più strana che c\'è';

  @override
  String get planning_dateIdea_botanical_garden_activity2 => 'Sedetevi su una panchina e osservate la gente';

  @override
  String get planning_dateIdea_botanical_garden_activity3 => 'Fatevi foto a vicenda tra i fiori';

  @override
  String get planning_dateIdea_botanical_garden_activity4 => 'Scegliete una pianta da far crescere a casa';

  @override
  String get planning_dateIdea_bike_ride_title => 'Giro in bici';

  @override
  String get planning_dateIdea_bike_ride_about => 'Pedalate in un posto dove non siete mai stati. Muovervi fianco a fianco vi mantiene allo stesso ritmo.';

  @override
  String get planning_dateIdea_bike_ride_activity1 => 'Pianificate un anello con una sosta per bere qualcosa';

  @override
  String get planning_dateIdea_bike_ride_activity2 => 'Gareggiate fino alla prossima curva';

  @override
  String get planning_dateIdea_bike_ride_activity3 => 'Pedalate piano e chiacchierate';

  @override
  String get planning_dateIdea_bike_ride_activity4 => 'Fermatevi a riposare in un punto panoramico';

  @override
  String get planning_dateIdea_sunrise_watch_title => 'Alba insieme';

  @override
  String get planning_dateIdea_sunrise_watch_about => 'Alzatevi presto e guardate insieme l\'inizio del giorno. Un inizio tranquillo come questo resta nella memoria.';

  @override
  String get planning_dateIdea_sunrise_watch_activity1 => 'Scegliete un posto con l\'orizzonte libero';

  @override
  String get planning_dateIdea_sunrise_watch_activity2 => 'Portate una bevanda calda e una coperta';

  @override
  String get planning_dateIdea_sunrise_watch_activity3 => 'Dite che cosa sperate per la giornata';

  @override
  String get planning_dateIdea_sunrise_watch_activity4 => 'Fate colazione dopo';

  @override
  String get planning_dateIdea_bird_watching_title => 'Birdwatching';

  @override
  String get planning_dateIdea_bird_watching_about => 'Rallentate e cercate uccelli in un parco o in un giardino. Notare le piccole cose insieme è un modo calmo di sentirvi vicini.';

  @override
  String get planning_dateIdea_bird_watching_activity1 => 'Portate un quaderno per annotare quello che vedete';

  @override
  String get planning_dateIdea_bird_watching_activity2 => 'Date a ogni uccello un nome buffo';

  @override
  String get planning_dateIdea_bird_watching_activity3 => 'Restate fermi ad ascoltare i richiami';

  @override
  String get planning_dateIdea_bird_watching_activity4 => 'Gareggiate per l\'avvistamento più raro';

  @override
  String get planning_dateIdea_plant_something_together_title => 'Piantare qualcosa insieme';

  @override
  String get planning_dateIdea_plant_something_together_about => 'Piantate un seme, un albero o un vaso di erbe aromatiche di cui vi prendete cura voi due. Vederlo crescere vi dà un progetto condiviso.';

  @override
  String get planning_dateIdea_plant_something_together_activity1 => 'Scegliete una pianta che piaccia a entrambi';

  @override
  String get planning_dateIdea_plant_something_together_activity2 => 'Scavate e invasatela insieme';

  @override
  String get planning_dateIdea_plant_something_together_activity3 => 'Scegliete un nome per lei';

  @override
  String get planning_dateIdea_plant_something_together_activity4 => 'Fissate un giorno a settimana per innaffiarla';

  @override
  String get planning_dateIdea_lakeside_stroll_title => 'Passeggiata sul lago';

  @override
  String get planning_dateIdea_lakeside_stroll_about => 'Seguite la riva di un lago, di un fiume o di una laguna con passo tranquillo. L\'acqua aiuta a rilassarsi.';

  @override
  String get planning_dateIdea_lakeside_stroll_activity1 => 'Fate tutto il giro';

  @override
  String get planning_dateIdea_lakeside_stroll_activity2 => 'Fate rimbalzare i sassi sull\'acqua';

  @override
  String get planning_dateIdea_lakeside_stroll_activity3 => 'Trovate una panchina dove sedervi';

  @override
  String get planning_dateIdea_lakeside_stroll_activity4 => 'Dividetevi una bibita fresca alla fine';

  @override
  String get planning_dateIdea_bowling_title => 'Bowling';

  @override
  String get planning_dateIdea_bowling_about => 'Qualche partita di sana competizione con tante risate. Nessuno dei due è bravo, ed è questo il bello.';

  @override
  String get planning_dateIdea_bowling_activity1 => 'Inventate nomi buffi per le squadre';

  @override
  String get planning_dateIdea_bowling_activity2 => 'Scommettete un piccolo premio sul vincitore';

  @override
  String get planning_dateIdea_bowling_activity3 => 'Provate un tiro ad effetto ciascuno';

  @override
  String get planning_dateIdea_bowling_activity4 => 'Festeggiate ogni strike con un balletto';

  @override
  String get planning_dateIdea_ice_skating_title => 'Pattinaggio sul ghiaccio';

  @override
  String get planning_dateIdea_ice_skating_about => 'Reggetevi, barcollate e ridete mentre scivolate intorno alla pista. Aiutarvi a stare in piedi crea fiducia.';

  @override
  String get planning_dateIdea_ice_skating_activity1 => 'Tenetevi per mano per il primo giro';

  @override
  String get planning_dateIdea_ice_skating_activity2 => 'Fate una gara di un giro ciascuno';

  @override
  String get planning_dateIdea_ice_skating_activity3 => 'Fate una pausa con una bevanda calda';

  @override
  String get planning_dateIdea_ice_skating_activity4 => 'Provate a pattinare all\'indietro';

  @override
  String get planning_dateIdea_dance_class_title => 'Corso di ballo';

  @override
  String get planning_dateIdea_dance_class_about => 'Imparate qualche passo insieme da chi sa come si fa. Muoversi a tempo è un bel modo di sentirvi vicini.';

  @override
  String get planning_dateIdea_dance_class_activity1 => 'Iscrivetevi a un corso per principianti';

  @override
  String get planning_dateIdea_dance_class_activity2 => 'Ridete dei vostri errori';

  @override
  String get planning_dateIdea_dance_class_activity3 => 'Esercitate i passi a casa';

  @override
  String get planning_dateIdea_dance_class_activity4 => 'Scegliete una canzone da ballare';

  @override
  String get planning_dateIdea_swim_together_title => 'Nuotare insieme';

  @override
  String get planning_dateIdea_swim_together_about => 'Passate un pomeriggio in piscina, al mare o in un fiume. È un modo fresco e facile di giocare e fare movimento.';

  @override
  String get planning_dateIdea_swim_together_activity1 => 'Fate una gara di una vasca';

  @override
  String get planning_dateIdea_swim_together_activity2 => 'Fate un gioco di schizzi';

  @override
  String get planning_dateIdea_swim_together_activity3 => 'Galleggiate e chiacchierate';

  @override
  String get planning_dateIdea_swim_together_activity4 => 'Asciugatevi con uno snack fresco';

  @override
  String get planning_dateIdea_badminton_or_tennis_title => 'Badminton o tennis';

  @override
  String get planning_dateIdea_badminton_or_tennis_about => 'Rimandatevi la palla e tenete un punteggio amichevole. Un pizzico di rivalità rende tutto più vivace.';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity1 => 'Fate uno scambio più lungo che potete';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity2 => 'Giocate al primo a dieci punti';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity3 => 'Cambiate campo per pareggiare le cose';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity4 => 'Chi perde offre le bibite fresche';

  @override
  String get planning_dateIdea_morning_run_title => 'Corsa al mattino';

  @override
  String get planning_dateIdea_morning_run_about => 'Correte o fate jogging allo stesso passo tranquillo prima che inizi la giornata. Finite stando bene e avendolo fatto insieme.';

  @override
  String get planning_dateIdea_morning_run_activity1 => 'Scegliete un percorso piano e semplice';

  @override
  String get planning_dateIdea_morning_run_activity2 => 'Trovate un ritmo che piaccia a entrambi';

  @override
  String get planning_dateIdea_morning_run_activity3 => 'Camminate per rilassare i muscoli';

  @override
  String get planning_dateIdea_morning_run_activity4 => 'Fate stretching e poi colazione';

  @override
  String get planning_dateIdea_yoga_together_title => 'Yoga insieme';

  @override
  String get planning_dateIdea_yoga_together_about => 'Seguite una sessione di yoga dolce fianco a fianco. Allunga il corpo e rallenta la mente.';

  @override
  String get planning_dateIdea_yoga_together_activity1 => 'Stendete due tappetini o due asciugamani';

  @override
  String get planning_dateIdea_yoga_together_activity2 => 'Seguite un video per principianti';

  @override
  String get planning_dateIdea_yoga_together_activity3 => 'Provate una posizione in coppia';

  @override
  String get planning_dateIdea_yoga_together_activity4 => 'Finite con qualche minuto di silenzio';

  @override
  String get planning_dateIdea_mini_golf_title => 'Minigolf';

  @override
  String get planning_dateIdea_mini_golf_about => 'Fate un putt tra ostacoli buffi e tenete il punteggio. Costa poco, diverte ed è facile per chiunque.';

  @override
  String get planning_dateIdea_mini_golf_activity1 => 'Date un nome alle vostre palline';

  @override
  String get planning_dateIdea_mini_golf_activity2 => 'Datevi un handicap a vicenda';

  @override
  String get planning_dateIdea_mini_golf_activity3 => 'Fate un tiro ad effetto all\'ultima buca';

  @override
  String get planning_dateIdea_mini_golf_activity4 => 'Chi vince sceglie il dolce';

  @override
  String get planning_dateIdea_rock_climbing_title => 'Arrampicata';

  @override
  String get planning_dateIdea_rock_climbing_about => 'Provate una parete di arrampicata al chiuso e fate il tifo a vicenda. Fidarvi a vicenda sulla corda crea vicinanza.';

  @override
  String get planning_dateIdea_rock_climbing_activity1 => 'Prenotate una sessione per principianti';

  @override
  String get planning_dateIdea_rock_climbing_activity2 => 'Scegliete una via ciascuno';

  @override
  String get planning_dateIdea_rock_climbing_activity3 => 'Fate il tifo da terra';

  @override
  String get planning_dateIdea_rock_climbing_activity4 => 'Dividetevi uno snack quando avete finito';

  @override
  String get planning_dateIdea_football_kickabout_title => 'Partita di calcio';

  @override
  String get planning_dateIdea_football_kickabout_about => 'Tirate calci a un pallone in un campo aperto o per strada. Un gioco semplice, con spazio per un po\' di sana competizione.';

  @override
  String get planning_dateIdea_football_kickabout_activity1 => 'Tirate dei rigori a vicenda';

  @override
  String get planning_dateIdea_football_kickabout_activity2 => 'Giocate passaggi a due tocchi';

  @override
  String get planning_dateIdea_football_kickabout_activity3 => 'Fate le porte con le scarpe';

  @override
  String get planning_dateIdea_football_kickabout_activity4 => 'Stringetevi la mano e dichiarate il pareggio';

  @override
  String get planning_dateIdea_roller_skating_title => 'Pattinaggio a rotelle';

  @override
  String get planning_dateIdea_roller_skating_about => 'Allacciate i pattini e giratevi intorno a una pista o su un percorso liscio. È giocoso e un po\' nostalgico.';

  @override
  String get planning_dateIdea_roller_skating_activity1 => 'Tenetevi per mano per il primo giro';

  @override
  String get planning_dateIdea_roller_skating_activity2 => 'Scegliete una playlist di una volta';

  @override
  String get planning_dateIdea_roller_skating_activity3 => 'Provate una piroetta';

  @override
  String get planning_dateIdea_roller_skating_activity4 => 'Premiatevi con uno snack';

  @override
  String get planning_dateIdea_couples_workout_title => 'Allenamento di coppia';

  @override
  String get planning_dateIdea_couples_workout_about => 'Fate insieme un breve allenamento a casa e spingetevi a vicenda. Sudare fianco a fianco è un modo silenzioso di fare squadra.';

  @override
  String get planning_dateIdea_couples_workout_activity1 => 'Scegliete cinque esercizi semplici';

  @override
  String get planning_dateIdea_couples_workout_activity2 => 'Contate le ripetizioni a vicenda';

  @override
  String get planning_dateIdea_couples_workout_activity3 => 'Fate una sfida di plank';

  @override
  String get planning_dateIdea_couples_workout_activity4 => 'Defaticatevi con acqua e stretching';

  @override
  String get planning_dateIdea_walk_and_talk_title => 'Camminare e parlare';

  @override
  String get planning_dateIdea_walk_and_talk_about => 'Fate una lunga camminata a passo svelto, senza meta. Camminando si parla più facilmente, soprattutto delle cose importanti.';

  @override
  String get planning_dateIdea_walk_and_talk_activity1 => 'Scegliete un quartiere che non conoscete';

  @override
  String get planning_dateIdea_walk_and_talk_activity2 => 'Lasciate il telefono in tasca';

  @override
  String get planning_dateIdea_walk_and_talk_activity3 => 'Fatevi a vicenda una grande domanda';

  @override
  String get planning_dateIdea_walk_and_talk_activity4 => 'Finite in un posto dove mangiare qualcosa';

  @override
  String get planning_dateIdea_video_games_title => 'Videogiochi';

  @override
  String get planning_dateIdea_video_games_about => 'Scegliete un gioco da fare insieme, in squadra o da rivali. Vincere e perdere insieme crea belle storie.';

  @override
  String get planning_dateIdea_video_games_activity1 => 'Scegliete un gioco cooperativo';

  @override
  String get planning_dateIdea_video_games_activity2 => 'Fate una rivincita veloce';

  @override
  String get planning_dateIdea_video_games_activity3 => 'Chi perde sceglie gli snack';

  @override
  String get planning_dateIdea_video_games_activity4 => 'Insegnatevi un gioco nuovo';

  @override
  String get planning_dateIdea_puzzle_games_title => 'Giochi di logica';

  @override
  String get planning_dateIdea_puzzle_games_about => 'Lavorate fianco a fianco su indovinelli, rompicapi o enigmi logici. Risolvere problemi insieme fa stare bene.';

  @override
  String get planning_dateIdea_puzzle_games_activity1 => 'Scegliete un libro o un\'app di enigmi';

  @override
  String get planning_dateIdea_puzzle_games_activity2 => 'Fate a gara a risolverne uno ciascuno';

  @override
  String get planning_dateIdea_puzzle_games_activity3 => 'Inventatevi indovinelli a vicenda';

  @override
  String get planning_dateIdea_puzzle_games_activity4 => 'Festeggiate ogni enigma difficile che risolvete';

  @override
  String get planning_dateIdea_game_night_title => 'Serata giochi';

  @override
  String get planning_dateIdea_game_night_about => 'Sgombrate il tavolo e giocate ai vostri giochi preferiti. È facile, costa poco e vi fa sempre ridere.';

  @override
  String get planning_dateIdea_game_night_activity1 => 'Scegliete tre giochi da alternare';

  @override
  String get planning_dateIdea_game_night_activity2 => 'Tenete un punteggio complessivo';

  @override
  String get planning_dateIdea_game_night_activity3 => 'Stabilite un premio buffo';

  @override
  String get planning_dateIdea_game_night_activity4 => 'Preparate degli snack da dividere';

  @override
  String get planning_dateIdea_card_tournament_title => 'Torneo di carte';

  @override
  String get planning_dateIdea_card_tournament_about => 'Giocate a qualche gioco di carte e tenete una classifica complessiva. Una piccola posta rende tutto emozionante.';

  @override
  String get planning_dateIdea_card_tournament_activity1 => 'Giocate a tre giochi di carte diversi';

  @override
  String get planning_dateIdea_card_tournament_activity2 => 'Tenete la classifica su carta';

  @override
  String get planning_dateIdea_card_tournament_activity3 => 'Stabilite un premio per chi vince';

  @override
  String get planning_dateIdea_card_tournament_activity4 => 'Insegnatevi un gioco';

  @override
  String get planning_dateIdea_trivia_night_title => 'Serata quiz';

  @override
  String get planning_dateIdea_trivia_night_about => 'Interrogatevi su argomenti che conoscete e su altri che non conoscete. Scoprite che cosa sa l\'altro.';

  @override
  String get planning_dateIdea_trivia_night_activity1 => 'Scrivete dieci domande ciascuno';

  @override
  String get planning_dateIdea_trivia_night_activity2 => 'Create una categoria a vicenda';

  @override
  String get planning_dateIdea_trivia_night_activity3 => 'Tenete il punteggio';

  @override
  String get planning_dateIdea_trivia_night_activity4 => 'Chi perde lava i piatti';

  @override
  String get planning_dateIdea_scavenger_hunt_title => 'Caccia al tesoro';

  @override
  String get planning_dateIdea_scavenger_hunt_about => 'Nascondetevi a vicenda degli indizi per casa o nel quartiere. L\'inseguimento è metà del divertimento.';

  @override
  String get planning_dateIdea_scavenger_hunt_activity1 => 'Scrivete cinque indizi ciascuno';

  @override
  String get planning_dateIdea_scavenger_hunt_activity2 => 'Nascondete un piccolo premio alla fine';

  @override
  String get planning_dateIdea_scavenger_hunt_activity3 => 'Cronometratevi a vicenda';

  @override
  String get planning_dateIdea_scavenger_hunt_activity4 => 'Scambiatevi i ruoli e ricominciate';

  @override
  String get planning_dateIdea_escape_room_title => 'Escape room';

  @override
  String get planning_dateIdea_escape_room_about => 'Collaborate per risolvere gli enigmi prima che scada il tempo. Mostra quanto ragionate bene in due.';

  @override
  String get planning_dateIdea_escape_room_activity1 => 'Prenotate una stanza adatta ai principianti';

  @override
  String get planning_dateIdea_escape_room_activity2 => 'Dividetevi gli enigmi';

  @override
  String get planning_dateIdea_escape_room_activity3 => 'Dite le vostre idee ad alta voce';

  @override
  String get planning_dateIdea_escape_room_activity4 => 'Parlatene dopo';

  @override
  String get planning_dateIdea_arcade_visit_title => 'Giornata in sala giochi';

  @override
  String get planning_dateIdea_arcade_visit_about => 'Passate un pomeriggio tra i classici giochi da sala e i premi. Solo gioco, senza niente da dimostrare.';

  @override
  String get planning_dateIdea_arcade_visit_activity1 => 'Fissate un budget di gettoni ciascuno';

  @override
  String get planning_dateIdea_arcade_visit_activity2 => 'Fate una gara a un gioco';

  @override
  String get planning_dateIdea_arcade_visit_activity3 => 'Provate a vincere un premio buffo';

  @override
  String get planning_dateIdea_arcade_visit_activity4 => 'Dividetevi un grande snack';

  @override
  String get planning_dateIdea_charades_title => 'Mimo';

  @override
  String get planning_dateIdea_charades_about => 'Mimate le parole senza emettere suoni e indovinate quelle dell\'altro. Riderete in pochi minuti.';

  @override
  String get planning_dateIdea_charades_activity1 => 'Scrivete parole su dei bigliettini';

  @override
  String get planning_dateIdea_charades_activity2 => 'Impostate un timer di un minuto';

  @override
  String get planning_dateIdea_charades_activity3 => 'Mimate un film o una canzone';

  @override
  String get planning_dateIdea_charades_activity4 => 'Provate a farvi ridere a vicenda';

  @override
  String get planning_dateIdea_ludo_night_title => 'Serata Ludo';

  @override
  String get planning_dateIdea_ludo_night_about => 'Giocate a un classico gioco da tavolo che conoscete entrambi fin da bambini. Barare un po\' per scherzo è incoraggiato.';

  @override
  String get planning_dateIdea_ludo_night_activity1 => 'Tirate i dadi per decidere chi inizia';

  @override
  String get planning_dateIdea_ludo_night_activity2 => 'Stabilite un piccolo premio';

  @override
  String get planning_dateIdea_ludo_night_activity3 => 'Giocate un secondo round';

  @override
  String get planning_dateIdea_ludo_night_activity4 => 'Raccontatevi i giochi dell\'infanzia';

  @override
  String get planning_dateIdea_draw_and_guess_title => 'Disegna e indovina';

  @override
  String get planning_dateIdea_draw_and_guess_about => 'A turno, uno disegna e l\'altro indovina che cos\'è. Sono i brutti disegni a renderlo bello.';

  @override
  String get planning_dateIdea_draw_and_guess_activity1 => 'Scrivete idee su dei bigliettini';

  @override
  String get planning_dateIdea_draw_and_guess_activity2 => 'Disegnate per trenta secondi';

  @override
  String get planning_dateIdea_draw_and_guess_activity3 => 'Provate con la mano meno abile';

  @override
  String get planning_dateIdea_draw_and_guess_activity4 => 'Conservate i disegni migliori';

  @override
  String get planning_dateIdea_jigsaw_puzzle_title => 'Puzzle';

  @override
  String get planning_dateIdea_jigsaw_puzzle_about => 'Passate una serata su un grande puzzle. Lavorate insieme a una cosa sola e alla fine avete qualcosa da guardare.';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity1 => 'Sistemate prima i pezzi dei bordi';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity2 => 'Dividetevi una teiera di tè';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity3 => 'Mettete un po\' di musica';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity4 => 'Incorniciatelo se vi piace';

  @override
  String get planning_dateIdea_word_games_title => 'Giochi di parole';

  @override
  String get planning_dateIdea_word_games_about => 'Giocate a Scarabeo, a catene di parole o a qualsiasi gioco di parole. È tranquillo e intelligente, e una buona scusa per parlare.';

  @override
  String get planning_dateIdea_word_games_activity1 => 'Giocate un turno a Scarabeo';

  @override
  String get planning_dateIdea_word_games_activity2 => 'Provate le catene di parole in auto';

  @override
  String get planning_dateIdea_word_games_activity3 => 'Inventate una parola nuova e il suo significato';

  @override
  String get planning_dateIdea_word_games_activity4 => 'Scegliete un tema per ogni round';

  @override
  String get planning_dateIdea_oware_or_draughts_title => 'Oware o dama';

  @override
  String get planning_dateIdea_oware_or_draughts_about => 'Giocate a un classico gioco di strategia su una scacchiera. Pensare in silenzio fianco a fianco è un bel modo di stare vicini.';

  @override
  String get planning_dateIdea_oware_or_draughts_activity1 => 'Preparate la scacchiera con degli snack';

  @override
  String get planning_dateIdea_oware_or_draughts_activity2 => 'Giocate al meglio delle tre';

  @override
  String get planning_dateIdea_oware_or_draughts_activity3 => 'Concedetevi di annullare una mossa a testa';

  @override
  String get planning_dateIdea_oware_or_draughts_activity4 => 'Insegnate le regole a un amico più tardi';

  @override
  String get planning_dateIdea_movie_night_at_home_title => 'Serata film a casa';

  @override
  String get planning_dateIdea_movie_night_at_home_about => 'Scegliete un film, abbassate le luci e mettetevi comodi. È facile e comodo, ed è sempre una bella serata.';

  @override
  String get planning_dateIdea_movie_night_at_home_activity1 => 'A turno, scegliete il film';

  @override
  String get planning_dateIdea_movie_night_at_home_activity2 => 'Fate i popcorn o altri snack';

  @override
  String get planning_dateIdea_movie_night_at_home_activity3 => 'Preparate cuscini e coperte';

  @override
  String get planning_dateIdea_movie_night_at_home_activity4 => 'Parlate del finale';

  @override
  String get planning_dateIdea_blanket_fort_title => 'Tenda di coperte';

  @override
  String get planning_dateIdea_blanket_fort_about => 'Costruite una tenda con coperte e cuscini e nascondetevi dentro. Tornate bambini per un po\'.';

  @override
  String get planning_dateIdea_blanket_fort_activity1 => 'Usate sedie e lenzuola per la struttura';

  @override
  String get planning_dateIdea_blanket_fort_activity2 => 'Aggiungete delle lucine, se le avete';

  @override
  String get planning_dateIdea_blanket_fort_activity3 => 'Portate dentro snack e cuscini';

  @override
  String get planning_dateIdea_blanket_fort_activity4 => 'Leggete o guardate qualcosa lì dentro';

  @override
  String get planning_dateIdea_breakfast_in_bed_title => 'Colazione a letto';

  @override
  String get planning_dateIdea_breakfast_in_bed_about => 'Preparate la colazione e portatela a letto. Un inizio lento rende più gentile tutta la giornata.';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity1 => 'Cucinate qualcosa di semplice ma speciale';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity2 => 'Aggiungete dei fiori o un biglietto';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity3 => 'Mangiate con calma e parlate';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity4 => 'Lasciate stare il telefono finché non avete finito';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_title => 'Cena a lume di candela a casa';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_about => 'Apparecchiate bene, accendete le candele e cucinate un buon pasto. Impegnarsi a casa sembra speciale.';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity1 => 'Pianificate un menu per due';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity2 => 'Apparecchiate con cura';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity3 => 'Mettete una musica soft';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity4 => 'Condividete una cosa di cui siete grati';

  @override
  String get planning_dateIdea_photo_album_night_title => 'Serata album di foto';

  @override
  String get planning_dateIdea_photo_album_night_about => 'Sfogliate vecchie foto e ricordate i momenti belli. Vedere quanta strada avete fatto scalda il cuore.';

  @override
  String get planning_dateIdea_photo_album_night_activity1 => 'Scegliete ciascuno la vostra foto preferita';

  @override
  String get planning_dateIdea_photo_album_night_activity2 => 'Raccontate la storia dietro ognuna';

  @override
  String get planning_dateIdea_photo_album_night_activity3 => 'Sceglietene alcune da stampare';

  @override
  String get planning_dateIdea_photo_album_night_activity4 => 'Aggiungete una foto nuova di stasera';

  @override
  String get planning_dateIdea_indoor_picnic_title => 'Picnic in casa';

  @override
  String get planning_dateIdea_indoor_picnic_about => 'Stendete un telo sul pavimento e mangiate come se foste all\'aperto. La pioggia non può annullare questo.';

  @override
  String get planning_dateIdea_indoor_picnic_activity1 => 'Stendete un telo o una coperta';

  @override
  String get planning_dateIdea_indoor_picnic_activity2 => 'Preparate cibo da mangiare con le mani';

  @override
  String get planning_dateIdea_indoor_picnic_activity3 => 'Mettete un po\' di musica';

  @override
  String get planning_dateIdea_indoor_picnic_activity4 => 'Fate finta di essere in vacanza';

  @override
  String get planning_dateIdea_karaoke_at_home_title => 'Karaoke a casa';

  @override
  String get planning_dateIdea_karaoke_at_home_about => 'Cantate le vostre canzoni preferite, male o bene come vi pare. È un ottimo modo di fare gli sciocchi insieme.';

  @override
  String get planning_dateIdea_karaoke_at_home_activity1 => 'Trovate online i video con i testi';

  @override
  String get planning_dateIdea_karaoke_at_home_activity2 => 'Create una playlist di duetti';

  @override
  String get planning_dateIdea_karaoke_at_home_activity3 => 'Scegliete una canzone a vicenda';

  @override
  String get planning_dateIdea_karaoke_at_home_activity4 => 'Datevi un voto a vicenda';

  @override
  String get planning_dateIdea_bake_together_title => 'Cucinare dolci insieme';

  @override
  String get planning_dateIdea_bake_together_about => 'Preparate da zero una torta, del pane o dei biscotti. La cucina profuma di buono e avete qualcosa da dividere.';

  @override
  String get planning_dateIdea_bake_together_activity1 => 'Scegliete una ricetta che non avete mai provato';

  @override
  String get planning_dateIdea_bake_together_activity2 => 'Dividetevi i passaggi';

  @override
  String get planning_dateIdea_bake_together_activity3 => 'Decoratelo insieme';

  @override
  String get planning_dateIdea_bake_together_activity4 => 'Portate una fetta a un vicino';

  @override
  String get planning_dateIdea_read_together_title => 'Leggere insieme';

  @override
  String get planning_dateIdea_read_together_about => 'Sedetevi fianco a fianco e leggete, oppure leggete ad alta voce a turno. È un modo calmo di stare vicini.';

  @override
  String get planning_dateIdea_read_together_activity1 => 'Scegliete un libro da leggere ad alta voce';

  @override
  String get planning_dateIdea_read_together_activity2 => 'Scambiatevi le pagine';

  @override
  String get planning_dateIdea_read_together_activity3 => 'Condividete una frase preferita';

  @override
  String get planning_dateIdea_read_together_activity4 => 'Preparate un tè o una bevanda calda';

  @override
  String get planning_dateIdea_series_marathon_title => 'Maratona di serie TV';

  @override
  String get planning_dateIdea_series_marathon_about => 'Scegliete una serie e guardate diversi episodi di fila. Avere qualcosa che seguite entrambi vi dà un argomento di cui parlare.';

  @override
  String get planning_dateIdea_series_marathon_activity1 => 'Scegliete insieme una serie nuova';

  @override
  String get planning_dateIdea_series_marathon_activity2 => 'Preparate gli snack in anticipo';

  @override
  String get planning_dateIdea_series_marathon_activity3 => 'Fate pausa per indovinare cosa succede';

  @override
  String get planning_dateIdea_series_marathon_activity4 => 'Fissate la sera dopo per continuare';

  @override
  String get planning_dateIdea_music_swap_night_title => 'Serata scambio di musica';

  @override
  String get planning_dateIdea_music_swap_night_about => 'A turno, fate ascoltare canzoni che contano per voi e dite perché. Con la musica si scoprono tante cose l\'uno dell\'altro.';

  @override
  String get planning_dateIdea_music_swap_night_activity1 => 'Scegliete cinque canzoni ciascuno';

  @override
  String get planning_dateIdea_music_swap_night_activity2 => 'Spiegate che cosa significa ognuna per voi';

  @override
  String get planning_dateIdea_music_swap_night_activity3 => 'Create una playlist condivisa';

  @override
  String get planning_dateIdea_music_swap_night_activity4 => 'Ballate sulla più bella';

  @override
  String get planning_dateIdea_dream_home_planning_title => 'Progettare la casa dei sogni';

  @override
  String get planning_dateIdea_dream_home_planning_about => 'Descrivete la casa che vi piacerebbe condividere un giorno e disegnatela. È un modo dolce di parlare del futuro.';

  @override
  String get planning_dateIdea_dream_home_planning_activity1 => 'Disegnate una piantina approssimativa';

  @override
  String get planning_dateIdea_dream_home_planning_activity2 => 'Scegliete colori e mobili';

  @override
  String get planning_dateIdea_dream_home_planning_activity3 => 'Decidete dove va il giardino';

  @override
  String get planning_dateIdea_dream_home_planning_activity4 => 'Salvate un elenco delle idee migliori';

  @override
  String get planning_dateIdea_slow_morning_in_title => 'Mattinata lenta in casa';

  @override
  String get planning_dateIdea_slow_morning_in_about => 'Restate a casa, dormite un po\' di più e non fate niente di particolare. Riposare insieme è un regalo in una settimana piena.';

  @override
  String get planning_dateIdea_slow_morning_in_activity1 => 'Preparate una colazione lunga';

  @override
  String get planning_dateIdea_slow_morning_in_activity2 => 'Leggete o ascoltate musica';

  @override
  String get planning_dateIdea_slow_morning_in_activity3 => 'Restate in pigiama';

  @override
  String get planning_dateIdea_slow_morning_in_activity4 => 'Fate una breve passeggiata se ne avete voglia';

  @override
  String get planning_dateIdea_art_class_title => 'Corso d\'arte';

  @override
  String get planning_dateIdea_art_class_about => 'Imparate a disegnare o dipingere con un insegnante che vi guida. Vi vedete provare qualcosa di nuovo.';

  @override
  String get planning_dateIdea_art_class_activity1 => 'Scegliete un corso per principianti';

  @override
  String get planning_dateIdea_art_class_activity2 => 'Dipingete la stessa cosa e confrontate';

  @override
  String get planning_dateIdea_art_class_activity3 => 'Incorniciate l\'opera che preferite';

  @override
  String get planning_dateIdea_art_class_activity4 => 'Appendetela a casa';

  @override
  String get planning_dateIdea_write_poems_title => 'Scrivere poesie';

  @override
  String get planning_dateIdea_write_poems_about => 'Scrivete una breve poesia a vicenda e leggetela ad alta voce. Anche parole goffe, ma dal cuore, contano molto.';

  @override
  String get planning_dateIdea_write_poems_activity1 => 'Scegliete un tema o un ricordo';

  @override
  String get planning_dateIdea_write_poems_activity2 => 'Scrivete per dieci minuti';

  @override
  String get planning_dateIdea_write_poems_activity3 => 'Leggete la vostra ad alta voce';

  @override
  String get planning_dateIdea_write_poems_activity4 => 'Conservatele in un quaderno condiviso';

  @override
  String get planning_dateIdea_paint_together_title => 'Dipingere insieme';

  @override
  String get planning_dateIdea_paint_together_about => 'Preparate carta e colori e create qualcosa fianco a fianco. Qui non c\'è giusto o sbagliato.';

  @override
  String get planning_dateIdea_paint_together_activity1 => 'Dipingete la stessa vista e confrontate';

  @override
  String get planning_dateIdea_paint_together_activity2 => 'Provate a dipingere a occhi chiusi';

  @override
  String get planning_dateIdea_paint_together_activity3 => 'Appendete i vostri lavori alla parete';

  @override
  String get planning_dateIdea_paint_together_activity4 => 'Aggiungete la data';

  @override
  String get planning_dateIdea_pottery_class_title => 'Corso di ceramica';

  @override
  String get planning_dateIdea_pottery_class_about => 'Sporcatevi le mani modellando l\'argilla al tornio o a mano. Alla fine avrete qualcosa fatto insieme.';

  @override
  String get planning_dateIdea_pottery_class_activity1 => 'Prenotate un corso per principianti';

  @override
  String get planning_dateIdea_pottery_class_activity2 => 'Fate una tazza a vicenda';

  @override
  String get planning_dateIdea_pottery_class_activity3 => 'Ridete di quelle storte';

  @override
  String get planning_dateIdea_pottery_class_activity4 => 'Ritiratele dopo la cottura';

  @override
  String get planning_dateIdea_photo_walk_title => 'Passeggiata fotografica';

  @override
  String get planning_dateIdea_photo_walk_about => 'Camminate con una fotocamera o il telefono e fotografate quello che attira la vostra attenzione. Scoprite come l\'altro vede il mondo.';

  @override
  String get planning_dateIdea_photo_walk_activity1 => 'Scegliete un tema, come porte o colori';

  @override
  String get planning_dateIdea_photo_walk_activity2 => 'A turno, scegliete i soggetti';

  @override
  String get planning_dateIdea_photo_walk_activity3 => 'Fatevi un ritratto a vicenda';

  @override
  String get planning_dateIdea_photo_walk_activity4 => 'Scegliete le vostre tre migliori alla fine';

  @override
  String get planning_dateIdea_write_a_song_title => 'Scrivere una canzone';

  @override
  String get planning_dateIdea_write_a_song_about => 'Scrivete le parole, o una melodia, per una canzone solo vostra. Non deve essere bella per essere speciale.';

  @override
  String get planning_dateIdea_write_a_song_activity1 => 'Scegliete un argomento che conta per voi';

  @override
  String get planning_dateIdea_write_a_song_activity2 => 'Scrivete insieme un ritornello';

  @override
  String get planning_dateIdea_write_a_song_activity3 => 'Canticchiate una melodia';

  @override
  String get planning_dateIdea_write_a_song_activity4 => 'Registratela con il telefono';

  @override
  String get planning_dateIdea_scrapbook_title => 'Album dei ricordi';

  @override
  String get planning_dateIdea_scrapbook_about => 'Tagliate, incollate e scrivete ricordi in un libro. Diventa qualcosa che potete conservare per anni.';

  @override
  String get planning_dateIdea_scrapbook_activity1 => 'Raccogliete foto e biglietti';

  @override
  String get planning_dateIdea_scrapbook_activity2 => 'Scrivete una riga sotto ognuno';

  @override
  String get planning_dateIdea_scrapbook_activity3 => 'Decorate le pagine';

  @override
  String get planning_dateIdea_scrapbook_activity4 => 'Lasciate le ultime pagine in bianco per dopo';

  @override
  String get planning_dateIdea_diy_gift_title => 'Regalo fatto a mano';

  @override
  String get planning_dateIdea_diy_gift_about => 'Fate un piccolo regalo per qualcuno che amate entrambi. Farlo insieme è già un regalo.';

  @override
  String get planning_dateIdea_diy_gift_activity1 => 'Scegliete a chi fare una sorpresa';

  @override
  String get planning_dateIdea_diy_gift_activity2 => 'Scegliete qualcosa di facile da fare';

  @override
  String get planning_dateIdea_diy_gift_activity3 => 'Scrivete insieme un biglietto';

  @override
  String get planning_dateIdea_diy_gift_activity4 => 'Nascondetelo fino al giorno';

  @override
  String get planning_dateIdea_learn_an_instrument_title => 'Imparare uno strumento';

  @override
  String get planning_dateIdea_learn_an_instrument_about => 'Prendete una chitarra, una tastiera o un tamburo e imparate insieme una canzone semplice. Imparare da zero è più facile se non siete soli.';

  @override
  String get planning_dateIdea_learn_an_instrument_activity1 => 'Trovate un tutorial per principianti';

  @override
  String get planning_dateIdea_learn_an_instrument_activity2 => 'Imparate una canzone semplice';

  @override
  String get planning_dateIdea_learn_an_instrument_activity3 => 'A turno, suonate e cantate';

  @override
  String get planning_dateIdea_learn_an_instrument_activity4 => 'Suonatela a un amico più tardi';

  @override
  String get planning_dateIdea_make_a_short_film_title => 'Girare un cortometraggio';

  @override
  String get planning_dateIdea_make_a_short_film_about => 'Filmate una piccola storia con i vostri telefoni. Pianificarla e recitarla insieme è molto divertente.';

  @override
  String get planning_dateIdea_make_a_short_film_activity1 => 'Scrivete una breve storia con un colpo di scena';

  @override
  String get planning_dateIdea_make_a_short_film_activity2 => 'Assegnatevi i ruoli';

  @override
  String get planning_dateIdea_make_a_short_film_activity3 => 'Girate in poche riprese';

  @override
  String get planning_dateIdea_make_a_short_film_activity4 => 'Guardatelo con i popcorn';

  @override
  String get planning_dateIdea_sketch_each_other_title => 'Schizzarsi a vicenda';

  @override
  String get planning_dateIdea_sketch_each_other_about => 'Disegnate i vostri ritratti, comunque vengano. Guardare qualcuno con attenzione è una forma di cura.';

  @override
  String get planning_dateIdea_sketch_each_other_activity1 => 'Sedetevi uno di fronte all\'altro';

  @override
  String get planning_dateIdea_sketch_each_other_activity2 => 'Disegnate per dieci minuti';

  @override
  String get planning_dateIdea_sketch_each_other_activity3 => 'Scambiatevi i disegni e confrontateli';

  @override
  String get planning_dateIdea_sketch_each_other_activity4 => 'Conservate gli schizzi';

  @override
  String get planning_dateIdea_bead_making_title => 'Creare con le perline';

  @override
  String get planning_dateIdea_bead_making_about => 'Infilate perline per fare braccialetti o collane da regalarvi. Un piccolo lavoro manuale permette di chiacchierare senza pressione.';

  @override
  String get planning_dateIdea_bead_making_activity1 => 'Scegliete i colori a vicenda';

  @override
  String get planning_dateIdea_bead_making_activity2 => 'Scegliete un significato per ogni colore';

  @override
  String get planning_dateIdea_bead_making_activity3 => 'Scambiatevi i pezzi finiti';

  @override
  String get planning_dateIdea_bead_making_activity4 => 'Indossateli quando uscite';

  @override
  String get planning_dateIdea_tie_dye_day_title => 'Giornata tie-dye';

  @override
  String get planning_dateIdea_tie_dye_day_about => 'Tingete vecchi tessuti o magliette con motivi vivaci. Resterete sorpresi da come viene ognuno.';

  @override
  String get planning_dateIdea_tie_dye_day_activity1 => 'Scegliete capi di cotone semplice';

  @override
  String get planning_dateIdea_tie_dye_day_activity2 => 'Piegate e legate in modi diversi';

  @override
  String get planning_dateIdea_tie_dye_day_activity3 => 'Apriteli insieme';

  @override
  String get planning_dateIdea_tie_dye_day_activity4 => 'Appendeteli ad asciugare';

  @override
  String get planning_dateIdea_try_a_new_restaurant_title => 'Provare un nuovo ristorante';

  @override
  String get planning_dateIdea_try_a_new_restaurant_about => 'Scegliete un posto dove nessuno dei due è mai stato e ordinate qualcosa che di solito non mangiate. È una piccola avventura a cena.';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity1 => 'Scegliete una cucina che non avete provato';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity2 => 'Ordinate un piatto ciascuno da dividere';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity3 => 'Dategli un voto da uno a dieci';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity4 => 'Decidete se ci tornerete';

  @override
  String get planning_dateIdea_cook_something_new_together_title => 'Cucinare insieme qualcosa di nuovo';

  @override
  String get planning_dateIdea_cook_something_new_together_about => 'Scegliete una ricetta che non avete mai fatto e cucinatela fianco a fianco. Dividersi il lavoro rende il pasto più buono.';

  @override
  String get planning_dateIdea_cook_something_new_together_activity1 => 'Scegliete una ricetta e fate la spesa';

  @override
  String get planning_dateIdea_cook_something_new_together_activity2 => 'Dividetevi i compiti in cucina';

  @override
  String get planning_dateIdea_cook_something_new_together_activity3 => 'Assaggiate mentre cucinate';

  @override
  String get planning_dateIdea_cook_something_new_together_activity4 => 'Mangiate a lume di candela';

  @override
  String get planning_dateIdea_street_food_crawl_title => 'Giro di street food';

  @override
  String get planning_dateIdea_street_food_crawl_about => 'Andate da una bancarella all\'altra e assaggiate un boccone a ognuna. Costa poco, è buono ed è un bel modo di vedere la vostra città.';

  @override
  String get planning_dateIdea_street_food_crawl_activity1 => 'Fissate un piccolo budget ciascuno';

  @override
  String get planning_dateIdea_street_food_crawl_activity2 => 'Provate qualcosa di cui non sapete il nome';

  @override
  String get planning_dateIdea_street_food_crawl_activity3 => 'Date un voto a ogni tappa';

  @override
  String get planning_dateIdea_street_food_crawl_activity4 => 'Finite con qualcosa di dolce';

  @override
  String get planning_dateIdea_market_trip_and_cook_title => 'Mercato e cucina';

  @override
  String get planning_dateIdea_market_trip_and_cook_about => 'Fate la spesa insieme in un mercato locale, poi cucinate con quello che avete comprato. Scegliere insieme cibo fresco è un piacere.';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity1 => 'Scegliete tre ingredienti ciascuno';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity2 => 'Contrattate insieme';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity3 => 'Pianificate il pasto mentre tornate a casa';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity4 => 'Cucinatelo e mangiatelo quella sera';

  @override
  String get planning_dateIdea_wine_tasting_title => 'Degustazione';

  @override
  String get planning_dateIdea_wine_tasting_about => 'Assaggiate qualche vino o succo e parlate di ciò che notate. Rallentare per assaporare rende speciale la serata.';

  @override
  String get planning_dateIdea_wine_tasting_activity1 => 'Sceglietene tre da provare';

  @override
  String get planning_dateIdea_wine_tasting_activity2 => 'Descrivete ogni sapore';

  @override
  String get planning_dateIdea_wine_tasting_activity3 => 'Abbinateli a degli snack';

  @override
  String get planning_dateIdea_wine_tasting_activity4 => 'Scegliete un preferito';

  @override
  String get planning_dateIdea_pizza_from_scratch_title => 'Pizza fatta in casa';

  @override
  String get planning_dateIdea_pizza_from_scratch_about => 'Fate l\'impasto, stendetelo e riempitelo di condimenti. Ognuno ha esattamente la pizza che vuole.';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity1 => 'Fate l\'impasto insieme';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity2 => 'Scegliete i condimenti a vicenda';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity3 => 'Cuocete e confrontate';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity4 => 'Portate una fetta a un vicino';

  @override
  String get planning_dateIdea_dessert_crawl_title => 'Giro di dolci';

  @override
  String get planning_dateIdea_dessert_crawl_about => 'Saltate la cena e passate da un dolcetto all\'altro. È giocoso e un po\' ribelle.';

  @override
  String get planning_dateIdea_dessert_crawl_activity1 => 'Scegliete tre posti dolci';

  @override
  String get planning_dateIdea_dessert_crawl_activity2 => 'Dividetevi un dolce in ognuno';

  @override
  String get planning_dateIdea_dessert_crawl_activity3 => 'Dategli un voto';

  @override
  String get planning_dateIdea_dessert_crawl_activity4 => 'Scegliete il vincitore assoluto';

  @override
  String get planning_dateIdea_coffee_or_tea_date_title => 'Caffè o tè insieme';

  @override
  String get planning_dateIdea_coffee_or_tea_date_about => 'Scegliete un caffè accogliente e sedetevi con una bevanda calda per tutto il tempo che volete. Nessuna fretta, solo tempo per parlare.';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity1 => 'Scegliete un posto che nessuno dei due conosce';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity2 => 'Ordinate qualcosa di nuovo';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity3 => 'Fatevi tre domande a vicenda';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity4 => 'Lasciate il telefono nella borsa';

  @override
  String get planning_dateIdea_ice_cream_run_title => 'Gelato insieme';

  @override
  String get planning_dateIdea_ice_cream_run_about => 'Andate a piedi alla vostra gelateria preferita e portate i gelati in un bel posto. Costa poco, è dolce ed è sempre un bel momento.';

  @override
  String get planning_dateIdea_ice_cream_run_activity1 => 'Provate un gusto che non avete mai provato';

  @override
  String get planning_dateIdea_ice_cream_run_activity2 => 'Scambiatevi le palline a metà';

  @override
  String get planning_dateIdea_ice_cream_run_activity3 => 'Trovate una panchina dove sedervi';

  @override
  String get planning_dateIdea_ice_cream_run_activity4 => 'Tornate a casa a passo lento';

  @override
  String get planning_dateIdea_backyard_cookout_title => 'Grigliata in giardino';

  @override
  String get planning_dateIdea_backyard_cookout_about => 'Grigliate, friggete o arrostite qualcosa all\'aperto e mangiatelo appena fatto. Cucinare fuori fa sembrare tutto una festa per due.';

  @override
  String get planning_dateIdea_backyard_cookout_activity1 => 'Scegliete che cosa grigliare';

  @override
  String get planning_dateIdea_backyard_cookout_activity2 => 'Preparate insieme i contorni';

  @override
  String get planning_dateIdea_backyard_cookout_activity3 => 'Mangiate fuori mentre si fa buio';

  @override
  String get planning_dateIdea_backyard_cookout_activity4 => 'Dividetevi il riordino';

  @override
  String get planning_dateIdea_brunch_date_title => 'Brunch insieme';

  @override
  String get planning_dateIdea_brunch_date_about => 'Incontratevi a tarda mattina per un pasto lungo e rilassato. È un bel punto d\'incontro tra colazione e pranzo.';

  @override
  String get planning_dateIdea_brunch_date_activity1 => 'Scegliete un posto con un bel menu';

  @override
  String get planning_dateIdea_brunch_date_activity2 => 'Ordinate da dividere';

  @override
  String get planning_dateIdea_brunch_date_activity3 => 'Fermatevi ancora con una seconda bevanda';

  @override
  String get planning_dateIdea_brunch_date_activity4 => 'Fate una passeggiata dopo';

  @override
  String get planning_dateIdea_cooking_class_title => 'Corso di cucina';

  @override
  String get planning_dateIdea_cooking_class_about => 'Iscrivetevi a un corso e imparate un piatto nuovo da un cuoco. Ve ne andate con una nuova abilità e la pancia piena.';

  @override
  String get planning_dateIdea_cooking_class_activity1 => 'Scegliete un piatto di un\'altra cultura';

  @override
  String get planning_dateIdea_cooking_class_activity2 => 'Lavorate come una squadra';

  @override
  String get planning_dateIdea_cooking_class_activity3 => 'Assaggiate il lavoro dell\'altro';

  @override
  String get planning_dateIdea_cooking_class_activity4 => 'Cucinatelo di nuovo a casa';

  @override
  String get planning_dateIdea_cook_each_others_favourite_title => 'Cucinare il piatto preferito dell\'altro';

  @override
  String get planning_dateIdea_cook_each_others_favourite_about => 'Ciascuno cucina il piatto che l\'altro ama di più. Mostra che fate attenzione a ciò che conta per l\'altro.';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity1 => 'Chiedete la ricetta e la storia';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity2 => 'Cucinate nella stessa cucina';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity3 => 'Servitevi a vicenda';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity4 => 'Dite che cosa vi è piaciuto di più';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_title => 'Assaggio di succhi freschi';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_about => 'Frullate o spremete frutti diversi e provate le combinazioni. È sano, colorato e facile.';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity1 => 'Comprate cinque frutti che vi piacciono';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity2 => 'Mescolate nuove combinazioni';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity3 => 'Date un nome a ognuna';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity4 => 'Votate la migliore';

  @override
  String get planning_dateIdea_museum_visit_title => 'Visita a un museo';

  @override
  String get planning_dateIdea_museum_visit_about => 'Passate un pomeriggio a guardare cose del passato. In ogni sala troverete qualcosa di cui parlare.';

  @override
  String get planning_dateIdea_museum_visit_activity1 => 'Scegliete un museo che nessuno dei due ha visitato';

  @override
  String get planning_dateIdea_museum_visit_activity2 => 'Scegliete un\'opera preferita ciascuno';

  @override
  String get planning_dateIdea_museum_visit_activity3 => 'Indovinate la storia dietro un oggetto';

  @override
  String get planning_dateIdea_museum_visit_activity4 => 'Mangiate qualcosa dopo';

  @override
  String get planning_dateIdea_art_gallery_title => 'Galleria d\'arte';

  @override
  String get planning_dateIdea_art_gallery_about => 'Camminate in una galleria e dite che cosa vedete in ogni opera. Scoprirete come ragiona l\'altro.';

  @override
  String get planning_dateIdea_art_gallery_activity1 => 'Scegliete un\'opera che piace a entrambi';

  @override
  String get planning_dateIdea_art_gallery_activity2 => 'Scegliete un\'opera che non piace a nessuno dei due';

  @override
  String get planning_dateIdea_art_gallery_activity3 => 'Indovinate che cosa intendeva l\'artista';

  @override
  String get planning_dateIdea_art_gallery_activity4 => 'Comprate una piccola stampa';

  @override
  String get planning_dateIdea_live_music_title => 'Musica dal vivo';

  @override
  String get planning_dateIdea_live_music_about => 'Andate ad ascoltare una band, un cantante o un coro di persona. Condividere un momento dal vivo è difficile da battere.';

  @override
  String get planning_dateIdea_live_music_activity1 => 'Trovate un concerto locale';

  @override
  String get planning_dateIdea_live_music_activity2 => 'Arrivate presto per un buon posto';

  @override
  String get planning_dateIdea_live_music_activity3 => 'Cantate le canzoni che conoscete';

  @override
  String get planning_dateIdea_live_music_activity4 => 'Parlate della vostra canzone preferita dopo';

  @override
  String get planning_dateIdea_theatre_show_title => 'Spettacolo a teatro';

  @override
  String get planning_dateIdea_theatre_show_about => 'Andate a vedere una commedia, un musical o uno spettacolo di danza. Vestirsi bene e vedere una storia dal vivo ha il sapore di un\'occasione.';

  @override
  String get planning_dateIdea_theatre_show_activity1 => 'Scegliete uno spettacolo adatto a entrambi';

  @override
  String get planning_dateIdea_theatre_show_activity2 => 'Vestitevi un po\' eleganti';

  @override
  String get planning_dateIdea_theatre_show_activity3 => 'Dividetevi uno snack all\'intervallo';

  @override
  String get planning_dateIdea_theatre_show_activity4 => 'Parlate dei personaggi dopo';

  @override
  String get planning_dateIdea_history_walk_title => 'Passeggiata nella storia';

  @override
  String get planning_dateIdea_history_walk_about => 'Camminate nella parte antica della vostra città e leggete le sue storie. Vedrete luoghi familiari in un modo nuovo.';

  @override
  String get planning_dateIdea_history_walk_activity1 => 'Trovate una mappa o una guida online';

  @override
  String get planning_dateIdea_history_walk_activity2 => 'Fermatevi a ogni edificio antico';

  @override
  String get planning_dateIdea_history_walk_activity3 => 'Fate una foto a ogni tappa';

  @override
  String get planning_dateIdea_history_walk_activity4 => 'Cercate ancora una storia dopo';

  @override
  String get planning_dateIdea_bookshop_browse_title => 'Giro in libreria';

  @override
  String get planning_dateIdea_bookshop_browse_about => 'Girate in una libreria e scegliete un libro a vicenda. Regalare un libro dice che conoscete l\'altro.';

  @override
  String get planning_dateIdea_bookshop_browse_activity1 => 'Fissate un piccolo budget';

  @override
  String get planning_dateIdea_bookshop_browse_activity2 => 'Scegliete un libro a vicenda';

  @override
  String get planning_dateIdea_bookshop_browse_activity3 => 'Leggete la prima pagina ad alta voce';

  @override
  String get planning_dateIdea_bookshop_browse_activity4 => 'Bevete qualcosa dopo';

  @override
  String get planning_dateIdea_learn_a_language_title => 'Imparare una lingua';

  @override
  String get planning_dateIdea_learn_a_language_about => 'Imparate qualche frase in una lingua che volete imparare entrambi. Potete esercitarvi l\'uno con l\'altro.';

  @override
  String get planning_dateIdea_learn_a_language_activity1 => 'Scegliete una lingua';

  @override
  String get planning_dateIdea_learn_a_language_activity2 => 'Imparate dieci parole utili';

  @override
  String get planning_dateIdea_learn_a_language_activity3 => 'Interrogatevi a vicenda';

  @override
  String get planning_dateIdea_learn_a_language_activity4 => 'Usatele per tutta la settimana';

  @override
  String get planning_dateIdea_documentary_night_title => 'Serata documentario';

  @override
  String get planning_dateIdea_documentary_night_about => 'Guardate un documentario su un argomento che conoscete poco. Avrete molto di cui parlare dopo.';

  @override
  String get planning_dateIdea_documentary_night_activity1 => 'A turno, scegliete l\'argomento';

  @override
  String get planning_dateIdea_documentary_night_activity2 => 'Fate una pausa per dire che cosa vi ha sorpreso';

  @override
  String get planning_dateIdea_documentary_night_activity3 => 'Cercate una cosa di cui parlava';

  @override
  String get planning_dateIdea_documentary_night_activity4 => 'Decidete che cosa guardare dopo';

  @override
  String get planning_dateIdea_open_mic_night_title => 'Serata open mic';

  @override
  String get planning_dateIdea_open_mic_night_about => 'Andate a un open mic e ascoltate i talenti del posto. È vivace, costa poco e può succedere di tutto.';

  @override
  String get planning_dateIdea_open_mic_night_activity1 => 'Trovate un locale vicino a voi';

  @override
  String get planning_dateIdea_open_mic_night_activity2 => 'Scegliete un\'esibizione preferita';

  @override
  String get planning_dateIdea_open_mic_night_activity3 => 'Applaudite forte';

  @override
  String get planning_dateIdea_open_mic_night_activity4 => 'Sfidatevi a esibirvi';

  @override
  String get planning_dateIdea_local_festival_title => 'Festa locale';

  @override
  String get planning_dateIdea_local_festival_about => 'Andate a un festival, a una fiera o a una sfilata della vostra zona. Unirsi alla folla fa sentire parte di qualcosa.';

  @override
  String get planning_dateIdea_local_festival_activity1 => 'Cercate che cosa c\'è questo mese';

  @override
  String get planning_dateIdea_local_festival_activity2 => 'Provate il cibo della festa';

  @override
  String get planning_dateIdea_local_festival_activity3 => 'Ballate un po\'';

  @override
  String get planning_dateIdea_local_festival_activity4 => 'Fate una foto di gruppo';

  @override
  String get planning_dateIdea_heritage_site_visit_title => 'Visita a un sito storico';

  @override
  String get planning_dateIdea_heritage_site_visit_about => 'Visitate un luogo storico, un castello o un monumento vicino a voi. Capire da dove venite dà profondità alla giornata.';

  @override
  String get planning_dateIdea_heritage_site_visit_activity1 => 'Leggete una breve storia prima di andare';

  @override
  String get planning_dateIdea_heritage_site_visit_activity2 => 'Unitevi a una visita guidata, se c\'è';

  @override
  String get planning_dateIdea_heritage_site_visit_activity3 => 'Fate una foto all\'ingresso';

  @override
  String get planning_dateIdea_heritage_site_visit_activity4 => 'Parlate di quello che avete imparato';

  @override
  String get planning_dateIdea_library_afternoon_title => 'Pomeriggio in biblioteca';

  @override
  String get planning_dateIdea_library_afternoon_about => 'Passate un pomeriggio tranquillo tra gli scaffali e scegliete qualcosa di nuovo. È gratis e rilassante.';

  @override
  String get planning_dateIdea_library_afternoon_activity1 => 'Scegliete un libro a vicenda';

  @override
  String get planning_dateIdea_library_afternoon_activity2 => 'Leggete fianco a fianco';

  @override
  String get planning_dateIdea_library_afternoon_activity3 => 'Trovate un argomento che nessuno dei due conosce';

  @override
  String get planning_dateIdea_library_afternoon_activity4 => 'Prendete in prestito qualcosa da leggere insieme';

  @override
  String get planning_dateIdea_attend_a_talk_title => 'Andare a una conferenza';

  @override
  String get planning_dateIdea_attend_a_talk_about => 'Andate a una conferenza, una lezione o un laboratorio gratuito su un tema che vi interessa. Imparare insieme vi dà cose nuove da condividere.';

  @override
  String get planning_dateIdea_attend_a_talk_activity1 => 'Cercate gli eventi locali';

  @override
  String get planning_dateIdea_attend_a_talk_activity2 => 'Scegliete un argomento che non conoscete';

  @override
  String get planning_dateIdea_attend_a_talk_activity3 => 'Fate una domanda';

  @override
  String get planning_dateIdea_attend_a_talk_activity4 => 'Parlatene davanti a una bevanda';

  @override
  String get planning_dateIdea_spa_day_title => 'Giornata alla spa';

  @override
  String get planning_dateIdea_spa_day_about => 'Passate una giornata a farvi coccolare in una spa o in un centro benessere. Riposo e cura reciproca vi ricaricano entrambi.';

  @override
  String get planning_dateIdea_spa_day_activity1 => 'Prenotate un massaggio o un trattamento al viso';

  @override
  String get planning_dateIdea_spa_day_activity2 => 'Rilassatevi in piscina o in sauna';

  @override
  String get planning_dateIdea_spa_day_activity3 => 'Mettete i vestiti più comodi';

  @override
  String get planning_dateIdea_spa_day_activity4 => 'Restate a pranzo dopo';

  @override
  String get planning_dateIdea_home_spa_night_title => 'Serata spa a casa';

  @override
  String get planning_dateIdea_home_spa_night_about => 'Trasformate il bagno in una spa per la sera. Costa poco, è facile e dà una sensazione di coccola.';

  @override
  String get planning_dateIdea_home_spa_night_activity1 => 'Preparate una maschera per il viso con ingredienti di cucina';

  @override
  String get planning_dateIdea_home_spa_night_activity2 => 'Accendete candele e mettete musica soft';

  @override
  String get planning_dateIdea_home_spa_night_activity3 => 'Mettete i piedi a bagno in acqua calda';

  @override
  String get planning_dateIdea_home_spa_night_activity4 => 'Bevete una tisana';

  @override
  String get planning_dateIdea_foot_massage_swap_title => 'Scambio di massaggi ai piedi';

  @override
  String get planning_dateIdea_foot_massage_swap_about => 'Fatevi a vicenda un dolce massaggio ai piedi o alle mani. Un tocco attento aiuta entrambi a rilassarsi.';

  @override
  String get planning_dateIdea_foot_massage_swap_activity1 => 'Scaldate un po\' di olio o di crema';

  @override
  String get planning_dateIdea_foot_massage_swap_activity2 => 'Massaggiatevi per dieci minuti ciascuno';

  @override
  String get planning_dateIdea_foot_massage_swap_activity3 => 'Chiedete che cosa fa stare bene';

  @override
  String get planning_dateIdea_foot_massage_swap_activity4 => 'Finite con una bevanda calda';

  @override
  String get planning_dateIdea_meditate_together_title => 'Meditare insieme';

  @override
  String get planning_dateIdea_meditate_together_about => 'Sedetevi in silenzio e respirate fianco a fianco per qualche minuto. Non fare niente insieme è meglio di quanto sembri.';

  @override
  String get planning_dateIdea_meditate_together_activity1 => 'Scegliete una breve sessione guidata';

  @override
  String get planning_dateIdea_meditate_together_activity2 => 'Sedetevi comodi uno di fronte all\'altro';

  @override
  String get planning_dateIdea_meditate_together_activity3 => 'Respirate lentamente insieme';

  @override
  String get planning_dateIdea_meditate_together_activity4 => 'Dite come vi sentite dopo';

  @override
  String get planning_dateIdea_nap_date_title => 'Pisolino insieme';

  @override
  String get planning_dateIdea_nap_date_about => 'Programmate un pisolino pomeridiano insieme. Un buon riposo è sottovalutato, ed è più bello se condiviso.';

  @override
  String get planning_dateIdea_nap_date_activity1 => 'Chiudete le tende';

  @override
  String get planning_dateIdea_nap_date_activity2 => 'Mettete il telefono in silenzioso';

  @override
  String get planning_dateIdea_nap_date_activity3 => 'Impostate una sveglia di trenta minuti';

  @override
  String get planning_dateIdea_nap_date_activity4 => 'Svegliatevi con una bevanda fresca';

  @override
  String get planning_dateIdea_lazy_sunday_title => 'Domenica pigra';

  @override
  String get planning_dateIdea_lazy_sunday_about => 'Non fate programmi e seguite il vostro ritmo per tutto il giorno. Vi permette di rallentare dopo una settimana piena.';

  @override
  String get planning_dateIdea_lazy_sunday_activity1 => 'Dormite fino a tardi';

  @override
  String get planning_dateIdea_lazy_sunday_activity2 => 'Preparate una colazione tardiva';

  @override
  String get planning_dateIdea_lazy_sunday_activity3 => 'Scegliete un film per il pomeriggio';

  @override
  String get planning_dateIdea_lazy_sunday_activity4 => 'Restate con i vestiti comodi';

  @override
  String get planning_dateIdea_hammock_afternoon_title => 'Pomeriggio in amaca';

  @override
  String get planning_dateIdea_hammock_afternoon_about => 'Appendete un\'amaca o stendete un telo all\'ombra e riposatevi. Una brezza leggera, buona compagnia, niente da fare.';

  @override
  String get planning_dateIdea_hammock_afternoon_activity1 => 'Trovate un posto all\'ombra';

  @override
  String get planning_dateIdea_hammock_afternoon_activity2 => 'Portate una bevanda fresca';

  @override
  String get planning_dateIdea_hammock_afternoon_activity3 => 'Ascoltate le foglie';

  @override
  String get planning_dateIdea_hammock_afternoon_activity4 => 'Parlate del più e del meno';

  @override
  String get planning_dateIdea_tea_and_talk_title => 'Tè e chiacchiere';

  @override
  String get planning_dateIdea_tea_and_talk_about => 'Preparate una teiera di tè e fate una lunga conversazione tranquilla. È un modo semplice per aggiornarvi davvero.';

  @override
  String get planning_dateIdea_tea_and_talk_activity1 => 'Preparate qualcosa che piace a entrambi';

  @override
  String get planning_dateIdea_tea_and_talk_activity2 => 'Chiedete qual è stata la parte migliore della settimana';

  @override
  String get planning_dateIdea_tea_and_talk_activity3 => 'Chiedete qual è stata la parte più difficile';

  @override
  String get planning_dateIdea_tea_and_talk_activity4 => 'Ascoltate senza cercare di risolvere';

  @override
  String get planning_dateIdea_gratitude_evening_title => 'Serata della gratitudine';

  @override
  String get planning_dateIdea_gratitude_evening_about => 'A turno, dite di che cosa siete grati l\'uno dell\'altro e della vostra vita. Vi ricorda perché vi siete scelti.';

  @override
  String get planning_dateIdea_gratitude_evening_activity1 => 'Scrivete tre cose ciascuno';

  @override
  String get planning_dateIdea_gratitude_evening_activity2 => 'Leggetele ad alta voce';

  @override
  String get planning_dateIdea_gratitude_evening_activity3 => 'Aggiungetene ancora qualcuna';

  @override
  String get planning_dateIdea_gratitude_evening_activity4 => 'Conservate i biglietti in un barattolo';

  @override
  String get planning_dateIdea_phone_free_evening_title => 'Serata senza telefono';

  @override
  String get planning_dateIdea_phone_free_evening_about => 'Spegnete il telefono per tutta la sera. La piena attenzione dell\'altro è rara, e fa stare bene.';

  @override
  String get planning_dateIdea_phone_free_evening_activity1 => 'Mettete i telefoni in un\'altra stanza';

  @override
  String get planning_dateIdea_phone_free_evening_activity2 => 'Cucinate o fate un gioco';

  @override
  String get planning_dateIdea_phone_free_evening_activity3 => 'Accendete una candela';

  @override
  String get planning_dateIdea_phone_free_evening_activity4 => 'Notate quanto è diverso';

  @override
  String get planning_dateIdea_pool_day_title => 'Giornata in piscina';

  @override
  String get planning_dateIdea_pool_day_about => 'Passate un pomeriggio a rilassarvi in piscina. L\'acqua fresca e nessun programma rendono la giornata facile.';

  @override
  String get planning_dateIdea_pool_day_activity1 => 'Portate un libro e la crema solare';

  @override
  String get planning_dateIdea_pool_day_activity2 => 'Galleggiate insieme per un po\'';

  @override
  String get planning_dateIdea_pool_day_activity3 => 'Dividetevi uno snack fresco';

  @override
  String get planning_dateIdea_pool_day_activity4 => 'Fate una vasca di gara per gioco';

  @override
  String get planning_dateIdea_stretch_and_breathe_title => 'Stretching e respiro';

  @override
  String get planning_dateIdea_stretch_and_breathe_about => 'Fate una routine di stretching dolce e rallentate il respiro. Il vostro corpo vi ringrazierà.';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity1 => 'Seguite un breve video';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity2 => 'Fate stretching fianco a fianco';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity3 => 'Contate i respiri insieme';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity4 => 'Finite con un bicchiere d\'acqua';

  @override
  String get planning_dateIdea_sit_by_the_water_title => 'Sedersi in riva all\'acqua';

  @override
  String get planning_dateIdea_sit_by_the_water_about => 'Trovate un posto tranquillo vicino a un lago, un fiume o al mare e restate semplicemente seduti. L\'acqua calma, e lì il silenzio viene facile.';

  @override
  String get planning_dateIdea_sit_by_the_water_activity1 => 'Portate una coperta e un po\' di frutta';

  @override
  String get planning_dateIdea_sit_by_the_water_activity2 => 'Guardate l\'acqua';

  @override
  String get planning_dateIdea_sit_by_the_water_activity3 => 'Parlate oppure restate in silenzio';

  @override
  String get planning_dateIdea_sit_by_the_water_activity4 => 'Restate finché cambia la luce';

  @override
  String get planning_dateIdea_night_drive_title => 'Giro in auto di notte';

  @override
  String get planning_dateIdea_night_drive_about => 'Guidate con i finestrini abbassati e la musica accesa, senza un piano. Le strade tranquille di notte sembrano un segreto.';

  @override
  String get planning_dateIdea_night_drive_activity1 => 'Scegliete una playlist che amate entrambi';

  @override
  String get planning_dateIdea_night_drive_activity2 => 'Scegliete un percorso sicuro e tranquillo';

  @override
  String get planning_dateIdea_night_drive_activity3 => 'Fermatevi per uno snack lungo la strada';

  @override
  String get planning_dateIdea_night_drive_activity4 => 'Parcheggiate in un posto con una bella vista';

  @override
  String get planning_dateIdea_explore_a_new_town_title => 'Esplorare una nuova città';

  @override
  String get planning_dateIdea_explore_a_new_town_about => 'Visitate una città o un quartiere dove non siete mai stati. Scoprirlo insieme lo rende vostro.';

  @override
  String get planning_dateIdea_explore_a_new_town_activity1 => 'Scegliete un posto a un\'ora o due da voi';

  @override
  String get planning_dateIdea_explore_a_new_town_activity2 => 'Girate senza mappa per un po\'';

  @override
  String get planning_dateIdea_explore_a_new_town_activity3 => 'Mangiate in un locale del posto';

  @override
  String get planning_dateIdea_explore_a_new_town_activity4 => 'Trovate una cosa da portare a casa';

  @override
  String get planning_dateIdea_weekend_getaway_title => 'Weekend fuori città';

  @override
  String get planning_dateIdea_weekend_getaway_about => 'Lasciate la città per una o due notti e vedete un posto nuovo. Cambiare scenario vi permette di staccare davvero.';

  @override
  String get planning_dateIdea_weekend_getaway_activity1 => 'Scegliete un posto adatto al vostro budget';

  @override
  String get planning_dateIdea_weekend_getaway_activity2 => 'Pianificate una cosa sola e lasciate libero il resto';

  @override
  String get planning_dateIdea_weekend_getaway_activity3 => 'Fate un pasto che ricorderete';

  @override
  String get planning_dateIdea_weekend_getaway_activity4 => 'Fate tante foto';

  @override
  String get planning_dateIdea_hot_air_balloon_title => 'Giro in mongolfiera';

  @override
  String get planning_dateIdea_hot_air_balloon_about => 'Fluttuate sopra la campagna all\'alba. È un momento da lista dei desideri che condividete.';

  @override
  String get planning_dateIdea_hot_air_balloon_activity1 => 'Prenotate un volo in una giornata limpida';

  @override
  String get planning_dateIdea_hot_air_balloon_activity2 => 'Vestitevi caldo';

  @override
  String get planning_dateIdea_hot_air_balloon_activity3 => 'Tenetevi per mano mentre salite';

  @override
  String get planning_dateIdea_hot_air_balloon_activity4 => 'Fate colazione dopo l\'atterraggio';

  @override
  String get planning_dateIdea_road_trip_title => 'Viaggio in auto';

  @override
  String get planning_dateIdea_road_trip_about => 'Scegliete una direzione, fate il pieno e partite. Il viaggio è il punto.';

  @override
  String get planning_dateIdea_road_trip_activity1 => 'Create insieme una playlist';

  @override
  String get planning_dateIdea_road_trip_activity2 => 'Portate snack e acqua';

  @override
  String get planning_dateIdea_road_trip_activity3 => 'Fermatevi a tutto ciò che è interessante';

  @override
  String get planning_dateIdea_road_trip_activity4 => 'A turno, guidate e fate da navigatori';

  @override
  String get planning_dateIdea_tourist_in_your_city_title => 'Turisti nella vostra città';

  @override
  String get planning_dateIdea_tourist_in_your_city_about => 'Passate una giornata a visitare i posti dove vanno i turisti, nella vostra stessa città. Troverete cose che non avevate mai notato.';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity1 => 'Cercate le attrazioni principali';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity2 => 'Fate una foto a ciascuna';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity3 => 'Mangiate come turisti';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity4 => 'Date un voto da uno a dieci alla vostra città';

  @override
  String get planning_dateIdea_amusement_park_title => 'Parco divertimenti';

  @override
  String get planning_dateIdea_amusement_park_about => 'Salite sulle giostre e mangiate gli snack come bambini. Urlare insieme vi avvicina più di quanto pensiate.';

  @override
  String get planning_dateIdea_amusement_park_activity1 => 'Scegliete le giostre che non potete perdere';

  @override
  String get planning_dateIdea_amusement_park_activity2 => 'Tenetevi per mano su quella che fa paura';

  @override
  String get planning_dateIdea_amusement_park_activity3 => 'Dividetevi qualcosa di dolce';

  @override
  String get planning_dateIdea_amusement_park_activity4 => 'Vincete un premio a una bancarella';

  @override
  String get planning_dateIdea_boat_ride_title => 'Giro in barca';

  @override
  String get planning_dateIdea_boat_ride_about => 'Prendete una barca su un lago, un fiume o il mare. Stare sull\'acqua cambia l\'aspetto di tutto.';

  @override
  String get planning_dateIdea_boat_ride_activity1 => 'Scegliete un breve tragitto';

  @override
  String get planning_dateIdea_boat_ride_activity2 => 'Portate una giacca leggera';

  @override
  String get planning_dateIdea_boat_ride_activity3 => 'Guardate la riva che scorre';

  @override
  String get planning_dateIdea_boat_ride_activity4 => 'Dividetevi uno snack sul ponte';

  @override
  String get planning_dateIdea_camping_title => 'Campeggio';

  @override
  String get planning_dateIdea_camping_about => 'Passate una notte in tenda o sotto le stelle. Cucinerete, chiacchiererete e dormirete lontano dal rumore.';

  @override
  String get planning_dateIdea_camping_activity1 => 'Scegliete un posto sicuro e tranquillo';

  @override
  String get planning_dateIdea_camping_activity2 => 'Portate cibo facile da cucinare';

  @override
  String get planning_dateIdea_camping_activity3 => 'Accendete un fuoco se è permesso';

  @override
  String get planning_dateIdea_camping_activity4 => 'Svegliatevi presto per vedere l\'alba';

  @override
  String get planning_dateIdea_volunteer_together_title => 'Fare volontariato insieme';

  @override
  String get planning_dateIdea_volunteer_together_about => 'Dedicate un pomeriggio a una causa che vi sta a cuore. Aiutare gli altri in due fa stare bene e mostra ciò che conta per voi.';

  @override
  String get planning_dateIdea_volunteer_together_activity1 => 'Scegliete una causa che condividete';

  @override
  String get planning_dateIdea_volunteer_together_activity2 => 'Iscrivetevi a un turno breve';

  @override
  String get planning_dateIdea_volunteer_together_activity3 => 'Parlate di come vi siete sentiti';

  @override
  String get planning_dateIdea_volunteer_together_activity4 => 'Programmate di rifarlo';

  @override
  String get planning_dateIdea_market_wander_title => 'Giro al mercato';

  @override
  String get planning_dateIdea_market_wander_about => 'Passeggiate in un mercato affollato senza una lista. Colori, rumori e piccoli tesori ovunque.';

  @override
  String get planning_dateIdea_market_wander_activity1 => 'Fissate un piccolo budget ciascuno';

  @override
  String get planning_dateIdea_market_wander_activity2 => 'Trovate qualcosa a vicenda';

  @override
  String get planning_dateIdea_market_wander_activity3 => 'Provate uno snack da una bancarella';

  @override
  String get planning_dateIdea_market_wander_activity4 => 'Contrattate insieme';

  @override
  String get planning_dateIdea_random_bus_ride_title => 'Giro in autobus a caso';

  @override
  String get planning_dateIdea_random_bus_ride_about => 'Salite su un autobus, andate fino al capolinea e vedete che cosa c\'è. Non costa quasi niente.';

  @override
  String get planning_dateIdea_random_bus_ride_activity1 => 'Scegliete una linea che non avete mai preso';

  @override
  String get planning_dateIdea_random_bus_ride_activity2 => 'Scendete a una fermata che sembra interessante';

  @override
  String get planning_dateIdea_random_bus_ride_activity3 => 'Trovate un posto dove mangiare';

  @override
  String get planning_dateIdea_random_bus_ride_activity4 => 'Ritrovate insieme la strada di casa';

  @override
  String get planning_dateIdea_mystery_date_title => 'Uscita a sorpresa';

  @override
  String get planning_dateIdea_mystery_date_about => 'Uno di voi pianifica tutta la giornata e la tiene segreta. Fidarvi l\'uno dell\'altro per la sorpresa è metà del divertimento.';

  @override
  String get planning_dateIdea_mystery_date_activity1 => 'Scegliete chi pianifica';

  @override
  String get planning_dateIdea_mystery_date_activity2 => 'Date solo l\'orario dell\'incontro';

  @override
  String get planning_dateIdea_mystery_date_activity3 => 'Vestitevi per qualsiasi cosa';

  @override
  String get planning_dateIdea_mystery_date_activity4 => 'Scambiatevi i ruoli la prossima volta';

  @override
  String get planning_dateIdea_waterfall_trip_title => 'Gita a una cascata';

  @override
  String get planning_dateIdea_waterfall_trip_about => 'Camminate fino a una cascata e rinfrescatevi nella nebbiolina. Il suono e il verde intorno vi rigenerano.';

  @override
  String get planning_dateIdea_waterfall_trip_activity1 => 'Scegliete un sentiero sicuro e conosciuto';

  @override
  String get planning_dateIdea_waterfall_trip_activity2 => 'Portate acqua e uno snack';

  @override
  String get planning_dateIdea_waterfall_trip_activity3 => 'Fate foto tra gli spruzzi';

  @override
  String get planning_dateIdea_waterfall_trip_activity4 => 'Riposatevi e godetevi il suono';

  @override
  String get planning_catScrResetTitle => 'Ripristinare il modello?';

  @override
  String get planning_catScrResetBody => 'I nuovi piani partiranno dalla versione di Attune. I piani che hai già creato non cambiano.';

  @override
  String get planning_catScrResetConfirm => 'Ripristina';

  @override
  String planning_catScrDeleteTitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminare $name e i suoi $count piani?',
      one: 'Eliminare $name e il suo piano?',
    );
    return '$_temp0';
  }

  @override
  String get planning_catScrDeleteBody => 'Puoi chiedere all\'assistenza di ripristinarla entro 30 giorni.';

  @override
  String get planning_catScrDeleteConfirm => 'Elimina';

  @override
  String get planning_catScrOptionsTooltip => 'Opzioni della categoria';

  @override
  String get planning_catScrMenuClosed => 'Fatti e archiviati';

  @override
  String get planning_catScrMenuEditTemplate => 'Modifica il modello';

  @override
  String get planning_catScrMenuEdit => 'Rinomina o cambia stile';

  @override
  String get planning_catScrMenuShow => 'Mostra in Pianificazione';

  @override
  String get planning_catScrMenuHide => 'Nascondi';

  @override
  String get planning_catScrMenuReset => 'Ripristina il modello';

  @override
  String get planning_catScrMenuDelete => 'Elimina la categoria';

  @override
  String get planning_catScrNewNote => 'Nuova nota';

  @override
  String get planning_catScrNewPlan => 'Nuovo piano';

  @override
  String get planning_catScrLoadingNotes => 'Caricamento delle note';

  @override
  String get planning_catScrLoadingPlans => 'Caricamento dei piani';

  @override
  String get planning_catScrNoNotes => 'Ancora nessuna nota';

  @override
  String get planning_catScrNoPlans => 'Ancora nessun piano qui';

  @override
  String get planning_catScrNoNotesDetail => 'Scrivi qualcosa: lo vedrete entrambi.';

  @override
  String get planning_catScrNoPlansDetail => 'Inizia un piano e lo vedrete entrambi qui.';

  @override
  String get planning_catScrWriteOne => 'Scrivine una';

  @override
  String get planning_catScrStartOne => 'Iniziane uno';

  @override
  String get planning_catScrLoadingMore => 'Caricamento di altri';

  @override
  String get planning_catScrLoadMoreFailed => 'Impossibile caricare altro. Riprova';

  @override
  String get planning_catScrNothingFinished => 'Ancora niente di concluso';

  @override
  String get planning_catScrPinned => 'Fissati';

  @override
  String planning_catScrChecklistDone(int done, int total) {
    return '$done di $total fatti';
  }

  @override
  String get planning_catScrPreviousDates => 'Appuntamenti passati';

  @override
  String planning_catScrLovedNudge(String title) {
    return 'Com\'è andata con $title? Aggiungi che cosa ti è piaciuto.';
  }

  @override
  String get planning_catScrLoadingDateIdeas => 'Caricamento delle idee per gli appuntamenti';

  @override
  String get planning_catScrSurpriseUs => 'Sorprendici';

  @override
  String get planning_catScrBrowseIdeas => 'Sfoglia le idee';

  @override
  String get planning_catScrReadyTitle => 'Pronti per una serata di coppia?';

  @override
  String get planning_catScrReadyBody => 'Sfoglia le idee e pianificane una che amerete entrambi, oppure tocca Sorprendici e ne sceglieremo una per voi.';

  @override
  String get planning_catScrIdeasRetry => 'Impossibile caricare le idee. Riprova';

  @override
  String get planning_catScrLikesPrivate => 'Metti \"Mi piace\" alle idee mentre le sfogli. I tuoi \"Mi piace\" restano privati finché non piace a entrambi la stessa idea.';

  @override
  String get planning_catScrLoading => 'Caricamento';

  @override
  String get planning_catScrNoDatesYet => 'Le serate di coppia che avete fatto compariranno qui.';

  @override
  String get planning_guidePlusFaqQ => 'Perché il mio nuovo piano è partito vuoto?';

  @override
  String get planning_guidePlusFaqA => 'Iniziare un piano da questo modello fa parte di Plus, quindi senza Plus un nuovo piano parte vuoto, e puoi toccare Usa il modello per vedere Plus.';

  @override
  String get planning_guideOwnPlans_title => 'I tuoi piani';

  @override
  String get planning_guideOwnPlans_heading => 'Come funzionano i tuoi piani';

  @override
  String get planning_guideOwnPlans_blocksTitle => 'I blocchi del tuo piano';

  @override
  String get planning_guideOwnPlans_note => 'Aggiungi i blocchi che ti servono con Inserisci, nella barra in fondo al tuo piano.';

  @override
  String get planning_guideOwnPlans_about => 'Un piano in una categoria che hai creato parte vuoto, e scegli tu i blocchi che gli servono.';

  @override
  String get planning_guideOwnPlans_step1 => 'Tocca + nella pagina della categoria e dai un titolo al tuo piano.';

  @override
  String get planning_guideOwnPlans_step2 => 'Una volta dentro il tuo piano, tocca Inserisci nella barra in fondo.';

  @override
  String get planning_guideOwnPlans_step3 => 'Tocca un blocco, come Checklist, Data, Luogo o Budget, e si inserisce dove si trova il cursore.';

  @override
  String get planning_guideOwnPlans_step4 => 'Puoi aggiungere altri blocchi man mano che il piano cresce.';

  @override
  String get planning_guideOwnPlans_step5 => 'Torna quando vuoi, e anche il tuo partner può aggiungere e cambiare cose.';

  @override
  String get planning_guideOwnPlans_tip1 => 'Inizia con uno o due blocchi che ti servono, e aggiungine altri più tardi.';

  @override
  String get planning_guideOwnPlans_tip2 => 'Un conto alla rovescia conta fino a una data, quindi se il tuo piano ha più di una data, tocca il conto alla rovescia per scegliere quale usare.';

  @override
  String get planning_guideOwnPlans_faq1Q => 'Posso far partire ogni nuovo piano con gli stessi blocchi?';

  @override
  String get planning_guideOwnPlans_faq1A => 'Sì, tocca Modifica il modello nel menu della categoria, e i nuovi piani potranno partire da lì.';

  @override
  String get planning_guideOwnPlans_faq2Q => 'Dove va un nuovo blocco?';

  @override
  String get planning_guideOwnPlans_faq2A => 'Va dove si trova il cursore, e se non c\'è un cursore, va dopo l\'ultimo blocco che hai toccato, oppure in fondo.';

  @override
  String get planning_guideOwnPlans_faq3Q => 'Una data comparirà sul mio calendario?';

  @override
  String get planning_guideOwnPlans_faq3A => 'Sì, una data che imposti in un blocco Data compare nella scheda Calendario.';

  @override
  String get planning_guideOwnPlans_faq4Q => 'Posso spostare o eliminare un blocco?';

  @override
  String get planning_guideOwnPlans_faq4A => 'Sì, apri il menu del blocco e tocca Sposta su, Sposta giù o Elimina.';

  @override
  String get planning_guideDateNights_title => 'Serate di coppia';

  @override
  String get planning_guideDateNights_heading => 'Come funziona pianificare una serata di coppia';

  @override
  String get planning_guideDateNights_blocksTitle => 'I blocchi del tuo piano per la serata di coppia';

  @override
  String get planning_guideDateNights_note => 'Pianificate una serata fuori, fate il conto alla rovescia e tenete i ricordi.';

  @override
  String get planning_guideDateNights_about => 'Serate di coppia ti aiuta a pianificare una serata fuori, e poi conserva ciò che vi è piaciuto e le vostre foto.';

  @override
  String get planning_guideDateNights_step1 => 'Quando crei il piano di una serata di coppia, ti viene chiesto \"Quando è l\'appuntamento?\", e se non sei ancora sicuro, puoi toccare Salta.';

  @override
  String get planning_guideDateNights_step2 => 'Compila Dove, e poi scrivi il tuo piano in Il piano.';

  @override
  String get planning_guideDateNights_step3 => 'Se hai un link per l\'idea, aggiungilo in Link dell\'idea.';

  @override
  String get planning_guideDateNights_step4 => 'Aggiungi quello che pensi di spendere in Spese, che parte con Cibo, Bevande e Trasporti.';

  @override
  String get planning_guideDateNights_step5 => 'Dopo la serata, scrivi che cosa vi è piaciuto e aggiungi le vostre foto o i vostri video a Ricordi.';

  @override
  String get planning_guideDateNights_tip1 => 'Se non sai cosa fare, tocca Sfoglia le idee o Sorprendici nella pagina Serate di coppia.';

  @override
  String get planning_guideDateNights_tip2 => 'Aggiungi la data appena la sai, perché da lì parte il conto alla rovescia.';

  @override
  String get planning_guideDateNights_tip3 => 'Scrivi che cosa vi è piaciuto poco dopo la serata, perché le piccole cose si dimenticano facilmente.';

  @override
  String get planning_guideDateNights_faq1Q => 'Posso pianificare una serata di coppia prima di sapere la data?';

  @override
  String get planning_guideDateNights_faq1A => 'Sì, tocca Salta quando il piano della serata di coppia chiede la data, e potrai aggiungerla più tardi.';

  @override
  String get planning_guideDateNights_faq2Q => 'La data comparirà sul mio calendario?';

  @override
  String get planning_guideDateNights_faq2A => 'Sì, la data in Quando compare nella scheda Calendario.';

  @override
  String get planning_guideDateNights_faq3Q => 'La mia serata di coppia compare sulla mappa?';

  @override
  String get planning_guideDateNights_faq3A => 'Sì, quando Dove ha un luogo, compare come segnaposto nella scheda Mappa, e quando tocchi il segnaposto si apre il piano della serata di coppia.';

  @override
  String get planning_guideDateNights_faq4Q => 'Il mio partner può vedere le idee che mi piacciono?';

  @override
  String get planning_guideDateNights_faq4A => 'No, i tuoi \"Mi piace\" sono privati, e un\'idea compare come gradita solo quando piace anche al tuo partner.';

  @override
  String get planning_guideDateNights_faq5Q => 'Che cosa fa Sorprendici?';

  @override
  String get planning_guideDateNights_faq5A => 'Sceglie un\'idea per l\'appuntamento a caso e salta le idee che hai pianificato negli ultimi 30 giorni, e puoi toccare Un\'altra per sceglierne un\'altra.';

  @override
  String get planning_guideDateNights_faq6Q => 'Posso aggiungere un video a Ricordi?';

  @override
  String get planning_guideDateNights_faq6A => 'Sì, tocca Aggiungi un video, e un video può durare fino a 3 minuti.';

  @override
  String get planning_guideDiet_title => 'Alimentazione';

  @override
  String get planning_guideDiet_heading => 'Come funziona pianificare i tuoi pasti';

  @override
  String get planning_guideDiet_blocksTitle => 'I blocchi del tuo piano dei pasti';

  @override
  String get planning_guideDiet_note => 'Pianifica i pasti della settimana e cucina più spesso a casa.';

  @override
  String get planning_guideDiet_about => 'Alimentazione ti aiuta a pianificare i pasti della settimana, e conta anche quante volte cucini a casa.';

  @override
  String get planning_guideDiet_step1 => 'Quando crei un piano dei pasti, ti viene chiesto quante volte a settimana vuoi cucinare a casa, e puoi sceglierne da 1 a 7.';

  @override
  String get planning_guideDiet_step2 => 'Compila la tabella Piano dei pasti per ogni giorno.';

  @override
  String get planning_guideDiet_step3 => 'Aggiungi quello che devi comprare a Spesa.';

  @override
  String get planning_guideDiet_step4 => 'Ogni volta che cucini a casa, tocca Fatto oggi in Cucina a casa.';

  @override
  String get planning_guideDiet_step5 => 'Se hai dimenticato un giorno, tocca Un altro giorno e scegli quello.';

  @override
  String get planning_guideDiet_tip1 => 'Scegli un numero che riesci a mantenere, e tocca Volte a settimana quando vuoi cambiarlo.';

  @override
  String get planning_guideDiet_tip2 => 'Una nuova settimana inizia ogni lunedì, e la settimana scorsa non si somma.';

  @override
  String get planning_guideDiet_faq1Q => 'Quante volte a settimana posso scegliere?';

  @override
  String get planning_guideDiet_faq1A => 'Puoi scegliere da una volta a settimana fino a 7 volte a settimana.';

  @override
  String get planning_guideDiet_faq2Q => 'Anche il mio partner può segnare un giorno?';

  @override
  String get planning_guideDiet_faq2A => 'Sì, puoi toccare Fatto oggi tu o il tuo partner, e ogni giorno conta una volta sola.';

  @override
  String get planning_guideDiet_faq3Q => 'Ieri ho dimenticato di toccare, posso rimediare?';

  @override
  String get planning_guideDiet_faq3A => 'Sì, tocca Un altro giorno, e puoi scegliere uno qualsiasi degli ultimi 7 giorni.';

  @override
  String get planning_guideDiet_faq4Q => 'Quando ricomincia la settimana?';

  @override
  String get planning_guideDiet_faq4A => 'Ricomincia ogni lunedì.';

  @override
  String get planning_guideDiet_faq5Q => 'Posso vedere come è andata?';

  @override
  String get planning_guideDiet_faq5A => 'Sì, Progresso nel tempo mostra ogni settimana passata come una barra.';

  @override
  String get planning_guideEvents_title => 'Eventi';

  @override
  String get planning_guideEvents_heading => 'Come funziona pianificare un evento';

  @override
  String get planning_guideEvents_blocksTitle => 'I blocchi del tuo piano per l\'evento';

  @override
  String get planning_guideEvents_note => 'Pianifica un grande giorno, come un matrimonio o un compleanno, con tutto in un posto solo.';

  @override
  String get planning_guideEvents_about => 'Eventi serve per i grandi giorni che pianificate insieme al tuo partner, e tiene la data, i costi, le prenotazioni e gli ospiti in un unico piano.';

  @override
  String get planning_guideEvents_step1 => 'Quando crei il piano di un evento, scegli che cosa state festeggiando, e poi aggiungi il giorno se lo sai.';

  @override
  String get planning_guideEvents_step2 => 'Sulla copertina, tocca il nome per rinominare il tuo evento.';

  @override
  String get planning_guideEvents_step3 => 'Aggiungi i tuoi importi in Spese, le cui righe partono senza importi.';

  @override
  String get planning_guideEvents_step4 => 'Passa in rassegna Da prenotare, e spunta ogni cosa una volta prenotata.';

  @override
  String get planning_guideEvents_step5 => 'Aggiungi i tuoi ospiti alla tabella Ospiti.';

  @override
  String get planning_guideEvents_tip1 => 'Scegli il tipo all\'inizio, perché l\'elenco Da prenotare e i costi sono pensati per quel tipo.';

  @override
  String get planning_guideEvents_tip2 => 'Tocca un conteggio sopra l\'elenco degli ospiti, come Presenti, per vedere solo quegli ospiti.';

  @override
  String get planning_guideEvents_tip3 => 'Aggiungi il catering, il locale e gli altri fornitori a Fornitori, così tu o il tuo partner potete chiamarli o scrivere loro dal piano dell\'evento con un tocco.';

  @override
  String get planning_guideEvents_faq1Q => 'Che tipi di evento posso scegliere?';

  @override
  String get planning_guideEvents_faq1A => 'Puoi scegliere Matrimonio, Compleanno, Anniversario, Fidanzamento, Baby shower, Laurea, Festa o Qualcos\'altro.';

  @override
  String get planning_guideEvents_faq2Q => 'Posso cambiare il tipo più tardi?';

  @override
  String get planning_guideEvents_faq2A => 'Sì, tocca il tipo sotto il nome sulla copertina, e i tuoi elenchi restano come sono.';

  @override
  String get planning_guideEvents_faq3Q => 'Un anniversario ha un elenco di ospiti?';

  @override
  String get planning_guideEvents_faq3A => 'No, se all\'inizio scegli Anniversario, il piano del tuo evento non ha la tabella Ospiti.';

  @override
  String get planning_guideEvents_faq4Q => 'Quanti ospiti posso aggiungere?';

  @override
  String get planning_guideEvents_faq4A => 'Puoi aggiungerne fino a 500.';

  @override
  String get planning_guideEvents_faq5Q => 'Come vedo solo gli ospiti che vengono?';

  @override
  String get planning_guideEvents_faq5A => 'Tocca Presenti sopra l\'elenco, e toccalo di nuovo per vedere tutti.';

  @override
  String get planning_guideEvents_faq6Q => 'Posso saltare le domande?';

  @override
  String get planning_guideEvents_faq6A => 'Sì, tocca Salta, e il piano del tuo evento parte dal modello così com\'è.';

  @override
  String get planning_guideBaby_title => 'Bebè';

  @override
  String get planning_guideBaby_heading => 'Come funziona pianificare l\'arrivo del bebè';

  @override
  String get planning_guideBaby_blocksTitle => 'I blocchi del tuo piano per il bebè';

  @override
  String get planning_guideBaby_note => 'Preparatevi insieme all\'arrivo del bebè, con la data presunta, la borsa per l\'ospedale e la cameretta in un posto solo.';

  @override
  String get planning_guideBaby_about => 'Bebè serve per i mesi prima dell\'arrivo del vostro bebè, e tiene in un unico piano la data presunta, che cosa mettere in valigia, chi chiamare e i nomi che vi piacciono.';

  @override
  String get planning_guideBaby_step1 => 'Quando crei un piano per il bebè, aggiungi la data presunta del parto se la sai, e il conto alla rovescia conta fino a quel giorno.';

  @override
  String get planning_guideBaby_step2 => 'Spunta la borsa per l\'ospedale mentre la prepari, iniziando da ciò che serve alla mamma.';

  @override
  String get planning_guideBaby_step3 => 'Aggiungi la tua ostetrica, il tuo ospedale e chiunque altro potresti dover chiamare a Ostetrica e ospedale.';

  @override
  String get planning_guideBaby_step4 => 'Passa in rassegna l\'elenco Cameretta man mano che prepari ogni cosa.';

  @override
  String get planning_guideBaby_step5 => 'Aggiungi nomi a Nomi che ci piacciono, e metti un cuore a quelli che ami.';

  @override
  String get planning_guideBaby_tip1 => 'Prepara la borsa per l\'ospedale qualche settimana prima della data presunta, così è pronta se il bebè arriva in anticipo.';

  @override
  String get planning_guideBaby_tip2 => 'Inserisci per primi l\'ospedale e l\'ostetrica, così tu o il tuo partner potete chiamarli con un tocco quando arriva il giorno.';

  @override
  String get planning_guideBaby_faq1Q => 'Il mio partner può vedere i nomi a cui metto un cuore?';

  @override
  String get planning_guideBaby_faq1A => 'No, i tuoi cuori sono privati, e un nome compare come amato solo quando gli date un cuore entrambi.';

  @override
  String get planning_guideBaby_faq2Q => 'E se la data presunta cambia?';

  @override
  String get planning_guideBaby_faq2A => 'Tocca la data presunta e cambiala, e il conto alla rovescia cambia con lei.';

  @override
  String get planning_guideBaby_faq3Q => 'Posso aggiungere cose alla borsa per l\'ospedale?';

  @override
  String get planning_guideBaby_faq3A => 'Sì, tocca Aggiungi un elemento in fondo all\'elenco, e puoi eliminare le cose che non ti servono.';

  @override
  String get planning_guideBaby_faq4Q => 'La data presunta comparirà sul mio calendario?';

  @override
  String get planning_guideBaby_faq4A => 'Sì, la data presunta compare nella scheda Calendario.';

  @override
  String get planning_guideFamily_title => 'Famiglia';

  @override
  String get planning_guideFamily_heading => 'Come funziona pianificare per la tua famiglia';

  @override
  String get planning_guideFamily_blocksTitle => 'I blocchi del tuo piano per la famiglia';

  @override
  String get planning_guideFamily_note => 'Tieni traccia delle visite, delle rette e delle attività dei bambini, e di chi chiamare, in un posto solo.';

  @override
  String get planning_guideFamily_about => 'Famiglia serve per gestire insieme la vita familiare, come gli appuntamenti dei bambini, le rette scolastiche e le attività, e le persone che chiamate per queste cose.';

  @override
  String get planning_guideFamily_step1 => 'Tocca + e dai un titolo al tuo piano per la famiglia, come Questo trimestre.';

  @override
  String get planning_guideFamily_step2 => 'Spunta l\'elenco Bambini man mano, e aggiungi le cose di ciascun bambino.';

  @override
  String get planning_guideFamily_step3 => 'Imposta il prossimo appuntamento, come il medico o il dentista, e compare nella scheda Calendario.';

  @override
  String get planning_guideFamily_step4 => 'Aggiungi la scuola, il medico, la babysitter e chiunque altro chiami a Chi chiamare.';

  @override
  String get planning_guideFamily_tip1 => 'Inizia un nuovo piano per la famiglia a ogni trimestre, così ognuno tiene solo ciò che succede adesso.';

  @override
  String get planning_guideFamily_tip2 => 'Aggiungi un contatto a una cosa da fare, come Pagare la retta scolastica, così la scuola è a un tocco quando ti serve.';

  @override
  String get planning_guideFamily_faq1Q => 'Anche il mio partner può aggiungere cose?';

  @override
  String get planning_guideFamily_faq1A => 'Sì, i piani sono condivisi, quindi il tuo partner può aggiungere, cambiare o spuntare le cose.';

  @override
  String get planning_guideFamily_faq2Q => 'Come chiamo qualcuno in Chi chiamare?';

  @override
  String get planning_guideFamily_faq2A => 'Tocca il pulsante di chiamata accanto al suo nome, oppure tocca il suo nome per scrivergli, mandargli un\'email o salvarlo sul telefono.';

  @override
  String get planning_guideFamily_faq3Q => 'Posso avere più di un appuntamento?';

  @override
  String get planning_guideFamily_faq3A => 'Sì, tocca Inserisci e poi Data per aggiungere un\'altra data, e ognuna compare nella scheda Calendario.';

  @override
  String get planning_guideEveryday_title => 'Quotidiano';

  @override
  String get planning_guideEveryday_heading => 'Come funzionano i tuoi piani quotidiani';

  @override
  String get planning_guideEveryday_blocksTitle => 'I blocchi del tuo piano quotidiano';

  @override
  String get planning_guideEveryday_note => 'Una pagina bianca per piccole note e cose che vuoi ricordare.';

  @override
  String get planning_guideEveryday_about => 'Quotidiano parte come una pagina bianca, e puoi usarla per qualsiasi cosa che non rientra in un\'altra categoria.';

  @override
  String get planning_guideEveryday_step1 => 'Tocca + e dai un titolo al tuo piano quotidiano.';

  @override
  String get planning_guideEveryday_step2 => 'Scrivi direttamente nella pagina.';

  @override
  String get planning_guideEveryday_step3 => 'Tocca Home per aggiungere titoli, colori ed elenchi.';

  @override
  String get planning_guideEveryday_step4 => 'Tocca Inserisci per aggiungere un blocco, come una checklist o una data, e si inserisce dove si trova il cursore.';

  @override
  String get planning_guideEveryday_tip1 => 'Inizia solo con le parole, e aggiungi blocchi quando ti servono.';

  @override
  String get planning_guideEveryday_faq1Q => 'Posso aggiungere una checklist più tardi?';

  @override
  String get planning_guideEveryday_faq1A => 'Sì, tocca Inserisci e poi Checklist, e si inserisce dove si trova il cursore.';

  @override
  String get planning_guideEveryday_faq2Q => 'Anche il mio partner può scrivere qui?';

  @override
  String get planning_guideEveryday_faq2A => 'Sì, i piani sono condivisi, quindi il tuo partner può aggiungere, cambiare o eliminare cose.';

  @override
  String get planning_guideEveryday_faq3Q => 'Posso mettere da parte un piano senza eliminarlo?';

  @override
  String get planning_guideEveryday_faq3A => 'Sì, tocca Metti da parte con calma nel menu del piano, e va in Fatti e archiviati, dove puoi aprirlo e toccare Riapri per riportarlo indietro.';

  @override
  String get planning_guideGoals_title => 'Obiettivi';

  @override
  String get planning_guideGoals_heading => 'Come funzionano i tuoi obiettivi';

  @override
  String get planning_guideGoals_blocksTitle => 'I blocchi del tuo piano per l\'obiettivo';

  @override
  String get planning_guideGoals_note => 'Scegli qualcosa verso cui lavorare e seguilo insieme al tuo partner.';

  @override
  String get planning_guideGoals_about => 'Obiettivi ti aiuta a lavorare verso qualcosa insieme al tuo partner, che sia denaro, un numero, un elenco di passaggi o un\'abitudine.';

  @override
  String get planning_guideGoals_step1 => 'Quando crei il piano di un obiettivo, ti viene chiesto di scegliere un tipo, che può essere Raggiungi un importo, Raggiungi un numero, Completa i passaggi o Crea un\'abitudine.';

  @override
  String get planning_guideGoals_step2 => 'Poi scegli una data obiettivo, e gli obiettivi di denaro e di numero chiedono anche un traguardo, mentre un\'abitudine chiede quante volte a settimana.';

  @override
  String get planning_guideGoals_step3 => 'Ogni volta che metti denaro o un numero verso il tuo obiettivo, tocca Aggiungi.';

  @override
  String get planning_guideGoals_step4 => 'Spunta gli elementi in Passaggi, e un obiettivo Completa i passaggi avanza a ogni spunta.';

  @override
  String get planning_guideGoals_step5 => 'Scrivi perché è importante per te sotto Perché per noi è importante.';

  @override
  String get planning_guideGoals_tip1 => 'Se stai creando un\'abitudine, tocca Fatto oggi ogni volta che la fai.';

  @override
  String get planning_guideGoals_tip2 => 'Guarda Progresso nel tempo per vedere come si è mosso il tuo obiettivo.';

  @override
  String get planning_guideGoals_tip3 => 'Inizia in piccolo, perché anche un piccolo passo a settimana conta.';

  @override
  String get planning_guideGoals_faq1Q => 'Che tipi di obiettivo ci sono?';

  @override
  String get planning_guideGoals_faq1A => 'Ce ne sono quattro: Raggiungi un importo, Raggiungi un numero, Completa i passaggi e Crea un\'abitudine.';

  @override
  String get planning_guideGoals_faq2Q => 'Posso cambiare il tipo più tardi?';

  @override
  String get planning_guideGoals_faq2A => 'Sì, tocca Cambia tipo nel menu dell\'obiettivo, ma una volta aggiunto qualcosa, un obiettivo di denaro non può diventare un obiettivo di numero o di abitudine.';

  @override
  String get planning_guideGoals_faq3Q => 'Mostra chi ha aggiunto che cosa?';

  @override
  String get planning_guideGoals_faq3A => 'Sì, ogni voce mostra chi l\'ha aggiunta e quando, e non viene fatta nessuna somma per persona.';

  @override
  String get planning_guideGoals_faq4Q => 'Che cosa succede quando l\'obiettivo è raggiunto?';

  @override
  String get planning_guideGoals_faq4A => 'Tu e il tuo partner vedete una piccola festa una volta, e poi una scheda Obiettivo raggiunto compare in cima al piano del vostro obiettivo.';

  @override
  String get planning_guideGoals_faq5Q => 'Posso aggiungere un check-in settimanale?';

  @override
  String get planning_guideGoals_faq5A => 'Sì, attiva Check-in settimanale nel menu dell\'obiettivo, e allora tu e il tuo partner potete aggiungere ciascuno una riga e uno stato d\'animo, ma resta disattivato finché non lo attivi.';

  @override
  String get planning_guideGoals_faq6Q => 'Posso annullare un importo che ho aggiunto?';

  @override
  String get planning_guideGoals_faq6A => 'Sì, scorrilo verso destra, e tocca Annulla se cambi idea.';

  @override
  String get planning_guideGroceries_title => 'Spesa';

  @override
  String get planning_guideGroceries_heading => 'Come funziona la tua lista della spesa';

  @override
  String get planning_guideGroceries_blocksTitle => 'I blocchi della tua lista della spesa';

  @override
  String get planning_guideGroceries_note => 'Una lista della spesa che condividi con il tuo partner.';

  @override
  String get planning_guideGroceries_about => 'Spesa è una lista della spesa che condividi con il tuo partner.';

  @override
  String get planning_guideGroceries_step1 => 'Quando crei una lista della spesa, ti viene chiesto il tuo budget per la spesa.';

  @override
  String get planning_guideGroceries_step2 => 'Aggiungi ciò che ti serve, e ogni elemento va sotto la sua corsia, come Frutta e verdura o Latticini.';

  @override
  String get planning_guideGroceries_step3 => 'Tocca un elemento per aggiungere quanti ne servono e un prezzo, e la lista mostra un Totale stimato.';

  @override
  String get planning_guideGroceries_step4 => 'Quando sei al negozio, tocca Sono al negozio, e il tuo partner riceve un messaggio che chiede che cosa aggiungere.';

  @override
  String get planning_guideGroceries_step5 => 'Quando hai finito, tocca Spesa finita e scrivi quanto è costata.';

  @override
  String get planning_guideGroceries_tip1 => 'Se un elemento è nella corsia sbagliata, toccalo e scegli la sua corsia, e la lista se lo ricorda la volta dopo.';

  @override
  String get planning_guideGroceries_tip2 => 'Se compri spesso le stesse cose, apri Comprato prima e tocca Aggiungi di nuovo.';

  @override
  String get planning_guideGroceries_faq1Q => 'Che cosa riceve il mio partner quando sono al negozio?';

  @override
  String get planning_guideGroceries_faq1A => 'Riceve un messaggio che chiede se c\'è qualcosa da aggiungere, e quello che aggiunge compare nella tua vista negozio, segnato come Nuovo.';

  @override
  String get planning_guideGroceries_faq2Q => 'Posso togliere la spunta a qualcosa che ho spuntato per errore?';

  @override
  String get planning_guideGroceries_faq2A => 'Sì, nella vista negozio, tocca di nuovo l\'elemento.';

  @override
  String get planning_guideGroceries_faq3Q => 'Da dove vengono le corsie?';

  @override
  String get planning_guideGroceries_faq3A => 'L\'app ne sceglie una dal nome dell\'elemento, come Frutta e verdura o Latticini, e tutto quello che non conosce va sotto Altro.';

  @override
  String get planning_guideGroceries_faq4Q => 'Posso registrare quanto ho speso?';

  @override
  String get planning_guideGroceries_faq4A => 'Sì, attiva Registrala come spesa condivisa in Spesa finita, e va in Casa e bollette se hai quel piano, e se no, va nelle spese della tua lista della spesa.';

  @override
  String get planning_guideGroceries_faq5Q => 'Posso dare un prezzo a un elemento al chilo?';

  @override
  String get planning_guideGroceries_faq5A => 'Sì, scegli un\'unità, come kg o confezione, e il prezzo è per unità.';

  @override
  String get planning_guideHomeBills_title => 'Casa e bollette';

  @override
  String get planning_guideHomeBills_heading => 'Come funziona pianificare la casa e le bollette';

  @override
  String get planning_guideHomeBills_blocksTitle => 'I blocchi del tuo piano per la casa e le bollette';

  @override
  String get planning_guideHomeBills_note => 'Tieni traccia delle bollette che dividete ogni mese.';

  @override
  String get planning_guideHomeBills_about => 'Casa e bollette tiene in un posto solo le bollette di casa, così vedi che cosa scade, che cosa è pagato e che cosa resta.';

  @override
  String get planning_guideHomeBills_step1 => 'Quando crei un piano per la casa e le bollette, ti viene chiesto il tuo budget mensile.';

  @override
  String get planning_guideHomeBills_step2 => 'Bollette parte con Affitto, Luce, Acqua, Internet e TV, e tocchi una bolletta per aggiungere il suo importo.';

  @override
  String get planning_guideHomeBills_step3 => 'Dai a ogni bolletta una scadenza, e compare nella scheda Calendario.';

  @override
  String get planning_guideHomeBills_step4 => 'Quando paghi una bolletta, scorrila verso sinistra per segnarla come pagata.';

  @override
  String get planning_guideHomeBills_step5 => 'Tocca Aggiungi una spesa per qualsiasi altra bolletta.';

  @override
  String get planning_guideHomeBills_tip1 => 'Dai a ogni bolletta una scadenza, e ricevi un promemoria il giorno prima.';

  @override
  String get planning_guideHomeBills_tip2 => 'Tocca Dividi le spese nel menu del piano per condividere i costi, e puoi dividere ogni riga in parti uguali o per importo.';

  @override
  String get planning_guideHomeBills_tip3 => 'Puoi anche dividere una riga per percentuale.';

  @override
  String get planning_guideHomeBills_faq1Q => 'Una bolletta si ripete?';

  @override
  String get planning_guideHomeBills_faq1A => 'Sì, qui una bolletta con una scadenza si ripete ogni mese, e quando la paghi passa alla scadenza successiva.';

  @override
  String get planning_guideHomeBills_faq2Q => 'Una bolletta può ripetersi ogni 3 mesi o ogni anno?';

  @override
  String get planning_guideHomeBills_faq2A => 'Sì, apri la bolletta e scegline una sotto Si ripete.';

  @override
  String get planning_guideHomeBills_faq3Q => 'Ho segnato una bolletta come pagata per errore, posso annullare?';

  @override
  String get planning_guideHomeBills_faq3A => 'Sì, scorrila di nuovo verso sinistra poco dopo per segnarla come non pagata.';

  @override
  String get planning_guideHomeBills_faq4Q => 'Riceverò un promemoria?';

  @override
  String get planning_guideHomeBills_faq4A => 'Sì, arriva la mattina del giorno prima della scadenza di una bolletta.';

  @override
  String get planning_guideHomeBills_faq5Q => 'Che cos\'è una ricarica?';

  @override
  String get planning_guideHomeBills_faq5A => 'Una ricarica serve per cose che paghi in anticipo, come la luce o i dati, quindi non ha una scadenza, e la scorri verso sinistra per ricaricarla e poi dici quanto e chi ha pagato.';

  @override
  String get planning_guideHomeBills_faq6Q => 'Dove posso tenere il numero del proprietario di casa o di un idraulico?';

  @override
  String get planning_guideHomeBills_faq6A => 'Aggiungili a Numeri utili nel tuo piano per la casa e le bollette, e tu o il tuo partner potete poi chiamarli o scrivere loro con un tocco.';

  @override
  String get planning_guideNotes_title => 'Note';

  @override
  String get planning_guideNotes_heading => 'Come funzionano le tue note';

  @override
  String get planning_guideNotes_blocksTitle => 'I blocchi della tua nota';

  @override
  String get planning_guideNotes_note => 'Una pagina bianca su cui scrivere, con spazio per aggiungere altro quando serve.';

  @override
  String get planning_guideNotes_about => 'Note è una pagina bianca che condividete, dove scrivi quello che vuoi e aggiungi blocchi quando servono.';

  @override
  String get planning_guideNotes_step1 => 'Tocca + per iniziare una nuova nota.';

  @override
  String get planning_guideNotes_step2 => 'Scrivi direttamente nella pagina.';

  @override
  String get planning_guideNotes_step3 => 'Tocca Home per aggiungere titoli, colori ed elenchi.';

  @override
  String get planning_guideNotes_step4 => 'Tocca Inserisci per aggiungere una checklist, una tabella, una data e altro, e si inserisce dove si trova il cursore.';

  @override
  String get planning_guideNotes_tip1 => 'Aggiungi blocchi solo quando ti servono, perché una pagina bianca va benissimo.';

  @override
  String get planning_guideNotes_tip2 => 'Anche il tuo partner può aggiungere cose alle tue note.';

  @override
  String get planning_guideNotes_faq1Q => 'Il mio partner può cambiare la mia nota?';

  @override
  String get planning_guideNotes_faq1A => 'Sì, le note sono condivise, quindi il tuo partner può aggiungere, cambiare o eliminare cose.';

  @override
  String get planning_guideNotes_faq2Q => 'Posso aggiungere una checklist o una foto?';

  @override
  String get planning_guideNotes_faq2A => 'Sì, tocca Inserisci e poi Checklist o Foto.';

  @override
  String get planning_guideNotes_faq3Q => 'Quante foto può contenere un blocco Foto?';

  @override
  String get planning_guideNotes_faq3A => 'Può contenerne fino a 10.';

  @override
  String get planning_guideNotes_faq4Q => 'Ho eliminato una nota per errore, posso recuperarla?';

  @override
  String get planning_guideNotes_faq4A => 'Sì, tocca Annulla subito dopo averla scorsa via.';

  @override
  String get planning_guideTodos_title => 'Cose da fare';

  @override
  String get planning_guideTodos_heading => 'Come funzionano le tue cose da fare';

  @override
  String get planning_guideTodos_blocksTitle => 'I blocchi della tua lista di cose da fare';

  @override
  String get planning_guideTodos_note => 'Una breve lista di cose da fare questa settimana.';

  @override
  String get planning_guideTodos_about => 'Cose da fare è una breve lista di cose da fare, e i suoi elementi compaiono anche nell\'elenco Cose da fare nella pagina Pianificazione.';

  @override
  String get planning_guideTodos_step1 => 'Quando crei una lista di cose da fare, parte con da 3 a 5 cose da fare scelte in base alle tue risposte in Su di noi.';

  @override
  String get planning_guideTodos_step2 => 'Tocca un elemento per dargli una scadenza o per dire a chi tocca.';

  @override
  String get planning_guideTodos_step3 => 'Puoi anche dargli un promemoria o una ripetizione.';

  @override
  String get planning_guideTodos_step4 => 'Spunta un elemento quando è fatto, e scorrilo verso destra per rimuoverlo.';

  @override
  String get planning_guideTodos_step5 => 'Nella pagina Pianificazione, tocca Vedi tutti su Cose da fare per vedere ogni cosa da fare.';

  @override
  String get planning_guideTodos_tip1 => 'Di\' a chi tocca un elemento, e solo quella persona riceve il suo promemoria.';

  @override
  String get planning_guideTodos_tip2 => 'Rimuovi le cose da fare iniziali che non fanno per te scorrendole verso destra.';

  @override
  String get planning_guideTodos_faq1Q => 'Dove vedo tutte le mie cose da fare?';

  @override
  String get planning_guideTodos_faq1A => 'Nella pagina Pianificazione, tocca Vedi tutti su Cose da fare, che elenca gli elementi aperti con una scadenza o con qualcuno a cui toccano, e lì compaiono anche le bollette con una scadenza.';

  @override
  String get planning_guideTodos_faq2Q => 'Un elemento della mia lista di cose da fare ha bisogno di una data per comparire lì?';

  @override
  String get planning_guideTodos_faq2A => 'No, ogni elemento aperto di una lista di cose da fare compare nell\'elenco.';

  @override
  String get planning_guideTodos_faq3Q => 'Quando arrivano i promemoria?';

  @override
  String get planning_guideTodos_faq3A => 'Arrivano la mattina in cui una cosa da fare scade, e li riceve la persona a cui tocca, ma se non tocca a nessuno, li ricevete entrambi.';

  @override
  String get planning_guideTodos_faq4Q => 'Mi viene ricordato di nuovo se è scaduto?';

  @override
  String get planning_guideTodos_faq4A => 'Una volta, perché una cosa da fare scaduta riceve un altro promemoria entro una settimana, e dopo non viene più ricordata.';

  @override
  String get planning_guideTodos_faq5Q => 'E se nessuno ha preso un elemento?';

  @override
  String get planning_guideTodos_faq5A => 'Se scade entro una settimana, compare sotto Aspetta te nella scheda Calendario.';

  @override
  String get planning_guideTodos_faq6Q => 'Posso disattivare i promemoria?';

  @override
  String get planning_guideTodos_faq6A => 'Sì, vai in Impostazioni, poi in Notifiche, e disattiva Promemoria delle cose da fare.';

  @override
  String get planning_guideTrips_title => 'Viaggi';

  @override
  String get planning_guideTrips_heading => 'Come funziona pianificare un viaggio';

  @override
  String get planning_guideTrips_blocksTitle => 'I blocchi del tuo piano di viaggio';

  @override
  String get planning_guideTrips_note => 'Pianifica un viaggio con le sue date, i luoghi, i costi e che cosa mettere in valigia.';

  @override
  String get planning_guideTrips_about => 'Viaggi tiene tutto ciò che riguarda un viaggio in un unico piano, comprese le date, i luoghi, i costi e la lista per la valigia.';

  @override
  String get planning_guideTrips_step1 => 'Quando crei un piano di viaggio, ti viene chiesto se conoscete le date, e puoi anche dire dove andate.';

  @override
  String get planning_guideTrips_step2 => 'Dopo aver creato il piano di viaggio, aggiungi foto alla Copertina così compaiono in alto.';

  @override
  String get planning_guideTrips_step3 => 'Se non avete ancora le date, tocca Proponi delle date in Scegli le date, e poi tocca Va bene per me su quelle che puoi fare.';

  @override
  String get planning_guideTrips_step4 => 'Aggiungi quanto costa il viaggio a Spese, che parte con Voli e Alloggio.';

  @override
  String get planning_guideTrips_step5 => 'Pianifica ogni giorno nell\'Itinerario, e spunta la Lista per la valigia prima di partire.';

  @override
  String get planning_guideTrips_tip1 => 'Quando il viaggio ha le sue date, l\'Itinerario mostra ogni giorno del viaggio.';

  @override
  String get planning_guideTrips_tip2 => 'Tocca Aggiungi a questo giorno per aggiungere un programma a quel giorno.';

  @override
  String get planning_guideTrips_tip3 => 'Aggiungi il tuo hotel, il tuo autista o la tua guida a Contatti del viaggio, così tu o il tuo partner potete chiamarli o scrivere loro dal piano di viaggio con un tocco.';

  @override
  String get planning_guideTrips_faq1Q => 'E se non conosco ancora le date?';

  @override
  String get planning_guideTrips_faq1A => 'Tocca Non ancora, e il tuo piano di viaggio tiene Scegli le date così potrai scegliere le date più tardi.';

  @override
  String get planning_guideTrips_faq2Q => 'Perché non c\'è Scegli le date?';

  @override
  String get planning_guideTrips_faq2A => 'Hai indicato le date quando hai creato il piano di viaggio, quindi sono in Date e non c\'è niente da scegliere.';

  @override
  String get planning_guideTrips_faq3Q => 'Anche il mio partner può scegliere le date?';

  @override
  String get planning_guideTrips_faq3A => 'Sì, ognuno di voi tocca Va bene per me sulle date che può fare, e quando scegliete la stessa, tocca Conferma e diventa la data del vostro piano di viaggio.';

  @override
  String get planning_guideTrips_faq4Q => 'L\'itinerario raggruppa le cose per giorno?';

  @override
  String get planning_guideTrips_faq4A => 'Sì, le righe stanno sotto il loro giorno e quelle senza giorno stanno in fondo, e quando il viaggio ha le sue date compaiono anche i giorni vuoti, per viaggi fino a 31 giorni.';

  @override
  String get planning_guideTrips_faq5Q => 'Il mio viaggio compare sul calendario e sulla mappa?';

  @override
  String get planning_guideTrips_faq5A => 'Sì, le date del viaggio compaiono nella scheda Calendario, e un viaggio con una Destinazione compare come segnaposto nella scheda Mappa.';

  @override
  String get planning_guideTrips_faq6Q => 'Le mie foto mantengono la posizione?';

  @override
  String get planning_guideTrips_faq6A => 'No, i dati sulla posizione vengono rimossi prima che le foto vengano salvate.';

  @override
  String get planning_guideWishlist_title => 'Lista dei desideri';

  @override
  String get planning_guideWishlist_heading => 'Come funziona la tua lista dei desideri';

  @override
  String get planning_guideWishlist_blocksTitle => 'I blocchi della tua lista dei desideri';

  @override
  String get planning_guideWishlist_note => 'Condividi ciò che ameresti, così i regali sono facili da scegliere.';

  @override
  String get planning_guideWishlist_about => 'Lista dei desideri è un posto per le cose che ameresti avere e per le idee regalo per il tuo partner.';

  @override
  String get planning_guideWishlist_step1 => 'Quando crei una lista dei desideri, ti viene chiesto il tuo budget per i regali.';

  @override
  String get planning_guideWishlist_step2 => 'Tocca Aggiungi un desiderio e dagli un nome, e aggiungi un link, un prezzo o delle note se vuoi.';

  @override
  String get planning_guideWishlist_step3 => 'Quando pensi di comprare uno dei desideri del tuo partner, tocca Lo prendo io, e il tuo partner non lo vedrà.';

  @override
  String get planning_guideWishlist_step4 => 'Tieni le idee regalo per il tuo partner con Aggiungi un\'idea, che puoi vedere solo tu.';

  @override
  String get planning_guideWishlist_step5 => 'Se hai comprato uno dei tuoi desideri, tocca Ce l\'ho.';

  @override
  String get planning_guideWishlist_tip1 => 'Aggiungi un link a un desiderio, e può mostrare un\'immagine dell\'articolo.';

  @override
  String get planning_guideWishlist_tip2 => 'Attiva Il più desiderato per i desideri che vuoi di più, e mostrano una stella.';

  @override
  String get planning_guideWishlist_faq1Q => 'Il mio partner saprà che sto facendo un regalo?';

  @override
  String get planning_guideWishlist_faq1A => 'No, il tuo partner non vede che qualcuno lo sta prendendo.';

  @override
  String get planning_guideWishlist_faq2Q => 'Come fa il mio partner a sapere che l\'ho regalato?';

  @override
  String get planning_guideWishlist_faq2A => 'Apri il menu del desiderio e tocca Segna come regalato, e il tuo partner lo vede come Ricevuto.';

  @override
  String get planning_guideWishlist_faq3Q => 'E se il mio partner rimuove un desiderio che stavo per prendere?';

  @override
  String get planning_guideWishlist_faq3A => 'Passa tra le tue Idee, e vedi anche una breve nota in proposito.';

  @override
  String get planning_guideWishlist_faq4Q => 'Il mio partner può vedere le mie Idee?';

  @override
  String get planning_guideWishlist_faq4A => 'No, solo tu puoi vederle.';

  @override
  String get planning_guideWishlist_faq5Q => 'Ho comprato un mio desiderio, che cosa faccio?';

  @override
  String get planning_guideWishlist_faq5A => 'Tocca Ce l\'ho, e va in fondo, segnato come Preso, così il tuo partner vede che l\'hai preso e nessuno lo compra due volte, e se cambi idea, tocca Non ancora nel menu del desiderio.';

  @override
  String get planning_guideWishlist_faq6Q => 'Che cos\'è Nostri: da sistemare?';

  @override
  String get planning_guideWishlist_faq6A => 'Lì stanno i desideri che non appartengono ancora a nessuno, e puoi spostare ognuno in I miei desideri o nei desideri del tuo partner.';

  @override
  String planning_progressStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passaggi',
      one: '$count passaggio',
    );
    return '$_temp0';
  }

  @override
  String get planning_progressPaceFirstStepLead => 'Spunta un primo passaggio';

  @override
  String get planning_progressPaceFirstAmountLead => 'Aggiungi un primo importo';

  @override
  String get planning_progressPaceFirstRest => 'per vedere il tuo ritmo';

  @override
  String get planning_progressPaceOverdueLead => 'La data è passata';

  @override
  String get planning_progressPaceOverdueRest => 'scegline una nuova quando sei pronto';

  @override
  String get planning_progressPaceTodayLead => 'La data è oggi';

  @override
  String planning_progressPaceTodayRest(String amount) {
    return 'mancano $amount';
  }

  @override
  String get planning_progressPaceOnTrackLead => 'In linea';

  @override
  String planning_progressPaceOnTrackRest(String date) {
    return 'per il $date';
  }

  @override
  String get planning_progressPaceAheadLead => 'In anticipo sul ritmo';

  @override
  String planning_progressPaceAheadRest(String date) {
    return 'finito entro il $date a questo ritmo';
  }

  @override
  String get planning_progressPaceBehindLead => 'Un po\' indietro';

  @override
  String planning_progressPaceBehindDayRest(String amount) {
    return 'circa $amount al giorno ti porterebbero al traguardo';
  }

  @override
  String planning_progressPaceBehindWeekRest(String amount) {
    return 'circa $amount a settimana ti porterebbero al traguardo';
  }

  @override
  String get planning_progressKindMoneyTitle => 'Raggiungi un importo';

  @override
  String get planning_progressKindMoneySubtitle => 'Aggiungi denaro verso un obiettivo';

  @override
  String get planning_progressKindCountTitle => 'Raggiungi un numero';

  @override
  String get planning_progressKindCountSubtitle => 'Allenamenti, libri, tutto ciò che conti';

  @override
  String get planning_progressKindChecklistTitle => 'Completa i passaggi';

  @override
  String get planning_progressKindChecklistSubtitle => 'Si riempie man mano che spunti la checklist di questo piano';

  @override
  String get planning_progressKindHabitTitle => 'Crea un\'abitudine';

  @override
  String get planning_progressKindHabitSubtitle => 'Qualche volta a settimana, da zero ogni lunedì';

  @override
  String get planning_progressKindPickerTitle => 'Che tipo di obiettivo?';

  @override
  String get planning_progressTimesAWeek => 'Volte a settimana';

  @override
  String get planning_progressPartnerChangedProgress => 'Il tuo partner ha appena modificato il progresso. Mostriamo il suo.';

  @override
  String get planning_progressPartnerChangedTarget => 'Il tuo partner ha appena modificato l\'obiettivo. Mostriamo il suo.';

  @override
  String get planning_progressKindCantHold => 'Quel tipo non può contenere ciò che è già stato aggiunto.';

  @override
  String get planning_progressWhoYou => 'Tu';

  @override
  String get planning_progressWhoSomeone => 'Qualcuno';

  @override
  String get planning_progressToday => 'Oggi';

  @override
  String get planning_progressYesterday => 'Ieri';

  @override
  String get planning_progressAddTitle => 'Aggiungi all\'obiettivo';

  @override
  String get planning_progressAmount => 'Importo';

  @override
  String get planning_progressAdd => 'Aggiungi';

  @override
  String get planning_progressDeductTitle => 'Detrai dall\'obiettivo';

  @override
  String get planning_progressDeduct => 'Detrai';

  @override
  String get planning_progressDeductNoteHint => 'Per cosa era';

  @override
  String get planning_progressNoteHintDefault => 'Soldi del compleanno';

  @override
  String get planning_progressNoteLabel => 'Nota (facoltativa)';

  @override
  String planning_progressInGoal(String amount) {
    return '$amount in questo obiettivo';
  }

  @override
  String get planning_progressChangeTargetTitle => 'Cambia il traguardo';

  @override
  String get planning_progressSetTargetTitle => 'Imposta il traguardo';

  @override
  String get planning_progressTargetLabel => 'Traguardo';

  @override
  String get planning_progressTrackTitle => 'Segui';

  @override
  String get planning_progressChecklistDefault => 'Checklist';

  @override
  String get planning_progressNoStepsYet => 'Ancora nessun passaggio';

  @override
  String get planning_progressRemoved => 'Rimosso';

  @override
  String get planning_progressCountedAlready => 'Già conteggiato per quel giorno';

  @override
  String planning_progressCountedAlreadyBy(String name) {
    return '$name ha già conteggiato quel giorno';
  }

  @override
  String get planning_progressWhichDay => 'Quale giorno?';

  @override
  String get planning_progressAlreadyCounted => 'Già conteggiato';

  @override
  String planning_progressThisWeek(int count) {
    return '$count questa settimana';
  }

  @override
  String planning_progressThisWeekOf(int count, int per) {
    return '$count su $per questa settimana';
  }

  @override
  String get planning_progressThisWeekSuffix => 'questa settimana';

  @override
  String planning_progressThisWeekOfSuffix(int per) {
    return 'su $per questa settimana';
  }

  @override
  String get planning_progressWeekDone => 'Questa settimana è fatta';

  @override
  String get planning_progressCountedToday => 'Conteggiato oggi';

  @override
  String get planning_progressDidItToday => 'Fatto oggi';

  @override
  String get planning_progressAnotherDay => 'Un altro giorno';

  @override
  String get planning_progressLatest60 => 'Mostriamo gli ultimi 60';

  @override
  String get planning_progressRowCounted => 'Conteggiato';

  @override
  String get planning_progressRowDeducted => 'Detratto';

  @override
  String get planning_progressRowAdded => 'Aggiunto';

  @override
  String planning_progressSemCounted(String who, String when) {
    return 'Conteggiato, aggiunto da $who, $when';
  }

  @override
  String planning_progressSemDeducted(String amount, String who, String when) {
    return '$amount detratti da $who, $when';
  }

  @override
  String planning_progressSemAdded(String amount, String who, String when) {
    return '$amount, aggiunti da $who, $when';
  }

  @override
  String get planning_progressAddStepsPrompt => 'Aggiungi passaggi a una checklist in questo piano';

  @override
  String planning_progressStepsDone(int done, int total) {
    return '$done di $total fatti';
  }

  @override
  String planning_progressSoFar(String amount) {
    return '$amount finora';
  }

  @override
  String get planning_progressSoFarSuffix => 'finora';

  @override
  String planning_progressAmountOf(String current, String target) {
    return '$current su $target';
  }

  @override
  String planning_progressSemSummary(String summary, int percent) {
    return '$summary, $percent percento';
  }

  @override
  String get planning_progressDefaultTitle => 'Progresso';

  @override
  String get planning_progressReached => 'Raggiunto 🎉';

  @override
  String planning_progressFollowsTitle(String name) {
    return 'Segue la tua checklist $name';
  }

  @override
  String planning_progressFollowsBody(String name) {
    return 'Ogni elemento che spunti in $name conta come un passaggio verso questo obiettivo.';
  }

  @override
  String planning_progressFollowsBodyChoose(String name) {
    return 'Ogni elemento che spunti in $name conta come un passaggio verso questo obiettivo. Tocca per seguire un\'altra checklist.';
  }

  @override
  String planning_progressFollowsSem(String title, String body) {
    return '$title. $body';
  }

  @override
  String get planning_progressSetTarget => 'Imposta il traguardo';

  @override
  String get planning_progressChangeTarget => 'Cambia il traguardo';

  @override
  String planning_progressDaySemCounted(String weekday) {
    return '$weekday, conteggiato';
  }

  @override
  String planning_progressDaySemNotYet(String weekday) {
    return '$weekday, non ancora';
  }

  @override
  String get planning_progressOverTime => 'Progresso nel tempo';

  @override
  String get planning_progressCheckinTitle => 'Come sta andando?';

  @override
  String get planning_progressCheckinBody => 'Aggiungi una riga per questa settimana';

  @override
  String get planning_progressCheckinNotThisWeek => 'Non questa settimana';

  @override
  String get planning_progressStoryTitle => 'Com\'è andata finora';

  @override
  String planning_progressWeekOf(String date) {
    return 'Settimana del $date';
  }

  @override
  String get planning_progressShowAll => 'Mostra tutti';

  @override
  String get planning_guideSectionAbout => 'A cosa serve';

  @override
  String get planning_guideSectionSteps => 'Come si usa';

  @override
  String get planning_guideSectionTips => 'Suggerimenti';

  @override
  String planning_contactShareSent(String name, String chatName) {
    return '$name è stato inviato a $chatName.';
  }

  @override
  String get planning_contactShareContactFailed => 'La tua chat non è disponibile in questo momento, quindi il contatto non è stato inviato.';

  @override
  String get planning_contactSharePlanFailed => 'La tua chat non è disponibile in questo momento, quindi il piano non è stato inviato.';

  @override
  String get planning_contactShareSendInChat => 'Invia in chat';

  @override
  String get planning_uiItemChanged => 'Il tuo partner ha appena modificato questo elemento. Mostriamo il suo.';

  @override
  String get planning_uiSummaryStart => 'Iniziate a pianificare insieme';

  @override
  String planning_uiSummaryOverdue(String title) {
    return '$title era in scadenza';
  }

  @override
  String planning_uiSummaryOverdueOn(String title, String date) {
    return '$title era in scadenza il $date';
  }

  @override
  String get planning_uiPickDate => 'Scegli una data';

  @override
  String get planning_uiCouldNotLoad => 'Impossibile caricare questa schermata';

  @override
  String get planning_uiClosed => 'La pianificazione è chiusa';

  @override
  String get planning_uiNewFromPartner => 'Novità dal tuo partner';

  @override
  String get planning_uiUrlHint => 'Inserisci un indirizzo web, come airbnb.com/rooms/1';

  @override
  String get planning_uiMemberPartner => 'Partner';

  @override
  String get planning_uiMemberSomeone => 'Qualcuno';

  @override
  String get planning_uiUnavailable => 'Pianificazione non disponibile.';

  @override
  String planning_tableRowTitle(int n) {
    return 'Riga $n';
  }

  @override
  String get planning_tablePartnerChangedRow => 'Il tuo partner ha appena modificato questa riga. Mostriamo la sua.';

  @override
  String get planning_tableRowRemoved => 'Riga rimossa';

  @override
  String get planning_tableUndo => 'Annulla';

  @override
  String get planning_tableAddContactTitle => 'Aggiungi un contatto';

  @override
  String get planning_tableAddContactSave => 'Aggiungi';

  @override
  String get planning_tableEditContact => 'Modifica il contatto';

  @override
  String get planning_tableRemoveContactFromRow => 'Rimuovi da questa riga';

  @override
  String planning_tableContactRemovedSnack(String name) {
    return '$name rimosso da questa riga';
  }

  @override
  String planning_tableAddContactTooltip(String column) {
    return 'Aggiungi un contatto a $column';
  }

  @override
  String get planning_tableYes => 'Sì';

  @override
  String get planning_tableNo => 'No';

  @override
  String get planning_tableAddToDay => 'Aggiungi a questo giorno';

  @override
  String get planning_tableTotal => 'Totale';

  @override
  String planning_tableFilterChipSemantics(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe',
      one: '1 riga',
    );
    return '$label, $_temp0, filtro';
  }

  @override
  String get planning_tableDefaultTitle => 'Tabella';

  @override
  String get planning_tableEditColumnsTooltip => 'Modifica le colonne';

  @override
  String get planning_tableSearchRows => 'Cerca righe';

  @override
  String get planning_tableNoRowsMatch => 'Nessuna riga corrisponde';

  @override
  String planning_tableShowMore(int shown, int total) {
    return 'Mostra altre $shown di $total';
  }

  @override
  String get planning_tableTotalsForAllRows => 'I totali valgono per tutte le righe';

  @override
  String planning_tableTotalOfAll(String amount) {
    return 'Totale complessivo: $amount';
  }

  @override
  String get planning_tableAddRow => 'Aggiungi riga';

  @override
  String get planning_tableEnterNumber => 'Inserisci un numero';

  @override
  String get planning_tableEnterAmount => 'Inserisci un importo come 500';

  @override
  String get planning_tableNoAnswer => 'Nessuna risposta';

  @override
  String get planning_tableNoDate => 'Nessuna data';

  @override
  String planning_tableClearField(String column) {
    return 'Cancella $column';
  }

  @override
  String get planning_tableMe => 'Io';

  @override
  String get planning_tablePartner => 'Partner';

  @override
  String planning_tableRemovedOption(String option) {
    return '$option (rimossa)';
  }

  @override
  String planning_tableColumnN(int n) {
    return 'Colonna $n';
  }

  @override
  String get planning_tableGroupByDay => 'Raggruppa per giorno';

  @override
  String planning_tableOptionN(int n) {
    return 'Opzione $n';
  }

  @override
  String get planning_tableOptionInUse => 'In uso';

  @override
  String get planning_tableRemoveOption => 'Rimuovi l\'opzione';

  @override
  String get planning_tableAddOption => 'Aggiungi un\'opzione';

  @override
  String get planning_tableTypeText => 'Testo';

  @override
  String get planning_tableTypeNumber => 'Numero';

  @override
  String get planning_tableTypeMoney => 'Denaro';

  @override
  String get planning_tableTypeDate => 'Data';

  @override
  String get planning_tableTypeYesNo => 'Sì / no';

  @override
  String get planning_tableTypePerson => 'Persona';

  @override
  String get planning_tableTypeChoice => 'Scelta';

  @override
  String get planning_tableTypeContact => 'Contatto';

  @override
  String get planning_tableOptionsNameEvery => 'Dai un nome a ogni opzione in uso';

  @override
  String get planning_tableOptionsAddOne => 'Aggiungi almeno un\'opzione';

  @override
  String get planning_tableOptionsDiffer => 'Le opzioni devono essere diverse';

  @override
  String get planning_tableNameColumn => 'Dai un nome a questa colonna';

  @override
  String get planning_tableRemoveColumn => 'Rimuovi la colonna';

  @override
  String planning_tableMaxContactColumns(int max) {
    return 'Una tabella può avere fino a $max colonne Contatto.';
  }

  @override
  String get planning_tableAddColumn => 'Aggiungi colonna';

  @override
  String get planning_infoMemoriesNote => 'Tieni qui i momenti di questo appuntamento: le foto e i video che avete fatto insieme. Li avete già condivisi online? Aggiungi il link. Puoi ritrovare questo appuntamento anche nel calendario e sulla mappa.';

  @override
  String get planning_infoIdeaLinkNote => 'Hai visto online un appuntamento come questo? Aggiungi il link al post, al video o alla foto che ti ha dato l\'idea, così potete rivederla entrambi mentre pianificate.';

  @override
  String get planning_notesReadMore => 'Leggi di più';

  @override
  String planning_notesReadMoreSemantics(String title) {
    return 'Leggi di più: $title';
  }

  @override
  String get planning_metaHandBackTitle => 'Restituiscilo';

  @override
  String get planning_metaHandBackLabel => 'Una nota (facoltativa)';

  @override
  String get planning_metaHandBackHint => 'Settimana piena';

  @override
  String planning_metaDue(String date) {
    return 'Scade il $date';
  }

  @override
  String planning_metaRepeatsTurnsSemantics(String turn) {
    return 'Si ripete, a turno, $turn';
  }

  @override
  String get planning_metaRepeats => 'Si ripete';

  @override
  String get planning_metaHasNotes => 'Ha delle note';

  @override
  String planning_metaContactSemantics(String name) {
    return 'Contatto: $name';
  }

  @override
  String planning_metaStepsDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done di $total passaggi fatti',
      one: '$done di $total passaggio fatto',
    );
    return '$_temp0';
  }

  @override
  String planning_metaTickedThis(String name) {
    return '$name l\'ha spuntato';
  }

  @override
  String planning_metaSentHeart(String name) {
    return '$name ha mandato un cuore';
  }

  @override
  String planning_metaAsked(String name) {
    return 'Chiesto a $name';
  }

  @override
  String planning_metaHandedBack(String name) {
    return '$name l\'ha restituito';
  }

  @override
  String planning_metaHandedBackNote(String name, String note) {
    return '$name l\'ha restituito: $note';
  }

  @override
  String planning_metaAskedYou(String name) {
    return '$name te l\'ha chiesto';
  }

  @override
  String get planning_metaHandBack => 'Restituisci';

  @override
  String get planning_metaHeartSent => 'Cuore inviato';

  @override
  String get planning_metaSendHeart => 'Manda un cuore';

  @override
  String get planning_recentPinned => 'Fissato';

  @override
  String get planning_recentTitle => 'Recenti';

  @override
  String get planning_recentSeeAll => 'Vedi tutti';

  @override
  String get planning_searchHint => 'Cerca nei tuoi piani';

  @override
  String get planning_searchPromptTitle => 'Cerca nel tuo diario di coppia';

  @override
  String get planning_searchPromptSubtitle => 'Trova parole nei tuoi piani: titoli, note ed elementi degli elenchi. Serve una connessione.';

  @override
  String get planning_searchFailedSubtitle => 'I tuoi piani sono ancora qui quando cancelli la ricerca.';

  @override
  String get planning_snoozeTitle => 'Ricordamelo ancora';

  @override
  String get planning_snoozeNotNow => 'Non ora';

  @override
  String get planning_snoozeInHour => 'Tra 1 ora';

  @override
  String get planning_snoozeTomorrow => 'Domani mattina';

  @override
  String planning_spendSemantics(String currency) {
    return 'Ripartizione delle spese in $currency';
  }

  @override
  String get planning_spendPaid => 'Pagato';

  @override
  String get planning_spendUnpaid => 'Non ancora pagato';

  @override
  String get planning_spendCounted => 'Conteggiato';

  @override
  String get planning_spendLeft => 'Rimasto nel budget';

  @override
  String get planning_guideAboutSubtitle => 'A cosa serve';

  @override
  String get planning_guideStepsTitle => 'Come si usa';

  @override
  String planning_guideBlocksTitle(String thing) {
    return 'I blocchi del tuo $thing';
  }

  @override
  String get planning_guideTipsTitle => 'Suggerimenti';

  @override
  String get planning_skeletonLoadingPlans => 'Caricamento dei piani';

  @override
  String get planning_coverRename => 'Rinomina';

  @override
  String get planning_coverRenameLabel => 'Titolo';

  @override
  String get planning_coverChangeKindHint => 'Cambia il tipo di evento';

  @override
  String get planning_coverKindPrompt => 'Che tipo di evento?';

  @override
  String get planning_entryPin => 'Fissa';

  @override
  String get planning_entryUnpin => 'Sblocca';

  @override
  String get planning_entryDelete => 'Elimina';

  @override
  String get planning_entrySendInChat => 'Invia in chat';

  @override
  String planning_entryDeleted(String title) {
    return '$title eliminato';
  }

  @override
  String get planning_entryUndo => 'Annulla';

  @override
  String get planning_ribbonHighlightNone => 'Nessuna evidenziazione';

  @override
  String get planning_ribbonTextColourDefault => 'Colore del testo predefinito';

  @override
  String planning_ribbonHighlightToken(String color) {
    return 'Evidenziazione $color';
  }

  @override
  String planning_ribbonTextToken(String color) {
    return 'Testo $color';
  }

  @override
  String get planning_ribbonColorYellow => 'giallo';

  @override
  String get planning_ribbonColorGreen => 'verde';

  @override
  String get planning_ribbonColorBlue => 'blu';

  @override
  String get planning_ribbonColorPink => 'rosa';

  @override
  String get planning_ribbonColorPurple => 'viola';

  @override
  String get planning_ribbonParagraphStyle => 'Stile del paragrafo';

  @override
  String get planning_ribbonNormalText => 'Testo normale';

  @override
  String planning_ribbonHeadingLevel(int level) {
    return 'Titolo $level';
  }

  @override
  String get planning_ribbonHeadingsOwnSize => 'I titoli hanno una dimensione propria. Scegli Testo normale in Titolo per cambiarla.';

  @override
  String get planning_ribbonTextSize => 'Dimensione del testo';

  @override
  String get planning_ribbonSizeSmall => 'Piccola';

  @override
  String get planning_ribbonSizeNormal => 'Normale';

  @override
  String get planning_ribbonSizeLarge => 'Grande';

  @override
  String get planning_ribbonSizeHuge => 'Enorme';

  @override
  String get planning_ribbonTapIntoText => 'Tocca il testo per formattarlo';

  @override
  String get planning_ribbonHeading => 'Titolo';

  @override
  String get planning_ribbonHighlight => 'Evidenzia';

  @override
  String get planning_ribbonTextColour => 'Colore del testo';

  @override
  String get planning_ribbonHome => 'Home';

  @override
  String get planning_ribbonInsert => 'Inserisci';

  @override
  String get planning_billAmountError => 'Inserisci un importo come 250';

  @override
  String get planning_billAmountLabel => 'Importo';

  @override
  String get planning_billAmountPaidBy => 'Pagato da';

  @override
  String get planning_billSpendYou => 'Tu';

  @override
  String get planning_billSpendMonth => 'Mese';

  @override
  String get planning_billSpendQuarter => 'Trimestre';

  @override
  String get planning_billSpendYear => 'Anno';

  @override
  String get planning_billSpendPrevious => 'Precedente';

  @override
  String get planning_billSpendNext => 'Successivo';

  @override
  String get planning_billSpendLoadError => 'Impossibile caricare le spese.';

  @override
  String get planning_billSpendLoading => 'Caricamento delle spese';

  @override
  String get planning_billSpendEmpty => 'Niente di pagato in questo periodo.';

  @override
  String get planning_billSpendTotal => 'Totale';

  @override
  String get planning_toolTrayText => 'Testo';

  @override
  String get planning_toolTrayChecklist => 'Checklist';

  @override
  String get planning_toolTrayDate => 'Data';

  @override
  String get planning_toolTrayTable => 'Tabella';

  @override
  String get planning_toolTrayPhotos => 'Foto';

  @override
  String get planning_toolTrayLink => 'Link';

  @override
  String get planning_toolTrayPlace => 'Luogo';

  @override
  String get planning_toolTrayExpenses => 'Spese';

  @override
  String get planning_toolTrayBudget => 'Budget';

  @override
  String get planning_toolTrayDatePoll => 'Sondaggio sulla data';

  @override
  String get planning_toolTrayCountdown => 'Conto alla rovescia';

  @override
  String get planning_toolTrayProgress => 'Progressi';

  @override
  String get planning_toolTrayDualClock => 'Doppio orologio';

  @override
  String get planning_toolTrayContacts => 'Contatti';

  @override
  String get planning_toolTrayWishlist => 'Lista dei desideri';

  @override
  String get planning_toolTrayPickList => 'Cuori privati';

  @override
  String get planning_toolTrayBlock => 'Blocco';

  @override
  String get planning_conflictTitle => 'Il tuo partner ha appena modificato questo elemento';

  @override
  String get planning_conflictTheirVersion => 'La sua versione:';

  @override
  String get planning_conflictYourVersion => 'La tua versione:';

  @override
  String get planning_conflictEmpty => '(vuoto)';

  @override
  String get planning_conflictKeepMine => 'Tieni la mia';

  @override
  String get planning_conflictUseTheirs => 'Usa la sua';

  @override
  String get planning_conflictCopyMine => 'Copia la mia, poi usa la sua';

  @override
  String get planning_dateBlockChanged => 'Il tuo partner ha appena modificato questa data. Mostriamo la sua.';

  @override
  String get planning_dateBlockSingle => 'Una singola data';

  @override
  String get planning_dateBlockRange => 'Una data di inizio e una di fine';

  @override
  String get planning_dateBlockRemove => 'Rimuovi la data';

  @override
  String get planning_dateBlockEditHint => 'Cambia o rimuovi la data';

  @override
  String get planning_dateBlockPick => 'Scegli una data';

  @override
  String get planning_datePollSuggest => 'Proponi delle date';

  @override
  String get planning_datePollRemoved => 'Date rimosse';

  @override
  String get planning_datePollEmpty => 'Proponi qualche data e votate quella che va bene.';

  @override
  String planning_datePollWorksFor(String name) {
    return 'Va bene per $name';
  }

  @override
  String get planning_datePollWorksForMe => 'Va bene per me';

  @override
  String get planning_dualClockWaiting => 'L\'ora del tuo partner compare qui quando condivide la sua posizione.';

  @override
  String get planning_dualClockYou => 'Tu';

  @override
  String get planning_dualClockThem => 'Partner';

  @override
  String get planning_doneShoppingTitle => 'Spesa finita';

  @override
  String get planning_doneShoppingTotalLabel => 'Quanto è costata';

  @override
  String get planning_doneShoppingTotalError => 'Scrivi il totale';

  @override
  String get planning_doneShoppingLog => 'Registrala come spesa condivisa';

  @override
  String get planning_doneShoppingGoesUnknown => 'Va in Casa e bollette, se ce l\'hai, oppure nelle spese di questo piano';

  @override
  String planning_doneShoppingGoesBills(String title) {
    return 'Va in $title in Casa e bollette';
  }

  @override
  String get planning_doneShoppingGoesPlan => 'Va nelle spese di questo piano';

  @override
  String get planning_goalFeelingGreat => 'Ottimo 😄';

  @override
  String get planning_goalFeelingGood => 'Bene 🙂';

  @override
  String get planning_goalFeelingOkay => 'Così così 😐';

  @override
  String get planning_goalFeelingHard => 'Dura 😕';

  @override
  String get planning_goalCheckinTitle => 'Come sta andando?';

  @override
  String get planning_goalCheckinLabel => 'Questa settimana';

  @override
  String get planning_goalCheckinHint => 'Una riga su questa settimana';

  @override
  String get planning_goalCheckinDelete => 'Elimina';

  @override
  String planning_goalReachedWinTitle(String title) {
    return 'Ce l\'abbiamo fatta: $title';
  }

  @override
  String get planning_goalReachedTitle => 'Obiettivo raggiunto';

  @override
  String planning_goalReachedBody(String couple, String title) {
    return '$couple ha raggiunto \"$title\"';
  }

  @override
  String get planning_goalReachedShare => 'Condividi una vittoria';

  @override
  String get planning_goalReachedClose => 'Chiudi';

  @override
  String get planning_placeBlockChoose => 'Scegli un luogo';

  @override
  String get planning_placeBlockChange => 'Cambia luogo';

  @override
  String get planning_placeBlockOpenMaps => 'Apri in Mappe';

  @override
  String get planning_placeBlockSearchUnavailable => 'La ricerca non è disponibile in questo momento. Puoi comunque salvare il nome.';

  @override
  String planning_placeBlockUseTyped(String typed) {
    return 'Usa \"$typed\"';
  }

  @override
  String get planning_placeBlockNoPin => 'Senza segnaposto sulla mappa';

  @override
  String get planning_categoryEditorEdit => 'Modifica la categoria';

  @override
  String get planning_categoryEditorName => 'Nome';

  @override
  String get planning_categoryEditorNameHint => 'Trasloco';

  @override
  String get planning_categoryEditorIconHeading => 'Icona';

  @override
  String planning_categoryEditorIconLabel(String name) {
    return 'Icona $name';
  }

  @override
  String get planning_categoryEditorColourHeading => 'Colore';

  @override
  String planning_categoryEditorColourLabel(String name) {
    return 'Colore $name';
  }

  @override
  String get planning_startPlanTitle => 'Inizia un piano';

  @override
  String get planning_startPlanIntro => 'Che tipo di piano? Si apre in Pianificazione, pronto per elenchi, un budget e un conto alla rovescia.';

  @override
  String get planning_startPlanLoadError => 'Impossibile caricare i tuoi piani.';

  @override
  String planning_categoryTilePlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piani',
      one: '$count piano',
    );
    return '$_temp0';
  }

  @override
  String planning_categoryTileMore(String name) {
    return 'Altro per $name';
  }

  @override
  String get planning_categoryTileOpen => 'Apri';

  @override
  String get planning_categoryTileMoveUp => 'Sposta su';

  @override
  String get planning_categoryTileMoveDown => 'Sposta giù';

  @override
  String get planning_categoryTileHide => 'Nascondi';

  @override
  String get planning_categoryTileShow => 'Mostra di nuovo';

  @override
  String get planning_contactFieldAdd => 'Aggiungi un contatto';

  @override
  String get planning_contactFieldEdit => 'Modifica il contatto';

  @override
  String get planning_contactFieldAddSave => 'Aggiungi';

  @override
  String get planning_contactFieldNone => 'Ancora nessun contatto';

  @override
  String planning_contactFieldRemove(String name) {
    return 'Rimuovi $name';
  }

  @override
  String planning_contactCall(String name) {
    return 'Chiama $name';
  }

  @override
  String get planning_contactChipHint => 'Apre le azioni possibili con questo contatto';

  @override
  String get planning_entScrRemindAgain => 'Te lo ricorderemo ancora.';

  @override
  String planning_entScrOfflineRemoved(String name) {
    return 'Qualcosa che hai modificato offline è stato rimosso da $name.';
  }

  @override
  String get planning_entScrOfflineRemovedNoName => 'Qualcosa che hai modificato offline è stato rimosso dal tuo partner.';

  @override
  String planning_entScrConflictTitle(String name) {
    return 'Anche $name ha modificato questo elemento';
  }

  @override
  String get planning_entScrConflictTitleNoName => 'Anche il tuo partner ha modificato questo elemento';

  @override
  String get planning_entScrPutAwaySnack => 'Messo da parte. È in Fatti e archiviati.';

  @override
  String get planning_entScrUndo => 'Annulla';

  @override
  String planning_entScrDeleted(String title) {
    return '$title eliminato';
  }

  @override
  String get planning_entScrBlockRemoved => 'Blocco rimosso';

  @override
  String get planning_entScrAddLinkTitle => 'Aggiungi un link';

  @override
  String get planning_entScrAddLinkLabel => 'Indirizzo web';

  @override
  String get planning_entScrAddLinkHint => 'airbnb.com/rooms/…';

  @override
  String get planning_entScrChoosingTitle => 'Che cosa state scegliendo?';

  @override
  String get planning_entScrChoosingNames => 'Nomi';

  @override
  String get planning_entScrChoosingNamesHint => 'I cuori restano privati finché non vi piace lo stesso nome a entrambi';

  @override
  String get planning_entScrChoosingIdeas => 'Idee';

  @override
  String get planning_entScrChoosingIdeasHint => 'I \"Mi piace\" restano privati finché non piace a entrambi la stessa idea';

  @override
  String get planning_entScrGoalMoney => 'Risparmiare denaro';

  @override
  String get planning_entScrGoalMoneyHint => 'Aggiungi importi verso un obiettivo';

  @override
  String get planning_entScrGoalCount => 'Contare qualcosa';

  @override
  String get planning_entScrGoalCountHint => 'Allenamenti, libri, sere cucinate a casa';

  @override
  String get planning_entScrGoalChecklist => 'Seguire una checklist';

  @override
  String get planning_entScrGoalChecklistHint => 'Si riempie man mano che spunti la checklist di questo piano';

  @override
  String get planning_entScrNewerVersion => 'Questo blocco richiede una versione più recente di Attune.';

  @override
  String get planning_entScrSearchIdeas => 'Cerca idee';

  @override
  String get planning_entScrPlanOptions => 'Opzioni del piano';

  @override
  String get planning_entScrMenuSendInChat => 'Invia in chat';

  @override
  String get planning_entScrMenuDone => 'Segna come fatto';

  @override
  String get planning_entScrMenuReopen => 'Riapri';

  @override
  String get planning_entScrMenuPutAway => 'Metti da parte con calma';

  @override
  String get planning_entScrMenuNext => 'Inizia il prossimo';

  @override
  String get planning_entScrMenuSplitOn => 'Dividi le spese';

  @override
  String get planning_entScrMenuSplitOff => 'Smetti di dividere le spese';

  @override
  String planning_entScrMenuTellMe(String name) {
    return 'Avvisami quando $name modifica questo piano';
  }

  @override
  String get planning_entScrMenuTellMeNoName => 'Avvisami quando il tuo partner modifica questo piano';

  @override
  String get planning_entScrMenuDelete => 'Elimina';

  @override
  String get planning_entScrLoadingPlan => 'Caricamento del piano';

  @override
  String planning_entScrBlockOptions(String name) {
    return 'Opzioni per $name';
  }

  @override
  String get planning_entScrBlockEditLink => 'Modifica il link';

  @override
  String get planning_entScrBlockChangeKind => 'Cambia tipo';

  @override
  String get planning_entScrBlockCheckin => 'Check-in settimanale';

  @override
  String get planning_entScrBlockUp => 'Sposta su';

  @override
  String get planning_entScrBlockDown => 'Sposta giù';

  @override
  String get planning_entScrSortDue => 'Scadenza più vicina';

  @override
  String get planning_entScrSortAdded => 'Ordine di inserimento';

  @override
  String get planning_entScrSortLowest => 'Dal più basso al più alto';

  @override
  String get planning_entScrSortHighest => 'Dal più alto al più basso';

  @override
  String get planning_entScrPaidByAnyone => 'Pagato da chiunque';

  @override
  String planning_entScrPaidBy(String name) {
    return 'Pagato da $name';
  }

  @override
  String planning_entScrChangesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche in attesa di sincronizzazione',
      one: '1 modifica in attesa di sincronizzazione',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrRetrySync => 'Riprova la sincronizzazione';

  @override
  String planning_entScrChangesDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche non sono state salvate',
      one: '1 modifica non è stata salvata',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrTemplateNote => 'Modello. I nuovi piani partono da qui.';

  @override
  String get planning_entScrShowDate => 'Mostra la data';

  @override
  String planning_entScrChecklistDone(int done, int total) {
    return '$done di $total fatti';
  }

  @override
  String get planning_entScrShowChecklist => 'Mostra la checklist';

  @override
  String get planning_entScrSettleTitle => 'Pareggiare i conti?';

  @override
  String get planning_entScrSettleBody => 'Segna tutto quanto finora come rimborsato. Le nuove spese iniziano un saldo nuovo.';

  @override
  String get planning_entScrSettleConfirm => 'Pareggia';

  @override
  String get planning_entScrAllEven => 'Siamo in pari';

  @override
  String planning_entScrOwes(String debtor, String creditor, String amount) {
    return '$debtor deve $amount a $creditor';
  }

  @override
  String get planning_entScrMarkSettled => 'Segna come saldato';

  @override
  String get planning_entScrTitleHint => 'Titolo';

  @override
  String planning_spendChangeUp(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'In aumento del $percent% rispetto al mese scorso',
        'quarter': 'In aumento del $percent% rispetto al trimestre scorso',
        'other': 'In aumento del $percent% rispetto all\'anno scorso',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeDown(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'In calo del $percent% rispetto al mese scorso',
        'quarter': 'In calo del $percent% rispetto al trimestre scorso',
        'other': 'In calo del $percent% rispetto all\'anno scorso',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeSame(String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'Uguale al mese scorso',
        'quarter': 'Uguale al trimestre scorso',
        'other': 'Uguale all\'anno scorso',
      },
    );
    return '$_temp0';
  }

  @override
  String get planning_billDueToday => 'Scade oggi';

  @override
  String planning_billDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scade tra $count giorni',
      one: 'Scade tra 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get planning_topupToday => 'Ultima ricarica oggi';

  @override
  String get planning_topupYesterday => 'Ultima ricarica ieri';

  @override
  String planning_topupDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ultima ricarica $count giorni fa',
      one: 'Ultima ricarica 1 giorno fa',
    );
    return '$_temp0';
  }

  @override
  String planning_topupOnDate(String date) {
    return 'Ultima ricarica il $date';
  }

  @override
  String planning_billPaidFor(String month) {
    return 'Pagata per $month';
  }

  @override
  String get planning_billPaid => 'Pagata';

  @override
  String get planning_itineraryNoDay => 'Ancora nessun giorno';

  @override
  String planning_itineraryDayNumber(int number) {
    return 'Giorno $number';
  }

  @override
  String get planning_pickBothLove => 'Vi piace molto a entrambi';

  @override
  String get planning_pickBothLiked => 'Vi piace a entrambi';

  @override
  String planning_pickLastTime(String date) {
    return 'L\'ultima volta: $date';
  }

  @override
  String planning_historyThisWeek(int count, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks settimane mostrate',
      one: '1 settimana mostrata',
    );
    return 'Questa settimana $count; $_temp0';
  }

  @override
  String planning_historyThisWeekOf(int count, int target, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks settimane mostrate',
      one: '1 settimana mostrata',
    );
    return 'Questa settimana $count su $target; $_temp0';
  }

  @override
  String get planning_historyNoProgress => 'Ancora nessun progresso';

  @override
  String planning_historyFromTo(String from, String fromDate, String to, String toDate) {
    return 'Da $from il $fromDate a $to il $toDate';
  }

  @override
  String planning_historyFromToTarget(String from, String fromDate, String to, String toDate, String target) {
    return 'Da $from il $fromDate a $to il $toDate, obiettivo $target';
  }

  @override
  String planning_expenseRowN(int number) {
    return 'Riga $number';
  }

  @override
  String get planning_expenseLeftInBudget => 'Rimasto nel budget';

  @override
  String get planning_expenseOther => 'Altro';

  @override
  String get planning_expensePartnerChanged => 'Il tuo partner ha appena modificato questa spesa. Mostriamo la sua.';

  @override
  String get planning_expenseHowMuchThisTime => 'Quanto questa volta?';

  @override
  String get planning_expenseShowingLatest => 'Mostriamo la più recente.';

  @override
  String get planning_expenseAlreadyPaidLatest => 'Già pagata. Mostriamo la più recente.';

  @override
  String planning_expenseBillPaid(String item, String month) {
    return '$item pagata per $month.';
  }

  @override
  String planning_expenseBillPaidNextDue(String item, String month, String date) {
    return '$item pagata per $month. Prossima scadenza il $date';
  }

  @override
  String get planning_expenseUndo => 'Annulla';

  @override
  String get planning_expenseTopUp => 'Ricarica';

  @override
  String planning_expenseRemoved(String name) {
    return '$name rimosso';
  }

  @override
  String get planning_expenseNothingSpent => 'Ancora nessuna spesa.';

  @override
  String planning_expenseNothingPaidBy(String name) {
    return '$name non ha ancora pagato niente.';
  }

  @override
  String get planning_expenseItemsHeader => 'Voci';

  @override
  String get planning_expensePricesHeader => 'Prezzi';

  @override
  String get planning_expenseMarkUnpaid => 'Segna come non pagata';

  @override
  String get planning_expenseMarkPaid => 'Segna come pagata';

  @override
  String get planning_expenseDelete => 'Elimina';

  @override
  String planning_expenseDue(String date) {
    return 'Scade il $date';
  }

  @override
  String get planning_expenseYou => 'Tu';

  @override
  String get planning_expenseRepeatsEvery3Months => 'Si ripete ogni 3 mesi';

  @override
  String get planning_expenseRepeatsEveryYear => 'Si ripete ogni anno';

  @override
  String get planning_expenseRepeatsMonthly => 'Si ripete ogni mese';

  @override
  String planning_expensePaidBySemantics(String name) {
    return 'Pagato da $name';
  }

  @override
  String get planning_expensePaid => 'Pagato';

  @override
  String get planning_expenseLeftToPay => 'Ancora da pagare';

  @override
  String get planning_expenseTotal => 'Totale';

  @override
  String get planning_expenseAllPaid => 'Tutto pagato';

  @override
  String get planning_expenseAddExpense => 'Aggiungi una spesa';

  @override
  String get planning_expenseEditExpense => 'Modifica la spesa';

  @override
  String get planning_expenseDefaultTitle => 'Spese';

  @override
  String get planning_expenseTabBills => 'Bollette';

  @override
  String get planning_expenseTabSpent => 'Speso';

  @override
  String get planning_expenseKind => 'Tipo';

  @override
  String get planning_expenseKindBill => 'Bolletta';

  @override
  String get planning_expenseKindTopUp => 'Ricarica';

  @override
  String get planning_expenseKindOneOff => 'Una tantum';

  @override
  String get planning_expenseRepeats => 'Si ripete';

  @override
  String get planning_expenseEveryMonth => 'Ogni mese';

  @override
  String get planning_expenseEvery3Months => 'Ogni 3 mesi';

  @override
  String get planning_expenseEveryYear => 'Ogni anno';

  @override
  String get planning_expenseRepeatsEveryMonth => 'Si ripete ogni mese';

  @override
  String get planning_expenseSayWhatFor => 'Scrivi per che cosa era';

  @override
  String get planning_expenseEnterAmountLike => 'Inserisci un importo come 12,50';

  @override
  String get planning_expenseEnterAmount => 'Inserisci un importo';

  @override
  String get planning_expenseEnterShare => 'Inserisci la sua quota, fino all\'importo';

  @override
  String get planning_expenseEnterPercent => 'Inserisci una percentuale da 0 a 100';

  @override
  String get planning_expenseWhatFor => 'Per che cosa';

  @override
  String get planning_expenseWhatForHint => 'Cena, taxi, biglietti…';

  @override
  String get planning_expenseAmount => 'Importo';

  @override
  String get planning_expenseNoDueDate => 'Nessuna scadenza';

  @override
  String get planning_expenseClearDueDate => 'Cancella la scadenza';

  @override
  String get planning_expensePaidByLabel => 'Pagato da';

  @override
  String get planning_expenseMe => 'Io';

  @override
  String get planning_expensePartner => 'Partner';

  @override
  String get planning_expenseSplit => 'Divisione';

  @override
  String get planning_expenseSplitEqual => 'Uguale';

  @override
  String get planning_expenseSplitAmount => 'Un importo';

  @override
  String get planning_expenseSplitPercent => 'Una percentuale';

  @override
  String get planning_expenseOtherShare => 'La quota dell\'altra persona';

  @override
  String get planning_expenseOtherShareHelper => 'Quanto deve chi non ha pagato';

  @override
  String get planning_expenseOtherSharePercent => 'La quota dell\'altra persona (%)';

  @override
  String get planning_expenseSplitEqually => 'Dividi in parti uguali';

  @override
  String get planning_ideaLibOwnGroup => 'Le vostre idee';

  @override
  String get planning_ideaLibNoMatch => 'Nessuna idea corrisponde. Prova con meno filtri.';

  @override
  String get planning_ideaLibNoneHere => 'Per ora non ci sono idee qui.';

  @override
  String planning_ideaLibLike(String title) {
    return 'Metti \"Mi piace\" a $title';
  }

  @override
  String get planning_ideaLibAbout => 'Su questa idea';

  @override
  String get planning_ideaLibThingsToDo => 'Cose da fare';

  @override
  String get planning_ideaLibAddToOurs => 'Aggiungi alle nostre idee';

  @override
  String get planning_ideaLibPlanThis => 'Pianifica questo appuntamento';

  @override
  String get planning_itemDetailsYourPartner => 'il tuo partner';

  @override
  String get planning_itemDetailsWhoMe => 'Io';

  @override
  String get planning_itemDetailsDelete => 'Elimina';

  @override
  String get planning_itemDetailsRemindMeAt => 'Ricordamelo alle';

  @override
  String planning_itemDetailsAskedOnSave(String name) {
    return 'A $name verrà chiesto quando salvi';
  }

  @override
  String planning_itemDetailsAsk(String name) {
    return 'Chiedi a $name';
  }

  @override
  String planning_itemDetailsWhoHintSolo(String couple) {
    return 'Scegli \"$couple\" quando è per tutti e due.';
  }

  @override
  String planning_itemDetailsWhoHintPick(String couple) {
    return 'Scegli chi lo farà, oppure \"$couple\" se può farlo uno qualsiasi di voi.';
  }

  @override
  String planning_itemDetailsWhoHintPickAsk(String couple, String name) {
    return 'Scegli chi lo farà, oppure \"$couple\" se può farlo uno qualsiasi di voi. Con Chiedi a $name gli arriva la richiesta da accettare o rifiutare.';
  }

  @override
  String get planning_itemDetailsAddDueDate => 'Aggiungi una scadenza';

  @override
  String planning_itemDetailsDue(String date) {
    return 'Scade il $date';
  }

  @override
  String get planning_itemDetailsClearDueDate => 'Cancella la scadenza';

  @override
  String get planning_itemDetailsPriceEach => 'Prezzo unitario';

  @override
  String planning_itemDetailsPricePerUnit(String unit) {
    return 'Prezzo per $unit';
  }

  @override
  String get planning_itemDetailsPriceError => 'Scrivi un prezzo';

  @override
  String get planning_itemDetailsAisle => 'Corsia';

  @override
  String get planning_itemDetailsNoUnit => 'Nessuna unità';

  @override
  String get planning_itemDetailsQuantity => 'Quantità';

  @override
  String get planning_itemDetailsQuantityError => 'Scrivi un numero';

  @override
  String get planning_itemDetailsUnit => 'Unità';

  @override
  String get planning_itemDetailsTakeTurns => 'A turno';

  @override
  String planning_itemDetailsTurnsYouFirst(String partner) {
    return 'Si alterna tra te e $partner a ogni volta che è fatto';
  }

  @override
  String planning_itemDetailsTurnsPartnerFirst(String partner) {
    return 'Si alterna tra $partner e te a ogni volta che è fatto';
  }

  @override
  String get planning_itemDetailsImportant => 'Importante';

  @override
  String get planning_itemDetailsRepeatNever => 'Mai';

  @override
  String get planning_itemDetailsRepeatDaily => 'Ogni giorno';

  @override
  String get planning_itemDetailsRepeatWeekly => 'Ogni settimana';

  @override
  String get planning_itemDetailsRepeatMonthly => 'Ogni mese';

  @override
  String get planning_itemDetailsRepeatDays => 'Giorni scelti';

  @override
  String get planning_itemDetailsRepeat => 'Ripeti';

  @override
  String get planning_itemDetailsStartsToday => 'Ancora nessuna scadenza, quindi parte da oggi.';

  @override
  String planning_itemDetailsDaySelected(String day) {
    return '$day, selezionato';
  }

  @override
  String get planning_itemDetailsReminderMorning => 'Il giorno stesso, al mattino';

  @override
  String get planning_itemDetailsReminderDayOf => 'Il giorno stesso, a un\'ora precisa';

  @override
  String get planning_itemDetailsReminderDayBefore => 'Il giorno prima, a un\'ora precisa';

  @override
  String get planning_itemDetailsReminderNone => 'Nessun promemoria';

  @override
  String get planning_itemDetailsReminder => 'Promemoria';

  @override
  String get planning_itemDetailsReminderNeedsDue => 'Aggiungi una scadenza qui sopra per avere questo promemoria.';

  @override
  String planning_itemDetailsRemindAt(String time) {
    return 'Ricordamelo alle $time';
  }

  @override
  String get planning_itemDetailsRemoveStep => 'Rimuovi il passaggio';

  @override
  String get planning_itemDetailsNewStep => 'Nuovo passaggio';

  @override
  String get planning_itemDetailsAddStep => 'Aggiungi un passaggio';

  @override
  String planning_itemDetailsStepsMax(int count) {
    return 'Al massimo $count passaggi.';
  }

  @override
  String planning_itemDetailsAddedBy(String name) {
    return 'Aggiunto da $name';
  }

  @override
  String get planning_itemDetailsAdded => 'Aggiunto';

  @override
  String planning_itemDetailsLastDoneBy(String name) {
    return 'Ultima volta fatto da $name';
  }

  @override
  String get planning_itemDetailsLastDone => 'Ultima volta fatto';

  @override
  String get planning_itemDetailsSave => 'Salva';

  @override
  String get planning_itemDetailsCardItem => 'L\'elemento';

  @override
  String get planning_itemDetailsCardItemHint => 'Che cos\'è e quanto te ne serve. Attiva Importante per tenerlo in cima alla sua sezione.';

  @override
  String get planning_itemDetailsItemLabel => 'Elemento';

  @override
  String get planning_itemDetailsItemHint => 'Latte';

  @override
  String get planning_itemDetailsItemError => 'Scrivi l\'elemento';

  @override
  String get planning_itemDetailsCardWhere => 'Dove va';

  @override
  String get planning_itemDetailsCardWhereAisleHint => 'Scegli la sua corsia e la tua lista segue il negozio, così fai il giro in ordine.';

  @override
  String get planning_itemDetailsCardWhereSectionHint => 'Dagli una sezione, come Latticini, e starà insieme agli altri latticini nella tua lista.';

  @override
  String get planning_itemDetailsSectionLabel => 'Sezione (facoltativa)';

  @override
  String get planning_itemDetailsSectionHint => 'Come Frutta e verdura o Latticini';

  @override
  String get planning_itemDetailsCardWho => 'A chi tocca';

  @override
  String get planning_itemDetailsCardWhen => 'Quando';

  @override
  String get planning_itemDetailsCardWhenHint => 'Aggiungi una scadenza per avere un promemoria. Ripeti lo riporta ogni volta che lo spunti.';

  @override
  String get planning_itemDetailsCardWhenHintBasic => 'Una scadenza mostra quando va fatto.';

  @override
  String get planning_itemDetailsCardSteps => 'Passaggi';

  @override
  String get planning_itemDetailsCardStepsHint => 'Dividilo in passaggi più piccoli e spunta ognuno man mano.';

  @override
  String get planning_itemDetailsCardContact => 'Contatto';

  @override
  String get planning_itemDetailsCardContactHint => 'Chi chiamare per questo, come l\'idraulico. Quando ha un numero, l\'elemento mostra un pulsante per chiamare.';

  @override
  String get planning_itemDetailsCardNotes => 'Note';

  @override
  String get planning_itemDetailsCardNotesHint => 'Tutto ciò che vale la pena ricordare: una marca, una taglia, un link.';

  @override
  String get planning_itemDetailsNotesHint => 'Tutto ciò che vale la pena ricordare';

  @override
  String get planning_surpriseFinding => 'Ricerca di un\'idea per l\'appuntamento';

  @override
  String get planning_surprisePicking => 'Stiamo scegliendo un appuntamento per voi…';

  @override
  String get planning_surpriseThingsToTry => 'Cose da provare';

  @override
  String get planning_surpriseWhen => 'Quando è l\'appuntamento?';

  @override
  String get planning_surpriseNotYetHint => 'Sceglietela insieme nel piano';

  @override
  String get planning_surpriseNone => 'Per ora nessuna idea.';

  @override
  String get planning_surpriseAnother => 'Un\'altra';

  @override
  String get planning_featureNote_shoppingTitle => 'Al negozio';

  @override
  String get planning_featureNote_shoppingBody => 'Tocca \"Sono al negozio\" per avvisare il tuo partner, poi fai la spesa corsia per corsia. Se aggiungi i prezzi, prima di andare vedi un Totale stimato.';

  @override
  String get planning_featureNote_checklistTitle => 'Più di una spunta';

  @override
  String get planning_featureNote_checklistBody => 'Tocca un elemento per dargli una scadenza, un promemoria, una ripetizione o qualcuno a cui tocca, e scorri verso destra per rimuoverlo.';

  @override
  String get planning_featureNote_goalTitle => 'Segui il tuo obiettivo';

  @override
  String get planning_featureNote_goalBody => 'Tocca Aggiungi ogni volta che metti qualcosa da parte, e quando ci sono un obiettivo e una data, la riga qui sopra dice a che ritmo stai andando. Se devi annullare un contributo, scorrilo verso destra.';

  @override
  String get planning_featureNote_stepsTitle => 'I passaggi si sommano';

  @override
  String get planning_featureNote_stepsBody => 'Ogni elemento che spunti nella checklist che segue fa avanzare l\'obiettivo, e quando c\'è una data, la riga qui sopra dice a che ritmo stai andando.';

  @override
  String get planning_featureNote_habitTitle => 'Una settimana nuova, ogni settimana';

  @override
  String get planning_featureNote_habitBody => 'Tocca Fatto oggi ogni volta, oppure Un altro giorno per uno che hai saltato, e la settimana ricomincia ogni lunedì.';

  @override
  String get planning_featureNote_budgetTitle => 'Budget e Ripartizione';

  @override
  String get planning_featureNote_budgetBody => 'Tocca Conteggia per scegliere che cosa somma, che può essere ogni spesa del piano o un singolo elenco, e Ripartizione mostra dove va il denaro.';

  @override
  String get planning_featureNote_expensesTitle => 'Pagato o ancora da pagare';

  @override
  String get planning_featureNote_expensesBody => 'Scorri verso sinistra per segnare una spesa come pagata, o verso destra per eliminarla, e i totali mostrano quanto è pagato e quanto resta da pagare.';

  @override
  String get planning_featureNote_datePollTitle => 'Scegliete le date insieme';

  @override
  String get planning_featureNote_datePollBody => 'Proponi qualche data e tocca Va bene per me su quelle che puoi fare, e quando tutti sono d\'accordo su una, Conferma la rende la data del piano.';

  @override
  String get planning_featureNote_countdownTitle => 'Il conto alla rovescia';

  @override
  String get planning_featureNote_countdownBody => 'Tocca il conto alla rovescia per contare fino a una delle date del piano o a una data tutta sua, e mostra quanti giorni mancano.';

  @override
  String get planning_featureNote_dualClockTitle => 'La tua ora e la sua';

  @override
  String get planning_featureNote_dualClockBody => 'Qui compaiono la tua ora e quella del tuo partner, con la sua città, e si compila quando il tuo partner condivide la sua posizione.';

  @override
  String get planning_featureNote_wishlistTitle => 'I regali restano una sorpresa';

  @override
  String get planning_featureNote_wishlistBody => 'Tocca Lo prendo io su un desiderio del tuo partner, che resta una sorpresa finché non lo segni come regalato, oppure tocca Ce l\'ho su un tuo desiderio quando te lo sei comprato da solo. Le idee per il tuo partner sono regali che stai pensando di fargli, e solo tu puoi vederle.';

  @override
  String get planning_featureNote_pickListTitle => 'I cuori restano privati';

  @override
  String get planning_featureNote_pickListBody => 'Quello a cui metti un cuore o un \"Mi piace\" resta privato finché non scegliete la stessa cosa entrambi, e allora compare come un match per tutti e due.';

  @override
  String get planning_featureNote_contactsTitle => 'Chi chiamare';

  @override
  String get planning_featureNote_contactsBody => 'Tocca un contatto per chiamarlo, scrivergli o mandargli un\'email, oppure per salvarlo sul telefono, e scorri verso destra per rimuoverlo.';

  @override
  String get planning_featureNote_tableTitle => 'Rendi tua la tabella';

  @override
  String get planning_featureNote_tableBody => 'Tocca il pulsante delle colonne per aggiungere denaro, date, sì o no e altro. Per modificare una riga, toccala, e per eliminarla, scorrila verso destra.';

  @override
  String get planning_featureNote_placeTitle => 'Trova la strada';

  @override
  String get planning_featureNote_placeBody => 'Tocca Apri in Mappe per arrivarci, e usa la matita per cambiare il luogo.';

  @override
  String get planning_featureNote_linkTitle => 'I link si aprono qui';

  @override
  String get planning_featureNote_linkBody => 'Un link mostra un\'anteprima, e i link di YouTube si riproducono proprio qui, e puoi cambiarlo con Modifica il link nel menu del blocco.';

  @override
  String get planning_featureNote_photoTitle => 'Le tue foto';

  @override
  String get planning_featureNote_photoBody => 'Puoi aggiungere fino a 10 foto, e i dati sulla posizione vengono rimossi prima del salvataggio. Scorri la pila per sfogliare e tocca una foto per aprirla.';

  @override
  String get planning_featureNote_dateTitle => 'Sul tuo calendario';

  @override
  String get planning_featureNote_dateBody => 'Una data che imposti qui compare sul calendario condiviso, con un conto alla rovescia sotto, e puoi scegliere un singolo giorno oppure un inizio e una fine.';

  @override
  String get planning_featureNote_textTitle => 'Scrivi a modo tuo';

  @override
  String get planning_featureNote_textBody => 'Tocca il testo e usa Home per titoli, colori ed elenchi, e Inserisci aggiunge una checklist, una data e altro dove si trova il cursore.';

  @override
  String get planning_eventType_wedding => 'Matrimonio';

  @override
  String get planning_eventWhen_wedding => 'Quando è il matrimonio?';

  @override
  String get planning_eventType_birthday => 'Compleanno';

  @override
  String get planning_eventWhen_birthday => 'Quando è il compleanno?';

  @override
  String get planning_eventType_anniversary => 'Anniversario';

  @override
  String get planning_eventWhen_anniversary => 'Quando è l\'anniversario?';

  @override
  String get planning_eventType_engagement => 'Fidanzamento';

  @override
  String get planning_eventWhen_engagement => 'Quando è il fidanzamento?';

  @override
  String get planning_eventType_babyShower => 'Baby shower';

  @override
  String get planning_eventWhen_babyShower => 'Quando è la baby shower?';

  @override
  String get planning_eventType_graduation => 'Laurea';

  @override
  String get planning_eventWhen_graduation => 'Quando è la laurea?';

  @override
  String get planning_eventType_party => 'Festa';

  @override
  String get planning_eventWhen_party => 'Quando è la festa?';

  @override
  String get planning_eventType_other => 'Qualcos\'altro';

  @override
  String get planning_eventWhen_other => 'Quando è il giorno?';

  @override
  String get planning_starter_goalPrompt => 'Verso che cosa lavorate?';

  @override
  String get planning_starter_datesPrompt => 'Conoscete già le date?';

  @override
  String get planning_starter_eventPrompt => 'Che cosa festeggiate?';

  @override
  String get planning_starter_dateNightPrompt => 'Quando è l\'appuntamento?';

  @override
  String get planning_starter_dateNightLabel => 'L\'appuntamento';

  @override
  String get planning_starter_babyPrompt => 'Qual è la data presunta del parto?';

  @override
  String get planning_starter_babyLabel => 'Data presunta del parto';

  @override
  String get planning_starter_dietPrompt => 'Quante volte a settimana volete cucinare a casa?';

  @override
  String get planning_starter_groceriesPrompt => 'Qual è il vostro budget per la spesa?';

  @override
  String get planning_starter_wishlistPrompt => 'Qual è il vostro budget per i regali?';

  @override
  String get planning_starter_homeBillsPrompt => 'Qual è il vostro budget mensile?';

  @override
  String get planning_titleHint_trips => 'Lisbona a maggio';

  @override
  String get planning_titleHint_events => 'Il 30º compleanno di Marco';

  @override
  String get planning_titleHint_dateNights => 'Picnic al lago';

  @override
  String get planning_titleHint_goals => 'Correre 10 km entro giugno';

  @override
  String get planning_titleHint_groceries => 'La spesa della settimana';

  @override
  String get planning_titleHint_homeBills => 'Bollette di settembre';

  @override
  String get planning_titleHint_baby => 'In attesa del bebè';

  @override
  String get planning_titleHint_family => 'Questo trimestre scolastico';

  @override
  String get planning_titleHint_wedding => 'Il giorno del nostro matrimonio';

  @override
  String get planning_titleHint_wishlist => 'Cose che ameremmo per Natale';

  @override
  String get planning_titleHint_diet => 'Mangiare bene questo mese';

  @override
  String get planning_titleHint_everyday => 'Commissioni del sabato';

  @override
  String get planning_titleHint_nextVisit => 'La vostra visita a marzo';

  @override
  String get planning_titleHint_notes => 'Idee per il soggiorno';

  @override
  String get planning_titleHint_todos => 'Questo weekend';

  @override
  String get planning_titleHint_default => 'Il nostro prossimo piano';

  @override
  String get planning_inlineTextGone => 'Il tuo partner ha rimosso questo blocco.';

  @override
  String planning_budgetSourceGroceries(String title) {
    return '$title (stima)';
  }

  @override
  String planning_budgetSourceTable(String title) {
    return '$title (tabella)';
  }

  @override
  String planning_budgetSourceWishlist(String title) {
    return '$title (i vostri regali)';
  }

  @override
  String get planning_budgetShoppingList => 'Lista della spesa';

  @override
  String get planning_budgetWishlist => 'Lista dei desideri';

  @override
  String planning_budgetSubGroceries(String title) {
    return '$title - totale stimato';
  }

  @override
  String get planning_budgetSubTable => 'Tabella - tutte le sue colonne di denaro';

  @override
  String planning_budgetSubWishlist(String title) {
    return '$title - i vostri regali e le vostre idee';
  }

  @override
  String get planning_budgetPartnerChanged => 'Il tuo partner ha appena modificato il budget. Mostriamo il suo.';

  @override
  String get planning_budgetWhatItCounts => 'Che cosa conteggia';

  @override
  String get planning_budgetAllExpenses => 'Tutte le spese';

  @override
  String get planning_budgetAllExpensesHint => 'Ogni spesa di questo piano';

  @override
  String planning_budgetNoneEstimated(String amount) {
    return 'Nessun budget impostato. Totale stimato: $amount';
  }

  @override
  String planning_budgetNoneSpent(String amount) {
    return 'Nessun budget impostato. Speso finora: $amount';
  }

  @override
  String planning_budgetOver(String amount) {
    return '$amount oltre il budget';
  }

  @override
  String planning_budgetLeft(String amount) {
    return '$amount rimasti';
  }

  @override
  String planning_budgetOf(String amount) {
    return 'su $amount';
  }

  @override
  String planning_budgetEstimatedAmount(String amount) {
    return '$amount stimati';
  }

  @override
  String planning_budgetSpentAmount(String amount) {
    return '$amount spesi';
  }

  @override
  String planning_budgetAlsoEstimated(String amounts) {
    return 'Stimati anche $amounts (non conteggiati)';
  }

  @override
  String planning_budgetAlsoSpent(String amounts) {
    return 'Spesi anche $amounts (non conteggiati)';
  }

  @override
  String planning_budgetCounts(String source) {
    return 'Conteggia: $source';
  }

  @override
  String get planning_budgetSet => 'Imposta il budget';

  @override
  String get planning_budgetBreakdownEmpty => 'Aggiungi almeno due importi per vedere la ripartizione.';

  @override
  String get planning_budgetTabBreakdown => 'Ripartizione';

  @override
  String planning_budgetOnlyCurrency(String currency, String left) {
    return 'Verranno conteggiati solo gli importi in $currency. $left no.';
  }

  @override
  String planning_budgetAmountsJoin(String first, String second) {
    return '$first e $second';
  }

  @override
  String get planning_budgetEnterAmount => 'Inserisci un importo come 500';

  @override
  String planning_checklistRemoved(String item) {
    return '$item rimosso';
  }

  @override
  String get planning_checklistImportant => 'Importante';

  @override
  String planning_checklistAssignedTo(String name) {
    return 'Assegnato a $name';
  }

  @override
  String planning_checklistSemDone(String item) {
    return '$item, fatto';
  }

  @override
  String planning_checklistSemNotDone(String item) {
    return '$item, non fatto';
  }

  @override
  String planning_checklistSemPriceDone(String item, String price) {
    return '$item, $price, fatto';
  }

  @override
  String planning_checklistSemPriceNotDone(String item, String price) {
    return '$item, $price, non fatto';
  }

  @override
  String get planning_checklistMoveUp => 'Sposta su';

  @override
  String get planning_checklistMoveDown => 'Sposta giù';

  @override
  String get planning_checklistReorder => 'Riordina';

  @override
  String planning_checklistDue(String date) {
    return 'Scade il $date';
  }

  @override
  String get planning_checklistYourPartner => 'Il tuo partner';

  @override
  String planning_checklistOfflineNotTold(String name) {
    return 'Sei offline, quindi $name non è stato avvisato.';
  }

  @override
  String get planning_checklistAtTheShopButton => 'Sono al negozio';

  @override
  String get planning_checklistYouAtShop => 'Sei al negozio';

  @override
  String planning_checklistPartnerAtShop(String name) {
    return '$name è al negozio';
  }

  @override
  String planning_checklistShopSince(String time) {
    return 'dalle $time';
  }

  @override
  String get planning_checklistOpenShop => 'Apri la vista negozio';

  @override
  String get planning_checklistShoppingList => 'Lista della spesa';

  @override
  String get planning_checklistEstimatedTotal => 'Totale stimato';

  @override
  String planning_checklistStillToBuy(int count) {
    return '$count ancora da comprare';
  }

  @override
  String planning_checklistWithoutPrice(int count) {
    return '$count senza prezzo';
  }

  @override
  String get planning_checklistBoughtBefore => 'Comprato prima';

  @override
  String planning_checklistAddAgainSem(String item) {
    return 'Aggiungi di nuovo $item';
  }

  @override
  String get planning_checklistAddAgain => 'Aggiungi di nuovo';

  @override
  String get planning_checklistShowAll => 'Mostra tutti';

  @override
  String get planning_checklistAddItem => 'Aggiungi un elemento';

  @override
  String get planning_checklistDefaultTitle => 'Checklist';

  @override
  String planning_checklistDoneCount(int count) {
    return '$count fatti';
  }

  @override
  String get planning_contactsEmpty => 'Tieni qui le persone che servono a questo piano, come il catering o l\'hotel, così uno di voi può chiamarle con un tocco.';

  @override
  String planning_contactsRemoved(String name) {
    return '$name rimosso';
  }

  @override
  String get planning_contactsRemoveFromPlan => 'Rimuovi da questo piano';

  @override
  String get planning_contactsOpenHint => 'Apre le azioni possibili con questo contatto';

  @override
  String planning_contactsText(String name) {
    return 'Scrivi un messaggio a $name';
  }

  @override
  String get planning_linkAdd => 'Aggiungi un link';

  @override
  String get planning_linkPlayVideo => 'Riproduci il video';

  @override
  String get planning_linkOpenYoutube => 'Apri in YouTube';

  @override
  String planning_pickListBothLoveName(String name) {
    return 'Vi piace molto $name a entrambi';
  }

  @override
  String get planning_pickListBothLiked => 'Vi piace a entrambi';

  @override
  String get planning_pickListAlreadyOnList => 'È già nell\'elenco.';

  @override
  String planning_pickListAddedToIdeas(String title) {
    return '$title aggiunto alle tue idee';
  }

  @override
  String planning_pickListRemoved(String item) {
    return '$item rimosso';
  }

  @override
  String planning_pickListAddedBy(String name) {
    return 'Aggiunto da $name';
  }

  @override
  String get planning_pickListAddedByYou => 'Aggiunto da te';

  @override
  String get planning_pickListPartnerChanged => 'Il tuo partner ha appena modificato questo elemento. Mostriamo il suo.';

  @override
  String get planning_pickListLovedPrivate => 'Amato, solo tu lo vedi';

  @override
  String get planning_pickListLikedPrivate => 'Piaciuto, solo tu lo vedi';

  @override
  String planning_pickListLoveName(String name) {
    return 'Metti un cuore a $name';
  }

  @override
  String planning_pickListLikeIdea(String idea) {
    return 'Metti \"Mi piace\" a $idea';
  }

  @override
  String get planning_pickListNew => 'Nuovo';

  @override
  String get planning_pickListDefaultTitleNames => 'Nomi che ci piacciono';

  @override
  String get planning_pickListDefaultTitleIdeas => 'Idee';

  @override
  String get planning_pickListLoadingList => 'Caricamento dell\'elenco';

  @override
  String get planning_pickListAddNameLabel => 'Aggiungi un nome';

  @override
  String get planning_pickListAddIdeaLabel => 'Aggiungi un\'idea';

  @override
  String get planning_pickListAddNameTooltip => 'Aggiungi un nome';

  @override
  String get planning_pickListAddIdeaTooltip => 'Aggiungi un\'idea';

  @override
  String get planning_pickListTemplateNoteNames => 'I cuori si aggiungono in ogni piano, non nel modello.';

  @override
  String get planning_pickListTemplateNoteIdeas => 'I \"Mi piace\" si aggiungono in ogni piano, non nel modello.';

  @override
  String get planning_pickListPrivacyNames => 'I tuoi cuori sono privati. Un nome compare qui come amato solo quando gli date un cuore entrambi.';

  @override
  String get planning_pickListPrivacyIdeas => 'I tuoi \"Mi piace\" sono privati. Un\'idea compare come gradita solo quando piace a entrambi.';

  @override
  String get planning_pickListOnlyMyHearts => 'Solo i miei cuori';

  @override
  String get planning_pickListOnlyMyLikes => 'Solo i miei \"Mi piace\"';

  @override
  String get planning_pickListSearchNames => 'Cerca nomi';

  @override
  String get planning_pickListSearchIdeas => 'Cerca idee';

  @override
  String planning_pickListSearchCountNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nomi',
      one: '$count nome',
    );
    return '$_temp0';
  }

  @override
  String planning_pickListSearchCountIdeas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count idee',
      one: '$count idea',
    );
    return '$_temp0';
  }

  @override
  String get planning_pickListWriteSomething => 'Scrivi qualcosa';

  @override
  String get planning_pickListSheetNameTitle => 'Nome';

  @override
  String get planning_pickListSheetIdea => 'Idea';

  @override
  String get planning_pickListSheetNote => 'Nota';

  @override
  String get planning_pickListSheetNoteHintNames => 'Che cosa significa, chi onora…';

  @override
  String get planning_pickListSheetNoteHintIdeas => 'Qualcosa da ricordare';

  @override
  String get planning_pickListSheetLink => 'Link (facoltativo)';

  @override
  String get planning_pickListSheetLinkHint => 'instagram.com/p/…';

  @override
  String get planning_pickListSheetDelete => 'Elimina';

  @override
  String get planning_pickListSheetPlanDate => 'Pianifica questo appuntamento';

  @override
  String get planning_pickListNoteOpensHearts => 'Apre la spiegazione di come funzionano i cuori';

  @override
  String get planning_noteWritePlaceholder => 'Scrivi qualcosa…';

  @override
  String get planning_noteTooLong => 'Il testo è troppo lungo per essere salvato. Dividilo in due blocchi.';

  @override
  String get planning_noteFormattingRemoved => 'Una parte della formattazione non è supportata qui ed è stata rimossa.';

  @override
  String get planning_noteCopied => 'Il tuo testo è stato copiato.';

  @override
  String get planning_tripCoverNone => 'Ancora nessuna foto di copertina. Usa la fotocamera per aggiungerne una.';

  @override
  String get planning_tripCoverOne => 'Foto di copertina. Tocca due volte per aprirla.';

  @override
  String planning_tripCoverMany(int index, int total) {
    return 'Foto di copertina $index di $total. Scorri per vederne altre. Tocca due volte per aprirla.';
  }

  @override
  String get planning_tripCoverSeeOnMap => 'Vedi sulla mappa';

  @override
  String get planning_tripCoverEdit => 'Modifica la copertina';

  @override
  String get planning_tripCoverAddPhotos => 'Aggiungi foto';

  @override
  String get planning_tripCoverAddFromLink => 'Aggiungi da un link';

  @override
  String get planning_tripCoverRemove => 'Rimuovi questa foto';

  @override
  String get planning_wishlistGiveTitle => 'Segnare come regalato?';

  @override
  String planning_wishlistGiveMessage(String partner) {
    return '$partner lo vedrà come ricevuto.';
  }

  @override
  String get planning_wishlistGiveConfirm => 'Segna come regalato';

  @override
  String get planning_wishlistRemoveWishTitle => 'Rimuovere questo desiderio?';

  @override
  String planning_wishlistRemoveWishMessage(String wish) {
    return '\"$wish\" verrà rimosso dalla lista.';
  }

  @override
  String get planning_wishlistRemove => 'Rimuovi';

  @override
  String get planning_wishlistRemoveIdeaTitle => 'Rimuovere questa idea?';

  @override
  String planning_wishlistRemoveIdeaMessage(String idea) {
    return '\"$idea\" verrà rimossa dalle tue idee.';
  }

  @override
  String get planning_wishlistYourPartner => 'Il tuo partner';

  @override
  String get planning_wishlistTitle => 'Lista dei desideri';

  @override
  String get planning_wishlistTemplateNote => 'I desideri si aggiungono in ogni piano, non nel modello.';

  @override
  String get planning_wishlistOptions => 'Opzioni del desiderio';

  @override
  String get planning_wishlistEdit => 'Modifica';

  @override
  String get planning_wishlistNotYet => 'Non ancora';

  @override
  String planning_wishlistNoticeGot(String who, String wish) {
    return '$who ha preso \'$wish\': non serve prenderlo.';
  }

  @override
  String planning_wishlistNoticeRemoved(String who, String wish) {
    return '$who ha rimosso \'$wish\': è nelle tue Idee per $who.';
  }

  @override
  String get planning_wishlistSectionOurs => 'Nostri: da sistemare';

  @override
  String get planning_wishlistGotIt => 'Preso';

  @override
  String get planning_wishlistGiven => 'Regalato';

  @override
  String get planning_wishlistWeGotIt => 'Lo abbiamo preso';

  @override
  String get planning_wishlistMoveToMine => 'Sposta tra i miei desideri';

  @override
  String planning_wishlistMoveToPartner(String partner) {
    return 'Sposta tra i desideri di $partner';
  }

  @override
  String get planning_wishlistSectionMine => 'I miei desideri';

  @override
  String get planning_wishlistReceived => 'Ricevuto';

  @override
  String get planning_wishlistIGotIt => 'Ce l\'ho';

  @override
  String get planning_wishlistAddWish => 'Aggiungi un desiderio';

  @override
  String planning_wishlistSectionPartner(String partner) {
    return 'I desideri di $partner';
  }

  @override
  String planning_wishlistPartnerGotThis(String partner) {
    return '$partner l\'ha preso';
  }

  @override
  String get planning_wishlistYouGave => 'L\'hai regalato tu';

  @override
  String get planning_wishlistGivenByPartner => 'Regalato';

  @override
  String get planning_wishlistYoureGetting => 'Lo prendi tu';

  @override
  String get planning_wishlistIllGet => 'Lo prendo io';

  @override
  String get planning_wishlistGiftOptions => 'Opzioni del regalo';

  @override
  String get planning_wishlistNotGetting => 'Alla fine non lo prendo';

  @override
  String planning_wishlistIdeasTitle(String partner) {
    return 'Idee per $partner';
  }

  @override
  String get planning_wishlistIdeasPrivate => 'Solo tu puoi vederle.';

  @override
  String get planning_wishlistIdeaOptions => 'Opzioni dell\'idea';

  @override
  String get planning_wishlistAddIdea => 'Aggiungi un\'idea';

  @override
  String planning_wishlistGiftsTotal(String partner, String amount) {
    return 'I tuoi regali per $partner: $amount';
  }

  @override
  String get planning_wishlistDismiss => 'Chiudi';

  @override
  String get planning_wishlistMostWanted => 'Il più desiderato';

  @override
  String get planning_wishEditorAddWish => 'Aggiungi un desiderio';

  @override
  String get planning_wishEditorEditWish => 'Modifica il desiderio';

  @override
  String get planning_wishEditorChanged => 'Questo desiderio è appena cambiato. Mostriamo la versione più recente.';

  @override
  String planning_wishEditorAddIdea(String partner) {
    return 'Aggiungi un\'idea per $partner';
  }

  @override
  String get planning_wishEditorEditIdea => 'Modifica l\'idea';

  @override
  String get planning_wishEditorNameError => 'Dai un nome al desiderio';

  @override
  String get planning_wishEditorPriceError => 'Inserisci un prezzo come 12,50';

  @override
  String get planning_wishEditorSave => 'Salva';

  @override
  String get planning_wishEditorName => 'Nome';

  @override
  String get planning_wishEditorNameHint => 'Cuffie, un weekend fuori…';

  @override
  String get planning_wishEditorLink => 'Link (facoltativo)';

  @override
  String get planning_wishEditorLinkHint => 'negozio.example/articolo';

  @override
  String get planning_wishEditorPrice => 'Prezzo (facoltativo)';

  @override
  String get planning_wishEditorNotes => 'Taglia, colore o note';

  @override
  String get planning_wishEditorNotesHint => 'M, blu';

  @override
  String get planning_wishEditorMostWanted => 'Il più desiderato';

  @override
  String get planning_photoVideoUnreadable => 'Non è stato possibile leggere quel video. Provane un altro.';

  @override
  String get planning_photoVideoTooBig => 'Quel video è troppo grande. Provane uno più breve.';

  @override
  String get planning_photoVideoTooLong => 'I video possono durare fino a 3 minuti. Accorcialo un po\'.';

  @override
  String get planning_photoVideoTypeUnsupported => 'Quel tipo di video non si può usare. Provane un altro.';

  @override
  String get planning_photoVideoUnusable => 'Non è stato possibile usare quel video. Provane un altro.';

  @override
  String get planning_photoRejectedOne => 'Non è stato possibile usare una foto. Prova con JPEG o PNG.';

  @override
  String planning_photoRejectedMany(int count) {
    return 'Non è stato possibile usare $count foto. Prova con JPEG o PNG.';
  }

  @override
  String get planning_photoLinkTitle => 'Aggiungi da un link';

  @override
  String get planning_photoLinkLabel => 'Indirizzo web';

  @override
  String get planning_photoLinkHint => 'Un pin di Pinterest, una pagina o un\'immagine';

  @override
  String get planning_photoRemoveVideoTitle => 'Rimuovere questo video?';

  @override
  String get planning_photoRemovePhotoTitle => 'Rimuovere questa foto?';

  @override
  String get planning_photoRemoveMessage => 'Viene rimossa per entrambi.';

  @override
  String get planning_photoRemoveConfirm => 'Rimuovi';

  @override
  String get planning_photoBlockTitle => 'Foto';

  @override
  String planning_photoSemMany(String media) {
    return '$media. Scorri per sfogliare. Tocca due volte per aprire.';
  }

  @override
  String planning_photoSemOne(String media) {
    return '$media. Tocca due volte per aprire.';
  }

  @override
  String planning_photoAddingProgress(int n, int total) {
    return 'Aggiunta di $n su $total';
  }

  @override
  String get planning_photoAddingVideo => 'Aggiunta del video…';

  @override
  String get planning_photoGettingPicture => 'Recupero dell\'immagine…';

  @override
  String get planning_photoAddPhotos => 'Aggiungi foto';

  @override
  String get planning_photoAddVideo => 'Aggiungi un video';

  @override
  String planning_photoViewerCount(int current, int total) {
    return '$current di $total';
  }

  @override
  String get planning_photoRemoveVideoTip => 'Rimuovi il video';

  @override
  String get planning_photoRemovePhotoTip => 'Rimuovi la foto';

  @override
  String planning_photoCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto',
      one: '$count foto',
    );
    return '$_temp0';
  }

  @override
  String planning_photoCountVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count video',
      one: '$count video',
    );
    return '$_temp0';
  }

  @override
  String planning_photoCountBoth(String photos, String videos) {
    return '$photos e $videos';
  }

  @override
  String get planning_photoLinkLimit => 'Qui entrano fino a 10 foto. Rimuovine una per aggiungerne un\'altra.';

  @override
  String get planning_photoLinkRateLimited => 'Troppi link tutti insieme. Riprova tra un minuto.';

  @override
  String get planning_photoLinkTooBig => 'Quell\'immagine è troppo grande. Provane una più piccola.';

  @override
  String get planning_photoLinkBlockRemoved => 'Questo blocco foto è stato rimosso.';

  @override
  String get planning_photoLinkStillWorking => 'Ci stiamo ancora lavorando. Comparirà qui se va a buon fine.';

  @override
  String get planning_photoLinkNoImage => 'Non abbiamo trovato un\'immagine a quel link. Prova con l\'indirizzo dell\'immagine stessa.';

  @override
  String get planning_photoLinkFailed => 'Non è stato possibile aggiungere quella foto adesso. Riprova tra poco.';

  @override
  String get planning_dateIdeaSection_outdoors => 'All\'aperto e natura';

  @override
  String get planning_dateIdeaSection_active => 'Attività e sport';

  @override
  String get planning_dateIdeaSection_games => 'Giochi e divertimento';

  @override
  String get planning_dateIdeaSection_home => 'Comodi a casa';

  @override
  String get planning_dateIdeaSection_creative => 'Creatività';

  @override
  String get planning_dateIdeaSection_food => 'Cibo e bevande';

  @override
  String get planning_dateIdeaSection_culture => 'Cultura e apprendimento';

  @override
  String get planning_dateIdeaSection_relax => 'Relax e coccole';

  @override
  String get planning_dateIdeaSection_adventure => 'Avventure e uscite';

  @override
  String get planning_dateIdeaFilter_free => 'Gratis';

  @override
  String get planning_dateIdeaFilter_atHome => 'A casa';

  @override
  String get planning_dateIdeaFilter_daytime => 'Di giorno';

  @override
  String get planning_dateIdeaFilter_evening => 'Di sera';

  @override
  String get planning_dateIdeaFilter_rainyDay => 'Giorno di pioggia';

  @override
  String get planning_recentLoadingMore => 'Caricamento di altri';

  @override
  String get planning_shopNew => 'Nuovo';

  @override
  String get planning_shopLoadingList => 'Caricamento della lista';

  @override
  String get planning_shopTitleFallback => 'Lista della spesa';

  @override
  String get planning_shopAllTicked => 'Tutto spuntato.';

  @override
  String get planning_shopAddItem => 'Aggiungi un elemento';

  @override
  String get planning_shopAddItemHint => 'Latte';

  @override
  String planning_shopEstimatedTotal(String amount) {
    return 'Totale stimato $amount';
  }

  @override
  String get planning_shopDone => 'Spesa finita';

  @override
  String get planning_shopNothingLogged => 'Non è stato registrato niente. Riprova.';

  @override
  String planning_shopLogged(String amount, String plan) {
    return 'Registrati $amount in $plan';
  }

  @override
  String get planning_shopThisPlan => 'questo piano';

  @override
  String get planning_shopOffline => 'Sei offline. La spesa resta aperta finché non torni online.';
}
