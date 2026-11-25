import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_text.dart';
import '../internal/tile_leading.dart';
import '../map/index.dart';

/// A character of the cast with avatar, name and clue; offers re-rolling the
/// name and, for suspects, editing the clue.
class CharacterListTile extends StatelessWidget {
  /// Creates the tile of [character], highlighted when [isSelected].
  const CharacterListTile({
    super.key,
    required this.character,
    required this.characters,
    required this.isSelected,
    required this.onSelected,
    required this.onNameRerolled,
    required this.onClueTapped,
  });

  /// The character shown.
  final Character character;

  /// The whole cast, naming characters referenced by the clue.
  final List<Character> characters;

  /// Whether the character is the selected tool.
  final bool isSelected;

  /// Called when the tile is tapped.
  final VoidCallback onSelected;

  /// Called when another name is requested.
  final VoidCallback onNameRerolled;

  /// Called when a suspect's clue is tapped.
  final VoidCallback onClueTapped;

  Widget _buildClue() {
    final clue = character.clue;
    if (character.isVictim) {
      return ClueText(clue: clue, characters: characters);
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
            : ClueText(clue: clue, characters: characters),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: AvatarPicture(
      avatar: character.avatar,
      sizePixels: tileLeadingSizePixels,
    ),
    title: Text(character.name),
    subtitle: _buildClue(),
    selected: isSelected,
    onTap: onSelected,
    trailing: IconButton(
      tooltip: 'Neuer Name',
      icon: const Icon(Icons.casino_outlined),
      onPressed: onNameRerolled,
    ),
  );
}
