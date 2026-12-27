// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Korta gel!';

  @override
  String get sportTennis => 'Tenis';

  @override
  String get sportTennisSub => 'Tekler & çiftler';

  @override
  String get sportPadel => 'Padel';

  @override
  String get sportPadelSub => 'Raket sporu';

  @override
  String get sportBadminton => 'Badminton';

  @override
  String get sportBadmintonSub => 'İç mekan & açık alan';

  @override
  String get sportSquash => 'Squash';

  @override
  String get sportSquashSub => 'Kort sporu';

  @override
  String get skillBeginner => 'Başlangıç';

  @override
  String get skillBeginnerSub => '1 yıldan az — temelleri öğreniyor';

  @override
  String get skillIntermediate => 'Orta Seviye';

  @override
  String get skillIntermediateSub => '1–4 yıl — rahatça ralli yapıyor';

  @override
  String get skillAdvanced => 'İleri Seviye';

  @override
  String get skillAdvancedSub => 'Rekabetçi — güçlü genel oyun';

  @override
  String get skillExpert => 'Uzman';

  @override
  String get skillExpertSub => 'Turnuva seviyesi — en iyi oyun';

  @override
  String get dayMon => 'Pzt';

  @override
  String get dayTue => 'Sal';

  @override
  String get dayWed => 'Çar';

  @override
  String get dayThu => 'Per';

  @override
  String get dayFri => 'Cum';

  @override
  String get daySat => 'Cmt';

  @override
  String get daySun => 'Paz';

  @override
  String get timeMorning => 'Sabah';

  @override
  String get timeAfternoon => 'Öğleden Sonra';

  @override
  String get timeEvening => 'Akşam';

  @override
  String get courtThemeClub => 'Kulüp';

  @override
  String get courtThemeClay => 'Toprak';

  @override
  String get courtThemeHard => 'Sert Kort';

  @override
  String get courtThemeGrass => 'Çim';

  @override
  String get navFindOpponent => 'Rakip Bul';

  @override
  String get navOpenMatches => 'Açık Maçlar';

  @override
  String get openMatchesTitle => 'Açık Maçlar';

  @override
  String get openMatchesMine => 'AÇTIĞIM MAÇLAR';

  @override
  String get openMatchesOthers => 'DİĞER AÇIK MAÇLAR';

  @override
  String get openMatchesSport => 'Spor';

  @override
  String get openMatchesDate => 'Tarih';

  @override
  String get openMatchesNext7Days => '7 gün içinde';

  @override
  String get openMatchesSortSoonest => 'En yakın tarih';

  @override
  String get openMatchesSortMostSpots => 'En çok boş yer';

  @override
  String get openMatchesNoFilterMatch => 'Bu filtrelere uyan açık maç yok.';

  @override
  String get openMatchesNoOthers => 'Şu an başka oyuncuların açık maçı yok.';

  @override
  String get openMatchesPlayersFilter => 'Aranan oyuncu';

  @override
  String get courtFieldLabel => 'Kort adı';

  @override
  String get courtFieldHint => 'Kortun adını yaz';

  @override
  String courtDidYouMean(String name) {
    return 'Şunu mu demek istedin: $name?';
  }

  @override
  String get openMatchesCityFilter => 'Şehir';

  @override
  String openMatchesMyCity(String city) {
    return 'Şehrim ($city)';
  }

  @override
  String get openMatchesAllCities => 'Tüm şehirleri göster';

  @override
  String openMatchesNoneInCity(String city) {
    return '$city için açık maç yok.';
  }

  @override
  String get navMessages => 'Mesajlar';

  @override
  String get navNotifications => 'Bildirim';

  @override
  String get navProfile => 'Profil';

  @override
  String get createMatchFab => 'Maç Oluştur';

  @override
  String get matchBadgeLabel => 'EŞLEŞME';

  @override
  String get requestShort => 'İste';

  @override
  String get profileCompleteTitle => 'Profilini tamamla';

  @override
  String profilePercentDone(int percent) {
    return '%$percent tamamlandı';
  }

  @override
  String profileMissing(String items) {
    return 'Eksik: $items';
  }

  @override
  String get missingBio => 'biyografi';

  @override
  String get missingAvailability => 'müsaitlik';

  @override
  String get missingSport => 'spor';

  @override
  String get missingLevel => 'seviye';

  @override
  String get profileSetSchedule => 'Haftalık programını ayarla';

  @override
  String get profileTitle => 'Profilim';

  @override
  String get courtThemeTitle => 'Kort Teması';

  @override
  String get courtThemeSubtitle => 'Uygulamanın renk temasını seç';

  @override
  String get courtThemeClubSub => 'Lacivert & altın';

  @override
  String get courtThemeClaySub => 'Roland-Garros tarzı';

  @override
  String get courtThemeHardSub => 'US Open tarzı';

  @override
  String get courtThemeGrassSub => 'Wimbledon tarzı';

  @override
  String get languageTitle => 'Dil';

  @override
  String get languageSubtitle => 'Uygulamanın dilini seç';

  @override
  String get languageName => 'Türkçe';

  @override
  String get photoUploadSoon => 'Fotoğraf yükleme yakında';

  @override
  String profileNtrpLine(String rating, String level) {
    return '🎾  NTRP $rating — $level';
  }

  @override
  String get profileNtrpUnknown => '🎾  NTRP —';

  @override
  String get editProfile => 'Profili Düzenle';

  @override
  String get statWins => 'GALİBİYET';

  @override
  String get statLosses => 'MAĞLUBIYET';

  @override
  String get statPlayed => 'OYNANDI';

  @override
  String get statRating => 'PUAN';

  @override
  String get uploadScore => 'Skorunu Yükle';

  @override
  String get scoreRequests => 'Skor Talepleri';

  @override
  String get myMatchesHeader => 'MAÇLARIM';

  @override
  String tabUpcomingCount(int count) {
    return 'Yaklaşan ($count)';
  }

  @override
  String tabPastCount(int count) {
    return 'Geçmiş ($count)';
  }

  @override
  String tabPendingCount(int count) {
    return 'Bekleyen ($count)';
  }

  @override
  String get emptyUpcoming => 'Yaklaşan maç yok';

  @override
  String get emptyPast => 'Geçmiş maç yok';

  @override
  String get emptyPending => 'Bekleyen istek yok';

  @override
  String get sectionMyGame => 'OYUNUM';

  @override
  String get reputation => 'İtibar';

  @override
  String get reputationSub => '4.9 puan · 4 değerlendirme';

  @override
  String get achievements => 'Başarılar';

  @override
  String get achievementsSub => '18 üzerinden 12 kazanıldı';

  @override
  String get myResults => 'Sonuçlarım';

  @override
  String get myResultsSub => 'Maç geçmişi ve skorlar';

  @override
  String get logResult => 'Sonuç Kaydet';

  @override
  String get logResultSub => 'Son maçını kaydet';

  @override
  String get sectionAccount => 'HESAP';

  @override
  String get editProfileSub => 'Ad, konum, biyografi, seviye güncelle';

  @override
  String get gamePreferences => 'Oyun Tercihleri';

  @override
  String get gamePreferencesSub => 'Seviye, kort türü, format';

  @override
  String get gamePreferencesSoon => 'Oyun tercihleri yakında';

  @override
  String get availability => 'Müsaitlik';

  @override
  String get sectionApp => 'UYGULAMA';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get notificationsSub => 'Maç istekleri, hatırlatmalar';

  @override
  String get courtThemeOptions => 'Kulüp / Toprak / Sert Kort / Çim';

  @override
  String get privacySecurity => 'Gizlilik ve Güvenlik';

  @override
  String get privacySecuritySub => 'Ekran kaydı, gizlilik politikası';

  @override
  String get sectionAbout => 'HAKKINDA';

  @override
  String get termsPrivacy => 'Şartlar ve Gizlilik';

  @override
  String get signOut => 'Çıkış Yap';

  @override
  String get profileLoadingRetry => 'Profil yükleniyor, lütfen tekrar deneyin';

  @override
  String get profileUpdated => 'Profil güncellendi';

  @override
  String vsOpponent(String name) {
    return 'vs $name';
  }

  @override
  String get statusUpcomingUpper => 'YAKLAŞAN';

  @override
  String get statusCompletedUpper => 'TAMAMLANDI';

  @override
  String get statusPendingUpper => 'BEKLİYOR';

  @override
  String get statusCancelledUpper => 'İPTAL';

  @override
  String get statusConfirmed => 'Onaylandı';

  @override
  String get statusCompleted => 'Tamamlandı';

  @override
  String get statusPending => 'Beklemede';

  @override
  String get statusCancelled => 'İptal Edildi';

  @override
  String get formatDoubles => 'Çiftler';

  @override
  String get formatSingles => 'Tekler';

  @override
  String get requestMatch => 'Maç İste';

  @override
  String get sort => 'Sıralama';

  @override
  String get filter => 'Filtre';

  @override
  String get upcomingMatchesHeader => 'YAKLAŞAN MAÇLAR';

  @override
  String get seeAll => 'Tümünü gör';

  @override
  String nearbyPlayersHeader(int count) {
    return '$count YAKINDA OYUNCU';
  }

  @override
  String get map => 'Harita';

  @override
  String get openLobbiesEmpty =>
      'Şu an açık maç yok. İlkini sen aç, oyuncular katılsın.';

  @override
  String get nearbyPlayersEyebrow => 'YAKINDAKI OYUNCULAR';

  @override
  String playersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oyuncu sizi bekliyor',
    );
    return '$_temp0';
  }

  @override
  String get searchNameOrLocation => 'İsim veya konum ara…';

  @override
  String winRatePercent(int percent) {
    return '$percent% galibiyet';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maç',
    );
    return '$_temp0';
  }

  @override
  String get skillShortBeginner => 'Başl.';

  @override
  String get skillShortIntermediate => 'Orta';

  @override
  String get skillShortAdvanced => 'İleri';

  @override
  String get skillShortExpert => 'Uzm.';

  @override
  String get tennisBadge => '🎾 TENİS';

  @override
  String get sortDistance => 'Mesafe';

  @override
  String get sortWins => 'Galibiyet';

  @override
  String get sortSheetSubtitle => 'Oyuncuları sıralama kriteri';

  @override
  String get apply => 'Uygula';

  @override
  String get filterTitle => 'Filtrele';

  @override
  String get clear => 'Temizle';

  @override
  String get level => 'Seviye';

  @override
  String get distance => 'Mesafe';

  @override
  String get all => 'Tümü';

  @override
  String get join => 'Katıl';

  @override
  String lobbyJoinSent(String sport) {
    return '$sport maçına katılma isteği gönderildi!';
  }

  @override
  String get authErrorRateLimit =>
      'Çok sık denedin, biraz bekleyip tekrar dene.';

  @override
  String get authErrorGeneric =>
      'Bir şeyler yanlış gitti. Lütfen tekrar deneyin.';

  @override
  String get authErrorNoAccount =>
      'Bu e-posta adresine ait bir hesap bulunamadı. Geri dönüp \"Başla\" ile kayıt olabilirsin.';

  @override
  String get authErrorInvalidEmail =>
      'Lütfen geçerli bir e-posta adresi girin.';

  @override
  String get authErrorCodeInvalidOrExpired =>
      'Kod geçersiz veya süresi dolmuş. Lütfen yeni kod isteyin.';

  @override
  String get authErrorInvalidCode => 'Geçersiz kod. Lütfen tekrar deneyin.';

  @override
  String get authErrorResendFailed =>
      'Kod gönderilemedi. Lütfen tekrar deneyin.';

  @override
  String get authCreateAccount => 'Hesap oluştur';

  @override
  String get authWelcomeBack => 'Tekrar hoş geldiniz';

  @override
  String get authEmailPromptSignUp =>
      'E-posta adresinizi girin, size tek kullanımlık kod göndereceğiz';

  @override
  String get authEmailPromptSignIn =>
      'E-posta adresinize giriş kodu göndereceğiz';

  @override
  String get authEmailLabel => 'E-POSTA ADRESİ';

  @override
  String get authEmailHint => 'siz@ornek.com';

  @override
  String get authSendCode => 'Kodu gönder';

  @override
  String get authHaveAccount => 'Zaten hesabın var mı? ';

  @override
  String get authNoAccount => 'Hesabın yok mu? ';

  @override
  String get authSignIn => 'Giriş yap';

  @override
  String get authSignUp => 'Kayıt ol';

  @override
  String get authCheckEmail => 'E-postanı kontrol et';

  @override
  String get authCodeSentTo => 'E-posta adresinize 6 haneli kod gönderdik:\n';

  @override
  String get authVerify => 'Doğrula';

  @override
  String get authResendCode => 'Kodu tekrar gönder';

  @override
  String authResendIn(int seconds) {
    return '$seconds saniye sonra tekrar gönder';
  }

  @override
  String get landingHeadline => 'Rakibini bul.';

  @override
  String get landingSubtitle => 'Seviyene uygun tenis oyuncularıyla eşleş.';

  @override
  String get landingStatPlayers => 'Oyuncu';

  @override
  String get landingStatMatchRate => 'Uyum oranı';

  @override
  String get landingStatRating => 'Puan';

  @override
  String get landingGetStarted => 'Başla';

  @override
  String get landingHaveAccount => 'Giriş yap';

  @override
  String landingConsent(String terms, String privacyPolicy) {
    return 'Devam ederek $terms kabul edip $privacyPolicy okuduğunu onaylarsın.';
  }

  @override
  String get landingPrivacyPolicyLink => 'Gizlilik Politikası\'nı';

  @override
  String get landingTermsLink => 'Kullanım Şartları\'nı';

  @override
  String get signupFinish => 'Bitir — Oynayalım 🎾';

  @override
  String get signupContinue => 'Devam';

  @override
  String get signupStep1Title => 'Kendinizden bahsedin';

  @override
  String get signupStep1Subtitle => 'Oyuncuların sizi bulmasına yardımcı olun';

  @override
  String get signupNameLabel => 'AD SOYAD';

  @override
  String get signupNameHint => 'örn. Ayşe Yılmaz';

  @override
  String get signupLocationLabel => 'KONUM';

  @override
  String get locationProvince => 'İl';

  @override
  String get locationDistrict => 'İlçe';

  @override
  String get locationSelect => 'Seç';

  @override
  String get locationSearchHint => 'Ara…';

  @override
  String get locationNoResultsHint =>
      'Mahalle değil, ilçe seçin (örn. Kurtköy → Pendik)';

  @override
  String get locationCountry => 'Ülke';

  @override
  String get locationCity => 'Şehir';

  @override
  String get locationCityNoResultsHint =>
      'Şehriniz listede yoksa en yakın büyük şehri seçin';

  @override
  String get signupStep2Title => 'Hangi sporları oynuyorsunuz?';

  @override
  String get signupStep2Subtitle => 'Uygun olanları seçin';

  @override
  String get signupStep3Title => 'Seviyeniz nedir?';

  @override
  String get signupStep3Subtitle =>
      'Dürüst olun — bu en iyi maçları bulmaya yardımcı olur';

  @override
  String get signupStep4Title => 'Genellikle ne zaman müsaitsiniz?';

  @override
  String get signupStep4Subtitle => 'Tipik müsaitliğinizi seçin';

  @override
  String get signupDaysHeader => 'GÜNLER';

  @override
  String get signupTimeOfDayHeader => 'GÜNÜN SAATİ';

  @override
  String get profileSaveFailed =>
      'Profil kaydedilemedi. Lütfen tekrar deneyin.';

  @override
  String get editAboutLabel => 'HAKKIMDA';

  @override
  String get editAboutHint => 'Oyun tarzın, sevdiğin kortlar…';

  @override
  String get editSportsLabel => 'SPORLAR';

  @override
  String get editLevelLabel => 'SEVİYE';

  @override
  String get editDaysLabel => 'MÜSAİT GÜNLER';

  @override
  String get save => 'Kaydet';

  @override
  String get createGameQuestion => 'Ne yapmak istersin?';

  @override
  String get createGameSubtitle => 'Bir seçenek seç ve hemen başla.';

  @override
  String get createGameStartMatch => 'Maç Başlat';

  @override
  String get createGameStartMatchSub => 'Belirli bir rakiple randevu oluştur.';

  @override
  String get createGamePublishOpen => 'Açık Maç Yayınla';

  @override
  String get createGamePublishOpenSub =>
      'Herkese açık bir slot oluştur, rakibini bekle.';

  @override
  String get errorNotSignedIn => 'Oturum açmanız gerekiyor';

  @override
  String get errorRecipientNotRegistered =>
      'Bu oyuncu kayıtlı değil, mesaj gönderilemez';

  @override
  String get errorMatchUpdateDenied => 'Maç durumu güncellenemedi (yetki yok)';

  @override
  String get errorUnknown => 'Bir şeyler yanlış gitti. Lütfen tekrar deneyin.';

  @override
  String get matchRequestTitle => 'Maç İsteği';

  @override
  String get format => 'Format';

  @override
  String get dateAndTime => 'Tarih & Saat';

  @override
  String get court => 'Kort';

  @override
  String get pastTimeNotAllowed => 'Geçmiş bir saat seçilemez';

  @override
  String matchRequestSentTo(String name) {
    return '$name oyuncusuna maç isteği gönderildi!';
  }

  @override
  String requestFailed(String reason) {
    return 'İstek gönderilemedi: $reason';
  }

  @override
  String get requestSent => 'İstek Gönderildi ✓';

  @override
  String get sendRequest => 'İstek Gönder 🎾';

  @override
  String get badgeFirstMatch => 'İlk Maç';

  @override
  String get badgeFirstMatchDesc => 'İlk oyununu oynadın';

  @override
  String get badgeWinStreak => 'Seri Galibiyet';

  @override
  String get badgeWinStreakDesc => 'Arka arkaya 3 galibiyet';

  @override
  String get badgeFiveStar => '5 Yıldızlı Oyuncu';

  @override
  String get badgeFiveStarDesc => 'Ortalama puan 4.8+';

  @override
  String get badgeSocialButterfly => 'Sosyal Kelebek';

  @override
  String get badgeSocialButterflyDesc => '10 oyuncuyla bağlantı kuruldu';

  @override
  String get badgeRegularPlayer => 'Düzenli Oyuncu';

  @override
  String get badgeRegularPlayerDesc => '10+ maç oynandı';

  @override
  String get badgeChampion => 'Şampiyon';

  @override
  String get badgeChampionDesc => '25+ galibiyet';

  @override
  String get badgeQuickReply => 'Hızlı Yanıt';

  @override
  String get badgeQuickReplyDesc => '1 saat içinde cevap verdi';

  @override
  String get badgeExplorer => 'Kaşif';

  @override
  String get badgeExplorerDesc => '5 farklı kortta oynandı';

  @override
  String get badgeCommunicator => 'İletişimci';

  @override
  String get badgeCommunicatorDesc => '50 mesaj gönderildi';

  @override
  String get badgeSharpshooter => 'Keskin Nişancı';

  @override
  String get badgeSharpshooterDesc => '80%+ kazanma oranı';

  @override
  String get badgeSharer => 'Paylaş';

  @override
  String get badgeSharerDesc => '5 maç sonucu paylaşıldı';

  @override
  String get badgeElite => 'Elit';

  @override
  String get badgeEliteDesc => 'İleri Seviyeye ulaşıldı';

  @override
  String get badgeTournamentPro => 'Turnuva Profesyoneli';

  @override
  String get badgeTournamentProDesc => 'Bir turnuvaya katıl';

  @override
  String get badgeLegend => 'Efsane';

  @override
  String get badgeLegendDesc => '100 maç oynandı';

  @override
  String get badgeGrandSlam => 'Grand Slam';

  @override
  String get badgeGrandSlamDesc => '4 farklı kortta galibiyet';

  @override
  String get badgeDoublesKing => 'Çiftler Kralı';

  @override
  String get badgeDoublesKingDesc => '10 çiftler maçı kazanıldı';

  @override
  String get badgeAllRounder => 'Çok Yönlü';

  @override
  String get badgeAllRounderDesc => '4 sporun tümü oynanıldı';

  @override
  String get badgeRocket => 'Roket';

  @override
  String get badgeRocketDesc => 'Puan 200+ arttırıldı';

  @override
  String achievementsEarnedOf(int earned, int total) {
    return '$earned / $total';
  }

  @override
  String get achievementsEarnedLabel => 'Başarı kazanıldı';

  @override
  String get achievementsEarnedHeader => 'KAZANILDI';

  @override
  String get achievementsLockedHeader => 'KİLİTLİ';

  @override
  String get prefMatchRequests => 'Maç İstekleri';

  @override
  String get prefMatchRequestsSub => 'Biriyle oynamak istediğinde';

  @override
  String get prefMatchConfirmations => 'Maç Onayları';

  @override
  String get prefMatchConfirmationsSub => 'İstek kabul edildiğinde';

  @override
  String get prefMatchReminders => 'Maç Hatırlatmaları';

  @override
  String get prefMatchRemindersSub => 'Planlanmış maçtan önce hatırlatma';

  @override
  String get prefMatchCancellations => 'İptal Bildirimleri';

  @override
  String get prefMatchCancellationsSub => 'Maç iptal edildiğinde';

  @override
  String get prefMessages => 'Mesajlar';

  @override
  String get prefMessagesSub => 'Diğer oyunculardan yeni mesajlar';

  @override
  String get prefNewReviews => 'Yeni Değerlendirmeler';

  @override
  String get prefNewReviewsSub => 'Biri sizi değerlendirdiğinde';

  @override
  String get prefResultConfirmed => 'Sonuç Onaylandı';

  @override
  String get prefResultConfirmedSub => 'Rakibiniz maç sonucunu onayladığında';

  @override
  String get prefNearbyPlayers => 'Yakındaki Oyuncular';

  @override
  String get prefNearbyPlayersSub => 'Bölgenize yeni oyuncular katıldığında';

  @override
  String get prefMarketing => 'Uygulama Güncellemeleri & İpuçları';

  @override
  String get prefMarketingSub => 'Yeni özellikler ve oyun ipuçları';

  @override
  String get prefSaved => 'Kaydedildi ✓';

  @override
  String get prefSectionMatches => 'MAÇLAR';

  @override
  String get prefSectionSocial => 'SOSYAL';

  @override
  String get prefSectionUpdates => 'GÜNCELLEMELER';

  @override
  String get skillAnyLevel => 'Her seviye';

  @override
  String get lobbyCreated =>
      'Açık maç oluşturuldu! Oyuncular artık katılabilir.';

  @override
  String lobbyCreateFailed(String reason) {
    return 'Maç oluşturulamadı: $reason';
  }

  @override
  String get openLobbyTitle => 'Açık Maç';

  @override
  String get openLobbyPlayersNeeded => 'KAÇ OYUNCU ARIYORSUN? (SEN HARİÇ)';

  @override
  String lobbyPlayersWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oyuncu aranıyor',
      one: '1 oyuncu aranıyor',
    );
    return '$_temp0';
  }

  @override
  String get openLobbyHeadline => 'Açık slot oluştur';

  @override
  String get openLobbySubtitle =>
      'Diğer oyuncular oturumuna katılmak için istekte bulunabilir';

  @override
  String get openLobbySport => 'SPOR';

  @override
  String get openLobbyInvitedLevel => 'DAVET EDİLEN SEVİYE';

  @override
  String get openLobbyDateTime => 'TARİH & SAAT';

  @override
  String get pickDate => 'Tarih seç';

  @override
  String get pickTime => 'Saat seç';

  @override
  String get openLobbyCourt => 'KORT';

  @override
  String get openLobbyNotes => 'NOTLAR (OPSİYONEL)';

  @override
  String get openLobbyNotesHint =>
      'ör. \"Kendi topunuzu getirin, rahat bir maç, başlangıç seviyesi hoş geldiniz\"';

  @override
  String get openLobbyPublic => 'Herkese açık maç';

  @override
  String get openLobbyPublicSub => 'Herkes katılmak için istekte bulunabilir';

  @override
  String get openLobbyCreateButton => 'Maçı Aç 🎾';

  @override
  String get onboardingGotIt => 'Anladım!';

  @override
  String get onboardingFind1 =>
      'Seviyene uygun oyuncuları bul ve maç isteği gönder.';

  @override
  String get onboardingFind2 =>
      'NTRP, galibiyet oranı ve müsaitliğe göre sırala.';

  @override
  String get onboardingFind3 => 'Filtrele, keşfet, sahaya çık.';

  @override
  String get onboardingOpenMatches1 =>
      'Oyuncu arayan maçları gör, tek dokunuşla katılma isteği gönder.';

  @override
  String get onboardingOpenMatches2 =>
      'Kendi maçını aç; oyuncular katılmak için istek göndersin.';

  @override
  String get onboardingMessages1 =>
      'Maç öncesi ve sonrası rakibinle doğrudan mesajlaş.';

  @override
  String get onboardingMessages2 => 'Tüm konuşmalarını tek ekranda takip et.';

  @override
  String get onboardingMessages3 => 'Kort detaylarını ve saati kolayca paylaş.';

  @override
  String get onboardingNotifications1 =>
      'Gelen maç isteklerini kabul et veya reddet.';

  @override
  String get onboardingNotifications2 =>
      'Skor güncellemelerini ve hatırlatıcıları buradan gör.';

  @override
  String get onboardingNotifications3 =>
      'Tüm önemli gelişmelerden anında haberdar ol.';

  @override
  String get onboardingProfile1 =>
      'NTRP seviyeni, istatistiklerini ve başarılarını görüntüle.';

  @override
  String get onboardingProfile2 =>
      'Maç geçmişini ve takvimini buradan takip et.';

  @override
  String get onboardingProfile3 =>
      'Bildirim tercihlerini ve hesap ayarlarını düzenle.';

  @override
  String get reviewCommentEmre =>
      'Harika ralliler, çok sportif — rövanş için sabırsızlanıyorum!';

  @override
  String get reviewCommentSelin =>
      'Mükemmel oyuncu, her zaman zamanında ve çok adil. Kesinlikle tavsiye ederim.';

  @override
  String get reviewCommentZeynep =>
      'Güzel maç, çekişmeli oyun. Çok rekabetçi ama her zaman dostane.';

  @override
  String get reviewCommentBerk =>
      'Maçtan gerçekten zevk aldım. Harika tavsiyeler de verdi!';

  @override
  String get reviewTagPunctual => 'Dakik';

  @override
  String get reviewTagSporty => 'Sportif';

  @override
  String get reviewTagGoodComm => 'İyi iletişim';

  @override
  String get reviewTagFairPlay => 'Adil oyun';

  @override
  String get reviewTagCompetitive => 'Rekabetçi';

  @override
  String get reviewTagFriendly => 'Dostane';

  @override
  String get reviewTagHelpful => 'Yardımsever';

  @override
  String get reputationMine => 'İtibarım';

  @override
  String reputationOf(String name) {
    return '$name İtibarı';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değerlendirme',
    );
    return '$_temp0';
  }

  @override
  String get resultWon => 'Kazandı';

  @override
  String get resultLost => 'Kaybetti';

  @override
  String ratingPoints(String delta) {
    return '$delta puan';
  }

  @override
  String get gamesTitle => 'Maçlar';

  @override
  String get tabUpcoming => 'Yaklaşan';

  @override
  String get tabPast => 'Geçmiş';

  @override
  String get newMatch => 'Yeni Maç';

  @override
  String get emptyUpcomingHint => 'Başlamak için yeni bir maç planla';

  @override
  String get message => 'Mesaj';

  @override
  String get notifFilterAll => 'Tümü';

  @override
  String get notifFilterMatches => 'Maçlar';

  @override
  String get notifFilterOther => 'Diğer';

  @override
  String actionFailed(String reason) {
    return 'İşlem başarısız: $reason';
  }

  @override
  String get groupToday => 'Bugün';

  @override
  String get groupYesterday => 'Dün';

  @override
  String get groupThisWeek => 'Bu Hafta';

  @override
  String get markAllRead => 'Tümünü oku';

  @override
  String get noNotifications => 'Bildirim yok';

  @override
  String get decline => 'Reddet';

  @override
  String get accept => 'Kabul Et';

  @override
  String get dispute => 'İtiraz Et';

  @override
  String get confirm => 'Onayla';

  @override
  String minutesAgo(int minutes) {
    return '$minutes dk önce';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours sa önce';
  }

  @override
  String get inboxFilterUnread => 'Okunmamış';

  @override
  String get inboxFilterMatchPartners => 'Maç Eşleri';

  @override
  String get editConversationsSoon => 'Konuşma düzenleme yakında';

  @override
  String get searchNameOrMessage => 'İsim veya mesaj ara…';

  @override
  String get noResults => 'Sonuç bulunamadı';

  @override
  String get noMessagesYet => 'Henüz mesaj yok';

  @override
  String minutesShort(int minutes) {
    return '${minutes}m';
  }

  @override
  String get messageSendFailed =>
      'Mesaj gönderilemedi. Tekrar denemek için mesaja dokun.';

  @override
  String get online => 'Çevrimiçi';

  @override
  String messageHint(String name) {
    return '$name ile mesajlaş…';
  }

  @override
  String get back => 'Geri';

  @override
  String matchPercentTag(int percent) {
    return '🎾 %$percent eşleşme';
  }

  @override
  String get profileWins => 'Galibiyet';

  @override
  String get profileLosses => 'Mağlubiyet';

  @override
  String get profilePlayed => 'Oynandı';

  @override
  String get profileWinPct => 'Kazanma %';

  @override
  String get seeAllReviews => '4.9 · Tüm değerlendirmeleri gör';

  @override
  String get sectionAvailability => 'MÜSAİTLİK';

  @override
  String get sectionPreferredCourts => 'TERCİH EDİLEN KORTLAR';

  @override
  String get playerSavedSoon => 'Oyuncu kaydedildi — yakında';

  @override
  String get slotFullDay => 'Tam';

  @override
  String get slotMorning => 'ÖÖ';

  @override
  String get slotAfternoon => 'ÖS';

  @override
  String get nearbyPlayersTitle => 'Yakındaki Oyuncular';

  @override
  String get mapMeMarker => 'Ben';

  @override
  String get viewProfile => 'Profili Gör';

  @override
  String logResultFailed(String reason) {
    return 'Sonuç kaydedilemedi: $reason';
  }

  @override
  String get logOpponentLabel => 'RAKİP';

  @override
  String get logGuestPlayer => 'Kayıtsız Oyuncu';

  @override
  String get logGuestPhoneHint => 'Telefon numarası (zorunlu)';

  @override
  String get logGuestNameHint => 'İsim (opsiyonel)';

  @override
  String get logYou => 'Sen';

  @override
  String get logOpponentShort => 'Rakip';

  @override
  String logSetN(int n) {
    return 'SET $n';
  }

  @override
  String get logAddSet3 => '3. seti ekle';

  @override
  String get logWinnerLabel => 'KAZANAN';

  @override
  String get logIWon => 'Ben kazandım 🏆';

  @override
  String get logOpponentWon => 'Rakip kazandı';

  @override
  String get logYouWonMatch => 'Bu maçı kazandınız!';

  @override
  String logNameWon(String name) {
    return '$name kazandı';
  }

  @override
  String get change => 'Değiştir';

  @override
  String get logSaveResult => 'Sonucu Kaydet';

  @override
  String get courtUnspecified => 'Belirtilmedi';

  @override
  String get scheduleTitle => 'Takvim';

  @override
  String get noMatchToday => 'Bu gün maç yok';

  @override
  String get noMatchTodayHint => 'Yeni rakip bul veya bir seans planla';

  @override
  String get findNewMatch => 'Yeni maç bul';

  @override
  String get playersNearYou => 'Yakınınızda 4 oyuncu mevcut';

  @override
  String get singlesMatchTitle => 'Tekler Maçı';

  @override
  String get doublesMatchTitle => 'Çiftler Maçı';

  @override
  String matchRequestSentToName(String name) {
    return '$name adlı oyuncuya maç isteği gönderildi!';
  }

  @override
  String get doublesInviteSent => 'Çiftler davetiyesi gönderildi!';

  @override
  String get pickOpponentLabel => 'RAKİP SEÇ';

  @override
  String get partnerLabel => 'TAKIMDAŞIN';

  @override
  String get sendMatchRequestButton => 'Maç İsteği Gönder 🎾';

  @override
  String get sendInviteButton => 'Davetiye Gönder 🎾';

  @override
  String get shareText => 'Maç sonucum — Korta gel! 🎾 kortagel.com';

  @override
  String get shareFailed => 'Paylaşılamadı. Tekrar deneyin.';

  @override
  String get matchResultTitle => 'Maç Sonucu';

  @override
  String get sharing => 'Paylaşılıyor…';

  @override
  String get shareResult => 'Sonucu Paylaş 🎾';

  @override
  String get done => 'Tamam';

  @override
  String get victory => 'Zafer 🏆';

  @override
  String get defeat => 'Yenilgi';

  @override
  String get errorOwnLobby => 'Bu senin kendi maçın';

  @override
  String get errorAlreadyRequested => 'Bu maça zaten katılma isteği gönderdin';

  @override
  String get lobbyYours => 'Senin maçın';

  @override
  String get lobbyRequested => 'İstek gönderildi';

  @override
  String get errorLobbyQueueFull =>
      'Bu maçta bekleyen istek sınırına ulaşıldı. Organizatör yanıtlayınca tekrar dene.';

  @override
  String get errorLobbyFull => 'Bu maçın kadrosu dolu.';

  @override
  String get errorLobbyClosed => 'Bu maç artık istek almıyor.';

  @override
  String get lobbyQueueFull => 'Şimdilik dolu';

  @override
  String get lobbyQueueFullHint => 'Organizatör yanıtlayınca yer açılır';

  @override
  String get lobbyRosterFull => 'Kadro dolu';

  @override
  String get lobbyManage => 'Yönet';

  @override
  String lobbyCounts(int accepted, int capacity, int pending) {
    return '$accepted/$capacity kabul · $pending bekleyen';
  }

  @override
  String get lobbyManageTitle => 'Maç yönetimi';

  @override
  String get lobbyPendingSection => 'Bekleyen istekler';

  @override
  String get lobbyAcceptedSection => 'Kabul edilenler';

  @override
  String get lobbyNoParticipants => 'Henüz istek yok.';

  @override
  String get lobbyAccept => 'Kabul et';

  @override
  String get lobbyDecline => 'Reddet';

  @override
  String get lobbyMessage => 'Mesaj';

  @override
  String get lobbyRemove => 'Çıkar';

  @override
  String get lobbyRemoveTitle => 'Oyuncuyu çıkar?';

  @override
  String lobbyRemoveBody(String name) {
    return '$name çıkarılacak, isteği iptal edilecek ve bilgilendirilecek.';
  }

  @override
  String get lobbyClose => 'Maçı kapat';

  @override
  String get lobbyCloseTitle => 'Maç kapatılsın mı?';

  @override
  String get lobbyCloseBody =>
      'Yeni istek alınmaz, bekleyen istekler reddedilir. Kabul ettiklerinin maçı korunur.';

  @override
  String get lobbyClosedDone => 'Maç kapatıldı.';

  @override
  String get lobbyRemovedDone => 'Oyuncu maçtan çıkarıldı.';

  @override
  String get lobbyAcceptedDone => 'İstek kabul edildi.';

  @override
  String get lobbyDeclinedDone => 'İstek reddedildi.';

  @override
  String get lobbyJoined => 'Katıldın';

  @override
  String get lobbyMatched => 'Eşleşti';

  @override
  String lobbyIncomingRequests(int count) {
    return '$count istek';
  }

  @override
  String get lobbyShare => 'Davet et';

  @override
  String get lobbyShareInvite => 'Davet linkini paylaş';

  @override
  String lobbyShareText(String sport, String when, String court, String link) {
    return '$sport oynamaya var mısın? 🎾 $when · $court\nKorta gel! maçına katıl: $link';
  }

  @override
  String get lobbyLinkCopied =>
      'Davet linki kopyalandı — WhatsApp\'a yapıştır.';

  @override
  String get lobbyLinkTitle => 'Maç daveti';

  @override
  String lobbyLinkOrganiser(String name) {
    return 'Organizatör: $name';
  }

  @override
  String get lobbyLinkUnavailable => 'Bu maç artık açık değil';

  @override
  String get lobbyLinkUnavailableHint =>
      'Kapanmış, dolmuş ya da silinmiş olabilir. Diğer açık maçlara göz at.';

  @override
  String get lobbyLinkBrowse => 'Açık maçlara göz at';

  @override
  String get lobbyLinkLoadFailed =>
      'Maç yüklenemedi. Bağlantını kontrol edip tekrar dene.';

  @override
  String get lobbyLinkRetry => 'Tekrar dene';

  @override
  String get lobbyLinkSignUpToJoin => 'Kaydol ve katıl';

  @override
  String get lobbyLinkSignedOutHint =>
      'Katılmak için ücretsiz hesap aç — 1 dakika sürer.';

  @override
  String get requestIncomingLabel => 'Sana gelen istek';

  @override
  String get requestSentLabel => 'Yanıt bekleniyor';

  @override
  String matchDetailMessage(String name) {
    return '$name ile mesajlaş';
  }

  @override
  String get matchDetailRespondHint =>
      'Kabul veya Reddet için Bildirimler sekmesine bak.';

  @override
  String get signupNameNeedsSurname => 'Adını ve soyadını birlikte yaz';

  @override
  String get signupSaveFailed => 'Profilin kaydedilemedi, tekrar dene';

  @override
  String get emptyPastHint => 'Tamamlanan maçların burada görünür';

  @override
  String get installBannerTitle => 'Korta gel! uygulamasını yükle';

  @override
  String get installBannerBody => 'Uygulama gibi tek dokunuşla aç.';

  @override
  String get installBannerAction => 'Ekle';

  @override
  String get installBannerDismiss => 'Kapat';

  @override
  String get installIosTitle => 'Ana ekrana ekle';

  @override
  String get installIosStep1 => 'Tarayıcının Paylaş simgesine dokun.';

  @override
  String get installIosStep2 => 'Listeden “Ana Ekrana Ekle”yi seç.';

  @override
  String get installIosStep3 => 'Sağ üstteki “Ekle”ye dokun.';

  @override
  String get installIosDone => 'Tamam';

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteAccountTitle => 'Hesabını silmek istiyor musun?';

  @override
  String get deleteAccountBody =>
      'Profilin, maçların, mesajların ve bildirimlerin kalıcı olarak silinir. Bekleyen maçların ve açtığın açık maçlar iptal edilir, diğer oyunculara haber verilir. Bu işlem geri alınamaz.';

  @override
  String get deleteAccountWord => 'ONAYLA';

  @override
  String deleteAccountTypeHint(String word) {
    return 'Onaylamak için $word yaz';
  }

  @override
  String get deleteAccountConfirm => 'Hesabımı kalıcı olarak sil';

  @override
  String get errorDeleteAccount =>
      'Hesap silinemedi. Lütfen tekrar dene; sorun sürerse support@kortagel.com adresine yaz.';

  @override
  String get clarityConsentTitle =>
      'Uygulamayı geliştirmemize yardım eder misiniz?';

  @override
  String get clarityConsentBody =>
      'İzin verirseniz Microsoft Clarity, uygulamada nasıl dokunup kaydırdığınızı kaydeder (ekran kaydı, ses yok); böylece kafa karıştıran ekranları görürüz. Mesajlar, e-posta ve telefon alanları gizlenir; kayıtlar hesabınıza bağlanmaz. Veriler Türkiye dışındaki Microsoft sunucularında işlenir. Bunu istediğiniz zaman Profil → Gizlilik ve Güvenlik bölümünden değiştirebilirsiniz.';

  @override
  String get clarityConsentAllow => 'İzin ver';

  @override
  String get clarityConsentDecline => 'Hayır, teşekkürler';

  @override
  String get clarityToggleTitle => 'Uygulamayı geliştirmeye yardım et';

  @override
  String get clarityToggleSub =>
      'Ekran kayıtlarını Microsoft Clarity ile paylaş';

  @override
  String get privacyPolicyLink => 'Gizlilik politikasını oku';

  @override
  String get courtTypeLabel => 'KORT TİPİ';

  @override
  String get courtTypeOutdoor => 'Açık';

  @override
  String get courtTypeIndoor => 'Kapalı';

  @override
  String get courtTypeAny => 'Fark etmez';

  @override
  String get courtOutdoorDisplay => 'Açık kort';

  @override
  String get courtIndoorDisplay => 'Kapalı kort';

  @override
  String get pickCourtHint => 'Kort seç';

  @override
  String termsConsentLabel(String terms, String privacyPolicy) {
    return '$terms ve $privacyPolicy okudum, kabul ediyorum.';
  }

  @override
  String get termsConsentTermsLink => 'Kullanım Şartları\'nı';

  @override
  String get termsConsentPrivacyLink => 'Gizlilik Politikası\'nı';

  @override
  String get termsGateTitle => 'Kullanım Şartları';

  @override
  String get termsGateBody =>
      'Devam etmek için Kullanım Şartları\'nı kabul etmen gerekiyor.';

  @override
  String get termsGateContinue => 'Devam';

  @override
  String get termsOfUseLink => 'Kullanım şartlarını oku';

  @override
  String get errorBlocked => 'Bu oyuncu müsait değil.';

  @override
  String get blockUser => 'Engelle';

  @override
  String get unblockUser => 'Engeli kaldır';

  @override
  String blockConfirmTitle(String name) {
    return '$name engellensin mi?';
  }

  @override
  String get blockConfirmBody =>
      'Birbirinize mesaj ve maç isteği gönderemeyeceksiniz, birbirinizin listelerinde de görünmeyeceksiniz. Karşı tarafa bildirim gitmez.';

  @override
  String blockedToast(String name) {
    return 'Engellendi: $name';
  }

  @override
  String unblockedToast(String name) {
    return 'Engel kaldırıldı: $name';
  }

  @override
  String blockedChatBar(String name) {
    return '$name engellendi';
  }

  @override
  String get blockedUsersTitle => 'Engellenen kullanıcılar';

  @override
  String get blockedUsersSub =>
      'Engellediğin kişiler sana mesaj ya da istek gönderemez';

  @override
  String get blockedUsersEmpty => 'Kimseyi engellemedin.';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get reportUser => 'Şikâyet et';

  @override
  String get reportMessage => 'Mesajı şikâyet et';

  @override
  String reportSheetTitle(String name) {
    return 'Şikâyet et: $name';
  }

  @override
  String get reportSheetSub =>
      'Şikâyetleri 24 saat içinde inceliyoruz. Kimin şikâyet ettiği karşı tarafa söylenmez.';

  @override
  String get reportReasonHarassment => 'Taciz veya zorbalık';

  @override
  String get reportReasonHate => 'Nefret söylemi';

  @override
  String get reportReasonSexual => 'Cinsel içerik';

  @override
  String get reportReasonSpam => 'Spam veya dolandırıcılık';

  @override
  String get reportReasonFakeProfile => 'Sahte profil';

  @override
  String get reportReasonOther => 'Diğer';

  @override
  String get reportDetailsHint => 'Ayrıntı ekle (isteğe bağlı)';

  @override
  String get reportSend => 'Şikâyeti gönder';

  @override
  String get reportSentToast => 'Teşekkürler, inceleyeceğiz.';

  @override
  String reportAlsoBlockTitle(String name) {
    return '$name ayrıca engellensin mi?';
  }
}
