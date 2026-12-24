import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import '../theme/index.dart';
import 'clue_text.dart';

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
      padding: const EdgeInsets.all(4.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 2.0,
        children: [
          SkinPicture(skin: character.skin, sizePixels: 48.0),
          Text(
            formatCharacterName(character),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: pixelFontFamily,
              fontSize: 20.0,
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
