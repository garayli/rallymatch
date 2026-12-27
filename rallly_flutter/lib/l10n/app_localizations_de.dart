// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Korta gel!';

  @override
  String get sportTennis => 'Tennis';

  @override
  String get sportTennisSub => 'Einzel & Doppel';

  @override
  String get sportPadel => 'Padel';

  @override
  String get sportPadelSub => 'Schlägersport';

  @override
  String get sportBadminton => 'Badminton';

  @override
  String get sportBadmintonSub => 'Halle & Freiplatz';

  @override
  String get sportSquash => 'Squash';

  @override
  String get sportSquashSub => 'Sport im Court';

  @override
  String get skillBeginner => 'Anfänger';

  @override
  String get skillBeginnerSub => 'Unter 1 Jahr – du lernst die Grundlagen';

  @override
  String get skillIntermediate => 'Mittelstufe';

  @override
  String get skillIntermediateSub => '1–4 Jahre – sichere Ballwechsel';

  @override
  String get skillAdvanced => 'Fortgeschritten';

  @override
  String get skillAdvancedSub => 'Wettkampforientiert – starkes Allroundspiel';

  @override
  String get skillExpert => 'Experte';

  @override
  String get skillExpertSub => 'Turnierniveau – Spiel auf Top-Niveau';

  @override
  String get dayMon => 'Mo';

  @override
  String get dayTue => 'Di';

  @override
  String get dayWed => 'Mi';

  @override
  String get dayThu => 'Do';

  @override
  String get dayFri => 'Fr';

  @override
  String get daySat => 'Sa';

  @override
  String get daySun => 'So';

  @override
  String get timeMorning => 'Morgens';

  @override
  String get timeAfternoon => 'Nachmittags';

  @override
  String get timeEvening => 'Abends';

  @override
  String get courtThemeClub => 'Club';

  @override
  String get courtThemeClay => 'Sand';

  @override
  String get courtThemeHard => 'Hartplatz';

  @override
  String get courtThemeGrass => 'Rasen';

  @override
  String get navFindOpponent => 'Gegner';

  @override
  String get navOpenMatches => 'Matches';

  @override
  String get openMatchesTitle => 'Offene Matches';

  @override
  String get openMatchesMine => 'MEINE OFFENEN MATCHES';

  @override
  String get openMatchesOthers => 'WEITERE OFFENE MATCHES';

  @override
  String get openMatchesSport => 'Sport';

  @override
  String get openMatchesDate => 'Datum';

  @override
  String get openMatchesNext7Days => 'Nächste 7 Tage';

  @override
  String get openMatchesSortSoonest => 'Nächster Termin zuerst';

  @override
  String get openMatchesSortMostSpots => 'Meiste freie Plätze';

  @override
  String get openMatchesNoFilterMatch =>
      'Keine offenen Matches passen zu diesen Filtern.';

  @override
  String get openMatchesNoOthers =>
      'Gerade haben keine anderen Spieler offene Matches.';

  @override
  String get openMatchesPlayersFilter => 'Gesuchte Spieler';

  @override
  String get courtFieldLabel => 'Platzname';

  @override
  String get courtFieldHint => 'Namen des Platzes eingeben';

  @override
  String courtDidYouMean(String name) {
    return 'Meintest du $name?';
  }

  @override
  String get openMatchesCityFilter => 'Stadt';

  @override
  String openMatchesMyCity(String city) {
    return 'Meine Stadt ($city)';
  }

  @override
  String get openMatchesAllCities => 'Alle Städte zeigen';

  @override
  String openMatchesNoneInCity(String city) {
    return 'Keine offenen Matches in $city.';
  }

  @override
  String get navMessages => 'Chats';

  @override
  String get navNotifications => 'Hinweise';

  @override
  String get navProfile => 'Profil';

  @override
  String get createMatchFab => 'Match erstellen';

  @override
  String get matchBadgeLabel => 'MATCH';

  @override
  String get requestShort => 'Anfrage';

  @override
  String get profileCompleteTitle => 'Profil vervollständigen';

  @override
  String profilePercentDone(int percent) {
    return '$percent% fertig';
  }

  @override
  String profileMissing(String items) {
    return 'Fehlt: $items';
  }

  @override
  String get missingBio => 'Bio';

  @override
  String get missingAvailability => 'Zeiten';

  @override
  String get missingSport => 'Sportart';

  @override
  String get missingLevel => 'Niveau';

  @override
  String get profileSetSchedule => 'Wochenplan festlegen';

  @override
  String get profileTitle => 'Mein Profil';

  @override
  String get courtThemeTitle => 'Platz-Design';

  @override
  String get courtThemeSubtitle => 'Farbdesign der App wählen';

  @override
  String get courtThemeClubSub => 'Marine & Gold';

  @override
  String get courtThemeClaySub => 'Im Stil von Roland-Garros';

  @override
  String get courtThemeHardSub => 'Im Stil der US Open';

  @override
  String get courtThemeGrassSub => 'Im Stil von Wimbledon';

  @override
  String get languageTitle => 'Sprache';

  @override
  String get languageSubtitle => 'App-Sprache wählen';

  @override
  String get languageName => 'Deutsch';

  @override
  String get photoUploadSoon => 'Foto-Upload folgt bald';

  @override
  String profileNtrpLine(String rating, String level) {
    return '🎾  NTRP $rating — $level';
  }

  @override
  String get profileNtrpUnknown => '🎾  NTRP —';

  @override
  String get editProfile => 'Profil bearbeiten';

  @override
  String get statWins => 'SIEGE';

  @override
  String get statLosses => 'NIEDERL.';

  @override
  String get statPlayed => 'SPIELE';

  @override
  String get statRating => 'WERTUNG';

  @override
  String get uploadScore => 'Ergebnis eintragen';

  @override
  String get scoreRequests => 'Ergebnis-Anfragen';

  @override
  String get myMatchesHeader => 'MEINE MATCHES';

  @override
  String tabUpcomingCount(int count) {
    return 'Geplant ($count)';
  }

  @override
  String tabPastCount(int count) {
    return 'Vergangen ($count)';
  }

  @override
  String tabPendingCount(int count) {
    return 'Offen ($count)';
  }

  @override
  String get emptyUpcoming => 'Keine geplanten Matches';

  @override
  String get emptyPast => 'Keine vergangenen Matches';

  @override
  String get emptyPending => 'Keine offenen Anfragen';

  @override
  String get sectionMyGame => 'MEIN SPIEL';

  @override
  String get reputation => 'Ruf';

  @override
  String get reputationSub => '4,9 Bewertung · 4 Rezensionen';

  @override
  String get achievements => 'Erfolge';

  @override
  String get achievementsSub => '12 von 18 erreicht';

  @override
  String get myResults => 'Meine Ergebnisse';

  @override
  String get myResultsSub => 'Matchverlauf und Resultate';

  @override
  String get logResult => 'Ergebnis eintragen';

  @override
  String get logResultSub => 'Trag dein letztes Match ein';

  @override
  String get sectionAccount => 'KONTO';

  @override
  String get editProfileSub => 'Name, Ort, Bio, Niveau ändern';

  @override
  String get gamePreferences => 'Spielpräferenzen';

  @override
  String get gamePreferencesSub => 'Niveau, Belag, Format';

  @override
  String get gamePreferencesSoon => 'Spielpräferenzen folgen bald';

  @override
  String get availability => 'Verfügbarkeit';

  @override
  String get sectionApp => 'APP';

  @override
  String get notifications => 'Mitteilungen';

  @override
  String get notificationsSub => 'Matchanfragen, Erinnerungen';

  @override
  String get courtThemeOptions => 'Club / Sand / Hartplatz / Rasen';

  @override
  String get privacySecurity => 'Datenschutz & Sicherheit';

  @override
  String get privacySecuritySub => 'Sitzungsaufzeichnung, Datenschutzerklärung';

  @override
  String get sectionAbout => 'INFO';

  @override
  String get termsPrivacy => 'AGB & Datenschutz';

  @override
  String get signOut => 'Abmelden';

  @override
  String get profileLoadingRetry => 'Profil lädt, bitte erneut versuchen';

  @override
  String get profileUpdated => 'Profil aktualisiert';

  @override
  String vsOpponent(String name) {
    return 'vs. $name';
  }

  @override
  String get statusUpcomingUpper => 'GEPLANT';

  @override
  String get statusCompletedUpper => 'BEENDET';

  @override
  String get statusPendingUpper => 'OFFEN';

  @override
  String get statusCancelledUpper => 'ABGESAGT';

  @override
  String get statusConfirmed => 'Bestätigt';

  @override
  String get statusCompleted => 'Beendet';

  @override
  String get statusPending => 'Offen';

  @override
  String get statusCancelled => 'Abgesagt';

  @override
  String get formatDoubles => 'Doppel';

  @override
  String get formatSingles => 'Einzel';

  @override
  String get requestMatch => 'Match anfragen';

  @override
  String get sort => 'Sortieren';

  @override
  String get filter => 'Filtern';

  @override
  String get upcomingMatchesHeader => 'ANSTEHENDE MATCHES';

  @override
  String get seeAll => 'Alle ansehen';

  @override
  String nearbyPlayersHeader(int count) {
    return '$count SPIELER IN DER NÄHE';
  }

  @override
  String get map => 'Karte';

  @override
  String get openLobbiesEmpty =>
      'Gerade keine offenen Matches. Starte eins und lass andere mitspielen.';

  @override
  String get nearbyPlayersEyebrow => 'SPIELER IN DER NÄHE';

  @override
  String playersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spieler warten auf dich',
      one: '1 Spieler wartet auf dich',
    );
    return '$_temp0';
  }

  @override
  String get searchNameOrLocation => 'Nach Name oder Ort suchen…';

  @override
  String winRatePercent(int percent) {
    return '$percent% Siegquote';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Matches',
      one: '1 Match',
    );
    return '$_temp0';
  }

  @override
  String get skillShortBeginner => 'Anf.';

  @override
  String get skillShortIntermediate => 'Mit.';

  @override
  String get skillShortAdvanced => 'Fort.';

  @override
  String get skillShortExpert => 'Exp.';

  @override
  String get tennisBadge => '🎾 TENNIS';

  @override
  String get sortDistance => 'Entfernung';

  @override
  String get sortWins => 'Siege';

  @override
  String get sortSheetSubtitle => 'So werden Spieler sortiert';

  @override
  String get apply => 'Anwenden';

  @override
  String get filterTitle => 'Filter';

  @override
  String get clear => 'Löschen';

  @override
  String get level => 'Niveau';

  @override
  String get distance => 'Entfernung';

  @override
  String get all => 'Alle';

  @override
  String get join => 'Beitreten';

  @override
  String lobbyJoinSent(String sport) {
    return 'Beitrittsanfrage für das $sport-Match gesendet!';
  }

  @override
  String get authErrorRateLimit =>
      'Zu viele Versuche. Bitte warte kurz und versuche es erneut.';

  @override
  String get authErrorGeneric =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get authErrorNoAccount =>
      'Für diese E-Mail gibt es kein Konto. Geh zurück und wähle „Los geht\'s“, um dich zu registrieren.';

  @override
  String get authErrorInvalidEmail =>
      'Bitte gib eine gültige E-Mail-Adresse ein.';

  @override
  String get authErrorCodeInvalidOrExpired =>
      'Der Code ist ungültig oder abgelaufen. Bitte fordere einen neuen an.';

  @override
  String get authErrorInvalidCode =>
      'Ungültiger Code. Bitte versuche es erneut.';

  @override
  String get authErrorResendFailed =>
      'Code konnte nicht gesendet werden. Bitte versuche es erneut.';

  @override
  String get authCreateAccount => 'Konto erstellen';

  @override
  String get authWelcomeBack => 'Willkommen zurück';

  @override
  String get authEmailPromptSignUp =>
      'Gib deine E-Mail-Adresse ein, wir senden dir einen Einmalcode';

  @override
  String get authEmailPromptSignIn =>
      'Wir senden einen Anmeldecode an deine E-Mail-Adresse';

  @override
  String get authEmailLabel => 'E-MAIL-ADRESSE';

  @override
  String get authEmailHint => 'du@beispiel.de';

  @override
  String get authSendCode => 'Code senden';

  @override
  String get authHaveAccount => 'Schon ein Konto? ';

  @override
  String get authNoAccount => 'Noch kein Konto? ';

  @override
  String get authSignIn => 'Anmelden';

  @override
  String get authSignUp => 'Registrieren';

  @override
  String get authCheckEmail => 'Prüf dein Postfach';

  @override
  String get authCodeSentTo =>
      'Wir haben einen 6-stelligen Code an deine E-Mail-Adresse gesendet:\n';

  @override
  String get authVerify => 'Bestätigen';

  @override
  String get authResendCode => 'Code erneut senden';

  @override
  String authResendIn(int seconds) {
    return 'Erneut senden in ${seconds}s';
  }

  @override
  String get landingHeadline => 'Finde deinen Gegner.';

  @override
  String get landingSubtitle => 'Spiel mit Tennisspielern auf deinem Niveau.';

  @override
  String get landingStatPlayers => 'Spieler';

  @override
  String get landingStatMatchRate => 'Match-Quote';

  @override
  String get landingStatRating => 'Bewertung';

  @override
  String get landingGetStarted => 'Los geht\'s';

  @override
  String get landingHaveAccount => 'Anmelden';

  @override
  String landingConsent(String terms, String privacyPolicy) {
    return 'Wenn du fortfährst, akzeptierst du die $terms und bestätigst, dass du die $privacyPolicy gelesen hast.';
  }

  @override
  String get landingPrivacyPolicyLink => 'Datenschutzerklärung';

  @override
  String get landingTermsLink => 'Nutzungsbedingungen';

  @override
  String get signupFinish => 'Fertig – auf geht\'s 🎾';

  @override
  String get signupContinue => 'Weiter';

  @override
  String get signupStep1Title => 'Erzähl uns von dir';

  @override
  String get signupStep1Subtitle => 'Damit Spieler dich finden';

  @override
  String get signupNameLabel => 'VOLLSTÄNDIGER NAME';

  @override
  String get signupNameHint => 'z. B. Alex Morgan';

  @override
  String get signupLocationLabel => 'ORT';

  @override
  String get locationProvince => 'Provinz';

  @override
  String get locationDistrict => 'Bezirk';

  @override
  String get locationSelect => 'Auswählen';

  @override
  String get locationSearchHint => 'Suchen…';

  @override
  String get locationNoResultsHint =>
      'Wähl den Bezirk, nicht den Stadtteil (z. B. Kurtköy → Pendik)';

  @override
  String get locationCountry => 'Land';

  @override
  String get locationCity => 'Stadt';

  @override
  String get locationCityNoResultsHint =>
      'Nicht aufgeführt? Wähl die nächstgrößere Stadt';

  @override
  String get signupStep2Title => 'Welche Sportarten spielst du?';

  @override
  String get signupStep2Subtitle => 'Wähl alles Zutreffende aus';

  @override
  String get signupStep3Title => 'Auf welchem Niveau spielst du?';

  @override
  String get signupStep3Subtitle =>
      'Sei ehrlich – so findest du die besten Matches';

  @override
  String get signupStep4Title => 'Wann hast du meistens Zeit?';

  @override
  String get signupStep4Subtitle => 'Wähl deine üblichen Zeiten';

  @override
  String get signupDaysHeader => 'TAGE';

  @override
  String get signupTimeOfDayHeader => 'TAGESZEIT';

  @override
  String get profileSaveFailed =>
      'Profil konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get editAboutLabel => 'ÜBER MICH';

  @override
  String get editAboutHint => 'Dein Spielstil, Lieblingsplätze…';

  @override
  String get editSportsLabel => 'SPORTARTEN';

  @override
  String get editLevelLabel => 'NIVEAU';

  @override
  String get editDaysLabel => 'VERFÜGBARE TAGE';

  @override
  String get save => 'Speichern';

  @override
  String get createGameQuestion => 'Was möchtest du tun?';

  @override
  String get createGameSubtitle => 'Wähl eine Option und leg los.';

  @override
  String get createGameStartMatch => 'Match starten';

  @override
  String get createGameStartMatchSub =>
      'Verabrede dich mit einem bestimmten Gegner.';

  @override
  String get createGamePublishOpen => 'Offenes Match veröffentlichen';

  @override
  String get createGamePublishOpenSub =>
      'Erstelle einen öffentlichen Termin und warte auf einen Gegner.';

  @override
  String get errorNotSignedIn => 'Du musst angemeldet sein';

  @override
  String get errorRecipientNotRegistered =>
      'Dieser Spieler ist nicht registriert, du kannst ihm nicht schreiben';

  @override
  String get errorMatchUpdateDenied =>
      'Match konnte nicht aktualisiert werden (nicht erlaubt)';

  @override
  String get errorUnknown =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get matchRequestTitle => 'Matchanfrage';

  @override
  String get format => 'Format';

  @override
  String get dateAndTime => 'Datum & Uhrzeit';

  @override
  String get court => 'Platz';

  @override
  String get pastTimeNotAllowed =>
      'Du kannst keine Zeit in der Vergangenheit wählen';

  @override
  String matchRequestSentTo(String name) {
    return 'Matchanfrage an $name gesendet!';
  }

  @override
  String requestFailed(String reason) {
    return 'Anfrage konnte nicht gesendet werden: $reason';
  }

  @override
  String get requestSent => 'Anfrage gesendet ✓';

  @override
  String get sendRequest => 'Anfrage senden 🎾';

  @override
  String get badgeFirstMatch => 'Erstes Match';

  @override
  String get badgeFirstMatchDesc => 'Du hast dein erstes Spiel gespielt';

  @override
  String get badgeWinStreak => 'Siegesserie';

  @override
  String get badgeWinStreakDesc => '3 Siege in Folge';

  @override
  String get badgeFiveStar => '5-Sterne-Spieler';

  @override
  String get badgeFiveStarDesc => 'Durchschnittlich 4,8+ Bewertung';

  @override
  String get badgeSocialButterfly => 'Kontaktfreudig';

  @override
  String get badgeSocialButterflyDesc => 'Mit 10 Spielern vernetzt';

  @override
  String get badgeRegularPlayer => 'Stammspieler';

  @override
  String get badgeRegularPlayerDesc => '10+ Matches gespielt';

  @override
  String get badgeChampion => 'Champion';

  @override
  String get badgeChampionDesc => '25+ Siege';

  @override
  String get badgeQuickReply => 'Schnelle Antwort';

  @override
  String get badgeQuickReplyDesc => 'Innerhalb von 1 Stunde geantwortet';

  @override
  String get badgeExplorer => 'Entdecker';

  @override
  String get badgeExplorerDesc => 'Auf 5 verschiedenen Plätzen gespielt';

  @override
  String get badgeCommunicator => 'Kommunikator';

  @override
  String get badgeCommunicatorDesc => '50 Nachrichten gesendet';

  @override
  String get badgeSharpshooter => 'Scharfschütze';

  @override
  String get badgeSharpshooterDesc => '80%+ Siegquote';

  @override
  String get badgeSharer => 'Teiler';

  @override
  String get badgeSharerDesc => '5 Matchergebnisse geteilt';

  @override
  String get badgeElite => 'Elite';

  @override
  String get badgeEliteDesc => 'Niveau „Fortgeschritten“ erreicht';

  @override
  String get badgeTournamentPro => 'Turnierprofi';

  @override
  String get badgeTournamentProDesc => 'Nimm an einem Turnier teil';

  @override
  String get badgeLegend => 'Legende';

  @override
  String get badgeLegendDesc => '100 Matches gespielt';

  @override
  String get badgeGrandSlam => 'Grand Slam';

  @override
  String get badgeGrandSlamDesc => 'Siege auf 4 verschiedenen Plätzen';

  @override
  String get badgeDoublesKing => 'Doppel-König';

  @override
  String get badgeDoublesKingDesc => '10 Doppel gewonnen';

  @override
  String get badgeAllRounder => 'Allrounder';

  @override
  String get badgeAllRounderDesc => 'Alle 4 Sportarten gespielt';

  @override
  String get badgeRocket => 'Rakete';

  @override
  String get badgeRocketDesc => 'Wertung um 200+ gestiegen';

  @override
  String achievementsEarnedOf(int earned, int total) {
    return '$earned von $total';
  }

  @override
  String get achievementsEarnedLabel => 'Erreichte Erfolge';

  @override
  String get achievementsEarnedHeader => 'ERREICHT';

  @override
  String get achievementsLockedHeader => 'GESPERRT';

  @override
  String get prefMatchRequests => 'Matchanfragen';

  @override
  String get prefMatchRequestsSub => 'Wenn jemand mit dir spielen will';

  @override
  String get prefMatchConfirmations => 'Matchbestätigungen';

  @override
  String get prefMatchConfirmationsSub => 'Wenn eine Anfrage angenommen wird';

  @override
  String get prefMatchReminders => 'Match-Erinnerungen';

  @override
  String get prefMatchRemindersSub => 'Erinnerung vor einem geplanten Match';

  @override
  String get prefMatchCancellations => 'Absage-Hinweise';

  @override
  String get prefMatchCancellationsSub => 'Wenn ein Match abgesagt wird';

  @override
  String get prefMessages => 'Nachrichten';

  @override
  String get prefMessagesSub => 'Neue Nachrichten von anderen Spielern';

  @override
  String get prefNewReviews => 'Neue Bewertungen';

  @override
  String get prefNewReviewsSub => 'Wenn dich jemand bewertet';

  @override
  String get prefResultConfirmed => 'Ergebnis bestätigt';

  @override
  String get prefResultConfirmedSub =>
      'Wenn dein Gegner das Ergebnis bestätigt';

  @override
  String get prefNearbyPlayers => 'Spieler in der Nähe';

  @override
  String get prefNearbyPlayersSub => 'Wenn neue Spieler in deine Gegend kommen';

  @override
  String get prefMarketing => 'App-News & Tipps';

  @override
  String get prefMarketingSub => 'Neue Funktionen und Spieltipps';

  @override
  String get prefSaved => 'Gespeichert ✓';

  @override
  String get prefSectionMatches => 'MATCHES';

  @override
  String get prefSectionSocial => 'SOZIALES';

  @override
  String get prefSectionUpdates => 'NEUIGKEITEN';

  @override
  String get skillAnyLevel => 'Jedes Niveau';

  @override
  String get lobbyCreated =>
      'Offenes Match erstellt! Spieler können jetzt beitreten.';

  @override
  String lobbyCreateFailed(String reason) {
    return 'Match konnte nicht erstellt werden: $reason';
  }

  @override
  String get openLobbyTitle => 'Offenes Match';

  @override
  String get openLobbyPlayersNeeded =>
      'WIE VIELE SPIELER SUCHST DU? (OHNE DICH)';

  @override
  String lobbyPlayersWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spieler gesucht',
      one: '1 Spieler gesucht',
    );
    return '$_temp0';
  }

  @override
  String get openLobbyHeadline => 'Offenen Termin erstellen';

  @override
  String get openLobbySubtitle =>
      'Andere Spieler können anfragen, mitzuspielen';

  @override
  String get openLobbySport => 'SPORTART';

  @override
  String get openLobbyInvitedLevel => 'EINGELADENES NIVEAU';

  @override
  String get openLobbyDateTime => 'DATUM & UHRZEIT';

  @override
  String get pickDate => 'Datum wählen';

  @override
  String get pickTime => 'Uhrzeit wählen';

  @override
  String get openLobbyCourt => 'PLATZ';

  @override
  String get openLobbyNotes => 'NOTIZEN (OPTIONAL)';

  @override
  String get openLobbyNotesHint =>
      'z. B. „Eigene Bälle mitbringen, entspanntes Spiel, Anfänger willkommen“';

  @override
  String get openLobbyPublic => 'Öffentliches Match';

  @override
  String get openLobbyPublicSub => 'Jeder kann anfragen mitzuspielen';

  @override
  String get openLobbyCreateButton => 'Match eröffnen 🎾';

  @override
  String get onboardingGotIt => 'Verstanden!';

  @override
  String get onboardingFind1 =>
      'Finde Spieler auf deinem Niveau und sende Matchanfragen.';

  @override
  String get onboardingFind2 =>
      'Sortiere nach NTRP, Siegquote und Verfügbarkeit.';

  @override
  String get onboardingFind3 => 'Filtern, entdecken, ab auf den Platz.';

  @override
  String get onboardingOpenMatches1 =>
      'Sieh Matches, die noch Spieler suchen, und frag mit einem Tippen an.';

  @override
  String get onboardingOpenMatches2 =>
      'Eröffne dein eigenes Match und lass andere anfragen.';

  @override
  String get onboardingMessages1 =>
      'Schreib deinem Gegner direkt vor und nach dem Match.';

  @override
  String get onboardingMessages2 => 'Alle Unterhaltungen an einem Ort.';

  @override
  String get onboardingMessages3 => 'Platz und Uhrzeit ganz einfach teilen.';

  @override
  String get onboardingNotifications1 =>
      'Eingehende Matchanfragen annehmen oder ablehnen.';

  @override
  String get onboardingNotifications2 =>
      'Hier siehst du Ergebnis-Updates und Erinnerungen.';

  @override
  String get onboardingNotifications3 =>
      'Bleib sofort über alles Wichtige informiert.';

  @override
  String get onboardingProfile1 =>
      'Sieh dir dein NTRP-Niveau, Statistiken und Erfolge an.';

  @override
  String get onboardingProfile2 =>
      'Verfolge hier deinen Matchverlauf und Spielplan.';

  @override
  String get onboardingProfile3 =>
      'Passe Mitteilungen und Kontoeinstellungen an.';

  @override
  String get reviewCommentEmre =>
      'Tolle Ballwechsel, sehr sportlich – auf die Revanche freue ich mich!';

  @override
  String get reviewCommentSelin =>
      'Hervorragende Spielerin, immer pünktlich und sehr fair. Absolut empfehlenswert.';

  @override
  String get reviewCommentZeynep =>
      'Schönes Match, knapp umkämpft. Sehr ehrgeizig, aber immer freundlich.';

  @override
  String get reviewCommentBerk =>
      'Das Match hat mir richtig Spaß gemacht. Gab auch tolle Tipps!';

  @override
  String get reviewTagPunctual => 'Pünktlich';

  @override
  String get reviewTagSporty => 'Sportlich';

  @override
  String get reviewTagGoodComm => 'Gute Kommunikation';

  @override
  String get reviewTagFairPlay => 'Fairplay';

  @override
  String get reviewTagCompetitive => 'Ehrgeizig';

  @override
  String get reviewTagFriendly => 'Freundlich';

  @override
  String get reviewTagHelpful => 'Hilfsbereit';

  @override
  String get reputationMine => 'Mein Ruf';

  @override
  String reputationOf(String name) {
    return 'Ruf von $name';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Rezensionen',
      one: '1 Rezension',
    );
    return '$_temp0';
  }

  @override
  String get resultWon => 'Gewonnen';

  @override
  String get resultLost => 'Verloren';

  @override
  String ratingPoints(String delta) {
    return '$delta Pkt.';
  }

  @override
  String get gamesTitle => 'Matches';

  @override
  String get tabUpcoming => 'Geplant';

  @override
  String get tabPast => 'Vergangen';

  @override
  String get newMatch => 'Neues Match';

  @override
  String get emptyUpcomingHint => 'Plan ein neues Match, um loszulegen';

  @override
  String get message => 'Nachricht';

  @override
  String get notifFilterAll => 'Alle';

  @override
  String get notifFilterMatches => 'Matches';

  @override
  String get notifFilterOther => 'Sonstige';

  @override
  String actionFailed(String reason) {
    return 'Aktion fehlgeschlagen: $reason';
  }

  @override
  String get groupToday => 'Heute';

  @override
  String get groupYesterday => 'Gestern';

  @override
  String get groupThisWeek => 'Diese Woche';

  @override
  String get markAllRead => 'Alle gelesen';

  @override
  String get noNotifications => 'Keine Mitteilungen';

  @override
  String get decline => 'Ablehnen';

  @override
  String get accept => 'Annehmen';

  @override
  String get dispute => 'Anfechten';

  @override
  String get confirm => 'Bestätigen';

  @override
  String minutesAgo(int minutes) {
    return 'vor $minutes Min.';
  }

  @override
  String hoursAgo(int hours) {
    return 'vor $hours Std.';
  }

  @override
  String get inboxFilterUnread => 'Ungelesen';

  @override
  String get inboxFilterMatchPartners => 'Matchpartner';

  @override
  String get editConversationsSoon => 'Chats bearbeiten folgt bald';

  @override
  String get searchNameOrMessage => 'Nach Name oder Nachricht suchen…';

  @override
  String get noResults => 'Keine Ergebnisse gefunden';

  @override
  String get noMessagesYet => 'Noch keine Nachrichten';

  @override
  String minutesShort(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get messageSendFailed =>
      'Nachricht konnte nicht gesendet werden. Tippe darauf, um es erneut zu versuchen.';

  @override
  String get online => 'Online';

  @override
  String messageHint(String name) {
    return 'Nachricht an $name…';
  }

  @override
  String get back => 'Zurück';

  @override
  String matchPercentTag(int percent) {
    return '🎾 $percent% Match';
  }

  @override
  String get profileWins => 'Siege';

  @override
  String get profileLosses => 'Niederlagen';

  @override
  String get profilePlayed => 'Spiele';

  @override
  String get profileWinPct => 'Sieg %';

  @override
  String get seeAllReviews => '4,9 · Alle Rezensionen';

  @override
  String get sectionAvailability => 'VERFÜGBARKEIT';

  @override
  String get sectionPreferredCourts => 'LIEBLINGSPLÄTZE';

  @override
  String get playerSavedSoon => 'Spieler gespeichert – folgt bald';

  @override
  String get slotFullDay => 'Ganztägig';

  @override
  String get slotMorning => 'Vorm.';

  @override
  String get slotAfternoon => 'Nachm.';

  @override
  String get nearbyPlayersTitle => 'Spieler in der Nähe';

  @override
  String get mapMeMarker => 'Ich';

  @override
  String get viewProfile => 'Profil ansehen';

  @override
  String logResultFailed(String reason) {
    return 'Ergebnis konnte nicht gespeichert werden: $reason';
  }

  @override
  String get logOpponentLabel => 'GEGNER';

  @override
  String get logGuestPlayer => 'Nicht registrierter Spieler';

  @override
  String get logGuestPhoneHint => 'Telefonnummer (erforderlich)';

  @override
  String get logGuestNameHint => 'Name (optional)';

  @override
  String get logYou => 'Du';

  @override
  String get logOpponentShort => 'Gegner';

  @override
  String logSetN(int n) {
    return 'SATZ $n';
  }

  @override
  String get logAddSet3 => '3. Satz hinzufügen';

  @override
  String get logWinnerLabel => 'SIEGER';

  @override
  String get logIWon => 'Ich habe gewonnen 🏆';

  @override
  String get logOpponentWon => 'Gegner hat gewonnen';

  @override
  String get logYouWonMatch => 'Du hast dieses Match gewonnen!';

  @override
  String logNameWon(String name) {
    return '$name hat gewonnen';
  }

  @override
  String get change => 'Ändern';

  @override
  String get logSaveResult => 'Ergebnis speichern';

  @override
  String get courtUnspecified => 'Nicht angegeben';

  @override
  String get scheduleTitle => 'Spielplan';

  @override
  String get noMatchToday => 'Heute keine Matches';

  @override
  String get noMatchTodayHint =>
      'Finde einen neuen Gegner oder plan eine Session';

  @override
  String get findNewMatch => 'Neues Match finden';

  @override
  String get playersNearYou => '4 Spieler in deiner Nähe verfügbar';

  @override
  String get singlesMatchTitle => 'Einzel-Match';

  @override
  String get doublesMatchTitle => 'Doppel-Match';

  @override
  String matchRequestSentToName(String name) {
    return 'Matchanfrage an $name gesendet!';
  }

  @override
  String get doublesInviteSent => 'Doppel-Einladung gesendet!';

  @override
  String get pickOpponentLabel => 'GEGNER WÄHLEN';

  @override
  String get partnerLabel => 'DEIN PARTNER';

  @override
  String get sendMatchRequestButton => 'Matchanfrage senden 🎾';

  @override
  String get sendInviteButton => 'Einladung senden 🎾';

  @override
  String get shareText => 'Mein Matchergebnis — Korta gel! 🎾 kortagel.com';

  @override
  String get shareFailed => 'Teilen nicht möglich. Bitte versuche es erneut.';

  @override
  String get matchResultTitle => 'Matchergebnis';

  @override
  String get sharing => 'Wird geteilt…';

  @override
  String get shareResult => 'Ergebnis teilen 🎾';

  @override
  String get done => 'Fertig';

  @override
  String get victory => 'Sieg 🏆';

  @override
  String get defeat => 'Niederlage';

  @override
  String get errorOwnLobby => 'Das ist dein eigenes Match';

  @override
  String get errorAlreadyRequested =>
      'Du hast bereits angefragt, diesem Match beizutreten';

  @override
  String get lobbyYours => 'Dein Match';

  @override
  String get lobbyRequested => 'Anfrage gesendet';

  @override
  String get errorLobbyQueueFull =>
      'Dieses Match hat das Limit an wartenden Anfragen erreicht. Versuch es erneut, sobald der Organisator einige beantwortet hat.';

  @override
  String get errorLobbyFull => 'Dieses Match ist voll besetzt.';

  @override
  String get errorLobbyClosed => 'Dieses Match nimmt keine Anfragen mehr an.';

  @override
  String get lobbyQueueFull => 'Vorerst voll';

  @override
  String get lobbyQueueFullHint =>
      'Ein Platz wird frei, wenn der Organisator antwortet';

  @override
  String get lobbyRosterFull => 'Voll besetzt';

  @override
  String get lobbyManage => 'Verwalten';

  @override
  String lobbyCounts(int accepted, int capacity, int pending) {
    return '$accepted/$capacity angenommen · $pending wartend';
  }

  @override
  String get lobbyManageTitle => 'Match verwalten';

  @override
  String get lobbyPendingSection => 'Wartende Anfragen';

  @override
  String get lobbyAcceptedSection => 'Angenommen';

  @override
  String get lobbyNoParticipants => 'Noch keine Anfragen.';

  @override
  String get lobbyAccept => 'Annehmen';

  @override
  String get lobbyDecline => 'Ablehnen';

  @override
  String get lobbyMessage => 'Nachricht';

  @override
  String get lobbyRemove => 'Entfernen';

  @override
  String get lobbyRemoveTitle => 'Spieler entfernen?';

  @override
  String lobbyRemoveBody(String name) {
    return '$name wird entfernt, die Teilnahme wird abgesagt und die Person wird benachrichtigt.';
  }

  @override
  String get lobbyClose => 'Match schließen';

  @override
  String get lobbyCloseTitle => 'Dieses Match schließen?';

  @override
  String get lobbyCloseBody =>
      'Keine neuen Anfragen, wartende Anfragen werden abgelehnt. Bereits angenommene Matches bleiben bestehen.';

  @override
  String get lobbyClosedDone => 'Match geschlossen.';

  @override
  String get lobbyRemovedDone => 'Spieler aus dem Match entfernt.';

  @override
  String get lobbyAcceptedDone => 'Anfrage angenommen.';

  @override
  String get lobbyDeclinedDone => 'Anfrage abgelehnt.';

  @override
  String get lobbyJoined => 'Du bist dabei';

  @override
  String get lobbyMatched => 'Gematcht';

  @override
  String lobbyIncomingRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Anfragen',
      one: '1 Anfrage',
    );
    return '$_temp0';
  }

  @override
  String get lobbyShare => 'Einladen';

  @override
  String get lobbyShareInvite => 'Einladungslink teilen';

  @override
  String lobbyShareText(String sport, String when, String court, String link) {
    return 'Lust auf $sport? 🎾 $when · $court\nKomm zum Korta gel!-Match: $link';
  }

  @override
  String get lobbyLinkCopied =>
      'Einladungslink kopiert – füg ihn in WhatsApp ein.';

  @override
  String get lobbyLinkTitle => 'Match-Einladung';

  @override
  String lobbyLinkOrganiser(String name) {
    return 'Organisator: $name';
  }

  @override
  String get lobbyLinkUnavailable => 'Dieses Match ist nicht mehr offen';

  @override
  String get lobbyLinkUnavailableHint =>
      'Es wurde vielleicht geschlossen oder entfernt. Schau dir die anderen offenen Matches an.';

  @override
  String get lobbyLinkBrowse => 'Offene Matches ansehen';

  @override
  String get lobbyLinkLoadFailed =>
      'Match konnte nicht geladen werden. Prüf deine Verbindung und versuche es erneut.';

  @override
  String get lobbyLinkRetry => 'Erneut versuchen';

  @override
  String get lobbyLinkSignUpToJoin => 'Registrieren und beitreten';

  @override
  String get lobbyLinkSignedOutHint =>
      'Erstell ein kostenloses Konto, um beizutreten – das dauert nur eine Minute.';

  @override
  String get requestIncomingLabel => 'Anfrage für dich';

  @override
  String get requestSentLabel => 'Warte auf Antwort';

  @override
  String matchDetailMessage(String name) {
    return 'Nachricht an $name';
  }

  @override
  String get matchDetailRespondHint =>
      'Nimm an oder lehne ab im Tab „Hinweise“.';

  @override
  String get signupNameNeedsSurname => 'Gib Vor- und Nachnamen ein';

  @override
  String get signupSaveFailed =>
      'Profil konnte nicht gespeichert werden, bitte versuche es erneut';

  @override
  String get emptyPastHint => 'Beendete Matches erscheinen hier';

  @override
  String get installBannerTitle => 'Installiere die Korta gel!-App';

  @override
  String get installBannerBody => 'Mit einem Tipp öffnen, wie eine App.';

  @override
  String get installBannerAction => 'Hinzufügen';

  @override
  String get installBannerDismiss => 'Schließen';

  @override
  String get installIosTitle => 'Zum Home-Bildschirm';

  @override
  String get installIosStep1 => 'Tippe auf das Teilen-Symbol deines Browsers.';

  @override
  String get installIosStep2 => 'Wähl „Zum Home-Bildschirm“ in der Liste.';

  @override
  String get installIosStep3 => 'Tippe oben rechts auf „Hinzufügen“.';

  @override
  String get installIosDone => 'Verstanden';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountTitle => 'Konto löschen?';

  @override
  String get deleteAccountBody =>
      'Dein Profil, deine Matches, Nachrichten und Mitteilungen werden dauerhaft gelöscht. Deine ausstehenden und offenen Matches werden abgesagt, und die anderen Spieler werden informiert. Das kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccountWord => 'LÖSCHEN';

  @override
  String deleteAccountTypeHint(String word) {
    return 'Gib $word zur Bestätigung ein';
  }

  @override
  String get deleteAccountConfirm => 'Mein Konto endgültig löschen';

  @override
  String get errorDeleteAccount =>
      'Konto konnte nicht gelöscht werden. Bitte versuche es erneut; falls es weiter fehlschlägt, schreib an support@kortagel.com.';

  @override
  String get clarityConsentTitle => 'Hilf uns, die App zu verbessern?';

  @override
  String get clarityConsentBody =>
      'Wenn du zustimmst, zeichnet Microsoft Clarity auf, wie du in der App tippst und scrollst (Bildschirmaufnahmen, ohne Ton), damit wir verwirrende Screens erkennen. Nachrichten-, E-Mail- und Telefonfelder werden ausgeblendet, und die Aufnahmen sind nicht mit deinem Konto verknüpft. Die Daten werden auf Microsoft-Servern außerhalb der Türkei verarbeitet. Du kannst das jederzeit unter Profil → Datenschutz & Sicherheit ändern.';

  @override
  String get clarityConsentAllow => 'Erlauben';

  @override
  String get clarityConsentDecline => 'Nein danke';

  @override
  String get clarityToggleTitle => 'App verbessern helfen';

  @override
  String get clarityToggleSub =>
      'Bildschirmaufnahmen mit Microsoft Clarity teilen';

  @override
  String get privacyPolicyLink => 'Datenschutzerklärung lesen';

  @override
  String get courtTypeLabel => 'PLATZART';

  @override
  String get courtTypeOutdoor => 'Draußen';

  @override
  String get courtTypeIndoor => 'Halle';

  @override
  String get courtTypeAny => 'Egal';

  @override
  String get courtOutdoorDisplay => 'Außenplatz';

  @override
  String get courtIndoorDisplay => 'Hallenplatz';

  @override
  String get pickCourtHint => 'Platz wählen';

  @override
  String termsConsentLabel(String terms, String privacyPolicy) {
    return 'Ich habe die $terms und die $privacyPolicy gelesen und akzeptiere sie.';
  }

  @override
  String get termsConsentTermsLink => 'Nutzungsbedingungen';

  @override
  String get termsConsentPrivacyLink => 'Datenschutzerklärung';

  @override
  String get termsGateTitle => 'Nutzungsbedingungen';

  @override
  String get termsGateBody =>
      'Bitte akzeptiere die Nutzungsbedingungen, um fortzufahren.';

  @override
  String get termsGateContinue => 'Weiter';

  @override
  String get termsOfUseLink => 'Nutzungsbedingungen lesen';

  @override
  String get errorBlocked => 'Dieser Spieler ist nicht verfügbar.';

  @override
  String get blockUser => 'Blockieren';

  @override
  String get unblockUser => 'Blockierung aufheben';

  @override
  String blockConfirmTitle(String name) {
    return '$name blockieren?';
  }

  @override
  String get blockConfirmBody =>
      'Ihr könnt euch keine Nachrichten oder Spielanfragen mehr senden und verschwindet aus den Listen des anderen. Die Person wird nicht benachrichtigt.';

  @override
  String blockedToast(String name) {
    return '$name blockiert';
  }

  @override
  String unblockedToast(String name) {
    return 'Blockierung von $name aufgehoben';
  }

  @override
  String blockedChatBar(String name) {
    return 'Du hast $name blockiert';
  }

  @override
  String get blockedUsersTitle => 'Blockierte Nutzer';

  @override
  String get blockedUsersSub =>
      'Blockierte Personen können dir keine Nachrichten oder Anfragen senden';

  @override
  String get blockedUsersEmpty => 'Du hast niemanden blockiert.';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get reportUser => 'Melden';

  @override
  String get reportMessage => 'Nachricht melden';

  @override
  String reportSheetTitle(String name) {
    return '$name melden';
  }

  @override
  String get reportSheetSub =>
      'Wir prüfen Meldungen innerhalb von 24 Stunden. Die Person erfährt nicht, wer sie gemeldet hat.';

  @override
  String get reportReasonHarassment => 'Belästigung oder Mobbing';

  @override
  String get reportReasonHate => 'Hassrede';

  @override
  String get reportReasonSexual => 'Sexuelle Inhalte';

  @override
  String get reportReasonSpam => 'Spam oder Betrug';

  @override
  String get reportReasonFakeProfile => 'Gefälschtes Profil';

  @override
  String get reportReasonOther => 'Etwas anderes';

  @override
  String get reportDetailsHint => 'Details hinzufügen (optional)';

  @override
  String get reportSend => 'Meldung senden';

  @override
  String get reportSentToast => 'Danke, wir prüfen das.';

  @override
  String reportAlsoBlockTitle(String name) {
    return '$name auch blockieren?';
  }
}
