import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'border_edge_cursor_preview.dart';
import 'cell_cursor_preview.dart';

final class CursorPreview {
  const CursorPreview(this.cells, {this.borderEdges = const {}});

  static const none = CursorPreview({});

  final Map<CellPosition, CellCursorPreview> cells;

  final Map<BorderEdge, BorderEdgeCursorPreview> borderEdges;

  bool get isEmpty => cells.isEmpty && borderEdges.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is CursorPreview &&
      const MapEquality<CellPosition, CellCursorPreview>().equals(
        other.cells,
        cells,
      ) &&
      const MapEquality<BorderEdge, BorderEdgeCursorPreview>().equals(
        other.borderEdges,
        borderEdges,
      );

  @override
  int get hashCode => Object.hash(
    const MapEquality<CellPosition, CellCursorPreview>().hash(cells),
    const MapEquality<BorderEdge, BorderEdgeCursorPreview>().hash(borderEdges),
  );
}
