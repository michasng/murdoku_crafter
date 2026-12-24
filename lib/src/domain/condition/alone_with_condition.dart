import 'package:collection/collection.dart';

import '../../internal/condition/describe_sentence.dart';
import '../../internal/condition/evaluate_in_room_of.dart';
import '../../internal/condition/find_person_name.dart';
import '../../internal/condition/join_german_segments.dart';
import '../cell_position.dart';
import '../grid_facts.dart';
import '../person.dart';
import '../person_options.dart';
import 'condition.dart';
import 'person_reference.dart';
import 'text_segment.dart';
import 'truth.dart';

final class AloneWithCondition extends Condition {
  const AloneWithCondition({required this.persons, required super.isNegated})
    : super(isUnique: false);

  // Stable, because saved puzzles store this key.
  static const typeKey = 'aloneWith';

  factory AloneWithCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'persons': final List<Object?> persons,
      'isNegated': final bool isNegated,
    }) {
      return AloneWithCondition(
        persons: persons.map(PersonReference.fromJson).toList(),
        isNegated: isNegated,
      );
    }
    throw const FormatException('Not an alone-with condition');
  }

  final List<PersonReference> persons;

  PersonReference? get _roleReference =>
      persons.whereType<AnySuspect>().firstOrNull ??
      persons.whereType<AnyPersonOfGender>().firstOrNull;

  @override
  String get type => typeKey;

  @override
  Set<int> get referencedPersonIds => {
    for (final person in persons)
      if (person is NamedPerson) person.personId,
  };

  @override
  Truth evaluateAffirmative({
    required Person owner,
    required CellPosition cell,
    required GridFacts mapFacts,
    required PersonOptions options,
  }) {
    Truth inRoomOf(Person other) =>
        evaluateInRoomOf(cell, other, mapFacts, options);
    final others = mapFacts.puzzle.persons.where(
      (person) => person.id != owner.id,
    );
    final roleReference = _roleReference;
    if (roleReference != null) {
      return Truth.all([
        for (final other in others)
          if (!roleReference.matches(other)) inRoomOf(other).negated,
        Truth.countEquals([
          for (final other in others)
            if (roleReference.matches(other)) inRoomOf(other),
        ], target: 1),
      ]);
    }
    return Truth.all([
      for (final other in others)
        if (referencedPersonIds.contains(other.id))
          inRoomOf(other)
        else
          inRoomOf(other).negated,
    ]);
  }

  @override
  List<TextSegment> describe({
    required Person owner,
    required List<Person> persons,
  }) => describeSentence(
    ownerGender: owner.gender,
    isUnique: isUnique,
    isNegated: isNegated,
    predicate: [
      const TextSegment.bold('allein'),
      const TextSegment.plain(' mit '),
      ..._describePersons(persons),
    ],
  );

  List<TextSegment> _describePersons(List<Person> persons) {
    final roleReference = _roleReference;
    if (roleReference != null) return roleReference.describeDative(persons);
    return joinGermanSegments([
      for (final personId in referencedPersonIds)
        [TextSegment.bold(findPersonName(persons, personId))],
    ], conjunction: isNegated ? 'oder' : 'und');
  }

  @override
  Map<String, Object?> toJson() => {
    'type': typeKey,
    'persons': [for (final person in persons) person.json],
    'isNegated': isNegated,
  };

  @override
  bool operator ==(Object other) =>
      other is AloneWithCondition &&
      const ListEquality<PersonReference>().equals(other.persons, persons) &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(
    AloneWithCondition,
    const ListEquality<PersonReference>().hash(persons),
    isNegated,
  );
}
