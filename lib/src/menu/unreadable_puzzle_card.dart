import 'package:material_ui/material_ui.dart';

import '../persistence/index.dart';
import 'card_layout.dart';

enum UnreadablePuzzleAction {
  // Offered only for upgradeable puzzles.
  upgrade,

  download,

  delete,
}

class UnreadablePuzzleCard extends StatelessWidget {
  const UnreadablePuzzleCard({
    super.key,
    required this.puzzle,
    required this.latestSchemaVersion,
    required this.onActionSelected,
  });

  final UnreadablePuzzle puzzle;

  final int latestSchemaVersion;

  final ValueChanged<UnreadablePuzzleAction> onActionSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final subtitleText = switch (puzzle) {
      UpgradeablePuzzle(:final schemaVersion) =>
        'Veraltet (Version $schemaVersion)',
      UnsupportedVersionPuzzle(:final schemaVersion) =>
        'Nicht unterstützte Version (Version $schemaVersion)',
      BrokenPuzzle(:final errorMessage) => 'Beschädigt: $errorMessage',
    };
    final summary = ListTile(
      title: Text(puzzle.name, style: puzzleCardTitleTextStyle),
      subtitle: Text(subtitleText),
    );
    final actionBar = Wrap(
      spacing: 8,
      crossAxisAlignment: .center,
      children: [
        if (puzzle is UpgradeablePuzzle)
          FilledButton(
            onPressed: () => onActionSelected(.upgrade),
            child: Text('Aktualisieren zu Version $latestSchemaVersion'),
          ),
        IconButton(
          onPressed: () => onActionSelected(.download),
          tooltip: 'Herunterladen',
          icon: const Icon(Icons.download_rounded),
        ),
        IconButton(
          onPressed: () => onActionSelected(.delete),
          tooltip: 'Löschen',
          color: colorScheme.error,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      ],
    );
    return Card(
      child: Padding(
        padding: cardPadding,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= wideCardLayoutMinimumWidthPixels) {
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
    );
  }
}
