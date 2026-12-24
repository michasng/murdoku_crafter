import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import 'room_definition_settings.dart';

class RoomDefinitionDialog extends StatefulWidget {
  const RoomDefinitionDialog({
    super.key,
    this.initialDefinition,
    this.onDelete,
    this.deleteBlockReason,
  });

  final RoomDefinition? initialDefinition;

  final VoidCallback? onDelete;

  final String? deleteBlockReason;

  @override
  State<RoomDefinitionDialog> createState() => _RoomDefinitionDialogState();
}

class _RoomDefinitionDialogState extends State<RoomDefinitionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.initialDefinition?.name,
  );
  late RoomTexture? _selectedTexture = widget.initialDefinition?.texture;
  late GrammaticalGender _gender =
      widget.initialDefinition?.gender ?? GrammaticalGender.feminine;

  bool get _isEditing => widget.initialDefinition != null;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  List<RoomTexture> get _textures =>
      RoomTextureCatalogScope.texturesOf(context);

  RoomTexture get _currentTexture {
    final selected = _selectedTexture;
    if (selected == null) {
      return _textures.firstOrNull ?? RoomTexture.defaultTexture;
    }
    return _textures.contains(selected) ? selected : RoomTexture.defaultTexture;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      RoomDefinitionSettings(
        name: _nameController.text.trim(),
        texture: _currentTexture,
        gender: _gender,
      ),
    );
  }

  void _delete() {
    Navigator.of(context).pop();
    widget.onDelete?.call();
  }

  @override
  Widget build(BuildContext context) {
    const swatchSpacingPixels = 8.0;
    return AlertDialog(
      scrollable: true,
      title: Text(_isEditing ? 'Raum bearbeiten' : 'Neuer Raum'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          spacing: 16,
          children: [
            TextFormField(
              controller: _nameController,
              // Avoid opening the on-screen keyboard on mobile devices without a physical keyboard.
              autofocus: false,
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
              onChanged: (gender) =>
                  setState(() => _gender = gender ?? _gender),
            ),
            const Text('Textur'),
            SizedBox(
              width: double.maxFinite,
              height: 200,
              child: GridView.extent(
                maxCrossAxisExtent: 96,
                mainAxisExtent: 80,
                mainAxisSpacing: swatchSpacingPixels,
                crossAxisSpacing: swatchSpacingPixels,
                children: [
                  for (final texture in _textures)
                    _buildTextureOption(context, texture),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.onDelete != null)
          Tooltip(
            message: widget.deleteBlockReason ?? '',
            child: TextButton(
              onPressed: widget.deleteBlockReason == null ? _delete : null,
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Löschen'),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Speichern' : 'Erstellen'),
        ),
      ],
    );
  }

  Widget _buildTextureOption(BuildContext context, RoomTexture texture) {
    final isSelected = texture == _currentTexture;
    return InkWell(
      key: ValueKey(texture),
      onTap: () => setState(() => _selectedTexture = texture),
      child: Column(
        children: [
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                width: 3,
              ),
            ),
            child: RoomTextureSwatch(texture: texture, sizePixels: 48),
          ),
          Text(
            texture.displayName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
