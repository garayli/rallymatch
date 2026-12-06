import 'package:flutter/painting.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/data/locations.dart';
import 'package:rallly/main.dart' show LocaleNotifier;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('displayLocation edge cases', () {
    test('lowercase "baku, az" localizes the country', () {
      expect(displayLocation('baku, az', 'tr'), 'baku, Azerbaycan');
      expect(displayLocation('baku, az', 'en'), 'baku, Azerbaijan');
    });

    test('Girne, KKTC in en and tr', () {
      expect(displayLocation('Girne, KKTC', 'en'), 'Girne, Northern Cyprus');
      expect(displayLocation('Girne, KKTC', 'tr'), 'Girne, KKTC');
    });

    test('unknown country code returned unchanged', () {
      expect(displayLocation('Paris, XX', 'en'), 'Paris, XX');
      expect(displayLocation('Paris, XX', 'tr'), 'Paris, XX');
    });

    test('empty string does not throw', () {
      expect(displayLocation('', 'en'), '');
    });
  });

  group('locationCenter edge cases', () {
    test('Baku, AZ is near (40.38, 49.89)', () async {
      final c = await locationCenter('Baku, AZ');
      expect(c, isNotNull);
      expect(c!.$1, closeTo(40.38, 0.1));
      expect(c.$2, closeTo(49.89, 0.1));
    });

    test('Kyrenia, CY is null (moved to KKTC)', () async {
      expect(await locationCenter('Kyrenia, CY'), isNull);
    });

    test('Turkish value still centres as before', () async {
      final c = await locationCenter('Pendik, İstanbul');
      expect(c, isNotNull);
      expect(c, locationCenterSync('Pendik, İstanbul'));
    });

    test('unknown country code has no centre', () async {
      expect(await locationCenter('Paris, XX'), isNull);
    });
  });

  group('LocaleNotifier.load', () {
    test('restores saved "en"', () async {
      SharedPreferences.setMockInitialValues({'app_locale': 'en'});
      final n = LocaleNotifier();
      await n.load();
      expect(n.value, const Locale('en'));
    });

    test('restores saved "tr"', () async {
      SharedPreferences.setMockInitialValues({'app_locale': 'tr'});
      final n = LocaleNotifier();
      await n.load();
      expect(n.value, const Locale('tr'));
    });

    test('invalid saved value falls back to system (null)', () async {
      SharedPreferences.setMockInitialValues({'app_locale': 'zz'});
      final n = LocaleNotifier();
      await n.load();
      expect(n.value, isNull);
    });

    test('nothing saved -> null', () async {
      SharedPreferences.setMockInitialValues({});
      final n = LocaleNotifier();
      await n.load();
      expect(n.value, isNull);
    });
  });
}
