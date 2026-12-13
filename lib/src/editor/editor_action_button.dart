import 'package:material_ui/material_ui.dart';

class EditorActionButton extends StatelessWidget {
  const EditorActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.isCompact,
    this.isPrimary = false,
  });

  final String label;

  final IconData icon;

  final VoidCallback? onPressed;

  final bool isCompact;

  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon);
    final labelWidget = Text(label);
    if (isCompact && isPrimary) {
      return IconButton.filled(
        tooltip: label,
        onPressed: onPressed,
        icon: iconWidget,
      );
    }
    if (isCompact) {
      return IconButton.filledTonal(
        tooltip: label,
        onPressed: onPressed,
        icon: iconWidget,
      );
    }
    if (isPrimary) {
      return FilledButton.icon(
        onPressed: onPressed,
        icon: iconWidget,
        label: labelWidget,
      );
    }
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      icon: iconWidget,
      label: labelWidget,
    );
  }
}
