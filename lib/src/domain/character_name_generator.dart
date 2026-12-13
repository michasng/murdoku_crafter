import 'dart:math';

import 'gender.dart';
import 'name_source.dart';

typedef PersonIdentity = ({Gender gender, String name});

final class CharacterNameGenerator {
  const CharacterNameGenerator({
    required this.random,
    required this.nameSource,
  });

  final Random random;

  final NameSource nameSource;

  PersonIdentity pickPerson(String initial) {
    final gender = Gender.values[random.nextInt(Gender.values.length)];
    return (gender: gender, name: _pickName(initial, gender));
  }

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
