import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'line_axis.dart';
import 'solver_context.dart';

const _difficultyWeight = 4;

typedef _CountBound = ({int count, Set<int> readCharacterIds});

final class RoomHeadcountRule implements DeductionRule {
  const RoomHeadcountRule();

  @override
  int get difficultyWeight => _difficultyWeight;

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    if (options.values.any((cells) => cells.isEmpty)) return const [];
    final rooms = context.mapFacts.rooms;
    final singleRoomLinesByAxis = {
      for (final axis in LineAxis.values)
        axis: _singleRoomLinesByRoom(rooms, options, axis),
    };
    return [
      for (final room in rooms)
        ..._deduceForRoom(context, options, room, singleRoomLinesByAxis),
    ];
  }

  Map<Room, Set<int>> _singleRoomLinesByRoom(
    List<Room> rooms,
    CharacterOptions options,
    LineAxis axis,
  ) {
    final cellsByLine = <int, Set<CellPosition>>{};
    for (final cells in options.values) {
      for (final cell in cells) {
        cellsByLine.putIfAbsent(axis.indexOf(cell), () => {}).add(cell);
      }
    }
    if (cellsByLine.length != options.length) return const {};
    final linesByRoom = <Room, Set<int>>{};
    for (final MapEntry(key: lineIndex, value: lineCells)
        in cellsByLine.entries) {
      for (final room in rooms) {
        if (lineCells.every(room.cells.contains)) {
          linesByRoom.putIfAbsent(room, () => {}).add(lineIndex);
          break;
        }
      }
    }
    return linesByRoom;
  }

  List<Deduction> _deduceForRoom(
    SolverContext context,
    CharacterOptions options,
    Room room,
    Map<LineAxis, Map<Room, Set<int>>> singleRoomLinesByAxis,
  ) {
    final forcedIds = <int>{
      for (final MapEntry(key: id, value: cells) in options.entries)
        if (cells.every(room.cells.contains)) id,
    };
    final possibleIds = <int>{
      for (final MapEntry(key: id, value: cells) in options.entries)
        if (cells.any(room.cells.contains)) id,
    };
    final minBound = _computeMinBound(
      context,
      options,
      room,
      forcedIds,
      singleRoomLinesByAxis,
    );
    final maxBound = _computeMaxBound(
      context,
      options,
      room,
      forcedIds,
      possibleIds,
    );
    final atMaxCapacity = _deduceAtMaxCapacity(
      options,
      room,
      forcedIds,
      maxBound,
    );
    return [
      ?_deduceMinBoundViolations(context, options, room, minBound),
      ?atMaxCapacity,
      ?_deduceMaxBoundViolations(
        context,
        options,
        room,
        maxBound,
        excludedCharacterIds:
            atMaxCapacity?.excludedCellsByCharacterId.keys.toSet() ?? const {},
      ),
      ?_deduceAtMinCapacity(options, room, possibleIds, minBound),
    ];
  }

  Deduction? _deduceMinBoundViolations(
    SolverContext context,
    CharacterOptions options,
    Room room,
    _CountBound minBound,
  ) {
    final excluded = <int, Set<CellPosition>>{};
    for (final character in context.characters) {
      final targetSize = _exactRoomSizeOf(character);
      if (targetSize == null || minBound.count <= targetSize) continue;
      final inRoom = (options[character.id] ?? const <CellPosition>{})
          .intersection(room.cells);
      if (inRoom.isNotEmpty) excluded[character.id] = inRoom;
    }
    if (excluded.isEmpty) return null;
    return Deduction(
      excludedCellsByCharacterId: excluded,
      title: _minimumTitle(room, minBound.count),
      subtitle: [
        TextSegment.plain(
          'Personen mit einem Hinweis auf eine kleinere Raumgröße können '
          'nicht ${room.definition.gender.locativePreposition} ',
        ),
        TextSegment.bold(room.label),
        const TextSegment.plain(' sein.'),
      ],
      readCharacterIds: minBound.readCharacterIds,
    );
  }

  Deduction? _deduceAtMaxCapacity(
    CharacterOptions options,
    Room room,
    Set<int> forcedIds,
    _CountBound maxBound,
  ) {
    if (forcedIds.length != maxBound.count) return null;
    final excluded = <int, Set<CellPosition>>{};
    for (final MapEntry(key: id, value: cells) in options.entries) {
      if (forcedIds.contains(id)) continue;
      final inRoom = cells.intersection(room.cells);
      if (inRoom.isNotEmpty) excluded[id] = inRoom;
    }
    if (excluded.isEmpty) return null;
    return Deduction(
      excludedCellsByCharacterId: excluded,
      title: _maximumTitle(room, maxBound.count),
      subtitle: [
        TextSegment.plain(
          'Die maximale Personenanzahl '
          '${room.definition.gender.locativePreposition} ',
        ),
        TextSegment.bold(room.label),
        const TextSegment.plain(
          ' ist bereits erreicht, also kann niemand anderes dort sein.',
        ),
      ],
      readCharacterIds: {...maxBound.readCharacterIds, ...forcedIds},
    );
  }

  Deduction? _deduceMaxBoundViolations(
    SolverContext context,
    CharacterOptions options,
    Room room,
    _CountBound maxBound, {
    required Set<int> excludedCharacterIds,
  }) {
    final excluded = <int, Set<CellPosition>>{};
    for (final character in context.characters) {
      if (excludedCharacterIds.contains(character.id)) continue;
      final minimumRequired = _minimumRoomSizeOf(character);
      if (minimumRequired == null || maxBound.count >= minimumRequired) {
        continue;
      }
      final inRoom = (options[character.id] ?? const <CellPosition>{})
          .intersection(room.cells);
      if (inRoom.isNotEmpty) excluded[character.id] = inRoom;
    }
    if (excluded.isEmpty) return null;
    return Deduction(
      excludedCellsByCharacterId: excluded,
      title: _maximumTitle(room, maxBound.count),
      subtitle: [
        TextSegment.plain(
          'Personen mit einem Hinweis auf eine größere Raumgröße können '
          'nicht ${room.definition.gender.locativePreposition} ',
        ),
        TextSegment.bold(room.label),
        const TextSegment.plain(' sein.'),
      ],
      readCharacterIds: maxBound.readCharacterIds,
    );
  }

  Deduction? _deduceAtMinCapacity(
    CharacterOptions options,
    Room room,
    Set<int> possibleIds,
    _CountBound minBound,
  ) {
    if (minBound.count <= 0 || possibleIds.length != minBound.count) {
      return null;
    }
    final excluded = <int, Set<CellPosition>>{};
    for (final id in possibleIds) {
      final outsideRoom = (options[id] ?? const <CellPosition>{}).difference(
        room.cells,
      );
      if (outsideRoom.isNotEmpty) excluded[id] = outsideRoom;
    }
    if (excluded.isEmpty) return null;
    return Deduction(
      excludedCellsByCharacterId: excluded,
      title: _minimumTitle(room, minBound.count),
      subtitle: [
        const TextSegment.plain('Nur noch '),
        TextSegment.bold('${minBound.count}'),
        TextSegment.plain(
          minBound.count == 1
              ? ' Person kann ${room.definition.gender.locativePreposition} '
              : ' Personen können '
                    '${room.definition.gender.locativePreposition} ',
        ),
        TextSegment.bold(room.label),
        TextSegment.plain(
          minBound.count == 1
              ? ' sein, also muss sie dort sein.'
              : ' sein, also müssen alle von ihnen dort sein.',
        ),
      ],
      readCharacterIds: {...minBound.readCharacterIds, ...options.keys},
    );
  }

  _CountBound _computeMaxBound(
    SolverContext context,
    CharacterOptions options,
    Room room,
    Set<int> forcedIds,
    Set<int> possibleIds,
  ) {
    final allIds = options.keys.toSet();
    var best = (count: possibleIds.length, readCharacterIds: allIds);
    final candidateRows = <int>{};
    final candidateColumns = <int>{};
    for (final id in possibleIds) {
      for (final cell in options[id] ?? const <CellPosition>{}) {
        if (!room.cells.contains(cell)) continue;
        candidateRows.add(cell.row);
        candidateColumns.add(cell.column);
      }
    }
    best = _preferLowerBound(best, (
      count: candidateRows.length,
      readCharacterIds: allIds,
    ));
    best = _preferLowerBound(best, (
      count: candidateColumns.length,
      readCharacterIds: allIds,
    ));
    for (final character in context.characters) {
      if (!forcedIds.contains(character.id)) continue;
      final maximum = _maximumRoomSizeOf(character, room);
      if (maximum == null) continue;
      best = _preferLowerBound(best, (
        count: maximum,
        readCharacterIds: {character.id},
      ));
    }
    return best;
  }

  int? _maximumRoomSizeOf(Character character, Room room) {
    int? maximum;
    for (final condition in character.clue.conditions) {
      final size =
          _conditionExactRoomSize(character, condition) ??
          (_isUniqueInRoom(condition, room) ? 1 : null);
      if (size != null && (maximum == null || size < maximum)) {
        maximum = size;
      }
    }
    return maximum;
  }

  bool _isUniqueInRoom(Condition condition, Room room) =>
      condition is InRoomCondition &&
      condition.isUnique &&
      !condition.isNegated &&
      condition.referencedRoomIds.contains(room.definition.id);

  _CountBound _preferLowerBound(_CountBound current, _CountBound candidate) {
    if (candidate.count < current.count) return candidate;
    if (candidate.count == current.count &&
        candidate.readCharacterIds.length < current.readCharacterIds.length) {
      return candidate;
    }
    return current;
  }

  _CountBound _computeMinBound(
    SolverContext context,
    CharacterOptions options,
    Room room,
    Set<int> forcedIds,
    Map<LineAxis, Map<Room, Set<int>>> singleRoomLinesByAxis,
  ) {
    var best = (count: forcedIds.length, readCharacterIds: forcedIds);
    final allIds = options.keys.toSet();
    for (final axis in LineAxis.values) {
      final lines = singleRoomLinesByAxis[axis]?[room];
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
        readCharacterIds: allIds,
      ));
    }
    for (final character in context.characters) {
      if (!forcedIds.contains(character.id)) continue;
      final minimum = _minimumRoomSizeOf(character);
      if (minimum == null) continue;
      best = _preferHigherBound(best, (
        count: minimum,
        readCharacterIds: {character.id},
      ));
    }
    return best;
  }

  _CountBound _preferHigherBound(_CountBound current, _CountBound candidate) {
    if (candidate.count > current.count) return candidate;
    if (candidate.count == current.count &&
        candidate.readCharacterIds.length < current.readCharacterIds.length) {
      return candidate;
    }
    return current;
  }

  int? _minimumRoomSizeOf(Character character) {
    int? minimum;
    for (final condition in character.clue.conditions) {
      final size =
          _conditionExactRoomSize(character, condition) ??
          (_isNotAlone(condition) ? 2 : null);
      if (size != null && (minimum == null || size > minimum)) {
        minimum = size;
      }
    }
    return minimum;
  }

  bool _isNotAlone(Condition condition) =>
      condition is AloneWithCountCondition &&
      condition.isNegated &&
      condition.count == 0;

  int? _exactRoomSizeOf(Character character) {
    for (final condition in character.clue.conditions) {
      final size = _conditionExactRoomSize(character, condition);
      if (size != null) return size;
    }
    return null;
  }

  int? _conditionExactRoomSize(Character character, Condition condition) =>
      switch (condition) {
        AloneWithCountCondition(count: final count, isNegated: false) =>
          count + 1,
        AloneWithCondition(persons: final persons, isNegated: false) =>
          persons.any((person) => person is! NamedPerson)
              ? 2
              : condition.referencedCharacterIds
                        .where((id) => id != character.id)
                        .length +
                    1,
        VictimCondition() => 2,
        _ => null,
      };

  List<TextSegment> _minimumTitle(Room room, int count) => [
    TextSegment.plain(
      '${_capitalize(room.definition.gender.locativePreposition)} ',
    ),
    TextSegment.bold(room.label),
    TextSegment.plain(count == 1 ? ' ist mindestens ' : ' sind mindestens '),
    TextSegment.bold('$count'),
    TextSegment.plain(count == 1 ? ' Person' : ' Personen'),
  ];

  List<TextSegment> _maximumTitle(Room room, int count) => [
    TextSegment.plain(
      '${_capitalize(room.definition.gender.locativePreposition)} ',
    ),
    TextSegment.bold(room.label),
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
