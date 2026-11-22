import 'package:material_ui/material_ui.dart';

import 'puzzle_action.dart';

const _spacingPixels = 8.0;

/// Shows one button per [PuzzleAction] for one puzzle: playing as the
/// primary action, editing as the secondary one, downloading, printing and
/// deleting as icon buttons.
class PuzzleActionBar extends StatelessWidget {
  /// Creates the bar that reports the chosen action to [onSelected],
  /// enabling [PuzzleAction.play] and [PuzzleAction.print] only when [isValid].
  const PuzzleActionBar({
    super.key,
    required this.isValid,
    required this.onSelected,
  });

  /// Whether the puzzle is valid and so can be played and printed.
  final bool isValid;

  /// Called with the action the user chooses.
  final ValueChanged<PuzzleAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: _spacingPixels,
      crossAxisAlignment: .center,
      children: [
        FilledButton.icon(
          onPressed: isValid ? () => onSelected(.play) : null,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Spielen'),
        ),
        FilledButton.tonalIcon(
          onPressed: () => onSelected(.edit),
          icon: const Icon(Icons.edit_rounded),
          label: const Text('Bearbeiten'),
        ),
        IconButton(
          onPressed: () => onSelected(.download),
          tooltip: 'Herunterladen',
          icon: const Icon(Icons.download_rounded),
        ),
        IconButton(
          onPressed: isValid ? () => onSelected(.print) : null,
          tooltip: 'Drucken',
          icon: const Icon(Icons.print_rounded),
        ),
        IconButton(
          onPressed: () => onSelected(.delete),
          tooltip: 'Löschen',
          color: colorScheme.error,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      ],
    );
  }
}
