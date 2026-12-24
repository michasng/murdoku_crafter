import 'grammatical_gender.dart';

enum Gender {
  man(
    pronoun: 'Er',
    possessive: 'seines',
    germanNoun: 'Mann',
    grammaticalGender: .masculine,
  ),

  woman(
    pronoun: 'Sie',
    possessive: 'ihres',
    germanNoun: 'Frau',
    grammaticalGender: .feminine,
  );

  const Gender({
    required this.pronoun,
    required this.possessive,
    required this.germanNoun,
    required this.grammaticalGender,
  });

  final String pronoun;

  // Genitive, masculine or neuter.
  final String possessive;

  final String germanNoun;

  final GrammaticalGender grammaticalGender;

  Gender get flipped => this == Gender.man ? Gender.woman : Gender.man;
}
