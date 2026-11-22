import 'area_texture.dart';

/// A named texture that cells can be painted with; connected cells sharing
/// one area definition form an area.
final class AreaDefinition {
  /// Creates an area definition.
  const AreaDefinition({
    required this.id,
    required this.name,
    required this.texture,
  });

  /// The ID, unique within a puzzle.
  final int id;

  /// The name shown on the map, e.g. "Schlafzimmer".
  final String name;

  /// The texture that fills the cells.
  final AreaTexture texture;

  @override
  bool operator ==(Object other) =>
      other is AreaDefinition &&
      other.id == id &&
      other.name == name &&
      other.texture == texture;

  @override
  int get hashCode => Object.hash(id, name, texture);
}
