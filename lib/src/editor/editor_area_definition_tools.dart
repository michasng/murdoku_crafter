import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/tile_leading.dart';
import 'area_definition_dialog.dart';
import 'area_definition_settings.dart';
import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';
import 'tool/index.dart';

class EditorAreaDefinitionTools extends StatelessWidget {
  const EditorAreaDefinitionTools({super.key, required this.controller});

  final PuzzleEditorController controller;

  Future<void> _createAreaDefinition(BuildContext context) async {
    final settings = await showDialog<AreaDefinitionSettings>(
      context: context,
      builder: (context) => const AreaDefinitionDialog(),
    );
    if (settings == null) return;
    controller.createAreaDefinition(
      name: settings.name,
      texture: settings.texture,
      gender: settings.gender,
    );
  }

  Future<void> _editAreaDefinition(
    BuildContext context,
    AreaDefinition definition,
  ) async {
    final settings = await showDialog<AreaDefinitionSettings>(
      context: context,
      builder: (context) => AreaDefinitionDialog(
        initialDefinition: definition,
        onDelete: () => controller.deleteAreaDefinition(definition.id),
        deleteBlockReason: _deleteBlockReason(definition.id),
      ),
    );
    if (settings == null) return;
    controller.updateAreaDefinition(
      definition.id,
      name: settings.name,
      texture: settings.texture,
      gender: settings.gender,
    );
  }

  String? _deleteBlockReason(int id) {
    if (controller.isAreaDefinitionDeletable(id)) return null;
    return 'Wird im Raster verwendet';
  }

  Widget _buildTile(BuildContext context, AreaDefinition definition) {
    final tool = AreaTool(definition.id);
    final visual = resolveEditorToolVisual(tool, controller.puzzle);
    return ListTile(
      key: ValueKey(tool),
      leading: visual.tileLeading,
      title: Text(visual.label),
      selected: controller.selectedTool == tool,
      onTap: () => controller.selectTool(tool),
      trailing: IconButton(
        tooltip: 'Bereich bearbeiten',
        icon: const Icon(Icons.edit_outlined),
        onPressed: () => _editAreaDefinition(context, definition),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final definition in controller.puzzle.areaDefinitions)
        _buildTile(context, definition),
      ListTile(
        leading: const TileLeading(child: Icon(Icons.add)),
        title: const Text('Neuer Bereich'),
        onTap: () => _createAreaDefinition(context),
      ),
    ],
  );
}
