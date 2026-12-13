import 'package:material_ui/material_ui.dart';

class ConfirmDeleteDialog extends StatelessWidget {
  const ConfirmDeleteDialog({super.key, required this.puzzleName});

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
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
          foregroundColor: Theme.of(context).colorScheme.onError,
        ),
        onPressed: () => Navigator.of(context).pop(true),
        child: const Text('Löschen'),
      ),
    ],
  );
}
