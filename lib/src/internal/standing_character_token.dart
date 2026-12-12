import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/standing_skin_picture.dart';
import 'character_badge.dart';

const _heightCellFraction = 1.8;
const _feetLiftCellFraction = 0.25;
const _badgeSizeFraction = 0.4;

/// A character standing in full on a cell: taller than the cell, its feet
/// slightly above the cell's bottom, with its initial on a badge.
class StandingCharacterToken extends StatelessWidget {
  /// Creates the standing token of [character] on a cell of [cellSizePixels].
  const StandingCharacterToken({
    super.key,
    required this.character,
    required this.cellSizePixels,
  });

  /// The placed character.
  final Character character;

  /// The width and height of the cell.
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
