import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../persistence/index.dart';
import '../solver/index.dart';
import 'tool/index.dart';
import 'verification_report.dart';

/// Holds the puzzle being edited and the selected tool; applies edits and
/// saves the puzzle.
final class PuzzleEditorController extends ChangeNotifier {
  /// Creates a controller editing [puzzle], re-rolling persons with
  /// [nameGenerator], saving to [repository] and verifying with [solver].
  PuzzleEditorController({
    required this.repository,
    required this.nameGenerator,
    required this.solver,
    required Puzzle puzzle,
  }) : _puzzle = puzzle,
       _selectedTool = _initialToolFor(puzzle);

  /// Where the puzzle is saved.
  final PuzzleRepository repository;

  /// Picks new persons for re-rolled characters.
  final CharacterNameGenerator nameGenerator;

  /// Finds out how many solutions the puzzle has.
  final PuzzleSolver solver;

  Puzzle _puzzle;
  VerificationReport? _verificationReport;
  bool _isVerifying = false;
  EditorTool _selectedTool;
  bool _showsExclusionMarks = false;

  /// The puzzle with all edits applied.
  Puzzle get puzzle => _puzzle;

  /// The outcome of the last verification, cleared by every edit.
  VerificationReport? get verificationReport => _verificationReport;

  /// Whether a verification is running.
  bool get isVerifying => _isVerifying;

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

  /// Re-rolls the person with [characterId]: the other gender and another
  /// random name of it with the same initial.
  void rerollCharacter(int characterId) {
    final editedCharacters = [
      for (final character in _puzzle.characters)
        character.id == characterId ? _rerolled(character) : character,
    ];
    if (const ListEquality<Character>().equals(
      editedCharacters,
      _puzzle.characters,
    )) {
      return;
    }
    _applyEdit(_puzzle.copyWith(characters: editedCharacters));
  }

  Character _rerolled(Character character) {
    final person = nameGenerator.pickOtherPerson(
      character.name,
      character.gender,
    );
    return character.copyWith(name: person.name, gender: person.gender);
  }

  /// Replaces the clue of the suspect with [characterId] by [clue]; the
  /// victim's clue stays fixed, and a clue referring to the suspect itself is
  /// refused.
  void changeClue(int characterId, Clue clue) {
    if (clue.referencedCharacterIds.contains(characterId)) return;
    _applyEdit(
      _puzzle.copyWith(
        characters: [
          for (final character in _puzzle.characters)
            character.id == characterId && !character.isVictim
                ? character.copyWith(clue: clue)
                : character,
        ],
      ),
    );
  }

  /// Whether fewer than min(columns, rows) characters exist.
  bool get canAddCharacter =>
      _puzzle.characters.length < min(_puzzle.columnCount, _puzzle.rowCount);

  /// The suspect just before the victim, the only one that can be removed;
  /// null if there is no suspect.
  Character? get lastSuspect =>
      _puzzle.characters.where((character) => !character.isVictim).lastOrNull;

  /// Why the [lastSuspect] cannot be removed, or null if it can.
  String? get lastSuspectRemovalBlockReason {
    final suspect = lastSuspect;
    if (suspect == null) return null;
    final suspectCount = _puzzle.characters.where((c) => !c.isVictim).length;
    if (suspectCount == 1) return 'Mindestens ein Verdächtiger ist nötig';
    final namingCharacter = _puzzle.characters.firstWhereOrNull(
      (character) => character.clue.referencedCharacterIds.contains(suspect.id),
    );
    if (namingCharacter == null) return null;
    return 'Wird im Hinweis von ${namingCharacter.name} erwähnt';
  }

