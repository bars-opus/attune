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
