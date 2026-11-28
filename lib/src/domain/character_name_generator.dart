import 'dart:math';

import 'gender.dart';
import 'name_source.dart';

/// The gender and first name of a person, as picked for a person of a
/// puzzle.
typedef PersonIdentity = ({Gender gender, String name});

/// Picks a random gender and German first name for persons.
final class CharacterNameGenerator {
  /// Creates a generator that draws from [random] and [nameSource].
  const CharacterNameGenerator({
    required this.random,
    required this.nameSource,
  });

  /// The source of randomness.
  final Random random;

  /// The names to pick from, by initial and gender.
  final NameSource nameSource;

  /// A random identity for a new person with [initial]: one of the two
  /// genders and one of its names starting with [initial].
  PersonIdentity pickPerson(String initial) {
    final gender = Gender.values[random.nextInt(Gender.values.length)];
    return (gender: gender, name: _pickName(initial, gender));
  }

  /// The identity for re-rolling the person with [name] and [gender]: the
  /// other gender and one of its names with [name]'s initial, or the given
  /// identity if the source has no such names.
  PersonIdentity pickOtherPerson(String name, Gender gender) {
    final flipped = gender.flipped;
    final names = nameSource.namesFor(_initialOf(name), flipped);
    if (names.isEmpty) return (gender: gender, name: name);
    return (gender: flipped, name: _pickFrom(names));
  }

  String _pickName(String initial, Gender gender) {
    final names = nameSource.namesFor(initial, gender);
    if (names.isEmpty) {
      throw ArgumentError.value(
        initial,
        'initial',
        'No names for this initial',
      );
    }
    return _pickFrom(names);
  }

  String _pickFrom(List<String> names) => names[random.nextInt(names.length)];

  String _initialOf(String name) => name.isEmpty ? '' : name.substring(0, 1);
}
