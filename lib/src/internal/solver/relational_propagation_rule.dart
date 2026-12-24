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
    final sharedRoomDeduction = _deduceSharedGroupRooms(
      context,
      options,
      owner,
      condition,
      groupIds,
      conditionReference,
    );
    final groupForcedRoomDeduction = _deduceThirdPartiesExcludedFromGroupRoom(
      context,
      options,
      owner,
      condition,
      groupIds,
      thirdPartyIds,
      conditionReference,
    );
    return [
      ?sharedRoomDeduction,
      ..._deduceRoomsBlockedByThirdParties(
        context,
        options,
        owner,
        condition,
        groupIds,
        thirdPartyIds,
        conditionReference,
      ),
      ?groupForcedRoomDeduction,
    ];
  }

  Deduction? _deduceSharedGroupRooms(
    SolverContext context,
    PersonOptions options,
    Person owner,
    AloneWithCondition condition,
    List<int> groupIds,
    ConditionReference conditionReference,
  ) {
    final trackedOptions = ReadTrackingOptions(options);
    Set<int>? commonRoomIndices;
    for (final memberId in groupIds) {
      final memberRooms = _possibleRoomIndices(
        context.mapFacts,
        trackedOptions[memberId] ?? const <CellPosition>{},
      );
      commonRoomIndices = commonRoomIndices == null
          ? memberRooms
          : commonRoomIndices.intersection(memberRooms);
    }
    final allowedRooms = commonRoomIndices ?? const <int>{};
    final excludedCellsByPersonId = <int, Set<CellPosition>>{};
    for (final memberId in groupIds) {
      final excluded = {
        for (final cell in trackedOptions[memberId] ?? const <CellPosition>{})
          if (!allowedRooms.contains(context.mapFacts.roomIndexOf(cell))) cell,
      };
      if (excluded.isNotEmpty) excludedCellsByPersonId[memberId] = excluded;
    }
    if (excludedCellsByPersonId.isEmpty) return null;
    return Deduction(
      excludedCellsByPersonId: excludedCellsByPersonId,
      title: describePersonCondition(owner, condition, context.persons),
      subtitle: mergeTextSegments([
        ..._joinPersonNames(context, groupIds),
        const TextSegment.plain(' müssen im selben Raum sein.'),
      ]),
      readPersonIds: trackedOptions.readPersonIds,
      sourceConditions: {conditionReference},
    );
  }

  Set<int> _possibleRoomIndices(GridFacts mapFacts, Set<CellPosition> cells) =>
      {for (final cell in cells) ?mapFacts.roomIndexOf(cell)};

  int? _forcedRoomIndex(GridFacts mapFacts, Set<CellPosition> cells) {
    if (cells.isEmpty) return null;
    return _possibleRoomIndices(mapFacts, cells).singleOrNull;
  }

  List<Deduction> _deduceRoomsBlockedByThirdParties(
    SolverContext context,
    PersonOptions options,
    Person owner,
    AloneWithCondition condition,
    List<int> groupIds,
    List<int> thirdPartyIds,
    ConditionReference conditionReference,
  ) {
    final forcedThirdPartiesByRoom = <int, List<int>>{};
    for (final thirdPartyId in thirdPartyIds) {
      final roomIndex = _forcedRoomIndex(
        context.mapFacts,
        options[thirdPartyId] ?? const <CellPosition>{},
      );
      if (roomIndex == null) continue;
      forcedThirdPartiesByRoom
          .putIfAbsent(roomIndex, () => [])
          .add(thirdPartyId);
    }
    final deductions = <Deduction>[];
    for (final MapEntry(key: roomIndex, value: forcedThirdPartyIds)
        in forcedThirdPartiesByRoom.entries) {
      final room = context.mapFacts.rooms[roomIndex];
      final excludedCellsByPersonId = <int, Set<CellPosition>>{};
      for (final memberId in groupIds) {
        final excluded = (options[memberId] ?? const <CellPosition>{})
            .intersection(room.cells);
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
              ' $verb ${room.definition.gender.locativePreposition} ',
            ),
            TextSegment.bold(room.label),
            const TextSegment.plain(' sein, also können '),
            ..._joinPersonNames(context, groupIds),
            const TextSegment.plain(' nicht in diesem Raum sein.'),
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

  Deduction? _deduceThirdPartiesExcludedFromGroupRoom(
    SolverContext context,
    PersonOptions options,
    Person owner,
    AloneWithCondition condition,
    List<int> groupIds,
    List<int> thirdPartyIds,
    ConditionReference conditionReference,
  ) {
    final forcedRoomIndices = {
      for (final memberId in groupIds)
        _forcedRoomIndex(
          context.mapFacts,
          options[memberId] ?? const <CellPosition>{},
        ),
    };
    final roomIndex = forcedRoomIndices.singleOrNull;
    if (roomIndex == null) return null;
    final room = context.mapFacts.rooms[roomIndex];
    final excludedCellsByPersonId = <int, Set<CellPosition>>{};
    for (final thirdPartyId in thirdPartyIds) {
      final excluded = (options[thirdPartyId] ?? const <CellPosition>{})
          .intersection(room.cells);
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
          ' müssen ${room.definition.gender.locativePreposition} ',
        ),
        TextSegment.bold(room.label),
        const TextSegment.plain(
          ' sein, also kann keine andere Person in diesem Raum sein.',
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
