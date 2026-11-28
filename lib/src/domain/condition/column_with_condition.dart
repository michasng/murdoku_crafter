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

/// In a column ("Spalte") with all of several object types; negated, with none of
/// them.
final class ColumnWithCondition extends Condition {
  /// Creates the condition.
  const ColumnWithCondition({
    required this.objectTypes,
    required super.isUnique,
    required super.isNegated,
  });

  /// The key of this kind in saved puzzles.
  static const typeKey = 'columnWith';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory ColumnWithCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'objectTypes': final List<Object?> objectTypes,
      'isUnique': final bool isUnique,
      'isNegated': final bool isNegated,
    }) {
      return ColumnWithCondition(
        objectTypes: {
          for (final objectType in objectTypes)
            decodeEnum(ObjectType.values, '$objectType'),
        },
        isUnique: isUnique,
        isNegated: isNegated,
      );
    }
    throw const FormatException('Not a columnWith condition');
  }

  /// The object types the column must contain, each of them.
  final Set<ObjectType> objectTypes;

  @override
  String get type => typeKey;

  @override
  Truth evaluate({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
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
        (objectType) => mapFacts.columnContainsObject(cell, objectType),
      ),
    );
  }

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.of(
    objectTypes.every(
      (objectType) => mapFacts.columnContainsObject(cell, objectType),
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
      const TextSegment.plain('in einer '),
      const TextSegment.bold('Spalte'),
      const TextSegment.plain(' mit '),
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
      other is ColumnWithCondition &&
      const SetEquality<ObjectType>().equals(other.objectTypes, objectTypes) &&
      other.isUnique == isUnique &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(
    ColumnWithCondition,
    const SetEquality<ObjectType>().hash(objectTypes),
    isUnique,
    isNegated,
  );
}
