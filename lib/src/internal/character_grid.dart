import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'printed_character_cell.dart';

const _characterColumnCount = 4;

/// The characters of [puzzle] as rows of printed cells.
class CharacterGrid extends StatelessWidget {
  /// Creates the grid of the characters of [puzzle].
  const CharacterGrid({super.key, required this.puzzle});

  /// The puzzle whose characters are shown.
  final Puzzle puzzle;

  @override
  Widget build(BuildContext context) {
    final characters = puzzle.characters;
    return Column(
      children: [
        for (
          var start = 0;
          start < characters.length;
          start += _characterColumnCount
        )
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (
                var index = start;
                index < start + _characterColumnCount;
                index++
              )
                Expanded(
                  child: index < characters.length
                      ? PrintedCharacterCell(
                          character: characters[index],
                          characters: characters,
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }
}
