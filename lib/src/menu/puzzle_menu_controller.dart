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

  PrintProgress? _printProgress;

  Set<String> _selectedPuzzleIds = const {};

  bool isSelected(String id) => _selectedPuzzleIds.contains(id);

  PrintProgress? get printProgress => _printProgress;

  bool get printing => _printProgress != null;

  Set<String> get selectedPuzzleIds => _selectedPuzzleIds;

  List<Puzzle> get selectedPuzzles => [
    for (final puzzle in visiblePuzzles)
      if (isSelected(puzzle.id)) puzzle,
  ];

  bool get allSelected =>
      _selectedPuzzleIds.isNotEmpty &&
      _selectedPuzzleIds.length == visiblePuzzles.length;

  bool get printable =>
      selectedPuzzles.isNotEmpty &&
      selectedPuzzles.every((puzzle) => puzzle.status == PuzzleStatus.valid);

  Set<String> get _visiblePuzzleIds => {
    for (final puzzle in visiblePuzzles) puzzle.id,
  };

  List<Puzzle> get puzzles => _puzzles;

  List<Puzzle> get visiblePuzzles => _puzzles;

  List<UnreadablePuzzle> get unreadablePuzzles => _unreadablePuzzles;

  int get latestSchemaVersion => codec.latestSchemaVersion;

  Future<void> loadPuzzles() async {
    _puzzles = await repository.listPuzzles();
    _unreadablePuzzles = await repository.listUnreadablePuzzles();
    _selectedPuzzleIds = _selectedPuzzleIds.intersection(_visiblePuzzleIds);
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
    if (!_visiblePuzzleIds.contains(id)) return;
    _selectedPuzzleIds = isSelected(id)
        ? ({..._selectedPuzzleIds}..remove(id))
        : {..._selectedPuzzleIds, id};
    notifyListeners();
  }

  void toggleAllSelected() {
    _selectedPuzzleIds = allSelected ? const {} : _visiblePuzzleIds;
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

  Future<void> printSelected({
    PrintHorizontalMargins horizontalMargins =
        PrintHorizontalMargins.defaultMargins,
  }) async {
    if (printing || !printable) return;
    final puzzles = selectedPuzzles;
    _printProgress = (page: 0, pageCount: 0);
    notifyListeners();
    try {
      await printer.printPuzzles(
        puzzles,
        horizontalMargins: horizontalMargins,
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
