import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../file_exchange/index.dart';
import '../persistence/index.dart';
import '../print/index.dart';
import 'top_level_menu_item.dart';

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

  List<PuzzleGroup> _groups = const [];

  List<TopLevelOrderEntry> _topLevelOrder = const [];

  String? _activeGroupId;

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

  List<PuzzleGroup> get groups => _groups;

  String? get activeGroupId => _activeGroupId;

  PuzzleGroup? get activeGroup {
    final id = _activeGroupId;
    if (id == null) return null;
    return _findGroup(id);
  }

  List<TopLevelMenuItem> get topLevelItems {
    final puzzlesById = {for (final puzzle in _puzzles) puzzle.id: puzzle};
    final groupsById = {for (final group in _groups) group.id: group};
    final items = <TopLevelMenuItem>[];
    for (final entry in _topLevelOrder) {
      switch (entry) {
        case PuzzleOrderEntry(:final id):
          if (puzzlesById[id] case final puzzle?) {
            items.add(PuzzleMenuItem(puzzle));
          }
        case GroupOrderEntry(:final id):
          if (groupsById[id] case final group?) {
            items.add(
              GroupMenuItem(
                group: group,
                puzzles: [
                  for (final puzzleId in group.puzzleIds)
                    ?puzzlesById[puzzleId],
                ],
              ),
            );
          }
      }
    }
    return items;
  }

  List<Puzzle> get activeGroupPuzzles {
    final group = activeGroup;
    if (group == null) return const [];
    final puzzlesById = {for (final puzzle in _puzzles) puzzle.id: puzzle};
    return [for (final id in group.puzzleIds) ?puzzlesById[id]];
  }

  List<Puzzle> get visiblePuzzles {
    if (_activeGroupId != null) return activeGroupPuzzles;
    return [
      for (final item in topLevelItems)
        if (item case PuzzleMenuItem(:final puzzle)) puzzle,
    ];
  }

  List<PuzzleGroup> get moveTargetGroups => [
    for (final group in _groups)
      if (group.id != _activeGroupId) group,
  ];

  List<UnreadablePuzzle> get unreadablePuzzles => _unreadablePuzzles;

  int get latestSchemaVersion => codec.latestSchemaVersion;

  Future<void> loadPuzzles() async {
    _puzzles = await repository.listPuzzles();
    _unreadablePuzzles = await repository.listUnreadablePuzzles();
    _groups = await repository.listGroups();
    _topLevelOrder = await repository.listTopLevelOrder();
    if (_activeGroupId != null && activeGroup == null) {
      _activeGroupId = null;
      _selectedPuzzleIds = const {};
    } else {
      _selectedPuzzleIds = _selectedPuzzleIds.intersection(_visiblePuzzleIds);
    }
    notifyListeners();
  }

  void enterGroup(String groupId) {
    if (_findGroup(groupId) == null) return;
    _activeGroupId = groupId;
    _selectedPuzzleIds = const {};
    notifyListeners();
  }

  void exitGroup() {
    _activeGroupId = null;
    _selectedPuzzleIds = const {};
    notifyListeners();
  }

  Future<void> createGroup(String name) async {
    await repository.saveGroup(PuzzleGroup(id: generatePuzzleId(), name: name));
    await loadPuzzles();
  }

  Future<void> renameGroup(String groupId, String name) async {
    final group = _findGroup(groupId);
    if (group == null) return;
    await repository.saveGroup(group.copyWith(name: name));
    await loadPuzzles();
  }

  Future<void> deleteGroup(String groupId) async {
    await repository.deleteGroup(groupId);
    if (_activeGroupId == groupId) {
      _activeGroupId = null;
      _selectedPuzzleIds = const {};
    }
    await loadPuzzles();
  }

  Future<void> movePuzzlesToGroup(
    Iterable<String> puzzleIds,
    String targetGroupId,
  ) async {
    final targetGroup = _findGroup(targetGroupId);
    if (targetGroup == null) return;
    final orderedIds = _orderInCurrentView(puzzleIds);
    if (orderedIds.isEmpty) return;
    final movedSet = orderedIds.toSet();
    final updatedPuzzleIds = [
      for (final id in targetGroup.puzzleIds)
        if (!movedSet.contains(id)) id,
      ...orderedIds,
    ];
    await repository.saveGroup(
      targetGroup.copyWith(puzzleIds: updatedPuzzleIds),
    );
    _selectedPuzzleIds = _selectedPuzzleIds.difference(movedSet);
    await loadPuzzles();
  }

  Future<void> ungroupPuzzles(Iterable<String> puzzleIds) async {
    final groupedPuzzleIds = {for (final group in _groups) ...group.puzzleIds};
    final orderedIds = [
      for (final id in _orderInCurrentView(puzzleIds))
        if (groupedPuzzleIds.contains(id)) id,
    ];
    if (orderedIds.isEmpty) return;
    final ungroupedSet = orderedIds.toSet();
    for (final group in _groups) {
      if (!group.puzzleIds.any(ungroupedSet.contains)) continue;
      await repository.saveGroup(
        group.copyWith(
          puzzleIds: [
            for (final id in group.puzzleIds)
              if (!ungroupedSet.contains(id)) id,
          ],
        ),
      );
    }
    await repository.saveTopLevelOrder([
      for (final entry in _topLevelOrder)
        if (entry is! PuzzleOrderEntry || !ungroupedSet.contains(entry.id))
          entry,
      for (final id in orderedIds) PuzzleOrderEntry(id),
    ]);
    _selectedPuzzleIds = _selectedPuzzleIds.difference(ungroupedSet);
    await loadPuzzles();
  }

  Future<void> moveTopLevelItem({
    required int oldIndex,
    required int newIndex,
  }) async {
    final reordered = [..._topLevelOrder];
    reordered.insert(newIndex, reordered.removeAt(oldIndex));
    _topLevelOrder = reordered;
    notifyListeners();
    await repository.saveTopLevelOrder(reordered);
  }

  Future<void> moveGroupPuzzle({
    required int oldIndex,
    required int newIndex,
  }) async {
    final group = activeGroup;
    if (group == null) return;
    final reorderedIds = [...group.puzzleIds];
    reorderedIds.insert(newIndex, reorderedIds.removeAt(oldIndex));
    final updatedGroup = group.copyWith(puzzleIds: reorderedIds);
    _groups = [
      for (final existing in _groups)
        existing.id == group.id ? updatedGroup : existing,
    ];
    notifyListeners();
    await repository.saveGroup(updatedGroup);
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
    if (activeGroup case final group?) {
      await repository.saveGroup(
        group.copyWith(puzzleIds: [...group.puzzleIds, puzzle.id]),
      );
    }
    await loadPuzzles();
  }

  Future<void> duplicatePuzzle(Puzzle puzzle) async {
    final copyId = generatePuzzleId();
    final copy = puzzle.copyWith(
      id: copyId,
      name: _duplicateNameFor(puzzle.name),
    );
    await repository.savePuzzle(copy);
    if (_findGroupContaining(puzzle.id) case final group?) {
      final index = group.puzzleIds.indexOf(puzzle.id);
      final updatedIds = [...group.puzzleIds]..insert(index + 1, copyId);
      await repository.saveGroup(group.copyWith(puzzleIds: updatedIds));
    } else {
      final updatedOrder = [
        for (final entry in _topLevelOrder)
          if (entry is! PuzzleOrderEntry || entry.id != copyId) entry,
      ];
      final originalIndex = updatedOrder.indexOf(PuzzleOrderEntry(puzzle.id));
      final insertIndex = originalIndex == -1
          ? updatedOrder.length
          : originalIndex + 1;
      updatedOrder.insert(insertIndex, PuzzleOrderEntry(copyId));
      await repository.saveTopLevelOrder(updatedOrder);
    }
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
    final reorderedTopLevel = [
      for (final puzzle in reordered) PuzzleOrderEntry(puzzle.id),
    ];
    if (_groups.isEmpty) _topLevelOrder = reorderedTopLevel;
    notifyListeners();
    await repository.savePuzzleOrder([
      for (final puzzle in reordered) puzzle.id,
    ]);
    if (_groups.isEmpty) await repository.saveTopLevelOrder(reorderedTopLevel);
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
        await repository.savePuzzle(puzzle.copyWith(id: id));
        if (activeGroup case final group?) {
          await repository.saveGroup(
            group.copyWith(puzzleIds: [...group.puzzleIds, id]),
          );
        }
      case DecodedUnreadablePuzzle(puzzle: final UpgradeablePuzzle upgradeable):
        _validateUpgradeable(upgradeable);
        await repository.saveUnreadablePuzzle(upgradeable.copyWith(id: id));
      case DecodedUnreadablePuzzle(
        puzzle: UnsupportedVersionPuzzle(:final schemaVersion),
      ):
        throw FormatException('Unsupported schema version $schemaVersion');
      case DecodedUnreadablePuzzle(puzzle: BrokenPuzzle(:final errorMessage)):
        throw FormatException(errorMessage);
    }
  }

  String _duplicateNameFor(String originalName) {
    final existingNames = {for (final puzzle in _puzzles) puzzle.name};
    final firstCandidate = '$originalName (Kopie)';
    if (!existingNames.contains(firstCandidate)) return firstCandidate;
    var suffix = 2;
    while (existingNames.contains('$originalName (Kopie $suffix)')) {
      suffix++;
    }
    return '$originalName (Kopie $suffix)';
  }

  PuzzleGroup? _findGroupContaining(String puzzleId) {
    for (final group in _groups) {
      if (group.puzzleIds.contains(puzzleId)) return group;
    }
    return null;
  }

  List<String> _orderInCurrentView(Iterable<String> puzzleIds) {
    final requested = puzzleIds.toSet();
    final ordered = [
      for (final puzzle in visiblePuzzles)
        if (requested.contains(puzzle.id)) puzzle.id,
    ];
    final seen = ordered.toSet();
    for (final id in puzzleIds) {
      if (seen.add(id)) ordered.add(id);
    }
    return ordered;
  }

  PuzzleGroup? _findGroup(String id) {
    for (final group in _groups) {
      if (group.id == id) return group;
    }
    return null;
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
