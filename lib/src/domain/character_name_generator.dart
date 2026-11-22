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
    final names = _namesStartingWith(initial);
    return names[random.nextInt(names.length)];
  }

  /// A random first name other than [name] with the same initial.
  String pickOtherName(String name) {
    final otherNames = [
      for (final candidate in _namesStartingWith(name.substring(0, 1)))
        if (candidate != name) candidate,
    ];
    return otherNames[random.nextInt(otherNames.length)];
  }

  List<String> _namesStartingWith(String initial) {
    final names = germanFirstNamesByInitial[initial];
    if (names == null) {
      throw ArgumentError.value(
        initial,
        'initial',
        'No names for this initial',
      );
    }
    return names;
  }
}
