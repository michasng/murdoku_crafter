import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_text.dart';
import 'play_session_controller.dart';
import 'resolve_play_tool_visual.dart';
import 'tool/index.dart';

/// The tools of the puzzle's cast, each with the person's clue.
class PlayCastTools extends StatelessWidget {
  /// Creates the section for [controller].
  const PlayCastTools({super.key, required this.controller});

  /// Holds the game's progress and the selected tool.
  final PlaySessionController controller;

  Widget _buildTile(Character character) {
    final tool = PlayCharacterTool(character.id);
    final visual = resolvePlayToolVisual(tool, controller.puzzle);
    return ListTile(
      leading: visual.tileLeading,
      title: Text(visual.label),
      subtitle: ClueText(
        clue: character.clue,
        owner: character,
        characters: controller.puzzle.characters,
      ),
      selected: controller.selectedTool == tool,
      onTap: () => controller.selectTool(tool),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final character in controller.puzzle.characters)
        _buildTile(character),
    ],
  );
}
