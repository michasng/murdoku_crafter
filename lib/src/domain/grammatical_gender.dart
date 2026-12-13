enum GrammaticalGender {
  masculine(
    definiteArticle: 'der',
    indefiniteDativeArticle: 'einem',
    locativePreposition: 'im',
  ),

  feminine(
    definiteArticle: 'die',
    indefiniteDativeArticle: 'einer',
    locativePreposition: 'in der',
  ),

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

  final String definiteArticle;

  final String indefiniteDativeArticle;

  final String locativePreposition;
}
