import '../domain/index.dart';
import '../grid/index.dart';
import 'compute_would_be_edge_edit.dart';
import 'tool/index.dart';

CursorPreview computeEdgeCursorPreview(
  Puzzle puzzle,
  EditorTool tool,
  CellEdge edge,
) {
  final wouldBeEdgeObjects = computeWouldBeEdgeEdit(puzzle, tool, edge);
  if (wouldBeEdgeObjects == null) return CursorPreview.none;
  return CursorPreview(
    const {},
    cellEdges: {
      edge: CellEdgeCursorPreview(
        placed: wouldBeEdgeObjects[edge],
        erased: puzzle.edgeObjects[edge],
      ),
    },
  );
}
