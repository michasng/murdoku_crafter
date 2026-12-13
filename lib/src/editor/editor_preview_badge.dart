import 'package:material_ui/material_ui.dart';

import '../internal/preview_badge_card.dart';
import '../internal/preview_semantics.dart';
import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';
import 'tool/index.dart';

class EditorPreviewBadge extends StatelessWidget {
  const EditorPreviewBadge({
    super.key,
    required this.controller,
    this.onRotateCounterClockwise,
    this.onRotateClockwise,
  });

  final PuzzleEditorController controller;

  final VoidCallback? onRotateCounterClockwise;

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
