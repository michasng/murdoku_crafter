import 'grammatical_gender.dart';

/// Whether a person is a man or a woman, with the pronoun referring to
/// them.
enum Gender {
  /// A man, referred to as "Er".
  man(pronoun: 'Er', germanNoun: 'Mann', grammaticalGender: .masculine),

  /// A woman, referred to as "Sie".
  woman(pronoun: 'Sie', germanNoun: 'Frau', grammaticalGender: .feminine);

  const Gender({
    required this.pronoun,
    required this.germanNoun,
    required this.grammaticalGender,
  });

  /// The German pronoun that refers to a person of this gender.
  final String pronoun;

  /// The German noun for a person of this gender, e.g. "Mann" in
  /// "einem Mann".
  final String germanNoun;

  /// The grammatical gender of [germanNoun], which picks its articles.
  final GrammaticalGender grammaticalGender;

  /// The other gender, which a re-rolled person takes on.
  Gender get flipped => this == Gender.man ? Gender.woman : Gender.man;
}
