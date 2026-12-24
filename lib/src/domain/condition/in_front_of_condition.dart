import 'package:collection/collection.dart';

import '../../internal/condition/describe_object_types.dart';
import '../../internal/condition/describe_sentence.dart';
import '../../internal/decode_enum.dart';
import '../cell_position.dart';
import '../grid_facts.dart';
import '../object_type.dart';
import '../person.dart';
import '../person_options.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

final class InFrontOfCondition extends Condition {
  InFrontOfCondition({
    required this.objectTypes,
    required super.isUnique,
    required super.isNegated,
  }) {
    for (final objectType in objectTypes) {
      if (!objectType.isEdgeObject) {
        throw ArgumentError.value(
          objectType,
          'objectTypes',
          'A person can only be in front of an edge object',
        );
      }
    }
  }

  // Stable, because saved puzzles store this key.
  static const typeKey = 'inFrontOf';

  factory InFrontOfCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'objectTypes': final List<Object?> objectTypes,
      'isUnique': final bool isUnique,
      'isNegated': final bool isNegated,
    }) {
      try {
        return InFrontOfCondition(
          objectTypes: {
            for (final objectType in objectTypes)
              decodeEnum(ObjectType.values, '$objectType'),
          },
          isUnique: isUnique,
          isNegated: isNegated,
        );
      } on ArgumentError catch (error) {
        throw FormatException('${error.message}');
      }
    }
    throw const FormatException('Not an inFrontOf condition');
  }

  final Set<ObjectType> objectTypes;

  @override
  String get type => typeKey;

  @override
  Truth evaluate({
    required Person owner,
    required CellPosition cell,
    required GridFacts gridFacts,
    required PersonOptions options,
  }) {
    if (!isNegated) {
      return evaluateAffirmative(
        owner: owner,
        cell: cell,
        gridFacts: gridFacts,
        options: options,
      );
    }
    return Truth.of(
      objectTypes.none(
        (objectType) => gridFacts.isInFrontOfObject(cell, objectType),
      ),
    );
  }

  @override
  Truth evaluateAffirmative({
    required Person owner,
    required CellPosition cell,
    required GridFacts gridFacts,
    required PersonOptions options,
  }) => Truth.of(
    objectTypes.every(
      (objectType) => gridFacts.isInFrontOfObject(cell, objectType),
    ),
  );

  @override
  List<TextSegment> describe({
    required Person owner,
    required List<Person> persons,
  }) => describeSentence(
    ownerGender: owner.gender,
    isUnique: isUnique,
    isNegated: isNegated,
    predicate: [
      const TextSegment.bold('vor'),
      const TextSegment.plain(' '),
      ...describeObjectTypes(
        objectTypes,
        conjunction: isNegated ? 'oder' : 'und',
      ),
    ],
  );

  @override
  Map<String, Object?> toJson() => {
    'type': typeKey,
    'objectTypes': [for (final objectType in objectTypes) objectType.name],
    'isUnique': isUnique,
    'isNegated': isNegated,
  };

  @override
  bool operator ==(Object other) =>
      other is InFrontOfCondition &&
      const SetEquality<ObjectType>().equals(other.objectTypes, objectTypes) &&
      other.isUnique == isUnique &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(
    InFrontOfCondition,
    const SetEquality<ObjectType>().hash(objectTypes),
    isUnique,
    isNegated,
  );
}
