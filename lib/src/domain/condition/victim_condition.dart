import '../../internal/condition/describe_sentence.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import 'alone_with_condition.dart';
import 'condition.dart';
import 'person_reference.dart';
import 'text_segment.dart';
import 'truth.dart';

/// The victim's fixed condition: alone with a suspect, read as "allein mit dem
/// Mörder".
final class VictimCondition extends Condition {
  /// Creates the condition.
  const VictimCondition() : super(isUnique: false, isNegated: false);

  static const _aloneWithSuspect = AloneWithCondition(
    persons: [AnySuspect()],
    isNegated: false,
  );

  @override
  String get type => _aloneWithSuspect.type;

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) => _aloneWithSuspect.evaluateAffirmative(
    owner: owner,
    cell: cell,
    mapFacts: mapFacts,
    options: options,
  );

  @override
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
  }) => describeSentence(
    ownerGender: owner.gender,
    isUnique: false,
    isNegated: false,
    predicate: const [
      TextSegment.bold('allein'),
      TextSegment.plain(' mit dem '),
      TextSegment.bold('Mörder'),
    ],
  );

  @override
  Map<String, Object?> toJson() => _aloneWithSuspect.toJson();

  @override
  bool operator ==(Object other) => other is VictimCondition;

  @override
  int get hashCode => (VictimCondition).hashCode;
}
