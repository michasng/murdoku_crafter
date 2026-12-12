import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';

const _skinHeightPixels = 64.0;
const _optionWidthPixels = 96.0;
const _optionHeightPixels = 112.0;
const _optionLabelMaxLines = 2;
const _pickerHeightPixels = 240.0;
const _selectedBorderWidthPixels = 3.0;
const _fieldSpacingPixels = 16.0;
const _optionSpacingPixels = 8.0;

/// Edits the name, gender and skin of [character]; pops with the edited
/// character when saved and with `null` when cancelled or deleted.
class EditCharacterDialog extends StatefulWidget {
  /// Creates the dialog; [rerolled] provides the randomized [Character] for
  /// the Randomize button, and [onDelete] deletes the character, unless
  /// [deleteBlockReason] forbids it. Without [onDelete] there is no delete
  /// button.
  const EditCharacterDialog({
    super.key,
    required this.character,
    required this.rerolled,
    this.onDelete,
    this.deleteBlockReason,
  });

  /// The character edited.
  final Character character;

  /// Provides a re-rolled version of the given character.
  final Character Function(Character character) rerolled;

  /// Called after the dialog closed to delete the character; null if it
  /// cannot be deleted at all.
  final VoidCallback? onDelete;

  /// Why deleting is blocked, shown as tooltip of the disabled button.
  final String? deleteBlockReason;

  @override
  State<EditCharacterDialog> createState() => _EditCharacterDialogState();
}

class _EditCharacterDialogState extends State<EditCharacterDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.character.name,
  );
  late Gender _gender = widget.character.gender;
  late Skin _skin = widget.character.skin;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Character get _edited => widget.character.copyWith(
    name: _nameController.text.trim(),
    gender: _gender,
    skin: _skin,
  );

  void _randomize() {
    final rerolled = widget.rerolled(_edited);
    setState(() {
      _nameController.text = rerolled.name;
      _gender = rerolled.gender;
      _skin = rerolled.skin;
    });
  }

  String? _validateName(String? name) {
    final trimmed = (name ?? '').trim();
    if (trimmed.isEmpty) return 'Bitte einen Namen eingeben';
    if (trimmed.startsWith(widget.character.initial)) return null;
    return 'Der Name muss mit "${widget.character.initial}" beginnen';
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_edited);
  }

  void _delete() {
    Navigator.of(context).pop();
    widget.onDelete?.call();
  }

  List<Skin> get _skins {
    final skins = SkinCatalogScope.skinsOf(context);
    return skins.contains(_skin) ? skins : [...skins, _skin];
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text('Person "${widget.character.initial}" bearbeiten'),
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
            validator: _validateName,
            onFieldSubmitted: (_) => _save(),
          ),
          SegmentedButton<Gender>(
            segments: [
              for (final gender in Gender.values)
                ButtonSegment(value: gender, label: Text(gender.germanNoun)),
            ],
            selected: {_gender},
            onSelectionChanged: (genders) =>
                setState(() => _gender = genders.first),
          ),
          const Text('Skin'),
          SizedBox(
            width: double.maxFinite,
            height: _pickerHeightPixels,
            child: GridView.extent(
              maxCrossAxisExtent: _optionWidthPixels,
              mainAxisExtent: _optionHeightPixels,
              mainAxisSpacing: _optionSpacingPixels,
              crossAxisSpacing: _optionSpacingPixels,
              children: [for (final skin in _skins) _buildSkinOption(skin)],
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
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: widget.deleteBlockReason == null ? _delete : null,
            child: const Text('Löschen'),
          ),
        ),
      TextButton(onPressed: _randomize, child: const Text('Würfeln')),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Abbrechen'),
      ),
      FilledButton(onPressed: _save, child: const Text('Speichern')),
    ],
  );

  Widget _buildSkinOption(Skin skin) => InkWell(
    key: ValueKey(skin),
    onTap: () => setState(() => _skin = skin),
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: skin == _skin
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          width: _selectedBorderWidthPixels,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SkinFullPicture(
                skin: skin,
                heightPixels: _skinHeightPixels,
              ),
            ),
          ),
          Text(
            skin.displayName,
            maxLines: _optionLabelMaxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    ),
  );
}
