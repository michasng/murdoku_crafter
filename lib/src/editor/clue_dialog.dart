import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_kind.dart';
import '../internal/clue_text.dart';
import '../internal/condition_dialog.dart';
import 'edited_clue.dart';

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

  List<ClueKind> get _unusedKinds => [
    for (final kind in ClueKind.values)
      if (!_conditions.any((condition) => ClueKind.of(condition) == kind)) kind,
  ];

  Future<Condition?> _askCondition({
    required List<ClueKind> kinds,
    Condition? initial,
  }) => showDialog<Condition>(
    context: context,
    builder: (context) => ConditionDialog(
      kinds: kinds,
      initial: initial,
      character: widget.character,
      characters: widget.characters,
      columnCount: widget.columnCount,
      rowCount: widget.rowCount,
      areaDefinitions: widget.areaDefinitions,
    ),
  );

  Future<void> _add() async {
    final condition = await _askCondition(kinds: _unusedKinds);
    if (condition == null) return;
    setState(() => _conditions = [..._conditions, condition]);
  }

  Future<void> _edit(int index) async {
    final initial = _conditions[index];
    final ownKind = ClueKind.of(initial);
    final condition = await _askCondition(
      kinds: [
        for (final kind in ClueKind.values)
          if (kind == ownKind || _unusedKinds.contains(kind)) kind,
      ],
      initial: initial,
    );
    if (condition == null) return;
    setState(() => _conditions = [..._conditions]..[index] = condition);
  }

  void _remove(int index) =>
      setState(() => _conditions = [..._conditions]..removeAt(index));

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Hinweis für ${widget.character.name}'),
    content: SizedBox(
      width: double.maxFinite,
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
                color: Theme.of(context).colorScheme.error,
                icon: const Icon(Icons.delete_outline),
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
