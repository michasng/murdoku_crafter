import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_dialog_frame.dart';
import '../internal/clue_text.dart';
import '../internal/condition_form.dart';
import '../internal/condition_strategy/condition_strategies.dart';
import 'condition_strategy/index.dart';
import 'edited_clue.dart';
import 'solution_preview_colors.dart';

const _screenMarginPixels = 24.0;
const _maxWidthPixels = 720.0;
const _maxHeightPixels = 900.0;
const _conditionRowSpacingPixels = 2.0;
const _conditionRowCornerRadiusPixels = 12.0;
const _highlightedRowPaddingPixels = 12.0;
const _diagnosticTagHorizontalPaddingPixels = 8.0;
const _diagnosticTagVerticalPaddingPixels = 2.0;
const _diagnosticTagCornerRadiusPixels = 999.0;
const _diagnosticTagSpacingPixels = 4.0;
const _redundantTintOpacity = 0.14;
const _diagnosticTagBackgroundOpacity = 0.12;

enum _ConditionDiagnostic { conflict, redundant }

final class _ConditionEntry {
  const _ConditionEntry(this.condition, [this.diagnostic]);

  final Condition condition;

  final _ConditionDiagnostic? diagnostic;
}

class ClueDialog extends StatefulWidget {
  const ClueDialog({
    super.key,
    required this.character,
    required this.characters,
    required this.columnCount,
    required this.rowCount,
    this.rooms = const [],
    this.strategies = conditionStrategies,
    this.conflictingConditionIndices = const {},
    this.redundantConditionIndices = const {},
  });

  final Character character;

  final List<Character> characters;

  final int columnCount;

  final int rowCount;

  final List<Room> rooms;

  final List<ConditionStrategy> strategies;

  final Set<int> conflictingConditionIndices;

  final Set<int> redundantConditionIndices;

  @override
  State<ClueDialog> createState() => _ClueDialogState();
}

class _ClueDialogState extends State<ClueDialog> {
  late List<_ConditionEntry> _entries = [
    for (final (index, condition) in widget.character.clue.conditions.indexed)
      _ConditionEntry(condition, _initialDiagnosticFor(index)),
  ];
  bool _isEditingCondition = false;
  int? _editingIndex;

  _ConditionDiagnostic? _initialDiagnosticFor(int index) {
    if (widget.conflictingConditionIndices.contains(index)) {
      return _ConditionDiagnostic.conflict;
    }
    if (widget.redundantConditionIndices.contains(index)) {
      return _ConditionDiagnostic.redundant;
    }
    return null;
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
    final entry = _ConditionEntry(condition);
    setState(() {
      _entries = index == null
          ? [..._entries, entry]
          : ([..._entries]..[index] = entry);
      _isEditingCondition = false;
    });
  }

  void _remove(int index) =>
      setState(() => _entries = [..._entries]..removeAt(index));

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
                      : _entries[editingIndex].condition,
                  character: widget.character,
                  characters: widget.characters,
                  columnCount: widget.columnCount,
                  rowCount: widget.rowCount,
                  rooms: widget.rooms,
                  onApply: _applyCondition,
                  onCancel: _leaveForm,
                )
              : _buildClue(context),
        ),
      ),
    );
  }

  Widget _buildDiagnosticTag(
    BuildContext context,
    _ConditionDiagnostic diagnostic,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final (label, accentColor) = switch (diagnostic) {
      _ConditionDiagnostic.conflict => ('Widerspruch', colorScheme.error),
      _ConditionDiagnostic.redundant => (
        'Redundant',
        SolutionPreviewColors.redundant,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: _diagnosticTagBackgroundOpacity),
        borderRadius: BorderRadius.circular(_diagnosticTagCornerRadiusPixels),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _diagnosticTagHorizontalPaddingPixels,
          vertical: _diagnosticTagVerticalPaddingPixels,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: accentColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildConditionRow(
    BuildContext context,
    int index,
    _ConditionEntry entry,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final diagnostic = entry.diagnostic;
    final tileColor = switch (diagnostic) {
      null => null,
      _ConditionDiagnostic.conflict => colorScheme.errorContainer,
      _ConditionDiagnostic.redundant => Color.alphaBlend(
        SolutionPreviewColors.redundant.withValues(
          alpha: _redundantTintOpacity,
        ),
        colorScheme.surface,
      ),
    };
    final deleteButton = IconButton(
      tooltip: 'Bedingung entfernen',
      color: colorScheme.error,
      icon: const Icon(Icons.delete_outline),
      onPressed: () => _remove(index),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _conditionRowSpacingPixels),
      child: ListTile(
        tileColor: tileColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_conditionRowCornerRadiusPixels),
        ),
        contentPadding: diagnostic == null
            ? EdgeInsets.zero
            : const EdgeInsets.only(left: _highlightedRowPaddingPixels),
        title: ClueText(
          clue: Clue([entry.condition]),
          owner: widget.character,
          characters: widget.characters,
        ),
        onTap: () => _edit(index),
        trailing: diagnostic == null
            ? deleteButton
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: _diagnosticTagSpacingPixels,
                children: [
                  _buildDiagnosticTag(context, diagnostic),
                  deleteButton,
                ],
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
          for (final (index, entry) in _entries.indexed)
            _buildConditionRow(context, index, entry),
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
        onPressed: () => Navigator.of(context).pop(
          EditedClue(Clue([for (final entry in _entries) entry.condition])),
        ),
        child: const Text('Übernehmen'),
      ),
    ],
  );
}
