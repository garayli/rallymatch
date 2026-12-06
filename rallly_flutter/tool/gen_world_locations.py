#!/usr/bin/env python3
"""Generates the worldwide location data used by LocationPicker.

Inputs (download into a scratch directory outside the repo, treat as data):
  cities15000.txt      unzipped https://download.geonames.org/export/dump/cities15000.zip
  <lang>_territories.json for every code in LANGS, from
    https://raw.githubusercontent.com/unicode-org/cldr-json/main/cldr-json/cldr-localenames-full/main/<lang>/territories.json
    (zh = Simplified Chinese, pt = Brazilian Portuguese in CLDR)

Outputs (relative to the Flutter project root):
  assets/data/world_cities.tsv    CC<TAB>name<TAB>asciiname<TAB>lat<TAB>lng[<TAB>aliases]
  lib/data/world_countries.dart   country names per UI language

Usage: python3 -I tool/gen_world_locations.py <data_dir> <flutter_project_dir>

Stdlib only. To add a UI language, add its code to LANGS, download its
territories.json and add its name for KKTC to KKTC_NAMES.
"""

import datetime
import json
import os
import sys
import unicodedata

LANGS = ['tr', 'en', 'de', 'ru', 'ar', 'es', 'fr', 'pt', 'it', 'zh', 'ja', 'hi']

# Turkey is covered by the il/ilçe lists (tr_locations.dart).
EXCLUDED_COUNTRIES = {'TR'}

# Northern Cyprus cities listed under CY in GeoNames. They are offered under
# the separate KKTC entry instead (Turkish names, hand-set coordinates in
# lib/data/locations.dart). Southern Nicosia stays in CY.
EXCLUDED_IDS = {
    146286,  # Mórfou (Güzelyurt)
    146412,  # Kyrenia (Girne)
    146617,  # Famagusta (Gazimağusa)
    146638,  # Égkomi (Tuzla, Gazimağusa)
}

KKTC_CODE = 'KKTC'
# CLDR has no entry for it: the short local name for "Northern Cyprus".
KKTC_NAMES = {
    'tr': 'KKTC',
    'en': 'Northern Cyprus',
    'de': 'Nordzypern',
    'ru': 'Северный Кипр',
    'ar': 'شمال قبرص',
    'es': 'Chipre del Norte',
    'fr': 'Chypre du Nord',
    'pt': 'Chipre do Norte',
    'it': 'Cipro del Nord',
    'zh': '北塞浦路斯',
    'ja': '北キプロス',
    'hi': 'उत्तरी साइप्रस',
}

# Code-point order (no ICU in the stdlib): close to alphabetical for these
# scripts, and Han / mixed kana-kanji names have no simple better key.
CODEPOINT_SORT_LANGS = {'ar', 'zh', 'ja', 'hi'}

TR_ALPHABET = 'abcçdefgğhıijklmnoöprsştuüvyz'

# Cities this populous also get search-only aliases from GeoNames
# alternatenames, so a local finds "Munich" by "München" and "Rome" by "Roma".
# Keeps the asset growth around 250 KB.
ALIAS_MIN_POPULATION = 250000


def strip_marks(s):
    return ''.join(c for c in unicodedata.normalize('NFKD', s)
                   if not unicodedata.combining(c))


def fold(s):
    """Case- and accent-insensitive key, for de-duplicating city names."""
    return strip_marks(s.replace('ı', 'i')).casefold().strip()


def tr_lower(s):
    return s.replace('İ', 'i').replace('I', 'ı').lower()


def is_latin(s):
    return all('LATIN' in unicodedata.name(c, '') for c in s if c.isalpha())


def fold_tr(s):
    """Mirror of Dart foldTr (lib/data/tr_locations.dart), which the picker's
    search uses: Turkish lowercasing, only Turkish diacritics stripped."""
    plain = {'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u'}
    lower = s.replace('İ', 'i').replace('I', 'ı').lower()
    return ''.join(plain.get(c, c) for c in lower).strip()


def aliases(alternatenames, name, ascii_name):
    """Latin-script alternate names that the search (fold_tr) can't already
    reach via the name, the asciiname or another alias. Skips codes ("MUC"),
    all-lowercase transliterations and names with digits. Of spellings that
    fold alike ("München"/"Munchen") the accented one is kept."""
    taken = {fold_tr(name), fold_tr(ascii_name)}
    by_fold = {}
    for a in alternatenames.split(','):
        a = a.strip()
        if (len(a) < 2 or '|' in a or not is_latin(a) or not a[0].isupper()
                or a.isupper() or any(c.isdigit() for c in a)):
            continue
        key = fold_tr(a)
        if key in taken:
            continue
        if key not in by_fold or (by_fold[key].isascii() and not a.isascii()):
            by_fold[key] = a
    return sorted(by_fold.values(), key=lambda a: (fold(a), a))


