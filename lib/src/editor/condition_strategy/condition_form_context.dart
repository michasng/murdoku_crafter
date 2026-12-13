import '../../domain/index.dart';

final class ConditionFormContext {
  const ConditionFormContext({
    required this.character,
    required this.characters,
    required this.columnCount,
    required this.rowCount,
    required this.roomDefinitions,
  });

  final Character character;

  final List<Character> characters;

  final int columnCount;

  final int rowCount;

  final List<RoomDefinition> roomDefinitions;

  List<Character> get otherCharacters => [
    for (final candidate in characters)
      if (candidate.id != character.id) candidate,
  ];

  List<PersonReference> get personOptions => [
    const AnySuspect(),
    for (final gender in Gender.values) AnyPersonOfGender(gender),
    for (final other in otherCharacters) NamedPerson(other.id),
  ];
}
