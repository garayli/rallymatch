import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/data/tr_locations.dart';

void main() {
  group('displayTrLocation', () {
    test('Merkez shows only the province', () {
      expect(displayTrLocation('Merkez, Adıyaman'), 'Adıyaman');
      expect(displayTrLocation('merkez, adiyaman'), 'Adıyaman');
    });

    test('other districts are unchanged', () {
      expect(displayTrLocation('Pendik, İstanbul'), 'Pendik, İstanbul');
    });

    test('unparsable text is returned unchanged', () {
      expect(displayTrLocation('Kurtköy'), 'Kurtköy');
      expect(displayTrLocation(''), '');
      expect(displayTrLocation('Merkez, Nowhere'), 'Merkez, Nowhere');
    });
  });
}
