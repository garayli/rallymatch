// Stored `profiles.location` values (ADR-011, stored text never localized):
//   Türkiye   "<İlçe>, <İl>"            e.g. "Pendik, İstanbul"
//   KKTC      "<Turkish city>, KKTC"    e.g. "Girne, KKTC"
//   abroad    "<GeoNames name>, <ISO2>" e.g. "Baku, AZ"
// Only the country part of the display form is localized.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'tr_district_coords.dart';
import 'tr_locations.dart';
import 'world_countries.dart';

const String turkeyCode = 'TR';
const String kktcCode = 'KKTC';

/// Northern Cyprus cities (Turkish names, Turkish alphabetical order) and
/// hand-set approximate centres, for centring the map only.
const Map<String, (double, double)> kktcCities = {
  'Gazimağusa': (35.1249, 33.9414),
  'Girne': (35.3363, 33.3173),
  'Güzelyurt': (35.1987, 32.9934),
  'İskele': (35.2867, 33.8922),
  'Lefke': (35.1103, 32.8486),
  'Lefkoşa': (35.1856, 33.3640),
};

const String _citiesAsset = 'assets/data/world_cities.tsv';

/// A parsed stored location.
sealed class Location {
  const Location();
}

/// A Turkish district, canonical names.
final class TrLocation extends Location {
  final String il;
  final String ilce;
  const TrLocation(this.il, this.ilce);
}

/// A city outside Türkiye. [country] is an ISO2 code or [kktcCode]. KKTC
/// cities are canonical; other cities are the stored text (checked against
/// the city list only by [locationCenter], which needs the asset).
final class AbroadLocation extends Location {
  final String country;
  final String city;
  const AbroadLocation(this.country, this.city);
}

/// The stored string for a city abroad (or in KKTC).
String formatAbroadLocation(String country, String city) => '$city, $country';

/// Parses any stored value. Case and diacritics are ignored; legacy free text
/// ("cyprus kyrenia"), unknown countries and empty input return null.
Location? parseLocation(String? value) {
  final tr = parseTrLocation(value);
  if (tr != null) return TrLocation(tr.il, tr.ilce);
  final parts = (value ?? '').split(',');
  if (parts.length != 2) return null;
  final city = parts[0].trim();
  final country = parts[1].trim().toUpperCase();
  if (city.isEmpty) return null;
  if (country == kktcCode) {
    final key = foldTr(city);
    for (final c in kktcCities.keys) {
      if (foldTr(c) == key) return AbroadLocation(kktcCode, c);
    }
    return null;
  }
  if (country == turkeyCode || !_isCountry(country)) return null;
  return AbroadLocation(country, city);
}

bool _isCountry(String code) => countryNames['en']?.containsKey(code) ?? false;

/// Localized country name; falls back to English, then the code.
String countryName(String code, String languageCode) =>
    countryNames[languageCode]?[code] ?? countryNames['en']?[code] ?? code;

/// Display form of a stored location. Türkiye: "Merkez, Adıyaman" shows as
/// "Adıyaman", other districts unchanged. Abroad: "<city>, <localized
/// country>". Unparsable text is returned unchanged.
String displayLocation(String value, String languageCode) {
  return switch (parseLocation(value)) {
    TrLocation(il: final il, ilce: 'Merkez') => il,
    TrLocation() || null => value,
    AbroadLocation(:final country, :final city) =>
      '$city, ${countryName(country, languageCode)}',
  };
}

/// Display form of a server city key (`court_suggestions`, `lobbies.city`):
/// Türkiye "<İl>, TR" shows as "<İl>"; abroad and KKTC keys are stored
/// locations, shown by [displayLocation].
String displayCityKey(String key, String languageCode) {
  final parts = key.split(',');
  if (parts.length == 2 && parts[1].trim().toUpperCase() == turkeyCode) {
    return parts[0].trim();
  }
  return displayLocation(key, languageCode);
}

/// Text to match a search query against: the stored value plus its display
/// form in every UI language ("Baku, AZ" is found by "Azerbaycan" and
/// "Azerbaijan"; KKTC also by "Kuzey Kıbrıs"). Folded with [foldTr]: fold
/// the query the same way.
String locationSearchText(String value) => foldTr({
      value,
      for (final lang in countryNames.keys) displayLocation(value, lang),
      if (parseLocation(value) case AbroadLocation(country: kktcCode))
        'Kuzey Kıbrıs',
    }.join(' '));

