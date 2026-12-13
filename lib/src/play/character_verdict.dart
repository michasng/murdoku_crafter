import '../domain/index.dart';

final class CharacterVerdict {
  const CharacterVerdict({required this.character, required this.isCorrect});

  final Character character;

  final bool isCorrect;

  @override
  bool operator ==(Object other) =>
      other is CharacterVerdict &&
      other.character == character &&
      other.isCorrect == isCorrect;

  @override
  int get hashCode => Object.hash(character, isCorrect);
}
