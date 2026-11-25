import '../domain/index.dart';

/// The outcome of the clue dialog: the new clue.
final class EditedClue {
  /// Creates the outcome with the new [clue].
  const EditedClue(this.clue);

  /// The new clue; without conditions when it was cleared.
  final Clue clue;
}
