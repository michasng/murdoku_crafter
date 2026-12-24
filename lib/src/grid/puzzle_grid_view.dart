import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/area_label.dart';
import '../internal/area_texture_image.dart';
import '../internal/cell_edge_hover_listener.dart';
import '../internal/cell_edge_pointer_listener.dart';
import '../internal/cell_gesture_detector.dart';
import '../internal/cell_hover_listener.dart';
import '../internal/cell_pointer_listener.dart';
import '../internal/grid_painter.dart';
import '../internal/person_token.dart';
import '../internal/standing_person_token.dart';
import 'area_texture_scope.dart';
import 'blood_splash_picture.dart';
import 'build_placed_person_layer.dart';
import 'cell_brightness_scope.dart';
import 'cell_cursor_preview.dart';
import 'cursor_preview.dart';
import 'cursor_preview_visual.dart';
import 'decorate_placed_person.dart';
import 'exclusion_mark.dart';
import 'object_part_picture.dart';
import 'object_picture.dart';
import 'puzzle_grid_view_layout.dart';
import 'window_picture.dart';

class PuzzleGridView extends StatelessWidget {
  const PuzzleGridView({
    super.key,
    required this.puzzle,
    this.placements = const {},
    this.candidateMarks = const {},
    this.blockedCells = const {},
    this.exclusionMarks = const {},
    this.highlightedCells = const {},
    this.bloodSplashCells = const {},
    this.cursorPreview = CursorPreview.none,
    this.onCellPointed,
    this.onCellStrokeEnd,
    this.pointedDragEnabled = true,
    this.onCellEdgePointed,
    this.restrictedToOccupiedCellEdges = false,
    this.onCellTapped,
    this.onCellHeld,
    this.onHoveredCell,
    this.onHoveredCellEdge,
    this.decoratePlacedPerson,
    this.buildPlacedPersonUnderlay,
    this.buildPlacedPersonOverlay,
    this.alignment = Alignment.center,
    this.symmetric = true,
  });

  static const _numberBandCount = 1;

  static const _previewOpacity = 0.5;

  final Puzzle puzzle;

  final Map<CellPosition, Person> placements;

  final Map<CellPosition, List<Person>> candidateMarks;

  final Set<CellPosition> blockedCells;

  final Set<CellPosition> exclusionMarks;

  final Set<CellPosition> highlightedCells;

  final Set<CellPosition> bloodSplashCells;

  final CursorPreview cursorPreview;

  final ValueChanged<CellPosition>? onCellPointed;

  final VoidCallback? onCellStrokeEnd;

  final bool pointedDragEnabled;

  final ValueChanged<CellEdge>? onCellEdgePointed;

  // Hover and hit-testing use the narrow eraser zone only on edges that already hold an edge object.
  final bool restrictedToOccupiedCellEdges;

  final ValueChanged<CellPosition>? onCellTapped;

  final ValueChanged<CellPosition>? onCellHeld;

  final ValueChanged<CellPosition?>? onHoveredCell;

  final ValueChanged<CellEdge?>? onHoveredCellEdge;

  final DecoratePlacedPerson? decoratePlacedPerson;

  final BuildPlacedPersonLayer? buildPlacedPersonUnderlay;

  final BuildPlacedPersonLayer? buildPlacedPersonOverlay;

  final AlignmentGeometry alignment;

  // Reserves empty space right of and below the map to match the number bands.
  final bool symmetric;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final available = constraints.biggest;
      final cellSize = gridViewCellSize(
        available,
        columnCount: puzzle.columnCount,
        rowCount: puzzle.rowCount,
        symmetric: symmetric,
      );
      final colorScheme = Theme.of(context).colorScheme;
      final placementsByRow = placements.entries.sorted(
        (a, b) => a.key.row.compareTo(b.key.row),
      );
      final areas = computeAreas(puzzle);
      final textureImages = AreaTextureScope.imagesOf(context);
      final brightnessCache = CellBrightnessScope.of(context);
      final fallbackFillColor = colorScheme.surfaceContainerHighest;
      final fallbackBrightness = ThemeData.estimateBrightnessForColor(
        fallbackFillColor,
      );
      final areaTexturesByDefinitionId = {
        for (final definition in puzzle.areaDefinitions)
          definition.id: definition.texture,
      };
      Brightness resolveCellBrightnessAt(CellPosition position) {
        if (brightnessCache == null) return fallbackBrightness;
        final cell = puzzle.cellAt(position);
        final areaTexture = areaTexturesByDefinitionId[cell.areaDefinitionId];
        if (areaTexture == null) return fallbackBrightness;
        return brightnessCache.resolveBrightness(
              areaTexture: areaTexture,
              objectType: cell.objectType,
              objectVariant: cell.objectVariant,
              objectOrientation: cell.objectOrientation,
              objectPartIndex: cell.objectPartIndex,
            ) ??
            fallbackBrightness;
      }

