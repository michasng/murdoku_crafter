import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';

class EditPersonDialog extends StatefulWidget {
  const EditPersonDialog({
    super.key,
    required this.person,
    required this.rerolled,
    this.onDelete,
    this.deleteBlockReason,
  });

  final Person person;

  final Person Function(Person person) rerolled;

  // Invoked after the dialog closed, never while it is still open.
  final VoidCallback? onDelete;

  final String? deleteBlockReason;

  @override
  State<EditPersonDialog> createState() => _EditPersonDialogState();
}

class _EditPersonDialogState extends State<EditPersonDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.person.name);
  late Gender _gender = widget.person.gender;
  late Skin _skin = widget.person.skin;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Person get _edited => widget.person.copyWith(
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
    if (trimmed.startsWith(widget.person.initial)) return null;
    return 'Der Name muss mit "${widget.person.initial}" beginnen';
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
  Widget build(BuildContext context) {
    const optionSpacingPixels = 8.0;
    return AlertDialog(
      scrollable: true,
      title: Text('Person "${widget.person.initial}" bearbeiten'),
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
              height: 240,
              child: GridView.extent(
                maxCrossAxisExtent: 96,
                mainAxisExtent: 112,
                mainAxisSpacing: optionSpacingPixels,
                crossAxisSpacing: optionSpacingPixels,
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
  }

  Widget _buildSkinOption(Skin skin) => InkWell(
    key: ValueKey(skin),
    onTap: () => setState(() => _skin = skin),
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: skin == _skin
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          width: 3,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Center(child: SkinFullPicture(skin: skin, heightPixels: 64)),
          ),
          Text(
            skin.displayName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    ),
  );
}
