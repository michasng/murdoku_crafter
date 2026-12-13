import '../../domain/index.dart';

enum ObjectTypeFilter {
  all,

  cellObjectsOnly,

  occupiableOnly,

  borderObjectsOnly;

  bool matches(ObjectType objectType) => switch (this) {
    ObjectTypeFilter.all => true,
    ObjectTypeFilter.cellObjectsOnly => !objectType.isBorderObject,
    ObjectTypeFilter.occupiableOnly => objectType.isOccupiable,
    ObjectTypeFilter.borderObjectsOnly => objectType.isBorderObject,
  };
}
