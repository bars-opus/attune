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
  String get planning_errClosed => 'O planejamento está fechado para este relacionamento.';

  @override
  String get planning_errSignInAgain => 'Entre de novo para continuar planejando.';

  @override
  String get planning_errRemovedByPartner => 'Isso foi removido pelo seu parceiro.';

  @override
  String get planning_errPartnerChangedThis => 'Seu parceiro acabou de alterar isto.';

  @override
  String get planning_errLimitBlocksPerEntry => 'Esta página está cheia. Remova um bloco para adicionar outro.';

  @override
  String get planning_errLimitItemsPerBlock => 'Esta lista está cheia. Comece uma nova lista para adicionar mais.';

  @override
  String get planning_errLimitCategories => 'Você já tem o máximo de categorias permitido. Oculte ou exclua uma primeiro.';

  @override
  String get planning_errLimitTextTooLong => 'Esse texto é longo demais. Divida em dois blocos.';

  @override
  String get planning_errLimitPinned => 'Você pode fixar até 20 planos aqui. Desafixe um para fixar este.';

  @override
  String get planning_errLimitTableRows => 'Esta tabela está cheia (500 linhas). Comece uma nova tabela para adicionar mais.';

  @override
  String get planning_errLimitContributions => 'Esta meta está cheia (5.000 lançamentos). Comece uma nova para continuar.';

  @override
  String get planning_errHabitDayTaken => 'Esse dia já foi contado.';

  @override
  String get planning_errPickDuplicate => 'Isso já está na lista.';

  @override
  String get planning_errGoalBelowZero => 'Isso deixaria esta meta abaixo de zero. Desfaça primeiro uma linha \"Deduzido\".';

  @override
  String get planning_errLimitPhotos => 'Um bloco de fotos comporta 10 fotos. Adicione outro bloco de fotos.';

  @override
  String get planning_errLimitGeneric => 'Isso passou do limite. Deixe mais curto e tente de novo.';

  @override
  String get planning_errInvalidTitle => 'Dê um título (até 120 caracteres).';

  @override
  String get planning_errInvalidName => 'Dê um nome (até 40 caracteres).';

  @override
  String get planning_errInvalidText => 'Escreva algo (até 500 caracteres).';

  @override
  String get planning_errInvalidAttribute => 'Alguma formatação não é aceita. Remova e salve de novo.';

  @override
  String get planning_errInvalidUrl => 'Digite um endereço da web começando com http:// ou https://.';

  @override
  String get planning_errInvalidAmount => 'Digite para que foi e um valor, como 12,50.';

  @override
  String get planning_errInvalidSplitShare => 'A parte da outra pessoa não pode ser maior que o valor.';

  @override
  String get planning_errInvalidSplitPct => 'Digite uma porcentagem de 0 a 100';

  @override
  String get planning_errInvalidRepeat => 'Uma conta só pode se repetir todo mês.';

  @override
  String get planning_errInvalidLabel => 'Dê um nome (até 120 caracteres).';

  @override
  String get planning_errInvalidCurrency => 'Escolha uma moeda.';

  @override
  String get planning_errInvalidColumns => 'Dê um nome a cada coluna (até 40 caracteres).';

  @override
  String get planning_errInvalidPhoto => 'Não foi possível adicionar essa foto. Tente outra.';

  @override
  String get planning_errInvalidGeneric => 'Não foi possível salvar. Confira e tente de novo.';

  @override
  String get planning_errNetworkError => 'Não foi possível acessar o Attune. Confira sua conexão e tente de novo.';

  @override
  String get planning_errPlusRequired => 'Isto faz parte do Plus.';

  @override
  String get planning_homeSearchTooltip => 'Buscar planos';

  @override
  String get planning_homeAboutTooltip => 'Sobre o diário do casal';

  @override
  String get planning_homeTabPlanning => 'Planejamento';

  @override
  String get planning_homeTabCalendar => 'Calendário';

  @override
  String get planning_homeLoadingCategories => 'Carregando categorias';

  @override
  String planning_homeHiddenCount(int count) {
    return 'Ocultas ($count)';
  }

  @override
  String get planning_homeNewCategory => 'Nova categoria';

  @override
  String get planning_homeSharedTitle => 'Compartilhado por vocês dois';

  @override
  String get planning_homeSharedBody => 'Tudo aqui é compartilhado: qualquer um de vocês pode adicionar, editar ou excluir qualquer plano, e os dois veem todas as mudanças. Para pensamentos só seus, use seu Diário de reflexão: só você pode vê-lo.';

  @override
  String get planning_homeDoneTitle => 'Terminou um plano?';

  @override
  String get planning_homeDoneBody => 'Marque como concluído ou escolha \"Guardar com cuidado\" no menu dele para arquivá-lo em silêncio: ninguém é avisado, os lembretes dele param e Reabrir o traz de volta.';

  @override
  String get planning_homeStartFromIdea => 'Comece de uma ideia';

  @override
  String get planning_homeSuggestedForYou => 'Sugeridas para vocês';

  @override
  String get planning_homeMoreIdeas => 'Mais ideias';

  @override
  String get planning_homeBlankCategory => 'Categoria em branco';

  @override
  String get planning_homeBlankCategoryHint => 'Dê um nome e monte o modelo você mesmo';

  @override
  String get planning_homeLoadingIdeas => 'Carregando ideias';

  @override
  String get planning_homeIdeasError => 'Não foi possível carregar as ideias. Você ainda pode começar uma categoria em branco.';

  @override
  String get planning_homeOpeningMap => 'Abrindo o mapa…';

  @override
  String get planning_newPlanDatesHelp => 'Suas datas';

  @override
  String get planning_newPlanWhereTitle => 'Para onde vocês vão?';

  @override
  String get planning_newPlanWhenTitle => 'Qual é o dia?';

  @override
  String get planning_newPlanCreate => 'Criar';

  @override
  String get planning_newPlanNext => 'Avançar';

  @override
  String get planning_newPlanTitleLabel => 'Título';

  @override
  String get planning_newPlanTitleError => 'Dê um título';

  @override
  String get planning_newPlanUseTemplate => 'Usar modelo';

  @override
  String get planning_newPlanUseTemplatePlus => 'Usar modelo, recurso do Plus';

  @override
  String get planning_newPlanStartBlank => 'Começar do zero';

  @override
  String planning_newPlanIdeaPicked(String idea) {
    return 'Vamos adicionar ao plano do que se trata $idea e coisas para experimentar.';
  }

  @override
  String get planning_newPlanBrowseIdeas => 'Precisa de uma ideia? Veja as ideias';

  @override
  String get planning_newPlanDatesKnown => 'Eu sei';

  @override
  String get planning_newPlanPickDates => 'Escolher as datas';

  @override
  String get planning_newPlanDatesLater => 'Ainda não';

  @override
  String get planning_newPlanDatesLaterSubtitle => 'Escolham juntos no plano';

  @override
  String get planning_newPlanPickDate => 'Escolher a data';

  @override
  String get planning_newPlanBudget => 'Orçamento';

  @override
  String get planning_newPlanDetailMoney => 'Para quanto você está economizando?';

  @override
  String get planning_newPlanDetailCount => 'Que número você quer alcançar?';

  @override
  String get planning_newPlanDetailChecklist => 'Para quando você quer isso pronto?';

  @override
  String get planning_newPlanDetailHabit => 'Quantas vezes por semana?';

  @override
  String get planning_newPlanTarget => 'Alvo';

  @override
  String get planning_newPlanTargetNumber => 'Número alvo';

  @override
  String get planning_newPlanSavedSoFar => 'Guardado até agora';

  @override
  String get planning_newPlanDoneSoFar => 'Feito até agora';

  @override
  String get planning_newPlanDestination => 'Destino';

  @override
  String get planning_newPlanSearchPlace => 'Buscar um lugar';

  @override
  String get planning_newPlanTheDay => 'O dia';

  @override
  String get planning_newPlanWhenLater => 'Não tem certeza ainda? Crie agora e adicione o dia depois.';

  @override
  String get planning_newPlanTargetDate => 'Data alvo';

  @override
  String get planning_newPlanChooseOne => 'Escolha uma opção ou toque em Pular';

  @override
  String get planning_newPlanSkip => 'Pular';

  @override
  String planning_newPlanRange(String start, String end) {
    return '$start a $end';
  }

  @override
  String get planning_newPlanSelected => 'Selecionado';

  @override
  String planning_newPlanTimesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vezes por semana',
      one: 'Uma vez por semana',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToday => 'Hoje';

  @override
  String get planning_countdownTomorrow => 'Amanhã';

  @override
  String get planning_countdownYesterday => 'Ontem';

  @override
  String planning_countdownDaysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count dias',
      one: 'há $count dia',
    );
    return '$_temp0';
  }

  @override
  String planning_countdownDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faltam $count dias',
      one: 'falta $count dia',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownChooseTitle => 'Contar até';

  @override
  String get planning_countdownDateFallback => 'Data';

  @override
  String get planning_countdownSingleDate => 'Uma única data';

  @override
  String get planning_countdownDateRange => 'Uma data de início e uma de fim';

  @override
  String get planning_countdownRemoveDate => 'Remover a data';

  @override
  String get planning_countdownPartnerChangedCountdown => 'Seu parceiro acabou de alterar a contagem regressiva. Mostrando a versão do seu parceiro.';

  @override
  String get planning_countdownPartnerChangedDate => 'Seu parceiro acabou de alterar esta data. Mostrando a versão do seu parceiro.';

  @override
  String get planning_countdownDefaultTitle => 'Contagem regressiva';

  @override
  String planning_countdownSemantics(String title, String chip, String line, String days) {
    return 'Contagem regressiva, $title. $chip, $line. $days';
  }

  @override
  String planning_countdownDaysGone(int gone, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total dias',
      one: '$total dia',
    );
    return '$gone de $_temp0 já passaram.';
  }

  @override
  String planning_countdownDaysTogether(int day, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total dias',
      one: '$total dia',
    );
    return '$day de $_temp0 juntos.';
  }

  @override
  String get planning_countdownTogetherNow => 'Juntos agora';

  @override
  String planning_countdownDayOf(int day, int total) {
    return 'Dia $day de $total';
  }

  @override
  String get planning_countdownAllDaysGone => 'Todos os dias dela já passaram.';

  @override
  String get planning_countdownNoDateYet => 'Sem data ainda';

  @override
  String get planning_countdownPickDate => 'Escolher uma data';

  @override
  String planning_countdownNoDateSemantics(String title) {
    return 'Contagem regressiva, $title. Sem data ainda. Escolha uma data.';
  }

  @override
  String planning_countdownCountsTo(String title) {
    return 'Conta até: $title';
  }

  @override
  String get planning_countdownAddDateHintPoll => 'Fixe uma data na enquete e a contagem regressiva começa.';

  @override
  String get planning_countdownAddDateHint => 'Adicione uma data a este plano e a contagem regressiva começa.';

  @override
  String planning_countdownDayUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias',
      one: 'dia',
    );
    return '$_temp0';
  }

  @override
  String get planning_countdownToGoCaption => 'faltando';

  @override
  String get planning_countdownAgoCaption => 'atrás';

  @override
  String planning_countdownSaid(String headline, String line) {
    return 'Contagem regressiva. $headline. $line';
  }

  @override
  String get planning_countdownThePoll => 'a enquete';

  @override
  String planning_countdownReadyWorks(String range, String couple) {
    return '$range funciona para $couple';
  }

  @override
  String get planning_countdownLockStarts => 'Confirme e a contagem regressiva começa.';

  @override
  String get planning_countdownPickYourDates => 'Escolham suas datas';

  @override
  String planning_countdownSuggestDates(String poll) {
    return 'Sugira algumas datas em $poll e a contagem regressiva começa.';
  }

  @override
  String planning_countdownMarkDates(String poll) {
    return 'Marque em $poll as datas que funcionam para você.';
  }

  @override
  String planning_countdownGoTo(String poll) {
    return 'Ir para $poll';
  }

  @override
  String planning_countdownTogetherSemantics(int day, int total) {
    return 'Contagem regressiva. Juntos agora. Dia $day de $total';
  }

  @override
  String get planning_countdownLockIt => 'Confirmar';

  @override
  String get planning_dateIdea_beach_day_title => 'Dia de praia';

  @override
  String get planning_dateIdea_beach_day_about => 'Um dia inteiro à beira da água, sem ter para onde correr. O ar salgado e a areia desaceleram vocês dois.';

  @override
  String get planning_dateIdea_beach_day_activity1 => 'Levar um piquenique e uma caixa de som';

  @override
  String get planning_dateIdea_beach_day_activity2 => 'Fazer um castelo de areia e julgar o do outro';

  @override
  String get planning_dateIdea_beach_day_activity3 => 'Nadar e depois tirar um cochilo debaixo de um guarda-sol';

  @override
  String get planning_dateIdea_beach_day_activity4 => 'Ficar para o pôr do sol';

  @override
  String get planning_dateIdea_hiking_title => 'Trilha';

  @override
  String get planning_dateIdea_hiking_about => 'Escolham uma trilha e caminhem lado a lado. Tempo a pé dá espaço para conversar de verdade.';

  @override
  String get planning_dateIdea_hiking_activity1 => 'Escolher uma trilha que sirva para os dois';

  @override
  String get planning_dateIdea_hiking_activity2 => 'Levar água e lanches para dividir';

  @override
  String get planning_dateIdea_hiking_activity3 => 'Parar no melhor mirante para tirar fotos';

  @override
  String get planning_dateIdea_hiking_activity4 => 'Trocar histórias na volta';

  @override
  String get planning_dateIdea_zoo_title => 'Zoológico';

  @override
  String get planning_dateIdea_zoo_about => 'Passeiem entre os animais como crianças de novo. É fácil rir juntos quando um macaco rouba a cena.';

  @override
  String get planning_dateIdea_zoo_activity1 => 'Cada um escolhe seu animal favorito';

  @override
  String get planning_dateIdea_zoo_activity2 => 'Adivinhar o que cada animal está pensando';

  @override
  String get planning_dateIdea_zoo_activity3 => 'Dividir um lanche perto do lago';

  @override
  String get planning_dateIdea_zoo_activity4 => 'Tirar uma foto boba na lojinha';

  @override
  String get planning_dateIdea_picnic_in_the_park_title => 'Piquenique no parque';

  @override
  String get planning_dateIdea_picnic_in_the_park_about => 'Estendam uma toalha debaixo de uma árvore e comam sem pressa. Comida simples ao ar livre parece uma pequena viagem.';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity1 => 'Levar comidas que os dois amam';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity2 => 'Levar uma manta e uma bola';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity3 => 'Guardar os celulares por uma hora';

  @override
  String get planning_dateIdea_picnic_in_the_park_activity4 => 'Deitar e procurar formas nas nuvens';

  @override
  String get planning_dateIdea_sunset_walk_title => 'Caminhada ao pôr do sol';

  @override
  String get planning_dateIdea_sunset_walk_about => 'Caminhem enquanto o dia esfria e o céu muda de cor. É uma forma tranquila de terminar o dia juntos.';

  @override
  String get planning_dateIdea_sunset_walk_activity1 => 'Escolher um trajeto com uma boa vista';

  @override
  String get planning_dateIdea_sunset_walk_activity2 => 'Andar devagar de mãos dadas';

  @override
  String get planning_dateIdea_sunset_walk_activity3 => 'Contar um ao outro a melhor parte do seu dia';

  @override
  String get planning_dateIdea_sunset_walk_activity4 => 'Tirar uma foto do céu';

  @override
  String get planning_dateIdea_stargazing_title => 'Observação de estrelas';

  @override
  String get planning_dateIdea_stargazing_about => 'Encontrem um lugar escuro e olhem para cima juntos. Sentir-se pequeno sob o céu aprofunda a conversa.';

  @override
  String get planning_dateIdea_stargazing_activity1 => 'Levar uma esteira e uma manta leve';

  @override
  String get planning_dateIdea_stargazing_activity2 => 'Achar a estrela mais brilhante e dar um nome a ela';

  @override
  String get planning_dateIdea_stargazing_activity3 => 'Cada um faz um desejo';

  @override
  String get planning_dateIdea_stargazing_activity4 => 'Ficar até ver uma estrela cadente';

  @override
  String get planning_dateIdea_fishing_title => 'Pescaria';

  @override
  String get planning_dateIdea_fishing_about => 'Sentem à beira da água com a linha lançada e sem pressa. A espera tranquila ajuda numa conversa leve.';

  @override
  String get planning_dateIdea_fishing_activity1 => 'Escolher um lugar calmo à beira de um rio ou lago';

  @override
  String get planning_dateIdea_fishing_activity2 => 'Levar lanches e bebidas geladas';

  @override
  String get planning_dateIdea_fishing_activity3 => 'Ver quem pega o primeiro peixe';

  @override
  String get planning_dateIdea_fishing_activity4 => 'Cozinhar o que pescarem, se der';

  @override
  String get planning_dateIdea_botanical_garden_title => 'Jardim botânico';

  @override
  String get planning_dateIdea_botanical_garden_about => 'Passeiem por caminhos de flores e árvores incomuns. É calmo, bonito e leve para o orçamento.';

  @override
  String get planning_dateIdea_botanical_garden_activity1 => 'Achar a planta mais estranha possível';

  @override
  String get planning_dateIdea_botanical_garden_activity2 => 'Sentar num banco e observar as pessoas';

  @override
  String get planning_dateIdea_botanical_garden_activity3 => 'Tirar fotos um do outro entre as flores';

  @override
  String get planning_dateIdea_botanical_garden_activity4 => 'Escolher uma planta para cultivar em casa';

  @override
  String get planning_dateIdea_bike_ride_title => 'Passeio de bicicleta';

  @override
  String get planning_dateIdea_bike_ride_about => 'Pedalem até um lugar onde nunca estiveram. Seguir lado a lado mantém os dois no mesmo ritmo.';

  @override
  String get planning_dateIdea_bike_ride_activity1 => 'Planejar um circuito com parada para beber algo';

  @override
  String get planning_dateIdea_bike_ride_activity2 => 'Apostar corrida até a próxima esquina';

  @override
  String get planning_dateIdea_bike_ride_activity3 => 'Pedalar devagar e conversar';

  @override
  String get planning_dateIdea_bike_ride_activity4 => 'Parar num mirante para descansar';

  @override
  String get planning_dateIdea_sunrise_watch_title => 'Ver o nascer do sol';

  @override
  String get planning_dateIdea_sunrise_watch_about => 'Acordem cedo e vejam o dia começar juntos. Um início tranquilo assim fica na memória.';

  @override
  String get planning_dateIdea_sunrise_watch_activity1 => 'Escolher um lugar com horizonte aberto';

  @override
  String get planning_dateIdea_sunrise_watch_activity2 => 'Levar uma bebida quente e uma manta';

  @override
  String get planning_dateIdea_sunrise_watch_activity3 => 'Dizer o que esperam do dia';

  @override
  String get planning_dateIdea_sunrise_watch_activity4 => 'Tomar café da manhã depois';

  @override
  String get planning_dateIdea_bird_watching_title => 'Observação de aves';

  @override
  String get planning_dateIdea_bird_watching_about => 'Desacelerem e procurem aves num parque ou jardim. Notar pequenas coisas juntos é um jeito calmo de se conectar.';

  @override
  String get planning_dateIdea_bird_watching_activity1 => 'Levar um caderno para anotar o que virem';

  @override
  String get planning_dateIdea_bird_watching_activity2 => 'Dar um nome engraçado a cada ave';

  @override
  String get planning_dateIdea_bird_watching_activity3 => 'Ficar quietos e ouvir os cantos';

  @override
  String get planning_dateIdea_bird_watching_activity4 => 'Disputar quem vê a ave mais rara';

  @override
  String get planning_dateIdea_plant_something_together_title => 'Plantar algo juntos';

  @override
  String get planning_dateIdea_plant_something_together_about => 'Plantem uma semente, uma árvore ou um vaso de ervas para cuidarem juntos. Ver crescer dá a vocês um projeto em comum.';

  @override
  String get planning_dateIdea_plant_something_together_activity1 => 'Escolher uma planta que os dois curtam';

  @override
  String get planning_dateIdea_plant_something_together_activity2 => 'Cavar e plantar no vaso juntos';

  @override
  String get planning_dateIdea_plant_something_together_activity3 => 'Escolher um nome para ela';

  @override
  String get planning_dateIdea_plant_something_together_activity4 => 'Marcar um dia por semana para regar';

  @override
  String get planning_dateIdea_lakeside_stroll_title => 'Passeio à beira do lago';

  @override
  String get planning_dateIdea_lakeside_stroll_about => 'Sigam a margem de um lago, rio ou lagoa num ritmo tranquilo. A água ajuda as pessoas a relaxar.';

  @override
  String get planning_dateIdea_lakeside_stroll_activity1 => 'Dar a volta completa';

  @override
  String get planning_dateIdea_lakeside_stroll_activity2 => 'Fazer pedras quicarem na água';

  @override
  String get planning_dateIdea_lakeside_stroll_activity3 => 'Achar um banco para sentar';

  @override
  String get planning_dateIdea_lakeside_stroll_activity4 => 'Dividir uma bebida gelada no fim';

  @override
  String get planning_dateIdea_bowling_title => 'Boliche';

  @override
  String get planning_dateIdea_bowling_about => 'Algumas rodadas de competição amigável e muitas risadas. Ninguém é bom nisso, e é isso que torna divertido.';

  @override
  String get planning_dateIdea_bowling_activity1 => 'Inventar nomes bobos para os times';

  @override
  String get planning_dateIdea_bowling_activity2 => 'Apostar um pequeno prêmio no vencedor';

  @override
  String get planning_dateIdea_bowling_activity3 => 'Cada um tenta uma jogada de efeito';

  @override
  String get planning_dateIdea_bowling_activity4 => 'Comemorar cada strike com uma dança';

  @override
  String get planning_dateIdea_ice_skating_title => 'Patinação no gelo';

  @override
  String get planning_dateIdea_ice_skating_about => 'Segurem firme, balancem e riam enquanto deslizam pela pista. Ajudar um ao outro a ficar de pé constrói confiança.';

  @override
  String get planning_dateIdea_ice_skating_activity1 => 'Ficar de mãos dadas na primeira volta';

  @override
  String get planning_dateIdea_ice_skating_activity2 => 'Cada um corre uma volta';

  @override
  String get planning_dateIdea_ice_skating_activity3 => 'Fazer uma pausa com uma bebida quente';

  @override
  String get planning_dateIdea_ice_skating_activity4 => 'Tentar patinar de costas';

  @override
  String get planning_dateIdea_dance_class_title => 'Aula de dança';

  @override
  String get planning_dateIdea_dance_class_about => 'Aprendam alguns passos juntos com quem sabe ensinar. Mover-se no mesmo ritmo é um jeito lindo de se conectar.';

  @override
  String get planning_dateIdea_dance_class_activity1 => 'Se inscrever numa aula para iniciantes';

  @override
  String get planning_dateIdea_dance_class_activity2 => 'Rir dos próprios erros';

  @override
  String get planning_dateIdea_dance_class_activity3 => 'Praticar os passos em casa';

  @override
  String get planning_dateIdea_dance_class_activity4 => 'Escolher uma música para dançar';

  @override
  String get planning_dateIdea_swim_together_title => 'Nadar juntos';

  @override
  String get planning_dateIdea_swim_together_about => 'Passem uma tarde na piscina, no mar ou num rio. É um jeito fresco e fácil de brincar e se exercitar.';

  @override
  String get planning_dateIdea_swim_together_activity1 => 'Apostar corrida por uma piscina';

  @override
  String get planning_dateIdea_swim_together_activity2 => 'Brincar de jogar água';

  @override
  String get planning_dateIdea_swim_together_activity3 => 'Boiar e conversar';

  @override
  String get planning_dateIdea_swim_together_activity4 => 'Se secar com um lanche gelado';

  @override
  String get planning_dateIdea_badminton_or_tennis_title => 'Badminton ou tênis';

  @override
  String get planning_dateIdea_badminton_or_tennis_about => 'Rebatam a bola de lá para cá e mantenham uma pontuação amigável. Um pouco de rivalidade deixa tudo animado.';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity1 => 'Manter a bola em jogo pelo máximo de tempo';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity2 => 'Jogar até quem chegar primeiro a dez pontos';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity3 => 'Trocar de lado para equilibrar';

  @override
  String get planning_dateIdea_badminton_or_tennis_activity4 => 'Quem perder paga as bebidas geladas';

  @override
  String get planning_dateIdea_morning_run_title => 'Corrida matinal';

  @override
  String get planning_dateIdea_morning_run_about => 'Corram ou façam um trote no mesmo ritmo leve antes de o dia começar. Vocês terminam se sentindo bem e por terem feito isso juntos.';

  @override
  String get planning_dateIdea_morning_run_activity1 => 'Escolher um percurso plano e simples';

  @override
  String get planning_dateIdea_morning_run_activity2 => 'Definir um ritmo que os dois curtam';

  @override
  String get planning_dateIdea_morning_run_activity3 => 'Caminhar para desacelerar';

  @override
  String get planning_dateIdea_morning_run_activity4 => 'Se alongar e tomar café da manhã depois';

  @override
  String get planning_dateIdea_yoga_together_title => 'Ioga juntos';

  @override
  String get planning_dateIdea_yoga_together_about => 'Sigam uma sequência suave de ioga lado a lado. Ela alonga o corpo e desacelera a mente.';

  @override
  String get planning_dateIdea_yoga_together_activity1 => 'Estender dois tapetes ou toalhas';

  @override
  String get planning_dateIdea_yoga_together_activity2 => 'Seguir um vídeo para iniciantes';

  @override
  String get planning_dateIdea_yoga_together_activity3 => 'Tentar uma postura a dois';

  @override
  String get planning_dateIdea_yoga_together_activity4 => 'Terminar com alguns minutos em silêncio';

  @override
  String get planning_dateIdea_mini_golf_title => 'Minigolfe';

  @override
  String get planning_dateIdea_mini_golf_about => 'Taquem a bola por obstáculos bobos e marquem os pontos. É barato, divertido e fácil para qualquer pessoa.';

  @override
  String get planning_dateIdea_mini_golf_activity1 => 'Dar nomes às bolinhas';

  @override
  String get planning_dateIdea_mini_golf_activity2 => 'Dar um handicap um ao outro';

  @override
  String get planning_dateIdea_mini_golf_activity3 => 'Fazer uma jogada de efeito no último buraco';

  @override
  String get planning_dateIdea_mini_golf_activity4 => 'Quem ganhar escolhe a sobremesa';

  @override
  String get planning_dateIdea_rock_climbing_title => 'Escalada';

  @override
  String get planning_dateIdea_rock_climbing_about => 'Experimentem uma parede de escalada coberta e torçam um pelo outro. Confiar um no outro na corda aproxima vocês.';

  @override
  String get planning_dateIdea_rock_climbing_activity1 => 'Reservar uma sessão para iniciantes';

  @override
  String get planning_dateIdea_rock_climbing_activity2 => 'Cada um escolhe uma via';

  @override
  String get planning_dateIdea_rock_climbing_activity3 => 'Torcer lá de baixo';

  @override
  String get planning_dateIdea_rock_climbing_activity4 => 'Dividir um lanche quando terminarem';

  @override
  String get planning_dateIdea_football_kickabout_title => 'Pelada de futebol';

  @override
  String get planning_dateIdea_football_kickabout_about => 'Chutem uma bola num campo aberto ou na rua. Brincadeira simples, com espaço para uma competição amigável.';

  @override
  String get planning_dateIdea_football_kickabout_activity1 => 'Bater pênaltis um contra o outro';

  @override
  String get planning_dateIdea_football_kickabout_activity2 => 'Jogar passe de dois toques';

  @override
  String get planning_dateIdea_football_kickabout_activity3 => 'Montar o gol com chinelos';

  @override
  String get planning_dateIdea_football_kickabout_activity4 => 'Apertar as mãos e chamar de empate';

  @override
  String get planning_dateIdea_roller_skating_title => 'Patinação sobre rodas';

  @override
  String get planning_dateIdea_roller_skating_about => 'Calcem os patins e deslizem numa pista ou num caminho liso. É divertido e um pouco nostálgico.';

  @override
  String get planning_dateIdea_roller_skating_activity1 => 'Ficar de mãos dadas na primeira volta';

  @override
  String get planning_dateIdea_roller_skating_activity2 => 'Escolher uma playlist retrô';

  @override
  String get planning_dateIdea_roller_skating_activity3 => 'Tentar um giro';

  @override
  String get planning_dateIdea_roller_skating_activity4 => 'Se premiar com um lanche';

  @override
  String get planning_dateIdea_couples_workout_title => 'Treino de casal';

  @override
  String get planning_dateIdea_couples_workout_about => 'Façam um treino curto em casa e incentivem um ao outro. Suar lado a lado é um tipo silencioso de trabalho em equipe.';

  @override
  String get planning_dateIdea_couples_workout_activity1 => 'Escolher cinco exercícios simples';

  @override
  String get planning_dateIdea_couples_workout_activity2 => 'Contar as repetições um do outro';

  @override
  String get planning_dateIdea_couples_workout_activity3 => 'Fazer um desafio de prancha';

  @override
  String get planning_dateIdea_couples_workout_activity4 => 'Desacelerar com água e um alongamento';

  @override
  String get planning_dateIdea_walk_and_talk_title => 'Caminhar e conversar';

  @override
  String get planning_dateIdea_walk_and_talk_about => 'Façam uma caminhada longa e animada, sem destino. Andar facilita a conversa, principalmente sobre coisas importantes.';

  @override
  String get planning_dateIdea_walk_and_talk_activity1 => 'Escolher um bairro que vocês não conhecem';

  @override
  String get planning_dateIdea_walk_and_talk_activity2 => 'Deixar os celulares no bolso';

  @override
  String get planning_dateIdea_walk_and_talk_activity3 => 'Fazer um ao outro uma pergunta importante';

  @override
  String get planning_dateIdea_walk_and_talk_activity4 => 'Terminar num lugar para um lanche';

  @override
  String get planning_dateIdea_video_games_title => 'Videogames';

  @override
  String get planning_dateIdea_video_games_about => 'Escolham um jogo para jogar juntos, em equipe ou como rivais. Ganhar e perder juntos rende boas histórias.';

  @override
  String get planning_dateIdea_video_games_activity1 => 'Escolher um jogo cooperativo';

  @override
  String get planning_dateIdea_video_games_activity2 => 'Fazer uma revanche rápida';

  @override
  String get planning_dateIdea_video_games_activity3 => 'Deixar quem perdeu escolher os lanches';

  @override
  String get planning_dateIdea_video_games_activity4 => 'Ensinar um jogo novo um ao outro';

  @override
  String get planning_dateIdea_puzzle_games_title => 'Jogos de quebra-cabeça';

  @override
  String get planning_dateIdea_puzzle_games_about => 'Resolvam charadas, desafios mentais ou quebra-cabeças de lógica lado a lado. Resolver problemas juntos é gostoso.';

  @override
  String get planning_dateIdea_puzzle_games_activity1 => 'Escolher um livro ou app de quebra-cabeças';

  @override
  String get planning_dateIdea_puzzle_games_activity2 => 'Disputar para resolver um cada';

  @override
  String get planning_dateIdea_puzzle_games_activity3 => 'Inventar charadas um para o outro';

  @override
  String get planning_dateIdea_puzzle_games_activity4 => 'Comemorar cada difícil que resolverem';

  @override
  String get planning_dateIdea_game_night_title => 'Noite de jogos';

  @override
  String get planning_dateIdea_game_night_about => 'Limpem a mesa e joguem seus jogos favoritos. É fácil, barato e sempre rende risadas.';

  @override
  String get planning_dateIdea_game_night_activity1 => 'Escolher três jogos para alternar';

  @override
  String get planning_dateIdea_game_night_activity2 => 'Manter a pontuação somada';

  @override
  String get planning_dateIdea_game_night_activity3 => 'Definir um prêmio bobo';

  @override
  String get planning_dateIdea_game_night_activity4 => 'Fazer lanches para dividir';

  @override
  String get planning_dateIdea_card_tournament_title => 'Torneio de cartas';

  @override
  String get planning_dateIdea_card_tournament_about => 'Joguem alguns jogos de cartas e mantenham um placar entre eles. Apostas pequenas deixam tudo mais emocionante.';

  @override
  String get planning_dateIdea_card_tournament_activity1 => 'Jogar três jogos de cartas diferentes';

  @override
  String get planning_dateIdea_card_tournament_activity2 => 'Manter um placar no papel';

  @override
  String get planning_dateIdea_card_tournament_activity3 => 'Definir um prêmio para quem vencer';

  @override
  String get planning_dateIdea_card_tournament_activity4 => 'Ensinar um jogo um ao outro';

  @override
  String get planning_dateIdea_trivia_night_title => 'Noite de perguntas e respostas';

  @override
  String get planning_dateIdea_trivia_night_about => 'Façam quiz um para o outro sobre assuntos que vocês conhecem e outros que não. Vocês descobrem o que o outro sabe.';

  @override
  String get planning_dateIdea_trivia_night_activity1 => 'Escrever dez perguntas cada';

  @override
  String get planning_dateIdea_trivia_night_activity2 => 'Criar uma categoria para o outro';

  @override
  String get planning_dateIdea_trivia_night_activity3 => 'Marcar os pontos';

  @override
  String get planning_dateIdea_trivia_night_activity4 => 'Quem perder lava a louça';

  @override
  String get planning_dateIdea_scavenger_hunt_title => 'Caça ao tesouro';

  @override
  String get planning_dateIdea_scavenger_hunt_about => 'Escondam pistas um para o outro pela casa ou pelo bairro. A busca é metade da diversão.';

  @override
  String get planning_dateIdea_scavenger_hunt_activity1 => 'Escrever cinco pistas cada';

  @override
  String get planning_dateIdea_scavenger_hunt_activity2 => 'Esconder um pequeno prêmio no final';

  @override
  String get planning_dateIdea_scavenger_hunt_activity3 => 'Cronometrar um ao outro';

  @override
  String get planning_dateIdea_scavenger_hunt_activity4 => 'Trocar de papel e jogar de novo';

  @override
  String get planning_dateIdea_escape_room_title => 'Escape room';

  @override
  String get planning_dateIdea_escape_room_about => 'Trabalhem juntos para resolver enigmas antes que o tempo acabe. Mostra como vocês pensam como dupla.';

  @override
  String get planning_dateIdea_escape_room_activity1 => 'Reservar uma sala adequada para iniciantes';

  @override
  String get planning_dateIdea_escape_room_activity2 => 'Dividir os enigmas';

  @override
  String get planning_dateIdea_escape_room_activity3 => 'Dizer suas ideias em voz alta';

  @override
  String get planning_dateIdea_escape_room_activity4 => 'Conversar sobre isso depois';

  @override
  String get planning_dateIdea_arcade_visit_title => 'Visita ao fliperama';

  @override
  String get planning_dateIdea_arcade_visit_about => 'Passem uma tarde nos jogos clássicos de fliperama e nos prêmios. Pura diversão, sem nada a provar.';

  @override
  String get planning_dateIdea_arcade_visit_activity1 => 'Definir um limite de fichas para cada um';

  @override
  String get planning_dateIdea_arcade_visit_activity2 => 'Apostar corrida num jogo';

  @override
  String get planning_dateIdea_arcade_visit_activity3 => 'Tentar ganhar um prêmio bobo';

  @override
  String get planning_dateIdea_arcade_visit_activity4 => 'Dividir um lanche grande';

  @override
  String get planning_dateIdea_charades_title => 'Mímica';

  @override
  String get planning_dateIdea_charades_about => 'Representem palavras sem som e adivinhem as do outro. Em poucos minutos vocês estarão rindo.';

  @override
  String get planning_dateIdea_charades_activity1 => 'Escrever palavras em pedacinhos de papel';

  @override
  String get planning_dateIdea_charades_activity2 => 'Marcar um cronômetro de um minuto';

  @override
  String get planning_dateIdea_charades_activity3 => 'Representar um filme ou uma música';

  @override
  String get planning_dateIdea_charades_activity4 => 'Tentar fazer o outro rir';

  @override
  String get planning_dateIdea_ludo_night_title => 'Noite de ludo';

  @override
  String get planning_dateIdea_ludo_night_about => 'Joguem um jogo de tabuleiro clássico que os dois conhecem desde a infância. Trapacinha amigável é bem-vinda.';

  @override
  String get planning_dateIdea_ludo_night_activity1 => 'Jogar o dado para ver quem começa';

  @override
  String get planning_dateIdea_ludo_night_activity2 => 'Definir um pequeno prêmio';

  @override
  String get planning_dateIdea_ludo_night_activity3 => 'Jogar uma segunda rodada';

  @override
  String get planning_dateIdea_ludo_night_activity4 => 'Contar histórias dos jogos da infância';

  @override
  String get planning_dateIdea_draw_and_guess_title => 'Desenhe e adivinhe';

  @override
  String get planning_dateIdea_draw_and_guess_about => 'Revezem-se desenhando e adivinhando o que é. Desenhos ruins é que tornam tudo bom.';

  @override
  String get planning_dateIdea_draw_and_guess_activity1 => 'Escrever ideias em pedacinhos de papel';

  @override
  String get planning_dateIdea_draw_and_guess_activity2 => 'Desenhar por trinta segundos';

  @override
  String get planning_dateIdea_draw_and_guess_activity3 => 'Tentar com a mão menos hábil';

  @override
  String get planning_dateIdea_draw_and_guess_activity4 => 'Guardar os melhores desenhos';

  @override
  String get planning_dateIdea_jigsaw_puzzle_title => 'Quebra-cabeça';

  @override
  String get planning_dateIdea_jigsaw_puzzle_about => 'Passem uma noite num quebra-cabeça grande. Vocês trabalham numa coisa só juntos, e no fim têm algo para ver.';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity1 => 'Separar primeiro as peças da borda';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity2 => 'Dividir um bule de chá';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity3 => 'Colocar uma música';

  @override
  String get planning_dateIdea_jigsaw_puzzle_activity4 => 'Emoldurar se vocês gostarem';

  @override
  String get planning_dateIdea_word_games_title => 'Jogos de palavras';

  @override
  String get planning_dateIdea_word_games_about => 'Joguem Scrabble, ligação de palavras ou qualquer jogo de palavras. É tranquilo e inteligente, e uma boa desculpa para conversar.';

  @override
  String get planning_dateIdea_word_games_activity1 => 'Jogar uma rodada de Scrabble';

  @override
  String get planning_dateIdea_word_games_activity2 => 'Tentar ligação de palavras no carro';

  @override
  String get planning_dateIdea_word_games_activity3 => 'Inventar uma palavra nova e o significado dela';

  @override
  String get planning_dateIdea_word_games_activity4 => 'Escolher um tema para cada rodada';

  @override
  String get planning_dateIdea_oware_or_draughts_title => 'Oware ou damas';

  @override
  String get planning_dateIdea_oware_or_draughts_about => 'Joguem um jogo clássico de estratégia num tabuleiro. Pensar em silêncio um ao lado do outro é uma boa forma de proximidade.';

  @override
  String get planning_dateIdea_oware_or_draughts_activity1 => 'Montar o tabuleiro com lanches';

  @override
  String get planning_dateIdea_oware_or_draughts_activity2 => 'Jogar melhor de três';

  @override
  String get planning_dateIdea_oware_or_draughts_activity3 => 'Deixar o outro desfazer uma jogada';

  @override
  String get planning_dateIdea_oware_or_draughts_activity4 => 'Ensinar as regras a um amigo depois';

  @override
  String get planning_dateIdea_movie_night_at_home_title => 'Noite de cinema em casa';

  @override
  String get planning_dateIdea_movie_night_at_home_about => 'Escolham um filme, baixem a luz e se acomodem. É fácil e confortável, e sempre rende uma boa noite.';

  @override
  String get planning_dateIdea_movie_night_at_home_activity1 => 'Revezar na escolha do filme';

  @override
  String get planning_dateIdea_movie_night_at_home_activity2 => 'Fazer pipoca ou outros lanches';

  @override
  String get planning_dateIdea_movie_night_at_home_activity3 => 'Arrumar almofadas e cobertores';

  @override
  String get planning_dateIdea_movie_night_at_home_activity4 => 'Conversar sobre o final';

  @override
  String get planning_dateIdea_blanket_fort_title => 'Cabana de cobertores';

  @override
  String get planning_dateIdea_blanket_fort_about => 'Montem uma cabana com cobertores e almofadas e se escondam nela. É como voltar a ser criança.';

  @override
  String get planning_dateIdea_blanket_fort_activity1 => 'Usar cadeiras e lençóis como estrutura';

  @override
  String get planning_dateIdea_blanket_fort_activity2 => 'Colocar pisca-pisca, se tiverem';

  @override
  String get planning_dateIdea_blanket_fort_activity3 => 'Levar lanches e travesseiros';

  @override
  String get planning_dateIdea_blanket_fort_activity4 => 'Ler ou assistir a algo lá dentro';

  @override
  String get planning_dateIdea_breakfast_in_bed_title => 'Café da manhã na cama';

  @override
  String get planning_dateIdea_breakfast_in_bed_about => 'Preparem o café da manhã e levem para a cama. Um começo sem pressa deixa o dia inteiro mais gentil.';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity1 => 'Cozinhar algo simples, mas especial';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity2 => 'Acrescentar flores ou um bilhete';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity3 => 'Comer devagar e conversar';

  @override
  String get planning_dateIdea_breakfast_in_bed_activity4 => 'Ficar longe dos celulares até terminar';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_title => 'Jantar à luz de velas em casa';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_about => 'Ponham a mesa direitinho, acendam velas e preparem uma boa refeição. Fazer um esforço em casa dá um ar especial.';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity1 => 'Planejar um cardápio para dois';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity2 => 'Arrumar a mesa com carinho';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity3 => 'Colocar uma música suave';

  @override
  String get planning_dateIdea_candlelit_dinner_at_home_activity4 => 'Dividir uma coisa pela qual vocês são gratos';

  @override
  String get planning_dateIdea_photo_album_night_title => 'Noite do álbum de fotos';

  @override
  String get planning_dateIdea_photo_album_night_about => 'Olhem fotos antigas e lembrem dos bons momentos. Ver o quanto vocês já caminharam aquece o coração.';

  @override
  String get planning_dateIdea_photo_album_night_activity1 => 'Cada um escolhe sua foto favorita';

  @override
  String get planning_dateIdea_photo_album_night_activity2 => 'Contar a história por trás de cada uma';

  @override
  String get planning_dateIdea_photo_album_night_activity3 => 'Escolher algumas para imprimir';

  @override
  String get planning_dateIdea_photo_album_night_activity4 => 'Adicionar uma foto nova desta noite';

  @override
  String get planning_dateIdea_indoor_picnic_title => 'Piquenique dentro de casa';

  @override
  String get planning_dateIdea_indoor_picnic_about => 'Estendam uma toalha no chão e comam como se estivessem ao ar livre. A chuva não cancela este.';

  @override
  String get planning_dateIdea_indoor_picnic_activity1 => 'Estender uma toalha ou uma manta';

  @override
  String get planning_dateIdea_indoor_picnic_activity2 => 'Preparar petiscos para comer com as mãos';

  @override
  String get planning_dateIdea_indoor_picnic_activity3 => 'Colocar uma música';

  @override
  String get planning_dateIdea_indoor_picnic_activity4 => 'Fingir que estão de férias';

  @override
  String get planning_dateIdea_karaoke_at_home_title => 'Karaokê em casa';

  @override
  String get planning_dateIdea_karaoke_at_home_about => 'Cantem suas músicas favoritas tão mal ou tão bem quanto quiserem. É ótimo para serem bobos juntos.';

  @override
  String get planning_dateIdea_karaoke_at_home_activity1 => 'Achar vídeos com letras na internet';

  @override
  String get planning_dateIdea_karaoke_at_home_activity2 => 'Montar uma playlist de duetos';

  @override
  String get planning_dateIdea_karaoke_at_home_activity3 => 'Escolher uma música para o outro';

  @override
  String get planning_dateIdea_karaoke_at_home_activity4 => 'Dar uma nota um ao outro';

  @override
  String get planning_dateIdea_bake_together_title => 'Assar juntos';

  @override
  String get planning_dateIdea_bake_together_about => 'Assem um bolo, um pão ou biscoitos do zero. A cozinha fica com um cheiro maravilhoso e vocês ganham algo para dividir.';

  @override
  String get planning_dateIdea_bake_together_activity1 => 'Escolher uma receita que vocês nunca fizeram';

  @override
  String get planning_dateIdea_bake_together_activity2 => 'Dividir as etapas';

  @override
  String get planning_dateIdea_bake_together_activity3 => 'Decorar juntos';

  @override
  String get planning_dateIdea_bake_together_activity4 => 'Dividir uma fatia com um vizinho';

  @override
  String get planning_dateIdea_read_together_title => 'Ler juntos';

  @override
  String get planning_dateIdea_read_together_about => 'Sentem lado a lado e leiam, ou leiam em voz alta um para o outro. É um jeito calmo de ficar perto.';

  @override
  String get planning_dateIdea_read_together_activity1 => 'Escolher um livro para ler em voz alta';

  @override
  String get planning_dateIdea_read_together_activity2 => 'Trocar de páginas';

  @override
  String get planning_dateIdea_read_together_activity3 => 'Compartilhar uma frase favorita';

  @override
  String get planning_dateIdea_read_together_activity4 => 'Fazer um chá ou uma bebida quente';

  @override
  String get planning_dateIdea_series_marathon_title => 'Maratona de série';

  @override
  String get planning_dateIdea_series_marathon_about => 'Escolham uma série e assistam a vários episódios seguidos. Ter algo que os dois acompanham dá assunto para conversar.';

  @override
  String get planning_dateIdea_series_marathon_activity1 => 'Escolher uma série nova juntos';

  @override
  String get planning_dateIdea_series_marathon_activity2 => 'Preparar os lanches antes';

  @override
  String get planning_dateIdea_series_marathon_activity3 => 'Pausar para adivinhar o que acontece';

  @override
  String get planning_dateIdea_series_marathon_activity4 => 'Combinar a próxima noite para continuar';

  @override
  String get planning_dateIdea_music_swap_night_title => 'Noite de troca de músicas';

  @override
  String get planning_dateIdea_music_swap_night_about => 'Revezem-se tocando músicas que importam para vocês e digam por quê. Vocês descobrem muito um sobre o outro pela música.';

  @override
  String get planning_dateIdea_music_swap_night_activity1 => 'Escolher cinco músicas cada';

  @override
  String get planning_dateIdea_music_swap_night_activity2 => 'Explicar o que cada uma significa para você';

  @override
  String get planning_dateIdea_music_swap_night_activity3 => 'Montar uma playlist compartilhada';

  @override
  String get planning_dateIdea_music_swap_night_activity4 => 'Dançar a melhor delas';

  @override
  String get planning_dateIdea_dream_home_planning_title => 'Planejar a casa dos sonhos';

  @override
  String get planning_dateIdea_dream_home_planning_about => 'Descrevam a casa que vocês gostariam de dividir um dia e façam um esboço. É um jeito leve de falar sobre o futuro.';

  @override
  String get planning_dateIdea_dream_home_planning_activity1 => 'Desenhar uma planta rápida';

  @override
  String get planning_dateIdea_dream_home_planning_activity2 => 'Escolher cores e móveis';

  @override
  String get planning_dateIdea_dream_home_planning_activity3 => 'Decidir onde fica o jardim';

  @override
  String get planning_dateIdea_dream_home_planning_activity4 => 'Guardar uma lista com as melhores ideias';

  @override
  String get planning_dateIdea_slow_morning_in_title => 'Manhã tranquila em casa';

  @override
  String get planning_dateIdea_slow_morning_in_about => 'Fiquem em casa, durmam um pouco mais e não façam nada em particular. Descansar juntos é um presente numa semana corrida.';

  @override
  String get planning_dateIdea_slow_morning_in_activity1 => 'Fazer um café da manhã demorado';

  @override
  String get planning_dateIdea_slow_morning_in_activity2 => 'Ler ou ouvir música';

  @override
  String get planning_dateIdea_slow_morning_in_activity3 => 'Ficar de pijama';

  @override
  String get planning_dateIdea_slow_morning_in_activity4 => 'Dar uma caminhada curta, se tiverem vontade';

  @override
  String get planning_dateIdea_art_class_title => 'Aula de arte';

  @override
  String get planning_dateIdea_art_class_about => 'Aprendam a desenhar ou pintar com um professor guiando. Vocês veem um ao outro tentar algo novo.';

  @override
  String get planning_dateIdea_art_class_activity1 => 'Escolher uma aula para iniciantes';

  @override
  String get planning_dateIdea_art_class_activity2 => 'Pintar a mesma coisa e comparar';

  @override
  String get planning_dateIdea_art_class_activity3 => 'Emoldurar a obra favorita';

  @override
  String get planning_dateIdea_art_class_activity4 => 'Pendurar em casa';

  @override
  String get planning_dateIdea_write_poems_title => 'Escrever poemas';

  @override
  String get planning_dateIdea_write_poems_about => 'Escrevam um poema curto um para o outro e leiam em voz alta. Até palavras desajeitadas que vêm do coração significam muito.';

  @override
  String get planning_dateIdea_write_poems_activity1 => 'Escolher um tema ou uma lembrança';

  @override
  String get planning_dateIdea_write_poems_activity2 => 'Escrever por dez minutos';

  @override
  String get planning_dateIdea_write_poems_activity3 => 'Ler o seu em voz alta';

  @override
  String get planning_dateIdea_write_poems_activity4 => 'Guardar numa caderneta compartilhada';

  @override
  String get planning_dateIdea_paint_together_title => 'Pintar juntos';

  @override
  String get planning_dateIdea_paint_together_about => 'Preparem papel e tintas e criem algo lado a lado. Aqui não há certo nem errado.';

  @override
  String get planning_dateIdea_paint_together_activity1 => 'Pintar a mesma paisagem e comparar';

  @override
  String get planning_dateIdea_paint_together_activity2 => 'Tentar pintar de olhos fechados';

  @override
  String get planning_dateIdea_paint_together_activity3 => 'Pendurar as obras na parede';

  @override
  String get planning_dateIdea_paint_together_activity4 => 'Escrever a data nelas';

  @override
  String get planning_dateIdea_pottery_class_title => 'Aula de cerâmica';

  @override
  String get planning_dateIdea_pottery_class_about => 'Sujem as mãos modelando argila no torno ou à mão. No fim vocês terão algo que fizeram juntos.';

  @override
  String get planning_dateIdea_pottery_class_activity1 => 'Reservar uma aula para iniciantes';

  @override
  String get planning_dateIdea_pottery_class_activity2 => 'Fazer uma caneca um para o outro';

  @override
  String get planning_dateIdea_pottery_class_activity3 => 'Rir das peças tortas';

  @override
  String get planning_dateIdea_pottery_class_activity4 => 'Buscar depois de queimadas';

  @override
  String get planning_dateIdea_photo_walk_title => 'Passeio fotográfico';

  @override
  String get planning_dateIdea_photo_walk_about => 'Caminhem com uma câmera ou o celular e fotografem o que chamar a atenção. Vocês veem como o outro enxerga o mundo.';

  @override
  String get planning_dateIdea_photo_walk_activity1 => 'Escolher um tema, como portas ou cores';

  @override
  String get planning_dateIdea_photo_walk_activity2 => 'Revezar na escolha dos assuntos';

  @override
  String get planning_dateIdea_photo_walk_activity3 => 'Tirar um retrato um do outro';

  @override
  String get planning_dateIdea_photo_walk_activity4 => 'Escolher suas três melhores no final';

  @override
  String get planning_dateIdea_write_a_song_title => 'Escrever uma música';

  @override
  String get planning_dateIdea_write_a_song_about => 'Escrevam a letra, ou uma melodia, de uma música que seja só de vocês. Ela não precisa ser boa para ser especial.';

  @override
  String get planning_dateIdea_write_a_song_activity1 => 'Escolher um assunto que importa para vocês';

  @override
  String get planning_dateIdea_write_a_song_activity2 => 'Escrever um refrão juntos';

  @override
  String get planning_dateIdea_write_a_song_activity3 => 'Cantarolar uma melodia';

  @override
  String get planning_dateIdea_write_a_song_activity4 => 'Gravar no celular';

  @override
  String get planning_dateIdea_scrapbook_title => 'Álbum de recordações';

  @override
  String get planning_dateIdea_scrapbook_about => 'Recortem, colem e escrevam lembranças num caderno. Vira algo que vocês podem guardar por anos.';

  @override
  String get planning_dateIdea_scrapbook_activity1 => 'Juntar fotos e ingressos';

  @override
  String get planning_dateIdea_scrapbook_activity2 => 'Escrever uma frase embaixo de cada um';

  @override
  String get planning_dateIdea_scrapbook_activity3 => 'Decorar as páginas';

  @override
  String get planning_dateIdea_scrapbook_activity4 => 'Deixar as últimas páginas em branco para depois';

  @override
  String get planning_dateIdea_diy_gift_title => 'Presente feito à mão';

  @override
  String get planning_dateIdea_diy_gift_about => 'Façam um presentinho para alguém que vocês dois amam. Fazer juntos já é um presente.';

  @override
  String get planning_dateIdea_diy_gift_activity1 => 'Escolher alguém para surpreender';

  @override
  String get planning_dateIdea_diy_gift_activity2 => 'Escolher algo fácil de fazer';

  @override
  String get planning_dateIdea_diy_gift_activity3 => 'Escrever um cartão juntos';

  @override
  String get planning_dateIdea_diy_gift_activity4 => 'Esconder até o dia';

  @override
  String get planning_dateIdea_learn_an_instrument_title => 'Aprender um instrumento';

  @override
  String get planning_dateIdea_learn_an_instrument_about => 'Peguem um violão, um teclado ou uma bateria e aprendam uma música simples juntos. Aprender do zero fica mais fácil quando não se está sozinho.';

  @override
  String get planning_dateIdea_learn_an_instrument_activity1 => 'Achar um tutorial para iniciantes';

  @override
  String get planning_dateIdea_learn_an_instrument_activity2 => 'Aprender uma música simples';

  @override
  String get planning_dateIdea_learn_an_instrument_activity3 => 'Revezar tocando e cantando';

  @override
  String get planning_dateIdea_learn_an_instrument_activity4 => 'Tocar para um amigo depois';

  @override
  String get planning_dateIdea_make_a_short_film_title => 'Fazer um curta-metragem';

  @override
  String get planning_dateIdea_make_a_short_film_about => 'Filmem uma historinha com os celulares. Planejar e atuar juntos é muito divertido.';

  @override
  String get planning_dateIdea_make_a_short_film_activity1 => 'Escrever uma história curta com reviravolta';

  @override
  String get planning_dateIdea_make_a_short_film_activity2 => 'Distribuir os papéis';

  @override
  String get planning_dateIdea_make_a_short_film_activity3 => 'Filmar em poucas tomadas';

  @override
  String get planning_dateIdea_make_a_short_film_activity4 => 'Assistir com pipoca';

  @override
  String get planning_dateIdea_sketch_each_other_title => 'Desenhar um ao outro';

  @override
  String get planning_dateIdea_sketch_each_other_about => 'Desenhem o retrato um do outro, saia como sair. Olhar com atenção para alguém é uma forma de cuidado.';

  @override
  String get planning_dateIdea_sketch_each_other_activity1 => 'Sentar um de frente para o outro';

  @override
  String get planning_dateIdea_sketch_each_other_activity2 => 'Desenhar por dez minutos';

  @override
  String get planning_dateIdea_sketch_each_other_activity3 => 'Trocar e comparar';

  @override
  String get planning_dateIdea_sketch_each_other_activity4 => 'Guardar os desenhos';

  @override
  String get planning_dateIdea_bead_making_title => 'Fazer miçangas';

  @override
  String get planning_dateIdea_bead_making_about => 'Enfiem miçangas em pulseiras ou colares um para o outro. Um trabalho manual pequeno permite conversar sem pressão.';

  @override
  String get planning_dateIdea_bead_making_activity1 => 'Escolher cores um para o outro';

  @override
  String get planning_dateIdea_bead_making_activity2 => 'Dar um significado a cada cor';

  @override
  String get planning_dateIdea_bead_making_activity3 => 'Trocar as peças prontas';

  @override
  String get planning_dateIdea_bead_making_activity4 => 'Usar por aí';

  @override
  String get planning_dateIdea_tie_dye_day_title => 'Dia de tie-dye';

  @override
  String get planning_dateIdea_tie_dye_day_about => 'Tinjam tecidos ou camisetas velhas em padrões coloridos. Vocês vão se surpreender com o resultado de cada um.';

  @override
  String get planning_dateIdea_tie_dye_day_activity1 => 'Escolher peças de algodão lisas';

  @override
  String get planning_dateIdea_tie_dye_day_activity2 => 'Dobrar e amarrar de formas diferentes';

  @override
  String get planning_dateIdea_tie_dye_day_activity3 => 'Abrir juntos';

  @override
  String get planning_dateIdea_tie_dye_day_activity4 => 'Pendurar para secar';

  @override
  String get planning_dateIdea_try_a_new_restaurant_title => 'Experimentar um restaurante novo';

  @override
  String get planning_dateIdea_try_a_new_restaurant_about => 'Escolham um lugar onde nenhum dos dois esteve e peçam algo que não costumam comer. É uma pequena aventura durante o jantar.';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity1 => 'Escolher uma culinária que vocês nunca provaram';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity2 => 'Pedir um prato cada para dividir';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity3 => 'Dar uma nota de zero a dez à refeição';

  @override
  String get planning_dateIdea_try_a_new_restaurant_activity4 => 'Decidir se vão voltar';

  @override
  String get planning_dateIdea_cook_something_new_together_title => 'Cozinhar algo novo juntos';

  @override
  String get planning_dateIdea_cook_something_new_together_about => 'Escolham uma receita que nunca fizeram e cozinhem lado a lado. Dividir o trabalho deixa a refeição mais gostosa.';

  @override
  String get planning_dateIdea_cook_something_new_together_activity1 => 'Escolher uma receita e fazer as compras';

  @override
  String get planning_dateIdea_cook_something_new_together_activity2 => 'Dividir as tarefas da cozinha';

  @override
  String get planning_dateIdea_cook_something_new_together_activity3 => 'Provar enquanto cozinham';

  @override
  String get planning_dateIdea_cook_something_new_together_activity4 => 'Comer à luz de velas';

  @override
  String get planning_dateIdea_street_food_crawl_title => 'Passeio de comida de rua';

  @override
  String get planning_dateIdea_street_food_crawl_about => 'Andem de barraca em barraca e provem um pouco de cada uma. É barato, gostoso e uma boa forma de conhecer a cidade.';

  @override
  String get planning_dateIdea_street_food_crawl_activity1 => 'Definir um orçamento pequeno para cada um';

  @override
  String get planning_dateIdea_street_food_crawl_activity2 => 'Provar algo que vocês não sabem nomear';

  @override
  String get planning_dateIdea_street_food_crawl_activity3 => 'Dar uma nota a cada parada';

  @override
  String get planning_dateIdea_street_food_crawl_activity4 => 'Terminar com algo doce';

  @override
  String get planning_dateIdea_market_trip_and_cook_title => 'Ida à feira e cozinhar';

  @override
  String get planning_dateIdea_market_trip_and_cook_about => 'Façam compras numa feira local juntos e depois cozinhem com o que compraram. Escolher comida fresca juntos é um prazer.';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity1 => 'Cada um escolhe três ingredientes';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity2 => 'Pechinchar juntos';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity3 => 'Planejar a refeição no caminho de volta';

  @override
  String get planning_dateIdea_market_trip_and_cook_activity4 => 'Cozinhar e comer naquela noite';

  @override
  String get planning_dateIdea_wine_tasting_title => 'Degustação de vinhos';

  @override
  String get planning_dateIdea_wine_tasting_about => 'Provem alguns vinhos ou sucos e conversem sobre o que perceberam. Desacelerar para degustar deixa a noite especial.';

  @override
  String get planning_dateIdea_wine_tasting_activity1 => 'Escolher três para provar';

  @override
  String get planning_dateIdea_wine_tasting_activity2 => 'Descrever cada sabor';

  @override
  String get planning_dateIdea_wine_tasting_activity3 => 'Combinar com petiscos';

  @override
  String get planning_dateIdea_wine_tasting_activity4 => 'Escolher um favorito';

  @override
  String get planning_dateIdea_pizza_from_scratch_title => 'Pizza do zero';

  @override
  String get planning_dateIdea_pizza_from_scratch_about => 'Façam a massa, abram e empilhem as coberturas. Cada um fica com exatamente a pizza que quer.';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity1 => 'Fazer a massa juntos';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity2 => 'Escolher as coberturas um para o outro';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity3 => 'Assar e comparar';

  @override
  String get planning_dateIdea_pizza_from_scratch_activity4 => 'Dividir uma fatia com um vizinho';

  @override
  String get planning_dateIdea_dessert_crawl_title => 'Passeio de sobremesas';

  @override
  String get planning_dateIdea_dessert_crawl_about => 'Pulem o jantar e vão de uma guloseima doce para a próxima. É divertido e um pouco rebelde.';

  @override
  String get planning_dateIdea_dessert_crawl_activity1 => 'Escolher três lugares de doces';

  @override
  String get planning_dateIdea_dessert_crawl_activity2 => 'Dividir uma sobremesa em cada um';

  @override
  String get planning_dateIdea_dessert_crawl_activity3 => 'Dar notas';

  @override
  String get planning_dateIdea_dessert_crawl_activity4 => 'Escolher o grande vencedor';

  @override
  String get planning_dateIdea_coffee_or_tea_date_title => 'Encontro de café ou chá';

  @override
  String get planning_dateIdea_coffee_or_tea_date_about => 'Escolham uma cafeteria aconchegante e fiquem com uma bebida quente pelo tempo que quiserem. Sem pressa, só tempo para conversar.';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity1 => 'Escolher um lugar que nenhum dos dois conhece';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity2 => 'Pedir algo novo';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity3 => 'Fazer três perguntas um ao outro';

  @override
  String get planning_dateIdea_coffee_or_tea_date_activity4 => 'Deixar os celulares na bolsa';

  @override
  String get planning_dateIdea_ice_cream_run_title => 'Saída para tomar sorvete';

  @override
  String get planning_dateIdea_ice_cream_run_about => 'Caminhem até a sorveteria favorita e levem os sorvetes para um lugar bonito. É barato, doce e sempre um bom momento.';

  @override
  String get planning_dateIdea_ice_cream_run_activity1 => 'Provar um sabor que vocês nunca provaram';

  @override
  String get planning_dateIdea_ice_cream_run_activity2 => 'Trocar as bolas na metade';

  @override
  String get planning_dateIdea_ice_cream_run_activity3 => 'Achar um banco para sentar';

  @override
  String get planning_dateIdea_ice_cream_run_activity4 => 'Voltar para casa devagar';

  @override
  String get planning_dateIdea_backyard_cookout_title => 'Churrasco no quintal';

  @override
  String get planning_dateIdea_backyard_cookout_about => 'Grelhem, fritem ou assem algo ao ar livre e comam na hora. Cozinhar fora deixa com cara de festa a dois.';

  @override
  String get planning_dateIdea_backyard_cookout_activity1 => 'Escolher o que grelhar';

  @override
  String get planning_dateIdea_backyard_cookout_activity2 => 'Preparar os acompanhamentos juntos';

  @override
  String get planning_dateIdea_backyard_cookout_activity3 => 'Comer ao ar livre enquanto escurece';

  @override
  String get planning_dateIdea_backyard_cookout_activity4 => 'Dividir a limpeza';

  @override
  String get planning_dateIdea_brunch_date_title => 'Encontro de brunch';

  @override
  String get planning_dateIdea_brunch_date_about => 'Encontrem-se no fim da manhã para uma refeição longa e tranquila. É um bom meio-termo entre café da manhã e almoço.';

  @override
  String get planning_dateIdea_brunch_date_activity1 => 'Escolher um lugar com um bom cardápio';

  @override
  String get planning_dateIdea_brunch_date_activity2 => 'Pedir para dividir';

  @override
  String get planning_dateIdea_brunch_date_activity3 => 'Ficar mais um pouco numa segunda bebida';

  @override
  String get planning_dateIdea_brunch_date_activity4 => 'Dar uma caminhada depois';

  @override
  String get planning_dateIdea_cooking_class_title => 'Aula de culinária';

  @override
  String get planning_dateIdea_cooking_class_about => 'Entrem numa aula e aprendam um prato novo com um cozinheiro. Vocês saem com uma habilidade nova e a barriga cheia.';

  @override
  String get planning_dateIdea_cooking_class_activity1 => 'Escolher um prato de outra cultura';

  @override
  String get planning_dateIdea_cooking_class_activity2 => 'Trabalhar em equipe';

  @override
  String get planning_dateIdea_cooking_class_activity3 => 'Provar o trabalho um do outro';

  @override
  String get planning_dateIdea_cooking_class_activity4 => 'Cozinhar de novo em casa';

  @override
  String get planning_dateIdea_cook_each_others_favourite_title => 'Cozinhar o favorito um do outro';

  @override
  String get planning_dateIdea_cook_each_others_favourite_about => 'Cada um cozinha o prato que o outro mais ama. Mostra que vocês prestam atenção ao que importa para o outro.';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity1 => 'Pedir a receita e a história';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity2 => 'Cozinhar na mesma cozinha';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity3 => 'Servir um ao outro';

  @override
  String get planning_dateIdea_cook_each_others_favourite_activity4 => 'Dizer do que mais gostaram';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_title => 'Degustação de sucos naturais';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_about => 'Batam ou espremam frutas diferentes e testem combinações. É saudável, colorido e fácil.';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity1 => 'Comprar cinco frutas de que vocês gostam';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity2 => 'Misturar combinações novas';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity3 => 'Dar um nome a cada uma';

  @override
  String get planning_dateIdea_fresh_juice_taste_test_activity4 => 'Votar na melhor';

  @override
  String get planning_dateIdea_museum_visit_title => 'Visita a um museu';

  @override
  String get planning_dateIdea_museum_visit_about => 'Passem uma tarde olhando coisas do passado. Vocês vão achar algo para conversar em cada sala.';

  @override
  String get planning_dateIdea_museum_visit_activity1 => 'Escolher um museu que nenhum dos dois visitou';

  @override
  String get planning_dateIdea_museum_visit_activity2 => 'Cada um escolhe uma peça favorita';

  @override
  String get planning_dateIdea_museum_visit_activity3 => 'Adivinhar a história por trás de um objeto';

  @override
  String get planning_dateIdea_museum_visit_activity4 => 'Fazer um lanche depois';

  @override
  String get planning_dateIdea_art_gallery_title => 'Galeria de arte';

  @override
  String get planning_dateIdea_art_gallery_about => 'Passeiem por uma galeria e digam o que veem em cada obra. Vocês vão descobrir como o outro pensa.';

  @override
  String get planning_dateIdea_art_gallery_activity1 => 'Escolher uma obra que os dois gostem';

  @override
  String get planning_dateIdea_art_gallery_activity2 => 'Escolher uma que os dois não gostem';

  @override
  String get planning_dateIdea_art_gallery_activity3 => 'Adivinhar o que o artista quis dizer';

  @override
  String get planning_dateIdea_art_gallery_activity4 => 'Comprar uma pequena gravura';

  @override
  String get planning_dateIdea_live_music_title => 'Música ao vivo';

  @override
  String get planning_dateIdea_live_music_about => 'Vão ouvir uma banda, um cantor ou um coral ao vivo. Compartilhar um momento ao vivo é difícil de superar.';

  @override
  String get planning_dateIdea_live_music_activity1 => 'Procurar um show local';

  @override
  String get planning_dateIdea_live_music_activity2 => 'Chegar cedo para pegar um bom lugar';

  @override
  String get planning_dateIdea_live_music_activity3 => 'Cantar junto o que vocês conhecem';

  @override
  String get planning_dateIdea_live_music_activity4 => 'Conversar depois sobre a música favorita';

  @override
  String get planning_dateIdea_theatre_show_title => 'Espetáculo de teatro';

  @override
  String get planning_dateIdea_theatre_show_about => 'Vejam uma peça, um musical ou uma apresentação de dança. Se arrumar e ver uma história ao vivo dá ar de ocasião especial.';

  @override
  String get planning_dateIdea_theatre_show_activity1 => 'Escolher um espetáculo que sirva para os dois';

  @override
  String get planning_dateIdea_theatre_show_activity2 => 'Se arrumar um pouco';

  @override
  String get planning_dateIdea_theatre_show_activity3 => 'Dividir um lanche no intervalo';

  @override
  String get planning_dateIdea_theatre_show_activity4 => 'Conversar depois sobre os personagens';

  @override
  String get planning_dateIdea_history_walk_title => 'Caminhada histórica';

  @override
  String get planning_dateIdea_history_walk_about => 'Caminhem pela parte antiga da cidade e leiam as histórias dela. Vocês vão ver lugares conhecidos de um jeito novo.';

  @override
  String get planning_dateIdea_history_walk_activity1 => 'Achar um mapa ou um guia na internet';

  @override
  String get planning_dateIdea_history_walk_activity2 => 'Parar em cada prédio antigo';

  @override
  String get planning_dateIdea_history_walk_activity3 => 'Tirar uma foto em cada parada';

  @override
  String get planning_dateIdea_history_walk_activity4 => 'Pesquisar mais uma história depois';

  @override
  String get planning_dateIdea_bookshop_browse_title => 'Passeio por uma livraria';

  @override
  String get planning_dateIdea_bookshop_browse_about => 'Passeiem por uma livraria e escolham um livro um para o outro. Dar um livro de presente diz que você conhece a pessoa.';

  @override
  String get planning_dateIdea_bookshop_browse_activity1 => 'Definir um orçamento pequeno';

  @override
  String get planning_dateIdea_bookshop_browse_activity2 => 'Escolher um livro um para o outro';

  @override
  String get planning_dateIdea_bookshop_browse_activity3 => 'Ler a primeira página em voz alta';

  @override
  String get planning_dateIdea_bookshop_browse_activity4 => 'Tomar uma bebida depois';

  @override
  String get planning_dateIdea_learn_a_language_title => 'Aprender um idioma';

  @override
  String get planning_dateIdea_learn_a_language_about => 'Aprendam algumas frases num idioma que os dois queiram aprender. Vocês podem praticar um com o outro.';

  @override
  String get planning_dateIdea_learn_a_language_activity1 => 'Escolher um idioma';

  @override
  String get planning_dateIdea_learn_a_language_activity2 => 'Aprender dez palavras úteis';

  @override
  String get planning_dateIdea_learn_a_language_activity3 => 'Fazer quiz um com o outro';

  @override
  String get planning_dateIdea_learn_a_language_activity4 => 'Usar todas durante a semana';

  @override
  String get planning_dateIdea_documentary_night_title => 'Noite de documentário';

  @override
  String get planning_dateIdea_documentary_night_about => 'Assistam a um documentário sobre um assunto que vocês conhecem pouco. Vocês vão ter muito o que conversar depois.';

  @override
  String get planning_dateIdea_documentary_night_activity1 => 'Revezar na escolha do tema';

  @override
  String get planning_dateIdea_documentary_night_activity2 => 'Pausar para contar o que surpreendeu';

  @override
  String get planning_dateIdea_documentary_night_activity3 => 'Pesquisar algo que foi mencionado';

  @override
  String get planning_dateIdea_documentary_night_activity4 => 'Decidir o que assistir em seguida';

  @override
  String get planning_dateIdea_open_mic_night_title => 'Noite de microfone aberto';

  @override
  String get planning_dateIdea_open_mic_night_about => 'Vão a uma noite de microfone aberto e ouçam os talentos locais. É animado e barato, e tudo pode acontecer.';

  @override
  String get planning_dateIdea_open_mic_night_activity1 => 'Achar um lugar perto de vocês';

  @override
  String get planning_dateIdea_open_mic_night_activity2 => 'Escolher uma apresentação favorita';

  @override
  String get planning_dateIdea_open_mic_night_activity3 => 'Aplaudir bem alto';

  @override
  String get planning_dateIdea_open_mic_night_activity4 => 'Desafiar um ao outro a se apresentar';

  @override
  String get planning_dateIdea_local_festival_title => 'Festival local';

  @override
  String get planning_dateIdea_local_festival_about => 'Visitem um festival, uma feira ou um desfile na região de vocês. Participar no meio da multidão faz sentir parte de algo.';

  @override
  String get planning_dateIdea_local_festival_activity1 => 'Pesquisar o que tem neste mês';

  @override
  String get planning_dateIdea_local_festival_activity2 => 'Provar a comida do festival';

  @override
  String get planning_dateIdea_local_festival_activity3 => 'Dançar um pouco';

  @override
  String get planning_dateIdea_local_festival_activity4 => 'Tirar uma foto em grupo';

  @override
  String get planning_dateIdea_heritage_site_visit_title => 'Visita a um patrimônio histórico';

  @override
  String get planning_dateIdea_heritage_site_visit_about => 'Visitem um lugar histórico, um castelo ou um monumento perto de vocês. Entender de onde vocês vêm dá profundidade ao dia.';

  @override
  String get planning_dateIdea_heritage_site_visit_activity1 => 'Ler uma história resumida antes de ir';

  @override
  String get planning_dateIdea_heritage_site_visit_activity2 => 'Entrar numa visita guiada, se houver';

  @override
  String get planning_dateIdea_heritage_site_visit_activity3 => 'Tirar uma foto na entrada';

  @override
  String get planning_dateIdea_heritage_site_visit_activity4 => 'Conversar sobre o que aprenderam';

  @override
  String get planning_dateIdea_library_afternoon_title => 'Tarde na biblioteca';

  @override
  String get planning_dateIdea_library_afternoon_about => 'Passem uma tarde tranquila entre as estantes e escolham algo novo. É de graça e acalma.';

  @override
  String get planning_dateIdea_library_afternoon_activity1 => 'Escolher um livro um para o outro';

  @override
  String get planning_dateIdea_library_afternoon_activity2 => 'Ler lado a lado';

  @override
  String get planning_dateIdea_library_afternoon_activity3 => 'Achar um assunto que nenhum dos dois conhece';

  @override
  String get planning_dateIdea_library_afternoon_activity4 => 'Pegar algo emprestado para ler juntos';

  @override
  String get planning_dateIdea_attend_a_talk_title => 'Assistir a uma palestra';

  @override
  String get planning_dateIdea_attend_a_talk_about => 'Vão a uma palestra, aula aberta ou oficina gratuita sobre um assunto que interesse a vocês. Aprender juntos dá coisas novas para compartilhar.';

  @override
  String get planning_dateIdea_attend_a_talk_activity1 => 'Pesquisar eventos locais';

  @override
  String get planning_dateIdea_attend_a_talk_activity2 => 'Escolher um assunto que vocês não conhecem';

  @override
  String get planning_dateIdea_attend_a_talk_activity3 => 'Fazer uma pergunta';

  @override
  String get planning_dateIdea_attend_a_talk_activity4 => 'Conversar sobre isso tomando uma bebida';

  @override
  String get planning_dateIdea_spa_day_title => 'Dia de spa';

  @override
  String get planning_dateIdea_spa_day_about => 'Passem um dia sendo mimados num spa ou salão. Descansar e cuidar um do outro recarrega os dois.';

  @override
  String get planning_dateIdea_spa_day_activity1 => 'Reservar uma massagem ou limpeza de pele';

  @override
  String get planning_dateIdea_spa_day_activity2 => 'Relaxar na piscina ou na sauna';

  @override
  String get planning_dateIdea_spa_day_activity3 => 'Usar as roupas mais confortáveis';

  @override
  String get planning_dateIdea_spa_day_activity4 => 'Ficar para o almoço depois';

  @override
  String get planning_dateIdea_home_spa_night_title => 'Noite de spa em casa';

  @override
  String get planning_dateIdea_home_spa_night_about => 'Transformem o banheiro num spa por uma noite. É barato, fácil e dá uma sensação de regalo.';

  @override
  String get planning_dateIdea_home_spa_night_activity1 => 'Fazer uma máscara facial com itens da cozinha';

  @override
  String get planning_dateIdea_home_spa_night_activity2 => 'Acender velas e colocar uma música suave';

  @override
  String get planning_dateIdea_home_spa_night_activity3 => 'Mergulhar os pés em água morna';

  @override
  String get planning_dateIdea_home_spa_night_activity4 => 'Tomar chá de ervas';

  @override
  String get planning_dateIdea_foot_massage_swap_title => 'Troca de massagem nos pés';

  @override
  String get planning_dateIdea_foot_massage_swap_about => 'Façam uma massagem suave nos pés ou nas mãos um do outro. O toque carinhoso ajuda os dois a relaxar.';

  @override
  String get planning_dateIdea_foot_massage_swap_activity1 => 'Aquecer um pouco de óleo ou hidratante';

  @override
  String get planning_dateIdea_foot_massage_swap_activity2 => 'Massagear por dez minutos cada um';

  @override
  String get planning_dateIdea_foot_massage_swap_activity3 => 'Perguntar o que é gostoso';

  @override
  String get planning_dateIdea_foot_massage_swap_activity4 => 'Terminar com uma bebida quente';

  @override
  String get planning_dateIdea_meditate_together_title => 'Meditar juntos';

  @override
  String get planning_dateIdea_meditate_together_about => 'Sentem em silêncio e respirem lado a lado por alguns minutos. Não fazer nada juntos é melhor do que parece.';

  @override
  String get planning_dateIdea_meditate_together_activity1 => 'Escolher uma sessão guiada curta';

  @override
  String get planning_dateIdea_meditate_together_activity2 => 'Sentar confortavelmente um de frente para o outro';

  @override
  String get planning_dateIdea_meditate_together_activity3 => 'Respirar devagar juntos';

  @override
  String get planning_dateIdea_meditate_together_activity4 => 'Contar como se sentem depois';

  @override
  String get planning_dateIdea_nap_date_title => 'Encontro de soneca';

  @override
  String get planning_dateIdea_nap_date_about => 'Planejem uma soneca juntos à tarde. Um bom descanso é subestimado, e é melhor ainda a dois.';

  @override
  String get planning_dateIdea_nap_date_activity1 => 'Fechar as cortinas';

  @override
  String get planning_dateIdea_nap_date_activity2 => 'Colocar os celulares no silencioso';

  @override
  String get planning_dateIdea_nap_date_activity3 => 'Programar um alarme de trinta minutos';

  @override
  String get planning_dateIdea_nap_date_activity4 => 'Acordar com uma bebida gelada';

  @override
  String get planning_dateIdea_lazy_sunday_title => 'Domingo preguiçoso';

  @override
  String get planning_dateIdea_lazy_sunday_about => 'Não façam planos e sigam o próprio ritmo o dia todo. Assim os dois desaceleram depois de uma semana corrida.';

  @override
  String get planning_dateIdea_lazy_sunday_activity1 => 'Dormir até mais tarde';

  @override
  String get planning_dateIdea_lazy_sunday_activity2 => 'Fazer um café da manhã tardio';

  @override
  String get planning_dateIdea_lazy_sunday_activity3 => 'Escolher um filme para a tarde';

  @override
  String get planning_dateIdea_lazy_sunday_activity4 => 'Ficar com as roupas confortáveis';

  @override
  String get planning_dateIdea_hammock_afternoon_title => 'Tarde na rede';

  @override
  String get planning_dateIdea_hammock_afternoon_about => 'Armem uma rede ou estendam uma esteira na sombra e descansem. Brisa suave, boa companhia e nada a fazer.';

  @override
  String get planning_dateIdea_hammock_afternoon_activity1 => 'Achar um lugar na sombra';

  @override
  String get planning_dateIdea_hammock_afternoon_activity2 => 'Levar uma bebida gelada';

  @override
  String get planning_dateIdea_hammock_afternoon_activity3 => 'Ouvir as folhas';

  @override
  String get planning_dateIdea_hammock_afternoon_activity4 => 'Conversar sobre nada em particular';

  @override
  String get planning_dateIdea_tea_and_talk_title => 'Chá e conversa';

  @override
  String get planning_dateIdea_tea_and_talk_about => 'Façam um bule de chá e tenham uma conversa longa e sem pressa. É um jeito simples de realmente se atualizar.';

  @override
  String get planning_dateIdea_tea_and_talk_activity1 => 'Preparar algo de que os dois gostem';

  @override
  String get planning_dateIdea_tea_and_talk_activity2 => 'Perguntar sobre a melhor parte da semana';

  @override
  String get planning_dateIdea_tea_and_talk_activity3 => 'Perguntar sobre a parte mais difícil';

  @override
  String get planning_dateIdea_tea_and_talk_activity4 => 'Ouvir sem tentar resolver';

  @override
  String get planning_dateIdea_gratitude_evening_title => 'Noite de gratidão';

  @override
  String get planning_dateIdea_gratitude_evening_about => 'Revezem-se dizendo pelo que vocês são gratos em relação um ao outro e à vida de vocês. Isso lembra por que vocês se escolheram.';

  @override
  String get planning_dateIdea_gratitude_evening_activity1 => 'Escrever três coisas cada';

  @override
  String get planning_dateIdea_gratitude_evening_activity2 => 'Ler em voz alta';

  @override
  String get planning_dateIdea_gratitude_evening_activity3 => 'Acrescentar mais algumas';

  @override
  String get planning_dateIdea_gratitude_evening_activity4 => 'Guardar os bilhetes num pote';

  @override
  String get planning_dateIdea_phone_free_evening_title => 'Noite sem celular';

  @override
  String get planning_dateIdea_phone_free_evening_about => 'Desliguem os celulares a noite toda. Atenção total um do outro é raro, e faz bem.';

  @override
  String get planning_dateIdea_phone_free_evening_activity1 => 'Deixar os celulares em outro cômodo';

  @override
  String get planning_dateIdea_phone_free_evening_activity2 => 'Cozinhar ou jogar um jogo';

  @override
  String get planning_dateIdea_phone_free_evening_activity3 => 'Acender uma vela';

  @override
  String get planning_dateIdea_phone_free_evening_activity4 => 'Reparar como é diferente';

  @override
  String get planning_dateIdea_pool_day_title => 'Dia de piscina';

  @override
  String get planning_dateIdea_pool_day_about => 'Passem uma tarde relaxando à beira de uma piscina. Água fresca e nenhum plano fazem um dia fácil.';

  @override
  String get planning_dateIdea_pool_day_activity1 => 'Levar um livro e protetor solar';

  @override
  String get planning_dateIdea_pool_day_activity2 => 'Boiar juntos por um tempo';

  @override
  String get planning_dateIdea_pool_day_activity3 => 'Dividir um lanche gelado';

  @override
  String get planning_dateIdea_pool_day_activity4 => 'Apostar uma corrida por diversão';

  @override
  String get planning_dateIdea_stretch_and_breathe_title => 'Alongar e respirar';

  @override
  String get planning_dateIdea_stretch_and_breathe_about => 'Façam uma sequência suave de alongamento e desacelerem a respiração. O corpo de vocês dois vai agradecer.';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity1 => 'Seguir um vídeo curto';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity2 => 'Alongar lado a lado';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity3 => 'Contar as respirações juntos';

  @override
  String get planning_dateIdea_stretch_and_breathe_activity4 => 'Terminar com um copo de água';

  @override
  String get planning_dateIdea_sit_by_the_water_title => 'Sentar à beira da água';

  @override
  String get planning_dateIdea_sit_by_the_water_about => 'Achem um lugar tranquilo perto de um lago, rio ou do mar e só sentem. A água acalma, e o silêncio fica fácil ali.';

  @override
  String get planning_dateIdea_sit_by_the_water_activity1 => 'Levar uma manta e algumas frutas';

  @override
  String get planning_dateIdea_sit_by_the_water_activity2 => 'Olhar a água';

  @override
  String get planning_dateIdea_sit_by_the_water_activity3 => 'Conversar ou ficar em silêncio';

  @override
  String get planning_dateIdea_sit_by_the_water_activity4 => 'Ficar até a luz mudar';

  @override
  String get planning_dateIdea_night_drive_title => 'Passeio de carro à noite';

  @override
  String get planning_dateIdea_night_drive_about => 'Dirijam com as janelas abertas e música, sem plano. Ruas silenciosas à noite parecem um segredo.';

  @override
  String get planning_dateIdea_night_drive_activity1 => 'Escolher uma playlist que os dois amam';

  @override
  String get planning_dateIdea_night_drive_activity2 => 'Escolher um trajeto seguro e tranquilo';

  @override
  String get planning_dateIdea_night_drive_activity3 => 'Parar para um lanche no caminho';

  @override
  String get planning_dateIdea_night_drive_activity4 => 'Estacionar num lugar com vista';

  @override
  String get planning_dateIdea_explore_a_new_town_title => 'Explorar uma cidade nova';

  @override
  String get planning_dateIdea_explore_a_new_town_about => 'Visitem uma cidade ou um bairro onde nunca estiveram. Descobrir juntos faz dele um lugar de vocês.';

  @override
  String get planning_dateIdea_explore_a_new_town_activity1 => 'Escolher um lugar a uma ou duas horas daqui';

  @override
  String get planning_dateIdea_explore_a_new_town_activity2 => 'Vagar um tempo sem mapa';

  @override
  String get planning_dateIdea_explore_a_new_town_activity3 => 'Comer num lugar local';

  @override
  String get planning_dateIdea_explore_a_new_town_activity4 => 'Achar uma coisa para levar para casa';

  @override
  String get planning_dateIdea_weekend_getaway_title => 'Escapada de fim de semana';

  @override
  String get planning_dateIdea_weekend_getaway_about => 'Saiam da cidade por uma ou duas noites e conheçam um lugar novo. Mudar de cenário permite que os dois realmente desliguem.';

  @override
  String get planning_dateIdea_weekend_getaway_activity1 => 'Escolher um lugar que caiba no orçamento';

  @override
  String get planning_dateIdea_weekend_getaway_activity2 => 'Planejar uma coisa e deixar o resto em aberto';

  @override
  String get planning_dateIdea_weekend_getaway_activity3 => 'Fazer uma refeição inesquecível';

  @override
  String get planning_dateIdea_weekend_getaway_activity4 => 'Tirar muitas fotos';

  @override
  String get planning_dateIdea_hot_air_balloon_title => 'Passeio de balão';

  @override
  String get planning_dateIdea_hot_air_balloon_about => 'Flutuem sobre o campo ao nascer do sol. É um momento da lista de sonhos que vocês compartilham.';

  @override
  String get planning_dateIdea_hot_air_balloon_activity1 => 'Reservar um voo num dia claro';

  @override
  String get planning_dateIdea_hot_air_balloon_activity2 => 'Se agasalhar bem';

  @override
  String get planning_dateIdea_hot_air_balloon_activity3 => 'Ficar de mãos dadas na subida';

  @override
  String get planning_dateIdea_hot_air_balloon_activity4 => 'Tomar café da manhã depois de pousar';

  @override
  String get planning_dateIdea_road_trip_title => 'Viagem de carro';

  @override
  String get planning_dateIdea_road_trip_about => 'Escolham uma direção, encham o tanque e vão. A viagem é o objetivo.';

  @override
  String get planning_dateIdea_road_trip_activity1 => 'Montar uma playlist juntos';

  @override
  String get planning_dateIdea_road_trip_activity2 => 'Levar lanches e água';

  @override
  String get planning_dateIdea_road_trip_activity3 => 'Parar em qualquer coisa interessante';

  @override
  String get planning_dateIdea_road_trip_activity4 => 'Revezar entre dirigir e navegar';

  @override
  String get planning_dateIdea_tourist_in_your_city_title => 'Turista na sua cidade';

  @override
  String get planning_dateIdea_tourist_in_your_city_about => 'Passem um dia visitando os lugares aonde os visitantes vão, na sua própria cidade. Vocês vão achar coisas que nunca tinham notado.';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity1 => 'Pesquisar os principais pontos turísticos';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity2 => 'Tirar uma foto em cada um';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity3 => 'Comer como turistas';

  @override
  String get planning_dateIdea_tourist_in_your_city_activity4 => 'Dar uma nota de zero a dez à sua cidade';

  @override
  String get planning_dateIdea_amusement_park_title => 'Parque de diversões';

  @override
  String get planning_dateIdea_amusement_park_about => 'Andem nos brinquedos e comam os lanches como crianças. Gritar juntos aproxima mais do que se imagina.';

  @override
  String get planning_dateIdea_amusement_park_activity1 => 'Escolher os brinquedos imperdíveis';

  @override
  String get planning_dateIdea_amusement_park_activity2 => 'Ficar de mãos dadas no mais assustador';

  @override
  String get planning_dateIdea_amusement_park_activity3 => 'Dividir algo doce';

  @override
  String get planning_dateIdea_amusement_park_activity4 => 'Ganhar um prêmio numa barraca';

  @override
  String get planning_dateIdea_boat_ride_title => 'Passeio de barco';

  @override
  String get planning_dateIdea_boat_ride_about => 'Façam uma travessia de barco num lago, rio ou no mar. Estar sobre a água muda o jeito como tudo parece.';

  @override
  String get planning_dateIdea_boat_ride_activity1 => 'Escolher um trajeto curto';

  @override
  String get planning_dateIdea_boat_ride_activity2 => 'Levar um casaco leve';

  @override
  String get planning_dateIdea_boat_ride_activity3 => 'Ver a margem passar';

  @override
  String get planning_dateIdea_boat_ride_activity4 => 'Dividir um lanche no convés';

  @override
  String get planning_dateIdea_camping_title => 'Acampamento';

  @override
  String get planning_dateIdea_camping_about => 'Passem uma noite numa barraca ou sob as estrelas. Vocês vão cozinhar, conversar e dormir longe do barulho.';

  @override
  String get planning_dateIdea_camping_activity1 => 'Escolher um local seguro e tranquilo';

  @override
  String get planning_dateIdea_camping_activity2 => 'Levar comida fácil de preparar';

  @override
  String get planning_dateIdea_camping_activity3 => 'Fazer uma fogueira, se for permitido';

  @override
  String get planning_dateIdea_camping_activity4 => 'Acordar cedo para ver o nascer do sol';

  @override
  String get planning_dateIdea_volunteer_together_title => 'Voluntariado juntos';

  @override
  String get planning_dateIdea_volunteer_together_about => 'Dediquem uma tarde a uma causa que os dois valorizam. Ajudar os outros como dupla faz bem e mostra o que vocês valorizam.';

  @override
  String get planning_dateIdea_volunteer_together_activity1 => 'Escolher uma causa em comum';

  @override
  String get planning_dateIdea_volunteer_together_activity2 => 'Se inscrever num turno curto';

  @override
  String get planning_dateIdea_volunteer_together_activity3 => 'Conversar sobre como foi';

  @override
  String get planning_dateIdea_volunteer_together_activity4 => 'Combinar de fazer de novo';

  @override
  String get planning_dateIdea_market_wander_title => 'Passeio pela feira';

  @override
  String get planning_dateIdea_market_wander_about => 'Passeiem por uma feira movimentada, sem lista. Cor, barulho e pequenos tesouros estão por toda parte.';

  @override
  String get planning_dateIdea_market_wander_activity1 => 'Definir um orçamento pequeno para cada um';

  @override
  String get planning_dateIdea_market_wander_activity2 => 'Achar algo um para o outro';

  @override
  String get planning_dateIdea_market_wander_activity3 => 'Provar um lanche de uma barraca';

  @override
  String get planning_dateIdea_market_wander_activity4 => 'Pechinchar juntos';

  @override
  String get planning_dateIdea_random_bus_ride_title => 'Passeio de ônibus sem destino';

  @override
  String get planning_dateIdea_random_bus_ride_about => 'Entrem num ônibus, vão até o ponto final e vejam o que tem lá. Custa quase nada.';

  @override
  String get planning_dateIdea_random_bus_ride_activity1 => 'Escolher uma linha que vocês nunca pegaram';

  @override
  String get planning_dateIdea_random_bus_ride_activity2 => 'Descer num ponto que pareça interessante';

  @override
  String get planning_dateIdea_random_bus_ride_activity3 => 'Achar um lugar para comer';

  @override
  String get planning_dateIdea_random_bus_ride_activity4 => 'Achar o caminho de volta juntos';

  @override
  String get planning_dateIdea_mystery_date_title => 'Encontro surpresa';

  @override
  String get planning_dateIdea_mystery_date_about => 'Uma pessoa planeja o dia inteiro e mantém em segredo. Confiar um no outro na surpresa é metade da graça.';

  @override
  String get planning_dateIdea_mystery_date_activity1 => 'Decidir quem planeja';

  @override
  String get planning_dateIdea_mystery_date_activity2 => 'Dar só o horário do encontro';

  @override
  String get planning_dateIdea_mystery_date_activity3 => 'Se vestir para qualquer coisa';

  @override
  String get planning_dateIdea_mystery_date_activity4 => 'Trocar de papel na próxima vez';

  @override
  String get planning_dateIdea_waterfall_trip_title => 'Passeio a uma cachoeira';

  @override
  String get planning_dateIdea_waterfall_trip_about => 'Caminhem até uma cachoeira e se refresquem na névoa. O som e o verde ao redor renovam vocês dois.';

  @override
  String get planning_dateIdea_waterfall_trip_activity1 => 'Escolher uma trilha segura e conhecida';

  @override
  String get planning_dateIdea_waterfall_trip_activity2 => 'Levar água e um lanche';

  @override
  String get planning_dateIdea_waterfall_trip_activity3 => 'Tirar fotos na neblina da água';

  @override
  String get planning_dateIdea_waterfall_trip_activity4 => 'Descansar e curtir o som';

  @override
  String get planning_catScrResetTitle => 'Redefinir o modelo?';

  @override
  String get planning_catScrResetBody => 'Os novos planos vão começar a partir da versão do Attune. Os planos que vocês já fizeram não mudam.';

  @override
  String get planning_catScrResetConfirm => 'Redefinir';

  @override
  String planning_catScrDeleteTitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Excluir $name e os seus $count planos?',
      one: 'Excluir $name e o seu plano?',
    );
    return '$_temp0';
  }

  @override
  String get planning_catScrDeleteBody => 'Você pode pedir ao suporte para restaurar a categoria em até 30 dias.';

  @override
  String get planning_catScrDeleteConfirm => 'Excluir';

  @override
  String get planning_catScrOptionsTooltip => 'Opções da categoria';

  @override
  String get planning_catScrMenuClosed => 'Concluídos e arquivados';

  @override
  String get planning_catScrMenuEditTemplate => 'Editar modelo';

  @override
  String get planning_catScrMenuEdit => 'Renomear ou mudar o estilo';

  @override
  String get planning_catScrMenuShow => 'Mostrar em Planejamento';

  @override
  String get planning_catScrMenuHide => 'Ocultar';

  @override
  String get planning_catScrMenuReset => 'Redefinir modelo';

  @override
  String get planning_catScrMenuDelete => 'Excluir categoria';

  @override
  String get planning_catScrNewNote => 'Nova nota';

  @override
  String get planning_catScrNewPlan => 'Novo plano';

  @override
  String get planning_catScrLoadingNotes => 'Carregando notas';

  @override
  String get planning_catScrLoadingPlans => 'Carregando planos';

  @override
  String get planning_catScrNoNotes => 'Nenhuma nota ainda';

  @override
  String get planning_catScrNoPlans => 'Nenhum plano aqui ainda';

  @override
  String get planning_catScrNoNotesDetail => 'Escreva algo; vocês dois vão ver.';

  @override
  String get planning_catScrNoPlansDetail => 'Comece um plano e vocês dois vão vê-lo aqui.';

  @override
  String get planning_catScrWriteOne => 'Escrever uma';

  @override
  String get planning_catScrStartOne => 'Começar um';

  @override
  String get planning_catScrLoadingMore => 'Carregando mais';

  @override
  String get planning_catScrLoadMoreFailed => 'Não foi possível carregar mais. Tentar de novo';

  @override
  String get planning_catScrNothingFinished => 'Nada concluído ainda';

  @override
  String get planning_catScrPinned => 'Fixados';

  @override
  String planning_catScrChecklistDone(int done, int total) {
    return '$done de $total concluídos';
  }

  @override
  String get planning_catScrPreviousDates => 'Encontros anteriores';

  @override
  String planning_catScrLovedNudge(String title) {
    return 'Como foi $title? Adicione o que vocês amaram.';
  }

  @override
  String get planning_catScrLoadingDateIdeas => 'Carregando ideias de encontros';

  @override
  String get planning_catScrSurpriseUs => 'Surpreenda a gente';

  @override
  String get planning_catScrBrowseIdeas => 'Ver ideias';

  @override
  String get planning_catScrReadyTitle => 'Pronto para uma noite a dois?';

  @override
  String get planning_catScrReadyBody => 'Veja ideias e planeje uma que vocês dois vão amar, ou toque em Surpreenda a gente e escolhemos uma para vocês.';

  @override
  String get planning_catScrIdeasRetry => 'Não foi possível carregar as ideias. Tentar de novo';

  @override
  String get planning_catScrLikesPrivate => 'Curta ideias enquanto navega. Suas curtidas ficam privadas até vocês dois curtirem a mesma.';

  @override
  String get planning_catScrLoading => 'Carregando';

  @override
  String get planning_catScrNoDatesYet => 'As noites a dois que vocês tiveram vão aparecer aqui.';

  @override
  String get planning_guidePlusFaqQ => 'Por que meu novo plano começou em branco?';

  @override
  String get planning_guidePlusFaqA => 'Começar um plano a partir deste modelo faz parte do Plus. Sem o Plus, um plano novo começa em branco, e você pode tocar em Usar modelo para conhecer o Plus.';

  @override
  String get planning_guideOwnPlans_title => 'Seus próprios planos';

  @override
  String get planning_guideOwnPlans_heading => 'Como funcionam seus próprios planos';

  @override
  String get planning_guideOwnPlans_blocksTitle => 'Os blocos do seu plano';

  @override
  String get planning_guideOwnPlans_note => 'Adicione os blocos de que você precisa com Inserir, na barra na parte de baixo do seu plano.';

  @override
  String get planning_guideOwnPlans_about => 'Um plano numa categoria que vocês criaram começa em branco, e vocês escolhem os blocos de que ele precisa.';

  @override
  String get planning_guideOwnPlans_step1 => 'Toque em + na página da categoria e dê um título ao seu plano.';

  @override
  String get planning_guideOwnPlans_step2 => 'Dentro do seu plano, toque em Inserir na barra na parte de baixo.';

  @override
  String get planning_guideOwnPlans_step3 => 'Toque num bloco, como Checklist, Data, Local ou Orçamento, e ele vai para onde está o cursor.';

  @override
  String get planning_guideOwnPlans_step4 => 'Você pode adicionar mais blocos conforme seu plano cresce.';

  @override
  String get planning_guideOwnPlans_step5 => 'Volte quando quiser, e seu parceiro também pode adicionar e alterar coisas.';

  @override
  String get planning_guideOwnPlans_tip1 => 'Comece com um ou dois blocos de que você precisa e adicione mais depois.';

  @override
  String get planning_guideOwnPlans_tip2 => 'Uma contagem regressiva conta até uma data, então se o seu plano tiver mais de uma data, toque na contagem regressiva para escolher qual ela usa.';

  @override
  String get planning_guideOwnPlans_faq1Q => 'Posso fazer todo plano novo começar com os mesmos blocos?';

  @override
  String get planning_guideOwnPlans_faq1A => 'Sim, toque em Editar modelo no menu da categoria, e os planos novos poderão começar a partir dele.';

  @override
  String get planning_guideOwnPlans_faq2Q => 'Para onde vai um bloco novo?';

  @override
  String get planning_guideOwnPlans_faq2A => 'Ele vai para onde está o cursor e, se não houver cursor, vai depois do último bloco em que você tocou, ou para o final.';

  @override
  String get planning_guideOwnPlans_faq3Q => 'Uma data vai aparecer no meu calendário?';

  @override
  String get planning_guideOwnPlans_faq3A => 'Sim, uma data que você define num bloco Data aparece na aba Calendário.';

  @override
  String get planning_guideOwnPlans_faq4Q => 'Posso mover ou excluir um bloco?';

  @override
  String get planning_guideOwnPlans_faq4A => 'Sim, abra o menu do bloco e toque em Subir, Descer ou Excluir.';

  @override
  String get planning_guideDateNights_title => 'Noites a dois';

  @override
  String get planning_guideDateNights_heading => 'Como funciona planejar uma noite a dois';

  @override
  String get planning_guideDateNights_blocksTitle => 'Os blocos do seu plano de noite a dois';

  @override
  String get planning_guideDateNights_note => 'Planejem uma saída, façam a contagem regressiva e guardem as lembranças dela.';

  @override
  String get planning_guideDateNights_about => 'Noites a dois ajuda vocês a planejar uma saída e, depois, guarda o que vocês amaram e as fotos.';

  @override
  String get planning_guideDateNights_step1 => 'Quando você cria um plano de noite a dois, aparece a pergunta \"Quando é o encontro?\", e se você ainda não tem certeza, pode tocar em Pular.';

  @override
  String get planning_guideDateNights_step2 => 'Preencha Onde e depois escreva seu plano em O plano.';

  @override
  String get planning_guideDateNights_step3 => 'Se você tem um link para a ideia, adicione em Link da ideia.';

  @override
  String get planning_guideDateNights_step4 => 'Adicione o que vocês esperam gastar em Despesas, que começa com Comida, Bebidas e Transporte.';

  @override
  String get planning_guideDateNights_step5 => 'Depois da noite, escreva o que vocês amaram e adicione suas fotos ou vídeos em Memórias.';

  @override
  String get planning_guideDateNights_tip1 => 'Se vocês não sabem o que fazer, toquem em Ver ideias ou Surpreenda a gente na página Noites a dois.';

  @override
  String get planning_guideDateNights_tip2 => 'Adicione a data assim que souberem, porque a contagem regressiva começa nesse momento.';

  @override
  String get planning_guideDateNights_tip3 => 'Escreva o que vocês amaram logo depois da noite, já que pequenas coisas são fáceis de esquecer.';

  @override
  String get planning_guideDateNights_faq1Q => 'Posso planejar uma noite a dois antes de saber a data?';

  @override
  String get planning_guideDateNights_faq1A => 'Sim, toque em Pular quando seu plano de noite a dois pedir a data, e você poderá adicioná-la depois.';

  @override
  String get planning_guideDateNights_faq2Q => 'A data vai aparecer no meu calendário?';

  @override
  String get planning_guideDateNights_faq2A => 'Sim, a data em Quando aparece na aba Calendário.';

  @override
  String get planning_guideDateNights_faq3Q => 'Minha noite a dois aparece no mapa?';

  @override
  String get planning_guideDateNights_faq3A => 'Sim, quando Onde tem um local, ele aparece como um marcador na aba Mapa e, ao tocar no marcador, abre seu plano de noite a dois.';

  @override
  String get planning_guideDateNights_faq4Q => 'Meu parceiro pode ver as ideias que eu curto?';

  @override
  String get planning_guideDateNights_faq4A => 'Não, suas curtidas são privadas, e uma ideia só aparece como curtida quando seu parceiro também a curte.';

  @override
  String get planning_guideDateNights_faq5Q => 'O que Surpreenda a gente faz?';

  @override
  String get planning_guideDateNights_faq5A => 'Escolhe uma ideia de encontro ao acaso e pula qualquer ideia que vocês planejaram nos últimos 30 dias, e você pode tocar em Outra para escolher de novo.';

  @override
  String get planning_guideDateNights_faq6Q => 'Posso adicionar um vídeo a Memórias?';

  @override
  String get planning_guideDateNights_faq6A => 'Sim, toque em Adicionar um vídeo, e um vídeo pode ter até 3 minutos.';

  @override
  String get planning_guideDiet_title => 'Dieta';

  @override
  String get planning_guideDiet_heading => 'Como funciona planejar suas refeições';

  @override
  String get planning_guideDiet_blocksTitle => 'Os blocos do seu plano de refeições';

  @override
  String get planning_guideDiet_note => 'Planejem as refeições da semana e cozinhem mais vezes em casa.';

  @override
  String get planning_guideDiet_about => 'Dieta ajuda vocês a planejar as refeições da semana e também conta quantas vezes vocês cozinham em casa.';

  @override
  String get planning_guideDiet_step1 => 'Quando você cria um plano de refeições, aparece a pergunta de quantas vezes por semana vocês querem cozinhar em casa, e você pode escolher de 1 a 7.';

  @override
  String get planning_guideDiet_step2 => 'Preencha a tabela Plano de refeições para cada dia.';

  @override
  String get planning_guideDiet_step3 => 'Adicione o que vocês precisam comprar em Compras.';

  @override
  String get planning_guideDiet_step4 => 'Cada vez que vocês cozinham em casa, toque em Fiz hoje em Cozinhar em casa.';

  @override
  String get planning_guideDiet_step5 => 'Se você esqueceu um dia, toque em Outro dia e escolha-o.';

  @override
  String get planning_guideDiet_tip1 => 'Escolha um número que vocês consigam manter e toque em Vezes por semana sempre que quiserem mudar.';

  @override
  String get planning_guideDiet_tip2 => 'Uma semana nova começa toda segunda-feira, e a semana passada não é somada.';

  @override
  String get planning_guideDiet_faq1Q => 'Quantas vezes por semana posso escolher?';

  @override
  String get planning_guideDiet_faq1A => 'Você pode escolher de uma vez por semana até 7 vezes por semana.';

  @override
  String get planning_guideDiet_faq2Q => 'Meu parceiro também pode marcar um dia?';

  @override
  String get planning_guideDiet_faq2A => 'Sim, você ou seu parceiro podem tocar em Fiz hoje, e cada dia conta uma vez.';

  @override
  String get planning_guideDiet_faq3Q => 'Esqueci de tocar ontem, dá para corrigir?';

  @override
  String get planning_guideDiet_faq3A => 'Sim, toque em Outro dia e escolha qualquer um dos últimos 7 dias.';

  @override
  String get planning_guideDiet_faq4Q => 'Quando a semana recomeça?';

  @override
  String get planning_guideDiet_faq4A => 'Ela recomeça toda segunda-feira.';

  @override
  String get planning_guideDiet_faq5Q => 'Posso ver como tem sido?';

  @override
  String get planning_guideDiet_faq5A => 'Sim, Progresso ao longo do tempo mostra cada semana passada como uma barra.';

  @override
  String get planning_guideEvents_title => 'Eventos';

  @override
  String get planning_guideEvents_heading => 'Como funciona planejar um evento';

  @override
  String get planning_guideEvents_blocksTitle => 'Os blocos do seu plano de evento';

  @override
  String get planning_guideEvents_note => 'Planejem um grande dia, como um casamento ou um aniversário, com tudo num só lugar.';

  @override
  String get planning_guideEvents_about => 'Eventos é para os grandes dias que você planeja com seu parceiro, e reúne a data, os custos, as reservas e os convidados num só plano.';

  @override
  String get planning_guideEvents_step1 => 'Quando você cria um plano de evento, escolhe o que vocês vão celebrar e depois adiciona o dia, se já souber.';

  @override
  String get planning_guideEvents_step2 => 'Na capa, toque no nome para renomear seu evento.';

  @override
  String get planning_guideEvents_step3 => 'Adicione os valores em Despesas, cujas linhas começam sem valores.';

  @override
  String get planning_guideEvents_step4 => 'Percorra A reservar e marque cada coisa quando ela estiver reservada.';

  @override
  String get planning_guideEvents_step5 => 'Adicione seus convidados na tabela Convidados.';

  @override
  String get planning_guideEvents_tip1 => 'Escolha o tipo ao começar, porque a lista A reservar e os custos são feitos para esse tipo.';

  @override
  String get planning_guideEvents_tip2 => 'Toque numa contagem acima da lista de convidados, como Confirmados, para ver só esses convidados.';

  @override
  String get planning_guideEvents_tip3 => 'Adicione o buffet, o local e seus outros fornecedores em Fornecedores, para que você ou seu parceiro possam ligar ou mandar mensagem a partir do plano do evento com um toque.';

  @override
  String get planning_guideEvents_faq1Q => 'Que tipos de evento posso escolher?';

  @override
  String get planning_guideEvents_faq1A => 'Você pode escolher Casamento, Aniversário, Aniversário de vocês, Noivado, Chá de bebê, Formatura, Festa ou Outra coisa.';

  @override
  String get planning_guideEvents_faq2Q => 'Posso mudar o tipo depois?';

  @override
  String get planning_guideEvents_faq2A => 'Sim, toque no tipo embaixo do nome na capa, e suas listas continuam como estão.';

  @override
  String get planning_guideEvents_faq3Q => 'Um aniversário de vocês tem lista de convidados?';

  @override
  String get planning_guideEvents_faq3A => 'Não, se você escolher Aniversário de vocês ao começar, seu plano de evento não tem a tabela Convidados.';

  @override
  String get planning_guideEvents_faq4Q => 'Quantos convidados posso adicionar?';

  @override
  String get planning_guideEvents_faq4A => 'Você pode adicionar até 500.';

  @override
  String get planning_guideEvents_faq5Q => 'Como vejo só os convidados que vão?';

  @override
  String get planning_guideEvents_faq5A => 'Toque em Confirmados acima da lista e toque de novo para ver todos.';

  @override
  String get planning_guideEvents_faq6Q => 'Posso pular as perguntas?';

  @override
  String get planning_guideEvents_faq6A => 'Sim, toque em Pular, e seu plano de evento começa a partir do modelo como está.';

  @override
  String get planning_guideBaby_title => 'Bebê';

  @override
  String get planning_guideBaby_heading => 'Como funciona planejar a chegada do bebê';

  @override
  String get planning_guideBaby_blocksTitle => 'Os blocos do seu plano do bebê';

  @override
  String get planning_guideBaby_note => 'Preparem-se juntos para o bebê, com a data prevista, a mala da maternidade e o quarto num só lugar.';

  @override
  String get planning_guideBaby_about => 'Bebê é para os meses antes da chegada do bebê, e reúne num só plano a data prevista, o que levar, para quem ligar e os nomes de que vocês gostam.';

  @override
  String get planning_guideBaby_step1 => 'Quando você cria um plano do bebê, adicione a data prevista, se souber, e a contagem regressiva conta até ela.';

  @override
  String get planning_guideBaby_step2 => 'Marque a mala da maternidade conforme você a arruma, começando pelo que a mãe precisa.';

  @override
  String get planning_guideBaby_step3 => 'Adicione seu obstetra, sua maternidade e qualquer outra pessoa para quem você possa precisar ligar em Obstetra e maternidade.';

  @override
  String get planning_guideBaby_step4 => 'Percorra a lista Quarto do bebê conforme você deixa cada coisa pronta.';

  @override
  String get planning_guideBaby_step5 => 'Adicione nomes em Nomes de que gostamos e dê um coração aos que você ama.';

  @override
  String get planning_guideBaby_tip1 => 'Arrume a mala da maternidade algumas semanas antes da data prevista, para que ela esteja pronta se o bebê chegar antes.';

  @override
  String get planning_guideBaby_tip2 => 'Coloque primeiro a maternidade e o obstetra, para que você ou seu parceiro possam ligar com um toque quando chegar a hora.';

  @override
  String get planning_guideBaby_faq1Q => 'Meu parceiro pode ver os nomes que eu marco com coração?';

  @override
  String get planning_guideBaby_faq1A => 'Não, seus corações são privados, e um nome só aparece como amado quando vocês dois dão coração a ele.';

  @override
  String get planning_guideBaby_faq2Q => 'E se a data prevista mudar?';

  @override
  String get planning_guideBaby_faq2A => 'Toque na data prevista e altere, e a contagem regressiva muda junto.';

  @override
  String get planning_guideBaby_faq3Q => 'Posso adicionar coisas à mala da maternidade?';

  @override
  String get planning_guideBaby_faq3A => 'Sim, toque em Adicionar item no fim da lista, e você pode excluir o que não precisar.';

  @override
  String get planning_guideBaby_faq4Q => 'A data prevista vai aparecer no meu calendário?';

  @override
  String get planning_guideBaby_faq4A => 'Sim, a data prevista aparece na aba Calendário.';

  @override
  String get planning_guideFamily_title => 'Família';

  @override
  String get planning_guideFamily_heading => 'Como funciona planejar a sua família';

  @override
  String get planning_guideFamily_blocksTitle => 'Os blocos do seu plano de família';

  @override
  String get planning_guideFamily_note => 'Acompanhem num só lugar as consultas, as mensalidades e as atividades dos filhos, e para quem ligar.';

  @override
  String get planning_guideFamily_about => 'Família é para cuidar da vida em família juntos, como as consultas dos filhos, as mensalidades escolares e as atividades, e as pessoas para quem vocês ligam por causa delas.';

  @override
  String get planning_guideFamily_step1 => 'Toque em + e dê um título ao seu plano de família, como Este semestre.';

  @override
  String get planning_guideFamily_step2 => 'Marque a Lista dos filhos conforme avançam e adicione a ela as coisas de cada criança.';

  @override
  String get planning_guideFamily_step3 => 'Defina a próxima consulta, como a do médico ou do dentista, e ela aparece na aba Calendário.';

  @override
  String get planning_guideFamily_step4 => 'Adicione a escola, o médico, a babá e qualquer outra pessoa para quem vocês ligam em Quem ligar.';

  @override
  String get planning_guideFamily_tip1 => 'Comecem um plano de família novo a cada semestre, para que cada um guarde só o que está acontecendo agora.';

  @override
  String get planning_guideFamily_tip2 => 'Adicione um contato a uma tarefa, como Pagar a mensalidade da escola, para que a escola fique a um toque quando precisarem.';

  @override
  String get planning_guideFamily_faq1Q => 'Meu parceiro também pode adicionar?';

  @override
  String get planning_guideFamily_faq1A => 'Sim, os planos são compartilhados, então seu parceiro pode adicionar, alterar ou marcar coisas.';

  @override
  String get planning_guideFamily_faq2Q => 'Como ligo para alguém em Quem ligar?';

  @override
  String get planning_guideFamily_faq2A => 'Toque no botão de ligar ao lado do nome, ou toque no nome para mandar mensagem, e-mail ou salvar a pessoa no seu celular.';

  @override
  String get planning_guideFamily_faq3Q => 'Posso ter mais de uma consulta?';

  @override
  String get planning_guideFamily_faq3A => 'Sim, toque em Inserir e depois em Data para adicionar outra data, e cada uma aparece na aba Calendário.';

  @override
  String get planning_guideEveryday_title => 'Dia a dia';

  @override
  String get planning_guideEveryday_heading => 'Como funcionam seus planos do dia a dia';

  @override
  String get planning_guideEveryday_blocksTitle => 'Os blocos do seu plano do dia a dia';

  @override
  String get planning_guideEveryday_note => 'Uma página em branco para pequenas notas e coisas que vocês querem lembrar.';

  @override
  String get planning_guideEveryday_about => 'Dia a dia começa como uma página em branco, e você pode usá-la para qualquer coisa que não caiba em outra categoria.';

  @override
  String get planning_guideEveryday_step1 => 'Toque em + e dê um título ao seu plano do dia a dia.';

  @override
  String get planning_guideEveryday_step2 => 'Escreva direto na página.';

  @override
  String get planning_guideEveryday_step3 => 'Toque em Início para adicionar títulos, cores e listas.';

  @override
  String get planning_guideEveryday_step4 => 'Toque em Inserir para adicionar um bloco, como um checklist ou uma data, e ele vai para onde está o cursor.';

  @override
  String get planning_guideEveryday_tip1 => 'Comece só com palavras e adicione blocos quando precisar.';

  @override
  String get planning_guideEveryday_faq1Q => 'Posso adicionar um checklist depois?';

  @override
  String get planning_guideEveryday_faq1A => 'Sim, toque em Inserir e depois em Checklist, e ele vai para onde está o cursor.';

  @override
  String get planning_guideEveryday_faq2Q => 'Meu parceiro também pode escrever nele?';

  @override
  String get planning_guideEveryday_faq2A => 'Sim, os planos são compartilhados, então seu parceiro pode adicionar, alterar ou excluir coisas nele.';

  @override
  String get planning_guideEveryday_faq3Q => 'Posso guardar um plano sem excluí-lo?';

  @override
  String get planning_guideEveryday_faq3A => 'Sim, toque em Guardar com cuidado no menu do plano, e ele vai para Concluídos e arquivados, onde você pode abri-lo e tocar em Reabrir para trazê-lo de volta.';

  @override
  String get planning_guideGoals_title => 'Metas';

  @override
  String get planning_guideGoals_heading => 'Como funcionam suas metas';

  @override
  String get planning_guideGoals_blocksTitle => 'Os blocos do seu plano de meta';

  @override
  String get planning_guideGoals_note => 'Escolha algo para alcançar e acompanhe junto com seu parceiro.';

  @override
  String get planning_guideGoals_about => 'Metas ajuda você a buscar algo com seu parceiro, seja dinheiro, um número, uma lista de etapas ou um hábito.';

  @override
  String get planning_guideGoals_step1 => 'Quando você cria um plano de meta, aparece a pergunta do tipo, que pode ser Alcançar um valor, Alcançar um número, Concluir etapas ou Criar um hábito.';

  @override
  String get planning_guideGoals_step2 => 'Depois você escolhe uma data alvo, e as metas de dinheiro e de número também pedem um alvo, enquanto um hábito pergunta quantas vezes por semana.';

  @override
  String get planning_guideGoals_step3 => 'Cada vez que você colocar dinheiro ou um número rumo à meta, toque em Adicionar.';

  @override
  String get planning_guideGoals_step4 => 'Marque os itens em Etapas, e uma meta Concluir etapas avança a cada marcação.';

  @override
  String get planning_guideGoals_step5 => 'Escreva por que isso importa para você em Por que isso importa para nós.';

  @override
  String get planning_guideGoals_tip1 => 'Se você está criando um hábito, toque em Fiz hoje cada vez que fizer.';

  @override
  String get planning_guideGoals_tip2 => 'Olhe Progresso ao longo do tempo para ver como sua meta avançou.';

  @override
  String get planning_guideGoals_tip3 => 'Comece pequeno, porque um pequeno passo por semana ainda conta.';

  @override
  String get planning_guideGoals_faq1Q => 'Que tipos de meta existem?';

  @override
  String get planning_guideGoals_faq1A => 'Existem quatro tipos: Alcançar um valor, Alcançar um número, Concluir etapas e Criar um hábito.';

  @override
  String get planning_guideGoals_faq2Q => 'Posso mudar o tipo depois?';

  @override
  String get planning_guideGoals_faq2A => 'Sim, toque em Mudar tipo no menu da meta, mas depois que você adicionar algo, uma meta de dinheiro não pode trocar para número ou hábito.';

  @override
  String get planning_guideGoals_faq3Q => 'Mostra quem adicionou o quê?';

  @override
  String get planning_guideGoals_faq3A => 'Sim, cada lançamento mostra quem o adicionou e quando, e nada é somado por pessoa.';

  @override
  String get planning_guideGoals_faq4Q => 'O que acontece quando a meta é alcançada?';

  @override
  String get planning_guideGoals_faq4A => 'Você e seu parceiro veem uma pequena comemoração, uma vez cada, e um cartão Meta alcançada aparece então no topo do seu plano de meta.';

  @override
  String get planning_guideGoals_faq5Q => 'Posso adicionar um check-in semanal?';

  @override
  String get planning_guideGoals_faq5A => 'Sim, ative Check-in semanal no menu da meta, e então você e seu parceiro podem adicionar, cada um, uma linha e um sentimento, mas ele fica desativado até você ativá-lo.';

  @override
  String get planning_guideGoals_faq6Q => 'Posso desfazer um valor que adicionei?';

  @override
  String get planning_guideGoals_faq6A => 'Sim, deslize-o para a direita e toque em Desfazer se mudar de ideia.';

  @override
  String get planning_guideGroceries_title => 'Mercado';

  @override
  String get planning_guideGroceries_heading => 'Como funciona sua lista de mercado';

  @override
  String get planning_guideGroceries_blocksTitle => 'Os blocos da sua lista de mercado';

  @override
  String get planning_guideGroceries_note => 'Uma lista de compras que você divide com seu parceiro.';

  @override
  String get planning_guideGroceries_about => 'Mercado é uma lista de compras que você e seu parceiro dividem.';

  @override
  String get planning_guideGroceries_step1 => 'Quando você cria uma lista de mercado, aparece a pergunta do orçamento para as compras.';

  @override
  String get planning_guideGroceries_step2 => 'Adicione o que vocês precisam, e cada item vai para o seu corredor, como Hortifrúti ou Laticínios.';

  @override
  String get planning_guideGroceries_step3 => 'Toque num item para adicionar a quantidade e um preço, e a lista passa a mostrar um Total estimado.';

  @override
  String get planning_guideGroceries_step4 => 'Quando estiver no mercado, toque em Estou no mercado, e seu parceiro recebe uma mensagem perguntando o que adicionar.';

  @override
  String get planning_guideGroceries_step5 => 'Quando terminar, toque em Compras concluídas e digite quanto deu.';

  @override
  String get planning_guideGroceries_tip1 => 'Se um item estiver no corredor errado, toque nele e escolha o corredor, e a lista lembra na próxima vez.';

  @override
  String get planning_guideGroceries_tip2 => 'Se vocês costumam comprar as mesmas coisas, abra Comprados antes e toque em Adicionar de novo.';

  @override
  String get planning_guideGroceries_faq1Q => 'O que meu parceiro recebe quando estou no mercado?';

  @override
  String get planning_guideGroceries_faq1A => 'Ele recebe uma mensagem perguntando se há algo a adicionar, e o que ele adicionar aparece na sua visão de compras, marcado como Novo.';

  @override
  String get planning_guideGroceries_faq2Q => 'Posso desmarcar algo que marquei por engano?';

  @override
  String get planning_guideGroceries_faq2A => 'Sim, na visão de compras, toque no item de novo.';

  @override
  String get planning_guideGroceries_faq3Q => 'De onde vêm os corredores?';

  @override
  String get planning_guideGroceries_faq3A => 'O app escolhe um a partir do nome do item, como Hortifrúti ou Laticínios, e o que ele não reconhece vai para Outros.';

  @override
  String get planning_guideGroceries_faq4Q => 'Posso registrar o que gastei?';

  @override
  String get planning_guideGroceries_faq4A => 'Sim, ative Registrar como despesa compartilhada em Compras concluídas, e o valor vai para Casa e contas, se vocês tiverem esse plano, e se não tiverem, vai para as despesas da sua lista de mercado.';

  @override
  String get planning_guideGroceries_faq5Q => 'Posso dar o preço de um item por quilo?';

  @override
  String get planning_guideGroceries_faq5A => 'Sim, escolha uma unidade, como kg ou pacote, e o preço passa a ser por unidade.';

  @override
  String get planning_guideHomeBills_title => 'Casa e contas';

  @override
  String get planning_guideHomeBills_heading => 'Como funciona planejar sua casa e suas contas';

  @override
  String get planning_guideHomeBills_blocksTitle => 'Os blocos do seu plano de casa e contas';

  @override
  String get planning_guideHomeBills_note => 'Acompanhem as contas que vocês dividem a cada mês.';

  @override
  String get planning_guideHomeBills_about => 'Casa e contas reúne as contas da casa num só lugar, para vocês verem o que vence, o que está pago e o que falta.';

  @override
  String get planning_guideHomeBills_step1 => 'Quando você cria um plano de casa e contas, aparece a pergunta do orçamento mensal.';

  @override
  String get planning_guideHomeBills_step2 => 'Contas começa com Aluguel, Luz, Água, Internet e TV, e você toca numa conta para adicionar o valor.';

  @override
  String get planning_guideHomeBills_step3 => 'Dê um vencimento a cada conta, e ela passa a aparecer na aba Calendário.';

  @override
  String get planning_guideHomeBills_step4 => 'Quando você pagar uma conta, deslize-a para a esquerda para marcá-la como paga.';

  @override
  String get planning_guideHomeBills_step5 => 'Toque em Adicionar despesa para qualquer outra conta.';

  @override
  String get planning_guideHomeBills_tip1 => 'Dê um vencimento a cada conta, e você recebe um lembrete no dia anterior ao vencimento.';

  @override
  String get planning_guideHomeBills_tip2 => 'Toque em Dividir custos no menu do plano para dividir os custos, e você pode dividir cada linha igualmente ou por um valor.';

  @override
  String get planning_guideHomeBills_tip3 => 'Você também pode dividir uma linha por uma porcentagem.';

  @override
  String get planning_guideHomeBills_faq1Q => 'Uma conta se repete?';

  @override
  String get planning_guideHomeBills_faq1A => 'Sim, uma conta com vencimento se repete todo mês aqui, e depois que você a paga, ela passa para o próximo vencimento.';

  @override
  String get planning_guideHomeBills_faq2Q => 'Uma conta pode se repetir a cada 3 meses ou todo ano?';

  @override
  String get planning_guideHomeBills_faq2A => 'Sim, abra a conta e escolha uma opção em Repete.';

  @override
  String get planning_guideHomeBills_faq3Q => 'Marquei uma conta como paga por engano, dá para desfazer?';

  @override
  String get planning_guideHomeBills_faq3A => 'Sim, deslize-a para a esquerda de novo logo depois para marcá-la como não paga.';

  @override
  String get planning_guideHomeBills_faq4Q => 'Vou receber um lembrete?';

  @override
  String get planning_guideHomeBills_faq4A => 'Sim, ele chega na manhã do dia anterior ao vencimento de uma conta.';

  @override
  String get planning_guideHomeBills_faq5Q => 'O que é uma recarga?';

  @override
  String get planning_guideHomeBills_faq5A => 'Uma recarga é para o que você paga adiantado, como luz ou dados, então não tem vencimento, e você a desliza para a esquerda para recarregar e diz quanto e quem pagou.';

  @override
  String get planning_guideHomeBills_faq6Q => 'Onde posso guardar o número do nosso senhorio ou de um encanador?';

  @override
  String get planning_guideHomeBills_faq6A => 'Adicione-os em Números úteis no seu plano de casa e contas, e você ou seu parceiro poderão ligar ou mandar mensagem com um toque.';

  @override
  String get planning_guideNotes_title => 'Notas';

  @override
  String get planning_guideNotes_heading => 'Como funcionam suas notas';

  @override
  String get planning_guideNotes_blocksTitle => 'Os blocos da sua nota';

  @override
  String get planning_guideNotes_note => 'Uma página em branco para escrever, com espaço para adicionar mais quando precisar.';

  @override
  String get planning_guideNotes_about => 'Notas é uma página em branco compartilhada, onde você escreve o que quiser e adiciona blocos quando precisar.';

  @override
  String get planning_guideNotes_step1 => 'Toque em + para começar uma nota nova.';

  @override
  String get planning_guideNotes_step2 => 'Escreva direto na página.';

  @override
  String get planning_guideNotes_step3 => 'Toque em Início para adicionar títulos, cores e listas.';

  @override
  String get planning_guideNotes_step4 => 'Toque em Inserir para adicionar um checklist, uma tabela, uma data ou mais, e ele vai para onde está o cursor.';

  @override
  String get planning_guideNotes_tip1 => 'Adicione blocos só quando precisar, porque uma página em branco está ótima.';

  @override
  String get planning_guideNotes_tip2 => 'Seu parceiro também pode adicionar às suas notas.';

  @override
  String get planning_guideNotes_faq1Q => 'Meu parceiro pode alterar minha nota?';

  @override
  String get planning_guideNotes_faq1A => 'Sim, as notas são compartilhadas, então seu parceiro pode adicionar, alterar ou excluir coisas nela.';

  @override
  String get planning_guideNotes_faq2Q => 'Posso adicionar um checklist ou uma foto?';

  @override
  String get planning_guideNotes_faq2A => 'Sim, toque em Inserir e depois em Checklist ou Fotos.';

  @override
  String get planning_guideNotes_faq3Q => 'Quantas fotos um bloco Fotos comporta?';

  @override
  String get planning_guideNotes_faq3A => 'Ele comporta até 10.';

  @override
  String get planning_guideNotes_faq4Q => 'Excluí uma nota por engano, dá para recuperar?';

  @override
  String get planning_guideNotes_faq4A => 'Sim, toque em Desfazer logo depois de deslizá-la para longe.';

  @override
  String get planning_guideTodos_title => 'Tarefas';

  @override
  String get planning_guideTodos_heading => 'Como funcionam suas tarefas';

  @override
  String get planning_guideTodos_blocksTitle => 'Os blocos da sua lista de tarefas';

  @override
  String get planning_guideTodos_note => 'Uma lista curta de coisas para fazer nesta semana.';

  @override
  String get planning_guideTodos_about => 'Tarefas é uma lista curta de coisas para fazer, e os itens dela também aparecem na lista de Tarefas na página Planejamento.';

  @override
  String get planning_guideTodos_step1 => 'Quando você cria uma lista de tarefas, ela começa com 3 a 5 tarefas escolhidas a partir das suas respostas em Sobre nós.';

  @override
  String get planning_guideTodos_step2 => 'Toque num item para dar a ele um vencimento ou dizer quem é o responsável.';

  @override
  String get planning_guideTodos_step3 => 'Você também pode dar a ele um lembrete ou uma repetição.';

  @override
  String get planning_guideTodos_step4 => 'Marque um item quando estiver feito e deslize-o para a direita para removê-lo.';

  @override
  String get planning_guideTodos_step5 => 'Na página Planejamento, toque em Ver tudo em Tarefas para ver todas as tarefas.';

  @override
  String get planning_guideTodos_tip1 => 'Diga quem é o responsável por um item, e só essa pessoa recebe o lembrete dele.';

  @override
  String get planning_guideTodos_tip2 => 'Remova as tarefas iniciais que não servem para vocês deslizando-as para a direita.';

  @override
  String get planning_guideTodos_faq1Q => 'Onde vejo todas as minhas tarefas?';

  @override
  String get planning_guideTodos_faq1A => 'Na página Planejamento, toque em Ver tudo em Tarefas, que lista os itens abertos que têm vencimento ou alguém responsável, e as contas com vencimento também aparecem lá.';

  @override
  String get planning_guideTodos_faq2Q => 'Um item da minha lista de tarefas precisa de uma data para aparecer lá?';

  @override
  String get planning_guideTodos_faq2A => 'Não, todo item aberto de uma lista de tarefas aparece na lista.';

  @override
  String get planning_guideTodos_faq3Q => 'Quando os lembretes chegam?';

  @override
  String get planning_guideTodos_faq3A => 'Eles chegam na manhã em que uma tarefa vence, e a pessoa responsável recebe um, mas se ninguém for responsável, você e seu parceiro recebem um cada.';

  @override
  String get planning_guideTodos_faq4Q => 'Vou ser lembrado de novo se estiver atrasado?';

  @override
  String get planning_guideTodos_faq4A => 'Uma vez, porque uma tarefa atrasada recebe mais um lembrete em até uma semana, e depois disso não é lembrada de novo.';

  @override
  String get planning_guideTodos_faq5Q => 'E se ninguém pegou um item?';

  @override
  String get planning_guideTodos_faq5A => 'Se ele vence em até uma semana, aparece em Esperando você na aba Calendário.';

  @override
  String get planning_guideTodos_faq6Q => 'Posso desativar os lembretes?';

  @override
  String get planning_guideTodos_faq6A => 'Sim, vá em Configurações, depois em Notificações, e desative Lembretes de tarefas.';

  @override
  String get planning_guideTrips_title => 'Viagens';

  @override
  String get planning_guideTrips_heading => 'Como funciona planejar uma viagem';

  @override
  String get planning_guideTrips_blocksTitle => 'Os blocos do seu plano de viagem';

  @override
  String get planning_guideTrips_note => 'Planejem uma viagem com as datas, os lugares, os custos e o que levar.';

  @override
  String get planning_guideTrips_about => 'Viagens reúne tudo de uma viagem num só plano, incluindo as datas, os lugares, os custos e a lista de bagagem.';

  @override
  String get planning_guideTrips_step1 => 'Quando você cria um plano de viagem, aparece a pergunta se vocês já sabem as datas, e você também pode dizer para onde vão.';

  @override
  String get planning_guideTrips_step2 => 'Depois de criar seu plano de viagem, adicione fotos à Capa para que apareçam no topo.';

  @override
  String get planning_guideTrips_step3 => 'Se vocês ainda não têm datas, toque em Sugerir datas em Escolher datas e depois toque em Funciona para mim nas que você pode.';

  @override
  String get planning_guideTrips_step4 => 'Adicione o que a viagem custa em Despesas, que começa com Passagens e Hospedagem.';

  @override
  String get planning_guideTrips_step5 => 'Planeje cada dia no Roteiro e marque a Lista de bagagem antes de ir.';

  @override
  String get planning_guideTrips_tip1 => 'Quando sua viagem tiver as datas, o Roteiro mostra cada dia da viagem.';

  @override
  String get planning_guideTrips_tip2 => 'Toque em Adicionar a este dia para adicionar um plano a esse dia.';

  @override
  String get planning_guideTrips_tip3 => 'Adicione seu hotel, seu motorista ou seu guia em Contatos da viagem, para que você ou seu parceiro possam ligar ou mandar mensagem a partir do plano da viagem com um toque.';

  @override
  String get planning_guideTrips_faq1Q => 'E se eu ainda não souber as datas?';

  @override
  String get planning_guideTrips_faq1A => 'Toque em Ainda não, e seu plano de viagem mantém Escolher datas para você escolher as datas depois.';

  @override
  String get planning_guideTrips_faq2Q => 'Por que não há Escolher datas?';

  @override
  String get planning_guideTrips_faq2A => 'Você informou as datas ao criar seu plano de viagem, então elas estão em Datas e não há nada para escolher.';

  @override
  String get planning_guideTrips_faq3Q => 'Meu parceiro também pode escolher datas?';

  @override
  String get planning_guideTrips_faq3A => 'Sim, cada um toca em Funciona para mim nas datas que pode, e quando os dois escolherem a mesma, toque em Confirmar e ela se torna a data do seu plano de viagem.';

  @override
  String get planning_guideTrips_faq4Q => 'O roteiro agrupa as coisas por dia?';

  @override
  String get planning_guideTrips_faq4A => 'Sim, as linhas ficam sob o dia delas e as linhas sem dia ficam no final, e quando a viagem tem as datas, os dias vazios também aparecem, para viagens de até 31 dias.';

  @override
  String get planning_guideTrips_faq5Q => 'Minha viagem aparece no calendário e no mapa?';

  @override
  String get planning_guideTrips_faq5A => 'Sim, as datas da viagem aparecem na aba Calendário, e uma viagem com um Destino aparece como um marcador na aba Mapa.';

  @override
  String get planning_guideTrips_faq6Q => 'Minhas fotos mantêm a localização?';

  @override
  String get planning_guideTrips_faq6A => 'Não, os dados de localização são removidos antes de as fotos serem salvas.';

  @override
  String get planning_guideWishlist_title => 'Lista de desejos';

  @override
  String get planning_guideWishlist_heading => 'Como funciona sua lista de desejos';

  @override
  String get planning_guideWishlist_blocksTitle => 'Os blocos da sua lista de desejos';

  @override
  String get planning_guideWishlist_note => 'Compartilhe o que você adoraria ganhar, para facilitar a escolha de presentes.';

  @override
  String get planning_guideWishlist_about => 'Lista de desejos é um lugar para o que você adoraria ter e para ideias de presente para seu parceiro.';

  @override
  String get planning_guideWishlist_step1 => 'Quando você cria uma lista de desejos, aparece a pergunta do seu orçamento para presentes.';

  @override
  String get planning_guideWishlist_step2 => 'Toque em Adicionar um desejo, dê um nome a ele e adicione um link, um preço ou notas, se quiser.';

  @override
  String get planning_guideWishlist_step3 => 'Quando você planejar comprar um dos desejos do seu parceiro, toque em Eu compro, e seu parceiro não verá isso.';

  @override
  String get planning_guideWishlist_step4 => 'Guarde ideias de presente para seu parceiro com Adicionar uma ideia, que só você pode ver.';

  @override
  String get planning_guideWishlist_step5 => 'Se você comprou um dos seus próprios desejos, toque em Eu comprei.';

  @override
  String get planning_guideWishlist_tip1 => 'Adicione um link a um desejo, e ele pode mostrar uma imagem do item.';

  @override
  String get planning_guideWishlist_tip2 => 'Ative Mais desejado nos desejos que você mais quer, e eles mostram uma estrela.';

  @override
  String get planning_guideWishlist_faq1Q => 'Meu parceiro vai saber que vou dar um presente?';

  @override
  String get planning_guideWishlist_faq1A => 'Não, seu parceiro não vê que alguém vai comprar aquilo.';

  @override
  String get planning_guideWishlist_faq2Q => 'Como meu parceiro descobre que eu dei?';

  @override
  String get planning_guideWishlist_faq2A => 'Abra o menu do desejo e toque em Marcar como dado, e seu parceiro então vê como Recebido.';

  @override
  String get planning_guideWishlist_faq3Q => 'E se meu parceiro remover um desejo que eu ia comprar?';

  @override
  String get planning_guideWishlist_faq3A => 'Ele vai para as suas Ideias, e você também vê uma nota curta sobre isso.';

  @override
  String get planning_guideWishlist_faq4Q => 'Meu parceiro pode ver minhas Ideias?';

  @override
  String get planning_guideWishlist_faq4A => 'Não, só você pode vê-las.';

  @override
  String get planning_guideWishlist_faq5Q => 'Comprei meu próprio desejo, o que faço?';

  @override
  String get planning_guideWishlist_faq5A => 'Toque em Eu comprei, e ele vai para o final, marcado como Comprado, para seu parceiro ver que você comprou e ninguém comprar duas vezes, e se mudar de ideia, toque em Ainda não no menu do desejo.';

  @override
  String get planning_guideWishlist_faq6Q => 'O que é Nossos: a definir?';

  @override
  String get planning_guideWishlist_faq6A => 'Os desejos que ainda não são de ninguém ficam ali, e você pode mover cada um para Meus desejos ou para os desejos do seu parceiro.';

  @override
  String planning_progressStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etapas',
      one: '$count etapa',
    );
    return '$_temp0';
  }

  @override
  String get planning_progressPaceFirstStepLead => 'Marque uma primeira etapa';

  @override
  String get planning_progressPaceFirstAmountLead => 'Adicione um primeiro valor';

  @override
  String get planning_progressPaceFirstRest => 'para ver seu ritmo';

  @override
  String get planning_progressPaceOverdueLead => 'A data já passou';

  @override
  String get planning_progressPaceOverdueRest => 'escolha uma nova quando estiver pronto';

  @override
  String get planning_progressPaceTodayLead => 'A data é hoje';

  @override
  String planning_progressPaceTodayRest(String amount) {
    return 'faltam $amount';
  }

  @override
  String get planning_progressPaceOnTrackLead => 'No caminho certo';

  @override
  String planning_progressPaceOnTrackRest(String date) {
    return 'para $date';
  }

  @override
  String get planning_progressPaceAheadLead => 'Adiantado no ritmo';

  @override
  String planning_progressPaceAheadRest(String date) {
    return 'pronto até $date neste ritmo';
  }

  @override
  String get planning_progressPaceBehindLead => 'Um pouco atrasado';

  @override
  String planning_progressPaceBehindDayRest(String amount) {
    return 'cerca de $amount por dia levariam vocês lá';
  }

  @override
  String planning_progressPaceBehindWeekRest(String amount) {
    return 'cerca de $amount por semana levariam vocês lá';
  }

  @override
  String get planning_progressKindMoneyTitle => 'Alcançar um valor';

  @override
  String get planning_progressKindMoneySubtitle => 'Adicione dinheiro rumo a um alvo';

  @override
  String get planning_progressKindCountTitle => 'Alcançar um número';

  @override
  String get planning_progressKindCountSubtitle => 'Treinos, livros, qualquer coisa que você conte';

  @override
  String get planning_progressKindChecklistTitle => 'Concluir etapas';

  @override
  String get planning_progressKindChecklistSubtitle => 'Vai enchendo conforme o checklist deste plano é marcado';

  @override
  String get planning_progressKindHabitTitle => 'Criar um hábito';

  @override
  String get planning_progressKindHabitSubtitle => 'Algumas vezes por semana, do zero toda segunda-feira';

  @override
  String get planning_progressKindPickerTitle => 'Que tipo de meta?';

  @override
  String get planning_progressTimesAWeek => 'Vezes por semana';

  @override
  String get planning_progressPartnerChangedProgress => 'Seu parceiro acabou de alterar o progresso. Mostrando o dele.';

  @override
  String get planning_progressPartnerChangedTarget => 'Seu parceiro acabou de alterar o alvo. Mostrando o dele.';

  @override
  String get planning_progressKindCantHold => 'Esse tipo não comporta o que já foi adicionado.';

  @override
  String get planning_progressWhoYou => 'Você';

  @override
  String get planning_progressWhoSomeone => 'Alguém';

  @override
  String get planning_progressToday => 'Hoje';

  @override
  String get planning_progressYesterday => 'Ontem';

  @override
  String get planning_progressAddTitle => 'Adicionar à meta';

  @override
  String get planning_progressAmount => 'Valor';

  @override
  String get planning_progressAdd => 'Adicionar';

  @override
  String get planning_progressDeductTitle => 'Deduzir da meta';

  @override
  String get planning_progressDeduct => 'Deduzir';

  @override
  String get planning_progressDeductNoteHint => 'Para que foi';

  @override
  String get planning_progressNoteHintDefault => 'Dinheiro de aniversário';

  @override
  String get planning_progressNoteLabel => 'Nota (opcional)';

  @override
  String planning_progressInGoal(String amount) {
    return '$amount nesta meta';
  }

  @override
  String get planning_progressChangeTargetTitle => 'Alterar o alvo';

  @override
  String get planning_progressSetTargetTitle => 'Definir o alvo';

  @override
  String get planning_progressTargetLabel => 'Alvo';

  @override
  String get planning_progressTrackTitle => 'Acompanhar';

  @override
  String get planning_progressChecklistDefault => 'Checklist';

  @override
  String get planning_progressNoStepsYet => 'Nenhuma etapa ainda';

  @override
  String get planning_progressRemoved => 'Removido';

  @override
  String get planning_progressCountedAlready => 'Esse dia já foi contado';

  @override
  String planning_progressCountedAlreadyBy(String name) {
    return '$name já contou esse dia';
  }

  @override
  String get planning_progressWhichDay => 'Qual dia?';

  @override
  String get planning_progressAlreadyCounted => 'Já contado';

  @override
  String planning_progressThisWeek(int count) {
    return '$count nesta semana';
  }

  @override
  String planning_progressThisWeekOf(int count, int per) {
    return '$count de $per nesta semana';
  }

  @override
  String get planning_progressThisWeekSuffix => 'nesta semana';

  @override
  String planning_progressThisWeekOfSuffix(int per) {
    return 'de $per nesta semana';
  }

  @override
  String get planning_progressWeekDone => 'A semana está feita';

  @override
  String get planning_progressCountedToday => 'Contado hoje';

  @override
  String get planning_progressDidItToday => 'Fiz hoje';

  @override
  String get planning_progressAnotherDay => 'Outro dia';

  @override
  String get planning_progressLatest60 => 'Mostrando os 60 mais recentes';

  @override
  String get planning_progressRowCounted => 'Contado';

  @override
  String get planning_progressRowDeducted => 'Deduzido';

  @override
  String get planning_progressRowAdded => 'Adicionado';

  @override
  String planning_progressSemCounted(String who, String when) {
    return 'Contado, adicionado por $who, $when';
  }

  @override
  String planning_progressSemDeducted(String amount, String who, String when) {
    return '$amount deduzido por $who, $when';
  }

  @override
  String planning_progressSemAdded(String amount, String who, String when) {
    return '$amount, adicionado por $who, $when';
  }

  @override
  String get planning_progressAddStepsPrompt => 'Adicione etapas a um checklist deste plano';

  @override
  String planning_progressStepsDone(int done, int total) {
    return '$done de $total concluídas';
  }

  @override
  String planning_progressSoFar(String amount) {
    return '$amount até agora';
  }

  @override
  String get planning_progressSoFarSuffix => 'até agora';

  @override
  String planning_progressAmountOf(String current, String target) {
    return '$current de $target';
  }

  @override
  String planning_progressSemSummary(String summary, int percent) {
    return '$summary, $percent por cento';
  }

  @override
  String get planning_progressDefaultTitle => 'Progresso';

  @override
  String get planning_progressReached => 'Alcançado 🎉';

  @override
  String planning_progressFollowsTitle(String name) {
    return 'Acompanha o seu checklist $name';
  }

  @override
  String planning_progressFollowsBody(String name) {
    return 'Cada item que você marca em $name conta como uma etapa rumo a esta meta.';
  }

  @override
  String planning_progressFollowsBodyChoose(String name) {
    return 'Cada item que você marca em $name conta como uma etapa rumo a esta meta. Toque para acompanhar outro checklist.';
  }

  @override
  String planning_progressFollowsSem(String title, String body) {
    return '$title. $body';
  }

  @override
  String get planning_progressSetTarget => 'Definir alvo';

  @override
  String get planning_progressChangeTarget => 'Alterar alvo';

  @override
  String planning_progressDaySemCounted(String weekday) {
    return '$weekday, contado';
  }

  @override
  String planning_progressDaySemNotYet(String weekday) {
    return '$weekday, ainda não';
  }

  @override
  String get planning_progressOverTime => 'Progresso ao longo do tempo';

  @override
  String get planning_progressCheckinTitle => 'Como está indo?';

  @override
  String get planning_progressCheckinBody => 'Adicione uma linha desta semana';

  @override
  String get planning_progressCheckinNotThisWeek => 'Não esta semana';

  @override
  String get planning_progressStoryTitle => 'Como tem sido';

  @override
  String planning_progressWeekOf(String date) {
    return 'Semana de $date';
  }

  @override
  String get planning_progressShowAll => 'Mostrar tudo';

  @override
  String get planning_guideSectionAbout => 'Para que serve';

  @override
  String get planning_guideSectionSteps => 'Como usar';

  @override
  String get planning_guideSectionTips => 'Dicas';

  @override
  String planning_contactShareSent(String name, String chatName) {
    return '$name foi enviado para $chatName.';
  }

  @override
  String get planning_contactShareContactFailed => 'Sua conversa não está disponível agora, então o contato não foi enviado.';

  @override
  String get planning_contactSharePlanFailed => 'Sua conversa não está disponível agora, então o plano não foi enviado.';

  @override
  String get planning_contactShareSendInChat => 'Enviar na conversa';

  @override
  String get planning_uiItemChanged => 'Seu parceiro acabou de alterar este item. Mostrando o dele.';

  @override
  String get planning_uiSummaryStart => 'Comecem a planejar juntos';

  @override
  String planning_uiSummaryOverdue(String title) {
    return '$title estava para vencer';
  }

  @override
  String planning_uiSummaryOverdueOn(String title, String date) {
    return '$title estava para $date';
  }

  @override
  String get planning_uiPickDate => 'Escolher uma data';

  @override
  String get planning_uiCouldNotLoad => 'Não foi possível carregar isto';

  @override
  String get planning_uiClosed => 'O Planejamento está fechado';

  @override
  String get planning_uiNewFromPartner => 'Novidade do seu parceiro';

  @override
  String get planning_uiUrlHint => 'Digite um endereço da web, como airbnb.com/rooms/1';

  @override
  String get planning_uiMemberPartner => 'Parceiro';

  @override
  String get planning_uiMemberSomeone => 'Alguém';

  @override
  String get planning_uiUnavailable => 'Planejamento indisponível.';

  @override
  String planning_tableRowTitle(int n) {
    return 'Linha $n';
  }

  @override
  String get planning_tablePartnerChangedRow => 'Seu parceiro acabou de alterar esta linha. Mostrando a versão do seu parceiro.';

  @override
  String get planning_tableRowRemoved => 'Linha removida';

  @override
  String get planning_tableUndo => 'Desfazer';

  @override
  String get planning_tableAddContactTitle => 'Adicionar um contato';

  @override
  String get planning_tableAddContactSave => 'Adicionar';

  @override
  String get planning_tableEditContact => 'Editar contato';

  @override
  String get planning_tableRemoveContactFromRow => 'Remover desta linha';

  @override
  String planning_tableContactRemovedSnack(String name) {
    return '$name removido desta linha';
  }

  @override
  String planning_tableAddContactTooltip(String column) {
    return 'Adicionar um contato a $column';
  }

  @override
  String get planning_tableYes => 'Sim';

  @override
  String get planning_tableNo => 'Não';

  @override
  String get planning_tableAddToDay => 'Adicionar a este dia';

  @override
  String get planning_tableTotal => 'Total';

  @override
  String planning_tableFilterChipSemantics(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas',
      one: '1 linha',
    );
    return '$label, $_temp0, filtro';
  }

  @override
  String get planning_tableDefaultTitle => 'Tabela';

  @override
  String get planning_tableEditColumnsTooltip => 'Editar colunas';

  @override
  String get planning_tableSearchRows => 'Buscar linhas';

  @override
  String get planning_tableNoRowsMatch => 'Nenhuma linha corresponde';

  @override
  String planning_tableShowMore(int shown, int total) {
    return 'Mostrar mais $shown de $total';
  }

  @override
  String get planning_tableTotalsForAllRows => 'Os totais valem para todas as linhas';

  @override
  String planning_tableTotalOfAll(String amount) {
    return 'Total geral: $amount';
  }

  @override
  String get planning_tableAddRow => 'Adicionar linha';

  @override
  String get planning_tableEnterNumber => 'Digite um número';

  @override
  String get planning_tableEnterAmount => 'Digite um valor como 500';

  @override
  String get planning_tableNoAnswer => 'Sem resposta';

  @override
  String get planning_tableNoDate => 'Sem data';

  @override
  String planning_tableClearField(String column) {
    return 'Limpar $column';
  }

  @override
  String get planning_tableMe => 'Eu';

  @override
  String get planning_tablePartner => 'Parceiro';

  @override
  String planning_tableRemovedOption(String option) {
    return '$option (removida)';
  }

  @override
  String planning_tableColumnN(int n) {
    return 'Coluna $n';
  }

  @override
  String get planning_tableGroupByDay => 'Agrupar por dia';

  @override
  String planning_tableOptionN(int n) {
    return 'Opção $n';
  }

  @override
  String get planning_tableOptionInUse => 'Em uso';

  @override
  String get planning_tableRemoveOption => 'Remover opção';

  @override
  String get planning_tableAddOption => 'Adicionar opção';

  @override
  String get planning_tableTypeText => 'Texto';

  @override
  String get planning_tableTypeNumber => 'Número';

  @override
  String get planning_tableTypeMoney => 'Dinheiro';

  @override
  String get planning_tableTypeDate => 'Data';

  @override
  String get planning_tableTypeYesNo => 'Sim / não';

  @override
  String get planning_tableTypePerson => 'Pessoa';

  @override
  String get planning_tableTypeChoice => 'Escolha';

  @override
  String get planning_tableTypeContact => 'Contato';

  @override
  String get planning_tableOptionsNameEvery => 'Dê nome a todas as opções em uso';

  @override
  String get planning_tableOptionsAddOne => 'Adicione pelo menos uma opção';

  @override
  String get planning_tableOptionsDiffer => 'As opções devem ser diferentes';

  @override
  String get planning_tableNameColumn => 'Dê um nome a esta coluna';

  @override
  String get planning_tableRemoveColumn => 'Remover coluna';

  @override
  String planning_tableMaxContactColumns(int max) {
    return 'Uma tabela pode ter até $max colunas de Contato.';
  }

  @override
  String get planning_tableAddColumn => 'Adicionar coluna';

  @override
  String get planning_infoMemoriesNote => 'Guarde aqui os momentos deste encontro: as fotos e os vídeos que vocês fizeram juntos. Já compartilharam online? É só adicionar o link. Vocês podem achar este encontro de novo no calendário e no mapa.';

  @override
  String get planning_infoIdeaLinkNote => 'Viu um encontro assim na internet? Adicione o link da publicação, do vídeo ou da foto que deu a ideia, para os dois poderem rever enquanto planejam.';

  @override
  String get planning_notesReadMore => 'Ler mais';

  @override
  String planning_notesReadMoreSemantics(String title) {
    return 'Ler mais: $title';
  }

  @override
  String get planning_metaHandBackTitle => 'Devolver';

  @override
  String get planning_metaHandBackLabel => 'Uma nota (opcional)';

  @override
  String get planning_metaHandBackHint => 'Semana corrida';

  @override
  String planning_metaDue(String date) {
    return 'Para $date';
  }

  @override
  String planning_metaRepeatsTurnsSemantics(String turn) {
    return 'Repete, alternando, $turn';
  }

  @override
  String get planning_metaRepeats => 'Repete';

  @override
  String get planning_metaHasNotes => 'Tem notas';

  @override
  String planning_metaContactSemantics(String name) {
    return 'Contato: $name';
  }

  @override
  String planning_metaStepsDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total etapas concluídas',
      one: '$done de $total etapa concluída',
    );
    return '$_temp0';
  }

  @override
  String planning_metaTickedThis(String name) {
    return '$name marcou isto';
  }

  @override
  String planning_metaSentHeart(String name) {
    return '$name enviou um coração';
  }

  @override
  String planning_metaAsked(String name) {
    return 'Pedido a $name';
  }

  @override
  String planning_metaHandedBack(String name) {
    return '$name devolveu isto';
  }

  @override
  String planning_metaHandedBackNote(String name, String note) {
    return '$name devolveu isto: $note';
  }

  @override
  String planning_metaAskedYou(String name) {
    return '$name pediu isto a você';
  }

  @override
  String get planning_metaHandBack => 'Devolver';

  @override
  String get planning_metaHeartSent => 'Coração enviado';

  @override
  String get planning_metaSendHeart => 'Enviar um coração';

  @override
  String get planning_recentPinned => 'Fixado';

  @override
  String get planning_recentTitle => 'Recentes';

  @override
  String get planning_recentSeeAll => 'Ver tudo';

  @override
  String get planning_searchHint => 'Buscar nos seus planos';

  @override
  String get planning_searchPromptTitle => 'Buscar no seu diário do casal';

  @override
  String get planning_searchPromptSubtitle => 'Encontre palavras nos seus planos: títulos, notas e itens de lista. Precisa de conexão.';

  @override
  String get planning_searchFailedSubtitle => 'Seus planos continuam aqui quando você limpar a busca.';

  @override
  String get planning_snoozeTitle => 'Lembrar de novo';

  @override
  String get planning_snoozeNotNow => 'Agora não';

  @override
  String get planning_snoozeInHour => 'Em 1 hora';

  @override
  String get planning_snoozeTomorrow => 'Amanhã de manhã';

  @override
  String planning_spendSemantics(String currency) {
    return 'Detalhamento de gastos em $currency';
  }

  @override
  String get planning_spendPaid => 'Pago';

  @override
  String get planning_spendUnpaid => 'Ainda não pago';

  @override
  String get planning_spendCounted => 'Contado';

  @override
  String get planning_spendLeft => 'Restante no orçamento';

  @override
  String get planning_guideAboutSubtitle => 'Para que serve';

  @override
  String get planning_guideStepsTitle => 'Como usar';

  @override
  String planning_guideBlocksTitle(String thing) {
    return 'Os blocos do seu $thing';
  }

  @override
  String get planning_guideTipsTitle => 'Dicas';

  @override
  String get planning_skeletonLoadingPlans => 'Carregando planos';

  @override
  String get planning_coverRename => 'Renomear';

  @override
  String get planning_coverRenameLabel => 'Título';

  @override
  String get planning_coverChangeKindHint => 'Mudar o tipo de evento';

  @override
  String get planning_coverKindPrompt => 'Que tipo de evento?';

  @override
  String get planning_entryPin => 'Fixar';

  @override
  String get planning_entryUnpin => 'Desafixar';

  @override
  String get planning_entryDelete => 'Excluir';

  @override
  String get planning_entrySendInChat => 'Enviar na conversa';

  @override
  String planning_entryDeleted(String title) {
    return '$title excluído';
  }

  @override
  String get planning_entryUndo => 'Desfazer';

  @override
  String get planning_ribbonHighlightNone => 'Sem destaque';

  @override
  String get planning_ribbonTextColourDefault => 'Cor de texto padrão';

  @override
  String planning_ribbonHighlightToken(String color) {
    return 'Destaque $color';
  }

  @override
  String planning_ribbonTextToken(String color) {
    return 'Texto $color';
  }

  @override
  String get planning_ribbonColorYellow => 'amarelo';

  @override
  String get planning_ribbonColorGreen => 'verde';

  @override
  String get planning_ribbonColorBlue => 'azul';

  @override
  String get planning_ribbonColorPink => 'rosa';

  @override
  String get planning_ribbonColorPurple => 'roxo';

  @override
  String get planning_ribbonParagraphStyle => 'Estilo do parágrafo';

  @override
  String get planning_ribbonNormalText => 'Texto normal';

  @override
  String planning_ribbonHeadingLevel(int level) {
    return 'Título $level';
  }

  @override
  String get planning_ribbonHeadingsOwnSize => 'Os títulos têm tamanho próprio. Escolha Texto normal em Título para mudar o tamanho.';

  @override
  String get planning_ribbonTextSize => 'Tamanho do texto';

  @override
  String get planning_ribbonSizeSmall => 'Pequeno';

  @override
  String get planning_ribbonSizeNormal => 'Normal';

  @override
  String get planning_ribbonSizeLarge => 'Grande';

  @override
  String get planning_ribbonSizeHuge => 'Enorme';

  @override
  String get planning_ribbonTapIntoText => 'Toque num texto para formatá-lo';

  @override
  String get planning_ribbonHeading => 'Título';

  @override
  String get planning_ribbonHighlight => 'Destaque';

  @override
  String get planning_ribbonTextColour => 'Cor do texto';

  @override
  String get planning_ribbonHome => 'Início';

  @override
  String get planning_ribbonInsert => 'Inserir';

  @override
  String get planning_billAmountError => 'Digite um valor como 250';

  @override
  String get planning_billAmountLabel => 'Valor';

  @override
  String get planning_billAmountPaidBy => 'Pago por';

  @override
  String get planning_billSpendYou => 'Você';

  @override
  String get planning_billSpendMonth => 'Mês';

  @override
  String get planning_billSpendQuarter => 'Trimestre';

  @override
  String get planning_billSpendYear => 'Ano';

  @override
  String get planning_billSpendPrevious => 'Anterior';

  @override
  String get planning_billSpendNext => 'Próximo';

  @override
  String get planning_billSpendLoadError => 'Não foi possível carregar o que foi gasto.';

  @override
  String get planning_billSpendLoading => 'Carregando o que foi gasto';

  @override
  String get planning_billSpendEmpty => 'Nada pago neste período.';

  @override
  String get planning_billSpendTotal => 'Total';

  @override
  String get planning_toolTrayText => 'Texto';

  @override
  String get planning_toolTrayChecklist => 'Checklist';

  @override
  String get planning_toolTrayDate => 'Data';

  @override
  String get planning_toolTrayTable => 'Tabela';

  @override
  String get planning_toolTrayPhotos => 'Fotos';

  @override
  String get planning_toolTrayLink => 'Link';

  @override
  String get planning_toolTrayPlace => 'Local';

  @override
  String get planning_toolTrayExpenses => 'Despesas';

  @override
  String get planning_toolTrayBudget => 'Orçamento';

  @override
  String get planning_toolTrayDatePoll => 'Enquete de datas';

  @override
  String get planning_toolTrayCountdown => 'Contagem regressiva';

  @override
  String get planning_toolTrayProgress => 'Progresso';

  @override
  String get planning_toolTrayDualClock => 'Relógio duplo';

  @override
  String get planning_toolTrayContacts => 'Contatos';

  @override
  String get planning_toolTrayWishlist => 'Lista de desejos';

  @override
  String get planning_toolTrayPickList => 'Coração em segredo';

  @override
  String get planning_toolTrayBlock => 'Bloco';

  @override
  String get planning_conflictTitle => 'Seu parceiro acabou de alterar isto';

  @override
  String get planning_conflictTheirVersion => 'Versão do parceiro:';

  @override
  String get planning_conflictYourVersion => 'Sua versão:';

  @override
  String get planning_conflictEmpty => '(vazio)';

  @override
  String get planning_conflictKeepMine => 'Manter a minha';

  @override
  String get planning_conflictUseTheirs => 'Usar a do parceiro';

  @override
  String get planning_conflictCopyMine => 'Copiar a minha e usar a do parceiro';

  @override
  String get planning_dateBlockChanged => 'Seu parceiro acabou de alterar esta data. Mostrando a versão do seu parceiro.';

  @override
  String get planning_dateBlockSingle => 'Uma única data';

  @override
  String get planning_dateBlockRange => 'Uma data de início e uma de fim';

  @override
  String get planning_dateBlockRemove => 'Remover a data';

  @override
  String get planning_dateBlockEditHint => 'Alterar ou remover a data';

  @override
  String get planning_dateBlockPick => 'Escolher uma data';

  @override
  String get planning_datePollSuggest => 'Sugerir datas';

  @override
  String get planning_datePollRemoved => 'Datas removidas';

  @override
  String get planning_datePollEmpty => 'Sugiram algumas datas e votem no que funciona.';

  @override
  String planning_datePollWorksFor(String name) {
    return 'Funciona para $name';
  }

  @override
  String get planning_datePollWorksForMe => 'Funciona para mim';

  @override
  String get planning_dualClockWaiting => 'O horário do seu parceiro aparece aqui quando ele compartilhar a localização.';

  @override
  String get planning_dualClockYou => 'Você';

  @override
  String get planning_dualClockThem => 'Parceiro';

  @override
  String get planning_doneShoppingTitle => 'Compras concluídas';

  @override
  String get planning_doneShoppingTotalLabel => 'Quanto deu';

  @override
  String get planning_doneShoppingTotalError => 'Digite o total';

  @override
  String get planning_doneShoppingLog => 'Registrar como despesa compartilhada';

  @override
  String get planning_doneShoppingGoesUnknown => 'Vai para Casa e contas, se vocês tiverem, ou para as despesas deste plano';

  @override
  String planning_doneShoppingGoesBills(String title) {
    return 'Vai para $title em Casa e contas';
  }

  @override
  String get planning_doneShoppingGoesPlan => 'Vai para as despesas deste plano';

  @override
  String get planning_goalFeelingGreat => 'Ótimo 😄';

  @override
  String get planning_goalFeelingGood => 'Bem 🙂';

  @override
  String get planning_goalFeelingOkay => 'Mais ou menos 😐';

  @override
  String get planning_goalFeelingHard => 'Difícil 😕';

  @override
  String get planning_goalCheckinTitle => 'Como está indo?';

  @override
  String get planning_goalCheckinLabel => 'Esta semana';

  @override
  String get planning_goalCheckinHint => 'Uma linha sobre esta semana';

  @override
  String get planning_goalCheckinDelete => 'Excluir';

  @override
  String planning_goalReachedWinTitle(String title) {
    return 'Alcançamos: $title';
  }

  @override
  String get planning_goalReachedTitle => 'Meta alcançada';

  @override
  String planning_goalReachedBody(String couple, String title) {
    return '$couple alcançou \"$title\"';
  }

  @override
  String get planning_goalReachedShare => 'Compartilhar uma conquista';

  @override
  String get planning_goalReachedClose => 'Fechar';

  @override
  String get planning_placeBlockChoose => 'Escolher um local';

  @override
  String get planning_placeBlockChange => 'Alterar local';

  @override
  String get planning_placeBlockOpenMaps => 'Abrir no Mapas';

  @override
  String get planning_placeBlockSearchUnavailable => 'A busca não está disponível agora. Você ainda pode salvar o nome.';

  @override
  String planning_placeBlockUseTyped(String typed) {
    return 'Usar \"$typed\"';
  }

  @override
  String get planning_placeBlockNoPin => 'Sem marcador no mapa';

  @override
  String get planning_categoryEditorEdit => 'Editar categoria';

  @override
  String get planning_categoryEditorName => 'Nome';

  @override
  String get planning_categoryEditorNameHint => 'Mudança de casa';

  @override
  String get planning_categoryEditorIconHeading => 'Ícone';

  @override
  String planning_categoryEditorIconLabel(String name) {
    return 'Ícone $name';
  }

  @override
  String get planning_categoryEditorColourHeading => 'Cor';

  @override
  String planning_categoryEditorColourLabel(String name) {
    return 'Cor $name';
  }

  @override
  String get planning_startPlanTitle => 'Começar um plano';

  @override
  String get planning_startPlanIntro => 'Que tipo de plano? Ele abre em Planejamento, pronto para listas, um orçamento e uma contagem regressiva.';

  @override
  String get planning_startPlanLoadError => 'Não foi possível carregar seus planos.';

  @override
  String planning_categoryTilePlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planos',
      one: '$count plano',
    );
    return '$_temp0';
  }

  @override
  String planning_categoryTileMore(String name) {
    return 'Mais para $name';
  }

  @override
  String get planning_categoryTileOpen => 'Abrir';

  @override
  String get planning_categoryTileMoveUp => 'Subir';

  @override
  String get planning_categoryTileMoveDown => 'Descer';

  @override
  String get planning_categoryTileHide => 'Ocultar';

  @override
  String get planning_categoryTileShow => 'Mostrar de novo';

  @override
  String get planning_contactFieldAdd => 'Adicionar um contato';

  @override
  String get planning_contactFieldEdit => 'Editar contato';

  @override
  String get planning_contactFieldAddSave => 'Adicionar';

  @override
  String get planning_contactFieldNone => 'Nenhum contato ainda';

  @override
  String planning_contactFieldRemove(String name) {
    return 'Remover $name';
  }

  @override
  String planning_contactCall(String name) {
    return 'Ligar para $name';
  }

  @override
  String get planning_contactChipHint => 'Abre o que você pode fazer com este contato';

  @override
  String get planning_entScrRemindAgain => 'Vamos lembrar você de novo.';

  @override
  String planning_entScrOfflineRemoved(String name) {
    return 'Algo que você alterou offline foi removido por $name.';
  }

  @override
  String get planning_entScrOfflineRemovedNoName => 'Algo que você alterou offline foi removido pelo seu parceiro.';

  @override
  String planning_entScrConflictTitle(String name) {
    return '$name também alterou isto';
  }

  @override
  String get planning_entScrConflictTitleNoName => 'Seu parceiro também alterou isto';

  @override
  String get planning_entScrPutAwaySnack => 'Guardado. Está em Concluídos e arquivados.';

  @override
  String get planning_entScrUndo => 'Desfazer';

  @override
  String planning_entScrDeleted(String title) {
    return '$title excluído';
  }

  @override
  String get planning_entScrBlockRemoved => 'Bloco removido';

  @override
  String get planning_entScrAddLinkTitle => 'Adicionar um link';

  @override
  String get planning_entScrAddLinkLabel => 'Endereço da web';

  @override
  String get planning_entScrAddLinkHint => 'airbnb.com/rooms/…';

  @override
  String get planning_entScrChoosingTitle => 'O que vocês estão escolhendo?';

  @override
  String get planning_entScrChoosingNames => 'Nomes';

  @override
  String get planning_entScrChoosingNamesHint => 'Os corações ficam privados até vocês dois amarem o mesmo';

  @override
  String get planning_entScrChoosingIdeas => 'Ideias';

  @override
  String get planning_entScrChoosingIdeasHint => 'As curtidas ficam privadas até vocês dois curtirem a mesma';

  @override
  String get planning_entScrGoalMoney => 'Economizar dinheiro';

  @override
  String get planning_entScrGoalMoneyHint => 'Adicione valores rumo a um alvo';

  @override
  String get planning_entScrGoalCount => 'Contar algo';

  @override
  String get planning_entScrGoalCountHint => 'Treinos, livros, noites cozinhando em casa';

  @override
  String get planning_entScrGoalChecklist => 'Seguir um checklist';

  @override
  String get planning_entScrGoalChecklistHint => 'Vai enchendo conforme o checklist deste plano é marcado';

  @override
  String get planning_entScrNewerVersion => 'Este bloco precisa de uma versão mais nova do Attune.';

  @override
  String get planning_entScrSearchIdeas => 'Buscar ideias';

  @override
  String get planning_entScrPlanOptions => 'Opções do plano';

  @override
  String get planning_entScrMenuSendInChat => 'Enviar na conversa';

  @override
  String get planning_entScrMenuDone => 'Marcar como concluído';

  @override
  String get planning_entScrMenuReopen => 'Reabrir';

  @override
  String get planning_entScrMenuPutAway => 'Guardar com cuidado';

  @override
  String get planning_entScrMenuNext => 'Começar o próximo';

  @override
  String get planning_entScrMenuSplitOn => 'Dividir custos';

  @override
  String get planning_entScrMenuSplitOff => 'Parar de dividir custos';

  @override
  String planning_entScrMenuTellMe(String name) {
    return 'Avisar quando $name alterar este plano';
  }

  @override
  String get planning_entScrMenuTellMeNoName => 'Avisar quando seu parceiro alterar este plano';

  @override
  String get planning_entScrMenuDelete => 'Excluir';

  @override
  String get planning_entScrLoadingPlan => 'Carregando plano';

  @override
  String planning_entScrBlockOptions(String name) {
    return 'Opções de $name';
  }

  @override
  String get planning_entScrBlockEditLink => 'Editar link';

  @override
  String get planning_entScrBlockChangeKind => 'Mudar tipo';

  @override
  String get planning_entScrBlockCheckin => 'Check-in semanal';

  @override
  String get planning_entScrBlockUp => 'Subir';

  @override
  String get planning_entScrBlockDown => 'Descer';

  @override
  String get planning_entScrSortDue => 'Vence primeiro';

  @override
  String get planning_entScrSortAdded => 'Ordem de adição';

  @override
  String get planning_entScrSortLowest => 'Do menor para o maior';

  @override
  String get planning_entScrSortHighest => 'Do maior para o menor';

  @override
  String get planning_entScrPaidByAnyone => 'Pago por qualquer um';

  @override
  String planning_entScrPaidBy(String name) {
    return 'Pago por $name';
  }

  @override
  String planning_entScrChangesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações aguardando sincronização',
      one: '1 alteração aguardando sincronização',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrRetrySync => 'Tentar sincronizar de novo';

  @override
  String planning_entScrChangesDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações não puderam ser salvas',
      one: '1 alteração não pôde ser salva',
    );
    return '$_temp0';
  }

  @override
  String get planning_entScrTemplateNote => 'Modelo. Os novos planos começam a partir dele.';

  @override
  String get planning_entScrShowDate => 'Mostrar a data';

  @override
  String planning_entScrChecklistDone(int done, int total) {
    return '$done de $total concluídos';
  }

  @override
  String get planning_entScrShowChecklist => 'Mostrar o checklist';

  @override
  String get planning_entScrSettleTitle => 'Acertar as contas?';

  @override
  String get planning_entScrSettleBody => 'Marca tudo até agora como devolvido. As novas despesas começam um saldo novo.';

  @override
  String get planning_entScrSettleConfirm => 'Acertar';

  @override
  String get planning_entScrAllEven => 'Tudo certo';

  @override
  String planning_entScrOwes(String debtor, String creditor, String amount) {
    return '$debtor deve $amount a $creditor';
  }

  @override
  String get planning_entScrMarkSettled => 'Marcar como acertado';

  @override
  String get planning_entScrTitleHint => 'Título';

  @override
  String planning_spendChangeUp(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': '$percent% a mais que no mês passado',
        'quarter': '$percent% a mais que no trimestre passado',
        'other': '$percent% a mais que no ano passado',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeDown(String period, int percent) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': '$percent% a menos que no mês passado',
        'quarter': '$percent% a menos que no trimestre passado',
        'other': '$percent% a menos que no ano passado',
      },
    );
    return '$_temp0';
  }

  @override
  String planning_spendChangeSame(String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'month': 'Igual ao mês passado',
        'quarter': 'Igual ao trimestre passado',
        'other': 'Igual ao ano passado',
      },
    );
    return '$_temp0';
  }

  @override
  String get planning_billDueToday => 'Vence hoje';

  @override
  String planning_billDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vence em $count dias',
      one: 'Vence em 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get planning_topupToday => 'Última recarga hoje';

  @override
  String get planning_topupYesterday => 'Última recarga ontem';

  @override
  String planning_topupDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Última recarga há $count dias',
      one: 'Última recarga há 1 dia',
    );
    return '$_temp0';
  }

  @override
  String planning_topupOnDate(String date) {
    return 'Última recarga em $date';
  }

  @override
  String planning_billPaidFor(String month) {
    return 'Pago referente a $month';
  }

  @override
  String get planning_billPaid => 'Pago';

  @override
  String get planning_itineraryNoDay => 'Sem dia ainda';

  @override
  String planning_itineraryDayNumber(int number) {
    return 'Dia $number';
  }

  @override
  String get planning_pickBothLove => 'Vocês dois amam isto';

  @override
  String get planning_pickBothLiked => 'Vocês dois curtiram isto';

  @override
  String planning_pickLastTime(String date) {
    return 'Última vez: $date';
  }

  @override
  String planning_historyThisWeek(int count, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas exibidas',
      one: '1 semana exibida',
    );
    return 'Esta semana $count; $_temp0';
  }

  @override
  String planning_historyThisWeekOf(int count, int target, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas exibidas',
      one: '1 semana exibida',
    );
    return 'Esta semana $count de $target; $_temp0';
  }

  @override
  String get planning_historyNoProgress => 'Sem progresso ainda';

  @override
  String planning_historyFromTo(String from, String fromDate, String to, String toDate) {
    return 'De $from em $fromDate a $to em $toDate';
  }

  @override
  String planning_historyFromToTarget(String from, String fromDate, String to, String toDate, String target) {
    return 'De $from em $fromDate a $to em $toDate, alvo $target';
  }

  @override
  String planning_expenseRowN(int number) {
    return 'Linha $number';
  }

  @override
  String get planning_expenseLeftInBudget => 'Restante no orçamento';

  @override
  String get planning_expenseOther => 'Outros';

  @override
  String get planning_expensePartnerChanged => 'Seu parceiro acabou de alterar esta despesa. Mostrando a versão do seu parceiro.';

  @override
  String get planning_expenseHowMuchThisTime => 'Quanto desta vez?';

  @override
  String get planning_expenseShowingLatest => 'Mostrando a mais recente.';

  @override
  String get planning_expenseAlreadyPaidLatest => 'Já foi paga. Mostrando a mais recente.';

  @override
  String planning_expenseBillPaid(String item, String month) {
    return '$item paga referente a $month.';
  }

  @override
  String planning_expenseBillPaidNextDue(String item, String month, String date) {
    return '$item paga referente a $month. Próximo vencimento: $date';
  }

  @override
  String get planning_expenseUndo => 'Desfazer';

  @override
  String get planning_expenseTopUp => 'Recarregar';

  @override
  String planning_expenseRemoved(String name) {
    return '$name removido';
  }

  @override
  String get planning_expenseNothingSpent => 'Nada gasto ainda.';

  @override
  String planning_expenseNothingPaidBy(String name) {
    return 'Nada pago por $name ainda.';
  }

  @override
  String get planning_expenseItemsHeader => 'Itens';

  @override
  String get planning_expensePricesHeader => 'Preços';

  @override
  String get planning_expenseMarkUnpaid => 'Marcar como não pago';

  @override
  String get planning_expenseMarkPaid => 'Marcar como pago';

  @override
  String get planning_expenseDelete => 'Excluir';

  @override
  String planning_expenseDue(String date) {
    return 'Vence em $date';
  }

  @override
  String get planning_expenseYou => 'Você';

  @override
  String get planning_expenseRepeatsEvery3Months => 'Repete a cada 3 meses';

  @override
  String get planning_expenseRepeatsEveryYear => 'Repete todo ano';

  @override
  String get planning_expenseRepeatsMonthly => 'Repete todo mês';

  @override
  String planning_expensePaidBySemantics(String name) {
    return 'Pago por $name';
  }

  @override
  String get planning_expensePaid => 'Pago';

  @override
  String get planning_expenseLeftToPay => 'Falta pagar';

  @override
  String get planning_expenseTotal => 'Total';

  @override
  String get planning_expenseAllPaid => 'Tudo pago';

  @override
  String get planning_expenseAddExpense => 'Adicionar despesa';

  @override
  String get planning_expenseEditExpense => 'Editar despesa';

  @override
  String get planning_expenseDefaultTitle => 'Despesas';

  @override
  String get planning_expenseTabBills => 'Contas';

  @override
  String get planning_expenseTabSpent => 'Gastos';

  @override
  String get planning_expenseKind => 'Tipo';

  @override
  String get planning_expenseKindBill => 'Conta';

  @override
  String get planning_expenseKindTopUp => 'Recarga';

  @override
  String get planning_expenseKindOneOff => 'Avulso';

  @override
  String get planning_expenseRepeats => 'Repete';

  @override
  String get planning_expenseEveryMonth => 'Todo mês';

  @override
  String get planning_expenseEvery3Months => 'A cada 3 meses';

  @override
  String get planning_expenseEveryYear => 'Todo ano';

  @override
  String get planning_expenseRepeatsEveryMonth => 'Repete todo mês';

  @override
  String get planning_expenseSayWhatFor => 'Diga para que foi';

  @override
  String get planning_expenseEnterAmountLike => 'Digite um valor como 12,50';

  @override
  String get planning_expenseEnterAmount => 'Digite um valor';

  @override
  String get planning_expenseEnterShare => 'Digite a parte da outra pessoa, até o valor total';

  @override
  String get planning_expenseEnterPercent => 'Digite uma porcentagem de 0 a 100';

  @override
  String get planning_expenseWhatFor => 'Para quê';

  @override
  String get planning_expenseWhatForHint => 'Jantar, táxi, ingressos…';

  @override
  String get planning_expenseAmount => 'Valor';

  @override
  String get planning_expenseNoDueDate => 'Sem vencimento';

  @override
  String get planning_expenseClearDueDate => 'Limpar vencimento';

  @override
  String get planning_expensePaidByLabel => 'Pago por';

  @override
  String get planning_expenseMe => 'Eu';

  @override
  String get planning_expensePartner => 'Parceiro';

  @override
  String get planning_expenseSplit => 'Divisão';

  @override
  String get planning_expenseSplitEqual => 'Igual';

  @override
  String get planning_expenseSplitAmount => 'Um valor';

  @override
  String get planning_expenseSplitPercent => 'Uma porcentagem';

  @override
  String get planning_expenseOtherShare => 'A parte da outra pessoa';

  @override
  String get planning_expenseOtherShareHelper => 'O que deve quem não pagou';

  @override
  String get planning_expenseOtherSharePercent => 'A parte da outra pessoa (%)';

  @override
  String get planning_expenseSplitEqually => 'Dividir igualmente';

  @override
  String get planning_ideaLibOwnGroup => 'Suas próprias ideias';

  @override
  String get planning_ideaLibNoMatch => 'Nenhuma ideia corresponde. Tente menos filtros.';

  @override
  String get planning_ideaLibNoneHere => 'Nenhuma ideia aqui agora.';

  @override
  String planning_ideaLibLike(String title) {
    return 'Curtir $title';
  }

  @override
  String get planning_ideaLibAbout => 'Sobre esta ideia';

  @override
  String get planning_ideaLibThingsToDo => 'O que fazer';

  @override
  String get planning_ideaLibAddToOurs => 'Adicionar às nossas ideias';

  @override
  String get planning_ideaLibPlanThis => 'Planejar este encontro';

  @override
  String get planning_itemDetailsYourPartner => 'seu parceiro';

  @override
  String get planning_itemDetailsWhoMe => 'Eu';

  @override
  String get planning_itemDetailsDelete => 'Excluir';

  @override
  String get planning_itemDetailsRemindMeAt => 'Lembrar às';

  @override
  String planning_itemDetailsAskedOnSave(String name) {
    return '$name receberá o pedido quando você salvar';
  }

  @override
  String planning_itemDetailsAsk(String name) {
    return 'Pedir a $name';
  }

  @override
  String planning_itemDetailsWhoHintSolo(String couple) {
    return 'Escolha \"$couple\" quando for para os dois.';
  }

  @override
  String planning_itemDetailsWhoHintPick(String couple) {
    return 'Escolha quem vai fazer, ou \"$couple\" se qualquer um dos dois puder.';
  }

  @override
  String planning_itemDetailsWhoHintPickAsk(String couple, String name) {
    return 'Escolha quem vai fazer, ou \"$couple\" se qualquer um dos dois puder. Pedir a $name envia o pedido a $name para aceitar ou recusar.';
  }

  @override
  String get planning_itemDetailsAddDueDate => 'Adicionar um vencimento';

  @override
  String planning_itemDetailsDue(String date) {
    return 'Para $date';
  }

  @override
  String get planning_itemDetailsClearDueDate => 'Limpar vencimento';

  @override
  String get planning_itemDetailsPriceEach => 'Preço de cada';

  @override
  String planning_itemDetailsPricePerUnit(String unit) {
    return 'Preço por $unit';
  }

  @override
  String get planning_itemDetailsPriceError => 'Digite um preço';

  @override
  String get planning_itemDetailsAisle => 'Corredor';

  @override
  String get planning_itemDetailsNoUnit => 'Sem unidade';

  @override
  String get planning_itemDetailsQuantity => 'Quantidade';

  @override
  String get planning_itemDetailsQuantityError => 'Digite um número';

  @override
  String get planning_itemDetailsUnit => 'Unidade';

  @override
  String get planning_itemDetailsTakeTurns => 'Alternar';

  @override
  String planning_itemDetailsTurnsYouFirst(String partner) {
    return 'Alterna entre você e $partner a cada vez que for feito';
  }

  @override
  String planning_itemDetailsTurnsPartnerFirst(String partner) {
    return 'Alterna entre $partner e você a cada vez que for feito';
  }

  @override
  String get planning_itemDetailsImportant => 'Importante';

  @override
  String get planning_itemDetailsRepeatNever => 'Nunca';

  @override
  String get planning_itemDetailsRepeatDaily => 'Todo dia';

  @override
  String get planning_itemDetailsRepeatWeekly => 'Toda semana';

  @override
  String get planning_itemDetailsRepeatMonthly => 'Todo mês';

  @override
  String get planning_itemDetailsRepeatDays => 'Dias escolhidos';

  @override
  String get planning_itemDetailsRepeat => 'Repetir';

  @override
  String get planning_itemDetailsStartsToday => 'Ainda sem vencimento, então começa hoje.';

  @override
  String planning_itemDetailsDaySelected(String day) {
    return '$day, selecionado';
  }

  @override
  String get planning_itemDetailsReminderMorning => 'No dia, de manhã';

  @override
  String get planning_itemDetailsReminderDayOf => 'No dia, num horário definido';

  @override
  String get planning_itemDetailsReminderDayBefore => 'No dia anterior, num horário definido';

  @override
  String get planning_itemDetailsReminderNone => 'Sem lembrete';

  @override
  String get planning_itemDetailsReminder => 'Lembrete';

  @override
  String get planning_itemDetailsReminderNeedsDue => 'Adicione um vencimento acima para receber este lembrete.';

  @override
  String planning_itemDetailsRemindAt(String time) {
    return 'Lembrar às $time';
  }

  @override
  String get planning_itemDetailsRemoveStep => 'Remover etapa';

  @override
  String get planning_itemDetailsNewStep => 'Nova etapa';

  @override
  String get planning_itemDetailsAddStep => 'Adicionar uma etapa';

  @override
  String planning_itemDetailsStepsMax(int count) {
    return 'No máximo $count etapas.';
  }

  @override
  String planning_itemDetailsAddedBy(String name) {
    return 'Adicionado por $name';
  }

  @override
  String get planning_itemDetailsAdded => 'Adicionado';

  @override
  String planning_itemDetailsLastDoneBy(String name) {
    return 'Última vez feito por $name';
  }

  @override
  String get planning_itemDetailsLastDone => 'Última vez feito';

  @override
  String get planning_itemDetailsSave => 'Salvar';

  @override
  String get planning_itemDetailsCardItem => 'O item';

  @override
  String get planning_itemDetailsCardItemHint => 'O que é e quanto vocês precisam. Ative Importante para mantê-lo no topo da seção.';

  @override
  String get planning_itemDetailsItemLabel => 'Item';

  @override
  String get planning_itemDetailsItemHint => 'Leite';

  @override
  String get planning_itemDetailsItemError => 'Digite o item';

  @override
  String get planning_itemDetailsCardWhere => 'Onde fica';

  @override
  String get planning_itemDetailsCardWhereAisleHint => 'Escolha o corredor e a lista segue a loja, para vocês percorrerem em ordem.';

  @override
  String get planning_itemDetailsCardWhereSectionHint => 'Dê uma seção, como Laticínios, e ele fica junto dos outros laticínios da lista.';

  @override
  String get planning_itemDetailsSectionLabel => 'Seção (opcional)';

  @override
  String get planning_itemDetailsSectionHint => 'Como Hortifrúti ou Laticínios';

  @override
  String get planning_itemDetailsCardWho => 'Quem faz';

  @override
  String get planning_itemDetailsCardWhen => 'Quando';

  @override
  String get planning_itemDetailsCardWhenHint => 'Adicione um vencimento para receber um lembrete. Repetir traz o item de volta cada vez que ele for marcado.';

  @override
  String get planning_itemDetailsCardWhenHintBasic => 'Um vencimento mostra quando precisa ser feito.';

  @override
  String get planning_itemDetailsCardSteps => 'Etapas';

  @override
  String get planning_itemDetailsCardStepsHint => 'Divida em etapas menores e marque cada uma conforme avançam.';

  @override
  String get planning_itemDetailsCardContact => 'Contato';

  @override
  String get planning_itemDetailsCardContactHint => 'Quem ligar a respeito, como o encanador. Quando há um número, o item mostra um botão de ligar.';

  @override
  String get planning_itemDetailsCardNotes => 'Notas';

  @override
  String get planning_itemDetailsCardNotesHint => 'Qualquer coisa que valha lembrar: uma marca, um tamanho, um link.';

  @override
  String get planning_itemDetailsNotesHint => 'Qualquer coisa que valha lembrar';

  @override
  String get planning_surpriseFinding => 'Procurando uma ideia de encontro';

  @override
  String get planning_surprisePicking => 'Escolhendo um encontro para vocês…';

  @override
  String get planning_surpriseThingsToTry => 'Coisas para experimentar';

  @override
  String get planning_surpriseWhen => 'Quando é o encontro?';

  @override
  String get planning_surpriseNotYetHint => 'Escolham juntos no plano';

  @override
  String get planning_surpriseNone => 'Nenhuma ideia no momento.';

  @override
  String get planning_surpriseAnother => 'Outra';

  @override
  String get planning_featureNote_shoppingTitle => 'No mercado';

  @override
  String get planning_featureNote_shoppingBody => 'Toque em \"Estou no mercado\" para avisar seu parceiro e depois faça as compras corredor por corredor. Se você adicionar preços, vê um Total estimado antes de ir.';

  @override
  String get planning_featureNote_checklistTitle => 'Mais do que um check';

  @override
  String get planning_featureNote_checklistBody => 'Toque num item para dar a ele um vencimento, um lembrete, uma repetição ou alguém responsável, e deslize para a direita para remover um.';

  @override
  String get planning_featureNote_goalTitle => 'Acompanhe sua meta';

  @override
  String get planning_featureNote_goalBody => 'Toque em Adicionar a cada vez que colocarem algo nela, e quando houver um alvo e uma data, a linha acima diz como vocês estão no ritmo. Se precisar desfazer uma contribuição, deslize-a para a direita.';

  @override
  String get planning_featureNote_stepsTitle => 'As etapas se somam';

  @override
  String get planning_featureNote_stepsBody => 'Cada item que você marca no checklist que ela acompanha faz a meta avançar, e quando houver uma data, a linha acima diz como vocês estão no ritmo.';

  @override
  String get planning_featureNote_habitTitle => 'Uma semana nova, toda semana';

  @override
  String get planning_featureNote_habitBody => 'Toque em Fiz hoje a cada vez, ou em Outro dia para um que vocês perderam, e a semana recomeça toda segunda-feira.';

  @override
  String get planning_featureNote_budgetTitle => 'Orçamento e Detalhamento';

  @override
  String get planning_featureNote_budgetBody => 'Toque em Considera para escolher o que ele soma, que pode ser todas as despesas do plano ou uma única lista, e Detalhamento mostra para onde vai o dinheiro.';

  @override
  String get planning_featureNote_expensesTitle => 'Pago ou ainda por pagar';

  @override
  String get planning_featureNote_expensesBody => 'Deslize para a esquerda para marcar uma despesa como paga, ou para a direita para excluí-la, e os totais mostram o que foi pago e o que falta pagar.';

  @override
  String get planning_featureNote_datePollTitle => 'Escolham as datas juntos';

  @override
  String get planning_featureNote_datePollBody => 'Sugiram algumas datas e toquem em Funciona para mim nas que vocês podem, e quando os dois estiverem de acordo com uma, Confirmar a torna a data do plano.';

  @override
  String get planning_featureNote_countdownTitle => 'Contagem regressiva';

  @override
  String get planning_featureNote_countdownBody => 'Toque na contagem regressiva para contar até uma das datas do plano ou até uma data própria, e ela mostra quantos dias faltam.';

  @override
  String get planning_featureNote_dualClockTitle => 'O seu horário e o do seu parceiro';

  @override
  String get planning_featureNote_dualClockBody => 'Aqui aparecem o seu horário e o do seu parceiro, com a cidade, e ele é preenchido quando seu parceiro compartilha a localização.';

  @override
  String get planning_featureNote_wishlistTitle => 'Presentes continuam surpresa';

  @override
  String get planning_featureNote_wishlistBody => 'Toque em Eu compro num desejo do seu parceiro, que continua surpresa até você marcar como dado, ou toque em Eu comprei num desejo seu quando você mesmo o comprar. Ideias para o seu parceiro são presentes que você está pensando em dar, e só você as vê.';

  @override
  String get planning_featureNote_pickListTitle => 'Os corações ficam privados';

  @override
  String get planning_featureNote_pickListBody => 'O que você marca com coração ou curte fica privado até vocês dois escolherem o mesmo, e então aparece como uma combinação para os dois.';

  @override
  String get planning_featureNote_contactsTitle => 'Quem ligar';

  @override
  String get planning_featureNote_contactsBody => 'Toque num contato para ligar, mandar mensagem ou e-mail, ou para salvá-lo no seu celular, e deslize para a direita para remover um.';

  @override
  String get planning_featureNote_tableTitle => 'Deixe a tabela do seu jeito';

  @override
  String get planning_featureNote_tableBody => 'Toque no botão de colunas para adicionar dinheiro, datas, sim ou não e mais. Para editar uma linha, toque nela, e para excluí-la, deslize-a para a direita.';

  @override
  String get planning_featureNote_placeTitle => 'Ache o caminho até lá';

  @override
  String get planning_featureNote_placeBody => 'Toque em Abrir no Mapas para chegar lá e use o lápis para alterar o local.';

  @override
  String get planning_featureNote_linkTitle => 'Links abrem aqui mesmo';

  @override
  String get planning_featureNote_linkBody => 'Um link mostra uma prévia, os links do YouTube tocam aqui mesmo, e você pode alterá-lo com Editar link no menu do bloco.';

  @override
  String get planning_featureNote_photoTitle => 'Suas fotos';

  @override
  String get planning_featureNote_photoBody => 'Você pode adicionar até 10 fotos, e os dados de localização são removidos antes de serem salvas. Deslize a pilha para navegar e toque numa para abri-la.';

  @override
  String get planning_featureNote_dateTitle => 'No seu calendário';

  @override
  String get planning_featureNote_dateBody => 'Uma data que você define aqui aparece no calendário de vocês, com uma contagem regressiva embaixo, e você pode escolher um único dia ou um início e um fim.';

  @override
  String get planning_featureNote_textTitle => 'Escreva do seu jeito';

  @override
  String get planning_featureNote_textBody => 'Toque no texto e use Início para títulos, cores e listas, e Inserir adiciona um checklist, uma data ou mais onde está o cursor.';

  @override
  String get planning_eventType_wedding => 'Casamento';

  @override
  String get planning_eventWhen_wedding => 'Quando é o casamento?';

  @override
  String get planning_eventType_birthday => 'Aniversário';

  @override
  String get planning_eventWhen_birthday => 'Quando é o aniversário?';

  @override
  String get planning_eventType_anniversary => 'Aniversário de vocês';

  @override
  String get planning_eventWhen_anniversary => 'Quando é o aniversário de vocês?';

  @override
  String get planning_eventType_engagement => 'Noivado';

  @override
  String get planning_eventWhen_engagement => 'Quando é o noivado?';

  @override
  String get planning_eventType_babyShower => 'Chá de bebê';

  @override
  String get planning_eventWhen_babyShower => 'Quando é o chá de bebê?';

  @override
  String get planning_eventType_graduation => 'Formatura';

  @override
  String get planning_eventWhen_graduation => 'Quando é a formatura?';

  @override
  String get planning_eventType_party => 'Festa';

  @override
  String get planning_eventWhen_party => 'Quando é a festa?';

  @override
  String get planning_eventType_other => 'Outra coisa';

  @override
  String get planning_eventWhen_other => 'Qual é o dia?';

  @override
  String get planning_starter_goalPrompt => 'Pelo que você está trabalhando?';

  @override
  String get planning_starter_datesPrompt => 'Vocês já sabem as datas?';

  @override
  String get planning_starter_eventPrompt => 'O que vocês vão celebrar?';

  @override
  String get planning_starter_dateNightPrompt => 'Quando é o encontro?';

  @override
  String get planning_starter_dateNightLabel => 'O encontro';

  @override
  String get planning_starter_babyPrompt => 'Qual é a data prevista?';

  @override
  String get planning_starter_babyLabel => 'Data prevista';

  @override
  String get planning_starter_dietPrompt => 'Quantas vezes por semana vocês querem cozinhar em casa?';

  @override
  String get planning_starter_groceriesPrompt => 'Qual é o orçamento para as compras?';

  @override
  String get planning_starter_wishlistPrompt => 'Qual é o orçamento para presentes?';

  @override
  String get planning_starter_homeBillsPrompt => 'Qual é o orçamento mensal?';

  @override
  String get planning_titleHint_trips => 'Lisboa em maio';

  @override
  String get planning_titleHint_events => 'Os 30 anos de Alex';

  @override
  String get planning_titleHint_dateNights => 'Piquenique à beira do lago';

  @override
  String get planning_titleHint_goals => 'Correr 10 km até junho';

  @override
  String get planning_titleHint_groceries => 'Compras da semana';

  @override
  String get planning_titleHint_homeBills => 'Contas de setembro';

  @override
  String get planning_titleHint_baby => 'Nos preparando para o bebê';

  @override
  String get planning_titleHint_family => 'Este semestre escolar';

  @override
  String get planning_titleHint_wedding => 'O dia do nosso casamento';

  @override
  String get planning_titleHint_wishlist => 'Coisas que adoraríamos ganhar no Natal';

  @override
  String get planning_titleHint_diet => 'Comer bem neste mês';

  @override
  String get planning_titleHint_everyday => 'Tarefas de sábado';

  @override
  String get planning_titleHint_nextVisit => 'Sua visita em março';

  @override
  String get planning_titleHint_notes => 'Ideias para a sala';

  @override
  String get planning_titleHint_todos => 'Este fim de semana';

  @override
  String get planning_titleHint_default => 'Nosso próximo plano';

  @override
  String get planning_inlineTextGone => 'Seu parceiro removeu este bloco.';

  @override
  String planning_budgetSourceGroceries(String title) {
    return '$title (estimativa)';
  }

  @override
  String planning_budgetSourceTable(String title) {
    return '$title (tabela)';
  }

  @override
  String planning_budgetSourceWishlist(String title) {
    return '$title (seus presentes)';
  }

  @override
  String get planning_budgetShoppingList => 'Lista de compras';

  @override
  String get planning_budgetWishlist => 'Lista de desejos';

  @override
  String planning_budgetSubGroceries(String title) {
    return '$title - total estimado';
  }

  @override
  String get planning_budgetSubTable => 'Tabela - todas as colunas de dinheiro';

  @override
  String planning_budgetSubWishlist(String title) {
    return '$title - seus presentes e ideias';
  }

  @override
  String get planning_budgetPartnerChanged => 'Seu parceiro acabou de alterar o orçamento. Mostrando a versão do seu parceiro.';

  @override
  String get planning_budgetWhatItCounts => 'O que ele considera';

  @override
  String get planning_budgetAllExpenses => 'Todas as despesas';

  @override
  String get planning_budgetAllExpensesHint => 'Todas as despesas deste plano';

  @override
  String planning_budgetNoneEstimated(String amount) {
    return 'Nenhum orçamento definido. Total estimado: $amount';
  }

  @override
  String planning_budgetNoneSpent(String amount) {
    return 'Nenhum orçamento definido. Gasto até agora: $amount';
  }

  @override
  String planning_budgetOver(String amount) {
    return '$amount acima do orçamento';
  }

  @override
  String planning_budgetLeft(String amount) {
    return '$amount restantes';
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
    return '$amount gastos';
  }

  @override
  String planning_budgetAlsoEstimated(String amounts) {
    return 'Também estimados $amounts (não contados)';
  }

  @override
  String planning_budgetAlsoSpent(String amounts) {
    return 'Também gastos $amounts (não contados)';
  }

  @override
  String planning_budgetCounts(String source) {
    return 'Considera: $source';
  }

  @override
  String get planning_budgetSet => 'Definir orçamento';

  @override
  String get planning_budgetBreakdownEmpty => 'Adicione pelo menos dois valores para ver um detalhamento.';

  @override
  String get planning_budgetTabBreakdown => 'Detalhamento';

  @override
  String planning_budgetOnlyCurrency(String currency, String left) {
    return 'Só os valores em $currency serão considerados. $left não serão.';
  }

  @override
  String planning_budgetAmountsJoin(String first, String second) {
    return '$first e $second';
  }

  @override
  String get planning_budgetEnterAmount => 'Digite um valor como 500';

  @override
  String planning_checklistRemoved(String item) {
    return '$item removido';
  }

  @override
  String get planning_checklistImportant => 'Importante';

  @override
  String planning_checklistAssignedTo(String name) {
    return 'Atribuído a $name';
  }

  @override
  String planning_checklistSemDone(String item) {
    return '$item, concluído';
  }

  @override
  String planning_checklistSemNotDone(String item) {
    return '$item, não concluído';
  }

  @override
  String planning_checklistSemPriceDone(String item, String price) {
    return '$item, $price, concluído';
  }

  @override
  String planning_checklistSemPriceNotDone(String item, String price) {
    return '$item, $price, não concluído';
  }

  @override
  String get planning_checklistMoveUp => 'Subir';

  @override
  String get planning_checklistMoveDown => 'Descer';

  @override
  String get planning_checklistReorder => 'Reordenar';

  @override
  String planning_checklistDue(String date) {
    return 'Para $date';
  }

  @override
  String get planning_checklistYourPartner => 'Seu parceiro';

  @override
  String planning_checklistOfflineNotTold(String name) {
    return 'Você está offline, então $name não foi avisado.';
  }

  @override
  String get planning_checklistAtTheShopButton => 'Estou no mercado';

  @override
  String get planning_checklistYouAtShop => 'Você está no mercado';

  @override
  String planning_checklistPartnerAtShop(String name) {
    return '$name está no mercado';
  }

  @override
  String planning_checklistShopSince(String time) {
    return 'desde $time';
  }

  @override
  String get planning_checklistOpenShop => 'Abrir a visão de compras';

  @override
  String get planning_checklistShoppingList => 'Lista de compras';

  @override
  String get planning_checklistEstimatedTotal => 'Total estimado';

  @override
  String planning_checklistStillToBuy(int count) {
    return '$count ainda por comprar';
  }

  @override
  String planning_checklistWithoutPrice(int count) {
    return '$count sem preço';
  }

  @override
  String get planning_checklistBoughtBefore => 'Comprados antes';

  @override
  String planning_checklistAddAgainSem(String item) {
    return 'Adicionar $item de novo';
  }

  @override
  String get planning_checklistAddAgain => 'Adicionar de novo';

  @override
  String get planning_checklistShowAll => 'Mostrar tudo';

  @override
  String get planning_checklistAddItem => 'Adicionar item';

  @override
  String get planning_checklistDefaultTitle => 'Checklist';

  @override
  String planning_checklistDoneCount(int count) {
    return '$count concluídos';
  }

  @override
  String get planning_contactsEmpty => 'Guarde aqui as pessoas de que este plano precisa, como o buffet ou o hotel, para que qualquer um de vocês ligue para elas com um toque.';

  @override
  String planning_contactsRemoved(String name) {
    return '$name removido';
  }

  @override
  String get planning_contactsRemoveFromPlan => 'Remover deste plano';

  @override
  String get planning_contactsOpenHint => 'Abre o que você pode fazer com este contato';

  @override
  String planning_contactsText(String name) {
    return 'Enviar uma mensagem para $name';
  }

  @override
  String get planning_linkAdd => 'Adicionar link';

  @override
  String get planning_linkPlayVideo => 'Reproduzir vídeo';

  @override
  String get planning_linkOpenYoutube => 'Abrir no YouTube';

  @override
  String planning_pickListBothLoveName(String name) {
    return 'Vocês dois amam $name';
  }

  @override
  String get planning_pickListBothLiked => 'Vocês dois curtiram isto';

  @override
  String get planning_pickListAlreadyOnList => 'Isso já está na lista.';

  @override
  String planning_pickListAddedToIdeas(String title) {
    return '$title adicionado às suas ideias';
  }

  @override
  String planning_pickListRemoved(String item) {
    return '$item removido';
  }

  @override
  String planning_pickListAddedBy(String name) {
    return 'Adicionado por $name';
  }

  @override
  String get planning_pickListAddedByYou => 'Adicionado por você';

  @override
  String get planning_pickListPartnerChanged => 'Seu parceiro acabou de alterar isto. Mostrando a versão do seu parceiro.';

  @override
  String get planning_pickListLovedPrivate => 'Amado, só você vê isto';

  @override
  String get planning_pickListLikedPrivate => 'Curtido, só você vê isto';

  @override
  String planning_pickListLoveName(String name) {
    return 'Amar $name';
  }

  @override
  String planning_pickListLikeIdea(String idea) {
    return 'Curtir $idea';
  }

  @override
  String get planning_pickListNew => 'Novo';

  @override
  String get planning_pickListDefaultTitleNames => 'Nomes de que gostamos';

  @override
  String get planning_pickListDefaultTitleIdeas => 'Ideias';

  @override
  String get planning_pickListLoadingList => 'Carregando a lista';

  @override
  String get planning_pickListAddNameLabel => 'Adicionar um nome';

  @override
  String get planning_pickListAddIdeaLabel => 'Adicionar uma ideia';

  @override
  String get planning_pickListAddNameTooltip => 'Adicionar nome';

  @override
  String get planning_pickListAddIdeaTooltip => 'Adicionar ideia';

  @override
  String get planning_pickListTemplateNoteNames => 'Os corações são dados em cada plano, não no modelo.';

  @override
  String get planning_pickListTemplateNoteIdeas => 'As curtidas são dadas em cada plano, não no modelo.';

  @override
  String get planning_pickListPrivacyNames => 'Seus corações são privados. Um nome só aparece aqui como amado quando vocês dois dão coração a ele.';

  @override
  String get planning_pickListPrivacyIdeas => 'Suas curtidas são privadas. Uma ideia só aparece como curtida quando vocês dois a curtem.';

  @override
  String get planning_pickListOnlyMyHearts => 'Só meus corações';

  @override
  String get planning_pickListOnlyMyLikes => 'Só minhas curtidas';

  @override
  String get planning_pickListSearchNames => 'Buscar nomes';

  @override
  String get planning_pickListSearchIdeas => 'Buscar ideias';

  @override
  String planning_pickListSearchCountNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nomes',
      one: '$count nome',
    );
    return '$_temp0';
  }

  @override
  String planning_pickListSearchCountIdeas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ideias',
      one: '$count ideia',
    );
    return '$_temp0';
  }

  @override
  String get planning_pickListWriteSomething => 'Escreva algo';

  @override
  String get planning_pickListSheetNameTitle => 'Nome';

  @override
  String get planning_pickListSheetIdea => 'Ideia';

  @override
  String get planning_pickListSheetNote => 'Nota';

  @override
  String get planning_pickListSheetNoteHintNames => 'O que significa, quem homenageia…';

  @override
  String get planning_pickListSheetNoteHintIdeas => 'Algo para lembrar';

  @override
  String get planning_pickListSheetLink => 'Link (opcional)';

  @override
  String get planning_pickListSheetLinkHint => 'instagram.com/p/…';

  @override
  String get planning_pickListSheetDelete => 'Excluir';

  @override
  String get planning_pickListSheetPlanDate => 'Planejar este encontro';

  @override
  String get planning_pickListNoteOpensHearts => 'Abre como os corações funcionam';

  @override
  String get planning_noteWritePlaceholder => 'Escreva algo…';

  @override
  String get planning_noteTooLong => 'Esse texto é longo demais para salvar. Divida em dois blocos.';

  @override
  String get planning_noteFormattingRemoved => 'Alguma formatação não é aceita aqui e foi removida.';

  @override
  String get planning_noteCopied => 'Seu texto foi copiado.';

  @override
  String get planning_tripCoverNone => 'Ainda sem foto de capa. Use a câmera para adicionar uma.';

  @override
  String get planning_tripCoverOne => 'Foto de capa. Toque duas vezes para abrir.';

  @override
  String planning_tripCoverMany(int index, int total) {
    return 'Foto de capa $index de $total. Deslize para ver mais. Toque duas vezes para abrir.';
  }

  @override
  String get planning_tripCoverSeeOnMap => 'Ver no mapa';

  @override
  String get planning_tripCoverEdit => 'Editar capa';

  @override
  String get planning_tripCoverAddPhotos => 'Adicionar fotos';

  @override
  String get planning_tripCoverAddFromLink => 'Adicionar de um link';

  @override
  String get planning_tripCoverRemove => 'Remover esta foto';

  @override
  String get planning_wishlistGiveTitle => 'Marcar como dado?';

  @override
  String planning_wishlistGiveMessage(String partner) {
    return '$partner vai ver como recebido.';
  }

  @override
  String get planning_wishlistGiveConfirm => 'Marcar como dado';

  @override
  String get planning_wishlistRemoveWishTitle => 'Remover este desejo?';

  @override
  String planning_wishlistRemoveWishMessage(String wish) {
    return '\"$wish\" será removido da lista.';
  }

  @override
  String get planning_wishlistRemove => 'Remover';

  @override
  String get planning_wishlistRemoveIdeaTitle => 'Remover esta ideia?';

  @override
  String planning_wishlistRemoveIdeaMessage(String idea) {
    return '\"$idea\" será removida das suas ideias.';
  }

  @override
  String get planning_wishlistYourPartner => 'Seu parceiro';

  @override
  String get planning_wishlistTitle => 'Lista de desejos';

  @override
  String get planning_wishlistTemplateNote => 'Os desejos são adicionados em cada plano, não no modelo.';

  @override
  String get planning_wishlistOptions => 'Opções do desejo';

  @override
  String get planning_wishlistEdit => 'Editar';

  @override
  String get planning_wishlistNotYet => 'Ainda não';

  @override
  String planning_wishlistNoticeGot(String who, String wish) {
    return '$who comprou \'$wish\': não precisa comprar.';
  }

  @override
  String planning_wishlistNoticeRemoved(String who, String wish) {
    return '$who removeu \'$wish\': está nas suas Ideias para $who.';
  }

  @override
  String get planning_wishlistSectionOurs => 'Nossos: a definir';

  @override
  String get planning_wishlistGotIt => 'Comprado';

  @override
  String get planning_wishlistGiven => 'Dado';

  @override
  String get planning_wishlistWeGotIt => 'Nós compramos';

  @override
  String get planning_wishlistMoveToMine => 'Mover para os meus desejos';

  @override
  String planning_wishlistMoveToPartner(String partner) {
    return 'Mover para os desejos de $partner';
  }

  @override
  String get planning_wishlistSectionMine => 'Meus desejos';

  @override
  String get planning_wishlistReceived => 'Recebido';

  @override
  String get planning_wishlistIGotIt => 'Eu comprei';

  @override
  String get planning_wishlistAddWish => 'Adicionar um desejo';

  @override
  String planning_wishlistSectionPartner(String partner) {
    return 'Desejos de $partner';
  }

  @override
  String planning_wishlistPartnerGotThis(String partner) {
    return '$partner comprou isto';
  }

  @override
  String get planning_wishlistYouGave => 'Você deu isto';

  @override
  String get planning_wishlistGivenByPartner => 'Dado';

  @override
  String get planning_wishlistYoureGetting => 'Você vai comprar isto';

  @override
  String get planning_wishlistIllGet => 'Eu compro';

  @override
  String get planning_wishlistGiftOptions => 'Opções do presente';

  @override
  String get planning_wishlistNotGetting => 'Desisti de comprar';

  @override
  String planning_wishlistIdeasTitle(String partner) {
    return 'Ideias para $partner';
  }

  @override
  String get planning_wishlistIdeasPrivate => 'Só você pode ver isto.';

  @override
  String get planning_wishlistIdeaOptions => 'Opções da ideia';

  @override
  String get planning_wishlistAddIdea => 'Adicionar uma ideia';

  @override
  String planning_wishlistGiftsTotal(String partner, String amount) {
    return 'Seus presentes para $partner: $amount';
  }

  @override
  String get planning_wishlistDismiss => 'Dispensar';

  @override
  String get planning_wishlistMostWanted => 'Mais desejado';

  @override
  String get planning_wishEditorAddWish => 'Adicionar um desejo';

  @override
  String get planning_wishEditorEditWish => 'Editar desejo';

  @override
  String get planning_wishEditorChanged => 'Este desejo acabou de mudar. Mostrando o mais recente.';

  @override
  String planning_wishEditorAddIdea(String partner) {
    return 'Adicionar uma ideia para $partner';
  }

  @override
  String get planning_wishEditorEditIdea => 'Editar ideia';

  @override
  String get planning_wishEditorNameError => 'Dê um nome ao desejo';

  @override
  String get planning_wishEditorPriceError => 'Digite um preço como 12,50';

  @override
  String get planning_wishEditorSave => 'Salvar';

  @override
  String get planning_wishEditorName => 'Nome';

  @override
  String get planning_wishEditorNameHint => 'Fones de ouvido, um fim de semana fora…';

  @override
  String get planning_wishEditorLink => 'Link (opcional)';

  @override
  String get planning_wishEditorLinkHint => 'loja.exemplo/item';

  @override
  String get planning_wishEditorPrice => 'Preço (opcional)';

  @override
  String get planning_wishEditorNotes => 'Tamanho, cor ou notas';

  @override
  String get planning_wishEditorNotesHint => 'M, em azul';

  @override
  String get planning_wishEditorMostWanted => 'Mais desejado';

  @override
  String get planning_photoVideoUnreadable => 'Não foi possível ler esse vídeo. Tente outro.';

  @override
  String get planning_photoVideoTooBig => 'Esse vídeo é grande demais. Tente um mais curto.';

  @override
  String get planning_photoVideoTooLong => 'Os vídeos podem ter até 3 minutos. Corte um pouco mais.';

  @override
  String get planning_photoVideoTypeUnsupported => 'Esse tipo de vídeo não pode ser usado. Tente outro.';

  @override
  String get planning_photoVideoUnusable => 'Não foi possível usar esse vídeo. Tente outro.';

  @override
  String get planning_photoRejectedOne => 'Não foi possível usar uma foto. Tente JPEG ou PNG.';

  @override
  String planning_photoRejectedMany(int count) {
    return 'Não foi possível usar $count fotos. Tente JPEG ou PNG.';
  }

  @override
  String get planning_photoLinkTitle => 'Adicionar de um link';

  @override
  String get planning_photoLinkLabel => 'Endereço da web';

  @override
  String get planning_photoLinkHint => 'Um pin do Pinterest, uma página ou uma imagem';

  @override
  String get planning_photoRemoveVideoTitle => 'Remover este vídeo?';

  @override
  String get planning_photoRemovePhotoTitle => 'Remover esta foto?';

  @override
  String get planning_photoRemoveMessage => 'Ele é removido para vocês dois.';

  @override
  String get planning_photoRemoveConfirm => 'Remover';

  @override
  String get planning_photoBlockTitle => 'Fotos';

  @override
  String planning_photoSemMany(String media) {
    return '$media. Deslize para navegar. Toque duas vezes para abrir.';
  }

  @override
  String planning_photoSemOne(String media) {
    return '$media. Toque duas vezes para abrir.';
  }

  @override
  String planning_photoAddingProgress(int n, int total) {
    return 'Adicionando $n de $total';
  }

  @override
  String get planning_photoAddingVideo => 'Adicionando o vídeo…';

  @override
  String get planning_photoGettingPicture => 'Buscando a imagem…';

  @override
  String get planning_photoAddPhotos => 'Adicionar fotos';

  @override
  String get planning_photoAddVideo => 'Adicionar um vídeo';

  @override
  String planning_photoViewerCount(int current, int total) {
    return '$current de $total';
  }

  @override
  String get planning_photoRemoveVideoTip => 'Remover vídeo';

  @override
  String get planning_photoRemovePhotoTip => 'Remover foto';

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
      other: '$count vídeos',
      one: '$count vídeo',
    );
    return '$_temp0';
  }

  @override
  String planning_photoCountBoth(String photos, String videos) {
    return '$photos e $videos';
  }

  @override
  String get planning_photoLinkLimit => 'Cabem até 10 fotos aqui. Remova uma para adicionar outra.';

  @override
  String get planning_photoLinkRateLimited => 'Muitos links de uma vez. Tente de novo em um minuto.';

  @override
  String get planning_photoLinkTooBig => 'Essa imagem é grande demais. Tente uma menor.';

  @override
  String get planning_photoLinkBlockRemoved => 'Este bloco de fotos foi removido.';

  @override
  String get planning_photoLinkStillWorking => 'Ainda buscando. Ela vai aparecer aqui se der certo.';

  @override
  String get planning_photoLinkNoImage => 'Não foi possível achar uma imagem nesse link. Tente o endereço da própria imagem.';

  @override
  String get planning_photoLinkFailed => 'Não foi possível adicionar essa foto agora. Tente de novo daqui a pouco.';

  @override
  String get planning_dateIdeaSection_outdoors => 'Ar livre e natureza';

  @override
  String get planning_dateIdeaSection_active => 'Ativo e esportivo';

  @override
  String get planning_dateIdeaSection_games => 'Jogos e diversão';

  @override
  String get planning_dateIdeaSection_home => 'Aconchego em casa';

  @override
  String get planning_dateIdeaSection_creative => 'Criativo';

  @override
  String get planning_dateIdeaSection_food => 'Comida e bebida';

  @override
  String get planning_dateIdeaSection_culture => 'Cultura e aprendizado';

  @override
  String get planning_dateIdeaSection_relax => 'Relaxar e se mimar';

  @override
  String get planning_dateIdeaSection_adventure => 'Aventuras e passeios';

  @override
  String get planning_dateIdeaFilter_free => 'Grátis';

  @override
  String get planning_dateIdeaFilter_atHome => 'Em casa';

  @override
  String get planning_dateIdeaFilter_daytime => 'De dia';

  @override
  String get planning_dateIdeaFilter_evening => 'À noite';

  @override
  String get planning_dateIdeaFilter_rainyDay => 'Dia de chuva';

  @override
  String get planning_recentLoadingMore => 'Carregando mais';

  @override
  String get planning_shopNew => 'Novo';

  @override
  String get planning_shopLoadingList => 'Carregando lista';

  @override
  String get planning_shopTitleFallback => 'Lista de compras';

  @override
  String get planning_shopAllTicked => 'Tudo marcado.';

  @override
  String get planning_shopAddItem => 'Adicionar item';

  @override
  String get planning_shopAddItemHint => 'Leite';

  @override
  String planning_shopEstimatedTotal(String amount) {
    return 'Total estimado $amount';
  }

  @override
  String get planning_shopDone => 'Compras concluídas';

  @override
  String get planning_shopNothingLogged => 'Nada foi registrado. Tente de novo.';

  @override
  String planning_shopLogged(String amount, String plan) {
    return '$amount registrado em $plan';
  }

  @override
  String get planning_shopThisPlan => 'este plano';

  @override
  String get planning_shopOffline => 'Você está offline. A ida ao mercado continua aberta até você voltar.';
}
