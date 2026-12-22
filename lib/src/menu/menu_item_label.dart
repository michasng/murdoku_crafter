import 'package:material_ui/material_ui.dart';

const _spacingPixels = 12.0;

class MenuItemLabel extends StatelessWidget {
  const MenuItemLabel({
    super.key,
    required this.icon,
    required this.label,
    this.foregroundColor,
  });

  final IconData icon;

  final String label;

  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: .min,
    spacing: _spacingPixels,
    children: [
      Icon(icon, color: foregroundColor),
      Flexible(
        child: Text(label, style: TextStyle(color: foregroundColor)),
      ),
    ],
  );
}
