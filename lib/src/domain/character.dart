import 'clue/index.dart';
import 'gender.dart';
import 'skin.dart';

final class Character {
  const Character({
    required this.id,
    required this.name,
    required this.gender,
    required this.skin,
    required this.isVictim,
    Clue clue = Clue.none,
  }) : clue = isVictim ? Clue.victim : clue;

  final int id;

  final String name;

  final Gender gender;

  final Skin skin;

  final bool isVictim;

  final Clue clue;

  Character copyWith({String? name, Gender? gender, Skin? skin, Clue? clue}) =>
      Character(
        id: id,
        name: name ?? this.name,
        gender: gender ?? this.gender,
        skin: skin ?? this.skin,
        isVictim: isVictim,
        clue: clue ?? this.clue,
      );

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
