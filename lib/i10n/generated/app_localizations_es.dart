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
