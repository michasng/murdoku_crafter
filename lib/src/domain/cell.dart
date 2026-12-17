import 'cardinal_direction.dart';
import 'object_type.dart';
import 'object_variant.dart';

final class Cell {
  const Cell({
    this.roomDefinitionId,
    this.roomId,
    this.objectType,
    this.objectVariant,
    this.objectOrientation,
    this.objectPartIndex,
    this.draftCharacterId,
  }) : assert(
         (roomDefinitionId == null) == (roomId == null),
         'A cell has a room definition and a room, or neither',
       );

  static const empty = Cell();

  final int? roomDefinitionId;

  // Stable across edits, unlike the room's displayed label.
  final int? roomId;

  final ObjectType? objectType;

  final ObjectVariant? objectVariant;

  final CardinalDirection? objectOrientation;

  final int? objectPartIndex;

  final int? draftCharacterId;

  bool get isEmpty => roomDefinitionId == null;

  ObjectVariant? get resolvedObjectVariant =>
      objectVariant ?? objectType?.defaultVariant;

  @override
  bool operator ==(Object other) =>
      other is Cell &&
      other.roomDefinitionId == roomDefinitionId &&
      other.roomId == roomId &&
      other.objectType == objectType &&
      other.objectVariant == objectVariant &&
      other.objectOrientation == objectOrientation &&
      other.objectPartIndex == objectPartIndex &&
      other.draftCharacterId == draftCharacterId;

  @override
  int get hashCode => Object.hash(
    roomDefinitionId,
    roomId,
    objectType,
    objectVariant,
    objectOrientation,
    objectPartIndex,
    draftCharacterId,
  );
}
