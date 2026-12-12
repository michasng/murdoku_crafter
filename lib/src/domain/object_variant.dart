import 'cell_offset.dart';

const _singleCellFootprint = [CellOffset.zero];

/// An alternative appearance of an object type, possibly spanning several
/// cells.
final class ObjectVariant {
  /// Creates the variant identified by [id], the base name of its PNG texture.
  ///
  /// Multi-cell variants list their part cells in [footprint] and, unless the
  /// object type is rotatable, the texture base name of each part in
  /// [partTextureNames].
  const ObjectVariant(
    this.id, {
    this.footprint = _singleCellFootprint,
    this.partTextureNames = const [],
  });

  /// The stable identifier, serialized in saved puzzles.
  final String id;

  /// The local cell offsets of each part in the default orientation, with
  /// index 0 as the anchor cell.
  final List<CellOffset> footprint;

  /// The texture base name of each part, by part index, for multi-cell
  /// variants of non-rotatable object types.
  final List<String> partTextureNames;

  /// Whether this variant spans more than one cell.
  bool get isMultiCell => footprint.length > 1;

  @override
  bool operator ==(Object other) => other is ObjectVariant && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
