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
  String get planning_errClosed => 'La planification est fermée pour cette relation.';

  @override
  String get planning_errSignInAgain => 'Reconnecte-toi pour continuer à planifier.';

  @override
  String get planning_errRemovedByPartner => 'Ton partenaire a supprimé cet élément.';

  @override
  String get planning_errPartnerChangedThis => 'Ton partenaire vient de modifier cet élément.';

  @override
  String get planning_errLimitBlocksPerEntry => 'Cette page est pleine. Retire un bloc pour en ajouter un autre.';

  @override
  String get planning_errLimitItemsPerBlock => 'Cette liste est pleine. Commence une nouvelle liste pour en ajouter davantage.';

  @override
  String get planning_errLimitCategories => 'Tu as atteint le nombre maximal de catégories. Masque ou supprime-en une d\'abord.';

  @override
  String get planning_errLimitTextTooLong => 'Ce texte est trop long. Sépare-le en deux blocs.';

  @override
  String get planning_errLimitPinned => 'Tu peux épingler jusqu\'à 20 plans ici. Désépingle-en un pour épingler celui-ci.';

  @override
  String get planning_errLimitTableRows => 'Ce tableau est plein (500 lignes). Commence un nouveau tableau pour en ajouter davantage.';

  @override
  String get planning_errLimitContributions => 'Cet objectif est plein (5 000 entrées). Commence-en un nouveau pour continuer.';

  @override
  String get planning_errHabitDayTaken => 'Déjà compté pour ce jour.';

  @override
  String get planning_errPickDuplicate => 'C\'est déjà dans la liste.';

  @override
  String get planning_errGoalBelowZero => 'Cela ferait passer cet objectif sous zéro. Annule d\'abord une ligne « Déduit ».';

  @override
  String get planning_errLimitPhotos => 'Un bloc photo contient 10 photos. Ajoute un autre bloc photo.';

  @override
  String get planning_errLimitGeneric => 'C\'est au-dessus de la limite. Raccourcis et réessaie.';

  @override
  String get planning_errInvalidTitle => 'Donne-lui un titre (120 caractères maximum).';

  @override
  String get planning_errInvalidName => 'Donne-lui un nom (40 caractères maximum).';

  @override
  String get planning_errInvalidText => 'Écris quelque chose (500 caractères maximum).';

  @override
  String get planning_errInvalidAttribute => 'Une partie de la mise en forme n\'est pas prise en charge. Retire-la et enregistre à nouveau.';

  @override
  String get planning_errInvalidUrl => 'Saisis une adresse web qui commence par http:// ou https://.';

  @override
  String get planning_errInvalidAmount => 'Indique à quoi cela correspond et un montant, comme 12,50.';

  @override
  String get planning_errInvalidSplitShare => 'Sa part ne peut pas dépasser le montant.';

  @override
  String get planning_errInvalidSplitPct => 'Saisis un pourcentage de 0 à 100';

  @override
  String get planning_errInvalidRepeat => 'Une facture ne peut se répéter que chaque mois.';

  @override
  String get planning_errInvalidLabel => 'Donne-lui un nom (120 caractères maximum).';

  @override
  String get planning_errInvalidCurrency => 'Choisis une devise.';

  @override
  String get planning_errInvalidColumns => 'Donne un nom à chaque colonne (40 caractères maximum).';

  @override
  String get planning_errInvalidPhoto => 'Cette photo n\'a pas pu être ajoutée. Essaie-en une autre.';

  @override
  String get planning_errInvalidGeneric => 'Cela n\'a pas pu être enregistré. Vérifie et réessaie.';

  @override
  String get planning_errNetworkError => 'Impossible de joindre Attune. Vérifie ta connexion et réessaie.';

  @override
  String get planning_errPlusRequired => 'Cela fait partie de Plus.';

  @override
  String get planning_homeSearchTooltip => 'Rechercher des plans';

  @override
  String get planning_homeAboutTooltip => 'À propos du journal de couple';

  @override
  String get planning_homeTabPlanning => 'Planification';

  @override
  String get planning_homeTabCalendar => 'Calendrier';

  @override
  String get planning_homeLoadingCategories => 'Chargement des catégories';

  @override
  String planning_homeHiddenCount(int count) {
    return 'Masquées ($count)';
  }

  @override
  String get planning_homeNewCategory => 'Nouvelle catégorie';

  @override
  String get planning_homeSharedTitle => 'Partagé entre vous deux';

  @override
  String get planning_homeSharedBody => 'Tout ici est partagé : chacun de vous peut ajouter, modifier ou supprimer n\'importe quel plan, et vous voyez tous les deux chaque changement. Pour les pensées rien qu\'à toi, utilise ton journal de réflexion : personne d\'autre ne peut le voir.';

  @override
  String get planning_homeDoneTitle => 'Un plan terminé ?';

  @override
  String get planning_homeDoneBody => 'Marque-le comme terminé, ou choisis « Mettre de côté en douceur » dans son menu pour l\'archiver discrètement : personne n\'est prévenu, ses rappels s\'arrêtent, et Rouvrir le ramène.';

  @override
  String get planning_homeStartFromIdea => 'Partir d\'une idée';

  @override
  String get planning_homeSuggestedForYou => 'Suggéré pour vous';

  @override
  String get planning_homeMoreIdeas => 'Plus d\'idées';

  @override
  String get planning_homeBlankCategory => 'Catégorie vide';

  @override
  String get planning_homeBlankCategoryHint => 'Donne-lui un nom et construis son modèle toi-même';

  @override
  String get planning_homeLoadingIdeas => 'Chargement des idées';

  @override
  String get planning_homeIdeasError => 'Les idées n\'ont pas pu se charger. Tu peux quand même commencer une catégorie vide.';

  @override
  String get planning_homeOpeningMap => 'Ouverture de la carte…';

  @override
  String get planning_newPlanDatesHelp => 'Vos dates';

  @override
  String get planning_newPlanWhereTitle => 'Où allez-vous ?';

  @override
  String get planning_newPlanWhenTitle => 'Quel est le jour ?';

  @override
  String get planning_newPlanCreate => 'Créer';

  @override
  String get planning_newPlanNext => 'Suivant';

  @override
  String get planning_newPlanTitleLabel => 'Titre';

  @override
  String get planning_newPlanTitleError => 'Donne-lui un titre';

  @override
  String get planning_newPlanUseTemplate => 'Utiliser le modèle';

  @override
  String get planning_newPlanUseTemplatePlus => 'Utiliser le modèle, fonction Plus';

  @override
  String get planning_newPlanStartBlank => 'Partir de zéro';

  @override
  String planning_newPlanIdeaPicked(String idea) {
    return 'Nous ajouterons au plan de quoi parle $idea et des choses à essayer.';
  }

  @override
  String get planning_newPlanBrowseIdeas => 'Besoin d\'une idée ? Parcourir les idées';

  @override
  String get planning_newPlanDatesKnown => 'Je les connais';

  @override
  String get planning_newPlanPickDates => 'Choisir les dates';

  @override
  String get planning_newPlanDatesLater => 'Pas encore';

  @override
  String get planning_newPlanDatesLaterSubtitle => 'Choisissez-les ensemble dans le plan';

  @override
  String get planning_newPlanPickDate => 'Choisir la date';

  @override
  String get planning_newPlanBudget => 'Budget';

  @override
  String get planning_newPlanDetailMoney => 'Combien mets-tu de côté pour cet objectif ?';

  @override
  String get planning_newPlanDetailCount => 'Quel nombre vises-tu ?';

  @override
  String get planning_newPlanDetailChecklist => 'Pour quand veux-tu l\'avoir terminé ?';

  @override
  String get planning_newPlanDetailHabit => 'Combien de fois par semaine ?';

  @override
  String get planning_newPlanTarget => 'Objectif';

  @override
  String get planning_newPlanTargetNumber => 'Nombre visé';

  @override
  String get planning_newPlanSavedSoFar => 'Déjà mis de côté';

  @override
  String get planning_newPlanDoneSoFar => 'Déjà fait';

  @override
  String get planning_newPlanDestination => 'Destination';

  @override
  String get planning_newPlanSearchPlace => 'Rechercher un lieu';

  @override
  String get planning_newPlanTheDay => 'Le jour';

  @override
  String get planning_newPlanWhenLater => 'Vous hésitez encore ? Créez-le maintenant et ajoutez le jour plus tard.';

  @override
  String get planning_newPlanTargetDate => 'Date cible';

  @override
  String get planning_newPlanChooseOne => 'Choisis une réponse, ou touche Passer';

  @override
  String get planning_newPlanSkip => 'Passer';

  @override
  String planning_newPlanRange(String start, String end) {
    return 'du $start au $end';
  }

  @override
  String get planning_newPlanSelected => 'Sélectionné';

  @override
  String planning_newPlanTimesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois par semaine',
      one: 'Une fois par semaine',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToday => 'Aujourd\'hui';

  @override
  String get planning_countdownTomorrow => 'Demain';

  @override
  String get planning_countdownYesterday => 'Hier';

  @override
  String planning_countdownDaysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'il y a $count jour',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'encore $count jours',
      one: 'encore $count jour',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownChooseTitle => 'Compter jusqu\'à';

  @override
  String get planning_countdownDateFallback => 'Date';

  @override
  String get planning_countdownSingleDate => 'Une seule date';

  @override
  String get planning_countdownDateRange => 'Une date de début et une de fin';

  @override
  String get planning_countdownRemoveDate => 'Retirer la date';

  @override
  String get planning_countdownPartnerChangedCountdown => 'Ton partenaire vient de modifier le compte à rebours. Voici sa version.';

  @override
  String get planning_countdownPartnerChangedDate => 'Ton partenaire vient de modifier cette date. Voici sa version.';

  @override
  String get planning_countdownDefaultTitle => 'Compte à rebours';

  @override
  String planning_countdownSemantics(String title, String chip, String line, String days) {
    return 'Compte à rebours, $title. $chip, $line. $days';
  }

  @override
  String planning_countdownDaysGone(int gone, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total jours',
      one: '$total jour',
    );
    return '$gone sur $_temp0 écoulés.';
  }

  @override
  String planning_countdownDaysTogether(int day, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total jours',
      one: '$total jour',
    );
    return 'Jour $day sur $_temp0 ensemble.';
  }

  @override
  String get planning_countdownTogetherNow => 'Ensemble maintenant';

  @override
  String planning_countdownDayOf(int day, int total) {
    return 'Jour $day sur $total';
  }

  @override
  String get planning_countdownAllDaysGone => 'Tous ses jours sont passés.';

  @override
  String get planning_countdownNoDateYet => 'Pas encore de date';

  @override
  String get planning_countdownPickDate => 'Choisir une date';

  @override
  String planning_countdownNoDateSemantics(String title) {
    return 'Compte à rebours, $title. Pas encore de date. Choisis une date.';
  }

  @override
  String planning_countdownCountsTo(String title) {
    return 'Compte jusqu\'à : $title';
  }

  @override
  String get planning_countdownAddDateHintPoll => 'Fixez une date dans le sondage et le compte à rebours démarre.';

  @override
  String get planning_countdownAddDateHint => 'Ajoutez une date à ce plan et le compte à rebours démarre.';

  @override
  String planning_countdownDayUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToGoCaption => 'à attendre';

  @override
  String get planning_countdownAgoCaption => 'passés';

  @override
  String planning_countdownSaid(String headline, String line) {
    return 'Compte à rebours. $headline. $line';
  }

  @override
  String get planning_countdownThePoll => 'le sondage';

  @override
  String planning_countdownReadyWorks(String range, String couple) {
    return '$range convient à $couple';
  }

  @override
  String get planning_countdownLockStarts => 'Fixez-la et le compte à rebours démarre.';

  @override
  String get planning_countdownPickYourDates => 'Choisissez vos dates';

  @override
  String planning_countdownSuggestDates(String poll) {
    return 'Proposez quelques dates dans $poll et le compte à rebours démarre.';
  }

  @override
  String planning_countdownMarkDates(String poll) {
    return 'Indique les dates qui te conviennent dans $poll.';
  }

  @override
  String planning_countdownGoTo(String poll) {
    return 'Aller à $poll';
  }

  @override
  String planning_countdownTogetherSemantics(int day, int total) {
    return 'Compte à rebours. Ensemble maintenant. Jour $day sur $total';
  }

  @override
  String get planning_countdownLockIt => 'C\'est décidé';

  @override
  String get planning_dateIdea_beach_day_title => 'Journée à la plage';

  @override
  String get planning_dateIdea_beach_day_about => 'Une journée entière au bord de l\'eau, sans rien d\'autre à faire. L\'air salé et le sable vous ralentissent tous les deux.';

  @override
  String get planning_dateIdea_beach_day_activity1 => 'Préparer un pique-nique et prendre une enceinte';

  @override
  String get planning_dateIdea_beach_day_activity2 => 'Construire un château de sable et juger celui de l\'autre';

  @override
  String get planning_dateIdea_beach_day_activity3 => 'Nager, puis faire une sieste sous un parasol';

  @override
  String get planning_dateIdea_beach_day_activity4 => 'Rester jusqu\'au coucher du soleil';

  @override
  String get planning_dateIdea_hiking_title => 'Randonnée';

  @override
  String get planning_dateIdea_hiking_about => 'Choisissez un sentier et parcourez-le côte à côte. Marcher longtemps laisse la place de vraiment parler.';

  @override
  String get planning_dateIdea_hiking_activity1 => 'Choisir un sentier qui vous convient à tous les deux';

  @override
  String get planning_dateIdea_hiking_activity2 => 'Emporter de l\'eau et des en-cas à partager';

  @override
  String get planning_dateIdea_hiking_activity3 => 'S\'arrêter au plus beau point de vue pour des photos';

  @override
  String get planning_dateIdea_hiking_activity4 => 'Échanger des histoires sur le chemin du retour';

  @override
  String get planning_dateIdea_zoo_title => 'Zoo';

  @override
  String get planning_dateIdea_zoo_about => 'Promenez-vous devant les animaux comme des enfants. Il est facile de rire ensemble quand un singe vole la vedette.';

  @override
  String get planning_dateIdea_zoo_activity1 => 'Choisir chacun son animal préféré';

  @override
  String get planning_dateIdea_zoo_activity2 => 'Deviner ce que pense chaque animal';

  @override
  String get planning_dateIdea_zoo_activity3 => 'Partager un en-cas près de l\'étang';

  @override
  String get planning_dateIdea_zoo_activity4 => 'Prendre une photo rigolote à la boutique de souvenirs';

  @override
  String get planning_dateIdea_picnic_in_the_park_title => 'Pique-nique au parc';

  @override
  String get planning_dateIdea_picnic_in_the_park_about => 'Étalez une nappe sous un arbre et mangez lentement. De la nourriture simple dehors, c\'est comme de petites vacances.';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity1 => 'Emporter de la nourriture que vous aimez tous les deux';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity2 => 'Apporter une couverture et un ballon';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity3 => 'Ranger vos téléphones pendant une heure';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity4 => 'S\'allonger et deviner des formes dans les nuages';

  @override
  String get planning_dateIdea_sunset_walk_title => 'Balade au coucher du soleil';

  @override
  String get planning_dateIdea_sunset_walk_about => 'Marchez pendant que la journée se rafraîchit et que le ciel change de couleur. C\'est une façon douce de finir la journée ensemble.';

  @override
  String get planning_dateIdea_sunset_walk_activity1 => 'Choisir un parcours avec une belle vue';

  @override
  String get planning_dateIdea_sunset_walk_activity2 => 'Se tenir la main et marcher lentement';

  @override
  String get planning_dateIdea_sunset_walk_activity3 => 'Se raconter le meilleur moment de sa journée';

  @override
  String get planning_dateIdea_sunset_walk_activity4 => 'Prendre une photo du ciel';

  @override
  String get planning_dateIdea_stargazing_title => 'Observation des étoiles';

  @override
  String get planning_dateIdea_stargazing_about => 'Trouvez un endroit sombre et levez les yeux ensemble. Se sentir tout petit sous le ciel rend votre conversation plus profonde.';

  @override
  String get planning_dateIdea_stargazing_activity1 => 'Apporter un tapis et une couverture légère';

  @override
  String get planning_dateIdea_stargazing_activity2 => 'Trouver l\'étoile la plus brillante et lui donner un nom';

  @override
  String get planning_dateIdea_stargazing_activity3 => 'Faire chacun un vœu';

  @override
  String get planning_dateIdea_stargazing_activity4 => 'Rester jusqu\'à voir une étoile filante';

  @override
  String get planning_dateIdea_fishing_title => 'Pêche';

  @override
  String get planning_dateIdea_fishing_about => 'Asseyez-vous au bord de l\'eau, ligne à l\'eau, sans vous presser. L\'attente tranquille se prête à une conversation facile.';

  @override
  String get planning_dateIdea_fishing_activity1 => 'Choisir un coin calme au bord d\'une rivière ou d\'un lac';

  @override
  String get planning_dateIdea_fishing_activity2 => 'Apporter des en-cas et des boissons fraîches';

  @override
  String get planning_dateIdea_fishing_activity3 => 'Voir qui attrape le premier poisson';

  @override
  String get planning_dateIdea_fishing_activity4 => 'Cuisiner la prise si possible';

  @override
  String get planning_dateIdea_botanical_garden_title => 'Jardin botanique';

  @override
  String get planning_dateIdea_botanical_garden_about => 'Flânez dans des allées de fleurs et d\'arbres inhabituels. C\'est calme, joli et léger pour le budget.';

  @override
  String get planning_dateIdea_botanical_garden_activity1 => 'Trouver la plante la plus étrange possible';

  @override
  String get planning_dateIdea_botanical_garden_activity2 => 'S\'asseoir sur un banc et observer les passants';

  @override
  String get planning_dateIdea_botanical_garden_activity3 => 'Se prendre en photo au milieu des fleurs';

  @override
  String get planning_dateIdea_botanical_garden_activity4 => 'Choisir une plante à faire pousser à la maison';

  @override
  String get planning_dateIdea_bike_ride_title => 'Balade à vélo';

  @override
  String get planning_dateIdea_bike_ride_about => 'Pédalez vers un endroit où vous n\'êtes jamais allés. Avancer côte à côte vous garde au même rythme.';

  @override
  String get planning_dateIdea_bike_ride_activity1 => 'Prévoir une boucle avec une pause pour boire un verre';

  @override
  String get planning_dateIdea_bike_ride_activity2 => 'Faire la course jusqu\'au prochain virage';

  @override
  String get planning_dateIdea_bike_ride_activity3 => 'Rouler doucement en discutant';

  @override
  String get planning_dateIdea_bike_ride_activity4 => 'S\'arrêter à un point de vue pour se reposer';

  @override
  String get planning_dateIdea_sunrise_watch_title => 'Lever de soleil';

  @override
  String get planning_dateIdea_sunrise_watch_about => 'Levez-vous tôt et regardez le jour commencer ensemble. Un début de journée aussi calme reste en mémoire.';

  @override
  String get planning_dateIdea_sunrise_watch_activity1 => 'Choisir un endroit avec un horizon dégagé';

  @override
  String get planning_dateIdea_sunrise_watch_activity2 => 'Apporter une boisson chaude et une couverture';

  @override
  String get planning_dateIdea_sunrise_watch_activity3 => 'Dire ce qu\'on espère de la journée';

  @override
  String get planning_dateIdea_sunrise_watch_activity4 => 'Prendre le petit-déjeuner ensuite';

  @override
  String get planning_dateIdea_bird_watching_title => 'Observation des oiseaux';

  @override
  String get planning_dateIdea_bird_watching_about => 'Ralentissez et repérez des oiseaux dans un parc ou un jardin. Remarquer ensemble les petites choses est une façon paisible de se rapprocher.';

  @override
  String get planning_dateIdea_bird_watching_activity1 => 'Apporter un carnet pour noter ce que vous voyez';

  @override
  String get planning_dateIdea_bird_watching_activity2 => 'Donner un nom drôle à chaque oiseau';

  @override
  String get planning_dateIdea_bird_watching_activity3 => 'Rester immobiles et écouter les chants';

  @override
  String get planning_dateIdea_bird_watching_activity4 => 'Rivaliser pour l\'observation la plus rare';

  @override
  String get planning_dateIdea_plant_something_together_title => 'Planter quelque chose ensemble';

  @override
  String get planning_dateIdea_plant_something_together_about => 'Plantez une graine, un arbre ou un pot d\'herbes aromatiques dont vous prendrez soin tous les deux. Le voir pousser vous donne un projet commun.';

  @override
  String get planning_dateIdea_plant_something_together_activity1 => 'Choisir une plante que vous appréciez tous les deux';

  @override
  String get planning_dateIdea_plant_something_together_activity2 => 'Creuser et la mettre en pot ensemble';

  @override
  String get planning_dateIdea_plant_something_together_activity3 => 'Lui choisir un nom';

  @override
  String get planning_dateIdea_plant_something_together_activity4 => 'Fixer un jour par semaine pour l\'arroser';

  @override
  String get planning_dateIdea_lakeside_stroll_title => 'Promenade au bord de l\'eau';

  @override
  String get planning_dateIdea_lakeside_stroll_about => 'Longez un lac, une rivière ou une lagune à petit rythme. L\'eau aide à se détendre.';

  @override
  String get planning_dateIdea_lakeside_stroll_activity1 => 'Faire le tour complet';

  @override
  String get planning_dateIdea_lakeside_stroll_activity2 => 'Faire des ricochets';

  @override
  String get planning_dateIdea_lakeside_stroll_activity3 => 'Trouver un banc pour s\'asseoir';

  @override
  String get planning_dateIdea_lakeside_stroll_activity4 => 'Partager une boisson fraîche à la fin';

  @override
  String get planning_dateIdea_bowling_title => 'Bowling';

  @override
  String get planning_dateIdea_bowling_about => 'Quelques parties de compétition amicale avec plein de rires. Personne n\'est doué, et c\'est ça le plaisir.';

  @override
  String get planning_dateIdea_bowling_activity1 => 'Inventer des noms d\'équipe rigolos';

  @override
  String get planning_dateIdea_bowling_activity2 => 'Parier un petit prix sur le gagnant';

  @override
  String get planning_dateIdea_bowling_activity3 => 'Tenter chacun un tir spectaculaire';

  @override
  String get planning_dateIdea_bowling_activity4 => 'Fêter chaque strike avec une danse';

  @override
  String get planning_dateIdea_ice_skating_title => 'Patinage sur glace';

  @override
  String get planning_dateIdea_ice_skating_about => 'Accrochez-vous, vacillez et riez en glissant sur la patinoire. Vous aider à rester debout renforce la confiance.';

  @override
  String get planning_dateIdea_ice_skating_activity1 => 'Se tenir la main pour le premier tour';

  @override
  String get planning_dateIdea_ice_skating_activity2 => 'Faire la course sur un tour';

  @override
  String get planning_dateIdea_ice_skating_activity3 => 'Faire une pause avec une boisson chaude';

  @override
  String get planning_dateIdea_ice_skating_activity4 => 'Essayer de patiner en arrière';

  @override
  String get planning_dateIdea_dance_class_title => 'Cours de danse';

  @override
  String get planning_dateIdea_dance_class_about => 'Apprenez quelques pas ensemble avec quelqu\'un qui sait comment faire. Bouger en rythme est une belle façon de se rapprocher.';

  @override
  String get planning_dateIdea_dance_class_activity1 => 'S\'inscrire à un cours pour débutants';

  @override
  String get planning_dateIdea_dance_class_activity2 => 'Rire de ses propres erreurs';

  @override
  String get planning_dateIdea_dance_class_activity3 => 'Répéter les pas à la maison';

  @override
  String get planning_dateIdea_dance_class_activity4 => 'Choisir une chanson sur laquelle danser';

  @override
  String get planning_dateIdea_swim_together_title => 'Nager ensemble';

  @override
  String get planning_dateIdea_swim_together_about => 'Passez un après-midi à la piscine, à la mer ou dans une rivière. C\'est une façon fraîche et facile de jouer et de bouger.';

  @override
  String get planning_dateIdea_swim_together_activity1 => 'Faire la course sur une longueur';

  @override
  String get planning_dateIdea_swim_together_activity2 => 'Jouer à s\'éclabousser';

  @override
  String get planning_dateIdea_swim_together_activity3 => 'Flotter en discutant';

  @override
  String get planning_dateIdea_swim_together_activity4 => 'Se sécher avec un en-cas frais';

  @override
  String get planning_dateIdea_badminton_or_tennis_title => 'Badminton ou tennis';

  @override
  String get planning_dateIdea_badminton_or_tennis_about => 'Renvoyez-vous la balle en comptant les points sans prise de tête. Un peu de rivalité garde l\'ambiance vive.';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity1 => 'Faire l\'échange le plus long possible';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity2 => 'Jouer au premier à dix points';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity3 => 'Changer de côté pour équilibrer';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity4 => 'Celui qui perd paie les boissons fraîches';

  @override
  String get planning_dateIdea_morning_run_title => 'Course du matin';

  @override
  String get planning_dateIdea_morning_run_about => 'Courez ou trottinez au même rythme tranquille avant que la journée commence. Vous finissez en forme, et vous l\'avez fait ensemble.';

  @override
  String get planning_dateIdea_morning_run_activity1 => 'Choisir un parcours plat et simple';

  @override
  String get planning_dateIdea_morning_run_activity2 => 'Trouver une allure qui vous plaît à tous les deux';

  @override
  String get planning_dateIdea_morning_run_activity3 => 'Marcher pour récupérer';

  @override
  String get planning_dateIdea_morning_run_activity4 => 'S\'étirer et prendre le petit-déjeuner ensuite';

  @override
  String get planning_dateIdea_yoga_together_title => 'Yoga à deux';

  @override
  String get planning_dateIdea_yoga_together_about => 'Suivez une séance de yoga douce côte à côte. Elle étire le corps et calme l\'esprit.';

  @override
  String get planning_dateIdea_yoga_together_activity1 => 'Dérouler deux tapis ou deux serviettes';

  @override
  String get planning_dateIdea_yoga_together_activity2 => 'Suivre une vidéo pour débutants';

  @override
  String get planning_dateIdea_yoga_together_activity3 => 'Essayer une posture à deux';

  @override
  String get planning_dateIdea_yoga_together_activity4 => 'Finir par quelques minutes de calme';

  @override
  String get planning_dateIdea_mini_golf_title => 'Mini-golf';

  @override
  String get planning_dateIdea_mini_golf_about => 'Faites passer la balle à travers des obstacles rigolos et comptez les points. C\'est pas cher, drôle et facile pour tout le monde.';

  @override
  String get planning_dateIdea_mini_golf_activity1 => 'Donner un nom à vos balles';

  @override
  String get planning_dateIdea_mini_golf_activity2 => 'Se donner un handicap l\'un à l\'autre';

  @override
  String get planning_dateIdea_mini_golf_activity3 => 'Tenter un coup spectaculaire au dernier trou';

  @override
  String get planning_dateIdea_mini_golf_activity4 => 'Le gagnant choisit le dessert';

  @override
  String get planning_dateIdea_rock_climbing_title => 'Escalade';

  @override
  String get planning_dateIdea_rock_climbing_about => 'Essayez un mur d\'escalade en salle et encouragez-vous l\'un l\'autre. Se faire confiance au bout de la corde crée de la proximité.';

  @override
  String get planning_dateIdea_rock_climbing_activity1 => 'Réserver une séance pour débutants';

  @override
  String get planning_dateIdea_rock_climbing_activity2 => 'Choisir chacun une voie';

  @override
  String get planning_dateIdea_rock_climbing_activity3 => 'Encourager depuis le sol';

  @override
  String get planning_dateIdea_rock_climbing_activity4 => 'Partager un en-cas une fois terminé';

  @override
  String get planning_dateIdea_football_kickabout_title => 'Partie de foot entre nous';

  @override
  String get planning_dateIdea_football_kickabout_about => 'Échangez-vous un ballon sur un terrain dégagé ou dans la rue. Un jeu simple, avec de la place pour une compétition amicale.';

  @override
  String get planning_dateIdea_football_kickabout_activity1 => 'Se tirer des penaltys';

  @override
  String get planning_dateIdea_football_kickabout_activity2 => 'Jouer en passes à deux touches';

  @override
  String get planning_dateIdea_football_kickabout_activity3 => 'Faire des buts avec des chaussures';

  @override
  String get planning_dateIdea_football_kickabout_activity4 => 'Se serrer la main et déclarer match nul';

  @override
  String get planning_dateIdea_roller_skating_title => 'Patin à roulettes';

  @override
  String get planning_dateIdea_roller_skating_about => 'Enfilez des patins et roulez sur une piste ou un chemin lisse. C\'est ludique et un peu nostalgique.';

  @override
  String get planning_dateIdea_roller_skating_activity1 => 'Se tenir la main pour le premier tour';

  @override
  String get planning_dateIdea_roller_skating_activity2 => 'Choisir une playlist rétro';

  @override
  String get planning_dateIdea_roller_skating_activity3 => 'Tenter un tour sur soi-même';

  @override
  String get planning_dateIdea_roller_skating_activity4 => 'Se récompenser avec un en-cas';

  @override
  String get planning_dateIdea_couples_workout_title => 'Séance de sport à deux';

  @override
  String get planning_dateIdea_couples_workout_about => 'Faites une courte séance à la maison et poussez-vous l\'un l\'autre. Transpirer côte à côte est une forme discrète de travail d\'équipe.';

  @override
  String get planning_dateIdea_couples_workout_activity1 => 'Choisir cinq exercices simples';

  @override
  String get planning_dateIdea_couples_workout_activity2 => 'Compter les répétitions de l\'autre';

  @override
  String get planning_dateIdea_couples_workout_activity3 => 'Faire un défi de gainage';

  @override
  String get planning_dateIdea_couples_workout_activity4 => 'Récupérer avec de l\'eau et un étirement';

  @override
  String get planning_dateIdea_walk_and_talk_title => 'Marcher et parler';

  @override
  String get planning_dateIdea_walk_and_talk_about => 'Partez pour une longue marche rapide sans destination. Marcher rend la conversation plus facile, surtout pour les grands sujets.';

  @override
  String get planning_dateIdea_walk_and_talk_activity1 => 'Choisir un quartier que vous ne connaissez pas';

  @override
  String get planning_dateIdea_walk_and_talk_activity2 => 'Laisser les téléphones dans les poches';

  @override
  String get planning_dateIdea_walk_and_talk_activity3 => 'Se poser une grande question';

  @override
  String get planning_dateIdea_walk_and_talk_activity4 => 'Finir à un endroit où grignoter';

  @override
  String get planning_dateIdea_video_games_title => 'Jeux vidéo';

  @override
  String get planning_dateIdea_video_games_about => 'Choisissez un jeu auquel jouer ensemble, en équipe ou en rivaux. Gagner et perdre ensemble fait de bonnes histoires.';

  @override
  String get planning_dateIdea_video_games_activity1 => 'Choisir un jeu coopératif';

  @override
  String get planning_dateIdea_video_games_activity2 => 'Faire une revanche rapide';

  @override
  String get planning_dateIdea_video_games_activity3 => 'Laisser le perdant choisir les en-cas';

  @override
  String get planning_dateIdea_video_games_activity4 => 'S\'apprendre un nouveau jeu';

  @override
  String get planning_dateIdea_puzzle_games_title => 'Jeux de réflexion';

  @override
  String get planning_dateIdea_puzzle_games_about => 'Cherchez ensemble des énigmes, casse-têtes ou problèmes de logique, côte à côte. Résoudre des problèmes à deux fait du bien.';

  @override
  String get planning_dateIdea_puzzle_games_activity1 => 'Choisir un livre ou une appli d\'énigmes';

  @override
  String get planning_dateIdea_puzzle_games_activity2 => 'Faire la course pour en résoudre une chacun';

  @override
  String get planning_dateIdea_puzzle_games_activity3 => 'S\'inventer des énigmes';

  @override
  String get planning_dateIdea_puzzle_games_activity4 => 'Fêter chaque énigme difficile résolue';

  @override
  String get planning_dateIdea_game_night_title => 'Soirée jeux';

  @override
  String get planning_dateIdea_game_night_about => 'Dégagez la table et jouez à vos jeux préférés. C\'est simple, pas cher, et ça fait toujours rire.';

  @override
  String get planning_dateIdea_game_night_activity1 => 'Choisir trois jeux à alterner';

  @override
  String get planning_dateIdea_game_night_activity2 => 'Tenir le score au fil de la soirée';

  @override
  String get planning_dateIdea_game_night_activity3 => 'Fixer un prix rigolo';

  @override
  String get planning_dateIdea_game_night_activity4 => 'Préparer des en-cas à partager';

  @override
  String get planning_dateIdea_card_tournament_title => 'Tournoi de cartes';

  @override
  String get planning_dateIdea_card_tournament_about => 'Jouez à quelques jeux de cartes et tenez un tableau des scores sur l\'ensemble. De petits enjeux rendent la soirée excitante.';

  @override
  String get planning_dateIdea_card_tournament_activity1 => 'Jouer à trois jeux de cartes différents';

  @override
  String get planning_dateIdea_card_tournament_activity2 => 'Tenir un tableau des scores sur papier';

  @override
  String get planning_dateIdea_card_tournament_activity3 => 'Fixer une récompense pour le gagnant';

  @override
  String get planning_dateIdea_card_tournament_activity4 => 'S\'apprendre un jeu';

  @override
  String get planning_dateIdea_trivia_night_title => 'Soirée quiz';

  @override
  String get planning_dateIdea_trivia_night_about => 'Interrogez-vous sur des sujets que vous connaissez et d\'autres que vous ne connaissez pas. Vous découvrez ce que l\'autre sait.';

  @override
  String get planning_dateIdea_trivia_night_activity1 => 'Écrire dix questions chacun';

  @override
  String get planning_dateIdea_trivia_night_activity2 => 'Créer une catégorie pour l\'autre';

  @override
  String get planning_dateIdea_trivia_night_activity3 => 'Compter les points';

  @override
  String get planning_dateIdea_trivia_night_activity4 => 'Le perdant fait la vaisselle';

  @override
  String get planning_dateIdea_scavenger_hunt_title => 'Chasse au trésor';

  @override
  String get planning_dateIdea_scavenger_hunt_about => 'Cachez des indices l\'un pour l\'autre dans la maison ou le quartier. La poursuite fait la moitié du plaisir.';

  @override
  String get planning_dateIdea_scavenger_hunt_activity1 => 'Écrire cinq indices chacun';

  @override
  String get planning_dateIdea_scavenger_hunt_activity2 => 'Cacher un petit cadeau à la fin';

  @override
  String get planning_dateIdea_scavenger_hunt_activity3 => 'Se chronométrer l\'un l\'autre';

  @override
  String get planning_dateIdea_scavenger_hunt_activity4 => 'Échanger les rôles et recommencer';

  @override
  String get planning_dateIdea_escape_room_title => 'Escape game';

  @override
  String get planning_dateIdea_escape_room_about => 'Travaillez ensemble pour résoudre des énigmes avant la fin du temps. Cela montre comment vous réfléchissez à deux.';

  @override
  String get planning_dateIdea_escape_room_activity1 => 'Réserver une salle adaptée aux débutants';

  @override
  String get planning_dateIdea_escape_room_activity2 => 'Se répartir les énigmes';

  @override
  String get planning_dateIdea_escape_room_activity3 => 'Dire ses idées à voix haute';

  @override
  String get planning_dateIdea_escape_room_activity4 => 'En parler ensuite';

  @override
  String get planning_dateIdea_arcade_visit_title => 'Salle d\'arcade';

  @override
  String get planning_dateIdea_arcade_visit_about => 'Passez un après-midi sur des jeux d\'arcade classiques et des lots à gagner. Du jeu pur, sans rien à prouver.';

  @override
  String get planning_dateIdea_arcade_visit_activity1 => 'Fixer un budget de jetons chacun';

  @override
  String get planning_dateIdea_arcade_visit_activity2 => 'Faire la course sur un jeu';

  @override
  String get planning_dateIdea_arcade_visit_activity3 => 'Essayer de gagner un lot rigolo';

  @override
  String get planning_dateIdea_arcade_visit_activity4 => 'Partager un gros en-cas';

  @override
  String get planning_dateIdea_charades_title => 'Mimes';

  @override
  String get planning_dateIdea_charades_about => 'Mimez des mots sans un son et devinez ceux de l\'autre. Vous rirez en quelques minutes.';

  @override
  String get planning_dateIdea_charades_activity1 => 'Écrire des mots sur de petits papiers';

  @override
  String get planning_dateIdea_charades_activity2 => 'Régler un minuteur d\'une minute';

  @override
  String get planning_dateIdea_charades_activity3 => 'Mimer un film ou une chanson';

  @override
  String get planning_dateIdea_charades_activity4 => 'Essayer de se faire rire';

  @override
  String get planning_dateIdea_ludo_night_title => 'Soirée Ludo';

  @override
  String get planning_dateIdea_ludo_night_about => 'Jouez à un jeu de plateau classique que vous connaissez tous les deux depuis l\'enfance. La triche amicale est encouragée.';

  @override
  String get planning_dateIdea_ludo_night_activity1 => 'Lancer le dé pour savoir qui commence';

  @override
  String get planning_dateIdea_ludo_night_activity2 => 'Fixer un petit prix';

  @override
  String get planning_dateIdea_ludo_night_activity3 => 'Jouer une deuxième partie';

  @override
  String get planning_dateIdea_ludo_night_activity4 => 'Raconter des souvenirs de jeux d\'enfance';

  @override
  String get planning_dateIdea_draw_and_guess_title => 'Dessiner et deviner';

  @override
  String get planning_dateIdea_draw_and_guess_about => 'Dessinez à tour de rôle et devinez de quoi il s\'agit. Ce sont les mauvais dessins qui rendent le jeu bon.';

  @override
  String get planning_dateIdea_draw_and_guess_activity1 => 'Écrire des idées sur de petits papiers';

  @override
  String get planning_dateIdea_draw_and_guess_activity2 => 'Dessiner pendant trente secondes';

  @override
  String get planning_dateIdea_draw_and_guess_activity3 => 'Essayer avec la main non dominante';

  @override
  String get planning_dateIdea_draw_and_guess_activity4 => 'Garder les meilleurs dessins';

  @override
  String get planning_dateIdea_jigsaw_puzzle_title => 'Puzzle';

  @override
  String get planning_dateIdea_jigsaw_puzzle_about => 'Passez une soirée sur un grand puzzle. Vous travaillez ensemble sur une seule chose, et il en reste quelque chose à regarder.';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity1 => 'Trier d\'abord les pièces de bordure';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity2 => 'Partager une théière';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity3 => 'Mettre de la musique';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity4 => 'L\'encadrer si vous l\'aimez';

  @override
  String get planning_dateIdea_word_games_title => 'Jeux de mots';

  @override
  String get planning_dateIdea_word_games_about => 'Jouez au Scrabble, aux chaînes de mots ou à n\'importe quel jeu de mots. C\'est calme et malin, et une bonne excuse pour parler.';

  @override
  String get planning_dateIdea_word_games_activity1 => 'Faire une partie de Scrabble';

  @override
  String get planning_dateIdea_word_games_activity2 => 'Essayer les chaînes de mots en voiture';

  @override
  String get planning_dateIdea_word_games_activity3 => 'Inventer un nouveau mot et son sens';

  @override
  String get planning_dateIdea_word_games_activity4 => 'Choisir un thème pour chaque manche';

  @override
  String get planning_dateIdea_oware_or_draughts_title => 'Awalé ou dames';

  @override
  String get planning_dateIdea_oware_or_draughts_about => 'Jouez à un jeu de stratégie classique sur un plateau. Réfléchir en silence l\'un à côté de l\'autre est une belle forme de proximité.';

  @override
  String get planning_dateIdea_oware_or_draughts_activity1 => 'Installer le plateau avec des en-cas';

  @override
  String get planning_dateIdea_oware_or_draughts_activity2 => 'Jouer au meilleur des trois';

  @override
  String get planning_dateIdea_oware_or_draughts_activity3 => 'Se laisser reprendre un coup chacun';

  @override
  String get planning_dateIdea_oware_or_draughts_activity4 => 'Apprendre les règles à un ami plus tard';

  @override
  String get planning_dateIdea_movie_night_at_home_title => 'Soirée cinéma à la maison';

  @override
  String get planning_dateIdea_movie_night_at_home_about => 'Choisissez un film, tamisez les lumières et installez-vous. C\'est simple et confortable, et toujours une bonne soirée.';

  @override
  String get planning_dateIdea_movie_night_at_home_activity1 => 'Choisir le film à tour de rôle';

  @override
  String get planning_dateIdea_movie_night_at_home_activity2 => 'Préparer du pop-corn ou d\'autres en-cas';

  @override
  String get planning_dateIdea_movie_night_at_home_activity3 => 'Installer des coussins et des couvertures';

  @override
  String get planning_dateIdea_movie_night_at_home_activity4 => 'Parler de la fin';

  @override
  String get planning_dateIdea_blanket_fort_title => 'Cabane en couvertures';

  @override
  String get planning_dateIdea_blanket_fort_about => 'Construisez une cabane avec des couvertures et des coussins et cachez-vous dedans. Vous retombez en enfance.';

  @override
  String get planning_dateIdea_blanket_fort_activity1 => 'Utiliser des chaises et des draps pour la structure';

  @override
  String get planning_dateIdea_blanket_fort_activity2 => 'Ajouter des guirlandes lumineuses si vous en avez';

  @override
  String get planning_dateIdea_blanket_fort_activity3 => 'Apporter des en-cas et des coussins';

  @override
  String get planning_dateIdea_blanket_fort_activity4 => 'Lire ou regarder quelque chose à l\'intérieur';

  @override
  String get planning_dateIdea_breakfast_in_bed_title => 'Petit-déjeuner au lit';

  @override
  String get planning_dateIdea_breakfast_in_bed_about => 'Préparez le petit-déjeuner et apportez-le au lit. Un début de journée lent rend toute la journée plus douce.';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity1 => 'Cuisiner quelque chose de simple mais spécial';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity2 => 'Ajouter des fleurs ou un mot';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity3 => 'Manger lentement et parler';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity4 => 'Laisser les téléphones de côté jusqu\'à la fin';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_title => 'Dîner aux chandelles à la maison';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_about => 'Mettez la table avec soin, allumez des bougies et cuisinez un bon repas. Faire un effort à la maison rend la soirée spéciale.';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity1 => 'Prévoir un menu pour deux';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity2 => 'Mettre la table avec soin';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity3 => 'Mettre une musique douce';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity4 => 'Partager une chose dont on est reconnaissant';

  @override
  String get planning_dateIdea_photo_album_night_title => 'Soirée album photo';

  @override
  String get planning_dateIdea_photo_album_night_about => 'Feuilletez de vieilles photos et rappelez-vous les bons moments. Voir le chemin parcouru fait chaud au cœur.';

  @override
  String get planning_dateIdea_photo_album_night_activity1 => 'Choisir chacun sa photo préférée';

  @override
  String get planning_dateIdea_photo_album_night_activity2 => 'Raconter l\'histoire derrière chacune';

  @override
  String get planning_dateIdea_photo_album_night_activity3 => 'En choisir quelques-unes à imprimer';

  @override
  String get planning_dateIdea_photo_album_night_activity4 => 'Ajouter une nouvelle photo de ce soir';

  @override
  String get planning_dateIdea_indoor_picnic_title => 'Pique-nique à l\'intérieur';

  @override
  String get planning_dateIdea_indoor_picnic_about => 'Étalez une nappe par terre et mangez comme si vous étiez dehors. La pluie ne peut pas l\'annuler.';

  @override
  String get planning_dateIdea_indoor_picnic_activity1 => 'Étaler une nappe ou une couverture';

  @override
  String get planning_dateIdea_indoor_picnic_activity2 => 'Préparer des choses à manger avec les doigts';

  @override
  String get planning_dateIdea_indoor_picnic_activity3 => 'Mettre de la musique';

  @override
  String get planning_dateIdea_indoor_picnic_activity4 => 'Faire comme si vous étiez en vacances';

  @override
  String get planning_dateIdea_karaoke_at_home_title => 'Karaoké à la maison';

  @override
  String get planning_dateIdea_karaoke_at_home_about => 'Chantez vos chansons préférées aussi mal ou aussi bien que vous voulez. C\'est une super façon de faire les fous ensemble.';

  @override
  String get planning_dateIdea_karaoke_at_home_activity1 => 'Trouver des vidéos avec paroles en ligne';

  @override
  String get planning_dateIdea_karaoke_at_home_activity2 => 'Faire une playlist de duos';

  @override
  String get planning_dateIdea_karaoke_at_home_activity3 => 'Choisir une chanson pour l\'autre';

  @override
  String get planning_dateIdea_karaoke_at_home_activity4 => 'Se donner une note';

  @override
  String get planning_dateIdea_bake_together_title => 'Pâtisser ensemble';

  @override
  String get planning_dateIdea_bake_together_about => 'Faites un gâteau, du pain ou des biscuits de A à Z. La cuisine sent merveilleusement bon et vous avez quelque chose à partager.';

  @override
  String get planning_dateIdea_bake_together_activity1 => 'Choisir une recette que vous n\'avez pas encore essayée';

  @override
  String get planning_dateIdea_bake_together_activity2 => 'Se répartir les étapes';

  @override
  String get planning_dateIdea_bake_together_activity3 => 'Le décorer ensemble';

  @override
  String get planning_dateIdea_bake_together_activity4 => 'Partager une part avec un voisin';

  @override
  String get planning_dateIdea_read_together_title => 'Lire ensemble';

  @override
  String get planning_dateIdea_read_together_about => 'Asseyez-vous côte à côte et lisez, ou lisez à voix haute l\'un pour l\'autre. C\'est une façon calme d\'être proches.';

  @override
  String get planning_dateIdea_read_together_activity1 => 'Choisir un livre à lire à voix haute';

  @override
  String get planning_dateIdea_read_together_activity2 => 'Alterner les pages';

  @override
  String get planning_dateIdea_read_together_activity3 => 'Partager une phrase préférée';

  @override
  String get planning_dateIdea_read_together_activity4 => 'Préparer du thé ou une boisson chaude';

  @override
  String get planning_dateIdea_series_marathon_title => 'Marathon de série';

  @override
  String get planning_dateIdea_series_marathon_about => 'Choisissez une série et regardez plusieurs épisodes d\'affilée. Suivre quelque chose ensemble vous donne de quoi parler.';

  @override
  String get planning_dateIdea_series_marathon_activity1 => 'Choisir une nouvelle série ensemble';

  @override
  String get planning_dateIdea_series_marathon_activity2 => 'Préparer les en-cas à l\'avance';

  @override
  String get planning_dateIdea_series_marathon_activity3 => 'Faire une pause pour deviner la suite';

  @override
  String get planning_dateIdea_series_marathon_activity4 => 'Prévoir la soirée suivante pour continuer';

  @override
  String get planning_dateIdea_music_swap_night_title => 'Soirée échange de musique';

  @override
  String get planning_dateIdea_music_swap_night_about => 'Passez à tour de rôle des chansons qui comptent pour vous et dites pourquoi. La musique en dit long sur chacun.';

  @override
  String get planning_dateIdea_music_swap_night_activity1 => 'Choisir cinq chansons chacun';

  @override
  String get planning_dateIdea_music_swap_night_activity2 => 'Expliquer ce que chacune signifie pour vous';

  @override
  String get planning_dateIdea_music_swap_night_activity3 => 'Faire une playlist commune';

  @override
  String get planning_dateIdea_music_swap_night_activity4 => 'Danser sur la meilleure';

  @override
  String get planning_dateIdea_dream_home_planning_title => 'Imaginer la maison de vos rêves';

  @override
  String get planning_dateIdea_dream_home_planning_about => 'Décrivez la maison que vous aimeriez partager un jour et dessinez-la. C\'est une façon douce de parler d\'avenir.';

  @override
  String get planning_dateIdea_dream_home_planning_activity1 => 'Dessiner un plan approximatif';

  @override
  String get planning_dateIdea_dream_home_planning_activity2 => 'Choisir des couleurs et des meubles';

  @override
  String get planning_dateIdea_dream_home_planning_activity3 => 'Décider où va le jardin';

  @override
  String get planning_dateIdea_dream_home_planning_activity4 => 'Garder une liste de vos meilleures idées';

  @override
  String get planning_dateIdea_slow_morning_in_title => 'Matinée tranquille à la maison';

  @override
  String get planning_dateIdea_slow_morning_in_about => 'Restez chez vous, dormez un peu plus longtemps et ne faites rien de particulier. Se reposer ensemble est un cadeau dans une semaine chargée.';

  @override
  String get planning_dateIdea_slow_morning_in_activity1 => 'Préparer un long petit-déjeuner';

  @override
  String get planning_dateIdea_slow_morning_in_activity2 => 'Lire ou écouter de la musique';

  @override
  String get planning_dateIdea_slow_morning_in_activity3 => 'Rester en pyjama';

  @override
  String get planning_dateIdea_slow_morning_in_activity4 => 'Faire une courte promenade si l\'envie vous prend';

  @override
  String get planning_dateIdea_art_class_title => 'Cours d\'art';

  @override
  String get planning_dateIdea_art_class_about => 'Apprenez à dessiner ou à peindre avec un professeur pour vous guider. Vous vous voyez essayer quelque chose de nouveau.';

  @override
  String get planning_dateIdea_art_class_activity1 => 'Choisir un cours pour débutants';

  @override
  String get planning_dateIdea_art_class_activity2 => 'Peindre la même chose et comparer';

  @override
  String get planning_dateIdea_art_class_activity3 => 'Encadrer votre œuvre préférée';

  @override
  String get planning_dateIdea_art_class_activity4 => 'L\'accrocher à la maison';

  @override
  String get planning_dateIdea_write_poems_title => 'Écrire des poèmes';

  @override
  String get planning_dateIdea_write_poems_about => 'Écrivez un court poème l\'un pour l\'autre et lisez-le à voix haute. Même des mots maladroits venus du cœur comptent beaucoup.';

  @override
  String get planning_dateIdea_write_poems_activity1 => 'Choisir un thème ou un souvenir';

  @override
  String get planning_dateIdea_write_poems_activity2 => 'Écrire pendant dix minutes';

  @override
  String get planning_dateIdea_write_poems_activity3 => 'Lire le sien à voix haute';

  @override
  String get planning_dateIdea_write_poems_activity4 => 'Les garder dans un carnet commun';

  @override
  String get planning_dateIdea_paint_together_title => 'Peindre ensemble';

  @override
  String get planning_dateIdea_paint_together_about => 'Installez du papier et de la peinture et créez quelque chose côte à côte. Il n\'y a ni bonne ni mauvaise façon de faire.';

  @override
  String get planning_dateIdea_paint_together_activity1 => 'Peindre la même vue et comparer';

  @override
  String get planning_dateIdea_paint_together_activity2 => 'Essayer de peindre les yeux fermés';

  @override
  String get planning_dateIdea_paint_together_activity3 => 'Accrocher vos œuvres au mur';

  @override
  String get planning_dateIdea_paint_together_activity4 => 'Y ajouter les dates';

  @override
  String get planning_dateIdea_pottery_class_title => 'Cours de poterie';

  @override
  String get planning_dateIdea_pottery_class_about => 'Mettez les mains dans la terre pour la modeler au tour ou à la main. Vous repartirez avec quelque chose que vous avez fait ensemble.';

  @override
  String get planning_dateIdea_pottery_class_activity1 => 'Réserver un cours pour débutants';

  @override
  String get planning_dateIdea_pottery_class_activity2 => 'Faire une tasse pour l\'autre';

  @override
  String get planning_dateIdea_pottery_class_activity3 => 'Rire des pièces bancales';

  @override
  String get planning_dateIdea_pottery_class_activity4 => 'Les récupérer une fois cuites';

  @override
  String get planning_dateIdea_photo_walk_title => 'Balade photo';

  @override
  String get planning_dateIdea_photo_walk_about => 'Promenez-vous avec un appareil photo ou un téléphone et photographiez ce qui attire votre regard. Vous voyez comment l\'autre regarde le monde.';

  @override
  String get planning_dateIdea_photo_walk_activity1 => 'Choisir un thème, comme les portes ou les couleurs';

  @override
  String get planning_dateIdea_photo_walk_activity2 => 'Choisir les sujets à tour de rôle';

  @override
  String get planning_dateIdea_photo_walk_activity3 => 'Faire le portrait de l\'autre';

  @override
  String get planning_dateIdea_photo_walk_activity4 => 'Choisir vos trois préférées à la fin';

  @override
  String get planning_dateIdea_write_a_song_title => 'Écrire une chanson';

  @override
  String get planning_dateIdea_write_a_song_about => 'Écrivez les paroles, ou une mélodie, d\'une chanson rien qu\'à vous. Elle n\'a pas besoin d\'être bonne pour être spéciale.';

  @override
  String get planning_dateIdea_write_a_song_activity1 => 'Choisir un sujet qui compte pour vous';

  @override
  String get planning_dateIdea_write_a_song_activity2 => 'Écrire un refrain ensemble';

  @override
  String get planning_dateIdea_write_a_song_activity3 => 'Fredonner une mélodie';

  @override
  String get planning_dateIdea_write_a_song_activity4 => 'L\'enregistrer sur votre téléphone';

  @override
  String get planning_dateIdea_scrapbook_title => 'Album souvenirs';

  @override
  String get planning_dateIdea_scrapbook_about => 'Découpez, collez et écrivez vos souvenirs dans un livre. Il deviendra quelque chose à garder pendant des années.';

  @override
  String get planning_dateIdea_scrapbook_activity1 => 'Rassembler photos et tickets';

  @override
  String get planning_dateIdea_scrapbook_activity2 => 'Écrire une ligne sous chacun';

  @override
  String get planning_dateIdea_scrapbook_activity3 => 'Décorer les pages';

  @override
  String get planning_dateIdea_scrapbook_activity4 => 'Laisser les dernières pages vides pour plus tard';

  @override
  String get planning_dateIdea_diy_gift_title => 'Cadeau fait main';

  @override
  String get planning_dateIdea_diy_gift_about => 'Fabriquez un petit cadeau pour quelqu\'un que vous aimez tous les deux. Le faire ensemble est déjà un cadeau.';

  @override
  String get planning_dateIdea_diy_gift_activity1 => 'Choisir quelqu\'un à surprendre';

  @override
  String get planning_dateIdea_diy_gift_activity2 => 'Choisir quelque chose de facile à faire';

  @override
  String get planning_dateIdea_diy_gift_activity3 => 'Écrire une carte ensemble';

  @override
  String get planning_dateIdea_diy_gift_activity4 => 'Le cacher jusqu\'au jour J';

  @override
  String get planning_dateIdea_learn_an_instrument_title => 'Apprendre un instrument';

  @override
  String get planning_dateIdea_learn_an_instrument_about => 'Prenez une guitare, un clavier ou une batterie et apprenez une chanson simple ensemble. Apprendre de zéro est plus facile quand on n\'est pas seul.';

  @override
  String get planning_dateIdea_learn_an_instrument_activity1 => 'Trouver un tutoriel pour débutants';

  @override
  String get planning_dateIdea_learn_an_instrument_activity2 => 'Apprendre une chanson simple';

  @override
  String get planning_dateIdea_learn_an_instrument_activity3 => 'Jouer et chanter à tour de rôle';

  @override
  String get planning_dateIdea_learn_an_instrument_activity4 => 'La jouer plus tard pour un ami';

  @override
  String get planning_dateIdea_make_a_short_film_title => 'Tourner un court métrage';

  @override
  String get planning_dateIdea_make_a_short_film_about => 'Filmez une petite histoire avec vos téléphones. La préparer et la jouer ensemble est très amusant.';

  @override
  String get planning_dateIdea_make_a_short_film_activity1 => 'Écrire une courte histoire avec un rebondissement';

  @override
  String get planning_dateIdea_make_a_short_film_activity2 => 'Distribuer les rôles';

  @override
  String get planning_dateIdea_make_a_short_film_activity3 => 'Filmer en quelques prises';

  @override
  String get planning_dateIdea_make_a_short_film_activity4 => 'Le regarder avec du pop-corn';

  @override
  String get planning_dateIdea_sketch_each_other_title => 'Se dessiner l\'un l\'autre';

  @override
  String get planning_dateIdea_sketch_each_other_about => 'Dessinez le portrait l\'un de l\'autre, quel que soit le résultat. Regarder quelqu\'un attentivement est une façon de prendre soin de lui.';

  @override
  String get planning_dateIdea_sketch_each_other_activity1 => 'S\'asseoir face à face';

  @override
  String get planning_dateIdea_sketch_each_other_activity2 => 'Dessiner pendant dix minutes';

  @override
  String get planning_dateIdea_sketch_each_other_activity3 => 'Échanger et comparer';

  @override
  String get planning_dateIdea_sketch_each_other_activity4 => 'Garder les croquis';

  @override
  String get planning_dateIdea_bead_making_title => 'Création de perles';

  @override
  String get planning_dateIdea_bead_making_about => 'Enfilez des perles pour en faire des bracelets ou des colliers l\'un pour l\'autre. Un petit travail manuel permet de discuter sans pression.';

  @override
  String get planning_dateIdea_bead_making_activity1 => 'Choisir des couleurs pour l\'autre';

  @override
  String get planning_dateIdea_bead_making_activity2 => 'Donner un sens à chaque couleur';

  @override
  String get planning_dateIdea_bead_making_activity3 => 'Échanger les bijoux terminés';

  @override
  String get planning_dateIdea_bead_making_activity4 => 'Les porter dehors';

  @override
  String get planning_dateIdea_tie_dye_day_title => 'Journée tie-dye';

  @override
  String get planning_dateIdea_tie_dye_day_about => 'Teignez de vieux tissus ou des hauts avec des motifs vifs. Vous serez surpris du résultat de chacun.';

  @override
  String get planning_dateIdea_tie_dye_day_activity1 => 'Choisir des articles en coton uni';

  @override
  String get planning_dateIdea_tie_dye_day_activity2 => 'Plier et attacher de différentes façons';

  @override
  String get planning_dateIdea_tie_dye_day_activity3 => 'Les ouvrir ensemble';

  @override
  String get planning_dateIdea_tie_dye_day_activity4 => 'Les suspendre pour les faire sécher';

  @override
  String get planning_dateIdea_try_a_new_restaurant_title => 'Essayer un nouveau restaurant';

  @override
  String get planning_dateIdea_try_a_new_restaurant_about => 'Choisissez un endroit où aucun de vous n\'est allé et commandez quelque chose que vous ne mangez pas d\'habitude. C\'est une petite aventure autour d\'un dîner.';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity1 => 'Choisir une cuisine que vous n\'avez pas encore goûtée';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity2 => 'Commander un plat chacun à partager';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity3 => 'Noter le repas sur dix';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity4 => 'Décider si vous y retournerez';

  @override
  String get planning_dateIdea_cook_something_new_together_title => 'Cuisiner quelque chose de nouveau ensemble';

  @override
  String get planning_dateIdea_cook_something_new_together_about => 'Choisissez une recette que vous n\'avez jamais faite et cuisinez-la côte à côte. Partager le travail rend le repas meilleur.';

  @override
  String get planning_dateIdea_cook_something_new_together_activity1 => 'Choisir une recette et faire les courses';

  @override
  String get planning_dateIdea_cook_something_new_together_activity2 => 'Se répartir les tâches de cuisine';

  @override
  String get planning_dateIdea_cook_something_new_together_activity3 => 'Goûter en cours de route';

  @override
  String get planning_dateIdea_cook_something_new_together_activity4 => 'Manger aux chandelles';

  @override
  String get planning_dateIdea_street_food_crawl_title => 'Tournée de street food';

  @override
  String get planning_dateIdea_street_food_crawl_about => 'Allez d\'un stand à l\'autre et goûtez une bouchée à chacun. C\'est pas cher, délicieux et une bonne façon de découvrir votre ville.';

  @override
  String get planning_dateIdea_street_food_crawl_activity1 => 'Fixer un petit budget chacun';

  @override
  String get planning_dateIdea_street_food_crawl_activity2 => 'Goûter quelque chose dont vous ignorez le nom';

  @override
  String get planning_dateIdea_street_food_crawl_activity3 => 'Noter chaque étape';

  @override
  String get planning_dateIdea_street_food_crawl_activity4 => 'Finir par quelque chose de sucré';

  @override
  String get planning_dateIdea_market_trip_and_cook_title => 'Marché puis cuisine';

  @override
  String get planning_dateIdea_market_trip_and_cook_about => 'Faites vos courses ensemble sur un marché local, puis cuisinez avec ce que vous avez acheté. Choisir des produits frais à deux est un plaisir.';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity1 => 'Choisir trois ingrédients chacun';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity2 => 'Marchander ensemble';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity3 => 'Planifier le repas sur le chemin du retour';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity4 => 'Le cuisiner et le manger le soir même';

  @override
  String get planning_dateIdea_wine_tasting_title => 'Dégustation de vin';

  @override
  String get planning_dateIdea_wine_tasting_about => 'Goûtez quelques vins ou jus et parlez de ce que vous remarquez. Prendre le temps de déguster rend la soirée spéciale.';

  @override
  String get planning_dateIdea_wine_tasting_activity1 => 'En choisir trois à essayer';

  @override
  String get planning_dateIdea_wine_tasting_activity2 => 'Décrire chaque saveur';

  @override
  String get planning_dateIdea_wine_tasting_activity3 => 'Les accompagner d\'en-cas';

  @override
  String get planning_dateIdea_wine_tasting_activity4 => 'Choisir un préféré';

  @override
  String get planning_dateIdea_pizza_from_scratch_title => 'Pizza maison';

  @override
  String get planning_dateIdea_pizza_from_scratch_about => 'Préparez la pâte, étalez-la et garnissez-la. Chacun a exactement la pizza qu\'il veut.';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity1 => 'Faire la pâte ensemble';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity2 => 'Choisir les garnitures de l\'autre';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity3 => 'Cuire et comparer';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity4 => 'Partager une part avec un voisin';

  @override
  String get planning_dateIdea_dessert_crawl_title => 'Tournée des desserts';

  @override
  String get planning_dateIdea_dessert_crawl_about => 'Sautez le dîner et passez d\'une gourmandise sucrée à l\'autre. C\'est ludique et un peu rebelle.';

  @override
  String get planning_dateIdea_dessert_crawl_activity1 => 'Choisir trois endroits sucrés';

  @override
  String get planning_dateIdea_dessert_crawl_activity2 => 'Partager un dessert dans chacun';

  @override
  String get planning_dateIdea_dessert_crawl_activity3 => 'Les noter';

  @override
  String get planning_dateIdea_dessert_crawl_activity4 => 'Choisir le grand gagnant';

  @override
  String get planning_dateIdea_coffee_or_tea_date_title => 'Rendez-vous café ou thé';

  @override
  String get planning_dateIdea_coffee_or_tea_date_about => 'Choisissez un café douillet et restez avec une boisson chaude aussi longtemps que vous voulez. Pas de précipitation, juste du temps pour parler.';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity1 => 'Choisir un endroit que vous ne connaissez ni l\'un ni l\'autre';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity2 => 'Commander quelque chose de nouveau';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity3 => 'Se poser trois questions';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity4 => 'Laisser les téléphones dans les sacs';

  @override
  String get planning_dateIdea_ice_cream_run_title => 'Sortie glace';

  @override
  String get planning_dateIdea_ice_cream_run_about => 'Allez à pied à votre glacier préféré et emportez vos glaces dans un joli coin. C\'est pas cher, sucré et toujours un bon moment.';

  @override
  String get planning_dateIdea_ice_cream_run_activity1 => 'Essayer un parfum que vous n\'avez jamais goûté';

  @override
  String get planning_dateIdea_ice_cream_run_activity2 => 'Échanger les boules à mi-chemin';

  @override
  String get planning_dateIdea_ice_cream_run_activity3 => 'Trouver un banc pour s\'asseoir';

  @override
  String get planning_dateIdea_ice_cream_run_activity4 => 'Rentrer lentement';

  @override
  String get planning_dateIdea_backyard_cookout_title => 'Barbecue dans le jardin';

  @override
  String get planning_dateIdea_backyard_cookout_about => 'Faites griller, frire ou rôtir quelque chose dehors et mangez-le frais. Cuisiner en plein air donne l\'impression d\'une fête à deux.';

  @override
  String get planning_dateIdea_backyard_cookout_activity1 => 'Choisir ce que vous faites griller';

  @override
  String get planning_dateIdea_backyard_cookout_activity2 => 'Préparer les accompagnements ensemble';

  @override
  String get planning_dateIdea_backyard_cookout_activity3 => 'Manger dehors à la tombée de la nuit';

  @override
  String get planning_dateIdea_backyard_cookout_activity4 => 'Partager le rangement';

  @override
  String get planning_dateIdea_brunch_date_title => 'Rendez-vous brunch';

  @override
  String get planning_dateIdea_brunch_date_about => 'Retrouvez-vous en fin de matinée pour un repas long et détendu. C\'est un bon compromis entre le petit-déjeuner et le déjeuner.';

  @override
  String get planning_dateIdea_brunch_date_activity1 => 'Choisir un endroit avec un bon menu';

  @override
  String get planning_dateIdea_brunch_date_activity2 => 'Commander pour partager';

  @override
  String get planning_dateIdea_brunch_date_activity3 => 'Traîner autour d\'une deuxième boisson';

  @override
  String get planning_dateIdea_brunch_date_activity4 => 'Faire une promenade ensuite';

  @override
  String get planning_dateIdea_cooking_class_title => 'Cours de cuisine';

  @override
  String get planning_dateIdea_cooking_class_about => 'Inscrivez-vous à un cours et apprenez un nouveau plat avec un cuisinier. Vous repartez avec une nouvelle compétence et le ventre plein.';

  @override
  String get planning_dateIdea_cooking_class_activity1 => 'Choisir un plat d\'une autre culture';

  @override
  String get planning_dateIdea_cooking_class_activity2 => 'Travailler en équipe';

  @override
  String get planning_dateIdea_cooking_class_activity3 => 'Goûter le travail de l\'autre';

  @override
  String get planning_dateIdea_cooking_class_activity4 => 'Le refaire à la maison';

  @override
  String get planning_dateIdea_cook_each_others_favourite_title => 'Cuisiner le plat préféré de l\'autre';

  @override
  String get planning_dateIdea_cook_each_others_favourite_about => 'Chacun de vous cuisine le plat que l\'autre aime le plus. Cela montre que vous êtes attentifs à ce qui compte pour lui.';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity1 => 'Demander la recette et l\'histoire';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity2 => 'Cuisiner dans la même cuisine';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity3 => 'Se servir l\'un l\'autre';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity4 => 'Dire ce que vous avez préféré';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_title => 'Dégustation de jus frais';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_about => 'Mixez ou pressez différents fruits et essayez des mélanges. C\'est sain, coloré et facile.';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity1 => 'Acheter cinq fruits que vous aimez';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity2 => 'Composer de nouveaux mélanges';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity3 => 'Donner un nom à chacun';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity4 => 'Voter pour le meilleur';

  @override
  String get planning_dateIdea_museum_visit_title => 'Visite de musée';

  @override
  String get planning_dateIdea_museum_visit_about => 'Passez un après-midi à regarder des objets du passé. Vous trouverez de quoi parler dans chaque salle.';

  @override
  String get planning_dateIdea_museum_visit_activity1 => 'Choisir un musée que vous n\'avez ni l\'un ni l\'autre visité';

  @override
  String get planning_dateIdea_museum_visit_activity2 => 'Choisir une œuvre préférée chacun';

  @override
  String get planning_dateIdea_museum_visit_activity3 => 'Deviner l\'histoire derrière un objet';

  @override
  String get planning_dateIdea_museum_visit_activity4 => 'Prendre un en-cas ensuite';

  @override
  String get planning_dateIdea_art_gallery_title => 'Galerie d\'art';

  @override
  String get planning_dateIdea_art_gallery_about => 'Parcourez une galerie et dites ce que vous voyez dans chaque œuvre. Vous apprendrez comment l\'autre pense.';

  @override
  String get planning_dateIdea_art_gallery_activity1 => 'Choisir une œuvre que vous aimez tous les deux';

  @override
  String get planning_dateIdea_art_gallery_activity2 => 'En choisir une que vous n\'aimez ni l\'un ni l\'autre';

  @override
  String get planning_dateIdea_art_gallery_activity3 => 'Deviner ce que l\'artiste a voulu dire';

  @override
  String get planning_dateIdea_art_gallery_activity4 => 'Acheter une petite reproduction';

  @override
  String get planning_dateIdea_live_music_title => 'Musique en direct';

  @override
  String get planning_dateIdea_live_music_about => 'Allez écouter un groupe, un chanteur ou une chorale en vrai. Partager un moment en direct, c\'est difficile à battre.';

  @override
  String get planning_dateIdea_live_music_activity1 => 'Trouver un concert près de chez vous';

  @override
  String get planning_dateIdea_live_music_activity2 => 'Arriver tôt pour avoir une bonne place';

  @override
  String get planning_dateIdea_live_music_activity3 => 'Chanter avec ce que vous connaissez';

  @override
  String get planning_dateIdea_live_music_activity4 => 'Parler de votre chanson préférée après';

  @override
  String get planning_dateIdea_theatre_show_title => 'Spectacle de théâtre';

  @override
  String get planning_dateIdea_theatre_show_about => 'Allez voir une pièce, une comédie musicale ou un spectacle de danse. Se faire beau et regarder une histoire en direct donne un air d\'occasion spéciale.';

  @override
  String get planning_dateIdea_theatre_show_activity1 => 'Choisir un spectacle qui vous convient à tous les deux';

  @override
  String get planning_dateIdea_theatre_show_activity2 => 'S\'habiller un peu';

  @override
  String get planning_dateIdea_theatre_show_activity3 => 'Partager un en-cas à l\'entracte';

  @override
  String get planning_dateIdea_theatre_show_activity4 => 'Discuter des personnages ensuite';

  @override
  String get planning_dateIdea_history_walk_title => 'Balade historique';

  @override
  String get planning_dateIdea_history_walk_about => 'Parcourez le vieux quartier de votre ville et lisez ses histoires. Vous verrez des lieux familiers d\'un autre œil.';

  @override
  String get planning_dateIdea_history_walk_activity1 => 'Trouver un plan ou un guide en ligne';

  @override
  String get planning_dateIdea_history_walk_activity2 => 'S\'arrêter devant chaque vieux bâtiment';

  @override
  String get planning_dateIdea_history_walk_activity3 => 'Prendre une photo à chaque étape';

  @override
  String get planning_dateIdea_history_walk_activity4 => 'Chercher une histoire de plus ensuite';

  @override
  String get planning_dateIdea_bookshop_browse_title => 'Flânerie en librairie';

  @override
  String get planning_dateIdea_bookshop_browse_about => 'Flânez dans une librairie et choisissez un livre l\'un pour l\'autre. Offrir un livre dit qu\'on connaît l\'autre.';

  @override
  String get planning_dateIdea_bookshop_browse_activity1 => 'Fixer un petit budget';

  @override
  String get planning_dateIdea_bookshop_browse_activity2 => 'Choisir un livre pour l\'autre';

  @override
  String get planning_dateIdea_bookshop_browse_activity3 => 'Lire la première page à voix haute';

  @override
  String get planning_dateIdea_bookshop_browse_activity4 => 'Prendre un verre ensuite';

  @override
  String get planning_dateIdea_learn_a_language_title => 'Apprendre une langue';

  @override
  String get planning_dateIdea_learn_a_language_about => 'Apprenez quelques phrases dans une langue que vous voulez tous les deux apprendre. Vous vous entraînez l\'un sur l\'autre.';

  @override
  String get planning_dateIdea_learn_a_language_activity1 => 'Choisir une langue';

  @override
  String get planning_dateIdea_learn_a_language_activity2 => 'Apprendre dix mots utiles';

  @override
  String get planning_dateIdea_learn_a_language_activity3 => 'Se faire réciter';

  @override
  String get planning_dateIdea_learn_a_language_activity4 => 'Les utiliser toute la semaine';

  @override
  String get planning_dateIdea_documentary_night_title => 'Soirée documentaire';

  @override
  String get planning_dateIdea_documentary_night_about => 'Regardez un documentaire sur un sujet que vous connaissez peu. Vous aurez beaucoup à vous dire ensuite.';

  @override
  String get planning_dateIdea_documentary_night_activity1 => 'Choisir le sujet à tour de rôle';

  @override
  String get planning_dateIdea_documentary_night_activity2 => 'Faire une pause pour partager ce qui vous a surpris';

  @override
  String get planning_dateIdea_documentary_night_activity3 => 'Chercher une chose qu\'il mentionne';

  @override
  String get planning_dateIdea_documentary_night_activity4 => 'Décider quoi regarder ensuite';

  @override
  String get planning_dateIdea_open_mic_night_title => 'Soirée micro ouvert';

  @override
  String get planning_dateIdea_open_mic_night_about => 'Allez à une soirée micro ouvert et écoutez des talents locaux. C\'est vivant et pas cher, et tout peut arriver.';

  @override
  String get planning_dateIdea_open_mic_night_activity1 => 'Trouver un lieu près de chez vous';

  @override
  String get planning_dateIdea_open_mic_night_activity2 => 'Choisir un artiste préféré';

  @override
  String get planning_dateIdea_open_mic_night_activity3 => 'Applaudir bien fort';

  @override
  String get planning_dateIdea_open_mic_night_activity4 => 'Se mettre au défi de monter sur scène';

  @override
  String get planning_dateIdea_local_festival_title => 'Festival local';

  @override
  String get planning_dateIdea_local_festival_about => 'Allez à un festival, une fête foraine ou un défilé près de chez vous. Se mêler à la foule donne le sentiment de faire partie de quelque chose.';

  @override
  String get planning_dateIdea_local_festival_activity1 => 'Regarder ce qui se passe ce mois-ci';

  @override
  String get planning_dateIdea_local_festival_activity2 => 'Goûter la cuisine du festival';

  @override
  String get planning_dateIdea_local_festival_activity3 => 'Danser un peu';

  @override
  String get planning_dateIdea_local_festival_activity4 => 'Prendre une photo de groupe';

  @override
  String get planning_dateIdea_heritage_site_visit_title => 'Visite d\'un site historique';

  @override
  String get planning_dateIdea_heritage_site_visit_about => 'Visitez un lieu historique, un château ou un monument près de chez vous. Comprendre d\'où l\'on vient donne de la profondeur à la journée.';

  @override
  String get planning_dateIdea_heritage_site_visit_activity1 => 'Lire un court historique avant d\'y aller';

  @override
  String get planning_dateIdea_heritage_site_visit_activity2 => 'Faire une visite guidée s\'il y en a une';

  @override
  String get planning_dateIdea_heritage_site_visit_activity3 => 'Prendre une photo à l\'entrée';

  @override
  String get planning_dateIdea_heritage_site_visit_activity4 => 'Parler de ce que vous avez appris';

  @override
  String get planning_dateIdea_library_afternoon_title => 'Après-midi à la bibliothèque';

  @override
  String get planning_dateIdea_library_afternoon_about => 'Passez un après-midi tranquille entre les rayonnages et choisissez quelque chose de nouveau. C\'est gratuit et apaisant.';

  @override
  String get planning_dateIdea_library_afternoon_activity1 => 'Choisir un livre pour l\'autre';

  @override
  String get planning_dateIdea_library_afternoon_activity2 => 'Lire côte à côte';

  @override
  String get planning_dateIdea_library_afternoon_activity3 => 'Trouver un sujet que vous ne connaissez ni l\'un ni l\'autre';

  @override
  String get planning_dateIdea_library_afternoon_activity4 => 'Emprunter quelque chose à lire ensemble';

  @override
  String get planning_dateIdea_attend_a_talk_title => 'Assister à une conférence';

  @override
  String get planning_dateIdea_attend_a_talk_about => 'Allez à une conférence, un cours ou un atelier gratuit sur un sujet qui vous intéresse. Apprendre ensemble vous donne de nouvelles choses à partager.';

  @override
  String get planning_dateIdea_attend_a_talk_activity1 => 'Chercher les événements près de chez vous';

  @override
  String get planning_dateIdea_attend_a_talk_activity2 => 'Choisir un sujet que vous ne connaissez pas';

  @override
  String get planning_dateIdea_attend_a_talk_activity3 => 'Poser une question';

  @override
  String get planning_dateIdea_attend_a_talk_activity4 => 'En discuter autour d\'un verre';

  @override
  String get planning_dateIdea_spa_day_title => 'Journée spa';

  @override
  String get planning_dateIdea_spa_day_about => 'Passez une journée de bien-être dans un spa ou un salon. Se reposer et prendre soin l\'un de l\'autre vous ressource tous les deux.';

  @override
  String get planning_dateIdea_spa_day_activity1 => 'Réserver un massage ou un soin du visage';

  @override
  String get planning_dateIdea_spa_day_activity2 => 'Se détendre à la piscine ou au sauna';

  @override
  String get planning_dateIdea_spa_day_activity3 => 'Porter vos vêtements les plus confortables';

  @override
  String get planning_dateIdea_spa_day_activity4 => 'Rester déjeuner ensuite';

  @override
  String get planning_dateIdea_home_spa_night_title => 'Soirée spa à la maison';

  @override
  String get planning_dateIdea_home_spa_night_about => 'Transformez votre salle de bain en spa pour la soirée. C\'est pas cher, facile, et ça fait du bien.';

  @override
  String get planning_dateIdea_home_spa_night_activity1 => 'Faire un masque avec des produits de la cuisine';

  @override
  String get planning_dateIdea_home_spa_night_activity2 => 'Allumer des bougies et mettre une musique douce';

  @override
  String get planning_dateIdea_home_spa_night_activity3 => 'Tremper les pieds dans de l\'eau chaude';

  @override
  String get planning_dateIdea_home_spa_night_activity4 => 'Boire une tisane';

  @override
  String get planning_dateIdea_foot_massage_swap_title => 'Échange de massages des pieds';

  @override
  String get planning_dateIdea_foot_massage_swap_about => 'Faites-vous l\'un à l\'autre un doux massage des pieds ou des mains. Un toucher plein d\'attention vous détend tous les deux.';

  @override
  String get planning_dateIdea_foot_massage_swap_activity1 => 'Réchauffer de l\'huile ou de la crème';

  @override
  String get planning_dateIdea_foot_massage_swap_activity2 => 'Masser pendant dix minutes chacun';

  @override
  String get planning_dateIdea_foot_massage_swap_activity3 => 'Demander ce qui fait du bien';

  @override
  String get planning_dateIdea_foot_massage_swap_activity4 => 'Finir avec une boisson chaude';

  @override
  String get planning_dateIdea_meditate_together_title => 'Méditer ensemble';

  @override
  String get planning_dateIdea_meditate_together_about => 'Asseyez-vous sans bouger et respirez côte à côte pendant quelques minutes. Ne rien faire ensemble est mieux que ça en a l\'air.';

  @override
  String get planning_dateIdea_meditate_together_activity1 => 'Choisir une courte séance guidée';

  @override
  String get planning_dateIdea_meditate_together_activity2 => 'S\'asseoir confortablement face à face';

  @override
  String get planning_dateIdea_meditate_together_activity3 => 'Respirer lentement ensemble';

  @override
  String get planning_dateIdea_meditate_together_activity4 => 'Partager ce que vous ressentez ensuite';

  @override
  String get planning_dateIdea_nap_date_title => 'Rendez-vous sieste';

  @override
  String get planning_dateIdea_nap_date_about => 'Prévoyez une sieste ensemble en début d\'après-midi. Un bon repos est sous-estimé, et il est meilleur à deux.';

  @override
  String get planning_dateIdea_nap_date_activity1 => 'Fermer les rideaux';

  @override
  String get planning_dateIdea_nap_date_activity2 => 'Mettre les téléphones en silencieux';

  @override
  String get planning_dateIdea_nap_date_activity3 => 'Régler une alarme à trente minutes';

  @override
  String get planning_dateIdea_nap_date_activity4 => 'Se réveiller avec une boisson fraîche';

  @override
  String get planning_dateIdea_lazy_sunday_title => 'Dimanche paresseux';

  @override
  String get planning_dateIdea_lazy_sunday_about => 'Ne prévoyez rien et avancez à votre rythme toute la journée. Cela vous laisse ralentir tous les deux après une semaine chargée.';

  @override
  String get planning_dateIdea_lazy_sunday_activity1 => 'Faire la grasse matinée';

  @override
  String get planning_dateIdea_lazy_sunday_activity2 => 'Préparer un petit-déjeuner tardif';

  @override
  String get planning_dateIdea_lazy_sunday_activity3 => 'Choisir un film pour l\'après-midi';

  @override
  String get planning_dateIdea_lazy_sunday_activity4 => 'Rester en vêtements confortables';

  @override
  String get planning_dateIdea_hammock_afternoon_title => 'Après-midi hamac';

  @override
  String get planning_dateIdea_hammock_afternoon_about => 'Accrochez un hamac ou étalez un tapis à l\'ombre et reposez-vous. Une douce brise, une bonne compagnie, rien à faire.';

  @override
  String get planning_dateIdea_hammock_afternoon_activity1 => 'Trouver un coin à l\'ombre';

  @override
  String get planning_dateIdea_hammock_afternoon_activity2 => 'Apporter une boisson fraîche';

  @override
  String get planning_dateIdea_hammock_afternoon_activity3 => 'Écouter les feuilles';

  @override
  String get planning_dateIdea_hammock_afternoon_activity4 => 'Parler de tout et de rien';

  @override
  String get planning_dateIdea_tea_and_talk_title => 'Thé et conversation';

  @override
  String get planning_dateIdea_tea_and_talk_about => 'Préparez une théière et prenez le temps d\'une longue conversation tranquille. C\'est une façon simple de vraiment se retrouver.';

  @override
  String get planning_dateIdea_tea_and_talk_activity1 => 'Préparer un thé que vous aimez tous les deux';

  @override
  String get planning_dateIdea_tea_and_talk_activity2 => 'Demander le meilleur moment de votre semaine';

  @override
  String get planning_dateIdea_tea_and_talk_activity3 => 'Demander le moment le plus difficile';

  @override
  String get planning_dateIdea_tea_and_talk_activity4 => 'Écouter sans chercher à arranger';

  @override
  String get planning_dateIdea_gratitude_evening_title => 'Soirée gratitude';

  @override
  String get planning_dateIdea_gratitude_evening_about => 'Dites à tour de rôle ce dont vous êtes reconnaissants l\'un chez l\'autre et dans votre vie. Cela rappelle pourquoi vous vous êtes choisis.';

  @override
  String get planning_dateIdea_gratitude_evening_activity1 => 'Écrire trois choses chacun';

  @override
  String get planning_dateIdea_gratitude_evening_activity2 => 'Les lire à voix haute';

  @override
  String get planning_dateIdea_gratitude_evening_activity3 => 'En ajouter quelques-unes';

  @override
  String get planning_dateIdea_gratitude_evening_activity4 => 'Garder les mots dans un bocal';

  @override
  String get planning_dateIdea_phone_free_evening_title => 'Soirée sans téléphone';

  @override
  String get planning_dateIdea_phone_free_evening_about => 'Éteignez vos téléphones pour toute la soirée. Avoir toute l\'attention de l\'autre est rare, et ça fait du bien.';

  @override
  String get planning_dateIdea_phone_free_evening_activity1 => 'Mettre les téléphones dans une autre pièce';

  @override
  String get planning_dateIdea_phone_free_evening_activity2 => 'Cuisiner ou jouer à un jeu';

  @override
  String get planning_dateIdea_phone_free_evening_activity3 => 'Allumer une bougie';

  @override
  String get planning_dateIdea_phone_free_evening_activity4 => 'Remarquer à quel point c\'est différent';

  @override
  String get planning_dateIdea_pool_day_title => 'Journée piscine';

  @override
  String get planning_dateIdea_pool_day_about => 'Passez un après-midi à vous prélasser au bord d\'une piscine. Une eau fraîche et aucun plan font une journée facile.';

  @override
  String get planning_dateIdea_pool_day_activity1 => 'Apporter un livre et de la crème solaire';

  @override
  String get planning_dateIdea_pool_day_activity2 => 'Flotter ensemble un moment';

  @override
  String get planning_dateIdea_pool_day_activity3 => 'Partager un en-cas frais';

  @override
  String get planning_dateIdea_pool_day_activity4 => 'Faire un tour de bassin en course pour rire';

  @override
  String get planning_dateIdea_stretch_and_breathe_title => 'S\'étirer et respirer';

  @override
  String get planning_dateIdea_stretch_and_breathe_about => 'Faites une douce séance d\'étirements et ralentissez votre respiration. Votre corps vous remerciera tous les deux.';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity1 => 'Suivre une courte vidéo';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity2 => 'S\'étirer côte à côte';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity3 => 'Compter les respirations ensemble';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity4 => 'Finir avec un verre d\'eau';

  @override
  String get planning_dateIdea_sit_by_the_water_title => 'S\'asseoir au bord de l\'eau';

  @override
  String get planning_dateIdea_sit_by_the_water_about => 'Trouvez un coin tranquille près d\'un lac, d\'une rivière ou de la mer et restez simplement assis. L\'eau apaise, et le silence y paraît facile.';

  @override
  String get planning_dateIdea_sit_by_the_water_activity1 => 'Apporter une couverture et des fruits';

  @override
  String get planning_dateIdea_sit_by_the_water_activity2 => 'Regarder l\'eau';

  @override
  String get planning_dateIdea_sit_by_the_water_activity3 => 'Parler ou rester silencieux';

  @override
  String get planning_dateIdea_sit_by_the_water_activity4 => 'Rester jusqu\'à ce que la lumière change';

  @override
  String get planning_dateIdea_night_drive_title => 'Balade en voiture de nuit';

  @override
  String get planning_dateIdea_night_drive_about => 'Roulez vitres baissées, musique allumée et sans plan. Les routes calmes la nuit ont un air de secret.';

  @override
  String get planning_dateIdea_night_drive_activity1 => 'Choisir une playlist que vous aimez tous les deux';

  @override
  String get planning_dateIdea_night_drive_activity2 => 'Choisir un itinéraire sûr et calme';

  @override
  String get planning_dateIdea_night_drive_activity3 => 'S\'arrêter pour un en-cas en chemin';

  @override
  String get planning_dateIdea_night_drive_activity4 => 'Se garer quelque part avec une belle vue';

  @override
  String get planning_dateIdea_explore_a_new_town_title => 'Explorer une nouvelle ville';

  @override
  String get planning_dateIdea_explore_a_new_town_about => 'Visitez une ville ou un quartier où vous n\'êtes jamais allés. Le découvrir ensemble le rend à vous.';

  @override
  String get planning_dateIdea_explore_a_new_town_activity1 => 'Choisir un endroit à une heure ou deux';

  @override
  String get planning_dateIdea_explore_a_new_town_activity2 => 'Errer un moment sans carte';

  @override
  String get planning_dateIdea_explore_a_new_town_activity3 => 'Manger dans un endroit local';

  @override
  String get planning_dateIdea_explore_a_new_town_activity4 => 'Trouver un objet à rapporter à la maison';

  @override
  String get planning_dateIdea_weekend_getaway_title => 'Week-end en amoureux';

  @override
  String get planning_dateIdea_weekend_getaway_about => 'Quittez la ville pour une nuit ou deux et découvrez un nouvel endroit. Un changement de décor vous permet de vraiment décrocher.';

  @override
  String get planning_dateIdea_weekend_getaway_activity1 => 'Choisir un endroit qui convient à votre budget';

  @override
  String get planning_dateIdea_weekend_getaway_activity2 => 'Prévoir une chose et laisser le reste ouvert';

  @override
  String get planning_dateIdea_weekend_getaway_activity3 => 'Manger un repas dont vous vous souviendrez';

  @override
  String get planning_dateIdea_weekend_getaway_activity4 => 'Prendre beaucoup de photos';

  @override
  String get planning_dateIdea_hot_air_balloon_title => 'Montgolfière';

  @override
  String get planning_dateIdea_hot_air_balloon_about => 'Flottez au-dessus de la campagne au lever du soleil. C\'est un moment de liste de rêves que vous partagez.';

  @override
  String get planning_dateIdea_hot_air_balloon_activity1 => 'Réserver un vol par temps clair';

  @override
  String get planning_dateIdea_hot_air_balloon_activity2 => 'S\'habiller chaudement';

  @override
  String get planning_dateIdea_hot_air_balloon_activity3 => 'Se tenir la main pendant la montée';

  @override
  String get planning_dateIdea_hot_air_balloon_activity4 => 'Prendre le petit-déjeuner après l\'atterrissage';

  @override
  String get planning_dateIdea_road_trip_title => 'Road trip';

  @override
  String get planning_dateIdea_road_trip_about => 'Choisissez une direction, faites le plein et partez. Le voyage est le but.';

  @override
  String get planning_dateIdea_road_trip_activity1 => 'Faire une playlist ensemble';

  @override
  String get planning_dateIdea_road_trip_activity2 => 'Emporter des en-cas et de l\'eau';

  @override
  String get planning_dateIdea_road_trip_activity3 => 'S\'arrêter devant tout ce qui est intéressant';

  @override
  String get planning_dateIdea_road_trip_activity4 => 'Alterner conduite et navigation';

  @override
  String get planning_dateIdea_tourist_in_your_city_title => 'Touristes dans votre ville';

  @override
  String get planning_dateIdea_tourist_in_your_city_about => 'Passez une journée à visiter les endroits que visitent les touristes, dans votre propre ville. Vous trouverez des choses que vous n\'aviez jamais remarquées.';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity1 => 'Chercher les principales curiosités';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity2 => 'Prendre une photo à chacune';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity3 => 'Manger comme des touristes';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity4 => 'Noter votre propre ville sur dix';

  @override
  String get planning_dateIdea_amusement_park_title => 'Parc d\'attractions';

  @override
  String get planning_dateIdea_amusement_park_about => 'Faites les manèges et mangez des friandises comme des enfants. Crier ensemble rapproche plus qu\'on ne le croit.';

  @override
  String get planning_dateIdea_amusement_park_activity1 => 'Choisir vos manèges incontournables';

  @override
  String get planning_dateIdea_amusement_park_activity2 => 'Se tenir la main sur celui qui fait peur';

  @override
  String get planning_dateIdea_amusement_park_activity3 => 'Partager quelque chose de sucré';

  @override
  String get planning_dateIdea_amusement_park_activity4 => 'Gagner un lot à un stand';

  @override
  String get planning_dateIdea_boat_ride_title => 'Balade en bateau';

  @override
  String get planning_dateIdea_boat_ride_about => 'Prenez un bateau sur un lac, une rivière ou la mer. Être sur l\'eau change l\'aspect de tout.';

  @override
  String get planning_dateIdea_boat_ride_activity1 => 'Choisir une courte traversée';

  @override
  String get planning_dateIdea_boat_ride_activity2 => 'Emporter une veste légère';

  @override
  String get planning_dateIdea_boat_ride_activity3 => 'Regarder la rive défiler';

  @override
  String get planning_dateIdea_boat_ride_activity4 => 'Partager un en-cas sur le pont';

  @override
  String get planning_dateIdea_camping_title => 'Camping';

  @override
  String get planning_dateIdea_camping_about => 'Passez une nuit sous la tente ou sous les étoiles. Vous cuisinerez, discuterez et dormirez loin du bruit.';

  @override
  String get planning_dateIdea_camping_activity1 => 'Choisir un site sûr et calme';

  @override
  String get planning_dateIdea_camping_activity2 => 'Emporter de la nourriture facile à cuisiner';

  @override
  String get planning_dateIdea_camping_activity3 => 'Faire un feu si c\'est autorisé';

  @override
  String get planning_dateIdea_camping_activity4 => 'Se lever tôt pour voir le lever du soleil';

  @override
  String get planning_dateIdea_volunteer_together_title => 'Faire du bénévolat ensemble';

  @override
  String get planning_dateIdea_volunteer_together_about => 'Donnez un après-midi à une cause qui vous tient à cœur à tous les deux. Aider les autres à deux fait du bien et montre ce qui compte pour vous.';

  @override
  String get planning_dateIdea_volunteer_together_activity1 => 'Choisir une cause commune';

  @override
  String get planning_dateIdea_volunteer_together_activity2 => 'S\'inscrire pour un court créneau';

  @override
  String get planning_dateIdea_volunteer_together_activity3 => 'Parler de ce que vous avez ressenti';

  @override
  String get planning_dateIdea_volunteer_together_activity4 => 'Prévoir de recommencer';

  @override
  String get planning_dateIdea_market_wander_title => 'Flânerie au marché';

  @override
  String get planning_dateIdea_market_wander_about => 'Promenez-vous dans un marché animé sans liste. Couleurs, bruit et petits trésors sont partout.';

  @override
  String get planning_dateIdea_market_wander_activity1 => 'Fixer un petit budget chacun';

  @override
  String get planning_dateIdea_market_wander_activity2 => 'Trouver quelque chose pour l\'autre';

  @override
  String get planning_dateIdea_market_wander_activity3 => 'Goûter un en-cas à un stand';

  @override
  String get planning_dateIdea_market_wander_activity4 => 'Marchander ensemble';

  @override
  String get planning_dateIdea_random_bus_ride_title => 'Trajet en bus au hasard';

  @override
  String get planning_dateIdea_random_bus_ride_about => 'Montez dans un bus ou un trotro, allez jusqu\'au terminus et voyez ce qu\'il y a là-bas. Cela ne coûte presque rien.';

  @override
  String get planning_dateIdea_random_bus_ride_activity1 => 'Choisir une ligne que vous n\'avez jamais prise';

  @override
  String get planning_dateIdea_random_bus_ride_activity2 => 'Descendre à un arrêt qui a l\'air intéressant';

  @override
  String get planning_dateIdea_random_bus_ride_activity3 => 'Trouver un endroit où manger';

  @override
  String get planning_dateIdea_random_bus_ride_activity4 => 'Retrouver votre chemin ensemble';

  @override
  String get planning_dateIdea_mystery_date_title => 'Rendez-vous mystère';

  @override
  String get planning_dateIdea_mystery_date_about => 'L\'un de vous prépare toute la journée et la garde secrète. Se faire confiance pour la surprise fait la moitié du plaisir.';

  @override
  String get planning_dateIdea_mystery_date_activity1 => 'Choisir qui organise';

  @override
  String get planning_dateIdea_mystery_date_activity2 => 'Ne donner que l\'heure du rendez-vous';

  @override
  String get planning_dateIdea_mystery_date_activity3 => 'S\'habiller pour tout';

  @override
  String get planning_dateIdea_mystery_date_activity4 => 'Échanger les rôles la prochaine fois';

  @override
  String get planning_dateIdea_waterfall_trip_title => 'Sortie à la cascade';

  @override
  String get planning_dateIdea_waterfall_trip_about => 'Marchez jusqu\'à une cascade et rafraîchissez-vous dans les embruns. Le bruit et le vert autour de vous vous ressourcent tous les deux.';

  @override
  String get planning_dateIdea_waterfall_trip_activity1 => 'Choisir un sentier sûr et bien connu';

  @override
  String get planning_dateIdea_waterfall_trip_activity2 => 'Emporter de l\'eau et un en-cas';

  @override
  String get planning_dateIdea_waterfall_trip_activity3 => 'Prendre des photos dans les embruns';

  @override
  String get planning_dateIdea_waterfall_trip_activity4 => 'Se reposer et profiter du bruit';

  @override
  String get planning_catScrResetTitle => 'Réinitialiser le modèle ?';

  @override
  String get planning_catScrResetBody => 'Les nouveaux plans partiront de la version d\'Attune. Les plans que tu as déjà faits ne changent pas.';

  @override
  String get planning_catScrResetConfirm => 'Réinitialiser';

  @override
  String planning_catScrDeleteTitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $name et ses $count plans ?',
      one: 'Supprimer $name et son plan ?',
    );
    return '$_temp0';
  }

  @override
  String get planning_catScrDeleteBody => 'Tu peux demander au support de la restaurer dans les 30 jours.';

  @override
  String get planning_catScrDeleteConfirm => 'Supprimer';

  @override
  String get planning_catScrOptionsTooltip => 'Options de la catégorie';

  @override
  String get planning_catScrMenuClosed => 'Terminés et archivés';

  @override
  String get planning_catScrMenuEditTemplate => 'Modifier le modèle';

  @override
  String get planning_catScrMenuEdit => 'Renommer ou changer le style';

  @override
  String get planning_catScrMenuShow => 'Afficher dans Planification';

  @override
  String get planning_catScrMenuHide => 'Masquer';

  @override
  String get planning_catScrMenuReset => 'Réinitialiser le modèle';

  @override
  String get planning_catScrMenuDelete => 'Supprimer la catégorie';

  @override
  String get planning_catScrNewNote => 'Nouvelle note';

  @override
  String get planning_catScrNewPlan => 'Nouveau plan';

  @override
  String get planning_catScrLoadingNotes => 'Chargement des notes';

  @override
  String get planning_catScrLoadingPlans => 'Chargement des plans';

  @override
  String get planning_catScrNoNotes => 'Pas encore de notes';

  @override
  String get planning_catScrNoPlans => 'Pas encore de plans ici';

  @override
  String get planning_catScrNoNotesDetail => 'Note quelque chose ; vous le verrez tous les deux.';

  @override
  String get planning_catScrNoPlansDetail => 'Commence un plan et vous le verrez tous les deux ici.';

  @override
  String get planning_catScrWriteOne => 'En écrire une';

  @override
  String get planning_catScrStartOne => 'En commencer un';

  @override
  String get planning_catScrLoadingMore => 'Chargement de la suite';

  @override
  String get planning_catScrLoadMoreFailed => 'Impossible de charger la suite. Réessaie';

  @override
  String get planning_catScrNothingFinished => 'Rien de terminé pour l\'instant';

  @override
  String get planning_catScrPinned => 'Épinglés';

  @override
  String planning_catScrChecklistDone(int done, int total) {
    return '$done sur $total faits';
  }

  @override
  String get planning_catScrPreviousDates => 'Dates précédentes';

  @override
  String planning_catScrLovedNudge(String title) {
    return 'Comment était $title ? Ajoute ce que tu as aimé.';
  }

  @override
  String get planning_catScrLoadingDateIdeas => 'Chargement des idées de soirées';

  @override
  String get planning_catScrSurpriseUs => 'Surprenez-nous';

  @override
  String get planning_catScrBrowseIdeas => 'Parcourir les idées';

  @override
  String get planning_catScrReadyTitle => 'Prêts pour une soirée en amoureux ?';

  @override
  String get planning_catScrReadyBody => 'Parcourez les idées et planifiez-en une que vous aimerez tous les deux, ou touchez Surprenez-nous et nous en choisirons une pour vous.';

  @override
  String get planning_catScrIdeasRetry => 'Impossible de charger les idées. Réessaie';

  @override
  String get planning_catScrLikesPrivate => 'Aime des idées en parcourant. Tes coups de cœur restent privés jusqu\'à ce que vous aimiez tous les deux la même idée.';

  @override
  String get planning_catScrLoading => 'Chargement';

  @override
  String get planning_catScrNoDatesYet => 'Les soirées que vous avez passées s\'afficheront ici.';

  @override
  String get planning_guidePlusFaqQ => 'Pourquoi mon nouveau plan est-il parti vide ?';

  @override
  String get planning_guidePlusFaqA => 'Partir de ce modèle fait partie de Plus : sans Plus, un nouveau plan part vide, et tu peux toucher Utiliser le modèle pour découvrir Plus.';

  @override
  String get planning_guideOwnPlans_title => 'Tes propres plans';

  @override
  String get planning_guideOwnPlans_heading => 'Comment fonctionnent tes propres plans';

  @override
  String get planning_guideOwnPlans_blocksTitle => 'Les blocs de ton plan';

  @override
  String get planning_guideOwnPlans_note => 'Ajoute les blocs dont tu as besoin avec Insérer, dans la barre en bas de ton plan.';

  @override
  String get planning_guideOwnPlans_about => 'Un plan dans une catégorie que tu as créée part vide, et tu choisis les blocs dont il a besoin.';

  @override
  String get planning_guideOwnPlans_step1 => 'Touche + sur la page de la catégorie et donne un titre à ton plan.';

  @override
  String get planning_guideOwnPlans_step2 => 'Une fois dans ton plan, touche Insérer dans la barre en bas.';

  @override
  String get planning_guideOwnPlans_step3 => 'Touche un bloc, comme Liste à cocher, Date, Lieu ou Budget, et il se place là où se trouve ton curseur.';

  @override
  String get planning_guideOwnPlans_step4 => 'Tu peux ajouter d\'autres blocs à mesure que ton plan grandit.';

  @override
  String get planning_guideOwnPlans_step5 => 'Reviens quand tu veux, et ton partenaire peut aussi ajouter et modifier des choses.';

  @override
  String get planning_guideOwnPlans_tip1 => 'Commence avec un ou deux blocs dont tu as besoin, et ajoute-en d\'autres plus tard.';

  @override
  String get planning_guideOwnPlans_tip2 => 'Un compte à rebours compte jusqu\'à une seule date : si ton plan a plusieurs dates, touche le compte à rebours pour choisir celle qu\'il utilise.';

  @override
  String get planning_guideOwnPlans_faq1Q => 'Puis-je faire démarrer chaque nouveau plan avec les mêmes blocs ?';

  @override
  String get planning_guideOwnPlans_faq1A => 'Oui, touche Modifier le modèle dans le menu de la catégorie, et les nouveaux plans pourront partir de celui-ci.';

  @override
  String get planning_guideOwnPlans_faq2Q => 'Où va un nouveau bloc ?';

  @override
  String get planning_guideOwnPlans_faq2A => 'Il va là où se trouve ton curseur ; s\'il n\'y a pas de curseur, il va après le dernier bloc que tu as touché, ou à la fin.';

  @override
  String get planning_guideOwnPlans_faq3Q => 'Une date s\'affichera-t-elle dans mon calendrier ?';

  @override
  String get planning_guideOwnPlans_faq3A => 'Oui, une date que tu définis dans un bloc Date s\'affiche dans l\'onglet Calendrier.';

  @override
  String get planning_guideOwnPlans_faq4Q => 'Puis-je déplacer ou supprimer un bloc ?';

  @override
  String get planning_guideOwnPlans_faq4A => 'Oui, ouvre le menu du bloc et touche Monter, Descendre ou Supprimer.';

  @override
  String get planning_guideDateNights_title => 'Soirées en amoureux';

  @override
  String get planning_guideDateNights_heading => 'Comment fonctionne la planification d\'une soirée en amoureux';

  @override
  String get planning_guideDateNights_blocksTitle => 'Les blocs de ton plan de soirée en amoureux';

  @override
  String get planning_guideDateNights_note => 'Planifie une sortie, fais le compte à rebours et garde tes souvenirs.';

  @override
  String get planning_guideDateNights_about => 'Soirées en amoureux t\'aide à planifier une sortie, puis garde ce que tu as aimé et tes photos.';

  @override
  String get planning_guideDateNights_step1 => 'Quand tu crées un plan de soirée en amoureux, on te demande « Quelle est la date ? », et si tu hésites encore, tu peux toucher Passer.';

  @override
  String get planning_guideDateNights_step2 => 'Remplis Où, puis écris ton plan dans Le plan.';

  @override
  String get planning_guideDateNights_step3 => 'Si tu as un lien pour l\'idée, ajoute-le dans Lien de l\'idée.';

  @override
  String get planning_guideDateNights_step4 => 'Ajoute ce que tu prévois de dépenser dans Dépenses, qui commence par Nourriture, Boissons et Transport.';

  @override
  String get planning_guideDateNights_step5 => 'Après la soirée, écris ce que tu as aimé et ajoute tes photos ou vidéos dans Souvenirs.';

  @override
  String get planning_guideDateNights_tip1 => 'Si tu ne sais pas quoi faire, touche Parcourir les idées ou Surprenez-nous sur la page Soirées en amoureux.';

  @override
  String get planning_guideDateNights_tip2 => 'Ajoute la date dès que tu la connais, car le compte à rebours démarre à ce moment-là.';

  @override
  String get planning_guideDateNights_tip3 => 'Écris ce que tu as aimé peu après la soirée, car les petites choses s\'oublient facilement.';

  @override
  String get planning_guideDateNights_faq1Q => 'Puis-je planifier une soirée en amoureux avant de connaître la date ?';

  @override
  String get planning_guideDateNights_faq1A => 'Oui, touche Passer quand ton plan de soirée en amoureux demande la date, et tu pourras l\'ajouter plus tard.';

  @override
  String get planning_guideDateNights_faq2Q => 'La date s\'affichera-t-elle dans mon calendrier ?';

  @override
  String get planning_guideDateNights_faq2A => 'Oui, la date dans Quand s\'affiche dans l\'onglet Calendrier.';

  @override
  String get planning_guideDateNights_faq3Q => 'Ma soirée en amoureux s\'affiche-t-elle sur la carte ?';

  @override
  String get planning_guideDateNights_faq3A => 'Oui, dès que Où contient un lieu, il s\'affiche en épingle dans l\'onglet Carte, et quand tu touches l\'épingle, elle ouvre ton plan de soirée en amoureux.';

  @override
  String get planning_guideDateNights_faq4Q => 'Mon partenaire peut-il voir les idées que j\'aime ?';

  @override
  String get planning_guideDateNights_faq4A => 'Non, tes coups de cœur sont privés, et une idée n\'apparaît comme aimée que si ton partenaire l\'aime aussi.';

  @override
  String get planning_guideDateNights_faq5Q => 'Que fait Surprenez-nous ?';

  @override
  String get planning_guideDateNights_faq5A => 'Cela choisit une idée de soirée au hasard et ignore toute idée que tu as planifiée au cours des 30 derniers jours, et tu peux toucher Une autre pour en choisir à nouveau.';

  @override
  String get planning_guideDateNights_faq6Q => 'Puis-je ajouter une vidéo à Souvenirs ?';

  @override
  String get planning_guideDateNights_faq6A => 'Oui, touche Ajouter une vidéo, et une vidéo peut durer jusqu\'à 3 minutes.';

  @override
  String get planning_guideDiet_title => 'Alimentation';

  @override
  String get planning_guideDiet_heading => 'Comment fonctionne la planification de tes repas';

  @override
  String get planning_guideDiet_blocksTitle => 'Les blocs de ton plan de repas';

  @override
  String get planning_guideDiet_note => 'Planifie tes repas de la semaine et cuisine plus souvent à la maison.';

  @override
  String get planning_guideDiet_about => 'Alimentation t\'aide à planifier tes repas de la semaine, et compte aussi combien de fois tu cuisines à la maison.';

  @override
  String get planning_guideDiet_step1 => 'Quand tu crées un plan de repas, on te demande combien de fois par semaine tu veux cuisiner à la maison, et tu peux choisir de 1 à 7.';

  @override
  String get planning_guideDiet_step2 => 'Remplis le tableau Plan de repas pour chaque jour.';

  @override
  String get planning_guideDiet_step3 => 'Ajoute ce que tu dois acheter dans Achats.';

  @override
  String get planning_guideDiet_step4 => 'Chaque fois que tu cuisines à la maison, touche Fait aujourd\'hui dans Cuisiner à la maison.';

  @override
  String get planning_guideDiet_step5 => 'Si tu as oublié un jour, touche Un autre jour et choisis-le.';

  @override
  String get planning_guideDiet_tip1 => 'Choisis un nombre que tu peux tenir, et touche Fois par semaine quand tu veux le changer.';

  @override
  String get planning_guideDiet_tip2 => 'Une nouvelle semaine commence chaque lundi, et la semaine dernière ne se reporte pas.';

  @override
  String get planning_guideDiet_faq1Q => 'Combien de fois par semaine puis-je choisir ?';

  @override
  String get planning_guideDiet_faq1A => 'Tu peux choisir de une fois par semaine jusqu\'à 7 fois par semaine.';

  @override
  String get planning_guideDiet_faq2Q => 'Mon partenaire peut-il aussi marquer un jour ?';

  @override
  String get planning_guideDiet_faq2A => 'Oui, toi ou ton partenaire pouvez toucher Fait aujourd\'hui, et chaque jour ne compte qu\'une fois.';

  @override
  String get planning_guideDiet_faq3Q => 'J\'ai oublié de toucher hier, puis-je corriger ?';

  @override
  String get planning_guideDiet_faq3A => 'Oui, touche Un autre jour, et tu peux choisir n\'importe lequel des 7 derniers jours.';

  @override
  String get planning_guideDiet_faq4Q => 'Quand la semaine recommence-t-elle ?';

  @override
  String get planning_guideDiet_faq4A => 'Elle recommence chaque lundi.';

  @override
  String get planning_guideDiet_faq5Q => 'Puis-je voir comment ça se passe ?';

  @override
  String get planning_guideDiet_faq5A => 'Oui, Progression dans le temps montre chaque semaine passée sous forme de barre.';

  @override
  String get planning_guideEvents_title => 'Événements';

  @override
  String get planning_guideEvents_heading => 'Comment fonctionne la planification d\'un événement';

  @override
  String get planning_guideEvents_blocksTitle => 'Les blocs de ton plan d\'événement';

  @override
  String get planning_guideEvents_note => 'Planifie un grand jour, comme un mariage ou un anniversaire, avec tout au même endroit.';

  @override
  String get planning_guideEvents_about => 'Événements est pour les grands jours que tu planifies avec ton partenaire, et il garde la date, les coûts, les réservations et les invités dans un seul plan.';

  @override
  String get planning_guideEvents_step1 => 'Quand tu crées un plan d\'événement, tu choisis ce que tu célèbres, puis tu ajoutes le jour si tu le connais.';

  @override
  String get planning_guideEvents_step2 => 'Sur la couverture, touche le nom pour renommer ton événement.';

  @override
  String get planning_guideEvents_step3 => 'Ajoute tes montants dans Dépenses, dont les lignes commencent sans montant.';

  @override
  String get planning_guideEvents_step4 => 'Parcours À réserver, et coche chaque élément une fois réservé.';

  @override
  String get planning_guideEvents_step5 => 'Ajoute tes invités au tableau Invités.';

  @override
  String get planning_guideEvents_tip1 => 'Choisis le type au départ, car la liste À réserver et les coûts sont faits pour ce type.';

  @override
  String get planning_guideEvents_tip2 => 'Touche un total au-dessus de la liste des invités, comme Présents, pour ne voir que ces invités.';

  @override
  String get planning_guideEvents_tip3 => 'Ajoute ton traiteur, ton lieu et tes autres prestataires dans Prestataires, pour que ton partenaire et toi puissiez les appeler ou leur écrire depuis votre plan d\'événement en un seul geste.';

  @override
  String get planning_guideEvents_faq1Q => 'Quels types d\'événement puis-je choisir ?';

  @override
  String get planning_guideEvents_faq1A => 'Tu peux choisir Mariage, Anniversaire, Anniversaire de couple, Fiançailles, Baby shower, Remise de diplôme, Fête ou Autre chose.';

  @override
  String get planning_guideEvents_faq2Q => 'Puis-je changer le type plus tard ?';

  @override
  String get planning_guideEvents_faq2A => 'Oui, touche le type sous le nom sur la couverture, et tes listes restent telles quelles.';

  @override
  String get planning_guideEvents_faq3Q => 'Un anniversaire de couple a-t-il une liste d\'invités ?';

  @override
  String get planning_guideEvents_faq3A => 'Non, si tu choisis Anniversaire de couple au départ, ton plan d\'événement n\'a pas de tableau Invités.';

  @override
  String get planning_guideEvents_faq4Q => 'Combien d\'invités puis-je ajouter ?';

  @override
  String get planning_guideEvents_faq4A => 'Tu peux en ajouter jusqu\'à 500.';

  @override
  String get planning_guideEvents_faq5Q => 'Comment voir uniquement les invités qui viennent ?';

  @override
  String get planning_guideEvents_faq5A => 'Touche Présents au-dessus de la liste, et touche-le à nouveau pour voir tout le monde.';

  @override
  String get planning_guideEvents_faq6Q => 'Puis-je passer les questions ?';

  @override
  String get planning_guideEvents_faq6A => 'Oui, touche Passer, et ton plan d\'événement part alors du modèle tel quel.';

  @override
  String get planning_guideBaby_title => 'Bébé';

  @override
  String get planning_guideBaby_heading => 'Comment fonctionne la préparation de ton bébé';

  @override
  String get planning_guideBaby_blocksTitle => 'Les blocs de ton plan bébé';

  @override
  String get planning_guideBaby_note => 'Préparez l\'arrivée de votre bébé ensemble, avec la date prévue, la valise de maternité et la chambre au même endroit.';

  @override
  String get planning_guideBaby_about => 'Bébé est pour les mois avant l\'arrivée de ton bébé, et il garde la date prévue, quoi emporter, qui appeler et les prénoms que tu aimes dans un seul plan.';

  @override
  String get planning_guideBaby_step1 => 'Quand tu crées un plan bébé, ajoute la date prévue si tu la connais, et le compte à rebours compte jusqu\'à elle.';

  @override
  String get planning_guideBaby_step2 => 'Coche la valise de maternité à mesure que tu la prépares, en commençant par ce dont la personne qui accouche a besoin.';

  @override
  String get planning_guideBaby_step3 => 'Ajoute ta sage-femme ou ton sage-femme, ta maternité et toute autre personne que tu pourrais devoir appeler dans Sage-femme et maternité.';

  @override
  String get planning_guideBaby_step4 => 'Parcours la liste Chambre de bébé à mesure que tu prépares chaque chose.';

  @override
  String get planning_guideBaby_step5 => 'Ajoute des prénoms dans Prénoms que nous aimons, et mets un cœur à ceux que tu adores.';

  @override
  String get planning_guideBaby_tip1 => 'Prépare la valise de maternité quelques semaines avant la date prévue, pour qu\'elle soit prête si ton bébé arrive en avance.';

  @override
  String get planning_guideBaby_tip2 => 'Ajoute d\'abord la maternité et la sage-femme, pour que ton partenaire et toi puissiez les appeler en un geste le moment venu.';

  @override
  String get planning_guideBaby_faq1Q => 'Mon partenaire peut-il voir les prénoms auxquels je mets un cœur ?';

  @override
  String get planning_guideBaby_faq1A => 'Non, tes cœurs sont privés, et un prénom n\'apparaît comme aimé que si vous lui mettez tous les deux un cœur.';

  @override
  String get planning_guideBaby_faq2Q => 'Et si la date prévue change ?';

  @override
  String get planning_guideBaby_faq2A => 'Touche la date prévue et change-la, et le compte à rebours change avec elle.';

  @override
  String get planning_guideBaby_faq3Q => 'Puis-je ajouter des choses à la valise de maternité ?';

  @override
  String get planning_guideBaby_faq3A => 'Oui, touche Ajouter un élément en bas de la liste, et tu peux supprimer ce dont tu n\'as pas besoin.';

  @override
  String get planning_guideBaby_faq4Q => 'La date prévue s\'affichera-t-elle dans mon calendrier ?';

  @override
  String get planning_guideBaby_faq4A => 'Oui, la date prévue s\'affiche dans l\'onglet Calendrier.';

  @override
  String get planning_guideFamily_title => 'Famille';

  @override
  String get planning_guideFamily_heading => 'Comment fonctionne la planification de ta famille';

  @override
  String get planning_guideFamily_blocksTitle => 'Les blocs de ton plan famille';

  @override
  String get planning_guideFamily_note => 'Suis au même endroit les rendez-vous, les frais et les activités des enfants, et qui appeler.';

  @override
  String get planning_guideFamily_about => 'Famille est pour gérer ensemble la vie de famille, comme les rendez-vous des enfants, les frais de scolarité et les activités, et les personnes que tu appelles pour eux.';

  @override
  String get planning_guideFamily_step1 => 'Touche + et donne un titre à ton plan famille, comme Ce trimestre.';

  @override
  String get planning_guideFamily_step2 => 'Coche la liste Enfants au fur et à mesure, et ajoutes-y les affaires propres à chaque enfant.';

  @override
  String get planning_guideFamily_step3 => 'Fixe le prochain rendez-vous, comme le médecin ou le dentiste, et il s\'affiche dans l\'onglet Calendrier.';

  @override
  String get planning_guideFamily_step4 => 'Ajoute l\'école, le médecin, la baby-sitter et toute autre personne que tu appelles dans Qui appeler.';

  @override
  String get planning_guideFamily_tip1 => 'Commence un nouveau plan famille à chaque trimestre, pour que chacun ne garde que ce qui se passe maintenant.';

  @override
  String get planning_guideFamily_tip2 => 'Ajoute un contact à une tâche, comme Payer les frais de scolarité, pour que l\'école soit à un geste quand tu en as besoin.';

  @override
  String get planning_guideFamily_faq1Q => 'Mon partenaire peut-il y ajouter des choses aussi ?';

  @override
  String get planning_guideFamily_faq1A => 'Oui, les plans sont partagés, donc ton partenaire peut ajouter, modifier ou cocher des choses.';

  @override
  String get planning_guideFamily_faq2Q => 'Comment appeler quelqu\'un dans Qui appeler ?';

  @override
  String get planning_guideFamily_faq2A => 'Touche le bouton d\'appel à côté de son nom, ou touche son nom pour lui écrire, lui envoyer un e-mail ou l\'enregistrer dans ton téléphone.';

  @override
  String get planning_guideFamily_faq3Q => 'Puis-je avoir plus d\'un rendez-vous ?';

  @override
  String get planning_guideFamily_faq3A => 'Oui, touche Insérer puis Date pour ajouter une autre date, et chacune s\'affiche dans l\'onglet Calendrier.';

  @override
  String get planning_guideEveryday_title => 'Au quotidien';

  @override
  String get planning_guideEveryday_heading => 'Comment fonctionnent tes plans du quotidien';

  @override
  String get planning_guideEveryday_blocksTitle => 'Les blocs de ton plan du quotidien';

  @override
  String get planning_guideEveryday_note => 'Une page blanche pour les petites notes et ce que tu veux retenir.';

  @override
  String get planning_guideEveryday_about => 'Au quotidien commence comme une page blanche, et tu peux l\'utiliser pour tout ce qui ne rentre pas dans une autre catégorie.';

  @override
  String get planning_guideEveryday_step1 => 'Touche + et donne un titre à ton plan du quotidien.';

  @override
  String get planning_guideEveryday_step2 => 'Écris directement dans la page.';

  @override
  String get planning_guideEveryday_step3 => 'Touche Accueil pour ajouter des titres, des couleurs et des listes.';

  @override
  String get planning_guideEveryday_step4 => 'Touche Insérer pour ajouter un bloc, comme une liste à cocher ou une date, et il se place là où se trouve ton curseur.';

  @override
  String get planning_guideEveryday_tip1 => 'Commence avec des mots seulement, et ajoute des blocs quand tu en as besoin.';

  @override
  String get planning_guideEveryday_faq1Q => 'Puis-je ajouter une liste à cocher plus tard ?';

  @override
  String get planning_guideEveryday_faq1A => 'Oui, touche Insérer puis Liste à cocher, et elle se place là où se trouve ton curseur.';

  @override
  String get planning_guideEveryday_faq2Q => 'Mon partenaire peut-il aussi écrire dedans ?';

  @override
  String get planning_guideEveryday_faq2A => 'Oui, les plans sont partagés, donc ton partenaire peut y ajouter, modifier ou supprimer des choses.';

  @override
  String get planning_guideEveryday_faq3Q => 'Puis-je mettre un plan de côté sans le supprimer ?';

  @override
  String get planning_guideEveryday_faq3A => 'Oui, touche Mettre de côté en douceur dans le menu du plan, et il passe dans Terminés et archivés, où tu peux l\'ouvrir et toucher Rouvrir pour le ramener.';

  @override
  String get planning_guideGoals_title => 'Objectifs';

  @override
  String get planning_guideGoals_heading => 'Comment fonctionnent tes objectifs';

  @override
  String get planning_guideGoals_blocksTitle => 'Les blocs de ton plan d\'objectif';

  @override
  String get planning_guideGoals_note => 'Choisis quelque chose à atteindre et suivez-le ensemble, ton partenaire et toi.';

  @override
  String get planning_guideGoals_about => 'Objectifs t\'aide à travailler ensemble vers quelque chose avec ton partenaire, que ce soit de l\'argent, un nombre, une liste d\'étapes ou une habitude.';

  @override
  String get planning_guideGoals_step1 => 'Quand tu crées un plan d\'objectif, on te demande de choisir un type : Atteindre un montant, Atteindre un nombre, Terminer des étapes ou Créer une habitude.';

  @override
  String get planning_guideGoals_step2 => 'Tu choisis ensuite une date cible, et les objectifs d\'argent et de nombre demandent aussi une cible, tandis qu\'une habitude demande combien de fois par semaine.';

  @override
  String get planning_guideGoals_step3 => 'Chaque fois que tu mets de l\'argent ou un nombre vers ton objectif, touche Ajouter.';

  @override
  String get planning_guideGoals_step4 => 'Coche les éléments dans Étapes, et un objectif Terminer des étapes avance à chaque coche.';

  @override
  String get planning_guideGoals_step5 => 'Écris pourquoi c\'est important pour toi dans Pourquoi c\'est important pour nous.';

  @override
  String get planning_guideGoals_tip1 => 'Si tu crées une habitude, touche Fait aujourd\'hui chaque fois que tu la fais.';

  @override
  String get planning_guideGoals_tip2 => 'Regarde Progression dans le temps pour voir comment ton objectif a avancé.';

  @override
  String get planning_guideGoals_tip3 => 'Commence petit, car un petit pas chaque semaine compte quand même.';

  @override
  String get planning_guideGoals_faq1Q => 'Quels types d\'objectif existe-t-il ?';

  @override
  String get planning_guideGoals_faq1A => 'Il y a quatre types : Atteindre un montant, Atteindre un nombre, Terminer des étapes et Créer une habitude.';

  @override
  String get planning_guideGoals_faq2Q => 'Puis-je changer le type plus tard ?';

  @override
  String get planning_guideGoals_faq2A => 'Oui, touche Changer le type dans le menu de l\'objectif, mais une fois que tu as ajouté quelque chose, un objectif d\'argent ne peut pas passer à un nombre ou à une habitude.';

  @override
  String get planning_guideGoals_faq3Q => 'Est-ce que ça montre qui a ajouté quoi ?';

  @override
  String get planning_guideGoals_faq3A => 'Oui, chaque entrée montre qui l\'a ajoutée et quand, et rien n\'est additionné par personne.';

  @override
  String get planning_guideGoals_faq4Q => 'Que se passe-t-il quand l\'objectif est atteint ?';

  @override
  String get planning_guideGoals_faq4A => 'Ton partenaire et toi voyez chacun une petite célébration une fois, puis une carte Objectif atteint s\'affiche en haut de votre plan d\'objectif.';

  @override
  String get planning_guideGoals_faq5Q => 'Puis-je ajouter un point hebdomadaire ?';

  @override
  String get planning_guideGoals_faq5A => 'Oui, active Point hebdomadaire dans le menu de l\'objectif, et ton partenaire et toi pourrez alors chacun ajouter une ligne et un ressenti, mais il reste désactivé tant que tu ne l\'actives pas.';

  @override
  String get planning_guideGoals_faq6Q => 'Puis-je reprendre un montant que j\'ai ajouté ?';

  @override
  String get planning_guideGoals_faq6A => 'Oui, fais-le glisser vers la droite, et touche Annuler si tu changes d\'avis.';

  @override
  String get planning_guideGroceries_title => 'Courses';

  @override
  String get planning_guideGroceries_heading => 'Comment fonctionne ta liste de courses';

  @override
  String get planning_guideGroceries_blocksTitle => 'Les blocs de ta liste de courses';

  @override
  String get planning_guideGroceries_note => 'Une liste de courses que tu partages avec ton partenaire.';

  @override
  String get planning_guideGroceries_about => 'Courses est une liste de courses que ton partenaire et toi partagez.';

  @override
  String get planning_guideGroceries_step1 => 'Quand tu crées une liste de courses, on te demande ton budget pour les courses.';

  @override
  String get planning_guideGroceries_step2 => 'Ajoute ce dont tu as besoin, et chaque article se range dans son rayon, comme Fruits et légumes ou Produits laitiers.';

  @override
  String get planning_guideGroceries_step3 => 'Touche un article pour ajouter une quantité et un prix, et la liste affiche alors un Total estimé.';

  @override
  String get planning_guideGroceries_step4 => 'Quand tu es au magasin, touche Je suis au magasin, et ton partenaire reçoit un message lui demandant ce qu\'il faut ajouter.';

  @override
  String get planning_guideGroceries_step5 => 'Quand tu as fini, touche Courses terminées et saisis combien ça a coûté.';

  @override
  String get planning_guideGroceries_tip1 => 'Si un article est dans le mauvais rayon, touche-le et choisis son rayon, et la liste s\'en souvient la prochaine fois.';

  @override
  String get planning_guideGroceries_tip2 => 'Si tu achètes souvent les mêmes choses, ouvre Déjà acheté et touche Ajouter à nouveau.';

  @override
  String get planning_guideGroceries_faq1Q => 'Que reçoit mon partenaire quand je suis au magasin ?';

  @override
  String get planning_guideGroceries_faq1A => 'Ton partenaire reçoit un message demandant s\'il y a quelque chose à ajouter, et ce qui est ajouté s\'affiche dans ta vue de courses, marqué Nouveau.';

  @override
  String get planning_guideGroceries_faq2Q => 'Puis-je décocher quelque chose que j\'ai coché par erreur ?';

  @override
  String get planning_guideGroceries_faq2A => 'Oui, dans la vue de courses, touche à nouveau l\'article.';

  @override
  String get planning_guideGroceries_faq3Q => 'D\'où viennent les rayons ?';

  @override
  String get planning_guideGroceries_faq3A => 'L\'appli en choisit un d\'après le nom de l\'article, comme Fruits et légumes ou Produits laitiers, et tout ce qu\'elle ne connaît pas va dans Autre.';

  @override
  String get planning_guideGroceries_faq4Q => 'Puis-je enregistrer ce que j\'ai dépensé ?';

  @override
  String get planning_guideGroceries_faq4A => 'Oui, active L\'enregistrer comme dépense partagée dans Courses terminées, et cela va dans Maison et factures si tu as ce plan, et sinon, dans les dépenses de ta liste de courses.';

  @override
  String get planning_guideGroceries_faq5Q => 'Puis-je fixer le prix d\'un article au kilo ?';

  @override
  String get planning_guideGroceries_faq5A => 'Oui, choisis une unité, comme kg ou paquet, et le prix est alors par unité.';

  @override
  String get planning_guideHomeBills_title => 'Maison et factures';

  @override
  String get planning_guideHomeBills_heading => 'Comment fonctionne la planification de ta maison et de tes factures';

  @override
  String get planning_guideHomeBills_blocksTitle => 'Les blocs de ton plan maison et factures';

  @override
  String get planning_guideHomeBills_note => 'Suis les factures que vous partagez chaque mois.';

  @override
  String get planning_guideHomeBills_about => 'Maison et factures garde les factures de ton foyer au même endroit, pour que tu voies ce qui est à payer, ce qui est payé et ce qui reste.';

  @override
  String get planning_guideHomeBills_step1 => 'Quand tu crées un plan maison et factures, on te demande ton budget mensuel.';

  @override
  String get planning_guideHomeBills_step2 => 'Factures commence par Loyer, Électricité, Eau, Internet et TV, et tu touches une facture pour ajouter son montant.';

  @override
  String get planning_guideHomeBills_step3 => 'Donne à chaque facture une date d\'échéance, et elle s\'affiche alors dans l\'onglet Calendrier.';

  @override
  String get planning_guideHomeBills_step4 => 'Quand tu paies une facture, fais-la glisser vers la gauche pour la marquer comme payée.';

  @override
  String get planning_guideHomeBills_step5 => 'Touche Ajouter une dépense pour toute autre facture.';

  @override
  String get planning_guideHomeBills_tip1 => 'Donne à chaque facture une date d\'échéance, et tu reçois un rappel la veille de l\'échéance.';

  @override
  String get planning_guideHomeBills_tip2 => 'Touche Partager les coûts dans le menu du plan pour partager les coûts, et tu peux répartir chaque ligne à parts égales ou selon un montant.';

  @override
  String get planning_guideHomeBills_tip3 => 'Tu peux aussi répartir une ligne selon un pourcentage.';

  @override
  String get planning_guideHomeBills_faq1Q => 'Une facture se répète-t-elle ?';

  @override
  String get planning_guideHomeBills_faq1A => 'Oui, une facture avec une date d\'échéance se répète chaque mois ici, et une fois payée, elle passe à son échéance suivante.';

  @override
  String get planning_guideHomeBills_faq2Q => 'Une facture peut-elle se répéter tous les 3 mois ou chaque année ?';

  @override
  String get planning_guideHomeBills_faq2A => 'Oui, ouvre la facture et choisis-en une sous Se répète.';

  @override
  String get planning_guideHomeBills_faq3Q => 'J\'ai marqué une facture comme payée par erreur, puis-je revenir en arrière ?';

  @override
  String get planning_guideHomeBills_faq3A => 'Oui, fais-la glisser à nouveau vers la gauche peu après pour la marquer comme non payée.';

  @override
  String get planning_guideHomeBills_faq4Q => 'Vais-je recevoir un rappel ?';

  @override
  String get planning_guideHomeBills_faq4A => 'Oui, il arrive le matin de la veille de l\'échéance d\'une facture.';

  @override
  String get planning_guideHomeBills_faq5Q => 'Qu\'est-ce qu\'une recharge ?';

  @override
  String get planning_guideHomeBills_faq5A => 'Une recharge sert pour ce que tu paies à l\'avance, comme l\'électricité ou les données, donc elle n\'a pas de date d\'échéance, et tu la fais glisser vers la gauche pour la recharger, puis tu indiques combien et qui a payé.';

  @override
  String get planning_guideHomeBills_faq6Q => 'Où puis-je garder le numéro de notre propriétaire ou d\'un plombier ?';

  @override
  String get planning_guideHomeBills_faq6A => 'Ajoute-les dans Numéros utiles dans ton plan maison et factures, et ton partenaire et toi pourrez alors les appeler ou leur écrire en un seul geste.';

  @override
  String get planning_guideNotes_title => 'Notes';

  @override
  String get planning_guideNotes_heading => 'Comment fonctionnent tes notes';

  @override
  String get planning_guideNotes_blocksTitle => 'Les blocs de ta note';

  @override
  String get planning_guideNotes_note => 'Une page blanche pour écrire, avec la place d\'en ajouter quand tu en as besoin.';

  @override
  String get planning_guideNotes_about => 'Notes est une page blanche que ton partenaire et toi partagez, où tu écris ce que tu veux et ajoutes des blocs quand tu en as besoin.';

  @override
  String get planning_guideNotes_step1 => 'Touche + pour commencer une nouvelle note.';

  @override
  String get planning_guideNotes_step2 => 'Écris directement dans la page.';

  @override
  String get planning_guideNotes_step3 => 'Touche Accueil pour ajouter des titres, des couleurs et des listes.';

  @override
  String get planning_guideNotes_step4 => 'Touche Insérer pour ajouter une liste à cocher, un tableau, une date ou autre chose, et cela se place là où se trouve ton curseur.';

  @override
  String get planning_guideNotes_tip1 => 'Ajoute des blocs seulement quand tu en as besoin, car une page blanche, c\'est très bien.';

  @override
  String get planning_guideNotes_tip2 => 'Ton partenaire peut aussi ajouter des choses à tes notes.';

  @override
  String get planning_guideNotes_faq1Q => 'Mon partenaire peut-il modifier ma note ?';

  @override
  String get planning_guideNotes_faq1A => 'Oui, les notes sont partagées, donc ton partenaire peut y ajouter, modifier ou supprimer des choses.';

  @override
  String get planning_guideNotes_faq2Q => 'Puis-je ajouter une liste à cocher ou une photo ?';

  @override
  String get planning_guideNotes_faq2A => 'Oui, touche Insérer puis Liste à cocher ou Photos.';

  @override
  String get planning_guideNotes_faq3Q => 'Combien de photos un bloc Photos peut-il contenir ?';

  @override
  String get planning_guideNotes_faq3A => 'Il peut en contenir jusqu\'à 10.';

  @override
  String get planning_guideNotes_faq4Q => 'J\'ai supprimé une note par erreur, puis-je la récupérer ?';

  @override
  String get planning_guideNotes_faq4A => 'Oui, touche Annuler juste après l\'avoir fait glisser pour la supprimer.';

  @override
  String get planning_guideTodos_title => 'À faire';

  @override
  String get planning_guideTodos_heading => 'Comment fonctionnent tes tâches à faire';

  @override
  String get planning_guideTodos_blocksTitle => 'Les blocs de ta liste à faire';

  @override
  String get planning_guideTodos_note => 'Une courte liste de choses à faire cette semaine.';

  @override
  String get planning_guideTodos_about => 'À faire est une courte liste de choses à faire, et ses éléments s\'affichent aussi dans la liste À faire sur la page Planification.';

  @override
  String get planning_guideTodos_step1 => 'Quand tu crées une liste à faire, elle commence avec 3 à 5 tâches choisies d\'après tes réponses dans À propos de nous.';

  @override
  String get planning_guideTodos_step2 => 'Touche un élément pour lui donner une échéance ou dire qui s\'en occupe.';

  @override
  String get planning_guideTodos_step3 => 'Tu peux aussi lui ajouter un rappel ou une répétition.';

  @override
  String get planning_guideTodos_step4 => 'Coche un élément quand il est fait, et fais-le glisser vers la droite pour le retirer.';

  @override
  String get planning_guideTodos_step5 => 'Sur la page Planification, touche Tout voir dans À faire pour voir toutes les tâches.';

  @override
  String get planning_guideTodos_tip1 => 'Indique qui s\'occupe d\'un élément, et seule cette personne reçoit son rappel.';

  @override
  String get planning_guideTodos_tip2 => 'Retire les tâches de départ qui ne te conviennent pas en les faisant glisser vers la droite.';

  @override
  String get planning_guideTodos_faq1Q => 'Où puis-je voir toutes mes tâches ?';

  @override
  String get planning_guideTodos_faq1A => 'Sur la page Planification, touche Tout voir dans À faire, qui liste les éléments ouverts ayant une échéance ou quelqu\'un d\'assigné, et les factures avec une échéance s\'y affichent aussi.';

  @override
  String get planning_guideTodos_faq2Q => 'Un élément de ma liste à faire a-t-il besoin d\'une date pour s\'y afficher ?';

  @override
  String get planning_guideTodos_faq2A => 'Non, chaque élément ouvert d\'une liste à faire s\'affiche dans la liste.';

  @override
  String get planning_guideTodos_faq3Q => 'Quand les rappels arrivent-ils ?';

  @override
  String get planning_guideTodos_faq3A => 'Ils arrivent le matin où une tâche est due, et la personne assignée en reçoit un, mais si personne n\'est assigné, ton partenaire et toi en recevez chacun un.';

  @override
  String get planning_guideTodos_faq4Q => 'Aurai-je un autre rappel si c\'est en retard ?';

  @override
  String get planning_guideTodos_faq4A => 'Une fois, car une tâche en retard reçoit un rappel de plus dans la semaine, et après cela, elle n\'est plus rappelée.';

  @override
  String get planning_guideTodos_faq5Q => 'Et si personne n\'a pris un élément ?';

  @override
  String get planning_guideTodos_faq5A => 'S\'il est dû dans la semaine, il s\'affiche sous Besoin de toi dans l\'onglet Calendrier.';

  @override
  String get planning_guideTodos_faq6Q => 'Puis-je désactiver les rappels ?';

  @override
  String get planning_guideTodos_faq6A => 'Oui, va dans Réglages, puis Notifications, et désactive Rappels de tâches.';

  @override
  String get planning_guideTrips_title => 'Voyages';

  @override
  String get planning_guideTrips_heading => 'Comment fonctionne la planification d\'un voyage';

  @override
  String get planning_guideTrips_blocksTitle => 'Les blocs de ton plan de voyage';

  @override
  String get planning_guideTrips_note => 'Planifie un voyage avec ses dates, ses lieux, ses coûts et ce qu\'il faut emporter.';

  @override
  String get planning_guideTrips_about => 'Voyages garde tout ce qui concerne un voyage dans un seul plan, y compris les dates, les lieux, les coûts et la liste de bagages.';

  @override
  String get planning_guideTrips_step1 => 'Quand tu crées un plan de voyage, on te demande si tu connais tes dates, et tu peux aussi dire où tu vas.';

  @override
  String get planning_guideTrips_step2 => 'Une fois ton plan de voyage créé, ajoute des photos à la Couverture pour qu\'elles s\'affichent en haut.';

  @override
  String get planning_guideTrips_step3 => 'Si tu n\'as pas encore de dates, touche Proposer des dates dans Choisir des dates, puis touche Me convient sur celles qui te vont.';

  @override
  String get planning_guideTrips_step4 => 'Ajoute ce que coûte le voyage dans Dépenses, qui commence par Vols et Hébergement.';

  @override
  String get planning_guideTrips_step5 => 'Planifie chaque jour dans l\'Itinéraire, et coche la Liste de bagages avant de partir.';

  @override
  String get planning_guideTrips_tip1 => 'Une fois que ton voyage a ses dates, l\'Itinéraire affiche chaque jour du voyage.';

  @override
  String get planning_guideTrips_tip2 => 'Touche Ajouter à ce jour pour ajouter un plan à ce jour-là.';

  @override
  String get planning_guideTrips_tip3 => 'Ajoute ton hôtel, ton chauffeur ou ton guide dans Contacts du voyage, pour que ton partenaire et toi puissiez les appeler ou leur écrire depuis ton plan de voyage en un seul geste.';

  @override
  String get planning_guideTrips_faq1Q => 'Et si je ne connais pas encore les dates ?';

  @override
  String get planning_guideTrips_faq1A => 'Touche Pas encore, et ton plan de voyage garde Choisir des dates pour que tu puisses choisir les dates plus tard.';

  @override
  String get planning_guideTrips_faq2Q => 'Pourquoi n\'y a-t-il pas de Choisir des dates ?';

  @override
  String get planning_guideTrips_faq2A => 'Tu as donné tes dates en créant ton plan de voyage, donc elles sont dans Dates et il n\'y a rien à choisir.';

  @override
  String get planning_guideTrips_faq3Q => 'Mon partenaire peut-il aussi choisir des dates ?';

  @override
  String get planning_guideTrips_faq3A => 'Oui, chacun de vous touche Me convient sur les dates qui lui vont, et quand vous choisissez tous les deux la même, touche C\'est décidé et elle devient la date de votre plan de voyage.';

  @override
  String get planning_guideTrips_faq4Q => 'L\'itinéraire regroupe-t-il les choses par jour ?';

  @override
  String get planning_guideTrips_faq4A => 'Oui, les lignes se placent sous leur jour et les lignes sans jour se placent à la fin, et une fois que ton voyage a ses dates, les jours vides s\'affichent aussi, pour les voyages jusqu\'à 31 jours.';

  @override
  String get planning_guideTrips_faq5Q => 'Mon voyage s\'affiche-t-il dans le calendrier et sur la carte ?';

  @override
  String get planning_guideTrips_faq5A => 'Oui, les dates du voyage s\'affichent dans l\'onglet Calendrier, et un voyage avec une Destination s\'affiche en épingle dans l\'onglet Carte.';

  @override
  String get planning_guideTrips_faq6Q => 'Mes photos gardent-elles leur localisation ?';

  @override
  String get planning_guideTrips_faq6A => 'Non, les informations de localisation sont retirées avant l\'enregistrement des photos.';

  @override
  String get planning_guideWishlist_title => 'Liste de souhaits';

  @override
  String get planning_guideWishlist_heading => 'Comment fonctionne ta liste de souhaits';

  @override
  String get planning_guideWishlist_blocksTitle => 'Les blocs de ta liste de souhaits';

  @override
  String get planning_guideWishlist_note => 'Partage ce qui te ferait plaisir, pour que les cadeaux soient faciles à choisir.';

  @override
  String get planning_guideWishlist_about => 'Liste de souhaits est un endroit pour ce que tu aimerais avoir, et pour des idées de cadeaux pour ton partenaire.';

  @override
  String get planning_guideWishlist_step1 => 'Quand tu crées une liste de souhaits, on te demande ton budget cadeaux.';

  @override
  String get planning_guideWishlist_step2 => 'Touche Ajouter un souhait et donne-lui un nom, et ajoute un lien, un prix ou des notes si tu veux.';

  @override
  String get planning_guideWishlist_step3 => 'Quand tu prévois d\'acheter l\'un des souhaits de ton partenaire, touche Je l\'offre, et ton partenaire ne le verra pas.';

  @override
  String get planning_guideWishlist_step4 => 'Garde des idées de cadeaux pour ton partenaire avec Ajouter une idée, que personne d\'autre ne peut voir.';

  @override
  String get planning_guideWishlist_step5 => 'Si tu as acheté l\'un de tes propres souhaits, touche Je l\'ai eu.';

  @override
  String get planning_guideWishlist_tip1 => 'Ajoute un lien à un souhait, et il peut afficher une image de l\'article.';

  @override
  String get planning_guideWishlist_tip2 => 'Active Le plus souhaité pour les souhaits qui te tiennent le plus à cœur, et ils affichent une étoile.';

  @override
  String get planning_guideWishlist_faq1Q => 'Mon partenaire saura-t-il que j\'offre un cadeau ?';

  @override
  String get planning_guideWishlist_faq1A => 'Non, ton partenaire ne voit pas que quelqu\'un l\'offre.';

  @override
  String get planning_guideWishlist_faq2Q => 'Comment mon partenaire apprend-il que je l\'ai offert ?';

  @override
  String get planning_guideWishlist_faq2A => 'Ouvre le menu du souhait et touche Marquer comme offert, et ton partenaire le voit alors comme Reçu.';

  @override
  String get planning_guideWishlist_faq3Q => 'Et si mon partenaire retire un souhait que j\'allais offrir ?';

  @override
  String get planning_guideWishlist_faq3A => 'Il passe dans tes Idées, et tu vois aussi une courte note à ce sujet.';

  @override
  String get planning_guideWishlist_faq4Q => 'Mon partenaire peut-il voir mes Idées ?';

  @override
  String get planning_guideWishlist_faq4A => 'Non, elles ne sont visibles que par toi.';

  @override
  String get planning_guideWishlist_faq5Q => 'J\'ai acheté mon propre souhait, que dois-je faire ?';

  @override
  String get planning_guideWishlist_faq5A => 'Touche Je l\'ai eu, et il descend en bas, marqué Obtenu, pour que ton partenaire voie que tu l\'as eu et que personne ne l\'achète deux fois, et si tu changes d\'avis, touche Pas encore dans le menu du souhait.';

  @override
  String get planning_guideWishlist_faq6Q => 'Qu\'est-ce que À nous — à trier ?';

  @override
  String get planning_guideWishlist_faq6A => 'Les souhaits qui n\'appartiennent encore à personne se trouvent là, et tu peux déplacer chacun vers Mes souhaits ou vers les souhaits de ton partenaire.';

  @override
  String planning_progressStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étapes',
      one: '$count étape',
    );
    return '$_temp0';
  }

  @override
  String get planning_progressPaceFirstStepLead => 'Coche une première étape';

  @override
  String get planning_progressPaceFirstAmountLead => 'Ajoute un premier montant';

  @override
  String get planning_progressPaceFirstRest => 'pour voir ton rythme';

  @override
  String get planning_progressPaceOverdueLead => 'La date est passée';

  @override
  String get planning_progressPaceOverdueRest => 'choisis-en une nouvelle quand tu veux';

  @override
  String get planning_progressPaceTodayLead => 'La date, c\'est aujourd\'hui';

  @override
  String planning_progressPaceTodayRest(String amount) {
    return 'encore $amount';
  }

  @override
  String get planning_progressPaceOnTrackLead => 'Dans les temps';

  @override
  String planning_progressPaceOnTrackRest(String date) {
    return 'pour le $date';
  }

  @override
  String get planning_progressPaceAheadLead => 'En avance sur ton rythme';

  @override
  String planning_progressPaceAheadRest(String date) {
    return 'terminé d\'ici le $date à ce rythme';
  }

  @override
  String get planning_progressPaceBehindLead => 'Un peu en retard';

  @override
  String planning_progressPaceBehindDayRest(String amount) {
    return 'environ $amount par jour t\'y amènerait';
  }

  @override
  String planning_progressPaceBehindWeekRest(String amount) {
    return 'environ $amount par semaine t\'y amènerait';
  }

  @override
  String get planning_progressKindMoneyTitle => 'Atteindre un montant';

  @override
  String get planning_progressKindMoneySubtitle => 'Ajouter de l\'argent vers une cible';

  @override
  String get planning_progressKindCountTitle => 'Atteindre un nombre';

  @override
  String get planning_progressKindCountSubtitle => 'Séances de sport, livres, tout ce que tu comptes';

  @override
  String get planning_progressKindChecklistTitle => 'Terminer des étapes';

  @override
  String get planning_progressKindChecklistSubtitle => 'Se remplit à mesure que la liste à cocher de ce plan est cochée';

  @override
  String get planning_progressKindHabitTitle => 'Créer une habitude';

  @override
  String get planning_progressKindHabitSubtitle => 'Quelques fois par semaine, à zéro chaque lundi';

  @override
  String get planning_progressKindPickerTitle => 'Quel type d\'objectif ?';

  @override
  String get planning_progressTimesAWeek => 'Fois par semaine';

  @override
  String get planning_progressPartnerChangedProgress => 'Ton partenaire vient de modifier la progression. Voici sa version.';

  @override
  String get planning_progressPartnerChangedTarget => 'Ton partenaire vient de modifier la cible. Voici sa version.';

  @override
  String get planning_progressKindCantHold => 'Ce type ne peut pas contenir ce qui est déjà ajouté.';

  @override
  String get planning_progressWhoYou => 'Toi';

  @override
  String get planning_progressWhoSomeone => 'Quelqu\'un';

  @override
  String get planning_progressToday => 'Aujourd\'hui';

  @override
  String get planning_progressYesterday => 'Hier';

  @override
  String get planning_progressAddTitle => 'Ajouter à l\'objectif';

  @override
  String get planning_progressAmount => 'Montant';

  @override
  String get planning_progressAdd => 'Ajouter';

  @override
  String get planning_progressDeductTitle => 'Déduire de l\'objectif';

  @override
  String get planning_progressDeduct => 'Déduire';

  @override
  String get planning_progressDeductNoteHint => 'À quoi cela servait';

  @override
  String get planning_progressNoteHintDefault => 'Argent d\'anniversaire';

  @override
  String get planning_progressNoteLabel => 'Note (facultatif)';

  @override
  String planning_progressInGoal(String amount) {
    return '$amount dans cet objectif';
  }

  @override
  String get planning_progressChangeTargetTitle => 'Changer la cible';

  @override
  String get planning_progressSetTargetTitle => 'Définir la cible';

  @override
  String get planning_progressTargetLabel => 'Cible';

  @override
  String get planning_progressTrackTitle => 'Suivre';

  @override
  String get planning_progressChecklistDefault => 'Liste à cocher';

  @override
  String get planning_progressNoStepsYet => 'Pas encore d\'étapes';

  @override
  String get planning_progressRemoved => 'Retiré';

  @override
  String get planning_progressCountedAlready => 'Déjà compté pour ce jour';

  @override
  String planning_progressCountedAlreadyBy(String name) {
    return '$name a déjà compté ce jour';
  }

  @override
  String get planning_progressWhichDay => 'Quel jour ?';

  @override
  String get planning_progressAlreadyCounted => 'Déjà compté';

  @override
  String planning_progressThisWeek(int count) {
    return '$count cette semaine';
  }

  @override
  String planning_progressThisWeekOf(int count, int per) {
    return '$count sur $per cette semaine';
  }

  @override
  String get planning_progressThisWeekSuffix => 'cette semaine';

  @override
  String planning_progressThisWeekOfSuffix(int per) {
    return 'sur $per cette semaine';
  }

  @override
  String get planning_progressWeekDone => 'Voilà, c\'est fait pour cette semaine';

  @override
  String get planning_progressCountedToday => 'Compté aujourd\'hui';

  @override
  String get planning_progressDidItToday => 'Fait aujourd\'hui';

  @override
  String get planning_progressAnotherDay => 'Un autre jour';

  @override
  String get planning_progressLatest60 => 'Affichage des 60 derniers';

  @override
  String get planning_progressRowCounted => 'Compté';

  @override
  String get planning_progressRowDeducted => 'Déduit';

  @override
  String get planning_progressRowAdded => 'Ajouté';

  @override
  String planning_progressSemCounted(String who, String when) {
    return 'Compté, ajouté par $who, $when';
  }

  @override
  String planning_progressSemDeducted(String amount, String who, String when) {
    return '$amount déduit par $who, $when';
  }

  @override
  String planning_progressSemAdded(String amount, String who, String when) {
    return '$amount, ajouté par $who, $when';
  }

  @override
  String get planning_progressAddStepsPrompt => 'Ajoute des étapes à une liste à cocher de ce plan';

  @override
  String planning_progressStepsDone(int done, int total) {
    return '$done sur $total faites';
  }

  @override
  String planning_progressSoFar(String amount) {
    return '$amount jusqu\'ici';
  }

  @override
  String get planning_progressSoFarSuffix => 'jusqu\'ici';

  @override
  String planning_progressAmountOf(String current, String target) {
    return '$current sur $target';
  }

  @override
  String planning_progressSemSummary(String summary, int percent) {
    return '$summary, $percent pour cent';
  }

  @override
  String get planning_progressDefaultTitle => 'Progression';

  @override
  String get planning_progressReached => 'Atteint 🎉';

  @override
  String planning_progressFollowsTitle(String name) {
    return 'Suit ta liste $name';
  }

  @override
  String planning_progressFollowsBody(String name) {
    return 'Chaque élément que tu coches dans $name compte comme une étape vers cet objectif.';
  }

  @override
  String planning_progressFollowsBodyChoose(String name) {
    return 'Chaque élément que tu coches dans $name compte comme une étape vers cet objectif. Touche pour suivre une autre liste à cocher.';
  }

  @override
  String planning_progressFollowsSem(String title, String body) {
    return '$title. $body';
  }

  @override
  String get planning_progressSetTarget => 'Définir la cible';

  @override
  String get planning_progressChangeTarget => 'Changer la cible';

  @override
  String planning_progressDaySemCounted(String weekday) {
    return '$weekday, compté';
  }

  @override
  String planning_progressDaySemNotYet(String weekday) {
    return '$weekday, pas encore';
  }

  @override
  String get planning_progressOverTime => 'Progression dans le temps';

  @override
  String get planning_progressCheckinTitle => 'Comment ça se passe ?';

  @override
  String get planning_progressCheckinBody => 'Ajoute une ligne pour cette semaine';

  @override
  String get planning_progressCheckinNotThisWeek => 'Pas cette semaine';

  @override
  String get planning_progressStoryTitle => 'Comment ça s\'est passé';

  @override
  String planning_progressWeekOf(String date) {
    return 'Semaine du $date';
  }

  @override
  String get planning_progressShowAll => 'Tout afficher';

  @override
  String get planning_guideSectionAbout => 'À quoi ça sert';

  @override
  String get planning_guideSectionSteps => 'Comment l\'utiliser';

  @override
  String get planning_guideSectionTips => 'Conseils';

  @override
  String planning_contactShareSent(String name, String chatName) {
    return '$name a été envoyé dans $chatName.';
  }

  @override
  String get planning_contactShareContactFailed => 'Ta discussion n\'est pas disponible pour le moment, donc le contact n\'a pas été envoyé.';

  @override
  String get planning_contactSharePlanFailed => 'Ta discussion n\'est pas disponible pour le moment, donc le plan n\'a pas été envoyé.';

  @override
  String get planning_contactShareSendInChat => 'Envoyer dans la discussion';

  @override
  String get planning_uiItemChanged => 'Ton partenaire vient de modifier cet élément. Voici sa version.';

  @override
  String get planning_uiSummaryStart => 'Commencez à planifier ensemble';

  @override
  String planning_uiSummaryOverdue(String title) {
    return '$title était dû';
  }

  @override
  String planning_uiSummaryOverdueOn(String title, String date) {
    return '$title était dû $date';
  }

  @override
  String get planning_uiPickDate => 'Choisir une date';

  @override
  String get planning_uiCouldNotLoad => 'Impossible de charger ceci';

  @override
  String get planning_uiClosed => 'La planification est fermée';

  @override
  String get planning_uiNewFromPartner => 'Nouveau de la part de ton partenaire';

  @override
  String get planning_uiUrlHint => 'Saisis une adresse web, comme airbnb.com/rooms/1';

  @override
  String get planning_uiMemberPartner => 'Partenaire';

  @override
  String get planning_uiMemberSomeone => 'Quelqu\'un';

  @override
  String get planning_uiUnavailable => 'Planification indisponible.';

  @override
  String planning_tableRowTitle(int n) {
    return 'Ligne $n';
  }

  @override
  String get planning_tablePartnerChangedRow => 'Ton partenaire vient de modifier cette ligne. Voici sa version.';

  @override
  String get planning_tableRowRemoved => 'Ligne retirée';

  @override
  String get planning_tableUndo => 'Annuler';

  @override
  String get planning_tableAddContactTitle => 'Ajouter un contact';

  @override
  String get planning_tableAddContactSave => 'Ajouter';

  @override
  String get planning_tableEditContact => 'Modifier le contact';

  @override
  String get planning_tableRemoveContactFromRow => 'Retirer de cette ligne';

  @override
  String planning_tableContactRemovedSnack(String name) {
    return '$name retiré de cette ligne';
  }

  @override
  String planning_tableAddContactTooltip(String column) {
    return 'Ajouter un contact à $column';
  }

  @override
  String get planning_tableYes => 'Oui';

  @override
  String get planning_tableNo => 'Non';

  @override
  String get planning_tableAddToDay => 'Ajouter à ce jour';

  @override
  String get planning_tableTotal => 'Total';

  @override
  String planning_tableFilterChipSemantics(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes',
      one: '1 ligne',
    );
    return '$label, $_temp0, filtre';
  }

  @override
  String get planning_tableDefaultTitle => 'Tableau';

  @override
  String get planning_tableEditColumnsTooltip => 'Modifier les colonnes';

  @override
  String get planning_tableSearchRows => 'Rechercher dans les lignes';

  @override
  String get planning_tableNoRowsMatch => 'Aucune ligne ne correspond';

  @override
  String planning_tableShowMore(int shown, int total) {
    return 'Afficher $shown de plus sur $total';
  }

  @override
  String get planning_tableTotalsForAllRows => 'Les totaux concernent toutes les lignes';

  @override
  String planning_tableTotalOfAll(String amount) {
    return 'Total général : $amount';
  }

  @override
  String get planning_tableAddRow => 'Ajouter une ligne';

  @override
  String get planning_tableEnterNumber => 'Saisis un nombre';

  @override
  String get planning_tableEnterAmount => 'Saisis un montant, comme 500';

  @override
  String get planning_tableNoAnswer => 'Pas de réponse';

  @override
  String get planning_tableNoDate => 'Pas de date';

  @override
  String planning_tableClearField(String column) {
    return 'Effacer $column';
  }

  @override
  String get planning_tableMe => 'Moi';

  @override
  String get planning_tablePartner => 'Partenaire';

  @override
  String planning_tableRemovedOption(String option) {
    return '$option (retiré)';
  }

  @override
  String planning_tableColumnN(int n) {
    return 'Colonne $n';
  }

  @override
  String get planning_tableGroupByDay => 'Grouper par jour';

  @override
  String planning_tableOptionN(int n) {
    return 'Option $n';
  }

  @override
  String get planning_tableOptionInUse => 'Utilisée';

  @override
  String get planning_tableRemoveOption => 'Retirer l\'option';

  @override
  String get planning_tableAddOption => 'Ajouter une option';

  @override
  String get planning_tableTypeText => 'Texte';

  @override
  String get planning_tableTypeNumber => 'Nombre';

  @override
  String get planning_tableTypeMoney => 'Argent';

  @override
  String get planning_tableTypeDate => 'Date';

  @override
  String get planning_tableTypeYesNo => 'Oui / non';

  @override
  String get planning_tableTypePerson => 'Personne';

  @override
  String get planning_tableTypeChoice => 'Choix';

  @override
  String get planning_tableTypeContact => 'Contact';

  @override
  String get planning_tableOptionsNameEvery => 'Nomme chaque option utilisée';

  @override
  String get planning_tableOptionsAddOne => 'Ajoute au moins une option';

  @override
  String get planning_tableOptionsDiffer => 'Les options doivent être différentes';

  @override
  String get planning_tableNameColumn => 'Nomme cette colonne';

  @override
  String get planning_tableRemoveColumn => 'Retirer la colonne';

  @override
  String planning_tableMaxContactColumns(int max) {
    return 'Un tableau peut avoir jusqu\'à $max colonnes Contact.';
  }

  @override
  String get planning_tableAddColumn => 'Ajouter une colonne';

  @override
  String get planning_infoMemoriesNote => 'Garde ici les moments de cette soirée : les photos et vidéos que vous avez prises ensemble. Vous les avez déjà partagées en ligne ? Ajoutez simplement le lien. Vous retrouverez cette soirée dans votre calendrier et sur la carte.';

  @override
  String get planning_infoIdeaLinkNote => 'Vous avez vu une soirée comme celle-ci en ligne ? Ajoutez le lien vers la publication, la vidéo ou la photo qui vous a donné l\'idée, pour pouvoir la revoir tous les deux pendant que vous planifiez.';

  @override
  String get planning_notesReadMore => 'En savoir plus';

  @override
  String planning_notesReadMoreSemantics(String title) {
    return 'En savoir plus : $title';
  }

  @override
  String get planning_metaHandBackTitle => 'Le rendre';

  @override
  String get planning_metaHandBackLabel => 'Une note (facultatif)';

  @override
  String get planning_metaHandBackHint => 'Trop de choses cette semaine';

  @override
  String planning_metaDue(String date) {
    return 'À faire pour le $date';
  }

  @override
  String planning_metaRepeatsTurnsSemantics(String turn) {
    return 'Se répète, chacun son tour, $turn';
  }

  @override
  String get planning_metaRepeats => 'Se répète';

  @override
  String get planning_metaHasNotes => 'A des notes';

  @override
  String planning_metaContactSemantics(String name) {
    return 'Contact : $name';
  }

  @override
  String planning_metaStepsDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done étapes faites sur $total',
      one: '$done étape faite sur $total',
    );
    return '$_temp0';
  }

  @override
  String planning_metaTickedThis(String name) {
    return '$name a coché ceci';
  }

  @override
  String planning_metaSentHeart(String name) {
    return '$name a envoyé un cœur';
  }

  @override
  String planning_metaAsked(String name) {
    return 'Demandé à $name';
  }

  @override
  String planning_metaHandedBack(String name) {
    return '$name a rendu cet élément';
  }

  @override
  String planning_metaHandedBackNote(String name, String note) {
    return '$name a rendu cet élément : $note';
  }

  @override
  String planning_metaAskedYou(String name) {
    return '$name te l\'a demandé';
  }

  @override
  String get planning_metaHandBack => 'Rendre';

  @override
  String get planning_metaHeartSent => 'Cœur envoyé';

  @override
  String get planning_metaSendHeart => 'Envoyer un cœur';

  @override
  String get planning_recentPinned => 'Épinglés';

  @override
  String get planning_recentTitle => 'Récents';

  @override
  String get planning_recentSeeAll => 'Tout voir';

  @override
  String get planning_searchHint => 'Rechercher dans tes plans';

  @override
  String get planning_searchPromptTitle => 'Rechercher dans ton journal de couple';

  @override
  String get planning_searchPromptSubtitle => 'Trouve des mots dans tes plans : titres, notes et éléments de liste. Il faut une connexion.';

  @override
  String get planning_searchFailedSubtitle => 'Tes plans sont toujours là quand tu effaces la recherche.';

  @override
  String get planning_snoozeTitle => 'Me le rappeler plus tard';

  @override
  String get planning_snoozeNotNow => 'Pas maintenant';

  @override
  String get planning_snoozeInHour => 'Dans 1 heure';

  @override
  String get planning_snoozeTomorrow => 'Demain matin';

  @override
  String planning_spendSemantics(String currency) {
    return 'Répartition des dépenses en $currency';
  }

  @override
  String get planning_spendPaid => 'Payé';

  @override
  String get planning_spendUnpaid => 'Pas encore payé';

  @override
  String get planning_spendCounted => 'Compté';

  @override
  String get planning_spendLeft => 'Reste dans le budget';

  @override
  String get planning_guideAboutSubtitle => 'À quoi ça sert';

  @override
  String get planning_guideStepsTitle => 'Comment l\'utiliser';

  @override
  String planning_guideBlocksTitle(String thing) {
    return 'Les blocs de ton $thing';
  }

  @override
  String get planning_guideTipsTitle => 'Conseils';

  @override
  String get planning_skeletonLoadingPlans => 'Chargement des plans';

  @override
  String get planning_coverRename => 'Renommer';

  @override
  String get planning_coverRenameLabel => 'Titre';

  @override
  String get planning_coverChangeKindHint => 'Changer le type d\'événement';

  @override
  String get planning_coverKindPrompt => 'Quel type d\'événement ?';

  @override
  String get planning_entryPin => 'Épingler';

  @override
  String get planning_entryUnpin => 'Désépingler';

  @override
  String get planning_entryDelete => 'Supprimer';

  @override
  String get planning_entrySendInChat => 'Envoyer dans la discussion';

  @override
  String planning_entryDeleted(String title) {
    return '$title supprimé';
  }

  @override
  String get planning_entryUndo => 'Annuler';

  @override
  String get planning_ribbonHighlightNone => 'Aucun surlignage';

  @override
  String get planning_ribbonTextColourDefault => 'Couleur de texte par défaut';

  @override
  String planning_ribbonHighlightToken(String color) {
    return 'Surlignage $color';
  }

  @override
  String planning_ribbonTextToken(String color) {
    return 'Texte $color';
  }

  @override
  String get planning_ribbonColorYellow => 'jaune';

  @override
  String get planning_ribbonColorGreen => 'vert';

  @override
  String get planning_ribbonColorBlue => 'bleu';

  @override
  String get planning_ribbonColorPink => 'rose';

  @override
  String get planning_ribbonColorPurple => 'violet';

  @override
  String get planning_ribbonParagraphStyle => 'Style de paragraphe';

  @override
  String get planning_ribbonNormalText => 'Texte normal';

  @override
  String planning_ribbonHeadingLevel(int level) {
    return 'Titre $level';
  }

  @override
  String get planning_ribbonHeadingsOwnSize => 'Les titres ont leur propre taille. Choisis Texte normal dans Titre pour régler la taille.';

  @override
  String get planning_ribbonTextSize => 'Taille du texte';

  @override
  String get planning_ribbonSizeSmall => 'Petite';

  @override
  String get planning_ribbonSizeNormal => 'Normale';

  @override
  String get planning_ribbonSizeLarge => 'Grande';

  @override
  String get planning_ribbonSizeHuge => 'Énorme';

  @override
  String get planning_ribbonTapIntoText => 'Touche le texte pour le mettre en forme';

  @override
  String get planning_ribbonHeading => 'Titre';

  @override
  String get planning_ribbonHighlight => 'Surlignage';

  @override
  String get planning_ribbonTextColour => 'Couleur du texte';

  @override
  String get planning_ribbonHome => 'Accueil';

  @override
  String get planning_ribbonInsert => 'Insérer';

  @override
  String get planning_billAmountError => 'Saisis un montant, comme 250';

  @override
  String get planning_billAmountLabel => 'Montant';

  @override
  String get planning_billAmountPaidBy => 'Payé par';

  @override
  String get planning_billSpendYou => 'Toi';

  @override
  String get planning_billSpendMonth => 'Mois';

  @override
  String get planning_billSpendQuarter => 'Trimestre';

  @override
  String get planning_billSpendYear => 'Année';

  @override
  String get planning_billSpendPrevious => 'Précédent';

  @override
  String get planning_billSpendNext => 'Suivant';

  @override
  String get planning_billSpendLoadError => 'Impossible de charger ce qui a été dépensé.';

  @override
  String get planning_billSpendLoading => 'Chargement de ce qui a été dépensé';

  @override
  String get planning_billSpendEmpty => 'Rien n\'a été payé sur cette période.';

  @override
  String get planning_billSpendTotal => 'Total';

  @override
  String get planning_toolTrayText => 'Texte';

  @override
  String get planning_toolTrayChecklist => 'Liste à cocher';

  @override
  String get planning_toolTrayDate => 'Date';

  @override
  String get planning_toolTrayTable => 'Tableau';

  @override
  String get planning_toolTrayPhotos => 'Photos';

  @override
  String get planning_toolTrayLink => 'Lien';

  @override
  String get planning_toolTrayPlace => 'Lieu';

  @override
  String get planning_toolTrayExpenses => 'Dépenses';

  @override
  String get planning_toolTrayBudget => 'Budget';

  @override
  String get planning_toolTrayDatePoll => 'Sondage de dates';

  @override
  String get planning_toolTrayCountdown => 'Compte à rebours';

  @override
  String get planning_toolTrayProgress => 'Progression';

  @override
  String get planning_toolTrayDualClock => 'Double horloge';

  @override
  String get planning_toolTrayContacts => 'Contacts';

  @override
  String get planning_toolTrayWishlist => 'Liste de souhaits';

  @override
  String get planning_toolTrayPickList => 'Cœur en privé';

  @override
  String get planning_toolTrayBlock => 'Bloc';

  @override
  String get planning_conflictTitle => 'Ton partenaire vient de modifier ceci';

  @override
  String get planning_conflictTheirVersion => 'Sa version :';

  @override
  String get planning_conflictYourVersion => 'Ta version :';

  @override
  String get planning_conflictEmpty => '(vide)';

  @override
  String get planning_conflictKeepMine => 'Garder la mienne';

  @override
  String get planning_conflictUseTheirs => 'Utiliser la sienne';

  @override
  String get planning_conflictCopyMine => 'Copier la mienne, puis utiliser la sienne';

  @override
  String get planning_dateBlockChanged => 'Ton partenaire vient de modifier cette date. Voici sa version.';

  @override
  String get planning_dateBlockSingle => 'Une seule date';

  @override
  String get planning_dateBlockRange => 'Une date de début et une de fin';

  @override
  String get planning_dateBlockRemove => 'Retirer la date';

  @override
  String get planning_dateBlockEditHint => 'Changer ou retirer la date';

  @override
  String get planning_dateBlockPick => 'Choisir une date';

  @override
  String get planning_datePollSuggest => 'Proposer des dates';

  @override
  String get planning_datePollRemoved => 'Dates retirées';

  @override
  String get planning_datePollEmpty => 'Proposez quelques dates et votez pour celles qui conviennent.';

  @override
  String planning_datePollWorksFor(String name) {
    return 'Convient à $name';
  }

  @override
  String get planning_datePollWorksForMe => 'Me convient';

  @override
  String get planning_dualClockWaiting => 'L\'heure de ton partenaire s\'affiche ici quand il ou elle partage sa position.';

  @override
  String get planning_dualClockYou => 'Toi';

  @override
  String get planning_dualClockThem => 'Lui/elle';

  @override
  String get planning_doneShoppingTitle => 'Courses terminées';

  @override
  String get planning_doneShoppingTotalLabel => 'Combien ça a coûté';

  @override
  String get planning_doneShoppingTotalError => 'Saisis le total';

  @override
  String get planning_doneShoppingLog => 'L\'enregistrer comme dépense partagée';

  @override
  String get planning_doneShoppingGoesUnknown => 'Va dans Maison et factures si tu l\'as, ou dans les dépenses de ce plan';

  @override
  String planning_doneShoppingGoesBills(String title) {
    return 'Va dans $title dans Maison et factures';
  }

  @override
  String get planning_doneShoppingGoesPlan => 'Va dans les dépenses de ce plan';

  @override
  String get planning_goalFeelingGreat => 'Super 😄';

  @override
  String get planning_goalFeelingGood => 'Bien 🙂';

  @override
  String get planning_goalFeelingOkay => 'Moyen 😐';

  @override
  String get planning_goalFeelingHard => 'Difficile 😕';

  @override
  String get planning_goalCheckinTitle => 'Comment ça se passe ?';

  @override
  String get planning_goalCheckinLabel => 'Cette semaine';

  @override
  String get planning_goalCheckinHint => 'Une ligne sur cette semaine';

  @override
  String get planning_goalCheckinDelete => 'Supprimer';

  @override
  String planning_goalReachedWinTitle(String title) {
    return 'Nous avons atteint : $title';
  }

  @override
  String get planning_goalReachedTitle => 'Objectif atteint';

  @override
  String planning_goalReachedBody(String couple, String title) {
    return '$couple a atteint « $title »';
  }

  @override
  String get planning_goalReachedShare => 'Partager une victoire';

  @override
  String get planning_goalReachedClose => 'Fermer';

  @override
  String get planning_placeBlockChoose => 'Choisir un lieu';

  @override
  String get planning_placeBlockChange => 'Changer de lieu';

  @override
  String get planning_placeBlockOpenMaps => 'Ouvrir dans Plans';

  @override
  String get planning_placeBlockSearchUnavailable => 'La recherche n\'est pas disponible pour le moment. Tu peux quand même enregistrer le nom.';

  @override
  String planning_placeBlockUseTyped(String typed) {
    return 'Utiliser « $typed »';
  }

  @override
  String get planning_placeBlockNoPin => 'Sans épingle sur la carte';

  @override
  String get planning_categoryEditorEdit => 'Modifier la catégorie';

  @override
  String get planning_categoryEditorName => 'Nom';

  @override
  String get planning_categoryEditorNameHint => 'Déménagement';

  @override
  String get planning_categoryEditorIconHeading => 'Icône';

  @override
  String planning_categoryEditorIconLabel(String name) {
    return 'Icône $name';
  }

  @override
  String get planning_categoryEditorColourHeading => 'Couleur';

  @override
  String planning_categoryEditorColourLabel(String name) {
    return 'Couleur $name';
  }

  @override
  String get planning_startPlanTitle => 'Commencer un plan';

  @override
  String get planning_startPlanIntro => 'Quel type de plan ? Il s\'ouvre dans Planification, prêt pour des listes, un budget et un compte à rebours.';

  @override
  String get planning_startPlanLoadError => 'Impossible de charger tes plans.';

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
    return 'Plus pour $name';
  }

  @override
  String get planning_categoryTileOpen => 'Ouvrir';

  @override
  String get planning_categoryTileMoveUp => 'Monter';

  @override
  String get planning_categoryTileMoveDown => 'Descendre';

  @override
  String get planning_categoryTileHide => 'Masquer';

  @override
  String get planning_categoryTileShow => 'Afficher à nouveau';

  @override
  String get planning_contactFieldAdd => 'Ajouter un contact';

  @override
  String get planning_contactFieldEdit => 'Modifier le contact';

  @override
  String get planning_contactFieldAddSave => 'Ajouter';

  @override
  String get planning_contactFieldNone => 'Pas encore de contact';

  @override
  String planning_contactFieldRemove(String name) {
    return 'Retirer $name';
  }

  @override
  String planning_contactCall(String name) {
    return 'Appeler $name';
  }

  @override
  String get planning_contactChipHint => 'Ouvre ce que tu peux faire avec ce contact';

  @override
  String get planning_entScrRemindAgain => 'Nous te le rappellerons.';

  @override
  String planning_entScrOfflineRemoved(String name) {
    return 'Quelque chose que tu as modifié hors connexion a été supprimé par $name.';
  }

  @override
  String get planning_entScrOfflineRemovedNoName => 'Quelque chose que tu as modifié hors connexion a été supprimé par ton partenaire.';

  @override
  String planning_entScrConflictTitle(String name) {
    return '$name a aussi modifié ceci';
  }

  @override
  String get planning_entScrConflictTitleNoName => 'Ton partenaire a aussi modifié ceci';

  @override
  String get planning_entScrPutAwaySnack => 'Mis de côté. Il se trouve dans Terminés et archivés.';

  @override
  String get planning_entScrUndo => 'Annuler';

  @override
  String planning_entScrDeleted(String title) {
    return '$title supprimé';
  }

  @override
  String get planning_entScrBlockRemoved => 'Bloc retiré';

  @override
  String get planning_entScrAddLinkTitle => 'Ajouter un lien';

  @override
  String get planning_entScrAddLinkLabel => 'Adresse web';

  @override
  String get planning_entScrAddLinkHint => 'airbnb.com/rooms/…';

  @override
  String get planning_entScrChoosingTitle => 'Que choisissez-vous ?';

  @override
  String get planning_entScrChoosingNames => 'Prénoms';

  @override
  String get planning_entScrChoosingNamesHint => 'Les cœurs restent privés jusqu\'à ce que vous aimiez le même';

  @override
  String get planning_entScrChoosingIdeas => 'Idées';

  @override
  String get planning_entScrChoosingIdeasHint => 'Les coups de cœur restent privés jusqu\'à ce que vous aimiez la même';

  @override
  String get planning_entScrGoalMoney => 'Mettre de l\'argent de côté';

  @override
  String get planning_entScrGoalMoneyHint => 'Ajouter des montants vers une cible';

  @override
  String get planning_entScrGoalCount => 'Compter quelque chose';

  @override
  String get planning_entScrGoalCountHint => 'Séances de sport, livres, soirées cuisinées à la maison';

  @override
  String get planning_entScrGoalChecklist => 'Suivre une liste à cocher';

  @override
  String get planning_entScrGoalChecklistHint => 'Se remplit à mesure que la liste à cocher de ce plan est cochée';

  @override
  String get planning_entScrNewerVersion => 'Ce bloc nécessite une version plus récente d\'Attune.';

  @override
  String get planning_entScrSearchIdeas => 'Rechercher des idées';

  @override
  String get planning_entScrPlanOptions => 'Options du plan';

  @override
  String get planning_entScrMenuSendInChat => 'Envoyer dans la discussion';

  @override
  String get planning_entScrMenuDone => 'Marquer comme terminé';

  @override
  String get planning_entScrMenuReopen => 'Rouvrir';

  @override
  String get planning_entScrMenuPutAway => 'Mettre de côté en douceur';

  @override
  String get planning_entScrMenuNext => 'Commencer le suivant';

  @override
  String get planning_entScrMenuSplitOn => 'Partager les coûts';

  @override
  String get planning_entScrMenuSplitOff => 'Arrêter de partager les coûts';

  @override
  String planning_entScrMenuTellMe(String name) {
    return 'Me prévenir quand $name modifie ce plan';
  }

  @override
  String get planning_entScrMenuTellMeNoName => 'Me prévenir quand mon partenaire modifie ce plan';

  @override
  String get planning_entScrMenuDelete => 'Supprimer';

  @override
  String get planning_entScrLoadingPlan => 'Chargement du plan';

  @override
  String planning_entScrBlockOptions(String name) {
    return 'Options pour $name';
  }

  @override
  String get planning_entScrBlockEditLink => 'Modifier le lien';

  @override
  String get planning_entScrBlockChangeKind => 'Changer le type';

  @override
  String get planning_entScrBlockCheckin => 'Point hebdomadaire';

  @override
  String get planning_entScrBlockUp => 'Monter';

  @override
  String get planning_entScrBlockDown => 'Descendre';

  @override
  String get planning_entScrSortDue => 'Échéance la plus proche';

  @override
  String get planning_entScrSortAdded => 'Ordre d\'ajout';

  @override
  String get planning_entScrSortLowest => 'Du plus bas au plus haut';

  @override
  String get planning_entScrSortHighest => 'Du plus haut au plus bas';

  @override
  String get planning_entScrPaidByAnyone => 'Payé par l\'un ou l\'autre';

  @override
  String planning_entScrPaidBy(String name) {
    return 'Payé par $name';
  }

  @override
  String planning_entScrChangesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications en attente de synchronisation',
      one: '1 modification en attente de synchronisation',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrRetrySync => 'Réessayer la synchronisation';

  @override
  String planning_entScrChangesDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications n\'ont pas pu être enregistrées',
      one: '1 modification n\'a pas pu être enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrTemplateNote => 'Modèle. Les nouveaux plans partent de celui-ci.';

  @override
  String get planning_entScrShowDate => 'Afficher la date';

  @override
  String planning_entScrChecklistDone(int done, int total) {
    return '$done sur $total faits';
  }

  @override
  String get planning_entScrShowChecklist => 'Afficher la liste à cocher';

  @override
  String get planning_entScrSettleTitle => 'Faire les comptes ?';

  @override
  String get planning_entScrSettleBody => 'Marque tout jusqu\'ici comme remboursé. Les nouvelles dépenses repartent d\'un solde neuf.';

  @override
  String get planning_entScrSettleConfirm => 'Régler';

  @override
  String get planning_entScrAllEven => 'Les comptes sont équilibrés';

  @override
  String planning_entScrOwes(String debtor, String creditor, String amount) {
    return '$debtor doit $amount à $creditor';
  }

  @override
  String get planning_entScrMarkSettled => 'Marquer comme réglé';

  @override
  String get planning_entScrTitleHint => 'Titre';

  @override
  String planning_spendChangeUp(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'En hausse de $percent % par rapport au mois dernier',
        'quarter': 'En hausse de $percent % par rapport au trimestre dernier',
        'other': 'En hausse de $percent % par rapport à l\'année dernière',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeDown(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'En baisse de $percent % par rapport au mois dernier',
        'quarter': 'En baisse de $percent % par rapport au trimestre dernier',
        'other': 'En baisse de $percent % par rapport à l\'année dernière',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeSame(String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'Pareil que le mois dernier',
        'quarter': 'Pareil que le trimestre dernier',
        'other': 'Pareil que l\'année dernière',
      },
    );
    return '$_temp0';
  }

  @override
  String get planning_billDueToday => 'À payer aujourd\'hui';

  @override
  String planning_billDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'À payer dans $count jours',
      one: 'À payer dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get planning_topupToday => 'Dernière recharge aujourd\'hui';

  @override
  String get planning_topupYesterday => 'Dernière recharge hier';

  @override
  String planning_topupDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dernière recharge il y a $count jours',
      one: 'Dernière recharge il y a 1 jour',
    );
    return '$_temp0';
  }

  @override
  String planning_topupOnDate(String date) {
    return 'Dernière recharge le $date';
  }

  @override
  String planning_billPaidFor(String month) {
    return 'Payé pour $month';
  }

  @override
  String get planning_billPaid => 'Payé';

  @override
  String get planning_itineraryNoDay => 'Pas encore de jour';

  @override
  String planning_itineraryDayNumber(int number) {
    return 'Jour $number';
  }

  @override
  String get planning_pickBothLove => 'Vous adorez tous les deux';

  @override
  String get planning_pickBothLiked => 'Vous avez tous les deux aimé';

  @override
  String planning_pickLastTime(String date) {
    return 'La dernière fois : $date';
  }

  @override
  String planning_historyThisWeek(int count, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semaines affichées',
      one: '1 semaine affichée',
    );
    return 'Cette semaine $count ; $_temp0';
  }

  @override
  String planning_historyThisWeekOf(int count, int target, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semaines affichées',
      one: '1 semaine affichée',
    );
    return 'Cette semaine $count sur $target ; $_temp0';
  }

  @override
  String get planning_historyNoProgress => 'Pas encore de progression';

  @override
  String planning_historyFromTo(String from, String fromDate, String to, String toDate) {
    return 'De $from le $fromDate à $to le $toDate';
  }

  @override
  String planning_historyFromToTarget(String from, String fromDate, String to, String toDate, String target) {
    return 'De $from le $fromDate à $to le $toDate, cible $target';
  }

  @override
  String planning_expenseRowN(int number) {
    return 'Ligne $number';
  }

  @override
  String get planning_expenseLeftInBudget => 'Reste dans le budget';

  @override
  String get planning_expenseOther => 'Autre';

  @override
  String get planning_expensePartnerChanged => 'Ton partenaire vient de modifier cette dépense. Voici sa version.';

  @override
  String get planning_expenseHowMuchThisTime => 'Combien cette fois ?';

  @override
  String get planning_expenseShowingLatest => 'Voici la version la plus récente.';

  @override
  String get planning_expenseAlreadyPaidLatest => 'Déjà payé. Voici la version la plus récente.';

  @override
  String planning_expenseBillPaid(String item, String month) {
    return '$item payé pour $month.';
  }

  @override
  String planning_expenseBillPaidNextDue(String item, String month, String date) {
    return '$item payé pour $month. Prochaine échéance le $date';
  }

  @override
  String get planning_expenseUndo => 'Annuler';

  @override
  String get planning_expenseTopUp => 'Recharger';

  @override
  String planning_expenseRemoved(String name) {
    return '$name retiré';
  }

  @override
  String get planning_expenseNothingSpent => 'Rien de dépensé pour l\'instant.';

  @override
  String planning_expenseNothingPaidBy(String name) {
    return 'Rien de payé par $name pour l\'instant.';
  }

  @override
  String get planning_expenseItemsHeader => 'Éléments';

  @override
  String get planning_expensePricesHeader => 'Prix';

  @override
  String get planning_expenseMarkUnpaid => 'Marquer comme non payé';

  @override
  String get planning_expenseMarkPaid => 'Marquer comme payé';

  @override
  String get planning_expenseDelete => 'Supprimer';

  @override
  String planning_expenseDue(String date) {
    return 'Échéance le $date';
  }

  @override
  String get planning_expenseYou => 'Toi';

  @override
  String get planning_expenseRepeatsEvery3Months => 'Se répète tous les 3 mois';

  @override
  String get planning_expenseRepeatsEveryYear => 'Se répète chaque année';

  @override
  String get planning_expenseRepeatsMonthly => 'Se répète chaque mois';

  @override
  String planning_expensePaidBySemantics(String name) {
    return 'Payé par $name';
  }

  @override
  String get planning_expensePaid => 'Payé';

  @override
  String get planning_expenseLeftToPay => 'Reste à payer';

  @override
  String get planning_expenseTotal => 'Total';

  @override
  String get planning_expenseAllPaid => 'Tout est payé';

  @override
  String get planning_expenseAddExpense => 'Ajouter une dépense';

  @override
  String get planning_expenseEditExpense => 'Modifier la dépense';

  @override
  String get planning_expenseDefaultTitle => 'Dépenses';

  @override
  String get planning_expenseTabBills => 'Factures';

  @override
  String get planning_expenseTabSpent => 'Dépensé';

  @override
  String get planning_expenseKind => 'Type';

  @override
  String get planning_expenseKindBill => 'Facture';

  @override
  String get planning_expenseKindTopUp => 'Recharge';

  @override
  String get planning_expenseKindOneOff => 'Ponctuel';

  @override
  String get planning_expenseRepeats => 'Se répète';

  @override
  String get planning_expenseEveryMonth => 'Chaque mois';

  @override
  String get planning_expenseEvery3Months => 'Tous les 3 mois';

  @override
  String get planning_expenseEveryYear => 'Chaque année';

  @override
  String get planning_expenseRepeatsEveryMonth => 'Se répète chaque mois';

  @override
  String get planning_expenseSayWhatFor => 'Indique à quoi cela correspond';

  @override
  String get planning_expenseEnterAmountLike => 'Saisis un montant, comme 12,50';

  @override
  String get planning_expenseEnterAmount => 'Saisis un montant';

  @override
  String get planning_expenseEnterShare => 'Saisis sa part, jusqu\'au montant';

  @override
  String get planning_expenseEnterPercent => 'Saisis un pourcentage de 0 à 100';

  @override
  String get planning_expenseWhatFor => 'À quoi ça correspond';

  @override
  String get planning_expenseWhatForHint => 'Dîner, taxi, billets…';

  @override
  String get planning_expenseAmount => 'Montant';

  @override
  String get planning_expenseNoDueDate => 'Pas d\'échéance';

  @override
  String get planning_expenseClearDueDate => 'Effacer l\'échéance';

  @override
  String get planning_expensePaidByLabel => 'Payé par';

  @override
  String get planning_expenseMe => 'Moi';

  @override
  String get planning_expensePartner => 'Partenaire';

  @override
  String get planning_expenseSplit => 'Répartition';

  @override
  String get planning_expenseSplitEqual => 'À parts égales';

  @override
  String get planning_expenseSplitAmount => 'Un montant';

  @override
  String get planning_expenseSplitPercent => 'Un pourcentage';

  @override
  String get planning_expenseOtherShare => 'La part de l\'autre personne';

  @override
  String get planning_expenseOtherShareHelper => 'Ce que doit la personne qui n\'a pas payé';

  @override
  String get planning_expenseOtherSharePercent => 'La part de l\'autre personne (%)';

  @override
  String get planning_expenseSplitEqually => 'Partager à parts égales';

  @override
  String get planning_ideaLibOwnGroup => 'Vos propres idées';

  @override
  String get planning_ideaLibNoMatch => 'Aucune idée ne correspond. Essaie avec moins de filtres.';

  @override
  String get planning_ideaLibNoneHere => 'Aucune idée ici pour le moment.';

  @override
  String planning_ideaLibLike(String title) {
    return 'Aimer $title';
  }

  @override
  String get planning_ideaLibAbout => 'À propos de cette idée';

  @override
  String get planning_ideaLibThingsToDo => 'Choses à faire';

  @override
  String get planning_ideaLibAddToOurs => 'Ajouter à nos idées';

  @override
  String get planning_ideaLibPlanThis => 'Planifier cette soirée';

  @override
  String get planning_itemDetailsYourPartner => 'ton partenaire';

  @override
  String get planning_itemDetailsWhoMe => 'Moi';

  @override
  String get planning_itemDetailsDelete => 'Supprimer';

  @override
  String get planning_itemDetailsRemindMeAt => 'Me rappeler à';

  @override
  String planning_itemDetailsAskedOnSave(String name) {
    return '$name recevra la demande quand tu enregistreras';
  }

  @override
  String planning_itemDetailsAsk(String name) {
    return 'Demander à $name';
  }

  @override
  String planning_itemDetailsWhoHintSolo(String couple) {
    return 'Choisis « $couple » quand c\'est pour vous deux.';
  }

  @override
  String planning_itemDetailsWhoHintPick(String couple) {
    return 'Choisis qui s\'en occupe, ou « $couple » si l\'un de vous deux peut le faire.';
  }

  @override
  String planning_itemDetailsWhoHintPickAsk(String couple, String name) {
    return 'Choisis qui s\'en occupe, ou « $couple » si l\'un de vous deux peut le faire. Demander à $name lui envoie la demande pour qu\'il ou elle l\'accepte ou la refuse.';
  }

  @override
  String get planning_itemDetailsAddDueDate => 'Ajouter une échéance';

  @override
  String planning_itemDetailsDue(String date) {
    return 'Échéance le $date';
  }

  @override
  String get planning_itemDetailsClearDueDate => 'Effacer l\'échéance';

  @override
  String get planning_itemDetailsPriceEach => 'Prix unitaire';

  @override
  String planning_itemDetailsPricePerUnit(String unit) {
    return 'Prix par $unit';
  }

  @override
  String get planning_itemDetailsPriceError => 'Saisis un prix';

  @override
  String get planning_itemDetailsAisle => 'Rayon';

  @override
  String get planning_itemDetailsNoUnit => 'Sans unité';

  @override
  String get planning_itemDetailsQuantity => 'Quantité';

  @override
  String get planning_itemDetailsQuantityError => 'Saisis un nombre';

  @override
  String get planning_itemDetailsUnit => 'Unité';

  @override
  String get planning_itemDetailsTakeTurns => 'Alterner';

  @override
  String planning_itemDetailsTurnsYouFirst(String partner) {
    return 'Alterne entre toi et $partner à chaque fois que c\'est fait';
  }

  @override
  String planning_itemDetailsTurnsPartnerFirst(String partner) {
    return 'Alterne entre $partner et toi à chaque fois que c\'est fait';
  }

  @override
  String get planning_itemDetailsImportant => 'Important';

  @override
  String get planning_itemDetailsRepeatNever => 'Jamais';

  @override
  String get planning_itemDetailsRepeatDaily => 'Chaque jour';

  @override
  String get planning_itemDetailsRepeatWeekly => 'Chaque semaine';

  @override
  String get planning_itemDetailsRepeatMonthly => 'Chaque mois';

  @override
  String get planning_itemDetailsRepeatDays => 'Jours choisis';

  @override
  String get planning_itemDetailsRepeat => 'Répétition';

  @override
  String get planning_itemDetailsStartsToday => 'Pas encore d\'échéance, donc cela commence aujourd\'hui.';

  @override
  String planning_itemDetailsDaySelected(String day) {
    return '$day, sélectionné';
  }

  @override
  String get planning_itemDetailsReminderMorning => 'Le jour même, le matin';

  @override
  String get planning_itemDetailsReminderDayOf => 'Le jour même, à une heure choisie';

  @override
  String get planning_itemDetailsReminderDayBefore => 'La veille, à une heure choisie';

  @override
  String get planning_itemDetailsReminderNone => 'Pas de rappel';

  @override
  String get planning_itemDetailsReminder => 'Rappel';

  @override
  String get planning_itemDetailsReminderNeedsDue => 'Ajoute une échéance ci-dessus pour recevoir ce rappel.';

  @override
  String planning_itemDetailsRemindAt(String time) {
    return 'Rappel à $time';
  }

  @override
  String get planning_itemDetailsRemoveStep => 'Retirer l\'étape';

  @override
  String get planning_itemDetailsNewStep => 'Nouvelle étape';

  @override
  String get planning_itemDetailsAddStep => 'Ajouter une étape';

  @override
  String planning_itemDetailsStepsMax(int count) {
    return '$count étapes au maximum.';
  }

  @override
  String planning_itemDetailsAddedBy(String name) {
    return 'Ajouté par $name';
  }

  @override
  String get planning_itemDetailsAdded => 'Ajouté';

  @override
  String planning_itemDetailsLastDoneBy(String name) {
    return 'Dernière fois fait par $name';
  }

  @override
  String get planning_itemDetailsLastDone => 'Dernière fois fait';

  @override
  String get planning_itemDetailsSave => 'Enregistrer';

  @override
  String get planning_itemDetailsCardItem => 'L\'élément';

  @override
  String get planning_itemDetailsCardItemHint => 'Ce que c\'est et combien il t\'en faut. Active Important pour le garder en haut de sa section.';

  @override
  String get planning_itemDetailsItemLabel => 'Élément';

  @override
  String get planning_itemDetailsItemHint => 'Lait';

  @override
  String get planning_itemDetailsItemError => 'Saisis l\'élément';

  @override
  String get planning_itemDetailsCardWhere => 'Où il va';

  @override
  String get planning_itemDetailsCardWhereAisleHint => 'Choisis son rayon et ta liste suit le magasin, pour que tu puisses faire le tour dans l\'ordre.';

  @override
  String get planning_itemDetailsCardWhereSectionHint => 'Donne-lui une section, comme Produits laitiers, et il se range avec les autres produits laitiers de ta liste.';

  @override
  String get planning_itemDetailsSectionLabel => 'Section (facultatif)';

  @override
  String get planning_itemDetailsSectionHint => 'Comme Fruits et légumes ou Produits laitiers';

  @override
  String get planning_itemDetailsCardWho => 'Qui s\'en occupe';

  @override
  String get planning_itemDetailsCardWhen => 'Quand';

  @override
  String get planning_itemDetailsCardWhenHint => 'Ajoute une échéance pour recevoir un rappel. La répétition le fait revenir à chaque fois qu\'il est coché.';

  @override
  String get planning_itemDetailsCardWhenHintBasic => 'Une échéance s\'affiche quand il faut le faire.';

  @override
  String get planning_itemDetailsCardSteps => 'Étapes';

  @override
  String get planning_itemDetailsCardStepsHint => 'Découpe-le en petites étapes et coche chacune au fur et à mesure.';

  @override
  String get planning_itemDetailsCardContact => 'Contact';

  @override
  String get planning_itemDetailsCardContactHint => 'Qui appeler à ce sujet, comme le plombier. Quand il a un numéro, l\'élément affiche un bouton d\'appel.';

  @override
  String get planning_itemDetailsCardNotes => 'Notes';

  @override
  String get planning_itemDetailsCardNotesHint => 'Tout ce qui mérite d\'être retenu : une marque, une taille, un lien.';

  @override
  String get planning_itemDetailsNotesHint => 'Tout ce qui mérite d\'être retenu';

  @override
  String get planning_surpriseFinding => 'Recherche d\'une idée de soirée';

  @override
  String get planning_surprisePicking => 'On choisit une soirée pour vous…';

  @override
  String get planning_surpriseThingsToTry => 'Choses à essayer';

  @override
  String get planning_surpriseWhen => 'Quelle est la date ?';

  @override
  String get planning_surpriseNotYetHint => 'Choisissez-la ensemble dans le plan';

  @override
  String get planning_surpriseNone => 'Aucune idée pour le moment.';

  @override
  String get planning_surpriseAnother => 'Une autre';

  @override
  String get planning_featureNote_shoppingTitle => 'Au magasin';

  @override
  String get planning_featureNote_shoppingBody => 'Touche « Je suis au magasin » pour prévenir ton partenaire, puis fais tes courses rayon par rayon. Si tu ajoutes des prix, tu peux voir un Total estimé avant de partir.';

  @override
  String get planning_featureNote_checklistTitle => 'Plus qu\'une coche';

  @override
  String get planning_featureNote_checklistBody => 'Touche un élément pour lui donner une échéance, un rappel, une répétition ou quelqu\'un qui s\'en occupe, et fais-le glisser vers la droite pour en retirer un.';

  @override
  String get planning_featureNote_goalTitle => 'Suis ton objectif';

  @override
  String get planning_featureNote_goalBody => 'Touche Ajouter chaque fois que tu mets quelque chose de côté pour lui, et dès qu\'il y a une cible et une date, la ligne au-dessus indique ton rythme. Si tu dois reprendre une contribution, fais-la glisser vers la droite.';

  @override
  String get planning_featureNote_stepsTitle => 'Les étapes s\'additionnent';

  @override
  String get planning_featureNote_stepsBody => 'Chaque élément que tu coches dans la liste suivie fait avancer l\'objectif, et dès qu\'il y a une date, la ligne au-dessus indique ton rythme.';

  @override
  String get planning_featureNote_habitTitle => 'Une semaine neuve, chaque semaine';

  @override
  String get planning_featureNote_habitBody => 'Touche Fait aujourd\'hui à chaque fois, ou Un autre jour pour un oubli, et la semaine repart chaque lundi.';

  @override
  String get planning_featureNote_budgetTitle => 'Budget et Répartition';

  @override
  String get planning_featureNote_budgetBody => 'Touche Compte pour choisir ce qu\'il additionne, soit toutes les dépenses du plan, soit une seule liste, et Répartition montre où va l\'argent.';

  @override
  String get planning_featureNote_expensesTitle => 'Payé ou encore à payer';

  @override
  String get planning_featureNote_expensesBody => 'Fais glisser vers la gauche pour marquer une dépense comme payée, ou vers la droite pour la supprimer, et les totaux montrent ce qui est payé et ce qui reste à payer.';

  @override
  String get planning_featureNote_datePollTitle => 'Choisir des dates ensemble';

  @override
  String get planning_featureNote_datePollBody => 'Proposez quelques dates et touchez Me convient sur celles qui vous vont, et quand tout le monde est d\'accord sur une, C\'est décidé en fait la date du plan.';

  @override
  String get planning_featureNote_countdownTitle => 'Le compte à rebours';

  @override
  String get planning_featureNote_countdownBody => 'Touche le compte à rebours pour compter jusqu\'à l\'une des dates du plan ou jusqu\'à une date à lui, et il affiche combien de jours il reste.';

  @override
  String get planning_featureNote_dualClockTitle => 'Ton heure et la sienne';

  @override
  String get planning_featureNote_dualClockBody => 'Cela montre ton heure et celle de ton partenaire, avec sa ville, et cela se remplit quand ton partenaire partage sa position.';

  @override
  String get planning_featureNote_wishlistTitle => 'Les cadeaux restent une surprise';

  @override
  String get planning_featureNote_wishlistBody => 'Touche Je l\'offre sur le souhait de ton partenaire, qui reste une surprise jusqu\'à ce que tu le marques comme offert, ou touche Je l\'ai eu sur ton propre souhait une fois que tu l\'as acheté toi-même. Les idées pour ton partenaire sont des cadeaux auxquels tu penses, et personne d\'autre ne peut les voir.';

  @override
  String get planning_featureNote_pickListTitle => 'Les cœurs restent privés';

  @override
  String get planning_featureNote_pickListBody => 'Ce que tu aimes ou mets en cœur reste privé jusqu\'à ce que vous choisissiez tous les deux le même, et il s\'affiche alors comme une correspondance pour vous deux.';

  @override
  String get planning_featureNote_contactsTitle => 'Qui appeler';

  @override
  String get planning_featureNote_contactsBody => 'Touche un contact pour l\'appeler, lui écrire, lui envoyer un e-mail ou l\'enregistrer dans ton téléphone, et fais-le glisser vers la droite pour en retirer un.';

  @override
  String get planning_featureNote_tableTitle => 'Fais du tableau le tien';

  @override
  String get planning_featureNote_tableBody => 'Touche le bouton des colonnes pour ajouter de l\'argent, des dates, oui ou non, et plus. Pour modifier une ligne, touche-la, et pour la supprimer, fais-la glisser vers la droite.';

  @override
  String get planning_featureNote_placeTitle => 'Trouve ton chemin';

  @override
  String get planning_featureNote_placeBody => 'Touche Ouvrir dans Plans pour t\'y rendre, et utilise le crayon pour changer le lieu.';

  @override
  String get planning_featureNote_linkTitle => 'Les liens s\'ouvrent sur place';

  @override
  String get planning_featureNote_linkBody => 'Un lien affiche un aperçu, et les liens YouTube se lisent directement ici, et tu peux le modifier avec Modifier le lien dans le menu du bloc.';

  @override
  String get planning_featureNote_photoTitle => 'Tes photos';

  @override
  String get planning_featureNote_photoBody => 'Tu peux ajouter jusqu\'à 10 photos, et les informations de localisation sont retirées avant leur enregistrement. Fais glisser la pile pour parcourir, et touche-en une pour l\'ouvrir.';

  @override
  String get planning_featureNote_dateTitle => 'Dans votre calendrier';

  @override
  String get planning_featureNote_dateBody => 'Une date que tu définis ici s\'affiche dans votre calendrier partagé, avec un compte à rebours dessous, et tu peux choisir un seul jour ou un début et une fin.';

  @override
  String get planning_featureNote_textTitle => 'Écris à ta façon';

  @override
  String get planning_featureNote_textBody => 'Touche le texte et utilise Accueil pour les titres, les couleurs et les listes, et Insérer ajoute une liste à cocher, une date ou autre chose là où se trouve ton curseur.';

  @override
  String get planning_eventType_wedding => 'Mariage';

  @override
  String get planning_eventWhen_wedding => 'Quand a lieu le mariage ?';

  @override
  String get planning_eventType_birthday => 'Anniversaire';

  @override
  String get planning_eventWhen_birthday => 'Quand a lieu l\'anniversaire ?';

  @override
  String get planning_eventType_anniversary => 'Anniversaire de couple';

  @override
  String get planning_eventWhen_anniversary => 'Quand a lieu l\'anniversaire de couple ?';

  @override
  String get planning_eventType_engagement => 'Fiançailles';

  @override
  String get planning_eventWhen_engagement => 'Quand ont lieu les fiançailles ?';

  @override
  String get planning_eventType_babyShower => 'Baby shower';

  @override
  String get planning_eventWhen_babyShower => 'Quand a lieu la baby shower ?';

  @override
  String get planning_eventType_graduation => 'Remise de diplôme';

  @override
  String get planning_eventWhen_graduation => 'Quand a lieu la remise de diplôme ?';

  @override
  String get planning_eventType_party => 'Fête';

  @override
  String get planning_eventWhen_party => 'Quand a lieu la fête ?';

  @override
  String get planning_eventType_other => 'Autre chose';

  @override
  String get planning_eventWhen_other => 'Quel est le jour ?';

  @override
  String get planning_starter_goalPrompt => 'Vers quoi travailles-tu ?';

  @override
  String get planning_starter_datesPrompt => 'Connais-tu tes dates ?';

  @override
  String get planning_starter_eventPrompt => 'Que célébrez-vous ?';

  @override
  String get planning_starter_dateNightPrompt => 'Quelle est la date ?';

  @override
  String get planning_starter_dateNightLabel => 'La date';

  @override
  String get planning_starter_babyPrompt => 'Quelle est la date prévue ?';

  @override
  String get planning_starter_babyLabel => 'Date prévue';

  @override
  String get planning_starter_dietPrompt => 'Combien de fois par semaine veux-tu cuisiner à la maison ?';

  @override
  String get planning_starter_groceriesPrompt => 'Quel est ton budget pour les courses ?';

  @override
  String get planning_starter_wishlistPrompt => 'Quel est ton budget cadeaux ?';

  @override
  String get planning_starter_homeBillsPrompt => 'Quel est ton budget mensuel ?';

  @override
  String get planning_titleHint_trips => 'Lisbonne en mai';

  @override
  String get planning_titleHint_events => 'Les 30 ans de Harold';

  @override
  String get planning_titleHint_dateNights => 'Pique-nique au bord du lac';

  @override
  String get planning_titleHint_goals => 'Courir un 10 km d\'ici juin';

  @override
  String get planning_titleHint_groceries => 'Courses de la semaine';

  @override
  String get planning_titleHint_homeBills => 'Factures de septembre';

  @override
  String get planning_titleHint_baby => 'Se préparer pour bébé';

  @override
  String get planning_titleHint_family => 'Ce trimestre scolaire';

  @override
  String get planning_titleHint_wedding => 'Notre jour de mariage';

  @override
  String get planning_titleHint_wishlist => 'Ce qu\'on aimerait pour Noël';

  @override
  String get planning_titleHint_diet => 'Bien manger ce mois-ci';

  @override
  String get planning_titleHint_everyday => 'Courses du samedi';

  @override
  String get planning_titleHint_nextVisit => 'Ta visite en mars';

  @override
  String get planning_titleHint_notes => 'Idées pour le salon';

  @override
  String get planning_titleHint_todos => 'Ce week-end';

  @override
  String get planning_titleHint_default => 'Notre prochain plan';

  @override
  String get planning_inlineTextGone => 'Ton partenaire a retiré ce bloc.';

  @override
  String planning_budgetSourceGroceries(String title) {
    return '$title (estimation)';
  }

  @override
  String planning_budgetSourceTable(String title) {
    return '$title (tableau)';
  }

  @override
  String planning_budgetSourceWishlist(String title) {
    return '$title (tes cadeaux)';
  }

  @override
  String get planning_budgetShoppingList => 'Liste de courses';

  @override
  String get planning_budgetWishlist => 'Liste de souhaits';

  @override
  String planning_budgetSubGroceries(String title) {
    return '$title - total estimé';
  }

  @override
  String get planning_budgetSubTable => 'Tableau - toutes ses colonnes d\'argent';

  @override
  String planning_budgetSubWishlist(String title) {
    return '$title - tes cadeaux et tes idées';
  }

  @override
  String get planning_budgetPartnerChanged => 'Ton partenaire vient de modifier le budget. Voici sa version.';

  @override
  String get planning_budgetWhatItCounts => 'Ce qu\'il compte';

  @override
  String get planning_budgetAllExpenses => 'Toutes les dépenses';

  @override
  String get planning_budgetAllExpensesHint => 'Toutes les dépenses de ce plan';

  @override
  String planning_budgetNoneEstimated(String amount) {
    return 'Aucun budget défini. Total estimé : $amount';
  }

  @override
  String planning_budgetNoneSpent(String amount) {
    return 'Aucun budget défini. Dépensé jusqu\'ici : $amount';
  }

  @override
  String planning_budgetOver(String amount) {
    return '$amount au-dessus du budget';
  }

  @override
  String planning_budgetLeft(String amount) {
    return '$amount restants';
  }

  @override
  String planning_budgetOf(String amount) {
    return 'sur $amount';
  }

  @override
  String planning_budgetEstimatedAmount(String amount) {
    return '$amount estimés';
  }

  @override
  String planning_budgetSpentAmount(String amount) {
    return '$amount dépensés';
  }

  @override
  String planning_budgetAlsoEstimated(String amounts) {
    return 'Également estimé : $amounts (non compté)';
  }

  @override
  String planning_budgetAlsoSpent(String amounts) {
    return 'Également dépensé : $amounts (non compté)';
  }

  @override
  String planning_budgetCounts(String source) {
    return 'Compte : $source';
  }

  @override
  String get planning_budgetSet => 'Définir le budget';

  @override
  String get planning_budgetBreakdownEmpty => 'Ajoute au moins deux montants pour voir une répartition.';

  @override
  String get planning_budgetTabBreakdown => 'Répartition';

  @override
  String planning_budgetOnlyCurrency(String currency, String left) {
    return 'Seuls les montants en $currency seront comptés. $left ne le seront pas.';
  }

  @override
  String planning_budgetAmountsJoin(String first, String second) {
    return '$first et $second';
  }

  @override
  String get planning_budgetEnterAmount => 'Saisis un montant, comme 500';

  @override
  String planning_checklistRemoved(String item) {
    return '$item retiré';
  }

  @override
  String get planning_checklistImportant => 'Important';

  @override
  String planning_checklistAssignedTo(String name) {
    return 'Assigné à $name';
  }

  @override
  String planning_checklistSemDone(String item) {
    return '$item, fait';
  }

  @override
  String planning_checklistSemNotDone(String item) {
    return '$item, pas fait';
  }

  @override
  String planning_checklistSemPriceDone(String item, String price) {
    return '$item, $price, fait';
  }

  @override
  String planning_checklistSemPriceNotDone(String item, String price) {
    return '$item, $price, pas fait';
  }

  @override
  String get planning_checklistMoveUp => 'Monter';

  @override
  String get planning_checklistMoveDown => 'Descendre';

  @override
  String get planning_checklistReorder => 'Réorganiser';

  @override
  String planning_checklistDue(String date) {
    return 'Échéance le $date';
  }

  @override
  String get planning_checklistYourPartner => 'Ton partenaire';

  @override
  String planning_checklistOfflineNotTold(String name) {
    return 'Tu es hors connexion : $name n\'a reçu aucune notification.';
  }

  @override
  String get planning_checklistAtTheShopButton => 'Je suis au magasin';

  @override
  String get planning_checklistYouAtShop => 'Tu es au magasin';

  @override
  String planning_checklistPartnerAtShop(String name) {
    return '$name est au magasin';
  }

  @override
  String planning_checklistShopSince(String time) {
    return 'depuis $time';
  }

  @override
  String get planning_checklistOpenShop => 'Ouvrir la vue de courses';

  @override
  String get planning_checklistShoppingList => 'Liste de courses';

  @override
  String get planning_checklistEstimatedTotal => 'Total estimé';

  @override
  String planning_checklistStillToBuy(int count) {
    return '$count encore à acheter';
  }

  @override
  String planning_checklistWithoutPrice(int count) {
    return '$count sans prix';
  }

  @override
  String get planning_checklistBoughtBefore => 'Déjà acheté';

  @override
  String planning_checklistAddAgainSem(String item) {
    return 'Ajouter $item à nouveau';
  }

  @override
  String get planning_checklistAddAgain => 'Ajouter à nouveau';

  @override
  String get planning_checklistShowAll => 'Tout afficher';

  @override
  String get planning_checklistAddItem => 'Ajouter un élément';

  @override
  String get planning_checklistDefaultTitle => 'Liste à cocher';

  @override
  String planning_checklistDoneCount(int count) {
    return '$count faits';
  }

  @override
  String get planning_contactsEmpty => 'Garde ici les personnes dont ce plan a besoin, comme le traiteur ou l\'hôtel, pour que vous puissiez les appeler en un seul geste.';

  @override
  String planning_contactsRemoved(String name) {
    return '$name retiré';
  }

  @override
  String get planning_contactsRemoveFromPlan => 'Retirer de ce plan';

  @override
  String get planning_contactsOpenHint => 'Ouvre ce que tu peux faire avec ce contact';

  @override
  String planning_contactsText(String name) {
    return 'Envoyer un message à $name';
  }

  @override
  String get planning_linkAdd => 'Ajouter un lien';

  @override
  String get planning_linkPlayVideo => 'Lire la vidéo';

  @override
  String get planning_linkOpenYoutube => 'Ouvrir dans YouTube';

  @override
  String planning_pickListBothLoveName(String name) {
    return 'Vous adorez tous les deux $name';
  }

  @override
  String get planning_pickListBothLiked => 'Vous avez tous les deux aimé ceci';

  @override
  String get planning_pickListAlreadyOnList => 'C\'est déjà dans la liste.';

  @override
  String planning_pickListAddedToIdeas(String title) {
    return '$title ajouté à tes idées';
  }

  @override
  String planning_pickListRemoved(String item) {
    return '$item retiré';
  }

  @override
  String planning_pickListAddedBy(String name) {
    return 'Ajouté par $name';
  }

  @override
  String get planning_pickListAddedByYou => 'Ajouté par toi';

  @override
  String get planning_pickListPartnerChanged => 'Ton partenaire vient de modifier ceci. Voici sa version.';

  @override
  String get planning_pickListLovedPrivate => 'Aimé, visible uniquement par toi';

  @override
  String get planning_pickListLikedPrivate => 'Aimé, visible uniquement par toi';

  @override
  String planning_pickListLoveName(String name) {
    return 'Mettre un cœur à $name';
  }

  @override
  String planning_pickListLikeIdea(String idea) {
    return 'Aimer $idea';
  }

  @override
  String get planning_pickListNew => 'Nouveau';

  @override
  String get planning_pickListDefaultTitleNames => 'Prénoms que nous aimons';

  @override
  String get planning_pickListDefaultTitleIdeas => 'Idées';

  @override
  String get planning_pickListLoadingList => 'Chargement de la liste';

  @override
  String get planning_pickListAddNameLabel => 'Ajouter un prénom';

  @override
  String get planning_pickListAddIdeaLabel => 'Ajouter une idée';

  @override
  String get planning_pickListAddNameTooltip => 'Ajouter le prénom';

  @override
  String get planning_pickListAddIdeaTooltip => 'Ajouter l\'idée';

  @override
  String get planning_pickListTemplateNoteNames => 'Les cœurs s\'ajoutent dans chaque plan, pas dans le modèle.';

  @override
  String get planning_pickListTemplateNoteIdeas => 'Les coups de cœur s\'ajoutent dans chaque plan, pas dans le modèle.';

  @override
  String get planning_pickListPrivacyNames => 'Tes cœurs sont privés. Un prénom n\'apparaît ici comme aimé que si vous lui mettez tous les deux un cœur.';

  @override
  String get planning_pickListPrivacyIdeas => 'Tes coups de cœur sont privés. Une idée n\'apparaît comme aimée que si vous l\'aimez tous les deux.';

  @override
  String get planning_pickListOnlyMyHearts => 'Seulement mes cœurs';

  @override
  String get planning_pickListOnlyMyLikes => 'Seulement mes coups de cœur';

  @override
  String get planning_pickListSearchNames => 'Rechercher des prénoms';

  @override
  String get planning_pickListSearchIdeas => 'Rechercher des idées';

  @override
  String planning_pickListSearchCountNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prénoms',
      one: '$count prénom',
    );
    return '$_temp0';
  }

  @override
  String planning_pickListSearchCountIdeas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count idées',
      one: '$count idée',
    );
    return '$_temp0';
  }

  @override
  String get planning_pickListWriteSomething => 'Écris quelque chose';

  @override
  String get planning_pickListSheetNameTitle => 'Prénom';

  @override
  String get planning_pickListSheetIdea => 'Idée';

  @override
  String get planning_pickListSheetNote => 'Note';

  @override
  String get planning_pickListSheetNoteHintNames => 'Ce que cela signifie, qui il honore…';

  @override
  String get planning_pickListSheetNoteHintIdeas => 'Tout ce qui est à retenir';

  @override
  String get planning_pickListSheetLink => 'Lien (facultatif)';

  @override
  String get planning_pickListSheetLinkHint => 'instagram.com/p/…';

  @override
  String get planning_pickListSheetDelete => 'Supprimer';

  @override
  String get planning_pickListSheetPlanDate => 'Planifier cette soirée';

  @override
  String get planning_pickListNoteOpensHearts => 'Ouvre le fonctionnement des cœurs';

  @override
  String get planning_noteWritePlaceholder => 'Écris quelque chose…';

  @override
  String get planning_noteTooLong => 'Ce texte est trop long pour être enregistré. Sépare-le en deux blocs.';

  @override
  String get planning_noteFormattingRemoved => 'Une partie de la mise en forme n\'est pas prise en charge ici et a été retirée.';

  @override
  String get planning_noteCopied => 'Ton texte est copié.';

  @override
  String get planning_tripCoverNone => 'Pas encore de photo de couverture. Utilise l\'appareil photo pour en ajouter une.';

  @override
  String get planning_tripCoverOne => 'Photo de couverture. Touche deux fois pour l\'ouvrir.';

  @override
  String planning_tripCoverMany(int index, int total) {
    return 'Photo de couverture $index sur $total. Fais glisser pour en voir d\'autres. Touche deux fois pour l\'ouvrir.';
  }

  @override
  String get planning_tripCoverSeeOnMap => 'Voir sur la carte';

  @override
  String get planning_tripCoverEdit => 'Modifier la couverture';

  @override
  String get planning_tripCoverAddPhotos => 'Ajouter des photos';

  @override
  String get planning_tripCoverAddFromLink => 'Ajouter depuis un lien';

  @override
  String get planning_tripCoverRemove => 'Retirer cette photo';

  @override
  String get planning_wishlistGiveTitle => 'Marquer comme offert ?';

  @override
  String planning_wishlistGiveMessage(String partner) {
    return '$partner le verra comme reçu.';
  }

  @override
  String get planning_wishlistGiveConfirm => 'Marquer comme offert';

  @override
  String get planning_wishlistRemoveWishTitle => 'Retirer ce souhait ?';

  @override
  String planning_wishlistRemoveWishMessage(String wish) {
    return '« $wish » sera retiré de la liste.';
  }

  @override
  String get planning_wishlistRemove => 'Retirer';

  @override
  String get planning_wishlistRemoveIdeaTitle => 'Retirer cette idée ?';

  @override
  String planning_wishlistRemoveIdeaMessage(String idea) {
    return '« $idea » sera retirée de tes idées.';
  }

  @override
  String get planning_wishlistYourPartner => 'Ton partenaire';

  @override
  String get planning_wishlistTitle => 'Liste de souhaits';

  @override
  String get planning_wishlistTemplateNote => 'Les souhaits s\'ajoutent dans chaque plan, pas dans le modèle.';

  @override
  String get planning_wishlistOptions => 'Options du souhait';

  @override
  String get planning_wishlistEdit => 'Modifier';

  @override
  String get planning_wishlistNotYet => 'Pas encore';

  @override
  String planning_wishlistNoticeGot(String who, String wish) {
    return '$who s\'est offert « $wish » : pas besoin de l\'acheter.';
  }

  @override
  String planning_wishlistNoticeRemoved(String who, String wish) {
    return '$who a retiré « $wish » : il est dans tes Idées pour $who.';
  }

  @override
  String get planning_wishlistSectionOurs => 'À nous — à trier';

  @override
  String get planning_wishlistGotIt => 'Obtenu';

  @override
  String get planning_wishlistGiven => 'Offert';

  @override
  String get planning_wishlistWeGotIt => 'On l\'a eu';

  @override
  String get planning_wishlistMoveToMine => 'Déplacer vers mes souhaits';

  @override
  String planning_wishlistMoveToPartner(String partner) {
    return 'Déplacer vers les souhaits de $partner';
  }

  @override
  String get planning_wishlistSectionMine => 'Mes souhaits';

  @override
  String get planning_wishlistReceived => 'Reçu';

  @override
  String get planning_wishlistIGotIt => 'Je l\'ai eu';

  @override
  String get planning_wishlistAddWish => 'Ajouter un souhait';

  @override
  String planning_wishlistSectionPartner(String partner) {
    return 'Souhaits de $partner';
  }

  @override
  String planning_wishlistPartnerGotThis(String partner) {
    return '$partner l\'a eu';
  }

  @override
  String get planning_wishlistYouGave => 'Tu l\'as offert';

  @override
  String get planning_wishlistGivenByPartner => 'Offert';

  @override
  String get planning_wishlistYoureGetting => 'Tu l\'offres';

  @override
  String get planning_wishlistIllGet => 'Je l\'offre';

  @override
  String get planning_wishlistGiftOptions => 'Options du cadeau';

  @override
  String get planning_wishlistNotGetting => 'Finalement non';

  @override
  String planning_wishlistIdeasTitle(String partner) {
    return 'Idées pour $partner';
  }

  @override
  String get planning_wishlistIdeasPrivate => 'Personne d\'autre que toi ne peut voir ceci.';

  @override
  String get planning_wishlistIdeaOptions => 'Options de l\'idée';

  @override
  String get planning_wishlistAddIdea => 'Ajouter une idée';

  @override
  String planning_wishlistGiftsTotal(String partner, String amount) {
    return 'Tes cadeaux pour $partner : $amount';
  }

  @override
  String get planning_wishlistDismiss => 'Fermer';

  @override
  String get planning_wishlistMostWanted => 'Le plus souhaité';

  @override
  String get planning_wishEditorAddWish => 'Ajouter un souhait';

  @override
  String get planning_wishEditorEditWish => 'Modifier le souhait';

  @override
  String get planning_wishEditorChanged => 'Ce souhait vient de changer. Voici la dernière version.';

  @override
  String planning_wishEditorAddIdea(String partner) {
    return 'Ajouter une idée pour $partner';
  }

  @override
  String get planning_wishEditorEditIdea => 'Modifier l\'idée';

  @override
  String get planning_wishEditorNameError => 'Donne un nom au souhait';

  @override
  String get planning_wishEditorPriceError => 'Saisis un prix, comme 12,50';

  @override
  String get planning_wishEditorSave => 'Enregistrer';

  @override
  String get planning_wishEditorName => 'Nom';

  @override
  String get planning_wishEditorNameHint => 'Un casque, un week-end en amoureux…';

  @override
  String get planning_wishEditorLink => 'Lien (facultatif)';

  @override
  String get planning_wishEditorLinkHint => 'boutique.example/article';

  @override
  String get planning_wishEditorPrice => 'Prix (facultatif)';

  @override
  String get planning_wishEditorNotes => 'Taille, couleur ou notes';

  @override
  String get planning_wishEditorNotesHint => 'Taille M, en bleu';

  @override
  String get planning_wishEditorMostWanted => 'Le plus souhaité';

  @override
  String get planning_photoVideoUnreadable => 'Cette vidéo n\'a pas pu être lue. Essaie-en une autre.';

  @override
  String get planning_photoVideoTooBig => 'Cette vidéo est trop lourde. Essaie-en une plus courte.';

  @override
  String get planning_photoVideoTooLong => 'Les vidéos peuvent durer jusqu\'à 3 minutes. Raccourcis-la un peu.';

  @override
  String get planning_photoVideoTypeUnsupported => 'Ce type de vidéo ne peut pas être utilisé. Essaie-en un autre.';

  @override
  String get planning_photoVideoUnusable => 'Cette vidéo n\'a pas pu être utilisée. Essaie-en une autre.';

  @override
  String get planning_photoRejectedOne => 'Une photo n\'a pas pu être utilisée. Essaie JPEG ou PNG.';

  @override
  String planning_photoRejectedMany(int count) {
    return '$count photos n\'ont pas pu être utilisées. Essaie JPEG ou PNG.';
  }

  @override
  String get planning_photoLinkTitle => 'Ajouter depuis un lien';

  @override
  String get planning_photoLinkLabel => 'Adresse web';

  @override
  String get planning_photoLinkHint => 'Une épingle Pinterest, une page ou une image';

  @override
  String get planning_photoRemoveVideoTitle => 'Retirer cette vidéo ?';

  @override
  String get planning_photoRemovePhotoTitle => 'Retirer cette photo ?';

  @override
  String get planning_photoRemoveMessage => 'Elle est retirée pour vous deux.';

  @override
  String get planning_photoRemoveConfirm => 'Retirer';

  @override
  String get planning_photoBlockTitle => 'Photos';

  @override
  String planning_photoSemMany(String media) {
    return '$media. Fais glisser pour parcourir. Touche deux fois pour ouvrir.';
  }

  @override
  String planning_photoSemOne(String media) {
    return '$media. Touche deux fois pour ouvrir.';
  }

  @override
  String planning_photoAddingProgress(int n, int total) {
    return 'Ajout de $n sur $total';
  }

  @override
  String get planning_photoAddingVideo => 'Ajout de la vidéo…';

  @override
  String get planning_photoGettingPicture => 'Récupération de l\'image…';

  @override
  String get planning_photoAddPhotos => 'Ajouter des photos';

  @override
  String get planning_photoAddVideo => 'Ajouter une vidéo';

  @override
  String planning_photoViewerCount(int current, int total) {
    return '$current sur $total';
  }

  @override
  String get planning_photoRemoveVideoTip => 'Retirer la vidéo';

  @override
  String get planning_photoRemovePhotoTip => 'Retirer la photo';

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
      other: '$count vidéos',
      one: '$count vidéo',
    );
    return '$_temp0';
  }

  @override
  String planning_photoCountBoth(String photos, String videos) {
    return '$photos et $videos';
  }

  @override
  String get planning_photoLinkLimit => 'Ce bloc contient jusqu\'à 10 photos. Retire-en une pour en ajouter une autre.';

  @override
  String get planning_photoLinkRateLimited => 'Trop de liens d\'un coup. Réessaie dans une minute.';

  @override
  String get planning_photoLinkTooBig => 'Cette image est trop lourde. Essaie-en une plus petite.';

  @override
  String get planning_photoLinkBlockRemoved => 'Ce bloc photo a été retiré.';

  @override
  String get planning_photoLinkStillWorking => 'Récupération en cours. Elle apparaîtra ici si ça marche.';

  @override
  String get planning_photoLinkNoImage => 'Aucune image trouvée à ce lien. Essaie l\'adresse de l\'image elle-même.';

  @override
  String get planning_photoLinkFailed => 'Impossible d\'ajouter cette photo pour le moment. Réessaie dans un instant.';

  @override
  String get planning_dateIdeaSection_outdoors => 'Plein air et nature';

  @override
  String get planning_dateIdeaSection_active => 'Actif et sportif';

  @override
  String get planning_dateIdeaSection_games => 'Jeux et amusement';

  @override
  String get planning_dateIdeaSection_home => 'Cocooning à la maison';

  @override
  String get planning_dateIdeaSection_creative => 'Créatif';

  @override
  String get planning_dateIdeaSection_food => 'Cuisine et boissons';

  @override
  String get planning_dateIdeaSection_culture => 'Culture et apprentissage';

  @override
  String get planning_dateIdeaSection_relax => 'Détente et bien-être';

  @override
  String get planning_dateIdeaSection_adventure => 'Aventures et sorties';

  @override
  String get planning_dateIdeaFilter_free => 'Gratuit';

  @override
  String get planning_dateIdeaFilter_atHome => 'À la maison';

  @override
  String get planning_dateIdeaFilter_daytime => 'En journée';

  @override
  String get planning_dateIdeaFilter_evening => 'En soirée';

  @override
  String get planning_dateIdeaFilter_rainyDay => 'Jour de pluie';

  @override
  String get planning_recentLoadingMore => 'Chargement de la suite';

  @override
  String get planning_shopNew => 'Nouveau';

  @override
  String get planning_shopLoadingList => 'Chargement de la liste';

  @override
  String get planning_shopTitleFallback => 'Liste de courses';

  @override
  String get planning_shopAllTicked => 'Tout est coché.';

  @override
  String get planning_shopAddItem => 'Ajouter un élément';

  @override
  String get planning_shopAddItemHint => 'Lait';

  @override
  String planning_shopEstimatedTotal(String amount) {
    return 'Total estimé $amount';
  }

  @override
  String get planning_shopDone => 'Courses terminées';

  @override
  String get planning_shopNothingLogged => 'Rien n\'a été enregistré. Réessaie.';

  @override
  String planning_shopLogged(String amount, String plan) {
    return '$amount enregistrés dans $plan';
  }

  @override
  String get planning_shopThisPlan => 'ce plan';

  @override
  String get planning_shopOffline => 'Tu es hors connexion. Les courses restent ouvertes jusqu\'à ton retour.';
}
