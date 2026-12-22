import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

const _dialogWidthPixels = 400.0;

class ChooseGroupDialog extends StatelessWidget {
  const ChooseGroupDialog({
    super.key,
    required this.groups,
    this.title = 'Gruppe wählen',
  });

  final List<PuzzleGroup> groups;

  final String title;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(title),
    content: SizedBox(
      width: _dialogWidthPixels,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: .min,
          children: [
            for (final group in groups)
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(group.name),
                onTap: () => Navigator.of(context).pop(group.id),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Abbrechen'),
      ),
    ],
  );
}
