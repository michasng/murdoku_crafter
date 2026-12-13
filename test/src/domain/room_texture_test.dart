import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('RoomTexture', () {
    test('when asked for its display name, then it is formatted', () {
      expect(const RoomTexture('bretter_eiche').displayName, 'Bretter Eiche');
    });

    test('given an ordinary texture, then frames show for 100 ms', () {
      expect(
        const RoomTexture('sand').frameDuration,
        const Duration(milliseconds: 100),
      );
    });

    test('given magma, then frames show longer', () {
      expect(
        const RoomTexture('magma').frameDuration,
        const Duration(milliseconds: 400),
      );
    });
  });
}
