import 'package:material_ui/material_ui.dart';

import '../app/app_update_controller.dart';
import '../domain/index.dart';
import '../persistence/index.dart';
import '../theme/index.dart';
import 'card_layout.dart';
import 'group_card.dart';
import 'menu_scaffold.dart';
import 'puzzle_action.dart';
import 'puzzle_card.dart';
import 'puzzle_menu_controller.dart';
import 'selection_action_bar.dart';
import 'top_level_menu_item.dart';
import 'unreadable_puzzle_card.dart';

const _logoHeightPixels = 36.0;
const _unreadableHeadingPadding = EdgeInsets.fromLTRB(16, 16, 16, 4);

class TopLevelMenuView extends StatelessWidget {
  const TopLevelMenuView({
    super.key,
    required this.controller,
    required this.themeController,
    this.updateController,
    required this.onCreateGroup,
    required this.onCreatePuzzle,
    required this.onUploadPuzzle,
    required this.onPrintSelected,
    required this.onMoveSelectedToGroup,
    required this.onGroupAction,
    required this.onPuzzleAction,
    required this.onUnreadablePuzzleAction,
  });

  final PuzzleMenuController controller;

  final ThemeController themeController;

  final AppUpdateController? updateController;

  final VoidCallback onCreateGroup;

  final VoidCallback onCreatePuzzle;

  final VoidCallback onUploadPuzzle;

  final VoidCallback onPrintSelected;

  final VoidCallback onMoveSelectedToGroup;

  final void Function(PuzzleGroup group, GroupAction action) onGroupAction;

  final void Function(Puzzle puzzle, PuzzleAction action) onPuzzleAction;

  final void Function(UnreadablePuzzle puzzle, UnreadablePuzzleAction action)
  onUnreadablePuzzleAction;

  @override
  Widget build(BuildContext context) {
    final items = controller.topLevelItems;
    final unreadablePuzzles = controller.unreadablePuzzles;
    final groupTargetsAvailable = controller.moveTargetGroups.isNotEmpty;
    return MenuScaffold(
      title: Image.asset(
        'assets/logos/murdoku_crafter_drip.png',
        height: _logoHeightPixels,
        semanticLabel: 'Murdoku Crafter',
      ),
      selectionBar: SelectionActionBar(
        controller: controller,
        grouped: false,
        onPrintSelected: onPrintSelected,
        onMoveSelectedToGroup: onMoveSelectedToGroup,
      ),
      extraActions: [
        IconButton(
          onPressed: onCreateGroup,
          tooltip: 'Neue Gruppe',
          icon: const Icon(Icons.create_new_folder_outlined),
        ),
      ],
      themeController: themeController,
      updateController: updateController,
      onUploadPuzzle: onUploadPuzzle,
      onCreatePuzzle: onCreatePuzzle,
      body: items.isEmpty && unreadablePuzzles.isEmpty
          ? const Center(child: Text('Noch keine Rätsel'))
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: menuListPadding,
                  sliver: SliverReorderableList(
                    itemCount: items.length,
                    onReorderItem: (oldIndex, newIndex) =>
                        controller.moveTopLevelItem(
                          oldIndex: oldIndex,
                          newIndex: newIndex,
                        ),
                    itemBuilder: (context, index) => switch (items[index]) {
                      GroupMenuItem(:final group, :final puzzles) => GroupCard(
                        key: ValueKey('group:${group.id}'),
                        group: group,
                        puzzleCount: puzzles.length,
                        index: index,
                        onOpen: () => controller.enterGroup(group.id),
                        onActionSelected: (action) =>
                            onGroupAction(group, action),
                      ),
                      PuzzleMenuItem(:final puzzle) => PuzzleCard(
                        key: ValueKey('puzzle:${puzzle.id}'),
                        puzzle: puzzle,
                        index: index,
                        selected: controller.isSelected(puzzle.id),
                        grouped: false,
                        groupTargetsAvailable: groupTargetsAvailable,
                        onSelectedChanged: (_) =>
                            controller.togglePuzzleSelected(puzzle.id),
                        onActionSelected: (action) =>
                            onPuzzleAction(puzzle, action),
                      ),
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
                      latestSchemaVersion: controller.latestSchemaVersion,
                      onActionSelected: (action) =>
                          onUnreadablePuzzleAction(puzzle, action),
                    );
                  },
                ),
                const SliverPadding(padding: menuListBottomPadding),
              ],
            ),
    );
  }
}
