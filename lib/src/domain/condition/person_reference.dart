/// Who a condition refers to: a named person or "a suspect".
sealed class PersonReference {
  const PersonReference();

  /// The reference stored as [json]: a character ID or [suspectJson];
  /// throws a [FormatException] otherwise.
  factory PersonReference.fromJson(Object? json) => switch (json) {
    final int characterId => NamedPerson(characterId),
    suspectJson => const AnySuspect(),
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
