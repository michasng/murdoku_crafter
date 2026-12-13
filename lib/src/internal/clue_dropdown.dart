import 'package:material_ui/material_ui.dart';

class ClueDropdown<T> extends StatelessWidget {
  const ClueDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;

  final T? value;

  final List<T> options;

  final String Function(T option) labelOf;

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
