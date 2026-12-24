import 'package:collection/collection.dart';

import '../domain/index.dart';

sealed class TopLevelMenuItem {
  const TopLevelMenuItem();

  String get id;
}

final class GroupMenuItem extends TopLevelMenuItem {
  const GroupMenuItem({required this.group, required this.puzzles});

  final PuzzleGroup group;

  final List<Puzzle> puzzles;

  @override
  String get id => group.id;

  @override
  bool operator ==(Object other) =>
      other is GroupMenuItem &&
      other.group == group &&
      const ListEquality<Puzzle>().equals(other.puzzles, puzzles);

  @override
  int get hashCode =>
      Object.hash(GroupMenuItem, group, Object.hashAll(puzzles));
}

final class PuzzleMenuItem extends TopLevelMenuItem {
  const PuzzleMenuItem(this.puzzle);

  final Puzzle puzzle;

  @override
  String get id => puzzle.id;

  @override
  bool operator ==(Object other) =>
      other is PuzzleMenuItem && other.puzzle == puzzle;

  @override
  int get hashCode => Object.hash(PuzzleMenuItem, puzzle);
}
