import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import '../internal/collect_object_legend.dart';
import '../internal/person_grid.dart';
import '../theme/index.dart';
import 'print_horizontal_margins.dart';

class PuzzleSheet extends StatelessWidget {
  const PuzzleSheet({
    super.key,
    required this.puzzle,
    required this.ordinal,
    this.horizontalMargins = PrintHorizontalMargins.defaultMargins,
  });

  static const widthPoints = 595.0;

  static const heightPoints = 842.0;

  final Puzzle puzzle;

  final int ordinal;

  final PrintHorizontalMargins horizontalMargins;

  @override
  Widget build(BuildContext context) {
    const sectionSpacingPoints = 16.0;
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
          padding: horizontalMargins.toEdgeInsets(),
          child: Column(
            spacing: sectionSpacingPoints,
            children: [
              Text(
                '$ordinal. ${puzzle.name}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: pixelFontFamily,
                  fontSize: 38,
                  fontWeight: FontWeight.normal,
                  height: pixelFontLineHeight,
                  color: textColor,
                ),
              ),
              if (puzzle.description.trim().isNotEmpty)
                Text(
                  puzzle.description,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: textColor),
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxPersonsHeight = max(
                      0.0,
                      (constraints.maxHeight - sectionSpacingPoints) / 2,
                    );
                    return Column(
                      spacing: sectionSpacingPoints,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: maxPersonsHeight,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              width: constraints.maxWidth,
                              child: PersonGrid(puzzle: puzzle),
                            ),
                          ),
                        ),
                        Expanded(
                          child: legendEmpty
                              ? PuzzleGridView(
                                  puzzle: puzzle,
                                  alignment: Alignment.bottomCenter,
                                  symmetric: false,
                                )
                              : Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Row(
                                    spacing: sectionSpacingPoints,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _Legend(legend: legend),
                                      Expanded(
                                        child: AspectRatio(
                                          aspectRatio: gridViewAspectRatio(
                                            columnCount: puzzle.columnCount,
                                            rowCount: puzzle.rowCount,
                                            symmetric: false,
                                          ),
                                          child: PuzzleGridView(
                                            puzzle: puzzle,
                                            alignment: Alignment.bottomRight,
                                            symmetric: false,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    );
                  },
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
    alignment: Alignment.topRight,
    child: IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
        borderRadius: BorderRadius.circular(cardCornerRadiusPoints),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    objectType.germanNoun,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: textColor,
                    ),
                  ),
                  _VariantGrid(objectType: objectType, variants: variants),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _VariantGrid extends StatelessWidget {
  const _VariantGrid({required this.objectType, required this.variants});

  final ObjectType objectType;

  final List<ObjectVariant> variants;

  @override
  Widget build(BuildContext context) {
    const iconsPerRow = 3;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var start = 0; start < variants.length; start += iconsPerRow)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final variant in variants.sublist(
                start,
                min(start + iconsPerRow, variants.length),
              ))
                ObjectPicture(
                  objectType: objectType,
                  variant: variant,
                  sizePixels: 28,
                ),
            ],
          ),
      ],
    );
  }
}
