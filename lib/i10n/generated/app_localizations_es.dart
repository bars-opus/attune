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
