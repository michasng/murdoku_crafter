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

final class PuzzleEditorController extends ChangeNotifier {
  PuzzleEditorController({
    required this.repository,
    required this.nameGenerator,
    required this.skinPicker,
    required this.solver,
    required Puzzle puzzle,
  }) : _puzzle = puzzle,
       _selectedTool = _initialToolFor(puzzle);

  final PuzzleRepository repository;

  final CharacterNameGenerator nameGenerator;

  final SkinPicker skinPicker;

  final PuzzleSolver solver;

  Puzzle _puzzle;
  VerificationReport? _verificationReport;
  SolverProgress? _verificationProgress;
  CancellationToken? _verificationToken;
  EditorTool _selectedTool;
  bool _showsExclusionMarks = false;

  Puzzle get puzzle => _puzzle;

  VerificationReport? get verificationReport => _verificationReport;

  SolverProgress? get verificationProgress => _verificationProgress;

  bool get isVerifying => _verificationToken != null;

  EditorTool get selectedTool => _selectedTool;

  static EditorTool _initialToolFor(Puzzle puzzle) {
    final firstDefinition = puzzle.roomDefinitions.firstOrNull;
    if (firstDefinition == null) return const EraserTool();
    return RoomTool(firstDefinition.id);
  }

  void changeSettings(PuzzleSettings settings) {
    final edited = _puzzle.withSettings(settings);
    if (edited == _puzzle) return;
    _puzzle = edited;
    notifyListeners();
  }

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

  bool get canAddCharacter =>
      _puzzle.characters.length < min(_puzzle.columnCount, _puzzle.rowCount);

  // Only this suspect may be removed.
  Character? get lastSuspect =>
      _puzzle.characters.where((character) => !character.isVictim).lastOrNull;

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

  // An edit or abort made while solving cancels and discards the outcome.
  Future<void> verifyPuzzle() async {
    _verificationToken?.cancel();
    final verifiedPuzzle = _puzzle;
    final token = CancellationToken();
    _verificationToken = token;
    _verificationReport = null;
    _verificationProgress = null;
    notifyListeners();
    final result = await solver(
      verifiedPuzzle,
      cancellationToken: token,
      onProgress: (progress) {
        if (!identical(_verificationToken, token) || token.cancelled) return;
        _verificationProgress = progress;
        notifyListeners();
      },
    );
    if (!identical(_verificationToken, token)) return;
    _verificationToken = null;
    _verificationProgress = null;
    if (token.cancelled ||
        result == null ||
        !identical(_puzzle, verifiedPuzzle)) {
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

  void cancelVerification() {
    final token = _verificationToken;
    if (token == null) return;
    _verificationToken = null;
    _verificationProgress = null;
    token.cancel();
    notifyListeners();
  }

  bool _differsFromDraft(Solution solution) => draftPlacements.entries.any(
    (placement) =>
        solution.positionsByCharacterId[placement.value.id] != placement.key,
  );

  Future<void> savePuzzle() => repository.savePuzzle(_puzzle);

  void selectTool(EditorTool tool) {
    _selectedTool = tool;
    notifyListeners();
  }

  String? roomDefinitionNamingReason(int id) {
    final namingCharacter = _puzzle.characters.firstWhereOrNull(
      (character) => character.clue.referencedRoomIds.contains(id),
    );
    if (namingCharacter == null) return null;
    return 'Wird im Hinweis von ${namingCharacter.name} erwähnt';
  }

  bool isRoomDefinitionDeletable(int id) =>
      _puzzle.cells.every((cell) => cell.roomDefinitionId != id) &&
      roomDefinitionNamingReason(id) == null;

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

  // Characters must not share a row or column with another character.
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

  CursorPreview cursorPreviewAt(CellPosition position) =>
      computeCursorPreview(_puzzle, _selectedTool, position);

  // Border objects only go on valid walls; a different one already there is replaced.
  void applySelectedToolAtEdge(BorderEdge edge) {
    final wouldBeBorderObjects = computeWouldBeBorderEdit(
      _puzzle,
      _selectedTool,
      edge,
    );
    if (wouldBeBorderObjects == null) return;
    _applyEdit(_puzzle.copyWith(borderObjects: wouldBeBorderObjects));
  }

  CursorPreview cursorPreviewAtEdge(BorderEdge edge) =>
      computeBorderCursorPreview(_puzzle, _selectedTool, edge);

  Map<CellPosition, Character> get draftPlacements => {
    for (final (position, cell) in _positionedCells)
      position: ?_characterWithId(cell.draftCharacterId),
  };

  bool get showsExclusionMarks => _showsExclusionMarks;

  Set<CellPosition> get exclusionMarks => _showsExclusionMarks
      ? findBlockedCells(_puzzle, draftPlacements.keys.toSet())
      : const {};

  void toggleExclusionMarks() {
    _showsExclusionMarks = !_showsExclusionMarks;
    notifyListeners();
  }

  Iterable<(CellPosition, Cell)> get _positionedCells =>
      _puzzle.positions.map((position) => (position, _puzzle.cellAt(position)));

  Character? _characterWithId(int? id) =>
      _puzzle.characters.firstWhereOrNull((character) => character.id == id);

  void _applyEdit(Puzzle editedPuzzle) {
    final token = _verificationToken;
    if (token != null) {
      _verificationToken = null;
      _verificationProgress = null;
      token.cancel();
    }
    _puzzle = editedPuzzle.copyWith(
      status: PuzzleStatus.unchecked,
      solution: () => null,
      difficulty: () => null,
    );
    _verificationReport = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _verificationToken?.cancel();
    _verificationToken = null;
    _verificationProgress = null;
    super.dispose();
  }
}
