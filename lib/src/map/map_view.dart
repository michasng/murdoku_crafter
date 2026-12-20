import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/border_edge_hover_listener.dart';
import '../internal/border_edge_pointer_listener.dart';
import '../internal/cell_gesture_detector.dart';
import '../internal/cell_hover_listener.dart';
import '../internal/cell_pointer_listener.dart';
import '../internal/character_token.dart';
import '../internal/map_painter.dart';
import '../internal/room_label.dart';
import '../internal/room_texture_image.dart';
import '../internal/standing_character_token.dart';
import 'blood_splash_picture.dart';
import 'build_placed_character_layer.dart';
import 'cell_brightness_scope.dart';
import 'cell_cursor_preview.dart';
import 'cursor_preview.dart';
import 'cursor_preview_visual.dart';
import 'decorate_placed_character.dart';
import 'exclusion_mark.dart';
import 'map_view_layout.dart';
import 'object_part_picture.dart';
import 'object_picture.dart';
import 'room_texture_scope.dart';
import 'window_picture.dart';

const _numberFontSizeCellFraction = 0.4;
const _labelFontSizeCellFraction = 0.25;
const _numberBandCount = 1;
const _candidateMarkFontSizeCellFraction = 0.2;
const _candidateMarkPaddingCellFraction = 0.05;
const _candidateMarkShadowOpacity = 0.8;
const _candidateMarkShadowBlurRadius = 4.0;
const _blockedCellShadeOpacity = 0.4;
const _highlightedCellOpacity = 0.4;
const _previewOpacity = 0.5;
const _halfCellFraction = 0.5;

// The interactive layers need stable keys: the cursor preview comes and
// goes as children of the same stack, and without keys a preview change
// re-diffs the keyless children so that the layers' elements — and with
// them the recognizers of a running tap or hold and the hover listener's
// press bookkeeping — are destroyed and recreated.
const _pointedCellsLayerKey = ValueKey('pointed cells layer');
const _pointedBorderEdgesLayerKey = ValueKey('pointed border edges layer');
const _tappedCellsLayerKey = ValueKey('tapped cells layer');
const _hoveredCellLayerKey = ValueKey('hovered cell layer');
const _hoveredBorderEdgeLayerKey = ValueKey('hovered border edge layer');

class MapView extends StatelessWidget {
  const MapView({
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
    this.allowsPointedDrag = true,
    this.onBorderEdgePointed,
    this.onlyOccupiedBorderEdges = false,
    this.onCellTapped,
    this.onCellHeld,
    this.onHoveredCell,
    this.onHoveredBorderEdge,
    this.decoratePlacedCharacter,
    this.buildPlacedCharacterUnderlay,
    this.buildPlacedCharacterOverlay,
    this.alignment = Alignment.center,
  });

  final Puzzle puzzle;

  final Map<CellPosition, Character> placements;

  final Map<CellPosition, List<Character>> candidateMarks;

  final Set<CellPosition> blockedCells;

  final Set<CellPosition> exclusionMarks;

  final Set<CellPosition> highlightedCells;

  final Set<CellPosition> bloodSplashCells;

  final CursorPreview cursorPreview;

  final ValueChanged<CellPosition>? onCellPointed;

  final VoidCallback? onCellStrokeEnd;

  final bool allowsPointedDrag;

  final ValueChanged<BorderEdge>? onBorderEdgePointed;

  // Hover and hit-testing use the narrow eraser zone only on edges that already hold a border object.
  final bool onlyOccupiedBorderEdges;

  final ValueChanged<CellPosition>? onCellTapped;

  final ValueChanged<CellPosition>? onCellHeld;

  final ValueChanged<CellPosition?>? onHoveredCell;

  final ValueChanged<BorderEdge?>? onHoveredBorderEdge;

  final DecoratePlacedCharacter? decoratePlacedCharacter;

  final BuildPlacedCharacterLayer? buildPlacedCharacterUnderlay;

  final BuildPlacedCharacterLayer? buildPlacedCharacterOverlay;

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
      final placementsByRow = placements.entries.sorted(
        (a, b) => a.key.row.compareTo(b.key.row),
      );
      final rooms = computeRooms(puzzle);
      final textureImages = RoomTextureScope.imagesOf(context);
      final brightnessCache = CellBrightnessScope.of(context);
      final fallbackFillColor = colorScheme.surfaceContainerHighest;
      final fallbackBrightness = ThemeData.estimateBrightnessForColor(
        fallbackFillColor,
      );
      final roomTexturesByDefinitionId = {
        for (final definition in puzzle.roomDefinitions)
          definition.id: definition.texture,
      };
      Brightness cellBrightnessAt(CellPosition position) {
        if (brightnessCache == null) return fallbackBrightness;
        final cell = puzzle.cellAt(position);
        final roomTexture = roomTexturesByDefinitionId[cell.roomDefinitionId];
        if (roomTexture == null) return fallbackBrightness;
        return brightnessCache.brightnessFor(
              roomTexture: roomTexture,
              objectType: cell.objectType,
              objectVariant: cell.objectVariant,
              objectOrientation: cell.objectOrientation,
              objectPartIndex: cell.objectPartIndex,
            ) ??
            fallbackBrightness;
      }

