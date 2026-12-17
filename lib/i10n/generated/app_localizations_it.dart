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
  String get games_platform_play => 'Play';

  @override
  String get games_platform_join => 'Join';

  @override
  String get games_platform_yourTurn => 'Your turn';

  @override
  String get games_platform_playAgain => 'Play again';

  @override
  String get games_platform_comingSoon => 'Coming soon';

  @override
  String get games_platform_waitingForPartner => 'Waiting for your partner';

  @override
  String get games_platform_remind => 'Send a reminder';

  @override
  String get games_platform_openGame => 'Open game';

  @override
  String get games_platform_games => 'Games';

  @override
  String get games_platform_notAvailable => 'This game is not available.';

  @override
  String get games_platform_couldNotStart => 'The game could not start. Try again.';

  @override
  String get games_platform_needsRelationship => 'This game unlocks when a relationship is active.';

  @override
  String get games_platform_notPlayedYet => 'Not played yet';

  @override
  String get games_platform_moreGames => 'More games';

  @override
  String get games_platform_continueTitle => 'Continue';

  @override
  String get games_platform_continuePlaying => 'Continue playing';

  @override
  String get games_platform_previouslyPlayed => 'Previously played';

  @override
  String get games_platform_playTogether => 'Play together';

  @override
  String get games_platform_back => 'Back';

  @override
  String get games_platform_settings => 'Settings';

  @override
  String get games_platform_howToPlay => 'How to play';

  @override
  String get games_platform_close => 'Close';

  @override
  String get games_platform_general => 'General';

  @override
  String get games_platform_support => 'Support';

  @override
  String get games_platform_soundEffects => 'Sound effects';

  @override
  String get games_platform_soundEffectsHint => 'Taps, reveals and wins';

  @override
  String get games_platform_music => 'Music';

  @override
  String get games_platform_musicHint => 'A soft tune while you play';

  @override
  String get games_platform_haptics => 'Vibration';

  @override
  String get games_platform_hapticsHint => 'A small tap you can feel';

  @override
  String get games_platform_reportProblem => 'Report a problem';

  @override
  String get games_platform_leaveGame => 'Leave game';

  @override
  String get games_platform_stay => 'Stay';

  @override
  String get games_platform_next => 'Next';

  @override
  String get games_platform_skip => 'Skip';

  @override
  String get games_platform_gotIt => 'Got it';

  @override
  String get games_platform_backToGames => 'Back to games';

  @override
  String get games_platform_somethingWentWrong => 'Something went wrong.';

  @override
  String get games_platform_tryAgain => 'Try again';

  @override
  String get games_platform_signInToContinue => 'Please sign in to continue.';

  @override
  String get games_platform_notThrough => 'That did not go through. Try again.';

  @override
  String get games_platform_working => 'Working';

  @override
  String games_platform_waitingFor(String name) {
    return 'Waiting for $name';
  }

  @override
  String games_platform_entryNumber(int number, String title) {
    return '$number. $title';
  }

  @override
  String games_platform_roundOf(int round, int total) {
    return 'Round $round of $total';
  }

  @override
  String games_platform_lastPlayedOn(String date) {
    return 'Last played $date';
  }

  @override
  String games_platform_playWith(String name) {
    return 'Play with $name';
  }

  @override
  String games_platform_comingSoonNamed(String title) {
    return '$title, coming soon';
  }

  @override
  String games_platform_playedTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Played $n times',
      one: 'Played once',
    );
    return '$_temp0';
  }

  @override
  String get games_platform_partnerLabel => 'your partner';

  @override
  String get games_platform_partnerLabelStart => 'Your partner';

  @override
  String get games_platform_name_thisOrThat => 'This or That';

  @override
  String get games_platform_name_truthOrDare => 'Truth or Dare';

  @override
  String get games_platform_name_thirtySix => '36 Questions';

  @override
  String get games_platform_name_mirror => 'Mirror';

  @override
  String get games_platform_name_slidingScale => 'Sliding Scale';

  @override
  String get games_platform_name_scenario => 'Scenario';

  @override
  String get games_platform_name_loveMap => 'Love Map';

  @override
  String get games_platform_name_paintBall => 'Paint Ball';

  @override
  String get games_platform_name_snakes => 'Snakes and Ladders';

  @override
  String get games_platform_name_chess => 'Chess';

  @override
  String get games_platform_name_pool => 'Pool';

  @override
  String get games_platform_name_wordHunt => 'Word Hunt';

  @override
  String get games_platform_name_neverHaveIEver => 'Never Have I Ever';

  @override
  String get games_platform_tagline_thisOrThat => 'Quick choices, shared reveals';

  @override
  String get games_platform_tagline_truthOrDare => 'Playful prompts for two';

  @override
  String get games_platform_tagline_thirtySix => 'A slow, guided way to feel closer';

  @override
  String get games_platform_tagline_wordHunt => 'One hidden word. Find it your own way.';

  @override
  String get games_platform_tagline_snakes => 'No questions, just a die';

  @override
  String get games_platform_tagline_chess => 'The old game of kings, a move whenever you have a minute';

  @override
  String get games_platform_tagline_pool => '8-ball, one shot at a time';

  @override
  String get games_platform_tagline_mirror => 'How well do you read each other right now?';

  @override
  String get games_platform_tagline_slidingScale => 'Where you each land on what matters';

  @override
  String get games_platform_tagline_scenario => 'What you would each do, and why';

  @override
  String get games_platform_tagline_loveMap => 'Their inner world, a few prompts at a time';

  @override
  String get games_platform_tagline_paintBall => 'Turn-based color battle';

  @override
  String get games_platform_tagline_neverHaveIEver => 'Light confessions and laughs';

  @override
  String get games_platform_collection_arcade => 'Arcade';

  @override
  String get games_platform_collection_quickPlay => 'Quick play';

  @override
  String get games_platform_collection_funAndPlayful => 'Fun and playful';

  @override
  String get games_platform_collection_goDeeper => 'Go deeper';

  @override
  String games_platform_plusFeature(String label) {
    return '$label, Plus feature';
  }

  @override
  String games_platform_titleAndTagline(String title, String tagline) {
    return '$title, $tagline';
  }

  @override
  String games_platform_titleAndStatus(String title, String status) {
    return '$title, $status';
  }

  @override
  String games_platform_listAnd(String start, String last) {
    return '$start and $last';
  }

  @override
  String get games_platform_listComma => ', ';

  @override
  String get games_platform_cardLetsPlay => 'Let\'s play!';

  @override
  String get games_platform_cardRevealReady => 'Reveal ready';

  @override
  String get games_platform_cardFinished => 'Finished';

  @override
  String get games_platform_cardYouWon => 'You won!';

  @override
  String get games_platform_cardYouLost => 'You lost';

  @override
  String get games_platform_cardEnded => 'Ended';

  @override
  String games_platform_cardYourTurnCount(int answered, int total) {
    return 'Your turn · $answered of $total';
  }

  @override
  String get games_platform_cardTapToPlay => 'Tap to play';

  @override
  String get games_platform_cardYourMove => 'Your move';

  @override
  String games_platform_cardTheirMove(String name) {
    return '$name\'s move';
  }

  @override
  String get games_platform_cardInProgress => 'In progress';

  @override
  String games_platform_cardAnswersToRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n answers to read',
      one: '1 answer to read',
    );
    return '$_temp0';
  }

  @override
  String get games_platform_cardGone => 'No longer available';

  @override
  String get games_platform_cardUnavailable => 'Not available';

  @override
  String get games_platform_cardGame => 'Game';

  @override
  String get games_platform_cardCouldNotLoad => 'Couldn\'t load right now';

  @override
  String games_platform_cardSemantics(String title, String label) {
    return '$title. $label';
  }

  @override
  String get games_platform_backToChat => 'Back to chat';

  @override
  String get games_platform_inviteSubtitle => 'Invite them to play';

  @override
  String get games_platform_removeInvite => 'Remove game invitation';

  @override
  String get games_platform_inviteCouldNotSend => 'Could not send. Check your connection.';

  @override
  String get games_platform_invitePlus => 'Starting a new 36 Questions journey is part of Plus. See Settings > Plan.';

  @override
  String get games_chess_side_white => 'White';

  @override
  String get games_chess_side_black => 'Black';

  @override
  String get games_chess_kind_pawn => 'pawn';

  @override
  String get games_chess_kind_knight => 'knight';

  @override
  String get games_chess_kind_bishop => 'bishop';

  @override
  String get games_chess_kind_rook => 'rook';

  @override
  String get games_chess_kind_queen => 'queen';

  @override
  String get games_chess_kind_king => 'king';

  @override
  String get games_chess_pieceTitle_pawn => 'Pawn';

  @override
  String get games_chess_pieceTitle_knight => 'Knight';

  @override
  String get games_chess_pieceTitle_bishop => 'Bishop';

  @override
  String get games_chess_pieceTitle_rook => 'Rook';

  @override
  String get games_chess_pieceTitle_queen => 'Queen';

  @override
  String get games_chess_pieceTitle_king => 'King';

  @override
  String games_chess_squareMoveTo(String piece, String square) {
    return 'Move $piece to $square';
  }

  @override
  String games_chess_squareMoveToCapture(String piece, String square, String taken) {
    return 'Move $piece to $square and capture the $taken';
  }

  @override
  String games_chess_squareEmpty(String square) {
    return '$square, empty';
  }

  @override
  String games_chess_squareOccupied(String side, String piece, String square, String state) {
    String _temp0 = intl.Intl.selectLogic(
      state,
      {
        'selected': ', selected',
        'inCheck': ', in check',
        'both': ', selected, in check',
        'other': '',
      },
    );
    return '$side $piece on $square$_temp0';
  }

  @override
  String get games_chess_yourMove => 'It is your move.';

  @override
  String games_chess_theirMove(String name) {
    return 'It is $name\'s move.';
  }

  @override
  String games_chess_youPlay(String side) {
    return 'You play $side.';
  }

  @override
  String games_chess_captionInvited(String name) {
    return '$name started a game';
  }

  @override
  String get games_chess_captionInvitationSent => 'Invitation sent';

  @override
  String get games_chess_seeLastGame => 'See the last game';

  @override
  String get games_chess_pastGames => 'Past games';

  @override
  String get games_chess_tooManyGames => 'That is enough new games for now. Try again in a little while.';

  @override
  String get games_chess_notFoundTitle => 'This game of chess could not be found.';

  @override
  String get games_chess_endedUnplayedTitle => 'This game of chess ended before it was played.';

  @override
  String get games_chess_endedUnplayedBody => 'Start a new one from Chess whenever you like.';

  @override
  String get games_chess_endedTitle => 'This game of chess ended before it was finished.';

  @override
  String games_chess_endedBody(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves moves',
      one: '1 move',
    );
    return 'This game ended after $_temp0, with no winner.';
  }

  @override
  String games_chess_endedBodyLapsed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves moves',
      one: '1 move',
    );
    return 'Nobody moved for 14 days, so this game ended after $_temp0, with no winner.';
  }

  @override
  String get games_chess_howToPlay1 => 'You and your partner take turns to move one piece. White moves first.';

  @override
  String get games_chess_howToPlay2 => 'Touch one of your pieces to see every square it can go to.';

  @override
  String get games_chess_howToPlay3 => 'You win by checkmate: your partner\'s king is attacked and cannot get away.';

  @override
  String get games_chess_howToPlay4 => 'There is no clock. Move whenever you have a minute, and your partner is told it is their move.';

  @override
  String get games_chess_howToPlay5 => 'Tap the round button with the cap beside your name to see how each piece moves.';

  @override
  String get games_chess_cardDraw => 'Draw';

  @override
  String get games_chess_pastGamesEmpty => 'No finished games yet.';

  @override
  String get games_chess_pastGamesFailed => 'Past games could not be loaded.';

  @override
  String get games_chess_pastDrawStalemate => 'A draw by stalemate';

  @override
  String get games_chess_pastDrawAgreed => 'A draw you agreed';

  @override
  String get games_chess_pastDrawRepetition => 'A draw when a position came up three times';

  @override
  String get games_chess_pastDraw75 => 'A draw after 75 moves each with no capture or pawn move';

  @override
  String get games_chess_pastDrawInsufficient => 'A draw with too few pieces left to win';

  @override
  String get games_chess_pastDraw => 'A draw';

  @override
  String games_chess_pastResignedThem(String name) {
    return '$name resigned';
  }

  @override
  String get games_chess_pastResignedYou => 'You resigned';

  @override
  String get games_chess_pastWonMate => 'You won by checkmate';

  @override
  String games_chess_pastLostMate(String name) {
    return '$name won by checkmate';
  }

  @override
  String games_chess_pastGameLabel(String date, String line) {
    return 'Game of $date. $line';
  }

  @override
  String get games_chess_youInCheck => 'You are in check.';

  @override
  String games_chess_theyInCheck(String name) {
    return '$name is in check.';
  }

  @override
  String get games_chess_you => 'You';

  @override
  String games_chess_takenItem(String piece) {
    return 'a $piece';
  }

  @override
  String get games_chess_takenNothing => 'nothing yet';

  @override
  String games_chess_playerRowMine(String side, String taken) {
    return 'You play $side and have taken $taken.';
  }

  @override
  String games_chess_playerRowTheirs(String name, String side, String taken) {
    return '$name plays $side and has taken $taken.';
  }

  @override
  String get games_chess_moveSent => 'Sent';

  @override
  String get games_chess_moveNotSent => 'Your move did not send. Check your connection and try again.';

  @override
  String get games_chess_moveNotAccepted => 'That move was not accepted, so nothing has changed.';

  @override
  String get games_chess_promotionTitle => 'Your pawn has reached the last row. Choose the piece it becomes.';

  @override
  String games_chess_promoteTo(String piece) {
    return 'Promote to a $piece';
  }

  @override
  String get games_chess_offerDraw => 'Offer a draw';

  @override
  String games_chess_offerDrawTitle(String name) {
    return 'Offer $name a draw?';
  }

  @override
  String get games_chess_offerDrawBody => 'If they accept, the game ends with no winner.';

  @override
  String games_chess_drawOffered(String name) {
    return 'You offered a draw. $name can accept it or keep playing.';
  }

  @override
  String games_chess_drawDeclined(String name) {
    return '$name kept playing, so the game goes on.';
  }

  @override
  String games_chess_drawOfferFrom(String name) {
    return '$name offers a draw.';
  }

  @override
  String get games_chess_acceptDraw => 'Accept the draw';

  @override
  String get games_chess_declineDraw => 'Keep playing';

  @override
  String get games_chess_drawTooSoon => 'You can offer a draw again after you have each made another move.';

  @override
  String get games_chess_drawNotSent => 'That did not send. Check your connection and try again.';

  @override
  String get games_chess_drawOfferStale => 'The board changed, so your draw offer was not sent.';

  @override
  String get games_chess_resultWordCheckmate => 'CHECKMATE';

  @override
  String get games_chess_resultWordResigned => 'RESIGNED';

  @override
  String get games_chess_resultWordStalemate => 'STALEMATE';

  @override
  String get games_chess_resultWordDraw => 'DRAW';

  @override
  String get games_chess_resultWordOver => 'OVER';

  @override
  String get games_chess_resultCheckmate => 'Checkmate.';

  @override
  String get games_chess_resultCheckmateWon => 'Checkmate. You won.';

  @override
  String games_chess_resultCheckmateLost(String name) {
    return 'Checkmate. $name won.';
  }

  @override
  String games_chess_resultResignedWon(String name) {
    return '$name resigned, so you won.';
  }

  @override
  String games_chess_resultResignedLost(String name) {
    return 'You resigned, so $name won.';
  }

  @override
  String get games_chess_resultStalemateMine => 'It is a draw by stalemate: you have no move you are allowed to make, and you are not in check.';

  @override
  String games_chess_resultStalemateTheirs(String name) {
    return 'It is a draw by stalemate: $name has no move they are allowed to make, and is not in check.';
  }

  @override
  String get games_chess_resultAgreed => 'You agreed a draw.';

  @override
  String get games_chess_resultRepetition => 'It is a draw, because the same position came up three times.';

  @override
  String get games_chess_result75 => 'It is a draw, because 75 moves each went by with no capture and no pawn move.';

  @override
  String get games_chess_resultInsufficient => 'It is a draw, because neither of you has enough pieces left to give checkmate.';

  @override
  String get games_chess_resultOver => 'This game of chess is over.';

  @override
  String games_chess_movesPlayed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves moves',
      one: '1 move',
    );
    return 'The game took $_temp0.';
  }

  @override
  String get games_chess_endGame => 'End game';

  @override
  String get games_chess_endGameTitle => 'End this game?';

  @override
  String get games_chess_endGameBody => 'You have not both made a move yet, so this game will end with no result.';

  @override
  String get games_chess_resign => 'Resign';

  @override
  String get games_chess_resignTitle => 'Resign this game?';

  @override
  String games_chess_resignBody(String name) {
    return 'If you resign, $name wins the game.';
  }

  @override
  String get games_chess_keepPlaying => 'Keep playing';

  @override
  String get games_chess_leaveFailed => 'That did not send. Check your connection and try again.';

  @override
  String get games_chess_inviteYouAreWhite => 'You play White and move first';

  @override
  String games_chess_inviteYouAreBlack(String name) {
    return '$name plays White and moves first';
  }

  @override
  String get games_chess_inviteNoClock => 'No clock';

  @override
  String get games_chess_inviteShowsMoves => 'Shows where each piece can go';

  @override
  String games_chess_inviteSentHeading(String name) {
    return 'Waiting for $name to join';
  }

  @override
  String games_chess_inviteHeading(String name) {
    return '$name wants to play chess with you';
  }

  @override
  String get games_chess_inviteNote => 'New to chess? Touch any piece and the board shows where it can go.';

  @override
  String get games_chess_inviteWaitingForYou => 'Waiting for you';

  @override
  String get games_chess_notNow => 'Not now';

  @override
  String get games_chess_cancelInvitation => 'Cancel invitation';

  @override
  String get games_chess_joinFailed => 'You could not join. Try again.';

  @override
  String get games_chess_shapePawn => 'A pawn moves one square straight ahead, or two on its first move, and it captures one square diagonally.';

  @override
  String get games_chess_shapeKnight => 'A knight moves in an L: two squares one way, then one square to the side.';

  @override
  String get games_chess_shapeBishop => 'A bishop moves diagonally, as far as the way is clear.';

  @override
  String get games_chess_shapeRook => 'A rook moves in a straight line, along a row or a column, as far as the way is clear.';

  @override
  String get games_chess_shapeQueen => 'A queen moves in a straight line or diagonally, as far as the way is clear.';

  @override
  String get games_chess_shapeKing => 'A king moves one square in any direction.';

  @override
  String get games_chess_refusalBlocked => 'Another piece is in the way, and only a knight can jump over pieces.';

  @override
  String get games_chess_refusalPawnStraightCapture => 'A pawn cannot move straight onto another piece. It captures one square diagonally.';

  @override
  String get games_chess_refusalPawnDiagonalNeedsCapture => 'A pawn moves diagonally only when it captures a piece there.';

  @override
  String get games_chess_refusalPawnDoubleStep => 'A pawn can move two squares only on its first move.';

  @override
  String get games_chess_refusalLeavesKingInCheck => 'That would leave your king in check.';

  @override
  String get games_chess_refusalKingIntoCheck => 'Your king cannot move onto a square that is attacked.';

  @override
  String get games_chess_refusalMustAnswerCheck => 'You are in check, so your move has to get your king out of it.';

  @override
  String get games_chess_refusalCastleNoRight => 'You cannot castle on that side any more, because your king has moved, or that rook has moved or been taken.';

  @override
  String get games_chess_refusalCastleOutOfCheck => 'You cannot castle while your king is in check.';

  @override
  String get games_chess_refusalCastleBlocked => 'You can castle only when the squares between your king and your rook are empty.';

  @override
  String get games_chess_refusalCastleThroughCheck => 'Your king cannot castle through or onto a square that is attacked.';

  @override
  String games_chess_nowhereInCheck(String piece) {
    return 'This $piece cannot get your king out of check.';
  }

  @override
  String games_chess_nowhereToGo(String piece) {
    return 'This $piece has nowhere to go right now.';
  }

  @override
  String games_chess_partnersPiece(String name) {
    return 'That piece is $name\'s.';
  }

  @override
  String get games_chess_showMoves => 'Show where pieces can go';

  @override
  String get games_chess_showMovesBody => 'When you touch one of your pieces, the board marks every square it can move to.';

  @override
  String get games_chess_piecesTitle => 'How the pieces move';

  @override
  String get games_chess_entryCheckTitle => 'Check';

  @override
  String get games_chess_entryCheckBody => 'Your king is attacked. Your next move has to end the attack.';

  @override
  String get games_chess_entryCheckmateTitle => 'Checkmate';

  @override
  String get games_chess_entryCheckmateBody => 'The king is attacked and no move can save it. The game is over.';

  @override
  String get games_chess_entryCastlingTitle => 'Castling';

  @override
  String get games_chess_entryCastlingBody => 'Once in a game your king can move two squares towards a rook, and the rook jumps over it. Neither may have moved, the squares between must be empty, and the king may not be in check or cross an attacked square.';

  @override
  String get games_chess_entryPassingTitle => 'Taking in passing';

  @override
  String get games_chess_entryPassingBody => 'When a pawn moves two squares and lands beside your pawn, you may take it on your very next move as if it had moved one. The board rings the empty square your pawn moves to, and the pawn beside it is taken.';

  @override
  String get games_chess_entryPromotionTitle => 'Promotion';

  @override
  String get games_chess_entryPromotionBody => 'A pawn that reaches the last row becomes a queen, a rook, a bishop or a knight. You choose.';

  @override
  String get games_chess_entryDrawsTitle => 'Draws';

  @override
  String get games_chess_entryDrawsBody => 'The game is a draw when the player to move has no move and is not in check, when the same position comes up three times, when 75 moves each pass with no capture and no pawn move, when neither side can give checkmate, or when you both agree.';

  @override
  String get games_chess_coachSideWhite => 'This is the board from your side. You play White, so you move first.';

  @override
  String games_chess_coachSideBlack(String name) {
    return 'This is the board from your side. You play Black, so $name moves first.';
  }

  @override
  String get games_chess_coachTouch => 'Touch one of your pieces to see where it can go. A dot is a free square, and a ring is a piece you can take.';

  @override
  String get games_chess_coachWhy => 'Touch a marked square to move there. If a move is not allowed, the game tells you why.';

  @override
  String get games_chess_coachHelp => 'This button shows how each piece moves, whenever you want it.';

  @override
  String get games_chess_castledKingMine => 'You castled on the king\'s side.';

  @override
  String get games_chess_castledQueenMine => 'You castled on the queen\'s side.';

  @override
  String games_chess_castledKingTheirs(String name) {
    return '$name castled on the king\'s side.';
  }

  @override
  String games_chess_castledQueenTheirs(String name) {
    return '$name castled on the queen\'s side.';
  }

  @override
  String games_chess_promoCaptureMine(String name, String captured, String square, String promotion) {
    return 'Your pawn took $name\'s $captured on $square and became a $promotion.';
  }

  @override
  String games_chess_promoCaptureTheirs(String name, String captured, String square, String promotion) {
    return '$name\'s pawn took your $captured on $square and became a $promotion.';
  }

  @override
  String games_chess_promoMine(String promotion) {
    return 'Your pawn reached the last row and became a $promotion.';
  }

  @override
  String games_chess_promoTheirs(String name, String promotion) {
    return '$name\'s pawn reached the last row and became a $promotion.';
  }

  @override
  String games_chess_passingMine(String name) {
    return 'Your pawn took $name\'s pawn in passing.';
  }

  @override
  String games_chess_passingTheirs(String name) {
    return '$name\'s pawn took your pawn in passing.';
  }

  @override
  String games_chess_tookMine(String piece, String name, String captured, String square) {
    return 'Your $piece took $name\'s $captured on $square.';
  }

  @override
  String games_chess_tookTheirs(String name, String piece, String captured, String square) {
    return '$name\'s $piece took your $captured on $square.';
  }

  @override
  String games_chess_movedMine(String piece, String square) {
    return 'You moved a $piece to $square.';
  }

  @override
  String games_chess_movedTheirs(String name, String piece, String square) {
    return '$name moved a $piece to $square.';
  }

  @override
  String get games_chess_wordsCastleKing => 'castles on the king\'s side';

  @override
  String get games_chess_wordsCastleQueen => 'castles on the queen\'s side';

  @override
  String get games_chess_wordsPassing => 'pawn takes pawn in passing';

  @override
  String games_chess_wordsMove(String piece, String square) {
    return '$piece to $square';
  }

  @override
  String games_chess_wordsMovePromo(String piece, String square, String promotion) {
    return '$piece to $square and becomes a $promotion';
  }

  @override
  String games_chess_wordsTakes(String piece, String captured, String square) {
    return '$piece takes $captured on $square';
  }

  @override
  String games_chess_wordsTakesPromo(String piece, String captured, String square, String promotion) {
    return '$piece takes $captured on $square and becomes a $promotion';
  }

  @override
  String games_chess_wordsCheck(String words) {
    return '$words, check';
  }

  @override
  String get games_chess_seeMoves => 'See the moves';

  @override
  String get games_chess_movesKey => 'Each move names the piece and the square it went to. K is the king, Q the queen, R a rook, B a bishop and N a knight, and a pawn has no letter. An x means it took a piece, + means check, # means checkmate, =Q means a pawn became a queen, and O-O means castling.';

  @override
  String get games_chess_movesTitle => 'The moves so far';

  @override
  String get games_chess_noMovesYet => 'Nobody has moved yet.';

  @override
  String get games_chess_whiteIsMine => 'You play White.';

  @override
  String games_chess_whiteIsTheirs(String name) {
    return '$name plays White.';
  }

  @override
  String games_chess_moveRowWhite(int number, String white) {
    return 'Move $number. White: $white.';
  }

  @override
  String games_chess_moveRowBoth(int number, String white, String black) {
    return 'Move $number. White: $white. Black: $black.';
  }

  @override
  String get games_chess_newestMove => 'This is the newest move.';

  @override
  String get games_pool_ballCue => 'the cue ball';

  @override
  String games_pool_ballNumbered(int id) {
    return 'the $id ball';
  }

  @override
  String get games_pool_pocket_bottomLeft => 'the bottom left pocket';

  @override
  String get games_pool_pocket_bottomRight => 'the bottom right pocket';

  @override
  String get games_pool_pocket_middleLeft => 'the middle left pocket';

  @override
  String get games_pool_pocket_middleRight => 'the middle right pocket';

  @override
  String get games_pool_pocket_topLeft => 'the top left pocket';

  @override
  String get games_pool_pocket_topRight => 'the top right pocket';

  @override
  String get games_pool_pocket_other => 'a pocket';

  @override
  String get games_pool_group_solids => 'solids';

  @override
  String get games_pool_group_stripes => 'stripes';

  @override
  String get games_pool_groupTitle_solids => 'Solids';

  @override
  String get games_pool_groupTitle_stripes => 'Stripes';

  @override
  String get games_pool_you => 'You';

  @override
  String get games_pool_yourShot => 'It\'s your shot.';

  @override
  String games_pool_theirShot(String name) {
    return 'It\'s $name\'s shot.';
  }

  @override
  String get games_pool_placeCueBall => 'You have the cue ball in hand, so place it anywhere on the table.';

  @override
  String get games_pool_placeForBreak => 'Place the cue ball behind the line, then take the break.';

  @override
  String get games_pool_placementOff => 'The cue ball has to go on the table, inside the cushions.';

  @override
  String get games_pool_placementPocket => 'The cue ball cannot go down in a pocket.';

  @override
  String get games_pool_placementBall => 'The cue ball cannot go down on top of another ball.';

  @override
  String get games_pool_placementHead => 'On the break, the cue ball has to go behind the line.';

  @override
  String get games_pool_placementOther => 'The cue ball cannot go down there.';

  @override
  String get games_pool_callThePocket => 'You are on the 8 ball, so tap the pocket you will put it in before you shoot.';

  @override
  String games_pool_calledPocket(String pocket) {
    return 'You called $pocket for the 8 ball.';
  }

  @override
  String get games_pool_refusalEightOnOpenTable => 'While the table is open, the cue ball may not touch the 8 ball first.';

  @override
  String get games_pool_refusalNotMyGroup => 'The cue ball has to touch one of your own balls first.';

  @override
  String get games_pool_refusalNotTheEight => 'You are on the 8 ball, so the cue ball has to touch it first.';

  @override
  String get games_pool_inTheWayCue => 'The cue ball is in the way.';

  @override
  String games_pool_inTheWayNumbered(int id) {
    return 'The $id ball is in the way.';
  }

  @override
  String get games_pool_cutTooThin => 'That cut is too thin to make from where the cue ball is.';

  @override
  String games_pool_shotBreakNone(String who) {
    return '$who broke, and no ball went into a pocket.';
  }

  @override
  String games_pool_shotMissed(String who) {
    return '$who missed.';
  }

  @override
  String games_pool_shotBrokePocketed(String who, String balls) {
    return '$who broke and pocketed $balls.';
  }

  @override
  String games_pool_shotPocketed(String who, String balls) {
    return '$who pocketed $balls.';
  }

  @override
  String games_pool_shotOtherOneMine(String balls, String name) {
    return '$balls is $name\'s.';
  }

  @override
  String games_pool_shotOtherManyMine(String balls, String name) {
    return '$balls are $name\'s.';
  }

  @override
  String games_pool_shotOtherOneYours(String balls) {
    return '$balls is yours.';
  }

  @override
  String games_pool_shotOtherManyYours(String balls) {
    return '$balls are yours.';
  }

  @override
  String get games_pool_foulNoContact => 'The cue ball did not touch any ball.';

  @override
  String games_pool_foulWrongEightTheirs(String name) {
    return '$name is on the 8 ball, so the cue ball has to touch it first.';
  }

  @override
  String games_pool_foulWrongGroupTheirs(String name) {
    return 'The cue ball has to touch one of $name\'s own balls first.';
  }

  @override
  String get games_pool_foulNoRail => 'After the cue ball touched a ball, no ball went into a pocket or reached a cushion.';

  @override
  String get games_pool_foulScratch => 'The cue ball went into a pocket.';

  @override
  String get games_pool_foulSoftBreak => 'On the break, a ball has to go into a pocket or four balls have to reach a cushion.';

  @override
  String get games_pool_foulOther => 'That shot was a foul.';

  @override
  String get games_pool_eightSpotted => 'The 8 ball went in on the break, so it is back on its spot.';

  @override
  String games_pool_assignedMine(String mine, String name, String theirs) {
    return 'You are $mine, and $name is $theirs.';
  }

  @override
  String games_pool_assignedTheirs(String name, String theirs, String mine) {
    return '$name is $theirs, and you are $mine.';
  }

  @override
  String games_pool_ballInHandTheirs(String name) {
    return '$name has the cue ball in hand, so they can place it anywhere.';
  }

  @override
  String get games_pool_ballInHandYours => 'You have the cue ball in hand, so you can place it anywhere.';

  @override
  String get games_pool_goAgainMine => 'You go again.';

  @override
  String games_pool_goAgainTheirs(String name) {
    return '$name goes again.';
  }

  @override
  String get games_pool_onEightMine => 'You are on the 8 ball now.';

  @override
  String games_pool_onEightTheirs(String name) {
    return '$name is on the 8 ball now.';
  }

  @override
  String get games_pool_replaySingleMine => 'This is your shot.';

  @override
  String games_pool_replaySingleTheirs(String name) {
    return 'This is $name\'s shot.';
  }

  @override
  String games_pool_replayOrdinalMine(String index, String total) {
    String _temp0 = intl.Intl.selectLogic(
      index,
      {
        '1': 'first',
        '2': 'second',
        '3': 'third',
        '4': 'fourth',
        '5': 'fifth',
        '6': 'sixth',
        '7': 'seventh',
        '8': 'eighth',
        '9': 'ninth',
        '10': 'tenth',
        '11': 'eleventh',
        '12': 'twelfth',
        'other': '${index}th',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      total,
      {
        '1': 'one',
        '2': 'two',
        '3': 'three',
        '4': 'four',
        '5': 'five',
        '6': 'six',
        '7': 'seven',
        '8': 'eight',
        '9': 'nine',
        '10': 'ten',
        '11': 'eleven',
        '12': 'twelve',
        '13': 'thirteen',
        '14': 'fourteen',
        '15': 'fifteen',
        'other': '$total',
      },
    );
    return 'This is your $_temp0 shot of $_temp1.';
  }

  @override
  String games_pool_replayOrdinalTheirs(String name, String index, String total) {
    String _temp0 = intl.Intl.selectLogic(
      index,
      {
        '1': 'first',
        '2': 'second',
        '3': 'third',
        '4': 'fourth',
        '5': 'fifth',
        '6': 'sixth',
        '7': 'seventh',
        '8': 'eighth',
        '9': 'ninth',
        '10': 'tenth',
        '11': 'eleventh',
        '12': 'twelfth',
        'other': '${index}th',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      total,
      {
        '1': 'one',
        '2': 'two',
        '3': 'three',
        '4': 'four',
        '5': 'five',
        '6': 'six',
        '7': 'seven',
        '8': 'eight',
        '9': 'nine',
        '10': 'ten',
        '11': 'eleven',
        '12': 'twelve',
        '13': 'thirteen',
        '14': 'fourteen',
        '15': 'fifteen',
        'other': '$total',
      },
    );
    return 'This is $name\'s $_temp0 shot of $_temp1.';
  }

  @override
  String get games_pool_skipLabel => 'Skip to the table as it is now';

  @override
  String get games_pool_why => 'Why?';

  @override
  String get games_pool_whyLabel => 'Why was that a foul?';

  @override
  String get games_pool_tableNotStarted => 'The game has not started yet.';

  @override
  String get games_pool_tableOver => 'The game is over.';

  @override
  String get games_pool_tableYourShotInHand => 'It\'s your shot, and you have the cue ball in hand.';

  @override
  String games_pool_tableBreak(String count) {
    String _temp0 = intl.Intl.selectLogic(
      count,
      {
        '1': 'one ball is',
        '2': 'two balls are',
        '3': 'three balls are',
        '4': 'four balls are',
        '5': 'five balls are',
        '6': 'six balls are',
        '7': 'seven balls are',
        '8': 'eight balls are',
        '9': 'nine balls are',
        '10': 'ten balls are',
        '11': 'eleven balls are',
        '12': 'twelve balls are',
        '13': 'thirteen balls are',
        '14': 'fourteen balls are',
        '15': 'fifteen balls are',
        'other': '$count balls are',
      },
    );
    return 'The balls are racked for the break, and $_temp0 on the table.';
  }

  @override
  String games_pool_tableOpen(String count) {
    String _temp0 = intl.Intl.selectLogic(
      count,
      {
        '1': 'One ball is',
        '2': 'Two balls are',
        '3': 'Three balls are',
        '4': 'Four balls are',
        '5': 'Five balls are',
        '6': 'Six balls are',
        '7': 'Seven balls are',
        '8': 'Eight balls are',
        '9': 'Nine balls are',
        '10': 'Ten balls are',
        '11': 'Eleven balls are',
        '12': 'Twelve balls are',
        '13': 'Thirteen balls are',
        '14': 'Fourteen balls are',
        '15': 'Fifteen balls are',
        'other': '$count balls are',
      },
    );
    return 'The table is open, so nobody has solids or stripes yet. $_temp0 on the table besides the cue ball.';
  }

  @override
  String get games_pool_tableNoneLeft => 'None of your balls are left, so you are on the 8 ball.';

  @override
  String games_pool_tableMyLeft(String count, String balls) {
    String _temp0 = intl.Intl.selectLogic(
      count,
      {
        '1': 'One of your ball is left',
        '2': 'Two of your balls are left',
        '3': 'Three of your balls are left',
        '4': 'Four of your balls are left',
        '5': 'Five of your balls are left',
        '6': 'Six of your balls are left',
        '7': 'Seven of your balls are left',
        'other': '$count of your balls are left',
      },
    );
    return '$_temp0: $balls.';
  }

  @override
  String games_pool_tableTheirNone(String name) {
    return '$name has none left, so they are on the 8 ball.';
  }

  @override
  String games_pool_tableTheirLeft(String name, String count) {
    String _temp0 = intl.Intl.selectLogic(
      count,
      {
        '1': 'one',
        '2': 'two',
        '3': 'three',
        '4': 'four',
        '5': 'five',
        '6': 'six',
        '7': 'seven',
        'other': '$count',
      },
    );
    return '$name has $_temp0 left.';
  }

  @override
  String get games_pool_resultEightBallWon => 'You pocketed the 8 ball in the pocket you called.';

  @override
  String games_pool_resultEightBallLost(String them, String name) {
    return '$them pocketed the 8 ball in the pocket they called, so $name wins.';
  }

  @override
  String games_pool_resultEightEarlyWon(String them) {
    return '$them pocketed the 8 ball before clearing their own balls, so you win.';
  }

  @override
  String games_pool_resultEightEarlyLost(String name) {
    return 'You pocketed the 8 ball before clearing your own balls, so $name wins.';
  }

  @override
  String games_pool_resultWrongPocketWon(String them) {
    return '$them pocketed the 8 ball in a pocket they had not called, so you win.';
  }

  @override
  String games_pool_resultWrongPocketLost(String name) {
    return 'You pocketed the 8 ball in a pocket you had not called, so $name wins.';
  }

  @override
  String games_pool_resultEightFoulWon(String them) {
    return '$them pocketed the 8 ball on a foul, so you win.';
  }

  @override
  String games_pool_resultEightFoulLost(String name) {
    return 'You pocketed the 8 ball on a foul, so $name wins.';
  }

  @override
  String games_pool_resultResignedWon(String them) {
    return '$them resigned, so you win.';
  }

  @override
  String games_pool_resultResignedLost(String name) {
    return 'You resigned, so $name wins.';
  }

  @override
  String get games_pool_resultShotLimit => 'After 200 shots with no winner, the game is a draw.';

  @override
  String get games_pool_resultWonOther => 'You won this game of pool.';

  @override
  String games_pool_resultLostOther(String them) {
    return '$them won this game of pool.';
  }

  @override
  String get games_pool_resultWordEightBall => 'EIGHT BALL';

  @override
  String get games_pool_resultWordTooEarly => 'TOO EARLY';

  @override
  String get games_pool_resultWordWrongPocket => 'WRONG POCKET';

  @override
  String get games_pool_resultWordFoul => 'FOUL';

  @override
  String get games_pool_resultWordResigned => 'RESIGNED';

  @override
  String get games_pool_resultWordDraw => 'DRAW';

  @override
  String get games_pool_resultWordOver => 'OVER';

  @override
  String games_pool_shotsPlayed(int shots) {
    String _temp0 = intl.Intl.pluralLogic(
      shots,
      locale: localeName,
      other: '$shots shots',
      one: '1 shot',
    );
    return 'The game took $_temp0.';
  }

  @override
  String get games_pool_notFoundTitle => 'This game of pool could not be found.';

  @override
  String get games_pool_endedUnplayedTitle => 'This game of pool ended before anyone shot.';

  @override
  String get games_pool_endedUnplayedBody => 'Start a new one from Pool whenever you like.';

  @override
  String get games_pool_endedTitle => 'This game of pool ended before it was finished.';

  @override
  String games_pool_endedBody(int shots) {
    String _temp0 = intl.Intl.pluralLogic(
      shots,
      locale: localeName,
      other: '$shots shots',
      one: '1 shot',
    );
    return 'This game ended after $_temp0, with no winner.';
  }

  @override
  String games_pool_endedBodyLapsed(int shots) {
    String _temp0 = intl.Intl.pluralLogic(
      shots,
      locale: localeName,
      other: '$shots shots',
      one: '1 shot',
    );
    return 'Nobody shot for 14 days, so this game ended after $_temp0, with no winner.';
  }

  @override
  String games_pool_captionInvited(String name) {
    return '$name started a game';
  }

  @override
  String get games_pool_captionInvitationSent => 'Invitation sent';

  @override
  String get games_pool_seeLastGame => 'See the last game';

  @override
  String get games_pool_pastGames => 'Past games';

  @override
  String get games_pool_tooManyGames => 'That is enough new games for now. Try again in a little while.';

  @override
  String get games_pool_cardDraw => 'Draw';

  @override
  String get games_pool_pastGamesEmpty => 'No finished games yet.';

  @override
  String get games_pool_pastGamesFailed => 'Past games could not be loaded.';

  @override
  String get games_pool_pastDraw => 'A draw after 200 shots';

  @override
  String get games_pool_pastEightBallWon => 'You pocketed the 8 ball and won';

  @override
  String games_pool_pastEightBallLost(String them) {
    return '$them pocketed the 8 ball and won';
  }

  @override
  String games_pool_pastEightEarlyWon(String them) {
    return '$them pocketed the 8 ball too early, so you won';
  }

  @override
  String games_pool_pastEightEarlyLost(String name) {
    return 'You pocketed the 8 ball too early, so $name won';
  }

  @override
  String games_pool_pastWrongPocketWon(String them) {
    return '$them pocketed the 8 ball in the wrong pocket, so you won';
  }

  @override
  String games_pool_pastWrongPocketLost(String name) {
    return 'You pocketed the 8 ball in the wrong pocket, so $name won';
  }

  @override
  String games_pool_pastEightFoulWon(String them) {
    return '$them pocketed the 8 ball on a foul, so you won';
  }

  @override
  String games_pool_pastEightFoulLost(String name) {
    return 'You pocketed the 8 ball on a foul, so $name won';
  }

  @override
  String games_pool_pastResignedThem(String them) {
    return '$them resigned';
  }

  @override
  String get games_pool_pastResignedYou => 'You resigned';

  @override
  String get games_pool_pastWonYou => 'You won';

  @override
  String games_pool_pastWonThem(String them) {
    return '$them won';
  }

  @override
  String games_pool_pastGameLabel(String date, String line) {
    return 'Game of $date. $line.';
  }

  @override
  String get games_pool_shotNotSent => 'Your shot did not send. Check your connection, then send it again.';

  @override
  String get games_pool_sendAgain => 'Send again';

  @override
  String get games_pool_shotNotChecked => 'That shot didn\'t count, because the game could not check it, so you can take it again.';

  @override
  String games_pool_inviteHeading(String name) {
    return '$name wants to play pool with you';
  }

  @override
  String games_pool_inviteSentHeading(String name) {
    return 'Waiting for $name to join';
  }

  @override
  String get games_pool_inviteYouBreak => 'You take the first shot, the break.';

  @override
  String games_pool_inviteTheyBreak(String name) {
    return '$name takes the first shot, the break.';
  }

  @override
  String get games_pool_inviteNoClock => 'There is no clock, so shoot whenever you have a minute.';

  @override
  String get games_pool_inviteNote => 'New to pool? The aim line shows where the balls will go before you shoot.';

  @override
  String get games_pool_inviteWaitingForYou => 'Waiting for you';

  @override
  String get games_pool_notNow => 'Not now';

  @override
  String get games_pool_cancelInvitation => 'Cancel invitation';

  @override
  String get games_pool_joinFailed => 'You could not join. Try again.';

  @override
  String get games_pool_endGame => 'End game';

  @override
  String get games_pool_endGameTitle => 'End this game?';

  @override
  String get games_pool_endGameBody => 'Fewer than two shots have been taken, so this game will end with no result.';

  @override
  String get games_pool_resign => 'Resign';

  @override
  String get games_pool_resignTitle => 'Resign this game?';

  @override
  String games_pool_resignBody(String name) {
    return 'If you resign, $name wins the game.';
  }

  @override
  String get games_pool_keepPlaying => 'Keep playing';

  @override
  String get games_pool_leaveFailed => 'That did not send. Check your connection and try again.';

  @override
  String get games_pool_rulesTitle => 'The rules of pool';

  @override
  String get games_pool_howToPlay1 => 'Drag anywhere on the table to aim, and use the ruler under the table to turn the aim a little at a time.';

  @override
  String get games_pool_howToPlay2 => 'Pull the cue to the right to choose how hard to hit, and let go to shoot. Slide it back to the start to cancel.';

  @override
  String get games_pool_howToPlay3 => 'Tap the cue ball button to choose where the cue strikes the cue ball, which gives it spin.';

  @override
  String get games_pool_howToPlay4 => 'You and your partner take turns. Pocket all of your balls, solids or stripes, then call a pocket and put the 8 ball in it to win.';

  @override
  String get games_pool_howToPlay5 => 'There is no clock. Shoot whenever you have a minute, and your partner is told when it is their shot.';

  @override
  String get games_pool_ruleBreakTitle => 'The break';

  @override
  String get games_pool_ruleBreakBody => 'The game starts with the break. Place the cue ball anywhere behind the line and shoot into the rack. A ball has to go into a pocket, or four balls have to reach a cushion, or the break is a foul. If the 8 ball goes in on the break, it is put back on its spot.';

  @override
  String get games_pool_ruleOpenTitle => 'The open table';

  @override
  String get games_pool_ruleOpenBody => 'After the break the table is open, so nobody has solids or stripes yet. You may aim at any ball except the 8 ball.';

  @override
  String get games_pool_ruleGroupsTitle => 'Solids and stripes';

  @override
  String get games_pool_ruleGroupsBody => 'The first ball pocketed on a shot with no foul decides the groups. If it is a solid, numbered 1 to 7, whoever shot it has the solids, and the other player has the stripes, numbered 9 to 15.';

  @override
  String get games_pool_ruleLegalTitle => 'A good shot';

  @override
  String get games_pool_ruleLegalBody => 'The cue ball has to touch one of your own balls first. Then a ball has to go into a pocket, or a ball has to reach a cushion. If one of your own balls goes in, you shoot again.';

  @override
  String get games_pool_ruleFoulsTitle => 'Fouls';

  @override
  String get games_pool_ruleFoulsBody => 'It is a foul when the cue ball touches no ball, when it touches the wrong ball first, when it goes into a pocket, or when no ball goes into a pocket or reaches a cushion after the first touch.';

  @override
  String get games_pool_ruleInHandTitle => 'Ball in hand';

  @override
  String get games_pool_ruleInHandBody => 'After every foul, the other player has the cue ball in hand and can place it anywhere on the table, except on another ball or in a pocket.';

  @override
  String get games_pool_ruleEightTitle => 'The 8 ball and its pocket';

  @override
  String get games_pool_ruleEightBody => 'When all your balls are gone, you are on the 8 ball. Tap the pocket you will put it in, then shoot. The cue ball has to touch the 8 ball first.';

  @override
  String get games_pool_ruleEndTitle => 'How a game ends';

  @override
  String get games_pool_ruleEndBody => 'You win by pocketing the 8 ball in the pocket you called. You lose if you pocket it before your own balls are gone, in a pocket you did not call, or on a foul. If nobody has won after 200 shots, the game is a draw, and after the first two shots either of you can resign.';

  @override
  String get games_pool_coachTableMine => 'This is the table, and it is your shot.';

  @override
  String games_pool_coachTableTheirs(String name) {
    return 'This is the table, and it is $name\'s shot.';
  }

  @override
  String get games_pool_coachAim => 'Drag anywhere on the table to aim. The ring shows where the cue ball will be when it touches the first ball.';

  @override
  String get games_pool_coachPull => 'Pull the cue to the right to choose how hard to hit, then let go to shoot.';

  @override
  String get games_pool_coachSpin => 'This button puts spin on the cue ball, so it can stop, follow or come back after it hits.';

  @override
  String get games_pool_coachBalls => 'These are your balls. Pocket all of them, then put the 8 ball in the pocket you call.';

  @override
  String get games_pool_firstOnEight => 'All your balls are gone, so you are on the 8 ball. Tap a pocket to call it, and the 8 ball has to go in there for you to win.';

  @override
  String get games_pool_aimLine => 'Show the aim line';

  @override
  String get games_pool_aimLineBody => 'The table draws where the cue ball and the first ball it touches will go.';

  @override
  String get games_pool_stepControls => 'Step controls';

  @override
  String get games_pool_stepControlsBody => 'Buttons take the place of dragging, so you can aim, choose how hard to hit and shoot with taps alone.';

  @override
  String get games_pool_cueLabel => 'This is the cue. Drag it to the right to pull it back, and let go to shoot.';

  @override
  String get games_pool_rulerLabel => 'This is the fine aim. Drag it to turn the aim a little at a time.';

  @override
  String get games_pool_spinButton => 'Spin';

  @override
  String get games_pool_spinTitle => 'Choose where the cue strikes the cue ball.';

  @override
  String get games_pool_spinCentre => 'Centre';

  @override
  String get games_pool_spinOnCueBall => 'Spin on the cue ball';

  @override
  String get games_pool_spinPad => 'The cue ball. Drag the dot to where the cue will strike it.';

  @override
  String get games_pool_cueBallInHand => 'The cue ball in hand. Drag it to place it.';

  @override
  String get games_pool_spinSaidMiddle => 'The cue will strike the middle of the cue ball.';

  @override
  String get games_pool_spinSaidHigh => 'The cue will strike the cue ball high.';

  @override
  String get games_pool_spinSaidLow => 'The cue will strike the cue ball low.';

  @override
  String get games_pool_spinSaidRight => 'The cue will strike the cue ball to the right.';

  @override
  String get games_pool_spinSaidLeft => 'The cue will strike the cue ball to the left.';

  @override
  String get games_pool_spinSaidHighRight => 'The cue will strike the cue ball high and to the right.';

  @override
  String get games_pool_spinSaidHighLeft => 'The cue will strike the cue ball high and to the left.';

  @override
  String get games_pool_spinSaidLowRight => 'The cue will strike the cue ball low and to the right.';

  @override
  String get games_pool_spinSaidLowLeft => 'The cue will strike the cue ball low and to the left.';

  @override
  String get games_pool_aimAt => 'Aim at…';

  @override
  String get games_pool_aimAtTitle => 'Choose a ball to aim at.';

  @override
  String games_pool_aimAtBall(String ball) {
    return 'Aim at $ball';
  }

  @override
  String games_pool_aimAtPocketTitle(String ball) {
    return 'Choose the pocket for $ball.';
  }

  @override
  String games_pool_aimAtPocket(String pocket) {
    return 'Send it to $pocket';
  }

  @override
  String get games_pool_nudgeLeftDegree => 'Turn the aim 1 degree to the left';

  @override
  String get games_pool_nudgeRightDegree => 'Turn the aim 1 degree to the right';

  @override
  String get games_pool_nudgeLeftTenth => 'Turn the aim 0.1 of a degree to the left';

  @override
  String get games_pool_nudgeRightTenth => 'Turn the aim 0.1 of a degree to the right';

  @override
  String get games_pool_power_softTouch => 'Soft touch';

  @override
  String get games_pool_power_gentle => 'Gentle';

  @override
  String get games_pool_power_medium => 'Medium';

  @override
  String get games_pool_power_firm => 'Firm';

  @override
  String get games_pool_power_break => 'Break';

  @override
  String get games_pool_stepPowerSoftTouch => 'Choose how hard to hit. It is soft touch now.';

  @override
  String get games_pool_stepPowerGentle => 'Choose how hard to hit. It is gentle now.';

  @override
  String get games_pool_stepPowerMedium => 'Choose how hard to hit. It is medium now.';

  @override
  String get games_pool_stepPowerFirm => 'Choose how hard to hit. It is firm now.';

  @override
  String get games_pool_stepPowerBreak => 'Choose how hard to hit. It is break now.';

  @override
  String get games_pool_spinPos_highLeft => 'High and to the left';

  @override
  String get games_pool_spinPos_high => 'High';

  @override
  String get games_pool_spinPos_highRight => 'High and to the right';

  @override
  String get games_pool_spinPos_left => 'To the left';

  @override
  String get games_pool_spinPos_centre => 'Centre';

  @override
  String get games_pool_spinPos_right => 'To the right';

  @override
  String get games_pool_spinPos_lowLeft => 'Low and to the left';

  @override
  String get games_pool_spinPos_low => 'Low';

  @override
  String get games_pool_spinPos_lowRight => 'Low and to the right';

  @override
  String get games_pool_shoot => 'Shoot';

  @override
  String games_pool_callPocketLabel(String pocket) {
    return 'Call $pocket';
  }

  @override
  String get games_pool_placeHeadSpot => 'Put the cue ball on the head spot';

  @override
  String get games_pool_placeCentre => 'Put the cue ball in the centre';

  @override
  String get games_pool_placeFootSpot => 'Put the cue ball on the foot spot';

  @override
  String get games_pool_moveCueLeft => 'Move the cue ball left';

  @override
  String get games_pool_moveCueRight => 'Move the cue ball right';

  @override
  String get games_pool_moveCueUp => 'Move the cue ball up';

  @override
  String get games_pool_moveCueDown => 'Move the cue ball down';

  @override
  String get games_pool_stepCall => 'Call the pocket for the 8 ball';

  @override
  String get games_pool_stepPlace => 'Place the cue ball';

  @override
  String get games_pool_stepPowerTitle => 'Choose how hard to hit.';

  @override
  String get games_pool_stepCallTitle => 'Choose the pocket for the 8 ball.';

  @override
  String get games_pool_stepPlaceTitle => 'Choose where to put the cue ball.';

  @override
  String get games_pool_stepCallShort => 'Call';

  @override
  String get games_pool_stepPlaceShort => 'Place';

  @override
  String get games_snakes_howToPlay1 => 'Take turns rolling one die. Your token moves that many squares.';

  @override
  String get games_snakes_howToPlay2 => 'Land at the foot of a ladder and you climb to its top.';

  @override
  String get games_snakes_howToPlay3 => 'Land on a snake\'s head and you slide down to its tail.';

  @override
  String get games_snakes_howToPlay4 => 'You need the exact number to land on 100. Roll more and your token turns back from 100.';

  @override
  String get games_snakes_howToPlay5 => 'The game ends when one of you reaches 100.';

  @override
  String get games_snakes_howToPlay6 => 'There is no clock. Roll whenever you like.';

  @override
  String get games_snakes_coach1 => 'Pull the die down and let go to roll. The further you pull, the more it tumbles.';

  @override
  String get games_snakes_coach2 => 'A ladder carries you up. A snake carries you down.';

  @override
  String get games_snakes_coach3 => 'Land exactly on 100 to finish.';

  @override
  String get games_snakes_sampleLabel => 'A small board with a ladder, a snake and two tokens.';

  @override
  String games_snakes_captionInvited(String name) {
    return '$name started a game';
  }

  @override
  String get games_snakes_captionInvitationSent => 'Invitation sent';

  @override
  String get games_snakes_captionNoRolls => 'No rolls yet';

  @override
  String games_snakes_captionPositions(int mine, String name, int theirs) {
    return 'You $mine · $name $theirs';
  }

  @override
  String get games_snakes_seeLastGame => 'See the last game';

  @override
  String get games_snakes_pastGames => 'Past games';

  @override
  String get games_snakes_tooManyGames => 'That is enough new games for now. Try again in a little while.';

  @override
  String get games_snakes_pastGamesEmpty => 'No finished games yet.';

  @override
  String get games_snakes_pastGamesFailed => 'Past games could not be loaded.';

  @override
  String games_snakes_pastGameLabel(String date) {
    return 'Game of $date';
  }

  @override
  String games_snakes_invitationTitle(String name) {
    return '$name started a game';
  }

  @override
  String get games_snakes_invitationBody => 'Take turns rolling one die up a board of ladders and snakes. You have the opening roll. There is no clock.';

  @override
  String get games_snakes_join => 'Join the game';

  @override
  String get games_snakes_notNow => 'Not now';

  @override
  String get games_snakes_joinFailed => 'You could not join. Try again.';

  @override
  String games_snakes_sentTitle(String name) {
    return 'Waiting for $name to join';
  }

  @override
  String games_snakes_sentBody(String name) {
    return 'The invitation is in your chat. $name has the opening roll after joining.';
  }

  @override
  String get games_snakes_cancelInvitation => 'Cancel invitation';

  @override
  String get games_snakes_squareStart => 'start';

  @override
  String games_snakes_readoutYou(String square) {
    return 'You: $square';
  }

  @override
  String games_snakes_readoutPartner(String name, String square) {
    return '$name: $square';
  }

  @override
  String games_snakes_readoutSquareAfterName(String square) {
    return ': $square';
  }

  @override
  String get games_snakes_noRollsYet => 'Nobody has rolled yet.';

  @override
  String get games_snakes_yourRoll => 'Your roll';

  @override
  String games_snakes_yourRollExact(int n) {
    return 'Your roll. Exactly $n reaches 100.';
  }

  @override
  String games_snakes_partnersRoll(String name) {
    return '$name\'s roll';
  }

  @override
  String get games_snakes_rollFailed => 'The roll did not go through. Pull the die again.';

  @override
  String get games_snakes_notSetUp => 'This game could not be set up. End it, then start a new one.';

  @override
  String get games_snakes_endThisGame => 'End this game';

  @override
  String get games_snakes_leaveTitle => 'End this game?';

  @override
  String games_snakes_leaveBody(String name) {
    return 'It ends for you and $name. Nobody reaches 100.';
  }

  @override
  String get games_snakes_keepPlaying => 'Keep playing';

  @override
  String get games_snakes_endGame => 'End game';

  @override
  String get games_snakes_you => 'You';

  @override
  String games_snakes_movedReached(String who, int n) {
    return '$who rolled $n and reached 100.';
  }

  @override
  String games_snakes_movedBouncedSlid(String who, int n, int m) {
    return '$who rolled $n, turned back from 100 and slid down to $m.';
  }

  @override
  String games_snakes_movedBouncedClimbed(String who, int n, int m) {
    return '$who rolled $n, turned back from 100 and climbed to $m.';
  }

  @override
  String games_snakes_movedBounced(String who, int n, int m) {
    return '$who rolled $n, turned back from 100 and stopped on $m.';
  }

  @override
  String games_snakes_movedClimbed(String who, int n, int m) {
    return '$who rolled $n and climbed to $m.';
  }

  @override
  String games_snakes_movedSlid(String who, int n, int m) {
    return '$who rolled $n and slid down to $m.';
  }

  @override
  String games_snakes_movedTo(String who, int n, int m) {
    return '$who rolled $n and moved to $m.';
  }

  @override
  String get games_snakes_headlineMine => 'You reached 100';

  @override
  String games_snakes_headlineTheirs(String name) {
    return '$name reached 100';
  }

  @override
  String get games_snakes_headlineOver => 'The game is over';

  @override
  String get games_snakes_resultWord => 'HOME';

  @override
  String games_snakes_rollsLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The game took $n rolls.',
      one: 'The game took 1 roll.',
    );
    return '$_temp0';
  }

  @override
  String get games_snakes_endedTitle => 'This game ended before anyone reached 100.';

  @override
  String get games_snakes_endedYouStart => 'You were at the start.';

  @override
  String games_snakes_endedYouOn(int square) {
    return 'You were on $square.';
  }

  @override
  String games_snakes_endedPartnerStart(String name) {
    return '$name was at the start.';
  }

  @override
  String games_snakes_endedPartnerOn(String name, int square) {
    return '$name was on $square.';
  }

  @override
  String get games_snakes_endedUnplayedTitle => 'This game ended before it was played.';

  @override
  String get games_snakes_endedUnplayedBody => 'Start a new one from Snakes and Ladders whenever you like.';

  @override
  String get games_snakes_notFoundTitle => 'This game could not be found.';

  @override
  String get games_snakes_boardLabelYouStart => 'You are at the start.';

  @override
  String games_snakes_boardLabelYouOn(int square) {
    return 'You are on square $square.';
  }

  @override
  String games_snakes_boardLabelPartnerStart(String name) {
    return '$name is at the start.';
  }

  @override
  String games_snakes_boardLabelPartnerOn(String name, int square) {
    return '$name is on square $square.';
  }

  @override
  String games_snakes_boardLabel(String own, String other) {
    return 'Board of 100 squares. $own $other';
  }

  @override
  String get games_snakes_rollTheDie => 'Roll the die';

  @override
  String get games_snakes_rolling => 'Rolling';

  @override
  String games_snakes_dieShows(int n) {
    return 'The die shows $n';
  }

  @override
  String get games_snakes_tokenYou => 'Your token';

  @override
  String games_snakes_tokenPartner(String name) {
    return '$name\'s token';
  }

  @override
  String get games_snakes_inviteWaitingForYou => 'Waiting for you';

  @override
  String get games_wordHunt_howToPlay1 => 'One word is hidden in a grid of letters.';

  @override
  String get games_wordHunt_howToPlay2 => 'Drag across its letters to mark it. It can run in any direction, backwards and diagonally too.';

  @override
  String get games_wordHunt_howToPlay3 => 'Your clock starts when you tap Start, and you have 10 minutes.';

  @override
  String get games_wordHunt_howToPlay4 => 'You each hunt on your own, whenever you like.';

  @override
  String get games_wordHunt_howToPlay5 => 'When each of you has finished, the result opens: the two times and where the word was.';

  @override
  String get games_wordHunt_howToPlay6 => 'Nobody wins. A wrong guess costs nothing.';

  @override
  String get games_wordHunt_coach1 => 'One word is hidden in a grid of letters.';

  @override
  String get games_wordHunt_coach2 => 'Drag across its letters. Any direction counts, backwards and diagonally too.';

  @override
  String get games_wordHunt_coach3 => 'Your clock starts when you tap Start.';

  @override
  String games_wordHunt_captionInvited(String name) {
    return '$name started a hunt';
  }

  @override
  String get games_wordHunt_captionInvitationSent => 'Invitation sent';

  @override
  String get games_wordHunt_captionStart => 'Start when you are ready';

  @override
  String get games_wordHunt_captionHunting => 'Your clock is running';

  @override
  String get games_wordHunt_captionFound => 'You found it';

  @override
  String get games_wordHunt_captionNotFound => 'You did not find it this time';

  @override
  String get games_wordHunt_seeLastHunt => 'See the last hunt';

  @override
  String get games_wordHunt_pastGames => 'Past games';

  @override
  String get games_wordHunt_tooManyGames => 'That is enough new games for now. Try again in a little while.';

  @override
  String get games_wordHunt_pastGamesEmpty => 'No finished hunts yet.';

  @override
  String get games_wordHunt_pastGamesFailed => 'Past games could not be loaded.';

  @override
  String games_wordHunt_pastHuntLabel(String date) {
    return 'Hunt of $date';
  }

  @override
  String games_wordHunt_invitationTitle(String name) {
    return '$name started a hunt';
  }

  @override
  String get games_wordHunt_invitationBody => 'One word is hidden in a grid of letters. You each look for it on your own. Your clock starts when you tap Start, not now.';

  @override
  String get games_wordHunt_join => 'Join the hunt';

  @override
  String get games_wordHunt_notNow => 'Not now';

  @override
  String get games_wordHunt_joinFailed => 'You could not join. Try again.';

  @override
  String games_wordHunt_sentTitle(String name) {
    return 'Waiting for $name to join';
  }

  @override
  String games_wordHunt_sentBody(String name) {
    return 'The invitation is in your chat. Nothing starts until $name joins. Your clock starts only when you tap Start.';
  }

  @override
  String get games_wordHunt_cancelInvitation => 'Cancel invitation';

  @override
  String games_wordHunt_startTitle(int n) {
    return 'A $n-letter word is hidden in the grid.';
  }

  @override
  String get games_wordHunt_startBody => 'It can run in any direction, backwards and diagonally too. Drag across its letters when you see it.';

  @override
  String get games_wordHunt_startClock => 'Your clock starts when you tap Start. You have 10 minutes.';

  @override
  String get games_wordHunt_start => 'Start';

  @override
  String get games_wordHunt_startFailed => 'The hunt could not start. Try again.';

  @override
  String get games_wordHunt_endThisHunt => 'End this hunt';

  @override
  String get games_wordHunt_endHuntTitle => 'End this hunt?';

  @override
  String games_wordHunt_endHuntBody(String name) {
    return 'This ends the hunt for you and $name. A hunt can be ended only while neither of you has started looking.';
  }

  @override
  String get games_wordHunt_keepHunt => 'Keep it';

  @override
  String get games_wordHunt_endHunt => 'End hunt';

  @override
  String get games_wordHunt_endRefused => 'This hunt could not be ended. It may already have begun.';

  @override
  String get games_wordHunt_find => 'Find';

  @override
  String get games_wordHunt_time => 'Time';

  @override
  String get games_wordHunt_timeLeft => 'Time left';

  @override
  String get games_wordHunt_timeUp => 'Time is up.';

  @override
  String get games_wordHunt_guessFailed => 'That guess did not go through. Try again.';

  @override
  String get games_wordHunt_stopLooking => 'Stop looking';

  @override
  String get games_wordHunt_stopTitle => 'Stop looking?';

  @override
  String games_wordHunt_stopBody(String name) {
    return 'Your hunt ends here. You will see where the word was when $name has finished too. Nothing is scored either way.';
  }

  @override
  String get games_wordHunt_keepLooking => 'Keep looking';

  @override
  String get games_wordHunt_waitFound => 'You found it';

  @override
  String get games_wordHunt_waitNotFound => 'You did not find it this time';

  @override
  String games_wordHunt_waitLine(String name) {
    return 'The result opens when $name has finished.';
  }

  @override
  String get games_wordHunt_whereItWas => 'Where it was';

  @override
  String get games_wordHunt_withinASecond => 'Within a second of each other.';

  @override
  String get games_wordHunt_you => 'You';

  @override
  String get games_wordHunt_didNotFindIt => 'Did not find it';

  @override
  String get games_wordHunt_didNotPlay => 'Did not play';

  @override
  String get games_wordHunt_notFoundTitle => 'This hunt could not be found.';

  @override
  String get games_wordHunt_endedTitle => 'This hunt ended before it was played.';

  @override
  String get games_wordHunt_endedBody => 'Start a new one from Word Hunt whenever you like.';

  @override
  String get games_wordHunt_notSetUpTitle => 'This hunt could not be set up.';

  @override
  String get games_wordHunt_notSetUpBody => 'It clears by itself within a day. Then you can start a new one.';

  @override
  String games_wordHunt_headlineTogether(String name) {
    return 'You and $name found it';
  }

  @override
  String get games_wordHunt_headlineYou => 'You found it';

  @override
  String games_wordHunt_headlinePartner(String name) {
    return '$name found it';
  }

  @override
  String get games_wordHunt_headlineNobody => 'Nobody found it this time';

  @override
  String get games_wordHunt_gridLabel => 'Letter grid, 10 by 10';

  @override
  String games_wordHunt_cellLabel(String letter, int row, int column) {
    return '$letter, row $row, column $column';
  }

  @override
  String get games_wordHunt_firstLetterHint => 'Double tap the first letter of the word';

  @override
  String get games_wordHunt_lastLetterHint => 'Double tap the last letter of the word';

  @override
  String get games_wordHunt_missAnnounced => 'Not there.';

  @override
  String get games_wordHunt_foundAnnounced => 'You found it.';

  @override
  String get games_wordHunt_sampleLabel => 'A sample grid with the word LOVE marked.';

  @override
  String games_wordHunt_placementLabel(String word, int fromRow, int fromColumn, int toRow, int toColumn) {
    return 'The word was $word, from row $fromRow, column $fromColumn to row $toRow, column $toColumn.';
  }

  @override
  String get games_wordHunt_inviteWaitingForYou => 'Waiting for you';

  @override
  String get games_thirtySix_howToPlay1 => 'Three chapters of twelve questions. Each chapter goes a little deeper.';

  @override
  String get games_thirtySix_howToPlay2 => 'You each answer the same question, in your own words.';

  @override
  String get games_thirtySix_howToPlay3 => 'Answers are shown once you have each answered, never before.';

  @override
  String get games_thirtySix_howToPlay4 => 'Answer at your own pace: you never wait to go on to the next question.';

  @override
  String get games_thirtySix_howToPlay5 => 'A chapter has two skips between you.';

  @override
  String get games_thirtySix_howToPlay6 => 'There is no clock. A chapter can wait for days.';

  @override
  String get games_thirtySix_yourJourney => 'Your journey';

  @override
  String get games_thirtySix_fromCommunity => 'From the community';

  @override
  String games_thirtySix_afterChapter(int number) {
    return 'After Chapter $number';
  }

  @override
  String get games_thirtySix_startHere => 'Start here';

  @override
  String get games_thirtySix_completed => 'Completed';

  @override
  String get games_thirtySix_inProgress => 'In progress';

  @override
  String get games_thirtySix_next => 'Next';

  @override
  String get games_thirtySix_ended => 'Ended';

  @override
  String games_thirtySix_invitePartner(String name) {
    return 'Invite $name';
  }

  @override
  String get games_thirtySix_chapterName1 => 'Warm Up';

  @override
  String get games_thirtySix_chapterName2 => 'Deeper';

  @override
  String get games_thirtySix_chapterName3 => 'Vulnerable';

  @override
  String get games_thirtySix_chapterDesc1 => 'The conversation starts here. Let\'s get comfortable together.';

  @override
  String get games_thirtySix_chapterDesc2 => 'You have warmed up together. Chapter 2 goes deeper.';

  @override
  String get games_thirtySix_chapterDesc3 => 'You have gone deeper than most couples do. Chapter 3 is the most vulnerable.';

  @override
  String games_thirtySix_chapterNumbered(int number) {
    return 'Chapter $number';
  }

  @override
  String games_thirtySix_chapterTitle(int number, String name) {
    return 'Chapter $number: $name';
  }

  @override
  String games_thirtySix_captionNext(int number) {
    return 'Chapter $number is next';
  }

  @override
  String games_thirtySix_captionChapter(int number) {
    return 'Chapter $number';
  }

  @override
  String games_thirtySix_captionQuestions(int number, int total) {
    return 'Chapter $number · $total questions';
  }

  @override
  String games_thirtySix_captionAnswersToRead(int number, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count answers to read',
      one: '1 answer to read',
    );
    return 'Chapter $number · $_temp0';
  }

  @override
  String games_thirtySix_captionQuestionOf(int number, int question, int total) {
    return 'Chapter $number · Question $question of $total';
  }

  @override
  String games_thirtySix_captionAllAnswered(int number, int total) {
    return 'Chapter $number · All $total answered';
  }

  @override
  String games_thirtySix_captionReady(int number) {
    return 'Chapter $number · Ready to finish';
  }

  @override
  String get games_thirtySix_startNeedsRelationship => 'Games unlock only for an active relationship.';

  @override
  String get games_thirtySix_startNoChapterLeft => 'This journey has no chapter left to start.';

  @override
  String get games_thirtySix_startInvitationNotSent => 'The invitation could not be sent. Try again.';

  @override
  String get games_thirtySix_startNewJourneyTitle => 'Start a new journey?';

  @override
  String games_thirtySix_startNewJourneyBody(String partner, String partnerStart) {
    return 'You and $partner begin again at Chapter 1. $partnerStart gets an invitation.';
  }

  @override
  String get games_thirtySix_startYes => 'Start';

  @override
  String games_thirtySix_inviteTitle(String partner, int number) {
    return 'Invite $partner to Chapter $number?';
  }

  @override
  String games_thirtySix_inviteBody(String chapterTitle, int count) {
    return '$chapterTitle. $count questions, about 20 minutes.';
  }

  @override
  String get games_thirtySix_sendInvitation => 'Send invitation';

  @override
  String get games_thirtySix_notNow => 'Not now';

  @override
  String get games_thirtySix_endJourney => 'End journey';

  @override
  String get games_thirtySix_endJourneyTitle => 'End this journey?';

  @override
  String games_thirtySix_endJourneyBodyInPlay(String partner) {
    return 'The journey ends for you and $partner, and the chapter in play with it. A new journey starts again from Chapter 1.';
  }

  @override
  String games_thirtySix_endJourneyBodyBetween(String partner) {
    return 'The journey ends for you and $partner. A new journey starts again from Chapter 1.';
  }

  @override
  String get games_thirtySix_keepGoing => 'Keep going';

  @override
  String get games_thirtySix_chapterNotFound => 'This chapter could not be found.';

  @override
  String get games_thirtySix_invitationEnded => 'This invitation has ended';

  @override
  String get games_thirtySix_chapterEnded => 'This chapter has ended';

  @override
  String get games_thirtySix_invitationEndedBody => 'Invitations last 48 hours. Start the chapter again from 36 Questions.';

  @override
  String get games_thirtySix_chapterEndedBody => 'Start again from 36 Questions whenever you like.';

  @override
  String get games_thirtySix_waitingForYou => 'Waiting for you';

  @override
  String games_thirtySix_invitedYouTo(String partner, String chapterTitle) {
    return '$partner invited you to $chapterTitle';
  }

  @override
  String get games_thirtySix_invitationSent => 'Invitation sent';

  @override
  String games_thirtySix_invitationSentTo(String partner) {
    return 'Invitation sent to $partner';
  }

  @override
  String games_thirtySix_invitationSentBody(String chapterTitle) {
    return '$chapterTitle. This invitation expires in 48 hours. You can start answering now.';
  }

  @override
  String get games_thirtySix_startAnswering => 'Start answering';

  @override
  String get games_thirtySix_cancelInvitation => 'Cancel invitation';

  @override
  String games_thirtySix_alreadyJoined(String partner) {
    return '$partner had already joined. The chapter has started.';
  }

  @override
  String games_thirtySix_factQuestions(int count) {
    return '$count questions';
  }

  @override
  String get games_thirtySix_factMinutes => 'About 20 minutes';

  @override
  String get games_thirtySix_begin => 'Begin';

  @override
  String games_thirtySix_chapterLength(int count) {
    return '$count questions · about 20 minutes';
  }

  @override
  String get games_thirtySix_leaveForNowTitle => 'Leave for now?';

  @override
  String get games_thirtySix_leaveForNowBody => 'Your progress is saved. The game stays in your chat, and you can pick it up from there.';

  @override
  String get games_thirtySix_leave => 'Leave';

  @override
  String get games_thirtySix_nextQuestion => 'Next question';

  @override
  String get games_thirtySix_seeTheAnswers => 'See the answers';

  @override
  String get games_thirtySix_seeAnswersSoFar => 'See answers so far';

  @override
  String get games_thirtySix_yourAnswer => 'Your answer';

  @override
  String games_thirtySix_partnerHasAnswered(String partner) {
    return '$partner has answered';
  }

  @override
  String get games_thirtySix_answersReady => 'Your answers are ready.';

  @override
  String games_thirtySix_partnerSeesOnceAnswered(String partner) {
    return '$partner sees your answer once they have answered.';
  }

  @override
  String get games_thirtySix_you => 'You';

  @override
  String get games_thirtySix_answerRemoved => 'This answer was removed.';

  @override
  String games_thirtySix_partnerNotAnsweredYet(String partner) {
    return '$partner has not answered yet.';
  }

  @override
  String get games_thirtySix_shortAnswerTitle => 'Short answer';

  @override
  String get games_thirtySix_shortAnswerBody => 'Your answer is quite short. A sentence or two is enough.\n\nDo you want to submit it anyway?';

  @override
  String get games_thirtySix_keepWriting => 'Keep writing';

  @override
  String get games_thirtySix_submitAnyway => 'Submit anyway';

  @override
  String get games_thirtySix_skipTitle => 'Skip this question?';

  @override
  String games_thirtySix_skipBody(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left skips',
      one: '1 skip',
    );
    return 'A replacement question will be selected. You have $_temp0 remaining.';
  }

  @override
  String get games_thirtySix_cancel => 'Cancel';

  @override
  String get games_thirtySix_skip => 'Skip';

  @override
  String get games_thirtySix_coach1 => 'Read the question. There is no clock.';

  @override
  String get games_thirtySix_coach2 => 'Write your answer. A sentence or two is enough.';

  @override
  String games_thirtySix_coach3(String partner) {
    return '$partner answers the same question. You see each other\'s answers once you have each answered.';
  }

  @override
  String get games_thirtySix_skipFailed => 'The question could not be skipped. Try again.';

  @override
  String get games_thirtySix_sendFailed => 'Your answer could not be sent. Try again.';

  @override
  String get games_thirtySix_noSkipsLeft => 'No skips left. You share two per chapter.';

  @override
  String games_thirtySix_partnerAlready(String partner) {
    return '$partner has already answered this one.';
  }

  @override
  String get games_thirtySix_questionSwapped => 'This question was swapped. Your words are still here.';

  @override
  String get games_thirtySix_answerHint => 'A sentence or two is enough...';

  @override
  String games_thirtySix_partnerSeesAfter(String partner) {
    return '$partner sees your answer once you have each answered.';
  }

  @override
  String games_thirtySix_partnerAnsweredThis(String partner) {
    return '$partner has answered this one.';
  }

  @override
  String get games_thirtySix_submitAnswer => 'Submit answer';

  @override
  String get games_thirtySix_skipQuestion => 'Skip question';

  @override
  String games_thirtySix_questionOf(int number, int total) {
    return 'Question $number of $total';
  }

  @override
  String get games_thirtySix_completeWord => 'Complete';

  @override
  String games_thirtySix_chapterShowedUp(String partner, String chapterName) {
    return 'You and $partner showed up for $chapterName.';
  }

  @override
  String get games_thirtySix_reflectionThread => 'One thread in your answers';

  @override
  String get games_thirtySix_viewAnswers => 'View answers';

  @override
  String get games_thirtySix_seeYourJourney => 'See your journey';

  @override
  String games_thirtySix_startChapter(int number) {
    return 'Start Chapter $number';
  }

  @override
  String games_thirtySix_continueChapter(int number) {
    return 'Continue Chapter $number';
  }

  @override
  String get games_thirtySix_chapterNotClosed => 'This chapter could not be closed.';

  @override
  String get games_thirtySix_journeySummary => '36 questions. 3 chapters.';

  @override
  String games_thirtySix_journeyShowedUp(String partner) {
    return 'You and $partner showed up for all of it.';
  }

  @override
  String get games_thirtySix_journeyReflection => 'Your journey reflection';

  @override
  String get games_thirtySix_removeFailed => 'Your answer could not be removed. Try again.';

  @override
  String get games_thirtySix_notAnswered => 'Not answered yet.';

  @override
  String get games_thirtySix_shownOnceEach => 'Shown once you have each answered.';

  @override
  String get games_thirtySix_removeYourAnswer => 'Remove your answer';

  @override
  String games_thirtySix_removeYourAnswerSemantics(int number) {
    return 'Remove your answer to question $number';
  }

  @override
  String get games_thirtySix_removeTitle => 'Remove your answer?';

  @override
  String games_thirtySix_removeBody(String partner, String removed) {
    return 'It is removed from here. $partner sees \"$removed\"';
  }

  @override
  String get games_thirtySix_remove => 'Remove';

  @override
  String get games_thirtySix_noAnswersYet => 'No answers yet.';

  @override
  String games_thirtySix_questionNumber(int number) {
    return 'Question $number';
  }

  @override
  String get games_thirtySix_journeyNotFound => 'This journey could not be found.';

  @override
  String get games_thirtySix_journeyEnded => 'This journey has ended';

  @override
  String get games_thirtySix_journeyComplete => 'Journey complete';

  @override
  String games_thirtySix_journeyChapterOf(int number, int total) {
    return 'Chapter $number of $total';
  }

  @override
  String get games_thirtySix_view => 'View';

  @override
  String get games_thisOrThat_tone_connecting => 'Connecting';

  @override
  String get games_thisOrThat_tone_romantic => 'Romantic';

  @override
  String get games_thisOrThat_tone_playful => 'Playful';

  @override
  String get games_thisOrThat_tone_spicy => 'Spicy';

  @override
  String get games_thisOrThat_tone_intimate => 'Intimate';

  @override
  String get games_thisOrThat_toneDesc_connecting => 'Easy questions that bring you closer';

  @override
  String get games_thisOrThat_toneDesc_romantic => 'Soft, affectionate, and a little dreamy';

  @override
  String get games_thisOrThat_toneDesc_playful => 'Silly choices and surprising debates';

  @override
  String get games_thisOrThat_toneDesc_spicy => 'Flirty choices with extra heat';

  @override
  String get games_thisOrThat_toneDesc_intimate => 'Deeper adult questions, with consent';

  @override
  String get games_thisOrThat_howToPlay1 => 'Tap THIS or THAT to answer each of the ten questions.';

  @override
  String get games_thisOrThat_howToPlay2 => 'Check your answers, then lock them in.';

  @override
  String get games_thisOrThat_howToPlay3 => 'Your answers stay hidden until you have both locked in.';

  @override
  String get games_thisOrThat_howToPlay4 => 'Then every answer turns over, one question at a time.';

  @override
  String get games_thisOrThat_howToPlay5 => 'There are no wrong answers.';

  @override
  String get games_thisOrThat_captionLockedIn => 'Your answers are locked in';

  @override
  String games_thisOrThat_captionAnswered(int answered, int total) {
    return '$answered of $total answered';
  }

  @override
  String games_thisOrThat_nudgeSent(String name) {
    return 'A gentle nudge was sent to $name.';
  }

  @override
  String get games_thisOrThat_nudgeFailed => 'The reminder could not be sent yet.';

  @override
  String get games_thisOrThat_yourQuestions => 'Your questions';

  @override
  String get games_thisOrThat_pastGames => 'Past games';

  @override
  String get games_thisOrThat_fromCommunity => 'From the community';

  @override
  String get games_thisOrThat_heroSemantics => 'THIS or THAT';

  @override
  String get games_thisOrThat_heroOr => 'or';

  @override
  String get games_thisOrThat_sideThis => 'This';

  @override
  String get games_thisOrThat_sideThat => 'That';

  @override
  String get games_thisOrThat_couldNotStart => 'The game could not start. Try again.';

  @override
  String get games_thisOrThat_needsRelationship => 'This game unlocks when a relationship is active.';

  @override
  String get games_thisOrThat_intimateDialogTitle => 'Choose Intimate together';

  @override
  String get games_thisOrThat_intimateDialogBody => 'This tone includes adult questions for committed couples. Your partner will also be asked before the game begins.';

  @override
  String get games_thisOrThat_notNow => 'Not now';

  @override
  String get games_thisOrThat_continue => 'Continue';

  @override
  String get games_thisOrThat_signInTitle => 'Sign in to keep playing';

  @override
  String get games_thisOrThat_signInBody => 'Your game is waiting safely for you.';

  @override
  String get games_thisOrThat_loadFailedTitle => 'Could not load the game';

  @override
  String get games_thisOrThat_loadFailedBody => 'Check your connection and try once more.';

  @override
  String get games_thisOrThat_tryAgain => 'Try again';

  @override
  String get games_thisOrThat_endedTitle => 'This game has ended';

  @override
  String get games_thisOrThat_endedBody => 'Start a fresh round whenever you are both ready.';

  @override
  String get games_thisOrThat_backToGames => 'Back to games';

  @override
  String get games_thisOrThat_partnerNotFoundTitle => 'Could not find your partner';

  @override
  String get games_thisOrThat_partnerNotFoundBody => 'The game will be ready when your connection returns.';

  @override
  String get games_thisOrThat_outOfReachTitle => 'The game is out of reach';

  @override
  String get games_thisOrThat_outOfReachBody => 'We could not reconnect both players just yet.';

  @override
  String get games_thisOrThat_roundEndedTitle => 'This round has ended';

  @override
  String get games_thisOrThat_roundEndedBody => 'No score to settle. Start another whenever the mood is right.';

  @override
  String get games_thisOrThat_roundsSyncTitle => 'Rounds could not sync';

  @override
  String get games_thisOrThat_roundsSyncBody => 'Your progress is safe. Try loading it again.';

  @override
  String get games_thisOrThat_cancelFailed => 'The invitation could not be cancelled. Try once more.';

  @override
  String get games_thisOrThat_invitationSent => 'Invitation sent';

  @override
  String games_thisOrThat_partnerHasMove(String name) {
    return '$name has the next move';
  }

  @override
  String get games_thisOrThat_inviteSentBody => 'We will bring you back here as soon as they join. You can leave safely in the meantime.';

  @override
  String get games_thisOrThat_cancelInvitation => 'Cancel invitation';

  @override
  String get games_thisOrThat_notGoneThrough => 'That did not go through. Check your connection and try again.';

  @override
  String get games_thisOrThat_waitingForYou => 'Waiting for you';

  @override
  String games_thisOrThat_pickedGameForYou(String name) {
    return '$name picked a game for you';
  }

  @override
  String get games_thisOrThat_inviteBody => 'Your answers stay hidden until both of you pick. Then you get the reveal together.';

  @override
  String games_thisOrThat_moodFact(String mood) {
    return '$mood mood';
  }

  @override
  String get games_thisOrThat_minutesFact => 'About 5 minutes';

  @override
  String get games_thisOrThat_intimateNote => 'This mood includes adult questions. Join only if it feels comfortable; choosing Spicy will simply soften the game.';

  @override
  String get games_thisOrThat_iAmIn => 'I am in';

  @override
  String get games_thisOrThat_letsPlay => 'Let\'s play';

  @override
  String get games_thisOrThat_playAtSpicy => 'Play at Spicy instead';

  @override
  String get games_thisOrThat_maybeLater => 'Maybe later';

  @override
  String get games_thisOrThat_settingCards => 'Setting the cards';

  @override
  String get games_thisOrThat_recapTitle => 'Game recap';

  @override
  String get games_thisOrThat_recapUnavailable => 'Recap unavailable';

  @override
  String get games_thisOrThat_recapLoadBody => 'We could not load this game just yet.';

  @override
  String get games_thisOrThat_gameNotFound => 'Game not found';

  @override
  String get games_thisOrThat_gameNotFoundBody => 'This recap may have been removed from your view.';

  @override
  String get games_thisOrThat_recapPlayersBody => 'We could not identify both players.';

  @override
  String get games_thisOrThat_roundsUnavailable => 'Rounds unavailable';

  @override
  String get games_thisOrThat_roundsUnavailableBody => 'Your game is safe. Try loading the recap again.';

  @override
  String games_thisOrThat_sharedPicks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shared picks',
      one: '1 shared pick',
    );
    return '$_temp0';
  }

  @override
  String get games_thisOrThat_gameWorthTalking => 'A game worth talking about';

  @override
  String games_thisOrThat_matchedAcross(int percent, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$percent% matched across $_temp0';
  }

  @override
  String games_thisOrThat_roundsDifferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds, with plenty to discover in the differences',
      one: '1 round, with plenty to discover in the differences',
    );
    return '$_temp0';
  }

  @override
  String get games_thisOrThat_noCompletedRounds => 'No completed rounds to show.';

  @override
  String games_thisOrThat_toneGame(String tone) {
    return '$tone game';
  }

  @override
  String get games_thisOrThat_game => 'Game';

  @override
  String games_thisOrThat_roundNumber(int number) {
    return 'Round $number';
  }

  @override
  String get games_thisOrThat_ownerYou => 'You';

  @override
  String get games_thisOrThat_ownerPartner => 'Partner';

  @override
  String get games_thisOrThat_noAnswer => 'No answer';

  @override
  String get games_thisOrThat_historyLoadFailed => 'Your past games could not be loaded. Check your connection.';

  @override
  String get games_thisOrThat_moreGamesFailed => 'More games could not be loaded yet.';

  @override
  String get games_thisOrThat_hideTitle => 'Hide this game?';

  @override
  String get games_thisOrThat_hideBody => 'It disappears from your history only. Your partner keeps their copy.';

  @override
  String get games_thisOrThat_keepIt => 'Keep it';

  @override
  String get games_thisOrThat_hide => 'Hide';

  @override
  String get games_thisOrThat_gameHidden => 'Game hidden from your view.';

  @override
  String get games_thisOrThat_hideFailed => 'That game could not be hidden yet.';

  @override
  String get games_thisOrThat_historyOutOfReach => 'History is out of reach';

  @override
  String get games_thisOrThat_historyEmptyTitle => 'Your reveals will live here';

  @override
  String get games_thisOrThat_historyEmptyBody => 'Finish a game together, then return to the picks that started a conversation.';

  @override
  String get games_thisOrThat_playThisOrThat => 'Play This or That';

  @override
  String get games_thisOrThat_historyIntro => 'Revisit a game without changing anything your partner sees.';

  @override
  String get games_thisOrThat_gameOptions => 'Game options';

  @override
  String get games_thisOrThat_hideFromView => 'Hide from my view';

  @override
  String get games_thisOrThat_differentPerspectives => 'Different perspectives';

  @override
  String games_thisOrThat_roundsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String get games_thisOrThat_pickNotSaved => 'Your pick was not saved. Try again.';

  @override
  String get games_thisOrThat_optionA => 'Option A';

  @override
  String get games_thisOrThat_optionB => 'Option B';

  @override
  String get games_thisOrThat_questionUnavailable => 'Question unavailable';

  @override
  String get games_thisOrThat_answersNotReached => 'Some answers have not reached us yet. Check your connection and try again.';

  @override
  String get games_thisOrThat_lockedIn => 'Locked in';

  @override
  String get games_thisOrThat_lockInAnswers => 'Lock in my answers';

  @override
  String get games_thisOrThat_lockInNote => 'Once they are locked in, your answers cannot be changed.';

  @override
  String get games_thisOrThat_yourTenAnswers => 'Your ten answers';

  @override
  String get games_thisOrThat_tapToChange => 'Tap a question to change your pick.';

  @override
  String get games_thisOrThat_noPickYet => 'No pick yet';

  @override
  String games_thisOrThat_reviewRowSemantics(int number, String question, String pick) {
    return 'Question $number: $question. Your pick: $pick.';
  }

  @override
  String get games_thisOrThat_writeQuestion => 'Write a question';

  @override
  String get games_thisOrThat_addToDeck => 'Add to my deck';

  @override
  String get games_thisOrThat_questionNotSaved => 'Your question could not be saved. Try again.';

  @override
  String get games_thisOrThat_giveFace => 'Give this choice a face';

  @override
  String get games_thisOrThat_makeItYours => 'Make it yours';

  @override
  String get games_thisOrThat_chooseBetween => 'What should you both choose between?';

  @override
  String get games_thisOrThat_keepItClear => 'Keep it clear, specific, and fun to reveal together.';

  @override
  String get games_thisOrThat_hintThis => 'Stay home';

  @override
  String get games_thisOrThat_hintThat => 'Head outside';

  @override
  String get games_thisOrThat_sectionMood => 'Mood';

  @override
  String get games_thisOrThat_sectionQuestion => 'Question';

  @override
  String get games_thisOrThat_hintQuestion => 'Perfect Sunday: stay home or head outside?';

  @override
  String get games_thisOrThat_chooseEmoji => 'Choose an emoji';

  @override
  String get games_thisOrThat_onlyMe => 'Only me';

  @override
  String get games_thisOrThat_shareWithPartner => 'Share with my partner';

  @override
  String get games_thisOrThat_onlyMeHint => 'You can still use it when choosing a card.';

  @override
  String get games_thisOrThat_sharedHint => 'It appears in both of your question decks.';

  @override
  String get games_thisOrThat_reminderFailed => 'The reminder could not be sent yet.';

  @override
  String games_thisOrThat_waitingFor(String name) {
    return 'Waiting for $name';
  }

  @override
  String get games_thisOrThat_revealOpens => 'The reveal opens as soon as they lock theirs in.';

  @override
  String get games_thisOrThat_sending => 'Sending…';

  @override
  String games_thisOrThat_nudge(String name) {
    return 'Nudge $name';
  }

  @override
  String get games_thisOrThat_leaveForNowTitle => 'Leave for now?';

  @override
  String get games_thisOrThat_leaveForNowBody => 'Your answers are locked in. You can come back when your partner has answered theirs.';

  @override
  String get games_thisOrThat_keepWaiting => 'Keep waiting';

  @override
  String get games_thisOrThat_leaveGame => 'Leave game';

  @override
  String get games_thisOrThat_nextNotReady => 'The next round is not ready yet. Try again.';

  @override
  String get games_thisOrThat_seeOurResult => 'See our result';

  @override
  String get games_thisOrThat_nextRound => 'Next round';

  @override
  String get games_thisOrThat_nextAnswer => 'Next answer';

  @override
  String get games_thisOrThat_skipToResult => 'Skip to our result';

  @override
  String get games_thisOrThat_you => 'You';

  @override
  String get games_thisOrThat_noMatchesSoFar => 'No matches so far';

  @override
  String games_thisOrThat_matchesSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches so far',
      one: '1 match so far',
    );
    return '$_temp0';
  }

  @override
  String get games_thisOrThat_theReveal => 'The reveal';

  @override
  String get games_thisOrThat_endWord => 'Complete';

  @override
  String games_thisOrThat_matchedOn(int count, int total) {
    return 'You matched on $count of $total.';
  }

  @override
  String get games_thisOrThat_endHeadlineSync => 'Very much in sync';

  @override
  String get games_thisOrThat_endHeadlineAlike => 'More alike than not';

  @override
  String get games_thisOrThat_endHeadlineSurprises => 'Full of surprises';

  @override
  String games_thisOrThat_endSubSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '1 time',
    );
    return 'You found the same side $_temp0. That deserves a rematch.';
  }

  @override
  String get games_thisOrThat_endSubAlike => 'A little alignment, a little discovery. Exactly the good stuff.';

  @override
  String get games_thisOrThat_endSubSurprises => 'Different answers are not misses. They are invitations to know each other better.';

  @override
  String get games_thisOrThat_talkAboutThis => 'Talk about this one';

  @override
  String get games_thisOrThat_previous => 'Previous';

  @override
  String get games_thisOrThat_noWrongAnswer => 'No wrong answer. Pick the one that feels true first.';

  @override
  String get games_thisOrThat_answersHidden => 'Your answers stay hidden until you have both locked in.';

  @override
  String get games_thisOrThat_waitingToConnect => 'Waiting to connect. Your picks are saved on this device.';

  @override
  String get games_thisOrThat_coach1 => 'Tap the THIS card or the THAT card to choose.';

  @override
  String games_thisOrThat_coach2(String name) {
    return 'Answer all ten, then lock them in. $name sees nothing until you have both locked in.';
  }

  @override
  String get games_thisOrThat_coach3 => 'When you have both locked in, every answer turns over.';

  @override
  String get games_thisOrThat_decksTitle => 'Our question decks';

  @override
  String get games_thisOrThat_decksIntro => 'Make the game sound more like the two of you.';

  @override
  String get games_thisOrThat_mine => 'Mine';

  @override
  String get games_thisOrThat_deckWaiting => 'Your deck is waiting';

  @override
  String get games_thisOrThat_deckWaitingBody => 'Write a choice that only the two of you could answer.';

  @override
  String games_thisOrThat_noSharedYet(String name) {
    return '$name has not shared a question yet';
  }

  @override
  String get games_thisOrThat_noSharedYetBody => 'Shared questions will appear here when they are ready.';

  @override
  String get games_thisOrThat_deckLoadFailed => 'This deck could not load';

  @override
  String get games_thisOrThat_deckLoadFailedBody => 'Check your connection and try again.';

  @override
  String games_thisOrThat_partnerIsDone(String name) {
    return '$name is done';
  }

  @override
  String get games_thisOrThat_showReveal => 'Show the reveal';

  @override
  String get games_thisOrThat_bothLockedIn => 'You\'re both locked in';

  @override
  String get games_thisOrThat_hereComesReveal => 'Here comes the reveal';

  @override
  String get games_thisOrThat_changeFailed => 'That change did not go through. Try again.';

  @override
  String get games_thisOrThat_deleteThisTitle => 'Delete this question?';

  @override
  String get games_thisOrThat_deleteThisBody => 'It will disappear from both question decks. Past game reveals stay unchanged.';

  @override
  String get games_thisOrThat_delete => 'Delete';

  @override
  String get games_thisOrThat_shareAnonTitle => 'Share anonymously?';

  @override
  String get games_thisOrThat_shareAnonBody => 'Other Attune couples may see this question. Your identity is never attached.';

  @override
  String get games_thisOrThat_share => 'Share';

  @override
  String get games_thisOrThat_reportWhy => 'Why are you reporting this?';

  @override
  String get games_thisOrThat_reportInappropriate => 'Inappropriate content';

  @override
  String get games_thisOrThat_reportHate => 'Hate speech';

  @override
  String get games_thisOrThat_reportExplicit => 'Too explicit for its tone';

  @override
  String get games_thisOrThat_reportOther => 'Something else';

  @override
  String get games_thisOrThat_withPartner => 'With partner';

  @override
  String get games_thisOrThat_community => 'Community';

  @override
  String get games_thisOrThat_questionActions => 'Question actions';

  @override
  String get games_thisOrThat_shareWithPartnerItem => 'Share with partner';

  @override
  String get games_thisOrThat_makePrivate => 'Make private';

  @override
  String get games_thisOrThat_removeFromCommunity => 'Remove from community';

  @override
  String get games_thisOrThat_shareAnonymously => 'Share anonymously';

  @override
  String get games_thisOrThat_reportQuestion => 'Report question';

  @override
  String games_thisOrThat_playedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Played $count times',
      one: 'Played 1 time',
    );
    return '$_temp0';
  }

  @override
  String get games_thisOrThat_deleteQuestionTitle => 'Delete question?';

  @override
  String get games_thisOrThat_deleteQuestionBody => 'This question will be removed for both you and your partner.';

  @override
  String get games_thisOrThat_cancel => 'Cancel';

  @override
  String get games_thisOrThat_shareOrPrivate => 'Share with partner / Make private';

  @override
  String get games_thisOrThat_reportBody => 'Why are you reporting this question?';

  @override
  String get games_thisOrThat_inappropriate => 'Inappropriate';

  @override
  String get games_thisOrThat_offensive => 'Offensive';

  @override
  String get games_thisOrThat_report => 'Report';

  @override
  String games_thisOrThat_usedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used $count times',
      one: 'Used 1 time',
    );
    return '$_temp0';
  }

  @override
  String get games_thisOrThat_matchTitleSame => 'Same wavelength';

  @override
  String get games_thisOrThat_matchTitleDifferent => 'A new thing to know';

  @override
  String get games_thisOrThat_matchLineSame => 'You both reached for the same side.';

  @override
  String get games_thisOrThat_matchLineDifferent => 'Different picks make the best conversations.';

  @override
  String get games_thisOrThat_matchSemanticsSame => 'You matched. You both chose the same answer.';

  @override
  String get games_thisOrThat_matchSemanticsDifferent => 'Different picks. You chose different answers.';

  @override
  String games_thisOrThat_cardSemantics(String side, String answer) {
    String _temp0 = intl.Intl.selectLogic(
      side,
      {
        'a': 'This',
        'other': 'That',
      },
    );
    return '$_temp0: $answer';
  }

  @override
  String games_thisOrThat_cardSemanticsLocked(String side, String answer) {
    String _temp0 = intl.Intl.selectLogic(
      side,
      {
        'a': 'This',
        'other': 'That',
      },
    );
    return 'Your locked pick. $_temp0: $answer';
  }

  @override
  String games_thisOrThat_pickSemantics(String owner, String answer) {
    return '$owner: $answer';
  }

  @override
  String get games_thisOrThat_cardOr => 'OR';

  @override
  String get games_truthOrDare_tone_connecting => 'Connecting';

  @override
  String get games_truthOrDare_tone_romantic => 'Romantic';

  @override
  String get games_truthOrDare_tone_playful => 'Playful';

  @override
  String get games_truthOrDare_tone_spicy => 'Spicy';

  @override
  String get games_truthOrDare_tone_intimate => 'Intimate';

  @override
  String get games_truthOrDare_toneDesc_connecting => 'Warm questions and gentle dares';

  @override
  String get games_truthOrDare_toneDesc_romantic => 'Soft, close and affectionate';

  @override
  String get games_truthOrDare_toneDesc_playful => 'Silly truths and sillier dares';

  @override
  String get games_truthOrDare_toneDesc_spicy => 'Flirty, with extra heat';

  @override
  String get games_truthOrDare_toneDesc_intimate => 'Adult prompts, and each of you is asked first';

  @override
  String get games_truthOrDare_howToPlay1 => 'Take turns. Whoever accepted the invite goes first.';

  @override
  String get games_truthOrDare_howToPlay2 => 'On your turn, choose an envelope: Truth or Dare. It opens to your question or your dare.';

  @override
  String get games_truthOrDare_howToPlay3 => 'Answer the truth, or do the dare and tap Done. Your partner confirms it before the next round.';

  @override
  String get games_truthOrDare_howToPlay4 => 'Ten rounds. There is no score.';

  @override
  String get games_truthOrDare_yourPrompts => 'Your prompts';

  @override
  String get games_truthOrDare_pastGames => 'Past games';

  @override
  String get games_truthOrDare_fromCommunity => 'From the community';

  @override
  String get games_truthOrDare_heroSemantics => 'TRUTH or DARE';

  @override
  String get games_truthOrDare_heroOr => 'or';

  @override
  String get games_truthOrDare_kindTruth => 'Truth';

  @override
  String get games_truthOrDare_kindDare => 'Dare';

  @override
  String get games_truthOrDare_leaveTitle => 'Leave this game?';

  @override
  String games_truthOrDare_leaveBody(String name) {
    return 'The game ends for you and $name.';
  }

  @override
  String get games_truthOrDare_sessionNotFound => 'Session not found.';

  @override
  String get games_truthOrDare_sessionExpired => 'Session expired';

  @override
  String get games_truthOrDare_sessionExpiredBody => 'This session is no longer active. Start a new game whenever you like.';

  @override
  String get games_truthOrDare_notJoinedYet => 'Not joined yet';

  @override
  String games_truthOrDare_invitationSentTo(String name) {
    return 'Invitation sent to $name';
  }

  @override
  String get games_truthOrDare_cancelInvitation => 'Cancel invitation';

  @override
  String get games_truthOrDare_waitingForYou => 'Waiting for you';

  @override
  String games_truthOrDare_invitedYou(String name) {
    return '$name invited you to play';
  }

  @override
  String get games_truthOrDare_intimateNote => 'This tone contains adult content. Do you want to play at this level?';

  @override
  String get games_truthOrDare_yesImIn => 'Yes, I’m in';

  @override
  String get games_truthOrDare_letsPlay => 'Let’s play!';

  @override
  String get games_truthOrDare_declineSpicy => 'Decline — play at Spicy instead';

  @override
  String get games_truthOrDare_maybeLater => 'Maybe later';

  @override
  String games_truthOrDare_toneFact(String tone) {
    return '$tone tone';
  }

  @override
  String get games_truthOrDare_minutesFact => '~15 minutes';

  @override
  String games_truthOrDare_roundsFact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String get games_truthOrDare_you => 'You';

  @override
  String games_truthOrDare_confirmedDare(String name) {
    return '$name confirmed your dare';
  }

  @override
  String get games_truthOrDare_nextRoundNote => 'On to the next round.';

  @override
  String games_truthOrDare_announceChose(String who, String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'truth': 'Truth',
        'other': 'Dare',
      },
    );
    return '$who chose $_temp0';
  }

  @override
  String get games_truthOrDare_leaveForNowTitle => 'Leave for now?';

  @override
  String get games_truthOrDare_leaveForNowBody => 'Your progress is saved. The game stays in your chat, and you can pick it up from there.';

  @override
  String get games_truthOrDare_leave => 'Leave';

  @override
  String games_truthOrDare_waitingAnswer(String name) {
    return 'Waiting for $name\'s answer';
  }

  @override
  String games_truthOrDare_saysDareDone(String name) {
    return '$name says the dare is done. Did they do it?';
  }

  @override
  String get games_truthOrDare_answerNotSent => 'Your answer could not be sent. Try again.';

  @override
  String get games_truthOrDare_yesTheyDidIt => 'Yes, they did it';

  @override
  String get games_truthOrDare_notYet => 'Not yet';

  @override
  String games_truthOrDare_waitingDoDare(String name) {
    return 'Waiting for $name to do the dare';
  }

  @override
  String games_truthOrDare_isChoosing(String name) {
    return '$name is choosing…';
  }

  @override
  String games_truthOrDare_theirTurnToChoose(String name) {
    return 'It\'s $name\'s turn to choose';
  }

  @override
  String get games_truthOrDare_envelopeNotOpened => 'Your envelope could not be opened.';

  @override
  String get games_truthOrDare_sendIt => 'Send it';

  @override
  String games_truthOrDare_seesOnceSent(String name) {
    return '$name sees this once you send it.';
  }

  @override
  String games_truthOrDare_waitingConfirm(String name) {
    return 'Waiting for $name to confirm';
  }

  @override
  String get games_truthOrDare_doneNotSent => 'Done could not be sent. Try again.';

  @override
  String get games_truthOrDare_done => 'Done';

  @override
  String get games_truthOrDare_sent => 'Sent';

  @override
  String games_truthOrDare_notConfirmedYet(String name) {
    return '$name hasn\'t confirmed it yet';
  }

  @override
  String games_truthOrDare_confirmsOnDone(String name) {
    return '$name confirms it once you tap Done.';
  }

  @override
  String get games_truthOrDare_chooseEnvelope => 'Choose an envelope';

  @override
  String get games_truthOrDare_answerHint => 'Say it how you would say it out loud...';

  @override
  String get games_truthOrDare_seeHowItWent => 'See how it went';

  @override
  String get games_truthOrDare_nextRound => 'Next round';

  @override
  String games_truthOrDare_didIt(String name) {
    return '$name did it.';
  }

  @override
  String get games_truthOrDare_keptYours => 'You kept this one to yourself.';

  @override
  String games_truthOrDare_keptTheirs(String name) {
    return '$name kept this one to themselves.';
  }

  @override
  String games_truthOrDare_isReading(String name) {
    return '$name is reading it.';
  }

  @override
  String get games_truthOrDare_endHeadline => 'That was the game';

  @override
  String get games_truthOrDare_endWord => 'Complete';

  @override
  String games_truthOrDare_tally(String who, String truths, String dares) {
    return '$who: $truths, $dares.';
  }

  @override
  String games_truthOrDare_truthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count truths',
      one: '1 truth',
    );
    return '$_temp0';
  }

  @override
  String games_truthOrDare_daresCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dares',
      one: '1 dare',
    );
    return '$_temp0';
  }

  @override
  String games_truthOrDare_dareDoneBy(String name) {
    return '$name did the dare';
  }

  @override
  String get games_truthOrDare_stayedWithUs => 'the one that stayed with us';

  @override
  String get games_truthOrDare_wentWrongGoBack => 'Something went wrong. Go back and try again.';

  @override
  String get games_truthOrDare_noHistory => 'No game history yet';

  @override
  String get games_truthOrDare_noHistoryBody => 'Play a game of Truth or Dare to see your history here.';

  @override
  String games_truthOrDare_truthsChip(int count) {
    return 'Truths: $count';
  }

  @override
  String games_truthOrDare_daresChip(int count) {
    return 'Dares: $count';
  }

  @override
  String games_truthOrDare_roundsChip(int count) {
    return 'Rounds: $count';
  }

  @override
  String get games_truthOrDare_questionSaved => 'Question saved!';

  @override
  String get games_truthOrDare_questionNotSaved => 'Your question could not be saved. Try again.';

  @override
  String get games_truthOrDare_writeQuestion => 'Write a question';

  @override
  String get games_truthOrDare_saveQuestion => 'Save question';

  @override
  String get games_truthOrDare_sectionType => 'Type';

  @override
  String get games_truthOrDare_typeTruth => '🗣 Truth';

  @override
  String get games_truthOrDare_typeDare => '🎯 Dare';

  @override
  String get games_truthOrDare_questionLabel => 'Question';

  @override
  String get games_truthOrDare_dareInstruction => 'Dare instruction';

  @override
  String get games_truthOrDare_hintTruth => 'e.g., What is something you have never told anyone?';

  @override
  String get games_truthOrDare_hintDare => 'e.g., Send a voice note saying three things you love about your partner';

  @override
  String get games_truthOrDare_sectionTone => 'Tone';

  @override
  String get games_truthOrDare_private => 'Private';

  @override
  String get games_truthOrDare_sharedWithPartner => 'Shared with your partner';

  @override
  String get games_truthOrDare_privateHint => 'Only you can see and use this question';

  @override
  String get games_truthOrDare_sharedHint => 'Your partner can see and use this question';

  @override
  String get games_truthOrDare_mine => 'Mine';

  @override
  String get games_truthOrDare_noCustom => 'No custom questions yet';

  @override
  String get games_truthOrDare_noCustomBody => 'Create your own Truth or Dare questions for you and your partner.';

  @override
  String get games_truthOrDare_noShared => 'No shared questions yet';

  @override
  String games_truthOrDare_noSharedBody(String name) {
    return '$name has not shared a question yet.';
  }

  @override
  String get games_truthOrDare_reportThanks => 'Thank you for reporting. We will review it.';

  @override
  String get games_truthOrDare_changeFailed => 'That change did not go through. Try again.';

  @override
  String get games_truthOrDare_deleteTitle => 'Delete question?';

  @override
  String get games_truthOrDare_deleteBody => 'This question will be removed for you and your partner.';

  @override
  String get games_truthOrDare_cancel => 'Cancel';

  @override
  String get games_truthOrDare_delete => 'Delete';

  @override
  String get games_truthOrDare_reportTitle => 'Report question';

  @override
  String get games_truthOrDare_reportBody => 'Why are you reporting this question?';

  @override
  String get games_truthOrDare_inappropriate => 'Inappropriate';

  @override
  String get games_truthOrDare_offensive => 'Offensive';

  @override
  String get games_truthOrDare_questionActions => 'Question actions';

  @override
  String get games_truthOrDare_shareWithPartner => 'Share with your partner';

  @override
  String get games_truthOrDare_makePrivate => 'Make private';

  @override
  String get games_truthOrDare_report => 'Report';

  @override
  String games_truthOrDare_usedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used $count times',
      one: 'Used 1 time',
    );
    return '$_temp0';
  }

  @override
  String games_truthOrDare_writtenBy(String author) {
    return 'Written by $author';
  }

  @override
  String get games_truthOrDare_yourAnswer => 'Your answer';

  @override
  String games_truthOrDare_characterCount(int count, int max) {
    return '$count of $max characters';
  }

  @override
  String get games_truthOrDare_opensTruth => 'Opens a truth question';

  @override
  String get games_truthOrDare_opensDare => 'Opens a dare';

  @override
  String get games_truthOrDare_couldNotStart => 'Could not start Truth or Dare right now.';

  @override
  String get games_truthOrDare_needsRelationship => 'Games unlock only for an active relationship.';

  @override
  String get games_truthOrDare_intimateDialogTitle => 'Intimate tone';

  @override
  String get games_truthOrDare_intimateDialogBody => 'This tone contains adult content intended for committed couples. Your partner will need to confirm before the game starts.';

  @override
  String get games_truthOrDare_yesSetIntimate => 'Yes, set Intimate';

  @override
  String games_paintBall_battleTitle(int round) {
    return 'Paint Ball - Round $round';
  }

  @override
  String get games_paintBall_sessionEnded => 'This session has ended.';

  @override
  String get games_paintBall_knockout => 'Knockout';

  @override
  String get games_paintBall_howToTitle => 'How to Play';

  @override
  String get games_paintBall_howToBody => 'Choose one shield to hide behind, then choose where you think your partner hid. Both choices are sent together.\n\nA correct read removes one life. After each shot, you learn where your partner really was. The first move is a free opening because nobody has hidden yet.\n\nAt zero lives, one optional Truth or Dare prompt closes the game.';

  @override
  String get games_paintBall_retry => 'Retry';

  @override
  String games_paintBall_retryAvailable(String message) {
    return '$message. Retry available.';
  }

  @override
  String get games_paintBall_dismissError => 'Dismiss error';

  @override
  String get games_paintBall_tapTarget => 'Tap a target.';

  @override
  String get games_paintBall_tapYourself => 'Tap yourself to fire.';

  @override
  String get games_paintBall_errorNotYourTurn => 'It\'s not your turn.';

  @override
  String get games_paintBall_errorGameEnded => 'This game has already ended.';

  @override
  String get games_paintBall_errorCouldNotSend => 'Could not send that turn. Please try again.';

  @override
  String get games_paintBall_errorNoPenalty => 'No pending penalty to resolve.';

  @override
  String get games_paintBall_errorGeneric => 'Something went wrong. Please try again.';

  @override
  String games_paintBall_livesSemantics(String theirs, int opponentLives, int myLives, String turn) {
    String _temp0 = intl.Intl.pluralLogic(
      opponentLives,
      locale: localeName,
      other: '$opponentLives lives',
      one: '1 lives',
    );
    String _temp1 = intl.Intl.pluralLogic(
      myLives,
      locale: localeName,
      other: '$myLives lives',
      one: '1 lives',
    );
    return '$theirs has $_temp0. You have $_temp1. $turn';
  }

  @override
  String get games_paintBall_turnYours => 'It is your turn.';

  @override
  String games_paintBall_turnTheirs(String name) {
    return 'It is $name\'s turn.';
  }

  @override
  String get games_paintBall_them => 'Them';

  @override
  String get games_paintBall_you => 'You';

  @override
  String get games_paintBall_theirMove => 'Their move';

  @override
  String get games_paintBall_yourCover => 'Your cover';

  @override
  String get games_paintBall_theirCover => 'Their cover';

  @override
  String games_paintBall_sameSpot(int count) {
    return 'SAME SPOT x$count';
  }

  @override
  String games_paintBall_targetLabel(String position) {
    String _temp0 = intl.Intl.selectLogic(
      position,
      {
        'left': 'Left target',
        'middle': 'Middle target',
        'right': 'Right target',
        'other': 'Unknown target',
      },
    );
    return '$_temp0';
  }

  @override
  String games_paintBall_coverLabel(String position) {
    String _temp0 = intl.Intl.selectLogic(
      position,
      {
        'left': 'Left cover',
        'middle': 'Middle cover',
        'right': 'Right cover',
        'other': 'Unknown cover',
      },
    );
    return '$_temp0';
  }

  @override
  String get games_paintBall_noLivesYou => 'You have no lives remaining';

  @override
  String get games_paintBall_noLivesPartner => 'Your partner has no lives remaining';

  @override
  String get games_paintBall_knockedOut => 'Knocked out';

  @override
  String get games_paintBall_finalHit => 'Final hit';

  @override
  String get games_paintBall_penaltyTruth => 'Truth';

  @override
  String get games_paintBall_penaltyDare => 'Dare';

  @override
  String get games_paintBall_oneLastMoment => 'One last moment';

  @override
  String get games_paintBall_completeOrSkip => 'Complete it if it feels fun, or skip it freely.';

  @override
  String get games_paintBall_promptMissing => 'This prompt could not be loaded. You can skip and finish the game.';

  @override
  String get games_paintBall_complete => 'Complete';

  @override
  String get games_paintBall_skipThisOne => 'Skip this one';

  @override
  String get games_paintBall_skipNote => 'Skipping changes nothing between you and is never recorded as something owed.';

  @override
  String get games_paintBall_youReadRight => 'You read them right.';

  @override
  String games_paintBall_partnerHasPrompt(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'dare': 'dare',
        'other': 'truth',
      },
    );
    return 'Your partner has a $_temp0 prompt they can complete or skip. Both choices are completely fine.';
  }

  @override
  String get games_paintBall_waitingWrapUp => 'Waiting for them to wrap up';

  @override
  String get games_paintBall_niceRead => 'Nice read.';

  @override
  String get games_paintBall_finalHitYou => 'You landed the final hit.';

  @override
  String get games_paintBall_finalHitPartner => 'Your partner landed the final hit.';

  @override
  String get games_paintBall_yourHits => 'Your hits';

  @override
  String games_paintBall_partnerHits(String name) {
    return '$name\'s hits';
  }

  @override
  String get games_paintBall_skipped => 'Skipped';

  @override
  String get games_paintBall_completed => 'Completed';

  @override
  String get games_paintBall_tryAnotherGame => 'Try another game';

  @override
  String get games_paintBall_recapNote => 'This recap belongs only to this game. Attune does not keep a running score.';

  @override
  String get games_paintBall_historyLoadFailed => 'Could not load Paint Ball history.';

  @override
  String get games_paintBall_hideTitle => 'Hide this game?';

  @override
  String get games_paintBall_hideBody => 'It will disappear only from your history. Your partner keeps their copy.';

  @override
  String get games_paintBall_cancel => 'Cancel';

  @override
  String get games_paintBall_hide => 'Hide';

  @override
  String get games_paintBall_hideFailed => 'Could not hide that game. Try again.';

  @override
  String get games_paintBall_historyTitle => 'Paint Ball history';

  @override
  String get games_paintBall_noFinished => 'No finished games yet';

  @override
  String get games_paintBall_noFinishedBody => 'Completed matches will appear here, one game at a time.';

  @override
  String get games_paintBall_loadMore => 'Load more';

  @override
  String get games_paintBall_historyWon => 'You landed the final hit';

  @override
  String get games_paintBall_historyLost => 'Your partner won';

  @override
  String games_paintBall_historyLine(String tone, String kind, String outcome, String date) {
    String _temp0 = intl.Intl.selectLogic(
      tone,
      {
        'connecting': 'Connecting',
        'romantic': 'Romantic',
        'other': 'Playful',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      kind,
      {
        'dare': 'Dare',
        'other': 'Truth',
      },
    );
    String _temp2 = intl.Intl.selectLogic(
      outcome,
      {
        'skipped': 'skipped',
        'other': 'completed',
      },
    );
    return '$_temp0 - $_temp1 $_temp2 - $date';
  }

  @override
  String get games_paintBall_gameOptions => 'Game options';

  @override
  String get games_paintBall_hideFromHistory => 'Hide from my history';

  @override
  String get games_paintBall_lobbyTagline => 'A quick read on the person you know best';

  @override
  String get games_paintBall_howItWorks => 'How it works';

  @override
  String get games_paintBall_howItWorksBody => 'Choose where to hide and where you think your partner hid. A correct read removes one life; every reveal gives you a clue for the next turn.';

  @override
  String get games_paintBall_featureLives => 'Lives';

  @override
  String get games_paintBall_featureChoices => 'Choices';

  @override
  String get games_paintBall_featurePrompt => 'Prompt';

  @override
  String get games_paintBall_chooseTone => 'Choose your tone';

  @override
  String get games_paintBall_tonePlayful => 'Playful';

  @override
  String get games_paintBall_toneConnecting => 'Connecting';

  @override
  String get games_paintBall_toneRomantic => 'Romantic';

  @override
  String get games_paintBall_includePartnerPrompts => 'Include shared partner prompts';

  @override
  String get games_paintBall_includePartnerPromptsHint => 'If none fit this tone, Attune uses its own prompt instead.';

  @override
  String games_paintBall_invitedAtTone(String tone) {
    String _temp0 = intl.Intl.selectLogic(
      tone,
      {
        'connecting': 'connecting',
        'romantic': 'romantic',
        'other': 'playful',
      },
    );
    return 'Your partner invited you to play at the $_temp0 tone.';
  }

  @override
  String get games_paintBall_invitationSent => 'Invitation sent. Your partner can answer whenever they are ready.';

  @override
  String get games_paintBall_penaltyReady => 'Penalty is ready.';

  @override
  String get games_paintBall_gameInProgress => 'Game in progress.';

  @override
  String get games_paintBall_sessionComplete => 'Session complete.';

  @override
  String get games_paintBall_cancelInvitation => 'Cancel invitation';

  @override
  String get games_paintBall_startGame => 'Start game';

  @override
  String get games_paintBall_resumeGame => 'Resume game';

  @override
  String get games_constellation_title => 'Constellation';

  @override
  String get games_constellation_restart => 'Restart';

  @override
  String get games_constellation_madeTogether => 'You made this together.';

  @override
  String games_constellation_turn(String player) {
    return '$player\'s turn';
  }

  @override
  String games_constellation_progress(int played, int total) {
    return '$played of $total';
  }

  @override
  String get games_constellation_again => 'Again';

  @override
  String get games_constellation_tapStar => 'Tap a glowing star.';

  @override
  String get games_dotsAndBoxes_title => 'Dots and Boxes';

  @override
  String get games_dotsAndBoxes_newGame => 'New game';

  @override
  String games_dotsAndBoxes_result(String first, int firstScore, String second, int secondScore) {
    return '$first took $firstScore, $second took $secondScore.';
  }

  @override
  String get games_dotsAndBoxes_hintChoose => 'Tap a gap to choose a line.';

  @override
  String get games_dotsAndBoxes_hintConfirm => 'Tap it again to draw it.';

  @override
  String games_dotsAndBoxes_gamesWon(int count) {
    return '$count won';
  }

  @override
  String get games_loveMap_openError => 'Could not open your Love Map. Please try again.';

  @override
  String get games_loveMap_nothingNew => 'Nothing new right now. More prompts arrive each week.';

  @override
  String get games_loveMap_subjectPrompt => 'Answer honestly about yourself — your partner is trying to read you.';

  @override
  String get games_loveMap_hintSubject => 'What\'s actually true for you right now?';

  @override
  String get games_loveMap_hintGuess => 'What do you think they would say?';

  @override
  String get games_loveMap_submit => 'Submit';

  @override
  String get games_loveMap_youSaid => 'You said';

  @override
  String games_loveMap_partnerSaid(String name) {
    return '$name said';
  }

  @override
  String get games_loveMap_sixMonthsAgo => 'Six months ago you said';

  @override
  String games_loveMap_newCount(int count) {
    return '$count new';
  }

  @override
  String games_loveMap_coverage(int answered, int total) {
    return 'You know $answered of $total answers';
  }

  @override
  String get games_mirror_subjectPrompt => 'Answer honestly about yourself — your partner is trying to read you.';

  @override
  String get games_mirror_hintSubject => 'What\'s actually true for you right now?';

  @override
  String get games_mirror_hintGuess => 'What do you think they would say?';

  @override
  String get games_mirror_submit => 'Submit';

  @override
  String get games_mirror_youSaid => 'You said';

  @override
  String games_mirror_partnerGuessed(String name) {
    return '$name guessed';
  }

  @override
  String get games_mirror_readRight => 'Did they read you right?';

  @override
  String get games_mirror_notQuite => 'Not quite';

  @override
  String get games_mirror_yes => 'Yes';

  @override
  String get games_scenario_situationLabel => 'the situation';

  @override
  String get games_scenario_unavailable => 'This question is unavailable right now.';

  @override
  String get games_scenario_whatWouldYouDo => 'what would you do?';

  @override
  String get games_slidingScale_submit => 'Submit';

  @override
  String get games_session_startError => 'Could not start this game. Please try again.';

  @override
  String get games_session_leaveTitle => 'Leave this game?';

  @override
  String get games_session_leaveBody => 'Your answers so far are discarded, and you can start the game again whenever you like.';

  @override
  String get games_session_leave => 'Leave';

  @override
  String get games_session_leaveTooltip => 'Leave this game';

  @override
  String get games_session_invitationSent => 'Invitation sent.';

  @override
  String get games_session_invitationNoRush => 'The game starts when they open it. There is no rush and no clock.';

  @override
  String get games_session_cancelInvitation => 'Cancel invitation';

  @override
  String get games_session_sameAnswer => 'you both said the same thing';

  @override
  String get games_session_you => 'You';

  @override
  String get games_session_partner => 'Partner';

  @override
  String get games_session_theEnd => 'that is the end';

  @override
  String games_session_scoreOf(int total) {
    return 'of $total times you read them right';
  }

  @override
  String get games_session_showedUp => 'You both showed up for that one.';

  @override
  String get games_session_done => 'Done';

  @override
  String get games_session_notAvailable => 'This game is not available yet.';

  @override
  String get games_session_answerSaved => 'Your answer is saved. You can carry on in the chat — we will let you know when they answer.';

  @override
  String get games_session_noAnswer => 'No answer recorded.';
}
