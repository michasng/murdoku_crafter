import '../domain/index.dart';
import '../map/index.dart';
import 'compute_would_be_border_edit.dart';
import 'tool/index.dart';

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
