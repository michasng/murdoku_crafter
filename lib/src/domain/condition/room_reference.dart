import '../../internal/decode_enum.dart';
import '../grammatical_gender.dart';
import '../room_definition.dart';

// Independent of the map, so a reference can be described without it.
final class RoomReference {
  const RoomReference({
    required this.id,
    required this.name,
    required this.gender,
  });

  RoomReference.of(RoomDefinition definition)
    : id = definition.id,
      name = definition.name,
      gender = definition.gender;

  factory RoomReference.fromJson(Object? json) {
    if (json case {
      'id': final int id,
      'name': final String name,
      'gender': final String gender,
    }) {
      return RoomReference(
        id: id,
        name: name,
        gender: decodeEnum(GrammaticalGender.values, gender),
      );
    }
    throw const FormatException('Not a room reference');
  }

  final int id;

  final String name;

  final GrammaticalGender gender;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'gender': gender.name,
  };

  @override
  bool operator ==(Object other) =>
      other is RoomReference &&
      other.id == id &&
      other.name == name &&
      other.gender == gender;

  @override
  int get hashCode => Object.hash(id, name, gender);
}
