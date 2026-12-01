import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'border_edge_cursor_preview.dart';
import 'cell_cursor_preview.dart';

/// What a click would add or remove across one or more cells or border edges,
/// as the cursor preview shows it; pure domain data for the map to draw.
final class CursorPreview {
  /// Creates a preview of [cells] keyed by cell position and [borderEdges]
  /// keyed by border edge.
  const CursorPreview(this.cells, {this.borderEdges = const {}});

  /// An empty preview: a click would change nothing and nothing is drawn.
  static const none = CursorPreview({});

  /// Per-cell placement and erase previews, by cell position.
  final Map<CellPosition, CellCursorPreview> cells;

  /// Per-edge placement and erase previews, by border edge.
  final Map<BorderEdge, BorderEdgeCursorPreview> borderEdges;

  /// Whether neither cells nor border edges have any preview visuals.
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
