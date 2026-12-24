import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import 'play_tool_visual.dart';
import 'tool/index.dart';

PlayToolVisual resolvePlayToolVisual(PlayTool tool, Puzzle puzzle) =>
    switch (tool) {
      PlayPersonTool(:final personId) => _personToolVisual(puzzle, personId),
      ExclusionTool() => const PlayToolIconVisual(
        icon: Icons.close,
        label: 'Ausschließen',
      ),
      PlayEraserTool() => const PlayToolIconVisual(
        icon: Icons.auto_fix_normal,
        label: 'Radierer',
      ),
    };

PlayToolVisual _personToolVisual(Puzzle puzzle, int personId) {
  final person = puzzle.persons.firstWhere((person) => person.id == personId);
  return PlayToolPictureVisual(
    picture: (sizePixels) =>
        SkinPicture(skin: person.skin, sizePixels: sizePixels),
    label: formatPersonName(person),
  );
}
