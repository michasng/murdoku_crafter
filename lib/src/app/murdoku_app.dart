import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../editor/index.dart';
import '../menu/index.dart';
import '../play/index.dart';
import '../theme/index.dart';
import '../visualization/index.dart';

/// The Murdoku app, starting at the menu.
class MurdokuApp extends StatelessWidget {
  /// Creates the app with the menu's [menuController] that edits puzzles
  /// with controllers from [createEditorController], replays the solver's
  /// steps with controllers from [createReplayController] and plays puzzles
  /// with controllers from [createPlayController], colored by the palette of
  /// [themeController].
  const MurdokuApp({
    super.key,
    required this.menuController,
    required this.createEditorController,
    required this.createReplayController,
    required this.createPlayController,
    required this.themeController,
  });

  /// Lists and creates puzzles for the menu.
  final PuzzleMenuController menuController;

  /// Creates the controller for editing a puzzle.
  final PuzzleEditorController Function(Puzzle puzzle) createEditorController;

  /// Creates the controller for replaying the solver's steps.
  final CreateSolverReplayController createReplayController;

  /// Creates the controller for playing a puzzle.
  final PlaySessionController Function(Puzzle puzzle) createPlayController;

  /// Holds the palette the app is colored with.
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: themeController,
    builder: (context, home) => MaterialApp(
      title: 'Murdoku',
      theme: buildTheme(themeController.palette),
      home: home,
    ),
    child: MenuScreen(
      controller: menuController,
      createEditorController: createEditorController,
      createReplayController: createReplayController,
      createPlayController: createPlayController,
      themeController: themeController,
    ),
  );
}
