import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../connected_textures/index.dart';
import '../domain/index.dart';
import '../layout/index.dart';
import '../map/index.dart';
import '../view/index.dart';
import '../visualization/index.dart';
import 'editor_action_button.dart';
import 'editor_preview_badge.dart';
import 'editor_tool_panel.dart';
import 'puzzle_editor_controller.dart';
import 'rename_puzzle_dialog.dart';
import 'tool/index.dart';
import 'verification_result_dialog.dart';

const _labeledActionsMinimumWidthPixels = 960.0;
const _mapPaddingPixels = 16.0;
const _actionSpacingPixels = 8.0;
const _appBarActionBarPadding = EdgeInsets.only(right: 8);

/// Edits a puzzle: renames it, paints areas, objects and draft placements
/// with the selected tool, toggles exclusion marks, verifies and saves it.
class PuzzleEditorScreen extends StatefulWidget {
  /// Creates the editor backed by [controller] that replays the solver's
  /// steps with controllers from [createReplayController].
  const PuzzleEditorScreen({
    super.key,
    required this.controller,
    required this.createReplayController,
  });

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  /// Creates the controller for replaying the solver's steps.
  final CreateSolverReplayController createReplayController;

  @override
  State<PuzzleEditorScreen> createState() => _PuzzleEditorScreenState();
}

class _PuzzleEditorScreenState extends State<PuzzleEditorScreen> {
  final _viewTransformController = ViewTransformController();
  CellPosition? _hoveredCell;
  BorderEdge? _hoveredBorderEdge;
  CardinalDirection _objectOrientation = ObjectType.defaultOrientation;

  void _hoverCell(CellPosition? cell) => setState(() => _hoveredCell = cell);

  void _hoverBorderEdge(BorderEdge? edge) =>
      setState(() => _hoveredBorderEdge = edge);

  void _rotateSelectedObject(
    CardinalDirection Function(CardinalDirection) rotate,
  ) {
    if (controller.selectedTool case ObjectTool(:final objectType)
        when objectType.isMultiCell) {
      final nextOrientation = rotate(_objectOrientation);
      setState(() => _objectOrientation = nextOrientation);
      controller.selectTool(
        ObjectTool(objectType, orientation: nextOrientation),
      );
    }
  }

  void _rotateSelectedObjectClockwise() =>
      _rotateSelectedObject((direction) => direction.rotatedClockwise);

  void _rotateSelectedObjectCounterClockwise() =>
      _rotateSelectedObject((direction) => direction.rotatedCounterClockwise);

  @override
  void dispose() {
    _viewTransformController.dispose();
    super.dispose();
  }

  PuzzleEditorController get controller => widget.controller;

