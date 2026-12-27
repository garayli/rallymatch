// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Korta gel!';

  @override
  String get sportTennis => 'Теннис';

  @override
  String get sportTennisSub => 'Одиночка и пары';

  @override
  String get sportPadel => 'Падел';

  @override
  String get sportPadelSub => 'Ракеточный спорт';

  @override
  String get sportBadminton => 'Бадминтон';

  @override
  String get sportBadmintonSub => 'В зале и на улице';

  @override
  String get sportSquash => 'Сквош';

  @override
  String get sportSquashSub => 'Спорт на корте';

  @override
  String get skillBeginner => 'Новичок';

  @override
  String get skillBeginnerSub => 'Меньше года — осваиваете основы';

  @override
  String get skillIntermediate => 'Средний';

  @override
  String get skillIntermediateSub => '1–4 года — уверенно играете розыгрыши';

  @override
  String get skillAdvanced => 'Продвинутый';

  @override
  String get skillAdvancedSub => 'Соревновательный — сильная игра во всём';

  @override
  String get skillExpert => 'Эксперт';

  @override
  String get skillExpertSub => 'Турнирный уровень — игра высшего класса';

  @override
  String get dayMon => 'Пн';

  @override
  String get dayTue => 'Вт';

  @override
  String get dayWed => 'Ср';

  @override
  String get dayThu => 'Чт';

  @override
  String get dayFri => 'Пт';

  @override
  String get daySat => 'Сб';

  @override
  String get daySun => 'Вс';

  @override
  String get timeMorning => 'Утро';

  @override
  String get timeAfternoon => 'День';

  @override
  String get timeEvening => 'Вечер';

  @override
  String get courtThemeClub => 'Клуб';

  @override
  String get courtThemeClay => 'Грунт';

  @override
  String get courtThemeHard => 'Хард';

  @override
  String get courtThemeGrass => 'Трава';

  @override
  String get navFindOpponent => 'Соперник';

  @override
  String get navOpenMatches => 'Матчи';

  @override
  String get openMatchesTitle => 'Открытые матчи';

  @override
  String get openMatchesMine => 'МОИ ОТКРЫТЫЕ МАТЧИ';

  @override
  String get openMatchesOthers => 'ДРУГИЕ ОТКРЫТЫЕ МАТЧИ';

  @override
  String get openMatchesSport => 'Спорт';

  @override
  String get openMatchesDate => 'Дата';

  @override
  String get openMatchesNext7Days => 'Ближайшие 7 дней';

  @override
  String get openMatchesSortSoonest => 'Сначала ближайшие';

  @override
  String get openMatchesSortMostSpots => 'Больше свободных мест';

  @override
  String get openMatchesNoFilterMatch =>
      'Нет открытых матчей с такими фильтрами.';

  @override
  String get openMatchesNoOthers =>
      'Сейчас у других игроков нет открытых матчей.';

  @override
  String get openMatchesPlayersFilter => 'Нужно игроков';

  @override
  String get courtFieldLabel => 'Название корта';

  @override
  String get courtFieldHint => 'Введите название корта';

  @override
  String courtDidYouMean(String name) {
    return 'Возможно, вы имели в виду $name?';
  }

  @override
  String get openMatchesCityFilter => 'Город';

  @override
  String openMatchesMyCity(String city) {
    return 'Мой город ($city)';
  }

  @override
  String get openMatchesAllCities => 'Показать все города';

  @override
  String openMatchesNoneInCity(String city) {
    return 'Нет открытых матчей: $city.';
  }

  @override
  String get navMessages => 'Чаты';

  @override
  String get navNotifications => 'Уведомл.';

  @override
  String get navProfile => 'Профиль';

  @override
  String get createMatchFab => 'Создать матч';

  @override
  String get matchBadgeLabel => 'МАТЧ';

  @override
  String get requestShort => 'Заявка';

  @override
  String get profileCompleteTitle => 'Заполните профиль';

  @override
  String profilePercentDone(int percent) {
    return 'Заполнено на $percent%';
  }

  @override
  String profileMissing(String items) {
    return 'Не хватает: $items';
  }

  @override
  String get missingBio => 'о себе';

  @override
  String get missingAvailability => 'расписания';

  @override
  String get missingSport => 'вида спорта';

  @override
  String get missingLevel => 'уровня';

  @override
  String get profileSetSchedule => 'Укажите расписание на неделю';

  @override
  String get profileTitle => 'Мой профиль';

  @override
  String get courtThemeTitle => 'Тема корта';

  @override
  String get courtThemeSubtitle => 'Выберите цветовую тему приложения';

  @override
  String get courtThemeClubSub => 'Синий и золотой';

  @override
  String get courtThemeClaySub => 'Стиль Ролан Гаррос';

  @override
  String get courtThemeHardSub => 'Стиль US Open';

  @override
  String get courtThemeGrassSub => 'Стиль Уимблдона';

  @override
  String get languageTitle => 'Язык';

  @override
  String get languageSubtitle => 'Выберите язык приложения';

  @override
  String get languageName => 'Русский';

  @override
  String get photoUploadSoon => 'Загрузка фото скоро появится';

  @override
  String profileNtrpLine(String rating, String level) {
    return '🎾  NTRP $rating — $level';
  }

  @override
  String get profileNtrpUnknown => '🎾  NTRP —';

  @override
  String get editProfile => 'Изменить профиль';

  @override
  String get statWins => 'ПОБЕДЫ';

  @override
  String get statLosses => 'ПОРАЖ.';

  @override
  String get statPlayed => 'МАТЧИ';

  @override
  String get statRating => 'РЕЙТИНГ';

  @override
  String get uploadScore => 'Внести счёт';

  @override
  String get scoreRequests => 'Запросы счёта';

  @override
  String get myMatchesHeader => 'МОИ МАТЧИ';

  @override
  String tabUpcomingCount(int count) {
    return 'Скоро ($count)';
  }

  @override
  String tabPastCount(int count) {
    return 'Прошли ($count)';
  }

  @override
  String tabPendingCount(int count) {
    return 'Ждут ($count)';
  }

  @override
  String get emptyUpcoming => 'Нет предстоящих матчей';

  @override
  String get emptyPast => 'Нет прошедших матчей';

  @override
  String get emptyPending => 'Нет ожидающих заявок';

  @override
  String get sectionMyGame => 'МОЯ ИГРА';

  @override
  String get reputation => 'Репутация';

  @override
  String get reputationSub => 'Оценка 4,9 · 4 отзыва';

  @override
  String get achievements => 'Достижения';

  @override
  String get achievementsSub => '12 из 18 получено';

  @override
  String get myResults => 'Мои результаты';

  @override
  String get myResultsSub => 'История матчей и счёт';

  @override
  String get logResult => 'Внести результат';

  @override
  String get logResultSub => 'Запишите свой последний матч';

  @override
  String get sectionAccount => 'АККАУНТ';

  @override
  String get editProfileSub => 'Имя, город, о себе, уровень';

  @override
  String get gamePreferences => 'Предпочтения в игре';

  @override
  String get gamePreferencesSub => 'Уровень, покрытие, формат';

  @override
  String get gamePreferencesSoon => 'Предпочтения в игре скоро появятся';

  @override
  String get availability => 'Расписание';

  @override
  String get sectionApp => 'ПРИЛОЖЕНИЕ';

  @override
  String get notifications => 'Уведомления';

  @override
  String get notificationsSub => 'Заявки на матч, напоминания';

  @override
  String get courtThemeOptions => 'Клуб / Грунт / Хард / Трава';

  @override
  String get privacySecurity => 'Конфиденциальность и безопасность';

  @override
  String get privacySecuritySub => 'Запись сеанса, политика конфиденциальности';

  @override
  String get sectionAbout => 'О ПРИЛОЖЕНИИ';

  @override
  String get termsPrivacy => 'Условия и конфиденциальность';

  @override
  String get signOut => 'Выйти';

  @override
  String get profileLoadingRetry => 'Профиль загружается, попробуйте ещё раз';

  @override
  String get profileUpdated => 'Профиль обновлён';

  @override
  String vsOpponent(String name) {
    return 'против $name';
  }

  @override
  String get statusUpcomingUpper => 'СКОРО';

  @override
  String get statusCompletedUpper => 'ЗАВЕРШЁН';

  @override
  String get statusPendingUpper => 'ОЖИДАЕТ';

  @override
  String get statusCancelledUpper => 'ОТМЕНЁН';

  @override
  String get statusConfirmed => 'Подтверждён';

  @override
  String get statusCompleted => 'Завершён';

  @override
  String get statusPending => 'Ожидает';

  @override
  String get statusCancelled => 'Отменён';

  @override
  String get formatDoubles => 'Пары';

  @override
  String get formatSingles => 'Одиночка';

  @override
  String get requestMatch => 'Позвать на матч';

  @override
  String get sort => 'Сортировка';

  @override
  String get filter => 'Фильтр';

  @override
  String get upcomingMatchesHeader => 'БЛИЖАЙШИЕ МАТЧИ';

  @override
  String get seeAll => 'Все';

  @override
  String nearbyPlayersHeader(int count) {
    return 'ИГРОКОВ РЯДОМ: $count';
  }

  @override
  String get map => 'Карта';

  @override
  String get openLobbiesEmpty =>
      'Сейчас нет открытых матчей. Создайте свой — и игроки присоединятся.';

  @override
  String get nearbyPlayersEyebrow => 'ИГРОКИ РЯДОМ';

  @override
  String playersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вас ждут $count игрока',
      many: 'Вас ждут $count игроков',
      few: 'Вас ждут $count игрока',
      one: 'Вас ждёт $count игрок',
    );
    return '$_temp0';
  }

  @override
  String get searchNameOrLocation => 'Поиск по имени или городу…';

  @override
  String winRatePercent(int percent) {
    return 'Побед: $percent%';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count матча',
      many: '$count матчей',
      few: '$count матча',
      one: '$count матч',
    );
    return '$_temp0';
  }

  @override
  String get skillShortBeginner => 'Нов.';

  @override
  String get skillShortIntermediate => 'Сред.';

  @override
  String get skillShortAdvanced => 'Прод.';

  @override
  String get skillShortExpert => 'Эксп.';

  @override
  String get tennisBadge => '🎾 ТЕННИС';

  @override
  String get sortDistance => 'Расстояние';

  @override
  String get sortWins => 'Победы';

  @override
  String get sortSheetSubtitle => 'Как упорядочить игроков';

  @override
  String get apply => 'Применить';

  @override
  String get filterTitle => 'Фильтр';

  @override
  String get clear => 'Сбросить';

  @override
  String get level => 'Уровень';

  @override
  String get distance => 'Расстояние';

  @override
  String get all => 'Все';

  @override
  String get join => 'Вступить';

  @override
  String lobbyJoinSent(String sport) {
    return 'Заявка на матч ($sport) отправлена!';
  }

  @override
  String get authErrorRateLimit =>
      'Слишком много попыток. Подождите немного и повторите.';

  @override
  String get authErrorGeneric => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get authErrorNoAccount =>
      'Аккаунт с этой почтой не найден. Вернитесь и выберите «Начать», чтобы зарегистрироваться.';

  @override
  String get authErrorInvalidEmail => 'Введите корректный адрес почты.';

  @override
  String get authErrorCodeInvalidOrExpired =>
      'Код неверный или истёк. Запросите новый.';

  @override
  String get authErrorInvalidCode => 'Неверный код. Попробуйте ещё раз.';

  @override
  String get authErrorResendFailed =>
      'Не удалось отправить код. Попробуйте ещё раз.';

  @override
  String get authCreateAccount => 'Создать аккаунт';

  @override
  String get authWelcomeBack => 'С возвращением';

  @override
  String get authEmailPromptSignUp =>
      'Введите адрес почты, и мы пришлём одноразовый код';

  @override
  String get authEmailPromptSignIn => 'Мы пришлём код для входа на вашу почту';

  @override
  String get authEmailLabel => 'АДРЕС ПОЧТЫ';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authSendCode => 'Отправить код';

  @override
  String get authHaveAccount => 'Уже есть аккаунт? ';

  @override
  String get authNoAccount => 'Нет аккаунта? ';

  @override
  String get authSignIn => 'Войти';

  @override
  String get authSignUp => 'Регистрация';

  @override
  String get authCheckEmail => 'Проверьте почту';

  @override
  String get authCodeSentTo => 'Мы отправили 6-значный код на вашу почту:\n';

  @override
  String get authVerify => 'Подтвердить';

  @override
  String get authResendCode => 'Отправить снова';

  @override
  String authResendIn(int seconds) {
    return 'Ещё раз через $seconds с';
  }

  @override
  String get landingHeadline => 'Найдите соперника.';

  @override
  String get landingSubtitle => 'Играйте с теннисистами своего уровня.';

  @override
  String get landingStatPlayers => 'Игроки';

  @override
  String get landingStatMatchRate => 'Совместимость';

  @override
  String get landingStatRating => 'Рейтинг';

  @override
  String get landingGetStarted => 'Начать';

  @override
  String get landingHaveAccount => 'Войти';

  @override
  String landingConsent(String terms, String privacyPolicy) {
    return 'Продолжая, вы принимаете $terms и подтверждаете, что ознакомились с $privacyPolicy.';
  }

  @override
  String get landingPrivacyPolicyLink => 'Политикой конфиденциальности';

  @override
  String get landingTermsLink => 'Условия использования';

  @override
  String get signupFinish => 'Готово — играем 🎾';

  @override
  String get signupContinue => 'Далее';

  @override
  String get signupStep1Title => 'Расскажите о себе';

  @override
  String get signupStep1Subtitle => 'Помогите игрокам найти вас';

  @override
  String get signupNameLabel => 'ИМЯ И ФАМИЛИЯ';

  @override
  String get signupNameHint => 'напр., Алекс Морган';

  @override
  String get signupLocationLabel => 'МЕСТО';

  @override
  String get locationProvince => 'Регион';

  @override
  String get locationDistrict => 'Район';

  @override
  String get locationSelect => 'Выбрать';

  @override
  String get locationSearchHint => 'Поиск…';

  @override
  String get locationNoResultsHint =>
      'Выберите район, а не квартал (напр., Курткёй → Пендик)';

  @override
  String get locationCountry => 'Страна';

  @override
  String get locationCity => 'Город';

  @override
  String get locationCityNoResultsHint =>
      'Нет в списке? Выберите ближайший крупный город';

  @override
  String get signupStep2Title => 'В какие виды спорта вы играете?';

  @override
  String get signupStep2Subtitle => 'Выберите все подходящие';

  @override
  String get signupStep3Title => 'Какой у вас уровень?';

  @override
  String get signupStep3Subtitle =>
      'Будьте честны — так проще найти подходящие матчи';

  @override
  String get signupStep4Title => 'Когда вам обычно удобно играть?';

  @override
  String get signupStep4Subtitle => 'Укажите обычное свободное время';

  @override
  String get signupDaysHeader => 'ДНИ';

  @override
  String get signupTimeOfDayHeader => 'ВРЕМЯ СУТОК';

  @override
  String get profileSaveFailed =>
      'Не удалось сохранить профиль. Попробуйте ещё раз.';

  @override
  String get editAboutLabel => 'О СЕБЕ';

  @override
  String get editAboutHint => 'Стиль игры, любимые корты…';

  @override
  String get editSportsLabel => 'СПОРТ';

  @override
  String get editLevelLabel => 'УРОВЕНЬ';

  @override
  String get editDaysLabel => 'СВОБОДНЫЕ ДНИ';

  @override
  String get save => 'Сохранить';

  @override
  String get createGameQuestion => 'Что хотите сделать?';

  @override
  String get createGameSubtitle => 'Выберите вариант и начинайте.';

  @override
  String get createGameStartMatch => 'Назначить матч';

  @override
  String get createGameStartMatchSub =>
      'Договоритесь о встрече с конкретным соперником.';

  @override
  String get createGamePublishOpen => 'Открытый матч';

  @override
  String get createGamePublishOpenSub =>
      'Создайте публичный слот и ждите соперника.';

  @override
  String get errorNotSignedIn => 'Нужно войти в аккаунт';

  @override
  String get errorRecipientNotRegistered =>
      'Этот игрок не зарегистрирован, написать ему нельзя';

  @override
  String get errorMatchUpdateDenied => 'Не удалось обновить матч (нет прав)';

  @override
  String get errorUnknown => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get matchRequestTitle => 'Заявка на матч';

  @override
  String get format => 'Формат';

  @override
  String get dateAndTime => 'Дата и время';

  @override
  String get court => 'Корт';

  @override
  String get pastTimeNotAllowed => 'Нельзя выбрать время в прошлом';

  @override
  String matchRequestSentTo(String name) {
    return 'Заявка на матч отправлена: $name!';
  }

  @override
  String requestFailed(String reason) {
    return 'Не удалось отправить заявку: $reason';
  }

  @override
  String get requestSent => 'Заявка отправлена ✓';

  @override
  String get sendRequest => 'Отправить заявку 🎾';

  @override
  String get badgeFirstMatch => 'Первый матч';

  @override
  String get badgeFirstMatchDesc => 'Вы сыграли первую игру';

  @override
  String get badgeWinStreak => 'Серия побед';

  @override
  String get badgeWinStreakDesc => '3 победы подряд';

  @override
  String get badgeFiveStar => 'Игрок на 5 звёзд';

  @override
  String get badgeFiveStarDesc => 'Средняя оценка 4,8+';

  @override
  String get badgeSocialButterfly => 'Душа компании';

  @override
  String get badgeSocialButterflyDesc => 'Знакомство с 10 игроками';

  @override
  String get badgeRegularPlayer => 'Постоянный игрок';

  @override
  String get badgeRegularPlayerDesc => '10+ сыгранных матчей';

  @override
  String get badgeChampion => 'Чемпион';

  @override
  String get badgeChampionDesc => '25+ побед';

  @override
  String get badgeQuickReply => 'Быстрый ответ';

  @override
  String get badgeQuickReplyDesc => 'Ответ в течение часа';

  @override
  String get badgeExplorer => 'Исследователь';

  @override
  String get badgeExplorerDesc => 'Игра на 5 разных кортах';

  @override
  String get badgeCommunicator => 'Коммуникатор';

  @override
  String get badgeCommunicatorDesc => 'Отправлено 50 сообщений';

  @override
  String get badgeSharpshooter => 'Снайпер';

  @override
  String get badgeSharpshooterDesc => '80%+ побед';

  @override
  String get badgeSharer => 'Делюсь успехами';

  @override
  String get badgeSharerDesc => 'Поделились 5 результатами';

  @override
  String get badgeElite => 'Элита';

  @override
  String get badgeEliteDesc => 'Достигнут продвинутый уровень';

  @override
  String get badgeTournamentPro => 'Турнирный профи';

  @override
  String get badgeTournamentProDesc => 'Примите участие в турнире';

  @override
  String get badgeLegend => 'Легенда';

  @override
  String get badgeLegendDesc => '100 сыгранных матчей';

  @override
  String get badgeGrandSlam => 'Большой шлем';

  @override
  String get badgeGrandSlamDesc => 'Победы на 4 разных кортах';

  @override
  String get badgeDoublesKing => 'Король пар';

  @override
  String get badgeDoublesKingDesc => '10 побед в парных матчах';

  @override
  String get badgeAllRounder => 'Универсал';

  @override
  String get badgeAllRounderDesc => 'Сыграны все 4 вида спорта';

  @override
  String get badgeRocket => 'Ракета';

  @override
  String get badgeRocketDesc => 'Рейтинг вырос на 200+';

  @override
  String achievementsEarnedOf(int earned, int total) {
    return '$earned из $total';
  }

  @override
  String get achievementsEarnedLabel => 'Получено достижений';

  @override
  String get achievementsEarnedHeader => 'ПОЛУЧЕНО';

  @override
  String get achievementsLockedHeader => 'ЗАКРЫТО';

  @override
  String get prefMatchRequests => 'Заявки на матч';

  @override
  String get prefMatchRequestsSub => 'Когда кто-то хочет сыграть с вами';

  @override
  String get prefMatchConfirmations => 'Подтверждения матчей';

  @override
  String get prefMatchConfirmationsSub => 'Когда заявка принята';

  @override
  String get prefMatchReminders => 'Напоминания о матче';

  @override
  String get prefMatchRemindersSub =>
      'Напоминание перед запланированным матчем';

  @override
  String get prefMatchCancellations => 'Отмены матчей';

  @override
  String get prefMatchCancellationsSub => 'Когда матч отменён';

  @override
  String get prefMessages => 'Сообщения';

  @override
  String get prefMessagesSub => 'Новые сообщения от игроков';

  @override
  String get prefNewReviews => 'Новые отзывы';

  @override
  String get prefNewReviewsSub => 'Когда о вас оставили отзыв';

  @override
  String get prefResultConfirmed => 'Результат подтверждён';

  @override
  String get prefResultConfirmedSub => 'Когда соперник подтвердил результат';

  @override
  String get prefNearbyPlayers => 'Игроки рядом';

  @override
  String get prefNearbyPlayersSub =>
      'Когда в вашем районе появляются новые игроки';

  @override
  String get prefMarketing => 'Новости и советы';

  @override
  String get prefMarketingSub => 'Новые функции и советы по игре';

  @override
  String get prefSaved => 'Сохранено ✓';

  @override
  String get prefSectionMatches => 'МАТЧИ';

  @override
  String get prefSectionSocial => 'ОБЩЕНИЕ';

  @override
  String get prefSectionUpdates => 'НОВОСТИ';

  @override
  String get skillAnyLevel => 'Любой уровень';

  @override
  String get lobbyCreated =>
      'Открытый матч создан! Игроки могут присоединяться.';

  @override
  String lobbyCreateFailed(String reason) {
    return 'Не удалось создать матч: $reason';
  }

  @override
  String get openLobbyTitle => 'Открытый матч';

  @override
  String get openLobbyPlayersNeeded => 'СКОЛЬКО ИГРОКОВ ВЫ ИЩЕТЕ? (БЕЗ ВАС)';

  @override
  String lobbyPlayersWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Нужно $count игрока',
      many: 'Нужно $count игроков',
      few: 'Нужно $count игрока',
      one: 'Нужен 1 игрок',
    );
    return '$_temp0';
  }

  @override
  String get openLobbyHeadline => 'Создайте открытый слот';

  @override
  String get openLobbySubtitle =>
      'Другие игроки смогут подать заявку на участие';

  @override
  String get openLobbySport => 'СПОРТ';

  @override
  String get openLobbyInvitedLevel => 'ПРИГЛАШАЕМЫЙ УРОВЕНЬ';

  @override
  String get openLobbyDateTime => 'ДАТА И ВРЕМЯ';

  @override
  String get pickDate => 'Выберите дату';

  @override
  String get pickTime => 'Выберите время';

  @override
  String get openLobbyCourt => 'КОРТ';

  @override
  String get openLobbyNotes => 'ЗАМЕТКИ (НЕОБЯЗАТЕЛЬНО)';

  @override
  String get openLobbyNotesHint =>
      'напр., «Приносите свои мячи, игра в удовольствие, новичкам рады»';

  @override
  String get openLobbyPublic => 'Публичный матч';

  @override
  String get openLobbyPublicSub => 'Подать заявку может любой';

  @override
  String get openLobbyCreateButton => 'Создать матч 🎾';

  @override
  String get onboardingGotIt => 'Понятно!';

  @override
  String get onboardingFind1 =>
      'Находите игроков своего уровня и отправляйте заявки на матч.';

  @override
  String get onboardingFind2 => 'Сортируйте по NTRP, победам и расписанию.';

  @override
  String get onboardingFind3 => 'Фильтруйте, ищите — и на корт.';

  @override
  String get onboardingOpenMatches1 =>
      'Смотрите матчи, которым нужны игроки, и отправляйте заявку одним касанием.';

  @override
  String get onboardingOpenMatches2 =>
      'Создайте свой матч — игроки смогут подать заявку.';

  @override
  String get onboardingMessages1 =>
      'Пишите сопернику напрямую до и после матча.';

  @override
  String get onboardingMessages2 => 'Все переписки в одном месте.';

  @override
  String get onboardingMessages3 => 'Легко делитесь кортом и временем.';

  @override
  String get onboardingNotifications1 =>
      'Принимайте или отклоняйте входящие заявки на матч.';

  @override
  String get onboardingNotifications2 =>
      'Здесь — обновления счёта и напоминания.';

  @override
  String get onboardingNotifications3 => 'Сразу узнавайте обо всём важном.';

  @override
  String get onboardingProfile1 =>
      'Смотрите свой уровень NTRP, статистику и достижения.';

  @override
  String get onboardingProfile2 => 'Здесь история матчей и расписание.';

  @override
  String get onboardingProfile3 =>
      'Настройте уведомления и параметры аккаунта.';

  @override
  String get reviewCommentEmre =>
      'Отличные розыгрыши, очень спортивный — жду реванша!';

  @override
  String get reviewCommentSelin =>
      'Отличная соперница, всегда вовремя и очень честная. Очень рекомендую.';

  @override
  String get reviewCommentZeynep =>
      'Хороший матч, борьба до конца. Азартная, но всегда дружелюбная.';

  @override
  String get reviewCommentBerk =>
      'Матч очень понравился. Ещё и дал отличные советы!';

  @override
  String get reviewTagPunctual => 'Пунктуальный';

  @override
  String get reviewTagSporty => 'Спортивный';

  @override
  String get reviewTagGoodComm => 'Легко общаться';

  @override
  String get reviewTagFairPlay => 'Честная игра';

  @override
  String get reviewTagCompetitive => 'Азартный';

  @override
  String get reviewTagFriendly => 'Дружелюбный';

  @override
  String get reviewTagHelpful => 'Отзывчивый';

  @override
  String get reputationMine => 'Моя репутация';

  @override
  String reputationOf(String name) {
    return 'Репутация: $name';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отзыва',
      many: '$count отзывов',
      few: '$count отзыва',
      one: '$count отзыв',
    );
    return '$_temp0';
  }

  @override
  String get resultWon => 'Победа';

  @override
  String get resultLost => 'Поражение';

  @override
  String ratingPoints(String delta) {
    return '$delta очк.';
  }

  @override
  String get gamesTitle => 'Матчи';

  @override
  String get tabUpcoming => 'Скоро';

  @override
  String get tabPast => 'Прошли';

  @override
  String get newMatch => 'Новый матч';

  @override
  String get emptyUpcomingHint => 'Назначьте новый матч, чтобы начать';

  @override
  String get message => 'Написать';

  @override
  String get notifFilterAll => 'Все';

  @override
  String get notifFilterMatches => 'Матчи';

  @override
  String get notifFilterOther => 'Другое';

  @override
  String actionFailed(String reason) {
    return 'Не удалось выполнить действие: $reason';
  }

  @override
  String get groupToday => 'Сегодня';

  @override
  String get groupYesterday => 'Вчера';

  @override
  String get groupThisWeek => 'На этой неделе';

  @override
  String get markAllRead => 'Прочитать все';

  @override
  String get noNotifications => 'Нет уведомлений';

  @override
  String get decline => 'Отклонить';

  @override
  String get accept => 'Принять';

  @override
  String get dispute => 'Оспорить';

  @override
  String get confirm => 'Подтвердить';

  @override
  String minutesAgo(int minutes) {
    return '$minutes мин назад';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours ч назад';
  }

  @override
  String get inboxFilterUnread => 'Новые';

  @override
  String get inboxFilterMatchPartners => 'Партнёры';

  @override
  String get editConversationsSoon => 'Редактирование чатов скоро появится';

  @override
  String get searchNameOrMessage => 'Поиск по имени или сообщению…';

  @override
  String get noResults => 'Ничего не найдено';

  @override
  String get noMessagesYet => 'Сообщений пока нет';

  @override
  String minutesShort(int minutes) {
    return '$minutes м';
  }

  @override
  String get messageSendFailed =>
      'Сообщение не отправлено. Нажмите на него, чтобы повторить.';

  @override
  String get online => 'В сети';

  @override
  String messageHint(String name) {
    return 'Сообщение для $name…';
  }

  @override
  String get back => 'Назад';

  @override
  String matchPercentTag(int percent) {
    return '🎾 Совпадение $percent%';
  }

  @override
  String get profileWins => 'Победы';

  @override
  String get profileLosses => 'Поражения';

  @override
  String get profilePlayed => 'Матчи';

  @override
  String get profileWinPct => 'Побед %';

  @override
  String get seeAllReviews => '4,9 · Все отзывы';

  @override
  String get sectionAvailability => 'РАСПИСАНИЕ';

  @override
  String get sectionPreferredCourts => 'ЛЮБИМЫЕ КОРТЫ';

  @override
  String get playerSavedSoon => 'Игрок сохранён — скоро появится';

  @override
  String get slotFullDay => 'Весь день';

  @override
  String get slotMorning => 'Утро';

  @override
  String get slotAfternoon => 'День';

  @override
  String get nearbyPlayersTitle => 'Игроки рядом';

  @override
  String get mapMeMarker => 'Я';

  @override
  String get viewProfile => 'Профиль';

  @override
  String logResultFailed(String reason) {
    return 'Не удалось сохранить результат: $reason';
  }

  @override
  String get logOpponentLabel => 'СОПЕРНИК';

  @override
  String get logGuestPlayer => 'Незарегистрированный игрок';

  @override
  String get logGuestPhoneHint => 'Номер телефона (обязательно)';

  @override
  String get logGuestNameHint => 'Имя (необязательно)';

  @override
  String get logYou => 'Вы';

  @override
  String get logOpponentShort => 'Соперник';

  @override
  String logSetN(int n) {
    return 'СЕТ $n';
  }

  @override
  String get logAddSet3 => 'Добавить 3-й сет';

  @override
  String get logWinnerLabel => 'ПОБЕДИТЕЛЬ';

  @override
  String get logIWon => 'Я выиграл 🏆';

  @override
  String get logOpponentWon => 'Выиграл соперник';

  @override
  String get logYouWonMatch => 'Вы выиграли этот матч!';

  @override
  String logNameWon(String name) {
    return 'Победил(а): $name';
  }

  @override
  String get change => 'Изменить';

  @override
  String get logSaveResult => 'Сохранить результат';

  @override
  String get courtUnspecified => 'Не указан';

  @override
  String get scheduleTitle => 'Расписание';

  @override
  String get noMatchToday => 'Сегодня матчей нет';

  @override
  String get noMatchTodayHint =>
      'Найдите нового соперника или запланируйте игру';

  @override
  String get findNewMatch => 'Найти матч';

  @override
  String get playersNearYou => 'Рядом с вами 4 свободных игрока';

  @override
  String get singlesMatchTitle => 'Одиночный матч';

  @override
  String get doublesMatchTitle => 'Парный матч';

  @override
  String matchRequestSentToName(String name) {
    return 'Заявка на матч отправлена: $name!';
  }

  @override
  String get doublesInviteSent => 'Приглашение на парный матч отправлено!';

  @override
  String get pickOpponentLabel => 'ВЫБЕРИТЕ СОПЕРНИКА';

  @override
  String get partnerLabel => 'ВАШ ПАРТНЁР';

  @override
  String get sendMatchRequestButton => 'Отправить заявку 🎾';

  @override
  String get sendInviteButton => 'Отправить приглашение 🎾';

  @override
  String get shareText => 'Результат моего матча — Korta gel! 🎾 kortagel.com';

  @override
  String get shareFailed => 'Не удалось поделиться. Попробуйте ещё раз.';

  @override
  String get matchResultTitle => 'Результат матча';

  @override
  String get sharing => 'Отправка…';

  @override
  String get shareResult => 'Поделиться 🎾';

  @override
  String get done => 'Готово';

  @override
  String get victory => 'Победа 🏆';

  @override
  String get defeat => 'Поражение';

  @override
  String get errorOwnLobby => 'Это ваш матч';

  @override
  String get errorAlreadyRequested => 'Вы уже подавали заявку на этот матч';

  @override
  String get lobbyYours => 'Ваш матч';

  @override
  String get lobbyRequested => 'Заявка отправлена';

  @override
  String get errorLobbyQueueFull =>
      'В этом матче достигнут предел ожидающих заявок. Попробуйте, когда организатор ответит на часть из них.';

  @override
  String get errorLobbyFull => 'В этом матче нет мест.';

  @override
  String get errorLobbyClosed => 'Этот матч больше не принимает заявки.';

  @override
  String get lobbyQueueFull => 'Пока полно';

  @override
  String get lobbyQueueFullHint =>
      'Место освободится, когда организатор ответит';

  @override
  String get lobbyRosterFull => 'Мест нет';

  @override
  String get lobbyManage => 'Управлять';

  @override
  String lobbyCounts(int accepted, int capacity, int pending) {
    return '$accepted/$capacity принято · $pending ждут';
  }

  @override
  String get lobbyManageTitle => 'Управление матчем';

  @override
  String get lobbyPendingSection => 'Ожидающие заявки';

  @override
  String get lobbyAcceptedSection => 'Принятые';

  @override
  String get lobbyNoParticipants => 'Заявок пока нет.';

  @override
  String get lobbyAccept => 'Принять';

  @override
  String get lobbyDecline => 'Отклонить';

  @override
  String get lobbyMessage => 'Написать';

  @override
  String get lobbyRemove => 'Убрать';

  @override
  String get lobbyRemoveTitle => 'Убрать игрока?';

  @override
  String lobbyRemoveBody(String name) {
    return '$name будет убран из матча, его участие отменится, и он получит уведомление.';
  }

  @override
  String get lobbyClose => 'Закрыть матч';

  @override
  String get lobbyCloseTitle => 'Закрыть этот матч?';

  @override
  String get lobbyCloseBody =>
      'Новые заявки приниматься не будут, ожидающие будут отклонены. Уже принятые матчи останутся.';

  @override
  String get lobbyClosedDone => 'Матч закрыт.';

  @override
  String get lobbyRemovedDone => 'Игрок убран из матча.';

  @override
  String get lobbyAcceptedDone => 'Заявка принята.';

  @override
  String get lobbyDeclinedDone => 'Заявка отклонена.';

  @override
  String get lobbyJoined => 'Вы в игре';

  @override
  String get lobbyMatched => 'Пара найдена';

  @override
  String lobbyIncomingRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заявки',
      many: '$count заявок',
      few: '$count заявки',
      one: '$count заявка',
    );
    return '$_temp0';
  }

  @override
  String get lobbyShare => 'Позвать';

  @override
  String get lobbyShareInvite => 'Поделиться ссылкой-приглашением';

  @override
  String lobbyShareText(String sport, String when, String court, String link) {
    return 'Сыграем в $sport? 🎾 $when · $court\nПрисоединяйтесь к матчу в Korta gel!: $link';
  }

  @override
  String get lobbyLinkCopied => 'Ссылка скопирована — вставьте её в WhatsApp.';

  @override
  String get lobbyLinkTitle => 'Приглашение на матч';

  @override
  String lobbyLinkOrganiser(String name) {
    return 'Организатор: $name';
  }

  @override
  String get lobbyLinkUnavailable => 'Этот матч уже закрыт';

  @override
  String get lobbyLinkUnavailableHint =>
      'Возможно, его закрыли или удалили. Посмотрите другие открытые матчи.';

  @override
  String get lobbyLinkBrowse => 'Смотреть открытые матчи';

  @override
  String get lobbyLinkLoadFailed =>
      'Не удалось загрузить матч. Проверьте соединение и повторите.';

  @override
  String get lobbyLinkRetry => 'Повторить';

  @override
  String get lobbyLinkSignUpToJoin => 'Зарегистрируйтесь, чтобы вступить';

  @override
  String get lobbyLinkSignedOutHint =>
      'Создайте бесплатный аккаунт, чтобы вступить, — это займёт минуту.';

  @override
  String get requestIncomingLabel => 'Заявка для вас';

  @override
  String get requestSentLabel => 'Ждём ответа';

  @override
  String matchDetailMessage(String name) {
    return 'Написать: $name';
  }

  @override
  String get matchDetailRespondHint =>
      'Примите или отклоните во вкладке «Уведомления».';

  @override
  String get signupNameNeedsSurname => 'Введите имя и фамилию';

  @override
  String get signupSaveFailed =>
      'Не удалось сохранить профиль, попробуйте ещё раз';

  @override
  String get emptyPastHint => 'Завершённые матчи появятся здесь';

  @override
  String get installBannerTitle => 'Установите приложение Korta gel!';

  @override
  String get installBannerBody => 'Открывайте одним касанием, как приложение.';

  @override
  String get installBannerAction => 'Добавить';

  @override
  String get installBannerDismiss => 'Закрыть';

  @override
  String get installIosTitle => 'На экран «Домой»';

  @override
  String get installIosStep1 => 'Нажмите значок «Поделиться» в браузере.';

  @override
  String get installIosStep2 => 'Выберите в списке «На экран “Домой”».';

  @override
  String get installIosStep3 => 'Нажмите «Добавить» в правом верхнем углу.';

  @override
  String get installIosDone => 'Понятно';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountBody =>
      'Ваш профиль, матчи, сообщения и уведомления будут удалены безвозвратно. Ожидающие и созданные вами открытые матчи будут отменены, а другие игроки получат уведомление. Это нельзя отменить.';

  @override
  String get deleteAccountWord => 'УДАЛИТЬ';

  @override
  String deleteAccountTypeHint(String word) {
    return 'Введите $word для подтверждения';
  }

  @override
  String get deleteAccountConfirm => 'Удалить аккаунт навсегда';

  @override
  String get errorDeleteAccount =>
      'Не удалось удалить аккаунт. Попробуйте ещё раз; если не получится, напишите на support@kortagel.com.';

  @override
  String get clarityConsentTitle => 'Поможете улучшить приложение?';

  @override
  String get clarityConsentBody =>
      'Если вы разрешите, Microsoft Clarity будет записывать, как вы нажимаете и прокручиваете экраны (запись экрана, без звука), чтобы мы находили непонятные места. Сообщения, почта и поля телефона скрыты, а записи не связаны с вашим аккаунтом. Данные обрабатываются на серверах Microsoft за пределами Турции. Изменить это можно в любой момент: Профиль → Конфиденциальность и безопасность.';

  @override
  String get clarityConsentAllow => 'Разрешить';

  @override
  String get clarityConsentDecline => 'Нет, спасибо';

  @override
  String get clarityToggleTitle => 'Помочь улучшить приложение';

  @override
  String get clarityToggleSub => 'Отправлять записи экрана в Microsoft Clarity';

  @override
  String get privacyPolicyLink => 'Политика конфиденциальности';

  @override
  String get courtTypeLabel => 'ТИП КОРТА';

  @override
  String get courtTypeOutdoor => 'Открытый';

  @override
  String get courtTypeIndoor => 'Крытый';

  @override
  String get courtTypeAny => 'Неважно';

  @override
  String get courtOutdoorDisplay => 'Открытый корт';

  @override
  String get courtIndoorDisplay => 'Крытый корт';

  @override
  String get pickCourtHint => 'Выберите корт';

  @override
  String termsConsentLabel(String terms, String privacyPolicy) {
    return 'Я прочитал(а) и принимаю $terms и $privacyPolicy.';
  }

  @override
  String get termsConsentTermsLink => 'Условия использования';

  @override
  String get termsConsentPrivacyLink => 'Политику конфиденциальности';

  @override
  String get termsGateTitle => 'Условия использования';

  @override
  String get termsGateBody =>
      'Чтобы продолжить, примите Условия использования.';

  @override
  String get termsGateContinue => 'Продолжить';

  @override
  String get termsOfUseLink => 'Прочитать условия использования';

  @override
  String get errorBlocked => 'Этот игрок недоступен.';

  @override
  String get blockUser => 'Заблокировать';

  @override
  String get unblockUser => 'Разблокировать';

  @override
  String blockConfirmTitle(String name) {
    return 'Заблокировать $name?';
  }

  @override
  String get blockConfirmBody =>
      'Вы не сможете писать друг другу и отправлять запросы на матч, а также пропадёте из списков друг друга. Игрок не получит уведомления.';

  @override
  String blockedToast(String name) {
    return '$name: заблокирован';
  }

  @override
  String unblockedToast(String name) {
    return '$name: разблокирован';
  }

  @override
  String blockedChatBar(String name) {
    return 'Вы заблокировали: $name';
  }

  @override
  String get blockedUsersTitle => 'Заблокированные пользователи';

  @override
  String get blockedUsersSub =>
      'Заблокированные вами люди не могут писать вам и отправлять запросы';

  @override
  String get blockedUsersEmpty => 'Вы никого не заблокировали.';

  @override
  String get tryAgain => 'Повторить';

  @override
  String get reportUser => 'Пожаловаться';

  @override
  String get reportMessage => 'Пожаловаться на сообщение';

  @override
  String reportSheetTitle(String name) {
    return 'Жалоба: $name';
  }

  @override
  String get reportSheetSub =>
      'Мы рассматриваем жалобы в течение 24 часов. Пользователь не узнает, кто на него пожаловался.';

  @override
  String get reportReasonHarassment => 'Оскорбления или травля';

  @override
  String get reportReasonHate => 'Язык вражды';

  @override
  String get reportReasonSexual => 'Сексуальный контент';

  @override
  String get reportReasonSpam => 'Спам или мошенничество';

  @override
  String get reportReasonFakeProfile => 'Фейковый профиль';

  @override
  String get reportReasonOther => 'Другое';

  @override
  String get reportDetailsHint => 'Добавьте подробности (необязательно)';

  @override
  String get reportSend => 'Отправить жалобу';

  @override
  String get reportSentToast => 'Спасибо, мы рассмотрим жалобу.';

  @override
  String reportAlsoBlockTitle(String name) {
    return 'Также заблокировать $name?';
  }
}
