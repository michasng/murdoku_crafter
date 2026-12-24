import '../../internal/condition/describe_sentence.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../grid_facts.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

final class InColumnCondition extends Condition {
  const InColumnCondition({required this.column, required super.isNegated})
    : super(isUnique: false);

  // Stable, because saved puzzles store this key.
  static const typeKey = 'inColumn';

  factory InColumnCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'column': final int column,
      'isNegated': final bool isNegated,
    }) {
      return InColumnCondition(column: column, isNegated: isNegated);
    }
    throw const FormatException('Not an in-column condition');
  }

  final int column;

  @override
  String get type => typeKey;

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required GridFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.of(cell.column == column);

  @override
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
  }) => describeSentence(
    ownerGender: owner.gender,
    isUnique: isUnique,
    isNegated: isNegated,
    predicate: [
      const TextSegment.plain('in '),
      TextSegment.bold('Spalte ${column + 1}'),
    ],
  );

  @override
  Map<String, Object?> toJson() => {
    'type': typeKey,
    'column': column,
    'isNegated': isNegated,
  };

  @override
  bool operator ==(Object other) =>
      other is InColumnCondition &&
      other.column == column &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(InColumnCondition, column, isNegated);
}
