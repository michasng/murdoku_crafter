import '../../internal/condition/describe_area_part_sentence.dart';
import '../cell_position.dart';
import '../grid_facts.dart';
import '../person.dart';
import '../person_options.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

final class AtAreaEdgeCondition extends Condition {
  const AtAreaEdgeCondition({
    required super.isUnique,
    required super.isNegated,
  });

  // Stable, because saved puzzles store this key.
  static const typeKey = 'atAreaEdge';

  factory AtAreaEdgeCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'isUnique': final bool isUnique,
      'isNegated': final bool isNegated,
    }) {
      return AtAreaEdgeCondition(isUnique: isUnique, isNegated: isNegated);
    }
    throw const FormatException('Not an at-area-edge condition');
  }

  @override
  String get type => typeKey;

  @override
  Truth evaluateAffirmative({
    required Person owner,
    required CellPosition cell,
    required GridFacts gridFacts,
    required PersonOptions options,
  }) => Truth.of(gridFacts.areaEdgeSidesAt(cell).isNotEmpty);

  @override
  List<TextSegment> describe({
    required Person owner,
    required List<Person> persons,
  }) => describeAreaPartSentence(
    ownerGender: owner.gender,
    isUnique: isUnique,
    isNegated: isNegated,
    areaPart: const [TextSegment.plain('am '), TextSegment.bold('Rand')],
  );

  @override
  Map<String, Object?> toJson() => {
    'type': typeKey,
    'isUnique': isUnique,
    'isNegated': isNegated,
  };

  @override
  bool operator ==(Object other) =>
      other is AtAreaEdgeCondition &&
      other.isUnique == isUnique &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(AtAreaEdgeCondition, isUnique, isNegated);
}
