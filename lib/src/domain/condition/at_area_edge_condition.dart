import '../../internal/condition/describe_sentence.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../grid_facts.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

final class AtAreaEdgeCondition extends Condition {
  const AtAreaEdgeCondition({
    required super.isUnique,
    required super.isNegated,
  });

  // Stable, because saved puzzles store this key.
  static const typeKey = 'atWall';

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
    required Character owner,
    required CellPosition cell,
    required GridFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.of(mapFacts.areaEdgeSidesAt(cell).isNotEmpty);

  @override
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
  }) => describeSentence(
    ownerGender: owner.gender,
    isUnique: isUnique,
    isNegated: isNegated,
    predicate: [
      const TextSegment.plain('an einer '),
      const TextSegment.bold('Wand'),
    ],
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
