import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../solver/index.dart';

const defaultSolutionPreviewDebounceDelay = Duration(milliseconds: 250);

final class SolutionPreviewController extends ChangeNotifier {
  SolutionPreviewController({
    required this._solver,
    required this._puzzle,
    this._debounceDelay = defaultSolutionPreviewDebounceDelay,
    this._createTimer = Timer.new,
  });

  final PuzzleSolver _solver;

  final Duration _debounceDelay;

  final Timer Function(Duration, void Function()) _createTimer;

  Puzzle _puzzle;
  bool _enabled = true;
  bool _active = false;
  bool _computing = false;
  final Set<int> _hiddenCharacterIds = {};
  Timer? _debounceTimer;
  CancellationToken? _activeToken;
  Future<SolverResult?>? _activeRun;
  SolverProgress? _progress;
  Map<int, Set<CellPosition>>? _deducedOptionsByCharacterId;
  SolverResult? _result;

  bool get enabled => _enabled;

  bool get computing => _computing;

  SolverProgress? get progress => _progress;

  Map<int, Set<CellPosition>>? get deducedOptionsByCharacterId =>
      _deducedOptionsByCharacterId;

  SolverResult? get result => _result;

  int? candidateCountFor(int characterId) {
    if (!_enabled) return null;
    return _deducedOptionsByCharacterId?[characterId]?.length;
  }

  int? get murdererId {
    final result = _result;
    if (!_enabled || result == null || result.status != SolverStatus.unique) {
      return null;
    }
    final solution = result.solutions.singleOrNull;
    if (solution == null) return null;
    return findMurderer(_puzzle, solution)?.id;
  }

  bool isCharacterVisible(int characterId) =>
      _enabled && !_hiddenCharacterIds.contains(characterId);

  Set<int> conflictingConditionIndices(int characterId) =>
      _conditionIndicesFor(characterId, (result) => result.conflictingConditions);

  Set<int> redundantConditionIndices(int characterId) =>
      _conditionIndicesFor(characterId, (result) => result.redundantConditions);

  Set<int> _conditionIndicesFor(
    int characterId,
    Set<ConditionReference> Function(SolverResult) select,
  ) {
    final result = _result;
    if (!_enabled || _computing || result == null) return const {};
    return {
      for (final reference in select(result))
        if (reference.characterId == characterId) reference.conditionIndex,
    };
  }

  Map<CellPosition, Character> get placements {
    final optionsByCharacterId = _deducedOptionsByCharacterId;
    if (!_enabled || optionsByCharacterId == null) return const {};
    return {
      for (final character in _puzzle.characters)
        if (isCharacterVisible(character.id))
          if (optionsByCharacterId[character.id] case final options?
              when options.length == 1)
            options.single: character,
    };
  }

  Set<CellPosition> get blockedCells {
    final placedPositions = placements.keys.toSet();
    if (placedPositions.isEmpty) return const {};
    return findBlockedCells(_puzzle, placedPositions);
  }

  Map<CellPosition, List<Character>> get candidateMarks {
    final optionsByCharacterId = _deducedOptionsByCharacterId;
    if (!_enabled || optionsByCharacterId == null) return const {};
    final marks = <CellPosition, List<Character>>{};
    for (final character in _puzzle.characters) {
      if (!isCharacterVisible(character.id)) continue;
      final options = optionsByCharacterId[character.id];
      if (options == null || options.length < 2) continue;
      for (final position in options) {
        (marks[position] ??= []).add(character);
      }
    }
    return marks;
  }

  void start() {
    _active = true;
    if (!_enabled || _result != null || _activeRun != null) return;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    unawaited(_startSolve(recordForPreview: true));
  }

  void stop() {
    _active = false;
    _cancelDebounce();
    _cancelInFlight();
  }

