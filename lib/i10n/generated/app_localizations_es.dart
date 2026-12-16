// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Nano Embryo';

  @override
  String get appDescription => 'Tu aplicación innovadora';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonLogin => 'Iniciar sesión';

  @override
  String get commonLogout => 'Cerrar sesión';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonAccept => 'Aceptar';

  @override
  String get commonReject => 'Rechazar';

  @override
  String get introGetStarted => 'Empezar';

  @override
  String get actionsBlock => 'Bloquear usuario';

  @override
  String get actionsReport => 'Denunciar usuario';

  @override
  String get actionsSend => 'Enviar al chat';

  @override
  String get actionsShare => 'Compartir';

  @override
  String get actionsCopy => 'Copiar enlace';

  @override
  String get appInfoVersion => 'Versión';

  @override
  String get appInfoSupportEmail => 'Correo de soporte';

  @override
  String get appInfoAbout => 'Amor, citas y tú, en un solo lugar tranquilo.';

  @override
  String get appInfoVersionCopied => 'Versión copiada';

  @override
  String get appInfoCopyVersionHint => 'La copia, para enviarla en un mensaje a soporte';

  @override
  String get appInfoWhy => 'Por qué Attune';

  @override
  String get appInfoWhySubtitle => 'Qué estamos construyendo y por qué';

  @override
  String get appInfoWebsite => 'Sitio web';

  @override
  String get appInfoLicences => 'Licencias de código abierto';

  @override
  String get appInfoLicencesSubtitle => 'El software con el que se construye Attune';

  @override
  String introTitle(String appName) {
    return 'Te damos la bienvenida a $appName';
  }

  @override
  String get introFeature1Title => 'Mira tu progreso';

  @override
  String get introFeature1Description => 'Sigue tus hitos de desarrollo con análisis e información detallados';

  @override
  String get introFeature2Title => 'Explora plantillas';

  @override
  String get introFeature2Description => 'Descubre componentes y pantallas prediseñados para desarrollar con rapidez';

  @override
  String get introFeature3Title => 'Empieza rápido';

  @override
  String get introFeature3Description => 'Pon en marcha tu proyecto sin configuración y con buenas prácticas';

  @override
  String get appleSignIn => 'Iniciar sesión con Apple';

  @override
  String get googleSignIn => 'Iniciar sesión con Google';

  @override
  String get appleRegister => 'Continuar con Apple';

  @override
  String get googleRegister => 'Continuar con Google';

  @override
  String get emailAndPassword => 'Introduce tu correo y contraseña';

  @override
  String get signInTitle => 'Iniciar sesión';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get legalConsentPart1 => 'Lee con atención los ';

  @override
  String get legalConsentPart2 => 'términos y condiciones';

  @override
  String legalConsentPart3(String appName) {
    return ' y los demás documentos legales que regulan tu uso de $appName.';
  }

  @override
  String get emailTitle => 'Correo electrónico';

  @override
  String get passwordTitle => 'Contraseña';

  @override
  String get loginEmailLabel => 'Dirección de correo electrónico';

  @override
  String get loginEmailHint => 'Introduce tu correo electrónico';

  @override
  String get loginPasswordLabel => 'Contraseña';

  @override
  String get loginPasswordHint => 'Introduce tu contraseña';

  @override
  String get loginForgotPasswordPart1 => '¿Olvidaste tu contraseña? ';

  @override
  String get loginForgotPasswordPart2 => 'Toca aquí';

  @override
  String get loginForgotPasswordPart3 => ' para restablecerla.';

  @override
  String get commonConfirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get commonConfirmPasswordHint => 'Confirma tu contraseña';

  @override
  String get commonPasswordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get commonPasswordConfirmRequired => 'Confirma tu contraseña';

  @override
  String commonFieldIsValid(String field) {
    return '$field es válido';
  }

  @override
  String get commonPleaseWait => 'Espera a que termine la operación en curso';

  @override
  String get commonUnexpectedError => 'Ocurrió un error inesperado. Inténtalo de nuevo.';

  @override
  String get commonSomethingWentWrong => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get commonEnterEmailAndRetry => 'Introduce tu correo electrónico e inténtalo de nuevo';

  @override
  String get commonLearnMore => 'Más información';

  @override
  String get authSignUpVerificationSent => 'Enviamos un correo de verificación. Revisa tu bandeja de entrada.';

  @override
  String authSignUpFailed(String error) {
    return 'No se pudo completar el registro: $error';
  }

  @override
  String get authForgotPasswordTitle => '¿Olvidaste tu contraseña?';

  @override
  String get authForgotPasswordSubtitle => 'Introduce tu correo y te enviaremos un enlace para restablecer tu contraseña.';

  @override
  String get authSendResetLink => 'Enviar enlace de restablecimiento';

  @override
  String get authBackToSignIn => 'Volver a iniciar sesión';

  @override
  String get authUsernameScreenTitle => 'Elige tu nombre de usuario';

  @override
  String get authUsernameScreenSubtitle => 'Así te verán los demás. Puedes cambiarlo más adelante.';

  @override
  String get authUsernameLabel => 'Nombre de usuario';

  @override
  String get authUsernameHint => 'Introduce un nombre de usuario';

  @override
  String authUsernameMinLength(int min) {
    return 'El nombre de usuario debe tener al menos $min caracteres';
  }

  @override
  String authUsernameMaxLength(int max) {
    return 'El nombre de usuario debe tener como máximo $max caracteres';
  }

  @override
  String get authUsernameFormatError => 'Solo se permiten letras, números y guiones bajos';

  @override
  String get authUsernameTaken => 'Este nombre de usuario ya está en uso';

  @override
  String get authUsernameCheckError => 'No se pudo comprobar si el nombre de usuario está disponible. Inténtalo de nuevo.';

  @override
  String get authUsernameSaveError => 'No se pudo guardar tu nombre de usuario. Inténtalo de nuevo.';

  @override
  String get authUsernameSavedSuccess => 'Nombre de usuario guardado';

  @override
  String get authUpdatePasswordTitle => 'Crear contraseña nueva';

  @override
  String get authUpdatePasswordButton => 'Actualizar contraseña';

  @override
  String get authUpdatePasswordSuccess => 'Contraseña actualizada. Inicia sesión de nuevo.';

  @override
  String get authPasswordResetSentTitle => 'Revisa tu correo';

  @override
  String get authPasswordResetSentBody => 'Enviamos un enlace para restablecer la contraseña a';

  @override
  String get authPasswordResetSentNote => 'Toca el enlace del correo para crear una contraseña nueva. El enlace caduca en 1 hora.';

  @override
  String get authGuestHello => '¡Hola!';

  @override
  String authGuestOverview(String appName) {
    return 'Estás explorando $appName como invitado. Inicia sesión con tu número de teléfono para empezar tu espacio compartido con tu pareja; solo toma unos segundos.';
  }

  @override
  String authIntroTitle(String appName) {
    return 'Te damos la bienvenida a\n$appName';
  }

  @override
  String get authIntroSubtitle => 'Te damos la bienvenida a la plataforma que creamos para ti. Disfruta y diviértete: lo mejor te está esperando.';

  @override
  String get authReadLegalities => 'Leer los aspectos legales';

  @override
  String get authPasswordRequired => 'Introduce tu contraseña';

  @override
  String get authCreatingAccount => 'Creando la cuenta...';

  @override
  String get authAccountCreatedSuccess => 'Cuenta creada';

  @override
  String get authCheckEmailToConfirm => 'Revisa tu correo para confirmar tu cuenta';

  @override
  String get authSigningInWithGoogle => 'Iniciando sesión con Google...';

  @override
  String authGoogleSignInFailed(String error) {
    return 'No se pudo iniciar sesión con Google: $error';
  }

  @override
  String get authAuthenticatingWithApple => 'Autenticando con Apple...';

  @override
  String authAppleSignInFailed(String error) {
    return 'No se pudo iniciar sesión con Apple: $error';
  }

  @override
  String get authSendingResetEmail => 'Enviando el correo de restablecimiento...';

  @override
  String get authResetEmailSent => 'Correo de restablecimiento enviado. Revisa tu bandeja de entrada.';

  @override
  String authPasswordResetFailed(String error) {
    return 'No se pudo restablecer la contraseña: $error';
  }

  @override
  String get authVerifyEmailTitle => 'Revisa tu correo';

  @override
  String get authVerifyEmailSubtitle => 'Enviamos un enlace de confirmación a';

  @override
  String get authVerifyEmailNote => 'Toca el enlace del correo para verificar tu cuenta y continuar.';

  @override
  String get authConfirmationResent => 'Correo de confirmación reenviado. Revisa tu bandeja de entrada.';

  @override
  String get authResendFailed => 'No se pudo reenviar el correo. Inténtalo de nuevo.';

  @override
  String get authResendEmailButton => 'Reenviar correo de confirmación';

  @override
  String authResendEmailCooldown(int seconds) {
    return 'Reenviar correo ($seconds s)';
  }

  @override
  String get currencySelectorPlaceholder => 'Selecciona una moneda';

  @override
  String get currencySelectorNoSelected => 'Ninguna moneda seleccionada';

  @override
  String get currencySelectorTitle => 'Seleccionar moneda';

  @override
  String get currencySelectorSearchHint => 'Busca por moneda, código o bandera...';

  @override
  String get currencySelectorNoResults => 'No se encontraron monedas';

  @override
  String get discoverScreenTitle => 'Descubrir';

  @override
  String get discoverSearchHint => 'Buscar...';

  @override
  String get discoverAllShopsRegion => 'Todas las tiendas de tu región';

  @override
  String get discoverAllFreelancers => 'Todos los profesionales independientes cerca de ti';

  @override
  String get discoverMarketplaceTitle => 'Mercado';

  @override
  String get discoverMarketplaceSubtitle => 'Compra productos de belleza y paga al recibirlos';

  @override
  String get discoverBrowseProducts => 'Ver productos';

  @override
  String get discoverMyOrders => 'Mis pedidos';

  @override
  String get discoverCartTooltip => 'Carrito';

  @override
  String get homeScheduleTabLabel => 'Agenda';

  @override
  String get homeDashboardTabLabel => 'Panel';

  @override
  String get homeMapTabLabel => 'Mapa';

  @override
  String get validationRequired => 'Este campo es obligatorio';

  @override
  String get validationEmailInvalid => 'Introduce una dirección de correo válida';

  @override
  String validationPasswordLength(int minLength) {
    return 'La contraseña debe tener al menos $minLength caracteres';
  }

  @override
  String get validationPasswordUppercase => 'La contraseña debe incluir al menos una letra mayúscula';

  @override
  String get loggingInIndicatorText => 'Iniciando sesión...';

  @override
  String get loginSuccessful => 'Sesión iniciada\nTe damos la bienvenida de nuevo';

  @override
  String get errorLoginFailed => 'No se pudo iniciar sesión. Revisa tus datos';

  @override
  String get errorNetwork => 'Error de red. Revisa tu conexión';

  @override
  String get homeTitle => 'Inicio';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get chatTitle => 'Chat';

  @override
  String get editProfileNameFieldTitle => 'Nombre';

  @override
  String get editProfileNameFieldLabel => 'Nombre completo';

  @override
  String get editProfileUserFieldNameTitle => 'Nombre de usuario';

  @override
  String get editProfileUsernameFieldLabel => '@usuario';

  @override
  String get editProfileBioFieldTitle => 'Biografía';

  @override
  String get editProfileBioFieldLabel => 'Cuéntanos sobre ti';

  @override
  String get editProfileScreenTitle => 'Editar perfil';

  @override
  String get editProfileSettingTitle => 'Ajustes de la cuenta';

  @override
  String get editProfileSettingSubtitle => 'Gestiona tu cuenta';

  @override
  String get editProfileScreenEditShopTitle => 'Editar tienda';

  @override
  String get editProfileScreenEditShopSubtitle => 'Cambia la información de tu tienda';

  @override
  String get languageScreenSubtitle => 'Elige el idioma que prefieras para la interfaz de la app.\nEsto no cambiará los ajustes de tu dispositivo.';

  @override
  String get languageScreeUseDeviceLang => 'Usar el idioma del dispositivo.';

  @override
  String get languageScreeUseDeviceLangNote => 'Se restablecerá para coincidir con el idioma del sistema de tu dispositivo.';

  @override
  String get settingsScreenTitle => 'Ajustes';

  @override
  String get accountSectionTitle => 'Cuenta';

  @override
  String get profileItemTitle => 'Perfil';

  @override
  String get profileItemSubtitle => 'Gestiona tus datos personales';

  @override
  String get locationItemTitle => 'Cambiar ubicación';

  @override
  String get locationItemSubtitle => 'Cambia tu ciudad actual';

  @override
  String get saveItemTitle => 'Contenido guardado';

  @override
  String get saveItemSubtitle => 'El contenido que has guardado';

  @override
  String get notificationsItemTitle => 'Notificaciones';

  @override
  String get notificationsItemSubtitle => 'Chat, pendientes y recordatorios de metas';

  @override
  String get mutedItemTitle => 'Cuentas silenciadas';

  @override
  String get mutedItemSubtitle => 'Cuentas anónimas de Opiniones que has silenciado';

  @override
  String get qrCodeItemTitle => 'Compartir código QR';

  @override
  String get qrCodeItemSubtitle => 'Comparte el código QR de tu cuenta';

  @override
  String get shareProfileItemTitle => 'Compartir perfil';

  @override
  String get shareProfileItemSubtitle => 'Comparte tu perfil con tus amigos';

  @override
  String get appSettingsSectionTitle => 'Ajustes de la app';

  @override
  String get appSettingsSectionSubtitle => 'Personaliza tu experiencia';

  @override
  String get themeItemTitle => 'Tema';

  @override
  String get themeItemSubtitle => 'Claro, oscuro o del sistema';

  @override
  String get languageItemTitle => 'Idioma';

  @override
  String get languageItemSubtitle => 'Cambia el idioma de la app';

  @override
  String get biometricItemTitle => 'Inicio de sesión biométrico';

  @override
  String get biometricItemSubtitle => 'Usa Face ID o Touch ID';

  @override
  String get supportSectionTitle => 'Soporte';

  @override
  String get guideItemTitle => 'Guía del usuario';

  @override
  String get guideItemSubtitle => 'Documentación y tutoriales';

  @override
  String get helpItemTitle => 'Ayuda';

  @override
  String get helpItemSubtitle => 'Respuestas y cómo contactarnos';

  @override
  String get feedbackItemTitle => 'Enviar comentarios';

  @override
  String get feedbackItemSubtitle => 'Comparte lo que piensas';

  @override
  String get rateItemTitle => 'Valorar la app';

  @override
  String get rateItemSubtitle => 'Deja una reseña';

  @override
  String appInfoItemTitle(String appName) {
    return 'Acerca de $appName';
  }

  @override
  String get appInfoItemSubtitle => 'Versión, enlaces y licencias';

  @override
  String get legalSectionTitle => 'Legal';

  @override
  String get termsItemTitle => 'Términos, privacidad y políticas';

  @override
  String get termsItemSubtitle => 'Lee nuestros términos';

  @override
  String get licensesItemTitle => 'Licencias de código abierto';

  @override
  String get licensesItemSubtitle => 'Bibliotecas y licencias de terceros';

  @override
  String get accountActionsSectionTitle => 'Acciones de la cuenta';

  @override
  String get deactivateItemTitle => 'Desactivar';

  @override
  String get deactivateItemSubtitle => 'Desactiva tu cuenta';

  @override
  String get deleteItemTitle => 'Eliminar cuenta';

  @override
  String get deleteItemSubtitle => 'Elimina tu cuenta de forma permanente';

  @override
  String get logoutItemTitle => 'Cerrar sesión';

  @override
  String get logoutItemSubtitle => 'Cierra la sesión de tu cuenta';

  @override
  String get logoutFailed => 'No pudimos cerrar tu sesión. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get loadingDefaultMessage => 'Cargando...';

  @override
  String get emptyStateNoDataTitle => 'Aún no hay nada aquí';

  @override
  String get emptyStateNoDataSubtitle => 'Cuando haya algo que mostrar, aparecerá aquí.';

  @override
  String get emptyStateNoResultsTitle => 'Sin coincidencias';

  @override
  String get emptyStateNoResultsSubtitle => 'Prueba con otra palabra o con otro filtro.';

  @override
  String get emptyStateNoInternetTitle => 'Sin conexión';

  @override
  String get emptyStateNoInternetSubtitle => 'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get emptyStateNoMessagesTitle => 'Aún no hay mensajes';

  @override
  String get emptyStateNoMessagesSubtitle => 'Saluda para empezar la conversación.';

  @override
  String get emptyStateRefresh => 'Actualizar';

  @override
  String get emptyStateClearFilters => 'Quitar filtros';

  @override
  String get emptyStateRetry => 'Intentar de nuevo';

  @override
  String get emptyStateStartChat => 'Saludar';

  @override
  String get errorNetworkTitle => 'Error de conexión';

  @override
  String get errorNetworkSubtitle => 'No se pudo conectar con el servidor. Revisa tu conexión a internet.';

  @override
  String get errorServerTitle => 'Error del servidor';

  @override
  String get errorServerSubtitle => 'Algo salió mal de nuestro lado. Inténtalo de nuevo más tarde.';

  @override
  String get errorClientTitle => 'Error de solicitud';

  @override
  String get errorClientSubtitle => 'Hubo un problema con tu solicitud. Revísala e inténtalo de nuevo.';

  @override
  String get errorParsingTitle => 'Error de datos';

  @override
  String errorParsingSubtitle(String dataType) {
    return 'No se pudo procesar $dataType. Puede ser un problema temporal.';
  }

  @override
  String get errorPermissionTitle => 'Acceso denegado';

  @override
  String errorPermissionSubtitle(String dataType) {
    return 'No tienes permiso para acceder a este elemento ($dataType).';
  }

  @override
  String get errorGenericTitle => 'Algo salió mal';

  @override
  String errorGenericSubtitle(String dataType) {
    return 'Ocurrió un error inesperado al cargar $dataType. Inténtalo de nuevo.';
  }

  @override
  String get errorRetry => 'Intentar de nuevo';

  @override
  String get errorCheckSettings => 'Revisar ajustes';

  @override
  String get errorReport => 'Informar del problema';

  @override
  String get errorGoBack => 'Volver';

  @override
  String get errorRefresh => 'Actualizar';

  @override
  String get errorRequestAccess => 'Solicitar acceso';

  @override
  String get errorContactSupport => 'Contactar con soporte';

  @override
  String get privacyPolicyTitle => 'Política de privacidad';

  @override
  String privacyPolicyContent(String appName) {
    return 'Esta Política de privacidad explica cómo Bars Opus, Ltd. («nosotros» y «nuestro») recopila, usa y protege tu información cuando usas $appName.\n\nRecopilamos la información que nos proporcionas directamente, por ejemplo, cuando creas una cuenta, completas tu perfil o contactas con soporte. También recopilamos automáticamente cierta información sobre tu dispositivo y sobre cómo usas $appName. Usamos cookies y tecnologías de seguimiento similares para registrar la actividad y conservar cierta información.\n\nUsamos la información que recopilamos para ofrecer, mantener y mejorar $appName. Podemos compartir tu información con proveedores de servicios externos que realizan servicios en nuestro nombre. Podemos divulgar tu información si la ley lo exige o para proteger nuestros derechos y nuestra seguridad.\n\nTienes derecho a acceder a tu información personal, corregirla o eliminarla. Aplicamos medidas técnicas y organizativas adecuadas para proteger tu información. Podemos actualizar esta Política de privacidad de vez en cuando. Te avisaremos de cualquier cambio.';
  }

  @override
  String privacyPolicyFooter(String appName, DateTime currentDate) {
    final intl.DateFormat currentDateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String currentDateString = currentDateDateFormat.format(currentDate);

    return 'Política de privacidad de $appName - Última actualización: $currentDateString';
  }

  @override
  String get termsTitle => 'Términos del servicio';

  @override
  String get childSafetyTitle => 'Estándares de seguridad infantil';

  @override
  String termsContent(String appName, String supportEmail) {
    return 'Estos Términos del servicio («Términos») regulan tu acceso a $appName y su uso. Al acceder a $appName o usarlo, aceptas quedar obligado por estos Términos.\n\nDebes tener al menos 13 años para usar $appName. Eres responsable de proteger las credenciales de tu cuenta y de toda la actividad realizada con ella. No puedes usar $appName con fines ilegales o no autorizados.\n\nNos reservamos el derecho de modificar, suspender o interrumpir $appName en cualquier momento. Todo el contenido incluido en $appName es propiedad de Bars Opus, Ltd. o de sus licenciantes.\n\nPodemos cancelar o suspender tu acceso a $appName de inmediato si incumples estos Términos. Estos Términos se rigen e interpretan de acuerdo con las leyes de Inglaterra y Gales.\n\nSi tienes cualquier pregunta sobre estos Términos, escríbenos a $supportEmail.';
  }

  @override
  String get dashboardTitle => 'Panel';

  @override
  String get dashboardSubtitle => 'Gestiona con eficacia la actividad de tu tienda';

  @override
  String get dashboardSectionTitle => 'Panel';

  @override
  String get dashboardSectionSubtitle => 'Resumen del rendimiento de tu tienda y sus métricas clave';

  @override
  String get dashboardPayoutTitle => 'Solicitar un pago';

  @override
  String get dashboardPayoutContent => 'Los propietarios de tiendas pueden solicitar pagos semanales. Ve a la sección Ganancias, revisa tu saldo y envía una solicitud de pago. Los fondos suelen procesarse en un plazo de 3 a 5 días hábiles.';

  @override
  String get dashboardAnalyticsTitle => 'Panel de analíticas';

  @override
  String get dashboardAnalyticsContent => 'Sigue el rendimiento de tu tienda con analíticas en tiempo real. Consulta las tendencias de ventas, la interacción de los clientes y el inventario con gráficos e informes interactivos.';

  @override
  String get dashboardScreenshotTitle => 'Resumen del panel';

  @override
  String get dashboardScreenshotContent => 'El panel principal ofrece una visión completa de las métricas clave de tu tienda, de la actividad reciente y de un acceso rápido a las funciones esenciales.';

  @override
  String get categoryFeatures => 'Funciones';

  @override
  String get categoryDashboard => 'Panel';

  @override
  String get faqDashboard1Question => '¿Cuándo puedo solicitar un pago?';

  @override
  String get faqDashboard1Answer => 'Puedes solicitar tu pago una vez por semana, cada sábado. El cierre semanal es el viernes a las 23:59. Los pagos se procesan en un plazo de 3 a 5 días hábiles.';

  @override
  String get faqDashboard2Question => '¿Dónde solicito mi pago?';

  @override
  String get faqDashboard2Answer => 'Ve a tu panel y toca la sección «Ganancias». Allí verás tu saldo actual y un botón «Solicitar un pago». Sigue los pasos para completar tu solicitud.';

  @override
  String get profileScreenCantChatWithYourself => 'No puedes chatear contigo mismo';

  @override
  String get profileScreenStartingConversation => 'Iniciando la conversación...';

  @override
  String get profileScreenNoActiveSession => 'No hay ninguna sesión activa. Inicia sesión de nuevo.';

  @override
  String get profileScreenSignInToChatMessage => 'Tienes que iniciar sesión para enviar un mensaje';

  @override
  String get profileScreenFollowFeatureComingSoon => 'La función de seguir llegará pronto';

  @override
  String get profileScreenEnterBioPlaceholder => 'Escribe una biografía para que la gente te conozca';

  @override
  String get profileScreenNoBioYet => 'Aún no hay biografía';

  @override
  String get profileScreenErrorLoadingProfileBody => 'No se pudo cargar el perfil. Revisa tu conexión a internet e inténtalo de nuevo.';

  @override
  String get profileScreenLoadingNotifications => 'Cargando...';

  @override
  String get profileHeaderBookingsStatLabel => 'Reservas';

  @override
  String get profileHeaderOrdersStatLabel => 'Pedidos';

  @override
  String get profileHeaderEditProfileButton => 'Editar perfil';

  @override
  String get profileHeaderMessageButton => 'Mensaje';

  @override
  String get editableProfileAvatarTakePhoto => 'Tomar una foto';

  @override
  String get editableProfileAvatarChooseGallery => 'Elegir de la galería';

  @override
  String get editProfileScreenAccountTypeLabel => 'Tipo de cuenta';

  @override
  String get editProfileScreenAccountTypeSubtitle => 'Elige cómo quieres usar esta app. Esto determina qué funciones tendrás disponibles.';

  @override
  String get editProfileScreenUpdatingAccountType => 'Actualizando el tipo de cuenta...';

  @override
  String get editProfileScreenPleaseLogIn => 'Inicia sesión';

  @override
  String get editProfileScreenNameLabel => 'Nombre';

  @override
  String get editProfileScreenNameHint => 'Introduce tu nombre';

  @override
  String get editProfileScreenUsernameLabel => 'Nombre de usuario';

  @override
  String get editProfileScreenUsernameHint => 'Introduce un nombre de usuario';

  @override
  String get editProfileScreenBioLabel => 'Biografía';

  @override
  String get editProfileScreenBioHint => 'Cuenta algo sobre ti';

  @override
  String get editProfileScreenEditWorkProfileTitle => 'Editar perfil profesional';

  @override
  String get profileTabsAppointments => 'Citas';

  @override
  String get profileTabsBuys => 'Compras';

  @override
  String get profileTabsSaves => 'Guardados';

  @override
  String get searchScreenSearchHint => 'Busca tiendas, profesionales, productos...';

  @override
  String get searchScreenNoResultsFound => 'No se encontraron resultados';

  @override
  String searchScreenNoResultsCategory(String category) {
    return 'No se encontró nada en $category';
  }

  @override
  String searchScreenSearchedFor(String query) {
    return 'Buscaste: «$query»';
  }

  @override
  String get searchScreenSomethingWentWrong => 'Algo salió mal';

  @override
  String get searchAppBarSearchHint => 'Buscar...';

  @override
  String get searchSuggestionsHint => 'Busca tiendas, profesionales a domicilio o productos para el cabello';

  @override
  String get searchSuggestionsRecentSearches => 'Búsquedas recientes';

  @override
  String get searchSuggestionsClearAll => 'Borrar todo';

  @override
  String get searchEmptyStateNoResults => 'No se encontraron resultados';

  @override
  String searchEmptyStateCouldNotFind(String query) {
    return 'No encontramos nada para «$query»';
  }

  @override
  String get searchEmptyStateTryThese => 'Prueba con estas:';

  @override
  String get searchResultsShopsHeader => 'Tiendas';

  @override
  String get searchResultsSeeAll => 'Ver todo';

  @override
  String searchResultsTitle(String category) {
    return 'Resultados de $category';
  }

  @override
  String searchResultsSearchingFor(String query) {
    return 'Buscando «$query»';
  }

  @override
  String get searchResultsTryDifferent => 'Prueba con otras palabras o quita los filtros';

  @override
  String get searchResultsSomethingWentWrong => 'Algo salió mal';

  @override
  String nearYouShopsTitle(int km) {
    return 'Cerca de ti\na menos de $km km';
  }

  @override
  String nearYouShopsBody(int km) {
    return 'Tiendas a menos de $km km de tu ubicación actual, de la más cercana a la más lejana. Indica tu ubicación una sola vez y te mostraremos lo que hay cerca, ya estés en casa, en el trabajo o explorando un barrio nuevo. Útil para reservas de última hora o cuando prefieres ir andando.';
  }

  @override
  String get nearYouShopsEmptyNoFilter => 'No se encontraron tiendas cerca';

  @override
  String nearYouShopsEmptyWithFilter(String luxury) {
    return 'No se encontraron tiendas $luxury cerca';
  }

  @override
  String nearYouShopsEmptySubtitle(String location) {
    return 'Las tiendas de $location aparecerán aquí cuando estén disponibles';
  }

  @override
  String get premiumShopsScreenTitle => 'Tiendas premium';

  @override
  String get premiumShopsEmpty => 'No se encontraron tiendas premium';

  @override
  String get premiumShopsHorizontalTitle => 'Tiendas premium\npara looks premium';

  @override
  String get premiumShopsHorizontalBody => 'Salones y spas de alta gama seleccionados a mano, con experiencias de lujo. Estas tiendas se clasifican como de lujo o de ultralujo según sus servicios, precios y reseñas de clientes. Ideal cuando buscas ese toque extra de elegancia.';

  @override
  String get premiumShopsHorizontalEmptyNoFilter => 'No hay tiendas premium disponibles';

  @override
  String premiumShopsHorizontalEmptyWithFilter(String luxury) {
    return 'No hay tiendas premium $luxury disponibles';
  }

  @override
  String get premiumShopsHorizontalEmptySubtitle => 'Las tiendas aparecerán aquí cuando estén disponibles';

  @override
  String get topRatedShopsHorizontalTitle => 'Mejor valoradas';

  @override
  String topRatedShopsHorizontalTitleWithLocation(String location) {
    return 'Mejor valoradas \nen $location';
  }

  @override
  String get topRatedShopsHorizontalBody => 'Tiendas con las valoraciones más altas de los clientes (más de 4,5 estrellas) y un buen número de reseñas. Son las favoritas de nuestra comunidad, elogiadas siempre por su calidad, su servicio y su profesionalidad. Un buen punto de partida si buscas opciones fiables y aprobadas por la gente.';

  @override
  String get topRatedShopsHorizontalEmptyNoFilter => 'No hay tiendas mejor valoradas disponibles';

  @override
  String topRatedShopsHorizontalEmptyWithFilter(String luxury) {
    return 'No hay tiendas premium $luxury disponibles';
  }

  @override
  String get topRatedShopsHorizontalEmptySubtitle => 'Las tiendas aparecerán aquí cuando estén disponibles';

  @override
  String get topRatedShopsScreenTitle => 'Tiendas mejor valoradas';

  @override
  String get topRatedShopsEmpty => 'No se encontraron tiendas mejor valoradas';

  @override
  String get nearYouFreelancersScreenTitle => 'Profesionales independientes cerca de ti';

  @override
  String get nearYouFreelancersEmpty => 'No se encontraron profesionales independientes cerca';

  @override
  String get nearYouFreelancersEmptySubtitle => 'Prueba a ampliar tu zona de búsqueda o a cambiar la ubicación';

  @override
  String get topRatedFreelancersScreenTitle => 'Profesionales independientes mejor valorados';

  @override
  String get topRatedFreelancersEmpty => 'No se encontraron profesionales independientes mejor valorados';

  @override
  String get topRatedFreelancersEmptySubtitle => 'Prueba a ajustar tu zona de búsqueda';

  @override
  String topRatedFreelancersHorizontalTitle(String location) {
    return 'Mejor valorados \nen $location';
  }

  @override
  String get topRatedFreelancersHorizontalBody => 'Profesionales de alta gama seleccionados a mano, con experiencias de lujo. Estos profesionales independientes se clasifican como mejor valorados según la calidad de su trabajo, sus precios y las reseñas de clientes. Ideal cuando buscas ese toque extra de excelencia.';

  @override
  String nearYouFreelancersHorizontalTitle(String location) {
    return 'Profesionales independientes cerca de ti en $location';
  }

  @override
  String get nearYouFreelancersHorizontalBody => 'Profesionales con experiencia que están cerca de ti. Están disponibles para reservas rápidas y ofrecen un servicio local y cómodo. Ideal cuando buscas fiabilidad y cercanía.';

  @override
  String get nearYouFreelancersHorizontalEmpty => 'No hay profesionales independientes mejor valorados disponibles';

  @override
  String get nearYouFreelancersHorizontalEmptySubtitle => 'Los profesionales independientes aparecerán aquí cuando estén disponibles';

  @override
  String get shopNoLocationSetTitle => 'Indica tu ubicación para descubrir';

  @override
  String get shopNoLocationSetContent => 'Indica tu ubicación para descubrir tiendas premium y mejor valoradas cerca de ti.';

  @override
  String get providerTypeShops => 'Tiendas';

  @override
  String get providerTypeFreelancers => 'Independientes';

  @override
  String get providerTypeBuy => 'Comprar';

  @override
  String get luxuryLevelChipsAll => 'Todos';

  @override
  String get searchRadiusSliderTitle => 'Radio de exploración';

  @override
  String searchRadiusSliderSubtitle(int km) {
    return 'Mostrando resultados a menos de $km km de tu ubicación';
  }

  @override
  String validationPasswordMaxLength(int max) {
    return 'La contraseña debe tener como máximo $max caracteres';
  }

  @override
  String get validationPasswordRepeatingChars => 'La contraseña tiene demasiados caracteres repetidos';

  @override
  String get validationPasswordSequential => 'La contraseña contiene caracteres consecutivos';

  @override
  String validationPhoneDigits(int digits) {
    return 'El número de teléfono debe tener $digits dígitos';
  }

  @override
  String get validationPhoneUK => 'Número de teléfono del Reino Unido no válido';

  @override
  String validationUrlScheme(String schemes) {
    return 'La URL debe empezar por $schemes';
  }

  @override
  String get validationUrlDomain => 'Nombre de dominio no válido';

  @override
  String get validationUrlPublicAddress => 'La URL debe apuntar a una dirección pública';

  @override
  String validationNameMaxLength(String field, int max) {
    return '$field debe tener como máximo $max caracteres';
  }

  @override
  String validationNameConsecutiveChars(String field) {
    return '$field no puede contener guiones ni espacios consecutivos';
  }

  @override
  String get validationCreditCardFormat => 'Introduce un número de tarjeta de crédito válido';

  @override
  String get validationCreditCardInvalid => 'Número de tarjeta de crédito no válido';

  @override
  String get validationDatePastNotAllowed => 'La fecha no puede ser anterior a hoy';

  @override
  String get validationPostalCodeZip => 'Introduce un código ZIP válido (por ejemplo, 12345 o 12345-6789)';

  @override
  String get validationPostalCodeCanadian => 'Introduce un código postal canadiense válido (por ejemplo, A1A 1A1)';

  @override
  String get validationPostalCodeGeneric => 'Introduce un código postal válido';

  @override
  String get validationSSNFormat => 'Introduce un número de seguro social (SSN) válido (por ejemplo, 123-45-6789)';

  @override
  String get validationSSNInvalid => 'Número de seguro social (SSN) no válido';

  @override
  String get validationEmailTooLong => 'El correo es demasiado largo (máximo 254 caracteres)';

  @override
  String get validationEmailLocalPartTooLong => 'La parte local del correo es demasiado larga';

  @override
  String get categoriesAll => 'Todas';

  @override
  String get categoriesSalon => 'Salones';

  @override
  String get categoriesBarbershop => 'Barberías';

  @override
  String get categoriesSpa => 'Spas';

  @override
  String get categoriesNailSalon => 'Salones de uñas';

  @override
  String get categoriesLashStudio => 'Estudios de pestañas';

  @override
  String get categoriesWaxing => 'Depilación';

  @override
  String get categoriesMassage => 'Masajes';

  @override
  String get categoriesMakeup => 'Maquillaje';

  @override
  String get categoriesSkincare => 'Cuidado de la piel';

  @override
  String get luxuryLevelModerate => 'Moderado';

  @override
  String get luxuryLevelLuxury => 'Lujo';

  @override
  String get luxuryLevelUltraLuxury => 'Ultralujo';

  @override
  String get flow_continue => 'Continuar';

  @override
  String get flow_close => 'Cerrar';

  @override
  String flow_progressSemantics(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get flow_back => 'Atrás';

  @override
  String flow_listTwo(String first, String second) {
    return '$first y $second';
  }

  @override
  String get flow_countryUk => 'el Reino Unido';

  @override
  String get flow_countryUs => 'Estados Unidos';

  @override
  String get flow_welcomeTitle => 'Amor, citas y tú, en un solo lugar tranquilo.';

  @override
  String get flow_pathRelationshipTitle => 'Con mi pareja';

  @override
  String get flow_pathRelationshipLine => 'Un espacio privado para los dos.';

  @override
  String get flow_pathDatingTitle => 'Para conocer a alguien';

  @override
  String get flow_pathDatingLine => 'Unas pocas presentaciones al día. Solo cuando es mutuo.';

  @override
  String get flow_pathJustMeTitle => 'Solo para mí';

  @override
  String get flow_pathJustMeLine => 'Un diario privado, cuestionarios y Sanación, tengas pareja o no.';

  @override
  String flow_welcomeCardSemantics(String title, String line) {
    return '$title. $line';
  }

  @override
  String get flow_welcomeGetStarted => 'Empezar';

  @override
  String get flow_welcomeHaveAccount => 'Ya tengo una cuenta';

  @override
  String get flow_welcomeHaveInvite => 'Tengo una invitación';

  @override
  String get flow_welcomeReadOpinions => 'Leer primero las Opiniones';

  @override
  String get flow_welcomeFooter => 'Necesitas tu número de teléfono para iniciar sesión.\nAttune es para mayores de 18 años.';

  @override
  String get flow_readMore => 'Leer más';

  @override
  String get flow_welcomeChangeAnyTime => 'Puedes cambiarlo más adelante en Ajustes.';

  @override
  String get flow_linkTerms => 'Términos';

  @override
  String get flow_linkPrivacy => 'Privacidad';

  @override
  String get flow_previewRelationshipTitle => 'Con tu pareja';

  @override
  String get flow_previewRelationshipLine1 => 'Chat, planes y recuerdos que solo ustedes dos pueden ver.';

  @override
  String get flow_previewRelationshipLine2 => 'Tu diario sigue siendo tuyo. Tu pareja nunca lo ve.';

  @override
  String get flow_previewRelationshipLine3 => 'Invita a tu pareja con un enlace o un código.';

  @override
  String get flow_previewDatingTitle => 'Conocer a alguien';

  @override
  String get flow_previewDatingLine1 => 'Hasta 3 presentaciones al día, elegidas según lo que buscan los dos.';

  @override
  String get flow_previewDatingLine2 => 'Un match solo cuando los dos dicen que sí.';

  @override
  String get flow_previewDatingLine3 => 'Un selfi en vídeo en directo comprueba tu edad antes de tu primera presentación.';

  @override
  String flow_previewDatingCountries(String countries) {
    return 'Las citas están disponibles en $countries. Más países próximamente.';
  }

  @override
  String get flow_previewJustMeTitle => 'Solo para ti';

  @override
  String get flow_previewJustMeLine1 => 'Un diario que solo tú puedes leer.';

  @override
  String get flow_previewJustMeLine2 => 'Cuestionarios cortos sobre cómo se conectan.';

  @override
  String get flow_previewJustMeLine3 => 'Sanación, después de una ruptura o una pérdida.';

  @override
  String get flow_previewJustMeLine4 => 'Con o sin pareja, o en un punto intermedio.';

  @override
  String get flow_guestAgeTitle => '¿En qué año naciste?';

  @override
  String get flow_guestAgeHint => 'Se lo preguntamos a todo el mundo. Se queda en este teléfono.';

  @override
  String get flow_guestAgeLabel => 'Año';

  @override
  String get flow_guestAgeSemantics => 'Año en que naciste, 4 dígitos';

  @override
  String get flow_yearFourDigits => 'Introduce el año con 4 dígitos, por ejemplo 1994.';

  @override
  String get flow_yearFuture => 'Ese año está en el futuro.';

  @override
  String get flow_yearCheck => 'Revisa el año.';

  @override
  String get flow_ageStopTitle => 'Attune es para adultos';

  @override
  String get flow_ageStopBody => 'Debes tener 18 años o más para usar Attune. No hemos guardado nada de lo que introdujiste.';

  @override
  String get flow_ageStopServerLead => 'No pudimos crear tu cuenta.';

  @override
  String get flow_ageStopYouthLink => 'Apoyo para jóvenes';

  @override
  String get flow_ageStopYouthLine => 'Encuentra a alguien con quien hablar.';

  @override
  String get flow_inviteTitle => 'Te han invitado a Attune';

  @override
  String get flow_inviteBody => 'Alguien te invitó a un espacio privado en Attune. Crea tu cuenta para ver quién es y unirte.';

  @override
  String get flow_inviteCreate => 'Crear una cuenta';

  @override
  String get flow_inviteCodeTitle => 'Introduce tu código de invitación';

  @override
  String get flow_inviteCodeLabel => 'Código de invitación';

  @override
  String get flow_inviteCodeError => 'Los códigos tienen 6 letras y números. Compruébalo con la persona que te lo envió.';

  @override
  String get flow_tryAgain => 'Intentar de nuevo';

  @override
  String get flow_nameTitle => '¿Cómo quieres que te llamen?';

  @override
  String get flow_nameHint => 'Así te verá tu pareja, o alguien que conozcas aquí.';

  @override
  String get flow_nameTitleRelationship => 'Nos alegra que uses Attune con tu pareja.';

  @override
  String get flow_nameTitleDating => 'Vamos a prepararte para conocer a alguien.';

  @override
  String get flow_nameTitleJustMe => 'Un camino solo para ti.';

  @override
  String get flow_nameHintRelationship => '¿Cómo quieres que te llamen?\nAsí te verá tu pareja.';

  @override
  String get flow_nameHintDating => '¿Cómo quieres que te llamen?\nAsí te verán las personas que conozcas aquí.';

  @override
  String get flow_nameHintJustMe => '¿Cómo quieres que te llamen?\nPor ahora es solo para ti. Si más adelante conoces a alguien o añades a tu pareja, así te verá.';

  @override
  String get flow_nameLabel => 'Tu nombre';

  @override
  String get flow_nameNeedsLetter => 'Añade un nombre con al menos una letra.';

  @override
  String get flow_nameTooLong => 'Usa 40 caracteres o menos.';

  @override
  String get flow_dobTitle => '¿Cuál es tu fecha de nacimiento?';

  @override
  String flow_dobTitleAge(String name, String age) {
    return '$name, $age';
  }

  @override
  String flow_dobTitleNamed(String name) {
    return '$name, ¿cuál es tu fecha de nacimiento?';
  }

  @override
  String get flow_dobHint => 'Solo mostramos tu edad, nunca tu cumpleaños.';

  @override
  String get flow_dobHintRelationship => 'Ayuda a personalizar el tiempo que pasas con tu pareja. Attune es para mayores de 18 años.';

  @override
  String get flow_dobHintDating => 'Usamos tu edad para presentarte a personas del rango de edad que buscas, y solo mostramos tu edad. Attune es para mayores de 18 años, y una fecha falsa incumple nuestros términos.';

  @override
  String get flow_dobHintJustMe => 'Attune es para mayores de 18 años. Al añadir tu fecha de nacimiento confirmas que tienes 18 años o más, y una fecha falsa incumple nuestros términos. Solo mostramos tu edad.';

  @override
  String flow_dobExample(String example) {
    return 'Por ejemplo, $example';
  }

  @override
  String get flow_dobDayHint => 'DD';

  @override
  String get flow_dobMonthHint => 'MM';

  @override
  String get flow_dobYearHint => 'AAAA';

  @override
  String get flow_dobDay => 'Día';

  @override
  String get flow_dobMonth => 'Mes';

  @override
  String get flow_dobYear => 'Año';

  @override
  String get flow_dobDaySemantics => 'Día de nacimiento';

  @override
  String get flow_dobMonthSemantics => 'Mes de nacimiento';

  @override
  String get flow_dobYearSemantics => 'Año de nacimiento';

  @override
  String get flow_dobDayRange => 'El día debe estar entre 1 y 31.';

  @override
  String get flow_dobMonthRange => 'El mes debe estar entre 1 y 12.';

  @override
  String get flow_dobYearDigits => 'El año debe tener 4 dígitos.';

  @override
  String get flow_dobNoSuchDate => 'Esa fecha no existe. Revisa el día y el mes.';

  @override
  String get flow_dobFuture => 'Esa fecha está en el futuro.';

  @override
  String get flow_dobCheckYear => 'Revisa el año.';

  @override
  String flow_dobAgeShort(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String flow_dobAge(int age) {
    return 'así que tienes $age años.';
  }

  @override
  String get flow_dobPickerLabel => 'Fecha de nacimiento';

  @override
  String get flow_dobPickerEmpty => 'Elige tu fecha';

  @override
  String get flow_dobTypeInstead => 'Escribirla';

  @override
  String get flow_dobUseWheel => 'Elegirla en una rueda';

  @override
  String get flow_notifyTitle => 'Mantente cerca de lo que importa.';

  @override
  String get flow_notifyTitleRelationship => 'Entérate cuando tu pareja te escriba.';

  @override
  String get flow_notifyTitleDating => 'No te pierdas a alguien nuevo.';

  @override
  String get flow_notifyTitleJustMe => 'Un aviso suave, solo cuando quieras uno.';

  @override
  String get flow_notifyHint => 'Activa las notificaciones para que Attune pueda avisarte. Puedes cambiarlo cuando quieras en Ajustes.';

  @override
  String get flow_notifyPartnerMessages => 'Mensajes de tu pareja';

  @override
  String get flow_notifyPartnerMessagesLine => 'Para que puedas responder cuando importa.';

  @override
  String get flow_notifyPlans => 'Planes y recordatorios';

  @override
  String get flow_notifyPlansLine => 'Citas, planes y los días que no quieres olvidar.';

  @override
  String get flow_notifyMoments => 'Check-ins y momentos';

  @override
  String get flow_notifyMomentsLine => 'Cuando tu pareja comparte algo contigo.';

  @override
  String get flow_notifyIntroductions => 'Nuevas presentaciones';

  @override
  String get flow_notifyIntroductionsLine => 'Unas pocas al día, cuando te presentan a alguien.';

  @override
  String get flow_notifyMutual => 'Cuando es mutuo';

  @override
  String get flow_notifyMutualLine => 'En el momento en que los dos dicen que sí.';

  @override
  String get flow_notifyMessages => 'Mensajes';

  @override
  String get flow_notifyMessagesLine => 'Cuando te escribe alguien con quien has hecho match.';

  @override
  String get flow_notifyReminders => 'Recordatorios que pones tú';

  @override
  String get flow_notifyRemindersLine => 'Solo si pides uno, como un recordatorio del diario.';

  @override
  String get flow_notifyCheckIns => 'Check-ins suaves';

  @override
  String get flow_notifyCheckInsLine => 'Un momento de calma para ver cómo estás.';

  @override
  String get flow_notifyNotices => 'Avisos importantes';

  @override
  String get flow_notifyNoticesLine => 'Sobre tu cuenta y tu seguridad.';

  @override
  String get youreIn_title => 'Te damos la bienvenida a Attune.';

  @override
  String youreIn_titleNamed(String name) {
    return 'Te damos la bienvenida, $name.';
  }

  @override
  String get youreIn_hintRelationship => 'Queremos darte la bienvenida oficial a Attune. Tenemos todas las herramientas que necesitas para conectar y construir un vínculo más fuerte con tu pareja. Esto es lo que les espera a los dos.';

  @override
  String get youreIn_hintDating => 'Queremos darte la bienvenida oficial a Attune. Tenemos todas las herramientas que necesitas para conocer a alguien con cuidado y a tu ritmo. Esto es lo que te espera.';

  @override
  String get youreIn_hintJustMe => 'Queremos darte la bienvenida oficial a Attune. Tenemos todas las herramientas que necesitas para conocerte y crecer, tengas pareja o no. Esto es lo que te espera.';

  @override
  String get youreIn_partnerChat => 'Tu chat privado';

  @override
  String get youreIn_partnerChatLine => 'Un espacio solo para los dos.';

  @override
  String get youreIn_partnerTogether => 'Juntos';

  @override
  String get youreIn_partnerTogetherLine => 'Planes, citas y los días que importan.';

  @override
  String get youreIn_partnerCheckIns => 'Check-ins y juegos';

  @override
  String get youreIn_partnerCheckInsLine => 'Pequeñas formas de mantenerse cerca.';

  @override
  String get youreIn_datingIntros => 'Unas pocas presentaciones al día';

  @override
  String get youreIn_datingIntrosLine => 'Elegidas con cuidado, nunca un feed sin fin.';

  @override
  String get youreIn_datingMutual => 'Solo cuando es mutuo';

  @override
  String get youreIn_datingMutualLine => 'Solo chateas cuando los dos dicen que sí.';

  @override
  String get youreIn_datingSafety => 'Seguridad integrada';

  @override
  String get youreIn_datingSafetyLine => 'Verificación, pausa y salida rápida, cuando las necesites.';

  @override
  String get youreIn_meJournal => 'Un diario privado';

  @override
  String get youreIn_meJournalLine => 'Solo tú puedes leerlo.';

  @override
  String get youreIn_meQuizzes => 'Cuestionarios';

  @override
  String get youreIn_meQuizzesLine => 'Descubre cómo amas y conectas.';

  @override
  String get youreIn_meHealing => 'Sanación';

  @override
  String get youreIn_meHealingLine => 'Apoyo suave, a tu ritmo.';

  @override
  String get youreIn_begin => 'Empecemos';

  @override
  String get youreIn_invite => 'Invita a tu pareja';

  @override
  String get youreIn_skip => 'Omitir por ahora';

  @override
  String get youreIn_openGuide => 'Abre su guía';

  @override
  String get flow_phoneTitle => '¿Cuál es tu número de teléfono?';

  @override
  String get flow_phoneHint => 'Te enviaremos un código por SMS para iniciar sesión. Nunca mostramos tu número a nadie.';

  @override
  String get flow_phoneLabel => 'Número de teléfono';

  @override
  String get flow_phoneCountryLabel => 'País';

  @override
  String flow_phoneCountrySemantics(String country, String code) {
    return 'País, $country, $code';
  }

  @override
  String get flow_phoneChooseCountry => 'Elige tu país';

  @override
  String get flow_phoneSend => 'Enviarme un código por SMS';

  @override
  String get flow_phoneTooShort => 'Revisa el número. Parece demasiado corto.';

  @override
  String get flow_phoneTooLong => 'Revisa el número. Parece demasiado largo.';

  @override
  String flow_phoneWrongCountry(String country) {
    return 'Eso no parece un número de $country. Revisa el país.';
  }

  @override
  String get flow_sending => 'Enviando tu código…';

  @override
  String get flow_sendFailed => 'No pudimos enviar un código. Inténtalo de nuevo o prueba con WhatsApp.';

  @override
  String get flow_sendFailedSms => 'No pudimos enviar un código. Inténtalo de nuevo.';

  @override
  String flow_tooManyCodes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Demasiados códigos. Inténtalo de nuevo en $minutes minutos.',
      one: 'Demasiados códigos. Inténtalo de nuevo en 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String get flow_tooManyTries => 'Demasiados intentos. Inténtalo de nuevo en unos minutos.';

  @override
  String get flow_accountChecking => 'Comprobando tu cuenta…';

  @override
  String get flow_accountCheckFailedTitle => 'No pudimos comprobar tu cuenta';

  @override
  String get flow_accountCheckFailedBody => 'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get flow_phoneUnavailable => 'El inicio de sesión con teléfono no está disponible ahora mismo. Inténtalo de nuevo más tarde.';

  @override
  String get flow_codeTitle => 'Introduce el código';

  @override
  String flow_codeSubtitle(String number) {
    return 'Enviamos un código de 6 dígitos al $number.';
  }

  @override
  String get flow_codeChangeNumber => '¿Número equivocado? Cámbialo';

  @override
  String flow_codeResendIn(String time) {
    return 'Enviar un código nuevo en $time';
  }

  @override
  String get flow_codeResend => 'Enviar un código nuevo';

  @override
  String get flow_codeNewest => 'Usa el código más reciente.';

  @override
  String get flow_codeSemantics => 'Código de verificación, 6 dígitos';

  @override
  String get flow_codeWrong => 'Ese código no funcionó. Revísalo e inténtalo de nuevo.';

  @override
  String get flow_codeExpired => 'Ese código ha caducado. Envía uno nuevo.';

  @override
  String get flow_codeAccepted => 'Código aceptado';

  @override
  String get flow_codeCheckFailed => 'Ahora mismo no pudimos comprobar el código. Inténtalo de nuevo.';

  @override
  String get flow_consentTitle => 'Antes de empezar';

  @override
  String get flow_consentUpdatedTitle => 'Hemos actualizado nuestros términos';

  @override
  String get flow_consentAdults => 'Attune es para adultos. Todas las personas aquí tienen 18 años o más.';

  @override
  String get flow_consentAi => 'Algunas funciones de Attune usan IA para darte sugerencias privadas. En un espacio compartido pueden leer tu chat con tu pareja, y solo después de que los dos estén de acuerdo. Lo que sugiere a uno de ustedes nunca se muestra al otro.';

  @override
  String get flow_consentData => 'Puedes descargar todo lo que has añadido y eliminar tu cuenta cuando quieras.';

  @override
  String get flow_consentTermsLink => 'Términos de uso';

  @override
  String get flow_consentPrivacyLink => 'Política de privacidad';

  @override
  String get flow_consentAiLink => 'Más sobre la IA en Attune';

  @override
  String get flow_consentReadFirst => 'Por transparencia, conviene leer esto antes de continuar.';

  @override
  String get flow_consentGuidesLink => 'Guías de usuario';

  @override
  String get flow_consentAgree => 'Aceptar y continuar';

  @override
  String get flow_consentNotNow => 'Ahora no';

  @override
  String get flow_signupPhoneRequired => 'El inicio de sesión con teléfono no está disponible ahora mismo.';

  @override
  String get flow_saveFailed => 'No pudimos guardarlo. Inténtalo de nuevo.';

  @override
  String get flow_noAccountTitle => 'No encontramos una cuenta de Attune para este número';

  @override
  String get flow_noAccountBody => 'Puedes crear una ahora.';

  @override
  String get flow_noAccountCreate => 'Crear una cuenta';

  @override
  String get flow_noAccountOtherNumber => 'Usar otro número';

  @override
  String flow_welcomeBack(String name) {
    return 'Te damos la bienvenida de nuevo, $name.';
  }

  @override
  String get flow_welcomeBackNoName => 'Te damos la bienvenida de nuevo.';

  @override
  String get flow_joinTitle => 'Únete a Attune';

  @override
  String get flow_joinBody => 'Un espacio privado para parejas, unas pocas presentaciones al día para quienes están solos y un diario solo para ti.';

  @override
  String get flow_phoneWhatsApp => 'Enviar por WhatsApp';

  @override
  String get flow_phoneReadOpinions => 'Continuar como invitado';

  @override
  String flow_whatsAppTitle(String number) {
    return '¿Tienes WhatsApp en el $number?';
  }

  @override
  String get flow_whatsAppBody => 'Enviaremos el código a WhatsApp en este número. Si WhatsApp está en otro número, te lo enviaremos por SMS.';

  @override
  String get flow_whatsAppYes => 'Sí, enviarlo a WhatsApp';

  @override
  String get flow_whatsAppNo => 'No, enviar por SMS';

  @override
  String get flow_codeTryWhatsApp => 'Probar con WhatsApp';

  @override
  String get flow_codeCallMe => 'Llamarme con el código';

  @override
  String flow_codeCalling(String number) {
    return 'Estamos llamando al $number. El código se dice dos veces.';
  }

  @override
  String get flow_tabMe => 'Yo';

  @override
  String get flow_tabSignIn => 'Iniciar sesión';

  @override
  String get flow_pathTitle => '¿Cómo quieres usar Attune?';

  @override
  String get flow_pathJustMeLineFull => 'Un diario privado, cuestionarios y Sanación, tengas pareja o no.';

  @override
  String flow_pathNotOpen(String country) {
    return 'Aún no disponible en $country';
  }

  @override
  String get flow_pathFooter => 'Puedes cambiarlo cuando quieras. Tu diario y tus cuestionarios son tuyos, elijas lo que elijas.';

  @override
  String get flow_pathAlreadyInvited => 'Mi pareja ya me invitó';

  @override
  String get flow_pathGroupSemantics => 'Elige una de las tres opciones';

  @override
  String get flow_pathDatingOffline => 'Las citas necesitan conexión. Inténtalo de nuevo cuando estés en línea.';

  @override
  String get flow_cancel => 'Cancelar';

  @override
  String get flow_cancelInviteTitle => '¿Cancelar tu invitación?';

  @override
  String get flow_cancelInviteBody => 'Tu código de invitación dejará de funcionar. No se le avisará a tu pareja.';

  @override
  String flow_cancelInviteBodyNamed(String name) {
    return 'Tu código de invitación dejará de funcionar. No se le avisará a $name.';
  }

  @override
  String get flow_cancelInviteConfirm => 'Cancelar invitación y cambiar';

  @override
  String get flow_cancelInviteKeep => 'Mantener invitación';

  @override
  String get flow_pauseDatingTitle => 'Invitar a una pareja pausa Citas';

  @override
  String get flow_pauseDatingBody => 'Tus presentaciones se detienen y tu perfil de citas se oculta. No se avisa a nadie.';

  @override
  String get flow_switchOffline => 'Estás sin conexión. Inténtalo de nuevo cuando te conectes.';

  @override
  String get flow_dobAddTitle => 'Añade tu fecha de nacimiento';

  @override
  String get flow_holdTitle => 'Necesitamos revisar tu cuenta';

  @override
  String get flow_holdBody => 'No puedes usar Attune mientras lo hacemos. Si crees que es un error, contacta con soporte.';

  @override
  String get flow_holdContact => 'Contactar con soporte';

  @override
  String get flow_deleteMyAccount => 'Eliminar mi cuenta';

  @override
  String get flow_downloadMyData => 'Descargar mis datos';

  @override
  String get flow_accountNotReady => 'Primero termina de configurar tu cuenta.';

  @override
  String get flow_accountNotReadyAction => 'Terminar la configuración';

  @override
  String get flow_signOut => 'Cerrar sesión';

  @override
  String get flow_updateTitle => 'Actualiza Attune para continuar';

  @override
  String get flow_updateBody => 'Esta versión de Attune no puede terminar de configurar tu cuenta. Actualiza la app desde tu tienda de aplicaciones y ábrela de nuevo.';

  @override
  String get flow_checkOfflineTitle => 'No pudimos comprobar tu cuenta';

  @override
  String get flow_checkOfflineBody => 'Revisa tu conexión y vuelve a intentarlo.';

  @override
  String get flow_invitePartnerTitle => 'Invita a tu pareja';

  @override
  String get flow_invitePartnerBody => 'Envía un enlace. Cuando tu pareja se una, se abrirá el espacio privado de ustedes.';

  @override
  String get flow_invitePartnerCreate => 'Crear mi invitación';

  @override
  String get flow_invitePartnerLater => 'Invitar más tarde';

  @override
  String get flow_invitePartnerDone => 'Listo';

  @override
  String get flow_pathOpenSpace => 'Estás en un espacio compartido. Para usar Attune de otra forma, termínalo o páusalo primero.';

  @override
  String get flow_inviteCodeRefused => 'Este código no funcionó. Puede que haya caducado o ya se haya usado. Pide uno nuevo.';

  @override
  String get flow_inviteCodeAlreadyIn => 'Ya estás en un espacio compartido, así que no se puede usar esta invitación.';

  @override
  String get flow_inviteCodeOffline => 'No pudimos comprobar ese código. Inténtalo de nuevo cuando estés en línea.';

  @override
  String get flow_ageStopAccountBody => 'Debes tener 18 años o más para usar Attune. Tu cuenta está en espera.';

  @override
  String get flow_spaceTitle => 'Tu espacio';

  @override
  String get flow_settingsTooltip => 'Ajustes';

  @override
  String get flow_spaceJournal => 'Diario';

  @override
  String get flow_spaceJournalLine => 'Notas que solo tú puedes leer';

  @override
  String get flow_spaceQuizzes => 'Cuestionarios';

  @override
  String get flow_spaceQuizzesLine => 'Cortos, privados, sobre ti';

  @override
  String get flow_spaceHealing => 'Sanación';

  @override
  String get flow_spaceHealingLine => 'Después de una ruptura o una pérdida';

  @override
  String get flow_firstStartHere => 'Diario personal';

  @override
  String get flow_firstWriteNote => 'Escribe tu primera nota';

  @override
  String get flow_firstWriteNoteLine => 'Un lugar privado para poner en palabras tu día y tus pensamientos.';

  @override
  String get flow_firstQuiz => 'Dedica 3 minutos a ver cómo te conectas';

  @override
  String get flow_firstQuizLine => 'Un quiz corto y privado sobre cómo sueles amar y apoyarte en los demás.';

  @override
  String get flow_firstSaved => 'Guardado, solo para ti.';

  @override
  String get flow_moreWays => 'Más formas de usar Attune';

  @override
  String get flow_moreInvite => 'Invitar a tu pareja';

  @override
  String get flow_justMeSheetTitle => '¿Usar Attune solo para ti?';

  @override
  String get flow_justMeSheetBody => 'Citas se pausará y se ocultará. No se avisa a nadie. Puedes eliminar tu perfil de Citas desde los ajustes de Citas.';

  @override
  String get flow_justMeSheetSwitch => 'Cambiar';

  @override
  String get flow_waitWriteNote => 'Escribe una primera nota';

  @override
  String get flow_waitQuiz => 'Un cuestionario sobre ti, para ti';

  @override
  String get flow_waitReceipts => 'Cuando tu pareja se una, las confirmaciones de lectura estarán desactivadas. Cada uno podrá activarlas más adelante.';

  @override
  String get flow_inviteMenu => 'Opciones de invitación';

  @override
  String get flow_cancelThisInvite => 'Cancelar esta invitación';

  @override
  String get flow_cancelThisInviteTitle => '¿Cancelar esta invitación?';

  @override
  String get flow_cancelThisInviteConfirm => 'Cancelar invitación';

  @override
  String flow_waitReceiptsNamed(String partnerFirstName) {
    return 'Cuando tu pareja se una, las confirmaciones de lectura estarán desactivadas. Tú y $partnerFirstName podrán activarlas más adelante.';
  }

  @override
  String get flow_slotDatingTitle => 'Citas';

  @override
  String get flow_slotReadyToDate => '¿Listo para\nconocer a alguien?';

  @override
  String get flow_slotDatingHow => 'Attune te presenta hasta 3 personas al día, a la hora que tú elijas, y te dice por qué los presentó. No hay que deslizar ni curiosear perfiles, y solo pueden hablar cuando los dos dicen que sí.';

  @override
  String get flow_slotDatingBody => 'Hasta 3 presentaciones al día. Un match solo cuando los dos dicen que sí.';

  @override
  String get flow_slotSetUp => 'Configurar Citas';

  @override
  String get flow_slotNotReady => '¿No estás listo? Usa Attune solo para mí';

  @override
  String flow_slotNotOpenTitle(String country) {
    return 'Las citas aún no están disponibles en $country';
  }

  @override
  String flow_slotNotOpenBody(String countries) {
    return 'Las citas están disponibles en $countries. Vamos añadiendo países uno a uno.';
  }

  @override
  String flow_slotChangeCountry(String country) {
    return '¿No estás en $country? Cambiar';
  }

  @override
  String get flow_slotChooseCountry => 'Elige tu país';

  @override
  String get flow_slotClosedTitle => 'Las citas aún no están disponibles';

  @override
  String get flow_slotClosedBody => 'Se abren país por país. Mientras tanto, aquí tienes tu diario, tus cuestionarios y Sanación.';

  @override
  String flow_slotGentleWait(String date) {
    return 'Las citas se abren para ti el $date.';
  }

  @override
  String get flow_slotGentleWaitWhy => 'Esta pausa se debe a que tu relación terminó aquí. No es un juicio sobre ti.';

  @override
  String get flow_slotHealing => 'Sanación está aquí si la quieres';

  @override
  String get flow_slotLocked => 'Citas está bloqueado';

  @override
  String get flow_slotLockedLine => 'Introduce tu PIN de seguridad para mostrarlo';

  @override
  String get flow_lockTitle => 'Bloqueo de Citas';

  @override
  String get flow_lockSubtitle => 'Pedir tu PIN de seguridad antes de mostrar Citas.';

  @override
  String get flow_slotGentleWaitNoDate => 'Citas se abrirá para ti después de una pausa.';

  @override
  String get flow_pushTurnOn => 'Activar';

  @override
  String get flow_pushAskR2 => 'Recibe un aviso cuando tu pareja se una';

  @override
  String flow_pushAskR2Named(String name) {
    return 'Recibe un aviso cuando $name se una';
  }

  @override
  String get flow_reminderTitle => 'Recuérdame escribir';

  @override
  String get flow_reminderOff => 'Desactivado';

  @override
  String flow_reminderWhen(String days, String time) {
    return '$days a las $time';
  }

  @override
  String get flow_weekdaysMon => 'Los lunes';

  @override
  String get flow_weekdaysTue => 'Los martes';

  @override
  String get flow_weekdaysWed => 'Los miércoles';

  @override
  String get flow_weekdaysThu => 'Los jueves';

  @override
  String get flow_weekdaysFri => 'Los viernes';

  @override
  String get flow_weekdaysSat => 'Los sábados';

  @override
  String get flow_weekdaysSun => 'Los domingos';

  @override
  String get flow_weekdayMon => 'Lun';

  @override
  String get flow_weekdayTue => 'Mar';

  @override
  String get flow_weekdayWed => 'Mié';

  @override
  String get flow_weekdayThu => 'Jue';

  @override
  String get flow_weekdayFri => 'Vie';

  @override
  String get flow_weekdaySat => 'Sáb';

  @override
  String get flow_weekdaySun => 'Dom';

  @override
  String get flow_reminderSheetTitle => '¿Cuándo quieres que te lo recordemos?';

  @override
  String get flow_reminderSwitch => 'Recordármelo';

  @override
  String get flow_reminderDays => 'Días';

  @override
  String get flow_reminderEveryDay => 'Todos los días';

  @override
  String get flow_reminderWeekdaysAll => 'Días laborables';

  @override
  String get flow_reminderWeekends => 'Fines de semana';

  @override
  String get flow_reminderPickDay => 'Elige al menos un día.';

  @override
  String flow_reminderTimeHint(String start, String end) {
    return '$start - $end';
  }

  @override
  String get flow_reminderDay => 'Día';

  @override
  String get flow_reminderTime => 'Hora';

  @override
  String get flow_reminderChangeTime => 'Cambiar la hora';

  @override
  String get flow_reminderTurnOn => 'Activar';

  @override
  String get flow_reminderTurnOff => 'Desactivar';

  @override
  String get flow_reminderNeedsPush => 'Los recordatorios necesitan notificaciones.';

  @override
  String get flow_reminderTurnOnPush => 'Activar las notificaciones';

  @override
  String get flow_reminderReadFailed => 'No pudimos cargar tu recordatorio. Inténtalo de nuevo.';

  @override
  String flow_reminderQuietHours(String start, String end) {
    return 'Los recordatorios se pueden programar de $start a $end.';
  }

  @override
  String get flow_howTitle => 'Cómo usas Attune';

  @override
  String get flow_howSubtitle => 'En pareja, buscando pareja o solo para ti';

  @override
  String get flow_howFooter => 'Tu diario, tus cuestionarios y Sanación siguen siendo tuyos, elijas lo que elijas. No se avisa a nadie cuando lo cambias.';

  @override
  String flow_sharedOpenTitle(String name) {
    return 'Estás en un espacio compartido con $name';
  }

  @override
  String get flow_yourPartner => 'tu pareja';

  @override
  String get flow_sharedOpenBody => 'Para usar Attune de otra forma, termínalo primero. Al pausarlo, se conserva en modo de solo lectura hasta 30 días.';

  @override
  String get flow_sharedPause => 'Pausar nuestro espacio compartido';

  @override
  String get flow_sharedEnd => 'Terminar la relación';

  @override
  String get flow_notNow => 'Ahora no';

  @override
  String get flow_joinAlreadyIn => 'Ya estás en una relación en Attune. Termínala primero para unirte a una nueva.';

  @override
  String get flow_joinNotPossible => 'No pudimos vincular estas cuentas. Si crees que es un error, contacta con soporte.';

  @override
  String get flow_joinOwn => 'Esta es tu propia invitación. Envíasela a tu pareja.';

  @override
  String get flow_joinInvalid => 'No encontramos esa invitación. Comprueba el código con la persona que te lo envió.';

  @override
  String get flow_joinTryLater => 'Has comprobado muchos códigos. Inténtalo de nuevo dentro de un rato.';

  @override
  String get flow_inviteErrorSignUp => 'Primero termina de configurar tu cuenta y vuelve a intentarlo.';

  @override
  String get flow_inviteErrorCap => 'Ya tienes 3 invitaciones en espera. Cancela una antes de enviar otra.';

  @override
  String get flow_inviteErrorAgeRequired => 'Primero añade tu fecha de nacimiento y luego envía tu invitación.';

  @override
  String get flow_inviteErrorTryAgain => 'No pudimos crear tu invitación. Inténtalo de nuevo.';

  @override
  String flow_inviteMsgSimpleOpen(String name) {
    return 'Hola, $name. Me gustaría que probáramos Attune juntos. Es un espacio privado solo para los dos.';
  }

  @override
  String get flow_inviteMsgSimpleOpenNoName => 'Hola. Me gustaría que probáramos Attune juntos. Es un espacio privado solo para los dos.';

  @override
  String flow_inviteMsgSimpleGet(String link) {
    return 'Consigue la app: $link';
  }

  @override
  String flow_inviteMsgCasualOpen(String name) {
    return '¡Hola, $name! Encontré una app para parejas y pensé en nosotros. Privada, solo tú y yo.';
  }

  @override
  String get flow_inviteMsgCasualOpenNoName => '¡Hola! Encontré una app para parejas y pensé en nosotros. Privada, solo tú y yo.';

  @override
  String flow_inviteMsgCasualGet(String link) {
    return 'Descárgala aquí: $link';
  }

  @override
  String flow_inviteMsgPidginOpen(String name) {
    return '$name, probemos Attune. Es un espacio privado solo para ti y para mí.';
  }

  @override
  String get flow_inviteMsgPidginOpenNoName => 'Probemos Attune. Es un espacio privado solo para ti y para mí.';

  @override
  String flow_inviteMsgPidginGet(String link) {
    return 'Descárgala: $link';
  }

  @override
  String get flow_inviteMsgTapAgain => '¿Ya la instalaste? Toca el enlace otra vez para unirte a mí.';

  @override
  String flow_inviteMsgYourCode(String code) {
    return 'Tu código: $code';
  }

  @override
  String get flow_inviteMsgFoundMyself => 'Lo encontré yo solo. Pensé que estaría bien.';

  @override
  String get flow_inviteCodeServerError => 'Algo salió mal de nuestro lado. Inténtalo de nuevo.';

  @override
  String flow_invitePartnerBodyNamed(String name) {
    return 'Envía un enlace. Cuando $name se una, se abrirá su espacio privado.';
  }

  @override
  String get flow_r1NameLabel => 'Su nombre de pila (opcional)';

  @override
  String get flow_r1NameHelper => 'Se usa solo en tu mensaje y en este teléfono.';

  @override
  String get flow_r1ToneTitle => '¿Cómo quieres que suene?';

  @override
  String get flow_r1ToneGroup => 'Elige uno de los estilos de mensaje';

  @override
  String get flow_r1ToneSimple => 'Sencillo';

  @override
  String get flow_r1ToneCasual => 'Informal';

  @override
  String get flow_r1TonePidgin => 'Pidgin';

  @override
  String get flow_r1FoundMyselfToggle => 'Añadir: «Lo encontré yo solo. Pensé que estaría bien.»';

  @override
  String get flow_r1PreviewTitle => 'Lo que verá tu pareja';

  @override
  String flow_r1PreviewTitleNamed(String name) {
    return 'Lo que verá $name';
  }

  @override
  String get flow_r1Making => 'Creando tu invitación';

  @override
  String get flow_r1CodePending => '(tu código)';

  @override
  String get flow_r1SendWhatsApp => 'Enviar por WhatsApp';

  @override
  String get flow_r1ShareOther => 'Compartir de otra forma';

  @override
  String get flow_r1ShowQr => 'Mostrar código QR';

  @override
  String get flow_r1CopyCode => 'Copiar código';

  @override
  String get flow_r1CodeCopied => 'Código copiado.';

  @override
  String get flow_r1QrTitle => 'Tu código de invitación';

  @override
  String get flow_r1QrSemantics => 'Un código QR con el enlace de tu invitación';

  @override
  String flow_inviteCodeSemantics(String code) {
    return 'Código de invitación $code';
  }

  @override
  String flow_ri3Title(String name) {
    return '¿Unirte a $name?';
  }

  @override
  String get flow_ri3TitleUnnamed => '¿Unirte a tu pareja?';

  @override
  String flow_ri3Body(String name) {
    return '$name te invitó a un espacio privado en Attune.';
  }

  @override
  String get flow_ri3BodyUnnamed => 'Tu pareja te invitó a un espacio privado en Attune.';

  @override
  String flow_ri3Button(String name) {
    return 'Unirme a $name';
  }

  @override
  String get flow_ri3ButtonUnnamed => 'Unirme';

  @override
  String get flow_joinOtherWay => '¿No es lo que esperabas? Elige otra forma de usar Attune';

  @override
  String get flow_joinEnterAgain => 'Introducir el código de nuevo';

  @override
  String get flow_joinExpiredTitle => 'Esta invitación ha caducado.';

  @override
  String flow_joinExpired(String name) {
    return 'Pídele a $name que te envíe una nueva.';
  }

  @override
  String get flow_joinExpiredUnnamed => 'Pídele a la persona que te la envió que te mande una nueva.';

  @override
  String flow_joinAskWhatsApp(String name) {
    return 'Pedírselo a $name por WhatsApp';
  }

  @override
  String get flow_joinAskWhatsAppUnnamed => 'Pedirlo por WhatsApp';

  @override
  String flow_joinExpiredMessage(String name) {
    return 'Hola, $name. Mi invitación de Attune ha caducado. ¿Me puedes enviar una nueva?';
  }

  @override
  String get flow_joinExpiredMessageUnnamed => 'Hola. Mi invitación de Attune ha caducado. ¿Me puedes enviar una nueva?';

  @override
  String get flow_joinChecking => 'Comprobando tu invitación';

  @override
  String flow_linkedTitle(String couple) {
    return 'Te damos la bienvenida, $couple';
  }

  @override
  String flow_linkedBody(String name) {
    return 'Tu espacio privado con $name está abierto.';
  }

  @override
  String get flow_linkedBodyUnnamed => 'Tu espacio privado con tu pareja está abierto.';

  @override
  String flow_pushAskR4(String name) {
    return 'Recibe un aviso cuando $name te escriba';
  }

  @override
  String get flow_pushAskR4Unnamed => 'Recibe un aviso cuando tu pareja te escriba';

  @override
  String get flow_inviteErrorNotPossible => 'No pudimos crear tu invitación. Si crees que es un error, contacta con soporte.';

  @override
  String get flow_guideWaitLine => 'Te sugeriremos un espacio privado de reflexión si esto tarda un poco.';

  @override
  String get flow_guideReflectTitle => 'Un espacio privado mientras esperas';

  @override
  String get flow_guideReflectBody => 'Tus reflexiones son privadas, solo para ti.';

  @override
  String get flow_guideOpenJournal => 'Abrir tu diario';

  @override
  String get flow_guideWeekTitle => 'Ha pasado una semana';

  @override
  String flow_guideWeekBody(String name) {
    return 'Tu invitación a $name ha cumplido su semana. ¿Qué quieres hacer?';
  }

  @override
  String get flow_guideWeekBodyUnnamed => 'Tu invitación a tu pareja ha cumplido su semana. ¿Qué quieres hacer?';

  @override
  String get flow_guideKeepWaiting => 'Seguir esperando';

  @override
  String get flow_guideSendNew => 'Enviar una invitación nueva';

  @override
  String get flow_guideSendNewHelper => 'Envíala al mismo número o a otro distinto.';

  @override
  String get flow_guideOnMyOwn => 'Usar Attune por mi cuenta por ahora';

  @override
  String flow_day30(String name) {
    return '¿Quieres enviar una invitación nueva a $name?';
  }

  @override
  String get flow_day30Unnamed => '¿Quieres enviar una invitación nueva a tu pareja?';

  @override
  String get flow_day30Dismiss => 'Descartar';

  @override
  String get flow_r3SendAgain => 'Enviar de nuevo';

  @override
  String flow_invitePartnerNamed(String name) {
    return 'Invitar a $name';
  }

  @override
  String get aboutUs_title => 'Sobre nosotros';

  @override
  String aboutUs_step(int step, int total) {
    return '$step de $total';
  }

  @override
  String aboutUs_stepSemantics(int step, int total) {
    return 'Pregunta $step de $total';
  }

  @override
  String get aboutUs_skip => 'Omitir';

  @override
  String get aboutUs_done => 'Listo';

  @override
  String get aboutUs_save => 'Guardar';

  @override
  String get aboutUs_saving => 'Guardando…';

  @override
  String get aboutUs_saved => 'Guardado';

  @override
  String get aboutUs_moreAboutBody => 'Cualquiera de los dos puede cambiar esto. Nunca se usa para puntuarlos ni clasificarlos.';

  @override
  String aboutUs_moreAboutDraft(String name) {
    return 'Antes de que $name se una, tus respuestas son un borrador que solo tú puedes ver. Cuando $name se una, tus respuestas pasarán a ser su Sobre nosotros compartido.';
  }

  @override
  String get aboutUs_moreAboutDraftUnnamed => 'Antes de que tu pareja se una, tus respuestas son un borrador que solo tú puedes ver. Cuando tu pareja se una, tus respuestas pasarán a ser su Sobre nosotros compartido.';

  @override
  String get aboutUs_stageQuestion => '¿Qué los describe mejor ahora mismo?';

  @override
  String get aboutUs_stageDating => 'Saliendo juntos';

  @override
  String get aboutUs_stageEngaged => 'Comprometidos';

  @override
  String get aboutUs_stageMarried => 'Casados';

  @override
  String get aboutUs_stageOther => 'Otra cosa';

  @override
  String get aboutUs_stageEngagedHelper => 'Planean casarse, incluido el tiempo después de la petición de mano y antes de la boda.';

  @override
  String get aboutUs_stageMarriedHelper => 'Cualquier tipo de matrimonio: tradicional, religioso o civil.';

  @override
  String get aboutUs_stageWordsLabel => 'Con tus propias palabras';

  @override
  String get aboutUs_sinceQuestion => '¿Cuándo empezaron a estar juntos?';

  @override
  String get aboutUs_sinceWhy => 'Para que podamos recordar su aniversario. Si no estás seguro de la fecha exacta, elige una cercana a algo memorable de aquella época.';

  @override
  String get aboutUs_monthLabel => 'Mes';

  @override
  String get aboutUs_yearLabel => 'Año';

  @override
  String get aboutUs_dayLabel => 'Día';

  @override
  String get aboutUs_monthOptional => 'Mes (opcional)';

  @override
  String get aboutUs_dayOptional => 'Día (opcional)';

  @override
  String get aboutUs_notSure => 'No estoy seguro';

  @override
  String get aboutUs_sinceChoose => 'Elegir una fecha';

  @override
  String aboutUs_togetherYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get aboutUs_togetherToday => 'Empezando hoy';

  @override
  String aboutUs_anniversaryIn(String span) {
    return 'Su próximo aniversario es dentro de $span';
  }

  @override
  String get aboutUs_anniversaryIsToday => 'Su aniversario es hoy';

  @override
  String get aboutUs_stageCheerDating => 'Conocerse es una aventura en sí misma.';

  @override
  String get aboutUs_stageCheerEngaged => 'Una promesa hecha. Por el camino que viene.';

  @override
  String get aboutUs_stageCheerMarried => 'Dos vidas, una historia. Por cada capítulo.';

  @override
  String get aboutUs_stageCheerOther => 'Cada relación es su propia historia. La suya también.';

  @override
  String get aboutUs_livingCheerTogether => 'Compartir un hogar y todos los momentos cotidianos que hay en él.';

  @override
  String get aboutUs_livingCheerNearby => 'Cerca, con un poco de espacio propio.';

  @override
  String get aboutUs_livingCheerFar => 'A kilómetros de distancia, y aun así cerca.';

  @override
  String get aboutUs_cheerNew => 'Toda historia empieza en algún lugar. Por la suya.';

  @override
  String get aboutUs_cheerYears => 'Miren cuánto han avanzado juntos.';

  @override
  String get aboutUs_cheerFive => 'Años de elegirse el uno al otro.';

  @override
  String get aboutUs_cheerDecade => 'Una década y más. Eso merece celebrarse.';

  @override
  String get aboutUs_sinceSuggestions => 'Fechas sugeridas';

  @override
  String get aboutUs_errorFuture => 'Esa fecha está en el futuro.';

  @override
  String get aboutUs_errorNoSuchDate => 'Revisa el día y el mes.';

  @override
  String get aboutUs_errorNeedsYear => 'Elige un año.';

  @override
  String get aboutUs_marryQuestion => '¿En qué año se casaron?';

  @override
  String aboutUs_ceremonyN(int n) {
    return 'Ceremonia $n';
  }

  @override
  String get aboutUs_ceremonyLabelGroup => '¿Qué tipo de ceremonia? (opcional)';

  @override
  String get aboutUs_labelCustomary => 'Tradicional';

  @override
  String get aboutUs_labelChurch => 'Iglesia';

  @override
  String get aboutUs_labelMosque => 'Mezquita';

  @override
  String get aboutUs_labelCivil => 'Civil';

  @override
  String get aboutUs_labelOther => 'Otra';

  @override
  String get aboutUs_addCeremony => '¿Tuvieron más de una ceremonia? Añade otra';

  @override
  String get aboutUs_removeCeremony => 'Quitar esta ceremonia';

  @override
  String get aboutUs_livingQuestion => '¿Cómo viven?';

  @override
  String get aboutUs_livingTogether => 'Juntos';

  @override
  String get aboutUs_livingApartNearby => 'Separados, cerca';

  @override
  String get aboutUs_livingLongDistance => 'A distancia';

  @override
  String get aboutUs_livingWhy => 'Para que los planes, los mapas y los recordatorios se ajusten a cómo viven.';

  @override
  String get aboutUs_childrenQuestion => '¿Hay hijos en su vida en común?';

  @override
  String get aboutUs_childrenNo => 'No';

  @override
  String get aboutUs_childrenYes => 'Sí';

  @override
  String get aboutUs_childrenExpecting => 'Estamos esperando un bebé';

  @override
  String get aboutUs_childrenPreferNot => 'Prefiero no decirlo';

  @override
  String get aboutUs_childrenWhy => 'Para que las ideas y los recordatorios se ajusten a su familia.';

  @override
  String get aboutUs_anniversaryQuestion => '¿Quieren que les recordemos su aniversario?';

  @override
  String get aboutUs_anniversarySwitch => 'Recordárnoslo';

  @override
  String get aboutUs_anniversaryTogether => 'El día en que empezaron a estar juntos';

  @override
  String aboutUs_anniversaryCeremony(String label, String year) {
    return 'Ceremonia $label, $year';
  }

  @override
  String aboutUs_anniversaryCeremonyPlain(String year) {
    return 'Ceremonia, $year';
  }

  @override
  String get aboutUs_anniversaryWhatDay => '¿Qué día fue?';

  @override
  String get aboutUs_rowSince => 'Juntos desde';

  @override
  String get aboutUs_rowStage => 'Su relación';

  @override
  String get aboutUs_rowCeremonies => 'Sus ceremonias';

  @override
  String get aboutUs_rowLiving => 'Cómo viven';

  @override
  String get aboutUs_rowChildren => 'Hijos';

  @override
  String get aboutUs_rowAnniversary => 'Recordatorio de aniversario';

  @override
  String get aboutUs_notAnswered => 'Aún sin responder';

  @override
  String get aboutUs_anniversaryOff => 'Desactivado';

  @override
  String aboutUs_ceremonyLine(String label, String year) {
    return '$label, $year';
  }

  @override
  String aboutUs_changedBy(String name) {
    return 'Cambiado por $name';
  }

  @override
  String get aboutUs_changedByYou => 'Cambiado por ti';

  @override
  String get aboutUs_changedByPartner => 'Cambiado por tu pareja';

  @override
  String get aboutUs_footer => 'Cualquiera de los dos puede cambiar esto. Nunca se usa para puntuarlos ni clasificarlos.';

  @override
  String aboutUs_readOnlyUntil(String date) {
    return 'Puedes leer esto hasta el $date.';
  }

  @override
  String get aboutUs_pendingSync => 'Guardado en este teléfono. Se compartirá cuando vuelvas a tener conexión.';

  @override
  String get aboutUs_loadFailed => 'No pudimos cargar Sobre nosotros. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get aboutUs_answerQuestions => 'Responder algunas preguntas';

  @override
  String get aboutUs_rowEditHint => 'Cambiar';

  @override
  String get aboutUs_errorAnniversaryNeedsDay => 'Tu recordatorio de aniversario necesita la fecha completa. Elige el día o desactiva primero el recordatorio.';

  @override
  String get aboutUs_errorReadOnly => 'Sobre nosotros no se puede cambiar ahora mismo.';

  @override
  String get aboutUs_errorWordsTooLong => 'Usa 40 caracteres o menos.';

  @override
  String get aboutUs_cardTitle => 'Sobre nosotros';

  @override
  String aboutUs_cardBody(String name) {
    return 'Unas preguntas sencillas sobre ustedes dos. Puedes omitir cualquiera. $name verá tus respuestas cuando se una.';
  }

  @override
  String get aboutUs_cardBodyUnnamed => 'Unas preguntas sencillas sobre ustedes dos. Puedes omitir cualquiera. Tu pareja verá tus respuestas cuando se una.';

  @override
  String aboutUs_chatCardBody(String couple) {
    return 'Unas respuestas rápidas para que los planes, los recordatorios y las ideas se ajusten a $couple.';
  }

  @override
  String get aboutUs_chatCardBodyUnnamed => 'Unas respuestas rápidas para que los planes, los recordatorios y las ideas se ajusten a su relación.';

  @override
  String get aboutUs_chatCardHidden => 'Oculto. Sobre nosotros sigue en Ajustes, en Su relación.';

  @override
  String get aboutUs_settingsSubtitle => 'Cuándo empezaron, dónde viven y más';

  @override
  String get aboutUs_reminderFollows => 'Este recordatorio sigue a Sobre nosotros';

  @override
  String get aboutUs_reminderChange => 'Cambiar en Sobre nosotros';

  @override
  String get aboutUs_reminderStopTitle => 'Tu recordatorio de aniversario se detendrá';

  @override
  String get aboutUs_reminderStopBody => 'Sigue la fecha de esta ceremonia. Puede seguir en su lugar el día en que empezaron a estar juntos.';

  @override
  String get aboutUs_reminderStopOff => 'Desactivarlo';

  @override
  String get aboutUs_reminderOffline => 'No pudimos comprobar este recordatorio. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get aboutUs_reminderTimes => 'Horas y nota del recordatorio';

  @override
  String get aboutUs_reminderLocked => 'Su fecha, título y tipo siguen a Sobre nosotros.';

  @override
  String get aboutUs_anniversaryHandMade => 'Ya tienes un recordatorio de aniversario, así que no añadiremos otro.';

  @override
  String get flow_dormantTitle => 'Te damos la bienvenida a Attune';

  @override
  String get flow_dormantBody => 'Vamos a configurar tu cuenta.';

  @override
  String get flow_dormantNew => 'Soy nuevo en Attune';

  @override
  String get flow_dormantUsedBefore => '¿Ya usaste Attune antes con este número? Contacta con soporte';

  @override
  String get flow_dormantFailed => 'No pudimos conectar con Attune. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get flow_dormantTryLater => 'Demasiados intentos. Inténtalo de nuevo dentro de una hora.';

  @override
  String get flow_dormantExpired => 'Tardaste demasiado. Introduce tu número de nuevo.';

  @override
  String get flow_freshStartTitle => 'Un código más para terminar';

  @override
  String flow_freshStartBody(String phone) {
    return 'Enviaremos un código nuevo al $phone.';
  }

  @override
  String get flow_freshStartSend => 'Enviar código';

  @override
  String get flow_dobSettingsTitle => 'Fecha de nacimiento';

  @override
  String get flow_dobSettingsSubtitle => 'Solo se muestra tu edad, nunca la fecha';

  @override
  String flow_dobSettingsAge(int age) {
    return 'Tu edad: $age';
  }

  @override
  String get flow_dobSettingsNoAge => 'Aún no tenemos tu fecha de nacimiento.';

  @override
  String flow_dobSettingsFixUntil(String date) {
    return 'Si es incorrecta, puedes corregirla una vez, hasta el $date.';
  }

  @override
  String get flow_dobSettingsContact => 'Para cambiarla, contacta con soporte.';

  @override
  String get flow_dobSettingsFix => 'Corregir un error';

  @override
  String get flow_dobFixTitle => 'Corrige tu fecha de nacimiento';

  @override
  String get flow_dobFixSaved => 'Guardado.';

  @override
  String get flow_dobSettingsLoadFailed => 'No pudimos cargarlo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get support_childReportTitle => 'Informar de una preocupación sobre un menor';

  @override
  String get support_childReportSubtitle => 'Una persona de nuestro equipo lee cada informe';

  @override
  String get support_childReportBody => 'Cuéntanos qué viste y dónde. Una persona de nuestro equipo lee cada informe. Si un menor está en peligro ahora mismo, llama al número de emergencias de tu país.';

  @override
  String get support_childReportWhere => '¿Dónde lo viste?';

  @override
  String get support_childReportChat => 'Chat';

  @override
  String get support_childReportStories => 'Historias';

  @override
  String get support_childReportOpinions => 'Opiniones';

  @override
  String get support_childReportDating => 'Citas';

  @override
  String get support_childReportElsewhere => 'En otro lugar';

  @override
  String get support_childReportDetails => '¿Qué viste?';

  @override
  String get support_childReportNoScreenshot => 'Por favor, no hagas capturas de pantalla, no guardes ni reenvíes nada de lo que viste. Dinos dónde está y nosotros lo encontraremos.';

  @override
  String support_childReportCount(int count, int max) {
    return '$count de $max';
  }

  @override
  String get support_childReportSend => 'Enviar informe';

  @override
  String get support_childReportThanks => 'Gracias. Hemos recibido tu informe.';

  @override
  String support_childReportLimit(String email) {
    return 'Hoy has enviado 5 informes. Para contarnos más, escribe a $email.';
  }

  @override
  String get support_childReportFailed => 'No pudimos enviarlo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get support_childReportDone => 'Listo';

  @override
  String get support_childReportTooLong => 'Es demasiado largo. Usa 2000 caracteres o menos.';

  @override
  String support_childReportInvalid(String email) {
    return 'No pudimos enviarlo tal como está escrito. Acórtalo e inténtalo de nuevo, o escribe a $email.';
  }

  @override
  String get support_resourcesTitle => 'Recursos de apoyo';

  @override
  String get support_resourcesIntro => 'Si algo no te parece seguro, estos contactos y recursos de planificación pueden serte útiles.';

  @override
  String get support_resourcesNoEmergencyService => 'Attune no puede evaluar una emergencia ni contactar con ayuda por ti.';

  @override
  String get support_quickExit => 'Salida rápida';

  @override
  String get support_quickExitHowTitle => 'Cómo funciona Salir ahora';

  @override
  String get support_quickExitHow => 'Attune se cubre al instante. Detrás de la cubierta, borra lo que guarda en este teléfono: el widget de la pantalla de inicio y el plan de la pantalla de bloqueo, los mapas y chinchetas guardados, y las imágenes de las historias. La próxima vez que se abra Attune, te pedirá tu PIN de seguridad si has configurado uno. En Android, Attune también se cierra. En un iPhone, desliza hacia arriba para salir.';

  @override
  String get support_quickExitBody => 'Toca para salir de la app y mostrar una pantalla neutra.';

  @override
  String get support_exitNow => 'Salir ahora';

  @override
  String get support_notNow => 'No es relevante ahora mismo';

  @override
  String support_helpFor(String country) {
    return 'Ayuda para $country';
  }

  @override
  String get support_changeCountry => 'Cambiar';

  @override
  String support_changeCountryLabel(String country) {
    return 'Cambiar país. Ahora se muestra $country';
  }

  @override
  String get support_chooseCountry => 'Elige tu país para ver la ayuda cercana.';

  @override
  String get support_chooseCountryButton => 'Elegir un país';

  @override
  String get support_loading => 'Buscando ayuda cerca de ti';

  @override
  String get support_emergencyHeading => 'En una emergencia';

  @override
  String get support_anywhereHeading => 'En cualquier parte del mundo';

  @override
  String get support_categoryEmergency => 'Emergencia';

  @override
  String get support_categoryDv => 'Violencia doméstica';

  @override
  String get support_categoryCrisis => 'Alguien con quien hablar ahora';

  @override
  String get support_categorySexualAssault => 'Agresión sexual';

  @override
  String get support_categorySextortion => 'Amenazas de difundir imágenes';

  @override
  String get support_categoryChildSafety => 'Un menor en riesgo';

  @override
  String get support_categoryYouth => 'Para jóvenes';

  @override
  String get support_categoryLgbtqLegal => 'Ayuda LGBTQ+ y legal';

  @override
  String get support_categoryGrief => 'Duelo';

  @override
  String get support_categoryPerinatal => 'Embarazo y posparto';

  @override
  String get support_categoryAddiction => 'Alcohol, drogas y juego';

  @override
  String get support_categoryFinancialControl => 'Dinero y control';

  @override
  String get support_notPolice => 'No es la policía';

  @override
  String get support_police => 'Policía';

  @override
  String support_call(String number) {
    return 'Llamar al $number';
  }

  @override
  String support_text(String number) {
    return 'Enviar un SMS al $number';
  }

  @override
  String get support_whatsapp => 'WhatsApp';

  @override
  String get support_website => 'Sitio web';

  @override
  String support_callConfirmTitle(String number) {
    return '¿Llamar al $number?';
  }

  @override
  String get support_callConfirmBody => 'Las llamadas pueden aparecer en el historial de llamadas de tu teléfono.';

  @override
  String get support_callConfirmCall => 'Llamar';

  @override
  String support_textConfirmTitle(String number) {
    return '¿Enviar un SMS al $number?';
  }

  @override
  String get support_textConfirmBody => 'Los mensajes pueden quedarse en tu teléfono.';

  @override
  String support_linkConfirmTitle(String site) {
    return '¿Abrir $site?';
  }

  @override
  String get support_linkConfirmBody => 'Puede aparecer en el historial de tu navegador.';

  @override
  String get support_open => 'Abrir';

  @override
  String get support_cancel => 'Cancelar';

  @override
  String support_unsupported(String country) {
    return 'Aún no tenemos una lista verificada para $country.';
  }

  @override
  String support_noFocusList(String country) {
    return 'Aún no tenemos una lista verificada para esto en $country.';
  }

  @override
  String get support_findHelpline => 'Buscar una línea de ayuda';

  @override
  String get support_localEmergency => 'En una emergencia, llama al número de emergencias de tu país.';

  @override
  String get support_griefTitle => 'Apoyo en el duelo';

  @override
  String get support_youthTitle => 'Apoyo para jóvenes';

  @override
  String get support_writeInJournal => 'Escribe sobre ello en tu diario';

  @override
  String get support_settingsTitle => 'Buscar apoyo';

  @override
  String get support_settingsSubtitle => 'Líneas de ayuda de donde estás';

  @override
  String get support_cannotOpen => 'No se abrió aquí. Prueba desde otro teléfono o un ordenador.';

  @override
  String get flow_healingChoiceTitle => '¿Qué pasó?';

  @override
  String get flow_healingBreakup => 'Una ruptura';

  @override
  String get flow_healingLoss => 'Murió alguien a quien quiero';

  @override
  String get support_whatsappConfirmBody => 'El chat puede quedarse en WhatsApp en tu teléfono.';

  @override
  String get support_back => 'Atrás';

  @override
  String get opinions_filterContactInfo => 'Los números de teléfono, correos, enlaces y nombres de usuario no pueden ir en Opiniones. Pueden identificarte a ti o a otra persona. Quítalo y publica de nuevo.';

  @override
  String get opinions_filterSlur => 'Esto incluye una palabra que ataca a las personas por lo que son. Opiniones no lo permite.';

  @override
  String get opinions_filterExplicit => 'Opiniones no permite contenido sexual. Puedes describir lo que pasó sin palabras explícitas.';

  @override
  String get opinions_filterQuoted => 'El comentario al que respondes no se puede citar en Opiniones. Tus propias palabras sí. Cierra la respuesta y publica de nuevo.';

  @override
  String get opinions_filterPollOption => 'Está en una de las opciones de tu encuesta.';

  @override
  String get support_needSupportNow => '¿Necesitas apoyo ahora?';

  @override
  String get opinions_reportAtRisk => 'Alguien puede estar en peligro';

  @override
  String get opinions_atRiskThanks => 'Gracias. Una persona de nuestro equipo lo revisará pronto. Si alguien está en peligro ahora mismo, llama al número de emergencias de tu país.';

  @override
  String get opinions_atRiskSeeNumbers => 'Ver números de emergencia';

  @override
  String get opinions_atRiskClose => 'Cerrar';

  @override
  String get opinions_reportFailed => 'No se pudo enviar tu denuncia. Inténtalo de nuevo.';

  @override
  String get opinions_reportSent => 'Gracias. Tu denuncia se ha enviado.';

  @override
  String get opinions_reportSending => 'Enviando tu denuncia';

  @override
  String get journal_supportCardBody => 'Si ahora mismo todo te pesa, no tienes que cargar con ello solo. Hay apoyo disponible si lo quieres.';

  @override
  String get journal_supportSeeSupport => 'Ver apoyo';

  @override
  String get journal_supportNotNow => 'Ahora no';

  @override
  String get journal_supportPatternsAway => 'Los patrones volverán a mostrarse aquí más adelante';

  @override
  String get journal_supportPatternsAwayBody => 'Tus entradas están guardadas y siguen siendo privadas, solo para ti.';

  @override
  String get journalPurpose_title => '¿Para qué te gustaría usar este diario?';

  @override
  String get journalPurpose_hint => 'Tu primera entrada empezará con una pregunta que encaje. Nada de esto se comparte.';

  @override
  String get journalPurpose_understand => 'Para entenderme';

  @override
  String get journalPurpose_workThrough => 'Para trabajar algo que me pasa';

  @override
  String get journalPurpose_patterns => 'Para notar mis patrones';

  @override
  String get journalPurpose_skip => 'Omitir';

  @override
  String get journalStart_title => 'Desde dónde empiezas';

  @override
  String get journalStart_bodyNone => 'Un cuestionario corto puede darle un punto de partida a tus patrones. Depende de ti.';

  @override
  String get journalStart_bodySome => 'A partir de tus cuestionarios.';

  @override
  String get journalStart_lovingOffer => 'Lo que se siente como amor';

  @override
  String get journalStart_lovingOfferHint => 'Cinco valoraciones, menos de un minuto';

  @override
  String get journalStart_attachmentOffer => 'Estilo de apego';

  @override
  String get journalStart_attachmentOfferHint => '25 preguntas, unos 5 minutos';

  @override
  String journalStart_lovingLine(String ways) {
    return 'Lo que se siente como amor para ti: $ways.';
  }

  @override
  String journalStart_lovingLineLittle(String ways) {
    return 'Lo que se siente como amor para ti, un poco: $ways.';
  }

  @override
  String journalStart_attachmentLine(String sentence) {
    return 'Cómo sueles conectar: $sentence';
  }

  @override
  String get journalStart_seeMore => 'Ver más';

  @override
  String get journalStart_loading => 'Cargando desde dónde empiezas';

  @override
  String get dating_gentleWaitTitle => 'Antes de empezar';

  @override
  String dating_gentleWaitBody(String endDate, String openDate) {
    return 'Tu relación en Attune terminó el $endDate. Citas se abre para ti el $openDate, cuando se cierre su espacio compartido. Si los dos lo cierran antes, Citas se abre entonces.';
  }

  @override
  String get dating_gentleWaitNotJudgement => 'Esta pausa se debe a que tu relación terminó aquí. No es un juicio sobre ti.';

  @override
  String get dating_gentleWaitQuestionsTitle => 'Tres preguntas, solo para ti';

  @override
  String get dating_gentleWaitQuestionsHint => 'Solo tú puedes verlas y nada se puntúa.';

  @override
  String get dating_gentleWaitQuestion1 => '¿Qué quieres llevar contigo a tu próxima relación?';

  @override
  String get dating_gentleWaitQuestion2 => '¿Qué esperas ahora?';

  @override
  String get dating_gentleWaitQuestion3 => '¿Cómo sabrás si necesitas más tiempo?';

  @override
  String dating_gentleWaitAnswerCount(int count, int max) {
    return '$count de $max caracteres';
  }

  @override
  String get dating_gentleWaitSave => 'Guardar mis respuestas';

  @override
  String get dating_gentleWaitSaved => 'Tus respuestas están guardadas.';

  @override
  String get dating_gentleWaitHealing => 'Sanación está aquí si la quieres. Está para ayudar y nunca es obligatoria.';

  @override
  String get dating_gentleWaitSetUp => 'Configurar Citas ahora';

  @override
  String get dating_offline => 'Estás sin conexión. Citas necesita conexión.';

  @override
  String get dating_connectToSave => 'Conéctate para guardar esta respuesta.';

  @override
  String get dating_errorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get dating_retry => 'Reintentar';

  @override
  String get dating_gentleWaitClear => 'Borrar mis respuestas';

  @override
  String get dating_gentleWaitCleared => 'Tus respuestas se han borrado.';

  @override
  String get dating_gentleWaitBusy => 'Esto está tardando un poco más de lo habitual. Tus respuestas siguen aquí, así que inténtalo de nuevo en un momento.';

  @override
  String get dating_busy => 'Esto está tardando un poco más de lo habitual. Inténtalo de nuevo en un momento.';

  @override
  String get dating_gentleWaitClearBusy => 'Esto está tardando un poco más de lo habitual. Intenta borrarlas de nuevo en un momento.';

  @override
  String dating_gentleWaitBodyNoShortcut(String endDate, String openDate) {
    return 'Tu relación en Attune terminó el $endDate. Citas se abre para ti el $openDate.';
  }

  @override
  String get dating_unlockButton => 'Introducir mi PIN';

  @override
  String get dating_sectionReverify => 'Confirma que eres tú en este teléfono para ver Citas.';

  @override
  String get dating_gentleWaitNotEligible => 'Citas no está disponible en esta cuenta ahora mismo, así que tus respuestas no se guardaron.';

  @override
  String get dating_countryUk => 'el Reino Unido';

  @override
  String dating_countryWithRegions(String country, String regions) {
    return '$country ($regions)';
  }

  @override
  String dating_sectionNotOpen(String country) {
    return 'Citas aún no está disponible en $country.';
  }

  @override
  String dating_sectionRegionOpenOnly(String regions) {
    return 'Por ahora, Citas está disponible en $regions.';
  }

  @override
  String get dating_tellMe => 'Avísame cuando esté disponible';

  @override
  String dating_tellMeRegion(String region) {
    return 'Avísame cuando esté disponible en $region';
  }

  @override
  String get dating_tellMeDone => 'Te avisaremos. Puedes desactivarlo en Ajustes.';

  @override
  String get dating_tellMeOff => 'Desactivar esto';

  @override
  String dating_notOpenTitle(String country) {
    return 'Citas aún no está disponible en $country';
  }

  @override
  String dating_notOpenBody(String countries) {
    return 'Attune abre Citas país por país, para poder mantenerlo seguro y bien cuidado. Ahora está disponible en $countries.';
  }

  @override
  String dating_notOpenRegionTitle(String regions) {
    return 'Por ahora, Citas está disponible en $regions';
  }

  @override
  String get dating_notOpenRegionBody => 'Abriremos otras regiones en cuanto podamos cuidarlas bien.';

  @override
  String get dating_justForMe => 'Usar Attune solo para mí';

  @override
  String get dating_sectionNotStarted => 'Conoce a unas pocas personas al día. Solo cuando es mutuo.';

  @override
  String get dating_sectionFinish => 'Terminar de configurar Citas';

  @override
  String dating_sectionFirstDrop(String date, String time) {
    return 'Tus primeras presentaciones llegan el $date a las $time.';
  }

  @override
  String get dating_sectionActive => 'Citas está activado. Tus presentaciones aparecerán aquí.';

  @override
  String get dating_sectionPaused => 'Citas está en pausa. Nadie nuevo te ve.';

  @override
  String get dating_resume => 'Reanudar';

  @override
  String get dating_sectionPausedRelationship => 'Citas está en pausa mientras tengas un espacio compartido en Attune.';

  @override
  String dating_sectionSameGenderNote(String country) {
    return 'Las presentaciones entre personas del mismo género no están disponibles ahora en $country. Hemos quitado esa opción de tu perfil.';
  }

  @override
  String get dating_why => '¿Por qué?';

  @override
  String dating_whyBody(String country) {
    return 'En $country, las relaciones entre personas del mismo género pueden conllevar riesgos legales, y se ha atacado a personas a través de apps de citas, incluso por parte de gente que conocían. Hasta que podamos proteger bien a las personas aquí, Attune solo presenta hombres y mujeres entre sí. Nada de lo que elijas aquí se guarda a menos que continúes. Volveremos a revisarlo después de recibir asesoramiento legal y de hablar con grupos locales.';
  }

  @override
  String get dating_close => 'Cerrar';

  @override
  String get dating_chooseAgain => 'Elegir de nuevo';

  @override
  String get dating_sectionAway => 'Citas está oculto mientras estás fuera.';

  @override
  String get dating_sectionRestricted => 'Tu cuenta de Citas está restringida. El resto de Attune funciona como siempre.';

  @override
  String get dating_sectionHold => 'Tu perfil de Citas está en pausa mientras investigamos algo.';

  @override
  String get dating_sectionAgeReview => 'Necesitamos confirmar tu edad antes de que puedas usar Citas.';

  @override
  String get dating_sectionUnavailable => 'Citas no está disponible en esta cuenta ahora mismo.';

  @override
  String get dating_sectionLockedLabel => 'Citas, bloqueado';

  @override
  String get dating_settingsTitle => 'Ajustes de Citas';

  @override
  String get dating_settingsNotice => 'Avísame cuando se abra Citas';

  @override
  String get dating_settingsClearReflection => 'Borrar mis respuestas a las tres preguntas';

  @override
  String get dating_errorPathNotDating => 'Elige Citas en Cómo usas Attune para continuar.';

  @override
  String get dating_openHowYouUse => 'Cómo usas Attune';

  @override
  String get dating_errorResumeGates => 'Citas no se puede reanudar en esta cuenta ahora mismo.';

  @override
  String get dating_errorConsent => 'Acepta de nuevo los términos de Citas para continuar.';

  @override
  String get dating_errorIncomplete => 'Primero termina de configurar Citas.';

  @override
  String get dating_errorRateLimited => 'Has hecho esto muchas veces hoy. Inténtalo de nuevo mañana.';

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
  String get dating_side_gh_tema => 'Tema y Ashaiman';

  @override
  String get dating_side_gh_kumasi => 'Kumasi';

  @override
  String get dating_side_gh_outside_kumasi => 'Fuera de Kumasi';

  @override
  String get dating_region_gb_tlc => 'Noreste';

  @override
  String get dating_region_gb_tld => 'Noroeste';

  @override
  String get dating_region_gb_tle => 'Yorkshire y Humber';

  @override
  String get dating_region_gb_tlf => 'Midlands del Este';

  @override
  String get dating_region_gb_tlg => 'Midlands del Oeste';

  @override
  String get dating_region_gb_tlh => 'Este de Inglaterra';

  @override
  String get dating_region_gb_tli => 'Londres';

  @override
  String get dating_region_gb_tlj => 'Sudeste';

  @override
  String get dating_region_gb_tlk => 'Suroeste';

  @override
  String get dating_region_gb_tll => 'Gales';

  @override
  String get dating_region_gb_tlm => 'Escocia';

  @override
  String get dating_region_gb_tln => 'Irlanda del Norte';

  @override
  String get dating_noticeNotEligible => 'No podemos configurar esto en esta cuenta.';

  @override
  String get dating_faith_christian => 'Cristiana';

  @override
  String get dating_faith_muslim => 'Musulmana';

  @override
  String get dating_faith_traditional => 'Tradicional';

  @override
  String get dating_faith_hindu => 'Hindú';

  @override
  String get dating_faith_sikh => 'Sij';

  @override
  String get dating_faith_jewish => 'Judía';

  @override
  String get dating_faith_buddhist => 'Budista';

  @override
  String get dating_faith_other => 'Otra';

  @override
  String get dating_faith_none => 'Ninguna';

  @override
  String get dating_faith_prefer_not_to_say => 'Prefiero no decirlo';

  @override
  String get dating_denomination_catholic => 'Católica';

  @override
  String get dating_denomination_anglican => 'Anglicana';

  @override
  String get dating_denomination_methodist => 'Metodista';

  @override
  String get dating_denomination_presbyterian => 'Presbiteriana';

  @override
  String get dating_denomination_pentecostal_charismatic => 'Pentecostal o carismática';

  @override
  String get dating_denomination_seventh_day_adventist => 'Adventista del Séptimo Día';

  @override
  String get dating_denomination_other_christian => 'Otra cristiana';

  @override
  String get dating_denomination_church_of_england_anglican => 'Iglesia de Inglaterra o anglicana';

  @override
  String get dating_denomination_orthodox => 'Ortodoxa';

  @override
  String dating_stepOf(int n, int total) {
    return 'Paso $n de $total';
  }

  @override
  String get dating_skip => 'Omitir';

  @override
  String get dating_continue => 'Continuar';

  @override
  String get dating_notAvailableHere => 'Esta opción no está disponible aquí.';

  @override
  String get dating_contactFilter => 'Los datos de contacto no pueden ir en tu perfil. Pueden intercambiarlos en un chat cuando los dos estén listos.';

  @override
  String get dating_kindnessFilter => 'Por favor, reformula esto para que sea amable con todos.';

  @override
  String get dating_countryChangeLimited => 'Puedes cambiar tu país de Citas una vez cada 30 días.';

  @override
  String get dating_howTitle => 'Cómo funciona Citas';

  @override
  String get dating_how1 => 'Hasta 3 presentaciones al día, a la hora que elijas.';

  @override
  String get dating_how2 => 'Decir «Me interesa» es privado. Solo hay match cuando a los dos les interesa.';

  @override
  String get dating_how3 => 'Los chats de Citas están separados del resto de Attune. Los números de teléfono permanecen ocultos hasta que los dos decidan intercambiarlos.';

  @override
  String get dating_how4 => 'Antes de tu primera presentación, un breve selfi en vídeo comprueba tu edad y que las fotos son tuyas. El vídeo se elimina de inmediato.';

  @override
  String get dating_how5 => 'Añadirás al menos 2 fotos y responderás 2 preguntas cortas.';

  @override
  String dating_how6(String date) {
    return 'Tus primeras presentaciones pueden llegar a partir del $date.';
  }

  @override
  String dating_how7(String countries) {
    return 'Citas está disponible en $countries.';
  }

  @override
  String get dating_how8 => 'La configuración usa unos 15 MB de datos, sobre todo por la comprobación en vídeo.';

  @override
  String get dating_setUpLater => 'Configurar más tarde';

  @override
  String get dating_justMeDone => 'Estás en «Solo para mí».';

  @override
  String get dating_undo => 'Deshacer';

  @override
  String get dating_lookingTitle => '¿Qué buscas?';

  @override
  String get dating_intentMarriage => 'Matrimonio';

  @override
  String get dating_intentCommitted => 'Una relación comprometida';

  @override
  String get dating_intentCompanionship => 'Compañía, a mi ritmo';

  @override
  String get dating_intentNotSure => 'Aún no lo sé';

  @override
  String get dating_timelineQ => '¿Cuándo te gustaría casarte?';

  @override
  String get dating_timelineSoon => 'En el próximo año o dos';

  @override
  String get dating_timelineFew => 'En unos años';

  @override
  String get dating_timelineNone => 'Sin un plazo fijo';

  @override
  String get dating_timelineShow => 'Mostrar esto en mi perfil';

  @override
  String get dating_attestation => 'No estoy casado de ninguna forma (tradicional, religiosa o civil), no estoy separado de un cónyuge y no estoy en una relación.';

  @override
  String get dating_attestationHelper => 'Citas en Attune es para personas libres de empezar una relación.';

  @override
  String get dating_attestationError => 'Confirma que eres libre de empezar una relación.';

  @override
  String get dating_separatedLink => 'Estoy separado, pero no divorciado';

  @override
  String get dating_separatedSheet => 'Citas aún no está disponible para ti. Cuando tu divorcio sea definitivo, serás bienvenido aquí. Usar Attune solo para mí está disponible para ti ahora.';

  @override
  String get dating_marriedBefore => '¿Casado antes? (opcional)';

  @override
  String get dating_maritalNever => 'Nunca';

  @override
  String get dating_maritalDivorced => 'Divorciado';

  @override
  String get dating_maritalWidowed => 'Viudo';

  @override
  String get dating_maritalShow => 'Mostrar en mi perfil';

  @override
  String get dating_whereTitle => '¿Dónde estás?';

  @override
  String get dating_countryLabel => 'País';

  @override
  String get dating_regionLabel => 'Región';

  @override
  String get dating_countryNotListed => 'Mi país no aparece';

  @override
  String dating_regionClosed(String regions) {
    return 'Por ahora, Citas está disponible en $regions. Abriremos otras regiones en cuanto podamos cuidarlas bien.';
  }

  @override
  String dating_sideLabel(String region) {
    return '¿De qué lado de $region? (opcional)';
  }

  @override
  String get dating_sideEither => 'Cualquiera de los dos lados';

  @override
  String get dating_scopeQ => '¿A qué distancia te gustaría conocer gente?';

  @override
  String get dating_scopeSide => 'Mi lado';

  @override
  String get dating_scopeRegion => 'Mi región';

  @override
  String dating_scopeCountry(String country) {
    return 'Cualquier lugar de $country';
  }

  @override
  String get dating_abroadRow => 'También estoy abierto a personas de otros países';

  @override
  String get dating_abroadDisabled => 'Disponible cuando estés verificado y tu cuenta tenga 14 días.';

  @override
  String get dating_whereHelper => 'Nunca usamos tu ubicación exacta. Los demás solo ven tu región.';

  @override
  String get dating_search => 'Buscar';

  @override
  String get dating_choose => 'Elegir';

  @override
  String get dating_privacyTitle => 'Tus respuestas siguen siendo privadas';

  @override
  String get dating_privacyWhyHead => 'Por qué lo preguntamos';

  @override
  String get dating_privacyWhoHead => 'Quién ve qué';

  @override
  String get dating_privacyNeverHead => 'Lo que nunca hacemos';

  @override
  String get dating_privacyProtectedHead => 'Cómo se protege';

  @override
  String get dating_privacyLeavingHead => 'Si te vas';

  @override
  String get dating_privacyWhy => 'Las siguientes preguntas son sobre ti y sobre a quién te gustaría conocer. Usamos tus respuestas solo para presentarte a personas que también querrían conocerte.';

  @override
  String get dating_privacyWho => 'Nadie ve nunca a quién te gustaría conocer. Tu género, tu fe y tu historial matrimonial aparecen en tu perfil solo si tú lo eliges. Nunca recopilamos tu ubicación exacta.';

  @override
  String get dating_privacyNever => 'Nada de tu diario, tus cuestionarios o Sanación se usa para presentarte a nadie. Tus respuestas nunca se usan para anuncios, nunca se venden y nunca las lee una IA.';

  @override
  String get dating_privacyProtected => 'Estas respuestas se guardan cifradas. Las personas que revisan las denuncias no pueden verlas.';

  @override
  String get dating_privacyLeaving => 'Puedes salir de Citas en cualquier momento, y estas respuestas se eliminan.';

  @override
  String get dating_privacyConsent => 'Acepto que Attune pueda usar mis respuestas sobre mi género y sobre a quién me gustaría conocer para presentarme a personas.';

  @override
  String get dating_datingTerms => 'Términos de Citas';

  @override
  String get dating_privacyNotice => 'Aviso de privacidad';

  @override
  String get dating_agreeContinue => 'Aceptar y continuar';

  @override
  String get dating_youTitle => '¿Qué te describe mejor?';

  @override
  String get dating_identityWoman => 'Mujer';

  @override
  String get dating_identityMan => 'Hombre';

  @override
  String get dating_identityNonBinary => 'No binario';

  @override
  String get dating_moreSpecific => 'Añadir algo más específico';

  @override
  String get dating_specificTransWoman => 'Mujer trans';

  @override
  String get dating_specificTransMan => 'Hombre trans';

  @override
  String get dating_specificGenderfluid => 'Género fluido';

  @override
  String get dating_specificGenderqueer => 'Genderqueer';

  @override
  String get dating_specificAgender => 'Agénero';

  @override
  String get dating_specificIntersex => 'Intersexual';

  @override
  String get dating_specificOwnWords => 'Con mis propias palabras';

  @override
  String get dating_specificInvalid => 'Usa solo letras, espacios y guiones, hasta 30.';

  @override
  String get dating_nbPoolsQ => '¿También debemos presentarte a personas que buscan:';

  @override
  String get dating_poolWomen => 'Mujeres';

  @override
  String get dating_poolMen => 'Hombres';

  @override
  String get dating_nbPoolsHelper => 'Siempre se te puede presentar a personas abiertas a cualquiera.';

  @override
  String get dating_pronouns => 'Pronombres (opcional)';

  @override
  String get dating_genderShow => 'Mostrar mi género en mi perfil';

  @override
  String get dating_youHelper => 'Usamos esto solo para presentarte a personas que quieren conocer a alguien como tú.';

  @override
  String dating_offCountryLine(String country) {
    return 'En $country, por ahora Citas presenta hombres y mujeres entre sí. Si ninguna de estas opciones te corresponde, Citas aún no puede presentarte a nadie de forma segura aquí.';
  }

  @override
  String get dating_supportForYou => 'Apoyo para ti';

  @override
  String get dating_meetTitle => '¿A quién te gustaría conocer?';

  @override
  String get dating_seekMen => 'Hombres';

  @override
  String get dating_seekWomen => 'Mujeres';

  @override
  String get dating_seekEveryone => 'A todos';

  @override
  String get dating_meetPrivate => 'Solo tú puedes ver esto. Nunca aparece en tu perfil.';

  @override
  String get dating_offMeetMen => 'Se te presentarán hombres.';

  @override
  String get dating_offMeetWomen => 'Se te presentarán mujeres.';

  @override
  String dating_offMeetLine(String country) {
    return 'En $country, por ahora Attune presenta hombres y mujeres entre sí.';
  }

  @override
  String dating_ages(int min, int max) {
    return 'De $min a $max años';
  }

  @override
  String dating_agesYoungest(int age) {
    return 'Mínimo $age';
  }

  @override
  String dating_agesOldest(int age) {
    return 'Máximo $age';
  }

  @override
  String get dating_noteTitle => 'Antes de guardar esto';

  @override
  String dating_notePhone(String country) {
    return 'Tu número de teléfono es de $country, donde las relaciones entre personas del mismo género pueden conllevar riesgos legales, y se ha atacado a personas a través de apps de citas, incluso por parte de gente que conocían.';
  }

  @override
  String get dating_noteThen => 'Attune nunca muestra a quién te gustaría conocer, nunca muestra la distancia y mantiene Citas fuera de tus notificaciones. También puedes configurar un PIN, usar un icono de app discreto y salir de Citas en cualquier momento para eliminar estas respuestas.';

  @override
  String get dating_noteSave => 'Guardar';

  @override
  String get dating_noteSetPin => 'Configurar primero un PIN';

  @override
  String get dating_noteBack => 'Volver';

  @override
  String get dating_childrenTitle => 'Hijos';

  @override
  String get dating_childrenHaveQ => '¿Tienes hijos?';

  @override
  String get dating_yes => 'Sí';

  @override
  String get dating_no => 'No';

  @override
  String get dating_childrenWantQ => '¿Quieres tener hijos (o más hijos)?';

  @override
  String get dating_openToIt => 'Abierto a ello';

  @override
  String get dating_childrenMustMatch => 'Preséntame solo a personas cuya respuesta coincida con la mía';

  @override
  String get dating_childrenExcludeParents => 'Prefiero no conocer a personas que tengan hijos';

  @override
  String get dating_childrenHelper => 'Nunca pedimos los nombres ni las edades de tus hijos, y no se pueden usar fotos con niños.';

  @override
  String get dating_faithTitle => 'Fe';

  @override
  String get dating_optional => 'Opcional';

  @override
  String get dating_denomination => 'Confesión (opcional)';

  @override
  String get dating_importanceQ => '¿Cuánto te importa compartir la misma fe?';

  @override
  String get dating_importanceNo => 'No me importa';

  @override
  String get dating_importanceNice => 'Está bien si la compartimos';

  @override
  String get dating_importanceMust => 'Debemos compartirla';

  @override
  String get dating_faithShow => 'Mostrar mi fe en mi perfil';

  @override
  String get dating_faithConsent => 'La fe es información sensible. Acepto que Attune pueda usarla para presentarme a personas.';

  @override
  String get dating_faithConsentError => 'Acepta o elige Omitir.';

  @override
  String get dating_agesYoungestLabel => 'Mínimo';

  @override
  String get dating_agesOldestLabel => 'Máximo';

  @override
  String get dating_photosTitle => 'Añade tus fotos';

  @override
  String get dating_photosBody => 'Añade de 2 a 6 fotos. Funcionan mejor las fotos claras y recientes en las que salgas solo tú.';

  @override
  String get dating_photoAdd => 'Añadir foto';

  @override
  String dating_photoPreparing(int n) {
    return 'Preparando la foto $n…';
  }

  @override
  String dating_photoUploading(int n) {
    return 'Subiendo la foto $n…';
  }

  @override
  String get dating_photoChecking => 'Comprobando…';

  @override
  String get dating_photoReady => 'Lista';

  @override
  String get dating_photoReview => 'Necesita que la revise una persona. Normalmente tarda menos de un día.';

  @override
  String dating_photoFaceUnclear(int n) {
    return 'Foto $n: no pudimos ver tu cara con claridad.';
  }

  @override
  String dating_photoTooSmall(int n) {
    return 'La foto $n es demasiado pequeña.';
  }

  @override
  String dating_photoChild(int n) {
    return 'Foto $n: en Citas no se pueden usar fotos con niños. ¿Recortar para que salgas solo tú?';
  }

  @override
  String get dating_photoCrop => 'Recortar';

  @override
  String dating_photoCantUse(int n) {
    return 'La foto $n no se puede usar.';
  }

  @override
  String dating_photoFailed(int n) {
    return 'La foto $n no se subió. Inténtalo de nuevo.';
  }

  @override
  String dating_photoSlot(int n, String state) {
    return 'Foto $n de 6, $state';
  }

  @override
  String get dating_photoMoveEarlier => 'Mover antes';

  @override
  String get dating_photoMoveLater => 'Mover después';

  @override
  String get dating_photoRemove => 'Quitar';

  @override
  String get dating_photoReplace => 'Reemplazar';

  @override
  String get dating_photoCaption => 'Añadir un pie de foto (solo tú lo ves)';

  @override
  String get dating_photoCaptionLabel => 'Pie de foto';

  @override
  String get dating_photoSave => 'Guardar';

  @override
  String get dating_photosAfterMutual => 'Mostrar mis fotos solo después de que a los dos nos interese';

  @override
  String dating_photosAfterMutualFrom(String date) {
    return 'Disponible a partir del $date. Las cuentas nuevas muestran sus fotos durante los primeros 30 días, lo que ayuda a frenar los perfiles falsos.';
  }

  @override
  String get dating_photosData => 'Cada foto usa unos 300 KB.';

  @override
  String get dating_photosOffline => 'Estás sin conexión. Añade fotos cuando te conectes.';

  @override
  String get dating_promptsTitle => 'Un poco sobre ti';

  @override
  String get dating_promptsBody => 'Responde 2 de estas. Con algo corto basta.';

  @override
  String get dating_prompt_perfect_sunday => 'Mi domingo perfecto es…';

  @override
  String get dating_prompt_feel_at_home => 'Me siento más en casa cuando…';

  @override
  String get dating_prompt_friends_say => 'Mis amigos dirían que soy…';

  @override
  String get dating_prompt_looking_for => 'Busco a alguien que…';

  @override
  String get dating_prompt_small_thing => 'Algo pequeño que me alegra el día…';

  @override
  String get dating_prompt_win_me_over => 'La manera de conquistarme es…';

  @override
  String get dating_prompt_learning_to => 'Estoy aprendiendo a…';

  @override
  String get dating_prompt_family_describe => 'Mi familia me describiría como…';

  @override
  String get dating_prompt_place_love => 'Un tipo de lugar donde me encanta pasar el tiempo…';

  @override
  String get dating_prompt_ask_me_about => 'Pregúntame sobre…';

  @override
  String get dating_promptTooShort => 'Al menos 10 caracteres.';

  @override
  String dating_photoPickFailed(int n) {
    return 'Foto $n: no se pudieron abrir tus fotos. Comprueba en Ajustes que Attune pueda usarlas y vuelve a intentarlo.';
  }

  @override
  String dating_photoCropFailed(int n) {
    return 'La foto $n no se pudo recortar. Inténtalo de nuevo.';
  }

  @override
  String get dating_textInvisible => 'Algunos emojis y símbolos no se pueden usar aquí. Prueba a quitarlos.';

  @override
  String get dating_promptNeedsWords => 'Añade algunas palabras, no solo emojis o símbolos.';

  @override
  String get dating_verifyTitle => 'Verifica que eres tú';

  @override
  String get dating_verifyBody => 'Un breve selfi en vídeo comprueba que eres una persona real, que las fotos son tuyas y que eres mayor de 18 años. El vídeo se elimina de inmediato. Solo guardamos si lo has superado.';

  @override
  String get dating_previewTitle => 'Esto es lo que ven los demás';

  @override
  String get dating_previewNever => 'Nunca se muestra: a quién te gustaría conocer, tu ubicación exacta, tu fecha de nacimiento.';

  @override
  String get dating_previewUnavailable => 'Tu vista previa no se puede mostrar ahora mismo.';

  @override
  String get dating_tryAgain => 'Intentar de nuevo';

  @override
  String get dating_nameLabel => 'Nombre de pila';

  @override
  String get dating_nameHelper => 'Usa tu nombre de pila o como te llaman tus amigos.';

  @override
  String get dating_nameInvalid => 'Usa de 1 a 30 caracteres.';

  @override
  String get dating_save => 'Guardar';

  @override
  String get dating_editName => 'Editar el nombre de pila';

  @override
  String get dating_editLooking => 'Editar lo que buscas';

  @override
  String get dating_editWhere => 'Editar dónde estás';

  @override
  String get dating_editPrompts => 'Editar tus respuestas';

  @override
  String get dating_editChildren => 'Editar hijos';

  @override
  String get dating_editAbout => 'Editar lo que muestras sobre ti';

  @override
  String get dating_editPhotos => 'Editar fotos';

  @override
  String get dating_pushDigest => 'Avísame de nuevas presentaciones y matches, como máximo una vez al día.';

  @override
  String get dating_pushTurnOn => 'Activar';

  @override
  String get dating_pushDigestOn => 'Te avisaremos de nuevas presentaciones y matches, como máximo una vez al día.';

  @override
  String get dating_pushMessages => 'Avísame cuando alguien me escriba';

  @override
  String dating_cardHeading(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_cardMarriage => 'Busca matrimonio';

  @override
  String get dating_cardMarriageSoon => 'Busca matrimonio, en el próximo año o dos';

  @override
  String get dating_cardMarriageFew => 'Busca matrimonio, en unos años';

  @override
  String get dating_cardMarriageNone => 'Busca matrimonio, sin un plazo fijo';

  @override
  String get dating_cardCommitted => 'Busca una relación comprometida';

  @override
  String get dating_cardCompanionship => 'Busca compañía, a un ritmo cómodo';

  @override
  String get dating_cardNotSure => 'Aún no lo sabe';

  @override
  String get dating_cardHasChildren => 'Tiene hijos';

  @override
  String get dating_cardNoChildren => 'No tiene hijos';

  @override
  String get dating_cardWantsChildren => 'Quiere tener hijos';

  @override
  String get dating_cardNoWantChildren => 'No quiere tener hijos';

  @override
  String get dating_cardOpenChildren => 'Abierto a tener hijos';

  @override
  String get dating_cardPhotosLater => 'Las fotos aparecen cuando a los dos les interesa.';

  @override
  String get dating_cardShowPhotos => 'Mostrar fotos (unos 1 MB)';

  @override
  String dating_cardPhoto(int n, int count) {
    return 'Foto $n de $count';
  }

  @override
  String get dating_readyTitle => 'Todo listo';

  @override
  String dating_readyFirst(String date, String time) {
    return 'Tus primeras presentaciones llegan el $date a las $time.';
  }

  @override
  String get dating_readyChangeTime => 'Cambiar la hora';

  @override
  String get dating_readyTimeTitle => 'Elige una hora en la que tengas unos minutos de tranquilidad.';

  @override
  String get dating_readyWhile => 'Mientras esperas';

  @override
  String get dating_readyJournal => 'Escribe en tu diario';

  @override
  String get dating_readySharedQ => '¿Alguien más usa este teléfono?';

  @override
  String get dating_readyLock => 'Bloquear Citas con tu PIN';

  @override
  String get dating_readyEveryOpen => 'Pedir mi PIN cada vez que se abra Attune';

  @override
  String get dating_done => 'Listo';

  @override
  String get dating_readyGates => 'Aún tenemos que comprobar que eres tú antes de que empiecen las presentaciones.';

  @override
  String get dating_editFaith => 'Editar la fe';

  @override
  String get dating_editMarital => 'Editar el estado civil';

  @override
  String dating_cardPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String get dating_settingsTime => 'Hora de las presentaciones';

  @override
  String get dating_settingsWho => 'A quién me gustaría conocer';

  @override
  String get dating_settingsAges => 'Edades';

  @override
  String dating_settingsAgesValue(int min, int max) {
    return 'De $min a $max';
  }

  @override
  String get dating_settingsHowFar => 'A qué distancia';

  @override
  String get dating_settingsPhotosAfter => 'Fotos después del interés mutuo';

  @override
  String get dating_settingsDataSaver => 'Ahorro de datos';

  @override
  String get dating_settingsDataSaverSub => 'Mostrar las fotos solo cuando las toque';

  @override
  String get dating_settingsNotifications => 'Notificaciones';

  @override
  String get dating_settingsPause => 'Pausar Citas';

  @override
  String get dating_pausedLine => 'Citas está en pausa. Nadie nuevo te ve, y tus conversaciones siguen abiertas.';

  @override
  String get dating_settingsResume => 'Reanudar Citas';

  @override
  String get dating_settingsLeave => 'Salir de Citas y eliminar mis datos';

  @override
  String get dating_leaveTitle => '¿Salir de Citas?';

  @override
  String get dating_leaveNow => 'Se elimina ahora: tu perfil de Citas, tus fotos, tus respuestas, a quién te gustaría conocer, tus respuestas sobre género y fe, tus ajustes y tus notas privadas.';

  @override
  String get dating_leave30 => 'Se conservan durante 30 días y luego se eliminan: tus conversaciones, para que cualquiera de los dos pueda seguir denunciando un problema.';

  @override
  String get dating_leaveSafety => 'Se conserva por seguridad, hasta 2 años, solo si tu cuenta está restringida o has bloqueado a alguien: un código creado a partir de tu número de teléfono, nunca el número en sí.';

  @override
  String get dating_leaveRecord => 'Se conserva como registro: cuándo aceptaste los términos de Citas y cuándo saliste.';

  @override
  String get dating_leaveKeepList => 'Conservar mi lista «No presentarme a» por si vuelvo. Contiene códigos, no números.';

  @override
  String get dating_leaveConfirm => 'Salir y eliminar';

  @override
  String get dating_leavePause => 'Mejor pausar';

  @override
  String get dating_leftDone => 'Has salido de Citas. Puedes volver a configurarlo cuando quieras.';

  @override
  String get dating_leftSuspended => 'Has salido de Citas.';

  @override
  String dating_photoRemoveQ(int n) {
    return '¿Quitar la foto $n?';
  }

  @override
  String get dating_photoRemoveBody => 'Se elimina de inmediato. Una foto que añadas más adelante se vuelve a revisar antes de que nadie la vea.';

  @override
  String get dating_photoKeep => 'Conservarla';

  @override
  String get dating_verifyStatusLink => 'Ver cómo va';

  @override
  String get dating_sectionPausedVerification => 'Citas está en pausa hasta que vuelvas a verificar que eres tú.';

  @override
  String get dating_capturePromptCloser => 'Acerca un poco el teléfono';

  @override
  String get dating_capturePromptHold => 'No te muevas';

  @override
  String get dating_capturePromptDone => 'Listo';

  @override
  String get dating_capturePracticeTitle => 'Comprobación de práctica';

  @override
  String get dating_capturePracticeBody => 'Esta es una comprobación de práctica para pruebas. No se graba nada. Elige qué debe responder la comprobación.';

  @override
  String get dating_captureCancel => 'Cancelar';

  @override
  String get dating_verifyTip1 => 'Mira hacia una ventana o una lámpara, no de espaldas a ella.';

  @override
  String get dating_verifyTip2 => 'Quítate las gafas de sol. Las gafas normales están bien si no hay reflejos.';

  @override
  String get dating_verifyTip3 => 'Sostén el teléfono a la altura de los ojos.';

  @override
  String get dating_verifyLightWarning => 'Esta comprobación hace parpadear colores en tu pantalla. Si las luces intermitentes te afectan, elige «Comprobar de otra forma».';

  @override
  String get dating_verifyConsent => 'Acepto que Attune y su socio de verificación puedan usar mi rostro para comprobar mi edad y que mis fotos coinciden. No se conserva nada después de la comprobación.';

  @override
  String get dating_verifyStart => 'Iniciar la comprobación en vídeo';

  @override
  String get dating_verifyAnotherWay => 'Comprobar de otra forma';

  @override
  String get dating_verifyAnotherBody => 'Puedes comprobarlo con tu documento de identidad. O bien una persona puede mirar dos fotos rápidas para comprobar que eres tú (esto no confirma tu edad).';

  @override
  String get dating_verifyUseId => 'Comprobar con mi documento de identidad';

  @override
  String get dating_verifyAskPerson => 'Pedir que lo revise una persona';

  @override
  String get dating_verifyResume => 'Retomemos donde lo dejaste.';

  @override
  String get dating_verifyVerified => 'Estás verificado.';

  @override
  String get dating_verifyRetry => 'No funcionó. Intentémoslo de nuevo.';

  @override
  String get dating_verifyStillNotWorking => '¿Sigue sin funcionar? Puedes comprobarlo de otra forma.';

  @override
  String get dating_verifyUnder25 => 'No pudimos confirmar tu edad con el vídeo. Es habitual en personas menores de 25 años. Comprobémoslo mejor con tu documento de identidad.';

  @override
  String get dating_verifyUncertain => 'Esta vez el vídeo no pudo confirmar tu edad. Comprobémoslo mejor con tu documento de identidad.';

  @override
  String dating_verifyPhotoMismatch(int n) {
    return 'La foto $n no se parece al vídeo. Cambia esa foto o pide que la revise una persona.';
  }

  @override
  String get dating_verifyChangePhoto => 'Cambiar esa foto';

  @override
  String get dating_verifyWhichId => '¿Qué documento de identidad tienes?';

  @override
  String get dating_verifyIdThanks => 'Gracias. La mayoría de las comprobaciones terminan en unos minutos. Algunas necesitan a una persona, lo que tarda hasta 24 horas.';

  @override
  String get dating_verifyCheckAgain => 'Comprobar de nuevo';

  @override
  String get dating_verifyDobMismatch => 'La fecha de nacimiento de tu documento de identidad no coincide con la que nos diste. Una persona lo comprobará en un plazo de 24 horas.';

  @override
  String get dating_verifyAgeNotConfirmed => 'No pudimos confirmar tu edad, así que Citas no está disponible en esta cuenta. Si crees que es un error, contacta con soporte.';

  @override
  String get dating_verifyFarBelow => 'Necesitamos comprobar algunas cosas de tu cuenta. Contacta con soporte si tienes preguntas.';

  @override
  String get dating_verifyWaiting => 'Una persona lo está comprobando. Normalmente tarda menos de un día. Aquí te mostraremos el resultado.';

  @override
  String get dating_verifyNetwork => 'No se pudo completar. Inténtalo de nuevo.';

  @override
  String get dating_verifyTryAgain => 'Intentar de nuevo';

  @override
  String get dating_verifyUnavailable => 'La comprobación no está disponible ahora mismo. Inténtalo de nuevo más tarde.';

  @override
  String get dating_verifyPhotosFirst => 'Primero añade dos fotos y luego comprueba que eres tú.';

  @override
  String get dating_humanTitle => 'Haz dos fotos rápidas';

  @override
  String get dating_humanBody => 'Haz cada foto con tu cámara. Una persona comprueba que las fotos son tuyas, y las fotos se eliminan después de la comprobación.';

  @override
  String dating_humanTake(int n) {
    return 'Hacer la foto $n';
  }

  @override
  String dating_humanPhotoLabel(int n, String state) {
    return 'Foto $n de 2, $state';
  }

  @override
  String get dating_humanDone => 'Hecha';

  @override
  String get dating_humanToDo => 'aún no hecha';

  @override
  String get dating_humanSend => 'Enviar para revisión';

  @override
  String get dating_humanPhotoFailed => 'Esa foto no se envió. Vuelve a hacerla.';

  @override
  String get dating_gestureThreeFingers => 'Levanta tres dedos junto a tu cara';

  @override
  String get dating_gestureLeftEar => 'Tócate la oreja izquierda';

  @override
  String get dating_gestureThumbsUp => 'Haz un gesto de pulgar hacia arriba';

  @override
  String get dating_id_ghana_card => 'Ghana Card';

  @override
  String get dating_id_passport => 'Pasaporte';

  @override
  String get dating_id_uk_driving_licence => 'Permiso de conducir del Reino Unido con foto';

  @override
  String get dating_verifyRateLimited => 'Has iniciado muchas comprobaciones. Inténtalo de nuevo más tarde.';

  @override
  String get dating_verifyStillChecking => 'Seguimos comprobando tu vídeo. Vuelve a comprobarlo en un momento.';

  @override
  String get dating_verifyAskedForId => 'Una persona pidió ver tu documento de identidad. Comprueba ahora con tu documento de identidad.';

  @override
  String get dating_verifyFixDob => 'Cambiar mi fecha de nacimiento';

  @override
  String get dating_verifyOpenPhotos => 'Ir a mis fotos';

  @override
  String get dating_sectionVerifyingNeutral => 'Estamos comprobando que eres tú. Normalmente tarda menos de un día.';

  @override
  String get dating_verifyAgeConfirmed => 'Tu edad está confirmada. Ahora comprobamos que eres tú: con un vídeo corto, o bien una persona puede mirar dos fotos rápidas.';

  @override
  String get dating_verifyConsentAgain => 'Marca la casilla para aceptar la comprobación y vuelve a empezar.';

  @override
  String get dating_verifyLightWarningPerson => 'Esta comprobación hace parpadear colores en tu pantalla. Si las luces intermitentes te afectan, pide mejor que la revise una persona.';

  @override
  String get dating_reverifyBody => 'Te damos la bienvenida de nuevo. Antes de mostrar Citas en este teléfono, haz una comprobación rápida en vídeo. Así mantenemos tus conversaciones como tuyas.';

  @override
  String get dating_reverifyRestart => 'Empezaste a configurar Citas en otro teléfono. Para mantener tus respuestas privadas, empieza de nuevo aquí.';

  @override
  String get dating_startAgain => 'Empezar de nuevo';

  @override
  String get dating_reverifyRestartKeeps => 'Tu lista «No presentarme a» se conserva. Puedes eliminarla desde Salir de Citas y eliminar mis datos.';

  @override
  String get dating_reverifyRestartWhy => 'Esto también puede ocurrir en el mismo teléfono tras un problema con el teléfono o con la app.';

  @override
  String get dating_deviceUnavailable => 'No podemos comprobar este teléfono ahora mismo. Cierra Attune y ábrela de nuevo. Si esto sigue ocurriendo, contacta con soporte.';

  @override
  String get dating_reverifyPhotosElsewhere => 'Esta comprobación necesita dos fotos aprobadas. Puedes cambiar tus fotos en un teléfono donde ya uses Citas, o salir de Citas y eliminar tus datos.';

  @override
  String dating_neverIntroduceKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas de antes siguen protegidas. Para quitarlas, sal de Citas y elimina tus datos.',
      one: '1 persona de antes sigue protegida. Para quitar esta protección, sal de Citas y elimina tus datos.',
    );
    return '$_temp0';
  }

  @override
  String get dating_verifyResultPending => 'Seguimos comprobando. Vuelve a comprobarlo en un momento.';

  @override
  String get dating_humanCameraDenied => 'Attune necesita tu cámara para estas fotos. Toca Hacer foto y elige Permitir, o permite la cámara en los Ajustes de tu teléfono.';

  @override
  String get dating_humanCameraBlocked => 'Attune no puede usar tu cámara ahora mismo. Para hacer estas fotos, permite la cámara para Attune en los Ajustes de tu teléfono.';

  @override
  String get dating_openSettings => 'Abrir Ajustes';

  @override
  String get dating_verifySessionElsewhere => 'Ya hay una comprobación abierta en otro teléfono. Termínala allí o inténtalo de nuevo más tarde.';

  @override
  String get dating_cardWhyTitle => 'Por qué les presentamos';

  @override
  String get dating_cardChemistry => 'Attune no puede predecir la química; conocerse es la forma de descubrirla.';

  @override
  String get dating_reasonMarriageSoon => 'Los dos dijeron matrimonio, en el próximo año o dos.';

  @override
  String get dating_reasonMarriageFew => 'Los dos dijeron matrimonio, en unos años.';

  @override
  String get dating_reasonMarriageNone => 'Los dos dijeron matrimonio, sin un plazo fijo.';

  @override
  String get dating_reasonSameMarriage => 'Los dos buscan matrimonio.';

  @override
  String get dating_reasonSameCommitted => 'Los dos buscan una relación comprometida.';

  @override
  String get dating_reasonSameCompanionship => 'Los dos buscan compañía, a un ritmo cómodo.';

  @override
  String get dating_reasonSameNotSure => 'Los dos aún están averiguando qué buscan.';

  @override
  String get dating_reasonCompatible => 'Los dos quieren algo comprometido.';

  @override
  String get dating_reasonChildrenYes => 'Los dos quieren tener hijos.';

  @override
  String get dating_reasonChildrenNo => 'Ninguno de los dos quiere tener hijos.';

  @override
  String get dating_reasonChildrenHave => 'Los dos tienen hijos.';

  @override
  String dating_reasonSameFaith(String faith) {
    return 'Los dos son $faith.';
  }

  @override
  String get dating_reasonFaithMatters => 'La fe es muy importante para los dos.';

  @override
  String get dating_reasonFamilyEarly => 'Los dos quieren que la familia participe desde el principio.';

  @override
  String get dating_reasonFamilyWhenSerious => 'Los dos quieren que la familia participe cuando la relación sea seria.';

  @override
  String get dating_reasonFamilyOwn => 'Los dos tomarían primero la decisión por su cuenta.';

  @override
  String dating_reasonSamePlace(String place) {
    return 'Los dos están en $place.';
  }

  @override
  String get dating_reasonAcrossBorders => 'Los dos están abiertos a conocerse más allá de las fronteras.';

  @override
  String get dating_todayTitle => 'Hoy';

  @override
  String dating_todayBeforeDrop(String time) {
    return 'Tus presentaciones llegan a las $time.';
  }

  @override
  String dating_todayEmpty(String region) {
    return 'Hoy no hay una buena coincidencia. Attune aún es pequeño en $region. Te presentaremos a alguien cuando haya una buena coincidencia.';
  }

  @override
  String get dating_todayEmptyNoRegion => 'Hoy no hay una buena coincidencia. Te presentaremos a alguien cuando haya una buena coincidencia.';

  @override
  String get dating_todayQueueFull => 'Tienes presentaciones esperando. Las nuevas llegan cuando hayas visto estas.';

  @override
  String get dating_todayPausedChats => 'Tienes 3 conversaciones en curso. Las nuevas presentaciones se reanudan cuando una termine o cuando se conozcan.';

  @override
  String get dating_todayWaiting => 'Aún te esperan';

  @override
  String get dating_todayWiden => 'Ampliar a quién conozco';

  @override
  String dating_widenAges(int min, int max) {
    return 'Edades: $min–$max';
  }

  @override
  String dating_widenHowFar(String scope) {
    return 'Distancia: $scope';
  }

  @override
  String get dating_widenCountry => 'Cualquier lugar de mi país';

  @override
  String get dating_cardInterested => 'Me interesa';

  @override
  String get dating_cardNotForMe => 'No es para mí';

  @override
  String dating_cardNoted(String name) {
    return 'Anotado. Si a $name también le interesa, los dos lo verán aquí.';
  }

  @override
  String get dating_cardNotForMeDone => 'No es para mí.';

  @override
  String get dating_cardGone => 'Esto ya no está disponible.';

  @override
  String get dating_familyQuestion => 'Una pregunta más, si quieres: ¿cuánto te gustaría que participara la familia?';

  @override
  String get dating_familyEarly => 'Que participe desde el principio';

  @override
  String get dating_familyWhenSerious => 'Que participe cuando sea serio';

  @override
  String get dating_familyOwn => 'Primero nuestra decisión';

  @override
  String get dating_familySkip => 'Omitir';

  @override
  String dating_quietNote(String region) {
    return 'Ahora hay poca actividad en $region. Ampliar tus edades o tu zona puede ayudar, o puedes pausar y volver más tarde.';
  }

  @override
  String dating_momentTitle(String name) {
    return 'A $name y a ti les interesan los dos.';
  }

  @override
  String get dating_momentBody => 'No hay prisa. Saluda cuando estés listo.';

  @override
  String get dating_momentSayHello => 'Saludar';

  @override
  String get dating_momentLater => 'Más tarde';

  @override
  String get dating_sectionOpenToday => 'Abrir Hoy';

  @override
  String get dating_quietNoteNoRegion => 'Ahora hay poca actividad. Ampliar tus edades o tu zona puede ayudar, o puedes pausar y volver más tarde.';

  @override
  String get dating_todayLaterNoTime => 'Tus próximas presentaciones llegan a la hora que elegiste.';

  @override
  String get dating_todayNothingNew => 'Nada nuevo por ahora.';

  @override
  String get dating_cardNotedNoName => 'Anotado. Si es mutuo, los dos lo verán aquí.';

  @override
  String get dating_momentTitleNoName => 'A los dos les interesa.';

  @override
  String get dating_cardMore => 'Más';

  @override
  String dating_cardMoreLabel(String name) {
    return 'Más sobre $name';
  }

  @override
  String get dating_cardBlock => 'Bloquear';

  @override
  String dating_blockRow(String name) {
    return 'Bloquear a $name';
  }

  @override
  String dating_blockTitle(String name) {
    return '¿Bloquear a $name?';
  }

  @override
  String dating_blockBody(String name) {
    return 'No se le avisará a $name. No se te volverá a presentar, aunque $name cree una cuenta nueva con el mismo número.';
  }

  @override
  String get dating_blockCancel => 'Cancelar';

  @override
  String dating_blockDone(String name) {
    return 'Has bloqueado a $name. No se le avisará a $name y no se te volverá a presentar.';
  }

  @override
  String get dating_cardMoreNoName => 'Más opciones';

  @override
  String get dating_blockRowNoName => 'Bloquear a esta persona';

  @override
  String get dating_blockTitleNoName => '¿Bloquear a esta persona?';

  @override
  String get dating_blockBodyNoName => 'No se le avisará a esta persona. No se te volverá a presentar, aunque cree una cuenta nueva con el mismo número.';

  @override
  String get dating_blockDoneNoName => 'Has bloqueado a esta persona. No se le avisará y no se te volverá a presentar.';

  @override
  String get dating_neverTitle => 'No presentarme nunca a estos números';

  @override
  String get dating_neverBody => 'Añade un número de teléfono y Attune nunca te presentará a la persona que lo usa, ni ahora ni más adelante. A esa persona nunca se le avisa.';

  @override
  String get dating_neverCode => 'Guardamos un código creado a partir del número, no el número en sí.';

  @override
  String get dating_neverNumber => 'Número de teléfono';

  @override
  String dating_neverCountryCode(String code) {
    return 'Prefijo de país $code';
  }

  @override
  String get dating_neverLabel => 'Un nombre que solo verás tú (opcional)';

  @override
  String get dating_neverAdd => 'Añadir';

  @override
  String get dating_neverAdded => 'Añadido.';

  @override
  String dating_neverRow(String label, String digits) {
    return '$label · termina en $digits';
  }

  @override
  String dating_neverRowNoLabel(String digits) {
    return 'Termina en $digits';
  }

  @override
  String get dating_neverRemove => 'Quitar';

  @override
  String dating_neverRemoveLabel(String row) {
    return 'Quitar $row';
  }

  @override
  String get dating_neverCheckNumber => 'Revisa el número e inténtalo de nuevo.';

  @override
  String get dating_neverCheckLabel => 'Usa hasta 20 letras, sin números.';

  @override
  String get dating_neverLimit => 'Puedes añadir hasta 50 números.';

  @override
  String dating_neverRowSpoken(String label, String digits) {
    return '$label, termina en $digits';
  }

  @override
  String get dating_neverRemoveTitle => '¿Quitar este número?';

  @override
  String get dating_neverRemoveBody => 'Podrían volver a presentarte a esta persona.';

  @override
  String get dating_neverKeep => 'Conservar';

  @override
  String get dating_neverNotNow => 'Ahora no se pueden añadir números.';

  @override
  String get dating_neverCountryTitle => 'Prefijo de país';

  @override
  String get dating_neverCountrySearch => 'Busca por país o prefijo';

  @override
  String get dating_neverCountryNone => 'No se encontró ningún país.';

  @override
  String get dating_abroadTitle => 'Otros países';

  @override
  String get dating_abroadCard => 'Las estafas suelen empezar con alguien en el extranjero: un soldado, un trabajador de una plataforma petrolera, un «mentor» de criptomonedas. Nunca envíes dinero a alguien a quien no hayas conocido. Las presentaciones entre países son solo con personas verificadas cuyas cuentas tengan al menos 14 días.';

  @override
  String dating_abroadTurnOn(String country) {
    return 'Activar para $country';
  }

  @override
  String get dating_abroadNotNow => 'Ahora no';

  @override
  String get dating_abroadNone => 'Aún no hay ningún otro país disponible para ti.';

  @override
  String get dating_abroadAllOff => 'Desactivar todos los demás países';

  @override
  String get dating_abroadAllOffTitle => '¿Desactivar todos los demás países?';

  @override
  String get dating_abroadAllOffBody => 'Solo se te presentará a personas de tu propio país. Para volver a activar un país, usa un teléfono en el que Citas confíe.';

  @override
  String get dating_abroadAllOffKeep => 'Conservar';

  @override
  String get dating_abroadAllOffConfirm => 'Desactivar';

  @override
  String get dating_abroadAllOffDone => 'Listo. Las presentaciones se quedan en tu propio país.';

  @override
  String dating_neverRemoveTitleNamed(String label, String digits) {
    return '¿Quitar $label, que termina en $digits?';
  }

  @override
  String dating_neverRemoveTitleNoName(String digits) {
    return '¿Quitar el número que termina en $digits?';
  }

  @override
  String get dating_abroadAllOffBodyNotYet => 'Solo se te presentará a personas de tu propio país. Podrás volver a activar un país cuando estés verificado y tu cuenta tenga 14 días.';

  @override
  String get dating_chatsTitle => 'Conversaciones';

  @override
  String get dating_chatsEmpty => 'Cuando a ti y a otra persona les interese a los dos, tu conversación aparecerá aquí.';

  @override
  String get dating_chatsEnded => 'Terminadas en los últimos 30 días';

  @override
  String get dating_chatsNoMessage => 'Aún no hay mensajes.';

  @override
  String dating_chatsYouSaid(String text) {
    return 'Tú: $text';
  }

  @override
  String get dating_chatsNew => 'mensaje nuevo';

  @override
  String dating_chatTitle(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_chatTitleNoName => 'Tu match';

  @override
  String get dating_chatSafety => 'Seguridad';

  @override
  String get dating_chatSafetyLabel => 'Opciones de seguridad de esta conversación';

  @override
  String get dating_chatSafetyUnmatch => 'Deshacer match';

  @override
  String get dating_chatSafetyResources => 'Recursos de seguridad';

  @override
  String get dating_chatComposerHint => 'Escribe un mensaje';

  @override
  String get dating_chatSend => 'Enviar';

  @override
  String get dating_chatSending => 'Enviando…';

  @override
  String get dating_chatNotSent => 'No enviado. Toca para intentarlo de nuevo.';

  @override
  String get dating_chatOffline => 'Estás sin conexión. Tu mensaje sigue aquí; envíalo cuando vuelvas a tener conexión.';

  @override
  String get dating_chatYou => 'Tú';

  @override
  String get dating_chatThem => 'Tu match';

  @override
  String get dating_chatMaskedLabel => 'dato de contacto oculto';

  @override
  String get dating_chatMaskedTitle => 'Oculto por ahora';

  @override
  String get dating_chatMaskedExplain => 'Oculto hasta que los dos toquen Intercambiar contactos. Así tu número se mantiene privado mientras se conocen.';

  @override
  String get dating_chatOk => 'Entendido';

  @override
  String get dating_chatLoadOlder => 'Mostrar mensajes anteriores';

  @override
  String get dating_chatEnded => 'Esta conversación ha terminado.';

  @override
  String get dating_chatRestricted => 'No puedes enviar mensajes ahora mismo.';

  @override
  String get dating_chatSwap => 'Intercambiar contactos';

  @override
  String dating_chatSwapFrom(String when) {
    return 'Intercambiar contactos (a partir del $when)';
  }

  @override
  String get dating_chatSwapSheetBody => 'Cuando los dos toquen Intercambiar, los números de teléfono, correos y nombres de usuario de este chat dejan de estar ocultos. No se puede deshacer cuando los dos lo hayan hecho.';

  @override
  String get dating_chatSwapCard => 'En WhatsApp, Attune no puede ayudar dentro del chat. La sextorsión suele empezar con una videollamada.';

  @override
  String get dating_chatSwapConfirm => 'Intercambiar';

  @override
  String get dating_chatSwapNotYet => 'Todavía no';

  @override
  String dating_chatSwapOffered(String name) {
    return 'Ofreciste intercambiar. $name aún no.';
  }

  @override
  String get dating_chatSwapOfferedNoName => 'Ofreciste intercambiar. Tu match aún no.';

  @override
  String get dating_chatSwapCancel => 'Cancelar';

  @override
  String dating_chatSwapTheirs(String name) {
    return '$name ofreció intercambiar contactos.';
  }

  @override
  String get dating_chatSwapTheirsNoName => 'Tu match ofreció intercambiar contactos.';

  @override
  String get dating_chatSwapDone => 'Los contactos ya son visibles.';

  @override
  String dating_unmatchTitle(String name) {
    return '¿Deshacer el match con $name?';
  }

  @override
  String dating_unmatchBody(String name) {
    return 'No se te volverá a presentar. $name verá que la conversación ha terminado.';
  }

  @override
  String get dating_unmatchTitleNoName => '¿Deshacer el match con esta persona?';

  @override
  String get dating_unmatchBodyNoName => 'No se te volverá a presentar. Esta persona verá que la conversación ha terminado.';

  @override
  String get dating_unmatchConfirm => 'Deshacer match';

  @override
  String get dating_chatPaused => 'Los mensajes están en pausa por ahora. Inténtalo de nuevo más tarde.';

  @override
  String get dating_chatNotSentFinal => 'No enviado.';

  @override
  String dating_chatCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get dating_chatTooLong => 'Este mensaje supera los 1000 caracteres. Acórtalo para enviarlo.';

  @override
  String dating_safetySexualPressure(String name) {
    return 'Mensajes como este pueden sentirse como presión. No tienes que responder. Puedes bloquear o denunciar a $name en cualquier momento.';
  }

  @override
  String dating_safetyHarassment(String name) {
    return 'Nadie debería hablarte así. Puedes bloquear o denunciar a $name.';
  }

  @override
  String get dating_safetyContactMigration => 'Es más seguro seguir hablando aquí hasta que se hayan conocido. Tu número sigue oculto hasta que los dos toquen Intercambiar contactos.';

  @override
  String get dating_safetyMeetPrivate => 'Para un primer encuentro, elige un lugar público y ve y vuelve por tu cuenta. Quien es adecuado para ti lo entenderá.';

  @override
  String dating_safetyThreat(String number) {
    return 'Si alguien te amenaza, tu seguridad es lo primero. Conserva los mensajes y denuncia aquí. Si estás en peligro ahora, llama al $number.';
  }

  @override
  String get dating_safetyThreatNoNumber => 'Si alguien te amenaza, tu seguridad es lo primero. Conserva los mensajes y denuncia aquí. Si estás en peligro ahora, llama al número de emergencias de tu país.';

  @override
  String get dating_safetyFinancial => 'Pedir dinero pronto es el patrón de estafa más habitual. No le debes dinero, saldo ni dinero móvil a nadie para conocerte. Nunca envíes dinero a alguien a quien no hayas conocido.';

  @override
  String dating_safetySextortion(String resource) {
    return 'Si alguien amenaza con compartir fotos o vídeos tuyos: no pagues, conserva los mensajes y denuncia aquí. También puedes contactar con $resource. No es culpa tuya.';
  }

  @override
  String get dating_safetySextortionNoResource => 'Si alguien amenaza con compartir fotos o vídeos tuyos: no pagues, conserva los mensajes y denuncia aquí. En Recursos de seguridad hay personas que pueden ayudarte. No es culpa tuya.';

  @override
  String get dating_safetyChildAccess => 'Que te pregunten por tus hijos tan pronto puede ser una señal de alerta. No tienes que compartir nada sobre tus hijos.';

  @override
  String get dating_safetyDismiss => 'Descartar';

  @override
  String get dating_cardThisPerson => 'esta persona';

  @override
  String get dating_guidedTitle => '¿Empezar con una pregunta?';

  @override
  String get dating_guidedAnswer => 'Responder';

  @override
  String get dating_guidedSkip => 'Omitir esta';

  @override
  String dating_guidedWaiting(String name) {
    return '$name verá tu respuesta cuando $name también responda.';
  }

  @override
  String dating_guidedTip(String name) {
    return 'Consejo: haz una pregunta de seguimiento sobre algo que dijo $name.';
  }

  @override
  String get dating_guided_good_saturday => '¿Cómo es un buen sábado para ti?';

  @override
  String get dating_guided_food_every_week => '¿Qué comida podrías comer todas las semanas?';

  @override
  String get dating_guided_looking_forward => '¿Qué esperas con ilusión este mes?';

  @override
  String get dating_guided_proud_of => '¿De qué te sientes orgulloso que la gente no suele preguntarte?';

  @override
  String get dating_guided_laugh_with => '¿Con quién te ríes más?';

  @override
  String get dating_guided_where_you_grew_up => '¿Qué aprendiste del lugar donde creciste?';

  @override
  String get dating_guided_good_relationship => '¿Cómo es para ti una buena relación, día a día?';

  @override
  String get dating_guided_time_with_family => '¿Cómo te gusta pasar el tiempo con la familia?';

  @override
  String get dating_guided_before_first_meeting => '¿Qué te gustaría que alguien supiera antes de un primer encuentro?';

  @override
  String get dating_timeboxDay7 => '¿Planear un primer encuentro?';

  @override
  String get dating_timeboxNotYet => 'Todavía no';

  @override
  String get dating_timeboxDay21 => '¿Seguir hablando o cerrar con amabilidad?';

  @override
  String get dating_timeboxKeep => 'Seguir hablando';

  @override
  String get dating_closeKindly => 'Cerrar con amabilidad';

  @override
  String get dating_closeKindlyTitle => '¿Enviar esto y terminar la conversación?';

  @override
  String get dating_closeKindlyMessage => 'Gracias por hablar conmigo. No creo que seamos un match y te deseo lo mejor.';

  @override
  String get dating_closeKindlySend => 'Enviar y terminar';

  @override
  String get dating_weMet => 'Nos conocimos';

  @override
  String get dating_weMetNoted => 'Anotado que se conocieron.';

  @override
  String get dating_guidedWaitingNoName => 'Tu respuesta se mostrará cuando los dos hayan respondido.';

  @override
  String get dating_planTitle => 'Planear un encuentro';

  @override
  String get dating_planCheck1 => 'Queden en un lugar público que los dos conozcan.';

  @override
  String get dating_planCheck2 => 'Ve y vuelve por tu cuenta.';

  @override
  String get dating_planCheck3 => 'Dile a alguien de confianza dónde estarás.';

  @override
  String get dating_planCheck4 => 'Sigan hablando aquí hasta que estés seguro.';

  @override
  String get dating_planCheck5 => 'Nunca envíes dinero a alguien a quien no hayas conocido.';

  @override
  String get dating_planWhen => '¿Cuándo?';

  @override
  String get dating_planPickWhen => 'Elegir fecha y hora';

  @override
  String get dating_planWhere => '¿Dónde?';

  @override
  String get dating_planWhereHint => 'Un lugar público que los dos conozcan';

  @override
  String get dating_planShare => 'Compartir mi plan';

  @override
  String get dating_planSms => 'Enviar como mensaje de texto';

  @override
  String dating_planShareText(String date, String time, String place, String checkin) {
    return 'Voy a conocer a alguien de Attune el $date a las $time en $place. Te escribiré antes de las $checkin.';
  }

  @override
  String get dating_planCheckOnMe => 'Comprobar cómo estoy';

  @override
  String dating_planCheckinSet(String day, String time) {
    return 'Attune comprobará cómo estás el $day a las $time.';
  }

  @override
  String get dating_planCheckinNoPush => 'Attune no puede enviar notificaciones a este teléfono, así que el aviso de comprobación no te llegará aquí. Usa Compartir mi plan para avisar a alguien de confianza.';

  @override
  String get dating_planCheckOnMeOffline => 'Comprobar cómo estoy necesita conexión.';

  @override
  String get dating_planCheckinUnknown => 'Attune no pudo comprobar si hay un aviso de comprobación programado. Aun así, puedes cancelar uno.';

  @override
  String get dating_planCheckinCancel => 'Cancelar la comprobación';

  @override
  String get dating_planCheckinInvalid => 'Elige una hora de encuentro que aún no haya pasado, dentro de la próxima semana.';

  @override
  String get dating_checkinTitle => '¿Cómo fue?';

  @override
  String get dating_checkinOk => 'Estoy bien';

  @override
  String get dating_checkinHelp => 'Pedir ayuda';

  @override
  String get dating_checkinNotNow => 'Ahora no';

  @override
  String get dating_checkinHelpTitle => '¿Mostrar números de emergencia?';

  @override
  String get dating_checkinHelpShow => 'Mostrar';

  @override
  String get dating_checkinMessageSomeone => 'Escribe a alguien de confianza';

  @override
  String dating_checkinHelpText(String place) {
    return 'Necesito ayuda. Estoy en $place. Por favor, llámame.';
  }

  @override
  String get dating_checkinHelpTextNoPlace => 'Necesito ayuda. Por favor, llámame.';

  @override
  String get dating_guidedAnswerHint => 'Escribe tu respuesta';

  @override
  String dating_reportTitle(String name) {
    return 'Denunciar a $name';
  }

  @override
  String get dating_reportTitleNoName => 'Denunciar a esta persona';

  @override
  String get dating_report => 'Denunciar';

  @override
  String get dating_reportWhat => '¿Qué pasó?';

  @override
  String get dating_reportUnderage => 'Podría ser menor de 18 años';

  @override
  String get dating_reportCsam => 'Contenido sexual que involucra a un menor';

  @override
  String get dating_reportChildSafety => 'Preguntó por menores o por tener acceso a ellos';

  @override
  String get dating_reportThreatToLife => 'Amenazó con matar o herir gravemente a alguien';

  @override
  String get dating_reportSextortion => 'Amenaza con compartir imágenes mías';

  @override
  String get dating_reportMoney => 'Me pidió dinero';

  @override
  String get dating_reportThreats => 'Me amenazó';

  @override
  String get dating_reportEntrapment => 'Creo que es un perfil falso creado para atrapar a personas';

  @override
  String get dating_reportHarassment => 'Me acosa';

  @override
  String get dating_reportExplicit => 'Envió mensajes sexuales que no quería';

  @override
  String get dating_reportImpersonation => 'Usa las fotos o la identidad de otra persona';

  @override
  String get dating_reportMarried => 'Casado o en una relación';

  @override
  String get dating_reportSpam => 'Spam o vende algo';

  @override
  String get dating_reportOther => 'Otra cosa';

  @override
  String get dating_reportMore => 'Cuéntanos más (opcional)';

  @override
  String dating_reportBlock(String name) {
    return 'Bloquear también a $name';
  }

  @override
  String get dating_reportBlockNoName => 'Bloquear también a esta persona';

  @override
  String get dating_reportSend => 'Enviar denuncia';

  @override
  String get dating_reportOffline => 'Estás sin conexión. Tu denuncia necesitará conexión; no se ha enviado nada.';

  @override
  String get dating_reportSentTitle => 'Gracias por avisarnos';

  @override
  String dating_reportSent(String within, String number) {
    return 'Una persona revisa cada denuncia, y procuramos mirar las denuncias como esta en un plazo de $within. Si estás en peligro ahora, llama al $number.';
  }

  @override
  String dating_reportSentNoNumber(String within) {
    return 'Una persona revisa cada denuncia, y procuramos mirar las denuncias como esta en un plazo de $within. Si estás en peligro ahora, llama al número de emergencias de tu país.';
  }

  @override
  String dating_reportSentTesting(String number) {
    return 'En las pruebas, las denuncias van a la cola de revisión de prueba. Si estás en peligro ahora, llama al $number.';
  }

  @override
  String get dating_reportSentTestingNoNumber => 'En las pruebas, las denuncias van a la cola de revisión de prueba. Si estás en peligro ahora, llama al número de emergencias de tu país.';

  @override
  String dating_reportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String dating_reportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get dating_reportScam => 'Hiciste lo correcto. Los estafadores son hábiles; no es culpa tuya.';

  @override
  String get dating_endedReportLine => 'Todavía puedes denunciar un problema durante 30 días.';

  @override
  String dating_reportNotBlocked(String name) {
    return 'Tu denuncia se envió, pero no se pudo bloquear a $name. Puedes intentarlo de nuevo más tarde.';
  }

  @override
  String get dating_reportNotBlockedNoName => 'Tu denuncia se envió, pero no se pudo bloquear a esta persona. Puedes intentarlo de nuevo más tarde.';

  @override
  String dating_reportSentNoTime(String number) {
    return 'Tu denuncia está en la cola de revisión. Si estás en peligro ahora, llama al $number.';
  }

  @override
  String get dating_reportSentNoTimeNoNumber => 'Tu denuncia está en la cola de revisión. Si estás en peligro ahora, llama al número de emergencias de tu país.';

  @override
  String dating_reportNotBlockedEnded(String name) {
    return 'Tu denuncia se envió, pero no se pudo bloquear a $name.';
  }

  @override
  String get dating_reportNotBlockedEndedNoName => 'Tu denuncia se envió, pero no se pudo bloquear a esta persona.';

  @override
  String dating_reportDanger(String number) {
    return 'Si estás en peligro ahora, llama al $number.';
  }

  @override
  String get dating_reportDangerNoNumber => 'Si estás en peligro ahora, llama al número de emergencias de tu país.';

  @override
  String get dating_restrictedSeeWhy => 'Ver por qué';

  @override
  String get dating_restrictedLoading => 'Comprobando tu cuenta de Citas.';

  @override
  String get dating_restrictedNone => 'Nada restringe tu cuenta de Citas.';

  @override
  String dating_restrictedAbout(String label) {
    return 'Sobre: $label';
  }

  @override
  String dating_restrictedReason(String label) {
    return 'Motivo: $label.';
  }

  @override
  String get dating_restrictedHold => 'Tu perfil de Citas está en pausa mientras investigamos una denuncia. Esto todavía no es una decisión. Procuramos terminar en un plazo de 24 horas.';

  @override
  String get dating_restrictedVerifyId => 'Verificar con documento de identidad';

  @override
  String dating_restrictedUntil(String date) {
    return 'Tu cuenta de Citas está restringida hasta el $date.';
  }

  @override
  String get dating_restrictedMeans => 'Qué significa esto: hasta entonces no te pueden presentar a nadie ni puedes enviar mensajes de Citas. El resto de Attune funciona como siempre.';

  @override
  String get dating_restrictedClosed => 'Tu cuenta de Citas se ha cerrado.';

  @override
  String get dating_appeal => 'Apelar';

  @override
  String get dating_appealHint => 'Cuéntanos qué pasó';

  @override
  String get dating_appealSend => 'Enviar apelación';

  @override
  String get dating_appealSent => 'Apelación enviada. Una persona distinta de la que tomó la primera decisión la revisará en un plazo de 7 días.';

  @override
  String get dating_appealAccepted => 'Se aceptó tu apelación. Citas vuelve a estar disponible.';

  @override
  String get dating_appealRejected => 'Lo hemos revisado de nuevo y la decisión se mantiene.';

  @override
  String get dating_reasonUnderage => 'Dudas sobre la edad';

  @override
  String get dating_reasonCsam => 'Contenido sexual que involucra a un menor';

  @override
  String get dating_reasonChildSafety => 'La seguridad de los menores';

  @override
  String get dating_reasonThreatToLife => 'Amenazar con matar o herir gravemente a alguien';

  @override
  String get dating_reasonSextortion => 'Amenazar con compartir las imágenes de alguien';

  @override
  String get dating_reasonMoney => 'Pedir dinero';

  @override
  String get dating_reasonThreats => 'Amenazar a alguien';

  @override
  String get dating_reasonEntrapment => 'Un perfil creado para atrapar a personas';

  @override
  String get dating_reasonHarassment => 'Acoso';

  @override
  String get dating_reasonExplicit => 'Mensajes sexuales que alguien no quería';

  @override
  String get dating_reasonImpersonation => 'Usar las fotos o la identidad de otra persona';

  @override
  String get dating_reasonMarried => 'Estar casado o en una relación';

  @override
  String get dating_reasonSpam => 'Spam o ventas';

  @override
  String get dating_reasonOther => 'Incumplir las normas de Citas';

  @override
  String get dating_appealOnce => 'Puedes apelar una vez. Añade todo lo que quieras que sepamos antes de enviarla.';

  @override
  String dating_appealCount(int count, int max) {
    return 'Opcional. $count de $max caracteres';
  }

  @override
  String get dating_appealAcceptedPaused => 'Se aceptó tu apelación. Reanuda Citas cuando estés listo.';

  @override
  String dating_restrictedVerifyHelp(String email) {
    return 'Verificar con documento de identidad abre un correo a nuestro equipo de soporte en $email. Adjunta una foto de un documento de identidad oficial que muestre tu fecha de nacimiento.';
  }

  @override
  String dating_restrictedNoMail(String email) {
    return 'No se abrió ninguna app de correo. Puedes escribir a $email.';
  }

  @override
  String get dating_restrictedHoldPlain => 'Tu perfil de Citas está en pausa mientras investigamos algo.';

  @override
  String dating_restrictedIdCode(String code) {
    return 'Incluye este código en tu correo: $code';
  }

  @override
  String get dating_unlockCaptureLine => 'Deja de grabar o de compartir tu pantalla para introducir tu PIN.';

  @override
  String get dating_tripAwayTitle => 'Citas está oculto mientras estás fuera';

  @override
  String dating_tripAwayBody(String country) {
    return 'Mientras estés en $country, tu sección de Citas está oculta en este teléfono y no se te presenta a nadie nuevo. Tus conversaciones están a salvo y vuelven cuando te vayas.';
  }

  @override
  String get dating_tripAwayBodyNoPlace => 'Mientras estés fuera, tu sección de Citas está oculta en este teléfono y no se te presenta a nadie nuevo. Tus conversaciones están a salvo y vuelven cuando regreses.';

  @override
  String get dating_tripSameGenderTitle => 'Algunas presentaciones están en pausa mientras estás fuera';

  @override
  String dating_tripSameGenderBody(String country) {
    return 'Mientras estés en $country, las presentaciones entre personas del mismo género están desactivadas para ti, y las que ya tienes están ocultas en este teléfono. Vuelven cuando te vayas.';
  }

  @override
  String get dating_tripSameGenderBodyNoPlace => 'Mientras estés fuera, las presentaciones entre personas del mismo género están desactivadas para ti, y las que ya tienes están ocultas en este teléfono. Vuelven cuando regreses.';

  @override
  String get dating_tripKeepHidden => 'Mantenerlo oculto';

  @override
  String get dating_tripShowAnyway => 'Mostrarlo igualmente en este teléfono';

  @override
  String get dating_tripPause => 'Pausar Citas';

  @override
  String get dating_tripSetPin => 'Configurar un PIN';

  @override
  String get dating_tripMore => 'Qué significa esto';

  @override
  String get dating_appealSentTesting => 'Apelación enviada. Una persona distinta de la que tomó la primera decisión la revisará.';

  @override
  String get appIcon_title => 'Icono de la app';

  @override
  String get appIcon_intro => 'A algunas personas les gusta que sus apps tengan un aspecto discreto. Cambia el icono de tu pantalla de inicio; Attune funciona igual.';

  @override
  String get appIcon_attune => 'Attune';

  @override
  String get appIcon_plain => 'Discreto';

  @override
  String get appIcon_ios => 'Verás un mensaje cuando cambie el icono.';

  @override
  String get appIcon_android => 'Tu teléfono puede cerrar Attune mientras cambia el icono, y el icono puede moverse o salir de tu pantalla de inicio. Sigue en tu lista de apps.';

  @override
  String get appIcon_failed => 'No cambió. Inténtalo de nuevo.';

  @override
  String get appIcon_unsupported => 'Este teléfono no puede cambiar el icono de Attune.';

  @override
  String get dating_readyPlainIcon => 'A algunas personas les gusta que sus apps tengan un aspecto discreto.';

  @override
  String get dating_readyPlainIconButton => 'Elegir un icono de la app';

  @override
  String get dating_linkBecome => 'Ser pareja en Attune';

  @override
  String get dating_linkAgreeingTitle => '¿Qué estamos aceptando?';

  @override
  String get dating_linkAgreeingBody => 'Los perfiles de Citas de los dos se pausan. Compartirán un espacio privado para los dos. Cualquiera de los dos puede terminarlo en cualquier momento.';

  @override
  String dating_linkKeep(String name) {
    return 'Conservar nuestros primeros mensajes como una tarjeta «Cómo nos conocimos» (solo si $name también está de acuerdo)';
  }

  @override
  String dating_linkAsk(String name) {
    return 'Preguntar a $name';
  }

  @override
  String get dating_linkNotNow => 'Ahora no';

  @override
  String dating_linkAskedYou(String name) {
    return '$name quiere que sean pareja en Attune.';
  }

  @override
  String get dating_linkSee => 'Ver qué significa esto';

  @override
  String get dating_linkYes => 'Sí, hagámoslo';

  @override
  String get dating_linkNotRightNow => 'Ahora no';

  @override
  String dating_linkNotReady(String name) {
    return '$name aún no está listo.';
  }

  @override
  String get dating_linkDecided => 'Lo decidieron juntos.';

  @override
  String get dating_linkDecidedBody => 'Sus perfiles de Citas están en pausa.';

  @override
  String get dating_linkOffline => 'Estás sin conexión. Aún no ha cambiado nada.';

  @override
  String dating_linkAsked(String name) {
    return 'Le has preguntado a $name.';
  }

  @override
  String get dating_linkTakeBack => 'Retirarlo';

  @override
  String get dating_linkUnavailable => 'Esto no es posible ahora mismo.';

  @override
  String dating_linkMatchedChip(String date) {
    return 'El día en que hicieron match: $date';
  }

  @override
  String get dating_linkOfferTitle => '¿Eliminar tu perfil de Citas y tus preferencias?';

  @override
  String get dating_linkOfferBody => 'Puedes volver a configurar Citas más adelante.';

  @override
  String get dating_linkOfferDelete => 'Eliminar mis datos de Citas';

  @override
  String get dating_linkOfferKeep => 'Conservar por ahora';

  @override
  String get dating_howWeMetRow => 'Cómo nos conocimos';

  @override
  String get dating_howWeMetRowHint => 'Abre sus primeros mensajes';

  @override
  String get dating_howWeMetIntro => 'Sus primeros mensajes, tal como los vieron los dos.';

  @override
  String get dating_howWeMetYou => 'Tú';

  @override
  String get dating_howWeMetThem => 'Tu pareja';

  @override
  String get todos_title => 'Pendientes';

  @override
  String get todos_seeAll => 'Ver todo';

  @override
  String get todos_filterMine => 'Míos';

  @override
  String get todos_filterCouple => 'De los dos';

  @override
  String get todos_filterOverdue => 'Vencidos';

  @override
  String get todos_assigneeYou => 'Tú';

  @override
  String get todos_assigneePartner => 'Tu pareja';

  @override
  String get todos_overdue => 'Vencido';

  @override
  String get todos_emptyMine => 'Nada en tu lista';

  @override
  String get todos_emptyCouple => 'Aún no hay pendientes';

  @override
  String get todos_emptyOverdue => 'Nada vencido';

  @override
  String get todos_emptyDetail => 'Añádelo en la categoría Pendientes, o dale un responsable o una fecha límite a cualquier elemento de una lista, y aparecerá aquí.';

  @override
  String get todos_loading => 'Cargando pendientes';

  @override
  String get todos_ticked => 'Marcado como hecho';

  @override
  String get todos_undo => 'Deshacer';

  @override
  String get todos_alreadyDone => 'Ya estaba hecho. Ha pasado al siguiente.';

  @override
  String get todos_truncated => 'Se muestran los primeros 200.';

  @override
  String todos_notDone(String text) {
    return '$text, sin hacer';
  }

  @override
  String get todos_bill => 'Factura';

  @override
  String todos_billSemantics(String text, String date, String plan) {
    return '$text, factura que vence el $date, en $plan';
  }

  @override
  String todos_billOverdueSemantics(String text, String date, String plan) {
    return '$text, factura vencida desde el $date, en $plan';
  }

  @override
  String get todos_openPlan => 'Abrir el plan';

  @override
  String get todos_changeDue => 'Cambiar la fecha límite';

  @override
  String get todos_noDue => 'Sin fecha límite';

  @override
  String get todos_assignTo => 'Asignar a';

  @override
  String get todos_editDetails => 'Editar detalles';

  @override
  String get todos_assignMe => 'A mí';

  @override
  String get todos_assignNoOne => 'A nadie';

  @override
  String get todos_filterDone => 'Hechos';

  @override
  String get todos_emptyDone => 'Nada marcado como hecho en los últimos 30 días.';

  @override
  String get todos_doneTruncated => 'Los más antiguos se quedan en sus planes.';

  @override
  String todos_done(String text) {
    return '$text, hecho';
  }

  @override
  String get todos_tickedByYou => 'Marcado por ti';

  @override
  String todos_tickedBy(String name) {
    return 'Marcado por $name';
  }

  @override
  String get todos_tickedByPartner => 'Marcado por tu pareja';

  @override
  String get todos_unticked => 'Desmarcado';

  @override
  String get todos_yourTurn => 'Tu turno';

  @override
  String todos_partnerTurn(String name) {
    return 'Turno de $name';
  }

  @override
  String get todos_filterToday => 'Hoy';

  @override
  String get todos_filterUpcoming => 'Próximos';

  @override
  String get todos_emptyToday => 'Nada vence hoy';

  @override
  String get todos_emptyUpcoming => 'Nada próximo';

  @override
  String get todos_emptyDatedDetail => 'Dale una fecha límite a un pendiente y aparecerá aquí.';

  @override
  String get todos_tomorrow => 'Mañana';

  @override
  String get notif_planningSection => 'Planes';

  @override
  String get notif_todoReminders => 'Recordatorios de pendientes';

  @override
  String get notif_todoRemindersSub => 'Un recordatorio por la mañana el día en que vence un pendiente.';

  @override
  String get notif_goalNudges => 'Avisos de metas';

  @override
  String get notif_goalNudgesSub => 'Como máximo una vez por semana, cuando una meta va por detrás de su ritmo.';

  @override
  String get dictation_dictate => 'Dictar';

  @override
  String get dictation_stop => 'Dejar de dictar';

  @override
  String get dictation_listening => 'Escuchando';

  @override
  String get dictation_stopped => 'Dictado detenido';

  @override
  String get dictation_permissionTitle => 'Habla en lugar de escribir';

  @override
  String get dictation_permissionBody => 'Attune convierte lo que dices en texto, justo donde estás escribiendo. Solo escucha mientras el micrófono está activado y no graba ni guarda nada de lo que dices. El reconocimiento de voz de tu propio teléfono hace la escucha, en el propio teléfono cuando puede; cuando no puede, tu teléfono puede usar el servicio de voz de Apple o de Google, igual que el dictado del propio teclado.';

  @override
  String get dictation_permissionContinue => 'Continuar';

  @override
  String get dictation_permissionNotNow => 'Ahora no';

  @override
  String get dictation_needsPermission => 'El dictado necesita el micrófono. Toca de nuevo el micrófono cuando estés listo.';

  @override
  String get dictation_needsPermissionInSettings => 'El dictado necesita el micrófono y el reconocimiento de voz. Puedes activarlos en Ajustes.';

  @override
  String get dictation_openSettings => 'Abrir Ajustes';

  @override
  String get dictation_unavailable => 'El dictado no está disponible en este teléfono.';

  @override
  String get dictation_noSpeech => 'No te entendí. Inténtalo de nuevo cuando estés listo.';

  @override
  String get dictation_network => 'El dictado no está disponible ahora mismo. Tu texto está como lo dejaste.';

  @override
  String get dictation_busy => 'El servicio de voz de tu teléfono está ocupado. Inténtalo de nuevo en un momento.';

  @override
  String get dictation_voiceMessageRecording => 'Termina primero tu mensaje de voz.';

  @override
  String get dictation_full => 'Esto es todo lo que cabe aquí.';

  @override
  String get dictation_languageUnavailable => 'El dictado no está disponible en este idioma en este teléfono.';

  @override
  String get dictation_offlineUnavailable => 'El dictado necesita el reconocimiento de voz sin conexión de tu teléfono para este idioma.';

  @override
  String get planningSetup_title => 'Configura tu diario';

  @override
  String get planningSetup_skip => 'Omitir la configuración';

  @override
  String get planningSetup_weddingQuestion => '¿Cuándo es la boda?';

  @override
  String get planningSetup_weddingHint => 'Va en Eventos, con una cuenta atrás hasta el día.';

  @override
  String get planningSetup_weddingRow => 'El día';

  @override
  String get planningSetup_visitQuestion => '¿Cuándo es tu próxima visita?';

  @override
  String get planningSetup_visitHint => 'Va en un plan para la visita, con una cuenta atrás.';

  @override
  String get planningSetup_visitRow => 'Próxima visita';

  @override
  String get planningSetup_chooseDate => 'Elegir una fecha';

  @override
  String get planningSetup_notSure => 'Aún no lo sé';

  @override
  String get planningSetup_billsQuestion => '¿Qué facturas comparten?';

  @override
  String get planningSetup_billsHint => 'El plan de facturas de este mes empieza con estas.';

  @override
  String get planningSetup_billRent => 'Alquiler';

  @override
  String get planningSetup_billElectricity => 'Electricidad';

  @override
  String get planningSetup_billWater => 'Agua';

  @override
  String get planningSetup_billInternet => 'Internet';

  @override
  String get planningSetup_billTv => 'TV';

  @override
  String get planningSetup_billOther => 'Otra cosa';

  @override
  String get planningSetup_ideasQuestion => '¿Qué les gusta hacer en una cita?';

  @override
  String get planningSetup_ideasHint => 'Van a una lista de ideas para citas.';

  @override
  String get planningSetup_ideaDinnerOut => 'Cenar fuera';

  @override
  String get planningSetup_ideaMovies => 'Cine';

  @override
  String get planningSetup_ideaCooking => 'Cocinar juntos';

  @override
  String get planningSetup_ideaWalks => 'Paseos';

  @override
  String get planningSetup_ideaLiveMusic => 'Música en vivo';

  @override
  String get planningSetup_ideaGamesNight => 'Noche de juegos';

  @override
  String get planningSetup_ideaNewFood => 'Probar comida nueva';

  @override
  String get planningSetup_picksQuestion => '¿Qué tienen en mente ahora mismo?';

  @override
  String get planningSetup_picksHint => 'Elige las que quieras. Cada una inicia un plan.';

  @override
  String get planningSetup_pickTrip => 'Un viaje';

  @override
  String get planningSetup_pickSaving => 'Ahorrar para algo';

  @override
  String get planningSetup_pickMoving => 'Mudarse de casa';

  @override
  String get planningSetup_pickWedding => 'Nuestra boda';

  @override
  String get planningSetup_pickBaby => 'Un bebé en camino';

  @override
  String get planningSetup_pickTodos => 'Pendientes del día a día';

  @override
  String get planningSetup_finish => 'Terminar';

  @override
  String get planningSetup_failed => 'No se pudo configurar tu diario ahora mismo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get planningSetup_ready => 'Tu diario está listo.';

  @override
  String get planningSetup_alreadySetUp => 'Tu diario ya está configurado.';

  @override
  String planningSetup_setUpBy(String name) {
    return '$name configuró tu diario.';
  }

  @override
  String partnerTicks_one(String name, String task) {
    return '$name marcó «$task» como hecho.';
  }

  @override
  String partnerTicks_many(String name, int count) {
    return '$name marcó $count pendientes como hechos.';
  }

  @override
  String partnerTicks_oneUnnamed(String task) {
    return 'Tu pareja marcó «$task» como hecho.';
  }

  @override
  String partnerTicks_manyUnnamed(int count) {
    return 'Tu pareja marcó $count pendientes como hechos.';
  }

  @override
  String get partnerTicks_see => 'Ver';

  @override
  String get planning_errClosed => 'Planes está cerrado para esta relación.';

  @override
  String get planning_errSignInAgain => 'Inicia sesión de nuevo para seguir haciendo planes.';

  @override
  String get planning_errRemovedByPartner => 'Tu pareja eliminó eso.';

  @override
  String get planning_errPartnerChangedThis => 'Tu pareja acaba de cambiar esto.';

  @override
  String get planning_errLimitBlocksPerEntry => 'Esta página está llena. Quita un bloque para añadir otro.';

  @override
  String get planning_errLimitItemsPerBlock => 'Esta lista está llena. Empieza una lista nueva para añadir más.';

  @override
  String get planning_errLimitCategories => 'Ya tienes el máximo de categorías permitidas. Oculta o elimina una primero.';

  @override
  String get planning_errLimitTextTooLong => 'Ese texto es demasiado largo. Divídelo en dos bloques.';

  @override
  String get planning_errLimitPinned => 'Puedes fijar hasta 20 planes aquí. Desfija uno para fijar este.';

  @override
  String get planning_errLimitTableRows => 'Esta tabla está llena (500 filas). Empieza una tabla nueva para añadir más.';

  @override
  String get planning_errLimitContributions => 'Esta meta está llena (5,000 entradas). Empieza una nueva para seguir.';

  @override
  String get planning_errHabitDayTaken => 'Ya está contado para ese día.';

  @override
  String get planning_errPickDuplicate => 'Eso ya está en la lista.';

  @override
  String get planning_errGoalBelowZero => 'Eso dejaría esta meta por debajo de cero. Primero deshaz una línea de «Descontado».';

  @override
  String get planning_errLimitPhotos => 'Un bloque de fotos admite 10 fotos. Añade otro bloque de fotos.';

  @override
  String get planning_errLimitGeneric => 'Eso supera el límite. Hazlo más corto e inténtalo de nuevo.';

  @override
  String get planning_errInvalidTitle => 'Ponle un título (hasta 120 caracteres).';

  @override
  String get planning_errInvalidName => 'Ponle un nombre (hasta 40 caracteres).';

  @override
  String get planning_errInvalidText => 'Escribe algo (hasta 500 caracteres).';

  @override
  String get planning_errInvalidAttribute => 'Parte del formato no es compatible. Quítalo y guarda de nuevo.';

  @override
  String get planning_errInvalidUrl => 'Escribe una dirección web que empiece por http:// o https://.';

  @override
  String get planning_errInvalidAmount => 'Escribe para qué fue y un importe como 12.50.';

  @override
  String get planning_errInvalidSplitShare => 'Su parte no puede ser mayor que el importe.';

  @override
  String get planning_errInvalidSplitPct => 'Escribe un porcentaje de 0 a 100';

  @override
  String get planning_errInvalidRepeat => 'Una factura solo puede repetirse cada mes.';

  @override
  String get planning_errInvalidLabel => 'Ponle un nombre (hasta 120 caracteres).';

  @override
  String get planning_errInvalidCurrency => 'Elige una moneda.';

  @override
  String get planning_errInvalidColumns => 'Ponle nombre a cada columna (hasta 40 caracteres).';

  @override
  String get planning_errInvalidPhoto => 'No se pudo añadir esa foto. Prueba con otra.';

  @override
  String get planning_errInvalidGeneric => 'No se pudo guardar. Revísalo e inténtalo de nuevo.';

  @override
  String get planning_errNetworkError => 'No se pudo conectar con Attune. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get planning_errPlusRequired => 'Esto forma parte de Plus.';

  @override
  String get planning_homeSearchTooltip => 'Buscar planes';

  @override
  String get planning_homeAboutTooltip => 'Acerca del diario en pareja';

  @override
  String get planning_homeTabPlanning => 'Planes';

  @override
  String get planning_homeTabCalendar => 'Calendario';

  @override
  String get planning_homeLoadingCategories => 'Cargando categorías';

  @override
  String planning_homeHiddenCount(int count) {
    return 'Ocultas ($count)';
  }

  @override
  String get planning_homeNewCategory => 'Nueva categoría';

  @override
  String get planning_homeSharedTitle => 'Compartido entre ustedes dos';

  @override
  String get planning_homeSharedBody => 'Todo lo de aquí es compartido: cualquiera de ustedes puede añadir, editar o eliminar cualquier plan, y los dos ven cada cambio. Para pensamientos solo tuyos, usa tu Diario de reflexión: solo tú puedes verlo.';

  @override
  String get planning_homeDoneTitle => '¿Terminaron un plan?';

  @override
  String get planning_homeDoneBody => 'Márcalo como hecho, o elige «Dejar a un lado con calma» en su menú para archivarlo sin ruido: nadie recibe aviso, sus recordatorios se detienen y Reabrir lo trae de vuelta.';

  @override
  String get planning_homeStartFromIdea => 'Empieza con una idea';

  @override
  String get planning_homeSuggestedForYou => 'Sugerido para ti';

  @override
  String get planning_homeMoreIdeas => 'Más ideas';

  @override
  String get planning_homeBlankCategory => 'Categoría en blanco';

  @override
  String get planning_homeBlankCategoryHint => 'Ponle nombre y arma tú mismo su plantilla';

  @override
  String get planning_homeLoadingIdeas => 'Cargando ideas';

  @override
  String get planning_homeIdeasError => 'No se pudieron cargar las ideas. Aún puedes empezar una categoría en blanco.';

  @override
  String get planning_homeOpeningMap => 'Abriendo el mapa…';

  @override
  String get planning_newPlanDatesHelp => 'Sus fechas';

  @override
  String get planning_newPlanWhereTitle => '¿A dónde van?';

  @override
  String get planning_newPlanWhenTitle => '¿Qué día es?';

  @override
  String get planning_newPlanCreate => 'Crear';

  @override
  String get planning_newPlanNext => 'Siguiente';

  @override
  String get planning_newPlanTitleLabel => 'Título';

  @override
  String get planning_newPlanTitleError => 'Ponle un título';

  @override
  String get planning_newPlanUseTemplate => 'Usar plantilla';

  @override
  String get planning_newPlanUseTemplatePlus => 'Usar plantilla, función de Plus';

  @override
  String get planning_newPlanStartBlank => 'Empezar en blanco';

  @override
  String planning_newPlanIdeaPicked(String idea) {
    return 'Añadiremos al plan de qué trata $idea y cosas para probar.';
  }

  @override
  String get planning_newPlanBrowseIdeas => '¿Necesitan una idea? Ver ideas';

  @override
  String get planning_newPlanDatesKnown => 'Las sé';

  @override
  String get planning_newPlanPickDates => 'Elegir las fechas';

  @override
  String get planning_newPlanDatesLater => 'Aún no';

  @override
  String get planning_newPlanDatesLaterSubtitle => 'Elíjanlas juntos en el plan';

  @override
  String get planning_newPlanPickDate => 'Elegir la fecha';

  @override
  String get planning_newPlanBudget => 'Presupuesto';

  @override
  String get planning_newPlanDetailMoney => '¿Para cuánto están ahorrando?';

  @override
  String get planning_newPlanDetailCount => '¿Qué número quieren alcanzar?';

  @override
  String get planning_newPlanDetailChecklist => '¿Para cuándo quieren tenerlo listo?';

  @override
  String get planning_newPlanDetailHabit => '¿Cuántas veces por semana?';

  @override
  String get planning_newPlanTarget => 'Meta';

  @override
  String get planning_newPlanTargetNumber => 'Número meta';

  @override
  String get planning_newPlanSavedSoFar => 'Ahorrado hasta ahora';

  @override
  String get planning_newPlanDoneSoFar => 'Hecho hasta ahora';

  @override
  String get planning_newPlanDestination => 'Destino';

  @override
  String get planning_newPlanSearchPlace => 'Buscar un lugar';

  @override
  String get planning_newPlanTheDay => 'El día';

  @override
  String get planning_newPlanWhenLater => '¿Aún no están seguros? Créenlo ahora y añadan el día más tarde.';

  @override
  String get planning_newPlanTargetDate => 'Fecha meta';

  @override
  String get planning_newPlanChooseOne => 'Elige una opción o toca Omitir';

  @override
  String get planning_newPlanSkip => 'Omitir';

  @override
  String planning_newPlanRange(String start, String end) {
    return 'Del $start al $end';
  }

  @override
  String get planning_newPlanSelected => 'Seleccionado';

  @override
  String planning_newPlanTimesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces por semana',
      one: 'Una vez por semana',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToday => 'Hoy';

  @override
  String get planning_countdownTomorrow => 'Mañana';

  @override
  String get planning_countdownYesterday => 'Ayer';

  @override
  String planning_countdownDaysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace $count día',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faltan $count días',
      one: 'falta $count día',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownChooseTitle => 'Contar hasta';

  @override
  String get planning_countdownDateFallback => 'Fecha';

  @override
  String get planning_countdownSingleDate => 'Una sola fecha';

  @override
  String get planning_countdownDateRange => 'Una fecha de inicio y una de fin';

  @override
  String get planning_countdownRemoveDate => 'Quitar la fecha';

  @override
  String get planning_countdownPartnerChangedCountdown => 'Tu pareja acaba de cambiar la cuenta regresiva. Se muestra la suya.';

  @override
  String get planning_countdownPartnerChangedDate => 'Tu pareja acaba de cambiar esta fecha. Se muestra la suya.';

  @override
  String get planning_countdownDefaultTitle => 'Cuenta regresiva';

  @override
  String planning_countdownSemantics(String title, String chip, String line, String days) {
    return 'Cuenta regresiva, $title. $chip, $line. $days';
  }

  @override
  String planning_countdownDaysGone(int gone, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total días',
      one: '$total día',
    );
    return '$gone de $_temp0 ya pasaron.';
  }

  @override
  String planning_countdownDaysTogether(int day, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total días',
      one: '$total día',
    );
    return 'Día $day de $_temp0 juntos.';
  }

  @override
  String get planning_countdownTogetherNow => 'Juntos ahora';

  @override
  String planning_countdownDayOf(int day, int total) {
    return 'Día $day de $total';
  }

  @override
  String get planning_countdownAllDaysGone => 'Ya pasaron todos sus días.';

  @override
  String get planning_countdownNoDateYet => 'Aún sin fecha';

  @override
  String get planning_countdownPickDate => 'Elegir una fecha';

  @override
  String planning_countdownNoDateSemantics(String title) {
    return 'Cuenta regresiva, $title. Aún sin fecha. Elige una fecha.';
  }

  @override
  String planning_countdownCountsTo(String title) {
    return 'Cuenta hasta: $title';
  }

  @override
  String get planning_countdownAddDateHintPoll => 'Fijen una fecha en la encuesta y la cuenta regresiva empieza.';

  @override
  String get planning_countdownAddDateHint => 'Añadan una fecha a este plan y la cuenta regresiva empieza.';

  @override
  String planning_countdownDayUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToGoCaption => 'por delante';

  @override
  String get planning_countdownAgoCaption => 'atrás';

  @override
  String planning_countdownSaid(String headline, String line) {
    return 'Cuenta regresiva. $headline. $line';
  }

  @override
  String get planning_countdownThePoll => 'la encuesta';

  @override
  String planning_countdownReadyWorks(String range, String couple) {
    return '$range funciona para $couple';
  }

  @override
  String get planning_countdownLockStarts => 'Confírmenla y la cuenta regresiva empieza.';

  @override
  String get planning_countdownPickYourDates => 'Elijan sus fechas';

  @override
  String planning_countdownSuggestDates(String poll) {
    return 'Propongan algunas fechas en $poll y la cuenta regresiva empieza.';
  }

  @override
  String planning_countdownMarkDates(String poll) {
    return 'Marca las fechas que te funcionan en $poll.';
  }

  @override
  String planning_countdownGoTo(String poll) {
    return 'Ir a $poll';
  }

  @override
  String planning_countdownTogetherSemantics(int day, int total) {
    return 'Cuenta regresiva. Juntos ahora. Día $day de $total';
  }

  @override
  String get planning_countdownLockIt => 'Confirmarlo';

  @override
  String get planning_dateIdea_beach_day_title => 'Día de playa';

  @override
  String get planning_dateIdea_beach_day_about => 'Un día entero junto al agua sin ningún otro lugar donde estar. El aire salado y la arena los hacen bajar el ritmo a los dos.';

  @override
  String get planning_dateIdea_beach_day_activity1 => 'Preparen un picnic y lleven un altavoz';

  @override
  String get planning_dateIdea_beach_day_activity2 => 'Construyan un castillo de arena y juzguen el del otro';

  @override
  String get planning_dateIdea_beach_day_activity3 => 'Naden y luego echen una siesta bajo una sombrilla';

  @override
  String get planning_dateIdea_beach_day_activity4 => 'Quédense a ver la puesta de sol';

  @override
  String get planning_dateIdea_hiking_title => 'Senderismo';

  @override
  String get planning_dateIdea_hiking_about => 'Elijan un sendero y recórranlo lado a lado. Caminar les da espacio para conversar de verdad.';

  @override
  String get planning_dateIdea_hiking_activity1 => 'Elijan un sendero que les guste a los dos';

  @override
  String get planning_dateIdea_hiking_activity2 => 'Lleven agua y algo para picar y compartir';

  @override
  String get planning_dateIdea_hiking_activity3 => 'Paren en el mejor mirador para sacar fotos';

  @override
  String get planning_dateIdea_hiking_activity4 => 'Intercambien historias en el camino de vuelta';

  @override
  String get planning_dateIdea_zoo_title => 'Zoológico';

  @override
  String get planning_dateIdea_zoo_about => 'Paseen entre los animales como niños otra vez. Es fácil reírse juntos cuando un mono se roba el show.';

  @override
  String get planning_dateIdea_zoo_activity1 => 'Que cada uno elija su animal favorito';

  @override
  String get planning_dateIdea_zoo_activity2 => 'Adivinen qué está pensando cada animal';

  @override
  String get planning_dateIdea_zoo_activity3 => 'Compartan algo de comer junto al estanque';

  @override
  String get planning_dateIdea_zoo_activity4 => 'Sáquense una foto tonta en la tienda de regalos';

  @override
  String get planning_dateIdea_picnic_in_the_park_title => 'Picnic en el parque';

  @override
  String get planning_dateIdea_picnic_in_the_park_about => 'Extiendan un mantel bajo un árbol y coman sin prisa. La comida sencilla al aire libre se siente como unas pequeñas vacaciones.';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity1 => 'Lleven comida que les encante a los dos';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity2 => 'Lleven una manta y una pelota';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity3 => 'Guarden los teléfonos por una hora';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity4 => 'Recuéstense y busquen formas en las nubes';

  @override
  String get planning_dateIdea_sunset_walk_title => 'Paseo al atardecer';

  @override
  String get planning_dateIdea_sunset_walk_about => 'Caminen mientras el día se refresca y el cielo cambia de color. Es una forma suave de cerrar el día juntos.';

  @override
  String get planning_dateIdea_sunset_walk_activity1 => 'Elijan una ruta con buena vista';

  @override
  String get planning_dateIdea_sunset_walk_activity2 => 'Tómense de la mano y caminen despacio';

  @override
  String get planning_dateIdea_sunset_walk_activity3 => 'Cuéntense lo mejor de su día';

  @override
  String get planning_dateIdea_sunset_walk_activity4 => 'Saquen una foto del cielo';

  @override
  String get planning_dateIdea_stargazing_title => 'Observar las estrellas';

  @override
  String get planning_dateIdea_stargazing_about => 'Busquen un lugar oscuro y miren hacia arriba juntos. Sentirse pequeños bajo el cielo hace que la conversación sea más profunda.';

  @override
  String get planning_dateIdea_stargazing_activity1 => 'Lleven una esterilla y una manta ligera';

  @override
  String get planning_dateIdea_stargazing_activity2 => 'Encuentren la estrella más brillante y pónganle nombre';

  @override
  String get planning_dateIdea_stargazing_activity3 => 'Pidan un deseo cada uno';

  @override
  String get planning_dateIdea_stargazing_activity4 => 'Quédense hasta ver una estrella fugaz';

  @override
  String get planning_dateIdea_fishing_title => 'Pesca';

  @override
  String get planning_dateIdea_fishing_about => 'Siéntense junto al agua con la caña echada y sin prisa. La espera tranquila ayuda a conversar con calma.';

  @override
  String get planning_dateIdea_fishing_activity1 => 'Elijan un lugar tranquilo junto a un río o un lago';

  @override
  String get planning_dateIdea_fishing_activity2 => 'Lleven algo para picar y bebidas frías';

  @override
  String get planning_dateIdea_fishing_activity3 => 'Vean quién pesca el primer pez';

  @override
  String get planning_dateIdea_fishing_activity4 => 'Cocinen lo que pesquen, si pueden';

  @override
  String get planning_dateIdea_botanical_garden_title => 'Jardín botánico';

  @override
  String get planning_dateIdea_botanical_garden_about => 'Paseen entre caminos de flores y árboles poco comunes. Es tranquilo, bonito y no pesa en el presupuesto.';

  @override
  String get planning_dateIdea_botanical_garden_activity1 => 'Busquen la planta más rara que encuentren';

  @override
  String get planning_dateIdea_botanical_garden_activity2 => 'Siéntense en un banco a observar a la gente';

  @override
  String get planning_dateIdea_botanical_garden_activity3 => 'Sáquense fotos entre las flores';

  @override
  String get planning_dateIdea_botanical_garden_activity4 => 'Elijan una planta para cultivar en casa';

  @override
  String get planning_dateIdea_bike_ride_title => 'Paseo en bici';

  @override
  String get planning_dateIdea_bike_ride_about => 'Pedaleen hacia un lugar donde nunca hayan estado. Avanzar lado a lado los mantiene a los dos en el mismo ritmo.';

  @override
  String get planning_dateIdea_bike_ride_activity1 => 'Planeen una vuelta con una parada para tomar algo';

  @override
  String get planning_dateIdea_bike_ride_activity2 => 'Hagan una carrera hasta la próxima esquina';

  @override
  String get planning_dateIdea_bike_ride_activity3 => 'Pedaleen despacio y conversen';

  @override
  String get planning_dateIdea_bike_ride_activity4 => 'Paren en un mirador a descansar';

  @override
  String get planning_dateIdea_sunrise_watch_title => 'Ver el amanecer';

  @override
  String get planning_dateIdea_sunrise_watch_about => 'Levántense temprano y vean empezar el día juntos. Un comienzo tranquilo como este se queda en la memoria.';

  @override
  String get planning_dateIdea_sunrise_watch_activity1 => 'Elijan un lugar con el horizonte despejado';

  @override
  String get planning_dateIdea_sunrise_watch_activity2 => 'Lleven una bebida caliente y una manta';

  @override
  String get planning_dateIdea_sunrise_watch_activity3 => 'Digan qué esperan del día';

  @override
  String get planning_dateIdea_sunrise_watch_activity4 => 'Desayunen después';

  @override
  String get planning_dateIdea_bird_watching_title => 'Observación de aves';

  @override
  String get planning_dateIdea_bird_watching_about => 'Bajen el ritmo y busquen aves en un parque o un jardín. Fijarse juntos en lo pequeño es una forma tranquila de conectar.';

  @override
  String get planning_dateIdea_bird_watching_activity1 => 'Lleven una libreta para anotar lo que vean';

  @override
  String get planning_dateIdea_bird_watching_activity2 => 'Pónganle un nombre gracioso a cada ave';

  @override
  String get planning_dateIdea_bird_watching_activity3 => 'Quédense quietos y escuchen sus cantos';

  @override
  String get planning_dateIdea_bird_watching_activity4 => 'Compitan por el avistamiento más raro';

  @override
  String get planning_dateIdea_plant_something_together_title => 'Plantar algo juntos';

  @override
  String get planning_dateIdea_plant_something_together_about => 'Planten una semilla, un árbol o una maceta de hierbas que cuiden los dos. Verla crecer les da un proyecto compartido.';

  @override
  String get planning_dateIdea_plant_something_together_activity1 => 'Elijan una planta que les guste a los dos';

  @override
  String get planning_dateIdea_plant_something_together_activity2 => 'Caven y pónganla en la maceta juntos';

  @override
  String get planning_dateIdea_plant_something_together_activity3 => 'Elijan un nombre para ella';

  @override
  String get planning_dateIdea_plant_something_together_activity4 => 'Fijen un día a la semana para regarla';

  @override
  String get planning_dateIdea_lakeside_stroll_title => 'Paseo junto al lago';

  @override
  String get planning_dateIdea_lakeside_stroll_about => 'Sigan la orilla de un lago, un río o una laguna a paso tranquilo. El agua ayuda a relajarse.';

  @override
  String get planning_dateIdea_lakeside_stroll_activity1 => 'Den la vuelta completa';

  @override
  String get planning_dateIdea_lakeside_stroll_activity2 => 'Lancen piedras para que reboten';

  @override
  String get planning_dateIdea_lakeside_stroll_activity3 => 'Busquen un banco donde sentarse';

  @override
  String get planning_dateIdea_lakeside_stroll_activity4 => 'Compartan una bebida fría al final';

  @override
  String get planning_dateIdea_bowling_title => 'Bolos';

  @override
  String get planning_dateIdea_bowling_about => 'Unas cuantas rondas de competencia amistosa con muchas risas. Nadie es bueno en esto, y de eso se trata la diversión.';

  @override
  String get planning_dateIdea_bowling_activity1 => 'Inventen nombres de equipo graciosos';

  @override
  String get planning_dateIdea_bowling_activity2 => 'Apuesten un premio pequeño al ganador';

  @override
  String get planning_dateIdea_bowling_activity3 => 'Intenten un tiro de truco cada uno';

  @override
  String get planning_dateIdea_bowling_activity4 => 'Celebren cada pleno con un baile';

  @override
  String get planning_dateIdea_ice_skating_title => 'Patinaje sobre hielo';

  @override
  String get planning_dateIdea_ice_skating_about => 'Agárrense, tambaléense y rían mientras se deslizan por la pista. Ayudarse a mantenerse en pie crea confianza.';

  @override
  String get planning_dateIdea_ice_skating_activity1 => 'Tómense de la mano en la primera vuelta';

  @override
  String get planning_dateIdea_ice_skating_activity2 => 'Hagan una carrera de una vuelta cada uno';

  @override
  String get planning_dateIdea_ice_skating_activity3 => 'Descansen con una bebida caliente';

  @override
  String get planning_dateIdea_ice_skating_activity4 => 'Intenten patinar hacia atrás';

  @override
  String get planning_dateIdea_dance_class_title => 'Clase de baile';

  @override
  String get planning_dateIdea_dance_class_about => 'Aprendan unos pasos juntos con alguien que sabe enseñarlos. Moverse al mismo compás es una forma preciosa de conectar.';

  @override
  String get planning_dateIdea_dance_class_activity1 => 'Apúntense a una clase para principiantes';

  @override
  String get planning_dateIdea_dance_class_activity2 => 'Ríanse de sus propios errores';

  @override
  String get planning_dateIdea_dance_class_activity3 => 'Practiquen los pasos en casa';

  @override
  String get planning_dateIdea_dance_class_activity4 => 'Elijan una canción para bailar';

  @override
  String get planning_dateIdea_swim_together_title => 'Nadar juntos';

  @override
  String get planning_dateIdea_swim_together_about => 'Pasen una tarde en la piscina, el mar o un río. Es una forma fresca y fácil de jugar y hacer ejercicio.';

  @override
  String get planning_dateIdea_swim_together_activity1 => 'Hagan una carrera de un largo';

  @override
  String get planning_dateIdea_swim_together_activity2 => 'Jueguen a salpicarse';

  @override
  String get planning_dateIdea_swim_together_activity3 => 'Floten y conversen';

  @override
  String get planning_dateIdea_swim_together_activity4 => 'Séquense con algo fresco para picar';

  @override
  String get planning_dateIdea_badminton_or_tennis_title => 'Bádminton o tenis';

  @override
  String get planning_dateIdea_badminton_or_tennis_about => 'Pásense la pelota de un lado a otro y lleven un marcador amistoso. Un poco de rivalidad mantiene todo animado.';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity1 => 'Hagan un intercambio tan largo como puedan';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity2 => 'Jueguen a diez puntos';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity3 => 'Cambien de lado para igualar las cosas';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity4 => 'Quien pierda invita las bebidas frías';

  @override
  String get planning_dateIdea_morning_run_title => 'Carrera matutina';

  @override
  String get planning_dateIdea_morning_run_about => 'Corran o troten al mismo ritmo suave antes de que empiece el día. Terminan sintiéndose bien y habiéndolo hecho juntos.';

  @override
  String get planning_dateIdea_morning_run_activity1 => 'Elijan una ruta plana y sencilla';

  @override
  String get planning_dateIdea_morning_run_activity2 => 'Fijen un ritmo que disfruten los dos';

  @override
  String get planning_dateIdea_morning_run_activity3 => 'Caminen para enfriar';

  @override
  String get planning_dateIdea_morning_run_activity4 => 'Estiren y desayunen después';

  @override
  String get planning_dateIdea_yoga_together_title => 'Yoga juntos';

  @override
  String get planning_dateIdea_yoga_together_about => 'Sigan una rutina suave de yoga lado a lado. Estira el cuerpo y calma la mente.';

  @override
  String get planning_dateIdea_yoga_together_activity1 => 'Extiendan dos esterillas o toallas';

  @override
  String get planning_dateIdea_yoga_together_activity2 => 'Sigan un video para principiantes';

  @override
  String get planning_dateIdea_yoga_together_activity3 => 'Prueben una postura en pareja';

  @override
  String get planning_dateIdea_yoga_together_activity4 => 'Terminen con unos minutos de silencio';

  @override
  String get planning_dateIdea_mini_golf_title => 'Minigolf';

  @override
  String get planning_dateIdea_mini_golf_about => 'Golpeen la bola entre obstáculos graciosos y lleven la cuenta. Es barato, divertido y fácil para cualquiera.';

  @override
  String get planning_dateIdea_mini_golf_activity1 => 'Pónganles nombre a sus bolas';

  @override
  String get planning_dateIdea_mini_golf_activity2 => 'Denle un hándicap al otro';

  @override
  String get planning_dateIdea_mini_golf_activity3 => 'Hagan un tiro de truco en el último hoyo';

  @override
  String get planning_dateIdea_mini_golf_activity4 => 'Quien gane elige el postre';

  @override
  String get planning_dateIdea_rock_climbing_title => 'Escalada';

  @override
  String get planning_dateIdea_rock_climbing_about => 'Prueben un muro de escalada interior y anímense el uno al otro. Confiar el uno en el otro en la cuerda crea cercanía.';

  @override
  String get planning_dateIdea_rock_climbing_activity1 => 'Reserven una sesión para principiantes';

  @override
  String get planning_dateIdea_rock_climbing_activity2 => 'Elijan una ruta cada uno';

  @override
  String get planning_dateIdea_rock_climbing_activity3 => 'Animen desde el suelo';

  @override
  String get planning_dateIdea_rock_climbing_activity4 => 'Compartan algo para picar al terminar';

  @override
  String get planning_dateIdea_football_kickabout_title => 'Partido de fútbol informal';

  @override
  String get planning_dateIdea_football_kickabout_about => 'Pateen una pelota en un campo abierto o en la calle. Juego sencillo, con espacio para una competencia amistosa.';

  @override
  String get planning_dateIdea_football_kickabout_activity1 => 'Tírense penales el uno al otro';

  @override
  String get planning_dateIdea_football_kickabout_activity2 => 'Jueguen pases a dos toques';

  @override
  String get planning_dateIdea_football_kickabout_activity3 => 'Armen las porterías con zapatos';

  @override
  String get planning_dateIdea_football_kickabout_activity4 => 'Estréchense la mano y déjenlo en empate';

  @override
  String get planning_dateIdea_roller_skating_title => 'Patinaje sobre ruedas';

  @override
  String get planning_dateIdea_roller_skating_about => 'Pónganse los patines y rueden por una pista o un camino liso. Se siente divertido y un poco nostálgico.';

  @override
  String get planning_dateIdea_roller_skating_activity1 => 'Tómense de la mano en la primera vuelta';

  @override
  String get planning_dateIdea_roller_skating_activity2 => 'Elijan una playlist de otra época';

  @override
  String get planning_dateIdea_roller_skating_activity3 => 'Prueben un giro';

  @override
  String get planning_dateIdea_roller_skating_activity4 => 'Prémiense con algo para picar';

  @override
  String get planning_dateIdea_couples_workout_title => 'Entrenamiento en pareja';

  @override
  String get planning_dateIdea_couples_workout_about => 'Hagan juntos un entrenamiento corto en casa y empújense el uno al otro. Sudar lado a lado es una forma callada de trabajar en equipo.';

  @override
  String get planning_dateIdea_couples_workout_activity1 => 'Elijan cinco ejercicios sencillos';

  @override
  String get planning_dateIdea_couples_workout_activity2 => 'Cuenten las repeticiones del otro';

  @override
  String get planning_dateIdea_couples_workout_activity3 => 'Hagan un reto de plancha';

  @override
  String get planning_dateIdea_couples_workout_activity4 => 'Enfríen con agua y un estiramiento';

  @override
  String get planning_dateIdea_walk_and_talk_title => 'Caminar y conversar';

  @override
  String get planning_dateIdea_walk_and_talk_about => 'Salgan a dar una caminata larga y enérgica sin destino. Caminar facilita hablar, sobre todo de cosas importantes.';

  @override
  String get planning_dateIdea_walk_and_talk_activity1 => 'Elijan un barrio que no conozcan';

  @override
  String get planning_dateIdea_walk_and_talk_activity2 => 'Dejen los teléfonos en el bolsillo';

  @override
  String get planning_dateIdea_walk_and_talk_activity3 => 'Háganse una pregunta importante';

  @override
  String get planning_dateIdea_walk_and_talk_activity4 => 'Terminen en un lugar para picar algo';

  @override
  String get planning_dateIdea_video_games_title => 'Videojuegos';

  @override
  String get planning_dateIdea_video_games_about => 'Elijan un juego para jugar juntos, en equipo o como rivales. Ganar y perder juntos deja buenas historias.';

  @override
  String get planning_dateIdea_video_games_activity1 => 'Elijan un juego cooperativo';

  @override
  String get planning_dateIdea_video_games_activity2 => 'Hagan una revancha rápida';

  @override
  String get planning_dateIdea_video_games_activity3 => 'Que quien pierda elija qué picar';

  @override
  String get planning_dateIdea_video_games_activity4 => 'Enséñense un juego nuevo';

  @override
  String get planning_dateIdea_puzzle_games_title => 'Juegos de ingenio';

  @override
  String get planning_dateIdea_puzzle_games_about => 'Resuelvan acertijos, rompecabezas mentales o problemas de lógica lado a lado. Resolver problemas juntos se siente bien.';

  @override
  String get planning_dateIdea_puzzle_games_activity1 => 'Elijan un libro o una app de acertijos';

  @override
  String get planning_dateIdea_puzzle_games_activity2 => 'Compitan por resolver uno cada uno';

  @override
  String get planning_dateIdea_puzzle_games_activity3 => 'Inventen acertijos el uno para el otro';

  @override
  String get planning_dateIdea_puzzle_games_activity4 => 'Celebren cada difícil que resuelvan';

  @override
  String get planning_dateIdea_game_night_title => 'Noche de juegos';

  @override
  String get planning_dateIdea_game_night_about => 'Despejen la mesa y jueguen sus juegos favoritos. Es fácil, barato y siempre los hace reír.';

  @override
  String get planning_dateIdea_game_night_activity1 => 'Elijan tres juegos para ir alternando';

  @override
  String get planning_dateIdea_game_night_activity2 => 'Lleven un marcador acumulado';

  @override
  String get planning_dateIdea_game_night_activity3 => 'Pongan un premio tonto';

  @override
  String get planning_dateIdea_game_night_activity4 => 'Preparen algo para picar y compartir';

  @override
  String get planning_dateIdea_card_tournament_title => 'Torneo de cartas';

  @override
  String get planning_dateIdea_card_tournament_about => 'Jueguen varios juegos de cartas y lleven un marcador entre todos. Apostar poco lo hace emocionante.';

  @override
  String get planning_dateIdea_card_tournament_activity1 => 'Jueguen tres juegos de cartas distintos';

  @override
  String get planning_dateIdea_card_tournament_activity2 => 'Lleven un marcador en papel';

  @override
  String get planning_dateIdea_card_tournament_activity3 => 'Pongan un premio para quien gane';

  @override
  String get planning_dateIdea_card_tournament_activity4 => 'Enséñense un juego';

  @override
  String get planning_dateIdea_trivia_night_title => 'Noche de preguntas y respuestas';

  @override
  String get planning_dateIdea_trivia_night_about => 'Hagan preguntas sobre temas que conocen y otros que no. Descubren lo que sabe el otro.';

  @override
  String get planning_dateIdea_trivia_night_activity1 => 'Escriban diez preguntas cada uno';

  @override
  String get planning_dateIdea_trivia_night_activity2 => 'Inventen una categoría para el otro';

  @override
  String get planning_dateIdea_trivia_night_activity3 => 'Lleven la puntuación';

  @override
  String get planning_dateIdea_trivia_night_activity4 => 'Quien pierda lava los platos';

  @override
  String get planning_dateIdea_scavenger_hunt_title => 'Búsqueda del tesoro';

  @override
  String get planning_dateIdea_scavenger_hunt_about => 'Escondan pistas el uno para el otro por la casa o el barrio. La búsqueda es la mitad de la diversión.';

  @override
  String get planning_dateIdea_scavenger_hunt_activity1 => 'Escriban cinco pistas cada uno';

  @override
  String get planning_dateIdea_scavenger_hunt_activity2 => 'Escondan un premio pequeño al final';

  @override
  String get planning_dateIdea_scavenger_hunt_activity3 => 'Cronométrense';

  @override
  String get planning_dateIdea_scavenger_hunt_activity4 => 'Cambien de papel y vuelvan a jugar';

  @override
  String get planning_dateIdea_escape_room_title => 'Sala de escape';

  @override
  String get planning_dateIdea_escape_room_about => 'Trabajen juntos para resolver acertijos antes de que se acabe el tiempo. Muestra qué tan bien piensan como pareja.';

  @override
  String get planning_dateIdea_escape_room_activity1 => 'Reserven una sala apta para principiantes';

  @override
  String get planning_dateIdea_escape_room_activity2 => 'Repártanse los acertijos';

  @override
  String get planning_dateIdea_escape_room_activity3 => 'Digan sus ideas en voz alta';

  @override
  String get planning_dateIdea_escape_room_activity4 => 'Hablen de ello después';

  @override
  String get planning_dateIdea_arcade_visit_title => 'Visita a los recreativos';

  @override
  String get planning_dateIdea_arcade_visit_about => 'Pasen una tarde entre juegos clásicos de arcade y premios. Puro juego, sin nada que demostrar.';

  @override
  String get planning_dateIdea_arcade_visit_activity1 => 'Fijen un presupuesto de fichas cada uno';

  @override
  String get planning_dateIdea_arcade_visit_activity2 => 'Compitan en un juego';

  @override
  String get planning_dateIdea_arcade_visit_activity3 => 'Intenten ganar un premio tonto';

  @override
  String get planning_dateIdea_arcade_visit_activity4 => 'Compartan un solo snack grande';

  @override
  String get planning_dateIdea_charades_title => 'Mímica';

  @override
  String get planning_dateIdea_charades_about => 'Representen palabras sin hablar y adivinen las del otro. En minutos estarán riéndose.';

  @override
  String get planning_dateIdea_charades_activity1 => 'Escriban palabras en papelitos';

  @override
  String get planning_dateIdea_charades_activity2 => 'Pongan un cronómetro de un minuto';

  @override
  String get planning_dateIdea_charades_activity3 => 'Representen una película o una canción';

  @override
  String get planning_dateIdea_charades_activity4 => 'Intenten hacerse reír';

  @override
  String get planning_dateIdea_ludo_night_title => 'Noche de parchís';

  @override
  String get planning_dateIdea_ludo_night_about => 'Jueguen un juego de mesa clásico que ambos conocen desde la infancia. Se anima la trampa amistosa.';

  @override
  String get planning_dateIdea_ludo_night_activity1 => 'Tiren el dado para ver quién empieza';

  @override
  String get planning_dateIdea_ludo_night_activity2 => 'Pongan un premio pequeño';

  @override
  String get planning_dateIdea_ludo_night_activity3 => 'Jueguen una segunda ronda';

  @override
  String get planning_dateIdea_ludo_night_activity4 => 'Cuéntense historias de juegos de la infancia';

  @override
  String get planning_dateIdea_draw_and_guess_title => 'Dibujar y adivinar';

  @override
  String get planning_dateIdea_draw_and_guess_about => 'Túrnense para dibujar y adivinar qué es. Los dibujos malos son lo que lo hace bueno.';

  @override
  String get planning_dateIdea_draw_and_guess_activity1 => 'Escriban ideas en papelitos';

  @override
  String get planning_dateIdea_draw_and_guess_activity2 => 'Dibujen durante treinta segundos';

  @override
  String get planning_dateIdea_draw_and_guess_activity3 => 'Prueben con la mano menos hábil';

  @override
  String get planning_dateIdea_draw_and_guess_activity4 => 'Guarden los mejores dibujos';

  @override
  String get planning_dateIdea_jigsaw_puzzle_title => 'Rompecabezas';

  @override
  String get planning_dateIdea_jigsaw_puzzle_about => 'Pasen una tarde con un rompecabezas grande. Trabajan juntos en una sola cosa y termina en algo que se puede ver.';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity1 => 'Ordenen primero las piezas del borde';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity2 => 'Compartan una tetera';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity3 => 'Pongan algo de música';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity4 => 'Enmárquenlo si les encanta';

  @override
  String get planning_dateIdea_word_games_title => 'Juegos de palabras';

  @override
  String get planning_dateIdea_word_games_about => 'Jueguen Scrabble, cadenas de palabras o cualquier juego de palabras. Es tranquilo e ingenioso, y una buena excusa para conversar.';

  @override
  String get planning_dateIdea_word_games_activity1 => 'Jueguen una partida de Scrabble';

  @override
  String get planning_dateIdea_word_games_activity2 => 'Prueben cadenas de palabras en el coche';

  @override
  String get planning_dateIdea_word_games_activity3 => 'Inventen una palabra nueva y su significado';

  @override
  String get planning_dateIdea_word_games_activity4 => 'Elijan un tema para cada ronda';

  @override
  String get planning_dateIdea_oware_or_draughts_title => 'Oware o damas';

  @override
  String get planning_dateIdea_oware_or_draughts_about => 'Jueguen un juego de estrategia clásico sobre un tablero. Pensar en silencio uno al lado del otro es una forma bonita de cercanía.';

  @override
  String get planning_dateIdea_oware_or_draughts_activity1 => 'Preparen el tablero con algo para picar';

  @override
  String get planning_dateIdea_oware_or_draughts_activity2 => 'Jueguen al mejor de tres';

  @override
  String get planning_dateIdea_oware_or_draughts_activity3 => 'Permítanse deshacer una jugada cada uno';

  @override
  String get planning_dateIdea_oware_or_draughts_activity4 => 'Enséñenle las reglas a un amigo más adelante';

  @override
  String get planning_dateIdea_movie_night_at_home_title => 'Noche de cine en casa';

  @override
  String get planning_dateIdea_movie_night_at_home_about => 'Elijan una película, bajen las luces y acomódense. Es fácil y cómodo, y siempre es una buena noche.';

  @override
  String get planning_dateIdea_movie_night_at_home_activity1 => 'Túrnense para elegir la película';

  @override
  String get planning_dateIdea_movie_night_at_home_activity2 => 'Hagan palomitas u otros snacks';

  @override
  String get planning_dateIdea_movie_night_at_home_activity3 => 'Preparen almohadas y mantas';

  @override
  String get planning_dateIdea_movie_night_at_home_activity4 => 'Hablen del final';

  @override
  String get planning_dateIdea_blanket_fort_title => 'Fuerte de mantas';

  @override
  String get planning_dateIdea_blanket_fort_about => 'Construyan un fuerte con mantas y cojines y escóndanse dentro. Vuelven a ser niños.';

  @override
  String get planning_dateIdea_blanket_fort_activity1 => 'Usen sillas y sábanas para la estructura';

  @override
  String get planning_dateIdea_blanket_fort_activity2 => 'Añadan luces de hadas si tienen';

  @override
  String get planning_dateIdea_blanket_fort_activity3 => 'Metan snacks y almohadas';

  @override
  String get planning_dateIdea_blanket_fort_activity4 => 'Lean o vean algo dentro';

  @override
  String get planning_dateIdea_breakfast_in_bed_title => 'Desayuno en la cama';

  @override
  String get planning_dateIdea_breakfast_in_bed_about => 'Preparen el desayuno y llévenlo a la cama. Empezar despacio hace que todo el día se sienta más amable.';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity1 => 'Cocinen algo sencillo pero especial';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity2 => 'Añadan flores o una nota';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity3 => 'Coman despacio y conversen';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity4 => 'No miren los teléfonos hasta terminar';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_title => 'Cena a la luz de las velas en casa';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_about => 'Pongan la mesa como se debe, enciendan velas y cocinen una buena comida. Esforzarse en casa se siente especial.';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity1 => 'Planeen un menú para dos';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity2 => 'Pongan la mesa con cuidado';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity3 => 'Pongan música suave';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity4 => 'Compartan algo por lo que estén agradecidos';

  @override
  String get planning_dateIdea_photo_album_night_title => 'Noche de álbum de fotos';

  @override
  String get planning_dateIdea_photo_album_night_about => 'Miren fotos antiguas y recuerden buenos momentos. Ver cuánto han avanzado se siente cálido.';

  @override
  String get planning_dateIdea_photo_album_night_activity1 => 'Elijan su foto favorita cada uno';

  @override
  String get planning_dateIdea_photo_album_night_activity2 => 'Cuenten la historia detrás de cada una';

  @override
  String get planning_dateIdea_photo_album_night_activity3 => 'Elijan algunas para imprimir';

  @override
  String get planning_dateIdea_photo_album_night_activity4 => 'Añadan una foto nueva de esta noche';

  @override
  String get planning_dateIdea_indoor_picnic_title => 'Picnic en casa';

  @override
  String get planning_dateIdea_indoor_picnic_about => 'Extiendan un mantel en el suelo y coman como si estuvieran afuera. La lluvia no puede cancelar este.';

  @override
  String get planning_dateIdea_indoor_picnic_activity1 => 'Extiendan un mantel o una manta';

  @override
  String get planning_dateIdea_indoor_picnic_activity2 => 'Preparen comida para comer con las manos';

  @override
  String get planning_dateIdea_indoor_picnic_activity3 => 'Pongan algo de música';

  @override
  String get planning_dateIdea_indoor_picnic_activity4 => 'Imaginen que están de vacaciones';

  @override
  String get planning_dateIdea_karaoke_at_home_title => 'Karaoke en casa';

  @override
  String get planning_dateIdea_karaoke_at_home_about => 'Canten sus canciones favoritas tan mal o tan bien como quieran. Es una gran forma de hacer tonterías juntos.';

  @override
  String get planning_dateIdea_karaoke_at_home_activity1 => 'Busquen videos con letras en internet';

  @override
  String get planning_dateIdea_karaoke_at_home_activity2 => 'Armen una playlist de duetos';

  @override
  String get planning_dateIdea_karaoke_at_home_activity3 => 'Elijan una canción el uno para el otro';

  @override
  String get planning_dateIdea_karaoke_at_home_activity4 => 'Pónganse una nota';

  @override
  String get planning_dateIdea_bake_together_title => 'Hornear juntos';

  @override
  String get planning_dateIdea_bake_together_about => 'Horneen un pastel, pan o galletas desde cero. La cocina huele de maravilla y tienen algo para compartir.';

  @override
  String get planning_dateIdea_bake_together_activity1 => 'Elijan una receta que no hayan probado';

  @override
  String get planning_dateIdea_bake_together_activity2 => 'Repártanse los pasos';

  @override
  String get planning_dateIdea_bake_together_activity3 => 'Decórenlo juntos';

  @override
  String get planning_dateIdea_bake_together_activity4 => 'Compartan una porción con un vecino';

  @override
  String get planning_dateIdea_read_together_title => 'Leer juntos';

  @override
  String get planning_dateIdea_read_together_about => 'Siéntense lado a lado y lean, o léanse en voz alta. Es una forma tranquila de estar cerca.';

  @override
  String get planning_dateIdea_read_together_activity1 => 'Elijan un libro para leer en voz alta';

  @override
  String get planning_dateIdea_read_together_activity2 => 'Intercambien páginas';

  @override
  String get planning_dateIdea_read_together_activity3 => 'Compartan una frase favorita';

  @override
  String get planning_dateIdea_read_together_activity4 => 'Preparen té o una bebida caliente';

  @override
  String get planning_dateIdea_series_marathon_title => 'Maratón de series';

  @override
  String get planning_dateIdea_series_marathon_about => 'Elijan una serie y vean varios episodios seguidos. Seguir algo juntos les da de qué hablar.';

  @override
  String get planning_dateIdea_series_marathon_activity1 => 'Elijan una serie nueva juntos';

  @override
  String get planning_dateIdea_series_marathon_activity2 => 'Preparen snacks con antelación';

  @override
  String get planning_dateIdea_series_marathon_activity3 => 'Pausen para adivinar qué pasa';

  @override
  String get planning_dateIdea_series_marathon_activity4 => 'Planeen la próxima noche para continuar';

  @override
  String get planning_dateIdea_music_swap_night_title => 'Noche de intercambio de música';

  @override
  String get planning_dateIdea_music_swap_night_about => 'Túrnense para poner canciones que les importan y digan por qué. Se aprende mucho el uno del otro a través de la música.';

  @override
  String get planning_dateIdea_music_swap_night_activity1 => 'Elijan cinco canciones cada uno';

  @override
  String get planning_dateIdea_music_swap_night_activity2 => 'Expliquen qué significa cada una para ustedes';

  @override
  String get planning_dateIdea_music_swap_night_activity3 => 'Armen una playlist compartida';

  @override
  String get planning_dateIdea_music_swap_night_activity4 => 'Bailen la mejor';

  @override
  String get planning_dateIdea_dream_home_planning_title => 'Planear la casa soñada';

  @override
  String get planning_dateIdea_dream_home_planning_about => 'Describan la casa que les gustaría compartir algún día y dibújenla. Es una forma suave de hablar del futuro.';

  @override
  String get planning_dateIdea_dream_home_planning_activity1 => 'Dibujen un plano aproximado';

  @override
  String get planning_dateIdea_dream_home_planning_activity2 => 'Elijan colores y muebles';

  @override
  String get planning_dateIdea_dream_home_planning_activity3 => 'Decidan dónde va el jardín';

  @override
  String get planning_dateIdea_dream_home_planning_activity4 => 'Guarden una lista con sus mejores ideas';

  @override
  String get planning_dateIdea_slow_morning_in_title => 'Mañana tranquila en casa';

  @override
  String get planning_dateIdea_slow_morning_in_about => 'Quédense en casa, duerman un poco más y no hagan nada en particular. Descansar juntos es un regalo en una semana ajetreada.';

  @override
  String get planning_dateIdea_slow_morning_in_activity1 => 'Preparen un desayuno largo';

  @override
  String get planning_dateIdea_slow_morning_in_activity2 => 'Lean o escuchen música';

  @override
  String get planning_dateIdea_slow_morning_in_activity3 => 'Quédense en pijama';

  @override
  String get planning_dateIdea_slow_morning_in_activity4 => 'Den un paseo corto si les apetece';

  @override
  String get planning_dateIdea_art_class_title => 'Clase de arte';

  @override
  String get planning_dateIdea_art_class_about => 'Aprendan a dibujar o pintar con un profesor que los guíe. Se ven probar algo nuevo el uno al otro.';

  @override
  String get planning_dateIdea_art_class_activity1 => 'Elijan una clase para principiantes';

  @override
  String get planning_dateIdea_art_class_activity2 => 'Pinten lo mismo y comparen';

  @override
  String get planning_dateIdea_art_class_activity3 => 'Enmarquen su obra favorita';

  @override
  String get planning_dateIdea_art_class_activity4 => 'Cuélguenla en casa';

  @override
  String get planning_dateIdea_write_poems_title => 'Escribir poemas';

  @override
  String get planning_dateIdea_write_poems_about => 'Escriban un poema corto el uno para el otro y léanlo en voz alta. Hasta las palabras torpes que salen del corazón significan mucho.';

  @override
  String get planning_dateIdea_write_poems_activity1 => 'Elijan un tema o un recuerdo';

  @override
  String get planning_dateIdea_write_poems_activity2 => 'Escriban durante diez minutos';

  @override
  String get planning_dateIdea_write_poems_activity3 => 'Lean el suyo en voz alta';

  @override
  String get planning_dateIdea_write_poems_activity4 => 'Guárdenlos en un cuaderno compartido';

  @override
  String get planning_dateIdea_paint_together_title => 'Pintar juntos';

  @override
  String get planning_dateIdea_paint_together_about => 'Preparen papel y pinturas y hagan algo lado a lado. Aquí no hay nada bueno ni malo.';

  @override
  String get planning_dateIdea_paint_together_activity1 => 'Pinten la misma vista y comparen';

  @override
  String get planning_dateIdea_paint_together_activity2 => 'Prueben a pintar con los ojos cerrados';

  @override
  String get planning_dateIdea_paint_together_activity3 => 'Cuelguen sus obras en la pared';

  @override
  String get planning_dateIdea_paint_together_activity4 => 'Pónganles fechas';

  @override
  String get planning_dateIdea_pottery_class_title => 'Clase de cerámica';

  @override
  String get planning_dateIdea_pottery_class_about => 'Ensucien las manos dando forma a la arcilla en un torno o a mano. Terminarán con algo que hicieron juntos.';

  @override
  String get planning_dateIdea_pottery_class_activity1 => 'Reserven una clase para principiantes';

  @override
  String get planning_dateIdea_pottery_class_activity2 => 'Háganse una taza el uno al otro';

  @override
  String get planning_dateIdea_pottery_class_activity3 => 'Ríanse de las que salgan torcidas';

  @override
  String get planning_dateIdea_pottery_class_activity4 => 'Recójanlas una vez cocidas';

  @override
  String get planning_dateIdea_photo_walk_title => 'Paseo fotográfico';

  @override
  String get planning_dateIdea_photo_walk_about => 'Caminen con una cámara o el teléfono y fotografíen lo que les llame la atención. Descubren cómo ve el mundo el otro.';

  @override
  String get planning_dateIdea_photo_walk_activity1 => 'Elijan un tema, como puertas o colores';

  @override
  String get planning_dateIdea_photo_walk_activity2 => 'Túrnense para elegir qué fotografiar';

  @override
  String get planning_dateIdea_photo_walk_activity3 => 'Háganse un retrato el uno al otro';

  @override
  String get planning_dateIdea_photo_walk_activity4 => 'Elijan sus tres mejores al final';

  @override
  String get planning_dateIdea_write_a_song_title => 'Escribir una canción';

  @override
  String get planning_dateIdea_write_a_song_about => 'Escriban la letra, o una melodía, de una canción que sea solo de ustedes. No tiene que ser buena para ser especial.';

  @override
  String get planning_dateIdea_write_a_song_activity1 => 'Elijan un tema que les importe';

  @override
  String get planning_dateIdea_write_a_song_activity2 => 'Escriban un estribillo juntos';

  @override
  String get planning_dateIdea_write_a_song_activity3 => 'Tarareen una melodía';

  @override
  String get planning_dateIdea_write_a_song_activity4 => 'Grábenla con el teléfono';

  @override
  String get planning_dateIdea_scrapbook_title => 'Álbum de recortes';

  @override
  String get planning_dateIdea_scrapbook_about => 'Recorten, peguen y escriban recuerdos en un libro. Se convierte en algo que pueden guardar por años.';

  @override
  String get planning_dateIdea_scrapbook_activity1 => 'Reúnan fotos y entradas';

  @override
  String get planning_dateIdea_scrapbook_activity2 => 'Escriban una línea debajo de cada una';

  @override
  String get planning_dateIdea_scrapbook_activity3 => 'Decoren las páginas';

  @override
  String get planning_dateIdea_scrapbook_activity4 => 'Dejen las últimas páginas en blanco para después';

  @override
  String get planning_dateIdea_diy_gift_title => 'Regalo hecho a mano';

  @override
  String get planning_dateIdea_diy_gift_about => 'Hagan un regalito para alguien a quien quieran los dos. Hacerlo juntos ya es un regalo en sí.';

  @override
  String get planning_dateIdea_diy_gift_activity1 => 'Elijan a quién sorprender';

  @override
  String get planning_dateIdea_diy_gift_activity2 => 'Elijan algo fácil de hacer';

  @override
  String get planning_dateIdea_diy_gift_activity3 => 'Escriban una tarjeta juntos';

  @override
  String get planning_dateIdea_diy_gift_activity4 => 'Escóndanlo hasta el día';

  @override
  String get planning_dateIdea_learn_an_instrument_title => 'Aprender un instrumento';

  @override
  String get planning_dateIdea_learn_an_instrument_about => 'Tomen una guitarra, un teclado o un tambor y aprendan juntos una canción sencilla. Aprender desde cero es más fácil cuando no estás solo.';

  @override
  String get planning_dateIdea_learn_an_instrument_activity1 => 'Busquen un tutorial para principiantes';

  @override
  String get planning_dateIdea_learn_an_instrument_activity2 => 'Aprendan una canción sencilla';

  @override
  String get planning_dateIdea_learn_an_instrument_activity3 => 'Túrnense para tocar y cantar';

  @override
  String get planning_dateIdea_learn_an_instrument_activity4 => 'Tóquenla para un amigo más adelante';

  @override
  String get planning_dateIdea_make_a_short_film_title => 'Hacer un cortometraje';

  @override
  String get planning_dateIdea_make_a_short_film_about => 'Filmen una historia pequeña con sus teléfonos. Planearla y actuarla juntos es muy divertido.';

  @override
  String get planning_dateIdea_make_a_short_film_activity1 => 'Escriban una historia corta con un giro';

  @override
  String get planning_dateIdea_make_a_short_film_activity2 => 'Repartan los papeles';

  @override
  String get planning_dateIdea_make_a_short_film_activity3 => 'Filmen en unas pocas tomas';

  @override
  String get planning_dateIdea_make_a_short_film_activity4 => 'Véanla con palomitas';

  @override
  String get planning_dateIdea_sketch_each_other_title => 'Dibujarse el uno al otro';

  @override
  String get planning_dateIdea_sketch_each_other_about => 'Dibujen el retrato del otro, salga como salga. Mirar con atención a alguien es una forma de cuidado.';

  @override
  String get planning_dateIdea_sketch_each_other_activity1 => 'Siéntense frente a frente';

  @override
  String get planning_dateIdea_sketch_each_other_activity2 => 'Dibujen durante diez minutos';

  @override
  String get planning_dateIdea_sketch_each_other_activity3 => 'Intercambien y comparen';

  @override
  String get planning_dateIdea_sketch_each_other_activity4 => 'Guarden los bocetos';

  @override
  String get planning_dateIdea_bead_making_title => 'Hacer abalorios';

  @override
  String get planning_dateIdea_bead_making_about => 'Ensarten cuentas en pulseras o collares el uno para el otro. Un trabajo manual pequeño permite conversar sin presión.';

  @override
  String get planning_dateIdea_bead_making_activity1 => 'Elijan colores el uno para el otro';

  @override
  String get planning_dateIdea_bead_making_activity2 => 'Elijan un significado para cada color';

  @override
  String get planning_dateIdea_bead_making_activity3 => 'Intercambien las piezas terminadas';

  @override
  String get planning_dateIdea_bead_making_activity4 => 'Úsenlas para salir';

  @override
  String get planning_dateIdea_tie_dye_day_title => 'Día de teñido tie-dye';

  @override
  String get planning_dateIdea_tie_dye_day_about => 'Tiñan tela vieja o camisetas con estampados vivos. Les sorprenderá cómo sale cada una.';

  @override
  String get planning_dateIdea_tie_dye_day_activity1 => 'Elijan prendas de algodón lisas';

  @override
  String get planning_dateIdea_tie_dye_day_activity2 => 'Doblen y aten de formas distintas';

  @override
  String get planning_dateIdea_tie_dye_day_activity3 => 'Ábranlas juntos';

  @override
  String get planning_dateIdea_tie_dye_day_activity4 => 'Cuélguenlas para que se sequen';

  @override
  String get planning_dateIdea_try_a_new_restaurant_title => 'Probar un restaurante nuevo';

  @override
  String get planning_dateIdea_try_a_new_restaurant_about => 'Elijan un lugar donde no haya estado ninguno de los dos y pidan algo que no suelen comer. Es una pequeña aventura durante la cena.';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity1 => 'Elijan una cocina que no hayan probado';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity2 => 'Pidan un plato cada uno para compartir';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity3 => 'Pongan nota a la comida del uno al diez';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity4 => 'Decidan si volverían';

  @override
  String get planning_dateIdea_cook_something_new_together_title => 'Cocinar algo nuevo juntos';

  @override
  String get planning_dateIdea_cook_something_new_together_about => 'Elijan una receta que nunca hayan hecho y cocínenla lado a lado. Compartir el trabajo hace que la comida sepa mejor.';

  @override
  String get planning_dateIdea_cook_something_new_together_activity1 => 'Elijan una receta y compren lo necesario';

  @override
  String get planning_dateIdea_cook_something_new_together_activity2 => 'Repártanse las tareas de la cocina';

  @override
  String get planning_dateIdea_cook_something_new_together_activity3 => 'Prueben mientras cocinan';

  @override
  String get planning_dateIdea_cook_something_new_together_activity4 => 'Coman a la luz de las velas';

  @override
  String get planning_dateIdea_street_food_crawl_title => 'Ruta de comida callejera';

  @override
  String get planning_dateIdea_street_food_crawl_about => 'Vayan de puesto en puesto y prueben un bocado en cada uno. Es barato, sabroso y una buena forma de conocer su ciudad.';

  @override
  String get planning_dateIdea_street_food_crawl_activity1 => 'Fijen un presupuesto pequeño cada uno';

  @override
  String get planning_dateIdea_street_food_crawl_activity2 => 'Prueben algo que no sepan nombrar';

  @override
  String get planning_dateIdea_street_food_crawl_activity3 => 'Pongan nota a cada parada';

  @override
  String get planning_dateIdea_street_food_crawl_activity4 => 'Terminen con algo dulce';

  @override
  String get planning_dateIdea_market_trip_and_cook_title => 'Ir al mercado y cocinar';

  @override
  String get planning_dateIdea_market_trip_and_cook_about => 'Compren juntos en un mercado local y luego cocinen con lo que compraron. Elegir comida fresca juntos es un placer.';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity1 => 'Elijan tres ingredientes cada uno';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity2 => 'Regateen juntos';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity3 => 'Planeen la comida de camino a casa';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity4 => 'Cocínenla y cómanla esa misma noche';

  @override
  String get planning_dateIdea_wine_tasting_title => 'Cata de vinos';

  @override
  String get planning_dateIdea_wine_tasting_about => 'Prueben unos vinos o jugos y hablen de lo que notan. Bajar el ritmo para saborear hace que la noche se sienta especial.';

  @override
  String get planning_dateIdea_wine_tasting_activity1 => 'Elijan tres para probar';

  @override
  String get planning_dateIdea_wine_tasting_activity2 => 'Describan cada sabor';

  @override
  String get planning_dateIdea_wine_tasting_activity3 => 'Acompáñenlos con algo para picar';

  @override
  String get planning_dateIdea_wine_tasting_activity4 => 'Elijan un favorito';

  @override
  String get planning_dateIdea_pizza_from_scratch_title => 'Pizza desde cero';

  @override
  String get planning_dateIdea_pizza_from_scratch_about => 'Hagan la masa, estírenla y llénenla de ingredientes. Cada uno recibe exactamente la pizza que quiere.';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity1 => 'Hagan la masa juntos';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity2 => 'Elijan los ingredientes el uno para el otro';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity3 => 'Horneen y comparen';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity4 => 'Compartan una porción con un vecino';

  @override
  String get planning_dateIdea_dessert_crawl_title => 'Ruta de postres';

  @override
  String get planning_dateIdea_dessert_crawl_about => 'Sáltense la cena y vayan de un dulce al siguiente. Es juguetón y un poquito rebelde.';

  @override
  String get planning_dateIdea_dessert_crawl_activity1 => 'Elijan tres lugares de dulces';

  @override
  String get planning_dateIdea_dessert_crawl_activity2 => 'Compartan un postre en cada uno';

  @override
  String get planning_dateIdea_dessert_crawl_activity3 => 'Pónganles nota';

  @override
  String get planning_dateIdea_dessert_crawl_activity4 => 'Elijan al ganador absoluto';

  @override
  String get planning_dateIdea_coffee_or_tea_date_title => 'Cita de café o té';

  @override
  String get planning_dateIdea_coffee_or_tea_date_about => 'Elijan una cafetería acogedora y siéntense con una bebida caliente todo el tiempo que quieran. Sin prisa, solo tiempo para hablar.';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity1 => 'Elijan un lugar que ninguno conozca';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity2 => 'Pidan algo nuevo';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity3 => 'Háganse tres preguntas el uno al otro';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity4 => 'Dejen los teléfonos en los bolsos';

  @override
  String get planning_dateIdea_ice_cream_run_title => 'Salida por un helado';

  @override
  String get planning_dateIdea_ice_cream_run_about => 'Caminen hasta su heladería favorita y lleven los helados a un sitio agradable. Es barato, dulce y siempre un buen rato.';

  @override
  String get planning_dateIdea_ice_cream_run_activity1 => 'Prueben un sabor que nunca hayan probado';

  @override
  String get planning_dateIdea_ice_cream_run_activity2 => 'Intercambien las bolas a la mitad';

  @override
  String get planning_dateIdea_ice_cream_run_activity3 => 'Busquen un banco donde sentarse';

  @override
  String get planning_dateIdea_ice_cream_run_activity4 => 'Vuelvan a casa despacio';

  @override
  String get planning_dateIdea_backyard_cookout_title => 'Parrillada en el patio';

  @override
  String get planning_dateIdea_backyard_cookout_about => 'Asen, frían o tuesten algo al aire libre y cómanlo recién hecho. Cocinar afuera lo convierte en una fiesta para dos.';

  @override
  String get planning_dateIdea_backyard_cookout_activity1 => 'Elijan qué asar';

  @override
  String get planning_dateIdea_backyard_cookout_activity2 => 'Preparen los acompañamientos juntos';

  @override
  String get planning_dateIdea_backyard_cookout_activity3 => 'Coman afuera mientras oscurece';

  @override
  String get planning_dateIdea_backyard_cookout_activity4 => 'Compartan la limpieza';

  @override
  String get planning_dateIdea_brunch_date_title => 'Cita de brunch';

  @override
  String get planning_dateIdea_brunch_date_about => 'Encuéntrense a media mañana para una comida larga y relajada. Es un buen punto medio entre el desayuno y el almuerzo.';

  @override
  String get planning_dateIdea_brunch_date_activity1 => 'Elijan un lugar con buen menú';

  @override
  String get planning_dateIdea_brunch_date_activity2 => 'Pidan para compartir';

  @override
  String get planning_dateIdea_brunch_date_activity3 => 'Alarguen la sobremesa con una segunda bebida';

  @override
  String get planning_dateIdea_brunch_date_activity4 => 'Den un paseo después';

  @override
  String get planning_dateIdea_cooking_class_title => 'Clase de cocina';

  @override
  String get planning_dateIdea_cooking_class_about => 'Apúntense a una clase y aprendan un plato nuevo con un cocinero. Salen con una habilidad nueva y el estómago lleno.';

  @override
  String get planning_dateIdea_cooking_class_activity1 => 'Elijan un plato de otra cultura';

  @override
  String get planning_dateIdea_cooking_class_activity2 => 'Trabajen en equipo';

  @override
  String get planning_dateIdea_cooking_class_activity3 => 'Prueben lo que hizo el otro';

  @override
  String get planning_dateIdea_cooking_class_activity4 => 'Cocínenlo de nuevo en casa';

  @override
  String get planning_dateIdea_cook_each_others_favourite_title => 'Cocinar el plato favorito del otro';

  @override
  String get planning_dateIdea_cook_each_others_favourite_about => 'Cada uno cocina el plato que más le gusta al otro. Muestra que prestan atención a lo que le importa.';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity1 => 'Pidan la receta y la historia';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity2 => 'Cocinen en la misma cocina';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity3 => 'Sírvanse el uno al otro';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity4 => 'Digan qué fue lo que más les gustó';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_title => 'Cata de jugos naturales';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_about => 'Licúen o exprimen distintas frutas y prueben combinaciones. Es saludable, colorido y fácil.';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity1 => 'Compren cinco frutas que les gusten';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity2 => 'Mezclen combinaciones nuevas';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity3 => 'Pónganle nombre a cada una';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity4 => 'Voten por la mejor';

  @override
  String get planning_dateIdea_museum_visit_title => 'Visita a un museo';

  @override
  String get planning_dateIdea_museum_visit_about => 'Pasen una tarde mirando cosas del pasado. Encontrarán algo de qué hablar en cada sala.';

  @override
  String get planning_dateIdea_museum_visit_activity1 => 'Elijan un museo que ninguno haya visitado';

  @override
  String get planning_dateIdea_museum_visit_activity2 => 'Elijan una pieza favorita cada uno';

  @override
  String get planning_dateIdea_museum_visit_activity3 => 'Adivinen la historia detrás de un objeto';

  @override
  String get planning_dateIdea_museum_visit_activity4 => 'Tomen algo para picar después';

  @override
  String get planning_dateIdea_art_gallery_title => 'Galería de arte';

  @override
  String get planning_dateIdea_art_gallery_about => 'Recorran una galería y digan qué ven en cada obra. Aprenderán cómo piensa el otro.';

  @override
  String get planning_dateIdea_art_gallery_activity1 => 'Elijan una obra que les guste a los dos';

  @override
  String get planning_dateIdea_art_gallery_activity2 => 'Elijan una que no les guste a ninguno';

  @override
  String get planning_dateIdea_art_gallery_activity3 => 'Adivinen qué quiso decir el artista';

  @override
  String get planning_dateIdea_art_gallery_activity4 => 'Compren una lámina pequeña';

  @override
  String get planning_dateIdea_live_music_title => 'Música en vivo';

  @override
  String get planning_dateIdea_live_music_about => 'Vayan a escuchar a una banda, un cantante o un coro en persona. Compartir un momento en vivo es difícil de superar.';

  @override
  String get planning_dateIdea_live_music_activity1 => 'Busquen un concierto local';

  @override
  String get planning_dateIdea_live_music_activity2 => 'Lleguen temprano para tener buen sitio';

  @override
  String get planning_dateIdea_live_music_activity3 => 'Canten lo que se sepan';

  @override
  String get planning_dateIdea_live_music_activity4 => 'Hablen después de su canción favorita';

  @override
  String get planning_dateIdea_theatre_show_title => 'Función de teatro';

  @override
  String get planning_dateIdea_theatre_show_about => 'Vean una obra, un musical o un espectáculo de danza. Arreglarse y ver una historia en vivo se siente como una ocasión especial.';

  @override
  String get planning_dateIdea_theatre_show_activity1 => 'Elijan una función que les guste a los dos';

  @override
  String get planning_dateIdea_theatre_show_activity2 => 'Arréglense un poco';

  @override
  String get planning_dateIdea_theatre_show_activity3 => 'Compartan algo para picar en el intermedio';

  @override
  String get planning_dateIdea_theatre_show_activity4 => 'Comenten después los personajes';

  @override
  String get planning_dateIdea_history_walk_title => 'Paseo histórico';

  @override
  String get planning_dateIdea_history_walk_about => 'Recorran la parte antigua de su ciudad y lean sus historias. Verán lugares conocidos de una forma nueva.';

  @override
  String get planning_dateIdea_history_walk_activity1 => 'Busquen un mapa o una guía en internet';

  @override
  String get planning_dateIdea_history_walk_activity2 => 'Paren en cada edificio antiguo';

  @override
  String get planning_dateIdea_history_walk_activity3 => 'Saquen una foto en cada parada';

  @override
  String get planning_dateIdea_history_walk_activity4 => 'Busquen después una historia más';

  @override
  String get planning_dateIdea_bookshop_browse_title => 'Visita a una librería';

  @override
  String get planning_dateIdea_bookshop_browse_about => 'Paseen por una librería y elijan un libro el uno para el otro. Regalar un libro dice que conoces a la otra persona.';

  @override
  String get planning_dateIdea_bookshop_browse_activity1 => 'Fijen un presupuesto pequeño';

  @override
  String get planning_dateIdea_bookshop_browse_activity2 => 'Elijan un libro el uno para el otro';

  @override
  String get planning_dateIdea_bookshop_browse_activity3 => 'Lean la primera página en voz alta';

  @override
  String get planning_dateIdea_bookshop_browse_activity4 => 'Tomen algo después';

  @override
  String get planning_dateIdea_learn_a_language_title => 'Aprender un idioma';

  @override
  String get planning_dateIdea_learn_a_language_about => 'Aprendan unas cuantas frases de un idioma que los dos quieran aprender. Pueden practicar el uno con el otro.';

  @override
  String get planning_dateIdea_learn_a_language_activity1 => 'Elijan un idioma';

  @override
  String get planning_dateIdea_learn_a_language_activity2 => 'Aprendan diez palabras útiles';

  @override
  String get planning_dateIdea_learn_a_language_activity3 => 'Pregúntense el uno al otro';

  @override
  String get planning_dateIdea_learn_a_language_activity4 => 'Úsenlas toda la semana';

  @override
  String get planning_dateIdea_documentary_night_title => 'Noche de documental';

  @override
  String get planning_dateIdea_documentary_night_about => 'Vean un documental sobre un tema que conozcan poco. Tendrán mucho de qué hablar después.';

  @override
  String get planning_dateIdea_documentary_night_activity1 => 'Túrnense para elegir el tema';

  @override
  String get planning_dateIdea_documentary_night_activity2 => 'Pausen para compartir lo que les sorprendió';

  @override
  String get planning_dateIdea_documentary_night_activity3 => 'Busquen algo que mencionó';

  @override
  String get planning_dateIdea_documentary_night_activity4 => 'Decidan qué ver después';

  @override
  String get planning_dateIdea_open_mic_night_title => 'Noche de micrófono abierto';

  @override
  String get planning_dateIdea_open_mic_night_about => 'Vayan a un micrófono abierto y escuchen el talento local. Es animado y barato, y todo puede pasar.';

  @override
  String get planning_dateIdea_open_mic_night_activity1 => 'Busquen un local cerca';

  @override
  String get planning_dateIdea_open_mic_night_activity2 => 'Elijan un número favorito';

  @override
  String get planning_dateIdea_open_mic_night_activity3 => 'Aplaudan con ganas';

  @override
  String get planning_dateIdea_open_mic_night_activity4 => 'Rétense a actuar';

  @override
  String get planning_dateIdea_local_festival_title => 'Fiesta local';

  @override
  String get planning_dateIdea_local_festival_about => 'Visiten un festival, una feria o un desfile de su zona. Unirse a la multitud los hace sentirse parte de algo.';

  @override
  String get planning_dateIdea_local_festival_activity1 => 'Miren qué hay este mes';

  @override
  String get planning_dateIdea_local_festival_activity2 => 'Prueben la comida del festival';

  @override
  String get planning_dateIdea_local_festival_activity3 => 'Bailen un poco';

  @override
  String get planning_dateIdea_local_festival_activity4 => 'Sáquense una foto de grupo';

  @override
  String get planning_dateIdea_heritage_site_visit_title => 'Visita a un sitio histórico';

  @override
  String get planning_dateIdea_heritage_site_visit_about => 'Visiten un lugar histórico, un castillo o un monumento cerca de ustedes. Entender de dónde vienen da profundidad a su día.';

  @override
  String get planning_dateIdea_heritage_site_visit_activity1 => 'Lean una breve historia antes de ir';

  @override
  String get planning_dateIdea_heritage_site_visit_activity2 => 'Súmense a una visita guiada si hay una';

  @override
  String get planning_dateIdea_heritage_site_visit_activity3 => 'Saquen una foto en la entrada';

  @override
  String get planning_dateIdea_heritage_site_visit_activity4 => 'Hablen de lo que aprendieron';

  @override
  String get planning_dateIdea_library_afternoon_title => 'Tarde en la biblioteca';

  @override
  String get planning_dateIdea_library_afternoon_about => 'Pasen una tarde tranquila entre estanterías y elijan algo nuevo. Es gratis y relajante.';

  @override
  String get planning_dateIdea_library_afternoon_activity1 => 'Elijan un libro el uno para el otro';

  @override
  String get planning_dateIdea_library_afternoon_activity2 => 'Lean lado a lado';

  @override
  String get planning_dateIdea_library_afternoon_activity3 => 'Busquen un tema que ninguno conozca';

  @override
  String get planning_dateIdea_library_afternoon_activity4 => 'Pidan prestado algo para leer juntos';

  @override
  String get planning_dateIdea_attend_a_talk_title => 'Asistir a una charla';

  @override
  String get planning_dateIdea_attend_a_talk_about => 'Vayan a una charla, conferencia o taller gratuito sobre un tema que les interese. Aprender juntos les da cosas nuevas que compartir.';

  @override
  String get planning_dateIdea_attend_a_talk_activity1 => 'Busquen eventos locales';

  @override
  String get planning_dateIdea_attend_a_talk_activity2 => 'Elijan un tema que no conozcan';

  @override
  String get planning_dateIdea_attend_a_talk_activity3 => 'Hagan una pregunta';

  @override
  String get planning_dateIdea_attend_a_talk_activity4 => 'Comenten la charla con algo de beber';

  @override
  String get planning_dateIdea_spa_day_title => 'Día de spa';

  @override
  String get planning_dateIdea_spa_day_about => 'Pasen un día mimándose en un spa o un salón. Descansar y cuidarse el uno al otro los recarga a los dos.';

  @override
  String get planning_dateIdea_spa_day_activity1 => 'Reserven un masaje o una limpieza facial';

  @override
  String get planning_dateIdea_spa_day_activity2 => 'Relájense en la piscina o la sauna';

  @override
  String get planning_dateIdea_spa_day_activity3 => 'Pónganse su ropa más cómoda';

  @override
  String get planning_dateIdea_spa_day_activity4 => 'Quédense a almorzar después';

  @override
  String get planning_dateIdea_home_spa_night_title => 'Noche de spa en casa';

  @override
  String get planning_dateIdea_home_spa_night_about => 'Conviertan su baño en un spa por una noche. Es barato, fácil y se siente como un capricho.';

  @override
  String get planning_dateIdea_home_spa_night_activity1 => 'Hagan una mascarilla con cosas de la cocina';

  @override
  String get planning_dateIdea_home_spa_night_activity2 => 'Enciendan velas y pongan música suave';

  @override
  String get planning_dateIdea_home_spa_night_activity3 => 'Remojen los pies en agua tibia';

  @override
  String get planning_dateIdea_home_spa_night_activity4 => 'Tomen una infusión';

  @override
  String get planning_dateIdea_foot_massage_swap_title => 'Masaje de pies por turnos';

  @override
  String get planning_dateIdea_foot_massage_swap_about => 'Háganse el uno al otro un masaje suave de pies o de manos. El contacto cuidadoso ayuda a relajarse a los dos.';

  @override
  String get planning_dateIdea_foot_massage_swap_activity1 => 'Calienten un poco de aceite o crema';

  @override
  String get planning_dateIdea_foot_massage_swap_activity2 => 'Den masaje diez minutos cada uno';

  @override
  String get planning_dateIdea_foot_massage_swap_activity3 => 'Pregunten qué se siente bien';

  @override
  String get planning_dateIdea_foot_massage_swap_activity4 => 'Terminen con una bebida caliente';

  @override
  String get planning_dateIdea_meditate_together_title => 'Meditar juntos';

  @override
  String get planning_dateIdea_meditate_together_about => 'Siéntense quietos y respiren lado a lado unos minutos. No hacer nada juntos es mejor de lo que suena.';

  @override
  String get planning_dateIdea_meditate_together_activity1 => 'Elijan una sesión guiada corta';

  @override
  String get planning_dateIdea_meditate_together_activity2 => 'Siéntense cómodos uno frente al otro';

  @override
  String get planning_dateIdea_meditate_together_activity3 => 'Respiren despacio juntos';

  @override
  String get planning_dateIdea_meditate_together_activity4 => 'Cuenten después cómo se sienten';

  @override
  String get planning_dateIdea_nap_date_title => 'Cita de siesta';

  @override
  String get planning_dateIdea_nap_date_about => 'Planeen una siesta juntos por la tarde. Descansar bien está subestimado, y es más agradable en compañía.';

  @override
  String get planning_dateIdea_nap_date_activity1 => 'Cierren las cortinas';

  @override
  String get planning_dateIdea_nap_date_activity2 => 'Pongan los teléfonos en silencio';

  @override
  String get planning_dateIdea_nap_date_activity3 => 'Pongan una alarma de treinta minutos';

  @override
  String get planning_dateIdea_nap_date_activity4 => 'Despierten con una bebida fría';

  @override
  String get planning_dateIdea_lazy_sunday_title => 'Domingo de pereza';

  @override
  String get planning_dateIdea_lazy_sunday_about => 'No hagan planes y vayan a su ritmo todo el día. Les permite bajar el ritmo a los dos después de una semana ajetreada.';

  @override
  String get planning_dateIdea_lazy_sunday_activity1 => 'Duerman hasta tarde';

  @override
  String get planning_dateIdea_lazy_sunday_activity2 => 'Preparen un desayuno tardío';

  @override
  String get planning_dateIdea_lazy_sunday_activity3 => 'Elijan una película para la tarde';

  @override
  String get planning_dateIdea_lazy_sunday_activity4 => 'Quédense con su ropa cómoda';

  @override
  String get planning_dateIdea_hammock_afternoon_title => 'Tarde de hamaca';

  @override
  String get planning_dateIdea_hammock_afternoon_about => 'Cuelguen una hamaca o extiendan una esterilla a la sombra y descansen. Brisa suave, buena compañía y nada que hacer.';

  @override
  String get planning_dateIdea_hammock_afternoon_activity1 => 'Busquen un lugar con sombra';

  @override
  String get planning_dateIdea_hammock_afternoon_activity2 => 'Lleven una bebida fría';

  @override
  String get planning_dateIdea_hammock_afternoon_activity3 => 'Escuchen las hojas';

  @override
  String get planning_dateIdea_hammock_afternoon_activity4 => 'Hablen de nada en particular';

  @override
  String get planning_dateIdea_tea_and_talk_title => 'Té y conversación';

  @override
  String get planning_dateIdea_tea_and_talk_about => 'Preparen una tetera y tengan una conversación larga y pausada. Es una forma sencilla de ponerse al día de verdad.';

  @override
  String get planning_dateIdea_tea_and_talk_activity1 => 'Preparen algo que les guste a los dos';

  @override
  String get planning_dateIdea_tea_and_talk_activity2 => 'Pregunten por lo mejor de su semana';

  @override
  String get planning_dateIdea_tea_and_talk_activity3 => 'Pregunten por lo más difícil';

  @override
  String get planning_dateIdea_tea_and_talk_activity4 => 'Escuchen sin tratar de arreglar nada';

  @override
  String get planning_dateIdea_gratitude_evening_title => 'Noche de gratitud';

  @override
  String get planning_dateIdea_gratitude_evening_about => 'Túrnense para decir qué agradecen del otro y de su vida. Les recuerda por qué se eligieron.';

  @override
  String get planning_dateIdea_gratitude_evening_activity1 => 'Escriban tres cosas cada uno';

  @override
  String get planning_dateIdea_gratitude_evening_activity2 => 'Léanlas en voz alta';

  @override
  String get planning_dateIdea_gratitude_evening_activity3 => 'Añadan algunas más';

  @override
  String get planning_dateIdea_gratitude_evening_activity4 => 'Guarden las notas en un frasco';

  @override
  String get planning_dateIdea_phone_free_evening_title => 'Noche sin teléfonos';

  @override
  String get planning_dateIdea_phone_free_evening_about => 'Apaguen los teléfonos toda la noche. La atención completa del otro es poco común, y se siente bien.';

  @override
  String get planning_dateIdea_phone_free_evening_activity1 => 'Dejen los teléfonos en otra habitación';

  @override
  String get planning_dateIdea_phone_free_evening_activity2 => 'Cocinen o jueguen algo';

  @override
  String get planning_dateIdea_phone_free_evening_activity3 => 'Enciendan una vela';

  @override
  String get planning_dateIdea_phone_free_evening_activity4 => 'Fíjense en lo distinto que se siente';

  @override
  String get planning_dateIdea_pool_day_title => 'Día de piscina';

  @override
  String get planning_dateIdea_pool_day_about => 'Pasen una tarde tumbados junto a una piscina. Agua fresca y ningún plan hacen un día fácil.';

  @override
  String get planning_dateIdea_pool_day_activity1 => 'Lleven un libro y protector solar';

  @override
  String get planning_dateIdea_pool_day_activity2 => 'Floten juntos un rato';

  @override
  String get planning_dateIdea_pool_day_activity3 => 'Compartan algo fresco para picar';

  @override
  String get planning_dateIdea_pool_day_activity4 => 'Hagan una carrera de un largo por diversión';

  @override
  String get planning_dateIdea_stretch_and_breathe_title => 'Estirar y respirar';

  @override
  String get planning_dateIdea_stretch_and_breathe_about => 'Hagan una rutina suave de estiramientos y calmen la respiración. Su cuerpo se lo agradecerá a los dos.';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity1 => 'Sigan un video corto';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity2 => 'Estiren lado a lado';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity3 => 'Cuenten respiraciones juntos';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity4 => 'Terminen con un vaso de agua';

  @override
  String get planning_dateIdea_sit_by_the_water_title => 'Sentarse junto al agua';

  @override
  String get planning_dateIdea_sit_by_the_water_about => 'Busquen un lugar tranquilo cerca de un lago, un río o el mar y simplemente siéntense. El agua calma, y allí el silencio resulta fácil.';

  @override
  String get planning_dateIdea_sit_by_the_water_activity1 => 'Lleven una manta y algo de fruta';

  @override
  String get planning_dateIdea_sit_by_the_water_activity2 => 'Miren el agua';

  @override
  String get planning_dateIdea_sit_by_the_water_activity3 => 'Hablen o quédense callados';

  @override
  String get planning_dateIdea_sit_by_the_water_activity4 => 'Quédense hasta que cambie la luz';

  @override
  String get planning_dateIdea_night_drive_title => 'Paseo nocturno en coche';

  @override
  String get planning_dateIdea_night_drive_about => 'Conduzcan con las ventanillas bajadas, música y sin plan. Las carreteras tranquilas de noche parecen un secreto.';

  @override
  String get planning_dateIdea_night_drive_activity1 => 'Elijan una playlist que les encante a los dos';

  @override
  String get planning_dateIdea_night_drive_activity2 => 'Elijan una ruta segura y tranquila';

  @override
  String get planning_dateIdea_night_drive_activity3 => 'Paren a por algo para picar por el camino';

  @override
  String get planning_dateIdea_night_drive_activity4 => 'Aparquen en un sitio con vistas';

  @override
  String get planning_dateIdea_explore_a_new_town_title => 'Explorar un pueblo nuevo';

  @override
  String get planning_dateIdea_explore_a_new_town_about => 'Visiten un pueblo o un barrio al que nunca hayan ido. Descubrirlo juntos lo hace suyo.';

  @override
  String get planning_dateIdea_explore_a_new_town_activity1 => 'Elijan un lugar a una o dos horas';

  @override
  String get planning_dateIdea_explore_a_new_town_activity2 => 'Deambulen un rato sin mapa';

  @override
  String get planning_dateIdea_explore_a_new_town_activity3 => 'Coman en un sitio local';

  @override
  String get planning_dateIdea_explore_a_new_town_activity4 => 'Encuentren algo para llevarse a casa';

  @override
  String get planning_dateIdea_weekend_getaway_title => 'Escapada de fin de semana';

  @override
  String get planning_dateIdea_weekend_getaway_about => 'Salgan de la ciudad una o dos noches y conozcan un lugar nuevo. Cambiar de aires les permite desconectar de verdad a los dos.';

  @override
  String get planning_dateIdea_weekend_getaway_activity1 => 'Elijan un lugar que se ajuste a su presupuesto';

  @override
  String get planning_dateIdea_weekend_getaway_activity2 => 'Planeen una sola cosa y dejen el resto abierto';

  @override
  String get planning_dateIdea_weekend_getaway_activity3 => 'Coman algo que recordarán';

  @override
  String get planning_dateIdea_weekend_getaway_activity4 => 'Saquen muchas fotos';

  @override
  String get planning_dateIdea_hot_air_balloon_title => 'Globo aerostático';

  @override
  String get planning_dateIdea_hot_air_balloon_about => 'Floten sobre el campo al amanecer. Es un momento de lista de deseos que comparten.';

  @override
  String get planning_dateIdea_hot_air_balloon_activity1 => 'Reserven un vuelo en un día despejado';

  @override
  String get planning_dateIdea_hot_air_balloon_activity2 => 'Abríguense bien';

  @override
  String get planning_dateIdea_hot_air_balloon_activity3 => 'Tómense de la mano al elevarse';

  @override
  String get planning_dateIdea_hot_air_balloon_activity4 => 'Desayunen después de aterrizar';

  @override
  String get planning_dateIdea_road_trip_title => 'Viaje por carretera';

  @override
  String get planning_dateIdea_road_trip_about => 'Elijan una dirección, llenen el depósito y vayan. El viaje es lo importante.';

  @override
  String get planning_dateIdea_road_trip_activity1 => 'Armen una playlist juntos';

  @override
  String get planning_dateIdea_road_trip_activity2 => 'Lleven snacks y agua';

  @override
  String get planning_dateIdea_road_trip_activity3 => 'Paren en cualquier cosa interesante';

  @override
  String get planning_dateIdea_road_trip_activity4 => 'Túrnense para conducir y orientar';

  @override
  String get planning_dateIdea_tourist_in_your_city_title => 'Turistas en su ciudad';

  @override
  String get planning_dateIdea_tourist_in_your_city_about => 'Pasen un día visitando los lugares a los que van los visitantes, en su propia ciudad. Encontrarán cosas en las que nunca se habían fijado.';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity1 => 'Busquen los lugares más destacados';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity2 => 'Saquen una foto en cada uno';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity3 => 'Coman como turistas';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity4 => 'Pongan nota a su propia ciudad del uno al diez';

  @override
  String get planning_dateIdea_amusement_park_title => 'Parque de atracciones';

  @override
  String get planning_dateIdea_amusement_park_about => 'Suban a las atracciones y coman snacks como niños. Gritar juntos los acerca más de lo que imaginan.';

  @override
  String get planning_dateIdea_amusement_park_activity1 => 'Elijan las atracciones imprescindibles';

  @override
  String get planning_dateIdea_amusement_park_activity2 => 'Tómense de la mano en la que da miedo';

  @override
  String get planning_dateIdea_amusement_park_activity3 => 'Compartan algo dulce';

  @override
  String get planning_dateIdea_amusement_park_activity4 => 'Ganen un premio en una caseta';

  @override
  String get planning_dateIdea_boat_ride_title => 'Paseo en barco';

  @override
  String get planning_dateIdea_boat_ride_about => 'Naveguen en barco por un lago, un río o el mar. Estar sobre el agua cambia cómo se ve todo.';

  @override
  String get planning_dateIdea_boat_ride_activity1 => 'Elijan un trayecto corto';

  @override
  String get planning_dateIdea_boat_ride_activity2 => 'Lleven una chaqueta ligera';

  @override
  String get planning_dateIdea_boat_ride_activity3 => 'Vean pasar la orilla';

  @override
  String get planning_dateIdea_boat_ride_activity4 => 'Compartan algo para picar en cubierta';

  @override
  String get planning_dateIdea_camping_title => 'Acampada';

  @override
  String get planning_dateIdea_camping_about => 'Pasen una noche bajo una tienda o bajo las estrellas. Cocinarán, conversarán y dormirán lejos del ruido.';

  @override
  String get planning_dateIdea_camping_activity1 => 'Elijan un sitio seguro y tranquilo';

  @override
  String get planning_dateIdea_camping_activity2 => 'Lleven comida fácil de cocinar';

  @override
  String get planning_dateIdea_camping_activity3 => 'Hagan una fogata si está permitido';

  @override
  String get planning_dateIdea_camping_activity4 => 'Levántense temprano para ver el amanecer';

  @override
  String get planning_dateIdea_volunteer_together_title => 'Hacer voluntariado juntos';

  @override
  String get planning_dateIdea_volunteer_together_about => 'Dediquen una tarde a una causa que les importe a los dos. Ayudar a otros en pareja se siente bien y muestra lo que valoran.';

  @override
  String get planning_dateIdea_volunteer_together_activity1 => 'Elijan una causa que compartan';

  @override
  String get planning_dateIdea_volunteer_together_activity2 => 'Apúntense a un turno corto';

  @override
  String get planning_dateIdea_volunteer_together_activity3 => 'Hablen de cómo se sintieron';

  @override
  String get planning_dateIdea_volunteer_together_activity4 => 'Planeen volver a hacerlo';

  @override
  String get planning_dateIdea_market_wander_title => 'Paseo por el mercado';

  @override
  String get planning_dateIdea_market_wander_about => 'Paseen por un mercado concurrido sin lista. Hay color, ruido y pequeños tesoros por todas partes.';

  @override
  String get planning_dateIdea_market_wander_activity1 => 'Fijen un presupuesto pequeño cada uno';

  @override
  String get planning_dateIdea_market_wander_activity2 => 'Encuentren algo el uno para el otro';

  @override
  String get planning_dateIdea_market_wander_activity3 => 'Prueben un snack de un puesto';

  @override
  String get planning_dateIdea_market_wander_activity4 => 'Regateen juntos';

  @override
  String get planning_dateIdea_random_bus_ride_title => 'Viaje en autobús al azar';

  @override
  String get planning_dateIdea_random_bus_ride_about => 'Súbanse a un autobús o a un trotro, lleguen hasta el final de la línea y vean qué hay. Casi no cuesta nada.';

  @override
  String get planning_dateIdea_random_bus_ride_activity1 => 'Elijan una ruta que nunca hayan tomado';

  @override
  String get planning_dateIdea_random_bus_ride_activity2 => 'Bájense en una parada que parezca interesante';

  @override
  String get planning_dateIdea_random_bus_ride_activity3 => 'Busquen dónde comer';

  @override
  String get planning_dateIdea_random_bus_ride_activity4 => 'Encuentren juntos el camino a casa';

  @override
  String get planning_dateIdea_mystery_date_title => 'Cita misteriosa';

  @override
  String get planning_dateIdea_mystery_date_about => 'Uno de ustedes planea todo el día y lo mantiene en secreto. Confiar el uno en el otro con la sorpresa es la mitad de la diversión.';

  @override
  String get planning_dateIdea_mystery_date_activity1 => 'Elijan quién planea';

  @override
  String get planning_dateIdea_mystery_date_activity2 => 'Den solo la hora para encontrarse';

  @override
  String get planning_dateIdea_mystery_date_activity3 => 'Vístanse para cualquier cosa';

  @override
  String get planning_dateIdea_mystery_date_activity4 => 'Cambien de papeles la próxima vez';

  @override
  String get planning_dateIdea_waterfall_trip_title => 'Visita a una cascada';

  @override
  String get planning_dateIdea_waterfall_trip_about => 'Caminen hasta una cascada y refrésquense con la bruma. El sonido y el verde a su alrededor los renuevan a los dos.';

  @override
  String get planning_dateIdea_waterfall_trip_activity1 => 'Elijan un sendero seguro y conocido';

  @override
  String get planning_dateIdea_waterfall_trip_activity2 => 'Lleven agua y algo para picar';

  @override
  String get planning_dateIdea_waterfall_trip_activity3 => 'Saquen fotos entre la bruma';

  @override
  String get planning_dateIdea_waterfall_trip_activity4 => 'Descansen y disfruten del sonido';

  @override
  String get planning_catScrResetTitle => '¿Restablecer la plantilla?';

  @override
  String get planning_catScrResetBody => 'Los planes nuevos empezarán con la versión de Attune. Los planes que ya hicieron no cambian.';

  @override
  String get planning_catScrResetConfirm => 'Restablecer';

  @override
  String planning_catScrDeleteTitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $name y sus $count planes?',
      one: '¿Eliminar $name y su plan?',
    );
    return '$_temp0';
  }

  @override
  String get planning_catScrDeleteBody => 'Puedes pedirle a soporte que la restaure en un plazo de 30 días.';

  @override
  String get planning_catScrDeleteConfirm => 'Eliminar';

  @override
  String get planning_catScrOptionsTooltip => 'Opciones de la categoría';

  @override
  String get planning_catScrMenuClosed => 'Hechos y archivados';

  @override
  String get planning_catScrMenuEditTemplate => 'Editar plantilla';

  @override
  String get planning_catScrMenuEdit => 'Renombrar o cambiar el estilo';

  @override
  String get planning_catScrMenuShow => 'Mostrar en Planes';

  @override
  String get planning_catScrMenuHide => 'Ocultar';

  @override
  String get planning_catScrMenuReset => 'Restablecer plantilla';

  @override
  String get planning_catScrMenuDelete => 'Eliminar categoría';

  @override
  String get planning_catScrNewNote => 'Nueva nota';

  @override
  String get planning_catScrNewPlan => 'Nuevo plan';

  @override
  String get planning_catScrLoadingNotes => 'Cargando notas';

  @override
  String get planning_catScrLoadingPlans => 'Cargando planes';

  @override
  String get planning_catScrNoNotes => 'Aún no hay notas';

  @override
  String get planning_catScrNoPlans => 'Aún no hay planes aquí';

  @override
  String get planning_catScrNoNotesDetail => 'Escriban algo; los dos lo verán.';

  @override
  String get planning_catScrNoPlansDetail => 'Empiecen un plan y los dos lo verán aquí.';

  @override
  String get planning_catScrWriteOne => 'Escribir una';

  @override
  String get planning_catScrStartOne => 'Empezar uno';

  @override
  String get planning_catScrLoadingMore => 'Cargando más';

  @override
  String get planning_catScrLoadMoreFailed => 'No se pudo cargar más. Inténtalo de nuevo';

  @override
  String get planning_catScrNothingFinished => 'Aún no hay nada terminado';

  @override
  String get planning_catScrPinned => 'Fijados';

  @override
  String planning_catScrChecklistDone(int done, int total) {
    return '$done de $total hechos';
  }

  @override
  String get planning_catScrPreviousDates => 'Citas anteriores';

  @override
  String planning_catScrLovedNudge(String title) {
    return '¿Cómo estuvo $title? Añadan lo que les encantó.';
  }

  @override
  String get planning_catScrLoadingDateIdeas => 'Cargando ideas de citas';

  @override
  String get planning_catScrSurpriseUs => 'Sorpréndenos';

  @override
  String get planning_catScrBrowseIdeas => 'Ver ideas';

  @override
  String get planning_catScrReadyTitle => '¿Listos para una noche de cita?';

  @override
  String get planning_catScrReadyBody => 'Vean ideas y planeen una que les encante a los dos, o toquen Sorpréndenos y elegiremos una por ustedes.';

  @override
  String get planning_catScrIdeasRetry => 'No se pudieron cargar las ideas. Inténtalo de nuevo';

  @override
  String get planning_catScrLikesPrivate => 'Marca con «me gusta» las ideas mientras exploras. Tus «me gusta» siguen siendo privados hasta que a los dos les guste la misma.';

  @override
  String get planning_catScrLoading => 'Cargando';

  @override
  String get planning_catScrNoDatesYet => 'Las noches de cita que han tenido aparecerán aquí.';

  @override
  String get planning_guidePlusFaqQ => '¿Por qué mi plan nuevo empezó en blanco?';

  @override
  String get planning_guidePlusFaqA => 'Empezar un plan desde esta plantilla forma parte de Plus, así que sin Plus un plan nuevo empieza en blanco, y puedes tocar Usar plantilla para ver Plus.';

  @override
  String get planning_guideOwnPlans_title => 'Tus propios planes';

  @override
  String get planning_guideOwnPlans_heading => 'Cómo funcionan tus propios planes';

  @override
  String get planning_guideOwnPlans_blocksTitle => 'Los bloques de tu plan';

  @override
  String get planning_guideOwnPlans_note => 'Añade los bloques que necesites con Insertar, en la barra de la parte inferior de tu plan.';

  @override
  String get planning_guideOwnPlans_about => 'Un plan en una categoría que crearon ustedes empieza en blanco, y eligen los bloques que necesita.';

  @override
  String get planning_guideOwnPlans_step1 => 'Toca + en la página de la categoría y ponle un título a tu plan.';

  @override
  String get planning_guideOwnPlans_step2 => 'Cuando estés dentro de tu plan, toca Insertar en la barra de la parte inferior.';

  @override
  String get planning_guideOwnPlans_step3 => 'Toca un bloque, como Lista de verificación, Fecha, Lugar o Presupuesto, y se coloca donde esté tu cursor.';

  @override
  String get planning_guideOwnPlans_step4 => 'Puedes añadir más bloques a medida que tu plan crezca.';

  @override
  String get planning_guideOwnPlans_step5 => 'Vuelve cuando quieras; tu pareja también puede añadir y cambiar cosas.';

  @override
  String get planning_guideOwnPlans_tip1 => 'Empieza con el bloque o los dos bloques que necesites y añade más después.';

  @override
  String get planning_guideOwnPlans_tip2 => 'Una cuenta regresiva cuenta hasta una sola fecha, así que si tu plan tiene más de una fecha, toca la cuenta regresiva para elegir cuál usa.';

  @override
  String get planning_guideOwnPlans_faq1Q => '¿Puedo hacer que cada plan nuevo empiece con los mismos bloques?';

  @override
  String get planning_guideOwnPlans_faq1A => 'Sí, toca Editar plantilla en el menú de la categoría, y los planes nuevos podrán empezar desde ella.';

  @override
  String get planning_guideOwnPlans_faq2Q => '¿Dónde se coloca un bloque nuevo?';

  @override
  String get planning_guideOwnPlans_faq2A => 'Se coloca donde esté tu cursor, y si no hay cursor, va después del último bloque que tocaste, o al final.';

  @override
  String get planning_guideOwnPlans_faq3Q => '¿Aparecerá una fecha en mi calendario?';

  @override
  String get planning_guideOwnPlans_faq3A => 'Sí, una fecha que pongas en un bloque Fecha aparece en la pestaña Calendario.';

  @override
  String get planning_guideOwnPlans_faq4Q => '¿Puedo mover o eliminar un bloque?';

  @override
  String get planning_guideOwnPlans_faq4A => 'Sí, abre el menú del bloque y toca Subir, Bajar o Eliminar.';

  @override
  String get planning_guideDateNights_title => 'Noches de cita';

  @override
  String get planning_guideDateNights_heading => 'Cómo funciona planear una noche de cita';

  @override
  String get planning_guideDateNights_blocksTitle => 'Los bloques de tu plan de noche de cita';

  @override
  String get planning_guideDateNights_note => 'Planeen una noche fuera, cuenten los días que faltan y guarden sus recuerdos de ella.';

  @override
  String get planning_guideDateNights_about => 'Noches de cita les ayuda a planear una noche fuera y, después, guarda lo que les encantó y sus fotos.';

  @override
  String get planning_guideDateNights_step1 => 'Cuando creas un plan de noche de cita, te preguntan «¿Cuándo es la cita?», y si aún no estás seguro, puedes tocar Omitir.';

  @override
  String get planning_guideDateNights_step2 => 'Rellena Where y luego escribe tu plan en The plan.';

  @override
  String get planning_guideDateNights_step3 => 'Si tienes un enlace de la idea, añádelo en Idea link.';

  @override
  String get planning_guideDateNights_step4 => 'Añade lo que esperas gastar en Gastos, que empieza con Food, Drinks y Transport.';

  @override
  String get planning_guideDateNights_step5 => 'Después de la noche, escribe lo que te encantó y añade tus fotos o videos a Memories.';

  @override
  String get planning_guideDateNights_tip1 => 'Si no saben qué hacer, toquen Ver ideas o Sorpréndenos en la página de Noches de cita.';

  @override
  String get planning_guideDateNights_tip2 => 'Añade la fecha en cuanto la sepas, porque la cuenta regresiva empieza entonces.';

  @override
  String get planning_guideDateNights_tip3 => 'Escribe lo que te encantó poco después de la noche, porque las cosas pequeñas se olvidan fácilmente.';

  @override
  String get planning_guideDateNights_faq1Q => '¿Puedo planear una noche de cita antes de saber la fecha?';

  @override
  String get planning_guideDateNights_faq1A => 'Sí, toca Omitir cuando tu plan de noche de cita pida la fecha, y podrás añadirla más tarde.';

  @override
  String get planning_guideDateNights_faq2Q => '¿Aparecerá la fecha en mi calendario?';

  @override
  String get planning_guideDateNights_faq2A => 'Sí, la fecha de When aparece en la pestaña Calendario.';

  @override
  String get planning_guideDateNights_faq3Q => '¿Mi noche de cita aparece en el mapa?';

  @override
  String get planning_guideDateNights_faq3A => 'Sí, en cuanto Where tiene un lugar, aparece como un marcador en la pestaña Mapa, y al tocar el marcador se abre tu plan de noche de cita.';

  @override
  String get planning_guideDateNights_faq4Q => '¿Puede mi pareja ver las ideas que me gustan?';

  @override
  String get planning_guideDateNights_faq4A => 'No, tus «me gusta» son privados, y una idea solo aparece como que gusta cuando a tu pareja también le gusta.';

  @override
  String get planning_guideDateNights_faq5Q => '¿Qué hace Sorpréndenos?';

  @override
  String get planning_guideDateNights_faq5A => 'Elige una idea de cita al azar y omite cualquier idea que hayan planeado en los últimos 30 días, y puedes tocar Otra para elegir de nuevo.';

  @override
  String get planning_guideDateNights_faq6Q => '¿Puedo añadir un video a Memories?';

  @override
  String get planning_guideDateNights_faq6A => 'Sí, toca Añadir un video, y un video puede durar hasta 3 minutos.';

  @override
  String get planning_guideDiet_title => 'Dieta';

  @override
  String get planning_guideDiet_heading => 'Cómo funciona planear tus comidas';

  @override
  String get planning_guideDiet_blocksTitle => 'Los bloques de tu plan de comidas';

  @override
  String get planning_guideDiet_note => 'Planea tus comidas de la semana y cocina en casa más a menudo.';

  @override
  String get planning_guideDiet_about => 'Dieta te ayuda a planear tus comidas de la semana, y también cuenta cuántas veces cocinas en casa.';

  @override
  String get planning_guideDiet_step1 => 'Cuando creas un plan de comidas, te preguntan cuántas veces por semana quieres cocinar en casa, y puedes elegir de 1 a 7.';

  @override
  String get planning_guideDiet_step2 => 'Rellena la tabla Meal plan para cada día.';

  @override
  String get planning_guideDiet_step3 => 'Añade lo que necesitas comprar a Shopping.';

  @override
  String get planning_guideDiet_step4 => 'Cada vez que cocines en casa, toca Hecho hoy en Cook at home.';

  @override
  String get planning_guideDiet_step5 => 'Si olvidaste un día, toca Otro día y elígelo.';

  @override
  String get planning_guideDiet_tip1 => 'Elige un número que puedas mantener, y toca Veces por semana cuando quieras cambiarlo.';

  @override
  String get planning_guideDiet_tip2 => 'Una semana nueva empieza cada lunes, y la semana pasada no se acumula.';

  @override
  String get planning_guideDiet_faq1Q => '¿Cuántas veces por semana puedo elegir?';

  @override
  String get planning_guideDiet_faq1A => 'Puedes elegir desde una vez por semana hasta 7 veces por semana.';

  @override
  String get planning_guideDiet_faq2Q => '¿Puede mi pareja marcar también un día?';

  @override
  String get planning_guideDiet_faq2A => 'Sí, tú o tu pareja pueden tocar Hecho hoy, y cada día cuenta una vez.';

  @override
  String get planning_guideDiet_faq3Q => 'Olvidé tocar ayer, ¿puedo arreglarlo?';

  @override
  String get planning_guideDiet_faq3A => 'Sí, toca Otro día y puedes elegir cualquiera de los últimos 7 días.';

  @override
  String get planning_guideDiet_faq4Q => '¿Cuándo vuelve a empezar la semana?';

  @override
  String get planning_guideDiet_faq4A => 'Vuelve a empezar cada lunes.';

  @override
  String get planning_guideDiet_faq5Q => '¿Puedo ver cómo ha ido?';

  @override
  String get planning_guideDiet_faq5A => 'Sí, Progreso con el tiempo muestra cada semana pasada como una barra.';

  @override
  String get planning_guideEvents_title => 'Eventos';

  @override
  String get planning_guideEvents_heading => 'Cómo funciona planear un evento';

  @override
  String get planning_guideEvents_blocksTitle => 'Los bloques de tu plan de evento';

  @override
  String get planning_guideEvents_note => 'Planeen un gran día, como una boda o un cumpleaños, con todo en un solo lugar.';

  @override
  String get planning_guideEvents_about => 'Eventos es para los grandes días que planean con su pareja, y reúne la fecha, los costos, las reservas y los invitados en un solo plan.';

  @override
  String get planning_guideEvents_step1 => 'Cuando creas un plan de evento, eliges qué celebras, y luego añades el día si lo sabes.';

  @override
  String get planning_guideEvents_step2 => 'En la portada, toca el nombre para renombrar tu evento.';

  @override
  String get planning_guideEvents_step3 => 'Añade tus importes en Gastos, cuyas líneas empiezan sin importes.';

  @override
  String get planning_guideEvents_step4 => 'Repasa To book y marca cada cosa cuando esté reservada.';

  @override
  String get planning_guideEvents_step5 => 'Añade a tus invitados a la tabla Guests.';

  @override
  String get planning_guideEvents_tip1 => 'Elige el tipo al empezar, porque la lista To book y los costos están hechos para ese tipo.';

  @override
  String get planning_guideEvents_tip2 => 'Toca un número encima de la lista de invitados, como Coming, para ver solo a esos invitados.';

  @override
  String get planning_guideEvents_tip3 => 'Añade a tu proveedor de catering, tu local y tus otros proveedores a Suppliers, para que tú o tu pareja puedan llamarlos o escribirles desde su plan de evento con un toque.';

  @override
  String get planning_guideEvents_faq1Q => '¿Qué tipos de evento puedo elegir?';

  @override
  String get planning_guideEvents_faq1A => 'Puedes elegir Boda, Cumpleaños, Aniversario, Compromiso, Baby shower, Graduación, Fiesta u Otra cosa.';

  @override
  String get planning_guideEvents_faq2Q => '¿Puedo cambiar el tipo más adelante?';

  @override
  String get planning_guideEvents_faq2A => 'Sí, toca el tipo debajo del nombre en la portada, y tus listas se quedan como están.';

  @override
  String get planning_guideEvents_faq3Q => '¿Un aniversario tiene lista de invitados?';

  @override
  String get planning_guideEvents_faq3A => 'No, si eliges Aniversario al empezar, tu plan de evento no tiene tabla Guests.';

  @override
  String get planning_guideEvents_faq4Q => '¿Cuántos invitados puedo añadir?';

  @override
  String get planning_guideEvents_faq4A => 'Puedes añadir hasta 500.';

  @override
  String get planning_guideEvents_faq5Q => '¿Cómo veo solo a los invitados que vienen?';

  @override
  String get planning_guideEvents_faq5A => 'Toca Coming encima de la lista, y tócalo otra vez para ver a todos.';

  @override
  String get planning_guideEvents_faq6Q => '¿Puedo omitir las preguntas?';

  @override
  String get planning_guideEvents_faq6A => 'Sí, toca Omitir, y tu plan de evento empezará desde la plantilla tal como está.';

  @override
  String get planning_guideBaby_title => 'Bebé';

  @override
  String get planning_guideBaby_heading => 'Cómo funciona planear para su bebé';

  @override
  String get planning_guideBaby_blocksTitle => 'Los bloques de tu plan del bebé';

  @override
  String get planning_guideBaby_note => 'Prepárense juntos para su bebé, con la fecha del parto, la bolsa del hospital y el cuarto del bebé en un solo lugar.';

  @override
  String get planning_guideBaby_about => 'Bebé es para los meses antes de que llegue su bebé, y reúne en un solo plan la fecha del parto, qué empacar, a quién llamar y los nombres que les gustan.';

  @override
  String get planning_guideBaby_step1 => 'Cuando creas un plan del bebé, añade la fecha del parto si la sabes, y la cuenta regresiva cuenta hasta ella.';

  @override
  String get planning_guideBaby_step2 => 'Marca la bolsa del hospital a medida que la prepares, empezando por lo que necesita la mamá.';

  @override
  String get planning_guideBaby_step3 => 'Añade a tu partera, tu hospital y a cualquier otra persona a quien puedas necesitar llamar en Midwife & hospital.';

  @override
  String get planning_guideBaby_step4 => 'Repasa la lista Nursery a medida que tengas cada cosa lista.';

  @override
  String get planning_guideBaby_step5 => 'Añade nombres a Names we like y pon un corazón a los que te encanten.';

  @override
  String get planning_guideBaby_tip1 => 'Prepara la bolsa del hospital unas semanas antes de la fecha del parto, para que esté lista si su bebé llega antes.';

  @override
  String get planning_guideBaby_tip2 => 'Pon primero el hospital y a la partera, para que tú o tu pareja puedan llamarlos con un toque cuando llegue el día.';

  @override
  String get planning_guideBaby_faq1Q => '¿Puede mi pareja ver los nombres a los que pongo corazón?';

  @override
  String get planning_guideBaby_faq1A => 'No, tus corazones son privados, y un nombre solo aparece como querido cuando los dos le ponen corazón.';

  @override
  String get planning_guideBaby_faq2Q => '¿Y si cambia la fecha del parto?';

  @override
  String get planning_guideBaby_faq2A => 'Toca la fecha del parto y cámbiala, y la cuenta regresiva cambia con ella.';

  @override
  String get planning_guideBaby_faq3Q => '¿Puedo añadir cosas a la bolsa del hospital?';

  @override
  String get planning_guideBaby_faq3A => 'Sí, toca Añadir elemento al final de la lista, y puedes eliminar lo que no necesites.';

  @override
  String get planning_guideBaby_faq4Q => '¿La fecha del parto aparecerá en mi calendario?';

  @override
  String get planning_guideBaby_faq4A => 'Sí, la fecha del parto aparece en la pestaña Calendario.';

  @override
  String get planning_guideFamily_title => 'Familia';

  @override
  String get planning_guideFamily_heading => 'Cómo funciona planear para su familia';

  @override
  String get planning_guideFamily_blocksTitle => 'Los bloques de tu plan familiar';

  @override
  String get planning_guideFamily_note => 'Lleven en un solo lugar las visitas, los pagos y las actividades de los niños, y a quién llamar.';

  @override
  String get planning_guideFamily_about => 'Familia es para llevar juntos la vida familiar, como las citas médicas, las cuotas del colegio y las actividades de los niños, y las personas a las que llaman por ellos.';

  @override
  String get planning_guideFamily_step1 => 'Toca + y ponle un título a tu plan familiar, como Este trimestre.';

  @override
  String get planning_guideFamily_step2 => 'Marca la lista Kids a medida que avances, y añade a ella las cosas propias de cada niño.';

  @override
  String get planning_guideFamily_step3 => 'Fija la próxima cita, como la del médico o el dentista, y aparece en la pestaña Calendario.';

  @override
  String get planning_guideFamily_step4 => 'Añade el colegio, al médico, a la niñera y a cualquier otra persona a quien llames en A quién llamar.';

  @override
  String get planning_guideFamily_tip1 => 'Empiecen un plan familiar nuevo cada trimestre, para que cada uno guarde solo lo que está pasando ahora.';

  @override
  String get planning_guideFamily_tip2 => 'Añade un contacto a un pendiente, como Pagar la cuota del colegio, para tener el colegio a un toque cuando lo necesites.';

  @override
  String get planning_guideFamily_faq1Q => '¿Puede mi pareja añadir cosas también?';

  @override
  String get planning_guideFamily_faq1A => 'Sí, los planes son compartidos, así que tu pareja puede añadir, cambiar o marcar cosas.';

  @override
  String get planning_guideFamily_faq2Q => '¿Cómo llamo a alguien en A quién llamar?';

  @override
  String get planning_guideFamily_faq2A => 'Toca el botón de llamada junto a su nombre, o toca su nombre para escribirle, enviarle un correo o guardarlo en tu teléfono.';

  @override
  String get planning_guideFamily_faq3Q => '¿Puedo tener más de una cita?';

  @override
  String get planning_guideFamily_faq3A => 'Sí, toca Insertar y luego Fecha para añadir otra fecha, y cada una aparece en la pestaña Calendario.';

  @override
  String get planning_guideEveryday_title => 'Día a día';

  @override
  String get planning_guideEveryday_heading => 'Cómo funcionan tus planes del día a día';

  @override
  String get planning_guideEveryday_blocksTitle => 'Los bloques de tu plan del día a día';

  @override
  String get planning_guideEveryday_note => 'Una página en blanco para notas pequeñas y cosas que quieres recordar.';

  @override
  String get planning_guideEveryday_about => 'Día a día empieza como una página en blanco, y puedes usarlo para cualquier cosa que no encaje en otra categoría.';

  @override
  String get planning_guideEveryday_step1 => 'Toca + y ponle un título a tu plan del día a día.';

  @override
  String get planning_guideEveryday_step2 => 'Escribe directamente en la página.';

  @override
  String get planning_guideEveryday_step3 => 'Toca Inicio para añadir encabezados, colores y listas.';

  @override
  String get planning_guideEveryday_step4 => 'Toca Insertar para añadir un bloque, como una lista de verificación o una fecha, y se coloca donde esté tu cursor.';

  @override
  String get planning_guideEveryday_tip1 => 'Empieza solo con palabras, y añade bloques cuando los necesites.';

  @override
  String get planning_guideEveryday_faq1Q => '¿Puedo añadir una lista de verificación más tarde?';

  @override
  String get planning_guideEveryday_faq1A => 'Sí, toca Insertar y luego Lista de verificación, y se coloca donde esté tu cursor.';

  @override
  String get planning_guideEveryday_faq2Q => '¿Puede mi pareja escribir en él también?';

  @override
  String get planning_guideEveryday_faq2A => 'Sí, los planes son compartidos, así que tu pareja puede añadir, cambiar o eliminar cosas en él.';

  @override
  String get planning_guideEveryday_faq3Q => '¿Puedo dejar un plan a un lado sin eliminarlo?';

  @override
  String get planning_guideEveryday_faq3A => 'Sí, toca Dejar a un lado con calma en el menú del plan, y pasa a Hechos y archivados, donde puedes abrirlo y tocar Reabrir para recuperarlo.';

  @override
  String get planning_guideGoals_title => 'Metas';

  @override
  String get planning_guideGoals_heading => 'Cómo funcionan tus metas';

  @override
  String get planning_guideGoals_blocksTitle => 'Los bloques de tu plan de meta';

  @override
  String get planning_guideGoals_note => 'Elige algo por lo que trabajar y síguelo junto con tu pareja.';

  @override
  String get planning_guideGoals_about => 'Metas te ayuda a trabajar por algo con tu pareja, ya sea dinero, un número, una lista de pasos o un hábito.';

  @override
  String get planning_guideGoals_step1 => 'Cuando creas un plan de meta, te piden elegir un tipo, que puede ser Alcanzar un importe, Alcanzar un número, Completar pasos o Crear un hábito.';

  @override
  String get planning_guideGoals_step2 => 'Después eliges una fecha meta, y las metas de dinero y de número también piden un objetivo, mientras que un hábito pregunta cuántas veces por semana.';

  @override
  String get planning_guideGoals_step3 => 'Cada vez que pongas dinero o un número para tu meta, toca Añadir.';

  @override
  String get planning_guideGoals_step4 => 'Marca los elementos de Steps, y una meta de Completar pasos avanza con cada marca.';

  @override
  String get planning_guideGoals_step5 => 'Escribe por qué te importa debajo de Why this matters to us.';

  @override
  String get planning_guideGoals_tip1 => 'Si estás creando un hábito, toca Hecho hoy cada vez que lo hagas.';

  @override
  String get planning_guideGoals_tip2 => 'Mira Progreso con el tiempo para ver cómo ha avanzado tu meta.';

  @override
  String get planning_guideGoals_tip3 => 'Empieza poco a poco, porque un paso pequeño cada semana también cuenta.';

  @override
  String get planning_guideGoals_faq1Q => '¿Qué tipos de meta hay?';

  @override
  String get planning_guideGoals_faq1A => 'Hay cuatro tipos: Alcanzar un importe, Alcanzar un número, Completar pasos y Crear un hábito.';

  @override
  String get planning_guideGoals_faq2Q => '¿Puedo cambiar el tipo más adelante?';

  @override
  String get planning_guideGoals_faq2A => 'Sí, toca Cambiar el tipo en el menú de la meta, pero una vez que hayas añadido algo, una meta de dinero no se puede cambiar por una de número ni por un hábito.';

  @override
  String get planning_guideGoals_faq3Q => '¿Muestra quién añadió qué?';

  @override
  String get planning_guideGoals_faq3A => 'Sí, cada entrada muestra quién la añadió y cuándo, y nada se suma por persona.';

  @override
  String get planning_guideGoals_faq4Q => '¿Qué pasa cuando se alcanza la meta?';

  @override
  String get planning_guideGoals_faq4A => 'Tú y tu pareja ven una pequeña celebración una vez, y luego aparece una tarjeta de Meta alcanzada en la parte superior de su plan de meta.';

  @override
  String get planning_guideGoals_faq5Q => '¿Puedo añadir un check-in semanal?';

  @override
  String get planning_guideGoals_faq5A => 'Sí, activa Check-in semanal en el menú de la meta, y entonces tú y tu pareja pueden añadir cada uno una línea y un sentimiento, pero queda desactivado hasta que lo actives.';

  @override
  String get planning_guideGoals_faq6Q => '¿Puedo deshacer un importe que añadí?';

  @override
  String get planning_guideGoals_faq6A => 'Sí, deslízalo hacia la derecha, y toca Deshacer si cambias de opinión.';

  @override
  String get planning_guideGroceries_title => 'Supermercado';

  @override
  String get planning_guideGroceries_heading => 'Cómo funciona tu lista del supermercado';

  @override
  String get planning_guideGroceries_blocksTitle => 'Los bloques de tu lista del supermercado';

  @override
  String get planning_guideGroceries_note => 'Una lista de compras que compartes con tu pareja.';

  @override
  String get planning_guideGroceries_about => 'Supermercado es una lista de compras que tú y tu pareja comparten.';

  @override
  String get planning_guideGroceries_step1 => 'Cuando creas una lista del supermercado, te piden tu presupuesto para la compra.';

  @override
  String get planning_guideGroceries_step2 => 'Añade lo que necesites, y cada artículo va bajo su pasillo, como Produce o Dairy.';

  @override
  String get planning_guideGroceries_step3 => 'Toca un artículo para añadir cuántos y un precio, y la lista muestra entonces un Total estimado.';

  @override
  String get planning_guideGroceries_step4 => 'Cuando estés en la tienda, toca Estoy en la tienda, y tu pareja recibe un mensaje preguntando qué añadir.';

  @override
  String get planning_guideGroceries_step5 => 'Cuando termines, toca Compras terminadas y escribe cuánto fue.';

  @override
  String get planning_guideGroceries_tip1 => 'Si un artículo está en el pasillo equivocado, tócalo y elige su pasillo, y la lista lo recuerda la próxima vez.';

  @override
  String get planning_guideGroceries_tip2 => 'Si sueles comprar las mismas cosas, abre Comprado antes y toca Añadir de nuevo.';

  @override
  String get planning_guideGroceries_faq1Q => '¿Qué recibe mi pareja cuando estoy en la tienda?';

  @override
  String get planning_guideGroceries_faq1A => 'Recibe un mensaje preguntando si hay algo que añadir, y lo que añada aparece en tu vista de compra, marcado como Nuevo.';

  @override
  String get planning_guideGroceries_faq2Q => '¿Puedo desmarcar algo que marqué por error?';

  @override
  String get planning_guideGroceries_faq2A => 'Sí, en la vista de compra, toca el artículo otra vez.';

  @override
  String get planning_guideGroceries_faq3Q => '¿De dónde salen los pasillos?';

  @override
  String get planning_guideGroceries_faq3A => 'La app elige uno a partir del nombre del artículo, como Produce o Dairy, y todo lo que no reconozca va bajo Other.';

  @override
  String get planning_guideGroceries_faq4Q => '¿Puedo registrar lo que gasté?';

  @override
  String get planning_guideGroceries_faq4A => 'Sí, activa Registrarlo como gasto compartido en Compras terminadas, y va a Casa y facturas si tienen ese plan, y si no, va a los gastos de tu lista del supermercado.';

  @override
  String get planning_guideGroceries_faq5Q => '¿Puedo poner el precio de un artículo por kilo?';

  @override
  String get planning_guideGroceries_faq5A => 'Sí, elige una unidad, como kg o paquete, y el precio pasa a ser por unidad.';

  @override
  String get planning_guideHomeBills_title => 'Casa y facturas';

  @override
  String get planning_guideHomeBills_heading => 'Cómo funciona planear su casa y sus facturas';

  @override
  String get planning_guideHomeBills_blocksTitle => 'Los bloques de tu plan de casa y facturas';

  @override
  String get planning_guideHomeBills_note => 'Lleven la cuenta de las facturas que comparten cada mes.';

  @override
  String get planning_guideHomeBills_about => 'Casa y facturas reúne las facturas de su casa en un solo lugar, para que puedan ver qué vence, qué está pagado y qué queda.';

  @override
  String get planning_guideHomeBills_step1 => 'Cuando creas un plan de casa y facturas, te piden tu presupuesto mensual.';

  @override
  String get planning_guideHomeBills_step2 => 'Bills empieza con Rent, Electricity, Water, Internet y TV, y tocas una factura para añadir su importe.';

  @override
  String get planning_guideHomeBills_step3 => 'Ponle una fecha de vencimiento a cada factura, y aparece en la pestaña Calendario.';

  @override
  String get planning_guideHomeBills_step4 => 'Cuando pagues una factura, deslízala hacia la izquierda para marcarla como pagada.';

  @override
  String get planning_guideHomeBills_step5 => 'Toca Añadir gasto para cualquier otra factura.';

  @override
  String get planning_guideHomeBills_tip1 => 'Ponle una fecha de vencimiento a cada factura, y recibes un recordatorio el día antes de que venza.';

  @override
  String get planning_guideHomeBills_tip2 => 'Toca Dividir gastos en el menú del plan para compartir los costos, y puedes dividir cada línea por igual o por un importe.';

  @override
  String get planning_guideHomeBills_tip3 => 'También puedes dividir una línea por un porcentaje.';

  @override
  String get planning_guideHomeBills_faq1Q => '¿Una factura se repite?';

  @override
  String get planning_guideHomeBills_faq1A => 'Sí, una factura con fecha de vencimiento se repite cada mes aquí, y cuando la pagas, pasa a su siguiente fecha de vencimiento.';

  @override
  String get planning_guideHomeBills_faq2Q => '¿Una factura puede repetirse cada 3 meses o cada año?';

  @override
  String get planning_guideHomeBills_faq2A => 'Sí, abre la factura y elige una opción en Se repite.';

  @override
  String get planning_guideHomeBills_faq3Q => 'Marqué una factura como pagada por error, ¿puedo deshacerlo?';

  @override
  String get planning_guideHomeBills_faq3A => 'Sí, deslízala hacia la izquierda otra vez poco después para marcarla como no pagada.';

  @override
  String get planning_guideHomeBills_faq4Q => '¿Recibiré un recordatorio?';

  @override
  String get planning_guideHomeBills_faq4A => 'Sí, llega por la mañana del día antes de que venza una factura.';

  @override
  String get planning_guideHomeBills_faq5Q => '¿Qué es una recarga?';

  @override
  String get planning_guideHomeBills_faq5A => 'Una recarga es para cosas que pagas por adelantado, como la electricidad o los datos, así que no tiene fecha de vencimiento, y la deslizas hacia la izquierda para recargarla y luego dices cuánto y quién pagó.';

  @override
  String get planning_guideHomeBills_faq6Q => '¿Dónde puedo guardar el número de nuestro casero o de un plomero?';

  @override
  String get planning_guideHomeBills_faq6A => 'Añádelos a Useful numbers en tu plan de casa y facturas, y tú o tu pareja podrán llamarlos o escribirles con un toque.';

  @override
  String get planning_guideNotes_title => 'Notas';

  @override
  String get planning_guideNotes_heading => 'Cómo funcionan tus notas';

  @override
  String get planning_guideNotes_blocksTitle => 'Los bloques de tu nota';

  @override
  String get planning_guideNotes_note => 'Una página en blanco para escribir, con espacio para añadir más cuando lo necesites.';

  @override
  String get planning_guideNotes_about => 'Notas es una página en blanco que comparten, donde escriben lo que quieran y añaden bloques cuando los necesitan.';

  @override
  String get planning_guideNotes_step1 => 'Toca + para empezar una nota nueva.';

  @override
  String get planning_guideNotes_step2 => 'Escribe directamente en la página.';

  @override
  String get planning_guideNotes_step3 => 'Toca Inicio para añadir encabezados, colores y listas.';

  @override
  String get planning_guideNotes_step4 => 'Toca Insertar para añadir una lista de verificación, una tabla, una fecha o más, y se coloca donde esté tu cursor.';

  @override
  String get planning_guideNotes_tip1 => 'Añade bloques solo cuando los necesites, porque una página en blanco está bien.';

  @override
  String get planning_guideNotes_tip2 => 'Tu pareja también puede añadir cosas a tus notas.';

  @override
  String get planning_guideNotes_faq1Q => '¿Puede mi pareja cambiar mi nota?';

  @override
  String get planning_guideNotes_faq1A => 'Sí, las notas son compartidas, así que tu pareja puede añadir, cambiar o eliminar cosas en ella.';

  @override
  String get planning_guideNotes_faq2Q => '¿Puedo añadir una lista de verificación o una foto?';

  @override
  String get planning_guideNotes_faq2A => 'Sí, toca Insertar y luego Lista de verificación o Fotos.';

  @override
  String get planning_guideNotes_faq3Q => '¿Cuántas fotos admite un bloque de Fotos?';

  @override
  String get planning_guideNotes_faq3A => 'Admite hasta 10.';

  @override
  String get planning_guideNotes_faq4Q => 'Eliminé una nota por error, ¿puedo recuperarla?';

  @override
  String get planning_guideNotes_faq4A => 'Sí, toca Deshacer justo después de deslizarla para quitarla.';

  @override
  String get planning_guideTodos_title => 'Pendientes';

  @override
  String get planning_guideTodos_heading => 'Cómo funcionan tus pendientes';

  @override
  String get planning_guideTodos_blocksTitle => 'Los bloques de tu lista de pendientes';

  @override
  String get planning_guideTodos_note => 'Una lista corta de cosas por hacer esta semana.';

  @override
  String get planning_guideTodos_about => 'Pendientes es una lista corta de cosas por hacer, y sus elementos también aparecen en la lista de Pendientes de la página Planes.';

  @override
  String get planning_guideTodos_step1 => 'Cuando creas una lista de pendientes, empieza con de 3 a 5 pendientes elegidos a partir de tus respuestas de Sobre nosotros.';

  @override
  String get planning_guideTodos_step2 => 'Toca un elemento para darle una fecha de vencimiento o decir quién se encarga.';

  @override
  String get planning_guideTodos_step3 => 'También puedes darle un recordatorio o una repetición.';

  @override
  String get planning_guideTodos_step4 => 'Marca un elemento cuando esté hecho, y deslízalo hacia la derecha para quitarlo.';

  @override
  String get planning_guideTodos_step5 => 'En la página Planes, toca Ver todo en Pendientes para ver todos los pendientes.';

  @override
  String get planning_guideTodos_tip1 => 'Di quién se encarga de un elemento, y entonces solo esa persona recibe su recordatorio.';

  @override
  String get planning_guideTodos_tip2 => 'Quita los pendientes iniciales que no te encajen deslizándolos hacia la derecha.';

  @override
  String get planning_guideTodos_faq1Q => '¿Dónde veo todos mis pendientes?';

  @override
  String get planning_guideTodos_faq1A => 'En la página Planes, toca Ver todo en Pendientes, que lista los elementos abiertos que tienen fecha de vencimiento o alguien encargado, y las facturas con fecha de vencimiento también aparecen allí.';

  @override
  String get planning_guideTodos_faq2Q => '¿Un elemento de mi lista de pendientes necesita una fecha para aparecer allí?';

  @override
  String get planning_guideTodos_faq2A => 'No, todo elemento abierto de una lista de pendientes aparece en la lista.';

  @override
  String get planning_guideTodos_faq3Q => '¿Cuándo llegan los recordatorios?';

  @override
  String get planning_guideTodos_faq3A => 'Llegan por la mañana del día en que vence un pendiente, y la persona encargada recibe uno, pero si nadie se encarga, ustedes dos reciben uno cada uno.';

  @override
  String get planning_guideTodos_faq4Q => '¿Me lo recordarán otra vez si está vencido?';

  @override
  String get planning_guideTodos_faq4A => 'Una vez: un pendiente vencido recibe un recordatorio más en el plazo de una semana, y después no se vuelve a recordar.';

  @override
  String get planning_guideTodos_faq5Q => '¿Qué pasa si nadie ha tomado un elemento?';

  @override
  String get planning_guideTodos_faq5A => 'Si vence en menos de una semana, aparece en Te necesitan en la pestaña Calendario.';

  @override
  String get planning_guideTodos_faq6Q => '¿Puedo desactivar los recordatorios?';

  @override
  String get planning_guideTodos_faq6A => 'Sí, ve a Ajustes, luego a Notificaciones, y desactiva Recordatorios de pendientes.';

  @override
  String get planning_guideTrips_title => 'Viajes';

  @override
  String get planning_guideTrips_heading => 'Cómo funciona planear un viaje';

  @override
  String get planning_guideTrips_blocksTitle => 'Los bloques de tu plan de viaje';

  @override
  String get planning_guideTrips_note => 'Planeen un viaje con sus fechas, lugares, costos y qué empacar.';

  @override
  String get planning_guideTrips_about => 'Viajes reúne todo lo de un viaje en un solo plan, incluidas las fechas, los lugares, los costos y la lista de equipaje.';

  @override
  String get planning_guideTrips_step1 => 'Cuando creas un plan de viaje, te preguntan si sabes tus fechas, y también puedes decir a dónde van.';

  @override
  String get planning_guideTrips_step2 => 'Una vez que hayas creado tu plan de viaje, añade fotos a Cover para que aparezcan arriba.';

  @override
  String get planning_guideTrips_step3 => 'Si aún no tienes fechas, toca Proponer fechas en Pick dates, y luego toca Me funciona en las que puedas.';

  @override
  String get planning_guideTrips_step4 => 'Añade lo que cuesta el viaje a Gastos, que empieza con Flights y Stay.';

  @override
  String get planning_guideTrips_step5 => 'Planea cada día en Itinerary, y marca la Packing list antes de ir.';

  @override
  String get planning_guideTrips_tip1 => 'Una vez que tu viaje tiene sus fechas, Itinerary muestra cada día del viaje.';

  @override
  String get planning_guideTrips_tip2 => 'Toca Añadir a este día para añadir un plan a ese día.';

  @override
  String get planning_guideTrips_tip3 => 'Añade tu hotel, tu conductor o tu guía a Trip contacts, para que tú o tu pareja puedan llamarlos o escribirles desde su plan de viaje con un toque.';

  @override
  String get planning_guideTrips_faq1Q => '¿Qué pasa si aún no sé las fechas?';

  @override
  String get planning_guideTrips_faq1A => 'Toca Aún no, y tu plan de viaje conserva Pick dates para que puedas elegir las fechas más tarde.';

  @override
  String get planning_guideTrips_faq2Q => '¿Por qué no hay Pick dates?';

  @override
  String get planning_guideTrips_faq2A => 'Pusiste tus fechas al crear tu plan de viaje, así que están en Dates y no hay nada que elegir.';

  @override
  String get planning_guideTrips_faq3Q => '¿Puede mi pareja elegir fechas también?';

  @override
  String get planning_guideTrips_faq3A => 'Sí, cada uno toca Me funciona en las fechas que puede, y cuando los dos eligen la misma, toca Confirmarlo y se convierte en la fecha de su plan de viaje.';

  @override
  String get planning_guideTrips_faq4Q => '¿El itinerario agrupa las cosas por día?';

  @override
  String get planning_guideTrips_faq4A => 'Sí, las filas se colocan bajo su día y las filas sin día quedan al final, y una vez que tu viaje tiene sus fechas, también aparecen los días vacíos, en viajes de hasta 31 días.';

  @override
  String get planning_guideTrips_faq5Q => '¿Mi viaje aparece en el calendario y en el mapa?';

  @override
  String get planning_guideTrips_faq5A => 'Sí, las fechas del viaje aparecen en la pestaña Calendario, y un viaje con un Destination aparece como un marcador en la pestaña Mapa.';

  @override
  String get planning_guideTrips_faq6Q => '¿Mis fotos conservan su ubicación?';

  @override
  String get planning_guideTrips_faq6A => 'No, los datos de ubicación se quitan antes de guardar las fotos.';

  @override
  String get planning_guideWishlist_title => 'Lista de deseos';

  @override
  String get planning_guideWishlist_heading => 'Cómo funciona tu lista de deseos';

  @override
  String get planning_guideWishlist_blocksTitle => 'Los bloques de tu lista de deseos';

  @override
  String get planning_guideWishlist_note => 'Comparte lo que te encantaría, para que elegir regalos sea fácil.';

  @override
  String get planning_guideWishlist_about => 'Lista de deseos es un lugar para las cosas que te encantaría tener y para ideas de regalo para tu pareja.';

  @override
  String get planning_guideWishlist_step1 => 'Cuando creas una lista de deseos, te piden tu presupuesto para regalos.';

  @override
  String get planning_guideWishlist_step2 => 'Toca Añadir un deseo y ponle un nombre, y añade un enlace, un precio o notas si quieres.';

  @override
  String get planning_guideWishlist_step3 => 'Cuando pienses comprar uno de los deseos de tu pareja, toca Yo lo compro, y tu pareja no lo verá.';

  @override
  String get planning_guideWishlist_step4 => 'Guarda ideas de regalo para tu pareja con Añadir una idea, que solo tú puedes ver.';

  @override
  String get planning_guideWishlist_step5 => 'Si compraste uno de tus propios deseos, toca Ya lo conseguí.';

  @override
  String get planning_guideWishlist_tip1 => 'Añade un enlace a un deseo, y puede mostrar una imagen del artículo.';

  @override
  String get planning_guideWishlist_tip2 => 'Activa Más deseado en los deseos que más quieres, y muestran una estrella.';

  @override
  String get planning_guideWishlist_faq1Q => '¿Sabrá mi pareja que le voy a comprar un regalo?';

  @override
  String get planning_guideWishlist_faq1A => 'No, tu pareja no ve que alguien lo vaya a comprar.';

  @override
  String get planning_guideWishlist_faq2Q => '¿Cómo se entera mi pareja de que lo regalé?';

  @override
  String get planning_guideWishlist_faq2A => 'Abre el menú del deseo y toca Marcar como regalado, y tu pareja lo verá como Recibido.';

  @override
  String get planning_guideWishlist_faq3Q => '¿Qué pasa si mi pareja quita un deseo que yo iba a comprar?';

  @override
  String get planning_guideWishlist_faq3A => 'Pasa a tus Ideas, y también ves una nota breve al respecto.';

  @override
  String get planning_guideWishlist_faq4Q => '¿Puede mi pareja ver mis Ideas?';

  @override
  String get planning_guideWishlist_faq4A => 'No, solo tú puedes verlas.';

  @override
  String get planning_guideWishlist_faq5Q => 'Compré uno de mis propios deseos, ¿qué hago?';

  @override
  String get planning_guideWishlist_faq5A => 'Toca Ya lo conseguí, y pasa al final, marcado como Conseguido, para que tu pareja vea que lo conseguiste y nadie lo compre dos veces, y si cambias de opinión, toca Aún no en el menú del deseo.';

  @override
  String get planning_guideWishlist_faq6Q => '¿Qué es Nuestros — por clasificar?';

  @override
  String get planning_guideWishlist_faq6A => 'Allí quedan los deseos que todavía no son de nadie, y puedes mover cada uno a Mis deseos o a los deseos de tu pareja.';

  @override
  String planning_progressStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos',
      one: '$count paso',
    );
    return '$_temp0';
  }

  @override
  String get planning_progressPaceFirstStepLead => 'Marca un primer paso';

  @override
  String get planning_progressPaceFirstAmountLead => 'Añade un primer importe';

  @override
  String get planning_progressPaceFirstRest => 'para ver tu ritmo';

  @override
  String get planning_progressPaceOverdueLead => 'La fecha ya pasó';

  @override
  String get planning_progressPaceOverdueRest => 'elige una nueva cuando estés listo';

  @override
  String get planning_progressPaceTodayLead => 'La fecha es hoy';

  @override
  String planning_progressPaceTodayRest(String amount) {
    return 'faltan $amount';
  }

  @override
  String get planning_progressPaceOnTrackLead => 'Vas bien';

  @override
  String planning_progressPaceOnTrackRest(String date) {
    return 'para el $date';
  }

  @override
  String get planning_progressPaceAheadLead => 'Por delante del ritmo';

  @override
  String planning_progressPaceAheadRest(String date) {
    return 'listo para el $date a este ritmo';
  }

  @override
  String get planning_progressPaceBehindLead => 'Un poco atrasado';

  @override
  String planning_progressPaceBehindDayRest(String amount) {
    return 'unos $amount al día te llevarían allí';
  }

  @override
  String planning_progressPaceBehindWeekRest(String amount) {
    return 'unos $amount a la semana te llevarían allí';
  }

  @override
  String get planning_progressKindMoneyTitle => 'Alcanzar un importe';

  @override
  String get planning_progressKindMoneySubtitle => 'Suma dinero hacia una meta';

  @override
  String get planning_progressKindCountTitle => 'Alcanzar un número';

  @override
  String get planning_progressKindCountSubtitle => 'Entrenamientos, libros, lo que quieras contar';

  @override
  String get planning_progressKindChecklistTitle => 'Completar pasos';

  @override
  String get planning_progressKindChecklistSubtitle => 'Se llena a medida que se marca la lista de verificación de este plan';

  @override
  String get planning_progressKindHabitTitle => 'Crear un hábito';

  @override
  String get planning_progressKindHabitSubtitle => 'Unas cuantas veces por semana, de nuevo cada lunes';

  @override
  String get planning_progressKindPickerTitle => '¿Qué tipo de meta?';

  @override
  String get planning_progressTimesAWeek => 'Veces por semana';

  @override
  String get planning_progressPartnerChangedProgress => 'Tu pareja acaba de cambiar el progreso. Se muestra el suyo.';

  @override
  String get planning_progressPartnerChangedTarget => 'Tu pareja acaba de cambiar la meta. Se muestra la suya.';

  @override
  String get planning_progressKindCantHold => 'Ese tipo no admite lo que ya se ha añadido.';

  @override
  String get planning_progressWhoYou => 'Tú';

  @override
  String get planning_progressWhoSomeone => 'Alguien';

  @override
  String get planning_progressToday => 'Hoy';

  @override
  String get planning_progressYesterday => 'Ayer';

  @override
  String get planning_progressAddTitle => 'Añadir a la meta';

  @override
  String get planning_progressAmount => 'Importe';

  @override
  String get planning_progressAdd => 'Añadir';

  @override
  String get planning_progressDeductTitle => 'Descontar de la meta';

  @override
  String get planning_progressDeduct => 'Descontar';

  @override
  String get planning_progressDeductNoteHint => 'Para qué fue';

  @override
  String get planning_progressNoteHintDefault => 'Dinero de cumpleaños';

  @override
  String get planning_progressNoteLabel => 'Nota (opcional)';

  @override
  String planning_progressInGoal(String amount) {
    return '$amount en esta meta';
  }

  @override
  String get planning_progressChangeTargetTitle => 'Cambiar la meta';

  @override
  String get planning_progressSetTargetTitle => 'Fijar la meta';

  @override
  String get planning_progressTargetLabel => 'Meta';

  @override
  String get planning_progressTrackTitle => 'Seguir';

  @override
  String get planning_progressChecklistDefault => 'Lista de verificación';

  @override
  String get planning_progressNoStepsYet => 'Aún no hay pasos';

  @override
  String get planning_progressRemoved => 'Quitado';

  @override
  String get planning_progressCountedAlready => 'Ya contado para ese día';

  @override
  String planning_progressCountedAlreadyBy(String name) {
    return '$name ya contó ese día';
  }

  @override
  String get planning_progressWhichDay => '¿Qué día?';

  @override
  String get planning_progressAlreadyCounted => 'Ya contado';

  @override
  String planning_progressThisWeek(int count) {
    return '$count esta semana';
  }

  @override
  String planning_progressThisWeekOf(int count, int per) {
    return '$count de $per esta semana';
  }

  @override
  String get planning_progressThisWeekSuffix => 'esta semana';

  @override
  String planning_progressThisWeekOfSuffix(int per) {
    return 'de $per esta semana';
  }

  @override
  String get planning_progressWeekDone => 'Con esto, esta semana está completa';

  @override
  String get planning_progressCountedToday => 'Contado hoy';

  @override
  String get planning_progressDidItToday => 'Hecho hoy';

  @override
  String get planning_progressAnotherDay => 'Otro día';

  @override
  String get planning_progressLatest60 => 'Se muestran los últimos 60';

  @override
  String get planning_progressRowCounted => 'Contado';

  @override
  String get planning_progressRowDeducted => 'Descontado';

  @override
  String get planning_progressRowAdded => 'Añadido';

  @override
  String planning_progressSemCounted(String who, String when) {
    return 'Contado, añadido por $who, $when';
  }

  @override
  String planning_progressSemDeducted(String amount, String who, String when) {
    return '$amount descontado por $who, $when';
  }

  @override
  String planning_progressSemAdded(String amount, String who, String when) {
    return '$amount, añadido por $who, $when';
  }

  @override
  String get planning_progressAddStepsPrompt => 'Añade pasos a una lista de verificación de este plan';

  @override
  String planning_progressStepsDone(int done, int total) {
    return '$done de $total hechos';
  }

  @override
  String planning_progressSoFar(String amount) {
    return '$amount hasta ahora';
  }

  @override
  String get planning_progressSoFarSuffix => 'hasta ahora';

  @override
  String planning_progressAmountOf(String current, String target) {
    return '$current de $target';
  }

  @override
  String planning_progressSemSummary(String summary, int percent) {
    return '$summary, $percent por ciento';
  }

  @override
  String get planning_progressDefaultTitle => 'Progreso';

  @override
  String get planning_progressReached => 'Alcanzada 🎉';

  @override
  String planning_progressFollowsTitle(String name) {
    return 'Sigue tu lista de verificación $name';
  }

  @override
  String planning_progressFollowsBody(String name) {
    return 'Cada elemento que marques en $name cuenta como un paso hacia esta meta.';
  }

  @override
  String planning_progressFollowsBodyChoose(String name) {
    return 'Cada elemento que marques en $name cuenta como un paso hacia esta meta. Toca para seguir otra lista de verificación.';
  }

  @override
  String planning_progressFollowsSem(String title, String body) {
    return '$title. $body';
  }

  @override
  String get planning_progressSetTarget => 'Fijar meta';

  @override
  String get planning_progressChangeTarget => 'Cambiar meta';

  @override
  String planning_progressDaySemCounted(String weekday) {
    return '$weekday, contado';
  }

  @override
  String planning_progressDaySemNotYet(String weekday) {
    return '$weekday, aún no';
  }

  @override
  String get planning_progressOverTime => 'Progreso con el tiempo';

  @override
  String get planning_progressCheckinTitle => '¿Cómo va?';

  @override
  String get planning_progressCheckinBody => 'Añade una línea para esta semana';

  @override
  String get planning_progressCheckinNotThisWeek => 'Esta semana no';

  @override
  String get planning_progressStoryTitle => 'Cómo ha ido';

  @override
  String planning_progressWeekOf(String date) {
    return 'Semana del $date';
  }

  @override
  String get planning_progressShowAll => 'Mostrar todo';

  @override
  String get planning_guideSectionAbout => 'Para qué sirve';

  @override
  String get planning_guideSectionSteps => 'Cómo usarlo';

  @override
  String get planning_guideSectionTips => 'Consejos';

  @override
  String planning_contactShareSent(String name, String chatName) {
    return 'Se envió $name a $chatName.';
  }

  @override
  String get planning_contactShareContactFailed => 'Su chat no está disponible en este momento, así que el contacto no se envió.';

  @override
  String get planning_contactSharePlanFailed => 'Su chat no está disponible en este momento, así que el plan no se envió.';

  @override
  String get planning_contactShareSendInChat => 'Enviar en el chat';

  @override
  String get planning_uiItemChanged => 'Tu pareja acaba de cambiar este elemento. Se muestra el suyo.';

  @override
  String get planning_uiSummaryStart => 'Empiecen a planear juntos';

  @override
  String planning_uiSummaryOverdue(String title) {
    return '$title vencía';
  }

  @override
  String planning_uiSummaryOverdueOn(String title, String date) {
    return '$title vencía el $date';
  }

  @override
  String get planning_uiPickDate => 'Elegir una fecha';

  @override
  String get planning_uiCouldNotLoad => 'No se pudo cargar esto';

  @override
  String get planning_uiClosed => 'Planes está cerrado';

  @override
  String get planning_uiNewFromPartner => 'Novedad de tu pareja';

  @override
  String get planning_uiUrlHint => 'Escribe una dirección web, como airbnb.com/rooms/1';

  @override
  String get planning_uiMemberPartner => 'Pareja';

  @override
  String get planning_uiMemberSomeone => 'Alguien';

  @override
  String get planning_uiUnavailable => 'Planes no disponible.';

  @override
  String planning_tableRowTitle(int n) {
    return 'Fila $n';
  }

  @override
  String get planning_tablePartnerChangedRow => 'Tu pareja acaba de cambiar esta fila. Se muestra la suya.';

  @override
  String get planning_tableRowRemoved => 'Fila eliminada';

  @override
  String get planning_tableUndo => 'Deshacer';

  @override
  String get planning_tableAddContactTitle => 'Añadir un contacto';

  @override
  String get planning_tableAddContactSave => 'Añadir';

  @override
  String get planning_tableEditContact => 'Editar contacto';

  @override
  String get planning_tableRemoveContactFromRow => 'Quitar de esta fila';

  @override
  String planning_tableContactRemovedSnack(String name) {
    return 'Se quitó a $name de esta fila';
  }

  @override
  String planning_tableAddContactTooltip(String column) {
    return 'Añadir un contacto a $column';
  }

  @override
  String get planning_tableYes => 'Sí';

  @override
  String get planning_tableNo => 'No';

  @override
  String get planning_tableAddToDay => 'Añadir a este día';

  @override
  String get planning_tableTotal => 'Total';

  @override
  String planning_tableFilterChipSemantics(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas',
      one: '1 fila',
    );
    return '$label, $_temp0, filtro';
  }

  @override
  String get planning_tableDefaultTitle => 'Tabla';

  @override
  String get planning_tableEditColumnsTooltip => 'Editar columnas';

  @override
  String get planning_tableSearchRows => 'Buscar filas';

  @override
  String get planning_tableNoRowsMatch => 'Ninguna fila coincide';

  @override
  String planning_tableShowMore(int shown, int total) {
    return 'Mostrar $shown más de $total';
  }

  @override
  String get planning_tableTotalsForAllRows => 'Los totales son de todas las filas';

  @override
  String planning_tableTotalOfAll(String amount) {
    return 'Total de todo: $amount';
  }

  @override
  String get planning_tableAddRow => 'Añadir fila';

  @override
  String get planning_tableEnterNumber => 'Escribe un número';

  @override
  String get planning_tableEnterAmount => 'Escribe un importe como 500';

  @override
  String get planning_tableNoAnswer => 'Sin respuesta';

  @override
  String get planning_tableNoDate => 'Sin fecha';

  @override
  String planning_tableClearField(String column) {
    return 'Borrar $column';
  }

  @override
  String get planning_tableMe => 'Yo';

  @override
  String get planning_tablePartner => 'Pareja';

  @override
  String planning_tableRemovedOption(String option) {
    return '$option (eliminada)';
  }

  @override
  String planning_tableColumnN(int n) {
    return 'Columna $n';
  }

  @override
  String get planning_tableGroupByDay => 'Agrupar por día';

  @override
  String planning_tableOptionN(int n) {
    return 'Opción $n';
  }

  @override
  String get planning_tableOptionInUse => 'En uso';

  @override
  String get planning_tableRemoveOption => 'Quitar opción';

  @override
  String get planning_tableAddOption => 'Añadir opción';

  @override
  String get planning_tableTypeText => 'Texto';

  @override
  String get planning_tableTypeNumber => 'Número';

  @override
  String get planning_tableTypeMoney => 'Dinero';

  @override
  String get planning_tableTypeDate => 'Fecha';

  @override
  String get planning_tableTypeYesNo => 'Sí / no';

  @override
  String get planning_tableTypePerson => 'Persona';

  @override
  String get planning_tableTypeChoice => 'Elección';

  @override
  String get planning_tableTypeContact => 'Contacto';

  @override
  String get planning_tableOptionsNameEvery => 'Pon nombre a cada opción en uso';

  @override
  String get planning_tableOptionsAddOne => 'Añade al menos una opción';

  @override
  String get planning_tableOptionsDiffer => 'Las opciones deben ser distintas';

  @override
  String get planning_tableNameColumn => 'Ponle nombre a esta columna';

  @override
  String get planning_tableRemoveColumn => 'Quitar columna';

  @override
  String planning_tableMaxContactColumns(int max) {
    return 'Una tabla puede tener hasta $max columnas de Contacto.';
  }

  @override
  String get planning_tableAddColumn => 'Añadir columna';

  @override
  String get planning_infoMemoriesNote => 'Guarden aquí los momentos de esta cita: las fotos y los videos que tomaron juntos. ¿Ya los compartieron en línea? Solo añadan el enlace. Podrán encontrar esta cita de nuevo en su calendario y en el mapa.';

  @override
  String get planning_infoIdeaLinkNote => '¿Vieron una cita así en línea? Añadan el enlace a la publicación, el video o la foto que les dio la idea, para que los dos puedan volver a verla mientras planean.';

  @override
  String get planning_notesReadMore => 'Leer más';

  @override
  String planning_notesReadMoreSemantics(String title) {
    return 'Leer más: $title';
  }

  @override
  String get planning_metaHandBackTitle => 'Devolverlo';

  @override
  String get planning_metaHandBackLabel => 'Una nota (opcional)';

  @override
  String get planning_metaHandBackHint => 'Ocupado esta semana';

  @override
  String planning_metaDue(String date) {
    return 'Vence el $date';
  }

  @override
  String planning_metaRepeatsTurnsSemantics(String turn) {
    return 'Se repite, por turnos, $turn';
  }

  @override
  String get planning_metaRepeats => 'Se repite';

  @override
  String get planning_metaHasNotes => 'Tiene notas';

  @override
  String planning_metaContactSemantics(String name) {
    return 'Contacto: $name';
  }

  @override
  String planning_metaStepsDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total pasos hechos',
      one: '$done de $total paso hecho',
    );
    return '$_temp0';
  }

  @override
  String planning_metaTickedThis(String name) {
    return 'Marcado por: $name';
  }

  @override
  String planning_metaSentHeart(String name) {
    return '$name envió un corazón';
  }

  @override
  String planning_metaAsked(String name) {
    return 'Pedido a $name';
  }

  @override
  String planning_metaHandedBack(String name) {
    return '$name lo devolvió';
  }

  @override
  String planning_metaHandedBackNote(String name, String note) {
    return '$name lo devolvió: $note';
  }

  @override
  String planning_metaAskedYou(String name) {
    return '$name te lo pidió';
  }

  @override
  String get planning_metaHandBack => 'Devolver';

  @override
  String get planning_metaHeartSent => 'Corazón enviado';

  @override
  String get planning_metaSendHeart => 'Enviar un corazón';

  @override
  String get planning_recentPinned => 'Fijados';

  @override
  String get planning_recentTitle => 'Recientes';

  @override
  String get planning_recentSeeAll => 'Ver todo';

  @override
  String get planning_searchHint => 'Busca en tus planes';

  @override
  String get planning_searchPromptTitle => 'Busca en su diario en pareja';

  @override
  String get planning_searchPromptSubtitle => 'Encuentra palabras en sus planes: títulos, notas y elementos de listas. Necesita conexión.';

  @override
  String get planning_searchFailedSubtitle => 'Sus planes siguen aquí cuando borres la búsqueda.';

  @override
  String get planning_snoozeTitle => 'Recuérdamelo de nuevo';

  @override
  String get planning_snoozeNotNow => 'Ahora no';

  @override
  String get planning_snoozeInHour => 'En 1 hora';

  @override
  String get planning_snoozeTomorrow => 'Mañana por la mañana';

  @override
  String planning_spendSemantics(String currency) {
    return 'Desglose de gastos en $currency';
  }

  @override
  String get planning_spendPaid => 'Pagado';

  @override
  String get planning_spendUnpaid => 'Aún sin pagar';

  @override
  String get planning_spendCounted => 'Contado';

  @override
  String get planning_spendLeft => 'Queda del presupuesto';

  @override
  String get planning_guideAboutSubtitle => 'Para qué sirve';

  @override
  String get planning_guideStepsTitle => 'Cómo usarlo';

  @override
  String planning_guideBlocksTitle(String thing) {
    return 'Los bloques de tu $thing';
  }

  @override
  String get planning_guideTipsTitle => 'Consejos';

  @override
  String get planning_skeletonLoadingPlans => 'Cargando planes';

  @override
  String get planning_coverRename => 'Renombrar';

  @override
  String get planning_coverRenameLabel => 'Título';

  @override
  String get planning_coverChangeKindHint => 'Cambiar el tipo de evento';

  @override
  String get planning_coverKindPrompt => '¿Qué tipo de evento?';

  @override
  String get planning_entryPin => 'Fijar';

  @override
  String get planning_entryUnpin => 'Desfijar';

  @override
  String get planning_entryDelete => 'Eliminar';

  @override
  String get planning_entrySendInChat => 'Enviar en el chat';

  @override
  String planning_entryDeleted(String title) {
    return 'Se eliminó $title';
  }

  @override
  String get planning_entryUndo => 'Deshacer';

  @override
  String get planning_ribbonHighlightNone => 'Sin resaltado';

  @override
  String get planning_ribbonTextColourDefault => 'Color de texto predeterminado';

  @override
  String planning_ribbonHighlightToken(String color) {
    return 'Resaltar en $color';
  }

  @override
  String planning_ribbonTextToken(String color) {
    return 'Texto $color';
  }

  @override
  String get planning_ribbonColorYellow => 'amarillo';

  @override
  String get planning_ribbonColorGreen => 'verde';

  @override
  String get planning_ribbonColorBlue => 'azul';

  @override
  String get planning_ribbonColorPink => 'rosa';

  @override
  String get planning_ribbonColorPurple => 'morado';

  @override
  String get planning_ribbonParagraphStyle => 'Estilo de párrafo';

  @override
  String get planning_ribbonNormalText => 'Texto normal';

  @override
  String planning_ribbonHeadingLevel(int level) {
    return 'Encabezado $level';
  }

  @override
  String get planning_ribbonHeadingsOwnSize => 'Los encabezados tienen su propio tamaño. Elige Texto normal en Encabezado para cambiar su tamaño.';

  @override
  String get planning_ribbonTextSize => 'Tamaño del texto';

  @override
  String get planning_ribbonSizeSmall => 'Pequeño';

  @override
  String get planning_ribbonSizeNormal => 'Normal';

  @override
  String get planning_ribbonSizeLarge => 'Grande';

  @override
  String get planning_ribbonSizeHuge => 'Enorme';

  @override
  String get planning_ribbonTapIntoText => 'Toca el texto para darle formato';

  @override
  String get planning_ribbonHeading => 'Encabezado';

  @override
  String get planning_ribbonHighlight => 'Resaltado';

  @override
  String get planning_ribbonTextColour => 'Color del texto';

  @override
  String get planning_ribbonHome => 'Inicio';

  @override
  String get planning_ribbonInsert => 'Insertar';

  @override
  String get planning_billAmountError => 'Escribe un importe como 250';

  @override
  String get planning_billAmountLabel => 'Importe';

  @override
  String get planning_billAmountPaidBy => 'Pagado por';

  @override
  String get planning_billSpendYou => 'Tú';

  @override
  String get planning_billSpendMonth => 'Mes';

  @override
  String get planning_billSpendQuarter => 'Trimestre';

  @override
  String get planning_billSpendYear => 'Año';

  @override
  String get planning_billSpendPrevious => 'Anterior';

  @override
  String get planning_billSpendNext => 'Siguiente';

  @override
  String get planning_billSpendLoadError => 'No se pudo cargar lo gastado.';

  @override
  String get planning_billSpendLoading => 'Cargando lo gastado';

  @override
  String get planning_billSpendEmpty => 'No se pagó nada en este período.';

  @override
  String get planning_billSpendTotal => 'Total';

  @override
  String get planning_toolTrayText => 'Texto';

  @override
  String get planning_toolTrayChecklist => 'Lista de verificación';

  @override
  String get planning_toolTrayDate => 'Fecha';

  @override
  String get planning_toolTrayTable => 'Tabla';

  @override
  String get planning_toolTrayPhotos => 'Fotos';

  @override
  String get planning_toolTrayLink => 'Enlace';

  @override
  String get planning_toolTrayPlace => 'Lugar';

  @override
  String get planning_toolTrayExpenses => 'Gastos';

  @override
  String get planning_toolTrayBudget => 'Presupuesto';

  @override
  String get planning_toolTrayDatePoll => 'Encuesta de fechas';

  @override
  String get planning_toolTrayCountdown => 'Cuenta regresiva';

  @override
  String get planning_toolTrayProgress => 'Progreso';

  @override
  String get planning_toolTrayDualClock => 'Reloj doble';

  @override
  String get planning_toolTrayContacts => 'Contactos';

  @override
  String get planning_toolTrayWishlist => 'Lista de deseos';

  @override
  String get planning_toolTrayPickList => 'Corazón en privado';

  @override
  String get planning_toolTrayBlock => 'Bloque';

  @override
  String get planning_conflictTitle => 'Tu pareja acaba de cambiar esto';

  @override
  String get planning_conflictTheirVersion => 'Su versión:';

  @override
  String get planning_conflictYourVersion => 'Tu versión:';

  @override
  String get planning_conflictEmpty => '(vacío)';

  @override
  String get planning_conflictKeepMine => 'Conservar la mía';

  @override
  String get planning_conflictUseTheirs => 'Usar la suya';

  @override
  String get planning_conflictCopyMine => 'Copiar la mía y usar la suya';

  @override
  String get planning_dateBlockChanged => 'Tu pareja acaba de cambiar esta fecha. Se muestra la suya.';

  @override
  String get planning_dateBlockSingle => 'Una sola fecha';

  @override
  String get planning_dateBlockRange => 'Una fecha de inicio y una de fin';

  @override
  String get planning_dateBlockRemove => 'Quitar la fecha';

  @override
  String get planning_dateBlockEditHint => 'Cambiar o quitar la fecha';

  @override
  String get planning_dateBlockPick => 'Elegir una fecha';

  @override
  String get planning_datePollSuggest => 'Proponer fechas';

  @override
  String get planning_datePollRemoved => 'Fechas eliminadas';

  @override
  String get planning_datePollEmpty => 'Propongan algunas fechas y voten cuál les funciona.';

  @override
  String planning_datePollWorksFor(String name) {
    return 'Le funciona a $name';
  }

  @override
  String get planning_datePollWorksForMe => 'Me funciona';

  @override
  String get planning_dualClockWaiting => 'La hora de tu pareja aparece aquí cuando comparta su ubicación.';

  @override
  String get planning_dualClockYou => 'Tú';

  @override
  String get planning_dualClockThem => 'Tu pareja';

  @override
  String get planning_doneShoppingTitle => 'Compras terminadas';

  @override
  String get planning_doneShoppingTotalLabel => 'Cuánto fue';

  @override
  String get planning_doneShoppingTotalError => 'Escribe el total';

  @override
  String get planning_doneShoppingLog => 'Registrarlo como gasto compartido';

  @override
  String get planning_doneShoppingGoesUnknown => 'Va a Casa y facturas si lo tienen, o a los gastos de este plan';

  @override
  String planning_doneShoppingGoesBills(String title) {
    return 'Va a $title en Casa y facturas';
  }

  @override
  String get planning_doneShoppingGoesPlan => 'Va a los gastos de este plan';

  @override
  String get planning_goalFeelingGreat => 'Genial 😄';

  @override
  String get planning_goalFeelingGood => 'Bien 🙂';

  @override
  String get planning_goalFeelingOkay => 'Regular 😐';

  @override
  String get planning_goalFeelingHard => 'Difícil 😕';

  @override
  String get planning_goalCheckinTitle => '¿Cómo va?';

  @override
  String get planning_goalCheckinLabel => 'Esta semana';

  @override
  String get planning_goalCheckinHint => 'Una línea sobre esta semana';

  @override
  String get planning_goalCheckinDelete => 'Eliminar';

  @override
  String planning_goalReachedWinTitle(String title) {
    return 'Alcanzamos: $title';
  }

  @override
  String get planning_goalReachedTitle => 'Meta alcanzada';

  @override
  String planning_goalReachedBody(String couple, String title) {
    return '$couple alcanzaron «$title»';
  }

  @override
  String get planning_goalReachedShare => 'Compartir un logro';

  @override
  String get planning_goalReachedClose => 'Cerrar';

  @override
  String get planning_placeBlockChoose => 'Elegir un lugar';

  @override
  String get planning_placeBlockChange => 'Cambiar lugar';

  @override
  String get planning_placeBlockOpenMaps => 'Abrir en Mapas';

  @override
  String get planning_placeBlockSearchUnavailable => 'La búsqueda no está disponible ahora mismo. Aún puedes guardar el nombre.';

  @override
  String planning_placeBlockUseTyped(String typed) {
    return 'Usar «$typed»';
  }

  @override
  String get planning_placeBlockNoPin => 'Sin marcador en el mapa';

  @override
  String get planning_categoryEditorEdit => 'Editar categoría';

  @override
  String get planning_categoryEditorName => 'Nombre';

  @override
  String get planning_categoryEditorNameHint => 'Mudanza';

  @override
  String get planning_categoryEditorIconHeading => 'Ícono';

  @override
  String planning_categoryEditorIconLabel(String name) {
    return 'Ícono $name';
  }

  @override
  String get planning_categoryEditorColourHeading => 'Color';

  @override
  String planning_categoryEditorColourLabel(String name) {
    return 'Color $name';
  }

  @override
  String get planning_startPlanTitle => 'Empezar un plan';

  @override
  String get planning_startPlanIntro => '¿Qué tipo de plan? Se abre en Planes, listo para listas, un presupuesto y una cuenta regresiva.';

  @override
  String get planning_startPlanLoadError => 'No se pudieron cargar tus planes.';

  @override
  String planning_categoryTilePlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planes',
      one: '$count plan',
    );
    return '$_temp0';
  }

  @override
  String planning_categoryTileMore(String name) {
    return 'Más para $name';
  }

  @override
  String get planning_categoryTileOpen => 'Abrir';

  @override
  String get planning_categoryTileMoveUp => 'Subir';

  @override
  String get planning_categoryTileMoveDown => 'Bajar';

  @override
  String get planning_categoryTileHide => 'Ocultar';

  @override
  String get planning_categoryTileShow => 'Mostrar de nuevo';

  @override
  String get planning_contactFieldAdd => 'Añadir un contacto';

  @override
  String get planning_contactFieldEdit => 'Editar contacto';

  @override
  String get planning_contactFieldAddSave => 'Añadir';

  @override
  String get planning_contactFieldNone => 'Aún sin contacto';

  @override
  String planning_contactFieldRemove(String name) {
    return 'Quitar a $name';
  }

  @override
  String planning_contactCall(String name) {
    return 'Llamar a $name';
  }

  @override
  String get planning_contactChipHint => 'Abre lo que puedes hacer con este contacto';

  @override
  String get planning_entScrRemindAgain => 'Te lo recordaremos de nuevo.';

  @override
  String planning_entScrOfflineRemoved(String name) {
    return '$name eliminó algo que cambiaste sin conexión.';
  }

  @override
  String get planning_entScrOfflineRemovedNoName => 'Tu pareja eliminó algo que cambiaste sin conexión.';

  @override
  String planning_entScrConflictTitle(String name) {
    return '$name también cambió esto';
  }

  @override
  String get planning_entScrConflictTitleNoName => 'Tu pareja también cambió esto';

  @override
  String get planning_entScrPutAwaySnack => 'Guardado a un lado. Está en Hechos y archivados.';

  @override
  String get planning_entScrUndo => 'Deshacer';

  @override
  String planning_entScrDeleted(String title) {
    return 'Se eliminó $title';
  }

  @override
  String get planning_entScrBlockRemoved => 'Bloque eliminado';

  @override
  String get planning_entScrAddLinkTitle => 'Añadir un enlace';

  @override
  String get planning_entScrAddLinkLabel => 'Dirección web';

  @override
  String get planning_entScrAddLinkHint => 'airbnb.com/rooms/…';

  @override
  String get planning_entScrChoosingTitle => '¿Qué están eligiendo?';

  @override
  String get planning_entScrChoosingNames => 'Nombres';

  @override
  String get planning_entScrChoosingNamesHint => 'Los corazones son privados hasta que a los dos les encante uno';

  @override
  String get planning_entScrChoosingIdeas => 'Ideas';

  @override
  String get planning_entScrChoosingIdeasHint => 'Los «me gusta» son privados hasta que a los dos les guste uno';

  @override
  String get planning_entScrGoalMoney => 'Ahorrar dinero';

  @override
  String get planning_entScrGoalMoneyHint => 'Suma importes hacia una meta';

  @override
  String get planning_entScrGoalCount => 'Contar algo';

  @override
  String get planning_entScrGoalCountHint => 'Entrenamientos, libros, noches cocinando en casa';

  @override
  String get planning_entScrGoalChecklist => 'Seguir una lista de verificación';

  @override
  String get planning_entScrGoalChecklistHint => 'Se llena a medida que se marca la lista de verificación de este plan';

  @override
  String get planning_entScrNewerVersion => 'Este bloque necesita una versión más reciente de Attune.';

  @override
  String get planning_entScrSearchIdeas => 'Buscar ideas';

  @override
  String get planning_entScrPlanOptions => 'Opciones del plan';

  @override
  String get planning_entScrMenuSendInChat => 'Enviar en el chat';

  @override
  String get planning_entScrMenuDone => 'Marcar como hecho';

  @override
  String get planning_entScrMenuReopen => 'Reabrir';

  @override
  String get planning_entScrMenuPutAway => 'Dejar a un lado con calma';

  @override
  String get planning_entScrMenuNext => 'Empezar el siguiente';

  @override
  String get planning_entScrMenuSplitOn => 'Dividir gastos';

  @override
  String get planning_entScrMenuSplitOff => 'Dejar de dividir gastos';

  @override
  String planning_entScrMenuTellMe(String name) {
    return 'Avisarme cuando $name cambie este plan';
  }

  @override
  String get planning_entScrMenuTellMeNoName => 'Avisarme cuando tu pareja cambie este plan';

  @override
  String get planning_entScrMenuDelete => 'Eliminar';

  @override
  String get planning_entScrLoadingPlan => 'Cargando plan';

  @override
  String planning_entScrBlockOptions(String name) {
    return 'Opciones de $name';
  }

  @override
  String get planning_entScrBlockEditLink => 'Editar enlace';

  @override
  String get planning_entScrBlockChangeKind => 'Cambiar el tipo';

  @override
  String get planning_entScrBlockCheckin => 'Check-in semanal';

  @override
  String get planning_entScrBlockUp => 'Subir';

  @override
  String get planning_entScrBlockDown => 'Bajar';

  @override
  String get planning_entScrSortDue => 'Los que vencen antes';

  @override
  String get planning_entScrSortAdded => 'Orden de adición';

  @override
  String get planning_entScrSortLowest => 'De menor a mayor';

  @override
  String get planning_entScrSortHighest => 'De mayor a menor';

  @override
  String get planning_entScrPaidByAnyone => 'Pagado por cualquiera';

  @override
  String planning_entScrPaidBy(String name) {
    return 'Pagado por $name';
  }

  @override
  String planning_entScrChangesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios esperando sincronizarse',
      one: '1 cambio esperando sincronizarse',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrRetrySync => 'Reintentar sincronización';

  @override
  String planning_entScrChangesDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios no se pudieron guardar',
      one: '1 cambio no se pudo guardar',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrTemplateNote => 'Plantilla. Los planes nuevos empiezan desde aquí.';

  @override
  String get planning_entScrShowDate => 'Mostrar la fecha';

  @override
  String planning_entScrChecklistDone(int done, int total) {
    return '$done de $total hechos';
  }

  @override
  String get planning_entScrShowChecklist => 'Mostrar la lista de verificación';

  @override
  String get planning_entScrSettleTitle => '¿Saldar cuentas?';

  @override
  String get planning_entScrSettleBody => 'Marca todo lo anterior como devuelto. Los gastos nuevos empiezan con un saldo nuevo.';

  @override
  String get planning_entScrSettleConfirm => 'Saldar';

  @override
  String get planning_entScrAllEven => 'Todo a mano';

  @override
  String planning_entScrOwes(String debtor, String creditor, String amount) {
    return '$debtor le debe $amount a $creditor';
  }

  @override
  String get planning_entScrMarkSettled => 'Marcar como saldado';

  @override
  String get planning_entScrTitleHint => 'Título';

  @override
  String planning_spendChangeUp(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': '$percent% más que el mes pasado',
        'quarter': '$percent% más que el trimestre pasado',
        'other': '$percent% más que el año pasado',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeDown(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': '$percent% menos que el mes pasado',
        'quarter': '$percent% menos que el trimestre pasado',
        'other': '$percent% menos que el año pasado',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeSame(String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'Igual que el mes pasado',
        'quarter': 'Igual que el trimestre pasado',
        'other': 'Igual que el año pasado',
      },
    );
    return '$_temp0';
  }

  @override
  String get planning_billDueToday => 'Vence hoy';

  @override
  String planning_billDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vence en $count días',
      one: 'Vence en 1 día',
    );
    return '$_temp0';
  }

  @override
  String get planning_topupToday => 'Última recarga hoy';

  @override
  String get planning_topupYesterday => 'Última recarga ayer';

  @override
  String planning_topupDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Última recarga hace $count días',
      one: 'Última recarga hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String planning_topupOnDate(String date) {
    return 'Última recarga el $date';
  }

  @override
  String planning_billPaidFor(String month) {
    return 'Pagado por $month';
  }

  @override
  String get planning_billPaid => 'Pagado';

  @override
  String get planning_itineraryNoDay => 'Aún sin día';

  @override
  String planning_itineraryDayNumber(int number) {
    return 'Día $number';
  }

  @override
  String get planning_pickBothLove => 'Les encanta a los dos';

  @override
  String get planning_pickBothLiked => 'Les gustó a los dos';

  @override
  String planning_pickLastTime(String date) {
    return 'Última vez: $date';
  }

  @override
  String planning_historyThisWeek(int count, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas mostradas',
      one: '1 semana mostrada',
    );
    return 'Esta semana $count; $_temp0';
  }

  @override
  String planning_historyThisWeekOf(int count, int target, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas mostradas',
      one: '1 semana mostrada',
    );
    return 'Esta semana $count de $target; $_temp0';
  }

  @override
  String get planning_historyNoProgress => 'Aún sin progreso';

  @override
  String planning_historyFromTo(String from, String fromDate, String to, String toDate) {
    return 'De $from el $fromDate a $to el $toDate';
  }

  @override
  String planning_historyFromToTarget(String from, String fromDate, String to, String toDate, String target) {
    return 'De $from el $fromDate a $to el $toDate, meta $target';
  }

  @override
  String planning_expenseRowN(int number) {
    return 'Fila $number';
  }

  @override
  String get planning_expenseLeftInBudget => 'Queda del presupuesto';

  @override
  String get planning_expenseOther => 'Otros';

  @override
  String get planning_expensePartnerChanged => 'Tu pareja acaba de cambiar este gasto. Se muestra el suyo.';

  @override
  String get planning_expenseHowMuchThisTime => '¿Cuánto esta vez?';

  @override
  String get planning_expenseShowingLatest => 'Se muestra lo más reciente.';

  @override
  String get planning_expenseAlreadyPaidLatest => 'Ya está pagado. Se muestra lo más reciente.';

  @override
  String planning_expenseBillPaid(String item, String month) {
    return '$item pagado por $month.';
  }

  @override
  String planning_expenseBillPaidNextDue(String item, String month, String date) {
    return '$item pagado por $month. Próximo vencimiento: $date';
  }

  @override
  String get planning_expenseUndo => 'Deshacer';

  @override
  String get planning_expenseTopUp => 'Recargar';

  @override
  String planning_expenseRemoved(String name) {
    return 'Se quitó $name';
  }

  @override
  String get planning_expenseNothingSpent => 'Aún no se ha gastado nada.';

  @override
  String planning_expenseNothingPaidBy(String name) {
    return '$name aún no ha pagado nada.';
  }

  @override
  String get planning_expenseItemsHeader => 'Conceptos';

  @override
  String get planning_expensePricesHeader => 'Precios';

  @override
  String get planning_expenseMarkUnpaid => 'Marcar como no pagado';

  @override
  String get planning_expenseMarkPaid => 'Marcar como pagado';

  @override
  String get planning_expenseDelete => 'Eliminar';

  @override
  String planning_expenseDue(String date) {
    return 'Vence el $date';
  }

  @override
  String get planning_expenseYou => 'Tú';

  @override
  String get planning_expenseRepeatsEvery3Months => 'Se repite cada 3 meses';

  @override
  String get planning_expenseRepeatsEveryYear => 'Se repite cada año';

  @override
  String get planning_expenseRepeatsMonthly => 'Se repite cada mes';

  @override
  String planning_expensePaidBySemantics(String name) {
    return 'Pagado por $name';
  }

  @override
  String get planning_expensePaid => 'Pagado';

  @override
  String get planning_expenseLeftToPay => 'Por pagar';

  @override
  String get planning_expenseTotal => 'Total';

  @override
  String get planning_expenseAllPaid => 'Todo pagado';

  @override
  String get planning_expenseAddExpense => 'Añadir gasto';

  @override
  String get planning_expenseEditExpense => 'Editar gasto';

  @override
  String get planning_expenseDefaultTitle => 'Gastos';

  @override
  String get planning_expenseTabBills => 'Facturas';

  @override
  String get planning_expenseTabSpent => 'Gastado';

  @override
  String get planning_expenseKind => 'Tipo';

  @override
  String get planning_expenseKindBill => 'Factura';

  @override
  String get planning_expenseKindTopUp => 'Recarga';

  @override
  String get planning_expenseKindOneOff => 'Único';

  @override
  String get planning_expenseRepeats => 'Se repite';

  @override
  String get planning_expenseEveryMonth => 'Cada mes';

  @override
  String get planning_expenseEvery3Months => 'Cada 3 meses';

  @override
  String get planning_expenseEveryYear => 'Cada año';

  @override
  String get planning_expenseRepeatsEveryMonth => 'Se repite cada mes';

  @override
  String get planning_expenseSayWhatFor => 'Di para qué fue';

  @override
  String get planning_expenseEnterAmountLike => 'Escribe un importe como 12.50';

  @override
  String get planning_expenseEnterAmount => 'Escribe un importe';

  @override
  String get planning_expenseEnterShare => 'Escribe su parte, hasta el importe';

  @override
  String get planning_expenseEnterPercent => 'Escribe un porcentaje de 0 a 100';

  @override
  String get planning_expenseWhatFor => 'Para qué';

  @override
  String get planning_expenseWhatForHint => 'Cena, taxi, entradas…';

  @override
  String get planning_expenseAmount => 'Importe';

  @override
  String get planning_expenseNoDueDate => 'Sin fecha de vencimiento';

  @override
  String get planning_expenseClearDueDate => 'Borrar fecha de vencimiento';

  @override
  String get planning_expensePaidByLabel => 'Pagado por';

  @override
  String get planning_expenseMe => 'Yo';

  @override
  String get planning_expensePartner => 'Pareja';

  @override
  String get planning_expenseSplit => 'Dividir';

  @override
  String get planning_expenseSplitEqual => 'Por igual';

  @override
  String get planning_expenseSplitAmount => 'Un importe';

  @override
  String get planning_expenseSplitPercent => 'Un porcentaje';

  @override
  String get planning_expenseOtherShare => 'La parte de la otra persona';

  @override
  String get planning_expenseOtherShareHelper => 'Lo que debe quien no pagó';

  @override
  String get planning_expenseOtherSharePercent => 'La parte de la otra persona (%)';

  @override
  String get planning_expenseSplitEqually => 'Dividir por igual';

  @override
  String get planning_ideaLibOwnGroup => 'Sus propias ideas';

  @override
  String get planning_ideaLibNoMatch => 'Ninguna idea coincide. Prueba con menos filtros.';

  @override
  String get planning_ideaLibNoneHere => 'Ahora no hay ideas aquí.';

  @override
  String planning_ideaLibLike(String title) {
    return 'Me gusta $title';
  }

  @override
  String get planning_ideaLibAbout => 'Sobre esta idea';

  @override
  String get planning_ideaLibThingsToDo => 'Cosas por hacer';

  @override
  String get planning_ideaLibAddToOurs => 'Añadir a nuestras ideas';

  @override
  String get planning_ideaLibPlanThis => 'Planear esta cita';

  @override
  String get planning_itemDetailsYourPartner => 'tu pareja';

  @override
  String get planning_itemDetailsWhoMe => 'Yo';

  @override
  String get planning_itemDetailsDelete => 'Eliminar';

  @override
  String get planning_itemDetailsRemindMeAt => 'Recordármelo a las';

  @override
  String planning_itemDetailsAskedOnSave(String name) {
    return 'Se le preguntará a $name al guardar';
  }

  @override
  String planning_itemDetailsAsk(String name) {
    return 'Pedir a $name';
  }

  @override
  String planning_itemDetailsWhoHintSolo(String couple) {
    return 'Elige «$couple» cuando sea para los dos.';
  }

  @override
  String planning_itemDetailsWhoHintPick(String couple) {
    return 'Elige quién lo hará, o «$couple» si cualquiera de los dos puede.';
  }

  @override
  String planning_itemDetailsWhoHintPickAsk(String couple, String name) {
    return 'Elige quién lo hará, o «$couple» si cualquiera de los dos puede. Pedir a $name se lo envía a $name para que acepte o rechace.';
  }

  @override
  String get planning_itemDetailsAddDueDate => 'Añadir una fecha de vencimiento';

  @override
  String planning_itemDetailsDue(String date) {
    return 'Vence el $date';
  }

  @override
  String get planning_itemDetailsClearDueDate => 'Borrar fecha de vencimiento';

  @override
  String get planning_itemDetailsPriceEach => 'Precio unitario';

  @override
  String planning_itemDetailsPricePerUnit(String unit) {
    return 'Precio por $unit';
  }

  @override
  String get planning_itemDetailsPriceError => 'Escribe un precio';

  @override
  String get planning_itemDetailsAisle => 'Pasillo';

  @override
  String get planning_itemDetailsNoUnit => 'Sin unidad';

  @override
  String get planning_itemDetailsQuantity => 'Cantidad';

  @override
  String get planning_itemDetailsQuantityError => 'Escribe un número';

  @override
  String get planning_itemDetailsUnit => 'Unidad';

  @override
  String get planning_itemDetailsTakeTurns => 'Turnarse';

  @override
  String planning_itemDetailsTurnsYouFirst(String partner) {
    return 'Se alterna entre tú y $partner cada vez que se hace';
  }

  @override
  String planning_itemDetailsTurnsPartnerFirst(String partner) {
    return 'Se alterna entre $partner y tú cada vez que se hace';
  }

  @override
  String get planning_itemDetailsImportant => 'Importante';

  @override
  String get planning_itemDetailsRepeatNever => 'Nunca';

  @override
  String get planning_itemDetailsRepeatDaily => 'Cada día';

  @override
  String get planning_itemDetailsRepeatWeekly => 'Cada semana';

  @override
  String get planning_itemDetailsRepeatMonthly => 'Cada mes';

  @override
  String get planning_itemDetailsRepeatDays => 'Días elegidos';

  @override
  String get planning_itemDetailsRepeat => 'Repetir';

  @override
  String get planning_itemDetailsStartsToday => 'Aún no tiene fecha de vencimiento, así que empieza hoy.';

  @override
  String planning_itemDetailsDaySelected(String day) {
    return '$day, seleccionado';
  }

  @override
  String get planning_itemDetailsReminderMorning => 'Ese día, por la mañana';

  @override
  String get planning_itemDetailsReminderDayOf => 'Ese día, a una hora fija';

  @override
  String get planning_itemDetailsReminderDayBefore => 'El día antes, a una hora fija';

  @override
  String get planning_itemDetailsReminderNone => 'Sin recordatorio';

  @override
  String get planning_itemDetailsReminder => 'Recordatorio';

  @override
  String get planning_itemDetailsReminderNeedsDue => 'Añade arriba una fecha de vencimiento para recibir este recordatorio.';

  @override
  String planning_itemDetailsRemindAt(String time) {
    return 'Recordar a las $time';
  }

  @override
  String get planning_itemDetailsRemoveStep => 'Quitar paso';

  @override
  String get planning_itemDetailsNewStep => 'Paso nuevo';

  @override
  String get planning_itemDetailsAddStep => 'Añade un paso';

  @override
  String planning_itemDetailsStepsMax(int count) {
    return 'Máximo $count pasos.';
  }

  @override
  String planning_itemDetailsAddedBy(String name) {
    return 'Añadido por $name';
  }

  @override
  String get planning_itemDetailsAdded => 'Añadido';

  @override
  String planning_itemDetailsLastDoneBy(String name) {
    return 'Última vez hecho por $name';
  }

  @override
  String get planning_itemDetailsLastDone => 'Última vez hecho';

  @override
  String get planning_itemDetailsSave => 'Guardar';

  @override
  String get planning_itemDetailsCardItem => 'El elemento';

  @override
  String get planning_itemDetailsCardItemHint => 'Qué es y cuánto necesitan. Activa Importante para mantenerlo arriba de su sección.';

  @override
  String get planning_itemDetailsItemLabel => 'Elemento';

  @override
  String get planning_itemDetailsItemHint => 'Leche';

  @override
  String get planning_itemDetailsItemError => 'Escribe el elemento';

  @override
  String get planning_itemDetailsCardWhere => 'Dónde va';

  @override
  String get planning_itemDetailsCardWhereAisleHint => 'Elige su pasillo y tu lista sigue la tienda, para que puedan recorrerla en orden.';

  @override
  String get planning_itemDetailsCardWhereSectionHint => 'Ponle una sección, como Lácteos, y queda junto a los otros lácteos de tu lista.';

  @override
  String get planning_itemDetailsSectionLabel => 'Sección (opcional)';

  @override
  String get planning_itemDetailsSectionHint => 'Como Frutas y verduras o Lácteos';

  @override
  String get planning_itemDetailsCardWho => 'Quién se encarga';

  @override
  String get planning_itemDetailsCardWhen => 'Cuándo';

  @override
  String get planning_itemDetailsCardWhenHint => 'Añade una fecha de vencimiento para recibir un recordatorio. Repetir lo trae de vuelta cada vez que se marca.';

  @override
  String get planning_itemDetailsCardWhenHintBasic => 'Una fecha de vencimiento muestra cuándo hay que hacerlo.';

  @override
  String get planning_itemDetailsCardSteps => 'Pasos';

  @override
  String get planning_itemDetailsCardStepsHint => 'Divídelo en pasos más pequeños y marca cada uno a medida que avanzas.';

  @override
  String get planning_itemDetailsCardContact => 'Contacto';

  @override
  String get planning_itemDetailsCardContactHint => 'A quién llamar para esto, como el plomero. Cuando tiene un número, el elemento muestra un botón de llamada.';

  @override
  String get planning_itemDetailsCardNotes => 'Notas';

  @override
  String get planning_itemDetailsCardNotesHint => 'Todo lo que valga la pena recordar: una marca, una talla, un enlace.';

  @override
  String get planning_itemDetailsNotesHint => 'Todo lo que valga la pena recordar';

  @override
  String get planning_surpriseFinding => 'Buscando una idea de cita';

  @override
  String get planning_surprisePicking => 'Eligiendo una cita para ustedes…';

  @override
  String get planning_surpriseThingsToTry => 'Cosas para probar';

  @override
  String get planning_surpriseWhen => '¿Cuándo es la cita?';

  @override
  String get planning_surpriseNotYetHint => 'Elíjanla juntos en el plan';

  @override
  String get planning_surpriseNone => 'Ahora no hay ideas.';

  @override
  String get planning_surpriseAnother => 'Otra';

  @override
  String get planning_featureNote_shoppingTitle => 'En la tienda';

  @override
  String get planning_featureNote_shoppingBody => 'Toca «Estoy en la tienda» para avisar a tu pareja, y luego compra pasillo por pasillo. Si añades precios, puedes ver un Total estimado antes de ir.';

  @override
  String get planning_featureNote_checklistTitle => 'Más que una marca';

  @override
  String get planning_featureNote_checklistBody => 'Toca un elemento para darle una fecha de vencimiento, un recordatorio, una repetición o a alguien que se encargue, y desliza hacia la derecha para quitar uno.';

  @override
  String get planning_featureNote_goalTitle => 'Sigue tu meta';

  @override
  String get planning_featureNote_goalBody => 'Toca Añadir cada vez que aportes algo, y cuando haya una meta y una fecha, la línea de arriba dice cómo vas de ritmo. Si necesitas deshacer una aportación, deslízala hacia la derecha.';

  @override
  String get planning_featureNote_stepsTitle => 'Los pasos suman';

  @override
  String get planning_featureNote_stepsBody => 'Cada elemento que marques en la lista de verificación que sigue avanza la meta, y cuando haya una fecha, la línea de arriba dice cómo vas de ritmo.';

  @override
  String get planning_featureNote_habitTitle => 'Una semana nueva, cada semana';

  @override
  String get planning_featureNote_habitBody => 'Toca Hecho hoy cada vez, u Otro día para uno que olvidaste, y la semana vuelve a empezar cada lunes.';

  @override
  String get planning_featureNote_budgetTitle => 'Presupuesto y Desglose';

  @override
  String get planning_featureNote_budgetBody => 'Toca Cuenta para elegir qué suma, que puede ser todos los gastos del plan o una sola lista, y Desglose muestra a dónde va el dinero.';

  @override
  String get planning_featureNote_expensesTitle => 'Pagado o por pagar';

  @override
  String get planning_featureNote_expensesBody => 'Desliza hacia la izquierda para marcar un gasto como pagado, o hacia la derecha para eliminarlo, y los totales muestran lo pagado y lo que queda por pagar.';

  @override
  String get planning_featureNote_datePollTitle => 'Elijan fechas juntos';

  @override
  String get planning_featureNote_datePollBody => 'Propongan algunas fechas y toquen Me funciona en las que puedan, y cuando todos coincidan en una, Confirmarlo la convierte en la fecha del plan.';

  @override
  String get planning_featureNote_countdownTitle => 'La cuenta regresiva';

  @override
  String get planning_featureNote_countdownBody => 'Toca la cuenta regresiva para contar hasta una de las fechas del plan o hasta una fecha propia, y muestra cuántos días faltan.';

  @override
  String get planning_featureNote_dualClockTitle => 'Tu hora y la suya';

  @override
  String get planning_featureNote_dualClockBody => 'Esto muestra tu hora y la de tu pareja, con su ciudad, y se completa cuando tu pareja comparte su ubicación.';

  @override
  String get planning_featureNote_wishlistTitle => 'Los regalos siguen siendo sorpresa';

  @override
  String get planning_featureNote_wishlistBody => 'Toca Yo lo compro en un deseo de tu pareja, que sigue siendo sorpresa hasta que lo marques como regalado, o toca Ya lo conseguí en un deseo tuyo cuando lo hayas comprado tú. Las ideas para tu pareja son regalos que estás pensando comprarle, y solo tú puedes verlas.';

  @override
  String get planning_featureNote_pickListTitle => 'Los corazones son privados';

  @override
  String get planning_featureNote_pickListBody => 'Lo que marcas con corazón o «me gusta» es privado hasta que los dos eligen lo mismo, y entonces aparece como una coincidencia para ambos.';

  @override
  String get planning_featureNote_contactsTitle => 'A quién llamar';

  @override
  String get planning_featureNote_contactsBody => 'Toca un contacto para llamarlo, escribirle, enviarle un correo o guardarlo en tu teléfono, y desliza hacia la derecha para quitar uno.';

  @override
  String get planning_featureNote_tableTitle => 'Haz tuya la tabla';

  @override
  String get planning_featureNote_tableBody => 'Toca el botón de columnas para añadir dinero, fechas, sí o no, y más. Para editar una fila, tócala, y para eliminarla, deslízala hacia la derecha.';

  @override
  String get planning_featureNote_placeTitle => 'Encuentren el camino';

  @override
  String get planning_featureNote_placeBody => 'Toca Abrir en Mapas para llegar, y usa el lápiz para cambiar el lugar.';

  @override
  String get planning_featureNote_linkTitle => 'Los enlaces se abren aquí';

  @override
  String get planning_featureNote_linkBody => 'Un enlace muestra una vista previa, y los enlaces de YouTube se reproducen aquí mismo, y puedes cambiarlo con Editar enlace en el menú del bloque.';

  @override
  String get planning_featureNote_photoTitle => 'Tus fotos';

  @override
  String get planning_featureNote_photoBody => 'Puedes añadir hasta 10 fotos, y los datos de ubicación se quitan antes de guardarlas. Desliza la pila para verlas y toca una para abrirla.';

  @override
  String get planning_featureNote_dateTitle => 'En tu calendario';

  @override
  String get planning_featureNote_dateBody => 'Una fecha que pongas aquí aparece en su calendario compartido, con una cuenta regresiva debajo, y puedes elegir un solo día o un inicio y un fin.';

  @override
  String get planning_featureNote_textTitle => 'Escribe a tu manera';

  @override
  String get planning_featureNote_textBody => 'Toca el texto y usa Inicio para encabezados, colores y listas, e Insertar añade una lista de verificación, una fecha o más donde esté tu cursor.';

  @override
  String get planning_eventType_wedding => 'Boda';

  @override
  String get planning_eventWhen_wedding => '¿Cuándo es la boda?';

  @override
  String get planning_eventType_birthday => 'Cumpleaños';

  @override
  String get planning_eventWhen_birthday => '¿Cuándo es el cumpleaños?';

  @override
  String get planning_eventType_anniversary => 'Aniversario';

  @override
  String get planning_eventWhen_anniversary => '¿Cuándo es el aniversario?';

  @override
  String get planning_eventType_engagement => 'Compromiso';

  @override
  String get planning_eventWhen_engagement => '¿Cuándo es el compromiso?';

  @override
  String get planning_eventType_babyShower => 'Baby shower';

  @override
  String get planning_eventWhen_babyShower => '¿Cuándo es el baby shower?';

  @override
  String get planning_eventType_graduation => 'Graduación';

  @override
  String get planning_eventWhen_graduation => '¿Cuándo es la graduación?';

  @override
  String get planning_eventType_party => 'Fiesta';

  @override
  String get planning_eventWhen_party => '¿Cuándo es la fiesta?';

  @override
  String get planning_eventType_other => 'Otra cosa';

  @override
  String get planning_eventWhen_other => '¿Qué día es?';

  @override
  String get planning_starter_goalPrompt => '¿Por qué están trabajando?';

  @override
  String get planning_starter_datesPrompt => '¿Ya saben sus fechas?';

  @override
  String get planning_starter_eventPrompt => '¿Qué están celebrando?';

  @override
  String get planning_starter_dateNightPrompt => '¿Cuándo es la cita?';

  @override
  String get planning_starter_dateNightLabel => 'La fecha';

  @override
  String get planning_starter_babyPrompt => '¿Cuándo es la fecha del parto?';

  @override
  String get planning_starter_babyLabel => 'Fecha del parto';

  @override
  String get planning_starter_dietPrompt => '¿Cuántas veces por semana quieren cocinar en casa?';

  @override
  String get planning_starter_groceriesPrompt => '¿Cuál es su presupuesto para la compra?';

  @override
  String get planning_starter_wishlistPrompt => '¿Cuál es su presupuesto para regalos?';

  @override
  String get planning_starter_homeBillsPrompt => '¿Cuál es su presupuesto mensual?';

  @override
  String get planning_titleHint_trips => 'Lisboa en mayo';

  @override
  String get planning_titleHint_events => 'Los 30 de Harold';

  @override
  String get planning_titleHint_dateNights => 'Picnic junto al lago';

  @override
  String get planning_titleHint_goals => 'Correr 10 km antes de junio';

  @override
  String get planning_titleHint_groceries => 'Compras de la semana';

  @override
  String get planning_titleHint_homeBills => 'Facturas de septiembre';

  @override
  String get planning_titleHint_baby => 'Preparándonos para el bebé';

  @override
  String get planning_titleHint_family => 'Este trimestre del colegio';

  @override
  String get planning_titleHint_wedding => 'El día de nuestra boda';

  @override
  String get planning_titleHint_wishlist => 'Cosas que nos encantaría recibir en Navidad';

  @override
  String get planning_titleHint_diet => 'Comer bien este mes';

  @override
  String get planning_titleHint_everyday => 'Recados del sábado';

  @override
  String get planning_titleHint_nextVisit => 'Tu visita en marzo';

  @override
  String get planning_titleHint_notes => 'Ideas para la sala';

  @override
  String get planning_titleHint_todos => 'Este fin de semana';

  @override
  String get planning_titleHint_default => 'Nuestro próximo plan';

  @override
  String get planning_inlineTextGone => 'Tu pareja eliminó este bloque.';

  @override
  String planning_budgetSourceGroceries(String title) {
    return '$title (estimado)';
  }

  @override
  String planning_budgetSourceTable(String title) {
    return '$title (tabla)';
  }

  @override
  String planning_budgetSourceWishlist(String title) {
    return '$title (tus regalos)';
  }

  @override
  String get planning_budgetShoppingList => 'Lista de compras';

  @override
  String get planning_budgetWishlist => 'Lista de deseos';

  @override
  String planning_budgetSubGroceries(String title) {
    return '$title - total estimado';
  }

  @override
  String get planning_budgetSubTable => 'Tabla - todas sus columnas de dinero';

  @override
  String planning_budgetSubWishlist(String title) {
    return '$title - tus regalos e ideas';
  }

  @override
  String get planning_budgetPartnerChanged => 'Tu pareja acaba de cambiar el presupuesto. Se muestra el suyo.';

  @override
  String get planning_budgetWhatItCounts => 'Qué cuenta';

  @override
  String get planning_budgetAllExpenses => 'Todos los gastos';

  @override
  String get planning_budgetAllExpensesHint => 'Todos los gastos de este plan';

  @override
  String planning_budgetNoneEstimated(String amount) {
    return 'Sin presupuesto. Total estimado: $amount';
  }

  @override
  String planning_budgetNoneSpent(String amount) {
    return 'Sin presupuesto. Gastado hasta ahora: $amount';
  }

  @override
  String planning_budgetOver(String amount) {
    return '$amount por encima del presupuesto';
  }

  @override
  String planning_budgetLeft(String amount) {
    return 'Quedan $amount';
  }

  @override
  String planning_budgetOf(String amount) {
    return 'de $amount';
  }

  @override
  String planning_budgetEstimatedAmount(String amount) {
    return '$amount estimados';
  }

  @override
  String planning_budgetSpentAmount(String amount) {
    return '$amount gastados';
  }

  @override
  String planning_budgetAlsoEstimated(String amounts) {
    return 'También estimado $amounts (no se cuenta)';
  }

  @override
  String planning_budgetAlsoSpent(String amounts) {
    return 'También gastado $amounts (no se cuenta)';
  }

  @override
  String planning_budgetCounts(String source) {
    return 'Cuenta: $source';
  }

  @override
  String get planning_budgetSet => 'Fijar presupuesto';

  @override
  String get planning_budgetBreakdownEmpty => 'Añade al menos dos importes para ver un desglose.';

  @override
  String get planning_budgetTabBreakdown => 'Desglose';

  @override
  String planning_budgetOnlyCurrency(String currency, String left) {
    return 'Solo contarán los importes en $currency. Lo de $left no contará.';
  }

  @override
  String planning_budgetAmountsJoin(String first, String second) {
    return '$first y $second';
  }

  @override
  String get planning_budgetEnterAmount => 'Escribe un importe como 500';

  @override
  String planning_checklistRemoved(String item) {
    return 'Se quitó $item';
  }

  @override
  String get planning_checklistImportant => 'Importante';

  @override
  String planning_checklistAssignedTo(String name) {
    return 'Asignado a $name';
  }

  @override
  String planning_checklistSemDone(String item) {
    return '$item, hecho';
  }

  @override
  String planning_checklistSemNotDone(String item) {
    return '$item, sin hacer';
  }

  @override
  String planning_checklistSemPriceDone(String item, String price) {
    return '$item, $price, hecho';
  }

  @override
  String planning_checklistSemPriceNotDone(String item, String price) {
    return '$item, $price, sin hacer';
  }

  @override
  String get planning_checklistMoveUp => 'Subir';

  @override
  String get planning_checklistMoveDown => 'Bajar';

  @override
  String get planning_checklistReorder => 'Reordenar';

  @override
  String planning_checklistDue(String date) {
    return 'Vence el $date';
  }

  @override
  String get planning_checklistYourPartner => 'Tu pareja';

  @override
  String planning_checklistOfflineNotTold(String name) {
    return 'Estás sin conexión, así que $name no recibió el aviso.';
  }

  @override
  String get planning_checklistAtTheShopButton => 'Estoy en la tienda';

  @override
  String get planning_checklistYouAtShop => 'Estás en la tienda';

  @override
  String planning_checklistPartnerAtShop(String name) {
    return '$name está en la tienda';
  }

  @override
  String planning_checklistShopSince(String time) {
    return 'desde las $time';
  }

  @override
  String get planning_checklistOpenShop => 'Abrir la vista de compra';

  @override
  String get planning_checklistShoppingList => 'Lista de compras';

  @override
  String get planning_checklistEstimatedTotal => 'Total estimado';

  @override
  String planning_checklistStillToBuy(int count) {
    return '$count por comprar';
  }

  @override
  String planning_checklistWithoutPrice(int count) {
    return '$count sin precio';
  }

  @override
  String get planning_checklistBoughtBefore => 'Comprado antes';

  @override
  String planning_checklistAddAgainSem(String item) {
    return 'Añadir $item de nuevo';
  }

  @override
  String get planning_checklistAddAgain => 'Añadir de nuevo';

  @override
  String get planning_checklistShowAll => 'Mostrar todo';

  @override
  String get planning_checklistAddItem => 'Añadir elemento';

  @override
  String get planning_checklistDefaultTitle => 'Lista de verificación';

  @override
  String planning_checklistDoneCount(int count) {
    return '$count hechos';
  }

  @override
  String get planning_contactsEmpty => 'Guarden aquí a las personas que necesita este plan, como el proveedor de catering o el hotel, para que cualquiera de los dos pueda llamarlas con un toque.';

  @override
  String planning_contactsRemoved(String name) {
    return 'Se quitó a $name';
  }

  @override
  String get planning_contactsRemoveFromPlan => 'Quitar de este plan';

  @override
  String get planning_contactsOpenHint => 'Abre lo que puedes hacer con este contacto';

  @override
  String planning_contactsText(String name) {
    return 'Enviar un mensaje a $name';
  }

  @override
  String get planning_linkAdd => 'Añadir enlace';

  @override
  String get planning_linkPlayVideo => 'Reproducir video';

  @override
  String get planning_linkOpenYoutube => 'Abrir en YouTube';

  @override
  String planning_pickListBothLoveName(String name) {
    return 'A los dos les encanta $name';
  }

  @override
  String get planning_pickListBothLiked => 'Les gustó a los dos';

  @override
  String get planning_pickListAlreadyOnList => 'Eso ya está en la lista.';

  @override
  String planning_pickListAddedToIdeas(String title) {
    return 'Se añadió $title a sus ideas';
  }

  @override
  String planning_pickListRemoved(String item) {
    return 'Se quitó $item';
  }

  @override
  String planning_pickListAddedBy(String name) {
    return 'Añadido por $name';
  }

  @override
  String get planning_pickListAddedByYou => 'Añadido por ti';

  @override
  String get planning_pickListPartnerChanged => 'Tu pareja acaba de cambiar esto. Se muestra lo suyo.';

  @override
  String get planning_pickListLovedPrivate => 'Te encanta, solo tú puedes verlo';

  @override
  String get planning_pickListLikedPrivate => 'Te gusta, solo tú puedes verlo';

  @override
  String planning_pickListLoveName(String name) {
    return 'Me encanta $name';
  }

  @override
  String planning_pickListLikeIdea(String idea) {
    return 'Me gusta $idea';
  }

  @override
  String get planning_pickListNew => 'Nuevo';

  @override
  String get planning_pickListDefaultTitleNames => 'Nombres que nos gustan';

  @override
  String get planning_pickListDefaultTitleIdeas => 'Ideas';

  @override
  String get planning_pickListLoadingList => 'Cargando la lista';

  @override
  String get planning_pickListAddNameLabel => 'Añadir un nombre';

  @override
  String get planning_pickListAddIdeaLabel => 'Añadir una idea';

  @override
  String get planning_pickListAddNameTooltip => 'Añadir nombre';

  @override
  String get planning_pickListAddIdeaTooltip => 'Añadir idea';

  @override
  String get planning_pickListTemplateNoteNames => 'Los corazones se añaden en cada plan, no en la plantilla.';

  @override
  String get planning_pickListTemplateNoteIdeas => 'Los «me gusta» se añaden en cada plan, no en la plantilla.';

  @override
  String get planning_pickListPrivacyNames => 'Tus corazones son privados. Un nombre aparece aquí como querido solo cuando los dos le ponen corazón.';

  @override
  String get planning_pickListPrivacyIdeas => 'Tus «me gusta» son privados. Una idea aparece como que gusta solo cuando a los dos les gusta.';

  @override
  String get planning_pickListOnlyMyHearts => 'Solo mis corazones';

  @override
  String get planning_pickListOnlyMyLikes => 'Solo mis «me gusta»';

  @override
  String get planning_pickListSearchNames => 'Buscar nombres';

  @override
  String get planning_pickListSearchIdeas => 'Buscar ideas';

  @override
  String planning_pickListSearchCountNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nombres',
      one: '$count nombre',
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
  String get planning_pickListWriteSomething => 'Escribe algo';

  @override
  String get planning_pickListSheetNameTitle => 'Nombre';

  @override
  String get planning_pickListSheetIdea => 'Idea';

  @override
  String get planning_pickListSheetNote => 'Nota';

  @override
  String get planning_pickListSheetNoteHintNames => 'Qué significa, a quién homenajea…';

  @override
  String get planning_pickListSheetNoteHintIdeas => 'Algo que recordar';

  @override
  String get planning_pickListSheetLink => 'Enlace (opcional)';

  @override
  String get planning_pickListSheetLinkHint => 'instagram.com/p/…';

  @override
  String get planning_pickListSheetDelete => 'Eliminar';

  @override
  String get planning_pickListSheetPlanDate => 'Planear esta cita';

  @override
  String get planning_pickListNoteOpensHearts => 'Abre cómo funcionan los corazones';

  @override
  String get planning_noteWritePlaceholder => 'Escribe algo…';

  @override
  String get planning_noteTooLong => 'Ese texto es demasiado largo para guardarlo. Divídelo en dos bloques.';

  @override
  String get planning_noteFormattingRemoved => 'Parte del formato no es compatible aquí y se quitó.';

  @override
  String get planning_noteCopied => 'Tu texto está copiado.';

  @override
  String get planning_tripCoverNone => 'Aún no hay foto de portada. Usa la cámara para añadir una.';

  @override
  String get planning_tripCoverOne => 'Foto de portada. Toca dos veces para abrir.';

  @override
  String planning_tripCoverMany(int index, int total) {
    return 'Foto de portada $index de $total. Desliza para ver más. Toca dos veces para abrir.';
  }

  @override
  String get planning_tripCoverSeeOnMap => 'Ver en el mapa';

  @override
  String get planning_tripCoverEdit => 'Editar portada';

  @override
  String get planning_tripCoverAddPhotos => 'Añadir fotos';

  @override
  String get planning_tripCoverAddFromLink => 'Añadir desde un enlace';

  @override
  String get planning_tripCoverRemove => 'Quitar esta foto';

  @override
  String get planning_wishlistGiveTitle => '¿Marcar como regalado?';

  @override
  String planning_wishlistGiveMessage(String partner) {
    return '$partner lo verá como recibido.';
  }

  @override
  String get planning_wishlistGiveConfirm => 'Marcar como regalado';

  @override
  String get planning_wishlistRemoveWishTitle => '¿Quitar este deseo?';

  @override
  String planning_wishlistRemoveWishMessage(String wish) {
    return '«$wish» se quitará de la lista.';
  }

  @override
  String get planning_wishlistRemove => 'Quitar';

  @override
  String get planning_wishlistRemoveIdeaTitle => '¿Quitar esta idea?';

  @override
  String planning_wishlistRemoveIdeaMessage(String idea) {
    return '«$idea» se quitará de tus ideas.';
  }

  @override
  String get planning_wishlistYourPartner => 'Tu pareja';

  @override
  String get planning_wishlistTitle => 'Lista de deseos';

  @override
  String get planning_wishlistTemplateNote => 'Los deseos se añaden en cada plan, no en la plantilla.';

  @override
  String get planning_wishlistOptions => 'Opciones del deseo';

  @override
  String get planning_wishlistEdit => 'Editar';

  @override
  String get planning_wishlistNotYet => 'Aún no';

  @override
  String planning_wishlistNoticeGot(String who, String wish) {
    return '$who consiguió «$wish»: no hace falta comprarlo.';
  }

  @override
  String planning_wishlistNoticeRemoved(String who, String wish) {
    return '$who quitó «$wish»: está en tus Ideas para $who.';
  }

  @override
  String get planning_wishlistSectionOurs => 'Nuestros — por clasificar';

  @override
  String get planning_wishlistGotIt => 'Conseguido';

  @override
  String get planning_wishlistGiven => 'Regalado';

  @override
  String get planning_wishlistWeGotIt => 'Lo conseguimos';

  @override
  String get planning_wishlistMoveToMine => 'Pasar a mis deseos';

  @override
  String planning_wishlistMoveToPartner(String partner) {
    return 'Pasar a los deseos de $partner';
  }

  @override
  String get planning_wishlistSectionMine => 'Mis deseos';

  @override
  String get planning_wishlistReceived => 'Recibido';

  @override
  String get planning_wishlistIGotIt => 'Ya lo conseguí';

  @override
  String get planning_wishlistAddWish => 'Añadir un deseo';

  @override
  String planning_wishlistSectionPartner(String partner) {
    return 'Deseos de $partner';
  }

  @override
  String planning_wishlistPartnerGotThis(String partner) {
    return '$partner lo consiguió';
  }

  @override
  String get planning_wishlistYouGave => 'Lo regalaste tú';

  @override
  String get planning_wishlistGivenByPartner => 'Regalado';

  @override
  String get planning_wishlistYoureGetting => 'Lo vas a comprar tú';

  @override
  String get planning_wishlistIllGet => 'Yo lo compro';

  @override
  String get planning_wishlistGiftOptions => 'Opciones del regalo';

  @override
  String get planning_wishlistNotGetting => 'Al final no lo compro';

  @override
  String planning_wishlistIdeasTitle(String partner) {
    return 'Ideas para $partner';
  }

  @override
  String get planning_wishlistIdeasPrivate => 'Solo tú puedes ver esto.';

  @override
  String get planning_wishlistIdeaOptions => 'Opciones de la idea';

  @override
  String get planning_wishlistAddIdea => 'Añadir una idea';

  @override
  String planning_wishlistGiftsTotal(String partner, String amount) {
    return 'Tus regalos para $partner: $amount';
  }

  @override
  String get planning_wishlistDismiss => 'Descartar';

  @override
  String get planning_wishlistMostWanted => 'Más deseado';

  @override
  String get planning_wishEditorAddWish => 'Añadir un deseo';

  @override
  String get planning_wishEditorEditWish => 'Editar deseo';

  @override
  String get planning_wishEditorChanged => 'Este deseo acaba de cambiar. Se muestra lo más reciente.';

  @override
  String planning_wishEditorAddIdea(String partner) {
    return 'Añadir una idea para $partner';
  }

  @override
  String get planning_wishEditorEditIdea => 'Editar idea';

  @override
  String get planning_wishEditorNameError => 'Ponle nombre al deseo';

  @override
  String get planning_wishEditorPriceError => 'Escribe un precio como 12.50';

  @override
  String get planning_wishEditorSave => 'Guardar';

  @override
  String get planning_wishEditorName => 'Nombre';

  @override
  String get planning_wishEditorNameHint => 'Unos auriculares, un fin de semana fuera…';

  @override
  String get planning_wishEditorLink => 'Enlace (opcional)';

  @override
  String get planning_wishEditorLinkHint => 'tienda.ejemplo/articulo';

  @override
  String get planning_wishEditorPrice => 'Precio (opcional)';

  @override
  String get planning_wishEditorNotes => 'Talla, color o notas';

  @override
  String get planning_wishEditorNotesHint => 'Mediano, en azul';

  @override
  String get planning_wishEditorMostWanted => 'Más deseado';

  @override
  String get planning_photoVideoUnreadable => 'No se pudo leer ese video. Prueba con otro.';

  @override
  String get planning_photoVideoTooBig => 'Ese video es demasiado grande. Prueba con uno más corto.';

  @override
  String get planning_photoVideoTooLong => 'Los videos pueden durar hasta 3 minutos. Recórtalo un poco.';

  @override
  String get planning_photoVideoTypeUnsupported => 'No se puede usar ese tipo de video. Prueba con otro.';

  @override
  String get planning_photoVideoUnusable => 'No se pudo usar ese video. Prueba con otro.';

  @override
  String get planning_photoRejectedOne => 'No se pudo usar una foto. Prueba con JPEG o PNG.';

  @override
  String planning_photoRejectedMany(int count) {
    return 'No se pudieron usar $count fotos. Prueba con JPEG o PNG.';
  }

  @override
  String get planning_photoLinkTitle => 'Añadir desde un enlace';

  @override
  String get planning_photoLinkLabel => 'Dirección web';

  @override
  String get planning_photoLinkHint => 'Un pin de Pinterest, una página o una imagen';

  @override
  String get planning_photoRemoveVideoTitle => '¿Quitar este video?';

  @override
  String get planning_photoRemovePhotoTitle => '¿Quitar esta foto?';

  @override
  String get planning_photoRemoveMessage => 'Se quita para los dos.';

  @override
  String get planning_photoRemoveConfirm => 'Quitar';

  @override
  String get planning_photoBlockTitle => 'Fotos';

  @override
  String planning_photoSemMany(String media) {
    return '$media. Desliza para ver. Toca dos veces para abrir.';
  }

  @override
  String planning_photoSemOne(String media) {
    return '$media. Toca dos veces para abrir.';
  }

  @override
  String planning_photoAddingProgress(int n, int total) {
    return 'Añadiendo $n de $total';
  }

  @override
  String get planning_photoAddingVideo => 'Añadiendo el video…';

  @override
  String get planning_photoGettingPicture => 'Obteniendo la imagen…';

  @override
  String get planning_photoAddPhotos => 'Añadir fotos';

  @override
  String get planning_photoAddVideo => 'Añadir un video';

  @override
  String planning_photoViewerCount(int current, int total) {
    return '$current de $total';
  }

  @override
  String get planning_photoRemoveVideoTip => 'Quitar video';

  @override
  String get planning_photoRemovePhotoTip => 'Quitar foto';

  @override
  String planning_photoCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '$count foto',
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
    return '$photos y $videos';
  }

  @override
  String get planning_photoLinkLimit => 'Aquí caben hasta 10 fotos. Quita una para añadir otra.';

  @override
  String get planning_photoLinkRateLimited => 'Demasiados enlaces a la vez. Inténtalo de nuevo en un minuto.';

  @override
  String get planning_photoLinkTooBig => 'Esa imagen es demasiado grande. Prueba con una más pequeña.';

  @override
  String get planning_photoLinkBlockRemoved => 'Este bloque de fotos se eliminó.';

  @override
  String get planning_photoLinkStillWorking => 'Aún se está obteniendo. Aparecerá aquí si funciona.';

  @override
  String get planning_photoLinkNoImage => 'No se encontró una imagen en ese enlace. Prueba con la dirección de la propia imagen.';

  @override
  String get planning_photoLinkFailed => 'No se pudo añadir esa foto ahora mismo. Inténtalo de nuevo en un momento.';

  @override
  String get planning_dateIdeaSection_outdoors => 'Aire libre y naturaleza';

  @override
  String get planning_dateIdeaSection_active => 'Activo y deportivo';

  @override
  String get planning_dateIdeaSection_games => 'Juegos y diversión';

  @override
  String get planning_dateIdeaSection_home => 'Acogedor en casa';

  @override
  String get planning_dateIdeaSection_creative => 'Creativo';

  @override
  String get planning_dateIdeaSection_food => 'Comida y bebida';

  @override
  String get planning_dateIdeaSection_culture => 'Cultura y aprendizaje';

  @override
  String get planning_dateIdeaSection_relax => 'Relax y mimos';

  @override
  String get planning_dateIdeaSection_adventure => 'Aventuras y salidas';

  @override
  String get planning_dateIdeaFilter_free => 'Gratis';

  @override
  String get planning_dateIdeaFilter_atHome => 'En casa';

  @override
  String get planning_dateIdeaFilter_daytime => 'De día';

  @override
  String get planning_dateIdeaFilter_evening => 'Por la noche';

  @override
  String get planning_dateIdeaFilter_rainyDay => 'Día de lluvia';

  @override
  String get planning_recentLoadingMore => 'Cargando más';

  @override
  String get planning_shopNew => 'Nuevo';

  @override
  String get planning_shopLoadingList => 'Cargando lista';

  @override
  String get planning_shopTitleFallback => 'Lista de compras';

  @override
  String get planning_shopAllTicked => 'Todo está marcado.';

  @override
  String get planning_shopAddItem => 'Añadir elemento';

  @override
  String get planning_shopAddItemHint => 'Leche';

  @override
  String planning_shopEstimatedTotal(String amount) {
    return 'Total estimado $amount';
  }

  @override
  String get planning_shopDone => 'Compras terminadas';

  @override
  String get planning_shopNothingLogged => 'No se registró nada. Inténtalo de nuevo.';

  @override
  String planning_shopLogged(String amount, String plan) {
    return 'Se registró $amount en $plan';
  }

  @override
  String get planning_shopThisPlan => 'este plan';

  @override
  String get planning_shopOffline => 'Estás sin conexión. La compra sigue abierta hasta que vuelvas.';
}
