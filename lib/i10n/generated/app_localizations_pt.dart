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
  String get chat_cameraDeniedStreak => 'O Attune precisa de acesso à câmera para gravar um streak.';

  @override
  String get chat_cameraDeniedStory => 'O Attune precisa de acesso à câmera para compartilhar um story.';

  @override
  String get chat_cameraDeniedChat => 'O Attune precisa de acesso à câmera para tirar fotos e gravar vídeos.';

  @override
  String get chat_cameraNone => 'Nenhuma câmera disponível.';

  @override
  String get chat_cameraMicNeeded => 'O vídeo precisa de acesso ao microfone.';

  @override
  String get chat_cameraMicNeededPhotoOrSettings => 'O vídeo precisa de acesso ao microfone. Toque para tirar uma foto ou permita o microfone em Configurações.';

  @override
  String get chat_cameraRecordStartFailed => 'Não foi possível iniciar a gravação.';

  @override
  String get chat_cameraRecordSaveFailed => 'Não foi possível salvar essa gravação.';

  @override
  String get chat_cameraPhotoFailed => 'Não foi possível tirar essa foto.';

  @override
  String get chat_streakSendFailed => 'Não foi possível enviar esse streak.';

  @override
  String get chat_cameraPhotoSendFailed => 'Não foi possível enviar essa foto.';

  @override
  String get chat_cameraCaptureFailed => 'Não foi possível fazer essa captura.';

  @override
  String get chat_cameraClose => 'Fechar câmera';

  @override
  String get chat_openSettings => 'Abrir Configurações';

  @override
  String get chat_settings => 'Configurações';

  @override
  String get chat_cameraSwitch => 'Trocar de câmera';

  @override
  String get chat_cameraShutterHint => 'Toque para foto · Segure para vídeo';

  @override
  String get chat_cameraShutterLabelPhotoVideo => 'Tirar foto, segure para vídeo';

  @override
  String get chat_cameraShutterLabelVideo => 'Segure para gravar';

  @override
  String get chat_channelUnavailableTitle => 'Esta conversa não está disponível';

  @override
  String get chat_channelUnavailableBody => 'Ela pode ter terminado ou não está acessível agora.';

  @override
  String get chat_goBack => 'Voltar';

  @override
  String get chat_inviteCreateFailed => 'Não foi possível criar o convite.';

  @override
  String get chat_inviteUpdateFailed => 'Não foi possível atualizar seu convite.';

  @override
  String get chat_inviteLoadFailed => 'Não foi possível carregar seu convite.';

  @override
  String get chat_invitesUnavailable => 'Os convites não estão disponíveis agora. Tente de novo mais tarde.';

  @override
  String get chat_invitePartner => 'Convide seu parceiro';

  @override
  String get chat_invitePendingOverview => 'Quando seu parceiro aceitar e concluir a própria introdução, uma conversa privada será aberta para vocês dois.';

  @override
  String get chat_inviteNoneOverview => 'Boas-vindas de volta ao Attune. Para começar a fortalecer o vínculo com seu parceiro, envie um convite.';

  @override
  String get chat_invitePendingHeading => 'Seu convite\nestá pendente';

  @override
  String get chat_inviteHeading => 'Convide\nseu parceiro';

  @override
  String get chat_inviteSubheading => 'Um espaço privado para construir um vínculo mais forte.';

  @override
  String get chat_personalReflectionsSubtitle => 'Um espaço privado para o seu trabalho de reflexão. Isso nunca envia mensagens a ninguém, apenas reflexões para se curar depois de um término ou pensar com calma.';

  @override
  String get chat_personalReflections => 'Reflexões pessoais';

  @override
  String get chat_healingEntrySubtitle => 'Comece uma jornada de cura privada, mesmo que ela não tenha sido registrada no Attune.';

  @override
  String get chat_healingEntryTitle => 'Curando-se de um término?';

  @override
  String get chat_couplesOnlySubtitle => 'Uma conversa compartilhada é aberta quando você e seu parceiro estiverem conectados.';

  @override
  String get chat_couplesOnlyTitle => 'A conversa é para casais';

  @override
  String get chat_tryAgain => 'Tentar de novo';

  @override
  String get chat_signInToView => 'Entre para ver a conversa do seu relacionamento.';

  @override
  String get chat_importUnavailable => 'Os detalhes da importação não estão disponíveis agora.';

  @override
  String get chat_importFileUnreadable => 'Não foi possível ler o arquivo selecionado neste dispositivo.';

  @override
  String get chat_importExportUnreadable => 'Não conseguimos ler esta exportação do WhatsApp.';

  @override
  String get chat_importChooseSameExport => 'Escolha a mesma exportação que os dois aprovaram.';

  @override
  String get chat_importActionFailed => 'Não foi possível concluir essa ação de importação. Tente de novo.';

  @override
  String get chat_importTitle => 'Importar histórico da conversa';

  @override
  String get chat_importDeclinedTitle => 'A importação não vai prosseguir';

  @override
  String get chat_importDeclinedBody => 'Seu parceiro escolheu não prosseguir. O motivo continua privado. Um novo pedido poderá ser feito após o período de espera.';

  @override
  String get chat_importWaitingTitle => 'Aguardando seu parceiro';

  @override
  String get chat_importWaitingBody => 'Seu parceiro pode aprovar ou recusar em privado. Não há aprovação automática.';

  @override
  String get chat_importApprovedTitle => 'Importação aprovada';

  @override
  String get chat_importApprovedBody => 'Seu parceiro agora pode selecionar de novo a exportação aprovada e iniciar a importação.';

  @override
  String get chat_importHistory => 'Histórico importado';

  @override
  String chat_importProgress(int imported, int expected) {
    return '$imported de $expected mensagens';
  }

  @override
  String get chat_importConsentTitle => 'Antes de qualquer um de vocês concordar';

  @override
  String get chat_importConsentBody => 'As mensagens serão adicionadas com as datas originais. As palavras dos dois serão verificadas pelos mesmos sistemas de inteligência de relacionamento e de Segurança usados nas novas mensagens do Attune. Uma correspondência de segurança no histórico pode gerar hoje uma notificação genérica de recursos. As evidências importadas são identificadas e recebem menor confiança interpretativa. Qualquer um dos dois pode recusar em privado ou excluir o histórico importado depois.';

  @override
  String get chat_importCompleteTitle => 'Importação concluída';

  @override
  String get chat_importInProgressTitle => 'Importação em andamento';

  @override
  String get chat_importSafetyPending => 'As mensagens foram importadas. As verificações de segurança precisam terminar antes da conclusão.';

  @override
  String get chat_importCompleteBody => 'As mensagens importadas agora fazem parte desta conversa do relacionamento.';

  @override
  String get chat_importProcessing => 'A importação está sendo processada com segurança.';

  @override
  String get chat_importRevoke => 'Revogar o consentimento e remover os dados importados';

  @override
  String get chat_importDecisionTitle => 'Sua decisão';

  @override
  String get chat_importDecisionBody => 'Nenhum conteúdo de mensagem é mostrado antes de você decidir. Se você recusar, nenhum motivo é compartilhado.';

  @override
  String get chat_importApprove => 'Aprovar importação';

  @override
  String get chat_importDecline => 'Recusar';

  @override
  String get chat_delete => 'Excluir';

  @override
  String get chat_importChooseExport => 'Escolha uma exportação do WhatsApp';

  @override
  String get chat_importRequestConsent => 'Pedir o consentimento do parceiro';

  @override
  String get chat_importConsentReceived => 'Consentimento recebido';

  @override
  String get chat_importBegin => 'Iniciar importação';

  @override
  String get chat_importSelectFile => 'Selecionar .txt ou .zip';

  @override
  String get chat_importChooseDifferent => 'Escolher outra exportação';

  @override
  String chat_importTextMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens de texto',
      one: '1 mensagem de texto',
    );
    return '$_temp0';
  }

  @override
  String chat_importWhoIs(String name) {
    return '“$name” é';
  }

  @override
  String get chat_importMe => 'Eu';

  @override
  String chat_insightsTitle(String name) {
    return 'Insights de $name';
  }

  @override
  String get chat_insightsPlus => 'Os novos insights fazem parte do Plus.';

  @override
  String get chat_insightsEmptyTitle => 'Ainda não há insights de padrões compartilhados.';

  @override
  String get chat_insightsEmptyBody => 'À medida que mais dados do relacionamento se assentam, o Attune vai mostrar reflexões privadas aqui.';

  @override
  String get chat_insightsErrorTitle => 'Os insights não estão disponíveis agora.';

  @override
  String get chat_insightsErrorBody => 'Tente de novo em instantes.';

  @override
  String get chat_insightTranslator => 'Padrão de tradutor';

  @override
  String get chat_insightGeneric => 'Insight do relacionamento';

  @override
  String get chat_mediaImages => 'Imagens';

  @override
  String get chat_mediaVideos => 'Vídeos';

  @override
  String get chat_mediaAudio => 'Áudios';

  @override
  String get chat_mediaLinks => 'Links';

  @override
  String get chat_mediaDocuments => 'Documentos';

  @override
  String get chat_mediaNoLinks => 'Nenhum link ainda';

  @override
  String get chat_mediaNoDocuments => 'Nenhum documento ainda';

  @override
  String get chat_mediaImagesLoadFailed => 'Não foi possível carregar as imagens.';

  @override
  String get chat_mediaVideosLoadFailed => 'Não foi possível carregar os vídeos.';

  @override
  String get chat_mediaNoImages => 'Nenhuma imagem ainda';

  @override
  String get chat_mediaNoVideos => 'Nenhum vídeo ainda';

  @override
  String get chat_mediaAudioLoadFailed => 'Não foi possível carregar os áudios.';

  @override
  String get chat_mediaNoAudio => 'Nenhum áudio ainda';

  @override
  String get chat_searchMessages => 'Buscar mensagens';

  @override
  String get chat_searchPrompt => 'Busque mensagens nesta conversa';

  @override
  String get chat_jumpTooFar => 'Essa mensagem está longe demais para ir até ela.';

  @override
  String get chat_jumpNotFound => 'Não foi possível encontrar essa mensagem.';

  @override
  String get chat_videoNotYetPhoto => 'Ainda não é possível enviar vídeos aqui. Toque no botão de captura para tirar uma foto.';

  @override
  String get chat_photoSaveFailed => 'Não foi possível salvar essa foto.';

  @override
  String get chat_shareContact => 'Compartilhar um contato';

  @override
  String get chat_send => 'Enviar';

  @override
  String get chat_videoUnreadable => 'Não foi possível ler esse vídeo. Tente outro.';

  @override
  String get chat_photosAccessNeeded => 'O Attune precisa de acesso às suas fotos. Você pode permitir em Configurações.';

  @override
  String get chat_photoOpenFailed => 'Não foi possível abrir essa foto. Tente outra.';

  @override
  String get chat_photosSkippedOne => 'Uma foto não pôde ser aberta.';

  @override
  String chat_photosSkippedMany(int count) {
    return '$count fotos não puderam ser abertas.';
  }

  @override
  String get chat_videoLeftOutOne => 'Ainda não é possível enviar vídeos aqui, então o vídeo ficou de fora.';

  @override
  String get chat_videoLeftOutMany => 'Ainda não é possível enviar vídeos aqui, então os vídeos ficaram de fora.';

  @override
  String get chat_videoUnreadableOne => 'Um vídeo não pôde ser lido, então ficou de fora.';

  @override
  String chat_videoUnreadableMany(int count) {
    return '$count vídeos não puderam ser lidos, então ficaram de fora.';
  }

  @override
  String get chat_askAttune => 'Perguntar ao Attune';

  @override
  String get chat_askAttuneSubtitle => 'Converse sobre isso com o Attune';

  @override
  String get chat_askSupport => 'Pedir apoio';

  @override
  String get chat_askSupportSubtitle => 'Avise que você precisa de apoio';

  @override
  String get chat_hardMoment => 'Num momento difícil';

  @override
  String get chat_hardMomentSubtitle => 'Desacelerem as coisas juntos';

  @override
  String get chat_quickActions => 'Ações rápidas';

  @override
  String get chat_quickActionsSubtitle => 'Adicione ao calendário, uma nota ou uma conquista';

  @override
  String get chat_translatorUnavailable => 'Tradutor indisponível agora. Seu rascunho continua aqui.';

  @override
  String get chat_findingMessage => 'Procurando essa mensagem…';

  @override
  String get chat_readOnly => 'Esta conversa é somente leitura.';

  @override
  String get chat_bannerSyncFailed => 'Não foi possível sincronizar';

  @override
  String get chat_retry => 'Tentar de novo';

  @override
  String get chat_bannerArchived => 'Conversa arquivada';

  @override
  String get chat_bannerReadOnlyBody => 'Esta conversa é somente leitura.';

  @override
  String get chat_offline => 'Offline';

  @override
  String get chat_bannerOfflineBody => 'As mensagens ficam na fila deste aparelho até você se reconectar.';

  @override
  String get chat_bannerReadOnlyTitle => 'Somente leitura';

  @override
  String get chat_syncing => 'Sincronizando';

  @override
  String get chat_partnerActive => '\nAtivo nesta conversa';

  @override
  String get chat_quickActionsHide => 'Ocultar ações rápidas';

  @override
  String get chat_gameInviteSubtitle => 'Convide para jogar';

  @override
  String get chat_jarSaved => 'Salvo no seu pote';

  @override
  String get chat_jarRemoved => 'Removido do seu pote';

  @override
  String get chat_couldntTryAgain => 'Não foi possível fazer isso. Tente de novo.';

  @override
  String get chat_noLongerAvailable => 'Esta conversa não está mais disponível.';

  @override
  String get chat_copied => 'Copiado para a área de transferência';

  @override
  String get chat_linkCopied => 'Link copiado';

  @override
  String get chat_starFailed => 'Não foi possível destacar a mensagem. Tente de novo.';

  @override
  String get chat_unstarFailed => 'Não foi possível remover o destaque da mensagem. Tente de novo.';

  @override
  String get chat_pinFailed => 'Não foi possível fixar a mensagem. Talvez você já tenha 3 mensagens fixadas.';

  @override
  String get chat_unpinFailed => 'Não foi possível desafixar a mensagem. Tente de novo.';

  @override
  String get chat_reactFailed => 'Não foi possível adicionar sua reação. Tente de novo.';

  @override
  String get chat_unreactFailed => 'Não foi possível remover sua reação. Tente de novo.';

  @override
  String get chat_winAsk => 'Qual foi a melhor parte?';

  @override
  String get chat_deleteMessageTitle => 'Excluir mensagem?';

  @override
  String get chat_deleteMessageBody => 'Isso não pode ser desfeito.';

  @override
  String get chat_cancel => 'Cancelar';

  @override
  String get chat_deleteFailed => 'Não foi possível excluir a mensagem. Tente de novo.';

  @override
  String get chat_editMessage => 'Editar mensagem';

  @override
  String get chat_save => 'Salvar';

  @override
  String get chat_editFailed => 'Não foi possível salvar sua edição. Tente de novo.';

  @override
  String get chat_editHistoryFailed => 'Não foi possível carregar o histórico de edições agora.';

  @override
  String get chat_editHistory => 'Histórico de edições';

  @override
  String get chat_youDeletedMessage => 'Você excluiu esta mensagem';

  @override
  String get chat_messageDeleted => 'Esta mensagem foi excluída';

  @override
  String get chat_replyingToYou => 'Respondendo a você';

  @override
  String chat_replyingTo(String name) {
    return 'Respondendo a $name';
  }

  @override
  String get chat_partnerFallback => 'Parceiro';

  @override
  String get chat_yourPartnerLower => 'seu parceiro';

  @override
  String get chat_syncedJustNow => 'Sincronizado agora há pouco';

  @override
  String chat_syncedSecondsAgo(int count) {
    return 'Sincronizado há ${count}s';
  }

  @override
  String chat_syncedMinutesAgo(int count) {
    return 'Sincronizado há ${count}min';
  }

  @override
  String chat_syncedHoursAgo(int count) {
    return 'Sincronizado há ${count}h';
  }

  @override
  String chat_bannerOfflineQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens na fila. Elas serão enviadas quando você se reconectar.',
      one: '1 mensagem na fila. Ela será enviada quando você se reconectar.',
    );
    return '$_temp0';
  }

  @override
  String get chat_noRelationshipChat => 'Ainda não há uma conversa do relacionamento disponível.';

  @override
  String get chat_reload => 'Recarregar conversa';

  @override
  String get chat_ephemeralCameraDenied => 'É preciso ter acesso à câmera para gravar.';

  @override
  String get chat_ephemeralTooLong => 'Essa gravação é longa demais.';

  @override
  String get chat_ephemeralPrepareFailed => 'Não foi possível preparar esse vídeo. Tente de novo.';

  @override
  String get chat_ephemeralTooShort => 'Esse clipe é curto demais.';

  @override
  String get chat_ephemeralUnavailable => 'Esse vídeo não está mais disponível.';

  @override
  String get chat_alreadyViewed => 'Já visualizado';

  @override
  String get chat_videoPlayFailed => 'Não foi possível reproduzir este vídeo';

  @override
  String get chat_tapToClose => 'Toque para fechar';

  @override
  String get chat_addCaption => 'Adicione uma legenda';

  @override
  String get chat_goToMessage => 'Ir para a mensagem';

  @override
  String get chat_photoRetry => 'A foto não carregou. Toque para tentar de novo';

  @override
  String get chat_videoRetry => 'O vídeo não carregou. Toque para tentar de novo';

  @override
  String get chat_videoDownloading => 'Baixando vídeo';

  @override
  String chat_positionOf(int index, int total) {
    return '$index de $total';
  }

  @override
  String get chat_removeDocument => 'Remover este documento';

  @override
  String get chat_removeVideo => 'Remover este vídeo';

  @override
  String get chat_removePhoto => 'Remover esta foto';

  @override
  String chat_videoCutLength(String sending, String total) {
    return '$sending de $total serão enviados';
  }

  @override
  String get chat_trim => 'Cortar';

  @override
  String chat_videoMaxLength(int minutes) {
    return 'Os vídeos podem ter até $minutes minutos, então o início é enviado. Corte para escolher outra parte.';
  }

  @override
  String get chat_messageInfo => 'Informações da mensagem';

  @override
  String get chat_messageInfoNone => 'Ainda não há detalhes de entrega.';

  @override
  String get chat_infoDeleted => 'Excluída';

  @override
  String get chat_infoSent => 'Enviada';

  @override
  String get chat_infoEdited => 'Editada';

  @override
  String get chat_infoDelivered => 'Entregue';

  @override
  String get chat_infoRead => 'Lida';

  @override
  String get chat_infoFailed => 'Falha no envio';

  @override
  String get chat_infoViewed => 'Visualizada';

  @override
  String get chat_infoYouViewed => 'Você visualizou esta';

  @override
  String get chat_previousRelationships => 'Relacionamentos anteriores';

  @override
  String get chat_previousNone => 'Nenhum relacionamento anterior.';

  @override
  String get chat_planSearch => 'Buscar seus planos';

  @override
  String get chat_planLoadFailed => 'Não foi possível carregar seus planos. Confira sua conexão e tente de novo.';

  @override
  String get chat_planLoading => 'Carregando planos';

  @override
  String get chat_starredMessages => 'Mensagens destacadas';

  @override
  String get chat_starredNone => 'Nenhuma mensagem destacada ainda.';

  @override
  String get chat_starredLoadFailed => 'Não foi possível carregar as mensagens destacadas.';

  @override
  String get chat_streakLoadFailed => 'Não foi possível carregar este streak. Tente de novo em instantes.';

  @override
  String get chat_streakGone => 'Este streak não está mais disponível.';

  @override
  String get chat_trimVideo => 'Cortar vídeo';

  @override
  String get chat_useClip => 'Usar este clipe';

  @override
  String get chat_planNone => 'Você ainda não tem planos. As viagens, metas e noites a dois que você criar em Planejamento aparecem aqui, prontas para compartilhar.';

  @override
  String chat_infoDateAtTime(String date, String time) {
    return '$date às $time';
  }

  @override
  String get chat_signInToAccess => 'Entre para acessar a conversa.';

  @override
  String get chat_backgroundPattern => 'Padrão do Attune';

  @override
  String get chat_backgroundPatternSubtitle => 'Com padrões de dia nas datas especiais';

  @override
  String get chat_backgroundPlain => 'Liso';

  @override
  String get chat_backgroundPlainSubtitle => 'Só a cor de fundo';

  @override
  String get chat_backgroundPhoto => 'Sua foto';

  @override
  String get chat_backgroundPhotoInUse => 'Em uso. Ela fica neste celular.';

  @override
  String get chat_backgroundPhotoPick => 'Das suas fotos. Ela fica neste celular.';

  @override
  String get chat_backgroundPrivate => 'Só você vê o seu plano de fundo. Seu parceiro mantém o dele.';

  @override
  String get chat_sampleDinner => 'Jantar lá em casa hoje à noite?';

  @override
  String get chat_sampleDessert => 'Sim! Eu levo a sobremesa';

  @override
  String get chat_backgroundDim => 'Escurecer';

  @override
  String chat_percent(int value) {
    return '$value por cento';
  }

  @override
  String get chat_backgroundShowPattern => 'Mostrar padrão';

  @override
  String get chat_backgroundShowPatternSubtitle => 'Sobre a sua foto; defina a intensidade abaixo';

  @override
  String get chat_backgroundPatternOpacity => 'Opacidade do padrão';

  @override
  String chat_backgroundPatternOpacityValue(int value) {
    return 'Opacidade do padrão $value por cento';
  }

  @override
  String get chat_backgroundChooseAnother => 'Escolher outra foto';

  @override
  String get chat_happyBirthday => 'Feliz aniversário';

  @override
  String chat_sampleGreeting(String greeting) {
    return '$greeting, meu amor';
  }

  @override
  String get chat_sampleGreetingReply => 'E para você! Jantar lá em casa hoje à noite?';

  @override
  String get chat_dayGarlandCaption => 'Em Conversas e na sua conversa';

  @override
  String get chat_dayPlay => 'Ver o momento';

  @override
  String get chat_yourPartner => 'Seu parceiro';

  @override
  String get chat_dayNoteOff => 'Ative isto para ver na sua conversa no dia.';

  @override
  String get chat_dayNoteContrast => 'O Aumentar contraste está ativado, então sua conversa fica lisa. A guirlanda, a saudação e o momento ainda aparecem no dia.';

  @override
  String get chat_dayNotePhoto => 'Sua foto permanece. A guirlanda, a saudação e o momento ainda aparecem no dia; ative Mostrar padrão para ver o padrão na sua foto também.';

  @override
  String get chat_dayNotePlain => 'Sua conversa continua Lisa. A guirlanda, a saudação e o momento ainda aparecem no dia; escolha o padrão do Attune para ver o padrão também.';

  @override
  String get chat_messageHint => 'Mensagem';

  @override
  String get chat_tapToRetry => 'Toque para tentar de novo';

  @override
  String get chat_sayHello => 'Diga oi';

  @override
  String get chat_sayHelloTo => 'Diga oi para';

  @override
  String chat_sayHelloToName(String name) {
    return 'Diga oi para $name';
  }

  @override
  String get chat_emptyHint => 'Quando quiser, aqui estão algumas coisas que você pode fazer nesta conversa.';

  @override
  String get chat_contactGone => 'Este contato não está mais disponível';

  @override
  String get chat_contact => 'Contato';

  @override
  String chat_contactCardLabel(String name) {
    return 'Cartão de contato de $name';
  }

  @override
  String get chat_contactCardHint => 'Mostra como entrar em contato';

  @override
  String get chat_fileOpensHint => 'Abre o arquivo';

  @override
  String get chat_fileDownloadFailed => 'Não foi possível baixar esse arquivo. Confira sua conexão.';

  @override
  String get chat_fileGone => 'Esse arquivo não está mais disponível.';

  @override
  String get chat_stopSending => 'Parar o envio';

  @override
  String get chat_greetingOpensTogether => 'Abre o tempo de vocês juntos';

  @override
  String get chat_planRemoved => 'Este plano foi removido';

  @override
  String chat_planIn(String category) {
    return 'Plano em $category';
  }

  @override
  String get chat_plan => 'Plano';

  @override
  String get chat_planOpensHint => 'Abre o plano';

  @override
  String get chat_quickActionsClose => 'Fechar ações rápidas';

  @override
  String get chat_detailsAboutSubtitle => 'Sobre o relacionamento de vocês';

  @override
  String get chat_detailsShareLocation => 'Compartilhar minha localização';

  @override
  String get chat_detailsShareLocationSubtitle => 'Compartilha o seu bairro, nunca o seu endereço.';

  @override
  String get chat_detailsShareLocationFailed => 'Não foi possível atualizar o compartilhamento de localização. Tente de novo.';

  @override
  String get chat_detailsEnd => 'Encerrar relacionamento';

  @override
  String get chat_detailsEndSubtitle => 'Sua conversa continua legível por 30 dias e depois é encerrada';

  @override
  String get chat_detailsSearch => 'Buscar';

  @override
  String get chat_detailsSearchSubtitle => 'Procure uma mensagem nesta conversa';

  @override
  String get chat_detailsMedia => 'Mídias, documentos e links';

  @override
  String get chat_detailsMediaSubtitle => 'Mídias trocadas nesta conversa';

  @override
  String get chat_detailsStarredSubtitle => 'Mensagens que você destacou, só para você';

  @override
  String get chat_detailsExport => 'Exportar histórico da conversa';

  @override
  String get chat_detailsExportSubtitle => 'Exporte a conversa do Attune em modo somente leitura';

  @override
  String get chat_detailsImportOff => 'Não é possível importar conversas agora.';

  @override
  String get chat_detailsImportSubtitle => 'Traga uma conversa anterior de outras plataformas, como o WhatsApp';

  @override
  String get chat_detailsBackground => 'Plano de fundo da conversa';

  @override
  String get chat_detailsSeasons => 'Padrões sazonais';

  @override
  String get chat_detailsSeasonsSubtitle => 'O aniversário de vocês e as datas que vocês celebram';

  @override
  String get chat_detailsPreviousSubtitle => 'Histórico somente leitura de relacionamentos passados';

  @override
  String get chat_detailsReplays => 'Permitir repetições de streaks';

  @override
  String get chat_detailsReplaysSubtitle => 'Seu parceiro pode rever seus streaks até 3 vezes, em vez de uma só';

  @override
  String get chat_attachPhotosVideos => 'Fotos e vídeos';

  @override
  String get chat_attachCamera => 'Câmera';

  @override
  String get chat_attachPlans => 'Planos';

  @override
  String get chat_attachLocation => 'Localização';

  @override
  String get chat_micAccessNeeded => 'O Attune precisa de acesso ao microfone para enviar mensagens de voz';

  @override
  String get chat_recordStartFailed => 'Não foi possível iniciar a gravação. Tente de novo.';

  @override
  String get chat_recordSendFailed => 'Não foi possível enviar essa gravação. Tente de novo.';

  @override
  String get chat_recordHold => 'Segure para gravar uma mensagem de voz';

  @override
  String get chat_leaveAttune => 'Sair do Attune';

  @override
  String get chat_helpMeSay => 'Ajude-me a dizer isto';

  @override
  String get chat_games => 'Jogos';

  @override
  String get chat_attachments => 'Anexos';

  @override
  String get chat_sendGameInvite => 'Enviar convite de jogo';

  @override
  String get chat_sendMessage => 'Enviar mensagem';

  @override
  String get chat_jarTitle => 'Seu pote de apreço';

  @override
  String get chat_jarSubtitle => 'As notas que você guardou';

  @override
  String get chat_journalSubtitle => 'Diário de reflexão';

  @override
  String get chat_planningStart => 'Comecem a planejar juntos';

  @override
  String get chat_togetherAddHint => 'Adicione a data em que vocês ficaram juntos';

  @override
  String get chat_togetherOpenHint => 'O tempo de vocês juntos';

  @override
  String get chat_daysTop => 'dias';

  @override
  String get chat_daysBottom => 'juntos';

  @override
  String get chat_seeAll => 'Ver tudo';

  @override
  String get chat_calendar => 'Calendário';

  @override
  String get chat_loading => 'Carregando conversa';

  @override
  String get chat_linkOpenFailed => 'Não foi possível abrir esse link.';

  @override
  String chat_todayAtTime(String time) {
    return 'Hoje às $time';
  }

  @override
  String get chat_reply => 'Responder';

  @override
  String get chat_copy => 'Copiar';

  @override
  String get chat_copyLink => 'Copiar link';

  @override
  String get chat_unstar => 'Remover destaque';

  @override
  String get chat_star => 'Destacar';

  @override
  String get chat_unpin => 'Desafixar';

  @override
  String get chat_pin => 'Fixar';

  @override
  String get chat_info => 'Info';

  @override
  String get chat_jarRemove => 'Remover do meu pote';

  @override
  String get chat_jarSave => 'Salvar no meu pote';

  @override
  String get chat_edit => 'Editar';

  @override
  String chat_importDateRange(String from, String to) {
    return '$from a $to';
  }

  @override
  String chat_photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String chat_mediaPhotosAndVideos(int photos, int videos) {
    String _temp0 = intl.Intl.pluralLogic(
      photos,
      locale: localeName,
      other: '$photos fotos',
      one: '1 foto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      videos,
      locale: localeName,
      other: '$videos vídeos',
      one: '1 vídeo',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String chat_mediaGroupLabel(String summary, int index, int total) {
    return '$summary. Item $index de $total. Deslize na horizontal para navegar. Toque duas vezes para abrir.';
  }

  @override
  String get chat_dateToday => 'Hoje';

  @override
  String get chat_dateYesterday => 'Ontem';

  @override
  String get chat_seasonNewYear => 'Ano-Novo';

  @override
  String get chat_seasonValentines => 'Dia dos Namorados';

  @override
  String get chat_seasonChristmas => 'Natal';

  @override
  String get chat_seasonEaster => 'Páscoa';

  @override
  String get chat_seasonRamadan => 'Ramadã';

  @override
  String get chat_seasonEidAlFitr => 'Eid al-Fitr';

  @override
  String get chat_seasonEidAlAdha => 'Eid al-Adha';

  @override
  String get chat_seasonNewYearWhen => 'De 31 de dezembro a 2 de janeiro';

  @override
  String get chat_seasonValentinesWhen => '14 de fevereiro';

  @override
  String get chat_seasonChristmasWhen => 'De 24 a 26 de dezembro';

  @override
  String get chat_seasonEasterWhen => 'De Sexta-feira Santa a Segunda-feira de Páscoa';

  @override
  String get chat_seasonRamadanWhen => 'O mês inteiro';

  @override
  String get chat_seasonEidAlFitrWhen => 'Os 3 dias após o Ramadã';

  @override
  String get chat_seasonEidAlAdhaWhen => 'Os 4 dias do Eid';

  @override
  String get chat_seasonsPhotoNote => 'Usando sua foto. No dia, a guirlanda, a saudação e o momento ainda aparecem; o padrão do dia aparece quando você ativa Mostrar padrão para a sua foto.';

  @override
  String get chat_seasonsFooter => 'Só você vê as suas escolhas. Elas ficam neste celular. O Ramadã e o Eid seguem o calendário Umm al-Qura, então podem ter um dia de diferença em relação à observação da lua na sua região.';

  @override
  String get chat_previewAnniversary => 'Ver prévia do aniversário de relacionamento';

  @override
  String get chat_previewAnniversaryGreeting => 'Feliz aniversário de relacionamento 💛';

  @override
  String get chat_previewMilestone => 'Ver prévia do marco';

  @override
  String get chat_previewMilestoneGreeting => 'Dia 1.000 juntos 💛';

  @override
  String get chat_previewBirthday => 'Ver prévia do aniversário';

  @override
  String get chat_previewBirthdayGreeting => 'Aniversário de Ama 🎂';

  @override
  String get chat_seasonsAnniversary => 'Aniversário de relacionamento e marcos';

  @override
  String get chat_seasonsAnniversarySubtitle => 'O aniversário de vocês, os aniversários que você salvou, o dia 90, 6 meses, o dia 500 e depois a cada 1.000 dias';

  @override
  String get chat_preview => 'Prévia';

  @override
  String chat_videoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vídeos',
      one: '1 vídeo',
    );
    return '$_temp0';
  }

  @override
  String chat_overLimitPaste(String limit) {
    return 'Isso era longo demais para colar por inteiro. Mantivemos o que cabe no limite de $limit caracteres.';
  }

  @override
  String chat_messageTooLong(String limit) {
    return 'Essa mensagem é longa demais. O limite é de $limit caracteres. Reduza um pouco e tente de novo.';
  }

  @override
  String chat_unreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens não lidas',
      one: '1 mensagem não lida',
    );
    return '$_temp0';
  }

  @override
  String chat_jumpToNewestCount(int count) {
    return 'Ir para a mais recente, $count nova(s)';
  }

  @override
  String get chat_jumpToNewest => 'Ir para a mensagem mais recente';

  @override
  String chat_reactionMine(String emoji) {
    return 'Sua reação $emoji';
  }

  @override
  String chat_reactionPartner(String emoji) {
    return 'Reação do parceiro $emoji';
  }

  @override
  String get chat_statusQueued => 'Na fila';

  @override
  String get chat_statusSending => 'Enviando';

  @override
  String get chat_statusFailed => 'Falhou';

  @override
  String chat_messageStatus(String status) {
    return 'Status da mensagem: $status';
  }

  @override
  String get chat_streakPlay => 'Reproduzir';

  @override
  String chat_streakPlayCount(int count) {
    return 'Reproduzir ${count}x';
  }

  @override
  String get chat_videoCancelling => 'Cancelando…';

  @override
  String get chat_videoPrepareHint => 'Isso pode levar um instante para clipes mais longos.';

  @override
  String chat_voiceSpokenPosition(String position, String total) {
    return '$position de $total';
  }

  @override
  String chat_voiceSpokenSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segundos',
      one: '1 segundo',
    );
    return '$_temp0';
  }

  @override
  String chat_voiceSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String chat_voiceSpokenMinutesSeconds(int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '1 minuto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '1 segundo',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String chat_voiceSpeed(String speed) {
    return 'Velocidade de reprodução $speed';
  }

  @override
  String get chat_storyGone => 'Story não está mais disponível';

  @override
  String get chat_importedFromWhatsApp => 'Importada do WhatsApp';

  @override
  String get chat_originalDeleted => 'Mensagem original excluída';

  @override
  String get chat_reactionsSearch => 'Buscar reações';

  @override
  String get chat_reactionsNone => 'Nenhuma reação encontrada';

  @override
  String get chat_back => 'Voltar';

  @override
  String get chat_noticedNoteLabel => 'Uma nota de Eu percebi';

  @override
  String get chat_winLabel => 'Uma conquista';

  @override
  String get chat_videoExpired => 'Vídeo expirado';

  @override
  String get chat_unsupportedMessage => 'Mensagem não compatível';

  @override
  String get chat_editedOpensHistory => 'Editada. Mostra o histórico de edições';

  @override
  String get chat_moveUp => 'Mover para cima';

  @override
  String get chat_moveDown => 'Mover para baixo';

  @override
  String get chat_cancelReply => 'Cancelar resposta';

  @override
  String get chat_streakNotSentLabel => 'Streak não enviado';

  @override
  String get chat_notSentRetry => 'Não enviado. Toque para tentar de novo';

  @override
  String get chat_notSent => 'Não enviado';

  @override
  String get chat_streakExpired => 'Streak expirado';

  @override
  String get chat_streakLockHint => 'Deslize para cima para gravar sem segurar';

  @override
  String get chat_videoPlayRetry => 'Não foi possível reproduzir o vídeo. Toque para tentar de novo.';

  @override
  String get chat_videoPreparing => 'Preparando vídeo';

  @override
  String get chat_voicePlayFailed => 'Não foi possível reproduzir essa mensagem de voz';

  @override
  String get chat_voiceLoading => 'Carregando mensagem de voz';

  @override
  String get chat_voicePause => 'Pausar mensagem de voz';

  @override
  String get chat_voicePlay => 'Reproduzir mensagem de voz';

  @override
  String get chat_voicePosition => 'Posição da mensagem de voz';

  @override
  String get chat_recordReleaseCancelLabel => 'Solte para cancelar a gravação';

  @override
  String chat_recordingSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '1 segundo',
    );
    return 'Gravando mensagem de voz, $_temp0';
  }

  @override
  String get chat_recordDelete => 'Excluir gravação';

  @override
  String get chat_recordReleaseCancel => 'Solte para cancelar';

  @override
  String get chat_recordSlideCancel => 'deslize para cancelar';

  @override
  String get chat_recordResume => 'Retomar gravação';

  @override
  String get chat_recordPause => 'Pausar gravação';

  @override
  String get chat_recordSend => 'Enviar mensagem de voz';

  @override
  String get chat_editHistoryCurrent => 'Atual';

  @override
  String get chat_homeJournals => 'Diários';

  @override
  String get chat_homeTogether => 'Juntos';

  @override
  String get chat_close => 'Fechar';

  @override
  String get chat_loadingLabel => 'Carregando';

  @override
  String get chat_fileOpening => 'Abrindo';

  @override
  String get chat_share => 'Compartilhar';

  @override
  String get chat_starred => 'Destacada';

  @override
  String get chat_remove => 'Remover';

  @override
  String get chat_previewNone => 'Nenhuma mensagem ainda';

  @override
  String chat_previewPlanNamed(String name) {
    return 'Plano: $name';
  }

  @override
  String get chat_previewDocument => 'Documento';

  @override
  String chat_previewDocumentNamed(String name) {
    return 'Documento: $name';
  }

  @override
  String get chat_previewAskedMine => 'Você perguntou onde está';

  @override
  String get chat_previewAskedTheirs => 'Perguntou onde você está';

  @override
  String get chat_previewPhoto => 'Foto';

  @override
  String get chat_previewVideo => 'Vídeo';

  @override
  String get chat_previewVoice => 'Mensagem de voz';

  @override
  String get chat_previewStreak => 'Streak';

  @override
  String get chat_previewGame => 'Jogo';

  @override
  String get chat_previewLocation => 'Localização';

  @override
  String get chat_previewLiveLocation => 'Localização em tempo real';

  @override
  String get chat_previewWin => 'Conquista';

  @override
  String chat_previewWithCaption(String label, String caption) {
    return '$label: $caption';
  }

  @override
  String get chat_seenReceiptsTitle => 'Mostrar quando vimos algo';

  @override
  String get chat_seenReceiptsAsk1Line => 'As confirmações de leitura começam desativadas. Vocês podem ativá-las juntos quando quiserem.';

  @override
  String get chat_seenReceiptsFailure => 'Não foi possível atualizar esta configuração. Tente de novo.';

  @override
  String get chat_seenReceiptsOn => 'Ativado para vocês dois. As marcas de leitura e de story visto aparecem. Qualquer um de vocês pode desativar.';

  @override
  String get chat_seenReceiptsMineOn => 'Será ativado quando vocês dois tiverem ativado.';

  @override
  String get chat_seenReceiptsOff => 'Desativado. As marcas de leitura e de story visto ficam ocultas para vocês dois. Vocês podem ativá-las juntos quando quiserem.';

  @override
  String get chat_archivedReason => 'Esta conversa foi arquivada e não está mais disponível.';

  @override
  String get chat_readOnlyReason => 'Esta conversa do relacionamento é somente leitura.';

  @override
  String get chat_jarOpensHint => 'Abre o pote';

  @override
  String get chat_couplesTitle => 'Couples';

  @override
  String get chat_streakSending => 'Enviando…';

  @override
  String get chat_streakOpened => 'Aberto';

  @override
  String chat_secondsShort(int count) {
    return '${count}s';
  }

  @override
  String get chat_fileFallbackName => 'Arquivo';

  @override
  String get chat_greetingNewYear => 'Feliz Ano-Novo';

  @override
  String get chat_greetingValentines => 'Feliz Dia dos Namorados';

  @override
  String get chat_greetingChristmas => 'Feliz Natal';

  @override
  String get chat_greetingEaster => 'Feliz Páscoa';

  @override
  String get chat_greetingRamadan => 'Ramadan Mubarak';

  @override
  String get chat_greetingEid => 'Eid Mubarak';

  @override
  String get chat_greetingAnniversary => 'Feliz aniversário de relacionamento 💛';

  @override
  String get chat_greetingSixMonths => '6 meses juntos 💛';

  @override
  String chat_greetingDayCount(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    return 'Dia $daysString juntos 💛';
  }

  @override
  String chat_greetingBirthday(String title) {
    return '$title 🎂';
  }

  @override
  String get chat_errOffline => 'Parece que você está offline. Sua mensagem será enviada quando você se reconectar.';

  @override
  String get chat_errNoAccess => 'Você não tem mais acesso a esta conversa.';

  @override
  String get chat_errArchived => 'Esta conversa foi arquivada.';

  @override
  String get chat_errPayloadInvalid => 'Não foi possível enviar esta mensagem.';

  @override
  String get chat_errVoiceTooLong => 'Essa mensagem de voz é longa demais para ser enviada.';

  @override
  String get chat_errVideoTooLarge => 'Esse vídeo é grande demais para ser enviado — tente um clipe mais curto.';

  @override
  String get chat_errFileTooLarge => 'Esse arquivo tem mais de 25 MB, então não pode ser enviado.';

  @override
  String get chat_errPhotoTooLarge => 'Essa foto é grande demais para ser enviada.';

  @override
  String get chat_errVoiceFailed => 'Não foi possível enviar essa mensagem de voz. Tente gravá-la de novo.';

  @override
  String get chat_errVideoFailed => 'Não foi possível enviar esse vídeo. Tente outro.';

  @override
  String get chat_errFileFailed => 'Não foi possível enviar esse arquivo. Tente outro.';

  @override
  String get chat_errImageFailed => 'Não foi possível enviar essa imagem. Tente outra.';

  @override
  String get chat_errRateLimited => 'Você está enviando muito rápido. Aguarde um instante e tente de novo.';

  @override
  String get chat_errUnavailable => 'A conversa está temporariamente indisponível. Tente de novo em instantes.';

  @override
  String get chat_errNotSent => 'Mensagem não enviada. Toque para tentar de novo.';

  @override
  String get chat_errLoadOffline => 'Parece que você está offline. Suas mensagens serão atualizadas quando você se reconectar.';

  @override
  String get chat_errLoadFailed => 'Não foi possível carregar suas mensagens agora. Tente de novo em instantes.';

  @override
  String get chat_errConversationGone => 'Esta conversa não está mais disponível.';

  @override
  String get chat_errConversationGoneAccount => 'Esta conversa não está mais disponível para esta conta.';

  @override
  String get chat_errImageGone => 'Essa imagem não está mais disponível.';

  @override
  String get chat_errVoiceGone => 'Essa mensagem de voz não está mais disponível.';

  @override
  String get chat_errFileGone => 'Esse arquivo não está mais disponível.';

  @override
  String get chat_errStreakGone => 'Esse streak não está mais disponível.';

  @override
  String get chat_errVideoGone => 'Esse vídeo não está mais disponível.';

  @override
  String get chat_errVideoTooLongSend => 'Esse vídeo é longo demais para ser enviado.';

  @override
  String get chat_errImageType => 'Esse tipo de arquivo não é compatível. Escolha uma imagem JPG, PNG ou WebP.';

  @override
  String get chat_errImageTooLarge => 'Essa imagem é grande demais para ser enviada. Tente uma menor.';

  @override
  String get chat_errImageUnreadable => 'Não foi possível ler essa imagem. Tente outra.';

  @override
  String get chat_errVideoType => 'Esse tipo de arquivo não é compatível. Escolha um vídeo MP4 ou MOV.';

  @override
  String get chat_errVideoOver500 => 'Esse vídeo tem mais de 500 MB. Corte-o ou comprima-o antes de enviar.';

  @override
  String get chat_errVideoCompress => 'Não foi possível comprimir esse vídeo o bastante para enviá-lo. Tente cortá-lo para ficar mais curto.';

  @override
  String get chat_errVideoOver3Min => 'Esse vídeo é longo demais. Corte-o para 3 minutos ou menos.';

  @override
  String get chat_errClipTooShort => 'Esse clipe é curto demais para ser enviado.';

  @override
  String get chat_errVideoUnreadable => 'Não foi possível ler esse vídeo. Tente outro.';

  @override
  String get chat_errVideoPrepare => 'Não foi possível preparar esse vídeo. Tente de novo.';

  @override
  String get chat_errMediaPrepare => 'Não foi possível preparar essa mídia. Tente escolhê-la de novo.';

  @override
  String get chat_errUnsentOne => 'Sua mensagem não enviada não pode ser entregue — esta conversa agora é somente leitura. Você pode removê-la.';

  @override
  String chat_errUnsentMany(int count) {
    return 'Suas $count mensagens não enviadas não podem ser entregues — esta conversa agora é somente leitura. Você pode removê-las.';
  }

  @override
  String get chat_fileUnsupported => 'Esse tipo de arquivo não pode ser enviado aqui. Você pode enviar arquivos PDF, Word, Excel, PowerPoint, texto e CSV.';

  @override
  String get chat_fileTooLarge => 'Esse arquivo tem mais de 25 MB, então não pode ser enviado aqui.';

  @override
  String get chat_fileUnreadable => 'Não foi possível abrir esse arquivo. Tente outro.';

  @override
  String get chat_fileLeftOutOne => 'Um dos documentos não pôde ser enviado, então ficou de fora. Você pode enviar arquivos PDF, Word, Excel, PowerPoint, texto e CSV de até 25 MB.';

  @override
  String chat_fileLeftOutMany(int count) {
    return '$count dos documentos não puderam ser enviados, então ficaram de fora. Você pode enviar arquivos PDF, Word, Excel, PowerPoint, texto e CSV de até 25 MB.';
  }

  @override
  String get chat_importErrEmptyOrLarge => 'Esta exportação está vazia ou excede o tamanho de arquivo permitido.';

  @override
  String get chat_importErrFileType => 'Escolha uma exportação .txt ou .zip do WhatsApp sem mídia.';

  @override
  String get chat_importErrParticipants => 'Esta exportação contém mais de dois nomes de participantes.';

  @override
  String get chat_importErrTooManyMessages => 'Esta exportação contém mais mensagens do que podem ser importadas com segurança.';

  @override
  String get chat_importErrNotTwoPerson => 'Não conseguimos ler isto como uma exportação de WhatsApp de duas pessoas.';

  @override
  String get chat_importErrArchiveText => 'O arquivo do WhatsApp deve conter exatamente uma exportação de texto.';

  @override
  String get chat_importErrTextTooLarge => 'A exportação de texto é grande demais.';

  @override
  String get chat_importErrDate => 'Não conseguimos ler uma das datas desta exportação do WhatsApp.';

  @override
  String get chat_nameEnter => 'Digite um nome para a sua conversa.';

  @override
  String get chat_nameTooLong => 'Use menos de 30 caracteres.';

  @override
  String get chat_you => 'Você';

  @override
  String get chat_streakExpiredShort => 'Expirado';
}
