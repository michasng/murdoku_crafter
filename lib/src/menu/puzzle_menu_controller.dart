import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../file_exchange/index.dart';
import '../persistence/index.dart';
import '../print/index.dart';

final class PuzzleMenuController extends ChangeNotifier {
  PuzzleMenuController({
    required this.repository,
    required this.puzzleFactory,
    required this.codec,
    required this.fileExchange,
    required this.printer,
    required this.generatePuzzleId,
  });

  final PuzzleRepository repository;

  final PuzzleFactory puzzleFactory;

  final PuzzleJsonCodec codec;

  final FileExchange fileExchange;

  final PuzzlePrinter printer;

  final String Function() generatePuzzleId;

  static const _fileExtension = '.json';

  List<Puzzle> _puzzles = const [];

  String? _printingPuzzleId;

  String? get printingPuzzleId => _printingPuzzleId;

  List<Puzzle> get puzzles => _puzzles;

  Future<void> loadPuzzles() async {
    _puzzles = await repository.listPuzzles();
    notifyListeners();
  }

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

  Future<void> changePuzzleSettings(
    Puzzle puzzle,
    PuzzleSettings settings,
  ) async {
    await repository.savePuzzle(puzzle.withSettings(settings));
    await loadPuzzles();
  }

  Future<void> movePuzzle({
    required int oldIndex,
    required int newIndex,
  }) async {
    final reordered = [..._puzzles];
    reordered.insert(newIndex, reordered.removeAt(oldIndex));
    _puzzles = reordered;
    notifyListeners();
    await repository.savePuzzleOrder([
      for (final puzzle in reordered) puzzle.id,
    ]);
  }

  Future<void> deletePuzzle(String id) async {
    await repository.deletePuzzle(id);
    await loadPuzzles();
  }

  Future<void> downloadPuzzle(Puzzle puzzle) => fileExchange.downloadFile(
    fileName: '${puzzle.name}$_fileExtension',
    contents: codec.encode(puzzle),
  );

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

  Future<void> uploadPuzzle() async {
    final json = await fileExchange.pickFile();
    if (json == null) return;
    final puzzle = codec.decode(json);
    // An uploaded file's ID may clash with an existing puzzle's.
    await repository.savePuzzle(puzzle.copyWith(id: generatePuzzleId()));
    await loadPuzzles();
  }
}
