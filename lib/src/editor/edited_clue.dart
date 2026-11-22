import '../domain/index.dart';

/// The outcome of the clue dialog: the new clue, or `null` when cleared.
final class EditedClue {
  /// Creates the outcome with the new [clue].
  const EditedClue(this.clue);

  /// The new clue, or `null` when the clue was cleared.
  final Clue? clue;
}
