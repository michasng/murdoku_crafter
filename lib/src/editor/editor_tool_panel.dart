import 'package:material_ui/material_ui.dart';

import '../map/index.dart';
import 'create_area_definition_dialog.dart';
import 'new_area_definition_settings.dart';
import 'puzzle_editor_controller.dart';
import 'tool/index.dart';

const _swatchSizePixels = 32.0;

/// Lists the editor's tools: one per area definition plus the eraser; creates
/// and deletes area definitions.
class EditorToolPanel extends StatelessWidget {
  /// Creates the panel for [controller].
  const EditorToolPanel({super.key, required this.controller});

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
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => ListView(
      children: [
        for (final definition in controller.puzzle.areaDefinitions)
          ListTile(
            key: ValueKey(definition.id),
            leading: AreaTextureSwatch(
              texture: definition.texture,
              sizePixels: _swatchSizePixels,
            ),
            title: Text(definition.name),
            selected: controller.selectedTool == AreaTool(definition.id),
            onTap: () => controller.selectTool(AreaTool(definition.id)),
            trailing: IconButton(
              tooltip: 'Bereich löschen',
              icon: const Icon(Icons.delete_outline),
              onPressed: controller.isAreaDefinitionDeletable(definition.id)
                  ? () => controller.deleteAreaDefinition(definition.id)
                  : null,
            ),
          ),
        ListTile(
          leading: const Icon(Icons.auto_fix_normal),
          title: const Text('Radierer'),
          selected: controller.selectedTool == const EraserTool(),
          onTap: () => controller.selectTool(const EraserTool()),
        ),
        ListTile(
          leading: const Icon(Icons.add),
          title: const Text('Neuer Bereich'),
          onTap: () => _createAreaDefinition(context),
        ),
      ],
    ),
  );
}
