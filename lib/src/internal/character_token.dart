import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/avatar_picture.dart';

const _avatarSizeFraction = 0.8;
const _badgeSizeFraction = 0.4;
const _badgeFontSizeFraction = 0.7;

/// A character placed on a cell: its avatar with its initial on a badge.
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
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final badgeSizePixels = cellSizePixels * _badgeSizeFraction;
    return Stack(
      alignment: Alignment.center,
      children: [
        AvatarPicture(
          avatar: character.avatar,
          sizePixels: cellSizePixels * _avatarSizeFraction,
        ),
        Positioned(
          right: 0,
          bottom: 0,
          width: badgeSizePixels,
          height: badgeSizePixels,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              shape: BoxShape.circle,
              border: Border.all(color: colorScheme.onSurface),
            ),
            child: Center(
              child: Text(
                character.initial,
                style: TextStyle(
                  fontSize: badgeSizePixels * _badgeFontSizeFraction,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
