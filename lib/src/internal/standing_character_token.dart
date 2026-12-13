import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import 'character_badge.dart';

const _heightCellFraction = 1.8;
const _feetLiftCellFraction = 0.25;
const _badgeSizeFraction = 0.4;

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
          bottom: cellSizePixels * _feetLiftCellFraction,
          child: StandingSkinPicture(
            skin: character.skin,
            heightPixels: cellSizePixels * _heightCellFraction,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: CharacterBadge(
            character: character,
            sizePixels: cellSizePixels * _badgeSizeFraction,
          ),
        ),
      ],
    ),
  );
}
