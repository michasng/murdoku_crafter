import '../../domain/index.dart';

enum ObjectTypeFilter {
  all,

  cellObjectsOnly,

  occupiableOnly,

  edgeObjectsOnly;

  bool matches(ObjectType objectType) => switch (this) {
    ObjectTypeFilter.all => true,
    ObjectTypeFilter.cellObjectsOnly => !objectType.isEdgeObject,
    ObjectTypeFilter.occupiableOnly => objectType.isOccupiable,
    ObjectTypeFilter.edgeObjectsOnly => objectType.isEdgeObject,
  };
}
