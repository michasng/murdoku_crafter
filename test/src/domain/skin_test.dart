import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('Skin', () {
    test('when asked for its display name, then it is formatted', () {
      expect(const Skin('dark_knight').displayName, 'Dark Knight');
    });
  });
}
