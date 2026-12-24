import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import '../condition/join_german_segments.dart';
import '../condition/merge_text_segments.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'describe_person_condition.dart';
import 'read_tracking_options.dart';
import 'solver_context.dart';

final class RelationalPropagationRule implements DeductionRule {
  const RelationalPropagationRule();

  @override
  int get difficultyWeight => 2;

  @override
  List<Deduction> deduce(SolverContext context, PersonOptions options) => [
    for (final person in context.persons)
      for (final (conditionIndex, condition) in person.clue.conditions.indexed)
        ..._deduceFromCondition(
          context,
          options,
          person,
          condition,
          ConditionReference(
            personId: person.id,
            conditionIndex: conditionIndex,
          ),
        ),
  ];

  List<Deduction> _deduceFromCondition(
    SolverContext context,
    PersonOptions options,
    Person owner,
    Condition condition,
    ConditionReference conditionReference,
  ) => switch (condition) {
    final DirectionCondition direction => _deduceFromDirection(
      context,
      options,
      owner,
      direction,
      conditionReference,
    ),
    final AloneWithCondition aloneWith => _deduceFromAloneWith(
      context,
      options,
      owner,
      aloneWith,
      conditionReference,
    ),
    _ => const [],
  };

  List<Deduction> _deduceFromDirection(
    SolverContext context,
    PersonOptions options,
    Person owner,
    DirectionCondition condition,
    ConditionReference conditionReference,
  ) {
    final person = condition.person;
    if (person is! NamedPerson) return const [];
    final referencedId = person.personId;
    if (referencedId == owner.id) return const [];
    final trackedOptions = ReadTrackingOptions(options);
    final ownerOptions = trackedOptions[owner.id] ?? const <CellPosition>{};
    final referencedOptions =
        trackedOptions[referencedId] ?? const <CellPosition>{};
    final excludedCells = {
      for (final referencedCell in referencedOptions)
        if (!ownerOptions.any(
          (ownerCell) =>
              _isCompatibleDirection(ownerCell, referencedCell, condition),
        ))
          referencedCell,
    };
    if (excludedCells.isEmpty) return const [];
    return [
      Deduction(
        excludedCellsByPersonId: {referencedId: excludedCells},
        title: describePersonCondition(owner, condition, context.persons),
        subtitle: [
          const TextSegment.plain('Auf diesen Feldern für '),
          TextSegment.bold(context.nameOf(referencedId)),
          const TextSegment.plain(' gäbe es kein passendes Feld für '),
          TextSegment.bold(owner.name),
          const TextSegment.plain('.'),
        ],
        readPersonIds: trackedOptions.readPersonIds,
        sourceConditions: {conditionReference},
      ),
    ];
  }

  bool _isCompatibleDirection(
    CellPosition ownerCell,
    CellPosition referencedCell,
    DirectionCondition condition,
  ) =>
      ownerCell.row != referencedCell.row &&
      ownerCell.column != referencedCell.column &&
      condition.holdsBetween(ownerCell, referencedCell);

  List<Deduction> _deduceFromAloneWith(
    SolverContext context,
    PersonOptions options,
    Person owner,
    AloneWithCondition condition,
    ConditionReference conditionReference,
  ) {
    if (condition.isNegated || condition.persons.isEmpty) return const [];
    if (!condition.persons.every((person) => person is NamedPerson)) {
      return const [];
    }
    final referencedIds = [
      for (final personId in condition.referencedPersonIds)
        if (personId != owner.id) personId,
    ];
    if (referencedIds.isEmpty) return const [];
    final groupIds = [owner.id, ...referencedIds];
    final groupIdSet = groupIds.toSet();
    final thirdPartyIds = [
      for (final person in context.persons)
        if (!groupIdSet.contains(person.id)) person.id,
    ];
    final sharedAreaDeduction = _deduceSharedGroupAreas(
      context,
      options,
      owner,
      condition,
      groupIds,
      conditionReference,
    );
    final groupForcedAreaDeduction = _deduceThirdPartiesExcludedFromGroupArea(
      context,
      options,
      owner,
      condition,
      groupIds,
      thirdPartyIds,
      conditionReference,
    );
    return [
      ?sharedAreaDeduction,
      ..._deduceAreasBlockedByThirdParties(
        context,
        options,
        owner,
        condition,
        groupIds,
        thirdPartyIds,
        conditionReference,
      ),
      ?groupForcedAreaDeduction,
    ];
  }

  Deduction? _deduceSharedGroupAreas(
    SolverContext context,
    PersonOptions options,
    Person owner,
    AloneWithCondition condition,
    List<int> groupIds,
    ConditionReference conditionReference,
  ) {
    final trackedOptions = ReadTrackingOptions(options);
    Set<int>? commonAreaIndices;
    for (final memberId in groupIds) {
      final memberAreas = _possibleAreaIndices(
        context.gridFacts,
        trackedOptions[memberId] ?? const <CellPosition>{},
      );
      commonAreaIndices = commonAreaIndices == null
          ? memberAreas
          : commonAreaIndices.intersection(memberAreas);
    }
    final allowedAreas = commonAreaIndices ?? const <int>{};
    final excludedCellsByPersonId = <int, Set<CellPosition>>{};
    for (final memberId in groupIds) {
      final excluded = {
        for (final cell in trackedOptions[memberId] ?? const <CellPosition>{})
          if (!allowedAreas.contains(context.gridFacts.areaIndexOf(cell))) cell,
      };
      if (excluded.isNotEmpty) excludedCellsByPersonId[memberId] = excluded;
    }
    if (excludedCellsByPersonId.isEmpty) return null;
    return Deduction(
      excludedCellsByPersonId: excludedCellsByPersonId,
      title: describePersonCondition(owner, condition, context.persons),
      subtitle: mergeTextSegments([
        ..._joinPersonNames(context, groupIds),
        const TextSegment.plain(' müssen im selben Bereich sein.'),
      ]),
      readPersonIds: trackedOptions.readPersonIds,
      sourceConditions: {conditionReference},
    );
  }

