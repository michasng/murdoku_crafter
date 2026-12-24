import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import 'editor_tool_visual.dart';
import 'tool/index.dart';

// The tool must reference an area definition of the puzzle; its image and label
// serve both the tool panel and the selection preview.
EditorToolVisual resolveEditorToolVisual(EditorTool tool, Puzzle puzzle) =>
    switch (tool) {
      AreaTool(:final areaDefinitionId) => _areaToolVisual(
        puzzle,
        areaDefinitionId,
      ),
      ObjectTool(:final objectType, :final variant, :final orientation) =>
        EditorToolPictureVisual(
          picture: (sizePixels) => ObjectPicture(
            objectType: objectType,
            variant: variant,
            sizePixels: sizePixels,
            orientation: orientation,
          ),
          label: objectType.germanNoun,
        ),
      EraserTool() => const EditorToolIconVisual(
        icon: Icons.auto_fix_normal,
        label: 'Radierer',
      ),
    };

EditorToolVisual _areaToolVisual(Puzzle puzzle, int areaDefinitionId) {
  final definition = puzzle.areaDefinitions.firstWhere(
    (definition) => definition.id == areaDefinitionId,
  );
  return EditorToolPictureVisual(
    picture: (sizePixels) =>
        AreaTextureSwatch(texture: definition.texture, sizePixels: sizePixels),
    label: definition.name,
  );
}
