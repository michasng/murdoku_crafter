part of 'clue.dart';

/// In a given row ("Zeile").
final class InRowClue extends Clue {
  /// Creates an in-row clue for the zero-based [row].
  const InRowClue({required this.row});

  /// The zero-based row index.
  final int row;

  @override
  bool get isOnlyPerson => true;

  @override
  bool operator ==(Object other) => other is InRowClue && other.row == row;

  @override
  int get hashCode => Object.hash(InRowClue, row);
}
