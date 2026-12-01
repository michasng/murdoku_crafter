import '../domain/index.dart';
import 'tool/index.dart';

/// Computes the updated border objects map when applying [tool] at [edge] on
/// [puzzle], or `null` when the click would change nothing (a no-op or a
/// refused placement).
Map<BorderEdge, ObjectType>? computeWouldBeBorderEdit(
  Puzzle puzzle,
  EditorTool tool,
  BorderEdge edge,
) {
  if (tool case ObjectTool(:final objectType) when objectType.isBorderObject) {
    if (!edge.isWallOn(puzzle)) return null;
    if (puzzle.borderObjects[edge] == objectType) return null;
    return {...puzzle.borderObjects, edge: objectType};
  }
  return null;
}
