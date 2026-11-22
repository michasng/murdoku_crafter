import '../cardinal_direction.dart';
import '../object_type.dart';

part 'alone_clue.dart';
part 'alone_with_clue.dart';
part 'beside_clue.dart';
part 'direction_clue.dart';
part 'in_column_clue.dart';
part 'in_row_clue.dart';
part 'on_clue.dart';

/// A statement about a character's position that must hold in the solution.
sealed class Clue {
  const Clue();

  /// Whether no other character may meet the same condition.
  bool get isOnlyPerson;
}
