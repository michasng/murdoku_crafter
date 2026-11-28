import '../../internal/condition/describe_sentence.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

/// At a wall: a side of the cell is an area border or the map edge ("an einer Wand").
final class AtWallCondition extends Condition {
  /// Creates the condition.
  const AtWallCondition({required super.isUnique, required super.isNegated});

  /// The key of this kind in saved puzzles.
  static const typeKey = 'atWall';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory AtWallCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'isUnique': final bool isUnique,
      'isNegated': final bool isNegated,
    }) {
      return AtWallCondition(isUnique: isUnique, isNegated: isNegated);
    }
    throw const FormatException('Not an at-wall condition');
  }

  @override
  String get type => typeKey;

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.of(mapFacts.wallSidesAt(cell).isNotEmpty);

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
      other is AtWallCondition &&
      other.isUnique == isUnique &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(AtWallCondition, isUnique, isNegated);
}
