import 'package:material_ui/material_ui.dart';

import '../map/index.dart';
import 'create_puzzle_dialog.dart';
import 'new_puzzle_settings.dart';
import 'puzzle_menu_controller.dart';

const _previewSizePixels = 72.0;

/// Lists all stored puzzles and creates new ones.
class MenuScreen extends StatefulWidget {
  /// Creates the menu backed by [controller].
  const MenuScreen({super.key, required this.controller});

  /// Lists and creates puzzles.
  final PuzzleMenuController controller;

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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Murdoku')),
    body: ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final puzzles = widget.controller.puzzles;
        if (puzzles.isEmpty) {
          return const Center(child: Text('Noch keine Rätsel'));
        }
        return ListView(
          children: [
            for (final puzzle in puzzles)
              ListTile(
                key: ValueKey(puzzle.id),
                leading: SizedBox.square(
                  dimension: _previewSizePixels,
                  child: IgnorePointer(
                    child: ExcludeSemantics(child: MapView(puzzle: puzzle)),
                  ),
                ),
                title: Text(puzzle.name),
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
