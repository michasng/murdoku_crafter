import '../../domain/index.dart';

/// Read-only map and cast context available to a condition strategy.
final class ConditionFormContext {
  /// Creates the context for [character].
  const ConditionFormContext({
    required this.character,
    required this.characters,
    required this.columnCount,
    required this.rowCount,
    required this.areaDefinitions,
  });

  /// The character whose clue is edited.
  final Character character;

  /// The whole cast, including the victim.
  final List<Character> characters;

  /// The number of columns of the map.
  final int columnCount;

  /// The number of rows of the map.
  final int rowCount;

  /// The area definitions of the map.
  final List<AreaDefinition> areaDefinitions;

  /// Characters other than [character].
  List<Character> get otherCharacters => [
    for (final candidate in characters)
      if (candidate.id != character.id) candidate,
  ];

  /// Person references offered in selectors: "Verdächtiger", one
  /// reference per gender, and every other character.
  List<PersonReference> get personOptions => [
    const AnySuspect(),
    for (final gender in Gender.values) AnyPersonOfGender(gender),
    for (final other in otherCharacters) NamedPerson(other.id),
  ];
}
