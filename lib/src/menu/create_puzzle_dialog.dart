import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'new_puzzle_settings.dart';

const _fieldSpacingPixels = 16.0;

/// Asks for the name and canvas size of a new puzzle; pops with
/// [NewPuzzleSettings] or `null` when cancelled.
class CreatePuzzleDialog extends StatefulWidget {
  /// Creates the dialog.
  const CreatePuzzleDialog({super.key});

  @override
  State<CreatePuzzleDialog> createState() => _CreatePuzzleDialogState();
}

class _CreatePuzzleDialogState extends State<CreatePuzzleDialog> {
  static const _defaultCanvasSize = 6;
  static final _canvasSizes = [
    for (
      var size = PuzzleFactory.minimumCanvasSize;
      size <= PuzzleFactory.maximumCanvasSize;
      size++
    )
      size,
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int _columnCount = _defaultCanvasSize;
  int _rowCount = _defaultCanvasSize;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      NewPuzzleSettings(
        name: _nameController.text.trim(),
        columnCount: _columnCount,
        rowCount: _rowCount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Neues Rätsel'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: .min,
        spacing: _fieldSpacingPixels,
        children: [
          TextFormField(
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (name) => (name ?? '').trim().isEmpty
                ? 'Bitte einen Namen eingeben'
                : null,
            onFieldSubmitted: (_) => _submit(),
          ),
          _buildSizeField(
            label: 'Spalten',
            value: _columnCount,
            onChanged: (size) => setState(() => _columnCount = size),
          ),
          _buildSizeField(
            label: 'Zeilen',
            value: _rowCount,
            onChanged: (size) => setState(() => _rowCount = size),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Abbrechen'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Erstellen')),
    ],
  );

  Widget _buildSizeField({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) => DropdownButtonFormField<int>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final size in _canvasSizes)
        DropdownMenuItem(value: size, child: Text('$size')),
    ],
    onChanged: (size) {
      if (size != null) onChanged(size);
    },
  );
}
