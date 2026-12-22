import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';

class PuzzleRepositoryFake implements PuzzleRepository {
  final Map<String, Puzzle> puzzlesById = {};

  final Map<String, UnreadablePuzzle> unreadablePuzzlesById = {};

  final Map<String, PuzzleGroup> groupsById = {};

  List<String> order = [];

  List<TopLevelOrderEntry>? topLevelOrder;

  Object? saveFailure;

  @override
  Future<List<UnreadablePuzzle>> listUnreadablePuzzles() async =>
      unreadablePuzzlesById.values.toList();

  @override
  Future<void> saveUnreadablePuzzle(UnreadablePuzzle puzzle) async =>
      unreadablePuzzlesById[puzzle.id] = puzzle;

  @override
  Future<List<PuzzleGroup>> listGroups() async {
    final alphabetical = groupsById.values.toList()
      ..sort(
        (first, second) =>
            first.name.toLowerCase().compareTo(second.name.toLowerCase()),
      );
    final entries = topLevelOrder;
    if (entries == null) return alphabetical;
    final groupIds = [
      for (final entry in entries)
        if (entry case GroupOrderEntry(:final id)) id,
    ];
    final byId = {for (final group in alphabetical) group.id: group};
    final ordered = [for (final id in groupIds) ?byId.remove(id)];
    return [...ordered, ...byId.values];
  }

  @override
  Future<List<TopLevelOrderEntry>> listTopLevelOrder() async {
    final puzzles = await listPuzzles();
    final groups = await listGroups();
    final groupedPuzzleIds = {for (final group in groups) ...group.puzzleIds};
    final ungroupedById = {
      for (final puzzle in puzzles)
        if (!groupedPuzzleIds.contains(puzzle.id)) puzzle.id: puzzle,
    };
    final groupsByIdCopy = {for (final group in groups) group.id: group};
    final savedEntries =
        topLevelOrder ?? [for (final id in order) PuzzleOrderEntry(id)];
    final result = <TopLevelOrderEntry>[];
    for (final entry in savedEntries) {
      switch (entry) {
        case PuzzleOrderEntry(:final id):
          if (ungroupedById.remove(id) != null) result.add(entry);
        case GroupOrderEntry(:final id):
          if (groupsByIdCopy.remove(id) != null) result.add(entry);
      }
    }
    return [
      ...result,
      for (final puzzle in ungroupedById.values) PuzzleOrderEntry(puzzle.id),
      for (final group in groupsByIdCopy.values) GroupOrderEntry(group.id),
    ];
  }

  @override
  Future<void> saveGroup(PuzzleGroup group) async {
    final existing = groupsById.containsKey(group.id);
    final currentOrder = await listTopLevelOrder();
    final uniquePuzzleIds = group.puzzleIds.toSet().toList();
    final movedIds = uniquePuzzleIds.toSet();
    for (final other in groupsById.values.toList()) {
      if (other.id == group.id) continue;
      if (other.puzzleIds.any(movedIds.contains)) {
        groupsById[other.id] = other.copyWith(
          puzzleIds: other.puzzleIds
              .where((id) => !movedIds.contains(id))
              .toList(),
        );
      }
    }
    groupsById[group.id] = group.copyWith(puzzleIds: uniquePuzzleIds);
    final updatedOrder = [
      for (final entry in currentOrder)
        if (entry is! PuzzleOrderEntry || !movedIds.contains(entry.id)) entry,
      if (!existing &&
          !currentOrder.any(
            (entry) => entry is GroupOrderEntry && entry.id == group.id,
          ))
        GroupOrderEntry(group.id),
    ];
    topLevelOrder = updatedOrder;
  }

  @override
  Future<void> deleteGroup(String id) async {
    final group = groupsById[id];
    if (group == null) return;
    if (group.puzzleIds.isNotEmpty) {
      throw StateError('Cannot delete non-empty group $id');
    }
    groupsById.remove(id);
    if (topLevelOrder case final entries?) {
      topLevelOrder = entries
          .where((entry) => entry is! GroupOrderEntry || entry.id != id)
          .toList();
    }
  }

  @override
  Future<void> saveTopLevelOrder(List<TopLevelOrderEntry> entries) async =>
      topLevelOrder = [...entries];

  @override
  Future<List<Puzzle>> listPuzzles() async {
    final alphabetical = puzzlesById.values.toList()
      ..sort((first, second) => first.name.compareTo(second.name));
    int positionOf(Puzzle puzzle) {
      final index = order.indexOf(puzzle.id);
      return index == -1 ? order.length : index;
    }

    return alphabetical..sort(
      (first, second) => positionOf(first).compareTo(positionOf(second)),
    );
  }

  @override
  Future<Puzzle?> getPuzzle(String id) async => puzzlesById[id];

  @override
  Future<void> savePuzzle(Puzzle puzzle) async {
    if (saveFailure case final failure?) throw failure;
    final existing = puzzlesById.containsKey(puzzle.id);
    puzzlesById[puzzle.id] = puzzle;
    final currentTopLevelOrder = topLevelOrder;
    if (!existing && currentTopLevelOrder != null) {
      final inGroup = groupsById.values.any(
        (group) => group.puzzleIds.contains(puzzle.id),
      );
      final inTopLevel = currentTopLevelOrder.any(
        (entry) => entry is PuzzleOrderEntry && entry.id == puzzle.id,
      );
      if (!inGroup && !inTopLevel) {
        topLevelOrder = [...currentTopLevelOrder, PuzzleOrderEntry(puzzle.id)];
      }
    }
  }

  @override
  Future<void> savePuzzleOrder(List<String> ids) async => order = ids;

  @override
  Future<void> deletePuzzle(String id) async {
    puzzlesById.remove(id);
    unreadablePuzzlesById.remove(id);
    order = order.where((savedId) => savedId != id).toList();
    if (topLevelOrder case final entries?) {
      topLevelOrder = entries
          .where((entry) => entry is! PuzzleOrderEntry || entry.id != id)
          .toList();
    }
    for (final group in groupsById.values.toList()) {
      if (group.puzzleIds.contains(id)) {
        groupsById[group.id] = group.copyWith(
          puzzleIds: group.puzzleIds
              .where((puzzleId) => puzzleId != id)
              .toList(),
        );
      }
    }
  }
}
