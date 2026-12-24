import '../../internal/condition/find_person_name.dart';
import '../../internal/decode_enum.dart';
import '../gender.dart';
import '../person.dart';
import 'text_segment.dart';

sealed class PersonReference {
  const PersonReference();

  factory PersonReference.fromJson(Object? json) => switch (json) {
    final int personId => NamedPerson(personId),
    suspectJson => const AnySuspect(),
    final String genderName => AnyPersonOfGender(
      decodeEnum(Gender.values, genderName),
    ),
    _ => throw const FormatException('Not a person reference'),
  };

  static const suspectJson = 'suspect';

  Object get json;

  // The owner is excluded by the condition, not by the reference.
  bool matches(Person person);

  List<TextSegment> describeDative(List<Person> persons);
}

final class NamedPerson extends PersonReference {
  const NamedPerson(this.personId);

  final int personId;

  @override
  Object get json => personId;

  @override
  bool matches(Person person) => person.id == personId;

  @override
  List<TextSegment> describeDative(List<Person> persons) => [
    TextSegment.bold(findPersonName(persons, personId)),
  ];

  @override
  bool operator ==(Object other) =>
      other is NamedPerson && other.personId == personId;

  @override
  int get hashCode => Object.hash(NamedPerson, personId);
}

final class AnySuspect extends PersonReference {
  const AnySuspect();

  @override
  Object get json => PersonReference.suspectJson;

  @override
  bool matches(Person person) => !person.isVictim;

  @override
  List<TextSegment> describeDative(List<Person> persons) => const [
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
  bool matches(Person person) => person.gender == gender;

  @override
  List<TextSegment> describeDative(List<Person> persons) => [
    TextSegment.plain('${gender.grammaticalGender.indefiniteDativeArticle} '),
    TextSegment.bold(gender.germanNoun),
  ];

  @override
  bool operator ==(Object other) =>
      other is AnyPersonOfGender && other.gender == gender;

  @override
  int get hashCode => Object.hash(AnyPersonOfGender, gender);
}
