import '../../internal/condition/find_character_name.dart';
import '../../internal/decode_enum.dart';
import '../character.dart';
import '../gender.dart';
import 'text_segment.dart';

sealed class PersonReference {
  const PersonReference();

  factory PersonReference.fromJson(Object? json) => switch (json) {
    final int characterId => NamedPerson(characterId),
    suspectJson => const AnySuspect(),
    final String genderName => AnyPersonOfGender(
      decodeEnum(Gender.values, genderName),
    ),
    _ => throw const FormatException('Not a person reference'),
  };

  static const suspectJson = 'suspect';

  Object get json;

  // The owner is excluded by the condition, not by the reference.
  bool matches(Character character);

  List<TextSegment> describeDative(List<Character> characters);
}

final class NamedPerson extends PersonReference {
  const NamedPerson(this.characterId);

  final int characterId;

  @override
  Object get json => characterId;

  @override
  bool matches(Character character) => character.id == characterId;

  @override
  List<TextSegment> describeDative(List<Character> characters) => [
    TextSegment.bold(findCharacterName(characters, characterId)),
  ];

  @override
  bool operator ==(Object other) =>
      other is NamedPerson && other.characterId == characterId;

  @override
  int get hashCode => Object.hash(NamedPerson, characterId);
}

final class AnySuspect extends PersonReference {
  const AnySuspect();

  @override
  Object get json => PersonReference.suspectJson;

  @override
  bool matches(Character character) => !character.isVictim;

  @override
  List<TextSegment> describeDative(List<Character> characters) => const [
    TextSegment.plain('einem '),
    TextSegment.bold('Verdächtigen'),
  ];

  @override
  bool operator ==(Object other) => other is AnySuspect;

  @override
  int get hashCode => (AnySuspect).hashCode;
}

final class AnyPersonOfGender extends PersonReference {
  const AnyPersonOfGender(this.gender);

  final Gender gender;

  @override
  Object get json => gender.name;

  @override
  bool matches(Character character) => character.gender == gender;

  @override
  List<TextSegment> describeDative(List<Character> characters) => [
    TextSegment.plain('${gender.grammaticalGender.indefiniteDativeArticle} '),
    TextSegment.bold(gender.germanNoun),
  ];

  @override
  bool operator ==(Object other) =>
      other is AnyPersonOfGender && other.gender == gender;

  @override
  int get hashCode => Object.hash(AnyPersonOfGender, gender);
}
