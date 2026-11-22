import 'package:material_ui/material_ui.dart';

/// Shows an editor action as a labeled button, or as an icon-only button
/// with the label as tooltip when [isCompact].
class EditorActionButton extends StatelessWidget {
  /// Creates the button for the action described by [label] and [icon].
  const EditorActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.isCompact,
    this.isPrimary = false,
  });

  /// Names the action.
  final String label;

  /// Symbolizes the action.
  final IconData icon;

  /// Performs the action; disables the button when `null`.
  final VoidCallback? onPressed;

  /// Whether only the icon is shown.
  final bool isCompact;

  /// Whether the button is emphasized as the main action.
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
