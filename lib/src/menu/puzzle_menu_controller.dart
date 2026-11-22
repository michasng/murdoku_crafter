import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../persistence/index.dart';

/// Holds the puzzles listed in the menu and creates new ones.
final class PuzzleMenuController extends ChangeNotifier {
  /// Creates a controller that stores puzzles in [repository] and creates
  /// them with [puzzleFactory].
  PuzzleMenuController({required this.repository, required this.puzzleFactory});

  /// Where puzzles are stored.
  final PuzzleRepository repository;

  /// Creates new puzzles.
  final PuzzleFactory puzzleFactory;

  List<Puzzle> _puzzles = const [];

  /// The stored puzzles, sorted by name.
  List<Puzzle> get puzzles => _puzzles;

  /// Reloads [puzzles] from the repository.
  Future<void> loadPuzzles() async {
    _puzzles = await repository.listPuzzles();
    notifyListeners();
  }

  /// Creates and stores a new puzzle, then reloads [puzzles].
  Future<void> createPuzzle({
    required String name,
    required int columnCount,
    required int rowCount,
  }) async {
    final puzzle = puzzleFactory.createPuzzle(
      name: name,
      columnCount: columnCount,
      rowCount: rowCount,
    );
    await repository.savePuzzle(puzzle);
    await loadPuzzles();
  }
}
