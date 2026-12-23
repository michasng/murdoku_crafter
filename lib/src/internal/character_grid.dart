import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'printed_character_cell.dart';

const cardCornerRadiusPoints = 12.0;

class CharacterGrid extends StatelessWidget {
  const CharacterGrid({super.key, required this.puzzle});

  final Puzzle puzzle;

  @override
  Widget build(BuildContext context) {
    const columnCount = 4;
    final characters = puzzle.characters;
    return Column(
      children: [
        for (var start = 0; start < characters.length; start += columnCount)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = start; index < start + columnCount; index++)
                Expanded(
                  child: index < characters.length
                      ? Padding(
                          padding: const EdgeInsets.all(3.0),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                              borderRadius: BorderRadius.circular(
                                cardCornerRadiusPoints,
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