  Future<void> _renamePuzzle(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) =>
          RenamePuzzleDialog(currentName: controller.puzzle.name),
    );
    if (name == null) return;
    controller.renamePuzzle(name);
  }

  Future<void> _savePuzzle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await controller.savePuzzle();
    messenger.showSnackBar(const SnackBar(content: Text('Gespeichert')));
  }

  Future<void> _verifyPuzzle(BuildContext context) async {
    await controller.verifyPuzzle();
    final report = controller.verificationReport;
    if (report == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => VerificationResultDialog(
        puzzle: controller.puzzle,
        report: report,
        createReplayController: widget.createReplayController,
        onSave: () => _savePuzzle(context),
      ),
    );
  }

  Widget _buildActionBar(BuildContext context, {required bool isCompact}) =>
      ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Row(
          mainAxisSize: .min,
          spacing: _actionSpacingPixels,
          children: [
            EditorActionButton(
              label: 'Blockierungen',
              icon: controller.showsExclusionMarks
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
              onPressed: controller.toggleExclusionMarks,
              isCompact: isCompact,
            ),
            EditorActionButton(
              label: 'Umbenennen',
              icon: Icons.edit_rounded,
              onPressed: () => _renamePuzzle(context),
              isCompact: isCompact,
            ),
            EditorActionButton(
              label: 'Prüfen',
              icon: Icons.fact_check_rounded,
              onPressed: controller.isVerifying
                  ? null
                  : () => _verifyPuzzle(context),
              isCompact: isCompact,
            ),
            EditorActionButton(
              label: 'Speichern',
              icon: Icons.save_rounded,
              onPressed: () => _savePuzzle(context),
              isCompact: isCompact,
              isPrimary: true,
            ),
          ],
        ),
      );

  CursorPreview _cursorPreview() =>
      switch ((controller.selectedTool, _hoveredBorderEdge, _hoveredCell)) {
        (ObjectTool(:final objectType), final hoveredEdge?, _)
            when objectType.isBorderObject =>
          controller.cursorPreviewAtEdge(hoveredEdge),
        (ObjectTool(:final objectType), null, _)
            when objectType.isBorderObject =>
          CursorPreview.none,
        (EraserTool(), final hoveredEdge?, _) => controller.cursorPreviewAtEdge(
          hoveredEdge,
        ),
        (_, _, final hoveredCell?) => controller.cursorPreviewAt(hoveredCell),
        _ => CursorPreview.none,
      };

  bool get _isMultiCellObjectTool => switch (controller.selectedTool) {
    ObjectTool(:final objectType) => objectType.isMultiCell,
    _ => false,
  };

  bool get _isBorderObjectTool => switch (controller.selectedTool) {
    ObjectTool(:final objectType) => objectType.isBorderObject,
    _ => false,
  };

  bool get _isEraserTool => controller.selectedTool is EraserTool;

  bool get _targetsBorderEdges => _isBorderObjectTool || _isEraserTool;

  @override
  Widget build(BuildContext context) {
    final widthPixels = MediaQuery.sizeOf(context).width;
    final hasCompactActions = widthPixels < _labeledActionsMinimumWidthPixels;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyR):
            _rotateSelectedObjectClockwise,
        const SingleActivator(LogicalKeyboardKey.keyR, shift: true):
            _rotateSelectedObjectCounterClockwise,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => Text(controller.puzzle.name),
            ),
            actions: [
              Padding(
                padding: _appBarActionBarPadding,
                child: _buildActionBar(context, isCompact: hasCompactActions),
              ),
            ],
          ),
          body: ResponsiveMapLayout(
            map: Padding(
              padding: const EdgeInsets.all(_mapPaddingPixels),
              child: Stack(
                children: [
                  ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) => TransformableView(
                      controller: _viewTransformController,
                      contentSizeFor: (slotSize) => mapViewContentSize(
                        slotSize,
                        columnCount: controller.puzzle.columnCount,
                        rowCount: controller.puzzle.rowCount,
                      ),
                      child: MapView(
                        puzzle: controller.puzzle,
                        placements: controller.draftPlacements,
                        exclusionMarks: controller.exclusionMarks,
                        cursorPreview: _cursorPreview(),
                        onCellPointed: _isBorderObjectTool
                            ? null
                            : controller.applySelectedToolAt,
                        allowsPointedDrag: !_isMultiCellObjectTool,
                        onBorderEdgePointed: _targetsBorderEdges
                            ? controller.applySelectedToolAtEdge
                            : null,
                        onlyOccupiedBorderEdges: _isEraserTool,
                        onHoveredCell: _isBorderObjectTool ? null : _hoverCell,
                        onHoveredBorderEdge: _targetsBorderEdges
                            ? _hoverBorderEdge
                            : null,
                        objectTexture: const ConnectedObjectTexture(),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: EditorPreviewBadge(
                      controller: controller,
                      onRotateCounterClockwise:
                          _rotateSelectedObjectCounterClockwise,
                      onRotateClockwise: _rotateSelectedObjectClockwise,
                    ),
                  ),
                ],
              ),
            ),
            menuBuilder: (context, scrollController, header) => EditorToolPanel(
              controller: controller,
              objectOrientation: _objectOrientation,
              scrollController: scrollController,
              header: header,
            ),
          ),
        ),
      ),
    );
  }
}
