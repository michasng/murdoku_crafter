import 'package:collection/collection.dart';

import '../../internal/condition/candidate_cells.dart';
import '../../internal/condition/describe_directions.dart';
import '../../internal/condition/describe_sentence.dart';
import '../../internal/condition/truth_of_cells.dart';
import '../../internal/decode_enum.dart';
import '../cardinal_direction.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import '../object_instance_positions.dart';
import '../object_type.dart';
import 'condition.dart';
import 'person_reference.dart';
import 'text_segment.dart';
import 'truth.dart';

const _cellCenterOffset = 0.5;

/// Strictly in a direction, or one north/south direction combined with one
/// east/west direction, of another character, a suspect or an object type
/// ("nordöstlich von"); the objects hold if any of them is in that direction.
final class DirectionCondition extends Condition {
  /// Creates the condition for either [person] or [objectType]; the
  /// [directions] are one, or one vertical and one horizontal.
  const DirectionCondition({
    required this.directions,
    this.person,
    this.objectType,
    required super.isUnique,
  }) : super(isNegated: false);

  /// The key of this kind in saved puzzles.
  static const typeKey = 'direction';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory DirectionCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'directions': final List<Object?> directionNames,
      'isUnique': final bool isUnique,
    }) {
      final directions = {
        for (final name in directionNames)
          decodeEnum(CardinalDirection.values, '$name'),
      };
      final personJson = json['person'];
      final objectTypeName = json['objectType'];
      final isValidReference = (personJson != null) != (objectTypeName != null);
      if (isValidReference && _areValid(directions)) {
        return DirectionCondition(
          directions: directions,
          person: personJson == null
              ? null
              : PersonReference.fromJson(personJson),
          objectType: objectTypeName == null
              ? null
              : decodeEnum(ObjectType.values, '$objectTypeName'),
          isUnique: isUnique,
        );
      }
    }
    throw const FormatException('Not a direction condition');
  }

  static bool _areValid(Set<CardinalDirection> directions) =>
      directions.length == 1 ||
      (directions.length == 2 &&
          directions.where((direction) => direction.isVertical).length == 1);

  /// The directions from the reference, all of which must hold.
  final Set<CardinalDirection> directions;

  /// The person the direction is taken from; `null` if [objectType] is
  /// referenced.
  final PersonReference? person;

  /// The referenced object type; `null` if [person] is referenced.
  final ObjectType? objectType;

  @override
  String get type => typeKey;

  @override
  Set<int> get referencedCharacterIds => switch (person) {
    NamedPerson(:final characterId) => {characterId},
    AnySuspect() || AnyPersonOfGender() || null => const {},
  };

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) {
    bool holdsFrom(CellPosition referencedCell) => directions.every(
      (direction) => switch (direction) {
        CardinalDirection.north => cell.row < referencedCell.row,
        CardinalDirection.south => cell.row > referencedCell.row,
        CardinalDirection.west => cell.column < referencedCell.column,
        CardinalDirection.east => cell.column > referencedCell.column,
      },
    );
    final referencedObjectType = objectType;
    if (referencedObjectType != null) {
      if (referencedObjectType.isBorderObject) {
        final cellCenterColumn = cell.column + _cellCenterOffset;
        final cellCenterRow = cell.row + _cellCenterOffset;
        return Truth.of(
          mapFacts.borderEdgesOfObject(referencedObjectType).any((edge) {
            final midpoint = edge.midpoint;
            return directions.every(
              (direction) => switch (direction) {
                CardinalDirection.north => cellCenterRow < midpoint.row,
                CardinalDirection.south => cellCenterRow > midpoint.row,
                CardinalDirection.west => cellCenterColumn < midpoint.column,
                CardinalDirection.east => cellCenterColumn > midpoint.column,
              },
            );
          }),
        );
      }
      final sameInstance = objectInstancePositions(mapFacts.puzzle, cell);
      return Truth.of(
        mapFacts
            .positionsOfObject(referencedObjectType)
            .any(
              (position) =>
                  !sameInstance.contains(position) && holdsFrom(position),
            ),
      );
    }
    final referencedIds = switch (person) {
      null => const <int>[],
      final PersonReference reference => [
        for (final character in mapFacts.puzzle.characters)
          if (reference.matches(character)) character.id,
      ],
    };
    return Truth.all([
      for (final referencedId in referencedIds)
        if (referencedId != owner.id)
          truthOfCells(
            candidateCells(options, referencedId, cell),
            holdsFrom,
          ).negated,
    ]).negated;
  }

  @override
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
  }) => describeSentence(
    ownerGender: owner.gender,
    isUnique: isUnique,
    isNegated: isNegated,
    predicate: [
      TextSegment.bold(describeDirections(directions)),
      const TextSegment.plain(' von '),
      ..._describeReference(characters),
    ],
  );

  List<TextSegment> _describeReference(List<Character> characters) {
    final referencedObjectType = objectType;
    if (referencedObjectType != null) {
      return [
        TextSegment.plain(
          '${referencedObjectType.gender.indefiniteDativeArticle} ',
        ),
        TextSegment.bold(referencedObjectType.germanNoun),
      ];
    }
    return switch (person) {
      null => const [],
      final PersonReference reference => reference.describeDative(characters),
    };
  }

  @override
  Map<String, Object?> toJson() => {
    'type': typeKey,
    'directions': [for (final direction in directions) direction.name],
    'person': ?person?.json,
    'objectType': ?objectType?.name,
    'isUnique': isUnique,
  };

  @override
  bool operator ==(Object other) =>
      other is DirectionCondition &&
      const SetEquality<CardinalDirection>().equals(
        other.directions,
        directions,
      ) &&
      other.person == person &&
      other.objectType == objectType &&
      other.isUnique == isUnique;

  @override
  int get hashCode => Object.hash(
    DirectionCondition,
    const SetEquality<CardinalDirection>().hash(directions),
    person,
    objectType,
    isUnique,
  );
}
