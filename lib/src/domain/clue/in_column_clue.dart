part of 'clue.dart';

/// In a given column ("Spalte").
final class InColumnClue extends Clue {
  /// Creates an in-column clue for the zero-based [column].
  const InColumnClue({required this.column});

  /// The zero-based column index.
  final int column;

  @override
  bool get isOnlyPerson => true;

  @override
  bool operator ==(Object other) =>
      other is InColumnClue && other.column == column;

  @override
  int get hashCode => Object.hash(InColumnClue, column);
}
