final class ConditionReference {
  const ConditionReference({
    required this.personId,
    required this.conditionIndex,
  });

  final int personId;

  final int conditionIndex;

  @override
  bool operator ==(Object other) =>
      other is ConditionReference &&
      other.personId == personId &&
      other.conditionIndex == conditionIndex;

  @override
  int get hashCode => Object.hash(personId, conditionIndex);

  @override
  String toString() =>
      'ConditionReference(personId: $personId, '
      'conditionIndex: $conditionIndex)';
}
