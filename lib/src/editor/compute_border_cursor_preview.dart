import '../domain/index.dart';
import '../map/index.dart';
import 'compute_would_be_border_edit.dart';
import 'tool/index.dart';

/// What applying [tool] at [edge] on [puzzle] would add or remove, as the
/// cursor preview shows it; [CursorPreview.none] when the click would change
/// nothing.
CursorPreview computeBorderCursorPreview(
  Puzzle puzzle,
  EditorTool tool,
  BorderEdge edge,
) {
  final wouldBeBorderObjects = computeWouldBeBorderEdit(puzzle, tool, edge);
  if (wouldBeBorderObjects == null) return CursorPreview.none;
  return CursorPreview(
    const {},
    borderEdges: {
      edge: BorderEdgeCursorPreview(
        placed: wouldBeBorderObjects[edge],
        erased: puzzle.borderObjects[edge],
      ),
    },
  );
}
