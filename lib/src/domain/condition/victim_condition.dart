import '../../internal/condition/describe_sentence.dart';
import '../cell_position.dart';
import '../grid_facts.dart';
import '../person.dart';
import '../person_options.dart';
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
    required Person owner,
    required CellPosition cell,
    required GridFacts gridFacts,
    required PersonOptions options,
  }) => _aloneWithSuspect.evaluateAffirmative(
    owner: owner,
    cell: cell,
    gridFacts: gridFacts,
    options: options,
  );

  @override
  List<TextSegment> describe({
    required Person owner,
    required List<Person> persons,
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
