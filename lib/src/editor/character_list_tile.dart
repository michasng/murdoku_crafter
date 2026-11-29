import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_text.dart';
import 'editor_tool_visual.dart';

/// A character of the cast with avatar, name and clue; offers re-rolling the
/// person and, for suspects, editing the clue.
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
    required this.onRerolled,
    required this.onClueTapped,
    this.onRemoved,
    this.removalBlockReason,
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

  /// Called when another person is requested in the character's place.
  final VoidCallback onRerolled;

  /// Called when a suspect's clue is tapped.
  final VoidCallback onClueTapped;

  /// Called when the remove button is pressed; null if the character cannot
  /// be removed at all.
  final VoidCallback? onRemoved;

  /// Why removal is blocked, shown as tooltip of the disabled remove button.
  final String? removalBlockReason;

  Widget _buildTrailing(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'Neu würfeln',
        icon: const Icon(Icons.casino_outlined),
        onPressed: onRerolled,
      ),
      if (onRemoved != null)
        IconButton(
          tooltip: removalBlockReason ?? 'Person entfernen',
          color: Theme.of(context).colorScheme.error,
          icon: const Icon(Icons.person_remove_outlined),
          onPressed: removalBlockReason == null ? onRemoved : null,
        ),
    ],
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
    trailing: _buildTrailing(context),
  );
}
