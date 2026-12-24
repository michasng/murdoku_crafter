import 'package:collection/collection.dart';

import 'cursor_preview_visual.dart';

final class CellCursorPreview {
  const CellCursorPreview({this.placed = const {}, this.erased = const {}});

  final Set<CursorPreviewVisual> placed;

  // Also suppresses the solid rendering of these visuals, so the preview replaces them.
  final Set<CursorPreviewVisual> erased;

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
