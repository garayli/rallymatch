import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/data/tr_district_coords.dart';
import 'package:rallly/data/tr_locations.dart';

double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
  double rad(double d) => d * pi / 180;
  final a = pow(sin(rad(lat2 - lat1) / 2), 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(rad(lng2 - lng1) / 2), 2);
  return 12742 * asin(sqrt(a));
}

// Real maximum is ~181 km (Anamur, Mersin): large provinces legitimately have
// districts far from the centre. Catches a district given a distant
// province's point (e.g. Van's Edremit for Balıkesir's); a mix-up between
// neighbouring provinces can still fall inside 200 km.
const _maxKmFromProvince = 200.0;

void main() {
  test('known district lands on its coordinates', () {
    final c = userMapCenter('Pendik, İstanbul');
    expect(c, isNotNull);
    expect(c!.$1, closeTo(40.87, 0.05));
    expect(c.$2, closeTo(29.23, 0.07));
  });

  test('case and diacritic variants resolve to the same point', () {
    final expected = userMapCenter('Pendik, İstanbul');
    expect(userMapCenter('pendik, istanbul'), expected);
    expect(userMapCenter('PENDİK, İSTANBUL'), expected);
    expect(userMapCenter('Şişli, Istanbul'), userMapCenter('sisli, İstanbul'));
    expect(userMapCenter('Şişli, Istanbul'), isNotNull);
  });

  test('legacy free text, unknown pairs and empty input return null', () {
    expect(userMapCenter('Kurtköy'), isNull);
    expect(userMapCenter('Pendik, Ankara'), isNull);
    expect(userMapCenter(''), isNull);
    expect(userMapCenter(null), isNull);
  });

  test('districts whose area centre is far from the seat use the seat', () {
    void near(String loc, double lat, double lng) {
      final c = userMapCenter(loc);
      expect(c, isNotNull, reason: loc);
      expect(c!.$1, closeTo(lat, 0.03), reason: loc);
      expect(c.$2, closeTo(lng, 0.03), reason: loc);
    }

    near('Eyüpsultan, İstanbul', 41.048, 28.934);
    near('Çatalca, İstanbul', 41.143, 28.461);
    near('Altındağ, Ankara', 39.94, 32.86);
    near('Yenimahalle, Ankara', 39.97, 32.81);
  });

  test('a district without its own entry falls back to the province centre', () {
    final c = userMapCenter('Merkez, Yozgat');
    expect(c, isNotNull);
    expect(c!.$1, closeTo(39.82, 0.2));
    expect(c.$2, closeTo(34.80, 0.2));
  });

  test('every il/ilce pair in trLocations resolves to a point in Turkey', () {
    for (final il in trLocations.keys) {
      for (final ilce in trLocations[il] ?? const <String>[]) {
        final c = userMapCenter(formatTrLocation(il, ilce));
        expect(c, isNotNull, reason: '$ilce, $il');
        expect(c!.$1, inInclusiveRange(35.5, 42.5), reason: '$ilce, $il');
        expect(c.$2, inInclusiveRange(25.5, 45.0), reason: '$ilce, $il');
      }
    }
  });

  test('every district lies near its own province centre', () {
    for (final il in trLocations.keys) {
      final p = provinceCenter(il);
      expect(p, isNotNull, reason: il);
      for (final ilce in trLocations[il] ?? const <String>[]) {
        final c = userMapCenter(formatTrLocation(il, ilce))!;
        final km = _haversineKm(c.$1, c.$2, p!.$1, p.$2);
        expect(km, lessThan(_maxKmFromProvince), reason: '$ilce, $il');
      }
    }
  });

  test('a same-name district from another province would be caught', () {
    final van = userMapCenter('Edremit, Van')!;
    final balikesir = provinceCenter('Balıkesir')!;
    expect(_haversineKm(van.$1, van.$2, balikesir.$1, balikesir.$2),
        greaterThan(_maxKmFromProvince));
  });
}
