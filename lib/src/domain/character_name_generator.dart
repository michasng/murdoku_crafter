import 'dart:math';

import '../internal/german_first_names_by_initial.dart';

/// Picks random German first names for characters.
final class CharacterNameGenerator {
  /// Creates a generator that draws from [random].
  const CharacterNameGenerator(this.random);

  /// The source of randomness.
  final Random random;

  /// A random first name starting with [initial] (A to K, or O for the
  /// victim).
  String pickName(String initial) {
    final names = germanFirstNamesByInitial[initial];
    if (names == null) {
      throw ArgumentError.value(
        initial,
        'initial',
        'No names for this initial',
      );
    }
    return names[random.nextInt(names.length)];
  }
}
