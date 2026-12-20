import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/character_grid.dart';
import '../internal/collect_object_legend.dart';
import '../map/index.dart';
import '../theme/index.dart';
import 'print_horizontal_margins.dart';

const _sectionSpacingPoints = 16.0;
const _titleFontSizePoints = 38.0;
const _legendIconSizePoints = 28.0;
const _legendIconsPerRow = 3;
const _legendSpacingPoints = 8.0;
const _cardPaddingPoints = 10.0;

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
            spacing: _sectionSpacingPoints,
            children: [
              Text(
                '$ordinal. ${puzzle.name}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: pixelFontFamily,
                  fontSize: _titleFontSizePoints,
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
                      (constraints.maxHeight - _sectionSpacingPoints) / 2,
                    );
                    return Column(
                      spacing: _sectionSpacingPoints,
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
                              child: CharacterGrid(puzzle: puzzle),
                            ),
                          ),
                        ),
                        Expanded(
                          child: legendEmpty
                              ? MapView(
                                  puzzle: puzzle,
                                  alignment: Alignment.bottomCenter,
                                )
                              : Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Row(
                                    spacing: _sectionSpacingPoints,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: AspectRatio(
                                          aspectRatio: mapViewAspectRatio(
                                            columnCount: puzzle.columnCount,
                                            rowCount: puzzle.rowCount,
                                          ),
                                          child: MapView(
                                            puzzle: puzzle,
                                            alignment: Alignment.topLeft,
                                          ),
                                        ),
                                      ),
                                      _Legend(legend: legend),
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
        spacing: _legendSpacingPoints,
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
        padding: const EdgeInsets.all(_cardPaddingPoints),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: _legendSpacingPoints,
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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (var start = 0; start < variants.length; start += _legendIconsPerRow)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final variant in variants.sublist(
              start,
              min(start + _legendIconsPerRow, variants.length),
            ))
              ObjectPicture(
                objectType: objectType,
                variant: variant,
                sizePixels: _legendIconSizePoints,
              ),
          ],
        ),
    ],
  );
}
