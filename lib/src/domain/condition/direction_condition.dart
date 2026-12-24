import 'package:collection/collection.dart';

import '../../internal/condition/candidate_cells.dart';
import '../../internal/condition/describe_directions.dart';
import '../../internal/condition/describe_sentence.dart';
import '../../internal/condition/truth_of_cells.dart';
import '../../internal/decode_enum.dart';
import '../cardinal_direction.dart';
import '../cell_position.dart';
import '../grid_facts.dart';
import '../object_instance_positions.dart';
import '../object_type.dart';
import '../person.dart';
import '../person_options.dart';
import 'condition.dart';
import 'person_reference.dart';
import 'text_segment.dart';
import 'truth.dart';

final class DirectionCondition extends Condition {
  const DirectionCondition({
    required this.directions,
    this.person,
    this.objectType,
    required super.isUnique,
  }) : super(isNegated: false);

  // Stable, because saved puzzles store this key.
  static const typeKey = 'direction';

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

  final Set<CardinalDirection> directions;

  final PersonReference? person;

  final ObjectType? objectType;

  @override
  String get type => typeKey;

  @override
  Set<int> get referencedPersonIds => switch (person) {
    NamedPerson(:final personId) => {personId},
    AnySuspect() || AnyPersonOfGender() || null => const {},
  };

  bool holdsBetween(CellPosition cell, CellPosition referencedCell) =>
      directions.every(
        (direction) => switch (direction) {
          CardinalDirection.north => cell.row < referencedCell.row,
          CardinalDirection.south => cell.row > referencedCell.row,
          CardinalDirection.west => cell.column < referencedCell.column,
          CardinalDirection.east => cell.column > referencedCell.column,
        },
      );

  @override
  Truth evaluateAffirmative({
    required Person owner,
    required CellPosition cell,
    required GridFacts gridFacts,
    required PersonOptions options,
  }) {
    bool holdsFrom(CellPosition referencedCell) =>
        holdsBetween(cell, referencedCell);
    final referencedObjectType = objectType;
    if (referencedObjectType != null) {
      if (referencedObjectType.isEdgeObject) {
        final cellCenterColumn = cell.column + 0.5;
        final cellCenterRow = cell.row + 0.5;
        return Truth.of(
          gridFacts.cellEdgesOfObject(referencedObjectType).any((edge) {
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
      final sameInstance = objectInstancePositions(gridFacts.puzzle, cell);
      return Truth.of(
        gridFacts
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
        for (final person in gridFacts.puzzle.persons)
          if (reference.matches(person)) person.id,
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
    required Person owner,
    required List<Person> persons,
  }) => describeSentence(
    ownerGender: owner.gender,
    isUnique: isUnique,
    isNegated: isNegated,
    predicate: [
      TextSegment.bold(describeDirections(directions)),
      const TextSegment.plain(' von '),
      ..._describeReference(persons),
    ],
  );

  List<TextSegment> _describeReference(List<Person> persons) {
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
      final PersonReference reference => reference.describeDative(persons),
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
