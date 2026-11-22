part of 'clue.dart';

/// On an occupiable object of [objectType] ("Auf").
final class OnClue extends Clue {
  /// Creates an on clue; throws an [ArgumentError] if [objectType] is not
  /// occupiable.
  OnClue({required this.objectType, required this.isOnlyPerson}) {
    if (!objectType.isOccupiable) {
      throw ArgumentError.value(
        objectType,
        'objectType',
        'A character can only be on an occupiable object',
      );
    }
  }

  /// The kind of occupiable object the character is on.
  final ObjectType objectType;

  @override
  final bool isOnlyPerson;

  @override
  bool operator ==(Object other) =>
      other is OnClue &&
      other.objectType == objectType &&
      other.isOnlyPerson == isOnlyPerson;

  @override
  int get hashCode => Object.hash(OnClue, objectType, isOnlyPerson);
}
