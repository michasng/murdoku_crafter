import 'cell_offset.dart';

final class ObjectVariant {
  // Stable, since the ID is serialized in saved puzzles.
  const ObjectVariant(
    this.id, {
    this.footprint = const [CellOffset.zero],
    this.partTextureNames = const [],
  });

  final String id;

  final List<CellOffset> footprint;

  final List<String> partTextureNames;

  bool get isMultiCell => footprint.length > 1;

  @override
  bool operator ==(Object other) => other is ObjectVariant && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
