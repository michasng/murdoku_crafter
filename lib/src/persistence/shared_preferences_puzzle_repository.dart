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

  static const _orderKey = 'puzzleOrder';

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
    final isNew = await preferences.getString(_keyFor(puzzle.id)) == null;
    final orderedIds = isNew ? await _listIds() : const <String>[];
    await preferences.setString(_keyFor(puzzle.id), rawJson);
    if (isNew) await savePuzzleOrder([...orderedIds, puzzle.id]);
  }

  @override
  Future<void> saveUnreadablePuzzle(UnreadablePuzzle puzzle) =>
      preferences.setString(_keyFor(puzzle.id), puzzle.rawJson);

  @override
  Future<void> savePuzzleOrder(List<String> ids) =>
      preferences.setStringList(_orderKey, ids);

  @override
  Future<void> deletePuzzle(String id) async {
    await preferences.remove(_keyFor(id));
    final savedOrder = await _readOrder();
    await savePuzzleOrder(
      savedOrder.where((savedId) => savedId != id).toList(),
    );
  }

  Future<Map<String, String>> _readStoredEntries() async {
    final keys = await preferences.getKeys();
    final puzzleKeys = keys.where((key) => key.startsWith(_keyPrefix)).toSet();
    final entriesByKey = await preferences.getAll(allowList: puzzleKeys);
    return {
      for (final MapEntry(:key, :value) in entriesByKey.entries)
        if (value is String) key.substring(_keyPrefix.length): value,
    };
  }

  Future<List<String>> _listIds() async {
    final puzzles = await listPuzzles();
    return [for (final puzzle in puzzles) puzzle.id];
  }

  Future<List<String>> _readOrder() async =>
      await preferences.getStringList(_orderKey) ?? const [];

  int _compareByLowercasedName(Puzzle first, Puzzle second) =>
      first.name.toLowerCase().compareTo(second.name.toLowerCase());

  String _keyFor(String id) => '$_keyPrefix$id';
}
