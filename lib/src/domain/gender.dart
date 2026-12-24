import 'grammatical_gender.dart';

enum Gender {
  man(
    pronoun: 'Er',
    possessiveGenitive: 'seines',
    germanNoun: 'Mann',
    grammaticalGender: .masculine,
  ),

  woman(
    pronoun: 'Sie',
    possessiveGenitive: 'ihres',
    germanNoun: 'Frau',
    grammaticalGender: .feminine,
  );

  const Gender({
    required this.pronoun,
    required this.possessiveGenitive,
    required this.germanNoun,
    required this.grammaticalGender,
  });

  final String pronoun;

  // Masculine or neuter.
  final String possessiveGenitive;

  final String germanNoun;

  final GrammaticalGender grammaticalGender;

  Gender get flipped => this == Gender.man ? Gender.woman : Gender.man;
}
