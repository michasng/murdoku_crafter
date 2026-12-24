import '../../domain/index.dart';

final class ConditionFormContext {
  const ConditionFormContext({
    required this.person,
    required this.persons,
    required this.columnCount,
    required this.rowCount,
    required this.rooms,
  });

  final Person person;

  final List<Person> persons;

  final int columnCount;

  final int rowCount;

  final List<Room> rooms;

  List<Person> get otherPersons => [
    for (final candidate in persons)
      if (candidate.id != person.id) candidate,
  ];

  List<PersonReference> get personOptions => [
    const AnySuspect(),
    for (final gender in Gender.values) AnyPersonOfGender(gender),
    for (final other in otherPersons) NamedPerson(other.id),
  ];
}
