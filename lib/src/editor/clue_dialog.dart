import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_dialog_frame.dart';
import '../internal/clue_text.dart';
import '../internal/condition_form.dart';
import '../internal/condition_strategy/condition_strategies.dart';
import 'condition_strategy/index.dart';
import 'edited_clue.dart';

const _screenMarginPixels = 24.0;
const _maxWidthPixels = 720.0;
const _maxHeightPixels = 900.0;

class ClueDialog extends StatefulWidget {
  const ClueDialog({
    super.key,
    required this.character,
    required this.characters,
    required this.columnCount,
    required this.rowCount,
    this.roomDefinitions = const [],
    this.strategies = conditionStrategies,
  });

  final Character character;

  final List<Character> characters;

  final int columnCount;

  final int rowCount;

  final List<RoomDefinition> roomDefinitions;

  final List<ConditionStrategy> strategies;

  @override
  State<ClueDialog> createState() => _ClueDialogState();
}

class _ClueDialogState extends State<ClueDialog> {
  late List<Condition> _conditions = [...widget.character.clue.conditions];
  bool _isEditingCondition = false;
  int? _editingIndex;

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
                  strategies: widget.strategies,
                  initial: editingIndex == null
                      ? null
                      : _conditions[editingIndex],
                  character: widget.character,
                  characters: widget.characters,
                  columnCount: widget.columnCount,
                  rowCount: widget.rowCount,
                  roomDefinitions: widget.roomDefinitions,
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
                owner: widget.character,
                characters: widget.characters,
              ),
              onTap: () => _edit(index),
              trailing: IconButton(
                tooltip: 'Bedingung entfernen',
                color: Theme.of(context).colorScheme.error,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _remove(index),
              ),
            ),
          if (widget.strategies.isNotEmpty)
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
