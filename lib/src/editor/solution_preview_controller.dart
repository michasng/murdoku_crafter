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
  bool _activeRunForPreview = false;
  final Set<int> _hiddenPersonIds = {};
  Timer? _debounceTimer;
  CancellationToken? _activeToken;
  Future<SolverResult?>? _activeRun;
  SolverProgress? _progress;
  Map<int, Set<CellPosition>>? _deducedOptionsByPersonId;
  SolverResult? _result;

  bool get enabled => _enabled;

  bool get computing => _computing;

  SolverProgress? get progress => _progress;

  Map<int, Set<CellPosition>>? get deducedOptionsByPersonId =>
      _deducedOptionsByPersonId;

  SolverResult? get result => _result;

  int? candidateCountFor(int personId) {
    if (!_enabled) return null;
    return _deducedOptionsByPersonId?[personId]?.length;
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

  bool isPersonVisible(int personId) =>
      _enabled && !_hiddenPersonIds.contains(personId);

  Set<int> conflictingConditionIndices(int personId) =>
      _conditionIndicesFor(personId, (result) => result.conflictingConditions);

  Set<int> redundantConditionIndices(int personId) =>
      _conditionIndicesFor(personId, (result) => result.redundantConditions);

  Set<int> _conditionIndicesFor(
    int personId,
    Set<ConditionReference> Function(SolverResult) select,
  ) {
    final result = _result;
    if (!_enabled || _computing || result == null) return const {};
    return {
      for (final reference in select(result))
        if (reference.personId == personId) reference.conditionIndex,
    };
  }

  Map<CellPosition, Person> get placements {
    final optionsByPersonId = _deducedOptionsByPersonId;
    if (!_enabled || optionsByPersonId == null) return const {};
    return {
      for (final person in _puzzle.persons)
        if (isPersonVisible(person.id))
          if (optionsByPersonId[person.id] case final options?
              when options.length == 1)
            options.single: person,
    };
  }

  Set<CellPosition> get blockedCells {
    final placedPositions = placements.keys.toSet();
    if (placedPositions.isEmpty) return const {};
    return findBlockedCells(_puzzle, placedPositions);
  }

  Map<CellPosition, List<Person>> get candidateMarks {
    final optionsByPersonId = _deducedOptionsByPersonId;
    if (!_enabled || optionsByPersonId == null) return const {};
    final marks = <CellPosition, List<Person>>{};
    for (final person in _puzzle.persons) {
      if (!isPersonVisible(person.id)) continue;
      final options = optionsByPersonId[person.id];
      if (options == null || options.length < 2) continue;
      for (final position in options) {
        (marks[position] ??= []).add(person);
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
    final personIds = {for (final person in puzzle.persons) person.id};
    _hiddenPersonIds.removeWhere((id) => !personIds.contains(id));
    if (_enabled && _allPersonsHidden) _enabled = false;
    _resetRun();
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
      _resetRun();
      notifyListeners();
      return;
    }
    _enabled = true;
    _hiddenPersonIds.clear();
    if (_active) {
      unawaited(_startSolve(recordForPreview: true));
      return;
    }
    notifyListeners();
  }

  void togglePerson(int personId) {
    if (!_enabled) return;
    if (_hiddenPersonIds.contains(personId)) {
      _hiddenPersonIds.remove(personId);
      notifyListeners();
      return;
    }
    _hiddenPersonIds.add(personId);
    if (_allPersonsHidden) {
      _enabled = false;
      _resetRun();
    }
    notifyListeners();
  }

  Future<SolverResult?> verify() {
    if (_result != null) return Future.value(_result);
    _cancelDebounce();
    final activeRun = _activeRun;
    if (activeRun != null) return activeRun;
    return _startSolve(recordForPreview: _active && _enabled);
  }

  void cancelVerification() {
    if (_activeRunForPreview) return;
    if (_debounceTimer == null && _activeToken == null && !_computing) return;
    _cancelDebounce();
    _cancelInFlight();
    notifyListeners();
  }

  bool get _allPersonsHidden =>
      _puzzle.persons.isNotEmpty &&
      _puzzle.persons.every((person) => _hiddenPersonIds.contains(person.id));

  Future<SolverResult?> _startSolve({required bool recordForPreview}) {
    _cancelInFlight();
    final solvedPuzzle = _puzzle;
    final token = CancellationToken();
    _activeToken = token;
    _activeRunForPreview = recordForPreview;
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
            progress.deducedOptionsByPersonId != null) {
          _deducedOptionsByPersonId = progress.deducedOptionsByPersonId;
        }
        notifyListeners();
      },
    );
    if (!identical(_activeToken, token)) return null;
    _activeToken = null;
    _activeRun = null;
    _activeRunForPreview = false;
    _progress = null;
    _computing = false;
    if (token.cancelled ||
        result == null ||
        !identical(_puzzle, solvedPuzzle)) {
      notifyListeners();
      return null;
    }
    if (recordForPreview && _enabled) {
      _result = result;
      _deducedOptionsByPersonId = result.deducedOptionsByPersonId;
    }
    notifyListeners();
    return result;
  }

  void _resetRun() {
    _cancelDebounce();
    _cancelInFlight();
    _clearResults();
  }

  void _cancelDebounce() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }

  void _cancelInFlight() {
    final token = _activeToken;
    _activeToken = null;
    _activeRun = null;
    _activeRunForPreview = false;
    _progress = null;
    _computing = false;
    token?.cancel();
  }

  void _clearResults() {
    _deducedOptionsByPersonId = null;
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
