import 'grammatical_gender.dart';
import 'room_texture.dart';

final class RoomDefinition {
  const RoomDefinition({
    required this.id,
    required this.name,
    required this.texture,
    this.gender = GrammaticalGender.feminine,
  });

  final int id;

  final String name;

  final RoomTexture texture;

  final GrammaticalGender gender;

  @override
  bool operator ==(Object other) =>
      other is RoomDefinition &&
      other.id == id &&
      other.name == name &&
      other.texture == texture &&
      other.gender == gender;

  @override
  int get hashCode => Object.hash(id, name, texture, gender);
}
