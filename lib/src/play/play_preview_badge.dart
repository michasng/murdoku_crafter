import 'package:material_ui/material_ui.dart';

import '../internal/preview_badge_card.dart';
import 'play_session_controller.dart';
import 'play_tool_visual.dart';
import 'resolve_play_tool_visual.dart';

/// The preview badge over the play map: the image and name of the selected
/// tool, updated on every selection change.
class PlayPreviewBadge extends StatelessWidget {
  /// Creates the badge showing the [controller]'s selected tool.
  const PlayPreviewBadge({super.key, required this.controller});

  /// Holds the game's progress and the selected tool.
  final PlaySessionController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final visual = resolvePlayToolVisual(
        controller.selectedTool,
        controller.puzzle,
      );
      return PreviewBadgeCard(
        image: switch (visual) {
          PlayToolPictureVisual() => visual.picture(
            previewBadgeImageSizePixels,
          ),
          PlayToolIconVisual() => Icon(
            visual.icon,
            size: previewBadgeImageSizePixels,
          ),
        },
        label: visual.label,
      );
    },
  );
}
