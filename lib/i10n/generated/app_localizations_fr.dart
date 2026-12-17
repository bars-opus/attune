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
