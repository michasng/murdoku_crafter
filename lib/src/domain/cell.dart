import 'cardinal_direction.dart';
import 'object_type.dart';
import 'object_variant.dart';

final class Cell {
  const Cell({
    this.areaDefinitionId,
    this.areaId,
    this.objectType,
    this.objectVariant,
    this.objectOrientation,
    this.objectPartIndex,
    this.draftPersonId,
  }) : assert(
         (areaDefinitionId == null) == (areaId == null),
         'A cell has an area definition and an area, or neither',
       );

  static const empty = Cell();

  final int? areaDefinitionId;

  // Stable across edits, unlike the area's displayed label.
  final int? areaId;

  final ObjectType? objectType;

  final ObjectVariant? objectVariant;

  final CardinalDirection? objectOrientation;

  final int? objectPartIndex;

  final int? draftPersonId;

  // Function-typed so that nullable fields can be cleared to null.
  Cell copyWith({
    int? Function()? areaDefinitionId,
    int? Function()? areaId,
    ObjectType? Function()? objectType,
    ObjectVariant? Function()? objectVariant,
    CardinalDirection? Function()? objectOrientation,
    int? Function()? objectPartIndex,
    int? Function()? draftPersonId,
  }) => Cell(
    areaDefinitionId: areaDefinitionId == null
        ? this.areaDefinitionId
        : areaDefinitionId(),
    areaId: areaId == null ? this.areaId : areaId(),
    objectType: objectType == null ? this.objectType : objectType(),
    objectVariant: objectVariant == null ? this.objectVariant : objectVariant(),
    objectOrientation: objectOrientation == null
        ? this.objectOrientation
        : objectOrientation(),
    objectPartIndex: objectPartIndex == null
        ? this.objectPartIndex
        : objectPartIndex(),
    draftPersonId: draftPersonId == null ? this.draftPersonId : draftPersonId(),
  );

  bool get isEmpty => areaDefinitionId == null;

  ObjectVariant? get resolvedObjectVariant =>
      objectVariant ?? objectType?.defaultVariant;

  @override
  bool operator ==(Object other) =>
      other is Cell &&
      other.areaDefinitionId == areaDefinitionId &&
      other.areaId == areaId &&
      other.objectType == objectType &&
      other.objectVariant == objectVariant &&
      other.objectOrientation == objectOrientation &&
      other.objectPartIndex == objectPartIndex &&
      other.draftPersonId == draftPersonId;

  @override
  int get hashCode => Object.hash(
    areaDefinitionId,
    areaId,
    objectType,
    objectVariant,
    objectOrientation,
    objectPartIndex,
    draftPersonId,
  );
}
