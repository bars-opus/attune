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
  String get onboarding_anchorsStepTitleCouples => 'Âncoras do relacionamento';

  @override
  String get onboarding_anchorsStepTitlePersonal => 'Âncoras pessoais';

  @override
  String get onboarding_anchorsStepSubtitle => 'Essas respostas dão ao Attune o primeiro contexto de verdade.';

  @override
  String get onboarding_anchorsStepHint => 'Digite sua resposta';

  @override
  String get onboarding_anchorsStepExamples => 'Exemplos';

  @override
  String get onboarding_anchorsStepIncomplete => 'Responda às três âncoras para continuar.';

  @override
  String get onboarding_ask2RevealTitle => 'Vocês dois estão dentro';

  @override
  String get onboarding_ask2RevealSubtitle => 'Isto é o que você disse que importa para você.';

  @override
  String get onboarding_ask2RevealAdmire => 'Você admira';

  @override
  String get onboarding_ask2RevealHope => 'Você espera mais de';

  @override
  String onboarding_ask2RevealQuote(String answer) {
    return '“$answer”';
  }

  @override
  String get onboarding_ask2RevealTonight => 'Algo para hoje à noite';

  @override
  String get onboarding_ask2RevealLoveMap => 'Uma rodada de Love map';

  @override
  String get onboarding_ask2RevealThisOrThat => 'Isso ou aquilo';

  @override
  String get onboarding_ask2SaveFailed => 'Algo deu errado ao salvar suas respostas. Você pode tentar de novo pela notificação que trouxe você até aqui.';

  @override
  String get onboarding_quizStepTitle => 'Quiz de reflexão sobre o relacionamento';

  @override
  String onboarding_quizStepProgress(int number, int total) {
    return 'Pergunta $number de $total';
  }

  @override
  String get onboarding_quizFinish => 'Concluir quiz';

  @override
  String get onboarding_quizNext => 'Próxima';

  @override
  String get onboarding_couplesJoinedTitle => 'Vocês estão conectados';

  @override
  String get onboarding_couplesJoinedSubtitle => 'O convite para seu parceiro foi aceito. Conclua a introdução e o Attune abrirá o espaço compartilhado.';

  @override
  String get onboarding_couplesJoinedLinkTitle => 'Vínculo com o parceiro confirmado';

  @override
  String get onboarding_couplesJoinedLinkBody => 'Esta conta agora está vinculada ao relacionamento.';

  @override
  String get onboarding_couplesJoinedSpaceTitle => 'O espaço compartilhado de vocês está aberto';

  @override
  String get onboarding_couplesJoinedSpaceBody => 'A conversa privada de vocês está pronta para os dois.';

  @override
  String get onboarding_couplesJoinedEnter => 'Entrar no Attune';

  @override
  String get onboarding_couplesWaitingTitle => 'Convide seu parceiro';

  @override
  String get onboarding_couplesWaitingSubtitle => 'Você pode continuar enquanto seu parceiro conclui a parte dele da introdução.';

  @override
  String get onboarding_couplesWaitingProfileTitle => 'Seu perfil está pronto';

  @override
  String get onboarding_couplesWaitingProfileBody => 'Da sua parte, está tudo pronto.';

  @override
  String get onboarding_couplesWaitingSpaceTitle => 'Seu espaço está sendo preparado';

  @override
  String get onboarding_couplesWaitingSpaceBody => 'Quando seu parceiro entrar, a conversa privada de vocês será aberta para os dois.';

  @override
  String get onboarding_couplesWaitingNoBackendTitle => 'Supabase não configurado localmente';

  @override
  String get onboarding_couplesWaitingNoBackendBody => 'Adicione a nova URL do Supabase e a chave anon para gerar convites reais.';

  @override
  String get onboarding_couplesWaitingCreatingTitle => 'Criando o convite';

  @override
  String get onboarding_couplesWaitingCreatingBody => 'Preparando um código de convite privado.';

  @override
  String get onboarding_couplesWaitingUnavailableTitle => 'Convite indisponível';

  @override
  String get onboarding_couplesWaitingUnavailableBody => 'Tente criar o convite de novo.';

  @override
  String get onboarding_couplesWaitingUpdateFailed => 'Não foi possível atualizar seu convite.';

  @override
  String get onboarding_couplesWaitingCreateFailed => 'Não foi possível criar o convite.';

  @override
  String get onboarding_introTitle => 'Um olhar mais de perto';

  @override
  String get onboarding_introSubtitle => 'Vocês dois já têm um ritmo próprio. Isto é opcional e pular não custa nada.';

  @override
  String get onboarding_introBody => 'Um quiz curto e três perguntas ajudam o Attune a entender como vocês dois se comunicam, para que o que ele mostra combine de verdade com o relacionamento de vocês, e não com uma média genérica.';

  @override
  String get onboarding_inviteCardTitle => 'Convite ao parceiro';

  @override
  String onboarding_inviteCardShareText(String link) {
    return 'Venha para o Attune comigo: $link';
  }

  @override
  String get onboarding_inviteCardShareSubject => 'Convite para o Attune';

  @override
  String get onboarding_inviteCardCopied => 'Link do convite copiado.';

  @override
  String get onboarding_inviteCardHelp => 'Peça para seu parceiro escanear este código ou compartilhe o código abaixo, para que vocês dois entrem juntos no Attune.';

  @override
  String get onboarding_pendingWeekTitle => 'Já se passou uma semana';

  @override
  String get onboarding_pendingWeekBody => 'Seu convite já completou uma semana. O que você quer fazer?';

  @override
  String get onboarding_pendingKeepWaiting => 'Continuar esperando';

  @override
  String get onboarding_pendingUseAlone => 'Usar o Attune sozinho por enquanto';

  @override
  String get onboarding_pendingInviteElse => 'Convidar outra pessoa';

  @override
  String get onboarding_pendingReflectTitle => 'Um espaço privado enquanto você espera';

  @override
  String get onboarding_pendingReflectBody => 'Enquanto isso, escreva ou reflita por conta própria.';

  @override
  String get onboarding_pendingReflectPrivate => 'Suas reflexões ficam só para você.';

  @override
  String get onboarding_pendingReflectOpen => 'Abrir o modo de reflexão';

  @override
  String get onboarding_pendingEarly => 'Se isso demorar um pouco, vamos sugerir um espaço privado de reflexão.';

  @override
  String get settings_chatFeelTitle => 'Clima da conversa';

  @override
  String get settings_messageSoundsTitle => 'Sons de mensagens';

  @override
  String get settings_messageSoundsSubtitle => 'Tocar um som ao enviar ou receber uma mensagem';

  @override
  String get settings_expressiveTitle => 'Momentos expressivos';

  @override
  String get settings_expressiveSubtitle => 'Um pouco mais de vida nas animações da conversa. Desativado, tudo fica calmo.';

  @override
  String get settings_thankfulTitle => 'Frase “Grato por você”';

  @override
  String get settings_thankfulSubtitle => 'Oferecer também “Sou grato por você porque…” quando você escrever uma nota “Eu percebi”.';

  @override
  String get settings_notificationsSectionTitle => 'Notificações e lembretes';

  @override
  String get settings_safetySectionTitle => 'Segurança';

  @override
  String get settings_safetyResourcesTitle => 'Recursos de segurança';

  @override
  String get settings_safetyResourcesSubtitle => 'Abrir contatos de apoio e ferramentas de saída rápida';

  @override
  String get settings_safetyPinTitle => 'PIN de segurança';

  @override
  String get settings_safetyPinSubtitle => 'Pedido depois de usar a saída rápida';

  @override
  String get settings_privacySectionTitle => 'Privacidade e seus dados';

  @override
  String get settings_signedInDevicesTitle => 'Onde sua conta está conectada';

  @override
  String get settings_signedInDevicesSubtitle => 'Ver os celulares da sua conta';

  @override
  String get settings_downloadDataTitle => 'Baixar meus dados';

  @override
  String get settings_downloadDataSubtitle => 'Uma cópia do que é seu';

  @override
  String get settings_careSectionTitle => 'Cuidado e bem-estar';

  @override
  String get settings_quietStatesTitle => 'Um tempo em silêncio';

  @override
  String get settings_quietStatesSubtitle => 'Quando comemorações não pareceriam certas';

  @override
  String get settings_hiddenPeriodsTitle => 'Ocultar um período';

  @override
  String get settings_hiddenPeriodsSubtitle => 'Datas que nunca voltam como memórias';

  @override
  String get settings_outsidePerspectiveTitle => 'Um olhar externo qualificado';

  @override
  String get settings_outsidePerspectiveSubtitle => 'O que é a terapia de casal e como encontrá-la';

  @override
  String get settings_relationshipSectionTitle => 'O relacionamento de vocês';

  @override
  String get settings_pauseTitle => 'Pausar nosso espaço compartilhado';

  @override
  String get settings_pauseSubtitle => 'A conversa fica somente leitura para os dois';

  @override
  String get settings_pauseNone => 'Não há nenhum espaço compartilhado ativo para pausar.';

  @override
  String get settings_resumeTitle => 'Retomar nosso espaço compartilhado';

  @override
  String get settings_resumeSubtitle => 'A conversa é aberta de novo para os dois';

  @override
  String get settings_resumeNone => 'Não há nenhum espaço compartilhado pausado para retomar.';

  @override
  String get settings_endRelationshipTitle => 'Encerrar o relacionamento';

  @override
  String get settings_endRelationshipSubtitle => 'Sua conversa continua legível por 30 dias e depois é fechada';

  @override
  String get settings_endRelationshipNone => 'Não há nenhum relacionamento ativo para encerrar.';

  @override
  String get settings_deleteAccountTitle => 'Excluir conta';

  @override
  String get settings_deleteAccountSubtitle => 'Excluir permanentemente sua conta e seus dados pessoais';

  @override
  String get settings_deleteDialogTitle => 'Excluir sua conta?';

  @override
  String get settings_deleteDialogConfirm => 'Excluir permanentemente';

  @override
  String get settings_deleteDialogMessage => 'Isso exclui permanentemente sua conta, mensagens, fotos, respostas de quizzes e percepções. Não é possível desfazer.\n\nSe você estiver em um espaço compartilhado, ele termina; suas mensagens, fotos e respostas de jogos são removidas dele. O histórico compartilhado, como o Pulse, permanece com o espaço até ele ser excluído, 12 meses depois de fechar. Os registros de segurança são mantidos apenas de forma anonimizada, como a lei exige.';

  @override
  String get settings_deleteFailed => 'Não foi possível excluir sua conta. Tente de novo.';

  @override
  String get settings_deleteDone => 'Sua conta foi excluída.';

  @override
  String get settings_cannotOpenLink => 'Não é possível abrir este link';

  @override
  String settings_appVersion(String version) {
    return 'Versão do app $version';
  }

  @override
  String get onboarding_quizPrompt01 => 'É fácil para você pedir reconforto quando precisa?';

  @override
  String get onboarding_quizScene01 => 'As respostas estão curtas o dia todo e você não sabe por quê. Você consegue simplesmente perguntar “ei, estamos bem?”, ou parece carente demais dizer isso em voz alta?';

  @override
  String get onboarding_quizPrompt02 => 'Você se preocupa que as pessoas que você ama possam se afastar?';

  @override
  String get onboarding_quizScene02 => 'Esta semana a pessoa esteve ocupada e um pouco distante. Que você saiba, não há nada errado, mas uma parte de você já se pergunta se o interesse está diminuindo. Com que frequência essa preocupação aparece?';

  @override
  String get onboarding_quizPrompt03 => 'Você prefere resolver problemas emocionais sozinho primeiro?';

  @override
  String get onboarding_quizScene03 => 'Hoje algo chateou você. Você quer ficar sozinho com isso até entender, ou prefere ligar para alguém e conversar na hora?';

  @override
  String get onboarding_quizPrompt04 => 'Você consegue manter a calma em conversas difíceis?';

  @override
  String get onboarding_quizScene04 => 'Você está no meio de uma discussão sobre dinheiro ou planos. Você ainda consegue ouvir e pensar com clareza, ou sua mente esquenta e acelera? Ficar calmo não significa não sentir nada.';

  @override
  String get onboarding_quizPrompt05 => 'Você percebe rápido pequenas mudanças no tom de outra pessoa?';

  @override
  String get onboarding_quizScene05 => 'A pessoa disse “tudo bem”, mas algo no jeito de dizer foi diferente. Você percebe na hora ou geralmente só nota quando ela conta?';

  @override
  String get onboarding_quizPrompt06 => 'Você precisa de espaço antes de conseguir explicar o que sente?';

  @override
  String get onboarding_quizScene06 => 'Logo depois de uma briga perguntam “o que houve?”. Você consegue responder na hora ou precisa de uma hora, ou de uma noite, para as palavras aparecerem?';

  @override
  String get onboarding_quizPrompt07 => 'Você se sente seguro dependendo de alguém próximo?';

  @override
  String get onboarding_quizScene07 => 'Você está doente, ou passando por uma semana difícil, e precisa de ajuda. Quão confortável é se apoiar em alguém? Não se trata de saber se você daria conta sozinho, mas de se contar com a pessoa parece seguro.';

  @override
  String get onboarding_quizPrompt08 => 'Os conflitos costumam fazer você temer que o relacionamento esteja em risco?';

  @override
  String get onboarding_quizScene08 => 'Vocês estão discutindo por algo pequeno. Para algumas pessoas é só uma discussão. Para outras, uma voz no fundo da mente pergunta “é isso? Vamos terminar?”';

  @override
  String get onboarding_quizPrompt09 => 'Você às vezes se fecha quando as emoções ficam intensas?';

  @override
  String get onboarding_quizScene09 => 'As coisas esquentam e você dá um branco. Sem palavras, talvez queira sair do cômodo, ou se sinta longe enquanto a outra pessoa ainda fala. É menos uma escolha e mais como se as palavras sumissem.';

  @override
  String get onboarding_quizPrompt10 => 'Você consegue dizer do que precisa sem culpar a outra pessoa?';

  @override
  String get onboarding_quizScene10 => '“Preciso ser avisado quando os planos mudam” versus “você sempre faz isso comigo”. A mesma frustração, outra frase. Quando você está realmente irritado, qual sai?';

  @override
  String get onboarding_quizPrompt11 => 'Você se sente desconfortável quando um parceiro precisa de proximidade demais?';

  @override
  String get onboarding_quizScene11 => 'A outra pessoa quer trocar mensagens o dia todo, conversar sobre tudo e passar a maior parte do tempo livre junto. Isso é bom ou algo em você se aperta e quer espaço?';

  @override
  String get onboarding_quizPrompt12 => 'Você repassa conversas muito tempo depois que elas acontecem?';

  @override
  String get onboarding_quizScene12 => 'É meia-noite e você ainda está relendo a conversa, reformulando o que disse, imaginando como foi recebido. Muitas vezes por um papo que na hora parecia completamente normal.';

  @override
  String get onboarding_quizPrompt13 => 'Você confia que a reconciliação é possível depois de uma discordância?';

  @override
  String get onboarding_quizScene13 => 'Vocês acabaram de ter uma briga feia. Você presume que vão se reencontrar ou sente que algo pode não se recuperar?';

  @override
  String get onboarding_quizPrompt14 => 'Você costuma precisar de provas de que alguém ainda se importa?';

  @override
  String get onboarding_quizScene14 => 'Na semana passada disseram que amam você. Isso basta para hoje ou você precisa de uma resposta, uma mensagem, algo hoje para voltar a se sentir tranquilo?';

  @override
  String get onboarding_quizPrompt15 => 'Você evita compartilhar necessidades que possam incomodar alguém?';

  @override
  String get onboarding_quizScene15 => 'Você diz “tanto faz” quando não é tanto faz. Não menciona o que machucou porque a noite está indo bem. Você se edita para manter tudo fácil?';

  @override
  String get onboarding_quizPrompt16 => 'Você consegue receber um feedback sem se sentir atacado?';

  @override
  String get onboarding_quizScene16 => 'A pessoa diz: “quando você fez aquilo, me incomodou”. Você consegue ficar curioso sobre como foi para ela ou sua mente parte direto para a defesa?';

  @override
  String get onboarding_quizPrompt17 => 'Você fica mais distante quando se sente incompreendido?';

  @override
  String get onboarding_quizScene17 => 'Você tentou explicar e a pessoa ainda assim não entendeu. Tenta de outro jeito ou fica em silêncio, compartilha menos e desiste?';

  @override
  String get onboarding_quizPrompt18 => 'Você sabe a diferença entre um pedido e uma exigência?';

  @override
  String get onboarding_quizScene18 => 'Você pede para a pessoa ligar quando pousar. Ela esquece. Você deixa passar ou depois vem indiferença, sermão ou chantagem emocional?';

  @override
  String get onboarding_quizPrompt19 => 'Você se sente seguro quando um parceiro tem a própria vida?';

  @override
  String get onboarding_quizScene19 => 'A outra pessoa tem um fim de semana fora com amigos, um hobby que você não compartilha, alguém em quem confia além de você. Isso é tranquilo para você, de verdade, por dentro, e não só no que diz em voz alta?';

  @override
  String get onboarding_quizPrompt20 => 'Você acha difícil tolerar o silêncio de alguém próximo?';

  @override
  String get onboarding_quizScene20 => 'Uma mensagem visualizada sem resposta. Uma noite silenciosa depois de um momento tenso. Um dia sem contato quando normalmente há. Isso é só silêncio ou é barulhento e difícil de suportar?';

  @override
  String get onboarding_quizPrompt21 => 'Você consegue pedir desculpas sem perder o senso de quem você é?';

  @override
  String get onboarding_quizScene21 => 'Você deve um pedido de desculpas e sabe disso. Dizer “eu errei” parece consertar algo ou abrir mão de algo, como perder um pouco de você?';

  @override
  String get onboarding_quizPrompt22 => 'Você às vezes testa se alguém realmente se importa?';

  @override
  String get onboarding_quizScene22 => 'Em vez de perguntar, você se afasta um pouco para ver se a pessoa vai atrás. Ou fica em silêncio sobre algo que doeu, para ver se ela percebe. A maioria só nota isso depois.';

  @override
  String get onboarding_quizPrompt23 => 'Você precisa de independência emocional para se sentir seguro?';

  @override
  String get onboarding_quizScene23 => 'Você está se aproximando de alguém e as coisas vão bem. Você ainda quer manter uma parte de si que seja só sua, seus próprios pensamentos, suas próprias decisões, ou a própria proximidade é o que faz você se sentir seguro?';

  @override
  String get onboarding_quizPrompt24 => 'Você consegue descrever com clareza seus padrões de relacionamento?';

  @override
  String get onboarding_quizScene24 => 'Pense nos seus relacionamentos passados ou amizades próximas. Você nota que faz a mesma coisa toda vez, o mesmo tipo de briga, o mesmo momento em que as coisas começam a dar errado? Ou cada um parece uma história separada?';

  @override
  String get onboarding_quizPrompt25 => 'Você acredita que a proximidade pode ser estável sem ser perfeita?';

  @override
  String get onboarding_quizScene25 => 'Semanas ruins, coisas em que vocês nunca vão concordar totalmente, fases em que se sentem distantes. Um bom relacionamento pode incluir tudo isso ou isso significa que algo está errado?';

  @override
  String get auth_pathPartnerTitle => 'Com seu parceiro';

  @override
  String get auth_pathPartnerSubtitle => 'Um espaço privado para vocês dois.';

  @override
  String get auth_pathPartnerWhatTitle => 'Attune para casais';

  @override
  String get auth_pathPartnerWhatText => 'Você e seu parceiro compartilham no Attune um espaço privado que só vocês dois podem ver. Ele é aberto quando seu parceiro entra.';

  @override
  String get auth_pathPartnerTalkTitle => 'Conversar e jogar';

  @override
  String get auth_pathPartnerChat => '**Conversa:** a conversa privada de vocês, só os dois.';

  @override
  String get auth_pathPartnerGames => '**Jogos:** Isso ou aquilo, Verdade ou desafio, 36 perguntas e Paint Ball. Nenhuma pontuação é marcada contra você.';

  @override
  String get auth_pathPartnerStreaks => '**Streaks:** uma foto ou vídeo rápido que seu parceiro vê uma vez e depois some.';

  @override
  String get auth_pathPartnerNoticed => '**“Eu percebi…”:** pequenos agradecimentos específicos, guardados em um pote privado.';

  @override
  String get auth_pathPartnerWinBullet => '**Compartilhar uma conquista:** boas notícias, grandes ou pequenas, para seu parceiro poder perguntar sobre elas.';

  @override
  String get auth_pathPartnerPlanTitle => 'Planejem a vida juntos';

  @override
  String get auth_pathPartnerJournal => '**Diário do casal:** planos com listas, enquetes de datas, contagens regressivas, dinheiro compartilhado e metas. O Attune nunca classifica quem pagou mais.';

  @override
  String get auth_pathPartnerCalendar => '**Calendário:** seus encontros e pequenos rituais, sugeridos, nunca impostos.';

  @override
  String get auth_pathPartnerMap => '**Seu mapa:** mais ou menos a distância entre vocês, só quando os dois ativam. Nunca seu endereço.';

  @override
  String get auth_pathPartnerWidgets => '**Widgets da tela inicial** no iPhone e no Android: a distância entre vocês, ou os dias até ficarem juntos, e seus próximos planos.';

  @override
  String get auth_pathPartnerUnderstandTitle => 'Entenderem-se melhor';

  @override
  String get auth_pathPartnerPulse => '**Pulse:** um resumo semanal de quão conectados vocês estiveram.';

  @override
  String get auth_pathPartnerMonthly => '**Resumo mensal:** uma síntese do mês de vocês, com a origem dela. Nunca um julgamento.';

  @override
  String get auth_pathPartnerHelpSay => '**Me ajude a dizer isto:** palavras melhores para uma mensagem difícil, só quando você toca nisso.';

  @override
  String get auth_pathPartnerAiTip => 'Algumas delas usam IA. Ela lê a conversa de vocês só depois que os dois concordam, e o que sugere a um de vocês nunca é mostrado ao outro.';

  @override
  String get auth_pathPartnerStartTitle => 'Como começa';

  @override
  String get auth_pathPartnerStartText => 'Depois de se cadastrar, convide seu parceiro com um link ou um código. Até seu parceiro entrar, seu diário e seus quizzes já funcionam para você.';

  @override
  String get auth_pathPartnerInvitedTip => 'Já recebeu um convite? Escolha esta opção e toque em **Meu parceiro já me convidou**.';

  @override
  String get auth_pathPartnerFaqReadyQ => 'E se meu parceiro não estiver pronto para entrar?';

  @override
  String get auth_pathPartnerFaqReadyA => 'Seu diário e seus quizzes funcionam sozinhos. Seu convite continua pronto e você pode enviar um novo a qualquer momento.';

  @override
  String get auth_pathPartnerFaqJournalQ => 'Meu parceiro pode ler meu diário?';

  @override
  String get auth_pathPartnerFaqJournalA => 'Não. Seu diário é sempre só seu.';

  @override
  String get auth_pathPartnerFaqAiQ => 'A IA lê nossa conversa?';

  @override
  String get auth_pathPartnerFaqAiA => 'Só depois que os dois concordarem. O que ela sugere a um de vocês nunca é mostrado ao outro, e “Me ajude a dizer isto” só funciona quando você toca nele.';

  @override
  String get auth_pathPartnerFaqMapQ => 'Meu parceiro pode ver onde eu estou?';

  @override
  String get auth_pathPartnerFaqMapA => 'Só uma área aproximada, de cerca de um quilômetro ou mais de largura, e só quando os dois ativam o mapa. Você pode pausar a qualquer momento e ninguém é avisado.';

  @override
  String get auth_pathPartnerFaqChangeQ => 'Posso mudar isso depois?';

  @override
  String get auth_pathPartnerFaqChangeA => 'Sim, em Configurações → Como você usa o Attune. Se o espaço compartilhado de vocês estiver aberto, primeiro você o pausa ou o encerra. Ninguém é avisado quando você muda.';

  @override
  String get auth_pathMeetingTitle => 'Conhecer alguém';

  @override
  String get auth_pathMeetingSubtitle => 'Algumas apresentações por dia. Só quando for mútuo.';

  @override
  String get auth_pathMeetingWhatTitle => 'Attune para encontros';

  @override
  String get auth_pathMeetingWhatText => 'Este é o recurso de encontros do Attune. Em vez de deslizar perfis, o Attune apresenta você a poucas pessoas por dia, escolhidas pelo que vocês dois querem. É para adultos que não são casados nem estão em um relacionamento.';

  @override
  String get auth_pathMeetingHowTitle => 'Como funciona';

  @override
  String get auth_pathMeetingSetup => '**Configure seu perfil:** doze passos curtos, com 2 a 6 fotos e 2 perguntas.';

  @override
  String get auth_pathMeetingAge => '**Confirme sua idade:** um breve vídeo selfie antes da sua primeira apresentação. Ele é excluído imediatamente.';

  @override
  String get auth_pathMeetingIntros => '**Receba suas apresentações:** até 3 pessoas por dia, no horário que você escolher. Cada uma diz por que vocês foram apresentados e espera por você por sete dias.';

  @override
  String get auth_pathMeetingInterested => '**Tenho interesse ou Não é para mim:** ninguém sabe que você recusou. Só há match quando os dois têm interesse.';

  @override
  String get auth_pathMeetingChat => '**Conversa:** depois de um match, vocês conversam no Attune. Seu número de telefone e outros dados de contato ficam ocultos até os dois escolherem trocá-los.';

  @override
  String get auth_pathMeetingSafeTitle => 'Manter-se em segurança';

  @override
  String get auth_pathMeetingSafeReport => 'Denuncie, bloqueie ou desfaça o match a qualquer momento. Uma pessoa analisa cada denúncia.';

  @override
  String get auth_pathMeetingSafePause => 'Pause os encontros quando quiser. Ninguém é avisado.';

  @override
  String get auth_pathMeetingSafeLock => 'Notificações discretas e, se você quiser, um bloqueio para os encontros.';

  @override
  String get auth_pathMeetingFaqSwipeQ => 'Isso é deslizar perfis?';

  @override
  String get auth_pathMeetingFaqSwipeA => 'Não. Você recebe poucas apresentações por dia, cada uma com o motivo de vocês terem sido apresentados. Sem pilha de perfis, sem ficar navegando, sem contadores.';

  @override
  String get auth_pathMeetingFaqSeeQ => 'O que outras pessoas veem sobre mim?';

  @override
  String get auth_pathMeetingFaqSeeA => 'Suas fotos e respostas. Ninguém vê quem você gostaria de conhecer, sua localização exata ou sua data de nascimento.';

  @override
  String get auth_pathMeetingFaqSwapQ => 'Quando podemos trocar números?';

  @override
  String get auth_pathMeetingFaqSwapA => 'Depois de alguns dias de conversa, qualquer um dos dois pode oferecer. Os dados de contato só são compartilhados quando os dois concordam.';

  @override
  String get auth_pathMeetingFaqJournalQ => 'Meu diário é usado para me apresentar?';

  @override
  String get auth_pathMeetingFaqJournalA => 'Não. Nada do seu diário, dos seus quizzes ou da Cura é usado para apresentar você, e a IA nunca lê isso.';

  @override
  String get auth_pathMeetingFaqBothQ => 'Posso conhecer alguém e compartilhar um espaço com um parceiro?';

  @override
  String get auth_pathMeetingFaqBothA => 'Não. Os encontros e um espaço compartilhado nunca ficam ativos ao mesmo tempo.';

  @override
  String get auth_pathJustTitle => 'Só para você';

  @override
  String get auth_pathJustSubtitle => 'Um diário privado, quizzes e Cura, esteja você solteiro ou não.';

  @override
  String get auth_pathJustWhatTitle => 'Attune para você';

  @override
  String get auth_pathJustWhatText => 'Um espaço privado para a sua própria vida, com ou sem relacionamento, ou no meio do caminho. Ninguém mais vê.';

  @override
  String get auth_pathJustGetTitle => 'O que você recebe';

  @override
  String get auth_pathJustJournal => '**Seu diário:** escreva quando quiser. Você pode receber uma breve reflexão, baseada só no que você escreveu. Sem sequências, sem medalhas.';

  @override
  String get auth_pathJustQuizzesAll => '**Quizzes:** curtos, sobre apego, o que parece amor para você, como você se comunica e como lida com conflitos.';

  @override
  String get auth_pathJustQuizzesTwo => '**Quizzes:** curtos, sobre apego e sobre o que parece amor para você.';

  @override
  String get auth_pathJustHealing => '**Cura:** um caminho gentil, passo a passo, depois que um relacionamento termina, no seu ritmo.';

  @override
  String get auth_pathJustOpinions => '**Opiniões:** pensamentos anônimos e sinceros de pessoas que estão passando pelas mesmas coisas.';

  @override
  String get auth_pathJustSupportTip => 'Os recursos de apoio são sempre gratuitos, de qualquer jeito que você use o Attune.';

  @override
  String get auth_pathJustFaqPartnerQ => 'Eu tenho um parceiro. Ainda posso escolher isto?';

  @override
  String get auth_pathJustFaqPartnerA => 'Sim. Este espaço é só seu, seja qual for o seu relacionamento.';

  @override
  String get auth_pathJustFaqSeeQ => 'Alguém pode ver meu diário?';

  @override
  String get auth_pathJustFaqSeeA => 'Não. Seu diário é sempre só seu.';

  @override
  String get auth_pathJustFaqLaterQ => 'Posso convidar um parceiro depois?';

  @override
  String get auth_pathJustFaqLaterA => 'Sim. Toque em Convidar um parceiro na sua página Eu. Seu diário continua sendo seu.';

  @override
  String get auth_pathJustFaqHealingQ => 'A Cura é terapia?';

  @override
  String get auth_pathJustFaqHealingA => 'Não. A Cura é uma reflexão guiada, não é terapia, tratamento nem diagnóstico.';

  @override
  String get safety_helplines => 'Linhas de apoio';

  @override
  String get safety_countryGhana => '🇬🇭 Gana';

  @override
  String get safety_countryUs => '🇺🇸 Estados Unidos';

  @override
  String get safety_countryUk => '🇬🇧 Reino Unido';

  @override
  String get safety_tipsHeading => 'Dicas de segurança';

  @override
  String get safety_tipInstincts => 'Confie no seu instinto: você sabe o que parece seguro e o que não parece.';

  @override
  String get safety_tipPlan => 'Considere criar um plano de segurança para sair rápido, se for preciso.';

  @override
  String get safety_tipReachOut => 'Procure alguém em quem você confia: um amigo, um familiar ou um profissional.';

  @override
  String get safety_tipEmergency => 'Se você estiver em perigo imediato, ligue para o número de emergência da sua região.';

  @override
  String get safety_pinTitle => 'PIN de segurança';

  @override
  String get safety_pinIntro => 'Depois de usar a saída rápida, o Attune pede este PIN antes de abrir de novo. Se você esquecer, pode sair e entrar de novo com seu número de telefone.';

  @override
  String get safety_pinSaveFailed => 'Não foi possível salvar. Tente de novo.';

  @override
  String get safety_pinDigitsRule => 'Use de 4 a 8 dígitos.';

  @override
  String get safety_pinMismatch => 'Esses PINs não são iguais.';

  @override
  String get safety_pinWait => 'Tente de novo mais tarde.';

  @override
  String get safety_pinWrong => 'Esse PIN não confere.';

  @override
  String get safety_pinChoose => 'Escolha um PIN de 4 a 8 dígitos';

  @override
  String get safety_pinEnterAgain => 'Digite de novo';

  @override
  String get safety_pinEnterCurrent => 'Digite seu PIN atual';

  @override
  String get safety_next => 'Próximo';

  @override
  String get safety_pinSet => 'Definir um PIN';

  @override
  String get safety_pinEveryOpen => 'Pedir meu PIN toda vez que o Attune abrir';

  @override
  String get safety_pinChange => 'Alterar PIN';

  @override
  String get safety_pinRemove => 'Remover PIN';

  @override
  String get safety_pinPromptTitle => 'Defina um PIN de segurança';

  @override
  String get safety_pinPromptBody => 'Para que ninguém consiga abrir o Attune depois que você sair às pressas.';

  @override
  String get safety_pinPromptSet => 'Definir PIN';

  @override
  String get safety_enterSafetyPin => 'Digite seu PIN de segurança';

  @override
  String get safety_confirm => 'Confirmar';

  @override
  String safety_digitsEntered(int length) {
    String _temp0 = intl.Intl.pluralLogic(
      length,
      locale: localeName,
      other: '$length dígitos digitados',
      one: '1 dígito digitado',
    );
    return '$_temp0';
  }

  @override
  String get safety_delete => 'Apagar';

  @override
  String safety_retrySeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tente de novo em $count segundos.',
      one: 'Tente de novo em 1 segundo.',
    );
    return '$_temp0';
  }

  @override
  String safety_retryMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tente de novo em $count minutos.',
      one: 'Tente de novo em 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String get safety_retryAboutHour => 'Tente de novo em cerca de uma hora.';

  @override
  String safety_retryHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tente de novo em cerca de $count horas.',
      one: 'Tente de novo em cerca de 1 hora.',
    );
    return '$_temp0';
  }

  @override
  String get safety_signOutFailed => 'Não foi possível sair. Tente de novo.';

  @override
  String get safety_signOutConfirm => 'Sair do Attune? Você vai precisar do seu número de telefone para entrar de novo. Seu PIN será removido.';

  @override
  String get safety_enterPin => 'Digite o PIN';

  @override
  String get safety_unlock => 'Desbloquear';

  @override
  String get safety_forgotPin => 'Esqueceu o PIN?';

  @override
  String get safety_quickExitGestureArea => 'Área do gesto de saída rápida';

  @override
  String get safety_checkRowTitle => 'Um check-in privado sobre o quanto você se sente em segurança';

  @override
  String get safety_checkRowSubtitle => 'Só para você. Nada é guardado nem compartilhado.';

  @override
  String get safety_checkOfferBody => 'Quatro perguntas rápidas, só para você. Nada é guardado nem compartilhado.';

  @override
  String get safety_checkStart => 'Começar';

  @override
  String get safety_checkTitle => 'Um check-in privado';

  @override
  String get safety_checkItemEmotional => '[DRAFT] No último ano, seu parceiro humilhou você ou maltratou você emocionalmente de outras formas?';

  @override
  String get safety_checkItemAfraid => '[DRAFT] No último ano, você teve medo do seu parceiro?';

  @override
  String get safety_checkItemSexual => '[DRAFT] No último ano, seu parceiro estuprou você ou forçou você a qualquer tipo de atividade sexual?';

  @override
  String get safety_checkItemPhysical => '[DRAFT] No último ano, seu parceiro chutou, bateu, deu tapas ou machucou fisicamente você de outra forma?';

  @override
  String get safety_checkYes => 'Sim';

  @override
  String get safety_checkNo => 'Não';

  @override
  String get safety_checkPreferNot => 'Prefiro não dizer';

  @override
  String safety_checkAnnounce(int number, int total, String question) {
    return 'Pergunta $number de $total. $question';
  }

  @override
  String get safety_checkSendFailed => 'Não foi possível enviar. Tente de novo.';

  @override
  String get safety_checkLeave => 'Sair do check-in';

  @override
  String get safety_checkPrivacyHint => 'Só para você. Suas respostas nunca são guardadas nem mostradas a ninguém, nem mesmo ao seu parceiro.';

  @override
  String get safety_checkResourcesTitle => 'Você não precisa enfrentar isso por conta própria.';

  @override
  String get safety_checkResourcesBody => 'O apoio é privado e gratuito. Você pode ligar, mandar mensagem ou ler no seu ritmo, e sair quando precisar.';

  @override
  String get safety_checkSeeSupport => 'Ver opções de apoio';

  @override
  String get safety_checkPlainTitle => 'O apoio está aqui sempre que você quiser.';

  @override
  String get safety_checkSupportOptions => 'Opções de apoio';

  @override
  String get safety_checkThanks => 'Obrigado.';

  @override
  String get safety_outsideTitle => 'Um olhar externo qualificado';

  @override
  String get safety_outsideIntro => 'Procurar ajuda juntos não é sinal de que algo está quebrado. Muitos casais vão para se entenderem melhor, muito antes de as coisas ficarem difíceis.';

  @override
  String get safety_outsideWhatTitle => 'O que é a terapia de casal';

  @override
  String get safety_outsideWhatBody => 'Você e seu parceiro se encontram com alguém treinado para ajudar duas pessoas a realmente se ouvirem. Geralmente é uma hora por semana durante alguns meses, presencialmente ou on-line. Muitos casais vão quando as coisas estão bem, para que continuem assim.';

  @override
  String get safety_outsideFitTitle => 'O que torna alguém uma boa escolha';

  @override
  String get safety_outsideFitLead => 'Procure alguém que:';

  @override
  String get safety_outsideFitMethods => 'trabalhe com um método que tenha boas evidências por trás. Três comuns: a terapia focada nas emoções (EFT), sobre os sentimentos por trás das brigas; a terapia comportamental integrativa de casal (IBCT), sobre aceitar um ao outro enquanto os dois mudam; e a terapia comportamental de casal (BCT), sobre novas formas de conversar e resolver problemas.';

  @override
  String get safety_outsideFitSeparate => 'atenda cada um de vocês a sós pelo menos uma vez, para que qualquer um possa dizer o que é difícil dizer juntos.';

  @override
  String get safety_outsideFitEasy => 'seja fácil de conversar. Se não for, tudo bem tentar outra pessoa.';

  @override
  String get safety_outsideFindTitle => 'Onde encontrar alguém';

  @override
  String get safety_outsideFindBody => '[DRAFT] Em Gana, peça a uma clínica ou ao seu médico um psicólogo de aconselhamento. Em outros lugares, a associação nacional de psicologia ou de aconselhamento mantém uma lista.';

  @override
  String get safety_outsideLinkRelate => 'Relate (Reino Unido)';

  @override
  String get safety_outsideLinkBacp => 'Diretório de terapeutas da BACP (Reino Unido)';

  @override
  String get safety_outsideLinkAamft => 'Localizador de terapeutas da AAMFT (EUA)';

  @override
  String get safety_outsideAloneTitle => 'Ir por conta própria';

  @override
  String get safety_outsideAloneBody => 'Você pode procurar alguém por conta própria, seja qual for a decisão do seu parceiro. Muitas vezes é aí que as coisas começam a mudar.';

  @override
  String get safety_outsideStrugglingTitle => 'Quando seu parceiro está passando por dificuldades';

  @override
  String get safety_outsideStrugglingBody => '[DRAFT] Se a pessoa puder estar em perigo, ligue agora para o número de emergência da sua região. Caso contrário, fique por perto e escute mais do que aconselha. Cuide de você também: você pode apoiar sem carregar tudo isso por conta própria.';

  @override
  String get safety_outsideFindSupport => 'Encontrar apoio';

  @override
  String get safety_outsideFindSupportSub => 'Linhas de apoio perto de você';

  @override
  String get onboarding_modeSingle => 'Sem parceiro';

  @override
  String get onboarding_modeWaitingForPartner => 'Aguardando o parceiro';

  @override
  String get onboarding_modeInRelationship => 'Em um relacionamento';

  @override
  String get onboarding_anchorsPersonalPrompt1 => 'O que você mais quer entender sobre si mesmo nos relacionamentos?';

  @override
  String get onboarding_anchorsPersonalPrompt2 => 'Que padrão de relacionamentos passados você está tentando viver de outro jeito?';

  @override
  String get onboarding_anchorsPersonalPrompt3 => 'Como é, para você, um relacionamento estável?';

  @override
  String get onboarding_anchorsPersonalExample1a => 'Eu me fecho em vez de dizer o que me incomoda';

  @override
  String get onboarding_anchorsPersonalExample1b => 'Quero saber por que escolho parceiros que parecem indisponíveis';

  @override
  String get onboarding_anchorsPersonalExample1c => 'Não sei se eu realmente gosto de ficar sozinho ou se só tenho medo de proximidade';

  @override
  String get onboarding_anchorsPersonalExample2a => 'Parar de presumir que a pessoa vai embora antes de dar a ela um motivo para ficar';

  @override
  String get onboarding_anchorsPersonalExample2b => 'Falar mais cedo em vez de esperar até já estar ressentido';

  @override
  String get onboarding_anchorsPersonalExample2c => 'Deixar alguém entrar mais devagar, mas com mais sinceridade';

  @override
  String get onboarding_anchorsPersonalExample3a => 'Poder discordar sem que nenhum de nós entre em pânico';

  @override
  String get onboarding_anchorsPersonalExample3b => 'Saber em que pé estou mesmo em um dia calmo e sem novidades';

  @override
  String get onboarding_anchorsPersonalExample3c => 'Voltarmos um para o outro depois de um momento ruim, e não apenas evitá-lo';

  @override
  String get onboarding_anchorsCouplePrompt1 => 'Qual é uma coisa que você realmente admira no seu parceiro?';

  @override
  String get onboarding_anchorsCouplePrompt2 => 'O que você espera que este relacionamento lhe dê mais?';

  @override
  String get onboarding_anchorsCouplePrompt3 => 'Que padrão de relacionamentos passados você está tentando viver de outro jeito?';

  @override
  String get onboarding_anchorsCoupleExample1a => 'Como ele ou ela mantém a calma quando eu me descontrolo';

  @override
  String get onboarding_anchorsCoupleExample1b => 'O jeito como ele ou ela lembra de coisas pequenas que eu mencionei uma vez só';

  @override
  String get onboarding_anchorsCoupleExample1c => 'A paciência dele ou dela quando preciso de tempo antes de conseguir falar de algo';

  @override
  String get onboarding_anchorsCoupleExample2a => 'Mais reconforto sem precisar pedir';

  @override
  String get onboarding_anchorsCoupleExample2b => 'Sentir que somos uma equipe quando as coisas ficam difíceis, e não adversários';

  @override
  String get onboarding_anchorsCoupleExample2c => 'Mais tempo juntos, leve e sem planejamento';

  @override
  String get onboarding_anchorsCoupleExample3a => 'Trazer os problemas mais cedo em vez de deixar que se acumulem';

  @override
  String get onboarding_anchorsCoupleExample3b => 'Não ficar em silêncio quando estou realmente magoado';

  @override
  String get onboarding_anchorsCoupleExample3c => 'Confiar em vez de precisar de provas constantes';

  @override
  String get onboarding_docWhatYoureAboutToDo => 'O que você vai fazer';

  @override
  String get onboarding_docHowEachQuestionWorks => 'Como cada pergunta funciona';

  @override
  String get onboarding_docWhyWeAsk => 'Por que perguntamos';

  @override
  String get onboarding_anchorsDocTitle => 'Sobre suas âncoras';

  @override
  String get onboarding_anchorsDocSubtitleSingle => 'A seguir: três âncoras, perguntas curtas e abertas sobre o que você quer entender sobre si mesmo e o que espera fazer de outro jeito. Ao contrário do quiz, aqui não há escala: você escreve sua própria resposta, com suas próprias palavras. Leva cerca de 2 a 3 minutos e é o próximo passo, logo depois de fechar isto.';

  @override
  String get onboarding_anchorsDocSubtitleCouple => 'A seguir: três âncoras, perguntas curtas e abertas sobre o seu relacionamento, com suas próprias palavras. Ao contrário do quiz, aqui não há escala: você escreve uma resposta de verdade, não uma nota. Leva cerca de 2 a 3 minutos e é o próximo passo, logo depois de fechar isto.';

  @override
  String get onboarding_anchorsDocSectionTitle => 'Sobre as âncoras';

  @override
  String get onboarding_anchorsDocSectionSubtitle => 'Uma âncora é uma resposta escrita curta, com suas próprias palavras, a uma pergunta que importa para o modo como o Attune entende você. Enquanto o quiz mede seus padrões gerais em uma escala, as âncoras captam os detalhes específicos e atuais que uma escala não consegue: no que você está realmente pensando agora.';

  @override
  String get onboarding_anchorsDocWhat => 'Você vai responder a três perguntas abertas digitando uma resposta de verdade: uma ou duas frases bastam. Não há escala nem tamanho certo; esta é a única parte da introdução escrita inteiramente com suas próprias palavras.';

  @override
  String get onboarding_anchorsDocHowIntro => 'Toda âncora segue o mesmo layout, para que as três pareçam familiares:';

  @override
  String get onboarding_anchorsDocHow1 => 'Um título curto indica em qual âncora você está: âncora 1, 2 ou 3';

  @override
  String get onboarding_anchorsDocHow2 => 'A pergunta fica acima do campo, por exemplo “Qual é uma coisa que você realmente admira no seu parceiro?”';

  @override
  String get onboarding_anchorsDocHow3 => 'Em uma caixa de texto você digita sua resposta; ela cresce conforme você escreve';

  @override
  String get onboarding_anchorsDocHow4 => 'Abaixo da caixa, alguns exemplos mostram o tipo de resposta que cabe, para que uma caixa vazia não seja seu único ponto de partida';

  @override
  String get onboarding_anchorsDocHow5 => 'Quando as três estiverem preenchidas, Continuar leva você ao próximo passo';

  @override
  String get onboarding_anchorsDocWhySingleIntro => 'O quiz mostra ao Attune seus padrões gerais; as âncoras mostram o que realmente está acontecendo com você agora. Juntos, eles dão às suas reflexões e percepções algo concreto para trabalhar:';

  @override
  String get onboarding_anchorsDocWhySingle1 => 'Seus objetivos e sua história específicos moldam a linguagem que o Attune usa com você, não só o resultado do quiz';

  @override
  String get onboarding_anchorsDocWhySingle2 => 'As percepções podem se referir ao que você realmente disse, em vez de adivinhar a sua situação';

  @override
  String get onboarding_anchorsDocWhySingle3 => 'Se você se vincular a um parceiro mais tarde, essas âncoras já fazem parte do seu perfil';

  @override
  String get onboarding_anchorsDocWhyCoupleIntro => 'O quiz mostra ao Attune seus padrões gerais; as âncoras mostram o que realmente está acontecendo agora no relacionamento de vocês:';

  @override
  String get onboarding_anchorsDocWhyCouple1 => 'Suas respostas específicas dão ao Attune contexto real em vez de conselhos genéricos sobre relacionamentos';

  @override
  String get onboarding_anchorsDocWhyCouple2 => 'Quando você e seu parceiro estiverem vinculados, as percepções compartilhadas poderão se basear no que os dois realmente disseram';

  @override
  String get onboarding_anchorsDocWhyCouple3 => 'A orientação para conflitos e as sugestões podem se referir às coisas reais que cada um de vocês espera';

  @override
  String get onboarding_anchorsDocHonesty => 'Escreva o que é realmente verdade para você, não o que soa bem: curto e sincero é mais útil do que longo e polido.';

  @override
  String get onboarding_anchorsDocPrivacyCouple => 'Suas âncoras individuais continuam privadas. Seu parceiro só vê percepções derivadas das respostas dos dois juntas, nunca o seu texto original.';

  @override
  String get onboarding_anchorsDocPrivacySingle => 'Suas âncoras são privadas, só para você. Nada aqui é compartilhado com ninguém, e se você se vincular a um parceiro mais tarde, ele ainda assim só verá percepções derivadas, nunca o seu texto original.';

  @override
  String get onboarding_anchorsDocFaq1Q => 'Qual deve ser o tamanho das minhas respostas?';

  @override
  String get onboarding_anchorsDocFaq1A => 'Uma ou duas frases bastam. Não há mínimo nem máximo; os exemplos abaixo de cada campo mostram o tamanho e o nível de detalhe que funcionam bem.';

  @override
  String get onboarding_anchorsDocFaq2Q => 'E se eu não souber como responder?';

  @override
  String get onboarding_anchorsDocFaq2A => 'Use os exemplos abaixo do campo como ponto de partida, ou escreva o que for mais próximo da verdade, mesmo que pareça incompleto: você sempre pode atualizar depois em Configurações.';

  @override
  String get onboarding_anchorsDocFaqPartnerQ => 'Meu parceiro pode ver minhas âncoras individuais?';

  @override
  String get onboarding_anchorsDocFaqPartnerA => 'Não. Seu parceiro só vê as percepções derivadas das respostas dos dois juntas, nunca o seu texto original.';

  @override
  String get onboarding_anchorsDocFaq3Q => 'Posso mudar minhas âncoras depois?';

  @override
  String get onboarding_anchorsDocFaq3A => 'Sim, você pode rever e atualizar suas âncoras em Configurações a qualquer momento, e suas percepções serão atualizadas de acordo.';

  @override
  String get onboarding_attachDocTitle => 'Sobre o quiz de apego';

  @override
  String onboarding_attachDocSubtitleSingle(int count) {
    return 'A seguir: um quiz de apego, um conjunto de perguntas que revelam como você costuma criar vínculos, confiar e lidar com conflitos em relacionamentos próximos. Você não precisa estar em um relacionamento para responder, e não deveria esperar até estar. Seus padrões de apego já são seus; eles aparecem em como você namora, em como lida com a proximidade e no que você percebe nas outras pessoas. Você vai responder a $count perguntas curtas de 1 (não, na verdade não) a 5 (sim, com certeza), e leva cerca de 3 a 5 minutos. Este é o próximo passo, logo depois de fechar isto.';
  }

  @override
  String onboarding_attachDocSubtitleCouple(int count) {
    return 'A seguir: um quiz de apego, um conjunto de perguntas que revelam como você costuma criar vínculos, confiar e lidar com conflitos em relacionamentos próximos. Não é um teste de aprovado ou reprovado; é como o Attune aprende os padrões que fazem de você quem você é, para que as percepções e sugestões que você receber depois combinem de verdade com o estilo do relacionamento de vocês. Você vai responder a $count perguntas curtas de 1 (não, na verdade não) a 5 (sim, com certeza), e leva cerca de 3 a 5 minutos. Este é o próximo passo, logo depois de fechar isto.';
  }

  @override
  String get onboarding_attachDocSectionTitle => 'Sobre o quiz';

  @override
  String get onboarding_attachDocSectionSubtitle => 'Um quiz de apego é um conjunto de perguntas usado para entender como você se relaciona com os outros, especialmente em relacionamentos próximos ou amorosos. Ele não faz diagnóstico nem julga você; ele mapeia suas tendências naturais em torno de confiança, proximidade e conflito, para que o Attune possa adaptar a orientação a como você realmente é, e não a uma média genérica.';

  @override
  String onboarding_attachDocWhat(int count) {
    return 'Você vai passar por $count perguntas curtas sobre como você se relaciona com os outros: proximidade, confiança, comunicação, conflito. Em cada uma, você diz o quanto é um sim ou um não para você. Não há respostas certas.';
  }

  @override
  String onboarding_attachDocHowIntro(int count) {
    return 'Toda pergunta segue o mesmo layout, então depois de fazer uma você já conhece o ritmo das $count:';
  }

  @override
  String onboarding_attachDocHow1(int count) {
    return 'Um selo numérico mostra em qual pergunta você está, de $count';
  }

  @override
  String get onboarding_attachDocHow2 => 'Uma pergunta curta é o que você realmente responde, por exemplo “É fácil para você pedir reconforto quando precisa?”';

  @override
  String get onboarding_attachDocHow3 => 'Embaixo, uma ou duas linhas apresentam a cena com um momento com o qual você se identifica; se quiser a versão mais completa, com mais contexto, toque nela para expandir';

  @override
  String get onboarding_attachDocHow4 => 'Uma fileira de números de 1 a 5 é como você responde: toque no que combinar';

  @override
  String get onboarding_attachDocHow5 => 'A escala está rotulada: 1 = Não, na verdade não, e 5 = Sim, com certeza';

  @override
  String get onboarding_attachDocHow6 => 'Toque em Próxima depois de responder para ir à pergunta seguinte; Voltar está lá se você quiser mudar algo';

  @override
  String get onboarding_attachDocWhySingleTitle => 'Por que fazer isto se você está sem parceiro?';

  @override
  String get onboarding_attachDocWhySingleIntro => 'Esta é a pergunta que a maioria das pessoas faz aqui, e é justa. Os padrões de apego não são criados por um relacionamento: eles aparecem em um. Os seus já influenciam como você lê o interesse, quanta proximidade é confortável e o que você faz quando algo fica em silêncio. Fazer agora significa:';

  @override
  String get onboarding_attachDocWhySingle1 => 'Suas reflexões e as percepções do seu diário são lidas desde o primeiro dia com base nos seus padrões reais, em vez de conselhos genéricos';

  @override
  String get onboarding_attachDocWhySingle2 => 'Você recebe um perfil de apego pessoal com o qual pode agir sozinho: este é o produto para você, e não um substituto até você ter um parceiro';

  @override
  String get onboarding_attachDocWhySingle3 => 'O pulse pessoal e a memória de padrões têm algo real para trabalhar';

  @override
  String get onboarding_attachDocWhySingle4 => 'Se você se vincular a um parceiro mais tarde, chega com um perfil mais rico do que quem começa do zero';

  @override
  String get onboarding_attachDocWhyCoupleIntro => 'Suas respostas moldam as percepções que o Attune cria para você:';

  @override
  String get onboarding_attachDocWhyCouple1 => 'Um perfil de estilo de apego personalizado, e não um resultado genérico de quiz';

  @override
  String get onboarding_attachDocWhyCouple2 => 'Orientação durante conflitos que leva em conta como você costuma responder à distância e à reconciliação';

  @override
  String get onboarding_attachDocWhyCouple3 => 'Sugestões mais relevantes em todo o app';

  @override
  String get onboarding_attachDocHonesty => 'Responda como você realmente é, não como gostaria de ser: as percepções só são tão úteis quanto a sinceridade por trás delas.';

  @override
  String get onboarding_attachDocPrivacyCouple => 'Suas respostas continuam privadas. Seu parceiro nunca vê seu resultado de apego nem suas respostas; isso é sobre você.';

  @override
  String get onboarding_attachDocPrivacySingle => 'Suas respostas são privadas, só para você. Nada aqui é compartilhado com ninguém, e se você se vincular a um parceiro mais tarde, ele ainda assim nunca verá seu resultado nem suas respostas.';

  @override
  String get onboarding_attachDocFaq1Q => 'Quanto tempo leva o quiz?';

  @override
  String get onboarding_attachDocFaq1A => 'A maioria das pessoas termina em 3 a 5 minutos. Você pode voltar e mudar uma resposta a qualquer momento antes de concluir.';

  @override
  String get onboarding_attachDocFaqRelevanceQ => 'Estou sem parceiro. Este quiz é mesmo relevante para mim?';

  @override
  String get onboarding_attachDocFaqRelevanceA => 'Sim. O estilo de apego descreve como você lida com a proximidade em geral, não só dentro de um relacionamento atual. Ele aparece em encontros, amizades e na família, e muitas vezes é mais claro entre relacionamentos, quando você tem espaço para notar seus próprios padrões sem os de outra pessoa no caminho.';

  @override
  String get onboarding_attachDocFaqAnsweringQ => 'Como respondo a perguntas sobre um parceiro que eu não tenho?';

  @override
  String get onboarding_attachDocFaqAnsweringA => 'Responda com base na sua experiência geral em relacionamentos próximos: parceiros do passado, pessoas com quem você saiu ou como imagina que reagiria. Se uma afirmação realmente não se aplicar a você, responda com o que parecer mais próximo da verdade, em vez de escolher o meio por padrão.';

  @override
  String get onboarding_attachDocFaqWaitQ => 'Posso pular isto até eu estar de fato em um relacionamento?';

  @override
  String get onboarding_attachDocFaqWaitA => 'O quiz faz parte da configuração da sua conta, porque quase tudo o que o Attune oferece a uma pessoa sem parceiro (análise de reflexões, percepções pessoais, memória de padrões) depende de conhecer seus padrões. Esperar deixaria esses recursos funcionando com suposições genéricas. Você pode refazer a qualquer momento se suas circunstâncias mudarem.';

  @override
  String get onboarding_attachDocFaqPartnerQ => 'Meu parceiro pode ver minhas respostas individuais?';

  @override
  String get onboarding_attachDocFaqPartnerA => 'Não. Seu parceiro nunca vê seu resultado de apego nem suas respostas. É uma leitura de você, para você.';

  @override
  String get onboarding_attachDocFaqRetakeQ => 'Posso refazer o quiz depois?';

  @override
  String get onboarding_attachDocFaqRetakeA => 'Sim, você pode rever e atualizar suas respostas em Configurações a qualquer momento, e suas percepções serão atualizadas de acordo.';

  @override
  String get auth_introLine1 => 'Inteligência de relacionamento\npara dois.';

  @override
  String get auth_introLine2 => 'Entenda seus padrões.\nCure seus ciclos.';

  @override
  String get auth_introLine3 => 'Crescer juntos,\nou ficar mais sábio sozinho.';

  @override
  String get auth_countrySearchHint => 'País ou código';

  @override
  String get auth_countryNoneTitle => 'Nenhum país encontrado';

  @override
  String get auth_countryNoneSubtitle => 'Tente buscar pelo nome do país ou pelo código de discagem.';

  @override
  String get auth_logoutTitle => 'Tem certeza de que quer sair?';

  @override
  String get auth_logoutConfirm => 'Sair';

  @override
  String get auth_logoutMessage => 'Você precisaria entrar de novo para acessar sua conta e seus dados';

  @override
  String get auth_signedOut => 'Você saiu com sucesso';

  @override
  String get auth_childSafetyPageFailed => 'Não foi possível abrir essa página. Verifique sua conexão e tente de novo.';

  @override
  String get auth_errReviewHold => 'Precisamos verificar sua conta. Você não pode usar o Attune enquanto fazemos isso. Se você acha que é um engano, entre em contato com o suporte.';

  @override
  String get auth_errDormantUpdate => 'Boas-vindas ao Attune. Vamos configurar tudo para você: atualize o Attune para a versão mais recente para continuar.';

  @override
  String get auth_errTimeout => 'Demorou demais. Verifique sua conexão e tente de novo.';

  @override
  String get auth_errTooManyAttempts => 'Muitas tentativas. Tente de novo mais tarde.';

  @override
  String get auth_errCodeExpired => 'Esse código expirou. Peça um novo.';

  @override
  String get auth_errPhoneSignInOff => 'A entrada por telefone não está disponível no momento.';

  @override
  String get auth_errCheckPhone => 'Verifique o número de telefone e tente de novo.';

  @override
  String get auth_errCouldNotVerify => 'Não foi possível verificar agora. Tente de novo.';

  @override
  String get auth_errCouldNotSendCode => 'Não conseguimos enviar um código agora. Tente de novo mais tarde.';

  @override
  String get auth_errPhoneSignInOffLater => 'A entrada por telefone não está disponível no momento. Tente de novo mais tarde.';

  @override
  String get auth_errCheckPhoneAndCountry => 'Verifique o número de telefone e o código do país e tente de novo.';

  @override
  String get profile_knowYourselfTitle => 'Conheça-se';

  @override
  String get profile_attachmentStyle => 'Estilo de apego';

  @override
  String get profile_loveLanguage => 'O que parece amor';

  @override
  String get profile_loveLanguageStart => 'Adicione a sua';

  @override
  String get profile_communicationStyle => 'Estilo de comunicação';

  @override
  String get profile_conflictStyle => 'Estilo em conflitos';

  @override
  String get profile_startQuiz => 'Começar quiz';

  @override
  String get profile_comingSoon => 'Em breve';

  @override
  String get profile_viewResult => 'Ver resultado';

  @override
  String get profile_yourAttachmentStyle => 'Seu estilo de apego';

  @override
  String get profile_retakeQuiz => 'Refazer quiz';

  @override
  String get profile_close => 'Fechar';

  @override
  String profile_errorLoading(String error) {
    return 'Erro ao carregar o perfil: $error';
  }

  @override
  String get profile_nameRequired => 'O nome é obrigatório.';

  @override
  String get profile_usernameRequired => 'O nome de usuário é obrigatório.';

  @override
  String get profile_usernameNoSpaces => 'Nomes de usuário não podem conter espaços.';

  @override
  String get profile_bioTooLong => 'Sua bio pode ter no máximo 200 caracteres.';

  @override
  String get profile_usernameEmpty => 'O nome de usuário não pode ficar vazio.';

  @override
  String get profile_usernameTooShort => 'O nome de usuário deve ter pelo menos 3 caracteres.';

  @override
  String get profile_usernameTooLong => 'O nome de usuário pode ter no máximo 30 caracteres.';

  @override
  String get profile_usernameBadChars => 'Use apenas letras, números e sublinhados.';

  @override
  String get profile_usernameBadStart => 'O nome de usuário não pode começar com um número nem com um sublinhado.';

  @override
  String get profile_usernameTaken => 'Esse nome de usuário já está em uso.';

  @override
  String get profile_usernameCheckFailed => 'Não conseguimos verificar se esse nome de usuário está livre. Tente de novo.';

  @override
  String profile_feedbackSubtitle(String appName) {
    return 'Compartilhe suas ideias com a equipe do $appName';
  }

  @override
  String get me_loading => 'Carregando';
}
