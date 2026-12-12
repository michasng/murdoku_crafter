import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import '../room_definition.dart';
import 'text_segment.dart';
import 'truth.dart';

/// One independent statement in a clue about a person's position; kinds
/// extend it and register themselves for saving.
abstract class Condition {
  /// Creates a condition.
  const Condition({required this.isUnique, required this.isNegated});

  /// Whether no other person may meet the same condition.
  final bool isUnique;

  /// Whether the statement is turned around ("nicht …").
  final bool isNegated;

  /// The key identifying the kind of condition in saved puzzles.
  String get type;

  /// The IDs of the characters this condition names.
  Set<int> get referencedCharacterIds => const {};

  /// The IDs of the room definitions this condition names.
  Set<int> get referencedRoomIds => const {};

  /// This condition naming [room] by its current name and gender, if it names
  /// it at all.
  Condition withRoomRenamed(RoomDefinition room) => this;

  /// Whether [owner] standing on [cell] meets this condition, given what is
  /// known about the map and every character's remaining [options]; changes
  /// nothing.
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

  /// Like [evaluate], ignoring [isNegated].
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  });

  /// The sentence about [owner] as segments, e.g. "Er war **neben** einer
  /// **Blume**", naming referenced characters from [characters]; without
  /// the final period.
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
  });

  /// The condition as JSON, including its [type].
  Map<String, Object?> toJson();
}
