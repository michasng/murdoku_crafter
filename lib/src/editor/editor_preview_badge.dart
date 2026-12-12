import 'package:material_ui/material_ui.dart';

import '../internal/preview_badge_card.dart';
import '../internal/preview_semantics.dart';
import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';
import 'tool/index.dart';

/// The preview badge over the editor's map: the image and name of the
/// selected tool, updated on every selection change, with rotation buttons
/// when a rotatable multi-cell object is selected.
class EditorPreviewBadge extends StatelessWidget {
  /// Creates the badge showing the [controller]'s selected tool.
  const EditorPreviewBadge({
    super.key,
    required this.controller,
    this.onRotateCounterClockwise,
    this.onRotateClockwise,
  });

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  /// Rotates the selected multi-cell object 90 degrees counter-clockwise.
  final VoidCallback? onRotateCounterClockwise;

  /// Rotates the selected multi-cell object 90 degrees clockwise.
  final VoidCallback? onRotateClockwise;

  bool get _isRotatableSelection => switch (controller.selectedTool) {
    ObjectTool(:final objectType, :final variant) =>
      objectType.isRotatable && variant.isMultiCell,
    _ => false,
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final visual = resolveEditorToolVisual(
        controller.selectedTool,
        controller.puzzle,
      );
      if (!_isRotatableSelection) {
        return PreviewSemantics(
          label: visual.label,
          child: PreviewBadgeCard(
            image: visual.image(previewBadgeImageSizePixels),
            label: visual.label,
          ),
        );
      }
      return PreviewBadgeCard(
        image: visual.image(previewBadgeImageSizePixels),
        label: visual.label,
        leading: IconButton(
          icon: const Icon(Icons.rotate_left_rounded),
          tooltip: 'Gegen den Uhrzeigersinn drehen',
          onPressed: onRotateCounterClockwise,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.rotate_right_rounded),
          tooltip: 'Im Uhrzeigersinn drehen',
          onPressed: onRotateClockwise,
        ),
      );
    },
  );
}
