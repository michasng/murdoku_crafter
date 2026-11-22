import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../editor/index.dart';
import '../play/index.dart';
import '../theme/index.dart';
import '../visualization/index.dart';
import 'confirm_delete_dialog.dart';
import 'create_puzzle_dialog.dart';
import 'new_puzzle_settings.dart';
import 'puzzle_action.dart';
import 'puzzle_card.dart';
import 'puzzle_menu_controller.dart';

const _listPadding = EdgeInsets.only(top: 8, bottom: 96);

/// Lists all stored puzzles; creates, plays, deletes, downloads and uploads
/// them.
class MenuScreen extends StatefulWidget {
  /// Creates the menu backed by [controller] that edits puzzles with
  /// controllers from [createEditorController], replays the solver's steps
  /// with controllers from [createReplayController] and plays puzzles with
  /// controllers from [createPlayController], and lets the user choose the
  /// palette of [themeController].
  const MenuScreen({
    super.key,
    required this.controller,
    required this.createEditorController,
    required this.createReplayController,
    required this.createPlayController,
    required this.themeController,
  });

  /// Lists and manages puzzles.
  final PuzzleMenuController controller;

  /// Creates the controller for editing a puzzle.
  final PuzzleEditorController Function(Puzzle puzzle) createEditorController;

  /// Creates the controller for replaying the solver's steps.
  final CreateSolverReplayController createReplayController;

  /// Creates the controller for playing a puzzle.
  final PlaySessionController Function(Puzzle puzzle) createPlayController;

  /// Holds the palette the app is colored with.
  final ThemeController themeController;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.loadPuzzles();
  }

  Future<void> _createPuzzle() async {
    final settings = await showDialog<NewPuzzleSettings>(
      context: context,
      builder: (context) => const CreatePuzzleDialog(),
    );
    if (settings == null) return;
    await widget.controller.createPuzzle(
      name: settings.name,
      columnCount: settings.columnCount,
      rowCount: settings.rowCount,
    );
  }

  Future<void> _uploadPuzzle() async {
    try {
      await widget.controller.uploadPuzzle();
    } on FormatException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Die Datei enthält kein gültiges Rätsel.'),
        ),
      );
    }
  }

  Future<void> _deletePuzzle(Puzzle puzzle) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDeleteDialog(puzzleName: puzzle.name),
    );
    if (isConfirmed != true) return;
    await widget.controller.deletePuzzle(puzzle.id);
  }

  Future<void> _editPuzzle(Puzzle puzzle) async {
    final editorController = widget.createEditorController(puzzle);
    final editorRoute = MaterialPageRoute<void>(
      builder: (context) => PuzzleEditorScreen(
        controller: editorController,
        createReplayController: widget.createReplayController,
      ),
    );
    await Navigator.of(context).push(editorRoute);
    await widget.controller.loadPuzzles();
    await editorRoute.completed;
    editorController.dispose();
  }

  Future<void> _playPuzzle(Puzzle puzzle) async {
    final playController = widget.createPlayController(puzzle);
    final playRoute = MaterialPageRoute<void>(
      builder: (context) => PlayScreen(controller: playController),
    );
    await Navigator.of(context).push(playRoute);
    await playRoute.completed;
    playController.dispose();
  }

  Future<void> _printPuzzle(Puzzle puzzle) async {
    try {
      await widget.controller.printPuzzle(puzzle);
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Drucken fehlgeschlagen')));
    }
  }

  Future<void> _runPuzzleAction(Puzzle puzzle, PuzzleAction action) =>
      switch (action) {
        .play => _playPuzzle(puzzle),
        .edit => _editPuzzle(puzzle),
        .download => widget.controller.downloadPuzzle(puzzle),
        .print => _printPuzzle(puzzle),
        .delete => _deletePuzzle(puzzle),
      };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Murdoku'),
      actions: [
        IconButton(
          onPressed: _uploadPuzzle,
          tooltip: 'Rätsel hochladen',
          icon: const Icon(Icons.upload),
        ),
        PalettePickerButton(controller: widget.themeController),
      ],
    ),
    body: ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final puzzles = widget.controller.puzzles;
        if (puzzles.isEmpty) {
          return const Center(child: Text('Noch keine Rätsel'));
        }
        return ListView(
          padding: _listPadding,
          children: [
            for (final puzzle in puzzles)
              PuzzleCard(
                key: ValueKey(puzzle.id),
                puzzle: puzzle,
                isPrinting: widget.controller.printingPuzzleId == puzzle.id,
                isAnyPuzzlePrinting: widget.controller.printingPuzzleId != null,
                onActionSelected: (action) => _runPuzzleAction(puzzle, action),
              ),
          ],
        );
      },
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _createPuzzle,
      icon: const Icon(Icons.add),
      label: const Text('Neues Rätsel'),
    ),
  );
}
