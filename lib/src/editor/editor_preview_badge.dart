import 'package:material_ui/material_ui.dart';

import '../internal/preview_badge_card.dart';
import 'editor_tool_visual.dart';
import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';

/// The preview badge over the editor's map: the image and name of the
/// selected tool, updated on every selection change.
class EditorPreviewBadge extends StatelessWidget {
  /// Creates the badge showing the [controller]'s selected tool.
  const EditorPreviewBadge({super.key, required this.controller});

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final visual = resolveEditorToolVisual(
        controller.selectedTool,
        controller.puzzle,
      );
      return PreviewBadgeCard(
        image: switch (visual) {
          EditorToolPictureVisual() => visual.picture(
            previewBadgeImageSizePixels,
          ),
          EditorToolIconVisual() => Icon(
            visual.icon,
            size: previewBadgeImageSizePixels,
          ),
        },
        label: visual.label,
      );
    },
  );
}
