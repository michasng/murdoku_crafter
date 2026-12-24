import 'package:collection/collection.dart';

import '../cell_position.dart';
import '../condition/condition.dart';
import '../condition/truth.dart';
import '../condition/victim_condition.dart';
import '../grid_facts.dart';
import '../person.dart';
import '../person_options.dart';
import '../room.dart';

final class Clue {
  const Clue(this.conditions);

  static const none = Clue([]);

  static const victim = Clue([VictimCondition()]);

  final List<Condition> conditions;

  Set<int> get referencedPersonIds => {
    for (final condition in conditions) ...condition.referencedPersonIds,
  };

  Set<int> get referencedRoomIds => {
    for (final condition in conditions) ...condition.referencedRoomIds,
  };

  Clue withRoomsSynced(List<Room> currentRooms) => Clue([
    for (final condition in conditions) condition.withRoomsSynced(currentRooms),
  ]);

  Truth evaluate({
    required Person owner,
    required CellPosition cell,
    required GridFacts mapFacts,
    required PersonOptions options,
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
