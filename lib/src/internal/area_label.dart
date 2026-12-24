import 'package:material_ui/material_ui.dart';

class AreaLabel extends StatelessWidget {
  const AreaLabel({super.key, required this.text, required this.fontSize});

  final String text;

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final padding = fontSize * 0.3;
    return Align(
      alignment: Alignment.bottomCenter,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          margin: EdgeInsets.all(padding),
          padding: EdgeInsets.symmetric(horizontal: padding),
          decoration: BoxDecoration(
            color: colorScheme.surface.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(fontSize),
          ),
          child: Text(
            text,
            style: TextStyle(fontSize: fontSize, color: colorScheme.onSurface),
          ),
        ),
      ),
    );
  }
}
