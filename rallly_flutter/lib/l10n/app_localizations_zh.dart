// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Korta gel!';

  @override
  String get sportTennis => '网球';

  @override
  String get sportTennisSub => '单打和双打';

  @override
  String get sportPadel => '板式网球';

  @override
  String get sportPadelSub => '球拍运动';

  @override
  String get sportBadminton => '羽毛球';

  @override
  String get sportBadmintonSub => '室内和室外';

  @override
  String get sportSquash => '壁球';

  @override
  String get sportSquashSub => '场地运动';

  @override
  String get skillBeginner => '初级';

  @override
  String get skillBeginnerSub => '不到 1 年 — 学习基础';

  @override
  String get skillIntermediate => '中级';

  @override
  String get skillIntermediateSub => '1–4 年 — 能轻松对拉';

  @override
  String get skillAdvanced => '高级';

  @override
  String get skillAdvancedSub => '竞技水平 — 全面实力强';

  @override
  String get skillExpert => '专家';

  @override
  String get skillExpertSub => '赛事水平 — 顶级球技';

  @override
  String get dayMon => '周一';

  @override
  String get dayTue => '周二';

  @override
  String get dayWed => '周三';

  @override
  String get dayThu => '周四';

  @override
  String get dayFri => '周五';

  @override
  String get daySat => '周六';

  @override
  String get daySun => '周日';

  @override
  String get timeMorning => '上午';

  @override
  String get timeAfternoon => '下午';

  @override
  String get timeEvening => '晚上';

  @override
  String get courtThemeClub => '俱乐部';

  @override
  String get courtThemeClay => '红土';

  @override
  String get courtThemeHard => '硬地';

  @override
  String get courtThemeGrass => '草地';

  @override
  String get navFindOpponent => '找对手';

  @override
  String get navOpenMatches => '约球';

  @override
  String get openMatchesTitle => '公开约球';

  @override
  String get openMatchesMine => '我发起的约球';

  @override
  String get openMatchesOthers => '其他公开约球';

  @override
  String get openMatchesSport => '运动';

  @override
  String get openMatchesDate => '日期';

  @override
  String get openMatchesNext7Days => '未来 7 天';

  @override
  String get openMatchesSortSoonest => '时间最近';

  @override
  String get openMatchesSortMostSpots => '空位最多';

  @override
  String get openMatchesNoFilterMatch => '没有符合筛选条件的公开约球。';

  @override
  String get openMatchesNoOthers => '目前没有其他球友的公开约球。';

  @override
  String get openMatchesPlayersFilter => '所需人数';

  @override
  String get courtFieldLabel => '球场名称';

  @override
  String get courtFieldHint => '输入球场名称';

  @override
  String courtDidYouMean(String name) {
    return '你是指 $name 吗？';
  }

  @override
  String get openMatchesCityFilter => '城市';

  @override
  String openMatchesMyCity(String city) {
    return '我的城市（$city）';
  }

  @override
  String get openMatchesAllCities => '显示所有城市';

  @override
  String openMatchesNoneInCity(String city) {
    return '$city暂无公开约球。';
  }

  @override
  String get navMessages => '消息';

  @override
  String get navNotifications => '通知';

  @override
  String get navProfile => '我的';

  @override
  String get createMatchFab => '创建比赛';

  @override
  String get matchBadgeLabel => '匹配';

  @override
  String get requestShort => '邀请';

  @override
  String get profileCompleteTitle => '完善你的资料';

  @override
  String profilePercentDone(int percent) {
    return '已完成 $percent%';
  }

  @override
  String profileMissing(String items) {
    return '缺少：$items';
  }

  @override
  String get missingBio => '简介';

  @override
  String get missingAvailability => '可约时间';

  @override
  String get missingSport => '运动项目';

  @override
  String get missingLevel => '水平';

  @override
  String get profileSetSchedule => '设置你的每周时间';

  @override
  String get profileTitle => '我的资料';

  @override
  String get courtThemeTitle => '球场主题';

  @override
  String get courtThemeSubtitle => '选择应用的配色主题';

  @override
  String get courtThemeClubSub => '海军蓝与金色';

  @override
  String get courtThemeClaySub => '罗兰·加洛斯风格';

  @override
  String get courtThemeHardSub => '美网风格';

  @override
  String get courtThemeGrassSub => '温网风格';

  @override
  String get languageTitle => '语言';

  @override
  String get languageSubtitle => '选择应用语言';

  @override
  String get languageName => '中文';

  @override
  String get photoUploadSoon => '照片上传即将上线';

  @override
  String profileNtrpLine(String rating, String level) {
    return '🎾  NTRP $rating — $level';
  }

  @override
  String get profileNtrpUnknown => '🎾  NTRP —';

  @override
  String get editProfile => '编辑资料';

  @override
  String get statWins => '胜';

  @override
  String get statLosses => '负';

  @override
  String get statPlayed => '场次';

  @override
  String get statRating => '评分';

  @override
  String get uploadScore => '上传比分';

  @override
  String get scoreRequests => '比分请求';

  @override
  String get myMatchesHeader => '我的比赛';

  @override
  String tabUpcomingCount(int count) {
    return '即将进行 ($count)';
  }

  @override
  String tabPastCount(int count) {
    return '已结束 ($count)';
  }

  @override
  String tabPendingCount(int count) {
    return '待处理 ($count)';
  }

  @override
  String get emptyUpcoming => '暂无即将进行的比赛';

  @override
  String get emptyPast => '暂无已结束的比赛';

  @override
  String get emptyPending => '暂无待处理的请求';

  @override
  String get sectionMyGame => '我的球技';

  @override
  String get reputation => '口碑';

  @override
  String get reputationSub => '评分 4.9 · 4 条评价';

  @override
  String get achievements => '成就';

  @override
  String get achievementsSub => '已获得 12/18';

  @override
  String get myResults => '我的战绩';

  @override
  String get myResultsSub => '比赛记录和比分';

  @override
  String get logResult => '记录比分';

  @override
  String get logResultSub => '记录你最近的比赛';

  @override
  String get sectionAccount => '账号';

  @override
  String get editProfileSub => '修改姓名、地点、简介、水平';

  @override
  String get gamePreferences => '比赛偏好';

  @override
  String get gamePreferencesSub => '水平、场地类型、赛制';

  @override
  String get gamePreferencesSoon => '比赛偏好即将上线';

  @override
  String get availability => '可约时间';

  @override
  String get sectionApp => '应用';

  @override
  String get notifications => '通知';

  @override
  String get notificationsSub => '比赛请求、提醒';

  @override
  String get courtThemeOptions => '俱乐部 / 红土 / 硬地 / 草地';

  @override
  String get privacySecurity => '隐私与安全';

  @override
  String get privacySecuritySub => '屏幕录制、隐私政策';

  @override
  String get sectionAbout => '关于';

  @override
  String get termsPrivacy => '条款与隐私';

  @override
  String get signOut => '退出登录';

  @override
  String get profileLoadingRetry => '资料加载中，请稍后重试';

  @override
  String get profileUpdated => '资料已更新';

  @override
  String vsOpponent(String name) {
    return '对阵 $name';
  }

  @override
  String get statusUpcomingUpper => '即将进行';

  @override
  String get statusCompletedUpper => '已完成';

  @override
  String get statusPendingUpper => '待处理';

  @override
  String get statusCancelledUpper => '已取消';

  @override
  String get statusConfirmed => '已确认';

  @override
  String get statusCompleted => '已完成';

  @override
  String get statusPending => '待处理';

  @override
  String get statusCancelled => '已取消';

  @override
  String get formatDoubles => '双打';

  @override
  String get formatSingles => '单打';

  @override
  String get requestMatch => '邀请比赛';

  @override
  String get sort => '排序';

  @override
  String get filter => '筛选';

  @override
  String get upcomingMatchesHeader => '即将进行的比赛';

  @override
  String get seeAll => '查看全部';

  @override
  String nearbyPlayersHeader(int count) {
    return '附近 $count 位球友';
  }

  @override
  String get map => '地图';

  @override
  String get openLobbiesEmpty => '目前没有公开约球。发起一个，让球友加入吧。';

  @override
  String get nearbyPlayersEyebrow => '附近球友';

  @override
  String playersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 位球友在等你',
    );
    return '$_temp0';
  }

  @override
  String get searchNameOrLocation => '搜索姓名或地点…';

  @override
  String winRatePercent(int percent) {
    return '胜率 $percent%';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 场比赛',
    );
    return '$_temp0';
  }

  @override
  String get skillShortBeginner => '初';

  @override
  String get skillShortIntermediate => '中';

  @override
  String get skillShortAdvanced => '高';

  @override
  String get skillShortExpert => '专';

  @override
  String get tennisBadge => '🎾 网球';

  @override
  String get sortDistance => '距离';

  @override
  String get sortWins => '胜场';

  @override
  String get sortSheetSubtitle => '球友排序方式';

  @override
  String get apply => '应用';

  @override
  String get filterTitle => '筛选';

  @override
  String get clear => '清除';

  @override
  String get level => '水平';

  @override
  String get distance => '距离';

  @override
  String get all => '全部';

  @override
  String get join => '加入';

  @override
  String lobbyJoinSent(String sport) {
    return '已向$sport约球发送加入请求！';
  }

  @override
  String get authErrorRateLimit => '尝试次数过多，请稍等片刻再试。';

  @override
  String get authErrorGeneric => '出了点问题，请重试。';

  @override
  String get authErrorNoAccount => '未找到该邮箱对应的账号。请返回并选择“开始使用”进行注册。';

  @override
  String get authErrorInvalidEmail => '请输入有效的邮箱地址。';

  @override
  String get authErrorCodeInvalidOrExpired => '验证码无效或已过期，请重新获取。';

  @override
  String get authErrorInvalidCode => '验证码错误，请重试。';

  @override
  String get authErrorResendFailed => '验证码发送失败，请重试。';

  @override
  String get authCreateAccount => '创建账号';

  @override
  String get authWelcomeBack => '欢迎回来';

  @override
  String get authEmailPromptSignUp => '输入你的邮箱地址，我们会发送一次性验证码';

  @override
  String get authEmailPromptSignIn => '我们会向你的邮箱发送登录验证码';

  @override
  String get authEmailLabel => '邮箱地址';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authSendCode => '发送验证码';

  @override
  String get authHaveAccount => '已有账号？';

  @override
  String get authNoAccount => '还没有账号？';

  @override
  String get authSignIn => '登录';

  @override
  String get authSignUp => '注册';

  @override
  String get authCheckEmail => '请查收邮件';

  @override
  String get authCodeSentTo => '我们已向你的邮箱发送了 6 位验证码：\n';

  @override
  String get authVerify => '验证';

  @override
  String get authResendCode => '重新发送验证码';

  @override
  String authResendIn(int seconds) {
    return '$seconds 秒后可重发';
  }

  @override
  String get landingHeadline => '找到你的对手。';

  @override
  String get landingSubtitle => '与水平相当的网球球友配对。';

  @override
  String get landingStatPlayers => '球友';

  @override
  String get landingStatMatchRate => '匹配率';

  @override
  String get landingStatRating => '评分';

  @override
  String get landingGetStarted => '开始';

  @override
  String get landingHaveAccount => '登录';

  @override
  String landingConsent(String terms, String privacyPolicy) {
    return '继续即表示你接受$terms并已阅读$privacyPolicy。';
  }

  @override
  String get landingPrivacyPolicyLink => '隐私政策';

  @override
  String get landingTermsLink => '使用条款';

  @override
  String get signupFinish => '完成 — 开始打球 🎾';

  @override
  String get signupContinue => '继续';

  @override
  String get signupStep1Title => '介绍一下你自己';

  @override
  String get signupStep1Subtitle => '让球友更容易找到你';

  @override
  String get signupNameLabel => '姓名';

  @override
  String get signupNameHint => '例如：张伟';

  @override
  String get signupLocationLabel => '所在地';

  @override
  String get locationProvince => '省份';

  @override
  String get locationDistrict => '区县';

  @override
  String get locationSelect => '选择';

  @override
  String get locationSearchHint => '搜索…';

  @override
  String get locationNoResultsHint => '请选择区县，而不是街区（例如 Kurtköy → Pendik）';

  @override
  String get locationCountry => '国家/地区';

  @override
  String get locationCity => '城市';

  @override
  String get locationCityNoResultsHint => '没有找到？请选择最近的大城市';

  @override
  String get signupStep2Title => '你打哪些运动？';

  @override
  String get signupStep2Subtitle => '可多选';

  @override
  String get signupStep3Title => '你的水平如何？';

  @override
  String get signupStep3Subtitle => '请如实选择 — 这有助于找到最合适的对手';

  @override
  String get signupStep4Title => '你通常什么时候有空？';

  @override
  String get signupStep4Subtitle => '选择你常用的空闲时间';

  @override
  String get signupDaysHeader => '星期';

  @override
  String get signupTimeOfDayHeader => '时段';

  @override
  String get profileSaveFailed => '资料保存失败，请重试。';

  @override
  String get editAboutLabel => '关于我';

  @override
  String get editAboutHint => '你的打法、常去的球场…';

  @override
  String get editSportsLabel => '运动项目';

  @override
  String get editLevelLabel => '水平';

  @override
  String get editDaysLabel => '可约日期';

  @override
  String get save => '保存';

  @override
  String get createGameQuestion => '你想做什么？';

  @override
  String get createGameSubtitle => '选择一项，马上开始。';

  @override
  String get createGameStartMatch => '发起比赛';

  @override
  String get createGameStartMatchSub => '与指定对手约定时间。';

  @override
  String get createGamePublishOpen => '发布公开比赛';

  @override
  String get createGamePublishOpenSub => '创建公开时段，等待对手加入。';

  @override
  String get errorNotSignedIn => '请先登录';

  @override
  String get errorRecipientNotRegistered => '该球友尚未注册，无法发送消息';

  @override
  String get errorMatchUpdateDenied => '无法更新比赛（无权限）';

  @override
  String get errorUnknown => '出了点问题，请重试。';

  @override
  String get matchRequestTitle => '比赛邀请';

  @override
  String get format => '赛制';

  @override
  String get dateAndTime => '日期和时间';

  @override
  String get court => '球场';

  @override
  String get pastTimeNotAllowed => '不能选择过去的时间';

  @override
  String matchRequestSentTo(String name) {
    return '已向 $name 发送比赛邀请！';
  }

  @override
  String requestFailed(String reason) {
    return '邀请发送失败：$reason';
  }

  @override
  String get requestSent => '邀请已发送 ✓';

  @override
  String get sendRequest => '发送邀请 🎾';

  @override
  String get badgeFirstMatch => '首场比赛';

  @override
  String get badgeFirstMatchDesc => '你打了第一场比赛';

  @override
  String get badgeWinStreak => '连胜';

  @override
  String get badgeWinStreakDesc => '连续赢 3 场';

  @override
  String get badgeFiveStar => '五星球友';

  @override
  String get badgeFiveStarDesc => '平均评分 4.8 以上';

  @override
  String get badgeSocialButterfly => '社交达人';

  @override
  String get badgeSocialButterflyDesc => '结识 10 位球友';

  @override
  String get badgeRegularPlayer => '常客';

  @override
  String get badgeRegularPlayerDesc => '打满 10 场以上';

  @override
  String get badgeChampion => '冠军';

  @override
  String get badgeChampionDesc => '赢得 25 场以上';

  @override
  String get badgeQuickReply => '秒回';

  @override
  String get badgeQuickReplyDesc => '1 小时内回复';

  @override
  String get badgeExplorer => '探索者';

  @override
  String get badgeExplorerDesc => '在 5 个不同球场打过球';

  @override
  String get badgeCommunicator => '沟通达人';

  @override
  String get badgeCommunicatorDesc => '发送 50 条消息';

  @override
  String get badgeSharpshooter => '神射手';

  @override
  String get badgeSharpshooterDesc => '胜率 80% 以上';

  @override
  String get badgeSharer => '分享者';

  @override
  String get badgeSharerDesc => '分享 5 场比赛结果';

  @override
  String get badgeElite => '精英';

  @override
  String get badgeEliteDesc => '达到高级水平';

  @override
  String get badgeTournamentPro => '赛事老手';

  @override
  String get badgeTournamentProDesc => '参加一次锦标赛';

  @override
  String get badgeLegend => '传奇';

  @override
  String get badgeLegendDesc => '打满 100 场比赛';

  @override
  String get badgeGrandSlam => '大满贯';

  @override
  String get badgeGrandSlamDesc => '在 4 个不同球场获胜';

  @override
  String get badgeDoublesKing => '双打之王';

  @override
  String get badgeDoublesKingDesc => '赢得 10 场双打比赛';

  @override
  String get badgeAllRounder => '全能选手';

  @override
  String get badgeAllRounderDesc => '玩遍全部 4 项运动';

  @override
  String get badgeRocket => '火箭';

  @override
  String get badgeRocketDesc => '评分提升 200 以上';

  @override
  String achievementsEarnedOf(int earned, int total) {
    return '$earned/$total';
  }

  @override
  String get achievementsEarnedLabel => '已获得成就';

  @override
  String get achievementsEarnedHeader => '已获得';

  @override
  String get achievementsLockedHeader => '未解锁';

  @override
  String get prefMatchRequests => '比赛邀请';

  @override
  String get prefMatchRequestsSub => '有人想和你打球时';

  @override
  String get prefMatchConfirmations => '比赛确认';

  @override
  String get prefMatchConfirmationsSub => '邀请被接受时';

  @override
  String get prefMatchReminders => '比赛提醒';

  @override
  String get prefMatchRemindersSub => '已安排的比赛开始前提醒';

  @override
  String get prefMatchCancellations => '取消提醒';

  @override
  String get prefMatchCancellationsSub => '比赛被取消时';

  @override
  String get prefMessages => '消息';

  @override
  String get prefMessagesSub => '其他球友发来新消息时';

  @override
  String get prefNewReviews => '新评价';

  @override
  String get prefNewReviewsSub => '有人评价你时';

  @override
  String get prefResultConfirmed => '结果已确认';

  @override
  String get prefResultConfirmedSub => '对手确认比赛结果时';

  @override
  String get prefNearbyPlayers => '附近球友';

  @override
  String get prefNearbyPlayersSub => '有新球友加入你所在区域时';

  @override
  String get prefMarketing => '应用更新与小贴士';

  @override
  String get prefMarketingSub => '新功能和打球小技巧';

  @override
  String get prefSaved => '已保存 ✓';

  @override
  String get prefSectionMatches => '比赛';

  @override
  String get prefSectionSocial => '社交';

  @override
  String get prefSectionUpdates => '更新';

  @override
  String get skillAnyLevel => '不限水平';

  @override
  String get lobbyCreated => '公开约球已创建！球友现在可以加入了。';

  @override
  String lobbyCreateFailed(String reason) {
    return '约球创建失败：$reason';
  }

  @override
  String get openLobbyTitle => '公开约球';

  @override
  String get openLobbyPlayersNeeded => '你要找几位球友？（不含你自己）';

  @override
  String lobbyPlayersWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '招募 $count 人',
    );
    return '$_temp0';
  }

  @override
  String get openLobbyHeadline => '创建公开时段';

  @override
  String get openLobbySubtitle => '其他球友可以申请加入你的约球';

  @override
  String get openLobbySport => '运动项目';

  @override
  String get openLobbyInvitedLevel => '邀请水平';

  @override
  String get openLobbyDateTime => '日期和时间';

  @override
  String get pickDate => '选择日期';

  @override
  String get pickTime => '选择时间';

  @override
  String get openLobbyCourt => '球场';

  @override
  String get openLobbyNotes => '备注（选填）';

  @override
  String get openLobbyNotesHint => '例如：“自带球，轻松打，欢迎新手”';

  @override
  String get openLobbyPublic => '公开约球';

  @override
  String get openLobbyPublicSub => '任何人都可以申请加入';

  @override
  String get openLobbyCreateButton => '发起约球 🎾';

  @override
  String get onboardingGotIt => '知道了！';

  @override
  String get onboardingFind1 => '找到与你水平相当的球友，并发送比赛邀请。';

  @override
  String get onboardingFind2 => '可按 NTRP、胜率和可约时间排序。';

  @override
  String get onboardingFind3 => '筛选、探索，然后上场开打。';

  @override
  String get onboardingOpenMatches1 => '查看缺人的约球，一键申请加入。';

  @override
  String get onboardingOpenMatches2 => '发起你自己的约球，让球友申请加入。';

  @override
  String get onboardingMessages1 => '比赛前后可直接给对手发消息。';

  @override
  String get onboardingMessages2 => '所有对话集中在一处。';

  @override
  String get onboardingMessages3 => '轻松分享球场信息和时间。';

  @override
  String get onboardingNotifications1 => '接受或拒绝收到的比赛邀请。';

  @override
  String get onboardingNotifications2 => '在这里查看比分更新和提醒。';

  @override
  String get onboardingNotifications3 => '重要消息，第一时间掌握。';

  @override
  String get onboardingProfile1 => '查看你的 NTRP 水平、数据和成就。';

  @override
  String get onboardingProfile2 => '在这里追踪比赛记录和日程。';

  @override
  String get onboardingProfile3 => '编辑通知偏好和账号设置。';

  @override
  String get reviewCommentEmre => '对拉精彩，很有运动精神 — 期待再战！';

  @override
  String get reviewCommentSelin => '非常棒的球友，准时又公平。强烈推荐。';

  @override
  String get reviewCommentZeynep => '比赛很精彩，势均力敌。竞争激烈，但始终友好。';

  @override
  String get reviewCommentBerk => '这场比赛我打得很开心，还给了我不少好建议！';

  @override
  String get reviewTagPunctual => '守时';

  @override
  String get reviewTagSporty => '有运动精神';

  @override
  String get reviewTagGoodComm => '沟通顺畅';

  @override
  String get reviewTagFairPlay => '公平竞赛';

  @override
  String get reviewTagCompetitive => '好胜心强';

  @override
  String get reviewTagFriendly => '友好';

  @override
  String get reviewTagHelpful => '乐于助人';

  @override
  String get reputationMine => '我的口碑';

  @override
  String reputationOf(String name) {
    return '$name的口碑';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条评价',
    );
    return '$_temp0';
  }

  @override
  String get resultWon => '胜';

  @override
  String get resultLost => '负';

  @override
  String ratingPoints(String delta) {
    return '$delta 分';
  }

  @override
  String get gamesTitle => '比赛';

  @override
  String get tabUpcoming => '即将进行';

  @override
  String get tabPast => '已结束';

  @override
  String get newMatch => '新比赛';

  @override
  String get emptyUpcomingHint => '安排一场新比赛，马上开始';

  @override
  String get message => '发消息';

  @override
  String get notifFilterAll => '全部';

  @override
  String get notifFilterMatches => '比赛';

  @override
  String get notifFilterOther => '其他';

  @override
  String actionFailed(String reason) {
    return '操作失败：$reason';
  }

  @override
  String get groupToday => '今天';

  @override
  String get groupYesterday => '昨天';

  @override
  String get groupThisWeek => '本周';

  @override
  String get markAllRead => '全部已读';

  @override
  String get noNotifications => '暂无通知';

  @override
  String get decline => '拒绝';

  @override
  String get accept => '接受';

  @override
  String get dispute => '有异议';

  @override
  String get confirm => '确认';

  @override
  String minutesAgo(int minutes) {
    return '$minutes 分钟前';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours 小时前';
  }

  @override
  String get inboxFilterUnread => '未读';

  @override
  String get inboxFilterMatchPartners => '比赛搭档';

  @override
  String get editConversationsSoon => '编辑对话即将上线';

  @override
  String get searchNameOrMessage => '搜索姓名或消息…';

  @override
  String get noResults => '未找到结果';

  @override
  String get noMessagesYet => '暂无消息';

  @override
  String minutesShort(int minutes) {
    return '$minutes 分';
  }

  @override
  String get messageSendFailed => '消息发送失败，点按消息可重试。';

  @override
  String get online => '在线';

  @override
  String messageHint(String name) {
    return '给 $name 发消息…';
  }

  @override
  String get back => '返回';

  @override
  String matchPercentTag(int percent) {
    return '🎾 匹配度 $percent%';
  }

  @override
  String get profileWins => '胜';

  @override
  String get profileLosses => '负';

  @override
  String get profilePlayed => '场次';

  @override
  String get profileWinPct => '胜率';

  @override
  String get seeAllReviews => '4.9 · 查看全部评价';

  @override
  String get sectionAvailability => '可约时间';

  @override
  String get sectionPreferredCourts => '常去球场';

  @override
  String get playerSavedSoon => '收藏球友功能即将上线';

  @override
  String get slotFullDay => '全天';

  @override
  String get slotMorning => '上午';

  @override
  String get slotAfternoon => '下午';

  @override
  String get nearbyPlayersTitle => '附近球友';

  @override
  String get mapMeMarker => '我';

  @override
  String get viewProfile => '查看资料';

  @override
  String logResultFailed(String reason) {
    return '比分保存失败：$reason';
  }

  @override
  String get logOpponentLabel => '对手';

  @override
  String get logGuestPlayer => '未注册球友';

  @override
  String get logGuestPhoneHint => '手机号码（必填）';

  @override
  String get logGuestNameHint => '姓名（选填）';

  @override
  String get logYou => '你';

  @override
  String get logOpponentShort => '对手';

  @override
  String logSetN(int n) {
    return '第 $n 盘';
  }

  @override
  String get logAddSet3 => '添加第 3 盘';

  @override
  String get logWinnerLabel => '获胜方';

  @override
  String get logIWon => '我赢了 🏆';

  @override
  String get logOpponentWon => '对手赢了';

  @override
  String get logYouWonMatch => '你赢下了这场比赛！';

  @override
  String logNameWon(String name) {
    return '$name 获胜';
  }

  @override
  String get change => '更改';

  @override
  String get logSaveResult => '保存比分';

  @override
  String get courtUnspecified => '未指定';

  @override
  String get scheduleTitle => '日程';

  @override
  String get noMatchToday => '今天没有比赛';

  @override
  String get noMatchTodayHint => '找个新对手，或安排一场比赛';

  @override
  String get findNewMatch => '找新比赛';

  @override
  String get playersNearYou => '你附近有 4 位球友可约';

  @override
  String get singlesMatchTitle => '单打比赛';

  @override
  String get doublesMatchTitle => '双打比赛';

  @override
  String matchRequestSentToName(String name) {
    return '已向 $name 发送比赛邀请！';
  }

  @override
  String get doublesInviteSent => '双打邀请已发送！';

  @override
  String get pickOpponentLabel => '选择对手';

  @override
  String get partnerLabel => '你的搭档';

  @override
  String get sendMatchRequestButton => '发送比赛邀请 🎾';

  @override
  String get sendInviteButton => '发送邀请 🎾';

  @override
  String get shareText => '我的比赛结果 — Korta gel! 🎾 kortagel.com';

  @override
  String get shareFailed => '分享失败，请重试。';

  @override
  String get matchResultTitle => '比赛结果';

  @override
  String get sharing => '分享中…';

  @override
  String get shareResult => '分享结果 🎾';

  @override
  String get done => '完成';

  @override
  String get victory => '胜利 🏆';

  @override
  String get defeat => '失利';

  @override
  String get errorOwnLobby => '这是你自己的约球';

  @override
  String get errorAlreadyRequested => '你已申请加入此约球';

  @override
  String get lobbyYours => '你的约球';

  @override
  String get lobbyRequested => '已申请';

  @override
  String get errorLobbyQueueFull => '该约球的待处理申请已达上限。请等组织者处理部分申请后再试。';

  @override
  String get errorLobbyFull => '该约球名额已满。';

  @override
  String get errorLobbyClosed => '该约球已不再接受申请。';

  @override
  String get lobbyQueueFull => '暂时已满';

  @override
  String get lobbyQueueFullHint => '组织者处理申请后会空出名额';

  @override
  String get lobbyRosterFull => '名额已满';

  @override
  String get lobbyManage => '管理';

  @override
  String lobbyCounts(int accepted, int capacity, int pending) {
    return '已接受 $accepted/$capacity · 等待 $pending';
  }

  @override
  String get lobbyManageTitle => '管理约球';

  @override
  String get lobbyPendingSection => '待处理申请';

  @override
  String get lobbyAcceptedSection => '已接受';

  @override
  String get lobbyNoParticipants => '暂无申请。';

  @override
  String get lobbyAccept => '接受';

  @override
  String get lobbyDecline => '拒绝';

  @override
  String get lobbyMessage => '发消息';

  @override
  String get lobbyRemove => '移除';

  @override
  String get lobbyRemoveTitle => '移除该球友？';

  @override
  String lobbyRemoveBody(String name) {
    return '$name 将被移出约球，其比赛会被取消，并会收到通知。';
  }

  @override
  String get lobbyClose => '关闭约球';

  @override
  String get lobbyCloseTitle => '关闭此约球？';

  @override
  String get lobbyCloseBody => '将不再接受新申请，待处理的申请会被拒绝。已接受的比赛会保留。';

  @override
  String get lobbyClosedDone => '约球已关闭。';

  @override
  String get lobbyRemovedDone => '已将该球友移出约球。';

  @override
  String get lobbyAcceptedDone => '已接受申请。';

  @override
  String get lobbyDeclinedDone => '已拒绝申请。';

  @override
  String get lobbyJoined => '已加入';

  @override
  String get lobbyMatched => '已匹配';

  @override
  String lobbyIncomingRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个申请',
    );
    return '$_temp0';
  }

  @override
  String get lobbyShare => '邀请';

  @override
  String get lobbyShareInvite => '分享邀请链接';

  @override
  String lobbyShareText(String sport, String when, String court, String link) {
    return '想打$sport吗？🎾 $when · $court\n加入 Korta gel! 约球：$link';
  }

  @override
  String get lobbyLinkCopied => '邀请链接已复制 — 粘贴到微信或 WhatsApp 即可分享。';

  @override
  String get lobbyLinkTitle => '约球邀请';

  @override
  String lobbyLinkOrganiser(String name) {
    return '组织者：$name';
  }

  @override
  String get lobbyLinkUnavailable => '此约球已不再开放';

  @override
  String get lobbyLinkUnavailableHint => '可能已被关闭或删除。去看看其他公开约球吧。';

  @override
  String get lobbyLinkBrowse => '浏览公开约球';

  @override
  String get lobbyLinkLoadFailed => '约球加载失败。请检查网络后重试。';

  @override
  String get lobbyLinkRetry => '重试';

  @override
  String get lobbyLinkSignUpToJoin => '注册后加入';

  @override
  String get lobbyLinkSignedOutHint => '创建免费账号即可加入，只需一分钟。';

  @override
  String get requestIncomingLabel => '发给你的邀请';

  @override
  String get requestSentLabel => '等待回复';

  @override
  String matchDetailMessage(String name) {
    return '给 $name 发消息';
  }

  @override
  String get matchDetailRespondHint => '请在“通知”标签页中接受或拒绝。';

  @override
  String get signupNameNeedsSurname => '请输入你的姓和名';

  @override
  String get signupSaveFailed => '资料保存失败，请重试';

  @override
  String get emptyPastHint => '已完成的比赛会显示在这里';

  @override
  String get installBannerTitle => '安装 Korta gel! 应用';

  @override
  String get installBannerBody => '一键打开，就像原生应用。';

  @override
  String get installBannerAction => '添加';

  @override
  String get installBannerDismiss => '关闭';

  @override
  String get installIosTitle => '添加到主屏幕';

  @override
  String get installIosStep1 => '点按浏览器的“分享”图标。';

  @override
  String get installIosStep2 => '在列表中选择“添加到主屏幕”。';

  @override
  String get installIosStep3 => '点按右上角的“添加”。';

  @override
  String get installIosDone => '知道了';

  @override
  String get deleteAccount => '删除账号';

  @override
  String get deleteAccountTitle => '删除你的账号？';

  @override
  String get deleteAccountBody =>
      '你的资料、比赛、消息和通知将被永久删除。你待处理的比赛以及你发起的约球将被取消，并通知其他球友。此操作无法撤销。';

  @override
  String get deleteAccountWord => '删除';

  @override
  String deleteAccountTypeHint(String word) {
    return '输入“$word”以确认';
  }

  @override
  String get deleteAccountConfirm => '永久删除我的账号';

  @override
  String get errorDeleteAccount =>
      '无法删除账号。请重试；如果仍然失败，请发邮件至 support@kortagel.com。';

  @override
  String get clarityConsentTitle => '帮助我们改进应用？';

  @override
  String get clarityConsentBody =>
      '如果你允许，Microsoft Clarity 会记录你在应用中的点按和滚动操作（屏幕录制，不含声音），帮助我们发现容易让人困惑的页面。消息、邮箱和手机号输入框会被隐藏，录制内容不会与你的账号关联。数据将在土耳其境外的 Microsoft 服务器上处理。你可以随时在“我的 → 隐私与安全”中更改。';

  @override
  String get clarityConsentAllow => '允许';

  @override
  String get clarityConsentDecline => '不用了';

  @override
  String get clarityToggleTitle => '帮助改进应用';

  @override
  String get clarityToggleSub => '与 Microsoft Clarity 分享屏幕录制';

  @override
  String get privacyPolicyLink => '阅读隐私政策';

  @override
  String get courtTypeLabel => '球场类型';

  @override
  String get courtTypeOutdoor => '室外';

  @override
  String get courtTypeIndoor => '室内';

  @override
  String get courtTypeAny => '都可以';

  @override
  String get courtOutdoorDisplay => '室外球场';

  @override
  String get courtIndoorDisplay => '室内球场';

  @override
  String get pickCourtHint => '选择球场';

  @override
  String termsConsentLabel(String terms, String privacyPolicy) {
    return '我已阅读并接受$terms和$privacyPolicy。';
  }

  @override
  String get termsConsentTermsLink => '使用条款';

  @override
  String get termsConsentPrivacyLink => '隐私政策';

  @override
  String get termsGateTitle => '使用条款';

  @override
  String get termsGateBody => '请接受使用条款以继续。';

  @override
  String get termsGateContinue => '继续';

  @override
  String get termsOfUseLink => '阅读使用条款';

  @override
  String get errorBlocked => '该球友暂不可用。';

  @override
  String get blockUser => '屏蔽';

  @override
  String get unblockUser => '取消屏蔽';

  @override
  String blockConfirmTitle(String name) {
    return '屏蔽 $name？';
  }

  @override
  String get blockConfirmBody => '你们将无法互发消息或约球请求，也不会再出现在对方的列表中。对方不会收到通知。';

  @override
  String blockedToast(String name) {
    return '已屏蔽 $name';
  }

  @override
  String unblockedToast(String name) {
    return '已取消屏蔽 $name';
  }

  @override
  String blockedChatBar(String name) {
    return '你已屏蔽 $name';
  }

  @override
  String get blockedUsersTitle => '已屏蔽的用户';

  @override
  String get blockedUsersSub => '被你屏蔽的人无法给你发消息或请求';

  @override
  String get blockedUsersEmpty => '你还没有屏蔽任何人。';

  @override
  String get tryAgain => '重试';

  @override
  String get reportUser => '举报';

  @override
  String get reportMessage => '举报消息';

  @override
  String reportSheetTitle(String name) {
    return '举报 $name';
  }

  @override
  String get reportSheetSub => '我们会在 24 小时内审核举报。对方不会知道是谁举报的。';

  @override
  String get reportReasonHarassment => '骚扰或欺凌';

  @override
  String get reportReasonHate => '仇恨言论';

  @override
  String get reportReasonSexual => '色情内容';

  @override
  String get reportReasonSpam => '垃圾信息或诈骗';

  @override
  String get reportReasonFakeProfile => '虚假资料';

  @override
  String get reportReasonOther => '其他';

  @override
  String get reportDetailsHint => '补充详情（可选）';

  @override
  String get reportSend => '提交举报';

  @override
  String get reportSentToast => '谢谢，我们会尽快审核。';

  @override
  String reportAlsoBlockTitle(String name) {
    return '同时屏蔽 $name？';
  }
}
