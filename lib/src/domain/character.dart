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
    this.clue,
  });

  /// The ID, unique within a puzzle.
  final int id;

  /// The first name; its first letter is the initial.
  final String name;

  /// The picture shown for this character.
  final Avatar avatar;

  /// Whether this character is the victim; the victim's clue is implicit.
  final bool isVictim;

  /// The clue about this character, if any.
  final Clue? clue;

  /// A copy with [name] or [clue] replaced.
  Character copyWith({String? name, Clue? Function()? clue}) => Character(
    id: id,
    name: name ?? this.name,
    avatar: avatar,
    isVictim: isVictim,
    clue: clue == null ? this.clue : clue(),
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
