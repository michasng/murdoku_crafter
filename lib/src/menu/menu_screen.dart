import 'package:material_ui/material_ui.dart';

import '../app/app_update_controller.dart';
import '../domain/index.dart';
import '../editor/index.dart';
import '../persistence/index.dart';
import '../play/index.dart';
import '../print/index.dart';
import '../theme/index.dart';
import '../visualization/index.dart';
import 'choose_destination_dialog.dart';
import 'confirm_delete_dialog.dart';
import 'create_puzzle_dialog.dart';
import 'group_card.dart';
import 'group_menu_view.dart';
import 'group_name_dialog.dart';
import 'new_puzzle_settings.dart';
import 'puzzle_action.dart';
import 'puzzle_destination.dart';
import 'puzzle_menu_controller.dart';
import 'top_level_menu_view.dart';
import 'unreadable_puzzle_card.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    required this.controller,
    required this.createEditorController,
    required this.createReplayController,
    required this.createPlayController,
    required this.themeController,
    this.updateController,
  });

  final PuzzleMenuController controller;

  final PuzzleEditorController Function(Puzzle puzzle) createEditorController;

  final CreateSolverReplayController createReplayController;

  final PlaySessionController Function(Puzzle puzzle) createPlayController;

  final ThemeController themeController;

  final AppUpdateController? updateController;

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

  Future<void> _deletePuzzle(String id, String name) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDeleteDialog(puzzleName: name),
    );
    if (isConfirmed != true) return;
    await widget.controller.deletePuzzle(id);
  }

  ThemeData _themeFor(Puzzle puzzle) =>
      buildTheme(puzzle.colorScheme ?? widget.themeController.colorScheme);

  Future<void> _editSettings(Puzzle puzzle) async {
    final settings = await showDialog<PuzzleSettings>(
      context: context,
      builder: (context) => PuzzleSettingsDialog(settings: puzzle.settings),
    );
    if (settings == null) return;
    await widget.controller.changePuzzleSettings(puzzle, settings);
  }

  Future<void> _editPuzzle(Puzzle puzzle) async {
    final editorController = widget.createEditorController(puzzle);
    final editorRoute = MaterialPageRoute<void>(
      builder: (context) => ListenableBuilder(
        listenable: Listenable.merge([
          editorController,
          widget.themeController,
        ]),
        builder: (context, child) => Theme(
          data: _themeFor(editorController.puzzle),
          child: child ?? const SizedBox.shrink(),
        ),
        child: PuzzleEditorScreen(
          controller: editorController,
          createReplayController: widget.createReplayController,
        ),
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
      builder: (context) => ListenableBuilder(
        listenable: widget.themeController,
        builder: (context, child) => Theme(
          data: _themeFor(playController.puzzle),
          child: child ?? const SizedBox.shrink(),
        ),
        child: PlayScreen(
          controller: playController,
          printer: widget.controller.printer,
        ),
      ),
    );
    await Navigator.of(context).push(playRoute);
    await playRoute.completed;
    playController.dispose();
  }

  Future<void> _showHelp() =>
      showHelpDialog(context, printer: widget.controller.printer);

  Future<void> _printSelected() async {
    if (!widget.controller.printable) return;
    final puzzles = widget.controller.selectedPuzzles;
    final horizontalMargins = await showDialog<PrintHorizontalMargins>(
      context: context,
      builder: (context) => PrintPreviewDialog.puzzles(puzzles: puzzles),
    );
    if (horizontalMargins == null || !mounted) return;
    try {
      await widget.controller.printSelected(
        horizontalMargins: horizontalMargins,
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Drucken fehlgeschlagen')));
    }
  }

  Future<void> _copyPuzzles(Iterable<String> puzzleIds) => _transferPuzzles(
    puzzleIds,
    dialogTitle: 'Wohin kopieren?',
    groups: widget.controller.groups,
    ungroupedIncluded: true,
    transfer: widget.controller.copyPuzzles,
    pastParticiple: 'kopiert',
  );

  Future<void> _movePuzzles(Iterable<String> puzzleIds) {
    if (!widget.controller.movable) return Future.value();
    return _transferPuzzles(
      puzzleIds,
      dialogTitle: 'Wohin verschieben?',
      groups: widget.controller.moveTargetGroups,
      ungroupedIncluded: widget.controller.activeGroupId != null,
      transfer: widget.controller.movePuzzles,
      pastParticiple: 'verschoben',
    );
  }

  Future<void> _transferPuzzles(
    Iterable<String> puzzleIds, {
    required String dialogTitle,
    required List<PuzzleGroup> groups,
    required bool ungroupedIncluded,
    required Future<void> Function(
      Iterable<String> puzzleIds,
      PuzzleDestination destination,
    )
    transfer,
    required String pastParticiple,
  }) async {
    final ids = puzzleIds.toList();
    if (ids.isEmpty) return;
    final destination = await showDialog<PuzzleDestination>(
      context: context,
      builder: (context) => ChooseDestinationDialog(
        title: dialogTitle,
        groups: groups,
        ungroupedIncluded: ungroupedIncluded,
      ),
    );
    if (destination == null) return;
    await transfer(ids, destination);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${ids.length} Rätsel $pastParticiple')),
    );
  }

  Future<void> _runPuzzleAction(Puzzle puzzle, PuzzleAction action) =>
      switch (action) {
        .play => _playPuzzle(puzzle),
        .settings => _editSettings(puzzle),
        .edit => _editPuzzle(puzzle),
        .copy => _copyPuzzles([puzzle.id]),
        .move => _movePuzzles([puzzle.id]),
        .download => widget.controller.downloadPuzzle(puzzle),
        .delete => _deletePuzzle(puzzle.id, puzzle.name),
      };

  Future<void> _upgradePuzzle(UpgradeablePuzzle puzzle) async {
    try {
      await widget.controller.upgradePuzzle(puzzle);
    } on Object catch (error) {
      if (!mounted) return;
      final message = switch (error) {
        FormatException(:final message) when message.isNotEmpty => message,
        _ => error.toString(),
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Aktualisieren fehlgeschlagen: $message')),
      );
    }
  }

  Future<void> _runUnreadablePuzzleAction(
    UnreadablePuzzle puzzle,
    UnreadablePuzzleAction action,
  ) => switch ((puzzle, action)) {
    (final UpgradeablePuzzle upgradeable, .upgrade) => _upgradePuzzle(
      upgradeable,
    ),
    (_, .download) => widget.controller.downloadUnreadablePuzzle(puzzle),
    (_, .delete) => _deletePuzzle(puzzle.id, puzzle.name),
    (_, .upgrade) => Future.value(),
  };

  Future<void> _createGroup() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const GroupNameDialog(),
    );
    if (name == null) return;
    await widget.controller.createGroup(name);
  }

  Future<void> _renameGroup(PuzzleGroup group) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => GroupNameDialog(initialName: group.name),
    );
    if (name == null) return;
    await widget.controller.renameGroup(group.id, name);
  }

  Future<void> _runGroupAction(PuzzleGroup group, GroupAction action) =>
      switch (action) {
        .rename => _renameGroup(group),
        .delete => widget.controller.deleteGroup(group.id),
      };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) => switch (widget.controller.activeGroup) {
      null => TopLevelMenuView(
        controller: widget.controller,
        themeController: widget.themeController,
        updateController: widget.updateController,
        onCreateGroup: _createGroup,
        onCreatePuzzle: _createPuzzle,
        onUploadPuzzle: _uploadPuzzle,
        onShowHelp: _showHelp,
        onPrintSelected: _printSelected,
        onCopySelected: () =>
            _copyPuzzles(widget.controller.selectedPuzzleIds),
        onMoveSelected: () =>
            _movePuzzles(widget.controller.selectedPuzzleIds),
        onGroupAction: _runGroupAction,
        onPuzzleAction: _runPuzzleAction,
        onUnreadablePuzzleAction: _runUnreadablePuzzleAction,
      ),
      final group => GroupMenuView(
        group: group,
        controller: widget.controller,
        themeController: widget.themeController,
        updateController: widget.updateController,
        onCreatePuzzle: _createPuzzle,
        onUploadPuzzle: _uploadPuzzle,
        onShowHelp: _showHelp,
        onPrintSelected: _printSelected,
        onCopySelected: () =>
            _copyPuzzles(widget.controller.selectedPuzzleIds),
        onMoveSelected: () =>
            _movePuzzles(widget.controller.selectedPuzzleIds),
        onPuzzleAction: _runPuzzleAction,
      ),
    },
  );
}
