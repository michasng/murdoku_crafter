import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

import '../create_test_puzzle.dart';
import '../solver/puzzle_solver_stub.dart';

final _blockedByTopLeft = {
  const CellPosition(column: 1, row: 0),
  const CellPosition(column: 2, row: 0),
  const CellPosition(column: 3, row: 0),
  const CellPosition(column: 0, row: 1),
  const CellPosition(column: 0, row: 2),
  const CellPosition(column: 0, row: 3),
};

final class _FakeTimer implements Timer {
  _FakeTimer({required this.firesAt, required this.callback});

  final Duration firesAt;

  final void Function() callback;

  bool _active = true;

  @override
  bool get isActive => _active;

  @override
  int get tick => _active ? 0 : 1;

  @override
  void cancel() => _active = false;

  void fire() {
    if (!_active) return;
    _active = false;
    callback();
  }
}

final class _FakeClock {
  Duration _elapsed = Duration.zero;
  final List<_FakeTimer> _timers = [];

  Timer createTimer(Duration delay, void Function() callback) {
    final timer = _FakeTimer(firesAt: _elapsed + delay, callback: callback);
    _timers.add(timer);
    return timer;
  }

  void elapse(Duration duration) {
    _elapsed += duration;
    final due = [
      for (final timer in _timers)
        if (timer.isActive && timer.firesAt <= _elapsed) timer,
    ];
    for (final timer in due) {
      timer.fire();
    }
  }
}

Future<void> _waitUntilSolved(SolutionPreviewController preview) {
  if (!preview.computing) return Future.value();
  final completer = Completer<void>();
  void listener() {
    if (preview.computing) return;
    preview.removeListener(listener);
    if (!completer.isCompleted) completer.complete();
  }

  preview.addListener(listener);
  return completer.future;
}

