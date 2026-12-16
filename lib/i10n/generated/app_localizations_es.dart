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
  String get translator_registerGentle => 'Gentle (NVC)';

  @override
  String get translator_registerPlain => 'Plain words';

  @override
  String get translator_close => 'Close';

  @override
  String get translator_finding => 'Finding a better way to say this...';

  @override
  String get translator_findingHint => 'This usually takes a moment.';

  @override
  String get translator_rewriteFailed => 'Couldn\'t rewrite. Please try again.';

  @override
  String get translator_tryAgain => 'Try again';

  @override
  String get translator_whatYouWrote => 'What you wrote';

  @override
  String get translator_oneWay => 'One way to say this';

  @override
  String get translator_suggestionNote => 'This rewrite is a suggestion — it may not capture your exact meaning. Trust your instinct.';

  @override
  String get translator_sendMine => 'Send mine';

  @override
  String get translator_sendThis => 'Send this';

  @override
  String get translator_editThis => 'Edit this';

  @override
  String get translator_helpMeSay => 'Help me say this';

  @override
  String translator_underlyingNeed(String need) {
    return 'Underlying need: $need';
  }

  @override
  String get translator_limitReached => 'You\'ve used the translator a lot today. Try again tomorrow.';

  @override
  String get translator_need_respect => 'to be heard';

  @override
  String get translator_need_fairness => 'to feel fairly treated';

  @override
  String get translator_need_affection => 'to feel valued';

  @override
  String get translator_need_security => 'to feel safe';

  @override
  String get translator_need_autonomy => 'to have space';

  @override
  String get translator_need_rest => 'for relief';

  @override
  String get translator_need_communal_obligation => 'to honour family and community';

  @override
  String get verdict_coFraming => 'This is a pattern, not a verdict on either of you. Citing it as evidence in an argument usually backfires — if you want to talk about it, ask, don\'t quote.';

  @override
  String get verdict_title => 'Your monthly summary';

  @override
  String get verdict_notEnoughBody => 'Keep using Attune at your own pace and this summary will become available when there is enough to ground it.';

  @override
  String get verdict_strengths => 'Strengths';

  @override
  String get verdict_watchAreas => 'Watch areas';

  @override
  String get verdict_conversationStarter => 'One conversation starter';

  @override
  String get verdict_dismiss => 'Dismiss';

  @override
  String get verdict_notEnoughTitle => 'Not enough shared data yet';

  @override
  String get verdict_startCheckIn => 'Start a check-in';

  @override
  String get verdict_preparing => 'Your summary is being prepared';

  @override
  String get verdict_preparingBody => 'Check back shortly to see the patterns reflected in your shared data.';

  @override
  String get verdict_unavailable => 'Your summary is unavailable right now.';

  @override
  String get verdict_unavailableBody => 'Try again later.';

  @override
  String get toolkit_repair1 => 'Can we start over?';

  @override
  String get toolkit_repair2 => 'I see my part in this.';

  @override
  String get toolkit_repair3 => 'That came out wrong.';

  @override
  String get toolkit_repair4 => 'I\'m on your side, even now.';

  @override
  String get toolkit_repair5 => 'Can we slow down?';

  @override
  String get toolkit_repair6 => 'I need a minute, then I\'m back.';

  @override
  String get toolkit_apologyLine => 'A promise isn\'t a repair; an action is.';

  @override
  String get toolkit_noForgivenessNote => 'An apology doesn\'t need to ask for anything back.';

  @override
  String get toolkit_selfSoothing => '[DRAFT] Do something absorbing: a walk, music, a shower. Try not to rehearse the argument.';

  @override
  String get toolkit_returnPrompt => 'Time to check back in';

  @override
  String toolkit_backIn(int minutes) {
    return 'Back in about $minutes min';
  }

  @override
  String get toolkit_need_respect => 'to feel respected';

  @override
  String get toolkit_need_fairness => 'things to feel fair';

  @override
  String get toolkit_need_affection => 'to feel cared for';

  @override
  String get toolkit_need_security => 'to feel safe with you';

  @override
  String get toolkit_need_autonomy => 'some space';

  @override
  String get toolkit_need_rest => 'some rest';

  @override
  String get toolkit_need_communal_obligation => 'to honour my family and community';

  @override
  String toolkit_apology_did(String did) {
    return 'I\'m sorry I $did.';
  }

  @override
  String toolkit_apology_cost(String cost) {
    return 'I know that $cost.';
  }

  @override
  String toolkit_apology_repair(String repair) {
    return 'To make it right, I\'ll $repair.';
  }

  @override
  String toolkit_apology_different(String different) {
    return 'Next time, I\'ll $different.';
  }

  @override
  String toolkit_start_feeling(String observation, String feeling) {
    return 'When $observation, I feel $feeling.';
  }

  @override
  String toolkit_start_need(String need) {
    return 'I need $need.';
  }

  @override
  String toolkit_start_request(String request) {
    return 'Would you $request?';
  }

  @override
  String get toolkit_hm_title => 'In a hard moment';

  @override
  String get toolkit_hm_subtitle => 'Each one only fills your message text field. Nothing sends by itself.';

  @override
  String get toolkit_hm_pause => 'Take a pause';

  @override
  String get toolkit_hm_pauseSub => 'Step back, with a time to return';

  @override
  String get toolkit_hm_repair => 'Repair';

  @override
  String get toolkit_hm_repairSub => 'A short line to soften things';

  @override
  String get toolkit_hm_apologise => 'Help me apologise';

  @override
  String get toolkit_hm_apologiseSub => 'In your own words';

  @override
  String get toolkit_hm_start => 'Start a conversation';

  @override
  String get toolkit_hm_startSub => 'What happened, how it felt, what you need';

  @override
  String get toolkit_sendFailed => 'Couldn\'t send it. Try again.';

  @override
  String get toolkit_pauseTitle => 'Take a pause';

  @override
  String get toolkit_pauseSubtitle => 'Only you see the timer.';

  @override
  String get toolkit_send => 'Send';

  @override
  String get toolkit_endNow => 'End now';

  @override
  String get toolkit_notNow => 'Not now';

  @override
  String get toolkit_start_subtitle => 'What happened, not who they are.';

  @override
  String get toolkit_start_whatHappened => 'What happened';

  @override
  String get toolkit_start_howFelt => 'How it felt';

  @override
  String get toolkit_start_whatNeed => 'What I need';

  @override
  String get toolkit_start_whatAsking => 'What I am asking';

  @override
  String get toolkit_addToMessage => 'Add to message';

  @override
  String get toolkit_apology_whatDid => 'What I did';

  @override
  String get toolkit_apology_whatCost => 'What it cost you';

  @override
  String get toolkit_apology_whatRepair => 'What I\'ll do to repair it';

  @override
  String get toolkit_apology_whatDifferent => 'One thing I\'ll do differently';

  @override
  String get toolkit_more => 'More';

  @override
  String get toolkit_outsidePerspective => 'A trained outside perspective';

  @override
  String get toolkit_start_whenPrefix => 'When ';

  @override
  String get toolkit_start_feelPrefix => 'I feel ';

  @override
  String get toolkit_start_wouldYouPrefix => 'Would you ';

  @override
  String get toolkit_apology_didPrefix => 'I\'m sorry I ';

  @override
  String get toolkit_apology_costPrefix => 'I know that ';

  @override
  String get toolkit_apology_repairPrefix => 'To make it right, I\'ll ';

  @override
  String get toolkit_apology_differentPrefix => 'Next time, I\'ll ';

  @override
  String get community_vs => 'vs';

  @override
  String get community_entrySubtitle => 'See what other couples are asking';

  @override
  String get community_typeThisOrThat => 'This or That';

  @override
  String get community_typeTruth => 'Truth';

  @override
  String get community_typeDare => 'Dare';

  @override
  String get community_filterAll => 'All';

  @override
  String get community_filterConnecting => 'Connecting';

  @override
  String get community_filterRomantic => 'Romantic';

  @override
  String get community_filterPlayful => 'Playful';

  @override
  String get community_filterSpicy => 'Spicy';

  @override
  String get community_toneConnecting => '💙 Connecting';

  @override
  String get community_toneRomantic => '❤️ Romantic';

  @override
  String get community_tonePlayful => '😄 Playful';

  @override
  String get community_toneSpicy => '🔥 Spicy';

  @override
  String get community_toneIntimate => '🌙 Intimate';

  @override
  String community_loadFailed(String error) {
    return 'Failed to load community questions: $error';
  }

  @override
  String get community_title => 'Community questions';

  @override
  String get community_search => 'Search questions...';

  @override
  String get community_emptyTitle => 'No community questions yet';

  @override
  String get community_emptyBody => 'Browse our featured collection\nor share your own question.';

  @override
  String get community_browseFeatured => 'Browse featured';

  @override
  String get community_createQuestion => 'Create and share a question';

  @override
  String community_saveFailed(String error) {
    return 'Failed to save: $error';
  }

  @override
  String get community_reportTitle => 'Report question';

  @override
  String get community_reportWhy => 'Why are you reporting this question?';

  @override
  String get community_cancel => 'Cancel';

  @override
  String get community_reportThanks => 'Thank you for reporting. We will review it.';

  @override
  String get community_reasonInappropriate => 'Inappropriate';

  @override
  String get community_reasonOffensive => 'Offensive';

  @override
  String get community_report => 'Report';

  @override
  String community_usedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '1 time',
    );
    return 'Used $_temp0';
  }

  @override
  String get community_saved => '✓ Saved';

  @override
  String get community_save => 'Save →';

  @override
  String get subscriptions_couplesTitle => 'Go deeper together';

  @override
  String get subscriptions_soloTitle => 'More for you';

  @override
  String get subscriptions_couplesWhat => '36 Questions, AI insights and sessions, Pulse history, more packs';

  @override
  String subscriptions_couplesCovers(String couple) {
    return 'One plan covers $couple';
  }

  @override
  String get subscriptions_soloWhat => 'Journal reflections and your own Pulse history';

  @override
  String subscriptions_soloJustYou(String couple) {
    return 'Just for you — $couple features need Couples';
  }

  @override
  String subscriptions_trialLine(String date) {
    return 'You\'re on your free month until $date. Subscribing now starts your plan today.';
  }

  @override
  String subscriptions_annualPrice(String price) {
    return '$price / year';
  }

  @override
  String subscriptions_monthlyPrice(String price) {
    return '$price / month';
  }

  @override
  String subscriptions_coveredBy(String name, String couple) {
    return '$name already covers $couple.';
  }

  @override
  String get subscriptions_upgradeLine => 'Your Solo time left counts toward it.';

  @override
  String get subscriptions_unavailable => 'Plans aren\'t available on this build.';

  @override
  String get subscriptions_loadFailed => 'Plans couldn\'t load. Try again in a moment.';

  @override
  String get subscriptions_retry => 'Try again';

  @override
  String get subscriptions_restore => 'Restore purchases';

  @override
  String get subscriptions_terms => 'Terms';

  @override
  String get subscriptions_privacy => 'Privacy';

  @override
  String get subscriptions_purchased => 'You\'re all set.';

  @override
  String get subscriptions_pending => 'We\'ll unlock it as soon as the store confirms.';

  @override
  String get subscriptions_failed => 'That didn\'t go through. If you were charged, it will show here shortly.';

  @override
  String get subscriptions_restored => 'Restored.';

  @override
  String get subscriptions_nothingToRestore => 'No purchases found for this account.';

  @override
  String get subscriptions_restoreFailed => 'Couldn\'t restore right now. Try again in a moment.';

  @override
  String get subscriptions_alreadyHaveCouples => 'You already have Couples.';

  @override
  String get subscriptions_alreadyHaveSolo => 'You already have Solo.';

  @override
  String subscriptions_otherStorePlay(String plan) {
    return 'Your $plan plan is billed by Google Play. Cancel it there so you don\'t pay for both.';
  }

  @override
  String subscriptions_otherStoreApple(String plan) {
    return 'Your $plan plan is billed by the App Store. Cancel it there so you don\'t pay for both.';
  }

  @override
  String get subscriptions_planCouples => 'Couples';

  @override
  String get subscriptions_planSolo => 'Solo';

  @override
  String get subscriptions_planFree => 'Free';

  @override
  String get subscriptions_plusName => 'Plus';

  @override
  String subscriptions_plusFeature(String feature) {
    return '$feature, Plus feature';
  }

  @override
  String get subscriptions_partOfPlus => 'This is part of Plus.';

  @override
  String get subscriptions_yourPartner => 'Your partner';

  @override
  String get subscriptions_yourPartnerLower => 'your partner';

  @override
  String subscriptions_rowTrial(String date) {
    return 'Couples — free month until $date';
  }

  @override
  String subscriptions_rowCovered(String name) {
    return 'Couples — covered by $name';
  }

  @override
  String get subscriptions_paymentProblem => 'There\'s a problem with your payment. Your plan stays on while the store retries.';

  @override
  String subscriptions_redundant(String partner, String couple) {
    return '$partner\'s plan already covers $couple, so yours isn\'t needed right now. Attune can\'t cancel it for you — you can in your store settings. The time already paid can\'t be refunded by Attune.';
  }

  @override
  String subscriptions_partnerCovers(String partner, String couple) {
    return '$partner\'s plan covers $couple.';
  }

  @override
  String subscriptions_planYearly(String plan) {
    return '$plan — yearly';
  }

  @override
  String subscriptions_planMonthly(String plan) {
    return '$plan — monthly';
  }

  @override
  String subscriptions_renewsOn(String date) {
    return 'Renews on $date';
  }

  @override
  String subscriptions_endsOn(String date) {
    return 'Ends on $date';
  }

  @override
  String get subscriptions_couplesForTwo => 'Your Couples plan is for two. You can switch to Solo or cancel in your store settings.';

  @override
  String subscriptions_freeMonthUntil(String date) {
    return 'Your free month runs until $date.';
  }

  @override
  String get subscriptions_onFree => 'You\'re on the free plan.';

  @override
  String get subscriptions_paused => 'Paused — your plan is still active.';

  @override
  String get subscriptions_plan => 'Plan';

  @override
  String subscriptions_deleteNotice(String plan) {
    return 'Deleting your account doesn\'t cancel your $plan plan — the store keeps charging until you cancel it.';
  }

  @override
  String get subscriptions_manage => 'Manage subscription';

  @override
  String get subscriptions_manageGooglePlay => 'Manage in Google Play';

  @override
  String get subscriptions_manageAppStore => 'Manage in the App Store';

  @override
  String get subscriptions_switchToSolo => 'Switch to Solo';

  @override
  String get subscriptions_seePlans => 'See plans';

  @override
  String get subscriptions_loadingPlan => 'Loading your plan';

  @override
  String get subscriptions_loadingPlans => 'Loading plans';

  @override
  String get subscriptions_seeSolo => 'See Solo';

  @override
  String get subscriptions_manageYourPlan => 'Manage your plan';

  @override
  String get subscriptions_dismiss => 'Dismiss';

  @override
  String get help_signing_in_title => 'Signing in';

  @override
  String get help_signing_in_subtitle => 'Codes, numbers and being signed out';

  @override
  String get help_signing_in_q1 => 'My code hasn\'t arrived';

  @override
  String get help_signing_in_a1 => 'Check that the country and number are right, and that your phone has signal. When the countdown ends, tap \"Send a new code\". If WhatsApp is offered for your number, you can have the code sent there instead.';

  @override
  String get help_signing_in_q2 => 'It says my code is wrong';

  @override
  String get help_signing_in_a2 => 'Use the newest code: asking for a new one replaces the one before. Check the number above the boxes too; \"Wrong number? Change it\" is under them.';

  @override
  String get help_signing_in_q3 => 'I\'ve changed my phone number';

  @override
  String get help_signing_in_a3 => 'You sign in with the number your account has, so contact support before you lose the old one if you can. We\'ll need to be sure the account is yours, and a date of birth on its own is never enough.';

  @override
  String get help_signing_in_q4 => 'Why was I signed out?';

  @override
  String get help_signing_in_a4 => 'Your session may have ended, or the phone may have been signed out from another one (\"Where you\'re signed in\"). Sign in with the same number and your account is as you left it.';

  @override
  String get help_signing_in_q5 => 'It says my account is on hold';

  @override
  String get help_signing_in_a5 => 'Sometimes we need to check an account before it can be used. If you think it\'s a mistake, contact support. A held account can still download its data or be deleted.';

  @override
  String get help_signing_in_q6 => 'It says Attune is for adults, but I am one';

  @override
  String get help_signing_in_a6 => 'Attune is for people of 18 and over. If you entered the wrong date of birth, contact support.';

  @override
  String get help_account_title => 'Your account';

  @override
  String get help_account_subtitle => 'Your details, a break, or leaving';

  @override
  String get help_account_q1 => 'How do I change my name or photo?';

  @override
  String get help_account_a1 => 'Settings, then your profile.';

  @override
  String get help_account_q2 => 'My date of birth is wrong';

  @override
  String get help_account_a2 => 'Settings, then Date of birth. You can fix it once, in the first days after you join; after that, contact support. Other people only ever see your age.';

  @override
  String get help_account_q3 => 'Can I take a break without deleting my account?';

  @override
  String get help_account_a3 => 'Yes. You can pause a shared space, log out, or turn off chat notifications. None of these delete anything.';

  @override
  String get help_account_q4 => 'How do I delete my account?';

  @override
  String get help_account_a4 => 'Settings, at the bottom: Delete account. It\'s permanent, so download your data first if you\'d like a copy.';

  @override
  String get help_partner_title => 'Linking with your partner';

  @override
  String get help_partner_subtitle => 'Invites and codes';

  @override
  String get help_partner_q1 => 'How do I invite my partner?';

  @override
  String get help_partner_a1 => 'Open the Chat tab and share your invite link or code. When they join with it, your private space opens.';

  @override
  String get help_partner_q2 => 'My partner\'s code doesn\'t work';

  @override
  String get help_partner_a2 => 'Codes have 6 letters and numbers. Check it with the person who sent it. A code stops working once it has been used or has run out, so ask them for a new one.';

  @override
  String get help_partner_q3 => 'My partner joined but I still see the invite';

  @override
  String get help_partner_a3 => 'Close Attune fully and open it again with an internet connection. If it still shows the invite, check that they used your newest code.';

  @override
  String get help_chat_title => 'Chat and messages';

  @override
  String get help_chat_subtitle => 'Sending, reading and privacy in your chat';

  @override
  String get help_notifications_title => 'Notifications';

  @override
  String get help_notifications_subtitle => 'Getting them, and what they say';

  @override
  String get help_notifications_q1 => 'I\'m not getting notifications';

  @override
  String get help_notifications_a1 => 'Open Settings, then Notifications. Check that they are on for this phone and that chat notifications are on. A focus mode or battery saver on your phone can also hold them back.';

  @override
  String get help_notifications_q2 => 'Can a notification show what my partner wrote?';

  @override
  String get help_notifications_a2 => 'Only if you turn on \"Show message previews\" in Settings, then Notifications. Otherwise it says only that there is a new message.';

  @override
  String get help_privacy_title => 'Privacy and safety';

  @override
  String get help_privacy_subtitle => 'Who sees what, and staying safe';

  @override
  String get help_dating_title => 'Dating';

  @override
  String get help_dating_subtitle => 'Introductions, matches and your profile';

  @override
  String get help_together_title => 'Plans, journal and games';

  @override
  String get help_together_subtitle => 'The things you do together';

  @override
  String get help_yourself_title => 'Just for you';

  @override
  String get help_yourself_subtitle => 'Your journal, quizzes and Healing';

  @override
  String get help_not_working_title => 'Something isn\'t working';

  @override
  String get help_not_working_subtitle => 'Slow, stuck or not loading';

  @override
  String get help_not_working_q1 => 'A screen is stuck or will not load';

  @override
  String get help_not_working_a1 => 'Check your internet, then close Attune fully and open it again. Make sure you have the newest version.';

  @override
  String get help_not_working_q2 => 'Will I lose anything if I reinstall?';

  @override
  String get help_not_working_a2 => 'What is already sent or saved is kept with your account. Drafts and anything still waiting to send on that phone can be lost, so let them finish first.';

  @override
  String get help_not_working_q3 => 'How do I report a problem?';

  @override
  String get help_not_working_a3 => 'Settings, then Send feedback, and choose \"Write to us\". Tell us what you did and what happened.';

  @override
  String get help_survey_working_veryWell => 'Very well';

  @override
  String get help_survey_working_well => 'Well';

  @override
  String get help_survey_working_okay => 'It\'s okay';

  @override
  String get help_survey_working_notWell => 'Not very well';

  @override
  String get help_survey_working_badly => 'Badly';

  @override
  String get help_survey_withoutIt_very => 'Very disappointed';

  @override
  String get help_survey_withoutIt_somewhat => 'A little disappointed';

  @override
  String get help_survey_withoutIt_not => 'I wouldn\'t mind';

  @override
  String get help_survey_feature_chat => 'Chat';

  @override
  String get help_survey_feature_stories => 'Stories';

  @override
  String get help_survey_feature_plans => 'Calendar and reminders';

  @override
  String get help_survey_feature_couplesJournal => 'Couples journal';

  @override
  String get help_survey_feature_map => 'Map';

  @override
  String get help_survey_feature_games => 'Games';

  @override
  String get help_survey_feature_pulse => 'Pulse';

  @override
  String get help_survey_feature_aiHelp => 'Ask Attune';

  @override
  String get help_survey_feature_dating => 'Dating';

  @override
  String get help_survey_feature_quizzes => 'Quizzes';

  @override
  String get help_survey_feature_reflection => 'Reflection journal';

  @override
  String get help_survey_feature_healing => 'Healing';

  @override
  String get help_survey_feature_opinions => 'Opinions';

  @override
  String get help_survey_feature_other => 'Something else';

  @override
  String get help_survey_why_hardToFind => 'It\'s hard to find';

  @override
  String get help_survey_why_confusing => 'It\'s confusing';

  @override
  String get help_survey_why_slowOrBroken => 'It\'s slow, or doesn\'t work';

  @override
  String get help_survey_why_notNeeded => 'I don\'t need it';

  @override
  String get help_survey_why_uncomfortable => 'It makes me uncomfortable';

  @override
  String get help_survey_why_missing => 'It\'s missing something';

  @override
  String get help_feedback_notRead => 'Feedback isn\'t read straight away. If you need help now, open support.';

  @override
  String get help_feedback_thanksLine => 'Thank you. A person on our team reads every one.';

  @override
  String get help_feedback_writeHint => 'Please leave out private messages and other people\'s details. We can\'t reply from here; for an answer, use Help.';

  @override
  String get help_survey_it => 'it';

  @override
  String help_survey_q_leastWhy(String feature) {
    return 'What puts you off $feature?';
  }

  @override
  String help_survey_questionOf(int number, int total, String title) {
    return 'Question $number of $total. $title';
  }

  @override
  String help_survey_chooseUpTo(int count) {
    return 'Choose up to $count.';
  }

  @override
  String help_survey_outOf10(int number) {
    return '$number out of 10';
  }

  @override
  String get help_feedback_notInStore => 'Attune isn\'t in the store yet. Thank you for wanting to rate it.';

  @override
  String get help_feedback_rate => 'Rate Attune';

  @override
  String get help_feedback_rateSub => 'In the App Store or Google Play';

  @override
  String get help_feedback_survey => 'Take a short survey';

  @override
  String get help_feedback_surveySub => 'About two minutes, and you can skip anything';

  @override
  String get help_feedback_write => 'Write to us';

  @override
  String get help_feedback_writeSub => 'A suggestion, or something that went wrong';

  @override
  String get help_feedback_title => 'Send feedback';

  @override
  String get help_feedback_openSupport => 'Open support';

  @override
  String get help_feedback_limit => 'You\'ve sent a lot today. Please try again tomorrow.';

  @override
  String get help_feedback_invalid => 'We couldn\'t send that. Try writing it differently.';

  @override
  String get help_feedback_failed => 'We couldn\'t send that. Check your connection and try again.';

  @override
  String get help_feedback_thanks => 'Thank you';

  @override
  String get help_feedback_thanksBody => 'A person on our team reads every one.';

  @override
  String get help_done => 'Done';

  @override
  String get help_feedback_pictureTooBig => 'That picture is too big. Try another.';

  @override
  String get help_feedback_hintSuggestion => 'What would make Attune better?';

  @override
  String get help_feedback_hintProblem => 'What did you do, and what happened?';

  @override
  String get help_tooLong => 'That\'s a little long. Please shorten it.';

  @override
  String get help_feedback_kindSuggestion => 'A suggestion';

  @override
  String get help_feedback_kindProblem => 'Something went wrong';

  @override
  String get help_send => 'Send';

  @override
  String get help_feedback_screenshotHint => 'Optional. Leave out private messages; we delete it after 90 days.';

  @override
  String get help_feedback_addScreenshot => 'Add a screenshot';

  @override
  String get help_feedback_screenshotAdded => 'Screenshot added';

  @override
  String get help_feedback_yourScreenshot => 'Your screenshot';

  @override
  String get help_feedback_remove => 'Remove';

  @override
  String get help_title => 'Help';

  @override
  String get help_search => 'What do you need help with?';

  @override
  String get help_noAnswers => 'No answers for that';

  @override
  String get help_noAnswersBody => 'Try other words, or ask us.';

  @override
  String get help_stillNeed => 'Still need help?';

  @override
  String get help_emailUs => 'Email us and a person will answer.';

  @override
  String get help_survey_answerOne => 'Answer at least one question to send it.';

  @override
  String get help_survey_leaveTitle => 'Leave the survey?';

  @override
  String get help_survey_leaveBody => 'Your answers won\'t be sent.';

  @override
  String get help_survey_leave => 'Leave';

  @override
  String get help_survey_keepGoing => 'Keep going';

  @override
  String get help_survey_q_working => 'How is Attune working for you?';

  @override
  String get help_survey_q_withoutIt => 'How would you feel if you could no longer use Attune?';

  @override
  String get help_survey_q_usesMost => 'What do you use most?';

  @override
  String get help_survey_q_likesLeast => 'What do you like least?';

  @override
  String get help_survey_q_improve => 'What needs the most improvement?';

  @override
  String get help_survey_q_improveHow => 'How could we make it better?';

  @override
  String get help_survey_q_addFeature => 'Is there anything you\'d add to Attune?';

  @override
  String get help_survey_q_recommend => 'How likely are you to recommend Attune to someone you trust?';

  @override
  String get help_survey_q_anythingElse => 'Anything else you want us to know?';

  @override
  String get help_survey_chooseAny => 'Choose any that fit.';

  @override
  String get help_survey_scaleHint => '0 is not at all likely, 10 is very likely.';

  @override
  String get help_survey_leaveOutPrivate => 'Please leave out private messages and names.';

  @override
  String get help_survey_nothing => 'Nothing, I like it all';

  @override
  String get help_survey_ownWords => 'In your own words';

  @override
  String get help_survey_leaveTooltip => 'Leave the survey';

  @override
  String get help_continue => 'Continue';

  @override
  String get help_skip => 'Skip';

  @override
  String get location_for15Minutes => 'For 15 minutes';

  @override
  String get location_for1Hour => 'For 1 hour';

  @override
  String get location_for8Hours => 'For 8 hours';

  @override
  String get location_updatedJustNow => 'Updated just now';

  @override
  String location_updatedMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes ago',
      one: '1 minute ago',
    );
    return 'Updated $_temp0';
  }

  @override
  String location_updatedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours ago',
      one: '1 hour ago',
    );
    return 'Updated $_temp0';
  }

  @override
  String location_stopFailed(String time) {
    return 'Attune couldn\'t reach the internet to stop sharing. Your partner may still see your last location until you\'re back online. Sharing stops then, or at $time at the latest.';
  }

  @override
  String location_requestTooSoon(String time) {
    return 'You asked a little while ago. You can ask again after $time.';
  }

  @override
  String get location_requestNotOpen => 'You can\'t ask where your partner is in this chat right now.';

  @override
  String get location_requestFailed => 'Your request wasn\'t sent. Check your connection and try again.';

  @override
  String get location_youAskedPartner => 'You asked your partner where they are';

  @override
  String location_youAskedName(String name) {
    return 'You asked $name where they are';
  }

  @override
  String get location_partnerWouldLikePartner => 'Your partner would like to know where you are';

  @override
  String location_partnerWouldLikeName(String name) {
    return '$name would like to know where you are';
  }

  @override
  String get location_firstUseNote => 'Share your location only because you want to. No one, including your partner, should pressure you into it. If you feel pressured or unsafe, help is here.';

  @override
  String get location_emergency => 'In an emergency, call your local emergency number. Attune is not an emergency service.';

  @override
  String get location_frequentRequestNote => 'Being asked often where you are? You never have to share.';

  @override
  String get location_accuracyOneMetre => 'Accurate to about 1 metre';

  @override
  String location_accuracyKm(String km) {
    return 'Accurate to about $km km';
  }

  @override
  String location_accuracyMetres(int metres) {
    return 'Accurate to about $metres metres';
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
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String location_clockAm(String time) {
    return '${time}am';
  }

  @override
  String location_clockPm(String time) {
    return '${time}pm';
  }

  @override
  String get location_practicallyTogether => 'Practically together';

  @override
  String location_away(String time) {
    return '$time away';
  }

  @override
  String location_awayOnFoot(String time) {
    return '$time away on foot';
  }

  @override
  String location_byRoad(String time) {
    return '$time by road';
  }

  @override
  String location_theyInCity(String city) {
    return 'They in $city';
  }

  @override
  String location_nameInCity(String name, String city) {
    return '$name in $city';
  }

  @override
  String get location_togetherToday => 'Together today';

  @override
  String get location_togetherTomorrow => 'Together tomorrow';

  @override
  String location_daysUntilTogether(int days) {
    return '$days days until you\'re together';
  }

  @override
  String location_apartForNow(String distance) {
    return '$distance apart for now';
  }

  @override
  String location_apart(String distance) {
    return '$distance apart';
  }

  @override
  String location_clockWhereTheyAre(String time) {
    return '$time where they are';
  }

  @override
  String location_clockThere(String time) {
    return '$time there';
  }

  @override
  String get location_yourPartnerLower => 'your partner';

  @override
  String get location_notifTitle => 'Sharing your location';

  @override
  String get location_notifChannel => 'Live location';

  @override
  String location_notifText(String chatName, String until) {
    return 'Sharing your location with $chatName until $until';
  }

  @override
  String location_bannerSharing(String until) {
    return 'You\'re sharing your location until $until';
  }

  @override
  String get location_stop => 'Stop';

  @override
  String location_bubbleMineUntil(String until) {
    return 'You\'re sharing live location · until $until';
  }

  @override
  String location_bubbleTheirsUntil(String name, String until) {
    return '$name is sharing live location · until $until';
  }

  @override
  String get location_bubbleEnded => 'Live location ended';

  @override
  String get location_bubbleTitle => 'Live location';

  @override
  String get location_bubbleMapMine => 'Your live location';

  @override
  String location_bubbleMapTheirs(String name) {
    return '$name\'s location';
  }

  @override
  String location_mapOf(String mapLabel) {
    return 'A map of $mapLabel';
  }

  @override
  String get location_opensInMaps => 'Opens it in Maps';

  @override
  String location_bubbleStale(String name) {
    return '$name\'s phone hasn\'t sent an update for a while, so this may not be where they are now.';
  }

  @override
  String get location_stopSharing => 'Stop sharing';

  @override
  String get location_seeSupport => 'See support options';

  @override
  String get location_dismissNote => 'Dismiss this note';

  @override
  String get location_beforeYouAsk => 'Before you ask or share';

  @override
  String get location_continue => 'Continue';

  @override
  String get location_notNow => 'Not now';

  @override
  String get location_shareMine => 'Share my location';

  @override
  String get location_shareDistance => 'Share how far apart you are';

  @override
  String get location_shareDistanceSub => 'Shows distance, never a location';

  @override
  String get location_together => 'Together';

  @override
  String get location_close => 'Close';

  @override
  String get location_addPhoto => 'Add a photo';

  @override
  String get location_photoSentNote => 'The photo will be sent with the place.';

  @override
  String get location_removePhoto => 'Remove the photo';

  @override
  String get location_photo => 'Photo';

  @override
  String get location_opensFullScreen => 'Opens it full screen';

  @override
  String location_sharedLocation(String label) {
    return 'A shared location, $label';
  }

  @override
  String location_sharedLocationNote(String label, String note) {
    return 'A shared location, $label, with a note: $note';
  }

  @override
  String location_describedPhoto(String described) {
    return '$described, and a photo';
  }

  @override
  String get location_requestTitle => 'Request location';

  @override
  String get location_requestSending => 'Sending your request';

  @override
  String location_requestSub(String name) {
    return 'Ask $name where they are. They choose whether to share';
  }

  @override
  String get location_placeNotFound => 'That place couldn\'t be found on the map. Try another one.';

  @override
  String get location_addNote => 'Add a note';

  @override
  String get location_sendPhotoFailed => 'Your location wasn\'t sent because the photo couldn\'t be uploaded. Check your connection and try again.';

  @override
  String get location_sendFailed => 'Your location wasn\'t sent. Check your connection and try again.';

  @override
  String get location_refresh => 'Find where you are again';

  @override
  String get location_preciseTab => 'Precise location';

  @override
  String get location_nearbyTab => 'Nearby places';

  @override
  String get location_whatIsShared => 'What is shared';

  @override
  String get location_backToMe => 'Go back to where you are';

  @override
  String get location_searchHint => 'Search or enter an address';

  @override
  String get location_sendThis => 'Send this location';

  @override
  String get location_sendThisSub => 'The point under the pin on the map';

  @override
  String get location_sendCurrent => 'Send your current location';

  @override
  String get location_finding => 'Finding where you are';

  @override
  String get location_notFoundNow => 'Your location couldn\'t be found just now. Tap refresh at the top to try again, or search for a place in Nearby places.';

  @override
  String get location_moveMap => 'Move the map to choose a point.';

  @override
  String get location_searchResults => 'Search results';

  @override
  String get location_searchUnavailable => 'Search isn\'t available right now. Try again in a moment.';

  @override
  String get location_keepTyping => 'Keep typing to search for a place.';

  @override
  String get location_noMatch => 'No places match that search.';

  @override
  String get location_findingNearby => 'Finding nearby places';

  @override
  String get location_nearbyUnavailable => 'Nearby places can\'t be shown right now. You can still search for a place.';

  @override
  String get location_noNearby => 'No nearby places found';

  @override
  String get location_searchOrMove => 'Search for a place, or move the map in Precise location to choose a point.';

  @override
  String get location_loadingPlaces => 'Loading places';

  @override
  String get location_serviceOff => 'Location is turned off on this phone, so your current location is not shown. You can still search for a place, or turn location on in Settings.';

  @override
  String get location_noPermission => 'Attune can\'t see where you are, so your current location is not shown. You can still search for a place, or allow location for Attune in Settings.';

  @override
  String get location_openSettings => 'Open Settings';

  @override
  String get location_explainOne => 'Only the place you choose is sent, once, when you tap send. Your partner sees it in the chat as a small map with its name and your note, and can open it in Maps.';

  @override
  String get location_explainTwo => 'Attune never shares where you are on its own, and nothing updates after you send it. Within 5 minutes of sending, you can delete the message, and its place is deleted with it. After that, it stays in the chat.';

  @override
  String get location_explainThree => 'If you choose to share your live location, your partner sees where you are as you move, for 15 minutes, 1 hour or 8 hours. Only your latest location is kept, and it is deleted when sharing stops.';

  @override
  String get location_liveNoAccess => 'Attune can\'t see where you are, so your live location can\'t be shared. To share it, allow location for Attune in Settings.';

  @override
  String get location_liveNoFix => 'Your location couldn\'t be found just now, so nothing was shared. Try again in a moment.';

  @override
  String get location_liveFailed => 'Your live location wasn\'t shared. Check your connection and try again.';

  @override
  String get location_shareLive => 'Share live location';

  @override
  String get location_shareLiveSub => 'Your partner sees where you are as you move, for as long as you choose';

  @override
  String get location_share => 'Share';

  @override
  String get location_liveExplainOne => 'Your partner sees where you are in the chat, updating as you move, until the time you choose. You can stop sharing at any time.';

  @override
  String get location_liveExplainTwo => 'Only your latest location is kept, and it is deleted when sharing stops. Sharing also stops if you turn location off or sign out.';

  @override
  String get couple_widgetNothingYet => 'Nothing to show yet';

  @override
  String couple_widgetDays(int days) {
    return '$days days';
  }

  @override
  String get couple_widgetUntilTogether => 'until you\'re together';

  @override
  String get coupleMap_widgetToggle => 'Show distance on my home screen';

  @override
  String get coupleMap_widgetToggleSub => 'No names or places. Cleared by quick exit.';

  @override
  String get coupleMap_widgetPreview => 'Your home screen shows roughly this';

  @override
  String get coupleMap_widgetHowToIos => 'Touch and hold your home screen, tap +, then find Attune';

  @override
  String get coupleMap_widgetHowToAndroid => 'Touch and hold your home screen, tap Widgets, then find Attune';

  @override
  String get coupleMap_updateFailed => 'Couldn\'t update your area. Try again.';

  @override
  String get coupleMap_noPlacesToRemove => 'No places to remove';

  @override
  String coupleMap_removedPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return 'Removed $_temp0';
  }

  @override
  String coupleMap_pausedLeft(String left) {
    return 'Paused · $left left';
  }

  @override
  String coupleMap_approximate(String place) {
    return '$place · approximate';
  }

  @override
  String get coupleMap_pinToMap => 'Pin to our map';

  @override
  String coupleMap_pinToMapSub(String sub) {
    return 'Pin to our map. $sub';
  }

  @override
  String get coupleMap_sharing => 'Sharing';

  @override
  String get coupleMap_chipOff => 'Off';

  @override
  String get coupleMap_chipPaused => 'Paused';

  @override
  String coupleMap_chipPausedFor(String left) {
    return 'Paused · $left';
  }

  @override
  String get coupleMap_chipLocationOff => 'Location is off for Attune';

  @override
  String coupleMap_chipSharingWith(String name) {
    return 'Sharing my area with $name';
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
  String get coupleMap_noticeNotSharing => 'See how far apart you are — shares your neighbourhood, never your address';

  @override
  String get coupleMap_noticeLocationOff => 'Turn on location for Attune to share your area';

  @override
  String get coupleMap_noticeJustYou => 'Just you on the map right now';

  @override
  String get coupleMap_together => 'Together';

  @override
  String coupleMap_togetherIn(String city) {
    return 'Together · $city';
  }

  @override
  String coupleMap_inCity(String city) {
    return 'in $city';
  }

  @override
  String get coupleMap_back => 'Back';

  @override
  String get coupleMap_satellite => 'Satellite view';

  @override
  String get coupleMap_mapView => 'Map view';

  @override
  String get coupleMap_storiesBoth => 'Stories: both of you';

  @override
  String get coupleMap_storiesMine => 'Stories: mine';

  @override
  String coupleMap_storiesPartner(String name) {
    return 'Stories: $name\'s';
  }

  @override
  String get coupleMap_recentre => 'Recentre on us';

  @override
  String get coupleMap_list => 'List';

  @override
  String get coupleMap_zoomIn => 'Zoom in';

  @override
  String get coupleMap_zoomOut => 'Zoom out';

  @override
  String get coupleMap_pinHint => 'Stories you pin from the camera appear here';

  @override
  String get coupleMap_pinPaused => 'Your area is paused';

  @override
  String get coupleMap_pinNearHome => 'This looks near your home area';

  @override
  String get coupleMap_pinNotFound => 'Couldn\'t find this place';

  @override
  String get coupleMap_pinAllow => 'Allow location for Attune to pin places';

  @override
  String get coupleMap_pinTurnOn => 'Turn on location to pin places';

  @override
  String get coupleMap_pinFinding => 'Finding this place…';

  @override
  String get coupleMap_asksLocation => 'Asks for location';

  @override
  String get coupleMap_opensSettings => 'Opens Settings';

  @override
  String get coupleMap_you => 'You';

  @override
  String get coupleMap_areaShared => 'Your area is shared';

  @override
  String get coupleMap_onMap => 'On the map';

  @override
  String get coupleMap_onOurMap => 'On our map';

  @override
  String get coupleMap_loadFailed => 'Couldn\'t load your map. Try again.';

  @override
  String get coupleMap_loading => 'Loading your map…';

  @override
  String coupleMap_chipSemantics(String label) {
    return 'Sharing: $label';
  }

  @override
  String get coupleMap_chipHint => 'Opens sharing settings';

  @override
  String get coupleMap_homeConfirmTitle => 'Use where you are right now as your home area?';

  @override
  String get coupleMap_homeConfirmBody => 'It stays on this phone. Pins near it start off.';

  @override
  String get coupleMap_useHere => 'Use here';

  @override
  String get coupleMap_cancel => 'Cancel';

  @override
  String get coupleMap_homeNotFound => 'Couldn\'t find where you are. Try again.';

  @override
  String get coupleMap_removeAllTitle => 'Remove all your places?';

  @override
  String get coupleMap_removeAllBody => 'Your stories stay.';

  @override
  String get coupleMap_removeAll => 'Remove all';

  @override
  String get coupleMap_untilTurnedOn => 'Until you turn it back on';

  @override
  String get coupleMap_backNextOpen => 'Then back at your next open';

  @override
  String get coupleMap_shareArea => 'Share my approximate area';

  @override
  String get coupleMap_shareAreaSub => 'Your neighbourhood, never your address. Updates when you open Attune.';

  @override
  String get coupleMap_pause1 => 'Pause for 1 hour';

  @override
  String get coupleMap_pause8 => 'Pause for 8 hours';

  @override
  String get coupleMap_pauseUntil => 'Pause until I resume';

  @override
  String get coupleMap_resume => 'Resume';

  @override
  String get coupleMap_pausedUntilResume => 'Paused until you resume';

  @override
  String get coupleMap_pauseNote => 'Pausing hides you from each other. Nobody is told.';

  @override
  String get coupleMap_warnHome => 'Warn me near home';

  @override
  String get coupleMap_warnHomeSub => 'Uses where you are now. Kept on this phone only.';

  @override
  String get coupleMap_homeSet => 'Home area set';

  @override
  String get coupleMap_homeSetSub => 'Pins near it start off';

  @override
  String get coupleMap_clearHome => 'Clear home area';

  @override
  String get coupleMap_clearHomeSub => 'Forget it on this phone';

  @override
  String get coupleMap_removeAllMine => 'Remove all my places';

  @override
  String get coupleMap_removeAllMineSub => 'Your stories stay';

  @override
  String get timeline_typeMilestone => 'Milestone';

  @override
  String get timeline_typeConflict => 'Conflict';

  @override
  String get timeline_typeHighlight => 'Highlight';

  @override
  String get timeline_typeFirst => 'First';

  @override
  String get timeline_typeAnniversary => 'Anniversary';

  @override
  String get timeline_typeWin => 'Win';

  @override
  String get timeline_logAMoment => 'Log a moment';

  @override
  String timeline_editType(String type) {
    return 'Edit $type';
  }

  @override
  String get timeline_whatHappenedTitle => 'What happened?';

  @override
  String get timeline_hintMilestone => 'e.g., Got engaged, Moved in together';

  @override
  String get timeline_hintConflict => 'e.g., Fight about plans, Disagreement about money';

  @override
  String get timeline_hintHighlight => 'e.g., Perfect date night, She made me laugh';

  @override
  String get timeline_hintFirst => 'e.g., First kiss, First trip together';

  @override
  String get timeline_hintAnniversary => 'e.g., 1 year together, Dating anniversary';

  @override
  String get timeline_hintDefault => 'Enter a title';

  @override
  String get timeline_you => 'You';

  @override
  String get timeline_partner => 'Partner';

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
      other: '$count upcoming',
      one: 'Upcoming',
    );
    return '$_temp0';
  }

  @override
  String get timeline_allMonths => 'All months';

  @override
  String get timeline_reminderFailed => 'Couldn\'t add that reminder — try again from Calendar.';

  @override
  String get timeline_chooseType => 'Choose what kind of moment it is.';

  @override
  String get timeline_giveTitle => 'Give it a title.';

  @override
  String get timeline_saveFailed => 'Couldn\'t save that moment. Please try again.';

  @override
  String get timeline_revisitTitle => 'Remind us to revisit this next year?';

  @override
  String get timeline_revisitBody => 'We\'ll nudge you both around this date each year.';

  @override
  String get timeline_revisitYes => 'Add it';

  @override
  String get timeline_revisitNo => 'Not now';

  @override
  String get timeline_whatKind => 'What kind of moment?';

  @override
  String get timeline_whenWasIt => 'When was it?';

  @override
  String get timeline_howDidItFeel => 'How did it feel?';

  @override
  String get timeline_save => 'Save';

  @override
  String get timeline_whatHappened => 'What happened';

  @override
  String get timeline_whatHappenedSub => 'A short title you\'ll both recognise. The note is just for detail.';

  @override
  String get timeline_titleLabel => 'Title';

  @override
  String get timeline_noteLabel => 'Note (optional)';

  @override
  String get timeline_noteHint => 'What happened? How did it feel?';

  @override
  String get timeline_when => 'When';

  @override
  String get timeline_whenSub => 'The day it happened. It can be years back.';

  @override
  String get timeline_dateLabel => 'Date';

  @override
  String get timeline_whoSees => 'Who sees it';

  @override
  String get timeline_whoSeesSub => 'Just for me keeps it off your partner\'s timeline. It still helps you look back.';

  @override
  String get timeline_justForMe => 'Just for me';

  @override
  String get timeline_howItFelt => 'How it felt';

  @override
  String get timeline_howItFeltSub => 'Optional. Leave it if you\'d rather not say.';

  @override
  String get timeline_notSet => 'Not set';

  @override
  String get timeline_moodDifficult => 'Difficult';

  @override
  String get timeline_moodAmazing => 'Amazing';

  @override
  String get timeline_typeScreenNote => 'Moments you log show on your shared timeline, so your partner sees them too. A conflict can be kept just for you.';

  @override
  String get timeline_loadingMonth => 'Loading this month';

  @override
  String get timeline_today => 'Today';

  @override
  String get timeline_tomorrow => 'Tomorrow';

  @override
  String timeline_emptyMonth(String monthName) {
    return 'Nothing in $monthName yet.';
  }

  @override
  String get timeline_emptyMonthSub => 'Tap + to add a moment, a reminder or a plan.';

  @override
  String timeline_thisWeek(String range) {
    return 'This week · $range';
  }

  @override
  String timeline_weekRange(int w, String range) {
    return 'Week $w · $range';
  }

  @override
  String get timeline_all => 'All';

  @override
  String timeline_week(int w) {
    return 'Week $w';
  }

  @override
  String timeline_emptyWeek(int week) {
    return 'Nothing in week $week.';
  }

  @override
  String get timeline_noRelationship => 'No active relationship found';

  @override
  String timeline_loadFailed(String error) {
    return 'Error loading calendar: $error';
  }

  @override
  String get timeline_momentSaved => 'Moment saved.';

  @override
  String get timeline_addCalendar => 'Add to the calendar';

  @override
  String get timeline_addCalendarSub => 'A time to keep: dinner at 7, the dentist, a busy afternoon';

  @override
  String get timeline_startPlan => 'Start a plan';

  @override
  String get timeline_startPlanSub => 'Lists, a budget and a countdown, in Planning';

  @override
  String get timeline_logAMomentSub => 'A milestone, conflict, highlight...';

  @override
  String get timeline_addReminder => 'Add a reminder';

  @override
  String get timeline_addReminderSub => 'Anniversary, birthday, or any date';

  @override
  String get timeline_iNoticed => 'I noticed…';

  @override
  String get timeline_iNoticedSub => 'A thank-you for something specific';

  @override
  String get timeline_shareWin => 'Share a win';

  @override
  String get timeline_shareWinSub => 'Good news, big or small';

  @override
  String timeline_addToDay(String date) {
    return 'Add to $date';
  }

  @override
  String get timeline_legendStory => 'Story';

  @override
  String get timeline_legendUpcoming => 'Upcoming';

  @override
  String get timeline_addToThisDay => 'Add to this day';

  @override
  String get timeline_whatsOn => 'What\'s on';

  @override
  String get timeline_dayEmpty => 'No moments or plans on this day.';

  @override
  String get timeline_loadingDay => 'Loading this day';

  @override
  String get timeline_loadingStories => 'Loading stories';

  @override
  String get timeline_dayStoriesFailed => 'Couldn\'t load this day\'s stories.';

  @override
  String get timeline_retry => 'Retry';

  @override
  String get timeline_monthStoriesFailed => 'Couldn\'t load this month\'s stories.';

  @override
  String get timeline_loadingMonthStories => 'Loading this month\'s stories';

  @override
  String get timeline_edit => 'Edit';

  @override
  String get timeline_delete => 'Delete';

  @override
  String get timeline_onlyYou => 'Only you can see this';

  @override
  String get timeline_mood => 'Mood:';

  @override
  String timeline_loggedBy(String loggedByName) {
    return 'Logged by: $loggedByName';
  }

  @override
  String get timeline_listEmptyTitle => 'Your relationship story starts here.';

  @override
  String get timeline_listEmptySub => 'Log your first moment — a milestone, a highlight, or even a conflict you worked through together.';

  @override
  String timeline_storiesFromDay(String label) {
    return 'Stories from this day, $label';
  }

  @override
  String get timeline_storiesWord => 'Stories';

  @override
  String get opinions_opinionWord => 'Opinion';

  @override
  String get opinions_report => 'Report';

  @override
  String get opinions_hide => 'Hide this opinion';

  @override
  String get opinions_hideSub => 'You will not see this in your feeds';

  @override
  String get opinions_mute => 'Mute this person';

  @override
  String get opinions_muteSub => 'Stop seeing their opinions';

  @override
  String get opinions_edit => 'Edit';

  @override
  String get opinions_editSub => 'Within 15 minutes of posting';

  @override
  String get opinions_copyText => 'Copy text';

  @override
  String get opinions_copied => 'Copied to clipboard';

  @override
  String get opinions_delete => 'Delete';

  @override
  String get opinions_reportThisOpinion => 'Report this opinion';

  @override
  String get opinions_reportThanks24 => 'Thank you. We will review this within 24 hours.';

  @override
  String get opinions_unavailable => 'This opinion is unavailable.';

  @override
  String get opinions_tabOpinions => 'Opinions';

  @override
  String get opinions_tabReposts => 'Reposts';

  @override
  String get opinions_tabBookmarks => 'Bookmarks';

  @override
  String get opinions_signInNeeded => 'Sign in to perform this action';

  @override
  String get opinions_following => 'Following.';

  @override
  String get opinions_unfollowFailed => 'Could not unfollow.';

  @override
  String get opinions_followFailed => 'Could not follow.';

  @override
  String get opinions_unfollow => 'Unfollow';

  @override
  String get opinions_follow => 'Follow';

  @override
  String get opinions_profileEmptyMine => 'You haven\'t posted any opinions yet';

  @override
  String get opinions_noOpinionsYet => 'No opinions yet';

  @override
  String get opinions_nothingReposted => 'Nothing reposted yet';

  @override
  String get opinions_nothingRepostedSub => 'Tap the repeat icon on any opinion to share it and keep it here.';

  @override
  String get opinions_nothingSaved => 'Nothing saved yet';

  @override
  String get opinions_nothingSavedSub => 'Tap the bookmark on any opinion to keep it here for later.';

  @override
  String get opinions_commentEditClosed => 'That comment can no longer be edited — the 15-minute window has closed.';

  @override
  String get opinions_commentLength => 'A comment must be between 1 and 5000 characters.';

  @override
  String get opinions_editSaveFailed => 'Could not save that edit.';

  @override
  String get opinions_deleteCommentTitle => 'Delete this comment?';

  @override
  String get opinions_cannotUndo => 'This cannot be undone.';

  @override
  String opinions_postCommentFailed(String e) {
    return 'Failed to post comment: $e';
  }

  @override
  String get opinions_noComments => 'No comments yet';

  @override
  String get opinions_noCommentsSub => 'What do you think? Feel free to drop your opinion';

  @override
  String get opinions_replyingTo => 'Replying to';

  @override
  String get opinions_addComment => 'Add a comment...';

  @override
  String get opinions_seeMore => 'See more';

  @override
  String get opinions_cancel => 'Cancel';

  @override
  String get opinions_saving => 'Saving…';

  @override
  String get opinions_save => 'Save';

  @override
  String get opinions_reply => 'Reply';

  @override
  String get opinions_likeFailed => 'Could not update your like.';

  @override
  String get opinions_reportThisComment => 'Report this comment';

  @override
  String get opinions_all => 'All';

  @override
  String get opinions_discoverEmptySub => 'Be the first to share your thoughts';

  @override
  String get opinions_writeFirst => 'Write your first opinion';

  @override
  String get opinions_editOpinion => 'Edit opinion';

  @override
  String get opinions_editHint => 'Say what you mean…';

  @override
  String get opinions_editRule => 'Edits are allowed within 15 minutes of posting. Edited posts show an \"edited\" label.';

  @override
  String get opinions_postEditClosed => 'That post can no longer be edited — the 15-minute window has closed.';

  @override
  String get opinions_opinionLength => 'Your opinion must be between 1 and 5000 characters.';

  @override
  String opinions_charsLeft(int remaining) {
    return '$remaining characters remaining';
  }

  @override
  String get opinions_followingLoggedOutTitle => 'No Opinions';

  @override
  String get opinions_followingLoggedOutSub => 'Log in to show opinions of people you follow';

  @override
  String get opinions_followingEmpty => 'You are not following anyone yet';

  @override
  String get opinions_followingEmptySub => 'Head to Discover to find voices you connect with';

  @override
  String get opinions_mutedTitle => 'Muted';

  @override
  String get opinions_noOneMuted => 'No one muted';

  @override
  String get opinions_noOneMutedSub => 'Mute someone from the menu on their opinion to stop seeing their posts in your feeds.';

  @override
  String opinions_mutedWhen(String mutedAt) {
    return 'Muted $mutedAt';
  }

  @override
  String get opinions_unmute => 'Unmute';

  @override
  String get opinions_unmuted => 'Unmuted. Their posts can appear again.';

  @override
  String get opinions_unmuteFailed => 'Could not unmute that person.';

  @override
  String get opinions_needPhonePost => 'Continue with phone number from Chat to post an opinion.';

  @override
  String get opinions_needPhoneQuote => 'Continue with phone number from Chat to quote opinions.';

  @override
  String opinions_postFailed(String e) {
    return 'Failed to post: $e';
  }

  @override
  String get opinions_post => 'Post';

  @override
  String get opinions_composeHint => 'What\'s on your mind?';

  @override
  String get opinions_shareHonestly => 'Share honestly';

  @override
  String get opinions_shareHonestlySub => 'Opinions are a public feed of honest thoughts about relationships and dating. Add tags so people going through the same thing can find it.';

  @override
  String get opinions_anonymous => 'Anonymous by design';

  @override
  String get opinions_anonymousSub => 'Others see only your handle and your relationship status at the time you post — never your name or photo. Keep details that could identify you or your partner out of it.';

  @override
  String get opinions_quotes => 'Quotes';

  @override
  String get opinions_engagement => 'Engagement';

  @override
  String get opinions_noQuotes => 'No quotes yet';

  @override
  String get opinions_noQuotesSub => 'When someone quotes this opinion to add their own thought, it shows up here.';

  @override
  String get opinions_noReposts => 'No reposts yet';

  @override
  String get opinions_noRepostsSub => 'When someone reposts this opinion, they show up here.';

  @override
  String get opinions_addTooltip => 'Add an opinion';

  @override
  String get opinions_tags => 'Tags';

  @override
  String get opinions_tabFollowing => 'Following';

  @override
  String get opinions_tabDiscover => 'Discover';

  @override
  String get opinions_quoteTitle => 'Quote opinion';

  @override
  String get opinions_quoteHint => 'Add your take…';

  @override
  String opinions_followingTag(String tag) {
    return 'Following #$tag.';
  }

  @override
  String get opinions_unfollowTagFailed => 'Could not unfollow that tag.';

  @override
  String get opinions_followTagFailed => 'Could not follow that tag.';

  @override
  String opinions_noTagged(String tag) {
    return 'No opinions tagged #$tag';
  }

  @override
  String get opinions_noTaggedSub => 'Tag an opinion with this when you post to start it off.';

  @override
  String get opinions_findByTag => 'Find opinions using a tag';

  @override
  String get opinions_noMatchingTag => 'No matching tag';

  @override
  String get opinions_noMatchingTagSub => 'Tags are a fixed list, so only these topics exist.';

  @override
  String get opinions_hidden => 'Hidden. You will not see this again.';

  @override
  String get opinions_hideFailed => 'Could not hide that.';

  @override
  String get opinions_muted => 'You won\'t see posts from this person anymore.';

  @override
  String get opinions_muteFailed => 'Could not mute that person.';

  @override
  String get opinions_unsaveFailed => 'Could not unsave that.';

  @override
  String get opinions_saveFailed => 'Could not save that.';

  @override
  String get opinions_repostOwn => 'You cannot repost your own opinion.';

  @override
  String get opinions_unrepostFailed => 'Could not undo that repost.';

  @override
  String get opinions_repostFailed => 'Could not repost that.';

  @override
  String get opinions_reactOwn => 'You cannot react to your own opinion.';

  @override
  String get opinions_someone => 'Someone';

  @override
  String get opinions_quotedGone => 'This opinion is no longer available';

  @override
  String opinions_followersSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' followers',
      one: ' follower',
    );
    return '$_temp0';
  }

  @override
  String opinions_commentsSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Comments',
      one: ' Comment',
    );
    return '$_temp0';
  }

  @override
  String opinions_agoWeeks(int n) {
    return '${n}w ago';
  }

  @override
  String opinions_agoDays(int n) {
    return '${n}d ago';
  }

  @override
  String opinions_agoHours(int n) {
    return '${n}h ago';
  }

  @override
  String opinions_agoMinutes(int n) {
    return '${n}m ago';
  }

  @override
  String get opinions_justNow => 'just now';

  @override
  String get opinions_reasonRealPerson => 'Identifies a real person';

  @override
  String get opinions_reasonHarmful => 'Harmful or dangerous content';

  @override
  String get opinions_reasonExplicit => 'Explicit sexual content';

  @override
  String get opinions_reasonHate => 'Hate speech or discrimination';

  @override
  String get opinions_reasonSpam => 'Spam';

  @override
  String get opinions_reasonOther => 'Other';

  @override
  String get stories_prepTooLong => 'That video is longer than a minute.';

  @override
  String get stories_prepTooShort => 'That video is too short. Hold a little longer.';

  @override
  String stories_prepCouldntPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'That photo couldn\'t be prepared. Try again.',
        'other': 'That video couldn\'t be prepared. Try again.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepNotSavedTry(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'That photo wasn\'t saved. Try again.',
        'other': 'That video wasn\'t saved. Try again.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntRead(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'That photo couldn\'t be read. Try again.',
        'other': 'That video couldn\'t be read. Try again.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntSave(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'That photo couldn\'t be saved. Try again.',
        'other': 'That video couldn\'t be saved. Try again.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_placeDropped => 'Shared without a place. We couldn\'t find where you are in time.';

  @override
  String get stories_signInToShare => 'Sign in again to share a story.';

  @override
  String get stories_couldNotPost => 'That could not be posted.';

  @override
  String stories_retryPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Couldn\'t prepare that photo. Tap Share to try again.',
        'other': 'Couldn\'t prepare that video. Tap Share to try again.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_noticePlaceDropped => 'Your story was shared without a place. We couldn\'t find where you are in time.';

  @override
  String get stories_noticeTooLong => 'Your story wasn\'t shared. That video is longer than a minute. Take a shorter one to share it.';

  @override
  String get stories_noticeTooShort => 'Your story wasn\'t shared. That video was too short. Hold a little longer next time.';

  @override
  String stories_noticePrepared(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your story wasn\'t shared. That photo couldn\'t be prepared. Take it again to share it.',
        'other': 'Your story wasn\'t shared. That video couldn\'t be prepared. Take it again to share it.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSaved(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your story wasn\'t shared. That photo wasn\'t saved. Take it again to share it.',
        'other': 'Your story wasn\'t shared. That video wasn\'t saved. Take it again to share it.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeUnreadable(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your story wasn\'t shared. That photo couldn\'t be read. Take it again to share it.',
        'other': 'Your story wasn\'t shared. That video couldn\'t be read. Take it again to share it.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSavedAfter(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your story wasn\'t shared. That photo couldn\'t be saved. Take it again to share it.',
        'other': 'Your story wasn\'t shared. That video couldn\'t be saved. Take it again to share it.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeOther(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your story wasn\'t shared. Something went wrong preparing that photo. Take it again to share it.',
        'other': 'Your story wasn\'t shared. Something went wrong preparing that video. Take it again to share it.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outMissing(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'This photo is no longer on this phone.',
        'other': 'This video is no longer on this phone.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outTooLarge(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'This photo is too large to post.',
        'other': 'This video is too large to post.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outRejected(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'This photo can\'t be posted.',
        'other': 'This video can\'t be posted.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outForbidden => 'You can\'t post to this story any more.';

  @override
  String stories_outInvalid(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'This photo couldn\'t be posted.',
        'other': 'This video couldn\'t be posted.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outSlow(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Your connection was too slow to post this photo. Try again on Wi-Fi.',
        'other': 'Your connection was too slow to post this video. Try again on Wi-Fi.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outSignIn => 'Sign in again to post your story.';

  @override
  String get stories_outDefault => 'Your story could not be posted.';

  @override
  String get stories_pendingStuck => 'Still trying to post your story. It may already have posted, so check your story.';

  @override
  String get stories_pendingWaiting => 'Waiting for a connection. Your story will post when you\'re back online.';

  @override
  String get stories_posting => 'Posting your story…';

  @override
  String get stories_ringAdd => 'Add to your story';

  @override
  String stories_ringMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Your story, $_temp0';
  }

  @override
  String stories_ringPostingCount(int posted) {
    return 'Your story, posting, $posted posted';
  }

  @override
  String get stories_ringPosting => 'Your story, posting';

  @override
  String stories_ringPartnerAllSeen(String name, int active) {
    String _temp0 = intl.Intl.pluralLogic(
      active,
      locale: localeName,
      other: '$active items',
      one: '1 item',
    );
    return '$name\'s story, $_temp0, all seen';
  }

  @override
  String stories_ringPartnerNew(String name, int fresh, int active) {
    return '$name\'s story, $fresh new of $active';
  }

  @override
  String stories_dayRingMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Your stories from this day, $_temp0';
  }

  @override
  String stories_dayRingPartner(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$name\'s stories from this day, $_temp0';
  }

  @override
  String stories_dayRingPartnerUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Your partner\'s stories from this day, $_temp0';
  }

  @override
  String get stories_ringsOffline => 'You\'re offline';

  @override
  String get stories_ringsRefreshFailed => 'Couldn\'t refresh your stories';

  @override
  String get stories_ringsLoadFailed => 'Couldn\'t load your stories';

  @override
  String get stories_ringsShowingLast => 'Showing the last ones this phone saw.';

  @override
  String get stories_ringsTryAgain => 'Try again in a moment.';

  @override
  String get stories_ringsLoadOnline => 'They\'ll load when you\'re back online.';

  @override
  String get stories_stillPosting => 'Still posting. It\'ll be here in a moment.';

  @override
  String stories_orphaned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories for a previous relationship couldn\'t be posted.',
      one: 'A story for a previous relationship couldn\'t be posted.',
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
  String get stories_pastOpenAgain => 'This space is open again. Delete these from the calendar.';

  @override
  String get stories_pastDeleteFailed => 'Couldn\'t delete. Please try again.';

  @override
  String get stories_pastDeleteOffline => 'Couldn\'t delete. Check your connection, then try again.';

  @override
  String get stories_pastTitle => 'Your stories from past chapters';

  @override
  String stories_pastSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0 only you can see and delete';
  }

  @override
  String get stories_pastIntro => 'Stories you posted in a shared space that\'s paused or has ended. Nobody can see them now. They stay until you delete them; a space that has ended is deleted, with its stories, 12 months after it closes.';

  @override
  String get stories_loadingYours => 'Loading your stories';

  @override
  String get stories_loadYoursFailed => 'Couldn\'t load your stories.';

  @override
  String get stories_tryAgain => 'Try again';

  @override
  String get stories_pastNothingLeft => 'Nothing left here.';

  @override
  String get stories_pastScreenTitle => 'Stories from past chapters';

  @override
  String get stories_pastDeleteTitle => 'Delete these stories?';

  @override
  String stories_pastDeleteCanDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return 'Your $_temp0 from this space will be deleted for good. If you want a copy, download your data first.';
  }

  @override
  String stories_pastDeleteNoDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return 'These can\'t be downloaded any more. Your $_temp0 from this space will be deleted for good.';
  }

  @override
  String get stories_delete => 'Delete';

  @override
  String get stories_pastDeleted => 'Deleted.';

  @override
  String stories_pastNotAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories are',
      one: '1 story is',
    );
    return 'Not all deleted: $_temp0 left. Try again.';
  }

  @override
  String get stories_pastDeleteOneTitle => 'Delete this story?';

  @override
  String get stories_pastDeleteOneBody => 'It will be deleted for good.';

  @override
  String stories_pastRange(String first, String last) {
    return '$first to $last';
  }

  @override
  String get stories_pastDeleting => 'Deleting…';

  @override
  String stories_pastDeleteAll(int count) {
    return 'Delete all $count';
  }

  @override
  String get stories_pastDeletingSem => 'Deleting your stories';

  @override
  String stories_pastDeleteAllSem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return 'Delete all $_temp0';
  }

  @override
  String get stories_hideThem => 'Hide them';

  @override
  String get stories_seeThem => 'See them';

  @override
  String get stories_couldntLoadThem => 'Couldn\'t load them.';

  @override
  String get stories_video => 'Video';

  @override
  String get stories_photo => 'Photo';

  @override
  String get stories_deleting => 'Deleting';

  @override
  String stories_pastDeleteItem(String kind, String date) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'video': 'Delete the video from $date',
        'other': 'Delete the photo from $date',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_chapterPaused => 'A paused space';

  @override
  String get stories_chapterClosed => 'A space that closed';

  @override
  String stories_chapterEnded(String date) {
    return 'A space that ended on $date';
  }

  @override
  String stories_discardTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Discard this photo?',
        'other': 'Discard this video?',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_discardBody => 'It hasn\'t been shared.';

  @override
  String get stories_keep => 'Keep';

  @override
  String get stories_discard => 'Discard';

  @override
  String get stories_camSaveFailed => 'That could not be saved. Try again.';

  @override
  String get stories_replyStillHere => 'That story is no longer available. Your reply is still here.';

  @override
  String stories_progressOf(int current, int total) {
    return 'Story $current of $total';
  }

  @override
  String get stories_paused => 'Paused';

  @override
  String get stories_playing => 'Playing';

  @override
  String get stories_deleteStoryTitle => 'Delete this story?';

  @override
  String get stories_deleteStoryBody => 'This removes it from the reel and the calendar permanently. This cannot be undone.';

  @override
  String get stories_cancel => 'Cancel';

  @override
  String get stories_deleteFailed => 'Could not delete this story.';

  @override
  String get stories_removePlaceTitle => 'Remove from our map?';

  @override
  String get stories_removePlaceBody => 'The story stays. Its place is removed for good.';

  @override
  String get stories_remove => 'Remove';

  @override
  String get stories_removePlaceFailed => 'Couldn\'t remove the place. Try again.';

  @override
  String get stories_replySent => 'Reply sent';

  @override
  String get stories_replyFailed => 'Could not send your reply.';

  @override
  String get stories_you => 'You';

  @override
  String get stories_partner => 'Partner';

  @override
  String get stories_removeFromMap => 'Remove from map';

  @override
  String get stories_deleteStory => 'Delete this story';

  @override
  String get stories_closeStory => 'Close story';

  @override
  String get stories_replyHint => 'Reply to story...';

  @override
  String get stories_sendReply => 'Send reply';

  @override
  String get stories_viewer => 'Story viewer';

  @override
  String get stories_viewerHintIos => 'Swipe up or right for the next story, swipe down or left for the previous one. To pause or play, use the Pause story action.';

  @override
  String get stories_viewerHintOther => 'Swipe up or right for the next story, swipe down or left for the previous one. Double-tap and hold to pause or play.';

  @override
  String get stories_playStory => 'Play story';

  @override
  String get stories_pauseStory => 'Pause story';

  @override
  String get stories_loadStoryFailed => 'Couldn\'t load this story.';

  @override
  String get stories_retry => 'Retry';

  @override
  String get stories_next => 'Next';

  @override
  String get stories_noneToShow => 'No stories to show.';

  @override
  String get stories_alreadyPosted => 'It has already posted. You can delete it from your story.';

  @override
  String get stories_mayHavePosted => 'It may already have posted — check your story.';

  @override
  String get stories_discardStuckBody => 'It may already have posted. Check your story first. If it hasn\'t, it can\'t be recovered.';

  @override
  String get stories_cancelStoryTitle => 'Cancel this story?';

  @override
  String get stories_cancelStoryBody => 'It hasn\'t been posted yet.';

  @override
  String get stories_keepPosting => 'Keep posting';

  @override
  String get stories_cancelStory => 'Cancel story';

  @override
  String get stories_discardNotPosted => 'It hasn\'t been posted, and it can\'t be recovered.';

  @override
  String get stories_discardOneTitle => 'Discard this story?';

  @override
  String get stories_discardManyTitle => 'Discard these stories?';

  @override
  String get stories_discardManyBody => 'They haven\'t been posted, and they can\'t be recovered.';

  @override
  String get stories_justNow => 'Just now';

  @override
  String stories_minutesShort(int n) {
    return '${n}m';
  }

  @override
  String stories_hoursShort(int n) {
    return '${n}h';
  }

  @override
  String get stories_seen => 'Seen';

  @override
  String stories_seenBy(String name) {
    return 'Seen by $name';
  }

  @override
  String get stories_reviewPhoto => 'Your photo, not shared yet';

  @override
  String get stories_reviewVideo => 'Your video, not shared yet';

  @override
  String get stories_retake => 'Retake';

  @override
  String get stories_share => 'Share';

  @override
  String get stories_sharing => 'Sharing…';

  @override
  String stories_spokenPostedDateTime(String date, String time) {
    return 'posted $date at $time';
  }

  @override
  String stories_spokenPostedAt(String time) {
    return 'posted at $time';
  }

  @override
  String get stories_spokenJustNow => 'just now';

  @override
  String stories_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String stories_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get stories_ok => 'OK';

  @override
  String get ai_ideas => 'Ideas';

  @override
  String get ai_nearby => 'Nearby';

  @override
  String get ai_justMe => 'Just me';

  @override
  String get ai_bothOfUs => 'Both of us';

  @override
  String get ai_start => 'Start';

  @override
  String get ai_approveAndStart => 'Approve and start';

  @override
  String get ai_reviewAgain => 'Review again';

  @override
  String get ai_checkAgain => 'Check again';

  @override
  String get ai_shareToChat => 'Share to chat';

  @override
  String get ai_shareWithPartner => 'Share with your partner';

  @override
  String get ai_discard => 'Discard';

  @override
  String get ai_endSession => 'End session';

  @override
  String get ai_includeRecent => 'Include recent messages';

  @override
  String get ai_shortened => 'Shortened';

  @override
  String get ai_waitingPartnerApprove => 'Waiting for your partner to approve.';

  @override
  String get ai_contextChanged => 'The context changed. Review it again before starting.';

  @override
  String get ai_emptyTranscript => 'Nothing here yet. Ask for something below.';

  @override
  String get ai_sessionEnded => 'This session has ended.';

  @override
  String get ai_sessionsUnavailable => 'Sessions are not available right now.';

  @override
  String get ai_genericRedirect => 'I can help with ideas or places nearby. Want to try one of those?';

  @override
  String get ai_supportResources => 'Support resources';

  @override
  String get ai_ok => 'OK';

  @override
  String get ai_whatKind => 'What kind?';

  @override
  String get ai_whoCanSee => 'Who can see it?';

  @override
  String get ai_reviewWhatAttuneSees => 'Review what Attune will see';

  @override
  String get ai_onlyYouCanSee => 'Only you can see this';

  @override
  String get ai_askForSomething => 'Ask for something';

  @override
  String get ai_draftExpired => 'This suggestion expired — ask again';

  @override
  String get ai_nearbyDisclosure => 'Attune will use your approximate location to suggest nearby places. This is only used for this request and is not stored.';

  @override
  String get ai_allow => 'Allow';

  @override
  String get ai_anythingSpecific => 'Anything specific? (optional)';

  @override
  String get ai_ideasHint => 'e.g. something low-key, indoors';

  @override
  String get ai_generate => 'Generate';

  @override
  String get ai_privatePreview => 'Private preview — only you can see this';

  @override
  String get ai_shareInChat => 'Share in chat';

  @override
  String get ai_editAsMine => 'Edit as my message';

  @override
  String get ai_close => 'Close';

  @override
  String get ai_getIdeas => 'Get ideas';

  @override
  String get ai_uncertaintyFraming => 'Attune cannot know what your partner meant. These are possible readings, not an answer.';

  @override
  String get ai_cannotReadMessage => 'Attune can\'t offer a read on this message.';

  @override
  String get ai_understandFooter => 'These are guesses from the words alone. Only they know what they meant. If this is about trust, a trained outside perspective helps more than a reading.';

  @override
  String get ai_possibleWaysToRead => 'Possible ways to read this';

  @override
  String get ai_readCleared => 'This read was cleared when you left Attune, to keep it private.';

  @override
  String get ai_readItAgain => 'Read it again';

  @override
  String get ai_possibleReadings => 'Possible readings';

  @override
  String get ai_youCouldSay => 'You could say';

  @override
  String get ai_safetyResources => 'Safety Resources';

  @override
  String get ai_trainedPerspective => 'A trained outside perspective';

  @override
  String get ai_shippedSafetyLine => 'If something does not feel safe, these contacts and planning resources may be useful.';

  @override
  String get ai_boundaryLine => 'A no is complete on its own. If you want to understand more, ask them when you\'re both calm.';

  @override
  String get ai_seeSupportOptions => 'See support options';

  @override
  String get ai_partnerStruggling => 'When your partner is struggling';

  @override
  String get ai_supporterDraft => '[DRAFT] If they might be in danger right now, call your local emergency number or stay with them and get help.';

  @override
  String get ai_writerDraft => '[DRAFT] It sounds like you\'re going through something hard. You don\'t have to handle it alone.';

  @override
  String get ai_askAttune => 'Ask Attune';

  @override
  String get ai_askLoadError => 'Couldn\'t load Ask Attune right now.';

  @override
  String get ai_bothMustAgree => 'Both partners must agree before either can use Ask Attune.';

  @override
  String get ai_reviewContinue => 'Review & continue';

  @override
  String get ai_waitingPartnerConsent => 'Waiting for your partner\'s consent';

  @override
  String get ai_getIdeasSubtitle => 'Create suggestions you can preview and choose to share.';

  @override
  String get ai_possibleWaysSubtitle => 'Private to you. Attune cannot know what your partner meant.';

  @override
  String get ai_ideasSubtitle => 'Brainstorm date themes, activities, gifts.';

  @override
  String get ai_nearbySubtitle => 'Find real places around a location you choose.';

  @override
  String get ai_consentTitle => 'AI assistance';

  @override
  String get ai_consentLoadError => 'Couldn\'t load AI assistance settings right now.';

  @override
  String get ai_consentRecordError => 'Couldn\'t record your consent. Please try again.';

  @override
  String get ai_consentWithdrawError => 'Couldn\'t withdraw consent. Please try again.';

  @override
  String get ai_withdrawTitle => 'Withdraw AI assistance consent?';

  @override
  String get ai_withdrawMessage => 'Neither you nor your partner will be able to use Ask Attune until consent is granted again.';

  @override
  String get ai_withdraw => 'Withdraw';

  @override
  String get ai_cancel => 'Cancel';

  @override
  String get ai_consentDisclosure => 'Ask Attune sends the text of the message you choose, and your reply if you send one, to a third-party AI provider so it can generate ideas or a private read on a message. This text is never used to train the provider\'s models, and it is not stored by the provider beyond what is needed to return the result. Both partners in this relationship must agree before either of you can use Ask Attune on any message.';

  @override
  String ai_policyVersion(String version) {
    return 'Policy version $version';
  }

  @override
  String get ai_decline => 'Decline';

  @override
  String get ai_iUnderstand => 'I understand';

  @override
  String get ai_youGrantedConsent => 'You\'ve granted consent.';

  @override
  String get ai_withdrawConsent => 'Withdraw consent';

  @override
  String get ai_attuneSuggestion => 'Attune suggestion';

  @override
  String get ai_placesByMapbox => 'Places by Mapbox';

  @override
  String get ai_addedToPlanning => 'Added to Planning';

  @override
  String get ai_addEventToPlanning => 'Add event to Planning';

  @override
  String get ai_addTaskToPlanning => 'Add task to Planning';

  @override
  String get ai_errApprovalRequired => 'Approve the context before asking for something.';

  @override
  String get ai_errBusy => 'Already working on this — hang on.';

  @override
  String get ai_errRequestConflict => 'That request was already sent with different details.';

  @override
  String get ai_errLimitReached => 'You\'ve reached the limit for now — try again later.';

  @override
  String ai_errTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Try again in $seconds seconds.',
      one: 'Try again in 1 second.',
    );
    return '$_temp0';
  }

  @override
  String get ai_errTryAgainLater => 'Try again later.';

  @override
  String get ai_errConsentWaiting => 'Waiting for your partner\'s consent.';

  @override
  String get ai_errSessionGone => 'This session is no longer available.';

  @override
  String get ai_errContextTooLarge => 'There is too much context — turn off recent messages and try again.';

  @override
  String get ai_errOverloaded => 'Attune is busy — try again shortly.';

  @override
  String get ai_errLocationNeeded => 'Location is needed for nearby places.';

  @override
  String get ai_errLocationStale => 'That location reading is stale — try again.';

  @override
  String get ai_errRequestFailed => 'That didn\'t go through — try again.';

  @override
  String get ai_errProviderUnreachable => 'Attune couldn\'t reach its provider — try again.';

  @override
  String get ai_errResultGone => 'That result is no longer available.';

  @override
  String get ai_errInvalid => 'Something about this request was invalid.';

  @override
  String get ai_errGeneric => 'Something went wrong — try again.';

  @override
  String get ai_errLocationRequired => 'Location is required for Nearby suggestions.';

  @override
  String get ai_errNothingNearby => 'Couldn\'t find anything nearby — try again.';

  @override
  String get ai_errMessageGone => 'This message is no longer available.';

  @override
  String get ai_errCannotHelp => 'Attune can\'t help with that request.';

  @override
  String get ai_errSignIn => 'Please sign in and try again.';

  @override
  String get ai_errResultGoneTryAgain => 'This result is no longer available — try again.';

  @override
  String ai_instructionTooLong(int max) {
    return 'Keep it under $max characters';
  }
}
