// Display labels for the canonical Turkish values stored in `profiles`
// (sports, skill_level, available_days, time_prefs). The stored values must
// not change with the UI language — only what is shown does. Unknown values
// (e.g. written by an older client) fall back to the raw string.
import 'package:intl/intl.dart';
import '../config/profile_options.dart';
import '../models/models.dart' show CourtType;
import '../theme/app_theme.dart';
import 'app_localizations.dart';

String sportLabel(AppLocalizations l, String v) => switch (v) {
      'Tenis' => l.sportTennis,
      'Padel' => l.sportPadel,
      'Badminton' => l.sportBadminton,
      'Squash' => l.sportSquash,
      _ => v,
    };

String sportSubtitle(AppLocalizations l, String v) => switch (v) {
      'Tenis' => l.sportTennisSub,
      'Padel' => l.sportPadelSub,
      'Badminton' => l.sportBadmintonSub,
      'Squash' => l.sportSquashSub,
      _ => '',
    };

String skillLevelLabel(AppLocalizations l, String v) => switch (v) {
      'Başlangıç' => l.skillBeginner,
      'Orta Seviye' => l.skillIntermediate,
      'İleri Seviye' => l.skillAdvanced,
      'Uzman' => l.skillExpert,
      'Her seviye' => l.skillAnyLevel,
      _ => v,
    };

String skillSubtitle(AppLocalizations l, String v) => switch (v) {
      'Başlangıç' => l.skillBeginnerSub,
      'Orta Seviye' => l.skillIntermediateSub,
      'İleri Seviye' => l.skillAdvancedSub,
      'Uzman' => l.skillExpertSub,
      _ => '',
    };

/// [v] is one of `dayOptions` ('Pzt' … 'Paz').
String dayLabel(AppLocalizations l, String v) => switch (v) {
      'Pzt' => l.dayMon,
      'Sal' => l.dayTue,
      'Çar' => l.dayWed,
      'Per' => l.dayThu,
      'Cum' => l.dayFri,
      'Cmt' => l.daySat,
      'Paz' => l.daySun,
      _ => v,
    };

/// A player's availability slot, e.g. 'Pzt Tam' / 'Sal ÖÖ' / 'Cmt ÖS'.
String availabilitySlotLabel(AppLocalizations l, String slot) {
  final parts = slot.split(' ');
  if (parts.length != 2) return slot;
  return '${dayLabel(l, parts[0])} ${slotPartLabel(l, parts[1])}';
}

/// 'Tam' = full day, 'ÖÖ' = morning, 'ÖS' = afternoon.
String slotPartLabel(AppLocalizations l, String v) => switch (v) {
      'Tam' => l.slotFullDay,
      'ÖÖ' => l.slotMorning,
      'ÖS' => l.slotAfternoon,
      _ => v,
    };

/// `matches.court` holds 'Belirtilmedi' when no court was chosen.
String courtDisplay(AppLocalizations l, String court) =>
    court == 'Belirtilmedi' ? l.courtUnspecified : court;

/// Segment label in the court type picker.
String courtTypeLabel(AppLocalizations l, CourtType t) => switch (t) {
      CourtType.outdoor => l.courtTypeOutdoor,
      CourtType.indoor => l.courtTypeIndoor,
      CourtType.any => l.courtTypeAny,
    };

/// A match's court plus its type when one was chosen, e.g.
/// "Caddebostan Tenis Kortları · Açık kort". No type or "any" adds nothing.
String matchCourtDisplay(AppLocalizations l, String court, CourtType? type) {
  final c = courtDisplay(l, court);
  return switch (type) {
    CourtType.outdoor => '$c · ${l.courtOutdoorDisplay}',
    CourtType.indoor => '$c · ${l.courtIndoorDisplay}',
    _ => c,
  };
}

String timeLabel(AppLocalizations l, String v) => switch (v) {
      'Sabah' => l.timeMorning,
      'Öğleden Sonra' => l.timeAfternoon,
      'Akşam' => l.timeEvening,
      _ => v,
    };

String courtThemeLabel(AppLocalizations l, CourtTheme t) => switch (t) {
      CourtTheme.club => l.courtThemeClub,
      CourtTheme.clay => l.courtThemeClay,
      CourtTheme.hard => l.courtThemeHard,
      CourtTheme.grass => l.courtThemeGrass,
    };

/// Single-letter weekday for the availability strip, from the locale's own
/// narrow weekday names (never slice a translated label: breaks ar/zh/hi).
String dayNarrowLabel(String locale, String v) {
  final i = dayOptions.indexOf(v);
  if (i < 0) return v;
  // 2024-01-01 is a Monday.
  return DateFormat('EEEEE', locale).format(DateTime(2024, 1, 1 + i));
}