      bool isSuppressed(CellPosition position, CursorPreviewVisual visual) =>
          cursorPreview.cells[position]?.erased.contains(visual) ?? false;
      Iterable<Widget> buildPlacedPersonLayer(
        BuildPlacedPersonLayer? buildLayer,
      ) {
        if (buildLayer == null) return const [];
        return [
          for (final MapEntry(key: position, value: person) in placementsByRow)
            if (!isSuppressed(position, PersonTokenVisual(person.id)))
              if (buildLayer(person, cellSize) case final layer?)
                _buildCellPositioned(position, cellSize, layer),
        ];
      }

      Widget candidateMark(CellPosition position, Person person) {
        final mark = _buildCandidateMarkText(
          person.initial,
          cellSize: cellSize,
          backgroundBrightness: resolveCellBrightnessAt(position),
          colorScheme: colorScheme,
        );
        return isSuppressed(position, CandidateInitialVisual(person.id))
            ? Opacity(opacity: _previewOpacity, child: mark)
            : mark;
      }

      Iterable<CandidateInitialVisual> placedCandidateVisualsOf(
        CellCursorPreview cellPreview,
      ) => cellPreview.placed.whereType<CandidateInitialVisual>();

      Iterable<CandidateInitialVisual> placedCandidateVisualsAt(
        CellPosition position,
      ) => switch (cursorPreview.cells[position]) {
        null => const [],
        final cellPreview => placedCandidateVisualsOf(cellPreview),
      };

      Widget previewCandidateMark(
        CellPosition position,
        CandidateInitialVisual visual,
      ) => _buildPreviewVisual(
        visual,
        cellSize,
        position,
        isErased: false,
        textureImages: textureImages,
        fallbackFillColor: fallbackFillColor,
        backgroundBrightness: resolveCellBrightnessAt(position),
        colorScheme: colorScheme,
      );

