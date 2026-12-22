import 'package:material_ui/material_ui.dart';

class GroupNameDialog extends StatefulWidget {
  const GroupNameDialog({super.key, this.initialName});

  final String? initialName;

  @override
  State<GroupNameDialog> createState() => _GroupNameDialogState();
}

class _GroupNameDialogState extends State<GroupNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.initialName);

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
  Widget build(BuildContext context) {
    final renaming = widget.initialName != null;
    return AlertDialog(
      title: Text(renaming ? 'Gruppe umbenennen' : 'Neue Gruppe'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nameController,
          // Avoid opening the on-screen keyboard on mobile devices without a physical keyboard.
          autofocus: false,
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
        FilledButton(
          onPressed: _submit,
          child: Text(renaming ? 'Speichern' : 'Erstellen'),
        ),
      ],
    );
  }
}
