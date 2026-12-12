import 'clue/index.dart';
import 'gender.dart';
import 'skin.dart';

/// A person who must be placed on the map.
final class Character {
  /// Creates a character.
  const Character({
    required this.id,
    required this.name,
    required this.gender,
    required this.skin,
    required this.isVictim,
    Clue clue = Clue.none,
  }) : clue = isVictim ? Clue.victim : clue;

  /// The ID, unique within a puzzle.
  final int id;

  /// The first name; its first letter is the initial.
  final String name;

  /// Whether the person is a man or a woman.
  final Gender gender;

  /// The skin worn by this character.
  final Skin skin;

  /// Whether this character is the victim, whose clue is fixed.
  final bool isVictim;

  /// The clue about this character; fixed for the victim.
  final Clue clue;

  /// A copy with [name], [gender], [skin] or [clue] replaced.
  Character copyWith({String? name, Gender? gender, Skin? skin, Clue? clue}) =>
      Character(
        id: id,
        name: name ?? this.name,
        gender: gender ?? this.gender,
        skin: skin ?? this.skin,
        isVictim: isVictim,
        clue: clue ?? this.clue,
      );

  /// The first letter of [name], or an empty string if [name] is empty.
  String get initial => name.isEmpty ? '' : name.substring(0, 1);

  @override
  bool operator ==(Object other) =>
      other is Character &&
      other.id == id &&
      other.name == name &&
      other.gender == gender &&
      other.skin == skin &&
      other.isVictim == isVictim &&
      other.clue == clue;

  @override
  int get hashCode => Object.hash(id, name, gender, skin, isVictim, clue);
}
