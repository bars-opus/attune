// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Nano Embryo';

  @override
  String get appDescription => 'Ton application innovante';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonLogin => 'Se connecter';

  @override
  String get commonLogout => 'Se déconnecter';

  @override
  String get commonDone => 'OK';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonAccept => 'Accepter';

  @override
  String get commonReject => 'Refuser';

  @override
  String get introGetStarted => 'Commencer';

  @override
  String get actionsBlock => 'Bloquer l\'utilisateur';

  @override
  String get actionsReport => 'Signaler l\'utilisateur';

  @override
  String get actionsSend => 'Envoyer dans la discussion';

  @override
  String get actionsShare => 'Partager';

  @override
  String get actionsCopy => 'Copier le lien';

  @override
  String get appInfoVersion => 'Version';

  @override
  String get appInfoSupportEmail => 'E-mail du support';

  @override
  String get appInfoAbout => 'L\'amour, les rencontres et toi, dans un seul endroit calme.';

  @override
  String get appInfoVersionCopied => 'Version copiée';

  @override
  String get appInfoCopyVersionHint => 'La copie, pour un message au support';

  @override
  String get appInfoWhy => 'Pourquoi Attune';

  @override
  String get appInfoWhySubtitle => 'Ce que nous construisons, et pourquoi';

  @override
  String get appInfoWebsite => 'Site web';

  @override
  String get appInfoLicences => 'Licences open source';

  @override
  String get appInfoLicencesSubtitle => 'Les logiciels avec lesquels Attune est construit';

  @override
  String introTitle(String appName) {
    return 'Bienvenue sur $appName';
  }

  @override
  String get introFeature1Title => 'Suis ta progression';

  @override
  String get introFeature1Description => 'Suis tes étapes de développement grâce à des analyses et des informations détaillées';

  @override
  String get introFeature2Title => 'Découvre les modèles';

  @override
  String get introFeature2Description => 'Découvre des composants et des écrans prêts à l\'emploi pour développer rapidement';

  @override
  String get introFeature3Title => 'Démarre vite';

  @override
  String get introFeature3Description => 'Lance ton projet sans configuration, avec les bonnes pratiques';

  @override
  String get appleSignIn => 'Se connecter avec Apple';

  @override
  String get googleSignIn => 'Se connecter avec Google';

  @override
  String get appleRegister => 'Continuer avec Apple';

  @override
  String get googleRegister => 'Continuer avec Google';

  @override
  String get emailAndPassword => 'Saisis ton e-mail et ton mot de passe';

  @override
  String get signInTitle => 'Se connecter';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get legalConsentPart1 => 'Lis attentivement les ';

  @override
  String get legalConsentPart2 => 'conditions générales';

  @override
  String legalConsentPart3(String appName) {
    return ' et les autres documents juridiques qui encadrent ton utilisation de $appName.';
  }

  @override
  String get emailTitle => 'E-mail';

  @override
  String get passwordTitle => 'Mot de passe';

  @override
  String get loginEmailLabel => 'Adresse e-mail';

  @override
  String get loginEmailHint => 'Saisis ton e-mail';

  @override
  String get loginPasswordLabel => 'Mot de passe';

  @override
  String get loginPasswordHint => 'Saisis ton mot de passe';

  @override
  String get loginForgotPasswordPart1 => 'Tu as oublié ton mot de passe ? ';

  @override
  String get loginForgotPasswordPart2 => 'Appuie ici';

  @override
  String get loginForgotPasswordPart3 => ' pour le réinitialiser.';

  @override
  String get commonConfirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get commonConfirmPasswordHint => 'Confirme ton mot de passe';

  @override
  String get commonPasswordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get commonPasswordConfirmRequired => 'Confirme ton mot de passe';

  @override
  String commonFieldIsValid(String field) {
    return '$field est valide';
  }

  @override
  String get commonPleaseWait => 'Attends que l\'opération en cours se termine';

  @override
  String get commonUnexpectedError => 'Une erreur inattendue s\'est produite. Réessaie.';

  @override
  String get commonSomethingWentWrong => 'Un problème est survenu. Réessaie.';

  @override
  String get commonEnterEmailAndRetry => 'Saisis ton adresse e-mail et réessaie';

  @override
  String get commonLearnMore => 'En savoir plus';

  @override
  String get authSignUpVerificationSent => 'E-mail de vérification envoyé. Regarde dans ta boîte de réception.';

  @override
  String authSignUpFailed(String error) {
    return 'L\'inscription a échoué : $error';
  }

  @override
  String get authForgotPasswordTitle => 'Mot de passe oublié ?';

  @override
  String get authForgotPasswordSubtitle => 'Saisis ton e-mail et nous t\'enverrons un lien pour réinitialiser ton mot de passe.';

  @override
  String get authSendResetLink => 'Envoyer le lien de réinitialisation';

  @override
  String get authBackToSignIn => 'Retour à la connexion';

  @override
  String get authUsernameScreenTitle => 'Choisis ton nom d\'utilisateur';

  @override
  String get authUsernameScreenSubtitle => 'C\'est ainsi que les autres te verront. Tu pourras le modifier plus tard.';

  @override
  String get authUsernameLabel => 'Nom d\'utilisateur';

  @override
  String get authUsernameHint => 'Saisis un nom d\'utilisateur';

  @override
  String authUsernameMinLength(int min) {
    return 'Le nom d\'utilisateur doit contenir au moins $min caractères';
  }

  @override
  String authUsernameMaxLength(int max) {
    return 'Le nom d\'utilisateur doit contenir au plus $max caractères';
  }

  @override
  String get authUsernameFormatError => 'Seuls les lettres, les chiffres et les tirets bas sont autorisés';

  @override
  String get authUsernameTaken => 'Ce nom d\'utilisateur est déjà pris';

  @override
  String get authUsernameCheckError => 'Impossible de vérifier si ce nom d\'utilisateur est disponible. Réessaie.';

  @override
  String get authUsernameSaveError => 'Impossible d\'enregistrer ton nom d\'utilisateur. Réessaie.';

  @override
  String get authUsernameSavedSuccess => 'Nom d\'utilisateur enregistré';

  @override
  String get authUpdatePasswordTitle => 'Créer un nouveau mot de passe';

  @override
  String get authUpdatePasswordButton => 'Mettre à jour le mot de passe';

  @override
  String get authUpdatePasswordSuccess => 'Mot de passe mis à jour. Connecte-toi à nouveau.';

  @override
  String get authPasswordResetSentTitle => 'Regarde dans ta boîte mail';

  @override
  String get authPasswordResetSentBody => 'Nous avons envoyé un lien de réinitialisation du mot de passe à';

  @override
  String get authPasswordResetSentNote => 'Appuie sur le lien dans l\'e-mail pour choisir un nouveau mot de passe. Le lien expire dans 1 heure.';

  @override
  String get authGuestHello => 'Bonjour !';

  @override
  String authGuestOverview(String appName) {
    return 'Tu parcours $appName en tant qu\'invité. Connecte-toi avec ton numéro de téléphone pour commencer ton espace partagé avec ton partenaire. Cela prend quelques secondes.';
  }

  @override
  String authIntroTitle(String appName) {
    return 'Bienvenue sur\n$appName';
  }

  @override
  String get authIntroSubtitle => 'Bienvenue sur la plateforme que nous avons créée pour toi. Profites-en et amuse-toi, le meilleur t\'attend.';

  @override
  String get authReadLegalities => 'Lire les mentions légales';

  @override
  String get authPasswordRequired => 'Saisis ton mot de passe';

  @override
  String get authCreatingAccount => 'Création du compte...';

  @override
  String get authAccountCreatedSuccess => 'Compte créé';

  @override
  String get authCheckEmailToConfirm => 'Regarde tes e-mails pour confirmer ton compte';

  @override
  String get authSigningInWithGoogle => 'Connexion avec Google...';

  @override
  String authGoogleSignInFailed(String error) {
    return 'La connexion avec Google a échoué : $error';
  }

  @override
  String get authAuthenticatingWithApple => 'Authentification avec Apple...';

  @override
  String authAppleSignInFailed(String error) {
    return 'La connexion avec Apple a échoué : $error';
  }

  @override
  String get authSendingResetEmail => 'Envoi de l\'e-mail de réinitialisation...';

  @override
  String get authResetEmailSent => 'E-mail de réinitialisation envoyé. Regarde dans ta boîte de réception.';

  @override
  String authPasswordResetFailed(String error) {
    return 'La réinitialisation du mot de passe a échoué : $error';
  }

  @override
  String get authVerifyEmailTitle => 'Regarde dans ta boîte mail';

  @override
  String get authVerifyEmailSubtitle => 'Nous avons envoyé un lien de confirmation à';

  @override
  String get authVerifyEmailNote => 'Appuie sur le lien dans l\'e-mail pour vérifier ton compte et continuer.';

  @override
  String get authConfirmationResent => 'E-mail de confirmation renvoyé. Regarde dans ta boîte de réception.';

  @override
  String get authResendFailed => 'Impossible de renvoyer l\'e-mail. Réessaie.';

  @override
  String get authResendEmailButton => 'Renvoyer l\'e-mail de confirmation';

  @override
  String authResendEmailCooldown(int seconds) {
    return 'Renvoyer l\'e-mail ($seconds s)';
  }

  @override
  String get currencySelectorPlaceholder => 'Choisis une devise';

  @override
  String get currencySelectorNoSelected => 'Aucune devise sélectionnée';

  @override
  String get currencySelectorTitle => 'Choisir une devise';

  @override
  String get currencySelectorSearchHint => 'Recherche par devise, code ou drapeau...';

  @override
  String get currencySelectorNoResults => 'Aucune devise trouvée';

  @override
  String get discoverScreenTitle => 'Découvrir';

  @override
  String get discoverSearchHint => 'Rechercher...';

  @override
  String get discoverAllShopsRegion => 'Toutes les boutiques de ta région';

  @override
  String get discoverAllFreelancers => 'Tous les indépendants près de chez toi';

  @override
  String get discoverMarketplaceTitle => 'Marketplace';

  @override
  String get discoverMarketplaceSubtitle => 'Achète des produits de beauté avec paiement à la livraison';

  @override
  String get discoverBrowseProducts => 'Parcourir les produits';

  @override
  String get discoverMyOrders => 'Mes commandes';

  @override
  String get discoverCartTooltip => 'Panier';

  @override
  String get homeScheduleTabLabel => 'Agenda';

  @override
  String get homeDashboardTabLabel => 'Tableau de bord';

  @override
  String get homeMapTabLabel => 'Carte';

  @override
  String get validationRequired => 'Ce champ est obligatoire';

  @override
  String get validationEmailInvalid => 'Saisis une adresse e-mail valide';

  @override
  String validationPasswordLength(int minLength) {
    return 'Le mot de passe doit contenir au moins $minLength caractères';
  }

  @override
  String get validationPasswordUppercase => 'Le mot de passe doit contenir au moins une majuscule';

  @override
  String get loggingInIndicatorText => 'Connexion...';

  @override
  String get loginSuccessful => 'Connexion réussie\nContent de te revoir';

  @override
  String get errorLoginFailed => 'La connexion a échoué. Vérifie tes identifiants';

  @override
  String get errorNetwork => 'Erreur réseau. Vérifie ta connexion';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get profileTitle => 'Profil';

  @override
  String get chatTitle => 'Discussion';

  @override
  String get editProfileNameFieldTitle => 'Nom';

  @override
  String get editProfileNameFieldLabel => 'Nom complet';

  @override
  String get editProfileUserFieldNameTitle => 'Nom d\'utilisateur';

  @override
  String get editProfileUsernameFieldLabel => '@nomdutilisateur';

  @override
  String get editProfileBioFieldTitle => 'Bio';

  @override
  String get editProfileBioFieldLabel => 'Parle-nous de toi';

  @override
  String get editProfileScreenTitle => 'Modifier le profil';

  @override
  String get editProfileSettingTitle => 'Réglages du compte';

  @override
  String get editProfileSettingSubtitle => 'Gère ton compte';

  @override
  String get editProfileScreenEditShopTitle => 'Modifier la boutique';

  @override
  String get editProfileScreenEditShopSubtitle => 'Modifie les informations de ta boutique';

  @override
  String get languageScreenSubtitle => 'Choisis ta langue préférée pour l\'interface de l\'application.\nCela ne change pas les réglages de ton appareil.';

  @override
  String get languageScreeUseDeviceLang => 'Utiliser la langue de l\'appareil.';

  @override
  String get languageScreeUseDeviceLangNote => 'Cela reviendra à la langue du système de ton appareil.';

  @override
  String get settingsScreenTitle => 'Réglages';

  @override
  String get accountSectionTitle => 'Compte';

  @override
  String get profileItemTitle => 'Profil';

  @override
  String get profileItemSubtitle => 'Gère tes données personnelles';

  @override
  String get locationItemTitle => 'Changer de lieu';

  @override
  String get locationItemSubtitle => 'Change ta ville actuelle';

  @override
  String get saveItemTitle => 'Contenus enregistrés';

  @override
  String get saveItemSubtitle => 'Les contenus que tu as enregistrés';

  @override
  String get notificationsItemTitle => 'Notifications';

  @override
  String get notificationsItemSubtitle => 'Rappels de discussion, de tâches et d\'objectifs';

  @override
  String get mutedItemTitle => 'Comptes masqués';

  @override
  String get mutedItemSubtitle => 'Les comptes d\'Avis anonymes que tu as masqués';

  @override
  String get qrCodeItemTitle => 'Partager le code QR';

  @override
  String get qrCodeItemSubtitle => 'Partage le code QR de ton compte';

  @override
  String get shareProfileItemTitle => 'Partager le profil';

  @override
  String get shareProfileItemSubtitle => 'Partage ton profil avec tes amis';

  @override
  String get appSettingsSectionTitle => 'Réglages de l\'application';

  @override
  String get appSettingsSectionSubtitle => 'Personnalise ton expérience';

  @override
  String get themeItemTitle => 'Thème';

  @override
  String get themeItemSubtitle => 'Clair, sombre ou système';

  @override
  String get languageItemTitle => 'Langue';

  @override
  String get languageItemSubtitle => 'Change la langue de l\'application';

  @override
  String get biometricItemTitle => 'Connexion biométrique';

  @override
  String get biometricItemSubtitle => 'Utilise Face ID ou Touch ID';

  @override
  String get supportSectionTitle => 'Assistance';

  @override
  String get guideItemTitle => 'Guide d\'utilisation';

  @override
  String get guideItemSubtitle => 'Documentation et tutoriels';

  @override
  String get helpItemTitle => 'Aide';

  @override
  String get helpItemSubtitle => 'Des réponses, et comment nous joindre';

  @override
  String get feedbackItemTitle => 'Envoyer un avis';

  @override
  String get feedbackItemSubtitle => 'Partage ce que tu en penses';

  @override
  String get rateItemTitle => 'Noter l\'application';

  @override
  String get rateItemSubtitle => 'Laisse un avis';

  @override
  String appInfoItemTitle(String appName) {
    return 'À propos de $appName';
  }

  @override
  String get appInfoItemSubtitle => 'Version, liens et licences';

  @override
  String get legalSectionTitle => 'Mentions légales';

  @override
  String get termsItemTitle => 'Conditions, confidentialité et règles';

  @override
  String get termsItemSubtitle => 'Lis nos conditions';

  @override
  String get licensesItemTitle => 'Licences open source';

  @override
  String get licensesItemSubtitle => 'Bibliothèques et licences tierces';

  @override
  String get accountActionsSectionTitle => 'Actions sur le compte';

  @override
  String get deactivateItemTitle => 'Désactiver';

  @override
  String get deactivateItemSubtitle => 'Désactive ton compte';

  @override
  String get deleteItemTitle => 'Supprimer le compte';

  @override
  String get deleteItemSubtitle => 'Supprime ton compte définitivement';

  @override
  String get logoutItemTitle => 'Se déconnecter';

  @override
  String get logoutItemSubtitle => 'Déconnecte-toi de ton compte';

  @override
  String get logoutFailed => 'Impossible de te déconnecter. Vérifie ta connexion et réessaie.';

  @override
  String get loadingDefaultMessage => 'Chargement...';

  @override
  String get emptyStateNoDataTitle => 'Rien ici pour le moment';

  @override
  String get emptyStateNoDataSubtitle => 'Quand il y aura quelque chose à voir, ça apparaîtra ici.';

  @override
  String get emptyStateNoResultsTitle => 'Aucun résultat';

  @override
  String get emptyStateNoResultsSubtitle => 'Essaie un autre mot ou un autre filtre.';

  @override
  String get emptyStateNoInternetTitle => 'Tu es hors ligne';

  @override
  String get emptyStateNoInternetSubtitle => 'Vérifie ta connexion et réessaie.';

  @override
  String get emptyStateNoMessagesTitle => 'Aucun message pour le moment';

  @override
  String get emptyStateNoMessagesSubtitle => 'Dis bonjour pour commencer votre discussion.';

  @override
  String get emptyStateRefresh => 'Actualiser';

  @override
  String get emptyStateClearFilters => 'Effacer les filtres';

  @override
  String get emptyStateRetry => 'Réessayer';

  @override
  String get emptyStateStartChat => 'Dire bonjour';

  @override
  String get errorNetworkTitle => 'Erreur de connexion';

  @override
  String get errorNetworkSubtitle => 'Impossible de se connecter au serveur. Vérifie ta connexion internet.';

  @override
  String get errorServerTitle => 'Erreur du serveur';

  @override
  String get errorServerSubtitle => 'Un problème est survenu de notre côté. Réessaie plus tard.';

  @override
  String get errorClientTitle => 'Erreur de requête';

  @override
  String get errorClientSubtitle => 'Ta requête a rencontré un problème. Vérifie et réessaie.';

  @override
  String get errorParsingTitle => 'Erreur de données';

  @override
  String errorParsingSubtitle(String dataType) {
    return 'Impossible de traiter $dataType. Ce problème est peut-être temporaire.';
  }

  @override
  String get errorPermissionTitle => 'Accès refusé';

  @override
  String errorPermissionSubtitle(String dataType) {
    return 'Tu n\'as pas la permission d\'accéder à $dataType.';
  }

  @override
  String get errorGenericTitle => 'Un problème est survenu';

  @override
  String errorGenericSubtitle(String dataType) {
    return 'Une erreur inattendue s\'est produite pendant le chargement de $dataType. Réessaie.';
  }

  @override
  String get errorRetry => 'Réessayer';

  @override
  String get errorCheckSettings => 'Vérifier les réglages';

  @override
  String get errorReport => 'Signaler un problème';

  @override
  String get errorGoBack => 'Retour';

  @override
  String get errorRefresh => 'Actualiser';

  @override
  String get errorRequestAccess => 'Demander l\'accès';

  @override
  String get errorContactSupport => 'Contacter l\'assistance';

  @override
  String get privacyPolicyTitle => 'Politique de confidentialité';

  @override
  String privacyPolicyContent(String appName) {
    return 'Cette politique de confidentialité explique comment Bars Opus, Ltd. (« nous ») collecte, utilise et protège tes informations quand tu utilises $appName.\n\nNous collectons les informations que tu nous donnes directement, par exemple quand tu crées un compte, que tu complètes ton profil ou que tu contactes l\'assistance. Nous collectons automatiquement certaines informations sur ton appareil et sur la façon dont tu utilises $appName. Nous utilisons des cookies et des technologies de suivi similaires pour suivre l\'activité et conserver certaines informations.\n\nNous utilisons les informations collectées pour fournir, maintenir et améliorer $appName. Nous pouvons partager tes informations avec des prestataires tiers qui rendent des services pour notre compte. Nous pouvons divulguer tes informations si la loi l\'exige ou pour protéger nos droits et notre sécurité.\n\nTu as le droit d\'accéder à tes informations personnelles, de les corriger ou de les supprimer. Nous mettons en place des mesures techniques et organisationnelles appropriées pour protéger tes informations. Nous pouvons mettre à jour cette politique de confidentialité de temps à autre. Nous t\'informerons de tout changement.';
  }

  @override
  String privacyPolicyFooter(String appName, DateTime currentDate) {
    final intl.DateFormat currentDateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String currentDateString = currentDateDateFormat.format(currentDate);

    return 'Politique de confidentialité de $appName - Dernière mise à jour : $currentDateString';
  }

  @override
  String get termsTitle => 'Conditions d\'utilisation';

  @override
  String get childSafetyTitle => 'Normes de protection des enfants';

  @override
  String termsContent(String appName, String supportEmail) {
    return 'Ces conditions d\'utilisation (« Conditions ») encadrent ton accès à $appName et ton utilisation de $appName. En accédant à $appName ou en l\'utilisant, tu acceptes d\'être lié par ces Conditions.\n\nTu dois avoir au moins 13 ans pour utiliser $appName. Tu es responsable de la protection de tes identifiants de compte et de toutes les activités réalisées avec ton compte. Tu ne peux pas utiliser $appName à des fins illégales ou non autorisées.\n\nNous nous réservons le droit de modifier, suspendre ou arrêter $appName à tout moment. Tout le contenu de $appName est la propriété de Bars Opus, Ltd. ou de ses concédants de licence.\n\nNous pouvons mettre fin à ton accès à $appName, ou le suspendre, immédiatement si tu ne respectes pas ces Conditions. Ces Conditions sont régies par les lois d\'Angleterre et du pays de Galles et interprétées conformément à celles-ci.\n\nPour toute question sur ces Conditions, écris-nous à $supportEmail.';
  }

  @override
  String get dashboardTitle => 'Tableau de bord';

  @override
  String get dashboardSubtitle => 'Gère efficacement les activités de ta boutique';

  @override
  String get dashboardSectionTitle => 'Tableau de bord';

  @override
  String get dashboardSectionSubtitle => 'Aperçu des performances de ta boutique et des chiffres clés';

  @override
  String get dashboardPayoutTitle => 'Demander un versement';

  @override
  String get dashboardPayoutContent => 'Les propriétaires de boutique peuvent demander un versement chaque semaine. Va dans la section Revenus, vérifie ton solde et envoie une demande de versement. Les fonds sont généralement traités sous 3 à 5 jours ouvrés.';

  @override
  String get dashboardAnalyticsTitle => 'Tableau de bord analytique';

  @override
  String get dashboardAnalyticsContent => 'Suis les performances de ta boutique avec des analyses en temps réel. Surveille les tendances des ventes, l\'engagement des clients et les niveaux de stock grâce à des graphiques et des rapports interactifs.';

  @override
  String get dashboardScreenshotTitle => 'Aperçu du tableau de bord';

  @override
  String get dashboardScreenshotContent => 'Le tableau de bord principal offre une vue complète des chiffres clés de ta boutique, des activités récentes et un accès rapide aux fonctions essentielles.';

  @override
  String get categoryFeatures => 'Fonctionnalités';

  @override
  String get categoryDashboard => 'Tableau de bord';

  @override
  String get faqDashboard1Question => 'Quand puis-je demander un versement ?';

  @override
  String get faqDashboard1Answer => 'Tu peux demander ton versement une fois par semaine, chaque samedi. La date limite hebdomadaire est le vendredi à 23 h 59. Les versements sont traités sous 3 à 5 jours ouvrés.';

  @override
  String get faqDashboard2Question => 'Où demander mon versement ?';

  @override
  String get faqDashboard2Answer => 'Va sur ton tableau de bord et appuie sur la section « Revenus ». Tu y verras ton solde actuel et un bouton « Demander un versement ». Suis les étapes pour terminer ta demande.';

  @override
  String get profileScreenCantChatWithYourself => 'Tu ne peux pas discuter avec toi-même';

  @override
  String get profileScreenStartingConversation => 'Début de la conversation...';

  @override
  String get profileScreenNoActiveSession => 'Aucune session active. Connecte-toi à nouveau.';

  @override
  String get profileScreenSignInToChatMessage => 'Tu dois te connecter pour envoyer un message';

  @override
  String get profileScreenFollowFeatureComingSoon => 'La fonction Suivre arrive bientôt';

  @override
  String get profileScreenEnterBioPlaceholder => 'Écris une bio pour que les gens te connaissent';

  @override
  String get profileScreenNoBioYet => 'Pas encore de bio';

  @override
  String get profileScreenErrorLoadingProfileBody => 'Impossible de charger le profil. Vérifie ta connexion internet et réessaie.';

  @override
  String get profileScreenLoadingNotifications => 'Chargement...';

  @override
  String get profileHeaderBookingsStatLabel => 'Réservations';

  @override
  String get profileHeaderOrdersStatLabel => 'Commandes';

  @override
  String get profileHeaderEditProfileButton => 'Modifier le profil';

  @override
  String get profileHeaderMessageButton => 'Message';

  @override
  String get editableProfileAvatarTakePhoto => 'Prendre une photo';

  @override
  String get editableProfileAvatarChooseGallery => 'Choisir dans la galerie';

  @override
  String get editProfileScreenAccountTypeLabel => 'Type de compte';

  @override
  String get editProfileScreenAccountTypeSubtitle => 'Choisis comment tu veux utiliser cette application. Cela détermine les fonctions disponibles pour toi.';

  @override
  String get editProfileScreenUpdatingAccountType => 'Mise à jour du type de compte...';

  @override
  String get editProfileScreenPleaseLogIn => 'Connecte-toi';

  @override
  String get editProfileScreenNameLabel => 'Nom';

  @override
  String get editProfileScreenNameHint => 'Saisis ton nom';

  @override
  String get editProfileScreenUsernameLabel => 'Nom d\'utilisateur';

  @override
  String get editProfileScreenUsernameHint => 'Saisis un nom d\'utilisateur';

  @override
  String get editProfileScreenBioLabel => 'Bio';

  @override
  String get editProfileScreenBioHint => 'Dis quelque chose sur toi';

  @override
  String get editProfileScreenEditWorkProfileTitle => 'Modifier le profil professionnel';

  @override
  String get profileTabsAppointments => 'Rendez-vous';

  @override
  String get profileTabsBuys => 'Achats';

  @override
  String get profileTabsSaves => 'Enregistrés';

  @override
  String get searchScreenSearchHint => 'Recherche des boutiques, des professionnels, des produits...';

  @override
  String get searchScreenNoResultsFound => 'Aucun résultat';

  @override
  String searchScreenNoResultsCategory(String category) {
    return 'Aucun résultat dans $category';
  }

  @override
  String searchScreenSearchedFor(String query) {
    return 'Recherche : « $query »';
  }

  @override
  String get searchScreenSomethingWentWrong => 'Un problème est survenu';

  @override
  String get searchAppBarSearchHint => 'Rechercher...';

  @override
  String get searchSuggestionsHint => 'Recherche des boutiques, des professionnels à domicile ou des produits capillaires à acheter';

  @override
  String get searchSuggestionsRecentSearches => 'Recherches récentes';

  @override
  String get searchSuggestionsClearAll => 'Tout effacer';

  @override
  String get searchEmptyStateNoResults => 'Aucun résultat';

  @override
  String searchEmptyStateCouldNotFind(String query) {
    return 'Nous n\'avons rien trouvé pour « $query »';
  }

  @override
  String get searchEmptyStateTryThese => 'Essaie plutôt ceci :';

  @override
  String get searchResultsShopsHeader => 'Boutiques';

  @override
  String get searchResultsSeeAll => 'Tout voir';

  @override
  String searchResultsTitle(String category) {
    return 'Résultats : $category';
  }

  @override
  String searchResultsSearchingFor(String query) {
    return 'Recherche de « $query »';
  }

  @override
  String get searchResultsTryDifferent => 'Essaie d\'autres mots-clés ou retire des filtres';

  @override
  String get searchResultsSomethingWentWrong => 'Un problème est survenu';

  @override
  String nearYouShopsTitle(int km) {
    return 'Près de chez toi\ndans un rayon de $km km';
  }

  @override
  String nearYouShopsBody(int km) {
    return 'Les boutiques situées à moins de $km km de ta position actuelle, de la plus proche à la plus éloignée. Indique ta position une seule fois et nous te montrerons ce qui est près de toi, que tu sois chez toi, au travail ou dans un nouveau quartier. Pratique pour une réservation de dernière minute ou quand tu préfères y aller à pied.';
  }

  @override
  String get nearYouShopsEmptyNoFilter => 'Aucune boutique trouvée à proximité';

  @override
  String nearYouShopsEmptyWithFilter(String luxury) {
    return 'Aucune boutique $luxury trouvée à proximité';
  }

  @override
  String nearYouShopsEmptySubtitle(String location) {
    return 'Les boutiques de $location s\'afficheront ici dès qu\'elles seront disponibles';
  }

  @override
  String get premiumShopsScreenTitle => 'Boutiques premium';

  @override
  String get premiumShopsEmpty => 'Aucune boutique premium trouvée';

  @override
  String get premiumShopsHorizontalTitle => 'Boutiques premium\npour un look premium';

  @override
  String get premiumShopsHorizontalBody => 'Des salons et des spas haut de gamme choisis avec soin, qui offrent des expériences de luxe. Ces boutiques sont classées Luxe ou Ultra-luxe selon leurs services, leurs prix et les avis de leurs clients. Idéal quand tu cherches une touche d\'élégance en plus.';

  @override
  String get premiumShopsHorizontalEmptyNoFilter => 'Aucune boutique premium disponible';

  @override
  String premiumShopsHorizontalEmptyWithFilter(String luxury) {
    return 'Aucune boutique premium $luxury disponible';
  }

  @override
  String get premiumShopsHorizontalEmptySubtitle => 'Les boutiques s\'afficheront ici dès qu\'elles seront disponibles';

  @override
  String get topRatedShopsHorizontalTitle => 'Les mieux notées';

  @override
  String topRatedShopsHorizontalTitleWithLocation(String location) {
    return 'Les mieux notées\nà $location';
  }

  @override
  String get topRatedShopsHorizontalBody => 'Les boutiques avec les meilleures notes de clients (4,5 étoiles et plus) et un bon nombre d\'avis. Ce sont les favorites de notre communauté, régulièrement saluées pour leur qualité, leur service et leur professionnalisme. Un bon point de départ si tu veux des options fiables, approuvées par tous.';

  @override
  String get topRatedShopsHorizontalEmptyNoFilter => 'Aucune boutique bien notée disponible';

  @override
  String topRatedShopsHorizontalEmptyWithFilter(String luxury) {
    return 'Aucune boutique premium $luxury disponible';
  }

  @override
  String get topRatedShopsHorizontalEmptySubtitle => 'Les boutiques s\'afficheront ici dès qu\'elles seront disponibles';

  @override
  String get topRatedShopsScreenTitle => 'Boutiques les mieux notées';

  @override
  String get topRatedShopsEmpty => 'Aucune boutique bien notée trouvée';

  @override
  String get nearYouFreelancersScreenTitle => 'Indépendants près de chez toi';

  @override
  String get nearYouFreelancersEmpty => 'Aucun indépendant trouvé à proximité';

  @override
  String get nearYouFreelancersEmptySubtitle => 'Essaie d\'élargir ta zone de recherche ou de changer de lieu';

  @override
  String get topRatedFreelancersScreenTitle => 'Indépendants les mieux notés';

  @override
  String get topRatedFreelancersEmpty => 'Aucun indépendant bien noté trouvé';

  @override
  String get topRatedFreelancersEmptySubtitle => 'Essaie d\'ajuster ta zone de recherche';

  @override
  String topRatedFreelancersHorizontalTitle(String location) {
    return 'Les mieux notés\nà $location';
  }

  @override
  String get topRatedFreelancersHorizontalBody => 'Des professionnels haut de gamme choisis avec soin, qui offrent des expériences de luxe. Ces indépendants sont classés parmi les mieux notés selon la qualité de leur travail, leurs prix et les avis de leurs clients. Idéal quand tu cherches une touche d\'excellence en plus.';

  @override
  String nearYouFreelancersHorizontalTitle(String location) {
    return 'Indépendants près de chez toi à $location';
  }

  @override
  String get nearYouFreelancersHorizontalBody => 'Des professionnels compétents près de chez toi. Ces indépendants sont disponibles pour des réservations rapides et offrent un service local pratique. Idéal quand tu cherches fiabilité et proximité.';

  @override
  String get nearYouFreelancersHorizontalEmpty => 'Aucun indépendant bien noté disponible';

  @override
  String get nearYouFreelancersHorizontalEmptySubtitle => 'Les indépendants s\'afficheront ici dès qu\'ils seront disponibles';

  @override
  String get shopNoLocationSetTitle => 'Indique ta position pour découvrir';

  @override
  String get shopNoLocationSetContent => 'Indique ta position pour découvrir les boutiques premium et les mieux notées près de chez toi.';

  @override
  String get providerTypeShops => 'Boutiques';

  @override
  String get providerTypeFreelancers => 'Indépendants';

  @override
  String get providerTypeBuy => 'Acheter';

  @override
  String get luxuryLevelChipsAll => 'Tous';

  @override
  String get searchRadiusSliderTitle => 'Rayon d\'exploration';

  @override
  String searchRadiusSliderSubtitle(int km) {
    return 'Résultats dans un rayon de $km km autour de ta position';
  }

  @override
  String validationPasswordMaxLength(int max) {
    return 'Le mot de passe doit contenir au plus $max caractères';
  }

  @override
  String get validationPasswordRepeatingChars => 'Le mot de passe contient trop de caractères répétés';

  @override
  String get validationPasswordSequential => 'Le mot de passe contient des caractères qui se suivent';

  @override
  String validationPhoneDigits(int digits) {
    return 'Le numéro de téléphone doit comporter $digits chiffres';
  }

  @override
  String get validationPhoneUK => 'Numéro de téléphone britannique invalide';

  @override
  String validationUrlScheme(String schemes) {
    return 'L\'URL doit commencer par $schemes';
  }

  @override
  String get validationUrlDomain => 'Nom de domaine invalide';

  @override
  String get validationUrlPublicAddress => 'L\'URL doit pointer vers une adresse publique';

  @override
  String validationNameMaxLength(String field, int max) {
    return '$field doit contenir au plus $max caractères';
  }

  @override
  String validationNameConsecutiveChars(String field) {
    return '$field ne peut pas contenir des tirets ou des espaces consécutifs';
  }

  @override
  String get validationCreditCardFormat => 'Saisis un numéro de carte bancaire valide';

  @override
  String get validationCreditCardInvalid => 'Numéro de carte bancaire invalide';

  @override
  String get validationDatePastNotAllowed => 'La date ne peut pas être dans le passé';

  @override
  String get validationPostalCodeZip => 'Saisis un code ZIP valide (par exemple 12345 ou 12345-6789)';

  @override
  String get validationPostalCodeCanadian => 'Saisis un code postal canadien valide (par exemple A1A 1A1)';

  @override
  String get validationPostalCodeGeneric => 'Saisis un code postal valide';

  @override
  String get validationSSNFormat => 'Saisis un numéro SSN valide (par exemple 123-45-6789)';

  @override
  String get validationSSNInvalid => 'Numéro SSN invalide';

  @override
  String get validationEmailTooLong => 'L\'adresse e-mail est trop longue (254 caractères au maximum)';

  @override
  String get validationEmailLocalPartTooLong => 'La partie locale de l\'adresse e-mail est trop longue';

  @override
  String get categoriesAll => 'Tous';

  @override
  String get categoriesSalon => 'Salons';

  @override
  String get categoriesBarbershop => 'Barbiers';

  @override
  String get categoriesSpa => 'Spas';

  @override
  String get categoriesNailSalon => 'Salons de manucure';

  @override
  String get categoriesLashStudio => 'Studios de cils';

  @override
  String get categoriesWaxing => 'Épilation';

  @override
  String get categoriesMassage => 'Massage';

  @override
  String get categoriesMakeup => 'Maquillage';

  @override
  String get categoriesSkincare => 'Soins de la peau';

  @override
  String get luxuryLevelModerate => 'Modéré';

  @override
  String get luxuryLevelLuxury => 'Luxe';

  @override
  String get luxuryLevelUltraLuxury => 'Ultra-luxe';

  @override
  String get flow_continue => 'Continuer';

  @override
  String get flow_close => 'Fermer';

  @override
  String flow_progressSemantics(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get flow_back => 'Retour';

  @override
  String flow_listTwo(String first, String second) {
    return '$first et $second';
  }

  @override
  String get flow_countryUk => 'le Royaume-Uni';

  @override
  String get flow_countryUs => 'les États-Unis';

  @override
  String get flow_welcomeTitle => 'L\'amour, les rencontres et toi, dans un seul endroit calme.';

  @override
  String get flow_pathRelationshipTitle => 'Avec mon partenaire';

  @override
  String get flow_pathRelationshipLine => 'Un espace privé pour vous deux.';

  @override
  String get flow_pathDatingTitle => 'Pour rencontrer quelqu\'un';

  @override
  String get flow_pathDatingLine => 'Quelques présentations par jour. Seulement quand c\'est réciproque.';

  @override
  String get flow_pathJustMeTitle => 'Juste pour moi';

  @override
  String get flow_pathJustMeLine => 'Un journal privé, des quiz et la Guérison, que tu sois célibataire ou non.';

  @override
  String flow_welcomeCardSemantics(String title, String line) {
    return '$title. $line';
  }

  @override
  String get flow_welcomeGetStarted => 'Commencer';

  @override
  String get flow_welcomeHaveAccount => 'J\'ai déjà un compte';

  @override
  String get flow_welcomeHaveInvite => 'J\'ai une invitation';

  @override
  String get flow_welcomeReadOpinions => 'Lire d\'abord les Avis';

  @override
  String get flow_welcomeFooter => 'Ton numéro de téléphone est nécessaire pour te connecter.\nAttune est réservé aux adultes de 18 ans et plus.';

  @override
  String get flow_readMore => 'En savoir plus';

  @override
  String get flow_welcomeChangeAnyTime => 'Tu pourras changer cela plus tard dans les Réglages.';

  @override
  String get flow_linkTerms => 'Conditions';

  @override
  String get flow_linkPrivacy => 'Confidentialité';

  @override
  String get flow_previewRelationshipTitle => 'Avec ton partenaire';

  @override
  String get flow_previewRelationshipLine1 => 'Discussion, projets et souvenirs que vous êtes les seuls à voir.';

  @override
  String get flow_previewRelationshipLine2 => 'Ton journal reste à toi. Ton partenaire ne le voit jamais.';

  @override
  String get flow_previewRelationshipLine3 => 'Invite ton partenaire avec un lien ou un code.';

  @override
  String get flow_previewDatingTitle => 'Rencontrer quelqu\'un';

  @override
  String get flow_previewDatingLine1 => 'Jusqu\'à 3 présentations par jour, choisies selon ce que vous voulez tous les deux.';

  @override
  String get flow_previewDatingLine2 => 'Un match seulement quand vous dites oui tous les deux.';

  @override
  String get flow_previewDatingLine3 => 'Un selfie vidéo en direct vérifie ton âge avant ta première présentation.';

  @override
  String flow_previewDatingCountries(String countries) {
    return 'Les Rencontres sont ouvertes pour $countries. D\'autres pays suivront.';
  }

  @override
  String get flow_previewJustMeTitle => 'Juste pour toi';

  @override
  String get flow_previewJustMeLine1 => 'Un journal que toi seul peux lire.';

  @override
  String get flow_previewJustMeLine2 => 'De courts quiz sur ta façon de créer du lien.';

  @override
  String get flow_previewJustMeLine3 => 'La Guérison, après une rupture ou une perte.';

  @override
  String get flow_previewJustMeLine4 => 'Célibataire, en couple ou entre les deux.';

  @override
  String get flow_guestAgeTitle => 'Quelle est ton année de naissance ?';

  @override
  String get flow_guestAgeHint => 'Nous le demandons à tout le monde. Cela reste sur ce téléphone.';

  @override
  String get flow_guestAgeLabel => 'Année';

  @override
  String get flow_guestAgeSemantics => 'Année de naissance, 4 chiffres';

  @override
  String get flow_yearFourDigits => 'Saisis l\'année avec 4 chiffres, par exemple 1994.';

  @override
  String get flow_yearFuture => 'Cette année est dans le futur.';

  @override
  String get flow_yearCheck => 'Vérifie l\'année.';

  @override
  String get flow_ageStopTitle => 'Attune est réservé aux adultes';

  @override
  String get flow_ageStopBody => 'Tu dois avoir 18 ans ou plus pour utiliser Attune. Nous n\'avons rien enregistré de ce que tu as saisi.';

  @override
  String get flow_ageStopServerLead => 'Nous n\'avons pas pu créer ton compte.';

  @override
  String get flow_ageStopYouthLink => 'Aide pour les jeunes';

  @override
  String get flow_ageStopYouthLine => 'Trouve quelqu\'un à qui parler.';

  @override
  String get flow_inviteTitle => 'Tu as été invité sur Attune';

  @override
  String get flow_inviteBody => 'Quelqu\'un t\'a invité dans un espace privé sur Attune. Crée ton compte pour voir qui c\'est et pour le rejoindre.';

  @override
  String get flow_inviteCreate => 'Créer un compte';

  @override
  String get flow_inviteCodeTitle => 'Saisis ton code d\'invitation';

  @override
  String get flow_inviteCodeLabel => 'Code d\'invitation';

  @override
  String get flow_inviteCodeError => 'Les codes comptent 6 lettres et chiffres. Vérifie-le auprès de la personne qui te l\'a envoyé.';

  @override
  String get flow_tryAgain => 'Réessayer';

  @override
  String get flow_nameTitle => 'Comment veux-tu qu\'on t\'appelle ?';

  @override
  String get flow_nameHint => 'C\'est ainsi que ton partenaire, ou une personne que tu rencontres ici, te verra.';

  @override
  String get flow_nameTitleRelationship => 'Content que tu utilises Attune avec ton partenaire.';

  @override
  String get flow_nameTitleDating => 'Préparons-toi à rencontrer quelqu\'un.';

  @override
  String get flow_nameTitleJustMe => 'Un parcours rien que pour toi.';

  @override
  String get flow_nameHintRelationship => 'Comment veux-tu qu\'on t\'appelle ?\nC\'est ainsi que ton partenaire te verra.';

  @override
  String get flow_nameHintDating => 'Comment veux-tu qu\'on t\'appelle ?\nC\'est ainsi que les personnes que tu rencontres ici te verront.';

  @override
  String get flow_nameHintJustMe => 'Comment veux-tu qu\'on t\'appelle ?\nPour l\'instant, c\'est juste pour toi. Si tu rencontres quelqu\'un ou si tu ajoutes ton partenaire plus tard, c\'est ainsi qu\'il te verra.';

  @override
  String get flow_nameLabel => 'Ton nom';

  @override
  String get flow_nameNeedsLetter => 'Ajoute un nom avec au moins une lettre.';

  @override
  String get flow_nameTooLong => 'Utilise 40 caractères ou moins.';

  @override
  String get flow_dobTitle => 'Quelle est ta date de naissance ?';

  @override
  String flow_dobTitleAge(String name, String age) {
    return '$name, $age';
  }

  @override
  String flow_dobTitleNamed(String name) {
    return '$name, quelle est ta date de naissance ?';
  }

  @override
  String get flow_dobHint => 'Nous affichons uniquement ton âge, jamais ta date de naissance.';

  @override
  String get flow_dobHintRelationship => 'Cela aide à rendre plus personnel le temps que tu passes avec ton partenaire. Attune est réservé aux adultes de 18 ans et plus.';

  @override
  String get flow_dobHintDating => 'Nous utilisons ton âge pour te présenter des personnes dans la tranche d\'âge que tu recherches, et nous n\'affichons que ton âge. Attune est réservé aux adultes de 18 ans et plus, et une fausse date enfreint nos conditions.';

  @override
  String get flow_dobHintJustMe => 'Attune est réservé aux adultes de 18 ans et plus. Ajouter ta date de naissance confirme que tu as 18 ans ou plus, et une fausse date enfreint nos conditions. Nous n\'affichons que ton âge.';

  @override
  String flow_dobExample(String example) {
    return 'Par exemple, $example';
  }

  @override
  String get flow_dobDayHint => 'JJ';

  @override
  String get flow_dobMonthHint => 'MM';

  @override
  String get flow_dobYearHint => 'AAAA';

  @override
  String get flow_dobDay => 'Jour';

  @override
  String get flow_dobMonth => 'Mois';

  @override
  String get flow_dobYear => 'Année';

  @override
  String get flow_dobDaySemantics => 'Jour de naissance';

  @override
  String get flow_dobMonthSemantics => 'Mois de naissance';

  @override
  String get flow_dobYearSemantics => 'Année de naissance';

  @override
  String get flow_dobDayRange => 'Le jour doit être compris entre 1 et 31.';

  @override
  String get flow_dobMonthRange => 'Le mois doit être compris entre 1 et 12.';

  @override
  String get flow_dobYearDigits => 'L\'année doit comporter 4 chiffres.';

  @override
  String get flow_dobNoSuchDate => 'Cette date n\'existe pas. Vérifie le jour et le mois.';

  @override
  String get flow_dobFuture => 'Cette date est dans le futur.';

  @override
  String get flow_dobCheckYear => 'Vérifie l\'année.';

  @override
  String flow_dobAgeShort(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String flow_dobAge(int age) {
    return 'cela te fait $age.';
  }

  @override
  String get flow_dobPickerLabel => 'Date de naissance';

  @override
  String get flow_dobPickerEmpty => 'Choisis ta date';

  @override
  String get flow_dobTypeInstead => 'La saisir à la place';

  @override
  String get flow_dobUseWheel => 'La choisir avec la molette';

  @override
  String get flow_notifyTitle => 'Reste proche de ce qui compte.';

  @override
  String get flow_notifyTitleRelationship => 'Sache quand ton partenaire te contacte.';

  @override
  String get flow_notifyTitleDating => 'Ne rate pas une nouvelle rencontre.';

  @override
  String get flow_notifyTitleJustMe => 'Un petit rappel, seulement quand tu le veux.';

  @override
  String get flow_notifyHint => 'Active les notifications pour qu\'Attune puisse te prévenir. Tu peux changer cela à tout moment dans les Réglages.';

  @override
  String get flow_notifyPartnerMessages => 'Messages de ton partenaire';

  @override
  String get flow_notifyPartnerMessagesLine => 'Pour que tu puisses répondre au bon moment.';

  @override
  String get flow_notifyPlans => 'Projets et rappels';

  @override
  String get flow_notifyPlansLine => 'Les rendez-vous, les projets et les jours que tu ne veux pas oublier.';

  @override
  String get flow_notifyMoments => 'Points du jour et moments';

  @override
  String get flow_notifyMomentsLine => 'Quand ton partenaire partage quelque chose avec toi.';

  @override
  String get flow_notifyIntroductions => 'Nouvelles présentations';

  @override
  String get flow_notifyIntroductionsLine => 'Quelques-unes par jour, quand une personne t\'est présentée.';

  @override
  String get flow_notifyMutual => 'Quand c\'est réciproque';

  @override
  String get flow_notifyMutualLine => 'Au moment où vous dites oui tous les deux.';

  @override
  String get flow_notifyMessages => 'Messages';

  @override
  String get flow_notifyMessagesLine => 'Quand une personne avec qui tu as un match t\'écrit.';

  @override
  String get flow_notifyReminders => 'Rappels que tu programmes';

  @override
  String get flow_notifyRemindersLine => 'Seulement si tu en demandes un, comme un rappel de journal.';

  @override
  String get flow_notifyCheckIns => 'Points du jour tout en douceur';

  @override
  String get flow_notifyCheckInsLine => 'Un moment calme pour voir comment tu vas.';

  @override
  String get flow_notifyNotices => 'Avis importants';

  @override
  String get flow_notifyNoticesLine => 'À propos de ton compte et de ta sécurité.';

  @override
  String get youreIn_title => 'Bienvenue sur Attune.';

  @override
  String youreIn_titleNamed(String name) {
    return 'Bienvenue, $name.';
  }

  @override
  String get youreIn_hintRelationship => 'Nous voulons te souhaiter officiellement la bienvenue sur Attune. Nous avons tous les outils dont tu as besoin pour créer du lien et construire une relation plus solide avec ton partenaire. Voici ce qui vous attend, tous les deux.';

  @override
  String get youreIn_hintDating => 'Nous voulons te souhaiter officiellement la bienvenue sur Attune. Nous avons tous les outils dont tu as besoin pour rencontrer quelqu\'un avec soin, à ton rythme. Voici ce qui t\'attend.';

  @override
  String get youreIn_hintJustMe => 'Nous voulons te souhaiter officiellement la bienvenue sur Attune. Nous avons tous les outils dont tu as besoin pour mieux te comprendre et grandir, que tu sois seul ou non. Voici ce qui t\'attend.';

  @override
  String get youreIn_partnerChat => 'Votre discussion privée';

  @override
  String get youreIn_partnerChatLine => 'Un espace rien que pour vous deux.';

  @override
  String get youreIn_partnerTogether => 'Ensemble';

  @override
  String get youreIn_partnerTogetherLine => 'Les projets, les rendez-vous et les jours qui comptent.';

  @override
  String get youreIn_partnerCheckIns => 'Points du jour et jeux';

  @override
  String get youreIn_partnerCheckInsLine => 'De petites façons de rester proches.';

  @override
  String get youreIn_datingIntros => 'Quelques présentations par jour';

  @override
  String get youreIn_datingIntrosLine => 'Choisies avec soin, jamais un flux sans fin.';

  @override
  String get youreIn_datingMutual => 'Seulement quand c\'est réciproque';

  @override
  String get youreIn_datingMutualLine => 'Vous ne discutez que quand vous dites oui tous les deux.';

  @override
  String get youreIn_datingSafety => 'Sécurité intégrée';

  @override
  String get youreIn_datingSafetyLine => 'Vérification, pause et sortie rapide, quand tu en as besoin.';

  @override
  String get youreIn_meJournal => 'Un journal privé';

  @override
  String get youreIn_meJournalLine => 'Toi seul peux le lire.';

  @override
  String get youreIn_meQuizzes => 'Quiz';

  @override
  String get youreIn_meQuizzesLine => 'Découvre ta façon d\'aimer et de créer du lien.';

  @override
  String get youreIn_meHealing => 'Guérison';

  @override
  String get youreIn_meHealingLine => 'Un soutien doux, à ton rythme.';

  @override
  String get youreIn_begin => 'Commençons';

  @override
  String get youreIn_invite => 'Inviter ton partenaire';

  @override
  String get youreIn_skip => 'Passer pour l\'instant';

  @override
  String get youreIn_openGuide => 'Ouvre son guide';

  @override
  String get flow_phoneTitle => 'Quel est ton numéro de téléphone ?';

  @override
  String get flow_phoneHint => 'Nous t\'enverrons un code par SMS pour te connecter. Nous ne montrons jamais ton numéro à personne.';

  @override
  String get flow_phoneLabel => 'Numéro de téléphone';

  @override
  String get flow_phoneCountryLabel => 'Pays';

  @override
  String flow_phoneCountrySemantics(String country, String code) {
    return 'Pays, $country, $code';
  }

  @override
  String get flow_phoneChooseCountry => 'Choisis ton pays';

  @override
  String get flow_phoneSend => 'M\'envoyer un code par SMS';

  @override
  String get flow_phoneTooShort => 'Vérifie le numéro. Il semble trop court.';

  @override
  String get flow_phoneTooLong => 'Vérifie le numéro. Il semble trop long.';

  @override
  String flow_phoneWrongCountry(String country) {
    return 'Cela ne ressemble pas à un numéro de $country. Vérifie le pays.';
  }

  @override
  String get flow_sending => 'Envoi de ton code…';

  @override
  String get flow_sendFailed => 'Nous n\'avons pas pu envoyer de code. Réessaie ou essaie WhatsApp.';

  @override
  String get flow_sendFailedSms => 'Nous n\'avons pas pu envoyer de code. Réessaie.';

  @override
  String flow_tooManyCodes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Trop de codes demandés. Réessaie dans $minutes minutes.',
      one: 'Trop de codes demandés. Réessaie dans 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String get flow_tooManyTries => 'Trop de tentatives. Réessaie dans quelques minutes.';

  @override
  String get flow_accountChecking => 'Vérification de ton compte…';

  @override
  String get flow_accountCheckFailedTitle => 'Nous n\'avons pas pu vérifier ton compte';

  @override
  String get flow_accountCheckFailedBody => 'Vérifie ta connexion et réessaie.';

  @override
  String get flow_phoneUnavailable => 'La connexion par téléphone n\'est pas disponible pour le moment. Réessaie plus tard.';

  @override
  String get flow_codeTitle => 'Saisis le code';

  @override
  String flow_codeSubtitle(String number) {
    return 'Nous avons envoyé un code à 6 chiffres au $number.';
  }

  @override
  String get flow_codeChangeNumber => 'Mauvais numéro ? Change-le';

  @override
  String flow_codeResendIn(String time) {
    return 'Envoyer un nouveau code dans $time';
  }

  @override
  String get flow_codeResend => 'Envoyer un nouveau code';

  @override
  String get flow_codeNewest => 'Utilise le code le plus récent.';

  @override
  String get flow_codeSemantics => 'Code de vérification, 6 chiffres';

  @override
  String get flow_codeWrong => 'Ce code n\'a pas fonctionné. Vérifie-le et réessaie.';

  @override
  String get flow_codeExpired => 'Ce code a expiré. Envoie-en un nouveau.';

  @override
  String get flow_codeAccepted => 'Code accepté';

  @override
  String get flow_codeCheckFailed => 'Nous n\'avons pas pu vérifier le code pour le moment. Réessaie.';

  @override
  String get flow_consentTitle => 'Avant de commencer';

  @override
  String get flow_consentUpdatedTitle => 'Nous avons mis à jour nos conditions';

  @override
  String get flow_consentAdults => 'Attune est réservé aux adultes. Tout le monde ici a 18 ans ou plus.';

  @override
  String get flow_consentAi => 'Certaines fonctions d\'Attune utilisent l\'IA pour te donner des suggestions privées. Dans un espace partagé, elle peut lire votre discussion avec ton partenaire, et seulement après que vous avez tous les deux donné votre accord. Ce qu\'elle suggère à l\'un de vous n\'est jamais montré à l\'autre.';

  @override
  String get flow_consentData => 'Tu peux télécharger tout ce que tu as ajouté, et supprimer ton compte, à tout moment.';

  @override
  String get flow_consentTermsLink => 'Conditions d\'utilisation';

  @override
  String get flow_consentPrivacyLink => 'Politique de confidentialité';

  @override
  String get flow_consentAiLink => 'En savoir plus sur l\'IA dans Attune';

  @override
  String get flow_consentReadFirst => 'Par souci de transparence, il vaut la peine de lire ces documents avant de continuer.';

  @override
  String get flow_consentGuidesLink => 'Guides d\'utilisation';

  @override
  String get flow_consentAgree => 'Accepter et continuer';

  @override
  String get flow_consentNotNow => 'Pas maintenant';

  @override
  String get flow_signupPhoneRequired => 'La connexion par téléphone n\'est pas disponible pour le moment.';

  @override
  String get flow_saveFailed => 'Nous n\'avons pas pu enregistrer cela. Réessaie.';

  @override
  String get flow_noAccountTitle => 'Nous n\'avons trouvé aucun compte Attune pour ce numéro';

  @override
  String get flow_noAccountBody => 'Tu peux en créer un maintenant.';

  @override
  String get flow_noAccountCreate => 'Créer un compte';

  @override
  String get flow_noAccountOtherNumber => 'Utiliser un autre numéro';

  @override
  String flow_welcomeBack(String name) {
    return 'Content de te revoir, $name.';
  }

  @override
  String get flow_welcomeBackNoName => 'Content de te revoir.';

  @override
  String get flow_joinTitle => 'Rejoindre Attune';

  @override
  String get flow_joinBody => 'Un espace privé pour les couples, quelques présentations par jour pour les célibataires, et un journal rien que pour toi.';

  @override
  String get flow_phoneWhatsApp => 'Envoyer par WhatsApp à la place';

  @override
  String get flow_phoneReadOpinions => 'Continuer en invité';

  @override
  String flow_whatsAppTitle(String number) {
    return 'WhatsApp est-il sur le $number ?';
  }

  @override
  String get flow_whatsAppBody => 'Nous enverrons le code sur WhatsApp à ce numéro. Si WhatsApp est sur un autre numéro, nous t\'enverrons un SMS à la place.';

  @override
  String get flow_whatsAppYes => 'Oui, l\'envoyer sur WhatsApp';

  @override
  String get flow_whatsAppNo => 'Non, m\'envoyer un SMS';

  @override
  String get flow_codeTryWhatsApp => 'Essayer WhatsApp';

  @override
  String get flow_codeCallMe => 'M\'appeler avec le code';

  @override
  String flow_codeCalling(String number) {
    return 'Nous appelons le $number maintenant. Le code est lu deux fois.';
  }

  @override
  String get flow_tabMe => 'Moi';

  @override
  String get flow_tabSignIn => 'Se connecter';

  @override
  String get flow_pathTitle => 'Comment veux-tu utiliser Attune ?';

  @override
  String get flow_pathJustMeLineFull => 'Un journal privé, des quiz et la Guérison, que tu sois célibataire ou non.';

  @override
  String flow_pathNotOpen(String country) {
    return 'Pas encore ouvert pour $country';
  }

  @override
  String get flow_pathFooter => 'Tu peux changer cela à tout moment. Ton journal et tes quiz sont à toi, quel que soit ton choix.';

  @override
  String get flow_pathAlreadyInvited => 'Mon partenaire m\'a déjà invité';

  @override
  String get flow_pathGroupSemantics => 'Choisis une option sur trois';

  @override
  String get flow_pathDatingOffline => 'Les Rencontres ont besoin d\'une connexion. Réessaie quand tu es en ligne.';

  @override
  String get flow_cancel => 'Annuler';

  @override
  String get flow_cancelInviteTitle => 'Annuler ton invitation ?';

  @override
  String get flow_cancelInviteBody => 'Ton code d\'invitation cessera de fonctionner. Ton partenaire n\'en sera pas informé.';

  @override
  String flow_cancelInviteBodyNamed(String name) {
    return 'Ton code d\'invitation cessera de fonctionner. $name n\'en sera pas informé.';
  }

  @override
  String get flow_cancelInviteConfirm => 'Annuler l\'invitation et changer';

  @override
  String get flow_cancelInviteKeep => 'Garder l\'invitation';

  @override
  String get flow_pauseDatingTitle => 'Inviter un partenaire met les Rencontres en pause';

  @override
  String get flow_pauseDatingBody => 'Tes présentations s\'arrêtent et ton profil de Rencontres est masqué. Personne n\'en est informé.';

  @override
  String get flow_switchOffline => 'Tu es hors ligne. Réessaie quand tu es connecté.';

  @override
  String get flow_dobAddTitle => 'Ajoute ta date de naissance';

  @override
  String get flow_holdTitle => 'Nous devons vérifier ton compte';

  @override
  String get flow_holdBody => 'Tu ne peux pas utiliser Attune pendant cette vérification. Si tu penses que c\'est une erreur, contacte l\'assistance.';

  @override
  String get flow_holdContact => 'Contacter l\'assistance';

  @override
  String get flow_deleteMyAccount => 'Supprimer mon compte';

  @override
  String get flow_downloadMyData => 'Télécharger mes données';

  @override
  String get flow_accountNotReady => 'Termine d\'abord la configuration de ton compte.';

  @override
  String get flow_accountNotReadyAction => 'Terminer la configuration';

  @override
  String get flow_signOut => 'Se déconnecter';

  @override
  String get flow_updateTitle => 'Mets Attune à jour pour continuer';

  @override
  String get flow_updateBody => 'Cette version d\'Attune ne peut pas terminer la configuration de ton compte. Mets à jour l\'application depuis ta boutique d\'applications, puis rouvre-la.';

  @override
  String get flow_checkOfflineTitle => 'Nous n\'avons pas pu vérifier ton compte';

  @override
  String get flow_checkOfflineBody => 'Vérifie ta connexion, puis réessaie.';

  @override
  String get flow_invitePartnerTitle => 'Invite ton partenaire';

  @override
  String get flow_invitePartnerBody => 'Envoie un lien. Quand ton partenaire le rejoint, votre espace privé s\'ouvre.';

  @override
  String get flow_invitePartnerCreate => 'Créer mon invitation';

  @override
  String get flow_invitePartnerLater => 'Inviter plus tard';

  @override
  String get flow_invitePartnerDone => 'OK';

  @override
  String get flow_pathOpenSpace => 'Tu es dans un espace partagé. Pour utiliser Attune autrement, termine-le ou mets-le d\'abord en pause.';

  @override
  String get flow_inviteCodeRefused => 'Ce code n\'a pas fonctionné. Il a peut-être expiré ou déjà été utilisé. Demande-en un nouveau.';

  @override
  String get flow_inviteCodeAlreadyIn => 'Tu es déjà dans un espace partagé, donc cette invitation ne peut pas être utilisée.';

  @override
  String get flow_inviteCodeOffline => 'Nous n\'avons pas pu vérifier ce code. Réessaie quand tu es en ligne.';

  @override
  String get flow_ageStopAccountBody => 'Tu dois avoir 18 ans ou plus pour utiliser Attune. Ton compte est en attente.';

  @override
  String get flow_spaceTitle => 'Ton espace';

  @override
  String get flow_settingsTooltip => 'Réglages';

  @override
  String get flow_spaceJournal => 'Journal';

  @override
  String get flow_spaceJournalLine => 'Des notes que toi seul peux lire';

  @override
  String get flow_spaceQuizzes => 'Quiz';

  @override
  String get flow_spaceQuizzesLine => 'Courts, privés, sur toi';

  @override
  String get flow_spaceHealing => 'Guérison';

  @override
  String get flow_spaceHealingLine => 'Après une rupture ou une perte';

  @override
  String get flow_firstStartHere => 'Journal personnel';

  @override
  String get flow_firstWriteNote => 'Écris ta première note';

  @override
  String get flow_firstWriteNoteLine => 'Un endroit privé pour mettre ta journée et tes pensées en mots.';

  @override
  String get flow_firstQuiz => 'Prends 3 minutes pour regarder comment tu crées du lien';

  @override
  String get flow_firstQuizLine => 'Un court quiz privé sur ta façon d’aimer et de t’appuyer sur les autres.';

  @override
  String get flow_firstSaved => 'Enregistré, rien que pour toi.';

  @override
  String get flow_moreWays => 'Autres façons d\'utiliser Attune';

  @override
  String get flow_moreInvite => 'Inviter un partenaire';

  @override
  String get flow_justMeSheetTitle => 'Utiliser Attune rien que pour toi ?';

  @override
  String get flow_justMeSheetBody => 'Les Rencontres seront mises en pause et masquées. Personne n\'en est informé. Tu peux supprimer ton profil de Rencontres dans les réglages des Rencontres.';

  @override
  String get flow_justMeSheetSwitch => 'Changer';

  @override
  String get flow_waitWriteNote => 'Écrire une première note';

  @override
  String get flow_waitQuiz => 'Un quiz sur toi, pour toi';

  @override
  String get flow_waitReceipts => 'Quand ton partenaire te rejoint, les accusés de lecture sont désactivés. Chacun de vous pourra les activer plus tard.';

  @override
  String get flow_inviteMenu => 'Options d\'invitation';

  @override
  String get flow_cancelThisInvite => 'Annuler cette invitation';

  @override
  String get flow_cancelThisInviteTitle => 'Annuler cette invitation ?';

  @override
  String get flow_cancelThisInviteConfirm => 'Annuler l\'invitation';

  @override
  String flow_waitReceiptsNamed(String partnerFirstName) {
    return 'Quand ton partenaire te rejoint, les accusés de lecture sont désactivés. Toi et $partnerFirstName pourrez les activer plus tard.';
  }

  @override
  String get flow_slotDatingTitle => 'Rencontres';

  @override
  String get flow_slotReadyToDate => 'Prêt à\nrencontrer quelqu’un ?';

  @override
  String get flow_slotDatingHow => 'Attune te présente jusqu’à 3 personnes par jour, à l’heure que tu choisis, et te dit pourquoi vous avez été présentés. Pas de swipe, pas de navigation entre les profils, et vous ne pouvez parler que si vous dites oui tous les deux.';

  @override
  String get flow_slotDatingBody => 'Jusqu\'à 3 présentations par jour. Un match seulement quand vous dites oui tous les deux.';

  @override
  String get flow_slotSetUp => 'Configurer les Rencontres';

  @override
  String get flow_slotNotReady => 'Pas prêt ? Utiliser Attune rien que pour moi';

  @override
  String flow_slotNotOpenTitle(String country) {
    return 'Les Rencontres ne sont pas encore ouvertes pour $country';
  }

  @override
  String flow_slotNotOpenBody(String countries) {
    return 'Les Rencontres sont ouvertes pour $countries. Nous ajoutons les pays un par un.';
  }

  @override
  String flow_slotChangeCountry(String country) {
    return 'Pas pour $country ? Changer';
  }

  @override
  String get flow_slotChooseCountry => 'Choisis ton pays';

  @override
  String get flow_slotClosedTitle => 'Les Rencontres ne sont pas encore ouvertes';

  @override
  String get flow_slotClosedBody => 'Elles ouvrent un pays à la fois. En attendant, ton journal, tes quiz et la Guérison sont là.';

  @override
  String flow_slotGentleWait(String date) {
    return 'Les Rencontres s\'ouvrent pour toi le $date.';
  }

  @override
  String get flow_slotGentleWaitWhy => 'Cette pause existe parce que ta relation s\'est terminée ici. Ce n\'est pas un jugement sur toi.';

  @override
  String get flow_slotHealing => 'La Guérison est là si tu en as envie';

  @override
  String get flow_slotLocked => 'Les Rencontres sont verrouillées';

  @override
  String get flow_slotLockedLine => 'Saisis ton code PIN de sécurité pour les afficher';

  @override
  String get flow_lockTitle => 'Verrouillage des Rencontres';

  @override
  String get flow_lockSubtitle => 'Demander ton code PIN de sécurité avant d\'afficher les Rencontres.';

  @override
  String get flow_slotGentleWaitNoDate => 'Les Rencontres s\'ouvrent pour toi après une pause.';

  @override
  String get flow_pushTurnOn => 'Activer';

  @override
  String get flow_pushAskR2 => 'Être prévenu quand ton partenaire te rejoint';

  @override
  String flow_pushAskR2Named(String name) {
    return 'Être prévenu quand $name te rejoint';
  }

  @override
  String get flow_reminderTitle => 'Me rappeler d\'écrire';

  @override
  String get flow_reminderOff => 'Désactivé';

  @override
  String flow_reminderWhen(String days, String time) {
    return '$days à $time';
  }

  @override
  String get flow_weekdaysMon => 'Les lundis';

  @override
  String get flow_weekdaysTue => 'Les mardis';

  @override
  String get flow_weekdaysWed => 'Les mercredis';

  @override
  String get flow_weekdaysThu => 'Les jeudis';

  @override
  String get flow_weekdaysFri => 'Les vendredis';

  @override
  String get flow_weekdaysSat => 'Les samedis';

  @override
  String get flow_weekdaysSun => 'Les dimanches';

  @override
  String get flow_weekdayMon => 'lun.';

  @override
  String get flow_weekdayTue => 'mar.';

  @override
  String get flow_weekdayWed => 'mer.';

  @override
  String get flow_weekdayThu => 'jeu.';

  @override
  String get flow_weekdayFri => 'ven.';

  @override
  String get flow_weekdaySat => 'sam.';

  @override
  String get flow_weekdaySun => 'dim.';

  @override
  String get flow_reminderSheetTitle => 'Quand devons-nous te le rappeler ?';

  @override
  String get flow_reminderSwitch => 'Me le rappeler';

  @override
  String get flow_reminderDays => 'Jours';

  @override
  String get flow_reminderEveryDay => 'Tous les jours';

  @override
  String get flow_reminderWeekdaysAll => 'En semaine';

  @override
  String get flow_reminderWeekends => 'Week-ends';

  @override
  String get flow_reminderPickDay => 'Choisis au moins un jour.';

  @override
  String flow_reminderTimeHint(String start, String end) {
    return '$start - $end';
  }

  @override
  String get flow_reminderDay => 'Jour';

  @override
  String get flow_reminderTime => 'Heure';

  @override
  String get flow_reminderChangeTime => 'Changer l\'heure';

  @override
  String get flow_reminderTurnOn => 'Activer';

  @override
  String get flow_reminderTurnOff => 'Désactiver';

  @override
  String get flow_reminderNeedsPush => 'Les rappels ont besoin des notifications.';

  @override
  String get flow_reminderTurnOnPush => 'Activer les notifications';

  @override
  String get flow_reminderReadFailed => 'Nous n\'avons pas pu charger ton rappel. Réessaie.';

  @override
  String flow_reminderQuietHours(String start, String end) {
    return 'Les rappels peuvent être programmés de $start à $end.';
  }

  @override
  String get flow_howTitle => 'Comment tu utilises Attune';

  @override
  String get flow_howSubtitle => 'En couple, en rencontres, ou rien que pour toi';

  @override
  String get flow_howFooter => 'Ton journal, tes quiz et la Guérison restent à toi, quel que soit ton choix. Personne n\'est informé quand tu changes cela.';

  @override
  String flow_sharedOpenTitle(String name) {
    return 'Tu es dans un espace partagé avec $name';
  }

  @override
  String get flow_yourPartner => 'ton partenaire';

  @override
  String get flow_sharedOpenBody => 'Pour utiliser Attune autrement, mets-y fin d\'abord. La pause le conserve, en lecture seule, jusqu\'à 30 jours.';

  @override
  String get flow_sharedPause => 'Mettre notre espace partagé en pause';

  @override
  String get flow_sharedEnd => 'Mettre fin à la relation';

  @override
  String get flow_notNow => 'Pas maintenant';

  @override
  String get flow_joinAlreadyIn => 'Tu es déjà dans une relation sur Attune. Mets-y fin d\'abord pour en rejoindre une nouvelle.';

  @override
  String get flow_joinNotPossible => 'Nous n\'avons pas pu relier ces comptes. Si tu penses que c\'est une erreur, contacte l\'assistance.';

  @override
  String get flow_joinOwn => 'C\'est ta propre invitation. Envoie-la plutôt à ton partenaire.';

  @override
  String get flow_joinInvalid => 'Nous n\'avons pas trouvé cette invitation. Vérifie le code auprès de la personne qui te l\'a envoyé.';

  @override
  String get flow_joinTryLater => 'Tu as vérifié beaucoup de codes. Réessaie dans un petit moment.';

  @override
  String get flow_inviteErrorSignUp => 'Termine d\'abord la configuration de ton compte, puis réessaie.';

  @override
  String get flow_inviteErrorCap => 'Tu as déjà 3 invitations en attente. Annules-en une avant d\'en envoyer une autre.';

  @override
  String get flow_inviteErrorAgeRequired => 'Ajoute d\'abord ta date de naissance, puis envoie ton invitation.';

  @override
  String get flow_inviteErrorTryAgain => 'Nous n\'avons pas pu créer ton invitation. Réessaie.';

  @override
  String flow_inviteMsgSimpleOpen(String name) {
    return 'Bonjour $name, j\'aimerais que nous essayions Attune ensemble. C\'est un espace privé rien que pour nous deux.';
  }

  @override
  String get flow_inviteMsgSimpleOpenNoName => 'Bonjour, j\'aimerais que nous essayions Attune ensemble. C\'est un espace privé rien que pour nous deux.';

  @override
  String flow_inviteMsgSimpleGet(String link) {
    return 'Télécharge l\'application : $link';
  }

  @override
  String flow_inviteMsgCasualOpen(String name) {
    return 'Coucou $name ! J\'ai trouvé une appli pour les couples et j\'ai pensé à nous. Privée, juste toi et moi.';
  }

  @override
  String get flow_inviteMsgCasualOpenNoName => 'Coucou ! J\'ai trouvé une appli pour les couples et j\'ai pensé à nous. Privée, juste toi et moi.';

  @override
  String flow_inviteMsgCasualGet(String link) {
    return 'Elle est ici : $link';
  }

  @override
  String flow_inviteMsgPidginOpen(String name) {
    return '$name, viens, on essaie Attune. C\'est un espace privé rien que pour toi et moi.';
  }

  @override
  String get flow_inviteMsgPidginOpenNoName => 'Viens, on essaie Attune. C\'est un espace privé rien que pour toi et moi.';

  @override
  String flow_inviteMsgPidginGet(String link) {
    return 'Télécharge-la : $link';
  }

  @override
  String get flow_inviteMsgTapAgain => 'Tu l\'as déjà installée ? Appuie à nouveau sur le lien pour me rejoindre.';

  @override
  String flow_inviteMsgYourCode(String code) {
    return 'Ton code : $code';
  }

  @override
  String get flow_inviteMsgFoundMyself => 'Je l\'ai trouvée par moi-même. J\'ai simplement pensé que ce serait chouette.';

  @override
  String get flow_inviteCodeServerError => 'Un problème est survenu de notre côté. Réessaie.';

  @override
  String flow_invitePartnerBodyNamed(String name) {
    return 'Envoie un lien. Quand $name le rejoint, votre espace privé s\'ouvre.';
  }

  @override
  String get flow_r1NameLabel => 'Son prénom (facultatif)';

  @override
  String get flow_r1NameHelper => 'Utilisé dans ton message et sur ce téléphone uniquement.';

  @override
  String get flow_r1ToneTitle => 'Quel ton veux-tu ?';

  @override
  String get flow_r1ToneGroup => 'Choisis un style de message';

  @override
  String get flow_r1ToneSimple => 'Simple';

  @override
  String get flow_r1ToneCasual => 'Décontracté';

  @override
  String get flow_r1TonePidgin => 'Pidgin';

  @override
  String get flow_r1FoundMyselfToggle => 'Ajouter : « Je l\'ai trouvée par moi-même. J\'ai simplement pensé que ce serait chouette. »';

  @override
  String get flow_r1PreviewTitle => 'Ce que ton partenaire verra';

  @override
  String flow_r1PreviewTitleNamed(String name) {
    return 'Ce que $name verra';
  }

  @override
  String get flow_r1Making => 'Création de ton invitation';

  @override
  String get flow_r1CodePending => '(ton code)';

  @override
  String get flow_r1SendWhatsApp => 'Envoyer sur WhatsApp';

  @override
  String get flow_r1ShareOther => 'Partager autrement';

  @override
  String get flow_r1ShowQr => 'Afficher le code QR';

  @override
  String get flow_r1CopyCode => 'Copier le code';

  @override
  String get flow_r1CodeCopied => 'Code copié.';

  @override
  String get flow_r1QrTitle => 'Ton code d\'invitation';

  @override
  String get flow_r1QrSemantics => 'Un code QR pour ton lien d\'invitation';

  @override
  String flow_inviteCodeSemantics(String code) {
    return 'Code d\'invitation $code';
  }

  @override
  String flow_ri3Title(String name) {
    return 'Rejoindre $name ?';
  }

  @override
  String get flow_ri3TitleUnnamed => 'Rejoindre ton partenaire ?';

  @override
  String flow_ri3Body(String name) {
    return '$name t\'a invité dans un espace privé sur Attune.';
  }

  @override
  String get flow_ri3BodyUnnamed => 'Ton partenaire t\'a invité dans un espace privé sur Attune.';

  @override
  String flow_ri3Button(String name) {
    return 'Rejoindre $name';
  }

  @override
  String get flow_ri3ButtonUnnamed => 'Rejoindre';

  @override
  String get flow_joinOtherWay => 'Ce n\'est pas ce que tu attendais ? Choisis une autre façon d\'utiliser Attune';

  @override
  String get flow_joinEnterAgain => 'Saisir à nouveau le code';

  @override
  String get flow_joinExpiredTitle => 'Cette invitation a expiré.';

  @override
  String flow_joinExpired(String name) {
    return 'Demande à $name d\'en envoyer une nouvelle.';
  }

  @override
  String get flow_joinExpiredUnnamed => 'Demande à la personne qui te l\'a envoyée d\'en envoyer une nouvelle.';

  @override
  String flow_joinAskWhatsApp(String name) {
    return 'Demander à $name sur WhatsApp';
  }

  @override
  String get flow_joinAskWhatsAppUnnamed => 'Demander sur WhatsApp';

  @override
  String flow_joinExpiredMessage(String name) {
    return 'Coucou $name, mon invitation Attune a expiré. Peux-tu m\'en envoyer une nouvelle ?';
  }

  @override
  String get flow_joinExpiredMessageUnnamed => 'Coucou, mon invitation Attune a expiré. Peux-tu m\'en envoyer une nouvelle ?';

  @override
  String get flow_joinChecking => 'Vérification de ton invitation';

  @override
  String flow_linkedTitle(String couple) {
    return 'Bienvenue, $couple';
  }

  @override
  String flow_linkedBody(String name) {
    return 'Ton espace privé avec $name est ouvert.';
  }

  @override
  String get flow_linkedBodyUnnamed => 'Ton espace privé avec ton partenaire est ouvert.';

  @override
  String flow_pushAskR4(String name) {
    return 'Être prévenu quand $name t\'écrit';
  }

  @override
  String get flow_pushAskR4Unnamed => 'Être prévenu quand ton partenaire t\'écrit';

  @override
  String get flow_inviteErrorNotPossible => 'Nous n\'avons pas pu créer ton invitation. Si tu penses que c\'est une erreur, contacte l\'assistance.';

  @override
  String get flow_guideWaitLine => 'Si cela prend un peu de temps, nous te proposerons un espace de réflexion privé.';

  @override
  String get flow_guideReflectTitle => 'Un espace privé en attendant';

  @override
  String get flow_guideReflectBody => 'Tes réflexions restent privées, rien que pour toi.';

  @override
  String get flow_guideOpenJournal => 'Ouvrir ton journal';

  @override
  String get flow_guideWeekTitle => 'Une semaine s\'est écoulée';

  @override
  String flow_guideWeekBody(String name) {
    return 'Ton invitation à $name est restée ouverte une semaine. Que veux-tu faire ?';
  }

  @override
  String get flow_guideWeekBodyUnnamed => 'Ton invitation à ton partenaire est restée ouverte une semaine. Que veux-tu faire ?';

  @override
  String get flow_guideKeepWaiting => 'Continuer à attendre';

  @override
  String get flow_guideSendNew => 'Envoyer une nouvelle invitation';

  @override
  String get flow_guideSendNewHelper => 'Envoie-la au même numéro ou à un autre.';

  @override
  String get flow_guideOnMyOwn => 'Utiliser Attune seul pour l\'instant';

  @override
  String flow_day30(String name) {
    return 'Envoyer une nouvelle invitation à $name ?';
  }

  @override
  String get flow_day30Unnamed => 'Envoyer une nouvelle invitation à ton partenaire ?';

  @override
  String get flow_day30Dismiss => 'Ignorer';

  @override
  String get flow_r3SendAgain => 'Renvoyer';

  @override
  String flow_invitePartnerNamed(String name) {
    return 'Inviter $name';
  }

  @override
  String get aboutUs_title => 'À propos de nous';

  @override
  String aboutUs_step(int step, int total) {
    return '$step sur $total';
  }

  @override
  String aboutUs_stepSemantics(int step, int total) {
    return 'Question $step sur $total';
  }

  @override
  String get aboutUs_skip => 'Passer';

  @override
  String get aboutUs_done => 'OK';

  @override
  String get aboutUs_save => 'Enregistrer';

  @override
  String get aboutUs_saving => 'Enregistrement…';

  @override
  String get aboutUs_saved => 'Enregistré';

  @override
  String get aboutUs_moreAboutBody => 'Chacun de vous peut modifier ces réponses. Elles ne servent jamais à vous noter ni à vous classer.';

  @override
  String aboutUs_moreAboutDraft(String name) {
    return 'Avant que $name te rejoigne, tes réponses sont un brouillon que toi seul peux voir. Quand $name te rejoint, tes réponses deviennent votre À propos de nous commun.';
  }

  @override
  String get aboutUs_moreAboutDraftUnnamed => 'Avant que ton partenaire te rejoigne, tes réponses sont un brouillon que toi seul peux voir. Quand ton partenaire te rejoint, tes réponses deviennent votre À propos de nous commun.';

  @override
  String get aboutUs_stageQuestion => 'Qu\'est-ce qui vous décrit le mieux en ce moment ?';

  @override
  String get aboutUs_stageDating => 'On se fréquente';

  @override
  String get aboutUs_stageEngaged => 'Fiancés';

  @override
  String get aboutUs_stageMarried => 'Mariés';

  @override
  String get aboutUs_stageOther => 'Autre chose';

  @override
  String get aboutUs_stageEngagedHelper => 'Vous prévoyez de vous marier, y compris après la demande coutumière (le « knocking ») et avant le mariage.';

  @override
  String get aboutUs_stageMarriedHelper => 'Tout type de mariage : coutumier, religieux ou civil.';

  @override
  String get aboutUs_stageWordsLabel => 'Avec tes propres mots';

  @override
  String get aboutUs_sinceQuestion => 'Quand vous êtes-vous mis ensemble ?';

  @override
  String get aboutUs_sinceWhy => 'Pour que nous puissions nous souvenir de votre anniversaire. Si tu n\'es pas sûr de la date exacte, choisis-en une proche d\'un souvenir marquant de cette période.';

  @override
  String get aboutUs_monthLabel => 'Mois';

  @override
  String get aboutUs_yearLabel => 'Année';

  @override
  String get aboutUs_dayLabel => 'Jour';

  @override
  String get aboutUs_monthOptional => 'Mois (facultatif)';

  @override
  String get aboutUs_dayOptional => 'Jour (facultatif)';

  @override
  String get aboutUs_notSure => 'Je ne sais pas';

  @override
  String get aboutUs_sinceChoose => 'Choisir une date';

  @override
  String aboutUs_togetherYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get aboutUs_togetherToday => 'Ça commence aujourd\'hui';

  @override
  String aboutUs_anniversaryIn(String span) {
    return 'Votre prochain anniversaire est dans $span';
  }

  @override
  String get aboutUs_anniversaryIsToday => 'C\'est votre anniversaire aujourd\'hui';

  @override
  String get aboutUs_stageCheerDating => 'Apprendre à se connaître est une aventure en soi.';

  @override
  String get aboutUs_stageCheerEngaged => 'Une promesse faite. À la route qui vous attend.';

  @override
  String get aboutUs_stageCheerMarried => 'Deux vies, une seule histoire. À tous les chapitres.';

  @override
  String get aboutUs_stageCheerOther => 'Chaque relation a sa propre histoire. La vôtre aussi.';

  @override
  String get aboutUs_livingCheerTogether => 'Partager un foyer, et tous les petits moments du quotidien.';

  @override
  String get aboutUs_livingCheerNearby => 'Tout près, avec un peu d\'espace à soi.';

  @override
  String get aboutUs_livingCheerFar => 'À des kilomètres, et pourtant proches.';

  @override
  String get aboutUs_cheerNew => 'Chaque histoire commence quelque part. À la vôtre.';

  @override
  String get aboutUs_cheerYears => 'Regardez le chemin parcouru ensemble.';

  @override
  String get aboutUs_cheerFive => 'Des années à vous choisir l\'un l\'autre.';

  @override
  String get aboutUs_cheerDecade => 'Dix ans et plus. Cela mérite d\'être célébré.';

  @override
  String get aboutUs_sinceSuggestions => 'Dates suggérées';

  @override
  String get aboutUs_errorFuture => 'Cette date est dans le futur.';

  @override
  String get aboutUs_errorNoSuchDate => 'Vérifie le jour et le mois.';

  @override
  String get aboutUs_errorNeedsYear => 'Choisis une année.';

  @override
  String get aboutUs_marryQuestion => 'En quelle année vous êtes-vous mariés ?';

  @override
  String aboutUs_ceremonyN(int n) {
    return 'Cérémonie $n';
  }

  @override
  String get aboutUs_ceremonyLabelGroup => 'Quel type de cérémonie ? (facultatif)';

  @override
  String get aboutUs_labelCustomary => 'Coutumière';

  @override
  String get aboutUs_labelChurch => 'À l\'église';

  @override
  String get aboutUs_labelMosque => 'À la mosquée';

  @override
  String get aboutUs_labelCivil => 'Civile';

  @override
  String get aboutUs_labelOther => 'Autre';

  @override
  String get aboutUs_addCeremony => 'Vous avez eu plusieurs cérémonies ? Ajoutes-en une autre';

  @override
  String get aboutUs_removeCeremony => 'Retirer cette cérémonie';

  @override
  String get aboutUs_livingQuestion => 'Comment vivez-vous ?';

  @override
  String get aboutUs_livingTogether => 'Ensemble';

  @override
  String get aboutUs_livingApartNearby => 'Séparés, mais proches';

  @override
  String get aboutUs_livingLongDistance => 'À distance';

  @override
  String get aboutUs_livingWhy => 'Pour que les projets, les cartes et les rappels correspondent à votre façon de vivre.';

  @override
  String get aboutUs_childrenQuestion => 'Y a-t-il des enfants dans votre vie à deux ?';

  @override
  String get aboutUs_childrenNo => 'Non';

  @override
  String get aboutUs_childrenYes => 'Oui';

  @override
  String get aboutUs_childrenExpecting => 'Nous attendons un enfant';

  @override
  String get aboutUs_childrenPreferNot => 'Je préfère ne pas le dire';

  @override
  String get aboutUs_childrenWhy => 'Pour que les idées et les rappels conviennent à votre famille.';

  @override
  String get aboutUs_anniversaryQuestion => 'Voulez-vous qu\'on vous rappelle votre anniversaire ?';

  @override
  String get aboutUs_anniversarySwitch => 'Nous le rappeler';

  @override
  String get aboutUs_anniversaryTogether => 'Le jour où vous vous êtes mis ensemble';

  @override
  String aboutUs_anniversaryCeremony(String label, String year) {
    return 'Cérémonie $label, $year';
  }

  @override
  String aboutUs_anniversaryCeremonyPlain(String year) {
    return 'Cérémonie, $year';
  }

  @override
  String get aboutUs_anniversaryWhatDay => 'Quel jour était-ce ?';

  @override
  String get aboutUs_rowSince => 'Ensemble depuis';

  @override
  String get aboutUs_rowStage => 'Votre relation';

  @override
  String get aboutUs_rowCeremonies => 'Vos cérémonies';

  @override
  String get aboutUs_rowLiving => 'Votre façon de vivre';

  @override
  String get aboutUs_rowChildren => 'Enfants';

  @override
  String get aboutUs_rowAnniversary => 'Rappel d\'anniversaire';

  @override
  String get aboutUs_notAnswered => 'Pas encore de réponse';

  @override
  String get aboutUs_anniversaryOff => 'Désactivé';

  @override
  String aboutUs_ceremonyLine(String label, String year) {
    return '$label, $year';
  }

  @override
  String aboutUs_changedBy(String name) {
    return 'Modifié par $name';
  }

  @override
  String get aboutUs_changedByYou => 'Modifié par toi';

  @override
  String get aboutUs_changedByPartner => 'Modifié par ton partenaire';

  @override
  String get aboutUs_footer => 'Chacun de vous peut modifier ces réponses. Elles ne servent jamais à vous noter ni à vous classer.';

  @override
  String aboutUs_readOnlyUntil(String date) {
    return 'Tu peux lire ceci jusqu\'au $date.';
  }

  @override
  String get aboutUs_pendingSync => 'Enregistré sur ce téléphone. Ce sera partagé quand tu seras de nouveau en ligne.';

  @override
  String get aboutUs_loadFailed => 'Nous n\'avons pas pu charger À propos de nous. Vérifie ta connexion et réessaie.';

  @override
  String get aboutUs_answerQuestions => 'Répondre à quelques questions';

  @override
  String get aboutUs_rowEditHint => 'Modifier';

  @override
  String get aboutUs_errorAnniversaryNeedsDay => 'Ton rappel d\'anniversaire a besoin de la date complète. Choisis le jour, ou désactive d\'abord le rappel.';

  @override
  String get aboutUs_errorReadOnly => 'À propos de nous ne peut pas être modifié pour le moment.';

  @override
  String get aboutUs_errorWordsTooLong => 'Utilise 40 caractères ou moins.';

  @override
  String get aboutUs_cardTitle => 'À propos de nous';

  @override
  String aboutUs_cardBody(String name) {
    return 'Quelques questions simples sur vous deux. Tu peux en passer. $name voit tes réponses après t\'avoir rejoint.';
  }

  @override
  String get aboutUs_cardBodyUnnamed => 'Quelques questions simples sur vous deux. Tu peux en passer. Ton partenaire voit tes réponses après t\'avoir rejoint.';

  @override
  String aboutUs_chatCardBody(String couple) {
    return 'Quelques réponses rapides pour que les projets, les rappels et les idées conviennent à $couple.';
  }

  @override
  String get aboutUs_chatCardBodyUnnamed => 'Quelques réponses rapides pour que les projets, les rappels et les idées conviennent à votre relation.';

  @override
  String get aboutUs_chatCardHidden => 'Masqué. À propos de nous reste dans les Réglages, sous Votre relation.';

  @override
  String get aboutUs_settingsSubtitle => 'Quand vous vous êtes mis ensemble, où vous vivez et plus encore';

  @override
  String get aboutUs_reminderFollows => 'Ce rappel suit À propos de nous';

  @override
  String get aboutUs_reminderChange => 'Modifier dans À propos de nous';

  @override
  String get aboutUs_reminderStopTitle => 'Ton rappel d\'anniversaire va s\'arrêter';

  @override
  String get aboutUs_reminderStopBody => 'Il suit la date de cette cérémonie. Il peut suivre à la place le jour où vous vous êtes mis ensemble.';

  @override
  String get aboutUs_reminderStopOff => 'Le désactiver';

  @override
  String get aboutUs_reminderOffline => 'Nous n\'avons pas pu vérifier ce rappel. Vérifie ta connexion et réessaie.';

  @override
  String get aboutUs_reminderTimes => 'Heures du rappel et note';

  @override
  String get aboutUs_reminderLocked => 'Sa date, son titre et son type suivent À propos de nous.';

  @override
  String get aboutUs_anniversaryHandMade => 'Tu as déjà un rappel d\'anniversaire, nous n\'en ajouterons donc pas un autre.';

  @override
  String get flow_dormantTitle => 'Bienvenue sur Attune';

  @override
  String get flow_dormantBody => 'Commençons la configuration.';

  @override
  String get flow_dormantNew => 'Je découvre Attune';

  @override
  String get flow_dormantUsedBefore => 'Tu as déjà utilisé Attune avec ce numéro ? Contacte l\'assistance';

  @override
  String get flow_dormantFailed => 'Nous n\'avons pas pu joindre Attune. Vérifie ta connexion et réessaie.';

  @override
  String get flow_dormantTryLater => 'Trop de tentatives. Réessaie dans une heure.';

  @override
  String get flow_dormantExpired => 'Cela a pris trop de temps. Saisis à nouveau ton numéro.';

  @override
  String get flow_freshStartTitle => 'Encore un code pour terminer';

  @override
  String flow_freshStartBody(String phone) {
    return 'Nous enverrons un nouveau code au $phone.';
  }

  @override
  String get flow_freshStartSend => 'Envoyer le code';

  @override
  String get flow_dobSettingsTitle => 'Date de naissance';

  @override
  String get flow_dobSettingsSubtitle => 'Seul ton âge est affiché, jamais la date';

  @override
  String flow_dobSettingsAge(int age) {
    return 'Ton âge : $age';
  }

  @override
  String get flow_dobSettingsNoAge => 'Nous n\'avons pas encore ta date de naissance.';

  @override
  String flow_dobSettingsFixUntil(String date) {
    return 'Si elle est fausse, tu peux la corriger une seule fois, jusqu\'au $date.';
  }

  @override
  String get flow_dobSettingsContact => 'Pour la changer, contacte l\'assistance.';

  @override
  String get flow_dobSettingsFix => 'Corriger une erreur';

  @override
  String get flow_dobFixTitle => 'Corrige ta date de naissance';

  @override
  String get flow_dobFixSaved => 'Enregistré.';

  @override
  String get flow_dobSettingsLoadFailed => 'Nous n\'avons pas pu charger cela. Vérifie ta connexion et réessaie.';

  @override
  String get support_childReportTitle => 'Signaler une inquiétude concernant un enfant';

  @override
  String get support_childReportSubtitle => 'Une personne de notre équipe lit chaque signalement';

  @override
  String get support_childReportBody => 'Dis-nous ce que tu as vu et où. Une personne de notre équipe lit chaque signalement. Si un enfant est en danger en ce moment, appelle le numéro d\'urgence de ton pays.';

  @override
  String get support_childReportWhere => 'Où l\'as-tu vu ?';

  @override
  String get support_childReportChat => 'Discussion';

  @override
  String get support_childReportStories => 'Stories';

  @override
  String get support_childReportOpinions => 'Avis';

  @override
  String get support_childReportDating => 'Rencontres';

  @override
  String get support_childReportElsewhere => 'Ailleurs';

  @override
  String get support_childReportDetails => 'Qu\'as-tu vu ?';

  @override
  String get support_childReportNoScreenshot => 'Ne fais pas de capture d\'écran, n\'enregistre pas et ne transfère rien de ce que tu as vu. Dis-nous où cela se trouve, et nous le retrouverons.';

  @override
  String support_childReportCount(int count, int max) {
    return '$count sur $max';
  }

  @override
  String get support_childReportSend => 'Envoyer le signalement';

  @override
  String get support_childReportThanks => 'Merci. Nous avons bien reçu ton signalement.';

  @override
  String support_childReportLimit(String email) {
    return 'Tu as envoyé 5 signalements aujourd\'hui. Pour nous en dire plus, écris à $email.';
  }

  @override
  String get support_childReportFailed => 'Nous n\'avons pas pu envoyer cela. Vérifie ta connexion et réessaie.';

  @override
  String get support_childReportDone => 'OK';

  @override
  String get support_childReportTooLong => 'C\'est trop long. Limite-toi à 2 000 caractères ou moins.';

  @override
  String support_childReportInvalid(String email) {
    return 'Nous n\'avons pas pu envoyer cela tel quel. Raccourcis ton texte et réessaie, ou écris à $email.';
  }

  @override
  String get support_resourcesTitle => 'Ressources d\'aide';

  @override
  String get support_resourcesIntro => 'Si quelque chose ne te semble pas sûr, ces contacts et ces ressources de planification peuvent t\'être utiles.';

  @override
  String get support_resourcesNoEmergencyService => 'Attune ne peut pas évaluer une urgence ni contacter des secours à ta place.';

  @override
  String get support_quickExit => 'Sortie rapide';

  @override
  String get support_quickExitHowTitle => 'Comment fonctionne « Quitter maintenant »';

  @override
  String get support_quickExitHow => 'Attune est aussitôt recouvert. Derrière l\'écran de couverture, Attune efface ce qu\'il conserve sur ce téléphone : le widget de l\'écran d\'accueil et le plan de l\'écran de verrouillage, les tuiles et les repères de carte enregistrés, et les images des stories. À la prochaine ouverture d\'Attune, il te demande ton code PIN de sécurité si tu en as défini un. Sur Android, Attune se ferme aussi. Sur iPhone, balaie vers le haut pour quitter.';

  @override
  String get support_quickExitBody => 'Appuie pour quitter l\'application et afficher un écran neutre.';

  @override
  String get support_exitNow => 'Quitter maintenant';

  @override
  String get support_notNow => 'Pas pertinent pour le moment';

  @override
  String support_helpFor(String country) {
    return 'Aide pour $country';
  }

  @override
  String get support_changeCountry => 'Changer';

  @override
  String support_changeCountryLabel(String country) {
    return 'Changer de pays. Affichage actuel : $country';
  }

  @override
  String get support_chooseCountry => 'Choisis ton pays pour voir l\'aide près de chez toi.';

  @override
  String get support_chooseCountryButton => 'Choisir un pays';

  @override
  String get support_loading => 'Recherche d\'aide près de chez toi';

  @override
  String get support_emergencyHeading => 'En cas d\'urgence';

  @override
  String get support_anywhereHeading => 'Partout dans le monde';

  @override
  String get support_categoryEmergency => 'Urgence';

  @override
  String get support_categoryDv => 'Violences conjugales';

  @override
  String get support_categoryCrisis => 'Quelqu\'un à qui parler maintenant';

  @override
  String get support_categorySexualAssault => 'Agression sexuelle';

  @override
  String get support_categorySextortion => 'Menaces de diffuser des images';

  @override
  String get support_categoryChildSafety => 'Un enfant en danger';

  @override
  String get support_categoryYouth => 'Pour les jeunes';

  @override
  String get support_categoryLgbtqLegal => 'Aide LGBTQ+ et aide juridique';

  @override
  String get support_categoryGrief => 'Deuil';

  @override
  String get support_categoryPerinatal => 'Grossesse et après la naissance';

  @override
  String get support_categoryAddiction => 'Alcool, drogues et jeux d\'argent';

  @override
  String get support_categoryFinancialControl => 'Argent et contrôle';

  @override
  String get support_notPolice => 'Pas la police';

  @override
  String get support_police => 'Police';

  @override
  String support_call(String number) {
    return 'Appeler le $number';
  }

  @override
  String support_text(String number) {
    return 'Envoyer un SMS au $number';
  }

  @override
  String get support_whatsapp => 'WhatsApp';

  @override
  String get support_website => 'Site web';

  @override
  String support_callConfirmTitle(String number) {
    return 'Appeler le $number ?';
  }

  @override
  String get support_callConfirmBody => 'Les appels peuvent apparaître dans l\'historique des appels de ton téléphone.';

  @override
  String get support_callConfirmCall => 'Appeler';

  @override
  String support_textConfirmTitle(String number) {
    return 'Envoyer un SMS au $number ?';
  }

  @override
  String get support_textConfirmBody => 'Les messages peuvent rester sur ton téléphone.';

  @override
  String support_linkConfirmTitle(String site) {
    return 'Ouvrir $site ?';
  }

  @override
  String get support_linkConfirmBody => 'Cela peut apparaître dans l\'historique de ton navigateur.';

  @override
  String get support_open => 'Ouvrir';

  @override
  String get support_cancel => 'Annuler';

  @override
  String support_unsupported(String country) {
    return 'Nous n\'avons pas encore de liste vérifiée pour $country.';
  }

  @override
  String support_noFocusList(String country) {
    return 'Nous n\'avons pas encore de liste vérifiée sur ce sujet pour $country.';
  }

  @override
  String get support_findHelpline => 'Trouver une ligne d\'aide';

  @override
  String get support_localEmergency => 'En cas d\'urgence, appelle le numéro d\'urgence de ton pays.';

  @override
  String get support_griefTitle => 'Aide pour le deuil';

  @override
  String get support_youthTitle => 'Aide pour les jeunes';

  @override
  String get support_writeInJournal => 'En parler dans ton journal';

  @override
  String get support_settingsTitle => 'Trouver de l\'aide';

  @override
  String get support_settingsSubtitle => 'Des lignes d\'aide là où tu es';

  @override
  String get support_cannotOpen => 'Cela ne s\'est pas ouvert ici. Essaie depuis un autre téléphone ou un ordinateur.';

  @override
  String get flow_healingChoiceTitle => 'Que s\'est-il passé ?';

  @override
  String get flow_healingBreakup => 'Une rupture';

  @override
  String get flow_healingLoss => 'Une personne que j\'aime est décédée';

  @override
  String get support_whatsappConfirmBody => 'La conversation peut rester dans WhatsApp sur ton téléphone.';

  @override
  String get support_back => 'Retour';

  @override
  String get opinions_filterContactInfo => 'Les numéros de téléphone, e-mails, liens et noms d\'utilisateur ne peuvent pas figurer dans les Avis. Ils peuvent t\'identifier, toi ou quelqu\'un d\'autre. Retire-les et publie à nouveau.';

  @override
  String get opinions_filterSlur => 'Cela comprend un mot qui attaque des personnes pour ce qu\'elles sont. Les Avis ne l\'autorisent pas.';

  @override
  String get opinions_filterExplicit => 'Les Avis n\'autorisent pas le contenu sexuel. Tu peux décrire ce qui s\'est passé sans mots explicites.';

  @override
  String get opinions_filterQuoted => 'Le commentaire auquel tu réponds ne peut pas être cité dans les Avis. Tes propres mots, eux, sont acceptés. Ferme la réponse et publie à nouveau.';

  @override
  String get opinions_filterPollOption => 'Cela se trouve dans l\'une de tes options de sondage.';

  @override
  String get support_needSupportNow => 'Besoin d\'aide maintenant ?';

  @override
  String get opinions_reportAtRisk => 'Quelqu\'un est peut-être en danger';

  @override
  String get opinions_atRiskThanks => 'Merci. Une personne de notre équipe va examiner cela bientôt. Si quelqu\'un est en danger maintenant, appelle le numéro d\'urgence de ton pays.';

  @override
  String get opinions_atRiskSeeNumbers => 'Voir les numéros d\'urgence';

  @override
  String get opinions_atRiskClose => 'Fermer';

  @override
  String get opinions_reportFailed => 'Impossible d\'envoyer ton signalement. Réessaie.';

  @override
  String get opinions_reportSent => 'Merci. Ton signalement a été envoyé.';

  @override
  String get opinions_reportSending => 'Envoi de ton signalement';

  @override
  String get journal_supportCardBody => 'Si les choses te semblent lourdes en ce moment, tu n\'as pas à les porter seul. L\'aide est là si tu la veux.';

  @override
  String get journal_supportSeeSupport => 'Voir l\'aide';

  @override
  String get journal_supportNotNow => 'Pas maintenant';

  @override
  String get journal_supportPatternsAway => 'Les tendances s\'afficheront de nouveau ici plus tard';

  @override
  String get journal_supportPatternsAwayBody => 'Tes entrées sont enregistrées et restent privées, rien que pour toi.';

  @override
  String get journalPurpose_title => 'Pour quoi voudrais-tu ce journal ?';

  @override
  String get journalPurpose_hint => 'Ta première entrée commencera par une question adaptée. Rien ici n\'est partagé.';

  @override
  String get journalPurpose_understand => 'Pour me comprendre';

  @override
  String get journalPurpose_workThrough => 'Pour traverser quelque chose';

  @override
  String get journalPurpose_patterns => 'Pour repérer mes schémas';

  @override
  String get journalPurpose_skip => 'Passer';

  @override
  String get journalStart_title => 'Ton point de départ';

  @override
  String get journalStart_bodyNone => 'Un court quiz peut donner à tes tendances un point de départ. C\'est à toi de voir.';

  @override
  String get journalStart_bodySome => 'D\'après tes quiz.';

  @override
  String get journalStart_lovingOffer => 'Ce qui te fait sentir aimé';

  @override
  String get journalStart_lovingOfferHint => 'Cinq notes, moins d\'une minute';

  @override
  String get journalStart_attachmentOffer => 'Style d\'attachement';

  @override
  String get journalStart_attachmentOfferHint => '25 questions, environ 5 minutes';

  @override
  String journalStart_lovingLine(String ways) {
    return 'Ce qui te fait sentir aimé : $ways.';
  }

  @override
  String journalStart_lovingLineLittle(String ways) {
    return 'Ce qui te fait sentir aimé, un peu : $ways.';
  }

  @override
  String journalStart_attachmentLine(String sentence) {
    return 'Ta façon habituelle de créer du lien : $sentence';
  }

  @override
  String get journalStart_seeMore => 'En voir plus';

  @override
  String get journalStart_loading => 'Chargement de ton point de départ';

  @override
  String get dating_gentleWaitTitle => 'Avant de commencer';

  @override
  String dating_gentleWaitBody(String endDate, String openDate) {
    return 'Ta relation sur Attune s\'est terminée le $endDate. Les Rencontres s\'ouvrent pour toi le $openDate, quand votre espace partagé se ferme. Si vous le fermez tous les deux plus tôt, les Rencontres s\'ouvrent à ce moment-là.';
  }

  @override
  String get dating_gentleWaitNotJudgement => 'Cette pause existe parce que ta relation s\'est terminée ici. Ce n\'est pas un jugement sur toi.';

  @override
  String get dating_gentleWaitQuestionsTitle => 'Trois questions, rien que pour toi';

  @override
  String get dating_gentleWaitQuestionsHint => 'Toi seul peux les voir, et rien n\'est noté.';

  @override
  String get dating_gentleWaitQuestion1 => 'Qu\'est-ce que tu veux emporter dans ta prochaine relation ?';

  @override
  String get dating_gentleWaitQuestion2 => 'Qu\'espères-tu maintenant ?';

  @override
  String get dating_gentleWaitQuestion3 => 'Comment sauras-tu que tu as besoin de plus de temps ?';

  @override
  String dating_gentleWaitAnswerCount(int count, int max) {
    return '$count sur $max caractères';
  }

  @override
  String get dating_gentleWaitSave => 'Enregistrer mes réponses';

  @override
  String get dating_gentleWaitSaved => 'Tes réponses sont enregistrées.';

  @override
  String get dating_gentleWaitHealing => 'La Guérison est là si tu en as envie. Elle est là pour aider, et elle n\'est jamais obligatoire.';

  @override
  String get dating_gentleWaitSetUp => 'Configurer les Rencontres maintenant';

  @override
  String get dating_offline => 'Tu es hors ligne. Les Rencontres ont besoin d\'une connexion.';

  @override
  String get dating_connectToSave => 'Connecte-toi pour enregistrer cette réponse.';

  @override
  String get dating_errorGeneric => 'Un problème est survenu. Réessaie.';

  @override
  String get dating_retry => 'Réessayer';

  @override
  String get dating_gentleWaitClear => 'Effacer mes réponses';

  @override
  String get dating_gentleWaitCleared => 'Tes réponses sont effacées.';

  @override
  String get dating_gentleWaitBusy => 'Cela prend un peu plus de temps que d\'habitude. Tes réponses sont toujours là, réessaie dans un instant.';

  @override
  String get dating_busy => 'Cela prend un peu plus de temps que d\'habitude. Réessaie dans un instant.';

  @override
  String get dating_gentleWaitClearBusy => 'Cela prend un peu plus de temps que d\'habitude. Essaie d\'effacer à nouveau dans un instant.';

  @override
  String dating_gentleWaitBodyNoShortcut(String endDate, String openDate) {
    return 'Ta relation sur Attune s\'est terminée le $endDate. Les Rencontres s\'ouvrent pour toi le $openDate.';
  }

  @override
  String get dating_unlockButton => 'Saisir mon PIN';

  @override
  String get dating_sectionReverify => 'Confirme que c\'est bien toi sur ce téléphone pour voir les Rencontres.';

  @override
  String get dating_gentleWaitNotEligible => 'Les Rencontres ne sont pas disponibles sur ce compte pour le moment, donc tes réponses n\'ont pas été enregistrées.';

  @override
  String get dating_countryUk => 'le Royaume-Uni';

  @override
  String dating_countryWithRegions(String country, String regions) {
    return '$country ($regions)';
  }

  @override
  String dating_sectionNotOpen(String country) {
    return 'Les Rencontres ne sont pas encore ouvertes pour $country.';
  }

  @override
  String dating_sectionRegionOpenOnly(String regions) {
    return 'Les Rencontres sont ouvertes pour $regions pour le moment.';
  }

  @override
  String get dating_tellMe => 'Me prévenir quand ce sera disponible';

  @override
  String dating_tellMeRegion(String region) {
    return 'Me prévenir quand ce sera ouvert pour $region';
  }

  @override
  String get dating_tellMeDone => 'Nous te préviendrons. Tu peux désactiver cela dans les Réglages.';

  @override
  String get dating_tellMeOff => 'Désactiver cela';

  @override
  String dating_notOpenTitle(String country) {
    return 'Les Rencontres ne sont pas encore ouvertes pour $country';
  }

  @override
  String dating_notOpenBody(String countries) {
    return 'Attune ouvre les Rencontres un pays à la fois, pour que nous puissions les garder sûres et bien suivies. Elles sont ouvertes pour $countries maintenant.';
  }

  @override
  String dating_notOpenRegionTitle(String regions) {
    return 'Les Rencontres sont ouvertes pour $regions pour le moment';
  }

  @override
  String get dating_notOpenRegionBody => 'Nous ouvrons d\'autres régions dès que nous pouvons bien nous en occuper.';

  @override
  String get dating_justForMe => 'Utiliser Attune rien que pour moi';

  @override
  String get dating_sectionNotStarted => 'Rencontre quelques personnes par jour. Seulement quand c\'est réciproque.';

  @override
  String get dating_sectionFinish => 'Terminer la configuration des Rencontres';

  @override
  String dating_sectionFirstDrop(String date, String time) {
    return 'Tes premières présentations arrivent le $date à $time.';
  }

  @override
  String get dating_sectionActive => 'Les Rencontres sont activées. Tes présentations s\'afficheront ici.';

  @override
  String get dating_sectionPaused => 'Les Rencontres sont en pause. Personne de nouveau ne te voit.';

  @override
  String get dating_resume => 'Reprendre';

  @override
  String get dating_sectionPausedRelationship => 'Les Rencontres sont en pause tant que tu as un espace partagé sur Attune.';

  @override
  String dating_sectionSameGenderNote(String country) {
    return 'Les présentations entre personnes du même genre ne sont pas disponibles pour $country actuellement. Nous avons retiré ce choix de ton profil.';
  }

  @override
  String get dating_why => 'Pourquoi ?';

  @override
  String dating_whyBody(String country) {
    return 'Pour $country, les relations entre personnes du même genre peuvent présenter un risque juridique, et des personnes ont été ciblées via des applications de rencontre, y compris par des personnes qu\'elles connaissent. Tant que nous ne pouvons pas protéger correctement les gens dans ce pays, Attune ne présente que des hommes et des femmes les uns aux autres. Rien de ce que tu choisis ici n\'est conservé, sauf si tu continues. Nous réexaminerons cela après avoir obtenu des conseils juridiques et discuté avec des groupes locaux.';
  }

  @override
  String get dating_close => 'Fermer';

  @override
  String get dating_chooseAgain => 'Choisir à nouveau';

  @override
  String get dating_sectionAway => 'Les Rencontres sont masquées pendant ton absence.';

  @override
  String get dating_sectionRestricted => 'Ton compte de Rencontres est restreint. Le reste d\'Attune fonctionne comme d\'habitude.';

  @override
  String get dating_sectionHold => 'Ton profil de Rencontres est en pause pendant que nous examinons quelque chose.';

  @override
  String get dating_sectionAgeReview => 'Nous devons confirmer ton âge avant que tu puisses utiliser les Rencontres.';

  @override
  String get dating_sectionUnavailable => 'Les Rencontres ne sont pas disponibles sur ce compte pour le moment.';

  @override
  String get dating_sectionLockedLabel => 'Rencontres, verrouillées';

  @override
  String get dating_settingsTitle => 'Réglages des Rencontres';

  @override
  String get dating_settingsNotice => 'Me prévenir quand les Rencontres ouvrent';

  @override
  String get dating_settingsClearReflection => 'Effacer mes réponses aux trois questions';

  @override
  String get dating_errorPathNotDating => 'Choisis Rencontres dans Comment tu utilises Attune pour continuer.';

  @override
  String get dating_openHowYouUse => 'Comment tu utilises Attune';

  @override
  String get dating_errorResumeGates => 'Les Rencontres ne peuvent pas reprendre sur ce compte pour le moment.';

  @override
  String get dating_errorConsent => 'Accepte à nouveau les conditions des Rencontres pour continuer.';

  @override
  String get dating_errorIncomplete => 'Termine d\'abord la configuration des Rencontres.';

  @override
  String get dating_errorRateLimited => 'Tu as fait cela de nombreuses fois aujourd\'hui. Réessaie demain.';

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
  String get dating_side_gh_tema => 'Tema et Ashaiman';

  @override
  String get dating_side_gh_kumasi => 'Kumasi';

  @override
  String get dating_side_gh_outside_kumasi => 'En dehors de Kumasi';

  @override
  String get dating_region_gb_tlc => 'Nord-Est';

  @override
  String get dating_region_gb_tld => 'Nord-Ouest';

  @override
  String get dating_region_gb_tle => 'Yorkshire et Humber';

  @override
  String get dating_region_gb_tlf => 'Midlands de l\'Est';

  @override
  String get dating_region_gb_tlg => 'Midlands de l\'Ouest';

  @override
  String get dating_region_gb_tlh => 'Est de l\'Angleterre';

  @override
  String get dating_region_gb_tli => 'Londres';

  @override
  String get dating_region_gb_tlj => 'Sud-Est';

  @override
  String get dating_region_gb_tlk => 'Sud-Ouest';

  @override
  String get dating_region_gb_tll => 'Pays de Galles';

  @override
  String get dating_region_gb_tlm => 'Écosse';

  @override
  String get dating_region_gb_tln => 'Irlande du Nord';

  @override
  String get dating_noticeNotEligible => 'Nous ne pouvons pas configurer cela sur ce compte.';

  @override
  String get dating_faith_christian => 'Chrétien';

  @override
  String get dating_faith_muslim => 'Musulman';

  @override
  String get dating_faith_traditional => 'Traditionnel';

  @override
  String get dating_faith_hindu => 'Hindou';

  @override
  String get dating_faith_sikh => 'Sikh';

  @override
  String get dating_faith_jewish => 'Juif';

  @override
  String get dating_faith_buddhist => 'Bouddhiste';

  @override
  String get dating_faith_other => 'Autre';

  @override
  String get dating_faith_none => 'Aucune';

  @override
  String get dating_faith_prefer_not_to_say => 'Je préfère ne pas le dire';

  @override
  String get dating_denomination_catholic => 'Catholique';

  @override
  String get dating_denomination_anglican => 'Anglican';

  @override
  String get dating_denomination_methodist => 'Méthodiste';

  @override
  String get dating_denomination_presbyterian => 'Presbytérien';

  @override
  String get dating_denomination_pentecostal_charismatic => 'Pentecôtiste ou charismatique';

  @override
  String get dating_denomination_seventh_day_adventist => 'Adventiste du septième jour';

  @override
  String get dating_denomination_other_christian => 'Autre confession chrétienne';

  @override
  String get dating_denomination_church_of_england_anglican => 'Église d\'Angleterre ou anglican';

  @override
  String get dating_denomination_orthodox => 'Orthodoxe';

  @override
  String dating_stepOf(int n, int total) {
    return 'Étape $n sur $total';
  }

  @override
  String get dating_skip => 'Passer';

  @override
  String get dating_continue => 'Continuer';

  @override
  String get dating_notAvailableHere => 'Ce choix n\'est pas disponible ici.';

  @override
  String get dating_contactFilter => 'Les coordonnées ne peuvent pas figurer sur ton profil. Tu pourras les échanger dans une discussion quand vous serez prêts tous les deux.';

  @override
  String get dating_kindnessFilter => 'Reformule cela pour que ce soit bienveillant envers tout le monde.';

  @override
  String get dating_countryChangeLimited => 'Tu peux changer ton pays de Rencontres une fois tous les 30 jours.';

  @override
  String get dating_howTitle => 'Comment fonctionnent les Rencontres';

  @override
  String get dating_how1 => 'Jusqu\'à 3 présentations par jour, à l\'heure que tu choisis.';

  @override
  String get dating_how2 => 'Dire « Intéressé » reste privé. Vous n\'avez un match que quand vous êtes tous les deux intéressés.';

  @override
  String get dating_how3 => 'Les discussions des Rencontres sont séparées du reste d\'Attune. Les numéros de téléphone restent masqués jusqu\'à ce que vous choisissiez tous les deux de les échanger.';

  @override
  String get dating_how4 => 'Avant ta première présentation, un court selfie vidéo vérifie ton âge et que tes photos sont bien de toi. La vidéo est supprimée immédiatement.';

  @override
  String get dating_how5 => 'Tu ajouteras au moins 2 photos et répondras à 2 courtes questions.';

  @override
  String dating_how6(String date) {
    return 'Tes premières présentations peuvent arriver à partir du $date.';
  }

  @override
  String dating_how7(String countries) {
    return 'Les Rencontres sont ouvertes pour $countries.';
  }

  @override
  String get dating_how8 => 'La configuration utilise environ 15 Mo de données, surtout pour la vérification vidéo.';

  @override
  String get dating_setUpLater => 'Configurer plus tard';

  @override
  String get dating_justMeDone => 'Tu es sur « Juste pour moi ».';

  @override
  String get dating_undo => 'Annuler';

  @override
  String get dating_lookingTitle => 'Que recherches-tu ?';

  @override
  String get dating_intentMarriage => 'Le mariage';

  @override
  String get dating_intentCommitted => 'Une relation sérieuse';

  @override
  String get dating_intentCompanionship => 'De la compagnie, à mon rythme';

  @override
  String get dating_intentNotSure => 'Je ne sais pas encore';

  @override
  String get dating_timelineQ => 'Quand aimerais-tu te marier ?';

  @override
  String get dating_timelineSoon => 'Dans un an ou deux';

  @override
  String get dating_timelineFew => 'Dans quelques années';

  @override
  String get dating_timelineNone => 'Pas de délai précis';

  @override
  String get dating_timelineShow => 'Afficher cela sur mon profil';

  @override
  String get dating_attestation => 'Je ne suis marié sous aucune forme (coutumière, religieuse ou civile), je ne suis pas séparé d\'un conjoint et je ne suis pas dans une relation.';

  @override
  String get dating_attestationHelper => 'Les Rencontres sur Attune sont pour les personnes libres de commencer une relation.';

  @override
  String get dating_attestationError => 'Confirme que tu es libre de commencer une relation.';

  @override
  String get dating_separatedLink => 'Je suis séparé mais pas divorcé';

  @override
  String get dating_separatedSheet => 'Les Rencontres ne te sont pas encore ouvertes. Une fois ton divorce prononcé, tu seras le bienvenu ici. Attune rien que pour moi t\'est ouvert dès maintenant.';

  @override
  String get dating_marriedBefore => 'Déjà marié ? (facultatif)';

  @override
  String get dating_maritalNever => 'Jamais';

  @override
  String get dating_maritalDivorced => 'Divorcé';

  @override
  String get dating_maritalWidowed => 'Veuf';

  @override
  String get dating_maritalShow => 'Afficher sur mon profil';

  @override
  String get dating_whereTitle => 'Où es-tu ?';

  @override
  String get dating_countryLabel => 'Pays';

  @override
  String get dating_regionLabel => 'Région';

  @override
  String get dating_countryNotListed => 'Mon pays n\'est pas dans la liste';

  @override
  String dating_regionClosed(String regions) {
    return 'Les Rencontres sont ouvertes pour $regions pour le moment. Nous ouvrons d\'autres régions dès que nous pouvons bien nous en occuper.';
  }

  @override
  String dating_sideLabel(String region) {
    return 'De quel côté de $region ? (facultatif)';
  }

  @override
  String get dating_sideEither => 'L\'un ou l\'autre';

  @override
  String get dating_scopeQ => 'À quelle distance aimerais-tu rencontrer des gens ?';

  @override
  String get dating_scopeSide => 'Mon côté';

  @override
  String get dating_scopeRegion => 'Ma région';

  @override
  String dating_scopeCountry(String country) {
    return 'Partout pour $country';
  }

  @override
  String get dating_abroadRow => 'Ouvert aussi aux personnes d\'autres pays';

  @override
  String get dating_abroadDisabled => 'Disponible une fois que tu es vérifié et que ton compte a 14 jours.';

  @override
  String get dating_whereHelper => 'Nous n\'utilisons jamais ta position exacte. Les autres voient uniquement ta région.';

  @override
  String get dating_search => 'Rechercher';

  @override
  String get dating_choose => 'Choisir';

  @override
  String get dating_privacyTitle => 'Tes réponses restent privées';

  @override
  String get dating_privacyWhyHead => 'Pourquoi nous demandons';

  @override
  String get dating_privacyWhoHead => 'Qui voit quoi';

  @override
  String get dating_privacyNeverHead => 'Ce que nous ne faisons jamais';

  @override
  String get dating_privacyProtectedHead => 'Comment c\'est protégé';

  @override
  String get dating_privacyLeavingHead => 'Partir';

  @override
  String get dating_privacyWhy => 'Les prochaines questions portent sur toi et sur les personnes que tu aimerais rencontrer. Nous utilisons tes réponses uniquement pour te présenter à des personnes qui aimeraient aussi te rencontrer.';

  @override
  String get dating_privacyWho => 'Personne ne voit jamais qui tu aimerais rencontrer. Ton genre, ta foi et ton historique de mariage apparaissent sur ton profil uniquement si tu le choisis. Nous ne collectons jamais ta position exacte.';

  @override
  String get dating_privacyNever => 'Rien de ton journal, de tes quiz ou de la Guérison n\'est utilisé pour te présenter à quelqu\'un. Tes réponses ne sont jamais utilisées pour de la publicité, jamais vendues et jamais lues par une IA.';

  @override
  String get dating_privacyProtected => 'Ces réponses sont stockées chiffrées. Les personnes qui examinent les signalements ne peuvent pas les voir.';

  @override
  String get dating_privacyLeaving => 'Tu peux quitter les Rencontres à tout moment, et ces réponses sont supprimées.';

  @override
  String get dating_privacyConsent => 'J\'accepte qu\'Attune utilise mes réponses sur mon genre et sur les personnes que j\'aimerais rencontrer pour me présenter à elles.';

  @override
  String get dating_datingTerms => 'Conditions des Rencontres';

  @override
  String get dating_privacyNotice => 'Avis de confidentialité';

  @override
  String get dating_agreeContinue => 'Accepter et continuer';

  @override
  String get dating_youTitle => 'Qu\'est-ce qui te décrit le mieux ?';

  @override
  String get dating_identityWoman => 'Femme';

  @override
  String get dating_identityMan => 'Homme';

  @override
  String get dating_identityNonBinary => 'Non binaire';

  @override
  String get dating_moreSpecific => 'Ajouter quelque chose de plus précis';

  @override
  String get dating_specificTransWoman => 'Femme trans';

  @override
  String get dating_specificTransMan => 'Homme trans';

  @override
  String get dating_specificGenderfluid => 'Genre fluide';

  @override
  String get dating_specificGenderqueer => 'Genderqueer';

  @override
  String get dating_specificAgender => 'Agenre';

  @override
  String get dating_specificIntersex => 'Intersexe';

  @override
  String get dating_specificOwnWords => 'Avec mes propres mots';

  @override
  String get dating_specificInvalid => 'Utilise uniquement des lettres, des espaces et des tirets, 30 au maximum.';

  @override
  String get dating_nbPoolsQ => 'Devons-nous aussi te présenter à des personnes qui recherchent :';

  @override
  String get dating_poolWomen => 'Des femmes';

  @override
  String get dating_poolMen => 'Des hommes';

  @override
  String get dating_nbPoolsHelper => 'Les personnes ouvertes à tout le monde peuvent toujours t\'être présentées.';

  @override
  String get dating_pronouns => 'Pronoms (facultatif)';

  @override
  String get dating_genderShow => 'Afficher mon genre sur mon profil';

  @override
  String get dating_youHelper => 'Nous utilisons cela uniquement pour te présenter à des personnes qui veulent rencontrer quelqu\'un comme toi.';

  @override
  String dating_offCountryLine(String country) {
    return 'Pour $country, les Rencontres présentent pour l\'instant des hommes et des femmes les uns aux autres. Si aucune de ces options ne te correspond, les Rencontres ne peuvent pas encore te présenter à des personnes en toute sécurité ici.';
  }

  @override
  String get dating_supportForYou => 'Aide pour toi';

  @override
  String get dating_meetTitle => 'Qui aimerais-tu rencontrer ?';

  @override
  String get dating_seekMen => 'Des hommes';

  @override
  String get dating_seekWomen => 'Des femmes';

  @override
  String get dating_seekEveryone => 'Tout le monde';

  @override
  String get dating_meetPrivate => 'Toi seul peux voir cela. Cela n\'apparaît jamais sur ton profil.';

  @override
  String get dating_offMeetMen => 'Des hommes te seront présentés.';

  @override
  String get dating_offMeetWomen => 'Des femmes te seront présentées.';

  @override
  String dating_offMeetLine(String country) {
    return 'Pour $country, Attune présente pour l\'instant des hommes et des femmes les uns aux autres.';
  }

  @override
  String dating_ages(int min, int max) {
    return 'De $min à $max ans';
  }

  @override
  String dating_agesYoungest(int age) {
    return 'Le plus jeune : $age';
  }

  @override
  String dating_agesOldest(int age) {
    return 'Le plus âgé : $age';
  }

  @override
  String get dating_noteTitle => 'Avant d\'enregistrer cela';

  @override
  String dating_notePhone(String country) {
    return 'Ton numéro de téléphone vient d\'un pays ($country) où les relations entre personnes du même genre peuvent présenter un risque juridique, et où des personnes ont été ciblées via des applications de rencontre, y compris par des personnes qu\'elles connaissent.';
  }

  @override
  String get dating_noteThen => 'Attune n\'affiche jamais qui tu aimerais rencontrer, n\'affiche jamais la distance, et garde les Rencontres hors de tes notifications. Tu peux aussi définir un code PIN, utiliser une icône d\'application neutre, et quitter les Rencontres à tout moment pour supprimer ces réponses.';

  @override
  String get dating_noteSave => 'Enregistrer';

  @override
  String get dating_noteSetPin => 'Définir d\'abord un code PIN';

  @override
  String get dating_noteBack => 'Retour';

  @override
  String get dating_childrenTitle => 'Enfants';

  @override
  String get dating_childrenHaveQ => 'As-tu des enfants ?';

  @override
  String get dating_yes => 'Oui';

  @override
  String get dating_no => 'Non';

  @override
  String get dating_childrenWantQ => 'Veux-tu des enfants (ou plus d\'enfants) ?';

  @override
  String get dating_openToIt => 'Ouvert à l\'idée';

  @override
  String get dating_childrenMustMatch => 'Me présenter uniquement des personnes dont la réponse correspond à la mienne';

  @override
  String get dating_childrenExcludeParents => 'Je préfère ne pas rencontrer de personnes qui ont des enfants';

  @override
  String get dating_childrenHelper => 'Nous ne demandons jamais les noms ni l\'âge de tes enfants, et les photos avec des enfants ne peuvent pas être utilisées.';

  @override
  String get dating_faithTitle => 'Foi';

  @override
  String get dating_optional => 'Facultatif';

  @override
  String get dating_denomination => 'Confession (facultatif)';

  @override
  String get dating_importanceQ => 'Quelle importance a pour toi le fait de partager une foi ?';

  @override
  String get dating_importanceNo => 'Cela n\'a pas d\'importance';

  @override
  String get dating_importanceNice => 'Ce serait bien de la partager';

  @override
  String get dating_importanceMust => 'Nous devons la partager';

  @override
  String get dating_faithShow => 'Afficher ma foi sur mon profil';

  @override
  String get dating_faithConsent => 'La foi est une information sensible. J\'accepte qu\'Attune l\'utilise pour me présenter à d\'autres personnes.';

  @override
  String get dating_faithConsentError => 'Donne ton accord, ou choisis Passer.';

  @override
  String get dating_agesYoungestLabel => 'Le plus jeune';

  @override
  String get dating_agesOldestLabel => 'Le plus âgé';

  @override
  String get dating_photosTitle => 'Ajoute tes photos';

  @override
  String get dating_photosBody => 'Ajoute de 2 à 6 photos. Des photos nettes et récentes de toi seul(e) fonctionnent le mieux.';

  @override
  String get dating_photoAdd => 'Ajouter une photo';

  @override
  String dating_photoPreparing(int n) {
    return 'Préparation de la photo $n…';
  }

  @override
  String dating_photoUploading(int n) {
    return 'Envoi de la photo $n…';
  }

  @override
  String get dating_photoChecking => 'Vérification…';

  @override
  String get dating_photoReady => 'Prête';

  @override
  String get dating_photoReview => 'Une personne doit la vérifier. Cela prend généralement moins d\'une journée.';

  @override
  String dating_photoFaceUnclear(int n) {
    return 'Photo $n : nous n\'avons pas pu voir clairement ton visage.';
  }

  @override
  String dating_photoTooSmall(int n) {
    return 'La photo $n est trop petite.';
  }

  @override
  String dating_photoChild(int n) {
    return 'Photo $n : les photos avec des enfants ne peuvent pas être utilisées pour les Rencontres. La recadrer pour qu\'il n\'y ait que toi ?';
  }

  @override
  String get dating_photoCrop => 'Recadrer';

  @override
  String dating_photoCantUse(int n) {
    return 'La photo $n ne peut pas être utilisée.';
  }

  @override
  String dating_photoFailed(int n) {
    return 'La photo $n n\'a pas été envoyée. Réessaie.';
  }

  @override
  String dating_photoSlot(int n, String state) {
    return 'Photo $n sur 6, $state';
  }

  @override
  String get dating_photoMoveEarlier => 'Déplacer plus tôt';

  @override
  String get dating_photoMoveLater => 'Déplacer plus tard';

  @override
  String get dating_photoRemove => 'Retirer';

  @override
  String get dating_photoReplace => 'Remplacer';

  @override
  String get dating_photoCaption => 'Ajouter une légende (toi seul la vois)';

  @override
  String get dating_photoCaptionLabel => 'Légende';

  @override
  String get dating_photoSave => 'Enregistrer';

  @override
  String get dating_photosAfterMutual => 'Montrer mes photos seulement après que nous sommes tous les deux intéressés';

  @override
  String dating_photosAfterMutualFrom(String date) {
    return 'Disponible à partir du $date. Les nouveaux comptes montrent leurs photos pendant les 30 premiers jours, ce qui aide à empêcher les faux profils.';
  }

  @override
  String get dating_photosData => 'Chaque photo utilise environ 300 Ko.';

  @override
  String get dating_photosOffline => 'Tu es hors ligne. Ajoute des photos quand tu es connecté.';

  @override
  String get dating_promptsTitle => 'Un peu sur toi';

  @override
  String get dating_promptsBody => 'Réponds à 2 de ces phrases. Court, c\'est très bien.';

  @override
  String get dating_prompt_perfect_sunday => 'Pour moi, un dimanche parfait ressemble à…';

  @override
  String get dating_prompt_feel_at_home => 'Je me sens le plus chez moi quand…';

  @override
  String get dating_prompt_friends_say => 'Mes amis diraient que je suis…';

  @override
  String get dating_prompt_looking_for => 'Je cherche quelqu\'un qui…';

  @override
  String get dating_prompt_small_thing => 'Une petite chose qui illumine ma journée…';

  @override
  String get dating_prompt_win_me_over => 'La façon de me conquérir, c\'est…';

  @override
  String get dating_prompt_learning_to => 'J\'apprends à…';

  @override
  String get dating_prompt_family_describe => 'Ma famille me décrirait comme…';

  @override
  String get dating_prompt_place_love => 'Un genre d\'endroit où j\'aime passer du temps…';

  @override
  String get dating_prompt_ask_me_about => 'Demande-moi…';

  @override
  String get dating_promptTooShort => 'Au moins 10 caractères.';

  @override
  String dating_photoPickFailed(int n) {
    return 'Photo $n : tes photos n\'ont pas pu être ouvertes. Vérifie qu\'Attune peut y accéder dans les Réglages, puis réessaie.';
  }

  @override
  String dating_photoCropFailed(int n) {
    return 'La photo $n n\'a pas pu être recadrée. Réessaie.';
  }

  @override
  String get dating_textInvisible => 'Certains emojis et symboles ne peuvent pas être utilisés ici. Essaie de les retirer.';

  @override
  String get dating_promptNeedsWords => 'Ajoute quelques mots, pas seulement des emojis ou des symboles.';

  @override
  String get dating_verifyTitle => 'Vérifie que c\'est bien toi';

  @override
  String get dating_verifyBody => 'Un court selfie vidéo vérifie que tu es une vraie personne, que tes photos sont bien de toi, et que tu as plus de 18 ans. La vidéo est supprimée immédiatement. Nous ne conservons que le résultat : réussi ou non.';

  @override
  String get dating_previewTitle => 'Voici ce que les autres voient';

  @override
  String get dating_previewNever => 'Jamais affichés : qui tu aimerais rencontrer, ta position exacte, ta date de naissance.';

  @override
  String get dating_previewUnavailable => 'Ton aperçu ne peut pas être affiché pour le moment.';

  @override
  String get dating_tryAgain => 'Réessayer';

  @override
  String get dating_nameLabel => 'Prénom';

  @override
  String get dating_nameHelper => 'Utilise ton prénom ou le nom que tes amis te donnent.';

  @override
  String get dating_nameInvalid => 'Utilise de 1 à 30 caractères.';

  @override
  String get dating_save => 'Enregistrer';

  @override
  String get dating_editName => 'Modifier le prénom';

  @override
  String get dating_editLooking => 'Modifier ce que tu recherches';

  @override
  String get dating_editWhere => 'Modifier où tu es';

  @override
  String get dating_editPrompts => 'Modifier tes réponses';

  @override
  String get dating_editChildren => 'Modifier les enfants';

  @override
  String get dating_editAbout => 'Modifier ce que tu montres de toi';

  @override
  String get dating_editPhotos => 'Modifier les photos';

  @override
  String get dating_pushDigest => 'Me prévenir des nouvelles présentations et des matchs, au plus une fois par jour.';

  @override
  String get dating_pushTurnOn => 'Activer';

  @override
  String get dating_pushDigestOn => 'Nous te préviendrons des nouvelles présentations et des matchs, au plus une fois par jour.';

  @override
  String get dating_pushMessages => 'Me prévenir quand quelqu\'un m\'écrit';

  @override
  String dating_cardHeading(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_cardMarriage => 'Cherche le mariage';

  @override
  String get dating_cardMarriageSoon => 'Cherche le mariage, dans un an ou deux';

  @override
  String get dating_cardMarriageFew => 'Cherche le mariage, dans quelques années';

  @override
  String get dating_cardMarriageNone => 'Cherche le mariage, sans délai précis';

  @override
  String get dating_cardCommitted => 'Cherche une relation sérieuse';

  @override
  String get dating_cardCompanionship => 'Cherche de la compagnie, à un rythme confortable';

  @override
  String get dating_cardNotSure => 'Ne sait pas encore';

  @override
  String get dating_cardHasChildren => 'A des enfants';

  @override
  String get dating_cardNoChildren => 'Pas d\'enfants';

  @override
  String get dating_cardWantsChildren => 'Veut des enfants';

  @override
  String get dating_cardNoWantChildren => 'Ne veut pas d\'enfants';

  @override
  String get dating_cardOpenChildren => 'Ouvert aux enfants';

  @override
  String get dating_cardPhotosLater => 'Les photos apparaissent quand vous êtes tous les deux intéressés.';

  @override
  String get dating_cardShowPhotos => 'Afficher les photos (environ 1 Mo)';

  @override
  String dating_cardPhoto(int n, int count) {
    return 'Photo $n sur $count';
  }

  @override
  String get dating_readyTitle => 'Tout est prêt';

  @override
  String dating_readyFirst(String date, String time) {
    return 'Tes premières présentations arrivent le $date à $time.';
  }

  @override
  String get dating_readyChangeTime => 'Changer l\'heure';

  @override
  String get dating_readyTimeTitle => 'Choisis un moment où tu as quelques minutes de calme.';

  @override
  String get dating_readyWhile => 'En attendant';

  @override
  String get dating_readyJournal => 'Écrire dans ton journal';

  @override
  String get dating_readySharedQ => 'Quelqu\'un d\'autre utilise-t-il ce téléphone ?';

  @override
  String get dating_readyLock => 'Verrouiller les Rencontres avec ton PIN';

  @override
  String get dating_readyEveryOpen => 'Demander mon PIN à chaque ouverture d\'Attune';

  @override
  String get dating_done => 'OK';

  @override
  String get dating_readyGates => 'Nous devons encore vérifier que c\'est bien toi avant que les présentations commencent.';

  @override
  String get dating_editFaith => 'Modifier la foi';

  @override
  String get dating_editMarital => 'Modifier la situation matrimoniale';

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
  String get dating_settingsTime => 'Heure des présentations';

  @override
  String get dating_settingsWho => 'Qui j\'aimerais rencontrer';

  @override
  String get dating_settingsAges => 'Âges';

  @override
  String dating_settingsAgesValue(int min, int max) {
    return 'De $min à $max';
  }

  @override
  String get dating_settingsHowFar => 'Jusqu\'où';

  @override
  String get dating_settingsPhotosAfter => 'Photos après un intérêt réciproque';

  @override
  String get dating_settingsDataSaver => 'Économiseur de données';

  @override
  String get dating_settingsDataSaverSub => 'Afficher les photos seulement quand j\'appuie';

  @override
  String get dating_settingsNotifications => 'Notifications';

  @override
  String get dating_settingsPause => 'Mettre les Rencontres en pause';

  @override
  String get dating_pausedLine => 'Les Rencontres sont en pause. Personne de nouveau ne te voit, et tes conversations restent ouvertes.';

  @override
  String get dating_settingsResume => 'Reprendre les Rencontres';

  @override
  String get dating_settingsLeave => 'Quitter les Rencontres et supprimer mes données';

  @override
  String get dating_leaveTitle => 'Quitter les Rencontres ?';

  @override
  String get dating_leaveNow => 'Supprimés tout de suite : ton profil de Rencontres, tes photos, tes phrases, qui tu aimerais rencontrer, tes réponses sur ton genre et ta foi, tes réglages et tes notes privées.';

  @override
  String get dating_leave30 => 'Conservées 30 jours, puis supprimées : tes conversations, pour que chacun de vous puisse encore signaler un problème.';

  @override
  String get dating_leaveSafety => 'Conservé par sécurité, jusqu\'à 2 ans, seulement si ton compte est restreint ou si tu as bloqué quelqu\'un : un code créé à partir de ton numéro de téléphone, jamais le numéro lui-même.';

  @override
  String get dating_leaveRecord => 'Conservé comme trace : quand tu as accepté les conditions des Rencontres et quand tu les as quittées.';

  @override
  String get dating_leaveKeepList => 'Garder ma liste « Ne jamais me présenter » au cas où je reviendrais. Elle contient des codes, pas des numéros.';

  @override
  String get dating_leaveConfirm => 'Quitter et supprimer';

  @override
  String get dating_leavePause => 'Mettre en pause à la place';

  @override
  String get dating_leftDone => 'Tu as quitté les Rencontres. Tu peux les configurer à nouveau à tout moment.';

  @override
  String get dating_leftSuspended => 'Tu as quitté les Rencontres.';

  @override
  String dating_photoRemoveQ(int n) {
    return 'Retirer la photo $n ?';
  }

  @override
  String get dating_photoRemoveBody => 'Elle est supprimée immédiatement. Une photo que tu ajoutes plus tard est vérifiée à nouveau avant que quiconque la voie.';

  @override
  String get dating_photoKeep => 'La garder';

  @override
  String get dating_verifyStatusLink => 'Voir où en est la vérification';

  @override
  String get dating_sectionPausedVerification => 'Les Rencontres sont en pause jusqu\'à ce que tu vérifies à nouveau que c\'est bien toi.';

  @override
  String get dating_capturePromptCloser => 'Rapproche un peu le téléphone';

  @override
  String get dating_capturePromptHold => 'Ne bouge pas';

  @override
  String get dating_capturePromptDone => 'Terminé';

  @override
  String get dating_capturePracticeTitle => 'Vérification d\'essai';

  @override
  String get dating_capturePracticeBody => 'Ceci est une vérification d\'essai pour des tests. Rien n\'est enregistré. Choisis la réponse que la vérification doit donner.';

  @override
  String get dating_captureCancel => 'Annuler';

  @override
  String get dating_verifyTip1 => 'Place-toi face à une fenêtre ou une lampe, pas dos à elle.';

  @override
  String get dating_verifyTip2 => 'Retire tes lunettes de soleil. Les lunettes de vue vont bien, sans reflet.';

  @override
  String get dating_verifyTip3 => 'Tiens le téléphone à hauteur des yeux.';

  @override
  String get dating_verifyLightWarning => 'Cette vérification fait clignoter des couleurs sur ton écran. Si les lumières clignotantes te gênent, choisis « Vérifier autrement ».';

  @override
  String get dating_verifyConsent => 'J\'accepte qu\'Attune et son partenaire de vérification utilisent mon visage pour vérifier mon âge et faire correspondre mes photos. Rien n\'est conservé après la vérification.';

  @override
  String get dating_verifyStart => 'Lancer la vérification vidéo';

  @override
  String get dating_verifyAnotherWay => 'Vérifier autrement';

  @override
  String get dating_verifyAnotherBody => 'Tu peux vérifier avec ta pièce d\'identité. Ou une personne peut regarder deux photos rapides pour vérifier que c\'est bien toi (cela ne confirme pas ton âge).';

  @override
  String get dating_verifyUseId => 'Vérifier avec ma pièce d\'identité';

  @override
  String get dating_verifyAskPerson => 'Demander à une personne de vérifier';

  @override
  String get dating_verifyResume => 'Reprenons là où tu t\'étais arrêté.';

  @override
  String get dating_verifyVerified => 'Tu es vérifié.';

  @override
  String get dating_verifyRetry => 'Cela n\'a pas fonctionné. Essayons à nouveau.';

  @override
  String get dating_verifyStillNotWorking => 'Cela ne fonctionne toujours pas ? Tu peux vérifier autrement.';

  @override
  String get dating_verifyUnder25 => 'Nous n\'avons pas pu confirmer ton âge à partir de la vidéo. C\'est courant chez les moins de 25 ans. Vérifions plutôt avec ta pièce d\'identité.';

  @override
  String get dating_verifyUncertain => 'La vidéo n\'a pas pu confirmer ton âge cette fois. Vérifions plutôt avec ta pièce d\'identité.';

  @override
  String dating_verifyPhotoMismatch(int n) {
    return 'La photo $n ne ressemble pas à la vidéo. Change cette photo, ou demande à une personne de vérifier.';
  }

  @override
  String get dating_verifyChangePhoto => 'Changer cette photo';

  @override
  String get dating_verifyWhichId => 'Quelle pièce d\'identité as-tu ?';

  @override
  String get dating_verifyIdThanks => 'Merci. La plupart des vérifications se terminent en quelques minutes. Certaines nécessitent une personne, ce qui prend jusqu\'à 24 heures.';

  @override
  String get dating_verifyCheckAgain => 'Vérifier à nouveau';

  @override
  String get dating_verifyDobMismatch => 'La date de naissance sur ta pièce d\'identité ne correspond pas à celle que tu nous as donnée. Une personne vérifiera cela dans les 24 heures.';

  @override
  String get dating_verifyAgeNotConfirmed => 'Nous n\'avons pas pu confirmer ton âge, donc les Rencontres ne sont pas disponibles sur ce compte. Si tu penses que c\'est une erreur, contacte l\'assistance.';

  @override
  String get dating_verifyFarBelow => 'Nous devons vérifier quelques éléments sur ton compte. Contacte l\'assistance si tu as des questions.';

  @override
  String get dating_verifyWaiting => 'Une personne vérifie. Cela prend généralement moins d\'une journée. Nous afficherons le résultat ici.';

  @override
  String get dating_verifyNetwork => 'Cela n\'a pas abouti. Réessaie.';

  @override
  String get dating_verifyTryAgain => 'Réessayer';

  @override
  String get dating_verifyUnavailable => 'La vérification n\'est pas disponible pour le moment. Réessaie plus tard.';

  @override
  String get dating_verifyPhotosFirst => 'Ajoute d\'abord deux photos, puis vérifie que c\'est bien toi.';

  @override
  String get dating_humanTitle => 'Prends deux photos rapides';

  @override
  String get dating_humanBody => 'Prends chaque photo avec ton appareil photo. Une personne vérifie que les photos sont bien de toi, et les photos sont supprimées après la vérification.';

  @override
  String dating_humanTake(int n) {
    return 'Prendre la photo $n';
  }

  @override
  String dating_humanPhotoLabel(int n, String state) {
    return 'Photo $n sur 2, $state';
  }

  @override
  String get dating_humanDone => 'Terminé';

  @override
  String get dating_humanToDo => 'pas encore prise';

  @override
  String get dating_humanSend => 'Envoyer pour vérification';

  @override
  String get dating_humanPhotoFailed => 'Cette photo n\'a pas abouti. Reprends-la.';

  @override
  String get dating_gestureThreeFingers => 'Lève trois doigts à côté de ton visage';

  @override
  String get dating_gestureLeftEar => 'Touche ton oreille gauche';

  @override
  String get dating_gestureThumbsUp => 'Fais un pouce levé';

  @override
  String get dating_id_ghana_card => 'Ghana Card';

  @override
  String get dating_id_passport => 'Passeport';

  @override
  String get dating_id_uk_driving_licence => 'Permis de conduire britannique avec photo';

  @override
  String get dating_verifyRateLimited => 'Tu as lancé beaucoup de vérifications. Réessaie plus tard.';

  @override
  String get dating_verifyStillChecking => 'Nous vérifions encore ta vidéo. Vérifie à nouveau dans un instant.';

  @override
  String get dating_verifyAskedForId => 'Une personne a demandé à voir ta pièce d\'identité. Vérifie maintenant avec ta pièce d\'identité.';

  @override
  String get dating_verifyFixDob => 'Changer ma date de naissance';

  @override
  String get dating_verifyOpenPhotos => 'Aller à mes photos';

  @override
  String get dating_sectionVerifyingNeutral => 'Nous vérifions que c\'est bien toi. Cela prend généralement moins d\'une journée.';

  @override
  String get dating_verifyAgeConfirmed => 'Ton âge est confirmé. Nous vérifions maintenant que c\'est bien toi : par une courte vidéo, ou une personne peut regarder deux photos rapides.';

  @override
  String get dating_verifyConsentAgain => 'Coche la case pour accepter la vérification, puis recommence.';

  @override
  String get dating_verifyLightWarningPerson => 'Cette vérification fait clignoter des couleurs sur ton écran. Si les lumières clignotantes te gênent, demande plutôt à une personne de vérifier.';

  @override
  String get dating_reverifyBody => 'Content de te revoir. Avant d\'afficher les Rencontres sur ce téléphone, fais une courte vérification vidéo. C\'est ce qui garde tes conversations à toi.';

  @override
  String get dating_reverifyRestart => 'Tu as commencé à configurer les Rencontres sur un autre téléphone. Pour garder tes réponses privées, recommence ici.';

  @override
  String get dating_startAgain => 'Recommencer';

  @override
  String get dating_reverifyRestartKeeps => 'Ta liste « Ne jamais me présenter » est conservée. Tu peux la supprimer depuis « Quitter les Rencontres et supprimer mes données ».';

  @override
  String get dating_reverifyRestartWhy => 'Cela peut aussi arriver sur le même téléphone après un problème avec le téléphone ou l\'application.';

  @override
  String get dating_deviceUnavailable => 'Nous ne pouvons pas vérifier ce téléphone pour le moment. Ferme Attune et rouvre-le. Si cela continue, contacte l\'assistance.';

  @override
  String get dating_reverifyPhotosElsewhere => 'Cette vérification demande deux photos approuvées. Tu peux changer tes photos sur un téléphone où tu utilises déjà les Rencontres, ou quitter les Rencontres et supprimer tes données.';

  @override
  String dating_neverIntroduceKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes d\'avant restent protégées. Pour les retirer, quitte les Rencontres et supprime tes données.',
      one: '1 personne d\'avant reste protégée. Pour retirer cette protection, quitte les Rencontres et supprime tes données.',
    );
    return '$_temp0';
  }

  @override
  String get dating_verifyResultPending => 'Nous vérifions encore. Vérifie à nouveau dans un instant.';

  @override
  String get dating_humanCameraDenied => 'Attune a besoin de ton appareil photo pour ces photos. Appuie sur Prendre une photo et choisis Autoriser, ou autorise l\'appareil photo dans les Réglages de ton téléphone.';

  @override
  String get dating_humanCameraBlocked => 'Attune ne peut pas utiliser ton appareil photo pour le moment. Pour prendre ces photos, autorise l\'appareil photo pour Attune dans les Réglages de ton téléphone.';

  @override
  String get dating_openSettings => 'Ouvrir les Réglages';

  @override
  String get dating_verifySessionElsewhere => 'Une vérification est déjà ouverte sur un autre téléphone. Termine-la là-bas, ou réessaie plus tard.';

  @override
  String get dating_cardWhyTitle => 'Pourquoi on vous a présentés';

  @override
  String get dating_cardChemistry => 'Attune ne peut pas prédire l\'alchimie ; c\'est en vous rencontrant que vous le saurez.';

  @override
  String get dating_reasonMarriageSoon => 'Vous avez tous les deux dit le mariage, dans un an ou deux.';

  @override
  String get dating_reasonMarriageFew => 'Vous avez tous les deux dit le mariage, dans quelques années.';

  @override
  String get dating_reasonMarriageNone => 'Vous avez tous les deux dit le mariage, sans délai précis.';

  @override
  String get dating_reasonSameMarriage => 'Vous cherchez tous les deux le mariage.';

  @override
  String get dating_reasonSameCommitted => 'Vous cherchez tous les deux une relation sérieuse.';

  @override
  String get dating_reasonSameCompanionship => 'Vous cherchez tous les deux de la compagnie, à un rythme confortable.';

  @override
  String get dating_reasonSameNotSure => 'Vous êtes tous les deux encore en train de découvrir ce que vous cherchez.';

  @override
  String get dating_reasonCompatible => 'Vous voulez tous les deux quelque chose de sérieux.';

  @override
  String get dating_reasonChildrenYes => 'Vous voulez tous les deux des enfants.';

  @override
  String get dating_reasonChildrenNo => 'Ni l\'un ni l\'autre ne veut d\'enfants.';

  @override
  String get dating_reasonChildrenHave => 'Vous avez tous les deux des enfants.';

  @override
  String dating_reasonSameFaith(String faith) {
    return 'Vous partagez la même foi : $faith.';
  }

  @override
  String get dating_reasonFaithMatters => 'La foi compte beaucoup pour vous deux.';

  @override
  String get dating_reasonFamilyEarly => 'Vous voulez tous les deux que la famille soit impliquée tôt.';

  @override
  String get dating_reasonFamilyWhenSerious => 'Vous voulez tous les deux que la famille soit impliquée une fois que c\'est sérieux.';

  @override
  String get dating_reasonFamilyOwn => 'Vous prendriez tous les deux la décision vous-mêmes d\'abord.';

  @override
  String dating_reasonSamePlace(String place) {
    return 'Vous êtes tous les deux à $place.';
  }

  @override
  String get dating_reasonAcrossBorders => 'Vous êtes tous les deux ouverts à rencontrer quelqu\'un d\'un autre pays.';

  @override
  String get dating_todayTitle => 'Aujourd\'hui';

  @override
  String dating_todayBeforeDrop(String time) {
    return 'Tes présentations arrivent à $time.';
  }

  @override
  String dating_todayEmpty(String region) {
    return 'Pas de bonne correspondance aujourd\'hui. Attune est encore petit à $region. Nous te présenterons quelqu\'un quand il y aura une bonne correspondance.';
  }

  @override
  String get dating_todayEmptyNoRegion => 'Pas de bonne correspondance aujourd\'hui. Nous te présenterons quelqu\'un quand il y aura une bonne correspondance.';

  @override
  String get dating_todayQueueFull => 'Tu as des présentations en attente. De nouvelles arrivent après que tu as regardé celles-ci.';

  @override
  String get dating_todayPausedChats => 'Tu as 3 conversations en cours. Les nouvelles présentations reprennent quand l\'une se termine ou que tu rencontres quelqu\'un.';

  @override
  String get dating_todayWaiting => 'Toujours en attente de toi';

  @override
  String get dating_todayWiden => 'Élargir mes rencontres';

  @override
  String dating_widenAges(int min, int max) {
    return 'Âges : $min–$max';
  }

  @override
  String dating_widenHowFar(String scope) {
    return 'Jusqu\'où : $scope';
  }

  @override
  String get dating_widenCountry => 'Partout dans mon pays';

  @override
  String get dating_cardInterested => 'Intéressé';

  @override
  String get dating_cardNotForMe => 'Pas pour moi';

  @override
  String dating_cardNoted(String name) {
    return 'C\'est noté. Si $name est aussi intéressé, vous le verrez tous les deux ici.';
  }

  @override
  String get dating_cardNotForMeDone => 'Pas pour moi.';

  @override
  String get dating_cardGone => 'Ce n\'est plus disponible.';

  @override
  String get dating_familyQuestion => 'Encore une question, si tu veux : à quel point voudrais-tu que ta famille soit impliquée ?';

  @override
  String get dating_familyEarly => 'Impliquée tôt';

  @override
  String get dating_familyWhenSerious => 'Impliquée une fois que c\'est sérieux';

  @override
  String get dating_familyOwn => 'Notre décision d\'abord';

  @override
  String get dating_familySkip => 'Passer';

  @override
  String dating_quietNote(String region) {
    return 'C\'est calme à $region en ce moment. Élargir tes âges ou ta zone peut aider, ou tu peux mettre en pause et revenir plus tard.';
  }

  @override
  String dating_momentTitle(String name) {
    return 'Toi et $name, vous êtes tous les deux intéressés.';
  }

  @override
  String get dating_momentBody => 'Rien ne presse. Dis bonjour quand tu es prêt.';

  @override
  String get dating_momentSayHello => 'Dire bonjour';

  @override
  String get dating_momentLater => 'Plus tard';

  @override
  String get dating_sectionOpenToday => 'Ouvrir Aujourd\'hui';

  @override
  String get dating_quietNoteNoRegion => 'C\'est calme en ce moment. Élargir tes âges ou ta zone peut aider, ou tu peux mettre en pause et revenir plus tard.';

  @override
  String get dating_todayLaterNoTime => 'Tes prochaines présentations arrivent à l\'heure que tu as choisie.';

  @override
  String get dating_todayNothingNew => 'Rien de nouveau pour le moment.';

  @override
  String get dating_cardNotedNoName => 'C\'est noté. Si c\'est réciproque, vous le verrez tous les deux ici.';

  @override
  String get dating_momentTitleNoName => 'Vous êtes tous les deux intéressés.';

  @override
  String get dating_cardMore => 'Plus';

  @override
  String dating_cardMoreLabel(String name) {
    return 'Plus d\'options pour $name';
  }

  @override
  String get dating_cardBlock => 'Bloquer';

  @override
  String dating_blockRow(String name) {
    return 'Bloquer $name';
  }

  @override
  String dating_blockTitle(String name) {
    return 'Bloquer $name ?';
  }

  @override
  String dating_blockBody(String name) {
    return '$name n\'en sera pas informé. Tu ne te verras plus présenter cette personne, même si $name crée un nouveau compte avec le même numéro.';
  }

  @override
  String get dating_blockCancel => 'Annuler';

  @override
  String dating_blockDone(String name) {
    return 'Tu as bloqué $name. $name n\'en sera pas informé, et tu ne te verras plus présenter cette personne.';
  }

  @override
  String get dating_cardMoreNoName => 'Plus d\'options';

  @override
  String get dating_blockRowNoName => 'Bloquer cette personne';

  @override
  String get dating_blockTitleNoName => 'Bloquer cette personne ?';

  @override
  String get dating_blockBodyNoName => 'Cette personne n\'en sera pas informée. Tu ne te la verras plus présenter, même si elle crée un nouveau compte avec le même numéro.';

  @override
  String get dating_blockDoneNoName => 'Tu as bloqué cette personne. Elle n\'en sera pas informée, et tu ne te la verras plus présenter.';

  @override
  String get dating_neverTitle => 'Ne jamais me présenter ces numéros';

  @override
  String get dating_neverBody => 'Ajoute un numéro de téléphone et Attune ne te présentera jamais la personne qui l\'utilise, maintenant ou plus tard. Elle n\'en est jamais informée.';

  @override
  String get dating_neverCode => 'Nous conservons un code créé à partir du numéro, pas le numéro lui-même.';

  @override
  String get dating_neverNumber => 'Numéro de téléphone';

  @override
  String dating_neverCountryCode(String code) {
    return 'Indicatif du pays $code';
  }

  @override
  String get dating_neverLabel => 'Un nom que toi seul verras (facultatif)';

  @override
  String get dating_neverAdd => 'Ajouter';

  @override
  String get dating_neverAdded => 'Ajouté.';

  @override
  String dating_neverRow(String label, String digits) {
    return '$label · se terminant par $digits';
  }

  @override
  String dating_neverRowNoLabel(String digits) {
    return 'Se terminant par $digits';
  }

  @override
  String get dating_neverRemove => 'Retirer';

  @override
  String dating_neverRemoveLabel(String row) {
    return 'Retirer $row';
  }

  @override
  String get dating_neverCheckNumber => 'Vérifie le numéro et réessaie.';

  @override
  String get dating_neverCheckLabel => 'Utilise jusqu\'à 20 lettres, sans chiffres.';

  @override
  String get dating_neverLimit => 'Tu peux ajouter jusqu\'à 50 numéros.';

  @override
  String dating_neverRowSpoken(String label, String digits) {
    return '$label, se terminant par $digits';
  }

  @override
  String get dating_neverRemoveTitle => 'Retirer ce numéro ?';

  @override
  String get dating_neverRemoveBody => 'Cette personne pourrait de nouveau t\'être présentée.';

  @override
  String get dating_neverKeep => 'Garder';

  @override
  String get dating_neverNotNow => 'Les numéros ne peuvent pas être ajoutés pour le moment.';

  @override
  String get dating_neverCountryTitle => 'Indicatif du pays';

  @override
  String get dating_neverCountrySearch => 'Rechercher par pays ou indicatif';

  @override
  String get dating_neverCountryNone => 'Aucun pays trouvé.';

  @override
  String get dating_abroadTitle => 'Autres pays';

  @override
  String get dating_abroadCard => 'Les arnaques commencent souvent avec quelqu\'un à l\'étranger : un soldat, un travailleur sur une plateforme pétrolière, un « mentor » en cryptomonnaie. N\'envoie jamais d\'argent à quelqu\'un que tu n\'as pas rencontré. Les présentations entre pays ne se font qu\'avec des personnes vérifiées dont le compte a au moins 14 jours.';

  @override
  String dating_abroadTurnOn(String country) {
    return 'Activer pour $country';
  }

  @override
  String get dating_abroadNotNow => 'Pas maintenant';

  @override
  String get dating_abroadNone => 'Aucun autre pays n\'est encore ouvert pour toi.';

  @override
  String get dating_abroadAllOff => 'Désactiver tous les autres pays';

  @override
  String get dating_abroadAllOffTitle => 'Désactiver tous les autres pays ?';

  @override
  String get dating_abroadAllOffBody => 'Tu ne te verras présenter que des personnes de ton propre pays. Pour réactiver un pays, utilise un téléphone de confiance pour les Rencontres.';

  @override
  String get dating_abroadAllOffKeep => 'Garder';

  @override
  String get dating_abroadAllOffConfirm => 'Désactiver';

  @override
  String get dating_abroadAllOffDone => 'C\'est fait. Les présentations restent dans ton propre pays.';

  @override
  String dating_neverRemoveTitleNamed(String label, String digits) {
    return 'Retirer $label, se terminant par $digits ?';
  }

  @override
  String dating_neverRemoveTitleNoName(String digits) {
    return 'Retirer le numéro se terminant par $digits ?';
  }

  @override
  String get dating_abroadAllOffBodyNotYet => 'Tu ne te verras présenter que des personnes de ton propre pays. Tu pourras réactiver un pays une fois que tu seras vérifié et que ton compte aura 14 jours.';

  @override
  String get dating_chatsTitle => 'Conversations';

  @override
  String get dating_chatsEmpty => 'Quand toi et une autre personne êtes tous les deux intéressés, votre conversation apparaît ici.';

  @override
  String get dating_chatsEnded => 'Terminées ces 30 derniers jours';

  @override
  String get dating_chatsNoMessage => 'Pas encore de messages.';

  @override
  String dating_chatsYouSaid(String text) {
    return 'Toi : $text';
  }

  @override
  String get dating_chatsNew => 'nouveau message';

  @override
  String dating_chatTitle(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_chatTitleNoName => 'Ton match';

  @override
  String get dating_chatSafety => 'Sécurité';

  @override
  String get dating_chatSafetyLabel => 'Options de sécurité pour cette conversation';

  @override
  String get dating_chatSafetyUnmatch => 'Annuler le match';

  @override
  String get dating_chatSafetyResources => 'Ressources de sécurité';

  @override
  String get dating_chatComposerHint => 'Écris un message';

  @override
  String get dating_chatSend => 'Envoyer';

  @override
  String get dating_chatSending => 'Envoi…';

  @override
  String get dating_chatNotSent => 'Non envoyé. Appuie pour réessayer.';

  @override
  String get dating_chatOffline => 'Tu es hors ligne. Ton message est toujours là ; envoie-le quand tu seras de retour en ligne.';

  @override
  String get dating_chatYou => 'Toi';

  @override
  String get dating_chatThem => 'Ton match';

  @override
  String get dating_chatMaskedLabel => 'coordonnée masquée';

  @override
  String get dating_chatMaskedTitle => 'Masqué pour le moment';

  @override
  String get dating_chatMaskedExplain => 'Masqué jusqu\'à ce que vous appuyiez tous les deux sur Échanger les coordonnées. Cela garde ton numéro privé pendant que vous faites connaissance.';

  @override
  String get dating_chatOk => 'OK';

  @override
  String get dating_chatLoadOlder => 'Afficher les messages précédents';

  @override
  String get dating_chatEnded => 'Cette conversation est terminée.';

  @override
  String get dating_chatRestricted => 'Tu ne peux pas envoyer de messages pour le moment.';

  @override
  String get dating_chatSwap => 'Échanger les coordonnées';

  @override
  String dating_chatSwapFrom(String when) {
    return 'Échanger les coordonnées (à partir du $when)';
  }

  @override
  String get dating_chatSwapSheetBody => 'Quand vous appuyez tous les deux sur Échanger, les numéros de téléphone, les e-mails et les noms d\'utilisateur de cette discussion ne sont plus masqués. Vous ne pouvez pas revenir en arrière une fois que vous avez tous les deux échangé.';

  @override
  String get dating_chatSwapCard => 'Sur WhatsApp, Attune ne peut pas aider dans la discussion. La sextorsion commence souvent par un appel vidéo.';

  @override
  String get dating_chatSwapConfirm => 'Échanger';

  @override
  String get dating_chatSwapNotYet => 'Pas encore';

  @override
  String dating_chatSwapOffered(String name) {
    return 'Tu as proposé d\'échanger. $name ne l\'a pas encore fait.';
  }

  @override
  String get dating_chatSwapOfferedNoName => 'Tu as proposé d\'échanger. Ton match ne l\'a pas encore fait.';

  @override
  String get dating_chatSwapCancel => 'Annuler';

  @override
  String dating_chatSwapTheirs(String name) {
    return '$name a proposé d\'échanger les coordonnées.';
  }

  @override
  String get dating_chatSwapTheirsNoName => 'Ton match a proposé d\'échanger les coordonnées.';

  @override
  String get dating_chatSwapDone => 'Les coordonnées sont visibles maintenant.';

  @override
  String dating_unmatchTitle(String name) {
    return 'Annuler le match avec $name ?';
  }

  @override
  String dating_unmatchBody(String name) {
    return 'Tu ne te verras plus présenter cette personne. $name verra que la conversation est terminée.';
  }

  @override
  String get dating_unmatchTitleNoName => 'Annuler le match avec cette personne ?';

  @override
  String get dating_unmatchBodyNoName => 'Tu ne te verras plus présenter cette personne. Elle verra que la conversation est terminée.';

  @override
  String get dating_unmatchConfirm => 'Annuler le match';

  @override
  String get dating_chatPaused => 'Les messages sont en pause pour le moment. Réessaie plus tard.';

  @override
  String get dating_chatNotSentFinal => 'Non envoyé.';

  @override
  String dating_chatCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get dating_chatTooLong => 'Ce message dépasse 1 000 caractères. Raccourcis-le pour l\'envoyer.';

  @override
  String dating_safetySexualPressure(String name) {
    return 'Des messages comme celui-ci peuvent donner l\'impression d\'une pression. Tu n\'as pas à répondre. Tu peux bloquer ou signaler $name à tout moment.';
  }

  @override
  String dating_safetyHarassment(String name) {
    return 'Personne ne devrait te parler ainsi. Tu peux bloquer ou signaler $name.';
  }

  @override
  String get dating_safetyContactMigration => 'Il est plus sûr de continuer à discuter ici jusqu\'à ce que vous vous soyez rencontrés. Ton numéro reste masqué jusqu\'à ce que vous appuyiez tous les deux sur Échanger les coordonnées.';

  @override
  String get dating_safetyMeetPrivate => 'Pour une première rencontre, choisis un lieu public et rends-toi sur place et reviens par tes propres moyens. Une personne qui te convient comprendra.';

  @override
  String dating_safetyThreat(String number) {
    return 'Si quelqu\'un te menace, ta sécurité passe en premier. Garde les messages et signale-le ici. Si tu es en danger maintenant, appelle le $number.';
  }

  @override
  String get dating_safetyThreatNoNumber => 'Si quelqu\'un te menace, ta sécurité passe en premier. Garde les messages et signale-le ici. Si tu es en danger maintenant, appelle le numéro d\'urgence de ton pays.';

  @override
  String get dating_safetyFinancial => 'Demander de l\'argent tôt est le schéma d\'arnaque le plus courant. Tu ne dois d\'argent à personne, ni crédit téléphonique ni mobile money, pour rencontrer quelqu\'un. N\'envoie jamais d\'argent à quelqu\'un que tu n\'as pas rencontré.';

  @override
  String dating_safetySextortion(String resource) {
    return 'Si quelqu\'un menace de partager des photos ou des vidéos de toi : ne paie pas, garde les messages et signale-le ici. Tu peux aussi contacter $resource. Ce n\'est pas ta faute.';
  }

  @override
  String get dating_safetySextortionNoResource => 'Si quelqu\'un menace de partager des photos ou des vidéos de toi : ne paie pas, garde les messages et signale-le ici. Dans « Ressources de sécurité », tu trouveras des personnes qui peuvent t\'aider. Ce n\'est pas ta faute.';

  @override
  String get dating_safetyChildAccess => 'Des questions sur les enfants de quelqu\'un aussi tôt peuvent être un signal d\'alerte. Tu n\'as rien à partager sur tes enfants.';

  @override
  String get dating_safetyDismiss => 'Ignorer';

  @override
  String get dating_cardThisPerson => 'cette personne';

  @override
  String get dating_guidedTitle => 'Commencer par une question ?';

  @override
  String get dating_guidedAnswer => 'Répondre';

  @override
  String get dating_guidedSkip => 'Passer celle-ci';

  @override
  String dating_guidedWaiting(String name) {
    return '$name verra ta réponse quand $name aura aussi répondu.';
  }

  @override
  String dating_guidedTip(String name) {
    return 'Astuce : pose une question de suivi sur quelque chose que $name a dit.';
  }

  @override
  String get dating_guided_good_saturday => 'À quoi ressemble un bon samedi pour toi ?';

  @override
  String get dating_guided_food_every_week => 'Quel plat pourrais-tu manger chaque semaine ?';

  @override
  String get dating_guided_looking_forward => 'Qu\'est-ce que tu attends avec impatience ce mois-ci ?';

  @override
  String get dating_guided_proud_of => 'De quoi es-tu fier(ère) sans qu\'on t\'en parle d\'habitude ?';

  @override
  String get dating_guided_laugh_with => 'Avec qui ris-tu le plus ?';

  @override
  String get dating_guided_where_you_grew_up => 'Qu\'as-tu appris de l\'endroit où tu as grandi ?';

  @override
  String get dating_guided_good_relationship => 'À quoi ressemble une bonne relation pour toi, au quotidien ?';

  @override
  String get dating_guided_time_with_family => 'Comment aimes-tu passer du temps en famille ?';

  @override
  String get dating_guided_before_first_meeting => 'Que voudrais-tu que quelqu\'un sache avant une première rencontre ?';

  @override
  String get dating_timeboxDay7 => 'Prévoir une première rencontre ?';

  @override
  String get dating_timeboxNotYet => 'Pas encore';

  @override
  String get dating_timeboxDay21 => 'Continuer à discuter, ou clore avec bienveillance ?';

  @override
  String get dating_timeboxKeep => 'Continuer à discuter';

  @override
  String get dating_closeKindly => 'Clore avec bienveillance';

  @override
  String get dating_closeKindlyTitle => 'Envoyer ceci et terminer la conversation ?';

  @override
  String get dating_closeKindlyMessage => 'Merci d\'avoir discuté avec moi. Je ne pense pas que nous soyons faits l\'un pour l\'autre, et je te souhaite le meilleur.';

  @override
  String get dating_closeKindlySend => 'Envoyer et terminer';

  @override
  String get dating_weMet => 'Nous nous sommes rencontrés';

  @override
  String get dating_weMetNoted => 'C\'est noté : vous vous êtes rencontrés.';

  @override
  String get dating_guidedWaitingNoName => 'Ta réponse s\'affichera quand vous aurez tous les deux répondu.';

  @override
  String get dating_planTitle => 'Prévoir une rencontre';

  @override
  String get dating_planCheck1 => 'Retrouve-vous dans un lieu public que vous connaissez tous les deux.';

  @override
  String get dating_planCheck2 => 'Rends-toi sur place et reviens par tes propres moyens.';

  @override
  String get dating_planCheck3 => 'Dis à une personne de confiance où tu seras.';

  @override
  String get dating_planCheck4 => 'Continue à discuter ici jusqu\'à ce que tu sois sûr(e).';

  @override
  String get dating_planCheck5 => 'N\'envoie jamais d\'argent à quelqu\'un que tu n\'as pas rencontré.';

  @override
  String get dating_planWhen => 'Quand ?';

  @override
  String get dating_planPickWhen => 'Choisir une date et une heure';

  @override
  String get dating_planWhere => 'Où ?';

  @override
  String get dating_planWhereHint => 'Un lieu public que vous connaissez tous les deux';

  @override
  String get dating_planShare => 'Partager mon plan';

  @override
  String get dating_planSms => 'Envoyer par SMS';

  @override
  String dating_planShareText(String date, String time, String place, String checkin) {
    return 'Je rencontre une personne d\'Attune le $date à $time à $place. Je donnerai de mes nouvelles avant $checkin.';
  }

  @override
  String get dating_planCheckOnMe => 'Prendre de mes nouvelles';

  @override
  String dating_planCheckinSet(String day, String time) {
    return 'Attune prendra de tes nouvelles le $day à $time.';
  }

  @override
  String get dating_planCheckinNoPush => 'Attune ne peut pas envoyer de notifications à ce téléphone, donc la prise de nouvelles ne t\'atteindra pas ici. Utilise Partager mon plan pour prévenir une personne de confiance.';

  @override
  String get dating_planCheckOnMeOffline => 'Prendre de mes nouvelles a besoin d\'une connexion.';

  @override
  String get dating_planCheckinUnknown => 'Attune n\'a pas pu vérifier si une prise de nouvelles est programmée. Tu peux quand même en annuler une.';

  @override
  String get dating_planCheckinCancel => 'Annuler la prise de nouvelles';

  @override
  String get dating_planCheckinInvalid => 'Choisis une heure de rencontre qui est encore à venir, dans la semaine qui vient.';

  @override
  String get dating_checkinTitle => 'Comment ça s\'est passé ?';

  @override
  String get dating_checkinOk => 'Je vais bien';

  @override
  String get dating_checkinHelp => 'Obtenir de l\'aide';

  @override
  String get dating_checkinNotNow => 'Pas maintenant';

  @override
  String get dating_checkinHelpTitle => 'Afficher les numéros d\'urgence ?';

  @override
  String get dating_checkinHelpShow => 'Afficher';

  @override
  String get dating_checkinMessageSomeone => 'Écrire à une personne de confiance';

  @override
  String dating_checkinHelpText(String place) {
    return 'J\'ai besoin d\'aide. Je suis à $place. Appelle-moi s\'il te plaît.';
  }

  @override
  String get dating_checkinHelpTextNoPlace => 'J\'ai besoin d\'aide. Appelle-moi s\'il te plaît.';

  @override
  String get dating_guidedAnswerHint => 'Écris ta réponse';

  @override
  String dating_reportTitle(String name) {
    return 'Signaler $name';
  }

  @override
  String get dating_reportTitleNoName => 'Signaler cette personne';

  @override
  String get dating_report => 'Signaler';

  @override
  String get dating_reportWhat => 'Que s\'est-il passé ?';

  @override
  String get dating_reportUnderage => 'Cette personne a peut-être moins de 18 ans';

  @override
  String get dating_reportCsam => 'Contenu sexuel impliquant un enfant';

  @override
  String get dating_reportChildSafety => 'A posé des questions sur des enfants ou demandé à y avoir accès';

  @override
  String get dating_reportThreatToLife => 'A menacé de tuer ou de blesser gravement quelqu\'un';

  @override
  String get dating_reportSextortion => 'Menace de partager des images de moi';

  @override
  String get dating_reportMoney => 'M\'a demandé de l\'argent';

  @override
  String get dating_reportThreats => 'M\'a menacé(e)';

  @override
  String get dating_reportEntrapment => 'Je pense que c\'est un faux profil créé pour piéger des gens';

  @override
  String get dating_reportHarassment => 'Me harcèle';

  @override
  String get dating_reportExplicit => 'M\'a envoyé des messages sexuels que je ne voulais pas';

  @override
  String get dating_reportImpersonation => 'Utilise les photos ou l\'identité de quelqu\'un d\'autre';

  @override
  String get dating_reportMarried => 'Marié(e) ou en couple';

  @override
  String get dating_reportSpam => 'Spam ou vente de quelque chose';

  @override
  String get dating_reportOther => 'Autre chose';

  @override
  String get dating_reportMore => 'Dis-nous-en plus (facultatif)';

  @override
  String dating_reportBlock(String name) {
    return 'Bloquer aussi $name';
  }

  @override
  String get dating_reportBlockNoName => 'Bloquer aussi cette personne';

  @override
  String get dating_reportSend => 'Envoyer le signalement';

  @override
  String get dating_reportOffline => 'Tu es hors ligne. Ton signalement a besoin d\'une connexion ; rien n\'a été envoyé.';

  @override
  String get dating_reportSentTitle => 'Merci de nous l\'avoir dit';

  @override
  String dating_reportSent(String within, String number) {
    return 'Une personne examine chaque signalement, et notre objectif est d\'examiner ce type de signalement dans un délai de $within. Si tu es en danger maintenant, appelle le $number.';
  }

  @override
  String dating_reportSentNoNumber(String within) {
    return 'Une personne examine chaque signalement, et notre objectif est d\'examiner ce type de signalement dans un délai de $within. Si tu es en danger maintenant, appelle le numéro d\'urgence de ton pays.';
  }

  @override
  String dating_reportSentTesting(String number) {
    return 'En phase de test, les signalements vont dans la file d\'examen de test. Si tu es en danger maintenant, appelle le $number.';
  }

  @override
  String get dating_reportSentTestingNoNumber => 'En phase de test, les signalements vont dans la file d\'examen de test. Si tu es en danger maintenant, appelle le numéro d\'urgence de ton pays.';

  @override
  String dating_reportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '1 heure',
    );
    return '$_temp0';
  }

  @override
  String dating_reportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get dating_reportScam => 'Tu as bien fait. Les escrocs sont habiles ; ce n\'est pas de ta faute.';

  @override
  String get dating_endedReportLine => 'Tu peux encore signaler un problème pendant 30 jours.';

  @override
  String dating_reportNotBlocked(String name) {
    return 'Ton signalement a été envoyé, mais le blocage de $name n\'a pas abouti. Tu pourras réessayer plus tard.';
  }

  @override
  String get dating_reportNotBlockedNoName => 'Ton signalement a été envoyé, mais le blocage de cette personne n\'a pas abouti. Tu pourras réessayer plus tard.';

  @override
  String dating_reportSentNoTime(String number) {
    return 'Ton signalement est dans la file d\'examen. Si tu es en danger maintenant, appelle le $number.';
  }

  @override
  String get dating_reportSentNoTimeNoNumber => 'Ton signalement est dans la file d\'examen. Si tu es en danger maintenant, appelle le numéro d\'urgence de ton pays.';

  @override
  String dating_reportNotBlockedEnded(String name) {
    return 'Ton signalement a été envoyé, mais le blocage de $name n\'a pas abouti.';
  }

  @override
  String get dating_reportNotBlockedEndedNoName => 'Ton signalement a été envoyé, mais le blocage de cette personne n\'a pas abouti.';

  @override
  String dating_reportDanger(String number) {
    return 'Si tu es en danger maintenant, appelle le $number.';
  }

  @override
  String get dating_reportDangerNoNumber => 'Si tu es en danger maintenant, appelle le numéro d\'urgence de ton pays.';

  @override
  String get dating_restrictedSeeWhy => 'Voir pourquoi';

  @override
  String get dating_restrictedLoading => 'Vérification de ton compte de Rencontres.';

  @override
  String get dating_restrictedNone => 'Rien ne restreint ton compte de Rencontres.';

  @override
  String dating_restrictedAbout(String label) {
    return 'Concerne : $label';
  }

  @override
  String dating_restrictedReason(String label) {
    return 'Raison : $label.';
  }

  @override
  String get dating_restrictedHold => 'Ton profil de Rencontres est en pause pendant que nous examinons un signalement. Ce n\'est pas encore une décision. Notre objectif est de terminer dans les 24 heures.';

  @override
  String get dating_restrictedVerifyId => 'Vérifier avec une pièce d\'identité';

  @override
  String dating_restrictedUntil(String date) {
    return 'Ton compte de Rencontres est restreint jusqu\'au $date.';
  }

  @override
  String get dating_restrictedMeans => 'Ce que cela signifie : tu ne peux pas être présenté(e) ni envoyer de messages de Rencontres jusqu\'à cette date. Le reste d\'Attune fonctionne comme d\'habitude.';

  @override
  String get dating_restrictedClosed => 'Ton compte de Rencontres a été fermé.';

  @override
  String get dating_appeal => 'Faire appel';

  @override
  String get dating_appealHint => 'Dis-nous ce qui s\'est passé';

  @override
  String get dating_appealSend => 'Envoyer l\'appel';

  @override
  String get dating_appealSent => 'Appel envoyé. Une personne différente de celle qui a pris la première décision l\'examinera dans les 7 jours.';

  @override
  String get dating_appealAccepted => 'Ton appel a été accepté. Les Rencontres sont de nouveau ouvertes.';

  @override
  String get dating_appealRejected => 'Nous avons réexaminé le dossier et la décision est maintenue.';

  @override
  String get dating_reasonUnderage => 'Doutes sur l\'âge';

  @override
  String get dating_reasonCsam => 'Contenu sexuel impliquant un enfant';

  @override
  String get dating_reasonChildSafety => 'La sécurité des enfants';

  @override
  String get dating_reasonThreatToLife => 'Menace de tuer ou de blesser gravement quelqu\'un';

  @override
  String get dating_reasonSextortion => 'Menace de partager les images de quelqu\'un';

  @override
  String get dating_reasonMoney => 'Demande d\'argent';

  @override
  String get dating_reasonThreats => 'Menaces envers quelqu\'un';

  @override
  String get dating_reasonEntrapment => 'Un profil créé pour piéger des gens';

  @override
  String get dating_reasonHarassment => 'Harcèlement';

  @override
  String get dating_reasonExplicit => 'Messages sexuels non désirés';

  @override
  String get dating_reasonImpersonation => 'Utilisation des photos ou de l\'identité de quelqu\'un d\'autre';

  @override
  String get dating_reasonMarried => 'Être marié(e) ou en couple';

  @override
  String get dating_reasonSpam => 'Spam ou vente';

  @override
  String get dating_reasonOther => 'Non-respect des règles des Rencontres';

  @override
  String get dating_appealOnce => 'Tu peux faire appel une seule fois. Ajoute tout ce que tu souhaites que nous sachions avant de l\'envoyer.';

  @override
  String dating_appealCount(int count, int max) {
    return 'Facultatif. $count sur $max caractères';
  }

  @override
  String get dating_appealAcceptedPaused => 'Ton appel a été accepté. Reprends les Rencontres quand tu es prêt(e).';

  @override
  String dating_restrictedVerifyHelp(String email) {
    return '« Vérifier avec une pièce d\'identité » ouvre un e-mail à notre équipe d\'assistance à $email. Joins une photo d\'une pièce d\'identité officielle qui montre ta date de naissance.';
  }

  @override
  String dating_restrictedNoMail(String email) {
    return 'Aucune application de messagerie ne s\'est ouverte. Tu peux écrire à $email.';
  }

  @override
  String get dating_restrictedHoldPlain => 'Ton profil de Rencontres est en pause pendant que nous examinons quelque chose.';

  @override
  String dating_restrictedIdCode(String code) {
    return 'Inclus ce code dans ton e-mail : $code';
  }

  @override
  String get dating_unlockCaptureLine => 'Arrête d\'enregistrer ou de partager ton écran pour saisir ton PIN.';

  @override
  String get dating_tripAwayTitle => 'Les Rencontres sont masquées pendant ton absence';

  @override
  String dating_tripAwayBody(String country) {
    return 'Pendant que tu es dans ce pays ($country), ta section Rencontres est masquée sur ce téléphone et personne de nouveau ne t\'est présenté. Tes conversations sont en sécurité et reviennent quand tu pars.';
  }

  @override
  String get dating_tripAwayBodyNoPlace => 'Pendant ton absence, ta section Rencontres est masquée sur ce téléphone et personne de nouveau ne t\'est présenté. Tes conversations sont en sécurité et reviennent quand tu pars.';

  @override
  String get dating_tripSameGenderTitle => 'Certaines présentations sont en pause pendant ton absence';

  @override
  String dating_tripSameGenderBody(String country) {
    return 'Pendant que tu es à $country, les présentations entre personnes du même genre sont désactivées pour toi, et celles que tu as sont masquées sur ce téléphone. Elles reviennent quand tu pars.';
  }

  @override
  String get dating_tripSameGenderBodyNoPlace => 'Pendant ton absence, les présentations entre personnes du même genre sont désactivées pour toi, et celles que tu as sont masquées sur ce téléphone. Elles reviennent quand tu pars.';

  @override
  String get dating_tripKeepHidden => 'Le garder masqué';

  @override
  String get dating_tripShowAnyway => 'L\'afficher quand même sur ce téléphone';

  @override
  String get dating_tripPause => 'Mettre les Rencontres en pause';

  @override
  String get dating_tripSetPin => 'Définir un PIN';

  @override
  String get dating_tripMore => 'Ce que cela signifie';

  @override
  String get dating_appealSentTesting => 'Appel envoyé. Une personne différente de celle qui a pris la première décision l\'examinera.';

  @override
  String get appIcon_title => 'Icône de l\'application';

  @override
  String get appIcon_intro => 'Certaines personnes aiment que leurs applications aient un aspect neutre. L\'icône de ton écran d\'accueil change ; Attune fonctionne de la même façon.';

  @override
  String get appIcon_attune => 'Attune';

  @override
  String get appIcon_plain => 'Neutre';

  @override
  String get appIcon_ios => 'Tu verras un message quand l\'icône changera.';

  @override
  String get appIcon_android => 'Ton téléphone peut fermer Attune pendant le changement d\'icône, et l\'icône peut se déplacer ou disparaître de ton écran d\'accueil. Elle reste dans ta liste d\'applications.';

  @override
  String get appIcon_failed => 'Cela n\'a pas changé. Réessaie.';

  @override
  String get appIcon_unsupported => 'Ce téléphone ne peut pas changer l\'icône d\'Attune.';

  @override
  String get dating_readyPlainIcon => 'Certaines personnes aiment que leurs applications aient un aspect neutre.';

  @override
  String get dating_readyPlainIconButton => 'Choisir une icône d\'application';

  @override
  String get dating_linkBecome => 'Devenir un couple sur Attune';

  @override
  String get dating_linkAgreeingTitle => 'À quoi nous engageons-nous ?';

  @override
  String get dating_linkAgreeingBody => 'Vos profils de Rencontres se mettent en pause pour vous deux. Vous partagerez un espace privé rien que pour vous deux. Chacun de vous peut y mettre fin à tout moment.';

  @override
  String dating_linkKeep(String name) {
    return 'Garder nos premiers messages dans une carte « Comment on s\'est rencontrés » (seulement si $name est aussi d\'accord)';
  }

  @override
  String dating_linkAsk(String name) {
    return 'Demander à $name';
  }

  @override
  String get dating_linkNotNow => 'Pas maintenant';

  @override
  String dating_linkAskedYou(String name) {
    return '$name aimerait que vous deveniez un couple sur Attune.';
  }

  @override
  String get dating_linkSee => 'Voir ce que cela signifie';

  @override
  String get dating_linkYes => 'Oui, allons-y';

  @override
  String get dating_linkNotRightNow => 'Pas maintenant';

  @override
  String dating_linkNotReady(String name) {
    return '$name n\'est pas encore prêt(e).';
  }

  @override
  String get dating_linkDecided => 'Vous avez décidé ensemble.';

  @override
  String get dating_linkDecidedBody => 'Vos profils de Rencontres sont en pause.';

  @override
  String get dating_linkOffline => 'Tu es hors ligne. Rien n\'a encore changé.';

  @override
  String dating_linkAsked(String name) {
    return 'Tu as demandé à $name.';
  }

  @override
  String get dating_linkTakeBack => 'Retirer la demande';

  @override
  String get dating_linkUnavailable => 'Ce n\'est pas possible pour le moment.';

  @override
  String dating_linkMatchedChip(String date) {
    return 'Le jour de votre match : $date';
  }

  @override
  String get dating_linkOfferTitle => 'Supprimer ton profil et tes préférences de Rencontres ?';

  @override
  String get dating_linkOfferBody => 'Tu pourras configurer les Rencontres à nouveau plus tard.';

  @override
  String get dating_linkOfferDelete => 'Supprimer mes données de Rencontres';

  @override
  String get dating_linkOfferKeep => 'Garder pour l\'instant';

  @override
  String get dating_howWeMetRow => 'Comment on s\'est rencontrés';

  @override
  String get dating_howWeMetRowHint => 'Ouvre vos premiers messages';

  @override
  String get dating_howWeMetIntro => 'Vos premiers messages, tels que vous les avez vus tous les deux.';

  @override
  String get dating_howWeMetYou => 'Toi';

  @override
  String get dating_howWeMetThem => 'Ton partenaire';

  @override
  String get todos_title => 'À faire';

  @override
  String get todos_seeAll => 'Tout voir';

  @override
  String get todos_filterMine => 'Les miennes';

  @override
  String get todos_filterCouple => 'Pour nous deux';

  @override
  String get todos_filterOverdue => 'En retard';

  @override
  String get todos_assigneeYou => 'Toi';

  @override
  String get todos_assigneePartner => 'Ton partenaire';

  @override
  String get todos_overdue => 'En retard';

  @override
  String get todos_emptyMine => 'Rien sur ta liste';

  @override
  String get todos_emptyCouple => 'Aucune tâche pour le moment';

  @override
  String get todos_emptyOverdue => 'Rien en retard';

  @override
  String get todos_emptyDetail => 'Ajoute-la dans la catégorie À faire, ou donne un responsable ou une échéance à n\'importe quel élément d\'une liste, et elle s\'affichera ici.';

  @override
  String get todos_loading => 'Chargement des tâches';

  @override
  String get todos_ticked => 'Cochée';

  @override
  String get todos_undo => 'Annuler';

  @override
  String get todos_alreadyDone => 'Déjà faite. Elle est passée à la suite.';

  @override
  String get todos_truncated => 'Affichage des 200 premières.';

  @override
  String todos_notDone(String text) {
    return '$text, pas faite';
  }

  @override
  String get todos_bill => 'Facture';

  @override
  String todos_billSemantics(String text, String date, String plan) {
    return '$text, facture due le $date, dans $plan';
  }

  @override
  String todos_billOverdueSemantics(String text, String date, String plan) {
    return '$text, facture en retard depuis le $date, dans $plan';
  }

  @override
  String get todos_openPlan => 'Ouvrir le plan';

  @override
  String get todos_changeDue => 'Changer l\'échéance';

  @override
  String get todos_noDue => 'Pas d\'échéance';

  @override
  String get todos_assignTo => 'Attribuer à';

  @override
  String get todos_editDetails => 'Modifier les détails';

  @override
  String get todos_assignMe => 'Moi';

  @override
  String get todos_assignNoOne => 'Personne';

  @override
  String get todos_filterDone => 'Faites';

  @override
  String get todos_emptyDone => 'Rien de coché ces 30 derniers jours.';

  @override
  String get todos_doneTruncated => 'Les plus anciennes restent dans leurs plans.';

  @override
  String todos_done(String text) {
    return '$text, faite';
  }

  @override
  String get todos_tickedByYou => 'Cochée par toi';

  @override
  String todos_tickedBy(String name) {
    return 'Cochée par $name';
  }

  @override
  String get todos_tickedByPartner => 'Cochée par ton partenaire';

  @override
  String get todos_unticked => 'Décochée';

  @override
  String get todos_yourTurn => 'À ton tour';

  @override
  String todos_partnerTurn(String name) {
    return 'Au tour de $name';
  }

  @override
  String get todos_filterToday => 'Aujourd\'hui';

  @override
  String get todos_filterUpcoming => 'À venir';

  @override
  String get todos_emptyToday => 'Rien à faire aujourd\'hui';

  @override
  String get todos_emptyUpcoming => 'Rien à venir';

  @override
  String get todos_emptyDatedDetail => 'Donne une échéance à une tâche et elle s\'affichera ici.';

  @override
  String get todos_tomorrow => 'Demain';

  @override
  String get notif_planningSection => 'Planification';

  @override
  String get notif_todoReminders => 'Rappels de tâches';

  @override
  String get notif_todoRemindersSub => 'Un rappel le matin du jour où une tâche est due.';

  @override
  String get notif_goalNudges => 'Coups de pouce pour les objectifs';

  @override
  String get notif_goalNudgesSub => 'Au plus une fois par semaine, quand un objectif prend du retard sur son rythme.';

  @override
  String get dictation_dictate => 'Dicter';

  @override
  String get dictation_stop => 'Arrêter la dictée';

  @override
  String get dictation_listening => 'Écoute en cours';

  @override
  String get dictation_stopped => 'Dictée arrêtée';

  @override
  String get dictation_permissionTitle => 'Parler au lieu d\'écrire';

  @override
  String get dictation_permissionBody => 'Attune transforme ce que tu dis en texte, là où tu écris. Il n\'écoute que tant que le micro est activé, et n\'enregistre ni ne conserve rien de ce que tu dis. C\'est la reconnaissance vocale de ton téléphone qui écoute, sur le téléphone lui-même quand c\'est possible ; sinon, ton téléphone peut utiliser le service vocal d\'Apple ou de Google, comme le fait la dictée du clavier.';

  @override
  String get dictation_permissionContinue => 'Continuer';

  @override
  String get dictation_permissionNotNow => 'Pas maintenant';

  @override
  String get dictation_needsPermission => 'La dictée a besoin du microphone. Appuie à nouveau sur le micro quand tu es prêt.';

  @override
  String get dictation_needsPermissionInSettings => 'La dictée a besoin du microphone et de la reconnaissance vocale. Tu peux les activer dans les Réglages.';

  @override
  String get dictation_openSettings => 'Ouvrir les réglages';

  @override
  String get dictation_unavailable => 'La dictée n\'est pas disponible sur ce téléphone.';

  @override
  String get dictation_noSpeech => 'Je n\'ai pas compris. Réessaie quand tu es prêt.';

  @override
  String get dictation_network => 'La dictée n\'est pas disponible pour le moment. Ton texte est tel que tu l\'as laissé.';

  @override
  String get dictation_busy => 'Le service vocal de ton téléphone est occupé. Réessaie dans un instant.';

  @override
  String get dictation_voiceMessageRecording => 'Termine d\'abord ton message vocal.';

  @override
  String get dictation_full => 'C\'est tout ce qui peut tenir ici.';

  @override
  String get dictation_languageUnavailable => 'La dictée n\'est pas disponible dans cette langue sur ce téléphone.';

  @override
  String get dictation_offlineUnavailable => 'La dictée a besoin de la reconnaissance vocale hors ligne de ton téléphone pour cette langue.';

  @override
  String get planningSetup_title => 'Configure ton journal';

  @override
  String get planningSetup_skip => 'Passer la configuration';

  @override
  String get planningSetup_weddingQuestion => 'Quand est le mariage ?';

  @override
  String get planningSetup_weddingHint => 'Il va dans Événements, avec un compte à rebours jusqu\'au jour J.';

  @override
  String get planningSetup_weddingRow => 'Le jour';

  @override
  String get planningSetup_visitQuestion => 'Quand est ta prochaine visite ?';

  @override
  String get planningSetup_visitHint => 'Elle va dans un plan pour la visite, avec un compte à rebours.';

  @override
  String get planningSetup_visitRow => 'Prochaine visite';

  @override
  String get planningSetup_chooseDate => 'Choisir une date';

  @override
  String get planningSetup_notSure => 'Je ne sais pas encore';

  @override
  String get planningSetup_billsQuestion => 'Quelles factures partagez-vous ?';

  @override
  String get planningSetup_billsHint => 'Le plan des factures de ce mois commence avec celles-ci.';

  @override
  String get planningSetup_billRent => 'Loyer';

  @override
  String get planningSetup_billElectricity => 'Électricité';

  @override
  String get planningSetup_billWater => 'Eau';

  @override
  String get planningSetup_billInternet => 'Internet';

  @override
  String get planningSetup_billTv => 'Télévision';

  @override
  String get planningSetup_billOther => 'Autre chose';

  @override
  String get planningSetup_ideasQuestion => 'Qu\'aimes-tu faire pour un rendez-vous ?';

  @override
  String get planningSetup_ideasHint => 'Elles vont dans une liste d\'idées de rendez-vous.';

  @override
  String get planningSetup_ideaDinnerOut => 'Dîner au restaurant';

  @override
  String get planningSetup_ideaMovies => 'Cinéma';

  @override
  String get planningSetup_ideaCooking => 'Cuisiner ensemble';

  @override
  String get planningSetup_ideaWalks => 'Promenades';

  @override
  String get planningSetup_ideaLiveMusic => 'Concerts';

  @override
  String get planningSetup_ideaGamesNight => 'Soirée jeux';

  @override
  String get planningSetup_ideaNewFood => 'Goûter de nouveaux plats';

  @override
  String get planningSetup_picksQuestion => 'À quoi pensez-vous en ce moment ?';

  @override
  String get planningSetup_picksHint => 'Choisis ce que tu veux. Chaque choix démarre un plan.';

  @override
  String get planningSetup_pickTrip => 'Un voyage';

  @override
  String get planningSetup_pickSaving => 'Économiser pour quelque chose';

  @override
  String get planningSetup_pickMoving => 'Un déménagement';

  @override
  String get planningSetup_pickWedding => 'Notre mariage';

  @override
  String get planningSetup_pickBaby => 'Un bébé en route';

  @override
  String get planningSetup_pickTodos => 'Des tâches du quotidien';

  @override
  String get planningSetup_finish => 'Terminer';

  @override
  String get planningSetup_failed => 'Ton journal n\'a pas pu être configuré pour le moment. Vérifie ta connexion et réessaie.';

  @override
  String get planningSetup_ready => 'Ton journal est prêt.';

  @override
  String get planningSetup_alreadySetUp => 'Ton journal est déjà configuré.';

  @override
  String planningSetup_setUpBy(String name) {
    return '$name a configuré ton journal.';
  }

  @override
  String partnerTicks_one(String name, String task) {
    return '$name a coché « $task ».';
  }

  @override
  String partnerTicks_many(String name, int count) {
    return '$name a coché $count tâches.';
  }

  @override
  String partnerTicks_oneUnnamed(String task) {
    return 'Ton partenaire a coché « $task ».';
  }

  @override
  String partnerTicks_manyUnnamed(int count) {
    return 'Ton partenaire a coché $count tâches.';
  }

  @override
  String get partnerTicks_see => 'Voir';

  @override
  String get translator_registerGentle => 'Douce (CNV)';

  @override
  String get translator_registerPlain => 'Mots simples';

  @override
  String get translator_close => 'Fermer';

  @override
  String get translator_finding => 'Je cherche une meilleure façon de le dire…';

  @override
  String get translator_findingHint => 'Cela prend généralement un instant.';

  @override
  String get translator_rewriteFailed => 'La reformulation n\'a pas abouti. Réessaie.';

  @override
  String get translator_tryAgain => 'Réessayer';

  @override
  String get translator_whatYouWrote => 'Ce que tu as écrit';

  @override
  String get translator_oneWay => 'Une façon de le dire';

  @override
  String get translator_suggestionNote => 'Cette reformulation est une suggestion : elle ne reflète pas forcément exactement ce que tu veux dire. Fais confiance à ton instinct.';

  @override
  String get translator_sendMine => 'Envoyer le mien';

  @override
  String get translator_sendThis => 'Envoyer celui-ci';

  @override
  String get translator_editThis => 'Modifier celui-ci';

  @override
  String get translator_helpMeSay => 'Aide-moi à le dire';

  @override
  String translator_underlyingNeed(String need) {
    return 'Besoin sous-jacent : $need';
  }

  @override
  String get translator_limitReached => 'Tu as beaucoup utilisé le traducteur aujourd\'hui. Réessaie demain.';

  @override
  String get translator_need_respect => 'de l\'écoute';

  @override
  String get translator_need_fairness => 'de l\'équité';

  @override
  String get translator_need_affection => 'de la reconnaissance';

  @override
  String get translator_need_security => 'de la sécurité';

  @override
  String get translator_need_autonomy => 'de l\'espace';

  @override
  String get translator_need_rest => 'du soulagement';

  @override
  String get translator_need_communal_obligation => 'd\'honorer sa famille et sa communauté';

  @override
  String get verdict_coFraming => 'Il s\'agit d\'une tendance, pas d\'un verdict sur l\'un de vous. La citer comme preuve dans une dispute se retourne souvent contre soi : si tu veux en parler, pose la question, ne cite pas.';

  @override
  String get verdict_title => 'Votre bilan du mois';

  @override
  String get verdict_notEnoughBody => 'Continuez à utiliser Attune à votre rythme : ce bilan sera disponible dès qu\'il y aura assez d\'éléments pour l\'appuyer.';

  @override
  String get verdict_strengths => 'Points forts';

  @override
  String get verdict_watchAreas => 'Points de vigilance';

  @override
  String get verdict_conversationStarter => 'Une question pour amorcer la conversation';

  @override
  String get verdict_dismiss => 'Fermer';

  @override
  String get verdict_notEnoughTitle => 'Pas encore assez de données partagées';

  @override
  String get verdict_startCheckIn => 'Commencer un point du jour';

  @override
  String get verdict_preparing => 'Votre bilan est en préparation';

  @override
  String get verdict_preparingBody => 'Revenez dans un instant pour voir les tendances reflétées dans vos données partagées.';

  @override
  String get verdict_unavailable => 'Votre bilan n\'est pas disponible pour le moment.';

  @override
  String get verdict_unavailableBody => 'Réessayez plus tard.';

  @override
  String get toolkit_repair1 => 'On peut recommencer ?';

  @override
  String get toolkit_repair2 => 'Je vois ma part là-dedans.';

  @override
  String get toolkit_repair3 => 'Ce n\'est pas ce que je voulais dire.';

  @override
  String get toolkit_repair4 => 'Je suis de ton côté, même maintenant.';

  @override
  String get toolkit_repair5 => 'On peut ralentir ?';

  @override
  String get toolkit_repair6 => 'J\'ai besoin d\'une minute, puis je reviens.';

  @override
  String get toolkit_apologyLine => 'Une promesse n\'est pas une réparation ; un geste, si.';

  @override
  String get toolkit_noForgivenessNote => 'Des excuses n\'ont pas besoin de demander quoi que ce soit en retour.';

  @override
  String get toolkit_selfSoothing => '[DRAFT] Fais quelque chose qui t\'absorbe : une marche, de la musique, une douche. Essaie de ne pas ressasser la dispute.';

  @override
  String get toolkit_returnPrompt => 'C\'est le moment de reprendre contact';

  @override
  String toolkit_backIn(int minutes) {
    return 'De retour dans environ $minutes min';
  }

  @override
  String get toolkit_need_respect => 'de respect';

  @override
  String get toolkit_need_fairness => 'que les choses soient équitables';

  @override
  String get toolkit_need_affection => 'de tendresse';

  @override
  String get toolkit_need_security => 'de me sentir en sécurité avec toi';

  @override
  String get toolkit_need_autonomy => 'd\'un peu d\'espace';

  @override
  String get toolkit_need_rest => 'd\'un peu de repos';

  @override
  String get toolkit_need_communal_obligation => 'd\'honorer ma famille et ma communauté';

  @override
  String toolkit_apology_did(String did) {
    return 'Je m\'excuse d\'avoir $did.';
  }

  @override
  String toolkit_apology_cost(String cost) {
    return 'Je sais que $cost.';
  }

  @override
  String toolkit_apology_repair(String repair) {
    return 'Pour réparer ça, je vais $repair.';
  }

  @override
  String toolkit_apology_different(String different) {
    return 'La prochaine fois, je vais $different.';
  }

  @override
  String toolkit_start_feeling(String observation, String feeling) {
    return 'Quand $observation, je ressens $feeling.';
  }

  @override
  String toolkit_start_need(String need) {
    return 'J\'ai besoin $need.';
  }

  @override
  String toolkit_start_request(String request) {
    return 'Pourrais-tu $request ?';
  }

  @override
  String get toolkit_hm_title => 'Dans un moment difficile';

  @override
  String get toolkit_hm_subtitle => 'Chaque option remplit seulement ton champ de message. Rien ne s\'envoie tout seul.';

  @override
  String get toolkit_hm_pause => 'Faire une pause';

  @override
  String get toolkit_hm_pauseSub => 'Prendre du recul, avec une heure de retour';

  @override
  String get toolkit_hm_repair => 'Réparer';

  @override
  String get toolkit_hm_repairSub => 'Une courte phrase pour apaiser les choses';

  @override
  String get toolkit_hm_apologise => 'M\'aider à m\'excuser';

  @override
  String get toolkit_hm_apologiseSub => 'Avec tes propres mots';

  @override
  String get toolkit_hm_start => 'Engager la conversation';

  @override
  String get toolkit_hm_startSub => 'Ce qui s\'est passé, ce que tu as ressenti, ce dont tu as besoin';

  @override
  String get toolkit_sendFailed => 'L\'envoi a échoué. Réessaie.';

  @override
  String get toolkit_pauseTitle => 'Faire une pause';

  @override
  String get toolkit_pauseSubtitle => 'Toi seul·e vois le minuteur.';

  @override
  String get toolkit_send => 'Envoyer';

  @override
  String get toolkit_endNow => 'Terminer maintenant';

  @override
  String get toolkit_notNow => 'Pas maintenant';

  @override
  String get toolkit_start_subtitle => 'Ce qui s\'est passé, pas qui est l\'autre.';

  @override
  String get toolkit_start_whatHappened => 'Ce qui s\'est passé';

  @override
  String get toolkit_start_howFelt => 'Ce que tu as ressenti';

  @override
  String get toolkit_start_whatNeed => 'Ce dont j\'ai besoin';

  @override
  String get toolkit_start_whatAsking => 'Ce que je demande';

  @override
  String get toolkit_addToMessage => 'Ajouter au message';

  @override
  String get toolkit_apology_whatDid => 'Ce que j\'ai fait';

  @override
  String get toolkit_apology_whatCost => 'Ce que cela t\'a coûté';

  @override
  String get toolkit_apology_whatRepair => 'Ce que je ferai pour réparer';

  @override
  String get toolkit_apology_whatDifferent => 'Une chose que je ferai autrement';

  @override
  String get toolkit_more => 'Plus';

  @override
  String get toolkit_outsidePerspective => 'Un regard extérieur formé';

  @override
  String get toolkit_start_whenPrefix => 'Quand ';

  @override
  String get toolkit_start_feelPrefix => 'Je ressens ';

  @override
  String get toolkit_start_wouldYouPrefix => 'Pourrais-tu ';

  @override
  String get toolkit_apology_didPrefix => 'Je m\'excuse d\'avoir ';

  @override
  String get toolkit_apology_costPrefix => 'Je sais que ';

  @override
  String get toolkit_apology_repairPrefix => 'Pour réparer ça, je vais ';

  @override
  String get toolkit_apology_differentPrefix => 'La prochaine fois, je vais ';

  @override
  String get community_vs => 'ou';

  @override
  String get community_entrySubtitle => 'Découvre les questions que se posent d\'autres couples';

  @override
  String get community_typeThisOrThat => 'Ceci ou cela';

  @override
  String get community_typeTruth => 'Vérité';

  @override
  String get community_typeDare => 'Défi';

  @override
  String get community_filterAll => 'Tout';

  @override
  String get community_filterConnecting => 'Complicité';

  @override
  String get community_filterRomantic => 'Romantique';

  @override
  String get community_filterPlayful => 'Joueur';

  @override
  String get community_filterSpicy => 'Épicé';

  @override
  String get community_toneConnecting => '💙 Complicité';

  @override
  String get community_toneRomantic => '❤️ Romantique';

  @override
  String get community_tonePlayful => '😄 Joueur';

  @override
  String get community_toneSpicy => '🔥 Épicé';

  @override
  String get community_toneIntimate => '🌙 Intime';

  @override
  String community_loadFailed(String error) {
    return 'Impossible de charger les questions de la communauté : $error';
  }

  @override
  String get community_title => 'Questions de la communauté';

  @override
  String get community_search => 'Rechercher des questions…';

  @override
  String get community_emptyTitle => 'Pas encore de questions de la communauté';

  @override
  String get community_emptyBody => 'Parcours notre sélection\nou partage ta propre question.';

  @override
  String get community_browseFeatured => 'Voir la sélection';

  @override
  String get community_createQuestion => 'Créer et partager une question';

  @override
  String community_saveFailed(String error) {
    return 'L\'enregistrement a échoué : $error';
  }

  @override
  String get community_reportTitle => 'Signaler la question';

  @override
  String get community_reportWhy => 'Pourquoi signales-tu cette question ?';

  @override
  String get community_cancel => 'Annuler';

  @override
  String get community_reportThanks => 'Merci pour ton signalement. Nous allons l\'examiner.';

  @override
  String get community_reasonInappropriate => 'Inapproprié';

  @override
  String get community_reasonOffensive => 'Offensant';

  @override
  String get community_report => 'Signaler';

  @override
  String community_usedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois',
      one: '1 fois',
    );
    return 'Utilisée $_temp0';
  }

  @override
  String get community_saved => '✓ Enregistrée';

  @override
  String get community_save => 'Enregistrer →';

  @override
  String get subscriptions_couplesTitle => 'Allez plus loin ensemble';

  @override
  String get subscriptions_soloTitle => 'Plus pour toi';

  @override
  String get subscriptions_couplesWhat => 'Les 36 Questions, les analyses et séances IA, l\'historique Pulse, plus de packs';

  @override
  String subscriptions_couplesCovers(String couple) {
    return 'Un seul abonnement couvre $couple';
  }

  @override
  String get subscriptions_soloWhat => 'Réflexions du journal et ton propre historique Pulse';

  @override
  String subscriptions_soloJustYou(String couple) {
    return 'Rien que pour toi : les fonctions de $couple nécessitent Couples';
  }

  @override
  String subscriptions_trialLine(String date) {
    return 'Tu es dans ton mois gratuit jusqu\'au $date. T\'abonner maintenant lance ton abonnement dès aujourd\'hui.';
  }

  @override
  String subscriptions_annualPrice(String price) {
    return '$price / an';
  }

  @override
  String subscriptions_monthlyPrice(String price) {
    return '$price / mois';
  }

  @override
  String subscriptions_coveredBy(String name, String couple) {
    return '$name couvre déjà $couple.';
  }

  @override
  String get subscriptions_upgradeLine => 'Ton temps Solo restant sera déduit.';

  @override
  String get subscriptions_unavailable => 'Les abonnements ne sont pas disponibles dans cette version.';

  @override
  String get subscriptions_loadFailed => 'Impossible de charger les abonnements. Réessaie dans un instant.';

  @override
  String get subscriptions_retry => 'Réessayer';

  @override
  String get subscriptions_restore => 'Restaurer les achats';

  @override
  String get subscriptions_terms => 'Conditions';

  @override
  String get subscriptions_privacy => 'Confidentialité';

  @override
  String get subscriptions_purchased => 'Tout est prêt.';

  @override
  String get subscriptions_pending => 'Nous le débloquerons dès que la boutique confirmera.';

  @override
  String get subscriptions_failed => 'Cela n\'a pas abouti. Si un paiement a été prélevé, il apparaîtra ici sous peu.';

  @override
  String get subscriptions_restored => 'Achats restaurés.';

  @override
  String get subscriptions_nothingToRestore => 'Aucun achat trouvé pour ce compte.';

  @override
  String get subscriptions_restoreFailed => 'Impossible de restaurer pour le moment. Réessaie dans un instant.';

  @override
  String get subscriptions_alreadyHaveCouples => 'Tu as déjà Couples.';

  @override
  String get subscriptions_alreadyHaveSolo => 'Tu as déjà Solo.';

  @override
  String subscriptions_otherStorePlay(String plan) {
    return 'Ton abonnement $plan est facturé par Google Play. Résilie-le là-bas pour ne pas payer deux fois.';
  }

  @override
  String subscriptions_otherStoreApple(String plan) {
    return 'Ton abonnement $plan est facturé par l\'App Store. Résilie-le là-bas pour ne pas payer deux fois.';
  }

  @override
  String get subscriptions_planCouples => 'Couples';

  @override
  String get subscriptions_planSolo => 'Solo';

  @override
  String get subscriptions_planFree => 'Gratuit';

  @override
  String get subscriptions_plusName => 'Plus';

  @override
  String subscriptions_plusFeature(String feature) {
    return '$feature, fonction Plus';
  }

  @override
  String get subscriptions_partOfPlus => 'Cela fait partie de Plus.';

  @override
  String get subscriptions_yourPartner => 'Ton partenaire';

  @override
  String get subscriptions_yourPartnerLower => 'ton partenaire';

  @override
  String subscriptions_rowTrial(String date) {
    return 'Couples : mois gratuit jusqu\'au $date';
  }

  @override
  String subscriptions_rowCovered(String name) {
    return 'Couples : couvert par $name';
  }

  @override
  String get subscriptions_paymentProblem => 'Il y a un problème avec ton paiement. Ton abonnement reste actif pendant que la boutique réessaie.';

  @override
  String subscriptions_redundant(String partner, String couple) {
    return 'L\'abonnement de $partner couvre déjà $couple, donc le tien n\'est pas nécessaire pour le moment. Attune ne peut pas le résilier à ta place : tu peux le faire dans les réglages de ta boutique. Attune ne peut pas rembourser la période déjà payée.';
  }

  @override
  String subscriptions_partnerCovers(String partner, String couple) {
    return 'L\'abonnement de $partner couvre $couple.';
  }

  @override
  String subscriptions_planYearly(String plan) {
    return '$plan : annuel';
  }

  @override
  String subscriptions_planMonthly(String plan) {
    return '$plan : mensuel';
  }

  @override
  String subscriptions_renewsOn(String date) {
    return 'Se renouvelle le $date';
  }

  @override
  String subscriptions_endsOn(String date) {
    return 'Se termine le $date';
  }

  @override
  String get subscriptions_couplesForTwo => 'Ton abonnement Couples est prévu pour deux. Tu peux passer à Solo ou résilier dans les réglages de ta boutique.';

  @override
  String subscriptions_freeMonthUntil(String date) {
    return 'Ton mois gratuit dure jusqu\'au $date.';
  }

  @override
  String get subscriptions_onFree => 'Tu as l\'abonnement gratuit.';

  @override
  String get subscriptions_paused => 'En pause : ton abonnement reste actif.';

  @override
  String get subscriptions_plan => 'Abonnement';

  @override
  String subscriptions_deleteNotice(String plan) {
    return 'Supprimer ton compte ne résilie pas ton abonnement $plan : la boutique continue de te facturer tant que tu ne l\'as pas résilié.';
  }

  @override
  String get subscriptions_manage => 'Gérer l\'abonnement';

  @override
  String get subscriptions_manageGooglePlay => 'Gérer dans Google Play';

  @override
  String get subscriptions_manageAppStore => 'Gérer dans l\'App Store';

  @override
  String get subscriptions_switchToSolo => 'Passer à Solo';

  @override
  String get subscriptions_seePlans => 'Voir les abonnements';

  @override
  String get subscriptions_loadingPlan => 'Chargement de ton abonnement';

  @override
  String get subscriptions_loadingPlans => 'Chargement des abonnements';

  @override
  String get subscriptions_seeSolo => 'Voir Solo';

  @override
  String get subscriptions_manageYourPlan => 'Gérer ton abonnement';

  @override
  String get subscriptions_dismiss => 'Fermer';

  @override
  String get help_signing_in_title => 'Connexion';

  @override
  String get help_signing_in_subtitle => 'Codes, numéros et déconnexions';

  @override
  String get help_signing_in_q1 => 'Mon code n\'est pas arrivé';

  @override
  String get help_signing_in_a1 => 'Vérifie que le pays et le numéro sont corrects, et que ton téléphone capte. Quand le compte à rebours se termine, touche « Envoyer un nouveau code ». Si WhatsApp est proposé pour ton numéro, tu peux y recevoir le code à la place.';

  @override
  String get help_signing_in_q2 => 'Il dit que mon code est incorrect';

  @override
  String get help_signing_in_a2 => 'Utilise le code le plus récent : en demander un nouveau remplace le précédent. Vérifie aussi le numéro affiché au-dessus des cases ; « Mauvais numéro ? Le modifier » se trouve en dessous.';

  @override
  String get help_signing_in_q3 => 'J\'ai changé de numéro de téléphone';

  @override
  String get help_signing_in_a3 => 'Tu te connectes avec le numéro associé à ton compte : contacte donc l\'assistance avant de perdre l\'ancien, si tu le peux. Nous devrons nous assurer que le compte est bien le tien, et une date de naissance seule ne suffit jamais.';

  @override
  String get help_signing_in_q4 => 'Pourquoi ma session s\'est-elle fermée ?';

  @override
  String get help_signing_in_a4 => 'Ta session a peut-être expiré, ou le téléphone a été déconnecté depuis un autre appareil (« Où tu es connecté »). Reconnecte-toi avec le même numéro et ton compte sera comme tu l\'as laissé.';

  @override
  String get help_signing_in_q5 => 'Il dit que mon compte est suspendu';

  @override
  String get help_signing_in_a5 => 'Parfois, nous devons vérifier un compte avant qu\'il puisse être utilisé. Si tu penses que c\'est une erreur, contacte l\'assistance. Un compte suspendu peut quand même télécharger ses données ou être supprimé.';

  @override
  String get help_signing_in_q6 => 'Il dit qu\'Attune est réservé aux adultes, mais j\'en suis un';

  @override
  String get help_signing_in_a6 => 'Attune est réservé aux personnes de 18 ans et plus. Si tu as saisi une mauvaise date de naissance, contacte l\'assistance.';

  @override
  String get help_account_title => 'Ton compte';

  @override
  String get help_account_subtitle => 'Tes informations, une pause, ou partir';

  @override
  String get help_account_q1 => 'Comment changer mon nom ou ma photo ?';

  @override
  String get help_account_a1 => 'Réglages, puis ton profil.';

  @override
  String get help_account_q2 => 'Ma date de naissance est incorrecte';

  @override
  String get help_account_a2 => 'Réglages, puis Date de naissance. Tu peux la corriger une seule fois, dans les premiers jours après ton inscription ; ensuite, contacte l\'assistance. Les autres personnes ne voient jamais que ton âge.';

  @override
  String get help_account_q3 => 'Puis-je faire une pause sans supprimer mon compte ?';

  @override
  String get help_account_a3 => 'Oui. Tu peux mettre un espace partagé en pause, te déconnecter ou désactiver les notifications de la discussion. Aucune de ces options ne supprime quoi que ce soit.';

  @override
  String get help_account_q4 => 'Comment supprimer mon compte ?';

  @override
  String get help_account_a4 => 'Réglages, tout en bas : Supprimer le compte. C\'est définitif, donc télécharge d\'abord tes données si tu veux en garder une copie.';

  @override
  String get help_partner_title => 'Se relier à ton partenaire';

  @override
  String get help_partner_subtitle => 'Invitations et codes';

  @override
  String get help_partner_q1 => 'Comment inviter mon partenaire ?';

  @override
  String get help_partner_a1 => 'Ouvre l\'onglet Discussion et partage ton lien ou ton code d\'invitation. Quand ton partenaire le rejoint, votre espace privé s\'ouvre.';

  @override
  String get help_partner_q2 => 'Le code de mon partenaire ne fonctionne pas';

  @override
  String get help_partner_a2 => 'Les codes comptent 6 lettres et chiffres. Vérifie-le auprès de la personne qui l\'a envoyé. Un code cesse de fonctionner une fois utilisé ou expiré : demande-en un nouveau.';

  @override
  String get help_partner_q3 => 'Mon partenaire a rejoint, mais je vois encore l\'invitation';

  @override
  String get help_partner_a3 => 'Ferme complètement Attune et rouvre-le avec une connexion internet. Si l\'invitation s\'affiche toujours, vérifie que ton partenaire a utilisé ton code le plus récent.';

  @override
  String get help_chat_title => 'Discussion et messages';

  @override
  String get help_chat_subtitle => 'Envoyer, lire et la confidentialité de votre discussion';

  @override
  String get help_notifications_title => 'Notifications';

  @override
  String get help_notifications_subtitle => 'Les recevoir, et ce qu\'elles disent';

  @override
  String get help_notifications_q1 => 'Je ne reçois pas de notifications';

  @override
  String get help_notifications_a1 => 'Ouvre Réglages, puis Notifications. Vérifie qu\'elles sont activées pour ce téléphone et que les notifications de la discussion le sont aussi. Un mode concentration ou un mode économie d\'énergie sur ton téléphone peut aussi les retenir.';

  @override
  String get help_notifications_q2 => 'Une notification peut-elle montrer ce que mon partenaire a écrit ?';

  @override
  String get help_notifications_a2 => 'Seulement si tu actives « Afficher l\'aperçu des messages » dans Réglages, puis Notifications. Sinon, elle indique seulement qu\'il y a un nouveau message.';

  @override
  String get help_privacy_title => 'Confidentialité et sécurité';

  @override
  String get help_privacy_subtitle => 'Qui voit quoi, et rester en sécurité';

  @override
  String get help_dating_title => 'Rencontres';

  @override
  String get help_dating_subtitle => 'Présentations, matchs et ton profil';

  @override
  String get help_together_title => 'Projets, journal et jeux';

  @override
  String get help_together_subtitle => 'Ce que vous faites ensemble';

  @override
  String get help_yourself_title => 'Rien que pour toi';

  @override
  String get help_yourself_subtitle => 'Ton journal, tes quiz et la Guérison';

  @override
  String get help_not_working_title => 'Quelque chose ne fonctionne pas';

  @override
  String get help_not_working_subtitle => 'Lent, bloqué ou qui ne se charge pas';

  @override
  String get help_not_working_q1 => 'Un écran est bloqué ou ne se charge pas';

  @override
  String get help_not_working_a1 => 'Vérifie ta connexion internet, puis ferme complètement Attune et rouvre-le. Assure-toi d\'avoir la dernière version.';

  @override
  String get help_not_working_q2 => 'Vais-je perdre quelque chose si je réinstalle ?';

  @override
  String get help_not_working_a2 => 'Ce qui est déjà envoyé ou enregistré est conservé avec ton compte. Les brouillons et tout ce qui attend encore d\'être envoyé depuis ce téléphone peuvent être perdus : laisse-les donc se terminer d\'abord.';

  @override
  String get help_not_working_q3 => 'Comment signaler un problème ?';

  @override
  String get help_not_working_a3 => 'Réglages, puis Envoyer un avis, et choisis « Nous écrire ». Dis-nous ce que tu as fait et ce qui s\'est passé.';

  @override
  String get help_survey_working_veryWell => 'Très bien';

  @override
  String get help_survey_working_well => 'Bien';

  @override
  String get help_survey_working_okay => 'Ça va';

  @override
  String get help_survey_working_notWell => 'Pas très bien';

  @override
  String get help_survey_working_badly => 'Mal';

  @override
  String get help_survey_withoutIt_very => 'Très déçu·e';

  @override
  String get help_survey_withoutIt_somewhat => 'Un peu déçu·e';

  @override
  String get help_survey_withoutIt_not => 'Ça ne me dérangerait pas';

  @override
  String get help_survey_feature_chat => 'Discussion';

  @override
  String get help_survey_feature_stories => 'Stories';

  @override
  String get help_survey_feature_plans => 'Calendrier et rappels';

  @override
  String get help_survey_feature_couplesJournal => 'Journal de couple';

  @override
  String get help_survey_feature_map => 'Carte';

  @override
  String get help_survey_feature_games => 'Jeux';

  @override
  String get help_survey_feature_pulse => 'Pulse';

  @override
  String get help_survey_feature_aiHelp => 'Demander à Attune';

  @override
  String get help_survey_feature_dating => 'Rencontres';

  @override
  String get help_survey_feature_quizzes => 'Quiz';

  @override
  String get help_survey_feature_reflection => 'Journal de réflexion';

  @override
  String get help_survey_feature_healing => 'Guérison';

  @override
  String get help_survey_feature_opinions => 'Avis';

  @override
  String get help_survey_feature_other => 'Autre chose';

  @override
  String get help_survey_why_hardToFind => 'C\'est difficile à trouver';

  @override
  String get help_survey_why_confusing => 'C\'est confus';

  @override
  String get help_survey_why_slowOrBroken => 'C\'est lent, ou ça ne marche pas';

  @override
  String get help_survey_why_notNeeded => 'Je n\'en ai pas besoin';

  @override
  String get help_survey_why_uncomfortable => 'Cela me met mal à l\'aise';

  @override
  String get help_survey_why_missing => 'Il manque quelque chose';

  @override
  String get help_feedback_notRead => 'Les retours ne sont pas lus tout de suite. Si tu as besoin d\'aide maintenant, ouvre l\'assistance.';

  @override
  String get help_feedback_thanksLine => 'Merci. Une personne de notre équipe lit chaque message.';

  @override
  String get help_feedback_writeHint => 'Merci de ne pas inclure de messages privés ni d\'informations sur d\'autres personnes. Nous ne pouvons pas répondre d\'ici ; pour une réponse, utilise l\'Aide.';

  @override
  String get help_survey_it => 'cette fonction';

  @override
  String help_survey_q_leastWhy(String feature) {
    return 'Qu\'est-ce qui te dérange dans $feature ?';
  }

  @override
  String help_survey_questionOf(int number, int total, String title) {
    return 'Question $number sur $total. $title';
  }

  @override
  String help_survey_chooseUpTo(int count) {
    return 'Choisis-en jusqu\'à $count.';
  }

  @override
  String help_survey_outOf10(int number) {
    return '$number sur 10';
  }

  @override
  String get help_feedback_notInStore => 'Attune n\'est pas encore dans la boutique. Merci de vouloir lui donner une note.';

  @override
  String get help_feedback_rate => 'Noter Attune';

  @override
  String get help_feedback_rateSub => 'Dans l\'App Store ou Google Play';

  @override
  String get help_feedback_survey => 'Répondre à un court sondage';

  @override
  String get help_feedback_surveySub => 'Environ deux minutes, et tu peux passer toute question';

  @override
  String get help_feedback_write => 'Nous écrire';

  @override
  String get help_feedback_writeSub => 'Une suggestion, ou quelque chose qui s\'est mal passé';

  @override
  String get help_feedback_title => 'Envoyer un avis';

  @override
  String get help_feedback_openSupport => 'Ouvrir l\'assistance';

  @override
  String get help_feedback_limit => 'Tu as beaucoup envoyé aujourd\'hui. Réessaie demain.';

  @override
  String get help_feedback_invalid => 'Nous n\'avons pas pu envoyer cela. Essaie de le formuler autrement.';

  @override
  String get help_feedback_failed => 'Nous n\'avons pas pu envoyer cela. Vérifie ta connexion et réessaie.';

  @override
  String get help_feedback_thanks => 'Merci';

  @override
  String get help_feedback_thanksBody => 'Une personne de notre équipe lit chaque message.';

  @override
  String get help_done => 'OK';

  @override
  String get help_feedback_pictureTooBig => 'Cette image est trop grande. Essaie-en une autre.';

  @override
  String get help_feedback_hintSuggestion => 'Qu\'est-ce qui améliorerait Attune ?';

  @override
  String get help_feedback_hintProblem => 'Qu\'as-tu fait, et que s\'est-il passé ?';

  @override
  String get help_tooLong => 'C\'est un peu long. Merci de le raccourcir.';

  @override
  String get help_feedback_kindSuggestion => 'Une suggestion';

  @override
  String get help_feedback_kindProblem => 'Quelque chose s\'est mal passé';

  @override
  String get help_send => 'Envoyer';

  @override
  String get help_feedback_screenshotHint => 'Facultatif. N\'inclus pas de messages privés ; nous la supprimons après 90 jours.';

  @override
  String get help_feedback_addScreenshot => 'Ajouter une capture d\'écran';

  @override
  String get help_feedback_screenshotAdded => 'Capture d\'écran ajoutée';

  @override
  String get help_feedback_yourScreenshot => 'Ta capture d\'écran';

  @override
  String get help_feedback_remove => 'Retirer';

  @override
  String get help_title => 'Aide';

  @override
  String get help_search => 'De quoi as-tu besoin d\'aide ?';

  @override
  String get help_noAnswers => 'Aucune réponse pour cela';

  @override
  String get help_noAnswersBody => 'Essaie d\'autres mots, ou écris-nous.';

  @override
  String get help_stillNeed => 'Besoin d\'aide ?';

  @override
  String get help_emailUs => 'Écris-nous et une personne te répondra.';

  @override
  String get help_survey_answerOne => 'Réponds à au moins une question pour l\'envoyer.';

  @override
  String get help_survey_leaveTitle => 'Quitter le sondage ?';

  @override
  String get help_survey_leaveBody => 'Tes réponses ne seront pas envoyées.';

  @override
  String get help_survey_leave => 'Quitter';

  @override
  String get help_survey_keepGoing => 'Continuer';

  @override
  String get help_survey_q_working => 'Comment Attune fonctionne-t-il pour toi ?';

  @override
  String get help_survey_q_withoutIt => 'Comment réagirais-tu si tu ne pouvais plus utiliser Attune ?';

  @override
  String get help_survey_q_usesMost => 'Qu\'utilises-tu le plus ?';

  @override
  String get help_survey_q_likesLeast => 'Qu\'aimes-tu le moins ?';

  @override
  String get help_survey_q_improve => 'Qu\'est-ce qui a le plus besoin d\'être amélioré ?';

  @override
  String get help_survey_q_improveHow => 'Comment pourrions-nous l\'améliorer ?';

  @override
  String get help_survey_q_addFeature => 'Y a-t-il quelque chose que tu ajouterais à Attune ?';

  @override
  String get help_survey_q_recommend => 'Quelle est la probabilité que tu recommandes Attune à une personne de confiance ?';

  @override
  String get help_survey_q_anythingElse => 'Autre chose que tu veux nous dire ?';

  @override
  String get help_survey_chooseAny => 'Choisis tout ce qui convient.';

  @override
  String get help_survey_scaleHint => '0 : pas du tout probable, 10 : très probable.';

  @override
  String get help_survey_leaveOutPrivate => 'Merci de ne pas inclure de messages privés ni de noms.';

  @override
  String get help_survey_nothing => 'Rien, j\'aime tout';

  @override
  String get help_survey_ownWords => 'Avec tes propres mots';

  @override
  String get help_survey_leaveTooltip => 'Quitter le sondage';

  @override
  String get help_continue => 'Continuer';

  @override
  String get help_skip => 'Passer';

  @override
  String get location_for15Minutes => 'Pendant 15 minutes';

  @override
  String get location_for1Hour => 'Pendant 1 heure';

  @override
  String get location_for8Hours => 'Pendant 8 heures';

  @override
  String get location_updatedJustNow => 'Mis à jour à l\'instant';

  @override
  String location_updatedMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'il y a $minutes minutes',
      one: 'il y a 1 minute',
    );
    return 'Mis à jour $_temp0';
  }

  @override
  String location_updatedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'il y a $hours heures',
      one: 'il y a 1 heure',
    );
    return 'Mis à jour $_temp0';
  }

  @override
  String location_stopFailed(String time) {
    return 'Attune n\'a pas pu accéder à internet pour arrêter le partage. Ton partenaire peut encore voir ta dernière position jusqu\'à ce que tu sois de nouveau en ligne. Le partage s\'arrête alors, ou à $time au plus tard.';
  }

  @override
  String location_requestTooSoon(String time) {
    return 'Tu as demandé il y a peu de temps. Tu pourras redemander après $time.';
  }

  @override
  String get location_requestNotOpen => 'Tu ne peux pas demander où se trouve ton partenaire dans cette discussion pour le moment.';

  @override
  String get location_requestFailed => 'Ta demande n\'a pas été envoyée. Vérifie ta connexion et réessaie.';

  @override
  String get location_youAskedPartner => 'Tu as demandé la position de ton partenaire';

  @override
  String location_youAskedName(String name) {
    return 'Tu as demandé la position de $name';
  }

  @override
  String get location_partnerWouldLikePartner => 'Ton partenaire aimerait savoir où tu es';

  @override
  String location_partnerWouldLikeName(String name) {
    return '$name aimerait savoir où tu es';
  }

  @override
  String get location_firstUseNote => 'Ne partage ta position que parce que tu le veux. Personne, y compris ton partenaire, ne devrait te mettre la pression pour le faire. Si tu te sens sous pression ou en danger, de l\'aide existe.';

  @override
  String get location_emergency => 'En cas d\'urgence, appelle ton numéro d\'urgence local. Attune n\'est pas un service d\'urgence.';

  @override
  String get location_frequentRequestNote => 'On te demande souvent où tu es ? Tu n\'as jamais à partager.';

  @override
  String get location_accuracyOneMetre => 'Précis à environ 1 mètre';

  @override
  String location_accuracyKm(String km) {
    return 'Précis à environ $km km';
  }

  @override
  String location_accuracyMetres(int metres) {
    return 'Précis à environ $metres mètres';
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
      other: '$hours heures',
      one: '1 heure',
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
  String get location_practicallyTogether => 'Presque ensemble';

  @override
  String location_away(String time) {
    return 'à $time';
  }

  @override
  String location_awayOnFoot(String time) {
    return 'à $time à pied';
  }

  @override
  String location_byRoad(String time) {
    return 'à $time par la route';
  }

  @override
  String location_theyInCity(String city) {
    return 'Ton partenaire à $city';
  }

  @override
  String location_nameInCity(String name, String city) {
    return '$name à $city';
  }

  @override
  String get location_togetherToday => 'Ensemble aujourd\'hui';

  @override
  String get location_togetherTomorrow => 'Ensemble demain';

  @override
  String location_daysUntilTogether(int days) {
    return '$days jours avant de vous retrouver';
  }

  @override
  String location_apartForNow(String distance) {
    return '$distance d\'écart pour l\'instant';
  }

  @override
  String location_apart(String distance) {
    return '$distance d\'écart';
  }

  @override
  String location_clockWhereTheyAre(String time) {
    return '$time de son côté';
  }

  @override
  String location_clockThere(String time) {
    return '$time là-bas';
  }

  @override
  String get location_yourPartnerLower => 'ton partenaire';

  @override
  String get location_notifTitle => 'Partage de ta position';

  @override
  String get location_notifChannel => 'Position en direct';

  @override
  String location_notifText(String chatName, String until) {
    return 'Partage de ta position avec $chatName jusqu\'à $until';
  }

  @override
  String location_bannerSharing(String until) {
    return 'Tu partages ta position jusqu\'à $until';
  }

  @override
  String get location_stop => 'Arrêter';

  @override
  String location_bubbleMineUntil(String until) {
    return 'Tu partages ta position en direct · jusqu\'à $until';
  }

  @override
  String location_bubbleTheirsUntil(String name, String until) {
    return '$name partage sa position en direct · jusqu\'à $until';
  }

  @override
  String get location_bubbleEnded => 'Position en direct terminée';

  @override
  String get location_bubbleTitle => 'Position en direct';

  @override
  String get location_bubbleMapMine => 'Ta position en direct';

  @override
  String location_bubbleMapTheirs(String name) {
    return 'Position de $name';
  }

  @override
  String location_mapOf(String mapLabel) {
    return 'Une carte de $mapLabel';
  }

  @override
  String get location_opensInMaps => 'L\'ouvre dans Plans';

  @override
  String location_bubbleStale(String name) {
    return 'Le téléphone de $name n\'a pas envoyé de mise à jour depuis un moment : cette position ne correspond peut-être plus à l\'endroit où se trouve $name maintenant.';
  }

  @override
  String get location_stopSharing => 'Arrêter le partage';

  @override
  String get location_seeSupport => 'Voir les options d\'aide';

  @override
  String get location_dismissNote => 'Fermer cette note';

  @override
  String get location_beforeYouAsk => 'Avant de demander ou de partager';

  @override
  String get location_continue => 'Continuer';

  @override
  String get location_notNow => 'Pas maintenant';

  @override
  String get location_shareMine => 'Partager ma position';

  @override
  String get location_shareDistance => 'Partager votre distance';

  @override
  String get location_shareDistanceSub => 'Affiche la distance, jamais la position';

  @override
  String get location_together => 'Ensemble';

  @override
  String get location_close => 'Fermer';

  @override
  String get location_addPhoto => 'Ajouter une photo';

  @override
  String get location_photoSentNote => 'La photo sera envoyée avec le lieu.';

  @override
  String get location_removePhoto => 'Retirer la photo';

  @override
  String get location_photo => 'Photo';

  @override
  String get location_opensFullScreen => 'L\'ouvre en plein écran';

  @override
  String location_sharedLocation(String label) {
    return 'Une position partagée, $label';
  }

  @override
  String location_sharedLocationNote(String label, String note) {
    return 'Une position partagée, $label, avec une note : $note';
  }

  @override
  String location_describedPhoto(String described) {
    return '$described, et une photo';
  }

  @override
  String get location_requestTitle => 'Demander la position';

  @override
  String get location_requestSending => 'Envoi de ta demande';

  @override
  String location_requestSub(String name) {
    return 'Demande la position de $name. Le choix de partager lui appartient';
  }

  @override
  String get location_placeNotFound => 'Ce lieu est introuvable sur la carte. Essaie-en un autre.';

  @override
  String get location_addNote => 'Ajouter une note';

  @override
  String get location_sendPhotoFailed => 'Ta position n\'a pas été envoyée, car la photo n\'a pas pu être importée. Vérifie ta connexion et réessaie.';

  @override
  String get location_sendFailed => 'Ta position n\'a pas été envoyée. Vérifie ta connexion et réessaie.';

  @override
  String get location_refresh => 'Retrouver où tu es';

  @override
  String get location_preciseTab => 'Position précise';

  @override
  String get location_nearbyTab => 'Lieux à proximité';

  @override
  String get location_whatIsShared => 'Ce qui est partagé';

  @override
  String get location_backToMe => 'Revenir à ta position';

  @override
  String get location_searchHint => 'Cherche ou saisis une adresse';

  @override
  String get location_sendThis => 'Envoyer cette position';

  @override
  String get location_sendThisSub => 'Le point sous l\'épingle sur la carte';

  @override
  String get location_sendCurrent => 'Envoyer ta position actuelle';

  @override
  String get location_finding => 'Recherche de ta position';

  @override
  String get location_notFoundNow => 'Ta position est introuvable pour le moment. Touche l\'actualisation en haut pour réessayer, ou cherche un lieu dans Lieux à proximité.';

  @override
  String get location_moveMap => 'Déplace la carte pour choisir un point.';

  @override
  String get location_searchResults => 'Résultats de recherche';

  @override
  String get location_searchUnavailable => 'La recherche n\'est pas disponible pour le moment. Réessaie dans un instant.';

  @override
  String get location_keepTyping => 'Continue à saisir pour chercher un lieu.';

  @override
  String get location_noMatch => 'Aucun lieu ne correspond à cette recherche.';

  @override
  String get location_findingNearby => 'Recherche des lieux à proximité';

  @override
  String get location_nearbyUnavailable => 'Les lieux à proximité ne peuvent pas être affichés pour le moment. Tu peux quand même chercher un lieu.';

  @override
  String get location_noNearby => 'Aucun lieu à proximité trouvé';

  @override
  String get location_searchOrMove => 'Cherche un lieu, ou déplace la carte dans Position précise pour choisir un point.';

  @override
  String get location_loadingPlaces => 'Chargement des lieux';

  @override
  String get location_serviceOff => 'La localisation est désactivée sur ce téléphone, donc ta position actuelle n\'est pas affichée. Tu peux quand même chercher un lieu, ou activer la localisation dans Réglages.';

  @override
  String get location_noPermission => 'Attune ne peut pas voir où tu es, donc ta position actuelle n\'est pas affichée. Tu peux quand même chercher un lieu, ou autoriser la localisation pour Attune dans Réglages.';

  @override
  String get location_openSettings => 'Ouvrir les Réglages';

  @override
  String get location_explainOne => 'Seul le lieu que tu choisis est envoyé, une seule fois, quand tu touches envoyer. Ton partenaire le voit dans la discussion sous forme de petite carte avec son nom et ta note, et peut l\'ouvrir dans Plans.';

  @override
  String get location_explainTwo => 'Attune ne partage jamais ta position de lui-même, et rien ne se met à jour après l\'envoi. Dans les 5 minutes qui suivent l\'envoi, tu peux supprimer le message, et son lieu est supprimé avec lui. Passé ce délai, il reste dans la discussion.';

  @override
  String get location_explainThree => 'Si tu choisis de partager ta position en direct, ton partenaire voit où tu es pendant que tu te déplaces, pendant 15 minutes, 1 heure ou 8 heures. Seule ta dernière position est conservée, et elle est supprimée quand le partage s\'arrête.';

  @override
  String get location_liveNoAccess => 'Attune ne peut pas voir où tu es, donc ta position en direct ne peut pas être partagée. Pour la partager, autorise la localisation pour Attune dans Réglages.';

  @override
  String get location_liveNoFix => 'Ta position est introuvable pour le moment, donc rien n\'a été partagé. Réessaie dans un instant.';

  @override
  String get location_liveFailed => 'Ta position en direct n\'a pas été partagée. Vérifie ta connexion et réessaie.';

  @override
  String get location_shareLive => 'Partager ma position en direct';

  @override
  String get location_shareLiveSub => 'Ton partenaire voit où tu es pendant que tu te déplaces, aussi longtemps que tu le choisis';

  @override
  String get location_share => 'Partager';

  @override
  String get location_liveExplainOne => 'Ton partenaire voit où tu es dans la discussion, mise à jour pendant que tu te déplaces, jusqu\'à l\'heure que tu choisis. Tu peux arrêter le partage à tout moment.';

  @override
  String get location_liveExplainTwo => 'Seule ta dernière position est conservée, et elle est supprimée quand le partage s\'arrête. Le partage s\'arrête aussi si tu désactives la localisation ou te déconnectes.';

  @override
  String get couple_widgetNothingYet => 'Rien à afficher pour le moment';

  @override
  String couple_widgetDays(int days) {
    return '$days jours';
  }

  @override
  String get couple_widgetUntilTogether => 'avant de vous retrouver';

  @override
  String get coupleMap_widgetToggle => 'Afficher la distance sur mon écran d\'accueil';

  @override
  String get coupleMap_widgetToggleSub => 'Ni noms ni lieux. Effacé par la sortie rapide.';

  @override
  String get coupleMap_widgetPreview => 'Ton écran d\'accueil affichera à peu près ceci';

  @override
  String get coupleMap_widgetHowToIos => 'Maintiens ton doigt sur l\'écran d\'accueil, touche +, puis cherche Attune';

  @override
  String get coupleMap_widgetHowToAndroid => 'Maintiens ton doigt sur l\'écran d\'accueil, touche Widgets, puis cherche Attune';

  @override
  String get coupleMap_updateFailed => 'Impossible de mettre à jour ta zone. Réessaie.';

  @override
  String get coupleMap_noPlacesToRemove => 'Aucun lieu à retirer';

  @override
  String coupleMap_removedPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lieux retirés',
      one: '1 lieu retiré',
    );
    return '$_temp0';
  }

  @override
  String coupleMap_pausedLeft(String left) {
    return 'En pause · $left restantes';
  }

  @override
  String coupleMap_approximate(String place) {
    return '$place · approximatif';
  }

  @override
  String get coupleMap_pinToMap => 'Épingler sur notre carte';

  @override
  String coupleMap_pinToMapSub(String sub) {
    return 'Épingler sur notre carte. $sub';
  }

  @override
  String get coupleMap_sharing => 'Partage';

  @override
  String get coupleMap_chipOff => 'Désactivé';

  @override
  String get coupleMap_chipPaused => 'En pause';

  @override
  String coupleMap_chipPausedFor(String left) {
    return 'En pause · $left';
  }

  @override
  String get coupleMap_chipLocationOff => 'La localisation est désactivée pour Attune';

  @override
  String coupleMap_chipSharingWith(String name) {
    return 'Ma zone est partagée avec $name';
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
  String get coupleMap_noticeNotSharing => 'Voyez à quelle distance vous êtes : partage ton quartier, jamais ton adresse';

  @override
  String get coupleMap_noticeLocationOff => 'Active la localisation pour Attune afin de partager ta zone';

  @override
  String get coupleMap_noticeJustYou => 'Il n\'y a que toi sur la carte pour le moment';

  @override
  String get coupleMap_together => 'Ensemble';

  @override
  String coupleMap_togetherIn(String city) {
    return 'Ensemble · $city';
  }

  @override
  String coupleMap_inCity(String city) {
    return 'à $city';
  }

  @override
  String get coupleMap_back => 'Retour';

  @override
  String get coupleMap_satellite => 'Vue satellite';

  @override
  String get coupleMap_mapView => 'Vue carte';

  @override
  String get coupleMap_storiesBoth => 'Stories : vous deux';

  @override
  String get coupleMap_storiesMine => 'Stories : les miennes';

  @override
  String coupleMap_storiesPartner(String name) {
    return 'Stories de $name';
  }

  @override
  String get coupleMap_recentre => 'Recentrer sur nous';

  @override
  String get coupleMap_list => 'Liste';

  @override
  String get coupleMap_zoomIn => 'Zoom avant';

  @override
  String get coupleMap_zoomOut => 'Zoom arrière';

  @override
  String get coupleMap_pinHint => 'Les stories que tu épingles depuis la caméra apparaissent ici';

  @override
  String get coupleMap_pinPaused => 'Ta zone est en pause';

  @override
  String get coupleMap_pinNearHome => 'Cela semble proche de ta zone d\'habitation';

  @override
  String get coupleMap_pinNotFound => 'Impossible de trouver ce lieu';

  @override
  String get coupleMap_pinAllow => 'Autorise la localisation pour Attune afin d\'épingler des lieux';

  @override
  String get coupleMap_pinTurnOn => 'Active la localisation pour épingler des lieux';

  @override
  String get coupleMap_pinFinding => 'Recherche de ce lieu…';

  @override
  String get coupleMap_asksLocation => 'Demande la localisation';

  @override
  String get coupleMap_opensSettings => 'Ouvre les Réglages';

  @override
  String get coupleMap_you => 'Toi';

  @override
  String get coupleMap_areaShared => 'Ta zone est partagée';

  @override
  String get coupleMap_onMap => 'Sur la carte';

  @override
  String get coupleMap_onOurMap => 'Sur notre carte';

  @override
  String get coupleMap_loadFailed => 'Impossible de charger ta carte. Réessaie.';

  @override
  String get coupleMap_loading => 'Chargement de ta carte…';

  @override
  String coupleMap_chipSemantics(String label) {
    return 'Partage : $label';
  }

  @override
  String get coupleMap_chipHint => 'Ouvre les réglages de partage';

  @override
  String get coupleMap_homeConfirmTitle => 'Utiliser l\'endroit où tu es en ce moment comme zone d\'habitation ?';

  @override
  String get coupleMap_homeConfirmBody => 'Elle reste sur ce téléphone. Les épingles proches sont désactivées par défaut.';

  @override
  String get coupleMap_useHere => 'Utiliser ici';

  @override
  String get coupleMap_cancel => 'Annuler';

  @override
  String get coupleMap_homeNotFound => 'Impossible de trouver où tu es. Réessaie.';

  @override
  String get coupleMap_removeAllTitle => 'Retirer tous tes lieux ?';

  @override
  String get coupleMap_removeAllBody => 'Tes stories restent.';

  @override
  String get coupleMap_removeAll => 'Tout retirer';

  @override
  String get coupleMap_untilTurnedOn => 'Jusqu\'à ce que tu le réactives';

  @override
  String get coupleMap_backNextOpen => 'Puis de retour à ta prochaine ouverture';

  @override
  String get coupleMap_shareArea => 'Partager ma zone approximative';

  @override
  String get coupleMap_shareAreaSub => 'Ton quartier, jamais ton adresse. Se met à jour quand tu ouvres Attune.';

  @override
  String get coupleMap_pause1 => 'Pause d\'1 heure';

  @override
  String get coupleMap_pause8 => 'Pause de 8 heures';

  @override
  String get coupleMap_pauseUntil => 'Pause jusqu\'à ma reprise';

  @override
  String get coupleMap_resume => 'Reprendre';

  @override
  String get coupleMap_pausedUntilResume => 'En pause jusqu\'à ta reprise';

  @override
  String get coupleMap_pauseNote => 'La pause vous masque l\'un à l\'autre. Personne n\'est prévenu.';

  @override
  String get coupleMap_warnHome => 'M\'avertir près de chez moi';

  @override
  String get coupleMap_warnHomeSub => 'Utilise l\'endroit où tu es maintenant. Conservé sur ce téléphone uniquement.';

  @override
  String get coupleMap_homeSet => 'Zone d\'habitation définie';

  @override
  String get coupleMap_homeSetSub => 'Les épingles proches sont désactivées par défaut';

  @override
  String get coupleMap_clearHome => 'Effacer la zone d\'habitation';

  @override
  String get coupleMap_clearHomeSub => 'L\'oublier sur ce téléphone';

  @override
  String get coupleMap_removeAllMine => 'Retirer tous mes lieux';

  @override
  String get coupleMap_removeAllMineSub => 'Tes stories restent';

  @override
  String get timeline_typeMilestone => 'Étape marquante';

  @override
  String get timeline_typeConflict => 'Conflit';

  @override
  String get timeline_typeHighlight => 'Temps fort';

  @override
  String get timeline_typeFirst => 'Première fois';

  @override
  String get timeline_typeAnniversary => 'Anniversaire de couple';

  @override
  String get timeline_typeWin => 'Victoire';

  @override
  String get timeline_logAMoment => 'Noter un moment';

  @override
  String timeline_editType(String type) {
    return 'Modifier : $type';
  }

  @override
  String get timeline_whatHappenedTitle => 'Que s\'est-il passé ?';

  @override
  String get timeline_hintMilestone => 'p. ex. Fiançailles, Emménagement ensemble';

  @override
  String get timeline_hintConflict => 'p. ex. Dispute sur nos projets, Désaccord sur l\'argent';

  @override
  String get timeline_hintHighlight => 'p. ex. Soirée en amoureux parfaite, Un fou rire';

  @override
  String get timeline_hintFirst => 'p. ex. Premier baiser, Premier voyage ensemble';

  @override
  String get timeline_hintAnniversary => 'p. ex. 1 an ensemble, Anniversaire de notre rencontre';

  @override
  String get timeline_hintDefault => 'Saisis un titre';

  @override
  String get timeline_you => 'Toi';

  @override
  String get timeline_partner => 'Partenaire';

  @override
  String timeline_storyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0';
  }

  @override
  String timeline_upcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à venir',
      one: 'À venir',
    );
    return '$_temp0';
  }

  @override
  String get timeline_allMonths => 'Tous les mois';

  @override
  String get timeline_reminderFailed => 'Impossible d\'ajouter ce rappel : réessaie depuis le Calendrier.';

  @override
  String get timeline_chooseType => 'Choisis le type de moment.';

  @override
  String get timeline_giveTitle => 'Donne-lui un titre.';

  @override
  String get timeline_saveFailed => 'Impossible d\'enregistrer ce moment. Réessaie.';

  @override
  String get timeline_revisitTitle => 'Nous rappeler d\'y revenir l\'an prochain ?';

  @override
  String get timeline_revisitBody => 'Nous vous le rappellerons à tous les deux autour de cette date chaque année.';

  @override
  String get timeline_revisitYes => 'L\'ajouter';

  @override
  String get timeline_revisitNo => 'Pas maintenant';

  @override
  String get timeline_whatKind => 'Quel type de moment ?';

  @override
  String get timeline_whenWasIt => 'C\'était quand ?';

  @override
  String get timeline_howDidItFeel => 'Qu\'as-tu ressenti ?';

  @override
  String get timeline_save => 'Enregistrer';

  @override
  String get timeline_whatHappened => 'Ce qui s\'est passé';

  @override
  String get timeline_whatHappenedSub => 'Un titre court que vous reconnaîtrez tous les deux. La note sert juste aux détails.';

  @override
  String get timeline_titleLabel => 'Titre';

  @override
  String get timeline_noteLabel => 'Note (facultative)';

  @override
  String get timeline_noteHint => 'Que s\'est-il passé ? Qu\'as-tu ressenti ?';

  @override
  String get timeline_when => 'Quand';

  @override
  String get timeline_whenSub => 'Le jour où c\'est arrivé. Cela peut remonter à des années.';

  @override
  String get timeline_dateLabel => 'Date';

  @override
  String get timeline_whoSees => 'Qui le voit';

  @override
  String get timeline_whoSeesSub => '« Rien que pour moi » le garde hors de la chronologie de ton partenaire. Cela t\'aide quand même à regarder en arrière.';

  @override
  String get timeline_justForMe => 'Rien que pour moi';

  @override
  String get timeline_howItFelt => 'Ce que tu as ressenti';

  @override
  String get timeline_howItFeltSub => 'Facultatif. Laisse vide si tu préfères ne pas le dire.';

  @override
  String get timeline_notSet => 'Non défini';

  @override
  String get timeline_moodDifficult => 'Difficile';

  @override
  String get timeline_moodAmazing => 'Merveilleux';

  @override
  String get timeline_typeScreenNote => 'Les moments que tu notes apparaissent dans votre chronologie partagée : ton partenaire les voit aussi. Un conflit peut rester rien que pour toi.';

  @override
  String get timeline_loadingMonth => 'Chargement de ce mois';

  @override
  String get timeline_today => 'Aujourd\'hui';

  @override
  String get timeline_tomorrow => 'Demain';

  @override
  String timeline_emptyMonth(String monthName) {
    return 'Rien en $monthName pour le moment.';
  }

  @override
  String get timeline_emptyMonthSub => 'Touche + pour ajouter un moment, un rappel ou un projet.';

  @override
  String timeline_thisWeek(String range) {
    return 'Cette semaine · $range';
  }

  @override
  String timeline_weekRange(int w, String range) {
    return 'Semaine $w · $range';
  }

  @override
  String get timeline_all => 'Tout';

  @override
  String timeline_week(int w) {
    return 'Semaine $w';
  }

  @override
  String timeline_emptyWeek(int week) {
    return 'Rien la semaine $week.';
  }

  @override
  String get timeline_noRelationship => 'Aucune relation active trouvée';

  @override
  String timeline_loadFailed(String error) {
    return 'Erreur de chargement du calendrier : $error';
  }

  @override
  String get timeline_momentSaved => 'Moment enregistré.';

  @override
  String get timeline_addCalendar => 'Ajouter au calendrier';

  @override
  String get timeline_addCalendarSub => 'Un moment à retenir : dîner à 19 h, le dentiste, un après-midi chargé';

  @override
  String get timeline_startPlan => 'Lancer un projet';

  @override
  String get timeline_startPlanSub => 'Listes, budget et compte à rebours, dans Planification';

  @override
  String get timeline_logAMomentSub => 'Une étape marquante, un conflit, un temps fort…';

  @override
  String get timeline_addReminder => 'Ajouter un rappel';

  @override
  String get timeline_addReminderSub => 'Un anniversaire de couple, un anniversaire, ou n\'importe quelle date';

  @override
  String get timeline_iNoticed => 'J\'ai remarqué…';

  @override
  String get timeline_iNoticedSub => 'Un merci pour quelque chose de précis';

  @override
  String get timeline_shareWin => 'Partager une victoire';

  @override
  String get timeline_shareWinSub => 'Une bonne nouvelle, grande ou petite';

  @override
  String timeline_addToDay(String date) {
    return 'Ajouter au $date';
  }

  @override
  String get timeline_legendStory => 'Story';

  @override
  String get timeline_legendUpcoming => 'À venir';

  @override
  String get timeline_addToThisDay => 'Ajouter à ce jour';

  @override
  String get timeline_whatsOn => 'Au programme';

  @override
  String get timeline_dayEmpty => 'Aucun moment ni projet ce jour-là.';

  @override
  String get timeline_loadingDay => 'Chargement de ce jour';

  @override
  String get timeline_loadingStories => 'Chargement des stories';

  @override
  String get timeline_dayStoriesFailed => 'Impossible de charger les stories de ce jour.';

  @override
  String get timeline_retry => 'Réessayer';

  @override
  String get timeline_monthStoriesFailed => 'Impossible de charger les stories de ce mois.';

  @override
  String get timeline_loadingMonthStories => 'Chargement des stories de ce mois';

  @override
  String get timeline_edit => 'Modifier';

  @override
  String get timeline_delete => 'Supprimer';

  @override
  String get timeline_onlyYou => 'Toi seul·e peux voir ceci';

  @override
  String get timeline_mood => 'Humeur :';

  @override
  String timeline_loggedBy(String loggedByName) {
    return 'Noté par : $loggedByName';
  }

  @override
  String get timeline_listEmptyTitle => 'L\'histoire de votre relation commence ici.';

  @override
  String get timeline_listEmptySub => 'Note ton premier moment : une étape marquante, un temps fort, ou même un conflit que vous avez surmonté ensemble.';

  @override
  String timeline_storiesFromDay(String label) {
    return 'Stories de ce jour, $label';
  }

  @override
  String get timeline_storiesWord => 'Stories';

  @override
  String get opinions_opinionWord => 'Avis';

  @override
  String get opinions_report => 'Signaler';

  @override
  String get opinions_hide => 'Masquer cet avis';

  @override
  String get opinions_hideSub => 'Tu ne le verras plus dans tes fils';

  @override
  String get opinions_mute => 'Mettre cette personne en sourdine';

  @override
  String get opinions_muteSub => 'Ne plus voir ses avis';

  @override
  String get opinions_edit => 'Modifier';

  @override
  String get opinions_editSub => 'Dans les 15 minutes suivant la publication';

  @override
  String get opinions_copyText => 'Copier le texte';

  @override
  String get opinions_copied => 'Copié dans le presse-papiers';

  @override
  String get opinions_delete => 'Supprimer';

  @override
  String get opinions_reportThisOpinion => 'Signaler cet avis';

  @override
  String get opinions_reportThanks24 => 'Merci. Nous l\'examinerons dans les 24 heures.';

  @override
  String get opinions_unavailable => 'Cet avis n\'est pas disponible.';

  @override
  String get opinions_tabOpinions => 'Avis';

  @override
  String get opinions_tabReposts => 'Republications';

  @override
  String get opinions_tabBookmarks => 'Favoris';

  @override
  String get opinions_signInNeeded => 'Connecte-toi pour effectuer cette action';

  @override
  String get opinions_following => 'Tu suis cette personne.';

  @override
  String get opinions_unfollowFailed => 'Impossible de ne plus suivre.';

  @override
  String get opinions_followFailed => 'Impossible de suivre.';

  @override
  String get opinions_unfollow => 'Ne plus suivre';

  @override
  String get opinions_follow => 'Suivre';

  @override
  String get opinions_profileEmptyMine => 'Tu n\'as encore publié aucun avis';

  @override
  String get opinions_noOpinionsYet => 'Aucun avis pour le moment';

  @override
  String get opinions_nothingReposted => 'Rien n\'a encore été republié';

  @override
  String get opinions_nothingRepostedSub => 'Touche l\'icône de répétition sur un avis pour le republier et le garder ici.';

  @override
  String get opinions_nothingSaved => 'Rien d\'enregistré pour le moment';

  @override
  String get opinions_nothingSavedSub => 'Touche le marque-page sur un avis pour le garder ici et le retrouver plus tard.';

  @override
  String get opinions_commentEditClosed => 'Ce commentaire ne peut plus être modifié : le délai de 15 minutes est écoulé.';

  @override
  String get opinions_commentLength => 'Un commentaire doit contenir entre 1 et 5000 caractères.';

  @override
  String get opinions_editSaveFailed => 'Impossible d\'enregistrer cette modification.';

  @override
  String get opinions_deleteCommentTitle => 'Supprimer ce commentaire ?';

  @override
  String get opinions_cannotUndo => 'Cette action est irréversible.';

  @override
  String opinions_postCommentFailed(String e) {
    return 'Impossible de publier le commentaire : $e';
  }

  @override
  String get opinions_noComments => 'Aucun commentaire pour le moment';

  @override
  String get opinions_noCommentsSub => 'Qu\'en penses-tu ? N\'hésite pas à donner ton avis';

  @override
  String get opinions_replyingTo => 'En réponse à';

  @override
  String get opinions_addComment => 'Ajouter un commentaire…';

  @override
  String get opinions_seeMore => 'Voir plus';

  @override
  String get opinions_cancel => 'Annuler';

  @override
  String get opinions_saving => 'Enregistrement…';

  @override
  String get opinions_save => 'Enregistrer';

  @override
  String get opinions_reply => 'Répondre';

  @override
  String get opinions_likeFailed => 'Impossible de mettre à jour ton j\'aime.';

  @override
  String get opinions_reportThisComment => 'Signaler ce commentaire';

  @override
  String get opinions_all => 'Tout';

  @override
  String get opinions_discoverEmptySub => 'Sois la première personne à partager ce que tu penses';

  @override
  String get opinions_writeFirst => 'Écris ton premier avis';

  @override
  String get opinions_editOpinion => 'Modifier l\'avis';

  @override
  String get opinions_editHint => 'Dis ce que tu penses…';

  @override
  String get opinions_editRule => 'Les modifications sont possibles dans les 15 minutes suivant la publication. Les publications modifiées affichent la mention « modifié ».';

  @override
  String get opinions_postEditClosed => 'Cette publication ne peut plus être modifiée : le délai de 15 minutes est écoulé.';

  @override
  String get opinions_opinionLength => 'Ton avis doit contenir entre 1 et 5000 caractères.';

  @override
  String opinions_charsLeft(int remaining) {
    return '$remaining caractères restants';
  }

  @override
  String get opinions_followingLoggedOutTitle => 'Aucun avis';

  @override
  String get opinions_followingLoggedOutSub => 'Connecte-toi pour voir les avis des personnes que tu suis';

  @override
  String get opinions_followingEmpty => 'Tu ne suis encore personne';

  @override
  String get opinions_followingEmptySub => 'Va dans Découvrir pour trouver des voix qui te parlent';

  @override
  String get opinions_mutedTitle => 'En sourdine';

  @override
  String get opinions_noOneMuted => 'Personne en sourdine';

  @override
  String get opinions_noOneMutedSub => 'Mets quelqu\'un en sourdine depuis le menu de son avis pour ne plus voir ses publications dans tes fils.';

  @override
  String opinions_mutedWhen(String mutedAt) {
    return 'Mis en sourdine $mutedAt';
  }

  @override
  String get opinions_unmute => 'Réactiver';

  @override
  String get opinions_unmuted => 'Sourdine retirée. Ses publications peuvent de nouveau apparaître.';

  @override
  String get opinions_unmuteFailed => 'Impossible de retirer la sourdine de cette personne.';

  @override
  String get opinions_needPhonePost => 'Continue avec un numéro de téléphone depuis Discussion pour publier un avis.';

  @override
  String get opinions_needPhoneQuote => 'Continue avec un numéro de téléphone depuis Discussion pour citer des avis.';

  @override
  String opinions_postFailed(String e) {
    return 'Impossible de publier : $e';
  }

  @override
  String get opinions_post => 'Publier';

  @override
  String get opinions_composeHint => 'À quoi penses-tu ?';

  @override
  String get opinions_shareHonestly => 'Partage en toute sincérité';

  @override
  String get opinions_shareHonestlySub => 'Les Avis forment un fil public de pensées sincères sur les relations et les rencontres. Ajoute des tags pour que les personnes qui vivent la même chose puissent le trouver.';

  @override
  String get opinions_anonymous => 'Anonyme par conception';

  @override
  String get opinions_anonymousSub => 'Les autres ne voient que ton pseudo et ton statut de relation au moment où tu publies, jamais ton nom ni ta photo. Évite les détails qui pourraient t\'identifier, toi ou ton partenaire.';

  @override
  String get opinions_quotes => 'Citations';

  @override
  String get opinions_engagement => 'Interactions';

  @override
  String get opinions_noQuotes => 'Aucune citation pour le moment';

  @override
  String get opinions_noQuotesSub => 'Quand quelqu\'un cite cet avis pour y ajouter sa pensée, cela apparaît ici.';

  @override
  String get opinions_noReposts => 'Aucune republication pour le moment';

  @override
  String get opinions_noRepostsSub => 'Quand quelqu\'un republie cet avis, cela apparaît ici.';

  @override
  String get opinions_addTooltip => 'Ajouter un avis';

  @override
  String get opinions_tags => 'Tags';

  @override
  String get opinions_tabFollowing => 'Abonnements';

  @override
  String get opinions_tabDiscover => 'Découvrir';

  @override
  String get opinions_quoteTitle => 'Citer l\'avis';

  @override
  String get opinions_quoteHint => 'Ajoute ton point de vue…';

  @override
  String opinions_followingTag(String tag) {
    return 'Tu suis #$tag.';
  }

  @override
  String get opinions_unfollowTagFailed => 'Impossible de ne plus suivre ce tag.';

  @override
  String get opinions_followTagFailed => 'Impossible de suivre ce tag.';

  @override
  String opinions_noTagged(String tag) {
    return 'Aucun avis avec le tag #$tag';
  }

  @override
  String get opinions_noTaggedSub => 'Ajoute ce tag à un avis quand tu publies pour lancer le mouvement.';

  @override
  String get opinions_findByTag => 'Trouver des avis avec un tag';

  @override
  String get opinions_noMatchingTag => 'Aucun tag correspondant';

  @override
  String get opinions_noMatchingTagSub => 'Les tags forment une liste fixe : seuls ces sujets existent.';

  @override
  String get opinions_hidden => 'Masqué. Tu ne le verras plus.';

  @override
  String get opinions_hideFailed => 'Impossible de le masquer.';

  @override
  String get opinions_muted => 'Tu ne verras plus les publications de cette personne.';

  @override
  String get opinions_muteFailed => 'Impossible de mettre cette personne en sourdine.';

  @override
  String get opinions_unsaveFailed => 'Impossible de le retirer des favoris.';

  @override
  String get opinions_saveFailed => 'Impossible de l\'enregistrer.';

  @override
  String get opinions_repostOwn => 'Tu ne peux pas republier ton propre avis.';

  @override
  String get opinions_unrepostFailed => 'Impossible d\'annuler cette republication.';

  @override
  String get opinions_repostFailed => 'Impossible de le republier.';

  @override
  String get opinions_reactOwn => 'Tu ne peux pas réagir à ton propre avis.';

  @override
  String get opinions_someone => 'Quelqu\'un';

  @override
  String get opinions_quotedGone => 'Cet avis n\'est plus disponible';

  @override
  String opinions_followersSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' abonnés',
      one: ' abonné',
    );
    return '$_temp0';
  }

  @override
  String opinions_commentsSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' commentaires',
      one: ' commentaire',
    );
    return '$_temp0';
  }

  @override
  String opinions_agoWeeks(int n) {
    return 'il y a $n sem';
  }

  @override
  String opinions_agoDays(int n) {
    return 'il y a $n j';
  }

  @override
  String opinions_agoHours(int n) {
    return 'il y a $n h';
  }

  @override
  String opinions_agoMinutes(int n) {
    return 'il y a $n min';
  }

  @override
  String get opinions_justNow => 'à l\'instant';

  @override
  String get opinions_reasonRealPerson => 'Identifie une personne réelle';

  @override
  String get opinions_reasonHarmful => 'Contenu nuisible ou dangereux';

  @override
  String get opinions_reasonExplicit => 'Contenu sexuel explicite';

  @override
  String get opinions_reasonHate => 'Discours haineux ou discrimination';

  @override
  String get opinions_reasonSpam => 'Spam';

  @override
  String get opinions_reasonOther => 'Autre';

  @override
  String get stories_prepTooLong => 'Cette vidéo dure plus d\'une minute.';

  @override
  String get stories_prepTooShort => 'Cette vidéo est trop courte. Maintiens un peu plus longtemps.';

  @override
  String stories_prepCouldntPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Cette photo n\'a pas pu être préparée. Réessaie.',
        'other': 'Cette vidéo n\'a pas pu être préparée. Réessaie.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepNotSavedTry(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Cette photo n\'a pas été enregistrée. Réessaie.',
        'other': 'Cette vidéo n\'a pas été enregistrée. Réessaie.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntRead(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Cette photo n\'a pas pu être lue. Réessaie.',
        'other': 'Cette vidéo n\'a pas pu être lue. Réessaie.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntSave(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Cette photo n\'a pas pu être enregistrée. Réessaie.',
        'other': 'Cette vidéo n\'a pas pu être enregistrée. Réessaie.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_placeDropped => 'Partagé sans lieu. Nous n\'avons pas pu trouver où tu es à temps.';

  @override
  String get stories_signInToShare => 'Reconnecte-toi pour partager une story.';

  @override
  String get stories_couldNotPost => 'Cela n\'a pas pu être publié.';

  @override
  String stories_retryPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Impossible de préparer cette photo. Touche Partager pour réessayer.',
        'other': 'Impossible de préparer cette vidéo. Touche Partager pour réessayer.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_noticePlaceDropped => 'Ta story a été partagée sans lieu. Nous n\'avons pas pu trouver où tu es à temps.';

  @override
  String get stories_noticeTooLong => 'Ta story n\'a pas été partagée. Cette vidéo dure plus d\'une minute. Prends-en une plus courte pour la partager.';

  @override
  String get stories_noticeTooShort => 'Ta story n\'a pas été partagée. Cette vidéo était trop courte. Maintiens un peu plus longtemps la prochaine fois.';

  @override
  String stories_noticePrepared(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Ta story n\'a pas été partagée. Cette photo n\'a pas pu être préparée. Reprends-la pour la partager.',
        'other': 'Ta story n\'a pas été partagée. Cette vidéo n\'a pas pu être préparée. Reprends-la pour la partager.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSaved(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Ta story n\'a pas été partagée. Cette photo n\'a pas été enregistrée. Reprends-la pour la partager.',
        'other': 'Ta story n\'a pas été partagée. Cette vidéo n\'a pas été enregistrée. Reprends-la pour la partager.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeUnreadable(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Ta story n\'a pas été partagée. Cette photo n\'a pas pu être lue. Reprends-la pour la partager.',
        'other': 'Ta story n\'a pas été partagée. Cette vidéo n\'a pas pu être lue. Reprends-la pour la partager.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSavedAfter(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Ta story n\'a pas été partagée. Cette photo n\'a pas pu être enregistrée. Reprends-la pour la partager.',
        'other': 'Ta story n\'a pas été partagée. Cette vidéo n\'a pas pu être enregistrée. Reprends-la pour la partager.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeOther(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Ta story n\'a pas été partagée. Un problème est survenu lors de la préparation de cette photo. Reprends-la pour la partager.',
        'other': 'Ta story n\'a pas été partagée. Un problème est survenu lors de la préparation de cette vidéo. Reprends-la pour la partager.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outMissing(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Cette photo n\'est plus sur ce téléphone.',
        'other': 'Cette vidéo n\'est plus sur ce téléphone.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outTooLarge(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Cette photo est trop volumineuse pour être publiée.',
        'other': 'Cette vidéo est trop volumineuse pour être publiée.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outRejected(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Cette photo ne peut pas être publiée.',
        'other': 'Cette vidéo ne peut pas être publiée.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outForbidden => 'Tu ne peux plus publier dans cette story.';

  @override
  String stories_outInvalid(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Cette photo n\'a pas pu être publiée.',
        'other': 'Cette vidéo n\'a pas pu être publiée.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outSlow(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Ta connexion était trop lente pour publier cette photo. Réessaie en Wi-Fi.',
        'other': 'Ta connexion était trop lente pour publier cette vidéo. Réessaie en Wi-Fi.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outSignIn => 'Reconnecte-toi pour publier ta story.';

  @override
  String get stories_outDefault => 'Ta story n\'a pas pu être publiée.';

  @override
  String get stories_pendingStuck => 'Nous essayons toujours de publier ta story. Elle l\'est peut-être déjà : vérifie ta story.';

  @override
  String get stories_pendingWaiting => 'En attente de connexion. Ta story sera publiée dès que tu seras de nouveau en ligne.';

  @override
  String get stories_posting => 'Publication de ta story…';

  @override
  String get stories_ringAdd => 'Ajouter à ta story';

  @override
  String stories_ringMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return 'Ta story, $_temp0';
  }

  @override
  String stories_ringPostingCount(int posted) {
    return 'Ta story, publication en cours, $posted publiés';
  }

  @override
  String get stories_ringPosting => 'Ta story, publication en cours';

  @override
  String stories_ringPartnerAllSeen(String name, int active) {
    String _temp0 = intl.Intl.pluralLogic(
      active,
      locale: localeName,
      other: '$active éléments',
      one: '1 élément',
    );
    return 'Story de $name, $_temp0, tout vu';
  }

  @override
  String stories_ringPartnerNew(String name, int fresh, int active) {
    return 'Story de $name, $fresh nouveaux sur $active';
  }

  @override
  String stories_dayRingMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return 'Tes stories de ce jour, $_temp0';
  }

  @override
  String stories_dayRingPartner(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return 'Stories de $name de ce jour, $_temp0';
  }

  @override
  String stories_dayRingPartnerUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return 'Stories de ton partenaire de ce jour, $_temp0';
  }

  @override
  String get stories_ringsOffline => 'Tu es hors ligne';

  @override
  String get stories_ringsRefreshFailed => 'Impossible d\'actualiser tes stories';

  @override
  String get stories_ringsLoadFailed => 'Impossible de charger tes stories';

  @override
  String get stories_ringsShowingLast => 'Affichage des dernières vues par ce téléphone.';

  @override
  String get stories_ringsTryAgain => 'Réessaie dans un instant.';

  @override
  String get stories_ringsLoadOnline => 'Elles se chargeront quand tu seras de nouveau en ligne.';

  @override
  String get stories_stillPosting => 'Publication en cours. Elle sera là dans un instant.';

  @override
  String stories_orphaned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories d\'une relation précédente n\'ont pas pu être publiées.',
      one: 'Une story d\'une relation précédente n\'a pas pu être publiée.',
    );
    return '$_temp0';
  }

  @override
  String stories_countStories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0';
  }

  @override
  String get stories_pastOpenAgain => 'Cet espace est de nouveau ouvert. Supprime-les depuis le calendrier.';

  @override
  String get stories_pastDeleteFailed => 'Impossible de supprimer. Réessaie.';

  @override
  String get stories_pastDeleteOffline => 'Impossible de supprimer. Vérifie ta connexion, puis réessaie.';

  @override
  String get stories_pastTitle => 'Tes stories des chapitres passés';

  @override
  String stories_pastSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0 que toi seul·e peux voir et supprimer';
  }

  @override
  String get stories_pastIntro => 'Stories que tu as publiées dans un espace partagé en pause ou terminé. Personne ne peut les voir maintenant. Elles restent jusqu\'à ce que tu les supprimes ; un espace terminé est supprimé, avec ses stories, 12 mois après sa fermeture.';

  @override
  String get stories_loadingYours => 'Chargement de tes stories';

  @override
  String get stories_loadYoursFailed => 'Impossible de charger tes stories.';

  @override
  String get stories_tryAgain => 'Réessayer';

  @override
  String get stories_pastNothingLeft => 'Il ne reste plus rien ici.';

  @override
  String get stories_pastScreenTitle => 'Stories des chapitres passés';

  @override
  String get stories_pastDeleteTitle => 'Supprimer ces stories ?';

  @override
  String stories_pastDeleteCanDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tes $count stories de cet espace seront supprimées définitivement.',
      one: 'Ta story de cet espace sera supprimée définitivement.',
    );
    return '$_temp0 Si tu veux en garder une copie, télécharge d\'abord tes données.';
  }

  @override
  String stories_pastDeleteNoDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tes $count stories de cet espace seront supprimées définitivement.',
      one: 'Ta story de cet espace sera supprimée définitivement.',
    );
    return 'Elles ne peuvent plus être téléchargées. $_temp0';
  }

  @override
  String get stories_delete => 'Supprimer';

  @override
  String get stories_pastDeleted => 'Supprimé.';

  @override
  String stories_pastNotAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories restent',
      one: '1 story reste',
    );
    return 'Tout n\'est pas supprimé : $_temp0. Réessaie.';
  }

  @override
  String get stories_pastDeleteOneTitle => 'Supprimer cette story ?';

  @override
  String get stories_pastDeleteOneBody => 'Elle sera supprimée définitivement.';

  @override
  String stories_pastRange(String first, String last) {
    return 'Du $first au $last';
  }

  @override
  String get stories_pastDeleting => 'Suppression…';

  @override
  String stories_pastDeleteAll(int count) {
    return 'Tout supprimer ($count)';
  }

  @override
  String get stories_pastDeletingSem => 'Suppression de tes stories';

  @override
  String stories_pastDeleteAllSem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'les $count stories',
      one: '1 story',
    );
    return 'Supprimer $_temp0';
  }

  @override
  String get stories_hideThem => 'Les masquer';

  @override
  String get stories_seeThem => 'Les voir';

  @override
  String get stories_couldntLoadThem => 'Impossible de les charger.';

  @override
  String get stories_video => 'Vidéo';

  @override
  String get stories_photo => 'Photo';

  @override
  String get stories_deleting => 'Suppression';

  @override
  String stories_pastDeleteItem(String kind, String date) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'video': 'Supprimer la vidéo du $date',
        'other': 'Supprimer la photo du $date',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_chapterPaused => 'Un espace en pause';

  @override
  String get stories_chapterClosed => 'Un espace fermé';

  @override
  String stories_chapterEnded(String date) {
    return 'Un espace terminé le $date';
  }

  @override
  String stories_discardTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Abandonner cette photo ?',
        'other': 'Abandonner cette vidéo ?',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_discardBody => 'Elle n\'a pas été partagée.';

  @override
  String get stories_keep => 'Garder';

  @override
  String get stories_discard => 'Abandonner';

  @override
  String get stories_camSaveFailed => 'Impossible de l\'enregistrer. Réessaie.';

  @override
  String get stories_replyStillHere => 'Cette story n\'est plus disponible. Ta réponse est toujours là.';

  @override
  String stories_progressOf(int current, int total) {
    return 'Story $current sur $total';
  }

  @override
  String get stories_paused => 'En pause';

  @override
  String get stories_playing => 'Lecture';

  @override
  String get stories_deleteStoryTitle => 'Supprimer cette story ?';

  @override
  String get stories_deleteStoryBody => 'Elle sera retirée définitivement de la série et du calendrier. Cette action est irréversible.';

  @override
  String get stories_cancel => 'Annuler';

  @override
  String get stories_deleteFailed => 'Impossible de supprimer cette story.';

  @override
  String get stories_removePlaceTitle => 'Retirer de notre carte ?';

  @override
  String get stories_removePlaceBody => 'La story reste. Son lieu est retiré définitivement.';

  @override
  String get stories_remove => 'Retirer';

  @override
  String get stories_removePlaceFailed => 'Impossible de retirer le lieu. Réessaie.';

  @override
  String get stories_replySent => 'Réponse envoyée';

  @override
  String get stories_replyFailed => 'Impossible d\'envoyer ta réponse.';

  @override
  String get stories_you => 'Toi';

  @override
  String get stories_partner => 'Partenaire';

  @override
  String get stories_removeFromMap => 'Retirer de la carte';

  @override
  String get stories_deleteStory => 'Supprimer cette story';

  @override
  String get stories_closeStory => 'Fermer la story';

  @override
  String get stories_replyHint => 'Répondre à la story…';

  @override
  String get stories_sendReply => 'Envoyer la réponse';

  @override
  String get stories_viewer => 'Lecteur de stories';

  @override
  String get stories_viewerHintIos => 'Balaie vers le haut ou vers la droite pour la story suivante, vers le bas ou vers la gauche pour la précédente. Pour mettre en pause ou lire, utilise l\'action Mettre la story en pause.';

  @override
  String get stories_viewerHintOther => 'Balaie vers le haut ou vers la droite pour la story suivante, vers le bas ou vers la gauche pour la précédente. Touche deux fois et maintiens pour mettre en pause ou lire.';

  @override
  String get stories_playStory => 'Lire la story';

  @override
  String get stories_pauseStory => 'Mettre la story en pause';

  @override
  String get stories_loadStoryFailed => 'Impossible de charger cette story.';

  @override
  String get stories_retry => 'Réessayer';

  @override
  String get stories_next => 'Suivant';

  @override
  String get stories_noneToShow => 'Aucune story à afficher.';

  @override
  String get stories_alreadyPosted => 'Elle est déjà publiée. Tu peux la supprimer depuis ta story.';

  @override
  String get stories_mayHavePosted => 'Elle est peut-être déjà publiée : vérifie ta story.';

  @override
  String get stories_discardStuckBody => 'Elle est peut-être déjà publiée. Vérifie d\'abord ta story. Si ce n\'est pas le cas, elle ne pourra pas être récupérée.';

  @override
  String get stories_cancelStoryTitle => 'Annuler cette story ?';

  @override
  String get stories_cancelStoryBody => 'Elle n\'a pas encore été publiée.';

  @override
  String get stories_keepPosting => 'Continuer la publication';

  @override
  String get stories_cancelStory => 'Annuler la story';

  @override
  String get stories_discardNotPosted => 'Elle n\'a pas été publiée et ne pourra pas être récupérée.';

  @override
  String get stories_discardOneTitle => 'Abandonner cette story ?';

  @override
  String get stories_discardManyTitle => 'Abandonner ces stories ?';

  @override
  String get stories_discardManyBody => 'Elles n\'ont pas été publiées et ne pourront pas être récupérées.';

  @override
  String get stories_justNow => 'À l\'instant';

  @override
  String stories_minutesShort(int n) {
    return '$n min';
  }

  @override
  String stories_hoursShort(int n) {
    return '$n h';
  }

  @override
  String get stories_seen => 'Vue';

  @override
  String stories_seenBy(String name) {
    return 'Vue par $name';
  }

  @override
  String get stories_reviewPhoto => 'Ta photo, pas encore partagée';

  @override
  String get stories_reviewVideo => 'Ta vidéo, pas encore partagée';

  @override
  String get stories_retake => 'Reprendre';

  @override
  String get stories_share => 'Partager';

  @override
  String get stories_sharing => 'Partage…';

  @override
  String stories_spokenPostedDateTime(String date, String time) {
    return 'publiée le $date à $time';
  }

  @override
  String stories_spokenPostedAt(String time) {
    return 'publiée à $time';
  }

  @override
  String get stories_spokenJustNow => 'à l\'instant';

  @override
  String stories_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count minutes',
      one: 'il y a 1 minute',
    );
    return '$_temp0';
  }

  @override
  String stories_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count heures',
      one: 'il y a 1 heure',
    );
    return '$_temp0';
  }

  @override
  String get stories_ok => 'OK';

  @override
  String get ai_ideas => 'Idées';

  @override
  String get ai_nearby => 'À proximité';

  @override
  String get ai_justMe => 'Juste moi';

  @override
  String get ai_bothOfUs => 'Nous deux';

  @override
  String get ai_start => 'Commencer';

  @override
  String get ai_approveAndStart => 'Approuver et commencer';

  @override
  String get ai_reviewAgain => 'Revoir';

  @override
  String get ai_checkAgain => 'Vérifier à nouveau';

  @override
  String get ai_shareToChat => 'Partager dans la discussion';

  @override
  String get ai_shareWithPartner => 'Partager avec ton partenaire';

  @override
  String get ai_discard => 'Abandonner';

  @override
  String get ai_endSession => 'Terminer la séance';

  @override
  String get ai_includeRecent => 'Inclure les messages récents';

  @override
  String get ai_shortened => 'Raccourci';

  @override
  String get ai_waitingPartnerApprove => 'En attente de l\'approbation de ton partenaire.';

  @override
  String get ai_contextChanged => 'Le contexte a changé. Revois-le avant de commencer.';

  @override
  String get ai_emptyTranscript => 'Rien ici pour le moment. Demande quelque chose ci-dessous.';

  @override
  String get ai_sessionEnded => 'Cette séance est terminée.';

  @override
  String get ai_sessionsUnavailable => 'Les séances ne sont pas disponibles pour le moment.';

  @override
  String get ai_genericRedirect => 'Je peux t\'aider avec des idées ou des lieux à proximité. Tu veux essayer l\'un des deux ?';

  @override
  String get ai_supportResources => 'Ressources d\'aide';

  @override
  String get ai_ok => 'OK';

  @override
  String get ai_whatKind => 'Quel type ?';

  @override
  String get ai_whoCanSee => 'Qui peut le voir ?';

  @override
  String get ai_reviewWhatAttuneSees => 'Revois ce qu\'Attune verra';

  @override
  String get ai_onlyYouCanSee => 'Toi seul·e peux voir ceci';

  @override
  String get ai_askForSomething => 'Demande quelque chose';

  @override
  String get ai_draftExpired => 'Cette suggestion a expiré : redemande';

  @override
  String get ai_nearbyDisclosure => 'Attune utilisera ta position approximative pour suggérer des lieux à proximité. Elle n\'est utilisée que pour cette demande et n\'est pas conservée.';

  @override
  String get ai_allow => 'Autoriser';

  @override
  String get ai_anythingSpecific => 'Quelque chose de précis ? (facultatif)';

  @override
  String get ai_ideasHint => 'p. ex. quelque chose de tranquille, en intérieur';

  @override
  String get ai_generate => 'Générer';

  @override
  String get ai_privatePreview => 'Aperçu privé : toi seul·e peux le voir';

  @override
  String get ai_shareInChat => 'Partager dans la discussion';

  @override
  String get ai_editAsMine => 'Modifier comme mon message';

  @override
  String get ai_close => 'Fermer';

  @override
  String get ai_getIdeas => 'Obtenir des idées';

  @override
  String get ai_uncertaintyFraming => 'Attune ne peut pas savoir ce que ton partenaire voulait dire. Ce sont des lectures possibles, pas une réponse.';

  @override
  String get ai_cannotReadMessage => 'Attune ne peut pas proposer de lecture de ce message.';

  @override
  String get ai_understandFooter => 'Ce sont des suppositions faites à partir des seuls mots. Seule la personne concernée sait ce qu\'elle voulait dire. Si cela touche à la confiance, un regard extérieur formé aide davantage qu\'une lecture.';

  @override
  String get ai_possibleWaysToRead => 'Façons possibles de comprendre ceci';

  @override
  String get ai_readCleared => 'Cette lecture a été effacée quand tu as quitté Attune, pour la garder privée.';

  @override
  String get ai_readItAgain => 'Relire';

  @override
  String get ai_possibleReadings => 'Lectures possibles';

  @override
  String get ai_youCouldSay => 'Tu pourrais dire';

  @override
  String get ai_safetyResources => 'Ressources de sécurité';

  @override
  String get ai_trainedPerspective => 'Un regard extérieur formé';

  @override
  String get ai_shippedSafetyLine => 'Si quelque chose ne te semble pas sûr, ces contacts et ces ressources de planification peuvent être utiles.';

  @override
  String get ai_boundaryLine => 'Un non se suffit à lui-même. Si tu veux mieux comprendre, demande à la personne quand vous êtes tous les deux calmes.';

  @override
  String get ai_seeSupportOptions => 'Voir les options d\'aide';

  @override
  String get ai_partnerStruggling => 'Quand ton partenaire traverse une période difficile';

  @override
  String get ai_supporterDraft => '[DRAFT] Si cette personne risque d\'être en danger en ce moment, appelle ton numéro d\'urgence local, ou reste avec elle et fais venir de l\'aide.';

  @override
  String get ai_writerDraft => '[DRAFT] On dirait que tu traverses quelque chose de difficile. Tu n\'as pas à y faire face seul·e.';

  @override
  String get ai_askAttune => 'Demander à Attune';

  @override
  String get ai_askLoadError => 'Impossible de charger Demander à Attune pour le moment.';

  @override
  String get ai_bothMustAgree => 'Les deux partenaires doivent être d\'accord avant que l\'un ou l\'autre puisse utiliser Demander à Attune.';

  @override
  String get ai_reviewContinue => 'Revoir et continuer';

  @override
  String get ai_waitingPartnerConsent => 'En attente du consentement de ton partenaire';

  @override
  String get ai_getIdeasSubtitle => 'Crée des suggestions que tu peux prévisualiser et choisir de partager.';

  @override
  String get ai_possibleWaysSubtitle => 'Privé, rien que pour toi. Attune ne peut pas savoir ce que ton partenaire voulait dire.';

  @override
  String get ai_ideasSubtitle => 'Trouve des thèmes de soirées, des activités, des cadeaux.';

  @override
  String get ai_nearbySubtitle => 'Trouve de vrais lieux autour d\'un endroit que tu choisis.';

  @override
  String get ai_consentTitle => 'Assistance par IA';

  @override
  String get ai_consentLoadError => 'Impossible de charger les réglages de l\'assistance par IA pour le moment.';

  @override
  String get ai_consentRecordError => 'Impossible d\'enregistrer ton consentement. Réessaie.';

  @override
  String get ai_consentWithdrawError => 'Impossible de retirer le consentement. Réessaie.';

  @override
  String get ai_withdrawTitle => 'Retirer le consentement à l\'assistance par IA ?';

  @override
  String get ai_withdrawMessage => 'Ni toi ni ton partenaire ne pourrez utiliser Demander à Attune tant que le consentement n\'aura pas été de nouveau donné.';

  @override
  String get ai_withdraw => 'Retirer';

  @override
  String get ai_cancel => 'Annuler';

  @override
  String get ai_consentDisclosure => 'Demander à Attune envoie le texte du message que tu choisis, et ta réponse si tu en envoies une, à un fournisseur d\'IA tiers afin qu\'il puisse générer des idées ou une lecture privée d\'un message. Ce texte n\'est jamais utilisé pour entraîner les modèles du fournisseur, et il n\'est pas conservé par le fournisseur au-delà de ce qui est nécessaire pour renvoyer le résultat. Les deux partenaires de cette relation doivent être d\'accord avant que l\'un ou l\'autre puisse utiliser Demander à Attune sur n\'importe quel message.';

  @override
  String ai_policyVersion(String version) {
    return 'Version de la politique $version';
  }

  @override
  String get ai_decline => 'Refuser';

  @override
  String get ai_iUnderstand => 'J\'ai compris';

  @override
  String get ai_youGrantedConsent => 'Tu as donné ton consentement.';

  @override
  String get ai_withdrawConsent => 'Retirer le consentement';

  @override
  String get ai_attuneSuggestion => 'Suggestion d\'Attune';

  @override
  String get ai_placesByMapbox => 'Lieux par Mapbox';

  @override
  String get ai_addedToPlanning => 'Ajouté à Planification';

  @override
  String get ai_addEventToPlanning => 'Ajouter l\'événement à Planification';

  @override
  String get ai_addTaskToPlanning => 'Ajouter la tâche à Planification';

  @override
  String get ai_errApprovalRequired => 'Approuve le contexte avant de demander quelque chose.';

  @override
  String get ai_errBusy => 'Déjà en cours de traitement : patiente un instant.';

  @override
  String get ai_errRequestConflict => 'Cette demande a déjà été envoyée avec des détails différents.';

  @override
  String get ai_errLimitReached => 'Tu as atteint la limite pour le moment : réessaie plus tard.';

  @override
  String ai_errTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Réessaie dans $seconds secondes.',
      one: 'Réessaie dans 1 seconde.',
    );
    return '$_temp0';
  }

  @override
  String get ai_errTryAgainLater => 'Réessaie plus tard.';

  @override
  String get ai_errConsentWaiting => 'En attente du consentement de ton partenaire.';

  @override
  String get ai_errSessionGone => 'Cette séance n\'est plus disponible.';

  @override
  String get ai_errContextTooLarge => 'Le contexte est trop long : désactive les messages récents et réessaie.';

  @override
  String get ai_errOverloaded => 'Attune est très sollicité : réessaie dans un instant.';

  @override
  String get ai_errLocationNeeded => 'La position est nécessaire pour les lieux à proximité.';

  @override
  String get ai_errLocationStale => 'Cette position est trop ancienne : réessaie.';

  @override
  String get ai_errRequestFailed => 'Cela n\'a pas abouti : réessaie.';

  @override
  String get ai_errProviderUnreachable => 'Attune n\'a pas pu joindre son fournisseur : réessaie.';

  @override
  String get ai_errResultGone => 'Ce résultat n\'est plus disponible.';

  @override
  String get ai_errInvalid => 'Un élément de cette demande n\'était pas valide.';

  @override
  String get ai_errGeneric => 'Un problème est survenu : réessaie.';

  @override
  String get ai_errLocationRequired => 'La position est requise pour les suggestions à proximité.';

  @override
  String get ai_errNothingNearby => 'Rien trouvé à proximité : réessaie.';

  @override
  String get ai_errMessageGone => 'Ce message n\'est plus disponible.';

  @override
  String get ai_errCannotHelp => 'Attune ne peut pas t\'aider pour cette demande.';

  @override
  String get ai_errSignIn => 'Connecte-toi et réessaie.';

  @override
  String get ai_errResultGoneTryAgain => 'Ce résultat n\'est plus disponible : réessaie.';

  @override
  String ai_instructionTooLong(int max) {
    return 'Reste sous $max caractères';
  }
}
