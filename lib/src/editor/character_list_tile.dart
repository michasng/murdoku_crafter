import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';

const _avatarSizePixels = 40.0;

/// A character of the cast with avatar, name and clue; offers re-rolling the
/// name.
class CharacterListTile extends StatelessWidget {
  /// Creates the tile of [character], highlighted when [isSelected].
  const CharacterListTile({
    super.key,
    required this.character,
    required this.isSelected,
    required this.onSelected,
    required this.onNameRerolled,
  });

  /// The character shown.
  final Character character;

  /// Whether the character is the selected tool.
  final bool isSelected;

  /// Called when the tile is tapped.
  final VoidCallback onSelected;

  /// Called when another name is requested.
  final VoidCallback onNameRerolled;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: AvatarPicture(
      avatar: character.avatar,
      sizePixels: _avatarSizePixels,
    ),
    title: Text(character.name),
    subtitle: Text(character.isVictim ? 'Allein mit dem Mörder' : ''),
    selected: isSelected,
    onTap: onSelected,
    trailing: IconButton(
      tooltip: 'Neuer Name',
      icon: const Icon(Icons.casino_outlined),
      onPressed: onNameRerolled,
    ),
  );
}
