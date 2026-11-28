import '../../internal/condition/describe_sentence.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import 'condition.dart';
import 'text_segment.dart';
import 'truth.dart';

/// In one specific row ("Zeile").
final class InRowCondition extends Condition {
  /// Creates the condition for the zero-based [row].
  const InRowCondition({required this.row, required super.isNegated})
    : super(isUnique: false);

  /// The key of this kind in saved puzzles.
  static const typeKey = 'inRow';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
  factory InRowCondition.fromJson(Map<String, Object?> json) {
    if (json case {'row': final int row, 'isNegated': final bool isNegated}) {
      return InRowCondition(row: row, isNegated: isNegated);
    }
    throw const FormatException('Not an in-row condition');
  }

  /// The zero-based row index.
  final int row;

  @override
  String get type => typeKey;

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.of(cell.row == row);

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
      TextSegment.bold('Zeile ${row + 1}'),
    ],
  );

  @override
  Map<String, Object?> toJson() => {
    'type': typeKey,
    'row': row,
    'isNegated': isNegated,
  };

  @override
  bool operator ==(Object other) =>
      other is InRowCondition &&
      other.row == row &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(InRowCondition, row, isNegated);
}
