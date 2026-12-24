import 'package:collection/collection.dart';

import '../../internal/condition/describe_object_types.dart';
import '../../internal/condition/describe_sentence.dart';
import '../../internal/decode_enum.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../grid_facts.dart';
import '../object_type.dart';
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
          'A character can only be in front of an edge object',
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
    required Character owner,
    required CellPosition cell,
    required GridFacts mapFacts,
    required CharacterOptions options,
  }) {
    if (!isNegated) {
      return evaluateAffirmative(
        owner: owner,
        cell: cell,
        mapFacts: mapFacts,
        options: options,
      );
    }
    return Truth.of(
      objectTypes.none(
        (objectType) => mapFacts.isInFrontOfObject(cell, objectType),
      ),
    );
  }

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required GridFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.of(
    objectTypes.every(
      (objectType) => mapFacts.isInFrontOfObject(cell, objectType),
    ),
  );

  @override
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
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
