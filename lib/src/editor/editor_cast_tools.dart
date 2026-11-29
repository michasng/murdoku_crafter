import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'character_list_tile.dart';
import 'clue_dialog.dart';
import 'edited_clue.dart';
import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';
import 'tool/index.dart';

/// The tools of the puzzle's cast plus the button adding another person;
/// a suspect's clue is edited from their tile.
class EditorCastTools extends StatelessWidget {
  /// Creates the section for [controller].
  const EditorCastTools({super.key, required this.controller});

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  Future<void> _editClue(BuildContext context, Character character) async {
    final puzzle = controller.puzzle;
    final editedClue = await showDialog<EditedClue>(
      context: context,
      builder: (context) => ClueDialog(
        character: character,
        characters: puzzle.characters,
        columnCount: puzzle.columnCount,
        rowCount: puzzle.rowCount,
        areaDefinitions: puzzle.areaDefinitions,
      ),
    );
    if (editedClue == null) return;
    controller.changeClue(character.id, editedClue.clue);
  }

  Widget _buildTile(BuildContext context, Character character) {
    final tool = CharacterTool(character.id);
    return CharacterListTile(
      key: ValueKey(tool),
      character: character,
      characters: controller.puzzle.characters,
      visual: resolveEditorToolVisual(tool, controller.puzzle),
      isSelected: controller.selectedTool == tool,
      onSelected: () => controller.selectTool(tool),
      onRerolled: () => controller.rerollCharacter(character.id),
      onClueTapped: () => _editClue(context, character),
      onRemoved: character == controller.lastSuspect
          ? controller.removeLastSuspect
          : null,
      removalBlockReason: controller.lastSuspectRemovalBlockReason,
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final character in controller.puzzle.characters)
        _buildTile(context, character),
      if (controller.canAddCharacter)
        IconButton(
          tooltip: 'Person hinzufügen',
          icon: const Icon(Icons.person_add_outlined),
          onPressed: controller.addCharacter,
        ),
    ],
  );
}
