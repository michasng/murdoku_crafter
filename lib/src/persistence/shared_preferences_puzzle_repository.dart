import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/index.dart';
import 'puzzle_json_codec.dart';
import 'puzzle_repository.dart';
import 'unreadable_puzzle.dart';

final class SharedPreferencesPuzzleRepository implements PuzzleRepository {
  const SharedPreferencesPuzzleRepository({
    required this.preferences,
    required this.codec,
  });

  static const _keyPrefix = 'puzzle.';

  static const _groupKeyPrefix = 'group.';

  static const _orderKey = 'puzzleOrder';

  static const _topLevelOrderKey = 'topLevelOrder';

  static const _puzzleOrderPrefix = 'puzzle:';

  static const _groupOrderPrefix = 'group:';

  final SharedPreferencesAsync preferences;

  final PuzzleJsonCodec codec;

  @override
  Future<List<Puzzle>> listPuzzles() async {
    final entries = await _readStoredEntries();
    final alphabetical = [
      for (final MapEntry(key: id, value: rawJson) in entries.entries)
        if (codec.decodeEntry(id: id, rawJson: rawJson) case DecodedPuzzle(
          :final puzzle,
        ))
          puzzle,
    ]..sort(_compareByLowercasedName);
    final savedOrder = await _readOrder();
    final puzzlesById = {for (final puzzle in alphabetical) puzzle.id: puzzle};
    final ordered = [for (final id in savedOrder) ?puzzlesById.remove(id)];
    return [...ordered, ...puzzlesById.values];
  }

  @override
  Future<List<UnreadablePuzzle>> listUnreadablePuzzles() async {
    final entries = await _readStoredEntries();
    final unreadable = [
      for (final MapEntry(key: id, value: rawJson) in entries.entries)
        if (codec.decodeEntry(id: id, rawJson: rawJson)
            case DecodedUnreadablePuzzle(:final puzzle))
          puzzle,
    ];
    return unreadable..sort(
      (first, second) =>
          first.name.toLowerCase().compareTo(second.name.toLowerCase()),
    );
  }

  @override
  Future<Puzzle?> getPuzzle(String id) async {
    final rawJson = await preferences.getString(_keyFor(id));
    if (rawJson == null) return null;
    return switch (codec.decodeEntry(id: id, rawJson: rawJson)) {
      DecodedPuzzle(:final puzzle) => puzzle,
      DecodedUnreadablePuzzle() => null,
    };
  }

  @override
  Future<void> savePuzzle(Puzzle puzzle) async {
    final rawJson = codec.encode(puzzle);
    assert(
      codec.decodeEntry(id: puzzle.id, rawJson: rawJson) is DecodedPuzzle,
      'Saved puzzle ${puzzle.id} cannot be decoded back',
    );
    final existing = await preferences.getString(_keyFor(puzzle.id)) != null;
    final orderedIds = existing ? const <String>[] : await _listIds();
    final currentTopLevelOrder = existing
        ? null
        : await _readSavedTopLevelOrder();
    await preferences.setString(_keyFor(puzzle.id), rawJson);
    if (existing) return;
    await savePuzzleOrder([...orderedIds, puzzle.id]);
    if (currentTopLevelOrder == null) return;
    final storedGroups = await _readStoredGroups();
    final inGroup = storedGroups.any(
      (group) => group.puzzleIds.contains(puzzle.id),
    );
    final inTopLevel = currentTopLevelOrder.any(
      (entry) => entry is PuzzleOrderEntry && entry.id == puzzle.id,
    );
    if (!inGroup && !inTopLevel) {
      await saveTopLevelOrder([
        ...currentTopLevelOrder,
        PuzzleOrderEntry(puzzle.id),
      ]);
    }
  }

  @override
  Future<void> saveUnreadablePuzzle(UnreadablePuzzle puzzle) =>
      preferences.setString(_keyFor(puzzle.id), puzzle.rawJson);

  @override
  Future<void> savePuzzleOrder(List<String> ids) =>
      preferences.setStringList(_orderKey, ids);

