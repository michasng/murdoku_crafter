import '../../internal/condition/evaluate_in_area_of.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

/// Alone in the area with exactly [count] other persons ("allein"); negated,
/// with any other number of them. Zero others reads "allein".
final class AloneWithCountCondition extends Condition {
  /// Creates the condition; throws an [ArgumentError] if it is both unique
  /// and negated or [count] is negative.
  AloneWithCountCondition({
    required this.count,
    required super.isUnique,
    required super.isNegated,
  }) {
    RangeError.checkNotNegative(count, 'count');
    if (isUnique && isNegated) {
      throw ArgumentError('A count condition cannot be unique and negated');
    }
  }

  /// The key of this kind in saved puzzles.
  static const typeKey = 'aloneWithCount';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory AloneWithCountCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'count': final int count,
      'isUnique': final bool isUnique,
      'isNegated': final bool isNegated,
    }) {
      try {
        return AloneWithCountCondition(
          count: count,
          isUnique: isUnique,
          isNegated: isNegated,
        );
      } on ArgumentError catch (error) {
        throw FormatException('${error.message}');
      }
    }
    throw const FormatException('Not an alone-with-count condition');
  }

  /// The number of other persons in the area.
  final int count;

  @override
  String get type => typeKey;

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.countEquals([
    for (final other in mapFacts.puzzle.characters)
      if (other.id != owner.id)
        evaluateInAreaOf(cell, other, mapFacts, options),
  ], target: count);

  @override
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
  }) {
    final withCount = count == 0
        ? const <TextSegment>[]
        : [
            const TextSegment.plain(' mit '),
            TextSegment.bold('$count'),
            TextSegment.plain(count == 1 ? ' Person' : ' Personen'),
          ];
    return [
      TextSegment.plain('${owner.gender.pronoun} war '),
      if (isNegated) ...const [
        TextSegment.bold('nicht'),
        TextSegment.plain(' '),
      ],
      if (isUnique) ...const [
        TextSegment.plain('die '),
        TextSegment.bold('einzige'),
        TextSegment.plain(' Person, die '),
      ],
      const TextSegment.bold('allein'),
      ...withCount,
      if (isUnique) const TextSegment.plain(' war'),
    ];
  }

  @override
  Map<String, Object?> toJson() => {
    'type': typeKey,
    'count': count,
    'isUnique': isUnique,
    'isNegated': isNegated,
  };

  @override
  bool operator ==(Object other) =>
      other is AloneWithCountCondition &&
      other.count == count &&
      other.isUnique == isUnique &&
      other.isNegated == isNegated;

  @override
  int get hashCode =>
      Object.hash(AloneWithCountCondition, count, isUnique, isNegated);
}
