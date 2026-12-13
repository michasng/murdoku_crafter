import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import '../room_definition.dart';
import 'text_segment.dart';
import 'truth.dart';

abstract class Condition {
  const Condition({required this.isUnique, required this.isNegated});

  final bool isUnique;

  final bool isNegated;

  String get type;

  Set<int> get referencedCharacterIds => const {};

  Set<int> get referencedRoomIds => const {};

  Condition withRoomRenamed(RoomDefinition room) => this;

  Truth evaluate({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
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
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  });

  // The caller adds the final period.
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
  });

  Map<String, Object?> toJson();
}
