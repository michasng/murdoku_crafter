import 'package:material_ui/material_ui.dart';

/// A labeled choice among [options] in the clue dialog.
class ClueDropdown<T> extends StatelessWidget {
  /// Creates the dropdown showing [value] among [options].
  const ClueDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
  });

  /// The label above the choice.
  final String label;

  /// The chosen option, if any.
  final T? value;

  /// The options offered.
  final List<T> options;

  /// The text shown for an option.
  final String Function(T option) labelOf;

  /// Called when an option is chosen.
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: InputDecoration(labelText: label),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        isDense: true,
        isExpanded: true,
        items: [
          for (final option in options)
            DropdownMenuItem(value: option, child: Text(labelOf(option))),
        ],
        onChanged: (option) {
          if (option != null) onChanged(option);
        },
      ),
    ),
  );
}
