import 'package:shared_preferences/shared_preferences.dart';

import '../domain/index.dart';
import 'puzzle_json_codec.dart';
import 'puzzle_repository.dart';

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
    final keys = await preferences.getKeys();
    final puzzleKeys = keys.where((key) => key.startsWith(_keyPrefix)).toSet();
    final jsonByKey = await preferences.getAll(allowList: puzzleKeys);
    final alphabetical = [
      for (final json in jsonByKey.values)
        if (json is String) codec.decode(json),
    ]..sort(_compareByLowercasedName);
    final savedOrder = await _readOrder();
    final puzzlesById = {for (final puzzle in alphabetical) puzzle.id: puzzle};
    final ordered = [
      for (final id in savedOrder)
        if (puzzlesById.remove(id) case final puzzle?) puzzle,
    ];
    return [...ordered, ...puzzlesById.values];
  }

  @override
  Future<Puzzle?> getPuzzle(String id) async {
    final json = await preferences.getString(_keyFor(id));
    return json == null ? null : codec.decode(json);
  }

  @override
  Future<void> savePuzzle(Puzzle puzzle) async {
    final isNew = await preferences.getString(_keyFor(puzzle.id)) == null;
    final orderedIds = isNew ? await _listIds() : const <String>[];
    await preferences.setString(_keyFor(puzzle.id), codec.encode(puzzle));
    if (isNew) await savePuzzleOrder([...orderedIds, puzzle.id]);
  }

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
