import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'printed_character_cell.dart';

const _characterColumnCount = 4;
const _cardSpacingPoints = 3.0;
const _cardCornerRadiusPoints = 12.0;

class CharacterGrid extends StatelessWidget {
  const CharacterGrid({super.key, required this.puzzle});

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
                      ? Padding(
                          padding: const EdgeInsets.all(_cardSpacingPoints),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                              borderRadius: BorderRadius.circular(
                                _cardCornerRadiusPoints,
                              ),
                            ),
                            child: PrintedCharacterCell(
                              character: characters[index],
                              characters: characters,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }
}
