import 'package:collection/collection.dart';

import 'cursor_preview_visual.dart';

/// What a click would add or remove at one cell, as the cursor preview
/// shows it: [placed] visuals are drawn at half opacity over the cell, and
/// [erased] visuals are drawn at half opacity while suppressing their
/// matching solid rendering.
final class CellCursorPreview {
  /// Creates a cell preview with [placed] and [erased] visuals.
  const CellCursorPreview({this.placed = const {}, this.erased = const {}});

  /// The visuals the click adds at this cell.
  final Set<CursorPreviewVisual> placed;

  /// The visuals the click removes at this cell; doubles as the
  /// suppression set.
  final Set<CursorPreviewVisual> erased;

  /// Whether this cell has neither placed nor erased visuals.
  bool get isEmpty => placed.isEmpty && erased.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is CellCursorPreview &&
      const SetEquality<CursorPreviewVisual>().equals(other.placed, placed) &&
      const SetEquality<CursorPreviewVisual>().equals(other.erased, erased);

  @override
  int get hashCode => Object.hash(
    const SetEquality<CursorPreviewVisual>().hash(placed),
    const SetEquality<CursorPreviewVisual>().hash(erased),
  );
}
