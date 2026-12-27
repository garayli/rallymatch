// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Korta gel!';

  @override
  String get sportTennis => 'テニス';

  @override
  String get sportTennisSub => 'シングルス・ダブルス';

  @override
  String get sportPadel => 'パデル';

  @override
  String get sportPadelSub => 'ラケットスポーツ';

  @override
  String get sportBadminton => 'バドミントン';

  @override
  String get sportBadmintonSub => '屋内・屋外';

  @override
  String get sportSquash => 'スカッシュ';

  @override
  String get sportSquashSub => 'コートスポーツ';

  @override
  String get skillBeginner => '初級';

  @override
  String get skillBeginnerSub => '1年未満 — 基本を練習中';

  @override
  String get skillIntermediate => '中級';

  @override
  String get skillIntermediateSub => '1〜4年 — ラリーが楽に続く';

  @override
  String get skillAdvanced => '上級';

  @override
  String get skillAdvancedSub => '競技レベル — 総合力が高い';

  @override
  String get skillExpert => 'エキスパート';

  @override
  String get skillExpertSub => '大会レベル — トップクラスのプレー';

  @override
  String get dayMon => '月';

  @override
  String get dayTue => '火';

  @override
  String get dayWed => '水';

  @override
  String get dayThu => '木';

  @override
  String get dayFri => '金';

  @override
  String get daySat => '土';

  @override
  String get daySun => '日';

  @override
  String get timeMorning => '午前';

  @override
  String get timeAfternoon => '午後';

  @override
  String get timeEvening => '夜';

  @override
  String get courtThemeClub => 'クラブ';

  @override
  String get courtThemeClay => 'クレー';

  @override
  String get courtThemeHard => 'ハードコート';

  @override
  String get courtThemeGrass => 'グラス';

  @override
  String get navFindOpponent => '相手を探す';

  @override
  String get navOpenMatches => '募集中';

  @override
  String get openMatchesTitle => '募集中の試合';

  @override
  String get openMatchesMine => '自分が募集中の試合';

  @override
  String get openMatchesOthers => 'その他の募集中の試合';

  @override
  String get openMatchesSport => 'スポーツ';

  @override
  String get openMatchesDate => '日付';

  @override
  String get openMatchesNext7Days => '今後7日間';

  @override
  String get openMatchesSortSoonest => '日時が近い順';

  @override
  String get openMatchesSortMostSpots => '空き枠が多い順';

  @override
  String get openMatchesNoFilterMatch => '条件に合う募集中の試合はありません。';

  @override
  String get openMatchesNoOthers => '今はほかのプレイヤーの募集中の試合はありません。';

  @override
  String get openMatchesPlayersFilter => '募集人数';

  @override
  String get courtFieldLabel => 'コート名';

  @override
  String get courtFieldHint => 'コート名を入力';

  @override
  String courtDidYouMean(String name) {
    return 'もしかして：$name';
  }

  @override
  String get openMatchesCityFilter => '都市';

  @override
  String openMatchesMyCity(String city) {
    return '自分の都市（$city）';
  }

  @override
  String get openMatchesAllCities => 'すべての都市を表示';

  @override
  String openMatchesNoneInCity(String city) {
    return '$cityで募集中の試合はありません。';
  }

  @override
  String get navMessages => 'メッセージ';

  @override
  String get navNotifications => '通知';

  @override
  String get navProfile => 'プロフィール';

  @override
  String get createMatchFab => '試合を作成';

  @override
  String get matchBadgeLabel => 'マッチ';

  @override
  String get requestShort => '申請';

  @override
  String get profileCompleteTitle => 'プロフィールを完成させましょう';

  @override
  String profilePercentDone(int percent) {
    return '$percent% 完了';
  }

  @override
  String profileMissing(String items) {
    return '未入力：$items';
  }

  @override
  String get missingBio => '自己紹介';

  @override
  String get missingAvailability => 'プレー可能な時間';

  @override
  String get missingSport => 'スポーツ';

  @override
  String get missingLevel => 'レベル';

  @override
  String get profileSetSchedule => '週のスケジュールを設定';

  @override
  String get profileTitle => 'マイプロフィール';

  @override
  String get courtThemeTitle => 'コートテーマ';

  @override
  String get courtThemeSubtitle => 'アプリのカラーテーマを選択';

  @override
  String get courtThemeClubSub => 'ネイビー＆ゴールド';

  @override
  String get courtThemeClaySub => 'ローランギャロス風';

  @override
  String get courtThemeHardSub => '全米オープン風';

  @override
  String get courtThemeGrassSub => 'ウィンブルドン風';

  @override
  String get languageTitle => '言語';

  @override
  String get languageSubtitle => 'アプリの言語を選択';

  @override
  String get languageName => '日本語';

  @override
  String get photoUploadSoon => '写真のアップロードは近日公開';

  @override
  String profileNtrpLine(String rating, String level) {
    return '🎾  NTRP $rating — $level';
  }

  @override
  String get profileNtrpUnknown => '🎾  NTRP —';

  @override
  String get editProfile => 'プロフィールを編集';

  @override
  String get statWins => '勝';

  @override
  String get statLosses => '敗';

  @override
  String get statPlayed => '試合数';

  @override
  String get statRating => 'レーティング';

  @override
  String get uploadScore => 'スコアを登録';

  @override
  String get scoreRequests => 'スコア承認依頼';

  @override
  String get myMatchesHeader => 'マイ試合';

  @override
  String tabUpcomingCount(int count) {
    return '予定 ($count)';
  }

  @override
  String tabPastCount(int count) {
    return '過去 ($count)';
  }

  @override
  String tabPendingCount(int count) {
    return '保留中 ($count)';
  }

  @override
  String get emptyUpcoming => '予定されている試合はありません';

  @override
  String get emptyPast => '過去の試合はありません';

  @override
  String get emptyPending => '保留中の申請はありません';

  @override
  String get sectionMyGame => 'マイゲーム';

  @override
  String get reputation => '評価';

  @override
  String get reputationSub => '評価 4.9 · レビュー 4 件';

  @override
  String get achievements => '実績';

  @override
  String get achievementsSub => '18個中12個を獲得';

  @override
  String get myResults => 'マイ戦績';

  @override
  String get myResultsSub => '試合履歴とスコア';

  @override
  String get logResult => '結果を記録';

  @override
  String get logResultSub => '直近の試合を記録';

  @override
  String get sectionAccount => 'アカウント';

  @override
  String get editProfileSub => '名前・地域・自己紹介・レベルを更新';

  @override
  String get gamePreferences => 'プレー設定';

  @override
  String get gamePreferencesSub => 'レベル、コートの種類、形式';

  @override
  String get gamePreferencesSoon => 'プレー設定は近日公開';

  @override
  String get availability => 'プレー可能な時間';

  @override
  String get sectionApp => 'アプリ';

  @override
  String get notifications => '通知';

  @override
  String get notificationsSub => '試合の申請、リマインダー';

  @override
  String get courtThemeOptions => 'クラブ / クレー / ハードコート / グラス';

  @override
  String get privacySecurity => 'プライバシーとセキュリティ';

  @override
  String get privacySecuritySub => '画面録画、プライバシーポリシー';

  @override
  String get sectionAbout => '情報';

  @override
  String get termsPrivacy => '利用規約とプライバシー';

  @override
  String get signOut => 'ログアウト';

  @override
  String get profileLoadingRetry => 'プロフィールを読み込み中です。もう一度お試しください';

  @override
  String get profileUpdated => 'プロフィールを更新しました';

  @override
  String vsOpponent(String name) {
    return 'vs $name';
  }

  @override
  String get statusUpcomingUpper => '予定';

  @override
  String get statusCompletedUpper => '完了';

  @override
  String get statusPendingUpper => '保留中';

  @override
  String get statusCancelledUpper => 'キャンセル';

  @override
  String get statusConfirmed => '確定';

  @override
  String get statusCompleted => '完了';

  @override
  String get statusPending => '保留中';

  @override
  String get statusCancelled => 'キャンセル';

  @override
  String get formatDoubles => 'ダブルス';

  @override
  String get formatSingles => 'シングルス';

  @override
  String get requestMatch => '試合を申し込む';

  @override
  String get sort => '並べ替え';

  @override
  String get filter => '絞り込み';

  @override
  String get upcomingMatchesHeader => '予定の試合';

  @override
  String get seeAll => 'すべて見る';

  @override
  String nearbyPlayersHeader(int count) {
    return '近くのプレーヤー $count 人';
  }

  @override
  String get map => '地図';

  @override
  String get openLobbiesEmpty => '募集中の試合はまだありません。作成してプレイヤーを募集しましょう。';

  @override
  String get nearbyPlayersEyebrow => '近くのプレーヤー';

  @override
  String playersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人のプレーヤーがあなたを待っています',
    );
    return '$_temp0';
  }

  @override
  String get searchNameOrLocation => '名前や地域で検索…';

  @override
  String winRatePercent(int percent) {
    return '勝率 $percent%';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 試合',
    );
    return '$_temp0';
  }

  @override
  String get skillShortBeginner => '初';

  @override
  String get skillShortIntermediate => '中';

  @override
  String get skillShortAdvanced => '上';

  @override
  String get skillShortExpert => '達';

  @override
  String get tennisBadge => '🎾 テニス';

  @override
  String get sortDistance => '距離';

  @override
  String get sortWins => '勝利数';

  @override
  String get sortSheetSubtitle => 'プレーヤーの並び順';

  @override
  String get apply => '適用';

  @override
  String get filterTitle => '絞り込み';

  @override
  String get clear => 'クリア';

  @override
  String get level => 'レベル';

  @override
  String get distance => '距離';

  @override
  String get all => 'すべて';

  @override
  String get join => '参加';

  @override
  String lobbyJoinSent(String sport) {
    return '$sportの試合に参加リクエストを送りました！';
  }

  @override
  String get authErrorRateLimit => '試行回数が多すぎます。しばらくしてからもう一度お試しください。';

  @override
  String get authErrorGeneric => '問題が発生しました。もう一度お試しください。';

  @override
  String get authErrorNoAccount =>
      'このメールアドレスのアカウントが見つかりません。戻って「はじめる」から登録してください。';

  @override
  String get authErrorInvalidEmail => '有効なメールアドレスを入力してください。';

  @override
  String get authErrorCodeInvalidOrExpired =>
      'コードが無効か、期限切れです。新しいコードをリクエストしてください。';

  @override
  String get authErrorInvalidCode => 'コードが正しくありません。もう一度お試しください。';

  @override
  String get authErrorResendFailed => 'コードを送信できませんでした。もう一度お試しください。';

  @override
  String get authCreateAccount => 'アカウント作成';

  @override
  String get authWelcomeBack => 'おかえりなさい';

  @override
  String get authEmailPromptSignUp => 'メールアドレスを入力してください。ワンタイムコードをお送りします';

  @override
  String get authEmailPromptSignIn => 'ログイン用のコードをメールでお送りします';

  @override
  String get authEmailLabel => 'メールアドレス';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authSendCode => 'コードを送信';

  @override
  String get authHaveAccount => 'アカウントをお持ちですか？';

  @override
  String get authNoAccount => 'アカウントをお持ちでないですか？';

  @override
  String get authSignIn => 'ログイン';

  @override
  String get authSignUp => '新規登録';

  @override
  String get authCheckEmail => 'メールをご確認ください';

  @override
  String get authCodeSentTo => '6桁のコードを次のメールアドレスに送信しました：\n';

  @override
  String get authVerify => '確認';

  @override
  String get authResendCode => 'コードを再送信';

  @override
  String authResendIn(int seconds) {
    return '$seconds秒後に再送信';
  }

  @override
  String get landingHeadline => '対戦相手を見つけよう。';

  @override
  String get landingSubtitle => 'レベルの合うテニス仲間とマッチングしよう。';

  @override
  String get landingStatPlayers => 'プレーヤー';

  @override
  String get landingStatMatchRate => 'マッチ率';

  @override
  String get landingStatRating => '評価';

  @override
  String get landingGetStarted => 'はじめる';

  @override
  String get landingHaveAccount => 'ログイン';

  @override
  String landingConsent(String terms, String privacyPolicy) {
    return '続行すると、$termsに同意し、$privacyPolicyを読んだものとみなされます。';
  }

  @override
  String get landingPrivacyPolicyLink => 'プライバシーポリシー';

  @override
  String get landingTermsLink => '利用規約';

  @override
  String get signupFinish => '完了 — プレーしよう 🎾';

  @override
  String get signupContinue => '続ける';

  @override
  String get signupStep1Title => 'あなたについて教えてください';

  @override
  String get signupStep1Subtitle => 'プレーヤーに見つけてもらいやすくなります';

  @override
  String get signupNameLabel => '氏名';

  @override
  String get signupNameHint => '例：山田 太郎';

  @override
  String get signupLocationLabel => '地域';

  @override
  String get locationProvince => '都道府県';

  @override
  String get locationDistrict => '市区町村';

  @override
  String get locationSelect => '選択';

  @override
  String get locationSearchHint => '検索…';

  @override
  String get locationNoResultsHint => '町名ではなく、市区町村を選んでください（例：Kurtköy → Pendik）';

  @override
  String get locationCountry => '国';

  @override
  String get locationCity => '都市';

  @override
  String get locationCityNoResultsHint => '見つからない場合は、近くの大きな都市を選んでください';

  @override
  String get signupStep2Title => 'どのスポーツをプレーしますか？';

  @override
  String get signupStep2Subtitle => '当てはまるものをすべて選択';

  @override
  String get signupStep3Title => 'あなたのレベルは？';

  @override
  String get signupStep3Subtitle => '正直に選んでください — 合う相手が見つかりやすくなります';

  @override
  String get signupStep4Title => '普段いつプレーできますか？';

  @override
  String get signupStep4Subtitle => 'よく空いている時間を選択';

  @override
  String get signupDaysHeader => '曜日';

  @override
  String get signupTimeOfDayHeader => '時間帯';

  @override
  String get profileSaveFailed => 'プロフィールを保存できませんでした。もう一度お試しください。';

  @override
  String get editAboutLabel => '自己紹介';

  @override
  String get editAboutHint => 'プレースタイル、好きなコートなど…';

  @override
  String get editSportsLabel => 'スポーツ';

  @override
  String get editLevelLabel => 'レベル';

  @override
  String get editDaysLabel => 'プレー可能な曜日';

  @override
  String get save => '保存';

  @override
  String get createGameQuestion => '何をしますか？';

  @override
  String get createGameSubtitle => '選んで始めましょう。';

  @override
  String get createGameStartMatch => '試合を設定';

  @override
  String get createGameStartMatchSub => '特定の相手と日時を決めます。';

  @override
  String get createGamePublishOpen => '公開試合を募集';

  @override
  String get createGamePublishOpenSub => '公開の枠を作って、相手を待ちます。';

  @override
  String get errorNotSignedIn => 'ログインが必要です';

  @override
  String get errorRecipientNotRegistered => 'このプレーヤーは未登録のため、メッセージを送れません';

  @override
  String get errorMatchUpdateDenied => '試合を更新できませんでした（権限がありません）';

  @override
  String get errorUnknown => '問題が発生しました。もう一度お試しください。';

  @override
  String get matchRequestTitle => '試合の申し込み';

  @override
  String get format => '形式';

  @override
  String get dateAndTime => '日時';

  @override
  String get court => 'コート';

  @override
  String get pastTimeNotAllowed => '過去の時間は選べません';

  @override
  String matchRequestSentTo(String name) {
    return '$nameさんに試合を申し込みました！';
  }

  @override
  String requestFailed(String reason) {
    return '申し込みを送信できませんでした：$reason';
  }

  @override
  String get requestSent => '送信しました ✓';

  @override
  String get sendRequest => '申し込みを送る 🎾';

  @override
  String get badgeFirstMatch => '初試合';

  @override
  String get badgeFirstMatchDesc => '初めての試合をプレーしました';

  @override
  String get badgeWinStreak => '連勝中';

  @override
  String get badgeWinStreakDesc => '3連勝';

  @override
  String get badgeFiveStar => '5つ星プレーヤー';

  @override
  String get badgeFiveStarDesc => '平均評価 4.8 以上';

  @override
  String get badgeSocialButterfly => '社交家';

  @override
  String get badgeSocialButterflyDesc => '10人のプレーヤーとつながった';

  @override
  String get badgeRegularPlayer => '常連プレーヤー';

  @override
  String get badgeRegularPlayerDesc => '10試合以上プレー';

  @override
  String get badgeChampion => 'チャンピオン';

  @override
  String get badgeChampionDesc => '25勝以上';

  @override
  String get badgeQuickReply => '即レス';

  @override
  String get badgeQuickReplyDesc => '1時間以内に返信';

  @override
  String get badgeExplorer => '探検家';

  @override
  String get badgeExplorerDesc => '5つの異なるコートでプレー';

  @override
  String get badgeCommunicator => 'コミュニケーター';

  @override
  String get badgeCommunicatorDesc => 'メッセージを50通送信';

  @override
  String get badgeSharpshooter => '名手';

  @override
  String get badgeSharpshooterDesc => '勝率80%以上';

  @override
  String get badgeSharer => 'シェア上手';

  @override
  String get badgeSharerDesc => '試合結果を5回シェア';

  @override
  String get badgeElite => 'エリート';

  @override
  String get badgeEliteDesc => '上級レベルに到達';

  @override
  String get badgeTournamentPro => '大会常連';

  @override
  String get badgeTournamentProDesc => '大会に参加する';

  @override
  String get badgeLegend => 'レジェンド';

  @override
  String get badgeLegendDesc => '100試合をプレー';

  @override
  String get badgeGrandSlam => 'グランドスラム';

  @override
  String get badgeGrandSlamDesc => '4つの異なるコートで勝利';

  @override
  String get badgeDoublesKing => 'ダブルスキング';

  @override
  String get badgeDoublesKingDesc => 'ダブルスで10勝';

  @override
  String get badgeAllRounder => 'オールラウンダー';

  @override
  String get badgeAllRounderDesc => '4つのスポーツすべてをプレー';

  @override
  String get badgeRocket => 'ロケット';

  @override
  String get badgeRocketDesc => 'レーティングが200以上アップ';

  @override
  String achievementsEarnedOf(int earned, int total) {
    return '$earned / $total';
  }

  @override
  String get achievementsEarnedLabel => '獲得した実績';

  @override
  String get achievementsEarnedHeader => '獲得済み';

  @override
  String get achievementsLockedHeader => '未獲得';

  @override
  String get prefMatchRequests => '試合の申し込み';

  @override
  String get prefMatchRequestsSub => '誰かがあなたと対戦したいとき';

  @override
  String get prefMatchConfirmations => '試合の確定';

  @override
  String get prefMatchConfirmationsSub => '申し込みが承認されたとき';

  @override
  String get prefMatchReminders => '試合のリマインダー';

  @override
  String get prefMatchRemindersSub => '予定している試合の前にお知らせ';

  @override
  String get prefMatchCancellations => 'キャンセル通知';

  @override
  String get prefMatchCancellationsSub => '試合がキャンセルされたとき';

  @override
  String get prefMessages => 'メッセージ';

  @override
  String get prefMessagesSub => '他のプレーヤーからの新着メッセージ';

  @override
  String get prefNewReviews => '新しいレビュー';

  @override
  String get prefNewReviewsSub => '誰かがあなたを評価したとき';

  @override
  String get prefResultConfirmed => '結果の確定';

  @override
  String get prefResultConfirmedSub => '対戦相手が結果を承認したとき';

  @override
  String get prefNearbyPlayers => '近くのプレーヤー';

  @override
  String get prefNearbyPlayersSub => 'あなたの地域に新しいプレーヤーが参加したとき';

  @override
  String get prefMarketing => 'アプリの更新とヒント';

  @override
  String get prefMarketingSub => '新機能やプレーのヒント';

  @override
  String get prefSaved => '保存しました ✓';

  @override
  String get prefSectionMatches => '試合';

  @override
  String get prefSectionSocial => 'ソーシャル';

  @override
  String get prefSectionUpdates => 'お知らせ';

  @override
  String get skillAnyLevel => '全レベル';

  @override
  String get lobbyCreated => 'オープン試合を作成しました！プレーヤーが参加できます。';

  @override
  String lobbyCreateFailed(String reason) {
    return '試合を作成できませんでした：$reason';
  }

  @override
  String get openLobbyTitle => 'オープン試合';

  @override
  String get openLobbyPlayersNeeded => '何人のプレイヤーを募集しますか？（あなたを除く）';

  @override
  String lobbyPlayersWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人募集中',
    );
    return '$_temp0';
  }

  @override
  String get openLobbyHeadline => '公開の枠を作成';

  @override
  String get openLobbySubtitle => '他のプレーヤーがあなたのセッションへの参加を申請できます';

  @override
  String get openLobbySport => 'スポーツ';

  @override
  String get openLobbyInvitedLevel => '募集レベル';

  @override
  String get openLobbyDateTime => '日時';

  @override
  String get pickDate => '日付を選択';

  @override
  String get pickTime => '時間を選択';

  @override
  String get openLobbyCourt => 'コート';

  @override
  String get openLobbyNotes => 'メモ（任意）';

  @override
  String get openLobbyNotesHint => '例：「ボール持参、気軽に楽しみたい、初心者歓迎」';

  @override
  String get openLobbyPublic => '公開試合';

  @override
  String get openLobbyPublicSub => '誰でも参加を申請できます';

  @override
  String get openLobbyCreateButton => '試合を作成 🎾';

  @override
  String get onboardingGotIt => 'OK！';

  @override
  String get onboardingFind1 => '同じレベルのプレーヤーを見つけて、試合を申し込みましょう。';

  @override
  String get onboardingFind2 => 'NTRP、勝率、プレー可能な時間で並べ替えできます。';

  @override
  String get onboardingFind3 => '絞り込んで探して、コートへ行きましょう。';

  @override
  String get onboardingOpenMatches1 => 'プレイヤーを募集中の試合を見て、ワンタップで参加を申請。';

  @override
  String get onboardingOpenMatches2 => '自分の試合を作成して、参加申請を受け付けましょう。';

  @override
  String get onboardingMessages1 => '試合の前後に、対戦相手へ直接メッセージを送れます。';

  @override
  String get onboardingMessages2 => 'すべてのやり取りを一か所でチェック。';

  @override
  String get onboardingMessages3 => 'コートの情報や時間も簡単に共有できます。';

  @override
  String get onboardingNotifications1 => '届いた試合の申し込みを承認または辞退できます。';

  @override
  String get onboardingNotifications2 => 'スコアの更新やリマインダーはここで確認できます。';

  @override
  String get onboardingNotifications3 => '大事なお知らせをすぐにキャッチ。';

  @override
  String get onboardingProfile1 => 'NTRPレベル、成績、実績を確認できます。';

  @override
  String get onboardingProfile2 => '試合履歴とスケジュールをここで管理できます。';

  @override
  String get onboardingProfile3 => '通知設定とアカウント設定を編集できます。';

  @override
  String get reviewCommentEmre => '素晴らしいラリーで、とてもスポーツマンらしい方でした。ぜひまたお願いします！';

  @override
  String get reviewCommentSelin => '素晴らしいプレーヤーです。時間に正確でとてもフェア。おすすめです。';

  @override
  String get reviewCommentZeynep => '接戦で楽しい試合でした。真剣勝負なのに、いつも感じがいいです。';

  @override
  String get reviewCommentBerk => 'とても楽しい試合でした。素敵なアドバイスもいただきました！';

  @override
  String get reviewTagPunctual => '時間厳守';

  @override
  String get reviewTagSporty => 'スポーツマン';

  @override
  String get reviewTagGoodComm => '連絡がスムーズ';

  @override
  String get reviewTagFairPlay => 'フェアプレー';

  @override
  String get reviewTagCompetitive => '負けず嫌い';

  @override
  String get reviewTagFriendly => 'フレンドリー';

  @override
  String get reviewTagHelpful => '親切';

  @override
  String get reputationMine => 'マイ評価';

  @override
  String reputationOf(String name) {
    return '$nameさんの評価';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'レビュー $count 件',
    );
    return '$_temp0';
  }

  @override
  String get resultWon => '勝ち';

  @override
  String get resultLost => '負け';

  @override
  String ratingPoints(String delta) {
    return '$delta pt';
  }

  @override
  String get gamesTitle => '試合';

  @override
  String get tabUpcoming => '予定';

  @override
  String get tabPast => '過去';

  @override
  String get newMatch => '新しい試合';

  @override
  String get emptyUpcomingHint => '新しい試合を予定してみましょう';

  @override
  String get message => 'メッセージ';

  @override
  String get notifFilterAll => 'すべて';

  @override
  String get notifFilterMatches => '試合';

  @override
  String get notifFilterOther => 'その他';

  @override
  String actionFailed(String reason) {
    return '操作に失敗しました：$reason';
  }

  @override
  String get groupToday => '今日';

  @override
  String get groupYesterday => '昨日';

  @override
  String get groupThisWeek => '今週';

  @override
  String get markAllRead => 'すべて既読にする';

  @override
  String get noNotifications => '通知はありません';

  @override
  String get decline => '辞退';

  @override
  String get accept => '承認';

  @override
  String get dispute => '異議あり';

  @override
  String get confirm => '確認';

  @override
  String minutesAgo(int minutes) {
    return '$minutes分前';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours時間前';
  }

  @override
  String get inboxFilterUnread => '未読';

  @override
  String get inboxFilterMatchPartners => '対戦相手';

  @override
  String get editConversationsSoon => '会話の編集は近日公開';

  @override
  String get searchNameOrMessage => '名前やメッセージで検索…';

  @override
  String get noResults => '結果が見つかりません';

  @override
  String get noMessagesYet => 'メッセージはまだありません';

  @override
  String minutesShort(int minutes) {
    return '$minutes分';
  }

  @override
  String get messageSendFailed => 'メッセージを送信できませんでした。タップして再送信してください。';

  @override
  String get online => 'オンライン';

  @override
  String messageHint(String name) {
    return '$nameさんにメッセージ…';
  }

  @override
  String get back => '戻る';

  @override
  String matchPercentTag(int percent) {
    return '🎾 マッチ度 $percent%';
  }

  @override
  String get profileWins => '勝';

  @override
  String get profileLosses => '敗';

  @override
  String get profilePlayed => '試合数';

  @override
  String get profileWinPct => '勝率';

  @override
  String get seeAllReviews => '4.9 · すべてのレビューを見る';

  @override
  String get sectionAvailability => 'プレー可能な時間';

  @override
  String get sectionPreferredCourts => 'よく行くコート';

  @override
  String get playerSavedSoon => 'プレーヤーの保存は近日公開';

  @override
  String get slotFullDay => '終日';

  @override
  String get slotMorning => '午前';

  @override
  String get slotAfternoon => '午後';

  @override
  String get nearbyPlayersTitle => '近くのプレーヤー';

  @override
  String get mapMeMarker => '自分';

  @override
  String get viewProfile => 'プロフィールを見る';

  @override
  String logResultFailed(String reason) {
    return '結果を保存できませんでした：$reason';
  }

  @override
  String get logOpponentLabel => '対戦相手';

  @override
  String get logGuestPlayer => '未登録のプレーヤー';

  @override
  String get logGuestPhoneHint => '電話番号（必須）';

  @override
  String get logGuestNameHint => '名前（任意）';

  @override
  String get logYou => '自分';

  @override
  String get logOpponentShort => '相手';

  @override
  String logSetN(int n) {
    return '第$nセット';
  }

  @override
  String get logAddSet3 => '第3セットを追加';

  @override
  String get logWinnerLabel => '勝者';

  @override
  String get logIWon => '自分の勝ち 🏆';

  @override
  String get logOpponentWon => '相手の勝ち';

  @override
  String get logYouWonMatch => 'この試合に勝ちました！';

  @override
  String logNameWon(String name) {
    return '$nameさんの勝ち';
  }

  @override
  String get change => '変更';

  @override
  String get logSaveResult => '結果を保存';

  @override
  String get courtUnspecified => '未指定';

  @override
  String get scheduleTitle => 'スケジュール';

  @override
  String get noMatchToday => '今日の試合はありません';

  @override
  String get noMatchTodayHint => '新しい相手を探すか、試合を予定しましょう';

  @override
  String get findNewMatch => '新しい試合を探す';

  @override
  String get playersNearYou => '近くに対戦可能なプレーヤーが4人います';

  @override
  String get singlesMatchTitle => 'シングルスの試合';

  @override
  String get doublesMatchTitle => 'ダブルスの試合';

  @override
  String matchRequestSentToName(String name) {
    return '$nameさんに試合を申し込みました！';
  }

  @override
  String get doublesInviteSent => 'ダブルスの招待を送りました！';

  @override
  String get pickOpponentLabel => '対戦相手を選ぶ';

  @override
  String get partnerLabel => 'あなたのパートナー';

  @override
  String get sendMatchRequestButton => '試合を申し込む 🎾';

  @override
  String get sendInviteButton => '招待を送る 🎾';

  @override
  String get shareText => '試合結果をシェア — Korta gel! 🎾 kortagel.com';

  @override
  String get shareFailed => 'シェアできませんでした。もう一度お試しください。';

  @override
  String get matchResultTitle => '試合結果';

  @override
  String get sharing => 'シェア中…';

  @override
  String get shareResult => '結果をシェア 🎾';

  @override
  String get done => '完了';

  @override
  String get victory => '勝利 🏆';

  @override
  String get defeat => '敗北';

  @override
  String get errorOwnLobby => 'これはあなた自身の試合です';

  @override
  String get errorAlreadyRequested => 'この試合にはすでに参加を申請済みです';

  @override
  String get lobbyYours => 'あなたの試合';

  @override
  String get lobbyRequested => '申請済み';

  @override
  String get errorLobbyQueueFull =>
      'この試合は承認待ちの申請が上限に達しています。主催者が対応してから、もう一度お試しください。';

  @override
  String get errorLobbyFull => 'この試合は定員に達しています。';

  @override
  String get errorLobbyClosed => 'この試合は申請を受け付けていません。';

  @override
  String get lobbyQueueFull => '現在満員';

  @override
  String get lobbyQueueFullHint => '主催者が対応すると空きが出ます';

  @override
  String get lobbyRosterFull => '定員に達しました';

  @override
  String get lobbyManage => '管理';

  @override
  String lobbyCounts(int accepted, int capacity, int pending) {
    return '承認 $accepted/$capacity · 待機 $pending';
  }

  @override
  String get lobbyManageTitle => '試合を管理';

  @override
  String get lobbyPendingSection => '承認待ちの申請';

  @override
  String get lobbyAcceptedSection => '承認済み';

  @override
  String get lobbyNoParticipants => 'まだ申請はありません。';

  @override
  String get lobbyAccept => '承認';

  @override
  String get lobbyDecline => '辞退';

  @override
  String get lobbyMessage => 'メッセージ';

  @override
  String get lobbyRemove => '削除';

  @override
  String get lobbyRemoveTitle => 'このプレーヤーを削除しますか？';

  @override
  String lobbyRemoveBody(String name) {
    return '$nameさんを試合から削除し、参加をキャンセルして、本人に通知します。';
  }

  @override
  String get lobbyClose => '試合を閉じる';

  @override
  String get lobbyCloseTitle => 'この試合を閉じますか？';

  @override
  String get lobbyCloseBody => '新しい申請は受け付けず、承認待ちの申請は辞退されます。すでに承認した試合は残ります。';

  @override
  String get lobbyClosedDone => '試合を閉じました。';

  @override
  String get lobbyRemovedDone => 'プレーヤーを試合から削除しました。';

  @override
  String get lobbyAcceptedDone => '申請を承認しました。';

  @override
  String get lobbyDeclinedDone => '申請を辞退しました。';

  @override
  String get lobbyJoined => '参加中';

  @override
  String get lobbyMatched => 'マッチ済み';

  @override
  String lobbyIncomingRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '申請 $count 件',
    );
    return '$_temp0';
  }

  @override
  String get lobbyShare => '招待';

  @override
  String get lobbyShareInvite => '招待リンクを共有';

  @override
  String lobbyShareText(String sport, String when, String court, String link) {
    return '$sportしませんか？🎾 $when · $court\nKorta gel! の試合に参加：$link';
  }

  @override
  String get lobbyLinkCopied => '招待リンクをコピーしました。LINEやWhatsAppに貼り付けてください。';

  @override
  String get lobbyLinkTitle => '試合への招待';

  @override
  String lobbyLinkOrganiser(String name) {
    return '主催者：$name';
  }

  @override
  String get lobbyLinkUnavailable => 'この試合は受付を終了しました';

  @override
  String get lobbyLinkUnavailableHint =>
      '閉じられたか、削除された可能性があります。他の募集中の試合をご覧ください。';

  @override
  String get lobbyLinkBrowse => '募集中の試合を見る';

  @override
  String get lobbyLinkLoadFailed => '試合を読み込めませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get lobbyLinkRetry => '再試行';

  @override
  String get lobbyLinkSignUpToJoin => '登録して参加';

  @override
  String get lobbyLinkSignedOutHint => '無料アカウントを作成して参加しましょう。1分で完了します。';

  @override
  String get requestIncomingLabel => 'あなたへの申し込み';

  @override
  String get requestSentLabel => '返信待ち';

  @override
  String matchDetailMessage(String name) {
    return '$nameさんにメッセージ';
  }

  @override
  String get matchDetailRespondHint => '承認または辞退は「通知」タブから行えます。';

  @override
  String get signupNameNeedsSurname => '姓と名を入力してください';

  @override
  String get signupSaveFailed => 'プロフィールを保存できませんでした。もう一度お試しください';

  @override
  String get emptyPastHint => '完了した試合がここに表示されます';

  @override
  String get installBannerTitle => 'Korta gel! アプリをインストール';

  @override
  String get installBannerBody => 'ワンタップで、アプリのように開けます。';

  @override
  String get installBannerAction => '追加';

  @override
  String get installBannerDismiss => '閉じる';

  @override
  String get installIosTitle => 'ホーム画面に追加';

  @override
  String get installIosStep1 => 'ブラウザの共有アイコンをタップします。';

  @override
  String get installIosStep2 => 'リストから「ホーム画面に追加」を選びます。';

  @override
  String get installIosStep3 => '右上の「追加」をタップします。';

  @override
  String get installIosDone => 'OK';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deleteAccountTitle => 'アカウントを削除しますか？';

  @override
  String get deleteAccountBody =>
      'プロフィール、試合、メッセージ、通知が完全に削除されます。保留中の試合と、あなたが作成したオープン試合はキャンセルされ、他のプレーヤーに通知されます。この操作は元に戻せません。';

  @override
  String get deleteAccountWord => '削除';

  @override
  String deleteAccountTypeHint(String word) {
    return '確認のため「$word」と入力してください';
  }

  @override
  String get deleteAccountConfirm => 'アカウントを完全に削除する';

  @override
  String get errorDeleteAccount =>
      'アカウントを削除できませんでした。もう一度お試しください。繰り返し失敗する場合は support@kortagel.com までご連絡ください。';

  @override
  String get clarityConsentTitle => 'アプリの改善にご協力いただけますか？';

  @override
  String get clarityConsentBody =>
      '許可していただくと、Microsoft Clarity がアプリ内でのタップやスクロールの操作を記録します（画面録画、音声なし）。分かりにくい画面の発見に役立てます。メッセージ、メールアドレス、電話番号の入力欄は非表示になり、録画はアカウントと紐づけられません。データはトルコ国外のMicrosoftのサーバーで処理されます。この設定は「プロフィール → プライバシーとセキュリティ」からいつでも変更できます。';

  @override
  String get clarityConsentAllow => '許可する';

  @override
  String get clarityConsentDecline => '今はしない';

  @override
  String get clarityToggleTitle => 'アプリの改善に協力';

  @override
  String get clarityToggleSub => 'Microsoft Clarity と画面録画を共有';

  @override
  String get privacyPolicyLink => 'プライバシーポリシーを読む';

  @override
  String get courtTypeLabel => 'コートの種類';

  @override
  String get courtTypeOutdoor => '屋外';

  @override
  String get courtTypeIndoor => '屋内';

  @override
  String get courtTypeAny => 'どちらでも';

  @override
  String get courtOutdoorDisplay => '屋外コート';

  @override
  String get courtIndoorDisplay => '屋内コート';

  @override
  String get pickCourtHint => 'コートを選択';

  @override
  String termsConsentLabel(String terms, String privacyPolicy) {
    return '$termsと$privacyPolicyを読み、同意します。';
  }

  @override
  String get termsConsentTermsLink => '利用規約';

  @override
  String get termsConsentPrivacyLink => 'プライバシーポリシー';

  @override
  String get termsGateTitle => '利用規約';

  @override
  String get termsGateBody => '続行するには利用規約に同意してください。';

  @override
  String get termsGateContinue => '続行';

  @override
  String get termsOfUseLink => '利用規約を読む';

  @override
  String get errorBlocked => 'このプレーヤーは利用できません。';

  @override
  String get blockUser => 'ブロック';

  @override
  String get unblockUser => 'ブロックを解除';

  @override
  String blockConfirmTitle(String name) {
    return '$nameさんをブロックしますか？';
  }

  @override
  String get blockConfirmBody =>
      'お互いにメッセージや試合リクエストを送れなくなり、お互いのリストにも表示されなくなります。相手には通知されません。';

  @override
  String blockedToast(String name) {
    return '$nameさんをブロックしました';
  }

  @override
  String unblockedToast(String name) {
    return '$nameさんのブロックを解除しました';
  }

  @override
  String blockedChatBar(String name) {
    return '$nameさんをブロックしています';
  }

  @override
  String get blockedUsersTitle => 'ブロック中のユーザー';

  @override
  String get blockedUsersSub => 'ブロックした相手はあなたにメッセージやリクエストを送れません';

  @override
  String get blockedUsersEmpty => 'ブロックしているユーザーはいません。';

  @override
  String get tryAgain => '再試行';

  @override
  String get reportUser => '報告';

  @override
  String get reportMessage => 'メッセージを報告';

  @override
  String reportSheetTitle(String name) {
    return '$nameさんを報告';
  }

  @override
  String get reportSheetSub => '報告は24時間以内に確認します。誰が報告したかは相手に伝わりません。';

  @override
  String get reportReasonHarassment => '嫌がらせ・いじめ';

  @override
  String get reportReasonHate => 'ヘイトスピーチ';

  @override
  String get reportReasonSexual => '性的なコンテンツ';

  @override
  String get reportReasonSpam => 'スパム・詐欺';

  @override
  String get reportReasonFakeProfile => '偽のプロフィール';

  @override
  String get reportReasonOther => 'その他';

  @override
  String get reportDetailsHint => '詳細を追加（任意）';

  @override
  String get reportSend => '報告を送信';

  @override
  String get reportSentToast => 'ありがとうございます。内容を確認します。';

  @override
  String reportAlsoBlockTitle(String name) {
    return 'あわせて$nameさんをブロックしますか？';
  }
}
