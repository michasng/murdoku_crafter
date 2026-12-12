import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import 'editor_tool_visual.dart';
import 'tool/index.dart';

/// Resolves [tool] against [puzzle] into the image and label shared by the
/// tool panel's tiles and the selection preview; [tool] must name a room
/// definition or character of [puzzle].
EditorToolVisual resolveEditorToolVisual(EditorTool tool, Puzzle puzzle) =>
    switch (tool) {
      RoomTool(:final roomDefinitionId) => _roomToolVisual(
        puzzle,
        roomDefinitionId,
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
      CharacterTool(:final characterId) => _characterToolVisual(
        puzzle,
        characterId,
      ),
      EraserTool() => const EditorToolIconVisual(
        icon: Icons.auto_fix_normal,
        label: 'Radierer',
      ),
    };

EditorToolVisual _roomToolVisual(Puzzle puzzle, int roomDefinitionId) {
  final definition = puzzle.roomDefinitions.firstWhere(
    (definition) => definition.id == roomDefinitionId,
  );
  return EditorToolPictureVisual(
    picture: (sizePixels) =>
        RoomTextureSwatch(texture: definition.texture, sizePixels: sizePixels),
    label: definition.name,
  );
}

EditorToolVisual _characterToolVisual(Puzzle puzzle, int characterId) {
  final character = puzzle.characters.firstWhere(
    (character) => character.id == characterId,
  );
  return EditorToolPictureVisual(
    picture: (sizePixels) =>
        AvatarPicture(avatar: character.avatar, sizePixels: sizePixels),
    label: formatCharacterName(character),
  );
}
