import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';

void main() {
  group('PersonReference', () {
    test('given a man reference, then it round trips as "man"', () {
      const reference = AnyPersonOfGender(Gender.man);

      expect(reference.json, 'man');
      expect(PersonReference.fromJson(reference.json), reference);
    });

    test('given a woman reference, then it round trips as "woman"', () {
      const reference = AnyPersonOfGender(Gender.woman);

      expect(reference.json, 'woman');
      expect(PersonReference.fromJson(reference.json), reference);
    });

    test('given references of different genders, then they are unequal', () {
      expect(
        AnyPersonOfGender(Gender.man),
        isNot(AnyPersonOfGender(Gender.woman)),
      );
      expect(
        AnyPersonOfGender(Gender.man).hashCode,
        isNot(AnyPersonOfGender(Gender.woman).hashCode),
      );
    });

    test('given an unknown marker, then decoding fails', () {
      expect(() => PersonReference.fromJson('stranger'), throwsFormatException);
      expect(() => PersonReference.fromJson(true), throwsFormatException);
    });
  });
}
