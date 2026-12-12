import 'cardinal_direction.dart';
import 'object_type.dart';
import 'object_variant.dart';

/// One position on the map; without a room definition it is empty and not
/// part of the map.
final class Cell {
  /// Creates a cell.
  const Cell({
    this.roomDefinitionId,
    this.objectType,
    this.objectVariant,
    this.objectOrientation,
    this.objectPartIndex,
    this.draftCharacterId,
  });

  /// An empty cell.
  static const empty = Cell();

  /// The room definition painted on this cell, if any.
  final int? roomDefinitionId;

  /// The object on this cell, if any.
  final ObjectType? objectType;

  /// The variant of the object on this cell; null means the object type's
  /// default variant.
  final ObjectVariant? objectVariant;

  /// The orientation of the multi-cell object on this cell, if any.
  final CardinalDirection? objectOrientation;

  /// The zero-based part index of the multi-cell object on this cell, if any.
  final int? objectPartIndex;

  /// The character placed here as a draft solution in the editor, if any.
  final int? draftCharacterId;

  /// Whether this cell is not part of the map.
  bool get isEmpty => roomDefinitionId == null;

  /// The variant of the object on this cell, resolved to the type's default
  /// if none is stored; null without an object.
  ObjectVariant? get resolvedObjectVariant =>
      objectVariant ?? objectType?.defaultVariant;

  @override
  bool operator ==(Object other) =>
      other is Cell &&
      other.roomDefinitionId == roomDefinitionId &&
      other.objectType == objectType &&
      other.objectVariant == objectVariant &&
      other.objectOrientation == objectOrientation &&
      other.objectPartIndex == objectPartIndex &&
      other.draftCharacterId == draftCharacterId;

  @override
  int get hashCode => Object.hash(
    roomDefinitionId,
    objectType,
    objectVariant,
    objectOrientation,
    objectPartIndex,
    draftCharacterId,
  );
}
