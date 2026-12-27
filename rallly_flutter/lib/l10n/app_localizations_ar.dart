// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Korta gel!';

  @override
  String get sportTennis => 'تنس';

  @override
  String get sportTennisSub => 'فردي وزوجي';

  @override
  String get sportPadel => 'بادل';

  @override
  String get sportPadelSub => 'رياضة المضرب';

  @override
  String get sportBadminton => 'ريشة طائرة';

  @override
  String get sportBadmintonSub => 'داخلي وخارجي';

  @override
  String get sportSquash => 'سكواش';

  @override
  String get sportSquashSub => 'رياضة الملاعب';

  @override
  String get skillBeginner => 'مبتدئ';

  @override
  String get skillBeginnerSub => 'أقل من سنة — تتعلم الأساسيات';

  @override
  String get skillIntermediate => 'متوسط';

  @override
  String get skillIntermediateSub => '1–4 سنوات — تتبادل الكرات بارتياح';

  @override
  String get skillAdvanced => 'متقدم';

  @override
  String get skillAdvancedSub => 'تنافسي — أداء قوي في كل الجوانب';

  @override
  String get skillExpert => 'خبير';

  @override
  String get skillExpertSub => 'مستوى البطولات — لعب من الطراز الأول';

  @override
  String get dayMon => 'الاثنين';

  @override
  String get dayTue => 'الثلاثاء';

  @override
  String get dayWed => 'الأربعاء';

  @override
  String get dayThu => 'الخميس';

  @override
  String get dayFri => 'الجمعة';

  @override
  String get daySat => 'السبت';

  @override
  String get daySun => 'الأحد';

  @override
  String get timeMorning => 'صباحًا';

  @override
  String get timeAfternoon => 'بعد الظهر';

  @override
  String get timeEvening => 'مساءً';

  @override
  String get courtThemeClub => 'النادي';

  @override
  String get courtThemeClay => 'ترابي';

  @override
  String get courtThemeHard => 'ملعب صلب';

  @override
  String get courtThemeGrass => 'عشبي';

  @override
  String get navFindOpponent => 'ابحث عن خصم';

  @override
  String get navOpenMatches => 'مباريات';

  @override
  String get openMatchesTitle => 'مباريات مفتوحة';

  @override
  String get openMatchesMine => 'مبارياتي المفتوحة';

  @override
  String get openMatchesOthers => 'مباريات مفتوحة أخرى';

  @override
  String get openMatchesSport => 'الرياضة';

  @override
  String get openMatchesDate => 'التاريخ';

  @override
  String get openMatchesNext7Days => 'الأيام السبعة القادمة';

  @override
  String get openMatchesSortSoonest => 'الأقرب موعدًا';

  @override
  String get openMatchesSortMostSpots => 'الأكثر أماكن شاغرة';

  @override
  String get openMatchesNoFilterMatch =>
      'لا توجد مباريات مفتوحة تطابق هذه الفلاتر.';

  @override
  String get openMatchesNoOthers =>
      'لا توجد حاليًا مباريات مفتوحة للاعبين آخرين.';

  @override
  String get openMatchesPlayersFilter => 'عدد اللاعبين المطلوب';

  @override
  String get courtFieldLabel => 'اسم الملعب';

  @override
  String get courtFieldHint => 'اكتب اسم الملعب';

  @override
  String courtDidYouMean(String name) {
    return 'هل تقصد $name؟';
  }

  @override
  String get openMatchesCityFilter => 'المدينة';

  @override
  String openMatchesMyCity(String city) {
    return 'مدينتي ($city)';
  }

  @override
  String get openMatchesAllCities => 'عرض كل المدن';

  @override
  String openMatchesNoneInCity(String city) {
    return 'لا توجد مباريات مفتوحة في $city.';
  }

  @override
  String get navMessages => 'الرسائل';

  @override
  String get navNotifications => 'التنبيهات';

  @override
  String get navProfile => 'حسابي';

  @override
  String get createMatchFab => 'إنشاء مباراة';

  @override
  String get matchBadgeLabel => 'مباراة';

  @override
  String get requestShort => 'طلب';

  @override
  String get profileCompleteTitle => 'أكمل ملفك الشخصي';

  @override
  String profilePercentDone(int percent) {
    return 'اكتمل $percent%';
  }

  @override
  String profileMissing(String items) {
    return 'ناقص: $items';
  }

  @override
  String get missingBio => 'النبذة';

  @override
  String get missingAvailability => 'أوقات التوفر';

  @override
  String get missingSport => 'الرياضة';

  @override
  String get missingLevel => 'المستوى';

  @override
  String get profileSetSchedule => 'حدّد جدولك الأسبوعي';

  @override
  String get profileTitle => 'ملفي الشخصي';

  @override
  String get courtThemeTitle => 'مظهر الملعب';

  @override
  String get courtThemeSubtitle => 'اختر ألوان التطبيق';

  @override
  String get courtThemeClubSub => 'كحلي وذهبي';

  @override
  String get courtThemeClaySub => 'على طراز رولان غاروس';

  @override
  String get courtThemeHardSub => 'على طراز بطولة أمريكا المفتوحة';

  @override
  String get courtThemeGrassSub => 'على طراز ويمبلدون';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get languageSubtitle => 'اختر لغة التطبيق';

  @override
  String get languageName => 'العربية';

  @override
  String get photoUploadSoon => 'رفع الصور قريبًا';

  @override
  String profileNtrpLine(String rating, String level) {
    return '🎾  NTRP $rating — $level';
  }

  @override
  String get profileNtrpUnknown => '🎾  NTRP —';

  @override
  String get editProfile => 'تعديل الملف';

  @override
  String get statWins => 'فوز';

  @override
  String get statLosses => 'خسارة';

  @override
  String get statPlayed => 'لُعبت';

  @override
  String get statRating => 'التقييم';

  @override
  String get uploadScore => 'رفع النتيجة';

  @override
  String get scoreRequests => 'طلبات النتائج';

  @override
  String get myMatchesHeader => 'مبارياتي';

  @override
  String tabUpcomingCount(int count) {
    return 'القادمة ($count)';
  }

  @override
  String tabPastCount(int count) {
    return 'السابقة ($count)';
  }

  @override
  String tabPendingCount(int count) {
    return 'المعلّقة ($count)';
  }

  @override
  String get emptyUpcoming => 'لا توجد مباريات قادمة';

  @override
  String get emptyPast => 'لا توجد مباريات سابقة';

  @override
  String get emptyPending => 'لا توجد طلبات معلّقة';

  @override
  String get sectionMyGame => 'لعبتي';

  @override
  String get reputation => 'السمعة';

  @override
  String get reputationSub => 'تقييم 4.9 · 4 مراجعات';

  @override
  String get achievements => 'الإنجازات';

  @override
  String get achievementsSub => 'حصلت على 12 من 18';

  @override
  String get myResults => 'نتائجي';

  @override
  String get myResultsSub => 'سجل المباريات والنتائج';

  @override
  String get logResult => 'تسجيل نتيجة';

  @override
  String get logResultSub => 'سجّل آخر مباراة لك';

  @override
  String get sectionAccount => 'الحساب';

  @override
  String get editProfileSub => 'حدّث الاسم والموقع والنبذة والمستوى';

  @override
  String get gamePreferences => 'تفضيلات اللعب';

  @override
  String get gamePreferencesSub => 'المستوى ونوع الملعب والنمط';

  @override
  String get gamePreferencesSoon => 'تفضيلات اللعب قريبًا';

  @override
  String get availability => 'أوقات التوفر';

  @override
  String get sectionApp => 'التطبيق';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get notificationsSub => 'طلبات المباريات والتذكيرات';

  @override
  String get courtThemeOptions => 'النادي / ترابي / صلب / عشبي';

  @override
  String get privacySecurity => 'الخصوصية والأمان';

  @override
  String get privacySecuritySub => 'تسجيل الجلسات وسياسة الخصوصية';

  @override
  String get sectionAbout => 'حول';

  @override
  String get termsPrivacy => 'الشروط والخصوصية';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get profileLoadingRetry => 'جارٍ تحميل الملف، حاول مرة أخرى';

  @override
  String get profileUpdated => 'تم تحديث الملف';

  @override
  String vsOpponent(String name) {
    return 'ضد $name';
  }

  @override
  String get statusUpcomingUpper => 'قادمة';

  @override
  String get statusCompletedUpper => 'مكتملة';

  @override
  String get statusPendingUpper => 'معلّقة';

  @override
  String get statusCancelledUpper => 'ملغاة';

  @override
  String get statusConfirmed => 'مؤكدة';

  @override
  String get statusCompleted => 'مكتملة';

  @override
  String get statusPending => 'معلّقة';

  @override
  String get statusCancelled => 'ملغاة';

  @override
  String get formatDoubles => 'زوجي';

  @override
  String get formatSingles => 'فردي';

  @override
  String get requestMatch => 'اطلب مباراة';

  @override
  String get sort => 'ترتيب';

  @override
  String get filter => 'تصفية';

  @override
  String get upcomingMatchesHeader => 'المباريات القادمة';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String nearbyPlayersHeader(int count) {
    return 'لاعبون قريبون ($count)';
  }

  @override
  String get map => 'الخريطة';

  @override
  String get openLobbiesEmpty =>
      'لا توجد مباريات مفتوحة الآن. أنشئ واحدة ودع اللاعبين ينضمون.';

  @override
  String get nearbyPlayersEyebrow => 'لاعبون قريبون';

  @override
  String playersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count لاعب ينتظرونك',
      many: '$count لاعبًا ينتظرونك',
      few: '$count لاعبين ينتظرونك',
      two: 'لاعبان ينتظرانك',
      one: 'لاعب واحد ينتظرك',
      zero: 'لا أحد ينتظرك',
    );
    return '$_temp0';
  }

  @override
  String get searchNameOrLocation => 'ابحث بالاسم أو الموقع…';

  @override
  String winRatePercent(int percent) {
    return 'نسبة الفوز $percent%';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مباراة',
      many: '$count مباراة',
      few: '$count مباريات',
      two: 'مباراتان',
      one: 'مباراة واحدة',
      zero: 'لا مباريات',
    );
    return '$_temp0';
  }

  @override
  String get skillShortBeginner => 'مبتدئ';

  @override
  String get skillShortIntermediate => 'متوسط';

  @override
  String get skillShortAdvanced => 'متقدم';

  @override
  String get skillShortExpert => 'خبير';

  @override
  String get tennisBadge => '🎾 تنس';

  @override
  String get sortDistance => 'المسافة';

  @override
  String get sortWins => 'الفوز';

  @override
  String get sortSheetSubtitle => 'كيف ترتّب اللاعبين';

  @override
  String get apply => 'تطبيق';

  @override
  String get filterTitle => 'تصفية';

  @override
  String get clear => 'مسح';

  @override
  String get level => 'المستوى';

  @override
  String get distance => 'المسافة';

  @override
  String get all => 'الكل';

  @override
  String get join => 'انضم';

  @override
  String lobbyJoinSent(String sport) {
    return 'تم إرسال طلب الانضمام إلى مباراة $sport!';
  }

  @override
  String get authErrorRateLimit =>
      'محاولات كثيرة. انتظر قليلًا ثم حاول مجددًا.';

  @override
  String get authErrorGeneric => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get authErrorNoAccount =>
      'لا يوجد حساب بهذا البريد. ارجع واختر \"ابدأ الآن\" للتسجيل.';

  @override
  String get authErrorInvalidEmail => 'يرجى إدخال بريد إلكتروني صحيح.';

  @override
  String get authErrorCodeInvalidOrExpired =>
      'الرمز غير صحيح أو منتهي الصلاحية. اطلب رمزًا جديدًا.';

  @override
  String get authErrorInvalidCode => 'رمز غير صحيح. حاول مرة أخرى.';

  @override
  String get authErrorResendFailed => 'تعذّر إرسال الرمز. حاول مرة أخرى.';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authWelcomeBack => 'أهلًا بعودتك';

  @override
  String get authEmailPromptSignUp =>
      'أدخل بريدك الإلكتروني وسنرسل لك رمزًا لمرة واحدة';

  @override
  String get authEmailPromptSignIn =>
      'سنرسل رمز تسجيل الدخول إلى بريدك الإلكتروني';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authSendCode => 'إرسال الرمز';

  @override
  String get authHaveAccount => 'لديك حساب بالفعل؟ ';

  @override
  String get authNoAccount => 'ليس لديك حساب؟ ';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authSignUp => 'إنشاء حساب';

  @override
  String get authCheckEmail => 'تحقق من بريدك';

  @override
  String get authCodeSentTo =>
      'أرسلنا رمزًا من 6 أرقام إلى بريدك الإلكتروني:\n';

  @override
  String get authVerify => 'تحقق';

  @override
  String get authResendCode => 'إعادة إرسال الرمز';

  @override
  String authResendIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ث';
  }

  @override
  String get landingHeadline => 'اعثر على خصمك.';

  @override
  String get landingSubtitle => 'تعرّف على لاعبي تنس بمستواك.';

  @override
  String get landingStatPlayers => 'لاعب';

  @override
  String get landingStatMatchRate => 'نسبة التوافق';

  @override
  String get landingStatRating => 'التقييم';

  @override
  String get landingGetStarted => 'ابدأ';

  @override
  String get landingHaveAccount => 'تسجيل الدخول';

  @override
  String landingConsent(String terms, String privacyPolicy) {
    return 'بالمتابعة، أنت توافق على $terms وتؤكد أنك قرأت $privacyPolicy.';
  }

  @override
  String get landingPrivacyPolicyLink => 'سياسة الخصوصية';

  @override
  String get landingTermsLink => 'شروط الاستخدام';

  @override
  String get signupFinish => 'إنهاء — هيا نلعب 🎾';

  @override
  String get signupContinue => 'متابعة';

  @override
  String get signupStep1Title => 'حدّثنا عن نفسك';

  @override
  String get signupStep1Subtitle => 'ساعد اللاعبين على إيجادك';

  @override
  String get signupNameLabel => 'الاسم الكامل';

  @override
  String get signupNameHint => 'مثال: أحمد علي';

  @override
  String get signupLocationLabel => 'الموقع';

  @override
  String get locationProvince => 'المحافظة';

  @override
  String get locationDistrict => 'المنطقة';

  @override
  String get locationSelect => 'اختر';

  @override
  String get locationSearchHint => 'بحث…';

  @override
  String get locationNoResultsHint =>
      'اختر المنطقة وليس الحي (مثل: Kurtköy تابعة لـ Pendik)';

  @override
  String get locationCountry => 'الدولة';

  @override
  String get locationCity => 'المدينة';

  @override
  String get locationCityNoResultsHint => 'غير موجودة؟ اختر أقرب مدينة أكبر';

  @override
  String get signupStep2Title => 'ما الرياضات التي تلعبها؟';

  @override
  String get signupStep2Subtitle => 'اختر كل ما ينطبق';

  @override
  String get signupStep3Title => 'ما مستواك؟';

  @override
  String get signupStep3Subtitle =>
      'كن صادقًا — يساعد ذلك في إيجاد أفضل المباريات';

  @override
  String get signupStep4Title => 'متى تكون متاحًا عادةً؟';

  @override
  String get signupStep4Subtitle => 'اختر أوقاتك المعتادة';

  @override
  String get signupDaysHeader => 'الأيام';

  @override
  String get signupTimeOfDayHeader => 'وقت اليوم';

  @override
  String get profileSaveFailed => 'تعذّر حفظ ملفك. حاول مرة أخرى.';

  @override
  String get editAboutLabel => 'نبذة عني';

  @override
  String get editAboutHint => 'أسلوب لعبك، ملاعبك المفضلة…';

  @override
  String get editSportsLabel => 'الرياضات';

  @override
  String get editLevelLabel => 'المستوى';

  @override
  String get editDaysLabel => 'الأيام المتاحة';

  @override
  String get save => 'حفظ';

  @override
  String get createGameQuestion => 'ماذا تريد أن تفعل؟';

  @override
  String get createGameSubtitle => 'اختر خيارًا وابدأ.';

  @override
  String get createGameStartMatch => 'ابدأ مباراة';

  @override
  String get createGameStartMatchSub => 'حدّد موعدًا مع خصم معيّن.';

  @override
  String get createGamePublishOpen => 'انشر مباراة مفتوحة';

  @override
  String get createGamePublishOpenSub => 'أنشئ موعدًا عامًا وانتظر خصمًا.';

  @override
  String get errorNotSignedIn => 'يجب تسجيل الدخول أولًا';

  @override
  String get errorRecipientNotRegistered =>
      'هذا اللاعب غير مسجّل، لذا لا يمكنك مراسلته';

  @override
  String get errorMatchUpdateDenied => 'تعذّر تحديث المباراة (غير مسموح)';

  @override
  String get errorUnknown => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get matchRequestTitle => 'طلب مباراة';

  @override
  String get format => 'النمط';

  @override
  String get dateAndTime => 'التاريخ والوقت';

  @override
  String get court => 'الملعب';

  @override
  String get pastTimeNotAllowed => 'لا يمكنك اختيار وقت في الماضي';

  @override
  String matchRequestSentTo(String name) {
    return 'تم إرسال طلب المباراة إلى $name!';
  }

  @override
  String requestFailed(String reason) {
    return 'تعذّر إرسال الطلب: $reason';
  }

  @override
  String get requestSent => 'تم إرسال الطلب ✓';

  @override
  String get sendRequest => 'إرسال الطلب 🎾';

  @override
  String get badgeFirstMatch => 'أول مباراة';

  @override
  String get badgeFirstMatchDesc => 'لعبت مباراتك الأولى';

  @override
  String get badgeWinStreak => 'سلسلة انتصارات';

  @override
  String get badgeWinStreakDesc => '3 انتصارات متتالية';

  @override
  String get badgeFiveStar => 'لاعب 5 نجوم';

  @override
  String get badgeFiveStarDesc => 'متوسط تقييم 4.8 فأكثر';

  @override
  String get badgeSocialButterfly => 'اجتماعي';

  @override
  String get badgeSocialButterflyDesc => 'تواصلت مع 10 لاعبين';

  @override
  String get badgeRegularPlayer => 'لاعب منتظم';

  @override
  String get badgeRegularPlayerDesc => 'لعبت 10 مباريات أو أكثر';

  @override
  String get badgeChampion => 'بطل';

  @override
  String get badgeChampionDesc => '25 فوزًا أو أكثر';

  @override
  String get badgeQuickReply => 'رد سريع';

  @override
  String get badgeQuickReplyDesc => 'رددت خلال ساعة';

  @override
  String get badgeExplorer => 'مستكشف';

  @override
  String get badgeExplorerDesc => 'لعبت في 5 ملاعب مختلفة';

  @override
  String get badgeCommunicator => 'متواصل';

  @override
  String get badgeCommunicatorDesc => 'أرسلت 50 رسالة';

  @override
  String get badgeSharpshooter => 'قنّاص';

  @override
  String get badgeSharpshooterDesc => 'نسبة فوز 80% فأكثر';

  @override
  String get badgeSharer => 'مشارك';

  @override
  String get badgeSharerDesc => 'شاركت 5 نتائج مباريات';

  @override
  String get badgeElite => 'نخبة';

  @override
  String get badgeEliteDesc => 'وصلت إلى المستوى المتقدم';

  @override
  String get badgeTournamentPro => 'محترف بطولات';

  @override
  String get badgeTournamentProDesc => 'انضم إلى بطولة';

  @override
  String get badgeLegend => 'أسطورة';

  @override
  String get badgeLegendDesc => 'لعبت 100 مباراة';

  @override
  String get badgeGrandSlam => 'غراند سلام';

  @override
  String get badgeGrandSlamDesc => 'فز في 4 ملاعب مختلفة';

  @override
  String get badgeDoublesKing => 'ملك الزوجي';

  @override
  String get badgeDoublesKingDesc => 'فزت بـ 10 مباريات زوجي';

  @override
  String get badgeAllRounder => 'شامل';

  @override
  String get badgeAllRounderDesc => 'لعبت الرياضات الأربع';

  @override
  String get badgeRocket => 'صاروخ';

  @override
  String get badgeRocketDesc => 'ارتفع تقييمك 200+ نقطة';

  @override
  String achievementsEarnedOf(int earned, int total) {
    return '$earned من $total';
  }

  @override
  String get achievementsEarnedLabel => 'الإنجازات المحققة';

  @override
  String get achievementsEarnedHeader => 'محققة';

  @override
  String get achievementsLockedHeader => 'مقفلة';

  @override
  String get prefMatchRequests => 'طلبات المباريات';

  @override
  String get prefMatchRequestsSub => 'عندما يريد أحدهم اللعب معك';

  @override
  String get prefMatchConfirmations => 'تأكيدات المباريات';

  @override
  String get prefMatchConfirmationsSub => 'عند قبول طلب';

  @override
  String get prefMatchReminders => 'تذكيرات المباريات';

  @override
  String get prefMatchRemindersSub => 'تذكير قبل المباراة المجدولة';

  @override
  String get prefMatchCancellations => 'تنبيهات الإلغاء';

  @override
  String get prefMatchCancellationsSub => 'عند إلغاء مباراة';

  @override
  String get prefMessages => 'الرسائل';

  @override
  String get prefMessagesSub => 'رسائل جديدة من اللاعبين';

  @override
  String get prefNewReviews => 'مراجعات جديدة';

  @override
  String get prefNewReviewsSub => 'عندما يقيّمك أحدهم';

  @override
  String get prefResultConfirmed => 'تأكيد النتيجة';

  @override
  String get prefResultConfirmedSub => 'عندما يؤكد خصمك النتيجة';

  @override
  String get prefNearbyPlayers => 'لاعبون قريبون';

  @override
  String get prefNearbyPlayersSub => 'عندما ينضم لاعبون جدد في منطقتك';

  @override
  String get prefMarketing => 'تحديثات ونصائح';

  @override
  String get prefMarketingSub => 'ميزات جديدة ونصائح للعب';

  @override
  String get prefSaved => 'تم الحفظ ✓';

  @override
  String get prefSectionMatches => 'المباريات';

  @override
  String get prefSectionSocial => 'التواصل';

  @override
  String get prefSectionUpdates => 'التحديثات';

  @override
  String get skillAnyLevel => 'أي مستوى';

  @override
  String get lobbyCreated =>
      'تم إنشاء المباراة المفتوحة! يمكن للاعبين الانضمام الآن.';

  @override
  String lobbyCreateFailed(String reason) {
    return 'تعذّر إنشاء المباراة: $reason';
  }

  @override
  String get openLobbyTitle => 'مباراة مفتوحة';

  @override
  String get openLobbyPlayersNeeded => 'كم لاعبًا تبحث عنه؟ (من دونك)';

  @override
  String lobbyPlayersWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مطلوب $count لاعب',
      few: 'مطلوب $count لاعبين',
      two: 'مطلوب لاعبان',
      one: 'مطلوب لاعب واحد',
    );
    return '$_temp0';
  }

  @override
  String get openLobbyHeadline => 'أنشئ موعدًا مفتوحًا';

  @override
  String get openLobbySubtitle => 'يمكن للاعبين الآخرين طلب الانضمام إلى جلستك';

  @override
  String get openLobbySport => 'الرياضة';

  @override
  String get openLobbyInvitedLevel => 'المستوى المدعو';

  @override
  String get openLobbyDateTime => 'التاريخ والوقت';

  @override
  String get pickDate => 'اختر التاريخ';

  @override
  String get pickTime => 'اختر الوقت';

  @override
  String get openLobbyCourt => 'الملعب';

  @override
  String get openLobbyNotes => 'ملاحظات (اختياري)';

  @override
  String get openLobbyNotesHint =>
      'مثال: \"أحضر كراتك، لعب هادئ، المبتدئون مرحّب بهم\"';

  @override
  String get openLobbyPublic => 'مباراة عامة';

  @override
  String get openLobbyPublicSub => 'يمكن لأي شخص طلب الانضمام';

  @override
  String get openLobbyCreateButton => 'إنشاء مباراة 🎾';

  @override
  String get onboardingGotIt => 'فهمت!';

  @override
  String get onboardingFind1 =>
      'اعثر على لاعبين بمستواك وأرسل طلبات المباريات.';

  @override
  String get onboardingFind2 => 'رتّب حسب NTRP ونسبة الفوز والتوفر.';

  @override
  String get onboardingFind3 => 'صفِّ، استكشف، وانزل إلى الملعب.';

  @override
  String get onboardingOpenMatches1 =>
      'شاهد المباريات التي تبحث عن لاعبين واطلب الانضمام بلمسة واحدة.';

  @override
  String get onboardingOpenMatches2 =>
      'أنشئ مباراتك ودع اللاعبين يطلبون الانضمام.';

  @override
  String get onboardingMessages1 => 'راسل خصمك مباشرة قبل المباراة وبعدها.';

  @override
  String get onboardingMessages2 => 'تابع كل محادثاتك في مكان واحد.';

  @override
  String get onboardingMessages3 => 'شارك تفاصيل الملعب والوقت بسهولة.';

  @override
  String get onboardingNotifications1 =>
      'اقبل طلبات المباريات الواردة أو ارفضها.';

  @override
  String get onboardingNotifications2 => 'شاهد تحديثات النتائج والتذكيرات هنا.';

  @override
  String get onboardingNotifications3 => 'ابقَ على اطلاع فوري بكل ما يهم.';

  @override
  String get onboardingProfile1 => 'اطلع على مستوى NTRP وإحصاءاتك وإنجازاتك.';

  @override
  String get onboardingProfile2 => 'تابع سجل مبارياتك وجدولك هنا.';

  @override
  String get onboardingProfile3 => 'عدّل تفضيلات الإشعارات وإعدادات الحساب.';

  @override
  String get reviewCommentEmre =>
      'تبادلات رائعة وروح رياضية عالية — بانتظار مباراة الإعادة!';

  @override
  String get reviewCommentSelin =>
      'لاعبة ممتازة، دقيقة في مواعيدها وعادلة جدًا. أنصح بها بشدة.';

  @override
  String get reviewCommentZeynep =>
      'مباراة جميلة ومتكافئة. تنافسية جدًا لكن ودودة دائمًا.';

  @override
  String get reviewCommentBerk =>
      'استمتعت كثيرًا بالمباراة. وقدّم لي نصائح رائعة أيضًا!';

  @override
  String get reviewTagPunctual => 'دقيق بالمواعيد';

  @override
  String get reviewTagSporty => 'روح رياضية';

  @override
  String get reviewTagGoodComm => 'تواصل جيد';

  @override
  String get reviewTagFairPlay => 'لعب نظيف';

  @override
  String get reviewTagCompetitive => 'تنافسي';

  @override
  String get reviewTagFriendly => 'ودود';

  @override
  String get reviewTagHelpful => 'متعاون';

  @override
  String get reputationMine => 'سمعتي';

  @override
  String reputationOf(String name) {
    return 'سمعة $name';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مراجعة',
      many: '$count مراجعة',
      few: '$count مراجعات',
      two: 'مراجعتان',
      one: 'مراجعة واحدة',
      zero: 'لا مراجعات',
    );
    return '$_temp0';
  }

  @override
  String get resultWon => 'فوز';

  @override
  String get resultLost => 'خسارة';

  @override
  String ratingPoints(String delta) {
    return '$delta نقطة';
  }

  @override
  String get gamesTitle => 'المباريات';

  @override
  String get tabUpcoming => 'القادمة';

  @override
  String get tabPast => 'السابقة';

  @override
  String get newMatch => 'مباراة جديدة';

  @override
  String get emptyUpcomingHint => 'حدّد مباراة جديدة للبدء';

  @override
  String get message => 'رسالة';

  @override
  String get notifFilterAll => 'الكل';

  @override
  String get notifFilterMatches => 'المباريات';

  @override
  String get notifFilterOther => 'أخرى';

  @override
  String actionFailed(String reason) {
    return 'فشل الإجراء: $reason';
  }

  @override
  String get groupToday => 'اليوم';

  @override
  String get groupYesterday => 'أمس';

  @override
  String get groupThisWeek => 'هذا الأسبوع';

  @override
  String get markAllRead => 'تعليم الكل كمقروء';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get decline => 'رفض';

  @override
  String get accept => 'قبول';

  @override
  String get dispute => 'اعتراض';

  @override
  String get confirm => 'تأكيد';

  @override
  String minutesAgo(int minutes) {
    return 'منذ $minutes د';
  }

  @override
  String hoursAgo(int hours) {
    return 'منذ $hours س';
  }

  @override
  String get inboxFilterUnread => 'غير المقروءة';

  @override
  String get inboxFilterMatchPartners => 'شركاء المباريات';

  @override
  String get editConversationsSoon => 'تعديل المحادثات قريبًا';

  @override
  String get searchNameOrMessage => 'ابحث بالاسم أو الرسالة…';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get noMessagesYet => 'لا توجد رسائل بعد';

  @override
  String minutesShort(int minutes) {
    return '$minutesد';
  }

  @override
  String get messageSendFailed =>
      'تعذّر إرسال الرسالة. اضغط عليها لإعادة المحاولة.';

  @override
  String get online => 'متصل';

  @override
  String messageHint(String name) {
    return 'راسل $name…';
  }

  @override
  String get back => 'رجوع';

  @override
  String matchPercentTag(int percent) {
    return '🎾 توافق $percent%';
  }

  @override
  String get profileWins => 'الفوز';

  @override
  String get profileLosses => 'الخسارة';

  @override
  String get profilePlayed => 'لُعبت';

  @override
  String get profileWinPct => 'نسبة الفوز';

  @override
  String get seeAllReviews => '4.9 · عرض كل المراجعات';

  @override
  String get sectionAvailability => 'أوقات التوفر';

  @override
  String get sectionPreferredCourts => 'الملاعب المفضلة';

  @override
  String get playerSavedSoon => 'حفظ اللاعب — قريبًا';

  @override
  String get slotFullDay => 'طوال اليوم';

  @override
  String get slotMorning => 'ص';

  @override
  String get slotAfternoon => 'م';

  @override
  String get nearbyPlayersTitle => 'لاعبون قريبون';

  @override
  String get mapMeMarker => 'أنا';

  @override
  String get viewProfile => 'عرض الملف';

  @override
  String logResultFailed(String reason) {
    return 'تعذّر حفظ النتيجة: $reason';
  }

  @override
  String get logOpponentLabel => 'الخصم';

  @override
  String get logGuestPlayer => 'لاعب غير مسجّل';

  @override
  String get logGuestPhoneHint => 'رقم الهاتف (مطلوب)';

  @override
  String get logGuestNameHint => 'الاسم (اختياري)';

  @override
  String get logYou => 'أنت';

  @override
  String get logOpponentShort => 'الخصم';

  @override
  String logSetN(int n) {
    return 'المجموعة $n';
  }

  @override
  String get logAddSet3 => 'أضف مجموعة ثالثة';

  @override
  String get logWinnerLabel => 'الفائز';

  @override
  String get logIWon => 'فزت 🏆';

  @override
  String get logOpponentWon => 'فاز الخصم';

  @override
  String get logYouWonMatch => 'فزت بهذه المباراة!';

  @override
  String logNameWon(String name) {
    return 'فاز $name';
  }

  @override
  String get change => 'تغيير';

  @override
  String get logSaveResult => 'حفظ النتيجة';

  @override
  String get courtUnspecified => 'غير محدد';

  @override
  String get scheduleTitle => 'الجدول';

  @override
  String get noMatchToday => 'لا مباريات اليوم';

  @override
  String get noMatchTodayHint => 'اعثر على خصم جديد أو خطّط لجلسة';

  @override
  String get findNewMatch => 'ابحث عن مباراة جديدة';

  @override
  String get playersNearYou => '4 لاعبين متاحين بالقرب منك';

  @override
  String get singlesMatchTitle => 'مباراة فردي';

  @override
  String get doublesMatchTitle => 'مباراة زوجي';

  @override
  String matchRequestSentToName(String name) {
    return 'تم إرسال طلب المباراة إلى $name!';
  }

  @override
  String get doublesInviteSent => 'تم إرسال دعوة الزوجي!';

  @override
  String get pickOpponentLabel => 'اختر الخصم';

  @override
  String get partnerLabel => 'شريكك';

  @override
  String get sendMatchRequestButton => 'إرسال طلب المباراة 🎾';

  @override
  String get sendInviteButton => 'إرسال الدعوة 🎾';

  @override
  String get shareText => 'نتيجة مباراتي — Korta gel! 🎾 kortagel.com';

  @override
  String get shareFailed => 'تعذّرت المشاركة. حاول مرة أخرى.';

  @override
  String get matchResultTitle => 'نتيجة المباراة';

  @override
  String get sharing => 'جارٍ المشاركة…';

  @override
  String get shareResult => 'شارك النتيجة 🎾';

  @override
  String get done => 'تم';

  @override
  String get victory => 'انتصار 🏆';

  @override
  String get defeat => 'هزيمة';

  @override
  String get errorOwnLobby => 'هذه مباراتك';

  @override
  String get errorAlreadyRequested => 'سبق أن طلبت الانضمام إلى هذه المباراة';

  @override
  String get lobbyYours => 'مباراتك';

  @override
  String get lobbyRequested => 'تم إرسال الطلب';

  @override
  String get errorLobbyQueueFull =>
      'وصلت هذه المباراة إلى حد الطلبات المنتظرة. حاول لاحقًا بعد أن يرد المنظّم على بعضها.';

  @override
  String get errorLobbyFull => 'اكتمل عدد اللاعبين في هذه المباراة.';

  @override
  String get errorLobbyClosed => 'هذه المباراة لم تعد تستقبل طلبات.';

  @override
  String get lobbyQueueFull => 'ممتلئة حاليًا';

  @override
  String get lobbyQueueFullHint => 'يتوفر مكان عندما يرد المنظّم';

  @override
  String get lobbyRosterFull => 'اكتمل العدد';

  @override
  String get lobbyManage => 'إدارة';

  @override
  String lobbyCounts(int accepted, int capacity, int pending) {
    return 'تم قبول $accepted/$capacity · $pending في الانتظار';
  }

  @override
  String get lobbyManageTitle => 'إدارة المباراة';

  @override
  String get lobbyPendingSection => 'طلبات في الانتظار';

  @override
  String get lobbyAcceptedSection => 'المقبولون';

  @override
  String get lobbyNoParticipants => 'لا طلبات بعد.';

  @override
  String get lobbyAccept => 'قبول';

  @override
  String get lobbyDecline => 'رفض';

  @override
  String get lobbyMessage => 'رسالة';

  @override
  String get lobbyRemove => 'إزالة';

  @override
  String get lobbyRemoveTitle => 'إزالة اللاعب؟';

  @override
  String lobbyRemoveBody(String name) {
    return 'ستتم إزالة $name من المباراة وإلغاء مشاركته وإشعاره بذلك.';
  }

  @override
  String get lobbyClose => 'إغلاق المباراة';

  @override
  String get lobbyCloseTitle => 'إغلاق هذه المباراة؟';

  @override
  String get lobbyCloseBody =>
      'لن تُقبل طلبات جديدة وسيتم رفض الطلبات المنتظرة. المباريات التي قبلتها تبقى كما هي.';

  @override
  String get lobbyClosedDone => 'تم إغلاق المباراة.';

  @override
  String get lobbyRemovedDone => 'تمت إزالة اللاعب من المباراة.';

  @override
  String get lobbyAcceptedDone => 'تم قبول الطلب.';

  @override
  String get lobbyDeclinedDone => 'تم رفض الطلب.';

  @override
  String get lobbyJoined => 'أنت مشارك';

  @override
  String get lobbyMatched => 'تم التوافق';

  @override
  String lobbyIncomingRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب',
      many: '$count طلبًا',
      few: '$count طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
      zero: 'لا طلبات',
    );
    return '$_temp0';
  }

  @override
  String get lobbyShare => 'دعوة';

  @override
  String get lobbyShareInvite => 'شارك رابط الدعوة';

  @override
  String lobbyShareText(String sport, String when, String court, String link) {
    return 'هل تلعب $sport؟ 🎾 $when · $court\nانضم إلى مباراة Korta gel!: $link';
  }

  @override
  String get lobbyLinkCopied => 'تم نسخ رابط الدعوة — الصقه في واتساب.';

  @override
  String get lobbyLinkTitle => 'دعوة إلى مباراة';

  @override
  String lobbyLinkOrganiser(String name) {
    return 'المنظّم: $name';
  }

  @override
  String get lobbyLinkUnavailable => 'هذه المباراة لم تعد مفتوحة';

  @override
  String get lobbyLinkUnavailableHint =>
      'ربما أُغلقت أو أُزيلت. تصفّح المباريات المفتوحة الأخرى.';

  @override
  String get lobbyLinkBrowse => 'تصفّح المباريات المفتوحة';

  @override
  String get lobbyLinkLoadFailed =>
      'تعذّر تحميل المباراة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get lobbyLinkRetry => 'حاول مرة أخرى';

  @override
  String get lobbyLinkSignUpToJoin => 'سجّل للانضمام';

  @override
  String get lobbyLinkSignedOutHint =>
      'أنشئ حسابًا مجانيًا للانضمام — يستغرق دقيقة.';

  @override
  String get requestIncomingLabel => 'طلب لك';

  @override
  String get requestSentLabel => 'بانتظار الرد';

  @override
  String matchDetailMessage(String name) {
    return 'راسل $name';
  }

  @override
  String get matchDetailRespondHint => 'اقبل أو ارفض من تبويب الإشعارات.';

  @override
  String get signupNameNeedsSurname => 'أدخل الاسم الأول واسم العائلة';

  @override
  String get signupSaveFailed => 'تعذّر حفظ ملفك، حاول مرة أخرى';

  @override
  String get emptyPastHint => 'ستظهر المباريات المكتملة هنا';

  @override
  String get installBannerTitle => 'ثبّت تطبيق Korta gel!';

  @override
  String get installBannerBody => 'افتحه بنقرة واحدة، كأي تطبيق.';

  @override
  String get installBannerAction => 'إضافة';

  @override
  String get installBannerDismiss => 'إغلاق';

  @override
  String get installIosTitle => 'إضافة إلى الشاشة الرئيسية';

  @override
  String get installIosStep1 => 'اضغط على أيقونة المشاركة في المتصفح.';

  @override
  String get installIosStep2 => 'اختر «إضافة إلى الشاشة الرئيسية» من القائمة.';

  @override
  String get installIosStep3 => 'اضغط «إضافة» في الزاوية العلوية.';

  @override
  String get installIosDone => 'فهمت';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountTitle => 'حذف حسابك؟';

  @override
  String get deleteAccountBody =>
      'سيتم حذف ملفك ومبارياتك ورسائلك وإشعاراتك نهائيًا. وستُلغى مبارياتك المعلّقة وأي مباريات مفتوحة أنشأتها ويُبلَّغ اللاعبون الآخرون. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteAccountWord => 'DELETE';

  @override
  String deleteAccountTypeHint(String word) {
    return 'اكتب $word للتأكيد';
  }

  @override
  String get deleteAccountConfirm => 'احذف حسابي نهائيًا';

  @override
  String get errorDeleteAccount =>
      'تعذّر حذف الحساب. حاول مرة أخرى، وإن استمر الفشل فراسلنا على support@kortagel.com.';

  @override
  String get clarityConsentTitle => 'هل تساعدنا في تحسين التطبيق؟';

  @override
  String get clarityConsentBody =>
      'إذا سمحت، يسجّل Microsoft Clarity طريقة نقرك وتمريرك في التطبيق (تسجيلات للشاشة بلا صوت) لنتمكن من اكتشاف الشاشات المربكة. تُخفى الرسائل والبريد وحقول الهاتف، ولا ترتبط التسجيلات بحسابك. تُعالَج البيانات على خوادم Microsoft خارج تركيا. يمكنك تغيير ذلك في أي وقت من حسابي، ثم الخصوصية والأمان.';

  @override
  String get clarityConsentAllow => 'سماح';

  @override
  String get clarityConsentDecline => 'لا، شكرًا';

  @override
  String get clarityToggleTitle => 'ساعد في تحسين التطبيق';

  @override
  String get clarityToggleSub => 'شارك تسجيلات الشاشة مع Microsoft Clarity';

  @override
  String get privacyPolicyLink => 'اقرأ سياسة الخصوصية';

  @override
  String get courtTypeLabel => 'نوع الملعب';

  @override
  String get courtTypeOutdoor => 'مكشوف';

  @override
  String get courtTypeIndoor => 'مغطى';

  @override
  String get courtTypeAny => 'لا يهم';

  @override
  String get courtOutdoorDisplay => 'ملعب مكشوف';

  @override
  String get courtIndoorDisplay => 'ملعب مغطى';

  @override
  String get pickCourtHint => 'اختر ملعبًا';

  @override
  String termsConsentLabel(String terms, String privacyPolicy) {
    return 'لقد قرأت $terms و$privacyPolicy وأوافق عليهما.';
  }

  @override
  String get termsConsentTermsLink => 'شروط الاستخدام';

  @override
  String get termsConsentPrivacyLink => 'سياسة الخصوصية';

  @override
  String get termsGateTitle => 'شروط الاستخدام';

  @override
  String get termsGateBody => 'يُرجى قبول شروط الاستخدام للمتابعة.';

  @override
  String get termsGateContinue => 'متابعة';

  @override
  String get termsOfUseLink => 'اقرأ شروط الاستخدام';

  @override
  String get errorBlocked => 'هذا اللاعب غير متاح.';

  @override
  String get blockUser => 'حظر';

  @override
  String get unblockUser => 'إلغاء الحظر';

  @override
  String blockConfirmTitle(String name) {
    return 'حظر $name؟';
  }

  @override
  String get blockConfirmBody =>
      'لن تتمكنا من تبادل الرسائل أو طلبات المباريات، وسيختفي كلٌّ منكما من قوائم الآخر. لن يتلقى الطرف الآخر أي إشعار.';

  @override
  String blockedToast(String name) {
    return 'تم حظر $name';
  }

  @override
  String unblockedToast(String name) {
    return 'تم إلغاء حظر $name';
  }

  @override
  String blockedChatBar(String name) {
    return 'لقد حظرت $name';
  }

  @override
  String get blockedUsersTitle => 'المستخدمون المحظورون';

  @override
  String get blockedUsersSub =>
      'لا يمكن لمن حظرتهم مراسلتك أو إرسال طلبات إليك';

  @override
  String get blockedUsersEmpty => 'لم تحظر أحدًا.';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get reportUser => 'إبلاغ';

  @override
  String get reportMessage => 'الإبلاغ عن الرسالة';

  @override
  String reportSheetTitle(String name) {
    return 'الإبلاغ عن $name';
  }

  @override
  String get reportSheetSub =>
      'نراجع البلاغات خلال 24 ساعة. لن يُعرف من قدّم البلاغ.';

  @override
  String get reportReasonHarassment => 'تحرّش أو تنمّر';

  @override
  String get reportReasonHate => 'خطاب كراهية';

  @override
  String get reportReasonSexual => 'محتوى جنسي';

  @override
  String get reportReasonSpam => 'رسائل مزعجة أو احتيال';

  @override
  String get reportReasonFakeProfile => 'ملف شخصي مزيّف';

  @override
  String get reportReasonOther => 'سبب آخر';

  @override
  String get reportDetailsHint => 'أضف تفاصيل (اختياري)';

  @override
  String get reportSend => 'إرسال البلاغ';

  @override
  String get reportSentToast => 'شكرًا، سنراجعه.';

  @override
  String reportAlsoBlockTitle(String name) {
    return 'هل تريد حظر $name أيضًا؟';
  }
}
