import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'character_list_tile.dart';
import 'clue_dialog.dart';
import 'edit_character_dialog.dart';
import 'edited_clue.dart';
import 'puzzle_editor_controller.dart';

class EditorCastTools extends StatelessWidget {
  const EditorCastTools({super.key, required this.controller});

  final PuzzleEditorController controller;

  Future<void> _editClue(BuildContext context, Character character) async {
    final puzzle = controller.puzzle;
    final preview = controller.solutionPreview;
    final editedClue = await showDialog<EditedClue>(
      context: context,
      builder: (context) => ClueDialog(
        character: character,
        characters: puzzle.characters,
        columnCount: puzzle.columnCount,
        rowCount: puzzle.rowCount,
        rooms: computeRooms(puzzle),
        conflictingConditionIndices: preview.conflictingConditionIndices(
          character.id,
        ),
        redundantConditionIndices: preview.redundantConditionIndices(
          character.id,
        ),
      ),
    );
    if (editedClue == null) return;
    controller.changeClue(character.id, editedClue.clue);
  }

  Future<void> _editCharacter(BuildContext context, Character character) async {
    final isRemovable = character == controller.lastSuspect;
    final editedCharacter = await showDialog<Character>(
      context: context,
      builder: (context) => EditCharacterDialog(
        character: character,
        rerolled: controller.rerolledCharacter,
        onDelete: isRemovable ? controller.removeLastSuspect : null,
        deleteBlockReason: controller.lastSuspectRemovalBlockReason,
      ),
    );
    if (editedCharacter == null) return;
    controller.changeCharacter(editedCharacter);
  }

  Widget _buildTile(BuildContext context, Character character) {
    final preview = controller.solutionPreview;
    return CharacterListTile(
      key: ValueKey(character.id),
      character: character,
      characters: controller.puzzle.characters,
      previewVisible: preview.isCharacterVisible(character.id),
      candidateCount: preview.candidateCountFor(character.id),
      murderer: preview.murdererId == character.id,
      conflicting: preview.conflictingConditionIndices(character.id).isNotEmpty,
      redundant: preview.redundantConditionIndices(character.id).isNotEmpty,
      onPreviewToggled: () => preview.toggleCharacter(character.id),
      onEdited: () => _editCharacter(context, character),
      onClueTapped: () => _editClue(context, character),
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
