import 'package:shared_preferences/shared_preferences.dart';

import '../domain/index.dart';
import 'puzzle_json_codec.dart';
import 'puzzle_repository.dart';

/// A [PuzzleRepository] storing one JSON string per puzzle ID in shared
/// preferences.
final class SharedPreferencesPuzzleRepository implements PuzzleRepository {
  /// Creates a repository on [preferences] that encodes with [codec].
  const SharedPreferencesPuzzleRepository({
    required this.preferences,
    required this.codec,
  });

  static const _keyPrefix = 'puzzle.';

  /// The underlying key-value storage.
  final SharedPreferencesAsync preferences;

  /// Encodes and decodes the stored JSON.
  final PuzzleJsonCodec codec;

  @override
  Future<List<Puzzle>> listPuzzles() async {
    final keys = await preferences.getKeys();
    final puzzleKeys = keys.where((key) => key.startsWith(_keyPrefix)).toSet();
    final jsonByKey = await preferences.getAll(allowList: puzzleKeys);
    final puzzles = [
      for (final json in jsonByKey.values)
        if (json is String) codec.decode(json),
    ];
    return puzzles..sort(
      (first, second) =>
          first.name.toLowerCase().compareTo(second.name.toLowerCase()),
    );
  }

  @override
  Future<Puzzle?> getPuzzle(String id) async {
    final json = await preferences.getString(_keyFor(id));
    return json == null ? null : codec.decode(json);
  }

  @override
  Future<void> savePuzzle(Puzzle puzzle) =>
      preferences.setString(_keyFor(puzzle.id), codec.encode(puzzle));

  @override
  Future<void> deletePuzzle(String id) => preferences.remove(_keyFor(id));

  String _keyFor(String id) => '$_keyPrefix$id';
}
