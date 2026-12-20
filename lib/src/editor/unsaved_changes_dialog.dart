import 'package:material_ui/material_ui.dart';

enum UnsavedChangesAction { save, discard }

class UnsavedChangesDialog extends StatelessWidget {
  const UnsavedChangesDialog({super.key});

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Ungespeicherte Änderungen'),
    content: const Text(
      'Möchtest du deine Änderungen vor dem Verlassen speichern?',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Abbrechen'),
      ),
      TextButton(
        onPressed: () =>
            Navigator.of(context).pop(UnsavedChangesAction.discard),
        child: const Text('Verwerfen'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(UnsavedChangesAction.save),
        child: const Text('Speichern'),
      ),
    ],
  );
}
