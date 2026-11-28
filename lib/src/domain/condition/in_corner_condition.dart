import '../../internal/condition/describe_sentence.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

/// In a corner: walls on at least two perpendicular sides ("in einer Ecke").
final class InCornerCondition extends Condition {
  /// Creates the condition.
  const InCornerCondition({required super.isUnique, required super.isNegated});

  /// The key of this kind in saved puzzles.
  static const typeKey = 'inCorner';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory InCornerCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'isUnique': final bool isUnique,
      'isNegated': final bool isNegated,
    }) {
      return InCornerCondition(isUnique: isUnique, isNegated: isNegated);
    }
    throw const FormatException('Not an in-corner condition');
  }

  @override
  String get type => typeKey;

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.of(mapFacts.isCorner(cell));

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
      const TextSegment.bold('Ecke'),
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
      other is InCornerCondition &&
      other.isUnique == isUnique &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(InCornerCondition, isUnique, isNegated);
}
