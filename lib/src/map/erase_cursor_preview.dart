part of 'cursor_preview.dart';

/// A click would remove [visuals]: the map draws them at half opacity and
/// omits their solid rendering while the cell is hovered.
final class EraseCursorPreview extends CursorPreview {
  /// Creates the preview of the visuals the click removes.
  const EraseCursorPreview(this.visuals);

  /// The visuals the click removes; doubles as the suppression set.
  final Set<CursorPreviewVisual> visuals;

  @override
  bool operator ==(Object other) =>
      other is EraseCursorPreview &&
      const SetEquality<CursorPreviewVisual>().equals(other.visuals, visuals);

  @override
  int get hashCode => Object.hashAll(visuals);
}