      bool isSuppressed(CellPosition position, CursorPreviewVisual visual) =>
          cursorPreview.cells[position]?.erased.contains(visual) ?? false;
      Widget candidateMark(CellPosition position, Character character) {
        final mark = _buildCandidateMarkText(
          character.initial,
          cellSize: cellSize,
          backgroundBrightness: cellBrightnessAt(position),
          colorScheme: colorScheme,
        );
        return isSuppressed(position, CandidateInitialVisual(character.id))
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
        backgroundBrightness: cellBrightnessAt(position),
        colorScheme: colorScheme,
      );

      final omittedRoomFillCells = {
        for (final MapEntry(key: position, value: cellPreview)
            in cursorPreview.cells.entries)
          if (cellPreview.erased.any((visual) => visual is RoomTextureVisual))
            position,
      };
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
                    rooms: rooms,
                    textureImages: textureImages,
                    fallbackFillColor: fallbackFillColor,
                    lineColor: colorScheme.onSurface,
                    omittedRoomFillCells: omittedRoomFillCells,
                  ),
                ),
              ),
              for (final MapEntry(key: edge, value: objectType)
                  in puzzle.borderObjects.entries)
                if (cursorPreview.borderEdges[edge]?.erased != objectType)
                  _buildBorderObjectPositioned(edge, cellSize),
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
                    color: _blockedCellShadeColor(
                      cellBrightnessAt(position),
                      colorScheme,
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
                _buildCandidateMarksCell(
                  position,
                  cellSize,
                  marks: [
                    for (final character in characters)
                      candidateMark(position, character),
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
                      color: _exclusionMarkColor(
                        cellBrightnessAt(position),
                        colorScheme,
                      ),
                    ),
                  ),
              if (buildPlacedCharacterUnderlay case final buildUnderlay?)
                for (final MapEntry(key: position, value: character)
                    in placementsByRow)
                  if (!isSuppressed(position, PersonTokenVisual(character.id)))
                    if (buildUnderlay(character, cellSize) case final underlay?)
                      _buildCellPositioned(position, cellSize, underlay),
              for (final MapEntry(key: position, value: character)
                  in placementsByRow)
                if (!isSuppressed(position, PersonTokenVisual(character.id)))
                  _buildCellPositioned(
                    position,
                    cellSize,
                    _decorate(
                      character,
                      cellSize,
                      StandingCharacterToken(
                        character: character,
                        cellSizePixels: cellSize,
                      ),
                    ),
                  ),
              for (final room in rooms)
                Positioned(
                  left:
                      cellSize *
                      (room.labelCells.first.column + _numberBandCount),
                  top:
                      cellSize * (room.labelCells.first.row + _numberBandCount),
                  width: cellSize * room.labelCells.length,
                  height: cellSize,
                  child: RoomLabel(
                    text: room.label,
                    fontSize: cellSize * _labelFontSizeCellFraction,
                  ),
                ),
              if (buildPlacedCharacterOverlay case final buildOverlay?)
                for (final MapEntry(key: position, value: character)
                    in placementsByRow)
                  if (!isSuppressed(position, PersonTokenVisual(character.id)))
                    if (buildOverlay(character, cellSize) case final overlay?)
                      _buildCellPositioned(position, cellSize, overlay),
              for (final MapEntry(key: edge, value: edgePreview)
                  in cursorPreview.borderEdges.entries)
                if ((edgePreview.placed ?? edgePreview.erased) != null)
                  _buildBorderObjectPositioned(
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
                        backgroundBrightness: cellBrightnessAt(position),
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
                        backgroundBrightness: cellBrightnessAt(position),
                        colorScheme: colorScheme,
                      ),
                    ),
              ],
              if (onBorderEdgePointed case final onBorderEdgePointed?)
                Positioned.fill(
                  key: _pointedBorderEdgesLayerKey,
                  child: BorderEdgePointerListener(
                    puzzle: puzzle,
                    cellSizePixels: cellSize,
                    gridOriginOffset: Offset(cellSize, cellSize),
                    onBorderEdgePointed: onBorderEdgePointed,
                    onlyOccupied: onlyOccupiedBorderEdges,
                    onCellPointed: onCellPointed,
                    onCellStrokeEnd: onCellStrokeEnd,
                    allowsCellDrag: allowsPointedDrag,
                  ),
                )
              else if (onCellPointed case final onCellPointed?)
                Positioned(
                  key: _pointedCellsLayerKey,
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
                    allowsDrag: allowsPointedDrag,
                  ),
                ),
              if (onCellTapped != null || onCellHeld != null)
                Positioned(
                  key: _tappedCellsLayerKey,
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
              if (onHoveredBorderEdge case final onHoveredBorderEdge?)
                Positioned.fill(
                  key: _hoveredBorderEdgeLayerKey,
                  child: BorderEdgeHoverListener(
                    puzzle: puzzle,
                    cellSizePixels: cellSize,
                    gridOriginOffset: Offset(cellSize, cellSize),
                    onHoveredBorderEdge: onHoveredBorderEdge,
                    onlyOccupied: onlyOccupiedBorderEdges,
                    onHoveredCell: onHoveredCell,
                  ),
                )
              else if (onHoveredCell case final onHoveredCell?)
                Positioned(
                  key: _hoveredCellLayerKey,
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

  Widget _decorate(Character character, double cellSize, Widget token) =>
      decoratePlacedCharacter?.call(character, cellSize, token) ?? token;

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
      padding: EdgeInsets.all(cellSize * _candidateMarkPaddingCellFraction),
      child: Wrap(children: marks),
    ),
  );

  Widget _buildPreviewVisual(
    CursorPreviewVisual visual,
    double cellSize,
    CellPosition position, {
    required bool isErased,
    required Map<RoomTexture, ui.Image> textureImages,
    required Color fallbackFillColor,
    required Brightness backgroundBrightness,
    required ColorScheme colorScheme,
  }) => Opacity(
    opacity: _previewOpacity,
    child: switch (visual) {
      RoomTextureVisual(:final roomDefinitionId) => _buildRoomTextureFill(
        roomDefinitionId,
        cellSize,
        textureImages: textureImages,
        fallbackFillColor: fallbackFillColor,
      ),
      // An object the click would remove is shown as it is on the current
      // map.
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
      PersonTokenVisual(:final characterId) => switch (puzzle.characters
          .firstWhereOrNull((character) => character.id == characterId)) {
        null => const SizedBox.shrink(),
        final character => CharacterToken(
          character: character,
          cellSizePixels: cellSize,
        ),
      },
      CandidateInitialVisual(:final characterId) => switch (puzzle.characters
          .firstWhereOrNull((character) => character.id == characterId)) {
        null => const SizedBox.shrink(),
        final character => _buildCandidateMarkText(
          character.initial,
          cellSize: cellSize,
          backgroundBrightness: backgroundBrightness,
          colorScheme: colorScheme,
        ),
      },
      ExclusionIconVisual() => ExclusionMark(
        color: _exclusionMarkColor(backgroundBrightness, colorScheme),
      ),
    },
  );

  Widget _buildCandidateMarkText(
    String initial, {
    required double cellSize,
    required Brightness backgroundBrightness,
    required ColorScheme colorScheme,
  }) {
    final darkBackground = backgroundBrightness == Brightness.dark;
    final shadowColor = darkBackground ? Colors.black : Colors.white;
    return Text(
      initial,
      style: TextStyle(
        fontSize: cellSize * _candidateMarkFontSizeCellFraction,
        fontWeight: FontWeight.bold,
        color: darkBackground ? Colors.white : colorScheme.onSurface,
        shadows: [
          Shadow(
            color: shadowColor.withValues(alpha: _candidateMarkShadowOpacity),
            blurRadius: _candidateMarkShadowBlurRadius,
          ),
        ],
      ),
    );
  }

  Color _exclusionMarkColor(
    Brightness backgroundBrightness,
    ColorScheme colorScheme,
  ) => backgroundBrightness == Brightness.dark
      ? Colors.white
      : colorScheme.onSurface;

  Color _blockedCellShadeColor(
    Brightness backgroundBrightness,
    ColorScheme colorScheme,
  ) =>
      (backgroundBrightness == Brightness.dark
              ? Colors.white
              : colorScheme.onSurface)
          .withValues(alpha: _blockedCellShadeOpacity);

  Widget _buildRoomTextureFill(
    int roomDefinitionId,
    double cellSize, {
    required Map<RoomTexture, ui.Image> textureImages,
    required Color fallbackFillColor,
  }) {
    final texture = puzzle.roomDefinitions
        .firstWhereOrNull((definition) => definition.id == roomDefinitionId)
        ?.texture;
    if (texture == null) return const SizedBox.shrink();
    final image = roomTextureImage(textureImages, texture);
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

  // Only windows are border objects, drawn centered on the wall line.
  Widget _buildBorderObjectPositioned(
    BorderEdge edge,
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
      BorderEdgeOrientation.horizontal => Positioned(
        left: cellSize * (edge.column + _numberBandCount),
        top:
            cellSize * (edge.row + _numberBandCount) -
            window.heightPixels * _halfCellFraction,
        width: window.widthPixels,
        height: window.heightPixels,
        child: picture,
      ),
      BorderEdgeOrientation.vertical => Positioned(
        left:
            cellSize * (edge.column + _numberBandCount) -
            window.widthPixels * _halfCellFraction,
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
    child: Text(
      '$number',
      style: TextStyle(fontSize: cellSize * _numberFontSizeCellFraction),
    ),
  );
}
