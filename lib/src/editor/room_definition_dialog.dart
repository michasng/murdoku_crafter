import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import 'room_definition_settings.dart';

const _swatchSizePixels = 48.0;
const _optionWidthPixels = 96.0;
const _optionLabelMaxLines = 2;
const _optionHeightPixels = 80.0;
const _pickerHeightPixels = 200.0;
const _selectedBorderWidthPixels = 3.0;
const _fieldSpacingPixels = 16.0;
const _swatchSpacingPixels = 8.0;

/// Asks for the name, article and texture of a room definition, starting
/// from [initialDefinition] when editing one; pops with
/// [RoomDefinitionSettings] or `null` when cancelled.
class RoomDefinitionDialog extends StatefulWidget {
  /// Creates the dialog; it offers deleting only if [onDelete] is given.
  const RoomDefinitionDialog({
    super.key,
    this.initialDefinition,
    this.onDelete,
    this.deleteBlockReason,
  });

  /// The room definition being edited, or null when creating a new one.
  final RoomDefinition? initialDefinition;

  /// Called after the dialog closed to delete the room definition.
  final VoidCallback? onDelete;

  /// Why deleting is currently impossible, or null if it is possible.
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
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(_isEditing ? 'Raum bearbeiten' : 'Neuer Raum'),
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
              maxCrossAxisExtent: _optionWidthPixels,
              mainAxisExtent: _optionHeightPixels,
              mainAxisSpacing: _swatchSpacingPixels,
              crossAxisSpacing: _swatchSpacingPixels,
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
                width: _selectedBorderWidthPixels,
              ),
            ),
            child: RoomTextureSwatch(
              texture: texture,
              sizePixels: _swatchSizePixels,
            ),
          ),
          Text(
            texture.displayName,
            maxLines: _optionLabelMaxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
