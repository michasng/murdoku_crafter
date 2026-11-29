import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/tile_leading.dart';
import 'create_area_definition_dialog.dart';
import 'new_area_definition_settings.dart';
import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';
import 'tool/index.dart';

/// The tools of the puzzle's area definitions plus the one creating another
/// area definition.
class EditorAreaDefinitionTools extends StatelessWidget {
  /// Creates the section for [controller].
  const EditorAreaDefinitionTools({super.key, required this.controller});

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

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
        tooltip:
            controller.areaDefinitionNamingReason(definition.id) ??
            'Bereich löschen',
        color: Theme.of(context).colorScheme.error,
        icon: const Icon(Icons.delete_outline_rounded),
        onPressed: controller.isAreaDefinitionDeletable(definition.id)
            ? () => controller.deleteAreaDefinition(definition.id)
            : null,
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
