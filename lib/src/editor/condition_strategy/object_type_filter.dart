import '../../domain/index.dart';

/// Which [ObjectType] values an [ObjectsField] offers for selection.
enum ObjectTypeFilter {
  /// Every object type, including border objects.
  all,

  /// Only objects that sit inside a cell, excluding border objects.
  cellObjectsOnly,

  /// Only occupiable object types.
  occupiableOnly,

  /// Only border object types.
  borderObjectsOnly;

  /// Whether [objectType] is allowed by this filter.
  bool matches(ObjectType objectType) => switch (this) {
    ObjectTypeFilter.all => true,
    ObjectTypeFilter.cellObjectsOnly => !objectType.isBorderObject,
    ObjectTypeFilter.occupiableOnly => objectType.isOccupiable,
    ObjectTypeFilter.borderObjectsOnly => objectType.isBorderObject,
  };
}
