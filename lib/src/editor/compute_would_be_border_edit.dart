import '../domain/index.dart';
import 'tool/index.dart';

/// Computes the updated border objects map when applying [tool] at [edge] on
/// [puzzle], or `null` when the click would change nothing (a no-op or a
/// refused placement).
Map<BorderEdge, ObjectType>? computeWouldBeBorderEdit(
  Puzzle puzzle,
  EditorTool tool,
  BorderEdge edge,
) => switch (tool) {
  ObjectTool(:final objectType) when objectType.isBorderObject =>
    edge.isWallOn(puzzle) && puzzle.borderObjects[edge] != objectType
        ? {...puzzle.borderObjects, edge: objectType}
        : null,
  EraserTool() =>
    puzzle.borderObjects.containsKey(edge)
        ? {
            for (final entry in puzzle.borderObjects.entries)
              if (entry.key != edge) entry.key: entry.value,
          }
        : null,
  _ => null,
};
