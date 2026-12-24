import '../../internal/condition/describe_sentence.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../grid_facts.dart';
import 'alone_with_condition.dart';
import 'condition.dart';
import 'person_reference.dart';
import 'text_segment.dart';
import 'truth.dart';

final class VictimCondition extends Condition {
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
    required GridFacts mapFacts,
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
      TextSegment.plain(' mit der '),
      TextSegment.bold('Person'),
      TextSegment.plain(', die den Mord begangen hat'),
    ],
  );

  @override
  Map<String, Object?> toJson() => _aloneWithSuspect.toJson();

  @override
  bool operator ==(Object other) => other is VictimCondition;

  @override
  int get hashCode => (VictimCondition).hashCode;
}
