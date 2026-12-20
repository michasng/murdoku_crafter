import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../editor/index.dart';
import '../menu/index.dart';
import '../play/index.dart';
import '../theme/index.dart';
import '../visualization/index.dart';
import 'app_update_controller.dart';

class MurdokuApp extends StatelessWidget {
  const MurdokuApp({
    super.key,
    required this.menuController,
    required this.createEditorController,
    required this.createReplayController,
    required this.createPlayController,
    required this.themeController,
    this.updateController,
  });

  final PuzzleMenuController menuController;

  final PuzzleEditorController Function(Puzzle puzzle) createEditorController;

  final CreateSolverReplayController createReplayController;

  final PlaySessionController Function(Puzzle puzzle) createPlayController;

  final ThemeController themeController;

  final AppUpdateController? updateController;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: themeController,
    builder: (context, home) => MaterialApp(
      title: 'Murdoku',
      theme: buildTheme(themeController.colorScheme),
      home: home,
    ),
    child: MenuScreen(
      controller: menuController,
      createEditorController: createEditorController,
      createReplayController: createReplayController,
      createPlayController: createPlayController,
      themeController: themeController,
      updateController: updateController,
    ),
  );
}
