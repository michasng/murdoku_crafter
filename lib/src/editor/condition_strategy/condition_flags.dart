/// Modifier switch capabilities for a condition variant.
final class ConditionFlags {
  /// Creates modifier capabilities for a condition variant.
  const ConditionFlags({
    this.canBeUnique = false,
    this.canBeNegated = false,
    this.canBeUniqueAndNegated = true,
  });

  /// Whether the condition can be marked "Einzigartig".
  final bool canBeUnique;

  /// Whether the condition can be negated ("Nicht").
  final bool canBeNegated;

  /// Whether "Einzigartig" and "Nicht" may be active at the same time.
  final bool canBeUniqueAndNegated;
}
