import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'cell_cursor_preview.dart';

/// What a click would add or remove across one or more cells, as the cursor
/// preview shows it; pure domain data for the map to draw.
final class CursorPreview {
  /// Creates a preview of [cells] keyed by their position.
  const CursorPreview(this.cells);

  /// An empty preview: a click would change nothing and nothing is drawn.
  static const none = CursorPreview({});

  /// Per-cell placement and erase previews, by cell position.
  final Map<CellPosition, CellCursorPreview> cells;

  /// Whether no cell has any preview visuals.
  bool get isEmpty => cells.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is CursorPreview &&
      const MapEquality<CellPosition, CellCursorPreview>().equals(
        other.cells,
        cells,
      );

  @override
  int get hashCode =>
      const MapEquality<CellPosition, CellCursorPreview>().hash(cells);
}
