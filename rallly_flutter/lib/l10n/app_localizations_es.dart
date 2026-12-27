// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Korta gel!';

  @override
  String get sportTennis => 'Tenis';

  @override
  String get sportTennisSub => 'Individuales y dobles';

  @override
  String get sportPadel => 'Pádel';

  @override
  String get sportPadelSub => 'Deporte de raqueta';

  @override
  String get sportBadminton => 'Bádminton';

  @override
  String get sportBadmintonSub => 'Interior y exterior';

  @override
  String get sportSquash => 'Squash';

  @override
  String get sportSquashSub => 'Deporte de pista';

  @override
  String get skillBeginner => 'Principiante';

  @override
  String get skillBeginnerSub => 'Menos de 1 año: aprendiendo lo básico';

  @override
  String get skillIntermediate => 'Intermedio';

  @override
  String get skillIntermediateSub => '1–4 años: mantienes buenos peloteos';

  @override
  String get skillAdvanced => 'Avanzado';

  @override
  String get skillAdvancedSub => 'Competitivo: juego sólido en todo';

  @override
  String get skillExpert => 'Experto';

  @override
  String get skillExpertSub => 'Nivel torneo: juego de élite';

  @override
  String get dayMon => 'Lun';

  @override
  String get dayTue => 'Mar';

  @override
  String get dayWed => 'Mié';

  @override
  String get dayThu => 'Jue';

  @override
  String get dayFri => 'Vie';

  @override
  String get daySat => 'Sáb';

  @override
  String get daySun => 'Dom';

  @override
  String get timeMorning => 'Mañana';

  @override
  String get timeAfternoon => 'Tarde';

  @override
  String get timeEvening => 'Noche';

  @override
  String get courtThemeClub => 'Club';

  @override
  String get courtThemeClay => 'Arcilla';

  @override
  String get courtThemeHard => 'Pista dura';

  @override
  String get courtThemeGrass => 'Césped';

  @override
  String get navFindOpponent => 'Rivales';

  @override
  String get navOpenMatches => 'Partidos';

  @override
  String get openMatchesTitle => 'Partidos abiertos';

  @override
  String get openMatchesMine => 'MIS PARTIDOS ABIERTOS';

  @override
  String get openMatchesOthers => 'OTROS PARTIDOS ABIERTOS';

  @override
  String get openMatchesSport => 'Deporte';

  @override
  String get openMatchesDate => 'Fecha';

  @override
  String get openMatchesNext7Days => 'Próximos 7 días';

  @override
  String get openMatchesSortSoonest => 'Más próximos';

  @override
  String get openMatchesSortMostSpots => 'Más plazas libres';

  @override
  String get openMatchesNoFilterMatch =>
      'Ningún partido abierto coincide con estos filtros.';

  @override
  String get openMatchesNoOthers =>
      'Ahora mismo no hay partidos abiertos de otros jugadores.';

  @override
  String get openMatchesPlayersFilter => 'Jugadores buscados';

  @override
  String get courtFieldLabel => 'Nombre de la pista';

  @override
  String get courtFieldHint => 'Escribe el nombre de la pista';

  @override
  String courtDidYouMean(String name) {
    return '¿Quisiste decir $name?';
  }

  @override
  String get openMatchesCityFilter => 'Ciudad';

  @override
  String openMatchesMyCity(String city) {
    return 'Mi ciudad ($city)';
  }

  @override
  String get openMatchesAllCities => 'Ver todas las ciudades';

  @override
  String openMatchesNoneInCity(String city) {
    return 'No hay partidos abiertos en $city.';
  }

  @override
  String get navMessages => 'Mensajes';

  @override
  String get navNotifications => 'Avisos';

  @override
  String get navProfile => 'Perfil';

  @override
  String get createMatchFab => 'Crear partido';

  @override
  String get matchBadgeLabel => 'PARTIDO';

  @override
  String get requestShort => 'Pedir';

  @override
  String get profileCompleteTitle => 'Completa tu perfil';

  @override
  String profilePercentDone(int percent) {
    return '$percent% completado';
  }

  @override
  String profileMissing(String items) {
    return 'Falta: $items';
  }

  @override
  String get missingBio => 'biografía';

  @override
  String get missingAvailability => 'disponibilidad';

  @override
  String get missingSport => 'deporte';

  @override
  String get missingLevel => 'nivel';

  @override
  String get profileSetSchedule => 'Define tu horario semanal';

  @override
  String get profileTitle => 'Mi perfil';

  @override
  String get courtThemeTitle => 'Tema de pista';

  @override
  String get courtThemeSubtitle => 'Elige el tema de color de la app';

  @override
  String get courtThemeClubSub => 'Azul marino y dorado';

  @override
  String get courtThemeClaySub => 'Estilo Roland-Garros';

  @override
  String get courtThemeHardSub => 'Estilo US Open';

  @override
  String get courtThemeGrassSub => 'Estilo Wimbledon';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSubtitle => 'Elige el idioma de la app';

  @override
  String get languageName => 'Español';

  @override
  String get photoUploadSoon => 'La subida de fotos llegará pronto';

  @override
  String profileNtrpLine(String rating, String level) {
    return '🎾  NTRP $rating — $level';
  }

  @override
  String get profileNtrpUnknown => '🎾  NTRP —';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get statWins => 'VICTORIAS';

  @override
  String get statLosses => 'DERROTAS';

  @override
  String get statPlayed => 'JUGADOS';

  @override
  String get statRating => 'NIVEL';

  @override
  String get uploadScore => 'Subir resultado';

  @override
  String get scoreRequests => 'Solicitudes de resultado';

  @override
  String get myMatchesHeader => 'MIS PARTIDOS';

  @override
  String tabUpcomingCount(int count) {
    return 'Próximos ($count)';
  }

  @override
  String tabPastCount(int count) {
    return 'Pasados ($count)';
  }

  @override
  String tabPendingCount(int count) {
    return 'Pendientes ($count)';
  }

  @override
  String get emptyUpcoming => 'No hay partidos próximos';

  @override
  String get emptyPast => 'No hay partidos pasados';

  @override
  String get emptyPending => 'No hay solicitudes pendientes';

  @override
  String get sectionMyGame => 'MI JUEGO';

  @override
  String get reputation => 'Reputación';

  @override
  String get reputationSub => 'Valoración 4,9 · 4 reseñas';

  @override
  String get achievements => 'Logros';

  @override
  String get achievementsSub => '12 de 18 conseguidos';

  @override
  String get myResults => 'Mis resultados';

  @override
  String get myResultsSub => 'Historial y marcadores';

  @override
  String get logResult => 'Registrar resultado';

  @override
  String get logResultSub => 'Anota tu último partido';

  @override
  String get sectionAccount => 'CUENTA';

  @override
  String get editProfileSub => 'Actualiza nombre, ubicación, bio y nivel';

  @override
  String get gamePreferences => 'Preferencias de juego';

  @override
  String get gamePreferencesSub => 'Nivel, tipo de pista, formato';

  @override
  String get gamePreferencesSoon => 'Las preferencias de juego llegarán pronto';

  @override
  String get availability => 'Disponibilidad';

  @override
  String get sectionApp => 'APP';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get notificationsSub => 'Solicitudes de partido, recordatorios';

  @override
  String get courtThemeOptions => 'Club / Arcilla / Pista dura / Césped';

  @override
  String get privacySecurity => 'Privacidad y seguridad';

  @override
  String get privacySecuritySub =>
      'Grabación de sesión, política de privacidad';

  @override
  String get sectionAbout => 'ACERCA DE';

  @override
  String get termsPrivacy => 'Términos y privacidad';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get profileLoadingRetry => 'Cargando el perfil, inténtalo de nuevo';

  @override
  String get profileUpdated => 'Perfil actualizado';

  @override
  String vsOpponent(String name) {
    return 'vs $name';
  }

  @override
  String get statusUpcomingUpper => 'PRÓXIMO';

  @override
  String get statusCompletedUpper => 'JUGADO';

  @override
  String get statusPendingUpper => 'PENDIENTE';

  @override
  String get statusCancelledUpper => 'CANCELADO';

  @override
  String get statusConfirmed => 'Confirmado';

  @override
  String get statusCompleted => 'Finalizado';

  @override
  String get statusPending => 'Pendiente';

  @override
  String get statusCancelled => 'Cancelado';

  @override
  String get formatDoubles => 'Dobles';

  @override
  String get formatSingles => 'Individual';

  @override
  String get requestMatch => 'Pedir partido';

  @override
  String get sort => 'Ordenar';

  @override
  String get filter => 'Filtrar';

  @override
  String get upcomingMatchesHeader => 'PRÓXIMOS PARTIDOS';

  @override
  String get seeAll => 'Ver todo';

  @override
  String nearbyPlayersHeader(int count) {
    return '$count JUGADORES CERCA';
  }

  @override
  String get map => 'Mapa';

  @override
  String get openLobbiesEmpty =>
      'No hay partidos abiertos ahora. Crea uno y deja que otros se unan.';

  @override
  String get nearbyPlayersEyebrow => 'JUGADORES CERCA';

  @override
  String playersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jugadores te están esperando',
      one: '1 jugador te está esperando',
    );
    return '$_temp0';
  }

  @override
  String get searchNameOrLocation => 'Busca por nombre o ubicación…';

  @override
  String winRatePercent(int percent) {
    return '$percent% de victorias';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partidos',
      one: '1 partido',
    );
    return '$_temp0';
  }

  @override
  String get skillShortBeginner => 'Pri.';

  @override
  String get skillShortIntermediate => 'Int.';

  @override
  String get skillShortAdvanced => 'Ava.';

  @override
  String get skillShortExpert => 'Exp.';

  @override
  String get tennisBadge => '🎾 TENIS';

  @override
  String get sortDistance => 'Distancia';

  @override
  String get sortWins => 'Victorias';

  @override
  String get sortSheetSubtitle => 'Cómo ordenar a los jugadores';

  @override
  String get apply => 'Aplicar';

  @override
  String get filterTitle => 'Filtrar';

  @override
  String get clear => 'Borrar';

  @override
  String get level => 'Nivel';

  @override
  String get distance => 'Distancia';

  @override
  String get all => 'Todos';

  @override
  String get join => 'Unirme';

  @override
  String lobbyJoinSent(String sport) {
    return '¡Solicitud enviada al partido de $sport!';
  }

  @override
  String get authErrorRateLimit =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get authErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get authErrorNoAccount =>
      'No hay ninguna cuenta con este correo. Vuelve atrás y elige \"Empezar\" para registrarte.';

  @override
  String get authErrorInvalidEmail => 'Introduce un correo electrónico válido.';

  @override
  String get authErrorCodeInvalidOrExpired =>
      'El código no es válido o ha caducado. Solicita uno nuevo.';

  @override
  String get authErrorInvalidCode => 'Código no válido. Inténtalo de nuevo.';

  @override
  String get authErrorResendFailed =>
      'No se pudo enviar el código. Inténtalo de nuevo.';

  @override
  String get authCreateAccount => 'Crear cuenta';

  @override
  String get authWelcomeBack => 'Te damos la bienvenida';

  @override
  String get authEmailPromptSignUp =>
      'Introduce tu correo y te enviaremos un código de un solo uso';

  @override
  String get authEmailPromptSignIn =>
      'Te enviaremos un código de acceso a tu correo';

  @override
  String get authEmailLabel => 'CORREO ELECTRÓNICO';

  @override
  String get authEmailHint => 'tu@ejemplo.com';

  @override
  String get authSendCode => 'Enviar código';

  @override
  String get authHaveAccount => '¿Ya tienes cuenta? ';

  @override
  String get authNoAccount => '¿No tienes cuenta? ';

  @override
  String get authSignIn => 'Inicia sesión';

  @override
  String get authSignUp => 'Regístrate';

  @override
  String get authCheckEmail => 'Revisa tu correo';

  @override
  String get authCodeSentTo => 'Enviamos un código de 6 dígitos a tu correo:\n';

  @override
  String get authVerify => 'Verificar';

  @override
  String get authResendCode => 'Reenviar código';

  @override
  String authResendIn(int seconds) {
    return 'Reenviar en ${seconds}s';
  }

  @override
  String get landingHeadline => 'Encuentra a tu rival.';

  @override
  String get landingSubtitle => 'Juega con tenistas de tu nivel.';

  @override
  String get landingStatPlayers => 'Jugadores';

  @override
  String get landingStatMatchRate => 'Compatibilidad';

  @override
  String get landingStatRating => 'Valoración';

  @override
  String get landingGetStarted => 'Empezar';

  @override
  String get landingHaveAccount => 'Iniciar sesión';

  @override
  String landingConsent(String terms, String privacyPolicy) {
    return 'Al continuar, aceptas nuestros $terms y confirmas que has leído nuestra $privacyPolicy.';
  }

  @override
  String get landingPrivacyPolicyLink => 'Política de privacidad';

  @override
  String get landingTermsLink => 'Términos de uso';

  @override
  String get signupFinish => 'Terminar — ¡A jugar! 🎾';

  @override
  String get signupContinue => 'Continuar';

  @override
  String get signupStep1Title => 'Cuéntanos sobre ti';

  @override
  String get signupStep1Subtitle => 'Ayuda a otros jugadores a encontrarte';

  @override
  String get signupNameLabel => 'NOMBRE COMPLETO';

  @override
  String get signupNameHint => 'p. ej. Alex Morgan';

  @override
  String get signupLocationLabel => 'UBICACIÓN';

  @override
  String get locationProvince => 'Provincia';

  @override
  String get locationDistrict => 'Distrito';

  @override
  String get locationSelect => 'Elegir';

  @override
  String get locationSearchHint => 'Buscar…';

  @override
  String get locationNoResultsHint =>
      'Elige el distrito, no el barrio (p. ej. Kurtköy → Pendik)';

  @override
  String get locationCountry => 'País';

  @override
  String get locationCity => 'Ciudad';

  @override
  String get locationCityNoResultsHint =>
      '¿No aparece? Elige la ciudad grande más cercana';

  @override
  String get signupStep2Title => '¿Qué deportes practicas?';

  @override
  String get signupStep2Subtitle => 'Elige todos los que quieras';

  @override
  String get signupStep3Title => '¿Cuál es tu nivel?';

  @override
  String get signupStep3Subtitle =>
      'Sé sincero: así encontramos mejores partidos';

  @override
  String get signupStep4Title => '¿Cuándo sueles estar disponible?';

  @override
  String get signupStep4Subtitle => 'Elige tu disponibilidad habitual';

  @override
  String get signupDaysHeader => 'DÍAS';

  @override
  String get signupTimeOfDayHeader => 'MOMENTO DEL DÍA';

  @override
  String get profileSaveFailed =>
      'No se pudo guardar tu perfil. Inténtalo de nuevo.';

  @override
  String get editAboutLabel => 'SOBRE MÍ';

  @override
  String get editAboutHint => 'Tu estilo de juego, pistas favoritas…';

  @override
  String get editSportsLabel => 'DEPORTES';

  @override
  String get editLevelLabel => 'NIVEL';

  @override
  String get editDaysLabel => 'DÍAS DISPONIBLES';

  @override
  String get save => 'Guardar';

  @override
  String get createGameQuestion => '¿Qué quieres hacer?';

  @override
  String get createGameSubtitle => 'Elige una opción y empieza.';

  @override
  String get createGameStartMatch => 'Crear un partido';

  @override
  String get createGameStartMatchSub => 'Queda con un rival concreto.';

  @override
  String get createGamePublishOpen => 'Publicar partido abierto';

  @override
  String get createGamePublishOpenSub =>
      'Crea un hueco público y espera a un rival.';

  @override
  String get errorNotSignedIn => 'Debes iniciar sesión';

  @override
  String get errorRecipientNotRegistered =>
      'Este jugador no está registrado, así que no puedes escribirle';

  @override
  String get errorMatchUpdateDenied =>
      'No se pudo actualizar el partido (sin permiso)';

  @override
  String get errorUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get matchRequestTitle => 'Solicitud de partido';

  @override
  String get format => 'Formato';

  @override
  String get dateAndTime => 'Fecha y hora';

  @override
  String get court => 'Pista';

  @override
  String get pastTimeNotAllowed => 'No puedes elegir una hora pasada';

  @override
  String matchRequestSentTo(String name) {
    return '¡Solicitud enviada a $name!';
  }

  @override
  String requestFailed(String reason) {
    return 'No se pudo enviar la solicitud: $reason';
  }

  @override
  String get requestSent => 'Solicitud enviada ✓';

  @override
  String get sendRequest => 'Enviar solicitud 🎾';

  @override
  String get badgeFirstMatch => 'Primer partido';

  @override
  String get badgeFirstMatchDesc => 'Jugaste tu primer partido';

  @override
  String get badgeWinStreak => 'Racha ganadora';

  @override
  String get badgeWinStreakDesc => '3 victorias seguidas';

  @override
  String get badgeFiveStar => 'Jugador 5 estrellas';

  @override
  String get badgeFiveStarDesc => 'Valoración media de 4,8+';

  @override
  String get badgeSocialButterfly => 'Sociable';

  @override
  String get badgeSocialButterflyDesc => 'Conectaste con 10 jugadores';

  @override
  String get badgeRegularPlayer => 'Jugador habitual';

  @override
  String get badgeRegularPlayerDesc => '10+ partidos jugados';

  @override
  String get badgeChampion => 'Campeón';

  @override
  String get badgeChampionDesc => '25+ victorias';

  @override
  String get badgeQuickReply => 'Respuesta rápida';

  @override
  String get badgeQuickReplyDesc => 'Respondiste en menos de 1 hora';

  @override
  String get badgeExplorer => 'Explorador';

  @override
  String get badgeExplorerDesc => 'Jugaste en 5 pistas distintas';

  @override
  String get badgeCommunicator => 'Comunicador';

  @override
  String get badgeCommunicatorDesc => 'Enviaste 50 mensajes';

  @override
  String get badgeSharpshooter => 'Puntería';

  @override
  String get badgeSharpshooterDesc => '80%+ de victorias';

  @override
  String get badgeSharer => 'Compartidor';

  @override
  String get badgeSharerDesc => 'Compartiste 5 resultados';

  @override
  String get badgeElite => 'Élite';

  @override
  String get badgeEliteDesc => 'Alcanzaste el nivel Avanzado';

  @override
  String get badgeTournamentPro => 'Torneos';

  @override
  String get badgeTournamentProDesc => 'Apúntate a un torneo';

  @override
  String get badgeLegend => 'Leyenda';

  @override
  String get badgeLegendDesc => '100 partidos jugados';

  @override
  String get badgeGrandSlam => 'Grand Slam';

  @override
  String get badgeGrandSlamDesc => 'Gana en 4 pistas distintas';

  @override
  String get badgeDoublesKing => 'Rey del dobles';

  @override
  String get badgeDoublesKingDesc => 'Ganaste 10 partidos de dobles';

  @override
  String get badgeAllRounder => 'Polivalente';

  @override
  String get badgeAllRounderDesc => 'Jugaste los 4 deportes';

  @override
  String get badgeRocket => 'Cohete';

  @override
  String get badgeRocketDesc => 'Subiste 200+ de valoración';

  @override
  String achievementsEarnedOf(int earned, int total) {
    return '$earned de $total';
  }

  @override
  String get achievementsEarnedLabel => 'Logros conseguidos';

  @override
  String get achievementsEarnedHeader => 'CONSEGUIDOS';

  @override
  String get achievementsLockedHeader => 'BLOQUEADOS';

  @override
  String get prefMatchRequests => 'Solicitudes de partido';

  @override
  String get prefMatchRequestsSub => 'Cuando alguien quiere jugar contigo';

  @override
  String get prefMatchConfirmations => 'Confirmaciones de partido';

  @override
  String get prefMatchConfirmationsSub => 'Cuando se acepta una solicitud';

  @override
  String get prefMatchReminders => 'Recordatorios de partido';

  @override
  String get prefMatchRemindersSub => 'Aviso antes de un partido programado';

  @override
  String get prefMatchCancellations => 'Avisos de cancelación';

  @override
  String get prefMatchCancellationsSub => 'Cuando se cancela un partido';

  @override
  String get prefMessages => 'Mensajes';

  @override
  String get prefMessagesSub => 'Mensajes nuevos de otros jugadores';

  @override
  String get prefNewReviews => 'Reseñas nuevas';

  @override
  String get prefNewReviewsSub => 'Cuando alguien te valora';

  @override
  String get prefResultConfirmed => 'Resultado confirmado';

  @override
  String get prefResultConfirmedSub => 'Cuando tu rival confirma el resultado';

  @override
  String get prefNearbyPlayers => 'Jugadores cerca';

  @override
  String get prefNearbyPlayersSub =>
      'Cuando se unen jugadores nuevos a tu zona';

  @override
  String get prefMarketing => 'Novedades y consejos';

  @override
  String get prefMarketingSub => 'Funciones nuevas y consejos de juego';

  @override
  String get prefSaved => 'Guardado ✓';

  @override
  String get prefSectionMatches => 'PARTIDOS';

  @override
  String get prefSectionSocial => 'SOCIAL';

  @override
  String get prefSectionUpdates => 'NOVEDADES';

  @override
  String get skillAnyLevel => 'Cualquier nivel';

  @override
  String get lobbyCreated =>
      '¡Partido abierto creado! Ya pueden unirse jugadores.';

  @override
  String lobbyCreateFailed(String reason) {
    return 'No se pudo crear el partido: $reason';
  }

  @override
  String get openLobbyTitle => 'Partido abierto';

  @override
  String get openLobbyPlayersNeeded =>
      '¿CUÁNTOS JUGADORES BUSCAS? (SIN CONTARTE)';

  @override
  String lobbyPlayersWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se buscan $count jugadores',
      one: 'Se busca 1 jugador',
    );
    return '$_temp0';
  }

  @override
  String get openLobbyHeadline => 'Crea un hueco abierto';

  @override
  String get openLobbySubtitle =>
      'Otros jugadores pueden pedir unirse a tu sesión';

  @override
  String get openLobbySport => 'DEPORTE';

  @override
  String get openLobbyInvitedLevel => 'NIVEL INVITADO';

  @override
  String get openLobbyDateTime => 'FECHA Y HORA';

  @override
  String get pickDate => 'Elige una fecha';

  @override
  String get pickTime => 'Elige una hora';

  @override
  String get openLobbyCourt => 'PISTA';

  @override
  String get openLobbyNotes => 'NOTAS (OPCIONAL)';

  @override
  String get openLobbyNotesHint =>
      'p. ej. \"Trae tus pelotas, partido tranquilo, principiantes bienvenidos\"';

  @override
  String get openLobbyPublic => 'Partido público';

  @override
  String get openLobbyPublicSub => 'Cualquiera puede pedir unirse';

  @override
  String get openLobbyCreateButton => 'Abrir partido 🎾';

  @override
  String get onboardingGotIt => '¡Entendido!';

  @override
  String get onboardingFind1 =>
      'Encuentra jugadores de tu nivel y envía solicitudes de partido.';

  @override
  String get onboardingFind2 => 'Ordena por NTRP, victorias y disponibilidad.';

  @override
  String get onboardingFind3 => 'Filtra, explora y salta a la pista.';

  @override
  String get onboardingOpenMatches1 =>
      'Mira los partidos que buscan jugadores y pide unirte con un toque.';

  @override
  String get onboardingOpenMatches2 =>
      'Abre tu propio partido y deja que otros pidan unirse.';

  @override
  String get onboardingMessages1 =>
      'Escribe a tu rival antes y después del partido.';

  @override
  String get onboardingMessages2 =>
      'Sigue todas tus conversaciones en un solo lugar.';

  @override
  String get onboardingMessages3 => 'Comparte fácilmente pista y hora.';

  @override
  String get onboardingNotifications1 =>
      'Acepta o rechaza las solicitudes de partido.';

  @override
  String get onboardingNotifications2 =>
      'Aquí verás resultados y recordatorios.';

  @override
  String get onboardingNotifications3 =>
      'Entérate al instante de todo lo importante.';

  @override
  String get onboardingProfile1 =>
      'Consulta tu nivel NTRP, estadísticas y logros.';

  @override
  String get onboardingProfile2 =>
      'Sigue aquí tu historial y tu agenda de partidos.';

  @override
  String get onboardingProfile3 =>
      'Edita las notificaciones y los ajustes de la cuenta.';

  @override
  String get reviewCommentEmre =>
      'Grandes peloteos, muy deportivo. ¡Ya quiero la revancha!';

  @override
  String get reviewCommentSelin =>
      'Excelente jugadora, siempre puntual y muy justa. Muy recomendable.';

  @override
  String get reviewCommentZeynep =>
      'Buen partido, muy igualado. Muy competitiva pero siempre amable.';

  @override
  String get reviewCommentBerk =>
      'Disfruté mucho el partido. ¡Además dio buenos consejos!';

  @override
  String get reviewTagPunctual => 'Puntual';

  @override
  String get reviewTagSporty => 'Deportivo';

  @override
  String get reviewTagGoodComm => 'Buena comunicación';

  @override
  String get reviewTagFairPlay => 'Juego limpio';

  @override
  String get reviewTagCompetitive => 'Competitivo';

  @override
  String get reviewTagFriendly => 'Amable';

  @override
  String get reviewTagHelpful => 'Servicial';

  @override
  String get reputationMine => 'Mi reputación';

  @override
  String reputationOf(String name) {
    return 'Reputación de $name';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reseñas',
      one: '1 reseña',
    );
    return '$_temp0';
  }

  @override
  String get resultWon => 'Ganado';

  @override
  String get resultLost => 'Perdido';

  @override
  String ratingPoints(String delta) {
    return '$delta pts';
  }

  @override
  String get gamesTitle => 'Partidos';

  @override
  String get tabUpcoming => 'Próximos';

  @override
  String get tabPast => 'Pasados';

  @override
  String get newMatch => 'Nuevo partido';

  @override
  String get emptyUpcomingHint => 'Programa un partido para empezar';

  @override
  String get message => 'Mensaje';

  @override
  String get notifFilterAll => 'Todas';

  @override
  String get notifFilterMatches => 'Partidos';

  @override
  String get notifFilterOther => 'Otras';

  @override
  String actionFailed(String reason) {
    return 'La acción falló: $reason';
  }

  @override
  String get groupToday => 'Hoy';

  @override
  String get groupYesterday => 'Ayer';

  @override
  String get groupThisWeek => 'Esta semana';

  @override
  String get markAllRead => 'Marcar todo leído';

  @override
  String get noNotifications => 'Sin notificaciones';

  @override
  String get decline => 'Rechazar';

  @override
  String get accept => 'Aceptar';

  @override
  String get dispute => 'Disputar';

  @override
  String get confirm => 'Confirmar';

  @override
  String minutesAgo(int minutes) {
    return 'hace $minutes min';
  }

  @override
  String hoursAgo(int hours) {
    return 'hace $hours h';
  }

  @override
  String get inboxFilterUnread => 'No leídos';

  @override
  String get inboxFilterMatchPartners => 'Rivales';

  @override
  String get editConversationsSoon => 'Editar conversaciones llegará pronto';

  @override
  String get searchNameOrMessage => 'Busca por nombre o mensaje…';

  @override
  String get noResults => 'Sin resultados';

  @override
  String get noMessagesYet => 'Aún no hay mensajes';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get messageSendFailed =>
      'No se pudo enviar el mensaje. Toca el mensaje para reintentar.';

  @override
  String get online => 'En línea';

  @override
  String messageHint(String name) {
    return 'Escribe a $name…';
  }

  @override
  String get back => 'Atrás';

  @override
  String matchPercentTag(int percent) {
    return '🎾 $percent% compatible';
  }

  @override
  String get profileWins => 'Victorias';

  @override
  String get profileLosses => 'Derrotas';

  @override
  String get profilePlayed => 'Jugados';

  @override
  String get profileWinPct => '% vict.';

  @override
  String get seeAllReviews => '4,9 · Ver todas las reseñas';

  @override
  String get sectionAvailability => 'DISPONIBILIDAD';

  @override
  String get sectionPreferredCourts => 'PISTAS PREFERIDAS';

  @override
  String get playerSavedSoon => 'Jugador guardado: próximamente';

  @override
  String get slotFullDay => 'Todo';

  @override
  String get slotMorning => 'AM';

  @override
  String get slotAfternoon => 'PM';

  @override
  String get nearbyPlayersTitle => 'Jugadores cerca';

  @override
  String get mapMeMarker => 'Yo';

  @override
  String get viewProfile => 'Ver perfil';

  @override
  String logResultFailed(String reason) {
    return 'No se pudo guardar el resultado: $reason';
  }

  @override
  String get logOpponentLabel => 'RIVAL';

  @override
  String get logGuestPlayer => 'Jugador no registrado';

  @override
  String get logGuestPhoneHint => 'Teléfono (obligatorio)';

  @override
  String get logGuestNameHint => 'Nombre (opcional)';

  @override
  String get logYou => 'Tú';

  @override
  String get logOpponentShort => 'Rival';

  @override
  String logSetN(int n) {
    return 'SET $n';
  }

  @override
  String get logAddSet3 => 'Añadir 3.er set';

  @override
  String get logWinnerLabel => 'GANADOR';

  @override
  String get logIWon => 'Gané 🏆';

  @override
  String get logOpponentWon => 'Ganó el rival';

  @override
  String get logYouWonMatch => '¡Ganaste este partido!';

  @override
  String logNameWon(String name) {
    return 'Ganó $name';
  }

  @override
  String get change => 'Cambiar';

  @override
  String get logSaveResult => 'Guardar resultado';

  @override
  String get courtUnspecified => 'Sin especificar';

  @override
  String get scheduleTitle => 'Agenda';

  @override
  String get noMatchToday => 'Hoy no hay partidos';

  @override
  String get noMatchTodayHint => 'Busca un nuevo rival o planifica una sesión';

  @override
  String get findNewMatch => 'Buscar partido';

  @override
  String get playersNearYou => '4 jugadores disponibles cerca de ti';

  @override
  String get singlesMatchTitle => 'Partido individual';

  @override
  String get doublesMatchTitle => 'Partido de dobles';

  @override
  String matchRequestSentToName(String name) {
    return '¡Solicitud enviada a $name!';
  }

  @override
  String get doublesInviteSent => '¡Invitación de dobles enviada!';

  @override
  String get pickOpponentLabel => 'ELIGE RIVAL';

  @override
  String get partnerLabel => 'TU PAREJA';

  @override
  String get sendMatchRequestButton => 'Enviar solicitud 🎾';

  @override
  String get sendInviteButton => 'Enviar invitación 🎾';

  @override
  String get shareText => 'Mi resultado — Korta gel! 🎾 kortagel.com';

  @override
  String get shareFailed => 'No se pudo compartir. Inténtalo de nuevo.';

  @override
  String get matchResultTitle => 'Resultado del partido';

  @override
  String get sharing => 'Compartiendo…';

  @override
  String get shareResult => 'Compartir resultado 🎾';

  @override
  String get done => 'Listo';

  @override
  String get victory => 'Victoria 🏆';

  @override
  String get defeat => 'Derrota';

  @override
  String get errorOwnLobby => 'Este es tu propio partido';

  @override
  String get errorAlreadyRequested => 'Ya pediste unirte a este partido';

  @override
  String get lobbyYours => 'Tu partido';

  @override
  String get lobbyRequested => 'Solicitud enviada';

  @override
  String get errorLobbyQueueFull =>
      'Este partido alcanzó su límite de solicitudes en espera. Inténtalo cuando el organizador responda algunas.';

  @override
  String get errorLobbyFull => 'La lista de este partido está completa.';

  @override
  String get errorLobbyClosed => 'Este partido ya no admite solicitudes.';

  @override
  String get lobbyQueueFull => 'Llena por ahora';

  @override
  String get lobbyQueueFullHint =>
      'Se libera un hueco cuando el organizador responda';

  @override
  String get lobbyRosterFull => 'Completa';

  @override
  String get lobbyManage => 'Gestionar';

  @override
  String lobbyCounts(int accepted, int capacity, int pending) {
    return '$accepted/$capacity aceptados · $pending en espera';
  }

  @override
  String get lobbyManageTitle => 'Gestionar partido';

  @override
  String get lobbyPendingSection => 'Solicitudes en espera';

  @override
  String get lobbyAcceptedSection => 'Aceptados';

  @override
  String get lobbyNoParticipants => 'Aún no hay solicitudes.';

  @override
  String get lobbyAccept => 'Aceptar';

  @override
  String get lobbyDecline => 'Rechazar';

  @override
  String get lobbyMessage => 'Mensaje';

  @override
  String get lobbyRemove => 'Quitar';

  @override
  String get lobbyRemoveTitle => '¿Quitar al jugador?';

  @override
  String lobbyRemoveBody(String name) {
    return '$name saldrá del partido, se cancelará su participación y se le avisará.';
  }

  @override
  String get lobbyClose => 'Cerrar partido';

  @override
  String get lobbyCloseTitle => '¿Cerrar este partido?';

  @override
  String get lobbyCloseBody =>
      'No habrá más solicitudes y se rechazarán las que estén en espera. Los partidos ya aceptados se mantienen.';

  @override
  String get lobbyClosedDone => 'Partido cerrado.';

  @override
  String get lobbyRemovedDone => 'Jugador quitado del partido.';

  @override
  String get lobbyAcceptedDone => 'Solicitud aceptada.';

  @override
  String get lobbyDeclinedDone => 'Solicitud rechazada.';

  @override
  String get lobbyJoined => 'Estás dentro';

  @override
  String get lobbyMatched => 'Emparejado';

  @override
  String lobbyIncomingRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitudes',
      one: '1 solicitud',
    );
    return '$_temp0';
  }

  @override
  String get lobbyShare => 'Invitar';

  @override
  String get lobbyShareInvite => 'Compartir enlace de invitación';

  @override
  String lobbyShareText(String sport, String when, String court, String link) {
    return '¿Te apuntas a $sport? 🎾 $when · $court\nÚnete al partido de Korta gel!: $link';
  }

  @override
  String get lobbyLinkCopied => 'Enlace copiado: pégalo en WhatsApp.';

  @override
  String get lobbyLinkTitle => 'Invitación al partido';

  @override
  String lobbyLinkOrganiser(String name) {
    return 'Organizador: $name';
  }

  @override
  String get lobbyLinkUnavailable => 'Este partido ya no está abierto';

  @override
  String get lobbyLinkUnavailableHint =>
      'Puede que se haya cerrado o eliminado. Echa un vistazo a otros partidos abiertos.';

  @override
  String get lobbyLinkBrowse => 'Ver partidos abiertos';

  @override
  String get lobbyLinkLoadFailed =>
      'No se pudo cargar el partido. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get lobbyLinkRetry => 'Reintentar';

  @override
  String get lobbyLinkSignUpToJoin => 'Regístrate para unirte';

  @override
  String get lobbyLinkSignedOutHint =>
      'Crea una cuenta gratis para unirte: solo toma un minuto.';

  @override
  String get requestIncomingLabel => 'Solicitud para ti';

  @override
  String get requestSentLabel => 'Esperando respuesta';

  @override
  String matchDetailMessage(String name) {
    return 'Escribir a $name';
  }

  @override
  String get matchDetailRespondHint =>
      'Acepta o rechaza desde la pestaña Avisos.';

  @override
  String get signupNameNeedsSurname => 'Escribe tu nombre y apellido';

  @override
  String get signupSaveFailed =>
      'No se pudo guardar tu perfil, inténtalo de nuevo';

  @override
  String get emptyPastHint => 'Aquí aparecerán los partidos terminados';

  @override
  String get installBannerTitle => 'Instala la app Korta gel!';

  @override
  String get installBannerBody => 'Ábrela con un toque, como una app.';

  @override
  String get installBannerAction => 'Añadir';

  @override
  String get installBannerDismiss => 'Cerrar';

  @override
  String get installIosTitle => 'Añadir a pantalla de inicio';

  @override
  String get installIosStep1 => 'Toca el icono de Compartir del navegador.';

  @override
  String get installIosStep2 =>
      'Elige “Añadir a pantalla de inicio” en la lista.';

  @override
  String get installIosStep3 => 'Toca “Añadir” arriba a la derecha.';

  @override
  String get installIosDone => 'Entendido';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountBody =>
      'Tu perfil, partidos, mensajes y notificaciones se eliminan de forma permanente. Tus partidos pendientes y los partidos abiertos que creaste se cancelan y se avisa a los demás jugadores. Esta acción no se puede deshacer.';

  @override
  String get deleteAccountWord => 'ELIMINAR';

  @override
  String deleteAccountTypeHint(String word) {
    return 'Escribe $word para confirmar';
  }

  @override
  String get deleteAccountConfirm => 'Eliminar mi cuenta definitivamente';

  @override
  String get errorDeleteAccount =>
      'No se pudo eliminar la cuenta. Inténtalo de nuevo; si sigue fallando, escribe a support@kortagel.com.';

  @override
  String get clarityConsentTitle => '¿Nos ayudas a mejorar la app?';

  @override
  String get clarityConsentBody =>
      'Si lo permites, Microsoft Clarity registra cómo tocas y te desplazas por la app (grabaciones de pantalla, sin sonido) para que podamos detectar pantallas confusas. Los campos de mensajes, correo y teléfono se ocultan, y las grabaciones no se vinculan a tu cuenta. Los datos se procesan en servidores de Microsoft fuera de Turquía. Puedes cambiarlo cuando quieras en Perfil → Privacidad y seguridad.';

  @override
  String get clarityConsentAllow => 'Permitir';

  @override
  String get clarityConsentDecline => 'No, gracias';

  @override
  String get clarityToggleTitle => 'Ayuda a mejorar la app';

  @override
  String get clarityToggleSub =>
      'Comparte grabaciones de pantalla con Microsoft Clarity';

  @override
  String get privacyPolicyLink => 'Leer la política de privacidad';

  @override
  String get courtTypeLabel => 'TIPO DE PISTA';

  @override
  String get courtTypeOutdoor => 'Exterior';

  @override
  String get courtTypeIndoor => 'Cubierta';

  @override
  String get courtTypeAny => 'Indiferente';

  @override
  String get courtOutdoorDisplay => 'Pista exterior';

  @override
  String get courtIndoorDisplay => 'Pista cubierta';

  @override
  String get pickCourtHint => 'Elige una pista';

  @override
  String termsConsentLabel(String terms, String privacyPolicy) {
    return 'He leído y acepto los $terms y la $privacyPolicy.';
  }

  @override
  String get termsConsentTermsLink => 'Términos de uso';

  @override
  String get termsConsentPrivacyLink => 'Política de privacidad';

  @override
  String get termsGateTitle => 'Términos de uso';

  @override
  String get termsGateBody => 'Acepta los términos de uso para continuar.';

  @override
  String get termsGateContinue => 'Continuar';

  @override
  String get termsOfUseLink => 'Leer los términos de uso';

  @override
  String get errorBlocked => 'Este jugador no está disponible.';

  @override
  String get blockUser => 'Bloquear';

  @override
  String get unblockUser => 'Desbloquear';

  @override
  String blockConfirmTitle(String name) {
    return '¿Bloquear a $name?';
  }

  @override
  String get blockConfirmBody =>
      'No podréis enviaros mensajes ni solicitudes de partido, y desapareceréis de las listas del otro. No se le avisará.';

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
    return 'Bloqueaste a $name';
  }

  @override
  String get blockedUsersTitle => 'Usuarios bloqueados';

  @override
  String get blockedUsersSub =>
      'Las personas que bloqueas no pueden escribirte ni enviarte solicitudes';

  @override
  String get blockedUsersEmpty => 'No has bloqueado a nadie.';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get reportUser => 'Denunciar';

  @override
  String get reportMessage => 'Denunciar mensaje';

  @override
  String reportSheetTitle(String name) {
    return 'Denunciar a $name';
  }

  @override
  String get reportSheetSub =>
      'Revisamos las denuncias en un plazo de 24 horas. No se le dirá quién lo denunció.';

  @override
  String get reportReasonHarassment => 'Acoso o intimidación';

  @override
  String get reportReasonHate => 'Discurso de odio';

  @override
  String get reportReasonSexual => 'Contenido sexual';

  @override
  String get reportReasonSpam => 'Spam o estafa';

  @override
  String get reportReasonFakeProfile => 'Perfil falso';

  @override
  String get reportReasonOther => 'Otro motivo';

  @override
  String get reportDetailsHint => 'Añadir detalles (opcional)';

  @override
  String get reportSend => 'Enviar denuncia';

  @override
  String get reportSentToast => 'Gracias, lo revisaremos.';

  @override
  String reportAlsoBlockTitle(String name) {
    return '¿Bloquear también a $name?';
  }
}
