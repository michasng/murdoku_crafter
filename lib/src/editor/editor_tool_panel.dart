import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/tile_leading.dart';
import '../map/index.dart';
import 'character_list_tile.dart';
import 'clue_dialog.dart';
import 'create_area_definition_dialog.dart';
import 'edited_clue.dart';
import 'new_area_definition_settings.dart';
import 'puzzle_editor_controller.dart';
import 'tool/index.dart';

/// Lists the editor's tools: one per area definition, object type and
/// character plus the eraser; creates and deletes area definitions, re-rolls
/// names and edits clues.
class EditorToolPanel extends StatelessWidget {
  /// Creates the panel for [controller], scrolled by [scrollController] if
  /// given.
  const EditorToolPanel({
    super.key,
    required this.controller,
    this.scrollController,
    this.header,
  });

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  /// Scrolls the list, e.g. one of a draggable sheet.
  final ScrollController? scrollController;

  /// Shown above the tools, if given.
  final Widget? header;

  Future<void> _createAreaDefinition(BuildContext context) async {
    final settings = await showDialog<NewAreaDefinitionSettings>(
      context: context,
      builder: (context) => const CreateAreaDefinitionDialog(),
    );
    if (settings == null) return;
    controller.createAreaDefinition(
      name: settings.name,
      texture: settings.texture,
      gender: settings.gender,
    );
  }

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

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => ListView(
      controller: scrollController,
      children: [
        ?header,
        for (final definition in controller.puzzle.areaDefinitions)
          ListTile(
            key: ValueKey(AreaTool(definition.id)),
            leading: AreaTextureSwatch(
              texture: definition.texture,
              sizePixels: tileLeadingSizePixels,
            ),
            title: Text(definition.name),
            selected: controller.selectedTool == AreaTool(definition.id),
            onTap: () => controller.selectTool(AreaTool(definition.id)),
            trailing: IconButton(
              tooltip:
                  controller.areaDefinitionNamingReason(definition.id) ??
                  'Bereich löschen',
              color: Theme.of(context).colorScheme.error,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: controller.isAreaDefinitionDeletable(definition.id)
                  ? () => controller.deleteAreaDefinition(definition.id)
                  : null,
            ),
          ),
        ListTile(
          leading: const TileLeading(child: Icon(Icons.add)),
          title: const Text('Neuer Bereich'),
          onTap: () => _createAreaDefinition(context),
        ),
        const Divider(),
        for (final objectType in ObjectType.values)
          ListTile(
            leading: ObjectPicture(
              objectType: objectType,
              sizePixels: tileLeadingSizePixels,
            ),
            title: Text(objectType.germanNoun),
            selected: controller.selectedTool == ObjectTool(objectType),
            onTap: () => controller.selectTool(ObjectTool(objectType)),
          ),
        const Divider(),
        for (final character in controller.puzzle.characters)
          CharacterListTile(
            key: ValueKey(CharacterTool(character.id)),
            character: character,
            characters: controller.puzzle.characters,
            isSelected: controller.selectedTool == CharacterTool(character.id),
            onSelected: () =>
                controller.selectTool(CharacterTool(character.id)),
            onNameRerolled: () => controller.rerollCharacterName(character.id),
            onClueTapped: () => _editClue(context, character),
            onRemoved: character == controller.lastSuspect
                ? controller.removeLastSuspect
                : null,
            removalBlockReason: controller.lastSuspectRemovalBlockReason,
          ),
        if (controller.canAddCharacter)
          IconButton(
            tooltip: 'Person hinzufügen',
            icon: const Icon(Icons.person_add_outlined),
            onPressed: controller.addCharacter,
          ),
        const Divider(),
        ListTile(
          leading: const TileLeading(child: Icon(Icons.auto_fix_normal)),
          title: const Text('Radierer'),
          selected: controller.selectedTool == const EraserTool(),
          onTap: () => controller.selectTool(const EraserTool()),
        ),
      ],
    ),
  );
}
