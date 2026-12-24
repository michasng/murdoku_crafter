import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'cell_cursor_preview.dart';
import 'cell_edge_cursor_preview.dart';

final class CursorPreview {
  const CursorPreview(this.cells, {this.cellEdges = const {}});

  static const none = CursorPreview({});

  final Map<CellPosition, CellCursorPreview> cells;

  final Map<CellEdge, CellEdgeCursorPreview> cellEdges;

  bool get isEmpty => cells.isEmpty && cellEdges.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is CursorPreview &&
      const MapEquality<CellPosition, CellCursorPreview>().equals(
        other.cells,
        cells,
      ) &&
      const MapEquality<CellEdge, CellEdgeCursorPreview>().equals(
        other.cellEdges,
        cellEdges,
      );

  @override
  int get hashCode => Object.hash(
    const MapEquality<CellPosition, CellCursorPreview>().hash(cells),
    const MapEquality<CellEdge, CellEdgeCursorPreview>().hash(cellEdges),
  );
}
