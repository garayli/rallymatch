// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Korta gel!';

  @override
  String get sportTennis => 'Tênis';

  @override
  String get sportTennisSub => 'Simples e duplas';

  @override
  String get sportPadel => 'Padel';

  @override
  String get sportPadelSub => 'Esporte de raquete';

  @override
  String get sportBadminton => 'Badminton';

  @override
  String get sportBadmintonSub => 'Indoor e outdoor';

  @override
  String get sportSquash => 'Squash';

  @override
  String get sportSquashSub => 'Esporte de quadra';

  @override
  String get skillBeginner => 'Iniciante';

  @override
  String get skillBeginnerSub => 'Menos de 1 ano — aprendendo o básico';

  @override
  String get skillIntermediate => 'Intermediário';

  @override
  String get skillIntermediateSub => '1–4 anos — troca bolas com conforto';

  @override
  String get skillAdvanced => 'Avançado';

  @override
  String get skillAdvancedSub => 'Competitivo — jogo forte e completo';

  @override
  String get skillExpert => 'Expert';

  @override
  String get skillExpertSub => 'Nível de torneio — jogo de elite';

  @override
  String get dayMon => 'Seg';

  @override
  String get dayTue => 'Ter';

  @override
  String get dayWed => 'Qua';

  @override
  String get dayThu => 'Qui';

  @override
  String get dayFri => 'Sex';

  @override
  String get daySat => 'Sáb';

  @override
  String get daySun => 'Dom';

  @override
  String get timeMorning => 'Manhã';

  @override
  String get timeAfternoon => 'Tarde';

  @override
  String get timeEvening => 'Noite';

  @override
  String get courtThemeClub => 'Clube';

  @override
  String get courtThemeClay => 'Saibro';

  @override
  String get courtThemeHard => 'Quadra dura';

  @override
  String get courtThemeGrass => 'Grama';

  @override
  String get navFindOpponent => 'Adversários';

  @override
  String get navOpenMatches => 'Partidas';

  @override
  String get openMatchesTitle => 'Partidas abertas';

  @override
  String get openMatchesMine => 'MINHAS PARTIDAS ABERTAS';

  @override
  String get openMatchesOthers => 'OUTRAS PARTIDAS ABERTAS';

  @override
  String get openMatchesSport => 'Esporte';

  @override
  String get openMatchesDate => 'Data';

  @override
  String get openMatchesNext7Days => 'Próximos 7 dias';

  @override
  String get openMatchesSortSoonest => 'Mais próximas';

  @override
  String get openMatchesSortMostSpots => 'Mais vagas livres';

  @override
  String get openMatchesNoFilterMatch =>
      'Nenhuma partida aberta corresponde a esses filtros.';

  @override
  String get openMatchesNoOthers =>
      'No momento, nenhum outro jogador tem partidas abertas.';

  @override
  String get openMatchesPlayersFilter => 'Jogadores procurados';

  @override
  String get courtFieldLabel => 'Nome da quadra';

  @override
  String get courtFieldHint => 'Digite o nome da quadra';

  @override
  String courtDidYouMean(String name) {
    return 'Você quis dizer $name?';
  }

  @override
  String get openMatchesCityFilter => 'Cidade';

  @override
  String openMatchesMyCity(String city) {
    return 'Minha cidade ($city)';
  }

  @override
  String get openMatchesAllCities => 'Ver todas as cidades';

  @override
  String openMatchesNoneInCity(String city) {
    return 'Nenhuma partida aberta em $city.';
  }

  @override
  String get navMessages => 'Mensagens';

  @override
  String get navNotifications => 'Avisos';

  @override
  String get navProfile => 'Perfil';

  @override
  String get createMatchFab => 'Criar partida';

  @override
  String get matchBadgeLabel => 'PARTIDA';

  @override
  String get requestShort => 'Pedir';

  @override
  String get profileCompleteTitle => 'Complete seu perfil';

  @override
  String profilePercentDone(int percent) {
    return '$percent% completo';
  }

  @override
  String profileMissing(String items) {
    return 'Faltam: $items';
  }

  @override
  String get missingBio => 'bio';

  @override
  String get missingAvailability => 'disponibilidade';

  @override
  String get missingSport => 'esporte';

  @override
  String get missingLevel => 'nível';

  @override
  String get profileSetSchedule => 'Defina sua agenda semanal';

  @override
  String get profileTitle => 'Meu perfil';

  @override
  String get courtThemeTitle => 'Tema da quadra';

  @override
  String get courtThemeSubtitle => 'Escolha o tema de cores do app';

  @override
  String get courtThemeClubSub => 'Azul-marinho e dourado';

  @override
  String get courtThemeClaySub => 'Estilo Roland-Garros';

  @override
  String get courtThemeHardSub => 'Estilo US Open';

  @override
  String get courtThemeGrassSub => 'Estilo Wimbledon';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSubtitle => 'Escolha o idioma do app';

  @override
  String get languageName => 'Português';

  @override
  String get photoUploadSoon => 'Envio de fotos em breve';

  @override
  String profileNtrpLine(String rating, String level) {
    return '🎾  NTRP $rating — $level';
  }

  @override
  String get profileNtrpUnknown => '🎾  NTRP —';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get statWins => 'VITÓRIAS';

  @override
  String get statLosses => 'DERROTAS';

  @override
  String get statPlayed => 'JOGOS';

  @override
  String get statRating => 'NÍVEL';

  @override
  String get uploadScore => 'Enviar placar';

  @override
  String get scoreRequests => 'Pedidos de placar';

  @override
  String get myMatchesHeader => 'MINHAS PARTIDAS';

  @override
  String tabUpcomingCount(int count) {
    return 'Próximas ($count)';
  }

  @override
  String tabPastCount(int count) {
    return 'Passadas ($count)';
  }

  @override
  String tabPendingCount(int count) {
    return 'Pendentes ($count)';
  }

  @override
  String get emptyUpcoming => 'Nenhuma partida próxima';

  @override
  String get emptyPast => 'Nenhuma partida passada';

  @override
  String get emptyPending => 'Nenhum pedido pendente';

  @override
  String get sectionMyGame => 'MEU JOGO';

  @override
  String get reputation => 'Reputação';

  @override
  String get reputationSub => 'Nota 4,9 · 4 avaliações';

  @override
  String get achievements => 'Conquistas';

  @override
  String get achievementsSub => '12 de 18 obtidas';

  @override
  String get myResults => 'Meus resultados';

  @override
  String get myResultsSub => 'Histórico e placares';

  @override
  String get logResult => 'Registrar resultado';

  @override
  String get logResultSub => 'Registre sua última partida';

  @override
  String get sectionAccount => 'CONTA';

  @override
  String get editProfileSub => 'Atualize nome, local, bio e nível';

  @override
  String get gamePreferences => 'Preferências de jogo';

  @override
  String get gamePreferencesSub => 'Nível, tipo de quadra, formato';

  @override
  String get gamePreferencesSoon => 'Preferências de jogo em breve';

  @override
  String get availability => 'Disponibilidade';

  @override
  String get sectionApp => 'APP';

  @override
  String get notifications => 'Notificações';

  @override
  String get notificationsSub => 'Pedidos de partida, lembretes';

  @override
  String get courtThemeOptions => 'Clube / Saibro / Quadra dura / Grama';

  @override
  String get privacySecurity => 'Privacidade e segurança';

  @override
  String get privacySecuritySub =>
      'Gravação de sessão, política de privacidade';

  @override
  String get sectionAbout => 'SOBRE';

  @override
  String get termsPrivacy => 'Termos e privacidade';

  @override
  String get signOut => 'Sair';

  @override
  String get profileLoadingRetry => 'Carregando o perfil, tente novamente';

  @override
  String get profileUpdated => 'Perfil atualizado';

  @override
  String vsOpponent(String name) {
    return 'vs $name';
  }

  @override
  String get statusUpcomingUpper => 'PRÓXIMA';

  @override
  String get statusCompletedUpper => 'CONCLUÍDA';

  @override
  String get statusPendingUpper => 'PENDENTE';

  @override
  String get statusCancelledUpper => 'CANCELADA';

  @override
  String get statusConfirmed => 'Confirmada';

  @override
  String get statusCompleted => 'Concluída';

  @override
  String get statusPending => 'Pendente';

  @override
  String get statusCancelled => 'Cancelada';

  @override
  String get formatDoubles => 'Duplas';

  @override
  String get formatSingles => 'Simples';

  @override
  String get requestMatch => 'Pedir partida';

  @override
  String get sort => 'Ordenar';

  @override
  String get filter => 'Filtrar';

  @override
  String get upcomingMatchesHeader => 'PRÓXIMAS PARTIDAS';

  @override
  String get seeAll => 'Ver tudo';

  @override
  String nearbyPlayersHeader(int count) {
    return '$count JOGADORES PERTO';
  }

  @override
  String get map => 'Mapa';

  @override
  String get openLobbiesEmpty =>
      'Nenhuma partida aberta agora. Crie uma e deixe outros jogadores entrarem.';

  @override
  String get nearbyPlayersEyebrow => 'JOGADORES PERTO';

  @override
  String playersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jogadores estão esperando por você',
      one: '1 jogador está esperando por você',
    );
    return '$_temp0';
  }

  @override
  String get searchNameOrLocation => 'Buscar por nome ou local…';

  @override
  String winRatePercent(int percent) {
    return '$percent% de vitórias';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partidas',
      one: '1 partida',
    );
    return '$_temp0';
  }

  @override
  String get skillShortBeginner => 'Ini.';

  @override
  String get skillShortIntermediate => 'Int.';

  @override
  String get skillShortAdvanced => 'Ava.';

  @override
  String get skillShortExpert => 'Exp.';

  @override
  String get tennisBadge => '🎾 TÊNIS';

  @override
  String get sortDistance => 'Distância';

  @override
  String get sortWins => 'Vitórias';

  @override
  String get sortSheetSubtitle => 'Como ordenar os jogadores';

  @override
  String get apply => 'Aplicar';

  @override
  String get filterTitle => 'Filtrar';

  @override
  String get clear => 'Limpar';

  @override
  String get level => 'Nível';

  @override
  String get distance => 'Distância';

  @override
  String get all => 'Todos';

  @override
  String get join => 'Entrar';

  @override
  String lobbyJoinSent(String sport) {
    return 'Pedido enviado para a partida de $sport!';
  }

  @override
  String get authErrorRateLimit =>
      'Muitas tentativas. Aguarde um pouco e tente novamente.';

  @override
  String get authErrorGeneric => 'Algo deu errado. Tente novamente.';

  @override
  String get authErrorNoAccount =>
      'Nenhuma conta encontrada para este e-mail. Volte e escolha \"Começar\" para se cadastrar.';

  @override
  String get authErrorInvalidEmail => 'Informe um e-mail válido.';

  @override
  String get authErrorCodeInvalidOrExpired =>
      'O código é inválido ou expirou. Peça um novo.';

  @override
  String get authErrorInvalidCode => 'Código inválido. Tente novamente.';

  @override
  String get authErrorResendFailed =>
      'Não foi possível enviar o código. Tente novamente.';

  @override
  String get authCreateAccount => 'Criar conta';

  @override
  String get authWelcomeBack => 'Bem-vindo de volta';

  @override
  String get authEmailPromptSignUp =>
      'Informe seu e-mail e enviaremos um código de uso único';

  @override
  String get authEmailPromptSignIn =>
      'Enviaremos um código de acesso para seu e-mail';

  @override
  String get authEmailLabel => 'E-MAIL';

  @override
  String get authEmailHint => 'voce@exemplo.com';

  @override
  String get authSendCode => 'Enviar código';

  @override
  String get authHaveAccount => 'Já tem uma conta? ';

  @override
  String get authNoAccount => 'Não tem uma conta? ';

  @override
  String get authSignIn => 'Entrar';

  @override
  String get authSignUp => 'Cadastrar-se';

  @override
  String get authCheckEmail => 'Confira seu e-mail';

  @override
  String get authCodeSentTo =>
      'Enviamos um código de 6 dígitos para seu e-mail:\n';

  @override
  String get authVerify => 'Verificar';

  @override
  String get authResendCode => 'Reenviar código';

  @override
  String authResendIn(int seconds) {
    return 'Reenviar em ${seconds}s';
  }

  @override
  String get landingHeadline => 'Encontre seu adversário.';

  @override
  String get landingSubtitle => 'Jogue com tenistas do seu nível.';

  @override
  String get landingStatPlayers => 'Jogadores';

  @override
  String get landingStatMatchRate => 'Compatibilidade';

  @override
  String get landingStatRating => 'Avaliação';

  @override
  String get landingGetStarted => 'Começar';

  @override
  String get landingHaveAccount => 'Entrar';

  @override
  String landingConsent(String terms, String privacyPolicy) {
    return 'Ao continuar, você aceita nossos $terms e confirma que leu nossa $privacyPolicy.';
  }

  @override
  String get landingPrivacyPolicyLink => 'Política de Privacidade';

  @override
  String get landingTermsLink => 'Termos de Uso';

  @override
  String get signupFinish => 'Concluir — Vamos jogar 🎾';

  @override
  String get signupContinue => 'Continuar';

  @override
  String get signupStep1Title => 'Conte um pouco sobre você';

  @override
  String get signupStep1Subtitle => 'Ajude os jogadores a encontrar você';

  @override
  String get signupNameLabel => 'NOME COMPLETO';

  @override
  String get signupNameHint => 'ex.: Alex Morgan';

  @override
  String get signupLocationLabel => 'LOCAL';

  @override
  String get locationProvince => 'Província';

  @override
  String get locationDistrict => 'Distrito';

  @override
  String get locationSelect => 'Escolher';

  @override
  String get locationSearchHint => 'Buscar…';

  @override
  String get locationNoResultsHint =>
      'Escolha o distrito, não o bairro (ex.: Kurtköy → Pendik)';

  @override
  String get locationCountry => 'País';

  @override
  String get locationCity => 'Cidade';

  @override
  String get locationCityNoResultsHint =>
      'Não achou? Escolha a cidade maior mais próxima';

  @override
  String get signupStep2Title => 'Quais esportes você joga?';

  @override
  String get signupStep2Subtitle => 'Escolha todos que quiser';

  @override
  String get signupStep3Title => 'Qual é o seu nível?';

  @override
  String get signupStep3Subtitle =>
      'Seja sincero — isso ajuda a achar as melhores partidas';

  @override
  String get signupStep4Title => 'Quando você costuma estar disponível?';

  @override
  String get signupStep4Subtitle => 'Escolha sua disponibilidade habitual';

  @override
  String get signupDaysHeader => 'DIAS';

  @override
  String get signupTimeOfDayHeader => 'PERÍODO DO DIA';

  @override
  String get profileSaveFailed =>
      'Não foi possível salvar seu perfil. Tente novamente.';

  @override
  String get editAboutLabel => 'SOBRE MIM';

  @override
  String get editAboutHint => 'Seu estilo de jogo, quadras favoritas…';

  @override
  String get editSportsLabel => 'ESPORTES';

  @override
  String get editLevelLabel => 'NÍVEL';

  @override
  String get editDaysLabel => 'DIAS DISPONÍVEIS';

  @override
  String get save => 'Salvar';

  @override
  String get createGameQuestion => 'O que você quer fazer?';

  @override
  String get createGameSubtitle => 'Escolha uma opção e comece.';

  @override
  String get createGameStartMatch => 'Marcar uma partida';

  @override
  String get createGameStartMatchSub =>
      'Combine um jogo com um adversário específico.';

  @override
  String get createGamePublishOpen => 'Publicar partida aberta';

  @override
  String get createGamePublishOpenSub =>
      'Crie um horário público e espere um adversário.';

  @override
  String get errorNotSignedIn => 'Você precisa estar conectado';

  @override
  String get errorRecipientNotRegistered =>
      'Este jogador não está cadastrado, então não dá para enviar mensagem';

  @override
  String get errorMatchUpdateDenied =>
      'Não foi possível atualizar a partida (sem permissão)';

  @override
  String get errorUnknown => 'Algo deu errado. Tente novamente.';

  @override
  String get matchRequestTitle => 'Pedido de partida';

  @override
  String get format => 'Formato';

  @override
  String get dateAndTime => 'Data e hora';

  @override
  String get court => 'Quadra';

  @override
  String get pastTimeNotAllowed => 'Não dá para escolher um horário no passado';

  @override
  String matchRequestSentTo(String name) {
    return 'Pedido enviado para $name!';
  }

  @override
  String requestFailed(String reason) {
    return 'Não foi possível enviar o pedido: $reason';
  }

  @override
  String get requestSent => 'Pedido enviado ✓';

  @override
  String get sendRequest => 'Enviar pedido 🎾';

  @override
  String get badgeFirstMatch => 'Primeira partida';

  @override
  String get badgeFirstMatchDesc => 'Você jogou sua primeira partida';

  @override
  String get badgeWinStreak => 'Sequência de vitórias';

  @override
  String get badgeWinStreakDesc => '3 vitórias seguidas';

  @override
  String get badgeFiveStar => 'Jogador 5 estrelas';

  @override
  String get badgeFiveStarDesc => 'Nota média 4,8+';

  @override
  String get badgeSocialButterfly => 'Sociável';

  @override
  String get badgeSocialButterflyDesc => 'Conectou com 10 jogadores';

  @override
  String get badgeRegularPlayer => 'Jogador assíduo';

  @override
  String get badgeRegularPlayerDesc => '10+ partidas jogadas';

  @override
  String get badgeChampion => 'Campeão';

  @override
  String get badgeChampionDesc => '25+ vitórias';

  @override
  String get badgeQuickReply => 'Resposta rápida';

  @override
  String get badgeQuickReplyDesc => 'Respondeu em menos de 1 hora';

  @override
  String get badgeExplorer => 'Explorador';

  @override
  String get badgeExplorerDesc => 'Jogou em 5 quadras diferentes';

  @override
  String get badgeCommunicator => 'Comunicativo';

  @override
  String get badgeCommunicatorDesc => 'Enviou 50 mensagens';

  @override
  String get badgeSharpshooter => 'Mira certeira';

  @override
  String get badgeSharpshooterDesc => '80%+ de vitórias';

  @override
  String get badgeSharer => 'Compartilhador';

  @override
  String get badgeSharerDesc => 'Compartilhou 5 resultados';

  @override
  String get badgeElite => 'Elite';

  @override
  String get badgeEliteDesc => 'Chegou ao nível Avançado';

  @override
  String get badgeTournamentPro => 'Torneios';

  @override
  String get badgeTournamentProDesc => 'Participe de um torneio';

  @override
  String get badgeLegend => 'Lenda';

  @override
  String get badgeLegendDesc => '100 partidas jogadas';

  @override
  String get badgeGrandSlam => 'Grand Slam';

  @override
  String get badgeGrandSlamDesc => 'Vença em 4 quadras diferentes';

  @override
  String get badgeDoublesKing => 'Rei das duplas';

  @override
  String get badgeDoublesKingDesc => 'Venceu 10 partidas de duplas';

  @override
  String get badgeAllRounder => 'Completão';

  @override
  String get badgeAllRounderDesc => 'Jogou os 4 esportes';

  @override
  String get badgeRocket => 'Foguete';

  @override
  String get badgeRocketDesc => 'Subiu 200+ de nível';

  @override
  String achievementsEarnedOf(int earned, int total) {
    return '$earned de $total';
  }

  @override
  String get achievementsEarnedLabel => 'Conquistas obtidas';

  @override
  String get achievementsEarnedHeader => 'OBTIDAS';

  @override
  String get achievementsLockedHeader => 'BLOQUEADAS';

  @override
  String get prefMatchRequests => 'Pedidos de partida';

  @override
  String get prefMatchRequestsSub => 'Quando alguém quer jogar com você';

  @override
  String get prefMatchConfirmations => 'Confirmações de partida';

  @override
  String get prefMatchConfirmationsSub => 'Quando um pedido é aceito';

  @override
  String get prefMatchReminders => 'Lembretes de partida';

  @override
  String get prefMatchRemindersSub => 'Aviso antes de uma partida marcada';

  @override
  String get prefMatchCancellations => 'Avisos de cancelamento';

  @override
  String get prefMatchCancellationsSub => 'Quando uma partida é cancelada';

  @override
  String get prefMessages => 'Mensagens';

  @override
  String get prefMessagesSub => 'Novas mensagens de outros jogadores';

  @override
  String get prefNewReviews => 'Novas avaliações';

  @override
  String get prefNewReviewsSub => 'Quando alguém avalia você';

  @override
  String get prefResultConfirmed => 'Resultado confirmado';

  @override
  String get prefResultConfirmedSub =>
      'Quando seu adversário confirma o resultado';

  @override
  String get prefNearbyPlayers => 'Jogadores perto';

  @override
  String get prefNearbyPlayersSub =>
      'Quando novos jogadores entram na sua região';

  @override
  String get prefMarketing => 'Novidades e dicas';

  @override
  String get prefMarketingSub => 'Novos recursos e dicas de jogo';

  @override
  String get prefSaved => 'Salvo ✓';

  @override
  String get prefSectionMatches => 'PARTIDAS';

  @override
  String get prefSectionSocial => 'SOCIAL';

  @override
  String get prefSectionUpdates => 'NOVIDADES';

  @override
  String get skillAnyLevel => 'Qualquer nível';

  @override
  String get lobbyCreated =>
      'Partida aberta criada! Os jogadores já podem entrar.';

  @override
  String lobbyCreateFailed(String reason) {
    return 'Não foi possível criar a partida: $reason';
  }

  @override
  String get openLobbyTitle => 'Partida aberta';

  @override
  String get openLobbyPlayersNeeded =>
      'QUANTOS JOGADORES VOCÊ PROCURA? (SEM CONTAR VOCÊ)';

  @override
  String lobbyPlayersWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Procuram-se $count jogadores',
      one: 'Procura-se 1 jogador',
    );
    return '$_temp0';
  }

  @override
  String get openLobbyHeadline => 'Crie um horário aberto';

  @override
  String get openLobbySubtitle =>
      'Outros jogadores podem pedir para entrar na sua sessão';

  @override
  String get openLobbySport => 'ESPORTE';

  @override
  String get openLobbyInvitedLevel => 'NÍVEL CONVIDADO';

  @override
  String get openLobbyDateTime => 'DATA E HORA';

  @override
  String get pickDate => 'Escolha uma data';

  @override
  String get pickTime => 'Escolha um horário';

  @override
  String get openLobbyCourt => 'QUADRA';

  @override
  String get openLobbyNotes => 'NOTAS (OPCIONAL)';

  @override
  String get openLobbyNotesHint =>
      'ex.: \"Traga suas bolas, jogo tranquilo, iniciantes são bem-vindos\"';

  @override
  String get openLobbyPublic => 'Partida pública';

  @override
  String get openLobbyPublicSub => 'Qualquer pessoa pode pedir para entrar';

  @override
  String get openLobbyCreateButton => 'Abrir partida 🎾';

  @override
  String get onboardingGotIt => 'Entendi!';

  @override
  String get onboardingFind1 =>
      'Encontre jogadores do seu nível e envie pedidos de partida.';

  @override
  String get onboardingFind2 => 'Ordene por NTRP, vitórias e disponibilidade.';

  @override
  String get onboardingFind3 => 'Filtre, explore e vá para a quadra.';

  @override
  String get onboardingOpenMatches1 =>
      'Veja partidas que procuram jogadores e peça para entrar com um toque.';

  @override
  String get onboardingOpenMatches2 =>
      'Abra sua própria partida e deixe outros jogadores pedirem para entrar.';

  @override
  String get onboardingMessages1 =>
      'Converse com seu adversário antes e depois da partida.';

  @override
  String get onboardingMessages2 =>
      'Acompanhe todas as conversas em um só lugar.';

  @override
  String get onboardingMessages3 =>
      'Compartilhe quadra e horário com facilidade.';

  @override
  String get onboardingNotifications1 =>
      'Aceite ou recuse os pedidos de partida recebidos.';

  @override
  String get onboardingNotifications2 => 'Veja aqui placares e lembretes.';

  @override
  String get onboardingNotifications3 =>
      'Fique sabendo na hora do que é importante.';

  @override
  String get onboardingProfile1 =>
      'Veja seu nível NTRP, estatísticas e conquistas.';

  @override
  String get onboardingProfile2 =>
      'Acompanhe aqui seu histórico e sua agenda de partidas.';

  @override
  String get onboardingProfile3 =>
      'Edite as notificações e as configurações da conta.';

  @override
  String get reviewCommentEmre =>
      'Ótimas trocas de bola, muito esportivo — já quero a revanche!';

  @override
  String get reviewCommentSelin =>
      'Jogadora excelente, sempre pontual e muito justa. Super recomendo.';

  @override
  String get reviewCommentZeynep =>
      'Boa partida, bem disputada. Muito competitiva, mas sempre simpática.';

  @override
  String get reviewCommentBerk =>
      'Gostei muito da partida. Ainda deu ótimas dicas!';

  @override
  String get reviewTagPunctual => 'Pontual';

  @override
  String get reviewTagSporty => 'Esportivo';

  @override
  String get reviewTagGoodComm => 'Boa comunicação';

  @override
  String get reviewTagFairPlay => 'Fair play';

  @override
  String get reviewTagCompetitive => 'Competitivo';

  @override
  String get reviewTagFriendly => 'Simpático';

  @override
  String get reviewTagHelpful => 'Prestativo';

  @override
  String get reputationMine => 'Minha reputação';

  @override
  String reputationOf(String name) {
    return 'Reputação de $name';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avaliações',
      one: '1 avaliação',
    );
    return '$_temp0';
  }

  @override
  String get resultWon => 'Vitória';

  @override
  String get resultLost => 'Derrota';

  @override
  String ratingPoints(String delta) {
    return '$delta pts';
  }

  @override
  String get gamesTitle => 'Partidas';

  @override
  String get tabUpcoming => 'Próximas';

  @override
  String get tabPast => 'Passadas';

  @override
  String get newMatch => 'Nova partida';

  @override
  String get emptyUpcomingHint => 'Marque uma partida para começar';

  @override
  String get message => 'Mensagem';

  @override
  String get notifFilterAll => 'Todas';

  @override
  String get notifFilterMatches => 'Partidas';

  @override
  String get notifFilterOther => 'Outras';

  @override
  String actionFailed(String reason) {
    return 'A ação falhou: $reason';
  }

  @override
  String get groupToday => 'Hoje';

  @override
  String get groupYesterday => 'Ontem';

  @override
  String get groupThisWeek => 'Esta semana';

  @override
  String get markAllRead => 'Marcar tudo como lido';

  @override
  String get noNotifications => 'Sem notificações';

  @override
  String get decline => 'Recusar';

  @override
  String get accept => 'Aceitar';

  @override
  String get dispute => 'Contestar';

  @override
  String get confirm => 'Confirmar';

  @override
  String minutesAgo(int minutes) {
    return 'há $minutes min';
  }

  @override
  String hoursAgo(int hours) {
    return 'há $hours h';
  }

  @override
  String get inboxFilterUnread => 'Não lidas';

  @override
  String get inboxFilterMatchPartners => 'Adversários';

  @override
  String get editConversationsSoon => 'Edição de conversas em breve';

  @override
  String get searchNameOrMessage => 'Buscar por nome ou mensagem…';

  @override
  String get noResults => 'Nenhum resultado';

  @override
  String get noMessagesYet => 'Ainda sem mensagens';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get messageSendFailed =>
      'Não foi possível enviar a mensagem. Toque nela para tentar de novo.';

  @override
  String get online => 'Online';

  @override
  String messageHint(String name) {
    return 'Mensagem para $name…';
  }

  @override
  String get back => 'Voltar';

  @override
  String matchPercentTag(int percent) {
    return '🎾 $percent% compatível';
  }

  @override
  String get profileWins => 'Vitórias';

  @override
  String get profileLosses => 'Derrotas';

  @override
  String get profilePlayed => 'Jogos';

  @override
  String get profileWinPct => '% vit.';

  @override
  String get seeAllReviews => '4,9 · Ver todas as avaliações';

  @override
  String get sectionAvailability => 'DISPONIBILIDADE';

  @override
  String get sectionPreferredCourts => 'QUADRAS PREFERIDAS';

  @override
  String get playerSavedSoon => 'Jogador salvo — em breve';

  @override
  String get slotFullDay => 'Dia todo';

  @override
  String get slotMorning => 'AM';

  @override
  String get slotAfternoon => 'PM';

  @override
  String get nearbyPlayersTitle => 'Jogadores perto';

  @override
  String get mapMeMarker => 'Eu';

  @override
  String get viewProfile => 'Ver perfil';

  @override
  String logResultFailed(String reason) {
    return 'Não foi possível salvar o resultado: $reason';
  }

  @override
  String get logOpponentLabel => 'ADVERSÁRIO';

  @override
  String get logGuestPlayer => 'Jogador sem cadastro';

  @override
  String get logGuestPhoneHint => 'Telefone (obrigatório)';

  @override
  String get logGuestNameHint => 'Nome (opcional)';

  @override
  String get logYou => 'Você';

  @override
  String get logOpponentShort => 'Adversário';

  @override
  String logSetN(int n) {
    return 'SET $n';
  }

  @override
  String get logAddSet3 => 'Adicionar 3º set';

  @override
  String get logWinnerLabel => 'VENCEDOR';

  @override
  String get logIWon => 'Eu venci 🏆';

  @override
  String get logOpponentWon => 'Adversário venceu';

  @override
  String get logYouWonMatch => 'Você venceu esta partida!';

  @override
  String logNameWon(String name) {
    return '$name venceu';
  }

  @override
  String get change => 'Alterar';

  @override
  String get logSaveResult => 'Salvar resultado';

  @override
  String get courtUnspecified => 'Não informada';

  @override
  String get scheduleTitle => 'Agenda';

  @override
  String get noMatchToday => 'Sem partidas hoje';

  @override
  String get noMatchTodayHint =>
      'Encontre um novo adversário ou planeje uma sessão';

  @override
  String get findNewMatch => 'Buscar partida';

  @override
  String get playersNearYou => '4 jogadores disponíveis perto de você';

  @override
  String get singlesMatchTitle => 'Partida de simples';

  @override
  String get doublesMatchTitle => 'Partida de duplas';

  @override
  String matchRequestSentToName(String name) {
    return 'Pedido enviado para $name!';
  }

  @override
  String get doublesInviteSent => 'Convite de duplas enviado!';

  @override
  String get pickOpponentLabel => 'ESCOLHA O ADVERSÁRIO';

  @override
  String get partnerLabel => 'SEU PARCEIRO';

  @override
  String get sendMatchRequestButton => 'Enviar pedido 🎾';

  @override
  String get sendInviteButton => 'Enviar convite 🎾';

  @override
  String get shareText => 'Meu resultado — Korta gel! 🎾 kortagel.com';

  @override
  String get shareFailed => 'Não foi possível compartilhar. Tente novamente.';

  @override
  String get matchResultTitle => 'Resultado da partida';

  @override
  String get sharing => 'Compartilhando…';

  @override
  String get shareResult => 'Compartilhar resultado 🎾';

  @override
  String get done => 'Pronto';

  @override
  String get victory => 'Vitória 🏆';

  @override
  String get defeat => 'Derrota';

  @override
  String get errorOwnLobby => 'Esta é a sua própria partida';

  @override
  String get errorAlreadyRequested => 'Você já pediu para entrar nesta partida';

  @override
  String get lobbyYours => 'Sua partida';

  @override
  String get lobbyRequested => 'Pedido enviado';

  @override
  String get errorLobbyQueueFull =>
      'Esta partida atingiu o limite de pedidos em espera. Tente de novo quando o organizador responder alguns.';

  @override
  String get errorLobbyFull => 'A lista desta partida está completa.';

  @override
  String get errorLobbyClosed => 'Esta partida não aceita mais pedidos.';

  @override
  String get lobbyQueueFull => 'Cheia por ora';

  @override
  String get lobbyQueueFullHint =>
      'Abre uma vaga quando o organizador responder';

  @override
  String get lobbyRosterFull => 'Completa';

  @override
  String get lobbyManage => 'Gerenciar';

  @override
  String lobbyCounts(int accepted, int capacity, int pending) {
    return '$accepted/$capacity aceitos · $pending em espera';
  }

  @override
  String get lobbyManageTitle => 'Gerenciar partida';

  @override
  String get lobbyPendingSection => 'Pedidos em espera';

  @override
  String get lobbyAcceptedSection => 'Aceitos';

  @override
  String get lobbyNoParticipants => 'Ainda sem pedidos.';

  @override
  String get lobbyAccept => 'Aceitar';

  @override
  String get lobbyDecline => 'Recusar';

  @override
  String get lobbyMessage => 'Mensagem';

  @override
  String get lobbyRemove => 'Remover';

  @override
  String get lobbyRemoveTitle => 'Remover jogador?';

  @override
  String lobbyRemoveBody(String name) {
    return '$name será removido da partida, a participação será cancelada e a pessoa será avisada.';
  }

  @override
  String get lobbyClose => 'Fechar partida';

  @override
  String get lobbyCloseTitle => 'Fechar esta partida?';

  @override
  String get lobbyCloseBody =>
      'Sem novos pedidos, e os pedidos em espera serão recusados. As partidas já aceitas continuam.';

  @override
  String get lobbyClosedDone => 'Partida fechada.';

  @override
  String get lobbyRemovedDone => 'Jogador removido da partida.';

  @override
  String get lobbyAcceptedDone => 'Pedido aceito.';

  @override
  String get lobbyDeclinedDone => 'Pedido recusado.';

  @override
  String get lobbyJoined => 'Você entrou';

  @override
  String get lobbyMatched => 'Pareado';

  @override
  String lobbyIncomingRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pedidos',
      one: '1 pedido',
    );
    return '$_temp0';
  }

  @override
  String get lobbyShare => 'Convidar';

  @override
  String get lobbyShareInvite => 'Compartilhar link de convite';

  @override
  String lobbyShareText(String sport, String when, String court, String link) {
    return 'Bora de $sport? 🎾 $when · $court\nEntre na partida do Korta gel!: $link';
  }

  @override
  String get lobbyLinkCopied => 'Link copiado — cole no WhatsApp.';

  @override
  String get lobbyLinkTitle => 'Convite para partida';

  @override
  String lobbyLinkOrganiser(String name) {
    return 'Organizador: $name';
  }

  @override
  String get lobbyLinkUnavailable => 'Esta partida não está mais aberta';

  @override
  String get lobbyLinkUnavailableHint =>
      'Ela pode ter sido fechada ou removida. Dê uma olhada nas outras partidas abertas.';

  @override
  String get lobbyLinkBrowse => 'Ver partidas abertas';

  @override
  String get lobbyLinkLoadFailed =>
      'Não foi possível carregar a partida. Verifique sua conexão e tente novamente.';

  @override
  String get lobbyLinkRetry => 'Tentar de novo';

  @override
  String get lobbyLinkSignUpToJoin => 'Cadastre-se para entrar';

  @override
  String get lobbyLinkSignedOutHint =>
      'Crie uma conta grátis para entrar — leva um minuto.';

  @override
  String get requestIncomingLabel => 'Pedido para você';

  @override
  String get requestSentLabel => 'Aguardando resposta';

  @override
  String matchDetailMessage(String name) {
    return 'Mensagem para $name';
  }

  @override
  String get matchDetailRespondHint => 'Aceite ou recuse na aba Avisos.';

  @override
  String get signupNameNeedsSurname => 'Informe nome e sobrenome';

  @override
  String get signupSaveFailed =>
      'Não foi possível salvar seu perfil, tente novamente';

  @override
  String get emptyPastHint => 'As partidas concluídas aparecerão aqui';

  @override
  String get installBannerTitle => 'Instale o app Korta gel!';

  @override
  String get installBannerBody => 'Abra com um toque, como um app.';

  @override
  String get installBannerAction => 'Adicionar';

  @override
  String get installBannerDismiss => 'Fechar';

  @override
  String get installIosTitle => 'Adicionar à Tela de Início';

  @override
  String get installIosStep1 => 'Toque no ícone de Compartilhar do navegador.';

  @override
  String get installIosStep2 =>
      'Escolha “Adicionar à Tela de Início” na lista.';

  @override
  String get installIosStep3 =>
      'Toque em “Adicionar” no canto superior direito.';

  @override
  String get installIosDone => 'Entendi';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteAccountTitle => 'Excluir sua conta?';

  @override
  String get deleteAccountBody =>
      'Seu perfil, partidas, mensagens e notificações serão excluídos permanentemente. Suas partidas pendentes e as partidas abertas que você criou serão canceladas e os outros jogadores serão avisados. Isso não pode ser desfeito.';

  @override
  String get deleteAccountWord => 'EXCLUIR';

  @override
  String deleteAccountTypeHint(String word) {
    return 'Digite $word para confirmar';
  }

  @override
  String get deleteAccountConfirm => 'Excluir minha conta permanentemente';

  @override
  String get errorDeleteAccount =>
      'Não foi possível excluir a conta. Tente novamente; se continuar falhando, escreva para support@kortagel.com.';

  @override
  String get clarityConsentTitle => 'Quer ajudar a melhorar o app?';

  @override
  String get clarityConsentBody =>
      'Se você permitir, o Microsoft Clarity registra como você toca e rola no app (gravações de tela, sem som) para identificarmos telas confusas. Campos de mensagens, e-mail e telefone ficam ocultos, e as gravações não são vinculadas à sua conta. Os dados são processados em servidores da Microsoft fora da Turquia. Você pode mudar isso quando quiser em Perfil → Privacidade e segurança.';

  @override
  String get clarityConsentAllow => 'Permitir';

  @override
  String get clarityConsentDecline => 'Agora não';

  @override
  String get clarityToggleTitle => 'Ajude a melhorar o app';

  @override
  String get clarityToggleSub =>
      'Compartilhe gravações de tela com o Microsoft Clarity';

  @override
  String get privacyPolicyLink => 'Ler a política de privacidade';

  @override
  String get courtTypeLabel => 'TIPO DE QUADRA';

  @override
  String get courtTypeOutdoor => 'Descoberta';

  @override
  String get courtTypeIndoor => 'Coberta';

  @override
  String get courtTypeAny => 'Tanto faz';

  @override
  String get courtOutdoorDisplay => 'Quadra descoberta';

  @override
  String get courtIndoorDisplay => 'Quadra coberta';

  @override
  String get pickCourtHint => 'Escolha uma quadra';

  @override
  String termsConsentLabel(String terms, String privacyPolicy) {
    return 'Li e aceito os $terms e a $privacyPolicy.';
  }

  @override
  String get termsConsentTermsLink => 'Termos de Uso';

  @override
  String get termsConsentPrivacyLink => 'Política de Privacidade';

  @override
  String get termsGateTitle => 'Termos de Uso';

  @override
  String get termsGateBody => 'Aceite os Termos de Uso para continuar.';

  @override
  String get termsGateContinue => 'Continuar';

  @override
  String get termsOfUseLink => 'Ler os termos de uso';

  @override
  String get errorBlocked => 'Este jogador não está disponível.';

  @override
  String get blockUser => 'Bloquear';

  @override
  String get unblockUser => 'Desbloquear';

  @override
  String blockConfirmTitle(String name) {
    return 'Bloquear $name?';
  }

  @override
  String get blockConfirmBody =>
      'Vocês não poderão trocar mensagens nem pedidos de partida e vão sumir das listas um do outro. A pessoa não será avisada.';

  @override
  String blockedToast(String name) {
    return '$name bloqueado';
  }

  @override
  String unblockedToast(String name) {
    return '$name desbloqueado';
  }

  @override
  String blockedChatBar(String name) {
    return 'Você bloqueou $name';
  }

  @override
  String get blockedUsersTitle => 'Usuários bloqueados';

  @override
  String get blockedUsersSub =>
      'Quem você bloqueou não pode enviar mensagens nem pedidos para você';

  @override
  String get blockedUsersEmpty => 'Você não bloqueou ninguém.';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get reportUser => 'Denunciar';

  @override
  String get reportMessage => 'Denunciar mensagem';

  @override
  String reportSheetTitle(String name) {
    return 'Denunciar $name';
  }

  @override
  String get reportSheetSub =>
      'Analisamos as denúncias em até 24 horas. A pessoa não saberá quem a denunciou.';

  @override
  String get reportReasonHarassment => 'Assédio ou bullying';

  @override
  String get reportReasonHate => 'Discurso de ódio';

  @override
  String get reportReasonSexual => 'Conteúdo sexual';

  @override
  String get reportReasonSpam => 'Spam ou golpe';

  @override
  String get reportReasonFakeProfile => 'Perfil falso';

  @override
  String get reportReasonOther => 'Outro motivo';

  @override
  String get reportDetailsHint => 'Adicionar detalhes (opcional)';

  @override
  String get reportSend => 'Enviar denúncia';

  @override
  String get reportSentToast => 'Obrigado, vamos analisar.';

  @override
  String reportAlsoBlockTitle(String name) {
    return 'Bloquear $name também?';
  }
}
