final class ConditionFlags {
  const ConditionFlags({
    this.canBeUnique = false,
    this.canBeNegated = false,
    this.canBeUniqueAndNegated = true,
  });

  final bool canBeUnique;

  final bool canBeNegated;

  final bool canBeUniqueAndNegated;
}
