sealed class PuzzleDestination {
  const PuzzleDestination();
}

final class UngroupedDestination extends PuzzleDestination {
  const UngroupedDestination();

  @override
  bool operator ==(Object other) => other is UngroupedDestination;

  @override
  int get hashCode => (UngroupedDestination).hashCode;
}

final class GroupDestination extends PuzzleDestination {
  const GroupDestination(this.groupId);

  final String groupId;

  @override
  bool operator ==(Object other) =>
      other is GroupDestination && other.groupId == groupId;

  @override
  int get hashCode => Object.hash(GroupDestination, groupId);
}
