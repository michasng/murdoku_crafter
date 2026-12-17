final class ConditionReference {
  const ConditionReference({
    required this.characterId,
    required this.conditionIndex,
  });

  final int characterId;

  final int conditionIndex;

  @override
  bool operator ==(Object other) =>
      other is ConditionReference &&
      other.characterId == characterId &&
      other.conditionIndex == conditionIndex;

  @override
  int get hashCode => Object.hash(characterId, conditionIndex);

  @override
  String toString() =>
      'ConditionReference(characterId: $characterId, '
      'conditionIndex: $conditionIndex)';
}
