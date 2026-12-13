import 'package:material_ui/material_ui.dart';

import '../internal/preview_badge_card.dart';
import '../internal/preview_semantics.dart';
import 'play_session_controller.dart';
import 'resolve_play_tool_visual.dart';

class PlayPreviewBadge extends StatelessWidget {
  const PlayPreviewBadge({super.key, required this.controller});

  final PlaySessionController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final visual = resolvePlayToolVisual(
        controller.selectedTool,
        controller.puzzle,
      );
      return PreviewSemantics(
        label: visual.label,
        child: PreviewBadgeCard(
          image: visual.image(previewBadgeImageSizePixels),
          label: visual.label,
        ),
      );
    },
  );
}