void main() {
  group('SolutionPreviewController', () {
    const topLeft = CellPosition(column: 0, row: 0);
    const middle = CellPosition(column: 1, row: 1);
    const bottomRight = CellPosition(column: 2, row: 2);
    const debounceDelay = Duration(milliseconds: 250);
    late Puzzle puzzle;
    late PuzzleSolverStub solver;
    late _FakeClock clock;
    late SolutionPreviewController preview;

    setUp(() {
      puzzle = createTestPuzzle(id: '1', name: 'Villa');
      solver = PuzzleSolverStub();
      clock = _FakeClock();
      preview = SolutionPreviewController(
        solver: solver.solve,
        puzzle: puzzle,
        debounceDelay: debounceDelay,
        createTimer: clock.createTimer,
      );
    });

    tearDown(() => preview.dispose());

    test('starts enabled with all persons visible and empty overlays', () {
      expect(preview.enabled, isTrue);
      expect(preview.computing, isFalse);
      expect(preview.deducedOptionsByCharacterId, isNull);
      expect(preview.result, isNull);
      expect(preview.placements, isEmpty);
      expect(preview.blockedCells, isEmpty);
      expect(preview.candidateMarks, isEmpty);
      for (final character in puzzle.characters) {
        expect(preview.isCharacterVisible(character.id), isTrue);
      }
    });

    group('when started', () {
      test(
        'solves immediately and maps single-cell deductions to placements '
        'with blocked cells and multi-cell deductions to candidate marks',
        () async {
          final [first, second, third, ..._] = puzzle.characters;
          solver.result = SolverResult(
            status: SolverStatus.unique,
            solutions: [
              Solution({
                first.id: topLeft,
                second.id: middle,
                third.id: bottomRight,
              }),
            ],
            steps: const [],
            deducedOptionsByCharacterId: {
              first.id: {topLeft},
              second.id: {middle, bottomRight},
              third.id: const {},
            },
          );

          preview.start();
          await _waitUntilSolved(preview);

          expect(preview.computing, isFalse);
          expect(preview.result, solver.result);
          expect(preview.placements, {topLeft: first});
          expect(preview.blockedCells, _blockedByTopLeft);
          expect(preview.candidateMarks, {
            middle: [second],
            bottomRight: [second],
          });
        },
      );

      test('surfaces deduction snapshot from progress before full solve '
          'completes', () async {
        final [first, second, ..._] = puzzle.characters;
        final pendingResult = solver.pendingResult = Completer();
        final deducedOptions = {
          first.id: {topLeft},
          second.id: {middle, bottomRight},
        };

        preview.start();
        solver.progressCallbacks.single?.call(
          SolverProgress(
            phase: SolverPhase.searching,
            positionsByCharacterId: {first.id: topLeft},
            deducedOptionsByCharacterId: deducedOptions,
          ),
        );

        expect(preview.computing, isTrue);
        expect(preview.result, isNull);
        expect(preview.deducedOptionsByCharacterId, deducedOptions);
        expect(preview.placements, {topLeft: first});
        expect(preview.blockedCells, _blockedByTopLeft);
        expect(preview.candidateMarks, {
          middle: [second],
          bottomRight: [second],
        });

        final finalResult = SolverResult(
          status: SolverStatus.multiple,
          solutions: const [],
          steps: const [],
          deducedOptionsByCharacterId: deducedOptions,
        );
        pendingResult.complete(finalResult);
        await _waitUntilSolved(preview);

        expect(preview.computing, isFalse);
        expect(preview.result, finalResult);
      });
    });

    group('when the puzzle is edited', () {
      test('clears stale results immediately and debounces background '
          'solving', () async {
        final [first, ..._] = puzzle.characters;
        solver.result = SolverResult(
          status: SolverStatus.unique,
          solutions: [
            Solution({first.id: topLeft}),
          ],
          steps: const [],
          deducedOptionsByCharacterId: {
            first.id: {topLeft},
          },
        );
        preview.start();
        await _waitUntilSolved(preview);
        expect(preview.placements, {topLeft: first});

        final edited = puzzle.copyWith(name: 'Schloss');
        preview.onPuzzleChanged(edited);

        expect(preview.computing, isTrue);
        expect(preview.result, isNull);
        expect(preview.deducedOptionsByCharacterId, isNull);
        expect(preview.placements, isEmpty);
        expect(preview.blockedCells, isEmpty);
        expect(preview.candidateMarks, isEmpty);
        expect(solver.solvedPuzzles, [puzzle]);

        clock.elapse(debounceDelay - const Duration(milliseconds: 1));
        expect(solver.solvedPuzzles, [puzzle]);

        clock.elapse(const Duration(milliseconds: 1));
        await _waitUntilSolved(preview);
        expect(solver.solvedPuzzles, [puzzle, edited]);
        expect(preview.computing, isFalse);
        expect(preview.result, solver.result);
      });

      test('resets debounce on rapid edits and solves only the latest '
          'puzzle', () async {
        preview.start();
        await _waitUntilSolved(preview);
        solver.solvedPuzzles.clear();

        final firstEdit = puzzle.copyWith(name: 'Edit 1');
        final secondEdit = puzzle.copyWith(name: 'Edit 2');
        preview.onPuzzleChanged(firstEdit);
        clock.elapse(const Duration(milliseconds: 150));
        preview.onPuzzleChanged(secondEdit);
        clock.elapse(const Duration(milliseconds: 150));
        expect(solver.solvedPuzzles, isEmpty);

        clock.elapse(const Duration(milliseconds: 100));
        await _waitUntilSolved(preview);
        expect(solver.solvedPuzzles, [secondEdit]);
      });

      test('cancels an in-flight solve and discards its late result', () async {
        final firstPending = solver.pendingResult = Completer();
        preview.start();
        final firstToken = solver.cancellationTokens.single;

        final edited = puzzle.copyWith(name: 'Neu');
        final secondPending = solver.pendingResult = Completer();
        preview.onPuzzleChanged(edited);

        expect(firstToken?.cancelled, isTrue);
        firstPending.complete(
          const SolverResult(
            status: SolverStatus.unique,
            solutions: [],
            steps: [],
          ),
        );
        await firstPending.future;
        expect(preview.result, isNull);
        expect(preview.computing, isTrue);

        clock.elapse(debounceDelay);
        const secondResult = SolverResult(
          status: SolverStatus.none,
          solutions: [],
          steps: [],
        );
        secondPending.complete(secondResult);
        await _waitUntilSolved(preview);

        expect(preview.computing, isFalse);
        expect(preview.result, secondResult);
      });
    });

    group('when toggling persons and master preview', () {
      test('hides only the toggled person from grid overlays while keeping '
          'deduction options and result intact', () async {
        final [first, second, ..._] = puzzle.characters;
        solver.result = SolverResult(
          status: SolverStatus.multiple,
          solutions: const [],
          steps: const [],
          deducedOptionsByCharacterId: {
            first.id: {topLeft},
            second.id: {middle, bottomRight},
          },
        );
        preview.start();
        await _waitUntilSolved(preview);

        preview.toggleCharacter(first.id);

        expect(preview.enabled, isTrue);
        expect(preview.isCharacterVisible(first.id), isFalse);
        expect(preview.isCharacterVisible(second.id), isTrue);
        expect(preview.placements, isEmpty);
        expect(preview.blockedCells, isEmpty);
        expect(preview.candidateMarks, {
          middle: [second],
          bottomRight: [second],
        });
        expect(preview.deducedOptionsByCharacterId?[first.id], {topLeft});
        expect(preview.result, solver.result);
      });

      test('toggling off the last enabled person disables preview and cancels '
          'in-flight work', () {
        solver.pendingResult = Completer();
        preview.start();
        final token = solver.cancellationTokens.single;

        for (final character in puzzle.characters) {
          preview.toggleCharacter(character.id);
        }

        expect(preview.enabled, isFalse);
        expect(preview.computing, isFalse);
        expect(preview.result, isNull);
        expect(preview.deducedOptionsByCharacterId, isNull);
        expect(token?.cancelled, isTrue);
      });

      test('toggling master preview off cancels work and turning it back on '
          're-enables all persons and starts verification', () async {
        final [first, ..._] = puzzle.characters;
        solver.pendingResult = Completer();
        preview.start();
        final firstToken = solver.cancellationTokens.single;
        preview.toggleCharacter(first.id);
        expect(preview.isCharacterVisible(first.id), isFalse);

        preview.toggleEnabled();
        expect(preview.enabled, isFalse);
        expect(preview.computing, isFalse);
        expect(firstToken?.cancelled, isTrue);

        solver.pendingResult = null;
        preview.toggleEnabled();
        await _waitUntilSolved(preview);

        expect(preview.enabled, isTrue);
        for (final character in puzzle.characters) {
          expect(preview.isCharacterVisible(character.id), isTrue);
        }
        expect(solver.solvedPuzzles, hasLength(2));
        expect(preview.result, solver.result);
      });

      test('toggling a person while preview is disabled does not re-enable '
          'preview or start solving', () async {
        final [first, second, ..._] = puzzle.characters;
        preview.start();
        await _waitUntilSolved(preview);
        solver.solvedPuzzles.clear();
        preview.toggleEnabled();
        expect(preview.enabled, isFalse);

        preview.toggleCharacter(first.id);

        expect(preview.enabled, isFalse);
        expect(preview.isCharacterVisible(first.id), isFalse);
        expect(preview.isCharacterVisible(second.id), isFalse);
        expect(preview.result, isNull);
        expect(solver.solvedPuzzles, isEmpty);
      });
    });

    group('when explicit verification is requested', () {
      test('reuses completed background result without re-solving', () async {
        preview.start();
        await _waitUntilSolved(preview);
        expect(solver.solvedPuzzles, hasLength(1));

        final verified = await preview.verify();

        expect(verified, solver.result);
        expect(solver.solvedPuzzles, hasLength(1));
      });

      test('attaches to an in-flight background run without starting a second '
          'solve', () async {
        final pendingResult = solver.pendingResult = Completer();
        preview.start();
        expect(solver.solvedPuzzles, hasLength(1));

        final verification = preview.verify();
        expect(solver.solvedPuzzles, hasLength(1));

        const expected = SolverResult(
          status: SolverStatus.unique,
          solutions: [],
          steps: [],
        );
        pendingResult.complete(expected);

        expect(await verification, expected);
        expect(preview.result, expected);
      });

      test('cancels a pending debounce timer and solves immediately', () async {
        preview.start();
        await _waitUntilSolved(preview);
        solver.solvedPuzzles.clear();

        final edited = puzzle.copyWith(name: 'Sofort');
        preview.onPuzzleChanged(edited);
        expect(solver.solvedPuzzles, isEmpty);

        final verified = await preview.verify();

        expect(solver.solvedPuzzles, [edited]);
        expect(verified, solver.result);
      });

      test('solves when preview is disabled without enabling preview or '
          'populating overlays', () async {
        final [first, ..._] = puzzle.characters;
        solver.result = SolverResult(
          status: SolverStatus.unique,
          solutions: [
            Solution({first.id: topLeft}),
          ],
          steps: const [],
          deducedOptionsByCharacterId: {
            first.id: {topLeft},
          },
        );
        preview.toggleEnabled();
        expect(preview.enabled, isFalse);

        final verified = await preview.verify();

        expect(verified, solver.result);
        expect(preview.enabled, isFalse);
        expect(preview.result, isNull);
        expect(preview.placements, isEmpty);
      });

      test(
        'cancelling verification keeps an in-flight preview solve running',
        () async {
          final pendingResult = solver.pendingResult = Completer();
          preview.start();
          final verification = preview.verify();

          preview.cancelVerification();

          expect(solver.cancellationTokens.single?.cancelled, isFalse);
          expect(preview.computing, isTrue);

          const expected = SolverResult(
            status: SolverStatus.unique,
            solutions: [],
            steps: [],
          );
          pendingResult.complete(expected);
          await verification;

          expect(preview.computing, isFalse);
          expect(preview.result, expected);
        },
      );

      test('cancelling verification stops a standalone run when preview is '
          'disabled', () async {
        final pendingResult = solver.pendingResult = Completer();
        preview.toggleEnabled();
        final verification = preview.verify();

        preview.cancelVerification();

        expect(solver.cancellationTokens.single?.cancelled, isTrue);
        pendingResult.complete(null);
        expect(await verification, isNull);
      });
    });

    group('when stopped', () {
      test('cancels pending debounce timer and in-flight solve without '
          'changing enabled state', () async {
        preview.start();
        await _waitUntilSolved(preview);
        solver.solvedPuzzles.clear();

        preview.onPuzzleChanged(puzzle.copyWith(name: 'Stopped'));
        preview.stop();
        clock.elapse(debounceDelay * 2);

        expect(preview.enabled, isTrue);
        expect(preview.computing, isFalse);
        expect(solver.solvedPuzzles, isEmpty);
      });
    });

    group('when querying candidate counts and murderer', () {
      test('returns deduced candidate counts including zero and keeps them '
          'when a person overlay is toggled off', () async {
        final [first, second, third, ..._] = puzzle.characters;
        solver.result = SolverResult(
          status: SolverStatus.none,
          solutions: const [],
          steps: const [],
          deducedOptionsByCharacterId: {
            first.id: const {},
            second.id: {topLeft},
            third.id: {topLeft, middle, bottomRight},
          },
        );

        preview.start();
        await _waitUntilSolved(preview);
        preview.toggleCharacter(second.id);

        expect(preview.candidateCountFor(first.id), 0);
        expect(preview.candidateCountFor(second.id), 1);
        expect(preview.candidateCountFor(third.id), 3);

        preview.toggleEnabled();
        expect(preview.candidateCountFor(first.id), isNull);
        expect(preview.candidateCountFor(second.id), isNull);
      });

      test('identifies the murderer only for a unique solution when preview '
          'is enabled', () async {
        final victim = puzzle.characters.firstWhere(
          (character) => character.isVictim,
        );
        final suspect = puzzle.characters.firstWhere(
          (character) => !character.isVictim,
        );
        solver.result = SolverResult(
          status: SolverStatus.unique,
          solutions: [
            Solution({victim.id: topLeft, suspect.id: middle}),
          ],
          steps: const [],
        );

        preview.start();
        await _waitUntilSolved(preview);

        expect(preview.murdererId, suspect.id);

        preview.toggleEnabled();
        expect(preview.murdererId, isNull);
      });

      test('returns null murderer for multiple solutions', () async {
        final victim = puzzle.characters.firstWhere(
          (character) => character.isVictim,
        );
        final suspect = puzzle.characters.firstWhere(
          (character) => !character.isVictim,
        );
        solver.result = SolverResult(
          status: SolverStatus.multiple,
          solutions: [
            Solution({victim.id: topLeft, suspect.id: middle}),
            Solution({victim.id: middle, suspect.id: topLeft}),
          ],
          steps: const [],
        );

        preview.start();
        await _waitUntilSolved(preview);

        expect(preview.murdererId, isNull);
      });
    });

    group('condition diagnostics', () {
      test(
        'exposes conflicting and redundant condition indices per person and '
        'keeps them visible when that person overlay is toggled off',
        () async {
          final [first, second, ..._] = puzzle.characters;
          solver.result = SolverResult(
            status: SolverStatus.none,
            solutions: const [],
            steps: const [],
            conflictingConditions: {
              ConditionReference(characterId: first.id, conditionIndex: 1),
            },
            redundantConditions: {
              ConditionReference(characterId: second.id, conditionIndex: 0),
            },
          );

          preview.start();
          await _waitUntilSolved(preview);

          expect(preview.conflictingConditionIndices(first.id), {1});
          expect(preview.conflictingConditionIndices(second.id), isEmpty);
          expect(preview.redundantConditionIndices(second.id), {0});
          expect(preview.redundantConditionIndices(first.id), isEmpty);

          preview.toggleCharacter(first.id);

          expect(preview.isCharacterVisible(first.id), isFalse);
          expect(preview.conflictingConditionIndices(first.id), {1});
          expect(preview.redundantConditionIndices(second.id), {0});
        },
      );

      test(
        'hides condition diagnostics while disabled or recomputing',
        () async {
          final [first, second, ..._] = puzzle.characters;
          solver.result = SolverResult(
            status: SolverStatus.none,
            solutions: const [],
            steps: const [],
            conflictingConditions: {
              ConditionReference(characterId: first.id, conditionIndex: 0),
            },
            redundantConditions: {
              ConditionReference(characterId: second.id, conditionIndex: 0),
            },
          );
          preview.start();
          await _waitUntilSolved(preview);

          preview.onPuzzleChanged(puzzle.copyWith(name: 'Geändert'));
          expect(preview.computing, isTrue);
          expect(preview.conflictingConditionIndices(first.id), isEmpty);
          expect(preview.redundantConditionIndices(second.id), isEmpty);

          clock.elapse(debounceDelay);
          await _waitUntilSolved(preview);
          expect(preview.conflictingConditionIndices(first.id), {0});

          preview.toggleEnabled();
          expect(preview.enabled, isFalse);
          expect(preview.conflictingConditionIndices(first.id), isEmpty);
          expect(preview.redundantConditionIndices(second.id), isEmpty);
        },
      );
    });
  });
}
