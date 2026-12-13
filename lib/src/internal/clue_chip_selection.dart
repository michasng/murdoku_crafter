import 'package:material_ui/material_ui.dart';

const _chipSpacingPixels = 8.0;

class ClueChipSelection<T> extends StatelessWidget {
  const ClueChipSelection({
    super.key,
    required this.label,
    this.selectionHint,
    required this.selected,
    required this.options,
    required this.labelOf,
    required this.onToggled,
  });

  final String label;

  final String? selectionHint;

  final Set<T> selected;

  final List<T> options;

  final String Function(T option) labelOf;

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
