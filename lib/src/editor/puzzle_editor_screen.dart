import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../layout/index.dart';
import '../map/index.dart';
import '../theme/index.dart';
import '../view/index.dart';
import '../visualization/index.dart';
import 'editor_action_button.dart';
import 'editor_preview_badge.dart';
import 'editor_tool_panel.dart';
import 'puzzle_editor_controller.dart';
import 'puzzle_settings_dialog.dart';
import 'tool/index.dart';
import 'unsaved_changes_dialog.dart';
import 'verification_dialog.dart';

const _labeledActionsMinimumWidthPixels = 960.0;
const _mapPaddingPixels = 16.0;
const _actionSpacingPixels = 8.0;
const _appBarActionBarPadding = EdgeInsets.only(right: 8);

class PuzzleEditorScreen extends StatefulWidget {
  const PuzzleEditorScreen({
    super.key,
    required this.controller,
    required this.createReplayController,
  });

  final PuzzleEditorController controller;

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
    if (controller.selectedTool
        case ObjectTool(:final objectType, :final variant)
        when objectType.isRotatable && variant.isMultiCell) {
      final nextOrientation = rotate(_objectOrientation);
      setState(() => _objectOrientation = nextOrientation);
      controller.selectTool(
        ObjectTool(objectType, variant: variant, orientation: nextOrientation),
      );
    }
  }

  void _rotateSelectedObjectClockwise() =>
      _rotateSelectedObject((direction) => direction.rotatedClockwise);

  void _rotateSelectedObjectCounterClockwise() =>
      _rotateSelectedObject((direction) => direction.rotatedCounterClockwise);

  @override
  void initState() {
    super.initState();
    scheduleMicrotask(() {
      if (mounted) controller.solutionPreview.start();
    });
  }

  @override
  void didUpdateWidget(PuzzleEditorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.solutionPreview.stop();
      scheduleMicrotask(() {
        if (mounted) widget.controller.solutionPreview.start();
      });
    }
  }

  @override
  void dispose() {
    controller.solutionPreview.stop();
    _viewTransformController.dispose();
    super.dispose();
  }

  PuzzleEditorController get controller => widget.controller;

  Future<void> _editSettings(BuildContext context) async {
    final settings = await showDialog<PuzzleSettings>(
      context: context,
      builder: (context) =>
          PuzzleSettingsDialog(settings: controller.puzzle.settings),
    );
    if (settings == null) return;
    controller.changeSettings(settings);
  }

  Future<void> _savePuzzle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await controller.savePuzzle();
    messenger.showSnackBar(const SnackBar(content: Text('Gespeichert')));
  }

  Future<void> _confirmLeaveWithUnsavedChanges(BuildContext context) async {
    final action = await showDialog<UnsavedChangesAction>(
      context: context,
      builder: (_) => const UnsavedChangesDialog(),
    );
    if (!context.mounted || action == null) return;
    if (action == UnsavedChangesAction.save) {
      await controller.savePuzzle();
      if (!context.mounted) return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _verifyPuzzle(BuildContext context) async {
    unawaited(controller.verifyPuzzle());
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => VerificationDialog(
        controller: controller,
        createReplayController: widget.createReplayController,
        onSave: () => _savePuzzle(context),
      ),
    );
    controller.cancelVerification();
  }

  Widget _buildActionBar(BuildContext context, {required bool isCompact}) =>
      ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Row(
          mainAxisSize: .min,
          spacing: _actionSpacingPixels,
          children: [
            EditorActionButton(
              label: 'Vorschau',
              tooltip: 'Lösungsvorschau',
              icon: controller.solutionPreview.enabled
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
              onPressed: controller.solutionPreview.toggleEnabled,
              isCompact: isCompact,
            ),
            EditorActionButton(
              label: 'Einstellungen',
              icon: Icons.settings_rounded,
              onPressed: () => _editSettings(context),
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
    ObjectTool(:final variant) => variant.isMultiCell,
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
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => PopScope(
        canPop: !controller.dirty,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          unawaited(_confirmLeaveWithUnsavedChanges(context));
        },
        child: child ?? const SizedBox.shrink(),
      ),
      child: CallbackShortcuts(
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
                builder: (context, _) => Text(
                  controller.puzzle.name,
                  style: appBarPuzzleTitleTextStyle,
                ),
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
                          placements: controller.solutionPreview.placements,
                          blockedCells: controller.solutionPreview.blockedCells,
                          candidateMarks:
                              controller.solutionPreview.candidateMarks,
                          cursorPreview: _cursorPreview(),
                          onCellPointed: _isBorderObjectTool
                              ? null
                              : controller.applySelectedToolInStrokeAt,
                          onCellStrokeEnd: _isBorderObjectTool
                              ? null
                              : controller.endToolStroke,
                          allowsPointedDrag: !_isMultiCellObjectTool,
                          onBorderEdgePointed: _targetsBorderEdges
                              ? controller.applySelectedToolAtEdge
                              : null,
                          onlyOccupiedBorderEdges: _isEraserTool,
                          onHoveredCell: _isBorderObjectTool
                              ? null
                              : _hoverCell,
                          onHoveredBorderEdge: _targetsBorderEdges
                              ? _hoverBorderEdge
                              : null,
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
              menuBuilder: (context, scrollController, header) =>
                  EditorToolPanel(
                    controller: controller,
                    objectOrientation: _objectOrientation,
                    scrollController: scrollController,
                    header: header,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