  void onPuzzleChanged(Puzzle puzzle) {
    _puzzle = puzzle;
    final characterIds = {for (final character in puzzle.characters) character.id};
    _hiddenCharacterIds.removeWhere((id) => !characterIds.contains(id));
    if (_enabled && _allCharactersHidden) _enabled = false;
    _cancelDebounce();
    _cancelInFlight();
    _clearResults();
    if (_active && _enabled) {
      _computing = true;
      _debounceTimer = _createTimer(_debounceDelay, () {
        _debounceTimer = null;
        if (!_active || !_enabled) return;
        unawaited(_startSolve(recordForPreview: true));
      });
    }
    notifyListeners();
  }

  void toggleEnabled() {
    if (_enabled) {
      _enabled = false;
      _cancelDebounce();
      _cancelInFlight();
      _clearResults();
      notifyListeners();
      return;
    }
    _enabled = true;
    _hiddenCharacterIds.clear();
    if (_active) {
      unawaited(_startSolve(recordForPreview: true));
      return;
    }
    notifyListeners();
  }

  void toggleCharacter(int characterId) {
    if (!_enabled) {
      _enabled = true;
      _hiddenCharacterIds
        ..clear()
        ..addAll(
          _puzzle.characters
              .where((character) => character.id != characterId)
              .map((character) => character.id),
        );
      if (_active) {
        unawaited(_startSolve(recordForPreview: true));
        return;
      }
      notifyListeners();
      return;
    }
    if (_hiddenCharacterIds.contains(characterId)) {
      _hiddenCharacterIds.remove(characterId);
      notifyListeners();
      return;
    }
    _hiddenCharacterIds.add(characterId);
    if (_allCharactersHidden) {
      _enabled = false;
      _cancelDebounce();
      _cancelInFlight();
      _clearResults();
    }
    notifyListeners();
  }

  Future<SolverResult?> verify() {
    if (_result != null) return Future.value(_result);
    _cancelDebounce();
    final activeRun = _activeRun;
    if (activeRun != null) return activeRun;
    return _startSolve(recordForPreview: _enabled);
  }

  void cancelActiveRun() {
    if (_debounceTimer == null && _activeToken == null && !_computing) return;
    _cancelDebounce();
    _cancelInFlight();
    notifyListeners();
  }

  bool get _allCharactersHidden =>
      _puzzle.characters.isNotEmpty &&
      _puzzle.characters.every(
        (character) => _hiddenCharacterIds.contains(character.id),
      );

  Future<SolverResult?> _startSolve({required bool recordForPreview}) {
    _cancelInFlight();
    final solvedPuzzle = _puzzle;
    final token = CancellationToken();
    _activeToken = token;
    _progress = null;
    if (recordForPreview) _computing = true;
    notifyListeners();
    final run = _runSolve(
      solvedPuzzle,
      token,
      recordForPreview: recordForPreview,
    );
    _activeRun = run;
    return run;
  }

  Future<SolverResult?> _runSolve(
    Puzzle solvedPuzzle,
    CancellationToken token, {
    required bool recordForPreview,
  }) async {
    final result = await _solver(
      solvedPuzzle,
      cancellationToken: token,
      onProgress: (progress) {
        if (!identical(_activeToken, token) || token.cancelled) return;
        _progress = progress;
        if (recordForPreview &&
            _enabled &&
            progress.deducedOptionsByCharacterId != null) {
          _deducedOptionsByCharacterId = progress.deducedOptionsByCharacterId;
        }
        notifyListeners();
      },
    );
    if (!identical(_activeToken, token)) return null;
    _activeToken = null;
    _activeRun = null;
    _progress = null;
    _computing = false;
    if (token.cancelled || result == null || !identical(_puzzle, solvedPuzzle)) {
      notifyListeners();
      return null;
    }
    if (recordForPreview && _enabled) {
      _result = result;
      _deducedOptionsByCharacterId = result.deducedOptionsByCharacterId;
    }
    notifyListeners();
    return result;
  }

  void _cancelDebounce() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }

  void _cancelInFlight() {
    final token = _activeToken;
    _activeToken = null;
    _activeRun = null;
    _progress = null;
    _computing = false;
    token?.cancel();
  }

  void _clearResults() {
    _deducedOptionsByCharacterId = null;
    _result = null;
  }

  @override
  void dispose() {
    _active = false;
    _cancelDebounce();
    _cancelInFlight();
    super.dispose();
  }
}
