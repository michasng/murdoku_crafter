import 'area_texture.dart';
import 'grammatical_gender.dart';

final class AreaDefinition {
  const AreaDefinition({
    required this.id,
    required this.name,
    required this.texture,
    this.gender = GrammaticalGender.feminine,
  });

  final int id;

  final String name;

  final AreaTexture texture;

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
