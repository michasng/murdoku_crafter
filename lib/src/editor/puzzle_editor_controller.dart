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
import 'normalize_room_ids.dart';
import 'solution_preview_controller.dart';
import 'tool/index.dart';
import 'verification_report.dart';

final class PuzzleEditorController extends ChangeNotifier {
  PuzzleEditorController({
    required this.repository,
    required this.nameGenerator,
    required this.skinPicker,
    required this.solver,
    required Puzzle puzzle,
    SolutionPreviewController? solutionPreview,
  }) : _puzzle = puzzle,
       _savedPuzzle = puzzle,
       _selectedTool = _initialToolFor(puzzle),
       _ownsSolutionPreview = solutionPreview == null,
       solutionPreview =
           solutionPreview ??
           SolutionPreviewController(solver: solver, puzzle: puzzle) {
    this.solutionPreview.addListener(notifyListeners);
  }

  final PuzzleRepository repository;

  final CharacterNameGenerator nameGenerator;

  final SkinPicker skinPicker;

  final PuzzleSolver solver;

  final SolutionPreviewController solutionPreview;

  final bool _ownsSolutionPreview;

  Puzzle _puzzle;
  Puzzle _savedPuzzle;
  VerificationReport? _verificationReport;
  Object? _activeVerification;
  EditorTool _selectedTool;
  final Map<ObjectType, ObjectVariant> _selectedVariants = {};
  ObjectStrokeMode? _objectStrokeMode;

  Puzzle get puzzle => _puzzle;

  bool get dirty => _puzzle != _savedPuzzle;

  VerificationReport? get verificationReport => _verificationReport;

  SolverProgress? get verificationProgress =>
      isVerifying ? solutionPreview.progress : null;

  bool get isVerifying => _activeVerification != null;

  EditorTool get selectedTool => _selectedTool;

  ObjectVariant selectedVariantFor(ObjectType objectType) =>
      _selectedVariants[objectType] ?? objectType.defaultVariant;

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
    _applyEdit(
      _puzzle.copyWith(
        characters: [
          for (final character in _puzzle.characters)
            if (character.id != suspect.id) character,
        ],
      ),
    );
  }

  // An edit or abort made while solving cancels and discards the outcome.
  Future<void> verifyPuzzle() async {
    final completedResult = solutionPreview.result;
    if (completedResult != null) {
      _applyVerificationResult(_puzzle, completedResult);
      return;
    }
    final verifiedPuzzle = _puzzle;
    final verification = Object();
    _activeVerification = verification;
    _verificationReport = null;
    notifyListeners();
    final result = await solutionPreview.verify();
    if (!identical(_activeVerification, verification)) return;
    _activeVerification = null;
    if (result == null || !identical(_puzzle, verifiedPuzzle)) {
      notifyListeners();
      return;
    }
    _applyVerificationResult(verifiedPuzzle, result);
  }

  void cancelVerification() {
    if (!isVerifying) return;
    _activeVerification = null;
    solutionPreview.cancelVerification();
    notifyListeners();
  }

  void _applyVerificationResult(Puzzle verifiedPuzzle, SolverResult result) {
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
    _verificationReport = VerificationReport(result: result);
    notifyListeners();
  }

  Future<void> savePuzzle() async {
    final saved = _puzzle;
    await repository.savePuzzle(saved);
    _savedPuzzle = saved;
    notifyListeners();
  }

  void selectTool(EditorTool tool) {
    _selectedTool = tool;
    if (tool case ObjectTool(:final objectType, :final variant)) {
      _selectedVariants[objectType] = variant;
    }
    _objectStrokeMode = null;
    notifyListeners();
  }

  bool isRoomDefinitionDeletable(int id) =>
      _puzzle.cells.every((cell) => cell.roomDefinitionId != id);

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

  void applySelectedToolAt(CellPosition position) {
    final wouldBeEdit = computeWouldBeEdit(_puzzle, _selectedTool, position);
    if (wouldBeEdit.isEmpty) return;
    _applyCellEdit(wouldBeEdit);
  }

  void applySelectedToolInStrokeAt(CellPosition position) {
    final wouldBeEdit = computeWouldBeEdit(
      _puzzle,
      _selectedTool,
      position,
      objectStrokeMode: _objectStrokeMode,
    );
    if (wouldBeEdit.isEmpty) return;
    if (_objectStrokeMode == null && _selectedTool is ObjectTool) {
      _objectStrokeMode = wouldBeEdit[position]?.objectType == null
          ? ObjectStrokeMode.erase
          : ObjectStrokeMode.place;
    }
    _applyCellEdit(wouldBeEdit);
  }

  void endToolStroke() {
    _objectStrokeMode = null;
  }

  void _applyCellEdit(Map<CellPosition, Cell> wouldBeEdit) {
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

  Iterable<(CellPosition, Cell)> get _positionedCells =>
      _puzzle.positions.map((position) => (position, _puzzle.cellAt(position)));

  void _applyEdit(Puzzle editedPuzzle) {
    _activeVerification = null;
    final normalizedPuzzle = normalizeRoomIds(editedPuzzle);
    final rooms = computeRooms(normalizedPuzzle);
    _puzzle = normalizedPuzzle.copyWith(
      characters: [
        for (final character in normalizedPuzzle.characters)
          character.copyWith(clue: character.clue.withRoomsSynced(rooms)),
      ],
      status: PuzzleStatus.unchecked,
      solution: () => null,
      difficulty: () => null,
    );
    _verificationReport = null;
    solutionPreview.onPuzzleChanged(_puzzle);
  }

  @override
  void dispose() {
    _activeVerification = null;
    solutionPreview.removeListener(notifyListeners);
    if (_ownsSolutionPreview) solutionPreview.dispose();
    super.dispose();
  }
}