  /// Adds a suspect with a fresh ID, a random gender and name, the standard
  /// avatar and no clue just before the victim; does nothing at the maximum.
  void addCharacter() {
    if (!canAddCharacter) return;
    final characters = _puzzle.characters;
    final usedInitials = characters.map((character) => character.initial);
    final initial = suspectInitials
        .split('')
        .firstWhere(
          (candidate) => !usedInitials.contains(candidate),
          orElse: () => suspectInitials.substring(0, 1),
        );
    final person = nameGenerator.pickPerson(initial);
    final newCharacter = Character(
      id: characters.map((character) => character.id).max + 1,
      name: person.name,
      gender: person.gender,
      avatar: Avatar.standard,
      isVictim: false,
    );
    _applyEdit(
      _puzzle.copyWith(
        characters: [
          ...characters.where((character) => !character.isVictim),
          newCharacter,
          ...characters.where((character) => character.isVictim),
        ],
      ),
    );
  }

  /// Removes the [lastSuspect] and its draft placement unless
  /// [lastSuspectRemovalBlockReason] forbids it; selects the eraser if they
  /// were the selected tool.
  void removeLastSuspect() {
    final suspect = lastSuspect;
    if (suspect == null || lastSuspectRemovalBlockReason != null) return;
    if (_selectedTool == CharacterTool(suspect.id)) {
      _selectedTool = const EraserTool();
    }
    _applyEdit(
      _puzzle.copyWith(
        characters: [
          for (final character in _puzzle.characters)
            if (character.id != suspect.id) character,
        ],
        cells: [
          for (final (_, cell) in _positionedCells)
            cell.draftCharacterId == suspect.id
                ? Cell(
                    areaDefinitionId: cell.areaDefinitionId,
                    objectType: cell.objectType,
                  )
                : cell,
        ],
      ),
    );
  }

  /// Solves the puzzle, marks it valid with its unique solution or invalid,
  /// reports the outcome in [verificationReport]; an edit made meanwhile discards the outcome.
  Future<void> verifyPuzzle() async {
    final verifiedPuzzle = _puzzle;
    _isVerifying = true;
    notifyListeners();
    final result = await solver(verifiedPuzzle);
    _isVerifying = false;
    if (!identical(_puzzle, verifiedPuzzle)) {
      notifyListeners();
      return;
    }
    final uniqueSolution = result.status == SolverStatus.unique
        ? result.solutions.single
        : null;
    _puzzle = verifiedPuzzle.copyWith(
      status: uniqueSolution == null
          ? PuzzleStatus.invalid
          : PuzzleStatus.valid,
      solution: () => uniqueSolution,
      difficulty: () => uniqueSolution == null ? null : result.difficulty,
    );
    _verificationReport = VerificationReport(
      result: result,
      differsFromDraft:
          uniqueSolution != null && _differsFromDraft(uniqueSolution),
    );
    notifyListeners();
  }

  bool _differsFromDraft(Solution solution) => draftPlacements.entries.any(
    (placement) =>
        solution.positionsByCharacterId[placement.value.id] != placement.key,
  );

  /// Stores the puzzle with all edits in the repository.
  Future<void> savePuzzle() => repository.savePuzzle(_puzzle);

  /// Selects [tool] for tapping or dragging over cells.
  void selectTool(EditorTool tool) {
    _selectedTool = tool;
    notifyListeners();
  }

  /// Why the area definition with [id] cannot be deleted although no cell
  /// uses it, or null if no clue names it.
  String? areaDefinitionNamingReason(int id) {
    final namingCharacter = _puzzle.characters.firstWhereOrNull(
      (character) => character.clue.referencedAreaIds.contains(id),
    );
    if (namingCharacter == null) return null;
    return 'Wird im Hinweis von ${namingCharacter.name} erwähnt';
  }

  /// Whether no cell and no clue uses the area definition with [id], so that
  /// it can be deleted.
  bool isAreaDefinitionDeletable(int id) =>
      _puzzle.cells.every((cell) => cell.areaDefinitionId != id) &&
      areaDefinitionNamingReason(id) == null;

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

