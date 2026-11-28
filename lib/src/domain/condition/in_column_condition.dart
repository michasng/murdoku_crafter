import '../../internal/condition/describe_sentence.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

/// In one specific column ("Spalte").
final class InColumnCondition extends Condition {
  /// Creates the condition for the zero-based [column].
  const InColumnCondition({required this.column, required super.isNegated})
    : super(isUnique: false);

  /// The key of this kind in saved puzzles.
  static const typeKey = 'inColumn';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory InColumnCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'column': final int column,
      'isNegated': final bool isNegated,
    }) {
      return InColumnCondition(column: column, isNegated: isNegated);
    }
    throw const FormatException('Not an in-column condition');
  }

  /// The zero-based column index.
  final int column;

  @override
  String get type => typeKey;

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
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
