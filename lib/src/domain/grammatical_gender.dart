/// The grammatical gender of a German noun, used to pick articles.
enum GrammaticalGender {
  /// Der.
  masculine(
    definiteArticle: 'der',
    indefiniteDativeArticle: 'einem',
    locativePreposition: 'im',
  ),

  /// Die.
  feminine(
    definiteArticle: 'die',
    indefiniteDativeArticle: 'einer',
    locativePreposition: 'in der',
  ),

  /// Das.
  neuter(
    definiteArticle: 'das',
    indefiniteDativeArticle: 'einem',
    locativePreposition: 'im',
  );

  const GrammaticalGender({
    required this.definiteArticle,
    required this.indefiniteDativeArticle,
    required this.locativePreposition,
  });

  /// The definite article in the nominative, e.g. "der".
  final String definiteArticle;

  /// The indefinite article in the dative case, e.g. "einem" as in
  /// "neben einem Kaktus".
  final String indefiniteDativeArticle;

  /// The preposition with the definite dative article, e.g. "im" as in "im
  /// Bad" or "in der" as in "in der Küche".
  final String locativePreposition;
}
