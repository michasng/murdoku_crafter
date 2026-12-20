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

  List<UnreadablePuzzle> _unreadablePuzzles = const [];

  String? _printingPuzzleId;

  PrintProgress? _printProgress;

  Set<String> _selectedPuzzleIds = const {};

  bool isPrinting(String id) => _printingPuzzleId == id;

  bool isSelected(String id) => _selectedPuzzleIds.contains(id);

  // Set only while a batch prints.
  PrintProgress? get printProgress => _printProgress;

  bool get printing => _printingPuzzleId != null || _printProgress != null;

  Set<String> get selectedPuzzleIds => _selectedPuzzleIds;

  bool get allSelected =>
      _selectedPuzzleIds.isNotEmpty &&
      _selectedPuzzleIds.length == _validPuzzleIds.length;

  bool get hasValidPuzzles => _validPuzzleIds.isNotEmpty;

  Iterable<String> get _validPuzzleIds => [
    for (final puzzle in _puzzles)
      if (puzzle.status == PuzzleStatus.valid) puzzle.id,
  ];

  List<Puzzle> get puzzles => _puzzles;

  List<UnreadablePuzzle> get unreadablePuzzles => _unreadablePuzzles;

  int get latestSchemaVersion => codec.latestSchemaVersion;

  Future<void> loadPuzzles() async {
    _puzzles = await repository.listPuzzles();
    _unreadablePuzzles = await repository.listUnreadablePuzzles();
    final validPuzzleIds = _validPuzzleIds.toSet();
    _selectedPuzzleIds = _selectedPuzzleIds.intersection(validPuzzleIds);
    notifyListeners();
  }

  Future<void> upgradePuzzle(UpgradeablePuzzle puzzle) async {
    final upgraded = codec.upgrade(puzzle);
    await repository.savePuzzle(
      upgraded.copyWith(id: generatePuzzleId(), name: puzzle.name),
    );
    await repository.deletePuzzle(puzzle.id);
    await loadPuzzles();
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

  void togglePuzzleSelected(String id) {
    if (!_validPuzzleIds.contains(id)) return;
    _selectedPuzzleIds = isSelected(id)
        ? ({..._selectedPuzzleIds}..remove(id))
        : {..._selectedPuzzleIds, id};
    notifyListeners();
  }

  void toggleAllSelected() {
    _selectedPuzzleIds = allSelected ? const {} : _validPuzzleIds.toSet();
    notifyListeners();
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

  Future<void> downloadUnreadablePuzzle(UnreadablePuzzle puzzle) =>
      fileExchange.downloadFile(
        fileName: '${puzzle.name}$_fileExtension',
        contents: puzzle.rawJson,
      );

  Future<void> printPuzzle(Puzzle puzzle) async {
    if (puzzle.status != PuzzleStatus.valid) {
      throw ArgumentError.value(puzzle, 'puzzle', 'Only valid puzzles print.');
    }
    if (printing) return;
    _printingPuzzleId = puzzle.id;
    notifyListeners();
    try {
      await printer.printPuzzle(puzzle);
    } finally {
      _printingPuzzleId = null;
      notifyListeners();
    }
  }

  Future<void> printSelected() async {
    if (printing) return;
    final puzzles = [
      for (final puzzle in _puzzles)
        if (isSelected(puzzle.id)) puzzle,
    ];
    if (puzzles.isEmpty) return;
    _printProgress = (page: 0, pageCount: 0);
    notifyListeners();
    try {
      await printer.printPuzzles(
        puzzles,
        onProgress: (progress) {
          _printProgress = progress;
          notifyListeners();
        },
      );
    } finally {
      _printProgress = null;
      notifyListeners();
    }
  }

  Future<void> uploadPuzzle() async {
    final json = await fileExchange.pickFile();
    if (json == null) return;
    // An uploaded file's ID may clash with an existing puzzle's.
    await _saveUploaded(json, generatePuzzleId());
    await loadPuzzles();
  }

  Future<void> _saveUploaded(String json, String id) async {
    switch (codec.decodeEntry(id: id, rawJson: json)) {
      case DecodedPuzzle(:final puzzle):
        return repository.savePuzzle(puzzle.copyWith(id: id));
      case DecodedUnreadablePuzzle(puzzle: final UpgradeablePuzzle upgradeable):
        _validateUpgradeable(upgradeable);
        return repository.saveUnreadablePuzzle(upgradeable.copyWith(id: id));
      case DecodedUnreadablePuzzle(
        puzzle: UnsupportedVersionPuzzle(:final schemaVersion),
      ):
        throw FormatException('Unsupported schema version $schemaVersion');
      case DecodedUnreadablePuzzle(puzzle: BrokenPuzzle(:final errorMessage)):
        throw FormatException(errorMessage);
    }
  }

  void _validateUpgradeable(UpgradeablePuzzle puzzle) {
    try {
      codec.upgrade(puzzle);
    } on FormatException {
      rethrow;
    } on Object catch (error) {
      throw FormatException(error.toString());
    }
  }
}
