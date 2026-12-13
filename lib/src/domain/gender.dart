import 'grammatical_gender.dart';

enum Gender {
  man(pronoun: 'Er', germanNoun: 'Mann', grammaticalGender: .masculine),

  woman(pronoun: 'Sie', germanNoun: 'Frau', grammaticalGender: .feminine);

  const Gender({
    required this.pronoun,
    required this.germanNoun,
    required this.grammaticalGender,
  });

  final String pronoun;

  final String germanNoun;

  final GrammaticalGender grammaticalGender;

  Gender get flipped => this == Gender.man ? Gender.woman : Gender.man;
}
