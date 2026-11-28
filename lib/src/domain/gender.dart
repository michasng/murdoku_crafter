/// Whether a person is a man or a woman, with the pronoun referring to
/// them.
enum Gender {
  /// A man, referred to as "Er".
  man(pronoun: 'Er'),

  /// A woman, referred to as "Sie".
  woman(pronoun: 'Sie');

  const Gender({required this.pronoun});

  /// The German pronoun that refers to a person of this gender.
  final String pronoun;

  /// The other gender, which a re-rolled person takes on.
  Gender get flipped => this == Gender.man ? Gender.woman : Gender.man;
}
