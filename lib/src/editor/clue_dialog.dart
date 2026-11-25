import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_dialog_frame.dart';
import '../internal/clue_kind.dart';
import '../internal/clue_text.dart';
import '../internal/condition_form.dart';
import 'edited_clue.dart';

const _screenMarginPixels = 24.0;
const _maxWidthPixels = 720.0;
const _maxHeightPixels = 900.0;

/// Lists, adds, changes and removes the conditions of the clue of
/// [character]; pops with an [EditedClue] or `null` when cancelled.
class ClueDialog extends StatefulWidget {
  /// Creates the dialog for [character], offering the other [characters] as
  /// references and line numbers up to [columnCount] and [rowCount] and the
  /// [areaDefinitions] to choose areas from.
  const ClueDialog({
    super.key,
    required this.character,
    required this.characters,
    required this.columnCount,
    required this.rowCount,
    this.areaDefinitions = const [],
  });

  /// The character whose clue is edited.
  final Character character;

  /// The whole cast, including the victim.
  final List<Character> characters;

  /// The number of columns of the map.
  final int columnCount;

  /// The number of rows of the map.
  final int rowCount;

  /// The area definitions of the map.
  final List<AreaDefinition> areaDefinitions;

  @override
  State<ClueDialog> createState() => _ClueDialogState();
}

class _ClueDialogState extends State<ClueDialog> {
  late List<Condition> _conditions = [...widget.character.clue.conditions];
  bool _isEditingCondition = false;
  int? _editingIndex;

  List<ClueKind> get _unusedKinds => [
    for (final kind in ClueKind.values)
      if (!_conditions.any((condition) => ClueKind.of(condition) == kind)) kind,
  ];

  List<ClueKind> get _editableKinds {
    final index = _editingIndex;
    if (index == null) return _unusedKinds;
    final ownKind = ClueKind.of(_conditions[index]);
    return [
      for (final kind in ClueKind.values)
        if (kind == ownKind || _unusedKinds.contains(kind)) kind,
    ];
  }

  void _add() => setState(() {
    _isEditingCondition = true;
    _editingIndex = null;
  });

  void _edit(int index) => setState(() {
    _isEditingCondition = true;
    _editingIndex = index;
  });

  void _leaveForm() => setState(() => _isEditingCondition = false);

  void _applyCondition(Condition condition) {
    final index = _editingIndex;
    setState(() {
      _conditions = index == null
          ? [..._conditions, condition]
          : ([..._conditions]..[index] = condition);
      _isEditingCondition = false;
    });
  }

  void _remove(int index) =>
      setState(() => _conditions = [..._conditions]..removeAt(index));

  @override
  Widget build(BuildContext context) {
    final editingIndex = _editingIndex;
    return Dialog(
      insetPadding: const EdgeInsets.all(_screenMarginPixels),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: _maxWidthPixels,
          maxHeight: _maxHeightPixels,
        ),
        child: SizedBox.expand(
          child: _isEditingCondition
              ? ConditionForm(
                  key: ValueKey(editingIndex),
                  kinds: _editableKinds,
                  initial: editingIndex == null
                      ? null
                      : _conditions[editingIndex],
                  character: widget.character,
                  characters: widget.characters,
                  columnCount: widget.columnCount,
                  rowCount: widget.rowCount,
                  areaDefinitions: widget.areaDefinitions,
                  onApply: _applyCondition,
                  onCancel: _leaveForm,
                )
              : _buildClue(context),
        ),
      ),
    );
  }

  Widget _buildClue(BuildContext context) => ClueDialogFrame(
    title: 'Hinweis für ${widget.character.name}',
    body: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, condition) in _conditions.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: ClueText(
                clue: Clue([condition]),
                characters: widget.characters,
              ),
              onTap: () => _edit(index),
              trailing: IconButton(
                tooltip: 'Bedingung entfernen',
                icon: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                onPressed: () => _remove(index),
              ),
            ),
          if (_unusedKinds.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add),
                label: const Text('Bedingung hinzufügen'),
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
      FilledButton(
        onPressed: () =>
            Navigator.of(context).pop(EditedClue(Clue(_conditions))),
        child: const Text('Übernehmen'),
      ),
    ],
  );
}
