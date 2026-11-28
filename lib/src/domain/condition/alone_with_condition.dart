import 'package:collection/collection.dart';

import '../../internal/condition/describe_sentence.dart';
import '../../internal/condition/evaluate_in_area_of.dart';
import '../../internal/condition/find_character_name.dart';
import '../../internal/condition/join_german_segments.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../gender.dart';
import '../map_facts.dart';
import 'condition.dart';
import 'person_reference.dart';
import 'text_segment.dart';
import 'truth.dart';

const _referencedCountInArea = 1;

/// Alone in the area with all of the referenced persons ("allein mit");
/// negated, the plain opposite: some referenced person is absent or an
/// additional person is in the area.
final class AloneWithCondition extends Condition {
  /// Creates the condition; [persons] are either named persons or a
  /// single role reference: [AnySuspect] or [AnyPersonOfGender].
  const AloneWithCondition({required this.persons, required super.isNegated})
    : super(isUnique: false);

  /// The key of this kind in saved puzzles.
  static const typeKey = 'aloneWith';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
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

  /// The persons sharing the area with the character.
  final List<PersonReference> persons;

  bool get _refersToSuspect => persons.any((person) => person is AnySuspect);

  Gender? get _referencedGender {
    for (final person in persons) {
      if (person is AnyPersonOfGender) return person.gender;
    }
    return null;
  }

  @override
  String get type => typeKey;

  @override
  Set<int> get referencedCharacterIds => {
    for (final person in persons)
      if (person is NamedPerson) person.characterId,
  };

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) {
    Truth inAreaOf(Character other) =>
        evaluateInAreaOf(cell, other, mapFacts, options);
    final others = mapFacts.puzzle.characters.where(
      (character) => character.id != owner.id,
    );
    if (_refersToSuspect) {
      return Truth.all([
        for (final other in others)
          if (other.isVictim) inAreaOf(other).negated,
        Truth.countEquals([
          for (final other in others)
            if (!other.isVictim) inAreaOf(other),
        ], target: _referencedCountInArea),
      ]);
    }
    final referencedGender = _referencedGender;
    if (referencedGender != null) {
      return Truth.all([
        for (final other in others)
          if (other.gender != referencedGender) inAreaOf(other).negated,
        Truth.countEquals([
          for (final other in others)
            if (other.gender == referencedGender) inAreaOf(other),
        ], target: _referencedCountInArea),
      ]);
    }
    return Truth.all([
      for (final other in others)
        if (referencedCharacterIds.contains(other.id))
          inAreaOf(other)
        else
          inAreaOf(other).negated,
    ]);
  }

  @override
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
  }) => describeSentence(
    ownerGender: owner.gender,
    isUnique: isUnique,
    isNegated: isNegated,
    predicate: [
      const TextSegment.bold('allein'),
      const TextSegment.plain(' mit '),
      ..._describePersons(characters),
    ],
  );

  List<TextSegment> _describePersons(List<Character> characters) {
    if (_refersToSuspect) {
      return const [
        TextSegment.plain('einem '),
        TextSegment.bold('Verdächtigen'),
      ];
    }
    final referencedGender = _referencedGender;
    if (referencedGender != null) {
      return [
        TextSegment.plain(
          '${referencedGender.grammaticalGender.indefiniteDativeArticle} ',
        ),
        TextSegment.bold(referencedGender.germanNoun),
      ];
    }
    return joinGermanSegments([
      for (final characterId in referencedCharacterIds)
        [TextSegment.bold(findCharacterName(characters, characterId))],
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
