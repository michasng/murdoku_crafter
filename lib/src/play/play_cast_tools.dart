import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_text.dart';
import 'play_session_controller.dart';
import 'resolve_play_tool_visual.dart';
import 'tool/index.dart';

class PlayCastTools extends StatelessWidget {
  const PlayCastTools({super.key, required this.controller});

  final PlaySessionController controller;

  Widget _buildTile(Person person) {
    final tool = PlayPersonTool(person.id);
    final visual = resolvePlayToolVisual(tool, controller.puzzle);
    return ListTile(
      leading: visual.tileLeading,
      title: Text(visual.label),
      subtitle: ClueText(
        clue: person.clue,
        owner: person,
        persons: controller.puzzle.persons,
      ),
      selected: controller.selectedTool == tool,
      onTap: () => controller.selectTool(tool),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final person in controller.puzzle.persons) _buildTile(person),
    ],
  );
}
