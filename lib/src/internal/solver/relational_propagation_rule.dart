import '../../domain/index.dart';
import '../condition/join_german_segments.dart';
import '../condition/merge_text_segments.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'describe_person_condition.dart';
import 'read_tracking_options.dart';
import 'solver_context.dart';

const _difficultyWeight = 2;

final class RelationalPropagationRule implements DeductionRule {
  const RelationalPropagationRule();

  @override
  int get difficultyWeight => _difficultyWeight;

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) => [
    for (final character in context.characters)
      for (final condition in character.clue.conditions)
        ..._deduceFromCondition(context, options, character, condition),
  ];

  List<Deduction> _deduceFromCondition(
    SolverContext context,
    CharacterOptions options,
    Character owner,
    Condition condition,
  ) => switch (condition) {
    final DirectionCondition direction => _deduceFromDirection(
      context,
      options,
      owner,
      direction,
    ),
    final AloneWithCondition aloneWith => _deduceFromAloneWith(
      context,
      options,
      owner,
      aloneWith,
    ),
    _ => const [],
  };

  List<Deduction> _deduceFromDirection(
    SolverContext context,
    CharacterOptions options,
    Character owner,
    DirectionCondition condition,
  ) {
    final person = condition.person;
    if (person is! NamedPerson) return const [];
    final referencedId = person.characterId;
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
        excludedCellsByCharacterId: {referencedId: excludedCells},
        title: describePersonCondition(owner, condition, context.characters),
        subtitle: [
          const TextSegment.plain('Auf diesen Feldern für '),
          TextSegment.bold(context.nameOf(referencedId)),
          const TextSegment.plain(' gäbe es kein passendes Feld für '),
          TextSegment.bold(owner.name),
          const TextSegment.plain('.'),
        ],
        readCharacterIds: trackedOptions.readCharacterIds,
      ),
    ];
  }

  bool _isCompatibleDirection(
    CellPosition ownerCell,
    CellPosition referencedCell,
    DirectionCondition condition,
  ) {
    if (ownerCell.row == referencedCell.row ||
        ownerCell.column == referencedCell.column) {
      return false;
    }
    final holds = condition.directions.every(
      (direction) => switch (direction) {
        CardinalDirection.north => ownerCell.row < referencedCell.row,
        CardinalDirection.south => ownerCell.row > referencedCell.row,
        CardinalDirection.west => ownerCell.column < referencedCell.column,
        CardinalDirection.east => ownerCell.column > referencedCell.column,
      },
    );
    return holds != condition.isNegated;
  }

  List<Deduction> _deduceFromAloneWith(
    SolverContext context,
    CharacterOptions options,
    Character owner,
    AloneWithCondition condition,
  ) {
    if (condition.isNegated || condition.persons.isEmpty) return const [];
    if (!condition.persons.every((person) => person is NamedPerson)) {
      return const [];
    }
    final referencedIds = [
      for (final characterId in condition.referencedCharacterIds)
        if (characterId != owner.id) characterId,
    ];
    if (referencedIds.isEmpty) return const [];
    final groupIds = [owner.id, ...referencedIds];
    final groupIdSet = groupIds.toSet();
    final thirdPartyIds = [
      for (final character in context.characters)
        if (!groupIdSet.contains(character.id)) character.id,
    ];
    final sharedRoomDeduction = _deduceSharedGroupRooms(
      context,
      options,
      owner,
      condition,
      groupIds,
    );
    final groupForcedRoomDeduction = _deduceThirdPartiesExcludedFromGroupRoom(
      context,
      options,
      owner,
      condition,
      groupIds,
      thirdPartyIds,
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
      ),
      ?groupForcedRoomDeduction,
    ];
  }

  Deduction? _deduceSharedGroupRooms(
    SolverContext context,
    CharacterOptions options,
    Character owner,
    AloneWithCondition condition,
    List<int> groupIds,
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
    final excludedCellsByCharacterId = <int, Set<CellPosition>>{};
    for (final memberId in groupIds) {
      final excluded = {
        for (final cell in trackedOptions[memberId] ?? const <CellPosition>{})
          if (!allowedRooms.contains(context.mapFacts.roomIndexOf(cell))) cell,
      };
      if (excluded.isNotEmpty) excludedCellsByCharacterId[memberId] = excluded;
    }
    if (excludedCellsByCharacterId.isEmpty) return null;
    return Deduction(
      excludedCellsByCharacterId: excludedCellsByCharacterId,
      title: describePersonCondition(owner, condition, context.characters),
      subtitle: mergeTextSegments([
        ..._joinCharacterNames(context, groupIds),
        const TextSegment.plain(' müssen im selben Raum sein.'),
      ]),
      readCharacterIds: trackedOptions.readCharacterIds,
    );
  }

  Set<int> _possibleRoomIndices(MapFacts mapFacts, Set<CellPosition> cells) => {
    for (final cell in cells) ?mapFacts.roomIndexOf(cell),
  };

  int? _forcedRoomIndex(MapFacts mapFacts, Set<CellPosition> cells) {
    if (cells.isEmpty) return null;
    return _possibleRoomIndices(mapFacts, cells).singleOrNull;
  }

  List<Deduction> _deduceRoomsBlockedByThirdParties(
    SolverContext context,
    CharacterOptions options,
    Character owner,
    AloneWithCondition condition,
    List<int> groupIds,
    List<int> thirdPartyIds,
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
      final excludedCellsByCharacterId = <int, Set<CellPosition>>{};
      for (final memberId in groupIds) {
        final excluded = (options[memberId] ?? const <CellPosition>{})
            .intersection(room.cells);
        if (excluded.isNotEmpty) {
          excludedCellsByCharacterId[memberId] = excluded;
        }
      }
      if (excludedCellsByCharacterId.isEmpty) continue;
      final verb = forcedThirdPartyIds.length == 1 ? 'muss' : 'müssen';
      deductions.add(
        Deduction(
          excludedCellsByCharacterId: excludedCellsByCharacterId,
          title: describePersonCondition(owner, condition, context.characters),
          subtitle: mergeTextSegments([
            ..._joinCharacterNames(context, forcedThirdPartyIds),
            TextSegment.plain(
              ' $verb ${room.definition.gender.locativePreposition} ',
            ),
            TextSegment.bold(room.label),
            const TextSegment.plain(' sein, also können '),
            ..._joinCharacterNames(context, groupIds),
            const TextSegment.plain(' nicht in diesem Raum sein.'),
          ]),
          readCharacterIds: {
            ...forcedThirdPartyIds,
            ...excludedCellsByCharacterId.keys,
          },
        ),
      );
    }
    return deductions;
  }

  Deduction? _deduceThirdPartiesExcludedFromGroupRoom(
    SolverContext context,
    CharacterOptions options,
    Character owner,
    AloneWithCondition condition,
    List<int> groupIds,
    List<int> thirdPartyIds,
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
    final excludedCellsByCharacterId = <int, Set<CellPosition>>{};
    for (final thirdPartyId in thirdPartyIds) {
      final excluded = (options[thirdPartyId] ?? const <CellPosition>{})
          .intersection(room.cells);
      if (excluded.isNotEmpty) {
        excludedCellsByCharacterId[thirdPartyId] = excluded;
      }
    }
    if (excludedCellsByCharacterId.isEmpty) return null;
    return Deduction(
      excludedCellsByCharacterId: excludedCellsByCharacterId,
      title: describePersonCondition(owner, condition, context.characters),
      subtitle: mergeTextSegments([
        ..._joinCharacterNames(context, groupIds),
        TextSegment.plain(
          ' müssen ${room.definition.gender.locativePreposition} ',
        ),
        TextSegment.bold(room.label),
        const TextSegment.plain(
          ' sein, also kann keine andere Person in diesem Raum sein.',
        ),
      ]),
      readCharacterIds: {...groupIds, ...excludedCellsByCharacterId.keys},
    );
  }

  List<TextSegment> _joinCharacterNames(
    SolverContext context,
    List<int> characterIds,
  ) => joinGermanSegments([
    for (final characterId in characterIds)
      [TextSegment.bold(context.nameOf(characterId))],
  ], conjunction: 'und');
}
