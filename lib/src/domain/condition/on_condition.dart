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

final class OnCondition extends Condition {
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
          'A person can only be on an occupiable object',
        );
      }
    }
  }

  // Stable, because saved puzzles store this key.
  static const typeKey = 'on';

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

  final Set<ObjectType> objectTypes;

  @override
  String get type => typeKey;

  @override
  Truth evaluateAffirmative({
    required Person owner,
    required CellPosition cell,
    required GridFacts gridFacts,
    required PersonOptions options,
  }) =>
      Truth.of(objectTypes.contains(gridFacts.puzzle.cellAt(cell).objectType));

  @override
  List<TextSegment> describe({
    required Person owner,
    required List<Person> persons,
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
