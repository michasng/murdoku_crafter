import '../../internal/decode_enum.dart';
import '../grammatical_gender.dart';
import '../room_definition.dart';

/// A room definition as named in a condition: what the clue text needs to
/// name it, independent of the map.
final class RoomReference {
  /// Creates a reference to the room definition with [id].
  const RoomReference({
    required this.id,
    required this.name,
    required this.gender,
  });

  /// Creates a reference to [definition].
  RoomReference.of(RoomDefinition definition)
    : id = definition.id,
      name = definition.name,
      gender = definition.gender;

  /// Creates the reference from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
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

  /// The ID of the room definition.
  final int id;

  /// The name of the room definition.
  final String name;

  /// The grammatical gender of [name].
  final GrammaticalGender gender;

  /// The reference as JSON.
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
