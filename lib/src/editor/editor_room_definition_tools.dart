import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/tile_leading.dart';
import 'create_room_definition_dialog.dart';
import 'new_room_definition_settings.dart';
import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';
import 'tool/index.dart';

/// The tools of the puzzle's room definitions plus the one creating another
/// room definition.
class EditorRoomDefinitionTools extends StatelessWidget {
  /// Creates the section for [controller].
  const EditorRoomDefinitionTools({super.key, required this.controller});

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  Future<void> _createRoomDefinition(BuildContext context) async {
    final settings = await showDialog<NewRoomDefinitionSettings>(
      context: context,
      builder: (context) => const CreateRoomDefinitionDialog(),
    );
    if (settings == null) return;
    controller.createRoomDefinition(
      name: settings.name,
      texture: settings.texture,
      gender: settings.gender,
    );
  }

  Widget _buildTile(BuildContext context, RoomDefinition definition) {
    final tool = RoomTool(definition.id);
    final visual = resolveEditorToolVisual(tool, controller.puzzle);
    return ListTile(
      key: ValueKey(tool),
      leading: visual.tileLeading,
      title: Text(visual.label),
      selected: controller.selectedTool == tool,
      onTap: () => controller.selectTool(tool),
      trailing: IconButton(
        tooltip:
            controller.roomDefinitionNamingReason(definition.id) ??
            'Raum löschen',
        color: Theme.of(context).colorScheme.error,
        icon: const Icon(Icons.delete_outline_rounded),
        onPressed: controller.isRoomDefinitionDeletable(definition.id)
            ? () => controller.deleteRoomDefinition(definition.id)
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final definition in controller.puzzle.roomDefinitions)
        _buildTile(context, definition),
      ListTile(
        leading: const TileLeading(child: Icon(Icons.add)),
        title: const Text('Neuer Raum'),
        onTap: () => _createRoomDefinition(context),
      ),
    ],
  );
}
