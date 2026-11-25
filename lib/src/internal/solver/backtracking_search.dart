import 'package:collection/collection.dart';

import '../../domain/index.dart';
import '../../solver/solver_step.dart';
import '../../solver/solver_step_kind.dart';
import 'deduction_rule.dart';
import 'solver_context.dart';

const _maximumSolutionCount = 2;

/// Searches depth-first for up to two solutions: applies [rules] until
/// nothing changes, then guesses a cell for the character with the fewest
/// options (preferring characters with a clue) and recurses; records every
/// step.
final class BacktrackingSearch {
  /// Creates a search through [context]'s puzzle using [rules].
  BacktrackingSearch({required this.context, required this.rules});

  /// The puzzle being solved and its facts.
  final SolverContext context;

  /// The rules applied before each guess, in order.
  final List<DeductionRule> rules;

  final List<Solution> _solutions = [];
  final List<SolverStep> _steps = [];

  /// The solutions found by [run]: none, one, or the first two.
  List<Solution> get solutions => List.unmodifiable(_solutions);

  /// The steps taken by [run], in order.
  List<SolverStep> get steps => List.unmodifiable(_steps);

  /// Searches until two solutions are found or every branch is explored.
  void run() {
    final occupiableCells = context.mapFacts.occupiableCells;
    _search({
      for (final character in context.characters)
        character.id: {...occupiableCells},
    });
  }

  bool get _isDone => _solutions.length >= _maximumSolutionCount;

  void _search(CharacterOptions options) {
    if (!_deduceUntilStable(options)) return;
    final undecidedCharacterIds = options.keys
        .where((characterId) => (options[characterId] ?? {}).length > 1)
        .toList();
    if (undecidedCharacterIds.isEmpty) {
      _recordSolution(options);
      return;
    }
    final guessedCharacterId = undecidedCharacterIds.reduce(
      (best, characterId) =>
          _compareGuessPriority(options, characterId, best) < 0
          ? characterId
          : best,
    );
    for (final cell in [...?options[guessedCharacterId]]) {
      final guessedOptions = {
        for (final MapEntry(key: characterId, value: cells) in options.entries)
          characterId: characterId == guessedCharacterId ? {cell} : {...cells},
      };
      _record(
        guessedOptions,
        kind: SolverStepKind.guess,
        characterId: guessedCharacterId,
        cells: {cell},
        title: [
          const TextSegment.plain('Annahme für '),
          TextSegment.bold(context.nameOf(guessedCharacterId)),
        ],
        subtitle: [
          TextSegment.bold(context.nameOf(guessedCharacterId)),
          const TextSegment.plain(' wird probeweise auf ein Feld gesetzt.'),
        ],
      );
      _search(guessedOptions);
      if (_isDone) return;
      _record(
        options,
        kind: SolverStepKind.undo,
        characterId: guessedCharacterId,
        cells: {cell},
        title: const [TextSegment.plain('Annahme zurückgenommen')],
        subtitle: [
          const TextSegment.plain('Die Annahme für '),
          TextSegment.bold(context.nameOf(guessedCharacterId)),
          const TextSegment.plain(' ist ausgeschöpft.'),
        ],
      );
    }
  }

  /// Orders characters by fewest options first and, on a tie, characters
  /// with a clue first, since guessing them lets the clue deduce more.
  int _compareGuessPriority(
    CharacterOptions options,
    int firstCharacterId,
    int secondCharacterId,
  ) {
    final optionCountComparison = (options[firstCharacterId] ?? {}).length
        .compareTo((options[secondCharacterId] ?? {}).length);
    if (optionCountComparison != 0) return optionCountComparison;
    final firstHasClue = _hasClue(firstCharacterId);
    if (firstHasClue == _hasClue(secondCharacterId)) return 0;
    return firstHasClue ? -1 : 1;
  }

  bool _hasClue(int characterId) => context.characters.any(
    (character) =>
        character.id == characterId &&
        !character.isVictim &&
        character.clue.conditions.isNotEmpty,
  );

  /// Applies the rules to [options] until none changes anything; returns
  /// whether every character still has a cell left.
  bool _deduceUntilStable(CharacterOptions options) {
    if (!_haveCellsLeft(options)) return false;
    var hasChanged = true;
    while (hasChanged) {
      hasChanged = false;
      for (final rule in rules) {
        for (final deduction in rule.deduce(context, options)) {
          final cells = options[deduction.characterId] ?? {};
          final excludedCells = cells.intersection(deduction.excludedCells);
          if (excludedCells.isEmpty) continue;
          cells.removeAll(excludedCells);
          hasChanged = true;
          _record(
            options,
            kind: SolverStepKind.deduction,
            characterId: deduction.characterId,
            cells: excludedCells,
            title: deduction.title,
            subtitle: deduction.subtitle,
          );
          if (!_haveCellsLeft(options)) return false;
        }
      }
    }
    return true;
  }

  bool _haveCellsLeft(CharacterOptions options) {
    final stuckCharacterId = options.keys.firstWhereOrNull(
      (characterId) => (options[characterId] ?? {}).isEmpty,
    );
    if (stuckCharacterId == null) return true;
    _record(
      options,
      kind: SolverStepKind.contradiction,
      characterId: stuckCharacterId,
      cells: const {},
      title: const [TextSegment.plain('Widerspruch')],
      subtitle: [
        TextSegment.bold(context.nameOf(stuckCharacterId)),
        const TextSegment.plain(' hat kein mögliches Feld mehr.'),
      ],
    );
    return false;
  }

  void _recordSolution(CharacterOptions options) {
    _solutions.add(
      Solution({
        for (final MapEntry(key: characterId, value: cells) in options.entries)
          characterId: cells.single,
      }),
    );
    _record(
      options,
      kind: SolverStepKind.solution,
      characterId: null,
      cells: {for (final cells in options.values) ...cells},
      title: [TextSegment.plain('Lösung ${_solutions.length} gefunden')],
      subtitle: const [TextSegment.plain('Jede Person hat genau ein Feld.')],
    );
  }

  void _record(
    CharacterOptions options, {
    required SolverStepKind kind,
    required int? characterId,
    required Set<CellPosition> cells,
    required List<TextSegment> title,
    required List<TextSegment> subtitle,
  }) {
    _steps.add(
      SolverStep(
        kind: kind,
        characterId: characterId,
        cells: Set.unmodifiable(cells),
        title: title,
        subtitle: subtitle,
        optionsByCharacterId: Map.unmodifiable({
          for (final MapEntry(key: characterId, value: cells)
              in options.entries)
            characterId: Set<CellPosition>.unmodifiable(cells),
        }),
      ),
    );
  }
}