/// Folded country names in every UI language, by ISO2 code or [kktcCode]
/// (KKTC also "Kuzey Kıbrıs") — the country part of [locationSearchText].
/// Türkiye is left out: its stored values carry no country code.
final Map<String, List<String>> _countrySearchNames = {
  for (final code in countryNames['en']?.keys ?? const <String>[])
    if (code != turkeyCode)
      code: {
        for (final lang in countryNames.keys) foldTr(countryName(code, lang)),
        if (code == kktcCode) foldTr('Kuzey Kıbrıs'),
      }.toList(),
};

/// Country codes whose name, in any UI language, contains [query] (folded
/// with [foldTr]). Lets a server-side search find "Baku, AZ" by "Azerbaijan",
/// as [locationSearchText] does locally. Empty for a blank query.
List<String> countryCodesMatching(String query) {
  final q = foldTr(query);
  if (q.isEmpty) return const [];
  return [
    for (final MapEntry(key: code, value: names) in _countrySearchNames.entries)
      if (names.any((n) => n.contains(q))) code,
  ];
}

/// A city from the GeoNames list. [name] is the label and the stored value;
/// [aliases] (other spellings, e.g. "München" for "Munich") are for search
/// only.
class WorldCity {
  final String name;
  final String asciiName;
  final double lat;
  final double lng;
  final List<String> aliases;
  const WorldCity(this.name, this.asciiName, this.lat, this.lng,
      {this.aliases = const []});
}

Future<Map<String, List<WorldCity>>>? _cities;

/// Cities by ISO2 code, loaded from the asset once and cached. Each list is
/// in alphabetical order with unique names.
Future<Map<String, List<WorldCity>>> loadWorldCities() =>
    _cities ??= _loadCities().catchError((Object e, StackTrace st) {
      _cities = null; // allow a retry
      Error.throwWithStackTrace(e, st);
    });

Future<Map<String, List<WorldCity>>> _loadCities() async {
  // load + utf8.decode rather than loadString: loadString decodes files over
  // 50 KB in a separate isolate, which never completes in widget tests.
  final data = await rootBundle.load(_citiesAsset);
  return parseWorldCities(utf8.decode(data.buffer.asUint8List()));
}

/// Parses the `world_cities.tsv` format. Public for tests.
@visibleForTesting
Map<String, List<WorldCity>> parseWorldCities(String tsv) {
  final byCountry = <String, List<WorldCity>>{};
  for (final line in const LineSplitter().convert(tsv)) {
    if (line.isEmpty || line.startsWith('#')) continue;
    final c = line.split('\t');
    if (c.length != 5 && c.length != 6) continue;
    final lat = double.tryParse(c[3]);
    final lng = double.tryParse(c[4]);
    if (lat == null || lng == null) continue;
    (byCountry[c[0]] ??= [])
        .add(WorldCity(c[1], c[2].isEmpty ? c[1] : c[2], lat, lng,
            aliases: c.length == 6 ? c[5].split('|') : const []));
  }
  return byCountry;
}

/// City names offered for [country] (ISO2 or [kktcCode]).
Future<List<WorldCity>> citiesOf(String country) async {
  if (country == kktcCode) {
    return [
      for (final MapEntry(key: name, value: (lat, lng)) in kktcCities.entries)
        WorldCity(name, name, lat, lng),
    ];
  }
  return (await loadWorldCities())[country] ?? const [];
}

/// Map centre (lat, lng) for the locations that need no asset: Türkiye and
/// KKTC. Null for anything else (use [locationCenter]).
(double, double)? locationCenterSync(String? value) {
  return switch (parseLocation(value)) {
    TrLocation() => userMapCenter(value),
    AbroadLocation(country: kktcCode, :final city) => kktcCities[city],
    _ => null,
  };
}

/// Map centre (lat, lng) for any stored location. Null for legacy free text,
/// an unknown country, or a city not in that country's list.
Future<(double, double)?> locationCenter(String? value) async {
  final loc = parseLocation(value);
  if (loc is! AbroadLocation || loc.country == kktcCode) {
    return locationCenterSync(value);
  }
  final key = foldTr(loc.city);
  final cities = await citiesOf(loc.country);
  // An exact name beats another city's asciiname.
  final city = cities.where((c) => foldTr(c.name) == key).firstOrNull ??
      cities.where((c) => foldTr(c.asciiName) == key).firstOrNull;
  return city == null ? null : (city.lat, city.lng);
}
