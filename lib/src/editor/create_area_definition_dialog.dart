import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import 'new_area_definition_settings.dart';

const _swatchSizePixels = 48.0;
const _pickerHeightPixels = 200.0;
const _selectedBorderWidthPixels = 3.0;
const _fieldSpacingPixels = 16.0;
const _swatchSpacingPixels = 8.0;

/// Asks for the name, texture and gender of a new area definition; pops with
/// [NewAreaDefinitionSettings] or `null` when cancelled.
class CreateAreaDefinitionDialog extends StatefulWidget {
  /// Creates the dialog.
  const CreateAreaDefinitionDialog({super.key});

  @override
  State<CreateAreaDefinitionDialog> createState() =>
      _CreateAreaDefinitionDialogState();
}

class _CreateAreaDefinitionDialogState
    extends State<CreateAreaDefinitionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  AreaTexture _texture = AreaTexture.values.first;
  GrammaticalGender _gender = GrammaticalGender.feminine;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      NewAreaDefinitionSettings(
        name: _nameController.text.trim(),
        texture: _texture,
        gender: _gender,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Neuer Bereich'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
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
          DropdownButtonFormField<GrammaticalGender>(
            initialValue: _gender,
            decoration: const InputDecoration(labelText: 'Artikel'),
            items: [
              for (final gender in GrammaticalGender.values)
                DropdownMenuItem(
                  value: gender,
                  child: Text(gender.definiteArticle),
                ),
            ],
            onChanged: (gender) => setState(() => _gender = gender ?? _gender),
          ),
          const Text('Textur'),
          SizedBox(
            width: double.maxFinite,
            height: _pickerHeightPixels,
            child: GridView.extent(
              maxCrossAxisExtent: _swatchSizePixels,
              mainAxisSpacing: _swatchSpacingPixels,
              crossAxisSpacing: _swatchSpacingPixels,
              children: [
                for (final texture in AreaTexture.values)
                  _buildTextureOption(context, texture),
              ],
            ),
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

  Widget _buildTextureOption(BuildContext context, AreaTexture texture) {
    final isSelected = texture == _texture;
    return InkWell(
      key: ValueKey(texture),
      onTap: () => setState(() => _texture = texture),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            width: _selectedBorderWidthPixels,
          ),
        ),
        child: AreaTextureSwatch(
          texture: texture,
          sizePixels: _swatchSizePixels,
        ),
      ),
    );
  }
}
