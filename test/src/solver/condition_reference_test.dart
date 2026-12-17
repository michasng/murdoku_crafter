import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

void main() {
  group('ConditionReference', () {
    group('when comparing two references', () {
      test('equals another reference with the same character and index', () {
        const first = ConditionReference(characterId: 1, conditionIndex: 2);
        const second = ConditionReference(characterId: 1, conditionIndex: 2);

        expect(first, equals(second));
        expect(first.hashCode, equals(second.hashCode));
      });

      test('differs when character id or condition index differs', () {
        const base = ConditionReference(characterId: 1, conditionIndex: 2);

        expect(
          base,
          isNot(
            equals(const ConditionReference(characterId: 2, conditionIndex: 2)),
          ),
        );
        expect(
          base,
          isNot(
            equals(const ConditionReference(characterId: 1, conditionIndex: 3)),
          ),
        );
      });
    });
  });
}
