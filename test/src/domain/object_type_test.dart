import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('ObjectType', () {
    test('given a type with variants, then the default one comes first', () {
      expect(ObjectType.flower.variants, [
        const ObjectVariant('dandelion'),
        const ObjectVariant('poppy'),
      ]);
    });

    test('given ores, then all 17 are variants of one type', () {
      expect(ObjectType.ore.variants, hasLength(17));
    });

    test('given a type, then its variant IDs are unique', () {
      for (final objectType in ObjectType.values) {
        final ids = objectType.variants.map((variant) => variant.id);
        expect(ids.toSet(), hasLength(ids.length), reason: objectType.name);
      }
    });

    test('given an unknown ID, then there is no variant', () {
      expect(ObjectType.flower.variantWithId('rose'), isNull);
      expect(
        ObjectType.flower.variantWithId('poppy'),
        const ObjectVariant('poppy'),
      );
    });

    test('given the default variant, then a cell stores nothing', () {
      expect(
        ObjectType.flower.storedVariant(ObjectType.flower.defaultVariant),
        isNull,
      );
      expect(
        ObjectType.flower.storedVariant(const ObjectVariant('poppy')),
        const ObjectVariant('poppy'),
      );
    });
  });
}
