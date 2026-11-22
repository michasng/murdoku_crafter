import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/printed_character_cell.dart';
import '../map/index.dart';

const _marginPoints = 42.5;
const _characterColumnCount = 4;

/// Shows one puzzle as an A4 portrait page: its name and characters in the
/// top half and its empty map in the bottom half.
class PuzzleSheet extends StatelessWidget {
  /// Creates the page of [puzzle].
  const PuzzleSheet({super.key, required this.puzzle});

  /// The width of an A4 page in PDF points.
  static const widthPoints = 595.0;

  /// The height of an A4 page in PDF points.
  static const heightPoints = 842.0;

  /// The puzzle shown.
  final Puzzle puzzle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: widthPoints,
      height: heightPoints,
      child: Padding(
        padding: const EdgeInsets.all(_marginPoints),
        child: Column(
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(
                    puzzle.name,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: _CharacterGrid(puzzle: puzzle),
                  ),
                ],
              ),
            ),
            Expanded(
              child: MapView(puzzle: puzzle, alignment: Alignment.topCenter),
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterGrid extends StatelessWidget {
  const _CharacterGrid({required this.puzzle});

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
