part of 'clue.dart';

/// Beside an object of [objectType] in the same area ("Neben").
final class BesideClue extends Clue {
  /// Creates a beside clue.
  const BesideClue({required this.objectType, required this.isOnlyPerson});

  /// The kind of object the character is beside.
  final ObjectType objectType;

  @override
  final bool isOnlyPerson;

  @override
  bool operator ==(Object other) =>
      other is BesideClue &&
      other.objectType == objectType &&
      other.isOnlyPerson == isOnlyPerson;

  @override
  int get hashCode => Object.hash(BesideClue, objectType, isOnlyPerson);
}
