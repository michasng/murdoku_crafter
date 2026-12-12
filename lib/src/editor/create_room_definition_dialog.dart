import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import 'new_room_definition_settings.dart';

const _swatchSizePixels = 48.0;
const _pickerHeightPixels = 200.0;
const _selectedBorderWidthPixels = 3.0;
const _fieldSpacingPixels = 16.0;
const _swatchSpacingPixels = 8.0;

/// Asks for the name, texture and gender of a new room definition; pops with
/// [NewRoomDefinitionSettings] or `null` when cancelled.
class CreateRoomDefinitionDialog extends StatefulWidget {
  /// Creates the dialog.
  const CreateRoomDefinitionDialog({super.key});

  @override
  State<CreateRoomDefinitionDialog> createState() =>
      _CreateRoomDefinitionDialogState();
}

class _CreateRoomDefinitionDialogState
    extends State<CreateRoomDefinitionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  RoomTexture _texture = RoomTexture.values.first;
  GrammaticalGender _gender = GrammaticalGender.feminine;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      NewRoomDefinitionSettings(
        name: _nameController.text.trim(),
        texture: _texture,
        gender: _gender,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Neuer Raum'),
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
                for (final texture in RoomTexture.values)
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

  Widget _buildTextureOption(BuildContext context, RoomTexture texture) {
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
        child: RoomTextureSwatch(
          texture: texture,
          sizePixels: _swatchSizePixels,
        ),
      ),
    );
  }
}
