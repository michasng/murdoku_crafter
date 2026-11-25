import 'avatar.dart';
import 'clue/index.dart';

/// A person who must be placed on the map.
final class Character {
  /// Creates a character.
  const Character({
    required this.id,
    required this.name,
    required this.avatar,
    required this.isVictim,
    Clue clue = Clue.none,
  }) : clue = isVictim ? Clue.victim : clue;

  /// The ID, unique within a puzzle.
  final int id;

  /// The first name; its first letter is the initial.
  final String name;

  /// The picture shown for this character.
  final Avatar avatar;

  /// Whether this character is the victim, whose clue is fixed.
  final bool isVictim;

  /// The clue about this character; fixed for the victim.
  final Clue clue;

  /// A copy with [name] or [clue] replaced.
  Character copyWith({String? name, Clue? clue}) => Character(
    id: id,
    name: name ?? this.name,
    avatar: avatar,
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
      other.avatar == avatar &&
      other.isVictim == isVictim &&
      other.clue == clue;

  @override
  int get hashCode => Object.hash(id, name, avatar, isVictim, clue);
}
