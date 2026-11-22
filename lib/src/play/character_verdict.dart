import '../domain/index.dart';

/// Whether a submitted character stands on its cell in the solution.
final class CharacterVerdict {
  /// Creates the verdict on [character].
  const CharacterVerdict({required this.character, required this.isCorrect});

  /// The judged character.
  final Character character;

  /// Whether [character] is placed as in the solution.
  final bool isCorrect;

  @override
  bool operator ==(Object other) =>
      other is CharacterVerdict &&
      other.character == character &&
      other.isCorrect == isCorrect;

  @override
  int get hashCode => Object.hash(character, isCorrect);
}
