import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import 'clue_text.dart';

const _avatarSizePoints = 48.0;
const _gapPoints = 2.0;
const _paddingPoints = 4.0;

/// One character on the printed puzzle: avatar, bold name and clue text,
/// stacked and centered.
class PrintedCharacterCell extends StatelessWidget {
  /// Creates the cell of [character]; clues name others from [characters].
  const PrintedCharacterCell({
    super.key,
    required this.character,
    required this.characters,
  });

  /// The character shown.
  final Character character;

  /// All characters of the puzzle.
  final List<Character> characters;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.all(_paddingPoints),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _gapPoints,
        children: [
          AvatarPicture(
            avatar: character.avatar,
            sizePixels: _avatarSizePoints,
          ),
          Text(
            formatCharacterName(character),
            textAlign: TextAlign.center,
            style: textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          ClueText(
            clue: character.clue,
            owner: character,
            characters: characters,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
