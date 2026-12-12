import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_text.dart';
import 'editor_tool_visual.dart';

/// A character of the cast with skin, name and clue; offers editing the
/// person and, for suspects, the clue.
class CharacterListTile extends StatelessWidget {
  /// Creates the tile of [character] with its [visual], highlighted when
  /// [isSelected].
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

  /// The character shown.
  final Character character;

  /// The whole cast, naming characters referenced by the clue.
  final List<Character> characters;

  /// The character tool's image and label.
  final EditorToolVisual visual;

  /// Whether the character is the selected tool.
  final bool isSelected;

  /// Called when the tile is tapped.
  final VoidCallback onSelected;

  /// Called when the edit button is pressed.
  final VoidCallback onEdited;

  /// Called when a suspect's clue is tapped.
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
