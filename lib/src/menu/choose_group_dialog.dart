import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

class ChooseGroupDialog extends StatelessWidget {
  const ChooseGroupDialog({super.key, required this.groups});

  final List<PuzzleGroup> groups;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Gruppe wählen'),
    content: SizedBox(
      width: 400,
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
