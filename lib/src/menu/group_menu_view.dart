import 'package:material_ui/material_ui.dart';

import '../app/app_update_controller.dart';
import '../domain/index.dart';
import '../theme/index.dart';
import 'card_layout.dart';
import 'menu_scaffold.dart';
import 'puzzle_action.dart';
import 'puzzle_card.dart';
import 'puzzle_menu_controller.dart';
import 'selection_action_bar.dart';

class GroupMenuView extends StatelessWidget {
  const GroupMenuView({
    super.key,
    required this.group,
    required this.controller,
    required this.themeController,
    this.updateController,
    required this.onCreatePuzzle,
    required this.onUploadPuzzle,
    required this.onShowHelp,
    required this.onPrintSelected,
    required this.onCopySelected,
    required this.onMoveSelected,
    required this.onPuzzleAction,
  });

  final PuzzleGroup group;

  final PuzzleMenuController controller;

  final ThemeController themeController;

  final AppUpdateController? updateController;

  final VoidCallback onCreatePuzzle;

  final VoidCallback onUploadPuzzle;

  final VoidCallback onShowHelp;

  final VoidCallback onPrintSelected;

  final VoidCallback onCopySelected;

  final VoidCallback onMoveSelected;

  final void Function(Puzzle puzzle, PuzzleAction action) onPuzzleAction;

  @override
  Widget build(BuildContext context) {
    final puzzles = controller.activeGroupPuzzles;
    final movable = controller.movable;
    return MenuScaffold(
      leading: IconButton(
        onPressed: controller.exitGroup,
        tooltip: 'Zurück',
        icon: const Icon(Icons.arrow_back),
      ),
      title: Text(group.name),
      selectionBar: SelectionActionBar(
        controller: controller,
        onPrintSelected: onPrintSelected,
        onCopySelected: onCopySelected,
        onMoveSelected: onMoveSelected,
      ),
      themeController: themeController,
      updateController: updateController,
      onUploadPuzzle: onUploadPuzzle,
      onCreatePuzzle: onCreatePuzzle,
      onShowHelp: onShowHelp,
      body: puzzles.isEmpty
          ? const Center(child: Text('Noch keine Rätsel in dieser Gruppe'))
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: menuListPadding,
                  sliver: SliverReorderableList(
                    itemCount: puzzles.length,
                    onReorderItem: (oldIndex, newIndex) =>
                        controller.moveGroupPuzzle(
                          oldIndex: oldIndex,
                          newIndex: newIndex,
                        ),
                    itemBuilder: (context, index) {
                      final puzzle = puzzles[index];
                      return PuzzleCard(
                        key: ValueKey('puzzle:${puzzle.id}'),
                        puzzle: puzzle,
                        index: index,
                        selected: controller.isSelected(puzzle.id),
                        movable: movable,
                        onSelectedChanged: (_) =>
                            controller.togglePuzzleSelected(puzzle.id),
                        onActionSelected: (action) =>
                            onPuzzleAction(puzzle, action),
                      );
                    },
                  ),
                ),
                const SliverPadding(padding: menuListBottomPadding),
              ],
            ),
    );
  }
}