      final omittedAreaFillCells = {
        for (final MapEntry(key: position, value: cellPreview)
            in cursorPreview.cells.entries)
          if (cellPreview.erased.any((visual) => visual is AreaTextureVisual))
            position,
      };
      return Align(
        alignment: alignment,
        child: SizedBox.fromSize(
          size: gridViewContentSize(
            available,
            columnCount: puzzle.columnCount,
            rowCount: puzzle.rowCount,
            symmetric: symmetric,
          ),
          child: Stack(
            // Windows on the outer edges may overhang an asymmetric view.
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: cellSize,
                top: cellSize,
                width: cellSize * puzzle.columnCount,
                height: cellSize * puzzle.rowCount,
                child: CustomPaint(
                  painter: GridPainter(
                    puzzle: puzzle,
                    areas: areas,
                    textureImages: textureImages,
                    fallbackFillColor: fallbackFillColor,
                    lineColor: colorScheme.onSurface,
                    omittedAreaFillCells: omittedAreaFillCells,
                  ),
                ),
              ),
              for (final MapEntry(key: edge, value: objectType)
                  in puzzle.edgeObjects.entries)
                if (cursorPreview.cellEdges[edge]?.erased != objectType)
                  _buildEdgeObjectPositioned(edge, cellSize),
              for (final position in puzzle.positions)
                if (puzzle.cellAt(position) case final cell)
                  if (cell.objectType case final objectType?)
                    if (!isSuppressed(
                      position,
                      ObjectPictureVisual(
                        objectType,
                        variant: cell.objectVariant,
                        orientation: cell.objectOrientation,
                        partIndex: cell.objectPartIndex,
                      ),
                    ))
                      _buildCellPositioned(
                        position,
                        cellSize,
                        _buildObjectPicture(
                          objectType,
                          cell.objectVariant,
                          cell.objectOrientation,
                          cell.objectPartIndex,
                          cellSize,
                        ),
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
              for (final position in blockedCells)
                _buildCellPositioned(
                  position,
                  cellSize,
                  ColoredBox(
                    color: _resolveContrastColor(
                      resolveCellBrightnessAt(position),
                      colorScheme,
                    ).withValues(alpha: 0.4),
                    child: const SizedBox.expand(),
                  ),
                ),
              for (final position in highlightedCells)
                _buildCellPositioned(
                  position,
                  cellSize,
                  ColoredBox(
                    color: colorScheme.error.withValues(alpha: 0.4),
                    child: const SizedBox.expand(),
                  ),
                ),
              for (final MapEntry(key: position, value: persons)
                  in candidateMarks.entries)
                _buildCandidateMarksCell(
                  position,
                  cellSize,
                  marks: [
                    for (final person in persons)
                      candidateMark(position, person),
                    for (final visual in placedCandidateVisualsAt(position))
                      previewCandidateMark(position, visual),
                  ],
                ),
              for (final MapEntry(key: position, value: cellPreview)
                  in cursorPreview.cells.entries)
                if (!candidateMarks.containsKey(position))
                  if (placedCandidateVisualsOf(cellPreview)
                      case final placedVisuals when placedVisuals.isNotEmpty)
                    _buildCandidateMarksCell(
                      position,
                      cellSize,
                      marks: [
                        for (final visual in placedVisuals)
                          previewCandidateMark(position, visual),
                      ],
                    ),
              for (final position in exclusionMarks)
                if (!isSuppressed(position, const ExclusionIconVisual()))
                  _buildCellPositioned(
                    position,
                    cellSize,
                    ExclusionMark(
                      color: _resolveContrastColor(
                        resolveCellBrightnessAt(position),
                        colorScheme,
                      ),
                    ),
                  ),
              ...buildPlacedPersonLayer(buildPlacedPersonUnderlay),
              for (final MapEntry(key: position, value: person)
                  in placementsByRow)
                if (!isSuppressed(position, PersonTokenVisual(person.id)))
                  _buildCellPositioned(
                    position,
                    cellSize,
                    _decorate(
                      person,
                      cellSize,
                      StandingPersonToken(
                        person: person,
                        cellSizePixels: cellSize,
                      ),
                    ),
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
                  child: AreaLabel(text: area.label, fontSize: cellSize * 0.25),
                ),
              ...buildPlacedPersonLayer(buildPlacedPersonOverlay),
              for (final MapEntry(key: edge, value: edgePreview)
                  in cursorPreview.cellEdges.entries)
                if ((edgePreview.placed ?? edgePreview.erased) != null)
                  _buildEdgeObjectPositioned(
                    edge,
                    cellSize,
                    opacity: _previewOpacity,
                  ),
              for (final MapEntry(key: position, value: cellPreview)
                  in cursorPreview.cells.entries) ...[
                for (final visual in cellPreview.erased)
                  if (visual is! CandidateInitialVisual)
                    _buildCellPositioned(
                      position,
                      cellSize,
                      _buildPreviewVisual(
                        visual,
                        cellSize,
                        position,
                        isErased: true,
                        textureImages: textureImages,
                        fallbackFillColor: fallbackFillColor,
                        backgroundBrightness: resolveCellBrightnessAt(position),
                        colorScheme: colorScheme,
                      ),
                    ),
                for (final visual in cellPreview.placed)
                  if (visual is! CandidateInitialVisual)
                    _buildCellPositioned(
                      position,
                      cellSize,
                      _buildPreviewVisual(
                        visual,
                        cellSize,
                        position,
                        isErased: false,
                        textureImages: textureImages,
                        fallbackFillColor: fallbackFillColor,
                        backgroundBrightness: resolveCellBrightnessAt(position),
                        colorScheme: colorScheme,
                      ),
                    ),
              ],
              // The interactive layers need stable keys: the cursor preview
              // comes and goes as children of the same stack, and without keys
              // a preview change re-diffs the keyless children so that the
              // layers' elements — and with them the recognizers of a running
              // tap or hold and the hover listener's press bookkeeping — are
              // destroyed and recreated.
              if (onCellEdgePointed case final onCellEdgePointed?)
                Positioned.fill(
                  key: const ValueKey('pointed cell edges layer'),
                  child: CellEdgePointerListener(
                    puzzle: puzzle,
                    cellSizePixels: cellSize,
                    gridOriginOffset: Offset(cellSize, cellSize),
                    onCellEdgePointed: onCellEdgePointed,
                    restrictedToOccupied: restrictedToOccupiedCellEdges,
                    onCellPointed: onCellPointed,
                    onCellStrokeEnd: onCellStrokeEnd,
                    cellDragEnabled: pointedDragEnabled,
                  ),
                )
              else if (onCellPointed case final onCellPointed?)
                Positioned(
                  key: const ValueKey('pointed cells layer'),
                  left: cellSize,
                  top: cellSize,
                  width: cellSize * puzzle.columnCount,
                  height: cellSize * puzzle.rowCount,
                  child: CellPointerListener(
                    columnCount: puzzle.columnCount,
                    rowCount: puzzle.rowCount,
                    cellSizePixels: cellSize,
                    onCellPointed: onCellPointed,
                    onStrokeEnd: onCellStrokeEnd,
                    dragEnabled: pointedDragEnabled,
                  ),
                ),
              if (onCellTapped != null || onCellHeld != null)
                Positioned(
                  key: const ValueKey('tapped cells layer'),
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
              if (onHoveredCellEdge case final onHoveredCellEdge?)
                Positioned.fill(
                  key: const ValueKey('hovered cell edge layer'),
                  child: CellEdgeHoverListener(
                    puzzle: puzzle,
                    cellSizePixels: cellSize,
                    gridOriginOffset: Offset(cellSize, cellSize),
                    onHoveredCellEdge: onHoveredCellEdge,
                    restrictedToOccupied: restrictedToOccupiedCellEdges,
                    onHoveredCell: onHoveredCell,
                  ),
                )
              else if (onHoveredCell case final onHoveredCell?)
                Positioned(
                  key: const ValueKey('hovered cell layer'),
                  left: cellSize,
                  top: cellSize,
                  width: cellSize * puzzle.columnCount,
                  height: cellSize * puzzle.rowCount,
                  child: CellHoverListener(
                    columnCount: puzzle.columnCount,
                    rowCount: puzzle.rowCount,
                    cellSizePixels: cellSize,
                    onHoveredCell: onHoveredCell,
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  Widget _decorate(Person person, double cellSize, Widget token) =>
      decoratePlacedPerson?.call(person, cellSize, token) ?? token;

  Widget _buildCandidateMarksCell(
    CellPosition position,
    double cellSize, {
    required List<Widget> marks,
  }) => Positioned(
    left: cellSize * (position.column + _numberBandCount),
    top: cellSize * (position.row + _numberBandCount),
    width: cellSize,
    height: cellSize,
    child: Padding(
      padding: EdgeInsets.all(cellSize * 0.05),
      child: Wrap(children: marks),
    ),
  );

  Widget _buildPreviewVisual(
    CursorPreviewVisual visual,
    double cellSize,
    CellPosition position, {
    required bool isErased,
    required Map<AreaTexture, ui.Image> textureImages,
    required Color fallbackFillColor,
    required Brightness backgroundBrightness,
    required ColorScheme colorScheme,
  }) => Opacity(
    opacity: _previewOpacity,
    child: switch (visual) {
      AreaTextureVisual(:final areaDefinitionId) => _buildAreaTextureFill(
        areaDefinitionId,
        cellSize,
        textureImages: textureImages,
        fallbackFillColor: fallbackFillColor,
      ),
      // An object the click would remove is shown as it is on the current
      // grid.
      ObjectPictureVisual(
        :final objectType,
        :final variant,
        :final orientation,
        :final partIndex,
      ) =>
        isErased
            ? _buildErasedObjectPicture(
                objectType,
                puzzle.cellAt(position),
                cellSize,
              )
            : _buildObjectPicture(
                objectType,
                variant,
                orientation,
                partIndex,
                cellSize,
              ),
      PersonTokenVisual(:final personId) => switch (puzzle.persons
          .firstWhereOrNull((person) => person.id == personId)) {
        null => const SizedBox.shrink(),
        final person => PersonToken(person: person, cellSizePixels: cellSize),
      },
      CandidateInitialVisual(:final personId) => switch (puzzle.persons
          .firstWhereOrNull((person) => person.id == personId)) {
        null => const SizedBox.shrink(),
        final person => _buildCandidateMarkText(
          person.initial,
          cellSize: cellSize,
          backgroundBrightness: backgroundBrightness,
          colorScheme: colorScheme,
        ),
      },
      ExclusionIconVisual() => ExclusionMark(
        color: _resolveContrastColor(backgroundBrightness, colorScheme),
      ),
    },
  );

  Widget _buildCandidateMarkText(
    String initial, {
    required double cellSize,
    required Brightness backgroundBrightness,
    required ColorScheme colorScheme,
  }) {
    final shadowColor = backgroundBrightness == Brightness.dark
        ? Colors.black
        : Colors.white;
    return Text(
      initial,
      style: TextStyle(
        fontSize: cellSize * 0.2,
        fontWeight: FontWeight.bold,
        color: _resolveContrastColor(backgroundBrightness, colorScheme),
        shadows: [
          Shadow(color: shadowColor.withValues(alpha: 0.8), blurRadius: 4),
        ],
      ),
    );
  }

  Color _resolveContrastColor(
    Brightness backgroundBrightness,
    ColorScheme colorScheme,
  ) => backgroundBrightness == Brightness.dark
      ? Colors.white
      : colorScheme.onSurface;

  Widget _buildAreaTextureFill(
    int areaDefinitionId,
    double cellSize, {
    required Map<AreaTexture, ui.Image> textureImages,
    required Color fallbackFillColor,
  }) {
    final texture = puzzle.areaDefinitions
        .firstWhereOrNull((definition) => definition.id == areaDefinitionId)
        ?.texture;
    if (texture == null) return const SizedBox.shrink();
    final image = areaTextureImage(textureImages, texture);
    return SizedBox.square(
      dimension: cellSize,
      child: image == null
          ? ColoredBox(color: fallbackFillColor, child: const SizedBox.expand())
          : RawImage(
              image: image,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.none,
            ),
    );
  }

  Widget _buildErasedObjectPicture(
    ObjectType objectType,
    Cell cell,
    double cellSize,
  ) => _buildObjectPicture(
    objectType,
    cell.objectVariant,
    cell.objectOrientation,
    cell.objectPartIndex,
    cellSize,
  );

  Widget _buildObjectPicture(
    ObjectType objectType,
    ObjectVariant? variant,
    CardinalDirection? orientation,
    int? partIndex,
    double cellSize,
  ) {
    final resolvedVariant = variant ?? objectType.defaultVariant;
    return resolvedVariant.isMultiCell
        ? ObjectPartPicture(
            objectType: objectType,
            variant: resolvedVariant,
            orientation: orientation ?? ObjectType.defaultOrientation,
            partIndex: partIndex ?? 0,
            sizePixels: cellSize,
          )
        : ObjectPicture(
            objectType: objectType,
            variant: variant,
            sizePixels: cellSize,
          );
  }

  // Only windows are edge objects, drawn centered on the area edge line.
  Widget _buildEdgeObjectPositioned(
    CellEdge edge,
    double cellSize, {
    double? opacity,
  }) {
    final window = WindowPicture(
      orientation: edge.orientation,
      cellSizePixels: cellSize,
    );
    final Widget picture = opacity == null
        ? window
        : Opacity(opacity: opacity, child: window);
    return switch (edge.orientation) {
      CellEdgeOrientation.horizontal => Positioned(
        left: cellSize * (edge.column + _numberBandCount),
        top: cellSize * (edge.row + _numberBandCount) - window.heightPixels / 2,
        width: window.widthPixels,
        height: window.heightPixels,
        child: picture,
      ),
      CellEdgeOrientation.vertical => Positioned(
        left:
            cellSize * (edge.column + _numberBandCount) -
            window.widthPixels / 2,
        top: cellSize * (edge.row + _numberBandCount),
        width: window.widthPixels,
        height: window.heightPixels,
        child: picture,
      ),
    };
  }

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
    child: Text('$number', style: TextStyle(fontSize: cellSize * 0.4)),
  );
}
