import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import 'play_tool_visual.dart';
import 'tool/index.dart';

PlayToolVisual resolvePlayToolVisual(PlayTool tool, Puzzle puzzle) =>
    switch (tool) {
      PlayCharacterTool(:final characterId) => _characterToolVisual(
        puzzle,
        characterId,
      ),
      ExclusionTool() => const PlayToolIconVisual(
        icon: Icons.close,
        label: 'Ausschließen',
      ),
      PlayEraserTool() => const PlayToolIconVisual(
        icon: Icons.auto_fix_normal,
        label: 'Radierer',
      ),
    };

PlayToolVisual _characterToolVisual(Puzzle puzzle, int characterId) {
  final character = puzzle.characters.firstWhere(
    (character) => character.id == characterId,
  );
  return PlayToolPictureVisual(
    picture: (sizePixels) =>
        SkinPicture(skin: character.skin, sizePixels: sizePixels),
    label: formatCharacterName(character),
  );
}
