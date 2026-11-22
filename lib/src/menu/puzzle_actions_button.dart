import 'package:material_ui/material_ui.dart';

import 'puzzle_action.dart';

/// Opens a popup listing the [PuzzleAction]s for one puzzle.
class PuzzleActionsButton extends StatelessWidget {
  /// Creates the button that reports the chosen action to [onSelected].
  const PuzzleActionsButton({super.key, required this.onSelected});

  /// Called with the action the user chooses.
  final ValueChanged<PuzzleAction> onSelected;

  @override
  Widget build(BuildContext context) => PopupMenuButton<PuzzleAction>(
    tooltip: 'Aktionen',
    onSelected: onSelected,
    itemBuilder: (context) => const [
      PopupMenuItem(
        value: PuzzleAction.edit,
        child: ListTile(leading: Icon(Icons.edit), title: Text('Bearbeiten')),
      ),
      PopupMenuItem(
        value: PuzzleAction.download,
        child: ListTile(
          leading: Icon(Icons.download),
          title: Text('Herunterladen'),
        ),
      ),
      PopupMenuItem(
        value: PuzzleAction.delete,
        child: ListTile(leading: Icon(Icons.delete), title: Text('Löschen')),
      ),
    ],
  );
}
