part of 'cursor_preview_visual.dart';

/// The close icon of an exclusion mark.
final class ExclusionIconVisual extends CursorPreviewVisual {
  /// Creates the visual of the exclusion mark.
  const ExclusionIconVisual();

  @override
  bool operator ==(Object other) => other is ExclusionIconVisual;

  @override
  int get hashCode => (ExclusionIconVisual).hashCode;
}
