import '../../internal/decode_enum.dart';
import '../area_definition.dart';
import '../grammatical_gender.dart';

/// An area definition as named in a condition: what the clue text needs to
/// name it, independent of the map.
final class AreaReference {
  /// Creates a reference to the area definition with [id].
  const AreaReference({
    required this.id,
    required this.name,
    required this.gender,
  });

  /// Creates a reference to [definition].
  AreaReference.of(AreaDefinition definition)
    : id = definition.id,
      name = definition.name,
      gender = definition.gender;

  /// Creates the reference from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory AreaReference.fromJson(Object? json) {
    if (json case {
      'id': final int id,
      'name': final String name,
      'gender': final String gender,
    }) {
      return AreaReference(
        id: id,
        name: name,
        gender: decodeEnum(GrammaticalGender.values, gender),
      );
    }
    throw const FormatException('Not an area reference');
  }

  /// The ID of the area definition.
  final int id;

  /// The name of the area definition.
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
      other is AreaReference &&
      other.id == id &&
      other.name == name &&
      other.gender == gender;

  @override
  int get hashCode => Object.hash(id, name, gender);
}
