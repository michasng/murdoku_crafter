import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../file_exchange/index.dart';
import '../persistence/index.dart';
import '../print/index.dart';

/// Holds the puzzles listed in the menu; creates, deletes, downloads,
/// uploads and prints them.
final class PuzzleMenuController extends ChangeNotifier {
  /// Creates a controller that stores puzzles in [repository], creates them
  /// with [puzzleFactory], exchanges them as files encoded with [codec]
  /// through [fileExchange], prints them with [printer], and identifies
  /// uploads with [generatePuzzleId].
  PuzzleMenuController({
    required this.repository,
    required this.puzzleFactory,
    required this.codec,
    required this.fileExchange,
    required this.printer,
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

  /// Prints puzzles.
  final PuzzlePrinter printer;

  /// Returns a fresh puzzle ID on every call.
  final String Function() generatePuzzleId;

  static const _fileExtension = '.json';

  List<Puzzle> _puzzles = const [];

  String? _printingPuzzleId;

  /// The ID of the puzzle being printed, if any.
  String? get printingPuzzleId => _printingPuzzleId;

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

  /// Prints [puzzle], rethrowing any failure; throws an [ArgumentError] and
  /// prints nothing if it is not valid, and does nothing while another
  /// puzzle is printing.
  Future<void> printPuzzle(Puzzle puzzle) async {
    if (puzzle.status != PuzzleStatus.valid) {
      throw ArgumentError.value(puzzle, 'puzzle', 'Only valid puzzles print.');
    }
    if (_printingPuzzleId != null) return;
    _printingPuzzleId = puzzle.id;
    notifyListeners();
    try {
      await printer.printPuzzle(puzzle);
    } finally {
      _printingPuzzleId = null;
      notifyListeners();
    }
  }

  /// Stores the puzzle from a file the user picks under a fresh ID, then
  /// reloads [puzzles]; throws a [FormatException] and changes nothing if
  /// the file is not a puzzle in a supported schema version.
  Future<void> uploadPuzzle() async {
    final json = await fileExchange.pickFile();
    if (json == null) return;
    final puzzle = codec.decode(json);
    await repository.savePuzzle(puzzle.copyWith(id: generatePuzzleId()));
    await loadPuzzles();
  }
}
