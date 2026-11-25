import '../../internal/condition/candidate_cells.dart';
import '../../internal/condition/describe_sentence.dart';
import '../../internal/condition/find_character_name.dart';
import '../../internal/condition/truth_of_cells.dart';
import '../../internal/decode_enum.dart';
import '../cardinal_direction.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

/// Strictly in a direction of another character ("nördlich von").
final class DirectionCondition extends Condition {
  /// Creates the condition.
  const DirectionCondition({
    required this.direction,
    required this.characterId,
    required super.isUnique,
  }) : super(isNegated: false);

  /// The key of this kind in saved puzzles.
  static const typeKey = 'direction';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory DirectionCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'direction': final String direction,
      'characterId': final int characterId,
      'isUnique': final bool isUnique,
    }) {
      return DirectionCondition(
        direction: decodeEnum(CardinalDirection.values, direction),
        characterId: characterId,
        isUnique: isUnique,
      );
    }
    throw const FormatException('Not a direction condition');
  }

  /// The direction from the referenced character.
  final CardinalDirection direction;

  /// The ID of the referenced character.
  final int characterId;

  @override
  String get type => typeKey;

  @override
  Set<int> get referencedCharacterIds => {characterId};

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) {
    if (owner.id == characterId) return Truth.no;
    return truthOfCells(
      candidateCells(options, characterId, cell),
      (referencedCell) => switch (direction) {
        CardinalDirection.north => cell.row < referencedCell.row,
        CardinalDirection.south => cell.row > referencedCell.row,
        CardinalDirection.west => cell.column < referencedCell.column,
        CardinalDirection.east => cell.column > referencedCell.column,
      },
    );
  }

  @override
  List<TextSegment> describe({required List<Character> characters}) =>
      describeSentence(
        isUnique: isUnique,
        isNegated: isNegated,
        predicate: [
          TextSegment.bold(direction.germanAdverb),
          const TextSegment.plain(' von '),
          TextSegment.bold(findCharacterName(characters, characterId)),
        ],
      );

  @override
  Map<String, Object?> toJson() => {
    'type': typeKey,
    'direction': direction.name,
    'characterId': characterId,
    'isUnique': isUnique,
  };

  @override
  bool operator ==(Object other) =>
      other is DirectionCondition &&
      other.direction == direction &&
      other.characterId == characterId &&
      other.isUnique == isUnique;

  @override
  int get hashCode =>
      Object.hash(DirectionCondition, direction, characterId, isUnique);
}
