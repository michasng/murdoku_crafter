import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/tile_leading.dart';
import '../map/index.dart';
import 'puzzle_action.dart';
import 'puzzle_action_bar.dart';
import 'status_badge.dart';

const _wideLayoutMinimumWidthPixels = 840.0;
const _padding = EdgeInsets.all(8);
const _actionBarPadding = EdgeInsets.only(right: 8, bottom: 8);

class PuzzleCard extends StatelessWidget {
  const PuzzleCard({
    super.key,
    required this.puzzle,
    required this.index,
    required this.onActionSelected,
    this.selected = false,
    this.onSelectedChanged,
    this.isPrinting = false,
    this.isAnyPuzzlePrinting = false,
  });

  final Puzzle puzzle;

  final int index;

  final ValueChanged<PuzzleAction> onActionSelected;

  final bool selected;

  final ValueChanged<bool>? onSelectedChanged;

  final bool isPrinting;

  final bool isAnyPuzzlePrinting;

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
      title: Text(puzzle.name),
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
      isValid: puzzle.status == PuzzleStatus.valid,
      isPrinting: isPrinting,
      isAnyPuzzlePrinting: isAnyPuzzlePrinting,
      onSelected: onActionSelected,
    );
    return Card(
      child: Padding(
        padding: _padding,
        child: Row(
          children: [
            Checkbox(
              value: selected,
              onChanged: puzzle.status == PuzzleStatus.valid
                  ? (value) => onSelectedChanged?.call(value ?? false)
                  : null,
            ),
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
                  if (constraints.maxWidth >= _wideLayoutMinimumWidthPixels) {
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
                      Padding(padding: _actionBarPadding, child: actionBar),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
