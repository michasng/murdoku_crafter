import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../theme/index.dart';

const _fieldSpacingPixels = 16.0;
const _descriptionMinimumLines = 3;
const _descriptionMaximumLines = 8;
const _dialogWidthPixels = 400.0;

class PuzzleSettingsDialog extends StatefulWidget {
  const PuzzleSettingsDialog({super.key, required this.settings});

  final PuzzleSettings settings;

  @override
  State<PuzzleSettingsDialog> createState() => _PuzzleSettingsDialogState();
}

class _PuzzleSettingsDialogState extends State<PuzzleSettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.settings.name,
  );
  late final _descriptionController = TextEditingController(
    text: widget.settings.description,
  );
  late AppColorScheme? _colorScheme = widget.settings.colorScheme;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      PuzzleSettings(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        colorScheme: _colorScheme,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Einstellungen'),
    content: SizedBox(
      width: _dialogWidthPixels,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: .min,
            spacing: _fieldSpacingPixels,
            children: [
              TextFormField(
                controller: _nameController,
                // Avoid opening the on-screen keyboard on mobile devices without a physical keyboard.
                autofocus: false,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (name) => (name ?? '').trim().isEmpty
                    ? 'Bitte einen Namen eingeben'
                    : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Beschreibung'),
                minLines: _descriptionMinimumLines,
                maxLines: _descriptionMaximumLines,
                keyboardType: TextInputType.multiline,
              ),
              DropdownButtonFormField<AppColorScheme?>(
                initialValue: _colorScheme,
                isExpanded: true,
                menuMaxHeight: ColorSchemeOption.menuMaxHeightPixels,
                decoration: const InputDecoration(labelText: 'Farbschema'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Keins')),
                  for (final colorScheme in AppColorScheme.values)
                    DropdownMenuItem(
                      value: colorScheme,
                      child: ColorSchemeOption(colorScheme: colorScheme),
                    ),
                ],
                onChanged: (colorScheme) =>
                    setState(() => _colorScheme = colorScheme),
              ),
            ],
          ),
        ),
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
