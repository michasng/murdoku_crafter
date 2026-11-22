import 'package:material_ui/material_ui.dart';

import '../map/index.dart';
import '../visualization/index.dart';
import 'editor_tool_panel.dart';
import 'puzzle_editor_controller.dart';
import 'rename_puzzle_dialog.dart';
import 'verification_result_dialog.dart';

const _wideLayoutMinimumWidthPixels = 600.0;
const _sidePanelWidthPixels = 280.0;
const _bottomPanelHeightFraction = 0.4;
const _mapPaddingPixels = 16.0;
const _toolPanelPadding = EdgeInsets.all(8);
const _actionSpacingPixels = 8.0;
const _appBarActionBarPadding = EdgeInsets.only(right: 8);
const _bodyActionBarPadding = EdgeInsets.fromLTRB(12, 8, 12, 0);

/// Edits a puzzle: renames it, paints areas, objects and draft placements
/// with the selected tool, verifies and saves it.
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
      ),
    );
  }

  Widget _buildActionBar(BuildContext context) => Wrap(
    spacing: _actionSpacingPixels,
    runSpacing: _actionSpacingPixels,
    alignment: .end,
    children: [
      FilledButton.tonalIcon(
        onPressed: () => _renamePuzzle(context),
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Umbenennen'),
      ),
      ListenableBuilder(
        listenable: controller,
        builder: (context, _) => FilledButton.tonalIcon(
          onPressed: controller.isVerifying
              ? null
              : () => _verifyPuzzle(context),
          icon: const Icon(Icons.fact_check_rounded),
          label: const Text('Prüfen'),
        ),
      ),
      FilledButton.icon(
        onPressed: () => _savePuzzle(context),
        icon: const Icon(Icons.save_rounded),
        label: const Text('Speichern'),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.sizeOf(context).width >= _wideLayoutMinimumWidthPixels;
    return Scaffold(
      appBar: AppBar(
        title: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Text(controller.puzzle.name),
        ),
        actions: [
          if (isWide)
            Padding(
              padding: _appBarActionBarPadding,
              child: _buildActionBar(context),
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
              Padding(
                padding: _bodyActionBarPadding,
                child: SizedBox(
                  width: .infinity,
                  child: _buildActionBar(context),
                ),
              ),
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
