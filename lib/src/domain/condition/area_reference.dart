import '../../internal/decode_enum.dart';
import '../area.dart';
import '../grammatical_gender.dart';

// Independent of the grid, so a reference can be described without it.
final class AreaReference {
  const AreaReference({
    required this.id,
    required this.name,
    required this.gender,
  });

  AreaReference.of(Area area)
    : id = area.id,
      name = area.label,
      gender = area.definition.gender;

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
      other is AreaReference &&
      other.id == id &&
      other.name == name &&
      other.gender == gender;

  @override
  int get hashCode => Object.hash(id, name, gender);
}
