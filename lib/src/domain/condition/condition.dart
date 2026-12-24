import '../cell_position.dart';
import '../grid_facts.dart';
import '../person.dart';
import '../person_options.dart';
import '../room.dart';
import 'text_segment.dart';
import 'truth.dart';

abstract class Condition {
  const Condition({required this.isUnique, required this.isNegated});

  final bool isUnique;

  final bool isNegated;

  String get type;

  Set<int> get referencedPersonIds => const {};

  Set<int> get referencedRoomIds => const {};

  Condition withRoomsSynced(List<Room> currentRooms) => this;

  Truth evaluate({
    required Person owner,
    required CellPosition cell,
    required GridFacts mapFacts,
    required PersonOptions options,
  }) {
    final truth = evaluateAffirmative(
      owner: owner,
      cell: cell,
      mapFacts: mapFacts,
      options: options,
    );
    return isNegated ? truth.negated : truth;
  }

  Truth evaluateAffirmative({
    required Person owner,
    required CellPosition cell,
    required GridFacts mapFacts,
    required PersonOptions options,
  });

  // The caller adds the final period.
  List<TextSegment> describe({
    required Person owner,
    required List<Person> persons,
  });

  Map<String, Object?> toJson();
}
