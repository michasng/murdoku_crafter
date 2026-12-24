import '../domain/index.dart';
import '../map/index.dart';
import 'compute_would_be_border_edit.dart';
import 'tool/index.dart';

CursorPreview computeBorderCursorPreview(
  Puzzle puzzle,
  EditorTool tool,
  BorderEdge edge,
) {
  final wouldBeEdgeObjects = computeWouldBeBorderEdit(puzzle, tool, edge);
  if (wouldBeEdgeObjects == null) return CursorPreview.none;
  return CursorPreview(
    const {},
    borderEdges: {
      edge: BorderEdgeCursorPreview(
        placed: wouldBeEdgeObjects[edge],
        erased: puzzle.edgeObjects[edge],
      ),
    },
  );
}
