import 'package:collection/collection.dart';

import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../condition/condition.dart';
import '../condition/truth.dart';
import '../condition/victim_condition.dart';
import '../map_facts.dart';
import '../room_definition.dart';

final class Clue {
  const Clue(this.conditions);

  static const none = Clue([]);

  static const victim = Clue([VictimCondition()]);

  final List<Condition> conditions;

  Set<int> get referencedCharacterIds => {
    for (final condition in conditions) ...condition.referencedCharacterIds,
  };

  Set<int> get referencedRoomIds => {
    for (final condition in conditions) ...condition.referencedRoomIds,
  };

  Clue withRoomRenamed(RoomDefinition room) => Clue([
    for (final condition in conditions) condition.withRoomRenamed(room),
  ]);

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
