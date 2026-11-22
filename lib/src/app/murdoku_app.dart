import 'package:material_ui/material_ui.dart';

import '../menu/index.dart';
import 'build_pastel_theme.dart';

/// The Murdoku app, starting at the menu.
class MurdokuApp extends StatelessWidget {
  /// Creates the app with the menu's [menuController].
  const MurdokuApp({super.key, required this.menuController});

  /// Lists and creates puzzles for the menu.
  final PuzzleMenuController menuController;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Murdoku',
    theme: buildPastelTheme(),
    home: MenuScreen(controller: menuController),
  );
}
