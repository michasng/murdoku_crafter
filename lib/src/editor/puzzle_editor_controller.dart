import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../persistence/index.dart';
import 'tool/index.dart';

/// Holds the puzzle being edited and the selected tool; applies edits and
/// saves the puzzle.
final class PuzzleEditorController extends ChangeNotifier {
  /// Creates a controller editing [puzzle], re-rolling names with
  /// [nameGenerator] and saving to [repository].
  PuzzleEditorController({
    required this.repository,
    required this.nameGenerator,
    required Puzzle puzzle,
  }) : _puzzle = puzzle,
       _selectedTool = _initialToolFor(puzzle);

  /// Where the puzzle is saved.
  final PuzzleRepository repository;

  /// Picks new names for re-rolled characters.
  final CharacterNameGenerator nameGenerator;

  Puzzle _puzzle;
  EditorTool _selectedTool;

  /// The puzzle with all edits applied.
  Puzzle get puzzle => _puzzle;

  /// What tapping or dragging over a cell does.
  EditorTool get selectedTool => _selectedTool;

  static EditorTool _initialToolFor(Puzzle puzzle) {
    final firstDefinition = puzzle.areaDefinitions.firstOrNull;
    if (firstDefinition == null) return const EraserTool();
    return AreaTool(firstDefinition.id);
  }

  /// Renames the puzzle to [name].
  void renamePuzzle(String name) {
    if (name == _puzzle.name) return;
    _applyEdit(_puzzle.copyWith(name: name));
  }

  /// Renames the character with [characterId] to another random name with
  /// the same initial.
  void rerollCharacterName(int characterId) {
    _applyEdit(
      _puzzle.copyWith(
        characters: [
          for (final character in _puzzle.characters)
            character.id == characterId
                ? character.copyWith(
                    name: nameGenerator.pickOtherName(character.name),
                  )
                : character,
        ],
      ),
    );
  }

  /// Stores the puzzle with all edits in the repository.
  Future<void> savePuzzle() => repository.savePuzzle(_puzzle);

  /// Selects [tool] for tapping or dragging over cells.
  void selectTool(EditorTool tool) {
    _selectedTool = tool;
    notifyListeners();
  }

  /// Whether no cell uses the area definition with [id], so that it can be
  /// deleted.
  bool isAreaDefinitionDeletable(int id) =>
      _puzzle.cells.every((cell) => cell.areaDefinitionId != id);

  /// Removes the area definition with [id] unless a cell uses it; selects the
  /// eraser if it was the selected tool.
  void deleteAreaDefinition(int id) {
    if (!isAreaDefinitionDeletable(id)) return;
    if (_selectedTool == AreaTool(id)) _selectedTool = const EraserTool();
    _applyEdit(
      _puzzle.copyWith(
        areaDefinitions: [
          for (final definition in _puzzle.areaDefinitions)
            if (definition.id != id) definition,
        ],
      ),
    );
  }

  /// Adds an area definition named [name] with [texture] and selects it as
  /// the tool.
  void createAreaDefinition({
    required String name,
    required AreaTexture texture,
  }) {
    final highestId = _puzzle.areaDefinitions
        .map((definition) => definition.id)
        .maxOrNull;
    final id = highestId == null ? 0 : highestId + 1;
    _selectedTool = AreaTool(id);
    _applyEdit(
      _puzzle.copyWith(
        areaDefinitions: [
          ..._puzzle.areaDefinitions,
          AreaDefinition(id: id, name: name, texture: texture),
        ],
      ),
    );
  }

  /// Applies the selected tool to the cell at [position].
  void applySelectedToolAt(CellPosition position) {
    final cell = _puzzle.cellAt(position);
    final editedCell = switch (_selectedTool) {
      AreaTool(:final areaDefinitionId) => Cell(
        areaDefinitionId: areaDefinitionId,
        objectType: cell.objectType,
        draftCharacterId: cell.draftCharacterId,
      ),
      EraserTool() => _eraseTopLayerOf(cell),
    };
    if (editedCell == cell) return;
    final cells = [..._puzzle.cells];
    cells[position.row * _puzzle.columnCount + position.column] = editedCell;
    _applyEdit(_puzzle.copyWith(cells: cells));
  }

  Cell _eraseTopLayerOf(Cell cell) {
    if (cell.draftCharacterId != null) {
      return Cell(
        areaDefinitionId: cell.areaDefinitionId,
        objectType: cell.objectType,
      );
    }
    if (cell.objectType != null) {
      return Cell(areaDefinitionId: cell.areaDefinitionId);
    }
    return Cell.empty;
  }

  void _applyEdit(Puzzle editedPuzzle) {
    _puzzle = editedPuzzle.copyWith(
      status: PuzzleStatus.unchecked,
      solution: () => null,
    );
    notifyListeners();
  }
}
