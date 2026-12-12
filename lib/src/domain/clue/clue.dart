import 'package:collection/collection.dart';

import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../condition/condition.dart';
import '../condition/truth.dart';
import '../condition/victim_condition.dart';
import '../map_facts.dart';
import '../room_definition.dart';

/// Everything known about a person's position: conditions that must all hold.
final class Clue {
  /// Creates a clue of [conditions].
  const Clue(this.conditions);

  /// The clue of a person without any hint.
  static const none = Clue([]);

  /// The fixed clue of the victim.
  static const victim = Clue([VictimCondition()]);

  /// The conditions, all of which must hold.
  final List<Condition> conditions;

  /// The IDs of the characters the conditions name.
  Set<int> get referencedCharacterIds => {
    for (final condition in conditions) ...condition.referencedCharacterIds,
  };

  /// The IDs of the room definitions the conditions name.
  Set<int> get referencedRoomIds => {
    for (final condition in conditions) ...condition.referencedRoomIds,
  };

  /// This clue with every condition naming [room] by its current name and
  /// gender.
  Clue withRoomRenamed(RoomDefinition room) => Clue([
    for (final condition in conditions) condition.withRoomRenamed(room),
  ]);

  /// Whether [owner] standing on [cell] meets every condition, given what is
  /// known about the map and every character's remaining [options].
  Truth evaluate({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.all([
    for (final condition in conditions)
      condition.evaluate(
        owner: owner,
        cell: cell,
        mapFacts: mapFacts,
        options: options,
      ),
  ]);

  @override
  bool operator ==(Object other) =>
      other is Clue &&
      const ListEquality<Condition>().equals(other.conditions, conditions);

  @override
  int get hashCode => const ListEquality<Condition>().hash(conditions);
}
