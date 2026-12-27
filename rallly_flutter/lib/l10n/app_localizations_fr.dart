// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Korta gel!';

  @override
  String get sportTennis => 'Tennis';

  @override
  String get sportTennisSub => 'Simple & double';

  @override
  String get sportPadel => 'Padel';

  @override
  String get sportPadelSub => 'Sport de raquette';

  @override
  String get sportBadminton => 'Badminton';

  @override
  String get sportBadmintonSub => 'Salle & extérieur';

  @override
  String get sportSquash => 'Squash';

  @override
  String get sportSquashSub => 'Sport en salle';

  @override
  String get skillBeginner => 'Débutant';

  @override
  String get skillBeginnerSub => 'Moins d\'un an — vous apprenez les bases';

  @override
  String get skillIntermediate => 'Intermédiaire';

  @override
  String get skillIntermediateSub => '1 à 4 ans — échanges réguliers';

  @override
  String get skillAdvanced => 'Avancé';

  @override
  String get skillAdvancedSub => 'Compétiteur — jeu complet et solide';

  @override
  String get skillExpert => 'Expert';

  @override
  String get skillExpertSub => 'Niveau tournoi — jeu de haut niveau';

  @override
  String get dayMon => 'Lun';

  @override
  String get dayTue => 'Mar';

  @override
  String get dayWed => 'Mer';

  @override
  String get dayThu => 'Jeu';

  @override
  String get dayFri => 'Ven';

  @override
  String get daySat => 'Sam';

  @override
  String get daySun => 'Dim';

  @override
  String get timeMorning => 'Matin';

  @override
  String get timeAfternoon => 'Après-midi';

  @override
  String get timeEvening => 'Soir';

  @override
  String get courtThemeClub => 'Club';

  @override
  String get courtThemeClay => 'Terre battue';

  @override
  String get courtThemeHard => 'Dur';

  @override
  String get courtThemeGrass => 'Gazon';

  @override
  String get navFindOpponent => 'Adversaires';

  @override
  String get navOpenMatches => 'Matchs';

  @override
  String get openMatchesTitle => 'Matchs ouverts';

  @override
  String get openMatchesMine => 'MES MATCHS OUVERTS';

  @override
  String get openMatchesOthers => 'AUTRES MATCHS OUVERTS';

  @override
  String get openMatchesSport => 'Sport';

  @override
  String get openMatchesDate => 'Date';

  @override
  String get openMatchesNext7Days => '7 prochains jours';

  @override
  String get openMatchesSortSoonest => 'Les plus proches';

  @override
  String get openMatchesSortMostSpots => 'Le plus de places';

  @override
  String get openMatchesNoFilterMatch =>
      'Aucun match ouvert ne correspond à ces filtres.';

  @override
  String get openMatchesNoOthers =>
      'Aucun autre joueur n\'a de match ouvert pour l\'instant.';

  @override
  String get openMatchesPlayersFilter => 'Joueurs recherchés';

  @override
  String get courtFieldLabel => 'Nom du court';

  @override
  String get courtFieldHint => 'Saisir le nom du court';

  @override
  String courtDidYouMean(String name) {
    return 'Vouliez-vous dire $name ?';
  }

  @override
  String get openMatchesCityFilter => 'Ville';

  @override
  String openMatchesMyCity(String city) {
    return 'Ma ville ($city)';
  }

  @override
  String get openMatchesAllCities => 'Voir toutes les villes';

  @override
  String openMatchesNoneInCity(String city) {
    return 'Aucun match ouvert à $city.';
  }

  @override
  String get navMessages => 'Messages';

  @override
  String get navNotifications => 'Alertes';

  @override
  String get navProfile => 'Profil';

  @override
  String get createMatchFab => 'Créer un match';

  @override
  String get matchBadgeLabel => 'MATCH';

  @override
  String get requestShort => 'Demande';

  @override
  String get profileCompleteTitle => 'Complétez votre profil';

  @override
  String profilePercentDone(int percent) {
    return '$percent % complété';
  }

  @override
  String profileMissing(String items) {
    return 'Manque : $items';
  }

  @override
  String get missingBio => 'bio';

  @override
  String get missingAvailability => 'disponibilités';

  @override
  String get missingSport => 'sport';

  @override
  String get missingLevel => 'niveau';

  @override
  String get profileSetSchedule => 'Définissez votre planning hebdo';

  @override
  String get profileTitle => 'Mon profil';

  @override
  String get courtThemeTitle => 'Thème du court';

  @override
  String get courtThemeSubtitle => 'Choisissez les couleurs de l\'app';

  @override
  String get courtThemeClubSub => 'Bleu marine & or';

  @override
  String get courtThemeClaySub => 'Style Roland-Garros';

  @override
  String get courtThemeHardSub => 'Style US Open';

  @override
  String get courtThemeGrassSub => 'Style Wimbledon';

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageSubtitle => 'Choisissez la langue de l\'app';

  @override
  String get languageName => 'Français';

  @override
  String get photoUploadSoon => 'Ajout de photo bientôt disponible';

  @override
  String profileNtrpLine(String rating, String level) {
    return '🎾  NTRP $rating — $level';
  }

  @override
  String get profileNtrpUnknown => '🎾  NTRP —';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get statWins => 'VICT.';

  @override
  String get statLosses => 'DÉFAITES';

  @override
  String get statPlayed => 'JOUÉS';

  @override
  String get statRating => 'CLASSEMENT';

  @override
  String get uploadScore => 'Saisir le score';

  @override
  String get scoreRequests => 'Demandes de score';

  @override
  String get myMatchesHeader => 'MES MATCHS';

  @override
  String tabUpcomingCount(int count) {
    return 'À venir ($count)';
  }

  @override
  String tabPastCount(int count) {
    return 'Passés ($count)';
  }

  @override
  String tabPendingCount(int count) {
    return 'En attente ($count)';
  }

  @override
  String get emptyUpcoming => 'Aucun match à venir';

  @override
  String get emptyPast => 'Aucun match passé';

  @override
  String get emptyPending => 'Aucune demande en attente';

  @override
  String get sectionMyGame => 'MON JEU';

  @override
  String get reputation => 'Réputation';

  @override
  String get reputationSub => 'Note de 4,9 · 4 avis';

  @override
  String get achievements => 'Succès';

  @override
  String get achievementsSub => '12 sur 18 obtenus';

  @override
  String get myResults => 'Mes résultats';

  @override
  String get myResultsSub => 'Historique des matchs et scores';

  @override
  String get logResult => 'Saisir un résultat';

  @override
  String get logResultSub => 'Enregistrez votre dernier match';

  @override
  String get sectionAccount => 'COMPTE';

  @override
  String get editProfileSub => 'Modifier nom, lieu, bio, niveau';

  @override
  String get gamePreferences => 'Préférences de jeu';

  @override
  String get gamePreferencesSub => 'Niveau, surface, format';

  @override
  String get gamePreferencesSoon => 'Préférences de jeu bientôt disponibles';

  @override
  String get availability => 'Disponibilités';

  @override
  String get sectionApp => 'APPLICATION';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsSub => 'Demandes de match, rappels';

  @override
  String get courtThemeOptions => 'Club / Terre battue / Dur / Gazon';

  @override
  String get privacySecurity => 'Confidentialité & sécurité';

  @override
  String get privacySecuritySub =>
      'Enregistrement de session, politique de confidentialité';

  @override
  String get sectionAbout => 'À PROPOS';

  @override
  String get termsPrivacy => 'Conditions & confidentialité';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get profileLoadingRetry => 'Chargement du profil, réessayez';

  @override
  String get profileUpdated => 'Profil mis à jour';

  @override
  String vsOpponent(String name) {
    return 'vs $name';
  }

  @override
  String get statusUpcomingUpper => 'À VENIR';

  @override
  String get statusCompletedUpper => 'TERMINÉ';

  @override
  String get statusPendingUpper => 'EN ATTENTE';

  @override
  String get statusCancelledUpper => 'ANNULÉ';

  @override
  String get statusConfirmed => 'Confirmé';

  @override
  String get statusCompleted => 'Terminé';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusCancelled => 'Annulé';

  @override
  String get formatDoubles => 'Double';

  @override
  String get formatSingles => 'Simple';

  @override
  String get requestMatch => 'Demander un match';

  @override
  String get sort => 'Trier';

  @override
  String get filter => 'Filtrer';

  @override
  String get upcomingMatchesHeader => 'MATCHS À VENIR';

  @override
  String get seeAll => 'Voir tout';

  @override
  String nearbyPlayersHeader(int count) {
    return '$count JOUEURS À PROXIMITÉ';
  }

  @override
  String get map => 'Carte';

  @override
  String get openLobbiesEmpty =>
      'Aucun match ouvert pour l\'instant. Lancez-en un, les joueurs pourront rejoindre.';

  @override
  String get nearbyPlayersEyebrow => 'JOUEURS À PROXIMITÉ';

  @override
  String playersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count joueurs vous attendent',
      one: '1 joueur vous attend',
    );
    return '$_temp0';
  }

  @override
  String get searchNameOrLocation => 'Rechercher par nom ou lieu…';

  @override
  String winRatePercent(int percent) {
    return '$percent % de victoires';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matchs',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String get skillShortBeginner => 'Déb.';

  @override
  String get skillShortIntermediate => 'Int.';

  @override
  String get skillShortAdvanced => 'Avc.';

  @override
  String get skillShortExpert => 'Exp.';

  @override
  String get tennisBadge => '🎾 TENNIS';

  @override
  String get sortDistance => 'Distance';

  @override
  String get sortWins => 'Victoires';

  @override
  String get sortSheetSubtitle => 'Comment trier les joueurs';

  @override
  String get apply => 'Appliquer';

  @override
  String get filterTitle => 'Filtres';

  @override
  String get clear => 'Effacer';

  @override
  String get level => 'Niveau';

  @override
  String get distance => 'Distance';

  @override
  String get all => 'Tous';

  @override
  String get join => 'Rejoindre';

  @override
  String lobbyJoinSent(String sport) {
    return 'Demande envoyée pour le match de $sport !';
  }

  @override
  String get authErrorRateLimit =>
      'Trop de tentatives. Patientez un peu et réessayez.';

  @override
  String get authErrorGeneric => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get authErrorNoAccount =>
      'Aucun compte pour cet e-mail. Revenez en arrière et choisissez « Commencer » pour vous inscrire.';

  @override
  String get authErrorInvalidEmail =>
      'Veuillez saisir une adresse e-mail valide.';

  @override
  String get authErrorCodeInvalidOrExpired =>
      'Le code est invalide ou a expiré. Veuillez en demander un nouveau.';

  @override
  String get authErrorInvalidCode => 'Code invalide. Veuillez réessayer.';

  @override
  String get authErrorResendFailed =>
      'Impossible d\'envoyer le code. Veuillez réessayer.';

  @override
  String get authCreateAccount => 'Créer un compte';

  @override
  String get authWelcomeBack => 'Bon retour';

  @override
  String get authEmailPromptSignUp =>
      'Saisissez votre adresse e-mail, nous vous enverrons un code à usage unique';

  @override
  String get authEmailPromptSignIn =>
      'Nous enverrons un code de connexion à votre adresse e-mail';

  @override
  String get authEmailLabel => 'ADRESSE E-MAIL';

  @override
  String get authEmailHint => 'vous@exemple.fr';

  @override
  String get authSendCode => 'Envoyer le code';

  @override
  String get authHaveAccount => 'Déjà un compte ? ';

  @override
  String get authNoAccount => 'Pas encore de compte ? ';

  @override
  String get authSignIn => 'Se connecter';

  @override
  String get authSignUp => 'S\'inscrire';

  @override
  String get authCheckEmail => 'Vérifiez vos e-mails';

  @override
  String get authCodeSentTo =>
      'Nous avons envoyé un code à 6 chiffres à votre adresse e-mail :\n';

  @override
  String get authVerify => 'Valider';

  @override
  String get authResendCode => 'Renvoyer le code';

  @override
  String authResendIn(int seconds) {
    return 'Renvoyer dans $seconds s';
  }

  @override
  String get landingHeadline => 'Trouvez votre adversaire.';

  @override
  String get landingSubtitle =>
      'Jouez avec des joueurs de tennis de votre niveau.';

  @override
  String get landingStatPlayers => 'Joueurs';

  @override
  String get landingStatMatchRate => 'Taux de match';

  @override
  String get landingStatRating => 'Note';

  @override
  String get landingGetStarted => 'Commencer';

  @override
  String get landingHaveAccount => 'Se connecter';

  @override
  String landingConsent(String terms, String privacyPolicy) {
    return 'En continuant, vous acceptez nos $terms et confirmez avoir lu notre $privacyPolicy.';
  }

  @override
  String get landingPrivacyPolicyLink => 'Politique de confidentialité';

  @override
  String get landingTermsLink => 'Conditions d\'utilisation';

  @override
  String get signupFinish => 'Terminer — On joue 🎾';

  @override
  String get signupContinue => 'Continuer';

  @override
  String get signupStep1Title => 'Parlez-nous de vous';

  @override
  String get signupStep1Subtitle => 'Aidez les joueurs à vous trouver';

  @override
  String get signupNameLabel => 'NOM COMPLET';

  @override
  String get signupNameHint => 'ex. Alex Morgan';

  @override
  String get signupLocationLabel => 'LIEU';

  @override
  String get locationProvince => 'Province';

  @override
  String get locationDistrict => 'District';

  @override
  String get locationSelect => 'Choisir';

  @override
  String get locationSearchHint => 'Rechercher…';

  @override
  String get locationNoResultsHint =>
      'Choisissez le district, pas le quartier (ex. Kurtköy → Pendik)';

  @override
  String get locationCountry => 'Pays';

  @override
  String get locationCity => 'Ville';

  @override
  String get locationCityNoResultsHint =>
      'Introuvable ? Choisissez la grande ville la plus proche';

  @override
  String get signupStep2Title => 'Quels sports pratiquez-vous ?';

  @override
  String get signupStep2Subtitle => 'Sélectionnez tout ce qui s\'applique';

  @override
  String get signupStep3Title => 'Quel est votre niveau ?';

  @override
  String get signupStep3Subtitle =>
      'Soyez honnête — cela aide à trouver les meilleurs matchs';

  @override
  String get signupStep4Title => 'Quand êtes-vous disponible ?';

  @override
  String get signupStep4Subtitle => 'Choisissez vos créneaux habituels';

  @override
  String get signupDaysHeader => 'JOURS';

  @override
  String get signupTimeOfDayHeader => 'MOMENT DE LA JOURNÉE';

  @override
  String get profileSaveFailed =>
      'Impossible d\'enregistrer votre profil. Veuillez réessayer.';

  @override
  String get editAboutLabel => 'À PROPOS DE MOI';

  @override
  String get editAboutHint => 'Votre style de jeu, vos courts préférés…';

  @override
  String get editSportsLabel => 'SPORTS';

  @override
  String get editLevelLabel => 'NIVEAU';

  @override
  String get editDaysLabel => 'JOURS DISPONIBLES';

  @override
  String get save => 'Enregistrer';

  @override
  String get createGameQuestion => 'Que souhaitez-vous faire ?';

  @override
  String get createGameSubtitle => 'Choisissez une option pour commencer.';

  @override
  String get createGameStartMatch => 'Lancer un match';

  @override
  String get createGameStartMatchSub =>
      'Fixez un rendez-vous avec un adversaire précis.';

  @override
  String get createGamePublishOpen => 'Publier un match ouvert';

  @override
  String get createGamePublishOpenSub =>
      'Créez un créneau public et attendez un adversaire.';

  @override
  String get errorNotSignedIn => 'Vous devez être connecté';

  @override
  String get errorRecipientNotRegistered =>
      'Ce joueur n\'est pas inscrit, vous ne pouvez pas lui écrire';

  @override
  String get errorMatchUpdateDenied =>
      'Impossible de modifier le match (non autorisé)';

  @override
  String get errorUnknown => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get matchRequestTitle => 'Demande de match';

  @override
  String get format => 'Format';

  @override
  String get dateAndTime => 'Date et heure';

  @override
  String get court => 'Court';

  @override
  String get pastTimeNotAllowed =>
      'Vous ne pouvez pas choisir une heure passée';

  @override
  String matchRequestSentTo(String name) {
    return 'Demande de match envoyée à $name !';
  }

  @override
  String requestFailed(String reason) {
    return 'Impossible d\'envoyer la demande : $reason';
  }

  @override
  String get requestSent => 'Demande envoyée ✓';

  @override
  String get sendRequest => 'Envoyer la demande 🎾';

  @override
  String get badgeFirstMatch => 'Premier match';

  @override
  String get badgeFirstMatchDesc => 'Vous avez joué votre premier match';

  @override
  String get badgeWinStreak => 'Série victorieuse';

  @override
  String get badgeWinStreakDesc => '3 victoires d\'affilée';

  @override
  String get badgeFiveStar => 'Joueur 5 étoiles';

  @override
  String get badgeFiveStarDesc => 'Note moyenne de 4,8+';

  @override
  String get badgeSocialButterfly => 'Sociable';

  @override
  String get badgeSocialButterflyDesc => 'En contact avec 10 joueurs';

  @override
  String get badgeRegularPlayer => 'Joueur régulier';

  @override
  String get badgeRegularPlayerDesc => 'Plus de 10 matchs joués';

  @override
  String get badgeChampion => 'Champion';

  @override
  String get badgeChampionDesc => 'Plus de 25 victoires';

  @override
  String get badgeQuickReply => 'Réponse rapide';

  @override
  String get badgeQuickReplyDesc => 'Réponse en moins d\'1 heure';

  @override
  String get badgeExplorer => 'Explorateur';

  @override
  String get badgeExplorerDesc => 'Joué sur 5 courts différents';

  @override
  String get badgeCommunicator => 'Communicant';

  @override
  String get badgeCommunicatorDesc => '50 messages envoyés';

  @override
  String get badgeSharpshooter => 'Tireur d\'élite';

  @override
  String get badgeSharpshooterDesc => 'Plus de 80 % de victoires';

  @override
  String get badgeSharer => 'Partageur';

  @override
  String get badgeSharerDesc => '5 résultats de match partagés';

  @override
  String get badgeElite => 'Élite';

  @override
  String get badgeEliteDesc => 'Niveau Avancé atteint';

  @override
  String get badgeTournamentPro => 'Pro des tournois';

  @override
  String get badgeTournamentProDesc => 'Participez à un tournoi';

  @override
  String get badgeLegend => 'Légende';

  @override
  String get badgeLegendDesc => '100 matchs joués';

  @override
  String get badgeGrandSlam => 'Grand Chelem';

  @override
  String get badgeGrandSlamDesc => 'Gagnez sur 4 courts différents';

  @override
  String get badgeDoublesKing => 'Roi du double';

  @override
  String get badgeDoublesKingDesc => '10 matchs de double gagnés';

  @override
  String get badgeAllRounder => 'Polyvalent';

  @override
  String get badgeAllRounderDesc => 'Joué aux 4 sports';

  @override
  String get badgeRocket => 'Fusée';

  @override
  String get badgeRocketDesc => 'Classement en hausse de 200+';

  @override
  String achievementsEarnedOf(int earned, int total) {
    return '$earned sur $total';
  }

  @override
  String get achievementsEarnedLabel => 'Succès obtenus';

  @override
  String get achievementsEarnedHeader => 'OBTENUS';

  @override
  String get achievementsLockedHeader => 'VERROUILLÉS';

  @override
  String get prefMatchRequests => 'Demandes de match';

  @override
  String get prefMatchRequestsSub => 'Quand quelqu\'un veut jouer avec vous';

  @override
  String get prefMatchConfirmations => 'Confirmations de match';

  @override
  String get prefMatchConfirmationsSub => 'Quand une demande est acceptée';

  @override
  String get prefMatchReminders => 'Rappels de match';

  @override
  String get prefMatchRemindersSub => 'Rappel avant un match prévu';

  @override
  String get prefMatchCancellations => 'Alertes d\'annulation';

  @override
  String get prefMatchCancellationsSub => 'Quand un match est annulé';

  @override
  String get prefMessages => 'Messages';

  @override
  String get prefMessagesSub => 'Nouveaux messages d\'autres joueurs';

  @override
  String get prefNewReviews => 'Nouveaux avis';

  @override
  String get prefNewReviewsSub => 'Quand quelqu\'un vous évalue';

  @override
  String get prefResultConfirmed => 'Résultat confirmé';

  @override
  String get prefResultConfirmedSub =>
      'Quand votre adversaire confirme le résultat';

  @override
  String get prefNearbyPlayers => 'Joueurs à proximité';

  @override
  String get prefNearbyPlayersSub =>
      'Quand de nouveaux joueurs arrivent près de chez vous';

  @override
  String get prefMarketing => 'Actus & conseils';

  @override
  String get prefMarketingSub => 'Nouveautés et conseils de jeu';

  @override
  String get prefSaved => 'Enregistré ✓';

  @override
  String get prefSectionMatches => 'MATCHS';

  @override
  String get prefSectionSocial => 'SOCIAL';

  @override
  String get prefSectionUpdates => 'NOUVEAUTÉS';

  @override
  String get skillAnyLevel => 'Tous niveaux';

  @override
  String get lobbyCreated =>
      'Match ouvert créé ! Les joueurs peuvent maintenant le rejoindre.';

  @override
  String lobbyCreateFailed(String reason) {
    return 'Impossible de créer le match : $reason';
  }

  @override
  String get openLobbyTitle => 'Match ouvert';

  @override
  String get openLobbyPlayersNeeded =>
      'COMBIEN DE JOUEURS CHERCHEZ-VOUS ? (SANS VOUS)';

  @override
  String lobbyPlayersWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count joueurs recherchés',
      one: '1 joueur recherché',
    );
    return '$_temp0';
  }

  @override
  String get openLobbyHeadline => 'Créez un créneau ouvert';

  @override
  String get openLobbySubtitle =>
      'D\'autres joueurs peuvent demander à rejoindre votre session';

  @override
  String get openLobbySport => 'SPORT';

  @override
  String get openLobbyInvitedLevel => 'NIVEAU INVITÉ';

  @override
  String get openLobbyDateTime => 'DATE ET HEURE';

  @override
  String get pickDate => 'Choisir une date';

  @override
  String get pickTime => 'Choisir une heure';

  @override
  String get openLobbyCourt => 'COURT';

  @override
  String get openLobbyNotes => 'NOTES (FACULTATIF)';

  @override
  String get openLobbyNotesHint =>
      'ex. « Apportez vos balles, partie détendue, débutants bienvenus »';

  @override
  String get openLobbyPublic => 'Match public';

  @override
  String get openLobbyPublicSub => 'Tout le monde peut demander à rejoindre';

  @override
  String get openLobbyCreateButton => 'Ouvrir le match 🎾';

  @override
  String get onboardingGotIt => 'Compris !';

  @override
  String get onboardingFind1 =>
      'Trouvez des joueurs à votre niveau et envoyez des demandes de match.';

  @override
  String get onboardingFind2 =>
      'Triez par NTRP, taux de victoire et disponibilités.';

  @override
  String get onboardingFind3 => 'Filtrez, explorez, direction le court.';

  @override
  String get onboardingOpenMatches1 =>
      'Voyez les matchs qui cherchent des joueurs et demandez à rejoindre en un geste.';

  @override
  String get onboardingOpenMatches2 =>
      'Ouvrez votre propre match et laissez les joueurs demander à rejoindre.';

  @override
  String get onboardingMessages1 =>
      'Écrivez directement à votre adversaire avant et après le match.';

  @override
  String get onboardingMessages2 =>
      'Retrouvez toutes vos conversations au même endroit.';

  @override
  String get onboardingMessages3 =>
      'Partagez facilement le court et l\'horaire.';

  @override
  String get onboardingNotifications1 =>
      'Acceptez ou refusez les demandes de match reçues.';

  @override
  String get onboardingNotifications2 =>
      'Retrouvez ici les scores et les rappels.';

  @override
  String get onboardingNotifications3 =>
      'Restez informé de tout ce qui compte, instantanément.';

  @override
  String get onboardingProfile1 =>
      'Consultez votre niveau NTRP, vos stats et vos succès.';

  @override
  String get onboardingProfile2 =>
      'Suivez ici votre historique et votre planning.';

  @override
  String get onboardingProfile3 =>
      'Gérez vos notifications et les réglages du compte.';

  @override
  String get reviewCommentEmre =>
      'Super échanges, très sportif — vivement la revanche !';

  @override
  String get reviewCommentSelin =>
      'Excellente joueuse, toujours à l\'heure et très fair-play. Je recommande vivement.';

  @override
  String get reviewCommentZeynep =>
      'Beau match, très disputé. Très compétitif mais toujours sympa.';

  @override
  String get reviewCommentBerk =>
      'J\'ai vraiment apprécié ce match. Il m\'a aussi donné de super conseils !';

  @override
  String get reviewTagPunctual => 'Ponctuel';

  @override
  String get reviewTagSporty => 'Sportif';

  @override
  String get reviewTagGoodComm => 'Bonne communication';

  @override
  String get reviewTagFairPlay => 'Fair-play';

  @override
  String get reviewTagCompetitive => 'Compétitif';

  @override
  String get reviewTagFriendly => 'Sympa';

  @override
  String get reviewTagHelpful => 'Serviable';

  @override
  String get reputationMine => 'Ma réputation';

  @override
  String reputationOf(String name) {
    return 'Réputation de $name';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
      zero: '0 avis',
    );
    return '$_temp0';
  }

  @override
  String get resultWon => 'Gagné';

  @override
  String get resultLost => 'Perdu';

  @override
  String ratingPoints(String delta) {
    return '$delta pts';
  }

  @override
  String get gamesTitle => 'Matchs';

  @override
  String get tabUpcoming => 'À venir';

  @override
  String get tabPast => 'Passés';

  @override
  String get newMatch => 'Nouveau match';

  @override
  String get emptyUpcomingHint => 'Planifiez un match pour commencer';

  @override
  String get message => 'Message';

  @override
  String get notifFilterAll => 'Toutes';

  @override
  String get notifFilterMatches => 'Matchs';

  @override
  String get notifFilterOther => 'Autres';

  @override
  String actionFailed(String reason) {
    return 'Échec de l\'action : $reason';
  }

  @override
  String get groupToday => 'Aujourd\'hui';

  @override
  String get groupYesterday => 'Hier';

  @override
  String get groupThisWeek => 'Cette semaine';

  @override
  String get markAllRead => 'Tout marquer lu';

  @override
  String get noNotifications => 'Aucune notification';

  @override
  String get decline => 'Refuser';

  @override
  String get accept => 'Accepter';

  @override
  String get dispute => 'Contester';

  @override
  String get confirm => 'Confirmer';

  @override
  String minutesAgo(int minutes) {
    return 'il y a $minutes min';
  }

  @override
  String hoursAgo(int hours) {
    return 'il y a $hours h';
  }

  @override
  String get inboxFilterUnread => 'Non lus';

  @override
  String get inboxFilterMatchPartners => 'Partenaires';

  @override
  String get editConversationsSoon =>
      'Modification des conversations bientôt disponible';

  @override
  String get searchNameOrMessage => 'Rechercher par nom ou message…';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get noMessagesYet => 'Aucun message pour l\'instant';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get messageSendFailed =>
      'Le message n\'a pas pu être envoyé. Touchez-le pour réessayer.';

  @override
  String get online => 'En ligne';

  @override
  String messageHint(String name) {
    return 'Écrire à $name…';
  }

  @override
  String get back => 'Retour';

  @override
  String matchPercentTag(int percent) {
    return '🎾 $percent % de match';
  }

  @override
  String get profileWins => 'Victoires';

  @override
  String get profileLosses => 'Défaites';

  @override
  String get profilePlayed => 'Joués';

  @override
  String get profileWinPct => 'Vict. %';

  @override
  String get seeAllReviews => '4,9 · Voir tous les avis';

  @override
  String get sectionAvailability => 'DISPONIBILITÉS';

  @override
  String get sectionPreferredCourts => 'COURTS PRÉFÉRÉS';

  @override
  String get playerSavedSoon => 'Joueur enregistré — bientôt disponible';

  @override
  String get slotFullDay => 'Journée';

  @override
  String get slotMorning => 'Matin';

  @override
  String get slotAfternoon => 'Ap.-m.';

  @override
  String get nearbyPlayersTitle => 'Joueurs à proximité';

  @override
  String get mapMeMarker => 'Moi';

  @override
  String get viewProfile => 'Voir le profil';

  @override
  String logResultFailed(String reason) {
    return 'Impossible d\'enregistrer le résultat : $reason';
  }

  @override
  String get logOpponentLabel => 'ADVERSAIRE';

  @override
  String get logGuestPlayer => 'Joueur non inscrit';

  @override
  String get logGuestPhoneHint => 'Numéro de téléphone (obligatoire)';

  @override
  String get logGuestNameHint => 'Nom (facultatif)';

  @override
  String get logYou => 'Vous';

  @override
  String get logOpponentShort => 'Adversaire';

  @override
  String logSetN(int n) {
    return 'SET $n';
  }

  @override
  String get logAddSet3 => 'Ajouter un 3e set';

  @override
  String get logWinnerLabel => 'VAINQUEUR';

  @override
  String get logIWon => 'J\'ai gagné 🏆';

  @override
  String get logOpponentWon => 'L\'adversaire a gagné';

  @override
  String get logYouWonMatch => 'Vous avez gagné ce match !';

  @override
  String logNameWon(String name) {
    return '$name a gagné';
  }

  @override
  String get change => 'Modifier';

  @override
  String get logSaveResult => 'Enregistrer le résultat';

  @override
  String get courtUnspecified => 'Non précisé';

  @override
  String get scheduleTitle => 'Planning';

  @override
  String get noMatchToday => 'Aucun match aujourd\'hui';

  @override
  String get noMatchTodayHint =>
      'Trouvez un nouvel adversaire ou planifiez une session';

  @override
  String get findNewMatch => 'Trouver un match';

  @override
  String get playersNearYou => '4 joueurs disponibles près de chez vous';

  @override
  String get singlesMatchTitle => 'Match en simple';

  @override
  String get doublesMatchTitle => 'Match en double';

  @override
  String matchRequestSentToName(String name) {
    return 'Demande de match envoyée à $name !';
  }

  @override
  String get doublesInviteSent => 'Invitation au double envoyée !';

  @override
  String get pickOpponentLabel => 'CHOISIR UN ADVERSAIRE';

  @override
  String get partnerLabel => 'VOTRE PARTENAIRE';

  @override
  String get sendMatchRequestButton => 'Envoyer la demande 🎾';

  @override
  String get sendInviteButton => 'Envoyer l\'invitation 🎾';

  @override
  String get shareText => 'Mon résultat de match — Korta gel! 🎾 kortagel.com';

  @override
  String get shareFailed => 'Partage impossible. Veuillez réessayer.';

  @override
  String get matchResultTitle => 'Résultat du match';

  @override
  String get sharing => 'Partage…';

  @override
  String get shareResult => 'Partager le résultat 🎾';

  @override
  String get done => 'Terminé';

  @override
  String get victory => 'Victoire 🏆';

  @override
  String get defeat => 'Défaite';

  @override
  String get errorOwnLobby => 'C\'est votre propre match';

  @override
  String get errorAlreadyRequested =>
      'Vous avez déjà demandé à rejoindre ce match';

  @override
  String get lobbyYours => 'Votre match';

  @override
  String get lobbyRequested => 'Demande envoyée';

  @override
  String get errorLobbyQueueFull =>
      'Ce match a atteint sa limite de demandes en attente. Réessayez quand l\'organisateur en aura traité quelques-unes.';

  @override
  String get errorLobbyFull => 'Ce match est complet.';

  @override
  String get errorLobbyClosed => 'Ce match n\'accepte plus de demandes.';

  @override
  String get lobbyQueueFull => 'Complet pour l\'instant';

  @override
  String get lobbyQueueFullHint =>
      'Une place se libère quand l\'organisateur répond';

  @override
  String get lobbyRosterFull => 'Complet';

  @override
  String get lobbyManage => 'Gérer';

  @override
  String lobbyCounts(int accepted, int capacity, int pending) {
    return '$accepted/$capacity acceptés · $pending en attente';
  }

  @override
  String get lobbyManageTitle => 'Gérer le match';

  @override
  String get lobbyPendingSection => 'Demandes en attente';

  @override
  String get lobbyAcceptedSection => 'Acceptés';

  @override
  String get lobbyNoParticipants => 'Aucune demande pour l\'instant.';

  @override
  String get lobbyAccept => 'Accepter';

  @override
  String get lobbyDecline => 'Refuser';

  @override
  String get lobbyMessage => 'Message';

  @override
  String get lobbyRemove => 'Retirer';

  @override
  String get lobbyRemoveTitle => 'Retirer ce joueur ?';

  @override
  String lobbyRemoveBody(String name) {
    return '$name sera retiré du match, sa participation sera annulée et il en sera informé.';
  }

  @override
  String get lobbyClose => 'Fermer le match';

  @override
  String get lobbyCloseTitle => 'Fermer ce match ?';

  @override
  String get lobbyCloseBody =>
      'Plus de nouvelles demandes, et les demandes en attente sont refusées. Les matchs déjà acceptés sont conservés.';

  @override
  String get lobbyClosedDone => 'Match fermé.';

  @override
  String get lobbyRemovedDone => 'Joueur retiré du match.';

  @override
  String get lobbyAcceptedDone => 'Demande acceptée.';

  @override
  String get lobbyDeclinedDone => 'Demande refusée.';

  @override
  String get lobbyJoined => 'Vous en êtes';

  @override
  String get lobbyMatched => 'Match trouvé';

  @override
  String lobbyIncomingRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes',
      one: '1 demande',
    );
    return '$_temp0';
  }

  @override
  String get lobbyShare => 'Inviter';

  @override
  String get lobbyShareInvite => 'Partager le lien d\'invitation';

  @override
  String lobbyShareText(String sport, String when, String court, String link) {
    return 'Un petit $sport ? 🎾 $when · $court\nRejoignez le match Korta gel! : $link';
  }

  @override
  String get lobbyLinkCopied =>
      'Lien d\'invitation copié — collez-le dans WhatsApp.';

  @override
  String get lobbyLinkTitle => 'Invitation au match';

  @override
  String lobbyLinkOrganiser(String name) {
    return 'Organisateur : $name';
  }

  @override
  String get lobbyLinkUnavailable => 'Ce match n\'est plus ouvert';

  @override
  String get lobbyLinkUnavailableHint =>
      'Il a peut-être été fermé ou supprimé. Jetez un œil aux autres matchs ouverts.';

  @override
  String get lobbyLinkBrowse => 'Voir les matchs ouverts';

  @override
  String get lobbyLinkLoadFailed =>
      'Impossible de charger le match. Vérifiez votre connexion et réessayez.';

  @override
  String get lobbyLinkRetry => 'Réessayer';

  @override
  String get lobbyLinkSignUpToJoin => 'Inscrivez-vous pour rejoindre';

  @override
  String get lobbyLinkSignedOutHint =>
      'Créez un compte gratuit pour rejoindre — ça prend une minute.';

  @override
  String get requestIncomingLabel => 'Demande pour vous';

  @override
  String get requestSentLabel => 'En attente de réponse';

  @override
  String matchDetailMessage(String name) {
    return 'Écrire à $name';
  }

  @override
  String get matchDetailRespondHint =>
      'Acceptez ou refusez depuis l\'onglet Alertes.';

  @override
  String get signupNameNeedsSurname => 'Saisissez votre prénom et votre nom';

  @override
  String get signupSaveFailed =>
      'Impossible d\'enregistrer votre profil, veuillez réessayer';

  @override
  String get emptyPastHint => 'Les matchs terminés apparaîtront ici';

  @override
  String get installBannerTitle => 'Installez l\'app Korta gel!';

  @override
  String get installBannerBody => 'Ouvrez-la d\'un geste, comme une appli.';

  @override
  String get installBannerAction => 'Ajouter';

  @override
  String get installBannerDismiss => 'Fermer';

  @override
  String get installIosTitle => 'Sur l\'écran d\'accueil';

  @override
  String get installIosStep1 =>
      'Touchez l\'icône Partager de votre navigateur.';

  @override
  String get installIosStep2 =>
      'Choisissez « Sur l\'écran d\'accueil » dans la liste.';

  @override
  String get installIosStep3 => 'Touchez « Ajouter » en haut à droite.';

  @override
  String get installIosDone => 'Compris';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountTitle => 'Supprimer votre compte ?';

  @override
  String get deleteAccountBody =>
      'Votre profil, vos matchs, messages et notifications sont supprimés définitivement. Vos matchs en attente et ceux que vous avez ouverts sont annulés, et les autres joueurs en sont informés. Cette action est irréversible.';

  @override
  String get deleteAccountWord => 'SUPPRIMER';

  @override
  String deleteAccountTypeHint(String word) {
    return 'Saisissez $word pour confirmer';
  }

  @override
  String get deleteAccountConfirm => 'Supprimer définitivement mon compte';

  @override
  String get errorDeleteAccount =>
      'Impossible de supprimer le compte. Veuillez réessayer ; si le problème persiste, écrivez à support@kortagel.com.';

  @override
  String get clarityConsentTitle => 'Nous aider à améliorer l\'app ?';

  @override
  String get clarityConsentBody =>
      'Si vous acceptez, Microsoft Clarity enregistre la façon dont vous touchez et faites défiler l\'écran dans l\'app (enregistrements d\'écran, sans son) afin que nous repérions les écrans confus. Les champs de messages, d\'e-mail et de téléphone sont masqués, et les enregistrements ne sont pas liés à votre compte. Les données sont traitées sur des serveurs Microsoft hors de Turquie. Vous pouvez changer cela à tout moment dans Profil → Confidentialité & sécurité.';

  @override
  String get clarityConsentAllow => 'Autoriser';

  @override
  String get clarityConsentDecline => 'Non merci';

  @override
  String get clarityToggleTitle => 'Aider à améliorer l\'app';

  @override
  String get clarityToggleSub =>
      'Partager des enregistrements d\'écran avec Microsoft Clarity';

  @override
  String get privacyPolicyLink => 'Lire la politique de confidentialité';

  @override
  String get courtTypeLabel => 'TYPE DE COURT';

  @override
  String get courtTypeOutdoor => 'Extérieur';

  @override
  String get courtTypeIndoor => 'Couvert';

  @override
  String get courtTypeAny => 'Peu importe';

  @override
  String get courtOutdoorDisplay => 'Court extérieur';

  @override
  String get courtIndoorDisplay => 'Court couvert';

  @override
  String get pickCourtHint => 'Choisir un court';

  @override
  String termsConsentLabel(String terms, String privacyPolicy) {
    return 'J\'ai lu et j\'accepte les $terms et la $privacyPolicy.';
  }

  @override
  String get termsConsentTermsLink => 'Conditions d\'utilisation';

  @override
  String get termsConsentPrivacyLink => 'Politique de confidentialité';

  @override
  String get termsGateTitle => 'Conditions d\'utilisation';

  @override
  String get termsGateBody =>
      'Veuillez accepter les conditions d\'utilisation pour continuer.';

  @override
  String get termsGateContinue => 'Continuer';

  @override
  String get termsOfUseLink => 'Lire les conditions d\'utilisation';

  @override
  String get errorBlocked => 'Ce joueur n\'est pas disponible.';

  @override
  String get blockUser => 'Bloquer';

  @override
  String get unblockUser => 'Débloquer';

  @override
  String blockConfirmTitle(String name) {
    return 'Bloquer $name ?';
  }

  @override
  String get blockConfirmBody =>
      'Vous ne pourrez plus vous envoyer de messages ni de demandes de match, et vous disparaîtrez des listes l\'un de l\'autre. La personne n\'est pas prévenue.';

  @override
  String blockedToast(String name) {
    return '$name bloqué(e)';
  }

  @override
  String unblockedToast(String name) {
    return '$name débloqué(e)';
  }

  @override
  String blockedChatBar(String name) {
    return 'Vous avez bloqué $name';
  }

  @override
  String get blockedUsersTitle => 'Utilisateurs bloqués';

  @override
  String get blockedUsersSub =>
      'Les personnes bloquées ne peuvent pas vous écrire ni vous envoyer de demandes';

  @override
  String get blockedUsersEmpty => 'Vous n\'avez bloqué personne.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get reportUser => 'Signaler';

  @override
  String get reportMessage => 'Signaler le message';

  @override
  String reportSheetTitle(String name) {
    return 'Signaler $name';
  }

  @override
  String get reportSheetSub =>
      'Nous examinons les signalements sous 24 heures. La personne ne saura pas qui l\'a signalée.';

  @override
  String get reportReasonHarassment => 'Harcèlement ou intimidation';

  @override
  String get reportReasonHate => 'Discours haineux';

  @override
  String get reportReasonSexual => 'Contenu sexuel';

  @override
  String get reportReasonSpam => 'Spam ou arnaque';

  @override
  String get reportReasonFakeProfile => 'Faux profil';

  @override
  String get reportReasonOther => 'Autre chose';

  @override
  String get reportDetailsHint => 'Ajouter des détails (facultatif)';

  @override
  String get reportSend => 'Envoyer le signalement';

  @override
  String get reportSentToast => 'Merci, nous allons l\'examiner.';

  @override
  String reportAlsoBlockTitle(String name) {
    return 'Bloquer aussi $name ?';
  }
}
