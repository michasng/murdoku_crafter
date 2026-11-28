import 'package:material_ui/material_ui.dart';

const _chipSpacingPixels = 8.0;

/// A labeled selection of any number of [options] in the clue dialog.
class ClueChipSelection<T> extends StatelessWidget {
  /// Creates the selection showing which of [options] are [selected].
  const ClueChipSelection({
    super.key,
    required this.label,
    this.selectionHint,
    required this.selected,
    required this.options,
    required this.labelOf,
    required this.onToggled,
  });

  /// The label above the choices.
  final String label;

  /// Optional hint explaining multi-select semantics (e.g. "Alle davon").
  final String? selectionHint;

  /// The chosen options.
  final Set<T> selected;

  /// The options offered.
  final List<T> options;

  /// The text shown for an option.
  final String Function(T option) labelOf;

  /// Called with an option when it is chosen or unchosen.
  final ValueChanged<T> onToggled;

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: InputDecoration(labelText: label, helperText: selectionHint),
    child: Wrap(
      spacing: _chipSpacingPixels,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(labelOf(option)),
            selected: selected.contains(option),
            onSelected: (_) => onToggled(option),
          ),
      ],
    ),
  );
}
