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
  String get healing_journeyTitle => 'Healing journey';

  @override
  String get healing_docsTooltip => 'Docs';

  @override
  String healing_loadError(String error) {
    return 'Error: $error';
  }

  @override
  String get healing_journeyComplete => '✨ Journey complete';

  @override
  String healing_stageOfFive(int stage) {
    return 'Stage $stage of 5';
  }

  @override
  String get healing_continueArrow => 'Continue →';

  @override
  String get healing_emptyTitle => 'When you\'re ready, a healing journey is available. This private journey is here for you when you need it.';

  @override
  String get healing_emptySubtitle => 'Healing Mode becomes available after an ended relationship or a previously saved journey.';

  @override
  String get healing_startJourney => 'Start journey';

  @override
  String get healing_stageLabelReflect => 'Reflect';

  @override
  String get healing_stageLabelPostMortem => 'Post-mortem';

  @override
  String get healing_stageLabelPatterns => 'Patterns';

  @override
  String get healing_stageLabelPortrait => 'Portrait';

  @override
  String get healing_stageLabelReadiness => 'Readiness';

  @override
  String get healing_stageTitleReflection => 'Reflection';

  @override
  String get healing_stageTitleRelationshipReflection => 'Relationship reflection';

  @override
  String get healing_stageTitlePatternAwareness => 'Pattern awareness';

  @override
  String get healing_stageTitlePortrait => 'Your personal pattern portrait';

  @override
  String get healing_stageTitleReadiness => 'Readiness check-in';

  @override
  String get healing_stageDescReflection => 'Take a moment to reflect on what you learned from this relationship.';

  @override
  String get healing_stageDescPostMortem => 'A grounded, non-blaming observation about patterns that were present.';

  @override
  String get healing_stageDescPatterns => 'Your quiz dimensions and relationship tendencies, with clear source labels.';

  @override
  String get healing_stageDescPortrait => 'A warm synthesis of how you show up in relationships.';

  @override
  String get healing_stageDescReadiness => 'Seven self-reflection questions to check in with yourself.';

  @override
  String get healing_retakeButton => 'Retake readiness check-in';

  @override
  String healing_retakeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'You can retake this in $days days.',
      one: 'You can retake this in 1 day.',
    );
    return '$_temp0';
  }

  @override
  String get healing_notTakenYet => 'Not taken yet';

  @override
  String healing_styleWithTraits(String primary, String secondary) {
    return '$primary with $secondary traits';
  }

  @override
  String healing_styleTendency(String style) {
    return '$style tendency';
  }

  @override
  String healing_styleWithSupport(String primary, String secondary) {
    return '$primary with $secondary support';
  }

  @override
  String get healing_patternsHeading => 'Here is what to watch for next time:';

  @override
  String get healing_patternsNote => 'These are patterns, not labels. You can grow and change.';

  @override
  String get healing_attachmentStyle => 'Attachment style';

  @override
  String get healing_basedOnAttachmentQuiz => 'Based on your attachment quiz';

  @override
  String get healing_completeAttachmentQuiz => 'Complete your attachment quiz for insights';

  @override
  String get healing_communicationTendency => 'Communication tendency';

  @override
  String get healing_basedOnCommunicationQuiz => 'Based on your communication quiz';

  @override
  String get healing_completeCommunicationQuiz => 'Complete your communication quiz for insights';

  @override
  String get healing_conflictTendency => 'In conflict, you tend to:';

  @override
  String get healing_basedOnConflictQuiz => 'Based on your conflict quiz';

  @override
  String get healing_completeConflictQuiz => 'Complete your conflict quiz for insights';

  @override
  String get healing_skipForNow => 'Skip for now';

  @override
  String get healing_skip => 'Skip';

  @override
  String healing_saveFailed(String error) {
    return 'Failed to save: $error';
  }

  @override
  String healing_completeFailed(String error) {
    return 'Failed to complete: $error';
  }

  @override
  String healing_submitFailed(String error) {
    return 'Failed to submit: $error';
  }

  @override
  String get healing_portraitTitle => 'Personal pattern portrait';

  @override
  String get healing_portraitCreating => 'Creating your portrait...';

  @override
  String get healing_portraitHowYouShowUp => 'How you show up in relationships:';

  @override
  String get healing_portraitFamiliar => 'What part of this feels familiar?';

  @override
  String get healing_portraitHint => 'Write your thoughts here...';

  @override
  String get healing_portraitNone => 'No portrait available yet.';

  @override
  String get healing_portraitContinueOwnPace => 'Continue at your own pace.';

  @override
  String get healing_portraitReady => 'Ready to see a grounded portrait of your relationship tendencies?';

  @override
  String get healing_portraitSave => 'Save portrait →';

  @override
  String get healing_portraitGenerate => 'Generate portrait';

  @override
  String get healing_anticipation1 => 'Reading back through what you shared...';

  @override
  String get healing_anticipation2 => 'Noticing patterns...';

  @override
  String get healing_anticipation3 => 'Looking for what this revealed...';

  @override
  String get healing_anticipation4 => 'Putting it into words...';

  @override
  String get healing_postMortemPattern => 'One pattern that surfaced:';

  @override
  String healing_confidence(String level) {
    String _temp0 = intl.Intl.selectLogic(
      level,
      {
        'high': 'Confidence: HIGH',
        'medium': 'Confidence: MEDIUM',
        'low': 'Confidence: LOW',
        'other': 'Confidence: $level',
      },
    );
    return '$_temp0';
  }

  @override
  String get healing_basedOnAvailableData => 'Based on available data';

  @override
  String get healing_postMortemNotJudgment => 'This is based on shared data. It is not a judgment.';

  @override
  String get healing_postMortemNotEnough => 'There is not enough information for a grounded reflection yet.';

  @override
  String get healing_postMortemReady => 'Ready for a grounded reflection on the relationship dynamic?';

  @override
  String get healing_postMortemPrivate => 'This analysis is private and based on shared data.';

  @override
  String get healing_postMortemGenerate => 'Generate reflection';

  @override
  String get healing_scaleNotAtAll => 'Not at all';

  @override
  String get healing_scaleALittle => 'A little';

  @override
  String get healing_scaleSomewhat => 'Somewhat';

  @override
  String get healing_scaleMostly => 'Mostly';

  @override
  String get healing_scaleCompletely => 'Completely';

  @override
  String get healing_readinessQ1 => 'I have made space to reflect on the relationship.';

  @override
  String get healing_readinessQ2 => 'I can describe my own part in the relationship dynamic without taking all the blame.';

  @override
  String get healing_readinessQ3 => 'I can name qualities and boundaries that matter to me in a future relationship.';

  @override
  String get healing_readinessQ4 => 'Interest in meeting someone new feels like a choice, not only an escape from this ending.';

  @override
  String get healing_readinessQ5 => 'Thoughts about the ending feel manageable enough for everyday life.';

  @override
  String get healing_readinessQ6 => 'I feel curious, rather than pressured, about meeting someone new.';

  @override
  String get healing_readinessQ7 => 'I can spend time on my own without it deciding my worth.';

  @override
  String get healing_readinessHeading => 'Check in with yourself';

  @override
  String get healing_readinessDisclaimer => 'This check-in reflects your answers today. It cannot determine whether you are healed or ready.';

  @override
  String get healing_readinessCompleteWithoutScore => 'Complete without score';

  @override
  String get healing_readinessSubmit => 'Submit';

  @override
  String get healing_readinessDoneTitle => 'Check-in complete';

  @override
  String get healing_readinessScoreLabel => 'Check-in score';

  @override
  String healing_readinessScoringVersion(String version) {
    return 'Scoring version: $version';
  }

  @override
  String get healing_readinessNotClinical => 'This is a self-reflection indicator, not a clinical assessment.';

  @override
  String get healing_readinessToCompletion => 'Continue to journey completion →';

  @override
  String get healing_readinessBack => 'Back to journey';

  @override
  String get healing_resultMoreToExplore => 'Your answers suggest there may be more you want to explore. Go at your own pace.';

  @override
  String get healing_resultComplete => 'Your check-in is complete. Healing stays here whenever you want it.';

  @override
  String get healing_reflectionTitle => 'Reflection';

  @override
  String get healing_reflectionSave => 'Save';

  @override
  String get healing_reflectionPrivateNote => 'This is private to you. Your answers will not be shared.';

  @override
  String get healing_reflectionIntro => 'Take a moment to reflect on what you learned.';

  @override
  String get healing_reflectionHint => 'Type your answer';

  @override
  String get healing_reflectionExamples => 'Examples';

  @override
  String get healing_reflectionSaved => 'Progress saved';

  @override
  String get healing_reflectionComplete => 'Complete reflection →';

  @override
  String get healing_reflectionQ1 => 'What do you want to understand about what happened?';

  @override
  String get healing_reflectionQ2 => 'What did you learn about yourself?';

  @override
  String get healing_reflectionQ3 => 'What would you like to carry forward?';

  @override
  String get healing_reflectionEx1a => 'Whether it ended because of something fixable or something fundamental';

  @override
  String get healing_reflectionEx1b => 'My part in how things went, not just theirs';

  @override
  String get healing_reflectionEx1c => 'Why I stayed as long as I did';

  @override
  String get healing_reflectionEx2a => 'I go quiet instead of saying what I actually need';

  @override
  String get healing_reflectionEx2b => 'I mistook intensity for closeness';

  @override
  String get healing_reflectionEx2c => 'I\'m more capable of being alone than I thought';

  @override
  String get healing_reflectionEx3a => 'Speaking up earlier instead of waiting until I\'m resentful';

  @override
  String get healing_reflectionEx3b => 'That it\'s okay to need reassurance sometimes';

  @override
  String get healing_reflectionEx3c => 'A clearer sense of what I won\'t compromise on next time';

  @override
  String get healing_selfReportError => 'Could not start your healing journey. Please try again.';

  @override
  String get healing_selfReportTitle => 'Healing from a breakup?';

  @override
  String get healing_selfReportBody => 'Start a private healing journey, even if it wasn\'t tracked in Attune.';

  @override
  String get healing_selfReportDateHint => 'If you don\'t remember the exact date, you can select any date in that month that\'s closer.';

  @override
  String get healing_selfReportHappenedOn => 'Happened on:';

  @override
  String get healing_selfReportWhen => 'When did this happen?';

  @override
  String get healing_selfReportStart => 'Start healing journey';

  @override
  String get healing_fairUse => 'That\'s a lot for today — more tomorrow.';

  @override
  String healing_generateFailed(String error) {
    return 'Failed to generate: $error';
  }

  @override
  String get pulse_dimCommunication => 'Communication';

  @override
  String get pulse_dimCommunicationShort => 'Comm';

  @override
  String get pulse_dimCommunicationDesc => 'How clearly and kindly you express yourselves';

  @override
  String get pulse_dimConnection => 'Connection';

  @override
  String get pulse_dimConnectionShort => 'Conn';

  @override
  String get pulse_dimConnectionDesc => 'Emotional closeness and warmth';

  @override
  String get pulse_dimConflictHealth => 'Conflict Health';

  @override
  String get pulse_dimConflictHealthShort => 'Conflict';

  @override
  String get pulse_dimConflictHealthDesc => 'How well you navigate disagreements';

  @override
  String get pulse_dimAlignment => 'Alignment';

  @override
  String get pulse_dimAlignmentShort => 'Align';

  @override
  String get pulse_dimAlignmentDesc => 'Shared values and direction';

  @override
  String get pulse_dimEmotionalSafety => 'Emotional safety';

  @override
  String get pulse_conflictHealthTitle => 'Conflict health';

  @override
  String pulse_weightLine(int percent) {
    return 'Counts for $percent% of the shared score.';
  }

  @override
  String get pulse_emotionalSafetyPrivateNote => 'Emotional safety is not part of the shared score. Each of you sees your own in Your week.';

  @override
  String pulse_scoreOutOf(int score) {
    return 'Score: $score/100';
  }

  @override
  String get pulse_limitedData => 'Limited data — this will improve with more logged moments and time as we learn from your conversations.';

  @override
  String get pulse_close => 'Close';

  @override
  String get pulse_refreshUnderHour => 'You can refresh again in under an hour.';

  @override
  String pulse_refreshInHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return 'You can refresh again in about $_temp0.';
  }

  @override
  String get pulse_refreshFailed => 'Couldn\'t refresh Pulse. Try again.';

  @override
  String get pulse_checkinCompleteTitle => 'Check-in complete';

  @override
  String get pulse_checkinSavedTitle => 'Check-in saved';

  @override
  String get pulse_checkinSavedBody => 'Your weekly reflection has been saved. Only you can see your answers; they show in Your week on Pulse.';

  @override
  String get pulse_backToChat => 'Back to chat';

  @override
  String get pulse_weeklyCheckin => 'Weekly check-in';

  @override
  String get pulse_bannerBody => 'A private weekly check-in, just for you. It takes about 60 seconds.';

  @override
  String get pulse_openCheckin => 'Open check-in';

  @override
  String get pulse_pausedTitle => 'Pulse is paused';

  @override
  String get pulse_pausedBody => 'Nothing is computed or shown while your relationship is paused.';

  @override
  String get pulse_yourWeeksTitle => 'Your weeks';

  @override
  String get pulse_yourWeeksEmpty => 'Your weeks show here after your first check-ins.';

  @override
  String get pulse_yourWeeksLocked => 'Your weeks are part of Solo.';

  @override
  String get pulse_yourWeeksIntro => 'Emotional safety, week by week. Only you see this.';

  @override
  String get pulse_yourWeeksSubtitle => 'Your own score, week by week';

  @override
  String get pulse_identityHint => '\"Choose a couple tag like Japerl34\" or \"TeamNogre\".';

  @override
  String get pulse_nameUpdateFailed => 'Couldn\'t update the name — try again.';

  @override
  String get pulse_photoRejected => 'That photo couldn\'t be used — try a different one.';

  @override
  String get pulse_photoUpdated => 'Chat photo updated.';

  @override
  String get pulse_photoUpdateFailed => 'Couldn\'t update the photo — try again.';

  @override
  String get pulse_editChatIdentity => 'Edit chat identity';

  @override
  String get pulse_changePhoto => 'Change photo';

  @override
  String get pulse_coupleNameLabel => 'Couple name';

  @override
  String get pulse_coupleNameHint => 'e.g. Japerl34';

  @override
  String get pulse_saving => 'Saving…';

  @override
  String get pulse_saved => 'Saved';

  @override
  String get pulse_nameVisibleToBoth => 'Visible to both of you. Either partner can change this at any time.';

  @override
  String get pulse_lastUpdatedLabel => 'Last updated date';

  @override
  String pulse_loadError(String error) {
    return 'Error: $error';
  }

  @override
  String get pulse_scoreCardTitle => 'Score';

  @override
  String get pulse_learnMore => 'Learn more';

  @override
  String get pulse_relationshipCenter => 'Relationship Center';

  @override
  String get pulse_dimensionsTitle => 'Dimensions';

  @override
  String get pulse_historyLocked => 'Pulse history is part of Plus.';

  @override
  String get pulse_noScoreTitle => 'No score yet';

  @override
  String get pulse_noScoreBody => 'Your first Pulse score appears once you have a little shared history — log moments, chat and play games together.';

  @override
  String get pulse_earlyTitle => 'Early days';

  @override
  String get pulse_earlyBody => 'Based on early data. It gets more accurate as you log more moments, keep chatting and play together.';

  @override
  String get pulse_noDataTitle => 'No pulse score yet';

  @override
  String get pulse_noDataBody => 'Log a moment together\nto start your relationship pulse.';

  @override
  String get pulse_startCheckin => 'Start check-in';

  @override
  String get pulse_logFirstMoment => 'Log your first moment';

  @override
  String get pulse_notYet => 'Not yet';

  @override
  String get pulse_checkinRowSubtitle => 'Five quick questions. Takes about 60 seconds.';

  @override
  String get pulse_outsidePerspectiveTitle => 'A trained outside perspective';

  @override
  String get pulse_outsidePerspectiveSubtitle => 'What couples counselling is, and how to find it';

  @override
  String get pulse_tipsTitle => 'Relationship tips';

  @override
  String pulse_tipsSubtitle(String couple) {
    return 'Ideas curated for $couple';
  }

  @override
  String get pulse_attachmentTitle => 'Attachment style';

  @override
  String get pulse_attachmentSubtitle => 'How you tend to show up in closeness';

  @override
  String get pulse_statPulse => 'Pulse';

  @override
  String get pulse_statThisWeek => 'This week';

  @override
  String get pulse_statConfidence => 'Confidence';

  @override
  String get pulse_confidenceHigh => 'High';

  @override
  String get pulse_confidenceMedium => 'Medium';

  @override
  String get pulse_confidenceLow => 'Low';

  @override
  String get pulse_confidenceEarly => 'Early';

  @override
  String get pulse_tabSettings => 'Settings';

  @override
  String get pulse_tabPulse => 'Pulse';

  @override
  String get pulse_tabInsights => 'Insights';

  @override
  String get pulse_chatDetails => 'Chat details';

  @override
  String get pulse_docsTooltip => 'Docs';

  @override
  String get pulse_chatSettingsUnavailable => 'Chat settings are unavailable right now.';

  @override
  String pulse_submitFailed(String error) {
    return 'Failed to submit: $error';
  }

  @override
  String pulse_checkinWeekOf(String range) {
    return 'Week of $range';
  }

  @override
  String pulse_checkinIntro(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(
      who,
      {
        'named': 'Five quick questions about your week with $name.',
        'other': 'Five quick questions about your week with your partner.',
      },
    );
    return '$_temp0';
  }

  @override
  String get pulse_checkinNoWrong => 'Answer how it actually felt. There are no right or wrong answers.';

  @override
  String pulse_checkinQ1(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(
      who,
      {
        'named': 'How well did you and $name express yourselves this week?',
        'other': 'How well did you and your partner express yourselves this week?',
      },
    );
    return '$_temp0';
  }

  @override
  String pulse_checkinQ2(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(
      who,
      {
        'named': 'How close did you feel to $name this week?',
        'other': 'How close did you feel to your partner this week?',
      },
    );
    return '$_temp0';
  }

  @override
  String get pulse_checkinQ3 => 'If there were any disagreements this week, how well did you handle them together?';

  @override
  String pulse_checkinQ4(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(
      who,
      {
        'named': 'Did you and $name feel like you are moving in the same direction?',
        'other': 'Did you and your partner feel like you are moving in the same direction?',
      },
    );
    return '$_temp0';
  }

  @override
  String pulse_checkinQ5(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(
      who,
      {
        'named': 'How safe did you feel being yourself with $name this week?',
        'other': 'How safe did you feel being yourself with your partner this week?',
      },
    );
    return '$_temp0';
  }

  @override
  String get pulse_checkinSubmit => 'Submit check-in';

  @override
  String get pulse_scalePoor => 'Poor';

  @override
  String get pulse_scaleExcellent => 'Excellent';

  @override
  String get pulse_checkinNA => 'N/A — no disagreements this week';

  @override
  String get pulse_numberViewCaption => 'Your relationship pulse this week';

  @override
  String get pulse_ringOutOf => 'out of 100';

  @override
  String get pulse_trendTitle => '4-week trend';

  @override
  String get pulse_trendWeek1 => 'Week 1';

  @override
  String get pulse_trendWeek2 => 'Week 2';

  @override
  String get pulse_trendWeek3 => 'Week 3';

  @override
  String get pulse_trendCurrent => 'Current';

  @override
  String get pulse_viewRing => 'Ring';

  @override
  String get pulse_viewRadar => 'Radar';

  @override
  String get pulse_viewNumber => 'Number';

  @override
  String get pulse_yourWeekTitle => 'Your week';

  @override
  String get pulse_yourWeekPrivate => 'Only you can see this.';

  @override
  String get pulse_yourWeekNone => 'No check-in this week yet.';

  @override
  String get pulse_yourWeekSafetyNote => 'From your check-in and the moments you both logged.';

  @override
  String get pulse_yourAnswers => 'Your answers';

  @override
  String get pulse_yourWeekSafetyAnswer => 'Emotional safety answer';

  @override
  String get pulse_yourWeekNotThisWeek => 'Not this week';

  @override
  String get reflectionJournal_prompt1 => 'What\'s one thing that surprised you today?';

  @override
  String get reflectionJournal_prompt2 => 'What moment today do you want to remember?';

  @override
  String get reflectionJournal_prompt3 => 'What\'s taking up the most space in your mind right now?';

  @override
  String get reflectionJournal_prompt4 => 'What did you notice about how you reacted to something today?';

  @override
  String get reflectionJournal_prompt5 => 'What\'s something you didn\'t say out loud today, but wish you had?';

  @override
  String get reflectionJournal_prompt6 => 'What made today feel different from yesterday?';

  @override
  String get reflectionJournal_prompt7 => 'What\'s a conversation that\'s still sitting with you?';

  @override
  String get reflectionJournal_prompt8 => 'What\'s something small that went well today?';

  @override
  String get reflectionJournal_prompt9 => 'What are you carrying into tomorrow?';

  @override
  String get reflectionJournal_prompt10 => 'What did you learn about yourself this week?';

  @override
  String get reflectionJournal_prompt11 => 'What\'s something you noticed but didn\'t act on?';

  @override
  String get reflectionJournal_prompt12 => 'What\'s a feeling you had today that you haven\'t named yet?';

  @override
  String get reflectionJournal_prompt13 => 'What\'s something you\'re avoiding thinking about?';

  @override
  String get reflectionJournal_prompt14 => 'What\'s one thing you\'d tell yourself from this morning?';

  @override
  String get reflectionJournal_prompt15 => 'What\'s changed in how you see things lately?';

  @override
  String get reflectionJournal_prompt16 => 'What\'s something you did today that felt like you?';

  @override
  String get reflectionJournal_prompt17 => 'What\'s a moment today when you felt most like yourself?';

  @override
  String get reflectionJournal_prompt18 => 'What\'s something you\'re still figuring out?';

  @override
  String get reflectionJournal_prompt19 => 'What\'s a pattern you\'ve noticed in yourself this month?';

  @override
  String get reflectionJournal_prompt20 => 'What\'s something you wish someone had asked you today?';

  @override
  String get reflectionJournal_prompt21 => 'What\'s a decision you made today, and how did it feel?';

  @override
  String get reflectionJournal_prompt22 => 'What\'s something you\'re proud of that no one else noticed?';

  @override
  String get reflectionJournal_prompt23 => 'What\'s weighing on you that you haven\'t written down yet?';

  @override
  String get reflectionJournal_prompt24 => 'What\'s a memory that came up unexpectedly today?';

  @override
  String get reflectionJournal_prompt25 => 'What\'s something you needed today that you didn\'t get?';

  @override
  String get reflectionJournal_prompt26 => 'What\'s a boundary you held, or wish you had?';

  @override
  String get reflectionJournal_prompt27 => 'What\'s something you\'re curious about in yourself right now?';

  @override
  String get reflectionJournal_prompt28 => 'What\'s a moment today you\'d like to understand better?';

  @override
  String get reflectionJournal_prompt29 => 'What\'s something that felt harder than it should have today?';

  @override
  String get reflectionJournal_prompt30 => 'What\'s a small thing that brought you comfort today?';

  @override
  String get reflectionJournal_prompt31 => 'What\'s something you\'re ready to let go of?';

  @override
  String get reflectionJournal_prompt32 => 'What\'s a question you keep circling back to?';

  @override
  String get reflectionJournal_purposePromptUnderstand1 => 'What\'s a moment today when you felt most like yourself?';

  @override
  String get reflectionJournal_purposePromptUnderstand2 => 'What\'s something you care about that shaped your day?';

  @override
  String get reflectionJournal_purposePromptUnderstand3 => 'What would you like to understand better about yourself right now?';

  @override
  String get reflectionJournal_purposePromptWorkThrough1 => 'What\'s on your mind that you\'d like to work through?';

  @override
  String get reflectionJournal_purposePromptWorkThrough2 => 'What happened, in your own words, and how did it feel?';

  @override
  String get reflectionJournal_purposePromptWorkThrough3 => 'What\'s the hardest part of what you\'re carrying right now?';

  @override
  String get reflectionJournal_purposePromptPatterns1 => 'When did a familiar feeling show up today, and what set it off?';

  @override
  String get reflectionJournal_purposePromptPatterns2 => 'What keeps coming up for you lately?';

  @override
  String get reflectionJournal_purposePromptPatterns3 => 'What tends to lift your mood, and what tends to drain it?';

  @override
  String get reflectionJournal_signOutTitle => 'Journal writing not saved';

  @override
  String get reflectionJournal_signOutBody => 'Some journal writing isn\'t saved yet. If you sign out now it will be deleted from this phone.';

  @override
  String get reflectionJournal_signOutConfirm => 'Sign out anyway';

  @override
  String get reflectionJournal_signOutCancel => 'Keep me signed in';

  @override
  String get reflectionJournal_startFirstReflection => 'Start your first reflection';

  @override
  String get reflectionJournal_newEntry => 'New entry';

  @override
  String reflectionJournal_listJoin(String start, String last) {
    return '$start and $last';
  }

  @override
  String get reflectionJournal_blockText => 'Text';

  @override
  String get reflectionJournal_blockPhoto => 'Photo';

  @override
  String get reflectionJournal_needsConnectionKept => 'That needs a connection. Your writing is kept.';

  @override
  String get reflectionJournal_conflictGone => 'This part was removed on another device';

  @override
  String get reflectionJournal_conflictKept => 'This part couldn\'t be saved';

  @override
  String get reflectionJournal_conflictChanged => 'You changed this on another device';

  @override
  String get reflectionJournal_textCopied => 'Your text is copied.';

  @override
  String reflectionJournal_entryFull(int parts, int photos) {
    return 'This entry is full ($parts parts, $photos photos).';
  }

  @override
  String get reflectionJournal_actionFailed => 'Couldn\'t do that. Please try again.';

  @override
  String get reflectionJournal_photosNeedConnection => 'Photos need a connection.';

  @override
  String get reflectionJournal_photoRejected => 'That photo couldn\'t be used.';

  @override
  String get reflectionJournal_photoAddFailed => 'Couldn\'t add this photo — try again.';

  @override
  String get reflectionJournal_retry => 'Retry';

  @override
  String get reflectionJournal_deleteEntryTitle => 'Delete this entry?';

  @override
  String get reflectionJournal_deleteEntryBody => 'This can\'t be undone. The entry, its photos and its reflection will be permanently removed.';

  @override
  String get reflectionJournal_delete => 'Delete';

  @override
  String get reflectionJournal_deleteEntryFailed => 'Couldn\'t delete it. Please try again.';

  @override
  String get reflectionJournal_entryOptions => 'Entry options';

  @override
  String get reflectionJournal_pin => 'Pin';

  @override
  String get reflectionJournal_unpin => 'Unpin';

  @override
  String get reflectionJournal_loadingEntry => 'Loading entry';

  @override
  String get reflectionJournal_entryOpenFailed => 'Couldn\'t open this entry';

  @override
  String get reflectionJournal_tryAgain => 'Try again';

  @override
  String get reflectionJournal_reflectionsSolo => 'Reflections are part of Solo.';

  @override
  String reflectionJournal_blockOptions(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'photo': 'Options for photo',
        'other': 'Options for text',
      },
    );
    return '$_temp0';
  }

  @override
  String get reflectionJournal_moveUp => 'Move up';

  @override
  String get reflectionJournal_moveDown => 'Move down';

  @override
  String get reflectionJournal_remove => 'Remove';

  @override
  String get reflectionJournal_placeholder => 'Write what’s on your mind…';

  @override
  String get reflectionJournal_renameFailed => 'Couldn\'t rename it. Please try again.';

  @override
  String get reflectionJournal_dismissPrompt => 'Dismiss prompt';

  @override
  String get reflectionJournal_aReflection => 'A reflection';

  @override
  String get reflectionJournal_tabEntries => 'Entries';

  @override
  String get reflectionJournal_tabPatterns => 'Patterns';

  @override
  String get reflectionJournal_title => 'Personal reflection journal';

  @override
  String get reflectionJournal_searchTooltip => 'Search entries';

  @override
  String get reflectionJournal_helpTooltip => 'Journal help';

  @override
  String get reflectionJournal_startEntryFailed => 'Couldn\'t start a new entry. Please try again.';

  @override
  String get reflectionJournal_loadingEntries => 'Loading entries';

  @override
  String get reflectionJournal_somethingWrong => 'Something went wrong';

  @override
  String get reflectionJournal_entriesLoadFailed => 'We couldn\'t load your entries right now.';

  @override
  String get reflectionJournal_emptyTitle => 'Your journal is empty';

  @override
  String get reflectionJournal_emptyBody => 'Write your first entry whenever you\'re ready.';

  @override
  String get reflectionJournal_writeEntry => 'Write an entry';

  @override
  String get reflectionJournal_offlineNote => 'You\'re offline. Entries written on this phone are shown.';

  @override
  String get reflectionJournal_pinned => 'Pinned';

  @override
  String get reflectionJournal_loadingPatterns => 'Loading patterns';

  @override
  String get reflectionJournal_patternsLoadFailed => 'We couldn\'t load your patterns right now. Please try again in a moment.';

  @override
  String get reflectionJournal_patternsNotEnoughTitle => 'Not enough entries yet';

  @override
  String get reflectionJournal_patternsNotEnoughBody => 'Once you\'ve written a few entries, patterns across them will show up here.';

  @override
  String get reflectionJournal_patternsSolo => 'Patterns are part of Solo.';

  @override
  String get reflectionJournal_patternsPausedTitle => 'Patterns are paused for now';

  @override
  String get reflectionJournal_patternsPausedBody => 'Your entries are saved and stay private to you.';

  @override
  String get reflectionJournal_deleteRowFailed => 'Couldn\'t delete that. Please try again.';

  @override
  String get reflectionJournal_entryDeleted => 'Entry deleted';

  @override
  String get reflectionJournal_undo => 'Undo';

  @override
  String get reflectionJournal_restoreFailed => 'Couldn\'t bring it back.';

  @override
  String get reflectionJournal_notSavedYet => 'Not saved yet';

  @override
  String get reflectionJournal_hasPhoto => 'Has a photo';

  @override
  String get reflectionJournal_photoNotAdded => 'Photo not added yet';

  @override
  String get reflectionJournal_discard => 'Discard';

  @override
  String get reflectionJournal_privacyTitle => 'Your private space';

  @override
  String get reflectionJournal_gotIt => 'Got it';

  @override
  String get reflectionJournal_privacyDiary => 'Write here like a diary.';

  @override
  String reflectionJournal_privacyOnlyYouPartner(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(
      who,
      {
        'named': 'Only you can read your entries. $name can\'t see them.',
        'other': 'Only you can read your entries. Your partner can\'t see them.',
      },
    );
    return '$_temp0';
  }

  @override
  String get reflectionJournal_privacyOnlyYou => 'Only you can read your entries.';

  @override
  String get reflectionJournal_privacyAi => 'AI reads them only to show you your own patterns.';

  @override
  String get reflectionJournal_privacyNothingShared => 'Nothing here is ever shared with anyone.';

  @override
  String get reflectionJournal_saved => 'Saved';

  @override
  String get reflectionJournal_searchHint => 'Search your entries';

  @override
  String get reflectionJournal_searchPromptTitle => 'Search your journal';

  @override
  String get reflectionJournal_searchPromptBody => 'Find words in your titles and writing. Only you can search your entries, and it needs a connection.';

  @override
  String get reflectionJournal_searchFailed => 'Your entries are still here when you clear the search.';

  @override
  String get reflectionJournal_searchPending => 'Entries not saved yet aren\'t searched until they are.';

  @override
  String get quiz_attachmentQ1 => 'I worry about whether my partner really cares about me.';

  @override
  String get quiz_attachmentQ2 => 'I prefer not to rely on my partner too much.';

  @override
  String get quiz_attachmentQ3 => 'I often wonder if my partner truly wants to be with me.';

  @override
  String get quiz_attachmentQ4 => 'I find it hard to let myself depend on someone I am with.';

  @override
  String get quiz_attachmentQ5 => 'I feel comfortable sharing my feelings with my partner.';

  @override
  String get quiz_attachmentQ6 => 'I get uncomfortable when a partner wants to be very close.';

  @override
  String get quiz_attachmentQ7 => 'I need a lot of reassurance that my partner loves me.';

  @override
  String get quiz_attachmentQ8 => 'I find it easy to be emotionally open with my partner.';

  @override
  String get quiz_attachmentQ9 => 'I worry a lot that my partner will not want to stay with me.';

  @override
  String get quiz_attachmentQ10 => 'I keep my guard up even in relationships I really care about.';

  @override
  String get quiz_attachmentQ11 => 'When my partner is away I find myself worrying about them.';

  @override
  String get quiz_attachmentQ12 => 'I feel suffocated when someone gets too close too fast.';

  @override
  String get quiz_attachmentQ13 => 'I feel secure knowing my partner is there for me.';

  @override
  String get quiz_attachmentQ14 => 'I find it difficult to trust a partner completely.';

  @override
  String get quiz_attachmentQ15 => 'Small things my partner does can make me feel unloved.';

  @override
  String get quiz_attachmentQ16 => 'Being emotionally intimate with someone feels natural to me.';

  @override
  String get quiz_attachmentQ17 => 'I often feel like my partner does not want to be as close as I do.';

  @override
  String get quiz_attachmentQ18 => 'I tend to keep my romantic partner at a certain distance.';

  @override
  String get quiz_attachmentQ19 => 'I do not often worry about being abandoned by the person I am with.';

  @override
  String get quiz_attachmentQ20 => 'Opening up fully to a partner makes me feel exposed.';

  @override
  String get quiz_attachmentQ21 => 'I sometimes feel my partner does not value me as much as I value them.';

  @override
  String get quiz_attachmentQ22 => 'I am comfortable with my partner knowing most things about me.';

  @override
  String get quiz_attachmentQ23 => 'I get anxious when my partner does not respond quickly.';

  @override
  String get quiz_attachmentQ24 => 'I value my independence more than closeness in a relationship.';

  @override
  String get quiz_attachmentQ25 => 'I feel relaxed and confident in my relationship most of the time.';

  @override
  String get quiz_communicationQ1 => 'I express my needs clearly and directly.';

  @override
  String get quiz_communicationQ2 => 'I hold back my true feelings to avoid disagreement.';

  @override
  String get quiz_communicationQ3 => 'When I strongly disagree, I interrupt before the other person has finished.';

  @override
  String get quiz_communicationQ4 => 'When I am frustrated, I sometimes use sarcasm instead of saying what is wrong.';

  @override
  String get quiz_communicationQ5 => 'I feel able to set a boundary respectfully.';

  @override
  String get quiz_communicationQ6 => 'I find it hard to say no when I do not want to agree.';

  @override
  String get quiz_communicationQ7 => 'When something goes wrong, I quickly focus on what the other person did wrong.';

  @override
  String get quiz_communicationQ8 => 'I sometimes agree to something and show my resentment later.';

  @override
  String get quiz_communicationQ9 => 'I make room for another person\'s view while explaining my own.';

  @override
  String get quiz_communicationQ10 => 'I avoid raising an issue even when it matters to me.';

  @override
  String get quiz_communicationQ11 => 'When I am frustrated, my words can become harsh or dismissive.';

  @override
  String get quiz_communicationQ12 => 'I sometimes show displeasure by becoming deliberately unresponsive instead of explaining it.';

  @override
  String get quiz_communicationQ13 => 'I can disagree without attacking the other person\'s character.';

  @override
  String get quiz_communicationQ14 => 'I set aside my own needs even when I would prefer to speak up.';

  @override
  String get quiz_communicationQ15 => 'I take over conversations when I feel strongly about something.';

  @override
  String get quiz_communicationQ16 => 'When I feel hurt, I sometimes make an indirect critical remark.';

  @override
  String get quiz_communicationQ17 => 'I can ask for what I need without demanding it.';

  @override
  String get quiz_communicationQ18 => 'I struggle to speak up when other people may disagree.';

  @override
  String get quiz_communicationQ19 => 'During conflict, I make accusations about the other person\'s behavior.';

  @override
  String get quiz_communicationQ20 => 'I avoid addressing an issue directly but let my frustration show in other ways.';

  @override
  String get quiz_conflictQ1 => 'During disagreement, I try to understand the concerns behind each person\'s position.';

  @override
  String get quiz_conflictQ2 => 'When an outcome matters strongly to me, I push firmly for my preferred position.';

  @override
  String get quiz_conflictQ3 => 'I sometimes step back from disagreement rather than address it immediately.';

  @override
  String get quiz_conflictQ4 => 'I sometimes set aside what I want to preserve harmony.';

  @override
  String get quiz_conflictQ5 => 'I look for a middle ground that each person can accept.';

  @override
  String get quiz_conflictQ6 => 'I invest time in finding an option that addresses everyone\'s important needs.';

  @override
  String get quiz_conflictQ7 => 'In disagreement, I argue strongly for the outcome I believe is right.';

  @override
  String get quiz_conflictQ8 => 'I postpone difficult conversations when engaging feels unhelpful or overwhelming.';

  @override
  String get quiz_conflictQ9 => 'I may go along with another person\'s preference even when mine is different.';

  @override
  String get quiz_conflictQ10 => 'I am willing to give up part of what I want to reach an agreement.';

  @override
  String get quiz_conflictQ11 => 'I invite open discussion so we can solve the problem together.';

  @override
  String get quiz_conflictQ12 => 'When there is limited time, I am comfortable pressing for a clear decision.';

  @override
  String get quiz_conflictQ13 => 'I withdraw from a disagreement when I do not feel ready to continue it.';

  @override
  String get quiz_conflictQ14 => 'I may yield because the relationship feels more important than the issue.';

  @override
  String get quiz_conflictQ15 => 'I suggest that each person adjust their position to move forward.';

  @override
  String get quiz_conflictQ16 => 'I work with the other person to create a solution neither of us had considered at first.';

  @override
  String get quiz_conflictQ17 => 'I stand my ground when I believe an important principle is at stake.';

  @override
  String get quiz_conflictQ18 => 'I prefer to leave some disagreements alone rather than resolve every issue.';

  @override
  String get quiz_attachmentName_secure => 'Secure';

  @override
  String get quiz_attachmentName_anxious => 'Anxious';

  @override
  String get quiz_attachmentName_avoidant => 'Avoidant';

  @override
  String get quiz_attachmentName_fearful => 'Fearful-avoidant';

  @override
  String get quiz_attachmentName_anxiousSecure => 'Anxious-secure';

  @override
  String get quiz_attachmentName_secureAvoidant => 'Secure-avoidant';

  @override
  String get quiz_attachmentName_anxiousAvoidant => 'Anxious-avoidant';

  @override
  String get quiz_attachmentName_avoidantAnxious => 'Avoidant-anxious';

  @override
  String get quiz_attachmentName_fearfulSecure => 'Cautiously secure';

  @override
  String get quiz_attachmentPoetic_secure => 'You approach relationships from a place of groundedness. You can be close without losing yourself, and give space without fear. You trust that people who care about you will stay — and that trust makes you easy to love.';

  @override
  String get quiz_attachmentPoetic_anxious => 'You feel everything deeply in relationships — the warmth, the connection, and the uncertainty. Your sensitivity is real and it makes you attentive and caring. In moments of distance, your mind can race toward the worst. That is your nervous system, not the truth of the situation.';

  @override
  String get quiz_attachmentPoetic_avoidant => 'You value your independence and you have learned to rely on yourself. Closeness can feel complicated — not because you do not care, but because you care in ways that are hard to show. Your self-sufficiency is a strength, and so is learning when to let someone in.';

  @override
  String get quiz_attachmentPoetic_fearful => 'You want closeness and find it frightening at the same time. This is one of the most human experiences there is — wanting connection while also protecting yourself from it. You are not broken. You are someone who has learned caution, and who can learn trust.';

  @override
  String get quiz_attachmentPoetic_anxiousSecure => 'You are mostly grounded in your relationships but you feel things more intensely than others in moments of uncertainty. Your warmth and attentiveness are genuine strengths. When stress rises, reassurance helps you return to your steady self.';

  @override
  String get quiz_attachmentPoetic_secureAvoidant => 'You are mostly comfortable in relationships but you guard your independence carefully. You can connect deeply when you choose to and you need space to feel like yourself. Your self-awareness about what you need is one of your greatest relational assets.';

  @override
  String get quiz_attachmentPoetic_anxiousAvoidant => 'You experience both the pull toward connection and the discomfort of closeness. This creates a push-pull dynamic in your relationships that can be exhausting for you. Understanding this pattern is the first step toward something more settled.';

  @override
  String get quiz_attachmentPoetic_avoidantAnxious => 'You tend to keep distance in relationships but when something threatens the bond you do care about, anxiety surfaces quickly. Your independence is real and so is your capacity for connection — they just need the right conditions to coexist.';

  @override
  String get quiz_attachmentPoetic_fearfulSecure => 'You sit in the middle of the attachment landscape — neither strongly secure nor strongly insecure. You can connect and you have some uncertainty about it. This balance means you are open to growth in either direction.';

  @override
  String get quiz_attachmentPractice_secure1 => 'You can ask for what you need without excessive worry about the response';

  @override
  String get quiz_attachmentPractice_secure2 => 'You give your partner space without reading it as rejection';

  @override
  String get quiz_attachmentPractice_secure3 => 'You repair conflict relatively well because you trust the relationship can survive disagreement';

  @override
  String get quiz_attachmentPractice_anxious1 => 'You may check in more than you intend to when things feel uncertain';

  @override
  String get quiz_attachmentPractice_anxious2 => 'Small signals from your partner can carry a lot of weight for you emotionally';

  @override
  String get quiz_attachmentPractice_anxious3 => 'Explicit reassurance helps you — asking for it directly is more effective than hoping it appears';

  @override
  String get quiz_attachmentPractice_avoidant1 => 'Deep conversations or emotional intensity can feel draining rather than connecting';

  @override
  String get quiz_attachmentPractice_avoidant2 => 'You may withdraw when a partner needs more closeness than feels comfortable';

  @override
  String get quiz_attachmentPractice_avoidant3 => 'The best relationships for you have clear space and do not require constant emotional availability';

  @override
  String get quiz_attachmentPractice_fearful1 => 'You may find yourself wanting closeness and then pulling away when it arrives';

  @override
  String get quiz_attachmentPractice_fearful2 => 'Trust builds very slowly for you and that is valid — it needs to be earned over time';

  @override
  String get quiz_attachmentPractice_fearful3 => 'Therapy or structured self-reflection tends to produce the most meaningful shifts for this style';

  @override
  String get quiz_attachmentPractice_anxiousSecure1 => 'You are mostly settled but benefit from occasional check-ins where your partner explicitly affirms the connection';

  @override
  String get quiz_attachmentPractice_anxiousSecure2 => 'You notice distance more quickly than your partner probably realises';

  @override
  String get quiz_attachmentPractice_anxiousSecure3 => 'Your instinct to reach out in uncertainty is healthy — watch that it does not tip into over-reassurance-seeking';

  @override
  String get quiz_attachmentPractice_secureAvoidant1 => 'You thrive when relationships have clear boundaries around time and space';

  @override
  String get quiz_attachmentPractice_secureAvoidant2 => 'You express care more through actions than words — make sure your partner knows how to read that';

  @override
  String get quiz_attachmentPractice_secureAvoidant3 => 'You are more emotionally available than you seem — letting people see that occasionally goes a long way';

  @override
  String get quiz_attachmentPractice_anxiousAvoidant1 => 'You may find yourself frustrated by wanting more while also feeling overwhelmed when you get it';

  @override
  String get quiz_attachmentPractice_anxiousAvoidant2 => 'Naming this dynamic out loud to a partner can reduce a lot of confusion between you';

  @override
  String get quiz_attachmentPractice_anxiousAvoidant3 => 'Self-compassion is more useful here than self-analysis — this pattern usually has deep roots';

  @override
  String get quiz_attachmentPractice_avoidantAnxious1 => 'You tend to be fine until something specific triggers concern — then anxiety comes quickly';

  @override
  String get quiz_attachmentPractice_avoidantAnxious2 => 'Understanding your specific triggers is more useful than addressing avoidance or anxiety in general';

  @override
  String get quiz_attachmentPractice_avoidantAnxious3 => 'Partners who respect your need for space while being consistent tend to work well for you';

  @override
  String get quiz_attachmentPractice_fearfulSecure1 => 'You have flexibility in how you relate — use it';

  @override
  String get quiz_attachmentPractice_fearfulSecure2 => 'You are not locked into one pattern which means you can move toward security with intentional practice';

  @override
  String get quiz_attachmentPractice_fearfulSecure3 => 'Notice what conditions bring out your more secure versus less secure side';

  @override
  String get quiz_attachmentCaveat => 'Written for a general population; if you\'re autistic or ADHD some items may not fit.';

  @override
  String get quiz_resumeTitle => 'Continue where you left off?';

  @override
  String quiz_resumeAnswered(int answered, int total) {
    return 'You completed $answered of $total questions.';
  }

  @override
  String quiz_resumeLastSaved(String when) {
    return 'Last saved: $when';
  }

  @override
  String quiz_savedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String quiz_savedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String quiz_savedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String get quiz_savedJustNow => 'just now';

  @override
  String get quiz_resumeCommunication => 'You have a communication style quiz in progress.';

  @override
  String get quiz_resumeConflict => 'You have a conflict style quiz in progress.';

  @override
  String get quiz_startOver => 'Start over';

  @override
  String get quiz_exitTitle => 'Exit quiz?';

  @override
  String get quiz_exitBody => 'Your progress will be saved. You can continue later.';

  @override
  String get quiz_exitConfirm => 'Exit';

  @override
  String get quiz_answerAll => 'Please answer all questions before submitting.';

  @override
  String get quiz_invalidAnswer => 'Invalid answer detected. Please retry.';

  @override
  String get quiz_attachmentStyleTitle => 'Attachment style';

  @override
  String get quiz_communicationStyleTitle => 'Communication style';

  @override
  String get quiz_conflictStyleTitle => 'Conflict style';

  @override
  String get quiz_loveLanguageTitle => 'What feels loving';

  @override
  String get quiz_titleDefault => 'Quiz';

  @override
  String quiz_questionCount(int count, int minutes) {
    return '$count questions · about $minutes minutes';
  }

  @override
  String get quiz_loveLanguageCount => 'Five ratings · under a minute';

  @override
  String get quiz_entryAttachment => 'This quiz helps you understand how you tend to show up in relationships — and why.';

  @override
  String get quiz_entryLoveLanguage => 'What feels loving to you right now. Based on a popular framework, not a science. Change it any time.';

  @override
  String get quiz_entryCommunication => 'Understand your natural communication patterns under different conditions.';

  @override
  String get quiz_entryConflict => 'This reflection can help you notice approaches you may use during disagreement. Your response can change with the situation, relationship, culture, and sense of safety.';

  @override
  String get quiz_entryNoRightAnswers => 'There are no right or wrong answers. Answer how you actually feel, not how you think you should feel.';

  @override
  String get quiz_entryPrivate => 'Your result is private. You choose whether to share it.';

  @override
  String get quiz_entryStart => 'Start quiz →';

  @override
  String get quiz_saveFailedTitle => 'Could not save your result';

  @override
  String get quiz_saveFailedBody => 'Your answers are still saved on this device. You can try again now or go back and resume later.';

  @override
  String get quiz_back => 'Back';

  @override
  String get quiz_tryAgain => 'Try again';

  @override
  String get quiz_analysing => 'Analysing your answers...';

  @override
  String get quiz_loadingAttachment => 'Understanding how you show up in relationships';

  @override
  String get quiz_loadingAttachmentSemantics => 'Saving your result';

  @override
  String get quiz_loadingCommunication => 'Understanding how you communicate';

  @override
  String get quiz_loadingCommunicationSemantics => 'Saving your communication style result';

  @override
  String get quiz_loadingConflict => 'Understanding how you respond to conflict';

  @override
  String get quiz_loadingConflictSemantics => 'Saving your conflict style result';

  @override
  String get quiz_comingSoon => 'Coming soon';

  @override
  String get quiz_comingSoonBody => 'This reflection is being checked by a clinician before it opens.';

  @override
  String quiz_screenCounter(int current, int total) {
    return 'Screen $current of $total';
  }

  @override
  String get quiz_previous => '← Previous';

  @override
  String get quiz_submit => 'Submit';

  @override
  String get quiz_next => 'Next →';

  @override
  String quiz_questionNumber(int number) {
    return 'Q$number';
  }

  @override
  String get quiz_stronglyDisagree => 'Strongly\ndisagree';

  @override
  String get quiz_stronglyAgree => 'Strongly\nagree';

  @override
  String get quiz_scaleLow => 'No, not really';

  @override
  String get quiz_scaleHigh => 'Yes, definitely';

  @override
  String quiz_scaleLegend(String low, int points, String high) {
    return '1 = $low, \n$points = $high';
  }

  @override
  String quiz_answerHint(String high, String low) {
    return 'If that\'s a clear yes, pick \"$high\". If it\'s a clear no, pick \"$low\". Anywhere in between is fine too — go with whatever\'s closest.';
  }

  @override
  String get quiz_readMore => 'Read more';

  @override
  String get quiz_commNameAssertive => 'Assertive';

  @override
  String get quiz_commNamePassive => 'Passive';

  @override
  String get quiz_commNameAggressive => 'Aggressive';

  @override
  String get quiz_commNamePassiveAggressive => 'Passive-Aggressive';

  @override
  String quiz_commMixed(String primary, String secondary) {
    return 'Mixed: $primary + $secondary';
  }

  @override
  String quiz_commSummaryTie(String primary, String secondary) {
    return 'Your answers show a mixed pattern, with $primary and $secondary tied.';
  }

  @override
  String quiz_commSummaryMixed(String primary, String secondary) {
    return 'Your answers show a mixed pattern, with $primary and $secondary close together.';
  }

  @override
  String quiz_commSummaryLean(String primary, String secondary) {
    return 'Your answers lean most toward $primary, with $secondary also present.';
  }

  @override
  String get quiz_commDescAssertive => 'Your answers suggest you often try to express needs directly while making room for the other person\'s perspective.';

  @override
  String get quiz_commDescPassive => 'Your answers suggest you may sometimes hold back needs or disagreement, especially when speaking up feels difficult.';

  @override
  String get quiz_commDescAggressive => 'Your answers suggest that strong feelings may sometimes come through as interruption, accusation, or forceful language. This is a pattern to notice, not a judgment about you.';

  @override
  String get quiz_commDescPassiveAggressive => 'Your answers suggest that frustration may sometimes come out indirectly rather than being named openly. This is a pattern to notice, not a fixed label.';

  @override
  String get quiz_conflictNameCollaborating => 'Collaborating';

  @override
  String get quiz_conflictNameCompeting => 'Competing';

  @override
  String get quiz_conflictNameAvoiding => 'Avoiding';

  @override
  String get quiz_conflictNameAccommodating => 'Accommodating';

  @override
  String get quiz_conflictNameCompromising => 'Compromising';

  @override
  String quiz_conflictTied(String primary, String secondary) {
    return 'Tied: $primary + $secondary';
  }

  @override
  String quiz_conflictMixed(String primary, String secondary) {
    return 'Mixed: $primary + $secondary';
  }

  @override
  String quiz_conflictSummaryTie(String primary, String secondary) {
    return 'Your answers place $primary and $secondary tied at the top.';
  }

  @override
  String quiz_conflictSummaryMixed(String primary, String secondary) {
    return 'Your answers show a mixed pattern, with $primary and $secondary close together.';
  }

  @override
  String quiz_conflictSummaryLean(String primary, String secondary) {
    return 'Your answers lean most toward $primary, with $secondary also present.';
  }

  @override
  String get quiz_conflictDescCollaborating => 'Your answers suggest you often try to understand the concerns involved and work toward a solution that addresses important needs on each side.';

  @override
  String get quiz_conflictDescCompeting => 'Your answers suggest you may press firmly for your preferred outcome, especially when the issue, timing, or principle feels important.';

  @override
  String get quiz_conflictDescAvoiding => 'Your answers suggest you may sometimes step back, postpone, or leave a disagreement alone. Context and safety can shape when this feels available or protective.';

  @override
  String get quiz_conflictDescAccommodating => 'Your answers suggest you may sometimes set aside your preference to support harmony or the other person\'s concerns.';

  @override
  String get quiz_conflictDescCompromising => 'Your answers suggest you often look for a workable middle ground in which each person adjusts something.';

  @override
  String get quiz_resultPrimary => 'Primary';

  @override
  String get quiz_resultSecondary => 'Secondary';

  @override
  String get quiz_resultTopTendency => 'Top tendency';

  @override
  String get quiz_resultAlsoTied => 'Also tied';

  @override
  String get quiz_yourSpectrum => 'Your spectrum';

  @override
  String get quiz_theirSpectrum => 'Their spectrum';

  @override
  String get quiz_whatThisMeans => 'What this means';

  @override
  String get quiz_retake => 'Retake quiz';

  @override
  String get quiz_backToProfile => 'Back to profile';

  @override
  String get quiz_especially => 'Especially';

  @override
  String get quiz_commSnapshotTitle => 'Your communication snapshot';

  @override
  String get quiz_conflictSnapshotTitle => 'Your conflict snapshot';

  @override
  String get quiz_commLimitation => 'This reflects how you answered today. Communication can change with context, safety, culture, and relationship dynamics.';

  @override
  String get quiz_conflictLimitation => 'This reflects how you answered today. Conflict responses can change with context, power, safety, culture, and relationship dynamics.';

  @override
  String get quiz_attachmentYourStyle => 'Your attachment style';

  @override
  String get quiz_spectrumSecure => 'Secure';

  @override
  String get quiz_spectrumAnxious => 'Anxious';

  @override
  String get quiz_spectrumAvoidant => 'Avoidant';

  @override
  String get quiz_spectrumFearful => 'Fearful';

  @override
  String get quiz_attachmentInPractice => 'What this means in practice';

  @override
  String get quiz_attachmentSnapshot => 'This is a snapshot, not a label. Attachment styles shift with growth, therapy, and experience.';

  @override
  String get quiz_frameworkNote => 'Based on a popular framework, not a science.';

  @override
  String get quiz_loveIntro => 'What feels loving to you right now? Rate each one. You can change it any time.';

  @override
  String get quiz_loveEspeciallyOptional => 'Especially (optional)';

  @override
  String get quiz_loveSaveFailed => 'Couldn\'t save. Try again.';

  @override
  String get quiz_loveResultTitle => 'What feels loving to me right now';

  @override
  String get quiz_loveEarlier => 'From your earlier answers. Change them any time.';

  @override
  String get quiz_loveChange => 'Change';

  @override
  String get quiz_lovingWayWords => 'Words';

  @override
  String get quiz_lovingWayInlineWords => 'words';

  @override
  String get quiz_lovingWayTime => 'Time together';

  @override
  String get quiz_lovingWayInlineTime => 'time together';

  @override
  String get quiz_lovingWayHelp => 'Help';

  @override
  String get quiz_lovingWayInlineHelp => 'help';

  @override
  String get quiz_lovingWayTouch => 'Touch';

  @override
  String get quiz_lovingWayInlineTouch => 'touch';

  @override
  String get quiz_lovingWayGifts => 'Small gifts';

  @override
  String get quiz_lovingWayInlineGifts => 'small gifts';

  @override
  String get quiz_lovingRatingNotReally => 'Not really';

  @override
  String get quiz_lovingRatingALittle => 'A little';

  @override
  String get quiz_lovingRatingALot => 'A lot';

  @override
  String get quiz_lovingMomentStressed => 'When stressed';

  @override
  String get quiz_lovingMomentSad => 'When sad';

  @override
  String get quiz_lovingMomentCelebrating => 'When celebrating';

  @override
  String get quiz_lovingMomentEveryday => 'Everyday';

  @override
  String quiz_lovingSummaryALot(String ways) {
    return 'A lot: $ways';
  }

  @override
  String quiz_lovingSummaryALittle(String ways) {
    return 'A little: $ways';
  }

  @override
  String get quiz_lovingSummaryNone => 'Not set yet';

  @override
  String get quiz_partnerLoveTitle => 'What feels loving to them';

  @override
  String get quiz_partnerCommTitle => 'Partner\'s communication style';

  @override
  String get quiz_partnerConflictTitle => 'Partner\'s conflict style';

  @override
  String get quiz_partnerDefaultTitle => 'Partner\'s quiz result';

  @override
  String get quiz_partnerAttachmentStays => 'Attachment results stay with the person who took them.';

  @override
  String get quiz_partnerNotAvailable => 'Result not available';

  @override
  String get quiz_partnerCommNote => 'Your partner shared this with you. This reflects how they answered that day and can change with context, safety, culture, and relationship dynamics.';

  @override
  String get quiz_partnerConflictNote => 'Your partner shared this with you. This reflects how they answered that day. Conflict responses can change with context, power, safety, culture, and relationship dynamics.';

  @override
  String get quiz_shareDone => 'Result shared with partner';

  @override
  String quiz_shareFailed(String error) {
    return 'Failed to share: $error';
  }

  @override
  String get quiz_sharePrivateAgain => 'Result is private again';

  @override
  String get quiz_shareStopFailed => 'Could not stop sharing. Try again.';

  @override
  String quiz_shareConfirmTitle(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(
      who,
      {
        'named': 'Share with $name?',
        'other': 'Share with your partner?',
      },
    );
    return '$_temp0';
  }

  @override
  String quiz_shareConfirmBody(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'conflict': 'They will see your five tendency scores and summary. They will not see your individual answers or previous results. You can stop sharing at any time.',
        'communication': 'They will see your four tendency scores and summary. They will not see your individual answers or previous results. You can stop sharing at any time.',
        'other': 'They will see your current quiz result and summary. They will not see your individual answers or previous results. You can stop sharing at any time.',
      },
    );
    return '$_temp0';
  }

  @override
  String get quiz_shareConfirmYes => 'Yes, share it';

  @override
  String get quiz_shareSharedLabel => 'Shared with partner';

  @override
  String get quiz_shareStop => 'Stop sharing';

  @override
  String get quiz_shareButton => 'Share with partner';

  @override
  String get reflectionJournal_partRemovedSnack => 'This part was removed on another device.';

  @override
  String get reflectionJournal_textTooLong => 'That text is too long to save.';

  @override
  String get reflectionJournal_saveRetrying => 'Couldn\'t save. We\'ll try again.';
}
