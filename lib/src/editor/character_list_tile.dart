import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_text.dart';
import '../internal/tile_leading.dart';
import '../map/index.dart';

const _diagnosticIconSizePixels = 18.0;
const _trailingSpacingPixels = 4.0;
const _redundantAccentColor = Color(0xFFB45309);

class CharacterListTile extends StatelessWidget {
  const CharacterListTile({
    super.key,
    required this.character,
    required this.characters,
    required this.previewVisible,
    required this.onPreviewToggled,
    required this.onEdited,
    required this.onClueTapped,
    this.conflicting = false,
    this.redundant = false,
  });

  final Character character;

  final List<Character> characters;

  final bool previewVisible;

  final VoidCallback onPreviewToggled;

  final VoidCallback onEdited;

  final VoidCallback onClueTapped;

  final bool conflicting;

  final bool redundant;

  Widget? _buildDiagnosticIndicator(BuildContext context) {
    if (conflicting) {
      return Tooltip(
        message: 'Widerspruch',
        child: Icon(
          Icons.error_outline,
          size: _diagnosticIconSizePixels,
          color: Theme.of(context).colorScheme.error,
        ),
      );
    }
    if (redundant) {
      return const Tooltip(
        message: 'Redundant',
        child: Icon(
          Icons.info_outline,
          size: _diagnosticIconSizePixels,
          color: _redundantAccentColor,
        ),
      );
    }
    return null;
  }

  Widget _buildTrailing(BuildContext context) {
    final indicator = _buildDiagnosticIndicator(context);
    final editButton = IconButton(
      tooltip: 'Person bearbeiten',
      icon: const Icon(Icons.edit_outlined),
      onPressed: onEdited,
    );
    if (indicator == null) return editButton;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _trailingSpacingPixels,
      children: [indicator, editButton],
    );
  }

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
    leading: SkinPicture(
      skin: character.skin,
      sizePixels: tileLeadingSizePixels,
    ),
    title: Text(formatCharacterName(character)),
    subtitle: _buildClue(),
    selected: previewVisible,
    onTap: onPreviewToggled,
    trailing: _buildTrailing(context),
  );
}
