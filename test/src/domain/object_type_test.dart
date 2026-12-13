import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('ObjectType', () {
    test('given a type with variants, then the default one comes first', () {
      final objectType = ObjectType.flower;

      expect(objectType.variants.first, objectType.defaultVariant);
    });

    test('given a type, then its variant IDs are unique', () {
      for (final objectType in ObjectType.values) {
        final ids = objectType.variants.map((variant) => variant.id);
        expect(ids.toSet(), hasLength(ids.length), reason: objectType.name);
      }
    });

    test('given an unknown ID, then there is no variant', () {
      expect(ObjectType.flower.variantWithId('unknown_variant_id'), isNull);
    });

    test('given a known ID, then its variant is found', () {
      final variant = ObjectType.flower.variants.last;

      expect(ObjectType.flower.variantWithId(variant.id), variant);
    });

    test('given the default variant, then a cell stores nothing', () {
      final objectType = ObjectType.flower;

      expect(objectType.storedVariant(objectType.defaultVariant), isNull);
    });

    test('given another variant, then a cell stores it', () {
      final objectType = ObjectType.flower;
      final variant = objectType.variants.last;

      expect(objectType.storedVariant(variant), variant);
    });
  });
}
