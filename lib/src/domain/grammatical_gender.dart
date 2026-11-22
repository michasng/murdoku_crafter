/// The grammatical gender of a German noun, used to pick articles.
enum GrammaticalGender {
  /// Der.
  masculine(indefiniteDativeArticle: 'einem'),

  /// Die.
  feminine(indefiniteDativeArticle: 'einer'),

  /// Das.
  neuter(indefiniteDativeArticle: 'einem');

  const GrammaticalGender({required this.indefiniteDativeArticle});

  /// The indefinite article in the dative case, e.g. "einem" as in
  /// "neben einem Stuhl".
  final String indefiniteDativeArticle;
}
