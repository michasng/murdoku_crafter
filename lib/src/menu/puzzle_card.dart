import 'package:material_ui/material_ui.dart';

import '../connected_textures/index.dart';
import '../domain/index.dart';
import '../internal/tile_leading.dart';
import '../map/index.dart';
import 'puzzle_action.dart';
import 'puzzle_action_bar.dart';
import 'status_badge.dart';

const _wideLayoutMinimumWidthPixels = 560.0;
const _padding = EdgeInsets.all(8);
const _actionBarPadding = EdgeInsets.only(right: 8, bottom: 8);

/// Shows one puzzle with a preview of its map, its name, its status or
/// difficulty, and its actions: beside the name in wide cards, below otherwise.
class PuzzleCard extends StatelessWidget {
  /// Creates the card for [puzzle] that reports chosen actions to
  /// [onActionSelected], showing the print progress given by [isPrinting] and
  /// [isAnyPuzzlePrinting].
  const PuzzleCard({
    super.key,
    required this.puzzle,
    required this.onActionSelected,
    this.isPrinting = false,
    this.isAnyPuzzlePrinting = false,
  });

  /// The puzzle to show.
  final Puzzle puzzle;

  /// Called with the action the user chooses.
  final ValueChanged<PuzzleAction> onActionSelected;

  /// Whether this puzzle is being printed.
  final bool isPrinting;

  /// Whether any puzzle is being printed.
  final bool isAnyPuzzlePrinting;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final summary = ListTile(
      leading: SizedBox.square(
        dimension: tileLeadingSizePixels,
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: MapView(
              puzzle: puzzle,
              objectTexture: const ConnectedObjectTexture(),
            ),
          ),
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
    );
  }
}
