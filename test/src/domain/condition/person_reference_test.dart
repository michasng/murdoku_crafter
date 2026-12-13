import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../../solver/build_test_puzzle.dart';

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

    test('given a named person, when matching, then only that person '
        'matches', () {
      const reference = NamedPerson(biankaId);

      expect(reference.matches(anton()), isFalse);
      expect(reference.matches(bianka()), isTrue);
      expect(reference.matches(otto), isFalse);
    });

    test('given "a suspect", when matching, then every suspect matches, '
        'but not the victim', () {
      const reference = AnySuspect();

      expect(reference.matches(anton()), isTrue);
      expect(reference.matches(bianka()), isTrue);
      expect(reference.matches(otto), isFalse);
    });

    test('given "a man", when matching, then every man matches, the victim '
        'included', () {
      const reference = AnyPersonOfGender(Gender.man);

      expect(reference.matches(anton()), isTrue);
      expect(reference.matches(bianka()), isFalse);
      expect(reference.matches(otto), isTrue);
    });

    test('given a named person, then it reads as their bold name', () {
      expect(
        const NamedPerson(biankaId).describeDative([anton(), bianka()]),
        const [TextSegment.bold('Bianka')],
      );
    });

    test('given "a suspect", then it reads as "einem Verdächtigen"', () {
      expect(const AnySuspect().describeDative(const []), const [
        TextSegment.plain('einem '),
        TextSegment.bold('Verdächtigen'),
      ]);
    });

    test('given "a man", then it reads as "einem Mann"', () {
      expect(
        const AnyPersonOfGender(Gender.man).describeDative(const []),
        const [TextSegment.plain('einem '), TextSegment.bold('Mann')],
      );
    });

    test('given "a woman", then it reads as "einer Frau"', () {
      expect(
        const AnyPersonOfGender(Gender.woman).describeDative(const []),
        const [TextSegment.plain('einer '), TextSegment.bold('Frau')],
      );
    });
  });
}
