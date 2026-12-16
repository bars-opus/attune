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
