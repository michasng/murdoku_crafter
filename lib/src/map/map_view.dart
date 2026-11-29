import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/area_label.dart';
import '../internal/cell_gesture_detector.dart';
import '../internal/cell_pointer_listener.dart';
import '../internal/character_token.dart';
import '../internal/map_painter.dart';
import 'area_texture_scope.dart';
import 'blood_splash_picture.dart';
import 'decorate_placed_character.dart';
import 'map_view_layout.dart';
import 'object_picture.dart';

const _numberFontSizeCellFraction = 0.4;
const _labelFontSizeCellFraction = 0.25;
const _numberBandCount = 1;
const _exclusionMarkSizeCellFraction = 0.6;
const _candidateMarkFontSizeCellFraction = 0.2;
const _candidateMarkPaddingCellFraction = 0.05;
const _blockedCellShadeOpacity = 0.25;
const _highlightedCellOpacity = 0.4;

/// Draws a puzzle's map with square cells, area textures and borders,
/// objects, row and column numbers, area labels, placed characters,
/// candidate marks, blocked cells and exclusion marks, as large as the
/// bounded space allows.
class MapView extends StatelessWidget {
  /// Creates a view of [puzzle]'s map showing [placements],
  /// [candidateMarks], [blockedCells], [highlightedCells],
  /// [exclusionMarks] and [bloodSplashCells] that reports
  /// cells tapped or dragged over to [onCellPointed], and cells tapped or
  /// held to [onCellTapped] and [onCellHeld], if given; placed characters
  /// are wrapped by [decoratePlacedCharacter], if given; the map sits at
  /// [alignment] in surplus space.
  const MapView({
    super.key,
    required this.puzzle,
    this.placements = const {},
    this.candidateMarks = const {},
    this.blockedCells = const {},
    this.exclusionMarks = const {},
    this.highlightedCells = const {},
    this.bloodSplashCells = const {},
    this.onCellPointed,
    this.onCellTapped,
    this.onCellHeld,
    this.decoratePlacedCharacter,
    this.alignment = Alignment.center,
  });

  /// The puzzle whose map is drawn.
  final Puzzle puzzle;

  /// The characters shown on the map, by their cell.
  final Map<CellPosition, Character> placements;

  /// The characters whose initials are noted in a cell's corner, by cell.
  final Map<CellPosition, List<Character>> candidateMarks;

  /// The cells shaded as blocked.
  final Set<CellPosition> blockedCells;

  /// The cells showing an exclusion mark.
  final Set<CellPosition> exclusionMarks;

  /// The cells tinted to draw attention to them.
  final Set<CellPosition> highlightedCells;

  /// The cells splashed with blood, painted over the placed characters.
  final Set<CellPosition> bloodSplashCells;

  /// Called with each cell a pressed pointer enters; `null` for a map that
  /// does not react to pointers.
  final ValueChanged<CellPosition>? onCellPointed;

  /// Called with each tapped cell; `null` to ignore taps.
  final ValueChanged<CellPosition>? onCellTapped;

  /// Called with each cell long pressed or clicked secondarily; `null` to
  /// ignore holds.
  final ValueChanged<CellPosition>? onCellHeld;

  /// Wraps each placed character's token; `null` to show tokens as they
  /// are.
  final DecoratePlacedCharacter? decoratePlacedCharacter;

  /// Where the map sits in a space larger than the map; centered by
  /// default.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final available = constraints.biggest;
      final cellSize = mapViewCellSize(
        available,
        columnCount: puzzle.columnCount,
        rowCount: puzzle.rowCount,
      );
      final colorScheme = Theme.of(context).colorScheme;
      final areas = computeAreas(puzzle);
      return Align(
        alignment: alignment,
        child: SizedBox.fromSize(
          size: mapViewContentSize(
            available,
            columnCount: puzzle.columnCount,
            rowCount: puzzle.rowCount,
          ),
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
              for (final position in puzzle.positions)
                if (puzzle.cellAt(position).objectType case final objectType?)
                  _buildCellPositioned(
                    position,
                    cellSize,
                    ObjectPicture(objectType: objectType, sizePixels: cellSize),
                  ),
              for (final position in bloodSplashCells)
                _buildCellPositioned(
                  position,
                  cellSize,
                  BloodSplashPicture(sizePixels: cellSize),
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
              for (final position in blockedCells)
                _buildCellPositioned(
                  position,
                  cellSize,
                  ColoredBox(
                    color: colorScheme.onSurface.withValues(
                      alpha: _blockedCellShadeOpacity,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              for (final position in highlightedCells)
                _buildCellPositioned(
                  position,
                  cellSize,
                  ColoredBox(
                    color: colorScheme.error.withValues(
                      alpha: _highlightedCellOpacity,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              for (final MapEntry(key: position, value: characters)
                  in candidateMarks.entries)
                Positioned(
                  left: cellSize * (position.column + _numberBandCount),
                  top: cellSize * (position.row + _numberBandCount),
                  width: cellSize,
                  height: cellSize,
                  child: Padding(
                    padding: EdgeInsets.all(
                      cellSize * _candidateMarkPaddingCellFraction,
                    ),
                    child: Wrap(
                      children: [
                        for (final character in characters)
                          Text(
                            character.initial,
                            style: TextStyle(
                              fontSize:
                                  cellSize * _candidateMarkFontSizeCellFraction,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              for (final position in exclusionMarks)
                _buildCellPositioned(
                  position,
                  cellSize,
                  Icon(
                    Icons.close,
                    size: cellSize * _exclusionMarkSizeCellFraction,
                    color: colorScheme.error,
                  ),
                ),
              for (final MapEntry(key: position, value: character)
                  in placements.entries)
                _buildCellPositioned(
                  position,
                  cellSize,
                  _decorate(
                    character,
                    cellSize,
                    CharacterToken(
                      character: character,
                      cellSizePixels: cellSize,
                    ),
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
              if (onCellTapped != null || onCellHeld != null)
                Positioned(
                  left: cellSize,
                  top: cellSize,
                  width: cellSize * puzzle.columnCount,
                  height: cellSize * puzzle.rowCount,
                  child: CellGestureDetector(
                    columnCount: puzzle.columnCount,
                    rowCount: puzzle.rowCount,
                    cellSizePixels: cellSize,
                    onCellTapped: onCellTapped,
                    onCellHeld: onCellHeld,
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  Widget _decorate(Character character, double cellSize, Widget token) =>
      decoratePlacedCharacter?.call(character, cellSize, token) ?? token;

  Widget _buildCellPositioned(
    CellPosition position,
    double cellSize,
    Widget child,
  ) => Positioned(
    left: cellSize * (position.column + _numberBandCount),
    top: cellSize * (position.row + _numberBandCount),
    width: cellSize,
    height: cellSize,
    child: Center(child: child),
  );

  Widget _buildNumber(int number, double cellSize) => Center(
    child: Text(
      '$number',
      style: TextStyle(fontSize: cellSize * _numberFontSizeCellFraction),
    ),
  );
}
