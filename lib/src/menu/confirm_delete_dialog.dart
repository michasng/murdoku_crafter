import 'package:material_ui/material_ui.dart';

/// Asks whether the puzzle named [puzzleName] should be deleted; pops with
/// `true` when confirmed.
class ConfirmDeleteDialog extends StatelessWidget {
  /// Creates the dialog.
  const ConfirmDeleteDialog({super.key, required this.puzzleName});

  /// The name of the puzzle to delete.
  final String puzzleName;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Rätsel löschen?'),
    content: Text('„$puzzleName“ wird endgültig gelöscht.'),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: const Text('Abbrechen'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(true),
        child: const Text('Löschen'),
      ),
    ],
  );
}
