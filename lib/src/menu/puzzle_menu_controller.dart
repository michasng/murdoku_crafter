import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../file_exchange/index.dart';
import '../persistence/index.dart';

/// Holds the puzzles listed in the menu; creates, deletes, downloads and
/// uploads them.
final class PuzzleMenuController extends ChangeNotifier {
  /// Creates a controller that stores puzzles in [repository], creates them
  /// with [puzzleFactory], exchanges them as files encoded with [codec]
  /// through [fileExchange], and identifies uploads with [generatePuzzleId].
  PuzzleMenuController({
    required this.repository,
    required this.puzzleFactory,
    required this.codec,
    required this.fileExchange,
    required this.generatePuzzleId,
  });

  /// Where puzzles are stored.
  final PuzzleRepository repository;

  /// Creates new puzzles.
  final PuzzleFactory puzzleFactory;

  /// Encodes downloads and decodes uploads.
  final PuzzleJsonCodec codec;

  /// Downloads and uploads puzzle files.
  final FileExchange fileExchange;

  /// Returns a fresh puzzle ID on every call.
  final String Function() generatePuzzleId;

  static const _fileExtension = '.json';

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

  /// Removes the puzzle with [id] from storage, then reloads [puzzles].
  Future<void> deletePuzzle(String id) async {
    await repository.deletePuzzle(id);
    await loadPuzzles();
  }

  /// Offers [puzzle] as a JSON file named after it.
  Future<void> downloadPuzzle(Puzzle puzzle) => fileExchange.downloadFile(
    fileName: '${puzzle.name}$_fileExtension',
    contents: codec.encode(puzzle),
  );

  /// Stores the puzzle from a file the user picks under a fresh ID, then
  /// reloads [puzzles]; throws a [FormatException] and changes nothing if
  /// the file is not a puzzle in a supported schema version.
  Future<void> uploadPuzzle() async {
    final json = await fileExchange.pickFile();
    if (json == null) return;
    final puzzle = codec.decode(json);
    await repository.savePuzzle(
      Puzzle(
        id: generatePuzzleId(),
        name: puzzle.name,
        columnCount: puzzle.columnCount,
        rowCount: puzzle.rowCount,
        cells: puzzle.cells,
        areaDefinitions: puzzle.areaDefinitions,
        characters: puzzle.characters,
        status: puzzle.status,
        solution: puzzle.solution,
      ),
    );
    await loadPuzzles();
  }
}