  Set<int> _possibleAreaIndices(GridFacts gridFacts, Set<CellPosition> cells) =>
      {for (final cell in cells) ?gridFacts.areaIndexOf(cell)};

  int? _forcedAreaIndex(GridFacts gridFacts, Set<CellPosition> cells) {
    if (cells.isEmpty) return null;
    return _possibleAreaIndices(gridFacts, cells).singleOrNull;
  }

  List<Deduction> _deduceAreasBlockedByThirdParties(
    SolverContext context,
    PersonOptions options,
    Person owner,
    AloneWithCondition condition,
    List<int> groupIds,
    List<int> thirdPartyIds,
    ConditionReference conditionReference,
  ) {
    final forcedThirdPartiesByArea = <int, List<int>>{};
    for (final thirdPartyId in thirdPartyIds) {
      final areaIndex = _forcedAreaIndex(
        context.gridFacts,
        options[thirdPartyId] ?? const <CellPosition>{},
      );
      if (areaIndex == null) continue;
      forcedThirdPartiesByArea
          .putIfAbsent(areaIndex, () => [])
          .add(thirdPartyId);
    }
    final deductions = <Deduction>[];
    for (final MapEntry(key: areaIndex, value: forcedThirdPartyIds)
        in forcedThirdPartiesByArea.entries) {
      final area = context.gridFacts.areas[areaIndex];
      final excludedCellsByPersonId = <int, Set<CellPosition>>{};
      for (final memberId in groupIds) {
        final excluded = (options[memberId] ?? const <CellPosition>{})
            .intersection(area.cells);
        if (excluded.isNotEmpty) {
          excludedCellsByPersonId[memberId] = excluded;
        }
      }
      if (excludedCellsByPersonId.isEmpty) continue;
      final verb = forcedThirdPartyIds.length == 1 ? 'muss' : 'müssen';
      deductions.add(
        Deduction(
          excludedCellsByPersonId: excludedCellsByPersonId,
          title: describePersonCondition(owner, condition, context.persons),
          subtitle: mergeTextSegments([
            ..._joinPersonNames(context, forcedThirdPartyIds),
            TextSegment.plain(
              ' $verb ${area.definition.gender.locativePreposition} ',
            ),
            TextSegment.bold(area.label),
            const TextSegment.plain(' sein, also können '),
            ..._joinPersonNames(context, groupIds),
            const TextSegment.plain(' nicht in diesem Bereich sein.'),
          ]),
          readPersonIds: {
            ...forcedThirdPartyIds,
            ...excludedCellsByPersonId.keys,
          },
          sourceConditions: {conditionReference},
        ),
      );
    }
    return deductions;
  }

  Deduction? _deduceThirdPartiesExcludedFromGroupArea(
    SolverContext context,
    PersonOptions options,
    Person owner,
    AloneWithCondition condition,
    List<int> groupIds,
    List<int> thirdPartyIds,
    ConditionReference conditionReference,
  ) {
    final forcedAreaIndices = {
      for (final memberId in groupIds)
        _forcedAreaIndex(
          context.gridFacts,
          options[memberId] ?? const <CellPosition>{},
        ),
    };
    final areaIndex = forcedAreaIndices.singleOrNull;
    if (areaIndex == null) return null;
    final area = context.gridFacts.areas[areaIndex];
    final excludedCellsByPersonId = <int, Set<CellPosition>>{};
    for (final thirdPartyId in thirdPartyIds) {
      final excluded = (options[thirdPartyId] ?? const <CellPosition>{})
          .intersection(area.cells);
      if (excluded.isNotEmpty) {
        excludedCellsByPersonId[thirdPartyId] = excluded;
      }
    }
    if (excludedCellsByPersonId.isEmpty) return null;
    return Deduction(
      excludedCellsByPersonId: excludedCellsByPersonId,
      title: describePersonCondition(owner, condition, context.persons),
      subtitle: mergeTextSegments([
        ..._joinPersonNames(context, groupIds),
        TextSegment.plain(
          ' müssen ${area.definition.gender.locativePreposition} ',
        ),
        TextSegment.bold(area.label),
        const TextSegment.plain(
          ' sein, also kann keine andere Person in diesem Bereich sein.',
        ),
      ]),
      readPersonIds: {...groupIds, ...excludedCellsByPersonId.keys},
      sourceConditions: {conditionReference},
    );
  }

  List<TextSegment> _joinPersonNames(
    SolverContext context,
    List<int> personIds,
  ) => joinGermanSegments([
    for (final personId in personIds)
      [TextSegment.bold(context.nameOf(personId))],
  ], conjunction: 'und');
}
