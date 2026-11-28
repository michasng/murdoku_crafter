import 'package:collection/collection.dart';

import '../../internal/condition/describe_object_types.dart';
import '../../internal/condition/describe_sentence.dart';
import '../../internal/decode_enum.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import '../object_type.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

/// On one of several occupiable object types ("auf").
final class OnCondition extends Condition {
  /// Creates the condition; throws an [ArgumentError] if an object type is
  /// not occupiable.
  OnCondition({
    required this.objectTypes,
    required super.isUnique,
    required super.isNegated,
  }) {
    for (final objectType in objectTypes) {
      if (!objectType.isOccupiable) {
        throw ArgumentError.value(
          objectType,
          'objectTypes',
          'A character can only be on an occupiable object',
        );
      }
    }
  }

  /// The key of this kind in saved puzzles.
  static const typeKey = 'on';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory OnCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'objectTypes': final List<Object?> objectTypes,
      'isUnique': final bool isUnique,
      'isNegated': final bool isNegated,
    }) {
      try {
        return OnCondition(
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
    throw const FormatException('Not an on condition');
  }

  /// The object types of which the character is on one.
  final Set<ObjectType> objectTypes;

  @override
  String get type => typeKey;

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.of(objectTypes.contains(mapFacts.puzzle.cellAt(cell).objectType));

  @override
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
  }) => describeSentence(
    ownerGender: owner.gender,
    isUnique: isUnique,
    isNegated: isNegated,
    predicate: [
      const TextSegment.plain('auf '),
      ...describeObjectTypes(objectTypes, conjunction: 'oder'),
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
      other is OnCondition &&
      const SetEquality<ObjectType>().equals(other.objectTypes, objectTypes) &&
      other.isUnique == isUnique &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(
    OnCondition,
    const SetEquality<ObjectType>().hash(objectTypes),
    isUnique,
    isNegated,
  );
}
