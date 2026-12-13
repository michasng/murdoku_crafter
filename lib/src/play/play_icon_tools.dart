import 'package:material_ui/material_ui.dart';

import 'play_session_controller.dart';
import 'resolve_play_tool_visual.dart';
import 'tool/index.dart';

class PlayIconTools extends StatelessWidget {
  const PlayIconTools({super.key, required this.controller});

  final PlaySessionController controller;

  Widget _buildTile(PlayTool tool) {
    final visual = resolvePlayToolVisual(tool, controller.puzzle);
    return ListTile(
      leading: visual.tileLeading,
      title: Text(visual.label),
      selected: controller.selectedTool == tool,
      onTap: () => controller.selectTool(tool),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _buildTile(const ExclusionTool()),
      _buildTile(const PlayEraserTool()),
    ],
  );
}
