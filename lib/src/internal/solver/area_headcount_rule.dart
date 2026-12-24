import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'line_axis.dart';
import 'solver_context.dart';

typedef _CountBound = ({
  int count,
  Set<int> readPersonIds,
  Set<ConditionReference> sourceConditions,
});

typedef _AreaSizeCondition = ({int size, ConditionReference condition});

final class AreaHeadcountRule implements DeductionRule {
  const AreaHeadcountRule();

  @override
  int get difficultyWeight => 4;

  @override
  List<Deduction> deduce(SolverContext context, PersonOptions options) {
    if (options.values.any((cells) => cells.isEmpty)) return const [];
    final areas = context.gridFacts.areas;
    final singleAreaLinesByAxis = {
      for (final axis in LineAxis.values)
        axis: _singleAreaLinesByArea(areas, options, axis),
    };
    return [
      for (final area in areas)
        ..._deduceForArea(context, options, area, singleAreaLinesByAxis),
    ];
  }

  Map<Area, Set<int>> _singleAreaLinesByArea(
    List<Area> areas,
    PersonOptions options,
    LineAxis axis,
  ) {
    final cellsByLine = <int, Set<CellPosition>>{};
    for (final cells in options.values) {
      for (final cell in cells) {
        cellsByLine.putIfAbsent(axis.indexOf(cell), () => {}).add(cell);
      }
    }
    if (cellsByLine.length != options.length) return const {};
    final linesByArea = <Area, Set<int>>{};
    for (final MapEntry(key: lineIndex, value: lineCells)
        in cellsByLine.entries) {
      for (final area in areas) {
        if (lineCells.every(area.cells.contains)) {
          linesByArea.putIfAbsent(area, () => {}).add(lineIndex);
          break;
        }
      }
    }
    return linesByArea;
  }

  List<Deduction> _deduceForArea(
    SolverContext context,
    PersonOptions options,
    Area area,
    Map<LineAxis, Map<Area, Set<int>>> singleAreaLinesByAxis,
  ) {
    final forcedIds = <int>{
      for (final MapEntry(key: id, value: cells) in options.entries)
        if (cells.every(area.cells.contains)) id,
    };
    final possibleIds = <int>{
      for (final MapEntry(key: id, value: cells) in options.entries)
        if (cells.any(area.cells.contains)) id,
    };
    final minBound = _computeMinBound(
      context,
      options,
      area,
      forcedIds,
      singleAreaLinesByAxis,
    );
    final maxBound = _computeMaxBound(
      context,
      options,
      area,
      forcedIds,
      possibleIds,
    );
    final atMaxCapacity = _deduceAtMaxCapacity(
      options,
      area,
      forcedIds,
      maxBound,
    );
    return [
      ?_deduceMinBoundViolations(context, options, area, minBound),
      ?atMaxCapacity,
      ?_deduceMaxBoundViolations(
        context,
        options,
        area,
        maxBound,
        excludedPersonIds:
            atMaxCapacity?.excludedCellsByPersonId.keys.toSet() ?? const {},
      ),
      ?_deduceAtMinCapacity(options, area, possibleIds, minBound),
    ];
  }

  Deduction? _deduceMinBoundViolations(
    SolverContext context,
    PersonOptions options,
    Area area,
    _CountBound minBound,
  ) {
    final excluded = <int, Set<CellPosition>>{};
    final sourceConditions = {...minBound.sourceConditions};
    for (final person in context.persons) {
      final target = _exactAreaSizeOf(person);
      if (target == null || minBound.count <= target.size) continue;
      final inArea = (options[person.id] ?? const <CellPosition>{})
          .intersection(area.cells);
      if (inArea.isNotEmpty) {
        excluded[person.id] = inArea;
        sourceConditions.add(target.condition);
      }
    }
    if (excluded.isEmpty) return null;
    return Deduction(
      excludedCellsByPersonId: excluded,
      title: _minimumTitle(area, minBound.count),
      subtitle: [
        TextSegment.plain(
          'Personen mit einem Hinweis auf eine kleinere Bereichsgröße können '
          'nicht ${area.definition.gender.locativePreposition} ',
        ),
        TextSegment.bold(area.label),
        const TextSegment.plain(' sein.'),
      ],
      readPersonIds: minBound.readPersonIds,
      sourceConditions: sourceConditions,
    );
  }

  Deduction? _deduceAtMaxCapacity(
    PersonOptions options,
    Area area,
    Set<int> forcedIds,
    _CountBound maxBound,
  ) {
    if (forcedIds.length != maxBound.count) return null;
    final excluded = <int, Set<CellPosition>>{};
    for (final MapEntry(key: id, value: cells) in options.entries) {
      if (forcedIds.contains(id)) continue;
      final inArea = cells.intersection(area.cells);
      if (inArea.isNotEmpty) excluded[id] = inArea;
    }
    if (excluded.isEmpty) return null;
    return Deduction(
      excludedCellsByPersonId: excluded,
      title: _maximumTitle(area, maxBound.count),
      subtitle: [
        TextSegment.plain(
          'Die maximale Personenanzahl '
          '${area.definition.gender.locativePreposition} ',
        ),
        TextSegment.bold(area.label),
        const TextSegment.plain(
          ' ist bereits erreicht, also kann niemand anderes dort sein.',
        ),
      ],
      readPersonIds: {...maxBound.readPersonIds, ...forcedIds},
      sourceConditions: maxBound.sourceConditions,
    );
  }

