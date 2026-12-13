import 'package:material_ui/material_ui.dart';

import 'puzzle_action.dart';

const _spacingPixels = 8.0;
const _spinnerSizePixels = 20.0;
const _spinnerStrokeWidthPixels = 2.0;

class PuzzleActionBar extends StatelessWidget {
  const PuzzleActionBar({
    super.key,
    required this.isValid,
    this.isPrinting = false,
    this.isAnyPuzzlePrinting = false,
    required this.onSelected,
  });

  final bool isValid;

  final bool isPrinting;

  final bool isAnyPuzzlePrinting;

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
          onPressed: () => onSelected(.settings),
          tooltip: 'Einstellungen',
          icon: const Icon(Icons.settings_rounded),
        ),
        IconButton(
          onPressed: () => onSelected(.download),
          tooltip: 'Herunterladen',
          icon: const Icon(Icons.download_rounded),
        ),
        IconButton(
          onPressed: isValid && !isAnyPuzzlePrinting
              ? () => onSelected(.print)
              : null,
          tooltip: 'Drucken',
          icon: isPrinting
              ? const SizedBox.square(
                  dimension: _spinnerSizePixels,
                  child: CircularProgressIndicator(
                    strokeWidth: _spinnerStrokeWidthPixels,
                  ),
                )
              : const Icon(Icons.print_rounded),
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
