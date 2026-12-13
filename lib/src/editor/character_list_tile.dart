import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_text.dart';
import 'editor_tool_visual.dart';

class CharacterListTile extends StatelessWidget {
  const CharacterListTile({
    super.key,
    required this.character,
    required this.characters,
    required this.visual,
    required this.isSelected,
    required this.onSelected,
    required this.onEdited,
    required this.onClueTapped,
  });

  final Character character;

  final List<Character> characters;

  final EditorToolVisual visual;

  final bool isSelected;

  final VoidCallback onSelected;

  final VoidCallback onEdited;

  final VoidCallback onClueTapped;

  Widget _buildTrailing() => IconButton(
    tooltip: 'Person bearbeiten',
    icon: const Icon(Icons.edit_outlined),
    onPressed: onEdited,
  );

  Widget _buildClue() {
    final clue = character.clue;
    if (character.isVictim) {
      return ClueText(clue: clue, owner: character, characters: characters);
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          alignment: AlignmentDirectional.centerStart,
        ),
        onPressed: onClueTapped,
        child: clue.conditions.isEmpty
            ? const Text('Hinweis hinzufügen')
            : ClueText(clue: clue, owner: character, characters: characters),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: visual.tileLeading,
    title: Text(visual.label),
    subtitle: _buildClue(),
    selected: isSelected,
    onTap: onSelected,
    trailing: _buildTrailing(),
  );
}
