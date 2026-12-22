sealed class TopLevelOrderEntry {
  const TopLevelOrderEntry(this.id);

  final String id;
}

final class PuzzleOrderEntry extends TopLevelOrderEntry {
  const PuzzleOrderEntry(super.id);

  @override
  bool operator ==(Object other) => other is PuzzleOrderEntry && other.id == id;

  @override
  int get hashCode => Object.hash(PuzzleOrderEntry, id);
}

final class GroupOrderEntry extends TopLevelOrderEntry {
  const GroupOrderEntry(super.id);

  @override
  bool operator ==(Object other) => other is GroupOrderEntry && other.id == id;

  @override
  int get hashCode => Object.hash(GroupOrderEntry, id);
}
