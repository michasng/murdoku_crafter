import 'package:collection/collection.dart';

import '../../internal/condition/describe_sentence.dart';
import '../../internal/condition/join_german_segments.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import 'area_reference.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

/// In one of several areas ("in").
final class InAreaCondition extends Condition {
  /// Creates the condition.
  const InAreaCondition({
    required this.areas,
    required super.isUnique,
    required super.isNegated,
  });

  /// The key of this kind in saved puzzles.
  static const typeKey = 'inArea';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory InAreaCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'areas': final List<Object?> areas,
      'isUnique': final bool isUnique,
      'isNegated': final bool isNegated,
    }) {
      return InAreaCondition(
        areas: areas.map(AreaReference.fromJson).toSet(),
        isUnique: isUnique,
        isNegated: isNegated,
      );
    }
    throw const FormatException('Not an in area condition');
  }

  /// The areas of which the character is in one.
  final Set<AreaReference> areas;

  @override
  String get type => typeKey;

  @override
  Set<int> get referencedAreaIds => {for (final area in areas) area.id};

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.of(
    referencedAreaIds.contains(mapFacts.puzzle.cellAt(cell).areaDefinitionId),
  );

  @override
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
  }) => describeSentence(
    ownerGender: owner.gender,
    isUnique: isUnique,
    isNegated: isNegated,
    predicate: joinGermanSegments([
      for (final area in areas)
        [
          TextSegment.plain('${area.gender.locativePreposition} '),
          TextSegment.bold(area.name),
        ],
    ], conjunction: 'oder'),
  );

  @override
  Map<String, Object?> toJson() => {
    'type': typeKey,
    'areas': [for (final area in areas) area.toJson()],
    'isUnique': isUnique,
    'isNegated': isNegated,
  };

  @override
  bool operator ==(Object other) =>
      other is InAreaCondition &&
      const SetEquality<AreaReference>().equals(other.areas, areas) &&
      other.isUnique == isUnique &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(
    InAreaCondition,
    const SetEquality<AreaReference>().hash(areas),
    isUnique,
    isNegated,
  );
}
