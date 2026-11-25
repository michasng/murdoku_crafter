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
import 'person_reference.dart';
import 'text_segment.dart';
import 'truth.dart';

/// Strictly in a direction of another character or a suspect ("nördlich
/// von").
final class DirectionCondition extends Condition {
  /// Creates the condition.
  const DirectionCondition({
    required this.direction,
    required this.person,
    required super.isUnique,
  }) : super(isNegated: false);

  /// The key of this kind in saved puzzles.
  static const typeKey = 'direction';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory DirectionCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'direction': final String direction,
      'person': final Object? person,
      'isUnique': final bool isUnique,
    }) {
      return DirectionCondition(
        direction: decodeEnum(CardinalDirection.values, direction),
        person: PersonReference.fromJson(person),
        isUnique: isUnique,
      );
    }
    throw const FormatException('Not a direction condition');
  }

  /// The direction from the referenced character.
  final CardinalDirection direction;

  /// The person the direction is taken from.
  final PersonReference person;

  @override
  String get type => typeKey;

  @override
  Set<int> get referencedCharacterIds => switch (person) {
    NamedPerson(:final characterId) => {characterId},
    AnySuspect() => const {},
  };

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) {
    final referencedIds = switch (person) {
      NamedPerson(:final characterId) => [characterId],
      AnySuspect() => [
        for (final character in mapFacts.puzzle.characters)
          if (!character.isVictim) character.id,
      ],
    };
    return Truth.all([
      for (final referencedId in referencedIds)
        if (referencedId != owner.id)
          _evaluateAgainst(referencedId, cell, options).negated,
    ]).negated;
  }

  Truth _evaluateAgainst(
    int referencedId,
    CellPosition cell,
    CharacterOptions options,
  ) => truthOfCells(
    candidateCells(options, referencedId, cell),
    (referencedCell) => switch (direction) {
      CardinalDirection.north => cell.row < referencedCell.row,
      CardinalDirection.south => cell.row > referencedCell.row,
      CardinalDirection.west => cell.column < referencedCell.column,
      CardinalDirection.east => cell.column > referencedCell.column,
    },
  );

  @override
  List<TextSegment> describe({required List<Character> characters}) =>
      describeSentence(
        isUnique: isUnique,
        isNegated: isNegated,
        predicate: [
          TextSegment.bold(direction.germanAdverb),
          const TextSegment.plain(' von '),
          ...switch (person) {
            NamedPerson(:final characterId) => [
              TextSegment.bold(findCharacterName(characters, characterId)),
            ],
            AnySuspect() => const [
              TextSegment.plain('einem '),
              TextSegment.bold('Verdächtigen'),
            ],
          },
        ],
      );

  @override
  Map<String, Object?> toJson() => {
    'type': typeKey,
    'direction': direction.name,
    'person': person.json,
    'isUnique': isUnique,
  };

  @override
  bool operator ==(Object other) =>
      other is DirectionCondition &&
      other.direction == direction &&
      other.person == person &&
      other.isUnique == isUnique;

  @override
  int get hashCode =>
      Object.hash(DirectionCondition, direction, person, isUnique);
}
