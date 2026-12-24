import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import '../theme/index.dart';
import 'print_horizontal_margins.dart';
import 'puzzle_sheet.dart';

typedef SolutionSheetEntry = ({int ordinal, Puzzle puzzle});

class SolutionSheet extends StatelessWidget {
  const SolutionSheet({
    super.key,
    required this.entries,
    this.first = false,
    this.horizontalMargins = PrintHorizontalMargins.defaultMargins,
  }) : assert(entries.length > 0 && entries.length <= maximumEntryCount);

  static const _columnCount = 2;

  static const _rowCount = 2;

  static const maximumEntryCount = _columnCount * _rowCount;

  final List<SolutionSheetEntry> entries;

  final bool first;

  final PrintHorizontalMargins horizontalMargins;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: PuzzleSheet.widthPoints,
      height: PuzzleSheet.heightPoints,
      child: Padding(
        padding: horizontalMargins.toEdgeInsets(),
        child: Column(
          spacing: 10,
          children: [
            if (first)
              Text(
                'Lösungen',
                style: TextStyle(
                  fontFamily: pixelFontFamily,
                  fontSize: 44,
                  fontWeight: FontWeight.normal,
                  height: pixelFontLineHeight,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            for (var row = 0; row < _rowCount; row++)
              Expanded(
                child: Row(
                  spacing: 10,
                  children: [
                    for (var column = 0; column < _columnCount; column++)
                      Expanded(child: _slot(row * _columnCount + column)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _slot(int index) => index < entries.length
      ? _Solution(entry: entries[index])
      : const SizedBox.shrink();
}

class _Solution extends StatelessWidget {
  const _Solution({required this.entry});

  final SolutionSheetEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final puzzle = entry.puzzle;
    final positions = puzzle.solution?.positionsByCharacterId ?? const {};
    final murderer = puzzle.solution == null
        ? null
        : findMurderer(puzzle, puzzle.solution!);
    final textStyle = theme.textTheme.titleMedium?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    return Column(
      spacing: 10,
      children: [
        Text(
          '${entry.ordinal}. ${puzzle.name}',
          style: TextStyle(
            fontFamily: pixelFontFamily,
            fontSize: 24,
            fontWeight: FontWeight.normal,
            height: pixelFontLineHeight,
            color: theme.colorScheme.onSurface,
          ),
        ),
        if (murderer != null)
          Text(
            '${murderer.gender == Gender.woman ? 'Mörderin' : 'Mörder'}: '
            '${murderer.name}',
            style: textStyle,
          ),
        Expanded(
          child: PuzzleGridView(
            puzzle: puzzle,
            placements: {
              for (final character in puzzle.characters)
                ?positions[character.id]: character,
            },
            alignment: Alignment.topCenter,
          ),
        ),
      ],
    );
  }
}
