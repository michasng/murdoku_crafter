import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import 'character_badge.dart';

class StandingCharacterToken extends StatelessWidget {
  const StandingCharacterToken({
    super.key,
    required this.character,
    required this.cellSizePixels,
  });

  final Character character;

  final double cellSizePixels;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: cellSizePixels,
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Positioned(
          bottom: cellSizePixels * 0.25,
          child: StandingSkinPicture(
            skin: character.skin,
            heightPixels: cellSizePixels * 1.8,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: CharacterBadge(
            character: character,
            sizePixels: cellSizePixels * 0.4,
          ),
        ),
      ],
    ),
  );
}
