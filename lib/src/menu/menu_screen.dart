import 'package:material_ui/material_ui.dart';

import '../app/app_update_controller.dart';
import '../domain/index.dart';
import '../editor/index.dart';
import '../persistence/index.dart';
import '../play/index.dart';
import '../print/index.dart';
import '../theme/index.dart';
import '../visualization/index.dart';
import 'app_update_banner.dart';
import 'confirm_delete_dialog.dart';
import 'create_puzzle_dialog.dart';
import 'new_puzzle_settings.dart';
import 'print_selected_bar.dart';
import 'puzzle_action.dart';
import 'puzzle_card.dart';
import 'puzzle_menu_controller.dart';
import 'unreadable_puzzle_card.dart';

const _listPadding = EdgeInsets.only(top: 8);
const _unreadableHeadingPadding = EdgeInsets.fromLTRB(16, 16, 16, 4);
const _unreadableListBottomPadding = EdgeInsets.only(bottom: 96);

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
        child: PlayScreen(controller: playController),
      ),
    );
    await Navigator.of(context).push(playRoute);
    await playRoute.completed;
    playController.dispose();
  }

  Future<void> _printSelected() async {
    if (!widget.controller.printable) return;
    final puzzles = widget.controller.selectedPuzzles;
    final horizontalMargins = await showDialog<PrintHorizontalMargins>(
      context: context,
      builder: (context) => PrintPreviewDialog(puzzles: puzzles),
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

  Future<void> _runPuzzleAction(Puzzle puzzle, PuzzleAction action) =>
      switch (action) {
        .play => _playPuzzle(puzzle),
        .settings => _editSettings(puzzle),
        .edit => _editPuzzle(puzzle),
        .duplicate || .moveToGroup || .removeFromGroup => Future.value(),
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Image.asset(
        'assets/logos/murdoku_crafter_drip.png',
        height: 36,
        semanticLabel: 'Murdoku Crafter',
      ),
      actions: [
        ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) => PrintSelectedBar(
            controller: widget.controller,
            onPrintSelected: _printSelected,
          ),
        ),
        IconButton(
          onPressed: _uploadPuzzle,
          tooltip: 'Rätsel hochladen',
          icon: const Icon(Icons.upload),
        ),
        ColorSchemePickerButton(controller: widget.themeController),
      ],
    ),
    body: Column(
      children: [
        if (widget.updateController case final updateController?)
          ListenableBuilder(
            listenable: updateController,
            builder: (context, _) => updateController.bannerVisible
                ? AppUpdateBanner(
                    onApplyUpdate: updateController.applyUpdate,
                    onDismiss: updateController.dismiss,
                  )
                : const SizedBox.shrink(),
          ),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final puzzles = widget.controller.puzzles;
              final unreadablePuzzles = widget.controller.unreadablePuzzles;
              if (puzzles.isEmpty && unreadablePuzzles.isEmpty) {
                return const Center(child: Text('Noch keine Rätsel'));
              }
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: _listPadding,
                    sliver: SliverReorderableList(
                      itemCount: puzzles.length,
                      onReorderItem: (oldIndex, newIndex) => widget.controller
                          .movePuzzle(oldIndex: oldIndex, newIndex: newIndex),
                      itemBuilder: (context, index) {
                        final puzzle = puzzles[index];
                        return PuzzleCard(
                          key: ValueKey(puzzle.id),
                          puzzle: puzzle,
                          index: index,
                          selected: widget.controller.isSelected(puzzle.id),
                          onSelectedChanged: (_) =>
                              widget.controller.togglePuzzleSelected(puzzle.id),
                          onActionSelected: (action) =>
                              _runPuzzleAction(puzzle, action),
                        );
                      },
                    ),
                  ),
                  if (unreadablePuzzles.isNotEmpty)
                    SliverPadding(
                      padding: _unreadableHeadingPadding,
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          'Unlesbare Rätsel',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                  SliverList.builder(
                    itemCount: unreadablePuzzles.length,
                    itemBuilder: (context, index) {
                      final puzzle = unreadablePuzzles[index];
                      return UnreadablePuzzleCard(
                        key: ValueKey(puzzle.id),
                        puzzle: puzzle,
                        latestSchemaVersion:
                            widget.controller.latestSchemaVersion,
                        onActionSelected: (action) =>
                            _runUnreadablePuzzleAction(puzzle, action),
                      );
                    },
                  ),
                  const SliverPadding(padding: _unreadableListBottomPadding),
                ],
              );
            },
          ),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _createPuzzle,
      icon: const Icon(Icons.add),
      label: const Text('Neues Rätsel'),
    ),
  );
}
