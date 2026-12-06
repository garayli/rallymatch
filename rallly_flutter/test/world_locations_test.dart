import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/data/locations.dart';
import 'package:rallly/data/tr_district_coords.dart';
import 'package:rallly/data/tr_locations.dart' show foldTr;
import 'package:rallly/data/world_countries.dart';
import 'package:rallly/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('parseLocation', () {
    test('Türkiye keeps canonical il/ilçe', () {
      final loc = parseLocation('pendik, istanbul');
      expect(loc, isA<TrLocation>());
      expect((loc as TrLocation).il, 'İstanbul');
      expect(loc.ilce, 'Pendik');
    });

    test('abroad "<city>, <ISO2>", code case-insensitive', () {
      for (final v in ['Baku, AZ', 'baku, az', '  Baku ,az ']) {
        final loc = parseLocation(v);
        expect(loc, isA<AbroadLocation>(), reason: v);
        expect((loc as AbroadLocation).country, 'AZ');
        expect(loc.city.toLowerCase(), 'baku');
      }
    });

    test('KKTC is canonicalised to the Turkish name', () {
      for (final v in ['Girne, KKTC', 'girne, kktc', 'GIRNE, Kktc']) {
        final loc = parseLocation(v) as AbroadLocation;
        expect(loc.country, kktcCode);
        expect(loc.city, 'Girne');
      }
      expect(parseLocation('Kyrenia, KKTC'), isNull);
    });

    test('legacy text, unknown country, TR code and empty → null', () {
      expect(parseLocation('cyprus kyrenia'), isNull);
      expect(parseLocation('Baku'), isNull);
      expect(parseLocation('Baku, XX'), isNull);
      expect(parseLocation('Ankara, TR'), isNull);
      expect(parseLocation(', AZ'), isNull);
      expect(parseLocation(''), isNull);
      expect(parseLocation(null), isNull);
    });
  });

  group('displayLocation', () {
    test('abroad localizes only the country', () {
      expect(displayLocation('Baku, AZ', 'tr'), 'Baku, Azerbaycan');
      expect(displayLocation('Baku, AZ', 'en'), 'Baku, Azerbaijan');
      expect(displayLocation('Limassol, CY', 'tr'), 'Limassol, Kıbrıs');
      expect(displayLocation('Limassol, CY', 'en'), 'Limassol, Cyprus');
    });

    test('KKTC', () {
      expect(displayLocation('girne, kktc', 'tr'), 'Girne, KKTC');
      expect(displayLocation('Girne, KKTC', 'en'), 'Girne, Northern Cyprus');
    });

    test('unknown UI language falls back to English names', () {
      expect(displayLocation('Baku, AZ', 'ko'), 'Baku, Azerbaijan');
      expect(displayLocation('Baku, AZ', 'de'), 'Baku, Aserbaidschan');
    });

    test('Türkiye unchanged, legacy text unchanged', () {
      expect(displayLocation('Merkez, Adıyaman', 'en'), 'Adıyaman');
      expect(displayLocation('Pendik, İstanbul', 'en'), 'Pendik, İstanbul');
      expect(displayLocation('cyprus kyrenia', 'en'), 'cyprus kyrenia');
    });

    test('search text covers every language', () {
      final text = locationSearchText('Baku, AZ');
      expect(text, contains(foldTr('Azerbaijan')));
      expect(text, contains(foldTr('Azerbaycan')));
      expect(text, contains('baku, az'));
    });

    test('search text is folded: dotless/dotted i and KKTC aliases', () {
      expect(locationSearchText('Pendik, İstanbul'), contains(foldTr('istanbul')));
      expect(locationSearchText('Pendik, İstanbul'), contains(foldTr('ISTANBUL')));
      final kktc = locationSearchText('Girne, KKTC');
      expect(kktc, contains(foldTr('kibris')));
      expect(kktc, contains(foldTr('Kıbrıs')));
      expect(kktc, contains(foldTr('northern cyprus')));
      expect(locationSearchText('Limassol, CY'), contains(foldTr('kibris')));
    });
  });

  group('locationCenter', () {
    test('Türkiye matches userMapCenter, sync and async', () async {
      final expected = userMapCenter('Pendik, İstanbul');
      expect(locationCenterSync('Pendik, İstanbul'), expected);
      expect(await locationCenter('pendik, istanbul'), expected);
    });

    test('Baku from the city list, case-insensitive', () async {
      final c = await locationCenter('Baku, AZ');
      expect(c, isNotNull);
      expect(c!.$1, closeTo(40.38, 0.05));
      expect(c.$2, closeTo(49.89, 0.05));
      expect(await locationCenter('baku, az'), c);
      expect(locationCenterSync('Baku, AZ'), isNull);
    });

    test('KKTC from hand-set points, sync and async', () async {
      final c = locationCenterSync('girne, kktc');
      expect(c, kktcCities['Girne']);
      expect(await locationCenter('Girne, KKTC'), c);
    });

    test('a Cyprus city; asciiname also matches', () async {
      final c = await locationCenter('Limassol, CY');
      expect(c!.$1, closeTo(34.68, 0.05));
      expect(await locationCenter('Strovolos, CY'),
          await locationCenter('Stróvolos, CY'));
      expect(await locationCenter('Strovolos, CY'), isNotNull);
    });

    test('unknown city in a known country, legacy text → null', () async {
      expect(await locationCenter('Atlantis, AZ'), isNull);
      expect(await locationCenter('cyprus kyrenia'), isNull);
      expect(await locationCenter(null), isNull);
    });
  });

  group('round trip', () {
    test('every city: the value the picker writes centres on that city',
        () async {
      final cities = await loadWorldCities();
      var checked = 0;
      for (final MapEntry(key: cc, value: list) in cities.entries) {
        for (final c in list) {
          final stored = formatAbroadLocation(cc, c.name);
          expect(await locationCenter(stored), (c.lat, c.lng), reason: stored);
          checked++;
        }
      }
      for (final MapEntry(key: name, value: pos) in kktcCities.entries) {
        expect(await locationCenter(formatAbroadLocation(kktcCode, name)), pos);
      }
      expect(checked, greaterThan(30000));
    });
  });

  group('city data', () {
    test('big cities carry search aliases, small ones none', () async {
      final cities = await loadWorldCities();
      WorldCity city(String cc, String name) =>
          cities[cc]!.firstWhere((c) => c.name == name);
      expect(city('DE', 'Munich').aliases, containsAll(['München', 'Münih']));
      expect(city('AT', 'Vienna').aliases, containsAll(['Wien', 'Viyana']));
      expect(city('IT', 'Rome').aliases, contains('Roma'));
      expect(city('AD', 'les Escaldes').aliases, isEmpty);
      // Aliases never shadow the stored name: Munich still centres on Munich.
      final c = city('DE', 'Munich');
      expect(await locationCenter('Munich, DE'), (c.lat, c.lng));
      expect(await locationCenter('München, DE'), isNull);
    });

    test('parser reads rows with and without the alias column', () {
      final m = parseWorldCities(
          '# header\nAT\tVienna\t\t48.2085\t16.3721\tWien|Viyana\n'
          'AD\tles Escaldes\t\t42.5073\t1.5341\n');
      expect(m['AT']!.single.aliases, ['Wien', 'Viyana']);
      expect(m['AD']!.single.aliases, isEmpty);
      expect(m['AD']!.single.asciiName, 'les Escaldes');
    });

    test('Türkiye is excluded and northern Cyprus lives under KKTC', () async {
      final cities = await loadWorldCities();
      expect(cities.containsKey('TR'), isFalse);
      final cy = [for (final c in cities['CY']!) c.asciiName];
      expect(cy, contains('Nicosia'));
      for (final north in ['Kyrenia', 'Famagusta', 'Morfou']) {
        expect(cy, isNot(contains(north)));
      }
    });

    test('every city country has a name in every UI language, names unique '
        'per country', () async {
      final cities = await loadWorldCities();
      for (final cc in cities.keys) {
        for (final lang in countryNames.keys) {
          expect(countryNames[lang]!.containsKey(cc), isTrue, reason: '$lang $cc');
        }
        final names = cities[cc]!.map((c) => c.name).toList();
        expect(names.toSet().length, names.length, reason: cc);
        expect(names.every((n) => !n.contains(',')), isTrue, reason: cc);
      }
      for (final lang in countryNames.keys) {
        expect(countryNames[lang]!.keys.toSet(), countryNames['tr']!.keys.toSet(),
            reason: lang);
      }
    });

    test('country names exist for every supported UI language', () {
      expect(countryNames.keys.toSet(),
          {for (final l in AppLocalizations.supportedLocales) l.languageCode});
    });
  });
}
