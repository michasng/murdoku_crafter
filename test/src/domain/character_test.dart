import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';

void main() {
  group('Character', () {
    Character characterNamed(String name) => Character(
      id: 0,
      name: name,
      avatar: Avatar.values.first,
      isVictim: false,
    );

    test('given a name, then its initial is the first letter', () {
      expect(characterNamed('Anton').initial, 'A');
    });

    test('given an empty name, then its initial is empty', () {
      expect(characterNamed('').initial, '');
    });
  });
}