  @override
  Future<List<PuzzleGroup>> listGroups() async {
    final storedGroups = await _readStoredGroups();
    if (storedGroups.isEmpty) return const [];
    final validPuzzleIds = (await listPuzzles())
        .map((puzzle) => puzzle.id)
        .toSet();
    final cleaned = [
      for (final group in storedGroups)
        group.copyWith(
          puzzleIds: [
            for (final id in group.puzzleIds)
              if (validPuzzleIds.contains(id)) id,
          ],
        ),
    ]..sort(_compareGroupsByLowercasedName);
    final savedOrder = await _readSavedTopLevelOrder();
    if (savedOrder == null) return cleaned;
    final groupsById = {for (final group in cleaned) group.id: group};
    final ordered = [
      for (final entry in savedOrder)
        if (entry case GroupOrderEntry(:final id)) ?groupsById.remove(id),
    ];
    return [...ordered, ...groupsById.values];
  }

  @override
  Future<List<TopLevelOrderEntry>> listTopLevelOrder() async {
    final puzzles = await listPuzzles();
    final groups = await listGroups();
    final groupedPuzzleIds = {for (final group in groups) ...group.puzzleIds};
    final ungroupedById = {
      for (final puzzle in puzzles)
        if (!groupedPuzzleIds.contains(puzzle.id)) puzzle.id: puzzle,
    };
    final groupsById = {for (final group in groups) group.id: group};
    final savedEntries =
        await _readSavedTopLevelOrder() ??
        [for (final id in await _readOrder()) PuzzleOrderEntry(id)];
    final result = <TopLevelOrderEntry>[];
    for (final entry in savedEntries) {
      switch (entry) {
        case PuzzleOrderEntry(:final id):
          if (ungroupedById.remove(id) != null) result.add(entry);
        case GroupOrderEntry(:final id):
          if (groupsById.remove(id) != null) result.add(entry);
      }
    }
    return [
      ...result,
      for (final puzzle in ungroupedById.values) PuzzleOrderEntry(puzzle.id),
      for (final group in groupsById.values) GroupOrderEntry(group.id),
    ];
  }

  @override
  Future<void> saveGroup(PuzzleGroup group) async {
    final existing =
        await preferences.getString(_groupKeyFor(group.id)) != null;
    final currentOrder = await listTopLevelOrder();
    final uniquePuzzleIds = group.puzzleIds.toSet().toList();
    final movedIds = uniquePuzzleIds.toSet();
    final storedGroups = await _readStoredGroups();
    for (final other in storedGroups) {
      if (other.id == group.id) continue;
      if (!other.puzzleIds.any(movedIds.contains)) continue;
      final remaining = other.puzzleIds
          .where((id) => !movedIds.contains(id))
          .toList();
      await preferences.setString(
        _groupKeyFor(other.id),
        _encodeGroup(other.copyWith(puzzleIds: remaining)),
      );
    }
    await preferences.setString(
      _groupKeyFor(group.id),
      _encodeGroup(group.copyWith(puzzleIds: uniquePuzzleIds)),
    );
    final updatedOrder = [
      for (final entry in currentOrder)
        if (entry is! PuzzleOrderEntry || !movedIds.contains(entry.id)) entry,
      if (!existing &&
          !currentOrder.any(
            (entry) => entry is GroupOrderEntry && entry.id == group.id,
          ))
        GroupOrderEntry(group.id),
    ];
    await saveTopLevelOrder(updatedOrder);
  }

  @override
  Future<void> deleteGroup(String id) async {
    final groups = await listGroups();
    final existing = [
      for (final group in groups)
        if (group.id == id) group,
    ];
    if (existing.isEmpty) return;
    if (existing.first.puzzleIds.isNotEmpty) {
      throw StateError('Cannot delete non-empty group $id');
    }
    await preferences.remove(_groupKeyFor(id));
    final savedOrder = await _readSavedTopLevelOrder();
    if (savedOrder != null) {
      await saveTopLevelOrder(
        savedOrder
            .where((entry) => entry is! GroupOrderEntry || entry.id != id)
            .toList(),
      );
    }
  }

  @override
  Future<void> saveTopLevelOrder(List<TopLevelOrderEntry> entries) =>
      preferences.setStringList(_topLevelOrderKey, [
        for (final entry in entries) _encodeOrderEntry(entry),
      ]);

