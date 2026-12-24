import '../../internal/condition/describe_sentence.dart';
import '../cell_position.dart';
import '../grid_facts.dart';
import '../person.dart';
import '../person_options.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

final class InAreaCornerCondition extends Condition {
  const InAreaCornerCondition({
    required super.isUnique,
    required super.isNegated,
  });

  // Stable, because saved puzzles store this key.
  static const typeKey = 'inAreaCorner';

  factory InAreaCornerCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'isUnique': final bool isUnique,
      'isNegated': final bool isNegated,
    }) {
      return InAreaCornerCondition(isUnique: isUnique, isNegated: isNegated);
    }
    throw const FormatException('Not an in-area-corner condition');
  }

  @override
  String get type => typeKey;

  @override
  Truth evaluateAffirmative({
    required Person owner,
    required CellPosition cell,
    required GridFacts mapFacts,
    required PersonOptions options,
  }) => Truth.of(mapFacts.isAreaCorner(cell));

  @override
  List<TextSegment> describe({
    required Person owner,
    required List<Person> persons,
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
      other is InAreaCornerCondition &&
      other.isUnique == isUnique &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(InAreaCornerCondition, isUnique, isNegated);
}
