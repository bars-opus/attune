// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Nano Embryo';

  @override
  String get appDescription => 'Seu app inovador';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonLogin => 'Entrar';

  @override
  String get commonLogout => 'Sair';

  @override
  String get commonDone => 'Pronto';

  @override
  String get commonRetry => 'Tentar de novo';

  @override
  String get commonAccept => 'Aceitar';

  @override
  String get commonReject => 'Recusar';

  @override
  String get introGetStarted => 'Começar';

  @override
  String get actionsBlock => 'Bloquear usuário';

  @override
  String get actionsReport => 'Denunciar usuário';

  @override
  String get actionsSend => 'Enviar para a conversa';

  @override
  String get actionsShare => 'Compartilhar';

  @override
  String get actionsCopy => 'Copiar link';

  @override
  String get appInfoVersion => 'Versão';

  @override
  String get appInfoSupportEmail => 'E-mail de suporte';

  @override
  String get appInfoAbout => 'Amor, encontros e você, em um só lugar tranquilo.';

  @override
  String get appInfoVersionCopied => 'Versão copiada';

  @override
  String get appInfoCopyVersionHint => 'Copia a versão, para uma mensagem ao suporte';

  @override
  String get appInfoWhy => 'Por que o Attune';

  @override
  String get appInfoWhySubtitle => 'O que estamos construindo e por quê';

  @override
  String get appInfoWebsite => 'Site';

  @override
  String get appInfoLicences => 'Licenças de código aberto';

  @override
  String get appInfoLicencesSubtitle => 'Os softwares com que o Attune é feito';

  @override
  String introTitle(String appName) {
    return 'Boas-vindas ao $appName';
  }

  @override
  String get introFeature1Title => 'Veja seu progresso';

  @override
  String get introFeature1Description => 'Acompanhe seus marcos de desenvolvimento com análises e insights detalhados';

  @override
  String get introFeature2Title => 'Explore os modelos';

  @override
  String get introFeature2Description => 'Descubra componentes e telas prontos para um desenvolvimento rápido';

  @override
  String get introFeature3Title => 'Comece rápido';

  @override
  String get introFeature3Description => 'Dê o pontapé inicial no seu projeto, sem configuração e com boas práticas';

  @override
  String get appleSignIn => 'Entrar com a Apple';

  @override
  String get googleSignIn => 'Entrar com o Google';

  @override
  String get appleRegister => 'Continuar com a Apple';

  @override
  String get googleRegister => 'Continuar com o Google';

  @override
  String get emailAndPassword => 'Digite e-mail e senha';

  @override
  String get signInTitle => 'Entrar';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get legalConsentPart1 => 'Leia com atenção os ';

  @override
  String get legalConsentPart2 => 'termos e condições';

  @override
  String legalConsentPart3(String appName) {
    return ' e os demais documentos legais que regem o seu uso do $appName.';
  }

  @override
  String get emailTitle => 'E-mail';

  @override
  String get passwordTitle => 'Senha';

  @override
  String get loginEmailLabel => 'Endereço de e-mail';

  @override
  String get loginEmailHint => 'Digite seu e-mail';

  @override
  String get loginPasswordLabel => 'Senha';

  @override
  String get loginPasswordHint => 'Digite sua senha';

  @override
  String get loginForgotPasswordPart1 => 'Esqueceu sua senha? ';

  @override
  String get loginForgotPasswordPart2 => 'Toque aqui';

  @override
  String get loginForgotPasswordPart3 => ' para redefinir sua senha.';

  @override
  String get commonConfirmPasswordLabel => 'Confirmar senha';

  @override
  String get commonConfirmPasswordHint => 'Confirme sua senha';

  @override
  String get commonPasswordsDoNotMatch => 'As senhas não são iguais';

  @override
  String get commonPasswordConfirmRequired => 'Confirme sua senha';

  @override
  String commonFieldIsValid(String field) {
    return '$field é válido';
  }

  @override
  String get commonPleaseWait => 'Aguarde a conclusão da operação atual';

  @override
  String get commonUnexpectedError => 'Ocorreu um erro inesperado. Tente novamente.';

  @override
  String get commonSomethingWentWrong => 'Algo deu errado. Tente novamente.';

  @override
  String get commonEnterEmailAndRetry => 'Digite seu endereço de e-mail e tente novamente';

  @override
  String get commonLearnMore => 'Saiba mais';

  @override
  String get authSignUpVerificationSent => 'E-mail de verificação enviado! Confira sua caixa de entrada.';

  @override
  String authSignUpFailed(String error) {
    return 'Falha no cadastro: $error';
  }

  @override
  String get authForgotPasswordTitle => 'Esqueceu sua senha?';

  @override
  String get authForgotPasswordSubtitle => 'Digite seu e-mail e enviaremos um link para você redefinir sua senha.';

  @override
  String get authSendResetLink => 'Enviar link de redefinição';

  @override
  String get authBackToSignIn => 'Voltar para entrar';

  @override
  String get authUsernameScreenTitle => 'Escolha seu nome de usuário';

  @override
  String get authUsernameScreenSubtitle => 'É assim que as outras pessoas vão ver você. Você pode mudar depois.';

  @override
  String get authUsernameLabel => 'Nome de usuário';

  @override
  String get authUsernameHint => 'Digite um nome de usuário';

  @override
  String authUsernameMinLength(int min) {
    return 'O nome de usuário precisa ter pelo menos $min caracteres';
  }

  @override
  String authUsernameMaxLength(int max) {
    return 'O nome de usuário pode ter no máximo $max caracteres';
  }

  @override
  String get authUsernameFormatError => 'São permitidas apenas letras, números e sublinhados';

  @override
  String get authUsernameTaken => 'Este nome de usuário já está em uso';

  @override
  String get authUsernameCheckError => 'Não foi possível verificar se o nome de usuário está disponível. Tente novamente.';

  @override
  String get authUsernameSaveError => 'Não foi possível salvar seu nome de usuário. Tente novamente.';

  @override
  String get authUsernameSavedSuccess => 'Nome de usuário salvo!';

  @override
  String get authUpdatePasswordTitle => 'Criar nova senha';

  @override
  String get authUpdatePasswordButton => 'Atualizar senha';

  @override
  String get authUpdatePasswordSuccess => 'Senha atualizada. Entre novamente.';

  @override
  String get authPasswordResetSentTitle => 'Confira seu e-mail';

  @override
  String get authPasswordResetSentBody => 'Enviamos um link de redefinição de senha para';

  @override
  String get authPasswordResetSentNote => 'Toque no link do e-mail para definir uma nova senha. O link expira em 1 hora.';

  @override
  String get authGuestHello => 'Olá!';

  @override
  String authGuestOverview(String appName) {
    return 'Você está olhando o $appName como visitante. Entre com seu número de telefone para começar seu espaço compartilhado com seu parceiro. Leva poucos segundos.';
  }

  @override
  String authIntroTitle(String appName) {
    return 'Boas-vindas ao\n$appName';
  }

  @override
  String get authIntroSubtitle => 'Boas-vindas à plataforma que criamos para você. Aproveite e divirta-se: o melhor está por vir.';

  @override
  String get authReadLegalities => 'Ler os documentos legais';

  @override
  String get authPasswordRequired => 'Digite sua senha';

  @override
  String get authCreatingAccount => 'Criando conta...';

  @override
  String get authAccountCreatedSuccess => 'Conta criada!';

  @override
  String get authCheckEmailToConfirm => 'Confira seu e-mail para confirmar sua conta';

  @override
  String get authSigningInWithGoogle => 'Entrando com o Google...';

  @override
  String authGoogleSignInFailed(String error) {
    return 'Falha ao entrar com o Google: $error';
  }

  @override
  String get authAuthenticatingWithApple => 'Autenticando com a Apple...';

  @override
  String authAppleSignInFailed(String error) {
    return 'Falha ao entrar com a Apple: $error';
  }

  @override
  String get authSendingResetEmail => 'Enviando e-mail de redefinição...';

  @override
  String get authResetEmailSent => 'E-mail de redefinição enviado. Confira sua caixa de entrada.';

  @override
  String authPasswordResetFailed(String error) {
    return 'Falha ao redefinir a senha: $error';
  }

  @override
  String get authVerifyEmailTitle => 'Confira seu e-mail';

  @override
  String get authVerifyEmailSubtitle => 'Enviamos um link de confirmação para';

  @override
  String get authVerifyEmailNote => 'Toque no link do e-mail para verificar sua conta e continuar.';

  @override
  String get authConfirmationResent => 'E-mail de confirmação reenviado. Confira sua caixa de entrada.';

  @override
  String get authResendFailed => 'Não foi possível reenviar o e-mail. Tente novamente.';

  @override
  String get authResendEmailButton => 'Reenviar e-mail de confirmação';

  @override
  String authResendEmailCooldown(int seconds) {
    return 'Reenviar e-mail (${seconds}s)';
  }

  @override
  String get currencySelectorPlaceholder => 'Selecione a moeda';

  @override
  String get currencySelectorNoSelected => 'Nenhuma moeda selecionada';

  @override
  String get currencySelectorTitle => 'Selecionar moeda';

  @override
  String get currencySelectorSearchHint => 'Buscar por moeda, código ou bandeira...';

  @override
  String get currencySelectorNoResults => 'Nenhuma moeda encontrada';

  @override
  String get discoverScreenTitle => 'Descobrir';

  @override
  String get discoverSearchHint => 'Buscar...';

  @override
  String get discoverAllShopsRegion => 'Todas as lojas da sua região';

  @override
  String get discoverAllFreelancers => 'Todos os freelancers perto de você';

  @override
  String get discoverMarketplaceTitle => 'Mercado';

  @override
  String get discoverMarketplaceSubtitle => 'Compre produtos de beleza e pague na entrega';

  @override
  String get discoverBrowseProducts => 'Ver produtos';

  @override
  String get discoverMyOrders => 'Meus pedidos';

  @override
  String get discoverCartTooltip => 'Carrinho';

  @override
  String get homeScheduleTabLabel => 'Agenda';

  @override
  String get homeDashboardTabLabel => 'Painel';

  @override
  String get homeMapTabLabel => 'Mapa';

  @override
  String get validationRequired => 'Este campo é obrigatório';

  @override
  String get validationEmailInvalid => 'Digite um endereço de e-mail válido';

  @override
  String validationPasswordLength(int minLength) {
    return 'A senha precisa ter pelo menos $minLength caracteres';
  }

  @override
  String get validationPasswordUppercase => 'A senha precisa ter pelo menos uma letra maiúscula';

  @override
  String get loggingInIndicatorText => 'Entrando...';

  @override
  String get loginSuccessful => 'Login feito!\nQue bom ver você de novo';

  @override
  String get errorLoginFailed => 'Não foi possível entrar. Confira suas credenciais';

  @override
  String get errorNetwork => 'Erro de rede. Confira sua conexão';

  @override
  String get homeTitle => 'Início';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get chatTitle => 'Conversa';

  @override
  String get editProfileNameFieldTitle => 'Nome';

  @override
  String get editProfileNameFieldLabel => 'Nome completo';

  @override
  String get editProfileUserFieldNameTitle => 'Nome de usuário';

  @override
  String get editProfileUsernameFieldLabel => '@usuário';

  @override
  String get editProfileBioFieldTitle => 'Bio';

  @override
  String get editProfileBioFieldLabel => 'Conte um pouco sobre você';

  @override
  String get editProfileScreenTitle => 'Editar perfil';

  @override
  String get editProfileSettingTitle => 'Configurações da conta';

  @override
  String get editProfileSettingSubtitle => 'Gerencie sua conta';

  @override
  String get editProfileScreenEditShopTitle => 'Editar loja';

  @override
  String get editProfileScreenEditShopSubtitle => 'Altere as informações da sua loja';

  @override
  String get languageScreenSubtitle => 'Escolha o idioma que você prefere para o app.\nIsso não muda as configurações do seu aparelho.';

  @override
  String get languageScreeUseDeviceLang => 'Usar o idioma do aparelho.';

  @override
  String get languageScreeUseDeviceLangNote => 'Isso volta ao mesmo idioma do sistema do seu aparelho.';

  @override
  String get settingsScreenTitle => 'Configurações';

  @override
  String get accountSectionTitle => 'Conta';

  @override
  String get profileItemTitle => 'Perfil';

  @override
  String get profileItemSubtitle => 'Gerencie seus dados pessoais';

  @override
  String get locationItemTitle => 'Mudar localização';

  @override
  String get locationItemSubtitle => 'Mude sua cidade atual';

  @override
  String get saveItemTitle => 'Conteúdos salvos';

  @override
  String get saveItemSubtitle => 'Os conteúdos que você salvou';

  @override
  String get notificationsItemTitle => 'Notificações';

  @override
  String get notificationsItemSubtitle => 'Conversa, tarefas e lembretes de metas';

  @override
  String get mutedItemTitle => 'Contas silenciadas';

  @override
  String get mutedItemSubtitle => 'Contas anônimas de Opiniões que você silenciou';

  @override
  String get qrCodeItemTitle => 'Compartilhar QR code';

  @override
  String get qrCodeItemSubtitle => 'Compartilhe o QR code da sua conta';

  @override
  String get shareProfileItemTitle => 'Compartilhar perfil';

  @override
  String get shareProfileItemSubtitle => 'Compartilhe seu perfil com amigos';

  @override
  String get appSettingsSectionTitle => 'Configurações do app';

  @override
  String get appSettingsSectionSubtitle => 'Personalize sua experiência';

  @override
  String get themeItemTitle => 'Tema';

  @override
  String get themeItemSubtitle => 'Claro, escuro ou do sistema';

  @override
  String get languageItemTitle => 'Idioma';

  @override
  String get languageItemSubtitle => 'Mude o idioma do app';

  @override
  String get biometricItemTitle => 'Login biométrico';

  @override
  String get biometricItemSubtitle => 'Use o Face ID ou o Touch ID';

  @override
  String get supportSectionTitle => 'Suporte';

  @override
  String get guideItemTitle => 'Guia do usuário';

  @override
  String get guideItemSubtitle => 'Documentação e tutoriais';

  @override
  String get helpItemTitle => 'Ajuda';

  @override
  String get helpItemSubtitle => 'Respostas e como falar com a gente';

  @override
  String get feedbackItemTitle => 'Enviar feedback';

  @override
  String get feedbackItemSubtitle => 'Conte o que você pensa';

  @override
  String get rateItemTitle => 'Avaliar o app';

  @override
  String get rateItemSubtitle => 'Deixe uma avaliação';

  @override
  String appInfoItemTitle(String appName) {
    return 'Sobre o $appName';
  }

  @override
  String get appInfoItemSubtitle => 'Versão, links e licenças';

  @override
  String get legalSectionTitle => 'Informações legais';

  @override
  String get termsItemTitle => 'Termos, privacidade e políticas';

  @override
  String get termsItemSubtitle => 'Leia nossos termos';

  @override
  String get licensesItemTitle => 'Licenças de código aberto';

  @override
  String get licensesItemSubtitle => 'Bibliotecas e licenças de terceiros';

  @override
  String get accountActionsSectionTitle => 'Ações da conta';

  @override
  String get deactivateItemTitle => 'Desativar';

  @override
  String get deactivateItemSubtitle => 'Desative sua conta';

  @override
  String get deleteItemTitle => 'Excluir conta';

  @override
  String get deleteItemSubtitle => 'Remova sua conta de forma permanente';

  @override
  String get logoutItemTitle => 'Sair';

  @override
  String get logoutItemSubtitle => 'Saia da sua conta';

  @override
  String get logoutFailed => 'Não foi possível sair da conta. Confira sua conexão e tente novamente.';

  @override
  String get loadingDefaultMessage => 'Carregando...';

  @override
  String get emptyStateNoDataTitle => 'Ainda não há nada aqui';

  @override
  String get emptyStateNoDataSubtitle => 'Quando houver algo para mostrar, vai aparecer aqui.';

  @override
  String get emptyStateNoResultsTitle => 'Nada encontrado';

  @override
  String get emptyStateNoResultsSubtitle => 'Tente outra palavra ou outro filtro.';

  @override
  String get emptyStateNoInternetTitle => 'Você está offline';

  @override
  String get emptyStateNoInternetSubtitle => 'Confira sua conexão e tente novamente.';

  @override
  String get emptyStateNoMessagesTitle => 'Ainda não há mensagens';

  @override
  String get emptyStateNoMessagesSubtitle => 'Diga olá para começar a conversa.';

  @override
  String get emptyStateRefresh => 'Atualizar';

  @override
  String get emptyStateClearFilters => 'Limpar filtros';

  @override
  String get emptyStateRetry => 'Tentar de novo';

  @override
  String get emptyStateStartChat => 'Dizer olá';

  @override
  String get errorNetworkTitle => 'Erro de conexão';

  @override
  String get errorNetworkSubtitle => 'Não foi possível conectar ao servidor. Confira sua conexão com a internet.';

  @override
  String get errorServerTitle => 'Erro no servidor';

  @override
  String get errorServerSubtitle => 'Algo deu errado do nosso lado. Tente novamente mais tarde.';

  @override
  String get errorClientTitle => 'Erro na solicitação';

  @override
  String get errorClientSubtitle => 'Houve um problema com a sua solicitação. Confira e tente novamente.';

  @override
  String get errorParsingTitle => 'Erro nos dados';

  @override
  String errorParsingSubtitle(String dataType) {
    return 'Não foi possível processar o item $dataType. Pode ser um problema temporário.';
  }

  @override
  String get errorPermissionTitle => 'Acesso negado';

  @override
  String errorPermissionSubtitle(String dataType) {
    return 'Você não tem permissão para acessar este item ($dataType).';
  }

  @override
  String get errorGenericTitle => 'Algo deu errado';

  @override
  String errorGenericSubtitle(String dataType) {
    return 'Ocorreu um erro inesperado ao carregar $dataType. Tente novamente.';
  }

  @override
  String get errorRetry => 'Tentar de novo';

  @override
  String get errorCheckSettings => 'Ver configurações';

  @override
  String get errorReport => 'Relatar problema';

  @override
  String get errorGoBack => 'Voltar';

  @override
  String get errorRefresh => 'Atualizar';

  @override
  String get errorRequestAccess => 'Pedir acesso';

  @override
  String get errorContactSupport => 'Falar com o suporte';

  @override
  String get privacyPolicyTitle => 'Política de Privacidade';

  @override
  String privacyPolicyContent(String appName) {
    return 'Esta Política de Privacidade explica como a Bars Opus, Ltd. (\"nós\", \"nos\", \"nosso\") coleta, usa e protege suas informações quando você usa o $appName.\n\nColetamos as informações que você nos dá diretamente, como ao criar uma conta, completar seu perfil ou falar com o suporte. Também coletamos automaticamente algumas informações sobre o seu aparelho e sobre como você usa o $appName. Usamos cookies e tecnologias de rastreamento semelhantes para acompanhar a atividade e guardar certas informações.\n\nUsamos as informações coletadas para oferecer, manter e melhorar o $appName. Podemos compartilhar suas informações com prestadores de serviços terceirizados que atuam em nosso nome. Podemos divulgar suas informações se a lei exigir ou para proteger nossos direitos e nossa segurança.\n\nVocê tem o direito de acessar, corrigir ou excluir suas informações pessoais. Adotamos medidas técnicas e organizacionais adequadas para proteger suas informações. Podemos atualizar esta Política de Privacidade de tempos em tempos. Avisaremos você sobre qualquer mudança.';
  }

  @override
  String privacyPolicyFooter(String appName, DateTime currentDate) {
    final intl.DateFormat currentDateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String currentDateString = currentDateDateFormat.format(currentDate);

    return 'Política de Privacidade do $appName - Última atualização: $currentDateString';
  }

  @override
  String get termsTitle => 'Termos de Serviço';

  @override
  String get childSafetyTitle => 'Padrões de segurança infantil';

  @override
  String termsContent(String appName, String supportEmail) {
    return 'Estes Termos de Serviço (\"Termos\") regem o seu acesso e uso do $appName. Ao acessar ou usar o $appName, você concorda em seguir estes Termos.\n\nVocê precisa ter pelo menos 13 anos para usar o $appName. Você é responsável por proteger as credenciais da sua conta e por todas as atividades feitas nela. Você não pode usar o $appName para nenhum fim ilegal ou não autorizado.\n\nReservamo-nos o direito de modificar, suspender ou encerrar o $appName a qualquer momento. Todo o conteúdo do $appName é propriedade da Bars Opus, Ltd. ou de seus licenciadores.\n\nPodemos encerrar ou suspender seu acesso ao $appName imediatamente se você violar estes Termos. Estes Termos são regidos e interpretados de acordo com as leis da Inglaterra e do País de Gales.\n\nSe tiver qualquer dúvida sobre estes Termos, fale com a gente em $supportEmail.';
  }

  @override
  String get dashboardTitle => 'Painel';

  @override
  String get dashboardSubtitle => 'Gerencie as atividades da sua loja com eficiência';

  @override
  String get dashboardSectionTitle => 'Painel';

  @override
  String get dashboardSectionSubtitle => 'Visão geral do desempenho da sua loja e das principais métricas';

  @override
  String get dashboardPayoutTitle => 'Pedir repasse';

  @override
  String get dashboardPayoutContent => 'Os donos de loja podem pedir repasses semanais. Vá até a seção Ganhos, confira seu saldo e envie o pedido de repasse. Os valores costumam ser processados em 3 a 5 dias úteis.';

  @override
  String get dashboardAnalyticsTitle => 'Painel de análises';

  @override
  String get dashboardAnalyticsContent => 'Acompanhe o desempenho da sua loja com análises em tempo real. Veja as tendências de vendas, o engajamento dos clientes e os níveis de estoque em gráficos e relatórios interativos.';

  @override
  String get dashboardScreenshotTitle => 'Visão geral do painel';

  @override
  String get dashboardScreenshotContent => 'O painel principal mostra uma visão completa das principais métricas da sua loja, das atividades recentes e do acesso rápido aos recursos essenciais.';

  @override
  String get categoryFeatures => 'Recursos';

  @override
  String get categoryDashboard => 'Painel';

  @override
  String get faqDashboard1Question => 'Quando posso pedir um repasse?';

  @override
  String get faqDashboard1Answer => 'Você pode pedir seu repasse uma vez por semana, todo sábado. O prazo semanal termina na sexta-feira às 23h59. Os repasses são processados em 3 a 5 dias úteis.';

  @override
  String get faqDashboard2Question => 'Onde peço meu repasse?';

  @override
  String get faqDashboard2Answer => 'Vá até o painel e toque na seção \'Ganhos\'. Lá você vai ver seu saldo atual e um botão \'Pedir repasse\'. Siga as instruções para concluir o pedido.';

  @override
  String get profileScreenCantChatWithYourself => 'Você não pode conversar consigo mesmo';

  @override
  String get profileScreenStartingConversation => 'Iniciando a conversa...';

  @override
  String get profileScreenNoActiveSession => 'Nenhuma sessão ativa. Entre de novo.';

  @override
  String get profileScreenSignInToChatMessage => 'Você precisa entrar para enviar uma mensagem';

  @override
  String get profileScreenFollowFeatureComingSoon => 'O recurso de seguir chega em breve';

  @override
  String get profileScreenEnterBioPlaceholder => 'Escreva uma bio para as pessoas conhecerem você';

  @override
  String get profileScreenNoBioYet => 'Ainda não há bio';

  @override
  String get profileScreenErrorLoadingProfileBody => 'Não foi possível carregar o perfil. Confira sua internet e tente novamente.';

  @override
  String get profileScreenLoadingNotifications => 'Carregando...';

  @override
  String get profileHeaderBookingsStatLabel => 'Reservas';

  @override
  String get profileHeaderOrdersStatLabel => 'Pedidos';

  @override
  String get profileHeaderEditProfileButton => 'Editar perfil';

  @override
  String get profileHeaderMessageButton => 'Mensagem';

  @override
  String get editableProfileAvatarTakePhoto => 'Tirar uma foto';

  @override
  String get editableProfileAvatarChooseGallery => 'Escolher da galeria';

  @override
  String get editProfileScreenAccountTypeLabel => 'Tipo de conta';

  @override
  String get editProfileScreenAccountTypeSubtitle => 'Escolha como você quer usar este app. Isso define quais recursos ficam disponíveis para você.';

  @override
  String get editProfileScreenUpdatingAccountType => 'Atualizando o tipo de conta...';

  @override
  String get editProfileScreenPleaseLogIn => 'Entre na sua conta';

  @override
  String get editProfileScreenNameLabel => 'Nome';

  @override
  String get editProfileScreenNameHint => 'Digite seu nome';

  @override
  String get editProfileScreenUsernameLabel => 'Nome de usuário';

  @override
  String get editProfileScreenUsernameHint => 'Digite o nome de usuário';

  @override
  String get editProfileScreenBioLabel => 'Bio';

  @override
  String get editProfileScreenBioHint => 'Conte algo sobre você';

  @override
  String get editProfileScreenEditWorkProfileTitle => 'Editar perfil profissional';

  @override
  String get profileTabsAppointments => 'Agendamentos';

  @override
  String get profileTabsBuys => 'Compras';

  @override
  String get profileTabsSaves => 'Salvos';

  @override
  String get searchScreenSearchHint => 'Buscar lojas, profissionais, produtos...';

  @override
  String get searchScreenNoResultsFound => 'Nenhum resultado encontrado';

  @override
  String searchScreenNoResultsCategory(String category) {
    return 'Nenhum resultado em $category';
  }

  @override
  String searchScreenSearchedFor(String query) {
    return 'Você buscou por: \"$query\"';
  }

  @override
  String get searchScreenSomethingWentWrong => 'Algo deu errado';

  @override
  String get searchAppBarSearchHint => 'Buscar...';

  @override
  String get searchSuggestionsHint => 'Busque lojas, profissionais para atendimento em casa ou produtos de cabelo para comprar';

  @override
  String get searchSuggestionsRecentSearches => 'Buscas recentes';

  @override
  String get searchSuggestionsClearAll => 'Limpar tudo';

  @override
  String get searchEmptyStateNoResults => 'Nenhum resultado encontrado';

  @override
  String searchEmptyStateCouldNotFind(String query) {
    return 'Não encontramos nada para \"$query\"';
  }

  @override
  String get searchEmptyStateTryThese => 'Tente estas opções:';

  @override
  String get searchResultsShopsHeader => 'Lojas';

  @override
  String get searchResultsSeeAll => 'Ver tudo';

  @override
  String searchResultsTitle(String category) {
    return 'Resultados de $category';
  }

  @override
  String searchResultsSearchingFor(String query) {
    return 'Buscando \"$query\"';
  }

  @override
  String get searchResultsTryDifferent => 'Tente outras palavras ou remova os filtros';

  @override
  String get searchResultsSomethingWentWrong => 'Algo deu errado';

  @override
  String nearYouShopsTitle(int km) {
    return 'Perto de você\naté $km km';
  }

  @override
  String nearYouShopsBody(int km) {
    return 'Lojas a até $km km da sua localização atual, da mais perto para a mais longe. Basta definir sua localização uma vez e mostramos o que fica por perto, esteja você em casa, no trabalho ou conhecendo um bairro novo. Útil para reservas de última hora ou quando você prefere ir a pé.';
  }

  @override
  String get nearYouShopsEmptyNoFilter => 'Nenhuma loja encontrada por perto';

  @override
  String nearYouShopsEmptyWithFilter(String luxury) {
    return 'Nenhuma loja $luxury encontrada por perto';
  }

  @override
  String nearYouShopsEmptySubtitle(String location) {
    return 'As lojas de $location vão aparecer aqui quando estiverem disponíveis';
  }

  @override
  String get premiumShopsScreenTitle => 'Lojas premium';

  @override
  String get premiumShopsEmpty => 'Nenhuma loja premium encontrada';

  @override
  String get premiumShopsHorizontalTitle => 'Lojas premium\npara um visual premium';

  @override
  String get premiumShopsHorizontalBody => 'Salões e spas de alto padrão, escolhidos a dedo, com experiências de luxo. Estas lojas são classificadas como Luxo ou Ultraluxo pelos serviços, preços e avaliações dos clientes. Ideal quando você quer um toque extra de elegância.';

  @override
  String get premiumShopsHorizontalEmptyNoFilter => 'Nenhuma loja premium disponível';

  @override
  String premiumShopsHorizontalEmptyWithFilter(String luxury) {
    return 'Nenhuma loja premium $luxury disponível';
  }

  @override
  String get premiumShopsHorizontalEmptySubtitle => 'As lojas vão aparecer aqui quando estiverem disponíveis';

  @override
  String get topRatedShopsHorizontalTitle => 'Mais bem avaliadas';

  @override
  String topRatedShopsHorizontalTitleWithLocation(String location) {
    return 'Mais bem avaliadas \nem $location';
  }

  @override
  String get topRatedShopsHorizontalBody => 'Lojas com as melhores notas dos clientes (4,5 estrelas ou mais) e um bom número de avaliações. São as favoritas da nossa comunidade, sempre elogiadas pela qualidade, pelo atendimento e pelo profissionalismo. Um ótimo ponto de partida se você quer opções confiáveis e aprovadas por muita gente.';

  @override
  String get topRatedShopsHorizontalEmptyNoFilter => 'Nenhuma loja bem avaliada disponível';

  @override
  String topRatedShopsHorizontalEmptyWithFilter(String luxury) {
    return 'Nenhuma loja premium $luxury disponível';
  }

  @override
  String get topRatedShopsHorizontalEmptySubtitle => 'As lojas vão aparecer aqui quando estiverem disponíveis';

  @override
  String get topRatedShopsScreenTitle => 'Lojas mais bem avaliadas';

  @override
  String get topRatedShopsEmpty => 'Nenhuma loja bem avaliada encontrada';

  @override
  String get nearYouFreelancersScreenTitle => 'Freelancers perto de você';

  @override
  String get nearYouFreelancersEmpty => 'Nenhum freelancer encontrado por perto';

  @override
  String get nearYouFreelancersEmptySubtitle => 'Tente ampliar a área de busca ou mudar a localização';

  @override
  String get topRatedFreelancersScreenTitle => 'Freelancers mais bem avaliados';

  @override
  String get topRatedFreelancersEmpty => 'Nenhum freelancer bem avaliado encontrado';

  @override
  String get topRatedFreelancersEmptySubtitle => 'Tente ajustar a área de busca';

  @override
  String topRatedFreelancersHorizontalTitle(String location) {
    return 'Mais bem avaliados \nem $location';
  }

  @override
  String get topRatedFreelancersHorizontalBody => 'Profissionais de alto padrão, escolhidos a dedo, com experiências de luxo. Estes freelancers são classificados como bem avaliados pela qualidade do trabalho, pelos preços e pelas avaliações dos clientes. Ideal quando você quer um toque extra de excelência.';

  @override
  String nearYouFreelancersHorizontalTitle(String location) {
    return 'Freelancers perto de você em $location';
  }

  @override
  String get nearYouFreelancersHorizontalBody => 'Profissionais qualificados que ficam perto de você. Estes freelancers estão disponíveis para reservas rápidas e oferecem um atendimento local e prático. Ideal quando você busca confiança e proximidade.';

  @override
  String get nearYouFreelancersHorizontalEmpty => 'Nenhum freelancer bem avaliado disponível';

  @override
  String get nearYouFreelancersHorizontalEmptySubtitle => 'Os freelancers vão aparecer aqui quando estiverem disponíveis';

  @override
  String get shopNoLocationSetTitle => 'Defina sua localização para descobrir';

  @override
  String get shopNoLocationSetContent => 'Defina sua localização para descobrir lojas premium e bem avaliadas perto de você.';

  @override
  String get providerTypeShops => 'Lojas';

  @override
  String get providerTypeFreelancers => 'Freelancers';

  @override
  String get providerTypeBuy => 'Comprar';

  @override
  String get luxuryLevelChipsAll => 'Todos';

  @override
  String get searchRadiusSliderTitle => 'Raio de busca';

  @override
  String searchRadiusSliderSubtitle(int km) {
    return 'Mostrando resultados a até $km km da sua localização';
  }

  @override
  String validationPasswordMaxLength(int max) {
    return 'A senha pode ter no máximo $max caracteres';
  }

  @override
  String get validationPasswordRepeatingChars => 'A senha tem muitos caracteres repetidos';

  @override
  String get validationPasswordSequential => 'A senha tem caracteres em sequência';

  @override
  String validationPhoneDigits(int digits) {
    return 'O número de telefone precisa ter $digits dígitos';
  }

  @override
  String get validationPhoneUK => 'Número de telefone do Reino Unido inválido';

  @override
  String validationUrlScheme(String schemes) {
    return 'O endereço precisa começar com $schemes';
  }

  @override
  String get validationUrlDomain => 'Nome de domínio inválido';

  @override
  String get validationUrlPublicAddress => 'O endereço precisa apontar para um endereço público';

  @override
  String validationNameMaxLength(String field, int max) {
    return '$field pode ter no máximo $max caracteres';
  }

  @override
  String validationNameConsecutiveChars(String field) {
    return '$field não pode ter hifens ou espaços seguidos';
  }

  @override
  String get validationCreditCardFormat => 'Digite um número de cartão de crédito válido';

  @override
  String get validationCreditCardInvalid => 'Número de cartão de crédito inválido';

  @override
  String get validationDatePastNotAllowed => 'A data não pode estar no passado';

  @override
  String get validationPostalCodeZip => 'Digite um ZIP code válido (por exemplo, 12345 ou 12345-6789)';

  @override
  String get validationPostalCodeCanadian => 'Digite um código postal canadense válido (por exemplo, A1A 1A1)';

  @override
  String get validationPostalCodeGeneric => 'Digite um código postal válido';

  @override
  String get validationSSNFormat => 'Digite um SSN válido (por exemplo, 123-45-6789)';

  @override
  String get validationSSNInvalid => 'SSN inválido';

  @override
  String get validationEmailTooLong => 'O e-mail é longo demais (máximo de 254 caracteres)';

  @override
  String get validationEmailLocalPartTooLong => 'A parte local do e-mail é longa demais';

  @override
  String get categoriesAll => 'Todos';

  @override
  String get categoriesSalon => 'Salões';

  @override
  String get categoriesBarbershop => 'Barbearias';

  @override
  String get categoriesSpa => 'Spas';

  @override
  String get categoriesNailSalon => 'Salões de unhas';

  @override
  String get categoriesLashStudio => 'Estúdios de cílios';

  @override
  String get categoriesWaxing => 'Depilação';

  @override
  String get categoriesMassage => 'Massagem';

  @override
  String get categoriesMakeup => 'Maquiagem';

  @override
  String get categoriesSkincare => 'Cuidados com a pele';

  @override
  String get luxuryLevelModerate => 'Moderado';

  @override
  String get luxuryLevelLuxury => 'Luxo';

  @override
  String get luxuryLevelUltraLuxury => 'Ultraluxo';

  @override
  String get flow_continue => 'Continuar';

  @override
  String get flow_close => 'Fechar';

  @override
  String flow_progressSemantics(int step, int total) {
    return 'Etapa $step de $total';
  }

  @override
  String get flow_back => 'Voltar';

  @override
  String flow_listTwo(String first, String second) {
    return '$first e $second';
  }

  @override
  String get flow_countryUk => 'o Reino Unido';

  @override
  String get flow_countryUs => 'os EUA';

  @override
  String get flow_welcomeTitle => 'Amor, encontros e você, em um só lugar tranquilo.';

  @override
  String get flow_pathRelationshipTitle => 'Com meu parceiro';

  @override
  String get flow_pathRelationshipLine => 'Um espaço privado para vocês dois.';

  @override
  String get flow_pathDatingTitle => 'Para conhecer alguém';

  @override
  String get flow_pathDatingLine => 'Algumas apresentações por dia. Só quando for mútuo.';

  @override
  String get flow_pathJustMeTitle => 'Só para mim';

  @override
  String get flow_pathJustMeLine => 'Um diário privado, quizzes e Cura, com ou sem relacionamento.';

  @override
  String flow_welcomeCardSemantics(String title, String line) {
    return '$title. $line';
  }

  @override
  String get flow_welcomeGetStarted => 'Começar';

  @override
  String get flow_welcomeHaveAccount => 'Já tenho uma conta';

  @override
  String get flow_welcomeHaveInvite => 'Tenho um convite';

  @override
  String get flow_welcomeReadOpinions => 'Ler as Opiniões primeiro';

  @override
  String get flow_welcomeFooter => 'Seu número de telefone é necessário para entrar.\nO Attune é para maiores de 18 anos.';

  @override
  String get flow_readMore => 'Ler mais';

  @override
  String get flow_welcomeChangeAnyTime => 'Você pode mudar isso depois, em Configurações.';

  @override
  String get flow_linkTerms => 'Termos';

  @override
  String get flow_linkPrivacy => 'Privacidade';

  @override
  String get flow_previewRelationshipTitle => 'Com seu parceiro';

  @override
  String get flow_previewRelationshipLine1 => 'Conversa, planos e memórias que só vocês dois veem.';

  @override
  String get flow_previewRelationshipLine2 => 'Seu diário continua sendo só seu. Seu parceiro nunca o vê.';

  @override
  String get flow_previewRelationshipLine3 => 'Convide seu parceiro com um link ou um código.';

  @override
  String get flow_previewDatingTitle => 'Conhecendo alguém';

  @override
  String get flow_previewDatingLine1 => 'Até 3 apresentações por dia, escolhidas pelo que vocês dois querem.';

  @override
  String get flow_previewDatingLine2 => 'Um match só quando os dois dizem sim.';

  @override
  String get flow_previewDatingLine3 => 'Uma selfie em vídeo ao vivo confirma sua idade antes da sua primeira apresentação.';

  @override
  String flow_previewDatingCountries(String countries) {
    return 'Encontros está disponível em $countries. Mais países depois.';
  }

  @override
  String get flow_previewJustMeTitle => 'Só para você';

  @override
  String get flow_previewJustMeLine1 => 'Um diário que só você pode ler.';

  @override
  String get flow_previewJustMeLine2 => 'Quizzes curtos sobre como você se conecta.';

  @override
  String get flow_previewJustMeLine3 => 'Cura, depois de um término ou de uma perda.';

  @override
  String get flow_previewJustMeLine4 => 'Solteiro, com alguém ou entre uma coisa e outra.';

  @override
  String get flow_guestAgeTitle => 'Em que ano você nasceu?';

  @override
  String get flow_guestAgeHint => 'Perguntamos para todo mundo. Fica só neste celular.';

  @override
  String get flow_guestAgeLabel => 'Ano';

  @override
  String get flow_guestAgeSemantics => 'Ano em que você nasceu, 4 dígitos';

  @override
  String get flow_yearFourDigits => 'Digite o ano com 4 dígitos, como 1994.';

  @override
  String get flow_yearFuture => 'Esse ano está no futuro.';

  @override
  String get flow_yearCheck => 'Confira o ano.';

  @override
  String get flow_ageStopTitle => 'O Attune é para adultos';

  @override
  String get flow_ageStopBody => 'Você precisa ter 18 anos ou mais para usar o Attune. Não guardamos nada do que você digitou.';

  @override
  String get flow_ageStopServerLead => 'Não foi possível criar sua conta.';

  @override
  String get flow_ageStopYouthLink => 'Apoio para jovens';

  @override
  String get flow_ageStopYouthLine => 'Encontre alguém para conversar.';

  @override
  String get flow_inviteTitle => 'Você foi convidado para o Attune';

  @override
  String get flow_inviteBody => 'Alguém convidou você para um espaço privado no Attune. Crie sua conta para ver quem é e entrar.';

  @override
  String get flow_inviteCreate => 'Criar uma conta';

  @override
  String get flow_inviteCodeTitle => 'Digite seu código de convite';

  @override
  String get flow_inviteCodeLabel => 'Código de convite';

  @override
  String get flow_inviteCodeError => 'Os códigos têm 6 letras e números. Confira com a pessoa que enviou.';

  @override
  String get flow_tryAgain => 'Tentar de novo';

  @override
  String get flow_nameTitle => 'Como você gostaria de ser chamado?';

  @override
  String get flow_nameHint => 'É como seu parceiro, ou alguém que você conhecer aqui, vai ver você.';

  @override
  String get flow_nameTitleRelationship => 'Que bom que você vai usar o Attune com seu parceiro.';

  @override
  String get flow_nameTitleDating => 'Vamos deixar você pronto para conhecer alguém.';

  @override
  String get flow_nameTitleJustMe => 'Uma jornada só sua.';

  @override
  String get flow_nameHintRelationship => 'Como você gostaria de ser chamado?\nÉ como seu parceiro vai ver você.';

  @override
  String get flow_nameHintDating => 'Como você gostaria de ser chamado?\nÉ como as pessoas que você conhecer aqui vão ver você.';

  @override
  String get flow_nameHintJustMe => 'Como você gostaria de ser chamado?\nPor enquanto é só para você. Se você conhecer alguém ou adicionar seu parceiro depois, é como essa pessoa vai ver você.';

  @override
  String get flow_nameLabel => 'Seu nome';

  @override
  String get flow_nameNeedsLetter => 'Digite um nome com pelo menos uma letra.';

  @override
  String get flow_nameTooLong => 'Use até 40 caracteres.';

  @override
  String get flow_dobTitle => 'Qual é a sua data de nascimento?';

  @override
  String flow_dobTitleAge(String name, String age) {
    return '$name, $age';
  }

  @override
  String flow_dobTitleNamed(String name) {
    return '$name, qual é a sua data de nascimento?';
  }

  @override
  String get flow_dobHint => 'Mostramos sempre só a sua idade, nunca o seu aniversário.';

  @override
  String get flow_dobHintRelationship => 'Isso ajuda a personalizar o tempo de vocês dois no app. O Attune é para maiores de 18 anos.';

  @override
  String get flow_dobHintDating => 'Usamos sua idade para apresentar você a pessoas na faixa de idade que você procura, e só mostramos a sua idade. O Attune é para maiores de 18 anos, e uma data falsa viola nossos termos.';

  @override
  String get flow_dobHintJustMe => 'O Attune é para maiores de 18 anos. Informar sua data de nascimento confirma que você tem 18 anos ou mais, e uma data falsa viola nossos termos. Mostramos sempre só a sua idade.';

  @override
  String flow_dobExample(String example) {
    return 'Por exemplo, $example';
  }

  @override
  String get flow_dobDayHint => 'DD';

  @override
  String get flow_dobMonthHint => 'MM';

  @override
  String get flow_dobYearHint => 'AAAA';

  @override
  String get flow_dobDay => 'Dia';

  @override
  String get flow_dobMonth => 'Mês';

  @override
  String get flow_dobYear => 'Ano';

  @override
  String get flow_dobDaySemantics => 'Dia do nascimento';

  @override
  String get flow_dobMonthSemantics => 'Mês do nascimento';

  @override
  String get flow_dobYearSemantics => 'Ano do nascimento';

  @override
  String get flow_dobDayRange => 'O dia precisa estar entre 1 e 31.';

  @override
  String get flow_dobMonthRange => 'O mês precisa estar entre 1 e 12.';

  @override
  String get flow_dobYearDigits => 'O ano precisa ter 4 dígitos.';

  @override
  String get flow_dobNoSuchDate => 'Essa data não existe. Confira o dia e o mês.';

  @override
  String get flow_dobFuture => 'Essa data está no futuro.';

  @override
  String get flow_dobCheckYear => 'Confira o ano.';

  @override
  String flow_dobAgeShort(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age anos',
      one: '1 ano',
    );
    return '$_temp0';
  }

  @override
  String flow_dobAge(int age) {
    return 'isso dá $age anos.';
  }

  @override
  String get flow_dobPickerLabel => 'Data de nascimento';

  @override
  String get flow_dobPickerEmpty => 'Escolha sua data';

  @override
  String get flow_dobTypeInstead => 'Digitar a data';

  @override
  String get flow_dobUseWheel => 'Escolher no seletor';

  @override
  String get flow_notifyTitle => 'Fique perto do que importa.';

  @override
  String get flow_notifyTitleRelationship => 'Saiba quando seu parceiro falar com você.';

  @override
  String get flow_notifyTitleDating => 'Não perca ninguém novo.';

  @override
  String get flow_notifyTitleJustMe => 'Um lembrete gentil, só quando você quiser.';

  @override
  String get flow_notifyHint => 'Ative as notificações para o Attune poder avisar você. Você pode mudar isso quando quiser, em Configurações.';

  @override
  String get flow_notifyPartnerMessages => 'Mensagens do seu parceiro';

  @override
  String get flow_notifyPartnerMessagesLine => 'Para você responder enquanto importa.';

  @override
  String get flow_notifyPlans => 'Planos e lembretes';

  @override
  String get flow_notifyPlansLine => 'Encontros, planos e os dias que você não quer esquecer.';

  @override
  String get flow_notifyMoments => 'Check-ins e momentos';

  @override
  String get flow_notifyMomentsLine => 'Quando seu parceiro compartilha algo com você.';

  @override
  String get flow_notifyIntroductions => 'Novas apresentações';

  @override
  String get flow_notifyIntroductionsLine => 'Algumas por dia, quando alguém é apresentado a você.';

  @override
  String get flow_notifyMutual => 'Quando for mútuo';

  @override
  String get flow_notifyMutualLine => 'No momento em que os dois dizem sim.';

  @override
  String get flow_notifyMessages => 'Mensagens';

  @override
  String get flow_notifyMessagesLine => 'Quando alguém com quem você deu match escreve.';

  @override
  String get flow_notifyReminders => 'Lembretes que você definir';

  @override
  String get flow_notifyRemindersLine => 'Só se você pedir um, como um lembrete do diário.';

  @override
  String get flow_notifyCheckIns => 'Check-ins gentis';

  @override
  String get flow_notifyCheckInsLine => 'Um momento de calma para ver como você está.';

  @override
  String get flow_notifyNotices => 'Avisos importantes';

  @override
  String get flow_notifyNoticesLine => 'Sobre a sua conta e a sua segurança.';

  @override
  String get youreIn_title => 'Boas-vindas ao Attune.';

  @override
  String youreIn_titleNamed(String name) {
    return 'Boas-vindas, $name.';
  }

  @override
  String get youreIn_hintRelationship => 'Queremos dar a você as boas-vindas oficiais ao Attune. Temos todas as ferramentas de que você precisa para se conectar e construir um vínculo mais forte com seu parceiro. Veja o que espera por vocês dois.';

  @override
  String get youreIn_hintDating => 'Queremos dar a você as boas-vindas oficiais ao Attune. Temos todas as ferramentas de que você precisa para conhecer alguém com cuidado, no seu ritmo. Veja o que espera por você.';

  @override
  String get youreIn_hintJustMe => 'Queremos dar a você as boas-vindas oficiais ao Attune. Temos todas as ferramentas de que você precisa para se entender e crescer, com ou sem relacionamento. Veja o que espera por você.';

  @override
  String get youreIn_partnerChat => 'Sua conversa privada';

  @override
  String get youreIn_partnerChatLine => 'Um espaço só para vocês dois.';

  @override
  String get youreIn_partnerTogether => 'Juntos';

  @override
  String get youreIn_partnerTogetherLine => 'Planos, encontros e os dias que importam.';

  @override
  String get youreIn_partnerCheckIns => 'Check-ins e jogos';

  @override
  String get youreIn_partnerCheckInsLine => 'Pequenos jeitos de ficar perto.';

  @override
  String get youreIn_datingIntros => 'Algumas apresentações por dia';

  @override
  String get youreIn_datingIntrosLine => 'Escolhidas com cuidado, nunca um feed sem fim.';

  @override
  String get youreIn_datingMutual => 'Só quando for mútuo';

  @override
  String get youreIn_datingMutualLine => 'Vocês só conversam quando os dois dizem sim.';

  @override
  String get youreIn_datingSafety => 'Segurança embutida';

  @override
  String get youreIn_datingSafetyLine => 'Verificação, pausa e saída rápida, sempre que você precisar.';

  @override
  String get youreIn_meJournal => 'Um diário privado';

  @override
  String get youreIn_meJournalLine => 'Só você pode ler.';

  @override
  String get youreIn_meQuizzes => 'Quizzes';

  @override
  String get youreIn_meQuizzesLine => 'Descubra como você ama e se conecta.';

  @override
  String get youreIn_meHealing => 'Cura';

  @override
  String get youreIn_meHealingLine => 'Apoio gentil, no seu ritmo.';

  @override
  String get youreIn_begin => 'Vamos começar';

  @override
  String get youreIn_invite => 'Convide seu parceiro';

  @override
  String get youreIn_skip => 'Pular por enquanto';

  @override
  String get youreIn_openGuide => 'Abre o guia';

  @override
  String get flow_phoneTitle => 'Qual é o seu número de telefone?';

  @override
  String get flow_phoneHint => 'Vamos enviar um código por SMS para você entrar. Nunca mostramos seu número a ninguém.';

  @override
  String get flow_phoneLabel => 'Número de telefone';

  @override
  String get flow_phoneCountryLabel => 'País';

  @override
  String flow_phoneCountrySemantics(String country, String code) {
    return 'País, $country, $code';
  }

  @override
  String get flow_phoneChooseCountry => 'Escolha seu país';

  @override
  String get flow_phoneSend => 'Enviar código por SMS';

  @override
  String get flow_phoneTooShort => 'Confira o número. Parece curto demais.';

  @override
  String get flow_phoneTooLong => 'Confira o número. Parece longo demais.';

  @override
  String flow_phoneWrongCountry(String country) {
    return 'Isso não parece um número de $country. Confira o país.';
  }

  @override
  String get flow_sending => 'Enviando seu código…';

  @override
  String get flow_sendFailed => 'Não foi possível enviar um código. Tente de novo ou use o WhatsApp.';

  @override
  String get flow_sendFailedSms => 'Não foi possível enviar um código. Tente de novo.';

  @override
  String flow_tooManyCodes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Códigos demais. Tente de novo em $minutes minutos.',
      one: 'Códigos demais. Tente de novo em 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String get flow_tooManyTries => 'Tentativas demais. Tente de novo em alguns minutos.';

  @override
  String get flow_accountChecking => 'Verificando sua conta…';

  @override
  String get flow_accountCheckFailedTitle => 'Não foi possível verificar sua conta';

  @override
  String get flow_accountCheckFailedBody => 'Confira sua conexão e tente de novo.';

  @override
  String get flow_phoneUnavailable => 'O login por telefone não está disponível agora. Tente de novo mais tarde.';

  @override
  String get flow_codeTitle => 'Digite o código';

  @override
  String flow_codeSubtitle(String number) {
    return 'Enviamos um código de 6 dígitos para $number.';
  }

  @override
  String get flow_codeChangeNumber => 'Número errado? Mude aqui';

  @override
  String flow_codeResendIn(String time) {
    return 'Enviar um novo código em $time';
  }

  @override
  String get flow_codeResend => 'Enviar um novo código';

  @override
  String get flow_codeNewest => 'Use o código mais recente.';

  @override
  String get flow_codeSemantics => 'Código de verificação, 6 dígitos';

  @override
  String get flow_codeWrong => 'Esse código não funcionou. Confira e tente de novo.';

  @override
  String get flow_codeExpired => 'Esse código expirou. Envie um novo.';

  @override
  String get flow_codeAccepted => 'Código aceito';

  @override
  String get flow_codeCheckFailed => 'Não foi possível verificar o código agora. Tente de novo.';

  @override
  String get flow_consentTitle => 'Antes de começar';

  @override
  String get flow_consentUpdatedTitle => 'Atualizamos nossos termos';

  @override
  String get flow_consentAdults => 'O Attune é para adultos. Todas as pessoas aqui têm 18 anos ou mais.';

  @override
  String get flow_consentAi => 'Alguns recursos do Attune usam IA para dar sugestões privadas para você. Em um espaço compartilhado, ela pode ler a conversa com seu parceiro, e só depois que os dois concordarem. O que ela sugere para um de vocês nunca é mostrado ao outro.';

  @override
  String get flow_consentData => 'Você pode baixar tudo o que adicionou e excluir sua conta quando quiser.';

  @override
  String get flow_consentTermsLink => 'Termos de uso';

  @override
  String get flow_consentPrivacyLink => 'Política de privacidade';

  @override
  String get flow_consentAiLink => 'Mais sobre a IA no Attune';

  @override
  String get flow_consentReadFirst => 'Por transparência, vale ler estes documentos antes de continuar.';

  @override
  String get flow_consentGuidesLink => 'Guias do usuário';

  @override
  String get flow_consentAgree => 'Concordar e continuar';

  @override
  String get flow_consentNotNow => 'Agora não';

  @override
  String get flow_signupPhoneRequired => 'O login por telefone não está disponível agora.';

  @override
  String get flow_saveFailed => 'Não foi possível salvar isso. Tente de novo.';

  @override
  String get flow_noAccountTitle => 'Não encontramos uma conta do Attune para este número';

  @override
  String get flow_noAccountBody => 'Você pode criar uma agora.';

  @override
  String get flow_noAccountCreate => 'Criar uma conta';

  @override
  String get flow_noAccountOtherNumber => 'Usar outro número';

  @override
  String flow_welcomeBack(String name) {
    return 'Que bom ver você de novo, $name.';
  }

  @override
  String get flow_welcomeBackNoName => 'Que bom ver você de novo.';

  @override
  String get flow_joinTitle => 'Entrar no Attune';

  @override
  String get flow_joinBody => 'Um espaço privado para casais, algumas apresentações por dia para quem está solteiro e um diário só para você.';

  @override
  String get flow_phoneWhatsApp => 'Enviar pelo WhatsApp';

  @override
  String get flow_phoneReadOpinions => 'Continuar como visitante';

  @override
  String flow_whatsAppTitle(String number) {
    return 'O WhatsApp está no número $number?';
  }

  @override
  String get flow_whatsAppBody => 'Vamos enviar o código para o WhatsApp deste número. Se o WhatsApp estiver em outro número, enviaremos um SMS.';

  @override
  String get flow_whatsAppYes => 'Sim, enviar pelo WhatsApp';

  @override
  String get flow_whatsAppNo => 'Não, enviar SMS';

  @override
  String get flow_codeTryWhatsApp => 'Tentar pelo WhatsApp';

  @override
  String get flow_codeCallMe => 'Ligar para me dar o código';

  @override
  String flow_codeCalling(String number) {
    return 'Estamos ligando para $number agora. O código é lido duas vezes.';
  }

  @override
  String get flow_tabMe => 'Eu';

  @override
  String get flow_tabSignIn => 'Entrar';

  @override
  String get flow_pathTitle => 'Como você gostaria de usar o Attune?';

  @override
  String get flow_pathJustMeLineFull => 'Um diário privado, quizzes e Cura, com ou sem relacionamento.';

  @override
  String flow_pathNotOpen(String country) {
    return 'Ainda não disponível em $country';
  }

  @override
  String get flow_pathFooter => 'Você pode mudar isso quando quiser. Seu diário e seus quizzes são seus, qualquer que seja a sua escolha.';

  @override
  String get flow_pathAlreadyInvited => 'Meu parceiro já me convidou';

  @override
  String get flow_pathGroupSemantics => 'Escolha uma de três opções';

  @override
  String get flow_pathDatingOffline => 'Encontros precisa de conexão. Tente de novo quando estiver online.';

  @override
  String get flow_cancel => 'Cancelar';

  @override
  String get flow_cancelInviteTitle => 'Cancelar seu convite?';

  @override
  String get flow_cancelInviteBody => 'Seu código de convite vai parar de funcionar. Seu parceiro não será avisado.';

  @override
  String flow_cancelInviteBodyNamed(String name) {
    return 'Seu código de convite vai parar de funcionar. $name não será avisado.';
  }

  @override
  String get flow_cancelInviteConfirm => 'Cancelar convite e trocar';

  @override
  String get flow_cancelInviteKeep => 'Manter convite';

  @override
  String get flow_pauseDatingTitle => 'Convidar um parceiro pausa Encontros';

  @override
  String get flow_pauseDatingBody => 'Suas apresentações param e seu perfil de Encontros fica oculto. Ninguém é avisado.';

  @override
  String get flow_switchOffline => 'Você está offline. Tente de novo quando estiver conectado.';

  @override
  String get flow_dobAddTitle => 'Adicione sua data de nascimento';

  @override
  String get flow_holdTitle => 'Precisamos verificar sua conta';

  @override
  String get flow_holdBody => 'Você não pode usar o Attune enquanto fazemos isso. Se acha que é um engano, fale com o suporte.';

  @override
  String get flow_holdContact => 'Falar com o suporte';

  @override
  String get flow_deleteMyAccount => 'Excluir minha conta';

  @override
  String get flow_downloadMyData => 'Baixar meus dados';

  @override
  String get flow_accountNotReady => 'Termine primeiro de configurar sua conta.';

  @override
  String get flow_accountNotReadyAction => 'Terminar a configuração';

  @override
  String get flow_signOut => 'Sair';

  @override
  String get flow_updateTitle => 'Atualize o Attune para continuar';

  @override
  String get flow_updateBody => 'Esta versão do Attune não consegue terminar de configurar sua conta. Atualize o app pela loja de apps e abra-o de novo.';

  @override
  String get flow_checkOfflineTitle => 'Não foi possível verificar sua conta';

  @override
  String get flow_checkOfflineBody => 'Confira sua conexão e tente de novo.';

  @override
  String get flow_invitePartnerTitle => 'Convide seu parceiro';

  @override
  String get flow_invitePartnerBody => 'Envie um link. Quando seu parceiro entrar, seu espaço privado se abre.';

  @override
  String get flow_invitePartnerCreate => 'Criar meu convite';

  @override
  String get flow_invitePartnerLater => 'Convidar depois';

  @override
  String get flow_invitePartnerDone => 'Pronto';

  @override
  String get flow_pathOpenSpace => 'Você está em um espaço compartilhado. Para usar o Attune de outro jeito, encerre-o ou pause-o primeiro.';

  @override
  String get flow_inviteCodeRefused => 'Este código não funcionou. Ele pode ter expirado ou já ter sido usado. Peça um novo.';

  @override
  String get flow_inviteCodeAlreadyIn => 'Você já está em um espaço compartilhado, então este convite não pode ser usado.';

  @override
  String get flow_inviteCodeOffline => 'Não foi possível verificar esse código. Tente de novo quando estiver online.';

  @override
  String get flow_ageStopAccountBody => 'Você precisa ter 18 anos ou mais para usar o Attune. Sua conta está em espera.';

  @override
  String get flow_spaceTitle => 'Seu espaço';

  @override
  String get flow_settingsTooltip => 'Configurações';

  @override
  String get flow_spaceJournal => 'Diário';

  @override
  String get flow_spaceJournalLine => 'Notas que só você pode ler';

  @override
  String get flow_spaceQuizzes => 'Quizzes';

  @override
  String get flow_spaceQuizzesLine => 'Curtos, privados, sobre você';

  @override
  String get flow_spaceHealing => 'Cura';

  @override
  String get flow_spaceHealingLine => 'Depois de um término ou de uma perda';

  @override
  String get flow_firstStartHere => 'Diário pessoal';

  @override
  String get flow_firstWriteNote => 'Escreva sua primeira nota';

  @override
  String get flow_firstWriteNoteLine => 'Um lugar privado para colocar em palavras o seu dia e os seus pensamentos.';

  @override
  String get flow_firstQuiz => 'Faça uma olhada de 3 minutos em como você se conecta';

  @override
  String get flow_firstQuizLine => 'Um quiz curto e privado sobre como você costuma amar e se apoiar nas pessoas.';

  @override
  String get flow_firstSaved => 'Salvo, só para você.';

  @override
  String get flow_moreWays => 'Mais jeitos de usar o Attune';

  @override
  String get flow_moreInvite => 'Convidar um parceiro';

  @override
  String get flow_justMeSheetTitle => 'Usar o Attune só para você?';

  @override
  String get flow_justMeSheetBody => 'Encontros será pausado e ocultado. Ninguém é avisado. Você pode excluir seu perfil de Encontros nas configurações de Encontros.';

  @override
  String get flow_justMeSheetSwitch => 'Trocar';

  @override
  String get flow_waitWriteNote => 'Escreva uma primeira nota';

  @override
  String get flow_waitQuiz => 'Um quiz sobre você, para você';

  @override
  String get flow_waitReceipts => 'Quando seu parceiro entrar, as confirmações de leitura começam desativadas. Cada um de vocês pode ativá-las depois.';

  @override
  String get flow_inviteMenu => 'Opções do convite';

  @override
  String get flow_cancelThisInvite => 'Cancelar este convite';

  @override
  String get flow_cancelThisInviteTitle => 'Cancelar este convite?';

  @override
  String get flow_cancelThisInviteConfirm => 'Cancelar convite';

  @override
  String flow_waitReceiptsNamed(String partnerFirstName) {
    return 'Quando seu parceiro entrar, as confirmações de leitura começam desativadas. Você e $partnerFirstName podem ativá-las depois.';
  }

  @override
  String get flow_slotDatingTitle => 'Encontros';

  @override
  String get flow_slotReadyToDate => 'Pronto para\nconhecer alguém?';

  @override
  String get flow_slotDatingHow => 'O Attune apresenta você a até 3 pessoas por dia, no horário que você escolher, e conta por que vocês foram apresentados. Não tem deslizar nem ficar olhando perfis, e vocês só podem conversar quando os dois disserem sim.';

  @override
  String get flow_slotDatingBody => 'Até 3 apresentações por dia. Um match só quando os dois dizem sim.';

  @override
  String get flow_slotSetUp => 'Configurar Encontros';

  @override
  String get flow_slotNotReady => 'Não está pronto? Use o Attune só para mim';

  @override
  String flow_slotNotOpenTitle(String country) {
    return 'Encontros ainda não está disponível em $country';
  }

  @override
  String flow_slotNotOpenBody(String countries) {
    return 'Encontros está disponível em $countries. Estamos adicionando países um de cada vez.';
  }

  @override
  String flow_slotChangeCountry(String country) {
    return 'Não é $country? Mudar';
  }

  @override
  String get flow_slotChooseCountry => 'Escolha seu país';

  @override
  String get flow_slotClosedTitle => 'Encontros ainda não está disponível';

  @override
  String get flow_slotClosedBody => 'Ele abre um país de cada vez. Enquanto isso, seu diário, seus quizzes e a Cura estão aqui.';

  @override
  String flow_slotGentleWait(String date) {
    return 'Encontros abre para você em $date.';
  }

  @override
  String get flow_slotGentleWaitWhy => 'Esta pausa existe porque seu relacionamento terminou aqui. Não é um julgamento sobre você.';

  @override
  String get flow_slotHealing => 'A Cura está aqui se você quiser';

  @override
  String get flow_slotLocked => 'Encontros está bloqueado';

  @override
  String get flow_slotLockedLine => 'Digite seu PIN de segurança para mostrar';

  @override
  String get flow_lockTitle => 'Bloqueio de Encontros';

  @override
  String get flow_lockSubtitle => 'Pedir seu PIN de segurança antes de mostrar Encontros.';

  @override
  String get flow_slotGentleWaitNoDate => 'Encontros abre para você depois de uma pausa.';

  @override
  String get flow_pushTurnOn => 'Ativar';

  @override
  String get flow_pushAskR2 => 'Receba um aviso quando seu parceiro entrar';

  @override
  String flow_pushAskR2Named(String name) {
    return 'Receba um aviso quando $name entrar';
  }

  @override
  String get flow_reminderTitle => 'Lembrar-me de escrever';

  @override
  String get flow_reminderOff => 'Desativado';

  @override
  String flow_reminderWhen(String days, String time) {
    return '$days, $time';
  }

  @override
  String get flow_weekdaysMon => 'Segundas-feiras';

  @override
  String get flow_weekdaysTue => 'Terças-feiras';

  @override
  String get flow_weekdaysWed => 'Quartas-feiras';

  @override
  String get flow_weekdaysThu => 'Quintas-feiras';

  @override
  String get flow_weekdaysFri => 'Sextas-feiras';

  @override
  String get flow_weekdaysSat => 'Sábados';

  @override
  String get flow_weekdaysSun => 'Domingos';

  @override
  String get flow_weekdayMon => 'Seg';

  @override
  String get flow_weekdayTue => 'Ter';

  @override
  String get flow_weekdayWed => 'Qua';

  @override
  String get flow_weekdayThu => 'Qui';

  @override
  String get flow_weekdayFri => 'Sex';

  @override
  String get flow_weekdaySat => 'Sáb';

  @override
  String get flow_weekdaySun => 'Dom';

  @override
  String get flow_reminderSheetTitle => 'Quando devemos lembrar você?';

  @override
  String get flow_reminderSwitch => 'Lembrar-me';

  @override
  String get flow_reminderDays => 'Dias';

  @override
  String get flow_reminderEveryDay => 'Todos os dias';

  @override
  String get flow_reminderWeekdaysAll => 'Dias de semana';

  @override
  String get flow_reminderWeekends => 'Fins de semana';

  @override
  String get flow_reminderPickDay => 'Escolha pelo menos um dia.';

  @override
  String flow_reminderTimeHint(String start, String end) {
    return '$start - $end';
  }

  @override
  String get flow_reminderDay => 'Dia';

  @override
  String get flow_reminderTime => 'Horário';

  @override
  String get flow_reminderChangeTime => 'Mudar horário';

  @override
  String get flow_reminderTurnOn => 'Ativar';

  @override
  String get flow_reminderTurnOff => 'Desativar';

  @override
  String get flow_reminderNeedsPush => 'Os lembretes precisam de notificações.';

  @override
  String get flow_reminderTurnOnPush => 'Ativar notificações';

  @override
  String get flow_reminderReadFailed => 'Não foi possível carregar seu lembrete. Tente de novo.';

  @override
  String flow_reminderQuietHours(String start, String end) {
    return 'Os lembretes podem ser definidos das $start às $end.';
  }

  @override
  String get flow_howTitle => 'Como você usa o Attune';

  @override
  String get flow_howSubtitle => 'Em um relacionamento, em Encontros ou só para você';

  @override
  String get flow_howFooter => 'Seu diário, seus quizzes e a Cura continuam seus, qualquer que seja a sua escolha. Ninguém é avisado quando você muda isso.';

  @override
  String flow_sharedOpenTitle(String name) {
    return 'Você está em um espaço compartilhado com $name';
  }

  @override
  String get flow_yourPartner => 'seu parceiro';

  @override
  String get flow_sharedOpenBody => 'Para usar o Attune de outro jeito, encerre-o primeiro. Pausar mantém o espaço, só para leitura, por até 30 dias.';

  @override
  String get flow_sharedPause => 'Pausar nosso espaço compartilhado';

  @override
  String get flow_sharedEnd => 'Encerrar relacionamento';

  @override
  String get flow_notNow => 'Agora não';

  @override
  String get flow_joinAlreadyIn => 'Você já está em um relacionamento no Attune. Encerre-o primeiro para entrar em um novo.';

  @override
  String get flow_joinNotPossible => 'Não foi possível vincular estas contas. Se acha que isso está errado, fale com o suporte.';

  @override
  String get flow_joinOwn => 'Este é o seu próprio convite. Envie-o ao seu parceiro.';

  @override
  String get flow_joinInvalid => 'Não encontramos esse convite. Confira o código com a pessoa que o enviou.';

  @override
  String get flow_joinTryLater => 'Você verificou muitos códigos. Tente de novo daqui a pouco.';

  @override
  String get flow_inviteErrorSignUp => 'Termine primeiro de configurar sua conta e tente de novo.';

  @override
  String get flow_inviteErrorCap => 'Você já tem 3 convites esperando. Cancele um antes de enviar outro.';

  @override
  String get flow_inviteErrorAgeRequired => 'Adicione primeiro sua data de nascimento e depois envie seu convite.';

  @override
  String get flow_inviteErrorTryAgain => 'Não foi possível criar seu convite. Tente de novo.';

  @override
  String flow_inviteMsgSimpleOpen(String name) {
    return 'Oi, $name, queria que a gente experimentasse o Attune juntos. É um espaço privado só para nós dois.';
  }

  @override
  String get flow_inviteMsgSimpleOpenNoName => 'Oi, queria que a gente experimentasse o Attune juntos. É um espaço privado só para nós dois.';

  @override
  String flow_inviteMsgSimpleGet(String link) {
    return 'Baixe o app: $link';
  }

  @override
  String flow_inviteMsgCasualOpen(String name) {
    return 'Oi, $name! Achei um app para casais e pensei em nós. Privado, só você e eu.';
  }

  @override
  String get flow_inviteMsgCasualOpenNoName => 'Oi! Achei um app para casais e pensei em nós. Privado, só você e eu.';

  @override
  String flow_inviteMsgCasualGet(String link) {
    return 'Baixe aqui: $link';
  }

  @override
  String flow_inviteMsgPidginOpen(String name) {
    return '$name, bora testar o Attune? É um espaço privado só pra você e eu.';
  }

  @override
  String get flow_inviteMsgPidginOpenNoName => 'Bora testar o Attune? É um espaço privado só pra você e eu.';

  @override
  String flow_inviteMsgPidginGet(String link) {
    return 'Baixa aqui: $link';
  }

  @override
  String get flow_inviteMsgTapAgain => 'Já instalou? Toque no link de novo para entrar comigo.';

  @override
  String flow_inviteMsgYourCode(String code) {
    return 'Seu código: $code';
  }

  @override
  String get flow_inviteMsgFoundMyself => 'Achei isso sozinho. Só pensei que seria legal.';

  @override
  String get flow_inviteCodeServerError => 'Algo deu errado do nosso lado. Tente de novo.';

  @override
  String flow_invitePartnerBodyNamed(String name) {
    return 'Envie um link. Quando $name entrar, seu espaço privado se abre.';
  }

  @override
  String get flow_r1NameLabel => 'Primeiro nome da pessoa (opcional)';

  @override
  String get flow_r1NameHelper => 'Usado só na sua mensagem e neste celular.';

  @override
  String get flow_r1ToneTitle => 'Com que tom deve soar?';

  @override
  String get flow_r1ToneGroup => 'Escolha um dos estilos de mensagem';

  @override
  String get flow_r1ToneSimple => 'Simples';

  @override
  String get flow_r1ToneCasual => 'Descontraído';

  @override
  String get flow_r1TonePidgin => 'Pidgin';

  @override
  String get flow_r1FoundMyselfToggle => 'Adicionar: \'Achei isso sozinho. Só pensei que seria legal.\'';

  @override
  String get flow_r1PreviewTitle => 'O que seu parceiro vai ver';

  @override
  String flow_r1PreviewTitleNamed(String name) {
    return 'O que $name vai ver';
  }

  @override
  String get flow_r1Making => 'Criando seu convite';

  @override
  String get flow_r1CodePending => '(seu código)';

  @override
  String get flow_r1SendWhatsApp => 'Enviar pelo WhatsApp';

  @override
  String get flow_r1ShareOther => 'Compartilhar de outro jeito';

  @override
  String get flow_r1ShowQr => 'Mostrar QR code';

  @override
  String get flow_r1CopyCode => 'Copiar código';

  @override
  String get flow_r1CodeCopied => 'Código copiado.';

  @override
  String get flow_r1QrTitle => 'Seu código de convite';

  @override
  String get flow_r1QrSemantics => 'Um QR code para o seu link de convite';

  @override
  String flow_inviteCodeSemantics(String code) {
    return 'Código de convite $code';
  }

  @override
  String flow_ri3Title(String name) {
    return 'Entrar com $name?';
  }

  @override
  String get flow_ri3TitleUnnamed => 'Entrar com seu parceiro?';

  @override
  String flow_ri3Body(String name) {
    return '$name convidou você para um espaço privado no Attune.';
  }

  @override
  String get flow_ri3BodyUnnamed => 'Seu parceiro convidou você para um espaço privado no Attune.';

  @override
  String flow_ri3Button(String name) {
    return 'Entrar com $name';
  }

  @override
  String get flow_ri3ButtonUnnamed => 'Entrar';

  @override
  String get flow_joinOtherWay => 'Não era isso que você esperava? Escolha outro jeito de usar o Attune';

  @override
  String get flow_joinEnterAgain => 'Digitar o código de novo';

  @override
  String get flow_joinExpiredTitle => 'Este convite expirou.';

  @override
  String flow_joinExpired(String name) {
    return 'Peça para $name enviar um novo.';
  }

  @override
  String get flow_joinExpiredUnnamed => 'Peça para quem enviou mandar um novo.';

  @override
  String flow_joinAskWhatsApp(String name) {
    return 'Pedir a $name pelo WhatsApp';
  }

  @override
  String get flow_joinAskWhatsAppUnnamed => 'Pedir pelo WhatsApp';

  @override
  String flow_joinExpiredMessage(String name) {
    return 'Oi, $name, meu convite do Attune expirou. Você pode me enviar um novo?';
  }

  @override
  String get flow_joinExpiredMessageUnnamed => 'Oi, meu convite do Attune expirou. Você pode me enviar um novo?';

  @override
  String get flow_joinChecking => 'Verificando seu convite';

  @override
  String flow_linkedTitle(String couple) {
    return 'Boas-vindas, $couple';
  }

  @override
  String flow_linkedBody(String name) {
    return 'Seu espaço privado com $name está aberto.';
  }

  @override
  String get flow_linkedBodyUnnamed => 'Seu espaço privado com seu parceiro está aberto.';

  @override
  String flow_pushAskR4(String name) {
    return 'Receba um aviso quando $name enviar uma mensagem';
  }

  @override
  String get flow_pushAskR4Unnamed => 'Receba um aviso quando seu parceiro enviar uma mensagem';

  @override
  String get flow_inviteErrorNotPossible => 'Não foi possível criar seu convite. Se acha que isso está errado, fale com o suporte.';

  @override
  String get flow_guideWaitLine => 'Se isso demorar um pouco, vamos sugerir um espaço privado de reflexão.';

  @override
  String get flow_guideReflectTitle => 'Um espaço privado enquanto você espera';

  @override
  String get flow_guideReflectBody => 'Suas reflexões ficam privadas, só para você.';

  @override
  String get flow_guideOpenJournal => 'Abrir seu diário';

  @override
  String get flow_guideWeekTitle => 'Já faz uma semana';

  @override
  String flow_guideWeekBody(String name) {
    return 'Seu convite para $name completou a semana. O que você gostaria de fazer?';
  }

  @override
  String get flow_guideWeekBodyUnnamed => 'Seu convite para seu parceiro completou a semana. O que você gostaria de fazer?';

  @override
  String get flow_guideKeepWaiting => 'Continuar esperando';

  @override
  String get flow_guideSendNew => 'Enviar um novo convite';

  @override
  String get flow_guideSendNewHelper => 'Envie para o mesmo número ou para outro.';

  @override
  String get flow_guideOnMyOwn => 'Usar o Attune sozinho por enquanto';

  @override
  String flow_day30(String name) {
    return 'Quer enviar um novo convite para $name?';
  }

  @override
  String get flow_day30Unnamed => 'Quer enviar um novo convite para seu parceiro?';

  @override
  String get flow_day30Dismiss => 'Dispensar';

  @override
  String get flow_r3SendAgain => 'Enviar de novo';

  @override
  String flow_invitePartnerNamed(String name) {
    return 'Convidar $name';
  }

  @override
  String get aboutUs_title => 'Sobre nós';

  @override
  String aboutUs_step(int step, int total) {
    return '$step de $total';
  }

  @override
  String aboutUs_stepSemantics(int step, int total) {
    return 'Pergunta $step de $total';
  }

  @override
  String get aboutUs_skip => 'Pular';

  @override
  String get aboutUs_done => 'Pronto';

  @override
  String get aboutUs_save => 'Salvar';

  @override
  String get aboutUs_saving => 'Salvando…';

  @override
  String get aboutUs_saved => 'Salvo';

  @override
  String get aboutUs_moreAboutBody => 'Qualquer um de vocês pode mudar isso. Nunca é usado para dar nota nem para classificar vocês.';

  @override
  String aboutUs_moreAboutDraft(String name) {
    return 'Antes de $name entrar, suas respostas são um rascunho que só você vê. Quando $name entrar, suas respostas viram o Sobre nós de vocês dois.';
  }

  @override
  String get aboutUs_moreAboutDraftUnnamed => 'Antes de seu parceiro entrar, suas respostas são um rascunho que só você vê. Quando seu parceiro entrar, suas respostas viram o Sobre nós de vocês dois.';

  @override
  String get aboutUs_stageQuestion => 'O que melhor descreve vocês dois agora?';

  @override
  String get aboutUs_stageDating => 'Namorando';

  @override
  String get aboutUs_stageEngaged => 'Noivos';

  @override
  String get aboutUs_stageMarried => 'Casados';

  @override
  String get aboutUs_stageOther => 'Outra coisa';

  @override
  String get aboutUs_stageEngagedHelper => 'Planejando se casar, inclusive depois do pedido formal à família (o \"knocking\") e antes do casamento.';

  @override
  String get aboutUs_stageMarriedHelper => 'Qualquer tipo de casamento: tradicional, religioso ou civil.';

  @override
  String get aboutUs_stageWordsLabel => 'Com suas palavras';

  @override
  String get aboutUs_sinceQuestion => 'Quando vocês dois ficaram juntos?';

  @override
  String get aboutUs_sinceWhy => 'Para podermos lembrar o aniversário de vocês. Se você não tem certeza da data exata, escolha uma perto de algo marcante daquela época.';

  @override
  String get aboutUs_monthLabel => 'Mês';

  @override
  String get aboutUs_yearLabel => 'Ano';

  @override
  String get aboutUs_dayLabel => 'Dia';

  @override
  String get aboutUs_monthOptional => 'Mês (opcional)';

  @override
  String get aboutUs_dayOptional => 'Dia (opcional)';

  @override
  String get aboutUs_notSure => 'Não tenho certeza';

  @override
  String get aboutUs_sinceChoose => 'Escolha uma data';

  @override
  String aboutUs_togetherYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n anos',
      one: '1 ano',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n meses',
      one: '1 mês',
    );
    return '$_temp0';
  }

  @override
  String aboutUs_togetherDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get aboutUs_togetherToday => 'Começando hoje';

  @override
  String aboutUs_anniversaryIn(String span) {
    return 'O próximo aniversário de vocês é daqui a $span';
  }

  @override
  String get aboutUs_anniversaryIsToday => 'O aniversário de vocês é hoje';

  @override
  String get aboutUs_stageCheerDating => 'Conhecer um ao outro é uma aventura à parte.';

  @override
  String get aboutUs_stageCheerEngaged => 'Uma promessa feita. À estrada que vem pela frente.';

  @override
  String get aboutUs_stageCheerMarried => 'Duas vidas, uma história. A cada capítulo.';

  @override
  String get aboutUs_stageCheerOther => 'Cada relacionamento é uma história própria. O de vocês também.';

  @override
  String get aboutUs_livingCheerTogether => 'Dividindo uma casa e todos os momentos do dia a dia nela.';

  @override
  String get aboutUs_livingCheerNearby => 'Por perto, com um pouco de espaço só de vocês.';

  @override
  String get aboutUs_livingCheerFar => 'A quilômetros de distância, e ainda assim perto.';

  @override
  String get aboutUs_cheerNew => 'Toda história começa em algum lugar. À de vocês.';

  @override
  String get aboutUs_cheerYears => 'Vejam até onde vocês chegaram juntos.';

  @override
  String get aboutUs_cheerFive => 'Anos escolhendo um ao outro.';

  @override
  String get aboutUs_cheerDecade => 'Uma década ou mais. Isso merece ser celebrado.';

  @override
  String get aboutUs_sinceSuggestions => 'Datas sugeridas';

  @override
  String get aboutUs_errorFuture => 'Essa data está no futuro.';

  @override
  String get aboutUs_errorNoSuchDate => 'Confira o dia e o mês.';

  @override
  String get aboutUs_errorNeedsYear => 'Escolha um ano.';

  @override
  String get aboutUs_marryQuestion => 'Em que ano vocês se casaram?';

  @override
  String aboutUs_ceremonyN(int n) {
    return 'Cerimônia $n';
  }

  @override
  String get aboutUs_ceremonyLabelGroup => 'Que tipo de cerimônia? (opcional)';

  @override
  String get aboutUs_labelCustomary => 'Tradicional';

  @override
  String get aboutUs_labelChurch => 'Igreja';

  @override
  String get aboutUs_labelMosque => 'Mesquita';

  @override
  String get aboutUs_labelCivil => 'Civil';

  @override
  String get aboutUs_labelOther => 'Outra';

  @override
  String get aboutUs_addCeremony => 'Teve mais de uma cerimônia? Adicione outra';

  @override
  String get aboutUs_removeCeremony => 'Remover esta cerimônia';

  @override
  String get aboutUs_livingQuestion => 'Como vocês dois moram?';

  @override
  String get aboutUs_livingTogether => 'Juntos';

  @override
  String get aboutUs_livingApartNearby => 'Separados, por perto';

  @override
  String get aboutUs_livingLongDistance => 'À distância';

  @override
  String get aboutUs_livingWhy => 'Para que planos, mapas e lembretes combinem com o jeito como vocês vivem.';

  @override
  String get aboutUs_childrenQuestion => 'Há crianças na vida de vocês dois?';

  @override
  String get aboutUs_childrenNo => 'Não';

  @override
  String get aboutUs_childrenYes => 'Sim';

  @override
  String get aboutUs_childrenExpecting => 'Estamos esperando';

  @override
  String get aboutUs_childrenPreferNot => 'Prefiro não dizer';

  @override
  String get aboutUs_childrenWhy => 'Para que ideias e lembretes combinem com a sua família.';

  @override
  String get aboutUs_anniversaryQuestion => 'Devemos lembrar vocês do aniversário de vocês?';

  @override
  String get aboutUs_anniversarySwitch => 'Lembrar vocês';

  @override
  String get aboutUs_anniversaryTogether => 'O dia em que vocês ficaram juntos';

  @override
  String aboutUs_anniversaryCeremony(String label, String year) {
    return 'Cerimônia $label, $year';
  }

  @override
  String aboutUs_anniversaryCeremonyPlain(String year) {
    return 'Cerimônia, $year';
  }

  @override
  String get aboutUs_anniversaryWhatDay => 'Que dia foi?';

  @override
  String get aboutUs_rowSince => 'Juntos desde';

  @override
  String get aboutUs_rowStage => 'O relacionamento de vocês';

  @override
  String get aboutUs_rowCeremonies => 'Suas cerimônias';

  @override
  String get aboutUs_rowLiving => 'Como vocês moram';

  @override
  String get aboutUs_rowChildren => 'Filhos';

  @override
  String get aboutUs_rowAnniversary => 'Lembrete de aniversário';

  @override
  String get aboutUs_notAnswered => 'Ainda sem resposta';

  @override
  String get aboutUs_anniversaryOff => 'Desativado';

  @override
  String aboutUs_ceremonyLine(String label, String year) {
    return '$label, $year';
  }

  @override
  String aboutUs_changedBy(String name) {
    return 'Alterado por $name';
  }

  @override
  String get aboutUs_changedByYou => 'Alterado por você';

  @override
  String get aboutUs_changedByPartner => 'Alterado pelo seu parceiro';

  @override
  String get aboutUs_footer => 'Qualquer um de vocês pode mudar isso. Nunca é usado para dar nota nem para classificar vocês.';

  @override
  String aboutUs_readOnlyUntil(String date) {
    return 'Você pode ler isto até $date.';
  }

  @override
  String get aboutUs_pendingSync => 'Salvo neste celular. Será compartilhado quando você voltar a ficar online.';

  @override
  String get aboutUs_loadFailed => 'Não foi possível carregar o Sobre nós. Confira sua conexão e tente de novo.';

  @override
  String get aboutUs_answerQuestions => 'Responder a algumas perguntas';

  @override
  String get aboutUs_rowEditHint => 'Mudar';

  @override
  String get aboutUs_errorAnniversaryNeedsDay => 'O lembrete de aniversário precisa da data completa. Escolha o dia ou desative o lembrete primeiro.';

  @override
  String get aboutUs_errorReadOnly => 'O Sobre nós não pode ser alterado agora.';

  @override
  String get aboutUs_errorWordsTooLong => 'Use até 40 caracteres.';

  @override
  String get aboutUs_cardTitle => 'Sobre nós';

  @override
  String aboutUs_cardBody(String name) {
    return 'Algumas perguntas fáceis sobre vocês dois. Pule qualquer uma. $name vê suas respostas depois de entrar.';
  }

  @override
  String get aboutUs_cardBodyUnnamed => 'Algumas perguntas fáceis sobre vocês dois. Pule qualquer uma. Seu parceiro vê suas respostas depois de entrar.';

  @override
  String aboutUs_chatCardBody(String couple) {
    return 'Algumas respostas rápidas para que planos, lembretes e ideias combinem com $couple.';
  }

  @override
  String get aboutUs_chatCardBodyUnnamed => 'Algumas respostas rápidas para que planos, lembretes e ideias combinem com o relacionamento de vocês.';

  @override
  String get aboutUs_chatCardHidden => 'Oculto. O Sobre nós continua em Configurações, em O relacionamento de vocês.';

  @override
  String get aboutUs_settingsSubtitle => 'Quando ficaram juntos, onde moram e mais';

  @override
  String get aboutUs_reminderFollows => 'Este lembrete segue o Sobre nós';

  @override
  String get aboutUs_reminderChange => 'Mudar no Sobre nós';

  @override
  String get aboutUs_reminderStopTitle => 'O lembrete de aniversário vai parar';

  @override
  String get aboutUs_reminderStopBody => 'Ele segue a data desta cerimônia. Pode seguir o dia em que vocês ficaram juntos.';

  @override
  String get aboutUs_reminderStopOff => 'Desativar';

  @override
  String get aboutUs_reminderOffline => 'Não foi possível verificar este lembrete. Confira sua conexão e tente de novo.';

  @override
  String get aboutUs_reminderTimes => 'Horários e nota do lembrete';

  @override
  String get aboutUs_reminderLocked => 'A data, o título e o tipo seguem o Sobre nós.';

  @override
  String get aboutUs_anniversaryHandMade => 'Você já tem um lembrete de aniversário, então não vamos adicionar outro.';

  @override
  String get flow_dormantTitle => 'Boas-vindas ao Attune';

  @override
  String get flow_dormantBody => 'Vamos configurar tudo para você.';

  @override
  String get flow_dormantNew => 'Sou novo no Attune';

  @override
  String get flow_dormantUsedBefore => 'Já usou o Attune com este número? Fale com o suporte';

  @override
  String get flow_dormantFailed => 'Não conseguimos acessar o Attune. Confira sua conexão e tente de novo.';

  @override
  String get flow_dormantTryLater => 'Tentativas demais. Tente de novo em uma hora.';

  @override
  String get flow_dormantExpired => 'Demorou demais. Digite seu número de novo.';

  @override
  String get flow_freshStartTitle => 'Mais um código para terminar';

  @override
  String flow_freshStartBody(String phone) {
    return 'Vamos enviar um novo código para $phone.';
  }

  @override
  String get flow_freshStartSend => 'Enviar código';

  @override
  String get flow_dobSettingsTitle => 'Data de nascimento';

  @override
  String get flow_dobSettingsSubtitle => 'Só a sua idade é mostrada, nunca a data';

  @override
  String flow_dobSettingsAge(int age) {
    return 'Sua idade: $age';
  }

  @override
  String get flow_dobSettingsNoAge => 'Ainda não temos sua data de nascimento.';

  @override
  String flow_dobSettingsFixUntil(String date) {
    return 'Se estiver errada, você pode corrigir uma vez, até $date.';
  }

  @override
  String get flow_dobSettingsContact => 'Para mudar isso, fale com o suporte.';

  @override
  String get flow_dobSettingsFix => 'Corrigir um erro';

  @override
  String get flow_dobFixTitle => 'Corrija sua data de nascimento';

  @override
  String get flow_dobFixSaved => 'Salvo.';

  @override
  String get flow_dobSettingsLoadFailed => 'Não foi possível carregar isso. Confira sua conexão e tente de novo.';

  @override
  String get support_childReportTitle => 'Relatar uma preocupação sobre uma criança';

  @override
  String get support_childReportSubtitle => 'Uma pessoa da nossa equipe lê cada relato';

  @override
  String get support_childReportBody => 'Conte o que você viu e onde. Uma pessoa da nossa equipe lê cada relato. Se uma criança está em perigo agora, ligue para o número de emergência da sua região.';

  @override
  String get support_childReportWhere => 'Onde você viu isso?';

  @override
  String get support_childReportChat => 'Conversa';

  @override
  String get support_childReportStories => 'Stories';

  @override
  String get support_childReportOpinions => 'Opiniões';

  @override
  String get support_childReportDating => 'Encontros';

  @override
  String get support_childReportElsewhere => 'Em outro lugar';

  @override
  String get support_childReportDetails => 'O que você viu?';

  @override
  String get support_childReportNoScreenshot => 'Não faça captura de tela, não salve nem encaminhe nada do que você viu. Diga onde está, e nós encontramos.';

  @override
  String support_childReportCount(int count, int max) {
    return '$count de $max';
  }

  @override
  String get support_childReportSend => 'Enviar relato';

  @override
  String get support_childReportThanks => 'Obrigado. Recebemos seu relato.';

  @override
  String support_childReportLimit(String email) {
    return 'Você enviou 5 relatos hoje. Para nos contar mais, envie um e-mail para $email.';
  }

  @override
  String get support_childReportFailed => 'Não foi possível enviar isto. Confira sua conexão e tente de novo.';

  @override
  String get support_childReportDone => 'Pronto';

  @override
  String get support_childReportTooLong => 'Isto está longo demais. Use no máximo 2.000 caracteres.';

  @override
  String support_childReportInvalid(String email) {
    return 'Não foi possível enviar isto como está escrito. Deixe mais curto e tente de novo, ou envie um e-mail para $email.';
  }

  @override
  String get support_resourcesTitle => 'Recursos de apoio';

  @override
  String get support_resourcesIntro => 'Se algo não parece seguro, estes contatos e recursos de planejamento podem ser úteis.';

  @override
  String get support_resourcesNoEmergencyService => 'O Attune não pode avaliar uma emergência nem chamar ajuda por você.';

  @override
  String get support_quickExit => 'Saída rápida';

  @override
  String get support_quickExitHowTitle => 'Como funciona o Sair agora';

  @override
  String get support_quickExitHow => 'O Attune é coberto na hora. Por trás da cobertura, ele apaga o que guarda neste celular: o widget da tela inicial e o plano da tela de bloqueio, os blocos e pins de mapa salvos e as imagens de stories. Na próxima vez que o Attune abrir, ele pede seu PIN de segurança, se você tiver definido um. No Android, o Attune também fecha. No iPhone, deslize para cima para sair.';

  @override
  String get support_quickExitBody => 'Toque para sair do app e mostrar uma tela neutra.';

  @override
  String get support_exitNow => 'Sair agora';

  @override
  String get support_notNow => 'Não é relevante agora';

  @override
  String support_helpFor(String country) {
    return 'Ajuda para $country';
  }

  @override
  String get support_changeCountry => 'Mudar';

  @override
  String support_changeCountryLabel(String country) {
    return 'Mudar país. Mostrando agora $country';
  }

  @override
  String get support_chooseCountry => 'Escolha seu país para ver ajuda perto de você.';

  @override
  String get support_chooseCountryButton => 'Escolher um país';

  @override
  String get support_loading => 'Procurando ajuda perto de você';

  @override
  String get support_emergencyHeading => 'Em uma emergência';

  @override
  String get support_anywhereHeading => 'Em qualquer lugar do mundo';

  @override
  String get support_categoryEmergency => 'Emergência';

  @override
  String get support_categoryDv => 'Violência doméstica';

  @override
  String get support_categoryCrisis => 'Alguém para conversar agora';

  @override
  String get support_categorySexualAssault => 'Violência sexual';

  @override
  String get support_categorySextortion => 'Ameaças de divulgar imagens';

  @override
  String get support_categoryChildSafety => 'Uma criança em risco';

  @override
  String get support_categoryYouth => 'Para jovens';

  @override
  String get support_categoryLgbtqLegal => 'Ajuda LGBTQ+ e jurídica';

  @override
  String get support_categoryGrief => 'Luto';

  @override
  String get support_categoryPerinatal => 'Gravidez e pós-parto';

  @override
  String get support_categoryAddiction => 'Álcool, drogas e jogos de azar';

  @override
  String get support_categoryFinancialControl => 'Dinheiro e controle';

  @override
  String get support_notPolice => 'Não é a polícia';

  @override
  String get support_police => 'Polícia';

  @override
  String support_call(String number) {
    return 'Ligar para $number';
  }

  @override
  String support_text(String number) {
    return 'Enviar SMS para $number';
  }

  @override
  String get support_whatsapp => 'WhatsApp';

  @override
  String get support_website => 'Site';

  @override
  String support_callConfirmTitle(String number) {
    return 'Ligar para $number?';
  }

  @override
  String get support_callConfirmBody => 'As ligações podem aparecer no histórico de chamadas do seu celular.';

  @override
  String get support_callConfirmCall => 'Ligar';

  @override
  String support_textConfirmTitle(String number) {
    return 'Enviar SMS para $number?';
  }

  @override
  String get support_textConfirmBody => 'As mensagens podem ficar no seu celular.';

  @override
  String support_linkConfirmTitle(String site) {
    return 'Abrir $site?';
  }

  @override
  String get support_linkConfirmBody => 'Pode aparecer no histórico do seu navegador.';

  @override
  String get support_open => 'Abrir';

  @override
  String get support_cancel => 'Cancelar';

  @override
  String support_unsupported(String country) {
    return 'Ainda não temos uma lista verificada para $country.';
  }

  @override
  String support_noFocusList(String country) {
    return 'Ainda não temos uma lista verificada para isto em $country.';
  }

  @override
  String get support_findHelpline => 'Encontrar uma linha de ajuda';

  @override
  String get support_localEmergency => 'Em uma emergência, ligue para o número de emergência da sua região.';

  @override
  String get support_griefTitle => 'Apoio para o luto';

  @override
  String get support_youthTitle => 'Apoio para jovens';

  @override
  String get support_writeInJournal => 'Escreva sobre isso no seu diário';

  @override
  String get support_settingsTitle => 'Encontrar apoio';

  @override
  String get support_settingsSubtitle => 'Linhas de ajuda de onde você está';

  @override
  String get support_cannotOpen => 'Isso não abriu aqui. Tente em outro celular ou computador.';

  @override
  String get flow_healingChoiceTitle => 'O que aconteceu?';

  @override
  String get flow_healingBreakup => 'Um término';

  @override
  String get flow_healingLoss => 'Alguém que eu amo morreu';

  @override
  String get support_whatsappConfirmBody => 'A conversa pode ficar no WhatsApp do seu celular.';

  @override
  String get support_back => 'Voltar';

  @override
  String get opinions_filterContactInfo => 'Números de telefone, e-mails, links e nomes de usuário não podem ir em Opiniões. Eles podem identificar você ou outra pessoa. Tire isso e publique de novo.';

  @override
  String get opinions_filterSlur => 'Isto inclui uma palavra que ataca as pessoas pelo que elas são. Opiniões não permite isso.';

  @override
  String get opinions_filterExplicit => 'Opiniões não permite conteúdo sexual. Você pode descrever o que aconteceu sem palavras explícitas.';

  @override
  String get opinions_filterQuoted => 'O comentário ao qual você está respondendo não pode ser citado em Opiniões. Suas próprias palavras não têm problema. Feche a resposta e publique de novo.';

  @override
  String get opinions_filterPollOption => 'Está em uma das opções da sua enquete.';

  @override
  String get support_needSupportNow => 'Precisa de apoio agora?';

  @override
  String get opinions_reportAtRisk => 'Alguém pode estar em risco';

  @override
  String get opinions_atRiskThanks => 'Obrigado. Uma pessoa da nossa equipe vai olhar isto em breve. Se alguém está em perigo agora, ligue para o número de emergência da sua região.';

  @override
  String get opinions_atRiskSeeNumbers => 'Ver números de emergência';

  @override
  String get opinions_atRiskClose => 'Fechar';

  @override
  String get opinions_reportFailed => 'Não foi possível enviar sua denúncia. Tente de novo.';

  @override
  String get opinions_reportSent => 'Obrigado. Sua denúncia foi enviada.';

  @override
  String get opinions_reportSending => 'Enviando sua denúncia';

  @override
  String get journal_supportCardBody => 'Se as coisas parecem pesadas agora, você não precisa carregar isso sozinho. O apoio está aqui, se você quiser.';

  @override
  String get journal_supportSeeSupport => 'Ver apoio';

  @override
  String get journal_supportNotNow => 'Agora não';

  @override
  String get journal_supportPatternsAway => 'Os padrões vão aparecer aqui de novo mais tarde';

  @override
  String get journal_supportPatternsAwayBody => 'Suas anotações estão salvas e continuam privadas, só suas.';

  @override
  String get journalPurpose_title => 'Para que você gostaria de usar este diário?';

  @override
  String get journalPurpose_hint => 'Sua primeira anotação vai começar com uma pergunta que combine. Nada aqui é compartilhado.';

  @override
  String get journalPurpose_understand => 'Para me entender melhor';

  @override
  String get journalPurpose_workThrough => 'Para trabalhar algo que estou vivendo';

  @override
  String get journalPurpose_patterns => 'Para notar meus padrões';

  @override
  String get journalPurpose_skip => 'Pular';

  @override
  String get journalStart_title => 'Por onde você está começando';

  @override
  String get journalStart_bodyNone => 'Um quiz curto pode dar um ponto de partida aos seus padrões. A escolha é sua.';

  @override
  String get journalStart_bodySome => 'A partir dos seus quizzes.';

  @override
  String get journalStart_lovingOffer => 'O que é carinhoso';

  @override
  String get journalStart_lovingOfferHint => 'Cinco avaliações, menos de um minuto';

  @override
  String get journalStart_attachmentOffer => 'Estilo de apego';

  @override
  String get journalStart_attachmentOfferHint => '25 perguntas, cerca de 5 minutos';

  @override
  String journalStart_lovingLine(String ways) {
    return 'O que é carinhoso para você: $ways.';
  }

  @override
  String journalStart_lovingLineLittle(String ways) {
    return 'O que é um pouco carinhoso para você: $ways.';
  }

  @override
  String journalStart_attachmentLine(String sentence) {
    return 'Como você costuma se conectar: $sentence';
  }

  @override
  String get journalStart_seeMore => 'Ver mais';

  @override
  String get journalStart_loading => 'Carregando por onde você está começando';

  @override
  String get dating_gentleWaitTitle => 'Antes de começar';

  @override
  String dating_gentleWaitBody(String endDate, String openDate) {
    return 'Seu relacionamento no Attune terminou em $endDate. Encontros abre para você em $openDate, quando seu espaço compartilhado se fecha. Se vocês dois o fecharem antes, Encontros abre nesse momento.';
  }

  @override
  String get dating_gentleWaitNotJudgement => 'Esta pausa existe porque seu relacionamento terminou aqui. Não é um julgamento sobre você.';

  @override
  String get dating_gentleWaitQuestionsTitle => 'Três perguntas, só para você';

  @override
  String get dating_gentleWaitQuestionsHint => 'Só você vê estas respostas, e nada recebe nota.';

  @override
  String get dating_gentleWaitQuestion1 => 'O que você quer levar para o seu próximo relacionamento?';

  @override
  String get dating_gentleWaitQuestion2 => 'O que você espera agora?';

  @override
  String get dating_gentleWaitQuestion3 => 'Como você vai saber se precisa de mais tempo?';

  @override
  String dating_gentleWaitAnswerCount(int count, int max) {
    return '$count de $max caracteres';
  }

  @override
  String get dating_gentleWaitSave => 'Salvar minhas respostas';

  @override
  String get dating_gentleWaitSaved => 'Suas respostas foram salvas.';

  @override
  String get dating_gentleWaitHealing => 'A Cura está aqui se você quiser. Ela existe para ajudar e nunca é obrigatória.';

  @override
  String get dating_gentleWaitSetUp => 'Configurar Encontros agora';

  @override
  String get dating_offline => 'Você está offline. Encontros precisa de conexão.';

  @override
  String get dating_connectToSave => 'Conecte-se para salvar esta resposta.';

  @override
  String get dating_errorGeneric => 'Algo deu errado. Tente de novo.';

  @override
  String get dating_retry => 'Tentar de novo';

  @override
  String get dating_gentleWaitClear => 'Apagar minhas respostas';

  @override
  String get dating_gentleWaitCleared => 'Suas respostas foram apagadas.';

  @override
  String get dating_gentleWaitBusy => 'Isso está demorando um pouco mais que o normal. Suas respostas continuam aqui, então tente de novo daqui a pouco.';

  @override
  String get dating_busy => 'Isso está demorando um pouco mais que o normal. Tente de novo daqui a pouco.';

  @override
  String get dating_gentleWaitClearBusy => 'Isso está demorando um pouco mais que o normal. Tente apagar de novo daqui a pouco.';

  @override
  String dating_gentleWaitBodyNoShortcut(String endDate, String openDate) {
    return 'Seu relacionamento no Attune terminou em $endDate. Encontros abre para você em $openDate.';
  }

  @override
  String get dating_unlockButton => 'Digitar meu PIN';

  @override
  String get dating_sectionReverify => 'Confirme que é você neste celular para ver Encontros.';

  @override
  String get dating_gentleWaitNotEligible => 'Encontros não está disponível nesta conta agora, então suas respostas não foram salvas.';

  @override
  String get dating_countryUk => 'o Reino Unido';

  @override
  String dating_countryWithRegions(String country, String regions) {
    return '$country ($regions)';
  }

  @override
  String dating_sectionNotOpen(String country) {
    return 'Encontros ainda não está disponível em $country.';
  }

  @override
  String dating_sectionRegionOpenOnly(String regions) {
    return 'Por enquanto, Encontros está disponível em $regions.';
  }

  @override
  String get dating_tellMe => 'Avise-me quando chegar';

  @override
  String dating_tellMeRegion(String region) {
    return 'Avise-me quando estiver disponível em $region';
  }

  @override
  String get dating_tellMeDone => 'Vamos avisar você. Você pode desativar isso em Configurações.';

  @override
  String get dating_tellMeOff => 'Desativar isso';

  @override
  String dating_notOpenTitle(String country) {
    return 'Encontros ainda não está disponível em $country';
  }

  @override
  String dating_notOpenBody(String countries) {
    return 'O Attune abre Encontros um país de cada vez, para podermos mantê-lo seguro e bem cuidado. Agora ele está disponível em $countries.';
  }

  @override
  String dating_notOpenRegionTitle(String regions) {
    return 'Por enquanto, Encontros está disponível em $regions';
  }

  @override
  String get dating_notOpenRegionBody => 'Vamos abrir outras regiões assim que pudermos cuidar bem delas.';

  @override
  String get dating_justForMe => 'Usar o Attune só para mim';

  @override
  String get dating_sectionNotStarted => 'Conheça algumas pessoas por dia. Só quando for mútuo.';

  @override
  String get dating_sectionFinish => 'Terminar de configurar Encontros';

  @override
  String dating_sectionFirstDrop(String date, String time) {
    return 'Suas primeiras apresentações chegam $date às $time.';
  }

  @override
  String get dating_sectionActive => 'Encontros está ativado. Suas apresentações vão aparecer aqui.';

  @override
  String get dating_sectionPaused => 'Encontros está pausado. Ninguém novo vê você.';

  @override
  String get dating_resume => 'Retomar';

  @override
  String get dating_sectionPausedRelationship => 'Encontros fica pausado enquanto você tem um espaço compartilhado no Attune.';

  @override
  String dating_sectionSameGenderNote(String country) {
    return 'Apresentações entre pessoas do mesmo gênero não estão disponíveis em $country agora. Removemos essa opção do seu perfil.';
  }

  @override
  String get dating_why => 'Por quê?';

  @override
  String dating_whyBody(String country) {
    return 'Em $country, relacionamentos entre pessoas do mesmo gênero podem trazer risco legal, e pessoas já foram alvo por meio de apps de encontros, inclusive de gente que elas conhecem. Até podermos proteger as pessoas de verdade aqui, o Attune só apresenta homens e mulheres entre si. Nada do que você escolher aqui é guardado se você não continuar. Vamos rever isso depois de uma consultoria jurídica e de conversar com grupos locais.';
  }

  @override
  String get dating_close => 'Fechar';

  @override
  String get dating_chooseAgain => 'Escolher de novo';

  @override
  String get dating_sectionAway => 'Encontros fica oculto enquanto você está fora.';

  @override
  String get dating_sectionRestricted => 'Sua conta de Encontros está restrita. O resto do Attune funciona como de costume.';

  @override
  String get dating_sectionHold => 'Seu perfil de Encontros está pausado enquanto analisamos algo.';

  @override
  String get dating_sectionAgeReview => 'Precisamos confirmar sua idade antes de você poder usar Encontros.';

  @override
  String get dating_sectionUnavailable => 'Encontros não está disponível nesta conta agora.';

  @override
  String get dating_sectionLockedLabel => 'Encontros, bloqueado';

  @override
  String get dating_settingsTitle => 'Configurações de Encontros';

  @override
  String get dating_settingsNotice => 'Avise-me quando Encontros abrir';

  @override
  String get dating_settingsClearReflection => 'Apagar minhas respostas às três perguntas';

  @override
  String get dating_errorPathNotDating => 'Escolha Encontros em Como você usa o Attune para continuar.';

  @override
  String get dating_openHowYouUse => 'Como você usa o Attune';

  @override
  String get dating_errorResumeGates => 'Encontros não pode ser retomado nesta conta agora.';

  @override
  String get dating_errorConsent => 'Concorde de novo com os termos de Encontros para continuar.';

  @override
  String get dating_errorIncomplete => 'Termine primeiro de configurar Encontros.';

  @override
  String get dating_errorRateLimited => 'Você fez isso muitas vezes hoje. Tente de novo amanhã.';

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
  String get dating_side_gh_tema => 'Tema e Ashaiman';

  @override
  String get dating_side_gh_kumasi => 'Kumasi';

  @override
  String get dating_side_gh_outside_kumasi => 'Fora de Kumasi';

  @override
  String get dating_region_gb_tlc => 'Nordeste';

  @override
  String get dating_region_gb_tld => 'Noroeste';

  @override
  String get dating_region_gb_tle => 'Yorkshire e Humber';

  @override
  String get dating_region_gb_tlf => 'East Midlands';

  @override
  String get dating_region_gb_tlg => 'West Midlands';

  @override
  String get dating_region_gb_tlh => 'Leste da Inglaterra';

  @override
  String get dating_region_gb_tli => 'Londres';

  @override
  String get dating_region_gb_tlj => 'Sudeste';

  @override
  String get dating_region_gb_tlk => 'Sudoeste';

  @override
  String get dating_region_gb_tll => 'País de Gales';

  @override
  String get dating_region_gb_tlm => 'Escócia';

  @override
  String get dating_region_gb_tln => 'Irlanda do Norte';

  @override
  String get dating_noticeNotEligible => 'Não podemos configurar isso nesta conta.';

  @override
  String get dating_faith_christian => 'Cristianismo';

  @override
  String get dating_faith_muslim => 'Islamismo';

  @override
  String get dating_faith_traditional => 'Tradicional';

  @override
  String get dating_faith_hindu => 'Hinduísmo';

  @override
  String get dating_faith_sikh => 'Sikhismo';

  @override
  String get dating_faith_jewish => 'Judaísmo';

  @override
  String get dating_faith_buddhist => 'Budismo';

  @override
  String get dating_faith_other => 'Outra';

  @override
  String get dating_faith_none => 'Nenhuma';

  @override
  String get dating_faith_prefer_not_to_say => 'Prefiro não dizer';

  @override
  String get dating_denomination_catholic => 'Catolicismo';

  @override
  String get dating_denomination_anglican => 'Anglicana';

  @override
  String get dating_denomination_methodist => 'Metodista';

  @override
  String get dating_denomination_presbyterian => 'Presbiteriana';

  @override
  String get dating_denomination_pentecostal_charismatic => 'Pentecostal ou Carismática';

  @override
  String get dating_denomination_seventh_day_adventist => 'Adventista do Sétimo Dia';

  @override
  String get dating_denomination_other_christian => 'Outra cristã';

  @override
  String get dating_denomination_church_of_england_anglican => 'Igreja da Inglaterra ou Anglicana';

  @override
  String get dating_denomination_orthodox => 'Ortodoxa';

  @override
  String dating_stepOf(int n, int total) {
    return 'Etapa $n de $total';
  }

  @override
  String get dating_skip => 'Pular';

  @override
  String get dating_continue => 'Continuar';

  @override
  String get dating_notAvailableHere => 'Esta opção não está disponível aqui.';

  @override
  String get dating_contactFilter => 'Dados de contato não podem ir no seu perfil. Vocês podem trocá-los em uma conversa quando os dois estiverem prontos.';

  @override
  String get dating_kindnessFilter => 'Reescreva isto de um jeito que seja gentil com todo mundo.';

  @override
  String get dating_countryChangeLimited => 'Você pode mudar seu país em Encontros uma vez a cada 30 dias.';

  @override
  String get dating_howTitle => 'Como Encontros funciona';

  @override
  String get dating_how1 => 'Até 3 apresentações por dia, em um horário que você escolhe.';

  @override
  String get dating_how2 => 'Dizer \'Tenho interesse\' é privado. Vocês só dão match quando os dois têm interesse.';

  @override
  String get dating_how3 => 'As conversas de Encontros ficam separadas do resto do Attune. Os números de telefone ficam ocultos até os dois escolherem trocar.';

  @override
  String get dating_how4 => 'Antes da sua primeira apresentação, uma selfie em vídeo curta confere sua idade e se as fotos são suas. O vídeo é apagado logo em seguida.';

  @override
  String get dating_how5 => 'Você vai adicionar pelo menos 2 fotos e responder a 2 perguntas curtas.';

  @override
  String dating_how6(String date) {
    return 'Suas primeiras apresentações podem chegar a partir de $date.';
  }

  @override
  String dating_how7(String countries) {
    return 'Encontros está disponível em $countries.';
  }

  @override
  String get dating_how8 => 'A configuração usa cerca de 15 MB de dados, principalmente na verificação por vídeo.';

  @override
  String get dating_setUpLater => 'Configurar depois';

  @override
  String get dating_justMeDone => 'Você está em \'Só para mim\'.';

  @override
  String get dating_undo => 'Desfazer';

  @override
  String get dating_lookingTitle => 'O que você procura?';

  @override
  String get dating_intentMarriage => 'Casamento';

  @override
  String get dating_intentCommitted => 'Um relacionamento sério';

  @override
  String get dating_intentCompanionship => 'Companhia, no meu ritmo';

  @override
  String get dating_intentNotSure => 'Ainda não sei';

  @override
  String get dating_timelineQ => 'Quando você gostaria de se casar?';

  @override
  String get dating_timelineSoon => 'Em um ou dois anos';

  @override
  String get dating_timelineFew => 'Em alguns anos';

  @override
  String get dating_timelineNone => 'Sem prazo definido';

  @override
  String get dating_timelineShow => 'Mostrar isto no meu perfil';

  @override
  String get dating_attestation => 'Não sou casado(a) de nenhuma forma (tradicional, religiosa ou civil), não estou separado(a) de um cônjuge e não estou em um relacionamento.';

  @override
  String get dating_attestationHelper => 'Encontros no Attune é para pessoas livres para começar um relacionamento.';

  @override
  String get dating_attestationError => 'Confirme que você está livre para começar um relacionamento.';

  @override
  String get dating_separatedLink => 'Estou separado(a), mas não divorciado(a)';

  @override
  String get dating_separatedSheet => 'Encontros ainda não está aberto para você. Quando o seu divórcio for concluído, você será bem-vindo aqui. O Attune só para mim está aberto para você agora.';

  @override
  String get dating_marriedBefore => 'Já foi casado(a)? (opcional)';

  @override
  String get dating_maritalNever => 'Nunca';

  @override
  String get dating_maritalDivorced => 'Divorciado(a)';

  @override
  String get dating_maritalWidowed => 'Viúvo(a)';

  @override
  String get dating_maritalShow => 'Mostrar no meu perfil';

  @override
  String get dating_whereTitle => 'Onde você está?';

  @override
  String get dating_countryLabel => 'País';

  @override
  String get dating_regionLabel => 'Região';

  @override
  String get dating_countryNotListed => 'Meu país não está na lista';

  @override
  String dating_regionClosed(String regions) {
    return 'Por enquanto, Encontros está disponível em $regions. Vamos abrir outras regiões assim que pudermos cuidar bem delas.';
  }

  @override
  String dating_sideLabel(String region) {
    return 'Que lado de $region? (opcional)';
  }

  @override
  String get dating_sideEither => 'Qualquer lado';

  @override
  String get dating_scopeQ => 'Até onde você gostaria de conhecer pessoas?';

  @override
  String get dating_scopeSide => 'Meu lado';

  @override
  String get dating_scopeRegion => 'Minha região';

  @override
  String dating_scopeCountry(String country) {
    return 'Qualquer lugar em $country';
  }

  @override
  String get dating_abroadRow => 'Também aberto a pessoas de outros países';

  @override
  String get dating_abroadDisabled => 'Disponível quando você estiver verificado e sua conta tiver 14 dias.';

  @override
  String get dating_whereHelper => 'Nunca usamos sua localização exata. As outras pessoas veem só a sua região.';

  @override
  String get dating_search => 'Buscar';

  @override
  String get dating_choose => 'Escolher';

  @override
  String get dating_privacyTitle => 'Suas respostas ficam privadas';

  @override
  String get dating_privacyWhyHead => 'Por que perguntamos';

  @override
  String get dating_privacyWhoHead => 'Quem vê o quê';

  @override
  String get dating_privacyNeverHead => 'O que nunca fazemos';

  @override
  String get dating_privacyProtectedHead => 'Como é protegido';

  @override
  String get dating_privacyLeavingHead => 'Sair';

  @override
  String get dating_privacyWhy => 'As próximas perguntas são sobre você e sobre quem você gostaria de conhecer. Usamos suas respostas apenas para apresentar você a pessoas que também gostariam de conhecer você.';

  @override
  String get dating_privacyWho => 'Ninguém nunca vê quem você gostaria de conhecer. Seu gênero, sua fé e seu histórico de casamento aparecem no seu perfil só se você escolher. Nunca coletamos sua localização exata.';

  @override
  String get dating_privacyNever => 'Nada do seu diário, dos seus quizzes ou da Cura é usado para apresentar você a alguém. Suas respostas nunca são usadas para anúncios, nunca são vendidas e nunca são lidas por IA.';

  @override
  String get dating_privacyProtected => 'Estas respostas são guardadas com criptografia. As pessoas que analisam denúncias não conseguem vê-las.';

  @override
  String get dating_privacyLeaving => 'Você pode sair de Encontros quando quiser, e estas respostas são apagadas.';

  @override
  String get dating_privacyConsent => 'Concordo que o Attune pode usar minhas respostas sobre meu gênero e sobre quem eu gostaria de conhecer para me apresentar a pessoas.';

  @override
  String get dating_datingTerms => 'Termos de Encontros';

  @override
  String get dating_privacyNotice => 'Aviso de privacidade';

  @override
  String get dating_agreeContinue => 'Concordar e continuar';

  @override
  String get dating_youTitle => 'O que melhor descreve você?';

  @override
  String get dating_identityWoman => 'Mulher';

  @override
  String get dating_identityMan => 'Homem';

  @override
  String get dating_identityNonBinary => 'Não binário';

  @override
  String get dating_moreSpecific => 'Adicione algo mais específico';

  @override
  String get dating_specificTransWoman => 'Mulher trans';

  @override
  String get dating_specificTransMan => 'Homem trans';

  @override
  String get dating_specificGenderfluid => 'Gênero fluido';

  @override
  String get dating_specificGenderqueer => 'Genderqueer';

  @override
  String get dating_specificAgender => 'Agênero';

  @override
  String get dating_specificIntersex => 'Intersexo';

  @override
  String get dating_specificOwnWords => 'Com minhas palavras';

  @override
  String get dating_specificInvalid => 'Use apenas letras, espaços e hifens, até 30.';

  @override
  String get dating_nbPoolsQ => 'Devemos também apresentar você a pessoas que procuram:';

  @override
  String get dating_poolWomen => 'Mulheres';

  @override
  String get dating_poolMen => 'Homens';

  @override
  String get dating_nbPoolsHelper => 'Pessoas abertas a todo mundo sempre podem ser apresentadas a você.';

  @override
  String get dating_pronouns => 'Pronomes (opcional)';

  @override
  String get dating_genderShow => 'Mostrar meu gênero no meu perfil';

  @override
  String get dating_youHelper => 'Usamos isto apenas para apresentar você a pessoas que querem conhecer alguém como você.';

  @override
  String dating_offCountryLine(String country) {
    return 'Em $country, por enquanto, Encontros apresenta homens e mulheres entre si. Se nenhuma destas opções serve para você, Encontros ainda não pode apresentar você com segurança aqui.';
  }

  @override
  String get dating_supportForYou => 'Apoio para você';

  @override
  String get dating_meetTitle => 'Quem você gostaria de conhecer?';

  @override
  String get dating_seekMen => 'Homens';

  @override
  String get dating_seekWomen => 'Mulheres';

  @override
  String get dating_seekEveryone => 'Todo mundo';

  @override
  String get dating_meetPrivate => 'Só você vê isto. Nunca fica no seu perfil.';

  @override
  String get dating_offMeetMen => 'Você será apresentado a homens.';

  @override
  String get dating_offMeetWomen => 'Você será apresentado a mulheres.';

  @override
  String dating_offMeetLine(String country) {
    return 'Em $country, por enquanto, o Attune apresenta homens e mulheres entre si.';
  }

  @override
  String dating_ages(int min, int max) {
    return 'Idades de $min a $max';
  }

  @override
  String dating_agesYoungest(int age) {
    return 'Mais novo: $age';
  }

  @override
  String dating_agesOldest(int age) {
    return 'Mais velho: $age';
  }

  @override
  String get dating_noteTitle => 'Antes de salvar isto';

  @override
  String dating_notePhone(String country) {
    return 'Seu número de telefone é de $country, onde relacionamentos entre pessoas do mesmo gênero podem trazer risco legal, e pessoas já foram alvo por meio de apps de encontros, inclusive de gente que elas conhecem.';
  }

  @override
  String get dating_noteThen => 'O Attune nunca mostra quem você gostaria de conhecer, nunca mostra a distância e mantém Encontros fora das suas notificações. Você também pode definir um PIN, usar um ícone de app discreto e sair de Encontros a qualquer momento para apagar estas respostas.';

  @override
  String get dating_noteSave => 'Salvar';

  @override
  String get dating_noteSetPin => 'Defina um PIN primeiro';

  @override
  String get dating_noteBack => 'Voltar';

  @override
  String get dating_childrenTitle => 'Filhos';

  @override
  String get dating_childrenHaveQ => 'Você tem filhos?';

  @override
  String get dating_yes => 'Sim';

  @override
  String get dating_no => 'Não';

  @override
  String get dating_childrenWantQ => 'Você quer ter filhos (ou mais filhos)?';

  @override
  String get dating_openToIt => 'Aberto a isso';

  @override
  String get dating_childrenMustMatch => 'Só me apresente a pessoas cuja resposta combine com a minha';

  @override
  String get dating_childrenExcludeParents => 'Prefiro não conhecer pessoas que têm filhos';

  @override
  String get dating_childrenHelper => 'Nunca pedimos o nome nem a idade dos seus filhos, e fotos com crianças não podem ser usadas.';

  @override
  String get dating_faithTitle => 'Fé';

  @override
  String get dating_optional => 'Opcional';

  @override
  String get dating_denomination => 'Denominação (opcional)';

  @override
  String get dating_importanceQ => 'Quanto importa para você compartilhar a mesma fé?';

  @override
  String get dating_importanceNo => 'Não importa';

  @override
  String get dating_importanceNice => 'Seria bom compartilharmos';

  @override
  String get dating_importanceMust => 'Precisamos compartilhar';

  @override
  String get dating_faithShow => 'Mostrar minha fé no meu perfil';

  @override
  String get dating_faithConsent => 'A fé é uma informação sensível. Concordo que o Attune pode usá-la para me apresentar a pessoas.';

  @override
  String get dating_faithConsentError => 'Concorde ou escolha Pular.';

  @override
  String get dating_agesYoungestLabel => 'Mais novo';

  @override
  String get dating_agesOldestLabel => 'Mais velho';

  @override
  String get dating_photosTitle => 'Adicione suas fotos';

  @override
  String get dating_photosBody => 'Adicione de 2 a 6 fotos. Fotos nítidas e recentes, só de você, funcionam melhor.';

  @override
  String get dating_photoAdd => 'Adicionar foto';

  @override
  String dating_photoPreparing(int n) {
    return 'Preparando a foto $n…';
  }

  @override
  String dating_photoUploading(int n) {
    return 'Enviando a foto $n…';
  }

  @override
  String get dating_photoChecking => 'Verificando…';

  @override
  String get dating_photoReady => 'Pronta';

  @override
  String get dating_photoReview => 'Precisa ser conferida por uma pessoa. Isso costuma levar menos de um dia.';

  @override
  String dating_photoFaceUnclear(int n) {
    return 'Foto $n: não conseguimos ver seu rosto com clareza.';
  }

  @override
  String dating_photoTooSmall(int n) {
    return 'A foto $n é pequena demais.';
  }

  @override
  String dating_photoChild(int n) {
    return 'Foto $n: fotos com crianças não podem ser usadas em Encontros. Cortar para ficar só você?';
  }

  @override
  String get dating_photoCrop => 'Cortar';

  @override
  String dating_photoCantUse(int n) {
    return 'A foto $n não pode ser usada.';
  }

  @override
  String dating_photoFailed(int n) {
    return 'A foto $n não foi enviada. Tente de novo.';
  }

  @override
  String dating_photoSlot(int n, String state) {
    return 'Foto $n de 6, $state';
  }

  @override
  String get dating_photoMoveEarlier => 'Mover para antes';

  @override
  String get dating_photoMoveLater => 'Mover para depois';

  @override
  String get dating_photoRemove => 'Remover';

  @override
  String get dating_photoReplace => 'Substituir';

  @override
  String get dating_photoCaption => 'Adicionar uma legenda (só você vê)';

  @override
  String get dating_photoCaptionLabel => 'Legenda';

  @override
  String get dating_photoSave => 'Salvar';

  @override
  String get dating_photosAfterMutual => 'Mostrar minhas fotos só depois que os dois tiverem interesse';

  @override
  String dating_photosAfterMutualFrom(String date) {
    return 'Disponível a partir de $date. Contas novas mostram as fotos nos primeiros 30 dias, o que ajuda a impedir perfis falsos.';
  }

  @override
  String get dating_photosData => 'Cada foto usa cerca de 300 KB.';

  @override
  String get dating_photosOffline => 'Você está offline. Adicione as fotos quando estiver conectado.';

  @override
  String get dating_promptsTitle => 'Um pouco sobre você';

  @override
  String get dating_promptsBody => 'Responda a 2 destas. Respostas curtas servem.';

  @override
  String get dating_prompt_perfect_sunday => 'Um domingo perfeito para mim é…';

  @override
  String get dating_prompt_feel_at_home => 'Eu me sinto mais em casa quando…';

  @override
  String get dating_prompt_friends_say => 'Meus amigos diriam que eu sou…';

  @override
  String get dating_prompt_looking_for => 'Estou procurando alguém que…';

  @override
  String get dating_prompt_small_thing => 'Uma coisinha que alegra o meu dia…';

  @override
  String get dating_prompt_win_me_over => 'O jeito de me conquistar é…';

  @override
  String get dating_prompt_learning_to => 'Estou aprendendo a…';

  @override
  String get dating_prompt_family_describe => 'Minha família me descreveria como…';

  @override
  String get dating_prompt_place_love => 'Um tipo de lugar onde adoro passar o tempo…';

  @override
  String get dating_prompt_ask_me_about => 'Pergunte-me sobre…';

  @override
  String get dating_promptTooShort => 'Pelo menos 10 caracteres.';

  @override
  String dating_photoPickFailed(int n) {
    return 'Foto $n: não foi possível abrir suas fotos. Confira em Configurações se o Attune pode usá-las e tente de novo.';
  }

  @override
  String dating_photoCropFailed(int n) {
    return 'Não foi possível cortar a foto $n. Tente de novo.';
  }

  @override
  String get dating_textInvisible => 'Alguns emojis e símbolos não podem ser usados aqui. Tente tirá-los.';

  @override
  String get dating_promptNeedsWords => 'Adicione algumas palavras, não só emojis ou símbolos.';

  @override
  String get dating_verifyTitle => 'Verifique que é você';

  @override
  String get dating_verifyBody => 'Uma selfie em vídeo curta confirma que você é uma pessoa de verdade, que as fotos são suas e que você tem mais de 18 anos. O vídeo é apagado na hora. Guardamos apenas se a verificação passou.';

  @override
  String get dating_previewTitle => 'É isto que as outras pessoas veem';

  @override
  String get dating_previewNever => 'Nunca mostramos: quem você gostaria de conhecer, sua localização exata, sua data de nascimento.';

  @override
  String get dating_previewUnavailable => 'Não é possível mostrar sua prévia agora.';

  @override
  String get dating_tryAgain => 'Tentar de novo';

  @override
  String get dating_nameLabel => 'Primeiro nome';

  @override
  String get dating_nameHelper => 'Use seu primeiro nome ou como os amigos chamam você.';

  @override
  String get dating_nameInvalid => 'Use de 1 a 30 caracteres.';

  @override
  String get dating_save => 'Salvar';

  @override
  String get dating_editName => 'Editar primeiro nome';

  @override
  String get dating_editLooking => 'Editar o que você procura';

  @override
  String get dating_editWhere => 'Editar onde você está';

  @override
  String get dating_editPrompts => 'Editar suas respostas';

  @override
  String get dating_editChildren => 'Editar filhos';

  @override
  String get dating_editAbout => 'Editar o que você mostra sobre si';

  @override
  String get dating_editPhotos => 'Editar fotos';

  @override
  String get dating_pushDigest => 'Avise-me sobre novas apresentações e matches, no máximo uma vez por dia.';

  @override
  String get dating_pushTurnOn => 'Ativar';

  @override
  String get dating_pushDigestOn => 'Vamos avisar você sobre novas apresentações e matches, no máximo uma vez por dia.';

  @override
  String get dating_pushMessages => 'Avise-me quando alguém me enviar uma mensagem';

  @override
  String dating_cardHeading(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_cardMarriage => 'Procurando casamento';

  @override
  String get dating_cardMarriageSoon => 'Procurando casamento, em um ou dois anos';

  @override
  String get dating_cardMarriageFew => 'Procurando casamento, em alguns anos';

  @override
  String get dating_cardMarriageNone => 'Procurando casamento, sem prazo definido';

  @override
  String get dating_cardCommitted => 'Procurando um relacionamento sério';

  @override
  String get dating_cardCompanionship => 'Procurando companhia, em um ritmo confortável';

  @override
  String get dating_cardNotSure => 'Ainda não sabe';

  @override
  String get dating_cardHasChildren => 'Tem filhos';

  @override
  String get dating_cardNoChildren => 'Não tem filhos';

  @override
  String get dating_cardWantsChildren => 'Quer ter filhos';

  @override
  String get dating_cardNoWantChildren => 'Não quer ter filhos';

  @override
  String get dating_cardOpenChildren => 'Aberto a ter filhos';

  @override
  String get dating_cardPhotosLater => 'As fotos aparecem depois que os dois tiverem interesse.';

  @override
  String get dating_cardShowPhotos => 'Mostrar fotos (cerca de 1 MB)';

  @override
  String dating_cardPhoto(int n, int count) {
    return 'Foto $n de $count';
  }

  @override
  String get dating_readyTitle => 'Tudo pronto';

  @override
  String dating_readyFirst(String date, String time) {
    return 'Suas primeiras apresentações chegam $date às $time.';
  }

  @override
  String get dating_readyChangeTime => 'Mudar horário';

  @override
  String get dating_readyTimeTitle => 'Escolha um horário em que você tenha alguns minutos de calma.';

  @override
  String get dating_readyWhile => 'Enquanto você espera';

  @override
  String get dating_readyJournal => 'Escreva no seu diário';

  @override
  String get dating_readySharedQ => 'Mais alguém usa este celular?';

  @override
  String get dating_readyLock => 'Bloqueie Encontros com seu PIN';

  @override
  String get dating_readyEveryOpen => 'Pedir meu PIN toda vez que o Attune abrir';

  @override
  String get dating_done => 'Pronto';

  @override
  String get dating_readyGates => 'Ainda precisamos confirmar que é você antes de as apresentações começarem.';

  @override
  String get dating_editFaith => 'Editar fé';

  @override
  String get dating_editMarital => 'Editar estado civil';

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
  String get dating_settingsTime => 'Horário das apresentações';

  @override
  String get dating_settingsWho => 'Quem eu gostaria de conhecer';

  @override
  String get dating_settingsAges => 'Idades';

  @override
  String dating_settingsAgesValue(int min, int max) {
    return '$min a $max';
  }

  @override
  String get dating_settingsHowFar => 'Até onde';

  @override
  String get dating_settingsPhotosAfter => 'Fotos depois do interesse mútuo';

  @override
  String get dating_settingsDataSaver => 'Economia de dados';

  @override
  String get dating_settingsDataSaverSub => 'Mostrar fotos só quando eu tocar';

  @override
  String get dating_settingsNotifications => 'Notificações';

  @override
  String get dating_settingsPause => 'Pausar Encontros';

  @override
  String get dating_pausedLine => 'Encontros está pausado. Ninguém novo vê você, e suas conversas continuam abertas.';

  @override
  String get dating_settingsResume => 'Retomar Encontros';

  @override
  String get dating_settingsLeave => 'Sair de Encontros e apagar meus dados';

  @override
  String get dating_leaveTitle => 'Sair de Encontros?';

  @override
  String get dating_leaveNow => 'Apagados agora: seu perfil de Encontros, suas fotos, suas respostas, quem você gostaria de conhecer, suas respostas sobre gênero e fé, suas configurações e suas notas privadas.';

  @override
  String get dating_leave30 => 'Guardadas por 30 dias e depois apagadas: suas conversas, para que qualquer um de vocês ainda possa denunciar um problema.';

  @override
  String get dating_leaveSafety => 'Guardado por segurança, por até 2 anos, só se sua conta estiver restrita ou se você tiver bloqueado alguém: um código feito a partir do seu número de telefone, nunca o número em si.';

  @override
  String get dating_leaveRecord => 'Guardado como registro: quando você concordou com os termos de Encontros e quando saiu.';

  @override
  String get dating_leaveKeepList => 'Manter minha lista de \'Nunca me apresente\' caso eu volte. Ela guarda códigos, não números.';

  @override
  String get dating_leaveConfirm => 'Sair e apagar';

  @override
  String get dating_leavePause => 'Pausar em vez disso';

  @override
  String get dating_leftDone => 'Você saiu de Encontros. Você pode configurá-lo de novo quando quiser.';

  @override
  String get dating_leftSuspended => 'Você saiu de Encontros.';

  @override
  String dating_photoRemoveQ(int n) {
    return 'Remover a foto $n?';
  }

  @override
  String get dating_photoRemoveBody => 'Ela é apagada na hora. Uma foto que você adicionar depois é conferida de novo antes de alguém vê-la.';

  @override
  String get dating_photoKeep => 'Manter';

  @override
  String get dating_verifyStatusLink => 'Ver em que pé está';

  @override
  String get dating_sectionPausedVerification => 'Encontros está pausado até você verificar de novo que é você.';

  @override
  String get dating_capturePromptCloser => 'Aproxime um pouco o celular';

  @override
  String get dating_capturePromptHold => 'Fique parado';

  @override
  String get dating_capturePromptDone => 'Pronto';

  @override
  String get dating_capturePracticeTitle => 'Verificação de teste';

  @override
  String get dating_capturePracticeBody => 'Esta é uma verificação de teste. Nada é gravado. Escolha o que a verificação deve responder.';

  @override
  String get dating_captureCancel => 'Cancelar';

  @override
  String get dating_verifyTip1 => 'Fique de frente para uma janela ou um abajur, não de costas para eles.';

  @override
  String get dating_verifyTip2 => 'Tire os óculos escuros. Óculos comuns servem, sem reflexo.';

  @override
  String get dating_verifyTip3 => 'Segure o celular na altura dos olhos.';

  @override
  String get dating_verifyLightWarning => 'Esta verificação pisca cores na sua tela. Se luzes piscando afetam você, escolha \'Verificar de outro jeito\'.';

  @override
  String get dating_verifyConsent => 'Concordo que o Attune e seu parceiro de verificação podem usar meu rosto para conferir minha idade e comparar minhas fotos. Nada é guardado depois da verificação.';

  @override
  String get dating_verifyStart => 'Iniciar verificação por vídeo';

  @override
  String get dating_verifyAnotherWay => 'Verificar de outro jeito';

  @override
  String get dating_verifyAnotherBody => 'Você pode verificar com seu documento de identidade. Ou uma pessoa pode olhar duas fotos rápidas para confirmar que é você (isso não confirma sua idade).';

  @override
  String get dating_verifyUseId => 'Verificar com meu documento';

  @override
  String get dating_verifyAskPerson => 'Pedir que uma pessoa revise';

  @override
  String get dating_verifyResume => 'Vamos continuar de onde você parou.';

  @override
  String get dating_verifyVerified => 'Você está verificado.';

  @override
  String get dating_verifyRetry => 'Isso não funcionou. Vamos tentar de novo.';

  @override
  String get dating_verifyStillNotWorking => 'Ainda não está funcionando? Você pode verificar de outro jeito.';

  @override
  String get dating_verifyUnder25 => 'Não conseguimos confirmar sua idade pelo vídeo. Isso é comum em pessoas com menos de 25 anos. Vamos verificar com seu documento de identidade.';

  @override
  String get dating_verifyUncertain => 'Desta vez, o vídeo não conseguiu confirmar sua idade. Vamos verificar com seu documento de identidade.';

  @override
  String dating_verifyPhotoMismatch(int n) {
    return 'A foto $n não parece com o vídeo. Troque essa foto ou peça que uma pessoa revise.';
  }

  @override
  String get dating_verifyChangePhoto => 'Trocar essa foto';

  @override
  String get dating_verifyWhichId => 'Qual documento de identidade você tem?';

  @override
  String get dating_verifyIdThanks => 'Obrigado. A maioria das verificações termina em alguns minutos. Algumas precisam de uma pessoa, o que leva até 24 horas.';

  @override
  String get dating_verifyCheckAgain => 'Verificar de novo';

  @override
  String get dating_verifyDobMismatch => 'A data de nascimento do seu documento não é a mesma que você nos informou. Uma pessoa vai conferir isso em até 24 horas.';

  @override
  String get dating_verifyAgeNotConfirmed => 'Não conseguimos confirmar sua idade, então Encontros não está disponível nesta conta. Se acha que isso está errado, fale com o suporte.';

  @override
  String get dating_verifyFarBelow => 'Precisamos verificar algumas coisas na sua conta. Fale com o suporte se tiver dúvidas.';

  @override
  String get dating_verifyWaiting => 'Uma pessoa está verificando. Isso costuma levar menos de um dia. Vamos mostrar o resultado aqui.';

  @override
  String get dating_verifyNetwork => 'Isso não foi concluído. Tente de novo.';

  @override
  String get dating_verifyTryAgain => 'Tentar de novo';

  @override
  String get dating_verifyUnavailable => 'A verificação não está disponível agora. Tente de novo mais tarde.';

  @override
  String get dating_verifyPhotosFirst => 'Adicione primeiro duas fotos e depois verifique que é você.';

  @override
  String get dating_humanTitle => 'Tire duas fotos rápidas';

  @override
  String get dating_humanBody => 'Tire cada foto com a sua câmera. Uma pessoa confere se as fotos são suas, e as fotos são apagadas depois da verificação.';

  @override
  String dating_humanTake(int n) {
    return 'Tirar foto $n';
  }

  @override
  String dating_humanPhotoLabel(int n, String state) {
    return 'Foto $n de 2, $state';
  }

  @override
  String get dating_humanDone => 'Pronto';

  @override
  String get dating_humanToDo => 'ainda não tirada';

  @override
  String get dating_humanSend => 'Enviar para revisão';

  @override
  String get dating_humanPhotoFailed => 'Essa foto não foi enviada. Tire de novo.';

  @override
  String get dating_gestureThreeFingers => 'Levante três dedos ao lado do rosto';

  @override
  String get dating_gestureLeftEar => 'Toque na orelha esquerda';

  @override
  String get dating_gestureThumbsUp => 'Faça um joinha';

  @override
  String get dating_id_ghana_card => 'Ghana Card';

  @override
  String get dating_id_passport => 'Passaporte';

  @override
  String get dating_id_uk_driving_licence => 'Carteira de motorista do Reino Unido com foto';

  @override
  String get dating_verifyRateLimited => 'Você iniciou muitas verificações. Tente de novo mais tarde.';

  @override
  String get dating_verifyStillChecking => 'Ainda estamos verificando seu vídeo. Verifique de novo daqui a pouco.';

  @override
  String get dating_verifyAskedForId => 'Uma pessoa pediu para ver seu documento de identidade. Verifique com seu documento em seguida.';

  @override
  String get dating_verifyFixDob => 'Mudar minha data de nascimento';

  @override
  String get dating_verifyOpenPhotos => 'Ir para minhas fotos';

  @override
  String get dating_sectionVerifyingNeutral => 'Estamos verificando que é você. Isso costuma levar menos de um dia.';

  @override
  String get dating_verifyAgeConfirmed => 'Sua idade está confirmada. Agora verificamos que é você: um vídeo curto, ou uma pessoa pode olhar duas fotos rápidas.';

  @override
  String get dating_verifyConsentAgain => 'Marque a caixa para concordar com a verificação e comece de novo.';

  @override
  String get dating_verifyLightWarningPerson => 'Esta verificação pisca cores na sua tela. Se luzes piscando afetam você, peça que uma pessoa revise.';

  @override
  String get dating_reverifyBody => 'Que bom ver você de novo. Antes de mostrarmos Encontros neste celular, faça uma verificação rápida por vídeo. É assim que mantemos suas conversas só suas.';

  @override
  String get dating_reverifyRestart => 'Você começou a configurar Encontros em outro celular. Para manter suas respostas privadas, comece de novo aqui.';

  @override
  String get dating_startAgain => 'Começar de novo';

  @override
  String get dating_reverifyRestartKeeps => 'Sua lista de \'Nunca me apresente\' continua. Você pode apagá-la em Sair de Encontros e apagar meus dados.';

  @override
  String get dating_reverifyRestartWhy => 'Isso também pode acontecer no mesmo celular depois de um problema com o aparelho ou com o app.';

  @override
  String get dating_deviceUnavailable => 'Não podemos verificar este celular agora. Feche o Attune e abra-o de novo. Se isso continuar acontecendo, fale com o suporte.';

  @override
  String get dating_reverifyPhotosElsewhere => 'Esta verificação precisa de duas fotos aprovadas. Você pode mudar suas fotos em um celular onde já usa Encontros, ou sair de Encontros e apagar seus dados.';

  @override
  String dating_neverIntroduceKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas de antes continuam protegidas. Para removê-las, saia de Encontros e apague seus dados.',
      one: '1 pessoa de antes continua protegida. Para remover esta proteção, saia de Encontros e apague seus dados.',
    );
    return '$_temp0';
  }

  @override
  String get dating_verifyResultPending => 'Ainda estamos verificando. Verifique de novo daqui a pouco.';

  @override
  String get dating_humanCameraDenied => 'O Attune precisa da sua câmera para estas fotos. Toque em Tirar foto e escolha Permitir, ou permita a câmera nas Configurações do seu celular.';

  @override
  String get dating_humanCameraBlocked => 'O Attune não pode usar sua câmera agora. Para tirar estas fotos, permita a câmera para o Attune nas Configurações do seu celular.';

  @override
  String get dating_openSettings => 'Abrir Configurações';

  @override
  String get dating_verifySessionElsewhere => 'Já há uma verificação aberta em outro celular. Termine-a lá ou tente de novo mais tarde.';

  @override
  String get dating_cardWhyTitle => 'Por que vocês dois foram apresentados';

  @override
  String get dating_cardChemistry => 'O Attune não pode prever a química; conhecer a pessoa é como você descobre.';

  @override
  String get dating_reasonMarriageSoon => 'Vocês dois disseram casamento, em um ou dois anos.';

  @override
  String get dating_reasonMarriageFew => 'Vocês dois disseram casamento, em alguns anos.';

  @override
  String get dating_reasonMarriageNone => 'Vocês dois disseram casamento, sem prazo definido.';

  @override
  String get dating_reasonSameMarriage => 'Vocês dois procuram casamento.';

  @override
  String get dating_reasonSameCommitted => 'Vocês dois procuram um relacionamento sério.';

  @override
  String get dating_reasonSameCompanionship => 'Vocês dois procuram companhia, em um ritmo confortável.';

  @override
  String get dating_reasonSameNotSure => 'Vocês dois ainda estão descobrindo o que procuram.';

  @override
  String get dating_reasonCompatible => 'Vocês dois querem algo sério.';

  @override
  String get dating_reasonChildrenYes => 'Vocês dois querem ter filhos.';

  @override
  String get dating_reasonChildrenNo => 'Nenhum de vocês quer ter filhos.';

  @override
  String get dating_reasonChildrenHave => 'Vocês dois têm filhos.';

  @override
  String dating_reasonSameFaith(String faith) {
    return 'Vocês compartilham a mesma fé: $faith.';
  }

  @override
  String get dating_reasonFaithMatters => 'A fé importa muito para vocês dois.';

  @override
  String get dating_reasonFamilyEarly => 'Vocês dois querem a família envolvida desde cedo.';

  @override
  String get dating_reasonFamilyWhenSerious => 'Vocês dois querem a família envolvida quando ficar sério.';

  @override
  String get dating_reasonFamilyOwn => 'Vocês dois tomariam a decisão primeiro sozinhos.';

  @override
  String dating_reasonSamePlace(String place) {
    return 'Vocês dois estão em $place.';
  }

  @override
  String get dating_reasonAcrossBorders => 'Vocês dois estão abertos a se conhecer entre países.';

  @override
  String get dating_todayTitle => 'Hoje';

  @override
  String dating_todayBeforeDrop(String time) {
    return 'Suas apresentações chegam às $time.';
  }

  @override
  String dating_todayEmpty(String region) {
    return 'Nenhuma combinação boa hoje. O Attune ainda é pequeno em $region. Apresentaremos alguém quando houver uma boa combinação.';
  }

  @override
  String get dating_todayEmptyNoRegion => 'Nenhuma combinação boa hoje. Apresentaremos alguém quando houver uma boa combinação.';

  @override
  String get dating_todayQueueFull => 'Você tem apresentações esperando. As novas chegam depois que você olhar estas.';

  @override
  String get dating_todayPausedChats => 'Você tem 3 conversas em andamento. Novas apresentações recomeçam quando uma terminar ou quando vocês se encontrarem.';

  @override
  String get dating_todayWaiting => 'Ainda esperando por você';

  @override
  String get dating_todayWiden => 'Ampliar quem eu conheço';

  @override
  String dating_widenAges(int min, int max) {
    return 'Idades: $min–$max';
  }

  @override
  String dating_widenHowFar(String scope) {
    return 'Até onde: $scope';
  }

  @override
  String get dating_widenCountry => 'Qualquer lugar no meu país';

  @override
  String get dating_cardInterested => 'Tenho interesse';

  @override
  String get dating_cardNotForMe => 'Não é para mim';

  @override
  String dating_cardNoted(String name) {
    return 'Anotado. Se $name também tiver interesse, vocês dois vão ver aqui.';
  }

  @override
  String get dating_cardNotForMeDone => 'Não é para mim.';

  @override
  String get dating_cardGone => 'Isto não está mais disponível.';

  @override
  String get dating_familyQuestion => 'Mais uma pergunta, se quiser: o quanto você gostaria que a família se envolvesse?';

  @override
  String get dating_familyEarly => 'Envolvida desde cedo';

  @override
  String get dating_familyWhenSerious => 'Envolvida quando ficar sério';

  @override
  String get dating_familyOwn => 'Nossa decisão primeiro';

  @override
  String get dating_familySkip => 'Pular';

  @override
  String dating_quietNote(String region) {
    return 'Está calmo em $region agora. Ampliar as idades ou a área pode ajudar, ou você pode pausar e voltar depois.';
  }

  @override
  String dating_momentTitle(String name) {
    return 'Você e $name têm interesse mútuo.';
  }

  @override
  String get dating_momentBody => 'Sem pressa. Diga olá quando estiver pronto.';

  @override
  String get dating_momentSayHello => 'Dizer olá';

  @override
  String get dating_momentLater => 'Depois';

  @override
  String get dating_sectionOpenToday => 'Abrir Hoje';

  @override
  String get dating_quietNoteNoRegion => 'Está calmo agora. Ampliar as idades ou a área pode ajudar, ou você pode pausar e voltar depois.';

  @override
  String get dating_todayLaterNoTime => 'Suas próximas apresentações chegam no horário que você escolheu.';

  @override
  String get dating_todayNothingNew => 'Nada de novo agora.';

  @override
  String get dating_cardNotedNoName => 'Anotado. Se for mútuo, vocês dois vão ver aqui.';

  @override
  String get dating_momentTitleNoName => 'Vocês dois têm interesse.';

  @override
  String get dating_cardMore => 'Mais';

  @override
  String dating_cardMoreLabel(String name) {
    return 'Mais opções para $name';
  }

  @override
  String get dating_cardBlock => 'Bloquear';

  @override
  String dating_blockRow(String name) {
    return 'Bloquear $name';
  }

  @override
  String dating_blockTitle(String name) {
    return 'Bloquear $name?';
  }

  @override
  String dating_blockBody(String name) {
    return '$name não será avisado. Você não será apresentado de novo, mesmo que $name crie uma nova conta com o mesmo número.';
  }

  @override
  String get dating_blockCancel => 'Cancelar';

  @override
  String dating_blockDone(String name) {
    return 'Você bloqueou $name. $name não será avisado, e vocês não serão apresentados de novo.';
  }

  @override
  String get dating_cardMoreNoName => 'Mais opções';

  @override
  String get dating_blockRowNoName => 'Bloquear esta pessoa';

  @override
  String get dating_blockTitleNoName => 'Bloquear esta pessoa?';

  @override
  String get dating_blockBodyNoName => 'Esta pessoa não será avisada. Você não será apresentado de novo, mesmo que esta pessoa crie uma nova conta com o mesmo número.';

  @override
  String get dating_blockDoneNoName => 'Você bloqueou esta pessoa. Esta pessoa não será avisada, e vocês não serão apresentados de novo.';

  @override
  String get dating_neverTitle => 'Nunca me apresente a estes números';

  @override
  String get dating_neverBody => 'Adicione um número de telefone e o Attune nunca vai apresentar você à pessoa que o usa, nem agora nem depois. Ela nunca é avisada.';

  @override
  String get dating_neverCode => 'Guardamos um código feito a partir do número, não o número em si.';

  @override
  String get dating_neverNumber => 'Número de telefone';

  @override
  String dating_neverCountryCode(String code) {
    return 'Código do país $code';
  }

  @override
  String get dating_neverLabel => 'Um nome que só você vai ver (opcional)';

  @override
  String get dating_neverAdd => 'Adicionar';

  @override
  String get dating_neverAdded => 'Adicionado.';

  @override
  String dating_neverRow(String label, String digits) {
    return '$label · final $digits';
  }

  @override
  String dating_neverRowNoLabel(String digits) {
    return 'Final $digits';
  }

  @override
  String get dating_neverRemove => 'Remover';

  @override
  String dating_neverRemoveLabel(String row) {
    return 'Remover $row';
  }

  @override
  String get dating_neverCheckNumber => 'Confira o número e tente de novo.';

  @override
  String get dating_neverCheckLabel => 'Use até 20 letras, sem números.';

  @override
  String get dating_neverLimit => 'Você pode adicionar até 50 números.';

  @override
  String dating_neverRowSpoken(String label, String digits) {
    return '$label, final $digits';
  }

  @override
  String get dating_neverRemoveTitle => 'Remover este número?';

  @override
  String get dating_neverRemoveBody => 'Você poderia ser apresentado a esta pessoa de novo.';

  @override
  String get dating_neverKeep => 'Manter';

  @override
  String get dating_neverNotNow => 'Não é possível adicionar números agora.';

  @override
  String get dating_neverCountryTitle => 'Código do país';

  @override
  String get dating_neverCountrySearch => 'Buscar por país ou código';

  @override
  String get dating_neverCountryNone => 'Nenhum país encontrado.';

  @override
  String get dating_abroadTitle => 'Outros países';

  @override
  String get dating_abroadCard => 'Golpes costumam começar com alguém no exterior: um soldado, um trabalhador de plataforma de petróleo, um \'mentor\' de criptomoedas. Nunca envie dinheiro para alguém que você não conheceu pessoalmente. Apresentações entre países só acontecem com pessoas verificadas, cujas contas tenham pelo menos 14 dias.';

  @override
  String dating_abroadTurnOn(String country) {
    return 'Ativar para $country';
  }

  @override
  String get dating_abroadNotNow => 'Agora não';

  @override
  String get dating_abroadNone => 'Nenhum outro país está aberto para você ainda.';

  @override
  String get dating_abroadAllOff => 'Desativar todos os outros países';

  @override
  String get dating_abroadAllOffTitle => 'Desativar todos os outros países?';

  @override
  String get dating_abroadAllOffBody => 'Você só será apresentado a pessoas do seu próprio país. Para ativar um país de novo, use um celular em que Encontros confie.';

  @override
  String get dating_abroadAllOffKeep => 'Manter';

  @override
  String get dating_abroadAllOffConfirm => 'Desativar';

  @override
  String get dating_abroadAllOffDone => 'Pronto. As apresentações ficam no seu próprio país.';

  @override
  String dating_neverRemoveTitleNamed(String label, String digits) {
    return 'Remover $label, final $digits?';
  }

  @override
  String dating_neverRemoveTitleNoName(String digits) {
    return 'Remover o número com final $digits?';
  }

  @override
  String get dating_abroadAllOffBodyNotYet => 'Você só será apresentado a pessoas do seu próprio país. Você poderá ativar um país de novo quando estiver verificado e sua conta tiver 14 dias.';

  @override
  String get dating_chatsTitle => 'Conversas';

  @override
  String get dating_chatsEmpty => 'Quando você e alguém tiverem interesse mútuo, a conversa aparece aqui.';

  @override
  String get dating_chatsEnded => 'Encerradas nos últimos 30 dias';

  @override
  String get dating_chatsNoMessage => 'Ainda não há mensagens.';

  @override
  String dating_chatsYouSaid(String text) {
    return 'Você: $text';
  }

  @override
  String get dating_chatsNew => 'nova mensagem';

  @override
  String dating_chatTitle(String name, int age) {
    return '$name, $age';
  }

  @override
  String get dating_chatTitleNoName => 'Seu match';

  @override
  String get dating_chatSafety => 'Segurança';

  @override
  String get dating_chatSafetyLabel => 'Opções de segurança desta conversa';

  @override
  String get dating_chatSafetyUnmatch => 'Desfazer match';

  @override
  String get dating_chatSafetyResources => 'Recursos de segurança';

  @override
  String get dating_chatComposerHint => 'Escreva uma mensagem';

  @override
  String get dating_chatSend => 'Enviar';

  @override
  String get dating_chatSending => 'Enviando…';

  @override
  String get dating_chatNotSent => 'Não enviada. Toque para tentar de novo.';

  @override
  String get dating_chatOffline => 'Você está offline. Sua mensagem continua aqui; envie quando voltar a ficar online.';

  @override
  String get dating_chatYou => 'Você';

  @override
  String get dating_chatThem => 'Seu match';

  @override
  String get dating_chatMaskedLabel => 'dado de contato oculto';

  @override
  String get dating_chatMaskedTitle => 'Oculto por enquanto';

  @override
  String get dating_chatMaskedExplain => 'Oculto até os dois tocarem em Trocar contatos. Isso mantém seu número privado enquanto vocês se conhecem.';

  @override
  String get dating_chatOk => 'OK';

  @override
  String get dating_chatLoadOlder => 'Mostrar mensagens anteriores';

  @override
  String get dating_chatEnded => 'Esta conversa foi encerrada.';

  @override
  String get dating_chatRestricted => 'Você não pode enviar mensagens agora.';

  @override
  String get dating_chatSwap => 'Trocar contatos';

  @override
  String dating_chatSwapFrom(String when) {
    return 'Trocar contatos (a partir de $when)';
  }

  @override
  String get dating_chatSwapSheetBody => 'Quando os dois tocarem em Trocar, os números de telefone, e-mails e nomes de usuário desta conversa deixam de ficar ocultos. Não dá para desfazer depois que os dois trocarem.';

  @override
  String get dating_chatSwapCard => 'No WhatsApp, o Attune não pode ajudar dentro da conversa. A sextorsão costuma começar com uma videochamada.';

  @override
  String get dating_chatSwapConfirm => 'Trocar';

  @override
  String get dating_chatSwapNotYet => 'Ainda não';

  @override
  String dating_chatSwapOffered(String name) {
    return 'Você ofereceu a troca. $name ainda não.';
  }

  @override
  String get dating_chatSwapOfferedNoName => 'Você ofereceu a troca. Seu match ainda não.';

  @override
  String get dating_chatSwapCancel => 'Cancelar';

  @override
  String dating_chatSwapTheirs(String name) {
    return '$name ofereceu trocar contatos.';
  }

  @override
  String get dating_chatSwapTheirsNoName => 'Seu match ofereceu trocar contatos.';

  @override
  String get dating_chatSwapDone => 'Os contatos estão visíveis agora.';

  @override
  String dating_unmatchTitle(String name) {
    return 'Desfazer o match com $name?';
  }

  @override
  String dating_unmatchBody(String name) {
    return 'Você não será apresentado de novo. $name vai ver que a conversa foi encerrada.';
  }

  @override
  String get dating_unmatchTitleNoName => 'Desfazer o match com esta pessoa?';

  @override
  String get dating_unmatchBodyNoName => 'Você não será apresentado de novo. Esta pessoa vai ver que a conversa foi encerrada.';

  @override
  String get dating_unmatchConfirm => 'Desfazer match';

  @override
  String get dating_chatPaused => 'As mensagens estão pausadas por enquanto. Tente de novo mais tarde.';

  @override
  String get dating_chatNotSentFinal => 'Não enviada.';

  @override
  String dating_chatCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get dating_chatTooLong => 'Esta mensagem tem mais de 1.000 caracteres. Encurte para enviar.';

  @override
  String dating_safetySexualPressure(String name) {
    return 'Mensagens assim podem parecer pressão. Você não precisa responder. Você pode bloquear ou denunciar $name a qualquer momento.';
  }

  @override
  String dating_safetyHarassment(String name) {
    return 'Ninguém deveria falar com você assim. Você pode bloquear ou denunciar $name.';
  }

  @override
  String get dating_safetyContactMigration => 'É mais seguro continuar conversando aqui até vocês se encontrarem. Seu número fica oculto até os dois tocarem em Trocar contatos.';

  @override
  String get dating_safetyMeetPrivate => 'Para um primeiro encontro, escolha um lugar público e vá e volte por conta própria. Quem é certo para você vai entender.';

  @override
  String dating_safetyThreat(String number) {
    return 'Se alguém ameaçar você, a sua segurança vem primeiro. Guarde as mensagens e denuncie aqui. Se você está em perigo agora, ligue para $number.';
  }

  @override
  String get dating_safetyThreatNoNumber => 'Se alguém ameaçar você, a sua segurança vem primeiro. Guarde as mensagens e denuncie aqui. Se você está em perigo agora, ligue para o número de emergência da sua região.';

  @override
  String get dating_safetyFinancial => 'Pedir dinheiro logo no começo é o golpe mais comum. Você não deve dinheiro, crédito de celular nem dinheiro por celular a ninguém para se encontrar. Nunca envie dinheiro para alguém que você não conheceu pessoalmente.';

  @override
  String dating_safetySextortion(String resource) {
    return 'Se alguém ameaçar divulgar fotos ou vídeos seus: não pague, guarde as mensagens e denuncie aqui. Você também pode entrar em contato com $resource. A culpa não é sua.';
  }

  @override
  String get dating_safetySextortionNoResource => 'Se alguém ameaçar divulgar fotos ou vídeos seus: não pague, guarde as mensagens e denuncie aqui. Em Recursos de segurança há pessoas que podem ajudar. A culpa não é sua.';

  @override
  String get dating_safetyChildAccess => 'Perguntas sobre os filhos de alguém tão no começo podem ser um sinal de alerta. Você não precisa compartilhar nada sobre os seus filhos.';

  @override
  String get dating_safetyDismiss => 'Dispensar';

  @override
  String get dating_cardThisPerson => 'esta pessoa';

  @override
  String get dating_guidedTitle => 'Começar com uma pergunta?';

  @override
  String get dating_guidedAnswer => 'Responder';

  @override
  String get dating_guidedSkip => 'Pular esta';

  @override
  String dating_guidedWaiting(String name) {
    return '$name vai ver sua resposta quando $name também responder.';
  }

  @override
  String dating_guidedTip(String name) {
    return 'Dica: faça uma pergunta sobre algo que $name disse.';
  }

  @override
  String get dating_guided_good_saturday => 'Como é um bom sábado para você?';

  @override
  String get dating_guided_food_every_week => 'Que comida você poderia comer toda semana?';

  @override
  String get dating_guided_looking_forward => 'O que você está esperando com ansiedade neste mês?';

  @override
  String get dating_guided_proud_of => 'Do que você se orgulha e as pessoas não costumam perguntar?';

  @override
  String get dating_guided_laugh_with => 'Com quem você mais ri?';

  @override
  String get dating_guided_where_you_grew_up => 'O que você aprendeu com o lugar onde cresceu?';

  @override
  String get dating_guided_good_relationship => 'Como é um bom relacionamento para você, no dia a dia?';

  @override
  String get dating_guided_time_with_family => 'Como você gosta de passar o tempo com a família?';

  @override
  String get dating_guided_before_first_meeting => 'O que você gostaria que alguém soubesse antes de um primeiro encontro?';

  @override
  String get dating_timeboxDay7 => 'Planejar um primeiro encontro?';

  @override
  String get dating_timeboxNotYet => 'Ainda não';

  @override
  String get dating_timeboxDay21 => 'Continuar conversando ou encerrar com gentileza?';

  @override
  String get dating_timeboxKeep => 'Continuar conversando';

  @override
  String get dating_closeKindly => 'Encerrar com gentileza';

  @override
  String get dating_closeKindlyTitle => 'Enviar isto e encerrar a conversa?';

  @override
  String get dating_closeKindlyMessage => 'Agradeço a nossa conversa. Acho que não combinamos, e desejo tudo de bom para você.';

  @override
  String get dating_closeKindlySend => 'Enviar e encerrar';

  @override
  String get dating_weMet => 'Nos encontramos';

  @override
  String get dating_weMetNoted => 'Anotado que vocês se encontraram.';

  @override
  String get dating_guidedWaitingNoName => 'Sua resposta vai aparecer quando os dois tiverem respondido.';

  @override
  String get dating_planTitle => 'Planejar um encontro';

  @override
  String get dating_planCheck1 => 'Encontrem-se em um lugar público que vocês dois conheçam.';

  @override
  String get dating_planCheck2 => 'Vá e volte por conta própria.';

  @override
  String get dating_planCheck3 => 'Diga a alguém de confiança onde você vai estar.';

  @override
  String get dating_planCheck4 => 'Continue conversando aqui até ter certeza.';

  @override
  String get dating_planCheck5 => 'Nunca envie dinheiro para alguém que você não conheceu pessoalmente.';

  @override
  String get dating_planWhen => 'Quando?';

  @override
  String get dating_planPickWhen => 'Escolha uma data e um horário';

  @override
  String get dating_planWhere => 'Onde?';

  @override
  String get dating_planWhereHint => 'Um lugar público que vocês dois conheçam';

  @override
  String get dating_planShare => 'Compartilhar meu plano';

  @override
  String get dating_planSms => 'Enviar como mensagem de texto';

  @override
  String dating_planShareText(String date, String time, String place, String checkin) {
    return 'Vou me encontrar com alguém do Attune em $date às $time, em $place. Vou dar notícias até $checkin.';
  }

  @override
  String get dating_planCheckOnMe => 'Verificar como estou';

  @override
  String dating_planCheckinSet(String day, String time) {
    return 'O Attune vai perguntar como você está em $day às $time.';
  }

  @override
  String get dating_planCheckinNoPush => 'O Attune não pode enviar notificações para este celular, então o aviso de como você está não vai chegar aqui. Use Compartilhar meu plano para avisar alguém de confiança.';

  @override
  String get dating_planCheckOnMeOffline => 'Verificar como estou precisa de conexão.';

  @override
  String get dating_planCheckinUnknown => 'O Attune não conseguiu verificar se há um aviso de como você está. Você ainda pode cancelar um.';

  @override
  String get dating_planCheckinCancel => 'Cancelar o aviso';

  @override
  String get dating_planCheckinInvalid => 'Escolha um horário de encontro que ainda esteja por vir, dentro da próxima semana.';

  @override
  String get dating_checkinTitle => 'Como foi?';

  @override
  String get dating_checkinOk => 'Estou bem';

  @override
  String get dating_checkinHelp => 'Pedir ajuda';

  @override
  String get dating_checkinNotNow => 'Agora não';

  @override
  String get dating_checkinHelpTitle => 'Mostrar números de emergência?';

  @override
  String get dating_checkinHelpShow => 'Mostrar';

  @override
  String get dating_checkinMessageSomeone => 'Enviar mensagem para alguém de confiança';

  @override
  String dating_checkinHelpText(String place) {
    return 'Preciso de ajuda. Estou em $place. Por favor, me ligue.';
  }

  @override
  String get dating_checkinHelpTextNoPlace => 'Preciso de ajuda. Por favor, me ligue.';

  @override
  String get dating_guidedAnswerHint => 'Escreva sua resposta';

  @override
  String dating_reportTitle(String name) {
    return 'Denunciar $name';
  }

  @override
  String get dating_reportTitleNoName => 'Denunciar esta pessoa';

  @override
  String get dating_report => 'Denunciar';

  @override
  String get dating_reportWhat => 'O que aconteceu?';

  @override
  String get dating_reportUnderage => 'Pode ser menor de 18 anos';

  @override
  String get dating_reportCsam => 'Conteúdo sexual envolvendo uma criança';

  @override
  String get dating_reportChildSafety => 'Perguntou sobre crianças ou pediu acesso a elas';

  @override
  String get dating_reportThreatToLife => 'Ameaçou matar ou ferir gravemente alguém';

  @override
  String get dating_reportSextortion => 'Ameaça divulgar imagens minhas';

  @override
  String get dating_reportMoney => 'Me pediu dinheiro';

  @override
  String get dating_reportThreats => 'Me ameaçou';

  @override
  String get dating_reportEntrapment => 'Acho que é um perfil falso criado para armar uma cilada contra as pessoas';

  @override
  String get dating_reportHarassment => 'Está me assediando';

  @override
  String get dating_reportExplicit => 'Enviou mensagens sexuais que eu não queria';

  @override
  String get dating_reportImpersonation => 'Usa fotos ou a identidade de outra pessoa';

  @override
  String get dating_reportMarried => 'Casado(a) ou em um relacionamento';

  @override
  String get dating_reportSpam => 'Spam ou venda de algo';

  @override
  String get dating_reportOther => 'Outra coisa';

  @override
  String get dating_reportMore => 'Conte mais (opcional)';

  @override
  String dating_reportBlock(String name) {
    return 'Bloquear $name também';
  }

  @override
  String get dating_reportBlockNoName => 'Bloquear esta pessoa também';

  @override
  String get dating_reportSend => 'Enviar denúncia';

  @override
  String get dating_reportOffline => 'Você está offline. Sua denúncia precisa de conexão; nada foi enviado.';

  @override
  String get dating_reportSentTitle => 'Obrigado por nos contar';

  @override
  String dating_reportSent(String within, String number) {
    return 'Uma pessoa analisa cada denúncia, e buscamos olhar denúncias como esta em até $within. Se você está em perigo agora, ligue para $number.';
  }

  @override
  String dating_reportSentNoNumber(String within) {
    return 'Uma pessoa analisa cada denúncia, e buscamos olhar denúncias como esta em até $within. Se você está em perigo agora, ligue para o número de emergência da sua região.';
  }

  @override
  String dating_reportSentTesting(String number) {
    return 'Em fase de testes, as denúncias vão para a fila de análise de testes. Se você está em perigo agora, ligue para $number.';
  }

  @override
  String get dating_reportSentTestingNoNumber => 'Em fase de testes, as denúncias vão para a fila de análise de testes. Se você está em perigo agora, ligue para o número de emergência da sua região.';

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
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get dating_reportScam => 'Você fez a coisa certa. Golpistas são habilidosos; a culpa não é sua.';

  @override
  String get dating_endedReportLine => 'Você ainda pode denunciar um problema por 30 dias.';

  @override
  String dating_reportNotBlocked(String name) {
    return 'Sua denúncia foi enviada, mas o bloqueio de $name não foi concluído. Você pode tentar de novo mais tarde.';
  }

  @override
  String get dating_reportNotBlockedNoName => 'Sua denúncia foi enviada, mas o bloqueio desta pessoa não foi concluído. Você pode tentar de novo mais tarde.';

  @override
  String dating_reportSentNoTime(String number) {
    return 'Sua denúncia está na fila de análise. Se você está em perigo agora, ligue para $number.';
  }

  @override
  String get dating_reportSentNoTimeNoNumber => 'Sua denúncia está na fila de análise. Se você está em perigo agora, ligue para o número de emergência da sua região.';

  @override
  String dating_reportNotBlockedEnded(String name) {
    return 'Sua denúncia foi enviada, mas o bloqueio de $name não foi concluído.';
  }

  @override
  String get dating_reportNotBlockedEndedNoName => 'Sua denúncia foi enviada, mas o bloqueio desta pessoa não foi concluído.';

  @override
  String dating_reportDanger(String number) {
    return 'Se você está em perigo agora, ligue para $number.';
  }

  @override
  String get dating_reportDangerNoNumber => 'Se você está em perigo agora, ligue para o número de emergência da sua região.';

  @override
  String get dating_restrictedSeeWhy => 'Ver por quê';

  @override
  String get dating_restrictedLoading => 'Verificando sua conta de Encontros.';

  @override
  String get dating_restrictedNone => 'Nada está restringindo sua conta de Encontros.';

  @override
  String dating_restrictedAbout(String label) {
    return 'Sobre: $label';
  }

  @override
  String dating_restrictedReason(String label) {
    return 'Motivo: $label.';
  }

  @override
  String get dating_restrictedHold => 'Seu perfil de Encontros está pausado enquanto analisamos uma denúncia. Isto ainda não é uma decisão. Buscamos concluir em até 24 horas.';

  @override
  String get dating_restrictedVerifyId => 'Verificar com documento';

  @override
  String dating_restrictedUntil(String date) {
    return 'Sua conta de Encontros está restrita até $date.';
  }

  @override
  String get dating_restrictedMeans => 'O que isso significa: até lá, você não pode ser apresentado nem enviar mensagens em Encontros. O resto do Attune funciona como de costume.';

  @override
  String get dating_restrictedClosed => 'Sua conta de Encontros foi encerrada.';

  @override
  String get dating_appeal => 'Recorrer';

  @override
  String get dating_appealHint => 'Conte o que aconteceu';

  @override
  String get dating_appealSend => 'Enviar recurso';

  @override
  String get dating_appealSent => 'Recurso enviado. Uma pessoa diferente da que tomou a primeira decisão vai analisá-lo em até 7 dias.';

  @override
  String get dating_appealAccepted => 'Seu recurso foi aceito. Encontros está aberto de novo.';

  @override
  String get dating_appealRejected => 'Analisamos de novo e a decisão continua.';

  @override
  String get dating_reasonUnderage => 'Dúvidas sobre a idade';

  @override
  String get dating_reasonCsam => 'Conteúdo sexual envolvendo uma criança';

  @override
  String get dating_reasonChildSafety => 'A segurança de crianças';

  @override
  String get dating_reasonThreatToLife => 'Ameaçar matar ou ferir gravemente alguém';

  @override
  String get dating_reasonSextortion => 'Ameaçar divulgar imagens de alguém';

  @override
  String get dating_reasonMoney => 'Pedir dinheiro';

  @override
  String get dating_reasonThreats => 'Ameaçar alguém';

  @override
  String get dating_reasonEntrapment => 'Um perfil criado para armar uma cilada contra as pessoas';

  @override
  String get dating_reasonHarassment => 'Assédio';

  @override
  String get dating_reasonExplicit => 'Mensagens sexuais que a pessoa não queria';

  @override
  String get dating_reasonImpersonation => 'Usar fotos ou a identidade de outra pessoa';

  @override
  String get dating_reasonMarried => 'Ser casado(a) ou estar em um relacionamento';

  @override
  String get dating_reasonSpam => 'Spam ou venda';

  @override
  String get dating_reasonOther => 'Descumprir as regras de Encontros';

  @override
  String get dating_appealOnce => 'Você pode recorrer uma vez. Adicione o que quiser que saibamos antes de enviar.';

  @override
  String dating_appealCount(int count, int max) {
    return 'Opcional. $count de $max caracteres';
  }

  @override
  String get dating_appealAcceptedPaused => 'Seu recurso foi aceito. Retome Encontros quando estiver pronto.';

  @override
  String dating_restrictedVerifyHelp(String email) {
    return 'Verificar com documento abre um e-mail para a nossa equipe de suporte em $email. Anexe uma foto de um documento de identidade oficial que mostre sua data de nascimento.';
  }

  @override
  String dating_restrictedNoMail(String email) {
    return 'Nenhum app de e-mail abriu. Você pode escrever para $email.';
  }

  @override
  String get dating_restrictedHoldPlain => 'Seu perfil de Encontros está pausado enquanto analisamos algo.';

  @override
  String dating_restrictedIdCode(String code) {
    return 'Inclua este código no seu e-mail: $code';
  }

  @override
  String get dating_unlockCaptureLine => 'Pare de gravar ou compartilhar a tela para digitar seu PIN.';

  @override
  String get dating_tripAwayTitle => 'Encontros fica oculto enquanto você está fora';

  @override
  String dating_tripAwayBody(String country) {
    return 'Enquanto você estiver em $country, a seção de Encontros fica oculta neste celular e ninguém novo é apresentado a você. Suas conversas estão seguras e voltam quando você sair.';
  }

  @override
  String get dating_tripAwayBodyNoPlace => 'Enquanto você estiver fora, a seção de Encontros fica oculta neste celular e ninguém novo é apresentado a você. Suas conversas estão seguras e voltam quando você sair.';

  @override
  String get dating_tripSameGenderTitle => 'Algumas apresentações ficam pausadas enquanto você está fora';

  @override
  String dating_tripSameGenderBody(String country) {
    return 'Enquanto você estiver em $country, as apresentações entre pessoas do mesmo gênero ficam desativadas para você, e as que você já tem ficam ocultas neste celular. Elas voltam quando você sair.';
  }

  @override
  String get dating_tripSameGenderBodyNoPlace => 'Enquanto você estiver fora, as apresentações entre pessoas do mesmo gênero ficam desativadas para você, e as que você já tem ficam ocultas neste celular. Elas voltam quando você sair.';

  @override
  String get dating_tripKeepHidden => 'Manter oculto';

  @override
  String get dating_tripShowAnyway => 'Mostrar neste celular mesmo assim';

  @override
  String get dating_tripPause => 'Pausar Encontros';

  @override
  String get dating_tripSetPin => 'Definir um PIN';

  @override
  String get dating_tripMore => 'O que isso significa';

  @override
  String get dating_appealSentTesting => 'Recurso enviado. Uma pessoa diferente da que tomou a primeira decisão vai analisá-lo.';

  @override
  String get appIcon_title => 'Ícone do app';

  @override
  String get appIcon_intro => 'Algumas pessoas gostam que seus apps tenham aparência discreta. O ícone na sua tela inicial muda; o Attune funciona do mesmo jeito.';

  @override
  String get appIcon_attune => 'Attune';

  @override
  String get appIcon_plain => 'Discreto';

  @override
  String get appIcon_ios => 'Você verá uma mensagem quando o ícone mudar.';

  @override
  String get appIcon_android => 'Seu celular pode fechar o Attune enquanto o ícone muda, e o ícone pode se mover ou sair da sua tela inicial. Ele continua na sua lista de apps.';

  @override
  String get appIcon_failed => 'Isso não mudou. Tente de novo.';

  @override
  String get appIcon_unsupported => 'Este celular não pode mudar o ícone do Attune.';

  @override
  String get dating_readyPlainIcon => 'Algumas pessoas gostam que seus apps tenham aparência discreta.';

  @override
  String get dating_readyPlainIconButton => 'Escolher um ícone do app';

  @override
  String get dating_linkBecome => 'Virar um casal no Attune';

  @override
  String get dating_linkAgreeingTitle => 'Com o que estamos concordando?';

  @override
  String get dating_linkAgreeingBody => 'Seus perfis de Encontros ficam pausados para vocês dois. Vocês vão compartilhar um espaço privado só para os dois. Qualquer um de vocês pode encerrá-lo a qualquer momento.';

  @override
  String dating_linkKeep(String name) {
    return 'Guardar nossas primeiras mensagens como um cartão \'Como nos conhecemos\' (só se $name também concordar)';
  }

  @override
  String dating_linkAsk(String name) {
    return 'Perguntar a $name';
  }

  @override
  String get dating_linkNotNow => 'Agora não';

  @override
  String dating_linkAskedYou(String name) {
    return '$name gostaria de virar um casal no Attune.';
  }

  @override
  String get dating_linkSee => 'Ver o que isso significa';

  @override
  String get dating_linkYes => 'Sim, vamos';

  @override
  String get dating_linkNotRightNow => 'Agora não';

  @override
  String dating_linkNotReady(String name) {
    return '$name ainda não está pronto.';
  }

  @override
  String get dating_linkDecided => 'Vocês decidiram juntos.';

  @override
  String get dating_linkDecidedBody => 'Seus perfis de Encontros estão pausados.';

  @override
  String get dating_linkOffline => 'Você está offline. Nada mudou ainda.';

  @override
  String dating_linkAsked(String name) {
    return 'Você perguntou a $name.';
  }

  @override
  String get dating_linkTakeBack => 'Retirar';

  @override
  String get dating_linkUnavailable => 'Isso não é possível agora.';

  @override
  String dating_linkMatchedChip(String date) {
    return 'O dia do match: $date';
  }

  @override
  String get dating_linkOfferTitle => 'Apagar seu perfil e suas preferências de Encontros?';

  @override
  String get dating_linkOfferBody => 'Você pode configurar Encontros de novo mais tarde.';

  @override
  String get dating_linkOfferDelete => 'Apagar meus dados de Encontros';

  @override
  String get dating_linkOfferKeep => 'Manter por enquanto';

  @override
  String get dating_howWeMetRow => 'Como nos conhecemos';

  @override
  String get dating_howWeMetRowHint => 'Abre suas primeiras mensagens';

  @override
  String get dating_howWeMetIntro => 'Suas primeiras mensagens, como vocês dois as viram.';

  @override
  String get dating_howWeMetYou => 'Você';

  @override
  String get dating_howWeMetThem => 'Seu parceiro';

  @override
  String get todos_title => 'Tarefas';

  @override
  String get todos_seeAll => 'Ver tudo';

  @override
  String get todos_filterMine => 'Minhas';

  @override
  String get todos_filterCouple => 'Nós dois';

  @override
  String get todos_filterOverdue => 'Atrasadas';

  @override
  String get todos_assigneeYou => 'Você';

  @override
  String get todos_assigneePartner => 'Seu parceiro';

  @override
  String get todos_overdue => 'Atrasada';

  @override
  String get todos_emptyMine => 'Nada na sua lista';

  @override
  String get todos_emptyCouple => 'Ainda não há tarefas';

  @override
  String get todos_emptyOverdue => 'Nada atrasado';

  @override
  String get todos_emptyDetail => 'Adicione na categoria Tarefas, ou dê um responsável ou uma data a qualquer item de uma lista, e ele aparece aqui.';

  @override
  String get todos_loading => 'Carregando tarefas';

  @override
  String get todos_ticked => 'Concluída';

  @override
  String get todos_undo => 'Desfazer';

  @override
  String get todos_alreadyDone => 'Já estava feita. Ela seguiu em frente.';

  @override
  String get todos_truncated => 'Mostrando as primeiras 200.';

  @override
  String todos_notDone(String text) {
    return '$text, não concluída';
  }

  @override
  String get todos_bill => 'Conta';

  @override
  String todos_billSemantics(String text, String date, String plan) {
    return '$text, conta com vencimento em $date, em $plan';
  }

  @override
  String todos_billOverdueSemantics(String text, String date, String plan) {
    return '$text, conta atrasada desde $date, em $plan';
  }

  @override
  String get todos_openPlan => 'Abrir plano';

  @override
  String get todos_changeDue => 'Mudar data de vencimento';

  @override
  String get todos_noDue => 'Sem data de vencimento';

  @override
  String get todos_assignTo => 'Atribuir a';

  @override
  String get todos_editDetails => 'Editar detalhes';

  @override
  String get todos_assignMe => 'Eu';

  @override
  String get todos_assignNoOne => 'Ninguém';

  @override
  String get todos_filterDone => 'Concluídas';

  @override
  String get todos_emptyDone => 'Nada concluído nos últimos 30 dias.';

  @override
  String get todos_doneTruncated => 'As mais antigas continuam nos seus planos.';

  @override
  String todos_done(String text) {
    return '$text, concluída';
  }

  @override
  String get todos_tickedByYou => 'Concluída por você';

  @override
  String todos_tickedBy(String name) {
    return 'Concluída por $name';
  }

  @override
  String get todos_tickedByPartner => 'Concluída pelo seu parceiro';

  @override
  String get todos_unticked => 'Desmarcada';

  @override
  String get todos_yourTurn => 'Sua vez';

  @override
  String todos_partnerTurn(String name) {
    return 'Vez de $name';
  }

  @override
  String get todos_filterToday => 'Hoje';

  @override
  String get todos_filterUpcoming => 'Próximas';

  @override
  String get todos_emptyToday => 'Nada para hoje';

  @override
  String get todos_emptyUpcoming => 'Nada por vir';

  @override
  String get todos_emptyDatedDetail => 'Dê uma data de vencimento a uma tarefa e ela aparece aqui.';

  @override
  String get todos_tomorrow => 'Amanhã';

  @override
  String get notif_planningSection => 'Planejamento';

  @override
  String get notif_todoReminders => 'Lembretes de tarefas';

  @override
  String get notif_todoRemindersSub => 'Um lembrete pela manhã no dia em que uma tarefa vence.';

  @override
  String get notif_goalNudges => 'Lembretes de metas';

  @override
  String get notif_goalNudgesSub => 'No máximo uma vez por semana, quando uma meta fica atrás do ritmo.';

  @override
  String get dictation_dictate => 'Ditar';

  @override
  String get dictation_stop => 'Parar de ditar';

  @override
  String get dictation_listening => 'Ouvindo';

  @override
  String get dictation_stopped => 'Ditado parado';

  @override
  String get dictation_permissionTitle => 'Fale em vez de digitar';

  @override
  String get dictation_permissionBody => 'O Attune transforma o que você diz em texto, bem onde você está escrevendo. Ele só ouve enquanto o microfone está ligado e não grava nem guarda nada do que você diz. O reconhecimento de voz do próprio celular faz a escuta, no próprio celular quando possível; quando não é possível, seu celular pode usar o serviço de voz da Apple ou do Google, como o ditado do próprio teclado.';

  @override
  String get dictation_permissionContinue => 'Continuar';

  @override
  String get dictation_permissionNotNow => 'Agora não';

  @override
  String get dictation_needsPermission => 'O ditado precisa do microfone. Toque no microfone de novo quando estiver pronto.';

  @override
  String get dictation_needsPermissionInSettings => 'O ditado precisa do microfone e do reconhecimento de voz. Você pode ativá-los em Configurações.';

  @override
  String get dictation_openSettings => 'Abrir configurações';

  @override
  String get dictation_unavailable => 'O ditado não está disponível neste celular.';

  @override
  String get dictation_noSpeech => 'Não entendi. Tente de novo quando estiver pronto.';

  @override
  String get dictation_network => 'O ditado não está disponível agora. Seu texto está como você o deixou.';

  @override
  String get dictation_busy => 'O serviço de voz do seu celular está ocupado. Tente de novo daqui a pouco.';

  @override
  String get dictation_voiceMessageRecording => 'Termine primeiro sua mensagem de voz.';

  @override
  String get dictation_full => 'Isso é tudo o que cabe aqui.';

  @override
  String get dictation_languageUnavailable => 'O ditado não está disponível neste idioma neste celular.';

  @override
  String get dictation_offlineUnavailable => 'O ditado precisa do reconhecimento de voz offline do seu celular para este idioma.';

  @override
  String get planningSetup_title => 'Configure seu diário';

  @override
  String get planningSetup_skip => 'Pular a configuração';

  @override
  String get planningSetup_weddingQuestion => 'Quando é o casamento?';

  @override
  String get planningSetup_weddingHint => 'Ele vai para Eventos, com uma contagem regressiva até o dia.';

  @override
  String get planningSetup_weddingRow => 'O dia';

  @override
  String get planningSetup_visitQuestion => 'Quando é a próxima visita de vocês?';

  @override
  String get planningSetup_visitHint => 'Ela vai para um plano da visita, com uma contagem regressiva.';

  @override
  String get planningSetup_visitRow => 'Próxima visita';

  @override
  String get planningSetup_chooseDate => 'Escolha uma data';

  @override
  String get planningSetup_notSure => 'Ainda não sei';

  @override
  String get planningSetup_billsQuestion => 'Quais contas vocês dividem?';

  @override
  String get planningSetup_billsHint => 'O plano de contas deste mês começa com estas.';

  @override
  String get planningSetup_billRent => 'Aluguel';

  @override
  String get planningSetup_billElectricity => 'Luz';

  @override
  String get planningSetup_billWater => 'Água';

  @override
  String get planningSetup_billInternet => 'Internet';

  @override
  String get planningSetup_billTv => 'TV';

  @override
  String get planningSetup_billOther => 'Outra coisa';

  @override
  String get planningSetup_ideasQuestion => 'O que vocês gostam de fazer em um encontro?';

  @override
  String get planningSetup_ideasHint => 'Eles vão para uma lista de ideias de encontros.';

  @override
  String get planningSetup_ideaDinnerOut => 'Jantar fora';

  @override
  String get planningSetup_ideaMovies => 'Cinema';

  @override
  String get planningSetup_ideaCooking => 'Cozinhar juntos';

  @override
  String get planningSetup_ideaWalks => 'Caminhadas';

  @override
  String get planningSetup_ideaLiveMusic => 'Música ao vivo';

  @override
  String get planningSetup_ideaGamesNight => 'Noite de jogos';

  @override
  String get planningSetup_ideaNewFood => 'Experimentar comidas novas';

  @override
  String get planningSetup_picksQuestion => 'O que está na cabeça de vocês agora?';

  @override
  String get planningSetup_picksHint => 'Escolha quantos quiser. Cada um começa um plano.';

  @override
  String get planningSetup_pickTrip => 'Uma viagem';

  @override
  String get planningSetup_pickSaving => 'Economizar para algo';

  @override
  String get planningSetup_pickMoving => 'Mudança de casa';

  @override
  String get planningSetup_pickWedding => 'Nosso casamento';

  @override
  String get planningSetup_pickBaby => 'Um bebê a caminho';

  @override
  String get planningSetup_pickTodos => 'Tarefas do dia a dia';

  @override
  String get planningSetup_finish => 'Concluir';

  @override
  String get planningSetup_failed => 'Não foi possível configurar seu diário agora. Confira sua conexão e tente de novo.';

  @override
  String get planningSetup_ready => 'Seu diário está pronto.';

  @override
  String get planningSetup_alreadySetUp => 'Seu diário já está configurado.';

  @override
  String planningSetup_setUpBy(String name) {
    return '$name configurou seu diário.';
  }

  @override
  String partnerTicks_one(String name, String task) {
    return '$name concluiu \"$task\".';
  }

  @override
  String partnerTicks_many(String name, int count) {
    return '$name concluiu $count tarefas.';
  }

  @override
  String partnerTicks_oneUnnamed(String task) {
    return 'Seu parceiro concluiu \"$task\".';
  }

  @override
  String partnerTicks_manyUnnamed(int count) {
    return 'Seu parceiro concluiu $count tarefas.';
  }

  @override
  String get partnerTicks_see => 'Ver';

  @override
  String get translator_registerGentle => 'Gentil (CNV)';

  @override
  String get translator_registerPlain => 'Palavras simples';

  @override
  String get translator_close => 'Fechar';

  @override
  String get translator_finding => 'Procurando um jeito melhor de dizer isso...';

  @override
  String get translator_findingHint => 'Isso costuma levar um instante.';

  @override
  String get translator_rewriteFailed => 'Não foi possível reescrever. Tente de novo.';

  @override
  String get translator_tryAgain => 'Tentar de novo';

  @override
  String get translator_whatYouWrote => 'O que você escreveu';

  @override
  String get translator_oneWay => 'Um jeito de dizer isso';

  @override
  String get translator_suggestionNote => 'Esta reescrita é uma sugestão — pode não captar exatamente o que você quer dizer. Confie na sua intuição.';

  @override
  String get translator_sendMine => 'Enviar a minha';

  @override
  String get translator_sendThis => 'Enviar esta';

  @override
  String get translator_editThis => 'Editar esta';

  @override
  String get translator_helpMeSay => 'Me ajude a dizer isso';

  @override
  String translator_underlyingNeed(String need) {
    return 'Necessidade de fundo: $need';
  }

  @override
  String get translator_limitReached => 'Você usou bastante o tradutor hoje. Tente de novo amanhã.';

  @override
  String get translator_need_respect => 'ter a sua voz ouvida';

  @override
  String get translator_need_fairness => 'receber um tratamento justo';

  @override
  String get translator_need_affection => 'sentir que tem valor';

  @override
  String get translator_need_security => 'sentir segurança';

  @override
  String get translator_need_autonomy => 'ter espaço';

  @override
  String get translator_need_rest => 'alívio';

  @override
  String get translator_need_communal_obligation => 'honrar a família e a comunidade';

  @override
  String get verdict_coFraming => 'Isto é um padrão, não um veredicto sobre nenhum de vocês. Citar isso como prova numa discussão costuma ter o efeito contrário — se vocês quiserem conversar a respeito, perguntem, não citem.';

  @override
  String get verdict_title => 'Seu resumo mensal';

  @override
  String get verdict_notEnoughBody => 'Continue usando o Attune no seu ritmo e este resumo ficará disponível quando houver o bastante para embasá-lo.';

  @override
  String get verdict_strengths => 'Pontos fortes';

  @override
  String get verdict_watchAreas => 'Pontos de atenção';

  @override
  String get verdict_conversationStarter => 'Uma sugestão para conversar';

  @override
  String get verdict_dismiss => 'Dispensar';

  @override
  String get verdict_notEnoughTitle => 'Ainda não há dados compartilhados suficientes';

  @override
  String get verdict_startCheckIn => 'Começar um check-in';

  @override
  String get verdict_preparing => 'Seu resumo está sendo preparado';

  @override
  String get verdict_preparingBody => 'Volte daqui a pouco para ver os padrões refletidos nos seus dados compartilhados.';

  @override
  String get verdict_unavailable => 'Seu resumo não está disponível agora.';

  @override
  String get verdict_unavailableBody => 'Tente de novo mais tarde.';

  @override
  String get toolkit_repair1 => 'Podemos recomeçar?';

  @override
  String get toolkit_repair2 => 'Reconheço a minha parte nisso.';

  @override
  String get toolkit_repair3 => 'Isso saiu errado.';

  @override
  String get toolkit_repair4 => 'Estou do seu lado, mesmo agora.';

  @override
  String get toolkit_repair5 => 'Podemos ir mais devagar?';

  @override
  String get toolkit_repair6 => 'Preciso de um minuto, depois eu volto.';

  @override
  String get toolkit_apologyLine => 'Uma promessa não é uma reparação; uma atitude é.';

  @override
  String get toolkit_noForgivenessNote => 'Um pedido de desculpas não precisa pedir nada em troca.';

  @override
  String get toolkit_selfSoothing => '[DRAFT] Faça algo que absorva você: uma caminhada, música, um banho. Tente não ficar ensaiando a discussão.';

  @override
  String get toolkit_returnPrompt => 'Hora de retomar o contato';

  @override
  String toolkit_backIn(int minutes) {
    return 'Volto em cerca de $minutes min';
  }

  @override
  String get toolkit_need_respect => 'de respeito';

  @override
  String get toolkit_need_fairness => 'que as coisas sejam justas';

  @override
  String get toolkit_need_affection => 'de cuidado';

  @override
  String get toolkit_need_security => 'de segurança com você';

  @override
  String get toolkit_need_autonomy => 'de um pouco de espaço';

  @override
  String get toolkit_need_rest => 'de um pouco de descanso';

  @override
  String get toolkit_need_communal_obligation => 'honrar minha família e minha comunidade';

  @override
  String toolkit_apology_did(String did) {
    return 'Sinto muito por $did.';
  }

  @override
  String toolkit_apology_cost(String cost) {
    return 'Sei que $cost.';
  }

  @override
  String toolkit_apology_repair(String repair) {
    return 'Para consertar isso, vou $repair.';
  }

  @override
  String toolkit_apology_different(String different) {
    return 'Da próxima vez, vou $different.';
  }

  @override
  String toolkit_start_feeling(String observation, String feeling) {
    return 'Quando $observation, eu me sinto $feeling.';
  }

  @override
  String toolkit_start_need(String need) {
    return 'Preciso $need.';
  }

  @override
  String toolkit_start_request(String request) {
    return 'Você poderia $request?';
  }

  @override
  String get toolkit_hm_title => 'Num momento difícil';

  @override
  String get toolkit_hm_subtitle => 'Cada uma só preenche o campo de texto da sua mensagem. Nada é enviado sozinho.';

  @override
  String get toolkit_hm_pause => 'Fazer uma pausa';

  @override
  String get toolkit_hm_pauseSub => 'Dê um passo para trás, com um horário para voltar';

  @override
  String get toolkit_hm_repair => 'Reparar';

  @override
  String get toolkit_hm_repairSub => 'Uma frase curta para suavizar as coisas';

  @override
  String get toolkit_hm_apologise => 'Me ajude a pedir desculpas';

  @override
  String get toolkit_hm_apologiseSub => 'Com as suas próprias palavras';

  @override
  String get toolkit_hm_start => 'Começar uma conversa';

  @override
  String get toolkit_hm_startSub => 'O que aconteceu, como você se sentiu, do que você precisa';

  @override
  String get toolkit_sendFailed => 'Não foi possível enviar. Tente de novo.';

  @override
  String get toolkit_pauseTitle => 'Fazer uma pausa';

  @override
  String get toolkit_pauseSubtitle => 'Só você vê o cronômetro.';

  @override
  String get toolkit_send => 'Enviar';

  @override
  String get toolkit_endNow => 'Encerrar agora';

  @override
  String get toolkit_notNow => 'Agora não';

  @override
  String get toolkit_start_subtitle => 'O que aconteceu, não quem a pessoa é.';

  @override
  String get toolkit_start_whatHappened => 'O que aconteceu';

  @override
  String get toolkit_start_howFelt => 'Como foi para você';

  @override
  String get toolkit_start_whatNeed => 'Do que eu preciso';

  @override
  String get toolkit_start_whatAsking => 'O que estou pedindo';

  @override
  String get toolkit_addToMessage => 'Adicionar à mensagem';

  @override
  String get toolkit_apology_whatDid => 'O que eu fiz';

  @override
  String get toolkit_apology_whatCost => 'O que isso custou a você';

  @override
  String get toolkit_apology_whatRepair => 'O que farei para reparar';

  @override
  String get toolkit_apology_whatDifferent => 'Uma coisa que farei de outro jeito';

  @override
  String get toolkit_more => 'Mais';

  @override
  String get toolkit_outsidePerspective => 'Um olhar externo especializado';

  @override
  String get toolkit_start_whenPrefix => 'Quando ';

  @override
  String get toolkit_start_feelPrefix => 'Eu me sinto ';

  @override
  String get toolkit_start_wouldYouPrefix => 'Você poderia ';

  @override
  String get toolkit_apology_didPrefix => 'Sinto muito por ';

  @override
  String get toolkit_apology_costPrefix => 'Sei que ';

  @override
  String get toolkit_apology_repairPrefix => 'Para consertar isso, vou ';

  @override
  String get toolkit_apology_differentPrefix => 'Da próxima vez, vou ';

  @override
  String get community_vs => 'vs';

  @override
  String get community_entrySubtitle => 'Veja o que outros casais estão perguntando';

  @override
  String get community_typeThisOrThat => 'Isso ou Aquilo';

  @override
  String get community_typeTruth => 'Verdade';

  @override
  String get community_typeDare => 'Desafio';

  @override
  String get community_filterAll => 'Todas';

  @override
  String get community_filterConnecting => 'Conexão';

  @override
  String get community_filterRomantic => 'Romântica';

  @override
  String get community_filterPlayful => 'Divertida';

  @override
  String get community_filterSpicy => 'Picante';

  @override
  String get community_toneConnecting => '💙 Conexão';

  @override
  String get community_toneRomantic => '❤️ Romântica';

  @override
  String get community_tonePlayful => '😄 Divertida';

  @override
  String get community_toneSpicy => '🔥 Picante';

  @override
  String get community_toneIntimate => '🌙 Íntima';

  @override
  String community_loadFailed(String error) {
    return 'Não foi possível carregar as perguntas da comunidade: $error';
  }

  @override
  String get community_title => 'Perguntas da comunidade';

  @override
  String get community_search => 'Buscar perguntas...';

  @override
  String get community_emptyTitle => 'Ainda não há perguntas da comunidade';

  @override
  String get community_emptyBody => 'Veja nossa coleção em destaque\nou compartilhe uma pergunta sua.';

  @override
  String get community_browseFeatured => 'Ver destaques';

  @override
  String get community_createQuestion => 'Criar e compartilhar uma pergunta';

  @override
  String community_saveFailed(String error) {
    return 'Não foi possível salvar: $error';
  }

  @override
  String get community_reportTitle => 'Denunciar pergunta';

  @override
  String get community_reportWhy => 'Por que você está denunciando esta pergunta?';

  @override
  String get community_cancel => 'Cancelar';

  @override
  String get community_reportThanks => 'Obrigado pela denúncia. Vamos analisá-la.';

  @override
  String get community_reasonInappropriate => 'Inadequada';

  @override
  String get community_reasonOffensive => 'Ofensiva';

  @override
  String get community_report => 'Denunciar';

  @override
  String community_usedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vezes',
      one: '1 vez',
    );
    return 'Usada $_temp0';
  }

  @override
  String get community_saved => '✓ Salva';

  @override
  String get community_save => 'Salvar →';

  @override
  String get subscriptions_couplesTitle => 'Vão mais fundo juntos';

  @override
  String get subscriptions_soloTitle => 'Mais para você';

  @override
  String get subscriptions_couplesWhat => '36 Perguntas, insights e sessões de IA, histórico do Pulse, mais pacotes';

  @override
  String subscriptions_couplesCovers(String couple) {
    return 'Um plano cobre $couple';
  }

  @override
  String get subscriptions_soloWhat => 'Reflexões do diário e seu próprio histórico do Pulse';

  @override
  String subscriptions_soloJustYou(String couple) {
    return 'Só para você — os recursos de $couple precisam do Couples';
  }

  @override
  String subscriptions_trialLine(String date) {
    return 'Você está no mês grátis até $date. Assinar agora inicia seu plano hoje.';
  }

  @override
  String subscriptions_annualPrice(String price) {
    return '$price / ano';
  }

  @override
  String subscriptions_monthlyPrice(String price) {
    return '$price / mês';
  }

  @override
  String subscriptions_coveredBy(String name, String couple) {
    return 'O plano de $name já cobre $couple.';
  }

  @override
  String get subscriptions_upgradeLine => 'O tempo que resta do seu Solo conta para ele.';

  @override
  String get subscriptions_unavailable => 'Os planos não estão disponíveis nesta versão.';

  @override
  String get subscriptions_loadFailed => 'Não foi possível carregar os planos. Tente de novo em instantes.';

  @override
  String get subscriptions_retry => 'Tentar de novo';

  @override
  String get subscriptions_restore => 'Restaurar compras';

  @override
  String get subscriptions_terms => 'Termos';

  @override
  String get subscriptions_privacy => 'Privacidade';

  @override
  String get subscriptions_purchased => 'Tudo certo.';

  @override
  String get subscriptions_pending => 'Vamos liberar assim que a loja confirmar.';

  @override
  String get subscriptions_failed => 'Isso não foi concluído. Se houve cobrança, ela aparecerá aqui em breve.';

  @override
  String get subscriptions_restored => 'Restaurado.';

  @override
  String get subscriptions_nothingToRestore => 'Nenhuma compra encontrada para esta conta.';

  @override
  String get subscriptions_restoreFailed => 'Não foi possível restaurar agora. Tente de novo em instantes.';

  @override
  String get subscriptions_alreadyHaveCouples => 'Você já tem o Couples.';

  @override
  String get subscriptions_alreadyHaveSolo => 'Você já tem o Solo.';

  @override
  String subscriptions_otherStorePlay(String plan) {
    return 'Seu plano $plan é cobrado pelo Google Play. Cancele-o lá para não pagar pelos dois.';
  }

  @override
  String subscriptions_otherStoreApple(String plan) {
    return 'Seu plano $plan é cobrado pela App Store. Cancele-o lá para não pagar pelos dois.';
  }

  @override
  String get subscriptions_planCouples => 'Couples';

  @override
  String get subscriptions_planSolo => 'Solo';

  @override
  String get subscriptions_planFree => 'Grátis';

  @override
  String get subscriptions_plusName => 'Plus';

  @override
  String subscriptions_plusFeature(String feature) {
    return '$feature, recurso do Plus';
  }

  @override
  String get subscriptions_partOfPlus => 'Isto faz parte do Plus.';

  @override
  String get subscriptions_yourPartner => 'Seu parceiro';

  @override
  String get subscriptions_yourPartnerLower => 'seu parceiro';

  @override
  String subscriptions_rowTrial(String date) {
    return 'Couples — mês grátis até $date';
  }

  @override
  String subscriptions_rowCovered(String name) {
    return 'Couples — coberto por $name';
  }

  @override
  String get subscriptions_paymentProblem => 'Há um problema com o seu pagamento. Seu plano continua ativo enquanto a loja tenta de novo.';

  @override
  String subscriptions_redundant(String partner, String couple) {
    return 'O plano de $partner já cobre $couple, então o seu não é necessário agora. O Attune não pode cancelá-lo por você — isso pode ser feito nas configurações da loja. O tempo já pago não pode ser reembolsado pelo Attune.';
  }

  @override
  String subscriptions_partnerCovers(String partner, String couple) {
    return 'O plano de $partner cobre $couple.';
  }

  @override
  String subscriptions_planYearly(String plan) {
    return '$plan — anual';
  }

  @override
  String subscriptions_planMonthly(String plan) {
    return '$plan — mensal';
  }

  @override
  String subscriptions_renewsOn(String date) {
    return 'Renova em $date';
  }

  @override
  String subscriptions_endsOn(String date) {
    return 'Termina em $date';
  }

  @override
  String get subscriptions_couplesForTwo => 'Seu plano Couples é para duas pessoas. Você pode mudar para o Solo ou cancelar nas configurações da loja.';

  @override
  String subscriptions_freeMonthUntil(String date) {
    return 'Seu mês grátis vai até $date.';
  }

  @override
  String get subscriptions_onFree => 'Você está no plano grátis.';

  @override
  String get subscriptions_paused => 'Em pausa — seu plano continua ativo.';

  @override
  String get subscriptions_plan => 'Plano';

  @override
  String subscriptions_deleteNotice(String plan) {
    return 'Excluir sua conta não cancela o seu plano $plan — a loja continua cobrando até você cancelá-lo.';
  }

  @override
  String get subscriptions_manage => 'Gerenciar assinatura';

  @override
  String get subscriptions_manageGooglePlay => 'Gerenciar no Google Play';

  @override
  String get subscriptions_manageAppStore => 'Gerenciar na App Store';

  @override
  String get subscriptions_switchToSolo => 'Mudar para o Solo';

  @override
  String get subscriptions_seePlans => 'Ver planos';

  @override
  String get subscriptions_loadingPlan => 'Carregando seu plano';

  @override
  String get subscriptions_loadingPlans => 'Carregando planos';

  @override
  String get subscriptions_seeSolo => 'Ver o Solo';

  @override
  String get subscriptions_manageYourPlan => 'Gerenciar seu plano';

  @override
  String get subscriptions_dismiss => 'Dispensar';

  @override
  String get help_signing_in_title => 'Entrar na conta';

  @override
  String get help_signing_in_subtitle => 'Códigos, números e sessão encerrada';

  @override
  String get help_signing_in_q1 => 'Meu código não chegou';

  @override
  String get help_signing_in_a1 => 'Confira se o país e o número estão certos e se o celular tem sinal. Quando a contagem terminar, toque em \"Enviar um novo código\". Se o WhatsApp for oferecido para o seu número, você pode receber o código por lá.';

  @override
  String get help_signing_in_q2 => 'Diz que meu código está errado';

  @override
  String get help_signing_in_a2 => 'Use o código mais recente: pedir um novo substitui o anterior. Confira também o número acima das caixas; \"Número errado? Mude aqui\" fica logo abaixo delas.';

  @override
  String get help_signing_in_q3 => 'Mudei meu número de telefone';

  @override
  String get help_signing_in_a3 => 'Você entra com o número que a sua conta tem, então fale com o suporte antes de perder o número antigo, se puder. Precisaremos ter certeza de que a conta é sua, e só a data de nascimento nunca basta.';

  @override
  String get help_signing_in_q4 => 'Por que saí da conta?';

  @override
  String get help_signing_in_a4 => 'Sua sessão pode ter terminado, ou o celular pode ter sido desconectado a partir de outro (\"Onde você está conectado\"). Entre com o mesmo número e sua conta estará como você a deixou.';

  @override
  String get help_signing_in_q5 => 'Diz que minha conta está em espera';

  @override
  String get help_signing_in_a5 => 'Às vezes precisamos verificar uma conta antes que ela possa ser usada. Se você acha que é um engano, fale com o suporte. Uma conta em espera ainda pode baixar seus dados ou ser excluída.';

  @override
  String get help_signing_in_q6 => 'Diz que o Attune é para adultos, mas tenho mais de 18 anos';

  @override
  String get help_signing_in_a6 => 'O Attune é para pessoas com 18 anos ou mais. Se você informou a data de nascimento errada, fale com o suporte.';

  @override
  String get help_account_title => 'Sua conta';

  @override
  String get help_account_subtitle => 'Seus dados, uma pausa ou a saída';

  @override
  String get help_account_q1 => 'Como mudo meu nome ou minha foto?';

  @override
  String get help_account_a1 => 'Configurações, depois seu perfil.';

  @override
  String get help_account_q2 => 'Minha data de nascimento está errada';

  @override
  String get help_account_a2 => 'Configurações, depois Data de nascimento. Você pode corrigi-la uma vez, nos primeiros dias depois de entrar; depois disso, fale com o suporte. As outras pessoas só veem a sua idade.';

  @override
  String get help_account_q3 => 'Posso fazer uma pausa sem excluir minha conta?';

  @override
  String get help_account_a3 => 'Sim. Você pode pausar um espaço compartilhado, sair da conta ou desativar as notificações da conversa. Nenhuma dessas ações exclui nada.';

  @override
  String get help_account_q4 => 'Como excluo minha conta?';

  @override
  String get help_account_a4 => 'Configurações, no final: Excluir conta. A exclusão é permanente, então baixe seus dados antes se quiser uma cópia.';

  @override
  String get help_partner_title => 'Vincular ao seu parceiro';

  @override
  String get help_partner_subtitle => 'Convites e códigos';

  @override
  String get help_partner_q1 => 'Como convido meu parceiro?';

  @override
  String get help_partner_a1 => 'Abra a aba Conversa e compartilhe seu link ou código de convite. Quando a pessoa entrar com ele, seu espaço privado se abre.';

  @override
  String get help_partner_q2 => 'O código do meu parceiro não funciona';

  @override
  String get help_partner_a2 => 'Os códigos têm 6 letras e números. Confira com quem o enviou. Um código deixa de funcionar depois de usado ou de expirar, então peça um novo.';

  @override
  String get help_partner_q3 => 'Meu parceiro entrou, mas ainda vejo o convite';

  @override
  String get help_partner_a3 => 'Feche o Attune por completo e abra de novo com conexão à internet. Se o convite ainda aparecer, confira se a pessoa usou o seu código mais recente.';

  @override
  String get help_chat_title => 'Conversa e mensagens';

  @override
  String get help_chat_subtitle => 'Enviar, ler e privacidade na sua conversa';

  @override
  String get help_notifications_title => 'Notificações';

  @override
  String get help_notifications_subtitle => 'Como recebê-las e o que dizem';

  @override
  String get help_notifications_q1 => 'Não estou recebendo notificações';

  @override
  String get help_notifications_a1 => 'Abra Configurações, depois Notificações. Confira se elas estão ativadas para este celular e se as notificações da conversa estão ativadas. Um modo de foco ou a economia de bateria do celular também podem segurá-las.';

  @override
  String get help_notifications_q2 => 'Uma notificação pode mostrar o que meu parceiro escreveu?';

  @override
  String get help_notifications_a2 => 'Só se você ativar \"Mostrar prévias das mensagens\" em Configurações, depois Notificações. Caso contrário, ela diz apenas que há uma nova mensagem.';

  @override
  String get help_privacy_title => 'Privacidade e segurança';

  @override
  String get help_privacy_subtitle => 'Quem vê o quê e como se manter em segurança';

  @override
  String get help_dating_title => 'Encontros';

  @override
  String get help_dating_subtitle => 'Apresentações, matches e seu perfil';

  @override
  String get help_together_title => 'Planejamento, diário e jogos';

  @override
  String get help_together_subtitle => 'O que vocês fazem juntos';

  @override
  String get help_yourself_title => 'Só para você';

  @override
  String get help_yourself_subtitle => 'Seu diário, quizzes e Cura';

  @override
  String get help_not_working_title => 'Algo não está funcionando';

  @override
  String get help_not_working_subtitle => 'Lento, travado ou sem carregar';

  @override
  String get help_not_working_q1 => 'Uma tela travou ou não carrega';

  @override
  String get help_not_working_a1 => 'Verifique sua internet, depois feche o Attune por completo e abra de novo. Confira se você tem a versão mais recente.';

  @override
  String get help_not_working_q2 => 'Vou perder alguma coisa se reinstalar?';

  @override
  String get help_not_working_a2 => 'O que já foi enviado ou salvo fica guardado com a sua conta. Rascunhos e qualquer coisa ainda esperando para ser enviada naquele celular podem se perder, então deixe terminar primeiro.';

  @override
  String get help_not_working_q3 => 'Como informo um problema?';

  @override
  String get help_not_working_a3 => 'Configurações, depois Enviar feedback, e escolha \"Escreva para nós\". Conte o que você fez e o que aconteceu.';

  @override
  String get help_survey_working_veryWell => 'Muito bem';

  @override
  String get help_survey_working_well => 'Bem';

  @override
  String get help_survey_working_okay => 'Está razoável';

  @override
  String get help_survey_working_notWell => 'Não muito bem';

  @override
  String get help_survey_working_badly => 'Mal';

  @override
  String get help_survey_withoutIt_very => 'Sentiria muita decepção';

  @override
  String get help_survey_withoutIt_somewhat => 'Sentiria um pouco de decepção';

  @override
  String get help_survey_withoutIt_not => 'Não me importaria';

  @override
  String get help_survey_feature_chat => 'Conversa';

  @override
  String get help_survey_feature_stories => 'Stories';

  @override
  String get help_survey_feature_plans => 'Calendário e lembretes';

  @override
  String get help_survey_feature_couplesJournal => 'Diário do casal';

  @override
  String get help_survey_feature_map => 'Mapa';

  @override
  String get help_survey_feature_games => 'Jogos';

  @override
  String get help_survey_feature_pulse => 'Pulse';

  @override
  String get help_survey_feature_aiHelp => 'Pergunte ao Attune';

  @override
  String get help_survey_feature_dating => 'Encontros';

  @override
  String get help_survey_feature_quizzes => 'Quizzes';

  @override
  String get help_survey_feature_reflection => 'Diário de reflexão';

  @override
  String get help_survey_feature_healing => 'Cura';

  @override
  String get help_survey_feature_opinions => 'Opiniões';

  @override
  String get help_survey_feature_other => 'Outra coisa';

  @override
  String get help_survey_why_hardToFind => 'É difícil de encontrar';

  @override
  String get help_survey_why_confusing => 'É confuso';

  @override
  String get help_survey_why_slowOrBroken => 'É lento ou não funciona';

  @override
  String get help_survey_why_notNeeded => 'Não preciso disso';

  @override
  String get help_survey_why_uncomfortable => 'Me deixa desconfortável';

  @override
  String get help_survey_why_missing => 'Falta alguma coisa';

  @override
  String get help_feedback_notRead => 'Os comentários não são lidos na hora. Se precisar de ajuda agora, abra o suporte.';

  @override
  String get help_feedback_thanksLine => 'Obrigado. Uma pessoa da nossa equipe lê cada um.';

  @override
  String get help_feedback_writeHint => 'Não inclua mensagens privadas nem dados de outras pessoas. Não podemos responder por aqui; para obter uma resposta, use a Ajuda.';

  @override
  String get help_survey_it => 'isso';

  @override
  String help_survey_q_leastWhy(String feature) {
    return 'O que incomoda você sobre $feature?';
  }

  @override
  String help_survey_questionOf(int number, int total, String title) {
    return 'Pergunta $number de $total. $title';
  }

  @override
  String help_survey_chooseUpTo(int count) {
    return 'Escolha até $count.';
  }

  @override
  String help_survey_outOf10(int number) {
    return '$number de 10';
  }

  @override
  String get help_feedback_notInStore => 'O Attune ainda não está na loja. Obrigado por querer avaliá-lo.';

  @override
  String get help_feedback_rate => 'Avalie o Attune';

  @override
  String get help_feedback_rateSub => 'Na App Store ou no Google Play';

  @override
  String get help_feedback_survey => 'Responder a uma pesquisa rápida';

  @override
  String get help_feedback_surveySub => 'Cerca de dois minutos, e você pode pular qualquer pergunta';

  @override
  String get help_feedback_write => 'Escreva para nós';

  @override
  String get help_feedback_writeSub => 'Uma sugestão ou algo que deu errado';

  @override
  String get help_feedback_title => 'Enviar feedback';

  @override
  String get help_feedback_openSupport => 'Abrir o suporte';

  @override
  String get help_feedback_limit => 'Você enviou bastante hoje. Tente de novo amanhã.';

  @override
  String get help_feedback_invalid => 'Não foi possível enviar isso. Tente escrever de outro jeito.';

  @override
  String get help_feedback_failed => 'Não foi possível enviar isso. Verifique sua conexão e tente de novo.';

  @override
  String get help_feedback_thanks => 'Obrigado';

  @override
  String get help_feedback_thanksBody => 'Uma pessoa da nossa equipe lê cada um.';

  @override
  String get help_done => 'Pronto';

  @override
  String get help_feedback_pictureTooBig => 'Essa imagem é grande demais. Tente outra.';

  @override
  String get help_feedback_hintSuggestion => 'O que tornaria o Attune melhor?';

  @override
  String get help_feedback_hintProblem => 'O que você fez e o que aconteceu?';

  @override
  String get help_tooLong => 'Está um pouco longo. Encurte, por favor.';

  @override
  String get help_feedback_kindSuggestion => 'Uma sugestão';

  @override
  String get help_feedback_kindProblem => 'Algo deu errado';

  @override
  String get help_send => 'Enviar';

  @override
  String get help_feedback_screenshotHint => 'Opcional. Não inclua mensagens privadas; vamos apagá-la após 90 dias.';

  @override
  String get help_feedback_addScreenshot => 'Adicionar uma captura de tela';

  @override
  String get help_feedback_screenshotAdded => 'Captura de tela adicionada';

  @override
  String get help_feedback_yourScreenshot => 'Sua captura de tela';

  @override
  String get help_feedback_remove => 'Remover';

  @override
  String get help_title => 'Ajuda';

  @override
  String get help_search => 'Com o que você precisa de ajuda?';

  @override
  String get help_noAnswers => 'Nenhuma resposta para isso';

  @override
  String get help_noAnswersBody => 'Tente outras palavras ou pergunte a nós.';

  @override
  String get help_stillNeed => 'Ainda precisa de ajuda?';

  @override
  String get help_emailUs => 'Envie um e-mail e uma pessoa vai responder.';

  @override
  String get help_survey_answerOne => 'Responda a pelo menos uma pergunta para enviar.';

  @override
  String get help_survey_leaveTitle => 'Sair da pesquisa?';

  @override
  String get help_survey_leaveBody => 'Suas respostas não serão enviadas.';

  @override
  String get help_survey_leave => 'Sair';

  @override
  String get help_survey_keepGoing => 'Continuar';

  @override
  String get help_survey_q_working => 'Como o Attune está funcionando para você?';

  @override
  String get help_survey_q_withoutIt => 'Como você se sentiria se não pudesse mais usar o Attune?';

  @override
  String get help_survey_q_usesMost => 'O que você mais usa?';

  @override
  String get help_survey_q_likesLeast => 'Do que você menos gosta?';

  @override
  String get help_survey_q_improve => 'O que mais precisa melhorar?';

  @override
  String get help_survey_q_improveHow => 'Como poderíamos melhorar?';

  @override
  String get help_survey_q_addFeature => 'Há algo que você adicionaria ao Attune?';

  @override
  String get help_survey_q_recommend => 'Qual a probabilidade de você recomendar o Attune a alguém de confiança?';

  @override
  String get help_survey_q_anythingElse => 'Mais alguma coisa que queira nos contar?';

  @override
  String get help_survey_chooseAny => 'Escolha as que se aplicam.';

  @override
  String get help_survey_scaleHint => '0 é nada provável, 10 é muito provável.';

  @override
  String get help_survey_leaveOutPrivate => 'Não inclua mensagens privadas nem nomes.';

  @override
  String get help_survey_nothing => 'Nada, gosto de tudo';

  @override
  String get help_survey_ownWords => 'Com as suas palavras';

  @override
  String get help_survey_leaveTooltip => 'Sair da pesquisa';

  @override
  String get help_continue => 'Continuar';

  @override
  String get help_skip => 'Pular';

  @override
  String get location_for15Minutes => 'Por 15 minutos';

  @override
  String get location_for1Hour => 'Por 1 hora';

  @override
  String get location_for8Hours => 'Por 8 horas';

  @override
  String get location_updatedJustNow => 'Atualizado agora';

  @override
  String location_updatedMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'há $minutes minutos',
      one: 'há 1 minuto',
    );
    return 'Atualizado $_temp0';
  }

  @override
  String location_updatedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'há $hours horas',
      one: 'há 1 hora',
    );
    return 'Atualizado $_temp0';
  }

  @override
  String location_stopFailed(String time) {
    return 'O Attune não conseguiu acessar a internet para parar o compartilhamento. Seu parceiro pode continuar vendo sua última localização até você voltar a ficar online. O compartilhamento para nesse momento ou, no máximo, às $time.';
  }

  @override
  String location_requestTooSoon(String time) {
    return 'Você perguntou há pouco tempo. Você poderá perguntar de novo depois de $time.';
  }

  @override
  String get location_requestNotOpen => 'No momento, você não pode perguntar onde seu parceiro está nesta conversa.';

  @override
  String get location_requestFailed => 'Seu pedido não foi enviado. Verifique sua conexão e tente de novo.';

  @override
  String get location_youAskedPartner => 'Você perguntou onde seu parceiro está';

  @override
  String location_youAskedName(String name) {
    return 'Você perguntou onde $name está';
  }

  @override
  String get location_partnerWouldLikePartner => 'Seu parceiro gostaria de saber onde você está';

  @override
  String location_partnerWouldLikeName(String name) {
    return '$name gostaria de saber onde você está';
  }

  @override
  String get location_firstUseNote => 'Compartilhe sua localização apenas porque você quer. Ninguém, nem mesmo seu parceiro, deve pressionar você a isso. Se você sentir pressão ou não se sentir em segurança, há ajuda aqui.';

  @override
  String get location_emergency => 'Em uma emergência, ligue para o número de emergência local. O Attune não é um serviço de emergência.';

  @override
  String get location_frequentRequestNote => 'Estão pedindo com frequência onde você está? Você nunca precisa compartilhar.';

  @override
  String get location_accuracyOneMetre => 'Precisão de cerca de 1 metro';

  @override
  String location_accuracyKm(String km) {
    return 'Precisão de cerca de $km km';
  }

  @override
  String location_accuracyMetres(int metres) {
    return 'Precisão de cerca de $metres metros';
  }

  @override
  String location_distanceThousandKm(String thousands) {
    return '$thousands mil km';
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
      other: '$hours horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String location_clockAm(String time) {
    return '$time AM';
  }

  @override
  String location_clockPm(String time) {
    return '$time PM';
  }

  @override
  String get location_practicallyTogether => 'Quase juntos';

  @override
  String location_away(String time) {
    return 'A $time de distância';
  }

  @override
  String location_awayOnFoot(String time) {
    return 'A $time a pé';
  }

  @override
  String location_byRoad(String time) {
    return 'A $time por estrada';
  }

  @override
  String location_theyInCity(String city) {
    return 'Lá em $city';
  }

  @override
  String location_nameInCity(String name, String city) {
    return '$name em $city';
  }

  @override
  String get location_togetherToday => 'Juntos hoje';

  @override
  String get location_togetherTomorrow => 'Juntos amanhã';

  @override
  String location_daysUntilTogether(int days) {
    return '$days dias até vocês ficarem juntos';
  }

  @override
  String location_apartForNow(String distance) {
    return '$distance de distância por enquanto';
  }

  @override
  String location_apart(String distance) {
    return '$distance de distância';
  }

  @override
  String location_clockWhereTheyAre(String time) {
    return '$time onde seu parceiro está';
  }

  @override
  String location_clockThere(String time) {
    return '$time lá';
  }

  @override
  String get location_yourPartnerLower => 'seu parceiro';

  @override
  String get location_notifTitle => 'Compartilhando sua localização';

  @override
  String get location_notifChannel => 'Localização em tempo real';

  @override
  String location_notifText(String chatName, String until) {
    return 'Compartilhando sua localização com $chatName até $until';
  }

  @override
  String location_bannerSharing(String until) {
    return 'Você está compartilhando sua localização até $until';
  }

  @override
  String get location_stop => 'Parar';

  @override
  String location_bubbleMineUntil(String until) {
    return 'Você está compartilhando a localização em tempo real · até $until';
  }

  @override
  String location_bubbleTheirsUntil(String name, String until) {
    return '$name está compartilhando a localização em tempo real · até $until';
  }

  @override
  String get location_bubbleEnded => 'Localização em tempo real encerrada';

  @override
  String get location_bubbleTitle => 'Localização em tempo real';

  @override
  String get location_bubbleMapMine => 'Sua localização em tempo real';

  @override
  String location_bubbleMapTheirs(String name) {
    return 'Localização de $name';
  }

  @override
  String location_mapOf(String mapLabel) {
    return 'Um mapa de $mapLabel';
  }

  @override
  String get location_opensInMaps => 'Abre no app Mapas';

  @override
  String location_bubbleStale(String name) {
    return 'O celular de $name não envia uma atualização há algum tempo, então este pode não ser o lugar onde a pessoa está agora.';
  }

  @override
  String get location_stopSharing => 'Parar de compartilhar';

  @override
  String get location_seeSupport => 'Ver opções de suporte';

  @override
  String get location_dismissNote => 'Dispensar esta nota';

  @override
  String get location_beforeYouAsk => 'Antes de pedir ou compartilhar';

  @override
  String get location_continue => 'Continuar';

  @override
  String get location_notNow => 'Agora não';

  @override
  String get location_shareMine => 'Compartilhar minha localização';

  @override
  String get location_shareDistance => 'Compartilhe a distância entre vocês';

  @override
  String get location_shareDistanceSub => 'Mostra a distância, nunca a localização';

  @override
  String get location_together => 'Juntos';

  @override
  String get location_close => 'Fechar';

  @override
  String get location_addPhoto => 'Adicionar uma foto';

  @override
  String get location_photoSentNote => 'A foto será enviada junto com o lugar.';

  @override
  String get location_removePhoto => 'Remover a foto';

  @override
  String get location_photo => 'Foto';

  @override
  String get location_opensFullScreen => 'Abre em tela cheia';

  @override
  String location_sharedLocation(String label) {
    return 'Uma localização compartilhada, $label';
  }

  @override
  String location_sharedLocationNote(String label, String note) {
    return 'Uma localização compartilhada, $label, com uma nota: $note';
  }

  @override
  String location_describedPhoto(String described) {
    return '$described, e uma foto';
  }

  @override
  String get location_requestTitle => 'Pedir localização';

  @override
  String get location_requestSending => 'Enviando seu pedido';

  @override
  String location_requestSub(String name) {
    return 'Pergunte onde $name está. Compartilhar é uma escolha';
  }

  @override
  String get location_placeNotFound => 'Esse lugar não foi encontrado no mapa. Tente outro.';

  @override
  String get location_addNote => 'Adicionar uma nota';

  @override
  String get location_sendPhotoFailed => 'Sua localização não foi enviada porque não foi possível enviar a foto. Verifique sua conexão e tente de novo.';

  @override
  String get location_sendFailed => 'Sua localização não foi enviada. Verifique sua conexão e tente de novo.';

  @override
  String get location_refresh => 'Encontrar onde você está de novo';

  @override
  String get location_preciseTab => 'Localização precisa';

  @override
  String get location_nearbyTab => 'Lugares próximos';

  @override
  String get location_whatIsShared => 'O que é compartilhado';

  @override
  String get location_backToMe => 'Voltar para onde você está';

  @override
  String get location_searchHint => 'Busque ou digite um endereço';

  @override
  String get location_sendThis => 'Enviar esta localização';

  @override
  String get location_sendThisSub => 'O ponto sob o pin no mapa';

  @override
  String get location_sendCurrent => 'Enviar sua localização atual';

  @override
  String get location_finding => 'Procurando onde você está';

  @override
  String get location_notFoundNow => 'Não foi possível encontrar sua localização agora. Toque em atualizar, no alto, para tentar de novo, ou busque um lugar em Lugares próximos.';

  @override
  String get location_moveMap => 'Mova o mapa para escolher um ponto.';

  @override
  String get location_searchResults => 'Resultados da busca';

  @override
  String get location_searchUnavailable => 'A busca não está disponível agora. Tente de novo em instantes.';

  @override
  String get location_keepTyping => 'Continue digitando para buscar um lugar.';

  @override
  String get location_noMatch => 'Nenhum lugar corresponde a essa busca.';

  @override
  String get location_findingNearby => 'Procurando lugares próximos';

  @override
  String get location_nearbyUnavailable => 'Não é possível mostrar lugares próximos agora. Você ainda pode buscar um lugar.';

  @override
  String get location_noNearby => 'Nenhum lugar próximo encontrado';

  @override
  String get location_searchOrMove => 'Busque um lugar ou mova o mapa em Localização precisa para escolher um ponto.';

  @override
  String get location_loadingPlaces => 'Carregando lugares';

  @override
  String get location_serviceOff => 'A localização está desativada neste celular, então sua localização atual não aparece. Você ainda pode buscar um lugar ou ativar a localização em Configurações.';

  @override
  String get location_noPermission => 'O Attune não consegue ver onde você está, então sua localização atual não aparece. Você ainda pode buscar um lugar ou permitir a localização para o Attune em Configurações.';

  @override
  String get location_openSettings => 'Abrir Configurações';

  @override
  String get location_explainOne => 'Só o lugar que você escolhe é enviado, uma vez, quando você toca em enviar. Seu parceiro o vê na conversa como um pequeno mapa com o nome e a sua nota, e pode abri-lo no app Mapas.';

  @override
  String get location_explainTwo => 'O Attune nunca compartilha sozinho onde você está, e nada é atualizado depois do envio. Em até 5 minutos após enviar, você pode excluir a mensagem, e o lugar é excluído junto com ela. Depois disso, ele permanece na conversa.';

  @override
  String get location_explainThree => 'Se você optar por compartilhar sua localização em tempo real, seu parceiro vê onde você está enquanto você se move, por 15 minutos, 1 hora ou 8 horas. Só a sua localização mais recente é guardada, e ela é excluída quando o compartilhamento termina.';

  @override
  String get location_liveNoAccess => 'O Attune não consegue ver onde você está, então sua localização em tempo real não pode ser compartilhada. Para compartilhá-la, permita a localização para o Attune em Configurações.';

  @override
  String get location_liveNoFix => 'Não foi possível encontrar sua localização agora, então nada foi compartilhado. Tente de novo em instantes.';

  @override
  String get location_liveFailed => 'Sua localização em tempo real não foi compartilhada. Verifique sua conexão e tente de novo.';

  @override
  String get location_shareLive => 'Compartilhar localização em tempo real';

  @override
  String get location_shareLiveSub => 'Seu parceiro vê onde você está enquanto você se move, pelo tempo que você escolher';

  @override
  String get location_share => 'Compartilhar';

  @override
  String get location_liveExplainOne => 'Seu parceiro vê onde você está na conversa, atualizando conforme você se move, até o horário que você escolher. Você pode parar de compartilhar a qualquer momento.';

  @override
  String get location_liveExplainTwo => 'Só a sua localização mais recente é guardada, e ela é excluída quando o compartilhamento termina. O compartilhamento também termina se você desativar a localização ou sair da conta.';

  @override
  String get couple_widgetNothingYet => 'Nada para mostrar ainda';

  @override
  String couple_widgetDays(int days) {
    return '$days dias';
  }

  @override
  String get couple_widgetUntilTogether => 'até vocês ficarem juntos';

  @override
  String get coupleMap_widgetToggle => 'Mostrar a distância na minha tela inicial';

  @override
  String get coupleMap_widgetToggleSub => 'Sem nomes nem lugares. Apagado pela saída rápida.';

  @override
  String get coupleMap_widgetPreview => 'Sua tela inicial mostra algo assim';

  @override
  String get coupleMap_widgetHowToIos => 'Toque e segure a tela inicial, toque em + e procure o Attune';

  @override
  String get coupleMap_widgetHowToAndroid => 'Toque e segure a tela inicial, toque em Widgets e procure o Attune';

  @override
  String get coupleMap_updateFailed => 'Não foi possível atualizar sua área. Tente de novo.';

  @override
  String get coupleMap_noPlacesToRemove => 'Nenhum lugar para remover';

  @override
  String coupleMap_removedPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lugares removidos',
      one: '1 lugar removido',
    );
    return '$_temp0';
  }

  @override
  String coupleMap_pausedLeft(String left) {
    return 'Em pausa · faltam $left';
  }

  @override
  String coupleMap_approximate(String place) {
    return '$place · aproximado';
  }

  @override
  String get coupleMap_pinToMap => 'Fixar no nosso mapa';

  @override
  String coupleMap_pinToMapSub(String sub) {
    return 'Fixar no nosso mapa. $sub';
  }

  @override
  String get coupleMap_sharing => 'Compartilhando';

  @override
  String get coupleMap_chipOff => 'Desativado';

  @override
  String get coupleMap_chipPaused => 'Em pausa';

  @override
  String coupleMap_chipPausedFor(String left) {
    return 'Em pausa · $left';
  }

  @override
  String get coupleMap_chipLocationOff => 'Localização desativada para o Attune';

  @override
  String coupleMap_chipSharingWith(String name) {
    return 'Compartilhando minha área com $name';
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
  String get coupleMap_noticeNotSharing => 'Veja a distância entre vocês — compartilha seu bairro, nunca seu endereço';

  @override
  String get coupleMap_noticeLocationOff => 'Ative a localização para o Attune compartilhar sua área';

  @override
  String get coupleMap_noticeJustYou => 'Só você no mapa por enquanto';

  @override
  String get coupleMap_together => 'Juntos';

  @override
  String coupleMap_togetherIn(String city) {
    return 'Juntos · $city';
  }

  @override
  String coupleMap_inCity(String city) {
    return 'em $city';
  }

  @override
  String get coupleMap_back => 'Voltar';

  @override
  String get coupleMap_satellite => 'Vista de satélite';

  @override
  String get coupleMap_mapView => 'Vista de mapa';

  @override
  String get coupleMap_storiesBoth => 'Stories: vocês dois';

  @override
  String get coupleMap_storiesMine => 'Stories: meus';

  @override
  String coupleMap_storiesPartner(String name) {
    return 'Stories: de $name';
  }

  @override
  String get coupleMap_recentre => 'Centralizar em nós';

  @override
  String get coupleMap_list => 'Lista';

  @override
  String get coupleMap_zoomIn => 'Aumentar o zoom';

  @override
  String get coupleMap_zoomOut => 'Diminuir o zoom';

  @override
  String get coupleMap_pinHint => 'Os stories que você fixa pela câmera aparecem aqui';

  @override
  String get coupleMap_pinPaused => 'Sua área está em pausa';

  @override
  String get coupleMap_pinNearHome => 'Este lugar parece estar perto da sua área de casa';

  @override
  String get coupleMap_pinNotFound => 'Não foi possível encontrar este lugar';

  @override
  String get coupleMap_pinAllow => 'Permita a localização para o Attune fixar lugares';

  @override
  String get coupleMap_pinTurnOn => 'Ative a localização para fixar lugares';

  @override
  String get coupleMap_pinFinding => 'Procurando este lugar…';

  @override
  String get coupleMap_asksLocation => 'Pede a localização';

  @override
  String get coupleMap_opensSettings => 'Abre as Configurações';

  @override
  String get coupleMap_you => 'Você';

  @override
  String get coupleMap_areaShared => 'Sua área está compartilhada';

  @override
  String get coupleMap_onMap => 'No mapa';

  @override
  String get coupleMap_onOurMap => 'No nosso mapa';

  @override
  String get coupleMap_loadFailed => 'Não foi possível carregar seu mapa. Tente de novo.';

  @override
  String get coupleMap_loading => 'Carregando seu mapa…';

  @override
  String coupleMap_chipSemantics(String label) {
    return 'Compartilhamento: $label';
  }

  @override
  String get coupleMap_chipHint => 'Abre as configurações de compartilhamento';

  @override
  String get coupleMap_homeConfirmTitle => 'Usar o lugar onde você está agora como sua área de casa?';

  @override
  String get coupleMap_homeConfirmBody => 'Ela fica só neste celular. Os lugares fixados perto dela começam desativados.';

  @override
  String get coupleMap_useHere => 'Usar aqui';

  @override
  String get coupleMap_cancel => 'Cancelar';

  @override
  String get coupleMap_homeNotFound => 'Não foi possível encontrar onde você está. Tente de novo.';

  @override
  String get coupleMap_removeAllTitle => 'Remover todos os seus lugares?';

  @override
  String get coupleMap_removeAllBody => 'Seus stories continuam.';

  @override
  String get coupleMap_removeAll => 'Remover todos';

  @override
  String get coupleMap_untilTurnedOn => 'Até você reativar';

  @override
  String get coupleMap_backNextOpen => 'Depois volta na próxima vez que você abrir';

  @override
  String get coupleMap_shareArea => 'Compartilhar minha área aproximada';

  @override
  String get coupleMap_shareAreaSub => 'Seu bairro, nunca seu endereço. Atualiza quando você abre o Attune.';

  @override
  String get coupleMap_pause1 => 'Pausar por 1 hora';

  @override
  String get coupleMap_pause8 => 'Pausar por 8 horas';

  @override
  String get coupleMap_pauseUntil => 'Pausar até eu retomar';

  @override
  String get coupleMap_resume => 'Retomar';

  @override
  String get coupleMap_pausedUntilResume => 'Em pausa até você retomar';

  @override
  String get coupleMap_pauseNote => 'Pausar esconde vocês um do outro. Ninguém é avisado.';

  @override
  String get coupleMap_warnHome => 'Avisar quando eu estiver perto de casa';

  @override
  String get coupleMap_warnHomeSub => 'Usa onde você está agora. Fica só neste celular.';

  @override
  String get coupleMap_homeSet => 'Área de casa definida';

  @override
  String get coupleMap_homeSetSub => 'Os lugares fixados perto dela começam desativados';

  @override
  String get coupleMap_clearHome => 'Limpar a área de casa';

  @override
  String get coupleMap_clearHomeSub => 'Esquecer neste celular';

  @override
  String get coupleMap_removeAllMine => 'Remover todos os meus lugares';

  @override
  String get coupleMap_removeAllMineSub => 'Seus stories continuam';

  @override
  String get timeline_typeMilestone => 'Marco';

  @override
  String get timeline_typeConflict => 'Conflito';

  @override
  String get timeline_typeHighlight => 'Destaque';

  @override
  String get timeline_typeFirst => 'Primeira vez';

  @override
  String get timeline_typeAnniversary => 'Aniversário de relacionamento';

  @override
  String get timeline_typeWin => 'Conquista';

  @override
  String get timeline_logAMoment => 'Registrar um momento';

  @override
  String timeline_editType(String type) {
    return 'Editar $type';
  }

  @override
  String get timeline_whatHappenedTitle => 'O que aconteceu?';

  @override
  String get timeline_hintMilestone => 'ex.: Ficamos noivos, Fomos morar juntos';

  @override
  String get timeline_hintConflict => 'ex.: Discussão sobre planos, Desacordo sobre dinheiro';

  @override
  String get timeline_hintHighlight => 'ex.: Noite a dois perfeita, Rimos até chorar';

  @override
  String get timeline_hintFirst => 'ex.: Primeiro beijo, Primeira viagem juntos';

  @override
  String get timeline_hintAnniversary => 'ex.: 1 ano juntos, Aniversário de namoro';

  @override
  String get timeline_hintDefault => 'Digite um título';

  @override
  String get timeline_you => 'Você';

  @override
  String get timeline_partner => 'Parceiro';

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
      other: '$count próximos',
      one: 'Próximo',
    );
    return '$_temp0';
  }

  @override
  String get timeline_allMonths => 'Todos os meses';

  @override
  String get timeline_reminderFailed => 'Não foi possível adicionar esse lembrete — tente de novo pelo Calendário.';

  @override
  String get timeline_chooseType => 'Escolha que tipo de momento é.';

  @override
  String get timeline_giveTitle => 'Dê um título a ele.';

  @override
  String get timeline_saveFailed => 'Não foi possível salvar esse momento. Tente de novo.';

  @override
  String get timeline_revisitTitle => 'Lembrar vocês de revisitar isso no ano que vem?';

  @override
  String get timeline_revisitBody => 'Vamos lembrar vocês dois por volta desta data a cada ano.';

  @override
  String get timeline_revisitYes => 'Adicionar';

  @override
  String get timeline_revisitNo => 'Agora não';

  @override
  String get timeline_whatKind => 'Que tipo de momento?';

  @override
  String get timeline_whenWasIt => 'Quando foi?';

  @override
  String get timeline_howDidItFeel => 'Como foi?';

  @override
  String get timeline_save => 'Salvar';

  @override
  String get timeline_whatHappened => 'O que aconteceu';

  @override
  String get timeline_whatHappenedSub => 'Um título curto que vocês dois reconheçam. A nota é só para os detalhes.';

  @override
  String get timeline_titleLabel => 'Título';

  @override
  String get timeline_noteLabel => 'Nota (opcional)';

  @override
  String get timeline_noteHint => 'O que aconteceu? Como foi?';

  @override
  String get timeline_when => 'Quando';

  @override
  String get timeline_whenSub => 'O dia em que aconteceu. Pode ser de anos atrás.';

  @override
  String get timeline_dateLabel => 'Data';

  @override
  String get timeline_whoSees => 'Quem vê';

  @override
  String get timeline_whoSeesSub => 'Só para mim mantém o momento fora da linha do tempo do seu parceiro. Ele ainda ajuda você a olhar para trás.';

  @override
  String get timeline_justForMe => 'Só para mim';

  @override
  String get timeline_howItFelt => 'Como foi';

  @override
  String get timeline_howItFeltSub => 'Opcional. Deixe em branco se preferir não dizer.';

  @override
  String get timeline_notSet => 'Não definido';

  @override
  String get timeline_moodDifficult => 'Difícil';

  @override
  String get timeline_moodAmazing => 'Incrível';

  @override
  String get timeline_typeScreenNote => 'Os momentos que você registra aparecem na linha do tempo compartilhada, então seu parceiro também os vê. Um conflito pode ser mantido só para você.';

  @override
  String get timeline_loadingMonth => 'Carregando este mês';

  @override
  String get timeline_today => 'Hoje';

  @override
  String get timeline_tomorrow => 'Amanhã';

  @override
  String timeline_emptyMonth(String monthName) {
    return 'Nada em $monthName ainda.';
  }

  @override
  String get timeline_emptyMonthSub => 'Toque em + para adicionar um momento, um lembrete ou um plano.';

  @override
  String timeline_thisWeek(String range) {
    return 'Esta semana · $range';
  }

  @override
  String timeline_weekRange(int w, String range) {
    return 'Semana $w · $range';
  }

  @override
  String get timeline_all => 'Todas';

  @override
  String timeline_week(int w) {
    return 'Semana $w';
  }

  @override
  String timeline_emptyWeek(int week) {
    return 'Nada na semana $week.';
  }

  @override
  String get timeline_noRelationship => 'Nenhum relacionamento ativo encontrado';

  @override
  String timeline_loadFailed(String error) {
    return 'Erro ao carregar o calendário: $error';
  }

  @override
  String get timeline_momentSaved => 'Momento salvo.';

  @override
  String get timeline_addCalendar => 'Adicionar ao calendário';

  @override
  String get timeline_addCalendarSub => 'Um horário para guardar: jantar às 19h, o dentista, uma tarde ocupada';

  @override
  String get timeline_startPlan => 'Começar um plano';

  @override
  String get timeline_startPlanSub => 'Listas, um orçamento e uma contagem regressiva, em Planejamento';

  @override
  String get timeline_logAMomentSub => 'Um marco, um conflito, um destaque...';

  @override
  String get timeline_addReminder => 'Adicionar um lembrete';

  @override
  String get timeline_addReminderSub => 'Aniversário de relacionamento, aniversário ou qualquer data';

  @override
  String get timeline_iNoticed => 'Eu reparei…';

  @override
  String get timeline_iNoticedSub => 'Um agradecimento por algo específico';

  @override
  String get timeline_shareWin => 'Compartilhar uma conquista';

  @override
  String get timeline_shareWinSub => 'Boas notícias, grandes ou pequenas';

  @override
  String timeline_addToDay(String date) {
    return 'Adicionar a $date';
  }

  @override
  String get timeline_legendStory => 'Story';

  @override
  String get timeline_legendUpcoming => 'Próximos';

  @override
  String get timeline_addToThisDay => 'Adicionar a este dia';

  @override
  String get timeline_whatsOn => 'O que está marcado';

  @override
  String get timeline_dayEmpty => 'Nenhum momento ou plano neste dia.';

  @override
  String get timeline_loadingDay => 'Carregando este dia';

  @override
  String get timeline_loadingStories => 'Carregando stories';

  @override
  String get timeline_dayStoriesFailed => 'Não foi possível carregar os stories deste dia.';

  @override
  String get timeline_retry => 'Tentar de novo';

  @override
  String get timeline_monthStoriesFailed => 'Não foi possível carregar os stories deste mês.';

  @override
  String get timeline_loadingMonthStories => 'Carregando os stories deste mês';

  @override
  String get timeline_edit => 'Editar';

  @override
  String get timeline_delete => 'Excluir';

  @override
  String get timeline_onlyYou => 'Só você pode ver isto';

  @override
  String get timeline_mood => 'Humor:';

  @override
  String timeline_loggedBy(String loggedByName) {
    return 'Registrado por: $loggedByName';
  }

  @override
  String get timeline_listEmptyTitle => 'A história do seu relacionamento começa aqui.';

  @override
  String get timeline_listEmptySub => 'Registre seu primeiro momento — um marco, um destaque ou até um conflito que vocês superaram juntos.';

  @override
  String timeline_storiesFromDay(String label) {
    return 'Stories deste dia, $label';
  }

  @override
  String get timeline_storiesWord => 'Stories';

  @override
  String get opinions_opinionWord => 'Opinião';

  @override
  String get opinions_report => 'Denunciar';

  @override
  String get opinions_hide => 'Ocultar esta opinião';

  @override
  String get opinions_hideSub => 'Você não verá esta opinião nos seus feeds';

  @override
  String get opinions_mute => 'Silenciar esta pessoa';

  @override
  String get opinions_muteSub => 'Deixar de ver as opiniões dessa pessoa';

  @override
  String get opinions_edit => 'Editar';

  @override
  String get opinions_editSub => 'Em até 15 minutos após publicar';

  @override
  String get opinions_copyText => 'Copiar texto';

  @override
  String get opinions_copied => 'Copiado para a área de transferência';

  @override
  String get opinions_delete => 'Excluir';

  @override
  String get opinions_reportThisOpinion => 'Denunciar esta opinião';

  @override
  String get opinions_reportThanks24 => 'Obrigado. Vamos analisar isso em até 24 horas.';

  @override
  String get opinions_unavailable => 'Esta opinião não está disponível.';

  @override
  String get opinions_tabOpinions => 'Opiniões';

  @override
  String get opinions_tabReposts => 'Reposts';

  @override
  String get opinions_tabBookmarks => 'Salvos';

  @override
  String get opinions_signInNeeded => 'Entre para realizar esta ação';

  @override
  String get opinions_following => 'Seguindo.';

  @override
  String get opinions_unfollowFailed => 'Não foi possível deixar de seguir.';

  @override
  String get opinions_followFailed => 'Não foi possível seguir.';

  @override
  String get opinions_unfollow => 'Deixar de seguir';

  @override
  String get opinions_follow => 'Seguir';

  @override
  String get opinions_profileEmptyMine => 'Você ainda não publicou nenhuma opinião';

  @override
  String get opinions_noOpinionsYet => 'Nenhuma opinião ainda';

  @override
  String get opinions_nothingReposted => 'Nada repostado ainda';

  @override
  String get opinions_nothingRepostedSub => 'Toque no ícone de repetir em qualquer opinião para compartilhá-la e guardá-la aqui.';

  @override
  String get opinions_nothingSaved => 'Nada salvo ainda';

  @override
  String get opinions_nothingSavedSub => 'Toque no marcador em qualquer opinião para guardá-la aqui para depois.';

  @override
  String get opinions_commentEditClosed => 'Esse comentário não pode mais ser editado — o prazo de 15 minutos acabou.';

  @override
  String get opinions_commentLength => 'Um comentário deve ter entre 1 e 5000 caracteres.';

  @override
  String get opinions_editSaveFailed => 'Não foi possível salvar essa edição.';

  @override
  String get opinions_deleteCommentTitle => 'Excluir este comentário?';

  @override
  String get opinions_cannotUndo => 'Isso não pode ser desfeito.';

  @override
  String opinions_postCommentFailed(String e) {
    return 'Falha ao publicar o comentário: $e';
  }

  @override
  String get opinions_noComments => 'Nenhum comentário ainda';

  @override
  String get opinions_noCommentsSub => 'O que você acha? Fique à vontade para dar sua opinião';

  @override
  String get opinions_replyingTo => 'Respondendo a';

  @override
  String get opinions_addComment => 'Adicionar um comentário...';

  @override
  String get opinions_seeMore => 'Ver mais';

  @override
  String get opinions_cancel => 'Cancelar';

  @override
  String get opinions_saving => 'Salvando…';

  @override
  String get opinions_save => 'Salvar';

  @override
  String get opinions_reply => 'Responder';

  @override
  String get opinions_likeFailed => 'Não foi possível atualizar sua curtida.';

  @override
  String get opinions_reportThisComment => 'Denunciar este comentário';

  @override
  String get opinions_all => 'Todas';

  @override
  String get opinions_discoverEmptySub => 'Seja a primeira pessoa a compartilhar seus pensamentos';

  @override
  String get opinions_writeFirst => 'Escreva sua primeira opinião';

  @override
  String get opinions_editOpinion => 'Editar opinião';

  @override
  String get opinions_editHint => 'Diga o que pensa…';

  @override
  String get opinions_editRule => 'Edições são permitidas em até 15 minutos após a publicação. Publicações editadas mostram o rótulo \"editado\".';

  @override
  String get opinions_postEditClosed => 'Essa publicação não pode mais ser editada — o prazo de 15 minutos acabou.';

  @override
  String get opinions_opinionLength => 'Sua opinião deve ter entre 1 e 5000 caracteres.';

  @override
  String opinions_charsLeft(int remaining) {
    return '$remaining caracteres restantes';
  }

  @override
  String get opinions_followingLoggedOutTitle => 'Sem Opiniões';

  @override
  String get opinions_followingLoggedOutSub => 'Entre para ver as opiniões de quem você segue';

  @override
  String get opinions_followingEmpty => 'Você ainda não segue ninguém';

  @override
  String get opinions_followingEmptySub => 'Vá para Descobrir e encontre vozes com as quais você se identifica';

  @override
  String get opinions_mutedTitle => 'Silenciados';

  @override
  String get opinions_noOneMuted => 'Ninguém silenciado';

  @override
  String get opinions_noOneMutedSub => 'Silencie alguém pelo menu da opinião dessa pessoa para deixar de ver as publicações dela nos seus feeds.';

  @override
  String opinions_mutedWhen(String mutedAt) {
    return 'Silenciado $mutedAt';
  }

  @override
  String get opinions_unmute => 'Reativar';

  @override
  String get opinions_unmuted => 'Reativado. As publicações dessa pessoa podem aparecer de novo.';

  @override
  String get opinions_unmuteFailed => 'Não foi possível reativar essa pessoa.';

  @override
  String get opinions_needPhonePost => 'Continue com o número de telefone pela Conversa para publicar uma opinião.';

  @override
  String get opinions_needPhoneQuote => 'Continue com o número de telefone pela Conversa para citar opiniões.';

  @override
  String opinions_postFailed(String e) {
    return 'Falha ao publicar: $e';
  }

  @override
  String get opinions_post => 'Publicar';

  @override
  String get opinions_composeHint => 'O que você está pensando?';

  @override
  String get opinions_shareHonestly => 'Compartilhe com sinceridade';

  @override
  String get opinions_shareHonestlySub => 'Opiniões são um feed público de pensamentos sinceros sobre relacionamentos e encontros. Adicione tags para que pessoas que passam pela mesma situação possam encontrá-la.';

  @override
  String get opinions_anonymous => 'Anônimo por princípio';

  @override
  String get opinions_anonymousSub => 'Os outros veem apenas o seu identificador e a sua situação de relacionamento no momento em que você publica — nunca seu nome ou sua foto. Deixe de fora detalhes que possam identificar você ou seu parceiro.';

  @override
  String get opinions_quotes => 'Citações';

  @override
  String get opinions_engagement => 'Engajamento';

  @override
  String get opinions_noQuotes => 'Nenhuma citação ainda';

  @override
  String get opinions_noQuotesSub => 'Quando alguém cita esta opinião para acrescentar um pensamento próprio, ela aparece aqui.';

  @override
  String get opinions_noReposts => 'Nenhum repost ainda';

  @override
  String get opinions_noRepostsSub => 'Quando alguém repostar esta opinião, a pessoa aparece aqui.';

  @override
  String get opinions_addTooltip => 'Adicionar uma opinião';

  @override
  String get opinions_tags => 'Tags';

  @override
  String get opinions_tabFollowing => 'Seguindo';

  @override
  String get opinions_tabDiscover => 'Descobrir';

  @override
  String get opinions_quoteTitle => 'Citar opinião';

  @override
  String get opinions_quoteHint => 'Acrescente seu ponto de vista…';

  @override
  String opinions_followingTag(String tag) {
    return 'Seguindo #$tag.';
  }

  @override
  String get opinions_unfollowTagFailed => 'Não foi possível deixar de seguir essa tag.';

  @override
  String get opinions_followTagFailed => 'Não foi possível seguir essa tag.';

  @override
  String opinions_noTagged(String tag) {
    return 'Nenhuma opinião com a tag #$tag';
  }

  @override
  String get opinions_noTaggedSub => 'Marque uma opinião com esta tag ao publicar para começar.';

  @override
  String get opinions_findByTag => 'Encontre opiniões usando uma tag';

  @override
  String get opinions_noMatchingTag => 'Nenhuma tag correspondente';

  @override
  String get opinions_noMatchingTagSub => 'As tags são uma lista fixa, então só existem estes temas.';

  @override
  String get opinions_hidden => 'Ocultada. Você não verá isto de novo.';

  @override
  String get opinions_hideFailed => 'Não foi possível ocultar isso.';

  @override
  String get opinions_muted => 'Você não verá mais publicações dessa pessoa.';

  @override
  String get opinions_muteFailed => 'Não foi possível silenciar essa pessoa.';

  @override
  String get opinions_unsaveFailed => 'Não foi possível remover isso dos salvos.';

  @override
  String get opinions_saveFailed => 'Não foi possível salvar isso.';

  @override
  String get opinions_repostOwn => 'Você não pode repostar sua própria opinião.';

  @override
  String get opinions_unrepostFailed => 'Não foi possível desfazer esse repost.';

  @override
  String get opinions_repostFailed => 'Não foi possível repostar isso.';

  @override
  String get opinions_reactOwn => 'Você não pode reagir à sua própria opinião.';

  @override
  String get opinions_someone => 'Alguém';

  @override
  String get opinions_quotedGone => 'Esta opinião não está mais disponível';

  @override
  String opinions_followersSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' seguidores',
      one: ' seguidor',
    );
    return '$_temp0';
  }

  @override
  String opinions_commentsSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' comentários',
      one: ' comentário',
    );
    return '$_temp0';
  }

  @override
  String opinions_agoWeeks(int n) {
    return 'há $n sem';
  }

  @override
  String opinions_agoDays(int n) {
    return 'há $n d';
  }

  @override
  String opinions_agoHours(int n) {
    return 'há $n h';
  }

  @override
  String opinions_agoMinutes(int n) {
    return 'há $n min';
  }

  @override
  String get opinions_justNow => 'agora';

  @override
  String get opinions_reasonRealPerson => 'Identifica uma pessoa real';

  @override
  String get opinions_reasonHarmful => 'Conteúdo nocivo ou perigoso';

  @override
  String get opinions_reasonExplicit => 'Conteúdo sexual explícito';

  @override
  String get opinions_reasonHate => 'Discurso de ódio ou discriminação';

  @override
  String get opinions_reasonSpam => 'Spam';

  @override
  String get opinions_reasonOther => 'Outro';

  @override
  String get stories_prepTooLong => 'Esse vídeo tem mais de um minuto.';

  @override
  String get stories_prepTooShort => 'Esse vídeo é curto demais. Segure um pouco mais.';

  @override
  String stories_prepCouldntPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Essa foto não pôde ser preparada. Tente de novo.',
        'other': 'Esse vídeo não pôde ser preparado. Tente de novo.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepNotSavedTry(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Essa foto não foi salva. Tente de novo.',
        'other': 'Esse vídeo não foi salvo. Tente de novo.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntRead(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Essa foto não pôde ser lida. Tente de novo.',
        'other': 'Esse vídeo não pôde ser lido. Tente de novo.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_prepCouldntSave(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Essa foto não pôde ser salva. Tente de novo.',
        'other': 'Esse vídeo não pôde ser salvo. Tente de novo.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_placeDropped => 'Compartilhado sem um lugar. Não conseguimos encontrar onde você está a tempo.';

  @override
  String get stories_signInToShare => 'Entre de novo para compartilhar um story.';

  @override
  String get stories_couldNotPost => 'Isso não pôde ser publicado.';

  @override
  String stories_retryPrepare(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Não foi possível preparar essa foto. Toque em Compartilhar para tentar de novo.',
        'other': 'Não foi possível preparar esse vídeo. Toque em Compartilhar para tentar de novo.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_noticePlaceDropped => 'Seu story foi compartilhado sem um lugar. Não conseguimos encontrar onde você está a tempo.';

  @override
  String get stories_noticeTooLong => 'Seu story não foi compartilhado. Esse vídeo tem mais de um minuto. Grave um mais curto para compartilhá-lo.';

  @override
  String get stories_noticeTooShort => 'Seu story não foi compartilhado. Esse vídeo era curto demais. Segure um pouco mais da próxima vez.';

  @override
  String stories_noticePrepared(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Seu story não foi compartilhado. Essa foto não pôde ser preparada. Tire-a de novo para compartilhá-la.',
        'other': 'Seu story não foi compartilhado. Esse vídeo não pôde ser preparado. Grave-o de novo para compartilhá-lo.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSaved(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Seu story não foi compartilhado. Essa foto não foi salva. Tire-a de novo para compartilhá-la.',
        'other': 'Seu story não foi compartilhado. Esse vídeo não foi salvo. Grave-o de novo para compartilhá-lo.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeUnreadable(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Seu story não foi compartilhado. Essa foto não pôde ser lida. Tire-a de novo para compartilhá-la.',
        'other': 'Seu story não foi compartilhado. Esse vídeo não pôde ser lido. Grave-o de novo para compartilhá-lo.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeNotSavedAfter(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Seu story não foi compartilhado. Essa foto não pôde ser salva. Tire-a de novo para compartilhá-la.',
        'other': 'Seu story não foi compartilhado. Esse vídeo não pôde ser salvo. Grave-o de novo para compartilhá-lo.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_noticeOther(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Seu story não foi compartilhado. Algo deu errado ao preparar essa foto. Tire-a de novo para compartilhá-la.',
        'other': 'Seu story não foi compartilhado. Algo deu errado ao preparar esse vídeo. Grave-o de novo para compartilhá-lo.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outMissing(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Esta foto não está mais neste celular.',
        'other': 'Este vídeo não está mais neste celular.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outTooLarge(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Esta foto é grande demais para ser publicada.',
        'other': 'Este vídeo é grande demais para ser publicado.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outRejected(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Esta foto não pode ser publicada.',
        'other': 'Este vídeo não pode ser publicado.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outForbidden => 'Você não pode mais publicar neste story.';

  @override
  String stories_outInvalid(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Esta foto não pôde ser publicada.',
        'other': 'Este vídeo não pôde ser publicado.',
      },
    );
    return '$_temp0';
  }

  @override
  String stories_outSlow(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Sua conexão estava lenta demais para publicar esta foto. Tente de novo no Wi-Fi.',
        'other': 'Sua conexão estava lenta demais para publicar este vídeo. Tente de novo no Wi-Fi.',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_outSignIn => 'Entre de novo para publicar seu story.';

  @override
  String get stories_outDefault => 'Seu story não pôde ser publicado.';

  @override
  String get stories_pendingStuck => 'Ainda tentando publicar seu story. Ele pode já ter sido publicado, então confira seu story.';

  @override
  String get stories_pendingWaiting => 'Aguardando conexão. Seu story será publicado quando você voltar a ficar online.';

  @override
  String get stories_posting => 'Publicando seu story…';

  @override
  String get stories_ringAdd => 'Adicionar ao seu story';

  @override
  String stories_ringMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return 'Seu story, $_temp0';
  }

  @override
  String stories_ringPostingCount(int posted) {
    return 'Seu story, publicando, $posted publicados';
  }

  @override
  String get stories_ringPosting => 'Seu story, publicando';

  @override
  String stories_ringPartnerAllSeen(String name, int active) {
    String _temp0 = intl.Intl.pluralLogic(
      active,
      locale: localeName,
      other: '$active itens',
      one: '1 item',
    );
    return 'Story de $name, $_temp0, todos vistos';
  }

  @override
  String stories_ringPartnerNew(String name, int fresh, int active) {
    return 'Story de $name, $fresh novos de $active';
  }

  @override
  String stories_dayRingMine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return 'Seus stories deste dia, $_temp0';
  }

  @override
  String stories_dayRingPartner(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return 'Stories de $name deste dia, $_temp0';
  }

  @override
  String stories_dayRingPartnerUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return 'Stories do seu parceiro deste dia, $_temp0';
  }

  @override
  String get stories_ringsOffline => 'Você está offline';

  @override
  String get stories_ringsRefreshFailed => 'Não foi possível atualizar seus stories';

  @override
  String get stories_ringsLoadFailed => 'Não foi possível carregar seus stories';

  @override
  String get stories_ringsShowingLast => 'Mostrando os últimos que este celular viu.';

  @override
  String get stories_ringsTryAgain => 'Tente de novo em instantes.';

  @override
  String get stories_ringsLoadOnline => 'Eles serão carregados quando você voltar a ficar online.';

  @override
  String get stories_stillPosting => 'Ainda publicando. Ele estará aqui em instantes.';

  @override
  String stories_orphaned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories de um relacionamento anterior não puderam ser publicados.',
      one: 'Um story de um relacionamento anterior não pôde ser publicado.',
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
  String get stories_pastOpenAgain => 'Este espaço está aberto de novo. Exclua isto pelo calendário.';

  @override
  String get stories_pastDeleteFailed => 'Não foi possível excluir. Tente de novo.';

  @override
  String get stories_pastDeleteOffline => 'Não foi possível excluir. Verifique sua conexão e tente de novo.';

  @override
  String get stories_pastTitle => 'Seus stories de capítulos passados';

  @override
  String stories_pastSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0 que só você pode ver e excluir';
  }

  @override
  String get stories_pastIntro => 'Stories que você publicou em um espaço compartilhado que está em pausa ou terminou. Ninguém pode vê-los agora. Eles ficam até você excluí-los; um espaço que terminou é excluído, com seus stories, 12 meses depois de ser encerrado.';

  @override
  String get stories_loadingYours => 'Carregando seus stories';

  @override
  String get stories_loadYoursFailed => 'Não foi possível carregar seus stories.';

  @override
  String get stories_tryAgain => 'Tentar de novo';

  @override
  String get stories_pastNothingLeft => 'Não sobrou nada aqui.';

  @override
  String get stories_pastScreenTitle => 'Stories de capítulos passados';

  @override
  String get stories_pastDeleteTitle => 'Excluir estes stories?';

  @override
  String stories_pastDeleteCanDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seus $count stories deste espaço serão excluídos para sempre.',
      one: 'Seu story deste espaço será excluído para sempre.',
    );
    return '$_temp0 Se você quiser uma cópia, baixe seus dados antes.';
  }

  @override
  String stories_pastDeleteNoDownload(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seus $count stories deste espaço serão excluídos para sempre.',
      one: 'Seu story deste espaço será excluído para sempre.',
    );
    return 'Estes não podem mais ser baixados. $_temp0';
  }

  @override
  String get stories_delete => 'Excluir';

  @override
  String get stories_pastDeleted => 'Excluídos.';

  @override
  String stories_pastNotAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'restam $count stories',
      one: 'resta 1 story',
    );
    return 'Nem tudo foi excluído: $_temp0. Tente de novo.';
  }

  @override
  String get stories_pastDeleteOneTitle => 'Excluir este story?';

  @override
  String get stories_pastDeleteOneBody => 'Ele será excluído para sempre.';

  @override
  String stories_pastRange(String first, String last) {
    return '$first a $last';
  }

  @override
  String get stories_pastDeleting => 'Excluindo…';

  @override
  String stories_pastDeleteAll(int count) {
    return 'Excluir todos os $count';
  }

  @override
  String get stories_pastDeletingSem => 'Excluindo seus stories';

  @override
  String stories_pastDeleteAllSem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'todos os $count stories',
      one: '1 story',
    );
    return 'Excluir $_temp0';
  }

  @override
  String get stories_hideThem => 'Ocultá-los';

  @override
  String get stories_seeThem => 'Vê-los';

  @override
  String get stories_couldntLoadThem => 'Não foi possível carregá-los.';

  @override
  String get stories_video => 'Vídeo';

  @override
  String get stories_photo => 'Foto';

  @override
  String get stories_deleting => 'Excluindo';

  @override
  String stories_pastDeleteItem(String kind, String date) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'video': 'Excluir o vídeo de $date',
        'other': 'Excluir a foto de $date',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_chapterPaused => 'Um espaço em pausa';

  @override
  String get stories_chapterClosed => 'Um espaço que foi encerrado';

  @override
  String stories_chapterEnded(String date) {
    return 'Um espaço que terminou em $date';
  }

  @override
  String stories_discardTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Descartar esta foto?',
        'other': 'Descartar este vídeo?',
      },
    );
    return '$_temp0';
  }

  @override
  String get stories_discardBody => 'Isto não foi compartilhado.';

  @override
  String get stories_keep => 'Manter';

  @override
  String get stories_discard => 'Descartar';

  @override
  String get stories_camSaveFailed => 'Não foi possível salvar isso. Tente de novo.';

  @override
  String get stories_replyStillHere => 'Esse story não está mais disponível. Sua resposta continua aqui.';

  @override
  String stories_progressOf(int current, int total) {
    return 'Story $current de $total';
  }

  @override
  String get stories_paused => 'Em pausa';

  @override
  String get stories_playing => 'Reproduzindo';

  @override
  String get stories_deleteStoryTitle => 'Excluir este story?';

  @override
  String get stories_deleteStoryBody => 'Isso o remove da sequência e do calendário de forma permanente. Não pode ser desfeito.';

  @override
  String get stories_cancel => 'Cancelar';

  @override
  String get stories_deleteFailed => 'Não foi possível excluir este story.';

  @override
  String get stories_removePlaceTitle => 'Remover do nosso mapa?';

  @override
  String get stories_removePlaceBody => 'O story continua. O lugar é removido para sempre.';

  @override
  String get stories_remove => 'Remover';

  @override
  String get stories_removePlaceFailed => 'Não foi possível remover o lugar. Tente de novo.';

  @override
  String get stories_replySent => 'Resposta enviada';

  @override
  String get stories_replyFailed => 'Não foi possível enviar sua resposta.';

  @override
  String get stories_you => 'Você';

  @override
  String get stories_partner => 'Parceiro';

  @override
  String get stories_removeFromMap => 'Remover do mapa';

  @override
  String get stories_deleteStory => 'Excluir este story';

  @override
  String get stories_closeStory => 'Fechar story';

  @override
  String get stories_replyHint => 'Responder ao story...';

  @override
  String get stories_sendReply => 'Enviar resposta';

  @override
  String get stories_viewer => 'Visualizador de stories';

  @override
  String get stories_viewerHintIos => 'Deslize para cima ou para a direita para o próximo story, e para baixo ou para a esquerda para o anterior. Para pausar ou reproduzir, use a ação Pausar story.';

  @override
  String get stories_viewerHintOther => 'Deslize para cima ou para a direita para o próximo story, e para baixo ou para a esquerda para o anterior. Toque duas vezes e segure para pausar ou reproduzir.';

  @override
  String get stories_playStory => 'Reproduzir story';

  @override
  String get stories_pauseStory => 'Pausar story';

  @override
  String get stories_loadStoryFailed => 'Não foi possível carregar este story.';

  @override
  String get stories_retry => 'Tentar de novo';

  @override
  String get stories_next => 'Próximo';

  @override
  String get stories_noneToShow => 'Nenhum story para mostrar.';

  @override
  String get stories_alreadyPosted => 'Ele já foi publicado. Você pode excluí-lo do seu story.';

  @override
  String get stories_mayHavePosted => 'Ele pode já ter sido publicado — confira seu story.';

  @override
  String get stories_discardStuckBody => 'Ele pode já ter sido publicado. Confira seu story primeiro. Se não foi, ele não poderá ser recuperado.';

  @override
  String get stories_cancelStoryTitle => 'Cancelar este story?';

  @override
  String get stories_cancelStoryBody => 'Ele ainda não foi publicado.';

  @override
  String get stories_keepPosting => 'Continuar publicando';

  @override
  String get stories_cancelStory => 'Cancelar story';

  @override
  String get stories_discardNotPosted => 'Ele não foi publicado e não poderá ser recuperado.';

  @override
  String get stories_discardOneTitle => 'Descartar este story?';

  @override
  String get stories_discardManyTitle => 'Descartar estes stories?';

  @override
  String get stories_discardManyBody => 'Eles não foram publicados e não poderão ser recuperados.';

  @override
  String get stories_justNow => 'Agora';

  @override
  String stories_minutesShort(int n) {
    return '$n min';
  }

  @override
  String stories_hoursShort(int n) {
    return '$n h';
  }

  @override
  String get stories_seen => 'Visto';

  @override
  String stories_seenBy(String name) {
    return 'Visto por $name';
  }

  @override
  String get stories_reviewPhoto => 'Sua foto, ainda não compartilhada';

  @override
  String get stories_reviewVideo => 'Seu vídeo, ainda não compartilhado';

  @override
  String get stories_retake => 'Refazer';

  @override
  String get stories_share => 'Compartilhar';

  @override
  String get stories_sharing => 'Compartilhando…';

  @override
  String stories_spokenPostedDateTime(String date, String time) {
    return 'publicado em $date às $time';
  }

  @override
  String stories_spokenPostedAt(String time) {
    return 'publicado às $time';
  }

  @override
  String get stories_spokenJustNow => 'agora há pouco';

  @override
  String stories_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count minutos',
      one: 'há 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String stories_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count horas',
      one: 'há 1 hora',
    );
    return '$_temp0';
  }

  @override
  String get stories_ok => 'OK';

  @override
  String get ai_ideas => 'Ideias';

  @override
  String get ai_nearby => 'Por perto';

  @override
  String get ai_justMe => 'Só eu';

  @override
  String get ai_bothOfUs => 'Nós dois';

  @override
  String get ai_start => 'Começar';

  @override
  String get ai_approveAndStart => 'Aprovar e começar';

  @override
  String get ai_reviewAgain => 'Revisar de novo';

  @override
  String get ai_checkAgain => 'Verificar de novo';

  @override
  String get ai_shareToChat => 'Compartilhar na conversa';

  @override
  String get ai_shareWithPartner => 'Compartilhar com seu parceiro';

  @override
  String get ai_discard => 'Descartar';

  @override
  String get ai_endSession => 'Encerrar sessão';

  @override
  String get ai_includeRecent => 'Incluir mensagens recentes';

  @override
  String get ai_shortened => 'Encurtado';

  @override
  String get ai_waitingPartnerApprove => 'Aguardando seu parceiro aprovar.';

  @override
  String get ai_contextChanged => 'O contexto mudou. Revise de novo antes de começar.';

  @override
  String get ai_emptyTranscript => 'Nada aqui ainda. Peça algo abaixo.';

  @override
  String get ai_sessionEnded => 'Esta sessão foi encerrada.';

  @override
  String get ai_sessionsUnavailable => 'As sessões não estão disponíveis agora.';

  @override
  String get ai_genericRedirect => 'Posso ajudar com ideias ou lugares por perto. Quer tentar uma dessas?';

  @override
  String get ai_supportResources => 'Recursos de apoio';

  @override
  String get ai_ok => 'OK';

  @override
  String get ai_whatKind => 'Que tipo?';

  @override
  String get ai_whoCanSee => 'Quem pode ver?';

  @override
  String get ai_reviewWhatAttuneSees => 'Revise o que o Attune vai ver';

  @override
  String get ai_onlyYouCanSee => 'Só você pode ver isto';

  @override
  String get ai_askForSomething => 'Peça algo';

  @override
  String get ai_draftExpired => 'Esta sugestão expirou — peça de novo';

  @override
  String get ai_nearbyDisclosure => 'O Attune usará sua localização aproximada para sugerir lugares por perto. Ela é usada apenas para este pedido e não é armazenada.';

  @override
  String get ai_allow => 'Permitir';

  @override
  String get ai_anythingSpecific => 'Algo específico? (opcional)';

  @override
  String get ai_ideasHint => 'ex.: algo tranquilo, em local fechado';

  @override
  String get ai_generate => 'Gerar';

  @override
  String get ai_privatePreview => 'Prévia privada — só você pode ver isto';

  @override
  String get ai_shareInChat => 'Compartilhar na conversa';

  @override
  String get ai_editAsMine => 'Editar como mensagem minha';

  @override
  String get ai_close => 'Fechar';

  @override
  String get ai_getIdeas => 'Receber ideias';

  @override
  String get ai_uncertaintyFraming => 'O Attune não pode saber o que seu parceiro quis dizer. Estas são leituras possíveis, não uma resposta.';

  @override
  String get ai_cannotReadMessage => 'O Attune não pode oferecer uma leitura desta mensagem.';

  @override
  String get ai_understandFooter => 'Estas são suposições feitas só a partir das palavras. Só a própria pessoa sabe o que quis dizer. Se isto envolve confiança, um olhar externo especializado ajuda mais do que uma leitura.';

  @override
  String get ai_possibleWaysToRead => 'Jeitos possíveis de ler isto';

  @override
  String get ai_readCleared => 'Esta leitura foi apagada quando você saiu do Attune, para mantê-la privada.';

  @override
  String get ai_readItAgain => 'Ler de novo';

  @override
  String get ai_possibleReadings => 'Leituras possíveis';

  @override
  String get ai_youCouldSay => 'Você poderia dizer';

  @override
  String get ai_safetyResources => 'Recursos de segurança';

  @override
  String get ai_trainedPerspective => 'Um olhar externo especializado';

  @override
  String get ai_shippedSafetyLine => 'Se algo não parecer seguro, estes contatos e recursos de planejamento podem ser úteis.';

  @override
  String get ai_boundaryLine => 'Um não é completo por si só. Se você quiser entender melhor, pergunte à pessoa quando os dois estiverem em um momento de calma.';

  @override
  String get ai_seeSupportOptions => 'Ver opções de suporte';

  @override
  String get ai_partnerStruggling => 'Quando seu parceiro está passando por dificuldades';

  @override
  String get ai_supporterDraft => '[DRAFT] Se a pessoa puder estar em perigo agora, ligue para o número de emergência local ou fique com ela e busque ajuda.';

  @override
  String get ai_writerDraft => '[DRAFT] Parece que você está passando por algo difícil. Você não precisa enfrentar isso por conta própria.';

  @override
  String get ai_askAttune => 'Pergunte ao Attune';

  @override
  String get ai_askLoadError => 'Não foi possível carregar o Pergunte ao Attune agora.';

  @override
  String get ai_bothMustAgree => 'Os dois parceiros precisam concordar antes que qualquer um possa usar o Pergunte ao Attune.';

  @override
  String get ai_reviewContinue => 'Revisar e continuar';

  @override
  String get ai_waitingPartnerConsent => 'Aguardando o consentimento do seu parceiro';

  @override
  String get ai_getIdeasSubtitle => 'Crie sugestões que você pode ver antes e escolher compartilhar.';

  @override
  String get ai_possibleWaysSubtitle => 'Privado para você. O Attune não pode saber o que seu parceiro quis dizer.';

  @override
  String get ai_ideasSubtitle => 'Pense em temas de encontro, atividades, presentes.';

  @override
  String get ai_nearbySubtitle => 'Encontre lugares reais ao redor de um local que você escolher.';

  @override
  String get ai_consentTitle => 'Assistência de IA';

  @override
  String get ai_consentLoadError => 'Não foi possível carregar as configurações da assistência de IA agora.';

  @override
  String get ai_consentRecordError => 'Não foi possível registrar seu consentimento. Tente de novo.';

  @override
  String get ai_consentWithdrawError => 'Não foi possível retirar o consentimento. Tente de novo.';

  @override
  String get ai_withdrawTitle => 'Retirar o consentimento para a assistência de IA?';

  @override
  String get ai_withdrawMessage => 'Nem você nem seu parceiro poderão usar o Pergunte ao Attune até que o consentimento seja dado de novo.';

  @override
  String get ai_withdraw => 'Retirar';

  @override
  String get ai_cancel => 'Cancelar';

  @override
  String get ai_consentDisclosure => 'O Pergunte ao Attune envia o texto da mensagem que você escolher, e a sua resposta, se você enviar uma, a um provedor de IA de terceiros, para que ele gere ideias ou uma leitura privada de uma mensagem. Esse texto nunca é usado para treinar os modelos do provedor e não é armazenado por ele além do necessário para devolver o resultado. Os dois parceiros deste relacionamento precisam concordar antes que qualquer um de vocês possa usar o Pergunte ao Attune em qualquer mensagem.';

  @override
  String ai_policyVersion(String version) {
    return 'Versão da política $version';
  }

  @override
  String get ai_decline => 'Recusar';

  @override
  String get ai_iUnderstand => 'Entendi';

  @override
  String get ai_youGrantedConsent => 'Você deu o seu consentimento.';

  @override
  String get ai_withdrawConsent => 'Retirar consentimento';

  @override
  String get ai_attuneSuggestion => 'Sugestão do Attune';

  @override
  String get ai_placesByMapbox => 'Lugares por Mapbox';

  @override
  String get ai_addedToPlanning => 'Adicionado ao Planejamento';

  @override
  String get ai_addEventToPlanning => 'Adicionar evento ao Planejamento';

  @override
  String get ai_addTaskToPlanning => 'Adicionar tarefa ao Planejamento';

  @override
  String get ai_errApprovalRequired => 'Aprove o contexto antes de pedir algo.';

  @override
  String get ai_errBusy => 'Já estou trabalhando nisso — aguarde.';

  @override
  String get ai_errRequestConflict => 'Esse pedido já foi enviado com detalhes diferentes.';

  @override
  String get ai_errLimitReached => 'Você atingiu o limite por enquanto — tente de novo mais tarde.';

  @override
  String ai_errTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Tente de novo em $seconds segundos.',
      one: 'Tente de novo em 1 segundo.',
    );
    return '$_temp0';
  }

  @override
  String get ai_errTryAgainLater => 'Tente de novo mais tarde.';

  @override
  String get ai_errConsentWaiting => 'Aguardando o consentimento do seu parceiro.';

  @override
  String get ai_errSessionGone => 'Esta sessão não está mais disponível.';

  @override
  String get ai_errContextTooLarge => 'Há contexto demais — desative as mensagens recentes e tente de novo.';

  @override
  String get ai_errOverloaded => 'O Attune está ocupado — tente de novo em instantes.';

  @override
  String get ai_errLocationNeeded => 'A localização é necessária para lugares por perto.';

  @override
  String get ai_errLocationStale => 'Essa leitura de localização está desatualizada — tente de novo.';

  @override
  String get ai_errRequestFailed => 'Isso não foi concluído — tente de novo.';

  @override
  String get ai_errProviderUnreachable => 'O Attune não conseguiu acessar o provedor — tente de novo.';

  @override
  String get ai_errResultGone => 'Esse resultado não está mais disponível.';

  @override
  String get ai_errInvalid => 'Algo neste pedido era inválido.';

  @override
  String get ai_errGeneric => 'Algo deu errado — tente de novo.';

  @override
  String get ai_errLocationRequired => 'A localização é necessária para sugestões de lugares por perto.';

  @override
  String get ai_errNothingNearby => 'Não foi possível encontrar nada por perto — tente de novo.';

  @override
  String get ai_errMessageGone => 'Esta mensagem não está mais disponível.';

  @override
  String get ai_errCannotHelp => 'O Attune não pode ajudar com esse pedido.';

  @override
  String get ai_errSignIn => 'Entre na conta e tente de novo.';

  @override
  String get ai_errResultGoneTryAgain => 'Este resultado não está mais disponível — tente de novo.';

  @override
  String ai_instructionTooLong(int max) {
    return 'Use menos de $max caracteres';
  }
}
