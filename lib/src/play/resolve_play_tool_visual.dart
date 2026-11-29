import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import 'play_tool_visual.dart';
import 'tool/index.dart';

/// Resolves [tool] against [puzzle] into the image and label shared by the
/// tool panel's tiles and the selection preview; [tool] must name a
/// character of [puzzle].
PlayToolVisual resolvePlayToolVisual(PlayTool tool, Puzzle puzzle) =>
    switch (tool) {
      PlayCharacterTool(:final characterId) => _characterToolVisual(
        puzzle,
        characterId,
      ),
      ExclusionTool() => const PlayToolIconVisual(
        icon: Icons.close,
        label: 'Blockieren',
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
        AvatarPicture(avatar: character.avatar, sizePixels: sizePixels),
    label: formatCharacterName(character),
  );
}
