import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import '../theme/index.dart';
import 'clue_text.dart';

const _skinSizePoints = 48.0;
const _nameFontSizePoints = 20.0;
const _gapPoints = 2.0;
const _paddingPoints = 4.0;

class PrintedCharacterCell extends StatelessWidget {
  const PrintedCharacterCell({
    super.key,
    required this.character,
    required this.characters,
  });

  final Character character;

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
          SkinPicture(skin: character.skin, sizePixels: _skinSizePoints),
          Text(
            formatCharacterName(character),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: pixelFontFamily,
              fontSize: _nameFontSizePoints,
              fontWeight: FontWeight.normal,
              height: pixelFontLineHeight,
              color: color,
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
