import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';

const _marginPoints = 42.5;
const _spacingPoints = 8.0;
const _solutionsPerSheet = 2;

typedef SolutionSheetEntry = ({int ordinal, Puzzle puzzle});

class SolutionSheet extends StatelessWidget {
  const SolutionSheet({super.key, required this.entries, this.first = false})
    : assert(entries.length > 0 && entries.length <= _solutionsPerSheet);

  static const widthPoints = 595.0;

  static const heightPoints = 842.0;

  final List<SolutionSheetEntry> entries;

  final bool first;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: widthPoints,
      height: heightPoints,
      child: Padding(
        padding: const EdgeInsets.all(_marginPoints),
        child: Column(
          spacing: _spacingPoints,
          children: [
            if (first)
              Text(
                'Lösungen',
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            for (var index = 0; index < _solutionsPerSheet; index++)
              Expanded(
                child: index < entries.length
                    ? _Solution(entry: entries[index])
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }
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
      spacing: _spacingPoints,
      children: [
        Text(
          '${entry.ordinal}. ${puzzle.name}',
          style: theme.textTheme.headlineSmall?.copyWith(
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
          child: MapView(
            puzzle: puzzle,
            placements: {
              for (final character in puzzle.characters)
                if (positions[character.id] case final position?)
                  position: character,
            },
            alignment: Alignment.topCenter,
          ),
        ),
      ],
    );
  }
}
