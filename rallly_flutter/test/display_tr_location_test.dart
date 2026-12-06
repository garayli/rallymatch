import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/data/locations.dart';

void main() {
  group('displayLocation (Türkiye)', () {
    test('Merkez shows only the province', () {
      expect(displayLocation('Merkez, Adıyaman', 'tr'), 'Adıyaman');
      expect(displayLocation('merkez, adiyaman', 'tr'), 'Adıyaman');
    });

    test('other districts are unchanged', () {
      expect(displayLocation('Pendik, İstanbul', 'tr'), 'Pendik, İstanbul');
    });

    test('unparsable text is returned unchanged', () {
      expect(displayLocation('Kurtköy', 'tr'), 'Kurtköy');
      expect(displayLocation('', 'tr'), '');
      expect(displayLocation('Merkez, Nowhere', 'tr'), 'Merkez, Nowhere');
    });
  });
}
