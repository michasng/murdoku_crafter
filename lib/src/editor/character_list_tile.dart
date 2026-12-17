import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_text.dart';
import '../internal/tile_leading.dart';
import '../map/index.dart';
import 'solution_preview_colors.dart';

const _diagnosticIconSizePixels = 18.0;
const _trailingSpacingPixels = 4.0;
const _pillMinWidthPixels = 28.0;
const _pillHeightPixels = 24.0;
const _pillRadiusPixels = 12.0;
const _pillHorizontalPaddingPixels = 8.0;
const _pillContentSpacingPixels = 4.0;
const _murdererIconSizePixels = 14.0;
const _positiveContainerOpacity = 0.16;

class CharacterListTile extends StatelessWidget {
  const CharacterListTile({
    super.key,
    required this.character,
    required this.characters,
    required this.previewVisible,
    required this.onPreviewToggled,
    required this.onEdited,
    required this.onClueTapped,
    this.candidateCount,
    this.murderer = false,
    this.conflicting = false,
    this.redundant = false,
  });

  final Character character;

  final List<Character> characters;

  final bool previewVisible;

  final VoidCallback onPreviewToggled;

  final VoidCallback onEdited;

  final VoidCallback onClueTapped;

  final int? candidateCount;

  final bool murderer;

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
          color: SolutionPreviewColors.redundant,
        ),
      );
    }
    return null;
  }

  Widget _buildTrailing(BuildContext context) {
    final indicator = _buildDiagnosticIndicator(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _trailingSpacingPixels,
      children: [
        ?indicator,
        if (candidateCount case final count?)
          _CandidateCountPill(count: count, murderer: murderer),
        IconButton(
          tooltip: 'Person bearbeiten',
          icon: const Icon(Icons.edit_outlined),
          onPressed: onEdited,
        ),
      ],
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
    title: Text(
      formatCharacterName(character),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    subtitle: _buildClue(),
    selected: previewVisible,
    onTap: onPreviewToggled,
    trailing: _buildTrailing(context),
  );
}

class _CandidateCountPill extends StatelessWidget {
  const _CandidateCountPill({required this.count, required this.murderer});

  final int count;

  final bool murderer;

  (Color, Color) _colors(ColorScheme colorScheme) {
    if (count == 0) {
      return (colorScheme.errorContainer, colorScheme.error);
    }
    if (count == 1) {
      return (
        Color.alphaBlend(
          SolutionPreviewColors.positive.withValues(
            alpha: _positiveContainerOpacity,
          ),
          colorScheme.surface,
        ),
        SolutionPreviewColors.positive,
      );
    }
    return (colorScheme.surfaceContainerHighest, colorScheme.onSurfaceVariant);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (background, foreground) = _colors(theme.colorScheme);
    return Container(
      constraints: const BoxConstraints(
        minWidth: _pillMinWidthPixels,
        minHeight: _pillHeightPixels,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: _pillHorizontalPaddingPixels,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(_pillRadiusPixels),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: _pillContentSpacingPixels,
        children: [
          if (murderer)
            Tooltip(
              message: 'Mörder',
              child: Icon(
                Icons.gavel_rounded,
                size: _murdererIconSizePixels,
                color: foreground,
                semanticLabel: 'Mörder',
              ),
            ),
          Text(
            '$count',
            style: theme.textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
