// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Korta gel!';

  @override
  String get sportTennis => 'Tennis';

  @override
  String get sportTennisSub => 'Singolo e doppio';

  @override
  String get sportPadel => 'Padel';

  @override
  String get sportPadelSub => 'Sport di racchetta';

  @override
  String get sportBadminton => 'Badminton';

  @override
  String get sportBadmintonSub => 'Indoor e outdoor';

  @override
  String get sportSquash => 'Squash';

  @override
  String get sportSquashSub => 'Sport da campo';

  @override
  String get skillBeginner => 'Principiante';

  @override
  String get skillBeginnerSub => 'Meno di 1 anno: impari le basi';

  @override
  String get skillIntermediate => 'Intermedio';

  @override
  String get skillIntermediateSub => '1–4 anni: scambi con sicurezza';

  @override
  String get skillAdvanced => 'Avanzato';

  @override
  String get skillAdvancedSub => 'Agonista: gioco solido a tutto campo';

  @override
  String get skillExpert => 'Esperto';

  @override
  String get skillExpertSub => 'Livello torneo: gioco di alto livello';

  @override
  String get dayMon => 'Lun';

  @override
  String get dayTue => 'Mar';

  @override
  String get dayWed => 'Mer';

  @override
  String get dayThu => 'Gio';

  @override
  String get dayFri => 'Ven';

  @override
  String get daySat => 'Sab';

  @override
  String get daySun => 'Dom';

  @override
  String get timeMorning => 'Mattina';

  @override
  String get timeAfternoon => 'Pomeriggio';

  @override
  String get timeEvening => 'Sera';

  @override
  String get courtThemeClub => 'Club';

  @override
  String get courtThemeClay => 'Terra';

  @override
  String get courtThemeHard => 'Cemento';

  @override
  String get courtThemeGrass => 'Erba';

  @override
  String get navFindOpponent => 'Avversari';

  @override
  String get navOpenMatches => 'Partite';

  @override
  String get openMatchesTitle => 'Partite aperte';

  @override
  String get openMatchesMine => 'LE MIE PARTITE APERTE';

  @override
  String get openMatchesOthers => 'ALTRE PARTITE APERTE';

  @override
  String get openMatchesSport => 'Sport';

  @override
  String get openMatchesDate => 'Data';

  @override
  String get openMatchesNext7Days => 'Prossimi 7 giorni';

  @override
  String get openMatchesSortSoonest => 'Più vicine';

  @override
  String get openMatchesSortMostSpots => 'Più posti liberi';

  @override
  String get openMatchesNoFilterMatch =>
      'Nessuna partita aperta corrisponde a questi filtri.';

  @override
  String get openMatchesNoOthers =>
      'Al momento nessun altro giocatore ha partite aperte.';

  @override
  String get openMatchesPlayersFilter => 'Giocatori cercati';

  @override
  String get courtFieldLabel => 'Nome del campo';

  @override
  String get courtFieldHint => 'Scrivi il nome del campo';

  @override
  String courtDidYouMean(String name) {
    return 'Intendevi $name?';
  }

  @override
  String get openMatchesCityFilter => 'Città';

  @override
  String openMatchesMyCity(String city) {
    return 'La mia città ($city)';
  }

  @override
  String get openMatchesAllCities => 'Mostra tutte le città';

  @override
  String openMatchesNoneInCity(String city) {
    return 'Nessuna partita aperta a $city.';
  }

  @override
  String get navMessages => 'Messaggi';

  @override
  String get navNotifications => 'Avvisi';

  @override
  String get navProfile => 'Profilo';

  @override
  String get createMatchFab => 'Crea partita';

  @override
  String get matchBadgeLabel => 'MATCH';

  @override
  String get requestShort => 'Richiesta';

  @override
  String get profileCompleteTitle => 'Completa il tuo profilo';

  @override
  String profilePercentDone(int percent) {
    return '$percent% completato';
  }

  @override
  String profileMissing(String items) {
    return 'Mancano: $items';
  }

  @override
  String get missingBio => 'bio';

  @override
  String get missingAvailability => 'disponibilità';

  @override
  String get missingSport => 'sport';

  @override
  String get missingLevel => 'livello';

  @override
  String get profileSetSchedule => 'Imposta la tua settimana';

  @override
  String get profileTitle => 'Il mio profilo';

  @override
  String get courtThemeTitle => 'Tema del campo';

  @override
  String get courtThemeSubtitle => 'Scegli il tema colore dell\'app';

  @override
  String get courtThemeClubSub => 'Blu e oro';

  @override
  String get courtThemeClaySub => 'Stile Roland-Garros';

  @override
  String get courtThemeHardSub => 'Stile US Open';

  @override
  String get courtThemeGrassSub => 'Stile Wimbledon';

  @override
  String get languageTitle => 'Lingua';

  @override
  String get languageSubtitle => 'Scegli la lingua dell\'app';

  @override
  String get languageName => 'Italiano';

  @override
  String get photoUploadSoon => 'Caricamento foto in arrivo';

  @override
  String profileNtrpLine(String rating, String level) {
    return '🎾  NTRP $rating — $level';
  }

  @override
  String get profileNtrpUnknown => '🎾  NTRP —';

  @override
  String get editProfile => 'Modifica profilo';

  @override
  String get statWins => 'VITTORIE';

  @override
  String get statLosses => 'SCONFITTE';

  @override
  String get statPlayed => 'GIOCATE';

  @override
  String get statRating => 'PUNTEGGIO';

  @override
  String get uploadScore => 'Carica risultato';

  @override
  String get scoreRequests => 'Richieste di risultato';

  @override
  String get myMatchesHeader => 'LE MIE PARTITE';

  @override
  String tabUpcomingCount(int count) {
    return 'In arrivo ($count)';
  }

  @override
  String tabPastCount(int count) {
    return 'Passate ($count)';
  }

  @override
  String tabPendingCount(int count) {
    return 'In attesa ($count)';
  }

  @override
  String get emptyUpcoming => 'Nessuna partita in arrivo';

  @override
  String get emptyPast => 'Nessuna partita passata';

  @override
  String get emptyPending => 'Nessuna richiesta in attesa';

  @override
  String get sectionMyGame => 'IL MIO GIOCO';

  @override
  String get reputation => 'Reputazione';

  @override
  String get reputationSub => 'Voto 4,9 · 4 recensioni';

  @override
  String get achievements => 'Traguardi';

  @override
  String get achievementsSub => '12 su 18 ottenuti';

  @override
  String get myResults => 'I miei risultati';

  @override
  String get myResultsSub => 'Storico partite e punteggi';

  @override
  String get logResult => 'Registra risultato';

  @override
  String get logResultSub => 'Registra la tua ultima partita';

  @override
  String get sectionAccount => 'ACCOUNT';

  @override
  String get editProfileSub => 'Aggiorna nome, luogo, bio, livello';

  @override
  String get gamePreferences => 'Preferenze di gioco';

  @override
  String get gamePreferencesSub => 'Livello, tipo di campo, formato';

  @override
  String get gamePreferencesSoon => 'Preferenze di gioco in arrivo';

  @override
  String get availability => 'Disponibilità';

  @override
  String get sectionApp => 'APP';

  @override
  String get notifications => 'Notifiche';

  @override
  String get notificationsSub => 'Richieste di partita, promemoria';

  @override
  String get courtThemeOptions => 'Club / Terra / Cemento / Erba';

  @override
  String get privacySecurity => 'Privacy e sicurezza';

  @override
  String get privacySecuritySub =>
      'Registrazione sessione, informativa privacy';

  @override
  String get sectionAbout => 'INFO';

  @override
  String get termsPrivacy => 'Termini e privacy';

  @override
  String get signOut => 'Esci';

  @override
  String get profileLoadingRetry => 'Caricamento del profilo, riprova';

  @override
  String get profileUpdated => 'Profilo aggiornato';

  @override
  String vsOpponent(String name) {
    return 'vs $name';
  }

  @override
  String get statusUpcomingUpper => 'IN ARRIVO';

  @override
  String get statusCompletedUpper => 'CONCLUSA';

  @override
  String get statusPendingUpper => 'IN ATTESA';

  @override
  String get statusCancelledUpper => 'ANNULLATA';

  @override
  String get statusConfirmed => 'Confermata';

  @override
  String get statusCompleted => 'Conclusa';

  @override
  String get statusPending => 'In attesa';

  @override
  String get statusCancelled => 'Annullata';

  @override
  String get formatDoubles => 'Doppio';

  @override
  String get formatSingles => 'Singolo';

  @override
  String get requestMatch => 'Chiedi partita';

  @override
  String get sort => 'Ordina';

  @override
  String get filter => 'Filtra';

  @override
  String get upcomingMatchesHeader => 'PROSSIME PARTITE';

  @override
  String get seeAll => 'Vedi tutto';

  @override
  String nearbyPlayersHeader(int count) {
    return '$count GIOCATORI VICINO A TE';
  }

  @override
  String get map => 'Mappa';

  @override
  String get openLobbiesEmpty =>
      'Nessuna partita aperta al momento. Creane una e lascia che altri si uniscano.';

  @override
  String get nearbyPlayersEyebrow => 'GIOCATORI VICINI';

  @override
  String playersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giocatori ti stanno aspettando',
      one: '1 giocatore ti sta aspettando',
    );
    return '$_temp0';
  }

  @override
  String get searchNameOrLocation => 'Cerca per nome o luogo…';

  @override
  String winRatePercent(int percent) {
    return '$percent% di vittorie';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partite',
      one: '1 partita',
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
  String get skillShortExpert => 'Esp.';

  @override
  String get tennisBadge => '🎾 TENNIS';

  @override
  String get sortDistance => 'Distanza';

  @override
  String get sortWins => 'Vittorie';

  @override
  String get sortSheetSubtitle => 'Come ordinare i giocatori';

  @override
  String get apply => 'Applica';

  @override
  String get filterTitle => 'Filtra';

  @override
  String get clear => 'Azzera';

  @override
  String get level => 'Livello';

  @override
  String get distance => 'Distanza';

  @override
  String get all => 'Tutti';

  @override
  String get join => 'Partecipa';

  @override
  String lobbyJoinSent(String sport) {
    return 'Richiesta inviata alla partita di $sport!';
  }

  @override
  String get authErrorRateLimit =>
      'Troppi tentativi. Attendi un attimo e riprova.';

  @override
  String get authErrorGeneric => 'Qualcosa è andato storto. Riprova.';

  @override
  String get authErrorNoAccount =>
      'Nessun account trovato per questa email. Torna indietro e scegli \"Inizia\" per registrarti.';

  @override
  String get authErrorInvalidEmail => 'Inserisci un indirizzo email valido.';

  @override
  String get authErrorCodeInvalidOrExpired =>
      'Il codice non è valido o è scaduto. Richiedine uno nuovo.';

  @override
  String get authErrorInvalidCode => 'Codice non valido. Riprova.';

  @override
  String get authErrorResendFailed => 'Impossibile inviare il codice. Riprova.';

  @override
  String get authCreateAccount => 'Crea account';

  @override
  String get authWelcomeBack => 'Bentornato';

  @override
  String get authEmailPromptSignUp =>
      'Inserisci la tua email e ti invieremo un codice monouso';

  @override
  String get authEmailPromptSignIn =>
      'Invieremo un codice di accesso alla tua email';

  @override
  String get authEmailLabel => 'INDIRIZZO EMAIL';

  @override
  String get authEmailHint => 'tu@esempio.com';

  @override
  String get authSendCode => 'Invia codice';

  @override
  String get authHaveAccount => 'Hai già un account? ';

  @override
  String get authNoAccount => 'Non hai un account? ';

  @override
  String get authSignIn => 'Accedi';

  @override
  String get authSignUp => 'Registrati';

  @override
  String get authCheckEmail => 'Controlla la tua email';

  @override
  String get authCodeSentTo =>
      'Abbiamo inviato un codice di 6 cifre alla tua email:\n';

  @override
  String get authVerify => 'Verifica';

  @override
  String get authResendCode => 'Reinvia codice';

  @override
  String authResendIn(int seconds) {
    return 'Reinvia tra ${seconds}s';
  }

  @override
  String get landingHeadline => 'Trova il tuo avversario.';

  @override
  String get landingSubtitle => 'Gioca con tennisti del tuo livello.';

  @override
  String get landingStatPlayers => 'Giocatori';

  @override
  String get landingStatMatchRate => 'Compatibilità';

  @override
  String get landingStatRating => 'Voto';

  @override
  String get landingGetStarted => 'Inizia';

  @override
  String get landingHaveAccount => 'Accedi';

  @override
  String landingConsent(String terms, String privacyPolicy) {
    return 'Continuando, accetti i nostri $terms e confermi di aver letto la nostra $privacyPolicy.';
  }

  @override
  String get landingPrivacyPolicyLink => 'Informativa sulla privacy';

  @override
  String get landingTermsLink => 'Termini di utilizzo';

  @override
  String get signupFinish => 'Fine — Si gioca 🎾';

  @override
  String get signupContinue => 'Continua';

  @override
  String get signupStep1Title => 'Parlaci di te';

  @override
  String get signupStep1Subtitle => 'Aiuta i giocatori a trovarti';

  @override
  String get signupNameLabel => 'NOME COMPLETO';

  @override
  String get signupNameHint => 'es. Alex Morgan';

  @override
  String get signupLocationLabel => 'LUOGO';

  @override
  String get locationProvince => 'Provincia';

  @override
  String get locationDistrict => 'Distretto';

  @override
  String get locationSelect => 'Seleziona';

  @override
  String get locationSearchHint => 'Cerca…';

  @override
  String get locationNoResultsHint =>
      'Scegli il distretto, non il quartiere (es. Kurtköy → Pendik)';

  @override
  String get locationCountry => 'Paese';

  @override
  String get locationCity => 'Città';

  @override
  String get locationCityNoResultsHint =>
      'Non c\'è? Scegli la città più grande vicina';

  @override
  String get signupStep2Title => 'Che sport pratichi?';

  @override
  String get signupStep2Subtitle => 'Seleziona tutti quelli che vuoi';

  @override
  String get signupStep3Title => 'Qual è il tuo livello?';

  @override
  String get signupStep3Subtitle =>
      'Sii sincero: aiuta a trovare le partite migliori';

  @override
  String get signupStep4Title => 'Quando sei di solito disponibile?';

  @override
  String get signupStep4Subtitle => 'Scegli la tua disponibilità abituale';

  @override
  String get signupDaysHeader => 'GIORNI';

  @override
  String get signupTimeOfDayHeader => 'FASCIA ORARIA';

  @override
  String get profileSaveFailed => 'Impossibile salvare il profilo. Riprova.';

  @override
  String get editAboutLabel => 'CHI SONO';

  @override
  String get editAboutHint => 'Il tuo stile di gioco, i campi preferiti…';

  @override
  String get editSportsLabel => 'SPORT';

  @override
  String get editLevelLabel => 'LIVELLO';

  @override
  String get editDaysLabel => 'GIORNI DISPONIBILI';

  @override
  String get save => 'Salva';

  @override
  String get createGameQuestion => 'Cosa vuoi fare?';

  @override
  String get createGameSubtitle => 'Scegli un\'opzione e inizia.';

  @override
  String get createGameStartMatch => 'Organizza una partita';

  @override
  String get createGameStartMatchSub =>
      'Fissa un appuntamento con un avversario preciso.';

  @override
  String get createGamePublishOpen => 'Pubblica una partita aperta';

  @override
  String get createGamePublishOpenSub =>
      'Crea uno slot pubblico e aspetta un avversario.';

  @override
  String get errorNotSignedIn => 'Devi aver effettuato l\'accesso';

  @override
  String get errorRecipientNotRegistered =>
      'Questo giocatore non è registrato, quindi non puoi scrivergli';

  @override
  String get errorMatchUpdateDenied =>
      'Impossibile aggiornare la partita (non consentito)';

  @override
  String get errorUnknown => 'Qualcosa è andato storto. Riprova.';

  @override
  String get matchRequestTitle => 'Richiesta di partita';

  @override
  String get format => 'Formato';

  @override
  String get dateAndTime => 'Data e ora';

  @override
  String get court => 'Campo';

  @override
  String get pastTimeNotAllowed => 'Non puoi scegliere un orario passato';

  @override
  String matchRequestSentTo(String name) {
    return 'Richiesta di partita inviata a $name!';
  }

  @override
  String requestFailed(String reason) {
    return 'Impossibile inviare la richiesta: $reason';
  }

  @override
  String get requestSent => 'Richiesta inviata ✓';

  @override
  String get sendRequest => 'Invia richiesta 🎾';

  @override
  String get badgeFirstMatch => 'Prima partita';

  @override
  String get badgeFirstMatchDesc => 'Hai giocato la tua prima partita';

  @override
  String get badgeWinStreak => 'Serie vincente';

  @override
  String get badgeWinStreakDesc => '3 vittorie di fila';

  @override
  String get badgeFiveStar => 'Giocatore 5 stelle';

  @override
  String get badgeFiveStarDesc => 'Voto medio 4,8+';

  @override
  String get badgeSocialButterfly => 'Anima sociale';

  @override
  String get badgeSocialButterflyDesc => 'In contatto con 10 giocatori';

  @override
  String get badgeRegularPlayer => 'Giocatore fisso';

  @override
  String get badgeRegularPlayerDesc => '10+ partite giocate';

  @override
  String get badgeChampion => 'Campione';

  @override
  String get badgeChampionDesc => '25+ vittorie';

  @override
  String get badgeQuickReply => 'Risposta lampo';

  @override
  String get badgeQuickReplyDesc => 'Risposto entro 1 ora';

  @override
  String get badgeExplorer => 'Esploratore';

  @override
  String get badgeExplorerDesc => 'Giocato su 5 campi diversi';

  @override
  String get badgeCommunicator => 'Comunicatore';

  @override
  String get badgeCommunicatorDesc => 'Inviati 50 messaggi';

  @override
  String get badgeSharpshooter => 'Cecchino';

  @override
  String get badgeSharpshooterDesc => '80%+ di vittorie';

  @override
  String get badgeSharer => 'Condivisore';

  @override
  String get badgeSharerDesc => 'Condivisi 5 risultati';

  @override
  String get badgeElite => 'Élite';

  @override
  String get badgeEliteDesc => 'Raggiunto il livello Avanzato';

  @override
  String get badgeTournamentPro => 'Pro da torneo';

  @override
  String get badgeTournamentProDesc => 'Partecipa a un torneo';

  @override
  String get badgeLegend => 'Leggenda';

  @override
  String get badgeLegendDesc => '100 partite giocate';

  @override
  String get badgeGrandSlam => 'Grande Slam';

  @override
  String get badgeGrandSlamDesc => 'Vinci su 4 campi diversi';

  @override
  String get badgeDoublesKing => 'Re del doppio';

  @override
  String get badgeDoublesKingDesc => 'Vinte 10 partite di doppio';

  @override
  String get badgeAllRounder => 'Tuttofare';

  @override
  String get badgeAllRounderDesc => 'Giocato tutti e 4 gli sport';

  @override
  String get badgeRocket => 'Razzo';

  @override
  String get badgeRocketDesc => 'Punteggio salito di 200+';

  @override
  String achievementsEarnedOf(int earned, int total) {
    return '$earned di $total';
  }

  @override
  String get achievementsEarnedLabel => 'Traguardi ottenuti';

  @override
  String get achievementsEarnedHeader => 'OTTENUTI';

  @override
  String get achievementsLockedHeader => 'BLOCCATI';

  @override
  String get prefMatchRequests => 'Richieste di partita';

  @override
  String get prefMatchRequestsSub => 'Quando qualcuno vuole giocare con te';

  @override
  String get prefMatchConfirmations => 'Conferme di partita';

  @override
  String get prefMatchConfirmationsSub =>
      'Quando una richiesta viene accettata';

  @override
  String get prefMatchReminders => 'Promemoria partita';

  @override
  String get prefMatchRemindersSub =>
      'Promemoria prima di una partita in programma';

  @override
  String get prefMatchCancellations => 'Avvisi di annullamento';

  @override
  String get prefMatchCancellationsSub => 'Quando una partita viene annullata';

  @override
  String get prefMessages => 'Messaggi';

  @override
  String get prefMessagesSub => 'Nuovi messaggi da altri giocatori';

  @override
  String get prefNewReviews => 'Nuove recensioni';

  @override
  String get prefNewReviewsSub => 'Quando qualcuno ti recensisce';

  @override
  String get prefResultConfirmed => 'Risultato confermato';

  @override
  String get prefResultConfirmedSub =>
      'Quando l\'avversario conferma il risultato';

  @override
  String get prefNearbyPlayers => 'Giocatori vicini';

  @override
  String get prefNearbyPlayersSub =>
      'Quando nuovi giocatori arrivano nella tua zona';

  @override
  String get prefMarketing => 'Novità e consigli';

  @override
  String get prefMarketingSub => 'Nuove funzioni e consigli di gioco';

  @override
  String get prefSaved => 'Salvato ✓';

  @override
  String get prefSectionMatches => 'PARTITE';

  @override
  String get prefSectionSocial => 'SOCIAL';

  @override
  String get prefSectionUpdates => 'NOVITÀ';

  @override
  String get skillAnyLevel => 'Ogni livello';

  @override
  String get lobbyCreated =>
      'Partita aperta creata! Ora i giocatori possono unirsi.';

  @override
  String lobbyCreateFailed(String reason) {
    return 'Impossibile creare la partita: $reason';
  }

  @override
  String get openLobbyTitle => 'Partita aperta';

  @override
  String get openLobbyPlayersNeeded => 'QUANTI GIOCATORI CERCHI? (TE ESCLUSO)';

  @override
  String lobbyPlayersWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cercasi $count giocatori',
      one: 'Cercasi 1 giocatore',
    );
    return '$_temp0';
  }

  @override
  String get openLobbyHeadline => 'Crea uno slot aperto';

  @override
  String get openLobbySubtitle =>
      'Gli altri giocatori possono chiedere di unirsi alla tua sessione';

  @override
  String get openLobbySport => 'SPORT';

  @override
  String get openLobbyInvitedLevel => 'LIVELLO INVITATO';

  @override
  String get openLobbyDateTime => 'DATA E ORA';

  @override
  String get pickDate => 'Scegli una data';

  @override
  String get pickTime => 'Scegli un\'ora';

  @override
  String get openLobbyCourt => 'CAMPO';

  @override
  String get openLobbyNotes => 'NOTE (FACOLTATIVO)';

  @override
  String get openLobbyNotesHint =>
      'es. \"Porta le tue palline, partita rilassata, principianti benvenuti\"';

  @override
  String get openLobbyPublic => 'Partita pubblica';

  @override
  String get openLobbyPublicSub => 'Chiunque può chiedere di unirsi';

  @override
  String get openLobbyCreateButton => 'Apri partita 🎾';

  @override
  String get onboardingGotIt => 'Ricevuto!';

  @override
  String get onboardingFind1 =>
      'Trova giocatori del tuo livello e invia richieste di partita.';

  @override
  String get onboardingFind2 => 'Ordina per NTRP, vittorie e disponibilità.';

  @override
  String get onboardingFind3 => 'Filtra, esplora, scendi in campo.';

  @override
  String get onboardingOpenMatches1 =>
      'Guarda le partite che cercano giocatori e chiedi di unirti con un tocco.';

  @override
  String get onboardingOpenMatches2 =>
      'Apri la tua partita e lascia che altri chiedano di unirsi.';

  @override
  String get onboardingMessages1 =>
      'Scrivi direttamente al tuo avversario prima e dopo la partita.';

  @override
  String get onboardingMessages2 =>
      'Segui tutte le tue conversazioni in un unico posto.';

  @override
  String get onboardingMessages3 => 'Condividi facilmente campo e orario.';

  @override
  String get onboardingNotifications1 =>
      'Accetta o rifiuta le richieste di partita in arrivo.';

  @override
  String get onboardingNotifications2 =>
      'Qui trovi aggiornamenti sui punteggi e promemoria.';

  @override
  String get onboardingNotifications3 =>
      'Resta subito informato su tutto ciò che conta.';

  @override
  String get onboardingProfile1 =>
      'Guarda il tuo livello NTRP, le statistiche e i traguardi.';

  @override
  String get onboardingProfile2 =>
      'Qui segui lo storico e il calendario delle partite.';

  @override
  String get onboardingProfile3 =>
      'Modifica le preferenze di notifica e le impostazioni dell\'account.';

  @override
  String get reviewCommentEmre =>
      'Scambi bellissimi, molto sportivo: non vedo l\'ora della rivincita!';

  @override
  String get reviewCommentSelin =>
      'Giocatrice eccellente, sempre puntuale e molto corretta. Consigliatissima.';

  @override
  String get reviewCommentZeynep =>
      'Bella partita, combattuta. Molto competitiva ma sempre cordiale.';

  @override
  String get reviewCommentBerk =>
      'Mi sono divertito molto. Mi ha dato anche ottimi consigli!';

  @override
  String get reviewTagPunctual => 'Puntuale';

  @override
  String get reviewTagSporty => 'Sportivo';

  @override
  String get reviewTagGoodComm => 'Comunicativo';

  @override
  String get reviewTagFairPlay => 'Fair play';

  @override
  String get reviewTagCompetitive => 'Competitivo';

  @override
  String get reviewTagFriendly => 'Cordiale';

  @override
  String get reviewTagHelpful => 'Disponibile';

  @override
  String get reputationMine => 'La mia reputazione';

  @override
  String reputationOf(String name) {
    return 'Reputazione di $name';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recensioni',
      one: '1 recensione',
    );
    return '$_temp0';
  }

  @override
  String get resultWon => 'Vinta';

  @override
  String get resultLost => 'Persa';

  @override
  String ratingPoints(String delta) {
    return '$delta pt';
  }

  @override
  String get gamesTitle => 'Partite';

  @override
  String get tabUpcoming => 'In arrivo';

  @override
  String get tabPast => 'Passate';

  @override
  String get newMatch => 'Nuova partita';

  @override
  String get emptyUpcomingHint => 'Organizza una nuova partita per iniziare';

  @override
  String get message => 'Scrivi';

  @override
  String get notifFilterAll => 'Tutte';

  @override
  String get notifFilterMatches => 'Partite';

  @override
  String get notifFilterOther => 'Altro';

  @override
  String actionFailed(String reason) {
    return 'Azione non riuscita: $reason';
  }

  @override
  String get groupToday => 'Oggi';

  @override
  String get groupYesterday => 'Ieri';

  @override
  String get groupThisWeek => 'Questa settimana';

  @override
  String get markAllRead => 'Segna tutto come letto';

  @override
  String get noNotifications => 'Nessuna notifica';

  @override
  String get decline => 'Rifiuta';

  @override
  String get accept => 'Accetta';

  @override
  String get dispute => 'Contesta';

  @override
  String get confirm => 'Conferma';

  @override
  String minutesAgo(int minutes) {
    return '$minutes min fa';
  }

  @override
  String hoursAgo(int hours) {
    return '${hours}h fa';
  }

  @override
  String get inboxFilterUnread => 'Non lette';

  @override
  String get inboxFilterMatchPartners => 'Compagni di gioco';

  @override
  String get editConversationsSoon => 'Modifica delle conversazioni in arrivo';

  @override
  String get searchNameOrMessage => 'Cerca per nome o messaggio…';

  @override
  String get noResults => 'Nessun risultato';

  @override
  String get noMessagesYet => 'Ancora nessun messaggio';

  @override
  String minutesShort(int minutes) {
    return '${minutes}m';
  }

  @override
  String get messageSendFailed =>
      'Messaggio non inviato. Tocca il messaggio per riprovare.';

  @override
  String get online => 'Online';

  @override
  String messageHint(String name) {
    return 'Scrivi a $name…';
  }

  @override
  String get back => 'Indietro';

  @override
  String matchPercentTag(int percent) {
    return '🎾 $percent% match';
  }

  @override
  String get profileWins => 'Vittorie';

  @override
  String get profileLosses => 'Sconfitte';

  @override
  String get profilePlayed => 'Giocate';

  @override
  String get profileWinPct => '% vitt.';

  @override
  String get seeAllReviews => '4,9 · Vedi tutte le recensioni';

  @override
  String get sectionAvailability => 'DISPONIBILITÀ';

  @override
  String get sectionPreferredCourts => 'CAMPI PREFERITI';

  @override
  String get playerSavedSoon => 'Giocatore salvato — in arrivo';

  @override
  String get slotFullDay => 'Tutto';

  @override
  String get slotMorning => 'AM';

  @override
  String get slotAfternoon => 'PM';

  @override
  String get nearbyPlayersTitle => 'Giocatori vicini';

  @override
  String get mapMeMarker => 'Io';

  @override
  String get viewProfile => 'Vedi profilo';

  @override
  String logResultFailed(String reason) {
    return 'Impossibile salvare il risultato: $reason';
  }

  @override
  String get logOpponentLabel => 'AVVERSARIO';

  @override
  String get logGuestPlayer => 'Giocatore non registrato';

  @override
  String get logGuestPhoneHint => 'Numero di telefono (obbligatorio)';

  @override
  String get logGuestNameHint => 'Nome (facoltativo)';

  @override
  String get logYou => 'Tu';

  @override
  String get logOpponentShort => 'Avversario';

  @override
  String logSetN(int n) {
    return 'SET $n';
  }

  @override
  String get logAddSet3 => 'Aggiungi 3º set';

  @override
  String get logWinnerLabel => 'VINCITORE';

  @override
  String get logIWon => 'Ho vinto 🏆';

  @override
  String get logOpponentWon => 'Ha vinto l\'avversario';

  @override
  String get logYouWonMatch => 'Hai vinto questa partita!';

  @override
  String logNameWon(String name) {
    return 'Ha vinto $name';
  }

  @override
  String get change => 'Cambia';

  @override
  String get logSaveResult => 'Salva risultato';

  @override
  String get courtUnspecified => 'Non specificato';

  @override
  String get scheduleTitle => 'Calendario';

  @override
  String get noMatchToday => 'Nessuna partita oggi';

  @override
  String get noMatchTodayHint =>
      'Trova un nuovo avversario o pianifica una sessione';

  @override
  String get findNewMatch => 'Trova una nuova partita';

  @override
  String get playersNearYou => '4 giocatori disponibili vicino a te';

  @override
  String get singlesMatchTitle => 'Partita di singolo';

  @override
  String get doublesMatchTitle => 'Partita di doppio';

  @override
  String matchRequestSentToName(String name) {
    return 'Richiesta di partita inviata a $name!';
  }

  @override
  String get doublesInviteSent => 'Invito al doppio inviato!';

  @override
  String get pickOpponentLabel => 'SCEGLI L\'AVVERSARIO';

  @override
  String get partnerLabel => 'IL TUO COMPAGNO';

  @override
  String get sendMatchRequestButton => 'Invia richiesta di partita 🎾';

  @override
  String get sendInviteButton => 'Invia invito 🎾';

  @override
  String get shareText =>
      'Il risultato della mia partita — Korta gel! 🎾 kortagel.com';

  @override
  String get shareFailed => 'Impossibile condividere. Riprova.';

  @override
  String get matchResultTitle => 'Risultato della partita';

  @override
  String get sharing => 'Condivisione…';

  @override
  String get shareResult => 'Condividi risultato 🎾';

  @override
  String get done => 'Fatto';

  @override
  String get victory => 'Vittoria 🏆';

  @override
  String get defeat => 'Sconfitta';

  @override
  String get errorOwnLobby => 'Questa è la tua partita';

  @override
  String get errorAlreadyRequested =>
      'Hai già chiesto di unirti a questa partita';

  @override
  String get lobbyYours => 'La tua partita';

  @override
  String get lobbyRequested => 'Richiesta inviata';

  @override
  String get errorLobbyQueueFull =>
      'Questa partita ha raggiunto il limite di richieste in attesa. Riprova quando l\'organizzatore ne avrà gestite alcune.';

  @override
  String get errorLobbyFull => 'La partita è al completo.';

  @override
  String get errorLobbyClosed => 'Questa partita non accetta più richieste.';

  @override
  String get lobbyQueueFull => 'Piena per ora';

  @override
  String get lobbyQueueFullHint =>
      'Si libera un posto quando l\'organizzatore risponde';

  @override
  String get lobbyRosterFull => 'Al completo';

  @override
  String get lobbyManage => 'Gestisci';

  @override
  String lobbyCounts(int accepted, int capacity, int pending) {
    return '$accepted/$capacity accettati · $pending in attesa';
  }

  @override
  String get lobbyManageTitle => 'Gestisci partita';

  @override
  String get lobbyPendingSection => 'Richieste in attesa';

  @override
  String get lobbyAcceptedSection => 'Accettati';

  @override
  String get lobbyNoParticipants => 'Ancora nessuna richiesta.';

  @override
  String get lobbyAccept => 'Accetta';

  @override
  String get lobbyDecline => 'Rifiuta';

  @override
  String get lobbyMessage => 'Scrivi';

  @override
  String get lobbyRemove => 'Rimuovi';

  @override
  String get lobbyRemoveTitle => 'Rimuovere il giocatore?';

  @override
  String lobbyRemoveBody(String name) {
    return '$name verrà rimosso dalla partita, la sua partecipazione annullata e riceverà una notifica.';
  }

  @override
  String get lobbyClose => 'Chiudi partita';

  @override
  String get lobbyCloseTitle => 'Chiudere questa partita?';

  @override
  String get lobbyCloseBody =>
      'Niente nuove richieste e quelle in attesa vengono rifiutate. Le partite già accettate restano.';

  @override
  String get lobbyClosedDone => 'Partita chiusa.';

  @override
  String get lobbyRemovedDone => 'Giocatore rimosso dalla partita.';

  @override
  String get lobbyAcceptedDone => 'Richiesta accettata.';

  @override
  String get lobbyDeclinedDone => 'Richiesta rifiutata.';

  @override
  String get lobbyJoined => 'Sei dentro';

  @override
  String get lobbyMatched => 'Abbinato';

  @override
  String lobbyIncomingRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count richieste',
      one: '1 richiesta',
    );
    return '$_temp0';
  }

  @override
  String get lobbyShare => 'Invita';

  @override
  String get lobbyShareInvite => 'Condividi link d\'invito';

  @override
  String lobbyShareText(String sport, String when, String court, String link) {
    return 'Hai voglia di $sport? 🎾 $when · $court\nUnisciti alla partita di Korta gel!: $link';
  }

  @override
  String get lobbyLinkCopied =>
      'Link d\'invito copiato: incollalo su WhatsApp.';

  @override
  String get lobbyLinkTitle => 'Invito alla partita';

  @override
  String lobbyLinkOrganiser(String name) {
    return 'Organizzatore: $name';
  }

  @override
  String get lobbyLinkUnavailable => 'Questa partita non è più aperta';

  @override
  String get lobbyLinkUnavailableHint =>
      'Potrebbe essere stata chiusa o rimossa. Dai un\'occhiata alle altre partite aperte.';

  @override
  String get lobbyLinkBrowse => 'Sfoglia le partite aperte';

  @override
  String get lobbyLinkLoadFailed =>
      'Impossibile caricare la partita. Controlla la connessione e riprova.';

  @override
  String get lobbyLinkRetry => 'Riprova';

  @override
  String get lobbyLinkSignUpToJoin => 'Registrati per partecipare';

  @override
  String get lobbyLinkSignedOutHint =>
      'Crea un account gratuito per partecipare: ci vuole un minuto.';

  @override
  String get requestIncomingLabel => 'Richiesta per te';

  @override
  String get requestSentLabel => 'In attesa di risposta';

  @override
  String matchDetailMessage(String name) {
    return 'Scrivi a $name';
  }

  @override
  String get matchDetailRespondHint =>
      'Accetta o rifiuta dalla scheda Notifiche.';

  @override
  String get signupNameNeedsSurname => 'Inserisci nome e cognome';

  @override
  String get signupSaveFailed => 'Impossibile salvare il profilo, riprova';

  @override
  String get emptyPastHint => 'Le partite concluse appariranno qui';

  @override
  String get installBannerTitle => 'Installa l\'app Korta gel!';

  @override
  String get installBannerBody => 'Aprila con un tocco, come un\'app.';

  @override
  String get installBannerAction => 'Aggiungi';

  @override
  String get installBannerDismiss => 'Chiudi';

  @override
  String get installIosTitle => 'Aggiungi alla schermata Home';

  @override
  String get installIosStep1 => 'Tocca l\'icona Condividi del browser.';

  @override
  String get installIosStep2 =>
      'Scegli “Aggiungi alla schermata Home” dall\'elenco.';

  @override
  String get installIosStep3 => 'Tocca “Aggiungi” in alto a destra.';

  @override
  String get installIosDone => 'Ho capito';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountTitle => 'Eliminare il tuo account?';

  @override
  String get deleteAccountBody =>
      'Profilo, partite, messaggi e notifiche vengono eliminati definitivamente. Le partite in attesa e quelle aperte da te vengono annullate e gli altri giocatori ne sono informati. L\'azione non si può annullare.';

  @override
  String get deleteAccountWord => 'ELIMINA';

  @override
  String deleteAccountTypeHint(String word) {
    return 'Scrivi $word per confermare';
  }

  @override
  String get deleteAccountConfirm => 'Elimina definitivamente il mio account';

  @override
  String get errorDeleteAccount =>
      'Impossibile eliminare l\'account. Riprova; se continua a non funzionare, scrivi a support@kortagel.com.';

  @override
  String get clarityConsentTitle => 'Ci aiuti a migliorare l\'app?';

  @override
  String get clarityConsentBody =>
      'Se acconsenti, Microsoft Clarity registra come tocchi e scorri nell\'app (registrazioni dello schermo, senza audio) così possiamo individuare le schermate poco chiare. Messaggi, email e campi del telefono sono nascosti e le registrazioni non sono collegate al tuo account. I dati vengono elaborati su server Microsoft fuori dalla Turchia. Puoi cambiare idea in qualsiasi momento in Profilo → Privacy e sicurezza.';

  @override
  String get clarityConsentAllow => 'Consenti';

  @override
  String get clarityConsentDecline => 'No, grazie';

  @override
  String get clarityToggleTitle => 'Aiuta a migliorare l\'app';

  @override
  String get clarityToggleSub =>
      'Condividi le registrazioni dello schermo con Microsoft Clarity';

  @override
  String get privacyPolicyLink => 'Leggi l\'informativa sulla privacy';

  @override
  String get courtTypeLabel => 'TIPO DI CAMPO';

  @override
  String get courtTypeOutdoor => 'All\'aperto';

  @override
  String get courtTypeIndoor => 'Coperto';

  @override
  String get courtTypeAny => 'Indifferente';

  @override
  String get courtOutdoorDisplay => 'Campo all\'aperto';

  @override
  String get courtIndoorDisplay => 'Campo coperto';

  @override
  String get pickCourtHint => 'Scegli un campo';

  @override
  String termsConsentLabel(String terms, String privacyPolicy) {
    return 'Ho letto e accetto i $terms e l\'$privacyPolicy.';
  }

  @override
  String get termsConsentTermsLink => 'Termini di utilizzo';

  @override
  String get termsConsentPrivacyLink => 'Informativa sulla privacy';

  @override
  String get termsGateTitle => 'Termini di utilizzo';

  @override
  String get termsGateBody => 'Accetta i termini di utilizzo per continuare.';

  @override
  String get termsGateContinue => 'Continua';

  @override
  String get termsOfUseLink => 'Leggi i termini di utilizzo';

  @override
  String get errorBlocked => 'Questo giocatore non è disponibile.';

  @override
  String get blockUser => 'Blocca';

  @override
  String get unblockUser => 'Sblocca';

  @override
  String blockConfirmTitle(String name) {
    return 'Bloccare $name?';
  }

  @override
  String get blockConfirmBody =>
      'Non potrete più scambiarvi messaggi né richieste di partita e sparirete dalle liste l\'uno dell\'altro. L\'altra persona non riceve alcun avviso.';

  @override
  String blockedToast(String name) {
    return '$name bloccato';
  }

  @override
  String unblockedToast(String name) {
    return '$name sbloccato';
  }

  @override
  String blockedChatBar(String name) {
    return 'Hai bloccato $name';
  }

  @override
  String get blockedUsersTitle => 'Utenti bloccati';

  @override
  String get blockedUsersSub =>
      'Le persone che blocchi non possono scriverti né inviarti richieste';

  @override
  String get blockedUsersEmpty => 'Non hai bloccato nessuno.';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get reportUser => 'Segnala';

  @override
  String get reportMessage => 'Segnala messaggio';

  @override
  String reportSheetTitle(String name) {
    return 'Segnala $name';
  }

  @override
  String get reportSheetSub =>
      'Esaminiamo le segnalazioni entro 24 ore. La persona non saprà chi l\'ha segnalata.';

  @override
  String get reportReasonHarassment => 'Molestie o bullismo';

  @override
  String get reportReasonHate => 'Incitamento all\'odio';

  @override
  String get reportReasonSexual => 'Contenuti sessuali';

  @override
  String get reportReasonSpam => 'Spam o truffa';

  @override
  String get reportReasonFakeProfile => 'Profilo falso';

  @override
  String get reportReasonOther => 'Altro';

  @override
  String get reportDetailsHint => 'Aggiungi dettagli (facoltativo)';

  @override
  String get reportSend => 'Invia segnalazione';

  @override
  String get reportSentToast => 'Grazie, la esamineremo.';

  @override
  String reportAlsoBlockTitle(String name) {
    return 'Bloccare anche $name?';
  }
}
