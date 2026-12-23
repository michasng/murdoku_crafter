import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'puzzle_destination.dart';

class ChooseDestinationDialog extends StatelessWidget {
  const ChooseDestinationDialog({
    super.key,
    required this.title,
    required this.groups,
    this.ungroupedIncluded = false,
  });

  final String title;

  final List<PuzzleGroup> groups;

  final bool ungroupedIncluded;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(title),
    content: SizedBox(
      width: 400,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: .min,
          children: [
            if (ungroupedIncluded)
              ListTile(
                leading: const Icon(Icons.folder_off_outlined),
                title: const Text('Ohne Gruppe'),
                onTap: () =>
                    Navigator.of(context).pop(const UngroupedDestination()),
              ),
            for (final group in groups)
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(group.name),
                onTap: () =>
                    Navigator.of(context).pop(GroupDestination(group.id)),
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
