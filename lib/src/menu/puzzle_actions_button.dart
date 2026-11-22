import 'package:material_ui/material_ui.dart';

import 'puzzle_action.dart';

/// Opens a popup listing the [PuzzleAction]s for one puzzle.
class PuzzleActionsButton extends StatelessWidget {
  /// Creates the button that reports the chosen action to [onSelected],
  /// offering [PuzzleAction.play] only when [isPlayable].
  const PuzzleActionsButton({
    super.key,
    required this.isPlayable,
    required this.onSelected,
  });

  /// Whether the puzzle can be played.
  final bool isPlayable;

  /// Called with the action the user chooses.
  final ValueChanged<PuzzleAction> onSelected;

  @override
  Widget build(BuildContext context) => PopupMenuButton<PuzzleAction>(
    tooltip: 'Aktionen',
    onSelected: onSelected,
    itemBuilder: (context) => [
      if (isPlayable)
        const PopupMenuItem(
          value: PuzzleAction.play,
          child: ListTile(
            leading: Icon(Icons.play_arrow),
            title: Text('Spielen'),
          ),
        ),
      const PopupMenuItem(
        value: PuzzleAction.edit,
        child: ListTile(leading: Icon(Icons.edit), title: Text('Bearbeiten')),
      ),
      const PopupMenuItem(
        value: PuzzleAction.download,
        child: ListTile(
          leading: Icon(Icons.download),
          title: Text('Herunterladen'),
        ),
      ),
      const PopupMenuItem(
        value: PuzzleAction.delete,
        child: ListTile(leading: Icon(Icons.delete), title: Text('Löschen')),
      ),
    ],
  );
}
