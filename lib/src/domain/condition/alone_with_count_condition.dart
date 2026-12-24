import '../../internal/condition/evaluate_in_area_of.dart';
import '../cell_position.dart';
import '../grid_facts.dart';
import '../person.dart';
import '../person_options.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

final class AloneWithCountCondition extends Condition {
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

  // Stable, because saved puzzles store this key.
  static const typeKey = 'aloneWithCount';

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

  final int count;

  @override
  String get type => typeKey;

  @override
  Truth evaluateAffirmative({
    required Person owner,
    required CellPosition cell,
    required GridFacts gridFacts,
    required PersonOptions options,
  }) => Truth.countEquals([
    for (final other in gridFacts.puzzle.persons)
      if (other.id != owner.id)
        evaluateInAreaOf(cell, other, gridFacts, options),
  ], target: count);

  @override
  List<TextSegment> describe({
    required Person owner,
    required List<Person> persons,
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
