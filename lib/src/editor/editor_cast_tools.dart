import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'clue_dialog.dart';
import 'edit_person_dialog.dart';
import 'edited_clue.dart';
import 'person_list_tile.dart';
import 'puzzle_editor_controller.dart';

class EditorCastTools extends StatelessWidget {
  const EditorCastTools({super.key, required this.controller});

  final PuzzleEditorController controller;

  Future<void> _editClue(BuildContext context, Person person) async {
    final puzzle = controller.puzzle;
    final preview = controller.solutionPreview;
    final editedClue = await showDialog<EditedClue>(
      context: context,
      builder: (context) => ClueDialog(
        person: person,
        persons: puzzle.persons,
        columnCount: puzzle.columnCount,
        rowCount: puzzle.rowCount,
        rooms: computeRooms(puzzle),
        conflictingConditionIndices: preview.conflictingConditionIndices(
          person.id,
        ),
        redundantConditionIndices: preview.redundantConditionIndices(person.id),
      ),
    );
    if (editedClue == null) return;
    controller.changeClue(person.id, editedClue.clue);
  }

  Future<void> _editPerson(BuildContext context, Person person) async {
    final isRemovable = person == controller.lastSuspect;
    final editedPerson = await showDialog<Person>(
      context: context,
      builder: (context) => EditPersonDialog(
        person: person,
        rerolled: controller.rerolledPerson,
        onDelete: isRemovable ? controller.removeLastSuspect : null,
        deleteBlockReason: controller.lastSuspectRemovalBlockReason,
      ),
    );
    if (editedPerson == null) return;
    controller.changePerson(editedPerson);
  }

  Widget _buildTile(BuildContext context, Person person) {
    final preview = controller.solutionPreview;
    return PersonListTile(
      key: ValueKey(person.id),
      person: person,
      persons: controller.puzzle.persons,
      previewVisible: preview.isPersonVisible(person.id),
      candidateCount: preview.candidateCountFor(person.id),
      murderer: preview.murdererId == person.id,
      conflicting: preview.conflictingConditionIndices(person.id).isNotEmpty,
      redundant: preview.redundantConditionIndices(person.id).isNotEmpty,
      onPreviewToggled: () => preview.togglePerson(person.id),
      onEdited: () => _editPerson(context, person),
      onClueTapped: () => _editClue(context, person),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final person in controller.puzzle.persons)
        _buildTile(context, person),
      if (controller.canAddPerson)
        IconButton(
          tooltip: 'Person hinzufügen',
          icon: const Icon(Icons.person_add_outlined),
          onPressed: controller.addPerson,
        ),
    ],
  );
}
