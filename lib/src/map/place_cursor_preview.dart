part of 'cursor_preview.dart';

/// A click would add [visual] over the hovered cell: the map draws it at
/// half opacity; nothing it replaces is suppressed.
final class PlaceCursorPreview extends CursorPreview {
  /// Creates the preview of the visual the click adds.
  const PlaceCursorPreview(this.visual);

  /// The visual the click adds.
  final CursorPreviewVisual visual;

  @override
  bool operator ==(Object other) =>
      other is PlaceCursorPreview && other.visual == visual;

  @override
  int get hashCode => visual.hashCode;
}
