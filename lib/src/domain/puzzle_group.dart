import 'package:collection/collection.dart';

final class PuzzleGroup {
  const PuzzleGroup({
    required this.id,
    required this.name,
    this.puzzleIds = const [],
  });

  final String id;

  final String name;

  final List<String> puzzleIds;

  PuzzleGroup copyWith({String? id, String? name, List<String>? puzzleIds}) =>
      PuzzleGroup(
        id: id ?? this.id,
        name: name ?? this.name,
        puzzleIds: puzzleIds ?? this.puzzleIds,
      );

  @override
  bool operator ==(Object other) =>
      other is PuzzleGroup &&
      other.id == id &&
      other.name == name &&
      const ListEquality<String>().equals(other.puzzleIds, puzzleIds);

  @override
  int get hashCode => Object.hash(id, name, Object.hashAll(puzzleIds));
}
