import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/character_grid.dart';
import '../internal/collect_object_legend.dart';
import '../map/index.dart';

const _marginPoints = 42.5;
const _sectionSpacingPoints = 16.0;
const _legendWidthPoints = 170.0;
const _legendIconSizePoints = 28.0;
const _legendSpacingPoints = 8.0;
const _cardPaddingPoints = 10.0;
const _cardCornerRadiusPoints = 12.0;

class PuzzleSheet extends StatelessWidget {
  const PuzzleSheet({super.key, required this.puzzle, this.ordinal});

  static const widthPoints = 595.0;

  static const heightPoints = 842.0;

  final Puzzle puzzle;

  // Set when printing several puzzles, to number them.
  final int? ordinal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final legend = collectObjectLegend(puzzle);
    final legendEmpty =
        legend.occupiable.isEmpty && legend.nonOccupiable.isEmpty;
    return SizedBox(
      width: widthPoints,
      height: heightPoints,
      child: ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: Padding(
          padding: const EdgeInsets.all(_marginPoints),
          child: Column(
            spacing: _sectionSpacingPoints,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      child: Column(
                        spacing: _sectionSpacingPoints,
                        children: [
                          Text(
                            ordinal == null
                                ? puzzle.name
                                : '$ordinal. ${puzzle.name}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: textColor,
                            ),
                          ),
                          if (puzzle.description.trim().isNotEmpty)
                            Text(
                              puzzle.description,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: textColor,
                              ),
                            ),
                          CharacterGrid(puzzle: puzzle),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: legendEmpty
                    ? MapView(puzzle: puzzle, alignment: Alignment.topCenter)
                    : Row(
                        spacing: _sectionSpacingPoints,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: MapView(
                              puzzle: puzzle,
                              alignment: Alignment.topLeft,
                            ),
                          ),
                          SizedBox(
                            width: _legendWidthPoints,
                            child: _Legend(legend: legend),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.legend});

  final ObjectLegend legend;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: _legendWidthPoints,
      child: Column(
        spacing: _legendSpacingPoints,
        children: [
          if (legend.occupiable.isNotEmpty)
            _LegendCard(title: 'Besetzbar', entries: legend.occupiable),
          if (legend.nonOccupiable.isNotEmpty)
            _LegendCard(
              title: 'Nicht besetzbar',
              entries: legend.nonOccupiable,
            ),
        ],
      ),
    ),
  );
}

class _LegendCard extends StatelessWidget {
  const _LegendCard({required this.title, required this.entries});

  final String title;

  final Map<ObjectType, List<ObjectVariant>> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(_cardCornerRadiusPoints),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_cardPaddingPoints),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _legendSpacingPoints,
          children: [
            Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            for (final MapEntry(key: objectType, value: variants)
                in entries.entries)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    objectType.germanNoun,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: textColor,
                    ),
                  ),
                  Wrap(
                    children: [
                      for (final variant in variants)
                        ObjectPicture(
                          objectType: objectType,
                          variant: variant,
                          sizePixels: _legendIconSizePoints,
                        ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
