import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('RoomTexture', () {
    test('when asked for its display name, then it is formatted', () {
      expect(const RoomTexture('bretter_eiche').displayName, 'Bretter Eiche');
    });
  });
}
