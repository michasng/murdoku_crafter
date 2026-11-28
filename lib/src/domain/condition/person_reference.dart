import '../../internal/decode_enum.dart';
import '../gender.dart';

/// Who a condition refers to: a named person, "a suspect" or a person of a
/// gender.
sealed class PersonReference {
  const PersonReference();

  /// The reference stored as [json]: a character ID, [suspectJson] or the
  /// name of a [Gender]; throws a [FormatException] otherwise.
  factory PersonReference.fromJson(Object? json) => switch (json) {
    final int characterId => NamedPerson(characterId),
    suspectJson => const AnySuspect(),
    final String genderName => AnyPersonOfGender(
      decodeEnum(Gender.values, genderName),
    ),
    _ => throw const FormatException('Not a person reference'),
  };

  /// The JSON value that stands for [AnySuspect].
  static const suspectJson = 'suspect';

  /// This reference as JSON.
  Object get json;
}

/// The person with a given ID.
final class NamedPerson extends PersonReference {
  /// Creates a reference to the character with [characterId].
  const NamedPerson(this.characterId);

  /// The ID of the referenced character.
  final int characterId;

  @override
  Object get json => characterId;

  @override
  bool operator ==(Object other) =>
      other is NamedPerson && other.characterId == characterId;

  @override
  int get hashCode => Object.hash(NamedPerson, characterId);
}

/// Any suspect other than the person the condition is about.
final class AnySuspect extends PersonReference {
  /// Creates the reference.
  const AnySuspect();

  @override
  Object get json => PersonReference.suspectJson;

  @override
  bool operator ==(Object other) => other is AnySuspect;

  @override
  int get hashCode => (AnySuspect).hashCode;
}

/// Any other person of [gender], the victim included.
final class AnyPersonOfGender extends PersonReference {
  /// Creates the reference.
  const AnyPersonOfGender(this.gender);

  /// The gender of the persons the condition refers to.
  final Gender gender;

  @override
  Object get json => gender.name;

  @override
  bool operator ==(Object other) =>
      other is AnyPersonOfGender && other.gender == gender;

  @override
  int get hashCode => Object.hash(AnyPersonOfGender, gender);
}
