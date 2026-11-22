import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/area_label.dart';
import '../internal/cell_pointer_listener.dart';
import '../internal/map_painter.dart';
import 'area_texture_scope.dart';

const _numberFontSizeCellFraction = 0.4;
const _labelFontSizeCellFraction = 0.25;
const _numberBandCount = 1;

/// Draws a puzzle's map with square cells, area textures and borders, row and
/// column numbers and area labels, as large as the bounded space allows.
class MapView extends StatelessWidget {
  /// Creates a view of [puzzle]'s map that reports cells tapped or dragged
  /// over to [onCellPointed], if given.
  const MapView({super.key, required this.puzzle, this.onCellPointed});

  /// The puzzle whose map is drawn.
  final Puzzle puzzle;

  /// Called with each cell a pressed pointer enters; `null` for a map that
  /// does not react to pointers.
  final ValueChanged<CellPosition>? onCellPointed;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final cellSize = min(
        constraints.maxWidth / (puzzle.columnCount + _numberBandCount),
        constraints.maxHeight / (puzzle.rowCount + _numberBandCount),
      );
      final colorScheme = Theme.of(context).colorScheme;
      final areas = computeAreas(puzzle);
      return Center(
        child: SizedBox(
          width: cellSize * (puzzle.columnCount + _numberBandCount),
          height: cellSize * (puzzle.rowCount + _numberBandCount),
          child: Stack(
            children: [
              Positioned(
                left: cellSize,
                top: cellSize,
                width: cellSize * puzzle.columnCount,
                height: cellSize * puzzle.rowCount,
                child: CustomPaint(
                  painter: MapPainter(
                    puzzle: puzzle,
                    areas: areas,
                    textureImages: AreaTextureScope.imagesOf(context),
                    fallbackFillColor: colorScheme.surfaceContainerHighest,
                    lineColor: colorScheme.onSurface,
                  ),
                ),
              ),
              for (var column = 0; column < puzzle.columnCount; column++)
                Positioned(
                  left: cellSize * (column + _numberBandCount),
                  top: 0,
                  width: cellSize,
                  height: cellSize,
                  child: _buildNumber(column + 1, cellSize),
                ),
              for (var row = 0; row < puzzle.rowCount; row++)
                Positioned(
                  left: 0,
                  top: cellSize * (row + _numberBandCount),
                  width: cellSize,
                  height: cellSize,
                  child: _buildNumber(row + 1, cellSize),
                ),
              for (final area in areas)
                Positioned(
                  left:
                      cellSize *
                      (area.labelCells.first.column + _numberBandCount),
                  top:
                      cellSize * (area.labelCells.first.row + _numberBandCount),
                  width: cellSize * area.labelCells.length,
                  height: cellSize,
                  child: AreaLabel(
                    text: area.label,
                    fontSize: cellSize * _labelFontSizeCellFraction,
                  ),
                ),
              if (onCellPointed case final onCellPointed?)
                Positioned(
                  left: cellSize,
                  top: cellSize,
                  width: cellSize * puzzle.columnCount,
                  height: cellSize * puzzle.rowCount,
                  child: CellPointerListener(
                    columnCount: puzzle.columnCount,
                    rowCount: puzzle.rowCount,
                    cellSizePixels: cellSize,
                    onCellPointed: onCellPointed,
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  Widget _buildNumber(int number, double cellSize) => Center(
    child: Text(
      '$number',
      style: TextStyle(fontSize: cellSize * _numberFontSizeCellFraction),
    ),
  );
}
