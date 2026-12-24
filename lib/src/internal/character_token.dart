import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/skin_picture.dart';
import 'character_badge.dart';

class CharacterToken extends StatelessWidget {
  const CharacterToken({
    super.key,
    required this.character,
    required this.cellSizePixels,
  });

  final Character character;

  final double cellSizePixels;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      SkinPicture(skin: character.skin, sizePixels: cellSizePixels * 0.8),
      Positioned(
        right: 0,
        bottom: 0,
        child: CharacterBadge(
          character: character,
          sizePixels: cellSizePixels * 0.4,
        ),
      ),
    ],
  );
}
