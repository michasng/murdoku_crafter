import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/tile_leading.dart';
import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';
import 'room_definition_dialog.dart';
import 'room_definition_settings.dart';
import 'tool/index.dart';

/// The tools of the puzzle's room definitions plus the one creating another
/// room definition.
class EditorRoomDefinitionTools extends StatelessWidget {
  /// Creates the section for [controller].
  const EditorRoomDefinitionTools({super.key, required this.controller});

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  Future<void> _createRoomDefinition(BuildContext context) async {
    final settings = await showDialog<RoomDefinitionSettings>(
      context: context,
      builder: (context) => const RoomDefinitionDialog(),
    );
    if (settings == null) return;
    controller.createRoomDefinition(
      name: settings.name,
      texture: settings.texture,
      gender: settings.gender,
    );
  }

  Future<void> _editRoomDefinition(
    BuildContext context,
    RoomDefinition definition,
  ) async {
    final settings = await showDialog<RoomDefinitionSettings>(
      context: context,
      builder: (context) => RoomDefinitionDialog(
        initialDefinition: definition,
        onDelete: () => controller.deleteRoomDefinition(definition.id),
        deleteBlockedReason: _deleteBlockedReason(definition.id),
      ),
    );
    if (settings == null) return;
    controller.updateRoomDefinition(
      definition.id,
      name: settings.name,
      texture: settings.texture,
      gender: settings.gender,
    );
  }

  String? _deleteBlockedReason(int id) {
    if (controller.isRoomDefinitionDeletable(id)) return null;
    return controller.roomDefinitionNamingReason(id) ??
        'Wird auf der Karte verwendet';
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
        tooltip: 'Raum bearbeiten',
        icon: const Icon(Icons.edit_outlined),
        onPressed: () => _editRoomDefinition(context, definition),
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
