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
