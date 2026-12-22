import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/tile_leading.dart';
import '../map/index.dart';
import 'card_layout.dart';
import 'puzzle_action.dart';
import 'puzzle_action_bar.dart';
import 'status_badge.dart';

class PuzzleCard extends StatelessWidget {
  const PuzzleCard({
    super.key,
    required this.puzzle,
    required this.index,
    required this.onActionSelected,
    this.selected = false,
    this.onSelectedChanged,
    this.grouped = false,
    this.groupTargetsAvailable = false,
  });

  final Puzzle puzzle;

  final int index;

  final ValueChanged<PuzzleAction> onActionSelected;

  final bool selected;

  final ValueChanged<bool>? onSelectedChanged;

  final bool grouped;

  final bool groupTargetsAvailable;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final summary = ListTile(
      leading: SizedBox.square(
        dimension: tileLeadingSizePixels,
        child: IgnorePointer(
          child: ExcludeSemantics(child: MapView(puzzle: puzzle)),
        ),
      ),
      title: Text(puzzle.name, style: puzzleCardTitleTextStyle),
      subtitle: switch (puzzle.status) {
        PuzzleStatus.valid => switch (puzzle.difficulty) {
          null => null,
          final difficulty => StatusBadge(
            label: 'Schwierigkeit: $difficulty',
            backgroundColor: colorScheme.tertiaryContainer,
            foregroundColor: colorScheme.onTertiaryContainer,
          ),
        },
        PuzzleStatus.invalid => StatusBadge(
          label: 'ungültig',
          backgroundColor: colorScheme.errorContainer,
          foregroundColor: colorScheme.onErrorContainer,
        ),
        PuzzleStatus.unchecked => StatusBadge(
          label: 'ungeprüft',
          backgroundColor: colorScheme.surfaceContainerHighest,
          foregroundColor: colorScheme.onSurfaceVariant,
        ),
      },
    );
    final actionBar = PuzzleActionBar(
      valid: puzzle.status == PuzzleStatus.valid,
      grouped: grouped,
      groupTargetsAvailable: groupTargetsAvailable,
      onSelected: onActionSelected,
    );
    return Card(
      child: Padding(
        padding: cardPadding,
        child: Row(
          children: [
            ReorderableDragStartListener(
              index: index,
              child: const Tooltip(
                message: 'Verschieben',
                child: Icon(Icons.drag_handle),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >=
                      wideCardLayoutMinimumWidthPixels) {
                    return Row(
                      children: [
                        Expanded(child: summary),
                        actionBar,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: .end,
                    children: [
                      summary,
                      Padding(padding: cardActionBarPadding, child: actionBar),
                    ],
                  );
                },
              ),
            ),
            Checkbox(
              value: selected,
              onChanged: onSelectedChanged == null
                  ? null
                  : (value) => onSelectedChanged?.call(value ?? false),
            ),
          ],
        ),
      ),
    );
  }
}
