import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/skin_picture.dart';
import 'character_badge.dart';

const _skinSizeFraction = 0.8;
const _badgeSizeFraction = 0.4;

/// A character placed on a cell: its skin cutout with its initial on a badge.
class CharacterToken extends StatelessWidget {
  /// Creates the token of [character] filling a cell of [cellSizePixels].
  const CharacterToken({
    super.key,
    required this.character,
    required this.cellSizePixels,
  });

  /// The placed character.
  final Character character;

  /// The width and height of the cell.
  final double cellSizePixels;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      SkinPicture(
        skin: character.skin,
        sizePixels: cellSizePixels * _skinSizeFraction,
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
  );
}
