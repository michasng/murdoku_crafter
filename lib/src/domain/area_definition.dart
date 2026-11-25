import 'area_texture.dart';
import 'grammatical_gender.dart';

/// A named texture that cells can be painted with; connected cells sharing
/// one area definition form an area.
final class AreaDefinition {
  /// Creates an area definition.
  const AreaDefinition({
    required this.id,
    required this.name,
    required this.texture,
    this.gender = GrammaticalGender.feminine,
  });

  /// The ID, unique within a puzzle.
  final int id;

  /// The name shown on the map, e.g. "Schlafzimmer".
  final String name;

  /// The texture that fills the cells.
  final AreaTexture texture;

  /// The grammatical gender of the name, used to pick articles in clues.
  final GrammaticalGender gender;

  @override
  bool operator ==(Object other) =>
      other is AreaDefinition &&
      other.id == id &&
      other.name == name &&
      other.texture == texture &&
      other.gender == gender;

  @override
  int get hashCode => Object.hash(id, name, texture, gender);
}
