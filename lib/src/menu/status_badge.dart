import 'package:material_ui/material_ui.dart';

const _padding = EdgeInsets.symmetric(horizontal: 10, vertical: 2);
const _cornerRadiusPixels = 999.0;

/// A small pill showing [label] in [foregroundColor] on [backgroundColor].
class StatusBadge extends StatelessWidget {
  /// Creates the badge.
  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  /// The text to show.
  final String label;

  /// Fills the pill.
  final Color backgroundColor;

  /// Colors the [label].
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(_cornerRadiusPixels),
      ),
      child: Padding(
        padding: _padding,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: foregroundColor),
        ),
      ),
    ),
  );
}
