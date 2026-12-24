import 'package:collection/collection.dart';

import '../area.dart';
import '../cell_position.dart';
import '../condition/condition.dart';
import '../condition/truth.dart';
import '../condition/victim_condition.dart';
import '../grid_facts.dart';
import '../person.dart';
import '../person_options.dart';

final class Clue {
  const Clue(this.conditions);

  static const none = Clue([]);

  static const victim = Clue([VictimCondition()]);

  final List<Condition> conditions;

  Set<int> get referencedPersonIds => {
    for (final condition in conditions) ...condition.referencedPersonIds,
  };

  Set<int> get referencedAreaIds => {
    for (final condition in conditions) ...condition.referencedAreaIds,
  };

  Clue withAreasSynced(List<Area> currentAreas) => Clue([
    for (final condition in conditions) condition.withAreasSynced(currentAreas),
  ]);

  Truth evaluate({
    required Person owner,
    required CellPosition cell,
    required GridFacts gridFacts,
    required PersonOptions options,
  }) => Truth.all([
    for (final condition in conditions)
      condition.evaluate(
        owner: owner,
        cell: cell,
        gridFacts: gridFacts,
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
