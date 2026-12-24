import 'package:collection/collection.dart';

import '../../internal/condition/describe_sentence.dart';
import '../../internal/condition/join_german_segments.dart';
import '../area.dart';
import '../cell_position.dart';
import '../grid_facts.dart';
import '../person.dart';
import '../person_options.dart';
import 'area_reference.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

final class InAreaCondition extends Condition {
  const InAreaCondition({
    required this.areas,
    required super.isUnique,
    required super.isNegated,
  });

  // Stable, because saved puzzles store this key.
  static const typeKey = 'inArea';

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

  final Set<AreaReference> areas;

  @override
  String get type => typeKey;

  @override
  Set<int> get referencedAreaIds => {for (final area in areas) area.id};

  @override
  InAreaCondition withAreasSynced(List<Area> currentAreas) => InAreaCondition(
    areas: {
      for (final reference in areas)
        currentAreas
                .where((area) => area.id == reference.id)
                .map(AreaReference.of)
                .firstOrNull ??
            reference,
    },
    isUnique: isUnique,
    isNegated: isNegated,
  );

  @override
  Truth evaluateAffirmative({
    required Person owner,
    required CellPosition cell,
    required GridFacts gridFacts,
    required PersonOptions options,
  }) => Truth.of(
    referencedAreaIds.contains(gridFacts.puzzle.cellAt(cell).areaId),
  );

  @override
  List<TextSegment> describe({
    required Person owner,
    required List<Person> persons,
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
