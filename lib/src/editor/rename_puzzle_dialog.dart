import 'package:material_ui/material_ui.dart';

/// Asks for a new puzzle name; pops with the trimmed name or `null` when
/// cancelled.
class RenamePuzzleDialog extends StatefulWidget {
  /// Creates the dialog prefilled with [currentName].
  const RenamePuzzleDialog({super.key, required this.currentName});

  /// The name before renaming.
  final String currentName;

  @override
  State<RenamePuzzleDialog> createState() => _RenamePuzzleDialogState();
}

class _RenamePuzzleDialogState extends State<RenamePuzzleDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.currentName);

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_nameController.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Rätsel umbenennen'),
    content: Form(
      key: _formKey,
      child: TextFormField(
        controller: _nameController,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Name'),
        validator: (name) =>
            (name ?? '').trim().isEmpty ? 'Bitte einen Namen eingeben' : null,
        onFieldSubmitted: (_) => _submit(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Abbrechen'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Übernehmen')),
    ],
  );
}
