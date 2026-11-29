part of 'cursor_preview.dart';

/// A click would change nothing: no cursor preview is drawn.
final class NoCursorPreview extends CursorPreview {
  /// Creates the empty preview.
  const NoCursorPreview();

  @override
  bool operator ==(Object other) => other is NoCursorPreview;

  @override
  int get hashCode => (NoCursorPreview).hashCode;
}
