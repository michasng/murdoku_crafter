import '../area.dart';
import '../cell_position.dart';
import '../grid_facts.dart';
import '../person.dart';
import '../person_options.dart';
import 'text_segment.dart';
import 'truth.dart';

abstract class Condition {
  const Condition({required this.isUnique, required this.isNegated});

  final bool isUnique;

  final bool isNegated;

  String get type;

  Set<int> get referencedPersonIds => const {};

  Set<int> get referencedAreaIds => const {};

  Condition withAreasSynced(List<Area> currentAreas) => this;

  Truth evaluate({
    required Person owner,
    required CellPosition cell,
    required GridFacts gridFacts,
    required PersonOptions options,
  }) {
    final truth = evaluateAffirmative(
      owner: owner,
      cell: cell,
      gridFacts: gridFacts,
      options: options,
    );
    return isNegated ? truth.negated : truth;
  }

  Truth evaluateAffirmative({
    required Person owner,
    required CellPosition cell,
    required GridFacts gridFacts,
    required PersonOptions options,
  });

  // The caller adds the final period.
  List<TextSegment> describe({
    required Person owner,
    required List<Person> persons,
  });

  Map<String, Object?> toJson();
}
