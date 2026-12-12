import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/l10n/option_labels.dart';
import 'package:rallly/models/models.dart';
import 'package:rallly/services/data_service.dart'
    show courtTypeInsertFields, courtWithTypeTr, kMatchCourtTypeColumn;

Map<String, dynamic> _row({Object? courtType, bool withKey = true}) => {
      'id': 'm1',
      'opponent': {
        'id': 'p1',
        'name': 'Ayşe Kaya',
        'initials': 'AK',
        'ntrp_rating': 3.5,
        'location': 'Kadıköy, İstanbul',
      },
      'date_time': '2026-12-20T10:00:00.000Z',
      'court': 'Caddebostan Tenis Kortları',
      if (withKey) 'court_type': courtType,
      'status': 'pending',
      'format': 'singles',
    };

void main() {
  group('courtTypeFromDb', () {
    test('maps the stored values', () {
      expect(courtTypeFromDb('outdoor'), CourtType.outdoor);
      expect(courtTypeFromDb('indoor'), CourtType.indoor);
      expect(courtTypeFromDb('any'), CourtType.any);
    });

    test('null or unknown is null', () {
      expect(courtTypeFromDb(null), isNull);
      expect(courtTypeFromDb('Açık'), isNull);
      expect(courtTypeFromDb(3), isNull);
    });
  });

  group('MatchSession court_type', () {
    test('old rows (no court_type key) parse as null', () {
      expect(MatchSession.fromJson(_row(withKey: false)).courtType, isNull);
      expect(MatchSession.fromJson(_row()).courtType, isNull);
    });

    test('reads and round-trips the type', () {
      final s = MatchSession.fromJson(_row(courtType: 'indoor'));
      expect(s.courtType, CourtType.indoor);
      expect(s.toJson()['court_type'], 'indoor');
      expect(MatchSession.fromJson(s.toJson()).courtType, CourtType.indoor);
    });
  });

  group('courtTypeInsertFields', () {
    test('nothing while the column does not exist', () {
      expect(courtTypeInsertFields(CourtType.indoor, columnExists: false),
          isEmpty);
    });

    test('nothing without a type', () {
      expect(courtTypeInsertFields(null, columnExists: true), isEmpty);
    });

    test('writes the enum name once the column exists', () {
      expect(courtTypeInsertFields(CourtType.outdoor, columnExists: true),
          {'court_type': 'outdoor'});
      expect(courtTypeInsertFields(CourtType.any, columnExists: true),
          {'court_type': 'any'});
    });

    test('defaults to kMatchCourtTypeColumn', () {
      expect(courtTypeInsertFields(CourtType.indoor).isNotEmpty,
          kMatchCourtTypeColumn);
    });
  });

  test('request notification court text (Turkish, ADR-011)', () {
    const c = 'Caddebostan Tenis Kortları';
    expect(courtWithTypeTr(c, CourtType.outdoor), '$c (açık kort)');
    expect(courtWithTypeTr(c, CourtType.indoor), '$c (kapalı kort)');
    expect(courtWithTypeTr(c, CourtType.any), c);
    expect(courtWithTypeTr(c, null), c);
  });

  group('matchCourtDisplay', () {
    const c = 'Caddebostan Tenis Kortları';
    final tr = lookupAppLocalizations(const Locale('tr'));
    final en = lookupAppLocalizations(const Locale('en'));

    test('appends the type when set', () {
      expect(matchCourtDisplay(tr, c, CourtType.outdoor), '$c · Açık kort');
      expect(matchCourtDisplay(tr, c, CourtType.indoor), '$c · Kapalı kort');
      expect(matchCourtDisplay(en, c, CourtType.indoor), '$c · Indoor court');
    });

    test('no type or "any" shows only the court', () {
      expect(matchCourtDisplay(tr, c, null), c);
      expect(matchCourtDisplay(tr, c, CourtType.any), c);
    });

    test('still localizes the unspecified court', () {
      expect(matchCourtDisplay(en, 'Belirtilmedi', null), 'Not specified');
      expect(matchCourtDisplay(en, 'Belirtilmedi', CourtType.outdoor),
          'Not specified · Outdoor court');
    });

    test('segment labels', () {
      expect([for (final t in CourtType.values) courtTypeLabel(tr, t)],
          ['Açık', 'Kapalı', 'Fark etmez']);
    });
  });
}
