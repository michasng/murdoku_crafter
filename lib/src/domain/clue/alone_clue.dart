part of 'clue.dart';

/// The only character in their area ("Allein").
final class AloneClue extends Clue {
  /// Creates an alone clue.
  const AloneClue();

  @override
  bool get isOnlyPerson => true;

  @override
  bool operator ==(Object other) => other is AloneClue;

  @override
  int get hashCode => (AloneClue).hashCode;
}