  /// Adds an area definition named [name] with [texture] and [gender] and
  /// selects it as the tool.
  void createAreaDefinition({
    required String name,
    required AreaTexture texture,
    GrammaticalGender gender = GrammaticalGender.feminine,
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
          AreaDefinition(id: id, name: name, texture: texture, gender: gender),
        ],
      ),
    );
  }

  /// Applies the selected tool to the cell at [position]; objects and
  /// characters are only placed on cells of the map, and characters only
  /// where no other character is in the same row or column.
  void applySelectedToolAt(CellPosition position) {
    final cell = _puzzle.cellAt(position);
    final editedCells = switch (_selectedTool) {
      AreaTool(:final areaDefinitionId) => _replaceCell(
        position,
        Cell(
          areaDefinitionId: areaDefinitionId,
          objectType: cell.objectType,
          draftCharacterId: cell.draftCharacterId,
        ),
      ),
      ObjectTool(:final objectType) => _placeObject(objectType, position),
      CharacterTool(:final characterId) => _placeCharacter(
        characterId,
        position,
      ),
      EraserTool() => _replaceCell(position, _eraseTopLayerOf(cell)),
    };
    if (const ListEquality<Cell>().equals(editedCells, _puzzle.cells)) return;
    _applyEdit(_puzzle.copyWith(cells: editedCells));
  }

  /// The characters placed as a draft solution, by their cell.
  Map<CellPosition, Character> get draftPlacements => {
    for (final (position, cell) in _positionedCells)
      position: ?_characterWithId(cell.draftCharacterId),
  };

  /// Whether exclusion marks are shown on cells blocked by draft placements.
  bool get showsExclusionMarks => _showsExclusionMarks;

  /// The cells showing an exclusion mark: those blocked by draft placements
  /// while [showsExclusionMarks] is on, otherwise none.
  Set<CellPosition> get exclusionMarks => _showsExclusionMarks
      ? findBlockedCells(_puzzle, draftPlacements.keys.toSet())
      : const {};

  /// Shows or hides the exclusion marks.
  void toggleExclusionMarks() {
    _showsExclusionMarks = !_showsExclusionMarks;
    notifyListeners();
  }

  Iterable<(CellPosition, Cell)> get _positionedCells =>
      _puzzle.positions.map((position) => (position, _puzzle.cellAt(position)));

  Character? _characterWithId(int? id) =>
      _puzzle.characters.firstWhereOrNull((character) => character.id == id);

  List<Cell> _replaceCell(CellPosition position, Cell cell) => [
    for (final (cellPosition, existingCell) in _positionedCells)
      cellPosition == position ? cell : existingCell,
  ];

  List<Cell> _placeObject(ObjectType objectType, CellPosition position) {
    final cell = _puzzle.cellAt(position);
    final isRefused =
        cell.isEmpty ||
        (cell.draftCharacterId != null && !objectType.isOccupiable);
    if (isRefused) return _puzzle.cells;
    return _replaceCell(
      position,
      Cell(
        areaDefinitionId: cell.areaDefinitionId,
        objectType: objectType,
        draftCharacterId: cell.draftCharacterId,
      ),
    );
  }

  List<Cell> _placeCharacter(int characterId, CellPosition position) {
    final cell = _puzzle.cellAt(position);
    final isOnUnusableCell =
        cell.isEmpty || cell.objectType?.isOccupiable == false;
    final sharesLineWithOtherCharacter = draftPlacements.entries.any(
      (placement) =>
          placement.value.id != characterId &&
          (placement.key.row == position.row ||
              placement.key.column == position.column),
    );
    if (isOnUnusableCell || sharesLineWithOtherCharacter) return _puzzle.cells;
    return [
      for (final (cellPosition, existingCell) in _positionedCells)
        Cell(
          areaDefinitionId: existingCell.areaDefinitionId,
          objectType: existingCell.objectType,
          draftCharacterId: _draftCharacterIdAfterPlacing(
            characterId,
            position,
            cellPosition,
            existingCell,
          ),
        ),
    ];
  }

  int? _draftCharacterIdAfterPlacing(
    int characterId,
    CellPosition placedPosition,
    CellPosition cellPosition,
    Cell cell,
  ) {
    if (cellPosition == placedPosition) return characterId;
    if (cell.draftCharacterId == characterId) return null;
    return cell.draftCharacterId;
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
      difficulty: () => null,
    );
    _verificationReport = null;
    notifyListeners();
  }
}