  Deduction? _deduceMaxBoundViolations(
    SolverContext context,
    PersonOptions options,
    Area area,
    _CountBound maxBound, {
    required Set<int> excludedPersonIds,
  }) {
    final excluded = <int, Set<CellPosition>>{};
    final sourceConditions = {...maxBound.sourceConditions};
    for (final person in context.persons) {
      if (excludedPersonIds.contains(person.id)) continue;
      final minimumRequired = _minimumAreaSizeOf(person);
      if (minimumRequired == null || maxBound.count >= minimumRequired.size) {
        continue;
      }
      final inArea = (options[person.id] ?? const <CellPosition>{})
          .intersection(area.cells);
      if (inArea.isNotEmpty) {
        excluded[person.id] = inArea;
        sourceConditions.add(minimumRequired.condition);
      }
    }
    if (excluded.isEmpty) return null;
    return Deduction(
      excludedCellsByPersonId: excluded,
      title: _maximumTitle(area, maxBound.count),
      subtitle: [
        TextSegment.plain(
          'Personen mit einem Hinweis auf eine größere Bereichsgröße können '
          'nicht ${area.definition.gender.locativePreposition} ',
        ),
        TextSegment.bold(area.label),
        const TextSegment.plain(' sein.'),
      ],
      readPersonIds: maxBound.readPersonIds,
      sourceConditions: sourceConditions,
    );
  }

  Deduction? _deduceAtMinCapacity(
    PersonOptions options,
    Area area,
    Set<int> possibleIds,
    _CountBound minBound,
  ) {
    if (minBound.count <= 0 || possibleIds.length != minBound.count) {
      return null;
    }
    final excluded = <int, Set<CellPosition>>{};
    for (final id in possibleIds) {
      final outsideArea = (options[id] ?? const <CellPosition>{}).difference(
        area.cells,
      );
      if (outsideArea.isNotEmpty) excluded[id] = outsideArea;
    }
    if (excluded.isEmpty) return null;
    return Deduction(
      excludedCellsByPersonId: excluded,
      title: _minimumTitle(area, minBound.count),
      subtitle: [
        const TextSegment.plain('Nur noch '),
        TextSegment.bold('${minBound.count}'),
        TextSegment.plain(
          minBound.count == 1
              ? ' Person kann ${area.definition.gender.locativePreposition} '
              : ' Personen können '
                    '${area.definition.gender.locativePreposition} ',
        ),
        TextSegment.bold(area.label),
        TextSegment.plain(
          minBound.count == 1
              ? ' sein, also muss sie dort sein.'
              : ' sein, also müssen alle von ihnen dort sein.',
        ),
      ],
      readPersonIds: {...minBound.readPersonIds, ...options.keys},
      sourceConditions: minBound.sourceConditions,
    );
  }

  _CountBound _computeMaxBound(
    SolverContext context,
    PersonOptions options,
    Area area,
    Set<int> forcedIds,
    Set<int> possibleIds,
  ) {
    final allIds = options.keys.toSet();
    var best = (
      count: possibleIds.length,
      readPersonIds: allIds,
      sourceConditions: const <ConditionReference>{},
    );
    final candidateRows = <int>{};
    final candidateColumns = <int>{};
    for (final id in possibleIds) {
      for (final cell in options[id] ?? const <CellPosition>{}) {
        if (!area.cells.contains(cell)) continue;
        candidateRows.add(cell.row);
        candidateColumns.add(cell.column);
      }
    }
    best = _preferLowerBound(best, (
      count: candidateRows.length,
      readPersonIds: allIds,
      sourceConditions: const {},
    ));
    best = _preferLowerBound(best, (
      count: candidateColumns.length,
      readPersonIds: allIds,
      sourceConditions: const {},
    ));
    for (final person in context.persons) {
      if (!forcedIds.contains(person.id)) continue;
      final maximum = _maximumAreaSizeOf(person, area);
      if (maximum == null) continue;
      best = _preferLowerBound(best, (
        count: maximum.size,
        readPersonIds: {person.id},
        sourceConditions: {maximum.condition},
      ));
    }
    return best;
  }

  _AreaSizeCondition? _maximumAreaSizeOf(Person person, Area area) =>
      _findAreaSizeCondition(
        person,
        sizeOf: (condition) =>
            _conditionExactAreaSize(person, condition) ??
            (_isUniqueInArea(condition, area) ? 1 : null),
        isBetter: (candidate, current) => candidate < current,
      );

