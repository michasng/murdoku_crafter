import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../map/index.dart';
import '../persistence/index.dart';
import '../solver/index.dart';
import 'compute_border_cursor_preview.dart';
import 'compute_cursor_preview.dart';
import 'compute_would_be_border_edit.dart';
import 'compute_would_be_edit.dart';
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
    required this.skinPicker,
    required this.solver,
    required Puzzle puzzle,
  }) : _puzzle = puzzle,
       _selectedTool = _initialToolFor(puzzle);

  /// Where the puzzle is saved.
  final PuzzleRepository repository;

  /// Picks new persons for re-rolled characters.
  final CharacterNameGenerator nameGenerator;

  /// Picks the skins of new suspects.
  final SkinPicker skinPicker;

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
    final firstDefinition = puzzle.roomDefinitions.firstOrNull;
    if (firstDefinition == null) return const EraserTool();
    return RoomTool(firstDefinition.id);
  }

  /// Renames the puzzle to [name].
  void renamePuzzle(String name) {
    if (name == _puzzle.name) return;
    _applyEdit(_puzzle.copyWith(name: name));
  }

  /// Replaces the person with the ID of [edited] by [edited]; does nothing if
  /// that changes nothing.
  void changeCharacter(Character edited) {
    final editedCharacters = [
      for (final character in _puzzle.characters)
        character.id == edited.id ? edited : character,
    ];
    if (const ListEquality<Character>().equals(
      editedCharacters,
      _puzzle.characters,
    )) {
      return;
    }
    _applyEdit(_puzzle.copyWith(characters: editedCharacters));
  }

  /// [character] re-rolled, without changing the puzzle: the other gender,
  /// another random name of it with the same initial and a random skin, unused
  /// by the other persons if possible.
  Character rerolledCharacter(Character character) {
    final person = nameGenerator.pickOtherPerson(
      character.name,
      character.gender,
    );
    final skin = skinPicker.pick(
      unavailable: [
        for (final other in _puzzle.characters)
          if (other.id != character.id) other.skin,
      ],
    );
    return character.copyWith(
      name: person.name,
      gender: person.gender,
      skin: skin,
    );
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

  /// Adds a suspect with a fresh ID, a random gender and name, a
  /// random skin, unused if possible, and no clue just before the victim; does
  /// nothing at the maximum.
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
      skin: skinPicker.pick(
        unavailable: characters.map((character) => character.skin),
      ),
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
                    roomDefinitionId: cell.roomDefinitionId,
                    objectType: cell.objectType,
                    objectVariant: cell.objectVariant,
                    objectOrientation: cell.objectOrientation,
                    objectPartIndex: cell.objectPartIndex,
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

  /// Why the room definition with [id] cannot be deleted although no cell
  /// uses it, or null if no clue names it.
  String? roomDefinitionNamingReason(int id) {
    final namingCharacter = _puzzle.characters.firstWhereOrNull(
      (character) => character.clue.referencedRoomIds.contains(id),
    );
    if (namingCharacter == null) return null;
    return 'Wird im Hinweis von ${namingCharacter.name} erwähnt';
  }

  /// Whether no cell and no clue uses the room definition with [id], so that
  /// it can be deleted.
  bool isRoomDefinitionDeletable(int id) =>
      _puzzle.cells.every((cell) => cell.roomDefinitionId != id) &&
      roomDefinitionNamingReason(id) == null;

  /// Removes the room definition with [id] unless a cell uses it; selects the
  /// eraser if it was the selected tool.
  void deleteRoomDefinition(int id) {
    if (!isRoomDefinitionDeletable(id)) return;
    if (_selectedTool == RoomTool(id)) _selectedTool = const EraserTool();
    _applyEdit(
      _puzzle.copyWith(
        roomDefinitions: [
          for (final definition in _puzzle.roomDefinitions)
            if (definition.id != id) definition,
        ],
      ),
    );
  }

  /// Replaces name, [texture] and [gender] of the room definition with [id].
  void updateRoomDefinition(
    int id, {
    required String name,
    required RoomTexture texture,
    required GrammaticalGender gender,
  }) {
    final renamed = RoomDefinition(
      id: id,
      name: name,
      texture: texture,
      gender: gender,
    );
    _applyEdit(
      _puzzle.copyWith(
        roomDefinitions: [
          for (final definition in _puzzle.roomDefinitions)
            definition.id == id ? renamed : definition,
        ],
        characters: [
          for (final character in _puzzle.characters)
            character.copyWith(clue: character.clue.withRoomRenamed(renamed)),
        ],
      ),
    );
  }

  /// Adds a room definition named [name] with [texture] and [gender] and
  /// selects it as the tool.
  void createRoomDefinition({
    required String name,
    required RoomTexture texture,
    GrammaticalGender gender = GrammaticalGender.feminine,
  }) {
    final highestId = _puzzle.roomDefinitions
        .map((definition) => definition.id)
        .maxOrNull;
    final id = highestId == null ? 0 : highestId + 1;
    _selectedTool = RoomTool(id);
    _applyEdit(
      _puzzle.copyWith(
        roomDefinitions: [
          ..._puzzle.roomDefinitions,
          RoomDefinition(id: id, name: name, texture: texture, gender: gender),
        ],
      ),
    );
  }

  /// Applies the selected tool to the cell at [position]; objects and
  /// characters are only placed on cells of the map, and characters only
  /// where no other character is in the same row or column.
  void applySelectedToolAt(CellPosition position) {
    final wouldBeEdit = computeWouldBeEdit(_puzzle, _selectedTool, position);
    if (wouldBeEdit.isEmpty) return;
    _applyEdit(
      _puzzle.copyWith(
        cells: [
          for (final (cellPosition, cell) in _positionedCells)
            wouldBeEdit[cellPosition] ?? cell,
        ],
      ),
    );
  }

  /// What a click at [position] with the selected tool would add or
  /// remove, for the cursor preview; [CursorPreview.none] when the click
  /// would change nothing.
  CursorPreview cursorPreviewAt(CellPosition position) =>
      computeCursorPreview(_puzzle, _selectedTool, position);

  /// Applies the selected tool to the border [edge]; border objects are only
  /// placed on valid walls (replacing any different border object already
  /// there), and the eraser removes any border object on [edge].
  void applySelectedToolAtEdge(BorderEdge edge) {
    final wouldBeBorderObjects = computeWouldBeBorderEdit(
      _puzzle,
      _selectedTool,
      edge,
    );
    if (wouldBeBorderObjects == null) return;
    _applyEdit(_puzzle.copyWith(borderObjects: wouldBeBorderObjects));
  }

  /// What a click at border [edge] with the selected tool would add or
  /// remove, for the cursor preview; [CursorPreview.none] when the click
  /// would change nothing.
  CursorPreview cursorPreviewAtEdge(BorderEdge edge) =>
      computeBorderCursorPreview(_puzzle, _selectedTool, edge);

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
