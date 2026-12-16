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
  String get chat_cameraDeniedStreak => 'Attune a besoin d\'accéder à l\'appareil photo pour enregistrer un streak.';

  @override
  String get chat_cameraDeniedStory => 'Attune a besoin d\'accéder à l\'appareil photo pour partager une story.';

  @override
  String get chat_cameraDeniedChat => 'Attune a besoin d\'accéder à l\'appareil photo pour prendre des photos et des vidéos.';

  @override
  String get chat_cameraNone => 'Aucun appareil photo disponible.';

  @override
  String get chat_cameraMicNeeded => 'La vidéo a besoin d\'accéder au micro.';

  @override
  String get chat_cameraMicNeededPhotoOrSettings => 'La vidéo a besoin d\'accéder au micro. Appuie pour prendre une photo, ou autorise le micro dans les Réglages.';

  @override
  String get chat_cameraRecordStartFailed => 'Impossible de démarrer l\'enregistrement.';

  @override
  String get chat_cameraRecordSaveFailed => 'Impossible d\'enregistrer cette vidéo.';

  @override
  String get chat_cameraPhotoFailed => 'Impossible de prendre cette photo.';

  @override
  String get chat_streakSendFailed => 'Ce streak n\'a pas pu être envoyé.';

  @override
  String get chat_cameraPhotoSendFailed => 'Cette photo n\'a pas pu être envoyée.';

  @override
  String get chat_cameraCaptureFailed => 'La capture a échoué.';

  @override
  String get chat_cameraClose => 'Fermer l\'appareil photo';

  @override
  String get chat_openSettings => 'Ouvrir les Réglages';

  @override
  String get chat_settings => 'Réglages';

  @override
  String get chat_cameraSwitch => 'Changer d\'appareil photo';

  @override
  String get chat_cameraShutterHint => 'Appuie pour une photo · Maintiens pour une vidéo';

  @override
  String get chat_cameraShutterLabelPhotoVideo => 'Prendre une photo, maintenir pour une vidéo';

  @override
  String get chat_cameraShutterLabelVideo => 'Maintenir pour enregistrer';

  @override
  String get chat_channelUnavailableTitle => 'Cette conversation n\'est pas disponible';

  @override
  String get chat_channelUnavailableBody => 'Elle est peut-être terminée, ou impossible à joindre pour le moment.';

  @override
  String get chat_goBack => 'Retour';

  @override
  String get chat_inviteCreateFailed => 'Impossible de créer l\'invitation.';

  @override
  String get chat_inviteUpdateFailed => 'Impossible de mettre à jour ton invitation.';

  @override
  String get chat_inviteLoadFailed => 'Impossible de charger ton invitation.';

  @override
  String get chat_invitesUnavailable => 'Les invitations ne sont pas disponibles pour le moment. Réessaie plus tard.';

  @override
  String get chat_invitePartner => 'Invite ton partenaire';

  @override
  String get chat_invitePendingOverview => 'Dès que ton partenaire accepte et termine sa propre prise en main, une discussion privée s\'ouvrira pour vous deux.';

  @override
  String get chat_inviteNoneOverview => 'Content de te revoir sur Attune. Pour commencer à vous rapprocher, envoie une invitation à ton partenaire.';

  @override
  String get chat_invitePendingHeading => 'Ton invitation\nest en attente';

  @override
  String get chat_inviteHeading => 'Invite\nton partenaire';

  @override
  String get chat_inviteSubheading => 'Un espace privé pour renforcer votre lien.';

  @override
  String get chat_personalReflectionsSubtitle => 'Un espace privé pour ton propre travail de réflexion. Rien n\'est jamais envoyé à personne : ce sont seulement des réflexions pour guérir après une rupture ou faire le point.';

  @override
  String get chat_personalReflections => 'Réflexions personnelles';

  @override
  String get chat_healingEntrySubtitle => 'Commence un parcours de guérison privé, même si la relation n\'a pas été suivie dans Attune.';

  @override
  String get chat_healingEntryTitle => 'Guérir d\'une rupture ?';

  @override
  String get chat_couplesOnlySubtitle => 'Une discussion partagée s\'ouvre dès que vous êtes tous les deux connectés.';

  @override
  String get chat_couplesOnlyTitle => 'La discussion est réservée aux couples';

  @override
  String get chat_tryAgain => 'Réessayer';

  @override
  String get chat_signInToView => 'Connecte-toi pour voir la discussion de ton couple.';

  @override
  String get chat_importUnavailable => 'Les détails de l\'importation ne sont pas disponibles pour le moment.';

  @override
  String get chat_importFileUnreadable => 'Le fichier sélectionné n\'a pas pu être lu sur cet appareil.';

  @override
  String get chat_importExportUnreadable => 'Nous n\'avons pas pu lire cet export WhatsApp.';

  @override
  String get chat_importChooseSameExport => 'Choisis le même export que celui approuvé par vous deux.';

  @override
  String get chat_importActionFailed => 'Cette action d\'importation n\'a pas pu être terminée. Réessaie.';

  @override
  String get chat_importTitle => 'Importer l\'historique de discussion';

  @override
  String get chat_importDeclinedTitle => 'Importation abandonnée';

  @override
  String get chat_importDeclinedBody => 'Ton partenaire a choisi de ne pas continuer. Sa raison reste privée. Une nouvelle demande pourra être faite après le délai d\'attente.';

  @override
  String get chat_importWaitingTitle => 'En attente de ton partenaire';

  @override
  String get chat_importWaitingBody => 'Ton partenaire peut approuver ou refuser en privé. Il n\'y a aucune approbation automatique.';

  @override
  String get chat_importApprovedTitle => 'Importation approuvée';

  @override
  String get chat_importApprovedBody => 'Ton partenaire peut maintenant resélectionner l\'export approuvé et lancer l\'importation.';

  @override
  String get chat_importHistory => 'Historique importé';

  @override
  String chat_importProgress(int imported, int expected) {
    return '$imported messages sur $expected';
  }

  @override
  String get chat_importConsentTitle => 'Avant que l\'un de vous n\'accepte';

  @override
  String get chat_importConsentBody => 'Les messages seront ajoutés avec leurs dates d\'origine. Les mots de vous deux seront analysés par les mêmes systèmes d\'intelligence relationnelle et de sécurité que les nouveaux messages Attune. Une correspondance de sécurité dans l\'historique peut faire apparaître aujourd\'hui une notification générique de ressources. Les éléments importés sont signalés comme tels et reçoivent un degré de confiance d\'interprétation réduit. Chacun de vous peut refuser en privé ou supprimer l\'historique importé plus tard.';

  @override
  String get chat_importCompleteTitle => 'Importation terminée';

  @override
  String get chat_importInProgressTitle => 'Importation en cours';

  @override
  String get chat_importSafetyPending => 'Les messages sont importés. Les vérifications de sécurité doivent se terminer avant que l\'importation soit finalisée.';

  @override
  String get chat_importCompleteBody => 'Les messages importés font maintenant partie de cette discussion de couple.';

  @override
  String get chat_importProcessing => 'L\'importation est en cours de traitement, en toute sécurité.';

  @override
  String get chat_importRevoke => 'Retirer mon consentement et supprimer les données importées';

  @override
  String get chat_importDecisionTitle => 'Ta décision';

  @override
  String get chat_importDecisionBody => 'Aucun contenu de message n\'est affiché avant que tu décides. Si tu refuses, aucune raison n\'est partagée.';

  @override
  String get chat_importApprove => 'Approuver l\'importation';

  @override
  String get chat_importDecline => 'Refuser';

  @override
  String get chat_delete => 'Supprimer';

  @override
  String get chat_importChooseExport => 'Choisir un export WhatsApp';

  @override
  String get chat_importRequestConsent => 'Demander le consentement de ton partenaire';

  @override
  String get chat_importConsentReceived => 'Consentement reçu';

  @override
  String get chat_importBegin => 'Lancer l\'importation';

  @override
  String get chat_importSelectFile => 'Sélectionner un .txt ou .zip';

  @override
  String get chat_importChooseDifferent => 'Choisir un autre export';

  @override
  String chat_importTextMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages texte',
      one: '1 message texte',
    );
    return '$_temp0';
  }

  @override
  String chat_importWhoIs(String name) {
    return '« $name » est';
  }

  @override
  String get chat_importMe => 'Moi';

  @override
  String chat_insightsTitle(String name) {
    return 'Analyses de $name';
  }

  @override
  String get chat_insightsPlus => 'Les nouvelles analyses font partie de Plus.';

  @override
  String get chat_insightsEmptyTitle => 'Aucune analyse de schémas partagés n\'est prête pour le moment.';

  @override
  String get chat_insightsEmptyBody => 'À mesure que les données de votre relation se stabilisent, Attune fera apparaître ici des réflexions privées.';

  @override
  String get chat_insightsErrorTitle => 'Les analyses ne sont pas disponibles pour le moment.';

  @override
  String get chat_insightsErrorBody => 'Réessaie dans un instant.';

  @override
  String get chat_insightTranslator => 'Schéma du traducteur';

  @override
  String get chat_insightGeneric => 'Analyse de la relation';

  @override
  String get chat_mediaImages => 'Images';

  @override
  String get chat_mediaVideos => 'Vidéos';

  @override
  String get chat_mediaAudio => 'Audio';

  @override
  String get chat_mediaLinks => 'Liens';

  @override
  String get chat_mediaDocuments => 'Documents';

  @override
  String get chat_mediaNoLinks => 'Aucun lien pour le moment';

  @override
  String get chat_mediaNoDocuments => 'Aucun document pour le moment';

  @override
  String get chat_mediaImagesLoadFailed => 'Impossible de charger les images.';

  @override
  String get chat_mediaVideosLoadFailed => 'Impossible de charger les vidéos.';

  @override
  String get chat_mediaNoImages => 'Aucune image pour le moment';

  @override
  String get chat_mediaNoVideos => 'Aucune vidéo pour le moment';

  @override
  String get chat_mediaAudioLoadFailed => 'Impossible de charger les audios.';

  @override
  String get chat_mediaNoAudio => 'Aucun audio pour le moment';

  @override
  String get chat_searchMessages => 'Rechercher des messages';

  @override
  String get chat_searchPrompt => 'Recherche des messages dans cette discussion';

  @override
  String get chat_jumpTooFar => 'Ce message est trop ancien pour y accéder directement.';

  @override
  String get chat_jumpNotFound => 'Ce message est introuvable.';

  @override
  String get chat_videoNotYetPhoto => 'Les vidéos ne peuvent pas encore être envoyées ici. Appuie sur le déclencheur pour une photo.';

  @override
  String get chat_photoSaveFailed => 'Cette photo n\'a pas pu être enregistrée.';

  @override
  String get chat_shareContact => 'Partager un contact';

  @override
  String get chat_send => 'Envoyer';

  @override
  String get chat_videoUnreadable => 'Cette vidéo n\'a pas pu être lue. Essaie-en une autre.';

  @override
  String get chat_photosAccessNeeded => 'Attune a besoin d\'accéder à tes photos. Tu peux l\'autoriser dans les Réglages.';

  @override
  String get chat_photoOpenFailed => 'Cette photo n\'a pas pu être ouverte. Essaie-en une autre.';

  @override
  String get chat_photosSkippedOne => 'Une photo n\'a pas pu être ouverte.';

  @override
  String chat_photosSkippedMany(int count) {
    return '$count photos n\'ont pas pu être ouvertes.';
  }

  @override
  String get chat_videoLeftOutOne => 'Les vidéos ne peuvent pas encore être envoyées ici, la vidéo a donc été écartée.';

  @override
  String get chat_videoLeftOutMany => 'Les vidéos ne peuvent pas encore être envoyées ici, les vidéos ont donc été écartées.';

  @override
  String get chat_videoUnreadableOne => 'Une vidéo n\'a pas pu être lue, elle a donc été écartée.';

  @override
  String chat_videoUnreadableMany(int count) {
    return '$count vidéos n\'ont pas pu être lues, elles ont donc été écartées.';
  }

  @override
  String get chat_askAttune => 'Demander à Attune';

  @override
  String get chat_askAttuneSubtitle => 'En parler avec Attune';

  @override
  String get chat_askSupport => 'Demander du soutien';

  @override
  String get chat_askSupportSubtitle => 'Fais savoir à ton partenaire que tu as besoin de sa présence';

  @override
  String get chat_hardMoment => 'Dans un moment difficile';

  @override
  String get chat_hardMomentSubtitle => 'Ralentir ensemble';

  @override
  String get chat_quickActions => 'Actions rapides';

  @override
  String get chat_quickActionsSubtitle => 'Ajouter au calendrier, une note ou une victoire';

  @override
  String get chat_translatorUnavailable => 'Le traducteur n\'est pas disponible pour le moment. Ton brouillon est toujours là.';

  @override
  String get chat_findingMessage => 'Recherche de ce message…';

  @override
  String get chat_readOnly => 'Cette conversation est en lecture seule.';

  @override
  String get chat_bannerSyncFailed => 'Synchronisation impossible';

  @override
  String get chat_retry => 'Réessayer';

  @override
  String get chat_bannerArchived => 'Conversation archivée';

  @override
  String get chat_bannerReadOnlyBody => 'Cette discussion est en lecture seule.';

  @override
  String get chat_offline => 'Hors ligne';

  @override
  String get chat_bannerOfflineBody => 'Les messages seront mis en attente sur ton téléphone jusqu\'à ce que tu te reconnectes.';

  @override
  String get chat_bannerReadOnlyTitle => 'Lecture seule';

  @override
  String get chat_syncing => 'Synchronisation';

  @override
  String get chat_partnerActive => '\nActif dans cette discussion';

  @override
  String get chat_quickActionsHide => 'Masquer les actions rapides';

  @override
  String get chat_gameInviteSubtitle => 'Invite ton partenaire à jouer';

  @override
  String get chat_jarSaved => 'Ajouté à ton bocal';

  @override
  String get chat_jarRemoved => 'Retiré de ton bocal';

  @override
  String get chat_couldntTryAgain => 'Impossible de le faire. Réessaie.';

  @override
  String get chat_noLongerAvailable => 'Cette conversation n\'est plus disponible.';

  @override
  String get chat_copied => 'Copié dans le presse-papiers';

  @override
  String get chat_linkCopied => 'Lien copié';

  @override
  String get chat_starFailed => 'Impossible de mettre le message en favori. Réessaie.';

  @override
  String get chat_unstarFailed => 'Impossible de retirer le message des favoris. Réessaie.';

  @override
  String get chat_pinFailed => 'Impossible d\'épingler le message. Tu as peut-être déjà 3 messages épinglés.';

  @override
  String get chat_unpinFailed => 'Impossible de désépingler le message. Réessaie.';

  @override
  String get chat_reactFailed => 'Impossible d\'ajouter ta réaction. Réessaie.';

  @override
  String get chat_unreactFailed => 'Impossible de retirer ta réaction. Réessaie.';

  @override
  String get chat_winAsk => 'C\'était quoi le meilleur moment ?';

  @override
  String get chat_deleteMessageTitle => 'Supprimer le message ?';

  @override
  String get chat_deleteMessageBody => 'Cette action est irréversible.';

  @override
  String get chat_cancel => 'Annuler';

  @override
  String get chat_deleteFailed => 'Impossible de supprimer le message. Réessaie.';

  @override
  String get chat_editMessage => 'Modifier le message';

  @override
  String get chat_save => 'Enregistrer';

  @override
  String get chat_editFailed => 'Impossible d\'enregistrer ta modification. Réessaie.';

  @override
  String get chat_editHistoryFailed => 'Impossible de charger l\'historique des modifications pour le moment.';

  @override
  String get chat_editHistory => 'Historique des modifications';

  @override
  String get chat_youDeletedMessage => 'Tu as supprimé ce message';

  @override
  String get chat_messageDeleted => 'Ce message a été supprimé';

  @override
  String get chat_replyingToYou => 'Réponse à toi-même';

  @override
  String chat_replyingTo(String name) {
    return 'Réponse à $name';
  }

  @override
  String get chat_partnerFallback => 'Partenaire';

  @override
  String get chat_yourPartnerLower => 'ton partenaire';

  @override
  String get chat_syncedJustNow => 'Synchronisé à l\'instant';

  @override
  String chat_syncedSecondsAgo(int count) {
    return 'Synchronisé il y a $count s';
  }

  @override
  String chat_syncedMinutesAgo(int count) {
    return 'Synchronisé il y a $count min';
  }

  @override
  String chat_syncedHoursAgo(int count) {
    return 'Synchronisé il y a $count h';
  }

  @override
  String chat_bannerOfflineQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages en attente. Ils seront envoyés quand tu te reconnecteras.',
      one: '1 message en attente. Il sera envoyé quand tu te reconnecteras.',
    );
    return '$_temp0';
  }

  @override
  String get chat_noRelationshipChat => 'Aucune discussion de couple n\'est encore disponible.';

  @override
  String get chat_reload => 'Recharger la discussion';

  @override
  String get chat_ephemeralCameraDenied => 'L\'accès à l\'appareil photo est nécessaire pour enregistrer.';

  @override
  String get chat_ephemeralTooLong => 'Cet enregistrement est trop long.';

  @override
  String get chat_ephemeralPrepareFailed => 'Impossible de préparer cette vidéo. Réessaie.';

  @override
  String get chat_ephemeralTooShort => 'Ce clip est trop court.';

  @override
  String get chat_ephemeralUnavailable => 'Cette vidéo n\'est plus disponible.';

  @override
  String get chat_alreadyViewed => 'Déjà vue';

  @override
  String get chat_videoPlayFailed => 'Impossible de lire cette vidéo';

  @override
  String get chat_tapToClose => 'Appuie pour fermer';

  @override
  String get chat_addCaption => 'Ajouter une légende';

  @override
  String get chat_goToMessage => 'Aller au message';

  @override
  String get chat_photoRetry => 'La photo ne s\'est pas chargée. Appuie pour réessayer';

  @override
  String get chat_videoRetry => 'La vidéo ne s\'est pas chargée. Appuie pour réessayer';

  @override
  String get chat_videoDownloading => 'Téléchargement de la vidéo';

  @override
  String chat_positionOf(int index, int total) {
    return '$index sur $total';
  }

  @override
  String get chat_removeDocument => 'Retirer ce document';

  @override
  String get chat_removeVideo => 'Retirer cette vidéo';

  @override
  String get chat_removePhoto => 'Retirer cette photo';

  @override
  String chat_videoCutLength(String sending, String total) {
    return '$sending sur $total seront envoyés';
  }

  @override
  String get chat_trim => 'Couper';

  @override
  String chat_videoMaxLength(int minutes) {
    return 'Les vidéos peuvent durer jusqu\'à $minutes minutes, c\'est donc le début qui est envoyé. Coupe pour choisir une autre partie.';
  }

  @override
  String get chat_messageInfo => 'Infos sur le message';

  @override
  String get chat_messageInfoNone => 'Aucun détail de distribution pour le moment.';

  @override
  String get chat_infoDeleted => 'Supprimé';

  @override
  String get chat_infoSent => 'Envoyé';

  @override
  String get chat_infoEdited => 'Modifié';

  @override
  String get chat_infoDelivered => 'Distribué';

  @override
  String get chat_infoRead => 'Lu';

  @override
  String get chat_infoFailed => 'Échec de l\'envoi';

  @override
  String get chat_infoViewed => 'Vu';

  @override
  String get chat_infoYouViewed => 'Tu l\'as vu';

  @override
  String get chat_previousRelationships => 'Relations précédentes';

  @override
  String get chat_previousNone => 'Aucune relation précédente.';

  @override
  String get chat_planSearch => 'Rechercher dans tes projets';

  @override
  String get chat_planLoadFailed => 'Impossible de charger tes projets. Vérifie ta connexion et réessaie.';

  @override
  String get chat_planLoading => 'Chargement des projets';

  @override
  String get chat_starredMessages => 'Messages favoris';

  @override
  String get chat_starredNone => 'Aucun message favori pour le moment.';

  @override
  String get chat_starredLoadFailed => 'Impossible de charger les messages favoris.';

  @override
  String get chat_streakLoadFailed => 'Impossible de charger ce streak. Réessaie dans un instant.';

  @override
  String get chat_streakGone => 'Ce streak n\'est plus disponible.';

  @override
  String get chat_trimVideo => 'Couper la vidéo';

  @override
  String get chat_useClip => 'Utiliser ce clip';

  @override
  String get chat_planNone => 'Tu n\'as pas encore de projets. Les voyages, objectifs et soirées en amoureux que tu crées dans Planification apparaissent ici, prêts à être partagés.';

  @override
  String chat_infoDateAtTime(String date, String time) {
    return '$date à $time';
  }

  @override
  String get chat_signInToAccess => 'Connecte-toi pour accéder à la discussion.';

  @override
  String get chat_backgroundPattern => 'Motif Attune';

  @override
  String get chat_backgroundPatternSubtitle => 'Avec des motifs pour les jours spéciaux';

  @override
  String get chat_backgroundPlain => 'Uni';

  @override
  String get chat_backgroundPlainSubtitle => 'Juste la couleur de fond';

  @override
  String get chat_backgroundPhoto => 'Ta photo';

  @override
  String get chat_backgroundPhotoInUse => 'Utilisée. Elle reste sur ce téléphone.';

  @override
  String get chat_backgroundPhotoPick => 'Depuis tes photos. Elle reste sur ce téléphone.';

  @override
  String get chat_backgroundPrivate => 'Toi seul·e vois ton arrière-plan. Ton partenaire garde le sien.';

  @override
  String get chat_sampleDinner => 'On dîne chez nous ce soir ?';

  @override
  String get chat_sampleDessert => 'Oui ! J\'apporte le dessert';

  @override
  String get chat_backgroundDim => 'Assombrir';

  @override
  String chat_percent(int value) {
    return '$value pour cent';
  }

  @override
  String get chat_backgroundShowPattern => 'Afficher le motif';

  @override
  String get chat_backgroundShowPatternSubtitle => 'Par-dessus ta photo ; règle l\'intensité ci-dessous';

  @override
  String get chat_backgroundPatternOpacity => 'Opacité du motif';

  @override
  String chat_backgroundPatternOpacityValue(int value) {
    return 'Opacité du motif : $value pour cent';
  }

  @override
  String get chat_backgroundChooseAnother => 'Choisir une autre photo';

  @override
  String get chat_happyBirthday => 'Joyeux anniversaire';

  @override
  String chat_sampleGreeting(String greeting) {
    return '$greeting, mon amour';
  }

  @override
  String get chat_sampleGreetingReply => 'À toi aussi ! On dîne chez nous ce soir ?';

  @override
  String get chat_dayGarlandCaption => 'Dans Conversations et dans ta discussion';

  @override
  String get chat_dayPlay => 'Rejouer ce moment';

  @override
  String get chat_yourPartner => 'Ton partenaire';

  @override
  String get chat_dayNoteOff => 'Active cette option pour la voir dans ta discussion le jour même.';

  @override
  String get chat_dayNoteContrast => 'Le contraste renforcé est activé, ta discussion reste donc unie. La guirlande, le message et le moment arrivent quand même le jour J.';

  @override
  String get chat_dayNotePhoto => 'Ta photo reste. La guirlande, le message et le moment arrivent quand même le jour J ; active Afficher le motif pour voir aussi le motif sur ta photo.';

  @override
  String get chat_dayNotePlain => 'Ta discussion reste Unie. La guirlande, le message et le moment arrivent quand même le jour J ; choisis le motif Attune pour voir aussi le motif.';

  @override
  String get chat_messageHint => 'Message';

  @override
  String get chat_tapToRetry => 'Appuie pour réessayer';

  @override
  String get chat_sayHello => 'Dis bonjour';

  @override
  String get chat_sayHelloTo => 'Dis bonjour à';

  @override
  String chat_sayHelloToName(String name) {
    return 'Dis bonjour à $name';
  }

  @override
  String get chat_emptyHint => 'Quand tu es prêt·e, voici quelques idées pour cette discussion.';

  @override
  String get chat_contactGone => 'Ce contact n\'est plus disponible';

  @override
  String get chat_contact => 'Contact';

  @override
  String chat_contactCardLabel(String name) {
    return 'Fiche de contact de $name';
  }

  @override
  String get chat_contactCardHint => 'Affiche les moyens de le ou la joindre';

  @override
  String get chat_fileOpensHint => 'Ouvre le fichier';

  @override
  String get chat_fileDownloadFailed => 'Ce fichier n\'a pas pu être téléchargé. Vérifie ta connexion.';

  @override
  String get chat_fileGone => 'Ce fichier n\'est plus disponible.';

  @override
  String get chat_stopSending => 'Arrêter l\'envoi';

  @override
  String get chat_greetingOpensTogether => 'Ouvre votre temps ensemble';

  @override
  String get chat_planRemoved => 'Ce projet a été supprimé';

  @override
  String chat_planIn(String category) {
    return 'Projet dans $category';
  }

  @override
  String get chat_plan => 'Projet';

  @override
  String get chat_planOpensHint => 'Ouvre le projet';

  @override
  String get chat_quickActionsClose => 'Fermer les actions rapides';

  @override
  String get chat_detailsAboutSubtitle => 'À propos de votre relation';

  @override
  String get chat_detailsShareLocation => 'Partager ma position';

  @override
  String get chat_detailsShareLocationSubtitle => 'Partage ton quartier, jamais ton adresse.';

  @override
  String get chat_detailsShareLocationFailed => 'Impossible de modifier le partage de position. Réessaie.';

  @override
  String get chat_detailsEnd => 'Mettre fin à la relation';

  @override
  String get chat_detailsEndSubtitle => 'Ta discussion reste lisible pendant 30 jours, puis se ferme';

  @override
  String get chat_detailsSearch => 'Rechercher';

  @override
  String get chat_detailsSearchSubtitle => 'Chercher un message dans cette discussion';

  @override
  String get chat_detailsMedia => 'Médias, documents et liens';

  @override
  String get chat_detailsMediaSubtitle => 'Médias échangés dans cette discussion';

  @override
  String get chat_detailsStarredSubtitle => 'Les messages que tu as mis en favori, rien que pour toi';

  @override
  String get chat_detailsExport => 'Exporter l\'historique de discussion';

  @override
  String get chat_detailsExportSubtitle => 'Exporter la discussion Attune en lecture seule';

  @override
  String get chat_detailsImportOff => 'Impossible d\'importer des discussions pour le moment.';

  @override
  String get chat_detailsImportSubtitle => 'Reprends une ancienne conversation depuis d\'autres plateformes comme WhatsApp';

  @override
  String get chat_detailsBackground => 'Arrière-plan de la discussion';

  @override
  String get chat_detailsSeasons => 'Motifs de saison';

  @override
  String get chat_detailsSeasonsSubtitle => 'Votre anniversaire de couple, et les fêtes que vous célébrez';

  @override
  String get chat_detailsPreviousSubtitle => 'Historique en lecture seule des relations passées';

  @override
  String get chat_detailsReplays => 'Autoriser le replay des streaks';

  @override
  String get chat_detailsReplaysSubtitle => 'Ton partenaire peut revoir tes streaks jusqu\'à 3 fois au lieu d\'une seule';

  @override
  String get chat_attachPhotosVideos => 'Photos et vidéos';

  @override
  String get chat_attachCamera => 'Appareil photo';

  @override
  String get chat_attachPlans => 'Projets';

  @override
  String get chat_attachLocation => 'Position';

  @override
  String get chat_micAccessNeeded => 'Attune a besoin d\'accéder au micro pour envoyer des messages vocaux';

  @override
  String get chat_recordStartFailed => 'Impossible de démarrer l\'enregistrement. Réessaie.';

  @override
  String get chat_recordSendFailed => 'Cet enregistrement n\'a pas pu être envoyé. Réessaie.';

  @override
  String get chat_recordHold => 'Maintenir pour enregistrer un message vocal';

  @override
  String get chat_leaveAttune => 'Quitter Attune';

  @override
  String get chat_helpMeSay => 'Aide-moi à le dire';

  @override
  String get chat_games => 'Jeux';

  @override
  String get chat_attachments => 'Pièces jointes';

  @override
  String get chat_sendGameInvite => 'Envoyer l\'invitation au jeu';

  @override
  String get chat_sendMessage => 'Envoyer le message';

  @override
  String get chat_jarTitle => 'Ton bocal de gratitude';

  @override
  String get chat_jarSubtitle => 'Les notes que tu as gardées';

  @override
  String get chat_journalSubtitle => 'Journal de réflexion';

  @override
  String get chat_planningStart => 'Planifier ensemble';

  @override
  String get chat_togetherAddHint => 'Ajoute la date de votre début ensemble';

  @override
  String get chat_togetherOpenHint => 'Votre temps ensemble';

  @override
  String get chat_daysTop => 'jours';

  @override
  String get chat_daysBottom => 'ensemble';

  @override
  String get chat_seeAll => 'Tout voir';

  @override
  String get chat_calendar => 'Calendrier';

  @override
  String get chat_loading => 'Chargement de la discussion';

  @override
  String get chat_linkOpenFailed => 'Impossible d\'ouvrir ce lien.';

  @override
  String chat_todayAtTime(String time) {
    return 'Aujourd\'hui à $time';
  }

  @override
  String get chat_reply => 'Répondre';

  @override
  String get chat_copy => 'Copier';

  @override
  String get chat_copyLink => 'Copier le lien';

  @override
  String get chat_unstar => 'Retirer des favoris';

  @override
  String get chat_star => 'Mettre en favori';

  @override
  String get chat_unpin => 'Désépingler';

  @override
  String get chat_pin => 'Épingler';

  @override
  String get chat_info => 'Infos';

  @override
  String get chat_jarRemove => 'Retirer de mon bocal';

  @override
  String get chat_jarSave => 'Garder dans mon bocal';

  @override
  String get chat_edit => 'Modifier';

  @override
  String chat_importDateRange(String from, String to) {
    return 'du $from au $to';
  }

  @override
  String chat_photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String chat_mediaPhotosAndVideos(int photos, int videos) {
    String _temp0 = intl.Intl.pluralLogic(
      photos,
      locale: localeName,
      other: '$photos photos',
      one: '1 photo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      videos,
      locale: localeName,
      other: '$videos vidéos',
      one: '1 vidéo',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String chat_mediaGroupLabel(String summary, int index, int total) {
    return '$summary. Élément $index sur $total. Fais glisser horizontalement pour parcourir. Appuie deux fois pour ouvrir.';
  }

  @override
  String get chat_dateToday => 'Aujourd\'hui';

  @override
  String get chat_dateYesterday => 'Hier';

  @override
  String get chat_seasonNewYear => 'Nouvel An';

  @override
  String get chat_seasonValentines => 'Saint-Valentin';

  @override
  String get chat_seasonChristmas => 'Noël';

  @override
  String get chat_seasonEaster => 'Pâques';

  @override
  String get chat_seasonRamadan => 'Ramadan';

  @override
  String get chat_seasonEidAlFitr => 'Aïd al-Fitr';

  @override
  String get chat_seasonEidAlAdha => 'Aïd al-Adha';

  @override
  String get chat_seasonNewYearWhen => 'Du 31 décembre au 2 janvier';

  @override
  String get chat_seasonValentinesWhen => '14 février';

  @override
  String get chat_seasonChristmasWhen => 'Du 24 au 26 décembre';

  @override
  String get chat_seasonEasterWhen => 'Du Vendredi saint au lundi de Pâques';

  @override
  String get chat_seasonRamadanWhen => 'Le mois entier';

  @override
  String get chat_seasonEidAlFitrWhen => 'Les 3 jours après le Ramadan';

  @override
  String get chat_seasonEidAlAdhaWhen => 'Les 4 jours de l\'Aïd';

  @override
  String get chat_seasonsPhotoNote => 'Ta photo est utilisée. Le jour J, la guirlande, le message et le moment arrivent quand même ; le motif du jour s\'affiche si tu actives Afficher le motif pour ta photo.';

  @override
  String get chat_seasonsFooter => 'Toi seul·e vois tes choix. Ils restent sur ce téléphone. Le Ramadan et l\'Aïd suivent le calendrier Umm al-Qura, ils peuvent donc différer d\'un jour de l\'observation de la lune chez toi.';

  @override
  String get chat_previewAnniversary => 'Aperçu de l\'anniversaire de couple';

  @override
  String get chat_previewAnniversaryGreeting => 'Joyeux anniversaire de couple 💛';

  @override
  String get chat_previewMilestone => 'Aperçu d\'une étape';

  @override
  String get chat_previewMilestoneGreeting => 'Jour 1 000 ensemble 💛';

  @override
  String get chat_previewBirthday => 'Aperçu de l\'anniversaire';

  @override
  String get chat_previewBirthdayGreeting => 'L\'anniversaire d\'Ama 🎂';

  @override
  String get chat_seasonsAnniversary => 'Anniversaire de couple et étapes';

  @override
  String get chat_seasonsAnniversarySubtitle => 'Votre anniversaire de couple, les anniversaires enregistrés, le jour 90, 6 mois, le jour 500, puis tous les 1 000 jours';

  @override
  String get chat_preview => 'Aperçu';

  @override
  String chat_videoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vidéos',
      one: '1 vidéo',
    );
    return '$_temp0';
  }

  @override
  String chat_overLimitPaste(String limit) {
    return 'C\'était trop long pour être collé en entier. Nous avons gardé ce qui tient dans la limite de $limit caractères.';
  }

  @override
  String chat_messageTooLong(String limit) {
    return 'Ce message est trop long. La limite est de $limit caractères. Raccourcis-le un peu et réessaie.';
  }

  @override
  String chat_unreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages non lus',
      one: '1 message non lu',
    );
    return '$_temp0';
  }

  @override
  String chat_jumpToNewestCount(int count) {
    return 'Aller au plus récent, $count nouveaux';
  }

  @override
  String get chat_jumpToNewest => 'Aller au message le plus récent';

  @override
  String chat_reactionMine(String emoji) {
    return 'Ta réaction $emoji';
  }

  @override
  String chat_reactionPartner(String emoji) {
    return 'Réaction de ton partenaire $emoji';
  }

  @override
  String get chat_statusQueued => 'En attente';

  @override
  String get chat_statusSending => 'Envoi';

  @override
  String get chat_statusFailed => 'Échec';

  @override
  String chat_messageStatus(String status) {
    return 'Statut du message : $status';
  }

  @override
  String get chat_streakPlay => 'Lire';

  @override
  String chat_streakPlayCount(int count) {
    return 'Lire ${count}x';
  }

  @override
  String get chat_videoCancelling => 'Annulation…';

  @override
  String get chat_videoPrepareHint => 'Cela peut prendre un moment pour les clips plus longs.';

  @override
  String chat_voiceSpokenPosition(String position, String total) {
    return '$position sur $total';
  }

  @override
  String chat_voiceSpokenSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondes',
      one: '1 seconde',
    );
    return '$_temp0';
  }

  @override
  String chat_voiceSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String chat_voiceSpokenMinutesSeconds(int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    String _temp1 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondes',
      one: '1 seconde',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String chat_voiceSpeed(String speed) {
    return 'Vitesse de lecture $speed';
  }

  @override
  String get chat_storyGone => 'Story plus disponible';

  @override
  String get chat_importedFromWhatsApp => 'Importé depuis WhatsApp';

  @override
  String get chat_originalDeleted => 'Message d\'origine supprimé';

  @override
  String get chat_reactionsSearch => 'Rechercher des réactions';

  @override
  String get chat_reactionsNone => 'Aucune réaction trouvée';

  @override
  String get chat_back => 'Retour';

  @override
  String get chat_noticedNoteLabel => 'Une note « J\'ai remarqué »';

  @override
  String get chat_winLabel => 'Une victoire';

  @override
  String get chat_videoExpired => 'Vidéo expirée';

  @override
  String get chat_unsupportedMessage => 'Message non pris en charge';

  @override
  String get chat_editedOpensHistory => 'Modifié. Affiche l\'historique des modifications';

  @override
  String get chat_moveUp => 'Monter';

  @override
  String get chat_moveDown => 'Descendre';

  @override
  String get chat_cancelReply => 'Annuler la réponse';

  @override
  String get chat_streakNotSentLabel => 'Streak non envoyé';

  @override
  String get chat_notSentRetry => 'Non envoyé. Appuie pour réessayer';

  @override
  String get chat_notSent => 'Non envoyé';

  @override
  String get chat_streakExpired => 'Streak expiré';

  @override
  String get chat_streakLockHint => 'Glisse vers le haut pour enregistrer sans tenir';

  @override
  String get chat_videoPlayRetry => 'Impossible de lire la vidéo. Appuie pour réessayer.';

  @override
  String get chat_videoPreparing => 'Préparation de la vidéo';

  @override
  String get chat_voicePlayFailed => 'Ce message vocal n\'a pas pu être lu';

  @override
  String get chat_voiceLoading => 'Chargement du message vocal';

  @override
  String get chat_voicePause => 'Mettre le message vocal en pause';

  @override
  String get chat_voicePlay => 'Lire le message vocal';

  @override
  String get chat_voicePosition => 'Position du message vocal';

  @override
  String get chat_recordReleaseCancelLabel => 'Relâche pour annuler l\'enregistrement';

  @override
  String chat_recordingSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondes',
      one: '1 seconde',
    );
    return 'Enregistrement du message vocal, $_temp0';
  }

  @override
  String get chat_recordDelete => 'Supprimer l\'enregistrement';

  @override
  String get chat_recordReleaseCancel => 'Relâche pour annuler';

  @override
  String get chat_recordSlideCancel => 'glisse pour annuler';

  @override
  String get chat_recordResume => 'Reprendre l\'enregistrement';

  @override
  String get chat_recordPause => 'Mettre l\'enregistrement en pause';

  @override
  String get chat_recordSend => 'Envoyer le message vocal';

  @override
  String get chat_editHistoryCurrent => 'Actuelle';

  @override
  String get chat_homeJournals => 'Journaux';

  @override
  String get chat_homeTogether => 'Ensemble';

  @override
  String get chat_close => 'Fermer';

  @override
  String get chat_loadingLabel => 'Chargement';

  @override
  String get chat_fileOpening => 'Ouverture';

  @override
  String get chat_share => 'Partager';

  @override
  String get chat_starred => 'En favori';

  @override
  String get chat_remove => 'Retirer';

  @override
  String get chat_previewNone => 'Pas encore de messages';

  @override
  String chat_previewPlanNamed(String name) {
    return 'Projet : $name';
  }

  @override
  String get chat_previewDocument => 'Document';

  @override
  String chat_previewDocumentNamed(String name) {
    return 'Document : $name';
  }

  @override
  String get chat_previewAskedMine => 'Tu as demandé où est ton partenaire';

  @override
  String get chat_previewAskedTheirs => 'Demande où tu es';

  @override
  String get chat_previewPhoto => 'Photo';

  @override
  String get chat_previewVideo => 'Vidéo';

  @override
  String get chat_previewVoice => 'Message vocal';

  @override
  String get chat_previewStreak => 'Streak';

  @override
  String get chat_previewGame => 'Jeu';

  @override
  String get chat_previewLocation => 'Position';

  @override
  String get chat_previewLiveLocation => 'Position en direct';

  @override
  String get chat_previewWin => 'Victoire';

  @override
  String chat_previewWithCaption(String label, String caption) {
    return '$label : $caption';
  }

  @override
  String get chat_seenReceiptsTitle => 'Montrer quand on a vu quelque chose';

  @override
  String get chat_seenReceiptsAsk1Line => 'Les accusés de lecture sont désactivés au départ. Activez-les ensemble quand vous voulez.';

  @override
  String get chat_seenReceiptsFailure => 'Impossible de modifier ce réglage. Réessaie.';

  @override
  String get chat_seenReceiptsOn => 'Activé pour vous deux. Les coches de lecture et les marques de vue des stories s\'affichent. Chacun de vous peut le désactiver.';

  @override
  String get chat_seenReceiptsMineOn => 'S\'activera quand vous l\'aurez activé tous les deux.';

  @override
  String get chat_seenReceiptsOff => 'Désactivé. Les coches de lecture et les marques de vue des stories restent masquées pour vous deux. Activez-les ensemble quand vous voulez.';

  @override
  String get chat_archivedReason => 'Cette conversation a été archivée et n\'est plus disponible.';

  @override
  String get chat_readOnlyReason => 'Cette discussion de couple est en lecture seule.';

  @override
  String get chat_jarOpensHint => 'Ouvre le bocal';

  @override
  String get chat_couplesTitle => 'Couples';

  @override
  String get chat_streakSending => 'Envoi…';

  @override
  String get chat_streakOpened => 'Ouvert';

  @override
  String chat_secondsShort(int count) {
    return '$count s';
  }

  @override
  String get chat_fileFallbackName => 'Fichier';

  @override
  String get chat_greetingNewYear => 'Bonne année';

  @override
  String get chat_greetingValentines => 'Joyeuse Saint-Valentin';

  @override
  String get chat_greetingChristmas => 'Joyeux Noël';

  @override
  String get chat_greetingEaster => 'Joyeuses Pâques';

  @override
  String get chat_greetingRamadan => 'Ramadan Moubarak';

  @override
  String get chat_greetingEid => 'Aïd Moubarak';

  @override
  String get chat_greetingAnniversary => 'Joyeux anniversaire de couple 💛';

  @override
  String get chat_greetingSixMonths => '6 mois ensemble 💛';

  @override
  String chat_greetingDayCount(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    return 'Jour $daysString ensemble 💛';
  }

  @override
  String chat_greetingBirthday(String title) {
    return '$title 🎂';
  }

  @override
  String get chat_errOffline => 'Tu sembles être hors ligne. Ton message sera envoyé quand tu te reconnecteras.';

  @override
  String get chat_errNoAccess => 'Tu n\'as plus accès à cette conversation.';

  @override
  String get chat_errArchived => 'Cette conversation a été archivée.';

  @override
  String get chat_errPayloadInvalid => 'Ce message n\'a pas pu être envoyé.';

  @override
  String get chat_errVoiceTooLong => 'Ce message vocal est trop long pour être envoyé.';

  @override
  String get chat_errVideoTooLarge => 'Cette vidéo est trop volumineuse pour être envoyée — essaie un clip plus court.';

  @override
  String get chat_errFileTooLarge => 'Ce fichier dépasse 25 Mo, il ne peut donc pas être envoyé.';

  @override
  String get chat_errPhotoTooLarge => 'Cette photo est trop volumineuse pour être envoyée.';

  @override
  String get chat_errVoiceFailed => 'Ce message vocal n\'a pas pu être envoyé. Essaie de l\'enregistrer à nouveau.';

  @override
  String get chat_errVideoFailed => 'Cette vidéo n\'a pas pu être envoyée. Essaie-en une autre.';

  @override
  String get chat_errFileFailed => 'Ce fichier n\'a pas pu être envoyé. Essaie-en un autre.';

  @override
  String get chat_errImageFailed => 'Cette image n\'a pas pu être envoyée. Essaie-en une autre.';

  @override
  String get chat_errRateLimited => 'Tu envoies très vite. Attends un instant et réessaie.';

  @override
  String get chat_errUnavailable => 'La discussion est temporairement indisponible. Réessaie dans un instant.';

  @override
  String get chat_errNotSent => 'Message non envoyé. Appuie pour réessayer.';

  @override
  String get chat_errLoadOffline => 'Tu sembles être hors ligne. Tes messages seront actualisés quand tu te reconnecteras.';

  @override
  String get chat_errLoadFailed => 'Tes messages n\'ont pas pu se charger pour le moment. Réessaie dans un instant.';

  @override
  String get chat_errConversationGone => 'Cette conversation n\'est plus disponible.';

  @override
  String get chat_errConversationGoneAccount => 'Cette conversation n\'est plus disponible pour ce compte.';

  @override
  String get chat_errImageGone => 'Cette image n\'est plus disponible.';

  @override
  String get chat_errVoiceGone => 'Ce message vocal n\'est plus disponible.';

  @override
  String get chat_errFileGone => 'Ce fichier n\'est plus disponible.';

  @override
  String get chat_errStreakGone => 'Ce streak n\'est plus disponible.';

  @override
  String get chat_errVideoGone => 'Cette vidéo n\'est plus disponible.';

  @override
  String get chat_errVideoTooLongSend => 'Cette vidéo est trop longue pour être envoyée.';

  @override
  String get chat_errImageType => 'Ce type de fichier n\'est pas pris en charge. Choisis une image JPG, PNG ou WebP.';

  @override
  String get chat_errImageTooLarge => 'Cette image est trop volumineuse pour être envoyée. Essaie-en une plus petite.';

  @override
  String get chat_errImageUnreadable => 'Cette image n\'a pas pu être lue. Essaie-en une autre.';

  @override
  String get chat_errVideoType => 'Ce type de fichier n\'est pas pris en charge. Choisis une vidéo MP4 ou MOV.';

  @override
  String get chat_errVideoOver500 => 'Cette vidéo dépasse 500 Mo. Raccourcis-la ou compresse-la avant de l\'envoyer.';

  @override
  String get chat_errVideoCompress => 'Cette vidéo n\'a pas pu être compressée assez pour être envoyée. Essaie de la raccourcir.';

  @override
  String get chat_errVideoOver3Min => 'Cette vidéo est trop longue. Raccourcis-la à 3 minutes ou moins.';

  @override
  String get chat_errClipTooShort => 'Ce clip est trop court pour être envoyé.';

  @override
  String get chat_errVideoUnreadable => 'Cette vidéo n\'a pas pu être lue. Essaie-en une autre.';

  @override
  String get chat_errVideoPrepare => 'Impossible de préparer cette vidéo. Réessaie.';

  @override
  String get chat_errMediaPrepare => 'Ce média n\'a pas pu être préparé. Essaie de le choisir à nouveau.';

  @override
  String get chat_errUnsentOne => 'Ton message non envoyé ne peut pas être distribué — cette discussion est maintenant en lecture seule. Tu peux le retirer.';

  @override
  String chat_errUnsentMany(int count) {
    return 'Tes $count messages non envoyés ne peuvent pas être distribués — cette discussion est maintenant en lecture seule. Tu peux les retirer.';
  }

  @override
  String get chat_fileUnsupported => 'Ce type de fichier ne peut pas être envoyé ici. Tu peux envoyer des fichiers PDF, Word, Excel, PowerPoint, texte et CSV.';

  @override
  String get chat_fileTooLarge => 'Ce fichier dépasse 25 Mo, il ne peut donc pas être envoyé ici.';

  @override
  String get chat_fileUnreadable => 'Ce fichier n\'a pas pu être ouvert. Essaie-en un autre.';

  @override
  String get chat_fileLeftOutOne => 'Un des documents n\'a pas pu être envoyé, il a donc été écarté. Tu peux envoyer des fichiers PDF, Word, Excel, PowerPoint, texte et CSV jusqu\'à 25 Mo.';

  @override
  String chat_fileLeftOutMany(int count) {
    return '$count des documents n\'ont pas pu être envoyés, ils ont donc été écartés. Tu peux envoyer des fichiers PDF, Word, Excel, PowerPoint, texte et CSV jusqu\'à 25 Mo.';
  }

  @override
  String get chat_importErrEmptyOrLarge => 'Cet export est vide ou dépasse la taille de fichier autorisée.';

  @override
  String get chat_importErrFileType => 'Choisis un export WhatsApp .txt ou .zip sans médias.';

  @override
  String get chat_importErrParticipants => 'Cet export contient plus de deux noms de participants.';

  @override
  String get chat_importErrTooManyMessages => 'Cet export contient plus de messages qu\'on ne peut en importer en toute sécurité.';

  @override
  String get chat_importErrNotTwoPerson => 'Nous n\'avons pas pu le lire comme un export WhatsApp à deux personnes.';

  @override
  String get chat_importErrArchiveText => 'L\'archive WhatsApp doit contenir exactement un export texte.';

  @override
  String get chat_importErrTextTooLarge => 'L\'export texte est trop volumineux.';

  @override
  String get chat_importErrDate => 'Nous n\'avons pas pu lire l\'une des dates de cet export WhatsApp.';

  @override
  String get chat_nameEnter => 'Entre un nom pour votre discussion.';

  @override
  String get chat_nameTooLong => 'Reste sous 30 caractères.';

  @override
  String get chat_you => 'Toi';

  @override
  String get chat_streakExpiredShort => 'Expiré';
}