  @override
  Future<void> deletePuzzle(String id) async {
    await preferences.remove(_keyFor(id));
    final savedOrder = await _readOrder();
    await savePuzzleOrder(
      savedOrder.where((savedId) => savedId != id).toList(),
    );
    final savedTopLevelOrder = await _readSavedTopLevelOrder();
    if (savedTopLevelOrder != null) {
      await saveTopLevelOrder(
        savedTopLevelOrder
            .where((entry) => entry is! PuzzleOrderEntry || entry.id != id)
            .toList(),
      );
    }
    final storedGroups = await _readStoredGroups();
    for (final group in storedGroups) {
      if (!group.puzzleIds.contains(id)) continue;
      await preferences.setString(
        _groupKeyFor(group.id),
        _encodeGroup(
          group.copyWith(
            puzzleIds: group.puzzleIds
                .where((puzzleId) => puzzleId != id)
                .toList(),
          ),
        ),
      );
    }
  }

  Future<Map<String, String>> _readStoredEntries() =>
      _readPrefixedEntries(_keyPrefix);

  Future<Map<String, String>> _readPrefixedEntries(String prefix) async {
    final keys = await preferences.getKeys();
    final matchingKeys = keys.where((key) => key.startsWith(prefix)).toSet();
    final entriesByKey = await preferences.getAll(allowList: matchingKeys);
    return {
      for (final MapEntry(:key, :value) in entriesByKey.entries)
        if (value is String) key.substring(prefix.length): value,
    };
  }

  Future<List<PuzzleGroup>> _readStoredGroups() async {
    final entries = await _readPrefixedEntries(_groupKeyPrefix);
    return [
      for (final MapEntry(key: id, value: rawJson) in entries.entries)
        ?_decodeGroup(id: id, rawJson: rawJson),
    ];
  }

  PuzzleGroup? _decodeGroup({required String id, required String rawJson}) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, Object?>) return null;
      final name = decoded['name'];
      final rawPuzzleIds = decoded['puzzleIds'];
      if (name is! String || rawPuzzleIds is! List<Object?>) return null;
      final puzzleIds = [
        for (final entry in rawPuzzleIds)
          if (entry is String) entry,
      ];
      return PuzzleGroup(id: id, name: name, puzzleIds: puzzleIds);
    } on FormatException {
      return null;
    }
  }

  String _encodeGroup(PuzzleGroup group) => jsonEncode({
    'id': group.id,
    'name': group.name,
    'puzzleIds': group.puzzleIds,
  });

  Future<List<TopLevelOrderEntry>?> _readSavedTopLevelOrder() async {
    final tokens = await preferences.getStringList(_topLevelOrderKey);
    if (tokens == null) return null;
    return [for (final token in tokens) ?_decodeOrderEntry(token)];
  }

  TopLevelOrderEntry? _decodeOrderEntry(String token) {
    if (token.startsWith(_puzzleOrderPrefix)) {
      return PuzzleOrderEntry(token.substring(_puzzleOrderPrefix.length));
    }
    if (token.startsWith(_groupOrderPrefix)) {
      return GroupOrderEntry(token.substring(_groupOrderPrefix.length));
    }
    return null;
  }

  String _encodeOrderEntry(TopLevelOrderEntry entry) => switch (entry) {
    PuzzleOrderEntry(:final id) => '$_puzzleOrderPrefix$id',
    GroupOrderEntry(:final id) => '$_groupOrderPrefix$id',
  };

  Future<List<String>> _listIds() async {
    final puzzles = await listPuzzles();
    return [for (final puzzle in puzzles) puzzle.id];
  }

  Future<List<String>> _readOrder() async =>
      await preferences.getStringList(_orderKey) ?? const [];

  int _compareByLowercasedName(Puzzle first, Puzzle second) =>
      first.name.toLowerCase().compareTo(second.name.toLowerCase());

  int _compareGroupsByLowercasedName(PuzzleGroup first, PuzzleGroup second) =>
      first.name.toLowerCase().compareTo(second.name.toLowerCase());

  String _keyFor(String id) => '$_keyPrefix$id';

  String _groupKeyFor(String id) => '$_groupKeyPrefix$id';
}