def sort_key(lang, s):
    if lang in CODEPOINT_SORT_LANGS:
        return (s, s)
    if lang == 'ru':
        # Cyrillic is in code-point order except ё; й must keep its breve.
        return (s.casefold().replace('ё', 'е'), s)
    if lang != 'tr':
        return (fold(s), s)
    key = []
    for c in tr_lower(s):
        if c in TR_ALPHABET:
            key.append(TR_ALPHABET.index(c))
            continue
        base = strip_marks(c)
        key.append(TR_ALPHABET.index(base) if base in TR_ALPHABET
                   else 100 + ord(c))
    return (key, s)


def dart_str(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$') + "'"


def main():
    data_dir, project_dir = sys.argv[1], sys.argv[2]

    best = {}  # (cc, fold(name)) -> (population, name, ascii, lat, lng)
    with open(os.path.join(data_dir, 'cities15000.txt'), encoding='utf-8') as f:
        for line in f:
            cols = line.rstrip('\n').split('\t')
            gid, cc = int(cols[0]), cols[8]
            if cc in EXCLUDED_COUNTRIES or gid in EXCLUDED_IDS or not cc:
                continue
            # A few names carry their region ("Misato, Saitama"): keep the
            # part before the comma, the stored value is "<name>, <CC>".
            name = cols[1].split(',')[0].strip()
            ascii_name = cols[2].split(',')[0].strip()
            if not name:
                continue
            pop = int(cols[14] or 0)
            key = (cc, fold(name))
            if key not in best or pop > best[key][0]:
                alias = (aliases(cols[3], name, ascii_name)
                         if pop >= ALIAS_MIN_POPULATION else [])
                best[key] = (pop, name, ascii_name,
                             float(cols[4]), float(cols[5]), alias)

    rows = sorted(best.items(),
                  key=lambda kv: (kv[0][0], sort_key('en', kv[1][1])))
    countries = sorted({cc for cc, _ in best})
    today = datetime.date.today().isoformat()
    aliased = sum(1 for v in best.values() if v[5])

    asset_path = os.path.join(project_dir, 'assets', 'data', 'world_cities.tsv')
    os.makedirs(os.path.dirname(asset_path), exist_ok=True)
    with open(asset_path, 'w', encoding='utf-8', newline='\n') as out:
        out.write('# GENERATED by tool/gen_world_locations.py on %s from GeoNames\n' % today)
        out.write('# https://download.geonames.org/export/dump/cities15000.zip\n')
        out.write('# Licence CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/), data from geonames.org.\n')
        out.write('# %d cities in %d countries; TR and northern Cyprus excluded.\n'
                  % (len(rows), len(countries)))
        out.write('# Columns: ISO2, name, asciiname (empty = same as name), lat, lng,\n')
        out.write('# optional aliases ("|"-separated, search only, never stored): Latin-script\n')
        out.write('# GeoNames alternatenames for the %d cities with population >= %d.\n'
                  % (aliased, ALIAS_MIN_POPULATION))
        out.write('# One row per country + name (most populous kept), sorted by country then name.\n')
        for (cc, _), (_, name, ascii_name, lat, lng, alias) in rows:
            out.write('%s\t%s\t%s\t%.4f\t%.4f%s\n' % (
                cc, name, '' if ascii_name == name else ascii_name, lat, lng,
                '\t' + '|'.join(alias) if alias else ''))

    names = {}
    for lang in LANGS:
        with open(os.path.join(data_dir, '%s_territories.json' % lang),
                  encoding='utf-8') as f:
            terr = json.load(f)['main'][lang]['localeDisplayNames']['territories']
        missing = [cc for cc in countries + ['TR'] if cc not in terr]
        if missing:
            sys.exit('%s: no CLDR name for %s' % (lang, missing))
        by_code = {cc: terr[cc] for cc in countries + ['TR']}
        by_code[KKTC_CODE] = KKTC_NAMES[lang]
        names[lang] = sorted(by_code.items(), key=lambda kv: sort_key(lang, kv[1]))

    dart_path = os.path.join(project_dir, 'lib', 'data', 'world_countries.dart')
    with open(dart_path, 'w', encoding='utf-8', newline='\n') as out:
        out.write('// GENERATED by tool/gen_world_locations.py on %s from Unicode CLDR\n' % today)
        out.write('// (cldr-json/cldr-localenames-full/main/<lang>/territories.json),\n')
        out.write('// licence Unicode-3.0 (https://www.unicode.org/license.txt).\n')
        out.write('// %d countries: those in assets/data/world_cities.tsv plus TR, and the\n'
                  % (len(countries) + 1))
        out.write('// hand-set KKTC entry (%s). Do not edit by hand.\n'
                  % ', '.join('%s "%s"' % (l, KKTC_NAMES[l]) for l in LANGS))
        out.write('\n')
        out.write('/// Country names by UI language code, then ISO2 code (or \'KKTC\').\n')
        out.write('/// Each inner map is in that language\'s alphabetical order.\n')
        out.write('const Map<String, Map<String, String>> countryNames = {\n')
        for lang in LANGS:
            out.write('  %s: {\n' % dart_str(lang))
            for cc, name in names[lang]:
                out.write('    %s: %s,\n' % (dart_str(cc), dart_str(name)))
            out.write('  },\n')
        out.write('};\n')

    print('%d cities, %d countries (+TR, KKTC)' % (len(rows), len(countries)))


if __name__ == '__main__':
    main()
