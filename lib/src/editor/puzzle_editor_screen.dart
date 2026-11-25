import 'package:material_ui/material_ui.dart';

import '../map/index.dart';
import '../visualization/index.dart';
import 'editor_action_button.dart';
import 'editor_tool_panel.dart';
import 'puzzle_editor_controller.dart';
import 'rename_puzzle_dialog.dart';
import 'verification_result_dialog.dart';

const _wideLayoutMinimumWidthPixels = 600.0;
const _labeledActionsMinimumWidthPixels = 960.0;
const _sidePanelWidthPixels = 280.0;
const _bottomPanelHeightFraction = 0.4;
const _mapPaddingPixels = 16.0;
const _toolPanelPadding = EdgeInsets.all(8);
const _actionSpacingPixels = 8.0;
const _appBarActionBarPadding = EdgeInsets.only(right: 8);

/// Edits a puzzle: renames it, paints areas, objects and draft placements
/// with the selected tool, toggles exclusion marks, verifies and saves it.
class PuzzleEditorScreen extends StatelessWidget {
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
        createReplayController: createReplayController,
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

  @override
  Widget build(BuildContext context) {
    final widthPixels = MediaQuery.sizeOf(context).width;
    final isWide = widthPixels >= _wideLayoutMinimumWidthPixels;
    final hasCompactActions = widthPixels < _labeledActionsMinimumWidthPixels;
    return Scaffold(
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final map = Padding(
            padding: const EdgeInsets.all(_mapPaddingPixels),
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => MapView(
                puzzle: controller.puzzle,
                placements: controller.draftPlacements,
                exclusionMarks: controller.exclusionMarks,
                onCellPointed: controller.applySelectedToolAt,
              ),
            ),
          );
          final toolPanel = Card(
            child: Padding(
              padding: _toolPanelPadding,
              child: EditorToolPanel(controller: controller),
            ),
          );
          if (isWide) {
            return Row(
              crossAxisAlignment: .stretch,
              children: [
                SizedBox(width: _sidePanelWidthPixels, child: toolPanel),
                Expanded(child: map),
              ],
            );
          }
          return Column(
            children: [
              Expanded(child: map),
              SizedBox(
                height: constraints.maxHeight * _bottomPanelHeightFraction,
                child: toolPanel,
              ),
            ],
          );
        },
      ),
    );
  }
}