  bool _isUniqueInArea(Condition condition, Area area) =>
      condition is InAreaCondition &&
      condition.isUnique &&
      !condition.isNegated &&
      condition.referencedAreaIds.contains(area.id);

  _CountBound _preferLowerBound(_CountBound current, _CountBound candidate) {
    if (candidate.count < current.count) return candidate;
    if (candidate.count == current.count &&
        candidate.readPersonIds.length < current.readPersonIds.length) {
      return candidate;
    }
    return current;
  }

  _CountBound _computeMinBound(
    SolverContext context,
    PersonOptions options,
    Area area,
    Set<int> forcedIds,
    Map<LineAxis, Map<Area, Set<int>>> singleAreaLinesByAxis,
  ) {
    var best = (
      count: forcedIds.length,
      readPersonIds: forcedIds,
      sourceConditions: const <ConditionReference>{},
    );
    final allIds = options.keys.toSet();
    for (final axis in LineAxis.values) {
      final lines = singleAreaLinesByAxis[axis]?[area];
      if (lines == null || lines.isEmpty) continue;
      final extraForcedCount = forcedIds
          .where(
            (id) => (options[id] ?? const <CellPosition>{}).every(
              (cell) => !lines.contains(axis.indexOf(cell)),
            ),
          )
          .length;
      best = _preferHigherBound(best, (
        count: lines.length + extraForcedCount,
        readPersonIds: allIds,
        sourceConditions: const {},
      ));
    }
    for (final person in context.persons) {
      if (!forcedIds.contains(person.id)) continue;
      final minimum = _minimumAreaSizeOf(person);
      if (minimum == null) continue;
      best = _preferHigherBound(best, (
        count: minimum.size,
        readPersonIds: {person.id},
        sourceConditions: {minimum.condition},
      ));
    }
    return best;
  }

  _CountBound _preferHigherBound(_CountBound current, _CountBound candidate) {
    if (candidate.count > current.count) return candidate;
    if (candidate.count == current.count &&
        candidate.readPersonIds.length < current.readPersonIds.length) {
      return candidate;
    }
    return current;
  }

  _AreaSizeCondition? _minimumAreaSizeOf(Person person) =>
      _findAreaSizeCondition(
        person,
        sizeOf: (condition) =>
            _conditionExactAreaSize(person, condition) ??
            (_isNotAlone(condition) ? 2 : null),
        isBetter: (candidate, current) => candidate > current,
      );

  bool _isNotAlone(Condition condition) =>
      condition is AloneWithCountCondition &&
      condition.isNegated &&
      condition.count == 0;

  _AreaSizeCondition? _exactAreaSizeOf(Person person) => _findAreaSizeCondition(
    person,
    sizeOf: (condition) => _conditionExactAreaSize(person, condition),
    isBetter: (_, _) => false,
  );

  _AreaSizeCondition? _findAreaSizeCondition(
    Person person, {
    required int? Function(Condition condition) sizeOf,
    required bool Function(int candidate, int current) isBetter,
  }) {
    _AreaSizeCondition? best;
    for (final (conditionIndex, condition) in person.clue.conditions.indexed) {
      final size = sizeOf(condition);
      if (size != null && (best == null || isBetter(size, best.size))) {
        best = (
          size: size,
          condition: ConditionReference(
            personId: person.id,
            conditionIndex: conditionIndex,
          ),
        );
      }
    }
    return best;
  }

  int? _conditionExactAreaSize(Person person, Condition condition) =>
      switch (condition) {
        AloneWithCountCondition(count: final count, isNegated: false) =>
          count + 1,
        AloneWithCondition(persons: final persons, isNegated: false) =>
          persons.any((person) => person is! NamedPerson)
              ? 2
              : condition.referencedPersonIds
                        .where((id) => id != person.id)
                        .length +
                    1,
        VictimCondition() => 2,
        _ => null,
      };

  List<TextSegment> _minimumTitle(Area area, int count) => [
    TextSegment.plain(
      '${_capitalize(area.definition.gender.locativePreposition)} ',
    ),
    TextSegment.bold(area.label),
    TextSegment.plain(count == 1 ? ' ist mindestens ' : ' sind mindestens '),
    TextSegment.bold('$count'),
    TextSegment.plain(count == 1 ? ' Person' : ' Personen'),
  ];

  List<TextSegment> _maximumTitle(Area area, int count) => [
    TextSegment.plain(
      '${_capitalize(area.definition.gender.locativePreposition)} ',
    ),
    TextSegment.bold(area.label),
    if (count == 0)
      const TextSegment.plain(' ist niemand')
    else ...[
      TextSegment.plain(count == 1 ? ' ist höchstens ' : ' sind höchstens '),
      TextSegment.bold('$count'),
      TextSegment.plain(count == 1 ? ' Person' : ' Personen'),
    ],
  ];

  String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}
